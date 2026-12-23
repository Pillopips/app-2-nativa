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

    let _e219 = (*v);
    (*v) = max(_e219, 0f);
    let _e221 = (*v);
    if (_e221 <= 0.0031308f) {
        let _e223 = (*v);
        local = (_e223 * 12.92f);
    } else {
        let _e225 = (*v);
        local = ((1.055f * pow(_e225, 0.41666666f)) - 0.055f);
    }
    let _e229 = local;
    return _e229;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e222 = (*v_1)[0u];
    param = _e222;
    let _e223 = fxL2S1_u0028_f1_u003b((&param));
    let _e225 = (*v_1)[1u];
    param_1 = _e225;
    let _e226 = fxL2S1_u0028_f1_u003b((&param_1));
    let _e228 = (*v_1)[2u];
    param_2 = _e228;
    let _e229 = fxL2S1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e223, _e226, _e229);
}

fn fxLabFi_u0028_f1_u003b(t: ptr<function, f32>) -> f32 {
    var local_1: f32;

    let _e219 = (*t);
    if (_e219 > 0.206893f) {
        let _e221 = (*t);
        let _e222 = (*t);
        let _e224 = (*t);
        local_1 = ((_e221 * _e222) * _e224);
    } else {
        let _e226 = (*t);
        local_1 = ((_e226 - 0.13793103f) / 7.787f);
    }
    let _e229 = local_1;
    return _e229;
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

    let _e230 = (*lab)[0u];
    fy = ((_e230 + 16f) / 116f);
    let _e233 = fy;
    let _e235 = (*lab)[1u];
    fx = (_e233 + (_e235 / 500f));
    let _e238 = fy;
    let _e240 = (*lab)[2u];
    fz = (_e238 - (_e240 / 200f));
    let _e243 = fx;
    param_3 = _e243;
    let _e244 = fxLabFi_u0028_f1_u003b((&param_3));
    X = (_e244 * 0.950456f);
    let _e247 = (*lab)[0u];
    if (_e247 > 7.9996f) {
        let _e249 = fy;
        let _e250 = fy;
        let _e252 = fy;
        local_2 = ((_e249 * _e250) * _e252);
    } else {
        let _e255 = (*lab)[0u];
        local_2 = (_e255 / 903.3f);
    }
    let _e257 = local_2;
    Y = _e257;
    let _e258 = fz;
    param_4 = _e258;
    let _e259 = fxLabFi_u0028_f1_u003b((&param_4));
    Z = (_e259 * 1.088754f);
    let _e261 = X;
    let _e263 = Y;
    let _e266 = Z;
    let _e269 = X;
    let _e271 = Y;
    let _e274 = Z;
    let _e277 = X;
    let _e279 = Y;
    let _e282 = Z;
    l = vec3<f32>((((3.240479f * _e261) - (1.53715f * _e263)) - (0.498535f * _e266)), (((-0.969256f * _e269) + (1.875992f * _e271)) + (0.041556f * _e274)), (((0.055648f * _e277) - (0.204043f * _e279)) + (1.057311f * _e282)));
    let _e286 = l;
    param_5 = _e286;
    let _e287 = fxL2S_u0028_vf3_u003b((&param_5));
    return clamp(_e287, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn fxInterp_4_u0028_f1_u003b_i1_u003b_i1_u003b(x: ptr<function, f32>, _ix_ys: ptr<function, i32>, n: ptr<function, i32>) -> f32 {
    var indexable: array<array<f32, 7>, 6>;
    var i: i32;
    var indexable_1: array<f32, 7>;
    var t_1: f32;
    var indexable_2: array<f32, 7>;
    var indexable_3: array<f32, 7>;
    var indexable_4: array<f32, 7>;
    var indexable_5: array<array<f32, 7>, 6>;
    var indexable_6: array<array<f32, 7>, 6>;
    var indexable_7: array<array<f32, 7>, 6>;

    let _e230 = (*x);
    if (_e230 <= 0f) {
        let _e232 = (*_ix_ys);
        indexable = array<array<f32, 7>, 6>(array<f32, 7>(-8f, -16f, -12f, -8f, 8f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f), array<f32, 7>(-12f, -22f, -22f, -18f, -8f, 4f, 4f), array<f32, 7>(0f, 2f, 8f, 14f, 24f, 30f, 18f), array<f32, 7>(0f, 2f, 4f, 6f, 12f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f));
        let _e235 = indexable[_e232][0i];
        return _e235;
    }
    i = 1i;
    loop {
        let _e236 = i;
        let _e237 = (*n);
        if (_e236 < _e237) {
            let _e239 = (*x);
            let _e240 = i;
            indexable_1 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
            let _e242 = indexable_1[_e240];
            if (_e239 <= _e242) {
                let _e244 = (*x);
                let _e245 = i;
                indexable_2 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
                let _e248 = indexable_2[(_e245 - 1i)];
                let _e250 = i;
                indexable_3 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
                let _e252 = indexable_3[_e250];
                let _e253 = i;
                indexable_4 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
                let _e256 = indexable_4[(_e253 - 1i)];
                t_1 = ((_e244 - _e248) / max((_e252 - _e256), 0.000001f));
                let _e260 = (*_ix_ys);
                let _e261 = i;
                indexable_5 = array<array<f32, 7>, 6>(array<f32, 7>(-8f, -16f, -12f, -8f, 8f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f), array<f32, 7>(-12f, -22f, -22f, -18f, -8f, 4f, 4f), array<f32, 7>(0f, 2f, 8f, 14f, 24f, 30f, 18f), array<f32, 7>(0f, 2f, 4f, 6f, 12f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f));
                let _e265 = indexable_5[_e260][(_e261 - 1i)];
                let _e266 = (*_ix_ys);
                let _e267 = i;
                indexable_6 = array<array<f32, 7>, 6>(array<f32, 7>(-8f, -16f, -12f, -8f, 8f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f), array<f32, 7>(-12f, -22f, -22f, -18f, -8f, 4f, 4f), array<f32, 7>(0f, 2f, 8f, 14f, 24f, 30f, 18f), array<f32, 7>(0f, 2f, 4f, 6f, 12f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f));
                let _e270 = indexable_6[_e266][_e267];
                let _e271 = t_1;
                return mix(_e265, _e270, _e271);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e273 = i;
            i = (_e273 + 1i);
        }
    }
    let _e275 = (*_ix_ys);
    let _e276 = (*n);
    indexable_7 = array<array<f32, 7>, 6>(array<f32, 7>(-8f, -16f, -12f, -8f, 8f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f), array<f32, 7>(-12f, -22f, -22f, -18f, -8f, 4f, 4f), array<f32, 7>(0f, 2f, 8f, 14f, 24f, 30f, 18f), array<f32, 7>(0f, 2f, 4f, 6f, 12f, 18f, 10f), array<f32, 7>(-2f, -5f, -4f, -1f, 6f, 14f, 8f));
    let _e280 = indexable_7[_e275][(_e276 - 1i)];
    return _e280;
}

fn fxInterp_3_u0028_f1_u003b_i1_u003b_i1_u003b(x_1: ptr<function, f32>, _ix_ys_1: ptr<function, i32>, n_1: ptr<function, i32>) -> f32 {
    var indexable_8: array<array<f32, 7>, 6>;
    var i_1: i32;
    var indexable_9: array<f32, 7>;
    var t_2: f32;
    var indexable_10: array<f32, 7>;
    var indexable_11: array<f32, 7>;
    var indexable_12: array<f32, 7>;
    var indexable_13: array<array<f32, 7>, 6>;
    var indexable_14: array<array<f32, 7>, 6>;
    var indexable_15: array<array<f32, 7>, 6>;

    let _e230 = (*x_1);
    if (_e230 <= 0f) {
        let _e232 = (*_ix_ys_1);
        indexable_8 = array<array<f32, 7>, 6>(array<f32, 7>(-4f, -6f, 10f, 14f, 8f, 5f, 2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f), array<f32, 7>(2f, 8f, 18f, 22f, 18f, 10f, 4f), array<f32, 7>(4f, 8f, 16f, 20f, 18f, 12f, 4f), array<f32, 7>(-8f, -14f, -16f, -18f, -12f, -4f, -2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f));
        let _e235 = indexable_8[_e232][0i];
        return _e235;
    }
    i_1 = 1i;
    loop {
        let _e236 = i_1;
        let _e237 = (*n_1);
        if (_e236 < _e237) {
            let _e239 = (*x_1);
            let _e240 = i_1;
            indexable_9 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
            let _e242 = indexable_9[_e240];
            if (_e239 <= _e242) {
                let _e244 = (*x_1);
                let _e245 = i_1;
                indexable_10 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
                let _e248 = indexable_10[(_e245 - 1i)];
                let _e250 = i_1;
                indexable_11 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
                let _e252 = indexable_11[_e250];
                let _e253 = i_1;
                indexable_12 = array<f32, 7>(0f, 18f, 32f, 50f, 62f, 80f, 100f);
                let _e256 = indexable_12[(_e253 - 1i)];
                t_2 = ((_e244 - _e248) / max((_e252 - _e256), 0.000001f));
                let _e260 = (*_ix_ys_1);
                let _e261 = i_1;
                indexable_13 = array<array<f32, 7>, 6>(array<f32, 7>(-4f, -6f, 10f, 14f, 8f, 5f, 2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f), array<f32, 7>(2f, 8f, 18f, 22f, 18f, 10f, 4f), array<f32, 7>(4f, 8f, 16f, 20f, 18f, 12f, 4f), array<f32, 7>(-8f, -14f, -16f, -18f, -12f, -4f, -2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f));
                let _e265 = indexable_13[_e260][(_e261 - 1i)];
                let _e266 = (*_ix_ys_1);
                let _e267 = i_1;
                indexable_14 = array<array<f32, 7>, 6>(array<f32, 7>(-4f, -6f, 10f, 14f, 8f, 5f, 2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f), array<f32, 7>(2f, 8f, 18f, 22f, 18f, 10f, 4f), array<f32, 7>(4f, 8f, 16f, 20f, 18f, 12f, 4f), array<f32, 7>(-8f, -14f, -16f, -18f, -12f, -4f, -2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f));
                let _e270 = indexable_14[_e266][_e267];
                let _e271 = t_2;
                return mix(_e265, _e270, _e271);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e273 = i_1;
            i_1 = (_e273 + 1i);
        }
    }
    let _e275 = (*_ix_ys_1);
    let _e276 = (*n_1);
    indexable_15 = array<array<f32, 7>, 6>(array<f32, 7>(-4f, -6f, 10f, 14f, 8f, 5f, 2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f), array<f32, 7>(2f, 8f, 18f, 22f, 18f, 10f, 4f), array<f32, 7>(4f, 8f, 16f, 20f, 18f, 12f, 4f), array<f32, 7>(-8f, -14f, -16f, -18f, -12f, -4f, -2f), array<f32, 7>(-5f, -10f, -8f, -10f, -6f, 0f, 0f));
    let _e280 = indexable_15[_e275][(_e276 - 1i)];
    return _e280;
}

fn fxLabF_u0028_f1_u003b(t_3: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e219 = (*t_3);
    if (_e219 > 0.008856f) {
        let _e221 = (*t_3);
        local_3 = pow(_e221, 0.33333334f);
    } else {
        let _e223 = (*t_3);
        local_3 = ((7.787f * _e223) + 0.13793103f);
    }
    let _e226 = local_3;
    return _e226;
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e220 = (*a);
    let _e221 = (*b);
    let _e222 = (*c);
    return select(_e220, _e221, _e222);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e219 = (*a_1);
    let _e220 = (*b_1);
    return (_e219 <= _e220);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec3<f32>;
    var param_9: vec3<f32>;
    var param_10: vec3<bool>;

    let _e225 = (*c_1);
    lo = (_e225 / vec3(12.92f));
    let _e228 = (*c_1);
    hi = pow(((max(_e228, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e235 = (*c_1);
    param_6 = _e235;
    param_7 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e236 = c_le_u0028_vf3_u003b_vf3_u003b((&param_6), (&param_7));
    let _e237 = hi;
    param_8 = _e237;
    let _e238 = lo;
    param_9 = _e238;
    param_10 = _e236;
    let _e239 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_8), (&param_9), (&param_10));
    return _e239;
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

    let _e231 = (*s);
    param_11 = clamp(_e231, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e233 = fxS2L_u0028_vf3_u003b((&param_11));
    l_1 = _e233;
    let _e235 = l_1[0u];
    let _e238 = l_1[1u];
    let _e242 = l_1[2u];
    X_1 = ((((0.412453f * _e235) + (0.35758f * _e238)) + (0.180423f * _e242)) / 0.950456f);
    let _e247 = l_1[0u];
    let _e250 = l_1[1u];
    let _e254 = l_1[2u];
    Y_1 = (((0.212671f * _e247) + (0.71516f * _e250)) + (0.072169f * _e254));
    let _e258 = l_1[0u];
    let _e261 = l_1[1u];
    let _e265 = l_1[2u];
    Z_1 = ((((0.019334f * _e258) + (0.119193f * _e261)) + (0.950227f * _e265)) / 1.088754f);
    let _e269 = X_1;
    param_12 = _e269;
    let _e270 = fxLabF_u0028_f1_u003b((&param_12));
    fx_1 = _e270;
    let _e271 = Y_1;
    param_13 = _e271;
    let _e272 = fxLabF_u0028_f1_u003b((&param_13));
    fy_1 = _e272;
    let _e273 = Z_1;
    param_14 = _e273;
    let _e274 = fxLabF_u0028_f1_u003b((&param_14));
    fz_1 = _e274;
    let _e275 = Y_1;
    if (_e275 > 0.008856f) {
        let _e277 = fy_1;
        local_4 = ((116f * _e277) - 16f);
    } else {
        let _e280 = Y_1;
        local_4 = (903.3f * _e280);
    }
    let _e282 = local_4;
    L = _e282;
    let _e283 = L;
    let _e284 = fx_1;
    let _e285 = fy_1;
    let _e288 = fy_1;
    let _e289 = fz_1;
    return vec3<f32>(_e283, (500f * (_e284 - _e285)), (200f * (_e288 - _e289)));
}

fn fmod_u0028_f1_u003b_f1_u003b(a_2: ptr<function, f32>, b_2: ptr<function, f32>) -> f32 {
    let _e219 = (*a_2);
    let _e220 = (*b_2);
    let _e221 = (*a_2);
    let _e222 = (*b_2);
    return (_e219 - (_e220 * trunc((_e221 / _e222))));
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

    let _e231 = (*v_2);
    let _e232 = (*s_1);
    c_2 = (_e231 * _e232);
    let _e234 = (*h);
    param_15 = _e234;
    param_16 = 360f;
    let _e235 = fmod_u0028_f1_u003b_f1_u003b((&param_15), (&param_16));
    param_17 = (_e235 + 360f);
    param_18 = 360f;
    let _e237 = fmod_u0028_f1_u003b_f1_u003b((&param_17), (&param_18));
    hp = (_e237 / 60f);
    let _e239 = c_2;
    let _e240 = hp;
    param_19 = _e240;
    param_20 = 2f;
    let _e241 = fmod_u0028_f1_u003b_f1_u003b((&param_19), (&param_20));
    x_2 = (_e239 * (1f - abs((_e241 - 1f))));
    let _e246 = (*v_2);
    let _e247 = c_2;
    m = (_e246 - _e247);
    let _e249 = hp;
    if (_e249 < 1f) {
        let _e251 = c_2;
        let _e252 = x_2;
        r = vec3<f32>(_e251, _e252, 0f);
    } else {
        let _e254 = hp;
        if (_e254 < 2f) {
            let _e256 = x_2;
            let _e257 = c_2;
            r = vec3<f32>(_e256, _e257, 0f);
        } else {
            let _e259 = hp;
            if (_e259 < 3f) {
                let _e261 = c_2;
                let _e262 = x_2;
                r = vec3<f32>(0f, _e261, _e262);
            } else {
                let _e264 = hp;
                if (_e264 < 4f) {
                    let _e266 = x_2;
                    let _e267 = c_2;
                    r = vec3<f32>(0f, _e266, _e267);
                } else {
                    let _e269 = hp;
                    if (_e269 < 5f) {
                        let _e271 = x_2;
                        let _e272 = c_2;
                        r = vec3<f32>(_e271, 0f, _e272);
                    } else {
                        let _e274 = c_2;
                        let _e275 = x_2;
                        r = vec3<f32>(_e274, 0f, _e275);
                    }
                }
            }
        }
    }
    let _e277 = r;
    let _e278 = m;
    return (_e277 + vec3(_e278));
}

fn fxInterp_2_u0028_f1_u003b_i1_u003b(x_3: ptr<function, f32>, n_2: ptr<function, i32>) -> f32 {
    var i_2: i32;
    var indexable_16: array<f32, 7>;
    var t_4: f32;
    var indexable_17: array<f32, 7>;
    var indexable_18: array<f32, 7>;
    var indexable_19: array<f32, 7>;
    var indexable_20: array<f32, 7>;
    var indexable_21: array<f32, 7>;
    var indexable_22: array<f32, 7>;

    let _e228 = (*x_3);
    if (_e228 <= 0f) {
        return 2f;
    }
    i_2 = 1i;
    loop {
        let _e230 = i_2;
        let _e231 = (*n_2);
        if (_e230 < _e231) {
            let _e233 = (*x_3);
            let _e234 = i_2;
            indexable_16 = array<f32, 7>(0f, 0.42f, 0.6f, 0.74f, 0.84f, 0.93f, 1f);
            let _e236 = indexable_16[_e234];
            if (_e233 <= _e236) {
                let _e238 = (*x_3);
                let _e239 = i_2;
                indexable_17 = array<f32, 7>(0f, 0.42f, 0.6f, 0.74f, 0.84f, 0.93f, 1f);
                let _e242 = indexable_17[(_e239 - 1i)];
                let _e244 = i_2;
                indexable_18 = array<f32, 7>(0f, 0.42f, 0.6f, 0.74f, 0.84f, 0.93f, 1f);
                let _e246 = indexable_18[_e244];
                let _e247 = i_2;
                indexable_19 = array<f32, 7>(0f, 0.42f, 0.6f, 0.74f, 0.84f, 0.93f, 1f);
                let _e250 = indexable_19[(_e247 - 1i)];
                t_4 = ((_e238 - _e242) / max((_e246 - _e250), 0.000001f));
                let _e254 = i_2;
                indexable_20 = array<f32, 7>(2f, 8f, 22f, 46f, 78f, 165f, 178f);
                let _e257 = indexable_20[(_e254 - 1i)];
                let _e258 = i_2;
                indexable_21 = array<f32, 7>(2f, 8f, 22f, 46f, 78f, 165f, 178f);
                let _e260 = indexable_21[_e258];
                let _e261 = t_4;
                return mix(_e257, _e260, _e261);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e263 = i_2;
            i_2 = (_e263 + 1i);
        }
    }
    let _e265 = (*n_2);
    indexable_22 = array<f32, 7>(2f, 8f, 22f, 46f, 78f, 165f, 178f);
    let _e268 = indexable_22[(_e265 - 1i)];
    return _e268;
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_3: ptr<function, f32>, b_3: ptr<function, f32>, x_4: ptr<function, f32>) -> f32 {
    var t_5: f32;

    let _e221 = (*x_4);
    let _e222 = (*a_3);
    let _e224 = (*b_3);
    let _e225 = (*a_3);
    t_5 = clamp(((_e221 - _e222) / (_e224 - _e225)), 0f, 1f);
    let _e229 = t_5;
    let _e230 = t_5;
    let _e232 = t_5;
    return ((_e229 * _e230) * (3f - (2f * _e232)));
}

fn fxInterp_1_u0028_f1_u003b_i1_u003b_i1_u003b(x_5: ptr<function, f32>, _ix_ys_2: ptr<function, i32>, n_3: ptr<function, i32>) -> f32 {
    var indexable_23: array<array<f32, 10>, 6>;
    var i_3: i32;
    var indexable_24: array<f32, 10>;
    var t_6: f32;
    var indexable_25: array<f32, 10>;
    var indexable_26: array<f32, 10>;
    var indexable_27: array<f32, 10>;
    var indexable_28: array<array<f32, 10>, 6>;
    var indexable_29: array<array<f32, 10>, 6>;
    var indexable_30: array<array<f32, 10>, 6>;

    let _e230 = (*x_5);
    if (_e230 <= 0f) {
        let _e232 = (*_ix_ys_2);
        indexable_23 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
        let _e235 = indexable_23[_e232][0i];
        return _e235;
    }
    i_3 = 1i;
    loop {
        let _e236 = i_3;
        let _e237 = (*n_3);
        if (_e236 < _e237) {
            let _e239 = (*x_5);
            let _e240 = i_3;
            indexable_24 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 285f, 315f, 360f);
            let _e242 = indexable_24[_e240];
            if (_e239 <= _e242) {
                let _e244 = (*x_5);
                let _e245 = i_3;
                indexable_25 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 285f, 315f, 360f);
                let _e248 = indexable_25[(_e245 - 1i)];
                let _e250 = i_3;
                indexable_26 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 285f, 315f, 360f);
                let _e252 = indexable_26[_e250];
                let _e253 = i_3;
                indexable_27 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 285f, 315f, 360f);
                let _e256 = indexable_27[(_e253 - 1i)];
                t_6 = ((_e244 - _e248) / max((_e252 - _e256), 0.000001f));
                let _e260 = (*_ix_ys_2);
                let _e261 = i_3;
                indexable_28 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
                let _e265 = indexable_28[_e260][(_e261 - 1i)];
                let _e266 = (*_ix_ys_2);
                let _e267 = i_3;
                indexable_29 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
                let _e270 = indexable_29[_e266][_e267];
                let _e271 = t_6;
                return mix(_e265, _e270, _e271);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e273 = i_3;
            i_3 = (_e273 + 1i);
        }
    }
    let _e275 = (*_ix_ys_2);
    let _e276 = (*n_3);
    indexable_30 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
    let _e280 = indexable_30[_e275][(_e276 - 1i)];
    return _e280;
}

fn fxInterp_u0028_f1_u003b_i1_u003b_i1_u003b(x_6: ptr<function, f32>, _ix_ys_3: ptr<function, i32>, n_4: ptr<function, i32>) -> f32 {
    var indexable_31: array<array<f32, 10>, 6>;
    var i_4: i32;
    var indexable_32: array<f32, 10>;
    var t_7: f32;
    var indexable_33: array<f32, 10>;
    var indexable_34: array<f32, 10>;
    var indexable_35: array<f32, 10>;
    var indexable_36: array<array<f32, 10>, 6>;
    var indexable_37: array<array<f32, 10>, 6>;
    var indexable_38: array<array<f32, 10>, 6>;

    let _e230 = (*x_6);
    if (_e230 <= 0f) {
        let _e232 = (*_ix_ys_3);
        indexable_31 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
        let _e235 = indexable_31[_e232][0i];
        return _e235;
    }
    i_4 = 1i;
    loop {
        let _e236 = i_4;
        let _e237 = (*n_4);
        if (_e236 < _e237) {
            let _e239 = (*x_6);
            let _e240 = i_4;
            indexable_32 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 280f, 320f, 360f);
            let _e242 = indexable_32[_e240];
            if (_e239 <= _e242) {
                let _e244 = (*x_6);
                let _e245 = i_4;
                indexable_33 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 280f, 320f, 360f);
                let _e248 = indexable_33[(_e245 - 1i)];
                let _e250 = i_4;
                indexable_34 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 280f, 320f, 360f);
                let _e252 = indexable_34[_e250];
                let _e253 = i_4;
                indexable_35 = array<f32, 10>(0f, 40f, 70f, 100f, 160f, 200f, 240f, 280f, 320f, 360f);
                let _e256 = indexable_35[(_e253 - 1i)];
                t_7 = ((_e244 - _e248) / max((_e252 - _e256), 0.000001f));
                let _e260 = (*_ix_ys_3);
                let _e261 = i_4;
                indexable_36 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
                let _e265 = indexable_36[_e260][(_e261 - 1i)];
                let _e266 = (*_ix_ys_3);
                let _e267 = i_4;
                indexable_37 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
                let _e270 = indexable_37[_e266][_e267];
                let _e271 = t_7;
                return mix(_e265, _e270, _e271);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e273 = i_4;
            i_4 = (_e273 + 1i);
        }
    }
    let _e275 = (*_ix_ys_3);
    let _e276 = (*n_4);
    indexable_38 = array<array<f32, 10>, 6>(array<f32, 10>(8f, 16f, 24f, 182f, 188f, 196f, 210f, 250f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f), array<f32, 10>(8f, 16f, 24f, 262f, 262f, 256f, 254f, 272f, 322f, 368f), array<f32, 10>(8f, 16f, 24f, 30f, 20f, 8f, -6f, -14f, -6f, 8f), array<f32, 10>(8f, 16f, 30f, 120f, 134f, 146f, 152f, 166f, 350f, 368f), array<f32, 10>(8f, 16f, 24f, 150f, 158f, 168f, 176f, 190f, 346f, 368f));
    let _e280 = indexable_38[_e275][(_e276 - 1i)];
    return _e280;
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

    let _e227 = (*s_2)[0u];
    let _e229 = (*s_2)[1u];
    let _e231 = (*s_2)[2u];
    mx = max(_e227, max(_e229, _e231));
    let _e235 = (*s_2)[0u];
    let _e237 = (*s_2)[1u];
    let _e239 = (*s_2)[2u];
    mn = min(_e235, min(_e237, _e239));
    let _e242 = mx;
    let _e243 = mn;
    d = ((_e242 - _e243) + 0.000001f);
    let _e246 = mx;
    let _e248 = (*s_2)[0u];
    if (_e246 == _e248) {
        let _e251 = (*s_2)[1u];
        let _e253 = (*s_2)[2u];
        let _e255 = d;
        param_21 = (((_e251 - _e253) / _e255) + 6f);
        param_22 = 6f;
        let _e258 = fmod_u0028_f1_u003b_f1_u003b((&param_21), (&param_22));
        h_1 = _e258;
    } else {
        let _e259 = mx;
        let _e261 = (*s_2)[1u];
        if (_e259 == _e261) {
            let _e264 = (*s_2)[2u];
            let _e266 = (*s_2)[0u];
            let _e268 = d;
            h_1 = (((_e264 - _e266) / _e268) + 2f);
        } else {
            let _e272 = (*s_2)[0u];
            let _e274 = (*s_2)[1u];
            let _e276 = d;
            h_1 = (((_e272 - _e274) / _e276) + 4f);
        }
    }
    let _e279 = mx;
    if (_e279 > 0.000001f) {
        let _e281 = mx;
        let _e282 = mn;
        let _e284 = mx;
        local_5 = ((_e281 - _e282) / (_e284 + 0.000001f));
    } else {
        local_5 = 0f;
    }
    let _e287 = local_5;
    sat = _e287;
    let _e288 = h_1;
    let _e290 = sat;
    let _e291 = mx;
    return vec3<f32>((_e288 * 60f), _e290, _e291);
}

fn fxPal_u0028_() -> i32 {
    let _e219 = unnamed.B_U.pal;
    return clamp(i32((_e219 + 0.5f)), 0i, 5i);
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
    var indexable_39: array<vec3<f32>, 6>;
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
    var indexable_40: array<vec3<f32>, 6>;
    var indexable_41: array<vec3<f32>, 6>;
    var phi_1090_: bool;

    let _e284 = gl_GlobalInvocationID_1;
    gid = _e284.xy;
    let _e287 = gid[0u];
    let _e288 = textureDimensions(T_outT);
    let _e292 = (_e287 >= bitcast<u32>(vec2<i32>(_e288).x));
    phi_1090_ = _e292;
    if !(_e292) {
        let _e295 = gid[1u];
        let _e296 = textureDimensions(T_outT);
        phi_1090_ = (_e295 >= bitcast<u32>(vec2<i32>(_e296).y));
    }
    let _e302 = phi_1090_;
    if _e302 {
        return;
    }
    let _e303 = fxPal_u0028_();
    p = _e303;
    let _e304 = p;
    term = (_e304 == 5i);
    let _e306 = gid;
    let _e310 = textureDimensions(T_outT);
    let _e315 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e306) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e310).x)), f32(bitcast<u32>(vec2<i32>(_e315).y))));
    let _e322 = gid;
    let _e324 = textureLoad(T_sT, bitcast<vec2<i32>>(_e322), 0i);
    s_3 = _e324.xyz;
    let _e326 = uv;
    let _e327 = textureSampleLevel(T_sbT, fxLin, _e326, 0f);
    sb = _e327.xyz;
    let _e330 = s_3[0u];
    let _e332 = s_3[1u];
    let _e334 = s_3[2u];
    vv = max(_e330, max(_e332, _e334));
    let _e337 = sb;
    param_23 = _e337;
    let _e338 = fxRgb2Hsv_u0028_vf3_u003b((&param_23));
    hsb = _e338;
    let _e340 = hsb[0u];
    h0_ = _e340;
    let _e341 = h0_;
    hh = _e341;
    let _e343 = hsb[1u];
    ss = _e343;
    let _e344 = p;
    if (_e344 == 0i) {
        let _e346 = p;
        let _e347 = hh;
        param_24 = _e347;
        param_25 = _e346;
        param_26 = 10i;
        let _e348 = fxInterp_u0028_f1_u003b_i1_u003b_i1_u003b((&param_24), (&param_25), (&param_26));
        local_6 = _e348;
    } else {
        let _e349 = p;
        let _e350 = hh;
        param_27 = _e350;
        param_28 = _e349;
        param_29 = 10i;
        let _e351 = fxInterp_1_u0028_f1_u003b_i1_u003b_i1_u003b((&param_27), (&param_28), (&param_29));
        local_6 = _e351;
    }
    let _e352 = local_6;
    tgt = _e352;
    let _e353 = tgt;
    let _e354 = hh;
    param_30 = ((_e353 - _e354) + 540f);
    param_31 = 360f;
    let _e357 = fmod_u0028_f1_u003b_f1_u003b((&param_30), (&param_31));
    d_1 = (_e357 - 180f);
    let _e359 = hh;
    let _e360 = p;
    let _e363 = d_1;
    hh = (_e359 + (select(0.92f, 0.75f, (_e360 == 0i)) * _e363));
    let _e366 = ss;
    neu = clamp((1f - (_e366 / 0.09f)), 0f, 1f);
    let _e370 = ss;
    ss = (1f - pow((1f - clamp(_e370, 0f, 1f)), 3.8f));
    let _e375 = p;
    let _e377 = p;
    let _e380 = term;
    if (((_e375 == 1i) || (_e377 == 4i)) || _e380) {
        param_32 = 268f;
        param_33 = 294f;
        let _e382 = h0_;
        param_34 = _e382;
        let _e383 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_32), (&param_33), (&param_34));
        param_35 = 306f;
        param_36 = 334f;
        let _e385 = h0_;
        param_37 = _e385;
        let _e386 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_35), (&param_36), (&param_37));
        let _e390 = ss;
        ss = (_e390 * (1f - ((0.9f * _e383) * (1f - _e386))));
    }
    let _e392 = p;
    if (_e392 > 0i) {
        param_38 = 66f;
        param_39 = 78f;
        let _e394 = h0_;
        param_40 = _e394;
        let _e395 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_38), (&param_39), (&param_40));
        param_41 = 94f;
        param_42 = 108f;
        let _e397 = h0_;
        param_43 = _e397;
        let _e398 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_41), (&param_42), (&param_43));
        let _e402 = ss;
        ss = (_e402 * (1f - ((0.85f * _e395) * (1f - _e398))));
    }
    let _e404 = term;
    if _e404 {
        param_44 = 60f;
        param_45 = 85f;
        let _e405 = h0_;
        param_46 = _e405;
        let _e406 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_44), (&param_45), (&param_46));
        param_47 = 300f;
        param_48 = 325f;
        let _e408 = h0_;
        param_49 = _e408;
        let _e409 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_47), (&param_48), (&param_49));
        warm = max((1f - _e406), _e409);
        let _e411 = vv;
        let _e414 = sb[0u];
        let _e416 = sb[1u];
        let _e418 = sb[2u];
        vg = clamp(((0.6f * _e411) + (0.4f * max(_e414, max(_e416, _e418)))), 0f, 1f);
        let _e424 = warm;
        if (_e424 > 0.5f) {
            let _e426 = vg;
            param_50 = _e426;
            param_51 = 7i;
            let _e427 = fxInterp_2_u0028_f1_u003b_i1_u003b((&param_50), (&param_51));
            hh = _e427;
        }
        let _e428 = warm;
        param_52 = 0.72f;
        param_53 = 1f;
        let _e430 = vg;
        param_54 = _e430;
        let _e431 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_52), (&param_53), (&param_54));
        let _e434 = ss;
        ss = (_e434 * (1f - ((0.55f * _e428) * _e431)));
    }
    let _e436 = ss;
    let _e438 = hh;
    param_55 = _e438;
    param_56 = clamp(_e436, 0f, 1f);
    let _e439 = vv;
    param_57 = _e439;
    let _e440 = fxHsv2Rgb_u0028_f1_u003b_f1_u003b_f1_u003b((&param_55), (&param_56), (&param_57));
    r_1 = _e440;
    let _e441 = vv;
    let _e445 = term;
    hiw = (clamp(((_e441 - 0.52f) / 0.48f), 0f, 1f) * select(0.8f, 0.15f, _e445));
    let _e448 = r_1;
    let _e449 = hiw;
    let _e452 = p;
    indexable_39 = array<vec3<f32>, 6>(vec3<f32>(1f, 0.8f, 0.58f), vec3<f32>(1f, 0.84f, 0.6f), vec3<f32>(1f, 0.78f, 0.72f), vec3<f32>(1f, 0.76f, 0.42f), vec3<f32>(1f, 0.88f, 0.56f), vec3<f32>(1f, 0.84f, 0.6f));
    let _e454 = indexable_39[_e452];
    let _e455 = vv;
    let _e457 = hiw;
    r_1 = ((_e448 * (1f - _e449)) + ((_e454 * _e455) * _e457));
    let _e460 = r_1;
    param_58 = _e460;
    let _e461 = fxRgb2Lab_u0028_vf3_u003b((&param_58));
    lab_1 = _e461;
    let _e463 = lab_1[0u];
    let _e467 = lab_1[0u];
    mw = (clamp((_e463 / 12f), 0f, 1f) * clamp(((80f - _e467) / 25f), 0f, 1f));
    let _e472 = mw;
    let _e475 = lab_1;
    let _e477 = (_e475.yz * (1f + (0.55f * _e472)));
    lab_1[1u] = _e477.x;
    lab_1[2u] = _e477.y;
    let _e482 = p;
    let _e484 = lab_1[0u];
    param_59 = _e484;
    param_60 = _e482;
    param_61 = 7i;
    let _e485 = fxInterp_3_u0028_f1_u003b_i1_u003b_i1_u003b((&param_59), (&param_60), (&param_61));
    let _e486 = neu;
    let _e489 = lab_1[1u];
    lab_1[1u] = (_e489 + (_e485 * _e486));
    let _e492 = p;
    let _e494 = lab_1[0u];
    param_62 = _e494;
    param_63 = _e492;
    param_64 = 7i;
    let _e495 = fxInterp_4_u0028_f1_u003b_i1_u003b_i1_u003b((&param_62), (&param_63), (&param_64));
    let _e496 = neu;
    let _e499 = lab_1[2u];
    lab_1[2u] = (_e499 + (_e495 * _e496));
    let _e502 = lab_1;
    param_65 = _e502;
    let _e503 = fxLab2Rgb_u0028_vf3_u003b((&param_65));
    r_1 = _e503;
    let _e504 = p;
    indexable_40 = array<vec3<f32>, 6>(vec3<f32>(0.025f, 0.03f, 0.06f), vec3<f32>(0.022f, 0.04f, 0.045f), vec3<f32>(0.04f, 0.024f, 0.066f), vec3<f32>(0.048f, 0.024f, 0.022f), vec3<f32>(0.024f, 0.044f, 0.032f), vec3<f32>(0.022f, 0.04f, 0.045f));
    let _e506 = indexable_40[_e504];
    let _e507 = p;
    indexable_41 = array<vec3<f32>, 6>(vec3<f32>(0.025f, 0.03f, 0.06f), vec3<f32>(0.022f, 0.04f, 0.045f), vec3<f32>(0.04f, 0.024f, 0.066f), vec3<f32>(0.048f, 0.024f, 0.022f), vec3<f32>(0.024f, 0.044f, 0.032f), vec3<f32>(0.022f, 0.04f, 0.045f));
    let _e509 = indexable_41[_e507];
    let _e512 = r_1;
    r_1 = (_e506 + ((vec3(1f) - _e509) * _e512));
    let _e515 = gid;
    let _e517 = r_1;
    textureStore(T_outT, bitcast<vec2<i32>>(_e515), vec4<f32>(_e517.x, _e517.y, _e517.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
