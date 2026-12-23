var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_pkT: texture_2d<f32>;

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b: u32;
    var phi_44_: bool;

    let _e20 = (*v);
    b = bitcast<u32>(_e20);
    let _e22 = b;
    if ((_e22 & 2139095040u) != 2139095040u) {
        let _e25 = (*v);
        return _e25;
    }
    let _e26 = b;
    let _e28 = ((_e26 & 8388607u) == 0u);
    phi_44_ = _e28;
    if _e28 {
        let _e29 = b;
        phi_44_ = ((_e29 >> u32(31i)) == 0u);
    }
    let _e34 = phi_44_;
    return select(0f, 1f, _e34);
}

fn fxClean_u0028_vf3_u003b(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e23 = (*c)[0u];
    param = _e23;
    let _e24 = fxClean1_u0028_f1_u003b((&param));
    let _e26 = (*c)[1u];
    param_1 = _e26;
    let _e27 = fxClean1_u0028_f1_u003b((&param_1));
    let _e29 = (*c)[2u];
    param_2 = _e29;
    let _e30 = fxClean1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e24, _e27, _e30);
}

fn main_1() {
    var gid: vec2<u32>;
    var param_3: vec3<f32>;
    var phi_96_: bool;

    let _e20 = gl_GlobalInvocationID_1;
    gid = _e20.xy;
    let _e23 = gid[0u];
    let _e24 = textureDimensions(T_outT);
    let _e28 = (_e23 >= bitcast<u32>(vec2<i32>(_e24).x));
    phi_96_ = _e28;
    if !(_e28) {
        let _e31 = gid[1u];
        let _e32 = textureDimensions(T_outT);
        phi_96_ = (_e31 >= bitcast<u32>(vec2<i32>(_e32).y));
    }
    let _e38 = phi_96_;
    if _e38 {
        return;
    }
    let _e39 = gid;
    let _e41 = gid;
    let _e43 = textureLoad(T_pkT, bitcast<vec2<i32>>(_e41), 0i);
    param_3 = _e43.xyz;
    let _e45 = fxClean_u0028_vf3_u003b((&param_3));
    textureStore(T_outT, bitcast<vec2<i32>>(_e39), vec4(dot(_e45, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
