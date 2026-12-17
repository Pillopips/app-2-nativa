// Dream (mezcla de los desenfoques horneados), fugas de luz y tono de piel: port del sombreador del editor web (fs.glsl),
// misma matemática y mismas constantes. Se incluye desde Develop.metal JUSTO ANTES de `kernel void develop`: usa LUMA, sLin,
// hue2rgb, toLin22 y blurAt de ese archivo y los índices P_xxx de ParamIndex.h.
//
// Coordenadas: en el editor web `fuv` (encuadre) y `uv` (foto) van con la y hacia ARRIBA; aquí van con la y hacia ABAJO.
//   - Todo lo que depende de la dirección en el encuadre (fugas de luz, banda inclinada de Dream) se evalúa en el punto web
//     equivalente, fuvWeb = (fuv.x, 1 - fuv.y): el resultado visual (y el ruido) es idéntico píxel a píxel.
//   - Lo radial (aberración de Dream, bordes de Dream) no cambia al voltear.
//   - `uv` solo se usa para leer texturas de la propia foto (dz, blurT), que aquí también van con la y hacia abajo: no hace falta tocarlo.
#pragma once

// ---------- ruido (hash12 / wn / bandNoise del editor web) ----------
inline float dl_hash12(float2 p) {
    float3 p3 = fract(float3(p.x, p.y, p.x) * 0.1031f);
    p3 += dot(p3, p3.yzx + 33.33f);
    return fract((p3.x + p3.y) * p3.z);
}
// Ruido blanco de varianza 1 por celda
inline float dl_wn(float2 c, float seed) { return (dl_hash12(c + seed) - 0.5f) * 3.4641016f; }
// Ruido gaussiano de banda limitada y estacionario (núcleo gaussiano separable 4x4, normalizado en cada punto).
// El núcleo lleva una ventana que llega a 0 a distancia 2: así el punto que entra y el que sale al cambiar de celda pesan 0
// y no aparecen líneas rectas (costuras) en los bordes de las celdas, que es lo que se veía en las fugas de luz.
inline float dl_win(float d) { float t = max(0.0f, 1.0f - d * d * 0.25f); return t * t; }
inline float dl_bandNoise(float2 p, float sigma, float seed) {
    float2 i = floor(p);
    float2 f = p - i;
    float inv = 1.0f / (2.0f * sigma * sigma);
    float wx[4];
    float wy[4];
    float nx = 0.0f, ny = 0.0f;
    for (int k = 0; k < 4; k++) {
        float dx = f.x - float(k - 1);
        float dy = f.y - float(k - 1);
        wx[k] = exp(-dx * dx * inv) * dl_win(dx);
        wy[k] = exp(-dy * dy * inv) * dl_win(dy);
        nx += wx[k] * wx[k];
        ny += wy[k] * wy[k];
    }
    float acc = 0.0f;
    for (int y = 0; y < 4; y++) {
        for (int x = 0; x < 4; x++) {
            acc += wx[x] * wy[y] * dl_wn(i + float2(float(x - 1), float(y - 1)), seed);
        }
    }
    return acc / sqrt(nx * ny);
}

// ======================================================================================================
// FUGAS DE LUZ: seis tipos. Devuelven luz LINEAL que se suma antes de la curva tonal.
// ======================================================================================================
inline float3 leakColor(float L, float hueDeg) {
    float3 col = hue2rgb(fract(hueDeg / 360.0f));
    col = mix(col * float3(1.0f, 0.55f, 0.45f), col, smoothstep(0.05f, 0.6f, L));
    return mix(col, float3(1.0f, 0.86f, 0.6f), 0.55f * smoothstep(0.35f, 1.3f, L));
}
inline float dl_sh1(float s, float k) { return dl_hash12(float2(s * 12.9898f + k * 78.233f, s * 3.1731f + k * 5.7131f)); }

// fuvDown = posición en el encuadre de salida (0..1, y hacia abajo); outSize = tamaño de la salida (solo importa la proporción).
// NOTA: los pow(x, 2.0) del original con base que puede ser negativa se escriben como x * x (pow con base negativa no está
// definido en Metal con fast-math; el editor web muestra el cuadrado).
inline float3 leakLightV(float2 fuvDown, float2 outSize, float leak, float leakHue, float leakAngle, float leakSeed, float leakType) {
    float2 fuv = float2(fuvDown.x, 1.0f - fuvDown.y);       // mismo punto en las coordenadas del editor web (y hacia arriba)
    float mx = max(outSize.x, outSize.y);
    // Semilla: 0 = la composición de siempre; cualquier otro valor desplaza el ruido (y compone la fuga «Aleatoria» desde cero)
    float2 sv = leakSeed > 0.5f ? float2(dl_sh1(leakSeed, 91.0f), dl_sh1(leakSeed, 92.0f)) * 60.0f : float2(0.0f);
    float2 hx = 0.5f * outSize / mx;                         // semiextensión del encuadre (el lado largo mide 1)
    float2 Q = (fuv - 0.5f) * outSize / mx;
    int ty = int(leakType + 0.5f);
    float a0 = leakAngle * 0.017453292519943295f;      // radians()
    float2 dir = float2(cos(a0), -sin(a0));
    float2 per = float2(-dir.y, dir.x);
    float3 acc = float3(0.0f);
    if (ty == 0) {                                           // Borde: dos focos con estrías radiales
        for (int i = 0; i < 2; i++) {
            float fi = float(i);
            float ang = a0 + fi * 2.4f;
            float2 dr = float2(cos(ang), -sin(ang));
            float2 sc = float2(0.5f) + dr * 0.60f;
            float2 q = (fuv - sc) * outSize / mx;
            float dist = length(q);
            float along = dot(q, float2(-dr.y, dr.x));
            float radial = dot(q, dr);
            float n1 = dl_bandNoise(q * 3.0f + 11.0f + fi * 17.0f + sv, 0.9f, 5.0f + fi);
            float streak = dl_bandNoise(float2(along * 5.0f, radial * 0.8f) + fi * 13.0f + sv, 0.8f, 9.0f + fi);
            float prof = exp(-dist * 2.7f);
            float L = prof * (0.55f + 0.9f * smoothstep(-0.9f, 1.2f, n1)) * (0.7f + 0.6f * smoothstep(-1.0f, 1.0f, streak))
                      * leak * 1.4f / (1.0f + 0.9f * fi);
            acc += toLin22(leakColor(L, leakHue + fi * 28.0f)) * L * 0.8f;
        }
    } else if (ty == 1) {                                    // Esquina: foco redondo y suave sobre el borde
        float tt = min(hx.x / max(fabs(dir.x), 1e-3f), hx.y / max(fabs(dir.y), 1e-3f));
        float2 sc = dir * tt * 1.02f;
        float dist = length(Q - sc);
        float n1 = dl_bandNoise(Q * 2.4f + 7.0f + sv, 0.9f, 21.0f);
        float L = exp(-pow(dist / 0.46f, 1.6f)) * (0.72f + 0.55f * smoothstep(-1.0f, 1.2f, n1)) * leak * 1.7f;
        acc += toLin22(leakColor(L, leakHue)) * L * 0.8f;
    } else if (ty == 2) {                                    // Franja: banda de luz que cruza el encuadre
        float sp = dot(Q, dir);
        float tp = dot(Q, per);
        float z1 = (sp - 0.27f) / 0.085f;
        float z2 = (sp - 0.27f) / 0.34f;
        float band = exp(-z1 * z1) + 0.35f * exp(-z2 * z2);
        float v = 0.6f + 0.8f * smoothstep(-1.0f, 1.0f, dl_bandNoise(float2(tp * 3.2f, 0.5f) + 31.0f + sv, 0.8f, 31.0f));
        float L = band * v * (0.75f + 0.25f * smoothstep(-0.7f, 0.7f, tp)) * leak * 1.4f;
        acc += toLin22(leakColor(L, leakHue + 14.0f * sp)) * L * 0.8f;
    } else if (ty == 3) {                                    // Haz: rayo que entra por el borde y se abre en abanico
        float tt = min(hx.x / max(fabs(dir.x), 1e-3f), hx.y / max(fabs(dir.y), 1e-3f));
        float2 sc = dir * tt * 1.05f;
        float2 ax = -dir;
        float2 r = Q - sc;
        float along = dot(r, ax);
        float lat = dot(r, float2(-ax.y, ax.x));
        float w = 0.035f + 0.16f * max(along, 0.0f);
        float n1 = dl_bandNoise(float2(lat * 7.0f, along * 2.0f) + 41.0f + sv, 0.8f, 33.0f);
        float zl = lat / w;
        float L = exp(-zl * zl) * exp(-max(along, 0.0f) * 1.15f) * smoothstep(-0.05f, 0.08f, along)
                  * (0.65f + 0.7f * smoothstep(-1.0f, 1.0f, n1)) * leak * 2.0f;
        acc += toLin22(leakColor(L, leakHue + 20.0f * along)) * L * 0.8f;
    } else if (ty == 4) {                                    // Velo: luz difusa que invade un lado
        float sp = dot(Q, dir) / max(dot(abs(dir), hx), 1e-3f);   // -1 (lado contrario) .. 1 (lado de la luz)
        float n1 = dl_bandNoise(Q * 1.7f + 3.0f + sv, 1.0f, 41.0f);
        float sm = smoothstep(-0.15f, 1.0f, sp);
        float L = sm * sm * (0.72f + 0.5f * smoothstep(-1.0f, 1.0f, n1)) * leak * 1.15f;
        acc += toLin22(leakColor(L, leakHue + 22.0f * sp)) * L * 0.8f;
    } else if (ty == 6) {                                    // Aleatoria: 1–3 focos con forma, posición, color y textura de la semilla
        float s = leakSeed + 1.0f;
        int ns = 1 + int(floor(dl_sh1(s, 1.0f) * 2.999f));
        for (int i = 0; i < 3; i++) {
            if (i >= ns) break;
            float fi = float(i);
            float k = 10.0f * fi;
            float ang = a0 + (dl_sh1(s, 2.0f + k) - 0.5f) * 5.4f + fi * (1.5f + 1.8f * dl_sh1(s, 3.0f + k));
            float2 dr = float2(cos(ang), -sin(ang));
            float tt = min(hx.x / max(fabs(dr.x), 1e-3f), hx.y / max(fabs(dr.y), 1e-3f));
            float2 sc = dr * tt * mix(0.80f, 1.14f, dl_sh1(s, 4.0f + k));
            float phi = dl_sh1(s, 5.0f + k) * 6.2832f;
            float st = dl_sh1(s, 6.0f + k);
            float2 e1 = float2(cos(phi), sin(phi));
            float2 e2 = float2(-e1.y, e1.x);
            float ra = mix(0.12f, 0.52f, dl_sh1(s, 7.0f + k));
            float rb = ra * mix(0.22f, 1.0f, dl_sh1(s, 8.0f + k));
            if (st > 0.34f && st < 0.67f) {                  // franja larga y fina
                ra = mix(0.55f, 1.1f, dl_sh1(s, 9.0f + k));
                rb = mix(0.035f, 0.11f, dl_sh1(s, 10.0f + k));
            }
            float2 q = Q - sc;
            float uu = dot(q, e1) / ra;
            float vv = dot(q, e2) / rb;
            float d2 = uu * uu + vv * vv;
            float lobe = exp(-pow(d2, 0.8f) * 1.3f);
            if (st >= 0.67f) {                               // lóbulo con anillo de halo
                float R = mix(0.22f, 0.42f, dl_sh1(s, 11.0f + k));
                float zr = (sqrt(d2) * ra - R) / 0.05f;
                lobe = 0.8f * lobe + 0.5f * exp(-zr * zr) * exp(-d2 * 0.25f);
            }
            float n1 = dl_bandNoise(float2(uu * 2.2f, vv * 3.4f) + 60.0f + fi * 9.0f + sv, 0.85f, 61.0f + fi * 7.0f);
            float amp = mix(0.65f, 1.25f, dl_sh1(s, 12.0f + k)) / (1.0f + 0.55f * fi);
            float L = lobe * (0.62f + 0.8f * smoothstep(-1.0f, 1.2f, n1)) * amp * leak * 1.7f;
            float hue = leakHue + (dl_sh1(s, 13.0f + k) - 0.5f) * 80.0f;
            acc += toLin22(leakColor(L, hue)) * L * 0.8f;
        }
    } else {                                                 // Contorno (5): halo rojizo en todos los bordes, más fuerte hacia un lado
        float e = min(hx.x - fabs(Q.x), hx.y - fabs(Q.y));
        float an = atan2(Q.y, Q.x);
        // el ruido va por la dirección (cos, sin), no por el ángulo: el ángulo salta de +π a −π y dejaba una raya en el lado izquierdo
        float2 ud = Q / max(length(Q), 1e-3f);
        float n1 = dl_bandNoise(ud * 2.4f + float2(e * 4.0f, -e * 2.6f) + 17.0f + sv, 0.8f, 51.0f);
        float side = 0.55f + 0.45f * clamp(dot(normalize(Q + 1e-4f), dir), -1.0f, 1.0f);
        float L = exp(-max(e, 0.0f) / 0.07f) * (0.45f + 0.9f * smoothstep(-1.0f, 1.3f, n1)) * side * leak * 1.15f;
        acc += toLin22(leakColor(L, leakHue + 30.0f * sin(an))) * L * 0.8f;
    }
    return acc;
}
// La fuga del panel Efectos (parámetros de la foto)
inline float3 leakLightP(float2 fuvDown, float2 outSize, constant float *P) {
    return leakLightV(fuvDown, outSize, P[P_leak], P[P_leakHue], P[P_leakAngle], P[P_leakSeed], P[P_leakType]);
}

// ======================================================================================================
// TONO DE PIEL
// ======================================================================================================
// Probabilidad de que un color sea piel (solo por color): elipse en el plano (Cb, Cr), ventana de saturación y ventana de matiz.
inline float skinChroma(float3 rgbIn, float skinRange) {
    float3 rgb = clamp(rgbIn, float3(0.0f), float3(1.0f));
    float y = dot(rgb, float3(0.299f, 0.587f, 0.114f));
    float2 cc = float2((rgb.b - y) * 0.564f, (rgb.r - y) * 0.713f);
    float2 q = (cc - float2(-0.095f, 0.095f)) / (float2(0.060f, 0.056f) * (0.6f + skinRange));
    float e = 1.0f - smoothstep(0.75f, 1.25f, length(q));
    float mx = max(rgb.r, max(rgb.g, rgb.b));
    float mn = min(rgb.r, min(rgb.g, rgb.b));
    float sat = (mx - mn) / max(mx, 1e-3f);
    float sw = smoothstep(0.14f, 0.26f, sat) * (1.0f - smoothstep(0.52f, 0.70f, sat));
    float hr = (rgb.g - rgb.b) / max(rgb.r - rgb.b, 1e-3f);      // 0 = rojo, 1 = amarillo puro
    float hw = smoothstep(0.10f, 0.20f, hr) * (1.0f - smoothstep(0.52f, 0.66f, hr));
    float ord = smoothstep(-0.01f, 0.03f, rgb.r - rgb.g) * smoothstep(-0.01f, 0.04f, rgb.g - rgb.b);
    return e * sw * hw * ord;
}
inline float skinMask(float3 rgb, float skinRange) {
    float y = dot(clamp(rgb, float3(0.0f), float3(1.0f)), float3(0.299f, 0.587f, 0.114f));
    return skinChroma(rgb, skinRange) * smoothstep(0.07f, 0.20f, y) * (1.0f - smoothstep(0.93f, 1.0f, y));
}
// Gira el matiz (plano I-Q, conserva la luminosidad) solo donde parece piel. Sin pincel de piel ni vista de la máscara.
// skinGain = SkinStats.gain(...) (0..1: cuánta piel hay en la foto); size = tamaño de `src`; blurScale = X.blurScale.
// skinReg = 1: la piel está marcada a mano con el pincel (regMask = cuánto en este píxel): manda la zona pintada
inline float3 applySkin(float3 c, float2 uv, constant float *P, float skinGain, texture2d<float> blurT, float2 size, float blurScale,
                        float skinReg, float regMask) {
    if (!(fabs(P[P_skin]) > 0.001f && (skinGain > 0.0f || skinReg > 0.5f))) return c;
    float rng = P[P_skinRange];
    float sk = skinMask(c, rng);
    if (skinReg > 0.5f) sk *= smoothstep(0.08f, 0.55f, regMask);
    else sk *= skinGain;
    // la piel es una zona continua: se exige que también lo parezca el entorno (promedio de la zona en la foto original)
    if (sk > 0.0f && skinReg < 0.5f) {
        float lod = clamp(log2(max(size.x, size.y) * 0.008f), 2.0f, 8.0f);
        sk *= smoothstep(0.03f, 0.40f, skinChroma(blurAt(blurT, uv, lod, size, blurScale), rng));
    }
    if (sk > 0.0f) {
        float yy = dot(c, float3(0.299f, 0.587f, 0.114f));
        float I = dot(c, float3(0.596f, -0.274f, -0.322f));
        float Q = dot(c, float3(0.211f, -0.523f, 0.312f));
        float ang = -P[P_skin] * 0.32f * sk;
        float ca = cos(ang), sa = sin(ang);
        float I2 = I * ca - Q * sa;
        float Q2 = I * sa + Q * ca;
        c = max(float3(yy + 0.956f * I2 + 0.621f * Q2, yy - 0.272f * I2 - 0.647f * Q2, yy - 1.106f * I2 + 1.703f * Q2), float3(0.0f));
    }
    return c;
}

// ======================================================================================================
// DREAM
// ======================================================================================================
// Las luces hinchadas de Dream valen mucho más que 1. Antes de mezclarlas se comprimen CONSERVANDO el color.
inline float3 dzc(float3 v, constant float *P) {
    float m = max(v.r, max(v.g, v.b));
    if (m <= 1.0f) return v;
    return mix(v / m, float3(1.0f), (1.0f - exp(-(m - 1.0f) * 0.35f)) * 0.6f * (1.0f - 0.8f * P[P_dzSpec]));
}
// Espectro de luces: en una luz muy hinchada el tono cálido gira hacia amarillo, verde y cian al subir el brillo.
inline float3 dzSp(float3 v, constant float *P) {
    float spec = P[P_dzSpec];
    if (spec <= 0.0f) return v;
    float m = max(v.r, max(v.g, v.b));
    float w = smoothstep(0.55f, 2.4f, m) * smoothstep(0.02f, 0.28f, (v.r - v.b) / max(m, 1e-4f));
    if (w <= 0.0f) return v;
    float a = 2.62f * spec * w;
    float cs = cos(a), sn = sin(a);
    const float3 k = float3(0.57735027f);
    float3 r = v * cs + cross(k, v) * sn + k * dot(k, v) * (1.0f - cs);
    return max(r, float3(0.0f));
}
// Lectura suavizada de una capa horneada: 4 puntos bilineales (≈ caja de 2,5 texels)
inline float3 dzL(texture2d_array<float> dz, float2 p, uint i, constant float *P) {
    float2 px = 0.75f / float2(float(dz.get_width()), float(dz.get_height()));
    float3 s = dz.sample(sLin, p + px * float2(1.0f, 1.0f), i, level(0.0f)).rgb
             + dz.sample(sLin, p + px * float2(-1.0f, 1.0f), i, level(0.0f)).rgb
             + dz.sample(sLin, p + px * float2(1.0f, -1.0f), i, level(0.0f)).rgb
             + dz.sample(sLin, p + px * float2(-1.0f, -1.0f), i, level(0.0f)).rgb;
    return dzc(dzSp(s * 0.25f, P), P);
}

// Aberración de Dream: franjas rojas y azules que crecen hacia los bordes. Exacta como en el editor web: el desplazamiento se mide
// en el encuadre de salida y se lleva a la foto con la matriz de giro/volteo (mv = float4(X.m0, X.m1, X.m2, X.m3)).
// Es radial, así que el volteo de la y no cambia nada. Sustituye R y B de `base` (no se mezcla con opacidad, como en el original).
inline float3 applyDreamAberr(float3 base, texture2d<float> src, float2 uv, float2 fuv, float2 outSize, float2 size,
                              float4 mv, constant float *P) {
    if (P[P_dzAberr] <= 0.0f) return base;
    float2 dv = fuv - 0.5f;
    float dl = length(dv);
    float2 sh = dv * (0.35f + 1.5f * dl) * P[P_dzAberr] * 0.03f;
    float2 dp = sh * outSize;                                                  // píxeles de salida
    float2 du = float2(mv.x * dp.x + mv.y * dp.y, mv.z * dp.x + mv.w * dp.y) / size;   // -> uv de la foto
    float3 ab = base;
    ab.r = clamp(src.sample(sLin, uv + du, level(0)).r, 0.0f, 1.0f);
    ab.b = clamp(src.sample(sLin, uv - du, level(0)).b, 0.0f, 1.0f);
    return ab;
}

// Bloque principal de Dream: mezcla la foto nítida con los niveles horneados (0..2) según la zona (bordes, banda inclinada, tonos),
// y suma sangrado de color (5), resplandor (3) y halación (4). Llamar solo si DreamBaker devolvió la textura.
inline float3 applyDream(float3 cIn, float2 uv, float2 fuv, constant float *P, texture2d_array<float> dz) {
    float3 c = cIn;
    if (!(P[P_dzBlur] > 0.0f || P[P_dzBleed] > 0.0f || P[P_dzGlow] > 0.0f || P[P_dzHal] > 0.0f)) return c;
    if (P[P_dzBlur] > 0.0f) {
        float md = P[P_dzMode] < 0.5f ? 1.0f : floor(P[P_dzMode] + 0.5f);
        float2 pp = (float2(fuv.x, 1.0f - fuv.y) - 0.5f) * 2.0f;            // y hacia arriba, como en el editor web
        float lc0 = dot(c, LUMA);
        float m = 1.0f;
        if (md == 3.0f) {
            float ta = P[P_dzAngle] * 0.017453292519943295f;
            float dist = fabs(dot(pp, float2(-sin(ta), cos(ta))) - P[P_dzFocusPos]);
            float hw = mix(0.06f, 0.55f, P[P_dzFocus]);
            m = smoothstep(hw, hw + 0.5f, dist);
        } else if (P[P_dzEdges] > 0.0f) {
            float fr = mix(0.10f, 0.80f, P[P_dzFocus]);
            m = mix(1.0f, smoothstep(fr, fr + 0.5f, length(pp) * 0.7071f), P[P_dzEdges]);
        }
        if (P[P_dzBalance] > 0.0f) m *= mix(1.0f, smoothstep(0.15f, 0.75f, lc0), P[P_dzBalance]);
        else if (P[P_dzBalance] < 0.0f) m *= mix(1.0f, 1.0f - smoothstep(0.25f, 0.85f, lc0), -P[P_dzBalance]);
        float t = clamp(m, 0.0f, 1.0f) * 3.0f;
        float3 bl;
        if (t <= 1.0f) bl = mix(c, dzL(dz, uv, 0u, P), t);
        else if (t <= 2.0f) bl = mix(dzL(dz, uv, 0u, P), dzL(dz, uv, 1u, P), t - 1.0f);
        else bl = mix(dzL(dz, uv, 1u, P), dzL(dz, uv, 2u, P), t - 2.0f);
        float tw = min(t, 1.0f);
        if (md == 2.0f) bl = mix(bl, 1.0f - (1.0f - c) * (1.0f - clamp(bl * 0.9f, float3(0.0f), float3(1.0f))), 0.55f * tw);
        if (P[P_dzBloom] > 0.0f) bl += bl * P[P_dzBloom] * 0.5f * smoothstep(0.35f, 0.95f, dot(bl, LUMA)) * tw;
        if (P[P_dzTint] > 0.0f) {
            float3 tc = mix(float3(1.0f), hue2rgb(P[P_dzTintHue] / 360.0f), 0.6f);
            tc /= dot(tc, LUMA);
            bl = mix(bl, dot(bl, LUMA) * tc, P[P_dzTint] * 0.85f * tw);
        }
        c = bl;
    }
    if (P[P_dzBleed] > 0.0f) {
        float3 bw = dzL(dz, uv, 5u, P);
        float lw = dot(bw, LUMA);
        c += (bw - float3(lw)) * P[P_dzBleed] * 1.1f + bw * bw * P[P_dzBleed] * 0.10f;
    }
    if (P[P_dzGlow] > 0.0f) {
        float gm = P[P_dzGlowMode] < 0.5f ? 1.0f : floor(P[P_dzGlowMode] + 0.5f);
        float3 gb = dzL(dz, uv, 3u, P);
        float gl2 = dot(gb, LUMA);
        float g = P[P_dzGlow];
        if (gm == 2.0f) {
            c = mix(c, 1.0f - (1.0f - c) * (1.0f - clamp(gb * 0.85f, float3(0.0f), float3(1.0f))), g * 0.85f);
            c = mix(c, gb, g * 0.22f);
            c += (1.0f - c) * 0.05f * g;
        } else {
            float3 gc = gb * smoothstep(0.2f, 0.85f, gl2);
            if (gm == 3.0f) {
                float3 tc = hue2rgb(P[P_dzGlowHue] / 360.0f);
                gc = mix(gc, tc * smoothstep(0.12f, 0.8f, gl2) * 1.1f, 0.8f);
            }
            c = 1.0f - (1.0f - c) * (1.0f - clamp(gc * g, float3(0.0f), float3(1.0f)));
            c = mix(c, gb, g * 0.15f);
        }
    }
    if (P[P_dzHal] > 0.0f) {
        float3 hb = dzL(dz, uv, 4u, P);
        c += hue2rgb(P[P_dzHalHue] / 360.0f) * (1.0f - exp(-dot(hb, LUMA) * 4.0f)) * P[P_dzHal] * 0.95f;
    }
    float mxc = max(c.r, max(c.g, c.b));
    if (mxc > 1.3f) c *= 1.3f / mxc;     // las luces hinchadas se reducen conservando su color, no se recortan canal a canal
    return max(c, float3(0.0f));
}
