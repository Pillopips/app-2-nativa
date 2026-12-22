// Dream: horneado de los desenfoques a baja resolución. Port de DZ_FS del editor web (misma matemática y constantes).
// Capas: 0, 1, 2 desenfoque a 1/3, 2/3 y todo el radio · 3 resplandor · 4 halación · 5 sangrado de color.
// Cada punto lee la foto en el nivel de mipmap que corresponde a su separación (espiral con giro aleatorio por píxel): el coste no
// depende del radio. Las luces pesan más al promediar («luz expansiva»).
//
// Coordenadas: el editor web trabaja con la y hacia ARRIBA (gl_FragCoord, textura subida con FLIP_Y). Aquí cada hilo reproduce
// el píxel web equivalente: el hash usa el gl_FragCoord web (y = alto - fila - 0,5) y todos los desplazamientos (espiral, línea de
// movimiento, fantasmas, anillo del mapa de luces) se calculan como en la web y se voltean en y solo al leer la textura
// (dzb_tap). Así el resultado es el mismo texel a texel, incluida la dirección de «Movimiento» y «Fantasma» (uDir = cos, sin).
//
// Escala: aquí `src` es la textura de desenfoque (lado largo ≤ 1024) en vez de la foto completa. Todos los radios llegan ya en
// píxeles de `src` (DreamBaker convierte), y los niveles de mipmap salen de esos radios, así que caen sobre el mismo pie en la
// foto (nivel web − log2(foto/src)); solo cambia que no se puede bajar del nivel 0 de `src`. Los niveles del mapa de luces se miden
// desde la resolución de salida (b), igual que en la web.
#include <metal_stdlib>
using namespace metal;

// Mismo orden en DreamBaker.swift (12 Float)
struct DzBakeP {
    float texW; float texH;      // tamaño de src
    float dstW; float dstH;      // tamaño de la capa de salida
    float rad;                   // radio en píxeles de src
    float kind;                  // 0 gaussiano, 1 disco (lente), 2 línea (movimiento), 3 fantasma, 4 sueño (dos gaussianas), 5 mapa de luces
    float dirX; float dirY;      // dirección (movimiento, fantasma), como en la web: (cos, sin) con la y hacia arriba
    float bloom;                 // peso extra de las luces
    float peak;                  // 1 = solo se guardan las luces puntuales (halación)
    float thr;                   // umbral de esas luces
    float slice;                 // capa de salida
};

constant float3 DZB_LUMA = float3(0.2126f, 0.7152f, 0.0722f);
constant float DZB_GA = 2.39996323f;
constexpr sampler dzbS(coord::normalized, address::clamp_to_edge, filter::linear, mip_filter::linear);

inline float dzb_hash(float2 pIn) {
    float2 p = fract(pIn * float2(443.897f, 441.423f));
    p += dot(p, p.yx + 19.19f);
    return fract((p.x + p.y) * p.x);
}

// o = desplazamiento en píxeles de src con la y hacia arriba (como en la web); uv con la y hacia abajo.
// Se recorta a 0..1 como la textura RGBA8 del editor web (la textura de desenfoque nativa está en sRGB extendido).
inline float3 dzb_tap(texture2d<float> t, float2 uv, float2 o, float lod, float2 ts) {
    float2 q = uv + float2(o.x, -o.y) / ts;
    return clamp(t.sample(dzbS, q, level(lod)).rgb, float3(0.0f), float3(1.0f));
}

inline float dzb_wt(float3 s, constant DzBakeP &p) {
    if (p.peak > 0.5f) return 1.0f;
    float l = dot(s, DZB_LUMA);
    return 1.0f + p.bloom * 9.0f * l * l * l;
}

// «Luz expansiva»: una luz pequeña y muy brillante respecto a lo que la rodea conserva su brillo al desenfocarse y se hincha.
inline float3 dzb_prep(float3 s, float2 uv, float2 o, float lod, texture2d<float> pkT, constant DzBakeP &p) {
    if (p.bloom <= 0.0f) return s;
    float2 ts = float2(p.texW, p.texH);
    float l = dot(s, DZB_LUMA);
    float pl = max(0.0f, lod - log2(max(ts.x, ts.y) / max(p.dstW, p.dstH)));   // mismo desenfoque que la muestra
    float pk = pkT.sample(dzbS, uv + float2(o.x, -o.y) / ts, level(pl)).r;       // cuánto destaca este punto sobre su entorno
    if (p.peak > 0.5f) {
        float th = mix(0.25f, 0.85f, p.thr);
        float k = smoothstep(0.03f, 0.22f, pk) * smoothstep(th - 0.2f, th + 0.15f, l);
        return s * k * (1.0f + p.bloom * 32.0f);
    }
    // solo luces de verdad: los brillos de la piel, los ojos o los dientes destacan menos que una bombilla
    float k = smoothstep(0.20f, 0.52f, pk) * smoothstep(0.45f, 0.85f, l);
    return s * (1.0f + p.bloom * 24.0f * k);
}

// Mapa de luces aisladas (uKind == 5 del original): brillo del punto menos el MÁXIMO de su entorno en un anillo.
// Se calcula una vez por foto en una textura 2D rgba8 con mipmaps (R = cuánto destaca, G = brillo).
kernel void dreamPeak(texture2d<float> src [[texture(0)]],
                      texture2d<float, access::write> pk [[texture(1)]],
                      constant DzBakeP &p [[buffer(0)]],
                      uint2 gid [[thread_position_in_grid]])
{
    float2 dst = float2(p.dstW, p.dstH);
    if (float(gid.x) >= dst.x || float(gid.y) >= dst.y) return;
    float2 ts = float2(p.texW, p.texH);
    float2 uv = (float2(gid) + 0.5f) / dst;
    float tl = max(ts.x, ts.y);
    float b = max(0.0f, log2(tl / max(dst.x, dst.y)));
    float l0 = dot(dzb_tap(src, uv, float2(0.0f), b + 0.5f, ts), DZB_LUMA);
    float pkv = 0.0f;
    for (int ri = 0; ri < 2; ri++) {
        float rho = (ri == 0 ? 0.014f : 0.034f) * tl;
        float lodr = b + (ri == 0 ? 1.0f : 2.2f);
        float mx = 0.0f;
        for (int k = 0; k < 8; k++) {
            float a = float(k) * 0.7853982f + 0.3f;
            float2 o = rho * float2(cos(a), sin(a));
            mx = max(mx, dot(dzb_tap(src, uv, o, lodr, ts), DZB_LUMA));
        }
        pkv = max(pkv, l0 - mx);
    }
    pk.write(float4(clamp(pkv, 0.0f, 1.0f), clamp(l0, 0.0f, 1.0f), 0.0f, 1.0f), gid);
}

// Una capa de Dream (kind 0..4) en la rebanada `slice` de la textura 2D array.
kernel void dreamBake(texture2d<float> src [[texture(0)]],
                      texture2d<float> pkT [[texture(1)]],
                      texture2d_array<float, access::write> outT [[texture(2)]],
                      constant DzBakeP &p [[buffer(0)]],
                      uint2 gid [[thread_position_in_grid]])
{
    float2 dst = float2(p.dstW, p.dstH);
    if (float(gid.x) >= dst.x || float(gid.y) >= dst.y) return;
    float2 ts = float2(p.texW, p.texH);
    float2 fc = float2(float(gid.x) + 0.5f, dst.y - float(gid.y) - 0.5f);   // gl_FragCoord del píxel web equivalente
    float2 uv = (float2(gid) + 0.5f) / dst;                                  // el mismo punto con la y hacia abajo
    float rot = dzb_hash(fc) * 6.2831853f;
    float R = max(p.rad, 0.0f);
    int kind = int(p.kind + 0.5f);
    float2 dir = float2(p.dirX, p.dirY);
    float3 acc = float3(0.0f);
    float ws = 0.0f;
    if (kind == 2) {                                         // Movimiento: línea
        const int N = 44;
        float lod = max(0.0f, log2(max(2.0f * R / float(N), 1e-8f)) + 0.3f);
        for (int i = 0; i < N; i++) {
            float t = ((float(i) + 0.5f + (dzb_hash(fc + float(i)) - 0.5f) * 0.9f) / float(N)) * 2.0f - 1.0f;
            float2 o = dir * (t * R);
            float3 s = dzb_tap(src, uv, o, lod, ts);
            float w = dzb_wt(s, p);
            acc += dzb_prep(s, uv, o, lod, pkT, p) * w;
            ws += w;
        }
    } else if (kind == 3) {                                  // Fantasma: tres copias desplazadas
        float rho = max(1.0f, 0.14f * R);
        float lod = max(0.0f, log2(rho * 0.55f));
        for (int k = 0; k < 3; k++) {
            float2 cen = k == 0 ? float2(0.0f) : (k == 1 ? dir * R : -dir * R * 0.55f);
            float kw = k == 0 ? 0.46f : (k == 1 ? 0.34f : 0.20f);
            for (int j = 0; j < 12; j++) {
                float u = (float(j) + 0.5f) / 12.0f;
                float a = float(j) * DZB_GA + rot + float(k);
                float2 o = cen + rho * sqrt(u) * float2(cos(a), sin(a));
                float3 s = dzb_tap(src, uv, o, lod, ts);
                float w = dzb_wt(s, p) * kw;
                acc += dzb_prep(s, uv, o, lod, pkT, p) * w;
                ws += w;
            }
        }
    } else {                                                 // 0 gaussiano, 1 disco, 4 sueño (dos gaussianas)
        const int N = 88;
        for (int i = 0; i < N; i++) {
            float u = (float(i) + 0.5f) / float(N);
            float a = float(i) * DZB_GA + rot;
            float r;
            float w2 = 1.0f;
            if (kind == 1) {
                r = R * sqrt(u);
                w2 = 0.75f + 0.5f * smoothstep(0.6f, 1.0f, r / max(R, 1e-3f));
            } else if (kind == 4) {
                float sg = (i & 1) == 0 ? 0.32f * R : 0.80f * R;
                r = sg * sqrt(-2.0f * log(1.0f - u * 0.985f));
            } else {
                r = 0.45f * R * sqrt(-2.0f * log(1.0f - u * 0.985f));
            }
            // el pie de cada muestra debe cubrir la separación entre muestras (≈0,15·R)
            float lod = max(0.0f, log2(max(max(0.34f * r, 0.17f * R), 1e-8f)));
            float2 o = r * float2(cos(a), sin(a));
            float3 s = dzb_tap(src, uv, o, lod, ts);
            float w = dzb_wt(s, p) * w2;
            acc += dzb_prep(s, uv, o, lod, pkT, p) * w;
            ws += w;
        }
    }
    outT.write(float4(acc / max(ws, 1e-4f), 1.0f), gid, uint(p.slice + 0.5f));
}
