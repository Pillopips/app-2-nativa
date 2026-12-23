var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(4)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_cT: texture_2d<f32>;
@group(0) @binding(1)
var T_photoT: texture_2d<f32>;
@group(0) @binding(3)
var T_nearT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(2)
var T_maskT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e29 = (*x);
    let _e30 = (*a);
    let _e32 = (*b);
    let _e33 = (*a);
    t = clamp(((_e29 - _e30) / (_e32 - _e33)), 0f, 1f);
    let _e37 = t;
    let _e38 = t;
    let _e40 = t;
    return ((_e37 * _e38) * (3f - (2f * _e40)));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var c: vec4<f32>;
    var q: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var n: f32;
    var band: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var phi_71_: bool;

    let _e40 = gl_GlobalInvocationID_1;
    gid = _e40.xy;
    let _e43 = gid[0u];
    let _e44 = textureDimensions(T_outT);
    let _e48 = (_e43 >= bitcast<u32>(vec2<i32>(_e44).x));
    phi_71_ = _e48;
    if !(_e48) {
        let _e51 = gid[1u];
        let _e52 = textureDimensions(T_outT);
        phi_71_ = (_e51 >= bitcast<u32>(vec2<i32>(_e52).y));
    }
    let _e58 = phi_71_;
    if _e58 {
        return;
    }
    let _e59 = gid;
    let _e63 = textureDimensions(T_outT);
    let _e68 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e59) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e63).x)), f32(bitcast<u32>(vec2<i32>(_e68).y))));
    let _e75 = gid;
    let _e77 = textureLoad(T_cT, bitcast<vec2<i32>>(_e75), 0i);
    c = _e77;
    let _e79 = c[0u];
    let _e80 = gid;
    let _e82 = textureLoad(T_photoT, bitcast<vec2<i32>>(_e80), 0i);
    let _e87 = c[1u];
    q = clamp(((_e79 * dot(_e82.xyz, vec3<f32>(0.3f, 0.5f, 0.2f))) + _e87), 0f, 1f);
    param = 0.06f;
    param_1 = 0.94f;
    let _e90 = q;
    param_2 = _e90;
    let _e91 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    q = _e91;
    let _e92 = uv;
    let _e93 = textureSampleLevel(T_nearT, fxLin, _e92, 0f);
    n = _e93.x;
    param_3 = 0.02f;
    param_4 = 0.2f;
    let _e95 = n;
    param_5 = _e95;
    let _e96 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_3), (&param_4), (&param_5));
    param_6 = 0.8f;
    param_7 = 0.98f;
    let _e97 = n;
    param_8 = _e97;
    let _e98 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_6), (&param_7), (&param_8));
    band = (_e96 * (1f - _e98));
    let _e101 = gid;
    let _e103 = gid;
    let _e105 = textureLoad(T_maskT, bitcast<vec2<i32>>(_e103), 0i);
    let _e107 = q;
    let _e108 = band;
    textureStore(T_outT, bitcast<vec2<i32>>(_e101), vec4(mix(_e105.x, _e107, _e108)));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
