struct Tablas {
    SKY_K: array<array<vec4<f32>, 8>, 8>,
    IMP_HIN: array<f32, 12>,
    IMP_HOUT: array<f32, 12>,
    IMP_CL: array<f32, 11>,
    IMP_CM: array<f32, 11>,
    IMP_PL: array<f32, 5>,
    IMP_PA: array<f32, 5>,
    IMP_PB: array<f32, 5>,
}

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

@group(1) @binding(15)
var<storage> unnamed: Tablas;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(6)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;
@group(1) @binding(0)
var<storage> unnamed_1: BB0_;
@group(0) @binding(4)
var T_s12T: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(5)
var T_subT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_skyT: texture_2d<f32>;
@group(0) @binding(3)
var T_s09T: texture_2d<f32>;
@group(0) @binding(2)
var T_s004T: texture_2d<f32>;
@group(0) @binding(7)
var T_farT: texture_2d<f32>;

fn fxLabF_u0028_f1_u003b(t: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e113 = (*t);
    if (_e113 > 0.008856f) {
        let _e115 = (*t);
        local = pow(_e115, 0.33333334f);
    } else {
        let _e117 = (*t);
        local = ((7.787f * _e117) + 0.13793103f);
    }
    let _e120 = local;
    return _e120;
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e114 = (*a);
    let _e115 = (*b);
    let _e116 = (*c);
    return select(_e114, _e115, _e116);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e113 = (*a_1);
    let _e114 = (*b_1);
    return (_e113 <= _e114);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e119 = (*c_1);
    lo = (_e119 / vec3(12.92f));
    let _e122 = (*c_1);
    hi = pow(((max(_e122, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e129 = (*c_1);
    param = _e129;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e130 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e131 = hi;
    param_2 = _e131;
    let _e132 = lo;
    param_3 = _e132;
    param_4 = _e130;
    let _e133 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e133;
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

    let _e125 = (*s);
    param_5 = clamp(_e125, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e127 = fxS2L_u0028_vf3_u003b((&param_5));
    l = _e127;
    let _e129 = l[0u];
    let _e132 = l[1u];
    let _e136 = l[2u];
    X = ((((0.412453f * _e129) + (0.35758f * _e132)) + (0.180423f * _e136)) / 0.950456f);
    let _e141 = l[0u];
    let _e144 = l[1u];
    let _e148 = l[2u];
    Y = (((0.212671f * _e141) + (0.71516f * _e144)) + (0.072169f * _e148));
    let _e152 = l[0u];
    let _e155 = l[1u];
    let _e159 = l[2u];
    Z = ((((0.019334f * _e152) + (0.119193f * _e155)) + (0.950227f * _e159)) / 1.088754f);
    let _e163 = X;
    param_6 = _e163;
    let _e164 = fxLabF_u0028_f1_u003b((&param_6));
    fx = _e164;
    let _e165 = Y;
    param_7 = _e165;
    let _e166 = fxLabF_u0028_f1_u003b((&param_7));
    fy = _e166;
    let _e167 = Z;
    param_8 = _e167;
    let _e168 = fxLabF_u0028_f1_u003b((&param_8));
    fz = _e168;
    let _e169 = Y;
    if (_e169 > 0.008856f) {
        let _e171 = fy;
        local_1 = ((116f * _e171) - 16f);
    } else {
        let _e174 = Y;
        local_1 = (903.3f * _e174);
    }
    let _e176 = local_1;
    L = _e176;
    let _e177 = L;
    let _e178 = fx;
    let _e179 = fy;
    let _e182 = fy;
    let _e183 = fz;
    return vec3<f32>(_e177, (500f * (_e178 - _e179)), (200f * (_e182 - _e183)));
}

fn fxSkyRgb_u0028_i1_u003b_f1_u003b(p: ptr<function, i32>, t_1: ptr<function, f32>) -> vec3<f32> {
    var i: i32;
    var a_2: vec4<f32>;
    var b_2: vec4<f32>;

    i = 1i;
    loop {
        let _e116 = i;
        if (_e116 < 8i) {
            let _e118 = (*p);
            let _e119 = i;
            let _e124 = unnamed.SKY_K[_e118][(_e119 - 1i)];
            a_2 = _e124;
            let _e125 = (*p);
            let _e126 = i;
            let _e130 = unnamed.SKY_K[_e125][_e126];
            b_2 = _e130;
            let _e131 = (*t_1);
            let _e133 = b_2[0u];
            let _e135 = i;
            if ((_e131 <= _e133) || (_e135 == 7i)) {
                let _e138 = a_2;
                let _e140 = b_2;
                let _e142 = (*t_1);
                let _e144 = a_2[0u];
                let _e147 = b_2[0u];
                let _e149 = a_2[0u];
                return (mix(_e138.yzw, _e140.yzw, vec3(clamp(((_e142 - _e144) / max((_e147 - _e149), 0.0001f)), 0f, 1f))) / vec3(255f));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e158 = i;
            i = (_e158 + 1i);
        }
    }
    return vec3<f32>(0.5f, 0.5f, 0.5f);
}

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e113 = (*v);
    (*v) = max(_e113, 0f);
    let _e115 = (*v);
    if (_e115 <= 0.0031308f) {
        let _e117 = (*v);
        local_2 = (_e117 * 12.92f);
    } else {
        let _e119 = (*v);
        local_2 = ((1.055f * pow(_e119, 0.41666666f)) - 0.055f);
    }
    let _e123 = local_2;
    return _e123;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;

    let _e116 = (*v_1)[0u];
    param_9 = _e116;
    let _e117 = fxL2S1_u0028_f1_u003b((&param_9));
    let _e119 = (*v_1)[1u];
    param_10 = _e119;
    let _e120 = fxL2S1_u0028_f1_u003b((&param_10));
    let _e122 = (*v_1)[2u];
    param_11 = _e122;
    let _e123 = fxL2S1_u0028_f1_u003b((&param_11));
    return vec3<f32>(_e117, _e120, _e123);
}

fn fxLabFi_u0028_f1_u003b(t_2: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e113 = (*t_2);
    if (_e113 > 0.206893f) {
        let _e115 = (*t_2);
        let _e116 = (*t_2);
        let _e118 = (*t_2);
        local_3 = ((_e115 * _e116) * _e118);
    } else {
        let _e120 = (*t_2);
        local_3 = ((_e120 - 0.13793103f) / 7.787f);
    }
    let _e123 = local_3;
    return _e123;
}

fn fxLab2Rgb_u0028_vf3_u003b(lab: ptr<function, vec3<f32>>) -> vec3<f32> {
    var fy_1: f32;
    var fx_1: f32;
    var fz_1: f32;
    var X_1: f32;
    var param_12: f32;
    var Y_1: f32;
    var local_4: f32;
    var Z_1: f32;
    var param_13: f32;
    var l_1: vec3<f32>;
    var param_14: vec3<f32>;

    let _e124 = (*lab)[0u];
    fy_1 = ((_e124 + 16f) / 116f);
    let _e127 = fy_1;
    let _e129 = (*lab)[1u];
    fx_1 = (_e127 + (_e129 / 500f));
    let _e132 = fy_1;
    let _e134 = (*lab)[2u];
    fz_1 = (_e132 - (_e134 / 200f));
    let _e137 = fx_1;
    param_12 = _e137;
    let _e138 = fxLabFi_u0028_f1_u003b((&param_12));
    X_1 = (_e138 * 0.950456f);
    let _e141 = (*lab)[0u];
    if (_e141 > 7.9996f) {
        let _e143 = fy_1;
        let _e144 = fy_1;
        let _e146 = fy_1;
        local_4 = ((_e143 * _e144) * _e146);
    } else {
        let _e149 = (*lab)[0u];
        local_4 = (_e149 / 903.3f);
    }
    let _e151 = local_4;
    Y_1 = _e151;
    let _e152 = fz_1;
    param_13 = _e152;
    let _e153 = fxLabFi_u0028_f1_u003b((&param_13));
    Z_1 = (_e153 * 1.088754f);
    let _e155 = X_1;
    let _e157 = Y_1;
    let _e160 = Z_1;
    let _e163 = X_1;
    let _e165 = Y_1;
    let _e168 = Z_1;
    let _e171 = X_1;
    let _e173 = Y_1;
    let _e176 = Z_1;
    l_1 = vec3<f32>((((3.240479f * _e155) - (1.53715f * _e157)) - (0.498535f * _e160)), (((-0.969256f * _e163) + (1.875992f * _e165)) + (0.041556f * _e168)), (((0.055648f * _e171) - (0.204043f * _e173)) + (1.057311f * _e176)));
    let _e180 = l_1;
    param_14 = _e180;
    let _e181 = fxL2S_u0028_vf3_u003b((&param_14));
    return clamp(_e181, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn fxInterp_3_u0028_f1_u003b_i1_u003b(x: ptr<function, f32>, n: ptr<function, i32>) -> f32 {
    var i_1: i32;
    var t_3: f32;

    let _e115 = (*x);
    let _e118 = unnamed.IMP_PL[0i];
    if (_e115 <= _e118) {
        let _e122 = unnamed.IMP_PB[0i];
        return _e122;
    }
    i_1 = 1i;
    loop {
        let _e123 = i_1;
        let _e124 = (*n);
        if (_e123 < _e124) {
            let _e126 = (*x);
            let _e127 = i_1;
            let _e130 = unnamed.IMP_PL[_e127];
            if (_e126 <= _e130) {
                let _e132 = (*x);
                let _e133 = i_1;
                let _e137 = unnamed.IMP_PL[(_e133 - 1i)];
                let _e139 = i_1;
                let _e142 = unnamed.IMP_PL[_e139];
                let _e143 = i_1;
                let _e147 = unnamed.IMP_PL[(_e143 - 1i)];
                t_3 = ((_e132 - _e137) / max((_e142 - _e147), 0.000001f));
                let _e151 = i_1;
                let _e155 = unnamed.IMP_PB[(_e151 - 1i)];
                let _e156 = i_1;
                let _e159 = unnamed.IMP_PB[_e156];
                let _e160 = t_3;
                return mix(_e155, _e159, _e160);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e162 = i_1;
            i_1 = (_e162 + 1i);
        }
    }
    let _e164 = (*n);
    let _e168 = unnamed.IMP_PB[(_e164 - 1i)];
    return _e168;
}

fn fxInterp_2_u0028_f1_u003b_i1_u003b(x_1: ptr<function, f32>, n_1: ptr<function, i32>) -> f32 {
    var i_2: i32;
    var t_4: f32;

    let _e115 = (*x_1);
    let _e118 = unnamed.IMP_PL[0i];
    if (_e115 <= _e118) {
        let _e122 = unnamed.IMP_PA[0i];
        return _e122;
    }
    i_2 = 1i;
    loop {
        let _e123 = i_2;
        let _e124 = (*n_1);
        if (_e123 < _e124) {
            let _e126 = (*x_1);
            let _e127 = i_2;
            let _e130 = unnamed.IMP_PL[_e127];
            if (_e126 <= _e130) {
                let _e132 = (*x_1);
                let _e133 = i_2;
                let _e137 = unnamed.IMP_PL[(_e133 - 1i)];
                let _e139 = i_2;
                let _e142 = unnamed.IMP_PL[_e139];
                let _e143 = i_2;
                let _e147 = unnamed.IMP_PL[(_e143 - 1i)];
                t_4 = ((_e132 - _e137) / max((_e142 - _e147), 0.000001f));
                let _e151 = i_2;
                let _e155 = unnamed.IMP_PA[(_e151 - 1i)];
                let _e156 = i_2;
                let _e159 = unnamed.IMP_PA[_e156];
                let _e160 = t_4;
                return mix(_e155, _e159, _e160);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e162 = i_2;
            i_2 = (_e162 + 1i);
        }
    }
    let _e164 = (*n_1);
    let _e168 = unnamed.IMP_PA[(_e164 - 1i)];
    return _e168;
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_3: ptr<function, f32>, b_3: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
    var t_5: f32;

    let _e115 = (*x_2);
    let _e116 = (*a_3);
    let _e118 = (*b_3);
    let _e119 = (*a_3);
    t_5 = clamp(((_e115 - _e116) / (_e118 - _e119)), 0f, 1f);
    let _e123 = t_5;
    let _e124 = t_5;
    let _e126 = t_5;
    return ((_e123 * _e124) * (3f - (2f * _e126)));
}

fn fxInterp_1_u0028_f1_u003b_i1_u003b(x_3: ptr<function, f32>, n_2: ptr<function, i32>) -> f32 {
    var i_3: i32;
    var t_6: f32;

    let _e115 = (*x_3);
    let _e118 = unnamed.IMP_CL[0i];
    if (_e115 <= _e118) {
        let _e122 = unnamed.IMP_CM[0i];
        return _e122;
    }
    i_3 = 1i;
    loop {
        let _e123 = i_3;
        let _e124 = (*n_2);
        if (_e123 < _e124) {
            let _e126 = (*x_3);
            let _e127 = i_3;
            let _e130 = unnamed.IMP_CL[_e127];
            if (_e126 <= _e130) {
                let _e132 = (*x_3);
                let _e133 = i_3;
                let _e137 = unnamed.IMP_CL[(_e133 - 1i)];
                let _e139 = i_3;
                let _e142 = unnamed.IMP_CL[_e139];
                let _e143 = i_3;
                let _e147 = unnamed.IMP_CL[(_e143 - 1i)];
                t_6 = ((_e132 - _e137) / max((_e142 - _e147), 0.000001f));
                let _e151 = i_3;
                let _e155 = unnamed.IMP_CM[(_e151 - 1i)];
                let _e156 = i_3;
                let _e159 = unnamed.IMP_CM[_e156];
                let _e160 = t_6;
                return mix(_e155, _e159, _e160);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e162 = i_3;
            i_3 = (_e162 + 1i);
        }
    }
    let _e164 = (*n_2);
    let _e168 = unnamed.IMP_CM[(_e164 - 1i)];
    return _e168;
}

fn fxInterp_u0028_f1_u003b_i1_u003b(x_4: ptr<function, f32>, n_3: ptr<function, i32>) -> f32 {
    var i_4: i32;
    var t_7: f32;

    let _e115 = (*x_4);
    let _e118 = unnamed.IMP_HIN[0i];
    if (_e115 <= _e118) {
        let _e122 = unnamed.IMP_HOUT[0i];
        return _e122;
    }
    i_4 = 1i;
    loop {
        let _e123 = i_4;
        let _e124 = (*n_3);
        if (_e123 < _e124) {
            let _e126 = (*x_4);
            let _e127 = i_4;
            let _e130 = unnamed.IMP_HIN[_e127];
            if (_e126 <= _e130) {
                let _e132 = (*x_4);
                let _e133 = i_4;
                let _e137 = unnamed.IMP_HIN[(_e133 - 1i)];
                let _e139 = i_4;
                let _e142 = unnamed.IMP_HIN[_e139];
                let _e143 = i_4;
                let _e147 = unnamed.IMP_HIN[(_e143 - 1i)];
                t_7 = ((_e132 - _e137) / max((_e142 - _e147), 0.000001f));
                let _e151 = i_4;
                let _e155 = unnamed.IMP_HOUT[(_e151 - 1i)];
                let _e156 = i_4;
                let _e159 = unnamed.IMP_HOUT[_e156];
                let _e160 = t_7;
                return mix(_e155, _e159, _e160);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e162 = i_4;
            i_4 = (_e162 + 1i);
        }
    }
    let _e164 = (*n_3);
    let _e168 = unnamed.IMP_HOUT[(_e164 - 1i)];
    return _e168;
}

fn fmod_u0028_f1_u003b_f1_u003b(a_4: ptr<function, f32>, b_4: ptr<function, f32>) -> f32 {
    let _e113 = (*a_4);
    let _e114 = (*b_4);
    let _e115 = (*a_4);
    let _e116 = (*b_4);
    return (_e113 - (_e114 * trunc((_e115 / _e116))));
}

fn impInkLab_u0028_vf3_u003b_f1_u003b(s_1: ptr<function, vec3<f32>>, near: ptr<function, f32>) -> vec3<f32> {
    var lab_1: vec3<f32>;
    var param_15: vec3<f32>;
    var C: f32;
    var L_1: f32;
    var H: f32;
    var local_5: f32;
    var param_16: f32;
    var param_17: f32;
    var d: f32;
    var param_18: f32;
    var param_19: i32;
    var param_20: f32;
    var param_21: f32;
    var Hn: f32;
    var cm: f32;
    var param_22: f32;
    var param_23: i32;
    var Cn: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var neu: f32;
    var cool: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var a_5: f32;
    var param_36: f32;
    var param_37: i32;
    var b_5: f32;
    var param_38: f32;
    var param_39: i32;

    let _e151 = (*s_1);
    param_15 = _e151;
    let _e152 = fxRgb2Lab_u0028_vf3_u003b((&param_15));
    lab_1 = _e152;
    let _e153 = lab_1;
    C = length(_e153.yz);
    let _e157 = lab_1[0u];
    L_1 = _e157;
    let _e158 = C;
    if (_e158 > 0.001f) {
        let _e161 = lab_1[2u];
        let _e163 = lab_1[1u];
        param_16 = ((atan2(_e161, _e163) * 57.29578f) + 360f);
        param_17 = 360f;
        let _e167 = fmod_u0028_f1_u003b_f1_u003b((&param_16), (&param_17));
        local_5 = _e167;
    } else {
        local_5 = 0f;
    }
    let _e168 = local_5;
    H = _e168;
    let _e169 = H;
    param_18 = _e169;
    param_19 = 12i;
    let _e170 = fxInterp_u0028_f1_u003b_i1_u003b((&param_18), (&param_19));
    let _e171 = H;
    param_20 = ((_e170 - _e171) + 540f);
    param_21 = 360f;
    let _e174 = fmod_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    d = (_e174 - 180f);
    let _e176 = H;
    let _e177 = d;
    Hn = ((_e176 + (0.85f * _e177)) * 0.01745329f);
    let _e181 = L_1;
    param_22 = _e181;
    param_23 = 11i;
    let _e182 = fxInterp_1_u0028_f1_u003b_i1_u003b((&param_22), (&param_23));
    cm = _e182;
    let _e183 = cm;
    let _e184 = C;
    let _e186 = cm;
    Cn = (_e183 * tanh(min(((_e184 * 2.2f) / max(_e186, 0.001f)), 9f)));
    param_24 = 255f;
    param_25 = 280f;
    let _e192 = H;
    param_26 = _e192;
    let _e193 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_24), (&param_25), (&param_26));
    param_27 = 290f;
    param_28 = 318f;
    let _e195 = H;
    param_29 = _e195;
    let _e196 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_27), (&param_28), (&param_29));
    let _e200 = Cn;
    Cn = (_e200 * (1f - ((0.5f * _e193) * (1f - _e196))));
    let _e202 = C;
    neu = clamp((1f - (_e202 / 14f)), 0f, 1f);
    let _e206 = (*near);
    param_30 = 12f;
    param_31 = 30f;
    let _e207 = L_1;
    param_32 = _e207;
    let _e208 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_30), (&param_31), (&param_32));
    param_33 = 58f;
    param_34 = 82f;
    let _e210 = L_1;
    param_35 = _e210;
    let _e211 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_33), (&param_34), (&param_35));
    cool = ((_e206 * _e208) * (1f - _e211));
    let _e214 = Cn;
    let _e215 = Hn;
    let _e218 = neu;
    let _e219 = L_1;
    param_36 = _e219;
    param_37 = 5i;
    let _e220 = fxInterp_2_u0028_f1_u003b_i1_u003b((&param_36), (&param_37));
    let _e221 = cool;
    let _e224 = cool;
    a_5 = ((_e214 * cos(_e215)) + (_e218 * ((_e220 * (1f - _e221)) - (11f * _e224))));
    let _e229 = Cn;
    let _e230 = Hn;
    let _e233 = neu;
    let _e234 = L_1;
    param_38 = _e234;
    param_39 = 5i;
    let _e235 = fxInterp_3_u0028_f1_u003b_i1_u003b((&param_38), (&param_39));
    let _e236 = cool;
    let _e239 = cool;
    b_5 = ((_e229 * sin(_e230)) + (_e233 * ((_e235 * (1f - _e236)) - (12f * _e239))));
    let _e244 = L_1;
    let _e245 = a_5;
    let _e246 = b_5;
    return vec3<f32>(_e244, _e245, _e246);
}

fn fxClean1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var b_6: u32;
    var phi_138_: bool;

    let _e113 = (*v_2);
    b_6 = bitcast<u32>(_e113);
    let _e115 = b_6;
    if ((_e115 & 2139095040u) != 2139095040u) {
        let _e118 = (*v_2);
        return _e118;
    }
    let _e119 = b_6;
    let _e121 = ((_e119 & 8388607u) == 0u);
    phi_138_ = _e121;
    if _e121 {
        let _e122 = b_6;
        phi_138_ = ((_e122 >> u32(31i)) == 0u);
    }
    let _e127 = phi_138_;
    return select(0f, 1f, _e127);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;

    let _e116 = (*c_2)[0u];
    param_40 = _e116;
    let _e117 = fxClean1_u0028_f1_u003b((&param_40));
    let _e119 = (*c_2)[1u];
    param_41 = _e119;
    let _e120 = fxClean1_u0028_f1_u003b((&param_41));
    let _e122 = (*c_2)[2u];
    param_42 = _e122;
    let _e123 = fxClean1_u0028_f1_u003b((&param_42));
    return vec3<f32>(_e117, _e120, _e123);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var x_5: vec3<f32>;
    var param_43: vec3<f32>;
    var s_2: vec3<f32>;
    var param_44: vec3<f32>;
    var near_1: f32;
    var local_6: f32;
    var lab_2: vec3<f32>;
    var param_45: vec3<f32>;
    var param_46: f32;
    var sub: vec3<f32>;
    var param_47: vec3<f32>;
    var param_48: f32;
    var param_49: vec3<f32>;
    var param_50: vec3<f32>;
    var param_51: vec3<f32>;
    var param_52: vec3<f32>;
    var param_53: vec3<f32>;
    var param_54: vec3<f32>;
    var ws: f32;
    var t_8: f32;
    var g: vec3<f32>;
    var param_55: i32;
    var param_56: f32;
    var param_57: vec3<f32>;
    var q: vec4<f32>;
    var rel: f32;
    var local_7: f32;
    var param_58: vec3<f32>;
    var param_59: vec3<f32>;
    var param_60: vec3<f32>;
    var phi_983_: bool;

    let _e143 = gl_GlobalInvocationID_1;
    gid = _e143.xy;
    let _e146 = gid[0u];
    let _e147 = textureDimensions(T_outT);
    let _e151 = (_e146 >= bitcast<u32>(vec2<i32>(_e147).x));
    phi_983_ = _e151;
    if !(_e151) {
        let _e154 = gid[1u];
        let _e155 = textureDimensions(T_outT);
        phi_983_ = (_e154 >= bitcast<u32>(vec2<i32>(_e155).y));
    }
    let _e161 = phi_983_;
    if _e161 {
        return;
    }
    let _e162 = gid;
    let _e166 = textureDimensions(T_outT);
    let _e171 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e162) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e166).x)), f32(bitcast<u32>(vec2<i32>(_e171).y))));
    let _e178 = gid;
    let _e180 = textureLoad(T_linT, bitcast<vec2<i32>>(_e178), 0i);
    param_43 = _e180.xyz;
    let _e182 = fxClean_u0028_vf3_u003b((&param_43));
    x_5 = max(_e182, vec3<f32>(0f, 0f, 0f));
    let _e184 = x_5;
    let _e185 = x_5;
    param_44 = clamp(((_e184 / (_e185 + vec3(0.62f))) * 1.62f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e191 = fxL2S_u0028_vf3_u003b((&param_44));
    s_2 = _e191;
    let _e194 = unnamed_1.B_U.skyOn;
    if (_e194 > 0.5f) {
        let _e196 = uv;
        let _e197 = textureSampleLevel(T_s12T, fxLin, _e196, 0f);
        local_6 = clamp((_e197.x * 2.2f), 0f, 1f);
    } else {
        local_6 = 0.35f;
    }
    let _e201 = local_6;
    near_1 = _e201;
    let _e202 = s_2;
    param_45 = _e202;
    let _e203 = near_1;
    param_46 = _e203;
    let _e204 = impInkLab_u0028_vf3_u003b_f1_u003b((&param_45), (&param_46));
    lab_2 = _e204;
    let _e205 = s_2;
    param_47 = _e205;
    param_48 = 0f;
    let _e206 = impInkLab_u0028_vf3_u003b_f1_u003b((&param_47), (&param_48));
    param_49 = _e206;
    let _e207 = fxLab2Rgb_u0028_vf3_u003b((&param_49));
    param_50 = _e207;
    let _e208 = fxClean_u0028_vf3_u003b((&param_50));
    param_51 = _e208;
    let _e209 = fxS2L_u0028_vf3_u003b((&param_51));
    sub = _e209;
    let _e210 = gid;
    let _e212 = sub;
    textureStore(T_subT, bitcast<vec2<i32>>(_e210), vec4<f32>(_e212.x, _e212.y, _e212.z, 1f));
    let _e219 = unnamed_1.B_U.skyOn;
    if (_e219 < 0.5f) {
        let _e221 = gid;
        let _e223 = lab_2;
        param_52 = _e223;
        let _e224 = fxLab2Rgb_u0028_vf3_u003b((&param_52));
        param_53 = _e224;
        let _e225 = fxClean_u0028_vf3_u003b((&param_53));
        param_54 = _e225;
        let _e226 = fxS2L_u0028_vf3_u003b((&param_54));
        textureStore(T_outT, bitcast<vec2<i32>>(_e221), vec4<f32>(_e226.x, _e226.y, _e226.z, 1f));
        return;
    }
    let _e231 = uv;
    let _e232 = textureSampleLevel(T_skyT, fxLin, _e231, 0f);
    ws = clamp(_e232.x, 0f, 1f);
    let _e237 = unnamed_1.B_U.yh;
    let _e239 = uv[1u];
    let _e243 = unnamed_1.B_U.yh;
    t_8 = clamp(((_e237 - _e239) / max(_e243, 0.001f)), 0f, 1f);
    let _e249 = unnamed_1.B_U.pal;
    param_55 = clamp(i32((_e249 + 0.5f)), 0i, 7i);
    let _e253 = t_8;
    param_56 = _e253;
    let _e254 = fxSkyRgb_u0028_i1_u003b_f1_u003b((&param_55), (&param_56));
    param_57 = _e254;
    let _e255 = fxRgb2Lab_u0028_vf3_u003b((&param_57));
    g = _e255;
    let _e256 = uv;
    let _e257 = textureSampleLevel(T_s09T, fxLin, _e256, 0f);
    q = _e257;
    let _e258 = uv;
    let _e259 = textureSampleLevel(T_s004T, fxLin, _e258, 0f);
    let _e262 = q[1u];
    let _e264 = q[0u];
    rel = (0.62f * clamp((_e259.z - (_e262 / max(_e264, 0.001f))), -20f, 20f));
    let _e270 = rel;
    if (_e270 > 0f) {
        let _e272 = rel;
        let _e273 = uv;
        let _e274 = textureSampleLevel(T_farT, fxLin, _e273, 0f);
        local_7 = (_e272 * _e274.z);
    } else {
        let _e277 = rel;
        local_7 = _e277;
    }
    let _e278 = local_7;
    let _e280 = g[0u];
    g[0u] = (_e280 + _e278);
    let _e283 = gid;
    let _e285 = lab_2;
    let _e286 = g;
    let _e287 = ws;
    param_58 = mix(_e285, _e286, vec3(_e287));
    let _e290 = fxLab2Rgb_u0028_vf3_u003b((&param_58));
    param_59 = _e290;
    let _e291 = fxClean_u0028_vf3_u003b((&param_59));
    param_60 = _e291;
    let _e292 = fxS2L_u0028_vf3_u003b((&param_60));
    textureStore(T_outT, bitcast<vec2<i32>>(_e283), vec4<f32>(_e292.x, _e292.y, _e292.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
