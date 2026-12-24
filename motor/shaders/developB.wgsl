struct FrameGeo {
    on: bool,
    st: i32,
    T: f32,
    cen: vec2<f32>,
    hp: vec2<f32>,
    sc: f32,
    cv: vec2<f32>,
}

struct Trozo {
    TILE: vec4<u32>,
    FULL: vec4<u32>,
}

struct BB0_ {
    B_P: array<f32>,
}

struct BB2_ {
    B_CRV: array<f32>,
}

struct Tablas {
    GN: array<f32, 33>,
}

struct Extra {
    lutAmt: f32,
    capOn: f32,
    capY: f32,
    capZ: f32,
    imgMean: f32,
    imgBlack: f32,
    imgWhite: f32,
    imgChroma: f32,
    hslAny: f32,
    hdr: f32,
    bodyK: f32,
    hdrAmt: f32,
    curveOn: f32,
    blurScale: f32,
    grainLod: f32,
    grainGain: f32,
    grainScale: f32,
    refLong: f32,
    outW: f32,
    outH: f32,
    m0_: f32,
    m1_: f32,
    m2_: f32,
    m3_: f32,
    offX: f32,
    offY: f32,
    skinGain: f32,
    dzGrainLod: f32,
    dzGrainGain: f32,
    dustLod: f32,
    canvasW: f32,
    canvasH: f32,
    ftw0_: f32,
    ftw1_: f32,
    ftw2_: f32,
    frOn: f32,
    frEdge: f32,
    ftc0_: f32,
    ftc1_: f32,
    ftc2_: f32,
    r0_: f32,
    r1_: f32,
    r2_: f32,
    r3_: f32,
    r4_: f32,
    r5_: f32,
    r6_: f32,
    r7_: f32,
    mnX: f32,
    mnY: f32,
    mnR: f32,
    mnT: f32,
    mnK: f32,
    mnMid: f32,
    mnLow: f32,
    mnRing: f32,
    mnHalo: f32,
    mnDim: f32,
    mnSkyR: f32,
    mnSkyB: f32,
}

struct BB1_ {
    B_X: Extra,
}

struct BB3_ {
    B_LY: array<vec4<f32>>,
}

struct BB4_ {
    B_HB: array<f32>,
}

@group(3) @binding(0)
var<uniform> unnamed: Trozo;
@group(1) @binding(0)
var<storage> unnamed_1: BB0_;
@group(0) @binding(1)
var T_blurT: texture_2d<f32>;
@group(2) @binding(0)
var sLin: sampler;
@group(1) @binding(2)
var<storage> unnamed_2: BB2_;
@group(0) @binding(6)
var T_grainT: texture_2d<f32>;
@group(2) @binding(1)
var sGrain: sampler;
@group(1) @binding(15)
var<storage> unnamed_3: Tablas;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(1)
var<storage> unnamed_4: BB1_;
@group(0) @binding(0)
var T_src: texture_2d<f32>;
@group(0) @binding(3)
var T_outSDR: texture_storage_2d<rgba16float,write>;
@group(0) @binding(4)
var T_outBase: texture_storage_2d<rgba16float,write>;
@group(0) @binding(5)
var T_outHDR: texture_storage_2d<rgba16float,write>;
@group(0) @binding(2)
var T_lut: texture_3d<f32>;
@group(0) @binding(7)
var T_dustT: texture_2d<f32>;
@group(0) @binding(8)
var T_dzGrainT: texture_2d<f32>;
@group(0) @binding(9)
var T_dz: texture_2d_array<f32>;
@group(0) @binding(10)
var T_frTex: texture_2d<f32>;
@group(1) @binding(3)
var<storage> unnamed_5: BB3_;
@group(1) @binding(4)
var<storage> unnamed_6: BB4_;
@group(0) @binding(15)
var T_maskT: texture_2d<f32>;
@group(0) @binding(16)
var T_personT: texture_2d<f32>;
@group(0) @binding(11)
var T_ly0_: texture_2d<f32>;
@group(0) @binding(12)
var T_ly1_: texture_2d<f32>;
@group(0) @binding(13)
var T_ly2_: texture_2d<f32>;
@group(0) @binding(14)
var T_ly3_: texture_2d<f32>;

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e318 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e318));
    let _e321 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e321);
    let _e323 = ws;
    let _e325 = wh;
    wm = max(((1f - _e323) - _e325), 0f);
    let _e328 = (*gs);
    let _e329 = ws;
    let _e331 = (*gm);
    let _e332 = wm;
    let _e335 = (*gh);
    let _e336 = wh;
    return (((_e328 * _e329) + (_e331 * _e332)) + (_e335 * _e336));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e314 = (*l_1);
    x = (clamp(_e314, 0f, 1f) * 32f);
    let _e317 = x;
    i = i32(min(floor(_e317), 31f));
    let _e321 = i;
    let _e324 = unnamed_3.GN[_e321];
    let _e325 = i;
    let _e329 = unnamed_3.GN[(_e325 + 1i)];
    let _e330 = x;
    let _e331 = i;
    return mix(_e324, _e329, (_e330 - f32(_e331)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e314 = (*a);
    let _e315 = (*b);
    let _e316 = (*c);
    return select(_e314, _e315, _e316);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e313 = (*a_1);
    let _e314 = (*b_1);
    return (_e313 >= _e314);
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e321 = (*uv);
    let _e322 = (*cell);
    f = (_e321 - _e322);
    let _e324 = (*cell);
    let _e326 = (*cell);
    let _e328 = (*cell);
    let _e330 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e324, vec2<f32>(127.1f, 311.7f)), dot(_e326, vec2<f32>(269.5f, 183.3f)), dot(_e328, vec2<f32>(419.2f, 371.9f)), dot(_e330, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e336 = f;
    let _e337 = f;
    let _e340 = h;
    param = _e340.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e342 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e342;
    let _e343 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e345 = h;
    f = (mix(_e336, (vec2(1f) - _e337), _e343) + _e345.zw);
    let _e348 = f;
    let _e349 = (*lod);
    let _e350 = textureSampleLevel(T_grainT, sGrain, _e348, _e349);
    return _e350;
}

fn grainFetch_u0028_vf2_u003b_f1_u003b(uv_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>) -> vec4<f32> {
    var cell_1: vec2<f32>;
    var f_1: vec2<f32>;
    var nb: vec2<f32>;
    var w1_: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: vec2<f32>;
    var param_7: f32;
    var w0_: vec2<f32>;
    var wa: f32;
    var wb: f32;
    var wc: f32;
    var wd: f32;
    var r: vec4<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;

    let _e338 = (*uv_1);
    cell_1 = floor(_e338);
    let _e340 = (*uv_1);
    let _e341 = cell_1;
    f_1 = (_e340 - _e341);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e344 = f_1[0u];
    if (_e344 < 0.07f) {
        nb[0u] = -1f;
        let _e348 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e348 / 0.07f)));
    } else {
        let _e354 = f_1[0u];
        if (_e354 > 0.93f) {
            nb[0u] = 1f;
            let _e358 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e358) / 0.07f)));
        }
    }
    let _e365 = f_1[1u];
    if (_e365 < 0.07f) {
        nb[1u] = -1f;
        let _e369 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e369 / 0.07f)));
    } else {
        let _e375 = f_1[1u];
        if (_e375 > 0.93f) {
            nb[1u] = 1f;
            let _e379 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e379) / 0.07f)));
        }
    }
    let _e385 = w1_;
    let _e386 = w1_;
    let _e388 = w1_;
    w1_ = ((_e385 * _e386) * (vec2(3f) - (_e388 * 2f)));
    let _e394 = w1_[0u];
    let _e396 = w1_[1u];
    if ((_e394 + _e396) == 0f) {
        let _e399 = (*uv_1);
        param_5 = _e399;
        let _e400 = cell_1;
        param_6 = _e400;
        let _e401 = (*lod_1);
        param_7 = _e401;
        let _e402 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e402;
    }
    let _e403 = w1_;
    w0_ = (vec2(1f) - _e403);
    let _e407 = w0_[0u];
    let _e409 = w0_[1u];
    wa = (_e407 * _e409);
    let _e412 = w1_[0u];
    let _e414 = w0_[1u];
    wb = (_e412 * _e414);
    let _e417 = w0_[0u];
    let _e419 = w1_[1u];
    wc = (_e417 * _e419);
    let _e422 = w1_[0u];
    let _e424 = w1_[1u];
    wd = (_e422 * _e424);
    let _e426 = wa;
    let _e427 = (*uv_1);
    param_8 = _e427;
    let _e428 = cell_1;
    param_9 = _e428;
    let _e429 = (*lod_1);
    param_10 = _e429;
    let _e430 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e430 * _e426);
    let _e432 = wb;
    if (_e432 > 0f) {
        let _e434 = wb;
        let _e435 = cell_1;
        let _e437 = nb[0u];
        let _e440 = (*uv_1);
        param_11 = _e440;
        param_12 = (_e435 + vec2<f32>(_e437, 0f));
        let _e441 = (*lod_1);
        param_13 = _e441;
        let _e442 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e444 = r;
        r = (_e444 + (_e442 * _e434));
    }
    let _e446 = wc;
    if (_e446 > 0f) {
        let _e448 = wc;
        let _e449 = cell_1;
        let _e451 = nb[1u];
        let _e454 = (*uv_1);
        param_14 = _e454;
        param_15 = (_e449 + vec2<f32>(0f, _e451));
        let _e455 = (*lod_1);
        param_16 = _e455;
        let _e456 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e458 = r;
        r = (_e458 + (_e456 * _e448));
    }
    let _e460 = wd;
    if (_e460 > 0f) {
        let _e462 = wd;
        let _e463 = cell_1;
        let _e464 = nb;
        let _e466 = (*uv_1);
        param_17 = _e466;
        param_18 = (_e463 + _e464);
        let _e467 = (*lod_1);
        param_19 = _e467;
        let _e468 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e470 = r;
        r = (_e470 + (_e468 * _e462));
    }
    let _e472 = r;
    let _e473 = wa;
    let _e474 = wa;
    let _e476 = wb;
    let _e477 = wb;
    let _e480 = wc;
    let _e481 = wc;
    let _e484 = wd;
    let _e485 = wd;
    return (_e472 * inverseSqrt(((((_e473 * _e474) + (_e476 * _e477)) + (_e480 * _e481)) + (_e484 * _e485))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e315 = (*v);
    x_1 = (clamp(_e315, 0f, 1f) * 255f);
    let _e318 = x_1;
    i_1 = i32(min(floor(_e318), 254f));
    let _e322 = (*_ix_T);
    let _e323 = i_1;
    let _e327 = unnamed_2.B_CRV[(_e322 + _e323)];
    let _e328 = (*_ix_T);
    let _e329 = i_1;
    let _e334 = unnamed_2.B_CRV[(_e328 + (_e329 + 1i))];
    let _e335 = x_1;
    let _e336 = i_1;
    return mix(_e327, _e334, (_e335 - f32(_e336)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e314 = (*v_1);
    x_2 = (clamp(_e314, 0f, 1f) * 255f);
    let _e317 = x_2;
    i_2 = i32(min(floor(_e317), 254f));
    let _e321 = i_2;
    let _e324 = unnamed_2.B_CRV[_e321];
    let _e325 = i_2;
    let _e329 = unnamed_2.B_CRV[(_e325 + 1i)];
    let _e330 = x_2;
    let _e331 = i_2;
    return mix(_e324, _e329, (_e330 - f32(_e331)));
}

fn hue2rgb_u0028_f1_u003b(h_1: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e313 = (*h_1);
    p = (abs(((fract((vec3(_e313) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e323 = p;
    return clamp(_e323, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e315 = (*c_1)[0u];
    let _e317 = K;
    let _e323 = K[3u];
    p_1 = abs(((fract((vec3(_e315) + _e317.xyz)) * 6f) - vec3(_e323)));
    let _e328 = (*c_1)[2u];
    let _e330 = K[0u];
    let _e332 = p_1;
    let _e334 = K[0u];
    let _e339 = (*c_1)[1u];
    return (mix(vec3(_e330), clamp((_e332 - vec3(_e334)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e339)) * _e328);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e315 = (*h_2);
    let _e317 = (*center);
    a_2 = (((_e315 * 360f) - _e317) + 180f);
    let _e320 = a_2;
    let _e321 = a_2;
    m = (_e320 - (360f * floor((_e321 / 360f))));
    let _e326 = m;
    return abs((_e326 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_20: f32;
    var param_21: f32;

    let _e319 = (*hue);
    param_20 = _e319;
    let _e320 = (*cen);
    param_21 = _e320;
    let _e321 = hueDist_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    w = max((1f - (_e321 / 40f)), 0f);
    let _e325 = w;
    let _e326 = w;
    let _e328 = w;
    w = ((_e325 * _e326) * (3f - (2f * _e328)));
    let _e332 = w;
    let _e333 = (*dh);
    let _e334 = (*ds);
    let _e335 = (*dl);
    return (vec3<f32>(_e333, _e334, _e335) * _e332);
}

fn rgb2hsv_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K_1: vec4<f32>;
    var p_2: vec4<f32>;
    var local: vec4<f32>;
    var q: vec4<f32>;
    var local_1: vec4<f32>;
    var d: f32;
    var e: f32;

    K_1 = vec4<f32>(0f, -0.33333334f, 0.6666667f, -1f);
    let _e320 = (*c_2)[1u];
    let _e322 = (*c_2)[2u];
    if (_e320 >= _e322) {
        let _e325 = (*c_2)[1u];
        let _e327 = (*c_2)[2u];
        let _e329 = K_1[0u];
        let _e331 = K_1[1u];
        local = vec4<f32>(_e325, _e327, _e329, _e331);
    } else {
        let _e334 = (*c_2)[2u];
        let _e336 = (*c_2)[1u];
        let _e338 = K_1[3u];
        let _e340 = K_1[2u];
        local = vec4<f32>(_e334, _e336, _e338, _e340);
    }
    let _e342 = local;
    p_2 = _e342;
    let _e344 = (*c_2)[0u];
    let _e346 = p_2[0u];
    if (_e344 >= _e346) {
        let _e349 = (*c_2)[0u];
        let _e351 = p_2[1u];
        let _e353 = p_2[2u];
        let _e355 = p_2[0u];
        local_1 = vec4<f32>(_e349, _e351, _e353, _e355);
    } else {
        let _e358 = p_2[0u];
        let _e360 = p_2[1u];
        let _e362 = p_2[3u];
        let _e364 = (*c_2)[0u];
        local_1 = vec4<f32>(_e358, _e360, _e362, _e364);
    }
    let _e366 = local_1;
    q = _e366;
    let _e368 = q[0u];
    let _e370 = q[3u];
    let _e372 = q[1u];
    d = (_e368 - min(_e370, _e372));
    e = 0.0000000001f;
    let _e376 = q[2u];
    let _e378 = q[3u];
    let _e380 = q[1u];
    let _e382 = d;
    let _e384 = e;
    let _e389 = d;
    let _e391 = q[0u];
    let _e392 = e;
    let _e396 = q[0u];
    return vec3<f32>(abs((_e376 + ((_e378 - _e380) / ((6f * _e382) + _e384)))), (_e389 / (_e391 + _e392)), _e396);
}

fn skinChroma_u0028_vf3_u003b_f1_u003b(rgbIn: ptr<function, vec3<f32>>, skinRange: ptr<function, f32>) -> f32 {
    var rgb: vec3<f32>;
    var y: f32;
    var cc: vec2<f32>;
    var q_1: vec2<f32>;
    var e_1: f32;
    var mx: f32;
    var mn: f32;
    var sat: f32;
    var sw: f32;
    var hr: f32;
    var hw: f32;
    var ord: f32;

    let _e325 = (*rgbIn);
    rgb = clamp(_e325, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e327 = rgb;
    y = dot(_e327, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e330 = rgb[2u];
    let _e331 = y;
    let _e335 = rgb[0u];
    let _e336 = y;
    cc = vec2<f32>(((_e330 - _e331) * 0.564f), ((_e335 - _e336) * 0.713f));
    let _e340 = cc;
    let _e342 = (*skinRange);
    q_1 = ((_e340 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e342)));
    let _e346 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e346)));
    let _e351 = rgb[0u];
    let _e353 = rgb[1u];
    let _e355 = rgb[2u];
    mx = max(_e351, max(_e353, _e355));
    let _e359 = rgb[0u];
    let _e361 = rgb[1u];
    let _e363 = rgb[2u];
    mn = min(_e359, min(_e361, _e363));
    let _e366 = mx;
    let _e367 = mn;
    let _e369 = mx;
    sat = ((_e366 - _e367) / max(_e369, 0.001f));
    let _e372 = sat;
    let _e374 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e372) * (1f - smoothstep(0.52f, 0.7f, _e374)));
    let _e379 = rgb[1u];
    let _e381 = rgb[2u];
    let _e384 = rgb[0u];
    let _e386 = rgb[2u];
    hr = ((_e379 - _e381) / max((_e384 - _e386), 0.001f));
    let _e390 = hr;
    let _e392 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e390) * (1f - smoothstep(0.52f, 0.66f, _e392)));
    let _e397 = rgb[0u];
    let _e399 = rgb[1u];
    let _e403 = rgb[1u];
    let _e405 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e397 - _e399)) * smoothstep(-0.01f, 0.04f, (_e403 - _e405)));
    let _e409 = e_1;
    let _e410 = sw;
    let _e412 = hw;
    let _e414 = ord;
    return (((_e409 * _e410) * _e412) * _e414);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e320 = (*lod_2);
    let _e323 = (*size);
    o = (vec2((exp2(_e320) * 0.6f)) / _e323);
    let _e326 = (*lod_2);
    let _e327 = (*blurScale);
    l_2 = max((_e326 - _e327), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e330 = (*uv_2);
    let _e331 = l_2;
    let _e332 = textureSampleLevel(T_blurT, sLin, _e330, _e331);
    let _e334 = z;
    let _e335 = u;
    s = (clamp(_e332.xyz, _e334, _e335) * 0.4f);
    let _e338 = (*uv_2);
    let _e340 = o[0u];
    let _e343 = l_2;
    let _e344 = textureSampleLevel(T_blurT, sLin, (_e338 + vec2<f32>(_e340, 0f)), _e343);
    let _e346 = z;
    let _e347 = u;
    let _e350 = s;
    s = (_e350 + (clamp(_e344.xyz, _e346, _e347) * 0.15f));
    let _e352 = (*uv_2);
    let _e354 = o[0u];
    let _e357 = l_2;
    let _e358 = textureSampleLevel(T_blurT, sLin, (_e352 - vec2<f32>(_e354, 0f)), _e357);
    let _e360 = z;
    let _e361 = u;
    let _e364 = s;
    s = (_e364 + (clamp(_e358.xyz, _e360, _e361) * 0.15f));
    let _e366 = (*uv_2);
    let _e368 = o[1u];
    let _e371 = l_2;
    let _e372 = textureSampleLevel(T_blurT, sLin, (_e366 + vec2<f32>(0f, _e368)), _e371);
    let _e374 = z;
    let _e375 = u;
    let _e378 = s;
    s = (_e378 + (clamp(_e372.xyz, _e374, _e375) * 0.15f));
    let _e380 = (*uv_2);
    let _e382 = o[1u];
    let _e385 = l_2;
    let _e386 = textureSampleLevel(T_blurT, sLin, (_e380 - vec2<f32>(0f, _e382)), _e385);
    let _e388 = z;
    let _e389 = u;
    let _e392 = s;
    s = (_e392 + (clamp(_e386.xyz, _e388, _e389) * 0.15f));
    let _e394 = s;
    return _e394;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_22: vec3<f32>;
    var param_23: f32;

    let _e316 = (*rgb_1);
    y_1 = dot(clamp(_e316, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e319 = (*rgb_1);
    param_22 = _e319;
    let _e320 = (*skinRange_1);
    param_23 = _e320;
    let _e321 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_22), (&param_23));
    let _e322 = y_1;
    let _e325 = y_1;
    return ((_e321 * smoothstep(0.07f, 0.2f, _e322)) * (1f - smoothstep(0.93f, 1f, _e325)));
}

fn applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b(c_3: ptr<function, vec3<f32>>, uv_3: ptr<function, vec2<f32>>, skinGain: ptr<function, f32>, size_1: ptr<function, vec2<f32>>, blurScale_1: ptr<function, f32>, skinReg: ptr<function, f32>, regMask: ptr<function, f32>) -> vec3<f32> {
    var rng: f32;
    var sk: f32;
    var param_24: vec3<f32>;
    var param_25: f32;
    var lod_3: f32;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: vec2<f32>;
    var param_29: f32;
    var param_30: vec3<f32>;
    var param_31: f32;
    var yy: f32;
    var I: f32;
    var Q: f32;
    var ang: f32;
    var ca: f32;
    var sa: f32;
    var I2_: f32;
    var Q2_: f32;
    var phi_1003_: bool;

    let _e339 = unnamed_1.B_P[12i];
    let _e341 = (abs(_e339) > 0.001f);
    phi_1003_ = _e341;
    if _e341 {
        let _e342 = (*skinGain);
        let _e344 = (*skinReg);
        phi_1003_ = ((_e342 > 0f) || (_e344 > 0.5f));
    }
    let _e348 = phi_1003_;
    if !(_e348) {
        let _e350 = (*c_3);
        return _e350;
    }
    let _e353 = unnamed_1.B_P[13i];
    rng = _e353;
    let _e354 = (*c_3);
    param_24 = _e354;
    let _e355 = rng;
    param_25 = _e355;
    let _e356 = skinMask_u0028_vf3_u003b_f1_u003b((&param_24), (&param_25));
    sk = _e356;
    let _e357 = (*skinReg);
    if (_e357 > 0.5f) {
        let _e359 = (*regMask);
        let _e361 = sk;
        sk = (_e361 * smoothstep(0.08f, 0.55f, _e359));
    } else {
        let _e363 = (*skinGain);
        let _e364 = sk;
        sk = (_e364 * _e363);
    }
    let _e366 = sk;
    let _e368 = (*skinReg);
    if ((_e366 > 0f) && (_e368 < 0.5f)) {
        let _e372 = (*size_1)[0u];
        let _e374 = (*size_1)[1u];
        lod_3 = clamp(log2((max(_e372, _e374) * 0.008f)), 2f, 8f);
        let _e379 = (*uv_3);
        param_26 = _e379;
        let _e380 = lod_3;
        param_27 = _e380;
        let _e381 = (*size_1);
        param_28 = _e381;
        let _e382 = (*blurScale_1);
        param_29 = _e382;
        let _e383 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_26), (&param_27), (&param_28), (&param_29));
        param_30 = _e383;
        let _e384 = rng;
        param_31 = _e384;
        let _e385 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_30), (&param_31));
        let _e387 = sk;
        sk = (_e387 * smoothstep(0.03f, 0.4f, _e385));
    }
    let _e389 = sk;
    if (_e389 > 0f) {
        let _e391 = (*c_3);
        yy = dot(_e391, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e393 = (*c_3);
        I = dot(_e393, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e395 = (*c_3);
        Q = dot(_e395, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e399 = unnamed_1.B_P[12i];
        let _e402 = sk;
        ang = ((-(_e399) * 0.32f) * _e402);
        let _e404 = ang;
        ca = cos(_e404);
        let _e406 = ang;
        sa = sin(_e406);
        let _e408 = I;
        let _e409 = ca;
        let _e411 = Q;
        let _e412 = sa;
        I2_ = ((_e408 * _e409) - (_e411 * _e412));
        let _e415 = I;
        let _e416 = sa;
        let _e418 = Q;
        let _e419 = ca;
        Q2_ = ((_e415 * _e416) + (_e418 * _e419));
        let _e422 = yy;
        let _e423 = I2_;
        let _e426 = Q2_;
        let _e429 = yy;
        let _e430 = I2_;
        let _e433 = Q2_;
        let _e436 = yy;
        let _e437 = I2_;
        let _e440 = Q2_;
        (*c_3) = max(vec3<f32>(((_e422 + (0.956f * _e423)) + (0.621f * _e426)), ((_e429 - (0.272f * _e430)) - (0.647f * _e433)), ((_e436 - (1.106f * _e437)) + (1.703f * _e440))), vec3<f32>(0f, 0f, 0f));
    }
    let _e445 = (*c_3);
    return _e445;
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_4: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_32: f32;

    let _e318 = unnamed_1.B_P[14i];
    let _e319 = (*imgBlack);
    fd = (_e318 * clamp((1f - (_e319 / 0.14f)), 0.3f, 1f));
    let _e326 = unnamed_1.B_P[74i];
    param_32 = (_e326 / 360f);
    let _e328 = hue2rgb_u0028_f1_u003b((&param_32));
    let _e332 = unnamed_1.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e328 * 1.15f), vec3((clamp(_e332, 0f, 1f) * 0.8f)));
    let _e337 = (*c_4);
    let _e338 = fd;
    let _e342 = fd;
    let _e344 = (*c_4);
    let _e350 = fog;
    return ((_e337 * (1f - (_e338 * 0.04f))) + ((pow(clamp((vec3(1f) - _e344), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e342 * 0.17f)) * _e350));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_5: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e314 = (*a_3);
    let _e315 = (*b_2);
    let _e316 = (*c_5);
    return select(_e314, _e315, _e316);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e313 = (*a_4);
    let _e314 = (*b_3);
    return (_e313 >= _e314);
}

fn toSrgb22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e312 = (*c_6);
    return pow(max(_e312, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e318 = (*x_3)[0u];
    let _e320 = (*x_3)[1u];
    let _e322 = (*x_3)[2u];
    m_1 = max(_e318, max(_e320, _e322));
    let _e325 = m_1;
    let _e326 = (*knee);
    if (_e325 <= _e326) {
        let _e328 = (*x_3);
        return _e328;
    }
    let _e329 = (*knee);
    a_5 = max((1f - _e329), 0.001f);
    let _e332 = (*knee);
    let _e333 = a_5;
    let _e334 = m_1;
    let _e335 = (*knee);
    let _e337 = a_5;
    m2_ = (_e332 + (_e333 * tanh(((_e334 - _e335) / _e337))));
    let _e342 = (*x_3);
    let _e343 = m2_;
    let _e344 = m_1;
    y_2 = (_e342 * (_e343 / _e344));
    let _e347 = y_2;
    let _e348 = m2_;
    let _e350 = m_1;
    return mix(_e347, vec3(_e348), vec3(smoothstep(1f, 2.2f, _e350)));
}

fn toLin22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e312 = (*c_7);
    return pow(max(_e312, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn srcFix_u0028_vf4_u003b(c_8: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_6: vec3<f32>;
    var l_3: vec3<f32>;
    var s_1: vec3<f32>;

    let _e317 = unnamed.FULL[2u];
    if (_e317 == 0u) {
        let _e319 = (*c_8);
        return _e319;
    }
    let _e320 = (*c_8);
    a_6 = abs(_e320.xyz);
    let _e323 = (*c_8);
    let _e326 = a_6;
    let _e332 = a_6;
    let _e335 = a_6;
    l_3 = (sign(_e323.xyz) * select(pow(((_e326 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e332 / vec3(12.92f)), (_e335 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e339 = l_3;
    let _e341 = l_3;
    let _e343 = l_3;
    s_1 = vec3<f32>(dot(_e339, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e341, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e343, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e346 = s_1;
    a_6 = abs(_e346);
    let _e348 = s_1;
    let _e350 = a_6;
    let _e355 = a_6;
    let _e357 = a_6;
    let _e360 = (sign(_e348) * select(((pow(_e350, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e355 * 12.92f), (_e357 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e362 = (*c_8)[3u];
    return vec4<f32>(_e360.x, _e360.y, _e360.z, _e362);
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st: ptr<function, i32>, T: ptr<function, f32>, pt: ptr<function, bool>) -> vec3<f32> {
    var m_2: vec3<f32>;

    m_2 = vec3<f32>(1f, 1f, 1f);
    let _e315 = (*st);
    if (_e315 == 2i) {
        m_2 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e317 = (*st);
        if (_e317 == 3i) {
            m_2 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e319 = (*st);
            if (_e319 == 4i) {
                m_2 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e321 = (*st);
                if (_e321 == 5i) {
                    m_2 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e323 = (*st);
                    if (_e323 == 6i) {
                        m_2 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e325 = (*st);
                        if (_e325 == 7i) {
                            m_2 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e327 = (*st);
                            if (_e327 == 9i) {
                                let _e329 = (*pt);
                                m_2 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e329));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e332 = m_2;
    let _e333 = (*T);
    return (_e332 * _e333);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_33: i32;
    var param_34: f32;
    var param_35: bool;
    var scx: f32;
    var scy: f32;
    var local_2: f32;
    var phi_375_: bool;
    var phi_445_: bool;

    let _e323 = (*enabled);
    phi_375_ = _e323;
    if _e323 {
        let _e326 = unnamed_1.B_P[80i];
        phi_375_ = (_e326 > 0.5f);
    }
    let _e329 = phi_375_;
    g.on = _e329;
    g.st = 0i;
    g.T = 0f;
    g.cen = vec2<f32>(0f, 0f);
    g.hp = vec2<f32>(0f, 0f);
    g.sc = 1f;
    let _e336 = (*outSize);
    g.cv = _e336;
    let _e339 = g.on;
    if !(_e339) {
        let _e341 = g;
        return _e341;
    }
    let _e344 = unnamed_1.B_P[82i];
    eq = (_e344 > 0.5f);
    let _e348 = unnamed_1.B_P[80i];
    g.st = i32((_e348 + 0.5f));
    let _e353 = (*outSize)[0u];
    let _e355 = (*outSize)[1u];
    let _e359 = unnamed_1.B_P[81i];
    g.T = (min(_e353, _e355) * (0.012f + (0.2f * _e359)));
    let _e365 = (*outSize)[1u];
    let _e367 = (*outSize)[0u];
    let _e370 = g.st;
    param_33 = _e370;
    let _e372 = g.T;
    param_34 = _e372;
    param_35 = (_e365 > _e367);
    let _e373 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_33), (&param_34), (&param_35));
    mg = _e373;
    let _e374 = eq;
    if _e374 {
        let _e375 = (*canvasSize);
        g.cv = _e375;
        let _e378 = (*canvasSize)[0u];
        let _e379 = (_e378 < 0.5f);
        phi_445_ = _e379;
        if !(_e379) {
            let _e382 = (*canvasSize)[1u];
            phi_445_ = (_e382 < 0.5f);
        }
        let _e385 = phi_445_;
        if _e385 {
            let _e387 = (*outSize)[0u];
            let _e389 = mg[0u];
            let _e393 = (*outSize)[1u];
            let _e395 = mg[1u];
            let _e398 = mg[2u];
            g.cv = floor((vec2<f32>((_e387 + (2f * _e389)), ((_e393 + _e395) + _e398)) + vec2(0.5f)));
        }
    }
    let _e406 = (*outSize)[0u];
    let _e408 = mg[0u];
    let _e412 = (*outSize)[0u];
    scx = ((_e406 - (2f * _e408)) / _e412);
    let _e415 = (*outSize)[1u];
    let _e417 = mg[1u];
    let _e420 = mg[2u];
    let _e423 = (*outSize)[1u];
    scy = (((_e415 - _e417) - _e420) / _e423);
    let _e425 = eq;
    if _e425 {
        local_2 = 1f;
    } else {
        let _e426 = scx;
        let _e427 = scy;
        local_2 = max(min(_e426, _e427), 0.05f);
    }
    let _e430 = local_2;
    g.sc = _e430;
    let _e433 = mg[2u];
    let _e435 = mg[1u];
    g.cen = vec2<f32>(0f, ((_e433 - _e435) * 0.5f));
    let _e440 = (*outSize);
    let _e443 = g.sc;
    g.hp = ((_e440 * 0.5f) * _e443);
    let _e446 = g;
    return _e446;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_1: vec2<f32>;
    var fg: FrameGeo;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var param_38: bool;
    var cvSize: vec2<f32>;
    var size_2: vec2<f32>;
    var dO: vec2<f32>;
    var dU: vec2<f32>;
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp: vec2<f32>;
    var uv_4: vec2<f32>;
    var fuv: vec2<f32>;
    var frL: vec4<f32>;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var fo: vec3<f32>;
    var local_3: vec3<f32>;
    var param_39: vec3<f32>;
    var param_40: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_41: vec4<f32>;
    var base: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var org: vec3<f32>;
    var c_9: vec3<f32>;
    var t: vec2<f32>;
    var bl: vec3<f32>;
    var param_42: vec4<f32>;
    var param_43: vec4<f32>;
    var param_44: vec4<f32>;
    var param_45: vec4<f32>;
    var lod_4: f32;
    var bl_1: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var lunaH: f32;
    var d_1: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_4: f32;
    var w_1: f32;
    var b0_: vec3<f32>;
    var S: vec3<f32>;
    var t_1: f32;
    var edge: f32;
    var withLut: bool;
    var riskX: f32;
    var lin: vec3<f32>;
    var param_46: vec3<f32>;
    var risk: f32;
    var param_47: vec3<f32>;
    var param_48: f32;
    var param_49: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm: f32;
    var hm: f32;
    var pv: f32;
    var cc_1: vec3<f32>;
    var tt: vec3<f32>;
    var param_50: vec3<f32>;
    var param_51: vec3<f32>;
    var param_52: vec3<f32>;
    var param_53: vec3<f32>;
    var param_54: vec3<bool>;
    var ss: vec3<f32>;
    var sc: vec3<f32>;
    var param_55: vec3<f32>;
    var param_56: vec3<f32>;
    var param_57: vec3<f32>;
    var param_58: vec3<f32>;
    var param_59: vec3<bool>;
    var w_2: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_60: vec3<f32>;
    var param_61: f32;
    var g0_: f32;
    var satM: f32;
    var k: f32;
    var dk: f32;
    var param_62: vec3<f32>;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: vec2<f32>;
    var param_66: f32;
    var param_67: f32;
    var param_68: f32;
    var hsv: vec3<f32>;
    var param_69: vec3<f32>;
    var sw_1: f32;
    var d_2: vec3<f32>;
    var param_70: f32;
    var param_71: f32;
    var param_72: f32;
    var param_73: f32;
    var param_74: f32;
    var param_75: f32;
    var param_76: f32;
    var param_77: f32;
    var param_78: f32;
    var param_79: f32;
    var param_80: f32;
    var param_81: f32;
    var param_82: f32;
    var param_83: f32;
    var param_84: f32;
    var param_85: f32;
    var param_86: f32;
    var param_87: f32;
    var param_88: f32;
    var param_89: f32;
    var param_90: f32;
    var param_91: f32;
    var param_92: f32;
    var param_93: f32;
    var param_94: f32;
    var param_95: f32;
    var param_96: f32;
    var param_97: f32;
    var param_98: f32;
    var param_99: f32;
    var param_100: f32;
    var param_101: f32;
    var param_102: f32;
    var param_103: f32;
    var param_104: f32;
    var param_105: f32;
    var param_106: f32;
    var param_107: f32;
    var param_108: f32;
    var param_109: f32;
    var param_110: vec3<f32>;
    var q_2: vec3<f32>;
    var lc: vec3<f32>;
    var o_1: vec3<f32>;
    var yo: f32;
    var cc_2: vec3<f32>;
    var co: vec3<f32>;
    var n: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var param_111: vec3<f32>;
    var param_112: f32;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_113: f32;
    var hc3_: vec3<f32>;
    var param_114: f32;
    var mc3_: vec3<f32>;
    var param_115: f32;
    var ct: vec3<f32>;
    var lo: f32;
    var lc_1: f32;
    var cn3_: vec3<f32>;
    var co_1: f32;
    var cn: f32;
    var lq_1: f32;
    var budget: f32;
    var allow: f32;
    var xq: f32;
    var yq: f32;
    var local_5: f32;
    var q_3: vec3<f32>;
    var param_116: f32;
    var param_117: i32;
    var param_118: f32;
    var param_119: i32;
    var param_120: f32;
    var r_1: f32;
    var co_2: vec3<f32>;
    var cf: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_121: vec2<f32>;
    var param_122: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_123: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var ampL: f32;
    var param_127: f32;
    var param_128: f32;
    var param_129: f32;
    var param_130: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_1755_: bool;
    var phi_1862_: bool;
    var phi_1868_: bool;
    var phi_1874_: bool;
    var phi_1891_: bool;
    var phi_1901_: bool;
    var phi_1911_: bool;
    var phi_1921_: bool;
    var phi_2243_: bool;
    var phi_3171_: bool;
    var phi_3179_: bool;

    let _e517 = gl_GlobalInvocationID_1;
    let _e520 = unnamed.TILE;
    gid = (_e517.xy + _e520.xy);
    let _e525 = unnamed_4.B_X.outW;
    let _e528 = unnamed_4.B_X.outH;
    outSize_1 = vec2<f32>(_e525, _e528);
    let _e532 = unnamed_4.B_X.canvasW;
    let _e535 = unnamed_4.B_X.canvasH;
    let _e537 = outSize_1;
    param_36 = _e537;
    param_37 = vec2<f32>(_e532, _e535);
    param_38 = false;
    let _e538 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_36), (&param_37), (&param_38));
    fg = _e538;
    let _e540 = fg.cv;
    cvSize = _e540;
    let _e542 = gid[0u];
    let _e545 = cvSize[0u];
    let _e546 = (f32(_e542) >= _e545);
    phi_1755_ = _e546;
    if !(_e546) {
        let _e549 = gid[1u];
        let _e552 = cvSize[1u];
        phi_1755_ = (f32(_e549) >= _e552);
    }
    let _e555 = phi_1755_;
    if _e555 {
        return;
    }
    let _e556 = textureDimensions(T_src, 0i);
    let _e561 = textureDimensions(T_src, 0i);
    size_2 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e556).x)), f32(bitcast<u32>(vec2<i32>(_e561).y)));
    let _e568 = gid[0u];
    let _e572 = cvSize[0u];
    let _e576 = cvSize[1u];
    let _e579 = gid[1u];
    dO = vec2<f32>(((f32(_e568) + 0.5f) - (0.5f * _e572)), (((0.5f * _e576) - f32(_e579)) - 0.5f));
    let _e584 = dO;
    dU = _e584;
    let _e586 = dU[0u];
    let _e588 = dU[1u];
    dP = vec2<f32>(_e586, -(_e588));
    let _e591 = dP;
    let _e594 = unnamed_4.B_X.offX;
    let _e597 = unnamed_4.B_X.offY;
    dd = (_e591 + vec2<f32>(_e594, _e597));
    let _e600 = size_2;
    let _e604 = unnamed_4.B_X.m0_;
    let _e606 = dd[0u];
    let _e610 = unnamed_4.B_X.m1_;
    let _e612 = dd[1u];
    let _e617 = unnamed_4.B_X.m2_;
    let _e619 = dd[0u];
    let _e623 = unnamed_4.B_X.m3_;
    let _e625 = dd[1u];
    sp = ((_e600 * 0.5f) + vec2<f32>(((_e604 * _e606) + (_e610 * _e612)), ((_e617 * _e619) + (_e623 * _e625))));
    let _e630 = sp;
    let _e631 = size_2;
    uv_4 = (_e630 / _e631);
    let _e633 = dP;
    let _e634 = outSize_1;
    fuv = ((_e633 / _e634) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e639 = fuv[0u];
    let _e640 = (_e639 >= 0f);
    phi_1862_ = _e640;
    if _e640 {
        let _e642 = fuv[0u];
        phi_1862_ = (_e642 <= 1f);
    }
    let _e645 = phi_1862_;
    phi_1868_ = _e645;
    if _e645 {
        let _e647 = fuv[1u];
        phi_1868_ = (_e647 >= 0f);
    }
    let _e650 = phi_1868_;
    phi_1874_ = _e650;
    if _e650 {
        let _e652 = fuv[1u];
        phi_1874_ = (_e652 <= 1f);
    }
    let _e655 = phi_1874_;
    inCrop = _e655;
    let _e656 = size_2;
    ep = (vec2(1.5f) / _e656);
    let _e659 = inCrop;
    let _e660 = !(_e659);
    phi_1891_ = _e660;
    if !(_e660) {
        let _e663 = uv_4[0u];
        let _e665 = ep[0u];
        phi_1891_ = (_e663 < -(_e665));
    }
    let _e669 = phi_1891_;
    phi_1901_ = _e669;
    if !(_e669) {
        let _e672 = uv_4[1u];
        let _e674 = ep[1u];
        phi_1901_ = (_e672 < -(_e674));
    }
    let _e678 = phi_1901_;
    phi_1911_ = _e678;
    if !(_e678) {
        let _e681 = uv_4[0u];
        let _e683 = ep[0u];
        phi_1911_ = (_e681 > (1f + _e683));
    }
    let _e687 = phi_1911_;
    phi_1921_ = _e687;
    if !(_e687) {
        let _e690 = uv_4[1u];
        let _e692 = ep[1u];
        phi_1921_ = (_e690 > (1f + _e692));
    }
    let _e696 = phi_1921_;
    if _e696 {
        bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
        let _e697 = gid;
        let _e700 = unnamed.TILE;
        let _e704 = bgc;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e697) - bitcast<vec2<i32>>(_e700.xy)), _e704);
        return;
    }
    let _e706 = size_2[0u];
    let _e708 = size_2[1u];
    maxdim = max(_e706, _e708);
    let _e710 = uv_4;
    let _e711 = textureSampleLevel(T_src, sLin, _e710, 0f);
    param_41 = _e711;
    let _e712 = srcFix_u0028_vf4_u003b((&param_41));
    wide0_ = _e712.xyz;
    let _e714 = wide0_;
    base = clamp(_e714, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e718 = unnamed_4.B_X.r4_;
    if (_e718 > 0.5f) {
        let _e720 = wide0_;
        let _e721 = base;
        let _e725 = wide0_[0u];
        let _e727 = wide0_[1u];
        let _e729 = wide0_[2u];
        wide = (clamp((_e720 - _e721), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e725, min(_e727, _e729)))));
    }
    pmV = 0f;
    let _e735 = base;
    org = _e735;
    let _e736 = base;
    c_9 = _e736;
    let _e739 = unnamed_1.B_P[6i];
    if (_e739 > 0f) {
        let _e742 = outSize_1[0u];
        let _e744 = outSize_1[1u];
        let _e748 = unnamed_4.B_X.grainScale;
        let _e754 = unnamed_4.B_X.grainScale;
        let _e755 = size_2;
        t = (vec2(max(1f, ((max(_e742, _e744) * _e748) / 1600f))) / (_e755 * _e754));
        let _e759 = uv_4;
        let _e761 = t[0u];
        let _e764 = textureSampleLevel(T_src, sLin, (_e759 + vec2<f32>(_e761, 0f)), 0f);
        param_42 = _e764;
        let _e765 = srcFix_u0028_vf4_u003b((&param_42));
        let _e768 = uv_4;
        let _e770 = t[0u];
        let _e773 = textureSampleLevel(T_src, sLin, (_e768 - vec2<f32>(_e770, 0f)), 0f);
        param_43 = _e773;
        let _e774 = srcFix_u0028_vf4_u003b((&param_43));
        let _e778 = uv_4;
        let _e780 = t[1u];
        let _e783 = textureSampleLevel(T_src, sLin, (_e778 + vec2<f32>(0f, _e780)), 0f);
        param_44 = _e783;
        let _e784 = srcFix_u0028_vf4_u003b((&param_44));
        let _e788 = uv_4;
        let _e790 = t[1u];
        let _e793 = textureSampleLevel(T_src, sLin, (_e788 - vec2<f32>(0f, _e790)), 0f);
        param_45 = _e793;
        let _e794 = srcFix_u0028_vf4_u003b((&param_45));
        bl = ((((clamp(_e765.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e774.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e784.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e794.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e799 = c_9;
        let _e800 = bl;
        let _e804 = unnamed_1.B_P[6i];
        let _e807 = c_9;
        c_9 = (_e807 + (((_e799 - _e800) * _e804) * 2f));
    }
    let _e811 = unnamed_1.B_P[7i];
    if (abs(_e811) > 0.001f) {
        let _e814 = maxdim;
        lod_4 = clamp(log2((_e814 / 120f)), 2f, 9f);
        let _e818 = uv_4;
        let _e819 = lod_4;
        let _e822 = unnamed_4.B_X.blurScale;
        let _e825 = textureSampleLevel(T_blurT, sLin, _e818, max((_e819 - _e822), 0f));
        bl_1 = clamp(_e825.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e828 = c_9;
        lb = dot(_e828, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e830 = bl_1;
        lbl = dot(_e830, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e832 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e832, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e840 = lb;
        let _e841 = lbl;
        let _e845 = unnamed_1.B_P[7i];
        let _e848 = mm;
        let _e850 = c_9;
        c_9 = (_e850 + vec3(((((_e840 - _e841) * _e845) * 1.6f) * _e848)));
    }
    lunaH = 0f;
    let _e855 = unnamed_4.B_X.mnR;
    if (_e855 > 0f) {
        let _e857 = sp;
        let _e860 = unnamed_4.B_X.mnX;
        let _e863 = unnamed_4.B_X.mnY;
        let _e865 = size_2;
        let _e871 = unnamed_4.B_X.mnR;
        let _e872 = maxdim;
        d_1 = (length((_e857 - (vec2<f32>(_e860, _e863) * _e865))) / (_e871 * _e872));
        let _e875 = wide0_;
        y0_ = dot(clamp(_e875, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e878 = d_1;
        let _e881 = unnamed_4.B_X.mnHalo;
        let _e884 = (_e878 < (1.35f + (1.6f * _e881)));
        phi_2243_ = _e884;
        if _e884 {
            let _e885 = y0_;
            let _e888 = unnamed_4.B_X.mnRing;
            phi_2243_ = (_e885 > _e888);
        }
        let _e891 = phi_2243_;
        if _e891 {
            let _e894 = unnamed_4.B_X.mnLow;
            let _e897 = unnamed_4.B_X.mnRing;
            gap = max((_e894 - _e897), 0.001f);
            let _e902 = unnamed_4.B_X.mnT;
            let _e905 = unnamed_4.B_X.mnLow;
            let _e908 = unnamed_4.B_X.mnMid;
            let _e912 = unnamed_4.B_X.mnK;
            let _e917 = unnamed_4.B_X.mnRing;
            let _e918 = gap;
            low = max((_e902 * pow((_e905 / _e908), _e912)), (_e917 + (0.08f * _e918)));
            let _e922 = y0_;
            let _e925 = unnamed_4.B_X.mnLow;
            if (_e922 > _e925) {
                let _e929 = unnamed_4.B_X.mnT;
                let _e930 = y0_;
                let _e933 = unnamed_4.B_X.mnMid;
                let _e937 = unnamed_4.B_X.mnK;
                let _e940 = low;
                local_4 = max((_e929 * pow((_e930 / _e933), _e937)), _e940);
            } else {
                let _e944 = unnamed_4.B_X.mnRing;
                let _e945 = y0_;
                let _e948 = unnamed_4.B_X.mnRing;
                let _e950 = low;
                let _e953 = unnamed_4.B_X.mnRing;
                let _e956 = gap;
                local_4 = (_e944 + (((_e945 - _e948) * (_e950 - _e953)) / _e956));
            }
            let _e959 = local_4;
            y1_ = _e959;
            let _e962 = unnamed_4.B_X.mnHalo;
            let _e965 = d_1;
            let _e970 = unnamed_1.B_P[50i];
            let _e977 = unnamed_1.B_P[23i];
            let _e980 = unnamed_1.B_P[25i];
            w_1 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e962)), _e965)) * (1f - clamp((_e970 * 8f), 0f, 1f))) * (1f - clamp((_e977 * _e980), 0f, 1f)));
            let _e985 = y1_;
            let _e986 = y0_;
            let _e989 = w_1;
            let _e992 = c_9;
            c_9 = (_e992 * (1f + (((_e985 / _e986) - 1f) * _e989)));
            let _e994 = wide0_;
            b0_ = clamp(_e994, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e998 = unnamed_4.B_X.mnRing;
            let _e1001 = unnamed_4.B_X.mnSkyR;
            let _e1004 = unnamed_4.B_X.mnSkyR;
            let _e1009 = unnamed_4.B_X.mnSkyB;
            let _e1015 = unnamed_4.B_X.mnSkyB;
            S = (vec3<f32>(_e1001, (((1f - (0.2126f * _e1004)) - (0.0722f * _e1009)) / 0.7152f), _e1015) * _e998);
            let _e1018 = y0_;
            let _e1021 = unnamed_4.B_X.mnRing;
            let _e1023 = gap;
            t_1 = ((_e1018 - _e1021) / _e1023);
            let _e1027 = unnamed_4.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1027 > 0f));
            let _e1030 = S;
            let _e1031 = b0_;
            let _e1032 = S;
            let _e1034 = y1_;
            let _e1037 = unnamed_4.B_X.mnRing;
            let _e1039 = y0_;
            let _e1042 = unnamed_4.B_X.mnRing;
            let _e1047 = b0_;
            let _e1048 = y1_;
            let _e1049 = y0_;
            let _e1053 = w_1;
            let _e1054 = t_1;
            let _e1057 = y0_;
            let _e1060 = unnamed_4.B_X.mnLow;
            let _e1064 = unnamed_4.B_X.mnMid;
            let _e1067 = unnamed_4.B_X.mnLow;
            let _e1069 = gap;
            let _e1076 = edge;
            let _e1078 = edge;
            let _e1079 = d_1;
            let _e1083 = c_9;
            c_9 = (_e1083 + (((_e1030 + ((_e1031 - _e1032) * ((_e1034 - _e1037) / (_e1039 - _e1042)))) - (_e1047 * (_e1048 / _e1049))) * (((_e1053 * smoothstep(0f, 0.3f, _e1054)) * (1f - smoothstep(0f, 1f, ((_e1057 - _e1060) / max((_e1064 - _e1067), (0.35f * _e1069)))))) * smoothstep((_e1076 - 0.11f), _e1078, _e1079))));
            let _e1085 = w_1;
            let _e1088 = unnamed_4.B_X.mnDim;
            let _e1090 = t_1;
            lunaH = ((_e1085 * _e1088) * min(_e1090, 1f));
        }
    }
    let _e1095 = unnamed_4.B_X.lutAmt;
    withLut = (_e1095 > 0f);
    let _e1099 = unnamed_1.B_P[17i];
    let _e1102 = unnamed_1.B_P[19i];
    let _e1106 = unnamed_1.B_P[29i];
    let _e1110 = unnamed_1.B_P[34i];
    let _e1115 = unnamed_1.B_P[26i];
    let _e1119 = unnamed_1.B_P[28i];
    let _e1124 = unnamed_1.B_P[20i];
    let _e1128 = unnamed_1.B_P[22i];
    let _e1133 = unnamed_1.B_P[23i];
    let _e1137 = unnamed_1.B_P[25i];
    riskX = (((((_e1099 * _e1102) + ((0.5f * _e1106) * _e1110)) + ((0.4f * _e1115) * _e1119)) + ((0.3f * _e1124) * _e1128)) + ((0.25f * _e1133) * _e1137));
    let _e1140 = c_9;
    param_46 = _e1140;
    let _e1141 = toLin22_u0028_vf3_u003b((&param_46));
    lin = _e1141;
    let _e1144 = unnamed_1.B_P[0i];
    let _e1146 = lin;
    lin = (_e1146 * exp2(_e1144));
    let _e1150 = unnamed_1.B_P[8i];
    let _e1154 = lin[0u];
    lin[0u] = (_e1154 * (1f + (_e1150 * 0.3f)));
    let _e1159 = unnamed_1.B_P[8i];
    let _e1163 = lin[2u];
    lin[2u] = (_e1163 * (1f - (_e1159 * 0.3f)));
    let _e1168 = unnamed_1.B_P[9i];
    let _e1172 = lin[1u];
    lin[1u] = (_e1172 * (1f - (_e1168 * 0.15f)));
    let _e1177 = unnamed_1.B_P[9i];
    let _e1181 = lin[0u];
    lin[0u] = (_e1181 * (1f + (_e1177 * 0.05f)));
    let _e1186 = unnamed_1.B_P[9i];
    let _e1190 = lin[2u];
    lin[2u] = (_e1190 * (1f + (_e1186 * 0.05f)));
    let _e1193 = withLut;
    if !(_e1193) {
    }
    let _e1197 = unnamed_1.B_P[0i];
    let _e1200 = withLut;
    let _e1201 = riskX;
    risk = clamp(((0.35f * max(_e1197, 0f)) + select(_e1201, 0f, _e1200)), 0f, 1f);
    let _e1205 = risk;
    if (_e1205 > 0f) {
        let _e1207 = risk;
        let _e1210 = lin;
        param_47 = _e1210;
        param_48 = (1f - (0.45f * _e1207));
        let _e1211 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_47), (&param_48));
        lin = _e1211;
    }
    let _e1212 = lin;
    param_49 = _e1212;
    let _e1213 = toSrgb22_u0028_vf3_u003b((&param_49));
    c_9 = _e1213;
    let _e1216 = unnamed_1.B_P[4i];
    wp = (1f - (_e1216 * 0.2f));
    let _e1221 = unnamed_1.B_P[5i];
    bp = (-(_e1221) * 0.1f);
    let _e1224 = c_9;
    let _e1225 = bp;
    let _e1228 = wp;
    let _e1229 = bp;
    c_9 = ((_e1224 - vec3(_e1225)) / vec3((_e1228 - _e1229)));
    let _e1233 = c_9;
    l_4 = dot(_e1233, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1235 = l_4;
    sm = pow(clamp((1f - _e1235), 0f, 1f), 2f);
    let _e1239 = l_4;
    hm = pow(clamp(_e1239, 0f, 1f), 2f);
    let _e1244 = unnamed_1.B_P[3i];
    let _e1246 = sm;
    let _e1248 = c_9;
    c_9 = (_e1248 + vec3(((_e1244 * 0.3f) * _e1246)));
    let _e1253 = unnamed_1.B_P[2i];
    let _e1255 = hm;
    let _e1257 = c_9;
    c_9 = (_e1257 + vec3(((_e1253 * 0.3f) * _e1255)));
    let _e1260 = c_9;
    c_9 = max(_e1260, vec3<f32>(0f, 0f, 0f));
    let _e1264 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1264, 0.25f, 0.7f), 0.6f);
    let _e1267 = c_9;
    cc_1 = clamp(_e1267, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1269 = cc_1;
    let _e1271 = pv;
    let _e1274 = cc_1;
    let _e1275 = pv;
    let _e1279 = pv;
    let _e1285 = pv;
    let _e1287 = cc_1;
    param_50 = _e1287;
    param_51 = vec3(_e1285);
    let _e1288 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_50), (&param_51));
    param_52 = vec3<f32>(0f, 0f, 0f);
    param_53 = vec3<f32>(1f, 1f, 1f);
    param_54 = _e1288;
    let _e1289 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_52), (&param_53), (&param_54));
    tt = mix(((_e1269 * 0.5f) / vec3(_e1271)), (vec3(0.5f) + (((_e1274 - vec3(_e1275)) * 0.5f) / vec3((1f - _e1279)))), _e1289);
    let _e1291 = tt;
    let _e1292 = tt;
    let _e1294 = tt;
    ss = ((_e1291 * _e1292) * (vec3(3f) - (_e1294 * 2f)));
    let _e1299 = ss;
    let _e1301 = pv;
    let _e1303 = pv;
    let _e1304 = ss;
    let _e1308 = pv;
    let _e1313 = ss;
    param_55 = _e1313;
    param_56 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1314 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_55), (&param_56));
    param_57 = vec3<f32>(0f, 0f, 0f);
    param_58 = vec3<f32>(1f, 1f, 1f);
    param_59 = _e1314;
    let _e1315 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_57), (&param_58), (&param_59));
    sc = mix(((_e1299 * 2f) * _e1301), (vec3(_e1303) + (((_e1304 - vec3(0.5f)) * 2f) * (1f - _e1308))), _e1315);
    let _e1317 = c_9;
    let _e1318 = sc;
    let _e1321 = unnamed_1.B_P[1i];
    c_9 = mix(_e1317, _e1318, vec3(clamp(_e1321, 0f, 1f)));
    let _e1327 = unnamed_1.B_P[1i];
    if (_e1327 < 0f) {
        let _e1329 = c_9;
        let _e1330 = pv;
        let _e1334 = pv;
        let _e1335 = pv;
        w_2 = (vec3(1f) - clamp((abs((_e1329 - vec3(_e1330))) / vec3(max(_e1334, (1f - _e1335)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e1343 = c_9;
        let _e1344 = pv;
        let _e1348 = unnamed_1.B_P[1i];
        let _e1351 = w_2;
        c_9 = mix(_e1343, vec3(_e1344), (_e1351 * (-(_e1348) * 0.5f)));
    }
    let _e1356 = unnamed_1.B_P[15i];
    if (_e1356 > 0f) {
        let _e1360 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e1360, 0.7f)));
        let _e1364 = c_9;
        let _e1365 = kn;
        over = max((_e1364 - vec3(_e1365)), vec3<f32>(0f, 0f, 0f));
        let _e1369 = c_9;
        let _e1370 = over;
        let _e1372 = kn;
        let _e1374 = over;
        let _e1375 = kn;
        c_9 = ((_e1369 - _e1370) + (tanh((_e1374 / vec3((1f - _e1375)))) * (1f - _e1372)));
    }
    let _e1382 = withLut;
    if !(_e1382) {
        let _e1386 = unnamed_1.B_P[14i];
        if (_e1386 > 0f) {
            let _e1388 = c_9;
            param_60 = _e1388;
            let _e1391 = unnamed_4.B_X.imgBlack;
            param_61 = _e1391;
            let _e1392 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_60), (&param_61));
            c_9 = _e1392;
        }
    }
    let _e1393 = c_9;
    g0_ = dot(_e1393, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1396 = c_9[0u];
    let _e1398 = c_9[1u];
    let _e1400 = c_9[2u];
    let _e1404 = c_9[0u];
    let _e1406 = c_9[1u];
    let _e1408 = c_9[2u];
    satM = (max(_e1396, max(_e1398, _e1400)) - min(_e1404, min(_e1406, _e1408)));
    let _e1414 = unnamed_1.B_P[10i];
    let _e1418 = unnamed_1.B_P[11i];
    let _e1419 = satM;
    k = ((1f + _e1414) * (1f + (_e1418 * (1f - clamp((_e1419 * 1.5f), 0f, 1f)))));
    let _e1426 = k;
    dk = (_e1426 - 1f);
    let _e1428 = dk;
    if (_e1428 > 0f) {
        let _e1430 = g0_;
        let _e1434 = g0_;
        let _e1439 = dk;
        dk = (_e1439 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e1430))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e1434)))));
    }
    let _e1441 = dk;
    k = (1f + _e1441);
    let _e1443 = g0_;
    let _e1445 = c_9;
    let _e1446 = k;
    c_9 = max(mix(vec3(_e1443), _e1445, vec3(_e1446)), vec3<f32>(0f, 0f, 0f));
    let _e1450 = withLut;
    if !(_e1450) {
    }
    let _e1452 = c_9;
    param_62 = _e1452;
    let _e1453 = uv_4;
    param_63 = _e1453;
    let _e1456 = unnamed_4.B_X.skinGain;
    param_64 = _e1456;
    let _e1457 = size_2;
    param_65 = _e1457;
    let _e1460 = unnamed_4.B_X.blurScale;
    param_66 = _e1460;
    let _e1463 = unnamed_4.B_X.r2_;
    param_67 = _e1463;
    param_68 = 0f;
    let _e1464 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68));
    c_9 = _e1464;
    let _e1467 = unnamed_4.B_X.hslAny;
    if (_e1467 > 0.5f) {
        let _e1469 = c_9;
        param_69 = clamp(_e1469, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1471 = rgb2hsv_u0028_vf3_u003b((&param_69));
        hsv = _e1471;
        let _e1473 = hsv[1u];
        sw_1 = smoothstep(0.02f, 0.2f, _e1473);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e1476 = hsv[0u];
        param_70 = _e1476;
        param_71 = 0f;
        let _e1479 = unnamed_1.B_P[90i];
        param_72 = _e1479;
        let _e1482 = unnamed_1.B_P[98i];
        param_73 = _e1482;
        let _e1485 = unnamed_1.B_P[106i];
        param_74 = _e1485;
        let _e1486 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_70), (&param_71), (&param_72), (&param_73), (&param_74));
        let _e1487 = d_2;
        d_2 = (_e1487 + _e1486);
        let _e1490 = hsv[0u];
        param_75 = _e1490;
        param_76 = 30f;
        let _e1493 = unnamed_1.B_P[91i];
        param_77 = _e1493;
        let _e1496 = unnamed_1.B_P[99i];
        param_78 = _e1496;
        let _e1499 = unnamed_1.B_P[107i];
        param_79 = _e1499;
        let _e1500 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
        let _e1501 = d_2;
        d_2 = (_e1501 + _e1500);
        let _e1504 = hsv[0u];
        param_80 = _e1504;
        param_81 = 60f;
        let _e1507 = unnamed_1.B_P[92i];
        param_82 = _e1507;
        let _e1510 = unnamed_1.B_P[100i];
        param_83 = _e1510;
        let _e1513 = unnamed_1.B_P[108i];
        param_84 = _e1513;
        let _e1514 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
        let _e1515 = d_2;
        d_2 = (_e1515 + _e1514);
        let _e1518 = hsv[0u];
        param_85 = _e1518;
        param_86 = 120f;
        let _e1521 = unnamed_1.B_P[93i];
        param_87 = _e1521;
        let _e1524 = unnamed_1.B_P[101i];
        param_88 = _e1524;
        let _e1527 = unnamed_1.B_P[109i];
        param_89 = _e1527;
        let _e1528 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
        let _e1529 = d_2;
        d_2 = (_e1529 + _e1528);
        let _e1532 = hsv[0u];
        param_90 = _e1532;
        param_91 = 180f;
        let _e1535 = unnamed_1.B_P[94i];
        param_92 = _e1535;
        let _e1538 = unnamed_1.B_P[102i];
        param_93 = _e1538;
        let _e1541 = unnamed_1.B_P[110i];
        param_94 = _e1541;
        let _e1542 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92), (&param_93), (&param_94));
        let _e1543 = d_2;
        d_2 = (_e1543 + _e1542);
        let _e1546 = hsv[0u];
        param_95 = _e1546;
        param_96 = 240f;
        let _e1549 = unnamed_1.B_P[95i];
        param_97 = _e1549;
        let _e1552 = unnamed_1.B_P[103i];
        param_98 = _e1552;
        let _e1555 = unnamed_1.B_P[111i];
        param_99 = _e1555;
        let _e1556 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
        let _e1557 = d_2;
        d_2 = (_e1557 + _e1556);
        let _e1560 = hsv[0u];
        param_100 = _e1560;
        param_101 = 280f;
        let _e1563 = unnamed_1.B_P[96i];
        param_102 = _e1563;
        let _e1566 = unnamed_1.B_P[104i];
        param_103 = _e1566;
        let _e1569 = unnamed_1.B_P[112i];
        param_104 = _e1569;
        let _e1570 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
        let _e1571 = d_2;
        d_2 = (_e1571 + _e1570);
        let _e1574 = hsv[0u];
        param_105 = _e1574;
        param_106 = 320f;
        let _e1577 = unnamed_1.B_P[97i];
        param_107 = _e1577;
        let _e1580 = unnamed_1.B_P[105i];
        param_108 = _e1580;
        let _e1583 = unnamed_1.B_P[113i];
        param_109 = _e1583;
        let _e1584 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
        let _e1585 = d_2;
        d_2 = (_e1585 + _e1584);
        let _e1588 = hsv[0u];
        let _e1590 = d_2[0u];
        let _e1591 = sw_1;
        hsv[0u] = fract((_e1588 + (((_e1590 * _e1591) * 30f) / 360f)));
        let _e1599 = hsv[1u];
        let _e1601 = d_2[1u];
        let _e1602 = sw_1;
        hsv[1u] = clamp((_e1599 * (1f + (_e1601 * _e1602))), 0f, 1f);
        let _e1609 = hsv[2u];
        let _e1611 = d_2[2u];
        let _e1612 = sw_1;
        hsv[2u] = clamp((_e1609 * (1f + ((_e1611 * _e1612) * 0.5f))), 0f, 1f);
        let _e1619 = hsv;
        param_110 = _e1619;
        let _e1620 = hsv2rgb_u0028_vf3_u003b((&param_110));
        c_9 = _e1620;
    }
    let _e1621 = withLut;
    if _e1621 {
        let _e1622 = c_9;
        q_2 = ((clamp(_e1622, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1627 = q_2;
        let _e1628 = textureSampleLevel(T_lut, sLin, _e1627, 0f);
        lc = _e1628.xyz;
        let _e1630 = c_9;
        let _e1631 = lc;
        let _e1632 = c_9;
        let _e1636 = unnamed_4.B_X.lutAmt;
        o_1 = (_e1630 + ((_e1631 - _e1632) * _e1636));
        let _e1641 = unnamed_4.B_X.lutAmt;
        if (_e1641 > 1f) {
            let _e1643 = o_1;
            yo = dot(_e1643, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1645 = c_9;
            let _e1646 = c_9;
            cc_2 = (_e1645 - vec3(dot(_e1646, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1650 = o_1;
            let _e1651 = yo;
            co = (_e1650 - vec3(_e1651));
            let _e1654 = cc_2;
            n = length(_e1654);
            let _e1656 = n;
            if (_e1656 > 0.00001f) {
                let _e1658 = cc_2;
                let _e1659 = n;
                u_1 = (_e1658 / vec3(_e1659));
                let _e1662 = lc;
                let _e1663 = lc;
                let _e1667 = u_1;
                pf = min(dot((_e1662 - vec3(dot(_e1663, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1667), 0f);
                let _e1670 = co;
                let _e1671 = u_1;
                po = dot(_e1670, _e1671);
                let _e1673 = po;
                let _e1674 = pf;
                if (_e1673 < _e1674) {
                    let _e1676 = pf;
                    let _e1677 = po;
                    let _e1679 = u_1;
                    let _e1681 = co;
                    co = (_e1681 + (_e1679 * (_e1676 - _e1677)));
                }
            }
            let _e1683 = yo;
            let _e1684 = co;
            o_1 = (vec3(_e1683) + _e1684);
        }
        let _e1687 = o_1;
        c_9 = clamp(_e1687, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1691 = unnamed_1.B_P[14i];
        if (_e1691 > 0f) {
            let _e1693 = c_9;
            param_111 = _e1693;
            let _e1696 = unnamed_4.B_X.imgBlack;
            param_112 = _e1696;
            let _e1697 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_111), (&param_112));
            c_9 = _e1697;
        }
    }
    let _e1700 = unnamed_1.B_P[75i];
    let _e1701 = (_e1700 > 0f);
    phi_3171_ = _e1701;
    if !(_e1701) {
        let _e1705 = unnamed_1.B_P[77i];
        phi_3171_ = (_e1705 > 0f);
    }
    let _e1708 = phi_3171_;
    phi_3179_ = _e1708;
    if !(_e1708) {
        let _e1712 = unnamed_1.B_P[79i];
        phi_3179_ = (_e1712 > 0f);
    }
    let _e1715 = phi_3179_;
    if _e1715 {
        let _e1716 = c_9;
        c_9 = max(_e1716, vec3<f32>(0f, 0f, 0f));
        let _e1718 = c_9;
        lq = dot(clamp(_e1718, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1721 = lq;
        shM = pow(clamp((1f - _e1721), 0f, 1f), 1.4f);
        let _e1725 = lq;
        hiM = pow(clamp(_e1725, 0f, 1f), 1.4f);
        let _e1728 = lq;
        mdM = (1f - abs(((2f * _e1728) - 1f)));
        let _e1733 = mdM;
        let _e1734 = mdM;
        let _e1736 = mdM;
        mdM = ((_e1733 * _e1734) * (3f - (2f * _e1736)));
        let _e1742 = unnamed_1.B_P[74i];
        param_113 = (_e1742 / 360f);
        let _e1744 = hue2rgb_u0028_f1_u003b((&param_113));
        sc3_ = _e1744;
        let _e1747 = unnamed_1.B_P[76i];
        param_114 = (_e1747 / 360f);
        let _e1749 = hue2rgb_u0028_f1_u003b((&param_114));
        hc3_ = _e1749;
        let _e1752 = unnamed_1.B_P[78i];
        param_115 = (_e1752 / 360f);
        let _e1754 = hue2rgb_u0028_f1_u003b((&param_115));
        mc3_ = _e1754;
        let _e1755 = c_9;
        let _e1756 = sc3_;
        let _e1761 = unnamed_1.B_P[75i];
        let _e1763 = shM;
        let _e1770 = hc3_;
        let _e1775 = unnamed_1.B_P[77i];
        let _e1777 = hiM;
        let _e1784 = mc3_;
        let _e1789 = unnamed_1.B_P[79i];
        let _e1791 = mdM;
        ct = (((_e1755 * (vec3(1f) + ((_e1756 - vec3(1f)) * min(((_e1761 * 0.9f) * _e1763), 1f)))) * (vec3(1f) + ((_e1770 - vec3(1f)) * min(((_e1775 * 0.4f) * _e1777), 1f)))) * (vec3(1f) + ((_e1784 - vec3(1f)) * min(((_e1789 * 0.7f) * _e1791), 1f))));
        let _e1798 = ct;
        let _e1799 = c_9;
        let _e1801 = ct;
        c_9 = (_e1798 * min((dot(_e1799, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e1801, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e1809 = unnamed_4.B_X.capOn;
    if (_e1809 > 0.5f) {
        let _e1811 = org;
        lo = dot(_e1811, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1813 = c_9;
        lc_1 = dot(_e1813, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1815 = c_9;
        let _e1816 = lc_1;
        cn3_ = (_e1815 - vec3(_e1816));
        let _e1819 = org;
        let _e1820 = lo;
        co_1 = length((_e1819 - vec3(_e1820)));
        let _e1824 = cn3_;
        cn = length(_e1824);
        let _e1826 = cn;
        if (_e1826 > 0.0001f) {
            let _e1828 = lc_1;
            lq_1 = clamp(_e1828, 0f, 1f);
            let _e1830 = lq_1;
            let _e1833 = lq_1;
            let _e1839 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e1830)) * clamp((_e1833 / 0.4f), 0.2f, 1f)) * _e1839);
            let _e1841 = co_1;
            let _e1844 = unnamed_4.B_X.capY;
            let _e1846 = budget;
            allow = ((_e1841 * _e1844) + _e1846);
            let _e1848 = cn;
            let _e1849 = allow;
            xq = (_e1848 / _e1849);
            let _e1851 = xq;
            if (_e1851 < 0.7f) {
                let _e1853 = xq;
                local_5 = _e1853;
            } else {
                let _e1854 = xq;
                local_5 = (0.7f + (0.3f * tanh(((_e1854 - 0.7f) / 0.3f))));
            }
            let _e1860 = local_5;
            yq = _e1860;
            let _e1861 = lc_1;
            let _e1862 = cn3_;
            let _e1863 = yq;
            let _e1864 = allow;
            let _e1866 = cn;
            c_9 = (vec3(_e1861) + (_e1862 * ((_e1863 * _e1864) / _e1866)));
        }
    }
    let _e1873 = unnamed_4.B_X.curveOn;
    if (_e1873 > 0.5f) {
        let _e1875 = c_9;
        q_3 = clamp(_e1875, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1878 = q_3[0u];
        param_116 = _e1878;
        let _e1879 = tbl_u0028_f1_u003b((&param_116));
        param_117 = 256i;
        let _e1881 = q_3[1u];
        param_118 = _e1881;
        let _e1882 = tbl_1_u0028_i1_u003b_f1_u003b((&param_117), (&param_118));
        param_119 = 512i;
        let _e1884 = q_3[2u];
        param_120 = _e1884;
        let _e1885 = tbl_1_u0028_i1_u003b_f1_u003b((&param_119), (&param_120));
        c_9 = vec3<f32>(_e1879, _e1882, _e1885);
    }
    let _e1887 = fuv;
    r_1 = (length((_e1887 - vec2(0.5f))) * 1.4142f);
    let _e1894 = unnamed_1.B_P[16i];
    let _e1896 = r_1;
    let _e1900 = c_9;
    c_9 = (_e1900 * (1f + ((_e1894 * 0.8f) * smoothstep(0.25f, 1f, _e1896))));
    let _e1904 = unnamed_4.B_X.r4_;
    if (_e1904 > 0.5f) {
        let _e1906 = org;
        let _e1907 = org;
        co_2 = (_e1906 - vec3(dot(_e1907, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1911 = c_9;
        cf = clamp(_e1911, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1913 = cf;
        let _e1915 = cf;
        cf = (_e1915 - vec3(dot(_e1913, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1918 = cf;
        let _e1919 = co_2;
        let _e1921 = co_2;
        let _e1922 = co_2;
        keep = clamp((dot(_e1918, _e1919) / max(dot(_e1921, _e1922), 0.0001f)), 0f, 1f);
        let _e1927 = keep;
        let _e1931 = unnamed_1.B_P[23i];
        let _e1934 = unnamed_1.B_P[25i];
        let _e1939 = wide;
        wide = (_e1939 * ((_e1927 * 1f) * (1f - clamp((_e1931 * _e1934), 0f, 1f))));
    }
    let _e1943 = unnamed_1.B_P[40i];
    if (_e1943 > 0f) {
        let _e1945 = c_9;
        cg = clamp(_e1945, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1947 = cg;
        lum = dot(_e1947, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1949 = dU;
        let _e1950 = outSize_1;
        let _e1955 = unnamed_4.B_X.grainScale;
        posFull = ((_e1949 + (_e1950 * 0.5f)) * _e1955);
        let _e1957 = posFull;
        param_121 = (_e1957 / vec2(1024f));
        let _e1962 = unnamed_4.B_X.grainLod;
        param_122 = _e1962;
        let _e1963 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_121), (&param_122));
        gt = _e1963;
        let _e1965 = gt[0u];
        g3_ = vec3(_e1965);
        let _e1969 = unnamed_1.B_P[43i];
        if (_e1969 > 0f) {
            let _e1973 = unnamed_1.B_P[43i];
            let _e1977 = gt[0u];
            let _e1982 = unnamed_1.B_P[43i];
            let _e1984 = gt;
            g3_ = ((vec3(_e1977) * sqrt((1f - _e1973))) + (_e1984.yzw * sqrt(_e1982)));
        }
        let _e1988 = lum;
        param_123 = _e1988;
        let _e1989 = grainCurve_u0028_f1_u003b((&param_123));
        let _e1992 = cg[0u];
        param_124 = _e1992;
        let _e1993 = grainCurve_u0028_f1_u003b((&param_124));
        let _e1995 = cg[1u];
        param_125 = _e1995;
        let _e1996 = grainCurve_u0028_f1_u003b((&param_125));
        let _e1998 = cg[2u];
        param_126 = _e1998;
        let _e1999 = grainCurve_u0028_f1_u003b((&param_126));
        curve = mix(vec3(_e1989), vec3<f32>(_e1993, _e1996, _e1999), vec3(0.85f));
        let _e2005 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e2005 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2009 = g3_;
        let _e2010 = curve;
        let _e2014 = unnamed_1.B_P[40i];
        let _e2016 = ampL;
        let _e2020 = unnamed_4.B_X.grainGain;
        let _e2022 = lum;
        param_127 = _e2022;
        let _e2025 = unnamed_1.B_P[47i];
        param_128 = _e2025;
        let _e2028 = unnamed_1.B_P[48i];
        param_129 = _e2028;
        let _e2031 = unnamed_1.B_P[49i];
        param_130 = _e2031;
        let _e2032 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_127), (&param_128), (&param_129), (&param_130));
        let _e2035 = c_9;
        c_9 = (_e2035 + ((_e2009 * _e2010) * ((((_e2014 * 0.117f) * _e2016) * _e2020) * _e2032)));
    }
    let _e2037 = c_9;
    res = clamp(_e2037, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2039 = frL;
    frC = clamp(_e2039.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2042 = wide;
    let _e2043 = res;
    res = (_e2043 + _e2042);
    let _e2045 = gid;
    let _e2048 = unnamed.TILE;
    let _e2052 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2045) - bitcast<vec2<i32>>(_e2048.xy)), vec4<f32>(_e2052.x, _e2052.y, _e2052.z, 1f));
    return;
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_7: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e313 = (*a_7);
    let _e314 = (*b_4);
    return (_e313 <= _e314);
}

fn s2l_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo_1: vec3<f32>;
    var hi: vec3<f32>;
    var param_131: vec3<f32>;
    var param_132: vec3<f32>;
    var param_133: vec3<f32>;
    var param_134: vec3<f32>;
    var param_135: vec3<bool>;

    let _e319 = (*c_10);
    lo_1 = (_e319 / vec3(12.92f));
    let _e322 = (*c_10);
    hi = pow(((max(_e322, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e329 = (*c_10);
    param_131 = _e329;
    param_132 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e330 = c_le_u0028_vf3_u003b_vf3_u003b((&param_131), (&param_132));
    let _e331 = hi;
    param_133 = _e331;
    let _e332 = lo_1;
    param_134 = _e332;
    param_135 = _e330;
    let _e333 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_133), (&param_134), (&param_135));
    return _e333;
}

fn s2lx_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_136: vec3<f32>;

    let _e313 = (*c_11);
    let _e315 = (*c_11);
    param_136 = abs(_e315);
    let _e317 = s2l_u0028_vf3_u003b((&param_136));
    return (sign(_e313) * _e317);
}

fn l2s1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var local_6: f32;

    let _e313 = (*v_2);
    if (_e313 <= 0.0031308f) {
        let _e315 = (*v_2);
        local_6 = (_e315 * 12.92f);
    } else {
        let _e317 = (*v_2);
        local_6 = ((1.055f * pow(_e317, 0.41666666f)) - 0.055f);
    }
    let _e321 = local_6;
    return _e321;
}

fn srgb2p3_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_137: vec3<f32>;
    var p_3: vec3<f32>;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e318 = (*c_12);
    param_137 = _e318;
    let _e319 = s2lx_u0028_vf3_u003b((&param_137));
    l_5 = _e319;
    let _e320 = l_5;
    let _e322 = l_5;
    let _e324 = l_5;
    p_3 = vec3<f32>(dot(_e320, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e322, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e324, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e328 = p_3[0u];
    param_138 = clamp(_e328, 0f, 1f);
    let _e330 = l2s1_u0028_f1_u003b((&param_138));
    let _e332 = p_3[1u];
    param_139 = clamp(_e332, 0f, 1f);
    let _e334 = l2s1_u0028_f1_u003b((&param_139));
    let _e336 = p_3[2u];
    param_140 = clamp(_e336, 0f, 1f);
    let _e338 = l2s1_u0028_f1_u003b((&param_140));
    return vec3<f32>(_e330, _e334, _e338);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
