var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_photoT: texture_2d<f32>;
@group(0) @binding(0)
var T_maskT: texture_2d<f32>;

fn main_1() {
    var gid: vec2<u32>;
    var I: f32;
    var p: f32;
    var phi_42_: bool;

    let _e16 = gl_GlobalInvocationID_1;
    gid = _e16.xy;
    let _e19 = gid[0u];
    let _e20 = textureDimensions(T_outT);
    let _e24 = (_e19 >= bitcast<u32>(vec2<i32>(_e20).x));
    phi_42_ = _e24;
    if !(_e24) {
        let _e27 = gid[1u];
        let _e28 = textureDimensions(T_outT);
        phi_42_ = (_e27 >= bitcast<u32>(vec2<i32>(_e28).y));
    }
    let _e34 = phi_42_;
    if _e34 {
        return;
    }
    let _e35 = gid;
    let _e37 = textureLoad(T_photoT, bitcast<vec2<i32>>(_e35), 0i);
    I = dot(_e37.xyz, vec3<f32>(0.3f, 0.5f, 0.2f));
    let _e40 = gid;
    let _e42 = textureLoad(T_maskT, bitcast<vec2<i32>>(_e40), 0i);
    p = _e42.x;
    let _e44 = gid;
    let _e46 = I;
    let _e47 = p;
    let _e48 = I;
    let _e49 = p;
    let _e51 = I;
    let _e52 = I;
    textureStore(T_outT, bitcast<vec2<i32>>(_e44), vec4<f32>(_e46, _e47, (_e48 * _e49), (_e51 * _e52)));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
