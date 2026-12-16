// Marcos de Editor 2: port a Metal de los marcos del sombreador del editor web (frN, frFbm, frBox, frHv, frOver, frTxt,
// frStroke, frMargins, frameLayer y la geometría del principio de main()). Misma matemática, mismos estilos, mismos parámetros.
//
// CONVENCIÓN: todo va en la convención del editor web: píxeles de la textura de salida, eje y HACIA ARRIBA, medidos desde el
// centro del lienzo (dO = float2(px - 0.5*W, 0.5*H - py) con px, py = centro del píxel y W, H = tamaño del lienzo).
// Se incluye desde Develop.metal después de sus utilidades y de `struct Extra`. No depende de nada de Develop.metal
// (solo de ParamIndex.h): las utilidades propias llevan el prefijo fr_ / fr.
#pragma once
#include <metal_stdlib>
#include "ParamIndex.h"
using namespace metal;

// Textura del texto: lineal con mipmaps y sin repetir (como LINEAR_MIPMAP_LINEAR + CLAMP_TO_EDGE del web)
constexpr sampler frTxtSmp(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::linear);

// smoothstep con la fórmula explícita: también vale con edge0 > edge1 (Escáner lo usa así), como en la GPU del editor web
inline float fr_ss(float e0, float e1, float x) {
    float t = clamp((x - e0) / (e1 - e0), 0.0f, 1.0f);
    return t * t * (3.0f - 2.0f * t);
}

inline float3 fr_hue2rgb(float h) {
    float3 p = abs(fract(float3(h) + float3(0.0f, 2.0f / 3.0f, 1.0f / 3.0f)) * 6.0f - 3.0f) - 1.0f;
    return clamp(p, float3(0.0f), float3(1.0f));
}

// hash12 del web (Dave Hoskins)
inline float fr_hash12(float2 p) {
    float3 p3 = fract(float3(p.x, p.y, p.x) * 0.1031f);
    p3 += dot(p3, p3.yzx + 33.33f);
    return fract((p3.x + p3.y) * p3.z);
}

// Ruido de valor suavizado
inline float frN(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0f - 2.0f * f);
    float a = mix(fr_hash12(i), fr_hash12(i + float2(1.0f, 0.0f)), f.x);
    float b = mix(fr_hash12(i + float2(0.0f, 1.0f)), fr_hash12(i + float2(1.0f, 1.0f)), f.x);
    return mix(a, b, f.y);
}

inline float frFbm(float2 p) {
    float s = 0.0f, a = 0.5f;
    for (int k = 0; k < 5; k++) { s += a * frN(p); p = p * 2.03f + 17.3f; a *= 0.5f; }
    return s / 0.96875f;
}

// Distancia con signo a un rectángulo de semilados hp y esquinas de radio r
inline float frBox(float2 p, float2 hp, float r) {
    float2 q = abs(p) - hp + r;
    return length(max(q, float2(0.0f))) + min(max(q.x, q.y), 0.0f) - r;
}

inline float frHv(float seed, float k) { return fr_hash12(float2(seed * 0.731f + k * 7.13f, k + 1.7f)); }

// Composición «encima» (alfa recto)
inline void frOver(thread float &A, thread float3 &C, float a, float3 c) {
    float n = A + a - A * a;
    C = (C * A * (1.0f - a) + c * a) / max(n, 1e-4f);
    A = n;
}

// Texto: q.x = distancia a lo largo desde el inicio, q.y = altura sobre la línea base; h = altura de las mayúsculas en px.
// Textura 4096 x 256: 4 filas de 64 texels; la fila 0 de MEMORIA es la de ARRIBA (v = 0) y la línea base de la fila r está
// en y = r*64 + 50 contando desde arriba (FrameText.swift la dibuja así). tw4 = ancho útil de cada fila (uFrTw).
// zoom = píxeles de pantalla por píxel de salida (1 al exportar): el nivel de mipmap sale de ahí (en un kernel no hay derivadas).
inline float frTxt(int row, float2 q, float h, texture2d<float> ftex, float4 tw4, float zoom) {
    float texel = h / 36.0f;
    if (!(texel > 0.0f)) return 0.0f;
    float tx = q.x / texel, ty = q.y / texel;
    float tw = row == 0 ? tw4.x : (row == 1 ? tw4.y : (row == 2 ? tw4.z : tw4.w));
    if (tx < 0.0f || tx > tw || ty < -14.0f || ty > 48.0f) return 0.0f;
    float lod = max(log2(1.0f / max(texel * zoom, 1e-6f)), 0.0f);
    float2 tuv = float2(tx / 4096.0f, (float(row) * 64.0f + 50.0f - ty) / 256.0f);
    return ftex.sample(frTxtSmp, tuv, level(lod)).r;
}

// Trazo de pincel (en el web está definido pero ningún estilo lo usa todavía): q.x a lo largo (centrado), q.y a lo ancho;
// L = semilongitud, W = semiancho medio, dry = sequedad (0..1)
inline float frStroke(float2 q, float L, float W, float sd, float dry, float aa) {
    float u = q.x / L;
    float taper = fr_ss(1.0f, 0.80f, abs(u));
    float wv = W * (0.78f + 0.45f * frFbm(float2(q.x / (W * 3.0f), sd))) * mix(0.35f, 1.0f, taper);
    float ac = q.y / max(wv, 1e-3f);
    float wob = 0.30f * (frN(float2(q.x / (W * 0.55f), sd + 4.0f)) - 0.5f);
    float edge = 1.0f - fr_ss(0.80f - aa / max(wv, 1e-3f), 1.0f, abs(ac) + wob);
    float b = frN(float2(q.x / (W * 4.0f), q.y / (W * 0.05f) + sd * 3.0f)) * 0.6f
            + frN(float2(q.x / (W * 1.3f), q.y / (W * 0.017f) + sd * 7.0f)) * 0.4f;
    float dm = fr_ss(dry * 0.75f - 0.12f, dry * 0.75f + 0.18f, b + 0.55f * (1.0f - abs(ac)) + 0.5f * taper);
    return edge * dm * step(abs(u), 1.0f);
}

// Margen (en unidades T) de cada estilo: x, arriba, abajo. pt = foto en vertical (outSize.y > outSize.x)
inline float3 frMargins(int st, float T, bool pt) {
    float3 m = float3(1.0f);
    if (st == 2) m = float3(0.85f, 0.85f, 2.89f);
    else if (st == 3) m = float3(1.7f);
    else if (st == 4) m = float3(1.1f, 1.1f, 3.6f);
    else if (st == 5) m = float3(1.3f);
    else if (st == 6) m = float3(1.25f);
    else if (st == 7) m = float3(1.0f, 1.0f, 1.9f);
    else if (st == 9) m = pt ? float3(1.9f, 0.35f, 0.35f) : float3(0.35f, 1.9f, 1.9f);
    return m * T;
}

// Geometría del marco (lo que hace el web al principio de main()).
struct FrameGeo {
    bool on;       // hay marco
    int st;        // estilo 1..9 (frSt)
    float T;       // grosor base en px de salida (frT)
    float2 cen;    // centro de la foto respecto al centro del lienzo, y hacia arriba (frCen)
    float2 hp;     // semitamaño de la foto ya encogida (frHp)
    float sc;      // escala de la foto dentro del lienzo (1 con «Bordes iguales»)
    float2 cv;     // tamaño del lienzo (frCV(): canvasSize con «Bordes iguales», outSize si no)
};

// outSize = recorte de la foto en px de salida (uOut). canvasSize = lienzo calculado en la CPU (FrameCanvas.size en
// FrameText.swift); solo se usa con «Bordes iguales» (si llega a 0 se calcula aquí con el mismo redondeo).
// enabled = false en Recortar / Pincel (el web quita el marco ahí).
inline FrameGeo frGeometry(float2 outSize, float2 canvasSize, constant float *P, bool enabled) {
    FrameGeo g;
    g.on = enabled && P[P_frStyle] > 0.5f;
    g.st = 0; g.T = 0.0f; g.cen = float2(0.0f); g.hp = float2(0.0f); g.sc = 1.0f; g.cv = outSize;
    if (!g.on) return g;
    bool eq = P[P_frFit] > 0.5f;                                         // «Bordes iguales» (uCv.x > 0.5 en el web)
    g.st = int(P[P_frStyle] + 0.5f);
    g.T = min(outSize.x, outSize.y) * (0.012f + 0.2f * P[P_frThick]);
    float3 mg = frMargins(g.st, g.T, outSize.y > outSize.x);
    if (eq) {
        g.cv = canvasSize;
        if (canvasSize.x < 0.5f || canvasSize.y < 0.5f)
            g.cv = floor(float2(outSize.x + 2.0f * mg.x, outSize.y + mg.y + mg.z) + 0.5f);
    }
    float scx = (outSize.x - 2.0f * mg.x) / outSize.x;
    float scy = (outSize.y - mg.y - mg.z) / outSize.y;
    g.sc = eq ? 1.0f : max(min(scx, scy), 0.05f);
    g.cen = float2(0.0f, (mg.z - mg.y) * 0.5f);
    g.hp = 0.5f * outSize * g.sc;
    return g;
}

// Marco: devuelve la capa que va ENCIMA de la foto en ALFA RECTO (rgb sin premultiplicar, a = cobertura).
// Fuera del rectángulo de la foto a = 1. Se aplica como  res = mix(res, fr.rgb, fr.a).
// dO = posición en el lienzo (y hacia arriba, desde el centro); cen/hp/T/st/cv = FrameGeo; outSize = uOut;
// zoom = uZoom (1 al exportar y en la vista previa nativa: el antialias es de 0,8 px de salida);
// ftex = textura de texto (solo se lee en los estilos 7 y 9); txtW = uFrTw (anchos de las filas); txtC = uFrTc (color del texto).
inline float4 frameLayer(float2 dO, float2 cen, float2 hp, float T, int st, constant float *P,
                         float2 outSize, float2 cv, float zoom,
                         texture2d<float> ftex, float4 txtW, float3 txtC)
{
    float aa = 0.8f / zoom;
    float2 p = dO - cen;
    float seed = P[P_frSeed] * 13.17f;
    float lum = P[P_frLum];
    float chroma = (1.0f - abs(2.0f * lum - 1.0f)) * P[P_frSat];
    float3 col = clamp(float3(lum) + chroma * (fr_hue2rgb(P[P_frHue] / 360.0f) - 0.5f), float3(0.0f), float3(1.0f));
    float mh = min(hp.x, hp.y);
    float rr = P[P_frRound] * 0.35f * mh;
    float rough = P[P_frRough];
    float sd = frBox(p, hp, rr);
    float cov = 1.0f - fr_ss(-aa, aa, sd);                    // cobertura de la foto
    float3 fc = col;                                          // color del marco en este punto
    float innerA = 0.0f; float3 innerC = float3(0.0f);        // lo que se pone SOBRE la foto
    float sdS = frBox(p + float2(0.0f, T * 0.10f), hp, rr);   // sombra: la foto proyecta hacia abajo
    float shadow = P[P_frShadow] * 0.6f * exp(-max(sdS, 0.0f) / max(T * 0.28f, 1.0f));
    if (st == 1) {                                            // Liso
        fc *= 1.0f - shadow;
    } else if (st == 2) {                                     // Polaroid
        float tt = T * 0.85f;
        fc *= 1.0f - 0.22f * exp(-max(sd, 0.0f) / max(tt * 0.018f, 1.0f));
        fc *= 1.0f - shadow;
    } else if (st == 3) {                                     // Paspartú: cartulina con bisel inclinado alrededor de la foto
        float tt = T * 1.7f;
        float2 qq = abs(p) - hp;
        float2 nrm = qq.x > qq.y ? float2(sign(p.x), 0.0f) : float2(0.0f, sign(p.y));
        float shade = dot(nrm, float2(-0.7071f, 0.7071f));
        float bw = tt * 0.085f;
        float ring = (1.0f - fr_ss(bw - aa, bw + aa, sd)) * step(0.0f, sd);
        float3 lit = clamp(fc * (1.0f + 0.16f * shade) + 0.04f * shade, float3(0.0f), float3(1.0f));
        fc = mix(fc, lit, float3(ring));
        fc *= 1.0f - 0.28f * exp(-max(sd, 0.0f) / max(tt * 0.010f, 0.9f));
        fc *= 1.0f - shadow * 0.8f;
    } else if (st == 4) {                                     // Instax: esquinas de foto suaves y margen inferior ancho
        float r4 = 0.018f * mh + P[P_frRound] * 0.3f * mh;
        sd = frBox(p, hp, r4); cov = 1.0f - fr_ss(-aa, aa, sd);
        sdS = frBox(p + float2(0.0f, T * 0.10f), hp, r4);
        fc *= 1.0f - 0.20f * exp(-max(sd, 0.0f) / max(T * 0.02f, 1.0f));
        fc *= 1.0f - P[P_frShadow] * 0.6f * exp(-max(sdS, 0.0f) / max(T * 0.28f, 1.0f));
    } else if (st == 5) {                                     // Washi: foto sobre papel con dos cintas adhesivas en las esquinas
        sd = frBox(p, hp, rr * 0.5f); cov = 1.0f - fr_ss(-aa, aa, sd);
        float sdW = frBox(p + float2(T * 0.04f, T * 0.10f), hp, 0.0f);
        float sh2 = max(P[P_frShadow], 0.35f) * 0.6f * exp(-max(sdW, 0.0f) / max(T * 0.30f, 1.0f));
        fc = col * (1.0f - sh2);
        float tA = 0.0f; float3 tC = float3(0.0f);
        for (int i = 0; i < 2; i++) {
            float sx = i == 0 ? -1.0f : 1.0f;
            float a = i == 0 ? 0.7854f : -0.7854f;
            float2 v = p - hp * float2(sx, 1.0f) - float2(-sx * T * 0.10f, -T * 0.10f);
            float2 q = float2(cos(a) * v.x + sin(a) * v.y, -sin(a) * v.x + cos(a) * v.y);
            float tw = T * 1.9f, th = T * 0.68f;
            float zig = abs(fract(q.y / (th * 0.16f)) - 0.5f) * 2.0f;
            float ex = tw * 0.5f - zig * th * 0.10f;
            float inT = 1.0f - fr_ss(-aa, aa, max(abs(q.x) - ex, abs(q.y) - th * 0.5f));
            float hh = fract(frHv(seed, 1.0f) + float(i) * 0.37f);
            float3 tc = mix(fr_hue2rgb(hh), float3(1.0f), float3(0.50f));
            tc *= 0.94f + 0.06f * frN(float2(q.x / (T * 0.03f), q.y / (T * 0.6f)) + seed);
            tc += 0.05f * (1.0f - fr_ss(0.0f, th * 0.5f, abs(q.y)));
            frOver(tA, tC, inT * 0.80f, tc);
        }
        fc = mix(fc, tC, float3(tA)); innerA = tA; innerC = tC;
    } else if (st == 6) {                                     // Tinta: borde negro a mano, contorno orgánico y salpicaduras
        float v0 = frHv(seed, 1.0f), v1 = frHv(seed, 2.0f), v2 = frHv(seed, 3.0f), v3 = frHv(seed, 4.0f), v4 = frHv(seed, 5.0f);
        float bk = T * mix(0.45f, 0.95f, v0) * (0.7f + 0.6f * P[P_frThick] * 0.0f + 0.0f);
        float rP = (0.004f + 0.03f * v3) * mh + P[P_frRound] * 0.3f * mh;
        float nP = frFbm(p / (T * 0.7f) + seed) * 0.65f + frN(p / (T * 0.1f) + seed) * 0.35f;
        float sdP = frBox(p, hp, rP) + nP * T * 0.05f * (0.4f + rough * 1.5f);
        cov = 1.0f - fr_ss(-aa, aa, sdP);
        float wv = (frFbm(p / (T * mix(1.2f, 3.0f, v1)) + seed * 1.1f + 3.0f) - 0.5f) * bk * mix(0.5f, 1.3f, v2) * (0.5f + rough);
        float rO = bk * mix(0.8f, 2.4f, v4) + rP;
        float sdB = frBox(p, hp + bk, rO) - wv + (frN(p / (T * 0.06f) + seed + 9.0f) - 0.5f) * T * 0.05f * (0.3f + rough);
        float blk = 1.0f - fr_ss(-aa, aa, sdB);
        float cell = max(T * 0.07f, 1.5f);
        float2 cp = floor(dO / cell);
        float sp = fr_hash12(cp + seed * 0.37f);
        float nearB = exp(-max(sdB, 0.0f) / (T * 0.22f));
        float dotR = fr_ss(0.82f - 0.2f * rough, 0.97f, sp) * nearB * step(0.0f, sdB);
        float2 cf = fract(dO / cell) - 0.5f;
        float spl = dotR * (1.0f - fr_ss(0.25f, 0.5f, length(cf) / (0.5f + 0.4f * fr_hash12(cp + 7.0f))));
        blk = max(blk, spl);
        float3 paper = col;
        fc = mix(paper * (1.0f - shadow * 0.6f), float3(0.03f, 0.028f, 0.026f), float3(blk));
        innerA = 0.0f + 0.45f * exp(-max(-sdP, 0.0f) / max(T * 0.05f, 1.0f)); innerC = float3(0.02f);
    } else if (st == 7) {                                     // Escáner: negativo escaneado, borde negro irregular y datos de la foto
        float v0 = frHv(seed, 1.0f), v1 = frHv(seed, 2.0f), v2 = frHv(seed, 3.0f), v3 = frHv(seed, 4.0f), v4 = frHv(seed, 5.0f);
        int tm = v2 < 0.22f ? 0 : (v2 < 0.50f ? 1 : (v2 < 0.78f ? 2 : 3));   // 0 nada, 1 marca, 2 datos, 3 ambos
        float bk = T * mix(0.45f, 0.85f, v0);
        float bkB = bk + (tm == 0 ? T * 0.15f * v1 : T * mix(0.62f, 0.95f, v1));
        float rP = (0.006f + 0.02f * v3) * mh + P[P_frRound] * 0.3f * mh;
        float sdPh = frBox(p, hp, rP);
        float nP = frFbm(p / (T * 0.5f) + seed) * 0.7f + frN(p / (T * 0.08f) + seed) * 0.3f;
        float sdP = sdPh + nP * T * 0.07f * (0.3f + rough * 1.4f);
        cov = 1.0f - fr_ss(-aa, aa, sdP);
        float2 hpB = hp + float2(bk, (bk + bkB) * 0.5f);
        float2 cB = float2(0.0f, (bk - bkB) * 0.5f);
        float sdB = frBox(p - cB, hpB, bk * mix(0.5f, 1.8f, v3));
        sdB += (frFbm(p / (T * 0.9f) + seed * 1.3f + 5.0f) - 0.5f) * T * 0.22f * (0.3f + rough)
             + (frN(p / (T * 0.12f) + seed + 11.0f) - 0.5f) * T * 0.05f;
        float blk = 1.0f - fr_ss(-aa, aa, sdB);
        float nib = fr_ss(mix(0.95f, 0.72f, v4), 0.94f, frN(p / (T * 0.3f) + seed * 2.0f)) * fr_ss(-T * 0.25f, 0.0f, sdB);
        blk *= 1.0f - nib;
        fc = mix(col * (1.0f - shadow * 0.5f), float3(0.025f, 0.022f, 0.02f), float3(blk));
        bool mir = frHv(seed, 6.0f) > 0.5f;
        float run = mir ? (hp.x * 0.94f - p.x) : (p.x + hp.x * 0.94f);
        float txt = 0.0f;
        if (tm == 3) {
            float h = bkB * 0.16f;
            float t0 = frTxt(0, float2(run, p.y + (hp.y + bkB * 0.36f)), h, ftex, txtW, zoom);
            float t2 = frTxt(2, float2(run, p.y + (hp.y + bkB * 0.70f)), h, ftex, txtW, zoom);
            txt = max(t0, t2);
        } else if (tm == 1) {
            txt = frTxt(0, float2(run, p.y + (hp.y + bkB * 0.62f)), bkB * 0.24f, ftex, txtW, zoom);
        } else if (tm == 2) {
            txt = frTxt(2, float2(run, p.y + (hp.y + bkB * 0.62f)), bkB * 0.24f, ftex, txtW, zoom);
        }
        fc = mix(fc, txtC, float3(txt * blk * step(abs(p.x), hp.x * 0.97f) * 0.9f));
        innerA = 0.55f * exp(-max(-sdP, 0.0f) / max(T * 0.05f, 1.0f)); innerC = float3(0.02f);
    } else if (st == 8) {                                     // Película 35: rebordes negros, resplandor de perforaciones y escape de luz
        float r0 = frHv(seed, 1.0f), r1 = frHv(seed, 2.0f), r2 = frHv(seed, 3.0f), r3 = frHv(seed, 4.0f), r4 = frHv(seed, 5.0f), r5 = frHv(seed, 6.0f);
        int sideMode = r0 < 0.45f ? 0 : (r0 < 0.8f ? 1 : 2);
        int ci = int(floor(r1 * 4.0f));
        float3 gc = ci == 0 ? float3(1.0f, 0.30f, 0.05f) : (ci == 1 ? float3(1.0f, 0.12f, 0.06f) : (ci == 2 ? float3(1.0f, 0.62f, 0.10f) : float3(0.95f, 0.20f, 0.50f)));
        float3 lc = ci == 0 ? float3(0.95f, 0.20f, 0.50f) : (ci == 1 ? float3(1.0f, 0.62f, 0.10f) : (ci == 2 ? float3(0.2f, 0.35f, 1.0f) : float3(1.0f, 0.30f, 0.05f)));
        float bk = T * mix(0.3f, 0.75f, r2);
        float rP = (0.02f + 0.05f * r3) * mh + P[P_frRound] * 0.3f * mh;
        float sdP = frBox(p, hp, rP) + frFbm(p / (T * 0.5f) + seed) * T * 0.03f * (0.3f + rough);
        cov = 1.0f - fr_ss(-aa, aa, sdP);
        float sdB = frBox(p, hp + bk, rP + bk) + (frFbm(p / (T * 0.8f) + seed * 1.3f) - 0.5f) * T * 0.18f * (0.3f + rough);
        float blk = 1.0f - fr_ss(-aa, aa, sdB);
        fc = mix(col * (1.0f - shadow * 0.5f), float3(0.03f, 0.025f, 0.02f), float3(blk));
        float per = hp.y * mix(0.3f, 0.6f, r4);
        float gOutT = 0.0f, gInT = 0.0f;
        for (int i = 0; i < 2; i++) {
            bool on = sideMode == 1 || (sideMode == 0 && i == 0) || (sideMode == 2 && i == 1);
            if (!on) continue;
            float fi = float(i);
            float xo = i == 0 ? -(p.x + hp.x) : (p.x - hp.x);
            float ph = fract((p.y + hp.y) / per + 0.3f * frN(float2(seed, 1.0f + fi * 5.0f)) + fi * 0.37f);
            float pat = fr_ss(0.08f, 0.2f, ph) * (1.0f - fr_ss(0.55f, 0.7f, ph));
            float nn = 0.65f + 0.35f * frN(p / max(T * 0.15f, 1.0f) + seed + fi * 3.0f);
            float g = exp(-abs(xo + bk * 0.15f) / (bk * 0.9f + 1.0f)) * pat * nn;
            gOutT = max(gOutT, g * fr_ss(-aa, aa, xo));
            gInT = max(gInT, g * (1.0f - fr_ss(-aa, aa, xo)) * 0.8f);
        }
        fc = mix(fc, gc, float3(clamp(gOutT * 0.95f, 0.0f, 1.0f) * blk));
        float a1 = 0.4f * exp(-max(-sdP, 0.0f) / max(T * 0.04f, 1.0f));
        float A = 0.0f; float3 C = float3(0.0f);
        frOver(A, C, a1, float3(0.02f));
        frOver(A, C, gInT, gc);
        if (r5 > 0.45f) {
            float cx = r5 > 0.72f ? 1.0f : -1.0f;
            float cy = (r5 > 0.58f && r5 < 0.86f) ? 1.0f : -1.0f;
            float2 cc = float2(cx, cy) * hp;
            float dl = max(length(p - cc) / (mh * 0.5f), 1e-6f);
            float lk = 0.6f * exp(-pow(dl, 1.6f));
            frOver(A, C, lk, lc);
        }
        innerA = A; innerC = C;
    } else if (st == 9) {                                     // Tira 35 mm: fotograma entre dos bandas con perforaciones y texto
        bool pt = outSize.y > outSize.x;
        float2 pq = pt ? p.yx : p;
        float2 hq = pt ? hp.yx : hp;
        float2 Cq = (pt ? cv.yx : cv) * 0.5f;
        float s0 = frHv(seed, 1.0f), s1 = frHv(seed, 2.0f), s2 = frHv(seed, 3.0f), s3 = frHv(seed, 4.0f), s4 = frHv(seed, 5.0f);
        float rP = (0.004f + 0.03f * s0) * mh + P[P_frRound] * 0.3f * mh;
        sd = frBox(p, hp, rP); cov = 1.0f - fr_ss(-aa, aa, sd);
        float band = min(Cq.y - hq.y, T * 1.9f);
        fc = col;
        float pitch = band * mix(1.0f, 1.28f, s1);
        float k = floor(pq.x / pitch + 0.5f);
        float lx = pq.x - k * pitch;
        float ly = abs(pq.y) - (hq.y + band * 0.42f);
        float2 holeHp = float2(pitch * mix(0.24f, 0.34f, s2), band * mix(0.17f, 0.22f, s2));
        float hole = frBox(float2(lx, ly), holeHp, band * mix(0.03f, 0.12f, s3));
        float inBandZ = step(hq.y, abs(pq.y));
        fc = mix(fc, float3(0.96f, 0.94f, 0.9f) * 0.92f, float3((1.0f - fr_ss(-aa, aa, hole)) * inBandZ));
        bool mir = s4 > 0.5f;
        bool sw = frHv(seed, 6.0f) > 0.5f;
        float h = band * 0.15f, yl = hq.y + band * 0.80f;
        float run = mir ? (hq.x * 0.9f - pq.x) : (pq.x + hq.x * 0.9f);
        float top = frTxt(sw ? 1 : 0, float2(run, abs(pq.y) - yl), h, ftex, txtW, zoom);
        float bot = frTxt(sw ? 0 : 1, float2(run, abs(pq.y) - yl), h, ftex, txtW, zoom);
        float txt = pq.y > 0.0f ? top : bot;
        fc = mix(fc, txtC, float3(txt * inBandZ * step(abs(pq.x), hq.x * 0.96f) * 0.92f));
        innerA = 0.35f * exp(-max(-sd, 0.0f) / max(T * 0.03f, 1.0f)); innerC = float3(0.03f, 0.02f, 0.01f);
    } else {
        fc *= 1.0f - shadow;
    }
    float aOut = 1.0f - cov, aIn = cov * innerA, a = aOut + aIn;
    float3 rgb = a > 1e-4f ? (fc * aOut + innerC * aIn) / a : fc;
    return float4(rgb, a);
}

// Atajo con la geometría ya calculada
inline float4 frameLayerG(float2 dO, FrameGeo g, constant float *P, float2 outSize, float zoom,
                          texture2d<float> ftex, float4 txtW, float3 txtC) {
    return frameLayer(dO, g.cen, g.hp, g.T, g.st, P, outSize, g.cv, zoom, ftex, txtW, txtC);
}

// Solo en pantalla (uFrEdge del web): línea gris fina en el borde del lienzo cuando el marco es oscuro,
// para que un marco negro no se pierda contra el fondo oscuro de la app. No usar al exportar.
inline float4 frEdgeLine(float4 fr, float2 dO, float2 cv, float zoom) {
    float de = min(0.5f * cv.x - abs(dO.x), 0.5f * cv.y - abs(dO.y));
    float ln = 1.0f - fr_ss(0.7f / zoom, 1.5f / zoom, de);
    float dk = 1.0f - fr_ss(0.18f, 0.38f, dot(fr.rgb, float3(0.3f, 0.6f, 0.1f)));
    float3 c = mix(fr.rgb, float3(0.40f), float3(ln * dk * 0.9f));
    return float4(c, fr.a);
}
