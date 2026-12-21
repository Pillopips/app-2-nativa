#include <metal_stdlib>
using namespace metal;

// Looks nuevos que se aplican DESPUÉS del revelado (Dream nuevo e Impreso 70). Trabajan a una resolución reducida
// (≈1600 px de lado largo): todo lo que hacen es más blando que eso, así que no se pierde nada; el grano se pone al final
// a tamaño completo. Los desenfoques los hace Metal Performance Shaders (StyleFX.swift); aquí van las cuentas por píxel.
// Réplica de los prototipos medidos (dream2.py, impreso3.py).

constexpr sampler fxLin(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::none);
constexpr sampler fxRep(coord::normalized, address::repeat, filter::linear, mip_filter::linear);
constant float3 FXW = float3(0.2126f, 0.7152f, 0.0722f);

// Mismo orden y tamaño que `FXUniforms` en StyleFX.swift (todo Float).
struct FXU {
    float workW, workH;        // tamaño de trabajo
    float anchor, lowKey;      // exposición anclada en las luces y clave baja
    float strength;            // intensidad del look (0…1)
    float sil, hasMask;        // silueta (Dream) y si hay máscara de persona
    float m0, m1, m2, m3;      // salida → foto original (como en el revelado)
    float offX, offY, outW, outH, srcW, srcH;
    float misreg;              // desregistro de planchas (fracción del alto)
    float yh, skyOn, skyL, meanL;
    float grainRef, grainAmt, vig, ca;
    float kind;                // 0 = Dream, 1 = Impreso
    float dstW, dstH;          // tamaño de la salida final
    float blurAmt;             // Desenfoque (0 = nada, 1 = el del look)
    float sharp;               // Sujeto nítido (0…1)
    float hueShift;            // Tono: giro de las tintas en grados
    float ugAmt, ugColor, ugSh, ugMid, ugHi;   // grano del usuario (encima del look, no lo toca el look)
    float ugLod, ugGain, ugScale, ugAmpL;      // nivel de la textura, ganancia, px de la foto completa por px de salida, fuerza por tamaño
};

inline float3 fxS2L(float3 c) {
    float3 lo = c / 12.92f;
    float3 hi = pow((max(c, float3(0.0f)) + 0.055f) / 1.055f, float3(2.4f));
    return select(hi, lo, c <= float3(0.04045f));
}
inline float fxL2S1(float v) { v = max(v, 0.0f); return v <= 0.0031308f ? v * 12.92f : 1.055f * pow(v, 1.0f / 2.4f) - 0.055f; }
inline float3 fxL2S(float3 v) { return float3(fxL2S1(v.x), fxL2S1(v.y), fxL2S1(v.z)); }
// píxeles rotos (NaN / infinito) que a veces salen del revelado en las luces más fuertes: se miran los bits, porque con
// las matemáticas rápidas de Metal `isnan` puede no hacer nada. Infinito positivo → 1, NaN o negativo infinito → 0.
inline float fxClean1(float v) {
    uint b = as_type<uint>(v);
    if ((b & 0x7f800000u) != 0x7f800000u) return v;
    return ((b & 0x007fffffu) == 0u && (b >> 31) == 0u) ? 1.0f : 0.0f;
}
inline float3 fxClean(float3 c) { return float3(fxClean1(c.x), fxClean1(c.y), fxClean1(c.z)); }
inline float fxSstep(float a, float b, float x) { float t = clamp((x - a) / (b - a), 0.0f, 1.0f); return t * t * (3.0f - 2.0f * t); }

// ---------- Lab (D65, como OpenCV) ----------
inline float fxLabF(float t) { return t > 0.008856f ? pow(t, 1.0f / 3.0f) : 7.787f * t + 16.0f / 116.0f; }
inline float fxLabFi(float t) { return t > 0.206893f ? t * t * t : (t - 16.0f / 116.0f) / 7.787f; }
inline float3 fxRgb2Lab(float3 s) {
    float3 l = fxS2L(clamp(s, float3(0.0f), float3(1.0f)));
    float X = (0.412453f * l.x + 0.357580f * l.y + 0.180423f * l.z) / 0.950456f;
    float Y = 0.212671f * l.x + 0.715160f * l.y + 0.072169f * l.z;
    float Z = (0.019334f * l.x + 0.119193f * l.y + 0.950227f * l.z) / 1.088754f;
    float fx = fxLabF(X), fy = fxLabF(Y), fz = fxLabF(Z);
    float L = Y > 0.008856f ? 116.0f * fy - 16.0f : 903.3f * Y;
    return float3(L, 500.0f * (fx - fy), 200.0f * (fy - fz));
}
inline float3 fxLab2Rgb(float3 lab) {
    float fy = (lab.x + 16.0f) / 116.0f, fx = fy + lab.y / 500.0f, fz = fy - lab.z / 200.0f;
    float X = fxLabFi(fx) * 0.950456f, Y = lab.x > 7.9996f ? fy * fy * fy : lab.x / 903.3f, Z = fxLabFi(fz) * 1.088754f;
    float3 l = float3(3.240479f * X - 1.537150f * Y - 0.498535f * Z,
                      -0.969256f * X + 1.875992f * Y + 0.041556f * Z,
                      0.055648f * X - 0.204043f * Y + 1.057311f * Z);
    return clamp(fxL2S(l), float3(0.0f), float3(1.0f));
}

// ---------- HSV ----------
inline float3 fxRgb2Hsv(float3 s) {
    float mx = max(s.x, max(s.y, s.z)), mn = min(s.x, min(s.y, s.z)), d = mx - mn + 1e-6f;
    float h;
    if (mx == s.x) h = fmod((s.y - s.z) / d + 6.0f, 6.0f);
    else if (mx == s.y) h = (s.z - s.x) / d + 2.0f;
    else h = (s.x - s.y) / d + 4.0f;
    float sat = mx > 1e-6f ? (mx - mn) / (mx + 1e-6f) : 0.0f;
    return float3(h * 60.0f, sat, mx);
}
inline float3 fxHsv2Rgb(float h, float s, float v) {
    float c = v * s, hp = fmod(fmod(h, 360.0f) + 360.0f, 360.0f) / 60.0f, x = c * (1.0f - fabs(fmod(hp, 2.0f) - 1.0f)), m = v - c;
    float3 r;
    if (hp < 1.0f) r = float3(c, x, 0.0f);
    else if (hp < 2.0f) r = float3(x, c, 0.0f);
    else if (hp < 3.0f) r = float3(0.0f, c, x);
    else if (hp < 4.0f) r = float3(0.0f, x, c);
    else if (hp < 5.0f) r = float3(x, 0.0f, c);
    else r = float3(c, 0.0f, x);
    return r + m;
}
// interpolación lineal en una tabla (como np.interp)
inline float fxInterp(float x, constant float *xs, constant float *ys, int n) {
    if (x <= xs[0]) return ys[0];
    for (int i = 1; i < n; i++) {
        if (x <= xs[i]) { float t = (x - xs[i - 1]) / max(xs[i] - xs[i - 1], 1e-6f); return mix(ys[i - 1], ys[i], t); }
    }
    return ys[n - 1];
}

// posición en la foto original (para la máscara de persona) desde un punto de la imagen de trabajo
inline float2 fxPhotoUV(float2 uvWork, constant FXU &U) {
    float2 dP = (uvWork - 0.5f) * float2(U.outW, U.outH);
    float2 dd = dP + float2(U.offX, U.offY);
    float2 sp = 0.5f * float2(U.srcW, U.srcH) + float2(U.m0 * dd.x + U.m1 * dd.y, U.m2 * dd.x + U.m3 * dd.y);
    return sp / float2(U.srcW, U.srcH);
}

inline float fxPerson(texture2d<float, access::sample> maskT, float2 uv, constant FXU &U) {
    if (U.hasMask < 0.5f) return 0.0f;
    float2 pu = fxPhotoUV(uv, U);
    if (any(pu < 0.0f) || any(pu > 1.0f)) return 0.0f;
    return clamp(maskT.sample(fxLin, pu).r, 0.0f, 1.0f);
}

// la misma máscara con el borde suavizado (radio r en fracción del ancho de trabajo): transición gradual sujeto/fondo
inline float fxPersonSoft(texture2d<float, access::sample> maskT, float2 uv, constant FXU &U, float r) {
    if (U.hasMask < 0.5f) return 0.0f;
    float2 d = float2(r, r * U.workW / U.workH);
    float s = 0.0f;
    for (int j = -1; j <= 1; j++)
        for (int i = -1; i <= 1; i++) {
            float w = (i == 0 && j == 0) ? 0.2f : ((i == 0 || j == 0) ? 0.125f : 0.075f);
            s += w * fxPerson(maskT, uv + float2(i, j) * d, U);
        }
    return clamp(s, 0.0f, 1.0f);
}

// 1) Entrada a luz lineal: exposición anclada en las luces + clave baja; en Dream, la silueta de las personas.
//    alfa = cuánto es persona (para que no brille).
kernel void fxPrep(texture2d<float, access::sample> inT [[texture(0)]],
                   texture2d<float, access::sample> maskT [[texture(1)]],
                   texture2d<float, access::write> outT [[texture(2)]],
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 c = clamp(fxClean(inT.sample(fxLin, uv).rgb), float3(0.0f), float3(1.0f));
    float3 lin = fxS2L(c) * U.anchor;
    float y = max(dot(lin, FXW), 1e-6f);
    lin *= pow(y, U.lowKey) / y;
    float m = 0.0f;
    if (U.sil > 0.0f) {
        m = fxPerson(maskT, uv, U) * U.sil;
        lin = lin * (1.0f - m) + float3(0.004f, 0.003f, 0.008f) * m;
    }
    outT.write(float4(lin, m), gid);
}

// ======================= DREAM =======================
// 2) Capa de luz (lo que brilla, para las estelas) y fuente del resplandor (alfa), sin las personas en silueta.
kernel void dreamLight(texture2d<float, access::read> linT [[texture(0)]],
                       texture2d<float, access::write> outT [[texture(1)]],
                       uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float4 L = linT.read(gid);
    float y = dot(L.rgb, FXW);
    float lw = pow(clamp((y - 0.10f) / 0.90f, 0.0f, 1.0f), 0.8f);
    float g = pow(clamp((y - 0.30f) / 0.70f, 0.0f, 1.0f), 1.5f);
    float srcY = dot(L.rgb * g, FXW) * (1.0f - L.a);
    outT.write(float4(L.rgb * lw, srcY), gid);
}

// 3) Capas según el brillo (oscuro casi nítido, medios blandos, luz abierta), estelas, resplandor espectral y curva.
kernel void dreamTone(texture2d<float, access::sample> baseT [[texture(0)]],   // σ 0,68 %
                      texture2d<float, access::sample> lv2T [[texture(1)]],    // σ 1,7 %
                      texture2d<float, access::sample> lv3aT [[texture(2)]],   // σ 1,5 %
                      texture2d<float, access::sample> lv3bT [[texture(3)]],   // σ 3 %
                      texture2d<float, access::sample> l01T [[texture(4)]],    // σ 1 % (brillo de la zona)
                      texture2d<float, access::sample> streakT [[texture(5)]],
                      texture2d<float, access::sample> g10T [[texture(6)]],    // resplandor: σ 10 %
                      texture2d<float, access::sample> g045T [[texture(7)]],
                      texture2d<float, access::sample> g028T [[texture(8)]],
                      texture2d<float, access::sample> g016T [[texture(9)]],
                      texture2d<float, access::sample> g008T [[texture(10)]],
                      texture2d<float, access::write> outT [[texture(11)]],
                      texture2d<float, access::sample> linT [[texture(12)]],   // sin desenfocar
                      texture2d<float, access::sample> maskT [[texture(13)]],
                      constant FXU &U [[buffer(0)]],
                      uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 lv1 = baseT.sample(fxLin, uv).rgb;
    float3 lv2 = lv2T.sample(fxLin, uv).rgb;
    float3 lv3 = 0.5f * lv3aT.sample(fxLin, uv).rgb + 0.5f * lv3bT.sample(fxLin, uv).rgb;
    float yLs = clamp(fxL2S1(dot(l01T.sample(fxLin, uv).rgb, FXW)), 0.0f, 1.0f);
    float t2 = clamp((yLs - 0.12f) / 0.18f, 0.0f, 1.0f);
    float t3 = clamp((yLs - 0.40f) / 0.22f, 0.0f, 1.0f);
    float3 b = mix(lv1, lv2, t2);
    b = mix(b, lv3, t3);
    // Sujeto nítido: el sujeto queda suave (mitad nítido, mitad el primer nivel de Dream) y sin estelas ni resplandor encima
    float sp = fxPersonSoft(maskT, uv, U, 0.012f) * U.sharp;
    b = mix(b, mix(linT.sample(fxLin, uv).rgb, lv1, 0.5f), sp);
    float lk = 1.0f - 0.85f * sp;
    float yOwn = dot(b, FXW);                                        // brillo propio, antes de estelas y resplandor
    b += 1.3f * lk * streakT.sample(fxLin, uv).rgb;
    // resplandor espectral: halo ancho anaranjado, borde rojo-magenta, núcleo claro
    float wide = g10T.sample(fxLin, uv).a;
    float3 mid = float3(g045T.sample(fxLin, uv).a, 0.75f * g028T.sample(fxLin, uv).a, 0.45f * g016T.sample(fxLin, uv).a);
    float core = g008T.sample(fxLin, uv).a;
    b += 0.6f * lk * (1.6f * wide * float3(1.0f, 0.36f, 0.10f) + 0.55f * mid + 0.15f * core * float3(1.0f, 0.95f, 0.9f));
    // alfa = cuánto del píxel es la escena y no luz añadida (el Tono protege al sujeto, no el resplandor que le cae encima)
    float own = clamp(yOwn / max(dot(b, FXW), 1e-4f), 0.0f, 1.0f);
    float cc = clamp((dot(b, FXW) - 1.0f) / 2.0f, 0.0f, 1.0f);
    b.r *= 1.0f - 0.08f * cc;
    float k = 0.55f;
    float3 t = b / (b + k) * (1.0f + k);
    outT.write(float4(clamp(fxL2S(clamp(t, float3(0.0f), float3(1.0f))), float3(0.0f), float3(1.0f)), own), gid);
}

constant float DZ_HIN[10]  = {0, 40, 70, 100, 160, 200, 240, 280, 320, 360};
constant float DZ_HOUT[10] = {8, 16, 24, 182, 188, 196, 210, 250, 322, 368};
constant float DZ_TL[7] = {0, 18, 32, 50, 62, 80, 100};
constant float DZ_TA[7] = {-4, -6, 10, 14, 8, 5, 2};
constant float DZ_TB[7] = {-8, -16, -12, -8, 8, 18, 10};

// 4) Color medido en las referencias: rojo, magenta, cian y azul (sin amarillo ni verde); lo casi gris se tiñe según el
//    brillo (oscuro frío, medio malva, luz crema), luces color crema, más croma en los medios y negro teñido.
kernel void dreamColor(texture2d<float, access::read> sT [[texture(0)]],
                       texture2d<float, access::sample> sbT [[texture(1)]],      // la misma, σ 0,8 % (el color se decide en grande)
                       texture2d<float, access::write> outT [[texture(2)]],
                       texture2d<float, access::sample> maskT [[texture(3)]],
                       constant FXU &U [[buffer(0)]],
                       uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float4 s4 = sT.read(gid);
    float3 s = s4.rgb;
    float own = clamp(s4.a, 0.0f, 1.0f);
    float vv = max(s.x, max(s.y, s.z));
    float3 hsb = fxRgb2Hsv(sbT.sample(fxLin, uv).rgb);
    float hh = hsb.x, ss = hsb.y;
    float tgt = fxInterp(hh, DZ_HIN, DZ_HOUT, 10);
    float d = fmod(tgt - hh + 540.0f, 360.0f) - 180.0f;
    // Tono: solo gira los colores del fondo y de las luces; el sujeto, la piel y lo casi gris quedan como en 0
    float tw = 0.0f;
    if (U.hueShift != 0.0f) {
        float h0 = hsb.x, s0 = hsb.y;
        // aquí la imagen aún está muy desaturada (mediana ≈ 0,08): los umbrales van en esa escala
        float skin = fxSstep(4.0f, 14.0f, h0) * (1.0f - fxSstep(40.0f, 52.0f, h0))
                   * fxSstep(0.05f, 0.10f, s0) * (1.0f - fxSstep(0.45f, 0.60f, s0));
        skin *= (U.hasMask > 0.5f ? 0.3f : 1.0f) * own;              // con sujeto detectado, la máscara ya protege la piel
        // el sujeto se protege solo por dentro (sin halo alrededor), en lo que es suyo (no el resplandor que le cae)
        // y menos en sus luces fuertes (un contraluz es luz de la escena)
        float prot = fxSstep(0.8f, 1.0f, fxPersonSoft(maskT, uv, U, 0.02f)) * own
                   * (1.0f - 0.85f * fxSstep(0.55f, 0.85f, dot(s, FXW)));
        tw = (1.0f - prot) * (1.0f - skin) * fxSstep(0.015f, 0.06f, s0);
    }
    hh = hh + 0.75f * d + U.hueShift * tw;
    float neu = clamp(1.0f - ss / 0.09f, 0.0f, 1.0f);
    ss = 1.0f - pow(1.0f - clamp(ss, 0.0f, 1.0f), 3.8f);
    float3 r = fxHsv2Rgb(hh, clamp(ss, 0.0f, 1.0f), vv);
    float hiw = clamp((vv - 0.52f) / 0.48f, 0.0f, 1.0f) * 0.8f;
    r = r * (1.0f - hiw) + float3(1.0f, 0.80f, 0.58f) * vv * hiw;
    float3 lab = fxRgb2Lab(r);
    float mw = clamp(lab.x / 12.0f, 0.0f, 1.0f) * clamp((80.0f - lab.x) / 25.0f, 0.0f, 1.0f);
    lab.yz *= 1.0f + 0.55f * mw;
    lab.y += fxInterp(lab.x, DZ_TL, DZ_TA, 7) * neu;
    lab.z += fxInterp(lab.x, DZ_TL, DZ_TB, 7) * neu;
    r = fxLab2Rgb(lab);
    float3 fl = float3(0.025f, 0.030f, 0.060f);
    r = fl + (1.0f - fl) * r;
    outT.write(float4(r, 1.0f), gid);
}

// ======================= IMPRESO 70 =======================
// 2) Brillo de la imagen apenas suavizada (para buscar luces pequeñas).
kernel void impPeakY(texture2d<float, access::read> pkT [[texture(0)]],
                     texture2d<float, access::write> outT [[texture(1)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float y = dot(pkT.read(gid).rgb, FXW);
    outT.write(float4(y, y, y, 1.0f), gid);
}

// 3) Solo los puntos de luz pequeños y mucho más brillantes que su alrededor (farolas, focos, neones).
kernel void impSmall(texture2d<float, access::read> pkT [[texture(0)]],
                     texture2d<float, access::read> ypT [[texture(1)]],
                     texture2d<float, access::read> openT [[texture(2)]],
                     texture2d<float, access::write> outT [[texture(3)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float3 pk = fxClean(pkT.read(gid).rgb);
    float yp = ypT.read(gid).r, op = openT.read(gid).r;
    float th = max(yp - op, 0.0f);
    float ratio = yp / (op + 0.03f);
    float pkv = max(th - 0.3f, 0.0f) * (yp > 0.7f ? 1.0f : 0.0f) * fxSstep(3.0f, 4.8f, ratio);
    outT.write(float4(pk * (pkv / max(yp, 1e-4f)), 1.0f), gid);
}

// 4) Luces = estelas (dos cajas horizontales encadenadas ≈ triángulo) + los propios puntos.
kernel void impLights(texture2d<float, access::read> aT [[texture(0)]],
                      texture2d<float, access::read> bT [[texture(1)]],
                      texture2d<float, access::read> smallT [[texture(2)]],
                      texture2d<float, access::write> outT [[texture(3)]],
                      uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float3 st = aT.read(gid).rgb + 0.5f * bT.read(gid).rgb;
    outT.write(float4(5.0f * st + 1.2f * smallT.read(gid).rgb, 1.0f), gid);
}

constant float IMP_HIN[12]  = {0, 30, 60, 90, 120, 160, 200, 240, 270, 300, 325, 360};
constant float IMP_HOUT[12] = {12, 30, 58, 85, 116, 150, 212, 228, 234, 240, 372, 372};
constant float IMP_CL[11] = {0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100};
constant float IMP_CM[11] = {4, 6, 10, 24, 34, 52, 68, 76, 72, 55, 20};
constant float IMP_PL[5] = {0, 30, 60, 80, 100};
constant float IMP_PA[5] = {1.5f, 2.0f, 3.0f, 3.0f, 1.0f};
constant float IMP_PB[5] = {3.0f, 5.0f, 14.0f, 28.0f, 16.0f};

// tintas de imprenta en LCh: el matiz se empuja hacia rosa, salmón, naranja, amarillo, oliva, verde y turquesa; el croma
// tiene un techo que sube con el brillo; lo casi gris toma el papel (crema en las luces).
inline float3 impGrade(float3 s, float shift) {
    float3 lab = fxRgb2Lab(s);
    float C = length(lab.yz);
    // en blanco o gris puro no hay matiz: con las matemáticas rápidas de Metal atan2(0, 0) da NaN y el píxel salía negro
    float H = C > 1e-3f ? fmod(atan2(lab.z, lab.y) * 57.29578f + 360.0f, 360.0f) : 0.0f;
    float t = fxInterp(H, IMP_HIN, IMP_HOUT, 12);
    float d = fmod(t - H + 540.0f, 360.0f) - 180.0f;
    float Hn = (H + 0.85f * d + shift) * 0.01745329f;
    float cm = fxInterp(lab.x, IMP_CL, IMP_CM, 11);
    float Cn = cm * tanh(min(C * 2.1f / max(cm, 1e-3f), 9.0f));   // con matemáticas rápidas tanh de valores grandes da NaN
    float neu = clamp(1.0f - C / 12.0f, 0.0f, 1.0f);
    float a = Cn * cos(Hn) + fxInterp(lab.x, IMP_PL, IMP_PA, 5) * neu;
    float b = Cn * sin(Hn) + fxInterp(lab.x, IMP_PL, IMP_PB, 5) * neu;
    return float3(lab.x, a, b);
}

// 5) Foco blando con algo de barrido, luces desregistradas (verde arriba, rojo abajo), tintas, cielo y papel.
kernel void impCombine(texture2d<float, access::sample> sbT [[texture(0)]],     // σ 0,28 %
                       texture2d<float, access::sample> mbT [[texture(1)]],     // la misma con barrido horizontal
                       texture2d<float, access::sample> lightT [[texture(2)]],
                       texture2d<float, access::sample> skyT [[texture(3)]],    // peso del cielo (de la CPU)
                       texture2d<float, access::sample> gradT [[texture(4)]],   // degradado del cielo en Lab (256 × 1)
                       texture2d<float, access::write> outT [[texture(5)]],
                       texture2d<float, access::sample> linT [[texture(6)]],   // sin desenfocar
                       texture2d<float, access::sample> maskT [[texture(7)]],
                       constant FXU &U [[buffer(0)]],
                       uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 lin = mix(sbT.sample(fxLin, uv).rgb, mbT.sample(fxLin, uv).rgb, 0.45f);
    lin = mix(lin, linT.sample(fxLin, uv).rgb, fxPerson(maskT, uv, U) * U.sharp);
    float dy = U.misreg;
    float3 L;
    L.r = lightT.sample(fxLin, uv - float2(0.0f, 0.5f * dy)).r;
    L.g = lightT.sample(fxLin, uv + float2(0.0f, dy)).g;
    L.b = lightT.sample(fxLin, uv).b;
    float k = 0.7f;
    float3 x = max(lin + L, float3(0.0f));
    float3 s = fxL2S(clamp(x / (x + k) * (1.0f + k), float3(0.0f), float3(1.0f)));
    float3 lab = impGrade(s, U.hueShift);
    if (U.skyOn > 0.5f) {
        float ws = clamp(skyT.sample(fxLin, uv).r, 0.0f, 1.0f);
        if (ws > 0.001f) {
            float tt = clamp((U.yh - uv.y) / max(U.yh, 1e-3f), 0.0f, 1.0f);
            float3 g = gradT.sample(fxLin, float2((tt * 255.0f + 0.5f) / 256.0f, 0.5f)).rgb;
            float hc = cos(U.hueShift * 0.01745329f), hs = sin(U.hueShift * 0.01745329f);
            g.yz = float2(g.y * hc - g.z * hs, g.y * hs + g.z * hc);      // el cielo gira con las tintas
            float Lsky = lab.x + (g.x - U.meanL) * U.skyL;
            lab.x = mix(lab.x, Lsky, ws);
            lab.yz = mix(lab.yz, g.yz, ws);
        }
    }
    float3 r = fxClean(fxLab2Rgb(lab));
    float3 blk = float3(0.095f, 0.075f, 0.07f), wht = float3(0.98f, 0.94f, 0.85f);
    r = blk + (wht - blk) * r;
    outT.write(float4(r, 1.0f), gid);
}


// ======================= CAJAS (estelas) =======================
// Media móvil por filas / columnas con suma en 32 bits (las cajas grandes de MPS en 16 bits se desbordan).
// Un hilo por fila (o columna); los bordes repiten el último píxel.
kernel void fxBoxRow(texture2d<float, access::read> src [[texture(0)]],
                     texture2d<float, access::write> dst [[texture(1)]],
                     constant int &r [[buffer(0)]],
                     uint gid [[thread_position_in_grid]]) {
    int W = int(src.get_width()), H = int(src.get_height());
    if (int(gid) >= H) return;
    uint y = gid;
    float4 acc = float4(0.0f);
    for (int i = -r; i <= r; i++) acc += float4(fxClean(src.read(uint2(clamp(i, 0, W - 1), y)).rgb), 0.0f);
    float inv = 1.0f / float(2 * r + 1);
    for (int x = 0; x < W; x++) {
        dst.write(float4(acc.rgb * inv, 1.0f), uint2(x, y));
        acc += float4(fxClean(src.read(uint2(min(x + r + 1, W - 1), y)).rgb), 0.0f);
        acc -= float4(fxClean(src.read(uint2(max(x - r, 0), y)).rgb), 0.0f);
    }
}
kernel void fxBoxCol(texture2d<float, access::read> src [[texture(0)]],
                     texture2d<float, access::write> dst [[texture(1)]],
                     constant int &r [[buffer(0)]],
                     uint gid [[thread_position_in_grid]]) {
    int W = int(src.get_width()), H = int(src.get_height());
    if (int(gid) >= W) return;
    uint x = gid;
    float4 acc = float4(0.0f);
    for (int i = -r; i <= r; i++) acc += float4(fxClean(src.read(uint2(x, clamp(i, 0, H - 1))).rgb), 0.0f);
    float inv = 1.0f / float(2 * r + 1);
    for (int y = 0; y < H; y++) {
        dst.write(float4(acc.rgb * inv, 1.0f), uint2(x, y));
        acc += float4(fxClean(src.read(uint2(x, min(y + r + 1, H - 1))).rgb), 0.0f);
        acc -= float4(fxClean(src.read(uint2(x, max(y - r, 0))).rgb), 0.0f);
    }
}

// ======================= SALIDA =======================
constant float DG_V[10] = {0, 8, 22, 40, 65, 100, 145, 195, 240, 255};
constant float DG_S[10] = {4, 7, 13, 18, 19, 18.8f, 17, 15, 13, 10};
constant float IG_V[7] = {0.0f, 0.1f, 0.3f, 0.55f, 0.75f, 0.95f, 1.0f};
constant float IG_S[7] = {10.0f, 12.0f, 16.0f, 11.0f, 7.0f, 5.0f, 4.5f};

// Tamaño completo: el look (de la imagen de trabajo) + en Dream aberración y viñeta + grano medido + intensidad.
// `orig` es el revelado sin el look; `hdrT` recibe la versión lineal cuando la salida es HDR.
// ---- grano del usuario: copia exacta del de Develop.metal ----
constexpr sampler fxGrainS(coord::normalized, address::repeat, min_filter::nearest, mag_filter::linear, mip_filter::nearest);
constant float FX_GN[33] = {0.0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f,
                            0.968f, 0.986f, 0.996f, 1.0f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f};
inline float fxGrainCurve(float l) {
    float x = clamp(l, 0.0f, 1.0f) * 32.0f;
    int i = int(min(floor(x), 31.0f));
    return mix(FX_GN[i], FX_GN[i + 1], x - float(i));
}
inline float4 fxGrainCell(texture2d<float> t, float2 uv, float2 cell, float lod) {
    float2 f = uv - cell;
    float4 h = fract(sin(float4(dot(cell, float2(127.1f, 311.7f)), dot(cell, float2(269.5f, 183.3f)),
                                dot(cell, float2(419.2f, 371.9f)), dot(cell, float2(83.7f, 229.1f)))) * 43758.5453f);
    f = mix(f, 1.0f - f, select(float2(0.0f), float2(1.0f), h.xy >= float2(0.5f))) + h.zw;
    return t.sample(fxGrainS, f, level(lod));
}
inline float4 fxGrainFetch(texture2d<float> t, float2 uv, float lod) {
    float2 cell = floor(uv), f = uv - cell;
    const float B = 0.07f;
    float2 nb = float2(0.0f), w1 = float2(0.0f);
    if (f.x < B) { nb.x = -1.0f; w1.x = 0.5f * (1.0f - f.x / B); } else if (f.x > 1.0f - B) { nb.x = 1.0f; w1.x = 0.5f * (1.0f - (1.0f - f.x) / B); }
    if (f.y < B) { nb.y = -1.0f; w1.y = 0.5f * (1.0f - f.y / B); } else if (f.y > 1.0f - B) { nb.y = 1.0f; w1.y = 0.5f * (1.0f - (1.0f - f.y) / B); }
    w1 = w1 * w1 * (3.0f - 2.0f * w1);
    if (w1.x + w1.y == 0.0f) return fxGrainCell(t, uv, cell, lod);
    float2 w0 = 1.0f - w1;
    float wa = w0.x * w0.y, wb = w1.x * w0.y, wc = w0.x * w1.y, wd = w1.x * w1.y;
    float4 r = wa * fxGrainCell(t, uv, cell, lod);
    if (wb > 0.0f) r += wb * fxGrainCell(t, uv, cell + float2(nb.x, 0.0f), lod);
    if (wc > 0.0f) r += wc * fxGrainCell(t, uv, cell + float2(0.0f, nb.y), lod);
    if (wd > 0.0f) r += wd * fxGrainCell(t, uv, cell + nb, lod);
    return r * rsqrt(wa * wa + wb * wb + wc * wc + wd * wd);
}
inline float fxTonalW(float l, float gs, float gm, float gh) {
    float ws = 1.0f - smoothstep(0.08f, 0.45f, l);
    float wh = smoothstep(0.55f, 0.9f, l);
    float wm = max(1.0f - ws - wh, 0.0f);
    return gs * ws + gm * wm + gh * wh;
}

kernel void fxFinal(texture2d<float, access::sample> fxT [[texture(0)]],
                    texture2d<float, access::read> origT [[texture(1)]],
                    texture2d<float, access::sample> noiseT [[texture(2)]],
                    texture2d<float, access::write> dstT [[texture(3)]],
                    texture2d<float, access::write> hdrT [[texture(4)]],
                    texture2d<float, access::sample> workT [[texture(5)]],   // la foto sin el look, a tamaño de trabajo
                    texture2d<float, access::sample> maskT [[texture(6)]],
                    texture2d<float> ugT [[texture(7)]],                     // textura del grano del usuario
                    constant FXU &U [[buffer(0)]],
                    constant float &isHDR [[buffer(1)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= dstT.get_width() || gid.y >= dstT.get_height()) return;
    float2 sz = float2(dstT.get_width(), dstT.get_height());
    float2 uv = (float2(gid) + 0.5f) / sz;
    float3 r;
    if (U.kind < 0.5f) {
        // aberración cromática: rojo hacia fuera, azul hacia dentro
        float2 dv = (uv - 0.5f) * float2(1.0f, sz.y / sz.x);
        float2 ofs = dv * U.ca * float2(1.0f, sz.x / sz.y);
        r.r = fxT.sample(fxLin, uv + ofs).r;
        r.g = fxT.sample(fxLin, uv).g;
        r.b = fxT.sample(fxLin, uv - ofs).b;
        float2 q = (uv - 0.5f) * 2.0f;
        float rr = length(q) / 1.414f;
        r *= 1.0f - U.vig * pow(clamp(rr - 0.35f, 0.0f, 1.0f), 1.6f);
    } else {
        r = fxT.sample(fxLin, uv).rgb;
    }
    // donde no se desenfoca (Desenfoque bajo o persona nítida) vuelve el detalle fino de la foto a tamaño completo
    float3 o0 = clamp(fxClean(origT.read(gid).rgb), float3(0.0f), float3(1.0f));
    float keep = max(1.0f - U.blurAmt, fxPersonSoft(maskT, uv, U, 0.006f) * U.sharp * 0.4f);
    if (keep > 0.001f) {
        float d = dot(o0 - clamp(fxClean(workT.sample(fxLin, uv).rgb), float3(0.0f), float3(1.0f)), FXW);
        r = clamp(r + d * keep * 0.85f, float3(0.0f), float3(1.0f));
    }
    // grano gris, del tamaño medido en las referencias (se genera a su escala y se lleva al tamaño de la salida)
    float refW = U.grainRef;
    float2 q = float2(gid) * (refW / sz.x) / 2048.0f;
    float lod = max(0.0f, log2(refW / sz.x));
    float n = noiseT.sample(fxRep, q, level(lod)).r;
    float amp;
    if (U.kind < 0.5f) amp = fxInterp(clamp(dot(r, FXW), 0.0f, 1.0f) * 255.0f, DG_V, DG_S, 10);
    else amp = fxInterp(clamp(max(r.x, max(r.y, r.z)), 0.0f, 1.0f), IG_V, IG_S, 7);
    r += n * amp * U.grainAmt / 255.0f;
    r = clamp(fxClean(r), float3(0.0f), float3(1.0f));
    r = mix(o0, r, clamp(U.strength, 0.0f, 1.0f));
    // el grano que has puesto tú va encima del look, igual que sin él (el look no lo desenfoca ni lo cambia)
    if (U.ugAmt > 0.0f) {
        float lum = dot(r, FXW);
        float4 gt = fxGrainFetch(ugT, float2(gid) * U.ugScale / 1024.0f, U.ugLod);
        float3 g3 = float3(gt.r);
        if (U.ugColor > 0.0f) g3 = sqrt(1.0f - U.ugColor) * float3(gt.r) + sqrt(U.ugColor) * gt.gba;
        float3 curve = mix(float3(fxGrainCurve(lum)), float3(fxGrainCurve(r.r), fxGrainCurve(r.g), fxGrainCurve(r.b)), 0.85f);
        r += g3 * curve * (U.ugAmt * 0.117f * U.ugAmpL * U.ugGain * fxTonalW(lum, U.ugSh, U.ugMid, U.ugHi));
        r = clamp(fxClean(r), float3(0.0f), float3(1.0f));
    }
    dstT.write(float4(r, 1.0f), gid);
    if (isHDR > 0.5f) hdrT.write(float4(fxS2L(r), 1.0f), gid);
}
