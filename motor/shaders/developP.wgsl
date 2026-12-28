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
@group(0) @binding(15)
var T_maskT: texture_2d<f32>;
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

    let _e348 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e348));
    let _e351 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e351);
    let _e353 = ws;
    let _e355 = wh;
    wm = max(((1f - _e353) - _e355), 0f);
    let _e358 = (*gs);
    let _e359 = ws;
    let _e361 = (*gm);
    let _e362 = wm;
    let _e365 = (*gh);
    let _e366 = wh;
    return (((_e358 * _e359) + (_e361 * _e362)) + (_e365 * _e366));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e344 = (*l_1);
    x = (clamp(_e344, 0f, 1f) * 32f);
    let _e347 = x;
    i = i32(min(floor(_e347), 31f));
    let _e351 = i;
    let _e354 = unnamed_3.GN[_e351];
    let _e355 = i;
    let _e359 = unnamed_3.GN[(_e355 + 1i)];
    let _e360 = x;
    let _e361 = i;
    return mix(_e354, _e359, (_e360 - f32(_e361)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e344 = (*a);
    let _e345 = (*b);
    let _e346 = (*c);
    return select(_e344, _e345, _e346);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e343 = (*a_1);
    let _e344 = (*b_1);
    return (_e343 >= _e344);
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e351 = (*uv);
    let _e352 = (*cell);
    f = (_e351 - _e352);
    let _e354 = (*cell);
    let _e356 = (*cell);
    let _e358 = (*cell);
    let _e360 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e354, vec2<f32>(127.1f, 311.7f)), dot(_e356, vec2<f32>(269.5f, 183.3f)), dot(_e358, vec2<f32>(419.2f, 371.9f)), dot(_e360, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e366 = f;
    let _e367 = f;
    let _e370 = h;
    param = _e370.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e372 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e372;
    let _e373 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e375 = h;
    f = (mix(_e366, (vec2(1f) - _e367), _e373) + _e375.zw);
    let _e378 = f;
    let _e379 = (*lod);
    let _e380 = textureSampleLevel(T_grainT, sGrain, _e378, _e379);
    return _e380;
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

    let _e368 = (*uv_1);
    cell_1 = floor(_e368);
    let _e370 = (*uv_1);
    let _e371 = cell_1;
    f_1 = (_e370 - _e371);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e374 = f_1[0u];
    if (_e374 < 0.07f) {
        nb[0u] = -1f;
        let _e378 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e378 / 0.07f)));
    } else {
        let _e384 = f_1[0u];
        if (_e384 > 0.93f) {
            nb[0u] = 1f;
            let _e388 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e388) / 0.07f)));
        }
    }
    let _e395 = f_1[1u];
    if (_e395 < 0.07f) {
        nb[1u] = -1f;
        let _e399 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e399 / 0.07f)));
    } else {
        let _e405 = f_1[1u];
        if (_e405 > 0.93f) {
            nb[1u] = 1f;
            let _e409 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e409) / 0.07f)));
        }
    }
    let _e415 = w1_;
    let _e416 = w1_;
    let _e418 = w1_;
    w1_ = ((_e415 * _e416) * (vec2(3f) - (_e418 * 2f)));
    let _e424 = w1_[0u];
    let _e426 = w1_[1u];
    if ((_e424 + _e426) == 0f) {
        let _e429 = (*uv_1);
        param_5 = _e429;
        let _e430 = cell_1;
        param_6 = _e430;
        let _e431 = (*lod_1);
        param_7 = _e431;
        let _e432 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e432;
    }
    let _e433 = w1_;
    w0_ = (vec2(1f) - _e433);
    let _e437 = w0_[0u];
    let _e439 = w0_[1u];
    wa = (_e437 * _e439);
    let _e442 = w1_[0u];
    let _e444 = w0_[1u];
    wb = (_e442 * _e444);
    let _e447 = w0_[0u];
    let _e449 = w1_[1u];
    wc = (_e447 * _e449);
    let _e452 = w1_[0u];
    let _e454 = w1_[1u];
    wd = (_e452 * _e454);
    let _e456 = wa;
    let _e457 = (*uv_1);
    param_8 = _e457;
    let _e458 = cell_1;
    param_9 = _e458;
    let _e459 = (*lod_1);
    param_10 = _e459;
    let _e460 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e460 * _e456);
    let _e462 = wb;
    if (_e462 > 0f) {
        let _e464 = wb;
        let _e465 = cell_1;
        let _e467 = nb[0u];
        let _e470 = (*uv_1);
        param_11 = _e470;
        param_12 = (_e465 + vec2<f32>(_e467, 0f));
        let _e471 = (*lod_1);
        param_13 = _e471;
        let _e472 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e474 = r;
        r = (_e474 + (_e472 * _e464));
    }
    let _e476 = wc;
    if (_e476 > 0f) {
        let _e478 = wc;
        let _e479 = cell_1;
        let _e481 = nb[1u];
        let _e484 = (*uv_1);
        param_14 = _e484;
        param_15 = (_e479 + vec2<f32>(0f, _e481));
        let _e485 = (*lod_1);
        param_16 = _e485;
        let _e486 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e488 = r;
        r = (_e488 + (_e486 * _e478));
    }
    let _e490 = wd;
    if (_e490 > 0f) {
        let _e492 = wd;
        let _e493 = cell_1;
        let _e494 = nb;
        let _e496 = (*uv_1);
        param_17 = _e496;
        param_18 = (_e493 + _e494);
        let _e497 = (*lod_1);
        param_19 = _e497;
        let _e498 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e500 = r;
        r = (_e500 + (_e498 * _e492));
    }
    let _e502 = r;
    let _e503 = wa;
    let _e504 = wa;
    let _e506 = wb;
    let _e507 = wb;
    let _e510 = wc;
    let _e511 = wc;
    let _e514 = wd;
    let _e515 = wd;
    return (_e502 * inverseSqrt(((((_e503 * _e504) + (_e506 * _e507)) + (_e510 * _e511)) + (_e514 * _e515))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e345 = (*v);
    x_1 = (clamp(_e345, 0f, 1f) * 255f);
    let _e348 = x_1;
    i_1 = i32(min(floor(_e348), 254f));
    let _e352 = (*_ix_T);
    let _e353 = i_1;
    let _e357 = unnamed_2.B_CRV[(_e352 + _e353)];
    let _e358 = (*_ix_T);
    let _e359 = i_1;
    let _e364 = unnamed_2.B_CRV[(_e358 + (_e359 + 1i))];
    let _e365 = x_1;
    let _e366 = i_1;
    return mix(_e357, _e364, (_e365 - f32(_e366)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e344 = (*v_1);
    x_2 = (clamp(_e344, 0f, 1f) * 255f);
    let _e347 = x_2;
    i_2 = i32(min(floor(_e347), 254f));
    let _e351 = i_2;
    let _e354 = unnamed_2.B_CRV[_e351];
    let _e355 = i_2;
    let _e359 = unnamed_2.B_CRV[(_e355 + 1i)];
    let _e360 = x_2;
    let _e361 = i_2;
    return mix(_e354, _e359, (_e360 - f32(_e361)));
}

fn hue2rgb_u0028_f1_u003b(h_1: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e343 = (*h_1);
    p = (abs(((fract((vec3(_e343) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e353 = p;
    return clamp(_e353, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e345 = (*c_1)[0u];
    let _e347 = K;
    let _e353 = K[3u];
    p_1 = abs(((fract((vec3(_e345) + _e347.xyz)) * 6f) - vec3(_e353)));
    let _e358 = (*c_1)[2u];
    let _e360 = K[0u];
    let _e362 = p_1;
    let _e364 = K[0u];
    let _e369 = (*c_1)[1u];
    return (mix(vec3(_e360), clamp((_e362 - vec3(_e364)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e369)) * _e358);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e345 = (*h_2);
    let _e347 = (*center);
    a_2 = (((_e345 * 360f) - _e347) + 180f);
    let _e350 = a_2;
    let _e351 = a_2;
    m = (_e350 - (360f * floor((_e351 / 360f))));
    let _e356 = m;
    return abs((_e356 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_20: f32;
    var param_21: f32;

    let _e349 = (*hue);
    param_20 = _e349;
    let _e350 = (*cen);
    param_21 = _e350;
    let _e351 = hueDist_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    w = max((1f - (_e351 / 40f)), 0f);
    let _e355 = w;
    let _e356 = w;
    let _e358 = w;
    w = ((_e355 * _e356) * (3f - (2f * _e358)));
    let _e362 = w;
    let _e363 = (*dh);
    let _e364 = (*ds);
    let _e365 = (*dl);
    return (vec3<f32>(_e363, _e364, _e365) * _e362);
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
    let _e350 = (*c_2)[1u];
    let _e352 = (*c_2)[2u];
    if (_e350 >= _e352) {
        let _e355 = (*c_2)[1u];
        let _e357 = (*c_2)[2u];
        let _e359 = K_1[0u];
        let _e361 = K_1[1u];
        local = vec4<f32>(_e355, _e357, _e359, _e361);
    } else {
        let _e364 = (*c_2)[2u];
        let _e366 = (*c_2)[1u];
        let _e368 = K_1[3u];
        let _e370 = K_1[2u];
        local = vec4<f32>(_e364, _e366, _e368, _e370);
    }
    let _e372 = local;
    p_2 = _e372;
    let _e374 = (*c_2)[0u];
    let _e376 = p_2[0u];
    if (_e374 >= _e376) {
        let _e379 = (*c_2)[0u];
        let _e381 = p_2[1u];
        let _e383 = p_2[2u];
        let _e385 = p_2[0u];
        local_1 = vec4<f32>(_e379, _e381, _e383, _e385);
    } else {
        let _e388 = p_2[0u];
        let _e390 = p_2[1u];
        let _e392 = p_2[3u];
        let _e394 = (*c_2)[0u];
        local_1 = vec4<f32>(_e388, _e390, _e392, _e394);
    }
    let _e396 = local_1;
    q = _e396;
    let _e398 = q[0u];
    let _e400 = q[3u];
    let _e402 = q[1u];
    d = (_e398 - min(_e400, _e402));
    e = 0.0000000001f;
    let _e406 = q[2u];
    let _e408 = q[3u];
    let _e410 = q[1u];
    let _e412 = d;
    let _e414 = e;
    let _e419 = d;
    let _e421 = q[0u];
    let _e422 = e;
    let _e426 = q[0u];
    return vec3<f32>(abs((_e406 + ((_e408 - _e410) / ((6f * _e412) + _e414)))), (_e419 / (_e421 + _e422)), _e426);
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

    let _e355 = (*rgbIn);
    rgb = clamp(_e355, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e357 = rgb;
    y = dot(_e357, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e360 = rgb[2u];
    let _e361 = y;
    let _e365 = rgb[0u];
    let _e366 = y;
    cc = vec2<f32>(((_e360 - _e361) * 0.564f), ((_e365 - _e366) * 0.713f));
    let _e370 = cc;
    let _e372 = (*skinRange);
    q_1 = ((_e370 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e372)));
    let _e376 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e376)));
    let _e381 = rgb[0u];
    let _e383 = rgb[1u];
    let _e385 = rgb[2u];
    mx = max(_e381, max(_e383, _e385));
    let _e389 = rgb[0u];
    let _e391 = rgb[1u];
    let _e393 = rgb[2u];
    mn = min(_e389, min(_e391, _e393));
    let _e396 = mx;
    let _e397 = mn;
    let _e399 = mx;
    sat = ((_e396 - _e397) / max(_e399, 0.001f));
    let _e402 = sat;
    let _e404 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e402) * (1f - smoothstep(0.52f, 0.7f, _e404)));
    let _e409 = rgb[1u];
    let _e411 = rgb[2u];
    let _e414 = rgb[0u];
    let _e416 = rgb[2u];
    hr = ((_e409 - _e411) / max((_e414 - _e416), 0.001f));
    let _e420 = hr;
    let _e422 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e420) * (1f - smoothstep(0.52f, 0.66f, _e422)));
    let _e427 = rgb[0u];
    let _e429 = rgb[1u];
    let _e433 = rgb[1u];
    let _e435 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e427 - _e429)) * smoothstep(-0.01f, 0.04f, (_e433 - _e435)));
    let _e439 = e_1;
    let _e440 = sw;
    let _e442 = hw;
    let _e444 = ord;
    return (((_e439 * _e440) * _e442) * _e444);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e350 = (*lod_2);
    let _e353 = (*size);
    o = (vec2((exp2(_e350) * 0.6f)) / _e353);
    let _e356 = (*lod_2);
    let _e357 = (*blurScale);
    l_2 = max((_e356 - _e357), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e360 = (*uv_2);
    let _e361 = l_2;
    let _e362 = textureSampleLevel(T_blurT, sLin, _e360, _e361);
    let _e364 = z;
    let _e365 = u;
    s = (clamp(_e362.xyz, _e364, _e365) * 0.4f);
    let _e368 = (*uv_2);
    let _e370 = o[0u];
    let _e373 = l_2;
    let _e374 = textureSampleLevel(T_blurT, sLin, (_e368 + vec2<f32>(_e370, 0f)), _e373);
    let _e376 = z;
    let _e377 = u;
    let _e380 = s;
    s = (_e380 + (clamp(_e374.xyz, _e376, _e377) * 0.15f));
    let _e382 = (*uv_2);
    let _e384 = o[0u];
    let _e387 = l_2;
    let _e388 = textureSampleLevel(T_blurT, sLin, (_e382 - vec2<f32>(_e384, 0f)), _e387);
    let _e390 = z;
    let _e391 = u;
    let _e394 = s;
    s = (_e394 + (clamp(_e388.xyz, _e390, _e391) * 0.15f));
    let _e396 = (*uv_2);
    let _e398 = o[1u];
    let _e401 = l_2;
    let _e402 = textureSampleLevel(T_blurT, sLin, (_e396 + vec2<f32>(0f, _e398)), _e401);
    let _e404 = z;
    let _e405 = u;
    let _e408 = s;
    s = (_e408 + (clamp(_e402.xyz, _e404, _e405) * 0.15f));
    let _e410 = (*uv_2);
    let _e412 = o[1u];
    let _e415 = l_2;
    let _e416 = textureSampleLevel(T_blurT, sLin, (_e410 - vec2<f32>(0f, _e412)), _e415);
    let _e418 = z;
    let _e419 = u;
    let _e422 = s;
    s = (_e422 + (clamp(_e416.xyz, _e418, _e419) * 0.15f));
    let _e424 = s;
    return _e424;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_22: vec3<f32>;
    var param_23: f32;

    let _e346 = (*rgb_1);
    y_1 = dot(clamp(_e346, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e349 = (*rgb_1);
    param_22 = _e349;
    let _e350 = (*skinRange_1);
    param_23 = _e350;
    let _e351 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_22), (&param_23));
    let _e352 = y_1;
    let _e355 = y_1;
    return ((_e351 * smoothstep(0.07f, 0.2f, _e352)) * (1f - smoothstep(0.93f, 1f, _e355)));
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

    let _e369 = unnamed_1.B_P[12i];
    let _e371 = (abs(_e369) > 0.001f);
    phi_1024_ = _e371;
    if _e371 {
        let _e372 = (*skinGain);
        let _e374 = (*skinReg);
        phi_1024_ = ((_e372 > 0f) || (_e374 > 0.5f));
    }
    let _e378 = phi_1024_;
    if !(_e378) {
        let _e380 = (*c_3);
        return _e380;
    }
    let _e383 = unnamed_1.B_P[13i];
    rng = _e383;
    let _e384 = (*c_3);
    param_24 = _e384;
    let _e385 = rng;
    param_25 = _e385;
    let _e386 = skinMask_u0028_vf3_u003b_f1_u003b((&param_24), (&param_25));
    sk = _e386;
    let _e387 = (*skinReg);
    if (_e387 > 0.5f) {
        let _e389 = (*regMask);
        let _e391 = sk;
        sk = (_e391 * smoothstep(0.08f, 0.55f, _e389));
    } else {
        let _e393 = (*skinGain);
        let _e394 = sk;
        sk = (_e394 * _e393);
    }
    let _e396 = sk;
    let _e398 = (*skinReg);
    if ((_e396 > 0f) && (_e398 < 0.5f)) {
        let _e402 = (*size_1)[0u];
        let _e404 = (*size_1)[1u];
        lod_3 = clamp(log2((max(_e402, _e404) * 0.008f)), 2f, 8f);
        let _e409 = (*uv_3);
        param_26 = _e409;
        let _e410 = lod_3;
        param_27 = _e410;
        let _e411 = (*size_1);
        param_28 = _e411;
        let _e412 = (*blurScale_1);
        param_29 = _e412;
        let _e413 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_26), (&param_27), (&param_28), (&param_29));
        param_30 = _e413;
        let _e414 = rng;
        param_31 = _e414;
        let _e415 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_30), (&param_31));
        let _e417 = sk;
        sk = (_e417 * smoothstep(0.03f, 0.4f, _e415));
    }
    let _e419 = sk;
    if (_e419 > 0f) {
        let _e421 = (*c_3);
        yy = dot(_e421, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e423 = (*c_3);
        I = dot(_e423, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e425 = (*c_3);
        Q = dot(_e425, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e429 = unnamed_1.B_P[12i];
        let _e432 = sk;
        ang = ((-(_e429) * 0.32f) * _e432);
        let _e434 = ang;
        ca = cos(_e434);
        let _e436 = ang;
        sa = sin(_e436);
        let _e438 = I;
        let _e439 = ca;
        let _e441 = Q;
        let _e442 = sa;
        I2_ = ((_e438 * _e439) - (_e441 * _e442));
        let _e445 = I;
        let _e446 = sa;
        let _e448 = Q;
        let _e449 = ca;
        Q2_ = ((_e445 * _e446) + (_e448 * _e449));
        let _e452 = yy;
        let _e453 = I2_;
        let _e456 = Q2_;
        let _e459 = yy;
        let _e460 = I2_;
        let _e463 = Q2_;
        let _e466 = yy;
        let _e467 = I2_;
        let _e470 = Q2_;
        (*c_3) = max(vec3<f32>(((_e452 + (0.956f * _e453)) + (0.621f * _e456)), ((_e459 - (0.272f * _e460)) - (0.647f * _e463)), ((_e466 - (1.106f * _e467)) + (1.703f * _e470))), vec3<f32>(0f, 0f, 0f));
    }
    let _e475 = (*c_3);
    return _e475;
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_4: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_32: f32;

    let _e348 = unnamed_1.B_P[14i];
    let _e349 = (*imgBlack);
    fd = (_e348 * clamp((1f - (_e349 / 0.14f)), 0.3f, 1f));
    let _e356 = unnamed_1.B_P[74i];
    param_32 = (_e356 / 360f);
    let _e358 = hue2rgb_u0028_f1_u003b((&param_32));
    let _e362 = unnamed_1.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e358 * 1.15f), vec3((clamp(_e362, 0f, 1f) * 0.8f)));
    let _e367 = (*c_4);
    let _e368 = fd;
    let _e372 = fd;
    let _e374 = (*c_4);
    let _e380 = fog;
    return ((_e367 * (1f - (_e368 * 0.04f))) + ((pow(clamp((vec3(1f) - _e374), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e372 * 0.17f)) * _e380));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_5: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e344 = (*a_3);
    let _e345 = (*b_2);
    let _e346 = (*c_5);
    return select(_e344, _e345, _e346);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e343 = (*a_4);
    let _e344 = (*b_3);
    return (_e343 >= _e344);
}

fn toSrgb22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e342 = (*c_6);
    return pow(max(_e342, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e348 = (*x_3)[0u];
    let _e350 = (*x_3)[1u];
    let _e352 = (*x_3)[2u];
    m_1 = max(_e348, max(_e350, _e352));
    let _e355 = m_1;
    let _e356 = (*knee);
    if (_e355 <= _e356) {
        let _e358 = (*x_3);
        return _e358;
    }
    let _e359 = (*knee);
    a_5 = max((1f - _e359), 0.001f);
    let _e362 = (*knee);
    let _e363 = a_5;
    let _e364 = m_1;
    let _e365 = (*knee);
    let _e367 = a_5;
    m2_ = (_e362 + (_e363 * tanh(((_e364 - _e365) / _e367))));
    let _e372 = (*x_3);
    let _e373 = m2_;
    let _e374 = m_1;
    y_2 = (_e372 * (_e373 / _e374));
    let _e377 = y_2;
    let _e378 = m2_;
    let _e380 = m_1;
    return mix(_e377, vec3(_e378), vec3(smoothstep(1f, 2.2f, _e380)));
}

fn toLin22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e342 = (*c_7);
    return pow(max(_e342, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn l2s1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e343 = (*v_2);
    if (_e343 <= 0.0031308f) {
        let _e345 = (*v_2);
        local_2 = (_e345 * 12.92f);
    } else {
        let _e347 = (*v_2);
        local_2 = ((1.055f * pow(_e347, 0.41666666f)) - 0.055f);
    }
    let _e351 = local_2;
    return _e351;
}

fn l2s_u0028_vf3_u003b(v_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;

    let _e346 = (*v_3)[0u];
    param_33 = max(_e346, 0f);
    let _e348 = l2s1_u0028_f1_u003b((&param_33));
    let _e350 = (*v_3)[1u];
    param_34 = max(_e350, 0f);
    let _e352 = l2s1_u0028_f1_u003b((&param_34));
    let _e354 = (*v_3)[2u];
    param_35 = max(_e354, 0f);
    let _e356 = l2s1_u0028_f1_u003b((&param_35));
    return vec3<f32>(_e348, _e352, _e356);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_6: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e343 = (*a_6);
    let _e344 = (*b_4);
    return (_e343 <= _e344);
}

fn s2l_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_36: vec3<f32>;
    var param_37: vec3<f32>;
    var param_38: vec3<f32>;
    var param_39: vec3<f32>;
    var param_40: vec3<bool>;

    let _e349 = (*c_8);
    lo = (_e349 / vec3(12.92f));
    let _e352 = (*c_8);
    hi = pow(((max(_e352, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e359 = (*c_8);
    param_36 = _e359;
    param_37 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e360 = c_le_u0028_vf3_u003b_vf3_u003b((&param_36), (&param_37));
    let _e361 = hi;
    param_38 = _e361;
    let _e362 = lo;
    param_39 = _e362;
    param_40 = _e360;
    let _e363 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_38), (&param_39), (&param_40));
    return _e363;
}

fn srcFix_u0028_vf4_u003b(c_9: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_7: vec3<f32>;
    var l_3: vec3<f32>;
    var s_1: vec3<f32>;

    let _e347 = unnamed.FULL[2u];
    if (_e347 == 0u) {
        let _e349 = (*c_9);
        return _e349;
    }
    let _e350 = (*c_9);
    a_7 = abs(_e350.xyz);
    let _e353 = (*c_9);
    let _e356 = a_7;
    let _e362 = a_7;
    let _e365 = a_7;
    l_3 = (sign(_e353.xyz) * select(pow(((_e356 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e362 / vec3(12.92f)), (_e365 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e369 = l_3;
    let _e371 = l_3;
    let _e373 = l_3;
    s_1 = vec3<f32>(dot(_e369, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e371, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e373, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e376 = s_1;
    a_7 = abs(_e376);
    let _e378 = s_1;
    let _e380 = a_7;
    let _e385 = a_7;
    let _e387 = a_7;
    let _e390 = (sign(_e378) * select(((pow(_e380, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e385 * 12.92f), (_e387 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e392 = (*c_9)[3u];
    return vec4<f32>(_e390.x, _e390.y, _e390.z, _e392);
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st: ptr<function, i32>, T: ptr<function, f32>, pt: ptr<function, bool>) -> vec3<f32> {
    var m_2: vec3<f32>;

    m_2 = vec3<f32>(1f, 1f, 1f);
    let _e345 = (*st);
    if (_e345 == 2i) {
        m_2 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e347 = (*st);
        if (_e347 == 3i) {
            m_2 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e349 = (*st);
            if (_e349 == 4i) {
                m_2 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e351 = (*st);
                if (_e351 == 5i) {
                    m_2 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e353 = (*st);
                    if (_e353 == 6i) {
                        m_2 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e355 = (*st);
                        if (_e355 == 7i) {
                            m_2 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e357 = (*st);
                            if (_e357 == 9i) {
                                let _e359 = (*pt);
                                m_2 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e359));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e362 = m_2;
    let _e363 = (*T);
    return (_e362 * _e363);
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

    let _e353 = (*enabled);
    phi_378_ = _e353;
    if _e353 {
        let _e356 = unnamed_1.B_P[80i];
        phi_378_ = (_e356 > 0.5f);
    }
    let _e359 = phi_378_;
    g.on = _e359;
    g.st = 0i;
    g.T = 0f;
    g.cen = vec2<f32>(0f, 0f);
    g.hp = vec2<f32>(0f, 0f);
    g.sc = 1f;
    let _e366 = (*outSize);
    g.cv = _e366;
    let _e369 = g.on;
    if !(_e369) {
        let _e371 = g;
        return _e371;
    }
    let _e374 = unnamed_1.B_P[82i];
    eq = (_e374 > 0.5f);
    let _e378 = unnamed_1.B_P[80i];
    g.st = i32((_e378 + 0.5f));
    let _e383 = (*outSize)[0u];
    let _e385 = (*outSize)[1u];
    let _e389 = unnamed_1.B_P[81i];
    g.T = (min(_e383, _e385) * (0.012f + (0.2f * _e389)));
    let _e395 = (*outSize)[1u];
    let _e397 = (*outSize)[0u];
    let _e400 = g.st;
    param_41 = _e400;
    let _e402 = g.T;
    param_42 = _e402;
    param_43 = (_e395 > _e397);
    let _e403 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_41), (&param_42), (&param_43));
    mg = _e403;
    let _e404 = eq;
    if _e404 {
        let _e405 = (*canvasSize);
        g.cv = _e405;
        let _e408 = (*canvasSize)[0u];
        let _e409 = (_e408 < 0.5f);
        phi_448_ = _e409;
        if !(_e409) {
            let _e412 = (*canvasSize)[1u];
            phi_448_ = (_e412 < 0.5f);
        }
        let _e415 = phi_448_;
        if _e415 {
            let _e417 = (*outSize)[0u];
            let _e419 = mg[0u];
            let _e423 = (*outSize)[1u];
            let _e425 = mg[1u];
            let _e428 = mg[2u];
            g.cv = floor((vec2<f32>((_e417 + (2f * _e419)), ((_e423 + _e425) + _e428)) + vec2(0.5f)));
        }
    }
    let _e436 = (*outSize)[0u];
    let _e438 = mg[0u];
    let _e442 = (*outSize)[0u];
    scx = ((_e436 - (2f * _e438)) / _e442);
    let _e445 = (*outSize)[1u];
    let _e447 = mg[1u];
    let _e450 = mg[2u];
    let _e453 = (*outSize)[1u];
    scy = (((_e445 - _e447) - _e450) / _e453);
    let _e455 = eq;
    if _e455 {
        local_3 = 1f;
    } else {
        let _e456 = scx;
        let _e457 = scy;
        local_3 = max(min(_e456, _e457), 0.05f);
    }
    let _e460 = local_3;
    g.sc = _e460;
    let _e463 = mg[2u];
    let _e465 = mg[1u];
    g.cen = vec2<f32>(0f, ((_e463 - _e465) * 0.5f));
    let _e470 = (*outSize);
    let _e473 = g.sc;
    g.hp = ((_e470 * 0.5f) * _e473);
    let _e476 = g;
    return _e476;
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
    var mk: vec4<f32>;
    var lc2_: vec3<f32>;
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
    var phi_3612_: bool;
    var phi_3619_: bool;

    let _e583 = gl_GlobalInvocationID_1;
    let _e586 = unnamed.TILE;
    gid = (_e583.xy + _e586.xy);
    let _e591 = unnamed_4.B_X.outW;
    let _e594 = unnamed_4.B_X.outH;
    outSize_1 = vec2<f32>(_e591, _e594);
    let _e598 = unnamed_4.B_X.canvasW;
    let _e601 = unnamed_4.B_X.canvasH;
    let _e603 = outSize_1;
    param_44 = _e603;
    param_45 = vec2<f32>(_e598, _e601);
    param_46 = false;
    let _e604 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_44), (&param_45), (&param_46));
    fg = _e604;
    let _e606 = fg.cv;
    cvSize = _e606;
    let _e608 = gid[0u];
    let _e611 = cvSize[0u];
    let _e612 = (f32(_e608) >= _e611);
    phi_1776_ = _e612;
    if !(_e612) {
        let _e615 = gid[1u];
        let _e618 = cvSize[1u];
        phi_1776_ = (f32(_e615) >= _e618);
    }
    let _e621 = phi_1776_;
    if _e621 {
        return;
    }
    let _e622 = textureDimensions(T_src, 0i);
    let _e627 = textureDimensions(T_src, 0i);
    size_2 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e622).x)), f32(bitcast<u32>(vec2<i32>(_e627).y)));
    let _e634 = gid[0u];
    let _e638 = cvSize[0u];
    let _e642 = cvSize[1u];
    let _e645 = gid[1u];
    dO = vec2<f32>(((f32(_e634) + 0.5f) - (0.5f * _e638)), (((0.5f * _e642) - f32(_e645)) - 0.5f));
    let _e650 = dO;
    dU = _e650;
    let _e652 = dU[0u];
    let _e654 = dU[1u];
    dP = vec2<f32>(_e652, -(_e654));
    let _e657 = dP;
    let _e660 = unnamed_4.B_X.offX;
    let _e663 = unnamed_4.B_X.offY;
    dd = (_e657 + vec2<f32>(_e660, _e663));
    let _e666 = size_2;
    let _e670 = unnamed_4.B_X.m0_;
    let _e672 = dd[0u];
    let _e676 = unnamed_4.B_X.m1_;
    let _e678 = dd[1u];
    let _e683 = unnamed_4.B_X.m2_;
    let _e685 = dd[0u];
    let _e689 = unnamed_4.B_X.m3_;
    let _e691 = dd[1u];
    sp = ((_e666 * 0.5f) + vec2<f32>(((_e670 * _e672) + (_e676 * _e678)), ((_e683 * _e685) + (_e689 * _e691))));
    let _e696 = sp;
    let _e697 = size_2;
    uv_4 = (_e696 / _e697);
    let _e699 = dP;
    let _e700 = outSize_1;
    fuv = ((_e699 / _e700) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e705 = fuv[0u];
    let _e706 = (_e705 >= 0f);
    phi_1883_ = _e706;
    if _e706 {
        let _e708 = fuv[0u];
        phi_1883_ = (_e708 <= 1f);
    }
    let _e711 = phi_1883_;
    phi_1889_ = _e711;
    if _e711 {
        let _e713 = fuv[1u];
        phi_1889_ = (_e713 >= 0f);
    }
    let _e716 = phi_1889_;
    phi_1895_ = _e716;
    if _e716 {
        let _e718 = fuv[1u];
        phi_1895_ = (_e718 <= 1f);
    }
    let _e721 = phi_1895_;
    inCrop = _e721;
    let _e722 = size_2;
    ep = (vec2(1.5f) / _e722);
    let _e725 = inCrop;
    let _e726 = !(_e725);
    phi_1912_ = _e726;
    if !(_e726) {
        let _e729 = uv_4[0u];
        let _e731 = ep[0u];
        phi_1912_ = (_e729 < -(_e731));
    }
    let _e735 = phi_1912_;
    phi_1922_ = _e735;
    if !(_e735) {
        let _e738 = uv_4[1u];
        let _e740 = ep[1u];
        phi_1922_ = (_e738 < -(_e740));
    }
    let _e744 = phi_1922_;
    phi_1932_ = _e744;
    if !(_e744) {
        let _e747 = uv_4[0u];
        let _e749 = ep[0u];
        phi_1932_ = (_e747 > (1f + _e749));
    }
    let _e753 = phi_1932_;
    phi_1942_ = _e753;
    if !(_e753) {
        let _e756 = uv_4[1u];
        let _e758 = ep[1u];
        phi_1942_ = (_e756 > (1f + _e758));
    }
    let _e762 = phi_1942_;
    if _e762 {
        bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
        let _e763 = gid;
        let _e766 = unnamed.TILE;
        let _e770 = bgc;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e763) - bitcast<vec2<i32>>(_e766.xy)), _e770);
        return;
    }
    let _e772 = size_2[0u];
    let _e774 = size_2[1u];
    maxdim = max(_e772, _e774);
    let _e776 = uv_4;
    let _e777 = textureSampleLevel(T_src, sLin, _e776, 0f);
    param_49 = _e777;
    let _e778 = srcFix_u0028_vf4_u003b((&param_49));
    wide0_ = _e778.xyz;
    let _e780 = wide0_;
    base = clamp(_e780, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e784 = unnamed_4.B_X.r4_;
    if (_e784 > 0.5f) {
        let _e786 = wide0_;
        let _e787 = base;
        let _e791 = wide0_[0u];
        let _e793 = wide0_[1u];
        let _e795 = wide0_[2u];
        wide = (clamp((_e786 - _e787), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e791, min(_e793, _e795)))));
    }
    pmV = 0f;
    let _e801 = base;
    org = _e801;
    let _e802 = base;
    c_10 = _e802;
    let _e805 = unnamed_1.B_P[6i];
    if (_e805 > 0f) {
        let _e808 = outSize_1[0u];
        let _e810 = outSize_1[1u];
        let _e814 = unnamed_4.B_X.grainScale;
        let _e820 = unnamed_4.B_X.grainScale;
        let _e821 = size_2;
        t = (vec2(max(1f, ((max(_e808, _e810) * _e814) / 1600f))) / (_e821 * _e820));
        let _e825 = uv_4;
        let _e827 = t[0u];
        let _e830 = textureSampleLevel(T_src, sLin, (_e825 + vec2<f32>(_e827, 0f)), 0f);
        param_50 = _e830;
        let _e831 = srcFix_u0028_vf4_u003b((&param_50));
        let _e834 = uv_4;
        let _e836 = t[0u];
        let _e839 = textureSampleLevel(T_src, sLin, (_e834 - vec2<f32>(_e836, 0f)), 0f);
        param_51 = _e839;
        let _e840 = srcFix_u0028_vf4_u003b((&param_51));
        let _e844 = uv_4;
        let _e846 = t[1u];
        let _e849 = textureSampleLevel(T_src, sLin, (_e844 + vec2<f32>(0f, _e846)), 0f);
        param_52 = _e849;
        let _e850 = srcFix_u0028_vf4_u003b((&param_52));
        let _e854 = uv_4;
        let _e856 = t[1u];
        let _e859 = textureSampleLevel(T_src, sLin, (_e854 - vec2<f32>(0f, _e856)), 0f);
        param_53 = _e859;
        let _e860 = srcFix_u0028_vf4_u003b((&param_53));
        bl = ((((clamp(_e831.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e840.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e850.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e860.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e865 = c_10;
        let _e866 = bl;
        let _e870 = unnamed_1.B_P[6i];
        let _e873 = c_10;
        c_10 = (_e873 + (((_e865 - _e866) * _e870) * 2f));
    }
    let _e877 = unnamed_1.B_P[7i];
    if (abs(_e877) > 0.001f) {
        let _e880 = maxdim;
        lod_4 = clamp(log2((_e880 / 120f)), 2f, 9f);
        let _e884 = uv_4;
        let _e885 = lod_4;
        let _e888 = unnamed_4.B_X.blurScale;
        let _e891 = textureSampleLevel(T_blurT, sLin, _e884, max((_e885 - _e888), 0f));
        bl_1 = clamp(_e891.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e894 = c_10;
        lb = dot(_e894, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e896 = bl_1;
        lbl = dot(_e896, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e898 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e898, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e906 = lb;
        let _e907 = lbl;
        let _e911 = unnamed_1.B_P[7i];
        let _e914 = mm;
        let _e916 = c_10;
        c_10 = (_e916 + vec3(((((_e906 - _e907) * _e911) * 1.6f) * _e914)));
    }
    lunaH = 0f;
    let _e921 = unnamed_4.B_X.mnR;
    if (_e921 > 0f) {
        let _e923 = sp;
        let _e926 = unnamed_4.B_X.mnX;
        let _e929 = unnamed_4.B_X.mnY;
        let _e931 = size_2;
        let _e936 = unnamed_4.B_X.mnR;
        let _e937 = maxdim;
        q_2 = ((_e923 - (vec2<f32>(_e926, _e929) * _e931)) / vec2((_e936 * _e937)));
        let _e941 = q_2;
        d_1 = length(_e941);
        let _e943 = wide0_;
        b0_ = clamp(_e943, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        back = vec3<f32>(0f, 0f, 0f);
        let _e945 = b0_;
        y0_ = dot(_e945, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        isSky = 1f;
        let _e947 = d_1;
        let _e950 = unnamed_4.B_X.mnZone;
        if (_e947 < _e950) {
            let _e954 = unnamed_4.B_X.mnA0_;
            let _e957 = unnamed_4.B_X.mnA1_;
            let _e960 = unnamed_4.B_X.mnA2_;
            let _e964 = unnamed_4.B_X.mnB0_;
            let _e967 = unnamed_4.B_X.mnB1_;
            let _e970 = unnamed_4.B_X.mnB2_;
            let _e973 = q_2[0u];
            let _e978 = unnamed_4.B_X.mnC0_;
            let _e981 = unnamed_4.B_X.mnC1_;
            let _e984 = unnamed_4.B_X.mnC2_;
            let _e987 = q_2[1u];
            let _e992 = unnamed_4.B_X.mnD0_;
            let _e995 = unnamed_4.B_X.mnD1_;
            let _e998 = unnamed_4.B_X.mnD2_;
            let _e1001 = q_2[0u];
            let _e1003 = q_2[0u];
            let _e1006 = q_2[1u];
            let _e1008 = q_2[1u];
            let _e1015 = unnamed_4.B_X.mnE0_;
            let _e1018 = unnamed_4.B_X.mnE1_;
            let _e1021 = unnamed_4.B_X.mnE2_;
            let _e1024 = q_2[0u];
            let _e1027 = q_2[1u];
            S = clamp(((((vec3<f32>(_e954, _e957, _e960) + (vec3<f32>(_e964, _e967, _e970) * _e973)) + (vec3<f32>(_e978, _e981, _e984) * _e987)) + (vec3<f32>(_e992, _e995, _e998) * ((_e1001 * _e1003) - (_e1006 * _e1008)))) + (vec3<f32>(_e1015, _e1018, _e1021) * ((2f * _e1024) * _e1027))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1032 = S;
            ring0_ = dot(_e1032, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1036 = unnamed_4.B_X.mnT;
            let _e1039 = unnamed_4.B_X.mnLow;
            let _e1042 = unnamed_4.B_X.mnMid;
            let _e1046 = unnamed_4.B_X.mnK;
            let _e1049 = ring0_;
            let _e1053 = unnamed_4.B_X.mnLow;
            let _e1054 = ring0_;
            a0_ = clamp((((_e1036 * pow((_e1039 / _e1042), _e1046)) - _e1049) / max((_e1053 - _e1054), 0.001f)), 0.12f, 1f);
            let _e1059 = a0_;
            let _e1063 = unnamed_4.B_X.mnOut;
            stay = (1f - ((1f - _e1059) * _e1063));
            let _e1066 = d_1;
            e_2 = (_e1066 - 1.15f);
            let _e1070 = unnamed_4.B_X.mnGR;
            let _e1073 = unnamed_4.B_X.mnGG;
            let _e1076 = unnamed_4.B_X.mnGB;
            let _e1080 = unnamed_4.B_X.mnG0_;
            let _e1081 = e_2;
            if (_e1081 > 0f) {
                let _e1083 = e_2;
                let _e1086 = unnamed_4.B_X.mnG1_;
                let _e1087 = e_2;
                let _e1090 = unnamed_4.B_X.mnG2_;
                local_5 = (_e1083 * (_e1086 + (_e1087 * _e1090)));
            } else {
                let _e1094 = e_2;
                let _e1098 = unnamed_4.B_X.mnG1_;
                local_5 = (max(_e1094, -0.3f) * max(_e1098, -1.2f));
            }
            let _e1101 = local_5;
            glow = (vec3<f32>(_e1070, _e1073, _e1076) * exp((_e1080 + _e1101)));
            let _e1105 = ring0_;
            shine = _e1105;
            let _e1108 = unnamed_4.B_X.mnGG;
            let _e1110 = d_1;
            if ((_e1108 > 0f) && (_e1110 > 0.75f)) {
                let _e1113 = S;
                param_54 = _e1113;
                let _e1114 = s2l_u0028_vf3_u003b((&param_54));
                let _e1115 = glow;
                param_55 = (_e1114 + _e1115);
                let _e1117 = l2s_u0028_vf3_u003b((&param_55));
                shine = dot(_e1117, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
                let _e1119 = S;
                param_56 = _e1119;
                let _e1120 = s2l_u0028_vf3_u003b((&param_56));
                let _e1121 = glow;
                let _e1122 = stay;
                let _e1123 = d_1;
                param_57 = (_e1120 + (_e1121 * (_e1122 * smoothstep(0.75f, 0.9f, _e1123))));
                let _e1128 = l2s_u0028_vf3_u003b((&param_57));
                S = _e1128;
            }
            let _e1129 = S;
            back = _e1129;
            let _e1130 = S;
            ring = dot(_e1130, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1134 = unnamed_4.B_X.mnLow;
            let _e1135 = ring;
            gap = max((_e1134 - _e1135), 0.001f);
            let _e1138 = y0_;
            let _e1139 = ring;
            let _e1142 = gap;
            t_1 = (max((_e1138 - _e1139), 0f) / _e1142);
            let _e1146 = unnamed_4.B_X.mnT;
            let _e1149 = unnamed_4.B_X.mnLow;
            let _e1152 = unnamed_4.B_X.mnMid;
            let _e1156 = unnamed_4.B_X.mnK;
            let _e1159 = ring;
            let _e1160 = gap;
            low = max((_e1146 * pow((_e1149 / _e1152), _e1156)), (_e1159 + (0.08f * _e1160)));
            let _e1164 = low;
            let _e1165 = ring;
            let _e1167 = gap;
            a_8 = ((((_e1164 - _e1165) / _e1167) - 0.03f) / 0.97f);
            let _e1171 = b0_;
            m_3 = _e1171;
            let _e1172 = y0_;
            let _e1173 = ring;
            if (_e1172 > (_e1173 + 0.00001f)) {
                let _e1176 = y0_;
                let _e1179 = unnamed_4.B_X.mnLow;
                if (_e1176 > _e1179) {
                    let _e1183 = unnamed_4.B_X.mnT;
                    let _e1184 = y0_;
                    let _e1187 = unnamed_4.B_X.mnMid;
                    let _e1191 = unnamed_4.B_X.mnK;
                    let _e1194 = low;
                    local_6 = max((_e1183 * pow((_e1184 / _e1187), _e1191)), _e1194);
                } else {
                    let _e1196 = ring;
                    let _e1197 = gap;
                    let _e1198 = a_8;
                    let _e1199 = t_1;
                    let _e1201 = a_8;
                    let _e1204 = t_1;
                    local_6 = (_e1196 + (_e1197 * ((_e1198 * _e1199) + (((1f - _e1201) * 0.03f) * (1f - exp((-(_e1204) / 0.03f)))))));
                }
                let _e1213 = local_6;
                y1_ = _e1213;
                let _e1214 = b0_;
                let _e1215 = y1_;
                let _e1216 = y0_;
                m_3 = (_e1214 * (_e1215 / _e1216));
                let _e1221 = unnamed_4.B_X.mnHalo;
                edge = select(0.97f, 0.85f, (_e1221 > 0f));
                let _e1224 = S;
                let _e1225 = b0_;
                let _e1226 = S;
                let _e1228 = y1_;
                let _e1229 = ring;
                let _e1231 = y0_;
                let _e1232 = ring;
                let _e1237 = m_3;
                let _e1239 = y0_;
                let _e1242 = unnamed_4.B_X.mnLow;
                let _e1246 = unnamed_4.B_X.mnMid;
                let _e1249 = unnamed_4.B_X.mnLow;
                let _e1251 = gap;
                let _e1257 = edge;
                let _e1259 = edge;
                let _e1260 = d_1;
                let _e1264 = m_3;
                m_3 = (_e1264 + (((_e1224 + ((_e1225 - _e1226) * ((_e1228 - _e1229) / (_e1231 - _e1232)))) - _e1237) * ((1f - smoothstep(0f, 1f, ((_e1239 - _e1242) / max((_e1246 - _e1249), (0.35f * _e1251))))) * smoothstep((_e1257 - 0.11f), _e1259, _e1260))));
            }
            let _e1266 = d_1;
            let _e1268 = d_1;
            let _e1270 = shine;
            let _e1272 = shine;
            let _e1276 = unnamed_4.B_X.mnLow;
            let _e1277 = shine;
            let _e1282 = y0_;
            far = max(smoothstep(1f, 1.12f, _e1266), (smoothstep(0.82f, 0.9f, _e1268) * (1f - smoothstep((_e1270 + 0.05f), ((_e1272 + 0.08f) + (0.6f * max((_e1276 - _e1277), 0f))), _e1282))));
            let _e1287 = far;
            let _e1288 = (_e1287 > 0f);
            phi_2626_ = _e1288;
            if _e1288 {
                let _e1291 = unnamed_4.B_X.mnGG;
                phi_2626_ = (_e1291 > 0f);
            }
            let _e1294 = phi_2626_;
            if _e1294 {
                let _e1295 = b0_;
                param_58 = _e1295;
                let _e1296 = s2l_u0028_vf3_u003b((&param_58));
                l0_ = max(_e1296, vec3<f32>(0.00001f, 0.00001f, 0.00001f));
                let _e1298 = glow;
                let _e1299 = stay;
                g_1 = (_e1298 * (1f - _e1299));
                let _e1302 = g_1;
                let _e1303 = l0_;
                u_1 = (_e1302 / _e1303);
                let _e1305 = u_1;
                let _e1306 = u_1;
                u_1 = (_e1306 * _e1305);
                let _e1308 = l0_;
                let _e1309 = g_1;
                let _e1310 = u_1;
                let _e1311 = u_1;
                let _e1319 = l0_;
                let _e1320 = S;
                param_59 = _e1320;
                let _e1321 = s2l_u0028_vf3_u003b((&param_59));
                let _e1322 = d_1;
                v_4 = max((_e1308 - (_e1309 / sqrt(sqrt((vec3(1f) + (_e1310 * _e1311)))))), min(_e1319, (_e1321 * (0.95f * (1f - smoothstep(1.15f, 1.6f, _e1322))))));
                let _e1329 = m_3;
                let _e1330 = v_4;
                param_60 = _e1330;
                let _e1331 = l2s_u0028_vf3_u003b((&param_60));
                let _e1332 = far;
                m_3 = mix(_e1329, _e1331, vec3(_e1332));
            }
            let _e1337 = unnamed_4.B_X.mnGG;
            if (_e1337 > 0f) {
                let _e1341 = unnamed_4.B_X.mnZone;
                local_7 = (0.8f * _e1341);
            } else {
                let _e1345 = unnamed_4.B_X.mnZone;
                local_7 = min(1.08f, (0.8f * _e1345));
            }
            let _e1348 = local_7;
            let _e1351 = unnamed_4.B_X.mnZone;
            let _e1352 = d_1;
            let _e1357 = unnamed_1.B_P[50i];
            let _e1364 = unnamed_1.B_P[23i];
            let _e1367 = unnamed_1.B_P[25i];
            w_1 = (((1f - smoothstep(_e1348, _e1351, _e1352)) * (1f - clamp((_e1357 * 8f), 0f, 1f))) * (1f - clamp((_e1364 * _e1367), 0f, 1f)));
            let _e1372 = m_3;
            let _e1373 = b0_;
            let _e1375 = w_1;
            let _e1377 = c_10;
            c_10 = (_e1377 + ((_e1372 - _e1373) * _e1375));
            let _e1379 = w_1;
            let _e1382 = unnamed_4.B_X.mnDim;
            let _e1384 = t_1;
            lunaH = ((_e1379 * _e1382) * min(_e1384, 1f));
            let _e1387 = d_1;
            let _e1389 = y0_;
            let _e1390 = shine;
            let _e1394 = unnamed_4.B_X.mnLow;
            let _e1395 = shine;
            isSky = max(smoothstep(0.93f, 1.03f, _e1387), (1f - clamp(((_e1389 - _e1390) / max((_e1394 - _e1395), 0.02f)), 0f, 1f)));
        }
        let _e1404 = unnamed_4.B_X.mnAdd;
        let _e1406 = d_1;
        if ((_e1404 > 0f) && (_e1406 < 12f)) {
            let _e1409 = q_2;
            let _e1412 = unnamed_4.B_X.mnLitX;
            let _e1415 = unnamed_4.B_X.mnLitY;
            let _e1421 = unnamed_4.B_X.mnLitR;
            let _e1426 = unnamed_4.B_X.mnWide;
            x_4 = (max((length((_e1409 - vec2<f32>(_e1412, _e1415))) - _e1421), 0f) / _e1426);
            let _e1430 = unnamed_4.B_X.mnHR;
            let _e1433 = unnamed_4.B_X.mnHG;
            let _e1436 = unnamed_4.B_X.mnHB;
            let _e1440 = unnamed_4.B_X.mnAdd;
            let _e1441 = x_4;
            let _e1445 = x_4;
            let _e1451 = d_1;
            g_2 = (vec3<f32>(_e1430, _e1433, _e1436) * ((_e1440 * ((0.5f * exp((-1.6f * _e1441))) + (0.5f * exp((-0.45f * _e1445))))) * (1f - smoothstep(7f, 12f, _e1451))));
            let _e1456 = c_10;
            param_61 = clamp(_e1456, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1458 = s2l_u0028_vf3_u003b((&param_61));
            l0_1 = _e1458;
            let _e1459 = l0_1;
            let _e1460 = g_2;
            let _e1461 = isSky;
            let _e1463 = l0_1;
            param_62 = (_e1459 + ((_e1460 * _e1461) * (vec3(1f) - _e1463)));
            let _e1468 = l2s_u0028_vf3_u003b((&param_62));
            let _e1469 = l0_1;
            param_63 = _e1469;
            let _e1470 = l2s_u0028_vf3_u003b((&param_63));
            let _e1472 = c_10;
            c_10 = (_e1472 + (_e1468 - _e1470));
            let _e1474 = back;
            param_64 = _e1474;
            let _e1475 = s2l_u0028_vf3_u003b((&param_64));
            l0_1 = _e1475;
            let _e1476 = l0_1;
            let _e1477 = g_2;
            let _e1478 = l0_1;
            param_65 = (_e1476 + (_e1477 * (vec3(1f) - _e1478)));
            let _e1483 = l2s_u0028_vf3_u003b((&param_65));
            let _e1484 = c_10;
            let _e1487 = d_1;
            let _e1489 = d_1;
            let _e1494 = c_10;
            c_10 = (_e1494 + (max((_e1483 - _e1484), vec3<f32>(0f, 0f, 0f)) * (smoothstep(0.8f, 0.92f, _e1487) * (1f - smoothstep(1.1f, 1.4f, _e1489)))));
        }
    }
    let _e1498 = unnamed_4.B_X.lutAmt;
    withLut = (_e1498 > 0f);
    let _e1502 = unnamed_1.B_P[17i];
    let _e1505 = unnamed_1.B_P[19i];
    let _e1509 = unnamed_1.B_P[29i];
    let _e1513 = unnamed_1.B_P[34i];
    let _e1518 = unnamed_1.B_P[26i];
    let _e1522 = unnamed_1.B_P[28i];
    let _e1527 = unnamed_1.B_P[20i];
    let _e1531 = unnamed_1.B_P[22i];
    let _e1536 = unnamed_1.B_P[23i];
    let _e1540 = unnamed_1.B_P[25i];
    riskX = (((((_e1502 * _e1505) + ((0.5f * _e1509) * _e1513)) + ((0.4f * _e1518) * _e1522)) + ((0.3f * _e1527) * _e1531)) + ((0.25f * _e1536) * _e1540));
    let _e1543 = c_10;
    param_66 = _e1543;
    let _e1544 = toLin22_u0028_vf3_u003b((&param_66));
    lin = _e1544;
    let _e1547 = unnamed_1.B_P[0i];
    let _e1549 = lin;
    lin = (_e1549 * exp2(_e1547));
    let _e1553 = unnamed_1.B_P[8i];
    let _e1557 = lin[0u];
    lin[0u] = (_e1557 * (1f + (_e1553 * 0.3f)));
    let _e1562 = unnamed_1.B_P[8i];
    let _e1566 = lin[2u];
    lin[2u] = (_e1566 * (1f - (_e1562 * 0.3f)));
    let _e1571 = unnamed_1.B_P[9i];
    let _e1575 = lin[1u];
    lin[1u] = (_e1575 * (1f - (_e1571 * 0.15f)));
    let _e1580 = unnamed_1.B_P[9i];
    let _e1584 = lin[0u];
    lin[0u] = (_e1584 * (1f + (_e1580 * 0.05f)));
    let _e1589 = unnamed_1.B_P[9i];
    let _e1593 = lin[2u];
    lin[2u] = (_e1593 * (1f + (_e1589 * 0.05f)));
    let _e1596 = uv_4;
    let _e1597 = textureSampleLevel(T_maskT, sLin, _e1596, 0f);
    mk = _e1597;
    let _e1599 = mk[1u];
    let _e1602 = lin;
    lin = (_e1602 * exp2((-2.2f * _e1599)));
    let _e1604 = lin;
    lc2_ = clamp(_e1604, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1606 = lc2_;
    let _e1610 = mk[0u];
    let _e1617 = lc2_;
    let _e1619 = lin;
    lin = (_e1619 + ((vec3(1f) - pow((vec3(1f) - _e1606), vec3((1f + (1.9f * _e1610))))) - _e1617));
    let _e1621 = withLut;
    if !(_e1621) {
    }
    let _e1625 = unnamed_1.B_P[0i];
    let _e1628 = withLut;
    let _e1629 = riskX;
    risk = clamp(((0.35f * max(_e1625, 0f)) + select(_e1629, 0f, _e1628)), 0f, 1f);
    let _e1633 = risk;
    if (_e1633 > 0f) {
        let _e1635 = risk;
        let _e1638 = lin;
        param_67 = _e1638;
        param_68 = (1f - (0.45f * _e1635));
        let _e1639 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_67), (&param_68));
        lin = _e1639;
    }
    let _e1640 = lin;
    param_69 = _e1640;
    let _e1641 = toSrgb22_u0028_vf3_u003b((&param_69));
    c_10 = _e1641;
    let _e1644 = unnamed_1.B_P[4i];
    wp = (1f - (_e1644 * 0.2f));
    let _e1649 = unnamed_1.B_P[5i];
    bp = (-(_e1649) * 0.1f);
    let _e1652 = c_10;
    let _e1653 = bp;
    let _e1656 = wp;
    let _e1657 = bp;
    c_10 = ((_e1652 - vec3(_e1653)) / vec3((_e1656 - _e1657)));
    let _e1661 = c_10;
    l_4 = dot(_e1661, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1663 = l_4;
    sm = pow(clamp((1f - _e1663), 0f, 1f), 2f);
    let _e1667 = l_4;
    hm = pow(clamp(_e1667, 0f, 1f), 2f);
    let _e1672 = unnamed_1.B_P[3i];
    let _e1674 = sm;
    let _e1676 = c_10;
    c_10 = (_e1676 + vec3(((_e1672 * 0.3f) * _e1674)));
    let _e1681 = unnamed_1.B_P[2i];
    let _e1683 = hm;
    let _e1685 = c_10;
    c_10 = (_e1685 + vec3(((_e1681 * 0.3f) * _e1683)));
    let _e1688 = c_10;
    c_10 = max(_e1688, vec3<f32>(0f, 0f, 0f));
    let _e1692 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1692, 0.25f, 0.7f), 0.6f);
    let _e1695 = c_10;
    cc_1 = clamp(_e1695, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1697 = cc_1;
    let _e1699 = pv;
    let _e1702 = cc_1;
    let _e1703 = pv;
    let _e1707 = pv;
    let _e1713 = pv;
    let _e1715 = cc_1;
    param_70 = _e1715;
    param_71 = vec3(_e1713);
    let _e1716 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_70), (&param_71));
    param_72 = vec3<f32>(0f, 0f, 0f);
    param_73 = vec3<f32>(1f, 1f, 1f);
    param_74 = _e1716;
    let _e1717 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_72), (&param_73), (&param_74));
    tt = mix(((_e1697 * 0.5f) / vec3(_e1699)), (vec3(0.5f) + (((_e1702 - vec3(_e1703)) * 0.5f) / vec3((1f - _e1707)))), _e1717);
    let _e1719 = tt;
    let _e1720 = tt;
    let _e1722 = tt;
    ss = ((_e1719 * _e1720) * (vec3(3f) - (_e1722 * 2f)));
    let _e1727 = ss;
    let _e1729 = pv;
    let _e1731 = pv;
    let _e1732 = ss;
    let _e1736 = pv;
    let _e1741 = ss;
    param_75 = _e1741;
    param_76 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1742 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_75), (&param_76));
    param_77 = vec3<f32>(0f, 0f, 0f);
    param_78 = vec3<f32>(1f, 1f, 1f);
    param_79 = _e1742;
    let _e1743 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_77), (&param_78), (&param_79));
    sc = mix(((_e1727 * 2f) * _e1729), (vec3(_e1731) + (((_e1732 - vec3(0.5f)) * 2f) * (1f - _e1736))), _e1743);
    let _e1745 = c_10;
    let _e1746 = sc;
    let _e1749 = unnamed_1.B_P[1i];
    c_10 = mix(_e1745, _e1746, vec3(clamp(_e1749, 0f, 1f)));
    let _e1755 = unnamed_1.B_P[1i];
    if (_e1755 < 0f) {
        let _e1757 = c_10;
        let _e1758 = pv;
        let _e1762 = pv;
        let _e1763 = pv;
        w_2 = (vec3(1f) - clamp((abs((_e1757 - vec3(_e1758))) / vec3(max(_e1762, (1f - _e1763)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e1771 = c_10;
        let _e1772 = pv;
        let _e1776 = unnamed_1.B_P[1i];
        let _e1779 = w_2;
        c_10 = mix(_e1771, vec3(_e1772), (_e1779 * (-(_e1776) * 0.5f)));
    }
    let _e1784 = unnamed_1.B_P[15i];
    if (_e1784 > 0f) {
        let _e1788 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e1788, 0.7f)));
        let _e1792 = c_10;
        let _e1793 = kn;
        over = max((_e1792 - vec3(_e1793)), vec3<f32>(0f, 0f, 0f));
        let _e1797 = c_10;
        let _e1798 = over;
        let _e1800 = kn;
        let _e1802 = over;
        let _e1803 = kn;
        c_10 = ((_e1797 - _e1798) + (tanh((_e1802 / vec3((1f - _e1803)))) * (1f - _e1800)));
    }
    let _e1810 = withLut;
    if !(_e1810) {
        let _e1814 = unnamed_1.B_P[14i];
        if (_e1814 > 0f) {
            let _e1816 = c_10;
            param_80 = _e1816;
            let _e1819 = unnamed_4.B_X.imgBlack;
            param_81 = _e1819;
            let _e1820 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_80), (&param_81));
            c_10 = _e1820;
        }
    }
    let _e1821 = c_10;
    g0_ = dot(_e1821, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1824 = c_10[0u];
    let _e1826 = c_10[1u];
    let _e1828 = c_10[2u];
    let _e1832 = c_10[0u];
    let _e1834 = c_10[1u];
    let _e1836 = c_10[2u];
    satM = (max(_e1824, max(_e1826, _e1828)) - min(_e1832, min(_e1834, _e1836)));
    let _e1842 = unnamed_1.B_P[10i];
    let _e1846 = unnamed_1.B_P[11i];
    let _e1847 = satM;
    k = ((1f + _e1842) * (1f + (_e1846 * (1f - clamp((_e1847 * 1.5f), 0f, 1f)))));
    let _e1854 = k;
    dk = (_e1854 - 1f);
    let _e1856 = dk;
    if (_e1856 > 0f) {
        let _e1858 = g0_;
        let _e1862 = g0_;
        let _e1867 = dk;
        dk = (_e1867 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e1858))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e1862)))));
    }
    let _e1869 = dk;
    k = (1f + _e1869);
    let _e1871 = g0_;
    let _e1873 = c_10;
    let _e1874 = k;
    c_10 = max(mix(vec3(_e1871), _e1873, vec3(_e1874)), vec3<f32>(0f, 0f, 0f));
    let _e1878 = withLut;
    if !(_e1878) {
    }
    let _e1880 = c_10;
    param_82 = _e1880;
    let _e1881 = uv_4;
    param_83 = _e1881;
    let _e1884 = unnamed_4.B_X.skinGain;
    param_84 = _e1884;
    let _e1885 = size_2;
    param_85 = _e1885;
    let _e1888 = unnamed_4.B_X.blurScale;
    param_86 = _e1888;
    let _e1891 = unnamed_4.B_X.r2_;
    param_87 = _e1891;
    param_88 = 0f;
    let _e1892 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_82), (&param_83), (&param_84), (&param_85), (&param_86), (&param_87), (&param_88));
    c_10 = _e1892;
    let _e1895 = unnamed_4.B_X.hslAny;
    if (_e1895 > 0.5f) {
        let _e1897 = c_10;
        param_89 = clamp(_e1897, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1899 = rgb2hsv_u0028_vf3_u003b((&param_89));
        hsv = _e1899;
        let _e1901 = hsv[1u];
        sw_1 = smoothstep(0.02f, 0.2f, _e1901);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e1904 = hsv[0u];
        param_90 = _e1904;
        param_91 = 0f;
        let _e1907 = unnamed_1.B_P[90i];
        param_92 = _e1907;
        let _e1910 = unnamed_1.B_P[98i];
        param_93 = _e1910;
        let _e1913 = unnamed_1.B_P[106i];
        param_94 = _e1913;
        let _e1914 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92), (&param_93), (&param_94));
        let _e1915 = d_2;
        d_2 = (_e1915 + _e1914);
        let _e1918 = hsv[0u];
        param_95 = _e1918;
        param_96 = 30f;
        let _e1921 = unnamed_1.B_P[91i];
        param_97 = _e1921;
        let _e1924 = unnamed_1.B_P[99i];
        param_98 = _e1924;
        let _e1927 = unnamed_1.B_P[107i];
        param_99 = _e1927;
        let _e1928 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
        let _e1929 = d_2;
        d_2 = (_e1929 + _e1928);
        let _e1932 = hsv[0u];
        param_100 = _e1932;
        param_101 = 60f;
        let _e1935 = unnamed_1.B_P[92i];
        param_102 = _e1935;
        let _e1938 = unnamed_1.B_P[100i];
        param_103 = _e1938;
        let _e1941 = unnamed_1.B_P[108i];
        param_104 = _e1941;
        let _e1942 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
        let _e1943 = d_2;
        d_2 = (_e1943 + _e1942);
        let _e1946 = hsv[0u];
        param_105 = _e1946;
        param_106 = 120f;
        let _e1949 = unnamed_1.B_P[93i];
        param_107 = _e1949;
        let _e1952 = unnamed_1.B_P[101i];
        param_108 = _e1952;
        let _e1955 = unnamed_1.B_P[109i];
        param_109 = _e1955;
        let _e1956 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
        let _e1957 = d_2;
        d_2 = (_e1957 + _e1956);
        let _e1960 = hsv[0u];
        param_110 = _e1960;
        param_111 = 180f;
        let _e1963 = unnamed_1.B_P[94i];
        param_112 = _e1963;
        let _e1966 = unnamed_1.B_P[102i];
        param_113 = _e1966;
        let _e1969 = unnamed_1.B_P[110i];
        param_114 = _e1969;
        let _e1970 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_110), (&param_111), (&param_112), (&param_113), (&param_114));
        let _e1971 = d_2;
        d_2 = (_e1971 + _e1970);
        let _e1974 = hsv[0u];
        param_115 = _e1974;
        param_116 = 240f;
        let _e1977 = unnamed_1.B_P[95i];
        param_117 = _e1977;
        let _e1980 = unnamed_1.B_P[103i];
        param_118 = _e1980;
        let _e1983 = unnamed_1.B_P[111i];
        param_119 = _e1983;
        let _e1984 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
        let _e1985 = d_2;
        d_2 = (_e1985 + _e1984);
        let _e1988 = hsv[0u];
        param_120 = _e1988;
        param_121 = 280f;
        let _e1991 = unnamed_1.B_P[96i];
        param_122 = _e1991;
        let _e1994 = unnamed_1.B_P[104i];
        param_123 = _e1994;
        let _e1997 = unnamed_1.B_P[112i];
        param_124 = _e1997;
        let _e1998 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_120), (&param_121), (&param_122), (&param_123), (&param_124));
        let _e1999 = d_2;
        d_2 = (_e1999 + _e1998);
        let _e2002 = hsv[0u];
        param_125 = _e2002;
        param_126 = 320f;
        let _e2005 = unnamed_1.B_P[97i];
        param_127 = _e2005;
        let _e2008 = unnamed_1.B_P[105i];
        param_128 = _e2008;
        let _e2011 = unnamed_1.B_P[113i];
        param_129 = _e2011;
        let _e2012 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_125), (&param_126), (&param_127), (&param_128), (&param_129));
        let _e2013 = d_2;
        d_2 = (_e2013 + _e2012);
        let _e2016 = hsv[0u];
        let _e2018 = d_2[0u];
        let _e2019 = sw_1;
        hsv[0u] = fract((_e2016 + (((_e2018 * _e2019) * 30f) / 360f)));
        let _e2027 = hsv[1u];
        let _e2029 = d_2[1u];
        let _e2030 = sw_1;
        hsv[1u] = clamp((_e2027 * (1f + (_e2029 * _e2030))), 0f, 1f);
        let _e2037 = hsv[2u];
        let _e2039 = d_2[2u];
        let _e2040 = sw_1;
        hsv[2u] = clamp((_e2037 * (1f + ((_e2039 * _e2040) * 0.5f))), 0f, 1f);
        let _e2047 = hsv;
        param_130 = _e2047;
        let _e2048 = hsv2rgb_u0028_vf3_u003b((&param_130));
        c_10 = _e2048;
    }
    let _e2049 = withLut;
    if _e2049 {
        let _e2050 = c_10;
        q_3 = ((clamp(_e2050, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2055 = q_3;
        let _e2056 = textureSampleLevel(T_lut, sLin, _e2055, 0f);
        lc = _e2056.xyz;
        let _e2058 = c_10;
        let _e2059 = lc;
        let _e2060 = c_10;
        let _e2064 = unnamed_4.B_X.lutAmt;
        o_1 = (_e2058 + ((_e2059 - _e2060) * _e2064));
        let _e2069 = unnamed_4.B_X.lutAmt;
        if (_e2069 > 1f) {
            let _e2071 = o_1;
            yo = dot(_e2071, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2073 = c_10;
            let _e2074 = c_10;
            cc_2 = (_e2073 - vec3(dot(_e2074, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2078 = o_1;
            let _e2079 = yo;
            co = (_e2078 - vec3(_e2079));
            let _e2082 = cc_2;
            n = length(_e2082);
            let _e2084 = n;
            if (_e2084 > 0.00001f) {
                let _e2086 = cc_2;
                let _e2087 = n;
                u_2 = (_e2086 / vec3(_e2087));
                let _e2090 = lc;
                let _e2091 = lc;
                let _e2095 = u_2;
                pf = min(dot((_e2090 - vec3(dot(_e2091, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2095), 0f);
                let _e2098 = co;
                let _e2099 = u_2;
                po = dot(_e2098, _e2099);
                let _e2101 = po;
                let _e2102 = pf;
                if (_e2101 < _e2102) {
                    let _e2104 = pf;
                    let _e2105 = po;
                    let _e2107 = u_2;
                    let _e2109 = co;
                    co = (_e2109 + (_e2107 * (_e2104 - _e2105)));
                }
            }
            let _e2111 = yo;
            let _e2112 = co;
            o_1 = (vec3(_e2111) + _e2112);
        }
        let _e2115 = o_1;
        c_10 = clamp(_e2115, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2119 = unnamed_1.B_P[14i];
        if (_e2119 > 0f) {
            let _e2121 = c_10;
            param_131 = _e2121;
            let _e2124 = unnamed_4.B_X.imgBlack;
            param_132 = _e2124;
            let _e2125 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_131), (&param_132));
            c_10 = _e2125;
        }
    }
    let _e2128 = unnamed_1.B_P[75i];
    let _e2129 = (_e2128 > 0f);
    phi_3612_ = _e2129;
    if !(_e2129) {
        let _e2133 = unnamed_1.B_P[77i];
        phi_3612_ = (_e2133 > 0f);
    }
    let _e2136 = phi_3612_;
    phi_3619_ = _e2136;
    if !(_e2136) {
        let _e2140 = unnamed_1.B_P[79i];
        phi_3619_ = (_e2140 > 0f);
    }
    let _e2143 = phi_3619_;
    if _e2143 {
        let _e2144 = c_10;
        c_10 = max(_e2144, vec3<f32>(0f, 0f, 0f));
        let _e2146 = c_10;
        lq = dot(clamp(_e2146, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2149 = lq;
        shM = pow(clamp((1f - _e2149), 0f, 1f), 1.4f);
        let _e2153 = lq;
        hiM = pow(clamp(_e2153, 0f, 1f), 1.4f);
        let _e2156 = lq;
        mdM = (1f - abs(((2f * _e2156) - 1f)));
        let _e2161 = mdM;
        let _e2162 = mdM;
        let _e2164 = mdM;
        mdM = ((_e2161 * _e2162) * (3f - (2f * _e2164)));
        let _e2170 = unnamed_1.B_P[74i];
        param_133 = (_e2170 / 360f);
        let _e2172 = hue2rgb_u0028_f1_u003b((&param_133));
        sc3_ = _e2172;
        let _e2175 = unnamed_1.B_P[76i];
        param_134 = (_e2175 / 360f);
        let _e2177 = hue2rgb_u0028_f1_u003b((&param_134));
        hc3_ = _e2177;
        let _e2180 = unnamed_1.B_P[78i];
        param_135 = (_e2180 / 360f);
        let _e2182 = hue2rgb_u0028_f1_u003b((&param_135));
        mc3_ = _e2182;
        let _e2183 = c_10;
        let _e2184 = sc3_;
        let _e2189 = unnamed_1.B_P[75i];
        let _e2191 = shM;
        let _e2198 = hc3_;
        let _e2203 = unnamed_1.B_P[77i];
        let _e2205 = hiM;
        let _e2212 = mc3_;
        let _e2217 = unnamed_1.B_P[79i];
        let _e2219 = mdM;
        ct = (((_e2183 * (vec3(1f) + ((_e2184 - vec3(1f)) * min(((_e2189 * 0.9f) * _e2191), 1f)))) * (vec3(1f) + ((_e2198 - vec3(1f)) * min(((_e2203 * 0.4f) * _e2205), 1f)))) * (vec3(1f) + ((_e2212 - vec3(1f)) * min(((_e2217 * 0.7f) * _e2219), 1f))));
        let _e2226 = ct;
        let _e2227 = c_10;
        let _e2229 = ct;
        c_10 = (_e2226 * min((dot(_e2227, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2229, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2237 = unnamed_4.B_X.capOn;
    if (_e2237 > 0.5f) {
        let _e2239 = org;
        lo_1 = dot(_e2239, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2241 = c_10;
        lc_1 = dot(_e2241, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2243 = c_10;
        let _e2244 = lc_1;
        cn3_ = (_e2243 - vec3(_e2244));
        let _e2247 = org;
        let _e2248 = lo_1;
        co_1 = length((_e2247 - vec3(_e2248)));
        let _e2252 = cn3_;
        cn = length(_e2252);
        let _e2254 = cn;
        if (_e2254 > 0.0001f) {
            let _e2256 = lc_1;
            lq_1 = clamp(_e2256, 0f, 1f);
            let _e2258 = lq_1;
            let _e2261 = lq_1;
            let _e2267 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2258)) * clamp((_e2261 / 0.4f), 0.2f, 1f)) * _e2267);
            let _e2269 = co_1;
            let _e2272 = unnamed_4.B_X.capY;
            let _e2274 = budget;
            allow = ((_e2269 * _e2272) + _e2274);
            let _e2276 = cn;
            let _e2277 = allow;
            xq = (_e2276 / _e2277);
            let _e2279 = xq;
            if (_e2279 < 0.7f) {
                let _e2281 = xq;
                local_8 = _e2281;
            } else {
                let _e2282 = xq;
                local_8 = (0.7f + (0.3f * tanh(((_e2282 - 0.7f) / 0.3f))));
            }
            let _e2288 = local_8;
            yq = _e2288;
            let _e2289 = lc_1;
            let _e2290 = cn3_;
            let _e2291 = yq;
            let _e2292 = allow;
            let _e2294 = cn;
            c_10 = (vec3(_e2289) + (_e2290 * ((_e2291 * _e2292) / _e2294)));
        }
    }
    let _e2301 = unnamed_4.B_X.curveOn;
    if (_e2301 > 0.5f) {
        let _e2303 = c_10;
        q_4 = clamp(_e2303, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2306 = q_4[0u];
        param_136 = _e2306;
        let _e2307 = tbl_u0028_f1_u003b((&param_136));
        param_137 = 256i;
        let _e2309 = q_4[1u];
        param_138 = _e2309;
        let _e2310 = tbl_1_u0028_i1_u003b_f1_u003b((&param_137), (&param_138));
        param_139 = 512i;
        let _e2312 = q_4[2u];
        param_140 = _e2312;
        let _e2313 = tbl_1_u0028_i1_u003b_f1_u003b((&param_139), (&param_140));
        c_10 = vec3<f32>(_e2307, _e2310, _e2313);
    }
    let _e2315 = fuv;
    r_1 = (length((_e2315 - vec2(0.5f))) * 1.4142f);
    let _e2322 = unnamed_1.B_P[16i];
    let _e2324 = r_1;
    let _e2328 = c_10;
    c_10 = (_e2328 * (1f + ((_e2322 * 0.8f) * smoothstep(0.25f, 1f, _e2324))));
    let _e2332 = unnamed_4.B_X.r4_;
    if (_e2332 > 0.5f) {
        let _e2334 = org;
        let _e2335 = org;
        co_2 = (_e2334 - vec3(dot(_e2335, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2339 = c_10;
        cf = clamp(_e2339, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2341 = cf;
        let _e2343 = cf;
        cf = (_e2343 - vec3(dot(_e2341, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2346 = cf;
        let _e2347 = co_2;
        let _e2349 = co_2;
        let _e2350 = co_2;
        keep = clamp((dot(_e2346, _e2347) / max(dot(_e2349, _e2350), 0.0001f)), 0f, 1f);
        let _e2355 = keep;
        let _e2359 = unnamed_1.B_P[23i];
        let _e2362 = unnamed_1.B_P[25i];
        let _e2367 = wide;
        wide = (_e2367 * ((_e2355 * 1f) * (1f - clamp((_e2359 * _e2362), 0f, 1f))));
    }
    let _e2371 = unnamed_1.B_P[40i];
    if (_e2371 > 0f) {
        let _e2373 = c_10;
        cg = clamp(_e2373, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2375 = cg;
        lum = dot(_e2375, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2377 = dU;
        let _e2378 = outSize_1;
        let _e2383 = unnamed_4.B_X.grainScale;
        posFull = ((_e2377 + (_e2378 * 0.5f)) * _e2383);
        let _e2385 = posFull;
        param_141 = (_e2385 / vec2(1024f));
        let _e2390 = unnamed_4.B_X.grainLod;
        param_142 = _e2390;
        let _e2391 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_141), (&param_142));
        gt = _e2391;
        let _e2393 = gt[0u];
        g3_ = vec3(_e2393);
        let _e2397 = unnamed_1.B_P[43i];
        if (_e2397 > 0f) {
            let _e2401 = unnamed_1.B_P[43i];
            let _e2405 = gt[0u];
            let _e2410 = unnamed_1.B_P[43i];
            let _e2412 = gt;
            g3_ = ((vec3(_e2405) * sqrt((1f - _e2401))) + (_e2412.yzw * sqrt(_e2410)));
        }
        let _e2416 = lum;
        param_143 = _e2416;
        let _e2417 = grainCurve_u0028_f1_u003b((&param_143));
        let _e2420 = cg[0u];
        param_144 = _e2420;
        let _e2421 = grainCurve_u0028_f1_u003b((&param_144));
        let _e2423 = cg[1u];
        param_145 = _e2423;
        let _e2424 = grainCurve_u0028_f1_u003b((&param_145));
        let _e2426 = cg[2u];
        param_146 = _e2426;
        let _e2427 = grainCurve_u0028_f1_u003b((&param_146));
        curve = mix(vec3(_e2417), vec3<f32>(_e2421, _e2424, _e2427), vec3(0.85f));
        let _e2433 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e2433 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2437 = g3_;
        let _e2438 = curve;
        let _e2442 = unnamed_1.B_P[40i];
        let _e2444 = ampL;
        let _e2448 = unnamed_4.B_X.grainGain;
        let _e2450 = lum;
        param_147 = _e2450;
        let _e2453 = unnamed_1.B_P[47i];
        param_148 = _e2453;
        let _e2456 = unnamed_1.B_P[48i];
        param_149 = _e2456;
        let _e2459 = unnamed_1.B_P[49i];
        param_150 = _e2459;
        let _e2460 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_147), (&param_148), (&param_149), (&param_150));
        let _e2463 = c_10;
        c_10 = (_e2463 + ((_e2437 * _e2438) * ((((_e2442 * 0.117f) * _e2444) * _e2448) * _e2460)));
    }
    let _e2465 = c_10;
    res = clamp(_e2465, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2467 = frL;
    frC = clamp(_e2467.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2470 = wide;
    let _e2471 = res;
    res = (_e2471 + _e2470);
    let _e2473 = gid;
    let _e2476 = unnamed.TILE;
    let _e2480 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2473) - bitcast<vec2<i32>>(_e2476.xy)), vec4<f32>(_e2480.x, _e2480.y, _e2480.z, 1f));
    return;
}

fn s2lx_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_151: vec3<f32>;

    let _e343 = (*c_11);
    let _e345 = (*c_11);
    param_151 = abs(_e345);
    let _e347 = s2l_u0028_vf3_u003b((&param_151));
    return (sign(_e343) * _e347);
}

fn srgb2p3_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_152: vec3<f32>;
    var p_3: vec3<f32>;
    var param_153: f32;
    var param_154: f32;
    var param_155: f32;

    let _e348 = (*c_12);
    param_152 = _e348;
    let _e349 = s2lx_u0028_vf3_u003b((&param_152));
    l_5 = _e349;
    let _e350 = l_5;
    let _e352 = l_5;
    let _e354 = l_5;
    p_3 = vec3<f32>(dot(_e350, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e352, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e354, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e358 = p_3[0u];
    param_153 = clamp(_e358, 0f, 1f);
    let _e360 = l2s1_u0028_f1_u003b((&param_153));
    let _e362 = p_3[1u];
    param_154 = clamp(_e362, 0f, 1f);
    let _e364 = l2s1_u0028_f1_u003b((&param_154));
    let _e366 = p_3[2u];
    param_155 = clamp(_e366, 0f, 1f);
    let _e368 = l2s1_u0028_f1_u003b((&param_155));
    return vec3<f32>(_e360, _e364, _e368);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
