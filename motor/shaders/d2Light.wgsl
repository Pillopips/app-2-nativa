struct FXU {
    workW: f32,
    workH: f32,
    anchor: f32,
    lowKey: f32,
    strength: f32,
    sil: f32,
    hasMask: f32,
    m0_: f32,
    m1_: f32,
    m2_: f32,
    m3_: f32,
    offX: f32,
    offY: f32,
    outW: f32,
    outH: f32,
    srcW: f32,
    srcH: f32,
    pal: f32,
    yh: f32,
    skyOn: f32,
    ghostY0_: f32,
    ghostY1_: f32,
    hdrGain: f32,
    grainRef: f32,
    grainAmt: f32,
    vig: f32,
    ca: f32,
    kind: f32,
    dstW: f32,
    dstH: f32,
    blurAmt: f32,
    sharp: f32,
    ugAmt: f32,
    ugColor: f32,
    ugSh: f32,
    ugMid: f32,
    ugHi: f32,
    ugLod: f32,
    ugGain: f32,
    ugScale: f32,
    ugAmpL: f32,
    wbR: f32,
    wbG: f32,
    wbB: f32,
    warm0_: f32,
    lift: f32,
    hair: f32,
    sweep: f32,
}

struct BB0_ {
    B_U: FXU,
}

var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_inT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(1) @binding(0)
var<storage> unnamed: BB0_;

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e33 = (*a);
    let _e34 = (*b);
    let _e35 = (*c);
    return select(_e33, _e34, _e35);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e32 = (*a_1);
    let _e33 = (*b_1);
    return (_e32 <= _e33);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e38 = (*c_1);
    lo = (_e38 / vec3(12.92f));
    let _e41 = (*c_1);
    hi = pow(((max(_e41, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e48 = (*c_1);
    param = _e48;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e49 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e50 = hi;
    param_2 = _e50;
    let _e51 = lo;
    param_3 = _e51;
    param_4 = _e49;
    let _e52 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e52;
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_2: u32;
    var phi_71_: bool;

    let _e32 = (*v);
    b_2 = bitcast<u32>(_e32);
    let _e34 = b_2;
    if ((_e34 & 2139095040u) != 2139095040u) {
        let _e37 = (*v);
        return _e37;
    }
    let _e38 = b_2;
    let _e40 = ((_e38 & 8388607u) == 0u);
    phi_71_ = _e40;
    if _e40 {
        let _e41 = b_2;
        phi_71_ = ((_e41 >> u32(31i)) == 0u);
    }
    let _e46 = phi_71_;
    return select(0f, 1f, _e46);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;

    let _e35 = (*c_2)[0u];
    param_5 = _e35;
    let _e36 = fxClean1_u0028_f1_u003b((&param_5));
    let _e38 = (*c_2)[1u];
    param_6 = _e38;
    let _e39 = fxClean1_u0028_f1_u003b((&param_6));
    let _e41 = (*c_2)[2u];
    param_7 = _e41;
    let _e42 = fxClean1_u0028_f1_u003b((&param_7));
    return vec3<f32>(_e36, _e39, _e42);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var c_3: vec3<f32>;
    var param_8: vec3<f32>;
    var param_9: vec3<f32>;
    var phi_155_: bool;

    let _e35 = gl_GlobalInvocationID_1;
    gid = _e35.xy;
    let _e38 = gid[0u];
    let _e39 = textureDimensions(T_outT);
    let _e43 = (_e38 >= bitcast<u32>(vec2<i32>(_e39).x));
    phi_155_ = _e43;
    if !(_e43) {
        let _e46 = gid[1u];
        let _e47 = textureDimensions(T_outT);
        phi_155_ = (_e46 >= bitcast<u32>(vec2<i32>(_e47).y));
    }
    let _e53 = phi_155_;
    if _e53 {
        return;
    }
    let _e54 = gid;
    let _e58 = textureDimensions(T_outT);
    let _e63 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e54) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e58).x)), f32(bitcast<u32>(vec2<i32>(_e63).y))));
    let _e70 = uv;
    let _e71 = textureSampleLevel(T_inT, fxLin, _e70, 0f);
    param_8 = _e71.xyz;
    let _e73 = fxClean_u0028_vf3_u003b((&param_8));
    c_3 = clamp(_e73, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e75 = gid;
    let _e77 = c_3;
    param_9 = _e77;
    let _e78 = fxS2L_u0028_vf3_u003b((&param_9));
    let _e81 = unnamed.B_U.anchor;
    let _e85 = unnamed.B_U.wbR;
    let _e88 = unnamed.B_U.wbG;
    let _e91 = unnamed.B_U.wbB;
    let _e93 = ((_e78 * _e81) * vec3<f32>(_e85, _e88, _e91));
    textureStore(T_outT, bitcast<vec2<i32>>(_e75), vec4<f32>(_e93.x, _e93.y, _e93.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
