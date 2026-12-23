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
@group(0) @binding(3)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_workT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(1)
var T_locT: texture_2d<f32>;
@group(0) @binding(2)
var T_reachT: texture_2d<f32>;
@group(0) @binding(4)
var T_goneT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e66 = (*x);
    let _e67 = (*a);
    let _e69 = (*b);
    let _e70 = (*a);
    t = clamp(((_e66 - _e67) / (_e69 - _e70)), 0f, 1f);
    let _e74 = t;
    let _e75 = t;
    let _e77 = t;
    return ((_e74 * _e75) * (3f - (2f * _e77)));
}

fn fxLabF_u0028_f1_u003b(t_1: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e64 = (*t_1);
    if (_e64 > 0.008856f) {
        let _e66 = (*t_1);
        local = pow(_e66, 0.33333334f);
    } else {
        let _e68 = (*t_1);
        local = ((7.787f * _e68) + 0.13793103f);
    }
    let _e71 = local;
    return _e71;
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e65 = (*a_1);
    let _e66 = (*b_1);
    let _e67 = (*c);
    return select(_e65, _e66, _e67);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e64 = (*a_2);
    let _e65 = (*b_2);
    return (_e64 <= _e65);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e70 = (*c_1);
    lo = (_e70 / vec3(12.92f));
    let _e73 = (*c_1);
    hi = pow(((max(_e73, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e80 = (*c_1);
    param = _e80;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e81 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e82 = hi;
    param_2 = _e82;
    let _e83 = lo;
    param_3 = _e83;
    param_4 = _e81;
    let _e84 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e84;
}

fn fxRgb2Lab_u0028_vf3_u003b(s: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l: vec3<f32>;
    var param_5: vec3<f32>;
    var X: f32;
    var Y: f32;
    var Z: f32;
    var fx: f32;
    var param_6: f32;
    var fy: f32;
    var param_7: f32;
    var fz: f32;
    var param_8: f32;
    var L: f32;
    var local_1: f32;

    let _e76 = (*s);
    param_5 = clamp(_e76, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e78 = fxS2L_u0028_vf3_u003b((&param_5));
    l = _e78;
    let _e80 = l[0u];
    let _e83 = l[1u];
    let _e87 = l[2u];
    X = ((((0.412453f * _e80) + (0.35758f * _e83)) + (0.180423f * _e87)) / 0.950456f);
    let _e92 = l[0u];
    let _e95 = l[1u];
    let _e99 = l[2u];
    Y = (((0.212671f * _e92) + (0.71516f * _e95)) + (0.072169f * _e99));
    let _e103 = l[0u];
    let _e106 = l[1u];
    let _e110 = l[2u];
    Z = ((((0.019334f * _e103) + (0.119193f * _e106)) + (0.950227f * _e110)) / 1.088754f);
    let _e114 = X;
    param_6 = _e114;
    let _e115 = fxLabF_u0028_f1_u003b((&param_6));
    fx = _e115;
    let _e116 = Y;
    param_7 = _e116;
    let _e117 = fxLabF_u0028_f1_u003b((&param_7));
    fy = _e117;
    let _e118 = Z;
    param_8 = _e118;
    let _e119 = fxLabF_u0028_f1_u003b((&param_8));
    fz = _e119;
    let _e120 = Y;
    if (_e120 > 0.008856f) {
        let _e122 = fy;
        local_1 = ((116f * _e122) - 16f);
    } else {
        let _e125 = Y;
        local_1 = (903.3f * _e125);
    }
    let _e127 = local_1;
    L = _e127;
    let _e128 = L;
    let _e129 = fx;
    let _e130 = fy;
    let _e133 = fy;
    let _e134 = fz;
    return vec3<f32>(_e128, (500f * (_e129 - _e130)), (200f * (_e133 - _e134)));
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_3: u32;
    var phi_83_: bool;

    let _e64 = (*v);
    b_3 = bitcast<u32>(_e64);
    let _e66 = b_3;
    if ((_e66 & 2139095040u) != 2139095040u) {
        let _e69 = (*v);
        return _e69;
    }
    let _e70 = b_3;
    let _e72 = ((_e70 & 8388607u) == 0u);
    phi_83_ = _e72;
    if _e72 {
        let _e73 = b_3;
        phi_83_ = ((_e73 >> u32(31i)) == 0u);
    }
    let _e78 = phi_83_;
    return select(0f, 1f, _e78);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;

    let _e67 = (*c_2)[0u];
    param_9 = _e67;
    let _e68 = fxClean1_u0028_f1_u003b((&param_9));
    let _e70 = (*c_2)[1u];
    param_10 = _e70;
    let _e71 = fxClean1_u0028_f1_u003b((&param_10));
    let _e73 = (*c_2)[2u];
    param_11 = _e73;
    let _e74 = fxClean1_u0028_f1_u003b((&param_11));
    return vec3<f32>(_e68, _e71, _e74);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var f: vec3<f32>;
    var param_12: vec3<f32>;
    var param_13: vec3<f32>;
    var loc: vec4<f32>;
    var rt: f32;
    var df: vec3<f32>;
    var dist: f32;
    var a_3: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var phi_302_: bool;

    let _e84 = gl_GlobalInvocationID_1;
    gid = _e84.xy;
    let _e87 = gid[0u];
    let _e88 = textureDimensions(T_outT);
    let _e92 = (_e87 >= bitcast<u32>(vec2<i32>(_e88).x));
    phi_302_ = _e92;
    if !(_e92) {
        let _e95 = gid[1u];
        let _e96 = textureDimensions(T_outT);
        phi_302_ = (_e95 >= bitcast<u32>(vec2<i32>(_e96).y));
    }
    let _e102 = phi_302_;
    if _e102 {
        return;
    }
    let _e103 = gid;
    let _e107 = textureDimensions(T_outT);
    let _e112 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e103) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e107).x)), f32(bitcast<u32>(vec2<i32>(_e112).y))));
    let _e119 = uv;
    let _e120 = textureSampleLevel(T_workT, fxLin, _e119, 0f);
    param_12 = _e120.xyz;
    let _e122 = fxClean_u0028_vf3_u003b((&param_12));
    param_13 = _e122;
    let _e123 = fxRgb2Lab_u0028_vf3_u003b((&param_13));
    f = _e123;
    let _e126 = unnamed.B_U.skyOn;
    if (_e126 < 0.5f) {
        let _e128 = gid;
        let _e131 = f[0u];
        textureStore(T_outT, bitcast<vec2<i32>>(_e128), vec4<f32>(0f, 0f, _e131, 0f));
        return;
    }
    let _e133 = uv;
    let _e134 = textureSampleLevel(T_locT, fxLin, _e133, 0f);
    loc = _e134;
    let _e136 = f[0u];
    let _e138 = loc[0u];
    rt = (_e136 / max(_e138, 4f));
    let _e141 = f;
    let _e142 = loc;
    df = (_e141 - _e142.xyz);
    let _e146 = df[0u];
    let _e148 = df[0u];
    let _e151 = df[1u];
    let _e153 = df[1u];
    let _e156 = df[2u];
    let _e158 = df[2u];
    dist = sqrt(((_e146 * _e148) + (0.5f * ((_e151 * _e153) + (_e156 * _e158)))));
    let _e165 = loc[3u];
    param_14 = 0.45f;
    param_15 = 0.68f;
    let _e166 = rt;
    param_16 = _e166;
    let _e167 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    param_17 = 13f;
    param_18 = 24f;
    let _e169 = dist;
    param_19 = _e169;
    let _e170 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
    param_20 = 0.6f;
    param_21 = 0.8f;
    let _e172 = rt;
    param_22 = _e172;
    let _e173 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
    let _e175 = uv;
    let _e176 = textureSampleLevel(T_reachT, fxLin, _e175, 0f);
    a_3 = max((_e165 * _e167), (((1f - _e170) * _e173) * _e176.x));
    let _e180 = a_3;
    let _e181 = uv;
    let _e182 = textureSampleLevel(T_goneT, fxLin, _e181, 0f);
    param_23 = 0f;
    param_24 = 0.02f;
    let _e186 = unnamed.B_U.hair;
    param_25 = _e186;
    let _e187 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
    a_3 = clamp(max(_e180, (_e182.x * _e187)), 0f, 1f);
    let _e191 = gid;
    let _e193 = a_3;
    let _e195 = f[0u];
    textureStore(T_outT, bitcast<vec2<i32>>(_e191), vec4<f32>(_e193, 0f, _e195, 0f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
