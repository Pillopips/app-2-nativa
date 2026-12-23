var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var L: vec4<f32>;
    var y: f32;
    var lw: f32;
    var g: f32;
    var srcY: f32;
    var phi_42_: bool;

    let _e26 = gl_GlobalInvocationID_1;
    gid = _e26.xy;
    let _e29 = gid[0u];
    let _e30 = textureDimensions(T_outT);
    let _e34 = (_e29 >= bitcast<u32>(vec2<i32>(_e30).x));
    phi_42_ = _e34;
    if !(_e34) {
        let _e37 = gid[1u];
        let _e38 = textureDimensions(T_outT);
        phi_42_ = (_e37 >= bitcast<u32>(vec2<i32>(_e38).y));
    }
    let _e44 = phi_42_;
    if _e44 {
        return;
    }
    let _e45 = gid;
    let _e47 = textureLoad(T_linT, bitcast<vec2<i32>>(_e45), 0i);
    L = _e47;
    let _e48 = L;
    y = dot(_e48.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e51 = y;
    lw = pow(clamp(((_e51 - 0.1f) / 0.9f), 0f, 1f), 0.8f);
    let _e56 = y;
    g = pow(clamp(((_e56 - 0.3f) / 0.7f), 0f, 1f), 1.5f);
    let _e61 = L;
    let _e63 = g;
    srcY = dot((_e61.xyz * _e63), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e66 = gid;
    let _e68 = L;
    let _e70 = lw;
    let _e71 = (_e68.xyz * _e70);
    let _e72 = srcY;
    textureStore(T_outT, bitcast<vec2<i32>>(_e66), vec4<f32>(_e71.x, _e71.y, _e71.z, _e72));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
