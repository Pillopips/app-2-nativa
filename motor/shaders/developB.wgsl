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

    let _e312 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e312));
    let _e315 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e315);
    let _e317 = ws;
    let _e319 = wh;
    wm = max(((1f - _e317) - _e319), 0f);
    let _e322 = (*gs);
    let _e323 = ws;
    let _e325 = (*gm);
    let _e326 = wm;
    let _e329 = (*gh);
    let _e330 = wh;
    return (((_e322 * _e323) + (_e325 * _e326)) + (_e329 * _e330));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e308 = (*l_1);
    x = (clamp(_e308, 0f, 1f) * 32f);
    let _e311 = x;
    i = i32(min(floor(_e311), 31f));
    let _e315 = i;
    let _e318 = unnamed_3.GN[_e315];
    let _e319 = i;
    let _e323 = unnamed_3.GN[(_e319 + 1i)];
    let _e324 = x;
    let _e325 = i;
    return mix(_e318, _e323, (_e324 - f32(_e325)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e308 = (*a);
    let _e309 = (*b);
    let _e310 = (*c);
    return select(_e308, _e309, _e310);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e307 = (*a_1);
    let _e308 = (*b_1);
    return (_e307 >= _e308);
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e315 = (*uv);
    let _e316 = (*cell);
    f = (_e315 - _e316);
    let _e318 = (*cell);
    let _e320 = (*cell);
    let _e322 = (*cell);
    let _e324 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e318, vec2<f32>(127.1f, 311.7f)), dot(_e320, vec2<f32>(269.5f, 183.3f)), dot(_e322, vec2<f32>(419.2f, 371.9f)), dot(_e324, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e330 = f;
    let _e331 = f;
    let _e334 = h;
    param = _e334.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e336 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e336;
    let _e337 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e339 = h;
    f = (mix(_e330, (vec2(1f) - _e331), _e337) + _e339.zw);
    let _e342 = f;
    let _e343 = (*lod);
    let _e344 = textureSampleLevel(T_grainT, sGrain, _e342, _e343);
    return _e344;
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

    let _e332 = (*uv_1);
    cell_1 = floor(_e332);
    let _e334 = (*uv_1);
    let _e335 = cell_1;
    f_1 = (_e334 - _e335);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e338 = f_1[0u];
    if (_e338 < 0.07f) {
        nb[0u] = -1f;
        let _e342 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e342 / 0.07f)));
    } else {
        let _e348 = f_1[0u];
        if (_e348 > 0.93f) {
            nb[0u] = 1f;
            let _e352 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e352) / 0.07f)));
        }
    }
    let _e359 = f_1[1u];
    if (_e359 < 0.07f) {
        nb[1u] = -1f;
        let _e363 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e363 / 0.07f)));
    } else {
        let _e369 = f_1[1u];
        if (_e369 > 0.93f) {
            nb[1u] = 1f;
            let _e373 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e373) / 0.07f)));
        }
    }
    let _e379 = w1_;
    let _e380 = w1_;
    let _e382 = w1_;
    w1_ = ((_e379 * _e380) * (vec2(3f) - (_e382 * 2f)));
    let _e388 = w1_[0u];
    let _e390 = w1_[1u];
    if ((_e388 + _e390) == 0f) {
        let _e393 = (*uv_1);
        param_5 = _e393;
        let _e394 = cell_1;
        param_6 = _e394;
        let _e395 = (*lod_1);
        param_7 = _e395;
        let _e396 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e396;
    }
    let _e397 = w1_;
    w0_ = (vec2(1f) - _e397);
    let _e401 = w0_[0u];
    let _e403 = w0_[1u];
    wa = (_e401 * _e403);
    let _e406 = w1_[0u];
    let _e408 = w0_[1u];
    wb = (_e406 * _e408);
    let _e411 = w0_[0u];
    let _e413 = w1_[1u];
    wc = (_e411 * _e413);
    let _e416 = w1_[0u];
    let _e418 = w1_[1u];
    wd = (_e416 * _e418);
    let _e420 = wa;
    let _e421 = (*uv_1);
    param_8 = _e421;
    let _e422 = cell_1;
    param_9 = _e422;
    let _e423 = (*lod_1);
    param_10 = _e423;
    let _e424 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e424 * _e420);
    let _e426 = wb;
    if (_e426 > 0f) {
        let _e428 = wb;
        let _e429 = cell_1;
        let _e431 = nb[0u];
        let _e434 = (*uv_1);
        param_11 = _e434;
        param_12 = (_e429 + vec2<f32>(_e431, 0f));
        let _e435 = (*lod_1);
        param_13 = _e435;
        let _e436 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e438 = r;
        r = (_e438 + (_e436 * _e428));
    }
    let _e440 = wc;
    if (_e440 > 0f) {
        let _e442 = wc;
        let _e443 = cell_1;
        let _e445 = nb[1u];
        let _e448 = (*uv_1);
        param_14 = _e448;
        param_15 = (_e443 + vec2<f32>(0f, _e445));
        let _e449 = (*lod_1);
        param_16 = _e449;
        let _e450 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e452 = r;
        r = (_e452 + (_e450 * _e442));
    }
    let _e454 = wd;
    if (_e454 > 0f) {
        let _e456 = wd;
        let _e457 = cell_1;
        let _e458 = nb;
        let _e460 = (*uv_1);
        param_17 = _e460;
        param_18 = (_e457 + _e458);
        let _e461 = (*lod_1);
        param_19 = _e461;
        let _e462 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e464 = r;
        r = (_e464 + (_e462 * _e456));
    }
    let _e466 = r;
    let _e467 = wa;
    let _e468 = wa;
    let _e470 = wb;
    let _e471 = wb;
    let _e474 = wc;
    let _e475 = wc;
    let _e478 = wd;
    let _e479 = wd;
    return (_e466 * inverseSqrt(((((_e467 * _e468) + (_e470 * _e471)) + (_e474 * _e475)) + (_e478 * _e479))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e309 = (*v);
    x_1 = (clamp(_e309, 0f, 1f) * 255f);
    let _e312 = x_1;
    i_1 = i32(min(floor(_e312), 254f));
    let _e316 = (*_ix_T);
    let _e317 = i_1;
    let _e321 = unnamed_2.B_CRV[(_e316 + _e317)];
    let _e322 = (*_ix_T);
    let _e323 = i_1;
    let _e328 = unnamed_2.B_CRV[(_e322 + (_e323 + 1i))];
    let _e329 = x_1;
    let _e330 = i_1;
    return mix(_e321, _e328, (_e329 - f32(_e330)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e308 = (*v_1);
    x_2 = (clamp(_e308, 0f, 1f) * 255f);
    let _e311 = x_2;
    i_2 = i32(min(floor(_e311), 254f));
    let _e315 = i_2;
    let _e318 = unnamed_2.B_CRV[_e315];
    let _e319 = i_2;
    let _e323 = unnamed_2.B_CRV[(_e319 + 1i)];
    let _e324 = x_2;
    let _e325 = i_2;
    return mix(_e318, _e323, (_e324 - f32(_e325)));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e309 = (*c_1)[0u];
    let _e311 = K;
    let _e317 = K[3u];
    p = abs(((fract((vec3(_e309) + _e311.xyz)) * 6f) - vec3(_e317)));
    let _e322 = (*c_1)[2u];
    let _e324 = K[0u];
    let _e326 = p;
    let _e328 = K[0u];
    let _e333 = (*c_1)[1u];
    return (mix(vec3(_e324), clamp((_e326 - vec3(_e328)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e333)) * _e322);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_1: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e309 = (*h_1);
    let _e311 = (*center);
    a_2 = (((_e309 * 360f) - _e311) + 180f);
    let _e314 = a_2;
    let _e315 = a_2;
    m = (_e314 - (360f * floor((_e315 / 360f))));
    let _e320 = m;
    return abs((_e320 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_20: f32;
    var param_21: f32;

    let _e313 = (*hue);
    param_20 = _e313;
    let _e314 = (*cen);
    param_21 = _e314;
    let _e315 = hueDist_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    w = max((1f - (_e315 / 40f)), 0f);
    let _e319 = w;
    let _e320 = w;
    let _e322 = w;
    w = ((_e319 * _e320) * (3f - (2f * _e322)));
    let _e326 = w;
    let _e327 = (*dh);
    let _e328 = (*ds);
    let _e329 = (*dl);
    return (vec3<f32>(_e327, _e328, _e329) * _e326);
}

fn rgb2hsv_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K_1: vec4<f32>;
    var p_1: vec4<f32>;
    var local: vec4<f32>;
    var q: vec4<f32>;
    var local_1: vec4<f32>;
    var d: f32;
    var e: f32;

    K_1 = vec4<f32>(0f, -0.33333334f, 0.6666667f, -1f);
    let _e314 = (*c_2)[1u];
    let _e316 = (*c_2)[2u];
    if (_e314 >= _e316) {
        let _e319 = (*c_2)[1u];
        let _e321 = (*c_2)[2u];
        let _e323 = K_1[0u];
        let _e325 = K_1[1u];
        local = vec4<f32>(_e319, _e321, _e323, _e325);
    } else {
        let _e328 = (*c_2)[2u];
        let _e330 = (*c_2)[1u];
        let _e332 = K_1[3u];
        let _e334 = K_1[2u];
        local = vec4<f32>(_e328, _e330, _e332, _e334);
    }
    let _e336 = local;
    p_1 = _e336;
    let _e338 = (*c_2)[0u];
    let _e340 = p_1[0u];
    if (_e338 >= _e340) {
        let _e343 = (*c_2)[0u];
        let _e345 = p_1[1u];
        let _e347 = p_1[2u];
        let _e349 = p_1[0u];
        local_1 = vec4<f32>(_e343, _e345, _e347, _e349);
    } else {
        let _e352 = p_1[0u];
        let _e354 = p_1[1u];
        let _e356 = p_1[3u];
        let _e358 = (*c_2)[0u];
        local_1 = vec4<f32>(_e352, _e354, _e356, _e358);
    }
    let _e360 = local_1;
    q = _e360;
    let _e362 = q[0u];
    let _e364 = q[3u];
    let _e366 = q[1u];
    d = (_e362 - min(_e364, _e366));
    e = 0.0000000001f;
    let _e370 = q[2u];
    let _e372 = q[3u];
    let _e374 = q[1u];
    let _e376 = d;
    let _e378 = e;
    let _e383 = d;
    let _e385 = q[0u];
    let _e386 = e;
    let _e390 = q[0u];
    return vec3<f32>(abs((_e370 + ((_e372 - _e374) / ((6f * _e376) + _e378)))), (_e383 / (_e385 + _e386)), _e390);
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

    let _e319 = (*rgbIn);
    rgb = clamp(_e319, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e321 = rgb;
    y = dot(_e321, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e324 = rgb[2u];
    let _e325 = y;
    let _e329 = rgb[0u];
    let _e330 = y;
    cc = vec2<f32>(((_e324 - _e325) * 0.564f), ((_e329 - _e330) * 0.713f));
    let _e334 = cc;
    let _e336 = (*skinRange);
    q_1 = ((_e334 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e336)));
    let _e340 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e340)));
    let _e345 = rgb[0u];
    let _e347 = rgb[1u];
    let _e349 = rgb[2u];
    mx = max(_e345, max(_e347, _e349));
    let _e353 = rgb[0u];
    let _e355 = rgb[1u];
    let _e357 = rgb[2u];
    mn = min(_e353, min(_e355, _e357));
    let _e360 = mx;
    let _e361 = mn;
    let _e363 = mx;
    sat = ((_e360 - _e361) / max(_e363, 0.001f));
    let _e366 = sat;
    let _e368 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e366) * (1f - smoothstep(0.52f, 0.7f, _e368)));
    let _e373 = rgb[1u];
    let _e375 = rgb[2u];
    let _e378 = rgb[0u];
    let _e380 = rgb[2u];
    hr = ((_e373 - _e375) / max((_e378 - _e380), 0.001f));
    let _e384 = hr;
    let _e386 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e384) * (1f - smoothstep(0.52f, 0.66f, _e386)));
    let _e391 = rgb[0u];
    let _e393 = rgb[1u];
    let _e397 = rgb[1u];
    let _e399 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e391 - _e393)) * smoothstep(-0.01f, 0.04f, (_e397 - _e399)));
    let _e403 = e_1;
    let _e404 = sw;
    let _e406 = hw;
    let _e408 = ord;
    return (((_e403 * _e404) * _e406) * _e408);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e314 = (*lod_2);
    let _e317 = (*size);
    o = (vec2((exp2(_e314) * 0.6f)) / _e317);
    let _e320 = (*lod_2);
    let _e321 = (*blurScale);
    l_2 = max((_e320 - _e321), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e324 = (*uv_2);
    let _e325 = l_2;
    let _e326 = textureSampleLevel(T_blurT, sLin, _e324, _e325);
    let _e328 = z;
    let _e329 = u;
    s = (clamp(_e326.xyz, _e328, _e329) * 0.4f);
    let _e332 = (*uv_2);
    let _e334 = o[0u];
    let _e337 = l_2;
    let _e338 = textureSampleLevel(T_blurT, sLin, (_e332 + vec2<f32>(_e334, 0f)), _e337);
    let _e340 = z;
    let _e341 = u;
    let _e344 = s;
    s = (_e344 + (clamp(_e338.xyz, _e340, _e341) * 0.15f));
    let _e346 = (*uv_2);
    let _e348 = o[0u];
    let _e351 = l_2;
    let _e352 = textureSampleLevel(T_blurT, sLin, (_e346 - vec2<f32>(_e348, 0f)), _e351);
    let _e354 = z;
    let _e355 = u;
    let _e358 = s;
    s = (_e358 + (clamp(_e352.xyz, _e354, _e355) * 0.15f));
    let _e360 = (*uv_2);
    let _e362 = o[1u];
    let _e365 = l_2;
    let _e366 = textureSampleLevel(T_blurT, sLin, (_e360 + vec2<f32>(0f, _e362)), _e365);
    let _e368 = z;
    let _e369 = u;
    let _e372 = s;
    s = (_e372 + (clamp(_e366.xyz, _e368, _e369) * 0.15f));
    let _e374 = (*uv_2);
    let _e376 = o[1u];
    let _e379 = l_2;
    let _e380 = textureSampleLevel(T_blurT, sLin, (_e374 - vec2<f32>(0f, _e376)), _e379);
    let _e382 = z;
    let _e383 = u;
    let _e386 = s;
    s = (_e386 + (clamp(_e380.xyz, _e382, _e383) * 0.15f));
    let _e388 = s;
    return _e388;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_22: vec3<f32>;
    var param_23: f32;

    let _e310 = (*rgb_1);
    y_1 = dot(clamp(_e310, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e313 = (*rgb_1);
    param_22 = _e313;
    let _e314 = (*skinRange_1);
    param_23 = _e314;
    let _e315 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_22), (&param_23));
    let _e316 = y_1;
    let _e319 = y_1;
    return ((_e315 * smoothstep(0.07f, 0.2f, _e316)) * (1f - smoothstep(0.93f, 1f, _e319)));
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
    var phi_951_: bool;

    let _e333 = unnamed_1.B_P[12i];
    let _e335 = (abs(_e333) > 0.001f);
    phi_951_ = _e335;
    if _e335 {
        let _e336 = (*skinGain);
        let _e338 = (*skinReg);
        phi_951_ = ((_e336 > 0f) || (_e338 > 0.5f));
    }
    let _e342 = phi_951_;
    if !(_e342) {
        let _e344 = (*c_3);
        return _e344;
    }
    let _e347 = unnamed_1.B_P[13i];
    rng = _e347;
    let _e348 = (*c_3);
    param_24 = _e348;
    let _e349 = rng;
    param_25 = _e349;
    let _e350 = skinMask_u0028_vf3_u003b_f1_u003b((&param_24), (&param_25));
    sk = _e350;
    let _e351 = (*skinReg);
    if (_e351 > 0.5f) {
        let _e353 = (*regMask);
        let _e355 = sk;
        sk = (_e355 * smoothstep(0.08f, 0.55f, _e353));
    } else {
        let _e357 = (*skinGain);
        let _e358 = sk;
        sk = (_e358 * _e357);
    }
    let _e360 = sk;
    let _e362 = (*skinReg);
    if ((_e360 > 0f) && (_e362 < 0.5f)) {
        let _e366 = (*size_1)[0u];
        let _e368 = (*size_1)[1u];
        lod_3 = clamp(log2((max(_e366, _e368) * 0.008f)), 2f, 8f);
        let _e373 = (*uv_3);
        param_26 = _e373;
        let _e374 = lod_3;
        param_27 = _e374;
        let _e375 = (*size_1);
        param_28 = _e375;
        let _e376 = (*blurScale_1);
        param_29 = _e376;
        let _e377 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_26), (&param_27), (&param_28), (&param_29));
        param_30 = _e377;
        let _e378 = rng;
        param_31 = _e378;
        let _e379 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_30), (&param_31));
        let _e381 = sk;
        sk = (_e381 * smoothstep(0.03f, 0.4f, _e379));
    }
    let _e383 = sk;
    if (_e383 > 0f) {
        let _e385 = (*c_3);
        yy = dot(_e385, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e387 = (*c_3);
        I = dot(_e387, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e389 = (*c_3);
        Q = dot(_e389, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e393 = unnamed_1.B_P[12i];
        let _e396 = sk;
        ang = ((-(_e393) * 0.32f) * _e396);
        let _e398 = ang;
        ca = cos(_e398);
        let _e400 = ang;
        sa = sin(_e400);
        let _e402 = I;
        let _e403 = ca;
        let _e405 = Q;
        let _e406 = sa;
        I2_ = ((_e402 * _e403) - (_e405 * _e406));
        let _e409 = I;
        let _e410 = sa;
        let _e412 = Q;
        let _e413 = ca;
        Q2_ = ((_e409 * _e410) + (_e412 * _e413));
        let _e416 = yy;
        let _e417 = I2_;
        let _e420 = Q2_;
        let _e423 = yy;
        let _e424 = I2_;
        let _e427 = Q2_;
        let _e430 = yy;
        let _e431 = I2_;
        let _e434 = Q2_;
        (*c_3) = max(vec3<f32>(((_e416 + (0.956f * _e417)) + (0.621f * _e420)), ((_e423 - (0.272f * _e424)) - (0.647f * _e427)), ((_e430 - (1.106f * _e431)) + (1.703f * _e434))), vec3<f32>(0f, 0f, 0f));
    }
    let _e439 = (*c_3);
    return _e439;
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p_2: vec3<f32>;

    let _e307 = (*h_2);
    p_2 = (abs(((fract((vec3(_e307) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e317 = p_2;
    return clamp(_e317, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_4: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e308 = (*a_3);
    let _e309 = (*b_2);
    let _e310 = (*c_4);
    return select(_e308, _e309, _e310);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e307 = (*a_4);
    let _e308 = (*b_3);
    return (_e307 >= _e308);
}

fn toSrgb22_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e306 = (*c_5);
    return pow(max(_e306, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e312 = (*x_3)[0u];
    let _e314 = (*x_3)[1u];
    let _e316 = (*x_3)[2u];
    m_1 = max(_e312, max(_e314, _e316));
    let _e319 = m_1;
    let _e320 = (*knee);
    if (_e319 <= _e320) {
        let _e322 = (*x_3);
        return _e322;
    }
    let _e323 = (*knee);
    a_5 = max((1f - _e323), 0.001f);
    let _e326 = (*knee);
    let _e327 = a_5;
    let _e328 = m_1;
    let _e329 = (*knee);
    let _e331 = a_5;
    m2_ = (_e326 + (_e327 * tanh(((_e328 - _e329) / _e331))));
    let _e336 = (*x_3);
    let _e337 = m2_;
    let _e338 = m_1;
    y_2 = (_e336 * (_e337 / _e338));
    let _e341 = y_2;
    let _e342 = m2_;
    let _e344 = m_1;
    return mix(_e341, vec3(_e342), vec3(smoothstep(1f, 2.2f, _e344)));
}

fn toLin22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e306 = (*c_6);
    return pow(max(_e306, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn srcFix_u0028_vf4_u003b(c_7: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_6: vec3<f32>;
    var l_3: vec3<f32>;
    var s_1: vec3<f32>;

    let _e311 = unnamed.FULL[2u];
    if (_e311 == 0u) {
        let _e313 = (*c_7);
        return _e313;
    }
    let _e314 = (*c_7);
    a_6 = abs(_e314.xyz);
    let _e317 = (*c_7);
    let _e320 = a_6;
    let _e326 = a_6;
    let _e329 = a_6;
    l_3 = (sign(_e317.xyz) * select(pow(((_e320 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e326 / vec3(12.92f)), (_e329 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e333 = l_3;
    let _e335 = l_3;
    let _e337 = l_3;
    s_1 = vec3<f32>(dot(_e333, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e335, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e337, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e340 = s_1;
    a_6 = abs(_e340);
    let _e342 = s_1;
    let _e344 = a_6;
    let _e349 = a_6;
    let _e351 = a_6;
    let _e354 = (sign(_e342) * select(((pow(_e344, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e349 * 12.92f), (_e351 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e356 = (*c_7)[3u];
    return vec4<f32>(_e354.x, _e354.y, _e354.z, _e356);
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st: ptr<function, i32>, T: ptr<function, f32>, pt: ptr<function, bool>) -> vec3<f32> {
    var m_2: vec3<f32>;

    m_2 = vec3<f32>(1f, 1f, 1f);
    let _e309 = (*st);
    if (_e309 == 2i) {
        m_2 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e311 = (*st);
        if (_e311 == 3i) {
            m_2 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e313 = (*st);
            if (_e313 == 4i) {
                m_2 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e315 = (*st);
                if (_e315 == 5i) {
                    m_2 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e317 = (*st);
                    if (_e317 == 6i) {
                        m_2 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e319 = (*st);
                        if (_e319 == 7i) {
                            m_2 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e321 = (*st);
                            if (_e321 == 9i) {
                                let _e323 = (*pt);
                                m_2 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e323));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e326 = m_2;
    let _e327 = (*T);
    return (_e326 * _e327);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_32: i32;
    var param_33: f32;
    var param_34: bool;
    var scx: f32;
    var scy: f32;
    var local_2: f32;
    var phi_371_: bool;
    var phi_441_: bool;

    let _e317 = (*enabled);
    phi_371_ = _e317;
    if _e317 {
        let _e320 = unnamed_1.B_P[80i];
        phi_371_ = (_e320 > 0.5f);
    }
    let _e323 = phi_371_;
    g.on = _e323;
    g.st = 0i;
    g.T = 0f;
    g.cen = vec2<f32>(0f, 0f);
    g.hp = vec2<f32>(0f, 0f);
    g.sc = 1f;
    let _e330 = (*outSize);
    g.cv = _e330;
    let _e333 = g.on;
    if !(_e333) {
        let _e335 = g;
        return _e335;
    }
    let _e338 = unnamed_1.B_P[82i];
    eq = (_e338 > 0.5f);
    let _e342 = unnamed_1.B_P[80i];
    g.st = i32((_e342 + 0.5f));
    let _e347 = (*outSize)[0u];
    let _e349 = (*outSize)[1u];
    let _e353 = unnamed_1.B_P[81i];
    g.T = (min(_e347, _e349) * (0.012f + (0.2f * _e353)));
    let _e359 = (*outSize)[1u];
    let _e361 = (*outSize)[0u];
    let _e364 = g.st;
    param_32 = _e364;
    let _e366 = g.T;
    param_33 = _e366;
    param_34 = (_e359 > _e361);
    let _e367 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_32), (&param_33), (&param_34));
    mg = _e367;
    let _e368 = eq;
    if _e368 {
        let _e369 = (*canvasSize);
        g.cv = _e369;
        let _e372 = (*canvasSize)[0u];
        let _e373 = (_e372 < 0.5f);
        phi_441_ = _e373;
        if !(_e373) {
            let _e376 = (*canvasSize)[1u];
            phi_441_ = (_e376 < 0.5f);
        }
        let _e379 = phi_441_;
        if _e379 {
            let _e381 = (*outSize)[0u];
            let _e383 = mg[0u];
            let _e387 = (*outSize)[1u];
            let _e389 = mg[1u];
            let _e392 = mg[2u];
            g.cv = floor((vec2<f32>((_e381 + (2f * _e383)), ((_e387 + _e389) + _e392)) + vec2(0.5f)));
        }
    }
    let _e400 = (*outSize)[0u];
    let _e402 = mg[0u];
    let _e406 = (*outSize)[0u];
    scx = ((_e400 - (2f * _e402)) / _e406);
    let _e409 = (*outSize)[1u];
    let _e411 = mg[1u];
    let _e414 = mg[2u];
    let _e417 = (*outSize)[1u];
    scy = (((_e409 - _e411) - _e414) / _e417);
    let _e419 = eq;
    if _e419 {
        local_2 = 1f;
    } else {
        let _e420 = scx;
        let _e421 = scy;
        local_2 = max(min(_e420, _e421), 0.05f);
    }
    let _e424 = local_2;
    g.sc = _e424;
    let _e427 = mg[2u];
    let _e429 = mg[1u];
    g.cen = vec2<f32>(0f, ((_e427 - _e429) * 0.5f));
    let _e434 = (*outSize);
    let _e437 = g.sc;
    g.hp = ((_e434 * 0.5f) * _e437);
    let _e440 = g;
    return _e440;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_1: vec2<f32>;
    var fg: FrameGeo;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: bool;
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
    var param_38: vec3<f32>;
    var param_39: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_40: vec4<f32>;
    var base: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var org: vec3<f32>;
    var c_8: vec3<f32>;
    var t: vec2<f32>;
    var bl: vec3<f32>;
    var param_41: vec4<f32>;
    var param_42: vec4<f32>;
    var param_43: vec4<f32>;
    var param_44: vec4<f32>;
    var lod_4: f32;
    var bl_1: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var d_1: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_4: f32;
    var w_1: f32;
    var q_2: vec3<f32>;
    var lc: vec3<f32>;
    var o_1: vec3<f32>;
    var yo: f32;
    var cc_1: vec3<f32>;
    var co: vec3<f32>;
    var n: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var lin: vec3<f32>;
    var param_45: vec3<f32>;
    var risk: f32;
    var param_46: vec3<f32>;
    var param_47: f32;
    var param_48: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt: vec3<f32>;
    var param_49: vec3<f32>;
    var param_50: vec3<f32>;
    var param_51: vec3<f32>;
    var param_52: vec3<f32>;
    var param_53: vec3<bool>;
    var ss: vec3<f32>;
    var sc: vec3<f32>;
    var param_54: vec3<f32>;
    var param_55: vec3<f32>;
    var param_56: vec3<f32>;
    var param_57: vec3<f32>;
    var param_58: vec3<bool>;
    var w_2: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var fd: f32;
    var fog: vec3<f32>;
    var param_59: f32;
    var g0_: f32;
    var satM: f32;
    var k: f32;
    var dk: f32;
    var param_60: vec3<f32>;
    var param_61: vec2<f32>;
    var param_62: f32;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: f32;
    var param_66: f32;
    var hsv: vec3<f32>;
    var param_67: vec3<f32>;
    var sw_1: f32;
    var d_2: vec3<f32>;
    var param_68: f32;
    var param_69: f32;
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
    var param_108: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_109: f32;
    var hc3_: vec3<f32>;
    var param_110: f32;
    var mc3_: vec3<f32>;
    var param_111: f32;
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
    var param_112: f32;
    var param_113: i32;
    var param_114: f32;
    var param_115: i32;
    var param_116: f32;
    var r_1: f32;
    var co_2: vec3<f32>;
    var cf: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_117: vec2<f32>;
    var param_118: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_119: f32;
    var param_120: f32;
    var param_121: f32;
    var param_122: f32;
    var ampL: f32;
    var param_123: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_1704_: bool;
    var phi_1811_: bool;
    var phi_1817_: bool;
    var phi_1823_: bool;
    var phi_1840_: bool;
    var phi_1850_: bool;
    var phi_1860_: bool;
    var phi_1870_: bool;
    var phi_2157_: bool;
    var phi_2192_: bool;
    var phi_3036_: bool;
    var phi_3044_: bool;

    let _e503 = gl_GlobalInvocationID_1;
    let _e506 = unnamed.TILE;
    gid = (_e503.xy + _e506.xy);
    let _e511 = unnamed_4.B_X.outW;
    let _e514 = unnamed_4.B_X.outH;
    outSize_1 = vec2<f32>(_e511, _e514);
    let _e518 = unnamed_4.B_X.canvasW;
    let _e521 = unnamed_4.B_X.canvasH;
    let _e523 = outSize_1;
    param_35 = _e523;
    param_36 = vec2<f32>(_e518, _e521);
    param_37 = false;
    let _e524 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_35), (&param_36), (&param_37));
    fg = _e524;
    let _e526 = fg.cv;
    cvSize = _e526;
    let _e528 = gid[0u];
    let _e531 = cvSize[0u];
    let _e532 = (f32(_e528) >= _e531);
    phi_1704_ = _e532;
    if !(_e532) {
        let _e535 = gid[1u];
        let _e538 = cvSize[1u];
        phi_1704_ = (f32(_e535) >= _e538);
    }
    let _e541 = phi_1704_;
    if _e541 {
        return;
    }
    let _e542 = textureDimensions(T_src, 0i);
    let _e547 = textureDimensions(T_src, 0i);
    size_2 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e542).x)), f32(bitcast<u32>(vec2<i32>(_e547).y)));
    let _e554 = gid[0u];
    let _e558 = cvSize[0u];
    let _e562 = cvSize[1u];
    let _e565 = gid[1u];
    dO = vec2<f32>(((f32(_e554) + 0.5f) - (0.5f * _e558)), (((0.5f * _e562) - f32(_e565)) - 0.5f));
    let _e570 = dO;
    dU = _e570;
    let _e572 = dU[0u];
    let _e574 = dU[1u];
    dP = vec2<f32>(_e572, -(_e574));
    let _e577 = dP;
    let _e580 = unnamed_4.B_X.offX;
    let _e583 = unnamed_4.B_X.offY;
    dd = (_e577 + vec2<f32>(_e580, _e583));
    let _e586 = size_2;
    let _e590 = unnamed_4.B_X.m0_;
    let _e592 = dd[0u];
    let _e596 = unnamed_4.B_X.m1_;
    let _e598 = dd[1u];
    let _e603 = unnamed_4.B_X.m2_;
    let _e605 = dd[0u];
    let _e609 = unnamed_4.B_X.m3_;
    let _e611 = dd[1u];
    sp = ((_e586 * 0.5f) + vec2<f32>(((_e590 * _e592) + (_e596 * _e598)), ((_e603 * _e605) + (_e609 * _e611))));
    let _e616 = sp;
    let _e617 = size_2;
    uv_4 = (_e616 / _e617);
    let _e619 = dP;
    let _e620 = outSize_1;
    fuv = ((_e619 / _e620) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e625 = fuv[0u];
    let _e626 = (_e625 >= 0f);
    phi_1811_ = _e626;
    if _e626 {
        let _e628 = fuv[0u];
        phi_1811_ = (_e628 <= 1f);
    }
    let _e631 = phi_1811_;
    phi_1817_ = _e631;
    if _e631 {
        let _e633 = fuv[1u];
        phi_1817_ = (_e633 >= 0f);
    }
    let _e636 = phi_1817_;
    phi_1823_ = _e636;
    if _e636 {
        let _e638 = fuv[1u];
        phi_1823_ = (_e638 <= 1f);
    }
    let _e641 = phi_1823_;
    inCrop = _e641;
    let _e642 = size_2;
    ep = (vec2(1.5f) / _e642);
    let _e645 = inCrop;
    let _e646 = !(_e645);
    phi_1840_ = _e646;
    if !(_e646) {
        let _e649 = uv_4[0u];
        let _e651 = ep[0u];
        phi_1840_ = (_e649 < -(_e651));
    }
    let _e655 = phi_1840_;
    phi_1850_ = _e655;
    if !(_e655) {
        let _e658 = uv_4[1u];
        let _e660 = ep[1u];
        phi_1850_ = (_e658 < -(_e660));
    }
    let _e664 = phi_1850_;
    phi_1860_ = _e664;
    if !(_e664) {
        let _e667 = uv_4[0u];
        let _e669 = ep[0u];
        phi_1860_ = (_e667 > (1f + _e669));
    }
    let _e673 = phi_1860_;
    phi_1870_ = _e673;
    if !(_e673) {
        let _e676 = uv_4[1u];
        let _e678 = ep[1u];
        phi_1870_ = (_e676 > (1f + _e678));
    }
    let _e682 = phi_1870_;
    if _e682 {
        bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
        let _e683 = gid;
        let _e686 = unnamed.TILE;
        let _e690 = bgc;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e683) - bitcast<vec2<i32>>(_e686.xy)), _e690);
        return;
    }
    let _e692 = size_2[0u];
    let _e694 = size_2[1u];
    maxdim = max(_e692, _e694);
    let _e696 = uv_4;
    let _e697 = textureSampleLevel(T_src, sLin, _e696, 0f);
    param_40 = _e697;
    let _e698 = srcFix_u0028_vf4_u003b((&param_40));
    wide0_ = _e698.xyz;
    let _e700 = wide0_;
    base = clamp(_e700, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e704 = unnamed_4.B_X.r4_;
    if (_e704 > 0.5f) {
        let _e706 = wide0_;
        let _e707 = base;
        let _e711 = wide0_[0u];
        let _e713 = wide0_[1u];
        let _e715 = wide0_[2u];
        wide = (clamp((_e706 - _e707), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e711, min(_e713, _e715)))));
    }
    pmV = 0f;
    let _e721 = base;
    org = _e721;
    let _e722 = base;
    c_8 = _e722;
    let _e725 = unnamed_1.B_P[6i];
    if (_e725 > 0f) {
        let _e728 = outSize_1[0u];
        let _e730 = outSize_1[1u];
        let _e734 = unnamed_4.B_X.grainScale;
        let _e740 = unnamed_4.B_X.grainScale;
        let _e741 = size_2;
        t = (vec2(max(1f, ((max(_e728, _e730) * _e734) / 1600f))) / (_e741 * _e740));
        let _e745 = uv_4;
        let _e747 = t[0u];
        let _e750 = textureSampleLevel(T_src, sLin, (_e745 + vec2<f32>(_e747, 0f)), 0f);
        param_41 = _e750;
        let _e751 = srcFix_u0028_vf4_u003b((&param_41));
        let _e754 = uv_4;
        let _e756 = t[0u];
        let _e759 = textureSampleLevel(T_src, sLin, (_e754 - vec2<f32>(_e756, 0f)), 0f);
        param_42 = _e759;
        let _e760 = srcFix_u0028_vf4_u003b((&param_42));
        let _e764 = uv_4;
        let _e766 = t[1u];
        let _e769 = textureSampleLevel(T_src, sLin, (_e764 + vec2<f32>(0f, _e766)), 0f);
        param_43 = _e769;
        let _e770 = srcFix_u0028_vf4_u003b((&param_43));
        let _e774 = uv_4;
        let _e776 = t[1u];
        let _e779 = textureSampleLevel(T_src, sLin, (_e774 - vec2<f32>(0f, _e776)), 0f);
        param_44 = _e779;
        let _e780 = srcFix_u0028_vf4_u003b((&param_44));
        bl = ((((clamp(_e751.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e760.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e770.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e780.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e785 = c_8;
        let _e786 = bl;
        let _e790 = unnamed_1.B_P[6i];
        let _e793 = c_8;
        c_8 = (_e793 + (((_e785 - _e786) * _e790) * 2f));
    }
    let _e797 = unnamed_1.B_P[7i];
    if (abs(_e797) > 0.001f) {
        let _e800 = maxdim;
        lod_4 = clamp(log2((_e800 / 120f)), 2f, 9f);
        let _e804 = uv_4;
        let _e805 = lod_4;
        let _e808 = unnamed_4.B_X.blurScale;
        let _e811 = textureSampleLevel(T_blurT, sLin, _e804, max((_e805 - _e808), 0f));
        bl_1 = clamp(_e811.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e814 = c_8;
        lb = dot(_e814, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e816 = bl_1;
        lbl = dot(_e816, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e818 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e818, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e826 = lb;
        let _e827 = lbl;
        let _e831 = unnamed_1.B_P[7i];
        let _e834 = mm;
        let _e836 = c_8;
        c_8 = (_e836 + vec3(((((_e826 - _e827) * _e831) * 1.6f) * _e834)));
    }
    let _e841 = unnamed_4.B_X.lutAmt;
    let _e842 = (_e841 > 0f);
    phi_2157_ = _e842;
    if _e842 {
        let _e845 = unnamed_4.B_X.mnR;
        phi_2157_ = (_e845 > 0f);
    }
    let _e848 = phi_2157_;
    if _e848 {
        let _e849 = sp;
        let _e852 = unnamed_4.B_X.mnX;
        let _e855 = unnamed_4.B_X.mnY;
        let _e857 = size_2;
        let _e863 = unnamed_4.B_X.mnR;
        let _e864 = maxdim;
        d_1 = (length((_e849 - (vec2<f32>(_e852, _e855) * _e857))) / (_e863 * _e864));
        let _e867 = wide0_;
        y0_ = dot(clamp(_e867, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e870 = d_1;
        let _e871 = (_e870 < 1.35f);
        phi_2192_ = _e871;
        if _e871 {
            let _e872 = y0_;
            let _e875 = unnamed_4.B_X.mnRing;
            phi_2192_ = (_e872 > _e875);
        }
        let _e878 = phi_2192_;
        if _e878 {
            let _e881 = unnamed_4.B_X.mnLow;
            let _e884 = unnamed_4.B_X.mnRing;
            gap = max((_e881 - _e884), 0.001f);
            let _e889 = unnamed_4.B_X.mnT;
            let _e892 = unnamed_4.B_X.mnLow;
            let _e895 = unnamed_4.B_X.mnMid;
            let _e899 = unnamed_4.B_X.mnK;
            let _e904 = unnamed_4.B_X.mnRing;
            let _e905 = gap;
            low = max((_e889 * pow((_e892 / _e895), _e899)), (_e904 + (0.25f * _e905)));
            let _e909 = y0_;
            let _e912 = unnamed_4.B_X.mnLow;
            if (_e909 > _e912) {
                let _e916 = unnamed_4.B_X.mnT;
                let _e917 = y0_;
                let _e920 = unnamed_4.B_X.mnMid;
                let _e924 = unnamed_4.B_X.mnK;
                let _e927 = low;
                local_4 = max((_e916 * pow((_e917 / _e920), _e924)), _e927);
            } else {
                let _e931 = unnamed_4.B_X.mnRing;
                let _e932 = y0_;
                let _e935 = unnamed_4.B_X.mnRing;
                let _e937 = low;
                let _e940 = unnamed_4.B_X.mnRing;
                let _e943 = gap;
                local_4 = (_e931 + (((_e932 - _e935) * (_e937 - _e940)) / _e943));
            }
            let _e946 = local_4;
            y1_ = _e946;
            let _e947 = d_1;
            let _e952 = unnamed_4.B_X.lutAmt;
            let _e957 = unnamed_1.B_P[50i];
            let _e964 = unnamed_1.B_P[23i];
            let _e967 = unnamed_1.B_P[25i];
            w_1 = ((((1f - smoothstep(1.08f, 1.35f, _e947)) * min(_e952, 1f)) * (1f - clamp((_e957 * 8f), 0f, 1f))) * (1f - clamp((_e964 * _e967), 0f, 1f)));
            let _e972 = y1_;
            let _e973 = y0_;
            let _e976 = w_1;
            let _e979 = c_8;
            c_8 = (_e979 * (1f + (((_e972 / _e973) - 1f) * _e976)));
        }
    }
    let _e983 = unnamed_4.B_X.lutAmt;
    if (_e983 > 0f) {
        let _e985 = c_8;
        q_2 = ((clamp(_e985, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e990 = q_2;
        let _e991 = textureSampleLevel(T_lut, sLin, _e990, 0f);
        lc = _e991.xyz;
        let _e993 = c_8;
        let _e994 = lc;
        let _e995 = c_8;
        let _e999 = unnamed_4.B_X.lutAmt;
        o_1 = (_e993 + ((_e994 - _e995) * _e999));
        let _e1004 = unnamed_4.B_X.lutAmt;
        if (_e1004 > 1f) {
            let _e1006 = o_1;
            yo = dot(_e1006, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1008 = c_8;
            let _e1009 = c_8;
            cc_1 = (_e1008 - vec3(dot(_e1009, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1013 = o_1;
            let _e1014 = yo;
            co = (_e1013 - vec3(_e1014));
            let _e1017 = cc_1;
            n = length(_e1017);
            let _e1019 = n;
            if (_e1019 > 0.00001f) {
                let _e1021 = cc_1;
                let _e1022 = n;
                u_1 = (_e1021 / vec3(_e1022));
                let _e1025 = lc;
                let _e1026 = lc;
                let _e1030 = u_1;
                pf = min(dot((_e1025 - vec3(dot(_e1026, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1030), 0f);
                let _e1033 = co;
                let _e1034 = u_1;
                po = dot(_e1033, _e1034);
                let _e1036 = po;
                let _e1037 = pf;
                if (_e1036 < _e1037) {
                    let _e1039 = pf;
                    let _e1040 = po;
                    let _e1042 = u_1;
                    let _e1044 = co;
                    co = (_e1044 + (_e1042 * (_e1039 - _e1040)));
                }
            }
            let _e1046 = yo;
            let _e1047 = co;
            o_1 = (vec3(_e1046) + _e1047);
        }
        let _e1050 = o_1;
        c_8 = clamp(_e1050, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e1052 = c_8;
    param_45 = _e1052;
    let _e1053 = toLin22_u0028_vf3_u003b((&param_45));
    lin = _e1053;
    let _e1056 = unnamed_1.B_P[0i];
    let _e1058 = lin;
    lin = (_e1058 * exp2(_e1056));
    let _e1062 = unnamed_1.B_P[8i];
    let _e1066 = lin[0u];
    lin[0u] = (_e1066 * (1f + (_e1062 * 0.3f)));
    let _e1071 = unnamed_1.B_P[8i];
    let _e1075 = lin[2u];
    lin[2u] = (_e1075 * (1f - (_e1071 * 0.3f)));
    let _e1080 = unnamed_1.B_P[9i];
    let _e1084 = lin[1u];
    lin[1u] = (_e1084 * (1f - (_e1080 * 0.15f)));
    let _e1089 = unnamed_1.B_P[9i];
    let _e1093 = lin[0u];
    lin[0u] = (_e1093 * (1f + (_e1089 * 0.05f)));
    let _e1098 = unnamed_1.B_P[9i];
    let _e1102 = lin[2u];
    lin[2u] = (_e1102 * (1f + (_e1098 * 0.05f)));
    let _e1107 = unnamed_1.B_P[17i];
    let _e1110 = unnamed_1.B_P[19i];
    let _e1114 = unnamed_1.B_P[0i];
    let _e1120 = unnamed_1.B_P[29i];
    let _e1124 = unnamed_1.B_P[34i];
    let _e1129 = unnamed_1.B_P[26i];
    let _e1133 = unnamed_1.B_P[28i];
    let _e1138 = unnamed_1.B_P[20i];
    let _e1142 = unnamed_1.B_P[22i];
    let _e1147 = unnamed_1.B_P[23i];
    let _e1151 = unnamed_1.B_P[25i];
    risk = clamp(((((((_e1107 * _e1110) + (0.35f * max(_e1114, 0f))) + ((0.5f * _e1120) * _e1124)) + ((0.4f * _e1129) * _e1133)) + ((0.3f * _e1138) * _e1142)) + ((0.25f * _e1147) * _e1151)), 0f, 1f);
    let _e1155 = risk;
    if (_e1155 > 0f) {
        let _e1157 = risk;
        let _e1160 = lin;
        param_46 = _e1160;
        param_47 = (1f - (0.45f * _e1157));
        let _e1161 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_46), (&param_47));
        lin = _e1161;
    }
    let _e1162 = lin;
    param_48 = _e1162;
    let _e1163 = toSrgb22_u0028_vf3_u003b((&param_48));
    c_8 = _e1163;
    let _e1166 = unnamed_1.B_P[4i];
    wp = (1f - (_e1166 * 0.2f));
    let _e1171 = unnamed_1.B_P[5i];
    bp = (-(_e1171) * 0.1f);
    let _e1174 = c_8;
    let _e1175 = bp;
    let _e1178 = wp;
    let _e1179 = bp;
    c_8 = ((_e1174 - vec3(_e1175)) / vec3((_e1178 - _e1179)));
    let _e1183 = c_8;
    l_4 = dot(_e1183, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1185 = l_4;
    sm = pow(clamp((1f - _e1185), 0f, 1f), 2f);
    let _e1189 = l_4;
    hm = pow(clamp(_e1189, 0f, 1f), 2f);
    let _e1194 = unnamed_1.B_P[3i];
    let _e1196 = sm;
    let _e1198 = c_8;
    c_8 = (_e1198 + vec3(((_e1194 * 0.3f) * _e1196)));
    let _e1203 = unnamed_1.B_P[2i];
    let _e1205 = hm;
    let _e1207 = c_8;
    c_8 = (_e1207 + vec3(((_e1203 * 0.3f) * _e1205)));
    let _e1210 = c_8;
    c_8 = max(_e1210, vec3<f32>(0f, 0f, 0f));
    let _e1214 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1214, 0.25f, 0.7f), 0.6f);
    let _e1217 = c_8;
    cc_2 = clamp(_e1217, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1219 = cc_2;
    let _e1221 = pv;
    let _e1224 = cc_2;
    let _e1225 = pv;
    let _e1229 = pv;
    let _e1235 = pv;
    let _e1237 = cc_2;
    param_49 = _e1237;
    param_50 = vec3(_e1235);
    let _e1238 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_49), (&param_50));
    param_51 = vec3<f32>(0f, 0f, 0f);
    param_52 = vec3<f32>(1f, 1f, 1f);
    param_53 = _e1238;
    let _e1239 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_51), (&param_52), (&param_53));
    tt = mix(((_e1219 * 0.5f) / vec3(_e1221)), (vec3(0.5f) + (((_e1224 - vec3(_e1225)) * 0.5f) / vec3((1f - _e1229)))), _e1239);
    let _e1241 = tt;
    let _e1242 = tt;
    let _e1244 = tt;
    ss = ((_e1241 * _e1242) * (vec3(3f) - (_e1244 * 2f)));
    let _e1249 = ss;
    let _e1251 = pv;
    let _e1253 = pv;
    let _e1254 = ss;
    let _e1258 = pv;
    let _e1263 = ss;
    param_54 = _e1263;
    param_55 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1264 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_54), (&param_55));
    param_56 = vec3<f32>(0f, 0f, 0f);
    param_57 = vec3<f32>(1f, 1f, 1f);
    param_58 = _e1264;
    let _e1265 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_56), (&param_57), (&param_58));
    sc = mix(((_e1249 * 2f) * _e1251), (vec3(_e1253) + (((_e1254 - vec3(0.5f)) * 2f) * (1f - _e1258))), _e1265);
    let _e1267 = c_8;
    let _e1268 = sc;
    let _e1271 = unnamed_1.B_P[1i];
    c_8 = mix(_e1267, _e1268, vec3(clamp(_e1271, 0f, 1f)));
    let _e1277 = unnamed_1.B_P[1i];
    if (_e1277 < 0f) {
        let _e1279 = c_8;
        let _e1280 = pv;
        let _e1284 = pv;
        let _e1285 = pv;
        w_2 = (vec3(1f) - clamp((abs((_e1279 - vec3(_e1280))) / vec3(max(_e1284, (1f - _e1285)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e1293 = c_8;
        let _e1294 = pv;
        let _e1298 = unnamed_1.B_P[1i];
        let _e1301 = w_2;
        c_8 = mix(_e1293, vec3(_e1294), (_e1301 * (-(_e1298) * 0.5f)));
    }
    let _e1306 = unnamed_1.B_P[15i];
    if (_e1306 > 0f) {
        let _e1310 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e1310, 0.7f)));
        let _e1314 = c_8;
        let _e1315 = kn;
        over = max((_e1314 - vec3(_e1315)), vec3<f32>(0f, 0f, 0f));
        let _e1319 = c_8;
        let _e1320 = over;
        let _e1322 = kn;
        let _e1324 = over;
        let _e1325 = kn;
        c_8 = ((_e1319 - _e1320) + (tanh((_e1324 / vec3((1f - _e1325)))) * (1f - _e1322)));
    }
    let _e1334 = unnamed_1.B_P[14i];
    if (_e1334 > 0f) {
        let _e1338 = unnamed_1.B_P[14i];
        let _e1341 = unnamed_4.B_X.imgBlack;
        fd = (_e1338 * clamp((1f - (_e1341 / 0.14f)), 0.3f, 1f));
        let _e1348 = unnamed_1.B_P[74i];
        param_59 = (_e1348 / 360f);
        let _e1350 = hue2rgb_u0028_f1_u003b((&param_59));
        let _e1354 = unnamed_1.B_P[75i];
        fog = mix(vec3<f32>(1f, 1f, 1f), (_e1350 * 1.15f), vec3((clamp(_e1354, 0f, 1f) * 0.8f)));
        let _e1359 = c_8;
        let _e1360 = fd;
        let _e1364 = fd;
        let _e1366 = c_8;
        let _e1372 = fog;
        c_8 = ((_e1359 * (1f - (_e1360 * 0.04f))) + ((pow(clamp((vec3(1f) - _e1366), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e1364 * 0.17f)) * _e1372));
    }
    let _e1375 = c_8;
    g0_ = dot(_e1375, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1378 = c_8[0u];
    let _e1380 = c_8[1u];
    let _e1382 = c_8[2u];
    let _e1386 = c_8[0u];
    let _e1388 = c_8[1u];
    let _e1390 = c_8[2u];
    satM = (max(_e1378, max(_e1380, _e1382)) - min(_e1386, min(_e1388, _e1390)));
    let _e1396 = unnamed_1.B_P[10i];
    let _e1400 = unnamed_1.B_P[11i];
    let _e1401 = satM;
    k = ((1f + _e1396) * (1f + (_e1400 * (1f - clamp((_e1401 * 1.5f), 0f, 1f)))));
    let _e1408 = k;
    dk = (_e1408 - 1f);
    let _e1410 = dk;
    if (_e1410 > 0f) {
        let _e1412 = g0_;
        let _e1416 = g0_;
        let _e1421 = dk;
        dk = (_e1421 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e1412))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e1416)))));
    }
    let _e1423 = dk;
    k = (1f + _e1423);
    let _e1425 = g0_;
    let _e1427 = c_8;
    let _e1428 = k;
    c_8 = max(mix(vec3(_e1425), _e1427, vec3(_e1428)), vec3<f32>(0f, 0f, 0f));
    let _e1432 = c_8;
    param_60 = _e1432;
    let _e1433 = uv_4;
    param_61 = _e1433;
    let _e1436 = unnamed_4.B_X.skinGain;
    param_62 = _e1436;
    let _e1437 = size_2;
    param_63 = _e1437;
    let _e1440 = unnamed_4.B_X.blurScale;
    param_64 = _e1440;
    let _e1443 = unnamed_4.B_X.r2_;
    param_65 = _e1443;
    param_66 = 0f;
    let _e1444 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_60), (&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
    c_8 = _e1444;
    let _e1447 = unnamed_4.B_X.hslAny;
    if (_e1447 > 0.5f) {
        let _e1449 = c_8;
        param_67 = clamp(_e1449, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1451 = rgb2hsv_u0028_vf3_u003b((&param_67));
        hsv = _e1451;
        let _e1453 = hsv[1u];
        sw_1 = smoothstep(0.02f, 0.2f, _e1453);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e1456 = hsv[0u];
        param_68 = _e1456;
        param_69 = 0f;
        let _e1459 = unnamed_1.B_P[90i];
        param_70 = _e1459;
        let _e1462 = unnamed_1.B_P[98i];
        param_71 = _e1462;
        let _e1465 = unnamed_1.B_P[106i];
        param_72 = _e1465;
        let _e1466 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
        let _e1467 = d_2;
        d_2 = (_e1467 + _e1466);
        let _e1470 = hsv[0u];
        param_73 = _e1470;
        param_74 = 30f;
        let _e1473 = unnamed_1.B_P[91i];
        param_75 = _e1473;
        let _e1476 = unnamed_1.B_P[99i];
        param_76 = _e1476;
        let _e1479 = unnamed_1.B_P[107i];
        param_77 = _e1479;
        let _e1480 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
        let _e1481 = d_2;
        d_2 = (_e1481 + _e1480);
        let _e1484 = hsv[0u];
        param_78 = _e1484;
        param_79 = 60f;
        let _e1487 = unnamed_1.B_P[92i];
        param_80 = _e1487;
        let _e1490 = unnamed_1.B_P[100i];
        param_81 = _e1490;
        let _e1493 = unnamed_1.B_P[108i];
        param_82 = _e1493;
        let _e1494 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80), (&param_81), (&param_82));
        let _e1495 = d_2;
        d_2 = (_e1495 + _e1494);
        let _e1498 = hsv[0u];
        param_83 = _e1498;
        param_84 = 120f;
        let _e1501 = unnamed_1.B_P[93i];
        param_85 = _e1501;
        let _e1504 = unnamed_1.B_P[101i];
        param_86 = _e1504;
        let _e1507 = unnamed_1.B_P[109i];
        param_87 = _e1507;
        let _e1508 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
        let _e1509 = d_2;
        d_2 = (_e1509 + _e1508);
        let _e1512 = hsv[0u];
        param_88 = _e1512;
        param_89 = 180f;
        let _e1515 = unnamed_1.B_P[94i];
        param_90 = _e1515;
        let _e1518 = unnamed_1.B_P[102i];
        param_91 = _e1518;
        let _e1521 = unnamed_1.B_P[110i];
        param_92 = _e1521;
        let _e1522 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
        let _e1523 = d_2;
        d_2 = (_e1523 + _e1522);
        let _e1526 = hsv[0u];
        param_93 = _e1526;
        param_94 = 240f;
        let _e1529 = unnamed_1.B_P[95i];
        param_95 = _e1529;
        let _e1532 = unnamed_1.B_P[103i];
        param_96 = _e1532;
        let _e1535 = unnamed_1.B_P[111i];
        param_97 = _e1535;
        let _e1536 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_93), (&param_94), (&param_95), (&param_96), (&param_97));
        let _e1537 = d_2;
        d_2 = (_e1537 + _e1536);
        let _e1540 = hsv[0u];
        param_98 = _e1540;
        param_99 = 280f;
        let _e1543 = unnamed_1.B_P[96i];
        param_100 = _e1543;
        let _e1546 = unnamed_1.B_P[104i];
        param_101 = _e1546;
        let _e1549 = unnamed_1.B_P[112i];
        param_102 = _e1549;
        let _e1550 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
        let _e1551 = d_2;
        d_2 = (_e1551 + _e1550);
        let _e1554 = hsv[0u];
        param_103 = _e1554;
        param_104 = 320f;
        let _e1557 = unnamed_1.B_P[97i];
        param_105 = _e1557;
        let _e1560 = unnamed_1.B_P[105i];
        param_106 = _e1560;
        let _e1563 = unnamed_1.B_P[113i];
        param_107 = _e1563;
        let _e1564 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
        let _e1565 = d_2;
        d_2 = (_e1565 + _e1564);
        let _e1568 = hsv[0u];
        let _e1570 = d_2[0u];
        let _e1571 = sw_1;
        hsv[0u] = fract((_e1568 + (((_e1570 * _e1571) * 30f) / 360f)));
        let _e1579 = hsv[1u];
        let _e1581 = d_2[1u];
        let _e1582 = sw_1;
        hsv[1u] = clamp((_e1579 * (1f + (_e1581 * _e1582))), 0f, 1f);
        let _e1589 = hsv[2u];
        let _e1591 = d_2[2u];
        let _e1592 = sw_1;
        hsv[2u] = clamp((_e1589 * (1f + ((_e1591 * _e1592) * 0.5f))), 0f, 1f);
        let _e1599 = hsv;
        param_108 = _e1599;
        let _e1600 = hsv2rgb_u0028_vf3_u003b((&param_108));
        c_8 = _e1600;
    }
    let _e1603 = unnamed_1.B_P[75i];
    let _e1604 = (_e1603 > 0f);
    phi_3036_ = _e1604;
    if !(_e1604) {
        let _e1608 = unnamed_1.B_P[77i];
        phi_3036_ = (_e1608 > 0f);
    }
    let _e1611 = phi_3036_;
    phi_3044_ = _e1611;
    if !(_e1611) {
        let _e1615 = unnamed_1.B_P[79i];
        phi_3044_ = (_e1615 > 0f);
    }
    let _e1618 = phi_3044_;
    if _e1618 {
        let _e1619 = c_8;
        c_8 = max(_e1619, vec3<f32>(0f, 0f, 0f));
        let _e1621 = c_8;
        lq = dot(clamp(_e1621, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1624 = lq;
        shM = pow(clamp((1f - _e1624), 0f, 1f), 1.4f);
        let _e1628 = lq;
        hiM = pow(clamp(_e1628, 0f, 1f), 1.4f);
        let _e1631 = lq;
        mdM = (1f - abs(((2f * _e1631) - 1f)));
        let _e1636 = mdM;
        let _e1637 = mdM;
        let _e1639 = mdM;
        mdM = ((_e1636 * _e1637) * (3f - (2f * _e1639)));
        let _e1645 = unnamed_1.B_P[74i];
        param_109 = (_e1645 / 360f);
        let _e1647 = hue2rgb_u0028_f1_u003b((&param_109));
        sc3_ = _e1647;
        let _e1650 = unnamed_1.B_P[76i];
        param_110 = (_e1650 / 360f);
        let _e1652 = hue2rgb_u0028_f1_u003b((&param_110));
        hc3_ = _e1652;
        let _e1655 = unnamed_1.B_P[78i];
        param_111 = (_e1655 / 360f);
        let _e1657 = hue2rgb_u0028_f1_u003b((&param_111));
        mc3_ = _e1657;
        let _e1658 = c_8;
        let _e1659 = sc3_;
        let _e1664 = unnamed_1.B_P[75i];
        let _e1666 = shM;
        let _e1673 = hc3_;
        let _e1678 = unnamed_1.B_P[77i];
        let _e1680 = hiM;
        let _e1687 = mc3_;
        let _e1692 = unnamed_1.B_P[79i];
        let _e1694 = mdM;
        ct = (((_e1658 * (vec3(1f) + ((_e1659 - vec3(1f)) * min(((_e1664 * 0.9f) * _e1666), 1f)))) * (vec3(1f) + ((_e1673 - vec3(1f)) * min(((_e1678 * 0.4f) * _e1680), 1f)))) * (vec3(1f) + ((_e1687 - vec3(1f)) * min(((_e1692 * 0.7f) * _e1694), 1f))));
        let _e1701 = ct;
        let _e1702 = c_8;
        let _e1704 = ct;
        c_8 = (_e1701 * min((dot(_e1702, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e1704, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e1712 = unnamed_4.B_X.capOn;
    if (_e1712 > 0.5f) {
        let _e1714 = org;
        lo = dot(_e1714, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1716 = c_8;
        lc_1 = dot(_e1716, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1718 = c_8;
        let _e1719 = lc_1;
        cn3_ = (_e1718 - vec3(_e1719));
        let _e1722 = org;
        let _e1723 = lo;
        co_1 = length((_e1722 - vec3(_e1723)));
        let _e1727 = cn3_;
        cn = length(_e1727);
        let _e1729 = cn;
        if (_e1729 > 0.0001f) {
            let _e1731 = lc_1;
            lq_1 = clamp(_e1731, 0f, 1f);
            let _e1733 = lq_1;
            let _e1736 = lq_1;
            let _e1742 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e1733)) * clamp((_e1736 / 0.4f), 0.2f, 1f)) * _e1742);
            let _e1744 = co_1;
            let _e1747 = unnamed_4.B_X.capY;
            let _e1749 = budget;
            allow = ((_e1744 * _e1747) + _e1749);
            let _e1751 = cn;
            let _e1752 = allow;
            xq = (_e1751 / _e1752);
            let _e1754 = xq;
            if (_e1754 < 0.7f) {
                let _e1756 = xq;
                local_5 = _e1756;
            } else {
                let _e1757 = xq;
                local_5 = (0.7f + (0.3f * tanh(((_e1757 - 0.7f) / 0.3f))));
            }
            let _e1763 = local_5;
            yq = _e1763;
            let _e1764 = lc_1;
            let _e1765 = cn3_;
            let _e1766 = yq;
            let _e1767 = allow;
            let _e1769 = cn;
            c_8 = (vec3(_e1764) + (_e1765 * ((_e1766 * _e1767) / _e1769)));
        }
    }
    let _e1776 = unnamed_4.B_X.curveOn;
    if (_e1776 > 0.5f) {
        let _e1778 = c_8;
        q_3 = clamp(_e1778, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1781 = q_3[0u];
        param_112 = _e1781;
        let _e1782 = tbl_u0028_f1_u003b((&param_112));
        param_113 = 256i;
        let _e1784 = q_3[1u];
        param_114 = _e1784;
        let _e1785 = tbl_1_u0028_i1_u003b_f1_u003b((&param_113), (&param_114));
        param_115 = 512i;
        let _e1787 = q_3[2u];
        param_116 = _e1787;
        let _e1788 = tbl_1_u0028_i1_u003b_f1_u003b((&param_115), (&param_116));
        c_8 = vec3<f32>(_e1782, _e1785, _e1788);
    }
    let _e1790 = fuv;
    r_1 = (length((_e1790 - vec2(0.5f))) * 1.4142f);
    let _e1797 = unnamed_1.B_P[16i];
    let _e1799 = r_1;
    let _e1803 = c_8;
    c_8 = (_e1803 * (1f + ((_e1797 * 0.8f) * smoothstep(0.25f, 1f, _e1799))));
    let _e1807 = unnamed_4.B_X.r4_;
    if (_e1807 > 0.5f) {
        let _e1809 = org;
        let _e1810 = org;
        co_2 = (_e1809 - vec3(dot(_e1810, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1814 = c_8;
        cf = clamp(_e1814, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1816 = cf;
        let _e1818 = cf;
        cf = (_e1818 - vec3(dot(_e1816, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1821 = cf;
        let _e1822 = co_2;
        let _e1824 = co_2;
        let _e1825 = co_2;
        keep = clamp((dot(_e1821, _e1822) / max(dot(_e1824, _e1825), 0.0001f)), 0f, 1f);
        let _e1830 = keep;
        let _e1834 = unnamed_1.B_P[23i];
        let _e1837 = unnamed_1.B_P[25i];
        let _e1842 = wide;
        wide = (_e1842 * ((_e1830 * 1f) * (1f - clamp((_e1834 * _e1837), 0f, 1f))));
    }
    let _e1846 = unnamed_1.B_P[40i];
    if (_e1846 > 0f) {
        let _e1848 = c_8;
        cg = clamp(_e1848, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1850 = cg;
        lum = dot(_e1850, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1852 = dU;
        let _e1853 = outSize_1;
        let _e1858 = unnamed_4.B_X.grainScale;
        posFull = ((_e1852 + (_e1853 * 0.5f)) * _e1858);
        let _e1860 = posFull;
        param_117 = (_e1860 / vec2(1024f));
        let _e1865 = unnamed_4.B_X.grainLod;
        param_118 = _e1865;
        let _e1866 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_117), (&param_118));
        gt = _e1866;
        let _e1868 = gt[0u];
        g3_ = vec3(_e1868);
        let _e1872 = unnamed_1.B_P[43i];
        if (_e1872 > 0f) {
            let _e1876 = unnamed_1.B_P[43i];
            let _e1880 = gt[0u];
            let _e1885 = unnamed_1.B_P[43i];
            let _e1887 = gt;
            g3_ = ((vec3(_e1880) * sqrt((1f - _e1876))) + (_e1887.yzw * sqrt(_e1885)));
        }
        let _e1891 = lum;
        param_119 = _e1891;
        let _e1892 = grainCurve_u0028_f1_u003b((&param_119));
        let _e1895 = cg[0u];
        param_120 = _e1895;
        let _e1896 = grainCurve_u0028_f1_u003b((&param_120));
        let _e1898 = cg[1u];
        param_121 = _e1898;
        let _e1899 = grainCurve_u0028_f1_u003b((&param_121));
        let _e1901 = cg[2u];
        param_122 = _e1901;
        let _e1902 = grainCurve_u0028_f1_u003b((&param_122));
        curve = mix(vec3(_e1892), vec3<f32>(_e1896, _e1899, _e1902), vec3(0.85f));
        let _e1908 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e1908 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e1912 = g3_;
        let _e1913 = curve;
        let _e1917 = unnamed_1.B_P[40i];
        let _e1919 = ampL;
        let _e1923 = unnamed_4.B_X.grainGain;
        let _e1925 = lum;
        param_123 = _e1925;
        let _e1928 = unnamed_1.B_P[47i];
        param_124 = _e1928;
        let _e1931 = unnamed_1.B_P[48i];
        param_125 = _e1931;
        let _e1934 = unnamed_1.B_P[49i];
        param_126 = _e1934;
        let _e1935 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_123), (&param_124), (&param_125), (&param_126));
        let _e1938 = c_8;
        c_8 = (_e1938 + ((_e1912 * _e1913) * ((((_e1917 * 0.117f) * _e1919) * _e1923) * _e1935)));
    }
    let _e1940 = c_8;
    res = clamp(_e1940, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1942 = frL;
    frC = clamp(_e1942.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1945 = wide;
    let _e1946 = res;
    res = (_e1946 + _e1945);
    let _e1948 = gid;
    let _e1951 = unnamed.TILE;
    let _e1955 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1948) - bitcast<vec2<i32>>(_e1951.xy)), vec4<f32>(_e1955.x, _e1955.y, _e1955.z, 1f));
    return;
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_7: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e307 = (*a_7);
    let _e308 = (*b_4);
    return (_e307 <= _e308);
}

fn s2l_u0028_vf3_u003b(c_9: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo_1: vec3<f32>;
    var hi: vec3<f32>;
    var param_127: vec3<f32>;
    var param_128: vec3<f32>;
    var param_129: vec3<f32>;
    var param_130: vec3<f32>;
    var param_131: vec3<bool>;

    let _e313 = (*c_9);
    lo_1 = (_e313 / vec3(12.92f));
    let _e316 = (*c_9);
    hi = pow(((max(_e316, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e323 = (*c_9);
    param_127 = _e323;
    param_128 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e324 = c_le_u0028_vf3_u003b_vf3_u003b((&param_127), (&param_128));
    let _e325 = hi;
    param_129 = _e325;
    let _e326 = lo_1;
    param_130 = _e326;
    param_131 = _e324;
    let _e327 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_129), (&param_130), (&param_131));
    return _e327;
}

fn s2lx_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_132: vec3<f32>;

    let _e307 = (*c_10);
    let _e309 = (*c_10);
    param_132 = abs(_e309);
    let _e311 = s2l_u0028_vf3_u003b((&param_132));
    return (sign(_e307) * _e311);
}

fn l2s1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var local_6: f32;

    let _e307 = (*v_2);
    if (_e307 <= 0.0031308f) {
        let _e309 = (*v_2);
        local_6 = (_e309 * 12.92f);
    } else {
        let _e311 = (*v_2);
        local_6 = ((1.055f * pow(_e311, 0.41666666f)) - 0.055f);
    }
    let _e315 = local_6;
    return _e315;
}

fn srgb2p3_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_133: vec3<f32>;
    var p_3: vec3<f32>;
    var param_134: f32;
    var param_135: f32;
    var param_136: f32;

    let _e312 = (*c_11);
    param_133 = _e312;
    let _e313 = s2lx_u0028_vf3_u003b((&param_133));
    l_5 = _e313;
    let _e314 = l_5;
    let _e316 = l_5;
    let _e318 = l_5;
    p_3 = vec3<f32>(dot(_e314, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e316, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e318, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e322 = p_3[0u];
    param_134 = clamp(_e322, 0f, 1f);
    let _e324 = l2s1_u0028_f1_u003b((&param_134));
    let _e326 = p_3[1u];
    param_135 = clamp(_e326, 0f, 1f);
    let _e328 = l2s1_u0028_f1_u003b((&param_135));
    let _e330 = p_3[2u];
    param_136 = clamp(_e330, 0f, 1f);
    let _e332 = l2s1_u0028_f1_u003b((&param_136));
    return vec3<f32>(_e324, _e328, _e332);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
