var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_mT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var m: vec4<f32>;
    var a: f32;
    var phi_42_: bool;

    let _e18 = gl_GlobalInvocationID_1;
    gid = _e18.xy;
    let _e21 = gid[0u];
    let _e22 = textureDimensions(T_outT);
    let _e26 = (_e21 >= bitcast<u32>(vec2<i32>(_e22).x));
    phi_42_ = _e26;
    if !(_e26) {
        let _e29 = gid[1u];
        let _e30 = textureDimensions(T_outT);
        phi_42_ = (_e29 >= bitcast<u32>(vec2<i32>(_e30).y));
    }
    let _e36 = phi_42_;
    if _e36 {
        return;
    }
    let _e37 = gid;
    let _e39 = textureLoad(T_mT, bitcast<vec2<i32>>(_e37), 0i);
    m = _e39;
    let _e41 = m[2u];
    let _e43 = m[0u];
    let _e45 = m[1u];
    let _e49 = m[3u];
    let _e51 = m[0u];
    let _e53 = m[0u];
    a = clamp(((_e41 - (_e43 * _e45)) / (max((_e49 - (_e51 * _e53)), 0f) + 0.0012f)), -6f, 6f);
    let _e60 = gid;
    let _e62 = a;
    let _e64 = m[1u];
    let _e65 = a;
    let _e67 = m[0u];
    textureStore(T_outT, bitcast<vec2<i32>>(_e60), vec4<f32>(_e62, (_e64 - (_e65 * _e67)), 0f, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
