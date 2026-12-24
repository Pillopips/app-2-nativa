// Los números al azar de las fugas de luz tal como salen en una gráfica de Apple (ver LEEME.md).
#include "../../nativa/Sources/Develop.metal"
kernel void azar(constant float2 *E [[buffer(0)]], device uint *O [[buffer(1)]], uint i [[thread_position_in_grid]]) { O[i] = as_type<uint>(dl_sh1(E[i].x, E[i].y)); }
// una fuga entera de 24 × 16: P = cantidad, tono, giro, semilla y tipo
kernel void fuga(constant float *P [[buffer(0)]], device packed_float3 *O [[buffer(1)]], uint2 g [[thread_position_in_grid]]) {
    O[g.y * 24 + g.x] = leakLightV((float2(g) + 0.5f) / float2(24.0f, 16.0f), float2(1500.0f, 1000.0f), P[0], P[1], P[2], P[3], P[4]);
}
// los mismos números con la clave puesta como constante, como los pide leakLightV
#define K1(a) O[i * 40 + a] = as_type<uint>(dl_sh1(s, float(a)));
kernel void fijos(constant float *E [[buffer(0)]], device uint *O [[buffer(1)]], uint i [[thread_position_in_grid]]) {
    float s = E[i] + 1.0f;
    K1(1) K1(2) K1(3) K1(4) K1(5) K1(6) K1(7) K1(8) K1(9) K1(10) K1(11) K1(12) K1(13)
    O[i * 40 + 14] = as_type<uint>(dl_sh1(E[i], 91.0f)); O[i * 40 + 15] = as_type<uint>(dl_sh1(E[i], 92.0f));
    for (int j = 1; j < 3; j++) { float k = 10.0f * float(j); for (int a = 2; a < 14; a++) O[i * 40 + 14 + 12 * (j - 1) + a] = as_type<uint>(dl_sh1(s, float(a) + k)); }
}
