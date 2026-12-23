var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_inT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e31 = (*v);
    (*v) = max(_e31, 0f);
    let _e33 = (*v);
    if (_e33 <= 0.0031308f) {
        let _e35 = (*v);
        local = (_e35 * 12.92f);
    } else {
        let _e37 = (*v);
        local = ((1.055f * pow(_e37, 0.41666666f)) - 0.055f);
    }
    let _e41 = local;
    return _e41;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e34 = (*v_1)[0u];
    param = _e34;
    let _e35 = fxL2S1_u0028_f1_u003b((&param));
    let _e37 = (*v_1)[1u];
    param_1 = _e37;
    let _e38 = fxL2S1_u0028_f1_u003b((&param_1));
    let _e40 = (*v_1)[2u];
    param_2 = _e40;
    let _e41 = fxL2S1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e35, _e38, _e41);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var d: vec2<f32>;
    var o: vec3<f32>;
    var blk: vec3<f32>;
    var wht: vec3<f32>;
    var param_3: vec3<f32>;
    var phi_92_: bool;

    let _e36 = gl_GlobalInvocationID_1;
    gid = _e36.xy;
    let _e39 = gid[0u];
    let _e40 = textureDimensions(T_outT);
    let _e44 = (_e39 >= bitcast<u32>(vec2<i32>(_e40).x));
    phi_92_ = _e44;
    if !(_e44) {
        let _e47 = gid[1u];
        let _e48 = textureDimensions(T_outT);
        phi_92_ = (_e47 >= bitcast<u32>(vec2<i32>(_e48).y));
    }
    let _e54 = phi_92_;
    if _e54 {
        return;
    }
    let _e55 = gid;
    let _e59 = textureDimensions(T_outT);
    let _e64 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e55) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e59).x)), f32(bitcast<u32>(vec2<i32>(_e64).y))));
    d = vec2<f32>(0f, 0.0011f);
    let _e71 = uv;
    let _e72 = d;
    let _e74 = textureSampleLevel(T_inT, fxLin, (_e71 - _e72), 0f);
    let _e76 = uv;
    let _e77 = textureSampleLevel(T_inT, fxLin, _e76, 0f);
    let _e79 = uv;
    let _e80 = d;
    let _e82 = textureSampleLevel(T_inT, fxLin, (_e79 + _e80), 0f);
    o = vec3<f32>(_e74.x, _e77.y, _e82.z);
    blk = vec3<f32>(0.105f, 0.09f, 0.085f);
    wht = vec3<f32>(0.99f, 0.945f, 0.84f);
    let _e85 = gid;
    let _e87 = blk;
    let _e88 = wht;
    let _e89 = blk;
    let _e91 = o;
    param_3 = clamp(_e91, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e93 = fxL2S_u0028_vf3_u003b((&param_3));
    let _e95 = (_e87 + ((_e88 - _e89) * _e93));
    textureStore(T_outT, bitcast<vec2<i32>>(_e85), vec4<f32>(_e95.x, _e95.y, _e95.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
