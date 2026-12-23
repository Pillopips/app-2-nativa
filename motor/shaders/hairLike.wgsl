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
@group(0) @binding(4)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_locT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(0)
var T_photoT: texture_2d<f32>;
@group(0) @binding(2)
var T_maskT: texture_2d<f32>;
@group(0) @binding(6)
var T_far2T: texture_2d<f32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(5)
var T_wallT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(3)
var T_farT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e71 = (*x);
    let _e72 = (*a);
    let _e74 = (*b);
    let _e75 = (*a);
    t = clamp(((_e71 - _e72) / (_e74 - _e75)), 0f, 1f);
    let _e79 = t;
    let _e80 = t;
    let _e82 = t;
    return ((_e79 * _e80) * (3f - (2f * _e82)));
}

fn fxLabF_u0028_f1_u003b(t_1: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e69 = (*t_1);
    if (_e69 > 0.008856f) {
        let _e71 = (*t_1);
        local = pow(_e71, 0.33333334f);
    } else {
        let _e73 = (*t_1);
        local = ((7.787f * _e73) + 0.13793103f);
    }
    let _e76 = local;
    return _e76;
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e70 = (*a_1);
    let _e71 = (*b_1);
    let _e72 = (*c);
    return select(_e70, _e71, _e72);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e69 = (*a_2);
    let _e70 = (*b_2);
    return (_e69 <= _e70);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e75 = (*c_1);
    lo = (_e75 / vec3(12.92f));
    let _e78 = (*c_1);
    hi = pow(((max(_e78, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e85 = (*c_1);
    param = _e85;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e86 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e87 = hi;
    param_2 = _e87;
    let _e88 = lo;
    param_3 = _e88;
    param_4 = _e86;
    let _e89 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e89;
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

    let _e81 = (*s);
    param_5 = clamp(_e81, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e83 = fxS2L_u0028_vf3_u003b((&param_5));
    l = _e83;
    let _e85 = l[0u];
    let _e88 = l[1u];
    let _e92 = l[2u];
    X = ((((0.412453f * _e85) + (0.35758f * _e88)) + (0.180423f * _e92)) / 0.950456f);
    let _e97 = l[0u];
    let _e100 = l[1u];
    let _e104 = l[2u];
    Y = (((0.212671f * _e97) + (0.71516f * _e100)) + (0.072169f * _e104));
    let _e108 = l[0u];
    let _e111 = l[1u];
    let _e115 = l[2u];
    Z = ((((0.019334f * _e108) + (0.119193f * _e111)) + (0.950227f * _e115)) / 1.088754f);
    let _e119 = X;
    param_6 = _e119;
    let _e120 = fxLabF_u0028_f1_u003b((&param_6));
    fx = _e120;
    let _e121 = Y;
    param_7 = _e121;
    let _e122 = fxLabF_u0028_f1_u003b((&param_7));
    fy = _e122;
    let _e123 = Z;
    param_8 = _e123;
    let _e124 = fxLabF_u0028_f1_u003b((&param_8));
    fz = _e124;
    let _e125 = Y;
    if (_e125 > 0.008856f) {
        let _e127 = fy;
        local_1 = ((116f * _e127) - 16f);
    } else {
        let _e130 = Y;
        local_1 = (903.3f * _e130);
    }
    let _e132 = local_1;
    L = _e132;
    let _e133 = L;
    let _e134 = fx;
    let _e135 = fy;
    let _e138 = fy;
    let _e139 = fz;
    return vec3<f32>(_e133, (500f * (_e134 - _e135)), (200f * (_e138 - _e139)));
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_3: u32;
    var phi_83_: bool;

    let _e69 = (*v);
    b_3 = bitcast<u32>(_e69);
    let _e71 = b_3;
    if ((_e71 & 2139095040u) != 2139095040u) {
        let _e74 = (*v);
        return _e74;
    }
    let _e75 = b_3;
    let _e77 = ((_e75 & 8388607u) == 0u);
    phi_83_ = _e77;
    if _e77 {
        let _e78 = b_3;
        phi_83_ = ((_e78 >> u32(31i)) == 0u);
    }
    let _e83 = phi_83_;
    return select(0f, 1f, _e83);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;

    let _e72 = (*c_2)[0u];
    param_9 = _e72;
    let _e73 = fxClean1_u0028_f1_u003b((&param_9));
    let _e75 = (*c_2)[1u];
    param_10 = _e75;
    let _e76 = fxClean1_u0028_f1_u003b((&param_10));
    let _e78 = (*c_2)[2u];
    param_11 = _e78;
    let _e79 = fxClean1_u0028_f1_u003b((&param_11));
    return vec3<f32>(_e73, _e76, _e79);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var loc: vec3<f32>;
    var d: vec3<f32>;
    var param_12: vec3<f32>;
    var param_13: vec3<f32>;
    var v_1: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var dl: f32;
    var local_2: f32;
    var dc: f32;
    var like: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var m: f32;
    var sure: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var phi_302_: bool;

    let _e92 = gl_GlobalInvocationID_1;
    gid = _e92.xy;
    let _e95 = gid[0u];
    let _e96 = textureDimensions(T_outT);
    let _e100 = (_e95 >= bitcast<u32>(vec2<i32>(_e96).x));
    phi_302_ = _e100;
    if !(_e100) {
        let _e103 = gid[1u];
        let _e104 = textureDimensions(T_outT);
        phi_302_ = (_e103 >= bitcast<u32>(vec2<i32>(_e104).y));
    }
    let _e110 = phi_302_;
    if _e110 {
        return;
    }
    let _e111 = gid;
    let _e115 = textureDimensions(T_outT);
    let _e120 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e111) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e115).x)), f32(bitcast<u32>(vec2<i32>(_e120).y))));
    let _e127 = uv;
    let _e128 = textureSampleLevel(T_locT, fxLin, _e127, 0f);
    loc = _e128.xyz;
    let _e130 = gid;
    let _e132 = textureLoad(T_photoT, bitcast<vec2<i32>>(_e130), 0i);
    param_12 = _e132.xyz;
    let _e134 = fxClean_u0028_vf3_u003b((&param_12));
    param_13 = _e134;
    let _e135 = fxRgb2Lab_u0028_vf3_u003b((&param_13));
    let _e136 = loc;
    d = (_e135 - _e136);
    let _e138 = loc;
    param_14 = 10f;
    param_15 = 32f;
    param_16 = length(_e138.yz);
    let _e141 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    v_1 = _e141;
    let _e143 = d[0u];
    let _e145 = d[0u];
    if (_e145 < 0f) {
        let _e147 = v_1;
        local_2 = (5f + (15f * _e147));
    } else {
        let _e150 = v_1;
        local_2 = (5f + (9f * _e150));
    }
    let _e153 = local_2;
    dl = (_e143 / _e153);
    let _e155 = d;
    let _e158 = v_1;
    dc = (length(_e155.yz) / (4f + (13f * _e158)));
    let _e162 = dl;
    let _e163 = dl;
    let _e165 = dc;
    let _e166 = dc;
    param_17 = 0.7f;
    param_18 = 1.25f;
    param_19 = sqrt(((_e162 * _e163) + (_e165 * _e166)));
    let _e170 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
    like = (1f - _e170);
    let _e172 = gid;
    let _e174 = textureLoad(T_maskT, bitcast<vec2<i32>>(_e172), 0i);
    m = _e174.x;
    let _e176 = like;
    let _e177 = m;
    let _e179 = v_1;
    let _e181 = uv;
    let _e182 = textureSampleLevel(T_far2T, fxLin, _e181, 0f);
    param_20 = 0.9f;
    param_21 = 0.995f;
    param_22 = _e182.x;
    let _e184 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
    let _e189 = unnamed.B_U.hair;
    sure = ((((_e176 * _e177) * _e179) * (1f - _e184)) * _e189);
    let _e191 = gid;
    let _e193 = like;
    let _e194 = m;
    let _e195 = sure;
    textureStore(T_outT, bitcast<vec2<i32>>(_e191), vec4<f32>(_e193, _e194, _e195, 1f));
    let _e197 = gid;
    let _e199 = like;
    let _e200 = m;
    let _e202 = uv;
    let _e203 = textureSampleLevel(T_farT, fxLin, _e202, 0f);
    param_23 = 0.88f;
    param_24 = 0.99f;
    param_25 = _e203.x;
    let _e205 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
    let _e210 = unnamed.B_U.hair;
    textureStore(T_wallT, bitcast<vec2<i32>>(_e197), vec4((((_e199 * _e200) * (1f - _e205)) * _e210)));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
