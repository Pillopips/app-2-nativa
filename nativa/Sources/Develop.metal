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
    float blurScale;   // log2(lado largo de la foto / lado largo de la textura de desenfoque)
    float pad0;
    float pad1;
};

constant float3 LUMA = float3(0.2126f, 0.7152f, 0.0722f);

constexpr sampler sLin(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::linear);

// ---------- utilidades de color ----------
inline float3 toLin22(float3 c) { return pow(max(c, float3(0.0f)), float3(2.2f)); }
inline float3 toSrgb22(float3 c) { return pow(max(c, float3(0.0f)), float3(1.0f / 2.2f)); }

inline float3 s2l(float3 c) {
    float3 lo = c / 12.92f;
    float3 hi = pow((max(c, float3(0.0f)) + 0.055f) / 1.055f, float3(2.4f));
    return select(hi, lo, c <= float3(0.04045f));
}
inline float l2s1(float v) {
    return v <= 0.0031308f ? v * 12.92f : 1.055f * pow(v, 1.0f / 2.4f) - 0.055f;
}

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
    float m2 = knee + a * tanh((m - knee) / a);
    float3 y = x * (m2 / m);
    return mix(y, float3(m2), smoothstep(1.0f, 2.2f, m));
}

// ---------- curva del HDR de VSCO (medida en 5 fotos) ----------
constant float TX[21] = {0, 21, 33, 45, 57, 69, 81, 93, 105, 117, 129, 141, 153, 165, 177, 189, 201, 213, 225, 237, 255};
constant float TY[21] = {32, 34, 39, 46, 52, 59, 64, 70, 76, 83, 90, 99, 108.5, 122, 138, 158, 184, 214, 242, 249, 250};
constant float GX[12] = {0, 0.1, 0.175, 0.25, 0.35, 0.45, 0.55, 0.65, 0.75, 0.85, 0.95, 1.0};
constant float GY[12] = {0.2, 0.2, 0.22, 0.28, 0.32, 0.37, 0.39, 0.39, 0.41, 0.48, 0.8, 1.0};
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

inline float3 readC(texture2d<float, access::read> t, int2 p, int2 mx) {
    return clamp(t.read(uint2(clamp(p, int2(0), mx))).rgb, float3(0.0f), float3(1.0f));
}

inline float tbl(constant float *T, float v) {
    float x = clamp(v, 0.0f, 1.0f) * 255.0f;
    int i = int(min(floor(x), 254.0f));
    return mix(T[i], T[i + 1], x - float(i));
}

kernel void develop(texture2d<float, access::read> src [[texture(0)]],
                    texture2d<float> blurT [[texture(1)]],
                    texture3d<float> lut [[texture(2)]],
                    texture2d<float, access::write> outSDR [[texture(3)]],
                    texture2d<float, access::write> outBase [[texture(4)]],
                    texture2d<float, access::write> outHDR [[texture(5)]],
                    constant float *P [[buffer(0)]],
                    constant Extra &X [[buffer(1)]],
                    constant float *CRV [[buffer(2)]],
                    uint2 gid [[thread_position_in_grid]])
{
    uint W = src.get_width(), H = src.get_height();
    if (gid.x >= W || gid.y >= H) return;
    float2 size = float2(float(W), float(H));
    float2 uv = (float2(gid) + 0.5f) / size;
    int2 mx = int2(int(W) - 1, int(H) - 1);
    float maxdim = max(size.x, size.y);

    float3 base = readC(src, int2(gid), mx);
    float3 org = base;
    float3 c = base;

    // Nitidez (máscara de enfoque ligera; el radio crece con el tamaño de la foto)
    if (P[P_sharpen] > 0.0f) {
        int t = int(round(max(1.0f, maxdim / 1600.0f)));
        int2 g = int2(gid);
        float3 bl = (readC(src, g + int2(t, 0), mx) + readC(src, g - int2(t, 0), mx)
                   + readC(src, g + int2(0, t), mx) + readC(src, g - int2(0, t), mx)) * 0.25f;
        c += (c - bl) * P[P_sharpen] * 2.0f;
    }

    // Claridad (contraste local con un desenfoque grande)
    if (fabs(P[P_clarity]) > 0.001f) {
        float lod = clamp(log2(maxdim / 120.0f), 2.0f, 9.0f);
        float3 bl = blurT.sample(sLin, uv, level(max(lod - X.blurScale, 0.0f))).rgb;
        float lb = dot(c, LUMA), lbl = dot(bl, LUMA);
        float mm = 1.0f - pow(fabs(2.0f * clamp(lb, 0.0f, 1.0f) - 1.0f), 2.0f) * 0.7f;
        c += (lb - lbl) * P[P_clarity] * 1.6f * mm;
    }

    // Filtro de VSCO: tabla de color 3D (25x25x25) medida en las exportaciones
    if (X.lutAmt > 0.0f) {
        float3 q = clamp(c, float3(0.0f), float3(1.0f)) * (24.0f / 25.0f) + 0.5f / 25.0f;
        float3 lc = lut.sample(sLin, q).rgb;
        c = clamp(c + (lc - c) * X.lutAmt, float3(0.0f), float3(1.0f));
    }

    // Exposición y balance de blancos en lineal
    float3 lin = toLin22(c);
    lin *= exp2(P[P_exposure]);
    lin.r *= 1.0f + P[P_temp] * 0.30f;
    lin.b *= 1.0f - P[P_temp] * 0.30f;
    lin.g *= 1.0f - P[P_tint] * 0.15f;
    lin.r *= 1.0f + P[P_tint] * 0.05f;
    lin.b *= 1.0f + P[P_tint] * 0.05f;
    float risk = clamp(0.35f * max(P[P_exposure], 0.0f), 0.0f, 1.0f);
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
        c = c - over + (1.0f - kn) * tanh(over / (1.0f - kn));
    }

    // Desvanecido: levanta las sombras con el color del tono de sombras
    if (P[P_fade] > 0.0f) {
        float fd = P[P_fade] * clamp(1.0f - X.imgBlack / 0.14f, 0.3f, 1.0f);
        float3 fog = mix(float3(1.0f), hue2rgb(P[P_shHue] / 360.0f) * 1.15f, clamp(P[P_shSat], 0.0f, 1.0f) * 0.8f);
        c = c * (1.0f - fd * 0.04f) + fd * 0.17f * pow(clamp(1.0f - c, float3(0.0f), float3(1.0f)), float3(2.0f)) * fog;
    }

    // Saturación y vibrance
    float g0 = dot(c, LUMA);
    float satM = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
    float k = (1.0f + P[P_saturation]) * (1.0f + P[P_vibrance] * (1.0f - clamp(satM * 1.5f, 0.0f, 1.0f)));
    float dk = k - 1.0f;
    if (dk > 0.0f) dk *= 1.0f - 0.22f * smoothstep(0.78f, 1.0f, g0) - 0.18f * (1.0f - smoothstep(0.0f, 0.12f, g0));
    k = 1.0f + dk;
    c = max(mix(float3(g0), c, k), float3(0.0f));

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
            float yq = xq < 0.7f ? xq : 0.7f + 0.3f * tanh((xq - 0.7f) / 0.3f);
            c = lc + cn3 * (yq * allow / cn);
        }
    }

    // Curvas (maestra + R, G, B ya compuestas)
    if (X.curveOn > 0.5f) {
        float3 q = clamp(c, float3(0.0f), float3(1.0f));
        c = float3(tbl(CRV, q.r), tbl(CRV + 256, q.g), tbl(CRV + 512, q.b));
    }

    // Viñeta
    float2 fuv = uv;
    float r = length(fuv - 0.5f) * 1.4142f;
    c *= 1.0f + P[P_vignette] * 0.8f * smoothstep(0.25f, 1.0f, r);

    float3 res = clamp(c, float3(0.0f), float3(1.0f));
    if (X.hdr < 0.5f) outSDR.write(float4(res, 1.0f), gid);

    if (X.hdr > 0.5f) {
        // Base del archivo HDR: la curva por canal que mide el HEIC de VSCO frente a su JPG SDR
        float3 pc = float3(pcurve(PCR, res.r), pcurve(PCG, res.g), pcurve(PCB, res.b));
        float3 b = res + X.bodyK * (pc - res);
        float y = dot(s2l(res), LUMA);
        float e = l2s1(y);
        float e2 = e + X.bodyK * (tcv(e) - e);
        float gn = (1.0f - X.bodyK) * X.hdrAmt * smoothstep(0.30f, 1.0f, y) + X.bodyK * 1.3f * gsh(e2);
        float3 hdr = s2l(b) * exp2(gn);
        outBase.write(float4(b, 1.0f), gid);
        outHDR.write(float4(hdr, 1.0f), gid);
    }
}
