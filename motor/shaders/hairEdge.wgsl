var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_aT: texture_2d<f32>;
@group(0) @binding(1)
var T_bT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var a: vec4<f32>;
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
    let _e34 = textureLoad(T_aT, bitcast<vec2<i32>>(_e32), 0i);
    a = _e34;
    let _e35 = gid;
    let _e38 = a[0u];
    let _e39 = gid;
    let _e41 = textureLoad(T_bT, bitcast<vec2<i32>>(_e39), 0i);
    let _e46 = a[1u];
    let _e49 = a[1u];
    textureStore(T_outT, bitcast<vec2<i32>>(_e35), vec4<f32>((abs((_e38 - _e41.x)) * _e46), _e49, 0f, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
