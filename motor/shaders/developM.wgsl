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

struct Azar {
    AZAR: array<f32>,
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
@group(1) @binding(5)
var<storage> unnamed_1: Azar;
@group(1) @binding(0)
var<storage> unnamed_2: BB0_;
@group(0) @binding(10)
var T_frTex: texture_2d<f32>;
@group(2) @binding(0)
var frTxtSmp: sampler;
@group(0) @binding(0)
var T_src: texture_2d<f32>;
@group(2) @binding(1)
var sLin: sampler;
@group(0) @binding(9)
var T_dz: texture_2d_array<f32>;
@group(0) @binding(1)
var T_blurT: texture_2d<f32>;
@group(1) @binding(2)
var<storage> unnamed_3: BB2_;
@group(0) @binding(6)
var T_grainT: texture_2d<f32>;
@group(2) @binding(3)
var sGrain: sampler;
@group(1) @binding(15)
var<storage> unnamed_4: Tablas;
@group(0) @binding(8)
var T_dzGrainT: texture_2d<f32>;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(1)
var<storage> unnamed_5: BB1_;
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
@group(2) @binding(2)
var sDust: sampler;
@group(1) @binding(3)
var<storage> unnamed_6: BB3_;
@group(1) @binding(4)
var<storage> unnamed_7: BB4_;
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

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e475 = (*a);
    let _e476 = (*b);
    let _e477 = (*c);
    return select(_e475, _e476, _e477);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e474 = (*a_1);
    let _e475 = (*b_1);
    return (_e474 >= _e475);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e482 = (*uv);
    let _e483 = (*cell);
    f = (_e482 - _e483);
    let _e485 = (*cell);
    let _e487 = (*cell);
    let _e489 = (*cell);
    let _e491 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e485, vec2<f32>(127.1f, 311.7f)), dot(_e487, vec2<f32>(269.5f, 183.3f)), dot(_e489, vec2<f32>(419.2f, 371.9f)), dot(_e491, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e497 = f;
    let _e498 = f;
    let _e501 = h;
    param = _e501.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e503 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e503;
    let _e504 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e506 = h;
    f = (mix(_e497, (vec2(1f) - _e498), _e504) + _e506.zw);
    let _e509 = f;
    let _e510 = (*lod);
    let _e511 = textureSampleLevel(T_dzGrainT, sGrain, _e509, _e510);
    return _e511;
}

fn grainFetch_1_u0028_vf2_u003b_f1_u003b(uv_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>) -> vec4<f32> {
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

    let _e499 = (*uv_1);
    cell_1 = floor(_e499);
    let _e501 = (*uv_1);
    let _e502 = cell_1;
    f_1 = (_e501 - _e502);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e505 = f_1[0u];
    if (_e505 < 0.07f) {
        nb[0u] = -1f;
        let _e509 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e509 / 0.07f)));
    } else {
        let _e515 = f_1[0u];
        if (_e515 > 0.93f) {
            nb[0u] = 1f;
            let _e519 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e519) / 0.07f)));
        }
    }
    let _e526 = f_1[1u];
    if (_e526 < 0.07f) {
        nb[1u] = -1f;
        let _e530 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e530 / 0.07f)));
    } else {
        let _e536 = f_1[1u];
        if (_e536 > 0.93f) {
            nb[1u] = 1f;
            let _e540 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e540) / 0.07f)));
        }
    }
    let _e546 = w1_;
    let _e547 = w1_;
    let _e549 = w1_;
    w1_ = ((_e546 * _e547) * (vec2(3f) - (_e549 * 2f)));
    let _e555 = w1_[0u];
    let _e557 = w1_[1u];
    if ((_e555 + _e557) == 0f) {
        let _e560 = (*uv_1);
        param_5 = _e560;
        let _e561 = cell_1;
        param_6 = _e561;
        let _e562 = (*lod_1);
        param_7 = _e562;
        let _e563 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e563;
    }
    let _e564 = w1_;
    w0_ = (vec2(1f) - _e564);
    let _e568 = w0_[0u];
    let _e570 = w0_[1u];
    wa = (_e568 * _e570);
    let _e573 = w1_[0u];
    let _e575 = w0_[1u];
    wb = (_e573 * _e575);
    let _e578 = w0_[0u];
    let _e580 = w1_[1u];
    wc = (_e578 * _e580);
    let _e583 = w1_[0u];
    let _e585 = w1_[1u];
    wd = (_e583 * _e585);
    let _e587 = wa;
    let _e588 = (*uv_1);
    param_8 = _e588;
    let _e589 = cell_1;
    param_9 = _e589;
    let _e590 = (*lod_1);
    param_10 = _e590;
    let _e591 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e591 * _e587);
    let _e593 = wb;
    if (_e593 > 0f) {
        let _e595 = wb;
        let _e596 = cell_1;
        let _e598 = nb[0u];
        let _e601 = (*uv_1);
        param_11 = _e601;
        param_12 = (_e596 + vec2<f32>(_e598, 0f));
        let _e602 = (*lod_1);
        param_13 = _e602;
        let _e603 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e605 = r;
        r = (_e605 + (_e603 * _e595));
    }
    let _e607 = wc;
    if (_e607 > 0f) {
        let _e609 = wc;
        let _e610 = cell_1;
        let _e612 = nb[1u];
        let _e615 = (*uv_1);
        param_14 = _e615;
        param_15 = (_e610 + vec2<f32>(0f, _e612));
        let _e616 = (*lod_1);
        param_16 = _e616;
        let _e617 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e619 = r;
        r = (_e619 + (_e617 * _e609));
    }
    let _e621 = wd;
    if (_e621 > 0f) {
        let _e623 = wd;
        let _e624 = cell_1;
        let _e625 = nb;
        let _e627 = (*uv_1);
        param_17 = _e627;
        param_18 = (_e624 + _e625);
        let _e628 = (*lod_1);
        param_19 = _e628;
        let _e629 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e631 = r;
        r = (_e631 + (_e629 * _e623));
    }
    let _e633 = r;
    let _e634 = wa;
    let _e635 = wa;
    let _e637 = wb;
    let _e638 = wb;
    let _e641 = wc;
    let _e642 = wc;
    let _e645 = wd;
    let _e646 = wd;
    return (_e633 * inverseSqrt(((((_e634 * _e635) + (_e637 * _e638)) + (_e641 * _e642)) + (_e645 * _e646))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e479 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e479));
    let _e482 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e482);
    let _e484 = ws;
    let _e486 = wh;
    wm = max(((1f - _e484) - _e486), 0f);
    let _e489 = (*gs);
    let _e490 = ws;
    let _e492 = (*gm);
    let _e493 = wm;
    let _e496 = (*gh);
    let _e497 = wh;
    return (((_e489 * _e490) + (_e492 * _e493)) + (_e496 * _e497));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e475 = (*l_1);
    x = (clamp(_e475, 0f, 1f) * 32f);
    let _e478 = x;
    i = i32(min(floor(_e478), 31f));
    let _e482 = i;
    let _e485 = unnamed_4.GN[_e482];
    let _e486 = i;
    let _e490 = unnamed_4.GN[(_e486 + 1i)];
    let _e491 = x;
    let _e492 = i;
    return mix(_e485, _e490, (_e491 - f32(_e492)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<bool>;

    let _e482 = (*uv_2);
    let _e483 = (*cell_2);
    f_2 = (_e482 - _e483);
    let _e485 = (*cell_2);
    let _e487 = (*cell_2);
    let _e489 = (*cell_2);
    let _e491 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e485, vec2<f32>(127.1f, 311.7f)), dot(_e487, vec2<f32>(269.5f, 183.3f)), dot(_e489, vec2<f32>(419.2f, 371.9f)), dot(_e491, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e497 = f_2;
    let _e498 = f_2;
    let _e501 = h_1;
    param_20 = _e501.xy;
    param_21 = vec2<f32>(0.5f, 0.5f);
    let _e503 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, 0f);
    param_23 = vec2<f32>(1f, 1f);
    param_24 = _e503;
    let _e504 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_22), (&param_23), (&param_24));
    let _e506 = h_1;
    f_2 = (mix(_e497, (vec2(1f) - _e498), _e504) + _e506.zw);
    let _e509 = f_2;
    let _e510 = (*lod_2);
    let _e511 = textureSampleLevel(T_grainT, sGrain, _e509, _e510);
    return _e511;
}

fn grainFetch_u0028_vf2_u003b_f1_u003b(uv_3: ptr<function, vec2<f32>>, lod_3: ptr<function, f32>) -> vec4<f32> {
    var cell_3: vec2<f32>;
    var f_3: vec2<f32>;
    var nb_1: vec2<f32>;
    var w1_1: vec2<f32>;
    var param_25: vec2<f32>;
    var param_26: vec2<f32>;
    var param_27: f32;
    var w0_1: vec2<f32>;
    var wa_1: f32;
    var wb_1: f32;
    var wc_1: f32;
    var wd_1: f32;
    var r_1: vec4<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: f32;
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: f32;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: f32;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: f32;

    let _e499 = (*uv_3);
    cell_3 = floor(_e499);
    let _e501 = (*uv_3);
    let _e502 = cell_3;
    f_3 = (_e501 - _e502);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e505 = f_3[0u];
    if (_e505 < 0.07f) {
        nb_1[0u] = -1f;
        let _e509 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e509 / 0.07f)));
    } else {
        let _e515 = f_3[0u];
        if (_e515 > 0.93f) {
            nb_1[0u] = 1f;
            let _e519 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e519) / 0.07f)));
        }
    }
    let _e526 = f_3[1u];
    if (_e526 < 0.07f) {
        nb_1[1u] = -1f;
        let _e530 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e530 / 0.07f)));
    } else {
        let _e536 = f_3[1u];
        if (_e536 > 0.93f) {
            nb_1[1u] = 1f;
            let _e540 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e540) / 0.07f)));
        }
    }
    let _e546 = w1_1;
    let _e547 = w1_1;
    let _e549 = w1_1;
    w1_1 = ((_e546 * _e547) * (vec2(3f) - (_e549 * 2f)));
    let _e555 = w1_1[0u];
    let _e557 = w1_1[1u];
    if ((_e555 + _e557) == 0f) {
        let _e560 = (*uv_3);
        param_25 = _e560;
        let _e561 = cell_3;
        param_26 = _e561;
        let _e562 = (*lod_3);
        param_27 = _e562;
        let _e563 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
        return _e563;
    }
    let _e564 = w1_1;
    w0_1 = (vec2(1f) - _e564);
    let _e568 = w0_1[0u];
    let _e570 = w0_1[1u];
    wa_1 = (_e568 * _e570);
    let _e573 = w1_1[0u];
    let _e575 = w0_1[1u];
    wb_1 = (_e573 * _e575);
    let _e578 = w0_1[0u];
    let _e580 = w1_1[1u];
    wc_1 = (_e578 * _e580);
    let _e583 = w1_1[0u];
    let _e585 = w1_1[1u];
    wd_1 = (_e583 * _e585);
    let _e587 = wa_1;
    let _e588 = (*uv_3);
    param_28 = _e588;
    let _e589 = cell_3;
    param_29 = _e589;
    let _e590 = (*lod_3);
    param_30 = _e590;
    let _e591 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    r_1 = (_e591 * _e587);
    let _e593 = wb_1;
    if (_e593 > 0f) {
        let _e595 = wb_1;
        let _e596 = cell_3;
        let _e598 = nb_1[0u];
        let _e601 = (*uv_3);
        param_31 = _e601;
        param_32 = (_e596 + vec2<f32>(_e598, 0f));
        let _e602 = (*lod_3);
        param_33 = _e602;
        let _e603 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        let _e605 = r_1;
        r_1 = (_e605 + (_e603 * _e595));
    }
    let _e607 = wc_1;
    if (_e607 > 0f) {
        let _e609 = wc_1;
        let _e610 = cell_3;
        let _e612 = nb_1[1u];
        let _e615 = (*uv_3);
        param_34 = _e615;
        param_35 = (_e610 + vec2<f32>(0f, _e612));
        let _e616 = (*lod_3);
        param_36 = _e616;
        let _e617 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
        let _e619 = r_1;
        r_1 = (_e619 + (_e617 * _e609));
    }
    let _e621 = wd_1;
    if (_e621 > 0f) {
        let _e623 = wd_1;
        let _e624 = cell_3;
        let _e625 = nb_1;
        let _e627 = (*uv_3);
        param_37 = _e627;
        param_38 = (_e624 + _e625);
        let _e628 = (*lod_3);
        param_39 = _e628;
        let _e629 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e631 = r_1;
        r_1 = (_e631 + (_e629 * _e623));
    }
    let _e633 = r_1;
    let _e634 = wa_1;
    let _e635 = wa_1;
    let _e637 = wb_1;
    let _e638 = wb_1;
    let _e641 = wc_1;
    let _e642 = wc_1;
    let _e645 = wd_1;
    let _e646 = wd_1;
    return (_e633 * inverseSqrt(((((_e634 * _e635) + (_e637 * _e638)) + (_e641 * _e642)) + (_e645 * _e646))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e476 = (*v);
    x_1 = (clamp(_e476, 0f, 1f) * 255f);
    let _e479 = x_1;
    i_1 = i32(min(floor(_e479), 254f));
    let _e483 = (*_ix_T);
    let _e484 = i_1;
    let _e488 = unnamed_3.B_CRV[(_e483 + _e484)];
    let _e489 = (*_ix_T);
    let _e490 = i_1;
    let _e495 = unnamed_3.B_CRV[(_e489 + (_e490 + 1i))];
    let _e496 = x_1;
    let _e497 = i_1;
    return mix(_e488, _e495, (_e496 - f32(_e497)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e475 = (*v_1);
    x_2 = (clamp(_e475, 0f, 1f) * 255f);
    let _e478 = x_2;
    i_2 = i32(min(floor(_e478), 254f));
    let _e482 = i_2;
    let _e485 = unnamed_3.B_CRV[_e482];
    let _e486 = i_2;
    let _e490 = unnamed_3.B_CRV[(_e486 + 1i)];
    let _e491 = x_2;
    let _e492 = i_2;
    return mix(_e485, _e490, (_e491 - f32(_e492)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e474 = (*h_2);
    p = (abs(((fract((vec3(_e474) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e484 = p;
    return clamp(_e484, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e476 = (*c_1)[0u];
    let _e478 = K;
    let _e484 = K[3u];
    p_1 = abs(((fract((vec3(_e476) + _e478.xyz)) * 6f) - vec3(_e484)));
    let _e489 = (*c_1)[2u];
    let _e491 = K[0u];
    let _e493 = p_1;
    let _e495 = K[0u];
    let _e500 = (*c_1)[1u];
    return (mix(vec3(_e491), clamp((_e493 - vec3(_e495)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e500)) * _e489);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e476 = (*h_3);
    let _e478 = (*center);
    a_2 = (((_e476 * 360f) - _e478) + 180f);
    let _e481 = a_2;
    let _e482 = a_2;
    m = (_e481 - (360f * floor((_e482 / 360f))));
    let _e487 = m;
    return abs((_e487 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_40: f32;
    var param_41: f32;

    let _e480 = (*hue);
    param_40 = _e480;
    let _e481 = (*cen);
    param_41 = _e481;
    let _e482 = hueDist_u0028_f1_u003b_f1_u003b((&param_40), (&param_41));
    w = max((1f - (_e482 / 40f)), 0f);
    let _e486 = w;
    let _e487 = w;
    let _e489 = w;
    w = ((_e486 * _e487) * (3f - (2f * _e489)));
    let _e493 = w;
    let _e494 = (*dh);
    let _e495 = (*ds);
    let _e496 = (*dl);
    return (vec3<f32>(_e494, _e495, _e496) * _e493);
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
    let _e481 = (*c_2)[1u];
    let _e483 = (*c_2)[2u];
    if (_e481 >= _e483) {
        let _e486 = (*c_2)[1u];
        let _e488 = (*c_2)[2u];
        let _e490 = K_1[0u];
        let _e492 = K_1[1u];
        local = vec4<f32>(_e486, _e488, _e490, _e492);
    } else {
        let _e495 = (*c_2)[2u];
        let _e497 = (*c_2)[1u];
        let _e499 = K_1[3u];
        let _e501 = K_1[2u];
        local = vec4<f32>(_e495, _e497, _e499, _e501);
    }
    let _e503 = local;
    p_2 = _e503;
    let _e505 = (*c_2)[0u];
    let _e507 = p_2[0u];
    if (_e505 >= _e507) {
        let _e510 = (*c_2)[0u];
        let _e512 = p_2[1u];
        let _e514 = p_2[2u];
        let _e516 = p_2[0u];
        local_1 = vec4<f32>(_e510, _e512, _e514, _e516);
    } else {
        let _e519 = p_2[0u];
        let _e521 = p_2[1u];
        let _e523 = p_2[3u];
        let _e525 = (*c_2)[0u];
        local_1 = vec4<f32>(_e519, _e521, _e523, _e525);
    }
    let _e527 = local_1;
    q = _e527;
    let _e529 = q[0u];
    let _e531 = q[3u];
    let _e533 = q[1u];
    d = (_e529 - min(_e531, _e533));
    e = 0.0000000001f;
    let _e537 = q[2u];
    let _e539 = q[3u];
    let _e541 = q[1u];
    let _e543 = d;
    let _e545 = e;
    let _e550 = d;
    let _e552 = q[0u];
    let _e553 = e;
    let _e557 = q[0u];
    return vec3<f32>(abs((_e537 + ((_e539 - _e541) / ((6f * _e543) + _e545)))), (_e550 / (_e552 + _e553)), _e557);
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

    let _e486 = (*rgbIn);
    rgb = clamp(_e486, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e488 = rgb;
    y = dot(_e488, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e491 = rgb[2u];
    let _e492 = y;
    let _e496 = rgb[0u];
    let _e497 = y;
    cc = vec2<f32>(((_e491 - _e492) * 0.564f), ((_e496 - _e497) * 0.713f));
    let _e501 = cc;
    let _e503 = (*skinRange);
    q_1 = ((_e501 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e503)));
    let _e507 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e507)));
    let _e512 = rgb[0u];
    let _e514 = rgb[1u];
    let _e516 = rgb[2u];
    mx = max(_e512, max(_e514, _e516));
    let _e520 = rgb[0u];
    let _e522 = rgb[1u];
    let _e524 = rgb[2u];
    mn = min(_e520, min(_e522, _e524));
    let _e527 = mx;
    let _e528 = mn;
    let _e530 = mx;
    sat = ((_e527 - _e528) / max(_e530, 0.001f));
    let _e533 = sat;
    let _e535 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e533) * (1f - smoothstep(0.52f, 0.7f, _e535)));
    let _e540 = rgb[1u];
    let _e542 = rgb[2u];
    let _e545 = rgb[0u];
    let _e547 = rgb[2u];
    hr = ((_e540 - _e542) / max((_e545 - _e547), 0.001f));
    let _e551 = hr;
    let _e553 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e551) * (1f - smoothstep(0.52f, 0.66f, _e553)));
    let _e558 = rgb[0u];
    let _e560 = rgb[1u];
    let _e564 = rgb[1u];
    let _e566 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e558 - _e560)) * smoothstep(-0.01f, 0.04f, (_e564 - _e566)));
    let _e570 = e_1;
    let _e571 = sw;
    let _e573 = hw;
    let _e575 = ord;
    return (((_e570 * _e571) * _e573) * _e575);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e481 = (*lod_4);
    let _e484 = (*size);
    o = (vec2((exp2(_e481) * 0.6f)) / _e484);
    let _e487 = (*lod_4);
    let _e488 = (*blurScale);
    l_2 = max((_e487 - _e488), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e491 = (*uv_4);
    let _e492 = l_2;
    let _e493 = textureSampleLevel(T_blurT, sLin, _e491, _e492);
    let _e495 = z;
    let _e496 = u;
    s = (clamp(_e493.xyz, _e495, _e496) * 0.4f);
    let _e499 = (*uv_4);
    let _e501 = o[0u];
    let _e504 = l_2;
    let _e505 = textureSampleLevel(T_blurT, sLin, (_e499 + vec2<f32>(_e501, 0f)), _e504);
    let _e507 = z;
    let _e508 = u;
    let _e511 = s;
    s = (_e511 + (clamp(_e505.xyz, _e507, _e508) * 0.15f));
    let _e513 = (*uv_4);
    let _e515 = o[0u];
    let _e518 = l_2;
    let _e519 = textureSampleLevel(T_blurT, sLin, (_e513 - vec2<f32>(_e515, 0f)), _e518);
    let _e521 = z;
    let _e522 = u;
    let _e525 = s;
    s = (_e525 + (clamp(_e519.xyz, _e521, _e522) * 0.15f));
    let _e527 = (*uv_4);
    let _e529 = o[1u];
    let _e532 = l_2;
    let _e533 = textureSampleLevel(T_blurT, sLin, (_e527 + vec2<f32>(0f, _e529)), _e532);
    let _e535 = z;
    let _e536 = u;
    let _e539 = s;
    s = (_e539 + (clamp(_e533.xyz, _e535, _e536) * 0.15f));
    let _e541 = (*uv_4);
    let _e543 = o[1u];
    let _e546 = l_2;
    let _e547 = textureSampleLevel(T_blurT, sLin, (_e541 - vec2<f32>(0f, _e543)), _e546);
    let _e549 = z;
    let _e550 = u;
    let _e553 = s;
    s = (_e553 + (clamp(_e547.xyz, _e549, _e550) * 0.15f));
    let _e555 = s;
    return _e555;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_42: vec3<f32>;
    var param_43: f32;

    let _e477 = (*rgb_1);
    y_1 = dot(clamp(_e477, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e480 = (*rgb_1);
    param_42 = _e480;
    let _e481 = (*skinRange_1);
    param_43 = _e481;
    let _e482 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_42), (&param_43));
    let _e483 = y_1;
    let _e486 = y_1;
    return ((_e482 * smoothstep(0.07f, 0.2f, _e483)) * (1f - smoothstep(0.93f, 1f, _e486)));
}

fn applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b(c_3: ptr<function, vec3<f32>>, uv_5: ptr<function, vec2<f32>>, skinGain: ptr<function, f32>, size_1: ptr<function, vec2<f32>>, blurScale_1: ptr<function, f32>, skinReg: ptr<function, f32>, regMask: ptr<function, f32>) -> vec3<f32> {
    var rng: f32;
    var sk: f32;
    var param_44: vec3<f32>;
    var param_45: f32;
    var lod_5: f32;
    var param_46: vec2<f32>;
    var param_47: f32;
    var param_48: vec2<f32>;
    var param_49: f32;
    var param_50: vec3<f32>;
    var param_51: f32;
    var yy: f32;
    var I: f32;
    var Q: f32;
    var ang: f32;
    var ca: f32;
    var sa: f32;
    var I2_: f32;
    var Q2_: f32;
    var phi_5649_: bool;

    let _e500 = unnamed_2.B_P[12i];
    let _e502 = (abs(_e500) > 0.001f);
    phi_5649_ = _e502;
    if _e502 {
        let _e503 = (*skinGain);
        let _e505 = (*skinReg);
        phi_5649_ = ((_e503 > 0f) || (_e505 > 0.5f));
    }
    let _e509 = phi_5649_;
    if !(_e509) {
        let _e511 = (*c_3);
        return _e511;
    }
    let _e514 = unnamed_2.B_P[13i];
    rng = _e514;
    let _e515 = (*c_3);
    param_44 = _e515;
    let _e516 = rng;
    param_45 = _e516;
    let _e517 = skinMask_u0028_vf3_u003b_f1_u003b((&param_44), (&param_45));
    sk = _e517;
    let _e518 = (*skinReg);
    if (_e518 > 0.5f) {
        let _e520 = (*regMask);
        let _e522 = sk;
        sk = (_e522 * smoothstep(0.08f, 0.55f, _e520));
    } else {
        let _e524 = (*skinGain);
        let _e525 = sk;
        sk = (_e525 * _e524);
    }
    let _e527 = sk;
    let _e529 = (*skinReg);
    if ((_e527 > 0f) && (_e529 < 0.5f)) {
        let _e533 = (*size_1)[0u];
        let _e535 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e533, _e535) * 0.008f)), 2f, 8f);
        let _e540 = (*uv_5);
        param_46 = _e540;
        let _e541 = lod_5;
        param_47 = _e541;
        let _e542 = (*size_1);
        param_48 = _e542;
        let _e543 = (*blurScale_1);
        param_49 = _e543;
        let _e544 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_46), (&param_47), (&param_48), (&param_49));
        param_50 = _e544;
        let _e545 = rng;
        param_51 = _e545;
        let _e546 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
        let _e548 = sk;
        sk = (_e548 * smoothstep(0.03f, 0.4f, _e546));
    }
    let _e550 = sk;
    if (_e550 > 0f) {
        let _e552 = (*c_3);
        yy = dot(_e552, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e554 = (*c_3);
        I = dot(_e554, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e556 = (*c_3);
        Q = dot(_e556, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e560 = unnamed_2.B_P[12i];
        let _e563 = sk;
        ang = ((-(_e560) * 0.32f) * _e563);
        let _e565 = ang;
        ca = cos(_e565);
        let _e567 = ang;
        sa = sin(_e567);
        let _e569 = I;
        let _e570 = ca;
        let _e572 = Q;
        let _e573 = sa;
        I2_ = ((_e569 * _e570) - (_e572 * _e573));
        let _e576 = I;
        let _e577 = sa;
        let _e579 = Q;
        let _e580 = ca;
        Q2_ = ((_e576 * _e577) + (_e579 * _e580));
        let _e583 = yy;
        let _e584 = I2_;
        let _e587 = Q2_;
        let _e590 = yy;
        let _e591 = I2_;
        let _e594 = Q2_;
        let _e597 = yy;
        let _e598 = I2_;
        let _e601 = Q2_;
        (*c_3) = max(vec3<f32>(((_e583 + (0.956f * _e584)) + (0.621f * _e587)), ((_e590 - (0.272f * _e591)) - (0.647f * _e594)), ((_e597 - (1.106f * _e598)) + (1.703f * _e601))), vec3<f32>(0f, 0f, 0f));
    }
    let _e606 = (*c_3);
    return _e606;
}

fn flashBurn_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e474 = (*c_4);
    gl2_ = dot(_e474, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e476 = (*c_4);
    let _e477 = gl2_;
    let _e479 = gl2_;
    let _e484 = unnamed_2.B_P[17i];
    let _e488 = unnamed_2.B_P[19i];
    return mix(_e476, vec3(_e477), vec3((((smoothstep(0.7f, 1.05f, _e479) * 0.55f) * _e484) * _e488)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_5: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_52: f32;

    let _e479 = unnamed_2.B_P[14i];
    let _e480 = (*imgBlack);
    fd = (_e479 * clamp((1f - (_e480 / 0.14f)), 0.3f, 1f));
    let _e487 = unnamed_2.B_P[74i];
    param_52 = (_e487 / 360f);
    let _e489 = hue2rgb_u0028_f1_u003b((&param_52));
    let _e493 = unnamed_2.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e489 * 1.15f), vec3((clamp(_e493, 0f, 1f) * 0.8f)));
    let _e498 = (*c_5);
    let _e499 = fd;
    let _e503 = fd;
    let _e505 = (*c_5);
    let _e511 = fog;
    return ((_e498 * (1f - (_e499 * 0.04f))) + ((pow(clamp((vec3(1f) - _e505), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e503 * 0.17f)) * _e511));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e475 = (*a_3);
    let _e476 = (*b_2);
    let _e477 = (*c_6);
    return select(_e475, _e476, _e477);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e474 = (*a_4);
    let _e475 = (*b_3);
    return (_e474 >= _e475);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e473 = (*c_7);
    return pow(max(_e473, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e479 = (*x_3)[0u];
    let _e481 = (*x_3)[1u];
    let _e483 = (*x_3)[2u];
    m_1 = max(_e479, max(_e481, _e483));
    let _e486 = m_1;
    let _e487 = (*knee);
    if (_e486 <= _e487) {
        let _e489 = (*x_3);
        return _e489;
    }
    let _e490 = (*knee);
    a_5 = max((1f - _e490), 0.001f);
    let _e493 = (*knee);
    let _e494 = a_5;
    let _e495 = m_1;
    let _e496 = (*knee);
    let _e498 = a_5;
    m2_ = (_e493 + (_e494 * tanh(((_e495 - _e496) / _e498))));
    let _e503 = (*x_3);
    let _e504 = m2_;
    let _e505 = m_1;
    y_2 = (_e503 * (_e504 / _e505));
    let _e508 = y_2;
    let _e509 = m2_;
    let _e511 = m_1;
    return mix(_e508, vec3(_e509), vec3(smoothstep(1f, 2.2f, _e511)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e473 = (*c_8);
    return pow(max(_e473, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_53: f32;

    let _e476 = (*hueDeg);
    param_53 = fract((_e476 / 360f));
    let _e479 = hue2rgb_u0028_f1_u003b((&param_53));
    col = _e479;
    let _e480 = col;
    let _e482 = col;
    let _e483 = (*L);
    col = mix((_e480 * vec3<f32>(1f, 0.55f, 0.45f)), _e482, vec3(smoothstep(0.05f, 0.6f, _e483)));
    let _e487 = col;
    let _e488 = (*L);
    return mix(_e487, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e488))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e475 = (*p_3)[0u];
    let _e477 = (*p_3)[1u];
    let _e479 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e475, _e477, _e479) * 0.1031f));
    let _e483 = p3_;
    let _e484 = p3_;
    let _e489 = p3_;
    p3_ = (_e489 + vec3(dot(_e483, (_e484.yzx + vec3(33.33f)))));
    let _e493 = p3_[0u];
    let _e495 = p3_[1u];
    let _e498 = p3_[2u];
    return fract(((_e493 + _e495) * _e498));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_54: vec2<f32>;

    let _e475 = (*c_9);
    let _e476 = (*seed);
    param_54 = (_e475 + vec2(_e476));
    let _e479 = dl_hash12_u0028_vf2_u003b((&param_54));
    return ((_e479 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e474 = (*d_1);
    let _e475 = (*d_1);
    t = max(0f, (1f - ((_e474 * _e475) * 0.25f)));
    let _e480 = t;
    let _e481 = t;
    return (_e480 * _e481);
}

fn dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b(p_4: ptr<function, vec2<f32>>, sigma: ptr<function, f32>, seed_1: ptr<function, f32>) -> f32 {
    var i_3: vec2<f32>;
    var f_4: vec2<f32>;
    var inv: f32;
    var nx: f32;
    var ny: f32;
    var k: i32;
    var dx: f32;
    var dy: f32;
    var wx: array<f32, 4>;
    var param_55: f32;
    var wy: array<f32, 4>;
    var param_56: f32;
    var acc: f32;
    var y_3: i32;
    var x_4: i32;
    var param_57: vec2<f32>;
    var param_58: f32;

    let _e492 = (*p_4);
    i_3 = floor(_e492);
    let _e494 = (*p_4);
    let _e495 = i_3;
    f_4 = (_e494 - _e495);
    let _e497 = (*sigma);
    let _e499 = (*sigma);
    inv = (1f / ((2f * _e497) * _e499));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e502 = k;
        if (_e502 < 4i) {
            let _e505 = f_4[0u];
            let _e506 = k;
            dx = (_e505 - f32((_e506 - 1i)));
            let _e511 = f_4[1u];
            let _e512 = k;
            dy = (_e511 - f32((_e512 - 1i)));
            let _e516 = k;
            let _e517 = dx;
            let _e519 = dx;
            let _e521 = inv;
            let _e524 = dx;
            param_55 = _e524;
            let _e525 = dl_win_u0028_f1_u003b((&param_55));
            wx[_e516] = (exp(((-(_e517) * _e519) * _e521)) * _e525);
            let _e528 = k;
            let _e529 = dy;
            let _e531 = dy;
            let _e533 = inv;
            let _e536 = dy;
            param_56 = _e536;
            let _e537 = dl_win_u0028_f1_u003b((&param_56));
            wy[_e528] = (exp(((-(_e529) * _e531) * _e533)) * _e537);
            let _e540 = k;
            let _e542 = wx[_e540];
            let _e543 = k;
            let _e545 = wx[_e543];
            let _e547 = nx;
            nx = (_e547 + (_e542 * _e545));
            let _e549 = k;
            let _e551 = wy[_e549];
            let _e552 = k;
            let _e554 = wy[_e552];
            let _e556 = ny;
            ny = (_e556 + (_e551 * _e554));
            continue;
        } else {
            break;
        }
        continuing {
            let _e558 = k;
            k = (_e558 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e560 = y_3;
        if (_e560 < 4i) {
            x_4 = 0i;
            loop {
                let _e562 = x_4;
                if (_e562 < 4i) {
                    let _e564 = x_4;
                    let _e566 = wx[_e564];
                    let _e567 = y_3;
                    let _e569 = wy[_e567];
                    let _e571 = i_3;
                    let _e572 = x_4;
                    let _e575 = y_3;
                    param_57 = (_e571 + vec2<f32>(f32((_e572 - 1i)), f32((_e575 - 1i))));
                    let _e580 = (*seed_1);
                    param_58 = _e580;
                    let _e581 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_57), (&param_58));
                    let _e583 = acc;
                    acc = (_e583 + ((_e566 * _e569) * _e581));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e585 = x_4;
                    x_4 = (_e585 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e587 = y_3;
            y_3 = (_e587 + 1i);
        }
    }
    let _e589 = acc;
    let _e590 = nx;
    let _e591 = ny;
    return (_e589 / sqrt((_e590 * _e591)));
}

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_476_: bool;

    j = 0i;
    loop {
        let _e475 = j;
        let _e476 = (_e475 < 3i);
        phi_476_ = _e476;
        if _e476 {
            let _e477 = j;
            let _e481 = unnamed_1.AZAR[(_e477 * 40i)];
            let _e482 = (*semilla);
            phi_476_ = (_e481 != _e482);
        }
        let _e485 = phi_476_;
        if _e485 {
            let _e486 = j;
            j = (_e486 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e488 = j;
    let _e491 = (*n);
    let _e497 = unnamed_1.AZAR[(((_e488 * 40i) + 1i) + i32((_e491 + 0.5f)))];
    return _e497;
}

fn leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(fuvDown: ptr<function, vec2<f32>>, outSize: ptr<function, vec2<f32>>, leak: ptr<function, f32>, leakHue: ptr<function, f32>, leakAngle: ptr<function, f32>, leakSeed: ptr<function, f32>, leakType: ptr<function, f32>) -> vec3<f32> {
    var fuv: vec2<f32>;
    var mx_1: f32;
    var sv: vec2<f32>;
    var local_2: vec2<f32>;
    var param_59: f32;
    var param_60: f32;
    var param_61: f32;
    var param_62: f32;
    var hx: vec2<f32>;
    var Q_1: vec2<f32>;
    var ty: i32;
    var a0_: f32;
    var dir: vec2<f32>;
    var per: vec2<f32>;
    var acc_1: vec3<f32>;
    var i_4: i32;
    var fi: f32;
    var ang_1: f32;
    var dr: vec2<f32>;
    var sc: vec2<f32>;
    var q_2: vec2<f32>;
    var dist: f32;
    var along: f32;
    var radial: f32;
    var n1_: f32;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: f32;
    var streak: f32;
    var param_66: vec2<f32>;
    var param_67: f32;
    var param_68: f32;
    var prof: f32;
    var L_1: f32;
    var param_69: f32;
    var param_70: f32;
    var param_71: vec3<f32>;
    var tt: f32;
    var sc_1: vec2<f32>;
    var dist_1: f32;
    var n1_1: f32;
    var param_72: vec2<f32>;
    var param_73: f32;
    var param_74: f32;
    var L_2: f32;
    var param_75: f32;
    var param_76: f32;
    var param_77: vec3<f32>;
    var sp: f32;
    var tp: f32;
    var z1_: f32;
    var z2_: f32;
    var band: f32;
    var v_2: f32;
    var param_78: vec2<f32>;
    var param_79: f32;
    var param_80: f32;
    var L_3: f32;
    var param_81: f32;
    var param_82: f32;
    var param_83: vec3<f32>;
    var tt_1: f32;
    var sc_2: vec2<f32>;
    var ax: vec2<f32>;
    var r_2: vec2<f32>;
    var along_1: f32;
    var lat: f32;
    var w_1: f32;
    var n1_2: f32;
    var param_84: vec2<f32>;
    var param_85: f32;
    var param_86: f32;
    var zl: f32;
    var L_4: f32;
    var param_87: f32;
    var param_88: f32;
    var param_89: vec3<f32>;
    var sp_1: f32;
    var n1_3: f32;
    var param_90: vec2<f32>;
    var param_91: f32;
    var param_92: f32;
    var sm: f32;
    var L_5: f32;
    var param_93: f32;
    var param_94: f32;
    var param_95: vec3<f32>;
    var s_1: f32;
    var ns: i32;
    var param_96: f32;
    var param_97: f32;
    var i_5: i32;
    var fi_1: f32;
    var k_1: f32;
    var ang_2: f32;
    var param_98: f32;
    var param_99: f32;
    var param_100: f32;
    var param_101: f32;
    var dr_1: vec2<f32>;
    var tt_2: f32;
    var sc_3: vec2<f32>;
    var param_102: f32;
    var param_103: f32;
    var phi: f32;
    var param_104: f32;
    var param_105: f32;
    var st: f32;
    var param_106: f32;
    var param_107: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var ra: f32;
    var param_108: f32;
    var param_109: f32;
    var rb: f32;
    var param_110: f32;
    var param_111: f32;
    var param_112: f32;
    var param_113: f32;
    var param_114: f32;
    var param_115: f32;
    var q_3: vec2<f32>;
    var uu: f32;
    var vv: f32;
    var d2_: f32;
    var lobe: f32;
    var R: f32;
    var param_116: f32;
    var param_117: f32;
    var zr: f32;
    var n1_4: f32;
    var param_118: vec2<f32>;
    var param_119: f32;
    var param_120: f32;
    var amp: f32;
    var param_121: f32;
    var param_122: f32;
    var L_6: f32;
    var hue_1: f32;
    var param_123: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var param_127: vec3<f32>;
    var e_2: f32;
    var an: f32;
    var ud: vec2<f32>;
    var n1_5: f32;
    var param_128: vec2<f32>;
    var param_129: f32;
    var param_130: f32;
    var side: f32;
    var L_7: f32;
    var param_131: f32;
    var param_132: f32;
    var param_133: vec3<f32>;

    let _e637 = (*fuvDown)[0u];
    let _e639 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e637, (1f - _e639));
    let _e643 = (*outSize)[0u];
    let _e645 = (*outSize)[1u];
    mx_1 = max(_e643, _e645);
    let _e647 = (*leakSeed);
    if (_e647 > 0.5f) {
        let _e649 = (*leakSeed);
        param_59 = _e649;
        param_60 = 0f;
        let _e650 = azar_u0028_f1_u003b_f1_u003b((&param_59), (&param_60));
        let _e651 = (*leakSeed);
        param_61 = _e651;
        param_62 = 1f;
        let _e652 = azar_u0028_f1_u003b_f1_u003b((&param_61), (&param_62));
        local_2 = (vec2<f32>(_e650, _e652) * 60f);
    } else {
        local_2 = vec2<f32>(0f, 0f);
    }
    let _e655 = local_2;
    sv = _e655;
    let _e656 = (*outSize);
    let _e658 = mx_1;
    hx = ((_e656 * 0.5f) / vec2(_e658));
    let _e661 = fuv;
    let _e664 = (*outSize);
    let _e666 = mx_1;
    Q_1 = (((_e661 - vec2(0.5f)) * _e664) / vec2(_e666));
    let _e669 = (*leakType);
    ty = i32((_e669 + 0.5f));
    let _e672 = (*leakAngle);
    a0_ = (_e672 * 0.017453292f);
    let _e674 = a0_;
    let _e676 = a0_;
    dir = vec2<f32>(cos(_e674), -(sin(_e676)));
    let _e681 = dir[1u];
    let _e684 = dir[0u];
    per = vec2<f32>(-(_e681), _e684);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e686 = ty;
    if (_e686 == 0i) {
        i_4 = 0i;
        loop {
            let _e688 = i_4;
            if (_e688 < 2i) {
                let _e690 = i_4;
                fi = f32(_e690);
                let _e692 = a0_;
                let _e693 = fi;
                ang_1 = (_e692 + (_e693 * 2.4f));
                let _e696 = ang_1;
                let _e698 = ang_1;
                dr = vec2<f32>(cos(_e696), -(sin(_e698)));
                let _e702 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e702 * 0.6f));
                let _e705 = fuv;
                let _e706 = sc;
                let _e708 = (*outSize);
                let _e710 = mx_1;
                q_2 = (((_e705 - _e706) * _e708) / vec2(_e710));
                let _e713 = q_2;
                dist = length(_e713);
                let _e715 = q_2;
                let _e717 = dr[1u];
                let _e720 = dr[0u];
                along = dot(_e715, vec2<f32>(-(_e717), _e720));
                let _e723 = q_2;
                let _e724 = dr;
                radial = dot(_e723, _e724);
                let _e726 = q_2;
                let _e730 = fi;
                let _e734 = sv;
                let _e736 = fi;
                param_63 = ((((_e726 * 3f) + vec2(11f)) + vec2((_e730 * 17f))) + _e734);
                param_64 = 0.9f;
                param_65 = (5f + _e736);
                let _e738 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_63), (&param_64), (&param_65));
                n1_ = _e738;
                let _e739 = along;
                let _e741 = radial;
                let _e744 = fi;
                let _e748 = sv;
                let _e750 = fi;
                param_66 = ((vec2<f32>((_e739 * 5f), (_e741 * 0.8f)) + vec2((_e744 * 13f))) + _e748);
                param_67 = 0.8f;
                param_68 = (9f + _e750);
                let _e752 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_66), (&param_67), (&param_68));
                streak = _e752;
                let _e753 = dist;
                prof = exp((-(_e753) * 2.7f));
                let _e757 = prof;
                let _e758 = n1_;
                let _e763 = streak;
                let _e768 = (*leak);
                let _e771 = fi;
                L_1 = (((((_e757 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e758)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e763)))) * _e768) * 1.4f) / (1f + (0.9f * _e771)));
                let _e775 = (*leakHue);
                let _e776 = fi;
                let _e779 = L_1;
                param_69 = _e779;
                param_70 = (_e775 + (_e776 * 28f));
                let _e780 = leakColor_u0028_f1_u003b_f1_u003b((&param_69), (&param_70));
                param_71 = _e780;
                let _e781 = toLin22_u0028_vf3_u003b((&param_71));
                let _e782 = L_1;
                let _e785 = acc_1;
                acc_1 = (_e785 + ((_e781 * _e782) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e787 = i_4;
                i_4 = (_e787 + 1i);
            }
        }
    } else {
        let _e789 = ty;
        if (_e789 == 1i) {
            let _e792 = hx[0u];
            let _e794 = dir[0u];
            let _e799 = hx[1u];
            let _e801 = dir[1u];
            tt = min((_e792 / max(abs(_e794), 0.001f)), (_e799 / max(abs(_e801), 0.001f)));
            let _e806 = dir;
            let _e807 = tt;
            sc_1 = ((_e806 * _e807) * 1.02f);
            let _e810 = Q_1;
            let _e811 = sc_1;
            dist_1 = length((_e810 - _e811));
            let _e814 = Q_1;
            let _e818 = sv;
            param_72 = (((_e814 * 2.4f) + vec2(7f)) + _e818);
            param_73 = 0.9f;
            param_74 = 21f;
            let _e820 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
            n1_1 = _e820;
            let _e821 = dist_1;
            let _e826 = n1_1;
            let _e831 = (*leak);
            L_2 = (((exp(-(pow((_e821 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e826)))) * _e831) * 1.7f);
            let _e834 = L_2;
            param_75 = _e834;
            let _e835 = (*leakHue);
            param_76 = _e835;
            let _e836 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
            param_77 = _e836;
            let _e837 = toLin22_u0028_vf3_u003b((&param_77));
            let _e838 = L_2;
            let _e841 = acc_1;
            acc_1 = (_e841 + ((_e837 * _e838) * 0.8f));
        } else {
            let _e843 = ty;
            if (_e843 == 2i) {
                let _e845 = Q_1;
                let _e846 = dir;
                sp = dot(_e845, _e846);
                let _e848 = Q_1;
                let _e849 = per;
                tp = dot(_e848, _e849);
                let _e851 = sp;
                z1_ = ((_e851 - 0.27f) / 0.085f);
                let _e854 = sp;
                z2_ = ((_e854 - 0.27f) / 0.34f);
                let _e857 = z1_;
                let _e859 = z1_;
                let _e862 = z2_;
                let _e864 = z2_;
                band = (exp((-(_e857) * _e859)) + (0.35f * exp((-(_e862) * _e864))));
                let _e869 = tp;
                let _e874 = sv;
                param_78 = ((vec2<f32>((_e869 * 3.2f), 0.5f) + vec2(31f)) + _e874);
                param_79 = 0.8f;
                param_80 = 31f;
                let _e876 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
                v_2 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e876)));
                let _e880 = band;
                let _e881 = v_2;
                let _e883 = tp;
                let _e888 = (*leak);
                L_3 = ((((_e880 * _e881) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e883)))) * _e888) * 1.4f);
                let _e891 = (*leakHue);
                let _e892 = sp;
                let _e895 = L_3;
                param_81 = _e895;
                param_82 = (_e891 + (14f * _e892));
                let _e896 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
                param_83 = _e896;
                let _e897 = toLin22_u0028_vf3_u003b((&param_83));
                let _e898 = L_3;
                let _e901 = acc_1;
                acc_1 = (_e901 + ((_e897 * _e898) * 0.8f));
            } else {
                let _e903 = ty;
                if (_e903 == 3i) {
                    let _e906 = hx[0u];
                    let _e908 = dir[0u];
                    let _e913 = hx[1u];
                    let _e915 = dir[1u];
                    tt_1 = min((_e906 / max(abs(_e908), 0.001f)), (_e913 / max(abs(_e915), 0.001f)));
                    let _e920 = dir;
                    let _e921 = tt_1;
                    sc_2 = ((_e920 * _e921) * 1.05f);
                    let _e924 = dir;
                    ax = -(_e924);
                    let _e926 = Q_1;
                    let _e927 = sc_2;
                    r_2 = (_e926 - _e927);
                    let _e929 = r_2;
                    let _e930 = ax;
                    along_1 = dot(_e929, _e930);
                    let _e932 = r_2;
                    let _e934 = ax[1u];
                    let _e937 = ax[0u];
                    lat = dot(_e932, vec2<f32>(-(_e934), _e937));
                    let _e940 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e940, 0f)));
                    let _e944 = lat;
                    let _e946 = along_1;
                    let _e951 = sv;
                    param_84 = ((vec2<f32>((_e944 * 7f), (_e946 * 2f)) + vec2(41f)) + _e951);
                    param_85 = 0.8f;
                    param_86 = 33f;
                    let _e953 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                    n1_2 = _e953;
                    let _e954 = lat;
                    let _e955 = w_1;
                    zl = (_e954 / _e955);
                    let _e957 = zl;
                    let _e959 = zl;
                    let _e962 = along_1;
                    let _e968 = along_1;
                    let _e971 = n1_2;
                    let _e976 = (*leak);
                    L_4 = (((((exp((-(_e957) * _e959)) * exp((-(max(_e962, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e968)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e971)))) * _e976) * 2f);
                    let _e979 = (*leakHue);
                    let _e980 = along_1;
                    let _e983 = L_4;
                    param_87 = _e983;
                    param_88 = (_e979 + (20f * _e980));
                    let _e984 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                    param_89 = _e984;
                    let _e985 = toLin22_u0028_vf3_u003b((&param_89));
                    let _e986 = L_4;
                    let _e989 = acc_1;
                    acc_1 = (_e989 + ((_e985 * _e986) * 0.8f));
                } else {
                    let _e991 = ty;
                    if (_e991 == 4i) {
                        let _e993 = Q_1;
                        let _e994 = dir;
                        let _e996 = dir;
                        let _e998 = hx;
                        sp_1 = (dot(_e993, _e994) / max(dot(abs(_e996), _e998), 0.001f));
                        let _e1002 = Q_1;
                        let _e1006 = sv;
                        param_90 = (((_e1002 * 1.7f) + vec2(3f)) + _e1006);
                        param_91 = 1f;
                        param_92 = 41f;
                        let _e1008 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                        n1_3 = _e1008;
                        let _e1009 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1009);
                        let _e1011 = sm;
                        let _e1012 = sm;
                        let _e1014 = n1_3;
                        let _e1019 = (*leak);
                        L_5 = ((((_e1011 * _e1012) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1014)))) * _e1019) * 1.15f);
                        let _e1022 = (*leakHue);
                        let _e1023 = sp_1;
                        let _e1026 = L_5;
                        param_93 = _e1026;
                        param_94 = (_e1022 + (22f * _e1023));
                        let _e1027 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                        param_95 = _e1027;
                        let _e1028 = toLin22_u0028_vf3_u003b((&param_95));
                        let _e1029 = L_5;
                        let _e1032 = acc_1;
                        acc_1 = (_e1032 + ((_e1028 * _e1029) * 0.8f));
                    } else {
                        let _e1034 = ty;
                        if (_e1034 == 6i) {
                            let _e1036 = (*leakSeed);
                            s_1 = (_e1036 + 1f);
                            let _e1038 = (*leakSeed);
                            param_96 = _e1038;
                            param_97 = 2f;
                            let _e1039 = azar_u0028_f1_u003b_f1_u003b((&param_96), (&param_97));
                            ns = (1i + i32(floor((_e1039 * 2.999f))));
                            i_5 = 0i;
                            loop {
                                let _e1044 = i_5;
                                if (_e1044 < 3i) {
                                    let _e1046 = i_5;
                                    let _e1047 = ns;
                                    if (_e1046 >= _e1047) {
                                        break;
                                    }
                                    let _e1049 = i_5;
                                    fi_1 = f32(_e1049);
                                    let _e1051 = fi_1;
                                    k_1 = (10f * _e1051);
                                    let _e1053 = a0_;
                                    let _e1054 = k_1;
                                    let _e1057 = (*leakSeed);
                                    param_98 = _e1057;
                                    param_99 = (3f + (1.2f * _e1054));
                                    let _e1058 = azar_u0028_f1_u003b_f1_u003b((&param_98), (&param_99));
                                    let _e1062 = fi_1;
                                    let _e1063 = k_1;
                                    let _e1066 = (*leakSeed);
                                    param_100 = _e1066;
                                    param_101 = (4f + (1.2f * _e1063));
                                    let _e1067 = azar_u0028_f1_u003b_f1_u003b((&param_100), (&param_101));
                                    ang_2 = ((_e1053 + ((_e1058 - 0.5f) * 5.4f)) + (_e1062 * (1.5f + (1.8f * _e1067))));
                                    let _e1072 = ang_2;
                                    let _e1074 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1072), -(sin(_e1074)));
                                    let _e1079 = hx[0u];
                                    let _e1081 = dr_1[0u];
                                    let _e1086 = hx[1u];
                                    let _e1088 = dr_1[1u];
                                    tt_2 = min((_e1079 / max(abs(_e1081), 0.001f)), (_e1086 / max(abs(_e1088), 0.001f)));
                                    let _e1093 = dr_1;
                                    let _e1094 = tt_2;
                                    let _e1096 = k_1;
                                    let _e1099 = (*leakSeed);
                                    param_102 = _e1099;
                                    param_103 = (5f + (1.2f * _e1096));
                                    let _e1100 = azar_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                                    sc_3 = ((_e1093 * _e1094) * mix(0.8f, 1.14f, _e1100));
                                    let _e1103 = k_1;
                                    let _e1106 = (*leakSeed);
                                    param_104 = _e1106;
                                    param_105 = (6f + (1.2f * _e1103));
                                    let _e1107 = azar_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    phi = (_e1107 * 6.2832f);
                                    let _e1109 = k_1;
                                    let _e1112 = (*leakSeed);
                                    param_106 = _e1112;
                                    param_107 = (7f + (1.2f * _e1109));
                                    let _e1113 = azar_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    st = _e1113;
                                    let _e1114 = phi;
                                    let _e1116 = phi;
                                    e1_ = vec2<f32>(cos(_e1114), sin(_e1116));
                                    let _e1120 = e1_[1u];
                                    let _e1123 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1120), _e1123);
                                    let _e1125 = k_1;
                                    let _e1128 = (*leakSeed);
                                    param_108 = _e1128;
                                    param_109 = (8f + (1.2f * _e1125));
                                    let _e1129 = azar_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    ra = mix(0.12f, 0.52f, _e1129);
                                    let _e1131 = ra;
                                    let _e1132 = k_1;
                                    let _e1135 = (*leakSeed);
                                    param_110 = _e1135;
                                    param_111 = (9f + (1.2f * _e1132));
                                    let _e1136 = azar_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    rb = (_e1131 * mix(0.22f, 1f, _e1136));
                                    let _e1139 = st;
                                    let _e1141 = st;
                                    if ((_e1139 > 0.34f) && (_e1141 < 0.67f)) {
                                        let _e1144 = k_1;
                                        let _e1147 = (*leakSeed);
                                        param_112 = _e1147;
                                        param_113 = (10f + (1.2f * _e1144));
                                        let _e1148 = azar_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                        ra = mix(0.55f, 1.1f, _e1148);
                                        let _e1150 = k_1;
                                        let _e1153 = (*leakSeed);
                                        param_114 = _e1153;
                                        param_115 = (11f + (1.2f * _e1150));
                                        let _e1154 = azar_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                        rb = mix(0.035f, 0.11f, _e1154);
                                    }
                                    let _e1156 = Q_1;
                                    let _e1157 = sc_3;
                                    q_3 = (_e1156 - _e1157);
                                    let _e1159 = q_3;
                                    let _e1160 = e1_;
                                    let _e1162 = ra;
                                    uu = (dot(_e1159, _e1160) / _e1162);
                                    let _e1164 = q_3;
                                    let _e1165 = e2_;
                                    let _e1167 = rb;
                                    vv = (dot(_e1164, _e1165) / _e1167);
                                    let _e1169 = uu;
                                    let _e1170 = uu;
                                    let _e1172 = vv;
                                    let _e1173 = vv;
                                    d2_ = ((_e1169 * _e1170) + (_e1172 * _e1173));
                                    let _e1176 = d2_;
                                    lobe = exp((-(pow(_e1176, 0.8f)) * 1.3f));
                                    let _e1181 = st;
                                    if (_e1181 >= 0.67f) {
                                        let _e1183 = k_1;
                                        let _e1186 = (*leakSeed);
                                        param_116 = _e1186;
                                        param_117 = (12f + (1.2f * _e1183));
                                        let _e1187 = azar_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                        R = mix(0.22f, 0.42f, _e1187);
                                        let _e1189 = d2_;
                                        let _e1191 = ra;
                                        let _e1193 = R;
                                        zr = (((sqrt(_e1189) * _e1191) - _e1193) / 0.05f);
                                        let _e1196 = lobe;
                                        let _e1198 = zr;
                                        let _e1200 = zr;
                                        let _e1204 = d2_;
                                        lobe = ((0.8f * _e1196) + ((0.5f * exp((-(_e1198) * _e1200))) * exp((-(_e1204) * 0.25f))));
                                    }
                                    let _e1210 = uu;
                                    let _e1212 = vv;
                                    let _e1217 = fi_1;
                                    let _e1221 = sv;
                                    let _e1223 = fi_1;
                                    param_118 = (((vec2<f32>((_e1210 * 2.2f), (_e1212 * 3.4f)) + vec2(60f)) + vec2((_e1217 * 9f))) + _e1221);
                                    param_119 = 0.85f;
                                    param_120 = (61f + (_e1223 * 7f));
                                    let _e1226 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_118), (&param_119), (&param_120));
                                    n1_4 = _e1226;
                                    let _e1227 = k_1;
                                    let _e1230 = (*leakSeed);
                                    param_121 = _e1230;
                                    param_122 = (13f + (1.2f * _e1227));
                                    let _e1231 = azar_u0028_f1_u003b_f1_u003b((&param_121), (&param_122));
                                    let _e1233 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1231) / (1f + (0.55f * _e1233)));
                                    let _e1237 = lobe;
                                    let _e1238 = n1_4;
                                    let _e1243 = amp;
                                    let _e1245 = (*leak);
                                    L_6 = ((((_e1237 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1238)))) * _e1243) * _e1245) * 1.7f);
                                    let _e1248 = (*leakHue);
                                    let _e1249 = k_1;
                                    let _e1252 = (*leakSeed);
                                    param_123 = _e1252;
                                    param_124 = (14f + (1.2f * _e1249));
                                    let _e1253 = azar_u0028_f1_u003b_f1_u003b((&param_123), (&param_124));
                                    hue_1 = (_e1248 + ((_e1253 - 0.5f) * 80f));
                                    let _e1257 = L_6;
                                    param_125 = _e1257;
                                    let _e1258 = hue_1;
                                    param_126 = _e1258;
                                    let _e1259 = leakColor_u0028_f1_u003b_f1_u003b((&param_125), (&param_126));
                                    param_127 = _e1259;
                                    let _e1260 = toLin22_u0028_vf3_u003b((&param_127));
                                    let _e1261 = L_6;
                                    let _e1264 = acc_1;
                                    acc_1 = (_e1264 + ((_e1260 * _e1261) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1266 = i_5;
                                    i_5 = (_e1266 + 1i);
                                }
                            }
                        } else {
                            let _e1269 = hx[0u];
                            let _e1271 = Q_1[0u];
                            let _e1275 = hx[1u];
                            let _e1277 = Q_1[1u];
                            e_2 = min((_e1269 - abs(_e1271)), (_e1275 - abs(_e1277)));
                            let _e1282 = Q_1[1u];
                            let _e1284 = Q_1[0u];
                            an = atan2(_e1282, _e1284);
                            let _e1286 = Q_1;
                            let _e1287 = Q_1;
                            ud = (_e1286 / vec2(max(length(_e1287), 0.001f)));
                            let _e1292 = ud;
                            let _e1294 = e_2;
                            let _e1296 = e_2;
                            let _e1303 = sv;
                            param_128 = ((((_e1292 * 2.4f) + vec2<f32>((_e1294 * 4f), (-(_e1296) * 2.6f))) + vec2(17f)) + _e1303);
                            param_129 = 0.8f;
                            param_130 = 51f;
                            let _e1305 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_128), (&param_129), (&param_130));
                            n1_5 = _e1305;
                            let _e1306 = Q_1;
                            let _e1310 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1306 + vec2(0.0001f))), _e1310), -1f, 1f)));
                            let _e1315 = e_2;
                            let _e1320 = n1_5;
                            let _e1325 = side;
                            let _e1327 = (*leak);
                            L_7 = ((((exp((-(max(_e1315, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1320)))) * _e1325) * _e1327) * 1.15f);
                            let _e1330 = (*leakHue);
                            let _e1331 = an;
                            let _e1335 = L_7;
                            param_131 = _e1335;
                            param_132 = (_e1330 + (30f * sin(_e1331)));
                            let _e1336 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                            param_133 = _e1336;
                            let _e1337 = toLin22_u0028_vf3_u003b((&param_133));
                            let _e1338 = L_7;
                            let _e1341 = acc_1;
                            acc_1 = (_e1341 + ((_e1337 * _e1338) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1343 = acc_1;
    return _e1343;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_134: vec2<f32>;
    var param_135: vec2<f32>;
    var param_136: f32;
    var param_137: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e481 = (*fuvDown_1);
    param_134 = _e481;
    let _e482 = (*outSize_1);
    param_135 = _e482;
    let _e485 = unnamed_2.B_P[29i];
    param_136 = _e485;
    let _e488 = unnamed_2.B_P[32i];
    param_137 = _e488;
    let _e491 = unnamed_2.B_P[33i];
    param_138 = _e491;
    let _e494 = unnamed_2.B_P[31i];
    param_139 = _e494;
    let _e497 = unnamed_2.B_P[30i];
    param_140 = _e497;
    let _e498 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
    return _e498;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e478 = (*fuv_1);
    fr = (length((_e478 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e482 = fr;
    let _e485 = unnamed_2.B_P[18i];
    fo = exp(-(pow((_e482 / (0.35f + (0.65f * _e485))), 2f)));
    let _e492 = (*lin);
    fl = pow(max(_e492, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e495 = (*lin);
    let _e498 = unnamed_2.B_P[17i];
    let _e500 = fo;
    let _e505 = fl;
    let _e508 = unnamed_2.B_P[17i];
    let _e510 = fo;
    o_1 = ((_e495 * (1f - ((0.8f * _e498) * (1f - _e500)))) + (_e505 * ((2.3f * _e508) * _e510)));
    let _e514 = (*lin);
    let _e515 = o_1;
    let _e518 = unnamed_2.B_P[19i];
    return mix(_e514, _e515, vec3(_e518));
}

fn l2s1_u0028_f1_u003b(v_3: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e474 = (*v_3);
    if (_e474 <= 0.0031308f) {
        let _e476 = (*v_3);
        local_3 = (_e476 * 12.92f);
    } else {
        let _e478 = (*v_3);
        local_3 = ((1.055f * pow(_e478, 0.41666666f)) - 0.055f);
    }
    let _e482 = local_3;
    return _e482;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_141: f32;
    var param_142: f32;
    var param_143: f32;

    let _e477 = (*v_4)[0u];
    param_141 = max(_e477, 0f);
    let _e479 = l2s1_u0028_f1_u003b((&param_141));
    let _e481 = (*v_4)[1u];
    param_142 = max(_e481, 0f);
    let _e483 = l2s1_u0028_f1_u003b((&param_142));
    let _e485 = (*v_4)[2u];
    param_143 = max(_e485, 0f);
    let _e487 = l2s1_u0028_f1_u003b((&param_143));
    return vec3<f32>(_e479, _e483, _e487);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_6: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e474 = (*a_6);
    let _e475 = (*b_4);
    return (_e474 <= _e475);
}

fn s2l_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_144: vec3<f32>;
    var param_145: vec3<f32>;
    var param_146: vec3<f32>;
    var param_147: vec3<f32>;
    var param_148: vec3<bool>;

    let _e480 = (*c_10);
    lo = (_e480 / vec3(12.92f));
    let _e483 = (*c_10);
    hi = pow(((max(_e483, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e490 = (*c_10);
    param_144 = _e490;
    param_145 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e491 = c_le_u0028_vf3_u003b_vf3_u003b((&param_144), (&param_145));
    let _e492 = hi;
    param_146 = _e492;
    let _e493 = lo;
    param_147 = _e493;
    param_148 = _e491;
    let _e494 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_146), (&param_147), (&param_148));
    return _e494;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_2: f32;

    let _e475 = (*v_5)[0u];
    let _e477 = (*v_5)[1u];
    let _e479 = (*v_5)[2u];
    m_2 = max(_e475, max(_e477, _e479));
    let _e482 = m_2;
    if (_e482 <= 1f) {
        let _e484 = (*v_5);
        return _e484;
    }
    let _e485 = (*v_5);
    let _e486 = m_2;
    let _e489 = m_2;
    let _e498 = unnamed_2.B_P[61i];
    return mix((_e485 / vec3(_e486)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e489 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e498)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_3: f32;
    var w_2: f32;
    var a_7: f32;
    var cs: f32;
    var sn: f32;
    var r_3: vec3<f32>;

    let _e482 = unnamed_2.B_P[61i];
    spec = _e482;
    let _e483 = spec;
    if (_e483 <= 0f) {
        let _e485 = (*v_6);
        return _e485;
    }
    let _e487 = (*v_6)[0u];
    let _e489 = (*v_6)[1u];
    let _e491 = (*v_6)[2u];
    m_3 = max(_e487, max(_e489, _e491));
    let _e494 = m_3;
    let _e497 = (*v_6)[0u];
    let _e499 = (*v_6)[2u];
    let _e501 = m_3;
    w_2 = (smoothstep(0.55f, 2.4f, _e494) * smoothstep(0.02f, 0.28f, ((_e497 - _e499) / max(_e501, 0.0001f))));
    let _e506 = w_2;
    if (_e506 <= 0f) {
        let _e508 = (*v_6);
        return _e508;
    }
    let _e509 = spec;
    let _e511 = w_2;
    a_7 = ((2.62f * _e509) * _e511);
    let _e513 = a_7;
    cs = cos(_e513);
    let _e515 = a_7;
    sn = sin(_e515);
    let _e517 = (*v_6);
    let _e518 = cs;
    let _e520 = (*v_6);
    let _e522 = sn;
    let _e525 = (*v_6);
    let _e528 = cs;
    r_3 = (((_e517 * _e518) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e520) * _e522)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e525)) * (1f - _e528)));
    let _e532 = r_3;
    return max(_e532, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_6: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_2: vec3<f32>;
    var param_149: vec3<f32>;
    var param_150: vec3<f32>;

    let _e478 = textureDimensions(T_dz, 0i);
    let _e483 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e478).x)), f32(bitcast<u32>(vec2<i32>(_e483).y))));
    let _e491 = (*p_5);
    let _e492 = px;
    let _e494 = (_e491 + (_e492 * vec2<f32>(1f, 1f)));
    let _e495 = (*i_6);
    let _e499 = vec3<f32>(_e494.x, _e494.y, f32(_e495));
    let _e505 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e499.x, _e499.y), i32(_e499.z), 0f);
    let _e507 = (*p_5);
    let _e508 = px;
    let _e510 = (_e507 + (_e508 * vec2<f32>(-1f, 1f)));
    let _e511 = (*i_6);
    let _e515 = vec3<f32>(_e510.x, _e510.y, f32(_e511));
    let _e521 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e515.x, _e515.y), i32(_e515.z), 0f);
    let _e524 = (*p_5);
    let _e525 = px;
    let _e527 = (_e524 + (_e525 * vec2<f32>(1f, -1f)));
    let _e528 = (*i_6);
    let _e532 = vec3<f32>(_e527.x, _e527.y, f32(_e528));
    let _e538 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e532.x, _e532.y), i32(_e532.z), 0f);
    let _e541 = (*p_5);
    let _e542 = px;
    let _e544 = (_e541 + (_e542 * vec2<f32>(-1f, -1f)));
    let _e545 = (*i_6);
    let _e549 = vec3<f32>(_e544.x, _e544.y, f32(_e545));
    let _e555 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e549.x, _e549.y), i32(_e549.z), 0f);
    s_2 = (((_e505.xyz + _e521.xyz) + _e538.xyz) + _e555.xyz);
    let _e558 = s_2;
    param_149 = (_e558 * 0.25f);
    let _e560 = dzSp_u0028_vf3_u003b((&param_149));
    param_150 = _e560;
    let _e561 = dzc_u0028_vf3_u003b((&param_150));
    return _e561;
}

fn applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b(cIn: ptr<function, vec3<f32>>, uv_6: ptr<function, vec2<f32>>, fuv_2: ptr<function, vec2<f32>>) -> vec3<f32> {
    var c_11: vec3<f32>;
    var md: f32;
    var local_4: f32;
    var pp: vec2<f32>;
    var lc0_: f32;
    var m_4: f32;
    var ta: f32;
    var dist_2: f32;
    var hw_1: f32;
    var fr_1: f32;
    var t_1: f32;
    var bl: vec3<f32>;
    var param_151: vec2<f32>;
    var param_152: u32;
    var param_153: vec2<f32>;
    var param_154: u32;
    var param_155: vec2<f32>;
    var param_156: u32;
    var param_157: vec2<f32>;
    var param_158: u32;
    var param_159: vec2<f32>;
    var param_160: u32;
    var tw: f32;
    var tc: vec3<f32>;
    var param_161: f32;
    var bw: vec3<f32>;
    var param_162: vec2<f32>;
    var param_163: u32;
    var lw: f32;
    var gm_1: f32;
    var local_5: f32;
    var gb: vec3<f32>;
    var param_164: vec2<f32>;
    var param_165: u32;
    var gl2_1: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_166: f32;
    var hb: vec3<f32>;
    var param_167: vec2<f32>;
    var param_168: u32;
    var param_169: f32;
    var mxc: f32;
    var phi_3566_: bool;
    var phi_3574_: bool;
    var phi_3582_: bool;

    let _e519 = (*cIn);
    c_11 = _e519;
    let _e522 = unnamed_2.B_P[50i];
    let _e523 = (_e522 > 0f);
    phi_3566_ = _e523;
    if !(_e523) {
        let _e527 = unnamed_2.B_P[60i];
        phi_3566_ = (_e527 > 0f);
    }
    let _e530 = phi_3566_;
    phi_3574_ = _e530;
    if !(_e530) {
        let _e534 = unnamed_2.B_P[63i];
        phi_3574_ = (_e534 > 0f);
    }
    let _e537 = phi_3574_;
    phi_3582_ = _e537;
    if !(_e537) {
        let _e541 = unnamed_2.B_P[67i];
        phi_3582_ = (_e541 > 0f);
    }
    let _e544 = phi_3582_;
    if !(_e544) {
        let _e546 = c_11;
        return _e546;
    }
    let _e549 = unnamed_2.B_P[50i];
    if (_e549 > 0f) {
        let _e553 = unnamed_2.B_P[51i];
        if (_e553 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e557 = unnamed_2.B_P[51i];
            local_4 = floor((_e557 + 0.5f));
        }
        let _e560 = local_4;
        md = _e560;
        let _e562 = (*fuv_2)[0u];
        let _e564 = (*fuv_2)[1u];
        pp = ((vec2<f32>(_e562, (1f - _e564)) - vec2(0.5f)) * 2f);
        let _e570 = c_11;
        lc0_ = dot(_e570, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_4 = 1f;
        let _e572 = md;
        if (_e572 == 3f) {
            let _e576 = unnamed_2.B_P[52i];
            ta = (_e576 * 0.017453292f);
            let _e578 = pp;
            let _e579 = ta;
            let _e582 = ta;
            let _e588 = unnamed_2.B_P[56i];
            dist_2 = abs((dot(_e578, vec2<f32>(-(sin(_e579)), cos(_e582))) - _e588));
            let _e593 = unnamed_2.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e593);
            let _e595 = hw_1;
            let _e596 = hw_1;
            let _e598 = dist_2;
            m_4 = smoothstep(_e595, (_e596 + 0.5f), _e598);
        } else {
            let _e602 = unnamed_2.B_P[54i];
            if (_e602 > 0f) {
                let _e606 = unnamed_2.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e606);
                let _e608 = fr_1;
                let _e609 = fr_1;
                let _e611 = pp;
                let _e617 = unnamed_2.B_P[54i];
                m_4 = mix(1f, smoothstep(_e608, (_e609 + 0.5f), (length(_e611) * 0.7071f)), _e617);
            }
        }
        let _e621 = unnamed_2.B_P[57i];
        if (_e621 > 0f) {
            let _e623 = lc0_;
            let _e627 = unnamed_2.B_P[57i];
            let _e629 = m_4;
            m_4 = (_e629 * mix(1f, smoothstep(0.15f, 0.75f, _e623), _e627));
        } else {
            let _e633 = unnamed_2.B_P[57i];
            if (_e633 < 0f) {
                let _e635 = lc0_;
                let _e640 = unnamed_2.B_P[57i];
                let _e643 = m_4;
                m_4 = (_e643 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e635)), -(_e640)));
            }
        }
        let _e645 = m_4;
        t_1 = (clamp(_e645, 0f, 1f) * 3f);
        let _e648 = t_1;
        if (_e648 <= 1f) {
            let _e650 = c_11;
            let _e651 = (*uv_6);
            param_151 = _e651;
            param_152 = 0u;
            let _e652 = dzL_u0028_vf2_u003b_u1_u003b((&param_151), (&param_152));
            let _e653 = t_1;
            bl = mix(_e650, _e652, vec3(_e653));
        } else {
            let _e656 = t_1;
            if (_e656 <= 2f) {
                let _e658 = (*uv_6);
                param_153 = _e658;
                param_154 = 0u;
                let _e659 = dzL_u0028_vf2_u003b_u1_u003b((&param_153), (&param_154));
                let _e660 = (*uv_6);
                param_155 = _e660;
                param_156 = 1u;
                let _e661 = dzL_u0028_vf2_u003b_u1_u003b((&param_155), (&param_156));
                let _e662 = t_1;
                bl = mix(_e659, _e661, vec3((_e662 - 1f)));
            } else {
                let _e666 = (*uv_6);
                param_157 = _e666;
                param_158 = 1u;
                let _e667 = dzL_u0028_vf2_u003b_u1_u003b((&param_157), (&param_158));
                let _e668 = (*uv_6);
                param_159 = _e668;
                param_160 = 2u;
                let _e669 = dzL_u0028_vf2_u003b_u1_u003b((&param_159), (&param_160));
                let _e670 = t_1;
                bl = mix(_e667, _e669, vec3((_e670 - 2f)));
            }
        }
        let _e674 = t_1;
        tw = min(_e674, 1f);
        let _e676 = md;
        if (_e676 == 2f) {
            let _e678 = bl;
            let _e679 = c_11;
            let _e682 = bl;
            let _e690 = tw;
            bl = mix(_e678, (vec3(1f) - ((vec3(1f) - _e679) * (vec3(1f) - clamp((_e682 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e690)));
        }
        let _e696 = unnamed_2.B_P[53i];
        if (_e696 > 0f) {
            let _e698 = bl;
            let _e701 = unnamed_2.B_P[53i];
            let _e704 = bl;
            let _e708 = tw;
            let _e710 = bl;
            bl = (_e710 + ((((_e698 * _e701) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e704, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e708));
        }
        let _e714 = unnamed_2.B_P[58i];
        if (_e714 > 0f) {
            let _e718 = unnamed_2.B_P[59i];
            param_161 = (_e718 / 360f);
            let _e720 = hue2rgb_u0028_f1_u003b((&param_161));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e720, vec3(0.6f));
            let _e723 = tc;
            let _e725 = tc;
            tc = (_e725 / vec3(dot(_e723, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e728 = bl;
            let _e729 = bl;
            let _e731 = tc;
            let _e735 = unnamed_2.B_P[58i];
            let _e737 = tw;
            bl = mix(_e728, (_e731 * dot(_e729, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e735 * 0.85f) * _e737)));
        }
        let _e741 = bl;
        c_11 = _e741;
    }
    let _e744 = unnamed_2.B_P[60i];
    if (_e744 > 0f) {
        let _e746 = (*uv_6);
        param_162 = _e746;
        param_163 = 5u;
        let _e747 = dzL_u0028_vf2_u003b_u1_u003b((&param_162), (&param_163));
        bw = _e747;
        let _e748 = bw;
        lw = dot(_e748, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e750 = bw;
        let _e751 = lw;
        let _e756 = unnamed_2.B_P[60i];
        let _e759 = bw;
        let _e760 = bw;
        let _e764 = unnamed_2.B_P[60i];
        let _e768 = c_11;
        c_11 = (_e768 + ((((_e750 - vec3(_e751)) * _e756) * 1.1f) + (((_e759 * _e760) * _e764) * 0.1f)));
    }
    let _e772 = unnamed_2.B_P[63i];
    if (_e772 > 0f) {
        let _e776 = unnamed_2.B_P[65i];
        if (_e776 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e780 = unnamed_2.B_P[65i];
            local_5 = floor((_e780 + 0.5f));
        }
        let _e783 = local_5;
        gm_1 = _e783;
        let _e784 = (*uv_6);
        param_164 = _e784;
        param_165 = 3u;
        let _e785 = dzL_u0028_vf2_u003b_u1_u003b((&param_164), (&param_165));
        gb = _e785;
        let _e786 = gb;
        gl2_1 = dot(_e786, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e790 = unnamed_2.B_P[63i];
        g = _e790;
        let _e791 = gm_1;
        if (_e791 == 2f) {
            let _e793 = c_11;
            let _e794 = c_11;
            let _e797 = gb;
            let _e805 = g;
            c_11 = mix(_e793, (vec3(1f) - ((vec3(1f) - _e794) * (vec3(1f) - clamp((_e797 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e805 * 0.85f)));
            let _e809 = c_11;
            let _e810 = gb;
            let _e811 = g;
            c_11 = mix(_e809, _e810, vec3((_e811 * 0.22f)));
            let _e815 = c_11;
            let _e819 = g;
            let _e821 = c_11;
            c_11 = (_e821 + (((vec3(1f) - _e815) * 0.05f) * _e819));
        } else {
            let _e823 = gb;
            let _e824 = gl2_1;
            gc = (_e823 * smoothstep(0.2f, 0.85f, _e824));
            let _e827 = gm_1;
            if (_e827 == 3f) {
                let _e831 = unnamed_2.B_P[66i];
                param_166 = (_e831 / 360f);
                let _e833 = hue2rgb_u0028_f1_u003b((&param_166));
                tc_1 = _e833;
                let _e834 = gc;
                let _e835 = tc_1;
                let _e836 = gl2_1;
                gc = mix(_e834, ((_e835 * smoothstep(0.12f, 0.8f, _e836)) * 1.1f), vec3(0.8f));
            }
            let _e842 = c_11;
            let _e845 = gc;
            let _e846 = g;
            c_11 = (vec3(1f) - ((vec3(1f) - _e842) * (vec3(1f) - clamp((_e845 * _e846), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e854 = c_11;
            let _e855 = gb;
            let _e856 = g;
            c_11 = mix(_e854, _e855, vec3((_e856 * 0.15f)));
        }
    }
    let _e862 = unnamed_2.B_P[67i];
    if (_e862 > 0f) {
        let _e864 = (*uv_6);
        param_167 = _e864;
        param_168 = 4u;
        let _e865 = dzL_u0028_vf2_u003b_u1_u003b((&param_167), (&param_168));
        hb = _e865;
        let _e868 = unnamed_2.B_P[69i];
        param_169 = (_e868 / 360f);
        let _e870 = hue2rgb_u0028_f1_u003b((&param_169));
        let _e871 = hb;
        let _e880 = unnamed_2.B_P[67i];
        let _e883 = c_11;
        c_11 = (_e883 + (((_e870 * (1f - exp((-(dot(_e871, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e880) * 0.95f));
    }
    let _e886 = c_11[0u];
    let _e888 = c_11[1u];
    let _e890 = c_11[2u];
    mxc = max(_e886, max(_e888, _e890));
    let _e893 = mxc;
    if (_e893 > 1.3f) {
        let _e895 = mxc;
        let _e897 = c_11;
        c_11 = (_e897 * (1.3f / _e895));
    }
    let _e899 = c_11;
    return max(_e899, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_12: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_8: vec3<f32>;
    var l_3: vec3<f32>;
    var s_3: vec3<f32>;

    let _e478 = unnamed.FULL[2u];
    if (_e478 == 0u) {
        let _e480 = (*c_12);
        return _e480;
    }
    let _e481 = (*c_12);
    a_8 = abs(_e481.xyz);
    let _e484 = (*c_12);
    let _e487 = a_8;
    let _e493 = a_8;
    let _e496 = a_8;
    l_3 = (sign(_e484.xyz) * select(pow(((_e487 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e493 / vec3(12.92f)), (_e496 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e500 = l_3;
    let _e502 = l_3;
    let _e504 = l_3;
    s_3 = vec3<f32>(dot(_e500, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e502, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e504, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e507 = s_3;
    a_8 = abs(_e507);
    let _e509 = s_3;
    let _e511 = a_8;
    let _e516 = a_8;
    let _e518 = a_8;
    let _e521 = (sign(_e509) * select(((pow(_e511, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e516 * 12.92f), (_e518 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e523 = (*c_12)[3u];
    return vec4<f32>(_e521.x, _e521.y, _e521.z, _e523);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_7: ptr<function, vec2<f32>>, fuv_3: ptr<function, vec2<f32>>, outSize_2: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_170: vec4<f32>;
    var param_171: vec4<f32>;

    let _e488 = unnamed_2.B_P[62i];
    if (_e488 <= 0f) {
        let _e490 = (*base);
        return _e490;
    }
    let _e491 = (*fuv_3);
    dv = (_e491 - vec2(0.5f));
    let _e494 = dv;
    dl_1 = length(_e494);
    let _e496 = dv;
    let _e497 = dl_1;
    let _e503 = unnamed_2.B_P[62i];
    sh = (((_e496 * (0.35f + (1.5f * _e497))) * _e503) * 0.03f);
    let _e506 = sh;
    let _e507 = (*outSize_2);
    dp = (_e506 * _e507);
    let _e510 = (*mv)[0u];
    let _e512 = dp[0u];
    let _e515 = (*mv)[1u];
    let _e517 = dp[1u];
    let _e521 = (*mv)[2u];
    let _e523 = dp[0u];
    let _e526 = (*mv)[3u];
    let _e528 = dp[1u];
    let _e532 = (*size_2);
    du = (vec2<f32>(((_e510 * _e512) + (_e515 * _e517)), ((_e521 * _e523) + (_e526 * _e528))) / _e532);
    let _e534 = (*base);
    ab = _e534;
    let _e535 = (*uv_7);
    let _e536 = du;
    let _e538 = textureSampleLevel(T_src, sLin, (_e535 + _e536), 0f);
    param_170 = _e538;
    let _e539 = srcFix_u0028_vf4_u003b((&param_170));
    ab[0u] = clamp(_e539.x, 0f, 1f);
    let _e543 = (*uv_7);
    let _e544 = du;
    let _e546 = textureSampleLevel(T_src, sLin, (_e543 - _e544), 0f);
    param_171 = _e546;
    let _e547 = srcFix_u0028_vf4_u003b((&param_171));
    ab[2u] = clamp(_e547.z, 0f, 1f);
    let _e551 = ab;
    return _e551;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_5: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e476 = (*x_5);
    let _e477 = (*e0_);
    let _e479 = (*e1_1);
    let _e480 = (*e0_);
    t_2 = clamp(((_e476 - _e477) / (_e479 - _e480)), 0f, 1f);
    let _e484 = t_2;
    let _e485 = t_2;
    let _e487 = t_2;
    return ((_e484 * _e485) * (3f - (2f * _e487)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_2: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_172: f32;
    var param_173: f32;
    var param_174: f32;
    var dk: f32;
    var param_175: f32;
    var param_176: f32;
    var param_177: f32;
    var c_13: vec3<f32>;

    let _e487 = (*cv)[0u];
    let _e490 = (*dO)[0u];
    let _e494 = (*cv)[1u];
    let _e497 = (*dO)[1u];
    de = min(((0.5f * _e487) - abs(_e490)), ((0.5f * _e494) - abs(_e497)));
    let _e501 = (*zoom);
    let _e503 = (*zoom);
    param_172 = (0.7f / _e501);
    param_173 = (1.5f / _e503);
    let _e505 = de;
    param_174 = _e505;
    let _e506 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_172), (&param_173), (&param_174));
    ln = (1f - _e506);
    let _e508 = (*fr_2);
    param_175 = 0.18f;
    param_176 = 0.38f;
    param_177 = dot(_e508.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e511 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_175), (&param_176), (&param_177));
    dk = (1f - _e511);
    let _e513 = (*fr_2);
    let _e515 = ln;
    let _e516 = dk;
    c_13 = mix(_e513.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e515 * _e516) * 0.9f)));
    let _e521 = c_13;
    let _e523 = (*fr_2)[3u];
    return vec4<f32>(_e521.x, _e521.y, _e521.z, _e523);
}

fn frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b(row: ptr<function, i32>, q_4: ptr<function, vec2<f32>>, h_4: ptr<function, f32>, tw4_: ptr<function, vec4<f32>>, zoom_1: ptr<function, f32>) -> f32 {
    var texel: f32;
    var tx: f32;
    var ty_1: f32;
    var tw_1: f32;
    var local_6: f32;
    var local_7: f32;
    var local_8: f32;
    var lod_6: f32;
    var tuv: vec2<f32>;

    let _e486 = (*h_4);
    texel = (_e486 / 36f);
    let _e488 = texel;
    if !((_e488 > 0f)) {
        return 0f;
    }
    let _e492 = (*q_4)[0u];
    let _e493 = texel;
    tx = (_e492 / _e493);
    let _e496 = (*q_4)[1u];
    let _e497 = texel;
    ty_1 = (_e496 / _e497);
    let _e499 = (*row);
    if (_e499 == 0i) {
        let _e502 = (*tw4_)[0u];
        local_6 = _e502;
    } else {
        let _e503 = (*row);
        if (_e503 == 1i) {
            let _e506 = (*tw4_)[1u];
            local_7 = _e506;
        } else {
            let _e507 = (*row);
            if (_e507 == 2i) {
                let _e510 = (*tw4_)[2u];
                local_8 = _e510;
            } else {
                let _e512 = (*tw4_)[3u];
                local_8 = _e512;
            }
            let _e513 = local_8;
            local_7 = _e513;
        }
        let _e514 = local_7;
        local_6 = _e514;
    }
    let _e515 = local_6;
    tw_1 = _e515;
    let _e516 = tx;
    let _e518 = tx;
    let _e519 = tw_1;
    let _e522 = ty_1;
    let _e525 = ty_1;
    if ((((_e516 < 0f) || (_e518 > _e519)) || (_e522 < -14f)) || (_e525 > 48f)) {
        return 0f;
    }
    let _e528 = texel;
    let _e529 = (*zoom_1);
    lod_6 = max(log2((1f / max((_e528 * _e529), 0.000001f))), 0f);
    let _e535 = tx;
    let _e537 = (*row);
    let _e541 = ty_1;
    tuv = vec2<f32>((_e535 / 4096f), ((((f32(_e537) * 64f) + 50f) - _e541) / 256f));
    let _e545 = tuv;
    let _e546 = lod_6;
    let _e547 = textureSampleLevel(T_frTex, frTxtSmp, _e545, _e546);
    return _e547.x;
}

fn fr_hash12_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e475 = (*p_6)[0u];
    let _e477 = (*p_6)[1u];
    let _e479 = (*p_6)[0u];
    p3_1 = fract((vec3<f32>(_e475, _e477, _e479) * 0.1031f));
    let _e483 = p3_1;
    let _e484 = p3_1;
    let _e489 = p3_1;
    p3_1 = (_e489 + vec3(dot(_e483, (_e484.yzx + vec3(33.33f)))));
    let _e493 = p3_1[0u];
    let _e495 = p3_1[1u];
    let _e498 = p3_1[2u];
    return fract(((_e493 + _e495) * _e498));
}

fn frN_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var i_7: vec2<f32>;
    var f_5: vec2<f32>;
    var a_9: f32;
    var param_178: vec2<f32>;
    var param_179: vec2<f32>;
    var b_5: f32;
    var param_180: vec2<f32>;
    var param_181: vec2<f32>;

    let _e481 = (*p_7);
    i_7 = floor(_e481);
    let _e483 = (*p_7);
    f_5 = fract(_e483);
    let _e485 = f_5;
    let _e486 = f_5;
    let _e488 = f_5;
    f_5 = ((_e485 * _e486) * (vec2(3f) - (_e488 * 2f)));
    let _e493 = i_7;
    param_178 = _e493;
    let _e494 = fr_hash12_u0028_vf2_u003b((&param_178));
    let _e495 = i_7;
    param_179 = (_e495 + vec2<f32>(1f, 0f));
    let _e497 = fr_hash12_u0028_vf2_u003b((&param_179));
    let _e499 = f_5[0u];
    a_9 = mix(_e494, _e497, _e499);
    let _e501 = i_7;
    param_180 = (_e501 + vec2<f32>(0f, 1f));
    let _e503 = fr_hash12_u0028_vf2_u003b((&param_180));
    let _e504 = i_7;
    param_181 = (_e504 + vec2<f32>(1f, 1f));
    let _e506 = fr_hash12_u0028_vf2_u003b((&param_181));
    let _e508 = f_5[0u];
    b_5 = mix(_e503, _e506, _e508);
    let _e510 = a_9;
    let _e511 = b_5;
    let _e513 = f_5[1u];
    return mix(_e510, _e511, _e513);
}

fn frFbm_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var s_4: f32;
    var a_10: f32;
    var k_2: i32;
    var param_182: vec2<f32>;

    s_4 = 0f;
    a_10 = 0.5f;
    k_2 = 0i;
    loop {
        let _e477 = k_2;
        if (_e477 < 5i) {
            let _e479 = a_10;
            let _e480 = (*p_8);
            param_182 = _e480;
            let _e481 = frN_u0028_vf2_u003b((&param_182));
            let _e483 = s_4;
            s_4 = (_e483 + (_e479 * _e481));
            let _e485 = (*p_8);
            (*p_8) = ((_e485 * 2.03f) + vec2(17.3f));
            let _e489 = a_10;
            a_10 = (_e489 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e491 = k_2;
            k_2 = (_e491 + 1i);
        }
    }
    let _e493 = s_4;
    return (_e493 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_11: ptr<function, f32>, c_14: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e477 = (*A);
    let _e478 = (*a_11);
    let _e480 = (*A);
    let _e481 = (*a_11);
    n_1 = ((_e477 + _e478) - (_e480 * _e481));
    let _e484 = (*C);
    let _e485 = (*A);
    let _e487 = (*a_11);
    let _e490 = (*c_14);
    let _e491 = (*a_11);
    let _e494 = n_1;
    (*C) = ((((_e484 * _e485) * (1f - _e487)) + (_e490 * _e491)) / vec3(max(_e494, 0.0001f)));
    let _e498 = n_1;
    (*A) = _e498;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
    var param_183: vec2<f32>;

    let _e475 = (*seed_2);
    let _e477 = (*k_3);
    let _e480 = (*k_3);
    param_183 = vec2<f32>(((_e475 * 0.731f) + (_e477 * 7.13f)), (_e480 + 1.7f));
    let _e483 = fr_hash12_u0028_vf2_u003b((&param_183));
    return _e483;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_9: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_4: ptr<function, f32>) -> f32 {
    var q_5: vec2<f32>;

    let _e476 = (*p_9);
    let _e478 = (*hp);
    let _e480 = (*r_4);
    q_5 = ((abs(_e476) - _e478) + vec2(_e480));
    let _e483 = q_5;
    let _e487 = q_5[0u];
    let _e489 = q_5[1u];
    let _e493 = (*r_4);
    return ((length(max(_e483, vec2<f32>(0f, 0f))) + min(max(_e487, _e489), 0f)) - _e493);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_10: vec3<f32>;

    let _e474 = (*h_5);
    p_10 = (abs(((fract((vec3(_e474) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e484 = p_10;
    return clamp(_e484, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, cen_1: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T: ptr<function, f32>, st_1: ptr<function, i32>, outSize_3: ptr<function, vec2<f32>>, cv_1: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_11: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_184: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_185: vec2<f32>;
    var param_186: vec2<f32>;
    var param_187: f32;
    var cov: f32;
    var param_188: f32;
    var param_189: f32;
    var param_190: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_191: vec2<f32>;
    var param_192: vec2<f32>;
    var param_193: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_9: vec2<f32>;
    var shade: f32;
    var bw_1: f32;
    var ring: f32;
    var param_194: f32;
    var param_195: f32;
    var param_196: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_197: vec2<f32>;
    var param_198: vec2<f32>;
    var param_199: f32;
    var param_200: f32;
    var param_201: f32;
    var param_202: f32;
    var param_203: vec2<f32>;
    var param_204: vec2<f32>;
    var param_205: f32;
    var param_206: vec2<f32>;
    var param_207: vec2<f32>;
    var param_208: f32;
    var param_209: f32;
    var param_210: f32;
    var param_211: f32;
    var sdW: f32;
    var param_212: vec2<f32>;
    var param_213: vec2<f32>;
    var param_214: f32;
    var sh2_: f32;
    var tA: f32;
    var tC: vec3<f32>;
    var i_8: i32;
    var sx: f32;
    var a_12: f32;
    var v_7: vec2<f32>;
    var q_6: vec2<f32>;
    var tw_2: f32;
    var th: f32;
    var zig: f32;
    var ex: f32;
    var inT: f32;
    var param_215: f32;
    var param_216: f32;
    var param_217: f32;
    var hh: f32;
    var param_218: f32;
    var param_219: f32;
    var tc_2: vec3<f32>;
    var param_220: f32;
    var param_221: vec2<f32>;
    var param_222: f32;
    var param_223: f32;
    var param_224: f32;
    var param_225: f32;
    var param_226: vec3<f32>;
    var param_227: f32;
    var param_228: vec3<f32>;
    var v0_: f32;
    var param_229: f32;
    var param_230: f32;
    var v1_: f32;
    var param_231: f32;
    var param_232: f32;
    var v2_: f32;
    var param_233: f32;
    var param_234: f32;
    var v3_: f32;
    var param_235: f32;
    var param_236: f32;
    var v4_: f32;
    var param_237: f32;
    var param_238: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_239: vec2<f32>;
    var param_240: vec2<f32>;
    var sdP: f32;
    var param_241: vec2<f32>;
    var param_242: vec2<f32>;
    var param_243: f32;
    var param_244: f32;
    var param_245: f32;
    var param_246: f32;
    var wv: f32;
    var param_247: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_248: vec2<f32>;
    var param_249: vec2<f32>;
    var param_250: f32;
    var param_251: vec2<f32>;
    var blk: f32;
    var param_252: f32;
    var param_253: f32;
    var param_254: f32;
    var cell_4: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_255: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_256: f32;
    var param_257: f32;
    var param_258: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_259: vec2<f32>;
    var param_260: f32;
    var param_261: f32;
    var param_262: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_263: f32;
    var param_264: f32;
    var v1_1: f32;
    var param_265: f32;
    var param_266: f32;
    var v2_1: f32;
    var param_267: f32;
    var param_268: f32;
    var v3_1: f32;
    var param_269: f32;
    var param_270: f32;
    var v4_1: f32;
    var param_271: f32;
    var param_272: f32;
    var tm: i32;
    var local_10: i32;
    var local_11: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_12: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_273: vec2<f32>;
    var param_274: vec2<f32>;
    var param_275: f32;
    var nP_1: f32;
    var param_276: vec2<f32>;
    var param_277: vec2<f32>;
    var sdP_1: f32;
    var param_278: f32;
    var param_279: f32;
    var param_280: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_281: vec2<f32>;
    var param_282: vec2<f32>;
    var param_283: f32;
    var param_284: vec2<f32>;
    var param_285: vec2<f32>;
    var blk_1: f32;
    var param_286: f32;
    var param_287: f32;
    var param_288: f32;
    var nib: f32;
    var param_289: vec2<f32>;
    var param_290: f32;
    var param_291: f32;
    var param_292: f32;
    var param_293: f32;
    var param_294: f32;
    var param_295: f32;
    var mir: bool;
    var param_296: f32;
    var param_297: f32;
    var run: f32;
    var local_13: f32;
    var txt: f32;
    var h_6: f32;
    var t0_: f32;
    var param_298: i32;
    var param_299: vec2<f32>;
    var param_300: f32;
    var param_301: vec4<f32>;
    var param_302: f32;
    var t2_: f32;
    var param_303: i32;
    var param_304: vec2<f32>;
    var param_305: f32;
    var param_306: vec4<f32>;
    var param_307: f32;
    var param_308: i32;
    var param_309: vec2<f32>;
    var param_310: f32;
    var param_311: vec4<f32>;
    var param_312: f32;
    var param_313: i32;
    var param_314: vec2<f32>;
    var param_315: f32;
    var param_316: vec4<f32>;
    var param_317: f32;
    var r0_: f32;
    var param_318: f32;
    var param_319: f32;
    var r1_: f32;
    var param_320: f32;
    var param_321: f32;
    var r2_: f32;
    var param_322: f32;
    var param_323: f32;
    var r3_: f32;
    var param_324: f32;
    var param_325: f32;
    var r4_1: f32;
    var param_326: f32;
    var param_327: f32;
    var r5_: f32;
    var param_328: f32;
    var param_329: f32;
    var sideMode: i32;
    var local_14: i32;
    var ci: i32;
    var gc_1: vec3<f32>;
    var local_15: vec3<f32>;
    var local_16: vec3<f32>;
    var lc: vec3<f32>;
    var local_17: vec3<f32>;
    var local_18: vec3<f32>;
    var bk_2: f32;
    var rP_2: f32;
    var sdP_2: f32;
    var param_330: vec2<f32>;
    var param_331: vec2<f32>;
    var param_332: f32;
    var param_333: vec2<f32>;
    var param_334: f32;
    var param_335: f32;
    var param_336: f32;
    var sdB_2: f32;
    var param_337: vec2<f32>;
    var param_338: vec2<f32>;
    var param_339: f32;
    var param_340: vec2<f32>;
    var blk_2: f32;
    var param_341: f32;
    var param_342: f32;
    var param_343: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_9: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_19: f32;
    var ph: f32;
    var param_344: vec2<f32>;
    var pat: f32;
    var param_345: f32;
    var param_346: f32;
    var param_347: f32;
    var param_348: f32;
    var param_349: f32;
    var param_350: f32;
    var nn: f32;
    var param_351: vec2<f32>;
    var g_1: f32;
    var param_352: f32;
    var param_353: f32;
    var param_354: f32;
    var param_355: f32;
    var param_356: f32;
    var param_357: f32;
    var a1_: f32;
    var A_1: f32;
    var C_1: vec3<f32>;
    var param_358: f32;
    var param_359: vec3<f32>;
    var param_360: f32;
    var param_361: vec3<f32>;
    var param_362: f32;
    var param_363: vec3<f32>;
    var param_364: f32;
    var param_365: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc_1: vec2<f32>;
    var dl_2: f32;
    var lk: f32;
    var param_366: f32;
    var param_367: vec3<f32>;
    var param_368: f32;
    var param_369: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_20: vec2<f32>;
    var hq: vec2<f32>;
    var local_21: vec2<f32>;
    var Cq: vec2<f32>;
    var local_22: vec2<f32>;
    var s0_: f32;
    var param_370: f32;
    var param_371: f32;
    var s1_: f32;
    var param_372: f32;
    var param_373: f32;
    var s2_: f32;
    var param_374: f32;
    var param_375: f32;
    var s3_: f32;
    var param_376: f32;
    var param_377: f32;
    var s4_: f32;
    var param_378: f32;
    var param_379: f32;
    var rP_3: f32;
    var param_380: vec2<f32>;
    var param_381: vec2<f32>;
    var param_382: f32;
    var param_383: f32;
    var param_384: f32;
    var param_385: f32;
    var band_1: f32;
    var pitch: f32;
    var k_4: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_386: vec2<f32>;
    var param_387: vec2<f32>;
    var param_388: f32;
    var inBandZ: f32;
    var param_389: f32;
    var param_390: f32;
    var param_391: f32;
    var mir_1: bool;
    var sw_1: bool;
    var param_392: f32;
    var param_393: f32;
    var h_7: f32;
    var yl: f32;
    var run_1: f32;
    var local_23: f32;
    var top: f32;
    var param_394: i32;
    var param_395: vec2<f32>;
    var param_396: f32;
    var param_397: vec4<f32>;
    var param_398: f32;
    var bot: f32;
    var param_399: i32;
    var param_400: vec2<f32>;
    var param_401: f32;
    var param_402: vec4<f32>;
    var param_403: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_13: f32;
    var rgb_2: vec3<f32>;
    var local_24: vec3<f32>;
    var phi_2514_: bool;
    var phi_2523_: bool;

    let _e867 = (*zoom_2);
    aa = (0.8f / _e867);
    let _e869 = (*dO_1);
    let _e870 = (*cen_1);
    p_11 = (_e869 - _e870);
    let _e874 = unnamed_2.B_P[89i];
    seed_3 = (_e874 * 13.17f);
    let _e878 = unnamed_2.B_P[85i];
    lum = _e878;
    let _e879 = lum;
    let _e886 = unnamed_2.B_P[84i];
    chroma = ((1f - abs(((2f * _e879) - 1f))) * _e886);
    let _e888 = lum;
    let _e890 = chroma;
    let _e893 = unnamed_2.B_P[83i];
    param_184 = (_e893 / 360f);
    let _e895 = fr_hue2rgb_u0028_f1_u003b((&param_184));
    col_1 = clamp((vec3(_e888) + ((_e895 - vec3(0.5f)) * _e890)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e902 = (*hp_1)[0u];
    let _e904 = (*hp_1)[1u];
    mh = min(_e902, _e904);
    let _e908 = unnamed_2.B_P[86i];
    let _e910 = mh;
    rr = ((_e908 * 0.35f) * _e910);
    let _e914 = unnamed_2.B_P[88i];
    rough = _e914;
    let _e915 = p_11;
    param_185 = _e915;
    let _e916 = (*hp_1);
    param_186 = _e916;
    let _e917 = rr;
    param_187 = _e917;
    let _e918 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_185), (&param_186), (&param_187));
    sd = _e918;
    let _e919 = aa;
    param_188 = -(_e919);
    let _e921 = aa;
    param_189 = _e921;
    let _e922 = sd;
    param_190 = _e922;
    let _e923 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_188), (&param_189), (&param_190));
    cov = (1f - _e923);
    let _e925 = col_1;
    fc = _e925;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e926 = p_11;
    let _e927 = (*T);
    param_191 = (_e926 + vec2<f32>(0f, (_e927 * 0.1f)));
    let _e931 = (*hp_1);
    param_192 = _e931;
    let _e932 = rr;
    param_193 = _e932;
    let _e933 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_191), (&param_192), (&param_193));
    sdS = _e933;
    let _e936 = unnamed_2.B_P[87i];
    let _e938 = sdS;
    let _e941 = (*T);
    shadow = ((_e936 * 0.6f) * exp((-(max(_e938, 0f)) / max((_e941 * 0.28f), 1f))));
    let _e947 = (*st_1);
    if (_e947 == 1i) {
        let _e949 = shadow;
        let _e951 = fc;
        fc = (_e951 * (1f - _e949));
    } else {
        let _e953 = (*st_1);
        if (_e953 == 2i) {
            let _e955 = (*T);
            tt_3 = (_e955 * 0.85f);
            let _e957 = sd;
            let _e960 = tt_3;
            let _e967 = fc;
            fc = (_e967 * (1f - (0.22f * exp((-(max(_e957, 0f)) / max((_e960 * 0.018f), 1f))))));
            let _e969 = shadow;
            let _e971 = fc;
            fc = (_e971 * (1f - _e969));
        } else {
            let _e973 = (*st_1);
            if (_e973 == 3i) {
                let _e975 = (*T);
                tt_4 = (_e975 * 1.7f);
                let _e977 = p_11;
                let _e979 = (*hp_1);
                qq = (abs(_e977) - _e979);
                let _e982 = qq[0u];
                let _e984 = qq[1u];
                if (_e982 > _e984) {
                    let _e987 = p_11[0u];
                    local_9 = vec2<f32>(sign(_e987), 0f);
                } else {
                    let _e991 = p_11[1u];
                    local_9 = vec2<f32>(0f, sign(_e991));
                }
                let _e994 = local_9;
                nrm = _e994;
                let _e995 = nrm;
                shade = dot(_e995, vec2<f32>(-0.7071f, 0.7071f));
                let _e997 = tt_4;
                bw_1 = (_e997 * 0.085f);
                let _e999 = bw_1;
                let _e1000 = aa;
                let _e1002 = bw_1;
                let _e1003 = aa;
                param_194 = (_e999 - _e1000);
                param_195 = (_e1002 + _e1003);
                let _e1005 = sd;
                param_196 = _e1005;
                let _e1006 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_194), (&param_195), (&param_196));
                let _e1008 = sd;
                ring = ((1f - _e1006) * step(0f, _e1008));
                let _e1011 = fc;
                let _e1012 = shade;
                let _e1016 = shade;
                lit = clamp(((_e1011 * (1f + (0.16f * _e1012))) + vec3((0.04f * _e1016))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1021 = fc;
                let _e1022 = lit;
                let _e1023 = ring;
                fc = mix(_e1021, _e1022, vec3(_e1023));
                let _e1026 = sd;
                let _e1029 = tt_4;
                let _e1036 = fc;
                fc = (_e1036 * (1f - (0.28f * exp((-(max(_e1026, 0f)) / max((_e1029 * 0.01f), 0.9f))))));
                let _e1038 = shadow;
                let _e1041 = fc;
                fc = (_e1041 * (1f - (_e1038 * 0.8f)));
            } else {
                let _e1043 = (*st_1);
                if (_e1043 == 4i) {
                    let _e1045 = mh;
                    let _e1049 = unnamed_2.B_P[86i];
                    let _e1051 = mh;
                    r4_ = ((0.018f * _e1045) + ((_e1049 * 0.3f) * _e1051));
                    let _e1054 = p_11;
                    param_197 = _e1054;
                    let _e1055 = (*hp_1);
                    param_198 = _e1055;
                    let _e1056 = r4_;
                    param_199 = _e1056;
                    let _e1057 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_197), (&param_198), (&param_199));
                    sd = _e1057;
                    let _e1058 = aa;
                    param_200 = -(_e1058);
                    let _e1060 = aa;
                    param_201 = _e1060;
                    let _e1061 = sd;
                    param_202 = _e1061;
                    let _e1062 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_200), (&param_201), (&param_202));
                    cov = (1f - _e1062);
                    let _e1064 = p_11;
                    let _e1065 = (*T);
                    param_203 = (_e1064 + vec2<f32>(0f, (_e1065 * 0.1f)));
                    let _e1069 = (*hp_1);
                    param_204 = _e1069;
                    let _e1070 = r4_;
                    param_205 = _e1070;
                    let _e1071 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_203), (&param_204), (&param_205));
                    sdS = _e1071;
                    let _e1072 = sd;
                    let _e1075 = (*T);
                    let _e1082 = fc;
                    fc = (_e1082 * (1f - (0.2f * exp((-(max(_e1072, 0f)) / max((_e1075 * 0.02f), 1f))))));
                    let _e1086 = unnamed_2.B_P[87i];
                    let _e1088 = sdS;
                    let _e1091 = (*T);
                    let _e1098 = fc;
                    fc = (_e1098 * (1f - ((_e1086 * 0.6f) * exp((-(max(_e1088, 0f)) / max((_e1091 * 0.28f), 1f))))));
                } else {
                    let _e1100 = (*st_1);
                    if (_e1100 == 5i) {
                        let _e1102 = rr;
                        let _e1104 = p_11;
                        param_206 = _e1104;
                        let _e1105 = (*hp_1);
                        param_207 = _e1105;
                        param_208 = (_e1102 * 0.5f);
                        let _e1106 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_206), (&param_207), (&param_208));
                        sd = _e1106;
                        let _e1107 = aa;
                        param_209 = -(_e1107);
                        let _e1109 = aa;
                        param_210 = _e1109;
                        let _e1110 = sd;
                        param_211 = _e1110;
                        let _e1111 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_209), (&param_210), (&param_211));
                        cov = (1f - _e1111);
                        let _e1113 = p_11;
                        let _e1114 = (*T);
                        let _e1116 = (*T);
                        param_212 = (_e1113 + vec2<f32>((_e1114 * 0.04f), (_e1116 * 0.1f)));
                        let _e1120 = (*hp_1);
                        param_213 = _e1120;
                        param_214 = 0f;
                        let _e1121 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        sdW = _e1121;
                        let _e1124 = unnamed_2.B_P[87i];
                        let _e1127 = sdW;
                        let _e1130 = (*T);
                        sh2_ = ((max(_e1124, 0.35f) * 0.6f) * exp((-(max(_e1127, 0f)) / max((_e1130 * 0.3f), 1f))));
                        let _e1136 = col_1;
                        let _e1137 = sh2_;
                        fc = (_e1136 * (1f - _e1137));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_8 = 0i;
                        loop {
                            let _e1140 = i_8;
                            if (_e1140 < 2i) {
                                let _e1142 = i_8;
                                sx = select(1f, -1f, (_e1142 == 0i));
                                let _e1145 = i_8;
                                a_12 = select(-0.7854f, 0.7854f, (_e1145 == 0i));
                                let _e1148 = p_11;
                                let _e1149 = (*hp_1);
                                let _e1150 = sx;
                                let _e1154 = sx;
                                let _e1156 = (*T);
                                let _e1159 = (*T);
                                v_7 = ((_e1148 - (_e1149 * vec2<f32>(_e1150, 1f))) - vec2<f32>(((-(_e1154) * _e1156) * 0.1f), (-(_e1159) * 0.1f)));
                                let _e1164 = a_12;
                                let _e1167 = v_7[0u];
                                let _e1169 = a_12;
                                let _e1172 = v_7[1u];
                                let _e1175 = a_12;
                                let _e1179 = v_7[0u];
                                let _e1181 = a_12;
                                let _e1184 = v_7[1u];
                                q_6 = vec2<f32>(((cos(_e1164) * _e1167) + (sin(_e1169) * _e1172)), ((-(sin(_e1175)) * _e1179) + (cos(_e1181) * _e1184)));
                                let _e1188 = (*T);
                                tw_2 = (_e1188 * 1.9f);
                                let _e1190 = (*T);
                                th = (_e1190 * 0.68f);
                                let _e1193 = q_6[1u];
                                let _e1194 = th;
                                zig = (abs((fract((_e1193 / (_e1194 * 0.16f))) - 0.5f)) * 2f);
                                let _e1201 = tw_2;
                                let _e1203 = zig;
                                let _e1204 = th;
                                ex = ((_e1201 * 0.5f) - ((_e1203 * _e1204) * 0.1f));
                                let _e1208 = aa;
                                let _e1211 = q_6[0u];
                                let _e1213 = ex;
                                let _e1216 = q_6[1u];
                                let _e1218 = th;
                                param_215 = -(_e1208);
                                let _e1222 = aa;
                                param_216 = _e1222;
                                param_217 = max((abs(_e1211) - _e1213), (abs(_e1216) - (_e1218 * 0.5f)));
                                let _e1223 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_215), (&param_216), (&param_217));
                                inT = (1f - _e1223);
                                let _e1225 = seed_3;
                                param_218 = _e1225;
                                param_219 = 1f;
                                let _e1226 = frHv_u0028_f1_u003b_f1_u003b((&param_218), (&param_219));
                                let _e1227 = i_8;
                                hh = fract((_e1226 + (f32(_e1227) * 0.37f)));
                                let _e1232 = hh;
                                param_220 = _e1232;
                                let _e1233 = fr_hue2rgb_u0028_f1_u003b((&param_220));
                                tc_2 = mix(_e1233, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1236 = q_6[0u];
                                let _e1237 = (*T);
                                let _e1241 = q_6[1u];
                                let _e1242 = (*T);
                                let _e1246 = seed_3;
                                param_221 = (vec2<f32>((_e1236 / (_e1237 * 0.03f)), (_e1241 / (_e1242 * 0.6f))) + vec2(_e1246));
                                let _e1249 = frN_u0028_vf2_u003b((&param_221));
                                let _e1252 = tc_2;
                                tc_2 = (_e1252 * (0.94f + (0.06f * _e1249)));
                                let _e1254 = th;
                                let _e1257 = q_6[1u];
                                param_222 = 0f;
                                param_223 = (_e1254 * 0.5f);
                                param_224 = abs(_e1257);
                                let _e1259 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_222), (&param_223), (&param_224));
                                let _e1262 = tc_2;
                                tc_2 = (_e1262 + vec3((0.05f * (1f - _e1259))));
                                let _e1265 = inT;
                                let _e1267 = tA;
                                param_225 = _e1267;
                                let _e1268 = tC;
                                param_226 = _e1268;
                                param_227 = (_e1265 * 0.8f);
                                let _e1269 = tc_2;
                                param_228 = _e1269;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_225), (&param_226), (&param_227), (&param_228));
                                let _e1270 = param_225;
                                tA = _e1270;
                                let _e1271 = param_226;
                                tC = _e1271;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1272 = i_8;
                                i_8 = (_e1272 + 1i);
                            }
                        }
                        let _e1274 = fc;
                        let _e1275 = tC;
                        let _e1276 = tA;
                        fc = mix(_e1274, _e1275, vec3(_e1276));
                        let _e1279 = tA;
                        innerA = _e1279;
                        let _e1280 = tC;
                        innerC = _e1280;
                    } else {
                        let _e1281 = (*st_1);
                        if (_e1281 == 6i) {
                            let _e1283 = seed_3;
                            param_229 = _e1283;
                            param_230 = 1f;
                            let _e1284 = frHv_u0028_f1_u003b_f1_u003b((&param_229), (&param_230));
                            v0_ = _e1284;
                            let _e1285 = seed_3;
                            param_231 = _e1285;
                            param_232 = 2f;
                            let _e1286 = frHv_u0028_f1_u003b_f1_u003b((&param_231), (&param_232));
                            v1_ = _e1286;
                            let _e1287 = seed_3;
                            param_233 = _e1287;
                            param_234 = 3f;
                            let _e1288 = frHv_u0028_f1_u003b_f1_u003b((&param_233), (&param_234));
                            v2_ = _e1288;
                            let _e1289 = seed_3;
                            param_235 = _e1289;
                            param_236 = 4f;
                            let _e1290 = frHv_u0028_f1_u003b_f1_u003b((&param_235), (&param_236));
                            v3_ = _e1290;
                            let _e1291 = seed_3;
                            param_237 = _e1291;
                            param_238 = 5f;
                            let _e1292 = frHv_u0028_f1_u003b_f1_u003b((&param_237), (&param_238));
                            v4_ = _e1292;
                            let _e1293 = (*T);
                            let _e1294 = v0_;
                            let _e1299 = unnamed_2.B_P[81i];
                            bk = ((_e1293 * mix(0.45f, 0.95f, _e1294)) * ((0.7f + ((0.6f * _e1299) * 0f)) + 0f));
                            let _e1305 = v3_;
                            let _e1308 = mh;
                            let _e1312 = unnamed_2.B_P[86i];
                            let _e1314 = mh;
                            rP = (((0.004f + (0.03f * _e1305)) * _e1308) + ((_e1312 * 0.3f) * _e1314));
                            let _e1317 = p_11;
                            let _e1318 = (*T);
                            let _e1322 = seed_3;
                            param_239 = ((_e1317 / vec2((_e1318 * 0.7f))) + vec2(_e1322));
                            let _e1325 = frFbm_u0028_vf2_u003b((&param_239));
                            let _e1327 = p_11;
                            let _e1328 = (*T);
                            let _e1332 = seed_3;
                            param_240 = ((_e1327 / vec2((_e1328 * 0.1f))) + vec2(_e1332));
                            let _e1335 = frN_u0028_vf2_u003b((&param_240));
                            nP = ((_e1325 * 0.65f) + (_e1335 * 0.35f));
                            let _e1338 = p_11;
                            param_241 = _e1338;
                            let _e1339 = (*hp_1);
                            param_242 = _e1339;
                            let _e1340 = rP;
                            param_243 = _e1340;
                            let _e1341 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_241), (&param_242), (&param_243));
                            let _e1342 = nP;
                            let _e1343 = (*T);
                            let _e1346 = rough;
                            sdP = (_e1341 + (((_e1342 * _e1343) * 0.05f) * (0.4f + (_e1346 * 1.5f))));
                            let _e1351 = aa;
                            param_244 = -(_e1351);
                            let _e1353 = aa;
                            param_245 = _e1353;
                            let _e1354 = sdP;
                            param_246 = _e1354;
                            let _e1355 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_244), (&param_245), (&param_246));
                            cov = (1f - _e1355);
                            let _e1357 = p_11;
                            let _e1358 = (*T);
                            let _e1359 = v1_;
                            let _e1364 = seed_3;
                            param_247 = (((_e1357 / vec2((_e1358 * mix(1.2f, 3f, _e1359)))) + vec2((_e1364 * 1.1f))) + vec2(3f));
                            let _e1370 = frFbm_u0028_vf2_u003b((&param_247));
                            let _e1372 = bk;
                            let _e1374 = v2_;
                            let _e1377 = rough;
                            wv = ((((_e1370 - 0.5f) * _e1372) * mix(0.5f, 1.3f, _e1374)) * (0.5f + _e1377));
                            let _e1380 = bk;
                            let _e1381 = v4_;
                            let _e1384 = rP;
                            rO = ((_e1380 * mix(0.8f, 2.4f, _e1381)) + _e1384);
                            let _e1386 = (*hp_1);
                            let _e1387 = bk;
                            let _e1390 = p_11;
                            param_248 = _e1390;
                            param_249 = (_e1386 + vec2(_e1387));
                            let _e1391 = rO;
                            param_250 = _e1391;
                            let _e1392 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_248), (&param_249), (&param_250));
                            let _e1393 = wv;
                            let _e1395 = p_11;
                            let _e1396 = (*T);
                            let _e1400 = seed_3;
                            param_251 = (((_e1395 / vec2((_e1396 * 0.06f))) + vec2(_e1400)) + vec2(9f));
                            let _e1405 = frN_u0028_vf2_u003b((&param_251));
                            let _e1407 = (*T);
                            let _e1410 = rough;
                            sdB = ((_e1392 - _e1393) + ((((_e1405 - 0.5f) * _e1407) * 0.05f) * (0.3f + _e1410)));
                            let _e1414 = aa;
                            param_252 = -(_e1414);
                            let _e1416 = aa;
                            param_253 = _e1416;
                            let _e1417 = sdB;
                            param_254 = _e1417;
                            let _e1418 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_252), (&param_253), (&param_254));
                            blk = (1f - _e1418);
                            let _e1420 = (*T);
                            cell_4 = max((_e1420 * 0.07f), 1.5f);
                            let _e1423 = (*dO_1);
                            let _e1424 = cell_4;
                            cp = floor((_e1423 / vec2(_e1424)));
                            let _e1428 = cp;
                            let _e1429 = seed_3;
                            param_255 = (_e1428 + vec2((_e1429 * 0.37f)));
                            let _e1433 = fr_hash12_u0028_vf2_u003b((&param_255));
                            sp_2 = _e1433;
                            let _e1434 = sdB;
                            let _e1437 = (*T);
                            nearB = exp((-(max(_e1434, 0f)) / (_e1437 * 0.22f)));
                            let _e1441 = rough;
                            param_256 = (0.82f - (0.2f * _e1441));
                            param_257 = 0.97f;
                            let _e1444 = sp_2;
                            param_258 = _e1444;
                            let _e1445 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_256), (&param_257), (&param_258));
                            let _e1446 = nearB;
                            let _e1448 = sdB;
                            dotR = ((_e1445 * _e1446) * step(0f, _e1448));
                            let _e1451 = (*dO_1);
                            let _e1452 = cell_4;
                            cf = (fract((_e1451 / vec2(_e1452))) - vec2(0.5f));
                            let _e1458 = dotR;
                            let _e1459 = cf;
                            let _e1461 = cp;
                            param_259 = (_e1461 + vec2(7f));
                            let _e1464 = fr_hash12_u0028_vf2_u003b((&param_259));
                            param_260 = 0.25f;
                            param_261 = 0.5f;
                            param_262 = (length(_e1459) / (0.5f + (0.4f * _e1464)));
                            let _e1468 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_260), (&param_261), (&param_262));
                            spl = (_e1458 * (1f - _e1468));
                            let _e1471 = blk;
                            let _e1472 = spl;
                            blk = max(_e1471, _e1472);
                            let _e1474 = col_1;
                            paper = _e1474;
                            let _e1475 = paper;
                            let _e1476 = shadow;
                            let _e1480 = blk;
                            fc = mix((_e1475 * (1f - (_e1476 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1480));
                            let _e1483 = sdP;
                            let _e1487 = (*T);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1483), 0f)) / max((_e1487 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1494 = (*st_1);
                            if (_e1494 == 7i) {
                                let _e1496 = seed_3;
                                param_263 = _e1496;
                                param_264 = 1f;
                                let _e1497 = frHv_u0028_f1_u003b_f1_u003b((&param_263), (&param_264));
                                v0_1 = _e1497;
                                let _e1498 = seed_3;
                                param_265 = _e1498;
                                param_266 = 2f;
                                let _e1499 = frHv_u0028_f1_u003b_f1_u003b((&param_265), (&param_266));
                                v1_1 = _e1499;
                                let _e1500 = seed_3;
                                param_267 = _e1500;
                                param_268 = 3f;
                                let _e1501 = frHv_u0028_f1_u003b_f1_u003b((&param_267), (&param_268));
                                v2_1 = _e1501;
                                let _e1502 = seed_3;
                                param_269 = _e1502;
                                param_270 = 4f;
                                let _e1503 = frHv_u0028_f1_u003b_f1_u003b((&param_269), (&param_270));
                                v3_1 = _e1503;
                                let _e1504 = seed_3;
                                param_271 = _e1504;
                                param_272 = 5f;
                                let _e1505 = frHv_u0028_f1_u003b_f1_u003b((&param_271), (&param_272));
                                v4_1 = _e1505;
                                let _e1506 = v2_1;
                                if (_e1506 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1508 = v2_1;
                                    if (_e1508 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1510 = v2_1;
                                        local_11 = select(3i, 2i, (_e1510 < 0.78f));
                                    }
                                    let _e1513 = local_11;
                                    local_10 = _e1513;
                                }
                                let _e1514 = local_10;
                                tm = _e1514;
                                let _e1515 = (*T);
                                let _e1516 = v0_1;
                                bk_1 = (_e1515 * mix(0.45f, 0.85f, _e1516));
                                let _e1519 = bk_1;
                                let _e1520 = tm;
                                if (_e1520 == 0i) {
                                    let _e1522 = (*T);
                                    let _e1524 = v1_1;
                                    local_12 = ((_e1522 * 0.15f) * _e1524);
                                } else {
                                    let _e1526 = (*T);
                                    let _e1527 = v1_1;
                                    local_12 = (_e1526 * mix(0.62f, 0.95f, _e1527));
                                }
                                let _e1530 = local_12;
                                bkB = (_e1519 + _e1530);
                                let _e1532 = v3_1;
                                let _e1535 = mh;
                                let _e1539 = unnamed_2.B_P[86i];
                                let _e1541 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1532)) * _e1535) + ((_e1539 * 0.3f) * _e1541));
                                let _e1544 = p_11;
                                param_273 = _e1544;
                                let _e1545 = (*hp_1);
                                param_274 = _e1545;
                                let _e1546 = rP_1;
                                param_275 = _e1546;
                                let _e1547 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                                sdPh = _e1547;
                                let _e1548 = p_11;
                                let _e1549 = (*T);
                                let _e1553 = seed_3;
                                param_276 = ((_e1548 / vec2((_e1549 * 0.5f))) + vec2(_e1553));
                                let _e1556 = frFbm_u0028_vf2_u003b((&param_276));
                                let _e1558 = p_11;
                                let _e1559 = (*T);
                                let _e1563 = seed_3;
                                param_277 = ((_e1558 / vec2((_e1559 * 0.08f))) + vec2(_e1563));
                                let _e1566 = frN_u0028_vf2_u003b((&param_277));
                                nP_1 = ((_e1556 * 0.7f) + (_e1566 * 0.3f));
                                let _e1569 = sdPh;
                                let _e1570 = nP_1;
                                let _e1571 = (*T);
                                let _e1574 = rough;
                                sdP_1 = (_e1569 + (((_e1570 * _e1571) * 0.07f) * (0.3f + (_e1574 * 1.4f))));
                                let _e1579 = aa;
                                param_278 = -(_e1579);
                                let _e1581 = aa;
                                param_279 = _e1581;
                                let _e1582 = sdP_1;
                                param_280 = _e1582;
                                let _e1583 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_278), (&param_279), (&param_280));
                                cov = (1f - _e1583);
                                let _e1585 = (*hp_1);
                                let _e1586 = bk_1;
                                let _e1587 = bk_1;
                                let _e1588 = bkB;
                                hpB = (_e1585 + vec2<f32>(_e1586, ((_e1587 + _e1588) * 0.5f)));
                                let _e1593 = bk_1;
                                let _e1594 = bkB;
                                cB = vec2<f32>(0f, ((_e1593 - _e1594) * 0.5f));
                                let _e1598 = p_11;
                                let _e1599 = cB;
                                let _e1601 = bk_1;
                                let _e1602 = v3_1;
                                param_281 = (_e1598 - _e1599);
                                let _e1605 = hpB;
                                param_282 = _e1605;
                                param_283 = (_e1601 * mix(0.5f, 1.8f, _e1602));
                                let _e1606 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_281), (&param_282), (&param_283));
                                sdB_1 = _e1606;
                                let _e1607 = p_11;
                                let _e1608 = (*T);
                                let _e1612 = seed_3;
                                param_284 = (((_e1607 / vec2((_e1608 * 0.9f))) + vec2((_e1612 * 1.3f))) + vec2(5f));
                                let _e1618 = frFbm_u0028_vf2_u003b((&param_284));
                                let _e1620 = (*T);
                                let _e1623 = rough;
                                let _e1626 = p_11;
                                let _e1627 = (*T);
                                let _e1631 = seed_3;
                                param_285 = (((_e1626 / vec2((_e1627 * 0.12f))) + vec2(_e1631)) + vec2(11f));
                                let _e1636 = frN_u0028_vf2_u003b((&param_285));
                                let _e1638 = (*T);
                                let _e1642 = sdB_1;
                                sdB_1 = (_e1642 + (((((_e1618 - 0.5f) * _e1620) * 0.22f) * (0.3f + _e1623)) + (((_e1636 - 0.5f) * _e1638) * 0.05f)));
                                let _e1644 = aa;
                                param_286 = -(_e1644);
                                let _e1646 = aa;
                                param_287 = _e1646;
                                let _e1647 = sdB_1;
                                param_288 = _e1647;
                                let _e1648 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_286), (&param_287), (&param_288));
                                blk_1 = (1f - _e1648);
                                let _e1650 = v4_1;
                                let _e1652 = p_11;
                                let _e1653 = (*T);
                                let _e1657 = seed_3;
                                param_289 = ((_e1652 / vec2((_e1653 * 0.3f))) + vec2((_e1657 * 2f)));
                                let _e1661 = frN_u0028_vf2_u003b((&param_289));
                                param_290 = mix(0.95f, 0.72f, _e1650);
                                param_291 = 0.94f;
                                param_292 = _e1661;
                                let _e1662 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_290), (&param_291), (&param_292));
                                let _e1663 = (*T);
                                param_293 = (-(_e1663) * 0.25f);
                                param_294 = 0f;
                                let _e1666 = sdB_1;
                                param_295 = _e1666;
                                let _e1667 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_293), (&param_294), (&param_295));
                                nib = (_e1662 * _e1667);
                                let _e1669 = nib;
                                let _e1671 = blk_1;
                                blk_1 = (_e1671 * (1f - _e1669));
                                let _e1673 = col_1;
                                let _e1674 = shadow;
                                let _e1678 = blk_1;
                                fc = mix((_e1673 * (1f - (_e1674 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1678));
                                let _e1681 = seed_3;
                                param_296 = _e1681;
                                param_297 = 6f;
                                let _e1682 = frHv_u0028_f1_u003b_f1_u003b((&param_296), (&param_297));
                                mir = (_e1682 > 0.5f);
                                let _e1684 = mir;
                                if _e1684 {
                                    let _e1686 = (*hp_1)[0u];
                                    let _e1689 = p_11[0u];
                                    local_13 = ((_e1686 * 0.94f) - _e1689);
                                } else {
                                    let _e1692 = p_11[0u];
                                    let _e1694 = (*hp_1)[0u];
                                    local_13 = (_e1692 + (_e1694 * 0.94f));
                                }
                                let _e1697 = local_13;
                                run = _e1697;
                                txt = 0f;
                                let _e1698 = tm;
                                if (_e1698 == 3i) {
                                    let _e1700 = bkB;
                                    h_6 = (_e1700 * 0.16f);
                                    let _e1702 = run;
                                    let _e1704 = p_11[1u];
                                    let _e1706 = (*hp_1)[1u];
                                    let _e1707 = bkB;
                                    param_298 = 0i;
                                    param_299 = vec2<f32>(_e1702, (_e1704 + (_e1706 + (_e1707 * 0.36f))));
                                    let _e1712 = h_6;
                                    param_300 = _e1712;
                                    let _e1713 = (*txtW);
                                    param_301 = _e1713;
                                    let _e1714 = (*zoom_2);
                                    param_302 = _e1714;
                                    let _e1715 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_298), (&param_299), (&param_300), (&param_301), (&param_302));
                                    t0_ = _e1715;
                                    let _e1716 = run;
                                    let _e1718 = p_11[1u];
                                    let _e1720 = (*hp_1)[1u];
                                    let _e1721 = bkB;
                                    param_303 = 2i;
                                    param_304 = vec2<f32>(_e1716, (_e1718 + (_e1720 + (_e1721 * 0.7f))));
                                    let _e1726 = h_6;
                                    param_305 = _e1726;
                                    let _e1727 = (*txtW);
                                    param_306 = _e1727;
                                    let _e1728 = (*zoom_2);
                                    param_307 = _e1728;
                                    let _e1729 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_303), (&param_304), (&param_305), (&param_306), (&param_307));
                                    t2_ = _e1729;
                                    let _e1730 = t0_;
                                    let _e1731 = t2_;
                                    txt = max(_e1730, _e1731);
                                } else {
                                    let _e1733 = tm;
                                    if (_e1733 == 1i) {
                                        let _e1735 = run;
                                        let _e1737 = p_11[1u];
                                        let _e1739 = (*hp_1)[1u];
                                        let _e1740 = bkB;
                                        let _e1745 = bkB;
                                        param_308 = 0i;
                                        param_309 = vec2<f32>(_e1735, (_e1737 + (_e1739 + (_e1740 * 0.62f))));
                                        param_310 = (_e1745 * 0.24f);
                                        let _e1747 = (*txtW);
                                        param_311 = _e1747;
                                        let _e1748 = (*zoom_2);
                                        param_312 = _e1748;
                                        let _e1749 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_308), (&param_309), (&param_310), (&param_311), (&param_312));
                                        txt = _e1749;
                                    } else {
                                        let _e1750 = tm;
                                        if (_e1750 == 2i) {
                                            let _e1752 = run;
                                            let _e1754 = p_11[1u];
                                            let _e1756 = (*hp_1)[1u];
                                            let _e1757 = bkB;
                                            let _e1762 = bkB;
                                            param_313 = 2i;
                                            param_314 = vec2<f32>(_e1752, (_e1754 + (_e1756 + (_e1757 * 0.62f))));
                                            param_315 = (_e1762 * 0.24f);
                                            let _e1764 = (*txtW);
                                            param_316 = _e1764;
                                            let _e1765 = (*zoom_2);
                                            param_317 = _e1765;
                                            let _e1766 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_313), (&param_314), (&param_315), (&param_316), (&param_317));
                                            txt = _e1766;
                                        }
                                    }
                                }
                                let _e1767 = fc;
                                let _e1768 = (*txtC);
                                let _e1769 = txt;
                                let _e1770 = blk_1;
                                let _e1773 = p_11[0u];
                                let _e1776 = (*hp_1)[0u];
                                fc = mix(_e1767, _e1768, vec3((((_e1769 * _e1770) * step(abs(_e1773), (_e1776 * 0.97f))) * 0.9f)));
                                let _e1783 = sdP_1;
                                let _e1787 = (*T);
                                innerA = (0.55f * exp((-(max(-(_e1783), 0f)) / max((_e1787 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1793 = (*st_1);
                                if (_e1793 == 8i) {
                                    let _e1795 = seed_3;
                                    param_318 = _e1795;
                                    param_319 = 1f;
                                    let _e1796 = frHv_u0028_f1_u003b_f1_u003b((&param_318), (&param_319));
                                    r0_ = _e1796;
                                    let _e1797 = seed_3;
                                    param_320 = _e1797;
                                    param_321 = 2f;
                                    let _e1798 = frHv_u0028_f1_u003b_f1_u003b((&param_320), (&param_321));
                                    r1_ = _e1798;
                                    let _e1799 = seed_3;
                                    param_322 = _e1799;
                                    param_323 = 3f;
                                    let _e1800 = frHv_u0028_f1_u003b_f1_u003b((&param_322), (&param_323));
                                    r2_ = _e1800;
                                    let _e1801 = seed_3;
                                    param_324 = _e1801;
                                    param_325 = 4f;
                                    let _e1802 = frHv_u0028_f1_u003b_f1_u003b((&param_324), (&param_325));
                                    r3_ = _e1802;
                                    let _e1803 = seed_3;
                                    param_326 = _e1803;
                                    param_327 = 5f;
                                    let _e1804 = frHv_u0028_f1_u003b_f1_u003b((&param_326), (&param_327));
                                    r4_1 = _e1804;
                                    let _e1805 = seed_3;
                                    param_328 = _e1805;
                                    param_329 = 6f;
                                    let _e1806 = frHv_u0028_f1_u003b_f1_u003b((&param_328), (&param_329));
                                    r5_ = _e1806;
                                    let _e1807 = r0_;
                                    if (_e1807 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1809 = r0_;
                                        local_14 = select(2i, 1i, (_e1809 < 0.8f));
                                    }
                                    let _e1812 = local_14;
                                    sideMode = _e1812;
                                    let _e1813 = r1_;
                                    ci = i32(floor((_e1813 * 4f)));
                                    let _e1817 = ci;
                                    if (_e1817 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1819 = ci;
                                        if (_e1819 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1821 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1821 == 2i)));
                                        }
                                        let _e1825 = local_16;
                                        local_15 = _e1825;
                                    }
                                    let _e1826 = local_15;
                                    gc_1 = _e1826;
                                    let _e1827 = ci;
                                    if (_e1827 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1829 = ci;
                                        if (_e1829 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1831 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1831 == 2i)));
                                        }
                                        let _e1835 = local_18;
                                        local_17 = _e1835;
                                    }
                                    let _e1836 = local_17;
                                    lc = _e1836;
                                    let _e1837 = (*T);
                                    let _e1838 = r2_;
                                    bk_2 = (_e1837 * mix(0.3f, 0.75f, _e1838));
                                    let _e1841 = r3_;
                                    let _e1844 = mh;
                                    let _e1848 = unnamed_2.B_P[86i];
                                    let _e1850 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1841)) * _e1844) + ((_e1848 * 0.3f) * _e1850));
                                    let _e1853 = p_11;
                                    param_330 = _e1853;
                                    let _e1854 = (*hp_1);
                                    param_331 = _e1854;
                                    let _e1855 = rP_2;
                                    param_332 = _e1855;
                                    let _e1856 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_330), (&param_331), (&param_332));
                                    let _e1857 = p_11;
                                    let _e1858 = (*T);
                                    let _e1862 = seed_3;
                                    param_333 = ((_e1857 / vec2((_e1858 * 0.5f))) + vec2(_e1862));
                                    let _e1865 = frFbm_u0028_vf2_u003b((&param_333));
                                    let _e1866 = (*T);
                                    let _e1869 = rough;
                                    sdP_2 = (_e1856 + (((_e1865 * _e1866) * 0.03f) * (0.3f + _e1869)));
                                    let _e1873 = aa;
                                    param_334 = -(_e1873);
                                    let _e1875 = aa;
                                    param_335 = _e1875;
                                    let _e1876 = sdP_2;
                                    param_336 = _e1876;
                                    let _e1877 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_334), (&param_335), (&param_336));
                                    cov = (1f - _e1877);
                                    let _e1879 = (*hp_1);
                                    let _e1880 = bk_2;
                                    let _e1883 = rP_2;
                                    let _e1884 = bk_2;
                                    let _e1886 = p_11;
                                    param_337 = _e1886;
                                    param_338 = (_e1879 + vec2(_e1880));
                                    param_339 = (_e1883 + _e1884);
                                    let _e1887 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_337), (&param_338), (&param_339));
                                    let _e1888 = p_11;
                                    let _e1889 = (*T);
                                    let _e1893 = seed_3;
                                    param_340 = ((_e1888 / vec2((_e1889 * 0.8f))) + vec2((_e1893 * 1.3f)));
                                    let _e1897 = frFbm_u0028_vf2_u003b((&param_340));
                                    let _e1899 = (*T);
                                    let _e1902 = rough;
                                    sdB_2 = (_e1887 + ((((_e1897 - 0.5f) * _e1899) * 0.18f) * (0.3f + _e1902)));
                                    let _e1906 = aa;
                                    param_341 = -(_e1906);
                                    let _e1908 = aa;
                                    param_342 = _e1908;
                                    let _e1909 = sdB_2;
                                    param_343 = _e1909;
                                    let _e1910 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_341), (&param_342), (&param_343));
                                    blk_2 = (1f - _e1910);
                                    let _e1912 = col_1;
                                    let _e1913 = shadow;
                                    let _e1917 = blk_2;
                                    fc = mix((_e1912 * (1f - (_e1913 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1917));
                                    let _e1921 = (*hp_1)[1u];
                                    let _e1922 = r4_1;
                                    per_1 = (_e1921 * mix(0.3f, 0.6f, _e1922));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_9 = 0i;
                                    loop {
                                        let _e1925 = i_9;
                                        if (_e1925 < 2i) {
                                            let _e1927 = sideMode;
                                            let _e1928 = (_e1927 == 1i);
                                            phi_2514_ = _e1928;
                                            if !(_e1928) {
                                                let _e1930 = sideMode;
                                                let _e1932 = i_9;
                                                phi_2514_ = ((_e1930 == 0i) && (_e1932 == 0i));
                                            }
                                            let _e1936 = phi_2514_;
                                            phi_2523_ = _e1936;
                                            if !(_e1936) {
                                                let _e1938 = sideMode;
                                                let _e1940 = i_9;
                                                phi_2523_ = ((_e1938 == 2i) && (_e1940 == 1i));
                                            }
                                            let _e1944 = phi_2523_;
                                            on = _e1944;
                                            let _e1945 = on;
                                            if !(_e1945) {
                                                continue;
                                            }
                                            let _e1947 = i_9;
                                            fi_2 = f32(_e1947);
                                            let _e1949 = i_9;
                                            if (_e1949 == 0i) {
                                                let _e1952 = p_11[0u];
                                                let _e1954 = (*hp_1)[0u];
                                                local_19 = -((_e1952 + _e1954));
                                            } else {
                                                let _e1958 = p_11[0u];
                                                let _e1960 = (*hp_1)[0u];
                                                local_19 = (_e1958 - _e1960);
                                            }
                                            let _e1962 = local_19;
                                            xo = _e1962;
                                            let _e1964 = p_11[1u];
                                            let _e1966 = (*hp_1)[1u];
                                            let _e1968 = per_1;
                                            let _e1970 = seed_3;
                                            let _e1971 = fi_2;
                                            param_344 = vec2<f32>(_e1970, (1f + (_e1971 * 5f)));
                                            let _e1975 = frN_u0028_vf2_u003b((&param_344));
                                            let _e1978 = fi_2;
                                            ph = fract(((((_e1964 + _e1966) / _e1968) + (0.3f * _e1975)) + (_e1978 * 0.37f)));
                                            param_345 = 0.08f;
                                            param_346 = 0.2f;
                                            let _e1982 = ph;
                                            param_347 = _e1982;
                                            let _e1983 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_345), (&param_346), (&param_347));
                                            param_348 = 0.55f;
                                            param_349 = 0.7f;
                                            let _e1984 = ph;
                                            param_350 = _e1984;
                                            let _e1985 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_348), (&param_349), (&param_350));
                                            pat = (_e1983 * (1f - _e1985));
                                            let _e1988 = p_11;
                                            let _e1989 = (*T);
                                            let _e1994 = seed_3;
                                            let _e1997 = fi_2;
                                            param_351 = (((_e1988 / vec2(max((_e1989 * 0.15f), 1f))) + vec2(_e1994)) + vec2((_e1997 * 3f)));
                                            let _e2001 = frN_u0028_vf2_u003b((&param_351));
                                            nn = (0.65f + (0.35f * _e2001));
                                            let _e2004 = xo;
                                            let _e2005 = bk_2;
                                            let _e2010 = bk_2;
                                            let _e2015 = pat;
                                            let _e2017 = nn;
                                            g_1 = ((exp((-(abs((_e2004 + (_e2005 * 0.15f)))) / ((_e2010 * 0.9f) + 1f))) * _e2015) * _e2017);
                                            let _e2019 = gOutT;
                                            let _e2020 = g_1;
                                            let _e2021 = aa;
                                            param_352 = -(_e2021);
                                            let _e2023 = aa;
                                            param_353 = _e2023;
                                            let _e2024 = xo;
                                            param_354 = _e2024;
                                            let _e2025 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                            gOutT = max(_e2019, (_e2020 * _e2025));
                                            let _e2028 = gInT;
                                            let _e2029 = g_1;
                                            let _e2030 = aa;
                                            param_355 = -(_e2030);
                                            let _e2032 = aa;
                                            param_356 = _e2032;
                                            let _e2033 = xo;
                                            param_357 = _e2033;
                                            let _e2034 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_355), (&param_356), (&param_357));
                                            gInT = max(_e2028, ((_e2029 * (1f - _e2034)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2039 = i_9;
                                            i_9 = (_e2039 + 1i);
                                        }
                                    }
                                    let _e2041 = fc;
                                    let _e2042 = gc_1;
                                    let _e2043 = gOutT;
                                    let _e2046 = blk_2;
                                    fc = mix(_e2041, _e2042, vec3((clamp((_e2043 * 0.95f), 0f, 1f) * _e2046)));
                                    let _e2050 = sdP_2;
                                    let _e2054 = (*T);
                                    a1_ = (0.4f * exp((-(max(-(_e2050), 0f)) / max((_e2054 * 0.04f), 1f))));
                                    A_1 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2060 = A_1;
                                    param_358 = _e2060;
                                    let _e2061 = C_1;
                                    param_359 = _e2061;
                                    let _e2062 = a1_;
                                    param_360 = _e2062;
                                    param_361 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_358), (&param_359), (&param_360), (&param_361));
                                    let _e2063 = param_358;
                                    A_1 = _e2063;
                                    let _e2064 = param_359;
                                    C_1 = _e2064;
                                    let _e2065 = A_1;
                                    param_362 = _e2065;
                                    let _e2066 = C_1;
                                    param_363 = _e2066;
                                    let _e2067 = gInT;
                                    param_364 = _e2067;
                                    let _e2068 = gc_1;
                                    param_365 = _e2068;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_362), (&param_363), (&param_364), (&param_365));
                                    let _e2069 = param_362;
                                    A_1 = _e2069;
                                    let _e2070 = param_363;
                                    C_1 = _e2070;
                                    let _e2071 = r5_;
                                    if (_e2071 > 0.45f) {
                                        let _e2073 = r5_;
                                        cx = select(-1f, 1f, (_e2073 > 0.72f));
                                        let _e2076 = r5_;
                                        let _e2078 = r5_;
                                        cy = select(-1f, 1f, ((_e2076 > 0.58f) && (_e2078 < 0.86f)));
                                        let _e2082 = cx;
                                        let _e2083 = cy;
                                        let _e2085 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2082, _e2083) * _e2085);
                                        let _e2087 = p_11;
                                        let _e2088 = cc_1;
                                        let _e2091 = mh;
                                        dl_2 = max((length((_e2087 - _e2088)) / (_e2091 * 0.5f)), 0.000001f);
                                        let _e2095 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2095, 1.6f))));
                                        let _e2100 = A_1;
                                        param_366 = _e2100;
                                        let _e2101 = C_1;
                                        param_367 = _e2101;
                                        let _e2102 = lk;
                                        param_368 = _e2102;
                                        let _e2103 = lc;
                                        param_369 = _e2103;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_366), (&param_367), (&param_368), (&param_369));
                                        let _e2104 = param_366;
                                        A_1 = _e2104;
                                        let _e2105 = param_367;
                                        C_1 = _e2105;
                                    }
                                    let _e2106 = A_1;
                                    innerA = _e2106;
                                    let _e2107 = C_1;
                                    innerC = _e2107;
                                } else {
                                    let _e2108 = (*st_1);
                                    if (_e2108 == 9i) {
                                        let _e2111 = (*outSize_3)[1u];
                                        let _e2113 = (*outSize_3)[0u];
                                        pt = (_e2111 > _e2113);
                                        let _e2115 = pt;
                                        if _e2115 {
                                            let _e2116 = p_11;
                                            local_20 = _e2116.yx;
                                        } else {
                                            let _e2118 = p_11;
                                            local_20 = _e2118;
                                        }
                                        let _e2119 = local_20;
                                        pq = _e2119;
                                        let _e2120 = pt;
                                        if _e2120 {
                                            let _e2121 = (*hp_1);
                                            local_21 = _e2121.yx;
                                        } else {
                                            let _e2123 = (*hp_1);
                                            local_21 = _e2123;
                                        }
                                        let _e2124 = local_21;
                                        hq = _e2124;
                                        let _e2125 = pt;
                                        if _e2125 {
                                            let _e2126 = (*cv_1);
                                            local_22 = _e2126.yx;
                                        } else {
                                            let _e2128 = (*cv_1);
                                            local_22 = _e2128;
                                        }
                                        let _e2129 = local_22;
                                        Cq = (_e2129 * 0.5f);
                                        let _e2131 = seed_3;
                                        param_370 = _e2131;
                                        param_371 = 1f;
                                        let _e2132 = frHv_u0028_f1_u003b_f1_u003b((&param_370), (&param_371));
                                        s0_ = _e2132;
                                        let _e2133 = seed_3;
                                        param_372 = _e2133;
                                        param_373 = 2f;
                                        let _e2134 = frHv_u0028_f1_u003b_f1_u003b((&param_372), (&param_373));
                                        s1_ = _e2134;
                                        let _e2135 = seed_3;
                                        param_374 = _e2135;
                                        param_375 = 3f;
                                        let _e2136 = frHv_u0028_f1_u003b_f1_u003b((&param_374), (&param_375));
                                        s2_ = _e2136;
                                        let _e2137 = seed_3;
                                        param_376 = _e2137;
                                        param_377 = 4f;
                                        let _e2138 = frHv_u0028_f1_u003b_f1_u003b((&param_376), (&param_377));
                                        s3_ = _e2138;
                                        let _e2139 = seed_3;
                                        param_378 = _e2139;
                                        param_379 = 5f;
                                        let _e2140 = frHv_u0028_f1_u003b_f1_u003b((&param_378), (&param_379));
                                        s4_ = _e2140;
                                        let _e2141 = s0_;
                                        let _e2144 = mh;
                                        let _e2148 = unnamed_2.B_P[86i];
                                        let _e2150 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2141)) * _e2144) + ((_e2148 * 0.3f) * _e2150));
                                        let _e2153 = p_11;
                                        param_380 = _e2153;
                                        let _e2154 = (*hp_1);
                                        param_381 = _e2154;
                                        let _e2155 = rP_3;
                                        param_382 = _e2155;
                                        let _e2156 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_380), (&param_381), (&param_382));
                                        sd = _e2156;
                                        let _e2157 = aa;
                                        param_383 = -(_e2157);
                                        let _e2159 = aa;
                                        param_384 = _e2159;
                                        let _e2160 = sd;
                                        param_385 = _e2160;
                                        let _e2161 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_383), (&param_384), (&param_385));
                                        cov = (1f - _e2161);
                                        let _e2164 = Cq[1u];
                                        let _e2166 = hq[1u];
                                        let _e2168 = (*T);
                                        band_1 = min((_e2164 - _e2166), (_e2168 * 1.9f));
                                        let _e2171 = col_1;
                                        fc = _e2171;
                                        let _e2172 = band_1;
                                        let _e2173 = s1_;
                                        pitch = (_e2172 * mix(1f, 1.28f, _e2173));
                                        let _e2177 = pq[0u];
                                        let _e2178 = pitch;
                                        k_4 = floor(((_e2177 / _e2178) + 0.5f));
                                        let _e2183 = pq[0u];
                                        let _e2184 = k_4;
                                        let _e2185 = pitch;
                                        lx = (_e2183 - (_e2184 * _e2185));
                                        let _e2189 = pq[1u];
                                        let _e2192 = hq[1u];
                                        let _e2193 = band_1;
                                        ly = (abs(_e2189) - (_e2192 + (_e2193 * 0.42f)));
                                        let _e2197 = pitch;
                                        let _e2198 = s2_;
                                        let _e2201 = band_1;
                                        let _e2202 = s2_;
                                        holeHp = vec2<f32>((_e2197 * mix(0.24f, 0.34f, _e2198)), (_e2201 * mix(0.17f, 0.22f, _e2202)));
                                        let _e2206 = lx;
                                        let _e2207 = ly;
                                        let _e2209 = band_1;
                                        let _e2210 = s3_;
                                        param_386 = vec2<f32>(_e2206, _e2207);
                                        let _e2213 = holeHp;
                                        param_387 = _e2213;
                                        param_388 = (_e2209 * mix(0.03f, 0.12f, _e2210));
                                        let _e2214 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_386), (&param_387), (&param_388));
                                        hole = _e2214;
                                        let _e2216 = hq[1u];
                                        let _e2218 = pq[1u];
                                        inBandZ = step(_e2216, abs(_e2218));
                                        let _e2221 = fc;
                                        let _e2222 = aa;
                                        param_389 = -(_e2222);
                                        let _e2224 = aa;
                                        param_390 = _e2224;
                                        let _e2225 = hole;
                                        param_391 = _e2225;
                                        let _e2226 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_389), (&param_390), (&param_391));
                                        let _e2228 = inBandZ;
                                        fc = mix(_e2221, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2226) * _e2228)));
                                        let _e2232 = s4_;
                                        mir_1 = (_e2232 > 0.5f);
                                        let _e2234 = seed_3;
                                        param_392 = _e2234;
                                        param_393 = 6f;
                                        let _e2235 = frHv_u0028_f1_u003b_f1_u003b((&param_392), (&param_393));
                                        sw_1 = (_e2235 > 0.5f);
                                        let _e2237 = band_1;
                                        h_7 = (_e2237 * 0.15f);
                                        let _e2240 = hq[1u];
                                        let _e2241 = band_1;
                                        yl = (_e2240 + (_e2241 * 0.8f));
                                        let _e2244 = mir_1;
                                        if _e2244 {
                                            let _e2246 = hq[0u];
                                            let _e2249 = pq[0u];
                                            local_23 = ((_e2246 * 0.9f) - _e2249);
                                        } else {
                                            let _e2252 = pq[0u];
                                            let _e2254 = hq[0u];
                                            local_23 = (_e2252 + (_e2254 * 0.9f));
                                        }
                                        let _e2257 = local_23;
                                        run_1 = _e2257;
                                        let _e2258 = sw_1;
                                        let _e2260 = run_1;
                                        let _e2262 = pq[1u];
                                        let _e2264 = yl;
                                        param_394 = select(0i, 1i, _e2258);
                                        param_395 = vec2<f32>(_e2260, (abs(_e2262) - _e2264));
                                        let _e2267 = h_7;
                                        param_396 = _e2267;
                                        let _e2268 = (*txtW);
                                        param_397 = _e2268;
                                        let _e2269 = (*zoom_2);
                                        param_398 = _e2269;
                                        let _e2270 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_394), (&param_395), (&param_396), (&param_397), (&param_398));
                                        top = _e2270;
                                        let _e2271 = sw_1;
                                        let _e2273 = run_1;
                                        let _e2275 = pq[1u];
                                        let _e2277 = yl;
                                        param_399 = select(1i, 0i, _e2271);
                                        param_400 = vec2<f32>(_e2273, (abs(_e2275) - _e2277));
                                        let _e2280 = h_7;
                                        param_401 = _e2280;
                                        let _e2281 = (*txtW);
                                        param_402 = _e2281;
                                        let _e2282 = (*zoom_2);
                                        param_403 = _e2282;
                                        let _e2283 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_399), (&param_400), (&param_401), (&param_402), (&param_403));
                                        bot = _e2283;
                                        let _e2285 = pq[1u];
                                        let _e2287 = top;
                                        let _e2288 = bot;
                                        txt_1 = select(_e2288, _e2287, (_e2285 > 0f));
                                        let _e2290 = fc;
                                        let _e2291 = (*txtC);
                                        let _e2292 = txt_1;
                                        let _e2293 = inBandZ;
                                        let _e2296 = pq[0u];
                                        let _e2299 = hq[0u];
                                        fc = mix(_e2290, _e2291, vec3((((_e2292 * _e2293) * step(abs(_e2296), (_e2299 * 0.96f))) * 0.92f)));
                                        let _e2306 = sd;
                                        let _e2310 = (*T);
                                        innerA = (0.35f * exp((-(max(-(_e2306), 0f)) / max((_e2310 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2316 = shadow;
                                        let _e2318 = fc;
                                        fc = (_e2318 * (1f - _e2316));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2320 = cov;
    aOut = (1f - _e2320);
    let _e2322 = cov;
    let _e2323 = innerA;
    aIn = (_e2322 * _e2323);
    let _e2325 = aOut;
    let _e2326 = aIn;
    a_13 = (_e2325 + _e2326);
    let _e2328 = a_13;
    if (_e2328 > 0.0001f) {
        let _e2330 = fc;
        let _e2331 = aOut;
        let _e2333 = innerC;
        let _e2334 = aIn;
        let _e2337 = a_13;
        local_24 = (((_e2330 * _e2331) + (_e2333 * _e2334)) / vec3(_e2337));
    } else {
        let _e2340 = fc;
        local_24 = _e2340;
    }
    let _e2341 = local_24;
    rgb_2 = _e2341;
    let _e2342 = rgb_2;
    let _e2343 = a_13;
    return vec4<f32>(_e2342.x, _e2342.y, _e2342.z, _e2343);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_2: ptr<function, vec2<f32>>, g_2: ptr<function, FrameGeo>, outSize_4: ptr<function, vec2<f32>>, zoom_3: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_404: vec2<f32>;
    var param_405: vec2<f32>;
    var param_406: vec2<f32>;
    var param_407: f32;
    var param_408: i32;
    var param_409: vec2<f32>;
    var param_410: vec2<f32>;
    var param_411: f32;
    var param_412: vec4<f32>;
    var param_413: vec3<f32>;

    let _e488 = (*dO_2);
    param_404 = _e488;
    let _e490 = (*g_2).cen;
    param_405 = _e490;
    let _e492 = (*g_2).hp;
    param_406 = _e492;
    let _e494 = (*g_2).T;
    param_407 = _e494;
    let _e496 = (*g_2).st;
    param_408 = _e496;
    let _e497 = (*outSize_4);
    param_409 = _e497;
    let _e499 = (*g_2).cv;
    param_410 = _e499;
    let _e500 = (*zoom_3);
    param_411 = _e500;
    let _e501 = (*txtW_1);
    param_412 = _e501;
    let _e502 = (*txtC_1);
    param_413 = _e502;
    let _e503 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_404), (&param_405), (&param_406), (&param_407), (&param_408), (&param_409), (&param_410), (&param_411), (&param_412), (&param_413));
    return _e503;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_1: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_5: vec3<f32>;

    m_5 = vec3<f32>(1f, 1f, 1f);
    let _e476 = (*st_2);
    if (_e476 == 2i) {
        m_5 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e478 = (*st_2);
        if (_e478 == 3i) {
            m_5 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e480 = (*st_2);
            if (_e480 == 4i) {
                m_5 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e482 = (*st_2);
                if (_e482 == 5i) {
                    m_5 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e484 = (*st_2);
                    if (_e484 == 6i) {
                        m_5 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e486 = (*st_2);
                        if (_e486 == 7i) {
                            m_5 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e488 = (*st_2);
                            if (_e488 == 9i) {
                                let _e490 = (*pt_1);
                                m_5 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e490));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e493 = m_5;
    let _e494 = (*T_1);
    return (_e493 * _e494);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_5: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_3: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_414: i32;
    var param_415: f32;
    var param_416: bool;
    var scx: f32;
    var scy: f32;
    var local_25: f32;
    var phi_571_: bool;
    var phi_641_: bool;

    let _e484 = (*enabled);
    phi_571_ = _e484;
    if _e484 {
        let _e487 = unnamed_2.B_P[80i];
        phi_571_ = (_e487 > 0.5f);
    }
    let _e490 = phi_571_;
    g_3.on = _e490;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e497 = (*outSize_5);
    g_3.cv = _e497;
    let _e500 = g_3.on;
    if !(_e500) {
        let _e502 = g_3;
        return _e502;
    }
    let _e505 = unnamed_2.B_P[82i];
    eq = (_e505 > 0.5f);
    let _e509 = unnamed_2.B_P[80i];
    g_3.st = i32((_e509 + 0.5f));
    let _e514 = (*outSize_5)[0u];
    let _e516 = (*outSize_5)[1u];
    let _e520 = unnamed_2.B_P[81i];
    g_3.T = (min(_e514, _e516) * (0.012f + (0.2f * _e520)));
    let _e526 = (*outSize_5)[1u];
    let _e528 = (*outSize_5)[0u];
    let _e531 = g_3.st;
    param_414 = _e531;
    let _e533 = g_3.T;
    param_415 = _e533;
    param_416 = (_e526 > _e528);
    let _e534 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_414), (&param_415), (&param_416));
    mg = _e534;
    let _e535 = eq;
    if _e535 {
        let _e536 = (*canvasSize);
        g_3.cv = _e536;
        let _e539 = (*canvasSize)[0u];
        let _e540 = (_e539 < 0.5f);
        phi_641_ = _e540;
        if !(_e540) {
            let _e543 = (*canvasSize)[1u];
            phi_641_ = (_e543 < 0.5f);
        }
        let _e546 = phi_641_;
        if _e546 {
            let _e548 = (*outSize_5)[0u];
            let _e550 = mg[0u];
            let _e554 = (*outSize_5)[1u];
            let _e556 = mg[1u];
            let _e559 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e548 + (2f * _e550)), ((_e554 + _e556) + _e559)) + vec2(0.5f)));
        }
    }
    let _e567 = (*outSize_5)[0u];
    let _e569 = mg[0u];
    let _e573 = (*outSize_5)[0u];
    scx = ((_e567 - (2f * _e569)) / _e573);
    let _e576 = (*outSize_5)[1u];
    let _e578 = mg[1u];
    let _e581 = mg[2u];
    let _e584 = (*outSize_5)[1u];
    scy = (((_e576 - _e578) - _e581) / _e584);
    let _e586 = eq;
    if _e586 {
        local_25 = 1f;
    } else {
        let _e587 = scx;
        let _e588 = scy;
        local_25 = max(min(_e587, _e588), 0.05f);
    }
    let _e591 = local_25;
    g_3.sc = _e591;
    let _e594 = mg[2u];
    let _e596 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e594 - _e596) * 0.5f));
    let _e601 = (*outSize_5);
    let _e604 = g_3.sc;
    g_3.hp = ((_e601 * 0.5f) * _e604);
    let _e607 = g_3;
    return _e607;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_6: vec2<f32>;
    var fg: FrameGeo;
    var param_417: vec2<f32>;
    var param_418: vec2<f32>;
    var param_419: bool;
    var cvSize: vec2<f32>;
    var size_3: vec2<f32>;
    var dO_3: vec2<f32>;
    var dU: vec2<f32>;
    var local_26: vec2<f32>;
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp_3: vec2<f32>;
    var uv_8: vec2<f32>;
    var fuv_4: vec2<f32>;
    var frL: vec4<f32>;
    var param_420: vec2<f32>;
    var param_421: FrameGeo;
    var param_422: vec2<f32>;
    var param_423: f32;
    var param_424: vec4<f32>;
    var param_425: vec3<f32>;
    var param_426: vec4<f32>;
    var param_427: vec2<f32>;
    var param_428: vec2<f32>;
    var param_429: f32;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var fo_1: vec3<f32>;
    var local_27: vec3<f32>;
    var param_430: vec3<f32>;
    var param_431: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_432: vec4<f32>;
    var base_1: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var dv_1: vec2<f32>;
    var ak: f32;
    var ab_1: vec3<f32>;
    var o_2: vec2<f32>;
    var da: vec2<f32>;
    var db: vec2<f32>;
    var ua: vec2<f32>;
    var ub: vec2<f32>;
    var param_433: vec4<f32>;
    var param_434: vec4<f32>;
    var param_435: vec3<f32>;
    var param_436: vec2<f32>;
    var param_437: vec2<f32>;
    var param_438: vec2<f32>;
    var param_439: vec2<f32>;
    var param_440: vec4<f32>;
    var org: vec3<f32>;
    var c_15: vec3<f32>;
    var t_3: vec2<f32>;
    var bl_1: vec3<f32>;
    var param_441: vec4<f32>;
    var param_442: vec4<f32>;
    var param_443: vec4<f32>;
    var param_444: vec4<f32>;
    var lod_7: f32;
    var bl_2: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var param_445: vec3<f32>;
    var param_446: vec2<f32>;
    var param_447: vec2<f32>;
    var texLong: f32;
    var c0_: vec3<f32>;
    var bl_3: vec3<f32>;
    var param_448: vec2<f32>;
    var param_449: f32;
    var param_450: vec2<f32>;
    var param_451: f32;
    var gc_2: vec3<f32>;
    var hb_1: vec3<f32>;
    var param_452: vec2<f32>;
    var param_453: f32;
    var param_454: vec2<f32>;
    var param_455: f32;
    var d0_: vec3<f32>;
    var bd: vec3<f32>;
    var param_456: vec2<f32>;
    var param_457: f32;
    var param_458: vec2<f32>;
    var param_459: f32;
    var lbd: f32;
    var bs: vec3<f32>;
    var scr: vec3<f32>;
    var soft: vec3<f32>;
    var lunaH: f32;
    var q_7: vec2<f32>;
    var d_2: f32;
    var b0_: vec3<f32>;
    var back: vec3<f32>;
    var y0_: f32;
    var isSky: f32;
    var S: vec3<f32>;
    var ring0_: f32;
    var a0_1: f32;
    var stay: f32;
    var e_3: f32;
    var glow: vec3<f32>;
    var local_28: f32;
    var shine: f32;
    var param_460: vec3<f32>;
    var param_461: vec3<f32>;
    var param_462: vec3<f32>;
    var param_463: vec3<f32>;
    var ring_1: f32;
    var gap: f32;
    var t_4: f32;
    var low: f32;
    var a_14: f32;
    var m_6: vec3<f32>;
    var y1_: f32;
    var local_29: f32;
    var edge: f32;
    var far: f32;
    var l0_: vec3<f32>;
    var param_464: vec3<f32>;
    var g_4: vec3<f32>;
    var u_1: vec3<f32>;
    var v_8: vec3<f32>;
    var param_465: vec3<f32>;
    var param_466: vec3<f32>;
    var w_3: f32;
    var local_30: f32;
    var x_6: f32;
    var g_5: vec3<f32>;
    var l0_1: vec3<f32>;
    var param_467: vec3<f32>;
    var param_468: vec3<f32>;
    var param_469: vec3<f32>;
    var param_470: vec3<f32>;
    var param_471: vec3<f32>;
    var withLut: bool;
    var riskX: f32;
    var lin_1: vec3<f32>;
    var param_472: vec3<f32>;
    var param_473: vec3<f32>;
    var param_474: vec2<f32>;
    var param_475: vec2<f32>;
    var param_476: vec2<f32>;
    var risk: f32;
    var param_477: vec3<f32>;
    var param_478: f32;
    var param_479: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_480: vec3<f32>;
    var param_481: vec3<f32>;
    var param_482: vec3<f32>;
    var param_483: vec3<f32>;
    var param_484: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_485: vec3<f32>;
    var param_486: vec3<f32>;
    var param_487: vec3<f32>;
    var param_488: vec3<f32>;
    var param_489: vec3<bool>;
    var w_4: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_490: vec3<f32>;
    var param_491: f32;
    var g0_: f32;
    var satM: f32;
    var k_5: f32;
    var dk_1: f32;
    var param_492: vec3<f32>;
    var param_493: vec3<f32>;
    var param_494: vec2<f32>;
    var param_495: f32;
    var param_496: vec2<f32>;
    var param_497: f32;
    var param_498: f32;
    var param_499: f32;
    var hsv: vec3<f32>;
    var param_500: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
    var param_501: f32;
    var param_502: f32;
    var param_503: f32;
    var param_504: f32;
    var param_505: f32;
    var param_506: f32;
    var param_507: f32;
    var param_508: f32;
    var param_509: f32;
    var param_510: f32;
    var param_511: f32;
    var param_512: f32;
    var param_513: f32;
    var param_514: f32;
    var param_515: f32;
    var param_516: f32;
    var param_517: f32;
    var param_518: f32;
    var param_519: f32;
    var param_520: f32;
    var param_521: f32;
    var param_522: f32;
    var param_523: f32;
    var param_524: f32;
    var param_525: f32;
    var param_526: f32;
    var param_527: f32;
    var param_528: f32;
    var param_529: f32;
    var param_530: f32;
    var param_531: f32;
    var param_532: f32;
    var param_533: f32;
    var param_534: f32;
    var param_535: f32;
    var param_536: f32;
    var param_537: f32;
    var param_538: f32;
    var param_539: f32;
    var param_540: f32;
    var param_541: vec3<f32>;
    var q_8: vec3<f32>;
    var lc_1: vec3<f32>;
    var o_3: vec3<f32>;
    var yo: f32;
    var cc_3: vec3<f32>;
    var co: vec3<f32>;
    var n_2: f32;
    var u_2: vec3<f32>;
    var pf: f32;
    var po: f32;
    var l2_: vec3<f32>;
    var param_542: vec3<f32>;
    var param_543: vec3<f32>;
    var param_544: vec2<f32>;
    var param_545: vec2<f32>;
    var param_546: vec2<f32>;
    var param_547: vec3<f32>;
    var param_548: f32;
    var param_549: vec3<f32>;
    var param_550: vec3<f32>;
    var param_551: f32;
    var param_552: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_553: f32;
    var hc3_: vec3<f32>;
    var param_554: f32;
    var mc3_: vec3<f32>;
    var param_555: f32;
    var ct: vec3<f32>;
    var lo_1: f32;
    var lc_2: f32;
    var cn3_: vec3<f32>;
    var co_1: f32;
    var cn: f32;
    var lq_1: f32;
    var budget: f32;
    var allow: f32;
    var xq: f32;
    var yq: f32;
    var local_31: f32;
    var q_9: vec3<f32>;
    var param_556: f32;
    var param_557: i32;
    var param_558: f32;
    var param_559: i32;
    var param_560: f32;
    var r_5: f32;
    var dq: vec2<f32>;
    var D: vec4<f32>;
    var w1_2: f32;
    var w2_: f32;
    var lt: f32;
    var dkk: f32;
    var co_2: vec3<f32>;
    var cf_1: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum_1: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_561: vec2<f32>;
    var param_562: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_563: f32;
    var param_564: f32;
    var param_565: f32;
    var param_566: f32;
    var ampL: f32;
    var param_567: f32;
    var param_568: f32;
    var param_569: f32;
    var param_570: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_571: vec2<f32>;
    var param_572: f32;
    var gmode: f32;
    var local_32: f32;
    var colAmt: f32;
    var amul: f32;
    var local_33: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_6631_: bool;
    var phi_6799_: bool;
    var phi_6805_: bool;
    var phi_6811_: bool;
    var phi_6827_: bool;
    var phi_6837_: bool;
    var phi_6847_: bool;
    var phi_6857_: bool;
    var phi_7303_: bool;
    var phi_7878_: bool;
    var phi_8892_: bool;
    var phi_8899_: bool;

    let _e799 = gl_GlobalInvocationID_1;
    let _e802 = unnamed.TILE;
    gid = (_e799.xy + _e802.xy);
    let _e807 = unnamed_5.B_X.outW;
    let _e810 = unnamed_5.B_X.outH;
    outSize_6 = vec2<f32>(_e807, _e810);
    let _e814 = unnamed_5.B_X.canvasW;
    let _e817 = unnamed_5.B_X.canvasH;
    let _e821 = unnamed_5.B_X.frOn;
    let _e823 = outSize_6;
    param_417 = _e823;
    param_418 = vec2<f32>(_e814, _e817);
    param_419 = (_e821 > 0.5f);
    let _e824 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_417), (&param_418), (&param_419));
    fg = _e824;
    let _e826 = fg.cv;
    cvSize = _e826;
    let _e828 = gid[0u];
    let _e831 = cvSize[0u];
    let _e832 = (f32(_e828) >= _e831);
    phi_6631_ = _e832;
    if !(_e832) {
        let _e835 = gid[1u];
        let _e838 = cvSize[1u];
        phi_6631_ = (f32(_e835) >= _e838);
    }
    let _e841 = phi_6631_;
    if _e841 {
        return;
    }
    let _e842 = textureDimensions(T_src, 0i);
    let _e847 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e842).x)), f32(bitcast<u32>(vec2<i32>(_e847).y)));
    let _e854 = gid[0u];
    let _e858 = cvSize[0u];
    let _e862 = cvSize[1u];
    let _e865 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e854) + 0.5f) - (0.5f * _e858)), (((0.5f * _e862) - f32(_e865)) - 0.5f));
    let _e871 = fg.on;
    if _e871 {
        let _e872 = dO_3;
        let _e874 = fg.cen;
        let _e877 = fg.sc;
        local_26 = ((_e872 - _e874) / vec2(_e877));
    } else {
        let _e880 = dO_3;
        local_26 = _e880;
    }
    let _e881 = local_26;
    dU = _e881;
    let _e883 = dU[0u];
    let _e885 = dU[1u];
    dP = vec2<f32>(_e883, -(_e885));
    let _e888 = dP;
    let _e891 = unnamed_5.B_X.offX;
    let _e894 = unnamed_5.B_X.offY;
    dd = (_e888 + vec2<f32>(_e891, _e894));
    let _e897 = size_3;
    let _e901 = unnamed_5.B_X.m0_;
    let _e903 = dd[0u];
    let _e907 = unnamed_5.B_X.m1_;
    let _e909 = dd[1u];
    let _e914 = unnamed_5.B_X.m2_;
    let _e916 = dd[0u];
    let _e920 = unnamed_5.B_X.m3_;
    let _e922 = dd[1u];
    sp_3 = ((_e897 * 0.5f) + vec2<f32>(((_e901 * _e903) + (_e907 * _e909)), ((_e914 * _e916) + (_e920 * _e922))));
    let _e927 = sp_3;
    let _e928 = size_3;
    uv_8 = (_e927 / _e928);
    let _e930 = dP;
    let _e931 = outSize_6;
    fuv_4 = ((_e930 / _e931) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e936 = fg.on;
    if _e936 {
        let _e939 = unnamed_5.B_X.ftw0_;
        let _e942 = unnamed_5.B_X.ftw1_;
        let _e945 = unnamed_5.B_X.ftw2_;
        let _e949 = unnamed_5.B_X.ftc0_;
        let _e952 = unnamed_5.B_X.ftc1_;
        let _e955 = unnamed_5.B_X.ftc2_;
        let _e957 = dO_3;
        param_420 = _e957;
        let _e958 = fg;
        param_421 = _e958;
        let _e959 = outSize_6;
        param_422 = _e959;
        param_423 = 1f;
        param_424 = vec4<f32>(_e939, _e942, _e945, 1f);
        param_425 = vec3<f32>(_e949, _e952, _e955);
        let _e960 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_420), (&param_421), (&param_422), (&param_423), (&param_424), (&param_425));
        frL = _e960;
        let _e963 = unnamed_5.B_X.frEdge;
        if (_e963 > 0.5f) {
            let _e965 = frL;
            param_426 = _e965;
            let _e966 = dO_3;
            param_427 = _e966;
            let _e968 = fg.cv;
            param_428 = _e968;
            param_429 = 1f;
            let _e969 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_426), (&param_427), (&param_428), (&param_429));
            frL = _e969;
        }
    }
    let _e971 = fuv_4[0u];
    let _e972 = (_e971 >= 0f);
    phi_6799_ = _e972;
    if _e972 {
        let _e974 = fuv_4[0u];
        phi_6799_ = (_e974 <= 1f);
    }
    let _e977 = phi_6799_;
    phi_6805_ = _e977;
    if _e977 {
        let _e979 = fuv_4[1u];
        phi_6805_ = (_e979 >= 0f);
    }
    let _e982 = phi_6805_;
    phi_6811_ = _e982;
    if _e982 {
        let _e984 = fuv_4[1u];
        phi_6811_ = (_e984 <= 1f);
    }
    let _e987 = phi_6811_;
    inCrop = _e987;
    let _e988 = size_3;
    ep = (vec2(1.5f) / _e988);
    let _e991 = inCrop;
    let _e992 = !(_e991);
    phi_6827_ = _e992;
    if !(_e992) {
        let _e995 = uv_8[0u];
        let _e997 = ep[0u];
        phi_6827_ = (_e995 < -(_e997));
    }
    let _e1001 = phi_6827_;
    phi_6837_ = _e1001;
    if !(_e1001) {
        let _e1004 = uv_8[1u];
        let _e1006 = ep[1u];
        phi_6837_ = (_e1004 < -(_e1006));
    }
    let _e1010 = phi_6837_;
    phi_6847_ = _e1010;
    if !(_e1010) {
        let _e1013 = uv_8[0u];
        let _e1015 = ep[0u];
        phi_6847_ = (_e1013 > (1f + _e1015));
    }
    let _e1019 = phi_6847_;
    phi_6857_ = _e1019;
    if !(_e1019) {
        let _e1022 = uv_8[1u];
        let _e1024 = ep[1u];
        phi_6857_ = (_e1022 > (1f + _e1024));
    }
    let _e1028 = phi_6857_;
    if _e1028 {
        let _e1030 = fg.on;
        if !(_e1030) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1032 = gid;
            let _e1035 = unnamed.TILE;
            let _e1039 = bgc;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1032) - bitcast<vec2<i32>>(_e1035.xy)), _e1039);
            return;
        }
        let _e1040 = frL;
        fo_1 = clamp(_e1040.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1043 = gid;
        let _e1046 = unnamed.TILE;
        let _e1050 = fo_1;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1043) - bitcast<vec2<i32>>(_e1046.xy)), vec4<f32>(_e1050.x, _e1050.y, _e1050.z, 1f));
        return;
    }
    let _e1056 = size_3[0u];
    let _e1058 = size_3[1u];
    maxdim = max(_e1056, _e1058);
    let _e1060 = uv_8;
    let _e1061 = textureSampleLevel(T_src, sLin, _e1060, 0f);
    param_432 = _e1061;
    let _e1062 = srcFix_u0028_vf4_u003b((&param_432));
    wide0_ = _e1062.xyz;
    let _e1064 = wide0_;
    base_1 = clamp(_e1064, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1068 = unnamed_5.B_X.r4_;
    if (_e1068 > 0.5f) {
        let _e1070 = wide0_;
        let _e1071 = base_1;
        let _e1075 = wide0_[0u];
        let _e1077 = wide0_[1u];
        let _e1079 = wide0_[2u];
        wide = (clamp((_e1070 - _e1071), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1075, min(_e1077, _e1079)))));
    }
    pmV = 0f;
    let _e1087 = unnamed_2.B_P[38i];
    if (_e1087 > 0f) {
        let _e1089 = fuv_4;
        dv_1 = (_e1089 - vec2(0.5f));
        let _e1094 = unnamed_2.B_P[38i];
        ak = (_e1094 * 0.012f);
        let _e1096 = base_1;
        ab_1 = _e1096;
        let _e1099 = unnamed_5.B_X.offX;
        let _e1102 = unnamed_5.B_X.offY;
        o_2 = vec2<f32>(_e1099, _e1102);
        let _e1104 = fuv_4;
        let _e1105 = dv_1;
        let _e1106 = ak;
        let _e1111 = outSize_6;
        let _e1113 = o_2;
        da = ((((_e1104 + (_e1105 * _e1106)) - vec2(0.5f)) * _e1111) + _e1113);
        let _e1115 = fuv_4;
        let _e1116 = dv_1;
        let _e1117 = ak;
        let _e1122 = outSize_6;
        let _e1124 = o_2;
        db = ((((_e1115 - (_e1116 * _e1117)) - vec2(0.5f)) * _e1122) + _e1124);
        let _e1126 = size_3;
        let _e1130 = unnamed_5.B_X.m0_;
        let _e1132 = da[0u];
        let _e1136 = unnamed_5.B_X.m1_;
        let _e1138 = da[1u];
        let _e1143 = unnamed_5.B_X.m2_;
        let _e1145 = da[0u];
        let _e1149 = unnamed_5.B_X.m3_;
        let _e1151 = da[1u];
        let _e1156 = size_3;
        ua = (((_e1126 * 0.5f) + vec2<f32>(((_e1130 * _e1132) + (_e1136 * _e1138)), ((_e1143 * _e1145) + (_e1149 * _e1151)))) / _e1156);
        let _e1158 = size_3;
        let _e1162 = unnamed_5.B_X.m0_;
        let _e1164 = db[0u];
        let _e1168 = unnamed_5.B_X.m1_;
        let _e1170 = db[1u];
        let _e1175 = unnamed_5.B_X.m2_;
        let _e1177 = db[0u];
        let _e1181 = unnamed_5.B_X.m3_;
        let _e1183 = db[1u];
        let _e1188 = size_3;
        ub = (((_e1158 * 0.5f) + vec2<f32>(((_e1162 * _e1164) + (_e1168 * _e1170)), ((_e1175 * _e1177) + (_e1181 * _e1183)))) / _e1188);
        let _e1190 = ua;
        let _e1191 = textureSampleLevel(T_src, sLin, _e1190, 0f);
        param_433 = _e1191;
        let _e1192 = srcFix_u0028_vf4_u003b((&param_433));
        ab_1[0u] = clamp(_e1192.x, 0f, 1f);
        let _e1196 = ub;
        let _e1197 = textureSampleLevel(T_src, sLin, _e1196, 0f);
        param_434 = _e1197;
        let _e1198 = srcFix_u0028_vf4_u003b((&param_434));
        ab_1[2u] = clamp(_e1198.z, 0f, 1f);
        let _e1202 = base_1;
        let _e1203 = ab_1;
        let _e1206 = unnamed_2.B_P[39i];
        base_1 = mix(_e1202, _e1203, vec3(_e1206));
    }
    let _e1211 = unnamed_5.B_X.m0_;
    let _e1214 = unnamed_5.B_X.m1_;
    let _e1217 = unnamed_5.B_X.m2_;
    let _e1220 = unnamed_5.B_X.m3_;
    let _e1222 = base_1;
    param_435 = _e1222;
    let _e1223 = uv_8;
    param_436 = _e1223;
    let _e1224 = fuv_4;
    param_437 = _e1224;
    let _e1225 = outSize_6;
    param_438 = _e1225;
    let _e1226 = size_3;
    param_439 = _e1226;
    param_440 = vec4<f32>(_e1211, _e1214, _e1217, _e1220);
    let _e1227 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_435), (&param_436), (&param_437), (&param_438), (&param_439), (&param_440));
    base_1 = _e1227;
    let _e1228 = base_1;
    org = _e1228;
    let _e1229 = base_1;
    c_15 = _e1229;
    let _e1232 = unnamed_2.B_P[6i];
    if (_e1232 > 0f) {
        let _e1235 = outSize_6[0u];
        let _e1237 = outSize_6[1u];
        let _e1241 = unnamed_5.B_X.grainScale;
        let _e1247 = unnamed_5.B_X.grainScale;
        let _e1248 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1235, _e1237) * _e1241) / 1600f))) / (_e1248 * _e1247));
        let _e1252 = uv_8;
        let _e1254 = t_3[0u];
        let _e1257 = textureSampleLevel(T_src, sLin, (_e1252 + vec2<f32>(_e1254, 0f)), 0f);
        param_441 = _e1257;
        let _e1258 = srcFix_u0028_vf4_u003b((&param_441));
        let _e1261 = uv_8;
        let _e1263 = t_3[0u];
        let _e1266 = textureSampleLevel(T_src, sLin, (_e1261 - vec2<f32>(_e1263, 0f)), 0f);
        param_442 = _e1266;
        let _e1267 = srcFix_u0028_vf4_u003b((&param_442));
        let _e1271 = uv_8;
        let _e1273 = t_3[1u];
        let _e1276 = textureSampleLevel(T_src, sLin, (_e1271 + vec2<f32>(0f, _e1273)), 0f);
        param_443 = _e1276;
        let _e1277 = srcFix_u0028_vf4_u003b((&param_443));
        let _e1281 = uv_8;
        let _e1283 = t_3[1u];
        let _e1286 = textureSampleLevel(T_src, sLin, (_e1281 - vec2<f32>(0f, _e1283)), 0f);
        param_444 = _e1286;
        let _e1287 = srcFix_u0028_vf4_u003b((&param_444));
        bl_1 = ((((clamp(_e1258.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1267.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1277.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1287.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1292 = c_15;
        let _e1293 = bl_1;
        let _e1297 = unnamed_2.B_P[6i];
        let _e1300 = c_15;
        c_15 = (_e1300 + (((_e1292 - _e1293) * _e1297) * 2f));
    }
    let _e1304 = unnamed_2.B_P[7i];
    if (abs(_e1304) > 0.001f) {
        let _e1307 = maxdim;
        lod_7 = clamp(log2((_e1307 / 120f)), 2f, 9f);
        let _e1311 = uv_8;
        let _e1312 = lod_7;
        let _e1315 = unnamed_5.B_X.blurScale;
        let _e1318 = textureSampleLevel(T_blurT, sLin, _e1311, max((_e1312 - _e1315), 0f));
        bl_2 = clamp(_e1318.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1321 = c_15;
        lb = dot(_e1321, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1323 = bl_2;
        lbl = dot(_e1323, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1325 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1325, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1333 = lb;
        let _e1334 = lbl;
        let _e1338 = unnamed_2.B_P[7i];
        let _e1341 = mm;
        let _e1343 = c_15;
        c_15 = (_e1343 + vec3(((((_e1333 - _e1334) * _e1338) * 1.6f) * _e1341)));
    }
    let _e1348 = unnamed_5.B_X.r0_;
    if (_e1348 > 0.5f) {
        let _e1350 = c_15;
        param_445 = _e1350;
        let _e1351 = uv_8;
        param_446 = _e1351;
        let _e1352 = fuv_4;
        param_447 = _e1352;
        let _e1353 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_445), (&param_446), (&param_447));
        c_15 = _e1353;
    }
    let _e1356 = unnamed_2.B_P[20i];
    let _e1357 = (_e1356 > 0f);
    phi_7303_ = _e1357;
    if !(_e1357) {
        let _e1361 = unnamed_2.B_P[26i];
        phi_7303_ = (_e1361 > 0f);
    }
    let _e1364 = phi_7303_;
    if _e1364 {
        let _e1365 = maxdim;
        texLong = _e1365;
        let _e1368 = unnamed_2.B_P[20i];
        if (_e1368 > 0f) {
            let _e1370 = c_15;
            c0_ = _e1370;
            let _e1371 = texLong;
            let _e1374 = unnamed_2.B_P[21i];
            let _e1380 = uv_8;
            param_448 = _e1380;
            param_449 = clamp(log2((_e1371 * (0.012f + (0.05f * _e1374)))), 2f, 9f);
            let _e1381 = size_3;
            param_450 = _e1381;
            let _e1384 = unnamed_5.B_X.blurScale;
            param_451 = _e1384;
            let _e1385 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_448), (&param_449), (&param_450), (&param_451));
            bl_3 = _e1385;
            let _e1386 = bl_3;
            let _e1387 = bl_3;
            gc_2 = (_e1386 * smoothstep(0.2f, 0.85f, dot(_e1387, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1391 = c_15;
            let _e1394 = gc_2;
            let _e1397 = unnamed_2.B_P[20i];
            c_15 = (vec3(1f) - ((vec3(1f) - _e1391) * (vec3(1f) - clamp(((_e1394 * _e1397) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1406 = c_15;
            let _e1407 = bl_3;
            let _e1410 = unnamed_2.B_P[20i];
            c_15 = mix(_e1406, _e1407, vec3((_e1410 * 0.18f)));
            let _e1414 = c0_;
            let _e1415 = c_15;
            let _e1418 = unnamed_2.B_P[22i];
            c_15 = mix(_e1414, _e1415, vec3(_e1418));
        }
        let _e1423 = unnamed_2.B_P[26i];
        if (_e1423 > 0f) {
            let _e1425 = texLong;
            let _e1428 = unnamed_2.B_P[27i];
            let _e1434 = uv_8;
            param_452 = _e1434;
            param_453 = clamp(log2((_e1425 * (0.012f + (0.036f * _e1428)))), 2f, 9f);
            let _e1435 = size_3;
            param_454 = _e1435;
            let _e1438 = unnamed_5.B_X.blurScale;
            param_455 = _e1438;
            let _e1439 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_452), (&param_453), (&param_454), (&param_455));
            hb_1 = _e1439;
            let _e1440 = hb_1;
            let _e1446 = unnamed_2.B_P[26i];
            let _e1450 = unnamed_2.B_P[28i];
            let _e1453 = c_15;
            c_15 = (_e1453 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1440, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1446) * _e1450) * 0.6f));
        }
    }
    let _e1457 = unnamed_2.B_P[23i];
    if (_e1457 > 0f) {
        let _e1459 = c_15;
        d0_ = _e1459;
        let _e1460 = maxdim;
        let _e1463 = unnamed_2.B_P[24i];
        let _e1469 = uv_8;
        param_456 = _e1469;
        param_457 = clamp(log2((_e1460 * (0.01f + (0.075f * _e1463)))), 2f, 9f);
        let _e1470 = size_3;
        param_458 = _e1470;
        let _e1473 = unnamed_5.B_X.blurScale;
        param_459 = _e1473;
        let _e1474 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_456), (&param_457), (&param_458), (&param_459));
        bd = _e1474;
        let _e1475 = bd;
        lbd = dot(_e1475, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1477 = lbd;
        let _e1479 = bd;
        let _e1482 = unnamed_2.B_P[23i];
        let _e1489 = unnamed_2.B_P[23i];
        bs = (mix(vec3(_e1477), _e1479, vec3((1f + (0.3f * _e1482)))) * (1f + (0.45f * _e1489)));
        let _e1493 = c_15;
        let _e1496 = bs;
        let _e1499 = unnamed_2.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1493) * (vec3(1f) - clamp((_e1496 * (0.85f * _e1499)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1508 = c_15;
        let _e1509 = bd;
        let _e1512 = unnamed_2.B_P[23i];
        soft = mix(_e1508, _e1509, vec3((0.62f * _e1512)));
        let _e1516 = scr;
        let _e1517 = soft;
        c_15 = mix(_e1516, _e1517, vec3(0.45f));
        let _e1520 = c_15;
        let _e1521 = c_15;
        let _e1526 = unnamed_2.B_P[23i];
        c_15 = mix(_e1520, vec3(dot(_e1521, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1526)));
        let _e1530 = d0_;
        let _e1531 = c_15;
        let _e1534 = unnamed_2.B_P[25i];
        c_15 = mix(_e1530, _e1531, vec3(_e1534));
    }
    lunaH = 0f;
    let _e1539 = unnamed_5.B_X.mnR;
    if (_e1539 > 0f) {
        let _e1541 = sp_3;
        let _e1544 = unnamed_5.B_X.mnX;
        let _e1547 = unnamed_5.B_X.mnY;
        let _e1549 = size_3;
        let _e1554 = unnamed_5.B_X.mnR;
        let _e1555 = maxdim;
        q_7 = ((_e1541 - (vec2<f32>(_e1544, _e1547) * _e1549)) / vec2((_e1554 * _e1555)));
        let _e1559 = q_7;
        d_2 = length(_e1559);
        let _e1561 = wide0_;
        b0_ = clamp(_e1561, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        back = vec3<f32>(0f, 0f, 0f);
        let _e1563 = b0_;
        y0_ = dot(_e1563, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        isSky = 1f;
        let _e1565 = d_2;
        let _e1568 = unnamed_5.B_X.mnZone;
        if (_e1565 < _e1568) {
            let _e1572 = unnamed_5.B_X.mnA0_;
            let _e1575 = unnamed_5.B_X.mnA1_;
            let _e1578 = unnamed_5.B_X.mnA2_;
            let _e1582 = unnamed_5.B_X.mnB0_;
            let _e1585 = unnamed_5.B_X.mnB1_;
            let _e1588 = unnamed_5.B_X.mnB2_;
            let _e1591 = q_7[0u];
            let _e1596 = unnamed_5.B_X.mnC0_;
            let _e1599 = unnamed_5.B_X.mnC1_;
            let _e1602 = unnamed_5.B_X.mnC2_;
            let _e1605 = q_7[1u];
            let _e1610 = unnamed_5.B_X.mnD0_;
            let _e1613 = unnamed_5.B_X.mnD1_;
            let _e1616 = unnamed_5.B_X.mnD2_;
            let _e1619 = q_7[0u];
            let _e1621 = q_7[0u];
            let _e1624 = q_7[1u];
            let _e1626 = q_7[1u];
            let _e1633 = unnamed_5.B_X.mnE0_;
            let _e1636 = unnamed_5.B_X.mnE1_;
            let _e1639 = unnamed_5.B_X.mnE2_;
            let _e1642 = q_7[0u];
            let _e1645 = q_7[1u];
            S = clamp(((((vec3<f32>(_e1572, _e1575, _e1578) + (vec3<f32>(_e1582, _e1585, _e1588) * _e1591)) + (vec3<f32>(_e1596, _e1599, _e1602) * _e1605)) + (vec3<f32>(_e1610, _e1613, _e1616) * ((_e1619 * _e1621) - (_e1624 * _e1626)))) + (vec3<f32>(_e1633, _e1636, _e1639) * ((2f * _e1642) * _e1645))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1650 = S;
            ring0_ = dot(_e1650, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1654 = unnamed_5.B_X.mnT;
            let _e1657 = unnamed_5.B_X.mnLow;
            let _e1660 = unnamed_5.B_X.mnMid;
            let _e1664 = unnamed_5.B_X.mnK;
            let _e1667 = ring0_;
            let _e1671 = unnamed_5.B_X.mnLow;
            let _e1672 = ring0_;
            a0_1 = clamp((((_e1654 * pow((_e1657 / _e1660), _e1664)) - _e1667) / max((_e1671 - _e1672), 0.001f)), 0.12f, 1f);
            let _e1677 = a0_1;
            let _e1681 = unnamed_5.B_X.mnOut;
            stay = (1f - ((1f - _e1677) * _e1681));
            let _e1684 = d_2;
            e_3 = (_e1684 - 1.15f);
            let _e1688 = unnamed_5.B_X.mnGR;
            let _e1691 = unnamed_5.B_X.mnGG;
            let _e1694 = unnamed_5.B_X.mnGB;
            let _e1698 = unnamed_5.B_X.mnG0_;
            let _e1699 = e_3;
            if (_e1699 > 0f) {
                let _e1701 = e_3;
                let _e1704 = unnamed_5.B_X.mnG1_;
                let _e1705 = e_3;
                let _e1708 = unnamed_5.B_X.mnG2_;
                local_28 = (_e1701 * (_e1704 + (_e1705 * _e1708)));
            } else {
                let _e1712 = e_3;
                let _e1716 = unnamed_5.B_X.mnG1_;
                local_28 = (max(_e1712, -0.3f) * max(_e1716, -1.2f));
            }
            let _e1719 = local_28;
            glow = (vec3<f32>(_e1688, _e1691, _e1694) * exp((_e1698 + _e1719)));
            let _e1723 = ring0_;
            shine = _e1723;
            let _e1726 = unnamed_5.B_X.mnGG;
            let _e1728 = d_2;
            if ((_e1726 > 0f) && (_e1728 > 0.75f)) {
                let _e1731 = S;
                param_460 = _e1731;
                let _e1732 = s2l_u0028_vf3_u003b((&param_460));
                let _e1733 = glow;
                param_461 = (_e1732 + _e1733);
                let _e1735 = l2s_u0028_vf3_u003b((&param_461));
                shine = dot(_e1735, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
                let _e1737 = S;
                param_462 = _e1737;
                let _e1738 = s2l_u0028_vf3_u003b((&param_462));
                let _e1739 = glow;
                let _e1740 = stay;
                let _e1741 = d_2;
                param_463 = (_e1738 + (_e1739 * (_e1740 * smoothstep(0.75f, 0.9f, _e1741))));
                let _e1746 = l2s_u0028_vf3_u003b((&param_463));
                S = _e1746;
            }
            let _e1747 = S;
            back = _e1747;
            let _e1748 = S;
            ring_1 = dot(_e1748, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1752 = unnamed_5.B_X.mnLow;
            let _e1753 = ring_1;
            gap = max((_e1752 - _e1753), 0.001f);
            let _e1756 = y0_;
            let _e1757 = ring_1;
            let _e1760 = gap;
            t_4 = (max((_e1756 - _e1757), 0f) / _e1760);
            let _e1764 = unnamed_5.B_X.mnT;
            let _e1767 = unnamed_5.B_X.mnLow;
            let _e1770 = unnamed_5.B_X.mnMid;
            let _e1774 = unnamed_5.B_X.mnK;
            let _e1777 = ring_1;
            let _e1778 = gap;
            low = max((_e1764 * pow((_e1767 / _e1770), _e1774)), (_e1777 + (0.08f * _e1778)));
            let _e1782 = low;
            let _e1783 = ring_1;
            let _e1785 = gap;
            a_14 = ((((_e1782 - _e1783) / _e1785) - 0.03f) / 0.97f);
            let _e1789 = b0_;
            m_6 = _e1789;
            let _e1790 = y0_;
            let _e1791 = ring_1;
            if (_e1790 > (_e1791 + 0.00001f)) {
                let _e1794 = y0_;
                let _e1797 = unnamed_5.B_X.mnLow;
                if (_e1794 > _e1797) {
                    let _e1801 = unnamed_5.B_X.mnT;
                    let _e1802 = y0_;
                    let _e1805 = unnamed_5.B_X.mnMid;
                    let _e1809 = unnamed_5.B_X.mnK;
                    let _e1812 = low;
                    local_29 = max((_e1801 * pow((_e1802 / _e1805), _e1809)), _e1812);
                } else {
                    let _e1814 = ring_1;
                    let _e1815 = gap;
                    let _e1816 = a_14;
                    let _e1817 = t_4;
                    let _e1819 = a_14;
                    let _e1822 = t_4;
                    local_29 = (_e1814 + (_e1815 * ((_e1816 * _e1817) + (((1f - _e1819) * 0.03f) * (1f - exp((-(_e1822) / 0.03f)))))));
                }
                let _e1831 = local_29;
                y1_ = _e1831;
                let _e1832 = b0_;
                let _e1833 = y1_;
                let _e1834 = y0_;
                m_6 = (_e1832 * (_e1833 / _e1834));
                let _e1839 = unnamed_5.B_X.mnHalo;
                edge = select(0.97f, 0.85f, (_e1839 > 0f));
                let _e1842 = S;
                let _e1843 = b0_;
                let _e1844 = S;
                let _e1846 = y1_;
                let _e1847 = ring_1;
                let _e1849 = y0_;
                let _e1850 = ring_1;
                let _e1855 = m_6;
                let _e1857 = y0_;
                let _e1860 = unnamed_5.B_X.mnLow;
                let _e1864 = unnamed_5.B_X.mnMid;
                let _e1867 = unnamed_5.B_X.mnLow;
                let _e1869 = gap;
                let _e1875 = edge;
                let _e1877 = edge;
                let _e1878 = d_2;
                let _e1882 = m_6;
                m_6 = (_e1882 + (((_e1842 + ((_e1843 - _e1844) * ((_e1846 - _e1847) / (_e1849 - _e1850)))) - _e1855) * ((1f - smoothstep(0f, 1f, ((_e1857 - _e1860) / max((_e1864 - _e1867), (0.35f * _e1869))))) * smoothstep((_e1875 - 0.11f), _e1877, _e1878))));
            }
            let _e1884 = d_2;
            let _e1886 = d_2;
            let _e1888 = shine;
            let _e1890 = shine;
            let _e1894 = unnamed_5.B_X.mnLow;
            let _e1895 = shine;
            let _e1900 = y0_;
            far = max(smoothstep(1f, 1.12f, _e1884), (smoothstep(0.82f, 0.9f, _e1886) * (1f - smoothstep((_e1888 + 0.05f), ((_e1890 + 0.08f) + (0.6f * max((_e1894 - _e1895), 0f))), _e1900))));
            let _e1905 = far;
            let _e1906 = (_e1905 > 0f);
            phi_7878_ = _e1906;
            if _e1906 {
                let _e1909 = unnamed_5.B_X.mnGG;
                phi_7878_ = (_e1909 > 0f);
            }
            let _e1912 = phi_7878_;
            if _e1912 {
                let _e1913 = b0_;
                param_464 = _e1913;
                let _e1914 = s2l_u0028_vf3_u003b((&param_464));
                l0_ = max(_e1914, vec3<f32>(0.00001f, 0.00001f, 0.00001f));
                let _e1916 = glow;
                let _e1917 = stay;
                g_4 = (_e1916 * (1f - _e1917));
                let _e1920 = g_4;
                let _e1921 = l0_;
                u_1 = (_e1920 / _e1921);
                let _e1923 = u_1;
                let _e1924 = u_1;
                u_1 = (_e1924 * _e1923);
                let _e1926 = l0_;
                let _e1927 = g_4;
                let _e1928 = u_1;
                let _e1929 = u_1;
                let _e1937 = l0_;
                let _e1938 = S;
                param_465 = _e1938;
                let _e1939 = s2l_u0028_vf3_u003b((&param_465));
                let _e1940 = d_2;
                v_8 = max((_e1926 - (_e1927 / sqrt(sqrt((vec3(1f) + (_e1928 * _e1929)))))), min(_e1937, (_e1939 * (0.95f * (1f - smoothstep(1.15f, 1.6f, _e1940))))));
                let _e1947 = m_6;
                let _e1948 = v_8;
                param_466 = _e1948;
                let _e1949 = l2s_u0028_vf3_u003b((&param_466));
                let _e1950 = far;
                m_6 = mix(_e1947, _e1949, vec3(_e1950));
            }
            let _e1955 = unnamed_5.B_X.mnGG;
            if (_e1955 > 0f) {
                let _e1959 = unnamed_5.B_X.mnZone;
                local_30 = (0.8f * _e1959);
            } else {
                let _e1963 = unnamed_5.B_X.mnZone;
                local_30 = min(1.08f, (0.8f * _e1963));
            }
            let _e1966 = local_30;
            let _e1969 = unnamed_5.B_X.mnZone;
            let _e1970 = d_2;
            let _e1975 = unnamed_2.B_P[50i];
            let _e1982 = unnamed_2.B_P[23i];
            let _e1985 = unnamed_2.B_P[25i];
            w_3 = (((1f - smoothstep(_e1966, _e1969, _e1970)) * (1f - clamp((_e1975 * 8f), 0f, 1f))) * (1f - clamp((_e1982 * _e1985), 0f, 1f)));
            let _e1990 = m_6;
            let _e1991 = b0_;
            let _e1993 = w_3;
            let _e1995 = c_15;
            c_15 = (_e1995 + ((_e1990 - _e1991) * _e1993));
            let _e1997 = w_3;
            let _e2000 = unnamed_5.B_X.mnDim;
            let _e2002 = t_4;
            lunaH = ((_e1997 * _e2000) * min(_e2002, 1f));
            let _e2005 = d_2;
            let _e2007 = y0_;
            let _e2008 = shine;
            let _e2012 = unnamed_5.B_X.mnLow;
            let _e2013 = shine;
            isSky = max(smoothstep(0.93f, 1.03f, _e2005), (1f - clamp(((_e2007 - _e2008) / max((_e2012 - _e2013), 0.02f)), 0f, 1f)));
        }
        let _e2022 = unnamed_5.B_X.mnAdd;
        let _e2024 = d_2;
        if ((_e2022 > 0f) && (_e2024 < 12f)) {
            let _e2027 = q_7;
            let _e2030 = unnamed_5.B_X.mnLitX;
            let _e2033 = unnamed_5.B_X.mnLitY;
            let _e2039 = unnamed_5.B_X.mnLitR;
            let _e2044 = unnamed_5.B_X.mnWide;
            x_6 = (max((length((_e2027 - vec2<f32>(_e2030, _e2033))) - _e2039), 0f) / _e2044);
            let _e2048 = unnamed_5.B_X.mnHR;
            let _e2051 = unnamed_5.B_X.mnHG;
            let _e2054 = unnamed_5.B_X.mnHB;
            let _e2058 = unnamed_5.B_X.mnAdd;
            let _e2059 = x_6;
            let _e2063 = x_6;
            let _e2069 = d_2;
            g_5 = (vec3<f32>(_e2048, _e2051, _e2054) * ((_e2058 * ((0.5f * exp((-1.6f * _e2059))) + (0.5f * exp((-0.45f * _e2063))))) * (1f - smoothstep(7f, 12f, _e2069))));
            let _e2074 = c_15;
            param_467 = clamp(_e2074, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e2076 = s2l_u0028_vf3_u003b((&param_467));
            l0_1 = _e2076;
            let _e2077 = l0_1;
            let _e2078 = g_5;
            let _e2079 = isSky;
            let _e2081 = l0_1;
            param_468 = (_e2077 + ((_e2078 * _e2079) * (vec3(1f) - _e2081)));
            let _e2086 = l2s_u0028_vf3_u003b((&param_468));
            let _e2087 = l0_1;
            param_469 = _e2087;
            let _e2088 = l2s_u0028_vf3_u003b((&param_469));
            let _e2090 = c_15;
            c_15 = (_e2090 + (_e2086 - _e2088));
            let _e2092 = back;
            param_470 = _e2092;
            let _e2093 = s2l_u0028_vf3_u003b((&param_470));
            l0_1 = _e2093;
            let _e2094 = l0_1;
            let _e2095 = g_5;
            let _e2096 = l0_1;
            param_471 = (_e2094 + (_e2095 * (vec3(1f) - _e2096)));
            let _e2101 = l2s_u0028_vf3_u003b((&param_471));
            let _e2102 = c_15;
            let _e2105 = d_2;
            let _e2107 = d_2;
            let _e2112 = c_15;
            c_15 = (_e2112 + (max((_e2101 - _e2102), vec3<f32>(0f, 0f, 0f)) * (smoothstep(0.8f, 0.92f, _e2105) * (1f - smoothstep(1.1f, 1.4f, _e2107)))));
        }
    }
    let _e2116 = unnamed_5.B_X.lutAmt;
    withLut = (_e2116 > 0f);
    let _e2120 = unnamed_2.B_P[17i];
    let _e2123 = unnamed_2.B_P[19i];
    let _e2127 = unnamed_2.B_P[29i];
    let _e2131 = unnamed_2.B_P[34i];
    let _e2136 = unnamed_2.B_P[26i];
    let _e2140 = unnamed_2.B_P[28i];
    let _e2145 = unnamed_2.B_P[20i];
    let _e2149 = unnamed_2.B_P[22i];
    let _e2154 = unnamed_2.B_P[23i];
    let _e2158 = unnamed_2.B_P[25i];
    riskX = (((((_e2120 * _e2123) + ((0.5f * _e2127) * _e2131)) + ((0.4f * _e2136) * _e2140)) + ((0.3f * _e2145) * _e2149)) + ((0.25f * _e2154) * _e2158));
    let _e2161 = c_15;
    param_472 = _e2161;
    let _e2162 = toLin22_u0028_vf3_u003b((&param_472));
    lin_1 = _e2162;
    let _e2165 = unnamed_2.B_P[0i];
    let _e2167 = lin_1;
    lin_1 = (_e2167 * exp2(_e2165));
    let _e2171 = unnamed_2.B_P[8i];
    let _e2175 = lin_1[0u];
    lin_1[0u] = (_e2175 * (1f + (_e2171 * 0.3f)));
    let _e2180 = unnamed_2.B_P[8i];
    let _e2184 = lin_1[2u];
    lin_1[2u] = (_e2184 * (1f - (_e2180 * 0.3f)));
    let _e2189 = unnamed_2.B_P[9i];
    let _e2193 = lin_1[1u];
    lin_1[1u] = (_e2193 * (1f - (_e2189 * 0.15f)));
    let _e2198 = unnamed_2.B_P[9i];
    let _e2202 = lin_1[0u];
    lin_1[0u] = (_e2202 * (1f + (_e2198 * 0.05f)));
    let _e2207 = unnamed_2.B_P[9i];
    let _e2211 = lin_1[2u];
    lin_1[2u] = (_e2211 * (1f + (_e2207 * 0.05f)));
    let _e2214 = withLut;
    if !(_e2214) {
        let _e2218 = unnamed_2.B_P[17i];
        if (_e2218 > 0f) {
            let _e2220 = lin_1;
            param_473 = _e2220;
            let _e2221 = fuv_4;
            param_474 = _e2221;
            let _e2222 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_473), (&param_474));
            lin_1 = _e2222;
        }
        let _e2225 = unnamed_2.B_P[29i];
        if (_e2225 > 0f) {
            let _e2227 = fuv_4;
            param_475 = _e2227;
            let _e2228 = outSize_6;
            param_476 = _e2228;
            let _e2229 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_475), (&param_476));
            let _e2232 = unnamed_2.B_P[34i];
            let _e2234 = lin_1;
            lin_1 = (_e2234 + (_e2229 * _e2232));
        }
    }
    let _e2238 = unnamed_2.B_P[0i];
    let _e2241 = withLut;
    let _e2242 = riskX;
    risk = clamp(((0.35f * max(_e2238, 0f)) + select(_e2242, 0f, _e2241)), 0f, 1f);
    let _e2246 = risk;
    if (_e2246 > 0f) {
        let _e2248 = risk;
        let _e2251 = lin_1;
        param_477 = _e2251;
        param_478 = (1f - (0.45f * _e2248));
        let _e2252 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_477), (&param_478));
        lin_1 = _e2252;
    }
    let _e2253 = lin_1;
    param_479 = _e2253;
    let _e2254 = toSrgb22_u0028_vf3_u003b((&param_479));
    c_15 = _e2254;
    let _e2257 = unnamed_2.B_P[4i];
    wp = (1f - (_e2257 * 0.2f));
    let _e2262 = unnamed_2.B_P[5i];
    bp = (-(_e2262) * 0.1f);
    let _e2265 = c_15;
    let _e2266 = bp;
    let _e2269 = wp;
    let _e2270 = bp;
    c_15 = ((_e2265 - vec3(_e2266)) / vec3((_e2269 - _e2270)));
    let _e2274 = c_15;
    l_4 = dot(_e2274, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2276 = l_4;
    sm_1 = pow(clamp((1f - _e2276), 0f, 1f), 2f);
    let _e2280 = l_4;
    hm = pow(clamp(_e2280, 0f, 1f), 2f);
    let _e2285 = unnamed_2.B_P[3i];
    let _e2287 = sm_1;
    let _e2289 = c_15;
    c_15 = (_e2289 + vec3(((_e2285 * 0.3f) * _e2287)));
    let _e2294 = unnamed_2.B_P[2i];
    let _e2296 = hm;
    let _e2298 = c_15;
    c_15 = (_e2298 + vec3(((_e2294 * 0.3f) * _e2296)));
    let _e2301 = c_15;
    c_15 = max(_e2301, vec3<f32>(0f, 0f, 0f));
    let _e2305 = unnamed_5.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2305, 0.25f, 0.7f), 0.6f);
    let _e2308 = c_15;
    cc_2 = clamp(_e2308, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2310 = cc_2;
    let _e2312 = pv;
    let _e2315 = cc_2;
    let _e2316 = pv;
    let _e2320 = pv;
    let _e2326 = pv;
    let _e2328 = cc_2;
    param_480 = _e2328;
    param_481 = vec3(_e2326);
    let _e2329 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_480), (&param_481));
    param_482 = vec3<f32>(0f, 0f, 0f);
    param_483 = vec3<f32>(1f, 1f, 1f);
    param_484 = _e2329;
    let _e2330 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_482), (&param_483), (&param_484));
    tt_5 = mix(((_e2310 * 0.5f) / vec3(_e2312)), (vec3(0.5f) + (((_e2315 - vec3(_e2316)) * 0.5f) / vec3((1f - _e2320)))), _e2330);
    let _e2332 = tt_5;
    let _e2333 = tt_5;
    let _e2335 = tt_5;
    ss = ((_e2332 * _e2333) * (vec3(3f) - (_e2335 * 2f)));
    let _e2340 = ss;
    let _e2342 = pv;
    let _e2344 = pv;
    let _e2345 = ss;
    let _e2349 = pv;
    let _e2354 = ss;
    param_485 = _e2354;
    param_486 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2355 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_485), (&param_486));
    param_487 = vec3<f32>(0f, 0f, 0f);
    param_488 = vec3<f32>(1f, 1f, 1f);
    param_489 = _e2355;
    let _e2356 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_487), (&param_488), (&param_489));
    sc_4 = mix(((_e2340 * 2f) * _e2342), (vec3(_e2344) + (((_e2345 - vec3(0.5f)) * 2f) * (1f - _e2349))), _e2356);
    let _e2358 = c_15;
    let _e2359 = sc_4;
    let _e2362 = unnamed_2.B_P[1i];
    c_15 = mix(_e2358, _e2359, vec3(clamp(_e2362, 0f, 1f)));
    let _e2368 = unnamed_2.B_P[1i];
    if (_e2368 < 0f) {
        let _e2370 = c_15;
        let _e2371 = pv;
        let _e2375 = pv;
        let _e2376 = pv;
        w_4 = (vec3(1f) - clamp((abs((_e2370 - vec3(_e2371))) / vec3(max(_e2375, (1f - _e2376)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2384 = c_15;
        let _e2385 = pv;
        let _e2389 = unnamed_2.B_P[1i];
        let _e2392 = w_4;
        c_15 = mix(_e2384, vec3(_e2385), (_e2392 * (-(_e2389) * 0.5f)));
    }
    let _e2397 = unnamed_2.B_P[15i];
    if (_e2397 > 0f) {
        let _e2401 = unnamed_2.B_P[15i];
        kn = (1f - (0.5f * pow(_e2401, 0.7f)));
        let _e2405 = c_15;
        let _e2406 = kn;
        over = max((_e2405 - vec3(_e2406)), vec3<f32>(0f, 0f, 0f));
        let _e2410 = c_15;
        let _e2411 = over;
        let _e2413 = kn;
        let _e2415 = over;
        let _e2416 = kn;
        c_15 = ((_e2410 - _e2411) + (tanh((_e2415 / vec3((1f - _e2416)))) * (1f - _e2413)));
    }
    let _e2423 = withLut;
    if !(_e2423) {
        let _e2427 = unnamed_2.B_P[14i];
        if (_e2427 > 0f) {
            let _e2429 = c_15;
            param_490 = _e2429;
            let _e2432 = unnamed_5.B_X.imgBlack;
            param_491 = _e2432;
            let _e2433 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_490), (&param_491));
            c_15 = _e2433;
        }
    }
    let _e2434 = c_15;
    g0_ = dot(_e2434, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2437 = c_15[0u];
    let _e2439 = c_15[1u];
    let _e2441 = c_15[2u];
    let _e2445 = c_15[0u];
    let _e2447 = c_15[1u];
    let _e2449 = c_15[2u];
    satM = (max(_e2437, max(_e2439, _e2441)) - min(_e2445, min(_e2447, _e2449)));
    let _e2455 = unnamed_2.B_P[10i];
    let _e2459 = unnamed_2.B_P[11i];
    let _e2460 = satM;
    k_5 = ((1f + _e2455) * (1f + (_e2459 * (1f - clamp((_e2460 * 1.5f), 0f, 1f)))));
    let _e2467 = k_5;
    dk_1 = (_e2467 - 1f);
    let _e2469 = dk_1;
    if (_e2469 > 0f) {
        let _e2471 = g0_;
        let _e2475 = g0_;
        let _e2480 = dk_1;
        dk_1 = (_e2480 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2471))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2475)))));
    }
    let _e2482 = dk_1;
    k_5 = (1f + _e2482);
    let _e2484 = g0_;
    let _e2486 = c_15;
    let _e2487 = k_5;
    c_15 = max(mix(vec3(_e2484), _e2486, vec3(_e2487)), vec3<f32>(0f, 0f, 0f));
    let _e2491 = withLut;
    if !(_e2491) {
        let _e2495 = unnamed_2.B_P[17i];
        if (_e2495 > 0f) {
            let _e2497 = c_15;
            param_492 = _e2497;
            let _e2498 = flashBurn_u0028_vf3_u003b((&param_492));
            c_15 = _e2498;
        }
    }
    let _e2499 = c_15;
    param_493 = _e2499;
    let _e2500 = uv_8;
    param_494 = _e2500;
    let _e2503 = unnamed_5.B_X.skinGain;
    param_495 = _e2503;
    let _e2504 = size_3;
    param_496 = _e2504;
    let _e2507 = unnamed_5.B_X.blurScale;
    param_497 = _e2507;
    let _e2510 = unnamed_5.B_X.r2_;
    param_498 = _e2510;
    param_499 = 0f;
    let _e2511 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_493), (&param_494), (&param_495), (&param_496), (&param_497), (&param_498), (&param_499));
    c_15 = _e2511;
    let _e2514 = unnamed_5.B_X.hslAny;
    if (_e2514 > 0.5f) {
        let _e2516 = c_15;
        param_500 = clamp(_e2516, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2518 = rgb2hsv_u0028_vf3_u003b((&param_500));
        hsv = _e2518;
        let _e2520 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2520);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2523 = hsv[0u];
        param_501 = _e2523;
        param_502 = 0f;
        let _e2526 = unnamed_2.B_P[90i];
        param_503 = _e2526;
        let _e2529 = unnamed_2.B_P[98i];
        param_504 = _e2529;
        let _e2532 = unnamed_2.B_P[106i];
        param_505 = _e2532;
        let _e2533 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_501), (&param_502), (&param_503), (&param_504), (&param_505));
        let _e2534 = d_3;
        d_3 = (_e2534 + _e2533);
        let _e2537 = hsv[0u];
        param_506 = _e2537;
        param_507 = 30f;
        let _e2540 = unnamed_2.B_P[91i];
        param_508 = _e2540;
        let _e2543 = unnamed_2.B_P[99i];
        param_509 = _e2543;
        let _e2546 = unnamed_2.B_P[107i];
        param_510 = _e2546;
        let _e2547 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_506), (&param_507), (&param_508), (&param_509), (&param_510));
        let _e2548 = d_3;
        d_3 = (_e2548 + _e2547);
        let _e2551 = hsv[0u];
        param_511 = _e2551;
        param_512 = 60f;
        let _e2554 = unnamed_2.B_P[92i];
        param_513 = _e2554;
        let _e2557 = unnamed_2.B_P[100i];
        param_514 = _e2557;
        let _e2560 = unnamed_2.B_P[108i];
        param_515 = _e2560;
        let _e2561 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_511), (&param_512), (&param_513), (&param_514), (&param_515));
        let _e2562 = d_3;
        d_3 = (_e2562 + _e2561);
        let _e2565 = hsv[0u];
        param_516 = _e2565;
        param_517 = 120f;
        let _e2568 = unnamed_2.B_P[93i];
        param_518 = _e2568;
        let _e2571 = unnamed_2.B_P[101i];
        param_519 = _e2571;
        let _e2574 = unnamed_2.B_P[109i];
        param_520 = _e2574;
        let _e2575 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520));
        let _e2576 = d_3;
        d_3 = (_e2576 + _e2575);
        let _e2579 = hsv[0u];
        param_521 = _e2579;
        param_522 = 180f;
        let _e2582 = unnamed_2.B_P[94i];
        param_523 = _e2582;
        let _e2585 = unnamed_2.B_P[102i];
        param_524 = _e2585;
        let _e2588 = unnamed_2.B_P[110i];
        param_525 = _e2588;
        let _e2589 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_521), (&param_522), (&param_523), (&param_524), (&param_525));
        let _e2590 = d_3;
        d_3 = (_e2590 + _e2589);
        let _e2593 = hsv[0u];
        param_526 = _e2593;
        param_527 = 240f;
        let _e2596 = unnamed_2.B_P[95i];
        param_528 = _e2596;
        let _e2599 = unnamed_2.B_P[103i];
        param_529 = _e2599;
        let _e2602 = unnamed_2.B_P[111i];
        param_530 = _e2602;
        let _e2603 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_526), (&param_527), (&param_528), (&param_529), (&param_530));
        let _e2604 = d_3;
        d_3 = (_e2604 + _e2603);
        let _e2607 = hsv[0u];
        param_531 = _e2607;
        param_532 = 280f;
        let _e2610 = unnamed_2.B_P[96i];
        param_533 = _e2610;
        let _e2613 = unnamed_2.B_P[104i];
        param_534 = _e2613;
        let _e2616 = unnamed_2.B_P[112i];
        param_535 = _e2616;
        let _e2617 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_531), (&param_532), (&param_533), (&param_534), (&param_535));
        let _e2618 = d_3;
        d_3 = (_e2618 + _e2617);
        let _e2621 = hsv[0u];
        param_536 = _e2621;
        param_537 = 320f;
        let _e2624 = unnamed_2.B_P[97i];
        param_538 = _e2624;
        let _e2627 = unnamed_2.B_P[105i];
        param_539 = _e2627;
        let _e2630 = unnamed_2.B_P[113i];
        param_540 = _e2630;
        let _e2631 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_536), (&param_537), (&param_538), (&param_539), (&param_540));
        let _e2632 = d_3;
        d_3 = (_e2632 + _e2631);
        let _e2635 = hsv[0u];
        let _e2637 = d_3[0u];
        let _e2638 = sw_2;
        hsv[0u] = fract((_e2635 + (((_e2637 * _e2638) * 30f) / 360f)));
        let _e2646 = hsv[1u];
        let _e2648 = d_3[1u];
        let _e2649 = sw_2;
        hsv[1u] = clamp((_e2646 * (1f + (_e2648 * _e2649))), 0f, 1f);
        let _e2656 = hsv[2u];
        let _e2658 = d_3[2u];
        let _e2659 = sw_2;
        hsv[2u] = clamp((_e2656 * (1f + ((_e2658 * _e2659) * 0.5f))), 0f, 1f);
        let _e2666 = hsv;
        param_541 = _e2666;
        let _e2667 = hsv2rgb_u0028_vf3_u003b((&param_541));
        c_15 = _e2667;
    }
    let _e2668 = withLut;
    if _e2668 {
        let _e2669 = c_15;
        q_8 = ((clamp(_e2669, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2674 = q_8;
        let _e2675 = textureSampleLevel(T_lut, sLin, _e2674, 0f);
        lc_1 = _e2675.xyz;
        let _e2677 = c_15;
        let _e2678 = lc_1;
        let _e2679 = c_15;
        let _e2683 = unnamed_5.B_X.lutAmt;
        o_3 = (_e2677 + ((_e2678 - _e2679) * _e2683));
        let _e2688 = unnamed_5.B_X.lutAmt;
        if (_e2688 > 1f) {
            let _e2690 = o_3;
            yo = dot(_e2690, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2692 = c_15;
            let _e2693 = c_15;
            cc_3 = (_e2692 - vec3(dot(_e2693, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2697 = o_3;
            let _e2698 = yo;
            co = (_e2697 - vec3(_e2698));
            let _e2701 = cc_3;
            n_2 = length(_e2701);
            let _e2703 = n_2;
            if (_e2703 > 0.00001f) {
                let _e2705 = cc_3;
                let _e2706 = n_2;
                u_2 = (_e2705 / vec3(_e2706));
                let _e2709 = lc_1;
                let _e2710 = lc_1;
                let _e2714 = u_2;
                pf = min(dot((_e2709 - vec3(dot(_e2710, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2714), 0f);
                let _e2717 = co;
                let _e2718 = u_2;
                po = dot(_e2717, _e2718);
                let _e2720 = po;
                let _e2721 = pf;
                if (_e2720 < _e2721) {
                    let _e2723 = pf;
                    let _e2724 = po;
                    let _e2726 = u_2;
                    let _e2728 = co;
                    co = (_e2728 + (_e2726 * (_e2723 - _e2724)));
                }
            }
            let _e2730 = yo;
            let _e2731 = co;
            o_3 = (vec3(_e2730) + _e2731);
        }
        let _e2734 = o_3;
        c_15 = clamp(_e2734, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2736 = riskX;
        if (_e2736 > 0f) {
            let _e2738 = c_15;
            param_542 = _e2738;
            let _e2739 = toLin22_u0028_vf3_u003b((&param_542));
            l2_ = _e2739;
            let _e2742 = unnamed_2.B_P[17i];
            if (_e2742 > 0f) {
                let _e2744 = l2_;
                param_543 = _e2744;
                let _e2745 = fuv_4;
                param_544 = _e2745;
                let _e2746 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_543), (&param_544));
                l2_ = _e2746;
            }
            let _e2749 = unnamed_2.B_P[29i];
            if (_e2749 > 0f) {
                let _e2751 = fuv_4;
                param_545 = _e2751;
                let _e2752 = outSize_6;
                param_546 = _e2752;
                let _e2753 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_545), (&param_546));
                let _e2756 = unnamed_2.B_P[34i];
                let _e2758 = l2_;
                l2_ = (_e2758 + (_e2753 * _e2756));
            }
            let _e2760 = riskX;
            let _e2764 = l2_;
            param_547 = _e2764;
            param_548 = (1f - (0.45f * min(_e2760, 1f)));
            let _e2765 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_547), (&param_548));
            param_549 = _e2765;
            let _e2766 = toSrgb22_u0028_vf3_u003b((&param_549));
            c_15 = _e2766;
        }
        let _e2769 = unnamed_2.B_P[14i];
        if (_e2769 > 0f) {
            let _e2771 = c_15;
            param_550 = _e2771;
            let _e2774 = unnamed_5.B_X.imgBlack;
            param_551 = _e2774;
            let _e2775 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_550), (&param_551));
            c_15 = _e2775;
        }
        let _e2778 = unnamed_2.B_P[17i];
        if (_e2778 > 0f) {
            let _e2780 = c_15;
            param_552 = _e2780;
            let _e2781 = flashBurn_u0028_vf3_u003b((&param_552));
            c_15 = _e2781;
        }
    }
    let _e2784 = unnamed_2.B_P[75i];
    let _e2785 = (_e2784 > 0f);
    phi_8892_ = _e2785;
    if !(_e2785) {
        let _e2789 = unnamed_2.B_P[77i];
        phi_8892_ = (_e2789 > 0f);
    }
    let _e2792 = phi_8892_;
    phi_8899_ = _e2792;
    if !(_e2792) {
        let _e2796 = unnamed_2.B_P[79i];
        phi_8899_ = (_e2796 > 0f);
    }
    let _e2799 = phi_8899_;
    if _e2799 {
        let _e2800 = c_15;
        c_15 = max(_e2800, vec3<f32>(0f, 0f, 0f));
        let _e2802 = c_15;
        lq = dot(clamp(_e2802, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2805 = lq;
        shM = pow(clamp((1f - _e2805), 0f, 1f), 1.4f);
        let _e2809 = lq;
        hiM = pow(clamp(_e2809, 0f, 1f), 1.4f);
        let _e2812 = lq;
        mdM = (1f - abs(((2f * _e2812) - 1f)));
        let _e2817 = mdM;
        let _e2818 = mdM;
        let _e2820 = mdM;
        mdM = ((_e2817 * _e2818) * (3f - (2f * _e2820)));
        let _e2826 = unnamed_2.B_P[74i];
        param_553 = (_e2826 / 360f);
        let _e2828 = hue2rgb_u0028_f1_u003b((&param_553));
        sc3_ = _e2828;
        let _e2831 = unnamed_2.B_P[76i];
        param_554 = (_e2831 / 360f);
        let _e2833 = hue2rgb_u0028_f1_u003b((&param_554));
        hc3_ = _e2833;
        let _e2836 = unnamed_2.B_P[78i];
        param_555 = (_e2836 / 360f);
        let _e2838 = hue2rgb_u0028_f1_u003b((&param_555));
        mc3_ = _e2838;
        let _e2839 = c_15;
        let _e2840 = sc3_;
        let _e2845 = unnamed_2.B_P[75i];
        let _e2847 = shM;
        let _e2854 = hc3_;
        let _e2859 = unnamed_2.B_P[77i];
        let _e2861 = hiM;
        let _e2868 = mc3_;
        let _e2873 = unnamed_2.B_P[79i];
        let _e2875 = mdM;
        ct = (((_e2839 * (vec3(1f) + ((_e2840 - vec3(1f)) * min(((_e2845 * 0.9f) * _e2847), 1f)))) * (vec3(1f) + ((_e2854 - vec3(1f)) * min(((_e2859 * 0.4f) * _e2861), 1f)))) * (vec3(1f) + ((_e2868 - vec3(1f)) * min(((_e2873 * 0.7f) * _e2875), 1f))));
        let _e2882 = ct;
        let _e2883 = c_15;
        let _e2885 = ct;
        c_15 = (_e2882 * min((dot(_e2883, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2885, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2893 = unnamed_5.B_X.capOn;
    if (_e2893 > 0.5f) {
        let _e2895 = org;
        lo_1 = dot(_e2895, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2897 = c_15;
        lc_2 = dot(_e2897, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2899 = c_15;
        let _e2900 = lc_2;
        cn3_ = (_e2899 - vec3(_e2900));
        let _e2903 = org;
        let _e2904 = lo_1;
        co_1 = length((_e2903 - vec3(_e2904)));
        let _e2908 = cn3_;
        cn = length(_e2908);
        let _e2910 = cn;
        if (_e2910 > 0.0001f) {
            let _e2912 = lc_2;
            lq_1 = clamp(_e2912, 0f, 1f);
            let _e2914 = lq_1;
            let _e2917 = lq_1;
            let _e2923 = unnamed_5.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2914)) * clamp((_e2917 / 0.4f), 0.2f, 1f)) * _e2923);
            let _e2925 = co_1;
            let _e2928 = unnamed_5.B_X.capY;
            let _e2930 = budget;
            allow = ((_e2925 * _e2928) + _e2930);
            let _e2932 = cn;
            let _e2933 = allow;
            xq = (_e2932 / _e2933);
            let _e2935 = xq;
            if (_e2935 < 0.7f) {
                let _e2937 = xq;
                local_31 = _e2937;
            } else {
                let _e2938 = xq;
                local_31 = (0.7f + (0.3f * tanh(((_e2938 - 0.7f) / 0.3f))));
            }
            let _e2944 = local_31;
            yq = _e2944;
            let _e2945 = lc_2;
            let _e2946 = cn3_;
            let _e2947 = yq;
            let _e2948 = allow;
            let _e2950 = cn;
            c_15 = (vec3(_e2945) + (_e2946 * ((_e2947 * _e2948) / _e2950)));
        }
    }
    let _e2957 = unnamed_5.B_X.curveOn;
    if (_e2957 > 0.5f) {
        let _e2959 = c_15;
        q_9 = clamp(_e2959, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2962 = q_9[0u];
        param_556 = _e2962;
        let _e2963 = tbl_u0028_f1_u003b((&param_556));
        param_557 = 256i;
        let _e2965 = q_9[1u];
        param_558 = _e2965;
        let _e2966 = tbl_1_u0028_i1_u003b_f1_u003b((&param_557), (&param_558));
        param_559 = 512i;
        let _e2968 = q_9[2u];
        param_560 = _e2968;
        let _e2969 = tbl_1_u0028_i1_u003b_f1_u003b((&param_559), (&param_560));
        c_15 = vec3<f32>(_e2963, _e2966, _e2969);
    }
    let _e2971 = fuv_4;
    r_5 = (length((_e2971 - vec2(0.5f))) * 1.4142f);
    let _e2978 = unnamed_2.B_P[16i];
    let _e2980 = r_5;
    let _e2984 = c_15;
    c_15 = (_e2984 * (1f + ((_e2978 * 0.8f) * smoothstep(0.25f, 1f, _e2980))));
    let _e2988 = unnamed_2.B_P[35i];
    if (_e2988 > 0f) {
        let _e2991 = fuv_4[0u];
        let _e2993 = fuv_4[1u];
        let _e2996 = outSize_6;
        let _e2999 = outSize_6[0u];
        let _e3001 = outSize_6[1u];
        dq = ((vec2<f32>(_e2991, (1f - _e2993)) * _e2996) / vec2(max(_e2999, _e3001)));
        let _e3005 = dq;
        let _e3008 = unnamed_5.B_X.dustLod;
        let _e3009 = textureSampleLevel(T_dustT, sDust, _e3005, _e3008);
        D = _e3009;
        let _e3012 = unnamed_2.B_P[35i];
        w1_2 = smoothstep(0f, 0.5f, _e3012);
        let _e3016 = unnamed_2.B_P[35i];
        w2_ = smoothstep(0.3f, 1f, _e3016);
        let _e3019 = D[0u];
        let _e3020 = w1_2;
        let _e3023 = D[1u];
        let _e3024 = w2_;
        lt = clamp(((_e3019 * _e3020) + (_e3023 * _e3024)), 0f, 1f);
        let _e3029 = D[2u];
        let _e3030 = w1_2;
        let _e3033 = D[3u];
        let _e3034 = w2_;
        dkk = clamp(((_e3029 * _e3030) + (_e3033 * _e3034)), 0f, 1f);
        let _e3038 = c_15;
        let _e3039 = lt;
        let _e3042 = unnamed_2.B_P[35i];
        let _e3048 = unnamed_2.B_P[36i];
        c_15 = mix(_e3038, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e3039 * (0.3f + (0.55f * _e3042))) * _e3048)));
        let _e3052 = dkk;
        let _e3055 = unnamed_2.B_P[35i];
        let _e3061 = unnamed_2.B_P[36i];
        let _e3064 = c_15;
        c_15 = (_e3064 * (1f - ((_e3052 * (0.3f + (0.45f * _e3055))) * _e3061)));
    }
    let _e3068 = unnamed_5.B_X.r4_;
    if (_e3068 > 0.5f) {
        let _e3070 = org;
        let _e3071 = org;
        co_2 = (_e3070 - vec3(dot(_e3071, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3075 = c_15;
        cf_1 = clamp(_e3075, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3077 = cf_1;
        let _e3079 = cf_1;
        cf_1 = (_e3079 - vec3(dot(_e3077, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3082 = cf_1;
        let _e3083 = co_2;
        let _e3085 = co_2;
        let _e3086 = co_2;
        keep = clamp((dot(_e3082, _e3083) / max(dot(_e3085, _e3086), 0.0001f)), 0f, 1f);
        let _e3091 = keep;
        let _e3094 = unnamed_5.B_X.r0_;
        let _e3100 = unnamed_2.B_P[23i];
        let _e3103 = unnamed_2.B_P[25i];
        let _e3108 = wide;
        wide = (_e3108 * ((_e3091 * select(1f, 0f, (_e3094 > 0.5f))) * (1f - clamp((_e3100 * _e3103), 0f, 1f))));
    }
    let _e3112 = unnamed_2.B_P[40i];
    if (_e3112 > 0f) {
        let _e3114 = c_15;
        cg = clamp(_e3114, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3116 = cg;
        lum_1 = dot(_e3116, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3118 = dU;
        let _e3119 = outSize_6;
        let _e3124 = unnamed_5.B_X.grainScale;
        posFull = ((_e3118 + (_e3119 * 0.5f)) * _e3124);
        let _e3126 = posFull;
        param_561 = (_e3126 / vec2(1024f));
        let _e3131 = unnamed_5.B_X.grainLod;
        param_562 = _e3131;
        let _e3132 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_561), (&param_562));
        gt = _e3132;
        let _e3134 = gt[0u];
        g3_ = vec3(_e3134);
        let _e3138 = unnamed_2.B_P[43i];
        if (_e3138 > 0f) {
            let _e3142 = unnamed_2.B_P[43i];
            let _e3146 = gt[0u];
            let _e3151 = unnamed_2.B_P[43i];
            let _e3153 = gt;
            g3_ = ((vec3(_e3146) * sqrt((1f - _e3142))) + (_e3153.yzw * sqrt(_e3151)));
        }
        let _e3157 = lum_1;
        param_563 = _e3157;
        let _e3158 = grainCurve_u0028_f1_u003b((&param_563));
        let _e3161 = cg[0u];
        param_564 = _e3161;
        let _e3162 = grainCurve_u0028_f1_u003b((&param_564));
        let _e3164 = cg[1u];
        param_565 = _e3164;
        let _e3165 = grainCurve_u0028_f1_u003b((&param_565));
        let _e3167 = cg[2u];
        param_566 = _e3167;
        let _e3168 = grainCurve_u0028_f1_u003b((&param_566));
        curve = mix(vec3(_e3158), vec3<f32>(_e3162, _e3165, _e3168), vec3(0.85f));
        let _e3174 = unnamed_5.B_X.refLong;
        ampL = clamp(pow((_e3174 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e3178 = g3_;
        let _e3179 = curve;
        let _e3183 = unnamed_2.B_P[40i];
        let _e3185 = ampL;
        let _e3189 = unnamed_5.B_X.grainGain;
        let _e3191 = lum_1;
        param_567 = _e3191;
        let _e3194 = unnamed_2.B_P[47i];
        param_568 = _e3194;
        let _e3197 = unnamed_2.B_P[48i];
        param_569 = _e3197;
        let _e3200 = unnamed_2.B_P[49i];
        param_570 = _e3200;
        let _e3201 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_567), (&param_568), (&param_569), (&param_570));
        let _e3204 = c_15;
        c_15 = (_e3204 + ((_e3178 * _e3179) * ((((_e3183 * 0.117f) * _e3185) * _e3189) * _e3201)));
    }
    let _e3208 = unnamed_2.B_P[71i];
    if (_e3208 > 0f) {
        let _e3210 = c_15;
        cg_1 = clamp(_e3210, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3212 = cg_1;
        lum_2 = dot(_e3212, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3214 = dU;
        let _e3215 = outSize_6;
        let _e3220 = unnamed_5.B_X.grainScale;
        posFull_1 = ((_e3214 + (_e3215 * 0.5f)) * _e3220);
        let _e3222 = posFull_1;
        param_571 = (_e3222 / vec2(1024f));
        let _e3227 = unnamed_5.B_X.dzGrainLod;
        param_572 = _e3227;
        let _e3228 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_571), (&param_572));
        gt_1 = _e3228;
        let _e3231 = unnamed_2.B_P[73i];
        if (_e3231 < 0.5f) {
            local_32 = 2f;
        } else {
            let _e3235 = unnamed_2.B_P[73i];
            local_32 = floor((_e3235 + 0.5f));
        }
        let _e3238 = local_32;
        gmode = _e3238;
        let _e3239 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3239 > 3.5f));
        let _e3242 = gmode;
        if (_e3242 < 1.5f) {
            local_33 = 0.8f;
        } else {
            let _e3244 = gmode;
            let _e3246 = gmode;
            local_33 = select(1f, 1.6f, ((_e3244 > 2.5f) && (_e3246 < 3.5f)));
        }
        let _e3250 = local_33;
        amul = _e3250;
        let _e3251 = colAmt;
        let _e3255 = gt_1[0u];
        let _e3258 = colAmt;
        let _e3260 = gt_1;
        g3_1 = ((vec3(_e3255) * sqrt((1f - _e3251))) + (_e3260.yzw * sqrt(_e3258)));
        let _e3264 = lum_2;
        let _e3268 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3264))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3268))));
        let _e3273 = g3_1;
        let _e3276 = unnamed_2.B_P[71i];
        let _e3278 = amul;
        let _e3282 = unnamed_5.B_X.dzGrainGain;
        let _e3284 = tw_3;
        let _e3287 = c_15;
        c_15 = (_e3287 + (_e3273 * ((((_e3276 * 0.085f) * _e3278) * _e3282) * _e3284)));
    }
    let _e3289 = c_15;
    res = clamp(_e3289, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3291 = frL;
    frC = clamp(_e3291.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3294 = wide;
    let _e3295 = res;
    res = (_e3295 + _e3294);
    let _e3298 = fg.on;
    if _e3298 {
        let _e3299 = res;
        let _e3300 = frC;
        let _e3302 = frL[3u];
        res = mix(_e3299, _e3300, vec3(_e3302));
    }
    let _e3305 = gid;
    let _e3308 = unnamed.TILE;
    let _e3312 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3305) - bitcast<vec2<i32>>(_e3308.xy)), vec4<f32>(_e3312.x, _e3312.y, _e3312.z, 1f));
    return;
}

fn s2lx_u0028_vf3_u003b(c_16: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_573: vec3<f32>;

    let _e474 = (*c_16);
    let _e476 = (*c_16);
    param_573 = abs(_e476);
    let _e478 = s2l_u0028_vf3_u003b((&param_573));
    return (sign(_e474) * _e478);
}

fn srgb2p3_u0028_vf3_u003b(c_17: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_574: vec3<f32>;
    var p_12: vec3<f32>;
    var param_575: f32;
    var param_576: f32;
    var param_577: f32;

    let _e479 = (*c_17);
    param_574 = _e479;
    let _e480 = s2lx_u0028_vf3_u003b((&param_574));
    l_5 = _e480;
    let _e481 = l_5;
    let _e483 = l_5;
    let _e485 = l_5;
    p_12 = vec3<f32>(dot(_e481, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e483, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e485, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e489 = p_12[0u];
    param_575 = clamp(_e489, 0f, 1f);
    let _e491 = l2s1_u0028_f1_u003b((&param_575));
    let _e493 = p_12[1u];
    param_576 = clamp(_e493, 0f, 1f);
    let _e495 = l2s1_u0028_f1_u003b((&param_576));
    let _e497 = p_12[2u];
    param_577 = clamp(_e497, 0f, 1f);
    let _e499 = l2s1_u0028_f1_u003b((&param_577));
    return vec3<f32>(_e491, _e495, _e499);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
