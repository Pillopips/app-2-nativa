#include <metal_stdlib>
using namespace metal;

// Looks nuevos que se aplican DESPUÉS del revelado (Dream nuevo e Impreso 70). Trabajan a una resolución reducida
// (≈1600 px de lado largo): todo lo que hacen es más blando que eso, así que no se pierde nada; el grano se pone al final
// a tamaño completo. Los desenfoques los hace Metal Performance Shaders (StyleFX.swift); aquí van las cuentas por píxel.
// Réplica de los prototipos medidos (tools/looks/: dream3.py, imp2.py).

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
    float pal;                 // paleta de Dream (0 = original) o cielo de Impreso (0 rosa, 1… arcoíris)
    float yh, skyOn;           // horizonte (0…1 desde arriba) y si hay cielo que pintar
    float ghostY0, ghostY1;    // de la cabeza a los pies del sujeto (silueta)
    float hdrGain;             // brillo extra de las luces en HDR (pasos; 0 = igual que en SDR)
    float grainRef, grainAmt, vig, ca;
    float kind;                // 0 = Dream, 1 = Impreso, 2 = Dream 2
    float dstW, dstH;          // tamaño de la salida final
    float blurAmt;             // Desenfoque (0 = nada, 1 = el del look)
    float sharp;               // Sujeto nítido (0…1)
    float ugAmt, ugColor, ugSh, ugMid, ugHi;   // grano del usuario (encima del look, no lo toca el look)
    float ugLod, ugGain, ugScale, ugAmpL;      // nivel de la textura, ganancia, px de la foto completa por px de salida, fuerza por tamaño
    float wbR, wbG, wbB, warm0, lift;          // Dream: balance de la foto, desde dónde cuenta como cálido y cuánto se levanta el ambiente
    float hair, sweep;                         // Impreso: quitar la pared de entre los pelos (0…1) y media anchura del barrido (0…1 del ancho)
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

// El sujeto con el borde suavizado (radio r en fracción del ancho de trabajo). `maskT` ya está colocada en el encuadre y con el
// borde afinado sobre la foto (maskFit… maskFine).
inline float fxPersonSoft(texture2d<float, access::sample> maskT, float2 uv, constant FXU &U, float r) {
    if (U.hasMask < 0.5f) return 0.0f;
    float2 d = float2(r, r * U.workW / U.workH);
    float s = 0.0f;
    for (int j = -1; j <= 1; j++)
        for (int i = -1; i <= 1; i++) {
            float w = (i == 0 && j == 0) ? 0.2f : ((i == 0 || j == 0) ? 0.125f : 0.075f);
            s += w * maskT.sample(fxLin, uv + float2(i, j) * d).r;
        }
    return clamp(s, 0.0f, 1.0f);
}

// La foto original (sin ajustes ni desenfoques) colocada en el encuadre: con ella se busca el cielo y se afina el sujeto.
kernel void fxPhoto(texture2d<float, access::sample> photoT [[texture(0)]],
                    texture2d<float, access::write> outT [[texture(1)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 c = clamp(fxClean(photoT.sample(fxLin, clamp(fxPhotoUV(uv, U), 0.0f, 1.0f)).rgb), float3(0.0f), float3(1.0f));
    outT.write(float4(c, 1.0f), gid);
}

// Borde del sujeto según la foto (filtro guiado): la máscara del iPhone llega a baldosas de pocos píxeles; con esto sigue los
// mechones y el contorno de verdad.
kernel void maskFit(texture2d<float, access::read> maskT [[texture(0)]],
                    texture2d<float, access::read> photoT [[texture(1)]],
                    texture2d<float, access::write> outT [[texture(2)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float I = dot(photoT.read(gid).rgb, float3(0.30f, 0.50f, 0.20f)), p = maskT.read(gid).r;
    outT.write(float4(I, p, I * p, I * I), gid);
}
kernel void maskCoef(texture2d<float, access::read> mT [[texture(0)]],
                     texture2d<float, access::write> outT [[texture(1)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float4 m = mT.read(gid);
    float a = clamp((m.z - m.x * m.y) / (max(m.w - m.x * m.x, 0.0f) + 0.0012f), -6.0f, 6.0f);
    outT.write(float4(a, m.y - a * m.x, 0.0f, 1.0f), gid);
}
kernel void maskFine(texture2d<float, access::read> cT [[texture(0)]],
                     texture2d<float, access::read> photoT [[texture(1)]],
                     texture2d<float, access::read> maskT [[texture(2)]],
                     texture2d<float, access::sample> nearT [[texture(3)]],     // la máscara muy suavizada
                     texture2d<float, access::write> outT [[texture(4)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float4 c = cT.read(gid);
    float q = clamp(c.x * dot(photoT.read(gid).rgb, float3(0.30f, 0.50f, 0.20f)) + c.y, 0.0f, 1.0f);
    q = fxSstep(0.06f, 0.94f, q);
    float n = nearT.sample(fxLin, uv).r, band = fxSstep(0.02f, 0.2f, n) * (1.0f - fxSstep(0.8f, 0.98f, n));   // solo cerca del borde
    outT.write(float4(mix(maskT.read(gid).r, q, band)), gid);
}

// 1) Entrada a luz lineal: exposición anclada en las luces + clave baja.
kernel void fxPrep(texture2d<float, access::sample> inT [[texture(0)]],
                   texture2d<float, access::write> outT [[texture(1)]],
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 c = clamp(fxClean(inT.sample(fxLin, uv).rgb), float3(0.0f), float3(1.0f));
    float3 lin = fxS2L(c) * U.anchor;
    float y = max(dot(lin, FXW), 1e-6f);
    lin *= pow(y, U.lowKey) / y;
    outT.write(float4(lin, 1.0f), gid);
}

// La máscara del sujeto colocada en el encuadre (tamaño de la textura de salida).
kernel void fxMask(texture2d<float, access::sample> maskT [[texture(0)]],
                   texture2d<float, access::write> outT [[texture(1)]],
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    outT.write(float4(fxPerson(maskT, uv, U)), gid);
}

// ======================= SILUETA (fantasma) =======================
// La persona se borra de la escena (se rellena con lo que la rodea), la escena se revela entera y la sombra se pone al final:
// así su oscuridad es pareja y el resplandor no la atraviesa. El borde se deshace, más hacia los pies.
kernel void ghostMask(texture2d<float, access::read> inT [[texture(0)]],
                      texture2d<float, access::write> outT [[texture(1)]],
                      uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    outT.write(float4(fxSstep(0.12f, 0.88f, inT.read(gid).r)), gid);
}
kernel void ghostCut(texture2d<float, access::read> linT [[texture(0)]],
                     texture2d<float, access::read> bigT [[texture(1)]],
                     texture2d<float, access::write> outT [[texture(2)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float q = 1.0f - clamp(bigT.read(gid).r, 0.0f, 1.0f);
    outT.write(float4(linT.read(gid).rgb * q, q), gid);
}
kernel void ghostFill(texture2d<float, access::read> linT [[texture(0)]],
                      texture2d<float, access::read> bigT [[texture(1)]],
                      texture2d<float, access::sample> f1 [[texture(2)]],
                      texture2d<float, access::sample> f2 [[texture(3)]],
                      texture2d<float, access::sample> f3 [[texture(4)]],
                      texture2d<float, access::write> outT [[texture(5)]],
                      constant FXU &U [[buffer(0)]],
                      uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float4 a = f1.sample(fxLin, uv), b = f2.sample(fxLin, uv), c = f3.sample(fxLin, uv);
    float3 sum = float3(0.0f);
    float w = 0.0f, k = fxSstep(0.02f, 0.2f, a.a);
    sum += a.rgb / max(a.a, 1e-3f) * k; w += k;
    k = (1.0f - w) * fxSstep(0.02f, 0.2f, b.a);
    sum += b.rgb / max(b.a, 1e-3f) * k; w += k;
    k = (1.0f - w) * fxSstep(0.02f, 0.2f, c.a);
    sum += c.rgb / max(c.a, 1e-3f) * k; w += k;
    float3 lin = linT.read(gid).rgb;
    float3 fill = w > 1e-3f ? sum / w : lin;
    float m = clamp(bigT.read(gid).r, 0.0f, 1.0f) * fxSstep(0.0f, 0.6f, U.sil);
    outT.write(float4(mix(lin, fill, m), 1.0f), gid);
}

// ======================= DREAM (hasta la 0.38: solo para las fotos que ya lo llevan) =======================
// 2) Capa de luz (lo que brilla, para las estelas) y fuente del resplandor (alfa), para los halos.
kernel void dreamLight(texture2d<float, access::read> linT [[texture(0)]],
                       texture2d<float, access::write> outT [[texture(1)]],
                       uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float4 L = linT.read(gid);
    float y = dot(L.rgb, FXW);
    float lw = pow(clamp((y - 0.10f) / 0.90f, 0.0f, 1.0f), 0.8f);
    float g = pow(clamp((y - 0.30f) / 0.70f, 0.0f, 1.0f), 1.5f);
    float srcY = dot(L.rgb * g, FXW);
    outT.write(float4(L.rgb * lw, srcY), gid);
}

// ---------- Paletas de Dream ----------
// 0 original · 1 petróleo · 2 violeta · 3 brasa · 4 esmeralda · 5 térmico (petróleo + luces que van del rojo al turquesa).
// Solo cambian los fríos, lo casi gris, las sombras y los halos: los tonos de piel (matiz 0–45°) van igual en todas.
constant float3 PAL_HALO[6] = {float3(1.0f, 0.36f, 0.10f), float3(1.0f, 0.30f, 0.08f), float3(1.0f, 0.28f, 0.34f),
                               float3(1.0f, 0.30f, 0.04f), float3(1.0f, 0.42f, 0.08f), float3(1.0f, 0.30f, 0.08f)};
constant float3 PAL_HI[6] = {float3(1.0f, 0.80f, 0.58f), float3(1.0f, 0.84f, 0.60f), float3(1.0f, 0.78f, 0.72f),
                             float3(1.0f, 0.76f, 0.42f), float3(1.0f, 0.88f, 0.56f), float3(1.0f, 0.84f, 0.60f)};
constant float3 PAL_FL[6] = {float3(0.025f, 0.030f, 0.060f), float3(0.022f, 0.040f, 0.045f), float3(0.040f, 0.024f, 0.066f),
                             float3(0.048f, 0.024f, 0.022f), float3(0.024f, 0.044f, 0.032f), float3(0.022f, 0.040f, 0.045f)};
constant float PAL_HIN[10] = {0, 40, 70, 100, 160, 200, 240, 285, 315, 360};
constant float PAL_HOUT[6][10] = {{8, 16, 24, 182, 188, 196, 210, 250, 322, 368},
                                  {8, 16, 24, 150, 158, 168, 176, 190, 346, 368},
                                  {8, 16, 24, 262, 262, 256, 254, 272, 322, 368},
                                  {8, 16, 24, 30, 20, 8, -6, -14, -6, 8},
                                  {8, 16, 30, 120, 134, 146, 152, 166, 350, 368},
                                  {8, 16, 24, 150, 158, 168, 176, 190, 346, 368}};
constant float PAL_TA[6][7] = {{-4, -6, 10, 14, 8, 5, 2}, {-5, -10, -8, -10, -6, 0, 0}, {2, 8, 18, 22, 18, 10, 4},
                               {4, 8, 16, 20, 18, 12, 4}, {-8, -14, -16, -18, -12, -4, -2}, {-5, -10, -8, -10, -6, 0, 0}};
constant float PAL_TB[6][7] = {{-8, -16, -12, -8, 8, 18, 10}, {-2, -5, -4, -1, 6, 14, 8}, {-12, -22, -22, -18, -8, 4, 4},
                               {0, 2, 8, 14, 24, 30, 18}, {0, 2, 4, 6, 12, 18, 10}, {-2, -5, -4, -1, 6, 14, 8}};
constant float TERM_V[7] = {0.0f, 0.42f, 0.60f, 0.74f, 0.84f, 0.93f, 1.0f};
constant float TERM_H[7] = {2, 8, 22, 46, 78, 165, 178};
inline int fxPal(constant FXU &U) { return clamp(int(U.pal + 0.5f), 0, 5); }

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
    b += 1.3f * lk * streakT.sample(fxLin, uv).rgb;
    // resplandor espectral: halo ancho anaranjado, borde rojo-magenta, núcleo claro
    float wide = g10T.sample(fxLin, uv).a;
    float3 mid = float3(g045T.sample(fxLin, uv).a, 0.75f * g028T.sample(fxLin, uv).a, 0.45f * g016T.sample(fxLin, uv).a);
    float core = g008T.sample(fxLin, uv).a;
    b += 0.6f * lk * (1.6f * wide * PAL_HALO[fxPal(U)] + 0.55f * mid + 0.15f * core * float3(1.0f, 0.95f, 0.9f));
    float cc = clamp((dot(b, FXW) - 1.0f) / 2.0f, 0.0f, 1.0f);
    b.r *= 1.0f - 0.08f * cc;
    float k = 0.55f;
    float3 t = b / (b + k) * (1.0f + k);
    outT.write(float4(clamp(fxL2S(clamp(t, float3(0.0f), float3(1.0f))), float3(0.0f), float3(1.0f)), 1.0f), gid);
}

constant float DZ_HIN[10]  = {0, 40, 70, 100, 160, 200, 240, 280, 320, 360};
constant float DZ_TL[7] = {0, 18, 32, 50, 62, 80, 100};

// 4) Color medido en las referencias: rojo, magenta, cian y azul (sin amarillo ni verde) o el de la paleta; lo casi gris se
//    tiñe según el brillo, luces color crema, más croma en los medios y negro teñido.
kernel void dreamColor(texture2d<float, access::read> sT [[texture(0)]],
                       texture2d<float, access::sample> sbT [[texture(1)]],      // la misma, σ 0,8 % (el color se decide en grande)
                       texture2d<float, access::write> outT [[texture(2)]],
                       constant FXU &U [[buffer(0)]],
                       uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    int p = fxPal(U);
    bool term = p == 5;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 s = sT.read(gid).rgb;
    float3 sb = sbT.sample(fxLin, uv).rgb;
    float vv = max(s.x, max(s.y, s.z));
    float3 hsb = fxRgb2Hsv(sb);
    float h0 = hsb.x, hh = h0, ss = hsb.y;
    float tgt = fxInterp(hh, p == 0 ? DZ_HIN : PAL_HIN, PAL_HOUT[p], 10);
    float d = fmod(tgt - hh + 540.0f, 360.0f) - 180.0f;
    hh = hh + (p == 0 ? 0.75f : 0.92f) * d;
    float neu = clamp(1.0f - ss / 0.09f, 0.0f, 1.0f);
    ss = 1.0f - pow(1.0f - clamp(ss, 0.0f, 1.0f), 3.8f);
    // con fríos verdes, los morados pasan por el gris (si no, salía un ribete magenta entre el verde y el rojo)
    if (p == 1 || p == 4 || term) ss *= 1.0f - 0.9f * fxSstep(268.0f, 294.0f, h0) * (1.0f - fxSstep(306.0f, 334.0f, h0));
    // y los amarillos verdosos también (si no, un cielo amarillo que pasa a azul dejaba un cerco verde)
    if (p > 0) ss *= 1.0f - 0.85f * fxSstep(66.0f, 78.0f, h0) * (1.0f - fxSstep(94.0f, 108.0f, h0));
    if (term) {     // las luces cálidas cambian de color con el brillo: rojo, naranja, amarillo, lima y turquesa
        float warm = max(1.0f - fxSstep(60.0f, 85.0f, h0), fxSstep(300.0f, 325.0f, h0));
        float vg = clamp(0.6f * vv + 0.4f * max(sb.x, max(sb.y, sb.z)), 0.0f, 1.0f);
        if (warm > 0.5f) hh = fxInterp(vg, TERM_V, TERM_H, 7);
        ss *= 1.0f - 0.55f * warm * fxSstep(0.72f, 1.0f, vg);
    }
    float3 r = fxHsv2Rgb(hh, clamp(ss, 0.0f, 1.0f), vv);
    float hiw = clamp((vv - 0.52f) / 0.48f, 0.0f, 1.0f) * (term ? 0.15f : 0.8f);
    r = r * (1.0f - hiw) + PAL_HI[p] * vv * hiw;
    float3 lab = fxRgb2Lab(r);
    float mw = clamp(lab.x / 12.0f, 0.0f, 1.0f) * clamp((80.0f - lab.x) / 25.0f, 0.0f, 1.0f);
    lab.yz *= 1.0f + 0.55f * mw;
    lab.y += fxInterp(lab.x, DZ_TL, PAL_TA[p], 7) * neu;
    lab.z += fxInterp(lab.x, DZ_TL, PAL_TB[p], 7) * neu;
    r = fxLab2Rgb(lab);
    r = PAL_FL[p] + (1.0f - PAL_FL[p]) * r;
    outT.write(float4(r, 1.0f), gid);
}

// ======================= DREAM 2 (0.39, medido sobre los 14 ejemplos) =======================
// La foto se separa en dos luces: la cálida (faros, lámparas, piel, sol) y la del ambiente (cielo, sombras). Cada una se desenfoca, pasa
// por su escala de color (la cálida sube de rojo oscuro a rojo, naranja, amarillo y menta; la del ambiente, de azul noche a azul claro) y
// las dos se SUMAN como luz: los violetas y magentas salen solos donde se cruzan. El negro queda levantado y algo cálido, y las luces más
// fuertes no llegan al blanco. Réplica de tools/looks/dream12.py. Paletas: el mismo orden que PAL_*.
constant float D2_L[18] = {0, 8, 12.5, 17.5, 22.5, 27.5, 32.5, 37.5, 42.5, 47.5, 52.5, 57.5, 62.5, 67.5, 72.5, 78, 84, 92};
constant float3 D2_WARM[6][18] = {
    {float3(0.0f, 0.0f, 0.0f), float3(0.00196f, -0.00057f, -0.0005f), float3(0.01486f, 0.00248f, 0.00283f), float3(0.04918f, 0.00457f, 0.00694f), float3(0.09429f, 0.00767f, 0.01014f), float3(0.1517f, 0.01208f, 0.011f), float3(0.22807f, 0.01711f, 0.01279f), float3(0.31745f, 0.02521f, 0.01372f), float3(0.43487f, 0.0346f, 0.01666f), float3(0.55438f, 0.05038f, 0.02093f), float3(0.65506f, 0.08171f, 0.02206f), float3(0.73507f, 0.1293f, 0.0244f), float3(0.77321f, 0.20673f, 0.03205f), float3(0.75019f, 0.31401f, 0.04698f), float3(0.69077f, 0.45865f, 0.08116f), float3(0.5935f, 0.59469f, 0.14246f), float3(0.42382f, 0.67755f, 0.29749f), float3(0.27711f, 0.66331f, 0.49539f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00564f, -0.00165f, -0.00074f), float3(0.01408f, 0.00023f, 0.00158f), float3(0.03979f, 0.00488f, 0.00799f), float3(0.08394f, 0.00879f, 0.01196f), float3(0.14649f, 0.0125f, 0.01501f), float3(0.22727f, 0.01684f, 0.01599f), float3(0.32886f, 0.02151f, 0.017f), float3(0.44865f, 0.02791f, 0.01839f), float3(0.53607f, 0.05131f, 0.02474f), float3(0.60141f, 0.0893f, 0.03594f), float3(0.63478f, 0.14528f, 0.05441f), float3(0.67184f, 0.21141f, 0.05933f), float3(0.69382f, 0.29251f, 0.06484f), float3(0.6775f, 0.39549f, 0.07755f), float3(0.63056f, 0.52679f, 0.13472f), float3(0.56123f, 0.68405f, 0.28463f), float3(0.45984f, 0.90246f, 0.72458f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00584f, -0.00165f, -0.00128f), float3(0.01758f, 0.00092f, 0.00143f), float3(0.04806f, 0.00445f, 0.00485f), float3(0.09713f, 0.00704f, 0.00747f), float3(0.1646f, 0.00931f, 0.01024f), float3(0.24874f, 0.01243f, 0.01341f), float3(0.34477f, 0.0185f, 0.01689f), float3(0.4545f, 0.02766f, 0.02066f), float3(0.56714f, 0.04375f, 0.02497f), float3(0.67404f, 0.06959f, 0.0342f), float3(0.76764f, 0.10786f, 0.05074f), float3(0.8059f, 0.16981f, 0.09343f), float3(0.83145f, 0.24503f, 0.14672f), float3(0.85601f, 0.33251f, 0.19254f), float3(0.86736f, 0.44533f, 0.26116f), float3(0.87647f, 0.58182f, 0.38568f), float3(0.91596f, 0.77261f, 0.68411f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00794f, 0.00121f, 0.0005f), float3(0.022f, 0.00502f, 0.00405f), float3(0.0568f, 0.00732f, 0.00697f), float3(0.10246f, 0.01103f, 0.00851f), float3(0.16214f, 0.01578f, 0.00969f), float3(0.23506f, 0.02248f, 0.01044f), float3(0.31341f, 0.03403f, 0.01173f), float3(0.39824f, 0.05081f, 0.0133f), float3(0.47261f, 0.07853f, 0.01524f), float3(0.54014f, 0.11655f, 0.01979f), float3(0.5961f, 0.16683f, 0.02819f), float3(0.64148f, 0.22932f, 0.04456f), float3(0.6869f, 0.30166f, 0.06774f), float3(0.73801f, 0.38249f, 0.10131f), float3(0.78978f, 0.48398f, 0.16306f), float3(0.84533f, 0.6084f, 0.27028f), float3(0.93772f, 0.7914f, 0.4901f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00695f, -0.00038f, 0.00069f), float3(0.02081f, 0.0034f, 0.00521f), float3(0.06089f, 0.00409f, 0.00849f), float3(0.11541f, 0.00518f, 0.00985f), float3(0.18801f, 0.00617f, 0.01018f), float3(0.27681f, 0.00839f, 0.00863f), float3(0.37357f, 0.01482f, 0.00631f), float3(0.47798f, 0.02622f, 0.00359f), float3(0.55601f, 0.05306f, 0.00335f), float3(0.60231f, 0.0978f, 0.00398f), float3(0.60697f, 0.16396f, 0.00612f), float3(0.57806f, 0.2499f, 0.00907f), float3(0.52582f, 0.35263f, 0.01889f), float3(0.43478f, 0.47594f, 0.05037f), float3(0.37131f, 0.60639f, 0.16471f), float3(0.328f, 0.74703f, 0.40258f), float3(0.36588f, 0.92437f, 0.83919f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00646f, -0.00192f, -0.00028f), float3(0.0154f, -0.00102f, 0.00194f), float3(0.05006f, 0.00087f, 0.00937f), float3(0.10117f, 0.00277f, 0.01272f), float3(0.17104f, 0.00447f, 0.01412f), float3(0.25941f, 0.00688f, 0.01186f), float3(0.35939f, 0.01248f, 0.00837f), float3(0.47065f, 0.02198f, 0.0042f), float3(0.56247f, 0.04498f, 0.0014f), float3(0.63566f, 0.0818f, 0.00125f), float3(0.68172f, 0.13549f, 0.00497f), float3(0.67567f, 0.21437f, 0.01056f), float3(0.6119f, 0.32053f, 0.02041f), float3(0.50485f, 0.44849f, 0.05295f), float3(0.37877f, 0.59745f, 0.16835f), float3(0.30275f, 0.74336f, 0.45046f), float3(0.3342f, 0.92096f, 0.90328f)}};
constant float3 D2_COOL[6][18] = {
    {float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 0.00346f), float3(0.00567f, 0.00457f, 0.01874f), float3(0.01184f, 0.01208f, 0.05201f), float3(0.0181f, 0.02276f, 0.09952f), float3(0.02527f, 0.03753f, 0.16077f), float3(0.03341f, 0.05934f, 0.2309f), float3(0.04253f, 0.08617f, 0.30197f), float3(0.05268f, 0.121f, 0.37383f), float3(0.06786f, 0.16231f, 0.44329f), float3(0.08726f, 0.21409f, 0.50138f), float3(0.11711f, 0.27401f, 0.55084f), float3(0.16432f, 0.33757f, 0.59633f), float3(0.23195f, 0.40341f, 0.64391f), float3(0.32683f, 0.47019f, 0.68637f), float3(0.44608f, 0.54288f, 0.72296f), float3(0.56725f, 0.62162f, 0.76832f), float3(0.67636f, 0.70656f, 0.81529f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00022f, -0.00049f, 0.00372f), float3(0.00135f, 0.00304f, 0.01131f), float3(0.0037f, 0.0133f, 0.03089f), float3(0.00576f, 0.02714f, 0.06052f), float3(0.0074f, 0.04526f, 0.10029f), float3(0.00955f, 0.06828f, 0.14781f), float3(0.01515f, 0.09627f, 0.20057f), float3(0.02357f, 0.12995f, 0.25989f), float3(0.0324f, 0.17101f, 0.32278f), float3(0.04762f, 0.21929f, 0.37984f), float3(0.07076f, 0.27543f, 0.42684f), float3(0.11256f, 0.33587f, 0.4741f), float3(0.16761f, 0.40273f, 0.52318f), float3(0.2423f, 0.4749f, 0.57311f), float3(0.34984f, 0.55984f, 0.63443f), float3(0.4944f, 0.66128f, 0.70721f), float3(0.63802f, 0.83318f, 0.88606f)},
    {float3(0.0f, 0.0f, 0.0f), float3(-0.00136f, -0.00046f, 0.00815f), float3(0.00163f, 0.00325f, 0.02535f), float3(0.00622f, 0.0107f, 0.06623f), float3(0.01395f, 0.02098f, 0.11441f), float3(0.02526f, 0.03424f, 0.17385f), float3(0.04344f, 0.05066f, 0.23954f), float3(0.06233f, 0.07272f, 0.3119f), float3(0.0833f, 0.10064f, 0.39135f), float3(0.11192f, 0.135f, 0.46226f), float3(0.15521f, 0.17492f, 0.5194f), float3(0.21592f, 0.22074f, 0.55797f), float3(0.30497f, 0.26753f, 0.60127f), float3(0.41283f, 0.31908f, 0.6465f), float3(0.54253f, 0.37523f, 0.69297f), float3(0.66395f, 0.45785f, 0.73649f), float3(0.79242f, 0.56692f, 0.78101f), float3(0.98582f, 0.72285f, 0.97141f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00099f, 0.00281f, 0.00513f), float3(0.00606f, 0.00875f, 0.01411f), float3(0.01297f, 0.01803f, 0.03005f), float3(0.02118f, 0.03099f, 0.05022f), float3(0.03079f, 0.04816f, 0.07588f), float3(0.04153f, 0.07034f, 0.10648f), float3(0.0584f, 0.09711f, 0.13806f), float3(0.08167f, 0.129f, 0.17137f), float3(0.11756f, 0.16535f, 0.20118f), float3(0.1647f, 0.20696f, 0.23018f), float3(0.22524f, 0.25398f, 0.25742f), float3(0.30577f, 0.30521f, 0.28186f), float3(0.40012f, 0.36274f, 0.3076f), float3(0.50628f, 0.4277f, 0.33617f), float3(0.61799f, 0.51242f, 0.38748f), float3(0.74631f, 0.61897f, 0.45739f), float3(0.93245f, 0.78263f, 0.59259f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.0002f, 0.00142f, 0.00277f), float3(0.00326f, 0.00819f, 0.00946f), float3(0.00555f, 0.01938f, 0.02007f), float3(0.00819f, 0.03457f, 0.03462f), float3(0.01189f, 0.05423f, 0.05298f), float3(0.01913f, 0.07844f, 0.07377f), float3(0.03008f, 0.10766f, 0.09858f), float3(0.04504f, 0.14245f, 0.12759f), float3(0.06696f, 0.18284f, 0.15848f), float3(0.09477f, 0.22938f, 0.19567f), float3(0.1295f, 0.28232f, 0.24024f), float3(0.1704f, 0.34278f, 0.28998f), float3(0.21969f, 0.41062f, 0.34639f), float3(0.28064f, 0.4854f, 0.41084f), float3(0.37503f, 0.57217f, 0.49287f), float3(0.50487f, 0.67501f, 0.59513f), float3(0.64952f, 0.84854f, 0.75474f)},
    {float3(0.0f, 0.0f, 0.0f), float3(0.00056f, -0.00074f, 0.00539f), float3(0.00329f, 0.00127f, 0.01496f), float3(0.01198f, 0.00889f, 0.0421f), float3(0.02173f, 0.01979f, 0.07814f), float3(0.0327f, 0.03459f, 0.12328f), float3(0.04398f, 0.05487f, 0.17114f), float3(0.05863f, 0.07994f, 0.22617f), float3(0.07644f, 0.11047f, 0.28897f), float3(0.0968f, 0.14793f, 0.35354f), float3(0.12222f, 0.19287f, 0.41362f), float3(0.15329f, 0.24615f, 0.46562f), float3(0.19341f, 0.30762f, 0.50763f), float3(0.24268f, 0.37694f, 0.54942f), float3(0.30808f, 0.45266f, 0.59149f), float3(0.40678f, 0.54061f, 0.64903f), float3(0.53971f, 0.64573f, 0.71959f), float3(0.69145f, 0.815f, 0.90053f)}};
constant float3 D2_BLK[6] = {float3(0.10588f, 0.09804f, 0.08627f), float3(0.09804f, 0.11373f, 0.09804f), float3(0.11765f, 0.09804f, 0.0902f), float3(0.09412f, 0.06667f, 0.0549f), float3(0.07843f, 0.08627f, 0.06275f), float3(0.11373f, 0.11373f, 0.10196f)};          // el negro (sRGB)
constant float3 D2_H1[6] = {float3(1.0f, 0.2f, 0.05f), float3(1.0f, 0.22f, 0.05f), float3(1.0f, 0.18f, 0.08f), float3(1.0f, 0.26f, 0.04f), float3(1.0f, 0.2f, 0.04f), float3(1.0f, 0.16f, 0.05f)};   // halo cercano
constant float3 D2_H2[6] = {float3(1.0f, 0.09f, 0.12f), float3(1.0f, 0.12f, 0.1f), float3(1.0f, 0.08f, 0.2f), float3(1.0f, 0.16f, 0.05f), float3(1.0f, 0.1f, 0.08f), float3(1.0f, 0.07f, 0.12f)};   // medio
constant float3 D2_H3[6] = {float3(1.0f, 0.09f, 0.24f), float3(1.0f, 0.14f, 0.22f), float3(1.0f, 0.08f, 0.34f), float3(1.0f, 0.14f, 0.08f), float3(1.0f, 0.1f, 0.14f), float3(1.0f, 0.07f, 0.24f)};   // ancho
constant float3 D2_SL[6] = {float3(60.0f, 14.7f, 12.0f), float3(60.0f, 14.7f, 12.0f), float3(60.0f, 14.7f, 12.0f), float3(60.0f, 14.7f, 12.0f), float3(60.0f, 14.7f, 12.0f), float3(65.0f, 16.5f, 14.0f)};   // claridad de la luz cálida: punto, pendiente y extra de lo blanco
constant float D2_GR[6] = {1.08f, 1.05f, 0.92f, 1.12f, 1.1f, 1.12f};
inline float3 d2Ramp(float L, constant float3 *t) {
    if (L <= D2_L[0]) return t[0];
    for (int i = 1; i < 18; i++) {
        if (L <= D2_L[i]) return mix(t[i - 1], t[i], (L - D2_L[i - 1]) / (D2_L[i] - D2_L[i - 1]));
    }
    return t[17];
}

// 1) Luz lineal con la exposición y el balance de la foto en su sitio.
kernel void d2Light(texture2d<float, access::sample> inT [[texture(0)]],
                    texture2d<float, access::write> outT [[texture(1)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 c = clamp(fxClean(inT.sample(fxLin, uv).rgb), float3(0.0f), float3(1.0f));
    outT.write(float4(fxS2L(c) * U.anchor * float3(U.wbR, U.wbG, U.wbB), 1.0f), gid);
}

// cuánto brilla un punto (el follaje, menos) y cuánto tiene de verde
inline float2 d2Value(float3 c) {
    float mx = max(max(c.x, max(c.y, c.z)), 1e-4f);
    float gr = fxSstep(-0.10f, 0.25f, (c.y - c.x) / mx) * fxSstep(0.10f, 0.50f, (c.y - c.z) / mx);
    return float2((0.6f * dot(c, FXW) + 0.4f * mx) * (1.0f - 0.55f * gr), gr);
}
// cuánto tiene un punto de luz cálida (0…1). Con el balance hecho (así destaca lo cálido de una foto toda anaranjada) y, si brilla, también
// con su color de verdad: la piel, la luna o un letrero rosa siguen siendo cálidos aunque el resto de la foto lo sea más.
inline float d2Warm(float3 c, float2 q, constant FXU &U) {
    float mx = max(max(c.x, max(c.y, c.z)), 1e-4f);
    float om = max(fxSstep(U.warm0, U.warm0 + 0.50f, (c.x - c.z) / mx), 0.85f * fxSstep(0.22f, 0.75f, (c.x - c.y) / mx));
    float3 o = c / float3(U.wbR, U.wbG, U.wbB);
    float mo = max(max(o.x, max(o.y, o.z)), 1e-4f);
    float own = max(fxSstep(0.10f, 0.44f, (o.x - o.z) / mo), fxSstep(0.40f, 0.85f, (o.x - o.y) / mo)) * fxSstep(0.25f, 0.70f, q.x);
    return max(om, 0.92f * own) * (1.0f - 0.40f * q.y);
}
// el brillo y, de él, lo que es cálido (para saber qué hay alrededor de cada punto)
kernel void d2Bright(texture2d<float, access::read> linT [[texture(0)]],
                     texture2d<float, access::write> outT [[texture(1)]],
                     constant FXU &U [[buffer(0)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float3 c = max(fxClean(linT.read(gid).rgb), float3(0.0f));
    float2 q = d2Value(c);
    float v = min(q.x, 1.5f);
    outT.write(float4(v, v * d2Warm(c, q, U), 0.0f, 1.0f), gid);
}

// 2) Las dos luces de cada punto. x: raíz de la cálida, raíz de la del ambiente, lo blanco de la cálida, cálida · y: las raíces, tono
//    propio del ambiente (morado o verdoso) y su peso · z: cálida y ambiente, para los halos.
kernel void d2Split(texture2d<float, access::read> linT [[texture(0)]],
                    texture2d<float, access::sample> surT [[texture(1)]],      // el brillo de alrededor, σ 5 %
                    texture2d<float, access::write> xT [[texture(2)]],
                    texture2d<float, access::write> yT [[texture(3)]],
                    texture2d<float, access::write> zT [[texture(4)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= xT.get_width() || gid.y >= xT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(xT.get_width(), xT.get_height());
    float3 c = max(fxClean(linT.read(gid).rgb), float3(0.0f));
    float mx = max(max(c.x, max(c.y, c.z)), 1e-4f);
    float2 q = d2Value(c);
    float v = q.x;
    float om = d2Warm(c, q, U);
    float br = c.z / max(c.x, 1e-4f);
    // una luz pequeña y mucho más brillante que su alrededor es luz, sea del color que sea
    float2 sur = surT.sample(fxLin, uv).rg;
    float pk = fxSstep(1.5f, 3.7f, v / (sur.x + 0.05f)) * fxSstep(0.45f, 0.95f, v);
    om = max(om, 0.85f * pk);
    // lo quemado (blanco) toma el color de lo que tiene alrededor: el sol o una bombilla son cálidos aunque su centro salga blanco
    float3 oc = c / float3(U.wbR, U.wbG, U.wbB);
    float hue = (oc.x - oc.z) / max(max(oc.x, max(oc.y, oc.z)), 1e-4f);                      // más de cero, cálido; menos, frío
    float burnt = fxSstep(0.60f, 1.0f, v) * fxSstep(0.05f, 0.24f, sur.y / (sur.x + 0.02f)) * fxSstep(-0.35f, -0.05f, hue) * (1.0f - fxSstep(0.22f, 0.42f, hue));
    om = max(om, 0.95f * burnt);
    float lamp = max(pk, burnt * fxSstep(1.2f, 2.3f, v / (sur.x + 0.05f)));                 // una superficie grande y clara no es una lámpara
    pk = max(pk, burnt);
    // lo claro y cálido pero poco teñido (la piel) se queda en naranjas: ni amarillo ni verdoso
    float pale = (1.0f - lamp) * (1.0f - burnt) * (1.0f - fxSstep(0.42f, 0.72f, hue)) * fxSstep(0.30f, 0.80f, v);
    float ew = v * (1.0f - 0.55f * pale) * (0.86f + 0.14f * lamp + 3.2f * fxSstep(0.70f, 1.15f, v) * (0.14f + 0.86f * lamp)) * om;
    float ec = min(v * U.lift, 1.3f) * (1.0f - om * (1.0f - 0.70f * clamp(br, 0.0f, 1.0f) * (1.0f - max(pk, 0.7f * pale))));
    float vi = clamp((c.x - c.y) / mx, -0.5f, 0.5f) * (1.0f - om);
    ew = min(ew, 600.0f);
    float sw = sqrt(ew), sc = sqrt(max(ec, 0.0f));
    xT.write(float4(sw, sc, ew * (1.0f - pale) * clamp(br - 0.25f, 0.0f, 0.75f) / 0.75f, ew), gid);
    yT.write(float4(sw, sc, vi * ec, (1.0f - om) * ec), gid);
    zT.write(float4(ew, min(ec, 1.0f), 0.0f, 1.0f), gid);
}

// 3) Las dos escalas de color, sumadas, con el halo rojizo de lo que brilla.
kernel void d2Color(texture2d<float, access::sample> aT [[texture(0)]],        // las dos luces, σ 1,3 %
                    texture2d<float, access::sample> bT [[texture(1)]],        // σ 2,7 %
                    texture2d<float, access::sample> n1T [[texture(2)]],       // σ 3 %, 7 % y 17 %
                    texture2d<float, access::sample> n2T [[texture(3)]],
                    texture2d<float, access::sample> n3T [[texture(4)]],
                    texture2d<float, access::sample> nearT [[texture(5)]],     // casi sin desenfocar (el sujeto nítido)
                    texture2d<float, access::sample> maskT [[texture(6)]],
                    texture2d<float, access::write> outT [[texture(7)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    int p = clamp(int(U.pal + 0.5f), 0, 5);
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float4 a = aT.sample(fxLin, uv), b = bT.sample(fxLin, uv);
    float2 n1 = n1T.sample(fxLin, uv).rg, n2 = n2T.sample(fxLin, uv).rg, n3 = n3T.sample(fxLin, uv).rg;
    float2 q = float2(mix(a.x, b.x, fxSstep(0.30f, 1.5f, b.x)), mix(a.y, b.y, fxSstep(0.45f, 1.10f, b.y)));      // cuanto más brilla, más se abre
    float sp = fxPersonSoft(maskT, uv, U, 0.004f) * U.sharp, lk = 1.0f - 0.7f * sp;
    if (sp > 0.001f) q = mix(q, nearT.sample(fxLin, uv).rg, sp);
    float w = q.x * q.x, c = q.y * q.y;
    float T = w + lk * (0.15f * n1.x + 0.035f * n2.x);
    // la luz cálida: claridad según cuánta hay (cada doble sube lo mismo), y un poco más si es blanca
    float Lw = D2_SL[p].x + D2_SL[p].y * log2(max(T, 1e-4f));
    Lw = 6.0f * log(1.0f + exp(clamp(Lw / 6.0f, -30.0f, 30.0f)));
    Lw = min(Lw + D2_SL[p].z * (a.z / max(a.w, 1e-3f)) * fxSstep(44.0f, 72.0f, Lw), 91.0f);
    // el ambiente: cede donde manda la luz cálida, y se oscurece hacia las esquinas
    c *= 1.0f - 0.42f * fxSstep(0.03f, 0.40f, T) - 0.45f * fxSstep(0.40f, 1.6f, T);
    float yc = 0.40f * pow(max(c, 1e-6f), 1.20f);
    float Lc = yc > 0.008856f ? 116.0f * pow(yc, 1.0f / 3.0f) - 16.0f : 903.3f * yc;
    float rr = length((uv - 0.5f) * 2.0f) / 1.414f;
    Lc = min(Lc, 80.0f) * (1.0f - 0.34f * pow(clamp(rr - 0.20f, 0.0f, 1.0f), 1.4f));
    float3 cool = d2Ramp(Lc, D2_COOL[p]);
    float ly = dot(cool, FXW), t = clamp(b.z / max(b.w, 1e-3f) * 2.2f, -0.45f, 0.6f);
    cool = max(cool + float3(0.55f, -0.20f, 0.02f) * (t * ly * 1.1f), float3(0.0f));
    cool *= ly / max(dot(cool, FXW), 1e-5f);
    // el halo: rojizo, y más ancho donde hay aire claro alrededor
    float air = 0.25f + 0.75f * fxSstep(0.02f, 0.25f, n1.y);
    float3 red = lk * (0.05f * n1.x * D2_H1[p] + 0.085f * n2.x * D2_H2[p] + 0.22f * n3.x * air * D2_H3[p]);
    float3 o = max(cool + d2Ramp(Lw, D2_WARM[p]) + red, float3(0.0f));
    float m = max(o.x, max(o.y, o.z)), kn = 0.50f;
    if (m > kn) o *= (kn + (1.0f - kn) * tanh(min((m - kn) / (1.0f - kn) / 1.7f, 9.0f))) / m;
    float3 s = fxL2S(o + fxS2L(D2_BLK[p]));
    outT.write(float4(clamp(fxClean(s), float3(0.0f), float3(1.0f)), 1.0f), gid);
}

// 5) La sombra del sujeto encima de la escena ya revelada. Nunca es más clara que lo que tiene detrás.
kernel void ghostPut(texture2d<float, access::read> colT [[texture(0)]],
                     texture2d<float, access::sample> wrapT [[texture(1)]],    // la escena muy desenfocada (luz que rodea)
                     texture2d<float, access::sample> d1T [[texture(2)]],
                     texture2d<float, access::sample> d2T [[texture(3)]],
                     texture2d<float, access::write> outT [[texture(4)]],
                     texture2d<float, access::sample> backT [[texture(5)]],    // (Dream 2) la silueta muy abierta
                     texture2d<float, access::sample> hueT [[texture(6)]],     // (Dream 2) el color de la escena, aún más desenfocado
                     constant FXU &U [[buffer(0)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 r = clamp(colT.read(gid).rgb, float3(0.0f), float3(1.0f));
    if (U.kind > 1.5f) {      // sobre un fondo casi negro la sombra no se distinguía: un poco de luz detrás, del color de la escena
        float3 h = max(hueT.sample(fxLin, uv).rgb, float3(0.0f)), w = wrapT.sample(fxLin, uv).rgb;
        float3 c = max(fxL2S(d2Ramp(46.0f, D2_COOL[fxPal(U)])), float3(0.0f));
        h = mix(h / max(max(h.x, max(h.y, h.z)), 1e-3f), c / max(max(c.x, max(c.y, c.z)), 1e-3f), 0.85f);
        float dark = 1.0f - fxSstep(0.08f, 0.26f, dot(w, FXW));
        r += (1.0f - r) * h * h * (0.26f * dark * fxSstep(0.02f, 0.42f, backT.sample(fxLin, uv).r) * clamp(U.sil, 0.0f, 1.0f));
    }
    float v = clamp((uv.y - U.ghostY0) / max(U.ghostY1 - U.ghostY0, 1e-3f), 0.0f, 1.0f);
    float k = 0.45f + 0.45f * v * v;
    float D = clamp(1.08f * mix(d1T.sample(fxLin, uv).r, d2T.sample(fxLin, uv).r, k), 0.0f, 1.0f);
    float3 fl = U.kind > 1.5f ? D2_BLK[fxPal(U)] * 0.96f : PAL_FL[fxPal(U)] * 1.25f + 0.012f;
    float3 sh = min(fl + 0.06f * wrapT.sample(fxLin, uv).rgb, r);
    float o = D * pow(clamp(U.sil, 0.0f, 1.0f), 0.65f) * 0.97f;
    outT.write(float4(fxL2S(mix(fxS2L(r), fxS2L(sh), o)), 1.0f), gid);
}

// ======================= IMPRESO 70 =======================
// Como en las referencias: primero se pinta el cielo, después se mueve la cámara (se barre toda la escena, con el sujeto
// quieto) y al final van la halación, el papel y su grano.

// Cielos: (altura 0 = horizonte … 1 = arriba, color sRGB 0–255). 0 rosa · 1 clásico · 2 petróleo · 3 violeta · 4 brasa ·
// 5 esmeralda · 6 térmico · 7 pastel.
constant float4 SKY_K[8][8] = {
    {float4(0, 226, 100, 118), float4(0.35f, 221, 105, 122), float4(0.6f, 196, 116, 128), float4(1, 150, 124, 140), float4(2, 150, 124, 140), float4(3, 150, 124, 140), float4(4, 150, 124, 140), float4(5, 150, 124, 140)},
    {float4(0, 253, 130, 130), float4(0.15f, 250, 138, 108), float4(0.3f, 230, 150, 66), float4(0.42f, 192, 154, 66), float4(0.55f, 128, 156, 82), float4(0.68f, 94, 152, 98), float4(0.82f, 82, 142, 134), float4(1, 74, 134, 162)},
    {float4(0, 250, 206, 150), float4(0.16f, 244, 150, 112), float4(0.32f, 218, 98, 92), float4(0.48f, 150, 104, 110), float4(0.64f, 84, 128, 130), float4(0.8f, 40, 112, 120), float4(1, 24, 82, 100), float4(2, 24, 82, 100)},
    {float4(0, 255, 184, 132), float4(0.16f, 250, 132, 132), float4(0.32f, 222, 92, 146), float4(0.48f, 166, 84, 166), float4(0.64f, 112, 84, 170), float4(0.8f, 70, 78, 156), float4(1, 44, 62, 122), float4(2, 44, 62, 122)},
    {float4(0, 255, 216, 116), float4(0.18f, 252, 166, 66), float4(0.36f, 236, 104, 54), float4(0.54f, 200, 60, 64), float4(0.72f, 142, 44, 72), float4(0.86f, 104, 42, 74), float4(1, 72, 38, 66), float4(2, 72, 38, 66)},
    {float4(0, 252, 226, 138), float4(0.18f, 206, 210, 104), float4(0.36f, 130, 188, 98), float4(0.54f, 66, 160, 108), float4(0.72f, 34, 130, 116), float4(0.86f, 28, 104, 116), float4(1, 30, 78, 102), float4(2, 30, 78, 102)},
    {float4(0, 128, 226, 214), float4(0.14f, 170, 222, 140), float4(0.28f, 222, 218, 84), float4(0.42f, 252, 182, 62), float4(0.56f, 242, 116, 50), float4(0.7f, 206, 66, 62), float4(0.85f, 142, 54, 98), float4(1, 84, 54, 116)},
    {float4(0, 255, 176, 180), float4(0.2f, 255, 202, 160), float4(0.4f, 244, 230, 176), float4(0.6f, 184, 220, 186), float4(0.8f, 156, 204, 220), float4(1, 172, 170, 216), float4(2, 172, 170, 216), float4(3, 172, 170, 216)}};
inline float3 fxSkyRgb(int p, float t) {
    for (int i = 1; i < 8; i++) {
        float4 a = SKY_K[p][i - 1], b = SKY_K[p][i];
        if (t <= b.x || i == 7) return mix(a.yzw, b.yzw, clamp((t - a.x) / max(b.x - a.x, 1e-4f), 0.0f, 1.0f)) / 255.0f;
    }
    return float3(0.5f);
}

// 2) Brillo de la imagen apenas suavizada (para buscar luces pequeñas).
kernel void impPeakY(texture2d<float, access::read> pkT [[texture(0)]],
                     texture2d<float, access::write> outT [[texture(1)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    outT.write(float4(dot(fxClean(pkT.read(gid).rgb), FXW)), gid);
}

// 3) Recorte fino del cielo: la CPU dice qué zonas son cielo y de qué color; aquí se decide píxel a píxel por parecido
//    (postes, ramas y tejados salen nítidos). Salida: cielo, (libre), brillo, (luna: la pone impMoon).
kernel void impSky(texture2d<float, access::sample> workT [[texture(0)]],
                   texture2d<float, access::sample> locT [[texture(1)]],      // color del cielo en cada zona (Lab) y cielo seguro
                   texture2d<float, access::sample> reachT [[texture(2)]],    // hasta dónde puede llegar
                   texture2d<float, access::write> outT [[texture(3)]],
                   texture2d<float, access::sample> goneT [[texture(4)]],     // el fondo de entre los pelos
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 f = fxRgb2Lab(fxClean(workT.sample(fxLin, uv).rgb));
    if (U.skyOn < 0.5f) { outT.write(float4(0.0f, 0.0f, f.x, 0.0f), gid); return; }
    float4 loc = locT.sample(fxLin, uv);
    float rt = f.x / max(loc.x, 4.0f);
    float3 df = f - loc.xyz;
    float dist = sqrt(df.x * df.x + 0.5f * (df.y * df.y + df.z * df.z));
    float a = max(loc.w * fxSstep(0.45f, 0.68f, rt),
                  (1.0f - fxSstep(13.0f, 24.0f, dist)) * fxSstep(0.6f, 0.8f, rt) * reachT.sample(fxLin, uv).r);
    a = clamp(max(a, goneT.sample(fxLin, uv).r * fxSstep(0.0f, 0.02f, U.hair)), 0.0f, 1.0f);
    outT.write(float4(a, 0.0f, f.x, 0.0f), gid);
}

// 3a) La pared (o el cielo) que se ve entre los pelos: la máscara del sujeto los lleva dentro, y al pintar el fondo se quedaba ese trozo
//     del color de antes. Se busca lo que es del color del fondo, cerca del borde y en trozos finos, y se quita de la máscara.
kernel void hairLike(texture2d<float, access::read> photoT [[texture(0)]],
                     texture2d<float, access::sample> locT [[texture(1)]],      // color del fondo en cada zona (Lab)
                     texture2d<float, access::read> maskT [[texture(2)]],
                     texture2d<float, access::sample> farT [[texture(3)]],      // la máscara, σ 3,5 %
                     texture2d<float, access::write> outT [[texture(4)]],       // parecido al fondo, máscara
                     texture2d<float, access::write> wallT [[texture(5)]],      // fondo dentro de la máscara, cerca del borde
                     texture2d<float, access::sample> far2T [[texture(6)]],     // la máscara, σ 7 %
                     constant FXU &U [[buffer(0)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 loc = locT.sample(fxLin, uv).xyz, d = fxRgb2Lab(fxClean(photoT.read(gid).rgb)) - loc;
    // una pared de color se reconoce aunque esté en sombra; en una gris hay que afinar más
    float v = fxSstep(10.0f, 32.0f, length(loc.yz)), dl = d.x / (d.x < 0.0f ? 5.0f + 15.0f * v : 5.0f + 9.0f * v), dc = length(d.yz) / (4.0f + 13.0f * v);
    float like = 1.0f - fxSstep(0.7f, 1.25f, sqrt(dl * dl + dc * dc)), m = maskT.read(gid).r;
    // con una pared de color que el sujeto no lleva, lo que se le parece es pared, aunque el hueco sea grande o quede más adentro
    float sure = like * m * v * (1.0f - fxSstep(0.90f, 0.995f, far2T.sample(fxLin, uv).r)) * U.hair;
    outT.write(float4(like, m, sure, 1.0f), gid);
    wallT.write(float4(like * m * (1.0f - fxSstep(0.88f, 0.99f, farT.sample(fxLin, uv).r)) * U.hair), gid);
}
kernel void hairEdge(texture2d<float, access::read> aT [[texture(0)]],
                     texture2d<float, access::read> bT [[texture(1)]],          // lo mismo, σ 0,4 %
                     texture2d<float, access::write> outT [[texture(2)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float4 a = aT.read(gid);
    outT.write(float4(fabs(a.r - bT.read(gid).r) * a.g, a.g, 0.0f, 1.0f), gid);
}
kernel void hairPut(texture2d<float, access::read> maskT [[texture(0)]],
                    texture2d<float, access::read> wallT [[texture(1)]],
                    texture2d<float, access::read> thick1T [[texture(2)]],      // los trozos gruesos (no son huecos entre pelos): 2 % y 6 %
                    texture2d<float, access::read> thick2T [[texture(3)]],
                    texture2d<float, access::sample> nearT [[texture(4)]],      // la máscara, σ 1 %
                    texture2d<float, access::sample> edgeT [[texture(5)]],      // cuánto borde fino hay alrededor
                    texture2d<float, access::write> outT [[texture(6)]],
                    texture2d<float, access::read> likeT [[texture(8)]],        // (azul) lo que es pared seguro
                    texture2d<float, access::write> goneT [[texture(7)]],       // lo que se ha quitado: es fondo, y se pinta como él
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height()), e = edgeT.sample(fxLin, uv).rg;
    float rim = (1.0f - fxSstep(0.90f, 0.99f, nearT.sample(fxLin, uv).r)) * (1.0f - clamp(thick1T.read(gid).r, 0.0f, 1.0f));
    float strands = fxSstep(0.05f, 0.11f, e.x / max(e.y, 0.2f)) * (1.0f - clamp(thick2T.read(gid).r, 0.0f, 1.0f));
    float gone = max(wallT.read(gid).r * max(rim, strands), likeT.read(gid).b);
    outT.write(float4(clamp(maskT.read(gid).r - gone, 0.0f, 1.0f)), gid);
    goneT.write(float4(clamp(gone, 0.0f, 1.0f)), gid);
}

// 3b) La luna, el sol y las estrellas: claros, compactos y rodeados de cielo. Se apartan para que el cielo pintado no los tape y
//     se vuelven a poner al final, quietos. La CPU encuentra los grandes (SkyFinder); las estrellas salen aquí, píxel a píxel.
kernel void impBright(texture2d<float, access::read> skyT [[texture(0)]],
                      texture2d<float, access::write> outT [[texture(1)]],
                      uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    outT.write(float4(skyT.read(gid).b), gid);
}
kernel void impSpeck(texture2d<float, access::read> brightT [[texture(0)]],
                     texture2d<float, access::read> openT [[texture(1)]],         // el brillo sin lo pequeño y claro
                     texture2d<float, access::write> outT [[texture(2)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    outT.write(float4(max(brightT.read(gid).r - openT.read(gid).r, 0.0f)), gid);
}
// Salida: cielo, brillo · luna, brillo, luna o estrella.
kernel void impMoon(texture2d<float, access::read> skyT [[texture(0)]],
                    texture2d<float, access::sample> speckT [[texture(1)]],
                    texture2d<float, access::sample> noiseT [[texture(2)]],       // lo mismo muy suavizado: lo que pone el ruido de la foto
                    texture2d<float, access::sample> nearT [[texture(3)]],        // el cielo, σ 1,2 %
                    texture2d<float, access::sample> locT [[texture(4)]],
                    texture2d<float, access::sample> moonT [[texture(5)]],
                    texture2d<float, access::write> outT [[texture(6)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float4 s = skyT.read(gid);
    float sk = speckT.sample(fxLin, uv).r, locL = locT.sample(fxLin, uv).x;
    float star = fxSstep(7.0f, 20.0f, sk - 2.5f * noiseT.sample(fxLin, uv).r)
               * fxSstep(0.975f, 0.995f, nearT.sample(fxLin, uv).r) * (1.0f - fxSstep(U.yh - 0.03f, U.yh, uv.y))
               * (1.0f - fxSstep(44.0f, 56.0f, locL));              // de día no hay estrellas: son claros de las nubes
    if (star > 0.0f) {                                              // un cable iluminado sigue por los dos lados; una estrella, no
        float2 px = float2(1.0f, U.workW / U.workH) * 0.0065f;
        float line = 0.0f;
        for (int i = 0; i < 12; i++) {
            float2 d = float2(cos(float(i) * 0.2618f), sin(float(i) * 0.2618f)) * px;
            line = max(line, min(speckT.sample(fxLin, uv + d).r, speckT.sample(fxLin, uv - d).r));
        }
        star *= 1.0f - fxSstep(0.05f, 0.22f, (line - 1.5f * noiseT.sample(fxLin, uv).r) / max(sk, 1.0f));
    }
    float2 mo = moonT.sample(fxLin, uv).rg;
    float moon = clamp(mo.x, 0.0f, 1.0f) * fxSstep(0.34f, 0.66f, (s.b - locL) / max(mo.y, 8.0f));
    float a = max(star, moon);
    outT.write(float4(s.r, s.b * a, s.b, a), gid);
}
// El cielo sin la luna ni su resplandor (para el brillo medio de alrededor): peso, brillo · peso, lejos de la luna.
kernel void impFar(texture2d<float, access::read> skyT [[texture(0)]],
                   texture2d<float, access::sample> s012T [[texture(1)]],         // σ 1,2 %
                   texture2d<float, access::write> outT [[texture(2)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float4 s = skyT.read(gid);
    float away = 1.0f - fxSstep(0.01f, 0.12f, s012T.sample(fxLin, uv).a);
    outT.write(float4(s.r * away, s.b * s.r * away, away, 1.0f), gid);
}

constant float IMP_HIN[12]  = {0, 30, 60, 90, 120, 160, 200, 240, 270, 300, 330, 360};
constant float IMP_HOUT[12] = {16, 34, 58, 84, 122, 150, 205, 226, 240, 330, 366, 376};
constant float IMP_CL[11] = {0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100};
constant float IMP_CM[11] = {4, 6, 10, 24, 36, 54, 68, 76, 72, 55, 22};
constant float IMP_PL[5] = {0, 30, 60, 80, 100};
constant float IMP_PA[5] = {1.5f, 4.0f, 4.0f, 3.0f, 1.0f};
constant float IMP_PB[5] = {3.0f, 10.0f, 16.0f, 24.0f, 16.0f};

// tintas de imprenta en LCh; lo casi gris se vuelve azul petróleo cerca del cielo (montes, edificios lejanos) y oliva o tierra lejos
inline float3 impInkLab(float3 s, float near) {
    float3 lab = fxRgb2Lab(s);
    float C = length(lab.yz), L = lab.x;
    // en blanco o gris puro no hay matiz: con las matemáticas rápidas de Metal atan2(0, 0) da NaN y el píxel salía negro
    float H = C > 1e-3f ? fmod(atan2(lab.z, lab.y) * 57.29578f + 360.0f, 360.0f) : 0.0f;
    float d = fmod(fxInterp(H, IMP_HIN, IMP_HOUT, 12) - H + 540.0f, 360.0f) - 180.0f;
    float Hn = (H + 0.85f * d) * 0.01745329f;
    float cm = fxInterp(L, IMP_CL, IMP_CM, 11);
    float Cn = cm * tanh(min(C * 2.2f / max(cm, 1e-3f), 9.0f));   // con matemáticas rápidas tanh de valores grandes da NaN
    Cn *= 1.0f - 0.5f * fxSstep(255.0f, 280.0f, H) * (1.0f - fxSstep(290.0f, 318.0f, H));
    float neu = clamp(1.0f - C / 14.0f, 0.0f, 1.0f);
    float cool = near * fxSstep(12.0f, 30.0f, L) * (1.0f - fxSstep(58.0f, 82.0f, L));
    float a = Cn * cos(Hn) + neu * (fxInterp(L, IMP_PL, IMP_PA, 5) * (1.0f - cool) - 11.0f * cool);
    float b = Cn * sin(Hn) + neu * (fxInterp(L, IMP_PL, IMP_PB, 5) * (1.0f - cool) - 12.0f * cool);
    return float3(L, a, b);
}

// 4) La escena con sus tintas (para el sujeto) y la misma con el cielo pintado (para el fondo), las dos en luz lineal.
kernel void impInk(texture2d<float, access::read> linT [[texture(0)]],
                   texture2d<float, access::sample> skyT [[texture(1)]],
                   texture2d<float, access::sample> s004T [[texture(2)]],     // el cielo desenfocado: σ 0,4 %, 9 % y 12 %
                   texture2d<float, access::sample> s09T [[texture(3)]],
                   texture2d<float, access::sample> s12T [[texture(4)]],
                   texture2d<float, access::write> subT [[texture(5)]],
                   texture2d<float, access::write> outT [[texture(6)]],
                   texture2d<float, access::sample> farT [[texture(7)]],
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 x = max(fxClean(linT.read(gid).rgb), float3(0.0f));
    float3 s = fxL2S(clamp(x / (x + 0.62f) * 1.62f, float3(0.0f), float3(1.0f)));
    float near = U.skyOn > 0.5f ? clamp(s12T.sample(fxLin, uv).r * 2.2f, 0.0f, 1.0f) : 0.35f;
    float3 lab = impInkLab(s, near);
    float3 sub = fxS2L(fxClean(fxLab2Rgb(impInkLab(s, 0.0f))));                 // el sujeto, sin el azul de lo lejano
    subT.write(float4(sub, 1.0f), gid);
    if (U.skyOn < 0.5f) { outT.write(float4(fxS2L(fxClean(fxLab2Rgb(lab))), 1.0f), gid); return; }
    float ws = clamp(skyT.sample(fxLin, uv).r, 0.0f, 1.0f);
    float t = clamp((U.yh - uv.y) / max(U.yh, 1e-3f), 0.0f, 1.0f);
    float3 g = fxRgb2Lab(fxSkyRgb(clamp(int(U.pal + 0.5f), 0, 7), t));
    float4 q = s09T.sample(fxLin, uv);
    float rel = 0.62f * clamp(s004T.sample(fxLin, uv).b - q.g / max(q.r, 1e-3f), -20.0f, 20.0f);     // de las nubes, solo el relieve
    g.x += rel > 0.0f ? rel * farT.sample(fxLin, uv).b : rel;                   // (el resplandor de la luna no cuenta como nube)
    outT.write(float4(fxS2L(fxClean(fxLab2Rgb(mix(lab, g, ws)))), 1.0f), gid);
}

// 5) Luces pequeñas y mucho más brillantes que su alrededor: tinta ámbar; los rojos y verdes vivos se quedan en su color.
kernel void impLights(texture2d<float, access::read> pkT [[texture(0)]],
                      texture2d<float, access::read> ypT [[texture(1)]],
                      texture2d<float, access::read> openT [[texture(2)]],
                      texture2d<float, access::sample> workB [[texture(3)]],    // la foto, σ 0,4 %
                      texture2d<float, access::sample> skyT [[texture(4)]],
                      texture2d<float, access::sample> sky2T [[texture(5)]],    // el cielo, σ 1,2 %
                      texture2d<float, access::write> outT [[texture(6)]],
                      uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 pk = max(fxClean(pkT.read(gid).rgb), float3(0.0f));
    float yp = ypT.read(gid).r, op = openT.read(gid).r;
    float k = max(max(yp - op, 0.0f) - 0.18f, 0.0f) * fxSstep(0.3f, 0.6f, yp) * fxSstep(2.2f, 4.2f, yp / (op + 0.04f));
    k *= (1.0f - clamp(skyT.sample(fxLin, uv).r, 0.0f, 1.0f)) * (1.0f - fxSstep(0.02f, 0.3f, sky2T.sample(fxLin, uv).r));
    float3 hs = fxRgb2Hsv(clamp(fxClean(workB.sample(fxLin, uv).rgb), float3(0.0f), float3(1.0f)));
    float red = 1.0f - fxSstep(18.0f, 32.0f, min(hs.x, 360.0f - hs.x));
    float green = fxSstep(85.0f, 110.0f, hs.x) * (1.0f - fxSstep(165.0f, 185.0f, hs.x));
    float own = fxSstep(0.35f, 0.65f, hs.y) * max(red, green);
    float3 c = mix(float3(1.0f, 0.60f, 0.17f), pk / max(max(pk.x, max(pk.y, pk.z)), 1e-3f), own);
    outT.write(float4(c * k, k), gid);
}

// media de una textura pequeña (cuánta luz hay en total: con muchos letreros cada uno brilla menos)
kernel void fxMean(texture2d<float, access::read> inT [[texture(0)]],
                   texture2d<float, access::write> outT [[texture(1)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x > 0u || gid.y > 0u) return;
    float4 s = float4(0.0f);
    uint W = inT.get_width(), H = inT.get_height();
    for (uint y = 0; y < H; y++) for (uint x = 0; x < W; x++) s += inT.read(uint2(x, y));
    outT.write(s / float(W * H), gid);
}

// 6) La escena sin el sujeto (para barrerla sin arrastrarlo): color · peso y peso.
kernel void impCut(texture2d<float, access::read> gT [[texture(0)]],
                   texture2d<float, access::sample> maskT [[texture(1)]],
                   texture2d<float, access::write> outT [[texture(2)]],
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float k = 1.0f - fxPersonSoft(maskT, uv, U, 0.0012f) * U.sharp;
    outT.write(float4(gT.read(gid).rgb * k, k), gid);
}

// El color del sujeto, solo de lo que es suyo seguro (para que en los bordes y el pelo no asome el fondo de la foto).
kernel void impOwn(texture2d<float, access::read> subT [[texture(0)]],
                   texture2d<float, access::sample> maskT [[texture(1)]],
                   texture2d<float, access::write> outT [[texture(2)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float k = fxSstep(0.85f, 1.0f, maskT.sample(fxLin, uv).r);
    outT.write(float4(subT.read(gid).rgb * k, k), gid);
}

// 7) Escena barrida + luces barridas; alfa = lo que da halación.
kernel void impMove(texture2d<float, access::read> gT [[texture(0)]],
                    texture2d<float, access::sample> moveT [[texture(1)]],
                    texture2d<float, access::sample> wideT [[texture(2)]],     // la escena sin sujeto muy desenfocada (relleno detrás de él)
                    texture2d<float, access::read> litT [[texture(3)]],
                    texture2d<float, access::read> litMoveT [[texture(4)]],
                    texture2d<float, access::read> meanT [[texture(5)]],
                    texture2d<float, access::sample> skyT [[texture(6)]],
                    texture2d<float, access::sample> maskT [[texture(7)]],
                    texture2d<float, access::write> outT [[texture(8)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float sp = fxPersonSoft(maskT, uv, U, 0.0012f) * U.sharp;
    float4 n = moveT.sample(fxLin, uv), wd = wideT.sample(fxLin, uv);
    float3 wide = wd.rgb / max(wd.a, 1e-3f);
    float3 M = n.a > 0.02f ? n.rgb / n.a : wide;
    M = mix(wide, M, fxSstep(0.0f, 0.25f, n.a));
    // un poco de la foto quieta: se reconoce la escena. Algo oscuro y fino (un poste, una farola) con claro a los dos lados se
    // borraba entero al barrer: de eso queda más.
    float3 G = gT.read(gid).rgb;
    float4 nl = moveT.sample(fxLin, uv - float2(U.sweep, 0.0f)), nr = moveT.sample(fxLin, uv + float2(U.sweep, 0.0f));
    float side = min(dot(nl.rgb, FXW) / max(nl.a, 0.05f), dot(nr.rgb, FXW) / max(nr.a, 0.05f));
    float pole = fxSstep(0.50f, 0.88f, 1.0f - dot(G, FXW) / max(side, 1e-3f)) * fxSstep(0.03f, 0.12f, side) * fxSstep(0.004f, 0.012f, U.sweep);
    M = mix(M, G, 0.14f + 0.34f * pole);
    float gain = min(7.0f, 0.03f / max(meanT.read(uint2(0, 0)).a, 1e-4f));
    float3 lit = (litMoveT.read(gid).rgb * gain + 0.6f * litT.read(gid).rgb) * (1.0f - 0.9f * sp);
    M = max(M + lit, float3(0.0f));
    float ex = max(max(M.x, max(M.y, M.z)) - 0.55f, 0.0f) + 1.2f * max(lit.x, max(lit.y, lit.z));
    ex = min(ex, 1.5f) * (1.0f - clamp(skyT.sample(fxLin, uv).r, 0.0f, 1.0f));
    outT.write(float4(M, ex), gid);
}

// 8) El sujeto quieto encima, halación rojiza alrededor de lo muy claro y hombro de película.
kernel void impJoin(texture2d<float, access::read> moveT [[texture(0)]],
                    texture2d<float, access::read> subT [[texture(1)]],
                    texture2d<float, access::sample> h1T [[texture(2)]],
                    texture2d<float, access::sample> h2T [[texture(3)]],
                    texture2d<float, access::sample> maskT [[texture(4)]],
                    texture2d<float, access::write> outT [[texture(5)]],
                    texture2d<float, access::sample> ownT [[texture(6)]],
                    texture2d<float, access::sample> skyT [[texture(7)]],         // el cielo con la luna (alfa) y sus halos
                    texture2d<float, access::sample> s022T [[texture(8)]],
                    texture2d<float, access::sample> s006T [[texture(9)]],
                    constant FXU &U [[buffer(0)]],
                    uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float m0 = fxPersonSoft(maskT, uv, U, 0.0012f), sp = m0 * U.sharp;
    float4 ow = ownT.sample(fxLin, uv);
    float3 sub = subT.read(gid).rgb;
    sub = mix(sub, ow.rgb / max(ow.a, 1e-3f), (1.0f - fxSstep(0.6f, 0.98f, m0)) * fxSstep(0.01f, 0.08f, ow.a));
    float3 o = mix(moveT.read(gid).rgb, sub, sp);
    o += (h1T.sample(fxLin, uv).a * float3(0.55f, 0.13f, 0.02f) + h2T.sample(fxLin, uv).a * float3(0.22f, 0.05f, 0.012f)) * (1.0f - 0.7f * sp);
    if (U.skyOn > 0.5f) {                     // luna, sol y estrellas: papel sin tinta, quietos, con sus manchas y un halo suave
        float4 mo = skyT.sample(fxLin, uv), wd = s022T.sample(fxLin, uv);
        float a = clamp(mo.a, 0.0f, 1.0f), hal = min(0.42f * wd.a + 0.25f * s006T.sample(fxLin, uv).a, 0.5f);
        float rel = clamp(1.0f - (wd.g / max(wd.a, 1e-3f) - mo.b) / 42.0f, 0.55f, 1.04f);
        rel = mix(1.0f, rel, fxSstep(0.85f, 1.0f, a));
        const float3 paper = float3(1.0f, 0.93f, 0.77f);
        o += (paper - min(o, float3(1.0f))) * hal * (1.0f - a) * (1.0f - sp);
        o = mix(o, paper * 0.93f * pow(rel, 2.2f), a * (1.0f - sp));
    }
    o = max(fxClean(o), float3(0.0f));
    float m = max(o.x, max(o.y, o.z)), kn = 0.72f;
    if (m > kn) o *= (kn + (1.0f - kn) * tanh(min((m - kn) / (1.0f - kn) / 1.6f, 9.0f))) / m;
    o = mix(o, float3(1.0f, 0.9f, 0.6f), 0.32f * clamp(m - 1.1f, 0.0f, 1.4f));
    outT.write(float4(o, 1.0f), gid);
}

// 9) Planchas un pelo separadas en vertical y papel (negro pardo, blanco crema).
kernel void impPaper(texture2d<float, access::sample> inT [[texture(0)]],
                     texture2d<float, access::write> outT [[texture(1)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float2 d = float2(0.0f, 0.0011f);
    float3 o = float3(inT.sample(fxLin, uv - d).r, inT.sample(fxLin, uv).g, inT.sample(fxLin, uv + d).b);
    float3 blk = float3(0.105f, 0.09f, 0.085f), wht = float3(0.99f, 0.945f, 0.84f);
    outT.write(float4(blk + (wht - blk) * fxL2S(clamp(o, float3(0.0f), float3(1.0f))), 1.0f), gid);
}


// ======================= CAJAS (estelas) =======================
// Media móvil por filas / columnas con suma en 32 bits (las cajas grandes de MPS en 16 bits se desbordan).
// Un hilo por fila (o columna); los bordes repiten el último píxel.
inline float4 fxRead4(texture2d<float, access::read> t, uint2 p) { float4 c = t.read(p); return float4(fxClean(c.rgb), fxClean1(c.a)); }
kernel void fxBoxRow(texture2d<float, access::read> src [[texture(0)]],
                     texture2d<float, access::write> dst [[texture(1)]],
                     constant int &r [[buffer(0)]],
                     uint gid [[thread_position_in_grid]]) {
    int W = int(src.get_width()), H = int(src.get_height());
    if (int(gid) >= H) return;
    uint y = gid;
    float4 acc = float4(0.0f);
    for (int i = -r; i <= r; i++) acc += fxRead4(src, uint2(clamp(i, 0, W - 1), y));
    float inv = 1.0f / float(2 * r + 1);
    for (int x = 0; x < W; x++) {
        dst.write(acc * inv, uint2(x, y));
        acc += fxRead4(src, uint2(min(x + r + 1, W - 1), y));
        acc -= fxRead4(src, uint2(max(x - r, 0), y));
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
    for (int i = -r; i <= r; i++) acc += fxRead4(src, uint2(x, clamp(i, 0, H - 1)));
    float inv = 1.0f / float(2 * r + 1);
    for (int y = 0; y < H; y++) {
        dst.write(acc * inv, uint2(x, y));
        acc += fxRead4(src, uint2(x, min(y + r + 1, H - 1)));
        acc -= fxRead4(src, uint2(x, max(y - r, 0)));
    }
}

// ======================= SALIDA =======================
constant float DG_V[10] = {0, 8, 22, 40, 65, 100, 145, 195, 240, 255};
constant float DG_S[10] = {4, 7, 13, 18, 19, 18.8f, 17, 15, 13, 10};
constant float D2N_V[10] = {0, 16, 28, 45, 67, 95, 125, 157, 190, 235};        // ruido de los 14 ejemplos según el brillo
constant float D2N_S[10] = {7.2f, 10.8f, 18, 26, 30.5f, 31.5f, 31.5f, 28, 24.5f, 18};      // (a 960 px de ancho se queda en 4…17,5, lo medido)
constant float IG_V[8] = {0.0f, 0.1f, 0.2f, 0.4f, 0.55f, 0.75f, 0.95f, 1.0f};
constant float IG_S[8] = {9.0f, 12.0f, 13.5f, 13.0f, 10.0f, 7.5f, 5.0f, 3.0f};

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

// Grano del papel: al ampliar mucho se veían manchas con aristas (la textura estirada). Aquí se estira redondeada y, cuando la salida es
// más grande que el grano, encima va otro más fino: de lejos no cambia, y de cerca sigue siendo grano.
inline float fxPaperGrain(texture2d<float, access::sample> t, float2 p, float gs, float lod) {
    float plain = t.sample(fxRep, p / 2048.0f, level(lod)).r;
    if (gs > 0.95f) return plain;
    float2 s = p - 0.5f, i = floor(s), f = s - i, r = 1.0f - f;
    float2 w0 = r * r * r / 6.0f, w3 = f * f * f / 6.0f, w1 = 2.0f / 3.0f - f * f * (1.0f - 0.5f * f), w2 = 1.0f - w0 - w1 - w3;
    float2 g0 = w0 + w1, g1 = w2 + w3, a = (i - 0.5f + w1 / g0) / 2048.0f, b = (i + 1.5f + w3 / g1) / 2048.0f;
    float soft = g0.y * (g0.x * t.sample(fxRep, a, level(0.0f)).r + g1.x * t.sample(fxRep, float2(b.x, a.y), level(0.0f)).r)
               + g1.y * (g0.x * t.sample(fxRep, float2(a.x, b.y), level(0.0f)).r + g1.x * t.sample(fxRep, b, level(0.0f)).r);
    float fine = t.sample(fxRep, float2(p.y, p.x) * 1.9f / 2048.0f + 0.37f, level(0.0f)).r;
    return mix(plain, 1.12f * soft, 1.0f - fxSstep(0.7f, 0.95f, gs)) + 0.68f * fine * (1.0f - fxSstep(0.52f, 0.85f, gs));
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
    bool print = U.kind > 0.5f && U.kind < 1.5f;
    if (!print) {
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
    float pf = fxPersonSoft(maskT, uv, U, 0.006f);
    float keep = max(1.0f - U.blurAmt, pf * U.sharp * 0.4f) * (1.0f - pf * clamp(U.sil * 1.5f, 0.0f, 1.0f));   // la silueta no enseña lo de dentro
    if (keep > 0.001f) {
        float d = dot(o0 - clamp(fxClean(workT.sample(fxLin, uv).rgb), float3(0.0f), float3(1.0f)), FXW);
        r = clamp(r + d * keep * 0.85f, float3(0.0f), float3(1.0f));
    }
    // grano gris, del tamaño medido en las referencias (se genera a su escala y se lleva al tamaño de la salida)
    // (Dream lo lleva por el ancho; en Dream 2 e Impreso va por el lado corto: igual en vertical que en apaisado)
    float refW = U.grainRef, gs = refW / (U.kind < 0.5f ? sz.x : min(sz.x, sz.y));
    float2 q = float2(gid) * gs / 2048.0f;
    float lod = max(0.0f, log2(gs));
    float n = print ? fxPaperGrain(noiseT, float2(gid) * gs, gs, lod) : noiseT.sample(fxRep, q, level(lod)).r;
    float amp;
    if (print) amp = fxInterp(clamp(max(r.x, max(r.y, r.z)), 0.0f, 1.0f), IG_V, IG_S, 8);
    else if (U.kind < 0.5f) amp = fxInterp(clamp(dot(r, FXW), 0.0f, 1.0f) * 255.0f, DG_V, DG_S, 10);
    else amp = fxInterp(clamp(dot(r, FXW), 0.0f, 1.0f) * 255.0f, D2N_V, D2N_S, 10) * D2_GR[fxPal(U)];
    r += n * amp * U.grainAmt / 255.0f;
    if (print) {                                            // motas blancas de la imprenta (unas pocas por foto)
        float2 pp = (float2(gid) + 0.5f) * gs / 128.0f, cell = floor(pp);
        float4 h = fract(sin(float4(dot(cell, float2(127.1f, 311.7f)), dot(cell, float2(269.5f, 183.3f)),
                                    dot(cell, float2(419.2f, 371.9f)), dot(cell, float2(83.7f, 229.1f)))) * 43758.5453f);
        if (h.x < 0.13f) {
            float rad = h.w < 0.8f ? 0.8f : 1.5f, dd = length((pp - cell - (0.1f + 0.8f * h.yz)) * 128.0f);
            r = mix(r, float3(0.93f, 0.90f, 0.84f), clamp(0.85f * clamp(rad + 0.5f - dd, 0.0f, 1.0f) * U.grainAmt, 0.0f, 1.0f));
        }
    }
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
    if (isHDR > 0.5f) {                                      // las luces brillan por encima del blanco (con la intensidad del look)
        float3 h = fxS2L(r);
        hdrT.write(float4(h * exp2(U.hdrGain * fxSstep(0.30f, 0.95f, dot(h, FXW))), 1.0f), gid);
    }
}
