struct BB0_ {
    B_seed: u32,
}

var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(0)
var T_o: texture_storage_2d<rgba16float,write>;

fn u01_u0028_u1_u003b(h: ptr<function, u32>) -> f32 {
    let _e21 = (*h);
    return ((f32((_e21 >> u32(8u))) + 0.5f) / 16777216f);
}

fn pcg2d_u0028_vu2_u003b(v: ptr<function, vec2<u32>>) -> vec2<u32> {
    let _e21 = (*v);
    (*v) = ((_e21 * vec2(1664525u)) + vec2(1013904223u));
    let _e27 = (*v)[1u];
    let _e30 = (*v)[0u];
    (*v)[0u] = (_e30 + (_e27 * 1664525u));
    let _e34 = (*v)[0u];
    let _e37 = (*v)[1u];
    (*v)[1u] = (_e37 + (_e34 * 1664525u));
    let _e40 = (*v);
    let _e41 = (*v);
    (*v) = (_e40 ^ (_e41 >> vec2<u32>(vec2(16u))));
    let _e47 = (*v)[1u];
    let _e50 = (*v)[0u];
    (*v)[0u] = (_e50 + (_e47 * 1664525u));
    let _e54 = (*v)[0u];
    let _e57 = (*v)[1u];
    (*v)[1u] = (_e57 + (_e54 * 1664525u));
    let _e60 = (*v);
    let _e61 = (*v);
    (*v) = (_e60 ^ (_e61 >> vec2<u32>(vec2(16u))));
    let _e66 = (*v);
    return _e66;
}

fn main_1() {
    var gid: vec2<u32>;
    var h_1: vec2<u32>;
    var param: vec2<u32>;
    var g: vec2<u32>;
    var param_1: vec2<u32>;
    var r0_: f32;
    var param_2: u32;
    var t0_: f32;
    var param_3: u32;
    var r1_: f32;
    var param_4: u32;
    var t1_: f32;
    var param_5: u32;

    let _e33 = gl_GlobalInvocationID_1;
    gid = _e33.xy;
    let _e36 = gid[0u];
    let _e38 = unnamed.B_seed;
    let _e42 = gid[1u];
    let _e44 = unnamed.B_seed;
    param = vec2<u32>((_e36 + (_e38 * 2654435769u)), (_e42 ^ (_e44 * 2246822519u)));
    let _e48 = pcg2d_u0028_vu2_u003b((&param));
    h_1 = _e48;
    let _e49 = h_1;
    param_1 = (_e49 ^ vec2<u32>(2713283251u, 1672901429u));
    let _e51 = pcg2d_u0028_vu2_u003b((&param_1));
    g = _e51;
    let _e53 = h_1[0u];
    param_2 = _e53;
    let _e54 = u01_u0028_u1_u003b((&param_2));
    r0_ = sqrt((-2f * log(_e54)));
    let _e59 = h_1[1u];
    param_3 = _e59;
    let _e60 = u01_u0028_u1_u003b((&param_3));
    t0_ = (6.2831855f * _e60);
    let _e63 = g[0u];
    param_4 = _e63;
    let _e64 = u01_u0028_u1_u003b((&param_4));
    r1_ = sqrt((-2f * log(_e64)));
    let _e69 = g[1u];
    param_5 = _e69;
    let _e70 = u01_u0028_u1_u003b((&param_5));
    t1_ = (6.2831855f * _e70);
    let _e72 = gid;
    let _e74 = r0_;
    let _e75 = t0_;
    let _e78 = r0_;
    let _e79 = t0_;
    let _e82 = r1_;
    let _e83 = t1_;
    let _e86 = r1_;
    let _e87 = t1_;
    textureStore(T_o, bitcast<vec2<i32>>(_e72), vec4<f32>((_e74 * cos(_e75)), (_e78 * sin(_e79)), (_e82 * cos(_e83)), (_e86 * sin(_e87))));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
