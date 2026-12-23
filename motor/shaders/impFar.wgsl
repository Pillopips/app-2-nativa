var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_skyT: texture_2d<f32>;
@group(0) @binding(1)
var T_s012T: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e23 = (*x);
    let _e24 = (*a);
    let _e26 = (*b);
    let _e27 = (*a);
    t = clamp(((_e23 - _e24) / (_e26 - _e27)), 0f, 1f);
    let _e31 = t;
    let _e32 = t;
    let _e34 = t;
    return ((_e31 * _e32) * (3f - (2f * _e34)));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var s: vec4<f32>;
    var away: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var phi_71_: bool;

    let _e26 = gl_GlobalInvocationID_1;
    gid = _e26.xy;
    let _e29 = gid[0u];
    let _e30 = textureDimensions(T_outT);
    let _e34 = (_e29 >= bitcast<u32>(vec2<i32>(_e30).x));
    phi_71_ = _e34;
    if !(_e34) {
        let _e37 = gid[1u];
        let _e38 = textureDimensions(T_outT);
        phi_71_ = (_e37 >= bitcast<u32>(vec2<i32>(_e38).y));
    }
    let _e44 = phi_71_;
    if _e44 {
        return;
    }
    let _e45 = gid;
    let _e49 = textureDimensions(T_outT);
    let _e54 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e45) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e49).x)), f32(bitcast<u32>(vec2<i32>(_e54).y))));
    let _e61 = gid;
    let _e63 = textureLoad(T_skyT, bitcast<vec2<i32>>(_e61), 0i);
    s = _e63;
    let _e64 = uv;
    let _e65 = textureSampleLevel(T_s012T, fxLin, _e64, 0f);
    param = 0.01f;
    param_1 = 0.12f;
    param_2 = _e65.w;
    let _e67 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    away = (1f - _e67);
    let _e69 = gid;
    let _e72 = s[0u];
    let _e73 = away;
    let _e76 = s[2u];
    let _e78 = s[0u];
    let _e80 = away;
    let _e82 = away;
    textureStore(T_outT, bitcast<vec2<i32>>(_e69), vec4<f32>((_e72 * _e73), ((_e76 * _e78) * _e80), _e82, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
