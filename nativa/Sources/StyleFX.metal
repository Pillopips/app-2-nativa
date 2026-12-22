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
    float kind;                // 0 = Dream, 1 = Impreso
    float dstW, dstH;          // tamaño de la salida final
    float blurAmt;             // Desenfoque (0 = nada, 1 = el del look)
    float sharp;               // Sujeto nítido (0…1)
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

// ======================= DREAM =======================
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

// 5) La sombra del sujeto encima de la escena ya revelada. Nunca es más clara que lo que tiene detrás.
kernel void ghostPut(texture2d<float, access::read> colT [[texture(0)]],
                     texture2d<float, access::sample> wrapT [[texture(1)]],    // la escena muy desenfocada (luz que rodea)
                     texture2d<float, access::sample> d1T [[texture(2)]],
                     texture2d<float, access::sample> d2T [[texture(3)]],
                     texture2d<float, access::write> outT [[texture(4)]],
                     constant FXU &U [[buffer(0)]],
                     uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 r = clamp(colT.read(gid).rgb, float3(0.0f), float3(1.0f));
    float v = clamp((uv.y - U.ghostY0) / max(U.ghostY1 - U.ghostY0, 1e-3f), 0.0f, 1.0f);
    float k = 0.45f + 0.45f * v * v;
    float D = clamp(1.08f * mix(d1T.sample(fxLin, uv).r, d2T.sample(fxLin, uv).r, k), 0.0f, 1.0f);
    float3 sh = min(PAL_FL[fxPal(U)] * 1.25f + 0.012f + 0.06f * wrapT.sample(fxLin, uv).rgb, r);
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
//    (postes, ramas y tejados salen nítidos). Salida: cielo, brillo del cielo · cielo, brillo.
kernel void impSky(texture2d<float, access::sample> workT [[texture(0)]],
                   texture2d<float, access::sample> locT [[texture(1)]],      // color del cielo en cada zona (Lab) y cielo seguro
                   texture2d<float, access::sample> reachT [[texture(2)]],    // hasta dónde puede llegar
                   texture2d<float, access::write> outT [[texture(3)]],
                   constant FXU &U [[buffer(0)]],
                   uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 uv = (float2(gid) + 0.5f) / float2(outT.get_width(), outT.get_height());
    float3 f = fxRgb2Lab(fxClean(workT.sample(fxLin, uv).rgb));
    if (U.skyOn < 0.5f) { outT.write(float4(0.0f, 0.0f, f.x, 1.0f), gid); return; }
    float4 loc = locT.sample(fxLin, uv);
    float rt = f.x / max(loc.x, 4.0f);
    float3 df = f - loc.xyz;
    float dist = sqrt(df.x * df.x + 0.5f * (df.y * df.y + df.z * df.z));
    float a = max(loc.w * fxSstep(0.45f, 0.68f, rt),
                  (1.0f - fxSstep(13.0f, 24.0f, dist)) * fxSstep(0.6f, 0.8f, rt) * reachT.sample(fxLin, uv).r);
    a = clamp(a, 0.0f, 1.0f);
    outT.write(float4(a, f.x * a, f.x, 1.0f), gid);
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
    g.x += 0.45f * clamp(s004T.sample(fxLin, uv).b - q.g / max(q.r, 1e-3f), -14.0f, 14.0f);     // de las nubes, solo el relieve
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
    M = 0.86f * M + 0.14f * gT.read(gid).rgb;                 // un poco de la foto quieta: se reconoce la escena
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
    float pf = fxPersonSoft(maskT, uv, U, 0.006f);
    float keep = max(1.0f - U.blurAmt, pf * U.sharp * 0.4f) * (1.0f - pf * clamp(U.sil * 1.5f, 0.0f, 1.0f));   // la silueta no enseña lo de dentro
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
    else amp = fxInterp(clamp(max(r.x, max(r.y, r.z)), 0.0f, 1.0f), IG_V, IG_S, 8);
    r += n * amp * U.grainAmt / 255.0f;
    if (U.kind > 0.5f) {                                    // motas blancas de la imprenta (unas pocas por foto)
        float2 pp = (float2(gid) + 0.5f) * (refW / sz.x) / 128.0f, cell = floor(pp);
        float4 h = fract(sin(float4(dot(cell, float2(127.1f, 311.7f)), dot(cell, float2(269.5f, 183.3f)),
                                    dot(cell, float2(419.2f, 371.9f)), dot(cell, float2(83.7f, 229.1f)))) * 43758.5453f);
        if (h.x < 0.13f) {
            float rad = h.w < 0.8f ? 0.8f : 1.5f, dd = length((pp - cell - (0.1f + 0.8f * h.yz)) * 128.0f);
            r = mix(r, float3(0.93f, 0.90f, 0.84f), 0.85f * clamp(rad + 0.5f - dd, 0.0f, 1.0f) * U.grainAmt);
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
