var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(0)
var T_subT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e20 = (*x);
    let _e21 = (*a);
    let _e23 = (*b);
    let _e24 = (*a);
    t = clamp(((_e20 - _e21) / (_e23 - _e24)), 0f, 1f);
    let _e28 = t;
    let _e29 = t;
    let _e31 = t;
    return ((_e28 * _e29) * (3f - (2f * _e31)));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var k: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var phi_71_: bool;

    let _e22 = gl_GlobalInvocationID_1;
    gid = _e22.xy;
    let _e25 = gid[0u];
    let _e26 = textureDimensions(T_outT);
    let _e30 = (_e25 >= bitcast<u32>(vec2<i32>(_e26).x));
    phi_71_ = _e30;
    if !(_e30) {
        let _e33 = gid[1u];
        let _e34 = textureDimensions(T_outT);
        phi_71_ = (_e33 >= bitcast<u32>(vec2<i32>(_e34).y));
    }
    let _e40 = phi_71_;
    if _e40 {
        return;
    }
    let _e41 = gid;
    let _e45 = textureDimensions(T_outT);
    let _e50 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e41) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e45).x)), f32(bitcast<u32>(vec2<i32>(_e50).y))));
    let _e57 = uv;
    let _e58 = textureSampleLevel(T_maskT, fxLin, _e57, 0f);
    param = 0.85f;
    param_1 = 1f;
    param_2 = _e58.x;
    let _e60 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    k = _e60;
    let _e61 = gid;
    let _e63 = gid;
    let _e65 = textureLoad(T_subT, bitcast<vec2<i32>>(_e63), 0i);
    let _e67 = k;
    let _e68 = (_e65.xyz * _e67);
    let _e69 = k;
    textureStore(T_outT, bitcast<vec2<i32>>(_e61), vec4<f32>(_e68.x, _e68.y, _e68.z, _e69));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
