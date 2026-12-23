var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_inT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e18 = (*x);
    let _e19 = (*a);
    let _e21 = (*b);
    let _e22 = (*a);
    t = clamp(((_e18 - _e19) / (_e21 - _e22)), 0f, 1f);
    let _e26 = t;
    let _e27 = t;
    let _e29 = t;
    return ((_e26 * _e27) * (3f - (2f * _e29)));
}

fn main_1() {
    var gid: vec2<u32>;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var phi_71_: bool;

    let _e18 = gl_GlobalInvocationID_1;
    gid = _e18.xy;
    let _e21 = gid[0u];
    let _e22 = textureDimensions(T_outT);
    let _e26 = (_e21 >= bitcast<u32>(vec2<i32>(_e22).x));
    phi_71_ = _e26;
    if !(_e26) {
        let _e29 = gid[1u];
        let _e30 = textureDimensions(T_outT);
        phi_71_ = (_e29 >= bitcast<u32>(vec2<i32>(_e30).y));
    }
    let _e36 = phi_71_;
    if _e36 {
        return;
    }
    let _e37 = gid;
    let _e39 = gid;
    let _e41 = textureLoad(T_inT, bitcast<vec2<i32>>(_e39), 0i);
    param = 0.12f;
    param_1 = 0.88f;
    param_2 = _e41.x;
    let _e43 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    textureStore(T_outT, bitcast<vec2<i32>>(_e37), vec4(_e43));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
