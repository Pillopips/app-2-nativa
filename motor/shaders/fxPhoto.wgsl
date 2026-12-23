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

@group(1) @binding(0)
var<storage> unnamed: BB0_;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_photoT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b: u32;
    var phi_126_: bool;

    let _e31 = (*v);
    b = bitcast<u32>(_e31);
    let _e33 = b;
    if ((_e33 & 2139095040u) != 2139095040u) {
        let _e36 = (*v);
        return _e36;
    }
    let _e37 = b;
    let _e39 = ((_e37 & 8388607u) == 0u);
    phi_126_ = _e39;
    if _e39 {
        let _e40 = b;
        phi_126_ = ((_e40 >> u32(31i)) == 0u);
    }
    let _e45 = phi_126_;
    return select(0f, 1f, _e45);
}

fn fxClean_u0028_vf3_u003b(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e34 = (*c)[0u];
    param = _e34;
    let _e35 = fxClean1_u0028_f1_u003b((&param));
    let _e37 = (*c)[1u];
    param_1 = _e37;
    let _e38 = fxClean1_u0028_f1_u003b((&param_1));
    let _e40 = (*c)[2u];
    param_2 = _e40;
    let _e41 = fxClean1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e35, _e38, _e41);
}

fn fxPhotoUV_u0028_vf2_u003b(uvWork: ptr<function, vec2<f32>>) -> vec2<f32> {
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp: vec2<f32>;

    let _e33 = (*uvWork);
    let _e38 = unnamed.B_U.outW;
    let _e41 = unnamed.B_U.outH;
    dP = ((_e33 - vec2(0.5f)) * vec2<f32>(_e38, _e41));
    let _e44 = dP;
    let _e47 = unnamed.B_U.offX;
    let _e50 = unnamed.B_U.offY;
    dd = (_e44 + vec2<f32>(_e47, _e50));
    let _e55 = unnamed.B_U.srcW;
    let _e58 = unnamed.B_U.srcH;
    let _e63 = unnamed.B_U.m0_;
    let _e65 = dd[0u];
    let _e69 = unnamed.B_U.m1_;
    let _e71 = dd[1u];
    let _e76 = unnamed.B_U.m2_;
    let _e78 = dd[0u];
    let _e82 = unnamed.B_U.m3_;
    let _e84 = dd[1u];
    sp = ((vec2<f32>(_e55, _e58) * 0.5f) + vec2<f32>(((_e63 * _e65) + (_e69 * _e71)), ((_e76 * _e78) + (_e82 * _e84))));
    let _e89 = sp;
    let _e92 = unnamed.B_U.srcW;
    let _e95 = unnamed.B_U.srcH;
    return (_e89 / vec2<f32>(_e92, _e95));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var c_1: vec3<f32>;
    var param_3: vec2<f32>;
    var param_4: vec3<f32>;
    var phi_177_: bool;

    let _e34 = gl_GlobalInvocationID_1;
    gid = _e34.xy;
    let _e37 = gid[0u];
    let _e38 = textureDimensions(T_outT);
    let _e42 = (_e37 >= bitcast<u32>(vec2<i32>(_e38).x));
    phi_177_ = _e42;
    if !(_e42) {
        let _e45 = gid[1u];
        let _e46 = textureDimensions(T_outT);
        phi_177_ = (_e45 >= bitcast<u32>(vec2<i32>(_e46).y));
    }
    let _e52 = phi_177_;
    if _e52 {
        return;
    }
    let _e53 = gid;
    let _e57 = textureDimensions(T_outT);
    let _e62 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e53) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e57).x)), f32(bitcast<u32>(vec2<i32>(_e62).y))));
    let _e69 = uv;
    param_3 = _e69;
    let _e70 = fxPhotoUV_u0028_vf2_u003b((&param_3));
    let _e74 = textureSampleLevel(T_photoT, fxLin, clamp(_e70, vec2(0f), vec2(1f)), 0f);
    param_4 = _e74.xyz;
    let _e76 = fxClean_u0028_vf3_u003b((&param_4));
    c_1 = clamp(_e76, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e78 = gid;
    let _e80 = c_1;
    textureStore(T_outT, bitcast<vec2<i32>>(_e78), vec4<f32>(_e80.x, _e80.y, _e80.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
