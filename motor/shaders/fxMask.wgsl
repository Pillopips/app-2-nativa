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
@group(0) @binding(0)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;

fn c_gt_u0028_vf2_u003b_f1_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, f32>) -> vec2<bool> {
    let _e26 = (*a);
    let _e27 = (*b);
    return (_e26 > vec2(_e27));
}

fn c_lt_u0028_vf2_u003b_f1_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, f32>) -> vec2<bool> {
    let _e26 = (*a_1);
    let _e27 = (*b_1);
    return (_e26 < vec2(_e27));
}

fn fxPhotoUV_u0028_vf2_u003b(uvWork: ptr<function, vec2<f32>>) -> vec2<f32> {
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp: vec2<f32>;

    let _e28 = (*uvWork);
    let _e33 = unnamed.B_U.outW;
    let _e36 = unnamed.B_U.outH;
    dP = ((_e28 - vec2(0.5f)) * vec2<f32>(_e33, _e36));
    let _e39 = dP;
    let _e42 = unnamed.B_U.offX;
    let _e45 = unnamed.B_U.offY;
    dd = (_e39 + vec2<f32>(_e42, _e45));
    let _e50 = unnamed.B_U.srcW;
    let _e53 = unnamed.B_U.srcH;
    let _e58 = unnamed.B_U.m0_;
    let _e60 = dd[0u];
    let _e64 = unnamed.B_U.m1_;
    let _e66 = dd[1u];
    let _e71 = unnamed.B_U.m2_;
    let _e73 = dd[0u];
    let _e77 = unnamed.B_U.m3_;
    let _e79 = dd[1u];
    sp = ((vec2<f32>(_e50, _e53) * 0.5f) + vec2<f32>(((_e58 * _e60) + (_e64 * _e66)), ((_e71 * _e73) + (_e77 * _e79))));
    let _e84 = sp;
    let _e87 = unnamed.B_U.srcW;
    let _e90 = unnamed.B_U.srcH;
    return (_e84 / vec2<f32>(_e87, _e90));
}

fn fxPerson_u0028_vf2_u003b(uv: ptr<function, vec2<f32>>) -> f32 {
    var pu: vec2<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var phi_146_: bool;

    let _e33 = unnamed.B_U.hasMask;
    if (_e33 < 0.5f) {
        return 0f;
    }
    let _e35 = (*uv);
    param = _e35;
    let _e36 = fxPhotoUV_u0028_vf2_u003b((&param));
    pu = _e36;
    let _e37 = pu;
    param_1 = _e37;
    param_2 = 0f;
    let _e38 = c_lt_u0028_vf2_u003b_f1_u003b((&param_1), (&param_2));
    let _e39 = any(_e38);
    phi_146_ = _e39;
    if !(_e39) {
        let _e41 = pu;
        param_3 = _e41;
        param_4 = 1f;
        let _e42 = c_gt_u0028_vf2_u003b_f1_u003b((&param_3), (&param_4));
        phi_146_ = any(_e42);
    }
    let _e45 = phi_146_;
    if _e45 {
        return 0f;
    }
    let _e46 = pu;
    let _e47 = textureSampleLevel(T_maskT, fxLin, _e46, 0f);
    return clamp(_e47.x, 0f, 1f);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv_1: vec2<f32>;
    var param_5: vec2<f32>;
    var phi_197_: bool;

    let _e27 = gl_GlobalInvocationID_1;
    gid = _e27.xy;
    let _e30 = gid[0u];
    let _e31 = textureDimensions(T_outT);
    let _e35 = (_e30 >= bitcast<u32>(vec2<i32>(_e31).x));
    phi_197_ = _e35;
    if !(_e35) {
        let _e38 = gid[1u];
        let _e39 = textureDimensions(T_outT);
        phi_197_ = (_e38 >= bitcast<u32>(vec2<i32>(_e39).y));
    }
    let _e45 = phi_197_;
    if _e45 {
        return;
    }
    let _e46 = gid;
    let _e50 = textureDimensions(T_outT);
    let _e55 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e46) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e50).x)), f32(bitcast<u32>(vec2<i32>(_e55).y))));
    let _e62 = gid;
    let _e64 = uv_1;
    param_5 = _e64;
    let _e65 = fxPerson_u0028_vf2_u003b((&param_5));
    textureStore(T_outT, bitcast<vec2<i32>>(_e62), vec4(_e65));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
