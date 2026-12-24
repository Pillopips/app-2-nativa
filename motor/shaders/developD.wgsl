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

struct BB3_ {
    B_LY: array<vec4<f32>>,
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
@group(0) @binding(11)
var T_ly0_: texture_2d<f32>;
@group(0) @binding(12)
var T_ly1_: texture_2d<f32>;
@group(0) @binding(13)
var T_ly2_: texture_2d<f32>;
@group(0) @binding(14)
var T_ly3_: texture_2d<f32>;
@group(2) @binding(2)
var sDust: sampler;
@group(1) @binding(3)
var<storage> unnamed_3: BB3_;
@group(1) @binding(2)
var<storage> unnamed_4: BB2_;
@group(0) @binding(6)
var T_grainT: texture_2d<f32>;
@group(2) @binding(3)
var sGrain: sampler;
@group(1) @binding(15)
var<storage> unnamed_5: Tablas;
@group(0) @binding(8)
var T_dzGrainT: texture_2d<f32>;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(1)
var<storage> unnamed_6: BB1_;
@group(0) @binding(3)
var T_outSDR: texture_storage_2d<rgba16float,write>;
@group(0) @binding(4)
var T_outBase: texture_storage_2d<rgba16float,write>;
@group(0) @binding(5)
var T_outHDR: texture_storage_2d<rgba16float,write>;
@group(0) @binding(16)
var T_personT: texture_2d<f32>;
@group(0) @binding(15)
var T_maskT: texture_2d<f32>;
@group(0) @binding(2)
var T_lut: texture_3d<f32>;
@group(0) @binding(7)
var T_dustT: texture_2d<f32>;
@group(1) @binding(4)
var<storage> unnamed_7: BB4_;

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e490 = (*a);
    let _e491 = (*b);
    let _e492 = (*c);
    return select(_e490, _e491, _e492);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e489 = (*a_1);
    let _e490 = (*b_1);
    return (_e489 >= _e490);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e497 = (*uv);
    let _e498 = (*cell);
    f = (_e497 - _e498);
    let _e500 = (*cell);
    let _e502 = (*cell);
    let _e504 = (*cell);
    let _e506 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e500, vec2<f32>(127.1f, 311.7f)), dot(_e502, vec2<f32>(269.5f, 183.3f)), dot(_e504, vec2<f32>(419.2f, 371.9f)), dot(_e506, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e512 = f;
    let _e513 = f;
    let _e516 = h;
    param = _e516.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e518 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e518;
    let _e519 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e521 = h;
    f = (mix(_e512, (vec2(1f) - _e513), _e519) + _e521.zw);
    let _e524 = f;
    let _e525 = (*lod);
    let _e526 = textureSampleLevel(T_dzGrainT, sGrain, _e524, _e525);
    return _e526;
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

    let _e514 = (*uv_1);
    cell_1 = floor(_e514);
    let _e516 = (*uv_1);
    let _e517 = cell_1;
    f_1 = (_e516 - _e517);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e520 = f_1[0u];
    if (_e520 < 0.07f) {
        nb[0u] = -1f;
        let _e524 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e524 / 0.07f)));
    } else {
        let _e530 = f_1[0u];
        if (_e530 > 0.93f) {
            nb[0u] = 1f;
            let _e534 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e534) / 0.07f)));
        }
    }
    let _e541 = f_1[1u];
    if (_e541 < 0.07f) {
        nb[1u] = -1f;
        let _e545 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e545 / 0.07f)));
    } else {
        let _e551 = f_1[1u];
        if (_e551 > 0.93f) {
            nb[1u] = 1f;
            let _e555 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e555) / 0.07f)));
        }
    }
    let _e561 = w1_;
    let _e562 = w1_;
    let _e564 = w1_;
    w1_ = ((_e561 * _e562) * (vec2(3f) - (_e564 * 2f)));
    let _e570 = w1_[0u];
    let _e572 = w1_[1u];
    if ((_e570 + _e572) == 0f) {
        let _e575 = (*uv_1);
        param_5 = _e575;
        let _e576 = cell_1;
        param_6 = _e576;
        let _e577 = (*lod_1);
        param_7 = _e577;
        let _e578 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e578;
    }
    let _e579 = w1_;
    w0_ = (vec2(1f) - _e579);
    let _e583 = w0_[0u];
    let _e585 = w0_[1u];
    wa = (_e583 * _e585);
    let _e588 = w1_[0u];
    let _e590 = w0_[1u];
    wb = (_e588 * _e590);
    let _e593 = w0_[0u];
    let _e595 = w1_[1u];
    wc = (_e593 * _e595);
    let _e598 = w1_[0u];
    let _e600 = w1_[1u];
    wd = (_e598 * _e600);
    let _e602 = wa;
    let _e603 = (*uv_1);
    param_8 = _e603;
    let _e604 = cell_1;
    param_9 = _e604;
    let _e605 = (*lod_1);
    param_10 = _e605;
    let _e606 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e606 * _e602);
    let _e608 = wb;
    if (_e608 > 0f) {
        let _e610 = wb;
        let _e611 = cell_1;
        let _e613 = nb[0u];
        let _e616 = (*uv_1);
        param_11 = _e616;
        param_12 = (_e611 + vec2<f32>(_e613, 0f));
        let _e617 = (*lod_1);
        param_13 = _e617;
        let _e618 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e620 = r;
        r = (_e620 + (_e618 * _e610));
    }
    let _e622 = wc;
    if (_e622 > 0f) {
        let _e624 = wc;
        let _e625 = cell_1;
        let _e627 = nb[1u];
        let _e630 = (*uv_1);
        param_14 = _e630;
        param_15 = (_e625 + vec2<f32>(0f, _e627));
        let _e631 = (*lod_1);
        param_16 = _e631;
        let _e632 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e634 = r;
        r = (_e634 + (_e632 * _e624));
    }
    let _e636 = wd;
    if (_e636 > 0f) {
        let _e638 = wd;
        let _e639 = cell_1;
        let _e640 = nb;
        let _e642 = (*uv_1);
        param_17 = _e642;
        param_18 = (_e639 + _e640);
        let _e643 = (*lod_1);
        param_19 = _e643;
        let _e644 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e646 = r;
        r = (_e646 + (_e644 * _e638));
    }
    let _e648 = r;
    let _e649 = wa;
    let _e650 = wa;
    let _e652 = wb;
    let _e653 = wb;
    let _e656 = wc;
    let _e657 = wc;
    let _e660 = wd;
    let _e661 = wd;
    return (_e648 * inverseSqrt(((((_e649 * _e650) + (_e652 * _e653)) + (_e656 * _e657)) + (_e660 * _e661))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e494 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e494));
    let _e497 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e497);
    let _e499 = ws;
    let _e501 = wh;
    wm = max(((1f - _e499) - _e501), 0f);
    let _e504 = (*gs);
    let _e505 = ws;
    let _e507 = (*gm);
    let _e508 = wm;
    let _e511 = (*gh);
    let _e512 = wh;
    return (((_e504 * _e505) + (_e507 * _e508)) + (_e511 * _e512));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e490 = (*l_1);
    x = (clamp(_e490, 0f, 1f) * 32f);
    let _e493 = x;
    i = i32(min(floor(_e493), 31f));
    let _e497 = i;
    let _e500 = unnamed_5.GN[_e497];
    let _e501 = i;
    let _e505 = unnamed_5.GN[(_e501 + 1i)];
    let _e506 = x;
    let _e507 = i;
    return mix(_e500, _e505, (_e506 - f32(_e507)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<bool>;

    let _e497 = (*uv_2);
    let _e498 = (*cell_2);
    f_2 = (_e497 - _e498);
    let _e500 = (*cell_2);
    let _e502 = (*cell_2);
    let _e504 = (*cell_2);
    let _e506 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e500, vec2<f32>(127.1f, 311.7f)), dot(_e502, vec2<f32>(269.5f, 183.3f)), dot(_e504, vec2<f32>(419.2f, 371.9f)), dot(_e506, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e512 = f_2;
    let _e513 = f_2;
    let _e516 = h_1;
    param_20 = _e516.xy;
    param_21 = vec2<f32>(0.5f, 0.5f);
    let _e518 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, 0f);
    param_23 = vec2<f32>(1f, 1f);
    param_24 = _e518;
    let _e519 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_22), (&param_23), (&param_24));
    let _e521 = h_1;
    f_2 = (mix(_e512, (vec2(1f) - _e513), _e519) + _e521.zw);
    let _e524 = f_2;
    let _e525 = (*lod_2);
    let _e526 = textureSampleLevel(T_grainT, sGrain, _e524, _e525);
    return _e526;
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

    let _e514 = (*uv_3);
    cell_3 = floor(_e514);
    let _e516 = (*uv_3);
    let _e517 = cell_3;
    f_3 = (_e516 - _e517);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e520 = f_3[0u];
    if (_e520 < 0.07f) {
        nb_1[0u] = -1f;
        let _e524 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e524 / 0.07f)));
    } else {
        let _e530 = f_3[0u];
        if (_e530 > 0.93f) {
            nb_1[0u] = 1f;
            let _e534 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e534) / 0.07f)));
        }
    }
    let _e541 = f_3[1u];
    if (_e541 < 0.07f) {
        nb_1[1u] = -1f;
        let _e545 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e545 / 0.07f)));
    } else {
        let _e551 = f_3[1u];
        if (_e551 > 0.93f) {
            nb_1[1u] = 1f;
            let _e555 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e555) / 0.07f)));
        }
    }
    let _e561 = w1_1;
    let _e562 = w1_1;
    let _e564 = w1_1;
    w1_1 = ((_e561 * _e562) * (vec2(3f) - (_e564 * 2f)));
    let _e570 = w1_1[0u];
    let _e572 = w1_1[1u];
    if ((_e570 + _e572) == 0f) {
        let _e575 = (*uv_3);
        param_25 = _e575;
        let _e576 = cell_3;
        param_26 = _e576;
        let _e577 = (*lod_3);
        param_27 = _e577;
        let _e578 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
        return _e578;
    }
    let _e579 = w1_1;
    w0_1 = (vec2(1f) - _e579);
    let _e583 = w0_1[0u];
    let _e585 = w0_1[1u];
    wa_1 = (_e583 * _e585);
    let _e588 = w1_1[0u];
    let _e590 = w0_1[1u];
    wb_1 = (_e588 * _e590);
    let _e593 = w0_1[0u];
    let _e595 = w1_1[1u];
    wc_1 = (_e593 * _e595);
    let _e598 = w1_1[0u];
    let _e600 = w1_1[1u];
    wd_1 = (_e598 * _e600);
    let _e602 = wa_1;
    let _e603 = (*uv_3);
    param_28 = _e603;
    let _e604 = cell_3;
    param_29 = _e604;
    let _e605 = (*lod_3);
    param_30 = _e605;
    let _e606 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    r_1 = (_e606 * _e602);
    let _e608 = wb_1;
    if (_e608 > 0f) {
        let _e610 = wb_1;
        let _e611 = cell_3;
        let _e613 = nb_1[0u];
        let _e616 = (*uv_3);
        param_31 = _e616;
        param_32 = (_e611 + vec2<f32>(_e613, 0f));
        let _e617 = (*lod_3);
        param_33 = _e617;
        let _e618 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        let _e620 = r_1;
        r_1 = (_e620 + (_e618 * _e610));
    }
    let _e622 = wc_1;
    if (_e622 > 0f) {
        let _e624 = wc_1;
        let _e625 = cell_3;
        let _e627 = nb_1[1u];
        let _e630 = (*uv_3);
        param_34 = _e630;
        param_35 = (_e625 + vec2<f32>(0f, _e627));
        let _e631 = (*lod_3);
        param_36 = _e631;
        let _e632 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
        let _e634 = r_1;
        r_1 = (_e634 + (_e632 * _e624));
    }
    let _e636 = wd_1;
    if (_e636 > 0f) {
        let _e638 = wd_1;
        let _e639 = cell_3;
        let _e640 = nb_1;
        let _e642 = (*uv_3);
        param_37 = _e642;
        param_38 = (_e639 + _e640);
        let _e643 = (*lod_3);
        param_39 = _e643;
        let _e644 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e646 = r_1;
        r_1 = (_e646 + (_e644 * _e638));
    }
    let _e648 = r_1;
    let _e649 = wa_1;
    let _e650 = wa_1;
    let _e652 = wb_1;
    let _e653 = wb_1;
    let _e656 = wc_1;
    let _e657 = wc_1;
    let _e660 = wd_1;
    let _e661 = wd_1;
    return (_e648 * inverseSqrt(((((_e649 * _e650) + (_e652 * _e653)) + (_e656 * _e657)) + (_e660 * _e661))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e491 = (*v);
    x_1 = (clamp(_e491, 0f, 1f) * 255f);
    let _e494 = x_1;
    i_1 = i32(min(floor(_e494), 254f));
    let _e498 = (*_ix_T);
    let _e499 = i_1;
    let _e503 = unnamed_4.B_CRV[(_e498 + _e499)];
    let _e504 = (*_ix_T);
    let _e505 = i_1;
    let _e510 = unnamed_4.B_CRV[(_e504 + (_e505 + 1i))];
    let _e511 = x_1;
    let _e512 = i_1;
    return mix(_e503, _e510, (_e511 - f32(_e512)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e490 = (*v_1);
    x_2 = (clamp(_e490, 0f, 1f) * 255f);
    let _e493 = x_2;
    i_2 = i32(min(floor(_e493), 254f));
    let _e497 = i_2;
    let _e500 = unnamed_4.B_CRV[_e497];
    let _e501 = i_2;
    let _e505 = unnamed_4.B_CRV[(_e501 + 1i)];
    let _e506 = x_2;
    let _e507 = i_2;
    return mix(_e500, _e505, (_e506 - f32(_e507)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e489 = (*h_2);
    p = (abs(((fract((vec3(_e489) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e499 = p;
    return clamp(_e499, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e491 = (*c_1)[0u];
    let _e493 = K;
    let _e499 = K[3u];
    p_1 = abs(((fract((vec3(_e491) + _e493.xyz)) * 6f) - vec3(_e499)));
    let _e504 = (*c_1)[2u];
    let _e506 = K[0u];
    let _e508 = p_1;
    let _e510 = K[0u];
    let _e515 = (*c_1)[1u];
    return (mix(vec3(_e506), clamp((_e508 - vec3(_e510)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e515)) * _e504);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e491 = (*h_3);
    let _e493 = (*center);
    a_2 = (((_e491 * 360f) - _e493) + 180f);
    let _e496 = a_2;
    let _e497 = a_2;
    m = (_e496 - (360f * floor((_e497 / 360f))));
    let _e502 = m;
    return abs((_e502 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_40: f32;
    var param_41: f32;

    let _e495 = (*hue);
    param_40 = _e495;
    let _e496 = (*cen);
    param_41 = _e496;
    let _e497 = hueDist_u0028_f1_u003b_f1_u003b((&param_40), (&param_41));
    w = max((1f - (_e497 / 40f)), 0f);
    let _e501 = w;
    let _e502 = w;
    let _e504 = w;
    w = ((_e501 * _e502) * (3f - (2f * _e504)));
    let _e508 = w;
    let _e509 = (*dh);
    let _e510 = (*ds);
    let _e511 = (*dl);
    return (vec3<f32>(_e509, _e510, _e511) * _e508);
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
    let _e496 = (*c_2)[1u];
    let _e498 = (*c_2)[2u];
    if (_e496 >= _e498) {
        let _e501 = (*c_2)[1u];
        let _e503 = (*c_2)[2u];
        let _e505 = K_1[0u];
        let _e507 = K_1[1u];
        local = vec4<f32>(_e501, _e503, _e505, _e507);
    } else {
        let _e510 = (*c_2)[2u];
        let _e512 = (*c_2)[1u];
        let _e514 = K_1[3u];
        let _e516 = K_1[2u];
        local = vec4<f32>(_e510, _e512, _e514, _e516);
    }
    let _e518 = local;
    p_2 = _e518;
    let _e520 = (*c_2)[0u];
    let _e522 = p_2[0u];
    if (_e520 >= _e522) {
        let _e525 = (*c_2)[0u];
        let _e527 = p_2[1u];
        let _e529 = p_2[2u];
        let _e531 = p_2[0u];
        local_1 = vec4<f32>(_e525, _e527, _e529, _e531);
    } else {
        let _e534 = p_2[0u];
        let _e536 = p_2[1u];
        let _e538 = p_2[3u];
        let _e540 = (*c_2)[0u];
        local_1 = vec4<f32>(_e534, _e536, _e538, _e540);
    }
    let _e542 = local_1;
    q = _e542;
    let _e544 = q[0u];
    let _e546 = q[3u];
    let _e548 = q[1u];
    d = (_e544 - min(_e546, _e548));
    e = 0.0000000001f;
    let _e552 = q[2u];
    let _e554 = q[3u];
    let _e556 = q[1u];
    let _e558 = d;
    let _e560 = e;
    let _e565 = d;
    let _e567 = q[0u];
    let _e568 = e;
    let _e572 = q[0u];
    return vec3<f32>(abs((_e552 + ((_e554 - _e556) / ((6f * _e558) + _e560)))), (_e565 / (_e567 + _e568)), _e572);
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

    let _e501 = (*rgbIn);
    rgb = clamp(_e501, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e503 = rgb;
    y = dot(_e503, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e506 = rgb[2u];
    let _e507 = y;
    let _e511 = rgb[0u];
    let _e512 = y;
    cc = vec2<f32>(((_e506 - _e507) * 0.564f), ((_e511 - _e512) * 0.713f));
    let _e516 = cc;
    let _e518 = (*skinRange);
    q_1 = ((_e516 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e518)));
    let _e522 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e522)));
    let _e527 = rgb[0u];
    let _e529 = rgb[1u];
    let _e531 = rgb[2u];
    mx = max(_e527, max(_e529, _e531));
    let _e535 = rgb[0u];
    let _e537 = rgb[1u];
    let _e539 = rgb[2u];
    mn = min(_e535, min(_e537, _e539));
    let _e542 = mx;
    let _e543 = mn;
    let _e545 = mx;
    sat = ((_e542 - _e543) / max(_e545, 0.001f));
    let _e548 = sat;
    let _e550 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e548) * (1f - smoothstep(0.52f, 0.7f, _e550)));
    let _e555 = rgb[1u];
    let _e557 = rgb[2u];
    let _e560 = rgb[0u];
    let _e562 = rgb[2u];
    hr = ((_e555 - _e557) / max((_e560 - _e562), 0.001f));
    let _e566 = hr;
    let _e568 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e566) * (1f - smoothstep(0.52f, 0.66f, _e568)));
    let _e573 = rgb[0u];
    let _e575 = rgb[1u];
    let _e579 = rgb[1u];
    let _e581 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e573 - _e575)) * smoothstep(-0.01f, 0.04f, (_e579 - _e581)));
    let _e585 = e_1;
    let _e586 = sw;
    let _e588 = hw;
    let _e590 = ord;
    return (((_e585 * _e586) * _e588) * _e590);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e496 = (*lod_4);
    let _e499 = (*size);
    o = (vec2((exp2(_e496) * 0.6f)) / _e499);
    let _e502 = (*lod_4);
    let _e503 = (*blurScale);
    l_2 = max((_e502 - _e503), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e506 = (*uv_4);
    let _e507 = l_2;
    let _e508 = textureSampleLevel(T_blurT, sLin, _e506, _e507);
    let _e510 = z;
    let _e511 = u;
    s = (clamp(_e508.xyz, _e510, _e511) * 0.4f);
    let _e514 = (*uv_4);
    let _e516 = o[0u];
    let _e519 = l_2;
    let _e520 = textureSampleLevel(T_blurT, sLin, (_e514 + vec2<f32>(_e516, 0f)), _e519);
    let _e522 = z;
    let _e523 = u;
    let _e526 = s;
    s = (_e526 + (clamp(_e520.xyz, _e522, _e523) * 0.15f));
    let _e528 = (*uv_4);
    let _e530 = o[0u];
    let _e533 = l_2;
    let _e534 = textureSampleLevel(T_blurT, sLin, (_e528 - vec2<f32>(_e530, 0f)), _e533);
    let _e536 = z;
    let _e537 = u;
    let _e540 = s;
    s = (_e540 + (clamp(_e534.xyz, _e536, _e537) * 0.15f));
    let _e542 = (*uv_4);
    let _e544 = o[1u];
    let _e547 = l_2;
    let _e548 = textureSampleLevel(T_blurT, sLin, (_e542 + vec2<f32>(0f, _e544)), _e547);
    let _e550 = z;
    let _e551 = u;
    let _e554 = s;
    s = (_e554 + (clamp(_e548.xyz, _e550, _e551) * 0.15f));
    let _e556 = (*uv_4);
    let _e558 = o[1u];
    let _e561 = l_2;
    let _e562 = textureSampleLevel(T_blurT, sLin, (_e556 - vec2<f32>(0f, _e558)), _e561);
    let _e564 = z;
    let _e565 = u;
    let _e568 = s;
    s = (_e568 + (clamp(_e562.xyz, _e564, _e565) * 0.15f));
    let _e570 = s;
    return _e570;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_42: vec3<f32>;
    var param_43: f32;

    let _e492 = (*rgb_1);
    y_1 = dot(clamp(_e492, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e495 = (*rgb_1);
    param_42 = _e495;
    let _e496 = (*skinRange_1);
    param_43 = _e496;
    let _e497 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_42), (&param_43));
    let _e498 = y_1;
    let _e501 = y_1;
    return ((_e497 * smoothstep(0.07f, 0.2f, _e498)) * (1f - smoothstep(0.93f, 1f, _e501)));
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
    var phi_6820_: bool;

    let _e515 = unnamed_2.B_P[12i];
    let _e517 = (abs(_e515) > 0.001f);
    phi_6820_ = _e517;
    if _e517 {
        let _e518 = (*skinGain);
        let _e520 = (*skinReg);
        phi_6820_ = ((_e518 > 0f) || (_e520 > 0.5f));
    }
    let _e524 = phi_6820_;
    if !(_e524) {
        let _e526 = (*c_3);
        return _e526;
    }
    let _e529 = unnamed_2.B_P[13i];
    rng = _e529;
    let _e530 = (*c_3);
    param_44 = _e530;
    let _e531 = rng;
    param_45 = _e531;
    let _e532 = skinMask_u0028_vf3_u003b_f1_u003b((&param_44), (&param_45));
    sk = _e532;
    let _e533 = (*skinReg);
    if (_e533 > 0.5f) {
        let _e535 = (*regMask);
        let _e537 = sk;
        sk = (_e537 * smoothstep(0.08f, 0.55f, _e535));
    } else {
        let _e539 = (*skinGain);
        let _e540 = sk;
        sk = (_e540 * _e539);
    }
    let _e542 = sk;
    let _e544 = (*skinReg);
    if ((_e542 > 0f) && (_e544 < 0.5f)) {
        let _e548 = (*size_1)[0u];
        let _e550 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e548, _e550) * 0.008f)), 2f, 8f);
        let _e555 = (*uv_5);
        param_46 = _e555;
        let _e556 = lod_5;
        param_47 = _e556;
        let _e557 = (*size_1);
        param_48 = _e557;
        let _e558 = (*blurScale_1);
        param_49 = _e558;
        let _e559 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_46), (&param_47), (&param_48), (&param_49));
        param_50 = _e559;
        let _e560 = rng;
        param_51 = _e560;
        let _e561 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
        let _e563 = sk;
        sk = (_e563 * smoothstep(0.03f, 0.4f, _e561));
    }
    let _e565 = sk;
    if (_e565 > 0f) {
        let _e567 = (*c_3);
        yy = dot(_e567, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e569 = (*c_3);
        I = dot(_e569, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e571 = (*c_3);
        Q = dot(_e571, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e575 = unnamed_2.B_P[12i];
        let _e578 = sk;
        ang = ((-(_e575) * 0.32f) * _e578);
        let _e580 = ang;
        ca = cos(_e580);
        let _e582 = ang;
        sa = sin(_e582);
        let _e584 = I;
        let _e585 = ca;
        let _e587 = Q;
        let _e588 = sa;
        I2_ = ((_e584 * _e585) - (_e587 * _e588));
        let _e591 = I;
        let _e592 = sa;
        let _e594 = Q;
        let _e595 = ca;
        Q2_ = ((_e591 * _e592) + (_e594 * _e595));
        let _e598 = yy;
        let _e599 = I2_;
        let _e602 = Q2_;
        let _e605 = yy;
        let _e606 = I2_;
        let _e609 = Q2_;
        let _e612 = yy;
        let _e613 = I2_;
        let _e616 = Q2_;
        (*c_3) = max(vec3<f32>(((_e598 + (0.956f * _e599)) + (0.621f * _e602)), ((_e605 - (0.272f * _e606)) - (0.647f * _e609)), ((_e612 - (1.106f * _e613)) + (1.703f * _e616))), vec3<f32>(0f, 0f, 0f));
    }
    let _e621 = (*c_3);
    return _e621;
}

fn flashBurn_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e489 = (*c_4);
    gl2_ = dot(_e489, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e491 = (*c_4);
    let _e492 = gl2_;
    let _e494 = gl2_;
    let _e499 = unnamed_2.B_P[17i];
    let _e503 = unnamed_2.B_P[19i];
    return mix(_e491, vec3(_e492), vec3((((smoothstep(0.7f, 1.05f, _e494) * 0.55f) * _e499) * _e503)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_5: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_52: f32;

    let _e494 = unnamed_2.B_P[14i];
    let _e495 = (*imgBlack);
    fd = (_e494 * clamp((1f - (_e495 / 0.14f)), 0.3f, 1f));
    let _e502 = unnamed_2.B_P[74i];
    param_52 = (_e502 / 360f);
    let _e504 = hue2rgb_u0028_f1_u003b((&param_52));
    let _e508 = unnamed_2.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e504 * 1.15f), vec3((clamp(_e508, 0f, 1f) * 0.8f)));
    let _e513 = (*c_5);
    let _e514 = fd;
    let _e518 = fd;
    let _e520 = (*c_5);
    let _e526 = fog;
    return ((_e513 * (1f - (_e514 * 0.04f))) + ((pow(clamp((vec3(1f) - _e520), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e518 * 0.17f)) * _e526));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e490 = (*a_3);
    let _e491 = (*b_2);
    let _e492 = (*c_6);
    return select(_e490, _e491, _e492);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e489 = (*a_4);
    let _e490 = (*b_3);
    return (_e489 >= _e490);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e488 = (*c_7);
    return pow(max(_e488, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e494 = (*x_3)[0u];
    let _e496 = (*x_3)[1u];
    let _e498 = (*x_3)[2u];
    m_1 = max(_e494, max(_e496, _e498));
    let _e501 = m_1;
    let _e502 = (*knee);
    if (_e501 <= _e502) {
        let _e504 = (*x_3);
        return _e504;
    }
    let _e505 = (*knee);
    a_5 = max((1f - _e505), 0.001f);
    let _e508 = (*knee);
    let _e509 = a_5;
    let _e510 = m_1;
    let _e511 = (*knee);
    let _e513 = a_5;
    m2_ = (_e508 + (_e509 * tanh(((_e510 - _e511) / _e513))));
    let _e518 = (*x_3);
    let _e519 = m2_;
    let _e520 = m_1;
    y_2 = (_e518 * (_e519 / _e520));
    let _e523 = y_2;
    let _e524 = m2_;
    let _e526 = m_1;
    return mix(_e523, vec3(_e524), vec3(smoothstep(1f, 2.2f, _e526)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e488 = (*c_8);
    return pow(max(_e488, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_53: f32;

    let _e491 = (*hueDeg);
    param_53 = fract((_e491 / 360f));
    let _e494 = hue2rgb_u0028_f1_u003b((&param_53));
    col = _e494;
    let _e495 = col;
    let _e497 = col;
    let _e498 = (*L);
    col = mix((_e495 * vec3<f32>(1f, 0.55f, 0.45f)), _e497, vec3(smoothstep(0.05f, 0.6f, _e498)));
    let _e502 = col;
    let _e503 = (*L);
    return mix(_e502, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e503))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e490 = (*p_3)[0u];
    let _e492 = (*p_3)[1u];
    let _e494 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e490, _e492, _e494) * 0.1031f));
    let _e498 = p3_;
    let _e499 = p3_;
    let _e504 = p3_;
    p3_ = (_e504 + vec3(dot(_e498, (_e499.yzx + vec3(33.33f)))));
    let _e508 = p3_[0u];
    let _e510 = p3_[1u];
    let _e513 = p3_[2u];
    return fract(((_e508 + _e510) * _e513));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_54: vec2<f32>;

    let _e490 = (*c_9);
    let _e491 = (*seed);
    param_54 = (_e490 + vec2(_e491));
    let _e494 = dl_hash12_u0028_vf2_u003b((&param_54));
    return ((_e494 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e489 = (*d_1);
    let _e490 = (*d_1);
    t = max(0f, (1f - ((_e489 * _e490) * 0.25f)));
    let _e495 = t;
    let _e496 = t;
    return (_e495 * _e496);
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

    let _e507 = (*p_4);
    i_3 = floor(_e507);
    let _e509 = (*p_4);
    let _e510 = i_3;
    f_4 = (_e509 - _e510);
    let _e512 = (*sigma);
    let _e514 = (*sigma);
    inv = (1f / ((2f * _e512) * _e514));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e517 = k;
        if (_e517 < 4i) {
            let _e520 = f_4[0u];
            let _e521 = k;
            dx = (_e520 - f32((_e521 - 1i)));
            let _e526 = f_4[1u];
            let _e527 = k;
            dy = (_e526 - f32((_e527 - 1i)));
            let _e531 = k;
            let _e532 = dx;
            let _e534 = dx;
            let _e536 = inv;
            let _e539 = dx;
            param_55 = _e539;
            let _e540 = dl_win_u0028_f1_u003b((&param_55));
            wx[_e531] = (exp(((-(_e532) * _e534) * _e536)) * _e540);
            let _e543 = k;
            let _e544 = dy;
            let _e546 = dy;
            let _e548 = inv;
            let _e551 = dy;
            param_56 = _e551;
            let _e552 = dl_win_u0028_f1_u003b((&param_56));
            wy[_e543] = (exp(((-(_e544) * _e546) * _e548)) * _e552);
            let _e555 = k;
            let _e557 = wx[_e555];
            let _e558 = k;
            let _e560 = wx[_e558];
            let _e562 = nx;
            nx = (_e562 + (_e557 * _e560));
            let _e564 = k;
            let _e566 = wy[_e564];
            let _e567 = k;
            let _e569 = wy[_e567];
            let _e571 = ny;
            ny = (_e571 + (_e566 * _e569));
            continue;
        } else {
            break;
        }
        continuing {
            let _e573 = k;
            k = (_e573 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e575 = y_3;
        if (_e575 < 4i) {
            x_4 = 0i;
            loop {
                let _e577 = x_4;
                if (_e577 < 4i) {
                    let _e579 = x_4;
                    let _e581 = wx[_e579];
                    let _e582 = y_3;
                    let _e584 = wy[_e582];
                    let _e586 = i_3;
                    let _e587 = x_4;
                    let _e590 = y_3;
                    param_57 = (_e586 + vec2<f32>(f32((_e587 - 1i)), f32((_e590 - 1i))));
                    let _e595 = (*seed_1);
                    param_58 = _e595;
                    let _e596 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_57), (&param_58));
                    let _e598 = acc;
                    acc = (_e598 + ((_e581 * _e584) * _e596));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e600 = x_4;
                    x_4 = (_e600 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e602 = y_3;
            y_3 = (_e602 + 1i);
        }
    }
    let _e604 = acc;
    let _e605 = nx;
    let _e606 = ny;
    return (_e604 / sqrt((_e605 * _e606)));
}

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_538_: bool;

    j = 0i;
    loop {
        let _e490 = j;
        let _e491 = (_e490 < 3i);
        phi_538_ = _e491;
        if _e491 {
            let _e492 = j;
            let _e496 = unnamed_1.AZAR[(_e492 * 40i)];
            let _e497 = (*semilla);
            phi_538_ = (_e496 != _e497);
        }
        let _e500 = phi_538_;
        if _e500 {
            let _e501 = j;
            j = (_e501 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e503 = j;
    let _e506 = (*n);
    let _e512 = unnamed_1.AZAR[(((_e503 * 40i) + 1i) + i32((_e506 + 0.5f)))];
    return _e512;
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

    let _e652 = (*fuvDown)[0u];
    let _e654 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e652, (1f - _e654));
    let _e658 = (*outSize)[0u];
    let _e660 = (*outSize)[1u];
    mx_1 = max(_e658, _e660);
    let _e662 = (*leakSeed);
    if (_e662 > 0.5f) {
        let _e664 = (*leakSeed);
        param_59 = _e664;
        param_60 = 0f;
        let _e665 = azar_u0028_f1_u003b_f1_u003b((&param_59), (&param_60));
        let _e666 = (*leakSeed);
        param_61 = _e666;
        param_62 = 1f;
        let _e667 = azar_u0028_f1_u003b_f1_u003b((&param_61), (&param_62));
        local_2 = (vec2<f32>(_e665, _e667) * 60f);
    } else {
        local_2 = vec2<f32>(0f, 0f);
    }
    let _e670 = local_2;
    sv = _e670;
    let _e671 = (*outSize);
    let _e673 = mx_1;
    hx = ((_e671 * 0.5f) / vec2(_e673));
    let _e676 = fuv;
    let _e679 = (*outSize);
    let _e681 = mx_1;
    Q_1 = (((_e676 - vec2(0.5f)) * _e679) / vec2(_e681));
    let _e684 = (*leakType);
    ty = i32((_e684 + 0.5f));
    let _e687 = (*leakAngle);
    a0_ = (_e687 * 0.017453292f);
    let _e689 = a0_;
    let _e691 = a0_;
    dir = vec2<f32>(cos(_e689), -(sin(_e691)));
    let _e696 = dir[1u];
    let _e699 = dir[0u];
    per = vec2<f32>(-(_e696), _e699);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e701 = ty;
    if (_e701 == 0i) {
        i_4 = 0i;
        loop {
            let _e703 = i_4;
            if (_e703 < 2i) {
                let _e705 = i_4;
                fi = f32(_e705);
                let _e707 = a0_;
                let _e708 = fi;
                ang_1 = (_e707 + (_e708 * 2.4f));
                let _e711 = ang_1;
                let _e713 = ang_1;
                dr = vec2<f32>(cos(_e711), -(sin(_e713)));
                let _e717 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e717 * 0.6f));
                let _e720 = fuv;
                let _e721 = sc;
                let _e723 = (*outSize);
                let _e725 = mx_1;
                q_2 = (((_e720 - _e721) * _e723) / vec2(_e725));
                let _e728 = q_2;
                dist = length(_e728);
                let _e730 = q_2;
                let _e732 = dr[1u];
                let _e735 = dr[0u];
                along = dot(_e730, vec2<f32>(-(_e732), _e735));
                let _e738 = q_2;
                let _e739 = dr;
                radial = dot(_e738, _e739);
                let _e741 = q_2;
                let _e745 = fi;
                let _e749 = sv;
                let _e751 = fi;
                param_63 = ((((_e741 * 3f) + vec2(11f)) + vec2((_e745 * 17f))) + _e749);
                param_64 = 0.9f;
                param_65 = (5f + _e751);
                let _e753 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_63), (&param_64), (&param_65));
                n1_ = _e753;
                let _e754 = along;
                let _e756 = radial;
                let _e759 = fi;
                let _e763 = sv;
                let _e765 = fi;
                param_66 = ((vec2<f32>((_e754 * 5f), (_e756 * 0.8f)) + vec2((_e759 * 13f))) + _e763);
                param_67 = 0.8f;
                param_68 = (9f + _e765);
                let _e767 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_66), (&param_67), (&param_68));
                streak = _e767;
                let _e768 = dist;
                prof = exp((-(_e768) * 2.7f));
                let _e772 = prof;
                let _e773 = n1_;
                let _e778 = streak;
                let _e783 = (*leak);
                let _e786 = fi;
                L_1 = (((((_e772 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e773)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e778)))) * _e783) * 1.4f) / (1f + (0.9f * _e786)));
                let _e790 = (*leakHue);
                let _e791 = fi;
                let _e794 = L_1;
                param_69 = _e794;
                param_70 = (_e790 + (_e791 * 28f));
                let _e795 = leakColor_u0028_f1_u003b_f1_u003b((&param_69), (&param_70));
                param_71 = _e795;
                let _e796 = toLin22_u0028_vf3_u003b((&param_71));
                let _e797 = L_1;
                let _e800 = acc_1;
                acc_1 = (_e800 + ((_e796 * _e797) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e802 = i_4;
                i_4 = (_e802 + 1i);
            }
        }
    } else {
        let _e804 = ty;
        if (_e804 == 1i) {
            let _e807 = hx[0u];
            let _e809 = dir[0u];
            let _e814 = hx[1u];
            let _e816 = dir[1u];
            tt = min((_e807 / max(abs(_e809), 0.001f)), (_e814 / max(abs(_e816), 0.001f)));
            let _e821 = dir;
            let _e822 = tt;
            sc_1 = ((_e821 * _e822) * 1.02f);
            let _e825 = Q_1;
            let _e826 = sc_1;
            dist_1 = length((_e825 - _e826));
            let _e829 = Q_1;
            let _e833 = sv;
            param_72 = (((_e829 * 2.4f) + vec2(7f)) + _e833);
            param_73 = 0.9f;
            param_74 = 21f;
            let _e835 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
            n1_1 = _e835;
            let _e836 = dist_1;
            let _e841 = n1_1;
            let _e846 = (*leak);
            L_2 = (((exp(-(pow((_e836 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e841)))) * _e846) * 1.7f);
            let _e849 = L_2;
            param_75 = _e849;
            let _e850 = (*leakHue);
            param_76 = _e850;
            let _e851 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
            param_77 = _e851;
            let _e852 = toLin22_u0028_vf3_u003b((&param_77));
            let _e853 = L_2;
            let _e856 = acc_1;
            acc_1 = (_e856 + ((_e852 * _e853) * 0.8f));
        } else {
            let _e858 = ty;
            if (_e858 == 2i) {
                let _e860 = Q_1;
                let _e861 = dir;
                sp = dot(_e860, _e861);
                let _e863 = Q_1;
                let _e864 = per;
                tp = dot(_e863, _e864);
                let _e866 = sp;
                z1_ = ((_e866 - 0.27f) / 0.085f);
                let _e869 = sp;
                z2_ = ((_e869 - 0.27f) / 0.34f);
                let _e872 = z1_;
                let _e874 = z1_;
                let _e877 = z2_;
                let _e879 = z2_;
                band = (exp((-(_e872) * _e874)) + (0.35f * exp((-(_e877) * _e879))));
                let _e884 = tp;
                let _e889 = sv;
                param_78 = ((vec2<f32>((_e884 * 3.2f), 0.5f) + vec2(31f)) + _e889);
                param_79 = 0.8f;
                param_80 = 31f;
                let _e891 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
                v_2 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e891)));
                let _e895 = band;
                let _e896 = v_2;
                let _e898 = tp;
                let _e903 = (*leak);
                L_3 = ((((_e895 * _e896) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e898)))) * _e903) * 1.4f);
                let _e906 = (*leakHue);
                let _e907 = sp;
                let _e910 = L_3;
                param_81 = _e910;
                param_82 = (_e906 + (14f * _e907));
                let _e911 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
                param_83 = _e911;
                let _e912 = toLin22_u0028_vf3_u003b((&param_83));
                let _e913 = L_3;
                let _e916 = acc_1;
                acc_1 = (_e916 + ((_e912 * _e913) * 0.8f));
            } else {
                let _e918 = ty;
                if (_e918 == 3i) {
                    let _e921 = hx[0u];
                    let _e923 = dir[0u];
                    let _e928 = hx[1u];
                    let _e930 = dir[1u];
                    tt_1 = min((_e921 / max(abs(_e923), 0.001f)), (_e928 / max(abs(_e930), 0.001f)));
                    let _e935 = dir;
                    let _e936 = tt_1;
                    sc_2 = ((_e935 * _e936) * 1.05f);
                    let _e939 = dir;
                    ax = -(_e939);
                    let _e941 = Q_1;
                    let _e942 = sc_2;
                    r_2 = (_e941 - _e942);
                    let _e944 = r_2;
                    let _e945 = ax;
                    along_1 = dot(_e944, _e945);
                    let _e947 = r_2;
                    let _e949 = ax[1u];
                    let _e952 = ax[0u];
                    lat = dot(_e947, vec2<f32>(-(_e949), _e952));
                    let _e955 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e955, 0f)));
                    let _e959 = lat;
                    let _e961 = along_1;
                    let _e966 = sv;
                    param_84 = ((vec2<f32>((_e959 * 7f), (_e961 * 2f)) + vec2(41f)) + _e966);
                    param_85 = 0.8f;
                    param_86 = 33f;
                    let _e968 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                    n1_2 = _e968;
                    let _e969 = lat;
                    let _e970 = w_1;
                    zl = (_e969 / _e970);
                    let _e972 = zl;
                    let _e974 = zl;
                    let _e977 = along_1;
                    let _e983 = along_1;
                    let _e986 = n1_2;
                    let _e991 = (*leak);
                    L_4 = (((((exp((-(_e972) * _e974)) * exp((-(max(_e977, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e983)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e986)))) * _e991) * 2f);
                    let _e994 = (*leakHue);
                    let _e995 = along_1;
                    let _e998 = L_4;
                    param_87 = _e998;
                    param_88 = (_e994 + (20f * _e995));
                    let _e999 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                    param_89 = _e999;
                    let _e1000 = toLin22_u0028_vf3_u003b((&param_89));
                    let _e1001 = L_4;
                    let _e1004 = acc_1;
                    acc_1 = (_e1004 + ((_e1000 * _e1001) * 0.8f));
                } else {
                    let _e1006 = ty;
                    if (_e1006 == 4i) {
                        let _e1008 = Q_1;
                        let _e1009 = dir;
                        let _e1011 = dir;
                        let _e1013 = hx;
                        sp_1 = (dot(_e1008, _e1009) / max(dot(abs(_e1011), _e1013), 0.001f));
                        let _e1017 = Q_1;
                        let _e1021 = sv;
                        param_90 = (((_e1017 * 1.7f) + vec2(3f)) + _e1021);
                        param_91 = 1f;
                        param_92 = 41f;
                        let _e1023 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                        n1_3 = _e1023;
                        let _e1024 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1024);
                        let _e1026 = sm;
                        let _e1027 = sm;
                        let _e1029 = n1_3;
                        let _e1034 = (*leak);
                        L_5 = ((((_e1026 * _e1027) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1029)))) * _e1034) * 1.15f);
                        let _e1037 = (*leakHue);
                        let _e1038 = sp_1;
                        let _e1041 = L_5;
                        param_93 = _e1041;
                        param_94 = (_e1037 + (22f * _e1038));
                        let _e1042 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                        param_95 = _e1042;
                        let _e1043 = toLin22_u0028_vf3_u003b((&param_95));
                        let _e1044 = L_5;
                        let _e1047 = acc_1;
                        acc_1 = (_e1047 + ((_e1043 * _e1044) * 0.8f));
                    } else {
                        let _e1049 = ty;
                        if (_e1049 == 6i) {
                            let _e1051 = (*leakSeed);
                            s_1 = (_e1051 + 1f);
                            let _e1053 = (*leakSeed);
                            param_96 = _e1053;
                            param_97 = 2f;
                            let _e1054 = azar_u0028_f1_u003b_f1_u003b((&param_96), (&param_97));
                            ns = (1i + i32(floor((_e1054 * 2.999f))));
                            i_5 = 0i;
                            loop {
                                let _e1059 = i_5;
                                if (_e1059 < 3i) {
                                    let _e1061 = i_5;
                                    let _e1062 = ns;
                                    if (_e1061 >= _e1062) {
                                        break;
                                    }
                                    let _e1064 = i_5;
                                    fi_1 = f32(_e1064);
                                    let _e1066 = fi_1;
                                    k_1 = (10f * _e1066);
                                    let _e1068 = a0_;
                                    let _e1069 = k_1;
                                    let _e1072 = (*leakSeed);
                                    param_98 = _e1072;
                                    param_99 = (3f + (1.2f * _e1069));
                                    let _e1073 = azar_u0028_f1_u003b_f1_u003b((&param_98), (&param_99));
                                    let _e1077 = fi_1;
                                    let _e1078 = k_1;
                                    let _e1081 = (*leakSeed);
                                    param_100 = _e1081;
                                    param_101 = (4f + (1.2f * _e1078));
                                    let _e1082 = azar_u0028_f1_u003b_f1_u003b((&param_100), (&param_101));
                                    ang_2 = ((_e1068 + ((_e1073 - 0.5f) * 5.4f)) + (_e1077 * (1.5f + (1.8f * _e1082))));
                                    let _e1087 = ang_2;
                                    let _e1089 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1087), -(sin(_e1089)));
                                    let _e1094 = hx[0u];
                                    let _e1096 = dr_1[0u];
                                    let _e1101 = hx[1u];
                                    let _e1103 = dr_1[1u];
                                    tt_2 = min((_e1094 / max(abs(_e1096), 0.001f)), (_e1101 / max(abs(_e1103), 0.001f)));
                                    let _e1108 = dr_1;
                                    let _e1109 = tt_2;
                                    let _e1111 = k_1;
                                    let _e1114 = (*leakSeed);
                                    param_102 = _e1114;
                                    param_103 = (5f + (1.2f * _e1111));
                                    let _e1115 = azar_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                                    sc_3 = ((_e1108 * _e1109) * mix(0.8f, 1.14f, _e1115));
                                    let _e1118 = k_1;
                                    let _e1121 = (*leakSeed);
                                    param_104 = _e1121;
                                    param_105 = (6f + (1.2f * _e1118));
                                    let _e1122 = azar_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    phi = (_e1122 * 6.2832f);
                                    let _e1124 = k_1;
                                    let _e1127 = (*leakSeed);
                                    param_106 = _e1127;
                                    param_107 = (7f + (1.2f * _e1124));
                                    let _e1128 = azar_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    st = _e1128;
                                    let _e1129 = phi;
                                    let _e1131 = phi;
                                    e1_ = vec2<f32>(cos(_e1129), sin(_e1131));
                                    let _e1135 = e1_[1u];
                                    let _e1138 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1135), _e1138);
                                    let _e1140 = k_1;
                                    let _e1143 = (*leakSeed);
                                    param_108 = _e1143;
                                    param_109 = (8f + (1.2f * _e1140));
                                    let _e1144 = azar_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    ra = mix(0.12f, 0.52f, _e1144);
                                    let _e1146 = ra;
                                    let _e1147 = k_1;
                                    let _e1150 = (*leakSeed);
                                    param_110 = _e1150;
                                    param_111 = (9f + (1.2f * _e1147));
                                    let _e1151 = azar_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    rb = (_e1146 * mix(0.22f, 1f, _e1151));
                                    let _e1154 = st;
                                    let _e1156 = st;
                                    if ((_e1154 > 0.34f) && (_e1156 < 0.67f)) {
                                        let _e1159 = k_1;
                                        let _e1162 = (*leakSeed);
                                        param_112 = _e1162;
                                        param_113 = (10f + (1.2f * _e1159));
                                        let _e1163 = azar_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                        ra = mix(0.55f, 1.1f, _e1163);
                                        let _e1165 = k_1;
                                        let _e1168 = (*leakSeed);
                                        param_114 = _e1168;
                                        param_115 = (11f + (1.2f * _e1165));
                                        let _e1169 = azar_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                        rb = mix(0.035f, 0.11f, _e1169);
                                    }
                                    let _e1171 = Q_1;
                                    let _e1172 = sc_3;
                                    q_3 = (_e1171 - _e1172);
                                    let _e1174 = q_3;
                                    let _e1175 = e1_;
                                    let _e1177 = ra;
                                    uu = (dot(_e1174, _e1175) / _e1177);
                                    let _e1179 = q_3;
                                    let _e1180 = e2_;
                                    let _e1182 = rb;
                                    vv = (dot(_e1179, _e1180) / _e1182);
                                    let _e1184 = uu;
                                    let _e1185 = uu;
                                    let _e1187 = vv;
                                    let _e1188 = vv;
                                    d2_ = ((_e1184 * _e1185) + (_e1187 * _e1188));
                                    let _e1191 = d2_;
                                    lobe = exp((-(pow(_e1191, 0.8f)) * 1.3f));
                                    let _e1196 = st;
                                    if (_e1196 >= 0.67f) {
                                        let _e1198 = k_1;
                                        let _e1201 = (*leakSeed);
                                        param_116 = _e1201;
                                        param_117 = (12f + (1.2f * _e1198));
                                        let _e1202 = azar_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                        R = mix(0.22f, 0.42f, _e1202);
                                        let _e1204 = d2_;
                                        let _e1206 = ra;
                                        let _e1208 = R;
                                        zr = (((sqrt(_e1204) * _e1206) - _e1208) / 0.05f);
                                        let _e1211 = lobe;
                                        let _e1213 = zr;
                                        let _e1215 = zr;
                                        let _e1219 = d2_;
                                        lobe = ((0.8f * _e1211) + ((0.5f * exp((-(_e1213) * _e1215))) * exp((-(_e1219) * 0.25f))));
                                    }
                                    let _e1225 = uu;
                                    let _e1227 = vv;
                                    let _e1232 = fi_1;
                                    let _e1236 = sv;
                                    let _e1238 = fi_1;
                                    param_118 = (((vec2<f32>((_e1225 * 2.2f), (_e1227 * 3.4f)) + vec2(60f)) + vec2((_e1232 * 9f))) + _e1236);
                                    param_119 = 0.85f;
                                    param_120 = (61f + (_e1238 * 7f));
                                    let _e1241 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_118), (&param_119), (&param_120));
                                    n1_4 = _e1241;
                                    let _e1242 = k_1;
                                    let _e1245 = (*leakSeed);
                                    param_121 = _e1245;
                                    param_122 = (13f + (1.2f * _e1242));
                                    let _e1246 = azar_u0028_f1_u003b_f1_u003b((&param_121), (&param_122));
                                    let _e1248 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1246) / (1f + (0.55f * _e1248)));
                                    let _e1252 = lobe;
                                    let _e1253 = n1_4;
                                    let _e1258 = amp;
                                    let _e1260 = (*leak);
                                    L_6 = ((((_e1252 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1253)))) * _e1258) * _e1260) * 1.7f);
                                    let _e1263 = (*leakHue);
                                    let _e1264 = k_1;
                                    let _e1267 = (*leakSeed);
                                    param_123 = _e1267;
                                    param_124 = (14f + (1.2f * _e1264));
                                    let _e1268 = azar_u0028_f1_u003b_f1_u003b((&param_123), (&param_124));
                                    hue_1 = (_e1263 + ((_e1268 - 0.5f) * 80f));
                                    let _e1272 = L_6;
                                    param_125 = _e1272;
                                    let _e1273 = hue_1;
                                    param_126 = _e1273;
                                    let _e1274 = leakColor_u0028_f1_u003b_f1_u003b((&param_125), (&param_126));
                                    param_127 = _e1274;
                                    let _e1275 = toLin22_u0028_vf3_u003b((&param_127));
                                    let _e1276 = L_6;
                                    let _e1279 = acc_1;
                                    acc_1 = (_e1279 + ((_e1275 * _e1276) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1281 = i_5;
                                    i_5 = (_e1281 + 1i);
                                }
                            }
                        } else {
                            let _e1284 = hx[0u];
                            let _e1286 = Q_1[0u];
                            let _e1290 = hx[1u];
                            let _e1292 = Q_1[1u];
                            e_2 = min((_e1284 - abs(_e1286)), (_e1290 - abs(_e1292)));
                            let _e1297 = Q_1[1u];
                            let _e1299 = Q_1[0u];
                            an = atan2(_e1297, _e1299);
                            let _e1301 = Q_1;
                            let _e1302 = Q_1;
                            ud = (_e1301 / vec2(max(length(_e1302), 0.001f)));
                            let _e1307 = ud;
                            let _e1309 = e_2;
                            let _e1311 = e_2;
                            let _e1318 = sv;
                            param_128 = ((((_e1307 * 2.4f) + vec2<f32>((_e1309 * 4f), (-(_e1311) * 2.6f))) + vec2(17f)) + _e1318);
                            param_129 = 0.8f;
                            param_130 = 51f;
                            let _e1320 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_128), (&param_129), (&param_130));
                            n1_5 = _e1320;
                            let _e1321 = Q_1;
                            let _e1325 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1321 + vec2(0.0001f))), _e1325), -1f, 1f)));
                            let _e1330 = e_2;
                            let _e1335 = n1_5;
                            let _e1340 = side;
                            let _e1342 = (*leak);
                            L_7 = ((((exp((-(max(_e1330, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1335)))) * _e1340) * _e1342) * 1.15f);
                            let _e1345 = (*leakHue);
                            let _e1346 = an;
                            let _e1350 = L_7;
                            param_131 = _e1350;
                            param_132 = (_e1345 + (30f * sin(_e1346)));
                            let _e1351 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                            param_133 = _e1351;
                            let _e1352 = toLin22_u0028_vf3_u003b((&param_133));
                            let _e1353 = L_7;
                            let _e1356 = acc_1;
                            acc_1 = (_e1356 + ((_e1352 * _e1353) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1358 = acc_1;
    return _e1358;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_134: vec2<f32>;
    var param_135: vec2<f32>;
    var param_136: f32;
    var param_137: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e496 = (*fuvDown_1);
    param_134 = _e496;
    let _e497 = (*outSize_1);
    param_135 = _e497;
    let _e500 = unnamed_2.B_P[29i];
    param_136 = _e500;
    let _e503 = unnamed_2.B_P[32i];
    param_137 = _e503;
    let _e506 = unnamed_2.B_P[33i];
    param_138 = _e506;
    let _e509 = unnamed_2.B_P[31i];
    param_139 = _e509;
    let _e512 = unnamed_2.B_P[30i];
    param_140 = _e512;
    let _e513 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
    return _e513;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e493 = (*fuv_1);
    fr = (length((_e493 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e497 = fr;
    let _e500 = unnamed_2.B_P[18i];
    fo = exp(-(pow((_e497 / (0.35f + (0.65f * _e500))), 2f)));
    let _e507 = (*lin);
    fl = pow(max(_e507, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e510 = (*lin);
    let _e513 = unnamed_2.B_P[17i];
    let _e515 = fo;
    let _e520 = fl;
    let _e523 = unnamed_2.B_P[17i];
    let _e525 = fo;
    o_1 = ((_e510 * (1f - ((0.8f * _e513) * (1f - _e515)))) + (_e520 * ((2.3f * _e523) * _e525)));
    let _e529 = (*lin);
    let _e530 = o_1;
    let _e533 = unnamed_2.B_P[19i];
    return mix(_e529, _e530, vec3(_e533));
}

fn lyLum_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> f32 {
    let _e488 = (*c_10);
    return dot(_e488, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_141: vec3<f32>;
    var n_1: f32;
    var x_5: f32;

    let _e492 = (*c_11);
    param_141 = _e492;
    let _e493 = lyLum_u0028_vf3_u003b((&param_141));
    l_3 = _e493;
    let _e495 = (*c_11)[0u];
    let _e497 = (*c_11)[1u];
    let _e499 = (*c_11)[2u];
    n_1 = min(_e495, min(_e497, _e499));
    let _e503 = (*c_11)[0u];
    let _e505 = (*c_11)[1u];
    let _e507 = (*c_11)[2u];
    x_5 = max(_e503, max(_e505, _e507));
    let _e510 = n_1;
    if (_e510 < 0f) {
        let _e512 = l_3;
        let _e513 = (*c_11);
        let _e514 = l_3;
        let _e517 = l_3;
        let _e519 = l_3;
        let _e520 = n_1;
        (*c_11) = (vec3(_e512) + (((_e513 - vec3(_e514)) * _e517) / vec3(max((_e519 - _e520), 0.00001f))));
    }
    let _e527 = x_5;
    if (_e527 > 1f) {
        let _e529 = l_3;
        let _e530 = (*c_11);
        let _e531 = l_3;
        let _e534 = l_3;
        let _e537 = x_5;
        let _e538 = l_3;
        (*c_11) = (vec3(_e529) + (((_e530 - vec3(_e531)) * (1f - _e534)) / vec3(max((_e537 - _e538), 0.00001f))));
    }
    let _e545 = (*c_11);
    return _e545;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_12: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_142: vec3<f32>;
    var param_143: vec3<f32>;

    let _e491 = (*c_12);
    let _e492 = (*l_4);
    let _e493 = (*c_12);
    param_142 = _e493;
    let _e494 = lyLum_u0028_vf3_u003b((&param_142));
    param_143 = (_e491 + vec3((_e492 - _e494)));
    let _e498 = lyClip_u0028_vf3_u003b((&param_143));
    return _e498;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_144: vec3<f32>;
    var param_145: vec3<f32>;
    var param_146: f32;
    var param_147: vec3<f32>;
    var param_148: vec3<f32>;
    var param_149: f32;

    let _e497 = (*m_2);
    if (_e497 == 1i) {
        let _e499 = (*B);
        let _e500 = (*S);
        return (_e499 * _e500);
    }
    let _e502 = (*m_2);
    if (_e502 == 2i) {
        let _e504 = (*B);
        let _e507 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e504) * (vec3(1f) - _e507)));
    }
    let _e513 = (*m_2);
    if (_e513 == 3i) {
        let _e515 = (*B);
        let _e517 = (*S);
        let _e519 = (*B);
        let _e523 = (*S);
        let _e529 = (*B);
        return mix(((_e515 * 2f) * _e517), (vec3(1f) - (((vec3(1f) - _e519) * 2f) * (vec3(1f) - _e523))), step(vec3(0.5f), _e529));
    }
    let _e533 = (*m_2);
    if (_e533 == 4i) {
        let _e535 = (*B);
        let _e539 = (*B);
        let _e543 = (*B);
        let _e545 = (*B);
        let _e548 = (*B);
        D = mix((((((_e535 * 16f) - vec3(12f)) * _e539) + vec3(4f)) * _e543), sqrt(max(_e545, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e548));
        let _e552 = (*B);
        let _e553 = (*S);
        let _e557 = (*B);
        let _e559 = (*B);
        let _e564 = (*B);
        let _e565 = (*S);
        let _e569 = D;
        let _e570 = (*B);
        let _e574 = (*S);
        return mix((_e552 - (((vec3(1f) - (_e553 * 2f)) * _e557) * (vec3(1f) - _e559))), (_e564 + (((_e565 * 2f) - vec3(1f)) * (_e569 - _e570))), step(vec3(0.5f), _e574));
    }
    let _e578 = (*m_2);
    if (_e578 == 5i) {
        let _e580 = (*B);
        let _e582 = (*S);
        let _e584 = (*B);
        let _e588 = (*S);
        let _e594 = (*S);
        return mix(((_e580 * 2f) * _e582), (vec3(1f) - (((vec3(1f) - _e584) * 2f) * (vec3(1f) - _e588))), step(vec3(0.5f), _e594));
    }
    let _e598 = (*m_2);
    if (_e598 == 6i) {
        let _e600 = (*B);
        let _e601 = (*S);
        return min(_e600, _e601);
    }
    let _e603 = (*m_2);
    if (_e603 == 7i) {
        let _e605 = (*B);
        let _e606 = (*S);
        return max(_e605, _e606);
    }
    let _e608 = (*m_2);
    if (_e608 == 8i) {
        let _e610 = (*B);
        let _e611 = (*S);
        return min((_e610 / max((vec3(1f) - _e611), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e617 = (*m_2);
    if (_e617 == 9i) {
        let _e619 = (*B);
        let _e622 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e619) / max(_e622, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e628 = (*m_2);
    if (_e628 == 10i) {
        let _e630 = (*B);
        let _e631 = (*S);
        return abs((_e630 - _e631));
    }
    let _e634 = (*m_2);
    if (_e634 == 11i) {
        let _e636 = (*B);
        let _e637 = (*S);
        let _e639 = (*B);
        let _e641 = (*S);
        return ((_e636 + _e637) - ((_e639 * 2f) * _e641));
    }
    let _e644 = (*m_2);
    if (_e644 == 12i) {
        let _e646 = (*B);
        let _e647 = (*S);
        return min((_e646 + _e647), vec3<f32>(1f, 1f, 1f));
    }
    let _e650 = (*m_2);
    if (_e650 == 13i) {
        let _e652 = (*B);
        param_144 = _e652;
        let _e653 = lyLum_u0028_vf3_u003b((&param_144));
        let _e654 = (*S);
        param_145 = _e654;
        param_146 = _e653;
        let _e655 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_145), (&param_146));
        return _e655;
    }
    let _e656 = (*m_2);
    if (_e656 == 14i) {
        let _e658 = (*S);
        param_147 = _e658;
        let _e659 = lyLum_u0028_vf3_u003b((&param_147));
        let _e660 = (*B);
        param_148 = _e660;
        param_149 = _e659;
        let _e661 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_148), (&param_149));
        return _e661;
    }
    let _e662 = (*S);
    return _e662;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_6: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e490 = (*i_6);
    if (_e490 == 0i) {
        let _e492 = (*uv_6);
        let _e493 = (*lod_6);
        let _e494 = textureSampleLevel(T_ly0_, sDust, _e492, _e493);
        return _e494;
    }
    let _e495 = (*i_6);
    if (_e495 == 1i) {
        let _e497 = (*uv_6);
        let _e498 = (*lod_6);
        let _e499 = textureSampleLevel(T_ly1_, sDust, _e497, _e498);
        return _e499;
    }
    let _e500 = (*i_6);
    if (_e500 == 2i) {
        let _e502 = (*uv_6);
        let _e503 = (*lod_6);
        let _e504 = textureSampleLevel(T_ly2_, sDust, _e502, _e503);
        return _e504;
    }
    let _e505 = (*uv_6);
    let _e506 = (*lod_6);
    let _e507 = textureSampleLevel(T_ly3_, sDust, _e505, _e506);
    return _e507;
}

fn l2s1_u0028_f1_u003b(v_3: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e489 = (*v_3);
    if (_e489 <= 0.0031308f) {
        let _e491 = (*v_3);
        local_3 = (_e491 * 12.92f);
    } else {
        let _e493 = (*v_3);
        local_3 = ((1.055f * pow(_e493, 0.41666666f)) - 0.055f);
    }
    let _e497 = local_3;
    return _e497;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_150: f32;
    var param_151: f32;
    var param_152: f32;

    let _e492 = (*v_4)[0u];
    param_150 = max(_e492, 0f);
    let _e494 = l2s1_u0028_f1_u003b((&param_150));
    let _e496 = (*v_4)[1u];
    param_151 = max(_e496, 0f);
    let _e498 = l2s1_u0028_f1_u003b((&param_151));
    let _e500 = (*v_4)[2u];
    param_152 = max(_e500, 0f);
    let _e502 = l2s1_u0028_f1_u003b((&param_152));
    return vec3<f32>(_e494, _e498, _e502);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e490 = (*r_3);
    (*r_3) = clamp(_e490, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e492 = (*r_3);
    l_5 = dot(_e492, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e494 = l_5;
    let _e496 = (*r_3);
    let _e497 = l_5;
    let _e500 = (*k_2);
    return clamp((vec3(_e494) + ((_e496 - vec3(_e497)) * _e500)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e491 = (*y_4);
    l_6 = log2((max(_e491, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e496 = l_6;
    let _e497 = (*contrast);
    y2_ = (exp2((_e496 * _e497)) * 0.18f);
    let _e501 = y2_;
    return (max((_e501 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    let _e489 = (*e_3);
    let _e490 = (*k_3);
    let _e491 = (*e_3);
    return (_e489 / (vec3(1f) + (_e491 * _e490)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e489 = (*y_5);
    let _e490 = (*k_4);
    let _e491 = (*y_5);
    return (_e489 / (vec3(1f) - (clamp(_e491, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e490)));
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_6: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e489 = (*a_6);
    let _e490 = (*b_4);
    return (_e489 <= _e490);
}

fn s2l_u0028_vf3_u003b(c_13: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_153: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: vec3<f32>;
    var param_156: vec3<f32>;
    var param_157: vec3<bool>;

    let _e495 = (*c_13);
    lo = (_e495 / vec3(12.92f));
    let _e498 = (*c_13);
    hi = pow(((max(_e498, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e505 = (*c_13);
    param_153 = _e505;
    param_154 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e506 = c_le_u0028_vf3_u003b_vf3_u003b((&param_153), (&param_154));
    let _e507 = hi;
    param_155 = _e507;
    let _e508 = lo;
    param_156 = _e508;
    param_157 = _e506;
    let _e509 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_155), (&param_156), (&param_157));
    return _e509;
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_14: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_2: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
    var B_1: vec3<f32>;
    var param_158: vec3<f32>;
    var T: vec3<f32>;
    var param_159: vec3<f32>;
    var k_5: f32;
    var E: vec3<f32>;
    var param_160: vec3<f32>;
    var param_161: f32;
    var param_162: vec3<f32>;
    var param_163: f32;
    var r_4: vec3<f32>;
    var param_164: vec3<f32>;
    var param_165: f32;
    var param_166: vec3<f32>;
    var param_167: f32;
    var param_168: vec3<f32>;
    var param_169: f32;
    var k_6: f32;
    var sky: vec3<f32>;
    var Ti: vec3<f32>;
    var param_170: vec3<f32>;
    var param_171: f32;
    var inside: vec3<f32>;
    var param_172: vec3<f32>;
    var param_173: f32;
    var outside: vec3<f32>;
    var param_174: vec3<f32>;
    var param_175: f32;
    var E_1: vec3<f32>;
    var param_176: vec3<f32>;
    var param_177: f32;
    var param_178: vec3<f32>;
    var param_179: f32;
    var param_180: vec3<f32>;
    var param_181: f32;
    var param_182: vec3<f32>;
    var param_183: f32;
    var param_184: vec3<f32>;
    var param_185: f32;
    var H: vec3<f32>;
    var param_186: vec3<f32>;
    var param_187: f32;
    var param_188: vec3<f32>;
    var param_189: f32;
    var b2_: vec3<f32>;
    var param_190: vec3<f32>;
    var t2_: vec3<f32>;
    var param_191: vec3<f32>;
    var param_192: vec3<f32>;
    var param_193: vec3<f32>;

    let _e543 = (*c_14);
    param_158 = clamp(_e543, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e545 = s2l_u0028_vf3_u003b((&param_158));
    B_1 = _e545;
    let _e546 = (*S_1);
    param_159 = clamp(_e546, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e548 = s2l_u0028_vf3_u003b((&param_159));
    T = _e548;
    let _e549 = (*mode);
    let _e551 = (*mode);
    if ((_e549 == 15i) || (_e551 == 16i)) {
        let _e554 = (*mode);
        k_5 = select(0.55f, 0.82f, (_e554 == 15i));
        let _e557 = B_1;
        param_160 = _e557;
        let _e558 = k_5;
        param_161 = _e558;
        let _e559 = deExpand_u0028_vf3_u003b_f1_u003b((&param_160), (&param_161));
        let _e561 = (*Dp)[2u];
        let _e564 = T;
        param_162 = _e564;
        let _e565 = k_5;
        param_163 = _e565;
        let _e566 = deExpand_u0028_vf3_u003b_f1_u003b((&param_162), (&param_163));
        let _e568 = (*Dp)[1u];
        let _e571 = (*w_2);
        E = ((_e559 * exp2(_e561)) + ((_e566 * exp2(_e568)) * _e571));
        let _e574 = E;
        param_164 = _e574;
        let _e575 = k_5;
        param_165 = _e575;
        let _e576 = deCompress_u0028_vf3_u003b_f1_u003b((&param_164), (&param_165));
        let _e577 = (*mode);
        param_166 = _e576;
        param_167 = select(1.2544f, 1.12f, (_e577 == 15i));
        let _e580 = dePrint_u0028_vf3_u003b_f1_u003b((&param_166), (&param_167));
        r_4 = _e580;
        let _e581 = (*mode);
        let _e584 = r_4;
        param_168 = _e584;
        param_169 = select(1.232f, 1.12f, (_e581 == 15i));
        let _e585 = deSat_u0028_vf3_u003b_f1_u003b((&param_168), (&param_169));
        r_4 = _e585;
    } else {
        let _e586 = (*mode);
        if (_e586 == 22i) {
            k_6 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e588 = T;
            param_170 = _e588;
            let _e589 = k_6;
            param_171 = _e589;
            let _e590 = deExpand_u0028_vf3_u003b_f1_u003b((&param_170), (&param_171));
            let _e591 = (*w_2);
            Ti = (_e590 * _e591);
            let _e593 = B_1;
            param_172 = _e593;
            let _e594 = k_6;
            param_173 = _e594;
            let _e595 = deExpand_u0028_vf3_u003b_f1_u003b((&param_172), (&param_173));
            let _e597 = (*Dp)[2u];
            let _e601 = Ti;
            let _e603 = (*Dp)[1u];
            inside = ((_e595 * exp2((-2f + _e597))) + (_e601 * exp2((-0.25f + _e603))));
            let _e608 = sky;
            param_174 = _e608;
            let _e609 = k_6;
            param_175 = _e609;
            let _e610 = deExpand_u0028_vf3_u003b_f1_u003b((&param_174), (&param_175));
            let _e611 = Ti;
            let _e613 = (*Dp)[1u];
            outside = (_e610 + (_e611 * exp2((-2.5f + _e613))));
            let _e618 = outside;
            let _e619 = inside;
            let _e620 = (*pm);
            E_1 = mix(_e618, _e619, vec3(clamp(_e620, 0f, 1f)));
            let _e624 = E_1;
            param_176 = _e624;
            let _e625 = k_6;
            param_177 = _e625;
            let _e626 = deCompress_u0028_vf3_u003b_f1_u003b((&param_176), (&param_177));
            param_178 = _e626;
            param_179 = 1.15f;
            let _e627 = dePrint_u0028_vf3_u003b_f1_u003b((&param_178), (&param_179));
            param_180 = _e627;
            param_181 = 1.1f;
            let _e628 = deSat_u0028_vf3_u003b_f1_u003b((&param_180), (&param_181));
            r_4 = _e628;
        } else {
            let _e629 = (*mode);
            if (_e629 == 17i) {
                let _e631 = B_1;
                let _e632 = T;
                let _e634 = (*Dp)[1u];
                let _e641 = (*w_2);
                r_4 = (_e631 * (vec3(1f) + ((clamp((_e632 * exp2((_e634 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e641)));
                let _e646 = r_4;
                param_182 = clamp(_e646, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_183 = 1.064f;
                let _e648 = dePrint_u0028_vf3_u003b_f1_u003b((&param_182), (&param_183));
                param_184 = _e648;
                param_185 = 1.12f;
                let _e649 = deSat_u0028_vf3_u003b_f1_u003b((&param_184), (&param_185));
                r_4 = _e649;
            } else {
                let _e650 = (*mode);
                if (_e650 == 18i) {
                    let _e652 = B_1;
                    let _e654 = T;
                    let _e656 = B_1;
                    let _e657 = T;
                    H = (((_e652 * 2f) * _e654) / max((_e656 + _e657), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e661 = B_1;
                    let _e662 = H;
                    let _e663 = (*w_2);
                    param_186 = mix(_e661, _e662, vec3(_e663));
                    param_187 = 1.12f;
                    let _e666 = dePrint_u0028_vf3_u003b_f1_u003b((&param_186), (&param_187));
                    param_188 = _e666;
                    param_189 = 1.12f;
                    let _e667 = deSat_u0028_vf3_u003b_f1_u003b((&param_188), (&param_189));
                    r_4 = _e667;
                } else {
                    let _e668 = (*c_14);
                    param_190 = _e668;
                    let _e669 = toLin22_u0028_vf3_u003b((&param_190));
                    let _e671 = (*Dp)[2u];
                    b2_ = (_e669 * exp2(_e671));
                    let _e674 = (*S_1);
                    param_191 = clamp(_e674, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e676 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e678 = (*Dp)[1u];
                    t2_ = (_e676 * exp2(_e678));
                    let _e681 = (*mode);
                    if (_e681 == 19i) {
                        let _e683 = b2_;
                        let _e684 = b2_;
                        let _e685 = t2_;
                        let _e688 = (*w_2);
                        r_4 = mix(_e683, ((_e684 + _e685) * 0.5f), vec3(_e688));
                    } else {
                        let _e691 = (*mode);
                        if (_e691 == 20i) {
                            let _e693 = b2_;
                            let _e694 = b2_;
                            let _e695 = t2_;
                            let _e697 = (*w_2);
                            r_4 = mix(_e693, max(_e694, _e695), vec3(_e697));
                        } else {
                            let _e700 = b2_;
                            let _e701 = b2_;
                            let _e702 = t2_;
                            let _e704 = (*w_2);
                            r_4 = mix(_e700, min(_e701, _e702), vec3(_e704));
                        }
                    }
                    let _e707 = r_4;
                    param_192 = _e707;
                    let _e708 = toSrgb22_u0028_vf3_u003b((&param_192));
                    return _e708;
                }
            }
        }
    }
    let _e709 = r_4;
    param_193 = _e709;
    let _e710 = l2s_u0028_vf3_u003b((&param_193));
    return _e710;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_7: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e490 = (*i_7);
    if (_e490 == 0i) {
        let _e492 = (*uv_7);
        let _e493 = (*lod_7);
        let _e494 = textureSampleLevel(T_ly0_, sLin, _e492, _e493);
        return _e494;
    }
    let _e495 = (*i_7);
    if (_e495 == 1i) {
        let _e497 = (*uv_7);
        let _e498 = (*lod_7);
        let _e499 = textureSampleLevel(T_ly1_, sLin, _e497, _e498);
        return _e499;
    }
    let _e500 = (*i_7);
    if (_e500 == 2i) {
        let _e502 = (*uv_7);
        let _e503 = (*lod_7);
        let _e504 = textureSampleLevel(T_ly2_, sLin, _e502, _e503);
        return _e504;
    }
    let _e505 = (*uv_7);
    let _e506 = (*lod_7);
    let _e507 = textureSampleLevel(T_ly3_, sLin, _e505, _e506);
    return _e507;
}

fn applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b(c_15: ptr<function, vec3<f32>>, fuvDown_2: ptr<function, vec2<f32>>, stage: ptr<function, i32>, outSize_2: ptr<function, vec2<f32>>, dustLod: ptr<function, f32>, pm_1: ptr<function, f32>) -> vec3<f32> {
    var fuv_2: vec2<f32>;
    var nl: i32;
    var i_8: i32;
    var A: vec4<f32>;
    var kind: i32;
    var mode_1: i32;
    var op: f32;
    var Bp: vec4<f32>;
    var Cp: vec4<f32>;
    var Dp_1: vec4<f32>;
    var Bc: vec3<f32>;
    var S_2: vec3<f32>;
    var a_7: f32;
    var sz: vec2<f32>;
    var q_4: vec2<f32>;
    var cs: f32;
    var sn: f32;
    var s0_: f32;
    var lp: vec2<f32>;
    var lod_8: f32;
    var tuv: vec2<f32>;
    var T_1: vec4<f32>;
    var param_194: i32;
    var param_195: vec2<f32>;
    var param_196: f32;
    var e_4: f32;
    var cov: f32;
    var param_197: i32;
    var param_198: vec3<f32>;
    var param_199: vec3<f32>;
    var param_200: f32;
    var param_201: vec4<f32>;
    var param_202: f32;
    var L_8: vec3<f32>;
    var param_203: vec2<f32>;
    var param_204: vec2<f32>;
    var param_205: f32;
    var param_206: f32;
    var param_207: f32;
    var param_208: f32;
    var param_209: f32;
    var param_210: vec3<f32>;
    var param_211: i32;
    var param_212: vec2<f32>;
    var param_213: f32;
    var D_1: vec4<f32>;
    var param_214: i32;
    var param_215: vec2<f32>;
    var param_216: f32;
    var amt: f32;
    var w1_2: f32;
    var w2_: f32;
    var lt: f32;
    var dk: f32;
    var param_217: i32;
    var param_218: vec3<f32>;
    var param_219: vec3<f32>;
    var param_220: i32;
    var param_221: vec3<f32>;
    var param_222: vec3<f32>;

    let _e554 = (*fuvDown_2)[0u];
    let _e556 = (*fuvDown_2)[1u];
    fuv_2 = vec2<f32>(_e554, (1f - _e556));
    let _e562 = unnamed_3.B_LY[0i][0u];
    nl = i32((_e562 + 0.5f));
    i_8 = 0i;
    loop {
        let _e565 = i_8;
        if (_e565 < 4i) {
            let _e567 = i_8;
            let _e568 = nl;
            if (_e567 >= _e568) {
                break;
            }
            let _e570 = i_8;
            let _e574 = unnamed_3.B_LY[(1i + _e570)];
            A = _e574;
            let _e576 = A[3u];
            let _e579 = (*stage);
            if (i32((_e576 + 0.5f)) != _e579) {
                continue;
            }
            let _e582 = A[0u];
            kind = i32((_e582 + 0.5f));
            let _e586 = A[2u];
            mode_1 = i32((_e586 + 0.5f));
            let _e590 = A[1u];
            op = _e590;
            let _e591 = i_8;
            let _e595 = unnamed_3.B_LY[(5i + _e591)];
            Bp = _e595;
            let _e596 = i_8;
            let _e600 = unnamed_3.B_LY[(9i + _e596)];
            Cp = _e600;
            let _e601 = i_8;
            let _e605 = unnamed_3.B_LY[(13i + _e601)];
            Dp_1 = _e605;
            let _e606 = (*c_15);
            Bc = clamp(_e606, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e608 = kind;
            if (_e608 == 0i) {
                let _e610 = Cp;
                sz = _e610.zw;
                let _e612 = fuv_2;
                let _e615 = (*outSize_2);
                let _e617 = Bp;
                let _e619 = (*outSize_2);
                q_4 = (((_e612 - vec2(0.5f)) * _e615) - (_e617.zw * _e619));
                let _e623 = Bp[1u];
                cs = cos(_e623);
                let _e626 = Bp[1u];
                sn = sin(_e626);
                let _e628 = cs;
                let _e630 = q_4[0u];
                let _e632 = sn;
                let _e634 = q_4[1u];
                let _e637 = sn;
                let _e640 = q_4[0u];
                let _e642 = cs;
                let _e644 = q_4[1u];
                q_4 = vec2<f32>(((_e628 * _e630) + (_e632 * _e634)), ((-(_e637) * _e640) + (_e642 * _e644)));
                let _e649 = (*outSize_2)[0u];
                let _e651 = sz[0u];
                let _e654 = (*outSize_2)[1u];
                let _e656 = sz[1u];
                let _e660 = Bp[0u];
                s0_ = (max((_e649 / _e651), (_e654 / _e656)) * _e660);
                let _e662 = q_4;
                let _e663 = s0_;
                let _e666 = Cp;
                let _e669 = sz;
                lp = (((_e662 / vec2(_e663)) * _e666.xy) + (_e669 * 0.5f));
                let _e672 = s0_;
                lod_8 = clamp(log2(max((1f / _e672), 1f)), 0f, 12f);
                let _e677 = lp;
                let _e678 = sz;
                tuv = clamp((_e677 / _e678), vec2(0f), vec2(1f));
                let _e684 = tuv[0u];
                let _e686 = tuv[1u];
                let _e689 = i_8;
                param_194 = _e689;
                param_195 = vec2<f32>(_e684, (1f - _e686));
                let _e690 = lod_8;
                param_196 = _e690;
                let _e691 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_194), (&param_195), (&param_196));
                T_1 = _e691;
                let _e693 = lp[0u];
                let _e695 = sz[0u];
                let _e697 = lp[0u];
                let _e701 = lp[1u];
                let _e703 = sz[1u];
                let _e705 = lp[1u];
                e_4 = min(min(_e693, (_e695 - _e697)), min(_e701, (_e703 - _e705)));
                let _e709 = e_4;
                let _e710 = s0_;
                cov = clamp(((_e709 * _e710) + 0.5f), 0f, 1f);
                let _e714 = T_1;
                S_2 = _e714.xyz;
                let _e717 = Dp_1[0u];
                if (_e717 > 0.5f) {
                    let _e719 = S_2;
                    S_2 = vec3(dot(_e719, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e722 = cov;
                let _e724 = T_1[3u];
                a_7 = (_e722 * _e724);
                let _e726 = mode_1;
                if (_e726 >= 15i) {
                    let _e728 = a_7;
                    let _e729 = op;
                    let _e732 = mode_1;
                    param_197 = _e732;
                    let _e733 = (*c_15);
                    param_198 = _e733;
                    let _e734 = S_2;
                    param_199 = _e734;
                    param_200 = clamp((_e728 * _e729), 0f, 1f);
                    let _e735 = Dp_1;
                    param_201 = _e735;
                    let _e736 = (*pm_1);
                    param_202 = _e736;
                    let _e737 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202));
                    (*c_15) = _e737;
                    continue;
                }
            } else {
                let _e738 = kind;
                if (_e738 == 1i) {
                    let _e740 = (*fuvDown_2);
                    param_203 = _e740;
                    let _e741 = (*outSize_2);
                    param_204 = _e741;
                    let _e743 = Cp[0u];
                    param_205 = _e743;
                    let _e745 = Bp[1u];
                    param_206 = _e745;
                    let _e747 = Bp[3u];
                    param_207 = _e747;
                    let _e749 = Bp[2u];
                    param_208 = _e749;
                    let _e751 = Bp[0u];
                    param_209 = _e751;
                    let _e752 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209));
                    L_8 = _e752;
                    let _e753 = L_8;
                    param_210 = _e753;
                    let _e754 = toSrgb22_u0028_vf3_u003b((&param_210));
                    S_2 = clamp(_e754, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e757 = S_2[0u];
                    let _e759 = S_2[1u];
                    let _e761 = S_2[2u];
                    a_7 = clamp((max(_e757, max(_e759, _e761)) * 2.5f), 0f, 1f);
                } else {
                    let _e766 = kind;
                    if (_e766 == 3i) {
                        let _e768 = (*fuvDown_2);
                        let _e769 = Bp;
                        let _e772 = Bp;
                        let _e775 = i_8;
                        param_211 = _e775;
                        param_212 = ((_e768 - _e769.xy) * _e772.zw);
                        param_213 = 0f;
                        let _e776 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_211), (&param_212), (&param_213));
                        S_2 = _e776.xyz;
                        a_7 = 1f;
                        let _e778 = mode_1;
                        if (_e778 == 0i) {
                            let _e780 = (*c_15);
                            let _e781 = S_2;
                            let _e782 = op;
                            (*c_15) = mix(_e780, _e781, vec3(clamp(_e782, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e786 = fuv_2;
                        let _e787 = (*outSize_2);
                        let _e790 = (*outSize_2)[0u];
                        let _e792 = (*outSize_2)[1u];
                        let _e796 = i_8;
                        param_214 = _e796;
                        param_215 = ((_e786 * _e787) / vec2(max(_e790, _e792)));
                        let _e797 = (*dustLod);
                        param_216 = _e797;
                        let _e798 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_214), (&param_215), (&param_216));
                        D_1 = _e798;
                        let _e800 = Bp[0u];
                        amt = _e800;
                        let _e801 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e801);
                        let _e803 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e803);
                        let _e806 = D_1[0u];
                        let _e807 = w1_2;
                        let _e810 = D_1[1u];
                        let _e811 = w2_;
                        lt = clamp(((_e806 * _e807) + (_e810 * _e811)), 0f, 1f);
                        let _e816 = D_1[2u];
                        let _e817 = w1_2;
                        let _e820 = D_1[3u];
                        let _e821 = w2_;
                        dk = clamp(((_e816 * _e817) + (_e820 * _e821)), 0f, 1f);
                        let _e825 = (*c_15);
                        let _e826 = mode_1;
                        param_217 = _e826;
                        let _e827 = Bc;
                        param_218 = _e827;
                        param_219 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e828 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_217), (&param_218), (&param_219));
                        let _e829 = lt;
                        let _e830 = amt;
                        let _e834 = op;
                        (*c_15) = mix(_e825, _e828, vec3(clamp(((_e829 * (0.3f + (0.55f * _e830))) * _e834), 0f, 1f)));
                        let _e839 = dk;
                        let _e840 = amt;
                        let _e844 = op;
                        let _e847 = (*c_15);
                        (*c_15) = (_e847 * (1f - ((_e839 * (0.3f + (0.45f * _e840))) * _e844)));
                        continue;
                    }
                }
            }
            let _e849 = (*c_15);
            let _e850 = S_2;
            let _e852 = mode_1;
            param_220 = _e852;
            let _e853 = Bc;
            param_221 = _e853;
            param_222 = clamp(_e850, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e854 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_220), (&param_221), (&param_222));
            let _e855 = a_7;
            let _e856 = op;
            (*c_15) = mix(_e849, _e854, vec3(clamp((_e855 * _e856), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e861 = i_8;
            i_8 = (_e861 + 1i);
        }
    }
    let _e863 = (*c_15);
    return _e863;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e490 = (*v_5)[0u];
    let _e492 = (*v_5)[1u];
    let _e494 = (*v_5)[2u];
    m_3 = max(_e490, max(_e492, _e494));
    let _e497 = m_3;
    if (_e497 <= 1f) {
        let _e499 = (*v_5);
        return _e499;
    }
    let _e500 = (*v_5);
    let _e501 = m_3;
    let _e504 = m_3;
    let _e513 = unnamed_2.B_P[61i];
    return mix((_e500 / vec3(_e501)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e504 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e513)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e497 = unnamed_2.B_P[61i];
    spec = _e497;
    let _e498 = spec;
    if (_e498 <= 0f) {
        let _e500 = (*v_6);
        return _e500;
    }
    let _e502 = (*v_6)[0u];
    let _e504 = (*v_6)[1u];
    let _e506 = (*v_6)[2u];
    m_4 = max(_e502, max(_e504, _e506));
    let _e509 = m_4;
    let _e512 = (*v_6)[0u];
    let _e514 = (*v_6)[2u];
    let _e516 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e509) * smoothstep(0.02f, 0.28f, ((_e512 - _e514) / max(_e516, 0.0001f))));
    let _e521 = w_3;
    if (_e521 <= 0f) {
        let _e523 = (*v_6);
        return _e523;
    }
    let _e524 = spec;
    let _e526 = w_3;
    a_8 = ((2.62f * _e524) * _e526);
    let _e528 = a_8;
    cs_1 = cos(_e528);
    let _e530 = a_8;
    sn_1 = sin(_e530);
    let _e532 = (*v_6);
    let _e533 = cs_1;
    let _e535 = (*v_6);
    let _e537 = sn_1;
    let _e540 = (*v_6);
    let _e543 = cs_1;
    r_5 = (((_e532 * _e533) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e535) * _e537)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e540)) * (1f - _e543)));
    let _e547 = r_5;
    return max(_e547, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_9: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_2: vec3<f32>;
    var param_223: vec3<f32>;
    var param_224: vec3<f32>;

    let _e493 = textureDimensions(T_dz, 0i);
    let _e498 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e493).x)), f32(bitcast<u32>(vec2<i32>(_e498).y))));
    let _e506 = (*p_5);
    let _e507 = px;
    let _e509 = (_e506 + (_e507 * vec2<f32>(1f, 1f)));
    let _e510 = (*i_9);
    let _e514 = vec3<f32>(_e509.x, _e509.y, f32(_e510));
    let _e520 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e514.x, _e514.y), i32(_e514.z), 0f);
    let _e522 = (*p_5);
    let _e523 = px;
    let _e525 = (_e522 + (_e523 * vec2<f32>(-1f, 1f)));
    let _e526 = (*i_9);
    let _e530 = vec3<f32>(_e525.x, _e525.y, f32(_e526));
    let _e536 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e530.x, _e530.y), i32(_e530.z), 0f);
    let _e539 = (*p_5);
    let _e540 = px;
    let _e542 = (_e539 + (_e540 * vec2<f32>(1f, -1f)));
    let _e543 = (*i_9);
    let _e547 = vec3<f32>(_e542.x, _e542.y, f32(_e543));
    let _e553 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e547.x, _e547.y), i32(_e547.z), 0f);
    let _e556 = (*p_5);
    let _e557 = px;
    let _e559 = (_e556 + (_e557 * vec2<f32>(-1f, -1f)));
    let _e560 = (*i_9);
    let _e564 = vec3<f32>(_e559.x, _e559.y, f32(_e560));
    let _e570 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e564.x, _e564.y), i32(_e564.z), 0f);
    s_2 = (((_e520.xyz + _e536.xyz) + _e553.xyz) + _e570.xyz);
    let _e573 = s_2;
    param_223 = (_e573 * 0.25f);
    let _e575 = dzSp_u0028_vf3_u003b((&param_223));
    param_224 = _e575;
    let _e576 = dzc_u0028_vf3_u003b((&param_224));
    return _e576;
}

fn applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b(cIn: ptr<function, vec3<f32>>, uv_8: ptr<function, vec2<f32>>, fuv_3: ptr<function, vec2<f32>>) -> vec3<f32> {
    var c_16: vec3<f32>;
    var md: f32;
    var local_4: f32;
    var pp: vec2<f32>;
    var lc0_: f32;
    var m_5: f32;
    var ta: f32;
    var dist_2: f32;
    var hw_1: f32;
    var fr_1: f32;
    var t_1: f32;
    var bl: vec3<f32>;
    var param_225: vec2<f32>;
    var param_226: u32;
    var param_227: vec2<f32>;
    var param_228: u32;
    var param_229: vec2<f32>;
    var param_230: u32;
    var param_231: vec2<f32>;
    var param_232: u32;
    var param_233: vec2<f32>;
    var param_234: u32;
    var tw: f32;
    var tc: vec3<f32>;
    var param_235: f32;
    var bw: vec3<f32>;
    var param_236: vec2<f32>;
    var param_237: u32;
    var lw: f32;
    var gm_1: f32;
    var local_5: f32;
    var gb: vec3<f32>;
    var param_238: vec2<f32>;
    var param_239: u32;
    var gl2_1: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_240: f32;
    var hb: vec3<f32>;
    var param_241: vec2<f32>;
    var param_242: u32;
    var param_243: f32;
    var mxc: f32;
    var phi_3628_: bool;
    var phi_3636_: bool;
    var phi_3644_: bool;

    let _e534 = (*cIn);
    c_16 = _e534;
    let _e537 = unnamed_2.B_P[50i];
    let _e538 = (_e537 > 0f);
    phi_3628_ = _e538;
    if !(_e538) {
        let _e542 = unnamed_2.B_P[60i];
        phi_3628_ = (_e542 > 0f);
    }
    let _e545 = phi_3628_;
    phi_3636_ = _e545;
    if !(_e545) {
        let _e549 = unnamed_2.B_P[63i];
        phi_3636_ = (_e549 > 0f);
    }
    let _e552 = phi_3636_;
    phi_3644_ = _e552;
    if !(_e552) {
        let _e556 = unnamed_2.B_P[67i];
        phi_3644_ = (_e556 > 0f);
    }
    let _e559 = phi_3644_;
    if !(_e559) {
        let _e561 = c_16;
        return _e561;
    }
    let _e564 = unnamed_2.B_P[50i];
    if (_e564 > 0f) {
        let _e568 = unnamed_2.B_P[51i];
        if (_e568 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e572 = unnamed_2.B_P[51i];
            local_4 = floor((_e572 + 0.5f));
        }
        let _e575 = local_4;
        md = _e575;
        let _e577 = (*fuv_3)[0u];
        let _e579 = (*fuv_3)[1u];
        pp = ((vec2<f32>(_e577, (1f - _e579)) - vec2(0.5f)) * 2f);
        let _e585 = c_16;
        lc0_ = dot(_e585, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e587 = md;
        if (_e587 == 3f) {
            let _e591 = unnamed_2.B_P[52i];
            ta = (_e591 * 0.017453292f);
            let _e593 = pp;
            let _e594 = ta;
            let _e597 = ta;
            let _e603 = unnamed_2.B_P[56i];
            dist_2 = abs((dot(_e593, vec2<f32>(-(sin(_e594)), cos(_e597))) - _e603));
            let _e608 = unnamed_2.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e608);
            let _e610 = hw_1;
            let _e611 = hw_1;
            let _e613 = dist_2;
            m_5 = smoothstep(_e610, (_e611 + 0.5f), _e613);
        } else {
            let _e617 = unnamed_2.B_P[54i];
            if (_e617 > 0f) {
                let _e621 = unnamed_2.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e621);
                let _e623 = fr_1;
                let _e624 = fr_1;
                let _e626 = pp;
                let _e632 = unnamed_2.B_P[54i];
                m_5 = mix(1f, smoothstep(_e623, (_e624 + 0.5f), (length(_e626) * 0.7071f)), _e632);
            }
        }
        let _e636 = unnamed_2.B_P[57i];
        if (_e636 > 0f) {
            let _e638 = lc0_;
            let _e642 = unnamed_2.B_P[57i];
            let _e644 = m_5;
            m_5 = (_e644 * mix(1f, smoothstep(0.15f, 0.75f, _e638), _e642));
        } else {
            let _e648 = unnamed_2.B_P[57i];
            if (_e648 < 0f) {
                let _e650 = lc0_;
                let _e655 = unnamed_2.B_P[57i];
                let _e658 = m_5;
                m_5 = (_e658 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e650)), -(_e655)));
            }
        }
        let _e660 = m_5;
        t_1 = (clamp(_e660, 0f, 1f) * 3f);
        let _e663 = t_1;
        if (_e663 <= 1f) {
            let _e665 = c_16;
            let _e666 = (*uv_8);
            param_225 = _e666;
            param_226 = 0u;
            let _e667 = dzL_u0028_vf2_u003b_u1_u003b((&param_225), (&param_226));
            let _e668 = t_1;
            bl = mix(_e665, _e667, vec3(_e668));
        } else {
            let _e671 = t_1;
            if (_e671 <= 2f) {
                let _e673 = (*uv_8);
                param_227 = _e673;
                param_228 = 0u;
                let _e674 = dzL_u0028_vf2_u003b_u1_u003b((&param_227), (&param_228));
                let _e675 = (*uv_8);
                param_229 = _e675;
                param_230 = 1u;
                let _e676 = dzL_u0028_vf2_u003b_u1_u003b((&param_229), (&param_230));
                let _e677 = t_1;
                bl = mix(_e674, _e676, vec3((_e677 - 1f)));
            } else {
                let _e681 = (*uv_8);
                param_231 = _e681;
                param_232 = 1u;
                let _e682 = dzL_u0028_vf2_u003b_u1_u003b((&param_231), (&param_232));
                let _e683 = (*uv_8);
                param_233 = _e683;
                param_234 = 2u;
                let _e684 = dzL_u0028_vf2_u003b_u1_u003b((&param_233), (&param_234));
                let _e685 = t_1;
                bl = mix(_e682, _e684, vec3((_e685 - 2f)));
            }
        }
        let _e689 = t_1;
        tw = min(_e689, 1f);
        let _e691 = md;
        if (_e691 == 2f) {
            let _e693 = bl;
            let _e694 = c_16;
            let _e697 = bl;
            let _e705 = tw;
            bl = mix(_e693, (vec3(1f) - ((vec3(1f) - _e694) * (vec3(1f) - clamp((_e697 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e705)));
        }
        let _e711 = unnamed_2.B_P[53i];
        if (_e711 > 0f) {
            let _e713 = bl;
            let _e716 = unnamed_2.B_P[53i];
            let _e719 = bl;
            let _e723 = tw;
            let _e725 = bl;
            bl = (_e725 + ((((_e713 * _e716) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e719, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e723));
        }
        let _e729 = unnamed_2.B_P[58i];
        if (_e729 > 0f) {
            let _e733 = unnamed_2.B_P[59i];
            param_235 = (_e733 / 360f);
            let _e735 = hue2rgb_u0028_f1_u003b((&param_235));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e735, vec3(0.6f));
            let _e738 = tc;
            let _e740 = tc;
            tc = (_e740 / vec3(dot(_e738, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e743 = bl;
            let _e744 = bl;
            let _e746 = tc;
            let _e750 = unnamed_2.B_P[58i];
            let _e752 = tw;
            bl = mix(_e743, (_e746 * dot(_e744, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e750 * 0.85f) * _e752)));
        }
        let _e756 = bl;
        c_16 = _e756;
    }
    let _e759 = unnamed_2.B_P[60i];
    if (_e759 > 0f) {
        let _e761 = (*uv_8);
        param_236 = _e761;
        param_237 = 5u;
        let _e762 = dzL_u0028_vf2_u003b_u1_u003b((&param_236), (&param_237));
        bw = _e762;
        let _e763 = bw;
        lw = dot(_e763, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e765 = bw;
        let _e766 = lw;
        let _e771 = unnamed_2.B_P[60i];
        let _e774 = bw;
        let _e775 = bw;
        let _e779 = unnamed_2.B_P[60i];
        let _e783 = c_16;
        c_16 = (_e783 + ((((_e765 - vec3(_e766)) * _e771) * 1.1f) + (((_e774 * _e775) * _e779) * 0.1f)));
    }
    let _e787 = unnamed_2.B_P[63i];
    if (_e787 > 0f) {
        let _e791 = unnamed_2.B_P[65i];
        if (_e791 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e795 = unnamed_2.B_P[65i];
            local_5 = floor((_e795 + 0.5f));
        }
        let _e798 = local_5;
        gm_1 = _e798;
        let _e799 = (*uv_8);
        param_238 = _e799;
        param_239 = 3u;
        let _e800 = dzL_u0028_vf2_u003b_u1_u003b((&param_238), (&param_239));
        gb = _e800;
        let _e801 = gb;
        gl2_1 = dot(_e801, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e805 = unnamed_2.B_P[63i];
        g = _e805;
        let _e806 = gm_1;
        if (_e806 == 2f) {
            let _e808 = c_16;
            let _e809 = c_16;
            let _e812 = gb;
            let _e820 = g;
            c_16 = mix(_e808, (vec3(1f) - ((vec3(1f) - _e809) * (vec3(1f) - clamp((_e812 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e820 * 0.85f)));
            let _e824 = c_16;
            let _e825 = gb;
            let _e826 = g;
            c_16 = mix(_e824, _e825, vec3((_e826 * 0.22f)));
            let _e830 = c_16;
            let _e834 = g;
            let _e836 = c_16;
            c_16 = (_e836 + (((vec3(1f) - _e830) * 0.05f) * _e834));
        } else {
            let _e838 = gb;
            let _e839 = gl2_1;
            gc = (_e838 * smoothstep(0.2f, 0.85f, _e839));
            let _e842 = gm_1;
            if (_e842 == 3f) {
                let _e846 = unnamed_2.B_P[66i];
                param_240 = (_e846 / 360f);
                let _e848 = hue2rgb_u0028_f1_u003b((&param_240));
                tc_1 = _e848;
                let _e849 = gc;
                let _e850 = tc_1;
                let _e851 = gl2_1;
                gc = mix(_e849, ((_e850 * smoothstep(0.12f, 0.8f, _e851)) * 1.1f), vec3(0.8f));
            }
            let _e857 = c_16;
            let _e860 = gc;
            let _e861 = g;
            c_16 = (vec3(1f) - ((vec3(1f) - _e857) * (vec3(1f) - clamp((_e860 * _e861), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e869 = c_16;
            let _e870 = gb;
            let _e871 = g;
            c_16 = mix(_e869, _e870, vec3((_e871 * 0.15f)));
        }
    }
    let _e877 = unnamed_2.B_P[67i];
    if (_e877 > 0f) {
        let _e879 = (*uv_8);
        param_241 = _e879;
        param_242 = 4u;
        let _e880 = dzL_u0028_vf2_u003b_u1_u003b((&param_241), (&param_242));
        hb = _e880;
        let _e883 = unnamed_2.B_P[69i];
        param_243 = (_e883 / 360f);
        let _e885 = hue2rgb_u0028_f1_u003b((&param_243));
        let _e886 = hb;
        let _e895 = unnamed_2.B_P[67i];
        let _e898 = c_16;
        c_16 = (_e898 + (((_e885 * (1f - exp((-(dot(_e886, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e895) * 0.95f));
    }
    let _e901 = c_16[0u];
    let _e903 = c_16[1u];
    let _e905 = c_16[2u];
    mxc = max(_e901, max(_e903, _e905));
    let _e908 = mxc;
    if (_e908 > 1.3f) {
        let _e910 = mxc;
        let _e912 = c_16;
        c_16 = (_e912 * (1.3f / _e910));
    }
    let _e914 = c_16;
    return max(_e914, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_17: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_3: vec3<f32>;

    let _e493 = unnamed.FULL[2u];
    if (_e493 == 0u) {
        let _e495 = (*c_17);
        return _e495;
    }
    let _e496 = (*c_17);
    a_9 = abs(_e496.xyz);
    let _e499 = (*c_17);
    let _e502 = a_9;
    let _e508 = a_9;
    let _e511 = a_9;
    l_7 = (sign(_e499.xyz) * select(pow(((_e502 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e508 / vec3(12.92f)), (_e511 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e515 = l_7;
    let _e517 = l_7;
    let _e519 = l_7;
    s_3 = vec3<f32>(dot(_e515, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e517, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e519, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e522 = s_3;
    a_9 = abs(_e522);
    let _e524 = s_3;
    let _e526 = a_9;
    let _e531 = a_9;
    let _e533 = a_9;
    let _e536 = (sign(_e524) * select(((pow(_e526, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e531 * 12.92f), (_e533 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e538 = (*c_17)[3u];
    return vec4<f32>(_e536.x, _e536.y, _e536.z, _e538);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_9: ptr<function, vec2<f32>>, fuv_4: ptr<function, vec2<f32>>, outSize_3: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_244: vec4<f32>;
    var param_245: vec4<f32>;

    let _e503 = unnamed_2.B_P[62i];
    if (_e503 <= 0f) {
        let _e505 = (*base);
        return _e505;
    }
    let _e506 = (*fuv_4);
    dv = (_e506 - vec2(0.5f));
    let _e509 = dv;
    dl_1 = length(_e509);
    let _e511 = dv;
    let _e512 = dl_1;
    let _e518 = unnamed_2.B_P[62i];
    sh = (((_e511 * (0.35f + (1.5f * _e512))) * _e518) * 0.03f);
    let _e521 = sh;
    let _e522 = (*outSize_3);
    dp = (_e521 * _e522);
    let _e525 = (*mv)[0u];
    let _e527 = dp[0u];
    let _e530 = (*mv)[1u];
    let _e532 = dp[1u];
    let _e536 = (*mv)[2u];
    let _e538 = dp[0u];
    let _e541 = (*mv)[3u];
    let _e543 = dp[1u];
    let _e547 = (*size_2);
    du = (vec2<f32>(((_e525 * _e527) + (_e530 * _e532)), ((_e536 * _e538) + (_e541 * _e543))) / _e547);
    let _e549 = (*base);
    ab = _e549;
    let _e550 = (*uv_9);
    let _e551 = du;
    let _e553 = textureSampleLevel(T_src, sLin, (_e550 + _e551), 0f);
    param_244 = _e553;
    let _e554 = srcFix_u0028_vf4_u003b((&param_244));
    ab[0u] = clamp(_e554.x, 0f, 1f);
    let _e558 = (*uv_9);
    let _e559 = du;
    let _e561 = textureSampleLevel(T_src, sLin, (_e558 - _e559), 0f);
    param_245 = _e561;
    let _e562 = srcFix_u0028_vf4_u003b((&param_245));
    ab[2u] = clamp(_e562.z, 0f, 1f);
    let _e566 = ab;
    return _e566;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_6: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e491 = (*x_6);
    let _e492 = (*e0_);
    let _e494 = (*e1_1);
    let _e495 = (*e0_);
    t_2 = clamp(((_e491 - _e492) / (_e494 - _e495)), 0f, 1f);
    let _e499 = t_2;
    let _e500 = t_2;
    let _e502 = t_2;
    return ((_e499 * _e500) * (3f - (2f * _e502)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_2: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_246: f32;
    var param_247: f32;
    var param_248: f32;
    var dk_1: f32;
    var param_249: f32;
    var param_250: f32;
    var param_251: f32;
    var c_18: vec3<f32>;

    let _e502 = (*cv)[0u];
    let _e505 = (*dO)[0u];
    let _e509 = (*cv)[1u];
    let _e512 = (*dO)[1u];
    de = min(((0.5f * _e502) - abs(_e505)), ((0.5f * _e509) - abs(_e512)));
    let _e516 = (*zoom);
    let _e518 = (*zoom);
    param_246 = (0.7f / _e516);
    param_247 = (1.5f / _e518);
    let _e520 = de;
    param_248 = _e520;
    let _e521 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_246), (&param_247), (&param_248));
    ln = (1f - _e521);
    let _e523 = (*fr_2);
    param_249 = 0.18f;
    param_250 = 0.38f;
    param_251 = dot(_e523.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e526 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_249), (&param_250), (&param_251));
    dk_1 = (1f - _e526);
    let _e528 = (*fr_2);
    let _e530 = ln;
    let _e531 = dk_1;
    c_18 = mix(_e528.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e530 * _e531) * 0.9f)));
    let _e536 = c_18;
    let _e538 = (*fr_2)[3u];
    return vec4<f32>(_e536.x, _e536.y, _e536.z, _e538);
}

fn frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b(row: ptr<function, i32>, q_5: ptr<function, vec2<f32>>, h_4: ptr<function, f32>, tw4_: ptr<function, vec4<f32>>, zoom_1: ptr<function, f32>) -> f32 {
    var texel: f32;
    var tx: f32;
    var ty_1: f32;
    var tw_1: f32;
    var local_6: f32;
    var local_7: f32;
    var local_8: f32;
    var lod_9: f32;
    var tuv_1: vec2<f32>;

    let _e501 = (*h_4);
    texel = (_e501 / 36f);
    let _e503 = texel;
    if !((_e503 > 0f)) {
        return 0f;
    }
    let _e507 = (*q_5)[0u];
    let _e508 = texel;
    tx = (_e507 / _e508);
    let _e511 = (*q_5)[1u];
    let _e512 = texel;
    ty_1 = (_e511 / _e512);
    let _e514 = (*row);
    if (_e514 == 0i) {
        let _e517 = (*tw4_)[0u];
        local_6 = _e517;
    } else {
        let _e518 = (*row);
        if (_e518 == 1i) {
            let _e521 = (*tw4_)[1u];
            local_7 = _e521;
        } else {
            let _e522 = (*row);
            if (_e522 == 2i) {
                let _e525 = (*tw4_)[2u];
                local_8 = _e525;
            } else {
                let _e527 = (*tw4_)[3u];
                local_8 = _e527;
            }
            let _e528 = local_8;
            local_7 = _e528;
        }
        let _e529 = local_7;
        local_6 = _e529;
    }
    let _e530 = local_6;
    tw_1 = _e530;
    let _e531 = tx;
    let _e533 = tx;
    let _e534 = tw_1;
    let _e537 = ty_1;
    let _e540 = ty_1;
    if ((((_e531 < 0f) || (_e533 > _e534)) || (_e537 < -14f)) || (_e540 > 48f)) {
        return 0f;
    }
    let _e543 = texel;
    let _e544 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e543 * _e544), 0.000001f))), 0f);
    let _e550 = tx;
    let _e552 = (*row);
    let _e556 = ty_1;
    tuv_1 = vec2<f32>((_e550 / 4096f), ((((f32(_e552) * 64f) + 50f) - _e556) / 256f));
    let _e560 = tuv_1;
    let _e561 = lod_9;
    let _e562 = textureSampleLevel(T_frTex, frTxtSmp, _e560, _e561);
    return _e562.x;
}

fn fr_hash12_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e490 = (*p_6)[0u];
    let _e492 = (*p_6)[1u];
    let _e494 = (*p_6)[0u];
    p3_1 = fract((vec3<f32>(_e490, _e492, _e494) * 0.1031f));
    let _e498 = p3_1;
    let _e499 = p3_1;
    let _e504 = p3_1;
    p3_1 = (_e504 + vec3(dot(_e498, (_e499.yzx + vec3(33.33f)))));
    let _e508 = p3_1[0u];
    let _e510 = p3_1[1u];
    let _e513 = p3_1[2u];
    return fract(((_e508 + _e510) * _e513));
}

fn frN_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var i_10: vec2<f32>;
    var f_5: vec2<f32>;
    var a_10: f32;
    var param_252: vec2<f32>;
    var param_253: vec2<f32>;
    var b_5: f32;
    var param_254: vec2<f32>;
    var param_255: vec2<f32>;

    let _e496 = (*p_7);
    i_10 = floor(_e496);
    let _e498 = (*p_7);
    f_5 = fract(_e498);
    let _e500 = f_5;
    let _e501 = f_5;
    let _e503 = f_5;
    f_5 = ((_e500 * _e501) * (vec2(3f) - (_e503 * 2f)));
    let _e508 = i_10;
    param_252 = _e508;
    let _e509 = fr_hash12_u0028_vf2_u003b((&param_252));
    let _e510 = i_10;
    param_253 = (_e510 + vec2<f32>(1f, 0f));
    let _e512 = fr_hash12_u0028_vf2_u003b((&param_253));
    let _e514 = f_5[0u];
    a_10 = mix(_e509, _e512, _e514);
    let _e516 = i_10;
    param_254 = (_e516 + vec2<f32>(0f, 1f));
    let _e518 = fr_hash12_u0028_vf2_u003b((&param_254));
    let _e519 = i_10;
    param_255 = (_e519 + vec2<f32>(1f, 1f));
    let _e521 = fr_hash12_u0028_vf2_u003b((&param_255));
    let _e523 = f_5[0u];
    b_5 = mix(_e518, _e521, _e523);
    let _e525 = a_10;
    let _e526 = b_5;
    let _e528 = f_5[1u];
    return mix(_e525, _e526, _e528);
}

fn frFbm_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var s_4: f32;
    var a_11: f32;
    var k_7: i32;
    var param_256: vec2<f32>;

    s_4 = 0f;
    a_11 = 0.5f;
    k_7 = 0i;
    loop {
        let _e492 = k_7;
        if (_e492 < 5i) {
            let _e494 = a_11;
            let _e495 = (*p_8);
            param_256 = _e495;
            let _e496 = frN_u0028_vf2_u003b((&param_256));
            let _e498 = s_4;
            s_4 = (_e498 + (_e494 * _e496));
            let _e500 = (*p_8);
            (*p_8) = ((_e500 * 2.03f) + vec2(17.3f));
            let _e504 = a_11;
            a_11 = (_e504 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e506 = k_7;
            k_7 = (_e506 + 1i);
        }
    }
    let _e508 = s_4;
    return (_e508 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_19: ptr<function, vec3<f32>>) {
    var n_2: f32;

    let _e492 = (*A_1);
    let _e493 = (*a_12);
    let _e495 = (*A_1);
    let _e496 = (*a_12);
    n_2 = ((_e492 + _e493) - (_e495 * _e496));
    let _e499 = (*C);
    let _e500 = (*A_1);
    let _e502 = (*a_12);
    let _e505 = (*c_19);
    let _e506 = (*a_12);
    let _e509 = n_2;
    (*C) = ((((_e499 * _e500) * (1f - _e502)) + (_e505 * _e506)) / vec3(max(_e509, 0.0001f)));
    let _e513 = n_2;
    (*A_1) = _e513;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_8: ptr<function, f32>) -> f32 {
    var param_257: vec2<f32>;

    let _e490 = (*seed_2);
    let _e492 = (*k_8);
    let _e495 = (*k_8);
    param_257 = vec2<f32>(((_e490 * 0.731f) + (_e492 * 7.13f)), (_e495 + 1.7f));
    let _e498 = fr_hash12_u0028_vf2_u003b((&param_257));
    return _e498;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_9: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e491 = (*p_9);
    let _e493 = (*hp);
    let _e495 = (*r_6);
    q_6 = ((abs(_e491) - _e493) + vec2(_e495));
    let _e498 = q_6;
    let _e502 = q_6[0u];
    let _e504 = q_6[1u];
    let _e508 = (*r_6);
    return ((length(max(_e498, vec2<f32>(0f, 0f))) + min(max(_e502, _e504), 0f)) - _e508);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_10: vec3<f32>;

    let _e489 = (*h_5);
    p_10 = (abs(((fract((vec3(_e489) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e499 = p_10;
    return clamp(_e499, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, cen_1: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T_2: ptr<function, f32>, st_1: ptr<function, i32>, outSize_4: ptr<function, vec2<f32>>, cv_1: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_11: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_258: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_259: vec2<f32>;
    var param_260: vec2<f32>;
    var param_261: f32;
    var cov_1: f32;
    var param_262: f32;
    var param_263: f32;
    var param_264: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_265: vec2<f32>;
    var param_266: vec2<f32>;
    var param_267: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_9: vec2<f32>;
    var shade: f32;
    var bw_1: f32;
    var ring: f32;
    var param_268: f32;
    var param_269: f32;
    var param_270: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_271: vec2<f32>;
    var param_272: vec2<f32>;
    var param_273: f32;
    var param_274: f32;
    var param_275: f32;
    var param_276: f32;
    var param_277: vec2<f32>;
    var param_278: vec2<f32>;
    var param_279: f32;
    var param_280: vec2<f32>;
    var param_281: vec2<f32>;
    var param_282: f32;
    var param_283: f32;
    var param_284: f32;
    var param_285: f32;
    var sdW: f32;
    var param_286: vec2<f32>;
    var param_287: vec2<f32>;
    var param_288: f32;
    var sh2_: f32;
    var tA: f32;
    var tC: vec3<f32>;
    var i_11: i32;
    var sx: f32;
    var a_13: f32;
    var v_7: vec2<f32>;
    var q_7: vec2<f32>;
    var tw_2: f32;
    var th: f32;
    var zig: f32;
    var ex: f32;
    var inT: f32;
    var param_289: f32;
    var param_290: f32;
    var param_291: f32;
    var hh: f32;
    var param_292: f32;
    var param_293: f32;
    var tc_2: vec3<f32>;
    var param_294: f32;
    var param_295: vec2<f32>;
    var param_296: f32;
    var param_297: f32;
    var param_298: f32;
    var param_299: f32;
    var param_300: vec3<f32>;
    var param_301: f32;
    var param_302: vec3<f32>;
    var v0_: f32;
    var param_303: f32;
    var param_304: f32;
    var v1_: f32;
    var param_305: f32;
    var param_306: f32;
    var v2_: f32;
    var param_307: f32;
    var param_308: f32;
    var v3_: f32;
    var param_309: f32;
    var param_310: f32;
    var v4_: f32;
    var param_311: f32;
    var param_312: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_313: vec2<f32>;
    var param_314: vec2<f32>;
    var sdP: f32;
    var param_315: vec2<f32>;
    var param_316: vec2<f32>;
    var param_317: f32;
    var param_318: f32;
    var param_319: f32;
    var param_320: f32;
    var wv: f32;
    var param_321: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_322: vec2<f32>;
    var param_323: vec2<f32>;
    var param_324: f32;
    var param_325: vec2<f32>;
    var blk: f32;
    var param_326: f32;
    var param_327: f32;
    var param_328: f32;
    var cell_4: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_329: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_330: f32;
    var param_331: f32;
    var param_332: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_333: vec2<f32>;
    var param_334: f32;
    var param_335: f32;
    var param_336: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_337: f32;
    var param_338: f32;
    var v1_1: f32;
    var param_339: f32;
    var param_340: f32;
    var v2_1: f32;
    var param_341: f32;
    var param_342: f32;
    var v3_1: f32;
    var param_343: f32;
    var param_344: f32;
    var v4_1: f32;
    var param_345: f32;
    var param_346: f32;
    var tm: i32;
    var local_10: i32;
    var local_11: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_12: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_347: vec2<f32>;
    var param_348: vec2<f32>;
    var param_349: f32;
    var nP_1: f32;
    var param_350: vec2<f32>;
    var param_351: vec2<f32>;
    var sdP_1: f32;
    var param_352: f32;
    var param_353: f32;
    var param_354: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_355: vec2<f32>;
    var param_356: vec2<f32>;
    var param_357: f32;
    var param_358: vec2<f32>;
    var param_359: vec2<f32>;
    var blk_1: f32;
    var param_360: f32;
    var param_361: f32;
    var param_362: f32;
    var nib: f32;
    var param_363: vec2<f32>;
    var param_364: f32;
    var param_365: f32;
    var param_366: f32;
    var param_367: f32;
    var param_368: f32;
    var param_369: f32;
    var mir: bool;
    var param_370: f32;
    var param_371: f32;
    var run: f32;
    var local_13: f32;
    var txt: f32;
    var h_6: f32;
    var t0_: f32;
    var param_372: i32;
    var param_373: vec2<f32>;
    var param_374: f32;
    var param_375: vec4<f32>;
    var param_376: f32;
    var t2_1: f32;
    var param_377: i32;
    var param_378: vec2<f32>;
    var param_379: f32;
    var param_380: vec4<f32>;
    var param_381: f32;
    var param_382: i32;
    var param_383: vec2<f32>;
    var param_384: f32;
    var param_385: vec4<f32>;
    var param_386: f32;
    var param_387: i32;
    var param_388: vec2<f32>;
    var param_389: f32;
    var param_390: vec4<f32>;
    var param_391: f32;
    var r0_: f32;
    var param_392: f32;
    var param_393: f32;
    var r1_: f32;
    var param_394: f32;
    var param_395: f32;
    var r2_: f32;
    var param_396: f32;
    var param_397: f32;
    var r3_: f32;
    var param_398: f32;
    var param_399: f32;
    var r4_1: f32;
    var param_400: f32;
    var param_401: f32;
    var r5_: f32;
    var param_402: f32;
    var param_403: f32;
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
    var param_404: vec2<f32>;
    var param_405: vec2<f32>;
    var param_406: f32;
    var param_407: vec2<f32>;
    var param_408: f32;
    var param_409: f32;
    var param_410: f32;
    var sdB_2: f32;
    var param_411: vec2<f32>;
    var param_412: vec2<f32>;
    var param_413: f32;
    var param_414: vec2<f32>;
    var blk_2: f32;
    var param_415: f32;
    var param_416: f32;
    var param_417: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_12: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_19: f32;
    var ph: f32;
    var param_418: vec2<f32>;
    var pat: f32;
    var param_419: f32;
    var param_420: f32;
    var param_421: f32;
    var param_422: f32;
    var param_423: f32;
    var param_424: f32;
    var nn: f32;
    var param_425: vec2<f32>;
    var g_1: f32;
    var param_426: f32;
    var param_427: f32;
    var param_428: f32;
    var param_429: f32;
    var param_430: f32;
    var param_431: f32;
    var a1_: f32;
    var A_2: f32;
    var C_1: vec3<f32>;
    var param_432: f32;
    var param_433: vec3<f32>;
    var param_434: f32;
    var param_435: vec3<f32>;
    var param_436: f32;
    var param_437: vec3<f32>;
    var param_438: f32;
    var param_439: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc_1: vec2<f32>;
    var dl_2: f32;
    var lk: f32;
    var param_440: f32;
    var param_441: vec3<f32>;
    var param_442: f32;
    var param_443: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_20: vec2<f32>;
    var hq: vec2<f32>;
    var local_21: vec2<f32>;
    var Cq: vec2<f32>;
    var local_22: vec2<f32>;
    var s0_1: f32;
    var param_444: f32;
    var param_445: f32;
    var s1_: f32;
    var param_446: f32;
    var param_447: f32;
    var s2_: f32;
    var param_448: f32;
    var param_449: f32;
    var s3_: f32;
    var param_450: f32;
    var param_451: f32;
    var s4_: f32;
    var param_452: f32;
    var param_453: f32;
    var rP_3: f32;
    var param_454: vec2<f32>;
    var param_455: vec2<f32>;
    var param_456: f32;
    var param_457: f32;
    var param_458: f32;
    var param_459: f32;
    var band_1: f32;
    var pitch: f32;
    var k_9: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_460: vec2<f32>;
    var param_461: vec2<f32>;
    var param_462: f32;
    var inBandZ: f32;
    var param_463: f32;
    var param_464: f32;
    var param_465: f32;
    var mir_1: bool;
    var sw_1: bool;
    var param_466: f32;
    var param_467: f32;
    var h_7: f32;
    var yl: f32;
    var run_1: f32;
    var local_23: f32;
    var top: f32;
    var param_468: i32;
    var param_469: vec2<f32>;
    var param_470: f32;
    var param_471: vec4<f32>;
    var param_472: f32;
    var bot: f32;
    var param_473: i32;
    var param_474: vec2<f32>;
    var param_475: f32;
    var param_476: vec4<f32>;
    var param_477: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_14: f32;
    var rgb_2: vec3<f32>;
    var local_24: vec3<f32>;
    var phi_2576_: bool;
    var phi_2585_: bool;

    let _e882 = (*zoom_2);
    aa = (0.8f / _e882);
    let _e884 = (*dO_1);
    let _e885 = (*cen_1);
    p_11 = (_e884 - _e885);
    let _e889 = unnamed_2.B_P[89i];
    seed_3 = (_e889 * 13.17f);
    let _e893 = unnamed_2.B_P[85i];
    lum = _e893;
    let _e894 = lum;
    let _e901 = unnamed_2.B_P[84i];
    chroma = ((1f - abs(((2f * _e894) - 1f))) * _e901);
    let _e903 = lum;
    let _e905 = chroma;
    let _e908 = unnamed_2.B_P[83i];
    param_258 = (_e908 / 360f);
    let _e910 = fr_hue2rgb_u0028_f1_u003b((&param_258));
    col_1 = clamp((vec3(_e903) + ((_e910 - vec3(0.5f)) * _e905)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e917 = (*hp_1)[0u];
    let _e919 = (*hp_1)[1u];
    mh = min(_e917, _e919);
    let _e923 = unnamed_2.B_P[86i];
    let _e925 = mh;
    rr = ((_e923 * 0.35f) * _e925);
    let _e929 = unnamed_2.B_P[88i];
    rough = _e929;
    let _e930 = p_11;
    param_259 = _e930;
    let _e931 = (*hp_1);
    param_260 = _e931;
    let _e932 = rr;
    param_261 = _e932;
    let _e933 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_259), (&param_260), (&param_261));
    sd = _e933;
    let _e934 = aa;
    param_262 = -(_e934);
    let _e936 = aa;
    param_263 = _e936;
    let _e937 = sd;
    param_264 = _e937;
    let _e938 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_262), (&param_263), (&param_264));
    cov_1 = (1f - _e938);
    let _e940 = col_1;
    fc = _e940;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e941 = p_11;
    let _e942 = (*T_2);
    param_265 = (_e941 + vec2<f32>(0f, (_e942 * 0.1f)));
    let _e946 = (*hp_1);
    param_266 = _e946;
    let _e947 = rr;
    param_267 = _e947;
    let _e948 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_265), (&param_266), (&param_267));
    sdS = _e948;
    let _e951 = unnamed_2.B_P[87i];
    let _e953 = sdS;
    let _e956 = (*T_2);
    shadow = ((_e951 * 0.6f) * exp((-(max(_e953, 0f)) / max((_e956 * 0.28f), 1f))));
    let _e962 = (*st_1);
    if (_e962 == 1i) {
        let _e964 = shadow;
        let _e966 = fc;
        fc = (_e966 * (1f - _e964));
    } else {
        let _e968 = (*st_1);
        if (_e968 == 2i) {
            let _e970 = (*T_2);
            tt_3 = (_e970 * 0.85f);
            let _e972 = sd;
            let _e975 = tt_3;
            let _e982 = fc;
            fc = (_e982 * (1f - (0.22f * exp((-(max(_e972, 0f)) / max((_e975 * 0.018f), 1f))))));
            let _e984 = shadow;
            let _e986 = fc;
            fc = (_e986 * (1f - _e984));
        } else {
            let _e988 = (*st_1);
            if (_e988 == 3i) {
                let _e990 = (*T_2);
                tt_4 = (_e990 * 1.7f);
                let _e992 = p_11;
                let _e994 = (*hp_1);
                qq = (abs(_e992) - _e994);
                let _e997 = qq[0u];
                let _e999 = qq[1u];
                if (_e997 > _e999) {
                    let _e1002 = p_11[0u];
                    local_9 = vec2<f32>(sign(_e1002), 0f);
                } else {
                    let _e1006 = p_11[1u];
                    local_9 = vec2<f32>(0f, sign(_e1006));
                }
                let _e1009 = local_9;
                nrm = _e1009;
                let _e1010 = nrm;
                shade = dot(_e1010, vec2<f32>(-0.7071f, 0.7071f));
                let _e1012 = tt_4;
                bw_1 = (_e1012 * 0.085f);
                let _e1014 = bw_1;
                let _e1015 = aa;
                let _e1017 = bw_1;
                let _e1018 = aa;
                param_268 = (_e1014 - _e1015);
                param_269 = (_e1017 + _e1018);
                let _e1020 = sd;
                param_270 = _e1020;
                let _e1021 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_268), (&param_269), (&param_270));
                let _e1023 = sd;
                ring = ((1f - _e1021) * step(0f, _e1023));
                let _e1026 = fc;
                let _e1027 = shade;
                let _e1031 = shade;
                lit = clamp(((_e1026 * (1f + (0.16f * _e1027))) + vec3((0.04f * _e1031))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1036 = fc;
                let _e1037 = lit;
                let _e1038 = ring;
                fc = mix(_e1036, _e1037, vec3(_e1038));
                let _e1041 = sd;
                let _e1044 = tt_4;
                let _e1051 = fc;
                fc = (_e1051 * (1f - (0.28f * exp((-(max(_e1041, 0f)) / max((_e1044 * 0.01f), 0.9f))))));
                let _e1053 = shadow;
                let _e1056 = fc;
                fc = (_e1056 * (1f - (_e1053 * 0.8f)));
            } else {
                let _e1058 = (*st_1);
                if (_e1058 == 4i) {
                    let _e1060 = mh;
                    let _e1064 = unnamed_2.B_P[86i];
                    let _e1066 = mh;
                    r4_ = ((0.018f * _e1060) + ((_e1064 * 0.3f) * _e1066));
                    let _e1069 = p_11;
                    param_271 = _e1069;
                    let _e1070 = (*hp_1);
                    param_272 = _e1070;
                    let _e1071 = r4_;
                    param_273 = _e1071;
                    let _e1072 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_271), (&param_272), (&param_273));
                    sd = _e1072;
                    let _e1073 = aa;
                    param_274 = -(_e1073);
                    let _e1075 = aa;
                    param_275 = _e1075;
                    let _e1076 = sd;
                    param_276 = _e1076;
                    let _e1077 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_274), (&param_275), (&param_276));
                    cov_1 = (1f - _e1077);
                    let _e1079 = p_11;
                    let _e1080 = (*T_2);
                    param_277 = (_e1079 + vec2<f32>(0f, (_e1080 * 0.1f)));
                    let _e1084 = (*hp_1);
                    param_278 = _e1084;
                    let _e1085 = r4_;
                    param_279 = _e1085;
                    let _e1086 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_277), (&param_278), (&param_279));
                    sdS = _e1086;
                    let _e1087 = sd;
                    let _e1090 = (*T_2);
                    let _e1097 = fc;
                    fc = (_e1097 * (1f - (0.2f * exp((-(max(_e1087, 0f)) / max((_e1090 * 0.02f), 1f))))));
                    let _e1101 = unnamed_2.B_P[87i];
                    let _e1103 = sdS;
                    let _e1106 = (*T_2);
                    let _e1113 = fc;
                    fc = (_e1113 * (1f - ((_e1101 * 0.6f) * exp((-(max(_e1103, 0f)) / max((_e1106 * 0.28f), 1f))))));
                } else {
                    let _e1115 = (*st_1);
                    if (_e1115 == 5i) {
                        let _e1117 = rr;
                        let _e1119 = p_11;
                        param_280 = _e1119;
                        let _e1120 = (*hp_1);
                        param_281 = _e1120;
                        param_282 = (_e1117 * 0.5f);
                        let _e1121 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_280), (&param_281), (&param_282));
                        sd = _e1121;
                        let _e1122 = aa;
                        param_283 = -(_e1122);
                        let _e1124 = aa;
                        param_284 = _e1124;
                        let _e1125 = sd;
                        param_285 = _e1125;
                        let _e1126 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_283), (&param_284), (&param_285));
                        cov_1 = (1f - _e1126);
                        let _e1128 = p_11;
                        let _e1129 = (*T_2);
                        let _e1131 = (*T_2);
                        param_286 = (_e1128 + vec2<f32>((_e1129 * 0.04f), (_e1131 * 0.1f)));
                        let _e1135 = (*hp_1);
                        param_287 = _e1135;
                        param_288 = 0f;
                        let _e1136 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_286), (&param_287), (&param_288));
                        sdW = _e1136;
                        let _e1139 = unnamed_2.B_P[87i];
                        let _e1142 = sdW;
                        let _e1145 = (*T_2);
                        sh2_ = ((max(_e1139, 0.35f) * 0.6f) * exp((-(max(_e1142, 0f)) / max((_e1145 * 0.3f), 1f))));
                        let _e1151 = col_1;
                        let _e1152 = sh2_;
                        fc = (_e1151 * (1f - _e1152));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_11 = 0i;
                        loop {
                            let _e1155 = i_11;
                            if (_e1155 < 2i) {
                                let _e1157 = i_11;
                                sx = select(1f, -1f, (_e1157 == 0i));
                                let _e1160 = i_11;
                                a_13 = select(-0.7854f, 0.7854f, (_e1160 == 0i));
                                let _e1163 = p_11;
                                let _e1164 = (*hp_1);
                                let _e1165 = sx;
                                let _e1169 = sx;
                                let _e1171 = (*T_2);
                                let _e1174 = (*T_2);
                                v_7 = ((_e1163 - (_e1164 * vec2<f32>(_e1165, 1f))) - vec2<f32>(((-(_e1169) * _e1171) * 0.1f), (-(_e1174) * 0.1f)));
                                let _e1179 = a_13;
                                let _e1182 = v_7[0u];
                                let _e1184 = a_13;
                                let _e1187 = v_7[1u];
                                let _e1190 = a_13;
                                let _e1194 = v_7[0u];
                                let _e1196 = a_13;
                                let _e1199 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1179) * _e1182) + (sin(_e1184) * _e1187)), ((-(sin(_e1190)) * _e1194) + (cos(_e1196) * _e1199)));
                                let _e1203 = (*T_2);
                                tw_2 = (_e1203 * 1.9f);
                                let _e1205 = (*T_2);
                                th = (_e1205 * 0.68f);
                                let _e1208 = q_7[1u];
                                let _e1209 = th;
                                zig = (abs((fract((_e1208 / (_e1209 * 0.16f))) - 0.5f)) * 2f);
                                let _e1216 = tw_2;
                                let _e1218 = zig;
                                let _e1219 = th;
                                ex = ((_e1216 * 0.5f) - ((_e1218 * _e1219) * 0.1f));
                                let _e1223 = aa;
                                let _e1226 = q_7[0u];
                                let _e1228 = ex;
                                let _e1231 = q_7[1u];
                                let _e1233 = th;
                                param_289 = -(_e1223);
                                let _e1237 = aa;
                                param_290 = _e1237;
                                param_291 = max((abs(_e1226) - _e1228), (abs(_e1231) - (_e1233 * 0.5f)));
                                let _e1238 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_289), (&param_290), (&param_291));
                                inT = (1f - _e1238);
                                let _e1240 = seed_3;
                                param_292 = _e1240;
                                param_293 = 1f;
                                let _e1241 = frHv_u0028_f1_u003b_f1_u003b((&param_292), (&param_293));
                                let _e1242 = i_11;
                                hh = fract((_e1241 + (f32(_e1242) * 0.37f)));
                                let _e1247 = hh;
                                param_294 = _e1247;
                                let _e1248 = fr_hue2rgb_u0028_f1_u003b((&param_294));
                                tc_2 = mix(_e1248, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1251 = q_7[0u];
                                let _e1252 = (*T_2);
                                let _e1256 = q_7[1u];
                                let _e1257 = (*T_2);
                                let _e1261 = seed_3;
                                param_295 = (vec2<f32>((_e1251 / (_e1252 * 0.03f)), (_e1256 / (_e1257 * 0.6f))) + vec2(_e1261));
                                let _e1264 = frN_u0028_vf2_u003b((&param_295));
                                let _e1267 = tc_2;
                                tc_2 = (_e1267 * (0.94f + (0.06f * _e1264)));
                                let _e1269 = th;
                                let _e1272 = q_7[1u];
                                param_296 = 0f;
                                param_297 = (_e1269 * 0.5f);
                                param_298 = abs(_e1272);
                                let _e1274 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_296), (&param_297), (&param_298));
                                let _e1277 = tc_2;
                                tc_2 = (_e1277 + vec3((0.05f * (1f - _e1274))));
                                let _e1280 = inT;
                                let _e1282 = tA;
                                param_299 = _e1282;
                                let _e1283 = tC;
                                param_300 = _e1283;
                                param_301 = (_e1280 * 0.8f);
                                let _e1284 = tc_2;
                                param_302 = _e1284;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_299), (&param_300), (&param_301), (&param_302));
                                let _e1285 = param_299;
                                tA = _e1285;
                                let _e1286 = param_300;
                                tC = _e1286;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1287 = i_11;
                                i_11 = (_e1287 + 1i);
                            }
                        }
                        let _e1289 = fc;
                        let _e1290 = tC;
                        let _e1291 = tA;
                        fc = mix(_e1289, _e1290, vec3(_e1291));
                        let _e1294 = tA;
                        innerA = _e1294;
                        let _e1295 = tC;
                        innerC = _e1295;
                    } else {
                        let _e1296 = (*st_1);
                        if (_e1296 == 6i) {
                            let _e1298 = seed_3;
                            param_303 = _e1298;
                            param_304 = 1f;
                            let _e1299 = frHv_u0028_f1_u003b_f1_u003b((&param_303), (&param_304));
                            v0_ = _e1299;
                            let _e1300 = seed_3;
                            param_305 = _e1300;
                            param_306 = 2f;
                            let _e1301 = frHv_u0028_f1_u003b_f1_u003b((&param_305), (&param_306));
                            v1_ = _e1301;
                            let _e1302 = seed_3;
                            param_307 = _e1302;
                            param_308 = 3f;
                            let _e1303 = frHv_u0028_f1_u003b_f1_u003b((&param_307), (&param_308));
                            v2_ = _e1303;
                            let _e1304 = seed_3;
                            param_309 = _e1304;
                            param_310 = 4f;
                            let _e1305 = frHv_u0028_f1_u003b_f1_u003b((&param_309), (&param_310));
                            v3_ = _e1305;
                            let _e1306 = seed_3;
                            param_311 = _e1306;
                            param_312 = 5f;
                            let _e1307 = frHv_u0028_f1_u003b_f1_u003b((&param_311), (&param_312));
                            v4_ = _e1307;
                            let _e1308 = (*T_2);
                            let _e1309 = v0_;
                            let _e1314 = unnamed_2.B_P[81i];
                            bk = ((_e1308 * mix(0.45f, 0.95f, _e1309)) * ((0.7f + ((0.6f * _e1314) * 0f)) + 0f));
                            let _e1320 = v3_;
                            let _e1323 = mh;
                            let _e1327 = unnamed_2.B_P[86i];
                            let _e1329 = mh;
                            rP = (((0.004f + (0.03f * _e1320)) * _e1323) + ((_e1327 * 0.3f) * _e1329));
                            let _e1332 = p_11;
                            let _e1333 = (*T_2);
                            let _e1337 = seed_3;
                            param_313 = ((_e1332 / vec2((_e1333 * 0.7f))) + vec2(_e1337));
                            let _e1340 = frFbm_u0028_vf2_u003b((&param_313));
                            let _e1342 = p_11;
                            let _e1343 = (*T_2);
                            let _e1347 = seed_3;
                            param_314 = ((_e1342 / vec2((_e1343 * 0.1f))) + vec2(_e1347));
                            let _e1350 = frN_u0028_vf2_u003b((&param_314));
                            nP = ((_e1340 * 0.65f) + (_e1350 * 0.35f));
                            let _e1353 = p_11;
                            param_315 = _e1353;
                            let _e1354 = (*hp_1);
                            param_316 = _e1354;
                            let _e1355 = rP;
                            param_317 = _e1355;
                            let _e1356 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_315), (&param_316), (&param_317));
                            let _e1357 = nP;
                            let _e1358 = (*T_2);
                            let _e1361 = rough;
                            sdP = (_e1356 + (((_e1357 * _e1358) * 0.05f) * (0.4f + (_e1361 * 1.5f))));
                            let _e1366 = aa;
                            param_318 = -(_e1366);
                            let _e1368 = aa;
                            param_319 = _e1368;
                            let _e1369 = sdP;
                            param_320 = _e1369;
                            let _e1370 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_318), (&param_319), (&param_320));
                            cov_1 = (1f - _e1370);
                            let _e1372 = p_11;
                            let _e1373 = (*T_2);
                            let _e1374 = v1_;
                            let _e1379 = seed_3;
                            param_321 = (((_e1372 / vec2((_e1373 * mix(1.2f, 3f, _e1374)))) + vec2((_e1379 * 1.1f))) + vec2(3f));
                            let _e1385 = frFbm_u0028_vf2_u003b((&param_321));
                            let _e1387 = bk;
                            let _e1389 = v2_;
                            let _e1392 = rough;
                            wv = ((((_e1385 - 0.5f) * _e1387) * mix(0.5f, 1.3f, _e1389)) * (0.5f + _e1392));
                            let _e1395 = bk;
                            let _e1396 = v4_;
                            let _e1399 = rP;
                            rO = ((_e1395 * mix(0.8f, 2.4f, _e1396)) + _e1399);
                            let _e1401 = (*hp_1);
                            let _e1402 = bk;
                            let _e1405 = p_11;
                            param_322 = _e1405;
                            param_323 = (_e1401 + vec2(_e1402));
                            let _e1406 = rO;
                            param_324 = _e1406;
                            let _e1407 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_322), (&param_323), (&param_324));
                            let _e1408 = wv;
                            let _e1410 = p_11;
                            let _e1411 = (*T_2);
                            let _e1415 = seed_3;
                            param_325 = (((_e1410 / vec2((_e1411 * 0.06f))) + vec2(_e1415)) + vec2(9f));
                            let _e1420 = frN_u0028_vf2_u003b((&param_325));
                            let _e1422 = (*T_2);
                            let _e1425 = rough;
                            sdB = ((_e1407 - _e1408) + ((((_e1420 - 0.5f) * _e1422) * 0.05f) * (0.3f + _e1425)));
                            let _e1429 = aa;
                            param_326 = -(_e1429);
                            let _e1431 = aa;
                            param_327 = _e1431;
                            let _e1432 = sdB;
                            param_328 = _e1432;
                            let _e1433 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_326), (&param_327), (&param_328));
                            blk = (1f - _e1433);
                            let _e1435 = (*T_2);
                            cell_4 = max((_e1435 * 0.07f), 1.5f);
                            let _e1438 = (*dO_1);
                            let _e1439 = cell_4;
                            cp = floor((_e1438 / vec2(_e1439)));
                            let _e1443 = cp;
                            let _e1444 = seed_3;
                            param_329 = (_e1443 + vec2((_e1444 * 0.37f)));
                            let _e1448 = fr_hash12_u0028_vf2_u003b((&param_329));
                            sp_2 = _e1448;
                            let _e1449 = sdB;
                            let _e1452 = (*T_2);
                            nearB = exp((-(max(_e1449, 0f)) / (_e1452 * 0.22f)));
                            let _e1456 = rough;
                            param_330 = (0.82f - (0.2f * _e1456));
                            param_331 = 0.97f;
                            let _e1459 = sp_2;
                            param_332 = _e1459;
                            let _e1460 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_330), (&param_331), (&param_332));
                            let _e1461 = nearB;
                            let _e1463 = sdB;
                            dotR = ((_e1460 * _e1461) * step(0f, _e1463));
                            let _e1466 = (*dO_1);
                            let _e1467 = cell_4;
                            cf = (fract((_e1466 / vec2(_e1467))) - vec2(0.5f));
                            let _e1473 = dotR;
                            let _e1474 = cf;
                            let _e1476 = cp;
                            param_333 = (_e1476 + vec2(7f));
                            let _e1479 = fr_hash12_u0028_vf2_u003b((&param_333));
                            param_334 = 0.25f;
                            param_335 = 0.5f;
                            param_336 = (length(_e1474) / (0.5f + (0.4f * _e1479)));
                            let _e1483 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_334), (&param_335), (&param_336));
                            spl = (_e1473 * (1f - _e1483));
                            let _e1486 = blk;
                            let _e1487 = spl;
                            blk = max(_e1486, _e1487);
                            let _e1489 = col_1;
                            paper = _e1489;
                            let _e1490 = paper;
                            let _e1491 = shadow;
                            let _e1495 = blk;
                            fc = mix((_e1490 * (1f - (_e1491 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1495));
                            let _e1498 = sdP;
                            let _e1502 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1498), 0f)) / max((_e1502 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1509 = (*st_1);
                            if (_e1509 == 7i) {
                                let _e1511 = seed_3;
                                param_337 = _e1511;
                                param_338 = 1f;
                                let _e1512 = frHv_u0028_f1_u003b_f1_u003b((&param_337), (&param_338));
                                v0_1 = _e1512;
                                let _e1513 = seed_3;
                                param_339 = _e1513;
                                param_340 = 2f;
                                let _e1514 = frHv_u0028_f1_u003b_f1_u003b((&param_339), (&param_340));
                                v1_1 = _e1514;
                                let _e1515 = seed_3;
                                param_341 = _e1515;
                                param_342 = 3f;
                                let _e1516 = frHv_u0028_f1_u003b_f1_u003b((&param_341), (&param_342));
                                v2_1 = _e1516;
                                let _e1517 = seed_3;
                                param_343 = _e1517;
                                param_344 = 4f;
                                let _e1518 = frHv_u0028_f1_u003b_f1_u003b((&param_343), (&param_344));
                                v3_1 = _e1518;
                                let _e1519 = seed_3;
                                param_345 = _e1519;
                                param_346 = 5f;
                                let _e1520 = frHv_u0028_f1_u003b_f1_u003b((&param_345), (&param_346));
                                v4_1 = _e1520;
                                let _e1521 = v2_1;
                                if (_e1521 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1523 = v2_1;
                                    if (_e1523 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1525 = v2_1;
                                        local_11 = select(3i, 2i, (_e1525 < 0.78f));
                                    }
                                    let _e1528 = local_11;
                                    local_10 = _e1528;
                                }
                                let _e1529 = local_10;
                                tm = _e1529;
                                let _e1530 = (*T_2);
                                let _e1531 = v0_1;
                                bk_1 = (_e1530 * mix(0.45f, 0.85f, _e1531));
                                let _e1534 = bk_1;
                                let _e1535 = tm;
                                if (_e1535 == 0i) {
                                    let _e1537 = (*T_2);
                                    let _e1539 = v1_1;
                                    local_12 = ((_e1537 * 0.15f) * _e1539);
                                } else {
                                    let _e1541 = (*T_2);
                                    let _e1542 = v1_1;
                                    local_12 = (_e1541 * mix(0.62f, 0.95f, _e1542));
                                }
                                let _e1545 = local_12;
                                bkB = (_e1534 + _e1545);
                                let _e1547 = v3_1;
                                let _e1550 = mh;
                                let _e1554 = unnamed_2.B_P[86i];
                                let _e1556 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1547)) * _e1550) + ((_e1554 * 0.3f) * _e1556));
                                let _e1559 = p_11;
                                param_347 = _e1559;
                                let _e1560 = (*hp_1);
                                param_348 = _e1560;
                                let _e1561 = rP_1;
                                param_349 = _e1561;
                                let _e1562 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_347), (&param_348), (&param_349));
                                sdPh = _e1562;
                                let _e1563 = p_11;
                                let _e1564 = (*T_2);
                                let _e1568 = seed_3;
                                param_350 = ((_e1563 / vec2((_e1564 * 0.5f))) + vec2(_e1568));
                                let _e1571 = frFbm_u0028_vf2_u003b((&param_350));
                                let _e1573 = p_11;
                                let _e1574 = (*T_2);
                                let _e1578 = seed_3;
                                param_351 = ((_e1573 / vec2((_e1574 * 0.08f))) + vec2(_e1578));
                                let _e1581 = frN_u0028_vf2_u003b((&param_351));
                                nP_1 = ((_e1571 * 0.7f) + (_e1581 * 0.3f));
                                let _e1584 = sdPh;
                                let _e1585 = nP_1;
                                let _e1586 = (*T_2);
                                let _e1589 = rough;
                                sdP_1 = (_e1584 + (((_e1585 * _e1586) * 0.07f) * (0.3f + (_e1589 * 1.4f))));
                                let _e1594 = aa;
                                param_352 = -(_e1594);
                                let _e1596 = aa;
                                param_353 = _e1596;
                                let _e1597 = sdP_1;
                                param_354 = _e1597;
                                let _e1598 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                cov_1 = (1f - _e1598);
                                let _e1600 = (*hp_1);
                                let _e1601 = bk_1;
                                let _e1602 = bk_1;
                                let _e1603 = bkB;
                                hpB = (_e1600 + vec2<f32>(_e1601, ((_e1602 + _e1603) * 0.5f)));
                                let _e1608 = bk_1;
                                let _e1609 = bkB;
                                cB = vec2<f32>(0f, ((_e1608 - _e1609) * 0.5f));
                                let _e1613 = p_11;
                                let _e1614 = cB;
                                let _e1616 = bk_1;
                                let _e1617 = v3_1;
                                param_355 = (_e1613 - _e1614);
                                let _e1620 = hpB;
                                param_356 = _e1620;
                                param_357 = (_e1616 * mix(0.5f, 1.8f, _e1617));
                                let _e1621 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_355), (&param_356), (&param_357));
                                sdB_1 = _e1621;
                                let _e1622 = p_11;
                                let _e1623 = (*T_2);
                                let _e1627 = seed_3;
                                param_358 = (((_e1622 / vec2((_e1623 * 0.9f))) + vec2((_e1627 * 1.3f))) + vec2(5f));
                                let _e1633 = frFbm_u0028_vf2_u003b((&param_358));
                                let _e1635 = (*T_2);
                                let _e1638 = rough;
                                let _e1641 = p_11;
                                let _e1642 = (*T_2);
                                let _e1646 = seed_3;
                                param_359 = (((_e1641 / vec2((_e1642 * 0.12f))) + vec2(_e1646)) + vec2(11f));
                                let _e1651 = frN_u0028_vf2_u003b((&param_359));
                                let _e1653 = (*T_2);
                                let _e1657 = sdB_1;
                                sdB_1 = (_e1657 + (((((_e1633 - 0.5f) * _e1635) * 0.22f) * (0.3f + _e1638)) + (((_e1651 - 0.5f) * _e1653) * 0.05f)));
                                let _e1659 = aa;
                                param_360 = -(_e1659);
                                let _e1661 = aa;
                                param_361 = _e1661;
                                let _e1662 = sdB_1;
                                param_362 = _e1662;
                                let _e1663 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                blk_1 = (1f - _e1663);
                                let _e1665 = v4_1;
                                let _e1667 = p_11;
                                let _e1668 = (*T_2);
                                let _e1672 = seed_3;
                                param_363 = ((_e1667 / vec2((_e1668 * 0.3f))) + vec2((_e1672 * 2f)));
                                let _e1676 = frN_u0028_vf2_u003b((&param_363));
                                param_364 = mix(0.95f, 0.72f, _e1665);
                                param_365 = 0.94f;
                                param_366 = _e1676;
                                let _e1677 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_364), (&param_365), (&param_366));
                                let _e1678 = (*T_2);
                                param_367 = (-(_e1678) * 0.25f);
                                param_368 = 0f;
                                let _e1681 = sdB_1;
                                param_369 = _e1681;
                                let _e1682 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_367), (&param_368), (&param_369));
                                nib = (_e1677 * _e1682);
                                let _e1684 = nib;
                                let _e1686 = blk_1;
                                blk_1 = (_e1686 * (1f - _e1684));
                                let _e1688 = col_1;
                                let _e1689 = shadow;
                                let _e1693 = blk_1;
                                fc = mix((_e1688 * (1f - (_e1689 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1693));
                                let _e1696 = seed_3;
                                param_370 = _e1696;
                                param_371 = 6f;
                                let _e1697 = frHv_u0028_f1_u003b_f1_u003b((&param_370), (&param_371));
                                mir = (_e1697 > 0.5f);
                                let _e1699 = mir;
                                if _e1699 {
                                    let _e1701 = (*hp_1)[0u];
                                    let _e1704 = p_11[0u];
                                    local_13 = ((_e1701 * 0.94f) - _e1704);
                                } else {
                                    let _e1707 = p_11[0u];
                                    let _e1709 = (*hp_1)[0u];
                                    local_13 = (_e1707 + (_e1709 * 0.94f));
                                }
                                let _e1712 = local_13;
                                run = _e1712;
                                txt = 0f;
                                let _e1713 = tm;
                                if (_e1713 == 3i) {
                                    let _e1715 = bkB;
                                    h_6 = (_e1715 * 0.16f);
                                    let _e1717 = run;
                                    let _e1719 = p_11[1u];
                                    let _e1721 = (*hp_1)[1u];
                                    let _e1722 = bkB;
                                    param_372 = 0i;
                                    param_373 = vec2<f32>(_e1717, (_e1719 + (_e1721 + (_e1722 * 0.36f))));
                                    let _e1727 = h_6;
                                    param_374 = _e1727;
                                    let _e1728 = (*txtW);
                                    param_375 = _e1728;
                                    let _e1729 = (*zoom_2);
                                    param_376 = _e1729;
                                    let _e1730 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_372), (&param_373), (&param_374), (&param_375), (&param_376));
                                    t0_ = _e1730;
                                    let _e1731 = run;
                                    let _e1733 = p_11[1u];
                                    let _e1735 = (*hp_1)[1u];
                                    let _e1736 = bkB;
                                    param_377 = 2i;
                                    param_378 = vec2<f32>(_e1731, (_e1733 + (_e1735 + (_e1736 * 0.7f))));
                                    let _e1741 = h_6;
                                    param_379 = _e1741;
                                    let _e1742 = (*txtW);
                                    param_380 = _e1742;
                                    let _e1743 = (*zoom_2);
                                    param_381 = _e1743;
                                    let _e1744 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t2_1 = _e1744;
                                    let _e1745 = t0_;
                                    let _e1746 = t2_1;
                                    txt = max(_e1745, _e1746);
                                } else {
                                    let _e1748 = tm;
                                    if (_e1748 == 1i) {
                                        let _e1750 = run;
                                        let _e1752 = p_11[1u];
                                        let _e1754 = (*hp_1)[1u];
                                        let _e1755 = bkB;
                                        let _e1760 = bkB;
                                        param_382 = 0i;
                                        param_383 = vec2<f32>(_e1750, (_e1752 + (_e1754 + (_e1755 * 0.62f))));
                                        param_384 = (_e1760 * 0.24f);
                                        let _e1762 = (*txtW);
                                        param_385 = _e1762;
                                        let _e1763 = (*zoom_2);
                                        param_386 = _e1763;
                                        let _e1764 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                        txt = _e1764;
                                    } else {
                                        let _e1765 = tm;
                                        if (_e1765 == 2i) {
                                            let _e1767 = run;
                                            let _e1769 = p_11[1u];
                                            let _e1771 = (*hp_1)[1u];
                                            let _e1772 = bkB;
                                            let _e1777 = bkB;
                                            param_387 = 2i;
                                            param_388 = vec2<f32>(_e1767, (_e1769 + (_e1771 + (_e1772 * 0.62f))));
                                            param_389 = (_e1777 * 0.24f);
                                            let _e1779 = (*txtW);
                                            param_390 = _e1779;
                                            let _e1780 = (*zoom_2);
                                            param_391 = _e1780;
                                            let _e1781 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                            txt = _e1781;
                                        }
                                    }
                                }
                                let _e1782 = fc;
                                let _e1783 = (*txtC);
                                let _e1784 = txt;
                                let _e1785 = blk_1;
                                let _e1788 = p_11[0u];
                                let _e1791 = (*hp_1)[0u];
                                fc = mix(_e1782, _e1783, vec3((((_e1784 * _e1785) * step(abs(_e1788), (_e1791 * 0.97f))) * 0.9f)));
                                let _e1798 = sdP_1;
                                let _e1802 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1798), 0f)) / max((_e1802 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1808 = (*st_1);
                                if (_e1808 == 8i) {
                                    let _e1810 = seed_3;
                                    param_392 = _e1810;
                                    param_393 = 1f;
                                    let _e1811 = frHv_u0028_f1_u003b_f1_u003b((&param_392), (&param_393));
                                    r0_ = _e1811;
                                    let _e1812 = seed_3;
                                    param_394 = _e1812;
                                    param_395 = 2f;
                                    let _e1813 = frHv_u0028_f1_u003b_f1_u003b((&param_394), (&param_395));
                                    r1_ = _e1813;
                                    let _e1814 = seed_3;
                                    param_396 = _e1814;
                                    param_397 = 3f;
                                    let _e1815 = frHv_u0028_f1_u003b_f1_u003b((&param_396), (&param_397));
                                    r2_ = _e1815;
                                    let _e1816 = seed_3;
                                    param_398 = _e1816;
                                    param_399 = 4f;
                                    let _e1817 = frHv_u0028_f1_u003b_f1_u003b((&param_398), (&param_399));
                                    r3_ = _e1817;
                                    let _e1818 = seed_3;
                                    param_400 = _e1818;
                                    param_401 = 5f;
                                    let _e1819 = frHv_u0028_f1_u003b_f1_u003b((&param_400), (&param_401));
                                    r4_1 = _e1819;
                                    let _e1820 = seed_3;
                                    param_402 = _e1820;
                                    param_403 = 6f;
                                    let _e1821 = frHv_u0028_f1_u003b_f1_u003b((&param_402), (&param_403));
                                    r5_ = _e1821;
                                    let _e1822 = r0_;
                                    if (_e1822 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1824 = r0_;
                                        local_14 = select(2i, 1i, (_e1824 < 0.8f));
                                    }
                                    let _e1827 = local_14;
                                    sideMode = _e1827;
                                    let _e1828 = r1_;
                                    ci = i32(floor((_e1828 * 4f)));
                                    let _e1832 = ci;
                                    if (_e1832 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1834 = ci;
                                        if (_e1834 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1836 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1836 == 2i)));
                                        }
                                        let _e1840 = local_16;
                                        local_15 = _e1840;
                                    }
                                    let _e1841 = local_15;
                                    gc_1 = _e1841;
                                    let _e1842 = ci;
                                    if (_e1842 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1844 = ci;
                                        if (_e1844 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1846 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1846 == 2i)));
                                        }
                                        let _e1850 = local_18;
                                        local_17 = _e1850;
                                    }
                                    let _e1851 = local_17;
                                    lc = _e1851;
                                    let _e1852 = (*T_2);
                                    let _e1853 = r2_;
                                    bk_2 = (_e1852 * mix(0.3f, 0.75f, _e1853));
                                    let _e1856 = r3_;
                                    let _e1859 = mh;
                                    let _e1863 = unnamed_2.B_P[86i];
                                    let _e1865 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1856)) * _e1859) + ((_e1863 * 0.3f) * _e1865));
                                    let _e1868 = p_11;
                                    param_404 = _e1868;
                                    let _e1869 = (*hp_1);
                                    param_405 = _e1869;
                                    let _e1870 = rP_2;
                                    param_406 = _e1870;
                                    let _e1871 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_404), (&param_405), (&param_406));
                                    let _e1872 = p_11;
                                    let _e1873 = (*T_2);
                                    let _e1877 = seed_3;
                                    param_407 = ((_e1872 / vec2((_e1873 * 0.5f))) + vec2(_e1877));
                                    let _e1880 = frFbm_u0028_vf2_u003b((&param_407));
                                    let _e1881 = (*T_2);
                                    let _e1884 = rough;
                                    sdP_2 = (_e1871 + (((_e1880 * _e1881) * 0.03f) * (0.3f + _e1884)));
                                    let _e1888 = aa;
                                    param_408 = -(_e1888);
                                    let _e1890 = aa;
                                    param_409 = _e1890;
                                    let _e1891 = sdP_2;
                                    param_410 = _e1891;
                                    let _e1892 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_408), (&param_409), (&param_410));
                                    cov_1 = (1f - _e1892);
                                    let _e1894 = (*hp_1);
                                    let _e1895 = bk_2;
                                    let _e1898 = rP_2;
                                    let _e1899 = bk_2;
                                    let _e1901 = p_11;
                                    param_411 = _e1901;
                                    param_412 = (_e1894 + vec2(_e1895));
                                    param_413 = (_e1898 + _e1899);
                                    let _e1902 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_411), (&param_412), (&param_413));
                                    let _e1903 = p_11;
                                    let _e1904 = (*T_2);
                                    let _e1908 = seed_3;
                                    param_414 = ((_e1903 / vec2((_e1904 * 0.8f))) + vec2((_e1908 * 1.3f)));
                                    let _e1912 = frFbm_u0028_vf2_u003b((&param_414));
                                    let _e1914 = (*T_2);
                                    let _e1917 = rough;
                                    sdB_2 = (_e1902 + ((((_e1912 - 0.5f) * _e1914) * 0.18f) * (0.3f + _e1917)));
                                    let _e1921 = aa;
                                    param_415 = -(_e1921);
                                    let _e1923 = aa;
                                    param_416 = _e1923;
                                    let _e1924 = sdB_2;
                                    param_417 = _e1924;
                                    let _e1925 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_415), (&param_416), (&param_417));
                                    blk_2 = (1f - _e1925);
                                    let _e1927 = col_1;
                                    let _e1928 = shadow;
                                    let _e1932 = blk_2;
                                    fc = mix((_e1927 * (1f - (_e1928 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1932));
                                    let _e1936 = (*hp_1)[1u];
                                    let _e1937 = r4_1;
                                    per_1 = (_e1936 * mix(0.3f, 0.6f, _e1937));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_12 = 0i;
                                    loop {
                                        let _e1940 = i_12;
                                        if (_e1940 < 2i) {
                                            let _e1942 = sideMode;
                                            let _e1943 = (_e1942 == 1i);
                                            phi_2576_ = _e1943;
                                            if !(_e1943) {
                                                let _e1945 = sideMode;
                                                let _e1947 = i_12;
                                                phi_2576_ = ((_e1945 == 0i) && (_e1947 == 0i));
                                            }
                                            let _e1951 = phi_2576_;
                                            phi_2585_ = _e1951;
                                            if !(_e1951) {
                                                let _e1953 = sideMode;
                                                let _e1955 = i_12;
                                                phi_2585_ = ((_e1953 == 2i) && (_e1955 == 1i));
                                            }
                                            let _e1959 = phi_2585_;
                                            on = _e1959;
                                            let _e1960 = on;
                                            if !(_e1960) {
                                                continue;
                                            }
                                            let _e1962 = i_12;
                                            fi_2 = f32(_e1962);
                                            let _e1964 = i_12;
                                            if (_e1964 == 0i) {
                                                let _e1967 = p_11[0u];
                                                let _e1969 = (*hp_1)[0u];
                                                local_19 = -((_e1967 + _e1969));
                                            } else {
                                                let _e1973 = p_11[0u];
                                                let _e1975 = (*hp_1)[0u];
                                                local_19 = (_e1973 - _e1975);
                                            }
                                            let _e1977 = local_19;
                                            xo = _e1977;
                                            let _e1979 = p_11[1u];
                                            let _e1981 = (*hp_1)[1u];
                                            let _e1983 = per_1;
                                            let _e1985 = seed_3;
                                            let _e1986 = fi_2;
                                            param_418 = vec2<f32>(_e1985, (1f + (_e1986 * 5f)));
                                            let _e1990 = frN_u0028_vf2_u003b((&param_418));
                                            let _e1993 = fi_2;
                                            ph = fract(((((_e1979 + _e1981) / _e1983) + (0.3f * _e1990)) + (_e1993 * 0.37f)));
                                            param_419 = 0.08f;
                                            param_420 = 0.2f;
                                            let _e1997 = ph;
                                            param_421 = _e1997;
                                            let _e1998 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_419), (&param_420), (&param_421));
                                            param_422 = 0.55f;
                                            param_423 = 0.7f;
                                            let _e1999 = ph;
                                            param_424 = _e1999;
                                            let _e2000 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_422), (&param_423), (&param_424));
                                            pat = (_e1998 * (1f - _e2000));
                                            let _e2003 = p_11;
                                            let _e2004 = (*T_2);
                                            let _e2009 = seed_3;
                                            let _e2012 = fi_2;
                                            param_425 = (((_e2003 / vec2(max((_e2004 * 0.15f), 1f))) + vec2(_e2009)) + vec2((_e2012 * 3f)));
                                            let _e2016 = frN_u0028_vf2_u003b((&param_425));
                                            nn = (0.65f + (0.35f * _e2016));
                                            let _e2019 = xo;
                                            let _e2020 = bk_2;
                                            let _e2025 = bk_2;
                                            let _e2030 = pat;
                                            let _e2032 = nn;
                                            g_1 = ((exp((-(abs((_e2019 + (_e2020 * 0.15f)))) / ((_e2025 * 0.9f) + 1f))) * _e2030) * _e2032);
                                            let _e2034 = gOutT;
                                            let _e2035 = g_1;
                                            let _e2036 = aa;
                                            param_426 = -(_e2036);
                                            let _e2038 = aa;
                                            param_427 = _e2038;
                                            let _e2039 = xo;
                                            param_428 = _e2039;
                                            let _e2040 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_426), (&param_427), (&param_428));
                                            gOutT = max(_e2034, (_e2035 * _e2040));
                                            let _e2043 = gInT;
                                            let _e2044 = g_1;
                                            let _e2045 = aa;
                                            param_429 = -(_e2045);
                                            let _e2047 = aa;
                                            param_430 = _e2047;
                                            let _e2048 = xo;
                                            param_431 = _e2048;
                                            let _e2049 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_429), (&param_430), (&param_431));
                                            gInT = max(_e2043, ((_e2044 * (1f - _e2049)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2054 = i_12;
                                            i_12 = (_e2054 + 1i);
                                        }
                                    }
                                    let _e2056 = fc;
                                    let _e2057 = gc_1;
                                    let _e2058 = gOutT;
                                    let _e2061 = blk_2;
                                    fc = mix(_e2056, _e2057, vec3((clamp((_e2058 * 0.95f), 0f, 1f) * _e2061)));
                                    let _e2065 = sdP_2;
                                    let _e2069 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2065), 0f)) / max((_e2069 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2075 = A_2;
                                    param_432 = _e2075;
                                    let _e2076 = C_1;
                                    param_433 = _e2076;
                                    let _e2077 = a1_;
                                    param_434 = _e2077;
                                    param_435 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_432), (&param_433), (&param_434), (&param_435));
                                    let _e2078 = param_432;
                                    A_2 = _e2078;
                                    let _e2079 = param_433;
                                    C_1 = _e2079;
                                    let _e2080 = A_2;
                                    param_436 = _e2080;
                                    let _e2081 = C_1;
                                    param_437 = _e2081;
                                    let _e2082 = gInT;
                                    param_438 = _e2082;
                                    let _e2083 = gc_1;
                                    param_439 = _e2083;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_436), (&param_437), (&param_438), (&param_439));
                                    let _e2084 = param_436;
                                    A_2 = _e2084;
                                    let _e2085 = param_437;
                                    C_1 = _e2085;
                                    let _e2086 = r5_;
                                    if (_e2086 > 0.45f) {
                                        let _e2088 = r5_;
                                        cx = select(-1f, 1f, (_e2088 > 0.72f));
                                        let _e2091 = r5_;
                                        let _e2093 = r5_;
                                        cy = select(-1f, 1f, ((_e2091 > 0.58f) && (_e2093 < 0.86f)));
                                        let _e2097 = cx;
                                        let _e2098 = cy;
                                        let _e2100 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2097, _e2098) * _e2100);
                                        let _e2102 = p_11;
                                        let _e2103 = cc_1;
                                        let _e2106 = mh;
                                        dl_2 = max((length((_e2102 - _e2103)) / (_e2106 * 0.5f)), 0.000001f);
                                        let _e2110 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2110, 1.6f))));
                                        let _e2115 = A_2;
                                        param_440 = _e2115;
                                        let _e2116 = C_1;
                                        param_441 = _e2116;
                                        let _e2117 = lk;
                                        param_442 = _e2117;
                                        let _e2118 = lc;
                                        param_443 = _e2118;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_440), (&param_441), (&param_442), (&param_443));
                                        let _e2119 = param_440;
                                        A_2 = _e2119;
                                        let _e2120 = param_441;
                                        C_1 = _e2120;
                                    }
                                    let _e2121 = A_2;
                                    innerA = _e2121;
                                    let _e2122 = C_1;
                                    innerC = _e2122;
                                } else {
                                    let _e2123 = (*st_1);
                                    if (_e2123 == 9i) {
                                        let _e2126 = (*outSize_4)[1u];
                                        let _e2128 = (*outSize_4)[0u];
                                        pt = (_e2126 > _e2128);
                                        let _e2130 = pt;
                                        if _e2130 {
                                            let _e2131 = p_11;
                                            local_20 = _e2131.yx;
                                        } else {
                                            let _e2133 = p_11;
                                            local_20 = _e2133;
                                        }
                                        let _e2134 = local_20;
                                        pq = _e2134;
                                        let _e2135 = pt;
                                        if _e2135 {
                                            let _e2136 = (*hp_1);
                                            local_21 = _e2136.yx;
                                        } else {
                                            let _e2138 = (*hp_1);
                                            local_21 = _e2138;
                                        }
                                        let _e2139 = local_21;
                                        hq = _e2139;
                                        let _e2140 = pt;
                                        if _e2140 {
                                            let _e2141 = (*cv_1);
                                            local_22 = _e2141.yx;
                                        } else {
                                            let _e2143 = (*cv_1);
                                            local_22 = _e2143;
                                        }
                                        let _e2144 = local_22;
                                        Cq = (_e2144 * 0.5f);
                                        let _e2146 = seed_3;
                                        param_444 = _e2146;
                                        param_445 = 1f;
                                        let _e2147 = frHv_u0028_f1_u003b_f1_u003b((&param_444), (&param_445));
                                        s0_1 = _e2147;
                                        let _e2148 = seed_3;
                                        param_446 = _e2148;
                                        param_447 = 2f;
                                        let _e2149 = frHv_u0028_f1_u003b_f1_u003b((&param_446), (&param_447));
                                        s1_ = _e2149;
                                        let _e2150 = seed_3;
                                        param_448 = _e2150;
                                        param_449 = 3f;
                                        let _e2151 = frHv_u0028_f1_u003b_f1_u003b((&param_448), (&param_449));
                                        s2_ = _e2151;
                                        let _e2152 = seed_3;
                                        param_450 = _e2152;
                                        param_451 = 4f;
                                        let _e2153 = frHv_u0028_f1_u003b_f1_u003b((&param_450), (&param_451));
                                        s3_ = _e2153;
                                        let _e2154 = seed_3;
                                        param_452 = _e2154;
                                        param_453 = 5f;
                                        let _e2155 = frHv_u0028_f1_u003b_f1_u003b((&param_452), (&param_453));
                                        s4_ = _e2155;
                                        let _e2156 = s0_1;
                                        let _e2159 = mh;
                                        let _e2163 = unnamed_2.B_P[86i];
                                        let _e2165 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2156)) * _e2159) + ((_e2163 * 0.3f) * _e2165));
                                        let _e2168 = p_11;
                                        param_454 = _e2168;
                                        let _e2169 = (*hp_1);
                                        param_455 = _e2169;
                                        let _e2170 = rP_3;
                                        param_456 = _e2170;
                                        let _e2171 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_454), (&param_455), (&param_456));
                                        sd = _e2171;
                                        let _e2172 = aa;
                                        param_457 = -(_e2172);
                                        let _e2174 = aa;
                                        param_458 = _e2174;
                                        let _e2175 = sd;
                                        param_459 = _e2175;
                                        let _e2176 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_457), (&param_458), (&param_459));
                                        cov_1 = (1f - _e2176);
                                        let _e2179 = Cq[1u];
                                        let _e2181 = hq[1u];
                                        let _e2183 = (*T_2);
                                        band_1 = min((_e2179 - _e2181), (_e2183 * 1.9f));
                                        let _e2186 = col_1;
                                        fc = _e2186;
                                        let _e2187 = band_1;
                                        let _e2188 = s1_;
                                        pitch = (_e2187 * mix(1f, 1.28f, _e2188));
                                        let _e2192 = pq[0u];
                                        let _e2193 = pitch;
                                        k_9 = floor(((_e2192 / _e2193) + 0.5f));
                                        let _e2198 = pq[0u];
                                        let _e2199 = k_9;
                                        let _e2200 = pitch;
                                        lx = (_e2198 - (_e2199 * _e2200));
                                        let _e2204 = pq[1u];
                                        let _e2207 = hq[1u];
                                        let _e2208 = band_1;
                                        ly = (abs(_e2204) - (_e2207 + (_e2208 * 0.42f)));
                                        let _e2212 = pitch;
                                        let _e2213 = s2_;
                                        let _e2216 = band_1;
                                        let _e2217 = s2_;
                                        holeHp = vec2<f32>((_e2212 * mix(0.24f, 0.34f, _e2213)), (_e2216 * mix(0.17f, 0.22f, _e2217)));
                                        let _e2221 = lx;
                                        let _e2222 = ly;
                                        let _e2224 = band_1;
                                        let _e2225 = s3_;
                                        param_460 = vec2<f32>(_e2221, _e2222);
                                        let _e2228 = holeHp;
                                        param_461 = _e2228;
                                        param_462 = (_e2224 * mix(0.03f, 0.12f, _e2225));
                                        let _e2229 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_460), (&param_461), (&param_462));
                                        hole = _e2229;
                                        let _e2231 = hq[1u];
                                        let _e2233 = pq[1u];
                                        inBandZ = step(_e2231, abs(_e2233));
                                        let _e2236 = fc;
                                        let _e2237 = aa;
                                        param_463 = -(_e2237);
                                        let _e2239 = aa;
                                        param_464 = _e2239;
                                        let _e2240 = hole;
                                        param_465 = _e2240;
                                        let _e2241 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_463), (&param_464), (&param_465));
                                        let _e2243 = inBandZ;
                                        fc = mix(_e2236, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2241) * _e2243)));
                                        let _e2247 = s4_;
                                        mir_1 = (_e2247 > 0.5f);
                                        let _e2249 = seed_3;
                                        param_466 = _e2249;
                                        param_467 = 6f;
                                        let _e2250 = frHv_u0028_f1_u003b_f1_u003b((&param_466), (&param_467));
                                        sw_1 = (_e2250 > 0.5f);
                                        let _e2252 = band_1;
                                        h_7 = (_e2252 * 0.15f);
                                        let _e2255 = hq[1u];
                                        let _e2256 = band_1;
                                        yl = (_e2255 + (_e2256 * 0.8f));
                                        let _e2259 = mir_1;
                                        if _e2259 {
                                            let _e2261 = hq[0u];
                                            let _e2264 = pq[0u];
                                            local_23 = ((_e2261 * 0.9f) - _e2264);
                                        } else {
                                            let _e2267 = pq[0u];
                                            let _e2269 = hq[0u];
                                            local_23 = (_e2267 + (_e2269 * 0.9f));
                                        }
                                        let _e2272 = local_23;
                                        run_1 = _e2272;
                                        let _e2273 = sw_1;
                                        let _e2275 = run_1;
                                        let _e2277 = pq[1u];
                                        let _e2279 = yl;
                                        param_468 = select(0i, 1i, _e2273);
                                        param_469 = vec2<f32>(_e2275, (abs(_e2277) - _e2279));
                                        let _e2282 = h_7;
                                        param_470 = _e2282;
                                        let _e2283 = (*txtW);
                                        param_471 = _e2283;
                                        let _e2284 = (*zoom_2);
                                        param_472 = _e2284;
                                        let _e2285 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_468), (&param_469), (&param_470), (&param_471), (&param_472));
                                        top = _e2285;
                                        let _e2286 = sw_1;
                                        let _e2288 = run_1;
                                        let _e2290 = pq[1u];
                                        let _e2292 = yl;
                                        param_473 = select(1i, 0i, _e2286);
                                        param_474 = vec2<f32>(_e2288, (abs(_e2290) - _e2292));
                                        let _e2295 = h_7;
                                        param_475 = _e2295;
                                        let _e2296 = (*txtW);
                                        param_476 = _e2296;
                                        let _e2297 = (*zoom_2);
                                        param_477 = _e2297;
                                        let _e2298 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        bot = _e2298;
                                        let _e2300 = pq[1u];
                                        let _e2302 = top;
                                        let _e2303 = bot;
                                        txt_1 = select(_e2303, _e2302, (_e2300 > 0f));
                                        let _e2305 = fc;
                                        let _e2306 = (*txtC);
                                        let _e2307 = txt_1;
                                        let _e2308 = inBandZ;
                                        let _e2311 = pq[0u];
                                        let _e2314 = hq[0u];
                                        fc = mix(_e2305, _e2306, vec3((((_e2307 * _e2308) * step(abs(_e2311), (_e2314 * 0.96f))) * 0.92f)));
                                        let _e2321 = sd;
                                        let _e2325 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2321), 0f)) / max((_e2325 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2331 = shadow;
                                        let _e2333 = fc;
                                        fc = (_e2333 * (1f - _e2331));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2335 = cov_1;
    aOut = (1f - _e2335);
    let _e2337 = cov_1;
    let _e2338 = innerA;
    aIn = (_e2337 * _e2338);
    let _e2340 = aOut;
    let _e2341 = aIn;
    a_14 = (_e2340 + _e2341);
    let _e2343 = a_14;
    if (_e2343 > 0.0001f) {
        let _e2345 = fc;
        let _e2346 = aOut;
        let _e2348 = innerC;
        let _e2349 = aIn;
        let _e2352 = a_14;
        local_24 = (((_e2345 * _e2346) + (_e2348 * _e2349)) / vec3(_e2352));
    } else {
        let _e2355 = fc;
        local_24 = _e2355;
    }
    let _e2356 = local_24;
    rgb_2 = _e2356;
    let _e2357 = rgb_2;
    let _e2358 = a_14;
    return vec4<f32>(_e2357.x, _e2357.y, _e2357.z, _e2358);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_2: ptr<function, vec2<f32>>, g_2: ptr<function, FrameGeo>, outSize_5: ptr<function, vec2<f32>>, zoom_3: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_478: vec2<f32>;
    var param_479: vec2<f32>;
    var param_480: vec2<f32>;
    var param_481: f32;
    var param_482: i32;
    var param_483: vec2<f32>;
    var param_484: vec2<f32>;
    var param_485: f32;
    var param_486: vec4<f32>;
    var param_487: vec3<f32>;

    let _e503 = (*dO_2);
    param_478 = _e503;
    let _e505 = (*g_2).cen;
    param_479 = _e505;
    let _e507 = (*g_2).hp;
    param_480 = _e507;
    let _e509 = (*g_2).T;
    param_481 = _e509;
    let _e511 = (*g_2).st;
    param_482 = _e511;
    let _e512 = (*outSize_5);
    param_483 = _e512;
    let _e514 = (*g_2).cv;
    param_484 = _e514;
    let _e515 = (*zoom_3);
    param_485 = _e515;
    let _e516 = (*txtW_1);
    param_486 = _e516;
    let _e517 = (*txtC_1);
    param_487 = _e517;
    let _e518 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482), (&param_483), (&param_484), (&param_485), (&param_486), (&param_487));
    return _e518;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e491 = (*st_2);
    if (_e491 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e493 = (*st_2);
        if (_e493 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e495 = (*st_2);
            if (_e495 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e497 = (*st_2);
                if (_e497 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e499 = (*st_2);
                    if (_e499 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e501 = (*st_2);
                        if (_e501 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e503 = (*st_2);
                            if (_e503 == 9i) {
                                let _e505 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e505));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e508 = m_6;
    let _e509 = (*T_3);
    return (_e508 * _e509);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_6: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_3: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_488: i32;
    var param_489: f32;
    var param_490: bool;
    var scx: f32;
    var scy: f32;
    var local_25: f32;
    var phi_633_: bool;
    var phi_703_: bool;

    let _e499 = (*enabled);
    phi_633_ = _e499;
    if _e499 {
        let _e502 = unnamed_2.B_P[80i];
        phi_633_ = (_e502 > 0.5f);
    }
    let _e505 = phi_633_;
    g_3.on = _e505;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e512 = (*outSize_6);
    g_3.cv = _e512;
    let _e515 = g_3.on;
    if !(_e515) {
        let _e517 = g_3;
        return _e517;
    }
    let _e520 = unnamed_2.B_P[82i];
    eq = (_e520 > 0.5f);
    let _e524 = unnamed_2.B_P[80i];
    g_3.st = i32((_e524 + 0.5f));
    let _e529 = (*outSize_6)[0u];
    let _e531 = (*outSize_6)[1u];
    let _e535 = unnamed_2.B_P[81i];
    g_3.T = (min(_e529, _e531) * (0.012f + (0.2f * _e535)));
    let _e541 = (*outSize_6)[1u];
    let _e543 = (*outSize_6)[0u];
    let _e546 = g_3.st;
    param_488 = _e546;
    let _e548 = g_3.T;
    param_489 = _e548;
    param_490 = (_e541 > _e543);
    let _e549 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_488), (&param_489), (&param_490));
    mg = _e549;
    let _e550 = eq;
    if _e550 {
        let _e551 = (*canvasSize);
        g_3.cv = _e551;
        let _e554 = (*canvasSize)[0u];
        let _e555 = (_e554 < 0.5f);
        phi_703_ = _e555;
        if !(_e555) {
            let _e558 = (*canvasSize)[1u];
            phi_703_ = (_e558 < 0.5f);
        }
        let _e561 = phi_703_;
        if _e561 {
            let _e563 = (*outSize_6)[0u];
            let _e565 = mg[0u];
            let _e569 = (*outSize_6)[1u];
            let _e571 = mg[1u];
            let _e574 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e563 + (2f * _e565)), ((_e569 + _e571) + _e574)) + vec2(0.5f)));
        }
    }
    let _e582 = (*outSize_6)[0u];
    let _e584 = mg[0u];
    let _e588 = (*outSize_6)[0u];
    scx = ((_e582 - (2f * _e584)) / _e588);
    let _e591 = (*outSize_6)[1u];
    let _e593 = mg[1u];
    let _e596 = mg[2u];
    let _e599 = (*outSize_6)[1u];
    scy = (((_e591 - _e593) - _e596) / _e599);
    let _e601 = eq;
    if _e601 {
        local_25 = 1f;
    } else {
        let _e602 = scx;
        let _e603 = scy;
        local_25 = max(min(_e602, _e603), 0.05f);
    }
    let _e606 = local_25;
    g_3.sc = _e606;
    let _e609 = mg[2u];
    let _e611 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e609 - _e611) * 0.5f));
    let _e616 = (*outSize_6);
    let _e619 = g_3.sc;
    g_3.hp = ((_e616 * 0.5f) * _e619);
    let _e622 = g_3;
    return _e622;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_7: vec2<f32>;
    var fg: FrameGeo;
    var param_491: vec2<f32>;
    var param_492: vec2<f32>;
    var param_493: bool;
    var cvSize: vec2<f32>;
    var size_3: vec2<f32>;
    var dO_3: vec2<f32>;
    var dU: vec2<f32>;
    var local_26: vec2<f32>;
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp_3: vec2<f32>;
    var uv_10: vec2<f32>;
    var fuv_5: vec2<f32>;
    var frL: vec4<f32>;
    var param_494: vec2<f32>;
    var param_495: FrameGeo;
    var param_496: vec2<f32>;
    var param_497: f32;
    var param_498: vec4<f32>;
    var param_499: vec3<f32>;
    var param_500: vec4<f32>;
    var param_501: vec2<f32>;
    var param_502: vec2<f32>;
    var param_503: f32;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var fo_1: vec3<f32>;
    var local_27: vec3<f32>;
    var param_504: vec3<f32>;
    var param_505: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_506: vec4<f32>;
    var base_1: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var local_28: f32;
    var dv_1: vec2<f32>;
    var ak: f32;
    var ab_1: vec3<f32>;
    var o_2: vec2<f32>;
    var da: vec2<f32>;
    var db: vec2<f32>;
    var ua: vec2<f32>;
    var ub: vec2<f32>;
    var param_507: vec4<f32>;
    var param_508: vec4<f32>;
    var param_509: vec3<f32>;
    var param_510: vec2<f32>;
    var param_511: vec2<f32>;
    var param_512: vec2<f32>;
    var param_513: vec2<f32>;
    var param_514: vec4<f32>;
    var org: vec3<f32>;
    var c_20: vec3<f32>;
    var t_3: vec2<f32>;
    var bl_1: vec3<f32>;
    var param_515: vec4<f32>;
    var param_516: vec4<f32>;
    var param_517: vec4<f32>;
    var param_518: vec4<f32>;
    var lod_10: f32;
    var bl_2: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var param_519: vec3<f32>;
    var param_520: vec2<f32>;
    var param_521: vec2<f32>;
    var texLong: f32;
    var c0_: vec3<f32>;
    var bl_3: vec3<f32>;
    var param_522: vec2<f32>;
    var param_523: f32;
    var param_524: vec2<f32>;
    var param_525: f32;
    var gc_2: vec3<f32>;
    var hb_1: vec3<f32>;
    var param_526: vec2<f32>;
    var param_527: f32;
    var param_528: vec2<f32>;
    var param_529: f32;
    var d0_: vec3<f32>;
    var bd: vec3<f32>;
    var param_530: vec2<f32>;
    var param_531: f32;
    var param_532: vec2<f32>;
    var param_533: f32;
    var lbd: f32;
    var bs: vec3<f32>;
    var scr: vec3<f32>;
    var soft: vec3<f32>;
    var cl0_: vec3<f32>;
    var param_534: vec3<f32>;
    var param_535: vec2<f32>;
    var param_536: i32;
    var param_537: vec2<f32>;
    var param_538: f32;
    var param_539: f32;
    var lunaH: f32;
    var d_2: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_29: f32;
    var w_4: f32;
    var b0_: vec3<f32>;
    var S_3: vec3<f32>;
    var t_4: f32;
    var edge: f32;
    var withLut: bool;
    var riskX: f32;
    var lin_1: vec3<f32>;
    var param_540: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var lc2_: vec3<f32>;
    var param_541: vec3<f32>;
    var param_542: vec2<f32>;
    var param_543: vec2<f32>;
    var param_544: vec2<f32>;
    var risk: f32;
    var param_545: vec3<f32>;
    var param_546: f32;
    var param_547: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_8: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_548: vec3<f32>;
    var param_549: vec3<f32>;
    var param_550: vec3<f32>;
    var param_551: vec3<f32>;
    var param_552: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_553: vec3<f32>;
    var param_554: vec3<f32>;
    var param_555: vec3<f32>;
    var param_556: vec3<f32>;
    var param_557: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_558: vec3<f32>;
    var param_559: f32;
    var g0_: f32;
    var satM: f32;
    var k_10: f32;
    var dk_2: f32;
    var param_560: vec3<f32>;
    var param_561: vec3<f32>;
    var param_562: vec2<f32>;
    var param_563: f32;
    var param_564: vec2<f32>;
    var param_565: f32;
    var param_566: f32;
    var param_567: f32;
    var hsv: vec3<f32>;
    var param_568: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
    var param_569: f32;
    var param_570: f32;
    var param_571: f32;
    var param_572: f32;
    var param_573: f32;
    var param_574: f32;
    var param_575: f32;
    var param_576: f32;
    var param_577: f32;
    var param_578: f32;
    var param_579: f32;
    var param_580: f32;
    var param_581: f32;
    var param_582: f32;
    var param_583: f32;
    var param_584: f32;
    var param_585: f32;
    var param_586: f32;
    var param_587: f32;
    var param_588: f32;
    var param_589: f32;
    var param_590: f32;
    var param_591: f32;
    var param_592: f32;
    var param_593: f32;
    var param_594: f32;
    var param_595: f32;
    var param_596: f32;
    var param_597: f32;
    var param_598: f32;
    var param_599: f32;
    var param_600: f32;
    var param_601: f32;
    var param_602: f32;
    var param_603: f32;
    var param_604: f32;
    var param_605: f32;
    var param_606: f32;
    var param_607: f32;
    var param_608: f32;
    var param_609: vec3<f32>;
    var q_8: vec3<f32>;
    var lc_1: vec3<f32>;
    var o_3: vec3<f32>;
    var yo: f32;
    var cc_3: vec3<f32>;
    var co: vec3<f32>;
    var n_3: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var l2_: vec3<f32>;
    var param_610: vec3<f32>;
    var param_611: vec3<f32>;
    var param_612: vec2<f32>;
    var param_613: vec2<f32>;
    var param_614: vec2<f32>;
    var param_615: vec3<f32>;
    var param_616: f32;
    var param_617: vec3<f32>;
    var param_618: vec3<f32>;
    var param_619: f32;
    var param_620: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_621: f32;
    var hc3_: vec3<f32>;
    var param_622: f32;
    var mc3_: vec3<f32>;
    var param_623: f32;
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
    var local_30: f32;
    var q_9: vec3<f32>;
    var param_624: f32;
    var param_625: i32;
    var param_626: f32;
    var param_627: i32;
    var param_628: f32;
    var r_7: f32;
    var dq: vec2<f32>;
    var D_2: vec4<f32>;
    var w1_3: f32;
    var w2_1: f32;
    var lt_1: f32;
    var dkk: f32;
    var co_2: vec3<f32>;
    var cf_1: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum_1: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_629: vec2<f32>;
    var param_630: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_631: f32;
    var param_632: f32;
    var param_633: f32;
    var param_634: f32;
    var ampL: f32;
    var param_635: f32;
    var param_636: f32;
    var param_637: f32;
    var param_638: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_639: vec2<f32>;
    var param_640: f32;
    var gmode: f32;
    var local_31: f32;
    var colAmt: f32;
    var amul: f32;
    var local_32: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_7801_: bool;
    var phi_7967_: bool;
    var phi_7973_: bool;
    var phi_7979_: bool;
    var phi_7995_: bool;
    var phi_8005_: bool;
    var phi_8015_: bool;
    var phi_8025_: bool;
    var phi_8486_: bool;
    var phi_8741_: bool;
    var phi_9810_: bool;
    var phi_9818_: bool;

    let _e791 = gl_GlobalInvocationID_1;
    let _e794 = unnamed.TILE;
    gid = (_e791.xy + _e794.xy);
    let _e799 = unnamed_6.B_X.outW;
    let _e802 = unnamed_6.B_X.outH;
    outSize_7 = vec2<f32>(_e799, _e802);
    let _e806 = unnamed_6.B_X.canvasW;
    let _e809 = unnamed_6.B_X.canvasH;
    let _e813 = unnamed_6.B_X.frOn;
    let _e815 = outSize_7;
    param_491 = _e815;
    param_492 = vec2<f32>(_e806, _e809);
    param_493 = (_e813 > 0.5f);
    let _e816 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_491), (&param_492), (&param_493));
    fg = _e816;
    let _e818 = fg.cv;
    cvSize = _e818;
    let _e820 = gid[0u];
    let _e823 = cvSize[0u];
    let _e824 = (f32(_e820) >= _e823);
    phi_7801_ = _e824;
    if !(_e824) {
        let _e827 = gid[1u];
        let _e830 = cvSize[1u];
        phi_7801_ = (f32(_e827) >= _e830);
    }
    let _e833 = phi_7801_;
    if _e833 {
        return;
    }
    let _e834 = textureDimensions(T_src, 0i);
    let _e839 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e834).x)), f32(bitcast<u32>(vec2<i32>(_e839).y)));
    let _e846 = gid[0u];
    let _e850 = cvSize[0u];
    let _e854 = cvSize[1u];
    let _e857 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e846) + 0.5f) - (0.5f * _e850)), (((0.5f * _e854) - f32(_e857)) - 0.5f));
    let _e863 = fg.on;
    if _e863 {
        let _e864 = dO_3;
        let _e866 = fg.cen;
        let _e869 = fg.sc;
        local_26 = ((_e864 - _e866) / vec2(_e869));
    } else {
        let _e872 = dO_3;
        local_26 = _e872;
    }
    let _e873 = local_26;
    dU = _e873;
    let _e875 = dU[0u];
    let _e877 = dU[1u];
    dP = vec2<f32>(_e875, -(_e877));
    let _e880 = dP;
    let _e883 = unnamed_6.B_X.offX;
    let _e886 = unnamed_6.B_X.offY;
    dd = (_e880 + vec2<f32>(_e883, _e886));
    let _e889 = size_3;
    let _e893 = unnamed_6.B_X.m0_;
    let _e895 = dd[0u];
    let _e899 = unnamed_6.B_X.m1_;
    let _e901 = dd[1u];
    let _e906 = unnamed_6.B_X.m2_;
    let _e908 = dd[0u];
    let _e912 = unnamed_6.B_X.m3_;
    let _e914 = dd[1u];
    sp_3 = ((_e889 * 0.5f) + vec2<f32>(((_e893 * _e895) + (_e899 * _e901)), ((_e906 * _e908) + (_e912 * _e914))));
    let _e919 = sp_3;
    let _e920 = size_3;
    uv_10 = (_e919 / _e920);
    let _e922 = dP;
    let _e923 = outSize_7;
    fuv_5 = ((_e922 / _e923) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e928 = fg.on;
    if _e928 {
        let _e931 = unnamed_6.B_X.ftw0_;
        let _e934 = unnamed_6.B_X.ftw1_;
        let _e937 = unnamed_6.B_X.ftw2_;
        let _e941 = unnamed_6.B_X.ftc0_;
        let _e944 = unnamed_6.B_X.ftc1_;
        let _e947 = unnamed_6.B_X.ftc2_;
        let _e949 = dO_3;
        param_494 = _e949;
        let _e950 = fg;
        param_495 = _e950;
        let _e951 = outSize_7;
        param_496 = _e951;
        param_497 = 1f;
        param_498 = vec4<f32>(_e931, _e934, _e937, 1f);
        param_499 = vec3<f32>(_e941, _e944, _e947);
        let _e952 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_494), (&param_495), (&param_496), (&param_497), (&param_498), (&param_499));
        frL = _e952;
        let _e955 = unnamed_6.B_X.frEdge;
        if (_e955 > 0.5f) {
            let _e957 = frL;
            param_500 = _e957;
            let _e958 = dO_3;
            param_501 = _e958;
            let _e960 = fg.cv;
            param_502 = _e960;
            param_503 = 1f;
            let _e961 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_500), (&param_501), (&param_502), (&param_503));
            frL = _e961;
        }
    }
    let _e963 = fuv_5[0u];
    let _e964 = (_e963 >= 0f);
    phi_7967_ = _e964;
    if _e964 {
        let _e966 = fuv_5[0u];
        phi_7967_ = (_e966 <= 1f);
    }
    let _e969 = phi_7967_;
    phi_7973_ = _e969;
    if _e969 {
        let _e971 = fuv_5[1u];
        phi_7973_ = (_e971 >= 0f);
    }
    let _e974 = phi_7973_;
    phi_7979_ = _e974;
    if _e974 {
        let _e976 = fuv_5[1u];
        phi_7979_ = (_e976 <= 1f);
    }
    let _e979 = phi_7979_;
    inCrop = _e979;
    let _e980 = size_3;
    ep = (vec2(1.5f) / _e980);
    let _e983 = inCrop;
    let _e984 = !(_e983);
    phi_7995_ = _e984;
    if !(_e984) {
        let _e987 = uv_10[0u];
        let _e989 = ep[0u];
        phi_7995_ = (_e987 < -(_e989));
    }
    let _e993 = phi_7995_;
    phi_8005_ = _e993;
    if !(_e993) {
        let _e996 = uv_10[1u];
        let _e998 = ep[1u];
        phi_8005_ = (_e996 < -(_e998));
    }
    let _e1002 = phi_8005_;
    phi_8015_ = _e1002;
    if !(_e1002) {
        let _e1005 = uv_10[0u];
        let _e1007 = ep[0u];
        phi_8015_ = (_e1005 > (1f + _e1007));
    }
    let _e1011 = phi_8015_;
    phi_8025_ = _e1011;
    if !(_e1011) {
        let _e1014 = uv_10[1u];
        let _e1016 = ep[1u];
        phi_8025_ = (_e1014 > (1f + _e1016));
    }
    let _e1020 = phi_8025_;
    if _e1020 {
        let _e1022 = fg.on;
        if !(_e1022) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1024 = gid;
            let _e1027 = unnamed.TILE;
            let _e1031 = bgc;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1024) - bitcast<vec2<i32>>(_e1027.xy)), _e1031);
            return;
        }
        let _e1032 = frL;
        fo_1 = clamp(_e1032.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1035 = gid;
        let _e1038 = unnamed.TILE;
        let _e1042 = fo_1;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1035) - bitcast<vec2<i32>>(_e1038.xy)), vec4<f32>(_e1042.x, _e1042.y, _e1042.z, 1f));
        return;
    }
    let _e1048 = size_3[0u];
    let _e1050 = size_3[1u];
    maxdim = max(_e1048, _e1050);
    let _e1052 = uv_10;
    let _e1053 = textureSampleLevel(T_src, sLin, _e1052, 0f);
    param_506 = _e1053;
    let _e1054 = srcFix_u0028_vf4_u003b((&param_506));
    wide0_ = _e1054.xyz;
    let _e1056 = wide0_;
    base_1 = clamp(_e1056, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1060 = unnamed_6.B_X.r4_;
    if (_e1060 > 0.5f) {
        let _e1062 = wide0_;
        let _e1063 = base_1;
        let _e1067 = wide0_[0u];
        let _e1069 = wide0_[1u];
        let _e1071 = wide0_[2u];
        wide = (clamp((_e1062 - _e1063), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1067, min(_e1069, _e1071)))));
    }
    let _e1079 = unnamed_6.B_X.r3_;
    if (_e1079 > 0.5f) {
        let _e1081 = uv_10;
        let _e1082 = textureSampleLevel(T_personT, sLin, _e1081, 0f);
        local_28 = _e1082.x;
    } else {
        local_28 = 0f;
    }
    let _e1084 = local_28;
    pmV = _e1084;
    let _e1087 = unnamed_2.B_P[38i];
    if (_e1087 > 0f) {
        let _e1089 = fuv_5;
        dv_1 = (_e1089 - vec2(0.5f));
        let _e1094 = unnamed_2.B_P[38i];
        ak = (_e1094 * 0.012f);
        let _e1096 = base_1;
        ab_1 = _e1096;
        let _e1099 = unnamed_6.B_X.offX;
        let _e1102 = unnamed_6.B_X.offY;
        o_2 = vec2<f32>(_e1099, _e1102);
        let _e1104 = fuv_5;
        let _e1105 = dv_1;
        let _e1106 = ak;
        let _e1111 = outSize_7;
        let _e1113 = o_2;
        da = ((((_e1104 + (_e1105 * _e1106)) - vec2(0.5f)) * _e1111) + _e1113);
        let _e1115 = fuv_5;
        let _e1116 = dv_1;
        let _e1117 = ak;
        let _e1122 = outSize_7;
        let _e1124 = o_2;
        db = ((((_e1115 - (_e1116 * _e1117)) - vec2(0.5f)) * _e1122) + _e1124);
        let _e1126 = size_3;
        let _e1130 = unnamed_6.B_X.m0_;
        let _e1132 = da[0u];
        let _e1136 = unnamed_6.B_X.m1_;
        let _e1138 = da[1u];
        let _e1143 = unnamed_6.B_X.m2_;
        let _e1145 = da[0u];
        let _e1149 = unnamed_6.B_X.m3_;
        let _e1151 = da[1u];
        let _e1156 = size_3;
        ua = (((_e1126 * 0.5f) + vec2<f32>(((_e1130 * _e1132) + (_e1136 * _e1138)), ((_e1143 * _e1145) + (_e1149 * _e1151)))) / _e1156);
        let _e1158 = size_3;
        let _e1162 = unnamed_6.B_X.m0_;
        let _e1164 = db[0u];
        let _e1168 = unnamed_6.B_X.m1_;
        let _e1170 = db[1u];
        let _e1175 = unnamed_6.B_X.m2_;
        let _e1177 = db[0u];
        let _e1181 = unnamed_6.B_X.m3_;
        let _e1183 = db[1u];
        let _e1188 = size_3;
        ub = (((_e1158 * 0.5f) + vec2<f32>(((_e1162 * _e1164) + (_e1168 * _e1170)), ((_e1175 * _e1177) + (_e1181 * _e1183)))) / _e1188);
        let _e1190 = ua;
        let _e1191 = textureSampleLevel(T_src, sLin, _e1190, 0f);
        param_507 = _e1191;
        let _e1192 = srcFix_u0028_vf4_u003b((&param_507));
        ab_1[0u] = clamp(_e1192.x, 0f, 1f);
        let _e1196 = ub;
        let _e1197 = textureSampleLevel(T_src, sLin, _e1196, 0f);
        param_508 = _e1197;
        let _e1198 = srcFix_u0028_vf4_u003b((&param_508));
        ab_1[2u] = clamp(_e1198.z, 0f, 1f);
        let _e1202 = base_1;
        let _e1203 = ab_1;
        let _e1206 = unnamed_2.B_P[39i];
        base_1 = mix(_e1202, _e1203, vec3(_e1206));
    }
    let _e1211 = unnamed_6.B_X.m0_;
    let _e1214 = unnamed_6.B_X.m1_;
    let _e1217 = unnamed_6.B_X.m2_;
    let _e1220 = unnamed_6.B_X.m3_;
    let _e1222 = base_1;
    param_509 = _e1222;
    let _e1223 = uv_10;
    param_510 = _e1223;
    let _e1224 = fuv_5;
    param_511 = _e1224;
    let _e1225 = outSize_7;
    param_512 = _e1225;
    let _e1226 = size_3;
    param_513 = _e1226;
    param_514 = vec4<f32>(_e1211, _e1214, _e1217, _e1220);
    let _e1227 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_509), (&param_510), (&param_511), (&param_512), (&param_513), (&param_514));
    base_1 = _e1227;
    let _e1228 = base_1;
    org = _e1228;
    let _e1229 = base_1;
    c_20 = _e1229;
    let _e1232 = unnamed_2.B_P[6i];
    if (_e1232 > 0f) {
        let _e1235 = outSize_7[0u];
        let _e1237 = outSize_7[1u];
        let _e1241 = unnamed_6.B_X.grainScale;
        let _e1247 = unnamed_6.B_X.grainScale;
        let _e1248 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1235, _e1237) * _e1241) / 1600f))) / (_e1248 * _e1247));
        let _e1252 = uv_10;
        let _e1254 = t_3[0u];
        let _e1257 = textureSampleLevel(T_src, sLin, (_e1252 + vec2<f32>(_e1254, 0f)), 0f);
        param_515 = _e1257;
        let _e1258 = srcFix_u0028_vf4_u003b((&param_515));
        let _e1261 = uv_10;
        let _e1263 = t_3[0u];
        let _e1266 = textureSampleLevel(T_src, sLin, (_e1261 - vec2<f32>(_e1263, 0f)), 0f);
        param_516 = _e1266;
        let _e1267 = srcFix_u0028_vf4_u003b((&param_516));
        let _e1271 = uv_10;
        let _e1273 = t_3[1u];
        let _e1276 = textureSampleLevel(T_src, sLin, (_e1271 + vec2<f32>(0f, _e1273)), 0f);
        param_517 = _e1276;
        let _e1277 = srcFix_u0028_vf4_u003b((&param_517));
        let _e1281 = uv_10;
        let _e1283 = t_3[1u];
        let _e1286 = textureSampleLevel(T_src, sLin, (_e1281 - vec2<f32>(0f, _e1283)), 0f);
        param_518 = _e1286;
        let _e1287 = srcFix_u0028_vf4_u003b((&param_518));
        bl_1 = ((((clamp(_e1258.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1267.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1277.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1287.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1292 = c_20;
        let _e1293 = bl_1;
        let _e1297 = unnamed_2.B_P[6i];
        let _e1300 = c_20;
        c_20 = (_e1300 + (((_e1292 - _e1293) * _e1297) * 2f));
    }
    let _e1304 = unnamed_2.B_P[7i];
    if (abs(_e1304) > 0.001f) {
        let _e1307 = maxdim;
        lod_10 = clamp(log2((_e1307 / 120f)), 2f, 9f);
        let _e1311 = uv_10;
        let _e1312 = lod_10;
        let _e1315 = unnamed_6.B_X.blurScale;
        let _e1318 = textureSampleLevel(T_blurT, sLin, _e1311, max((_e1312 - _e1315), 0f));
        bl_2 = clamp(_e1318.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1321 = c_20;
        lb = dot(_e1321, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1323 = bl_2;
        lbl = dot(_e1323, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1325 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1325, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1333 = lb;
        let _e1334 = lbl;
        let _e1338 = unnamed_2.B_P[7i];
        let _e1341 = mm;
        let _e1343 = c_20;
        c_20 = (_e1343 + vec3(((((_e1333 - _e1334) * _e1338) * 1.6f) * _e1341)));
    }
    let _e1348 = unnamed_6.B_X.r0_;
    if (_e1348 > 0.5f) {
        let _e1350 = c_20;
        param_519 = _e1350;
        let _e1351 = uv_10;
        param_520 = _e1351;
        let _e1352 = fuv_5;
        param_521 = _e1352;
        let _e1353 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_519), (&param_520), (&param_521));
        c_20 = _e1353;
    }
    let _e1356 = unnamed_2.B_P[20i];
    let _e1357 = (_e1356 > 0f);
    phi_8486_ = _e1357;
    if !(_e1357) {
        let _e1361 = unnamed_2.B_P[26i];
        phi_8486_ = (_e1361 > 0f);
    }
    let _e1364 = phi_8486_;
    if _e1364 {
        let _e1365 = maxdim;
        texLong = _e1365;
        let _e1368 = unnamed_2.B_P[20i];
        if (_e1368 > 0f) {
            let _e1370 = c_20;
            c0_ = _e1370;
            let _e1371 = texLong;
            let _e1374 = unnamed_2.B_P[21i];
            let _e1380 = uv_10;
            param_522 = _e1380;
            param_523 = clamp(log2((_e1371 * (0.012f + (0.05f * _e1374)))), 2f, 9f);
            let _e1381 = size_3;
            param_524 = _e1381;
            let _e1384 = unnamed_6.B_X.blurScale;
            param_525 = _e1384;
            let _e1385 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_522), (&param_523), (&param_524), (&param_525));
            bl_3 = _e1385;
            let _e1386 = bl_3;
            let _e1387 = bl_3;
            gc_2 = (_e1386 * smoothstep(0.2f, 0.85f, dot(_e1387, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1391 = c_20;
            let _e1394 = gc_2;
            let _e1397 = unnamed_2.B_P[20i];
            c_20 = (vec3(1f) - ((vec3(1f) - _e1391) * (vec3(1f) - clamp(((_e1394 * _e1397) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1406 = c_20;
            let _e1407 = bl_3;
            let _e1410 = unnamed_2.B_P[20i];
            c_20 = mix(_e1406, _e1407, vec3((_e1410 * 0.18f)));
            let _e1414 = c0_;
            let _e1415 = c_20;
            let _e1418 = unnamed_2.B_P[22i];
            c_20 = mix(_e1414, _e1415, vec3(_e1418));
        }
        let _e1423 = unnamed_2.B_P[26i];
        if (_e1423 > 0f) {
            let _e1425 = texLong;
            let _e1428 = unnamed_2.B_P[27i];
            let _e1434 = uv_10;
            param_526 = _e1434;
            param_527 = clamp(log2((_e1425 * (0.012f + (0.036f * _e1428)))), 2f, 9f);
            let _e1435 = size_3;
            param_528 = _e1435;
            let _e1438 = unnamed_6.B_X.blurScale;
            param_529 = _e1438;
            let _e1439 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_526), (&param_527), (&param_528), (&param_529));
            hb_1 = _e1439;
            let _e1440 = hb_1;
            let _e1446 = unnamed_2.B_P[26i];
            let _e1450 = unnamed_2.B_P[28i];
            let _e1453 = c_20;
            c_20 = (_e1453 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1440, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1446) * _e1450) * 0.6f));
        }
    }
    let _e1457 = unnamed_2.B_P[23i];
    if (_e1457 > 0f) {
        let _e1459 = c_20;
        d0_ = _e1459;
        let _e1460 = maxdim;
        let _e1463 = unnamed_2.B_P[24i];
        let _e1469 = uv_10;
        param_530 = _e1469;
        param_531 = clamp(log2((_e1460 * (0.01f + (0.075f * _e1463)))), 2f, 9f);
        let _e1470 = size_3;
        param_532 = _e1470;
        let _e1473 = unnamed_6.B_X.blurScale;
        param_533 = _e1473;
        let _e1474 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_530), (&param_531), (&param_532), (&param_533));
        bd = _e1474;
        let _e1475 = bd;
        lbd = dot(_e1475, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1477 = lbd;
        let _e1479 = bd;
        let _e1482 = unnamed_2.B_P[23i];
        let _e1489 = unnamed_2.B_P[23i];
        bs = (mix(vec3(_e1477), _e1479, vec3((1f + (0.3f * _e1482)))) * (1f + (0.45f * _e1489)));
        let _e1493 = c_20;
        let _e1496 = bs;
        let _e1499 = unnamed_2.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1493) * (vec3(1f) - clamp((_e1496 * (0.85f * _e1499)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1508 = c_20;
        let _e1509 = bd;
        let _e1512 = unnamed_2.B_P[23i];
        soft = mix(_e1508, _e1509, vec3((0.62f * _e1512)));
        let _e1516 = scr;
        let _e1517 = soft;
        c_20 = mix(_e1516, _e1517, vec3(0.45f));
        let _e1520 = c_20;
        let _e1521 = c_20;
        let _e1526 = unnamed_2.B_P[23i];
        c_20 = mix(_e1520, vec3(dot(_e1521, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1526)));
        let _e1530 = d0_;
        let _e1531 = c_20;
        let _e1534 = unnamed_2.B_P[25i];
        c_20 = mix(_e1530, _e1531, vec3(_e1534));
    }
    let _e1540 = unnamed_3.B_LY[0i][0u];
    if (_e1540 > 0.5f) {
        let _e1542 = c_20;
        param_534 = _e1542;
        let _e1543 = fuv_5;
        param_535 = _e1543;
        param_536 = 0i;
        let _e1544 = outSize_7;
        param_537 = _e1544;
        let _e1547 = unnamed_6.B_X.dustLod;
        param_538 = _e1547;
        let _e1548 = pmV;
        param_539 = _e1548;
        let _e1549 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_534), (&param_535), (&param_536), (&param_537), (&param_538), (&param_539));
        cl0_ = _e1549;
        let _e1550 = cl0_;
        let _e1551 = c_20;
        let _e1553 = org;
        org = (_e1553 + (_e1550 - _e1551));
        let _e1555 = cl0_;
        c_20 = _e1555;
    }
    lunaH = 0f;
    let _e1558 = unnamed_6.B_X.mnR;
    if (_e1558 > 0f) {
        let _e1560 = sp_3;
        let _e1563 = unnamed_6.B_X.mnX;
        let _e1566 = unnamed_6.B_X.mnY;
        let _e1568 = size_3;
        let _e1574 = unnamed_6.B_X.mnR;
        let _e1575 = maxdim;
        d_2 = (length((_e1560 - (vec2<f32>(_e1563, _e1566) * _e1568))) / (_e1574 * _e1575));
        let _e1578 = wide0_;
        y0_ = dot(clamp(_e1578, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1581 = d_2;
        let _e1584 = unnamed_6.B_X.mnHalo;
        let _e1587 = (_e1581 < (1.35f + (1.6f * _e1584)));
        phi_8741_ = _e1587;
        if _e1587 {
            let _e1588 = y0_;
            let _e1591 = unnamed_6.B_X.mnRing;
            phi_8741_ = (_e1588 > _e1591);
        }
        let _e1594 = phi_8741_;
        if _e1594 {
            let _e1597 = unnamed_6.B_X.mnLow;
            let _e1600 = unnamed_6.B_X.mnRing;
            gap = max((_e1597 - _e1600), 0.001f);
            let _e1605 = unnamed_6.B_X.mnT;
            let _e1608 = unnamed_6.B_X.mnLow;
            let _e1611 = unnamed_6.B_X.mnMid;
            let _e1615 = unnamed_6.B_X.mnK;
            let _e1620 = unnamed_6.B_X.mnRing;
            let _e1621 = gap;
            low = max((_e1605 * pow((_e1608 / _e1611), _e1615)), (_e1620 + (0.08f * _e1621)));
            let _e1625 = y0_;
            let _e1628 = unnamed_6.B_X.mnLow;
            if (_e1625 > _e1628) {
                let _e1632 = unnamed_6.B_X.mnT;
                let _e1633 = y0_;
                let _e1636 = unnamed_6.B_X.mnMid;
                let _e1640 = unnamed_6.B_X.mnK;
                let _e1643 = low;
                local_29 = max((_e1632 * pow((_e1633 / _e1636), _e1640)), _e1643);
            } else {
                let _e1647 = unnamed_6.B_X.mnRing;
                let _e1648 = y0_;
                let _e1651 = unnamed_6.B_X.mnRing;
                let _e1653 = low;
                let _e1656 = unnamed_6.B_X.mnRing;
                let _e1659 = gap;
                local_29 = (_e1647 + (((_e1648 - _e1651) * (_e1653 - _e1656)) / _e1659));
            }
            let _e1662 = local_29;
            y1_ = _e1662;
            let _e1665 = unnamed_6.B_X.mnHalo;
            let _e1668 = d_2;
            let _e1673 = unnamed_2.B_P[50i];
            let _e1680 = unnamed_2.B_P[23i];
            let _e1683 = unnamed_2.B_P[25i];
            w_4 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e1665)), _e1668)) * (1f - clamp((_e1673 * 8f), 0f, 1f))) * (1f - clamp((_e1680 * _e1683), 0f, 1f)));
            let _e1688 = y1_;
            let _e1689 = y0_;
            let _e1692 = w_4;
            let _e1695 = c_20;
            c_20 = (_e1695 * (1f + (((_e1688 / _e1689) - 1f) * _e1692)));
            let _e1697 = wide0_;
            b0_ = clamp(_e1697, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1701 = unnamed_6.B_X.mnRing;
            let _e1704 = unnamed_6.B_X.mnSkyR;
            let _e1707 = unnamed_6.B_X.mnSkyR;
            let _e1712 = unnamed_6.B_X.mnSkyB;
            let _e1718 = unnamed_6.B_X.mnSkyB;
            S_3 = (vec3<f32>(_e1704, (((1f - (0.2126f * _e1707)) - (0.0722f * _e1712)) / 0.7152f), _e1718) * _e1701);
            let _e1721 = y0_;
            let _e1724 = unnamed_6.B_X.mnRing;
            let _e1726 = gap;
            t_4 = ((_e1721 - _e1724) / _e1726);
            let _e1730 = unnamed_6.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1730 > 0f));
            let _e1733 = S_3;
            let _e1734 = b0_;
            let _e1735 = S_3;
            let _e1737 = y1_;
            let _e1740 = unnamed_6.B_X.mnRing;
            let _e1742 = y0_;
            let _e1745 = unnamed_6.B_X.mnRing;
            let _e1750 = b0_;
            let _e1751 = y1_;
            let _e1752 = y0_;
            let _e1756 = w_4;
            let _e1757 = t_4;
            let _e1760 = y0_;
            let _e1763 = unnamed_6.B_X.mnLow;
            let _e1767 = unnamed_6.B_X.mnMid;
            let _e1770 = unnamed_6.B_X.mnLow;
            let _e1772 = gap;
            let _e1779 = edge;
            let _e1781 = edge;
            let _e1782 = d_2;
            let _e1786 = c_20;
            c_20 = (_e1786 + (((_e1733 + ((_e1734 - _e1735) * ((_e1737 - _e1740) / (_e1742 - _e1745)))) - (_e1750 * (_e1751 / _e1752))) * (((_e1756 * smoothstep(0f, 0.3f, _e1757)) * (1f - smoothstep(0f, 1f, ((_e1760 - _e1763) / max((_e1767 - _e1770), (0.35f * _e1772)))))) * smoothstep((_e1779 - 0.11f), _e1781, _e1782))));
            let _e1788 = w_4;
            let _e1791 = unnamed_6.B_X.mnDim;
            let _e1793 = t_4;
            lunaH = ((_e1788 * _e1791) * min(_e1793, 1f));
        }
    }
    let _e1798 = unnamed_6.B_X.lutAmt;
    withLut = (_e1798 > 0f);
    let _e1802 = unnamed_2.B_P[17i];
    let _e1805 = unnamed_2.B_P[19i];
    let _e1809 = unnamed_2.B_P[29i];
    let _e1813 = unnamed_2.B_P[34i];
    let _e1818 = unnamed_2.B_P[26i];
    let _e1822 = unnamed_2.B_P[28i];
    let _e1827 = unnamed_2.B_P[20i];
    let _e1831 = unnamed_2.B_P[22i];
    let _e1836 = unnamed_2.B_P[23i];
    let _e1840 = unnamed_2.B_P[25i];
    riskX = (((((_e1802 * _e1805) + ((0.5f * _e1809) * _e1813)) + ((0.4f * _e1818) * _e1822)) + ((0.3f * _e1827) * _e1831)) + ((0.25f * _e1836) * _e1840));
    let _e1843 = c_20;
    param_540 = _e1843;
    let _e1844 = toLin22_u0028_vf3_u003b((&param_540));
    lin_1 = _e1844;
    let _e1847 = unnamed_2.B_P[0i];
    let _e1849 = lin_1;
    lin_1 = (_e1849 * exp2(_e1847));
    let _e1853 = unnamed_2.B_P[8i];
    let _e1857 = lin_1[0u];
    lin_1[0u] = (_e1857 * (1f + (_e1853 * 0.3f)));
    let _e1862 = unnamed_2.B_P[8i];
    let _e1866 = lin_1[2u];
    lin_1[2u] = (_e1866 * (1f - (_e1862 * 0.3f)));
    let _e1871 = unnamed_2.B_P[9i];
    let _e1875 = lin_1[1u];
    lin_1[1u] = (_e1875 * (1f - (_e1871 * 0.15f)));
    let _e1880 = unnamed_2.B_P[9i];
    let _e1884 = lin_1[0u];
    lin_1[0u] = (_e1884 * (1f + (_e1880 * 0.05f)));
    let _e1889 = unnamed_2.B_P[9i];
    let _e1893 = lin_1[2u];
    lin_1[2u] = (_e1893 * (1f + (_e1889 * 0.05f)));
    let _e1898 = unnamed_6.B_X.r1_;
    if (_e1898 > 0.5f) {
        let _e1900 = uv_10;
        let _e1901 = textureSampleLevel(T_maskT, sLin, _e1900, 0f);
        mk = _e1901;
        let _e1904 = unnamed_6.B_X.r1_;
        if (_e1904 > 1.5f) {
            let _e1906 = org;
            vv_1 = (_e1906 * 0.5f);
            let _e1908 = vv_1;
            let _e1910 = mk[2u];
            vv_1 = mix(_e1908, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e1910 * 0.75f), 0f, 0.75f)));
            let _e1915 = vv_1;
            let _e1917 = mk[0u];
            vv_1 = mix(_e1915, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e1917 * 0.9f), 0f, 0.9f)));
            let _e1922 = vv_1;
            let _e1924 = mk[1u];
            vv_1 = mix(_e1922, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e1924 * 0.9f), 0f, 0.9f)));
            let _e1929 = gid;
            let _e1932 = unnamed.TILE;
            let _e1936 = vv_1;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1929) - bitcast<vec2<i32>>(_e1932.xy)), vec4<f32>(_e1936.x, _e1936.y, _e1936.z, 1f));
            return;
        }
        let _e1942 = mk[1u];
        let _e1945 = lin_1;
        lin_1 = (_e1945 * exp2((-2.2f * _e1942)));
        let _e1947 = lin_1;
        lc2_ = clamp(_e1947, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1949 = lc2_;
        let _e1953 = mk[0u];
        let _e1960 = lc2_;
        let _e1962 = lin_1;
        lin_1 = (_e1962 + ((vec3(1f) - pow((vec3(1f) - _e1949), vec3((1f + (1.9f * _e1953))))) - _e1960));
    }
    let _e1964 = withLut;
    if !(_e1964) {
        let _e1968 = unnamed_2.B_P[17i];
        if (_e1968 > 0f) {
            let _e1970 = lin_1;
            param_541 = _e1970;
            let _e1971 = fuv_5;
            param_542 = _e1971;
            let _e1972 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_541), (&param_542));
            lin_1 = _e1972;
        }
        let _e1975 = unnamed_2.B_P[29i];
        if (_e1975 > 0f) {
            let _e1977 = fuv_5;
            param_543 = _e1977;
            let _e1978 = outSize_7;
            param_544 = _e1978;
            let _e1979 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_543), (&param_544));
            let _e1982 = unnamed_2.B_P[34i];
            let _e1984 = lin_1;
            lin_1 = (_e1984 + (_e1979 * _e1982));
        }
    }
    let _e1988 = unnamed_2.B_P[0i];
    let _e1991 = withLut;
    let _e1992 = riskX;
    risk = clamp(((0.35f * max(_e1988, 0f)) + select(_e1992, 0f, _e1991)), 0f, 1f);
    let _e1996 = risk;
    if (_e1996 > 0f) {
        let _e1998 = risk;
        let _e2001 = lin_1;
        param_545 = _e2001;
        param_546 = (1f - (0.45f * _e1998));
        let _e2002 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_545), (&param_546));
        lin_1 = _e2002;
    }
    let _e2003 = lin_1;
    param_547 = _e2003;
    let _e2004 = toSrgb22_u0028_vf3_u003b((&param_547));
    c_20 = _e2004;
    let _e2007 = unnamed_2.B_P[4i];
    wp = (1f - (_e2007 * 0.2f));
    let _e2012 = unnamed_2.B_P[5i];
    bp = (-(_e2012) * 0.1f);
    let _e2015 = c_20;
    let _e2016 = bp;
    let _e2019 = wp;
    let _e2020 = bp;
    c_20 = ((_e2015 - vec3(_e2016)) / vec3((_e2019 - _e2020)));
    let _e2024 = c_20;
    l_8 = dot(_e2024, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2026 = l_8;
    sm_1 = pow(clamp((1f - _e2026), 0f, 1f), 2f);
    let _e2030 = l_8;
    hm = pow(clamp(_e2030, 0f, 1f), 2f);
    let _e2035 = unnamed_2.B_P[3i];
    let _e2037 = sm_1;
    let _e2039 = c_20;
    c_20 = (_e2039 + vec3(((_e2035 * 0.3f) * _e2037)));
    let _e2044 = unnamed_2.B_P[2i];
    let _e2046 = hm;
    let _e2048 = c_20;
    c_20 = (_e2048 + vec3(((_e2044 * 0.3f) * _e2046)));
    let _e2051 = c_20;
    c_20 = max(_e2051, vec3<f32>(0f, 0f, 0f));
    let _e2055 = unnamed_6.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2055, 0.25f, 0.7f), 0.6f);
    let _e2058 = c_20;
    cc_2 = clamp(_e2058, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2060 = cc_2;
    let _e2062 = pv;
    let _e2065 = cc_2;
    let _e2066 = pv;
    let _e2070 = pv;
    let _e2076 = pv;
    let _e2078 = cc_2;
    param_548 = _e2078;
    param_549 = vec3(_e2076);
    let _e2079 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_548), (&param_549));
    param_550 = vec3<f32>(0f, 0f, 0f);
    param_551 = vec3<f32>(1f, 1f, 1f);
    param_552 = _e2079;
    let _e2080 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_550), (&param_551), (&param_552));
    tt_5 = mix(((_e2060 * 0.5f) / vec3(_e2062)), (vec3(0.5f) + (((_e2065 - vec3(_e2066)) * 0.5f) / vec3((1f - _e2070)))), _e2080);
    let _e2082 = tt_5;
    let _e2083 = tt_5;
    let _e2085 = tt_5;
    ss = ((_e2082 * _e2083) * (vec3(3f) - (_e2085 * 2f)));
    let _e2090 = ss;
    let _e2092 = pv;
    let _e2094 = pv;
    let _e2095 = ss;
    let _e2099 = pv;
    let _e2104 = ss;
    param_553 = _e2104;
    param_554 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2105 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_553), (&param_554));
    param_555 = vec3<f32>(0f, 0f, 0f);
    param_556 = vec3<f32>(1f, 1f, 1f);
    param_557 = _e2105;
    let _e2106 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_555), (&param_556), (&param_557));
    sc_4 = mix(((_e2090 * 2f) * _e2092), (vec3(_e2094) + (((_e2095 - vec3(0.5f)) * 2f) * (1f - _e2099))), _e2106);
    let _e2108 = c_20;
    let _e2109 = sc_4;
    let _e2112 = unnamed_2.B_P[1i];
    c_20 = mix(_e2108, _e2109, vec3(clamp(_e2112, 0f, 1f)));
    let _e2118 = unnamed_2.B_P[1i];
    if (_e2118 < 0f) {
        let _e2120 = c_20;
        let _e2121 = pv;
        let _e2125 = pv;
        let _e2126 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2120 - vec3(_e2121))) / vec3(max(_e2125, (1f - _e2126)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2134 = c_20;
        let _e2135 = pv;
        let _e2139 = unnamed_2.B_P[1i];
        let _e2142 = w_5;
        c_20 = mix(_e2134, vec3(_e2135), (_e2142 * (-(_e2139) * 0.5f)));
    }
    let _e2147 = unnamed_2.B_P[15i];
    if (_e2147 > 0f) {
        let _e2151 = unnamed_2.B_P[15i];
        kn = (1f - (0.5f * pow(_e2151, 0.7f)));
        let _e2155 = c_20;
        let _e2156 = kn;
        over = max((_e2155 - vec3(_e2156)), vec3<f32>(0f, 0f, 0f));
        let _e2160 = c_20;
        let _e2161 = over;
        let _e2163 = kn;
        let _e2165 = over;
        let _e2166 = kn;
        c_20 = ((_e2160 - _e2161) + (tanh((_e2165 / vec3((1f - _e2166)))) * (1f - _e2163)));
    }
    let _e2173 = withLut;
    if !(_e2173) {
        let _e2177 = unnamed_2.B_P[14i];
        if (_e2177 > 0f) {
            let _e2179 = c_20;
            param_558 = _e2179;
            let _e2182 = unnamed_6.B_X.imgBlack;
            param_559 = _e2182;
            let _e2183 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_558), (&param_559));
            c_20 = _e2183;
        }
    }
    let _e2184 = c_20;
    g0_ = dot(_e2184, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2187 = c_20[0u];
    let _e2189 = c_20[1u];
    let _e2191 = c_20[2u];
    let _e2195 = c_20[0u];
    let _e2197 = c_20[1u];
    let _e2199 = c_20[2u];
    satM = (max(_e2187, max(_e2189, _e2191)) - min(_e2195, min(_e2197, _e2199)));
    let _e2205 = unnamed_2.B_P[10i];
    let _e2209 = unnamed_2.B_P[11i];
    let _e2210 = satM;
    k_10 = ((1f + _e2205) * (1f + (_e2209 * (1f - clamp((_e2210 * 1.5f), 0f, 1f)))));
    let _e2217 = k_10;
    dk_2 = (_e2217 - 1f);
    let _e2219 = dk_2;
    if (_e2219 > 0f) {
        let _e2221 = g0_;
        let _e2225 = g0_;
        let _e2230 = dk_2;
        dk_2 = (_e2230 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2221))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2225)))));
    }
    let _e2232 = dk_2;
    k_10 = (1f + _e2232);
    let _e2234 = g0_;
    let _e2236 = c_20;
    let _e2237 = k_10;
    c_20 = max(mix(vec3(_e2234), _e2236, vec3(_e2237)), vec3<f32>(0f, 0f, 0f));
    let _e2241 = withLut;
    if !(_e2241) {
        let _e2245 = unnamed_2.B_P[17i];
        if (_e2245 > 0f) {
            let _e2247 = c_20;
            param_560 = _e2247;
            let _e2248 = flashBurn_u0028_vf3_u003b((&param_560));
            c_20 = _e2248;
        }
    }
    let _e2249 = c_20;
    param_561 = _e2249;
    let _e2250 = uv_10;
    param_562 = _e2250;
    let _e2253 = unnamed_6.B_X.skinGain;
    param_563 = _e2253;
    let _e2254 = size_3;
    param_564 = _e2254;
    let _e2257 = unnamed_6.B_X.blurScale;
    param_565 = _e2257;
    let _e2260 = unnamed_6.B_X.r2_;
    param_566 = _e2260;
    param_567 = 0f;
    let _e2261 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_561), (&param_562), (&param_563), (&param_564), (&param_565), (&param_566), (&param_567));
    c_20 = _e2261;
    let _e2264 = unnamed_6.B_X.hslAny;
    if (_e2264 > 0.5f) {
        let _e2266 = c_20;
        param_568 = clamp(_e2266, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2268 = rgb2hsv_u0028_vf3_u003b((&param_568));
        hsv = _e2268;
        let _e2270 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2270);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2273 = hsv[0u];
        param_569 = _e2273;
        param_570 = 0f;
        let _e2276 = unnamed_2.B_P[90i];
        param_571 = _e2276;
        let _e2279 = unnamed_2.B_P[98i];
        param_572 = _e2279;
        let _e2282 = unnamed_2.B_P[106i];
        param_573 = _e2282;
        let _e2283 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_569), (&param_570), (&param_571), (&param_572), (&param_573));
        let _e2284 = d_3;
        d_3 = (_e2284 + _e2283);
        let _e2287 = hsv[0u];
        param_574 = _e2287;
        param_575 = 30f;
        let _e2290 = unnamed_2.B_P[91i];
        param_576 = _e2290;
        let _e2293 = unnamed_2.B_P[99i];
        param_577 = _e2293;
        let _e2296 = unnamed_2.B_P[107i];
        param_578 = _e2296;
        let _e2297 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_574), (&param_575), (&param_576), (&param_577), (&param_578));
        let _e2298 = d_3;
        d_3 = (_e2298 + _e2297);
        let _e2301 = hsv[0u];
        param_579 = _e2301;
        param_580 = 60f;
        let _e2304 = unnamed_2.B_P[92i];
        param_581 = _e2304;
        let _e2307 = unnamed_2.B_P[100i];
        param_582 = _e2307;
        let _e2310 = unnamed_2.B_P[108i];
        param_583 = _e2310;
        let _e2311 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_579), (&param_580), (&param_581), (&param_582), (&param_583));
        let _e2312 = d_3;
        d_3 = (_e2312 + _e2311);
        let _e2315 = hsv[0u];
        param_584 = _e2315;
        param_585 = 120f;
        let _e2318 = unnamed_2.B_P[93i];
        param_586 = _e2318;
        let _e2321 = unnamed_2.B_P[101i];
        param_587 = _e2321;
        let _e2324 = unnamed_2.B_P[109i];
        param_588 = _e2324;
        let _e2325 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_584), (&param_585), (&param_586), (&param_587), (&param_588));
        let _e2326 = d_3;
        d_3 = (_e2326 + _e2325);
        let _e2329 = hsv[0u];
        param_589 = _e2329;
        param_590 = 180f;
        let _e2332 = unnamed_2.B_P[94i];
        param_591 = _e2332;
        let _e2335 = unnamed_2.B_P[102i];
        param_592 = _e2335;
        let _e2338 = unnamed_2.B_P[110i];
        param_593 = _e2338;
        let _e2339 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_589), (&param_590), (&param_591), (&param_592), (&param_593));
        let _e2340 = d_3;
        d_3 = (_e2340 + _e2339);
        let _e2343 = hsv[0u];
        param_594 = _e2343;
        param_595 = 240f;
        let _e2346 = unnamed_2.B_P[95i];
        param_596 = _e2346;
        let _e2349 = unnamed_2.B_P[103i];
        param_597 = _e2349;
        let _e2352 = unnamed_2.B_P[111i];
        param_598 = _e2352;
        let _e2353 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_594), (&param_595), (&param_596), (&param_597), (&param_598));
        let _e2354 = d_3;
        d_3 = (_e2354 + _e2353);
        let _e2357 = hsv[0u];
        param_599 = _e2357;
        param_600 = 280f;
        let _e2360 = unnamed_2.B_P[96i];
        param_601 = _e2360;
        let _e2363 = unnamed_2.B_P[104i];
        param_602 = _e2363;
        let _e2366 = unnamed_2.B_P[112i];
        param_603 = _e2366;
        let _e2367 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_599), (&param_600), (&param_601), (&param_602), (&param_603));
        let _e2368 = d_3;
        d_3 = (_e2368 + _e2367);
        let _e2371 = hsv[0u];
        param_604 = _e2371;
        param_605 = 320f;
        let _e2374 = unnamed_2.B_P[97i];
        param_606 = _e2374;
        let _e2377 = unnamed_2.B_P[105i];
        param_607 = _e2377;
        let _e2380 = unnamed_2.B_P[113i];
        param_608 = _e2380;
        let _e2381 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_604), (&param_605), (&param_606), (&param_607), (&param_608));
        let _e2382 = d_3;
        d_3 = (_e2382 + _e2381);
        let _e2385 = hsv[0u];
        let _e2387 = d_3[0u];
        let _e2388 = sw_2;
        hsv[0u] = fract((_e2385 + (((_e2387 * _e2388) * 30f) / 360f)));
        let _e2396 = hsv[1u];
        let _e2398 = d_3[1u];
        let _e2399 = sw_2;
        hsv[1u] = clamp((_e2396 * (1f + (_e2398 * _e2399))), 0f, 1f);
        let _e2406 = hsv[2u];
        let _e2408 = d_3[2u];
        let _e2409 = sw_2;
        hsv[2u] = clamp((_e2406 * (1f + ((_e2408 * _e2409) * 0.5f))), 0f, 1f);
        let _e2416 = hsv;
        param_609 = _e2416;
        let _e2417 = hsv2rgb_u0028_vf3_u003b((&param_609));
        c_20 = _e2417;
    }
    let _e2418 = withLut;
    if _e2418 {
        let _e2419 = c_20;
        q_8 = ((clamp(_e2419, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2424 = q_8;
        let _e2425 = textureSampleLevel(T_lut, sLin, _e2424, 0f);
        lc_1 = _e2425.xyz;
        let _e2427 = c_20;
        let _e2428 = lc_1;
        let _e2429 = c_20;
        let _e2433 = unnamed_6.B_X.lutAmt;
        o_3 = (_e2427 + ((_e2428 - _e2429) * _e2433));
        let _e2438 = unnamed_6.B_X.lutAmt;
        if (_e2438 > 1f) {
            let _e2440 = o_3;
            yo = dot(_e2440, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2442 = c_20;
            let _e2443 = c_20;
            cc_3 = (_e2442 - vec3(dot(_e2443, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2447 = o_3;
            let _e2448 = yo;
            co = (_e2447 - vec3(_e2448));
            let _e2451 = cc_3;
            n_3 = length(_e2451);
            let _e2453 = n_3;
            if (_e2453 > 0.00001f) {
                let _e2455 = cc_3;
                let _e2456 = n_3;
                u_1 = (_e2455 / vec3(_e2456));
                let _e2459 = lc_1;
                let _e2460 = lc_1;
                let _e2464 = u_1;
                pf = min(dot((_e2459 - vec3(dot(_e2460, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2464), 0f);
                let _e2467 = co;
                let _e2468 = u_1;
                po = dot(_e2467, _e2468);
                let _e2470 = po;
                let _e2471 = pf;
                if (_e2470 < _e2471) {
                    let _e2473 = pf;
                    let _e2474 = po;
                    let _e2476 = u_1;
                    let _e2478 = co;
                    co = (_e2478 + (_e2476 * (_e2473 - _e2474)));
                }
            }
            let _e2480 = yo;
            let _e2481 = co;
            o_3 = (vec3(_e2480) + _e2481);
        }
        let _e2484 = o_3;
        c_20 = clamp(_e2484, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2486 = riskX;
        if (_e2486 > 0f) {
            let _e2488 = c_20;
            param_610 = _e2488;
            let _e2489 = toLin22_u0028_vf3_u003b((&param_610));
            l2_ = _e2489;
            let _e2492 = unnamed_2.B_P[17i];
            if (_e2492 > 0f) {
                let _e2494 = l2_;
                param_611 = _e2494;
                let _e2495 = fuv_5;
                param_612 = _e2495;
                let _e2496 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_611), (&param_612));
                l2_ = _e2496;
            }
            let _e2499 = unnamed_2.B_P[29i];
            if (_e2499 > 0f) {
                let _e2501 = fuv_5;
                param_613 = _e2501;
                let _e2502 = outSize_7;
                param_614 = _e2502;
                let _e2503 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_613), (&param_614));
                let _e2506 = unnamed_2.B_P[34i];
                let _e2508 = l2_;
                l2_ = (_e2508 + (_e2503 * _e2506));
            }
            let _e2510 = riskX;
            let _e2514 = l2_;
            param_615 = _e2514;
            param_616 = (1f - (0.45f * min(_e2510, 1f)));
            let _e2515 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_615), (&param_616));
            param_617 = _e2515;
            let _e2516 = toSrgb22_u0028_vf3_u003b((&param_617));
            c_20 = _e2516;
        }
        let _e2519 = unnamed_2.B_P[14i];
        if (_e2519 > 0f) {
            let _e2521 = c_20;
            param_618 = _e2521;
            let _e2524 = unnamed_6.B_X.imgBlack;
            param_619 = _e2524;
            let _e2525 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_618), (&param_619));
            c_20 = _e2525;
        }
        let _e2528 = unnamed_2.B_P[17i];
        if (_e2528 > 0f) {
            let _e2530 = c_20;
            param_620 = _e2530;
            let _e2531 = flashBurn_u0028_vf3_u003b((&param_620));
            c_20 = _e2531;
        }
    }
    let _e2534 = unnamed_2.B_P[75i];
    let _e2535 = (_e2534 > 0f);
    phi_9810_ = _e2535;
    if !(_e2535) {
        let _e2539 = unnamed_2.B_P[77i];
        phi_9810_ = (_e2539 > 0f);
    }
    let _e2542 = phi_9810_;
    phi_9818_ = _e2542;
    if !(_e2542) {
        let _e2546 = unnamed_2.B_P[79i];
        phi_9818_ = (_e2546 > 0f);
    }
    let _e2549 = phi_9818_;
    if _e2549 {
        let _e2550 = c_20;
        c_20 = max(_e2550, vec3<f32>(0f, 0f, 0f));
        let _e2552 = c_20;
        lq = dot(clamp(_e2552, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2555 = lq;
        shM = pow(clamp((1f - _e2555), 0f, 1f), 1.4f);
        let _e2559 = lq;
        hiM = pow(clamp(_e2559, 0f, 1f), 1.4f);
        let _e2562 = lq;
        mdM = (1f - abs(((2f * _e2562) - 1f)));
        let _e2567 = mdM;
        let _e2568 = mdM;
        let _e2570 = mdM;
        mdM = ((_e2567 * _e2568) * (3f - (2f * _e2570)));
        let _e2576 = unnamed_2.B_P[74i];
        param_621 = (_e2576 / 360f);
        let _e2578 = hue2rgb_u0028_f1_u003b((&param_621));
        sc3_ = _e2578;
        let _e2581 = unnamed_2.B_P[76i];
        param_622 = (_e2581 / 360f);
        let _e2583 = hue2rgb_u0028_f1_u003b((&param_622));
        hc3_ = _e2583;
        let _e2586 = unnamed_2.B_P[78i];
        param_623 = (_e2586 / 360f);
        let _e2588 = hue2rgb_u0028_f1_u003b((&param_623));
        mc3_ = _e2588;
        let _e2589 = c_20;
        let _e2590 = sc3_;
        let _e2595 = unnamed_2.B_P[75i];
        let _e2597 = shM;
        let _e2604 = hc3_;
        let _e2609 = unnamed_2.B_P[77i];
        let _e2611 = hiM;
        let _e2618 = mc3_;
        let _e2623 = unnamed_2.B_P[79i];
        let _e2625 = mdM;
        ct = (((_e2589 * (vec3(1f) + ((_e2590 - vec3(1f)) * min(((_e2595 * 0.9f) * _e2597), 1f)))) * (vec3(1f) + ((_e2604 - vec3(1f)) * min(((_e2609 * 0.4f) * _e2611), 1f)))) * (vec3(1f) + ((_e2618 - vec3(1f)) * min(((_e2623 * 0.7f) * _e2625), 1f))));
        let _e2632 = ct;
        let _e2633 = c_20;
        let _e2635 = ct;
        c_20 = (_e2632 * min((dot(_e2633, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2635, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2643 = unnamed_6.B_X.capOn;
    if (_e2643 > 0.5f) {
        let _e2645 = org;
        lo_1 = dot(_e2645, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2647 = c_20;
        lc_2 = dot(_e2647, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2649 = c_20;
        let _e2650 = lc_2;
        cn3_ = (_e2649 - vec3(_e2650));
        let _e2653 = org;
        let _e2654 = lo_1;
        co_1 = length((_e2653 - vec3(_e2654)));
        let _e2658 = cn3_;
        cn = length(_e2658);
        let _e2660 = cn;
        if (_e2660 > 0.0001f) {
            let _e2662 = lc_2;
            lq_1 = clamp(_e2662, 0f, 1f);
            let _e2664 = lq_1;
            let _e2667 = lq_1;
            let _e2673 = unnamed_6.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2664)) * clamp((_e2667 / 0.4f), 0.2f, 1f)) * _e2673);
            let _e2675 = co_1;
            let _e2678 = unnamed_6.B_X.capY;
            let _e2680 = budget;
            allow = ((_e2675 * _e2678) + _e2680);
            let _e2682 = cn;
            let _e2683 = allow;
            xq = (_e2682 / _e2683);
            let _e2685 = xq;
            if (_e2685 < 0.7f) {
                let _e2687 = xq;
                local_30 = _e2687;
            } else {
                let _e2688 = xq;
                local_30 = (0.7f + (0.3f * tanh(((_e2688 - 0.7f) / 0.3f))));
            }
            let _e2694 = local_30;
            yq = _e2694;
            let _e2695 = lc_2;
            let _e2696 = cn3_;
            let _e2697 = yq;
            let _e2698 = allow;
            let _e2700 = cn;
            c_20 = (vec3(_e2695) + (_e2696 * ((_e2697 * _e2698) / _e2700)));
        }
    }
    let _e2707 = unnamed_6.B_X.curveOn;
    if (_e2707 > 0.5f) {
        let _e2709 = c_20;
        q_9 = clamp(_e2709, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2712 = q_9[0u];
        param_624 = _e2712;
        let _e2713 = tbl_u0028_f1_u003b((&param_624));
        param_625 = 256i;
        let _e2715 = q_9[1u];
        param_626 = _e2715;
        let _e2716 = tbl_1_u0028_i1_u003b_f1_u003b((&param_625), (&param_626));
        param_627 = 512i;
        let _e2718 = q_9[2u];
        param_628 = _e2718;
        let _e2719 = tbl_1_u0028_i1_u003b_f1_u003b((&param_627), (&param_628));
        c_20 = vec3<f32>(_e2713, _e2716, _e2719);
    }
    let _e2721 = fuv_5;
    r_7 = (length((_e2721 - vec2(0.5f))) * 1.4142f);
    let _e2728 = unnamed_2.B_P[16i];
    let _e2730 = r_7;
    let _e2734 = c_20;
    c_20 = (_e2734 * (1f + ((_e2728 * 0.8f) * smoothstep(0.25f, 1f, _e2730))));
    let _e2738 = unnamed_2.B_P[35i];
    if (_e2738 > 0f) {
        let _e2741 = fuv_5[0u];
        let _e2743 = fuv_5[1u];
        let _e2746 = outSize_7;
        let _e2749 = outSize_7[0u];
        let _e2751 = outSize_7[1u];
        dq = ((vec2<f32>(_e2741, (1f - _e2743)) * _e2746) / vec2(max(_e2749, _e2751)));
        let _e2755 = dq;
        let _e2758 = unnamed_6.B_X.dustLod;
        let _e2759 = textureSampleLevel(T_dustT, sDust, _e2755, _e2758);
        D_2 = _e2759;
        let _e2762 = unnamed_2.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2762);
        let _e2766 = unnamed_2.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2766);
        let _e2769 = D_2[0u];
        let _e2770 = w1_3;
        let _e2773 = D_2[1u];
        let _e2774 = w2_1;
        lt_1 = clamp(((_e2769 * _e2770) + (_e2773 * _e2774)), 0f, 1f);
        let _e2779 = D_2[2u];
        let _e2780 = w1_3;
        let _e2783 = D_2[3u];
        let _e2784 = w2_1;
        dkk = clamp(((_e2779 * _e2780) + (_e2783 * _e2784)), 0f, 1f);
        let _e2788 = c_20;
        let _e2789 = lt_1;
        let _e2792 = unnamed_2.B_P[35i];
        let _e2798 = unnamed_2.B_P[36i];
        c_20 = mix(_e2788, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2789 * (0.3f + (0.55f * _e2792))) * _e2798)));
        let _e2802 = dkk;
        let _e2805 = unnamed_2.B_P[35i];
        let _e2811 = unnamed_2.B_P[36i];
        let _e2814 = c_20;
        c_20 = (_e2814 * (1f - ((_e2802 * (0.3f + (0.45f * _e2805))) * _e2811)));
    }
    let _e2818 = unnamed_6.B_X.r4_;
    if (_e2818 > 0.5f) {
        let _e2820 = org;
        let _e2821 = org;
        co_2 = (_e2820 - vec3(dot(_e2821, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2825 = c_20;
        cf_1 = clamp(_e2825, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2827 = cf_1;
        let _e2829 = cf_1;
        cf_1 = (_e2829 - vec3(dot(_e2827, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2832 = cf_1;
        let _e2833 = co_2;
        let _e2835 = co_2;
        let _e2836 = co_2;
        keep = clamp((dot(_e2832, _e2833) / max(dot(_e2835, _e2836), 0.0001f)), 0f, 1f);
        let _e2841 = keep;
        let _e2844 = unnamed_6.B_X.r0_;
        let _e2850 = unnamed_2.B_P[23i];
        let _e2853 = unnamed_2.B_P[25i];
        let _e2858 = wide;
        wide = (_e2858 * ((_e2841 * select(1f, 0f, (_e2844 > 0.5f))) * (1f - clamp((_e2850 * _e2853), 0f, 1f))));
    }
    let _e2862 = unnamed_2.B_P[40i];
    if (_e2862 > 0f) {
        let _e2864 = c_20;
        cg = clamp(_e2864, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2866 = cg;
        lum_1 = dot(_e2866, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2868 = dU;
        let _e2869 = outSize_7;
        let _e2874 = unnamed_6.B_X.grainScale;
        posFull = ((_e2868 + (_e2869 * 0.5f)) * _e2874);
        let _e2876 = posFull;
        param_629 = (_e2876 / vec2(1024f));
        let _e2881 = unnamed_6.B_X.grainLod;
        param_630 = _e2881;
        let _e2882 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_629), (&param_630));
        gt = _e2882;
        let _e2884 = gt[0u];
        g3_ = vec3(_e2884);
        let _e2888 = unnamed_2.B_P[43i];
        if (_e2888 > 0f) {
            let _e2892 = unnamed_2.B_P[43i];
            let _e2896 = gt[0u];
            let _e2901 = unnamed_2.B_P[43i];
            let _e2903 = gt;
            g3_ = ((vec3(_e2896) * sqrt((1f - _e2892))) + (_e2903.yzw * sqrt(_e2901)));
        }
        let _e2907 = lum_1;
        param_631 = _e2907;
        let _e2908 = grainCurve_u0028_f1_u003b((&param_631));
        let _e2911 = cg[0u];
        param_632 = _e2911;
        let _e2912 = grainCurve_u0028_f1_u003b((&param_632));
        let _e2914 = cg[1u];
        param_633 = _e2914;
        let _e2915 = grainCurve_u0028_f1_u003b((&param_633));
        let _e2917 = cg[2u];
        param_634 = _e2917;
        let _e2918 = grainCurve_u0028_f1_u003b((&param_634));
        curve = mix(vec3(_e2908), vec3<f32>(_e2912, _e2915, _e2918), vec3(0.85f));
        let _e2924 = unnamed_6.B_X.refLong;
        ampL = clamp(pow((_e2924 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2928 = g3_;
        let _e2929 = curve;
        let _e2933 = unnamed_2.B_P[40i];
        let _e2935 = ampL;
        let _e2939 = unnamed_6.B_X.grainGain;
        let _e2941 = lum_1;
        param_635 = _e2941;
        let _e2944 = unnamed_2.B_P[47i];
        param_636 = _e2944;
        let _e2947 = unnamed_2.B_P[48i];
        param_637 = _e2947;
        let _e2950 = unnamed_2.B_P[49i];
        param_638 = _e2950;
        let _e2951 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_635), (&param_636), (&param_637), (&param_638));
        let _e2954 = c_20;
        c_20 = (_e2954 + ((_e2928 * _e2929) * ((((_e2933 * 0.117f) * _e2935) * _e2939) * _e2951)));
    }
    let _e2958 = unnamed_2.B_P[71i];
    if (_e2958 > 0f) {
        let _e2960 = c_20;
        cg_1 = clamp(_e2960, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2962 = cg_1;
        lum_2 = dot(_e2962, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2964 = dU;
        let _e2965 = outSize_7;
        let _e2970 = unnamed_6.B_X.grainScale;
        posFull_1 = ((_e2964 + (_e2965 * 0.5f)) * _e2970);
        let _e2972 = posFull_1;
        param_639 = (_e2972 / vec2(1024f));
        let _e2977 = unnamed_6.B_X.dzGrainLod;
        param_640 = _e2977;
        let _e2978 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_639), (&param_640));
        gt_1 = _e2978;
        let _e2981 = unnamed_2.B_P[73i];
        if (_e2981 < 0.5f) {
            local_31 = 2f;
        } else {
            let _e2985 = unnamed_2.B_P[73i];
            local_31 = floor((_e2985 + 0.5f));
        }
        let _e2988 = local_31;
        gmode = _e2988;
        let _e2989 = gmode;
        colAmt = select(0.017f, 0.25f, (_e2989 > 3.5f));
        let _e2992 = gmode;
        if (_e2992 < 1.5f) {
            local_32 = 0.8f;
        } else {
            let _e2994 = gmode;
            let _e2996 = gmode;
            local_32 = select(1f, 1.6f, ((_e2994 > 2.5f) && (_e2996 < 3.5f)));
        }
        let _e3000 = local_32;
        amul = _e3000;
        let _e3001 = colAmt;
        let _e3005 = gt_1[0u];
        let _e3008 = colAmt;
        let _e3010 = gt_1;
        g3_1 = ((vec3(_e3005) * sqrt((1f - _e3001))) + (_e3010.yzw * sqrt(_e3008)));
        let _e3014 = lum_2;
        let _e3018 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3014))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3018))));
        let _e3023 = g3_1;
        let _e3026 = unnamed_2.B_P[71i];
        let _e3028 = amul;
        let _e3032 = unnamed_6.B_X.dzGrainGain;
        let _e3034 = tw_3;
        let _e3037 = c_20;
        c_20 = (_e3037 + (_e3023 * ((((_e3026 * 0.085f) * _e3028) * _e3032) * _e3034)));
    }
    let _e3039 = c_20;
    res = clamp(_e3039, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3041 = frL;
    frC = clamp(_e3041.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3044 = wide;
    let _e3045 = res;
    res = (_e3045 + _e3044);
    let _e3048 = fg.on;
    if _e3048 {
        let _e3049 = res;
        let _e3050 = frC;
        let _e3052 = frL[3u];
        res = mix(_e3049, _e3050, vec3(_e3052));
    }
    let _e3055 = gid;
    let _e3058 = unnamed.TILE;
    let _e3062 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3055) - bitcast<vec2<i32>>(_e3058.xy)), vec4<f32>(_e3062.x, _e3062.y, _e3062.z, 1f));
    return;
}

fn s2lx_u0028_vf3_u003b(c_21: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_641: vec3<f32>;

    let _e489 = (*c_21);
    let _e491 = (*c_21);
    param_641 = abs(_e491);
    let _e493 = s2l_u0028_vf3_u003b((&param_641));
    return (sign(_e489) * _e493);
}

fn srgb2p3_u0028_vf3_u003b(c_22: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_9: vec3<f32>;
    var param_642: vec3<f32>;
    var p_12: vec3<f32>;
    var param_643: f32;
    var param_644: f32;
    var param_645: f32;

    let _e494 = (*c_22);
    param_642 = _e494;
    let _e495 = s2lx_u0028_vf3_u003b((&param_642));
    l_9 = _e495;
    let _e496 = l_9;
    let _e498 = l_9;
    let _e500 = l_9;
    p_12 = vec3<f32>(dot(_e496, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e498, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e500, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e504 = p_12[0u];
    param_643 = clamp(_e504, 0f, 1f);
    let _e506 = l2s1_u0028_f1_u003b((&param_643));
    let _e508 = p_12[1u];
    param_644 = clamp(_e508, 0f, 1f);
    let _e510 = l2s1_u0028_f1_u003b((&param_644));
    let _e512 = p_12[2u];
    param_645 = clamp(_e512, 0f, 1f);
    let _e514 = l2s1_u0028_f1_u003b((&param_645));
    return vec3<f32>(_e506, _e510, _e514);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
