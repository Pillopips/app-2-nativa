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
    mnHalo: f32,
    mnDim: f32,
    mnZone: f32,
    mnA0_: f32,
    mnA1_: f32,
    mnA2_: f32,
    mnB0_: f32,
    mnB1_: f32,
    mnB2_: f32,
    mnC0_: f32,
    mnC1_: f32,
    mnC2_: f32,
    mnD0_: f32,
    mnD1_: f32,
    mnD2_: f32,
    mnE0_: f32,
    mnE1_: f32,
    mnE2_: f32,
    mnG0_: f32,
    mnG1_: f32,
    mnG2_: f32,
    mnGR: f32,
    mnGG: f32,
    mnGB: f32,
    mnOut: f32,
    mnAdd: f32,
    mnWide: f32,
    mnHR: f32,
    mnHG: f32,
    mnHB: f32,
    mnLitX: f32,
    mnLitY: f32,
    mnLitR: f32,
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

    let _e347 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e347));
    let _e350 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e350);
    let _e352 = ws;
    let _e354 = wh;
    wm = max(((1f - _e352) - _e354), 0f);
    let _e357 = (*gs);
    let _e358 = ws;
    let _e360 = (*gm);
    let _e361 = wm;
    let _e364 = (*gh);
    let _e365 = wh;
    return (((_e357 * _e358) + (_e360 * _e361)) + (_e364 * _e365));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e343 = (*l_1);
    x = (clamp(_e343, 0f, 1f) * 32f);
    let _e346 = x;
    i = i32(min(floor(_e346), 31f));
    let _e350 = i;
    let _e353 = unnamed_3.GN[_e350];
    let _e354 = i;
    let _e358 = unnamed_3.GN[(_e354 + 1i)];
    let _e359 = x;
    let _e360 = i;
    return mix(_e353, _e358, (_e359 - f32(_e360)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e343 = (*a);
    let _e344 = (*b);
    let _e345 = (*c);
    return select(_e343, _e344, _e345);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e342 = (*a_1);
    let _e343 = (*b_1);
    return (_e342 >= _e343);
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e350 = (*uv);
    let _e351 = (*cell);
    f = (_e350 - _e351);
    let _e353 = (*cell);
    let _e355 = (*cell);
    let _e357 = (*cell);
    let _e359 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e353, vec2<f32>(127.1f, 311.7f)), dot(_e355, vec2<f32>(269.5f, 183.3f)), dot(_e357, vec2<f32>(419.2f, 371.9f)), dot(_e359, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e365 = f;
    let _e366 = f;
    let _e369 = h;
    param = _e369.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e371 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e371;
    let _e372 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e374 = h;
    f = (mix(_e365, (vec2(1f) - _e366), _e372) + _e374.zw);
    let _e377 = f;
    let _e378 = (*lod);
    let _e379 = textureSampleLevel(T_grainT, sGrain, _e377, _e378);
    return _e379;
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

    let _e367 = (*uv_1);
    cell_1 = floor(_e367);
    let _e369 = (*uv_1);
    let _e370 = cell_1;
    f_1 = (_e369 - _e370);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e373 = f_1[0u];
    if (_e373 < 0.07f) {
        nb[0u] = -1f;
        let _e377 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e377 / 0.07f)));
    } else {
        let _e383 = f_1[0u];
        if (_e383 > 0.93f) {
            nb[0u] = 1f;
            let _e387 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e387) / 0.07f)));
        }
    }
    let _e394 = f_1[1u];
    if (_e394 < 0.07f) {
        nb[1u] = -1f;
        let _e398 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e398 / 0.07f)));
    } else {
        let _e404 = f_1[1u];
        if (_e404 > 0.93f) {
            nb[1u] = 1f;
            let _e408 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e408) / 0.07f)));
        }
    }
    let _e414 = w1_;
    let _e415 = w1_;
    let _e417 = w1_;
    w1_ = ((_e414 * _e415) * (vec2(3f) - (_e417 * 2f)));
    let _e423 = w1_[0u];
    let _e425 = w1_[1u];
    if ((_e423 + _e425) == 0f) {
        let _e428 = (*uv_1);
        param_5 = _e428;
        let _e429 = cell_1;
        param_6 = _e429;
        let _e430 = (*lod_1);
        param_7 = _e430;
        let _e431 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e431;
    }
    let _e432 = w1_;
    w0_ = (vec2(1f) - _e432);
    let _e436 = w0_[0u];
    let _e438 = w0_[1u];
    wa = (_e436 * _e438);
    let _e441 = w1_[0u];
    let _e443 = w0_[1u];
    wb = (_e441 * _e443);
    let _e446 = w0_[0u];
    let _e448 = w1_[1u];
    wc = (_e446 * _e448);
    let _e451 = w1_[0u];
    let _e453 = w1_[1u];
    wd = (_e451 * _e453);
    let _e455 = wa;
    let _e456 = (*uv_1);
    param_8 = _e456;
    let _e457 = cell_1;
    param_9 = _e457;
    let _e458 = (*lod_1);
    param_10 = _e458;
    let _e459 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e459 * _e455);
    let _e461 = wb;
    if (_e461 > 0f) {
        let _e463 = wb;
        let _e464 = cell_1;
        let _e466 = nb[0u];
        let _e469 = (*uv_1);
        param_11 = _e469;
        param_12 = (_e464 + vec2<f32>(_e466, 0f));
        let _e470 = (*lod_1);
        param_13 = _e470;
        let _e471 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e473 = r;
        r = (_e473 + (_e471 * _e463));
    }
    let _e475 = wc;
    if (_e475 > 0f) {
        let _e477 = wc;
        let _e478 = cell_1;
        let _e480 = nb[1u];
        let _e483 = (*uv_1);
        param_14 = _e483;
        param_15 = (_e478 + vec2<f32>(0f, _e480));
        let _e484 = (*lod_1);
        param_16 = _e484;
        let _e485 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e487 = r;
        r = (_e487 + (_e485 * _e477));
    }
    let _e489 = wd;
    if (_e489 > 0f) {
        let _e491 = wd;
        let _e492 = cell_1;
        let _e493 = nb;
        let _e495 = (*uv_1);
        param_17 = _e495;
        param_18 = (_e492 + _e493);
        let _e496 = (*lod_1);
        param_19 = _e496;
        let _e497 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e499 = r;
        r = (_e499 + (_e497 * _e491));
    }
    let _e501 = r;
    let _e502 = wa;
    let _e503 = wa;
    let _e505 = wb;
    let _e506 = wb;
    let _e509 = wc;
    let _e510 = wc;
    let _e513 = wd;
    let _e514 = wd;
    return (_e501 * inverseSqrt(((((_e502 * _e503) + (_e505 * _e506)) + (_e509 * _e510)) + (_e513 * _e514))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e344 = (*v);
    x_1 = (clamp(_e344, 0f, 1f) * 255f);
    let _e347 = x_1;
    i_1 = i32(min(floor(_e347), 254f));
    let _e351 = (*_ix_T);
    let _e352 = i_1;
    let _e356 = unnamed_2.B_CRV[(_e351 + _e352)];
    let _e357 = (*_ix_T);
    let _e358 = i_1;
    let _e363 = unnamed_2.B_CRV[(_e357 + (_e358 + 1i))];
    let _e364 = x_1;
    let _e365 = i_1;
    return mix(_e356, _e363, (_e364 - f32(_e365)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e343 = (*v_1);
    x_2 = (clamp(_e343, 0f, 1f) * 255f);
    let _e346 = x_2;
    i_2 = i32(min(floor(_e346), 254f));
    let _e350 = i_2;
    let _e353 = unnamed_2.B_CRV[_e350];
    let _e354 = i_2;
    let _e358 = unnamed_2.B_CRV[(_e354 + 1i)];
    let _e359 = x_2;
    let _e360 = i_2;
    return mix(_e353, _e358, (_e359 - f32(_e360)));
}

fn hue2rgb_u0028_f1_u003b(h_1: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e342 = (*h_1);
    p = (abs(((fract((vec3(_e342) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e352 = p;
    return clamp(_e352, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e344 = (*c_1)[0u];
    let _e346 = K;
    let _e352 = K[3u];
    p_1 = abs(((fract((vec3(_e344) + _e346.xyz)) * 6f) - vec3(_e352)));
    let _e357 = (*c_1)[2u];
    let _e359 = K[0u];
    let _e361 = p_1;
    let _e363 = K[0u];
    let _e368 = (*c_1)[1u];
    return (mix(vec3(_e359), clamp((_e361 - vec3(_e363)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e368)) * _e357);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e344 = (*h_2);
    let _e346 = (*center);
    a_2 = (((_e344 * 360f) - _e346) + 180f);
    let _e349 = a_2;
    let _e350 = a_2;
    m = (_e349 - (360f * floor((_e350 / 360f))));
    let _e355 = m;
    return abs((_e355 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_20: f32;
    var param_21: f32;

    let _e348 = (*hue);
    param_20 = _e348;
    let _e349 = (*cen);
    param_21 = _e349;
    let _e350 = hueDist_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    w = max((1f - (_e350 / 40f)), 0f);
    let _e354 = w;
    let _e355 = w;
    let _e357 = w;
    w = ((_e354 * _e355) * (3f - (2f * _e357)));
    let _e361 = w;
    let _e362 = (*dh);
    let _e363 = (*ds);
    let _e364 = (*dl);
    return (vec3<f32>(_e362, _e363, _e364) * _e361);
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
    let _e349 = (*c_2)[1u];
    let _e351 = (*c_2)[2u];
    if (_e349 >= _e351) {
        let _e354 = (*c_2)[1u];
        let _e356 = (*c_2)[2u];
        let _e358 = K_1[0u];
        let _e360 = K_1[1u];
        local = vec4<f32>(_e354, _e356, _e358, _e360);
    } else {
        let _e363 = (*c_2)[2u];
        let _e365 = (*c_2)[1u];
        let _e367 = K_1[3u];
        let _e369 = K_1[2u];
        local = vec4<f32>(_e363, _e365, _e367, _e369);
    }
    let _e371 = local;
    p_2 = _e371;
    let _e373 = (*c_2)[0u];
    let _e375 = p_2[0u];
    if (_e373 >= _e375) {
        let _e378 = (*c_2)[0u];
        let _e380 = p_2[1u];
        let _e382 = p_2[2u];
        let _e384 = p_2[0u];
        local_1 = vec4<f32>(_e378, _e380, _e382, _e384);
    } else {
        let _e387 = p_2[0u];
        let _e389 = p_2[1u];
        let _e391 = p_2[3u];
        let _e393 = (*c_2)[0u];
        local_1 = vec4<f32>(_e387, _e389, _e391, _e393);
    }
    let _e395 = local_1;
    q = _e395;
    let _e397 = q[0u];
    let _e399 = q[3u];
    let _e401 = q[1u];
    d = (_e397 - min(_e399, _e401));
    e = 0.0000000001f;
    let _e405 = q[2u];
    let _e407 = q[3u];
    let _e409 = q[1u];
    let _e411 = d;
    let _e413 = e;
    let _e418 = d;
    let _e420 = q[0u];
    let _e421 = e;
    let _e425 = q[0u];
    return vec3<f32>(abs((_e405 + ((_e407 - _e409) / ((6f * _e411) + _e413)))), (_e418 / (_e420 + _e421)), _e425);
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

    let _e354 = (*rgbIn);
    rgb = clamp(_e354, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e356 = rgb;
    y = dot(_e356, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e359 = rgb[2u];
    let _e360 = y;
    let _e364 = rgb[0u];
    let _e365 = y;
    cc = vec2<f32>(((_e359 - _e360) * 0.564f), ((_e364 - _e365) * 0.713f));
    let _e369 = cc;
    let _e371 = (*skinRange);
    q_1 = ((_e369 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e371)));
    let _e375 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e375)));
    let _e380 = rgb[0u];
    let _e382 = rgb[1u];
    let _e384 = rgb[2u];
    mx = max(_e380, max(_e382, _e384));
    let _e388 = rgb[0u];
    let _e390 = rgb[1u];
    let _e392 = rgb[2u];
    mn = min(_e388, min(_e390, _e392));
    let _e395 = mx;
    let _e396 = mn;
    let _e398 = mx;
    sat = ((_e395 - _e396) / max(_e398, 0.001f));
    let _e401 = sat;
    let _e403 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e401) * (1f - smoothstep(0.52f, 0.7f, _e403)));
    let _e408 = rgb[1u];
    let _e410 = rgb[2u];
    let _e413 = rgb[0u];
    let _e415 = rgb[2u];
    hr = ((_e408 - _e410) / max((_e413 - _e415), 0.001f));
    let _e419 = hr;
    let _e421 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e419) * (1f - smoothstep(0.52f, 0.66f, _e421)));
    let _e426 = rgb[0u];
    let _e428 = rgb[1u];
    let _e432 = rgb[1u];
    let _e434 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e426 - _e428)) * smoothstep(-0.01f, 0.04f, (_e432 - _e434)));
    let _e438 = e_1;
    let _e439 = sw;
    let _e441 = hw;
    let _e443 = ord;
    return (((_e438 * _e439) * _e441) * _e443);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e349 = (*lod_2);
    let _e352 = (*size);
    o = (vec2((exp2(_e349) * 0.6f)) / _e352);
    let _e355 = (*lod_2);
    let _e356 = (*blurScale);
    l_2 = max((_e355 - _e356), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e359 = (*uv_2);
    let _e360 = l_2;
    let _e361 = textureSampleLevel(T_blurT, sLin, _e359, _e360);
    let _e363 = z;
    let _e364 = u;
    s = (clamp(_e361.xyz, _e363, _e364) * 0.4f);
    let _e367 = (*uv_2);
    let _e369 = o[0u];
    let _e372 = l_2;
    let _e373 = textureSampleLevel(T_blurT, sLin, (_e367 + vec2<f32>(_e369, 0f)), _e372);
    let _e375 = z;
    let _e376 = u;
    let _e379 = s;
    s = (_e379 + (clamp(_e373.xyz, _e375, _e376) * 0.15f));
    let _e381 = (*uv_2);
    let _e383 = o[0u];
    let _e386 = l_2;
    let _e387 = textureSampleLevel(T_blurT, sLin, (_e381 - vec2<f32>(_e383, 0f)), _e386);
    let _e389 = z;
    let _e390 = u;
    let _e393 = s;
    s = (_e393 + (clamp(_e387.xyz, _e389, _e390) * 0.15f));
    let _e395 = (*uv_2);
    let _e397 = o[1u];
    let _e400 = l_2;
    let _e401 = textureSampleLevel(T_blurT, sLin, (_e395 + vec2<f32>(0f, _e397)), _e400);
    let _e403 = z;
    let _e404 = u;
    let _e407 = s;
    s = (_e407 + (clamp(_e401.xyz, _e403, _e404) * 0.15f));
    let _e409 = (*uv_2);
    let _e411 = o[1u];
    let _e414 = l_2;
    let _e415 = textureSampleLevel(T_blurT, sLin, (_e409 - vec2<f32>(0f, _e411)), _e414);
    let _e417 = z;
    let _e418 = u;
    let _e421 = s;
    s = (_e421 + (clamp(_e415.xyz, _e417, _e418) * 0.15f));
    let _e423 = s;
    return _e423;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_22: vec3<f32>;
    var param_23: f32;

    let _e345 = (*rgb_1);
    y_1 = dot(clamp(_e345, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e348 = (*rgb_1);
    param_22 = _e348;
    let _e349 = (*skinRange_1);
    param_23 = _e349;
    let _e350 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_22), (&param_23));
    let _e351 = y_1;
    let _e354 = y_1;
    return ((_e350 * smoothstep(0.07f, 0.2f, _e351)) * (1f - smoothstep(0.93f, 1f, _e354)));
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
    var phi_1024_: bool;

    let _e368 = unnamed_1.B_P[12i];
    let _e370 = (abs(_e368) > 0.001f);
    phi_1024_ = _e370;
    if _e370 {
        let _e371 = (*skinGain);
        let _e373 = (*skinReg);
        phi_1024_ = ((_e371 > 0f) || (_e373 > 0.5f));
    }
    let _e377 = phi_1024_;
    if !(_e377) {
        let _e379 = (*c_3);
        return _e379;
    }
    let _e382 = unnamed_1.B_P[13i];
    rng = _e382;
    let _e383 = (*c_3);
    param_24 = _e383;
    let _e384 = rng;
    param_25 = _e384;
    let _e385 = skinMask_u0028_vf3_u003b_f1_u003b((&param_24), (&param_25));
    sk = _e385;
    let _e386 = (*skinReg);
    if (_e386 > 0.5f) {
        let _e388 = (*regMask);
        let _e390 = sk;
        sk = (_e390 * smoothstep(0.08f, 0.55f, _e388));
    } else {
        let _e392 = (*skinGain);
        let _e393 = sk;
        sk = (_e393 * _e392);
    }
    let _e395 = sk;
    let _e397 = (*skinReg);
    if ((_e395 > 0f) && (_e397 < 0.5f)) {
        let _e401 = (*size_1)[0u];
        let _e403 = (*size_1)[1u];
        lod_3 = clamp(log2((max(_e401, _e403) * 0.008f)), 2f, 8f);
        let _e408 = (*uv_3);
        param_26 = _e408;
        let _e409 = lod_3;
        param_27 = _e409;
        let _e410 = (*size_1);
        param_28 = _e410;
        let _e411 = (*blurScale_1);
        param_29 = _e411;
        let _e412 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_26), (&param_27), (&param_28), (&param_29));
        param_30 = _e412;
        let _e413 = rng;
        param_31 = _e413;
        let _e414 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_30), (&param_31));
        let _e416 = sk;
        sk = (_e416 * smoothstep(0.03f, 0.4f, _e414));
    }
    let _e418 = sk;
    if (_e418 > 0f) {
        let _e420 = (*c_3);
        yy = dot(_e420, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e422 = (*c_3);
        I = dot(_e422, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e424 = (*c_3);
        Q = dot(_e424, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e428 = unnamed_1.B_P[12i];
        let _e431 = sk;
        ang = ((-(_e428) * 0.32f) * _e431);
        let _e433 = ang;
        ca = cos(_e433);
        let _e435 = ang;
        sa = sin(_e435);
        let _e437 = I;
        let _e438 = ca;
        let _e440 = Q;
        let _e441 = sa;
        I2_ = ((_e437 * _e438) - (_e440 * _e441));
        let _e444 = I;
        let _e445 = sa;
        let _e447 = Q;
        let _e448 = ca;
        Q2_ = ((_e444 * _e445) + (_e447 * _e448));
        let _e451 = yy;
        let _e452 = I2_;
        let _e455 = Q2_;
        let _e458 = yy;
        let _e459 = I2_;
        let _e462 = Q2_;
        let _e465 = yy;
        let _e466 = I2_;
        let _e469 = Q2_;
        (*c_3) = max(vec3<f32>(((_e451 + (0.956f * _e452)) + (0.621f * _e455)), ((_e458 - (0.272f * _e459)) - (0.647f * _e462)), ((_e465 - (1.106f * _e466)) + (1.703f * _e469))), vec3<f32>(0f, 0f, 0f));
    }
    let _e474 = (*c_3);
    return _e474;
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_4: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_32: f32;

    let _e347 = unnamed_1.B_P[14i];
    let _e348 = (*imgBlack);
    fd = (_e347 * clamp((1f - (_e348 / 0.14f)), 0.3f, 1f));
    let _e355 = unnamed_1.B_P[74i];
    param_32 = (_e355 / 360f);
    let _e357 = hue2rgb_u0028_f1_u003b((&param_32));
    let _e361 = unnamed_1.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e357 * 1.15f), vec3((clamp(_e361, 0f, 1f) * 0.8f)));
    let _e366 = (*c_4);
    let _e367 = fd;
    let _e371 = fd;
    let _e373 = (*c_4);
    let _e379 = fog;
    return ((_e366 * (1f - (_e367 * 0.04f))) + ((pow(clamp((vec3(1f) - _e373), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e371 * 0.17f)) * _e379));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_5: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e343 = (*a_3);
    let _e344 = (*b_2);
    let _e345 = (*c_5);
    return select(_e343, _e344, _e345);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e342 = (*a_4);
    let _e343 = (*b_3);
    return (_e342 >= _e343);
}

fn toSrgb22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e341 = (*c_6);
    return pow(max(_e341, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e347 = (*x_3)[0u];
    let _e349 = (*x_3)[1u];
    let _e351 = (*x_3)[2u];
    m_1 = max(_e347, max(_e349, _e351));
    let _e354 = m_1;
    let _e355 = (*knee);
    if (_e354 <= _e355) {
        let _e357 = (*x_3);
        return _e357;
    }
    let _e358 = (*knee);
    a_5 = max((1f - _e358), 0.001f);
    let _e361 = (*knee);
    let _e362 = a_5;
    let _e363 = m_1;
    let _e364 = (*knee);
    let _e366 = a_5;
    m2_ = (_e361 + (_e362 * tanh(((_e363 - _e364) / _e366))));
    let _e371 = (*x_3);
    let _e372 = m2_;
    let _e373 = m_1;
    y_2 = (_e371 * (_e372 / _e373));
    let _e376 = y_2;
    let _e377 = m2_;
    let _e379 = m_1;
    return mix(_e376, vec3(_e377), vec3(smoothstep(1f, 2.2f, _e379)));
}

fn toLin22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e341 = (*c_7);
    return pow(max(_e341, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn l2s1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e342 = (*v_2);
    if (_e342 <= 0.0031308f) {
        let _e344 = (*v_2);
        local_2 = (_e344 * 12.92f);
    } else {
        let _e346 = (*v_2);
        local_2 = ((1.055f * pow(_e346, 0.41666666f)) - 0.055f);
    }
    let _e350 = local_2;
    return _e350;
}

fn l2s_u0028_vf3_u003b(v_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;

    let _e345 = (*v_3)[0u];
    param_33 = max(_e345, 0f);
    let _e347 = l2s1_u0028_f1_u003b((&param_33));
    let _e349 = (*v_3)[1u];
    param_34 = max(_e349, 0f);
    let _e351 = l2s1_u0028_f1_u003b((&param_34));
    let _e353 = (*v_3)[2u];
    param_35 = max(_e353, 0f);
    let _e355 = l2s1_u0028_f1_u003b((&param_35));
    return vec3<f32>(_e347, _e351, _e355);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_6: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e342 = (*a_6);
    let _e343 = (*b_4);
    return (_e342 <= _e343);
}

fn s2l_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_36: vec3<f32>;
    var param_37: vec3<f32>;
    var param_38: vec3<f32>;
    var param_39: vec3<f32>;
    var param_40: vec3<bool>;

    let _e348 = (*c_8);
    lo = (_e348 / vec3(12.92f));
    let _e351 = (*c_8);
    hi = pow(((max(_e351, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e358 = (*c_8);
    param_36 = _e358;
    param_37 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e359 = c_le_u0028_vf3_u003b_vf3_u003b((&param_36), (&param_37));
    let _e360 = hi;
    param_38 = _e360;
    let _e361 = lo;
    param_39 = _e361;
    param_40 = _e359;
    let _e362 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_38), (&param_39), (&param_40));
    return _e362;
}

fn srcFix_u0028_vf4_u003b(c_9: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_7: vec3<f32>;
    var l_3: vec3<f32>;
    var s_1: vec3<f32>;

    let _e346 = unnamed.FULL[2u];
    if (_e346 == 0u) {
        let _e348 = (*c_9);
        return _e348;
    }
    let _e349 = (*c_9);
    a_7 = abs(_e349.xyz);
    let _e352 = (*c_9);
    let _e355 = a_7;
    let _e361 = a_7;
    let _e364 = a_7;
    l_3 = (sign(_e352.xyz) * select(pow(((_e355 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e361 / vec3(12.92f)), (_e364 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e368 = l_3;
    let _e370 = l_3;
    let _e372 = l_3;
    s_1 = vec3<f32>(dot(_e368, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e370, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e372, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e375 = s_1;
    a_7 = abs(_e375);
    let _e377 = s_1;
    let _e379 = a_7;
    let _e384 = a_7;
    let _e386 = a_7;
    let _e389 = (sign(_e377) * select(((pow(_e379, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e384 * 12.92f), (_e386 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e391 = (*c_9)[3u];
    return vec4<f32>(_e389.x, _e389.y, _e389.z, _e391);
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st: ptr<function, i32>, T: ptr<function, f32>, pt: ptr<function, bool>) -> vec3<f32> {
    var m_2: vec3<f32>;

    m_2 = vec3<f32>(1f, 1f, 1f);
    let _e344 = (*st);
    if (_e344 == 2i) {
        m_2 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e346 = (*st);
        if (_e346 == 3i) {
            m_2 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e348 = (*st);
            if (_e348 == 4i) {
                m_2 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e350 = (*st);
                if (_e350 == 5i) {
                    m_2 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e352 = (*st);
                    if (_e352 == 6i) {
                        m_2 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e354 = (*st);
                        if (_e354 == 7i) {
                            m_2 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e356 = (*st);
                            if (_e356 == 9i) {
                                let _e358 = (*pt);
                                m_2 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e358));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e361 = m_2;
    let _e362 = (*T);
    return (_e361 * _e362);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_41: i32;
    var param_42: f32;
    var param_43: bool;
    var scx: f32;
    var scy: f32;
    var local_3: f32;
    var phi_378_: bool;
    var phi_448_: bool;

    let _e352 = (*enabled);
    phi_378_ = _e352;
    if _e352 {
        let _e355 = unnamed_1.B_P[80i];
        phi_378_ = (_e355 > 0.5f);
    }
    let _e358 = phi_378_;
    g.on = _e358;
    g.st = 0i;
    g.T = 0f;
    g.cen = vec2<f32>(0f, 0f);
    g.hp = vec2<f32>(0f, 0f);
    g.sc = 1f;
    let _e365 = (*outSize);
    g.cv = _e365;
    let _e368 = g.on;
    if !(_e368) {
        let _e370 = g;
        return _e370;
    }
    let _e373 = unnamed_1.B_P[82i];
    eq = (_e373 > 0.5f);
    let _e377 = unnamed_1.B_P[80i];
    g.st = i32((_e377 + 0.5f));
    let _e382 = (*outSize)[0u];
    let _e384 = (*outSize)[1u];
    let _e388 = unnamed_1.B_P[81i];
    g.T = (min(_e382, _e384) * (0.012f + (0.2f * _e388)));
    let _e394 = (*outSize)[1u];
    let _e396 = (*outSize)[0u];
    let _e399 = g.st;
    param_41 = _e399;
    let _e401 = g.T;
    param_42 = _e401;
    param_43 = (_e394 > _e396);
    let _e402 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_41), (&param_42), (&param_43));
    mg = _e402;
    let _e403 = eq;
    if _e403 {
        let _e404 = (*canvasSize);
        g.cv = _e404;
        let _e407 = (*canvasSize)[0u];
        let _e408 = (_e407 < 0.5f);
        phi_448_ = _e408;
        if !(_e408) {
            let _e411 = (*canvasSize)[1u];
            phi_448_ = (_e411 < 0.5f);
        }
        let _e414 = phi_448_;
        if _e414 {
            let _e416 = (*outSize)[0u];
            let _e418 = mg[0u];
            let _e422 = (*outSize)[1u];
            let _e424 = mg[1u];
            let _e427 = mg[2u];
            g.cv = floor((vec2<f32>((_e416 + (2f * _e418)), ((_e422 + _e424) + _e427)) + vec2(0.5f)));
        }
    }
    let _e435 = (*outSize)[0u];
    let _e437 = mg[0u];
    let _e441 = (*outSize)[0u];
    scx = ((_e435 - (2f * _e437)) / _e441);
    let _e444 = (*outSize)[1u];
    let _e446 = mg[1u];
    let _e449 = mg[2u];
    let _e452 = (*outSize)[1u];
    scy = (((_e444 - _e446) - _e449) / _e452);
    let _e454 = eq;
    if _e454 {
        local_3 = 1f;
    } else {
        let _e455 = scx;
        let _e456 = scy;
        local_3 = max(min(_e455, _e456), 0.05f);
    }
    let _e459 = local_3;
    g.sc = _e459;
    let _e462 = mg[2u];
    let _e464 = mg[1u];
    g.cen = vec2<f32>(0f, ((_e462 - _e464) * 0.5f));
    let _e469 = (*outSize);
    let _e472 = g.sc;
    g.hp = ((_e469 * 0.5f) * _e472);
    let _e475 = g;
    return _e475;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_1: vec2<f32>;
    var fg: FrameGeo;
    var param_44: vec2<f32>;
    var param_45: vec2<f32>;
    var param_46: bool;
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
    var local_4: vec3<f32>;
    var param_47: vec3<f32>;
    var param_48: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_49: vec4<f32>;
    var base: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var org: vec3<f32>;
    var c_10: vec3<f32>;
    var t: vec2<f32>;
    var bl: vec3<f32>;
    var param_50: vec4<f32>;
    var param_51: vec4<f32>;
    var param_52: vec4<f32>;
    var param_53: vec4<f32>;
    var lod_4: f32;
    var bl_1: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var lunaH: f32;
    var q_2: vec2<f32>;
    var d_1: f32;
    var b0_: vec3<f32>;
    var back: vec3<f32>;
    var y0_: f32;
    var isSky: f32;
    var S: vec3<f32>;
    var ring0_: f32;
    var a0_: f32;
    var stay: f32;
    var e_2: f32;
    var glow: vec3<f32>;
    var local_5: f32;
    var shine: f32;
    var param_54: vec3<f32>;
    var param_55: vec3<f32>;
    var param_56: vec3<f32>;
    var param_57: vec3<f32>;
    var ring: f32;
    var gap: f32;
    var t_1: f32;
    var low: f32;
    var a_8: f32;
    var m_3: vec3<f32>;
    var y1_: f32;
    var local_6: f32;
    var edge: f32;
    var far: f32;
    var l0_: vec3<f32>;
    var param_58: vec3<f32>;
    var g_1: vec3<f32>;
    var u_1: vec3<f32>;
    var v_4: vec3<f32>;
    var param_59: vec3<f32>;
    var param_60: vec3<f32>;
    var w_1: f32;
    var local_7: f32;
    var x_4: f32;
    var g_2: vec3<f32>;
    var l0_1: vec3<f32>;
    var param_61: vec3<f32>;
    var param_62: vec3<f32>;
    var param_63: vec3<f32>;
    var param_64: vec3<f32>;
    var param_65: vec3<f32>;
    var withLut: bool;
    var riskX: f32;
    var lin: vec3<f32>;
    var param_66: vec3<f32>;
    var risk: f32;
    var param_67: vec3<f32>;
    var param_68: f32;
    var param_69: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm: f32;
    var hm: f32;
    var pv: f32;
    var cc_1: vec3<f32>;
    var tt: vec3<f32>;
    var param_70: vec3<f32>;
    var param_71: vec3<f32>;
    var param_72: vec3<f32>;
    var param_73: vec3<f32>;
    var param_74: vec3<bool>;
    var ss: vec3<f32>;
    var sc: vec3<f32>;
    var param_75: vec3<f32>;
    var param_76: vec3<f32>;
    var param_77: vec3<f32>;
    var param_78: vec3<f32>;
    var param_79: vec3<bool>;
    var w_2: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_80: vec3<f32>;
    var param_81: f32;
    var g0_: f32;
    var satM: f32;
    var k: f32;
    var dk: f32;
    var param_82: vec3<f32>;
    var param_83: vec2<f32>;
    var param_84: f32;
    var param_85: vec2<f32>;
    var param_86: f32;
    var param_87: f32;
    var param_88: f32;
    var hsv: vec3<f32>;
    var param_89: vec3<f32>;
    var sw_1: f32;
    var d_2: vec3<f32>;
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
    var param_110: f32;
    var param_111: f32;
    var param_112: f32;
    var param_113: f32;
    var param_114: f32;
    var param_115: f32;
    var param_116: f32;
    var param_117: f32;
    var param_118: f32;
    var param_119: f32;
    var param_120: f32;
    var param_121: f32;
    var param_122: f32;
    var param_123: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var param_127: f32;
    var param_128: f32;
    var param_129: f32;
    var param_130: vec3<f32>;
    var q_3: vec3<f32>;
    var lc: vec3<f32>;
    var o_1: vec3<f32>;
    var yo: f32;
    var cc_2: vec3<f32>;
    var co: vec3<f32>;
    var n: f32;
    var u_2: vec3<f32>;
    var pf: f32;
    var po: f32;
    var param_131: vec3<f32>;
    var param_132: f32;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_133: f32;
    var hc3_: vec3<f32>;
    var param_134: f32;
    var mc3_: vec3<f32>;
    var param_135: f32;
    var ct: vec3<f32>;
    var lo_1: f32;
    var lc_1: f32;
    var cn3_: vec3<f32>;
    var co_1: f32;
    var cn: f32;
    var lq_1: f32;
    var budget: f32;
    var allow: f32;
    var xq: f32;
    var yq: f32;
    var local_8: f32;
    var q_4: vec3<f32>;
    var param_136: f32;
    var param_137: i32;
    var param_138: f32;
    var param_139: i32;
    var param_140: f32;
    var r_1: f32;
    var co_2: vec3<f32>;
    var cf: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_141: vec2<f32>;
    var param_142: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;
    var ampL: f32;
    var param_147: f32;
    var param_148: f32;
    var param_149: f32;
    var param_150: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_1776_: bool;
    var phi_1883_: bool;
    var phi_1889_: bool;
    var phi_1895_: bool;
    var phi_1912_: bool;
    var phi_1922_: bool;
    var phi_1932_: bool;
    var phi_1942_: bool;
    var phi_2626_: bool;
    var phi_3580_: bool;
    var phi_3587_: bool;

    let _e580 = gl_GlobalInvocationID_1;
    let _e583 = unnamed.TILE;
    gid = (_e580.xy + _e583.xy);
    let _e588 = unnamed_4.B_X.outW;
    let _e591 = unnamed_4.B_X.outH;
    outSize_1 = vec2<f32>(_e588, _e591);
    let _e595 = unnamed_4.B_X.canvasW;
    let _e598 = unnamed_4.B_X.canvasH;
    let _e600 = outSize_1;
    param_44 = _e600;
    param_45 = vec2<f32>(_e595, _e598);
    param_46 = false;
    let _e601 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_44), (&param_45), (&param_46));
    fg = _e601;
    let _e603 = fg.cv;
    cvSize = _e603;
    let _e605 = gid[0u];
    let _e608 = cvSize[0u];
    let _e609 = (f32(_e605) >= _e608);
    phi_1776_ = _e609;
    if !(_e609) {
        let _e612 = gid[1u];
        let _e615 = cvSize[1u];
        phi_1776_ = (f32(_e612) >= _e615);
    }
    let _e618 = phi_1776_;
    if _e618 {
        return;
    }
    let _e619 = textureDimensions(T_src, 0i);
    let _e624 = textureDimensions(T_src, 0i);
    size_2 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e619).x)), f32(bitcast<u32>(vec2<i32>(_e624).y)));
    let _e631 = gid[0u];
    let _e635 = cvSize[0u];
    let _e639 = cvSize[1u];
    let _e642 = gid[1u];
    dO = vec2<f32>(((f32(_e631) + 0.5f) - (0.5f * _e635)), (((0.5f * _e639) - f32(_e642)) - 0.5f));
    let _e647 = dO;
    dU = _e647;
    let _e649 = dU[0u];
    let _e651 = dU[1u];
    dP = vec2<f32>(_e649, -(_e651));
    let _e654 = dP;
    let _e657 = unnamed_4.B_X.offX;
    let _e660 = unnamed_4.B_X.offY;
    dd = (_e654 + vec2<f32>(_e657, _e660));
    let _e663 = size_2;
    let _e667 = unnamed_4.B_X.m0_;
    let _e669 = dd[0u];
    let _e673 = unnamed_4.B_X.m1_;
    let _e675 = dd[1u];
    let _e680 = unnamed_4.B_X.m2_;
    let _e682 = dd[0u];
    let _e686 = unnamed_4.B_X.m3_;
    let _e688 = dd[1u];
    sp = ((_e663 * 0.5f) + vec2<f32>(((_e667 * _e669) + (_e673 * _e675)), ((_e680 * _e682) + (_e686 * _e688))));
    let _e693 = sp;
    let _e694 = size_2;
    uv_4 = (_e693 / _e694);
    let _e696 = dP;
    let _e697 = outSize_1;
    fuv = ((_e696 / _e697) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e702 = fuv[0u];
    let _e703 = (_e702 >= 0f);
    phi_1883_ = _e703;
    if _e703 {
        let _e705 = fuv[0u];
        phi_1883_ = (_e705 <= 1f);
    }
    let _e708 = phi_1883_;
    phi_1889_ = _e708;
    if _e708 {
        let _e710 = fuv[1u];
        phi_1889_ = (_e710 >= 0f);
    }
    let _e713 = phi_1889_;
    phi_1895_ = _e713;
    if _e713 {
        let _e715 = fuv[1u];
        phi_1895_ = (_e715 <= 1f);
    }
    let _e718 = phi_1895_;
    inCrop = _e718;
    let _e719 = size_2;
    ep = (vec2(1.5f) / _e719);
    let _e722 = inCrop;
    let _e723 = !(_e722);
    phi_1912_ = _e723;
    if !(_e723) {
        let _e726 = uv_4[0u];
        let _e728 = ep[0u];
        phi_1912_ = (_e726 < -(_e728));
    }
    let _e732 = phi_1912_;
    phi_1922_ = _e732;
    if !(_e732) {
        let _e735 = uv_4[1u];
        let _e737 = ep[1u];
        phi_1922_ = (_e735 < -(_e737));
    }
    let _e741 = phi_1922_;
    phi_1932_ = _e741;
    if !(_e741) {
        let _e744 = uv_4[0u];
        let _e746 = ep[0u];
        phi_1932_ = (_e744 > (1f + _e746));
    }
    let _e750 = phi_1932_;
    phi_1942_ = _e750;
    if !(_e750) {
        let _e753 = uv_4[1u];
        let _e755 = ep[1u];
        phi_1942_ = (_e753 > (1f + _e755));
    }
    let _e759 = phi_1942_;
    if _e759 {
        bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
        let _e760 = gid;
        let _e763 = unnamed.TILE;
        let _e767 = bgc;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e760) - bitcast<vec2<i32>>(_e763.xy)), _e767);
        return;
    }
    let _e769 = size_2[0u];
    let _e771 = size_2[1u];
    maxdim = max(_e769, _e771);
    let _e773 = uv_4;
    let _e774 = textureSampleLevel(T_src, sLin, _e773, 0f);
    param_49 = _e774;
    let _e775 = srcFix_u0028_vf4_u003b((&param_49));
    wide0_ = _e775.xyz;
    let _e777 = wide0_;
    base = clamp(_e777, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e781 = unnamed_4.B_X.r4_;
    if (_e781 > 0.5f) {
        let _e783 = wide0_;
        let _e784 = base;
        let _e788 = wide0_[0u];
        let _e790 = wide0_[1u];
        let _e792 = wide0_[2u];
        wide = (clamp((_e783 - _e784), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e788, min(_e790, _e792)))));
    }
    pmV = 0f;
    let _e798 = base;
    org = _e798;
    let _e799 = base;
    c_10 = _e799;
    let _e802 = unnamed_1.B_P[6i];
    if (_e802 > 0f) {
        let _e805 = outSize_1[0u];
        let _e807 = outSize_1[1u];
        let _e811 = unnamed_4.B_X.grainScale;
        let _e817 = unnamed_4.B_X.grainScale;
        let _e818 = size_2;
        t = (vec2(max(1f, ((max(_e805, _e807) * _e811) / 1600f))) / (_e818 * _e817));
        let _e822 = uv_4;
        let _e824 = t[0u];
        let _e827 = textureSampleLevel(T_src, sLin, (_e822 + vec2<f32>(_e824, 0f)), 0f);
        param_50 = _e827;
        let _e828 = srcFix_u0028_vf4_u003b((&param_50));
        let _e831 = uv_4;
        let _e833 = t[0u];
        let _e836 = textureSampleLevel(T_src, sLin, (_e831 - vec2<f32>(_e833, 0f)), 0f);
        param_51 = _e836;
        let _e837 = srcFix_u0028_vf4_u003b((&param_51));
        let _e841 = uv_4;
        let _e843 = t[1u];
        let _e846 = textureSampleLevel(T_src, sLin, (_e841 + vec2<f32>(0f, _e843)), 0f);
        param_52 = _e846;
        let _e847 = srcFix_u0028_vf4_u003b((&param_52));
        let _e851 = uv_4;
        let _e853 = t[1u];
        let _e856 = textureSampleLevel(T_src, sLin, (_e851 - vec2<f32>(0f, _e853)), 0f);
        param_53 = _e856;
        let _e857 = srcFix_u0028_vf4_u003b((&param_53));
        bl = ((((clamp(_e828.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e837.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e847.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e857.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e862 = c_10;
        let _e863 = bl;
        let _e867 = unnamed_1.B_P[6i];
        let _e870 = c_10;
        c_10 = (_e870 + (((_e862 - _e863) * _e867) * 2f));
    }
    let _e874 = unnamed_1.B_P[7i];
    if (abs(_e874) > 0.001f) {
        let _e877 = maxdim;
        lod_4 = clamp(log2((_e877 / 120f)), 2f, 9f);
        let _e881 = uv_4;
        let _e882 = lod_4;
        let _e885 = unnamed_4.B_X.blurScale;
        let _e888 = textureSampleLevel(T_blurT, sLin, _e881, max((_e882 - _e885), 0f));
        bl_1 = clamp(_e888.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e891 = c_10;
        lb = dot(_e891, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e893 = bl_1;
        lbl = dot(_e893, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e895 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e895, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e903 = lb;
        let _e904 = lbl;
        let _e908 = unnamed_1.B_P[7i];
        let _e911 = mm;
        let _e913 = c_10;
        c_10 = (_e913 + vec3(((((_e903 - _e904) * _e908) * 1.6f) * _e911)));
    }
    lunaH = 0f;
    let _e918 = unnamed_4.B_X.mnR;
    if (_e918 > 0f) {
        let _e920 = sp;
        let _e923 = unnamed_4.B_X.mnX;
        let _e926 = unnamed_4.B_X.mnY;
        let _e928 = size_2;
        let _e933 = unnamed_4.B_X.mnR;
        let _e934 = maxdim;
        q_2 = ((_e920 - (vec2<f32>(_e923, _e926) * _e928)) / vec2((_e933 * _e934)));
        let _e938 = q_2;
        d_1 = length(_e938);
        let _e940 = wide0_;
        b0_ = clamp(_e940, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        back = vec3<f32>(0f, 0f, 0f);
        let _e942 = b0_;
        y0_ = dot(_e942, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        isSky = 1f;
        let _e944 = d_1;
        let _e947 = unnamed_4.B_X.mnZone;
        if (_e944 < _e947) {
            let _e951 = unnamed_4.B_X.mnA0_;
            let _e954 = unnamed_4.B_X.mnA1_;
            let _e957 = unnamed_4.B_X.mnA2_;
            let _e961 = unnamed_4.B_X.mnB0_;
            let _e964 = unnamed_4.B_X.mnB1_;
            let _e967 = unnamed_4.B_X.mnB2_;
            let _e970 = q_2[0u];
            let _e975 = unnamed_4.B_X.mnC0_;
            let _e978 = unnamed_4.B_X.mnC1_;
            let _e981 = unnamed_4.B_X.mnC2_;
            let _e984 = q_2[1u];
            let _e989 = unnamed_4.B_X.mnD0_;
            let _e992 = unnamed_4.B_X.mnD1_;
            let _e995 = unnamed_4.B_X.mnD2_;
            let _e998 = q_2[0u];
            let _e1000 = q_2[0u];
            let _e1003 = q_2[1u];
            let _e1005 = q_2[1u];
            let _e1012 = unnamed_4.B_X.mnE0_;
            let _e1015 = unnamed_4.B_X.mnE1_;
            let _e1018 = unnamed_4.B_X.mnE2_;
            let _e1021 = q_2[0u];
            let _e1024 = q_2[1u];
            S = clamp(((((vec3<f32>(_e951, _e954, _e957) + (vec3<f32>(_e961, _e964, _e967) * _e970)) + (vec3<f32>(_e975, _e978, _e981) * _e984)) + (vec3<f32>(_e989, _e992, _e995) * ((_e998 * _e1000) - (_e1003 * _e1005)))) + (vec3<f32>(_e1012, _e1015, _e1018) * ((2f * _e1021) * _e1024))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1029 = S;
            ring0_ = dot(_e1029, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1033 = unnamed_4.B_X.mnT;
            let _e1036 = unnamed_4.B_X.mnLow;
            let _e1039 = unnamed_4.B_X.mnMid;
            let _e1043 = unnamed_4.B_X.mnK;
            let _e1046 = ring0_;
            let _e1050 = unnamed_4.B_X.mnLow;
            let _e1051 = ring0_;
            a0_ = clamp((((_e1033 * pow((_e1036 / _e1039), _e1043)) - _e1046) / max((_e1050 - _e1051), 0.001f)), 0.12f, 1f);
            let _e1056 = a0_;
            let _e1060 = unnamed_4.B_X.mnOut;
            stay = (1f - ((1f - _e1056) * _e1060));
            let _e1063 = d_1;
            e_2 = (_e1063 - 1.15f);
            let _e1067 = unnamed_4.B_X.mnGR;
            let _e1070 = unnamed_4.B_X.mnGG;
            let _e1073 = unnamed_4.B_X.mnGB;
            let _e1077 = unnamed_4.B_X.mnG0_;
            let _e1078 = e_2;
            if (_e1078 > 0f) {
                let _e1080 = e_2;
                let _e1083 = unnamed_4.B_X.mnG1_;
                let _e1084 = e_2;
                let _e1087 = unnamed_4.B_X.mnG2_;
                local_5 = (_e1080 * (_e1083 + (_e1084 * _e1087)));
            } else {
                let _e1091 = e_2;
                let _e1095 = unnamed_4.B_X.mnG1_;
                local_5 = (max(_e1091, -0.3f) * max(_e1095, -1.2f));
            }
            let _e1098 = local_5;
            glow = (vec3<f32>(_e1067, _e1070, _e1073) * exp((_e1077 + _e1098)));
            let _e1102 = ring0_;
            shine = _e1102;
            let _e1105 = unnamed_4.B_X.mnGG;
            let _e1107 = d_1;
            if ((_e1105 > 0f) && (_e1107 > 0.75f)) {
                let _e1110 = S;
                param_54 = _e1110;
                let _e1111 = s2l_u0028_vf3_u003b((&param_54));
                let _e1112 = glow;
                param_55 = (_e1111 + _e1112);
                let _e1114 = l2s_u0028_vf3_u003b((&param_55));
                shine = dot(_e1114, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
                let _e1116 = S;
                param_56 = _e1116;
                let _e1117 = s2l_u0028_vf3_u003b((&param_56));
                let _e1118 = glow;
                let _e1119 = stay;
                let _e1120 = d_1;
                param_57 = (_e1117 + (_e1118 * (_e1119 * smoothstep(0.75f, 0.9f, _e1120))));
                let _e1125 = l2s_u0028_vf3_u003b((&param_57));
                S = _e1125;
            }
            let _e1126 = S;
            back = _e1126;
            let _e1127 = S;
            ring = dot(_e1127, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1131 = unnamed_4.B_X.mnLow;
            let _e1132 = ring;
            gap = max((_e1131 - _e1132), 0.001f);
            let _e1135 = y0_;
            let _e1136 = ring;
            let _e1139 = gap;
            t_1 = (max((_e1135 - _e1136), 0f) / _e1139);
            let _e1143 = unnamed_4.B_X.mnT;
            let _e1146 = unnamed_4.B_X.mnLow;
            let _e1149 = unnamed_4.B_X.mnMid;
            let _e1153 = unnamed_4.B_X.mnK;
            let _e1156 = ring;
            let _e1157 = gap;
            low = max((_e1143 * pow((_e1146 / _e1149), _e1153)), (_e1156 + (0.08f * _e1157)));
            let _e1161 = low;
            let _e1162 = ring;
            let _e1164 = gap;
            a_8 = ((((_e1161 - _e1162) / _e1164) - 0.03f) / 0.97f);
            let _e1168 = b0_;
            m_3 = _e1168;
            let _e1169 = y0_;
            let _e1170 = ring;
            if (_e1169 > (_e1170 + 0.00001f)) {
                let _e1173 = y0_;
                let _e1176 = unnamed_4.B_X.mnLow;
                if (_e1173 > _e1176) {
                    let _e1180 = unnamed_4.B_X.mnT;
                    let _e1181 = y0_;
                    let _e1184 = unnamed_4.B_X.mnMid;
                    let _e1188 = unnamed_4.B_X.mnK;
                    let _e1191 = low;
                    local_6 = max((_e1180 * pow((_e1181 / _e1184), _e1188)), _e1191);
                } else {
                    let _e1193 = ring;
                    let _e1194 = gap;
                    let _e1195 = a_8;
                    let _e1196 = t_1;
                    let _e1198 = a_8;
                    let _e1201 = t_1;
                    local_6 = (_e1193 + (_e1194 * ((_e1195 * _e1196) + (((1f - _e1198) * 0.03f) * (1f - exp((-(_e1201) / 0.03f)))))));
                }
                let _e1210 = local_6;
                y1_ = _e1210;
                let _e1211 = b0_;
                let _e1212 = y1_;
                let _e1213 = y0_;
                m_3 = (_e1211 * (_e1212 / _e1213));
                let _e1218 = unnamed_4.B_X.mnHalo;
                edge = select(0.97f, 0.85f, (_e1218 > 0f));
                let _e1221 = S;
                let _e1222 = b0_;
                let _e1223 = S;
                let _e1225 = y1_;
                let _e1226 = ring;
                let _e1228 = y0_;
                let _e1229 = ring;
                let _e1234 = m_3;
                let _e1236 = y0_;
                let _e1239 = unnamed_4.B_X.mnLow;
                let _e1243 = unnamed_4.B_X.mnMid;
                let _e1246 = unnamed_4.B_X.mnLow;
                let _e1248 = gap;
                let _e1254 = edge;
                let _e1256 = edge;
                let _e1257 = d_1;
                let _e1261 = m_3;
                m_3 = (_e1261 + (((_e1221 + ((_e1222 - _e1223) * ((_e1225 - _e1226) / (_e1228 - _e1229)))) - _e1234) * ((1f - smoothstep(0f, 1f, ((_e1236 - _e1239) / max((_e1243 - _e1246), (0.35f * _e1248))))) * smoothstep((_e1254 - 0.11f), _e1256, _e1257))));
            }
            let _e1263 = d_1;
            let _e1265 = d_1;
            let _e1267 = shine;
            let _e1269 = shine;
            let _e1273 = unnamed_4.B_X.mnLow;
            let _e1274 = shine;
            let _e1279 = y0_;
            far = max(smoothstep(1f, 1.12f, _e1263), (smoothstep(0.82f, 0.9f, _e1265) * (1f - smoothstep((_e1267 + 0.05f), ((_e1269 + 0.08f) + (0.6f * max((_e1273 - _e1274), 0f))), _e1279))));
            let _e1284 = far;
            let _e1285 = (_e1284 > 0f);
            phi_2626_ = _e1285;
            if _e1285 {
                let _e1288 = unnamed_4.B_X.mnGG;
                phi_2626_ = (_e1288 > 0f);
            }
            let _e1291 = phi_2626_;
            if _e1291 {
                let _e1292 = b0_;
                param_58 = _e1292;
                let _e1293 = s2l_u0028_vf3_u003b((&param_58));
                l0_ = max(_e1293, vec3<f32>(0.00001f, 0.00001f, 0.00001f));
                let _e1295 = glow;
                let _e1296 = stay;
                g_1 = (_e1295 * (1f - _e1296));
                let _e1299 = g_1;
                let _e1300 = l0_;
                u_1 = (_e1299 / _e1300);
                let _e1302 = u_1;
                let _e1303 = u_1;
                u_1 = (_e1303 * _e1302);
                let _e1305 = l0_;
                let _e1306 = g_1;
                let _e1307 = u_1;
                let _e1308 = u_1;
                let _e1316 = l0_;
                let _e1317 = S;
                param_59 = _e1317;
                let _e1318 = s2l_u0028_vf3_u003b((&param_59));
                let _e1319 = d_1;
                v_4 = max((_e1305 - (_e1306 / sqrt(sqrt((vec3(1f) + (_e1307 * _e1308)))))), min(_e1316, (_e1318 * (0.95f * (1f - smoothstep(1.15f, 1.6f, _e1319))))));
                let _e1326 = m_3;
                let _e1327 = v_4;
                param_60 = _e1327;
                let _e1328 = l2s_u0028_vf3_u003b((&param_60));
                let _e1329 = far;
                m_3 = mix(_e1326, _e1328, vec3(_e1329));
            }
            let _e1334 = unnamed_4.B_X.mnGG;
            if (_e1334 > 0f) {
                let _e1338 = unnamed_4.B_X.mnZone;
                local_7 = (0.8f * _e1338);
            } else {
                let _e1342 = unnamed_4.B_X.mnZone;
                local_7 = min(1.08f, (0.8f * _e1342));
            }
            let _e1345 = local_7;
            let _e1348 = unnamed_4.B_X.mnZone;
            let _e1349 = d_1;
            let _e1354 = unnamed_1.B_P[50i];
            let _e1361 = unnamed_1.B_P[23i];
            let _e1364 = unnamed_1.B_P[25i];
            w_1 = (((1f - smoothstep(_e1345, _e1348, _e1349)) * (1f - clamp((_e1354 * 8f), 0f, 1f))) * (1f - clamp((_e1361 * _e1364), 0f, 1f)));
            let _e1369 = m_3;
            let _e1370 = b0_;
            let _e1372 = w_1;
            let _e1374 = c_10;
            c_10 = (_e1374 + ((_e1369 - _e1370) * _e1372));
            let _e1376 = w_1;
            let _e1379 = unnamed_4.B_X.mnDim;
            let _e1381 = t_1;
            lunaH = ((_e1376 * _e1379) * min(_e1381, 1f));
            let _e1384 = d_1;
            let _e1386 = y0_;
            let _e1387 = shine;
            let _e1391 = unnamed_4.B_X.mnLow;
            let _e1392 = shine;
            isSky = max(smoothstep(0.93f, 1.03f, _e1384), (1f - clamp(((_e1386 - _e1387) / max((_e1391 - _e1392), 0.02f)), 0f, 1f)));
        }
        let _e1401 = unnamed_4.B_X.mnAdd;
        let _e1403 = d_1;
        if ((_e1401 > 0f) && (_e1403 < 12f)) {
            let _e1406 = q_2;
            let _e1409 = unnamed_4.B_X.mnLitX;
            let _e1412 = unnamed_4.B_X.mnLitY;
            let _e1418 = unnamed_4.B_X.mnLitR;
            let _e1423 = unnamed_4.B_X.mnWide;
            x_4 = (max((length((_e1406 - vec2<f32>(_e1409, _e1412))) - _e1418), 0f) / _e1423);
            let _e1427 = unnamed_4.B_X.mnHR;
            let _e1430 = unnamed_4.B_X.mnHG;
            let _e1433 = unnamed_4.B_X.mnHB;
            let _e1437 = unnamed_4.B_X.mnAdd;
            let _e1438 = x_4;
            let _e1442 = x_4;
            let _e1448 = d_1;
            g_2 = (vec3<f32>(_e1427, _e1430, _e1433) * ((_e1437 * ((0.5f * exp((-1.6f * _e1438))) + (0.5f * exp((-0.45f * _e1442))))) * (1f - smoothstep(7f, 12f, _e1448))));
            let _e1453 = c_10;
            param_61 = clamp(_e1453, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1455 = s2l_u0028_vf3_u003b((&param_61));
            l0_1 = _e1455;
            let _e1456 = l0_1;
            let _e1457 = g_2;
            let _e1458 = isSky;
            let _e1460 = l0_1;
            param_62 = (_e1456 + ((_e1457 * _e1458) * (vec3(1f) - _e1460)));
            let _e1465 = l2s_u0028_vf3_u003b((&param_62));
            let _e1466 = l0_1;
            param_63 = _e1466;
            let _e1467 = l2s_u0028_vf3_u003b((&param_63));
            let _e1469 = c_10;
            c_10 = (_e1469 + (_e1465 - _e1467));
            let _e1471 = back;
            param_64 = _e1471;
            let _e1472 = s2l_u0028_vf3_u003b((&param_64));
            l0_1 = _e1472;
            let _e1473 = l0_1;
            let _e1474 = g_2;
            let _e1475 = l0_1;
            param_65 = (_e1473 + (_e1474 * (vec3(1f) - _e1475)));
            let _e1480 = l2s_u0028_vf3_u003b((&param_65));
            let _e1481 = c_10;
            let _e1484 = d_1;
            let _e1486 = d_1;
            let _e1491 = c_10;
            c_10 = (_e1491 + (max((_e1480 - _e1481), vec3<f32>(0f, 0f, 0f)) * (smoothstep(0.8f, 0.92f, _e1484) * (1f - smoothstep(1.1f, 1.4f, _e1486)))));
        }
    }
    let _e1495 = unnamed_4.B_X.lutAmt;
    withLut = (_e1495 > 0f);
    let _e1499 = unnamed_1.B_P[17i];
    let _e1502 = unnamed_1.B_P[19i];
    let _e1506 = unnamed_1.B_P[29i];
    let _e1510 = unnamed_1.B_P[34i];
    let _e1515 = unnamed_1.B_P[26i];
    let _e1519 = unnamed_1.B_P[28i];
    let _e1524 = unnamed_1.B_P[20i];
    let _e1528 = unnamed_1.B_P[22i];
    let _e1533 = unnamed_1.B_P[23i];
    let _e1537 = unnamed_1.B_P[25i];
    riskX = (((((_e1499 * _e1502) + ((0.5f * _e1506) * _e1510)) + ((0.4f * _e1515) * _e1519)) + ((0.3f * _e1524) * _e1528)) + ((0.25f * _e1533) * _e1537));
    let _e1540 = c_10;
    param_66 = _e1540;
    let _e1541 = toLin22_u0028_vf3_u003b((&param_66));
    lin = _e1541;
    let _e1544 = unnamed_1.B_P[0i];
    let _e1546 = lin;
    lin = (_e1546 * exp2(_e1544));
    let _e1550 = unnamed_1.B_P[8i];
    let _e1554 = lin[0u];
    lin[0u] = (_e1554 * (1f + (_e1550 * 0.3f)));
    let _e1559 = unnamed_1.B_P[8i];
    let _e1563 = lin[2u];
    lin[2u] = (_e1563 * (1f - (_e1559 * 0.3f)));
    let _e1568 = unnamed_1.B_P[9i];
    let _e1572 = lin[1u];
    lin[1u] = (_e1572 * (1f - (_e1568 * 0.15f)));
    let _e1577 = unnamed_1.B_P[9i];
    let _e1581 = lin[0u];
    lin[0u] = (_e1581 * (1f + (_e1577 * 0.05f)));
    let _e1586 = unnamed_1.B_P[9i];
    let _e1590 = lin[2u];
    lin[2u] = (_e1590 * (1f + (_e1586 * 0.05f)));
    let _e1593 = withLut;
    if !(_e1593) {
    }
    let _e1597 = unnamed_1.B_P[0i];
    let _e1600 = withLut;
    let _e1601 = riskX;
    risk = clamp(((0.35f * max(_e1597, 0f)) + select(_e1601, 0f, _e1600)), 0f, 1f);
    let _e1605 = risk;
    if (_e1605 > 0f) {
        let _e1607 = risk;
        let _e1610 = lin;
        param_67 = _e1610;
        param_68 = (1f - (0.45f * _e1607));
        let _e1611 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_67), (&param_68));
        lin = _e1611;
    }
    let _e1612 = lin;
    param_69 = _e1612;
    let _e1613 = toSrgb22_u0028_vf3_u003b((&param_69));
    c_10 = _e1613;
    let _e1616 = unnamed_1.B_P[4i];
    wp = (1f - (_e1616 * 0.2f));
    let _e1621 = unnamed_1.B_P[5i];
    bp = (-(_e1621) * 0.1f);
    let _e1624 = c_10;
    let _e1625 = bp;
    let _e1628 = wp;
    let _e1629 = bp;
    c_10 = ((_e1624 - vec3(_e1625)) / vec3((_e1628 - _e1629)));
    let _e1633 = c_10;
    l_4 = dot(_e1633, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1635 = l_4;
    sm = pow(clamp((1f - _e1635), 0f, 1f), 2f);
    let _e1639 = l_4;
    hm = pow(clamp(_e1639, 0f, 1f), 2f);
    let _e1644 = unnamed_1.B_P[3i];
    let _e1646 = sm;
    let _e1648 = c_10;
    c_10 = (_e1648 + vec3(((_e1644 * 0.3f) * _e1646)));
    let _e1653 = unnamed_1.B_P[2i];
    let _e1655 = hm;
    let _e1657 = c_10;
    c_10 = (_e1657 + vec3(((_e1653 * 0.3f) * _e1655)));
    let _e1660 = c_10;
    c_10 = max(_e1660, vec3<f32>(0f, 0f, 0f));
    let _e1664 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1664, 0.25f, 0.7f), 0.6f);
    let _e1667 = c_10;
    cc_1 = clamp(_e1667, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1669 = cc_1;
    let _e1671 = pv;
    let _e1674 = cc_1;
    let _e1675 = pv;
    let _e1679 = pv;
    let _e1685 = pv;
    let _e1687 = cc_1;
    param_70 = _e1687;
    param_71 = vec3(_e1685);
    let _e1688 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_70), (&param_71));
    param_72 = vec3<f32>(0f, 0f, 0f);
    param_73 = vec3<f32>(1f, 1f, 1f);
    param_74 = _e1688;
    let _e1689 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_72), (&param_73), (&param_74));
    tt = mix(((_e1669 * 0.5f) / vec3(_e1671)), (vec3(0.5f) + (((_e1674 - vec3(_e1675)) * 0.5f) / vec3((1f - _e1679)))), _e1689);
    let _e1691 = tt;
    let _e1692 = tt;
    let _e1694 = tt;
    ss = ((_e1691 * _e1692) * (vec3(3f) - (_e1694 * 2f)));
    let _e1699 = ss;
    let _e1701 = pv;
    let _e1703 = pv;
    let _e1704 = ss;
    let _e1708 = pv;
    let _e1713 = ss;
    param_75 = _e1713;
    param_76 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1714 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_75), (&param_76));
    param_77 = vec3<f32>(0f, 0f, 0f);
    param_78 = vec3<f32>(1f, 1f, 1f);
    param_79 = _e1714;
    let _e1715 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_77), (&param_78), (&param_79));
    sc = mix(((_e1699 * 2f) * _e1701), (vec3(_e1703) + (((_e1704 - vec3(0.5f)) * 2f) * (1f - _e1708))), _e1715);
    let _e1717 = c_10;
    let _e1718 = sc;
    let _e1721 = unnamed_1.B_P[1i];
    c_10 = mix(_e1717, _e1718, vec3(clamp(_e1721, 0f, 1f)));
    let _e1727 = unnamed_1.B_P[1i];
    if (_e1727 < 0f) {
        let _e1729 = c_10;
        let _e1730 = pv;
        let _e1734 = pv;
        let _e1735 = pv;
        w_2 = (vec3(1f) - clamp((abs((_e1729 - vec3(_e1730))) / vec3(max(_e1734, (1f - _e1735)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e1743 = c_10;
        let _e1744 = pv;
        let _e1748 = unnamed_1.B_P[1i];
        let _e1751 = w_2;
        c_10 = mix(_e1743, vec3(_e1744), (_e1751 * (-(_e1748) * 0.5f)));
    }
    let _e1756 = unnamed_1.B_P[15i];
    if (_e1756 > 0f) {
        let _e1760 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e1760, 0.7f)));
        let _e1764 = c_10;
        let _e1765 = kn;
        over = max((_e1764 - vec3(_e1765)), vec3<f32>(0f, 0f, 0f));
        let _e1769 = c_10;
        let _e1770 = over;
        let _e1772 = kn;
        let _e1774 = over;
        let _e1775 = kn;
        c_10 = ((_e1769 - _e1770) + (tanh((_e1774 / vec3((1f - _e1775)))) * (1f - _e1772)));
    }
    let _e1782 = withLut;
    if !(_e1782) {
        let _e1786 = unnamed_1.B_P[14i];
        if (_e1786 > 0f) {
            let _e1788 = c_10;
            param_80 = _e1788;
            let _e1791 = unnamed_4.B_X.imgBlack;
            param_81 = _e1791;
            let _e1792 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_80), (&param_81));
            c_10 = _e1792;
        }
    }
    let _e1793 = c_10;
    g0_ = dot(_e1793, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1796 = c_10[0u];
    let _e1798 = c_10[1u];
    let _e1800 = c_10[2u];
    let _e1804 = c_10[0u];
    let _e1806 = c_10[1u];
    let _e1808 = c_10[2u];
    satM = (max(_e1796, max(_e1798, _e1800)) - min(_e1804, min(_e1806, _e1808)));
    let _e1814 = unnamed_1.B_P[10i];
    let _e1818 = unnamed_1.B_P[11i];
    let _e1819 = satM;
    k = ((1f + _e1814) * (1f + (_e1818 * (1f - clamp((_e1819 * 1.5f), 0f, 1f)))));
    let _e1826 = k;
    dk = (_e1826 - 1f);
    let _e1828 = dk;
    if (_e1828 > 0f) {
        let _e1830 = g0_;
        let _e1834 = g0_;
        let _e1839 = dk;
        dk = (_e1839 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e1830))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e1834)))));
    }
    let _e1841 = dk;
    k = (1f + _e1841);
    let _e1843 = g0_;
    let _e1845 = c_10;
    let _e1846 = k;
    c_10 = max(mix(vec3(_e1843), _e1845, vec3(_e1846)), vec3<f32>(0f, 0f, 0f));
    let _e1850 = withLut;
    if !(_e1850) {
    }
    let _e1852 = c_10;
    param_82 = _e1852;
    let _e1853 = uv_4;
    param_83 = _e1853;
    let _e1856 = unnamed_4.B_X.skinGain;
    param_84 = _e1856;
    let _e1857 = size_2;
    param_85 = _e1857;
    let _e1860 = unnamed_4.B_X.blurScale;
    param_86 = _e1860;
    let _e1863 = unnamed_4.B_X.r2_;
    param_87 = _e1863;
    param_88 = 0f;
    let _e1864 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
    c_10 = _e1864;
    let _e1867 = unnamed_4.B_X.hslAny;
    if (_e1867 > 0.5f) {
        let _e1869 = c_10;
        param_89 = clamp(_e1869, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1871 = rgb2hsv_u0028_vf3_u003b((&param_89));
        hsv = _e1871;
        let _e1873 = hsv[1u];
        sw_1 = smoothstep(0.02f, 0.2f, _e1873);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e1876 = hsv[0u];
        param_90 = _e1876;
        param_91 = 0f;
        let _e1879 = unnamed_1.B_P[90i];
        param_92 = _e1879;
        let _e1882 = unnamed_1.B_P[98i];
        param_93 = _e1882;
        let _e1885 = unnamed_1.B_P[106i];
        param_94 = _e1885;
        let _e1886 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92), (&param_93), (&param_94));
        let _e1887 = d_2;
        d_2 = (_e1887 + _e1886);
        let _e1890 = hsv[0u];
        param_95 = _e1890;
        param_96 = 30f;
        let _e1893 = unnamed_1.B_P[91i];
        param_97 = _e1893;
        let _e1896 = unnamed_1.B_P[99i];
        param_98 = _e1896;
        let _e1899 = unnamed_1.B_P[107i];
        param_99 = _e1899;
        let _e1900 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
        let _e1901 = d_2;
        d_2 = (_e1901 + _e1900);
        let _e1904 = hsv[0u];
        param_100 = _e1904;
        param_101 = 60f;
        let _e1907 = unnamed_1.B_P[92i];
        param_102 = _e1907;
        let _e1910 = unnamed_1.B_P[100i];
        param_103 = _e1910;
        let _e1913 = unnamed_1.B_P[108i];
        param_104 = _e1913;
        let _e1914 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
        let _e1915 = d_2;
        d_2 = (_e1915 + _e1914);
        let _e1918 = hsv[0u];
        param_105 = _e1918;
        param_106 = 120f;
        let _e1921 = unnamed_1.B_P[93i];
        param_107 = _e1921;
        let _e1924 = unnamed_1.B_P[101i];
        param_108 = _e1924;
        let _e1927 = unnamed_1.B_P[109i];
        param_109 = _e1927;
        let _e1928 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
        let _e1929 = d_2;
        d_2 = (_e1929 + _e1928);
        let _e1932 = hsv[0u];
        param_110 = _e1932;
        param_111 = 180f;
        let _e1935 = unnamed_1.B_P[94i];
        param_112 = _e1935;
        let _e1938 = unnamed_1.B_P[102i];
        param_113 = _e1938;
        let _e1941 = unnamed_1.B_P[110i];
        param_114 = _e1941;
        let _e1942 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
        let _e1943 = d_2;
        d_2 = (_e1943 + _e1942);
        let _e1946 = hsv[0u];
        param_115 = _e1946;
        param_116 = 240f;
        let _e1949 = unnamed_1.B_P[95i];
        param_117 = _e1949;
        let _e1952 = unnamed_1.B_P[103i];
        param_118 = _e1952;
        let _e1955 = unnamed_1.B_P[111i];
        param_119 = _e1955;
        let _e1956 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
        let _e1957 = d_2;
        d_2 = (_e1957 + _e1956);
        let _e1960 = hsv[0u];
        param_120 = _e1960;
        param_121 = 280f;
        let _e1963 = unnamed_1.B_P[96i];
        param_122 = _e1963;
        let _e1966 = unnamed_1.B_P[104i];
        param_123 = _e1966;
        let _e1969 = unnamed_1.B_P[112i];
        param_124 = _e1969;
        let _e1970 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_120), (&param_121), (&param_122), (&param_123), (&param_124));
        let _e1971 = d_2;
        d_2 = (_e1971 + _e1970);
        let _e1974 = hsv[0u];
        param_125 = _e1974;
        param_126 = 320f;
        let _e1977 = unnamed_1.B_P[97i];
        param_127 = _e1977;
        let _e1980 = unnamed_1.B_P[105i];
        param_128 = _e1980;
        let _e1983 = unnamed_1.B_P[113i];
        param_129 = _e1983;
        let _e1984 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
        let _e1985 = d_2;
        d_2 = (_e1985 + _e1984);
        let _e1988 = hsv[0u];
        let _e1990 = d_2[0u];
        let _e1991 = sw_1;
        hsv[0u] = fract((_e1988 + (((_e1990 * _e1991) * 30f) / 360f)));
        let _e1999 = hsv[1u];
        let _e2001 = d_2[1u];
        let _e2002 = sw_1;
        hsv[1u] = clamp((_e1999 * (1f + (_e2001 * _e2002))), 0f, 1f);
        let _e2009 = hsv[2u];
        let _e2011 = d_2[2u];
        let _e2012 = sw_1;
        hsv[2u] = clamp((_e2009 * (1f + ((_e2011 * _e2012) * 0.5f))), 0f, 1f);
        let _e2019 = hsv;
        param_130 = _e2019;
        let _e2020 = hsv2rgb_u0028_vf3_u003b((&param_130));
        c_10 = _e2020;
    }
    let _e2021 = withLut;
    if _e2021 {
        let _e2022 = c_10;
        q_3 = ((clamp(_e2022, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2027 = q_3;
        let _e2028 = textureSampleLevel(T_lut, sLin, _e2027, 0f);
        lc = _e2028.xyz;
        let _e2030 = c_10;
        let _e2031 = lc;
        let _e2032 = c_10;
        let _e2036 = unnamed_4.B_X.lutAmt;
        o_1 = (_e2030 + ((_e2031 - _e2032) * _e2036));
        let _e2041 = unnamed_4.B_X.lutAmt;
        if (_e2041 > 1f) {
            let _e2043 = o_1;
            yo = dot(_e2043, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2045 = c_10;
            let _e2046 = c_10;
            cc_2 = (_e2045 - vec3(dot(_e2046, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2050 = o_1;
            let _e2051 = yo;
            co = (_e2050 - vec3(_e2051));
            let _e2054 = cc_2;
            n = length(_e2054);
            let _e2056 = n;
            if (_e2056 > 0.00001f) {
                let _e2058 = cc_2;
                let _e2059 = n;
                u_2 = (_e2058 / vec3(_e2059));
                let _e2062 = lc;
                let _e2063 = lc;
                let _e2067 = u_2;
                pf = min(dot((_e2062 - vec3(dot(_e2063, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2067), 0f);
                let _e2070 = co;
                let _e2071 = u_2;
                po = dot(_e2070, _e2071);
                let _e2073 = po;
                let _e2074 = pf;
                if (_e2073 < _e2074) {
                    let _e2076 = pf;
                    let _e2077 = po;
                    let _e2079 = u_2;
                    let _e2081 = co;
                    co = (_e2081 + (_e2079 * (_e2076 - _e2077)));
                }
            }
            let _e2083 = yo;
            let _e2084 = co;
            o_1 = (vec3(_e2083) + _e2084);
        }
        let _e2087 = o_1;
        c_10 = clamp(_e2087, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2091 = unnamed_1.B_P[14i];
        if (_e2091 > 0f) {
            let _e2093 = c_10;
            param_131 = _e2093;
            let _e2096 = unnamed_4.B_X.imgBlack;
            param_132 = _e2096;
            let _e2097 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_131), (&param_132));
            c_10 = _e2097;
        }
    }
    let _e2100 = unnamed_1.B_P[75i];
    let _e2101 = (_e2100 > 0f);
    phi_3580_ = _e2101;
    if !(_e2101) {
        let _e2105 = unnamed_1.B_P[77i];
        phi_3580_ = (_e2105 > 0f);
    }
    let _e2108 = phi_3580_;
    phi_3587_ = _e2108;
    if !(_e2108) {
        let _e2112 = unnamed_1.B_P[79i];
        phi_3587_ = (_e2112 > 0f);
    }
    let _e2115 = phi_3587_;
    if _e2115 {
        let _e2116 = c_10;
        c_10 = max(_e2116, vec3<f32>(0f, 0f, 0f));
        let _e2118 = c_10;
        lq = dot(clamp(_e2118, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2121 = lq;
        shM = pow(clamp((1f - _e2121), 0f, 1f), 1.4f);
        let _e2125 = lq;
        hiM = pow(clamp(_e2125, 0f, 1f), 1.4f);
        let _e2128 = lq;
        mdM = (1f - abs(((2f * _e2128) - 1f)));
        let _e2133 = mdM;
        let _e2134 = mdM;
        let _e2136 = mdM;
        mdM = ((_e2133 * _e2134) * (3f - (2f * _e2136)));
        let _e2142 = unnamed_1.B_P[74i];
        param_133 = (_e2142 / 360f);
        let _e2144 = hue2rgb_u0028_f1_u003b((&param_133));
        sc3_ = _e2144;
        let _e2147 = unnamed_1.B_P[76i];
        param_134 = (_e2147 / 360f);
        let _e2149 = hue2rgb_u0028_f1_u003b((&param_134));
        hc3_ = _e2149;
        let _e2152 = unnamed_1.B_P[78i];
        param_135 = (_e2152 / 360f);
        let _e2154 = hue2rgb_u0028_f1_u003b((&param_135));
        mc3_ = _e2154;
        let _e2155 = c_10;
        let _e2156 = sc3_;
        let _e2161 = unnamed_1.B_P[75i];
        let _e2163 = shM;
        let _e2170 = hc3_;
        let _e2175 = unnamed_1.B_P[77i];
        let _e2177 = hiM;
        let _e2184 = mc3_;
        let _e2189 = unnamed_1.B_P[79i];
        let _e2191 = mdM;
        ct = (((_e2155 * (vec3(1f) + ((_e2156 - vec3(1f)) * min(((_e2161 * 0.9f) * _e2163), 1f)))) * (vec3(1f) + ((_e2170 - vec3(1f)) * min(((_e2175 * 0.4f) * _e2177), 1f)))) * (vec3(1f) + ((_e2184 - vec3(1f)) * min(((_e2189 * 0.7f) * _e2191), 1f))));
        let _e2198 = ct;
        let _e2199 = c_10;
        let _e2201 = ct;
        c_10 = (_e2198 * min((dot(_e2199, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2201, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2209 = unnamed_4.B_X.capOn;
    if (_e2209 > 0.5f) {
        let _e2211 = org;
        lo_1 = dot(_e2211, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2213 = c_10;
        lc_1 = dot(_e2213, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2215 = c_10;
        let _e2216 = lc_1;
        cn3_ = (_e2215 - vec3(_e2216));
        let _e2219 = org;
        let _e2220 = lo_1;
        co_1 = length((_e2219 - vec3(_e2220)));
        let _e2224 = cn3_;
        cn = length(_e2224);
        let _e2226 = cn;
        if (_e2226 > 0.0001f) {
            let _e2228 = lc_1;
            lq_1 = clamp(_e2228, 0f, 1f);
            let _e2230 = lq_1;
            let _e2233 = lq_1;
            let _e2239 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2230)) * clamp((_e2233 / 0.4f), 0.2f, 1f)) * _e2239);
            let _e2241 = co_1;
            let _e2244 = unnamed_4.B_X.capY;
            let _e2246 = budget;
            allow = ((_e2241 * _e2244) + _e2246);
            let _e2248 = cn;
            let _e2249 = allow;
            xq = (_e2248 / _e2249);
            let _e2251 = xq;
            if (_e2251 < 0.7f) {
                let _e2253 = xq;
                local_8 = _e2253;
            } else {
                let _e2254 = xq;
                local_8 = (0.7f + (0.3f * tanh(((_e2254 - 0.7f) / 0.3f))));
            }
            let _e2260 = local_8;
            yq = _e2260;
            let _e2261 = lc_1;
            let _e2262 = cn3_;
            let _e2263 = yq;
            let _e2264 = allow;
            let _e2266 = cn;
            c_10 = (vec3(_e2261) + (_e2262 * ((_e2263 * _e2264) / _e2266)));
        }
    }
    let _e2273 = unnamed_4.B_X.curveOn;
    if (_e2273 > 0.5f) {
        let _e2275 = c_10;
        q_4 = clamp(_e2275, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2278 = q_4[0u];
        param_136 = _e2278;
        let _e2279 = tbl_u0028_f1_u003b((&param_136));
        param_137 = 256i;
        let _e2281 = q_4[1u];
        param_138 = _e2281;
        let _e2282 = tbl_1_u0028_i1_u003b_f1_u003b((&param_137), (&param_138));
        param_139 = 512i;
        let _e2284 = q_4[2u];
        param_140 = _e2284;
        let _e2285 = tbl_1_u0028_i1_u003b_f1_u003b((&param_139), (&param_140));
        c_10 = vec3<f32>(_e2279, _e2282, _e2285);
    }
    let _e2287 = fuv;
    r_1 = (length((_e2287 - vec2(0.5f))) * 1.4142f);
    let _e2294 = unnamed_1.B_P[16i];
    let _e2296 = r_1;
    let _e2300 = c_10;
    c_10 = (_e2300 * (1f + ((_e2294 * 0.8f) * smoothstep(0.25f, 1f, _e2296))));
    let _e2304 = unnamed_4.B_X.r4_;
    if (_e2304 > 0.5f) {
        let _e2306 = org;
        let _e2307 = org;
        co_2 = (_e2306 - vec3(dot(_e2307, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2311 = c_10;
        cf = clamp(_e2311, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2313 = cf;
        let _e2315 = cf;
        cf = (_e2315 - vec3(dot(_e2313, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2318 = cf;
        let _e2319 = co_2;
        let _e2321 = co_2;
        let _e2322 = co_2;
        keep = clamp((dot(_e2318, _e2319) / max(dot(_e2321, _e2322), 0.0001f)), 0f, 1f);
        let _e2327 = keep;
        let _e2331 = unnamed_1.B_P[23i];
        let _e2334 = unnamed_1.B_P[25i];
        let _e2339 = wide;
        wide = (_e2339 * ((_e2327 * 1f) * (1f - clamp((_e2331 * _e2334), 0f, 1f))));
    }
    let _e2343 = unnamed_1.B_P[40i];
    if (_e2343 > 0f) {
        let _e2345 = c_10;
        cg = clamp(_e2345, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2347 = cg;
        lum = dot(_e2347, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2349 = dU;
        let _e2350 = outSize_1;
        let _e2355 = unnamed_4.B_X.grainScale;
        posFull = ((_e2349 + (_e2350 * 0.5f)) * _e2355);
        let _e2357 = posFull;
        param_141 = (_e2357 / vec2(1024f));
        let _e2362 = unnamed_4.B_X.grainLod;
        param_142 = _e2362;
        let _e2363 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_141), (&param_142));
        gt = _e2363;
        let _e2365 = gt[0u];
        g3_ = vec3(_e2365);
        let _e2369 = unnamed_1.B_P[43i];
        if (_e2369 > 0f) {
            let _e2373 = unnamed_1.B_P[43i];
            let _e2377 = gt[0u];
            let _e2382 = unnamed_1.B_P[43i];
            let _e2384 = gt;
            g3_ = ((vec3(_e2377) * sqrt((1f - _e2373))) + (_e2384.yzw * sqrt(_e2382)));
        }
        let _e2388 = lum;
        param_143 = _e2388;
        let _e2389 = grainCurve_u0028_f1_u003b((&param_143));
        let _e2392 = cg[0u];
        param_144 = _e2392;
        let _e2393 = grainCurve_u0028_f1_u003b((&param_144));
        let _e2395 = cg[1u];
        param_145 = _e2395;
        let _e2396 = grainCurve_u0028_f1_u003b((&param_145));
        let _e2398 = cg[2u];
        param_146 = _e2398;
        let _e2399 = grainCurve_u0028_f1_u003b((&param_146));
        curve = mix(vec3(_e2389), vec3<f32>(_e2393, _e2396, _e2399), vec3(0.85f));
        let _e2405 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e2405 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2409 = g3_;
        let _e2410 = curve;
        let _e2414 = unnamed_1.B_P[40i];
        let _e2416 = ampL;
        let _e2420 = unnamed_4.B_X.grainGain;
        let _e2422 = lum;
        param_147 = _e2422;
        let _e2425 = unnamed_1.B_P[47i];
        param_148 = _e2425;
        let _e2428 = unnamed_1.B_P[48i];
        param_149 = _e2428;
        let _e2431 = unnamed_1.B_P[49i];
        param_150 = _e2431;
        let _e2432 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_147), (&param_148), (&param_149), (&param_150));
        let _e2435 = c_10;
        c_10 = (_e2435 + ((_e2409 * _e2410) * ((((_e2414 * 0.117f) * _e2416) * _e2420) * _e2432)));
    }
    let _e2437 = c_10;
    res = clamp(_e2437, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2439 = frL;
    frC = clamp(_e2439.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2442 = wide;
    let _e2443 = res;
    res = (_e2443 + _e2442);
    let _e2445 = gid;
    let _e2448 = unnamed.TILE;
    let _e2452 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2445) - bitcast<vec2<i32>>(_e2448.xy)), vec4<f32>(_e2452.x, _e2452.y, _e2452.z, 1f));
    return;
}

fn s2lx_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_151: vec3<f32>;

    let _e342 = (*c_11);
    let _e344 = (*c_11);
    param_151 = abs(_e344);
    let _e346 = s2l_u0028_vf3_u003b((&param_151));
    return (sign(_e342) * _e346);
}

fn srgb2p3_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_152: vec3<f32>;
    var p_3: vec3<f32>;
    var param_153: f32;
    var param_154: f32;
    var param_155: f32;

    let _e347 = (*c_12);
    param_152 = _e347;
    let _e348 = s2lx_u0028_vf3_u003b((&param_152));
    l_5 = _e348;
    let _e349 = l_5;
    let _e351 = l_5;
    let _e353 = l_5;
    p_3 = vec3<f32>(dot(_e349, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e351, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e353, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e357 = p_3[0u];
    param_153 = clamp(_e357, 0f, 1f);
    let _e359 = l2s1_u0028_f1_u003b((&param_153));
    let _e361 = p_3[1u];
    param_154 = clamp(_e361, 0f, 1f);
    let _e363 = l2s1_u0028_f1_u003b((&param_154));
    let _e365 = p_3[2u];
    param_155 = clamp(_e365, 0f, 1f);
    let _e367 = l2s1_u0028_f1_u003b((&param_155));
    return vec3<f32>(_e359, _e363, _e367);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
