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

struct Tablas {
    D2_WARM: array<array<vec3<f32>, 18>, 6>,
    D2_COOL: array<array<vec3<f32>, 18>, 6>,
    D2_BLK: array<vec3<f32>, 6>,
    D2_H1_: array<vec3<f32>, 6>,
    D2_H2_: array<vec3<f32>, 6>,
    D2_H3_: array<vec3<f32>, 6>,
    D2_SL: array<vec3<f32>, 6>,
    D2_L: array<f32, 18>,
}

@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(6)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(1) @binding(15)
var<storage> unnamed_1: Tablas;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(7)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_aT: texture_2d<f32>;
@group(0) @binding(1)
var T_bT: texture_2d<f32>;
@group(0) @binding(2)
var T_n1T: texture_2d<f32>;
@group(0) @binding(3)
var T_n2T: texture_2d<f32>;
@group(0) @binding(4)
var T_n3T: texture_2d<f32>;
@group(0) @binding(5)
var T_nearT: texture_2d<f32>;

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b: u32;
    var phi_424_: bool;

    let _e105 = (*v);
    b = bitcast<u32>(_e105);
    let _e107 = b;
    if ((_e107 & 2139095040u) != 2139095040u) {
        let _e110 = (*v);
        return _e110;
    }
    let _e111 = b;
    let _e113 = ((_e111 & 8388607u) == 0u);
    phi_424_ = _e113;
    if _e113 {
        let _e114 = b;
        phi_424_ = ((_e114 >> u32(31i)) == 0u);
    }
    let _e119 = phi_424_;
    return select(0f, 1f, _e119);
}

fn fxClean_u0028_vf3_u003b(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e108 = (*c)[0u];
    param = _e108;
    let _e109 = fxClean1_u0028_f1_u003b((&param));
    let _e111 = (*c)[1u];
    param_1 = _e111;
    let _e112 = fxClean1_u0028_f1_u003b((&param_1));
    let _e114 = (*c)[2u];
    param_2 = _e114;
    let _e115 = fxClean1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e109, _e112, _e115);
}

fn fxL2S1_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e105 = (*v_1);
    (*v_1) = max(_e105, 0f);
    let _e107 = (*v_1);
    if (_e107 <= 0.0031308f) {
        let _e109 = (*v_1);
        local = (_e109 * 12.92f);
    } else {
        let _e111 = (*v_1);
        local = ((1.055f * pow(_e111, 0.41666666f)) - 0.055f);
    }
    let _e115 = local;
    return _e115;
}

fn fxL2S_u0028_vf3_u003b(v_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;

    let _e108 = (*v_2)[0u];
    param_3 = _e108;
    let _e109 = fxL2S1_u0028_f1_u003b((&param_3));
    let _e111 = (*v_2)[1u];
    param_4 = _e111;
    let _e112 = fxL2S1_u0028_f1_u003b((&param_4));
    let _e114 = (*v_2)[2u];
    param_5 = _e114;
    let _e115 = fxL2S1_u0028_f1_u003b((&param_5));
    return vec3<f32>(_e109, _e112, _e115);
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c_1: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e106 = (*a);
    let _e107 = (*b_1);
    let _e108 = (*c_1);
    return select(_e106, _e107, _e108);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e105 = (*a_1);
    let _e106 = (*b_2);
    return (_e105 <= _e106);
}

fn fxS2L_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var param_9: vec3<f32>;
    var param_10: vec3<bool>;

    let _e111 = (*c_2);
    lo = (_e111 / vec3(12.92f));
    let _e114 = (*c_2);
    hi = pow(((max(_e114, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e121 = (*c_2);
    param_6 = _e121;
    param_7 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e122 = c_le_u0028_vf3_u003b_vf3_u003b((&param_6), (&param_7));
    let _e123 = hi;
    param_8 = _e123;
    let _e124 = lo;
    param_9 = _e124;
    param_10 = _e122;
    let _e125 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_8), (&param_9), (&param_10));
    return _e125;
}

fn d2Ramp_1_u0028_f1_u003b_i1_u003b(L: ptr<function, f32>, _ix_t: ptr<function, i32>) -> vec3<f32> {
    var i: i32;

    let _e106 = (*L);
    let _e109 = unnamed_1.D2_L[0i];
    if (_e106 <= _e109) {
        let _e111 = (*_ix_t);
        let _e115 = unnamed_1.D2_WARM[_e111][0i];
        return _e115;
    }
    i = 1i;
    loop {
        let _e116 = i;
        if (_e116 < 18i) {
            let _e118 = (*L);
            let _e119 = i;
            let _e122 = unnamed_1.D2_L[_e119];
            if (_e118 <= _e122) {
                let _e124 = (*_ix_t);
                let _e125 = i;
                let _e130 = unnamed_1.D2_WARM[_e124][(_e125 - 1i)];
                let _e131 = (*_ix_t);
                let _e132 = i;
                let _e136 = unnamed_1.D2_WARM[_e131][_e132];
                let _e137 = (*L);
                let _e138 = i;
                let _e142 = unnamed_1.D2_L[(_e138 - 1i)];
                let _e144 = i;
                let _e147 = unnamed_1.D2_L[_e144];
                let _e148 = i;
                let _e152 = unnamed_1.D2_L[(_e148 - 1i)];
                return mix(_e130, _e136, vec3(((_e137 - _e142) / (_e147 - _e152))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e157 = i;
            i = (_e157 + 1i);
        }
    }
    let _e159 = (*_ix_t);
    let _e163 = unnamed_1.D2_WARM[_e159][17i];
    return _e163;
}

fn d2Ramp_u0028_f1_u003b_i1_u003b(L_1: ptr<function, f32>, _ix_t_1: ptr<function, i32>) -> vec3<f32> {
    var i_1: i32;

    let _e106 = (*L_1);
    let _e109 = unnamed_1.D2_L[0i];
    if (_e106 <= _e109) {
        let _e111 = (*_ix_t_1);
        let _e115 = unnamed_1.D2_COOL[_e111][0i];
        return _e115;
    }
    i_1 = 1i;
    loop {
        let _e116 = i_1;
        if (_e116 < 18i) {
            let _e118 = (*L_1);
            let _e119 = i_1;
            let _e122 = unnamed_1.D2_L[_e119];
            if (_e118 <= _e122) {
                let _e124 = (*_ix_t_1);
                let _e125 = i_1;
                let _e130 = unnamed_1.D2_COOL[_e124][(_e125 - 1i)];
                let _e131 = (*_ix_t_1);
                let _e132 = i_1;
                let _e136 = unnamed_1.D2_COOL[_e131][_e132];
                let _e137 = (*L_1);
                let _e138 = i_1;
                let _e142 = unnamed_1.D2_L[(_e138 - 1i)];
                let _e144 = i_1;
                let _e147 = unnamed_1.D2_L[_e144];
                let _e148 = i_1;
                let _e152 = unnamed_1.D2_L[(_e148 - 1i)];
                return mix(_e130, _e136, vec3(((_e137 - _e142) / (_e147 - _e152))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e157 = i_1;
            i_1 = (_e157 + 1i);
        }
    }
    let _e159 = (*_ix_t_1);
    let _e163 = unnamed_1.D2_COOL[_e159][17i];
    return _e163;
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s: f32;
    var j: i32;
    var i_2: i32;
    var w: f32;
    var local_1: f32;

    let _e113 = unnamed.B_U.hasMask;
    if (_e113 < 0.5f) {
        return 0f;
    }
    let _e115 = (*r);
    let _e116 = (*r);
    let _e119 = unnamed.B_U.workW;
    let _e123 = unnamed.B_U.workH;
    d = vec2<f32>(_e115, ((_e116 * _e119) / _e123));
    s = 0f;
    j = -1i;
    loop {
        let _e126 = j;
        if (_e126 <= 1i) {
            i_2 = -1i;
            loop {
                let _e128 = i_2;
                if (_e128 <= 1i) {
                    let _e130 = i_2;
                    let _e132 = j;
                    if ((_e130 == 0i) && (_e132 == 0i)) {
                        local_1 = 0.2f;
                    } else {
                        let _e135 = i_2;
                        let _e137 = j;
                        local_1 = select(0.075f, 0.125f, ((_e135 == 0i) || (_e137 == 0i)));
                    }
                    let _e141 = local_1;
                    w = _e141;
                    let _e142 = w;
                    let _e143 = (*uv);
                    let _e144 = i_2;
                    let _e146 = j;
                    let _e149 = d;
                    let _e152 = textureSampleLevel(T_maskT, fxLin, (_e143 + (vec2<f32>(f32(_e144), f32(_e146)) * _e149)), 0f);
                    let _e155 = s;
                    s = (_e155 + (_e142 * _e152.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e157 = i_2;
                    i_2 = (_e157 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e159 = j;
            j = (_e159 + 1i);
        }
    }
    let _e161 = s;
    return clamp(_e161, 0f, 1f);
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_2: ptr<function, f32>, b_3: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e107 = (*x);
    let _e108 = (*a_2);
    let _e110 = (*b_3);
    let _e111 = (*a_2);
    t = clamp(((_e107 - _e108) / (_e110 - _e111)), 0f, 1f);
    let _e115 = t;
    let _e116 = t;
    let _e118 = t;
    return ((_e115 * _e116) * (3f - (2f * _e118)));
}

fn main_1() {
    var gid: vec2<u32>;
    var p: i32;
    var uv_1: vec2<f32>;
    var a_3: vec4<f32>;
    var b_4: vec4<f32>;
    var n1_: vec2<f32>;
    var n2_: vec2<f32>;
    var n3_: vec2<f32>;
    var q: vec2<f32>;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var sp: f32;
    var param_17: vec2<f32>;
    var param_18: f32;
    var lk: f32;
    var w_1: f32;
    var c_3: f32;
    var T: f32;
    var Lw: f32;
    var param_19: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var yc: f32;
    var Lc: f32;
    var local_2: f32;
    var rr: f32;
    var cool: vec3<f32>;
    var param_28: f32;
    var param_29: i32;
    var ly: f32;
    var t_1: f32;
    var air: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var red: vec3<f32>;
    var o: vec3<f32>;
    var param_33: f32;
    var param_34: i32;
    var m: f32;
    var kn: f32;
    var s_1: vec3<f32>;
    var param_35: vec3<f32>;
    var param_36: vec3<f32>;
    var param_37: vec3<f32>;
    var phi_472_: bool;

    let _e158 = gl_GlobalInvocationID_1;
    gid = _e158.xy;
    let _e161 = gid[0u];
    let _e162 = textureDimensions(T_outT);
    let _e166 = (_e161 >= bitcast<u32>(vec2<i32>(_e162).x));
    phi_472_ = _e166;
    if !(_e166) {
        let _e169 = gid[1u];
        let _e170 = textureDimensions(T_outT);
        phi_472_ = (_e169 >= bitcast<u32>(vec2<i32>(_e170).y));
    }
    let _e176 = phi_472_;
    if _e176 {
        return;
    }
    let _e179 = unnamed.B_U.pal;
    p = clamp(i32((_e179 + 0.5f)), 0i, 5i);
    let _e183 = gid;
    let _e187 = textureDimensions(T_outT);
    let _e192 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e183) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e187).x)), f32(bitcast<u32>(vec2<i32>(_e192).y))));
    let _e199 = uv_1;
    let _e200 = textureSampleLevel(T_aT, fxLin, _e199, 0f);
    a_3 = _e200;
    let _e201 = uv_1;
    let _e202 = textureSampleLevel(T_bT, fxLin, _e201, 0f);
    b_4 = _e202;
    let _e203 = uv_1;
    let _e204 = textureSampleLevel(T_n1T, fxLin, _e203, 0f);
    n1_ = _e204.xy;
    let _e206 = uv_1;
    let _e207 = textureSampleLevel(T_n2T, fxLin, _e206, 0f);
    n2_ = _e207.xy;
    let _e209 = uv_1;
    let _e210 = textureSampleLevel(T_n3T, fxLin, _e209, 0f);
    n3_ = _e210.xy;
    let _e213 = a_3[0u];
    let _e215 = b_4[0u];
    param_11 = 0.3f;
    param_12 = 1.5f;
    let _e217 = b_4[0u];
    param_13 = _e217;
    let _e218 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
    let _e221 = a_3[1u];
    let _e223 = b_4[1u];
    param_14 = 0.45f;
    param_15 = 1.1f;
    let _e225 = b_4[1u];
    param_16 = _e225;
    let _e226 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    q = vec2<f32>(mix(_e213, _e215, _e218), mix(_e221, _e223, _e226));
    let _e229 = uv_1;
    param_17 = _e229;
    param_18 = 0.004f;
    let _e230 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param_17), (&param_18));
    let _e233 = unnamed.B_U.sharp;
    sp = (_e230 * _e233);
    let _e235 = sp;
    lk = (1f - (0.7f * _e235));
    let _e238 = sp;
    if (_e238 > 0.001f) {
        let _e240 = q;
        let _e241 = uv_1;
        let _e242 = textureSampleLevel(T_nearT, fxLin, _e241, 0f);
        let _e244 = sp;
        q = mix(_e240, _e242.xy, vec2(_e244));
    }
    let _e248 = q[0u];
    let _e250 = q[0u];
    w_1 = (_e248 * _e250);
    let _e253 = q[1u];
    let _e255 = q[1u];
    c_3 = (_e253 * _e255);
    let _e257 = w_1;
    let _e258 = lk;
    let _e260 = n1_[0u];
    let _e263 = n2_[0u];
    T = (_e257 + (_e258 * ((0.15f * _e260) + (0.035f * _e263))));
    let _e268 = p;
    let _e272 = unnamed_1.D2_SL[_e268][0u];
    let _e273 = p;
    let _e277 = unnamed_1.D2_SL[_e273][1u];
    let _e278 = T;
    Lw = (_e272 + (_e277 * log2(max(_e278, 0.0001f))));
    let _e283 = Lw;
    Lw = (6f * log((1f + exp(clamp((_e283 / 6f), -30f, 30f)))));
    let _e290 = Lw;
    let _e291 = p;
    let _e295 = unnamed_1.D2_SL[_e291][2u];
    let _e297 = a_3[2u];
    let _e299 = a_3[3u];
    param_19 = 44f;
    param_20 = 72f;
    let _e303 = Lw;
    param_21 = _e303;
    let _e304 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_19), (&param_20), (&param_21));
    Lw = min((_e290 + ((_e295 * (_e297 / max(_e299, 0.001f))) * _e304)), 91f);
    param_22 = 0.03f;
    param_23 = 0.4f;
    let _e308 = T;
    param_24 = _e308;
    let _e309 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_22), (&param_23), (&param_24));
    param_25 = 0.4f;
    param_26 = 1.6f;
    let _e312 = T;
    param_27 = _e312;
    let _e313 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
    let _e316 = c_3;
    c_3 = (_e316 * ((1f - (0.42f * _e309)) - (0.45f * _e313)));
    let _e318 = c_3;
    yc = (0.4f * pow(max(_e318, 0.000001f), 1.2f));
    let _e322 = yc;
    if (_e322 > 0.008856f) {
        let _e324 = yc;
        local_2 = ((116f * pow(_e324, 0.33333334f)) - 16f);
    } else {
        let _e328 = yc;
        local_2 = (903.3f * _e328);
    }
    let _e330 = local_2;
    Lc = _e330;
    let _e331 = uv_1;
    rr = (length(((_e331 - vec2(0.5f)) * 2f)) / 1.414f);
    let _e337 = Lc;
    let _e339 = rr;
    Lc = (min(_e337, 80f) * (1f - (0.34f * pow(clamp((_e339 - 0.2f), 0f, 1f), 1.4f))));
    let _e346 = p;
    let _e347 = Lc;
    param_28 = _e347;
    param_29 = _e346;
    let _e348 = d2Ramp_u0028_f1_u003b_i1_u003b((&param_28), (&param_29));
    cool = _e348;
    let _e349 = cool;
    ly = dot(_e349, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e352 = b_4[2u];
    let _e354 = b_4[3u];
    t_1 = clamp(((_e352 / max(_e354, 0.001f)) * 2.2f), -0.45f, 0.6f);
    let _e359 = cool;
    let _e360 = t_1;
    let _e361 = ly;
    cool = max((_e359 + (vec3<f32>(0.55f, -0.2f, 0.02f) * ((_e360 * _e361) * 1.1f))), vec3<f32>(0f, 0f, 0f));
    let _e367 = ly;
    let _e368 = cool;
    let _e372 = cool;
    cool = (_e372 * (_e367 / max(dot(_e368, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.00001f)));
    param_30 = 0.02f;
    param_31 = 0.25f;
    let _e375 = n1_[1u];
    param_32 = _e375;
    let _e376 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_30), (&param_31), (&param_32));
    air = (0.25f + (0.75f * _e376));
    let _e379 = lk;
    let _e381 = n1_[0u];
    let _e383 = p;
    let _e386 = unnamed_1.D2_H1_[_e383];
    let _e389 = n2_[0u];
    let _e391 = p;
    let _e394 = unnamed_1.D2_H2_[_e391];
    let _e398 = n3_[0u];
    let _e400 = air;
    let _e402 = p;
    let _e405 = unnamed_1.D2_H3_[_e402];
    red = ((((_e386 * (0.05f * _e381)) + (_e394 * (0.085f * _e389))) + (_e405 * ((0.22f * _e398) * _e400))) * _e379);
    let _e409 = cool;
    let _e410 = p;
    let _e411 = Lw;
    param_33 = _e411;
    param_34 = _e410;
    let _e412 = d2Ramp_1_u0028_f1_u003b_i1_u003b((&param_33), (&param_34));
    let _e414 = red;
    o = max(((_e409 + _e412) + _e414), vec3<f32>(0f, 0f, 0f));
    let _e418 = o[0u];
    let _e420 = o[1u];
    let _e422 = o[2u];
    m = max(_e418, max(_e420, _e422));
    kn = 0.5f;
    let _e425 = m;
    let _e426 = kn;
    if (_e425 > _e426) {
        let _e428 = kn;
        let _e429 = kn;
        let _e431 = m;
        let _e432 = kn;
        let _e434 = kn;
        let _e442 = m;
        let _e444 = o;
        o = (_e444 * ((_e428 + ((1f - _e429) * tanh(min((((_e431 - _e432) / (1f - _e434)) / 1.7f), 9f)))) / _e442));
    }
    let _e446 = o;
    let _e447 = p;
    let _e450 = unnamed_1.D2_BLK[_e447];
    param_35 = _e450;
    let _e451 = fxS2L_u0028_vf3_u003b((&param_35));
    param_36 = (_e446 + _e451);
    let _e453 = fxL2S_u0028_vf3_u003b((&param_36));
    s_1 = _e453;
    let _e454 = gid;
    let _e456 = s_1;
    param_37 = _e456;
    let _e457 = fxClean_u0028_vf3_u003b((&param_37));
    let _e458 = clamp(_e457, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    textureStore(T_outT, bitcast<vec2<i32>>(_e454), vec4<f32>(_e458.x, _e458.y, _e458.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
