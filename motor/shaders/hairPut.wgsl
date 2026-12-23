var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(6)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(5)
var T_edgeT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(4)
var T_nearT: texture_2d<f32>;
@group(0) @binding(2)
var T_thick1T: texture_2d<f32>;
@group(0) @binding(3)
var T_thick2T: texture_2d<f32>;
@group(0) @binding(1)
var T_wallT: texture_2d<f32>;
@group(0) @binding(8)
var T_likeT: texture_2d<f32>;
@group(0) @binding(0)
var T_maskT: texture_2d<f32>;
@group(0) @binding(7)
var T_goneT: texture_storage_2d<rgba16float,write>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e31 = (*x);
    let _e32 = (*a);
    let _e34 = (*b);
    let _e35 = (*a);
    t = clamp(((_e31 - _e32) / (_e34 - _e35)), 0f, 1f);
    let _e39 = t;
    let _e40 = t;
    let _e42 = t;
    return ((_e39 * _e40) * (3f - (2f * _e42)));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var e: vec2<f32>;
    var rim: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var strands: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var gone: f32;
    var phi_71_: bool;

    let _e39 = gl_GlobalInvocationID_1;
    gid = _e39.xy;
    let _e42 = gid[0u];
    let _e43 = textureDimensions(T_outT);
    let _e47 = (_e42 >= bitcast<u32>(vec2<i32>(_e43).x));
    phi_71_ = _e47;
    if !(_e47) {
        let _e50 = gid[1u];
        let _e51 = textureDimensions(T_outT);
        phi_71_ = (_e50 >= bitcast<u32>(vec2<i32>(_e51).y));
    }
    let _e57 = phi_71_;
    if _e57 {
        return;
    }
    let _e58 = gid;
    let _e62 = textureDimensions(T_outT);
    let _e67 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e58) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e62).x)), f32(bitcast<u32>(vec2<i32>(_e67).y))));
    let _e74 = uv;
    let _e75 = textureSampleLevel(T_edgeT, fxLin, _e74, 0f);
    e = _e75.xy;
    let _e77 = uv;
    let _e78 = textureSampleLevel(T_nearT, fxLin, _e77, 0f);
    param = 0.9f;
    param_1 = 0.99f;
    param_2 = _e78.x;
    let _e80 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    let _e82 = gid;
    let _e84 = textureLoad(T_thick1T, bitcast<vec2<i32>>(_e82), 0i);
    rim = ((1f - _e80) * (1f - clamp(_e84.x, 0f, 1f)));
    let _e90 = e[0u];
    let _e92 = e[1u];
    param_3 = 0.05f;
    param_4 = 0.11f;
    param_5 = (_e90 / max(_e92, 0.2f));
    let _e95 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_3), (&param_4), (&param_5));
    let _e96 = gid;
    let _e98 = textureLoad(T_thick2T, bitcast<vec2<i32>>(_e96), 0i);
    strands = (_e95 * (1f - clamp(_e98.x, 0f, 1f)));
    let _e103 = gid;
    let _e105 = textureLoad(T_wallT, bitcast<vec2<i32>>(_e103), 0i);
    let _e107 = rim;
    let _e108 = strands;
    let _e111 = gid;
    let _e113 = textureLoad(T_likeT, bitcast<vec2<i32>>(_e111), 0i);
    gone = max((_e105.x * max(_e107, _e108)), _e113.z);
    let _e116 = gid;
    let _e118 = gid;
    let _e120 = textureLoad(T_maskT, bitcast<vec2<i32>>(_e118), 0i);
    let _e122 = gone;
    textureStore(T_outT, bitcast<vec2<i32>>(_e116), vec4(clamp((_e120.x - _e122), 0f, 1f)));
    let _e126 = gid;
    let _e128 = gone;
    textureStore(T_goneT, bitcast<vec2<i32>>(_e126), vec4(clamp(_e128, 0f, 1f)));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
