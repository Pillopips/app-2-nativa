var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_bigT: texture_2d<f32>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var q: f32;
    var phi_42_: bool;

    let _e13 = gl_GlobalInvocationID_1;
    gid = _e13.xy;
    let _e16 = gid[0u];
    let _e17 = textureDimensions(T_outT);
    let _e21 = (_e16 >= bitcast<u32>(vec2<i32>(_e17).x));
    phi_42_ = _e21;
    if !(_e21) {
        let _e24 = gid[1u];
        let _e25 = textureDimensions(T_outT);
        phi_42_ = (_e24 >= bitcast<u32>(vec2<i32>(_e25).y));
    }
    let _e31 = phi_42_;
    if _e31 {
        return;
    }
    let _e32 = gid;
    let _e34 = textureLoad(T_bigT, bitcast<vec2<i32>>(_e32), 0i);
    q = (1f - clamp(_e34.x, 0f, 1f));
    let _e38 = gid;
    let _e40 = gid;
    let _e42 = textureLoad(T_linT, bitcast<vec2<i32>>(_e40), 0i);
    let _e44 = q;
    let _e45 = (_e42.xyz * _e44);
    let _e46 = q;
    textureStore(T_outT, bitcast<vec2<i32>>(_e38), vec4<f32>(_e45.x, _e45.y, _e45.z, _e46));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
