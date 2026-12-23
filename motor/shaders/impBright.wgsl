var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_skyT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var phi_42_: bool;

    let _e10 = gl_GlobalInvocationID_1;
    gid = _e10.xy;
    let _e13 = gid[0u];
    let _e14 = textureDimensions(T_outT);
    let _e18 = (_e13 >= bitcast<u32>(vec2<i32>(_e14).x));
    phi_42_ = _e18;
    if !(_e18) {
        let _e21 = gid[1u];
        let _e22 = textureDimensions(T_outT);
        phi_42_ = (_e21 >= bitcast<u32>(vec2<i32>(_e22).y));
    }
    let _e28 = phi_42_;
    if _e28 {
        return;
    }
    let _e29 = gid;
    let _e31 = gid;
    let _e33 = textureLoad(T_skyT, bitcast<vec2<i32>>(_e31), 0i);
    textureStore(T_outT, bitcast<vec2<i32>>(_e29), vec4(_e33.z));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
