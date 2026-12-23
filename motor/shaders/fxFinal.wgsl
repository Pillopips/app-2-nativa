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

struct Trozo {
    TILE: vec4<u32>,
    FULL: vec4<u32>,
}

struct BB1_ {
    B_isHDR: f32,
}

@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(6)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(2)
var T_noiseT: texture_2d<f32>;
@group(2) @binding(1)
var fxRep: sampler;
@group(0) @binding(7)
var T_ugT: texture_2d<f32>;
@group(2) @binding(2)
var fxGrainS: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(3) @binding(0)
var<uniform> unnamed_1: Trozo;
@group(0) @binding(0)
var T_fxT: texture_2d<f32>;
@group(0) @binding(1)
var T_origT: texture_2d<f32>;
@group(0) @binding(5)
var T_workT: texture_2d<f32>;
@group(0) @binding(3)
var T_dstT: texture_storage_2d<rgba16float,write>;
@group(1) @binding(1)
var<storage> unnamed_2: BB1_;
@group(0) @binding(4)
var T_hdrT: texture_storage_2d<rgba16float,write>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e211 = (*x);
    let _e212 = (*a);
    let _e214 = (*b);
    let _e215 = (*a);
    t = clamp(((_e211 - _e212) / (_e214 - _e215)), 0f, 1f);
    let _e219 = t;
    let _e220 = t;
    let _e222 = t;
    return ((_e219 * _e220) * (3f - (2f * _e222)));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e210 = (*a_1);
    let _e211 = (*b_1);
    let _e212 = (*c);
    return select(_e210, _e211, _e212);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e209 = (*a_2);
    let _e210 = (*b_2);
    return (_e209 <= _e210);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e215 = (*c_1);
    lo = (_e215 / vec3(12.92f));
    let _e218 = (*c_1);
    hi = pow(((max(_e218, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e225 = (*c_1);
    param = _e225;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e226 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e227 = hi;
    param_2 = _e227;
    let _e228 = lo;
    param_3 = _e228;
    param_4 = _e226;
    let _e229 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e229;
}

fn fxTonalW_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e214 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e214));
    let _e217 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e217);
    let _e219 = ws;
    let _e221 = wh;
    wm = max(((1f - _e219) - _e221), 0f);
    let _e224 = (*gs);
    let _e225 = ws;
    let _e227 = (*gm);
    let _e228 = wm;
    let _e231 = (*gh);
    let _e232 = wh;
    return (((_e224 * _e225) + (_e227 * _e228)) + (_e231 * _e232));
}

fn fxGrainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i: i32;
    var indexable: array<f32, 33>;
    var indexable_1: array<f32, 33>;

    let _e212 = (*l_1);
    x_1 = (clamp(_e212, 0f, 1f) * 32f);
    let _e215 = x_1;
    i = i32(min(floor(_e215), 31f));
    let _e219 = i;
    indexable = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e221 = indexable[_e219];
    let _e222 = i;
    indexable_1 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e225 = indexable_1[(_e222 + 1i)];
    let _e226 = x_1;
    let _e227 = i;
    return mix(_e221, _e225, (_e226 - f32(_e227)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, c_2: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e210 = (*a_3);
    let _e211 = (*b_3);
    let _e212 = (*c_2);
    return select(_e210, _e211, _e212);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_4: ptr<function, vec2<f32>>, b_4: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e209 = (*a_4);
    let _e210 = (*b_4);
    return (_e209 >= _e210);
}

fn fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<bool>;

    let _e217 = (*uv);
    let _e218 = (*cell);
    f = (_e217 - _e218);
    let _e220 = (*cell);
    let _e222 = (*cell);
    let _e224 = (*cell);
    let _e226 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e220, vec2<f32>(127.1f, 311.7f)), dot(_e222, vec2<f32>(269.5f, 183.3f)), dot(_e224, vec2<f32>(419.2f, 371.9f)), dot(_e226, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e232 = f;
    let _e233 = f;
    let _e236 = h;
    param_5 = _e236.xy;
    param_6 = vec2<f32>(0.5f, 0.5f);
    let _e238 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_5), (&param_6));
    param_7 = vec2<f32>(0f, 0f);
    param_8 = vec2<f32>(1f, 1f);
    param_9 = _e238;
    let _e239 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_7), (&param_8), (&param_9));
    let _e241 = h;
    f = (mix(_e232, (vec2(1f) - _e233), _e239) + _e241.zw);
    let _e244 = f;
    let _e245 = (*lod);
    let _e246 = textureSampleLevel(T_ugT, fxGrainS, _e244, _e245);
    return _e246;
}

fn fxGrainFetch_u0028_vf2_u003b_f1_u003b(uv_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>) -> vec4<f32> {
    var cell_1: vec2<f32>;
    var f_1: vec2<f32>;
    var nb: vec2<f32>;
    var w1_: vec2<f32>;
    var param_10: vec2<f32>;
    var param_11: vec2<f32>;
    var param_12: f32;
    var w0_: vec2<f32>;
    var wa: f32;
    var wb: f32;
    var wc: f32;
    var wd: f32;
    var r: vec4<f32>;
    var param_13: vec2<f32>;
    var param_14: vec2<f32>;
    var param_15: f32;
    var param_16: vec2<f32>;
    var param_17: vec2<f32>;
    var param_18: f32;
    var param_19: vec2<f32>;
    var param_20: vec2<f32>;
    var param_21: f32;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: f32;

    let _e234 = (*uv_1);
    cell_1 = floor(_e234);
    let _e236 = (*uv_1);
    let _e237 = cell_1;
    f_1 = (_e236 - _e237);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e240 = f_1[0u];
    if (_e240 < 0.07f) {
        nb[0u] = -1f;
        let _e244 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e244 / 0.07f)));
    } else {
        let _e250 = f_1[0u];
        if (_e250 > 0.93f) {
            nb[0u] = 1f;
            let _e254 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e254) / 0.07f)));
        }
    }
    let _e261 = f_1[1u];
    if (_e261 < 0.07f) {
        nb[1u] = -1f;
        let _e265 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e265 / 0.07f)));
    } else {
        let _e271 = f_1[1u];
        if (_e271 > 0.93f) {
            nb[1u] = 1f;
            let _e275 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e275) / 0.07f)));
        }
    }
    let _e281 = w1_;
    let _e282 = w1_;
    let _e284 = w1_;
    w1_ = ((_e281 * _e282) * (vec2(3f) - (_e284 * 2f)));
    let _e290 = w1_[0u];
    let _e292 = w1_[1u];
    if ((_e290 + _e292) == 0f) {
        let _e295 = (*uv_1);
        param_10 = _e295;
        let _e296 = cell_1;
        param_11 = _e296;
        let _e297 = (*lod_1);
        param_12 = _e297;
        let _e298 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_10), (&param_11), (&param_12));
        return _e298;
    }
    let _e299 = w1_;
    w0_ = (vec2(1f) - _e299);
    let _e303 = w0_[0u];
    let _e305 = w0_[1u];
    wa = (_e303 * _e305);
    let _e308 = w1_[0u];
    let _e310 = w0_[1u];
    wb = (_e308 * _e310);
    let _e313 = w0_[0u];
    let _e315 = w1_[1u];
    wc = (_e313 * _e315);
    let _e318 = w1_[0u];
    let _e320 = w1_[1u];
    wd = (_e318 * _e320);
    let _e322 = wa;
    let _e323 = (*uv_1);
    param_13 = _e323;
    let _e324 = cell_1;
    param_14 = _e324;
    let _e325 = (*lod_1);
    param_15 = _e325;
    let _e326 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_13), (&param_14), (&param_15));
    r = (_e326 * _e322);
    let _e328 = wb;
    if (_e328 > 0f) {
        let _e330 = wb;
        let _e331 = cell_1;
        let _e333 = nb[0u];
        let _e336 = (*uv_1);
        param_16 = _e336;
        param_17 = (_e331 + vec2<f32>(_e333, 0f));
        let _e337 = (*lod_1);
        param_18 = _e337;
        let _e338 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_16), (&param_17), (&param_18));
        let _e340 = r;
        r = (_e340 + (_e338 * _e330));
    }
    let _e342 = wc;
    if (_e342 > 0f) {
        let _e344 = wc;
        let _e345 = cell_1;
        let _e347 = nb[1u];
        let _e350 = (*uv_1);
        param_19 = _e350;
        param_20 = (_e345 + vec2<f32>(0f, _e347));
        let _e351 = (*lod_1);
        param_21 = _e351;
        let _e352 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_19), (&param_20), (&param_21));
        let _e354 = r;
        r = (_e354 + (_e352 * _e344));
    }
    let _e356 = wd;
    if (_e356 > 0f) {
        let _e358 = wd;
        let _e359 = cell_1;
        let _e360 = nb;
        let _e362 = (*uv_1);
        param_22 = _e362;
        param_23 = (_e359 + _e360);
        let _e363 = (*lod_1);
        param_24 = _e363;
        let _e364 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_22), (&param_23), (&param_24));
        let _e366 = r;
        r = (_e366 + (_e364 * _e358));
    }
    let _e368 = r;
    let _e369 = wa;
    let _e370 = wa;
    let _e372 = wb;
    let _e373 = wb;
    let _e376 = wc;
    let _e377 = wc;
    let _e380 = wd;
    let _e381 = wd;
    return (_e368 * inverseSqrt(((((_e369 * _e370) + (_e372 * _e373)) + (_e376 * _e377)) + (_e380 * _e381))));
}

fn fxPal_u0028_() -> i32 {
    let _e209 = unnamed.B_U.pal;
    return clamp(i32((_e209 + 0.5f)), 0i, 5i);
}

fn fxInterp_2_u0028_f1_u003b_i1_u003b(x_2: ptr<function, f32>, n: ptr<function, i32>) -> f32 {
    var i_1: i32;
    var indexable_2: array<f32, 10>;
    var t_1: f32;
    var indexable_3: array<f32, 10>;
    var indexable_4: array<f32, 10>;
    var indexable_5: array<f32, 10>;
    var indexable_6: array<f32, 10>;
    var indexable_7: array<f32, 10>;
    var indexable_8: array<f32, 10>;

    let _e218 = (*x_2);
    if (_e218 <= 0f) {
        return 7.2f;
    }
    i_1 = 1i;
    loop {
        let _e220 = i_1;
        let _e221 = (*n);
        if (_e220 < _e221) {
            let _e223 = (*x_2);
            let _e224 = i_1;
            indexable_2 = array<f32, 10>(0f, 16f, 28f, 45f, 67f, 95f, 125f, 157f, 190f, 235f);
            let _e226 = indexable_2[_e224];
            if (_e223 <= _e226) {
                let _e228 = (*x_2);
                let _e229 = i_1;
                indexable_3 = array<f32, 10>(0f, 16f, 28f, 45f, 67f, 95f, 125f, 157f, 190f, 235f);
                let _e232 = indexable_3[(_e229 - 1i)];
                let _e234 = i_1;
                indexable_4 = array<f32, 10>(0f, 16f, 28f, 45f, 67f, 95f, 125f, 157f, 190f, 235f);
                let _e236 = indexable_4[_e234];
                let _e237 = i_1;
                indexable_5 = array<f32, 10>(0f, 16f, 28f, 45f, 67f, 95f, 125f, 157f, 190f, 235f);
                let _e240 = indexable_5[(_e237 - 1i)];
                t_1 = ((_e228 - _e232) / max((_e236 - _e240), 0.000001f));
                let _e244 = i_1;
                indexable_6 = array<f32, 10>(7.2f, 10.8f, 18f, 26f, 30.5f, 31.5f, 31.5f, 28f, 24.5f, 18f);
                let _e247 = indexable_6[(_e244 - 1i)];
                let _e248 = i_1;
                indexable_7 = array<f32, 10>(7.2f, 10.8f, 18f, 26f, 30.5f, 31.5f, 31.5f, 28f, 24.5f, 18f);
                let _e250 = indexable_7[_e248];
                let _e251 = t_1;
                return mix(_e247, _e250, _e251);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e253 = i_1;
            i_1 = (_e253 + 1i);
        }
    }
    let _e255 = (*n);
    indexable_8 = array<f32, 10>(7.2f, 10.8f, 18f, 26f, 30.5f, 31.5f, 31.5f, 28f, 24.5f, 18f);
    let _e258 = indexable_8[(_e255 - 1i)];
    return _e258;
}

fn fxInterp_1_u0028_f1_u003b_i1_u003b(x_3: ptr<function, f32>, n_1: ptr<function, i32>) -> f32 {
    var i_2: i32;
    var indexable_9: array<f32, 10>;
    var t_2: f32;
    var indexable_10: array<f32, 10>;
    var indexable_11: array<f32, 10>;
    var indexable_12: array<f32, 10>;
    var indexable_13: array<f32, 10>;
    var indexable_14: array<f32, 10>;
    var indexable_15: array<f32, 10>;

    let _e218 = (*x_3);
    if (_e218 <= 0f) {
        return 4f;
    }
    i_2 = 1i;
    loop {
        let _e220 = i_2;
        let _e221 = (*n_1);
        if (_e220 < _e221) {
            let _e223 = (*x_3);
            let _e224 = i_2;
            indexable_9 = array<f32, 10>(0f, 8f, 22f, 40f, 65f, 100f, 145f, 195f, 240f, 255f);
            let _e226 = indexable_9[_e224];
            if (_e223 <= _e226) {
                let _e228 = (*x_3);
                let _e229 = i_2;
                indexable_10 = array<f32, 10>(0f, 8f, 22f, 40f, 65f, 100f, 145f, 195f, 240f, 255f);
                let _e232 = indexable_10[(_e229 - 1i)];
                let _e234 = i_2;
                indexable_11 = array<f32, 10>(0f, 8f, 22f, 40f, 65f, 100f, 145f, 195f, 240f, 255f);
                let _e236 = indexable_11[_e234];
                let _e237 = i_2;
                indexable_12 = array<f32, 10>(0f, 8f, 22f, 40f, 65f, 100f, 145f, 195f, 240f, 255f);
                let _e240 = indexable_12[(_e237 - 1i)];
                t_2 = ((_e228 - _e232) / max((_e236 - _e240), 0.000001f));
                let _e244 = i_2;
                indexable_13 = array<f32, 10>(4f, 7f, 13f, 18f, 19f, 18.8f, 17f, 15f, 13f, 10f);
                let _e247 = indexable_13[(_e244 - 1i)];
                let _e248 = i_2;
                indexable_14 = array<f32, 10>(4f, 7f, 13f, 18f, 19f, 18.8f, 17f, 15f, 13f, 10f);
                let _e250 = indexable_14[_e248];
                let _e251 = t_2;
                return mix(_e247, _e250, _e251);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e253 = i_2;
            i_2 = (_e253 + 1i);
        }
    }
    let _e255 = (*n_1);
    indexable_15 = array<f32, 10>(4f, 7f, 13f, 18f, 19f, 18.8f, 17f, 15f, 13f, 10f);
    let _e258 = indexable_15[(_e255 - 1i)];
    return _e258;
}

fn fxInterp_u0028_f1_u003b_i1_u003b(x_4: ptr<function, f32>, n_2: ptr<function, i32>) -> f32 {
    var i_3: i32;
    var indexable_16: array<f32, 8>;
    var t_3: f32;
    var indexable_17: array<f32, 8>;
    var indexable_18: array<f32, 8>;
    var indexable_19: array<f32, 8>;
    var indexable_20: array<f32, 8>;
    var indexable_21: array<f32, 8>;
    var indexable_22: array<f32, 8>;

    let _e218 = (*x_4);
    if (_e218 <= 0f) {
        return 9f;
    }
    i_3 = 1i;
    loop {
        let _e220 = i_3;
        let _e221 = (*n_2);
        if (_e220 < _e221) {
            let _e223 = (*x_4);
            let _e224 = i_3;
            indexable_16 = array<f32, 8>(0f, 0.1f, 0.2f, 0.4f, 0.55f, 0.75f, 0.95f, 1f);
            let _e226 = indexable_16[_e224];
            if (_e223 <= _e226) {
                let _e228 = (*x_4);
                let _e229 = i_3;
                indexable_17 = array<f32, 8>(0f, 0.1f, 0.2f, 0.4f, 0.55f, 0.75f, 0.95f, 1f);
                let _e232 = indexable_17[(_e229 - 1i)];
                let _e234 = i_3;
                indexable_18 = array<f32, 8>(0f, 0.1f, 0.2f, 0.4f, 0.55f, 0.75f, 0.95f, 1f);
                let _e236 = indexable_18[_e234];
                let _e237 = i_3;
                indexable_19 = array<f32, 8>(0f, 0.1f, 0.2f, 0.4f, 0.55f, 0.75f, 0.95f, 1f);
                let _e240 = indexable_19[(_e237 - 1i)];
                t_3 = ((_e228 - _e232) / max((_e236 - _e240), 0.000001f));
                let _e244 = i_3;
                indexable_20 = array<f32, 8>(9f, 12f, 13.5f, 13f, 10f, 7.5f, 5f, 3f);
                let _e247 = indexable_20[(_e244 - 1i)];
                let _e248 = i_3;
                indexable_21 = array<f32, 8>(9f, 12f, 13.5f, 13f, 10f, 7.5f, 5f, 3f);
                let _e250 = indexable_21[_e248];
                let _e251 = t_3;
                return mix(_e247, _e250, _e251);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e253 = i_3;
            i_3 = (_e253 + 1i);
        }
    }
    let _e255 = (*n_2);
    indexable_22 = array<f32, 8>(9f, 12f, 13.5f, 13f, 10f, 7.5f, 5f, 3f);
    let _e258 = indexable_22[(_e255 - 1i)];
    return _e258;
}

fn fxPaperGrain_u0028_vf2_u003b_f1_u003b_f1_u003b(p: ptr<function, vec2<f32>>, gs_1: ptr<function, f32>, lod_2: ptr<function, f32>) -> f32 {
    var plain: f32;
    var s: vec2<f32>;
    var i_4: vec2<f32>;
    var f_2: vec2<f32>;
    var r_1: vec2<f32>;
    var w0_1: vec2<f32>;
    var w3_: vec2<f32>;
    var w1_1: vec2<f32>;
    var w2_: vec2<f32>;
    var g0_: vec2<f32>;
    var g1_: vec2<f32>;
    var a_5: vec2<f32>;
    var b_5: vec2<f32>;
    var soft: f32;
    var fine: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;

    let _e231 = (*p);
    let _e234 = (*lod_2);
    let _e235 = textureSampleLevel(T_noiseT, fxRep, (_e231 / vec2(2048f)), _e234);
    plain = _e235.x;
    let _e237 = (*gs_1);
    if (_e237 > 0.95f) {
        let _e239 = plain;
        return _e239;
    }
    let _e240 = (*p);
    s = (_e240 - vec2(0.5f));
    let _e243 = s;
    i_4 = floor(_e243);
    let _e245 = s;
    let _e246 = i_4;
    f_2 = (_e245 - _e246);
    let _e248 = f_2;
    r_1 = (vec2(1f) - _e248);
    let _e251 = r_1;
    let _e252 = r_1;
    let _e254 = r_1;
    w0_1 = (((_e251 * _e252) * _e254) / vec2(6f));
    let _e258 = f_2;
    let _e259 = f_2;
    let _e261 = f_2;
    w3_ = (((_e258 * _e259) * _e261) / vec2(6f));
    let _e265 = f_2;
    let _e266 = f_2;
    let _e268 = f_2;
    w1_1 = (vec2(0.6666667f) - ((_e265 * _e266) * (vec2(1f) - (_e268 * 0.5f))));
    let _e275 = w0_1;
    let _e278 = w1_1;
    let _e280 = w3_;
    w2_ = (((vec2(1f) - _e275) - _e278) - _e280);
    let _e282 = w0_1;
    let _e283 = w1_1;
    g0_ = (_e282 + _e283);
    let _e285 = w2_;
    let _e286 = w3_;
    g1_ = (_e285 + _e286);
    let _e288 = i_4;
    let _e291 = w1_1;
    let _e292 = g0_;
    a_5 = (((_e288 - vec2(0.5f)) + (_e291 / _e292)) / vec2(2048f));
    let _e297 = i_4;
    let _e300 = w3_;
    let _e301 = g1_;
    b_5 = (((_e297 + vec2(1.5f)) + (_e300 / _e301)) / vec2(2048f));
    let _e307 = g0_[1u];
    let _e309 = g0_[0u];
    let _e310 = a_5;
    let _e311 = textureSampleLevel(T_noiseT, fxRep, _e310, 0f);
    let _e315 = g1_[0u];
    let _e317 = b_5[0u];
    let _e319 = a_5[1u];
    let _e321 = textureSampleLevel(T_noiseT, fxRep, vec2<f32>(_e317, _e319), 0f);
    let _e327 = g1_[1u];
    let _e329 = g0_[0u];
    let _e331 = a_5[0u];
    let _e333 = b_5[1u];
    let _e335 = textureSampleLevel(T_noiseT, fxRep, vec2<f32>(_e331, _e333), 0f);
    let _e339 = g1_[0u];
    let _e340 = b_5;
    let _e341 = textureSampleLevel(T_noiseT, fxRep, _e340, 0f);
    soft = ((_e307 * ((_e309 * _e311.x) + (_e315 * _e321.x))) + (_e327 * ((_e329 * _e335.x) + (_e339 * _e341.x))));
    let _e348 = (*p)[1u];
    let _e350 = (*p)[0u];
    let _e357 = textureSampleLevel(T_noiseT, fxRep, (((vec2<f32>(_e348, _e350) * 1.9f) / vec2(2048f)) + vec2(0.37f)), 0f);
    fine = _e357.x;
    let _e359 = plain;
    let _e360 = soft;
    param_25 = 0.7f;
    param_26 = 0.95f;
    let _e362 = (*gs_1);
    param_27 = _e362;
    let _e363 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
    let _e366 = fine;
    param_28 = 0.52f;
    param_29 = 0.85f;
    let _e368 = (*gs_1);
    param_30 = _e368;
    let _e369 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    return (mix(_e359, (1.12f * _e360), (1f - _e363)) + ((0.68f * _e366) * (1f - _e369)));
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s_1: f32;
    var j: i32;
    var i_5: i32;
    var w: f32;
    var local: f32;

    let _e217 = unnamed.B_U.hasMask;
    if (_e217 < 0.5f) {
        return 0f;
    }
    let _e219 = (*r_2);
    let _e220 = (*r_2);
    let _e223 = unnamed.B_U.workW;
    let _e227 = unnamed.B_U.workH;
    d = vec2<f32>(_e219, ((_e220 * _e223) / _e227));
    s_1 = 0f;
    j = -1i;
    loop {
        let _e230 = j;
        if (_e230 <= 1i) {
            i_5 = -1i;
            loop {
                let _e232 = i_5;
                if (_e232 <= 1i) {
                    let _e234 = i_5;
                    let _e236 = j;
                    if ((_e234 == 0i) && (_e236 == 0i)) {
                        local = 0.2f;
                    } else {
                        let _e239 = i_5;
                        let _e241 = j;
                        local = select(0.075f, 0.125f, ((_e239 == 0i) || (_e241 == 0i)));
                    }
                    let _e245 = local;
                    w = _e245;
                    let _e246 = w;
                    let _e247 = (*uv_2);
                    let _e248 = i_5;
                    let _e250 = j;
                    let _e253 = d;
                    let _e256 = textureSampleLevel(T_maskT, fxLin, (_e247 + (vec2<f32>(f32(_e248), f32(_e250)) * _e253)), 0f);
                    let _e259 = s_1;
                    s_1 = (_e259 + (_e246 * _e256.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e261 = i_5;
                    i_5 = (_e261 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e263 = j;
            j = (_e263 + 1i);
        }
    }
    let _e265 = s_1;
    return clamp(_e265, 0f, 1f);
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_6: u32;
    var phi_153_: bool;

    let _e209 = (*v);
    b_6 = bitcast<u32>(_e209);
    let _e211 = b_6;
    if ((_e211 & 2139095040u) != 2139095040u) {
        let _e214 = (*v);
        return _e214;
    }
    let _e215 = b_6;
    let _e217 = ((_e215 & 8388607u) == 0u);
    phi_153_ = _e217;
    if _e217 {
        let _e218 = b_6;
        phi_153_ = ((_e218 >> u32(31i)) == 0u);
    }
    let _e223 = phi_153_;
    return select(0f, 1f, _e223);
}

fn fxClean_u0028_vf3_u003b(c_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;

    let _e212 = (*c_3)[0u];
    param_31 = _e212;
    let _e213 = fxClean1_u0028_f1_u003b((&param_31));
    let _e215 = (*c_3)[1u];
    param_32 = _e215;
    let _e216 = fxClean1_u0028_f1_u003b((&param_32));
    let _e218 = (*c_3)[2u];
    param_33 = _e218;
    let _e219 = fxClean1_u0028_f1_u003b((&param_33));
    return vec3<f32>(_e213, _e216, _e219);
}

fn main_1() {
    var gid: vec2<u32>;
    var sz: vec2<f32>;
    var uv_3: vec2<f32>;
    var print: bool;
    var dv: vec2<f32>;
    var ofs: vec2<f32>;
    var r_3: vec3<f32>;
    var q: vec2<f32>;
    var rr: f32;
    var o0_: vec3<f32>;
    var param_34: vec3<f32>;
    var pf: f32;
    var param_35: vec2<f32>;
    var param_36: f32;
    var keep: f32;
    var d_1: f32;
    var param_37: vec3<f32>;
    var refW: f32;
    var gs_2: f32;
    var local_1: f32;
    var q_1: vec2<f32>;
    var lod_3: f32;
    var n_3: f32;
    var local_2: f32;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: f32;
    var amp: f32;
    var param_41: f32;
    var param_42: i32;
    var param_43: f32;
    var param_44: i32;
    var param_45: f32;
    var param_46: i32;
    var indexable_23: array<f32, 6>;
    var pp: vec2<f32>;
    var cell_2: vec2<f32>;
    var h_1: vec4<f32>;
    var rad: f32;
    var dd: f32;
    var param_47: vec3<f32>;
    var lum: f32;
    var gt: vec4<f32>;
    var param_48: vec2<f32>;
    var param_49: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_50: f32;
    var param_51: f32;
    var param_52: f32;
    var param_53: f32;
    var param_54: f32;
    var param_55: f32;
    var param_56: f32;
    var param_57: f32;
    var param_58: vec3<f32>;
    var h_2: vec3<f32>;
    var param_59: vec3<f32>;
    var param_60: f32;
    var param_61: f32;
    var param_62: f32;
    var phi_1160_: bool;
    var phi_1190_: bool;

    let _e268 = gl_GlobalInvocationID_1;
    let _e271 = unnamed_1.TILE;
    gid = (_e268.xy + _e271.xy);
    let _e275 = gid[0u];
    let _e278 = unnamed_1.FULL[0u];
    let _e279 = (_e275 >= _e278);
    phi_1160_ = _e279;
    if !(_e279) {
        let _e282 = gid[1u];
        let _e285 = unnamed_1.FULL[1u];
        phi_1160_ = (_e282 >= _e285);
    }
    let _e288 = phi_1160_;
    if _e288 {
        return;
    }
    let _e291 = unnamed_1.FULL[0u];
    let _e295 = unnamed_1.FULL[1u];
    sz = vec2<f32>(f32(_e291), f32(_e295));
    let _e298 = gid;
    let _e302 = sz;
    uv_3 = ((vec2<f32>(_e298) + vec2(0.5f)) / _e302);
    let _e306 = unnamed.B_U.kind;
    let _e307 = (_e306 > 0.5f);
    phi_1190_ = _e307;
    if _e307 {
        let _e310 = unnamed.B_U.kind;
        phi_1190_ = (_e310 < 1.5f);
    }
    let _e313 = phi_1190_;
    print = _e313;
    let _e314 = print;
    if !(_e314) {
        let _e316 = uv_3;
        let _e320 = sz[1u];
        let _e322 = sz[0u];
        dv = ((_e316 - vec2(0.5f)) * vec2<f32>(1f, (_e320 / _e322)));
        let _e326 = dv;
        let _e329 = unnamed.B_U.ca;
        let _e332 = sz[0u];
        let _e334 = sz[1u];
        ofs = ((_e326 * _e329) * vec2<f32>(1f, (_e332 / _e334)));
        let _e338 = uv_3;
        let _e339 = ofs;
        let _e341 = textureSampleLevel(T_fxT, fxLin, (_e338 + _e339), 0f);
        r_3[0u] = _e341.x;
        let _e344 = uv_3;
        let _e345 = textureSampleLevel(T_fxT, fxLin, _e344, 0f);
        r_3[1u] = _e345.y;
        let _e348 = uv_3;
        let _e349 = ofs;
        let _e351 = textureSampleLevel(T_fxT, fxLin, (_e348 - _e349), 0f);
        r_3[2u] = _e351.z;
        let _e354 = uv_3;
        q = ((_e354 - vec2(0.5f)) * 2f);
        let _e358 = q;
        rr = (length(_e358) / 1.414f);
        let _e363 = unnamed.B_U.vig;
        let _e364 = rr;
        let _e370 = r_3;
        r_3 = (_e370 * (1f - (_e363 * pow(clamp((_e364 - 0.35f), 0f, 1f), 1.6f))));
    } else {
        let _e372 = uv_3;
        let _e373 = textureSampleLevel(T_fxT, fxLin, _e372, 0f);
        r_3 = _e373.xyz;
    }
    let _e375 = gid;
    let _e378 = unnamed_1.TILE;
    let _e382 = textureLoad(T_origT, (bitcast<vec2<i32>>(_e375) - bitcast<vec2<i32>>(_e378.xy)), 0i);
    param_34 = _e382.xyz;
    let _e384 = fxClean_u0028_vf3_u003b((&param_34));
    o0_ = clamp(_e384, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e386 = uv_3;
    param_35 = _e386;
    param_36 = 0.006f;
    let _e387 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param_35), (&param_36));
    pf = _e387;
    let _e390 = unnamed.B_U.blurAmt;
    let _e392 = pf;
    let _e395 = unnamed.B_U.sharp;
    let _e399 = pf;
    let _e402 = unnamed.B_U.sil;
    keep = (max((1f - _e390), ((_e392 * _e395) * 0.4f)) * (1f - (_e399 * clamp((_e402 * 1.5f), 0f, 1f))));
    let _e408 = keep;
    if (_e408 > 0.001f) {
        let _e410 = o0_;
        let _e411 = uv_3;
        let _e412 = textureSampleLevel(T_workT, fxLin, _e411, 0f);
        param_37 = _e412.xyz;
        let _e414 = fxClean_u0028_vf3_u003b((&param_37));
        d_1 = dot((_e410 - clamp(_e414, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e418 = r_3;
        let _e419 = d_1;
        let _e420 = keep;
        r_3 = clamp((_e418 + vec3(((_e419 * _e420) * 0.85f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e428 = unnamed.B_U.grainRef;
    refW = _e428;
    let _e429 = refW;
    let _e432 = unnamed.B_U.kind;
    if (_e432 < 0.5f) {
        let _e435 = sz[0u];
        local_1 = _e435;
    } else {
        let _e437 = sz[0u];
        let _e439 = sz[1u];
        local_1 = min(_e437, _e439);
    }
    let _e441 = local_1;
    gs_2 = (_e429 / _e441);
    let _e443 = gid;
    let _e445 = gs_2;
    q_1 = ((vec2<f32>(_e443) * _e445) / vec2(2048f));
    let _e449 = gs_2;
    lod_3 = max(0f, log2(_e449));
    let _e452 = print;
    if _e452 {
        let _e453 = gid;
        let _e455 = gs_2;
        param_38 = (vec2<f32>(_e453) * _e455);
        let _e457 = gs_2;
        param_39 = _e457;
        let _e458 = lod_3;
        param_40 = _e458;
        let _e459 = fxPaperGrain_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_38), (&param_39), (&param_40));
        local_2 = _e459;
    } else {
        let _e460 = q_1;
        let _e461 = lod_3;
        let _e462 = textureSampleLevel(T_noiseT, fxRep, _e460, _e461);
        local_2 = _e462.x;
    }
    let _e464 = local_2;
    n_3 = _e464;
    let _e465 = print;
    if _e465 {
        let _e467 = r_3[0u];
        let _e469 = r_3[1u];
        let _e471 = r_3[2u];
        param_41 = clamp(max(_e467, max(_e469, _e471)), 0f, 1f);
        param_42 = 8i;
        let _e475 = fxInterp_u0028_f1_u003b_i1_u003b((&param_41), (&param_42));
        amp = _e475;
    } else {
        let _e478 = unnamed.B_U.kind;
        if (_e478 < 0.5f) {
            let _e480 = r_3;
            param_43 = (clamp(dot(_e480, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0f, 1f) * 255f);
            param_44 = 10i;
            let _e484 = fxInterp_1_u0028_f1_u003b_i1_u003b((&param_43), (&param_44));
            amp = _e484;
        } else {
            let _e485 = r_3;
            param_45 = (clamp(dot(_e485, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0f, 1f) * 255f);
            param_46 = 10i;
            let _e489 = fxInterp_2_u0028_f1_u003b_i1_u003b((&param_45), (&param_46));
            let _e490 = fxPal_u0028_();
            indexable_23 = array<f32, 6>(1.08f, 1.05f, 0.92f, 1.12f, 1.1f, 1.12f);
            let _e492 = indexable_23[_e490];
            amp = (_e489 * _e492);
        }
    }
    let _e494 = n_3;
    let _e495 = amp;
    let _e499 = unnamed.B_U.grainAmt;
    let _e502 = r_3;
    r_3 = (_e502 + vec3((((_e494 * _e495) * _e499) / 255f)));
    let _e505 = print;
    if _e505 {
        let _e506 = gid;
        let _e510 = gs_2;
        pp = (((vec2<f32>(_e506) + vec2(0.5f)) * _e510) / vec2(128f));
        let _e514 = pp;
        cell_2 = floor(_e514);
        let _e516 = cell_2;
        let _e518 = cell_2;
        let _e520 = cell_2;
        let _e522 = cell_2;
        h_1 = fract((sin(vec4<f32>(dot(_e516, vec2<f32>(127.1f, 311.7f)), dot(_e518, vec2<f32>(269.5f, 183.3f)), dot(_e520, vec2<f32>(419.2f, 371.9f)), dot(_e522, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
        let _e529 = h_1[0u];
        if (_e529 < 0.13f) {
            let _e532 = h_1[3u];
            rad = select(1.5f, 0.8f, (_e532 < 0.8f));
            let _e535 = pp;
            let _e536 = cell_2;
            let _e538 = h_1;
            dd = length((((_e535 - _e536) - (vec2(0.1f) + (_e538.yz * 0.8f))) * 128f));
            let _e546 = r_3;
            let _e547 = rad;
            let _e549 = dd;
            let _e555 = unnamed.B_U.grainAmt;
            r_3 = mix(_e546, vec3<f32>(0.93f, 0.9f, 0.84f), vec3(clamp(((0.85f * clamp(((_e547 + 0.5f) - _e549), 0f, 1f)) * _e555), 0f, 1f)));
        }
    }
    let _e560 = r_3;
    param_47 = _e560;
    let _e561 = fxClean_u0028_vf3_u003b((&param_47));
    r_3 = clamp(_e561, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e563 = o0_;
    let _e564 = r_3;
    let _e567 = unnamed.B_U.strength;
    r_3 = mix(_e563, _e564, vec3(clamp(_e567, 0f, 1f)));
    let _e573 = unnamed.B_U.ugAmt;
    if (_e573 > 0f) {
        let _e575 = r_3;
        lum = dot(_e575, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e577 = gid;
        let _e581 = unnamed.B_U.ugScale;
        param_48 = ((vec2<f32>(_e577) * _e581) / vec2(1024f));
        let _e587 = unnamed.B_U.ugLod;
        param_49 = _e587;
        let _e588 = fxGrainFetch_u0028_vf2_u003b_f1_u003b((&param_48), (&param_49));
        gt = _e588;
        let _e590 = gt[0u];
        g3_ = vec3(_e590);
        let _e594 = unnamed.B_U.ugColor;
        if (_e594 > 0f) {
            let _e598 = unnamed.B_U.ugColor;
            let _e602 = gt[0u];
            let _e607 = unnamed.B_U.ugColor;
            let _e609 = gt;
            g3_ = ((vec3(_e602) * sqrt((1f - _e598))) + (_e609.yzw * sqrt(_e607)));
        }
        let _e613 = lum;
        param_50 = _e613;
        let _e614 = fxGrainCurve_u0028_f1_u003b((&param_50));
        let _e617 = r_3[0u];
        param_51 = _e617;
        let _e618 = fxGrainCurve_u0028_f1_u003b((&param_51));
        let _e620 = r_3[1u];
        param_52 = _e620;
        let _e621 = fxGrainCurve_u0028_f1_u003b((&param_52));
        let _e623 = r_3[2u];
        param_53 = _e623;
        let _e624 = fxGrainCurve_u0028_f1_u003b((&param_53));
        curve = mix(vec3(_e614), vec3<f32>(_e618, _e621, _e624), vec3(0.85f));
        let _e628 = g3_;
        let _e629 = curve;
        let _e633 = unnamed.B_U.ugAmt;
        let _e637 = unnamed.B_U.ugAmpL;
        let _e641 = unnamed.B_U.ugGain;
        let _e643 = lum;
        param_54 = _e643;
        let _e646 = unnamed.B_U.ugSh;
        param_55 = _e646;
        let _e649 = unnamed.B_U.ugMid;
        param_56 = _e649;
        let _e652 = unnamed.B_U.ugHi;
        param_57 = _e652;
        let _e653 = fxTonalW_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_54), (&param_55), (&param_56), (&param_57));
        let _e656 = r_3;
        r_3 = (_e656 + ((_e628 * _e629) * ((((_e633 * 0.117f) * _e637) * _e641) * _e653)));
        let _e658 = r_3;
        param_58 = _e658;
        let _e659 = fxClean_u0028_vf3_u003b((&param_58));
        r_3 = clamp(_e659, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e661 = gid;
    let _e664 = unnamed_1.TILE;
    let _e668 = r_3;
    textureStore(T_dstT, (bitcast<vec2<i32>>(_e661) - bitcast<vec2<i32>>(_e664.xy)), vec4<f32>(_e668.x, _e668.y, _e668.z, 1f));
    let _e674 = unnamed_2.B_isHDR;
    if (_e674 > 0.5f) {
        let _e676 = r_3;
        param_59 = _e676;
        let _e677 = fxS2L_u0028_vf3_u003b((&param_59));
        h_2 = _e677;
        let _e678 = gid;
        let _e681 = unnamed_1.TILE;
        let _e685 = h_2;
        let _e688 = unnamed.B_U.hdrGain;
        let _e689 = h_2;
        param_60 = 0.3f;
        param_61 = 0.95f;
        param_62 = dot(_e689, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e691 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_60), (&param_61), (&param_62));
        let _e694 = (_e685 * exp2((_e688 * _e691)));
        textureStore(T_hdrT, (bitcast<vec2<i32>>(_e678) - bitcast<vec2<i32>>(_e681.xy)), vec4<f32>(_e694.x, _e694.y, _e694.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
