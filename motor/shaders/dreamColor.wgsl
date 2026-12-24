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
    PAL_HI: array<vec3<f32>, 6>,
    PAL_FL: array<vec3<f32>, 6>,
    PAL_HIN: array<f32, 10>,
    PAL_HOUT: array<array<f32, 10>, 6>,
    PAL_TA: array<array<f32, 7>, 6>,
    PAL_TB: array<array<f32, 7>, 6>,
    TERM_V: array<f32, 7>,
    TERM_H: array<f32, 7>,
    DZ_HIN: array<f32, 10>,
    DZ_TL: array<f32, 7>,
}

@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(1) @binding(15)
var<storage> unnamed_1: Tablas;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_sT: texture_2d<f32>;
@group(0) @binding(1)
var T_sbT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e112 = (*v);
    (*v) = max(_e112, 0f);
    let _e114 = (*v);
    if (_e114 <= 0.0031308f) {
        let _e116 = (*v);
        local = (_e116 * 12.92f);
    } else {
        let _e118 = (*v);
        local = ((1.055f * pow(_e118, 0.41666666f)) - 0.055f);
    }
    let _e122 = local;
    return _e122;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e115 = (*v_1)[0u];
    param = _e115;
    let _e116 = fxL2S1_u0028_f1_u003b((&param));
    let _e118 = (*v_1)[1u];
    param_1 = _e118;
    let _e119 = fxL2S1_u0028_f1_u003b((&param_1));
    let _e121 = (*v_1)[2u];
    param_2 = _e121;
    let _e122 = fxL2S1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e116, _e119, _e122);
}

fn fxLabFi_u0028_f1_u003b(t: ptr<function, f32>) -> f32 {
    var local_1: f32;

    let _e112 = (*t);
    if (_e112 > 0.206893f) {
        let _e114 = (*t);
        let _e115 = (*t);
        let _e117 = (*t);
        local_1 = ((_e114 * _e115) * _e117);
    } else {
        let _e119 = (*t);
        local_1 = ((_e119 - 0.13793103f) / 7.787f);
    }
    let _e122 = local_1;
    return _e122;
}

fn fxLab2Rgb_u0028_vf3_u003b(lab: ptr<function, vec3<f32>>) -> vec3<f32> {
    var fy: f32;
    var fx: f32;
    var fz: f32;
    var X: f32;
    var param_3: f32;
    var Y: f32;
    var local_2: f32;
    var Z: f32;
    var param_4: f32;
    var l: vec3<f32>;
    var param_5: vec3<f32>;

    let _e123 = (*lab)[0u];
    fy = ((_e123 + 16f) / 116f);
    let _e126 = fy;
    let _e128 = (*lab)[1u];
    fx = (_e126 + (_e128 / 500f));
    let _e131 = fy;
    let _e133 = (*lab)[2u];
    fz = (_e131 - (_e133 / 200f));
    let _e136 = fx;
    param_3 = _e136;
    let _e137 = fxLabFi_u0028_f1_u003b((&param_3));
    X = (_e137 * 0.950456f);
    let _e140 = (*lab)[0u];
    if (_e140 > 7.9996f) {
        let _e142 = fy;
        let _e143 = fy;
        let _e145 = fy;
        local_2 = ((_e142 * _e143) * _e145);
    } else {
        let _e148 = (*lab)[0u];
        local_2 = (_e148 / 903.3f);
    }
    let _e150 = local_2;
    Y = _e150;
    let _e151 = fz;
    param_4 = _e151;
    let _e152 = fxLabFi_u0028_f1_u003b((&param_4));
    Z = (_e152 * 1.088754f);
    let _e154 = X;
    let _e156 = Y;
    let _e159 = Z;
    let _e162 = X;
    let _e164 = Y;
    let _e167 = Z;
    let _e170 = X;
    let _e172 = Y;
    let _e175 = Z;
    l = vec3<f32>((((3.240479f * _e154) - (1.53715f * _e156)) - (0.498535f * _e159)), (((-0.969256f * _e162) + (1.875992f * _e164)) + (0.041556f * _e167)), (((0.055648f * _e170) - (0.204043f * _e172)) + (1.057311f * _e175)));
    let _e179 = l;
    param_5 = _e179;
    let _e180 = fxL2S_u0028_vf3_u003b((&param_5));
    return clamp(_e180, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn fxInterp_4_u0028_f1_u003b_i1_u003b_i1_u003b(x: ptr<function, f32>, _ix_ys: ptr<function, i32>, n: ptr<function, i32>) -> f32 {
    var i: i32;
    var t_1: f32;

    let _e115 = (*x);
    let _e118 = unnamed_1.DZ_TL[0i];
    if (_e115 <= _e118) {
        let _e120 = (*_ix_ys);
        let _e124 = unnamed_1.PAL_TB[_e120][0i];
        return _e124;
    }
    i = 1i;
    loop {
        let _e125 = i;
        let _e126 = (*n);
        if (_e125 < _e126) {
            let _e128 = (*x);
            let _e129 = i;
            let _e132 = unnamed_1.DZ_TL[_e129];
            if (_e128 <= _e132) {
                let _e134 = (*x);
                let _e135 = i;
                let _e139 = unnamed_1.DZ_TL[(_e135 - 1i)];
                let _e141 = i;
                let _e144 = unnamed_1.DZ_TL[_e141];
                let _e145 = i;
                let _e149 = unnamed_1.DZ_TL[(_e145 - 1i)];
                t_1 = ((_e134 - _e139) / max((_e144 - _e149), 0.000001f));
                let _e153 = (*_ix_ys);
                let _e154 = i;
                let _e159 = unnamed_1.PAL_TB[_e153][(_e154 - 1i)];
                let _e160 = (*_ix_ys);
                let _e161 = i;
                let _e165 = unnamed_1.PAL_TB[_e160][_e161];
                let _e166 = t_1;
                return mix(_e159, _e165, _e166);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e168 = i;
            i = (_e168 + 1i);
        }
    }
    let _e170 = (*_ix_ys);
    let _e171 = (*n);
    let _e176 = unnamed_1.PAL_TB[_e170][(_e171 - 1i)];
    return _e176;
}

fn fxInterp_3_u0028_f1_u003b_i1_u003b_i1_u003b(x_1: ptr<function, f32>, _ix_ys_1: ptr<function, i32>, n_1: ptr<function, i32>) -> f32 {
    var i_1: i32;
    var t_2: f32;

    let _e115 = (*x_1);
    let _e118 = unnamed_1.DZ_TL[0i];
    if (_e115 <= _e118) {
        let _e120 = (*_ix_ys_1);
        let _e124 = unnamed_1.PAL_TA[_e120][0i];
        return _e124;
    }
    i_1 = 1i;
    loop {
        let _e125 = i_1;
        let _e126 = (*n_1);
        if (_e125 < _e126) {
            let _e128 = (*x_1);
            let _e129 = i_1;
            let _e132 = unnamed_1.DZ_TL[_e129];
            if (_e128 <= _e132) {
                let _e134 = (*x_1);
                let _e135 = i_1;
                let _e139 = unnamed_1.DZ_TL[(_e135 - 1i)];
                let _e141 = i_1;
                let _e144 = unnamed_1.DZ_TL[_e141];
                let _e145 = i_1;
                let _e149 = unnamed_1.DZ_TL[(_e145 - 1i)];
                t_2 = ((_e134 - _e139) / max((_e144 - _e149), 0.000001f));
                let _e153 = (*_ix_ys_1);
                let _e154 = i_1;
                let _e159 = unnamed_1.PAL_TA[_e153][(_e154 - 1i)];
                let _e160 = (*_ix_ys_1);
                let _e161 = i_1;
                let _e165 = unnamed_1.PAL_TA[_e160][_e161];
                let _e166 = t_2;
                return mix(_e159, _e165, _e166);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e168 = i_1;
            i_1 = (_e168 + 1i);
        }
    }
    let _e170 = (*_ix_ys_1);
    let _e171 = (*n_1);
    let _e176 = unnamed_1.PAL_TA[_e170][(_e171 - 1i)];
    return _e176;
}

fn fxLabF_u0028_f1_u003b(t_3: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e112 = (*t_3);
    if (_e112 > 0.008856f) {
        let _e114 = (*t_3);
        local_3 = pow(_e114, 0.33333334f);
    } else {
        let _e116 = (*t_3);
        local_3 = ((7.787f * _e116) + 0.13793103f);
    }
    let _e119 = local_3;
    return _e119;
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e113 = (*a);
    let _e114 = (*b);
    let _e115 = (*c);
    return select(_e113, _e114, _e115);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e112 = (*a_1);
    let _e113 = (*b_1);
    return (_e112 <= _e113);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var param_9: vec3<f32>;
    var param_10: vec3<bool>;

    let _e118 = (*c_1);
    lo = (_e118 / vec3(12.92f));
    let _e121 = (*c_1);
    hi = pow(((max(_e121, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e128 = (*c_1);
    param_6 = _e128;
    param_7 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e129 = c_le_u0028_vf3_u003b_vf3_u003b((&param_6), (&param_7));
    let _e130 = hi;
    param_8 = _e130;
    let _e131 = lo;
    param_9 = _e131;
    param_10 = _e129;
    let _e132 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_8), (&param_9), (&param_10));
    return _e132;
}

fn fxRgb2Lab_u0028_vf3_u003b(s: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_1: vec3<f32>;
    var param_11: vec3<f32>;
    var X_1: f32;
    var Y_1: f32;
    var Z_1: f32;
    var fx_1: f32;
    var param_12: f32;
    var fy_1: f32;
    var param_13: f32;
    var fz_1: f32;
    var param_14: f32;
    var L: f32;
    var local_4: f32;

    let _e124 = (*s);
    param_11 = clamp(_e124, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e126 = fxS2L_u0028_vf3_u003b((&param_11));
    l_1 = _e126;
    let _e128 = l_1[0u];
    let _e131 = l_1[1u];
    let _e135 = l_1[2u];
    X_1 = ((((0.412453f * _e128) + (0.35758f * _e131)) + (0.180423f * _e135)) / 0.950456f);
    let _e140 = l_1[0u];
    let _e143 = l_1[1u];
    let _e147 = l_1[2u];
    Y_1 = (((0.212671f * _e140) + (0.71516f * _e143)) + (0.072169f * _e147));
    let _e151 = l_1[0u];
    let _e154 = l_1[1u];
    let _e158 = l_1[2u];
    Z_1 = ((((0.019334f * _e151) + (0.119193f * _e154)) + (0.950227f * _e158)) / 1.088754f);
    let _e162 = X_1;
    param_12 = _e162;
    let _e163 = fxLabF_u0028_f1_u003b((&param_12));
    fx_1 = _e163;
    let _e164 = Y_1;
    param_13 = _e164;
    let _e165 = fxLabF_u0028_f1_u003b((&param_13));
    fy_1 = _e165;
    let _e166 = Z_1;
    param_14 = _e166;
    let _e167 = fxLabF_u0028_f1_u003b((&param_14));
    fz_1 = _e167;
    let _e168 = Y_1;
    if (_e168 > 0.008856f) {
        let _e170 = fy_1;
        local_4 = ((116f * _e170) - 16f);
    } else {
        let _e173 = Y_1;
        local_4 = (903.3f * _e173);
    }
    let _e175 = local_4;
    L = _e175;
    let _e176 = L;
    let _e177 = fx_1;
    let _e178 = fy_1;
    let _e181 = fy_1;
    let _e182 = fz_1;
    return vec3<f32>(_e176, (500f * (_e177 - _e178)), (200f * (_e181 - _e182)));
}

fn fmod_u0028_f1_u003b_f1_u003b(a_2: ptr<function, f32>, b_2: ptr<function, f32>) -> f32 {
    let _e112 = (*a_2);
    let _e113 = (*b_2);
    let _e114 = (*a_2);
    let _e115 = (*b_2);
    return (_e112 - (_e113 * trunc((_e114 / _e115))));
}

fn fxHsv2Rgb_u0028_f1_u003b_f1_u003b_f1_u003b(h: ptr<function, f32>, s_1: ptr<function, f32>, v_2: ptr<function, f32>) -> vec3<f32> {
    var c_2: f32;
    var hp: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var x_2: f32;
    var param_19: f32;
    var param_20: f32;
    var m: f32;
    var r: vec3<f32>;

    let _e124 = (*v_2);
    let _e125 = (*s_1);
    c_2 = (_e124 * _e125);
    let _e127 = (*h);
    param_15 = _e127;
    param_16 = 360f;
    let _e128 = fmod_u0028_f1_u003b_f1_u003b((&param_15), (&param_16));
    param_17 = (_e128 + 360f);
    param_18 = 360f;
    let _e130 = fmod_u0028_f1_u003b_f1_u003b((&param_17), (&param_18));
    hp = (_e130 / 60f);
    let _e132 = c_2;
    let _e133 = hp;
    param_19 = _e133;
    param_20 = 2f;
    let _e134 = fmod_u0028_f1_u003b_f1_u003b((&param_19), (&param_20));
    x_2 = (_e132 * (1f - abs((_e134 - 1f))));
    let _e139 = (*v_2);
    let _e140 = c_2;
    m = (_e139 - _e140);
    let _e142 = hp;
    if (_e142 < 1f) {
        let _e144 = c_2;
        let _e145 = x_2;
        r = vec3<f32>(_e144, _e145, 0f);
    } else {
        let _e147 = hp;
        if (_e147 < 2f) {
            let _e149 = x_2;
            let _e150 = c_2;
            r = vec3<f32>(_e149, _e150, 0f);
        } else {
            let _e152 = hp;
            if (_e152 < 3f) {
                let _e154 = c_2;
                let _e155 = x_2;
                r = vec3<f32>(0f, _e154, _e155);
            } else {
                let _e157 = hp;
                if (_e157 < 4f) {
                    let _e159 = x_2;
                    let _e160 = c_2;
                    r = vec3<f32>(0f, _e159, _e160);
                } else {
                    let _e162 = hp;
                    if (_e162 < 5f) {
                        let _e164 = x_2;
                        let _e165 = c_2;
                        r = vec3<f32>(_e164, 0f, _e165);
                    } else {
                        let _e167 = c_2;
                        let _e168 = x_2;
                        r = vec3<f32>(_e167, 0f, _e168);
                    }
                }
            }
        }
    }
    let _e170 = r;
    let _e171 = m;
    return (_e170 + vec3(_e171));
}

fn fxInterp_2_u0028_f1_u003b_i1_u003b(x_3: ptr<function, f32>, n_2: ptr<function, i32>) -> f32 {
    var i_2: i32;
    var t_4: f32;

    let _e114 = (*x_3);
    let _e117 = unnamed_1.TERM_V[0i];
    if (_e114 <= _e117) {
        let _e121 = unnamed_1.TERM_H[0i];
        return _e121;
    }
    i_2 = 1i;
    loop {
        let _e122 = i_2;
        let _e123 = (*n_2);
        if (_e122 < _e123) {
            let _e125 = (*x_3);
            let _e126 = i_2;
            let _e129 = unnamed_1.TERM_V[_e126];
            if (_e125 <= _e129) {
                let _e131 = (*x_3);
                let _e132 = i_2;
                let _e136 = unnamed_1.TERM_V[(_e132 - 1i)];
                let _e138 = i_2;
                let _e141 = unnamed_1.TERM_V[_e138];
                let _e142 = i_2;
                let _e146 = unnamed_1.TERM_V[(_e142 - 1i)];
                t_4 = ((_e131 - _e136) / max((_e141 - _e146), 0.000001f));
                let _e150 = i_2;
                let _e154 = unnamed_1.TERM_H[(_e150 - 1i)];
                let _e155 = i_2;
                let _e158 = unnamed_1.TERM_H[_e155];
                let _e159 = t_4;
                return mix(_e154, _e158, _e159);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e161 = i_2;
            i_2 = (_e161 + 1i);
        }
    }
    let _e163 = (*n_2);
    let _e167 = unnamed_1.TERM_H[(_e163 - 1i)];
    return _e167;
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_3: ptr<function, f32>, b_3: ptr<function, f32>, x_4: ptr<function, f32>) -> f32 {
    var t_5: f32;

    let _e114 = (*x_4);
    let _e115 = (*a_3);
    let _e117 = (*b_3);
    let _e118 = (*a_3);
    t_5 = clamp(((_e114 - _e115) / (_e117 - _e118)), 0f, 1f);
    let _e122 = t_5;
    let _e123 = t_5;
    let _e125 = t_5;
    return ((_e122 * _e123) * (3f - (2f * _e125)));
}

fn fxInterp_1_u0028_f1_u003b_i1_u003b_i1_u003b(x_5: ptr<function, f32>, _ix_ys_2: ptr<function, i32>, n_3: ptr<function, i32>) -> f32 {
    var i_3: i32;
    var t_6: f32;

    let _e115 = (*x_5);
    let _e118 = unnamed_1.PAL_HIN[0i];
    if (_e115 <= _e118) {
        let _e120 = (*_ix_ys_2);
        let _e124 = unnamed_1.PAL_HOUT[_e120][0i];
        return _e124;
    }
    i_3 = 1i;
    loop {
        let _e125 = i_3;
        let _e126 = (*n_3);
        if (_e125 < _e126) {
            let _e128 = (*x_5);
            let _e129 = i_3;
            let _e132 = unnamed_1.PAL_HIN[_e129];
            if (_e128 <= _e132) {
                let _e134 = (*x_5);
                let _e135 = i_3;
                let _e139 = unnamed_1.PAL_HIN[(_e135 - 1i)];
                let _e141 = i_3;
                let _e144 = unnamed_1.PAL_HIN[_e141];
                let _e145 = i_3;
                let _e149 = unnamed_1.PAL_HIN[(_e145 - 1i)];
                t_6 = ((_e134 - _e139) / max((_e144 - _e149), 0.000001f));
                let _e153 = (*_ix_ys_2);
                let _e154 = i_3;
                let _e159 = unnamed_1.PAL_HOUT[_e153][(_e154 - 1i)];
                let _e160 = (*_ix_ys_2);
                let _e161 = i_3;
                let _e165 = unnamed_1.PAL_HOUT[_e160][_e161];
                let _e166 = t_6;
                return mix(_e159, _e165, _e166);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e168 = i_3;
            i_3 = (_e168 + 1i);
        }
    }
    let _e170 = (*_ix_ys_2);
    let _e171 = (*n_3);
    let _e176 = unnamed_1.PAL_HOUT[_e170][(_e171 - 1i)];
    return _e176;
}

fn fxInterp_u0028_f1_u003b_i1_u003b_i1_u003b(x_6: ptr<function, f32>, _ix_ys_3: ptr<function, i32>, n_4: ptr<function, i32>) -> f32 {
    var i_4: i32;
    var t_7: f32;

    let _e115 = (*x_6);
    let _e118 = unnamed_1.DZ_HIN[0i];
    if (_e115 <= _e118) {
        let _e120 = (*_ix_ys_3);
        let _e124 = unnamed_1.PAL_HOUT[_e120][0i];
        return _e124;
    }
    i_4 = 1i;
    loop {
        let _e125 = i_4;
        let _e126 = (*n_4);
        if (_e125 < _e126) {
            let _e128 = (*x_6);
            let _e129 = i_4;
            let _e132 = unnamed_1.DZ_HIN[_e129];
            if (_e128 <= _e132) {
                let _e134 = (*x_6);
                let _e135 = i_4;
                let _e139 = unnamed_1.DZ_HIN[(_e135 - 1i)];
                let _e141 = i_4;
                let _e144 = unnamed_1.DZ_HIN[_e141];
                let _e145 = i_4;
                let _e149 = unnamed_1.DZ_HIN[(_e145 - 1i)];
                t_7 = ((_e134 - _e139) / max((_e144 - _e149), 0.000001f));
                let _e153 = (*_ix_ys_3);
                let _e154 = i_4;
                let _e159 = unnamed_1.PAL_HOUT[_e153][(_e154 - 1i)];
                let _e160 = (*_ix_ys_3);
                let _e161 = i_4;
                let _e165 = unnamed_1.PAL_HOUT[_e160][_e161];
                let _e166 = t_7;
                return mix(_e159, _e165, _e166);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e168 = i_4;
            i_4 = (_e168 + 1i);
        }
    }
    let _e170 = (*_ix_ys_3);
    let _e171 = (*n_4);
    let _e176 = unnamed_1.PAL_HOUT[_e170][(_e171 - 1i)];
    return _e176;
}

fn fxRgb2Hsv_u0028_vf3_u003b(s_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var mx: f32;
    var mn: f32;
    var d: f32;
    var h_1: f32;
    var param_21: f32;
    var param_22: f32;
    var sat: f32;
    var local_5: f32;

    let _e120 = (*s_2)[0u];
    let _e122 = (*s_2)[1u];
    let _e124 = (*s_2)[2u];
    mx = max(_e120, max(_e122, _e124));
    let _e128 = (*s_2)[0u];
    let _e130 = (*s_2)[1u];
    let _e132 = (*s_2)[2u];
    mn = min(_e128, min(_e130, _e132));
    let _e135 = mx;
    let _e136 = mn;
    d = ((_e135 - _e136) + 0.000001f);
    let _e139 = mx;
    let _e141 = (*s_2)[0u];
    if (_e139 == _e141) {
        let _e144 = (*s_2)[1u];
        let _e146 = (*s_2)[2u];
        let _e148 = d;
        param_21 = (((_e144 - _e146) / _e148) + 6f);
        param_22 = 6f;
        let _e151 = fmod_u0028_f1_u003b_f1_u003b((&param_21), (&param_22));
        h_1 = _e151;
    } else {
        let _e152 = mx;
        let _e154 = (*s_2)[1u];
        if (_e152 == _e154) {
            let _e157 = (*s_2)[2u];
            let _e159 = (*s_2)[0u];
            let _e161 = d;
            h_1 = (((_e157 - _e159) / _e161) + 2f);
        } else {
            let _e165 = (*s_2)[0u];
            let _e167 = (*s_2)[1u];
            let _e169 = d;
            h_1 = (((_e165 - _e167) / _e169) + 4f);
        }
    }
    let _e172 = mx;
    if (_e172 > 0.000001f) {
        let _e174 = mx;
        let _e175 = mn;
        let _e177 = mx;
        local_5 = ((_e174 - _e175) / (_e177 + 0.000001f));
    } else {
        local_5 = 0f;
    }
    let _e180 = local_5;
    sat = _e180;
    let _e181 = h_1;
    let _e183 = sat;
    let _e184 = mx;
    return vec3<f32>((_e181 * 60f), _e183, _e184);
}

fn fxPal_u0028_() -> i32 {
    let _e112 = unnamed.B_U.pal;
    return clamp(i32((_e112 + 0.5f)), 0i, 5i);
}

fn main_1() {
    var gid: vec2<u32>;
    var p: i32;
    var term: bool;
    var uv: vec2<f32>;
    var s_3: vec3<f32>;
    var sb: vec3<f32>;
    var vv: f32;
    var hsb: vec3<f32>;
    var param_23: vec3<f32>;
    var h0_: f32;
    var hh: f32;
    var ss: f32;
    var tgt: f32;
    var local_6: f32;
    var param_24: f32;
    var param_25: i32;
    var param_26: i32;
    var param_27: f32;
    var param_28: i32;
    var param_29: i32;
    var d_1: f32;
    var param_30: f32;
    var param_31: f32;
    var neu: f32;
    var param_32: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: f32;
    var warm: f32;
    var param_44: f32;
    var param_45: f32;
    var param_46: f32;
    var param_47: f32;
    var param_48: f32;
    var param_49: f32;
    var vg: f32;
    var param_50: f32;
    var param_51: i32;
    var param_52: f32;
    var param_53: f32;
    var param_54: f32;
    var r_1: vec3<f32>;
    var param_55: f32;
    var param_56: f32;
    var param_57: f32;
    var hiw: f32;
    var lab_1: vec3<f32>;
    var param_58: vec3<f32>;
    var mw: f32;
    var param_59: f32;
    var param_60: i32;
    var param_61: i32;
    var param_62: f32;
    var param_63: i32;
    var param_64: i32;
    var param_65: vec3<f32>;
    var phi_989_: bool;

    let _e174 = gl_GlobalInvocationID_1;
    gid = _e174.xy;
    let _e177 = gid[0u];
    let _e178 = textureDimensions(T_outT);
    let _e182 = (_e177 >= bitcast<u32>(vec2<i32>(_e178).x));
    phi_989_ = _e182;
    if !(_e182) {
        let _e185 = gid[1u];
        let _e186 = textureDimensions(T_outT);
        phi_989_ = (_e185 >= bitcast<u32>(vec2<i32>(_e186).y));
    }
    let _e192 = phi_989_;
    if _e192 {
        return;
    }
    let _e193 = fxPal_u0028_();
    p = _e193;
    let _e194 = p;
    term = (_e194 == 5i);
    let _e196 = gid;
    let _e200 = textureDimensions(T_outT);
    let _e205 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e196) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e200).x)), f32(bitcast<u32>(vec2<i32>(_e205).y))));
    let _e212 = gid;
    let _e214 = textureLoad(T_sT, bitcast<vec2<i32>>(_e212), 0i);
    s_3 = _e214.xyz;
    let _e216 = uv;
    let _e217 = textureSampleLevel(T_sbT, fxLin, _e216, 0f);
    sb = _e217.xyz;
    let _e220 = s_3[0u];
    let _e222 = s_3[1u];
    let _e224 = s_3[2u];
    vv = max(_e220, max(_e222, _e224));
    let _e227 = sb;
    param_23 = _e227;
    let _e228 = fxRgb2Hsv_u0028_vf3_u003b((&param_23));
    hsb = _e228;
    let _e230 = hsb[0u];
    h0_ = _e230;
    let _e231 = h0_;
    hh = _e231;
    let _e233 = hsb[1u];
    ss = _e233;
    let _e234 = p;
    if (_e234 == 0i) {
        let _e236 = p;
        let _e237 = hh;
        param_24 = _e237;
        param_25 = _e236;
        param_26 = 10i;
        let _e238 = fxInterp_u0028_f1_u003b_i1_u003b_i1_u003b((&param_24), (&param_25), (&param_26));
        local_6 = _e238;
    } else {
        let _e239 = p;
        let _e240 = hh;
        param_27 = _e240;
        param_28 = _e239;
        param_29 = 10i;
        let _e241 = fxInterp_1_u0028_f1_u003b_i1_u003b_i1_u003b((&param_27), (&param_28), (&param_29));
        local_6 = _e241;
    }
    let _e242 = local_6;
    tgt = _e242;
    let _e243 = tgt;
    let _e244 = hh;
    param_30 = ((_e243 - _e244) + 540f);
    param_31 = 360f;
    let _e247 = fmod_u0028_f1_u003b_f1_u003b((&param_30), (&param_31));
    d_1 = (_e247 - 180f);
    let _e249 = hh;
    let _e250 = p;
    let _e253 = d_1;
    hh = (_e249 + (select(0.92f, 0.75f, (_e250 == 0i)) * _e253));
    let _e256 = ss;
    neu = clamp((1f - (_e256 / 0.09f)), 0f, 1f);
    let _e260 = ss;
    ss = (1f - pow((1f - clamp(_e260, 0f, 1f)), 3.8f));
    let _e265 = p;
    let _e267 = p;
    let _e270 = term;
    if (((_e265 == 1i) || (_e267 == 4i)) || _e270) {
        param_32 = 268f;
        param_33 = 294f;
        let _e272 = h0_;
        param_34 = _e272;
        let _e273 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_32), (&param_33), (&param_34));
        param_35 = 306f;
        param_36 = 334f;
        let _e275 = h0_;
        param_37 = _e275;
        let _e276 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_35), (&param_36), (&param_37));
        let _e280 = ss;
        ss = (_e280 * (1f - ((0.9f * _e273) * (1f - _e276))));
    }
    let _e282 = p;
    if (_e282 > 0i) {
        param_38 = 66f;
        param_39 = 78f;
        let _e284 = h0_;
        param_40 = _e284;
        let _e285 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_38), (&param_39), (&param_40));
        param_41 = 94f;
        param_42 = 108f;
        let _e287 = h0_;
        param_43 = _e287;
        let _e288 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_41), (&param_42), (&param_43));
        let _e292 = ss;
        ss = (_e292 * (1f - ((0.85f * _e285) * (1f - _e288))));
    }
    let _e294 = term;
    if _e294 {
        param_44 = 60f;
        param_45 = 85f;
        let _e295 = h0_;
        param_46 = _e295;
        let _e296 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_44), (&param_45), (&param_46));
        param_47 = 300f;
        param_48 = 325f;
        let _e298 = h0_;
        param_49 = _e298;
        let _e299 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_47), (&param_48), (&param_49));
        warm = max((1f - _e296), _e299);
        let _e301 = vv;
        let _e304 = sb[0u];
        let _e306 = sb[1u];
        let _e308 = sb[2u];
        vg = clamp(((0.6f * _e301) + (0.4f * max(_e304, max(_e306, _e308)))), 0f, 1f);
        let _e314 = warm;
        if (_e314 > 0.5f) {
            let _e316 = vg;
            param_50 = _e316;
            param_51 = 7i;
            let _e317 = fxInterp_2_u0028_f1_u003b_i1_u003b((&param_50), (&param_51));
            hh = _e317;
        }
        let _e318 = warm;
        param_52 = 0.72f;
        param_53 = 1f;
        let _e320 = vg;
        param_54 = _e320;
        let _e321 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_52), (&param_53), (&param_54));
        let _e324 = ss;
        ss = (_e324 * (1f - ((0.55f * _e318) * _e321)));
    }
    let _e326 = ss;
    let _e328 = hh;
    param_55 = _e328;
    param_56 = clamp(_e326, 0f, 1f);
    let _e329 = vv;
    param_57 = _e329;
    let _e330 = fxHsv2Rgb_u0028_f1_u003b_f1_u003b_f1_u003b((&param_55), (&param_56), (&param_57));
    r_1 = _e330;
    let _e331 = vv;
    let _e335 = term;
    hiw = (clamp(((_e331 - 0.52f) / 0.48f), 0f, 1f) * select(0.8f, 0.15f, _e335));
    let _e338 = r_1;
    let _e339 = hiw;
    let _e342 = p;
    let _e345 = unnamed_1.PAL_HI[_e342];
    let _e346 = vv;
    let _e348 = hiw;
    r_1 = ((_e338 * (1f - _e339)) + ((_e345 * _e346) * _e348));
    let _e351 = r_1;
    param_58 = _e351;
    let _e352 = fxRgb2Lab_u0028_vf3_u003b((&param_58));
    lab_1 = _e352;
    let _e354 = lab_1[0u];
    let _e358 = lab_1[0u];
    mw = (clamp((_e354 / 12f), 0f, 1f) * clamp(((80f - _e358) / 25f), 0f, 1f));
    let _e363 = mw;
    let _e366 = lab_1;
    let _e368 = (_e366.yz * (1f + (0.55f * _e363)));
    lab_1[1u] = _e368.x;
    lab_1[2u] = _e368.y;
    let _e373 = p;
    let _e375 = lab_1[0u];
    param_59 = _e375;
    param_60 = _e373;
    param_61 = 7i;
    let _e376 = fxInterp_3_u0028_f1_u003b_i1_u003b_i1_u003b((&param_59), (&param_60), (&param_61));
    let _e377 = neu;
    let _e380 = lab_1[1u];
    lab_1[1u] = (_e380 + (_e376 * _e377));
    let _e383 = p;
    let _e385 = lab_1[0u];
    param_62 = _e385;
    param_63 = _e383;
    param_64 = 7i;
    let _e386 = fxInterp_4_u0028_f1_u003b_i1_u003b_i1_u003b((&param_62), (&param_63), (&param_64));
    let _e387 = neu;
    let _e390 = lab_1[2u];
    lab_1[2u] = (_e390 + (_e386 * _e387));
    let _e393 = lab_1;
    param_65 = _e393;
    let _e394 = fxLab2Rgb_u0028_vf3_u003b((&param_65));
    r_1 = _e394;
    let _e395 = p;
    let _e398 = unnamed_1.PAL_FL[_e395];
    let _e399 = p;
    let _e402 = unnamed_1.PAL_FL[_e399];
    let _e405 = r_1;
    r_1 = (_e398 + ((vec3(1f) - _e402) * _e405));
    let _e408 = gid;
    let _e410 = r_1;
    textureStore(T_outT, bitcast<vec2<i32>>(_e408), vec4<f32>(_e410.x, _e410.y, _e410.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
