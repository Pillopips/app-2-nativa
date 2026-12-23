// Las cuatro operaciones de las redes que buscan al sujeto (src/red.rs). Los datos van por píxel y en grupos de 4 canales, en 16 bits.
struct P { w: u32, h: u32, go: u32, d: u32, wa: u32, ha: u32, ga: u32, gb: u32, esc: u32, pes: u32, relu: u32, nada: u32 }
@group(0) @binding(0) var<uniform> p: P;
@group(0) @binding(1) var<storage, read> a: array<vec2<u32>>;
@group(0) @binding(2) var<storage, read> b: array<vec2<u32>>;
@group(0) @binding(3) var<storage, read> escala: array<vec4<f32>>;
@group(0) @binding(4) var<storage, read> peso: array<vec4<u32>>;
@group(0) @binding(5) var<storage, read_write> sal: array<vec2<u32>>;

fn abre(v: vec2<u32>) -> vec4<f32> { return vec4<f32>(unpack2x16float(v.x), unpack2x16float(v.y)); }
fn cierra(v: vec4<f32>) -> vec2<u32> { return vec2<u32>(pack2x16float(v.xy), pack2x16float(v.zw)); }
fn por(m: vec4<u32>, v: vec4<f32>) -> vec4<f32> { return unpack4x8snorm(m.x) * v.x + unpack4x8snorm(m.y) * v.y + unpack4x8snorm(m.z) * v.z + unpack4x8snorm(m.w) * v.w; }

@compute @workgroup_size(8, 8, 1)
fn conv(@builtin(global_invocation_id) g: vec3<u32>) {
    if (g.x >= p.w || g.y >= p.h) { return; }
    var s = vec4<f32>(0.0); let ci = p.ga + p.gb; var m = p.pes + g.z * 9u * ci; let d = i32(p.d);
    for (var j = -1; j <= 1; j++) { for (var i = -1; i <= 1; i++) {
        let x = i32(g.x) + i * d; let y = i32(g.y) + j * d;
        if (x >= 0 && y >= 0 && x < i32(p.w) && y < i32(p.h)) {
            let q = u32(y) * p.w + u32(x); let qa = q * p.ga; let qb = q * p.gb;
            for (var k = 0u; k < p.ga; k++) { s += por(peso[m + k], abre(a[qa + k])); }
            for (var k = 0u; k < p.gb; k++) { s += por(peso[m + p.ga + k], abre(b[qb + k])); }
        }
        m += ci;
    } }
    s = s * escala[p.esc + g.z * 2u] + escala[p.esc + g.z * 2u + 1u];
    if (p.relu == 1u) { s = max(s, vec4<f32>(0.0)); }
    sal[(g.y * p.w + g.x) * p.go + g.z] = cierra(s);
}
fn por16(i: u32, v: vec4<f32>) -> vec4<f32> { let m = peso[i]; let n = peso[i + 1u]; return abre(m.xy) * v.x + abre(m.zw) * v.y + abre(n.xy) * v.z + abre(n.zw) * v.w; }
@compute @workgroup_size(8, 8, 1)
fn conv16(@builtin(global_invocation_id) g: vec3<u32>) {
    if (g.x >= p.w || g.y >= p.h) { return; }
    var s = vec4<f32>(0.0); let ci = p.ga + p.gb; var m = p.pes + g.z * 18u * ci; let d = i32(p.d);
    for (var j = -1; j <= 1; j++) { for (var i = -1; i <= 1; i++) {
        let x = i32(g.x) + i * d; let y = i32(g.y) + j * d;
        if (x >= 0 && y >= 0 && x < i32(p.w) && y < i32(p.h)) {
            let q = u32(y) * p.w + u32(x); let qa = q * p.ga; let qb = q * p.gb;
            for (var k = 0u; k < p.ga; k++) { s += por16(m + 2u * k, abre(a[qa + k])); }
            for (var k = 0u; k < p.gb; k++) { s += por16(m + 2u * (p.ga + k), abre(b[qb + k])); }
        }
        m += 2u * ci;
    } }
    s = s * escala[p.esc + g.z * 2u] + escala[p.esc + g.z * 2u + 1u];
    if (p.relu == 1u) { s = max(s, vec4<f32>(0.0)); }
    sal[(g.y * p.w + g.x) * p.go + g.z] = cierra(s);
}
fn en(x: u32, y: u32, k: u32) -> vec4<f32> { return abre(a[(min(y, p.ha - 1u) * p.wa + min(x, p.wa - 1u)) * p.ga + k]); }
@compute @workgroup_size(8, 8, 1)
fn maximo(@builtin(global_invocation_id) g: vec3<u32>) {
    if (g.x >= p.w || g.y >= p.h) { return; }
    let x = g.x * 2u; let y = g.y * 2u;
    sal[(g.y * p.w + g.x) * p.go + g.z] = cierra(max(max(en(x, y, g.z), en(x + 1u, y, g.z)), max(en(x, y + 1u, g.z), en(x + 1u, y + 1u, g.z))));
}
@compute @workgroup_size(8, 8, 1)
fn sube(@builtin(global_invocation_id) g: vec3<u32>) {
    if (g.x >= p.w || g.y >= p.h) { return; }
    let q = clamp((vec2<f32>(g.xy) + 0.5) * vec2<f32>(f32(p.wa), f32(p.ha)) / vec2<f32>(f32(p.w), f32(p.h)) - 0.5, vec2<f32>(0.0), vec2<f32>(f32(p.wa - 1u), f32(p.ha - 1u)));
    let i = vec2<u32>(q); let f = q - vec2<f32>(i);
    sal[(g.y * p.w + g.x) * p.go + g.z] = cierra(mix(mix(en(i.x, i.y, g.z), en(i.x + 1u, i.y, g.z), f.x), mix(en(i.x, i.y + 1u, g.z), en(i.x + 1u, i.y + 1u, g.z), f.x), f.y));
}
@compute @workgroup_size(8, 8, 1)
fn suma(@builtin(global_invocation_id) g: vec3<u32>) {
    if (g.x >= p.w || g.y >= p.h) { return; }
    let q = (g.y * p.w + g.x) * p.go + g.z; sal[q] = cierra(abre(a[q]) + abre(b[q]));
}
