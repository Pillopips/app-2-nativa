// Los números al azar de las fugas de luz tal como salen en una gráfica de Apple (ver LEEME.md).
#include "../../nativa/Sources/Develop.metal"
kernel void azar(constant float2 *E [[buffer(0)]], device uint *O [[buffer(1)]], uint i [[thread_position_in_grid]]) { O[i] = as_type<uint>(dl_sh1(E[i].x, E[i].y)); }
// una fuga entera de 24 × 16: P = cantidad, tono, giro, semilla y tipo
kernel void fuga(constant float *P [[buffer(0)]], device packed_float3 *O [[buffer(1)]], uint2 g [[thread_position_in_grid]]) {
    O[g.y * 24 + g.x] = leakLightV((float2(g) + 0.5f) / float2(24.0f, 16.0f), float2(1500.0f, 1000.0f), P[0], P[1], P[2], P[3], P[4]);
}
