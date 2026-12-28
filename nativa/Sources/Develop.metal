// Revelado de Editor 2: port a Metal del sombreador del editor web (misma matemática, mismos parámetros).
// Todo el procesado trabaja con valores codificados en sRGB (como el editor web) y sale en sRGB extendido.
#include <metal_stdlib>
#include "ParamIndex.h"
#include "HdrKnots.h"
using namespace metal;

struct Extra {
    float lutAmt;      // intensidad del filtro (0 = sin filtro)
    float capOn;       // límite de teñido (looks sin tabla 3D)
    float capY;
    float capZ;
    float imgMean;     // estadísticas de la foto original
    float imgBlack;
    float imgWhite;
    float imgChroma;
    float hslAny;
    float hdr;         // 1 = escribe también la base y la versión HDR
    float bodyK;       // 0..1: cuánto de la curva de VSCO lleva la base del HDR
    float hdrAmt;      // realce de luces de la parte que no es «cuerpo»
    float curveOn;
    float blurScale;   // log2(lado largo de esta textura / lado largo de la textura de desenfoque)
    float grainLod;    // nivel de mipmap del grano (vista previa reducida)
    float grainGain;   // ganancia del grano al reducir
    float grainScale;  // píxeles de la foto completa por píxel de esta textura
    float refLong;     // lado largo de la foto completa
    float outW; float outH;   // tamaño de la salida (recorte)
    float m0; float m1; float m2; float m3;   // giro/volteo: posición en la foto = M · (d + off)
    float offX; float offY;
    float skinGain;    // cuánta piel hay en la foto (0 = el tono de piel no toca nada)
    float dzGrainLod; float dzGrainGain;
    float dustLod;
    float canvasW; float canvasH;   // lienzo con marco (0 = lo calcula el sombreador)
    float ftw0; float ftw1; float ftw2; float frOn;   // marco: anchos del texto y si está activo
    float frEdge; float ftc0; float ftc1; float ftc2; // línea del borde (solo en pantalla) y color del texto
    float r0;                                         // 1 = hay textura de Dream; r4 = 1 colores vivos (P3); r5 = 1 base en P3; r6 = parte del brillo HDR que la pantalla no puede dar
    float r1; float r2; float r3; float r4; float r5; float r6; float r7;
    // LUNA de la foto (Luna.swift): dónde está (en fracción de la foto; mnR = 0 si no hay), cómo es (brillo medio, el más oscuro y el del
    // cielo que la rodea) y dónde hay que dejarla antes del filtro según el control «Luna»: brillo medio mnT y contraste mnK
    float mnX; float mnY; float mnR; float mnT; float mnK; float mnMid; float mnLow; float mnHalo;      // mnHalo: hasta dónde llega su resplandor (en radios, de más)
    float mnDim; float mnZone;         // cuánto brillo extra del HDR pierde y dónde acaba la zona corregida (en radios; lo mueve el control «Tamaño»)
    // el cielo que habría sin la luna (r, g, b), sacado del que hay justo en el borde de la zona: centro, de lado a lado, de arriba abajo y las dos diagonales
    float mnA0; float mnA1; float mnA2; float mnB0; float mnB1; float mnB2; float mnC0; float mnC1; float mnC2; float mnD0; float mnD1; float mnD2; float mnE0; float mnE1; float mnE2;
    float mnG0; float mnG1; float mnG2; float mnGR; float mnGG; float mnGB;      // cuánta luz suelta alrededor según se aleja (exp de una curva; luz lineal) y de qué color
    float mnOut;                       // cuánta de esa luz se quita (0 con el «Tamaño» al mínimo: solo la luna; el control «Resplandor» también la deja)
    float mnAdd; float mnWide; float mnHR; float mnHG; float mnHB;      // la luz que añade «Resplandor»: cuánta, cómo de ancha y de qué color
    float mnLitX; float mnLitY; float mnLitR;                           // de dónde sale: el centro de lo iluminado y el radio de un disco igual de grande (llena: 0, 0 y 1)
};

constant float3 LUMA = float3(0.2126f, 0.7152f, 0.0722f);
constant float LUNA_FLOOR = 0.08f;      // lo más oscuro de la luna nunca llega al cielo (el mismo número en Luna.swift, luna.rs y luna.py)
constant float LUNA_SOFT = 0.03f;       // lo que apenas es más claro que el cielo de detrás casi no se toca

constexpr sampler sLin(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::linear);

// ---------- utilidades de color ----------
inline float3 toLin22(float3 c) { return pow(max(c, float3(0.0f)), float3(2.2f)); }
inline float3 toSrgb22(float3 c) { return pow(max(c, float3(0.0f)), float3(1.0f / 2.2f)); }

inline float3 s2l(float3 c) {
    float3 lo = c / 12.92f;
    float3 hi = pow((max(c, float3(0.0f)) + 0.055f) / 1.055f, float3(2.4f));
    return select(hi, lo, c <= float3(0.04045f));
}
// con signo: los colores fuera de sRGB (P3) tienen algún canal negativo o por encima de 1
inline float3 s2lx(float3 c) { return sign(c) * s2l(abs(c)); }
inline float l2s1(float v) {
    return v <= 0.0031308f ? v * 12.92f : 1.055f * pow(v, 1.0f / 2.4f) - 0.055f;
}
// sRGB (con valores fuera de rango) -> P3, los dos codificados: la base del HEIC es de 8 bits y no admite negativos
inline float3 srgb2p3(float3 c) {
    float3 l = s2lx(c);
    float3 p = float3(dot(l, float3(0.8224621f, 0.1775380f, 0.0f)), dot(l, float3(0.0331941f, 0.9668058f, 0.0f)), dot(l, float3(0.0170827f, 0.0723974f, 0.9105199f)));
    return float3(l2s1(clamp(p.x, 0.0f, 1.0f)), l2s1(clamp(p.y, 0.0f, 1.0f)), l2s1(clamp(p.z, 0.0f, 1.0f)));
}
inline float3 l2s(float3 v) { return float3(l2s1(max(v.x, 0.0f)), l2s1(max(v.y, 0.0f)), l2s1(max(v.z, 0.0f))); }

inline float3 hue2rgb(float h) {
    float3 p = abs(fract(float3(h) + float3(0.0f, 2.0f / 3.0f, 1.0f / 3.0f)) * 6.0f - 3.0f) - 1.0f;
    return clamp(p, float3(0.0f), float3(1.0f));
}

inline float3 rgb2hsv(float3 c) {
    float4 K = float4(0.0f, -1.0f / 3.0f, 2.0f / 3.0f, -1.0f);
    float4 p = (c.g >= c.b) ? float4(c.g, c.b, K.x, K.y) : float4(c.b, c.g, K.w, K.z);
    float4 q = (c.r >= p.x) ? float4(c.r, p.y, p.z, p.x) : float4(p.x, p.y, p.w, c.r);
    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10f;
    return float3(abs(q.z + (q.w - q.y) / (6.0f * d + e)), d / (q.x + e), q.x);
}

inline float3 hsv2rgb(float3 c) {
    float4 K = float4(1.0f, 2.0f / 3.0f, 1.0f / 3.0f, 3.0f);
    float3 p = abs(fract(float3(c.x) + K.xyz) * 6.0f - float3(K.w));
    return c.z * mix(float3(K.x), clamp(p - float3(K.x), float3(0.0f), float3(1.0f)), float3(c.y));
}

inline float hueDist(float h, float center) {
    float a = h * 360.0f - center + 180.0f;
    float m = a - 360.0f * floor(a / 360.0f);
    return abs(m - 180.0f);
}

inline float3 hslBand(float hue, float cen, float dh, float ds, float dl) {
    float w = max(1.0f - hueDist(hue, cen) / 40.0f, 0.0f);
    w = w * w * (3.0f - 2.0f * w);
    return w * float3(dh, ds, dl);
}

// Compresión de altas luces en lineal (solo cuando la edición puede sobreexponer)
inline float3 highlightCompress(float3 x, float knee) {
    float m = max(x.r, max(x.g, x.b));
    if (m <= knee) return x;
    float a = max(1.0f - knee, 1e-3f);
    float m2 = knee + a * precise::tanh((m - knee) / a);
    float3 y = x * (m2 / m);
    return mix(y, float3(m2), smoothstep(1.0f, 2.2f, m));
}

// ---------- curva del HDR de VSCO (medida en 5 fotos) ----------
constant float TX[21] = {0, 21, 33, 45, 57, 69, 81, 93, 105, 117, 129, 141, 153, 165, 177, 189, 201, 213, 225, 237, 255};
constant float TY[21] = {32, 34, 39, 46, 52, 59, 64, 70, 76, 83, 90, 99, 108.5, 122, 138, 158, 184, 214, 242, 249, 250};
constant float GX[12] = {0, 0.1, 0.175, 0.25, 0.35, 0.45, 0.55, 0.65, 0.75, 0.85, 0.95, 1.0};
constant float GY[12] = {0.2, 0.2, 0.22, 0.28, 0.32, 0.37, 0.39, 0.39, 0.41, 0.48, 0.8, 1.0};
// Base del HDR de VSCO SIN filtro: casi neutra, con un poco más de contraste (medida en la foto de la plaza, sin filtro).
// Con filtro (P5…) VSCO oscurece y tiñe la base mucho más: esa es la curva por canal PCR/PCG/PCB (medida con filtro).
constant float PCN[21] = {0.0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101.0f, 115.1f, 129.7f, 150.3f, 171.0f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255.0f};
constant float PCR[21] = {HDR_KNOTS_R};
constant float PCG[21] = {HDR_KNOTS_G};
constant float PCB[21] = {HDR_KNOTS_B};

inline float pcurve(constant float *T, float e) {
    float x = e * 255.0f;
    for (int i = 1; i < 21; i++) {
        if (x <= TX[i]) return (T[i - 1] + (T[i] - T[i - 1]) * (x - TX[i - 1]) / (TX[i] - TX[i - 1])) / 255.0f;
    }
    return T[20] / 255.0f;
}
inline float tcv(float e) {
    float x = e * 255.0f;
    for (int i = 1; i < 21; i++) {
        if (x <= TX[i]) return (TY[i - 1] + (TY[i] - TY[i - 1]) * (x - TX[i - 1]) / (TX[i] - TX[i - 1])) / 255.0f;
    }
    return TY[20] / 255.0f;
}
inline float gsh(float e) {
    for (int i = 1; i < 12; i++) {
        if (e <= GX[i]) return GY[i - 1] + (GY[i] - GY[i - 1]) * (e - GX[i - 1]) / (GX[i] - GX[i - 1]);
    }
    return GY[11];
}

inline float3 readC(texture2d<float, access::sample> t, int2 p, int2 mx) {
    return clamp(t.read(uint2(clamp(p, int2(0), mx))).rgb, float3(0.0f), float3(1.0f));
}

inline float tbl(constant float *T, float v) {
    float x = clamp(v, 0.0f, 1.0f) * 255.0f;
    int i = int(min(floor(x), 254.0f));
    return mix(T[i], T[i + 1], x - float(i));
}


constexpr sampler sDust(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::linear);
constexpr sampler sGrain(coord::normalized, address::repeat, min_filter::nearest, mag_filter::linear, mip_filter::nearest);

inline float3 blurAt(texture2d<float> bt, float2 uv, float lod, float2 size, float blurScale) {
    float2 o = exp2(lod) * 0.6f / size;
    float l = max(lod - blurScale, 0.0f);
    float3 z = float3(0.0f), u = float3(1.0f);
    float3 s = clamp(bt.sample(sLin, uv, level(l)).rgb, z, u) * 0.4f;
    s += clamp(bt.sample(sLin, uv + float2(o.x, 0.0f), level(l)).rgb, z, u) * 0.15f;
    s += clamp(bt.sample(sLin, uv - float2(o.x, 0.0f), level(l)).rgb, z, u) * 0.15f;
    s += clamp(bt.sample(sLin, uv + float2(0.0f, o.y), level(l)).rgb, z, u) * 0.15f;
    s += clamp(bt.sample(sLin, uv - float2(0.0f, o.y), level(l)).rgb, z, u) * 0.15f;
    return s;
}

// ---------- grano (modelo medido en exportaciones de VSCO) ----------
constant float GN[33] = {0.0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f,
                         0.968f, 0.986f, 0.996f, 1.0f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f};
constant float GRAIN_AMP = 0.117f;
constant float GRAIN_PERCH = 0.85f;
inline float grainCurve(float l) {
    float x = clamp(l, 0.0f, 1.0f) * 32.0f;
    int i = int(min(floor(x), 31.0f));
    return mix(GN[i], GN[i + 1], x - float(i));
}
inline float4 grainCell(texture2d<float> t, float2 uv, float2 cell, float lod) {
    float2 f = uv - cell;
    float4 h = fract(sin(float4(dot(cell, float2(127.1f, 311.7f)), dot(cell, float2(269.5f, 183.3f)),
                                dot(cell, float2(419.2f, 371.9f)), dot(cell, float2(83.7f, 229.1f)))) * 43758.5453f);
    f = mix(f, 1.0f - f, select(float2(0.0f), float2(1.0f), h.xy >= float2(0.5f))) + h.zw;
    return t.sample(sGrain, f, level(lod));
}
inline float4 grainFetch(texture2d<float> t, float2 uv, float lod) {
    float2 cell = floor(uv), f = uv - cell;
    const float B = 0.07f;
    float2 nb = float2(0.0f), w1 = float2(0.0f);
    if (f.x < B) { nb.x = -1.0f; w1.x = 0.5f * (1.0f - f.x / B); } else if (f.x > 1.0f - B) { nb.x = 1.0f; w1.x = 0.5f * (1.0f - (1.0f - f.x) / B); }
    if (f.y < B) { nb.y = -1.0f; w1.y = 0.5f * (1.0f - f.y / B); } else if (f.y > 1.0f - B) { nb.y = 1.0f; w1.y = 0.5f * (1.0f - (1.0f - f.y) / B); }
    w1 = w1 * w1 * (3.0f - 2.0f * w1);
    if (w1.x + w1.y == 0.0f) return grainCell(t, uv, cell, lod);
    float2 w0 = 1.0f - w1;
    float wa = w0.x * w0.y, wb = w1.x * w0.y, wc = w0.x * w1.y, wd = w1.x * w1.y;
    float4 r = wa * grainCell(t, uv, cell, lod);
    if (wb > 0.0f) r += wb * grainCell(t, uv, cell + float2(nb.x, 0.0f), lod);
    if (wc > 0.0f) r += wc * grainCell(t, uv, cell + float2(0.0f, nb.y), lod);
    if (wd > 0.0f) r += wd * grainCell(t, uv, cell + nb, lod);
    return r * rsqrt(wa * wa + wb * wb + wc * wc + wd * wd);
}

// ---------- generador de la textura de grano (ruido blanco -> diferencia de gaussianas) ----------
inline uint2 pcg2d(uint2 v) {
    v = v * 1664525u + 1013904223u;
    v.x += v.y * 1664525u; v.y += v.x * 1664525u;
    v = v ^ (v >> 16u);
    v.x += v.y * 1664525u; v.y += v.x * 1664525u;
    v = v ^ (v >> 16u);
    return v;
}
inline float u01(uint h) { return (float(h >> 8u) + 0.5f) / 16777216.0f; }

kernel void grainNoise(texture2d<float, access::write> o [[texture(0)]],
                       constant uint &seed [[buffer(0)]],
                       uint2 gid [[thread_position_in_grid]])
{
    uint2 h = pcg2d(uint2(gid.x + seed * 2654435769u, gid.y ^ (seed * 2246822519u)));
    uint2 g = pcg2d(h ^ uint2(2713283251u, 1672901429u));
    float r0 = sqrt(-2.0f * log(u01(h.x))), t0 = 6.2831853f * u01(h.y);
    float r1 = sqrt(-2.0f * log(u01(g.x))), t1 = 6.2831853f * u01(g.y);
    o.write(float4(r0 * cos(t0), r0 * sin(t0), r1 * cos(t1), r1 * sin(t1)), gid);
}

struct BlurP { int T; int dx; int dy; int R; float sig; float scale; float p0; float p1; };

kernel void grainBlur(texture2d<float, access::read> s [[texture(0)]],
                      texture2d<float, access::write> o [[texture(1)]],
                      constant BlurP &p [[buffer(0)]],
                      uint2 gid [[thread_position_in_grid]])
{
    int2 pp = int2(gid);
    float4 a = float4(0.0f);
    float sum = 0.0f;
    float inv = 0.5f / (p.sig * p.sig);
    int2 mask = int2(p.T - 1);
    for (int k = -p.R; k <= p.R; k++) {
        float fk = float(k);
        float w = exp(-fk * fk * inv);
        a += w * s.read(uint2((pp + int2(p.dx, p.dy) * k) & mask));
        sum += w;
    }
    o.write(a / sum * p.scale, gid);
}

struct FinP { int T; int R1; int R2; int pad; float sig1; float sig2; float w2; float invN;
              float clump; float clumpN; float outl; float outlN; float platy; float platyN; float q0; float q1; };

kernel void grainFinal(texture2d<float, access::read> h1 [[texture(0)]],
                       texture2d<float, access::read> h2 [[texture(1)]],
                       texture2d<float, access::read> cl [[texture(2)]],
                       texture2d<float, access::write> o [[texture(3)]],
                       constant FinP &p [[buffer(0)]],
                       uint2 gid [[thread_position_in_grid]])
{
    int2 pp = int2(gid);
    float4 a1 = float4(0.0f), a2 = float4(0.0f);
    float s1 = 0.0f, s2 = 0.0f;
    float i1 = 0.5f / (p.sig1 * p.sig1), i2 = 0.5f / (p.sig2 * p.sig2);
    int R = max(p.R1, p.R2);
    for (int k = -R; k <= R; k++) {
        int y = (pp.y + k) & (p.T - 1);
        float fk = float(k);
        if (abs(k) <= p.R1) { float w = exp(-fk * fk * i1); a1 += w * h1.read(uint2(pp.x, y)); s1 += w; }
        if (abs(k) <= p.R2) { float w = exp(-fk * fk * i2); a2 += w * h2.read(uint2(pp.x, y)); s2 += w; }
    }
    float4 z = (a1 / s1 + p.w2 * (a2 / s2)) * p.invN;
    if (p.clump > 0.0f) z.r = (z.r + p.clump * cl.read(gid).r) * p.clumpN;
    z = clamp(z, float4(-4.0f), float4(4.0f));
    z = clamp((z + p.outl * 0.25f * (z * z * z - 3.0f * z)) * p.outlN, float4(-5.0f), float4(5.0f));
    o.write((z - p.platy * z * z * z) * p.platyN, gid);
}

inline float tonalWeight(float l, float gs, float gm, float gh) {
    float ws = 1.0f - smoothstep(0.08f, 0.45f, l);
    float wh = smoothstep(0.55f, 0.9f, l);
    float wm = max(1.0f - ws - wh, 0.0f);
    return gs * ws + gm * wm + gh * wh;
}

#include "DreamLeakSkin.h"
#include "Frames.h"

// ---- Capas: modos de mezcla (fórmulas W3C / Photoshop, en el espacio sRGB de pantalla), como en la web ----
inline float lyLum(float3 c) { return dot(c, float3(0.3f, 0.59f, 0.11f)); }
inline float3 lyClip(float3 c) {
    float l = lyLum(c), n = min(c.r, min(c.g, c.b)), x = max(c.r, max(c.g, c.b));
    if (n < 0.0f) c = l + (c - l) * l / max(l - n, 1e-5f);
    if (x > 1.0f) c = l + (c - l) * (1.0f - l) / max(x - l, 1e-5f);
    return c;
}
inline float3 lySetLum(float3 c, float l) { return lyClip(c + (l - lyLum(c))); }
inline float3 lyBlend(int m, float3 B, float3 S) {
    if (m == 1) return B * S;                                                            // Multiplicar
    if (m == 2) return 1.0f - (1.0f - B) * (1.0f - S);                                   // Trama (Screen)
    if (m == 3) return mix(2.0f * B * S, 1.0f - 2.0f * (1.0f - B) * (1.0f - S), step(0.5f, B));   // Superponer
    if (m == 4) {                                                                        // Luz suave
        float3 D = mix(((16.0f * B - 12.0f) * B + 4.0f) * B, sqrt(max(B, float3(0.0f))), step(0.25f, B));
        return mix(B - (1.0f - 2.0f * S) * B * (1.0f - B), B + (2.0f * S - 1.0f) * (D - B), step(0.5f, S));
    }
    if (m == 5) return mix(2.0f * B * S, 1.0f - 2.0f * (1.0f - B) * (1.0f - S), step(0.5f, S));   // Luz intensa
    if (m == 6) return min(B, S);                                                        // Oscurecer
    if (m == 7) return max(B, S);                                                        // Aclarar
    if (m == 8) return min(B / max(1.0f - S, float3(1e-3f)), float3(1.0f));              // Sobreexponer color
    if (m == 9) return 1.0f - min((1.0f - B) / max(S, float3(1e-3f)), float3(1.0f));     // Subexponer color
    if (m == 10) return fabs(B - S);                                                     // Diferencia
    if (m == 11) return B + S - 2.0f * B * S;                                            // Exclusión
    if (m == 12) return min(B + S, float3(1.0f));                                        // Sumar
    if (m == 13) return lySetLum(S, lyLum(B));                                           // Color
    if (m == 14) return lySetLum(B, lyLum(S));                                           // Luminosidad
    return S;                                                                            // Normal
}
inline float4 lyTex(int i, texture2d<float> t0, texture2d<float> t1, texture2d<float> t2, texture2d<float> t3, sampler sm, float2 uv, float lod) {
    if (i == 0) return t0.sample(sm, uv, level(lod));
    if (i == 1) return t1.sample(sm, uv, level(lod));
    if (i == 2) return t2.sample(sm, uv, level(lod));
    return t3.sample(sm, uv, level(lod));
}
// ---------- Doble exposición como en película ----------
// La película suma la luz de las dos tomas y su curva tiene un hombro suave: lo claro de cualquiera de las dos manda y las luces
// se comprimen sin quemarse (el negativo aguanta varios pasos de más); la diapositiva tiene menos margen y más contraste.
inline float3 deShoulder(float3 x, float k, float m) {
    float r = m - k;
    float3 over = max(x - k, float3(0.0f));
    return select(x, k + r * (1.0f - exp(-over / r)), x > k);
}
// mode: 15 Negativo (en cámara), 16 Diapositiva (en cámara), 17 Sándwich de diapositivas (mandan las sombras),
// 18 Laboratorio (dos negativos sobre el mismo papel), 19 Media, 20 Aclarar, 21 Oscurecer, 22 Relleno (la segunda toma
// solo dentro de la persona, contra un cielo claro). w = cobertura de la toma; pm = máscara de persona de la foto base.
// Dp.y = exposición de la toma, Dp.z = exposición de la foto base (solo en la primera toma), en pasos.
// Como la película: cada foto ya viene revelada, así que primero se deshace su compresión de luces (luz de escena con
// margen), se suman las tomas con su exposición, se revela con el hombro de la película y una curva de copia con pie
// (negros negros, lo oscuro de una toma deja ver la otra limpia) y se recupera la saturación que pierde la suma.
inline float3 deExpand(float3 y, float k) { return y / (1.0f - k * clamp(y, float3(0.0f), float3(0.999f))); }
inline float3 deCompress(float3 e, float k) { return e / (1.0f + k * e); }
inline float3 dePrint(float3 y, float contrast) {
    float3 l = log2(max(y, float3(1e-6f)) / 0.18f);
    float3 y2 = 0.18f * exp2(l * contrast);
    return max(y2 - 0.004f, float3(0.0f)) * 1.004f;
}
inline float3 deSat(float3 r, float k) {
    r = clamp(r, float3(0.0f), float3(1.0f));
    float l = dot(r, LUMA);
    return clamp(float3(l) + (r - float3(l)) * k, float3(0.0f), float3(1.0f));
}
inline float3 deBlend(int mode, float3 c, float3 S, float w, float4 Dp, float pm) {
    float3 B = s2l(clamp(c, float3(0.0f), float3(1.0f)));
    float3 T = s2l(clamp(S, float3(0.0f), float3(1.0f)));
    float3 r;
    if (mode == 15 || mode == 16) {
        float k = mode == 15 ? 0.82f : 0.55f;
        float3 E = deExpand(B, k) * exp2(Dp.z) + deExpand(T, k) * exp2(Dp.y) * w;
        r = dePrint(deCompress(E, k), mode == 15 ? 1.12f : 1.12f * 1.12f);
        r = deSat(r, mode == 15 ? 1.12f : 1.12f * 1.1f);
    } else if (mode == 22) {
        float k = 0.82f;
        float3 sky = float3(0.92f, 0.92f * 0.97f, 0.92f * 0.93f);
        float3 Ti = deExpand(T, k) * w;
        float3 inside = deExpand(B, k) * exp2(-2.0f + Dp.z) + Ti * exp2(-0.25f + Dp.y);
        float3 outside = deExpand(sky, k) + Ti * exp2(-2.5f + Dp.y);
        float3 E = mix(outside, inside, clamp(pm, 0.0f, 1.0f));
        r = deSat(dePrint(deCompress(E, k), 1.15f), 1.1f);
    } else if (mode == 17) {
        r = B * (1.0f + (clamp(T * exp2(Dp.y + 2.0f), float3(0.0f), float3(4.0f)) - 1.0f) * w);
        r = deSat(dePrint(clamp(r, float3(0.0f), float3(1.0f)), 1.12f * 0.95f), 1.12f);
    } else if (mode == 18) {
        float3 H = 2.0f * B * T / max(B + T, float3(1e-5f));   // el papel suma la luz que pasa por cada negativo
        r = deSat(dePrint(mix(B, H, w), 1.12f), 1.12f);
    } else {
        float3 b2 = toLin22(c) * exp2(Dp.z), t2 = toLin22(clamp(S, float3(0.0f), float3(1.0f))) * exp2(Dp.y);
        if (mode == 19) r = mix(b2, 0.5f * (b2 + t2), w);
        else if (mode == 20) r = mix(b2, max(b2, t2), w);
        else r = mix(b2, min(b2, t2), w);
        return toSrgb22(r);
    }
    return l2s(r);
}

// Aplica las capas de una etapa (0 = bajo el filtro, 1 = sobre el filtro). Van ancladas al encuadre, como la fuga y el polvo.
// LY[0].x = nº de capas; A = LY[1+i] (tipo, opacidad, modo, etapa), B = LY[5+i], C = LY[9+i], D = LY[13+i] (ver LayerRun).
inline float3 applyLayers(float3 c, float2 fuvDown, int stage, float2 outSize, float dustLod, float pm, constant float4 *LY,
                          texture2d<float> t0, texture2d<float> t1, texture2d<float> t2, texture2d<float> t3) {
    float2 fuv = float2(fuvDown.x, 1.0f - fuvDown.y);          // y hacia arriba, como en la web
    int nl = int(LY[0].x + 0.5f);
    for (int i = 0; i < 4; i++) {
        if (i >= nl) break;
        float4 A = LY[1 + i];
        if (int(A.w + 0.5f) != stage) continue;
        int kind = int(A.x + 0.5f), mode = int(A.z + 0.5f);
        float op = A.y;
        float4 Bp = LY[5 + i], Cp = LY[9 + i], Dp = LY[13 + i];
        float3 Bc = clamp(c, float3(0.0f), float3(1.0f));
        float3 S = float3(0.0f);
        float a = 0.0f;
        if (kind == 0) {                                  // Foto: llena el encuadre (escala 1 = «cubrir»), con giro, espejo y desplazamiento
            float2 sz = Cp.zw;
            float2 q = (fuv - 0.5f) * outSize - Bp.zw * outSize;
            float cs = cos(Bp.y), sn = sin(Bp.y);
            q = float2(cs * q.x + sn * q.y, -sn * q.x + cs * q.y);
            float s0 = max(outSize.x / sz.x, outSize.y / sz.y) * Bp.x;     // píxeles de esta salida por píxel de la capa
            float2 lp = (q / s0) * Cp.xy + 0.5f * sz;                     // en la capa, y hacia arriba
            float lod = clamp(log2(max(1.0f / s0, 1.0f)), 0.0f, 12.0f);
            float2 tuv = clamp(lp / sz, 0.0f, 1.0f);
            float4 T = lyTex(i, t0, t1, t2, t3, sLin, float2(tuv.x, 1.0f - tuv.y), lod);
            float e = min(min(lp.x, sz.x - lp.x), min(lp.y, sz.y - lp.y));
            float cov = clamp(e * s0 + 0.5f, 0.0f, 1.0f);
            S = T.rgb;
            if (Dp.x > 0.5f) S = float3(dot(S, float3(0.299f, 0.587f, 0.114f)));
            a = cov * T.a;
            if (mode >= 15) { c = deBlend(mode, c, S, clamp(a * op, 0.0f, 1.0f), Dp, pm); continue; }
        } else if (kind == 1) {                           // Fuga de luz: los mismos tipos que en Efectos, con su propia semilla
            float3 L = leakLightV(fuvDown, outSize, Cp.x, Bp.y, Bp.w, Bp.z, Bp.x);
            S = clamp(toSrgb22(L), float3(0.0f), float3(1.0f));
            a = clamp(max(S.r, max(S.g, S.b)) * 2.5f, 0.0f, 1.0f);
        } else if (kind == 3) {                           // La misma foto con otro preajuste: ya viene revelada a este encuadre
            S = lyTex(i, t0, t1, t2, t3, sLin, fuvDown, 0.0f).rgb;
            a = 1.0f;
            if (mode == 0) { c = mix(c, S, clamp(op, 0.0f, 1.0f)); continue; }      // en Normal se conservan los colores vivos (P3)
        } else {                                          // Polvo y arañazos: las motas claras usan el modo; las oscuras siempre oscurecen
            float4 D = lyTex(i, t0, t1, t2, t3, sDust, fuv * outSize / max(outSize.x, outSize.y), dustLod);
            float amt = Bp.x;
            float w1 = smoothstep(0.0f, 0.5f, amt), w2 = smoothstep(0.3f, 1.0f, amt);
            float lt = clamp(D.r * w1 + D.g * w2, 0.0f, 1.0f);
            float dk = clamp(D.b * w1 + D.a * w2, 0.0f, 1.0f);
            c = mix(c, lyBlend(mode, Bc, float3(1.0f, 0.97f, 0.92f)), clamp(lt * (0.30f + 0.55f * amt) * op, 0.0f, 1.0f));
            c *= 1.0f - dk * (0.30f + 0.45f * amt) * op;
            continue;
        }
        c = mix(c, lyBlend(mode, Bc, clamp(S, float3(0.0f), float3(1.0f))), clamp(a * op, 0.0f, 1.0f));
    }
    return c;
}

// Flash directo: la luz se suma en lineal con el color de cada píxel y cae hacia los bordes
inline float3 flashLight(float3 lin, float2 fuv, constant float *P) {
    float fr = length(fuv - float2(0.5f, 0.52f)) * 1.4142f;
    float fo = exp(-pow(fr / (0.35f + 0.65f * P[P_flashSize]), 2.0f));
    float3 fl = pow(max(lin, float3(0.0f)), float3(0.72f));
    float3 o = lin * (1.0f - 0.8f * P[P_flash] * (1.0f - fo)) + fl * (2.3f * P[P_flash] * fo);
    return mix(lin, o, P[P_flashOp]);
}
// Con flash las luces fuertes se queman hacia blanco
inline float3 flashBurn(float3 c, constant float *P) {
    float gl2 = dot(c, LUMA);
    return mix(c, float3(gl2), smoothstep(0.7f, 1.05f, gl2) * 0.55f * P[P_flash] * P[P_flashOp]);
}
// Desvanecido: levanta las sombras con el color del tono de sombras
inline float3 fadeUp(float3 c, constant float *P, float imgBlack) {
    float fd = P[P_fade] * clamp(1.0f - imgBlack / 0.14f, 0.3f, 1.0f);
    float3 fog = mix(float3(1.0f), hue2rgb(P[P_shHue] / 360.0f) * 1.15f, clamp(P[P_shSat], 0.0f, 1.0f) * 0.8f);
    return c * (1.0f - fd * 0.04f) + fd * 0.17f * pow(clamp(1.0f - c, float3(0.0f), float3(1.0f)), float3(2.0f)) * fog;
}

kernel void develop(texture2d<float, access::sample> src [[texture(0)]],
                    texture2d<float> grainT [[texture(6)]],
                    texture2d<float> dustT [[texture(7)]],
                    texture2d<float> dzGrainT [[texture(8)]],
                    texture2d_array<float> dz [[texture(9)]],
                    texture2d<float> frTex [[texture(10)]],
                    texture2d<float> blurT [[texture(1)]],
                    texture3d<float> lut [[texture(2)]],
                    texture2d<float, access::write> outSDR [[texture(3)]],
                    texture2d<float, access::write> outBase [[texture(4)]],
                    texture2d<float, access::write> outHDR [[texture(5)]],
                    constant float *P [[buffer(0)]],
                    constant Extra &X [[buffer(1)]],
                    constant float *CRV [[buffer(2)]],
                    constant float4 *LY [[buffer(3)]],
                    constant float *HB [[buffer(4)]],
                    texture2d<float> maskT [[texture(15)]],
                    texture2d<float> personT [[texture(16)]],
                    texture2d<float> ly0 [[texture(11)]],
                    texture2d<float> ly1 [[texture(12)]],
                    texture2d<float> ly2 [[texture(13)]],
                    texture2d<float> ly3 [[texture(14)]],
                    uint2 gid [[thread_position_in_grid]])
{
    float2 outSize = float2(X.outW, X.outH);                       // recorte de la foto
    FrameGeo fg = frGeometry(outSize, float2(X.canvasW, X.canvasH), P, X.frOn > 0.5f);
    float2 cvSize = fg.cv;                                         // lienzo = textura de salida
    if (float(gid.x) >= cvSize.x || float(gid.y) >= cvSize.y) return;
    float2 size = float2(float(src.get_width()), float(src.get_height()));
    float2 dO = float2(float(gid.x) + 0.5f - 0.5f * cvSize.x, 0.5f * cvSize.y - float(gid.y) - 0.5f);  // y hacia arriba
    float2 dU = fg.on ? (dO - fg.cen) / fg.sc : dO;
    float2 dP = float2(dU.x, -dU.y);                               // y hacia abajo, desde el centro de la foto
    float2 dd = dP + float2(X.offX, X.offY);
    float2 sp = 0.5f * size + float2(X.m0 * dd.x + X.m1 * dd.y, X.m2 * dd.x + X.m3 * dd.y);
    float2 uv = sp / size;                                         // posición en la foto original
    float2 fuv = dP / outSize + 0.5f;                              // posición en el encuadre de salida
    float4 frL = float4(0.0f);
    if (fg.on) {
        frL = frameLayerG(dO, fg, P, outSize, 1.0f, frTex, float4(X.ftw0, X.ftw1, X.ftw2, 1.0f), float3(X.ftc0, X.ftc1, X.ftc2));
        if (X.frEdge > 0.5f) frL = frEdgeLine(frL, dO, fg.cv, 1.0f);
    }
    bool inCrop = fuv.x >= 0.0f && fuv.x <= 1.0f && fuv.y >= 0.0f && fuv.y <= 1.0f;
    float2 ep = 1.5f / size;
    if (!inCrop || uv.x < -ep.x || uv.y < -ep.y || uv.x > 1.0f + ep.x || uv.y > 1.0f + ep.y) {
        if (!fg.on) {
            float4 bgc = float4(0.06f, 0.06f, 0.07f, 1.0f);
            if (X.hdr < 0.5f) outSDR.write(bgc, gid);
            else { outBase.write(float4(X.r5 > 0.5f ? srgb2p3(bgc.rgb) : bgc.rgb, 1.0f), gid); outHDR.write(float4(s2l(bgc.rgb), 1.0f), gid); }
            return;
        }
        float3 fo = clamp(frL.rgb, float3(0.0f), float3(1.0f));
        if (X.hdr < 0.5f) { outSDR.write(float4(fo, 1.0f), gid); return; }
        // el marco no lleva la curva de la base ni ganancia HDR: sale igual que en SDR (un marco blanco sigue blanco)
        outBase.write(float4(X.r5 > 0.5f ? srgb2p3(fo) : fo, 1.0f), gid);
        outHDR.write(float4(s2l(fo), 1.0f), gid);
        return;
    }
    float maxdim = max(size.x, size.y);

    float3 wide0 = src.sample(sLin, uv, level(0)).rgb;
    float3 base = clamp(wide0, float3(0.0f), float3(1.0f));
    // COLORES VIVOS: la parte del color que no cabe en sRGB (hasta P3). El revelado y las tablas medidas de VSCO trabajan en sRGB como
    // siempre; esto se devuelve al final. Las luces quemadas del RAW (los tres canales altos) no cuentan como color.
    float3 wide = float3(0.0f);
    if (X.r4 > 0.5f) wide = clamp(wide0 - base, float3(-0.55f), float3(0.12f)) * (1.0f - smoothstep(0.60f, 0.95f, min(wide0.r, min(wide0.g, wide0.b))));
    float pmV = X.r3 > 0.5f ? personT.sample(sLin, uv, level(0)).r : 0.0f;     // persona de la foto base (Relleno)
    // Aberración cromática lateral: rojo y azul se desplazan en sentidos opuestos hacia los bordes
    if (P[P_aberration] > 0.0f) {
        float2 dv = fuv - 0.5f;
        float ak = P[P_aberration] * 0.012f;
        float3 ab = base;
        float2 o = float2(X.offX, X.offY);
        float2 da = (fuv + dv * ak - 0.5f) * outSize + o, db = (fuv - dv * ak - 0.5f) * outSize + o;
        float2 ua = (0.5f * size + float2(X.m0 * da.x + X.m1 * da.y, X.m2 * da.x + X.m3 * da.y)) / size;
        float2 ub = (0.5f * size + float2(X.m0 * db.x + X.m1 * db.y, X.m2 * db.x + X.m3 * db.y)) / size;
        ab.r = clamp(src.sample(sLin, ua, level(0)).r, 0.0f, 1.0f);
        ab.b = clamp(src.sample(sLin, ub, level(0)).b, 0.0f, 1.0f);
        base = mix(base, ab, P[P_aberOp]);
    }
    base = applyDreamAberr(base, src, uv, fuv, outSize, size, float4(X.m0, X.m1, X.m2, X.m3), P);
    float3 org = base;
    float3 c = base;

    // Nitidez (máscara de enfoque ligera; el radio crece con el tamaño de la foto)
    if (P[P_sharpen] > 0.0f) {
        float2 t = max(1.0f, max(outSize.x, outSize.y) * X.grainScale / 1600.0f) / (X.grainScale * size);
        float3 bl = (clamp(src.sample(sLin, uv + float2(t.x, 0.0f), level(0)).rgb, float3(0.0f), float3(1.0f))
                   + clamp(src.sample(sLin, uv - float2(t.x, 0.0f), level(0)).rgb, float3(0.0f), float3(1.0f))
                   + clamp(src.sample(sLin, uv + float2(0.0f, t.y), level(0)).rgb, float3(0.0f), float3(1.0f))
                   + clamp(src.sample(sLin, uv - float2(0.0f, t.y), level(0)).rgb, float3(0.0f), float3(1.0f))) * 0.25f;
        c += (c - bl) * P[P_sharpen] * 2.0f;
    }

    // Claridad (contraste local con un desenfoque grande)
    if (fabs(P[P_clarity]) > 0.001f) {
        float lod = clamp(log2(maxdim / 120.0f), 2.0f, 9.0f);
        float3 bl = clamp(blurT.sample(sLin, uv, level(max(lod - X.blurScale, 0.0f))).rgb, float3(0.0f), float3(1.0f));
        float lb = dot(c, LUMA), lbl = dot(bl, LUMA);
        float mm = 1.0f - pow(fabs(2.0f * clamp(lb, 0.0f, 1.0f) - 1.0f), 2.0f) * 0.7f;
        c += (lb - lbl) * P[P_clarity] * 1.6f * mm;
    }

    // DREAM: desenfoques horneados aparte (DreamBaker) mezclados según la zona
    if (X.r0 > 0.5f) c = applyDream(c, uv, fuv, P, dz);

    // Resplandor (difusión tipo filtro de niebla) y halación (aureola rojiza alrededor de las luces fuertes)
    if (P[P_glow] > 0.0f || P[P_halation] > 0.0f) {
        float texLong = maxdim;
        if (P[P_glow] > 0.0f) {
            float3 c0 = c;
            float3 bl = blurAt(blurT, uv, clamp(log2(texLong * (0.012f + 0.05f * P[P_glowSize])), 2.0f, 9.0f), size, X.blurScale);
            float3 gc = bl * smoothstep(0.2f, 0.85f, dot(bl, LUMA));
            c = 1.0f - (1.0f - c) * (1.0f - clamp(gc * P[P_glow] * 0.95f, float3(0.0f), float3(1.0f)));
            c = mix(c, bl, P[P_glow] * 0.18f);
            c = mix(c0, c, P[P_glowOp]);
        }
        if (P[P_halation] > 0.0f) {
            float3 hb = blurAt(blurT, uv, clamp(log2(texLong * (0.012f + 0.036f * P[P_halSize])), 2.0f, 9.0f), size, X.blurScale);
            c += float3(1.0f, 0.30f, 0.08f) * smoothstep(0.55f, 0.95f, dot(hb, LUMA)) * P[P_halation] * P[P_halOp] * 0.6f;
        }
    }

    // Dreamy (efecto Orton): versión muy desenfocada y más luminosa mezclada en pantalla; colores pastel
    if (P[P_dream] > 0.0f) {
        float3 d0 = c;
        float3 bd = blurAt(blurT, uv, clamp(log2(maxdim * (0.010f + 0.075f * P[P_dreamSize])), 2.0f, 9.0f), size, X.blurScale);
        float lbd = dot(bd, LUMA);
        float3 bs = mix(float3(lbd), bd, 1.0f + 0.30f * P[P_dream]) * (1.0f + 0.45f * P[P_dream]);
        float3 scr = 1.0f - (1.0f - c) * (1.0f - clamp(bs * (0.85f * P[P_dream]), float3(0.0f), float3(1.0f)));
        float3 soft = mix(c, bd, 0.62f * P[P_dream]);
        c = mix(scr, soft, 0.45f);
        c = mix(c, float3(dot(c, LUMA)), 0.10f * P[P_dream]);
        c = mix(d0, c, P[P_dreamOp]);
    }

    // Capas «bajo el filtro» (fotos, fugas, polvo): se funden con la foto ANTES del filtro, la exposición y el tono, así el resto del
    // revelado las trata como parte de la imagen (doble exposición real).
    if (LY[0].x > 0.5f) { float3 cl0 = applyLayers(c, fuv, 0, outSize, X.dustLod, pmV, LY, ly0, ly1, ly2, ly3); org += cl0 - c; c = cl0; }

    // LUNA: muchos filtros la aclaran hasta borrarle los mares (para la tabla es solo «algo muy claro»). Antes del filtro se baja y se le
    // marcan las manchas lo que diga el control «Luna» (Luna.swift hace la cuenta para ESTE filtro). Solo dentro de la zona y solo lo que es
    // más claro que el cielo de ESE lado (en un atardecer no es igual por arriba que por abajo); con la foto desenfocada, no.
    float lunaH = 0.0f;
    if (X.mnR > 0.0f) {
        float2 q = (sp - float2(X.mnX, X.mnY) * size) / (X.mnR * maxdim);
        float d = length(q);
        float3 b0 = clamp(wide0, float3(0.0f), float3(1.0f));
        float3 back = float3(0.0f);                      // el cielo de detrás
        float y0 = dot(b0, LUMA), isSky = 1.0f;          // (1 = aquí se ve cielo; 0, luna)
        if (d < X.mnZone) {
            // el cielo de detrás: en el borde de la zona es el de la foto, y por dentro va de un lado a otro sin saltos
            float3 S = clamp(float3(X.mnA0, X.mnA1, X.mnA2) + float3(X.mnB0, X.mnB1, X.mnB2) * q.x + float3(X.mnC0, X.mnC1, X.mnC2) * q.y
                           + float3(X.mnD0, X.mnD1, X.mnD2) * (q.x * q.x - q.y * q.y) + float3(X.mnE0, X.mnE1, X.mnE2) * (2.0f * q.x * q.y), float3(0.0f), float3(1.0f));
            // y cuánta luz suelta la luna a esta distancia, y cuánta se queda: tanta como a la propia luna, y más con el «Tamaño» por debajo de 0
            float ring0 = dot(S, LUMA), a0 = clamp((X.mnT * pow(X.mnLow / X.mnMid, X.mnK) - ring0) / max(X.mnLow - ring0, 1e-3f), 0.12f, 1.0f), stay = 1.0f - (1.0f - a0) * X.mnOut, e = d - 1.15f;
            float3 glow = float3(X.mnGR, X.mnGG, X.mnGB) * exp(X.mnG0 + (e > 0.0f ? e * (X.mnG1 + e * X.mnG2) : max(e, -0.3f) * max(X.mnG1, -1.2f)));
            float shine = ring0;                   // el brillo que tiene aquí el cielo con esa luz encima
            if (X.mnGG > 0.0f && d > 0.75f) { shine = dot(l2s(s2l(S) + glow), LUMA); S = l2s(s2l(S) + glow * (stay * smoothstep(0.75f, 0.9f, d))); }
            back = S;
            float ring = dot(S, LUMA), gap = max(X.mnLow - ring, 1e-3f), t = max(y0 - ring, 0.0f) / gap;
            float low = max(X.mnT * pow(X.mnLow / X.mnMid, X.mnK), ring + LUNA_FLOOR * gap);      // donde queda lo más oscuro de la luna
            float a = ((low - ring) / gap - LUNA_SOFT) / (1.0f - LUNA_SOFT);
            float3 m = b0;
            if (y0 > ring + 1e-5f) {
                // entre el cielo y la luna (el borde, el resplandor) baja sin dar nunca la vuelta: lo que era más claro sigue siendo más claro, y
                // lo que apenas se separa del cielo (grano, nubes) no cambia. Así no sale un cerco
                float y1 = y0 > X.mnLow ? max(X.mnT * pow(y0 / X.mnMid, X.mnK), low) : ring + gap * (a * t + (1.0f - a) * LUNA_SOFT * (1.0f - exp(-t / LUNA_SOFT)));
                m = b0 * (y1 / y0);
                // el borde es cielo con luz de luna encima: al bajar esa luz vuelve el color del cielo (si no, quedaba gris)
                float edge = X.mnHalo > 0.0f ? 0.85f : 0.97f;          // (quemada, el borde empieza más adentro y no hay manchas)
                m += (S + (b0 - S) * ((y1 - ring) / (y0 - ring)) - m) * ((1.0f - smoothstep(0.0f, 1.0f, (y0 - X.mnLow) / max(X.mnMid - X.mnLow, 0.35f * gap))) * smoothstep(edge - 0.11f, edge, d));
            }
            // fuera del disco se resta la luz que suelta la luna, que es igual en todas direcciones: así las nubes de detrás se quedan como son
            // (en el borde, donde no se sabe si ya es cielo, según lo claro que sea)
            float far = max(smoothstep(1.0f, 1.12f, d), smoothstep(0.82f, 0.9f, d) * (1.0f - smoothstep(shine + 0.05f, shine + 0.08f + 0.6f * max(X.mnLow - shine, 0.0f), y0)));
            if (far > 0.0f && X.mnGG > 0.0f) {
                float3 l0 = max(s2l(b0), float3(1e-5f)), g = glow * (1.0f - stay);
                float3 u = g / l0; u *= u;
                // (nunca más luz de la que hay, ni, junto a la luna, dejando el cielo más oscuro que el de detrás)
                float3 v = max(l0 - g / sqrt(sqrt(1.0f + u * u)), min(l0, s2l(S) * (0.95f * (1.0f - smoothstep(1.15f, 1.6f, d)))));
                m = mix(m, l2s(v), far);
            }
            float w = (1.0f - smoothstep(X.mnGG > 0.0f ? 0.8f * X.mnZone : min(1.08f, 0.8f * X.mnZone), X.mnZone, d))      // (se funde con el cielo)
                    * (1.0f - clamp(P[P_dzBlur] * 8.0f, 0.0f, 1.0f)) * (1.0f - clamp(P[P_dream] * P[P_dreamOp], 0.0f, 1.0f));
            c += (m - b0) * w;
            lunaH = w * X.mnDim * min(t, 1.0f);
            isSky = max(smoothstep(0.93f, 1.03f, d), 1.0f - clamp((y0 - shine) / max(X.mnLow - shine, 0.02f), 0.0f, 1.0f));
        }
        // «Resplandor»: luz de luna de más sobre el cielo (y sobre la parte oscura de una luna creciente), fuerte junto al borde y con una cola larga
        if (X.mnAdd > 0.0f && d < 12.0f) {
            float x = max(length(q - float2(X.mnLitX, X.mnLitY)) - X.mnLitR, 0.0f) / X.mnWide;
            float3 g = float3(X.mnHR, X.mnHG, X.mnHB) * (X.mnAdd * (0.5f * exp(-1.6f * x) + 0.5f * exp(-0.45f * x)) * (1.0f - smoothstep(7.0f, 12.0f, d)));
            float3 l0 = s2l(clamp(c, float3(0.0f), float3(1.0f)));
            c += l2s(l0 + g * isSky * (1.0f - l0)) - l2s(l0);
            // (el filo de la luna nunca más oscuro que esa luz: si no, quedaba una raya)
            l0 = s2l(back);
            c += max(l2s(l0 + g * (1.0f - l0)) - c, float3(0.0f)) * (smoothstep(0.8f, 0.92f, d) * (1.0f - smoothstep(1.1f, 1.4f, d)));
        }
    }

    // EL ORDEN: primero se ajusta la foto (exposición, balance de blancos, pincel, luces, sombras, contraste, saturación, piel y HSL) y
    // DESPUÉS se le pone el filtro, como si se hubiera hecho así con la cámara. Los efectos (flash, fugas), el desvanecido, el tono
    // dividido, las curvas y el grano van encima del filtro. Hasta la 0.43 los ajustes iban después: al bajar la exposición, lo que el
    // filtro había quemado se ponía gris, y el tono de piel no encontraba la piel. Sin filtro de VSCO (looks, Dream) no cambia nada.
    bool withLut = X.lutAmt > 0.0f;
    float riskX = P[P_flash] * P[P_flashOp] + 0.5f * P[P_leak] * P[P_leakOp] + 0.4f * P[P_halation] * P[P_halOp] + 0.3f * P[P_glow] * P[P_glowOp]
                + 0.25f * P[P_dream] * P[P_dreamOp];
    // Exposición y balance de blancos en lineal
    float3 lin = toLin22(c);
    lin *= exp2(P[P_exposure]);
    lin.r *= 1.0f + P[P_temp] * 0.30f;
    lin.b *= 1.0f - P[P_temp] * 0.30f;
    lin.g *= 1.0f - P[P_tint] * 0.15f;
    lin.r *= 1.0f + P[P_tint] * 0.05f;
    lin.b *= 1.0f + P[P_tint] * 0.05f;
    // Pincel de aclarar / oscurecer (en luz lineal): oscurecer multiplica; aclarar acerca a blanco sin quemar. X.r1 = 1 aplica, 2 enseña las zonas
    if (X.r1 > 0.5f) {
        float4 mk = maskT.sample(sLin, uv);
        if (X.r1 > 1.5f) {            // vista de zonas pintadas: ámbar = aclarar, azul = oscurecer, verde = piel
            float3 vv = org * 0.5f;
            vv = mix(vv, float3(0.25f, 0.92f, 0.50f), clamp(mk.b * 0.75f, 0.0f, 0.75f));
            vv = mix(vv, float3(1.0f, 0.82f, 0.30f), clamp(mk.r * 0.9f, 0.0f, 0.9f));
            vv = mix(vv, float3(0.18f, 0.42f, 1.0f), clamp(mk.g * 0.9f, 0.0f, 0.9f));
            if (X.hdr < 0.5f) outSDR.write(float4(vv, 1.0f), gid);
            else { outBase.write(float4(vv, 1.0f), gid); outHDR.write(float4(s2l(vv), 1.0f), gid); }
            return;
        }
        lin *= exp2(-2.2f * mk.g);
        float3 lc2 = clamp(lin, float3(0.0f), float3(1.0f));
        lin += (1.0f - pow(1.0f - lc2, float3(1.0f + 1.9f * mk.r))) - lc2;
    }
    if (!withLut) {
        if (P[P_flash] > 0.0f) lin = flashLight(lin, fuv, P);
        if (P[P_leak] > 0.0f) lin += leakLightP(fuv, outSize, P) * P[P_leakOp];
    }
    float risk = clamp(0.35f * max(P[P_exposure], 0.0f) + (withLut ? 0.0f : riskX), 0.0f, 1.0f);
    if (risk > 0.0f) lin = highlightCompress(lin, 1.0f - 0.45f * risk);
    c = toSrgb22(lin);

    // Blancos / negros
    float wp = 1.0f - P[P_whites] * 0.2f;
    float bp = -P[P_blacks] * 0.1f;
    c = (c - bp) / (wp - bp);

    // Altas luces / sombras
    float l = dot(c, LUMA);
    float sm = pow(clamp(1.0f - l, 0.0f, 1.0f), 2.0f);
    float hm = pow(clamp(l, 0.0f, 1.0f), 2.0f);
    c += P[P_shadows] * 0.30f * sm;
    c += P[P_highlights] * 0.30f * hm;
    c = max(c, float3(0.0f));

    // Contraste (curva S suave con el pivote cerca del brillo medio de la foto)
    float pv = mix(0.5f, clamp(X.imgMean, 0.25f, 0.7f), 0.6f);
    float3 cc = clamp(c, float3(0.0f), float3(1.0f));
    float3 tt = mix(0.5f * cc / pv, 0.5f + 0.5f * (cc - pv) / (1.0f - pv), select(float3(0.0f), float3(1.0f), cc >= float3(pv)));
    float3 ss = tt * tt * (3.0f - 2.0f * tt);
    float3 sc = mix(2.0f * ss * pv, pv + 2.0f * (ss - 0.5f) * (1.0f - pv), select(float3(0.0f), float3(1.0f), ss >= float3(0.5f)));
    c = mix(c, sc, clamp(P[P_contrast], 0.0f, 1.0f));
    if (P[P_contrast] < 0.0f) {
        float3 w = 1.0f - clamp(abs(c - pv) / max(pv, 1.0f - pv), float3(0.0f), float3(1.0f));
        c = mix(c, float3(pv), -P[P_contrast] * 0.5f * w);
    }

    // Suavizado de luces (hombro de película)
    if (P[P_rolloff] > 0.0f) {
        float kn = 1.0f - 0.5f * pow(P[P_rolloff], 0.7f);
        float3 over = max(c - kn, float3(0.0f));
        c = c - over + (1.0f - kn) * precise::tanh(over / (1.0f - kn));
    }

    if (!withLut) {
        if (P[P_fade] > 0.0f) c = fadeUp(c, P, X.imgBlack);
    }

    // Saturación y vibrance
    float g0 = dot(c, LUMA);
    float satM = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    float k = (1.0f + P[P_saturation]) * (1.0f + P[P_vibrance] * (1.0f - clamp(satM * 1.5f, 0.0f, 1.0f)));
    float dk = k - 1.0f;
    if (dk > 0.0f) dk *= 1.0f - 0.22f * smoothstep(0.78f, 1.0f, g0) - 0.18f * (1.0f - smoothstep(0.0f, 0.12f, g0));
    k = 1.0f + dk;
    c = max(mix(float3(g0), c, k), float3(0.0f));
    if (!withLut) {
        if (P[P_flash] > 0.0f) c = flashBurn(c, P);
    }

    // Tono de piel: gira el matiz solo en lo que parece piel
    c = applySkin(c, uv, P, X.skinGain, blurT, size, X.blurScale, X.r2, X.r2 > 0.5f ? maskT.sample(sLin, uv).b : 0.0f);

    // HSL por colores
    if (X.hslAny > 0.5f) {
        float3 hsv = rgb2hsv(clamp(c, float3(0.0f), float3(1.0f)));
        float sw = smoothstep(0.02f, 0.2f, hsv.y);
        float3 d = float3(0.0f);
        d += hslBand(hsv.x, 0.0f,   P[P_hslH0], P[P_hslS0], P[P_hslL0]);
        d += hslBand(hsv.x, 30.0f,  P[P_hslH1], P[P_hslS1], P[P_hslL1]);
        d += hslBand(hsv.x, 60.0f,  P[P_hslH2], P[P_hslS2], P[P_hslL2]);
        d += hslBand(hsv.x, 120.0f, P[P_hslH3], P[P_hslS3], P[P_hslL3]);
        d += hslBand(hsv.x, 180.0f, P[P_hslH4], P[P_hslS4], P[P_hslL4]);
        d += hslBand(hsv.x, 240.0f, P[P_hslH5], P[P_hslS5], P[P_hslL5]);
        d += hslBand(hsv.x, 280.0f, P[P_hslH6], P[P_hslS6], P[P_hslL6]);
        d += hslBand(hsv.x, 320.0f, P[P_hslH7], P[P_hslS7], P[P_hslL7]);
        hsv.x = fract(hsv.x + d.x * sw * 30.0f / 360.0f);
        hsv.y = clamp(hsv.y * (1.0f + d.y * sw), 0.0f, 1.0f);
        hsv.z = clamp(hsv.z * (1.0f + d.z * sw * 0.5f), 0.0f, 1.0f);
        c = hsv2rgb(hsv);
    }

    // Filtro de VSCO: tabla de color 3D (25x25x25) medida en las exportaciones
    if (withLut) {
        float3 q = clamp(c, float3(0.0f), float3(1.0f)) * (24.0f / 25.0f) + 0.5f / 25.0f;
        float3 lc = lut.sample(sLin, q).rgb;
        float3 o = c + (lc - c) * X.lutAmt;
        // Por encima del 100 % se exagera el filtro, pero el color nunca cruza el gris hacia el lado contrario
        // (en los de blanco y negro salían zonas de color: el rojo se volvía cian).
        if (X.lutAmt > 1.0f) {
            const float3 W = float3(0.2126f, 0.7152f, 0.0722f);
            float yo = dot(o, W);
            float3 cc = c - dot(c, W), co = o - yo;
            float n = length(cc);
            if (n > 1e-5f) {
                float3 u = cc / n;
                float pf = min(dot(lc - dot(lc, W), u), 0.0f);
                float po = dot(co, u);
                if (po < pf) co += (pf - po) * u;
            }
            o = yo + co;
        }
        c = clamp(o, float3(0.0f), float3(1.0f));
        // lo que va encima del filtro
        if (riskX > 0.0f) {
            float3 l2 = toLin22(c);
            if (P[P_flash] > 0.0f) l2 = flashLight(l2, fuv, P);
            if (P[P_leak] > 0.0f) l2 += leakLightP(fuv, outSize, P) * P[P_leakOp];
            c = toSrgb22(highlightCompress(l2, 1.0f - 0.45f * min(riskX, 1.0f)));
        }
        if (P[P_fade] > 0.0f) c = fadeUp(c, P, X.imgBlack);
        if (P[P_flash] > 0.0f) c = flashBurn(c, P);
    }

    // Tono dividido (multiplicativo, conserva la luminosidad)
    if (P[P_shSat] > 0.0f || P[P_hiSat] > 0.0f || P[P_midSat] > 0.0f) {
        c = max(c, float3(0.0f));
        float lq = dot(clamp(c, float3(0.0f), float3(1.0f)), LUMA);
        float shM = pow(clamp(1.0f - lq, 0.0f, 1.0f), 1.4f);
        float hiM = pow(clamp(lq, 0.0f, 1.0f), 1.4f);
        float mdM = 1.0f - fabs(2.0f * lq - 1.0f);
        mdM = mdM * mdM * (3.0f - 2.0f * mdM);
        float3 sc3 = hue2rgb(P[P_shHue] / 360.0f);
        float3 hc3 = hue2rgb(P[P_hiHue] / 360.0f);
        float3 mc3 = hue2rgb(P[P_midHue] / 360.0f);
        float3 ct = c * (1.0f + (sc3 - 1.0f) * min(P[P_shSat] * 0.9f * shM, 1.0f))
                      * (1.0f + (hc3 - 1.0f) * min(P[P_hiSat] * 0.4f * hiM, 1.0f))
                      * (1.0f + (mc3 - 1.0f) * min(P[P_midSat] * 0.7f * mdM, 1.0f));
        c = ct * min(dot(c, LUMA) / max(dot(ct, LUMA), 1e-3f), 3.0f);
    }

    // Presupuesto de teñido de los looks sin tabla 3D
    if (X.capOn > 0.5f) {
        float lo = dot(org, LUMA), lc = dot(c, LUMA);
        float3 cn3 = c - lc;
        float co = length(org - lo), cn = length(cn3);
        if (cn > 1e-4f) {
            float lq = clamp(lc, 0.0f, 1.0f);
            float budget = mix(0.115f, 0.022f, smoothstep(0.60f, 0.95f, lq)) * clamp(lq / 0.4f, 0.2f, 1.0f) * X.capZ;
            float allow = co * X.capY + budget;
            float xq = cn / allow;
            float yq = xq < 0.7f ? xq : 0.7f + 0.3f * precise::tanh((xq - 0.7f) / 0.3f);
            c = lc + cn3 * (yq * allow / cn);
        }
    }

    // Curvas (maestra + R, G, B ya compuestas)
    if (X.curveOn > 0.5f) {
        float3 q = clamp(c, float3(0.0f), float3(1.0f));
        c = float3(tbl(CRV, q.r), tbl(CRV + 256, q.g), tbl(CRV + 512, q.b));
    }

    // Viñeta
    float r = length(fuv - 0.5f) * 1.4142f;
    c *= 1.0f + P[P_vignette] * 0.8f * smoothstep(0.25f, 1.0f, r);

    // Polvo, pelos y arañazos: textura generada una vez, anclada al encuadre (motas claras = polvo en el negativo, oscuras = en el escáner)
    if (P[P_dust] > 0.0f) {
        float2 dq = float2(fuv.x, 1.0f - fuv.y) * outSize / max(outSize.x, outSize.y);
        float4 D = dustT.sample(sDust, dq, level(X.dustLod));
        float w1 = smoothstep(0.0f, 0.5f, P[P_dust]), w2 = smoothstep(0.3f, 1.0f, P[P_dust]);
        float lt = clamp(D.r * w1 + D.g * w2, 0.0f, 1.0f);
        float dkk = clamp(D.b * w1 + D.a * w2, 0.0f, 1.0f);
        c = mix(c, float3(1.0f, 0.97f, 0.92f), lt * (0.30f + 0.55f * P[P_dust]) * P[P_dustOp]);
        c *= 1.0f - dkk * (0.30f + 0.45f * P[P_dust]) * P[P_dustOp];
    }

    // Capas «sobre el filtro»: encima del color ya revelado, pero antes del grano (el grano cubre también las capas)
    if (LY[0].x > 0.5f) c = applyLayers(c, fuv, 1, outSize, X.dustLod, pmV, LY, ly0, ly1, ly2, ly3);

    // Cuánto del color original queda tras la edición (0 en blanco y negro o si cambia el tono): en esa medida vuelve la parte viva.
    // Con desenfoques (Dream, Dreamy) no se devuelve: es detalle nítido y se vería por encima.
    if (X.r4 > 0.5f) {
        float3 co = org - dot(org, LUMA), cf = clamp(c, float3(0.0f), float3(1.0f));
        cf -= dot(cf, LUMA);
        float keep = clamp(dot(cf, co) / max(dot(co, co), 1e-4f), 0.0f, 1.0f);
        wide *= keep * (X.r0 > 0.5f ? 0.0f : 1.0f) * (1.0f - clamp(P[P_dream] * P[P_dreamOp], 0.0f, 1.0f));
    }

    // GRANO (modelo medido en exportaciones de VSCO): casi solo de brillo, de paso de banda, anclado a los píxeles de la foto completa
    if (P[P_grain] > 0.0f) {
        float3 cg = clamp(c, float3(0.0f), float3(1.0f));
        float lum = dot(cg, LUMA);
        float2 posFull = (dU + 0.5f * outSize) * X.grainScale;
        float4 gt = grainFetch(grainT, posFull / 1024.0f, X.grainLod);
        float3 g3 = float3(gt.r);
        if (P[P_grainColor] > 0.0f) g3 = sqrt(1.0f - P[P_grainColor]) * float3(gt.r) + sqrt(P[P_grainColor]) * gt.gba;
        float3 curve = mix(float3(grainCurve(lum)), float3(grainCurve(cg.r), grainCurve(cg.g), grainCurve(cg.b)), GRAIN_PERCH);
        float ampL = clamp(pow(X.refLong / 4032.0f, -0.33f), 0.5f, 2.5f);
        c += g3 * curve * (P[P_grain] * GRAIN_AMP * ampL * X.grainGain * tonalWeight(lum, P[P_grainShadow], P[P_grainMid], P[P_grainHigh]));
    }

    // Grano de Dream: fino, casi blanco y fuerte; su propio patrón y tamaño
    if (P[P_dzGrain] > 0.0f) {
        float3 cg = clamp(c, float3(0.0f), float3(1.0f));
        float lum = dot(cg, LUMA);
        float2 posFull = (dU + 0.5f * outSize) * X.grainScale;
        float4 gt = grainFetch(dzGrainT, posFull / 1024.0f, X.dzGrainLod);
        float gmode = P[P_dzGrainMode] < 0.5f ? 2.0f : floor(P[P_dzGrainMode] + 0.5f);
        float colAmt = gmode > 3.5f ? 0.25f : 0.017f;
        float amul = gmode < 1.5f ? 0.8f : ((gmode > 2.5f && gmode < 3.5f) ? 1.6f : 1.0f);
        float3 g3 = sqrt(1.0f - colAmt) * float3(gt.r) + sqrt(colAmt) * gt.gba;
        float tw = (0.30f + 0.70f * smoothstep(0.0f, 0.28f, lum)) * (1.0f - 0.25f * smoothstep(0.8f, 1.0f, lum));
        c += g3 * (P[P_dzGrain] * 0.085f * amul * X.dzGrainGain * tw);
    }

    float3 res = clamp(c, float3(0.0f), float3(1.0f));
    float3 frC = clamp(frL.rgb, float3(0.0f), float3(1.0f));
    if (X.hdr < 0.5f) {
        res += wide;
        if (fg.on) res = mix(res, frC, float3(frL.a));
        outSDR.write(float4(res, 1.0f), gid);
    }

    if (X.hdr > 0.5f) {
        // Base del archivo HDR: la curva que mide el HEIC de VSCO frente a su JPG SDR. Depende de si hay filtro:
        // sin filtro casi neutra (PCN); con filtro, la de VSCO con filtro (PCR/PCG/PCB), según la intensidad del filtro.
        // HB: curva de la base medida para ESTE filtro (hdrbase.json; la de «sin filtro» si no está medido)
        float3 pcf = float3(pcurve(HB, res.r), pcurve(HB + 21, res.g), pcurve(HB + 42, res.b));
        float3 pcn = float3(pcurve(PCN, res.r), pcurve(PCN, res.g), pcurve(PCN, res.b));
        float3 pc = mix(pcn, pcf, clamp(X.lutAmt, 0.0f, 1.0f));
        float3 b = res + X.bodyK * (pc - res);
        float y = dot(s2l(res), LUMA);
        float e = l2s1(y);
        float e2 = e + X.bodyK * (tcv(e) - e);
        float gn = (1.0f - X.bodyK) * X.hdrAmt * smoothstep(0.30f, 1.0f, y) + X.bodyK * 1.3f * gsh(e2);
        // El brillo fuerte es solo para las luces de verdad: lo que ya está quemado en la foto original (sol, farolas). Lo claro que conserva
        // su detalle (una luna llena, una nube, una pared blanca) se queda en el medio paso que lleva el resto de la foto.
        float lit = smoothstep(0.955f, 0.995f, max(wide0.r, max(wide0.g, wide0.b)));
        gn = (min(gn, 0.5f) + max(gn - 0.5f, 0.0f) * lit) * (1.0f - X.r6) * (1.0f - lunaH);      // (la luna no brilla de más: lo dice su control)
        b = clamp(b, float3(0.0f), float3(1.0f)) + wide;
        float3 hdr = s2lx(b) * exp2(gn);
        // El marco se pinta encima al final, sin la curva de la base ni ganancia HDR (como en el editor web y como la parte
        // del marco que queda fuera de la foto). Antes la parte que cae SOBRE la foto (Tinta, Escáner) se aclaraba o teñía.
        if (fg.on) { b = mix(b, frC, float3(frL.a)); hdr = mix(hdr, s2l(frC), float3(frL.a)); }
        if (X.r5 > 0.5f) b = srgb2p3(b);
        outBase.write(float4(b, 1.0f), gid);
        outHDR.write(float4(hdr, 1.0f), gid);
    }
}

// ---------- Capas ----------
// Van encima del resultado ya terminado (filtro, look y grano incluidos): la misma foto con otro preajuste, otra foto, una fuga de luz o
// polvo, cada una con su mezcla y su opacidad. El marco no se toca. En HDR se mezcla sobre la versión normal y cada punto conserva el
// brillo extra que ya tenía. (La doble exposición es otra cosa: se expone antes del filtro, en `develop`.)
struct Stack {              // mismo orden que `StackUniforms` en ImageEngine.swift (todo Float)
    float outW, outH, canvasW, canvasH;
    float frOn, frEdge, hdr, p3;
    float ftw0, ftw1, ftw2, dustLod;
    float ftc0, ftc1, ftc2, r0;
};
kernel void capas(texture2d<float, access::read> inT [[texture(0)]],
                  texture2d<float, access::read> hdrInT [[texture(1)]],
                  texture2d<float, access::write> outT [[texture(2)]],
                  texture2d<float, access::write> hdrOutT [[texture(3)]],
                  texture2d<float> ly0 [[texture(4)]],
                  texture2d<float> ly1 [[texture(5)]],
                  texture2d<float> ly2 [[texture(6)]],
                  texture2d<float> ly3 [[texture(7)]],
                  texture2d<float> frTex [[texture(8)]],
                  constant float *P [[buffer(0)]],
                  constant Stack &X [[buffer(1)]],
                  constant float4 *LY [[buffer(2)]],
                  uint2 gid [[thread_position_in_grid]]) {
    if (gid.x >= outT.get_width() || gid.y >= outT.get_height()) return;
    float2 outSize = float2(X.outW, X.outH);
    FrameGeo fg = frGeometry(outSize, float2(X.canvasW, X.canvasH), P, X.frOn > 0.5f);
    float2 cvSize = fg.cv;
    float2 dO = float2(float(gid.x) + 0.5f - 0.5f * cvSize.x, 0.5f * cvSize.y - float(gid.y) - 0.5f);  // y hacia arriba
    float2 dU = fg.on ? (dO - fg.cen) / fg.sc : dO;
    float2 fuv = float2(dU.x, -dU.y) / outSize + 0.5f;                                                 // y hacia abajo, en el encuadre
    float3 b = inT.read(gid).rgb, r = b;
    if (fuv.x >= 0.0f && fuv.x <= 1.0f && fuv.y >= 0.0f && fuv.y <= 1.0f) {
        float keep = 0.0f;                                // lo que tapa el marco
        if (fg.on) keep = clamp(frameLayerG(dO, fg, P, outSize, 1.0f, frTex, float4(X.ftw0, X.ftw1, X.ftw2, 1.0f), float3(X.ftc0, X.ftc1, X.ftc2)).a, 0.0f, 1.0f);
        r = mix(applyLayers(b, fuv, 1, outSize, X.dustLod, 0.0f, LY, ly0, ly1, ly2, ly3), b, keep);
    }
    outT.write(float4(X.p3 > 0.5f ? srgb2p3(r) : r, 1.0f), gid);
    if (X.hdr > 0.5f) {
        float3 h = hdrInT.read(gid).rgb;
        float yb = dot(s2lx(b), LUMA), yh = dot(h, LUMA);
        float gain = yb > 1e-4f ? clamp(yh / yb, 0.5f, 16.0f) : 1.0f;
        hdrOutT.write(float4(s2lx(r) * gain, 1.0f), gid);
    }
}
