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
    D2_GR: array<f32, 6>,
    DG_V: array<f32, 10>,
    DG_S: array<f32, 10>,
    D2N_V: array<f32, 10>,
    D2N_S: array<f32, 10>,
    IG_V: array<f32, 8>,
    IG_S: array<f32, 8>,
    FX_GN: array<f32, 33>,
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
@group(1) @binding(15)
var<storage> unnamed_1: Tablas;
@group(0) @binding(7)
var T_ugT: texture_2d<f32>;
@group(2) @binding(2)
var fxGrainS: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(3) @binding(0)
var<uniform> unnamed_2: Trozo;
@group(0) @binding(0)
var T_fxT: texture_2d<f32>;
@group(0) @binding(1)
var T_origT: texture_2d<f32>;
@group(0) @binding(5)
var T_workT: texture_2d<f32>;
@group(0) @binding(3)
var T_dstT: texture_storage_2d<rgba16float,write>;
@group(1) @binding(1)
var<storage> unnamed_3: BB1_;
@group(0) @binding(4)
var T_hdrT: texture_storage_2d<rgba16float,write>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e135 = (*x);
    let _e136 = (*a);
    let _e138 = (*b);
    let _e139 = (*a);
    t = clamp(((_e135 - _e136) / (_e138 - _e139)), 0f, 1f);
    let _e143 = t;
    let _e144 = t;
    let _e146 = t;
    return ((_e143 * _e144) * (3f - (2f * _e146)));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e134 = (*a_1);
    let _e135 = (*b_1);
    let _e136 = (*c);
    return select(_e134, _e135, _e136);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_2: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e133 = (*a_2);
    let _e134 = (*b_2);
    return (_e133 <= _e134);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e139 = (*c_1);
    lo = (_e139 / vec3(12.92f));
    let _e142 = (*c_1);
    hi = pow(((max(_e142, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e149 = (*c_1);
    param = _e149;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e150 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e151 = hi;
    param_2 = _e151;
    let _e152 = lo;
    param_3 = _e152;
    param_4 = _e150;
    let _e153 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e153;
}

fn fxTonalW_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e138 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e138));
    let _e141 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e141);
    let _e143 = ws;
    let _e145 = wh;
    wm = max(((1f - _e143) - _e145), 0f);
    let _e148 = (*gs);
    let _e149 = ws;
    let _e151 = (*gm);
    let _e152 = wm;
    let _e155 = (*gh);
    let _e156 = wh;
    return (((_e148 * _e149) + (_e151 * _e152)) + (_e155 * _e156));
}

fn fxGrainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i: i32;

    let _e134 = (*l_1);
    x_1 = (clamp(_e134, 0f, 1f) * 32f);
    let _e137 = x_1;
    i = i32(min(floor(_e137), 31f));
    let _e141 = i;
    let _e144 = unnamed_1.FX_GN[_e141];
    let _e145 = i;
    let _e149 = unnamed_1.FX_GN[(_e145 + 1i)];
    let _e150 = x_1;
    let _e151 = i;
    return mix(_e144, _e149, (_e150 - f32(_e151)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>, c_2: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e134 = (*a_3);
    let _e135 = (*b_3);
    let _e136 = (*c_2);
    return select(_e134, _e135, _e136);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_4: ptr<function, vec2<f32>>, b_4: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e133 = (*a_4);
    let _e134 = (*b_4);
    return (_e133 >= _e134);
}

fn fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<bool>;

    let _e141 = (*uv);
    let _e142 = (*cell);
    f = (_e141 - _e142);
    let _e144 = (*cell);
    let _e146 = (*cell);
    let _e148 = (*cell);
    let _e150 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e144, vec2<f32>(127.1f, 311.7f)), dot(_e146, vec2<f32>(269.5f, 183.3f)), dot(_e148, vec2<f32>(419.2f, 371.9f)), dot(_e150, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e156 = f;
    let _e157 = f;
    let _e160 = h;
    param_5 = _e160.xy;
    param_6 = vec2<f32>(0.5f, 0.5f);
    let _e162 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_5), (&param_6));
    param_7 = vec2<f32>(0f, 0f);
    param_8 = vec2<f32>(1f, 1f);
    param_9 = _e162;
    let _e163 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_7), (&param_8), (&param_9));
    let _e165 = h;
    f = (mix(_e156, (vec2(1f) - _e157), _e163) + _e165.zw);
    let _e168 = f;
    let _e169 = (*lod);
    let _e170 = textureSampleLevel(T_ugT, fxGrainS, _e168, _e169);
    return _e170;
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

    let _e158 = (*uv_1);
    cell_1 = floor(_e158);
    let _e160 = (*uv_1);
    let _e161 = cell_1;
    f_1 = (_e160 - _e161);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e164 = f_1[0u];
    if (_e164 < 0.07f) {
        nb[0u] = -1f;
        let _e168 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e168 / 0.07f)));
    } else {
        let _e174 = f_1[0u];
        if (_e174 > 0.93f) {
            nb[0u] = 1f;
            let _e178 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e178) / 0.07f)));
        }
    }
    let _e185 = f_1[1u];
    if (_e185 < 0.07f) {
        nb[1u] = -1f;
        let _e189 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e189 / 0.07f)));
    } else {
        let _e195 = f_1[1u];
        if (_e195 > 0.93f) {
            nb[1u] = 1f;
            let _e199 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e199) / 0.07f)));
        }
    }
    let _e205 = w1_;
    let _e206 = w1_;
    let _e208 = w1_;
    w1_ = ((_e205 * _e206) * (vec2(3f) - (_e208 * 2f)));
    let _e214 = w1_[0u];
    let _e216 = w1_[1u];
    if ((_e214 + _e216) == 0f) {
        let _e219 = (*uv_1);
        param_10 = _e219;
        let _e220 = cell_1;
        param_11 = _e220;
        let _e221 = (*lod_1);
        param_12 = _e221;
        let _e222 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_10), (&param_11), (&param_12));
        return _e222;
    }
    let _e223 = w1_;
    w0_ = (vec2(1f) - _e223);
    let _e227 = w0_[0u];
    let _e229 = w0_[1u];
    wa = (_e227 * _e229);
    let _e232 = w1_[0u];
    let _e234 = w0_[1u];
    wb = (_e232 * _e234);
    let _e237 = w0_[0u];
    let _e239 = w1_[1u];
    wc = (_e237 * _e239);
    let _e242 = w1_[0u];
    let _e244 = w1_[1u];
    wd = (_e242 * _e244);
    let _e246 = wa;
    let _e247 = (*uv_1);
    param_13 = _e247;
    let _e248 = cell_1;
    param_14 = _e248;
    let _e249 = (*lod_1);
    param_15 = _e249;
    let _e250 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_13), (&param_14), (&param_15));
    r = (_e250 * _e246);
    let _e252 = wb;
    if (_e252 > 0f) {
        let _e254 = wb;
        let _e255 = cell_1;
        let _e257 = nb[0u];
        let _e260 = (*uv_1);
        param_16 = _e260;
        param_17 = (_e255 + vec2<f32>(_e257, 0f));
        let _e261 = (*lod_1);
        param_18 = _e261;
        let _e262 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_16), (&param_17), (&param_18));
        let _e264 = r;
        r = (_e264 + (_e262 * _e254));
    }
    let _e266 = wc;
    if (_e266 > 0f) {
        let _e268 = wc;
        let _e269 = cell_1;
        let _e271 = nb[1u];
        let _e274 = (*uv_1);
        param_19 = _e274;
        param_20 = (_e269 + vec2<f32>(0f, _e271));
        let _e275 = (*lod_1);
        param_21 = _e275;
        let _e276 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_19), (&param_20), (&param_21));
        let _e278 = r;
        r = (_e278 + (_e276 * _e268));
    }
    let _e280 = wd;
    if (_e280 > 0f) {
        let _e282 = wd;
        let _e283 = cell_1;
        let _e284 = nb;
        let _e286 = (*uv_1);
        param_22 = _e286;
        param_23 = (_e283 + _e284);
        let _e287 = (*lod_1);
        param_24 = _e287;
        let _e288 = fxGrainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_22), (&param_23), (&param_24));
        let _e290 = r;
        r = (_e290 + (_e288 * _e282));
    }
    let _e292 = r;
    let _e293 = wa;
    let _e294 = wa;
    let _e296 = wb;
    let _e297 = wb;
    let _e300 = wc;
    let _e301 = wc;
    let _e304 = wd;
    let _e305 = wd;
    return (_e292 * inverseSqrt(((((_e293 * _e294) + (_e296 * _e297)) + (_e300 * _e301)) + (_e304 * _e305))));
}

fn fxPal_u0028_() -> i32 {
    let _e133 = unnamed.B_U.pal;
    return clamp(i32((_e133 + 0.5f)), 0i, 5i);
}

fn fxInterp_2_u0028_f1_u003b_i1_u003b(x_2: ptr<function, f32>, n: ptr<function, i32>) -> f32 {
    var i_1: i32;
    var t_1: f32;

    let _e135 = (*x_2);
    let _e138 = unnamed_1.D2N_V[0i];
    if (_e135 <= _e138) {
        let _e142 = unnamed_1.D2N_S[0i];
        return _e142;
    }
    i_1 = 1i;
    loop {
        let _e143 = i_1;
        let _e144 = (*n);
        if (_e143 < _e144) {
            let _e146 = (*x_2);
            let _e147 = i_1;
            let _e150 = unnamed_1.D2N_V[_e147];
            if (_e146 <= _e150) {
                let _e152 = (*x_2);
                let _e153 = i_1;
                let _e157 = unnamed_1.D2N_V[(_e153 - 1i)];
                let _e159 = i_1;
                let _e162 = unnamed_1.D2N_V[_e159];
                let _e163 = i_1;
                let _e167 = unnamed_1.D2N_V[(_e163 - 1i)];
                t_1 = ((_e152 - _e157) / max((_e162 - _e167), 0.000001f));
                let _e171 = i_1;
                let _e175 = unnamed_1.D2N_S[(_e171 - 1i)];
                let _e176 = i_1;
                let _e179 = unnamed_1.D2N_S[_e176];
                let _e180 = t_1;
                return mix(_e175, _e179, _e180);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e182 = i_1;
            i_1 = (_e182 + 1i);
        }
    }
    let _e184 = (*n);
    let _e188 = unnamed_1.D2N_S[(_e184 - 1i)];
    return _e188;
}

fn fxInterp_1_u0028_f1_u003b_i1_u003b(x_3: ptr<function, f32>, n_1: ptr<function, i32>) -> f32 {
    var i_2: i32;
    var t_2: f32;

    let _e135 = (*x_3);
    let _e138 = unnamed_1.DG_V[0i];
    if (_e135 <= _e138) {
        let _e142 = unnamed_1.DG_S[0i];
        return _e142;
    }
    i_2 = 1i;
    loop {
        let _e143 = i_2;
        let _e144 = (*n_1);
        if (_e143 < _e144) {
            let _e146 = (*x_3);
            let _e147 = i_2;
            let _e150 = unnamed_1.DG_V[_e147];
            if (_e146 <= _e150) {
                let _e152 = (*x_3);
                let _e153 = i_2;
                let _e157 = unnamed_1.DG_V[(_e153 - 1i)];
                let _e159 = i_2;
                let _e162 = unnamed_1.DG_V[_e159];
                let _e163 = i_2;
                let _e167 = unnamed_1.DG_V[(_e163 - 1i)];
                t_2 = ((_e152 - _e157) / max((_e162 - _e167), 0.000001f));
                let _e171 = i_2;
                let _e175 = unnamed_1.DG_S[(_e171 - 1i)];
                let _e176 = i_2;
                let _e179 = unnamed_1.DG_S[_e176];
                let _e180 = t_2;
                return mix(_e175, _e179, _e180);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e182 = i_2;
            i_2 = (_e182 + 1i);
        }
    }
    let _e184 = (*n_1);
    let _e188 = unnamed_1.DG_S[(_e184 - 1i)];
    return _e188;
}

fn fxInterp_u0028_f1_u003b_i1_u003b(x_4: ptr<function, f32>, n_2: ptr<function, i32>) -> f32 {
    var i_3: i32;
    var t_3: f32;

    let _e135 = (*x_4);
    let _e138 = unnamed_1.IG_V[0i];
    if (_e135 <= _e138) {
        let _e142 = unnamed_1.IG_S[0i];
        return _e142;
    }
    i_3 = 1i;
    loop {
        let _e143 = i_3;
        let _e144 = (*n_2);
        if (_e143 < _e144) {
            let _e146 = (*x_4);
            let _e147 = i_3;
            let _e150 = unnamed_1.IG_V[_e147];
            if (_e146 <= _e150) {
                let _e152 = (*x_4);
                let _e153 = i_3;
                let _e157 = unnamed_1.IG_V[(_e153 - 1i)];
                let _e159 = i_3;
                let _e162 = unnamed_1.IG_V[_e159];
                let _e163 = i_3;
                let _e167 = unnamed_1.IG_V[(_e163 - 1i)];
                t_3 = ((_e152 - _e157) / max((_e162 - _e167), 0.000001f));
                let _e171 = i_3;
                let _e175 = unnamed_1.IG_S[(_e171 - 1i)];
                let _e176 = i_3;
                let _e179 = unnamed_1.IG_S[_e176];
                let _e180 = t_3;
                return mix(_e175, _e179, _e180);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e182 = i_3;
            i_3 = (_e182 + 1i);
        }
    }
    let _e184 = (*n_2);
    let _e188 = unnamed_1.IG_S[(_e184 - 1i)];
    return _e188;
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

    let _e155 = (*p);
    let _e158 = (*lod_2);
    let _e159 = textureSampleLevel(T_noiseT, fxRep, (_e155 / vec2(2048f)), _e158);
    plain = _e159.x;
    let _e161 = (*gs_1);
    if (_e161 > 0.95f) {
        let _e163 = plain;
        return _e163;
    }
    let _e164 = (*p);
    s = (_e164 - vec2(0.5f));
    let _e167 = s;
    i_4 = floor(_e167);
    let _e169 = s;
    let _e170 = i_4;
    f_2 = (_e169 - _e170);
    let _e172 = f_2;
    r_1 = (vec2(1f) - _e172);
    let _e175 = r_1;
    let _e176 = r_1;
    let _e178 = r_1;
    w0_1 = (((_e175 * _e176) * _e178) / vec2(6f));
    let _e182 = f_2;
    let _e183 = f_2;
    let _e185 = f_2;
    w3_ = (((_e182 * _e183) * _e185) / vec2(6f));
    let _e189 = f_2;
    let _e190 = f_2;
    let _e192 = f_2;
    w1_1 = (vec2(0.6666667f) - ((_e189 * _e190) * (vec2(1f) - (_e192 * 0.5f))));
    let _e199 = w0_1;
    let _e202 = w1_1;
    let _e204 = w3_;
    w2_ = (((vec2(1f) - _e199) - _e202) - _e204);
    let _e206 = w0_1;
    let _e207 = w1_1;
    g0_ = (_e206 + _e207);
    let _e209 = w2_;
    let _e210 = w3_;
    g1_ = (_e209 + _e210);
    let _e212 = i_4;
    let _e215 = w1_1;
    let _e216 = g0_;
    a_5 = (((_e212 - vec2(0.5f)) + (_e215 / _e216)) / vec2(2048f));
    let _e221 = i_4;
    let _e224 = w3_;
    let _e225 = g1_;
    b_5 = (((_e221 + vec2(1.5f)) + (_e224 / _e225)) / vec2(2048f));
    let _e231 = g0_[1u];
    let _e233 = g0_[0u];
    let _e234 = a_5;
    let _e235 = textureSampleLevel(T_noiseT, fxRep, _e234, 0f);
    let _e239 = g1_[0u];
    let _e241 = b_5[0u];
    let _e243 = a_5[1u];
    let _e245 = textureSampleLevel(T_noiseT, fxRep, vec2<f32>(_e241, _e243), 0f);
    let _e251 = g1_[1u];
    let _e253 = g0_[0u];
    let _e255 = a_5[0u];
    let _e257 = b_5[1u];
    let _e259 = textureSampleLevel(T_noiseT, fxRep, vec2<f32>(_e255, _e257), 0f);
    let _e263 = g1_[0u];
    let _e264 = b_5;
    let _e265 = textureSampleLevel(T_noiseT, fxRep, _e264, 0f);
    soft = ((_e231 * ((_e233 * _e235.x) + (_e239 * _e245.x))) + (_e251 * ((_e253 * _e259.x) + (_e263 * _e265.x))));
    let _e272 = (*p)[1u];
    let _e274 = (*p)[0u];
    let _e281 = textureSampleLevel(T_noiseT, fxRep, (((vec2<f32>(_e272, _e274) * 1.9f) / vec2(2048f)) + vec2(0.37f)), 0f);
    fine = _e281.x;
    let _e283 = plain;
    let _e284 = soft;
    param_25 = 0.7f;
    param_26 = 0.95f;
    let _e286 = (*gs_1);
    param_27 = _e286;
    let _e287 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
    let _e290 = fine;
    param_28 = 0.52f;
    param_29 = 0.85f;
    let _e292 = (*gs_1);
    param_30 = _e292;
    let _e293 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    return (mix(_e283, (1.12f * _e284), (1f - _e287)) + ((0.68f * _e290) * (1f - _e293)));
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, r_2: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s_1: f32;
    var j: i32;
    var i_5: i32;
    var w: f32;
    var local: f32;

    let _e141 = unnamed.B_U.hasMask;
    if (_e141 < 0.5f) {
        return 0f;
    }
    let _e143 = (*r_2);
    let _e144 = (*r_2);
    let _e147 = unnamed.B_U.workW;
    let _e151 = unnamed.B_U.workH;
    d = vec2<f32>(_e143, ((_e144 * _e147) / _e151));
    s_1 = 0f;
    j = -1i;
    loop {
        let _e154 = j;
        if (_e154 <= 1i) {
            i_5 = -1i;
            loop {
                let _e156 = i_5;
                if (_e156 <= 1i) {
                    let _e158 = i_5;
                    let _e160 = j;
                    if ((_e158 == 0i) && (_e160 == 0i)) {
                        local = 0.2f;
                    } else {
                        let _e163 = i_5;
                        let _e165 = j;
                        local = select(0.075f, 0.125f, ((_e163 == 0i) || (_e165 == 0i)));
                    }
                    let _e169 = local;
                    w = _e169;
                    let _e170 = w;
                    let _e171 = (*uv_2);
                    let _e172 = i_5;
                    let _e174 = j;
                    let _e177 = d;
                    let _e180 = textureSampleLevel(T_maskT, fxLin, (_e171 + (vec2<f32>(f32(_e172), f32(_e174)) * _e177)), 0f);
                    let _e183 = s_1;
                    s_1 = (_e183 + (_e170 * _e180.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e185 = i_5;
                    i_5 = (_e185 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e187 = j;
            j = (_e187 + 1i);
        }
    }
    let _e189 = s_1;
    return clamp(_e189, 0f, 1f);
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_6: u32;
    var phi_153_: bool;

    let _e133 = (*v);
    b_6 = bitcast<u32>(_e133);
    let _e135 = b_6;
    if ((_e135 & 2139095040u) != 2139095040u) {
        let _e138 = (*v);
        return _e138;
    }
    let _e139 = b_6;
    let _e141 = ((_e139 & 8388607u) == 0u);
    phi_153_ = _e141;
    if _e141 {
        let _e142 = b_6;
        phi_153_ = ((_e142 >> u32(31i)) == 0u);
    }
    let _e147 = phi_153_;
    return select(0f, 1f, _e147);
}

fn fxClean_u0028_vf3_u003b(c_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;

    let _e136 = (*c_3)[0u];
    param_31 = _e136;
    let _e137 = fxClean1_u0028_f1_u003b((&param_31));
    let _e139 = (*c_3)[1u];
    param_32 = _e139;
    let _e140 = fxClean1_u0028_f1_u003b((&param_32));
    let _e142 = (*c_3)[2u];
    param_33 = _e142;
    let _e143 = fxClean1_u0028_f1_u003b((&param_33));
    return vec3<f32>(_e137, _e140, _e143);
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
    var phi_1081_: bool;
    var phi_1111_: bool;

    let _e191 = gl_GlobalInvocationID_1;
    let _e194 = unnamed_2.TILE;
    gid = (_e191.xy + _e194.xy);
    let _e198 = gid[0u];
    let _e201 = unnamed_2.FULL[0u];
    let _e202 = (_e198 >= _e201);
    phi_1081_ = _e202;
    if !(_e202) {
        let _e205 = gid[1u];
        let _e208 = unnamed_2.FULL[1u];
        phi_1081_ = (_e205 >= _e208);
    }
    let _e211 = phi_1081_;
    if _e211 {
        return;
    }
    let _e214 = unnamed_2.FULL[0u];
    let _e218 = unnamed_2.FULL[1u];
    sz = vec2<f32>(f32(_e214), f32(_e218));
    let _e221 = gid;
    let _e225 = sz;
    uv_3 = ((vec2<f32>(_e221) + vec2(0.5f)) / _e225);
    let _e229 = unnamed.B_U.kind;
    let _e230 = (_e229 > 0.5f);
    phi_1111_ = _e230;
    if _e230 {
        let _e233 = unnamed.B_U.kind;
        phi_1111_ = (_e233 < 1.5f);
    }
    let _e236 = phi_1111_;
    print = _e236;
    let _e237 = print;
    if !(_e237) {
        let _e239 = uv_3;
        let _e243 = sz[1u];
        let _e245 = sz[0u];
        dv = ((_e239 - vec2(0.5f)) * vec2<f32>(1f, (_e243 / _e245)));
        let _e249 = dv;
        let _e252 = unnamed.B_U.ca;
        let _e255 = sz[0u];
        let _e257 = sz[1u];
        ofs = ((_e249 * _e252) * vec2<f32>(1f, (_e255 / _e257)));
        let _e261 = uv_3;
        let _e262 = ofs;
        let _e264 = textureSampleLevel(T_fxT, fxLin, (_e261 + _e262), 0f);
        r_3[0u] = _e264.x;
        let _e267 = uv_3;
        let _e268 = textureSampleLevel(T_fxT, fxLin, _e267, 0f);
        r_3[1u] = _e268.y;
        let _e271 = uv_3;
        let _e272 = ofs;
        let _e274 = textureSampleLevel(T_fxT, fxLin, (_e271 - _e272), 0f);
        r_3[2u] = _e274.z;
        let _e277 = uv_3;
        q = ((_e277 - vec2(0.5f)) * 2f);
        let _e281 = q;
        rr = (length(_e281) / 1.414f);
        let _e286 = unnamed.B_U.vig;
        let _e287 = rr;
        let _e293 = r_3;
        r_3 = (_e293 * (1f - (_e286 * pow(clamp((_e287 - 0.35f), 0f, 1f), 1.6f))));
    } else {
        let _e295 = uv_3;
        let _e296 = textureSampleLevel(T_fxT, fxLin, _e295, 0f);
        r_3 = _e296.xyz;
    }
    let _e298 = gid;
    let _e301 = unnamed_2.TILE;
    let _e305 = textureLoad(T_origT, (bitcast<vec2<i32>>(_e298) - bitcast<vec2<i32>>(_e301.xy)), 0i);
    param_34 = _e305.xyz;
    let _e307 = fxClean_u0028_vf3_u003b((&param_34));
    o0_ = clamp(_e307, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e309 = uv_3;
    param_35 = _e309;
    param_36 = 0.006f;
    let _e310 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param_35), (&param_36));
    pf = _e310;
    let _e313 = unnamed.B_U.blurAmt;
    let _e315 = pf;
    let _e318 = unnamed.B_U.sharp;
    let _e322 = pf;
    let _e325 = unnamed.B_U.sil;
    keep = (max((1f - _e313), ((_e315 * _e318) * 0.4f)) * (1f - (_e322 * clamp((_e325 * 1.5f), 0f, 1f))));
    let _e331 = keep;
    if (_e331 > 0.001f) {
        let _e333 = o0_;
        let _e334 = uv_3;
        let _e335 = textureSampleLevel(T_workT, fxLin, _e334, 0f);
        param_37 = _e335.xyz;
        let _e337 = fxClean_u0028_vf3_u003b((&param_37));
        d_1 = dot((_e333 - clamp(_e337, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e341 = r_3;
        let _e342 = d_1;
        let _e343 = keep;
        r_3 = clamp((_e341 + vec3(((_e342 * _e343) * 0.85f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e351 = unnamed.B_U.grainRef;
    refW = _e351;
    let _e352 = refW;
    let _e355 = unnamed.B_U.kind;
    if (_e355 < 0.5f) {
        let _e358 = sz[0u];
        local_1 = _e358;
    } else {
        let _e360 = sz[0u];
        let _e362 = sz[1u];
        local_1 = min(_e360, _e362);
    }
    let _e364 = local_1;
    gs_2 = (_e352 / _e364);
    let _e366 = gid;
    let _e368 = gs_2;
    q_1 = ((vec2<f32>(_e366) * _e368) / vec2(2048f));
    let _e372 = gs_2;
    lod_3 = max(0f, log2(_e372));
    let _e375 = print;
    if _e375 {
        let _e376 = gid;
        let _e378 = gs_2;
        param_38 = (vec2<f32>(_e376) * _e378);
        let _e380 = gs_2;
        param_39 = _e380;
        let _e381 = lod_3;
        param_40 = _e381;
        let _e382 = fxPaperGrain_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_38), (&param_39), (&param_40));
        local_2 = _e382;
    } else {
        let _e383 = q_1;
        let _e384 = lod_3;
        let _e385 = textureSampleLevel(T_noiseT, fxRep, _e383, _e384);
        local_2 = _e385.x;
    }
    let _e387 = local_2;
    n_3 = _e387;
    let _e388 = print;
    if _e388 {
        let _e390 = r_3[0u];
        let _e392 = r_3[1u];
        let _e394 = r_3[2u];
        param_41 = clamp(max(_e390, max(_e392, _e394)), 0f, 1f);
        param_42 = 8i;
        let _e398 = fxInterp_u0028_f1_u003b_i1_u003b((&param_41), (&param_42));
        amp = _e398;
    } else {
        let _e401 = unnamed.B_U.kind;
        if (_e401 < 0.5f) {
            let _e403 = r_3;
            param_43 = (clamp(dot(_e403, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0f, 1f) * 255f);
            param_44 = 10i;
            let _e407 = fxInterp_1_u0028_f1_u003b_i1_u003b((&param_43), (&param_44));
            amp = _e407;
        } else {
            let _e408 = r_3;
            param_45 = (clamp(dot(_e408, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0f, 1f) * 255f);
            param_46 = 10i;
            let _e412 = fxInterp_2_u0028_f1_u003b_i1_u003b((&param_45), (&param_46));
            let _e413 = fxPal_u0028_();
            let _e416 = unnamed_1.D2_GR[_e413];
            amp = (_e412 * _e416);
        }
    }
    let _e418 = n_3;
    let _e419 = amp;
    let _e423 = unnamed.B_U.grainAmt;
    let _e426 = r_3;
    r_3 = (_e426 + vec3((((_e418 * _e419) * _e423) / 255f)));
    let _e429 = print;
    if _e429 {
        let _e430 = gid;
        let _e434 = gs_2;
        pp = (((vec2<f32>(_e430) + vec2(0.5f)) * _e434) / vec2(128f));
        let _e438 = pp;
        cell_2 = floor(_e438);
        let _e440 = cell_2;
        let _e442 = cell_2;
        let _e444 = cell_2;
        let _e446 = cell_2;
        h_1 = fract((sin(vec4<f32>(dot(_e440, vec2<f32>(127.1f, 311.7f)), dot(_e442, vec2<f32>(269.5f, 183.3f)), dot(_e444, vec2<f32>(419.2f, 371.9f)), dot(_e446, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
        let _e453 = h_1[0u];
        if (_e453 < 0.13f) {
            let _e456 = h_1[3u];
            rad = select(1.5f, 0.8f, (_e456 < 0.8f));
            let _e459 = pp;
            let _e460 = cell_2;
            let _e462 = h_1;
            dd = length((((_e459 - _e460) - (vec2(0.1f) + (_e462.yz * 0.8f))) * 128f));
            let _e470 = r_3;
            let _e471 = rad;
            let _e473 = dd;
            let _e479 = unnamed.B_U.grainAmt;
            r_3 = mix(_e470, vec3<f32>(0.93f, 0.9f, 0.84f), vec3(clamp(((0.85f * clamp(((_e471 + 0.5f) - _e473), 0f, 1f)) * _e479), 0f, 1f)));
        }
    }
    let _e484 = r_3;
    param_47 = _e484;
    let _e485 = fxClean_u0028_vf3_u003b((&param_47));
    r_3 = clamp(_e485, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e487 = o0_;
    let _e488 = r_3;
    let _e491 = unnamed.B_U.strength;
    r_3 = mix(_e487, _e488, vec3(clamp(_e491, 0f, 1f)));
    let _e497 = unnamed.B_U.ugAmt;
    if (_e497 > 0f) {
        let _e499 = r_3;
        lum = dot(_e499, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e501 = gid;
        let _e505 = unnamed.B_U.ugScale;
        param_48 = ((vec2<f32>(_e501) * _e505) / vec2(1024f));
        let _e511 = unnamed.B_U.ugLod;
        param_49 = _e511;
        let _e512 = fxGrainFetch_u0028_vf2_u003b_f1_u003b((&param_48), (&param_49));
        gt = _e512;
        let _e514 = gt[0u];
        g3_ = vec3(_e514);
        let _e518 = unnamed.B_U.ugColor;
        if (_e518 > 0f) {
            let _e522 = unnamed.B_U.ugColor;
            let _e526 = gt[0u];
            let _e531 = unnamed.B_U.ugColor;
            let _e533 = gt;
            g3_ = ((vec3(_e526) * sqrt((1f - _e522))) + (_e533.yzw * sqrt(_e531)));
        }
        let _e537 = lum;
        param_50 = _e537;
        let _e538 = fxGrainCurve_u0028_f1_u003b((&param_50));
        let _e541 = r_3[0u];
        param_51 = _e541;
        let _e542 = fxGrainCurve_u0028_f1_u003b((&param_51));
        let _e544 = r_3[1u];
        param_52 = _e544;
        let _e545 = fxGrainCurve_u0028_f1_u003b((&param_52));
        let _e547 = r_3[2u];
        param_53 = _e547;
        let _e548 = fxGrainCurve_u0028_f1_u003b((&param_53));
        curve = mix(vec3(_e538), vec3<f32>(_e542, _e545, _e548), vec3(0.85f));
        let _e552 = g3_;
        let _e553 = curve;
        let _e557 = unnamed.B_U.ugAmt;
        let _e561 = unnamed.B_U.ugAmpL;
        let _e565 = unnamed.B_U.ugGain;
        let _e567 = lum;
        param_54 = _e567;
        let _e570 = unnamed.B_U.ugSh;
        param_55 = _e570;
        let _e573 = unnamed.B_U.ugMid;
        param_56 = _e573;
        let _e576 = unnamed.B_U.ugHi;
        param_57 = _e576;
        let _e577 = fxTonalW_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_54), (&param_55), (&param_56), (&param_57));
        let _e580 = r_3;
        r_3 = (_e580 + ((_e552 * _e553) * ((((_e557 * 0.117f) * _e561) * _e565) * _e577)));
        let _e582 = r_3;
        param_58 = _e582;
        let _e583 = fxClean_u0028_vf3_u003b((&param_58));
        r_3 = clamp(_e583, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e585 = gid;
    let _e588 = unnamed_2.TILE;
    let _e592 = r_3;
    textureStore(T_dstT, (bitcast<vec2<i32>>(_e585) - bitcast<vec2<i32>>(_e588.xy)), vec4<f32>(_e592.x, _e592.y, _e592.z, 1f));
    let _e598 = unnamed_3.B_isHDR;
    if (_e598 > 0.5f) {
        let _e600 = r_3;
        param_59 = _e600;
        let _e601 = fxS2L_u0028_vf3_u003b((&param_59));
        h_2 = _e601;
        let _e602 = gid;
        let _e605 = unnamed_2.TILE;
        let _e609 = h_2;
        let _e612 = unnamed.B_U.hdrGain;
        let _e613 = h_2;
        param_60 = 0.3f;
        param_61 = 0.95f;
        param_62 = dot(_e613, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e615 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_60), (&param_61), (&param_62));
        let _e618 = (_e609 * exp2((_e612 * _e615)));
        textureStore(T_hdrT, (bitcast<vec2<i32>>(_e602) - bitcast<vec2<i32>>(_e605.xy)), vec4<f32>(_e618.x, _e618.y, _e618.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
