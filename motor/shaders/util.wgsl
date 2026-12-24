// Lo que en el iPhone hacen Metal Performance Shaders y Core Image: cambiar de tamaño (Lanczos), desenfocar, máximos y mínimos,
// niveles de detalle, y pasar el resultado a 8 bits.
struct U { a: vec4<f32>, b: vec4<f32>, i: vec4<i32> };
@group(0) @binding(0) var src: texture_2d<f32>;
@group(0) @binding(1) var dst: texture_storage_2d<rgba16float, write>;
@group(0) @binding(2) var<storage, read> u: U;
@group(0) @binding(3) var lin: sampler;
@group(0) @binding(4) var<storage, read_write> out: array<u32>;

fn s2l(c: vec3<f32>) -> vec3<f32> { let a = abs(c); return sign(c) * select(pow((a + 0.055) / 1.055, vec3(2.4)), a / 12.92, a <= vec3(0.04045)); }
fn l2s(c: vec3<f32>) -> vec3<f32> { let a = abs(c); return sign(c) * select(1.055 * pow(a, vec3(1.0 / 2.4)) - 0.055, a * 12.92, a <= vec3(0.0031308)); }
fn p3_a_srgb(l: vec3<f32>) -> vec3<f32> {
    return vec3(dot(l, vec3(1.2249401, -0.2249404, 0.0)), dot(l, vec3(-0.0420569, 1.0420571, 0.0)), dot(l, vec3(-0.0196376, -0.0786361, 1.0982735)));
}
fn srgb_a_p3(l: vec3<f32>) -> vec3<f32> {
    return vec3(dot(l, vec3(0.8224621, 0.1775380, 0.0)), dot(l, vec3(0.0331941, 0.9668058, 0.0)), dot(l, vec3(0.0170827, 0.0723974, 0.9105199)));
}

fn sinc(x: f32) -> f32 { if (abs(x) < 1e-5) { return 1.0; } let p = 3.14159265 * x; return sin(p) / p; }

// Lanczos de 3 lóbulos, primero en horizontal (i.x = 1, i.y = 0) y luego en vertical. a.x = píxeles de origen por píxel de destino.
// i.z = 1: la entrada está codificada y se promedia en luz lineal (la salida queda lineal); i.z = 2: la salida se codifica; i.w = 1: entrada en P3.
@compute @workgroup_size(8, 8)
fn escala(@builtin(global_invocation_id) g: vec3<u32>) {
    let ds = textureDimensions(dst); if (g.x >= ds.x || g.y >= ds.y) { return; }
    let d = u.i.xy; let mx = vec2<i32>(textureDimensions(src)) - 1;
    let k = u.a.x; let s = max(k, 1.0);
    let q = f32(dot(vec2<i32>(g.xy), d)); let c = (q + 0.5) * k - 0.5;
    let r = i32(ceil(3.0 * s)); let c0 = i32(floor(c));
    let base = vec2<i32>(g.xy) * (vec2(1) - d);
    var acc = vec4(0.0); var ws = 0.0;
    for (var j = c0 - r + 1; j <= c0 + r; j++) {
        let x = (f32(j) - c) / s;
        if (abs(x) >= 3.0) { continue; }
        let w = sinc(x) * sinc(x / 3.0);
        var t = textureLoad(src, clamp(base + d * j, vec2(0), mx), 0);
        if (u.i.z == 1) { var l = s2l(t.rgb); if (u.i.w == 1) { l = p3_a_srgb(l); } t = vec4(l, t.a); }
        acc += w * t; ws += w;
    }
    acc = acc / ws;
    if (u.i.z == 2) { acc = vec4(l2s(acc.rgb), acc.a); }
    textureStore(dst, g.xy, acc);
}

// Gaussiana en una dirección (i.xy), con los bordes repetidos. a.x = sigma. Se leen dos píxeles de una vez con el muestreo lineal.
@compute @workgroup_size(8, 8)
fn gauss(@builtin(global_invocation_id) g: vec3<u32>) {
    let ds = textureDimensions(dst); if (g.x >= ds.x || g.y >= ds.y) { return; }
    let sz = vec2<f32>(textureDimensions(src)); let p = vec2<f32>(g.xy) + 0.5; let d = vec2<f32>(u.i.xy);
    let inv = 0.5 / (u.a.x * u.a.x); let r = i32(ceil(3.2 * u.a.x));
    var acc = textureSampleLevel(src, lin, p / sz, 0.0); var ws = 1.0;
    for (var k = 1; k <= r; k += 2) {
        let a = f32(k); let b = a + 1.0; let wa = exp(-a * a * inv); let wb = exp(-b * b * inv); let w = wa + wb;
        let o = d * (a + wb / w);
        acc += w * (textureSampleLevel(src, lin, (p + o) / sz, 0.0) + textureSampleLevel(src, lin, (p - o) / sz, 0.0));
        ws += 2.0 * w;
    }
    textureStore(dst, g.xy, acc / ws);
}

// Máximo (i.y = 1) o mínimo (i.y = 0) en horizontal (i.x = 1) o vertical (i.x = 0): de −i.z a +i.z píxeles, de i.w en i.w (y siempre el último).
@compute @workgroup_size(8, 8)
fn extremo(@builtin(global_invocation_id) g: vec3<u32>) {
    let mx = vec2<i32>(textureDimensions(src)) - 1; let p = vec2<i32>(g.xy); if (any(p > mx)) { return; }
    let d = vec2(u.i.x, 1 - u.i.x); var v = textureLoad(src, clamp(p + d * u.i.z, vec2(0), mx), 0);
    for (var k = -u.i.z; k < u.i.z; k += u.i.w) {
        let t = textureLoad(src, clamp(p + d * k, vec2(0), mx), 0);
        if (u.i.y == 1) { v = max(v, t); } else { v = min(v, t); }
    }
    textureStore(dst, g.xy, v);
}

// Siguiente nivel de detalle: la mitad de tamaño.
@compute @workgroup_size(8, 8)
fn mitad(@builtin(global_invocation_id) g: vec3<u32>) {
    let ds = textureDimensions(dst); if (g.x >= ds.x || g.y >= ds.y) { return; }
    textureStore(dst, g.xy, textureSampleLevel(src, lin, (vec2<f32>(g.xy) + 0.5) / vec2<f32>(ds), 0.0));
}

// A 8 bits, en una lista de píxeles RGBA. i.xy = tamaño, i.z = 1 en P3, i.w = píxeles por fila en la lista; a.xy = dónde empieza en la salida.
@compute @workgroup_size(8, 8)
fn empaqueta(@builtin(global_invocation_id) g: vec3<u32>) {
    if (i32(g.x) >= u.i.x || i32(g.y) >= u.i.y) { return; }
    var c = textureLoad(src, vec2<i32>(g.xy), 0).rgb;
    if (u.i.z == 1) { c = l2s(srgb_a_p3(s2l(c))); }
    c = clamp(c, vec3(0.0), vec3(1.0));
    out[u32(u.i.w) * g.y + g.x] = pack4x8unorm(vec4(c, 1.0));
}
