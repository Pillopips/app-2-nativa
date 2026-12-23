var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_brightT: texture_2d<f32>;
@group(0) @binding(1)
var T_openT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var phi_42_: bool;

    let _e11 = gl_GlobalInvocationID_1;
    gid = _e11.xy;
    let _e14 = gid[0u];
    let _e15 = textureDimensions(T_outT);
    let _e19 = (_e14 >= bitcast<u32>(vec2<i32>(_e15).x));
    phi_42_ = _e19;
    if !(_e19) {
        let _e22 = gid[1u];
        let _e23 = textureDimensions(T_outT);
        phi_42_ = (_e22 >= bitcast<u32>(vec2<i32>(_e23).y));
    }
    let _e29 = phi_42_;
    if _e29 {
        return;
    }
    let _e30 = gid;
    let _e32 = gid;
    let _e34 = textureLoad(T_brightT, bitcast<vec2<i32>>(_e32), 0i);
    let _e36 = gid;
    let _e38 = textureLoad(T_openT, bitcast<vec2<i32>>(_e36), 0i);
    textureStore(T_outT, bitcast<vec2<i32>>(_e30), vec4(max((_e34.x - _e38.x), 0f)));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
