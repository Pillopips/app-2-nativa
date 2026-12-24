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
@group(1) @binding(0)
var<storage> unnamed_1: BB0_;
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
var<storage> unnamed_2: BB3_;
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
@group(0) @binding(16)
var T_personT: texture_2d<f32>;
@group(0) @binding(15)
var T_maskT: texture_2d<f32>;
@group(0) @binding(2)
var T_lut: texture_3d<f32>;
@group(0) @binding(7)
var T_dustT: texture_2d<f32>;
@group(1) @binding(4)
var<storage> unnamed_6: BB4_;

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e495 = (*a);
    let _e496 = (*b);
    let _e497 = (*c);
    return select(_e495, _e496, _e497);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e494 = (*a_1);
    let _e495 = (*b_1);
    return (_e494 >= _e495);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e502 = (*uv);
    let _e503 = (*cell);
    f = (_e502 - _e503);
    let _e505 = (*cell);
    let _e507 = (*cell);
    let _e509 = (*cell);
    let _e511 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e505, vec2<f32>(127.1f, 311.7f)), dot(_e507, vec2<f32>(269.5f, 183.3f)), dot(_e509, vec2<f32>(419.2f, 371.9f)), dot(_e511, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e517 = f;
    let _e518 = f;
    let _e521 = h;
    param = _e521.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e523 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e523;
    let _e524 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e526 = h;
    f = (mix(_e517, (vec2(1f) - _e518), _e524) + _e526.zw);
    let _e529 = f;
    let _e530 = (*lod);
    let _e531 = textureSampleLevel(T_dzGrainT, sGrain, _e529, _e530);
    return _e531;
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

    let _e519 = (*uv_1);
    cell_1 = floor(_e519);
    let _e521 = (*uv_1);
    let _e522 = cell_1;
    f_1 = (_e521 - _e522);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e525 = f_1[0u];
    if (_e525 < 0.07f) {
        nb[0u] = -1f;
        let _e529 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e529 / 0.07f)));
    } else {
        let _e535 = f_1[0u];
        if (_e535 > 0.93f) {
            nb[0u] = 1f;
            let _e539 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e539) / 0.07f)));
        }
    }
    let _e546 = f_1[1u];
    if (_e546 < 0.07f) {
        nb[1u] = -1f;
        let _e550 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e550 / 0.07f)));
    } else {
        let _e556 = f_1[1u];
        if (_e556 > 0.93f) {
            nb[1u] = 1f;
            let _e560 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e560) / 0.07f)));
        }
    }
    let _e566 = w1_;
    let _e567 = w1_;
    let _e569 = w1_;
    w1_ = ((_e566 * _e567) * (vec2(3f) - (_e569 * 2f)));
    let _e575 = w1_[0u];
    let _e577 = w1_[1u];
    if ((_e575 + _e577) == 0f) {
        let _e580 = (*uv_1);
        param_5 = _e580;
        let _e581 = cell_1;
        param_6 = _e581;
        let _e582 = (*lod_1);
        param_7 = _e582;
        let _e583 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e583;
    }
    let _e584 = w1_;
    w0_ = (vec2(1f) - _e584);
    let _e588 = w0_[0u];
    let _e590 = w0_[1u];
    wa = (_e588 * _e590);
    let _e593 = w1_[0u];
    let _e595 = w0_[1u];
    wb = (_e593 * _e595);
    let _e598 = w0_[0u];
    let _e600 = w1_[1u];
    wc = (_e598 * _e600);
    let _e603 = w1_[0u];
    let _e605 = w1_[1u];
    wd = (_e603 * _e605);
    let _e607 = wa;
    let _e608 = (*uv_1);
    param_8 = _e608;
    let _e609 = cell_1;
    param_9 = _e609;
    let _e610 = (*lod_1);
    param_10 = _e610;
    let _e611 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e611 * _e607);
    let _e613 = wb;
    if (_e613 > 0f) {
        let _e615 = wb;
        let _e616 = cell_1;
        let _e618 = nb[0u];
        let _e621 = (*uv_1);
        param_11 = _e621;
        param_12 = (_e616 + vec2<f32>(_e618, 0f));
        let _e622 = (*lod_1);
        param_13 = _e622;
        let _e623 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e625 = r;
        r = (_e625 + (_e623 * _e615));
    }
    let _e627 = wc;
    if (_e627 > 0f) {
        let _e629 = wc;
        let _e630 = cell_1;
        let _e632 = nb[1u];
        let _e635 = (*uv_1);
        param_14 = _e635;
        param_15 = (_e630 + vec2<f32>(0f, _e632));
        let _e636 = (*lod_1);
        param_16 = _e636;
        let _e637 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e639 = r;
        r = (_e639 + (_e637 * _e629));
    }
    let _e641 = wd;
    if (_e641 > 0f) {
        let _e643 = wd;
        let _e644 = cell_1;
        let _e645 = nb;
        let _e647 = (*uv_1);
        param_17 = _e647;
        param_18 = (_e644 + _e645);
        let _e648 = (*lod_1);
        param_19 = _e648;
        let _e649 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e651 = r;
        r = (_e651 + (_e649 * _e643));
    }
    let _e653 = r;
    let _e654 = wa;
    let _e655 = wa;
    let _e657 = wb;
    let _e658 = wb;
    let _e661 = wc;
    let _e662 = wc;
    let _e665 = wd;
    let _e666 = wd;
    return (_e653 * inverseSqrt(((((_e654 * _e655) + (_e657 * _e658)) + (_e661 * _e662)) + (_e665 * _e666))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e499 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e499));
    let _e502 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e502);
    let _e504 = ws;
    let _e506 = wh;
    wm = max(((1f - _e504) - _e506), 0f);
    let _e509 = (*gs);
    let _e510 = ws;
    let _e512 = (*gm);
    let _e513 = wm;
    let _e516 = (*gh);
    let _e517 = wh;
    return (((_e509 * _e510) + (_e512 * _e513)) + (_e516 * _e517));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e495 = (*l_1);
    x = (clamp(_e495, 0f, 1f) * 32f);
    let _e498 = x;
    i = i32(min(floor(_e498), 31f));
    let _e502 = i;
    let _e505 = unnamed_4.GN[_e502];
    let _e506 = i;
    let _e510 = unnamed_4.GN[(_e506 + 1i)];
    let _e511 = x;
    let _e512 = i;
    return mix(_e505, _e510, (_e511 - f32(_e512)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<bool>;

    let _e502 = (*uv_2);
    let _e503 = (*cell_2);
    f_2 = (_e502 - _e503);
    let _e505 = (*cell_2);
    let _e507 = (*cell_2);
    let _e509 = (*cell_2);
    let _e511 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e505, vec2<f32>(127.1f, 311.7f)), dot(_e507, vec2<f32>(269.5f, 183.3f)), dot(_e509, vec2<f32>(419.2f, 371.9f)), dot(_e511, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e517 = f_2;
    let _e518 = f_2;
    let _e521 = h_1;
    param_20 = _e521.xy;
    param_21 = vec2<f32>(0.5f, 0.5f);
    let _e523 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, 0f);
    param_23 = vec2<f32>(1f, 1f);
    param_24 = _e523;
    let _e524 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_22), (&param_23), (&param_24));
    let _e526 = h_1;
    f_2 = (mix(_e517, (vec2(1f) - _e518), _e524) + _e526.zw);
    let _e529 = f_2;
    let _e530 = (*lod_2);
    let _e531 = textureSampleLevel(T_grainT, sGrain, _e529, _e530);
    return _e531;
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

    let _e519 = (*uv_3);
    cell_3 = floor(_e519);
    let _e521 = (*uv_3);
    let _e522 = cell_3;
    f_3 = (_e521 - _e522);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e525 = f_3[0u];
    if (_e525 < 0.07f) {
        nb_1[0u] = -1f;
        let _e529 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e529 / 0.07f)));
    } else {
        let _e535 = f_3[0u];
        if (_e535 > 0.93f) {
            nb_1[0u] = 1f;
            let _e539 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e539) / 0.07f)));
        }
    }
    let _e546 = f_3[1u];
    if (_e546 < 0.07f) {
        nb_1[1u] = -1f;
        let _e550 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e550 / 0.07f)));
    } else {
        let _e556 = f_3[1u];
        if (_e556 > 0.93f) {
            nb_1[1u] = 1f;
            let _e560 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e560) / 0.07f)));
        }
    }
    let _e566 = w1_1;
    let _e567 = w1_1;
    let _e569 = w1_1;
    w1_1 = ((_e566 * _e567) * (vec2(3f) - (_e569 * 2f)));
    let _e575 = w1_1[0u];
    let _e577 = w1_1[1u];
    if ((_e575 + _e577) == 0f) {
        let _e580 = (*uv_3);
        param_25 = _e580;
        let _e581 = cell_3;
        param_26 = _e581;
        let _e582 = (*lod_3);
        param_27 = _e582;
        let _e583 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
        return _e583;
    }
    let _e584 = w1_1;
    w0_1 = (vec2(1f) - _e584);
    let _e588 = w0_1[0u];
    let _e590 = w0_1[1u];
    wa_1 = (_e588 * _e590);
    let _e593 = w1_1[0u];
    let _e595 = w0_1[1u];
    wb_1 = (_e593 * _e595);
    let _e598 = w0_1[0u];
    let _e600 = w1_1[1u];
    wc_1 = (_e598 * _e600);
    let _e603 = w1_1[0u];
    let _e605 = w1_1[1u];
    wd_1 = (_e603 * _e605);
    let _e607 = wa_1;
    let _e608 = (*uv_3);
    param_28 = _e608;
    let _e609 = cell_3;
    param_29 = _e609;
    let _e610 = (*lod_3);
    param_30 = _e610;
    let _e611 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    r_1 = (_e611 * _e607);
    let _e613 = wb_1;
    if (_e613 > 0f) {
        let _e615 = wb_1;
        let _e616 = cell_3;
        let _e618 = nb_1[0u];
        let _e621 = (*uv_3);
        param_31 = _e621;
        param_32 = (_e616 + vec2<f32>(_e618, 0f));
        let _e622 = (*lod_3);
        param_33 = _e622;
        let _e623 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        let _e625 = r_1;
        r_1 = (_e625 + (_e623 * _e615));
    }
    let _e627 = wc_1;
    if (_e627 > 0f) {
        let _e629 = wc_1;
        let _e630 = cell_3;
        let _e632 = nb_1[1u];
        let _e635 = (*uv_3);
        param_34 = _e635;
        param_35 = (_e630 + vec2<f32>(0f, _e632));
        let _e636 = (*lod_3);
        param_36 = _e636;
        let _e637 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
        let _e639 = r_1;
        r_1 = (_e639 + (_e637 * _e629));
    }
    let _e641 = wd_1;
    if (_e641 > 0f) {
        let _e643 = wd_1;
        let _e644 = cell_3;
        let _e645 = nb_1;
        let _e647 = (*uv_3);
        param_37 = _e647;
        param_38 = (_e644 + _e645);
        let _e648 = (*lod_3);
        param_39 = _e648;
        let _e649 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e651 = r_1;
        r_1 = (_e651 + (_e649 * _e643));
    }
    let _e653 = r_1;
    let _e654 = wa_1;
    let _e655 = wa_1;
    let _e657 = wb_1;
    let _e658 = wb_1;
    let _e661 = wc_1;
    let _e662 = wc_1;
    let _e665 = wd_1;
    let _e666 = wd_1;
    return (_e653 * inverseSqrt(((((_e654 * _e655) + (_e657 * _e658)) + (_e661 * _e662)) + (_e665 * _e666))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e496 = (*v);
    x_1 = (clamp(_e496, 0f, 1f) * 255f);
    let _e499 = x_1;
    i_1 = i32(min(floor(_e499), 254f));
    let _e503 = (*_ix_T);
    let _e504 = i_1;
    let _e508 = unnamed_3.B_CRV[(_e503 + _e504)];
    let _e509 = (*_ix_T);
    let _e510 = i_1;
    let _e515 = unnamed_3.B_CRV[(_e509 + (_e510 + 1i))];
    let _e516 = x_1;
    let _e517 = i_1;
    return mix(_e508, _e515, (_e516 - f32(_e517)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e495 = (*v_1);
    x_2 = (clamp(_e495, 0f, 1f) * 255f);
    let _e498 = x_2;
    i_2 = i32(min(floor(_e498), 254f));
    let _e502 = i_2;
    let _e505 = unnamed_3.B_CRV[_e502];
    let _e506 = i_2;
    let _e510 = unnamed_3.B_CRV[(_e506 + 1i)];
    let _e511 = x_2;
    let _e512 = i_2;
    return mix(_e505, _e510, (_e511 - f32(_e512)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e494 = (*h_2);
    p = (abs(((fract((vec3(_e494) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e504 = p;
    return clamp(_e504, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e496 = (*c_1)[0u];
    let _e498 = K;
    let _e504 = K[3u];
    p_1 = abs(((fract((vec3(_e496) + _e498.xyz)) * 6f) - vec3(_e504)));
    let _e509 = (*c_1)[2u];
    let _e511 = K[0u];
    let _e513 = p_1;
    let _e515 = K[0u];
    let _e520 = (*c_1)[1u];
    return (mix(vec3(_e511), clamp((_e513 - vec3(_e515)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e520)) * _e509);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e496 = (*h_3);
    let _e498 = (*center);
    a_2 = (((_e496 * 360f) - _e498) + 180f);
    let _e501 = a_2;
    let _e502 = a_2;
    m = (_e501 - (360f * floor((_e502 / 360f))));
    let _e507 = m;
    return abs((_e507 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_40: f32;
    var param_41: f32;

    let _e500 = (*hue);
    param_40 = _e500;
    let _e501 = (*cen);
    param_41 = _e501;
    let _e502 = hueDist_u0028_f1_u003b_f1_u003b((&param_40), (&param_41));
    w = max((1f - (_e502 / 40f)), 0f);
    let _e506 = w;
    let _e507 = w;
    let _e509 = w;
    w = ((_e506 * _e507) * (3f - (2f * _e509)));
    let _e513 = w;
    let _e514 = (*dh);
    let _e515 = (*ds);
    let _e516 = (*dl);
    return (vec3<f32>(_e514, _e515, _e516) * _e513);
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
    let _e501 = (*c_2)[1u];
    let _e503 = (*c_2)[2u];
    if (_e501 >= _e503) {
        let _e506 = (*c_2)[1u];
        let _e508 = (*c_2)[2u];
        let _e510 = K_1[0u];
        let _e512 = K_1[1u];
        local = vec4<f32>(_e506, _e508, _e510, _e512);
    } else {
        let _e515 = (*c_2)[2u];
        let _e517 = (*c_2)[1u];
        let _e519 = K_1[3u];
        let _e521 = K_1[2u];
        local = vec4<f32>(_e515, _e517, _e519, _e521);
    }
    let _e523 = local;
    p_2 = _e523;
    let _e525 = (*c_2)[0u];
    let _e527 = p_2[0u];
    if (_e525 >= _e527) {
        let _e530 = (*c_2)[0u];
        let _e532 = p_2[1u];
        let _e534 = p_2[2u];
        let _e536 = p_2[0u];
        local_1 = vec4<f32>(_e530, _e532, _e534, _e536);
    } else {
        let _e539 = p_2[0u];
        let _e541 = p_2[1u];
        let _e543 = p_2[3u];
        let _e545 = (*c_2)[0u];
        local_1 = vec4<f32>(_e539, _e541, _e543, _e545);
    }
    let _e547 = local_1;
    q = _e547;
    let _e549 = q[0u];
    let _e551 = q[3u];
    let _e553 = q[1u];
    d = (_e549 - min(_e551, _e553));
    e = 0.0000000001f;
    let _e557 = q[2u];
    let _e559 = q[3u];
    let _e561 = q[1u];
    let _e563 = d;
    let _e565 = e;
    let _e570 = d;
    let _e572 = q[0u];
    let _e573 = e;
    let _e577 = q[0u];
    return vec3<f32>(abs((_e557 + ((_e559 - _e561) / ((6f * _e563) + _e565)))), (_e570 / (_e572 + _e573)), _e577);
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

    let _e506 = (*rgbIn);
    rgb = clamp(_e506, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e508 = rgb;
    y = dot(_e508, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e511 = rgb[2u];
    let _e512 = y;
    let _e516 = rgb[0u];
    let _e517 = y;
    cc = vec2<f32>(((_e511 - _e512) * 0.564f), ((_e516 - _e517) * 0.713f));
    let _e521 = cc;
    let _e523 = (*skinRange);
    q_1 = ((_e521 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e523)));
    let _e527 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e527)));
    let _e532 = rgb[0u];
    let _e534 = rgb[1u];
    let _e536 = rgb[2u];
    mx = max(_e532, max(_e534, _e536));
    let _e540 = rgb[0u];
    let _e542 = rgb[1u];
    let _e544 = rgb[2u];
    mn = min(_e540, min(_e542, _e544));
    let _e547 = mx;
    let _e548 = mn;
    let _e550 = mx;
    sat = ((_e547 - _e548) / max(_e550, 0.001f));
    let _e553 = sat;
    let _e555 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e553) * (1f - smoothstep(0.52f, 0.7f, _e555)));
    let _e560 = rgb[1u];
    let _e562 = rgb[2u];
    let _e565 = rgb[0u];
    let _e567 = rgb[2u];
    hr = ((_e560 - _e562) / max((_e565 - _e567), 0.001f));
    let _e571 = hr;
    let _e573 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e571) * (1f - smoothstep(0.52f, 0.66f, _e573)));
    let _e578 = rgb[0u];
    let _e580 = rgb[1u];
    let _e584 = rgb[1u];
    let _e586 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e578 - _e580)) * smoothstep(-0.01f, 0.04f, (_e584 - _e586)));
    let _e590 = e_1;
    let _e591 = sw;
    let _e593 = hw;
    let _e595 = ord;
    return (((_e590 * _e591) * _e593) * _e595);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e501 = (*lod_4);
    let _e504 = (*size);
    o = (vec2((exp2(_e501) * 0.6f)) / _e504);
    let _e507 = (*lod_4);
    let _e508 = (*blurScale);
    l_2 = max((_e507 - _e508), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e511 = (*uv_4);
    let _e512 = l_2;
    let _e513 = textureSampleLevel(T_blurT, sLin, _e511, _e512);
    let _e515 = z;
    let _e516 = u;
    s = (clamp(_e513.xyz, _e515, _e516) * 0.4f);
    let _e519 = (*uv_4);
    let _e521 = o[0u];
    let _e524 = l_2;
    let _e525 = textureSampleLevel(T_blurT, sLin, (_e519 + vec2<f32>(_e521, 0f)), _e524);
    let _e527 = z;
    let _e528 = u;
    let _e531 = s;
    s = (_e531 + (clamp(_e525.xyz, _e527, _e528) * 0.15f));
    let _e533 = (*uv_4);
    let _e535 = o[0u];
    let _e538 = l_2;
    let _e539 = textureSampleLevel(T_blurT, sLin, (_e533 - vec2<f32>(_e535, 0f)), _e538);
    let _e541 = z;
    let _e542 = u;
    let _e545 = s;
    s = (_e545 + (clamp(_e539.xyz, _e541, _e542) * 0.15f));
    let _e547 = (*uv_4);
    let _e549 = o[1u];
    let _e552 = l_2;
    let _e553 = textureSampleLevel(T_blurT, sLin, (_e547 + vec2<f32>(0f, _e549)), _e552);
    let _e555 = z;
    let _e556 = u;
    let _e559 = s;
    s = (_e559 + (clamp(_e553.xyz, _e555, _e556) * 0.15f));
    let _e561 = (*uv_4);
    let _e563 = o[1u];
    let _e566 = l_2;
    let _e567 = textureSampleLevel(T_blurT, sLin, (_e561 - vec2<f32>(0f, _e563)), _e566);
    let _e569 = z;
    let _e570 = u;
    let _e573 = s;
    s = (_e573 + (clamp(_e567.xyz, _e569, _e570) * 0.15f));
    let _e575 = s;
    return _e575;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_42: vec3<f32>;
    var param_43: f32;

    let _e497 = (*rgb_1);
    y_1 = dot(clamp(_e497, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e500 = (*rgb_1);
    param_42 = _e500;
    let _e501 = (*skinRange_1);
    param_43 = _e501;
    let _e502 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_42), (&param_43));
    let _e503 = y_1;
    let _e506 = y_1;
    return ((_e502 * smoothstep(0.07f, 0.2f, _e503)) * (1f - smoothstep(0.93f, 1f, _e506)));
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
    var phi_6794_: bool;

    let _e520 = unnamed_1.B_P[12i];
    let _e522 = (abs(_e520) > 0.001f);
    phi_6794_ = _e522;
    if _e522 {
        let _e523 = (*skinGain);
        let _e525 = (*skinReg);
        phi_6794_ = ((_e523 > 0f) || (_e525 > 0.5f));
    }
    let _e529 = phi_6794_;
    if !(_e529) {
        let _e531 = (*c_3);
        return _e531;
    }
    let _e534 = unnamed_1.B_P[13i];
    rng = _e534;
    let _e535 = (*c_3);
    param_44 = _e535;
    let _e536 = rng;
    param_45 = _e536;
    let _e537 = skinMask_u0028_vf3_u003b_f1_u003b((&param_44), (&param_45));
    sk = _e537;
    let _e538 = (*skinReg);
    if (_e538 > 0.5f) {
        let _e540 = (*regMask);
        let _e542 = sk;
        sk = (_e542 * smoothstep(0.08f, 0.55f, _e540));
    } else {
        let _e544 = (*skinGain);
        let _e545 = sk;
        sk = (_e545 * _e544);
    }
    let _e547 = sk;
    let _e549 = (*skinReg);
    if ((_e547 > 0f) && (_e549 < 0.5f)) {
        let _e553 = (*size_1)[0u];
        let _e555 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e553, _e555) * 0.008f)), 2f, 8f);
        let _e560 = (*uv_5);
        param_46 = _e560;
        let _e561 = lod_5;
        param_47 = _e561;
        let _e562 = (*size_1);
        param_48 = _e562;
        let _e563 = (*blurScale_1);
        param_49 = _e563;
        let _e564 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_46), (&param_47), (&param_48), (&param_49));
        param_50 = _e564;
        let _e565 = rng;
        param_51 = _e565;
        let _e566 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
        let _e568 = sk;
        sk = (_e568 * smoothstep(0.03f, 0.4f, _e566));
    }
    let _e570 = sk;
    if (_e570 > 0f) {
        let _e572 = (*c_3);
        yy = dot(_e572, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e574 = (*c_3);
        I = dot(_e574, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e576 = (*c_3);
        Q = dot(_e576, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e580 = unnamed_1.B_P[12i];
        let _e583 = sk;
        ang = ((-(_e580) * 0.32f) * _e583);
        let _e585 = ang;
        ca = cos(_e585);
        let _e587 = ang;
        sa = sin(_e587);
        let _e589 = I;
        let _e590 = ca;
        let _e592 = Q;
        let _e593 = sa;
        I2_ = ((_e589 * _e590) - (_e592 * _e593));
        let _e596 = I;
        let _e597 = sa;
        let _e599 = Q;
        let _e600 = ca;
        Q2_ = ((_e596 * _e597) + (_e599 * _e600));
        let _e603 = yy;
        let _e604 = I2_;
        let _e607 = Q2_;
        let _e610 = yy;
        let _e611 = I2_;
        let _e614 = Q2_;
        let _e617 = yy;
        let _e618 = I2_;
        let _e621 = Q2_;
        (*c_3) = max(vec3<f32>(((_e603 + (0.956f * _e604)) + (0.621f * _e607)), ((_e610 - (0.272f * _e611)) - (0.647f * _e614)), ((_e617 - (1.106f * _e618)) + (1.703f * _e621))), vec3<f32>(0f, 0f, 0f));
    }
    let _e626 = (*c_3);
    return _e626;
}

fn flashBurn_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e494 = (*c_4);
    gl2_ = dot(_e494, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e496 = (*c_4);
    let _e497 = gl2_;
    let _e499 = gl2_;
    let _e504 = unnamed_1.B_P[17i];
    let _e508 = unnamed_1.B_P[19i];
    return mix(_e496, vec3(_e497), vec3((((smoothstep(0.7f, 1.05f, _e499) * 0.55f) * _e504) * _e508)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_5: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_52: f32;

    let _e499 = unnamed_1.B_P[14i];
    let _e500 = (*imgBlack);
    fd = (_e499 * clamp((1f - (_e500 / 0.14f)), 0.3f, 1f));
    let _e507 = unnamed_1.B_P[74i];
    param_52 = (_e507 / 360f);
    let _e509 = hue2rgb_u0028_f1_u003b((&param_52));
    let _e513 = unnamed_1.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e509 * 1.15f), vec3((clamp(_e513, 0f, 1f) * 0.8f)));
    let _e518 = (*c_5);
    let _e519 = fd;
    let _e523 = fd;
    let _e525 = (*c_5);
    let _e531 = fog;
    return ((_e518 * (1f - (_e519 * 0.04f))) + ((pow(clamp((vec3(1f) - _e525), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e523 * 0.17f)) * _e531));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e495 = (*a_3);
    let _e496 = (*b_2);
    let _e497 = (*c_6);
    return select(_e495, _e496, _e497);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e494 = (*a_4);
    let _e495 = (*b_3);
    return (_e494 >= _e495);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e493 = (*c_7);
    return pow(max(_e493, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e499 = (*x_3)[0u];
    let _e501 = (*x_3)[1u];
    let _e503 = (*x_3)[2u];
    m_1 = max(_e499, max(_e501, _e503));
    let _e506 = m_1;
    let _e507 = (*knee);
    if (_e506 <= _e507) {
        let _e509 = (*x_3);
        return _e509;
    }
    let _e510 = (*knee);
    a_5 = max((1f - _e510), 0.001f);
    let _e513 = (*knee);
    let _e514 = a_5;
    let _e515 = m_1;
    let _e516 = (*knee);
    let _e518 = a_5;
    m2_ = (_e513 + (_e514 * tanh(((_e515 - _e516) / _e518))));
    let _e523 = (*x_3);
    let _e524 = m2_;
    let _e525 = m_1;
    y_2 = (_e523 * (_e524 / _e525));
    let _e528 = y_2;
    let _e529 = m2_;
    let _e531 = m_1;
    return mix(_e528, vec3(_e529), vec3(smoothstep(1f, 2.2f, _e531)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e493 = (*c_8);
    return pow(max(_e493, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_53: f32;

    let _e496 = (*hueDeg);
    param_53 = fract((_e496 / 360f));
    let _e499 = hue2rgb_u0028_f1_u003b((&param_53));
    col = _e499;
    let _e500 = col;
    let _e502 = col;
    let _e503 = (*L);
    col = mix((_e500 * vec3<f32>(1f, 0.55f, 0.45f)), _e502, vec3(smoothstep(0.05f, 0.6f, _e503)));
    let _e507 = col;
    let _e508 = (*L);
    return mix(_e507, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e508))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e495 = (*p_3)[0u];
    let _e497 = (*p_3)[1u];
    let _e499 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e495, _e497, _e499) * 0.1031f));
    let _e503 = p3_;
    let _e504 = p3_;
    let _e509 = p3_;
    p3_ = (_e509 + vec3(dot(_e503, (_e504.yzx + vec3(33.33f)))));
    let _e513 = p3_[0u];
    let _e515 = p3_[1u];
    let _e518 = p3_[2u];
    return fract(((_e513 + _e515) * _e518));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_54: vec2<f32>;

    let _e495 = (*c_9);
    let _e496 = (*seed);
    param_54 = (_e495 + vec2(_e496));
    let _e499 = dl_hash12_u0028_vf2_u003b((&param_54));
    return ((_e499 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e494 = (*d_1);
    let _e495 = (*d_1);
    t = max(0f, (1f - ((_e494 * _e495) * 0.25f)));
    let _e500 = t;
    let _e501 = t;
    return (_e500 * _e501);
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

    let _e512 = (*p_4);
    i_3 = floor(_e512);
    let _e514 = (*p_4);
    let _e515 = i_3;
    f_4 = (_e514 - _e515);
    let _e517 = (*sigma);
    let _e519 = (*sigma);
    inv = (1f / ((2f * _e517) * _e519));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e522 = k;
        if (_e522 < 4i) {
            let _e525 = f_4[0u];
            let _e526 = k;
            dx = (_e525 - f32((_e526 - 1i)));
            let _e531 = f_4[1u];
            let _e532 = k;
            dy = (_e531 - f32((_e532 - 1i)));
            let _e536 = k;
            let _e537 = dx;
            let _e539 = dx;
            let _e541 = inv;
            let _e544 = dx;
            param_55 = _e544;
            let _e545 = dl_win_u0028_f1_u003b((&param_55));
            wx[_e536] = (exp(((-(_e537) * _e539) * _e541)) * _e545);
            let _e548 = k;
            let _e549 = dy;
            let _e551 = dy;
            let _e553 = inv;
            let _e556 = dy;
            param_56 = _e556;
            let _e557 = dl_win_u0028_f1_u003b((&param_56));
            wy[_e548] = (exp(((-(_e549) * _e551) * _e553)) * _e557);
            let _e560 = k;
            let _e562 = wx[_e560];
            let _e563 = k;
            let _e565 = wx[_e563];
            let _e567 = nx;
            nx = (_e567 + (_e562 * _e565));
            let _e569 = k;
            let _e571 = wy[_e569];
            let _e572 = k;
            let _e574 = wy[_e572];
            let _e576 = ny;
            ny = (_e576 + (_e571 * _e574));
            continue;
        } else {
            break;
        }
        continuing {
            let _e578 = k;
            k = (_e578 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e580 = y_3;
        if (_e580 < 4i) {
            x_4 = 0i;
            loop {
                let _e582 = x_4;
                if (_e582 < 4i) {
                    let _e584 = x_4;
                    let _e586 = wx[_e584];
                    let _e587 = y_3;
                    let _e589 = wy[_e587];
                    let _e591 = i_3;
                    let _e592 = x_4;
                    let _e595 = y_3;
                    param_57 = (_e591 + vec2<f32>(f32((_e592 - 1i)), f32((_e595 - 1i))));
                    let _e600 = (*seed_1);
                    param_58 = _e600;
                    let _e601 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_57), (&param_58));
                    let _e603 = acc;
                    acc = (_e603 + ((_e586 * _e589) * _e601));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e605 = x_4;
                    x_4 = (_e605 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e607 = y_3;
            y_3 = (_e607 + 1i);
        }
    }
    let _e609 = acc;
    let _e610 = nx;
    let _e611 = ny;
    return (_e609 / sqrt((_e610 * _e611)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_59: vec2<f32>;

    let _e495 = (*s_1);
    let _e497 = (*k_1);
    let _e500 = (*s_1);
    let _e502 = (*k_1);
    param_59 = vec2<f32>(((_e495 * 12.9898f) + (_e497 * 78.233f)), ((_e500 * 3.1731f) + (_e502 * 5.7131f)));
    let _e506 = dl_hash12_u0028_vf2_u003b((&param_59));
    return _e506;
}

fn leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(fuvDown: ptr<function, vec2<f32>>, outSize: ptr<function, vec2<f32>>, leak: ptr<function, f32>, leakHue: ptr<function, f32>, leakAngle: ptr<function, f32>, leakSeed: ptr<function, f32>, leakType: ptr<function, f32>) -> vec3<f32> {
    var fuv: vec2<f32>;
    var mx_1: f32;
    var sv: vec2<f32>;
    var local_2: vec2<f32>;
    var param_60: f32;
    var param_61: f32;
    var param_62: f32;
    var param_63: f32;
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
    var param_64: vec2<f32>;
    var param_65: f32;
    var param_66: f32;
    var streak: f32;
    var param_67: vec2<f32>;
    var param_68: f32;
    var param_69: f32;
    var prof: f32;
    var L_1: f32;
    var param_70: f32;
    var param_71: f32;
    var param_72: vec3<f32>;
    var tt: f32;
    var sc_1: vec2<f32>;
    var dist_1: f32;
    var n1_1: f32;
    var param_73: vec2<f32>;
    var param_74: f32;
    var param_75: f32;
    var L_2: f32;
    var param_76: f32;
    var param_77: f32;
    var param_78: vec3<f32>;
    var sp: f32;
    var tp: f32;
    var z1_: f32;
    var z2_: f32;
    var band: f32;
    var v_2: f32;
    var param_79: vec2<f32>;
    var param_80: f32;
    var param_81: f32;
    var L_3: f32;
    var param_82: f32;
    var param_83: f32;
    var param_84: vec3<f32>;
    var tt_1: f32;
    var sc_2: vec2<f32>;
    var ax: vec2<f32>;
    var r_2: vec2<f32>;
    var along_1: f32;
    var lat: f32;
    var w_1: f32;
    var n1_2: f32;
    var param_85: vec2<f32>;
    var param_86: f32;
    var param_87: f32;
    var zl: f32;
    var L_4: f32;
    var param_88: f32;
    var param_89: f32;
    var param_90: vec3<f32>;
    var sp_1: f32;
    var n1_3: f32;
    var param_91: vec2<f32>;
    var param_92: f32;
    var param_93: f32;
    var sm: f32;
    var L_5: f32;
    var param_94: f32;
    var param_95: f32;
    var param_96: vec3<f32>;
    var s_2: f32;
    var ns: i32;
    var param_97: f32;
    var param_98: f32;
    var i_5: i32;
    var fi_1: f32;
    var k_2: f32;
    var ang_2: f32;
    var param_99: f32;
    var param_100: f32;
    var param_101: f32;
    var param_102: f32;
    var dr_1: vec2<f32>;
    var tt_2: f32;
    var sc_3: vec2<f32>;
    var param_103: f32;
    var param_104: f32;
    var phi: f32;
    var param_105: f32;
    var param_106: f32;
    var st: f32;
    var param_107: f32;
    var param_108: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var ra: f32;
    var param_109: f32;
    var param_110: f32;
    var rb: f32;
    var param_111: f32;
    var param_112: f32;
    var param_113: f32;
    var param_114: f32;
    var param_115: f32;
    var param_116: f32;
    var q_3: vec2<f32>;
    var uu: f32;
    var vv: f32;
    var d2_: f32;
    var lobe: f32;
    var R: f32;
    var param_117: f32;
    var param_118: f32;
    var zr: f32;
    var n1_4: f32;
    var param_119: vec2<f32>;
    var param_120: f32;
    var param_121: f32;
    var amp: f32;
    var param_122: f32;
    var param_123: f32;
    var L_6: f32;
    var hue_1: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var param_127: f32;
    var param_128: vec3<f32>;
    var e_2: f32;
    var an: f32;
    var ud: vec2<f32>;
    var n1_5: f32;
    var param_129: vec2<f32>;
    var param_130: f32;
    var param_131: f32;
    var side: f32;
    var L_7: f32;
    var param_132: f32;
    var param_133: f32;
    var param_134: vec3<f32>;

    let _e657 = (*fuvDown)[0u];
    let _e659 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e657, (1f - _e659));
    let _e663 = (*outSize)[0u];
    let _e665 = (*outSize)[1u];
    mx_1 = max(_e663, _e665);
    let _e667 = (*leakSeed);
    if (_e667 > 0.5f) {
        let _e669 = (*leakSeed);
        param_60 = _e669;
        param_61 = 91f;
        let _e670 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_60), (&param_61));
        let _e671 = (*leakSeed);
        param_62 = _e671;
        param_63 = 92f;
        let _e672 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_62), (&param_63));
        local_2 = (vec2<f32>(_e670, _e672) * 60f);
    } else {
        local_2 = vec2<f32>(0f, 0f);
    }
    let _e675 = local_2;
    sv = _e675;
    let _e676 = (*outSize);
    let _e678 = mx_1;
    hx = ((_e676 * 0.5f) / vec2(_e678));
    let _e681 = fuv;
    let _e684 = (*outSize);
    let _e686 = mx_1;
    Q_1 = (((_e681 - vec2(0.5f)) * _e684) / vec2(_e686));
    let _e689 = (*leakType);
    ty = i32((_e689 + 0.5f));
    let _e692 = (*leakAngle);
    a0_ = (_e692 * 0.017453292f);
    let _e694 = a0_;
    let _e696 = a0_;
    dir = vec2<f32>(cos(_e694), -(sin(_e696)));
    let _e701 = dir[1u];
    let _e704 = dir[0u];
    per = vec2<f32>(-(_e701), _e704);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e706 = ty;
    if (_e706 == 0i) {
        i_4 = 0i;
        loop {
            let _e708 = i_4;
            if (_e708 < 2i) {
                let _e710 = i_4;
                fi = f32(_e710);
                let _e712 = a0_;
                let _e713 = fi;
                ang_1 = (_e712 + (_e713 * 2.4f));
                let _e716 = ang_1;
                let _e718 = ang_1;
                dr = vec2<f32>(cos(_e716), -(sin(_e718)));
                let _e722 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e722 * 0.6f));
                let _e725 = fuv;
                let _e726 = sc;
                let _e728 = (*outSize);
                let _e730 = mx_1;
                q_2 = (((_e725 - _e726) * _e728) / vec2(_e730));
                let _e733 = q_2;
                dist = length(_e733);
                let _e735 = q_2;
                let _e737 = dr[1u];
                let _e740 = dr[0u];
                along = dot(_e735, vec2<f32>(-(_e737), _e740));
                let _e743 = q_2;
                let _e744 = dr;
                radial = dot(_e743, _e744);
                let _e746 = q_2;
                let _e750 = fi;
                let _e754 = sv;
                let _e756 = fi;
                param_64 = ((((_e746 * 3f) + vec2(11f)) + vec2((_e750 * 17f))) + _e754);
                param_65 = 0.9f;
                param_66 = (5f + _e756);
                let _e758 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_64), (&param_65), (&param_66));
                n1_ = _e758;
                let _e759 = along;
                let _e761 = radial;
                let _e764 = fi;
                let _e768 = sv;
                let _e770 = fi;
                param_67 = ((vec2<f32>((_e759 * 5f), (_e761 * 0.8f)) + vec2((_e764 * 13f))) + _e768);
                param_68 = 0.8f;
                param_69 = (9f + _e770);
                let _e772 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_67), (&param_68), (&param_69));
                streak = _e772;
                let _e773 = dist;
                prof = exp((-(_e773) * 2.7f));
                let _e777 = prof;
                let _e778 = n1_;
                let _e783 = streak;
                let _e788 = (*leak);
                let _e791 = fi;
                L_1 = (((((_e777 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e778)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e783)))) * _e788) * 1.4f) / (1f + (0.9f * _e791)));
                let _e795 = (*leakHue);
                let _e796 = fi;
                let _e799 = L_1;
                param_70 = _e799;
                param_71 = (_e795 + (_e796 * 28f));
                let _e800 = leakColor_u0028_f1_u003b_f1_u003b((&param_70), (&param_71));
                param_72 = _e800;
                let _e801 = toLin22_u0028_vf3_u003b((&param_72));
                let _e802 = L_1;
                let _e805 = acc_1;
                acc_1 = (_e805 + ((_e801 * _e802) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e807 = i_4;
                i_4 = (_e807 + 1i);
            }
        }
    } else {
        let _e809 = ty;
        if (_e809 == 1i) {
            let _e812 = hx[0u];
            let _e814 = dir[0u];
            let _e819 = hx[1u];
            let _e821 = dir[1u];
            tt = min((_e812 / max(abs(_e814), 0.001f)), (_e819 / max(abs(_e821), 0.001f)));
            let _e826 = dir;
            let _e827 = tt;
            sc_1 = ((_e826 * _e827) * 1.02f);
            let _e830 = Q_1;
            let _e831 = sc_1;
            dist_1 = length((_e830 - _e831));
            let _e834 = Q_1;
            let _e838 = sv;
            param_73 = (((_e834 * 2.4f) + vec2(7f)) + _e838);
            param_74 = 0.9f;
            param_75 = 21f;
            let _e840 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_73), (&param_74), (&param_75));
            n1_1 = _e840;
            let _e841 = dist_1;
            let _e846 = n1_1;
            let _e851 = (*leak);
            L_2 = (((exp(-(pow((_e841 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e846)))) * _e851) * 1.7f);
            let _e854 = L_2;
            param_76 = _e854;
            let _e855 = (*leakHue);
            param_77 = _e855;
            let _e856 = leakColor_u0028_f1_u003b_f1_u003b((&param_76), (&param_77));
            param_78 = _e856;
            let _e857 = toLin22_u0028_vf3_u003b((&param_78));
            let _e858 = L_2;
            let _e861 = acc_1;
            acc_1 = (_e861 + ((_e857 * _e858) * 0.8f));
        } else {
            let _e863 = ty;
            if (_e863 == 2i) {
                let _e865 = Q_1;
                let _e866 = dir;
                sp = dot(_e865, _e866);
                let _e868 = Q_1;
                let _e869 = per;
                tp = dot(_e868, _e869);
                let _e871 = sp;
                z1_ = ((_e871 - 0.27f) / 0.085f);
                let _e874 = sp;
                z2_ = ((_e874 - 0.27f) / 0.34f);
                let _e877 = z1_;
                let _e879 = z1_;
                let _e882 = z2_;
                let _e884 = z2_;
                band = (exp((-(_e877) * _e879)) + (0.35f * exp((-(_e882) * _e884))));
                let _e889 = tp;
                let _e894 = sv;
                param_79 = ((vec2<f32>((_e889 * 3.2f), 0.5f) + vec2(31f)) + _e894);
                param_80 = 0.8f;
                param_81 = 31f;
                let _e896 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_79), (&param_80), (&param_81));
                v_2 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e896)));
                let _e900 = band;
                let _e901 = v_2;
                let _e903 = tp;
                let _e908 = (*leak);
                L_3 = ((((_e900 * _e901) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e903)))) * _e908) * 1.4f);
                let _e911 = (*leakHue);
                let _e912 = sp;
                let _e915 = L_3;
                param_82 = _e915;
                param_83 = (_e911 + (14f * _e912));
                let _e916 = leakColor_u0028_f1_u003b_f1_u003b((&param_82), (&param_83));
                param_84 = _e916;
                let _e917 = toLin22_u0028_vf3_u003b((&param_84));
                let _e918 = L_3;
                let _e921 = acc_1;
                acc_1 = (_e921 + ((_e917 * _e918) * 0.8f));
            } else {
                let _e923 = ty;
                if (_e923 == 3i) {
                    let _e926 = hx[0u];
                    let _e928 = dir[0u];
                    let _e933 = hx[1u];
                    let _e935 = dir[1u];
                    tt_1 = min((_e926 / max(abs(_e928), 0.001f)), (_e933 / max(abs(_e935), 0.001f)));
                    let _e940 = dir;
                    let _e941 = tt_1;
                    sc_2 = ((_e940 * _e941) * 1.05f);
                    let _e944 = dir;
                    ax = -(_e944);
                    let _e946 = Q_1;
                    let _e947 = sc_2;
                    r_2 = (_e946 - _e947);
                    let _e949 = r_2;
                    let _e950 = ax;
                    along_1 = dot(_e949, _e950);
                    let _e952 = r_2;
                    let _e954 = ax[1u];
                    let _e957 = ax[0u];
                    lat = dot(_e952, vec2<f32>(-(_e954), _e957));
                    let _e960 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e960, 0f)));
                    let _e964 = lat;
                    let _e966 = along_1;
                    let _e971 = sv;
                    param_85 = ((vec2<f32>((_e964 * 7f), (_e966 * 2f)) + vec2(41f)) + _e971);
                    param_86 = 0.8f;
                    param_87 = 33f;
                    let _e973 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_85), (&param_86), (&param_87));
                    n1_2 = _e973;
                    let _e974 = lat;
                    let _e975 = w_1;
                    zl = (_e974 / _e975);
                    let _e977 = zl;
                    let _e979 = zl;
                    let _e982 = along_1;
                    let _e988 = along_1;
                    let _e991 = n1_2;
                    let _e996 = (*leak);
                    L_4 = (((((exp((-(_e977) * _e979)) * exp((-(max(_e982, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e988)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e991)))) * _e996) * 2f);
                    let _e999 = (*leakHue);
                    let _e1000 = along_1;
                    let _e1003 = L_4;
                    param_88 = _e1003;
                    param_89 = (_e999 + (20f * _e1000));
                    let _e1004 = leakColor_u0028_f1_u003b_f1_u003b((&param_88), (&param_89));
                    param_90 = _e1004;
                    let _e1005 = toLin22_u0028_vf3_u003b((&param_90));
                    let _e1006 = L_4;
                    let _e1009 = acc_1;
                    acc_1 = (_e1009 + ((_e1005 * _e1006) * 0.8f));
                } else {
                    let _e1011 = ty;
                    if (_e1011 == 4i) {
                        let _e1013 = Q_1;
                        let _e1014 = dir;
                        let _e1016 = dir;
                        let _e1018 = hx;
                        sp_1 = (dot(_e1013, _e1014) / max(dot(abs(_e1016), _e1018), 0.001f));
                        let _e1022 = Q_1;
                        let _e1026 = sv;
                        param_91 = (((_e1022 * 1.7f) + vec2(3f)) + _e1026);
                        param_92 = 1f;
                        param_93 = 41f;
                        let _e1028 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_91), (&param_92), (&param_93));
                        n1_3 = _e1028;
                        let _e1029 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1029);
                        let _e1031 = sm;
                        let _e1032 = sm;
                        let _e1034 = n1_3;
                        let _e1039 = (*leak);
                        L_5 = ((((_e1031 * _e1032) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1034)))) * _e1039) * 1.15f);
                        let _e1042 = (*leakHue);
                        let _e1043 = sp_1;
                        let _e1046 = L_5;
                        param_94 = _e1046;
                        param_95 = (_e1042 + (22f * _e1043));
                        let _e1047 = leakColor_u0028_f1_u003b_f1_u003b((&param_94), (&param_95));
                        param_96 = _e1047;
                        let _e1048 = toLin22_u0028_vf3_u003b((&param_96));
                        let _e1049 = L_5;
                        let _e1052 = acc_1;
                        acc_1 = (_e1052 + ((_e1048 * _e1049) * 0.8f));
                    } else {
                        let _e1054 = ty;
                        if (_e1054 == 6i) {
                            let _e1056 = (*leakSeed);
                            s_2 = (_e1056 + 1f);
                            let _e1058 = s_2;
                            param_97 = _e1058;
                            param_98 = 1f;
                            let _e1059 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_97), (&param_98));
                            ns = (1i + i32(floor((_e1059 * 2.999f))));
                            i_5 = 0i;
                            loop {
                                let _e1064 = i_5;
                                if (_e1064 < 3i) {
                                    let _e1066 = i_5;
                                    let _e1067 = ns;
                                    if (_e1066 >= _e1067) {
                                        break;
                                    }
                                    let _e1069 = i_5;
                                    fi_1 = f32(_e1069);
                                    let _e1071 = fi_1;
                                    k_2 = (10f * _e1071);
                                    let _e1073 = a0_;
                                    let _e1074 = k_2;
                                    let _e1076 = s_2;
                                    param_99 = _e1076;
                                    param_100 = (2f + _e1074);
                                    let _e1077 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_99), (&param_100));
                                    let _e1081 = fi_1;
                                    let _e1082 = k_2;
                                    let _e1084 = s_2;
                                    param_101 = _e1084;
                                    param_102 = (3f + _e1082);
                                    let _e1085 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_101), (&param_102));
                                    ang_2 = ((_e1073 + ((_e1077 - 0.5f) * 5.4f)) + (_e1081 * (1.5f + (1.8f * _e1085))));
                                    let _e1090 = ang_2;
                                    let _e1092 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1090), -(sin(_e1092)));
                                    let _e1097 = hx[0u];
                                    let _e1099 = dr_1[0u];
                                    let _e1104 = hx[1u];
                                    let _e1106 = dr_1[1u];
                                    tt_2 = min((_e1097 / max(abs(_e1099), 0.001f)), (_e1104 / max(abs(_e1106), 0.001f)));
                                    let _e1111 = dr_1;
                                    let _e1112 = tt_2;
                                    let _e1114 = k_2;
                                    let _e1116 = s_2;
                                    param_103 = _e1116;
                                    param_104 = (4f + _e1114);
                                    let _e1117 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_103), (&param_104));
                                    sc_3 = ((_e1111 * _e1112) * mix(0.8f, 1.14f, _e1117));
                                    let _e1120 = k_2;
                                    let _e1122 = s_2;
                                    param_105 = _e1122;
                                    param_106 = (5f + _e1120);
                                    let _e1123 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_105), (&param_106));
                                    phi = (_e1123 * 6.2832f);
                                    let _e1125 = k_2;
                                    let _e1127 = s_2;
                                    param_107 = _e1127;
                                    param_108 = (6f + _e1125);
                                    let _e1128 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_107), (&param_108));
                                    st = _e1128;
                                    let _e1129 = phi;
                                    let _e1131 = phi;
                                    e1_ = vec2<f32>(cos(_e1129), sin(_e1131));
                                    let _e1135 = e1_[1u];
                                    let _e1138 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1135), _e1138);
                                    let _e1140 = k_2;
                                    let _e1142 = s_2;
                                    param_109 = _e1142;
                                    param_110 = (7f + _e1140);
                                    let _e1143 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_109), (&param_110));
                                    ra = mix(0.12f, 0.52f, _e1143);
                                    let _e1145 = ra;
                                    let _e1146 = k_2;
                                    let _e1148 = s_2;
                                    param_111 = _e1148;
                                    param_112 = (8f + _e1146);
                                    let _e1149 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_111), (&param_112));
                                    rb = (_e1145 * mix(0.22f, 1f, _e1149));
                                    let _e1152 = st;
                                    let _e1154 = st;
                                    if ((_e1152 > 0.34f) && (_e1154 < 0.67f)) {
                                        let _e1157 = k_2;
                                        let _e1159 = s_2;
                                        param_113 = _e1159;
                                        param_114 = (9f + _e1157);
                                        let _e1160 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_113), (&param_114));
                                        ra = mix(0.55f, 1.1f, _e1160);
                                        let _e1162 = k_2;
                                        let _e1164 = s_2;
                                        param_115 = _e1164;
                                        param_116 = (10f + _e1162);
                                        let _e1165 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_115), (&param_116));
                                        rb = mix(0.035f, 0.11f, _e1165);
                                    }
                                    let _e1167 = Q_1;
                                    let _e1168 = sc_3;
                                    q_3 = (_e1167 - _e1168);
                                    let _e1170 = q_3;
                                    let _e1171 = e1_;
                                    let _e1173 = ra;
                                    uu = (dot(_e1170, _e1171) / _e1173);
                                    let _e1175 = q_3;
                                    let _e1176 = e2_;
                                    let _e1178 = rb;
                                    vv = (dot(_e1175, _e1176) / _e1178);
                                    let _e1180 = uu;
                                    let _e1181 = uu;
                                    let _e1183 = vv;
                                    let _e1184 = vv;
                                    d2_ = ((_e1180 * _e1181) + (_e1183 * _e1184));
                                    let _e1187 = d2_;
                                    lobe = exp((-(pow(_e1187, 0.8f)) * 1.3f));
                                    let _e1192 = st;
                                    if (_e1192 >= 0.67f) {
                                        let _e1194 = k_2;
                                        let _e1196 = s_2;
                                        param_117 = _e1196;
                                        param_118 = (11f + _e1194);
                                        let _e1197 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_117), (&param_118));
                                        R = mix(0.22f, 0.42f, _e1197);
                                        let _e1199 = d2_;
                                        let _e1201 = ra;
                                        let _e1203 = R;
                                        zr = (((sqrt(_e1199) * _e1201) - _e1203) / 0.05f);
                                        let _e1206 = lobe;
                                        let _e1208 = zr;
                                        let _e1210 = zr;
                                        let _e1214 = d2_;
                                        lobe = ((0.8f * _e1206) + ((0.5f * exp((-(_e1208) * _e1210))) * exp((-(_e1214) * 0.25f))));
                                    }
                                    let _e1220 = uu;
                                    let _e1222 = vv;
                                    let _e1227 = fi_1;
                                    let _e1231 = sv;
                                    let _e1233 = fi_1;
                                    param_119 = (((vec2<f32>((_e1220 * 2.2f), (_e1222 * 3.4f)) + vec2(60f)) + vec2((_e1227 * 9f))) + _e1231);
                                    param_120 = 0.85f;
                                    param_121 = (61f + (_e1233 * 7f));
                                    let _e1236 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_119), (&param_120), (&param_121));
                                    n1_4 = _e1236;
                                    let _e1237 = k_2;
                                    let _e1239 = s_2;
                                    param_122 = _e1239;
                                    param_123 = (12f + _e1237);
                                    let _e1240 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_122), (&param_123));
                                    let _e1242 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1240) / (1f + (0.55f * _e1242)));
                                    let _e1246 = lobe;
                                    let _e1247 = n1_4;
                                    let _e1252 = amp;
                                    let _e1254 = (*leak);
                                    L_6 = ((((_e1246 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1247)))) * _e1252) * _e1254) * 1.7f);
                                    let _e1257 = (*leakHue);
                                    let _e1258 = k_2;
                                    let _e1260 = s_2;
                                    param_124 = _e1260;
                                    param_125 = (13f + _e1258);
                                    let _e1261 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_124), (&param_125));
                                    hue_1 = (_e1257 + ((_e1261 - 0.5f) * 80f));
                                    let _e1265 = L_6;
                                    param_126 = _e1265;
                                    let _e1266 = hue_1;
                                    param_127 = _e1266;
                                    let _e1267 = leakColor_u0028_f1_u003b_f1_u003b((&param_126), (&param_127));
                                    param_128 = _e1267;
                                    let _e1268 = toLin22_u0028_vf3_u003b((&param_128));
                                    let _e1269 = L_6;
                                    let _e1272 = acc_1;
                                    acc_1 = (_e1272 + ((_e1268 * _e1269) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1274 = i_5;
                                    i_5 = (_e1274 + 1i);
                                }
                            }
                        } else {
                            let _e1277 = hx[0u];
                            let _e1279 = Q_1[0u];
                            let _e1283 = hx[1u];
                            let _e1285 = Q_1[1u];
                            e_2 = min((_e1277 - abs(_e1279)), (_e1283 - abs(_e1285)));
                            let _e1290 = Q_1[1u];
                            let _e1292 = Q_1[0u];
                            an = atan2(_e1290, _e1292);
                            let _e1294 = Q_1;
                            let _e1295 = Q_1;
                            ud = (_e1294 / vec2(max(length(_e1295), 0.001f)));
                            let _e1300 = ud;
                            let _e1302 = e_2;
                            let _e1304 = e_2;
                            let _e1311 = sv;
                            param_129 = ((((_e1300 * 2.4f) + vec2<f32>((_e1302 * 4f), (-(_e1304) * 2.6f))) + vec2(17f)) + _e1311);
                            param_130 = 0.8f;
                            param_131 = 51f;
                            let _e1313 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_129), (&param_130), (&param_131));
                            n1_5 = _e1313;
                            let _e1314 = Q_1;
                            let _e1318 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1314 + vec2(0.0001f))), _e1318), -1f, 1f)));
                            let _e1323 = e_2;
                            let _e1328 = n1_5;
                            let _e1333 = side;
                            let _e1335 = (*leak);
                            L_7 = ((((exp((-(max(_e1323, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1328)))) * _e1333) * _e1335) * 1.15f);
                            let _e1338 = (*leakHue);
                            let _e1339 = an;
                            let _e1343 = L_7;
                            param_132 = _e1343;
                            param_133 = (_e1338 + (30f * sin(_e1339)));
                            let _e1344 = leakColor_u0028_f1_u003b_f1_u003b((&param_132), (&param_133));
                            param_134 = _e1344;
                            let _e1345 = toLin22_u0028_vf3_u003b((&param_134));
                            let _e1346 = L_7;
                            let _e1349 = acc_1;
                            acc_1 = (_e1349 + ((_e1345 * _e1346) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1351 = acc_1;
    return _e1351;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_135: vec2<f32>;
    var param_136: vec2<f32>;
    var param_137: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;
    var param_141: f32;

    let _e501 = (*fuvDown_1);
    param_135 = _e501;
    let _e502 = (*outSize_1);
    param_136 = _e502;
    let _e505 = unnamed_1.B_P[29i];
    param_137 = _e505;
    let _e508 = unnamed_1.B_P[32i];
    param_138 = _e508;
    let _e511 = unnamed_1.B_P[33i];
    param_139 = _e511;
    let _e514 = unnamed_1.B_P[31i];
    param_140 = _e514;
    let _e517 = unnamed_1.B_P[30i];
    param_141 = _e517;
    let _e518 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140), (&param_141));
    return _e518;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e498 = (*fuv_1);
    fr = (length((_e498 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e502 = fr;
    let _e505 = unnamed_1.B_P[18i];
    fo = exp(-(pow((_e502 / (0.35f + (0.65f * _e505))), 2f)));
    let _e512 = (*lin);
    fl = pow(max(_e512, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e515 = (*lin);
    let _e518 = unnamed_1.B_P[17i];
    let _e520 = fo;
    let _e525 = fl;
    let _e528 = unnamed_1.B_P[17i];
    let _e530 = fo;
    o_1 = ((_e515 * (1f - ((0.8f * _e518) * (1f - _e520)))) + (_e525 * ((2.3f * _e528) * _e530)));
    let _e534 = (*lin);
    let _e535 = o_1;
    let _e538 = unnamed_1.B_P[19i];
    return mix(_e534, _e535, vec3(_e538));
}

fn lyLum_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> f32 {
    let _e493 = (*c_10);
    return dot(_e493, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_142: vec3<f32>;
    var n: f32;
    var x_5: f32;

    let _e497 = (*c_11);
    param_142 = _e497;
    let _e498 = lyLum_u0028_vf3_u003b((&param_142));
    l_3 = _e498;
    let _e500 = (*c_11)[0u];
    let _e502 = (*c_11)[1u];
    let _e504 = (*c_11)[2u];
    n = min(_e500, min(_e502, _e504));
    let _e508 = (*c_11)[0u];
    let _e510 = (*c_11)[1u];
    let _e512 = (*c_11)[2u];
    x_5 = max(_e508, max(_e510, _e512));
    let _e515 = n;
    if (_e515 < 0f) {
        let _e517 = l_3;
        let _e518 = (*c_11);
        let _e519 = l_3;
        let _e522 = l_3;
        let _e524 = l_3;
        let _e525 = n;
        (*c_11) = (vec3(_e517) + (((_e518 - vec3(_e519)) * _e522) / vec3(max((_e524 - _e525), 0.00001f))));
    }
    let _e532 = x_5;
    if (_e532 > 1f) {
        let _e534 = l_3;
        let _e535 = (*c_11);
        let _e536 = l_3;
        let _e539 = l_3;
        let _e542 = x_5;
        let _e543 = l_3;
        (*c_11) = (vec3(_e534) + (((_e535 - vec3(_e536)) * (1f - _e539)) / vec3(max((_e542 - _e543), 0.00001f))));
    }
    let _e550 = (*c_11);
    return _e550;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_12: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_143: vec3<f32>;
    var param_144: vec3<f32>;

    let _e496 = (*c_12);
    let _e497 = (*l_4);
    let _e498 = (*c_12);
    param_143 = _e498;
    let _e499 = lyLum_u0028_vf3_u003b((&param_143));
    param_144 = (_e496 + vec3((_e497 - _e499)));
    let _e503 = lyClip_u0028_vf3_u003b((&param_144));
    return _e503;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_145: vec3<f32>;
    var param_146: vec3<f32>;
    var param_147: f32;
    var param_148: vec3<f32>;
    var param_149: vec3<f32>;
    var param_150: f32;

    let _e502 = (*m_2);
    if (_e502 == 1i) {
        let _e504 = (*B);
        let _e505 = (*S);
        return (_e504 * _e505);
    }
    let _e507 = (*m_2);
    if (_e507 == 2i) {
        let _e509 = (*B);
        let _e512 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e509) * (vec3(1f) - _e512)));
    }
    let _e518 = (*m_2);
    if (_e518 == 3i) {
        let _e520 = (*B);
        let _e522 = (*S);
        let _e524 = (*B);
        let _e528 = (*S);
        let _e534 = (*B);
        return mix(((_e520 * 2f) * _e522), (vec3(1f) - (((vec3(1f) - _e524) * 2f) * (vec3(1f) - _e528))), step(vec3(0.5f), _e534));
    }
    let _e538 = (*m_2);
    if (_e538 == 4i) {
        let _e540 = (*B);
        let _e544 = (*B);
        let _e548 = (*B);
        let _e550 = (*B);
        let _e553 = (*B);
        D = mix((((((_e540 * 16f) - vec3(12f)) * _e544) + vec3(4f)) * _e548), sqrt(max(_e550, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e553));
        let _e557 = (*B);
        let _e558 = (*S);
        let _e562 = (*B);
        let _e564 = (*B);
        let _e569 = (*B);
        let _e570 = (*S);
        let _e574 = D;
        let _e575 = (*B);
        let _e579 = (*S);
        return mix((_e557 - (((vec3(1f) - (_e558 * 2f)) * _e562) * (vec3(1f) - _e564))), (_e569 + (((_e570 * 2f) - vec3(1f)) * (_e574 - _e575))), step(vec3(0.5f), _e579));
    }
    let _e583 = (*m_2);
    if (_e583 == 5i) {
        let _e585 = (*B);
        let _e587 = (*S);
        let _e589 = (*B);
        let _e593 = (*S);
        let _e599 = (*S);
        return mix(((_e585 * 2f) * _e587), (vec3(1f) - (((vec3(1f) - _e589) * 2f) * (vec3(1f) - _e593))), step(vec3(0.5f), _e599));
    }
    let _e603 = (*m_2);
    if (_e603 == 6i) {
        let _e605 = (*B);
        let _e606 = (*S);
        return min(_e605, _e606);
    }
    let _e608 = (*m_2);
    if (_e608 == 7i) {
        let _e610 = (*B);
        let _e611 = (*S);
        return max(_e610, _e611);
    }
    let _e613 = (*m_2);
    if (_e613 == 8i) {
        let _e615 = (*B);
        let _e616 = (*S);
        return min((_e615 / max((vec3(1f) - _e616), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e622 = (*m_2);
    if (_e622 == 9i) {
        let _e624 = (*B);
        let _e627 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e624) / max(_e627, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e633 = (*m_2);
    if (_e633 == 10i) {
        let _e635 = (*B);
        let _e636 = (*S);
        return abs((_e635 - _e636));
    }
    let _e639 = (*m_2);
    if (_e639 == 11i) {
        let _e641 = (*B);
        let _e642 = (*S);
        let _e644 = (*B);
        let _e646 = (*S);
        return ((_e641 + _e642) - ((_e644 * 2f) * _e646));
    }
    let _e649 = (*m_2);
    if (_e649 == 12i) {
        let _e651 = (*B);
        let _e652 = (*S);
        return min((_e651 + _e652), vec3<f32>(1f, 1f, 1f));
    }
    let _e655 = (*m_2);
    if (_e655 == 13i) {
        let _e657 = (*B);
        param_145 = _e657;
        let _e658 = lyLum_u0028_vf3_u003b((&param_145));
        let _e659 = (*S);
        param_146 = _e659;
        param_147 = _e658;
        let _e660 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_146), (&param_147));
        return _e660;
    }
    let _e661 = (*m_2);
    if (_e661 == 14i) {
        let _e663 = (*S);
        param_148 = _e663;
        let _e664 = lyLum_u0028_vf3_u003b((&param_148));
        let _e665 = (*B);
        param_149 = _e665;
        param_150 = _e664;
        let _e666 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_149), (&param_150));
        return _e666;
    }
    let _e667 = (*S);
    return _e667;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_6: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e495 = (*i_6);
    if (_e495 == 0i) {
        let _e497 = (*uv_6);
        let _e498 = (*lod_6);
        let _e499 = textureSampleLevel(T_ly0_, sDust, _e497, _e498);
        return _e499;
    }
    let _e500 = (*i_6);
    if (_e500 == 1i) {
        let _e502 = (*uv_6);
        let _e503 = (*lod_6);
        let _e504 = textureSampleLevel(T_ly1_, sDust, _e502, _e503);
        return _e504;
    }
    let _e505 = (*i_6);
    if (_e505 == 2i) {
        let _e507 = (*uv_6);
        let _e508 = (*lod_6);
        let _e509 = textureSampleLevel(T_ly2_, sDust, _e507, _e508);
        return _e509;
    }
    let _e510 = (*uv_6);
    let _e511 = (*lod_6);
    let _e512 = textureSampleLevel(T_ly3_, sDust, _e510, _e511);
    return _e512;
}

fn l2s1_u0028_f1_u003b(v_3: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e494 = (*v_3);
    if (_e494 <= 0.0031308f) {
        let _e496 = (*v_3);
        local_3 = (_e496 * 12.92f);
    } else {
        let _e498 = (*v_3);
        local_3 = ((1.055f * pow(_e498, 0.41666666f)) - 0.055f);
    }
    let _e502 = local_3;
    return _e502;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_151: f32;
    var param_152: f32;
    var param_153: f32;

    let _e497 = (*v_4)[0u];
    param_151 = max(_e497, 0f);
    let _e499 = l2s1_u0028_f1_u003b((&param_151));
    let _e501 = (*v_4)[1u];
    param_152 = max(_e501, 0f);
    let _e503 = l2s1_u0028_f1_u003b((&param_152));
    let _e505 = (*v_4)[2u];
    param_153 = max(_e505, 0f);
    let _e507 = l2s1_u0028_f1_u003b((&param_153));
    return vec3<f32>(_e499, _e503, _e507);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e495 = (*r_3);
    (*r_3) = clamp(_e495, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e497 = (*r_3);
    l_5 = dot(_e497, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e499 = l_5;
    let _e501 = (*r_3);
    let _e502 = l_5;
    let _e505 = (*k_3);
    return clamp((vec3(_e499) + ((_e501 - vec3(_e502)) * _e505)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e496 = (*y_4);
    l_6 = log2((max(_e496, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e501 = l_6;
    let _e502 = (*contrast);
    y2_ = (exp2((_e501 * _e502)) * 0.18f);
    let _e506 = y2_;
    return (max((_e506 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_3: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e494 = (*e_3);
    let _e495 = (*k_4);
    let _e496 = (*e_3);
    return (_e494 / (vec3(1f) + (_e496 * _e495)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_5: ptr<function, f32>) -> vec3<f32> {
    let _e494 = (*y_5);
    let _e495 = (*k_5);
    let _e496 = (*y_5);
    return (_e494 / (vec3(1f) - (clamp(_e496, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e495)));
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_6: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e494 = (*a_6);
    let _e495 = (*b_4);
    return (_e494 <= _e495);
}

fn s2l_u0028_vf3_u003b(c_13: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: vec3<f32>;
    var param_156: vec3<f32>;
    var param_157: vec3<f32>;
    var param_158: vec3<bool>;

    let _e500 = (*c_13);
    lo = (_e500 / vec3(12.92f));
    let _e503 = (*c_13);
    hi = pow(((max(_e503, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e510 = (*c_13);
    param_154 = _e510;
    param_155 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e511 = c_le_u0028_vf3_u003b_vf3_u003b((&param_154), (&param_155));
    let _e512 = hi;
    param_156 = _e512;
    let _e513 = lo;
    param_157 = _e513;
    param_158 = _e511;
    let _e514 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_156), (&param_157), (&param_158));
    return _e514;
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_14: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_2: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
    var B_1: vec3<f32>;
    var param_159: vec3<f32>;
    var T: vec3<f32>;
    var param_160: vec3<f32>;
    var k_6: f32;
    var E: vec3<f32>;
    var param_161: vec3<f32>;
    var param_162: f32;
    var param_163: vec3<f32>;
    var param_164: f32;
    var r_4: vec3<f32>;
    var param_165: vec3<f32>;
    var param_166: f32;
    var param_167: vec3<f32>;
    var param_168: f32;
    var param_169: vec3<f32>;
    var param_170: f32;
    var k_7: f32;
    var sky: vec3<f32>;
    var Ti: vec3<f32>;
    var param_171: vec3<f32>;
    var param_172: f32;
    var inside: vec3<f32>;
    var param_173: vec3<f32>;
    var param_174: f32;
    var outside: vec3<f32>;
    var param_175: vec3<f32>;
    var param_176: f32;
    var E_1: vec3<f32>;
    var param_177: vec3<f32>;
    var param_178: f32;
    var param_179: vec3<f32>;
    var param_180: f32;
    var param_181: vec3<f32>;
    var param_182: f32;
    var param_183: vec3<f32>;
    var param_184: f32;
    var param_185: vec3<f32>;
    var param_186: f32;
    var H: vec3<f32>;
    var param_187: vec3<f32>;
    var param_188: f32;
    var param_189: vec3<f32>;
    var param_190: f32;
    var b2_: vec3<f32>;
    var param_191: vec3<f32>;
    var t2_: vec3<f32>;
    var param_192: vec3<f32>;
    var param_193: vec3<f32>;
    var param_194: vec3<f32>;

    let _e548 = (*c_14);
    param_159 = clamp(_e548, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e550 = s2l_u0028_vf3_u003b((&param_159));
    B_1 = _e550;
    let _e551 = (*S_1);
    param_160 = clamp(_e551, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e553 = s2l_u0028_vf3_u003b((&param_160));
    T = _e553;
    let _e554 = (*mode);
    let _e556 = (*mode);
    if ((_e554 == 15i) || (_e556 == 16i)) {
        let _e559 = (*mode);
        k_6 = select(0.55f, 0.82f, (_e559 == 15i));
        let _e562 = B_1;
        param_161 = _e562;
        let _e563 = k_6;
        param_162 = _e563;
        let _e564 = deExpand_u0028_vf3_u003b_f1_u003b((&param_161), (&param_162));
        let _e566 = (*Dp)[2u];
        let _e569 = T;
        param_163 = _e569;
        let _e570 = k_6;
        param_164 = _e570;
        let _e571 = deExpand_u0028_vf3_u003b_f1_u003b((&param_163), (&param_164));
        let _e573 = (*Dp)[1u];
        let _e576 = (*w_2);
        E = ((_e564 * exp2(_e566)) + ((_e571 * exp2(_e573)) * _e576));
        let _e579 = E;
        param_165 = _e579;
        let _e580 = k_6;
        param_166 = _e580;
        let _e581 = deCompress_u0028_vf3_u003b_f1_u003b((&param_165), (&param_166));
        let _e582 = (*mode);
        param_167 = _e581;
        param_168 = select(1.2544f, 1.12f, (_e582 == 15i));
        let _e585 = dePrint_u0028_vf3_u003b_f1_u003b((&param_167), (&param_168));
        r_4 = _e585;
        let _e586 = (*mode);
        let _e589 = r_4;
        param_169 = _e589;
        param_170 = select(1.232f, 1.12f, (_e586 == 15i));
        let _e590 = deSat_u0028_vf3_u003b_f1_u003b((&param_169), (&param_170));
        r_4 = _e590;
    } else {
        let _e591 = (*mode);
        if (_e591 == 22i) {
            k_7 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e593 = T;
            param_171 = _e593;
            let _e594 = k_7;
            param_172 = _e594;
            let _e595 = deExpand_u0028_vf3_u003b_f1_u003b((&param_171), (&param_172));
            let _e596 = (*w_2);
            Ti = (_e595 * _e596);
            let _e598 = B_1;
            param_173 = _e598;
            let _e599 = k_7;
            param_174 = _e599;
            let _e600 = deExpand_u0028_vf3_u003b_f1_u003b((&param_173), (&param_174));
            let _e602 = (*Dp)[2u];
            let _e606 = Ti;
            let _e608 = (*Dp)[1u];
            inside = ((_e600 * exp2((-2f + _e602))) + (_e606 * exp2((-0.25f + _e608))));
            let _e613 = sky;
            param_175 = _e613;
            let _e614 = k_7;
            param_176 = _e614;
            let _e615 = deExpand_u0028_vf3_u003b_f1_u003b((&param_175), (&param_176));
            let _e616 = Ti;
            let _e618 = (*Dp)[1u];
            outside = (_e615 + (_e616 * exp2((-2.5f + _e618))));
            let _e623 = outside;
            let _e624 = inside;
            let _e625 = (*pm);
            E_1 = mix(_e623, _e624, vec3(clamp(_e625, 0f, 1f)));
            let _e629 = E_1;
            param_177 = _e629;
            let _e630 = k_7;
            param_178 = _e630;
            let _e631 = deCompress_u0028_vf3_u003b_f1_u003b((&param_177), (&param_178));
            param_179 = _e631;
            param_180 = 1.15f;
            let _e632 = dePrint_u0028_vf3_u003b_f1_u003b((&param_179), (&param_180));
            param_181 = _e632;
            param_182 = 1.1f;
            let _e633 = deSat_u0028_vf3_u003b_f1_u003b((&param_181), (&param_182));
            r_4 = _e633;
        } else {
            let _e634 = (*mode);
            if (_e634 == 17i) {
                let _e636 = B_1;
                let _e637 = T;
                let _e639 = (*Dp)[1u];
                let _e646 = (*w_2);
                r_4 = (_e636 * (vec3(1f) + ((clamp((_e637 * exp2((_e639 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e646)));
                let _e651 = r_4;
                param_183 = clamp(_e651, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_184 = 1.064f;
                let _e653 = dePrint_u0028_vf3_u003b_f1_u003b((&param_183), (&param_184));
                param_185 = _e653;
                param_186 = 1.12f;
                let _e654 = deSat_u0028_vf3_u003b_f1_u003b((&param_185), (&param_186));
                r_4 = _e654;
            } else {
                let _e655 = (*mode);
                if (_e655 == 18i) {
                    let _e657 = B_1;
                    let _e659 = T;
                    let _e661 = B_1;
                    let _e662 = T;
                    H = (((_e657 * 2f) * _e659) / max((_e661 + _e662), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e666 = B_1;
                    let _e667 = H;
                    let _e668 = (*w_2);
                    param_187 = mix(_e666, _e667, vec3(_e668));
                    param_188 = 1.12f;
                    let _e671 = dePrint_u0028_vf3_u003b_f1_u003b((&param_187), (&param_188));
                    param_189 = _e671;
                    param_190 = 1.12f;
                    let _e672 = deSat_u0028_vf3_u003b_f1_u003b((&param_189), (&param_190));
                    r_4 = _e672;
                } else {
                    let _e673 = (*c_14);
                    param_191 = _e673;
                    let _e674 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e676 = (*Dp)[2u];
                    b2_ = (_e674 * exp2(_e676));
                    let _e679 = (*S_1);
                    param_192 = clamp(_e679, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e681 = toLin22_u0028_vf3_u003b((&param_192));
                    let _e683 = (*Dp)[1u];
                    t2_ = (_e681 * exp2(_e683));
                    let _e686 = (*mode);
                    if (_e686 == 19i) {
                        let _e688 = b2_;
                        let _e689 = b2_;
                        let _e690 = t2_;
                        let _e693 = (*w_2);
                        r_4 = mix(_e688, ((_e689 + _e690) * 0.5f), vec3(_e693));
                    } else {
                        let _e696 = (*mode);
                        if (_e696 == 20i) {
                            let _e698 = b2_;
                            let _e699 = b2_;
                            let _e700 = t2_;
                            let _e702 = (*w_2);
                            r_4 = mix(_e698, max(_e699, _e700), vec3(_e702));
                        } else {
                            let _e705 = b2_;
                            let _e706 = b2_;
                            let _e707 = t2_;
                            let _e709 = (*w_2);
                            r_4 = mix(_e705, min(_e706, _e707), vec3(_e709));
                        }
                    }
                    let _e712 = r_4;
                    param_193 = _e712;
                    let _e713 = toSrgb22_u0028_vf3_u003b((&param_193));
                    return _e713;
                }
            }
        }
    }
    let _e714 = r_4;
    param_194 = _e714;
    let _e715 = l2s_u0028_vf3_u003b((&param_194));
    return _e715;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_7: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e495 = (*i_7);
    if (_e495 == 0i) {
        let _e497 = (*uv_7);
        let _e498 = (*lod_7);
        let _e499 = textureSampleLevel(T_ly0_, sLin, _e497, _e498);
        return _e499;
    }
    let _e500 = (*i_7);
    if (_e500 == 1i) {
        let _e502 = (*uv_7);
        let _e503 = (*lod_7);
        let _e504 = textureSampleLevel(T_ly1_, sLin, _e502, _e503);
        return _e504;
    }
    let _e505 = (*i_7);
    if (_e505 == 2i) {
        let _e507 = (*uv_7);
        let _e508 = (*lod_7);
        let _e509 = textureSampleLevel(T_ly2_, sLin, _e507, _e508);
        return _e509;
    }
    let _e510 = (*uv_7);
    let _e511 = (*lod_7);
    let _e512 = textureSampleLevel(T_ly3_, sLin, _e510, _e511);
    return _e512;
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
    var param_195: i32;
    var param_196: vec2<f32>;
    var param_197: f32;
    var e_4: f32;
    var cov: f32;
    var param_198: i32;
    var param_199: vec3<f32>;
    var param_200: vec3<f32>;
    var param_201: f32;
    var param_202: vec4<f32>;
    var param_203: f32;
    var L_8: vec3<f32>;
    var param_204: vec2<f32>;
    var param_205: vec2<f32>;
    var param_206: f32;
    var param_207: f32;
    var param_208: f32;
    var param_209: f32;
    var param_210: f32;
    var param_211: vec3<f32>;
    var param_212: i32;
    var param_213: vec2<f32>;
    var param_214: f32;
    var D_1: vec4<f32>;
    var param_215: i32;
    var param_216: vec2<f32>;
    var param_217: f32;
    var amt: f32;
    var w1_2: f32;
    var w2_: f32;
    var lt: f32;
    var dk: f32;
    var param_218: i32;
    var param_219: vec3<f32>;
    var param_220: vec3<f32>;
    var param_221: i32;
    var param_222: vec3<f32>;
    var param_223: vec3<f32>;

    let _e559 = (*fuvDown_2)[0u];
    let _e561 = (*fuvDown_2)[1u];
    fuv_2 = vec2<f32>(_e559, (1f - _e561));
    let _e567 = unnamed_2.B_LY[0i][0u];
    nl = i32((_e567 + 0.5f));
    i_8 = 0i;
    loop {
        let _e570 = i_8;
        if (_e570 < 4i) {
            let _e572 = i_8;
            let _e573 = nl;
            if (_e572 >= _e573) {
                break;
            }
            let _e575 = i_8;
            let _e579 = unnamed_2.B_LY[(1i + _e575)];
            A = _e579;
            let _e581 = A[3u];
            let _e584 = (*stage);
            if (i32((_e581 + 0.5f)) != _e584) {
                continue;
            }
            let _e587 = A[0u];
            kind = i32((_e587 + 0.5f));
            let _e591 = A[2u];
            mode_1 = i32((_e591 + 0.5f));
            let _e595 = A[1u];
            op = _e595;
            let _e596 = i_8;
            let _e600 = unnamed_2.B_LY[(5i + _e596)];
            Bp = _e600;
            let _e601 = i_8;
            let _e605 = unnamed_2.B_LY[(9i + _e601)];
            Cp = _e605;
            let _e606 = i_8;
            let _e610 = unnamed_2.B_LY[(13i + _e606)];
            Dp_1 = _e610;
            let _e611 = (*c_15);
            Bc = clamp(_e611, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e613 = kind;
            if (_e613 == 0i) {
                let _e615 = Cp;
                sz = _e615.zw;
                let _e617 = fuv_2;
                let _e620 = (*outSize_2);
                let _e622 = Bp;
                let _e624 = (*outSize_2);
                q_4 = (((_e617 - vec2(0.5f)) * _e620) - (_e622.zw * _e624));
                let _e628 = Bp[1u];
                cs = cos(_e628);
                let _e631 = Bp[1u];
                sn = sin(_e631);
                let _e633 = cs;
                let _e635 = q_4[0u];
                let _e637 = sn;
                let _e639 = q_4[1u];
                let _e642 = sn;
                let _e645 = q_4[0u];
                let _e647 = cs;
                let _e649 = q_4[1u];
                q_4 = vec2<f32>(((_e633 * _e635) + (_e637 * _e639)), ((-(_e642) * _e645) + (_e647 * _e649)));
                let _e654 = (*outSize_2)[0u];
                let _e656 = sz[0u];
                let _e659 = (*outSize_2)[1u];
                let _e661 = sz[1u];
                let _e665 = Bp[0u];
                s0_ = (max((_e654 / _e656), (_e659 / _e661)) * _e665);
                let _e667 = q_4;
                let _e668 = s0_;
                let _e671 = Cp;
                let _e674 = sz;
                lp = (((_e667 / vec2(_e668)) * _e671.xy) + (_e674 * 0.5f));
                let _e677 = s0_;
                lod_8 = clamp(log2(max((1f / _e677), 1f)), 0f, 12f);
                let _e682 = lp;
                let _e683 = sz;
                tuv = clamp((_e682 / _e683), vec2(0f), vec2(1f));
                let _e689 = tuv[0u];
                let _e691 = tuv[1u];
                let _e694 = i_8;
                param_195 = _e694;
                param_196 = vec2<f32>(_e689, (1f - _e691));
                let _e695 = lod_8;
                param_197 = _e695;
                let _e696 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                T_1 = _e696;
                let _e698 = lp[0u];
                let _e700 = sz[0u];
                let _e702 = lp[0u];
                let _e706 = lp[1u];
                let _e708 = sz[1u];
                let _e710 = lp[1u];
                e_4 = min(min(_e698, (_e700 - _e702)), min(_e706, (_e708 - _e710)));
                let _e714 = e_4;
                let _e715 = s0_;
                cov = clamp(((_e714 * _e715) + 0.5f), 0f, 1f);
                let _e719 = T_1;
                S_2 = _e719.xyz;
                let _e722 = Dp_1[0u];
                if (_e722 > 0.5f) {
                    let _e724 = S_2;
                    S_2 = vec3(dot(_e724, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e727 = cov;
                let _e729 = T_1[3u];
                a_7 = (_e727 * _e729);
                let _e731 = mode_1;
                if (_e731 >= 15i) {
                    let _e733 = a_7;
                    let _e734 = op;
                    let _e737 = mode_1;
                    param_198 = _e737;
                    let _e738 = (*c_15);
                    param_199 = _e738;
                    let _e739 = S_2;
                    param_200 = _e739;
                    param_201 = clamp((_e733 * _e734), 0f, 1f);
                    let _e740 = Dp_1;
                    param_202 = _e740;
                    let _e741 = (*pm_1);
                    param_203 = _e741;
                    let _e742 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
                    (*c_15) = _e742;
                    continue;
                }
            } else {
                let _e743 = kind;
                if (_e743 == 1i) {
                    let _e745 = (*fuvDown_2);
                    param_204 = _e745;
                    let _e746 = (*outSize_2);
                    param_205 = _e746;
                    let _e748 = Cp[0u];
                    param_206 = _e748;
                    let _e750 = Bp[1u];
                    param_207 = _e750;
                    let _e752 = Bp[3u];
                    param_208 = _e752;
                    let _e754 = Bp[2u];
                    param_209 = _e754;
                    let _e756 = Bp[0u];
                    param_210 = _e756;
                    let _e757 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210));
                    L_8 = _e757;
                    let _e758 = L_8;
                    param_211 = _e758;
                    let _e759 = toSrgb22_u0028_vf3_u003b((&param_211));
                    S_2 = clamp(_e759, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e762 = S_2[0u];
                    let _e764 = S_2[1u];
                    let _e766 = S_2[2u];
                    a_7 = clamp((max(_e762, max(_e764, _e766)) * 2.5f), 0f, 1f);
                } else {
                    let _e771 = kind;
                    if (_e771 == 3i) {
                        let _e773 = (*fuvDown_2);
                        let _e774 = Bp;
                        let _e777 = Bp;
                        let _e780 = i_8;
                        param_212 = _e780;
                        param_213 = ((_e773 - _e774.xy) * _e777.zw);
                        param_214 = 0f;
                        let _e781 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        S_2 = _e781.xyz;
                        a_7 = 1f;
                        let _e783 = mode_1;
                        if (_e783 == 0i) {
                            let _e785 = (*c_15);
                            let _e786 = S_2;
                            let _e787 = op;
                            (*c_15) = mix(_e785, _e786, vec3(clamp(_e787, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e791 = fuv_2;
                        let _e792 = (*outSize_2);
                        let _e795 = (*outSize_2)[0u];
                        let _e797 = (*outSize_2)[1u];
                        let _e801 = i_8;
                        param_215 = _e801;
                        param_216 = ((_e791 * _e792) / vec2(max(_e795, _e797)));
                        let _e802 = (*dustLod);
                        param_217 = _e802;
                        let _e803 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_215), (&param_216), (&param_217));
                        D_1 = _e803;
                        let _e805 = Bp[0u];
                        amt = _e805;
                        let _e806 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e806);
                        let _e808 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e808);
                        let _e811 = D_1[0u];
                        let _e812 = w1_2;
                        let _e815 = D_1[1u];
                        let _e816 = w2_;
                        lt = clamp(((_e811 * _e812) + (_e815 * _e816)), 0f, 1f);
                        let _e821 = D_1[2u];
                        let _e822 = w1_2;
                        let _e825 = D_1[3u];
                        let _e826 = w2_;
                        dk = clamp(((_e821 * _e822) + (_e825 * _e826)), 0f, 1f);
                        let _e830 = (*c_15);
                        let _e831 = mode_1;
                        param_218 = _e831;
                        let _e832 = Bc;
                        param_219 = _e832;
                        param_220 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e833 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_218), (&param_219), (&param_220));
                        let _e834 = lt;
                        let _e835 = amt;
                        let _e839 = op;
                        (*c_15) = mix(_e830, _e833, vec3(clamp(((_e834 * (0.3f + (0.55f * _e835))) * _e839), 0f, 1f)));
                        let _e844 = dk;
                        let _e845 = amt;
                        let _e849 = op;
                        let _e852 = (*c_15);
                        (*c_15) = (_e852 * (1f - ((_e844 * (0.3f + (0.45f * _e845))) * _e849)));
                        continue;
                    }
                }
            }
            let _e854 = (*c_15);
            let _e855 = S_2;
            let _e857 = mode_1;
            param_221 = _e857;
            let _e858 = Bc;
            param_222 = _e858;
            param_223 = clamp(_e855, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e859 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_221), (&param_222), (&param_223));
            let _e860 = a_7;
            let _e861 = op;
            (*c_15) = mix(_e854, _e859, vec3(clamp((_e860 * _e861), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e866 = i_8;
            i_8 = (_e866 + 1i);
        }
    }
    let _e868 = (*c_15);
    return _e868;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e495 = (*v_5)[0u];
    let _e497 = (*v_5)[1u];
    let _e499 = (*v_5)[2u];
    m_3 = max(_e495, max(_e497, _e499));
    let _e502 = m_3;
    if (_e502 <= 1f) {
        let _e504 = (*v_5);
        return _e504;
    }
    let _e505 = (*v_5);
    let _e506 = m_3;
    let _e509 = m_3;
    let _e518 = unnamed_1.B_P[61i];
    return mix((_e505 / vec3(_e506)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e509 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e518)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e502 = unnamed_1.B_P[61i];
    spec = _e502;
    let _e503 = spec;
    if (_e503 <= 0f) {
        let _e505 = (*v_6);
        return _e505;
    }
    let _e507 = (*v_6)[0u];
    let _e509 = (*v_6)[1u];
    let _e511 = (*v_6)[2u];
    m_4 = max(_e507, max(_e509, _e511));
    let _e514 = m_4;
    let _e517 = (*v_6)[0u];
    let _e519 = (*v_6)[2u];
    let _e521 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e514) * smoothstep(0.02f, 0.28f, ((_e517 - _e519) / max(_e521, 0.0001f))));
    let _e526 = w_3;
    if (_e526 <= 0f) {
        let _e528 = (*v_6);
        return _e528;
    }
    let _e529 = spec;
    let _e531 = w_3;
    a_8 = ((2.62f * _e529) * _e531);
    let _e533 = a_8;
    cs_1 = cos(_e533);
    let _e535 = a_8;
    sn_1 = sin(_e535);
    let _e537 = (*v_6);
    let _e538 = cs_1;
    let _e540 = (*v_6);
    let _e542 = sn_1;
    let _e545 = (*v_6);
    let _e548 = cs_1;
    r_5 = (((_e537 * _e538) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e540) * _e542)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e545)) * (1f - _e548)));
    let _e552 = r_5;
    return max(_e552, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_9: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_3: vec3<f32>;
    var param_224: vec3<f32>;
    var param_225: vec3<f32>;

    let _e498 = textureDimensions(T_dz, 0i);
    let _e503 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e498).x)), f32(bitcast<u32>(vec2<i32>(_e503).y))));
    let _e511 = (*p_5);
    let _e512 = px;
    let _e514 = (_e511 + (_e512 * vec2<f32>(1f, 1f)));
    let _e515 = (*i_9);
    let _e519 = vec3<f32>(_e514.x, _e514.y, f32(_e515));
    let _e525 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e519.x, _e519.y), i32(_e519.z), 0f);
    let _e527 = (*p_5);
    let _e528 = px;
    let _e530 = (_e527 + (_e528 * vec2<f32>(-1f, 1f)));
    let _e531 = (*i_9);
    let _e535 = vec3<f32>(_e530.x, _e530.y, f32(_e531));
    let _e541 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e535.x, _e535.y), i32(_e535.z), 0f);
    let _e544 = (*p_5);
    let _e545 = px;
    let _e547 = (_e544 + (_e545 * vec2<f32>(1f, -1f)));
    let _e548 = (*i_9);
    let _e552 = vec3<f32>(_e547.x, _e547.y, f32(_e548));
    let _e558 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e552.x, _e552.y), i32(_e552.z), 0f);
    let _e561 = (*p_5);
    let _e562 = px;
    let _e564 = (_e561 + (_e562 * vec2<f32>(-1f, -1f)));
    let _e565 = (*i_9);
    let _e569 = vec3<f32>(_e564.x, _e564.y, f32(_e565));
    let _e575 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e569.x, _e569.y), i32(_e569.z), 0f);
    s_3 = (((_e525.xyz + _e541.xyz) + _e558.xyz) + _e575.xyz);
    let _e578 = s_3;
    param_224 = (_e578 * 0.25f);
    let _e580 = dzSp_u0028_vf3_u003b((&param_224));
    param_225 = _e580;
    let _e581 = dzc_u0028_vf3_u003b((&param_225));
    return _e581;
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
    var param_226: vec2<f32>;
    var param_227: u32;
    var param_228: vec2<f32>;
    var param_229: u32;
    var param_230: vec2<f32>;
    var param_231: u32;
    var param_232: vec2<f32>;
    var param_233: u32;
    var param_234: vec2<f32>;
    var param_235: u32;
    var tw: f32;
    var tc: vec3<f32>;
    var param_236: f32;
    var bw: vec3<f32>;
    var param_237: vec2<f32>;
    var param_238: u32;
    var lw: f32;
    var gm_1: f32;
    var local_5: f32;
    var gb: vec3<f32>;
    var param_239: vec2<f32>;
    var param_240: u32;
    var gl2_1: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_241: f32;
    var hb: vec3<f32>;
    var param_242: vec2<f32>;
    var param_243: u32;
    var param_244: f32;
    var mxc: f32;
    var phi_3593_: bool;
    var phi_3601_: bool;
    var phi_3609_: bool;

    let _e539 = (*cIn);
    c_16 = _e539;
    let _e542 = unnamed_1.B_P[50i];
    let _e543 = (_e542 > 0f);
    phi_3593_ = _e543;
    if !(_e543) {
        let _e547 = unnamed_1.B_P[60i];
        phi_3593_ = (_e547 > 0f);
    }
    let _e550 = phi_3593_;
    phi_3601_ = _e550;
    if !(_e550) {
        let _e554 = unnamed_1.B_P[63i];
        phi_3601_ = (_e554 > 0f);
    }
    let _e557 = phi_3601_;
    phi_3609_ = _e557;
    if !(_e557) {
        let _e561 = unnamed_1.B_P[67i];
        phi_3609_ = (_e561 > 0f);
    }
    let _e564 = phi_3609_;
    if !(_e564) {
        let _e566 = c_16;
        return _e566;
    }
    let _e569 = unnamed_1.B_P[50i];
    if (_e569 > 0f) {
        let _e573 = unnamed_1.B_P[51i];
        if (_e573 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e577 = unnamed_1.B_P[51i];
            local_4 = floor((_e577 + 0.5f));
        }
        let _e580 = local_4;
        md = _e580;
        let _e582 = (*fuv_3)[0u];
        let _e584 = (*fuv_3)[1u];
        pp = ((vec2<f32>(_e582, (1f - _e584)) - vec2(0.5f)) * 2f);
        let _e590 = c_16;
        lc0_ = dot(_e590, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e592 = md;
        if (_e592 == 3f) {
            let _e596 = unnamed_1.B_P[52i];
            ta = (_e596 * 0.017453292f);
            let _e598 = pp;
            let _e599 = ta;
            let _e602 = ta;
            let _e608 = unnamed_1.B_P[56i];
            dist_2 = abs((dot(_e598, vec2<f32>(-(sin(_e599)), cos(_e602))) - _e608));
            let _e613 = unnamed_1.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e613);
            let _e615 = hw_1;
            let _e616 = hw_1;
            let _e618 = dist_2;
            m_5 = smoothstep(_e615, (_e616 + 0.5f), _e618);
        } else {
            let _e622 = unnamed_1.B_P[54i];
            if (_e622 > 0f) {
                let _e626 = unnamed_1.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e626);
                let _e628 = fr_1;
                let _e629 = fr_1;
                let _e631 = pp;
                let _e637 = unnamed_1.B_P[54i];
                m_5 = mix(1f, smoothstep(_e628, (_e629 + 0.5f), (length(_e631) * 0.7071f)), _e637);
            }
        }
        let _e641 = unnamed_1.B_P[57i];
        if (_e641 > 0f) {
            let _e643 = lc0_;
            let _e647 = unnamed_1.B_P[57i];
            let _e649 = m_5;
            m_5 = (_e649 * mix(1f, smoothstep(0.15f, 0.75f, _e643), _e647));
        } else {
            let _e653 = unnamed_1.B_P[57i];
            if (_e653 < 0f) {
                let _e655 = lc0_;
                let _e660 = unnamed_1.B_P[57i];
                let _e663 = m_5;
                m_5 = (_e663 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e655)), -(_e660)));
            }
        }
        let _e665 = m_5;
        t_1 = (clamp(_e665, 0f, 1f) * 3f);
        let _e668 = t_1;
        if (_e668 <= 1f) {
            let _e670 = c_16;
            let _e671 = (*uv_8);
            param_226 = _e671;
            param_227 = 0u;
            let _e672 = dzL_u0028_vf2_u003b_u1_u003b((&param_226), (&param_227));
            let _e673 = t_1;
            bl = mix(_e670, _e672, vec3(_e673));
        } else {
            let _e676 = t_1;
            if (_e676 <= 2f) {
                let _e678 = (*uv_8);
                param_228 = _e678;
                param_229 = 0u;
                let _e679 = dzL_u0028_vf2_u003b_u1_u003b((&param_228), (&param_229));
                let _e680 = (*uv_8);
                param_230 = _e680;
                param_231 = 1u;
                let _e681 = dzL_u0028_vf2_u003b_u1_u003b((&param_230), (&param_231));
                let _e682 = t_1;
                bl = mix(_e679, _e681, vec3((_e682 - 1f)));
            } else {
                let _e686 = (*uv_8);
                param_232 = _e686;
                param_233 = 1u;
                let _e687 = dzL_u0028_vf2_u003b_u1_u003b((&param_232), (&param_233));
                let _e688 = (*uv_8);
                param_234 = _e688;
                param_235 = 2u;
                let _e689 = dzL_u0028_vf2_u003b_u1_u003b((&param_234), (&param_235));
                let _e690 = t_1;
                bl = mix(_e687, _e689, vec3((_e690 - 2f)));
            }
        }
        let _e694 = t_1;
        tw = min(_e694, 1f);
        let _e696 = md;
        if (_e696 == 2f) {
            let _e698 = bl;
            let _e699 = c_16;
            let _e702 = bl;
            let _e710 = tw;
            bl = mix(_e698, (vec3(1f) - ((vec3(1f) - _e699) * (vec3(1f) - clamp((_e702 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e710)));
        }
        let _e716 = unnamed_1.B_P[53i];
        if (_e716 > 0f) {
            let _e718 = bl;
            let _e721 = unnamed_1.B_P[53i];
            let _e724 = bl;
            let _e728 = tw;
            let _e730 = bl;
            bl = (_e730 + ((((_e718 * _e721) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e724, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e728));
        }
        let _e734 = unnamed_1.B_P[58i];
        if (_e734 > 0f) {
            let _e738 = unnamed_1.B_P[59i];
            param_236 = (_e738 / 360f);
            let _e740 = hue2rgb_u0028_f1_u003b((&param_236));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e740, vec3(0.6f));
            let _e743 = tc;
            let _e745 = tc;
            tc = (_e745 / vec3(dot(_e743, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e748 = bl;
            let _e749 = bl;
            let _e751 = tc;
            let _e755 = unnamed_1.B_P[58i];
            let _e757 = tw;
            bl = mix(_e748, (_e751 * dot(_e749, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e755 * 0.85f) * _e757)));
        }
        let _e761 = bl;
        c_16 = _e761;
    }
    let _e764 = unnamed_1.B_P[60i];
    if (_e764 > 0f) {
        let _e766 = (*uv_8);
        param_237 = _e766;
        param_238 = 5u;
        let _e767 = dzL_u0028_vf2_u003b_u1_u003b((&param_237), (&param_238));
        bw = _e767;
        let _e768 = bw;
        lw = dot(_e768, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e770 = bw;
        let _e771 = lw;
        let _e776 = unnamed_1.B_P[60i];
        let _e779 = bw;
        let _e780 = bw;
        let _e784 = unnamed_1.B_P[60i];
        let _e788 = c_16;
        c_16 = (_e788 + ((((_e770 - vec3(_e771)) * _e776) * 1.1f) + (((_e779 * _e780) * _e784) * 0.1f)));
    }
    let _e792 = unnamed_1.B_P[63i];
    if (_e792 > 0f) {
        let _e796 = unnamed_1.B_P[65i];
        if (_e796 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e800 = unnamed_1.B_P[65i];
            local_5 = floor((_e800 + 0.5f));
        }
        let _e803 = local_5;
        gm_1 = _e803;
        let _e804 = (*uv_8);
        param_239 = _e804;
        param_240 = 3u;
        let _e805 = dzL_u0028_vf2_u003b_u1_u003b((&param_239), (&param_240));
        gb = _e805;
        let _e806 = gb;
        gl2_1 = dot(_e806, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e810 = unnamed_1.B_P[63i];
        g = _e810;
        let _e811 = gm_1;
        if (_e811 == 2f) {
            let _e813 = c_16;
            let _e814 = c_16;
            let _e817 = gb;
            let _e825 = g;
            c_16 = mix(_e813, (vec3(1f) - ((vec3(1f) - _e814) * (vec3(1f) - clamp((_e817 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e825 * 0.85f)));
            let _e829 = c_16;
            let _e830 = gb;
            let _e831 = g;
            c_16 = mix(_e829, _e830, vec3((_e831 * 0.22f)));
            let _e835 = c_16;
            let _e839 = g;
            let _e841 = c_16;
            c_16 = (_e841 + (((vec3(1f) - _e835) * 0.05f) * _e839));
        } else {
            let _e843 = gb;
            let _e844 = gl2_1;
            gc = (_e843 * smoothstep(0.2f, 0.85f, _e844));
            let _e847 = gm_1;
            if (_e847 == 3f) {
                let _e851 = unnamed_1.B_P[66i];
                param_241 = (_e851 / 360f);
                let _e853 = hue2rgb_u0028_f1_u003b((&param_241));
                tc_1 = _e853;
                let _e854 = gc;
                let _e855 = tc_1;
                let _e856 = gl2_1;
                gc = mix(_e854, ((_e855 * smoothstep(0.12f, 0.8f, _e856)) * 1.1f), vec3(0.8f));
            }
            let _e862 = c_16;
            let _e865 = gc;
            let _e866 = g;
            c_16 = (vec3(1f) - ((vec3(1f) - _e862) * (vec3(1f) - clamp((_e865 * _e866), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e874 = c_16;
            let _e875 = gb;
            let _e876 = g;
            c_16 = mix(_e874, _e875, vec3((_e876 * 0.15f)));
        }
    }
    let _e882 = unnamed_1.B_P[67i];
    if (_e882 > 0f) {
        let _e884 = (*uv_8);
        param_242 = _e884;
        param_243 = 4u;
        let _e885 = dzL_u0028_vf2_u003b_u1_u003b((&param_242), (&param_243));
        hb = _e885;
        let _e888 = unnamed_1.B_P[69i];
        param_244 = (_e888 / 360f);
        let _e890 = hue2rgb_u0028_f1_u003b((&param_244));
        let _e891 = hb;
        let _e900 = unnamed_1.B_P[67i];
        let _e903 = c_16;
        c_16 = (_e903 + (((_e890 * (1f - exp((-(dot(_e891, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e900) * 0.95f));
    }
    let _e906 = c_16[0u];
    let _e908 = c_16[1u];
    let _e910 = c_16[2u];
    mxc = max(_e906, max(_e908, _e910));
    let _e913 = mxc;
    if (_e913 > 1.3f) {
        let _e915 = mxc;
        let _e917 = c_16;
        c_16 = (_e917 * (1.3f / _e915));
    }
    let _e919 = c_16;
    return max(_e919, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_17: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_4: vec3<f32>;

    let _e498 = unnamed.FULL[2u];
    if (_e498 == 0u) {
        let _e500 = (*c_17);
        return _e500;
    }
    let _e501 = (*c_17);
    a_9 = abs(_e501.xyz);
    let _e504 = (*c_17);
    let _e507 = a_9;
    let _e513 = a_9;
    let _e516 = a_9;
    l_7 = (sign(_e504.xyz) * select(pow(((_e507 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e513 / vec3(12.92f)), (_e516 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e520 = l_7;
    let _e522 = l_7;
    let _e524 = l_7;
    s_4 = vec3<f32>(dot(_e520, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e522, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e524, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e527 = s_4;
    a_9 = abs(_e527);
    let _e529 = s_4;
    let _e531 = a_9;
    let _e536 = a_9;
    let _e538 = a_9;
    let _e541 = (sign(_e529) * select(((pow(_e531, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e536 * 12.92f), (_e538 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e543 = (*c_17)[3u];
    return vec4<f32>(_e541.x, _e541.y, _e541.z, _e543);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_9: ptr<function, vec2<f32>>, fuv_4: ptr<function, vec2<f32>>, outSize_3: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_245: vec4<f32>;
    var param_246: vec4<f32>;

    let _e508 = unnamed_1.B_P[62i];
    if (_e508 <= 0f) {
        let _e510 = (*base);
        return _e510;
    }
    let _e511 = (*fuv_4);
    dv = (_e511 - vec2(0.5f));
    let _e514 = dv;
    dl_1 = length(_e514);
    let _e516 = dv;
    let _e517 = dl_1;
    let _e523 = unnamed_1.B_P[62i];
    sh = (((_e516 * (0.35f + (1.5f * _e517))) * _e523) * 0.03f);
    let _e526 = sh;
    let _e527 = (*outSize_3);
    dp = (_e526 * _e527);
    let _e530 = (*mv)[0u];
    let _e532 = dp[0u];
    let _e535 = (*mv)[1u];
    let _e537 = dp[1u];
    let _e541 = (*mv)[2u];
    let _e543 = dp[0u];
    let _e546 = (*mv)[3u];
    let _e548 = dp[1u];
    let _e552 = (*size_2);
    du = (vec2<f32>(((_e530 * _e532) + (_e535 * _e537)), ((_e541 * _e543) + (_e546 * _e548))) / _e552);
    let _e554 = (*base);
    ab = _e554;
    let _e555 = (*uv_9);
    let _e556 = du;
    let _e558 = textureSampleLevel(T_src, sLin, (_e555 + _e556), 0f);
    param_245 = _e558;
    let _e559 = srcFix_u0028_vf4_u003b((&param_245));
    ab[0u] = clamp(_e559.x, 0f, 1f);
    let _e563 = (*uv_9);
    let _e564 = du;
    let _e566 = textureSampleLevel(T_src, sLin, (_e563 - _e564), 0f);
    param_246 = _e566;
    let _e567 = srcFix_u0028_vf4_u003b((&param_246));
    ab[2u] = clamp(_e567.z, 0f, 1f);
    let _e571 = ab;
    return _e571;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_6: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e496 = (*x_6);
    let _e497 = (*e0_);
    let _e499 = (*e1_1);
    let _e500 = (*e0_);
    t_2 = clamp(((_e496 - _e497) / (_e499 - _e500)), 0f, 1f);
    let _e504 = t_2;
    let _e505 = t_2;
    let _e507 = t_2;
    return ((_e504 * _e505) * (3f - (2f * _e507)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_2: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_247: f32;
    var param_248: f32;
    var param_249: f32;
    var dk_1: f32;
    var param_250: f32;
    var param_251: f32;
    var param_252: f32;
    var c_18: vec3<f32>;

    let _e507 = (*cv)[0u];
    let _e510 = (*dO)[0u];
    let _e514 = (*cv)[1u];
    let _e517 = (*dO)[1u];
    de = min(((0.5f * _e507) - abs(_e510)), ((0.5f * _e514) - abs(_e517)));
    let _e521 = (*zoom);
    let _e523 = (*zoom);
    param_247 = (0.7f / _e521);
    param_248 = (1.5f / _e523);
    let _e525 = de;
    param_249 = _e525;
    let _e526 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_247), (&param_248), (&param_249));
    ln = (1f - _e526);
    let _e528 = (*fr_2);
    param_250 = 0.18f;
    param_251 = 0.38f;
    param_252 = dot(_e528.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e531 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_250), (&param_251), (&param_252));
    dk_1 = (1f - _e531);
    let _e533 = (*fr_2);
    let _e535 = ln;
    let _e536 = dk_1;
    c_18 = mix(_e533.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e535 * _e536) * 0.9f)));
    let _e541 = c_18;
    let _e543 = (*fr_2)[3u];
    return vec4<f32>(_e541.x, _e541.y, _e541.z, _e543);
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

    let _e506 = (*h_4);
    texel = (_e506 / 36f);
    let _e508 = texel;
    if !((_e508 > 0f)) {
        return 0f;
    }
    let _e512 = (*q_5)[0u];
    let _e513 = texel;
    tx = (_e512 / _e513);
    let _e516 = (*q_5)[1u];
    let _e517 = texel;
    ty_1 = (_e516 / _e517);
    let _e519 = (*row);
    if (_e519 == 0i) {
        let _e522 = (*tw4_)[0u];
        local_6 = _e522;
    } else {
        let _e523 = (*row);
        if (_e523 == 1i) {
            let _e526 = (*tw4_)[1u];
            local_7 = _e526;
        } else {
            let _e527 = (*row);
            if (_e527 == 2i) {
                let _e530 = (*tw4_)[2u];
                local_8 = _e530;
            } else {
                let _e532 = (*tw4_)[3u];
                local_8 = _e532;
            }
            let _e533 = local_8;
            local_7 = _e533;
        }
        let _e534 = local_7;
        local_6 = _e534;
    }
    let _e535 = local_6;
    tw_1 = _e535;
    let _e536 = tx;
    let _e538 = tx;
    let _e539 = tw_1;
    let _e542 = ty_1;
    let _e545 = ty_1;
    if ((((_e536 < 0f) || (_e538 > _e539)) || (_e542 < -14f)) || (_e545 > 48f)) {
        return 0f;
    }
    let _e548 = texel;
    let _e549 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e548 * _e549), 0.000001f))), 0f);
    let _e555 = tx;
    let _e557 = (*row);
    let _e561 = ty_1;
    tuv_1 = vec2<f32>((_e555 / 4096f), ((((f32(_e557) * 64f) + 50f) - _e561) / 256f));
    let _e565 = tuv_1;
    let _e566 = lod_9;
    let _e567 = textureSampleLevel(T_frTex, frTxtSmp, _e565, _e566);
    return _e567.x;
}

fn fr_hash12_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e495 = (*p_6)[0u];
    let _e497 = (*p_6)[1u];
    let _e499 = (*p_6)[0u];
    p3_1 = fract((vec3<f32>(_e495, _e497, _e499) * 0.1031f));
    let _e503 = p3_1;
    let _e504 = p3_1;
    let _e509 = p3_1;
    p3_1 = (_e509 + vec3(dot(_e503, (_e504.yzx + vec3(33.33f)))));
    let _e513 = p3_1[0u];
    let _e515 = p3_1[1u];
    let _e518 = p3_1[2u];
    return fract(((_e513 + _e515) * _e518));
}

fn frN_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var i_10: vec2<f32>;
    var f_5: vec2<f32>;
    var a_10: f32;
    var param_253: vec2<f32>;
    var param_254: vec2<f32>;
    var b_5: f32;
    var param_255: vec2<f32>;
    var param_256: vec2<f32>;

    let _e501 = (*p_7);
    i_10 = floor(_e501);
    let _e503 = (*p_7);
    f_5 = fract(_e503);
    let _e505 = f_5;
    let _e506 = f_5;
    let _e508 = f_5;
    f_5 = ((_e505 * _e506) * (vec2(3f) - (_e508 * 2f)));
    let _e513 = i_10;
    param_253 = _e513;
    let _e514 = fr_hash12_u0028_vf2_u003b((&param_253));
    let _e515 = i_10;
    param_254 = (_e515 + vec2<f32>(1f, 0f));
    let _e517 = fr_hash12_u0028_vf2_u003b((&param_254));
    let _e519 = f_5[0u];
    a_10 = mix(_e514, _e517, _e519);
    let _e521 = i_10;
    param_255 = (_e521 + vec2<f32>(0f, 1f));
    let _e523 = fr_hash12_u0028_vf2_u003b((&param_255));
    let _e524 = i_10;
    param_256 = (_e524 + vec2<f32>(1f, 1f));
    let _e526 = fr_hash12_u0028_vf2_u003b((&param_256));
    let _e528 = f_5[0u];
    b_5 = mix(_e523, _e526, _e528);
    let _e530 = a_10;
    let _e531 = b_5;
    let _e533 = f_5[1u];
    return mix(_e530, _e531, _e533);
}

fn frFbm_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var s_5: f32;
    var a_11: f32;
    var k_8: i32;
    var param_257: vec2<f32>;

    s_5 = 0f;
    a_11 = 0.5f;
    k_8 = 0i;
    loop {
        let _e497 = k_8;
        if (_e497 < 5i) {
            let _e499 = a_11;
            let _e500 = (*p_8);
            param_257 = _e500;
            let _e501 = frN_u0028_vf2_u003b((&param_257));
            let _e503 = s_5;
            s_5 = (_e503 + (_e499 * _e501));
            let _e505 = (*p_8);
            (*p_8) = ((_e505 * 2.03f) + vec2(17.3f));
            let _e509 = a_11;
            a_11 = (_e509 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e511 = k_8;
            k_8 = (_e511 + 1i);
        }
    }
    let _e513 = s_5;
    return (_e513 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_19: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e497 = (*A_1);
    let _e498 = (*a_12);
    let _e500 = (*A_1);
    let _e501 = (*a_12);
    n_1 = ((_e497 + _e498) - (_e500 * _e501));
    let _e504 = (*C);
    let _e505 = (*A_1);
    let _e507 = (*a_12);
    let _e510 = (*c_19);
    let _e511 = (*a_12);
    let _e514 = n_1;
    (*C) = ((((_e504 * _e505) * (1f - _e507)) + (_e510 * _e511)) / vec3(max(_e514, 0.0001f)));
    let _e518 = n_1;
    (*A_1) = _e518;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_9: ptr<function, f32>) -> f32 {
    var param_258: vec2<f32>;

    let _e495 = (*seed_2);
    let _e497 = (*k_9);
    let _e500 = (*k_9);
    param_258 = vec2<f32>(((_e495 * 0.731f) + (_e497 * 7.13f)), (_e500 + 1.7f));
    let _e503 = fr_hash12_u0028_vf2_u003b((&param_258));
    return _e503;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_9: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e496 = (*p_9);
    let _e498 = (*hp);
    let _e500 = (*r_6);
    q_6 = ((abs(_e496) - _e498) + vec2(_e500));
    let _e503 = q_6;
    let _e507 = q_6[0u];
    let _e509 = q_6[1u];
    let _e513 = (*r_6);
    return ((length(max(_e503, vec2<f32>(0f, 0f))) + min(max(_e507, _e509), 0f)) - _e513);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_10: vec3<f32>;

    let _e494 = (*h_5);
    p_10 = (abs(((fract((vec3(_e494) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e504 = p_10;
    return clamp(_e504, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, cen_1: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T_2: ptr<function, f32>, st_1: ptr<function, i32>, outSize_4: ptr<function, vec2<f32>>, cv_1: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_11: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_259: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_260: vec2<f32>;
    var param_261: vec2<f32>;
    var param_262: f32;
    var cov_1: f32;
    var param_263: f32;
    var param_264: f32;
    var param_265: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_266: vec2<f32>;
    var param_267: vec2<f32>;
    var param_268: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_9: vec2<f32>;
    var shade: f32;
    var bw_1: f32;
    var ring: f32;
    var param_269: f32;
    var param_270: f32;
    var param_271: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_272: vec2<f32>;
    var param_273: vec2<f32>;
    var param_274: f32;
    var param_275: f32;
    var param_276: f32;
    var param_277: f32;
    var param_278: vec2<f32>;
    var param_279: vec2<f32>;
    var param_280: f32;
    var param_281: vec2<f32>;
    var param_282: vec2<f32>;
    var param_283: f32;
    var param_284: f32;
    var param_285: f32;
    var param_286: f32;
    var sdW: f32;
    var param_287: vec2<f32>;
    var param_288: vec2<f32>;
    var param_289: f32;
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
    var param_290: f32;
    var param_291: f32;
    var param_292: f32;
    var hh: f32;
    var param_293: f32;
    var param_294: f32;
    var tc_2: vec3<f32>;
    var param_295: f32;
    var param_296: vec2<f32>;
    var param_297: f32;
    var param_298: f32;
    var param_299: f32;
    var param_300: f32;
    var param_301: vec3<f32>;
    var param_302: f32;
    var param_303: vec3<f32>;
    var v0_: f32;
    var param_304: f32;
    var param_305: f32;
    var v1_: f32;
    var param_306: f32;
    var param_307: f32;
    var v2_: f32;
    var param_308: f32;
    var param_309: f32;
    var v3_: f32;
    var param_310: f32;
    var param_311: f32;
    var v4_: f32;
    var param_312: f32;
    var param_313: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_314: vec2<f32>;
    var param_315: vec2<f32>;
    var sdP: f32;
    var param_316: vec2<f32>;
    var param_317: vec2<f32>;
    var param_318: f32;
    var param_319: f32;
    var param_320: f32;
    var param_321: f32;
    var wv: f32;
    var param_322: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_323: vec2<f32>;
    var param_324: vec2<f32>;
    var param_325: f32;
    var param_326: vec2<f32>;
    var blk: f32;
    var param_327: f32;
    var param_328: f32;
    var param_329: f32;
    var cell_4: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_330: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_331: f32;
    var param_332: f32;
    var param_333: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_334: vec2<f32>;
    var param_335: f32;
    var param_336: f32;
    var param_337: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_338: f32;
    var param_339: f32;
    var v1_1: f32;
    var param_340: f32;
    var param_341: f32;
    var v2_1: f32;
    var param_342: f32;
    var param_343: f32;
    var v3_1: f32;
    var param_344: f32;
    var param_345: f32;
    var v4_1: f32;
    var param_346: f32;
    var param_347: f32;
    var tm: i32;
    var local_10: i32;
    var local_11: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_12: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_348: vec2<f32>;
    var param_349: vec2<f32>;
    var param_350: f32;
    var nP_1: f32;
    var param_351: vec2<f32>;
    var param_352: vec2<f32>;
    var sdP_1: f32;
    var param_353: f32;
    var param_354: f32;
    var param_355: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_356: vec2<f32>;
    var param_357: vec2<f32>;
    var param_358: f32;
    var param_359: vec2<f32>;
    var param_360: vec2<f32>;
    var blk_1: f32;
    var param_361: f32;
    var param_362: f32;
    var param_363: f32;
    var nib: f32;
    var param_364: vec2<f32>;
    var param_365: f32;
    var param_366: f32;
    var param_367: f32;
    var param_368: f32;
    var param_369: f32;
    var param_370: f32;
    var mir: bool;
    var param_371: f32;
    var param_372: f32;
    var run: f32;
    var local_13: f32;
    var txt: f32;
    var h_6: f32;
    var t0_: f32;
    var param_373: i32;
    var param_374: vec2<f32>;
    var param_375: f32;
    var param_376: vec4<f32>;
    var param_377: f32;
    var t2_1: f32;
    var param_378: i32;
    var param_379: vec2<f32>;
    var param_380: f32;
    var param_381: vec4<f32>;
    var param_382: f32;
    var param_383: i32;
    var param_384: vec2<f32>;
    var param_385: f32;
    var param_386: vec4<f32>;
    var param_387: f32;
    var param_388: i32;
    var param_389: vec2<f32>;
    var param_390: f32;
    var param_391: vec4<f32>;
    var param_392: f32;
    var r0_: f32;
    var param_393: f32;
    var param_394: f32;
    var r1_: f32;
    var param_395: f32;
    var param_396: f32;
    var r2_: f32;
    var param_397: f32;
    var param_398: f32;
    var r3_: f32;
    var param_399: f32;
    var param_400: f32;
    var r4_1: f32;
    var param_401: f32;
    var param_402: f32;
    var r5_: f32;
    var param_403: f32;
    var param_404: f32;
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
    var param_405: vec2<f32>;
    var param_406: vec2<f32>;
    var param_407: f32;
    var param_408: vec2<f32>;
    var param_409: f32;
    var param_410: f32;
    var param_411: f32;
    var sdB_2: f32;
    var param_412: vec2<f32>;
    var param_413: vec2<f32>;
    var param_414: f32;
    var param_415: vec2<f32>;
    var blk_2: f32;
    var param_416: f32;
    var param_417: f32;
    var param_418: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_12: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_19: f32;
    var ph: f32;
    var param_419: vec2<f32>;
    var pat: f32;
    var param_420: f32;
    var param_421: f32;
    var param_422: f32;
    var param_423: f32;
    var param_424: f32;
    var param_425: f32;
    var nn: f32;
    var param_426: vec2<f32>;
    var g_1: f32;
    var param_427: f32;
    var param_428: f32;
    var param_429: f32;
    var param_430: f32;
    var param_431: f32;
    var param_432: f32;
    var a1_: f32;
    var A_2: f32;
    var C_1: vec3<f32>;
    var param_433: f32;
    var param_434: vec3<f32>;
    var param_435: f32;
    var param_436: vec3<f32>;
    var param_437: f32;
    var param_438: vec3<f32>;
    var param_439: f32;
    var param_440: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc_1: vec2<f32>;
    var dl_2: f32;
    var lk: f32;
    var param_441: f32;
    var param_442: vec3<f32>;
    var param_443: f32;
    var param_444: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_20: vec2<f32>;
    var hq: vec2<f32>;
    var local_21: vec2<f32>;
    var Cq: vec2<f32>;
    var local_22: vec2<f32>;
    var s0_1: f32;
    var param_445: f32;
    var param_446: f32;
    var s1_: f32;
    var param_447: f32;
    var param_448: f32;
    var s2_: f32;
    var param_449: f32;
    var param_450: f32;
    var s3_: f32;
    var param_451: f32;
    var param_452: f32;
    var s4_: f32;
    var param_453: f32;
    var param_454: f32;
    var rP_3: f32;
    var param_455: vec2<f32>;
    var param_456: vec2<f32>;
    var param_457: f32;
    var param_458: f32;
    var param_459: f32;
    var param_460: f32;
    var band_1: f32;
    var pitch: f32;
    var k_10: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_461: vec2<f32>;
    var param_462: vec2<f32>;
    var param_463: f32;
    var inBandZ: f32;
    var param_464: f32;
    var param_465: f32;
    var param_466: f32;
    var mir_1: bool;
    var sw_1: bool;
    var param_467: f32;
    var param_468: f32;
    var h_7: f32;
    var yl: f32;
    var run_1: f32;
    var local_23: f32;
    var top: f32;
    var param_469: i32;
    var param_470: vec2<f32>;
    var param_471: f32;
    var param_472: vec4<f32>;
    var param_473: f32;
    var bot: f32;
    var param_474: i32;
    var param_475: vec2<f32>;
    var param_476: f32;
    var param_477: vec4<f32>;
    var param_478: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_14: f32;
    var rgb_2: vec3<f32>;
    var local_24: vec3<f32>;
    var phi_2541_: bool;
    var phi_2550_: bool;

    let _e887 = (*zoom_2);
    aa = (0.8f / _e887);
    let _e889 = (*dO_1);
    let _e890 = (*cen_1);
    p_11 = (_e889 - _e890);
    let _e894 = unnamed_1.B_P[89i];
    seed_3 = (_e894 * 13.17f);
    let _e898 = unnamed_1.B_P[85i];
    lum = _e898;
    let _e899 = lum;
    let _e906 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e899) - 1f))) * _e906);
    let _e908 = lum;
    let _e910 = chroma;
    let _e913 = unnamed_1.B_P[83i];
    param_259 = (_e913 / 360f);
    let _e915 = fr_hue2rgb_u0028_f1_u003b((&param_259));
    col_1 = clamp((vec3(_e908) + ((_e915 - vec3(0.5f)) * _e910)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e922 = (*hp_1)[0u];
    let _e924 = (*hp_1)[1u];
    mh = min(_e922, _e924);
    let _e928 = unnamed_1.B_P[86i];
    let _e930 = mh;
    rr = ((_e928 * 0.35f) * _e930);
    let _e934 = unnamed_1.B_P[88i];
    rough = _e934;
    let _e935 = p_11;
    param_260 = _e935;
    let _e936 = (*hp_1);
    param_261 = _e936;
    let _e937 = rr;
    param_262 = _e937;
    let _e938 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_260), (&param_261), (&param_262));
    sd = _e938;
    let _e939 = aa;
    param_263 = -(_e939);
    let _e941 = aa;
    param_264 = _e941;
    let _e942 = sd;
    param_265 = _e942;
    let _e943 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_263), (&param_264), (&param_265));
    cov_1 = (1f - _e943);
    let _e945 = col_1;
    fc = _e945;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e946 = p_11;
    let _e947 = (*T_2);
    param_266 = (_e946 + vec2<f32>(0f, (_e947 * 0.1f)));
    let _e951 = (*hp_1);
    param_267 = _e951;
    let _e952 = rr;
    param_268 = _e952;
    let _e953 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_266), (&param_267), (&param_268));
    sdS = _e953;
    let _e956 = unnamed_1.B_P[87i];
    let _e958 = sdS;
    let _e961 = (*T_2);
    shadow = ((_e956 * 0.6f) * exp((-(max(_e958, 0f)) / max((_e961 * 0.28f), 1f))));
    let _e967 = (*st_1);
    if (_e967 == 1i) {
        let _e969 = shadow;
        let _e971 = fc;
        fc = (_e971 * (1f - _e969));
    } else {
        let _e973 = (*st_1);
        if (_e973 == 2i) {
            let _e975 = (*T_2);
            tt_3 = (_e975 * 0.85f);
            let _e977 = sd;
            let _e980 = tt_3;
            let _e987 = fc;
            fc = (_e987 * (1f - (0.22f * exp((-(max(_e977, 0f)) / max((_e980 * 0.018f), 1f))))));
            let _e989 = shadow;
            let _e991 = fc;
            fc = (_e991 * (1f - _e989));
        } else {
            let _e993 = (*st_1);
            if (_e993 == 3i) {
                let _e995 = (*T_2);
                tt_4 = (_e995 * 1.7f);
                let _e997 = p_11;
                let _e999 = (*hp_1);
                qq = (abs(_e997) - _e999);
                let _e1002 = qq[0u];
                let _e1004 = qq[1u];
                if (_e1002 > _e1004) {
                    let _e1007 = p_11[0u];
                    local_9 = vec2<f32>(sign(_e1007), 0f);
                } else {
                    let _e1011 = p_11[1u];
                    local_9 = vec2<f32>(0f, sign(_e1011));
                }
                let _e1014 = local_9;
                nrm = _e1014;
                let _e1015 = nrm;
                shade = dot(_e1015, vec2<f32>(-0.7071f, 0.7071f));
                let _e1017 = tt_4;
                bw_1 = (_e1017 * 0.085f);
                let _e1019 = bw_1;
                let _e1020 = aa;
                let _e1022 = bw_1;
                let _e1023 = aa;
                param_269 = (_e1019 - _e1020);
                param_270 = (_e1022 + _e1023);
                let _e1025 = sd;
                param_271 = _e1025;
                let _e1026 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_269), (&param_270), (&param_271));
                let _e1028 = sd;
                ring = ((1f - _e1026) * step(0f, _e1028));
                let _e1031 = fc;
                let _e1032 = shade;
                let _e1036 = shade;
                lit = clamp(((_e1031 * (1f + (0.16f * _e1032))) + vec3((0.04f * _e1036))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1041 = fc;
                let _e1042 = lit;
                let _e1043 = ring;
                fc = mix(_e1041, _e1042, vec3(_e1043));
                let _e1046 = sd;
                let _e1049 = tt_4;
                let _e1056 = fc;
                fc = (_e1056 * (1f - (0.28f * exp((-(max(_e1046, 0f)) / max((_e1049 * 0.01f), 0.9f))))));
                let _e1058 = shadow;
                let _e1061 = fc;
                fc = (_e1061 * (1f - (_e1058 * 0.8f)));
            } else {
                let _e1063 = (*st_1);
                if (_e1063 == 4i) {
                    let _e1065 = mh;
                    let _e1069 = unnamed_1.B_P[86i];
                    let _e1071 = mh;
                    r4_ = ((0.018f * _e1065) + ((_e1069 * 0.3f) * _e1071));
                    let _e1074 = p_11;
                    param_272 = _e1074;
                    let _e1075 = (*hp_1);
                    param_273 = _e1075;
                    let _e1076 = r4_;
                    param_274 = _e1076;
                    let _e1077 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_272), (&param_273), (&param_274));
                    sd = _e1077;
                    let _e1078 = aa;
                    param_275 = -(_e1078);
                    let _e1080 = aa;
                    param_276 = _e1080;
                    let _e1081 = sd;
                    param_277 = _e1081;
                    let _e1082 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_275), (&param_276), (&param_277));
                    cov_1 = (1f - _e1082);
                    let _e1084 = p_11;
                    let _e1085 = (*T_2);
                    param_278 = (_e1084 + vec2<f32>(0f, (_e1085 * 0.1f)));
                    let _e1089 = (*hp_1);
                    param_279 = _e1089;
                    let _e1090 = r4_;
                    param_280 = _e1090;
                    let _e1091 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_278), (&param_279), (&param_280));
                    sdS = _e1091;
                    let _e1092 = sd;
                    let _e1095 = (*T_2);
                    let _e1102 = fc;
                    fc = (_e1102 * (1f - (0.2f * exp((-(max(_e1092, 0f)) / max((_e1095 * 0.02f), 1f))))));
                    let _e1106 = unnamed_1.B_P[87i];
                    let _e1108 = sdS;
                    let _e1111 = (*T_2);
                    let _e1118 = fc;
                    fc = (_e1118 * (1f - ((_e1106 * 0.6f) * exp((-(max(_e1108, 0f)) / max((_e1111 * 0.28f), 1f))))));
                } else {
                    let _e1120 = (*st_1);
                    if (_e1120 == 5i) {
                        let _e1122 = rr;
                        let _e1124 = p_11;
                        param_281 = _e1124;
                        let _e1125 = (*hp_1);
                        param_282 = _e1125;
                        param_283 = (_e1122 * 0.5f);
                        let _e1126 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_281), (&param_282), (&param_283));
                        sd = _e1126;
                        let _e1127 = aa;
                        param_284 = -(_e1127);
                        let _e1129 = aa;
                        param_285 = _e1129;
                        let _e1130 = sd;
                        param_286 = _e1130;
                        let _e1131 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_284), (&param_285), (&param_286));
                        cov_1 = (1f - _e1131);
                        let _e1133 = p_11;
                        let _e1134 = (*T_2);
                        let _e1136 = (*T_2);
                        param_287 = (_e1133 + vec2<f32>((_e1134 * 0.04f), (_e1136 * 0.1f)));
                        let _e1140 = (*hp_1);
                        param_288 = _e1140;
                        param_289 = 0f;
                        let _e1141 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_287), (&param_288), (&param_289));
                        sdW = _e1141;
                        let _e1144 = unnamed_1.B_P[87i];
                        let _e1147 = sdW;
                        let _e1150 = (*T_2);
                        sh2_ = ((max(_e1144, 0.35f) * 0.6f) * exp((-(max(_e1147, 0f)) / max((_e1150 * 0.3f), 1f))));
                        let _e1156 = col_1;
                        let _e1157 = sh2_;
                        fc = (_e1156 * (1f - _e1157));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_11 = 0i;
                        loop {
                            let _e1160 = i_11;
                            if (_e1160 < 2i) {
                                let _e1162 = i_11;
                                sx = select(1f, -1f, (_e1162 == 0i));
                                let _e1165 = i_11;
                                a_13 = select(-0.7854f, 0.7854f, (_e1165 == 0i));
                                let _e1168 = p_11;
                                let _e1169 = (*hp_1);
                                let _e1170 = sx;
                                let _e1174 = sx;
                                let _e1176 = (*T_2);
                                let _e1179 = (*T_2);
                                v_7 = ((_e1168 - (_e1169 * vec2<f32>(_e1170, 1f))) - vec2<f32>(((-(_e1174) * _e1176) * 0.1f), (-(_e1179) * 0.1f)));
                                let _e1184 = a_13;
                                let _e1187 = v_7[0u];
                                let _e1189 = a_13;
                                let _e1192 = v_7[1u];
                                let _e1195 = a_13;
                                let _e1199 = v_7[0u];
                                let _e1201 = a_13;
                                let _e1204 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1184) * _e1187) + (sin(_e1189) * _e1192)), ((-(sin(_e1195)) * _e1199) + (cos(_e1201) * _e1204)));
                                let _e1208 = (*T_2);
                                tw_2 = (_e1208 * 1.9f);
                                let _e1210 = (*T_2);
                                th = (_e1210 * 0.68f);
                                let _e1213 = q_7[1u];
                                let _e1214 = th;
                                zig = (abs((fract((_e1213 / (_e1214 * 0.16f))) - 0.5f)) * 2f);
                                let _e1221 = tw_2;
                                let _e1223 = zig;
                                let _e1224 = th;
                                ex = ((_e1221 * 0.5f) - ((_e1223 * _e1224) * 0.1f));
                                let _e1228 = aa;
                                let _e1231 = q_7[0u];
                                let _e1233 = ex;
                                let _e1236 = q_7[1u];
                                let _e1238 = th;
                                param_290 = -(_e1228);
                                let _e1242 = aa;
                                param_291 = _e1242;
                                param_292 = max((abs(_e1231) - _e1233), (abs(_e1236) - (_e1238 * 0.5f)));
                                let _e1243 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_290), (&param_291), (&param_292));
                                inT = (1f - _e1243);
                                let _e1245 = seed_3;
                                param_293 = _e1245;
                                param_294 = 1f;
                                let _e1246 = frHv_u0028_f1_u003b_f1_u003b((&param_293), (&param_294));
                                let _e1247 = i_11;
                                hh = fract((_e1246 + (f32(_e1247) * 0.37f)));
                                let _e1252 = hh;
                                param_295 = _e1252;
                                let _e1253 = fr_hue2rgb_u0028_f1_u003b((&param_295));
                                tc_2 = mix(_e1253, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1256 = q_7[0u];
                                let _e1257 = (*T_2);
                                let _e1261 = q_7[1u];
                                let _e1262 = (*T_2);
                                let _e1266 = seed_3;
                                param_296 = (vec2<f32>((_e1256 / (_e1257 * 0.03f)), (_e1261 / (_e1262 * 0.6f))) + vec2(_e1266));
                                let _e1269 = frN_u0028_vf2_u003b((&param_296));
                                let _e1272 = tc_2;
                                tc_2 = (_e1272 * (0.94f + (0.06f * _e1269)));
                                let _e1274 = th;
                                let _e1277 = q_7[1u];
                                param_297 = 0f;
                                param_298 = (_e1274 * 0.5f);
                                param_299 = abs(_e1277);
                                let _e1279 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_297), (&param_298), (&param_299));
                                let _e1282 = tc_2;
                                tc_2 = (_e1282 + vec3((0.05f * (1f - _e1279))));
                                let _e1285 = inT;
                                let _e1287 = tA;
                                param_300 = _e1287;
                                let _e1288 = tC;
                                param_301 = _e1288;
                                param_302 = (_e1285 * 0.8f);
                                let _e1289 = tc_2;
                                param_303 = _e1289;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_300), (&param_301), (&param_302), (&param_303));
                                let _e1290 = param_300;
                                tA = _e1290;
                                let _e1291 = param_301;
                                tC = _e1291;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1292 = i_11;
                                i_11 = (_e1292 + 1i);
                            }
                        }
                        let _e1294 = fc;
                        let _e1295 = tC;
                        let _e1296 = tA;
                        fc = mix(_e1294, _e1295, vec3(_e1296));
                        let _e1299 = tA;
                        innerA = _e1299;
                        let _e1300 = tC;
                        innerC = _e1300;
                    } else {
                        let _e1301 = (*st_1);
                        if (_e1301 == 6i) {
                            let _e1303 = seed_3;
                            param_304 = _e1303;
                            param_305 = 1f;
                            let _e1304 = frHv_u0028_f1_u003b_f1_u003b((&param_304), (&param_305));
                            v0_ = _e1304;
                            let _e1305 = seed_3;
                            param_306 = _e1305;
                            param_307 = 2f;
                            let _e1306 = frHv_u0028_f1_u003b_f1_u003b((&param_306), (&param_307));
                            v1_ = _e1306;
                            let _e1307 = seed_3;
                            param_308 = _e1307;
                            param_309 = 3f;
                            let _e1308 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                            v2_ = _e1308;
                            let _e1309 = seed_3;
                            param_310 = _e1309;
                            param_311 = 4f;
                            let _e1310 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                            v3_ = _e1310;
                            let _e1311 = seed_3;
                            param_312 = _e1311;
                            param_313 = 5f;
                            let _e1312 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                            v4_ = _e1312;
                            let _e1313 = (*T_2);
                            let _e1314 = v0_;
                            let _e1319 = unnamed_1.B_P[81i];
                            bk = ((_e1313 * mix(0.45f, 0.95f, _e1314)) * ((0.7f + ((0.6f * _e1319) * 0f)) + 0f));
                            let _e1325 = v3_;
                            let _e1328 = mh;
                            let _e1332 = unnamed_1.B_P[86i];
                            let _e1334 = mh;
                            rP = (((0.004f + (0.03f * _e1325)) * _e1328) + ((_e1332 * 0.3f) * _e1334));
                            let _e1337 = p_11;
                            let _e1338 = (*T_2);
                            let _e1342 = seed_3;
                            param_314 = ((_e1337 / vec2((_e1338 * 0.7f))) + vec2(_e1342));
                            let _e1345 = frFbm_u0028_vf2_u003b((&param_314));
                            let _e1347 = p_11;
                            let _e1348 = (*T_2);
                            let _e1352 = seed_3;
                            param_315 = ((_e1347 / vec2((_e1348 * 0.1f))) + vec2(_e1352));
                            let _e1355 = frN_u0028_vf2_u003b((&param_315));
                            nP = ((_e1345 * 0.65f) + (_e1355 * 0.35f));
                            let _e1358 = p_11;
                            param_316 = _e1358;
                            let _e1359 = (*hp_1);
                            param_317 = _e1359;
                            let _e1360 = rP;
                            param_318 = _e1360;
                            let _e1361 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_316), (&param_317), (&param_318));
                            let _e1362 = nP;
                            let _e1363 = (*T_2);
                            let _e1366 = rough;
                            sdP = (_e1361 + (((_e1362 * _e1363) * 0.05f) * (0.4f + (_e1366 * 1.5f))));
                            let _e1371 = aa;
                            param_319 = -(_e1371);
                            let _e1373 = aa;
                            param_320 = _e1373;
                            let _e1374 = sdP;
                            param_321 = _e1374;
                            let _e1375 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_319), (&param_320), (&param_321));
                            cov_1 = (1f - _e1375);
                            let _e1377 = p_11;
                            let _e1378 = (*T_2);
                            let _e1379 = v1_;
                            let _e1384 = seed_3;
                            param_322 = (((_e1377 / vec2((_e1378 * mix(1.2f, 3f, _e1379)))) + vec2((_e1384 * 1.1f))) + vec2(3f));
                            let _e1390 = frFbm_u0028_vf2_u003b((&param_322));
                            let _e1392 = bk;
                            let _e1394 = v2_;
                            let _e1397 = rough;
                            wv = ((((_e1390 - 0.5f) * _e1392) * mix(0.5f, 1.3f, _e1394)) * (0.5f + _e1397));
                            let _e1400 = bk;
                            let _e1401 = v4_;
                            let _e1404 = rP;
                            rO = ((_e1400 * mix(0.8f, 2.4f, _e1401)) + _e1404);
                            let _e1406 = (*hp_1);
                            let _e1407 = bk;
                            let _e1410 = p_11;
                            param_323 = _e1410;
                            param_324 = (_e1406 + vec2(_e1407));
                            let _e1411 = rO;
                            param_325 = _e1411;
                            let _e1412 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_323), (&param_324), (&param_325));
                            let _e1413 = wv;
                            let _e1415 = p_11;
                            let _e1416 = (*T_2);
                            let _e1420 = seed_3;
                            param_326 = (((_e1415 / vec2((_e1416 * 0.06f))) + vec2(_e1420)) + vec2(9f));
                            let _e1425 = frN_u0028_vf2_u003b((&param_326));
                            let _e1427 = (*T_2);
                            let _e1430 = rough;
                            sdB = ((_e1412 - _e1413) + ((((_e1425 - 0.5f) * _e1427) * 0.05f) * (0.3f + _e1430)));
                            let _e1434 = aa;
                            param_327 = -(_e1434);
                            let _e1436 = aa;
                            param_328 = _e1436;
                            let _e1437 = sdB;
                            param_329 = _e1437;
                            let _e1438 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                            blk = (1f - _e1438);
                            let _e1440 = (*T_2);
                            cell_4 = max((_e1440 * 0.07f), 1.5f);
                            let _e1443 = (*dO_1);
                            let _e1444 = cell_4;
                            cp = floor((_e1443 / vec2(_e1444)));
                            let _e1448 = cp;
                            let _e1449 = seed_3;
                            param_330 = (_e1448 + vec2((_e1449 * 0.37f)));
                            let _e1453 = fr_hash12_u0028_vf2_u003b((&param_330));
                            sp_2 = _e1453;
                            let _e1454 = sdB;
                            let _e1457 = (*T_2);
                            nearB = exp((-(max(_e1454, 0f)) / (_e1457 * 0.22f)));
                            let _e1461 = rough;
                            param_331 = (0.82f - (0.2f * _e1461));
                            param_332 = 0.97f;
                            let _e1464 = sp_2;
                            param_333 = _e1464;
                            let _e1465 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                            let _e1466 = nearB;
                            let _e1468 = sdB;
                            dotR = ((_e1465 * _e1466) * step(0f, _e1468));
                            let _e1471 = (*dO_1);
                            let _e1472 = cell_4;
                            cf = (fract((_e1471 / vec2(_e1472))) - vec2(0.5f));
                            let _e1478 = dotR;
                            let _e1479 = cf;
                            let _e1481 = cp;
                            param_334 = (_e1481 + vec2(7f));
                            let _e1484 = fr_hash12_u0028_vf2_u003b((&param_334));
                            param_335 = 0.25f;
                            param_336 = 0.5f;
                            param_337 = (length(_e1479) / (0.5f + (0.4f * _e1484)));
                            let _e1488 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                            spl = (_e1478 * (1f - _e1488));
                            let _e1491 = blk;
                            let _e1492 = spl;
                            blk = max(_e1491, _e1492);
                            let _e1494 = col_1;
                            paper = _e1494;
                            let _e1495 = paper;
                            let _e1496 = shadow;
                            let _e1500 = blk;
                            fc = mix((_e1495 * (1f - (_e1496 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1500));
                            let _e1503 = sdP;
                            let _e1507 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1503), 0f)) / max((_e1507 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1514 = (*st_1);
                            if (_e1514 == 7i) {
                                let _e1516 = seed_3;
                                param_338 = _e1516;
                                param_339 = 1f;
                                let _e1517 = frHv_u0028_f1_u003b_f1_u003b((&param_338), (&param_339));
                                v0_1 = _e1517;
                                let _e1518 = seed_3;
                                param_340 = _e1518;
                                param_341 = 2f;
                                let _e1519 = frHv_u0028_f1_u003b_f1_u003b((&param_340), (&param_341));
                                v1_1 = _e1519;
                                let _e1520 = seed_3;
                                param_342 = _e1520;
                                param_343 = 3f;
                                let _e1521 = frHv_u0028_f1_u003b_f1_u003b((&param_342), (&param_343));
                                v2_1 = _e1521;
                                let _e1522 = seed_3;
                                param_344 = _e1522;
                                param_345 = 4f;
                                let _e1523 = frHv_u0028_f1_u003b_f1_u003b((&param_344), (&param_345));
                                v3_1 = _e1523;
                                let _e1524 = seed_3;
                                param_346 = _e1524;
                                param_347 = 5f;
                                let _e1525 = frHv_u0028_f1_u003b_f1_u003b((&param_346), (&param_347));
                                v4_1 = _e1525;
                                let _e1526 = v2_1;
                                if (_e1526 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1528 = v2_1;
                                    if (_e1528 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1530 = v2_1;
                                        local_11 = select(3i, 2i, (_e1530 < 0.78f));
                                    }
                                    let _e1533 = local_11;
                                    local_10 = _e1533;
                                }
                                let _e1534 = local_10;
                                tm = _e1534;
                                let _e1535 = (*T_2);
                                let _e1536 = v0_1;
                                bk_1 = (_e1535 * mix(0.45f, 0.85f, _e1536));
                                let _e1539 = bk_1;
                                let _e1540 = tm;
                                if (_e1540 == 0i) {
                                    let _e1542 = (*T_2);
                                    let _e1544 = v1_1;
                                    local_12 = ((_e1542 * 0.15f) * _e1544);
                                } else {
                                    let _e1546 = (*T_2);
                                    let _e1547 = v1_1;
                                    local_12 = (_e1546 * mix(0.62f, 0.95f, _e1547));
                                }
                                let _e1550 = local_12;
                                bkB = (_e1539 + _e1550);
                                let _e1552 = v3_1;
                                let _e1555 = mh;
                                let _e1559 = unnamed_1.B_P[86i];
                                let _e1561 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1552)) * _e1555) + ((_e1559 * 0.3f) * _e1561));
                                let _e1564 = p_11;
                                param_348 = _e1564;
                                let _e1565 = (*hp_1);
                                param_349 = _e1565;
                                let _e1566 = rP_1;
                                param_350 = _e1566;
                                let _e1567 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_348), (&param_349), (&param_350));
                                sdPh = _e1567;
                                let _e1568 = p_11;
                                let _e1569 = (*T_2);
                                let _e1573 = seed_3;
                                param_351 = ((_e1568 / vec2((_e1569 * 0.5f))) + vec2(_e1573));
                                let _e1576 = frFbm_u0028_vf2_u003b((&param_351));
                                let _e1578 = p_11;
                                let _e1579 = (*T_2);
                                let _e1583 = seed_3;
                                param_352 = ((_e1578 / vec2((_e1579 * 0.08f))) + vec2(_e1583));
                                let _e1586 = frN_u0028_vf2_u003b((&param_352));
                                nP_1 = ((_e1576 * 0.7f) + (_e1586 * 0.3f));
                                let _e1589 = sdPh;
                                let _e1590 = nP_1;
                                let _e1591 = (*T_2);
                                let _e1594 = rough;
                                sdP_1 = (_e1589 + (((_e1590 * _e1591) * 0.07f) * (0.3f + (_e1594 * 1.4f))));
                                let _e1599 = aa;
                                param_353 = -(_e1599);
                                let _e1601 = aa;
                                param_354 = _e1601;
                                let _e1602 = sdP_1;
                                param_355 = _e1602;
                                let _e1603 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_353), (&param_354), (&param_355));
                                cov_1 = (1f - _e1603);
                                let _e1605 = (*hp_1);
                                let _e1606 = bk_1;
                                let _e1607 = bk_1;
                                let _e1608 = bkB;
                                hpB = (_e1605 + vec2<f32>(_e1606, ((_e1607 + _e1608) * 0.5f)));
                                let _e1613 = bk_1;
                                let _e1614 = bkB;
                                cB = vec2<f32>(0f, ((_e1613 - _e1614) * 0.5f));
                                let _e1618 = p_11;
                                let _e1619 = cB;
                                let _e1621 = bk_1;
                                let _e1622 = v3_1;
                                param_356 = (_e1618 - _e1619);
                                let _e1625 = hpB;
                                param_357 = _e1625;
                                param_358 = (_e1621 * mix(0.5f, 1.8f, _e1622));
                                let _e1626 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_356), (&param_357), (&param_358));
                                sdB_1 = _e1626;
                                let _e1627 = p_11;
                                let _e1628 = (*T_2);
                                let _e1632 = seed_3;
                                param_359 = (((_e1627 / vec2((_e1628 * 0.9f))) + vec2((_e1632 * 1.3f))) + vec2(5f));
                                let _e1638 = frFbm_u0028_vf2_u003b((&param_359));
                                let _e1640 = (*T_2);
                                let _e1643 = rough;
                                let _e1646 = p_11;
                                let _e1647 = (*T_2);
                                let _e1651 = seed_3;
                                param_360 = (((_e1646 / vec2((_e1647 * 0.12f))) + vec2(_e1651)) + vec2(11f));
                                let _e1656 = frN_u0028_vf2_u003b((&param_360));
                                let _e1658 = (*T_2);
                                let _e1662 = sdB_1;
                                sdB_1 = (_e1662 + (((((_e1638 - 0.5f) * _e1640) * 0.22f) * (0.3f + _e1643)) + (((_e1656 - 0.5f) * _e1658) * 0.05f)));
                                let _e1664 = aa;
                                param_361 = -(_e1664);
                                let _e1666 = aa;
                                param_362 = _e1666;
                                let _e1667 = sdB_1;
                                param_363 = _e1667;
                                let _e1668 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_361), (&param_362), (&param_363));
                                blk_1 = (1f - _e1668);
                                let _e1670 = v4_1;
                                let _e1672 = p_11;
                                let _e1673 = (*T_2);
                                let _e1677 = seed_3;
                                param_364 = ((_e1672 / vec2((_e1673 * 0.3f))) + vec2((_e1677 * 2f)));
                                let _e1681 = frN_u0028_vf2_u003b((&param_364));
                                param_365 = mix(0.95f, 0.72f, _e1670);
                                param_366 = 0.94f;
                                param_367 = _e1681;
                                let _e1682 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_365), (&param_366), (&param_367));
                                let _e1683 = (*T_2);
                                param_368 = (-(_e1683) * 0.25f);
                                param_369 = 0f;
                                let _e1686 = sdB_1;
                                param_370 = _e1686;
                                let _e1687 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_368), (&param_369), (&param_370));
                                nib = (_e1682 * _e1687);
                                let _e1689 = nib;
                                let _e1691 = blk_1;
                                blk_1 = (_e1691 * (1f - _e1689));
                                let _e1693 = col_1;
                                let _e1694 = shadow;
                                let _e1698 = blk_1;
                                fc = mix((_e1693 * (1f - (_e1694 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1698));
                                let _e1701 = seed_3;
                                param_371 = _e1701;
                                param_372 = 6f;
                                let _e1702 = frHv_u0028_f1_u003b_f1_u003b((&param_371), (&param_372));
                                mir = (_e1702 > 0.5f);
                                let _e1704 = mir;
                                if _e1704 {
                                    let _e1706 = (*hp_1)[0u];
                                    let _e1709 = p_11[0u];
                                    local_13 = ((_e1706 * 0.94f) - _e1709);
                                } else {
                                    let _e1712 = p_11[0u];
                                    let _e1714 = (*hp_1)[0u];
                                    local_13 = (_e1712 + (_e1714 * 0.94f));
                                }
                                let _e1717 = local_13;
                                run = _e1717;
                                txt = 0f;
                                let _e1718 = tm;
                                if (_e1718 == 3i) {
                                    let _e1720 = bkB;
                                    h_6 = (_e1720 * 0.16f);
                                    let _e1722 = run;
                                    let _e1724 = p_11[1u];
                                    let _e1726 = (*hp_1)[1u];
                                    let _e1727 = bkB;
                                    param_373 = 0i;
                                    param_374 = vec2<f32>(_e1722, (_e1724 + (_e1726 + (_e1727 * 0.36f))));
                                    let _e1732 = h_6;
                                    param_375 = _e1732;
                                    let _e1733 = (*txtW);
                                    param_376 = _e1733;
                                    let _e1734 = (*zoom_2);
                                    param_377 = _e1734;
                                    let _e1735 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_373), (&param_374), (&param_375), (&param_376), (&param_377));
                                    t0_ = _e1735;
                                    let _e1736 = run;
                                    let _e1738 = p_11[1u];
                                    let _e1740 = (*hp_1)[1u];
                                    let _e1741 = bkB;
                                    param_378 = 2i;
                                    param_379 = vec2<f32>(_e1736, (_e1738 + (_e1740 + (_e1741 * 0.7f))));
                                    let _e1746 = h_6;
                                    param_380 = _e1746;
                                    let _e1747 = (*txtW);
                                    param_381 = _e1747;
                                    let _e1748 = (*zoom_2);
                                    param_382 = _e1748;
                                    let _e1749 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_378), (&param_379), (&param_380), (&param_381), (&param_382));
                                    t2_1 = _e1749;
                                    let _e1750 = t0_;
                                    let _e1751 = t2_1;
                                    txt = max(_e1750, _e1751);
                                } else {
                                    let _e1753 = tm;
                                    if (_e1753 == 1i) {
                                        let _e1755 = run;
                                        let _e1757 = p_11[1u];
                                        let _e1759 = (*hp_1)[1u];
                                        let _e1760 = bkB;
                                        let _e1765 = bkB;
                                        param_383 = 0i;
                                        param_384 = vec2<f32>(_e1755, (_e1757 + (_e1759 + (_e1760 * 0.62f))));
                                        param_385 = (_e1765 * 0.24f);
                                        let _e1767 = (*txtW);
                                        param_386 = _e1767;
                                        let _e1768 = (*zoom_2);
                                        param_387 = _e1768;
                                        let _e1769 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_383), (&param_384), (&param_385), (&param_386), (&param_387));
                                        txt = _e1769;
                                    } else {
                                        let _e1770 = tm;
                                        if (_e1770 == 2i) {
                                            let _e1772 = run;
                                            let _e1774 = p_11[1u];
                                            let _e1776 = (*hp_1)[1u];
                                            let _e1777 = bkB;
                                            let _e1782 = bkB;
                                            param_388 = 2i;
                                            param_389 = vec2<f32>(_e1772, (_e1774 + (_e1776 + (_e1777 * 0.62f))));
                                            param_390 = (_e1782 * 0.24f);
                                            let _e1784 = (*txtW);
                                            param_391 = _e1784;
                                            let _e1785 = (*zoom_2);
                                            param_392 = _e1785;
                                            let _e1786 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_388), (&param_389), (&param_390), (&param_391), (&param_392));
                                            txt = _e1786;
                                        }
                                    }
                                }
                                let _e1787 = fc;
                                let _e1788 = (*txtC);
                                let _e1789 = txt;
                                let _e1790 = blk_1;
                                let _e1793 = p_11[0u];
                                let _e1796 = (*hp_1)[0u];
                                fc = mix(_e1787, _e1788, vec3((((_e1789 * _e1790) * step(abs(_e1793), (_e1796 * 0.97f))) * 0.9f)));
                                let _e1803 = sdP_1;
                                let _e1807 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1803), 0f)) / max((_e1807 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1813 = (*st_1);
                                if (_e1813 == 8i) {
                                    let _e1815 = seed_3;
                                    param_393 = _e1815;
                                    param_394 = 1f;
                                    let _e1816 = frHv_u0028_f1_u003b_f1_u003b((&param_393), (&param_394));
                                    r0_ = _e1816;
                                    let _e1817 = seed_3;
                                    param_395 = _e1817;
                                    param_396 = 2f;
                                    let _e1818 = frHv_u0028_f1_u003b_f1_u003b((&param_395), (&param_396));
                                    r1_ = _e1818;
                                    let _e1819 = seed_3;
                                    param_397 = _e1819;
                                    param_398 = 3f;
                                    let _e1820 = frHv_u0028_f1_u003b_f1_u003b((&param_397), (&param_398));
                                    r2_ = _e1820;
                                    let _e1821 = seed_3;
                                    param_399 = _e1821;
                                    param_400 = 4f;
                                    let _e1822 = frHv_u0028_f1_u003b_f1_u003b((&param_399), (&param_400));
                                    r3_ = _e1822;
                                    let _e1823 = seed_3;
                                    param_401 = _e1823;
                                    param_402 = 5f;
                                    let _e1824 = frHv_u0028_f1_u003b_f1_u003b((&param_401), (&param_402));
                                    r4_1 = _e1824;
                                    let _e1825 = seed_3;
                                    param_403 = _e1825;
                                    param_404 = 6f;
                                    let _e1826 = frHv_u0028_f1_u003b_f1_u003b((&param_403), (&param_404));
                                    r5_ = _e1826;
                                    let _e1827 = r0_;
                                    if (_e1827 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1829 = r0_;
                                        local_14 = select(2i, 1i, (_e1829 < 0.8f));
                                    }
                                    let _e1832 = local_14;
                                    sideMode = _e1832;
                                    let _e1833 = r1_;
                                    ci = i32(floor((_e1833 * 4f)));
                                    let _e1837 = ci;
                                    if (_e1837 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1839 = ci;
                                        if (_e1839 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1841 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1841 == 2i)));
                                        }
                                        let _e1845 = local_16;
                                        local_15 = _e1845;
                                    }
                                    let _e1846 = local_15;
                                    gc_1 = _e1846;
                                    let _e1847 = ci;
                                    if (_e1847 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1849 = ci;
                                        if (_e1849 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1851 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1851 == 2i)));
                                        }
                                        let _e1855 = local_18;
                                        local_17 = _e1855;
                                    }
                                    let _e1856 = local_17;
                                    lc = _e1856;
                                    let _e1857 = (*T_2);
                                    let _e1858 = r2_;
                                    bk_2 = (_e1857 * mix(0.3f, 0.75f, _e1858));
                                    let _e1861 = r3_;
                                    let _e1864 = mh;
                                    let _e1868 = unnamed_1.B_P[86i];
                                    let _e1870 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1861)) * _e1864) + ((_e1868 * 0.3f) * _e1870));
                                    let _e1873 = p_11;
                                    param_405 = _e1873;
                                    let _e1874 = (*hp_1);
                                    param_406 = _e1874;
                                    let _e1875 = rP_2;
                                    param_407 = _e1875;
                                    let _e1876 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_405), (&param_406), (&param_407));
                                    let _e1877 = p_11;
                                    let _e1878 = (*T_2);
                                    let _e1882 = seed_3;
                                    param_408 = ((_e1877 / vec2((_e1878 * 0.5f))) + vec2(_e1882));
                                    let _e1885 = frFbm_u0028_vf2_u003b((&param_408));
                                    let _e1886 = (*T_2);
                                    let _e1889 = rough;
                                    sdP_2 = (_e1876 + (((_e1885 * _e1886) * 0.03f) * (0.3f + _e1889)));
                                    let _e1893 = aa;
                                    param_409 = -(_e1893);
                                    let _e1895 = aa;
                                    param_410 = _e1895;
                                    let _e1896 = sdP_2;
                                    param_411 = _e1896;
                                    let _e1897 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_409), (&param_410), (&param_411));
                                    cov_1 = (1f - _e1897);
                                    let _e1899 = (*hp_1);
                                    let _e1900 = bk_2;
                                    let _e1903 = rP_2;
                                    let _e1904 = bk_2;
                                    let _e1906 = p_11;
                                    param_412 = _e1906;
                                    param_413 = (_e1899 + vec2(_e1900));
                                    param_414 = (_e1903 + _e1904);
                                    let _e1907 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_412), (&param_413), (&param_414));
                                    let _e1908 = p_11;
                                    let _e1909 = (*T_2);
                                    let _e1913 = seed_3;
                                    param_415 = ((_e1908 / vec2((_e1909 * 0.8f))) + vec2((_e1913 * 1.3f)));
                                    let _e1917 = frFbm_u0028_vf2_u003b((&param_415));
                                    let _e1919 = (*T_2);
                                    let _e1922 = rough;
                                    sdB_2 = (_e1907 + ((((_e1917 - 0.5f) * _e1919) * 0.18f) * (0.3f + _e1922)));
                                    let _e1926 = aa;
                                    param_416 = -(_e1926);
                                    let _e1928 = aa;
                                    param_417 = _e1928;
                                    let _e1929 = sdB_2;
                                    param_418 = _e1929;
                                    let _e1930 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_416), (&param_417), (&param_418));
                                    blk_2 = (1f - _e1930);
                                    let _e1932 = col_1;
                                    let _e1933 = shadow;
                                    let _e1937 = blk_2;
                                    fc = mix((_e1932 * (1f - (_e1933 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1937));
                                    let _e1941 = (*hp_1)[1u];
                                    let _e1942 = r4_1;
                                    per_1 = (_e1941 * mix(0.3f, 0.6f, _e1942));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_12 = 0i;
                                    loop {
                                        let _e1945 = i_12;
                                        if (_e1945 < 2i) {
                                            let _e1947 = sideMode;
                                            let _e1948 = (_e1947 == 1i);
                                            phi_2541_ = _e1948;
                                            if !(_e1948) {
                                                let _e1950 = sideMode;
                                                let _e1952 = i_12;
                                                phi_2541_ = ((_e1950 == 0i) && (_e1952 == 0i));
                                            }
                                            let _e1956 = phi_2541_;
                                            phi_2550_ = _e1956;
                                            if !(_e1956) {
                                                let _e1958 = sideMode;
                                                let _e1960 = i_12;
                                                phi_2550_ = ((_e1958 == 2i) && (_e1960 == 1i));
                                            }
                                            let _e1964 = phi_2550_;
                                            on = _e1964;
                                            let _e1965 = on;
                                            if !(_e1965) {
                                                continue;
                                            }
                                            let _e1967 = i_12;
                                            fi_2 = f32(_e1967);
                                            let _e1969 = i_12;
                                            if (_e1969 == 0i) {
                                                let _e1972 = p_11[0u];
                                                let _e1974 = (*hp_1)[0u];
                                                local_19 = -((_e1972 + _e1974));
                                            } else {
                                                let _e1978 = p_11[0u];
                                                let _e1980 = (*hp_1)[0u];
                                                local_19 = (_e1978 - _e1980);
                                            }
                                            let _e1982 = local_19;
                                            xo = _e1982;
                                            let _e1984 = p_11[1u];
                                            let _e1986 = (*hp_1)[1u];
                                            let _e1988 = per_1;
                                            let _e1990 = seed_3;
                                            let _e1991 = fi_2;
                                            param_419 = vec2<f32>(_e1990, (1f + (_e1991 * 5f)));
                                            let _e1995 = frN_u0028_vf2_u003b((&param_419));
                                            let _e1998 = fi_2;
                                            ph = fract(((((_e1984 + _e1986) / _e1988) + (0.3f * _e1995)) + (_e1998 * 0.37f)));
                                            param_420 = 0.08f;
                                            param_421 = 0.2f;
                                            let _e2002 = ph;
                                            param_422 = _e2002;
                                            let _e2003 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_420), (&param_421), (&param_422));
                                            param_423 = 0.55f;
                                            param_424 = 0.7f;
                                            let _e2004 = ph;
                                            param_425 = _e2004;
                                            let _e2005 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_423), (&param_424), (&param_425));
                                            pat = (_e2003 * (1f - _e2005));
                                            let _e2008 = p_11;
                                            let _e2009 = (*T_2);
                                            let _e2014 = seed_3;
                                            let _e2017 = fi_2;
                                            param_426 = (((_e2008 / vec2(max((_e2009 * 0.15f), 1f))) + vec2(_e2014)) + vec2((_e2017 * 3f)));
                                            let _e2021 = frN_u0028_vf2_u003b((&param_426));
                                            nn = (0.65f + (0.35f * _e2021));
                                            let _e2024 = xo;
                                            let _e2025 = bk_2;
                                            let _e2030 = bk_2;
                                            let _e2035 = pat;
                                            let _e2037 = nn;
                                            g_1 = ((exp((-(abs((_e2024 + (_e2025 * 0.15f)))) / ((_e2030 * 0.9f) + 1f))) * _e2035) * _e2037);
                                            let _e2039 = gOutT;
                                            let _e2040 = g_1;
                                            let _e2041 = aa;
                                            param_427 = -(_e2041);
                                            let _e2043 = aa;
                                            param_428 = _e2043;
                                            let _e2044 = xo;
                                            param_429 = _e2044;
                                            let _e2045 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_427), (&param_428), (&param_429));
                                            gOutT = max(_e2039, (_e2040 * _e2045));
                                            let _e2048 = gInT;
                                            let _e2049 = g_1;
                                            let _e2050 = aa;
                                            param_430 = -(_e2050);
                                            let _e2052 = aa;
                                            param_431 = _e2052;
                                            let _e2053 = xo;
                                            param_432 = _e2053;
                                            let _e2054 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_430), (&param_431), (&param_432));
                                            gInT = max(_e2048, ((_e2049 * (1f - _e2054)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2059 = i_12;
                                            i_12 = (_e2059 + 1i);
                                        }
                                    }
                                    let _e2061 = fc;
                                    let _e2062 = gc_1;
                                    let _e2063 = gOutT;
                                    let _e2066 = blk_2;
                                    fc = mix(_e2061, _e2062, vec3((clamp((_e2063 * 0.95f), 0f, 1f) * _e2066)));
                                    let _e2070 = sdP_2;
                                    let _e2074 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2070), 0f)) / max((_e2074 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2080 = A_2;
                                    param_433 = _e2080;
                                    let _e2081 = C_1;
                                    param_434 = _e2081;
                                    let _e2082 = a1_;
                                    param_435 = _e2082;
                                    param_436 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_433), (&param_434), (&param_435), (&param_436));
                                    let _e2083 = param_433;
                                    A_2 = _e2083;
                                    let _e2084 = param_434;
                                    C_1 = _e2084;
                                    let _e2085 = A_2;
                                    param_437 = _e2085;
                                    let _e2086 = C_1;
                                    param_438 = _e2086;
                                    let _e2087 = gInT;
                                    param_439 = _e2087;
                                    let _e2088 = gc_1;
                                    param_440 = _e2088;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_437), (&param_438), (&param_439), (&param_440));
                                    let _e2089 = param_437;
                                    A_2 = _e2089;
                                    let _e2090 = param_438;
                                    C_1 = _e2090;
                                    let _e2091 = r5_;
                                    if (_e2091 > 0.45f) {
                                        let _e2093 = r5_;
                                        cx = select(-1f, 1f, (_e2093 > 0.72f));
                                        let _e2096 = r5_;
                                        let _e2098 = r5_;
                                        cy = select(-1f, 1f, ((_e2096 > 0.58f) && (_e2098 < 0.86f)));
                                        let _e2102 = cx;
                                        let _e2103 = cy;
                                        let _e2105 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2102, _e2103) * _e2105);
                                        let _e2107 = p_11;
                                        let _e2108 = cc_1;
                                        let _e2111 = mh;
                                        dl_2 = max((length((_e2107 - _e2108)) / (_e2111 * 0.5f)), 0.000001f);
                                        let _e2115 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2115, 1.6f))));
                                        let _e2120 = A_2;
                                        param_441 = _e2120;
                                        let _e2121 = C_1;
                                        param_442 = _e2121;
                                        let _e2122 = lk;
                                        param_443 = _e2122;
                                        let _e2123 = lc;
                                        param_444 = _e2123;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_441), (&param_442), (&param_443), (&param_444));
                                        let _e2124 = param_441;
                                        A_2 = _e2124;
                                        let _e2125 = param_442;
                                        C_1 = _e2125;
                                    }
                                    let _e2126 = A_2;
                                    innerA = _e2126;
                                    let _e2127 = C_1;
                                    innerC = _e2127;
                                } else {
                                    let _e2128 = (*st_1);
                                    if (_e2128 == 9i) {
                                        let _e2131 = (*outSize_4)[1u];
                                        let _e2133 = (*outSize_4)[0u];
                                        pt = (_e2131 > _e2133);
                                        let _e2135 = pt;
                                        if _e2135 {
                                            let _e2136 = p_11;
                                            local_20 = _e2136.yx;
                                        } else {
                                            let _e2138 = p_11;
                                            local_20 = _e2138;
                                        }
                                        let _e2139 = local_20;
                                        pq = _e2139;
                                        let _e2140 = pt;
                                        if _e2140 {
                                            let _e2141 = (*hp_1);
                                            local_21 = _e2141.yx;
                                        } else {
                                            let _e2143 = (*hp_1);
                                            local_21 = _e2143;
                                        }
                                        let _e2144 = local_21;
                                        hq = _e2144;
                                        let _e2145 = pt;
                                        if _e2145 {
                                            let _e2146 = (*cv_1);
                                            local_22 = _e2146.yx;
                                        } else {
                                            let _e2148 = (*cv_1);
                                            local_22 = _e2148;
                                        }
                                        let _e2149 = local_22;
                                        Cq = (_e2149 * 0.5f);
                                        let _e2151 = seed_3;
                                        param_445 = _e2151;
                                        param_446 = 1f;
                                        let _e2152 = frHv_u0028_f1_u003b_f1_u003b((&param_445), (&param_446));
                                        s0_1 = _e2152;
                                        let _e2153 = seed_3;
                                        param_447 = _e2153;
                                        param_448 = 2f;
                                        let _e2154 = frHv_u0028_f1_u003b_f1_u003b((&param_447), (&param_448));
                                        s1_ = _e2154;
                                        let _e2155 = seed_3;
                                        param_449 = _e2155;
                                        param_450 = 3f;
                                        let _e2156 = frHv_u0028_f1_u003b_f1_u003b((&param_449), (&param_450));
                                        s2_ = _e2156;
                                        let _e2157 = seed_3;
                                        param_451 = _e2157;
                                        param_452 = 4f;
                                        let _e2158 = frHv_u0028_f1_u003b_f1_u003b((&param_451), (&param_452));
                                        s3_ = _e2158;
                                        let _e2159 = seed_3;
                                        param_453 = _e2159;
                                        param_454 = 5f;
                                        let _e2160 = frHv_u0028_f1_u003b_f1_u003b((&param_453), (&param_454));
                                        s4_ = _e2160;
                                        let _e2161 = s0_1;
                                        let _e2164 = mh;
                                        let _e2168 = unnamed_1.B_P[86i];
                                        let _e2170 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2161)) * _e2164) + ((_e2168 * 0.3f) * _e2170));
                                        let _e2173 = p_11;
                                        param_455 = _e2173;
                                        let _e2174 = (*hp_1);
                                        param_456 = _e2174;
                                        let _e2175 = rP_3;
                                        param_457 = _e2175;
                                        let _e2176 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_455), (&param_456), (&param_457));
                                        sd = _e2176;
                                        let _e2177 = aa;
                                        param_458 = -(_e2177);
                                        let _e2179 = aa;
                                        param_459 = _e2179;
                                        let _e2180 = sd;
                                        param_460 = _e2180;
                                        let _e2181 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_458), (&param_459), (&param_460));
                                        cov_1 = (1f - _e2181);
                                        let _e2184 = Cq[1u];
                                        let _e2186 = hq[1u];
                                        let _e2188 = (*T_2);
                                        band_1 = min((_e2184 - _e2186), (_e2188 * 1.9f));
                                        let _e2191 = col_1;
                                        fc = _e2191;
                                        let _e2192 = band_1;
                                        let _e2193 = s1_;
                                        pitch = (_e2192 * mix(1f, 1.28f, _e2193));
                                        let _e2197 = pq[0u];
                                        let _e2198 = pitch;
                                        k_10 = floor(((_e2197 / _e2198) + 0.5f));
                                        let _e2203 = pq[0u];
                                        let _e2204 = k_10;
                                        let _e2205 = pitch;
                                        lx = (_e2203 - (_e2204 * _e2205));
                                        let _e2209 = pq[1u];
                                        let _e2212 = hq[1u];
                                        let _e2213 = band_1;
                                        ly = (abs(_e2209) - (_e2212 + (_e2213 * 0.42f)));
                                        let _e2217 = pitch;
                                        let _e2218 = s2_;
                                        let _e2221 = band_1;
                                        let _e2222 = s2_;
                                        holeHp = vec2<f32>((_e2217 * mix(0.24f, 0.34f, _e2218)), (_e2221 * mix(0.17f, 0.22f, _e2222)));
                                        let _e2226 = lx;
                                        let _e2227 = ly;
                                        let _e2229 = band_1;
                                        let _e2230 = s3_;
                                        param_461 = vec2<f32>(_e2226, _e2227);
                                        let _e2233 = holeHp;
                                        param_462 = _e2233;
                                        param_463 = (_e2229 * mix(0.03f, 0.12f, _e2230));
                                        let _e2234 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_461), (&param_462), (&param_463));
                                        hole = _e2234;
                                        let _e2236 = hq[1u];
                                        let _e2238 = pq[1u];
                                        inBandZ = step(_e2236, abs(_e2238));
                                        let _e2241 = fc;
                                        let _e2242 = aa;
                                        param_464 = -(_e2242);
                                        let _e2244 = aa;
                                        param_465 = _e2244;
                                        let _e2245 = hole;
                                        param_466 = _e2245;
                                        let _e2246 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_464), (&param_465), (&param_466));
                                        let _e2248 = inBandZ;
                                        fc = mix(_e2241, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2246) * _e2248)));
                                        let _e2252 = s4_;
                                        mir_1 = (_e2252 > 0.5f);
                                        let _e2254 = seed_3;
                                        param_467 = _e2254;
                                        param_468 = 6f;
                                        let _e2255 = frHv_u0028_f1_u003b_f1_u003b((&param_467), (&param_468));
                                        sw_1 = (_e2255 > 0.5f);
                                        let _e2257 = band_1;
                                        h_7 = (_e2257 * 0.15f);
                                        let _e2260 = hq[1u];
                                        let _e2261 = band_1;
                                        yl = (_e2260 + (_e2261 * 0.8f));
                                        let _e2264 = mir_1;
                                        if _e2264 {
                                            let _e2266 = hq[0u];
                                            let _e2269 = pq[0u];
                                            local_23 = ((_e2266 * 0.9f) - _e2269);
                                        } else {
                                            let _e2272 = pq[0u];
                                            let _e2274 = hq[0u];
                                            local_23 = (_e2272 + (_e2274 * 0.9f));
                                        }
                                        let _e2277 = local_23;
                                        run_1 = _e2277;
                                        let _e2278 = sw_1;
                                        let _e2280 = run_1;
                                        let _e2282 = pq[1u];
                                        let _e2284 = yl;
                                        param_469 = select(0i, 1i, _e2278);
                                        param_470 = vec2<f32>(_e2280, (abs(_e2282) - _e2284));
                                        let _e2287 = h_7;
                                        param_471 = _e2287;
                                        let _e2288 = (*txtW);
                                        param_472 = _e2288;
                                        let _e2289 = (*zoom_2);
                                        param_473 = _e2289;
                                        let _e2290 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_469), (&param_470), (&param_471), (&param_472), (&param_473));
                                        top = _e2290;
                                        let _e2291 = sw_1;
                                        let _e2293 = run_1;
                                        let _e2295 = pq[1u];
                                        let _e2297 = yl;
                                        param_474 = select(1i, 0i, _e2291);
                                        param_475 = vec2<f32>(_e2293, (abs(_e2295) - _e2297));
                                        let _e2300 = h_7;
                                        param_476 = _e2300;
                                        let _e2301 = (*txtW);
                                        param_477 = _e2301;
                                        let _e2302 = (*zoom_2);
                                        param_478 = _e2302;
                                        let _e2303 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_474), (&param_475), (&param_476), (&param_477), (&param_478));
                                        bot = _e2303;
                                        let _e2305 = pq[1u];
                                        let _e2307 = top;
                                        let _e2308 = bot;
                                        txt_1 = select(_e2308, _e2307, (_e2305 > 0f));
                                        let _e2310 = fc;
                                        let _e2311 = (*txtC);
                                        let _e2312 = txt_1;
                                        let _e2313 = inBandZ;
                                        let _e2316 = pq[0u];
                                        let _e2319 = hq[0u];
                                        fc = mix(_e2310, _e2311, vec3((((_e2312 * _e2313) * step(abs(_e2316), (_e2319 * 0.96f))) * 0.92f)));
                                        let _e2326 = sd;
                                        let _e2330 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2326), 0f)) / max((_e2330 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2336 = shadow;
                                        let _e2338 = fc;
                                        fc = (_e2338 * (1f - _e2336));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2340 = cov_1;
    aOut = (1f - _e2340);
    let _e2342 = cov_1;
    let _e2343 = innerA;
    aIn = (_e2342 * _e2343);
    let _e2345 = aOut;
    let _e2346 = aIn;
    a_14 = (_e2345 + _e2346);
    let _e2348 = a_14;
    if (_e2348 > 0.0001f) {
        let _e2350 = fc;
        let _e2351 = aOut;
        let _e2353 = innerC;
        let _e2354 = aIn;
        let _e2357 = a_14;
        local_24 = (((_e2350 * _e2351) + (_e2353 * _e2354)) / vec3(_e2357));
    } else {
        let _e2360 = fc;
        local_24 = _e2360;
    }
    let _e2361 = local_24;
    rgb_2 = _e2361;
    let _e2362 = rgb_2;
    let _e2363 = a_14;
    return vec4<f32>(_e2362.x, _e2362.y, _e2362.z, _e2363);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_2: ptr<function, vec2<f32>>, g_2: ptr<function, FrameGeo>, outSize_5: ptr<function, vec2<f32>>, zoom_3: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_479: vec2<f32>;
    var param_480: vec2<f32>;
    var param_481: vec2<f32>;
    var param_482: f32;
    var param_483: i32;
    var param_484: vec2<f32>;
    var param_485: vec2<f32>;
    var param_486: f32;
    var param_487: vec4<f32>;
    var param_488: vec3<f32>;

    let _e508 = (*dO_2);
    param_479 = _e508;
    let _e510 = (*g_2).cen;
    param_480 = _e510;
    let _e512 = (*g_2).hp;
    param_481 = _e512;
    let _e514 = (*g_2).T;
    param_482 = _e514;
    let _e516 = (*g_2).st;
    param_483 = _e516;
    let _e517 = (*outSize_5);
    param_484 = _e517;
    let _e519 = (*g_2).cv;
    param_485 = _e519;
    let _e520 = (*zoom_3);
    param_486 = _e520;
    let _e521 = (*txtW_1);
    param_487 = _e521;
    let _e522 = (*txtC_1);
    param_488 = _e522;
    let _e523 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_479), (&param_480), (&param_481), (&param_482), (&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488));
    return _e523;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e496 = (*st_2);
    if (_e496 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e498 = (*st_2);
        if (_e498 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e500 = (*st_2);
            if (_e500 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e502 = (*st_2);
                if (_e502 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e504 = (*st_2);
                    if (_e504 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e506 = (*st_2);
                        if (_e506 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e508 = (*st_2);
                            if (_e508 == 9i) {
                                let _e510 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e510));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e513 = m_6;
    let _e514 = (*T_3);
    return (_e513 * _e514);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_6: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_3: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_489: i32;
    var param_490: f32;
    var param_491: bool;
    var scx: f32;
    var scy: f32;
    var local_25: f32;
    var phi_598_: bool;
    var phi_668_: bool;

    let _e504 = (*enabled);
    phi_598_ = _e504;
    if _e504 {
        let _e507 = unnamed_1.B_P[80i];
        phi_598_ = (_e507 > 0.5f);
    }
    let _e510 = phi_598_;
    g_3.on = _e510;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e517 = (*outSize_6);
    g_3.cv = _e517;
    let _e520 = g_3.on;
    if !(_e520) {
        let _e522 = g_3;
        return _e522;
    }
    let _e525 = unnamed_1.B_P[82i];
    eq = (_e525 > 0.5f);
    let _e529 = unnamed_1.B_P[80i];
    g_3.st = i32((_e529 + 0.5f));
    let _e534 = (*outSize_6)[0u];
    let _e536 = (*outSize_6)[1u];
    let _e540 = unnamed_1.B_P[81i];
    g_3.T = (min(_e534, _e536) * (0.012f + (0.2f * _e540)));
    let _e546 = (*outSize_6)[1u];
    let _e548 = (*outSize_6)[0u];
    let _e551 = g_3.st;
    param_489 = _e551;
    let _e553 = g_3.T;
    param_490 = _e553;
    param_491 = (_e546 > _e548);
    let _e554 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_489), (&param_490), (&param_491));
    mg = _e554;
    let _e555 = eq;
    if _e555 {
        let _e556 = (*canvasSize);
        g_3.cv = _e556;
        let _e559 = (*canvasSize)[0u];
        let _e560 = (_e559 < 0.5f);
        phi_668_ = _e560;
        if !(_e560) {
            let _e563 = (*canvasSize)[1u];
            phi_668_ = (_e563 < 0.5f);
        }
        let _e566 = phi_668_;
        if _e566 {
            let _e568 = (*outSize_6)[0u];
            let _e570 = mg[0u];
            let _e574 = (*outSize_6)[1u];
            let _e576 = mg[1u];
            let _e579 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e568 + (2f * _e570)), ((_e574 + _e576) + _e579)) + vec2(0.5f)));
        }
    }
    let _e587 = (*outSize_6)[0u];
    let _e589 = mg[0u];
    let _e593 = (*outSize_6)[0u];
    scx = ((_e587 - (2f * _e589)) / _e593);
    let _e596 = (*outSize_6)[1u];
    let _e598 = mg[1u];
    let _e601 = mg[2u];
    let _e604 = (*outSize_6)[1u];
    scy = (((_e596 - _e598) - _e601) / _e604);
    let _e606 = eq;
    if _e606 {
        local_25 = 1f;
    } else {
        let _e607 = scx;
        let _e608 = scy;
        local_25 = max(min(_e607, _e608), 0.05f);
    }
    let _e611 = local_25;
    g_3.sc = _e611;
    let _e614 = mg[2u];
    let _e616 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e614 - _e616) * 0.5f));
    let _e621 = (*outSize_6);
    let _e624 = g_3.sc;
    g_3.hp = ((_e621 * 0.5f) * _e624);
    let _e627 = g_3;
    return _e627;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_7: vec2<f32>;
    var fg: FrameGeo;
    var param_492: vec2<f32>;
    var param_493: vec2<f32>;
    var param_494: bool;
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
    var param_495: vec2<f32>;
    var param_496: FrameGeo;
    var param_497: vec2<f32>;
    var param_498: f32;
    var param_499: vec4<f32>;
    var param_500: vec3<f32>;
    var param_501: vec4<f32>;
    var param_502: vec2<f32>;
    var param_503: vec2<f32>;
    var param_504: f32;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var fo_1: vec3<f32>;
    var local_27: vec3<f32>;
    var param_505: vec3<f32>;
    var param_506: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_507: vec4<f32>;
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
    var param_508: vec4<f32>;
    var param_509: vec4<f32>;
    var param_510: vec3<f32>;
    var param_511: vec2<f32>;
    var param_512: vec2<f32>;
    var param_513: vec2<f32>;
    var param_514: vec2<f32>;
    var param_515: vec4<f32>;
    var org: vec3<f32>;
    var c_20: vec3<f32>;
    var t_3: vec2<f32>;
    var bl_1: vec3<f32>;
    var param_516: vec4<f32>;
    var param_517: vec4<f32>;
    var param_518: vec4<f32>;
    var param_519: vec4<f32>;
    var lod_10: f32;
    var bl_2: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var param_520: vec3<f32>;
    var param_521: vec2<f32>;
    var param_522: vec2<f32>;
    var texLong: f32;
    var c0_: vec3<f32>;
    var bl_3: vec3<f32>;
    var param_523: vec2<f32>;
    var param_524: f32;
    var param_525: vec2<f32>;
    var param_526: f32;
    var gc_2: vec3<f32>;
    var hb_1: vec3<f32>;
    var param_527: vec2<f32>;
    var param_528: f32;
    var param_529: vec2<f32>;
    var param_530: f32;
    var d0_: vec3<f32>;
    var bd: vec3<f32>;
    var param_531: vec2<f32>;
    var param_532: f32;
    var param_533: vec2<f32>;
    var param_534: f32;
    var lbd: f32;
    var bs: vec3<f32>;
    var scr: vec3<f32>;
    var soft: vec3<f32>;
    var cl0_: vec3<f32>;
    var param_535: vec3<f32>;
    var param_536: vec2<f32>;
    var param_537: i32;
    var param_538: vec2<f32>;
    var param_539: f32;
    var param_540: f32;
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
    var param_541: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var lc2_: vec3<f32>;
    var param_542: vec3<f32>;
    var param_543: vec2<f32>;
    var param_544: vec2<f32>;
    var param_545: vec2<f32>;
    var risk: f32;
    var param_546: vec3<f32>;
    var param_547: f32;
    var param_548: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_8: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_549: vec3<f32>;
    var param_550: vec3<f32>;
    var param_551: vec3<f32>;
    var param_552: vec3<f32>;
    var param_553: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_554: vec3<f32>;
    var param_555: vec3<f32>;
    var param_556: vec3<f32>;
    var param_557: vec3<f32>;
    var param_558: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_559: vec3<f32>;
    var param_560: f32;
    var g0_: f32;
    var satM: f32;
    var k_11: f32;
    var dk_2: f32;
    var param_561: vec3<f32>;
    var param_562: vec3<f32>;
    var param_563: vec2<f32>;
    var param_564: f32;
    var param_565: vec2<f32>;
    var param_566: f32;
    var param_567: f32;
    var param_568: f32;
    var hsv: vec3<f32>;
    var param_569: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_609: f32;
    var param_610: vec3<f32>;
    var q_8: vec3<f32>;
    var lc_1: vec3<f32>;
    var o_3: vec3<f32>;
    var yo: f32;
    var cc_3: vec3<f32>;
    var co: vec3<f32>;
    var n_2: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var l2_: vec3<f32>;
    var param_611: vec3<f32>;
    var param_612: vec3<f32>;
    var param_613: vec2<f32>;
    var param_614: vec2<f32>;
    var param_615: vec2<f32>;
    var param_616: vec3<f32>;
    var param_617: f32;
    var param_618: vec3<f32>;
    var param_619: vec3<f32>;
    var param_620: f32;
    var param_621: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_622: f32;
    var hc3_: vec3<f32>;
    var param_623: f32;
    var mc3_: vec3<f32>;
    var param_624: f32;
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
    var param_625: f32;
    var param_626: i32;
    var param_627: f32;
    var param_628: i32;
    var param_629: f32;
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
    var param_630: vec2<f32>;
    var param_631: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_632: f32;
    var param_633: f32;
    var param_634: f32;
    var param_635: f32;
    var ampL: f32;
    var param_636: f32;
    var param_637: f32;
    var param_638: f32;
    var param_639: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_640: vec2<f32>;
    var param_641: f32;
    var gmode: f32;
    var local_31: f32;
    var colAmt: f32;
    var amul: f32;
    var local_32: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_7775_: bool;
    var phi_7941_: bool;
    var phi_7947_: bool;
    var phi_7953_: bool;
    var phi_7969_: bool;
    var phi_7979_: bool;
    var phi_7989_: bool;
    var phi_7999_: bool;
    var phi_8461_: bool;
    var phi_8716_: bool;
    var phi_9785_: bool;
    var phi_9793_: bool;

    let _e796 = gl_GlobalInvocationID_1;
    let _e799 = unnamed.TILE;
    gid = (_e796.xy + _e799.xy);
    let _e804 = unnamed_5.B_X.outW;
    let _e807 = unnamed_5.B_X.outH;
    outSize_7 = vec2<f32>(_e804, _e807);
    let _e811 = unnamed_5.B_X.canvasW;
    let _e814 = unnamed_5.B_X.canvasH;
    let _e818 = unnamed_5.B_X.frOn;
    let _e820 = outSize_7;
    param_492 = _e820;
    param_493 = vec2<f32>(_e811, _e814);
    param_494 = (_e818 > 0.5f);
    let _e821 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_492), (&param_493), (&param_494));
    fg = _e821;
    let _e823 = fg.cv;
    cvSize = _e823;
    let _e825 = gid[0u];
    let _e828 = cvSize[0u];
    let _e829 = (f32(_e825) >= _e828);
    phi_7775_ = _e829;
    if !(_e829) {
        let _e832 = gid[1u];
        let _e835 = cvSize[1u];
        phi_7775_ = (f32(_e832) >= _e835);
    }
    let _e838 = phi_7775_;
    if _e838 {
        return;
    }
    let _e839 = textureDimensions(T_src, 0i);
    let _e844 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e839).x)), f32(bitcast<u32>(vec2<i32>(_e844).y)));
    let _e851 = gid[0u];
    let _e855 = cvSize[0u];
    let _e859 = cvSize[1u];
    let _e862 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e851) + 0.5f) - (0.5f * _e855)), (((0.5f * _e859) - f32(_e862)) - 0.5f));
    let _e868 = fg.on;
    if _e868 {
        let _e869 = dO_3;
        let _e871 = fg.cen;
        let _e874 = fg.sc;
        local_26 = ((_e869 - _e871) / vec2(_e874));
    } else {
        let _e877 = dO_3;
        local_26 = _e877;
    }
    let _e878 = local_26;
    dU = _e878;
    let _e880 = dU[0u];
    let _e882 = dU[1u];
    dP = vec2<f32>(_e880, -(_e882));
    let _e885 = dP;
    let _e888 = unnamed_5.B_X.offX;
    let _e891 = unnamed_5.B_X.offY;
    dd = (_e885 + vec2<f32>(_e888, _e891));
    let _e894 = size_3;
    let _e898 = unnamed_5.B_X.m0_;
    let _e900 = dd[0u];
    let _e904 = unnamed_5.B_X.m1_;
    let _e906 = dd[1u];
    let _e911 = unnamed_5.B_X.m2_;
    let _e913 = dd[0u];
    let _e917 = unnamed_5.B_X.m3_;
    let _e919 = dd[1u];
    sp_3 = ((_e894 * 0.5f) + vec2<f32>(((_e898 * _e900) + (_e904 * _e906)), ((_e911 * _e913) + (_e917 * _e919))));
    let _e924 = sp_3;
    let _e925 = size_3;
    uv_10 = (_e924 / _e925);
    let _e927 = dP;
    let _e928 = outSize_7;
    fuv_5 = ((_e927 / _e928) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e933 = fg.on;
    if _e933 {
        let _e936 = unnamed_5.B_X.ftw0_;
        let _e939 = unnamed_5.B_X.ftw1_;
        let _e942 = unnamed_5.B_X.ftw2_;
        let _e946 = unnamed_5.B_X.ftc0_;
        let _e949 = unnamed_5.B_X.ftc1_;
        let _e952 = unnamed_5.B_X.ftc2_;
        let _e954 = dO_3;
        param_495 = _e954;
        let _e955 = fg;
        param_496 = _e955;
        let _e956 = outSize_7;
        param_497 = _e956;
        param_498 = 1f;
        param_499 = vec4<f32>(_e936, _e939, _e942, 1f);
        param_500 = vec3<f32>(_e946, _e949, _e952);
        let _e957 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_495), (&param_496), (&param_497), (&param_498), (&param_499), (&param_500));
        frL = _e957;
        let _e960 = unnamed_5.B_X.frEdge;
        if (_e960 > 0.5f) {
            let _e962 = frL;
            param_501 = _e962;
            let _e963 = dO_3;
            param_502 = _e963;
            let _e965 = fg.cv;
            param_503 = _e965;
            param_504 = 1f;
            let _e966 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_501), (&param_502), (&param_503), (&param_504));
            frL = _e966;
        }
    }
    let _e968 = fuv_5[0u];
    let _e969 = (_e968 >= 0f);
    phi_7941_ = _e969;
    if _e969 {
        let _e971 = fuv_5[0u];
        phi_7941_ = (_e971 <= 1f);
    }
    let _e974 = phi_7941_;
    phi_7947_ = _e974;
    if _e974 {
        let _e976 = fuv_5[1u];
        phi_7947_ = (_e976 >= 0f);
    }
    let _e979 = phi_7947_;
    phi_7953_ = _e979;
    if _e979 {
        let _e981 = fuv_5[1u];
        phi_7953_ = (_e981 <= 1f);
    }
    let _e984 = phi_7953_;
    inCrop = _e984;
    let _e985 = size_3;
    ep = (vec2(1.5f) / _e985);
    let _e988 = inCrop;
    let _e989 = !(_e988);
    phi_7969_ = _e989;
    if !(_e989) {
        let _e992 = uv_10[0u];
        let _e994 = ep[0u];
        phi_7969_ = (_e992 < -(_e994));
    }
    let _e998 = phi_7969_;
    phi_7979_ = _e998;
    if !(_e998) {
        let _e1001 = uv_10[1u];
        let _e1003 = ep[1u];
        phi_7979_ = (_e1001 < -(_e1003));
    }
    let _e1007 = phi_7979_;
    phi_7989_ = _e1007;
    if !(_e1007) {
        let _e1010 = uv_10[0u];
        let _e1012 = ep[0u];
        phi_7989_ = (_e1010 > (1f + _e1012));
    }
    let _e1016 = phi_7989_;
    phi_7999_ = _e1016;
    if !(_e1016) {
        let _e1019 = uv_10[1u];
        let _e1021 = ep[1u];
        phi_7999_ = (_e1019 > (1f + _e1021));
    }
    let _e1025 = phi_7999_;
    if _e1025 {
        let _e1027 = fg.on;
        if !(_e1027) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1029 = gid;
            let _e1032 = unnamed.TILE;
            let _e1036 = bgc;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1029) - bitcast<vec2<i32>>(_e1032.xy)), _e1036);
            return;
        }
        let _e1037 = frL;
        fo_1 = clamp(_e1037.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1040 = gid;
        let _e1043 = unnamed.TILE;
        let _e1047 = fo_1;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1040) - bitcast<vec2<i32>>(_e1043.xy)), vec4<f32>(_e1047.x, _e1047.y, _e1047.z, 1f));
        return;
    }
    let _e1053 = size_3[0u];
    let _e1055 = size_3[1u];
    maxdim = max(_e1053, _e1055);
    let _e1057 = uv_10;
    let _e1058 = textureSampleLevel(T_src, sLin, _e1057, 0f);
    param_507 = _e1058;
    let _e1059 = srcFix_u0028_vf4_u003b((&param_507));
    wide0_ = _e1059.xyz;
    let _e1061 = wide0_;
    base_1 = clamp(_e1061, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1065 = unnamed_5.B_X.r4_;
    if (_e1065 > 0.5f) {
        let _e1067 = wide0_;
        let _e1068 = base_1;
        let _e1072 = wide0_[0u];
        let _e1074 = wide0_[1u];
        let _e1076 = wide0_[2u];
        wide = (clamp((_e1067 - _e1068), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1072, min(_e1074, _e1076)))));
    }
    let _e1084 = unnamed_5.B_X.r3_;
    if (_e1084 > 0.5f) {
        let _e1086 = uv_10;
        let _e1087 = textureSampleLevel(T_personT, sLin, _e1086, 0f);
        local_28 = _e1087.x;
    } else {
        local_28 = 0f;
    }
    let _e1089 = local_28;
    pmV = _e1089;
    let _e1092 = unnamed_1.B_P[38i];
    if (_e1092 > 0f) {
        let _e1094 = fuv_5;
        dv_1 = (_e1094 - vec2(0.5f));
        let _e1099 = unnamed_1.B_P[38i];
        ak = (_e1099 * 0.012f);
        let _e1101 = base_1;
        ab_1 = _e1101;
        let _e1104 = unnamed_5.B_X.offX;
        let _e1107 = unnamed_5.B_X.offY;
        o_2 = vec2<f32>(_e1104, _e1107);
        let _e1109 = fuv_5;
        let _e1110 = dv_1;
        let _e1111 = ak;
        let _e1116 = outSize_7;
        let _e1118 = o_2;
        da = ((((_e1109 + (_e1110 * _e1111)) - vec2(0.5f)) * _e1116) + _e1118);
        let _e1120 = fuv_5;
        let _e1121 = dv_1;
        let _e1122 = ak;
        let _e1127 = outSize_7;
        let _e1129 = o_2;
        db = ((((_e1120 - (_e1121 * _e1122)) - vec2(0.5f)) * _e1127) + _e1129);
        let _e1131 = size_3;
        let _e1135 = unnamed_5.B_X.m0_;
        let _e1137 = da[0u];
        let _e1141 = unnamed_5.B_X.m1_;
        let _e1143 = da[1u];
        let _e1148 = unnamed_5.B_X.m2_;
        let _e1150 = da[0u];
        let _e1154 = unnamed_5.B_X.m3_;
        let _e1156 = da[1u];
        let _e1161 = size_3;
        ua = (((_e1131 * 0.5f) + vec2<f32>(((_e1135 * _e1137) + (_e1141 * _e1143)), ((_e1148 * _e1150) + (_e1154 * _e1156)))) / _e1161);
        let _e1163 = size_3;
        let _e1167 = unnamed_5.B_X.m0_;
        let _e1169 = db[0u];
        let _e1173 = unnamed_5.B_X.m1_;
        let _e1175 = db[1u];
        let _e1180 = unnamed_5.B_X.m2_;
        let _e1182 = db[0u];
        let _e1186 = unnamed_5.B_X.m3_;
        let _e1188 = db[1u];
        let _e1193 = size_3;
        ub = (((_e1163 * 0.5f) + vec2<f32>(((_e1167 * _e1169) + (_e1173 * _e1175)), ((_e1180 * _e1182) + (_e1186 * _e1188)))) / _e1193);
        let _e1195 = ua;
        let _e1196 = textureSampleLevel(T_src, sLin, _e1195, 0f);
        param_508 = _e1196;
        let _e1197 = srcFix_u0028_vf4_u003b((&param_508));
        ab_1[0u] = clamp(_e1197.x, 0f, 1f);
        let _e1201 = ub;
        let _e1202 = textureSampleLevel(T_src, sLin, _e1201, 0f);
        param_509 = _e1202;
        let _e1203 = srcFix_u0028_vf4_u003b((&param_509));
        ab_1[2u] = clamp(_e1203.z, 0f, 1f);
        let _e1207 = base_1;
        let _e1208 = ab_1;
        let _e1211 = unnamed_1.B_P[39i];
        base_1 = mix(_e1207, _e1208, vec3(_e1211));
    }
    let _e1216 = unnamed_5.B_X.m0_;
    let _e1219 = unnamed_5.B_X.m1_;
    let _e1222 = unnamed_5.B_X.m2_;
    let _e1225 = unnamed_5.B_X.m3_;
    let _e1227 = base_1;
    param_510 = _e1227;
    let _e1228 = uv_10;
    param_511 = _e1228;
    let _e1229 = fuv_5;
    param_512 = _e1229;
    let _e1230 = outSize_7;
    param_513 = _e1230;
    let _e1231 = size_3;
    param_514 = _e1231;
    param_515 = vec4<f32>(_e1216, _e1219, _e1222, _e1225);
    let _e1232 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_510), (&param_511), (&param_512), (&param_513), (&param_514), (&param_515));
    base_1 = _e1232;
    let _e1233 = base_1;
    org = _e1233;
    let _e1234 = base_1;
    c_20 = _e1234;
    let _e1237 = unnamed_1.B_P[6i];
    if (_e1237 > 0f) {
        let _e1240 = outSize_7[0u];
        let _e1242 = outSize_7[1u];
        let _e1246 = unnamed_5.B_X.grainScale;
        let _e1252 = unnamed_5.B_X.grainScale;
        let _e1253 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1240, _e1242) * _e1246) / 1600f))) / (_e1253 * _e1252));
        let _e1257 = uv_10;
        let _e1259 = t_3[0u];
        let _e1262 = textureSampleLevel(T_src, sLin, (_e1257 + vec2<f32>(_e1259, 0f)), 0f);
        param_516 = _e1262;
        let _e1263 = srcFix_u0028_vf4_u003b((&param_516));
        let _e1266 = uv_10;
        let _e1268 = t_3[0u];
        let _e1271 = textureSampleLevel(T_src, sLin, (_e1266 - vec2<f32>(_e1268, 0f)), 0f);
        param_517 = _e1271;
        let _e1272 = srcFix_u0028_vf4_u003b((&param_517));
        let _e1276 = uv_10;
        let _e1278 = t_3[1u];
        let _e1281 = textureSampleLevel(T_src, sLin, (_e1276 + vec2<f32>(0f, _e1278)), 0f);
        param_518 = _e1281;
        let _e1282 = srcFix_u0028_vf4_u003b((&param_518));
        let _e1286 = uv_10;
        let _e1288 = t_3[1u];
        let _e1291 = textureSampleLevel(T_src, sLin, (_e1286 - vec2<f32>(0f, _e1288)), 0f);
        param_519 = _e1291;
        let _e1292 = srcFix_u0028_vf4_u003b((&param_519));
        bl_1 = ((((clamp(_e1263.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1272.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1282.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1292.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1297 = c_20;
        let _e1298 = bl_1;
        let _e1302 = unnamed_1.B_P[6i];
        let _e1305 = c_20;
        c_20 = (_e1305 + (((_e1297 - _e1298) * _e1302) * 2f));
    }
    let _e1309 = unnamed_1.B_P[7i];
    if (abs(_e1309) > 0.001f) {
        let _e1312 = maxdim;
        lod_10 = clamp(log2((_e1312 / 120f)), 2f, 9f);
        let _e1316 = uv_10;
        let _e1317 = lod_10;
        let _e1320 = unnamed_5.B_X.blurScale;
        let _e1323 = textureSampleLevel(T_blurT, sLin, _e1316, max((_e1317 - _e1320), 0f));
        bl_2 = clamp(_e1323.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1326 = c_20;
        lb = dot(_e1326, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1328 = bl_2;
        lbl = dot(_e1328, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1330 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1330, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1338 = lb;
        let _e1339 = lbl;
        let _e1343 = unnamed_1.B_P[7i];
        let _e1346 = mm;
        let _e1348 = c_20;
        c_20 = (_e1348 + vec3(((((_e1338 - _e1339) * _e1343) * 1.6f) * _e1346)));
    }
    let _e1353 = unnamed_5.B_X.r0_;
    if (_e1353 > 0.5f) {
        let _e1355 = c_20;
        param_520 = _e1355;
        let _e1356 = uv_10;
        param_521 = _e1356;
        let _e1357 = fuv_5;
        param_522 = _e1357;
        let _e1358 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_520), (&param_521), (&param_522));
        c_20 = _e1358;
    }
    let _e1361 = unnamed_1.B_P[20i];
    let _e1362 = (_e1361 > 0f);
    phi_8461_ = _e1362;
    if !(_e1362) {
        let _e1366 = unnamed_1.B_P[26i];
        phi_8461_ = (_e1366 > 0f);
    }
    let _e1369 = phi_8461_;
    if _e1369 {
        let _e1370 = maxdim;
        texLong = _e1370;
        let _e1373 = unnamed_1.B_P[20i];
        if (_e1373 > 0f) {
            let _e1375 = c_20;
            c0_ = _e1375;
            let _e1376 = texLong;
            let _e1379 = unnamed_1.B_P[21i];
            let _e1385 = uv_10;
            param_523 = _e1385;
            param_524 = clamp(log2((_e1376 * (0.012f + (0.05f * _e1379)))), 2f, 9f);
            let _e1386 = size_3;
            param_525 = _e1386;
            let _e1389 = unnamed_5.B_X.blurScale;
            param_526 = _e1389;
            let _e1390 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_523), (&param_524), (&param_525), (&param_526));
            bl_3 = _e1390;
            let _e1391 = bl_3;
            let _e1392 = bl_3;
            gc_2 = (_e1391 * smoothstep(0.2f, 0.85f, dot(_e1392, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1396 = c_20;
            let _e1399 = gc_2;
            let _e1402 = unnamed_1.B_P[20i];
            c_20 = (vec3(1f) - ((vec3(1f) - _e1396) * (vec3(1f) - clamp(((_e1399 * _e1402) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1411 = c_20;
            let _e1412 = bl_3;
            let _e1415 = unnamed_1.B_P[20i];
            c_20 = mix(_e1411, _e1412, vec3((_e1415 * 0.18f)));
            let _e1419 = c0_;
            let _e1420 = c_20;
            let _e1423 = unnamed_1.B_P[22i];
            c_20 = mix(_e1419, _e1420, vec3(_e1423));
        }
        let _e1428 = unnamed_1.B_P[26i];
        if (_e1428 > 0f) {
            let _e1430 = texLong;
            let _e1433 = unnamed_1.B_P[27i];
            let _e1439 = uv_10;
            param_527 = _e1439;
            param_528 = clamp(log2((_e1430 * (0.012f + (0.036f * _e1433)))), 2f, 9f);
            let _e1440 = size_3;
            param_529 = _e1440;
            let _e1443 = unnamed_5.B_X.blurScale;
            param_530 = _e1443;
            let _e1444 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_527), (&param_528), (&param_529), (&param_530));
            hb_1 = _e1444;
            let _e1445 = hb_1;
            let _e1451 = unnamed_1.B_P[26i];
            let _e1455 = unnamed_1.B_P[28i];
            let _e1458 = c_20;
            c_20 = (_e1458 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1445, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1451) * _e1455) * 0.6f));
        }
    }
    let _e1462 = unnamed_1.B_P[23i];
    if (_e1462 > 0f) {
        let _e1464 = c_20;
        d0_ = _e1464;
        let _e1465 = maxdim;
        let _e1468 = unnamed_1.B_P[24i];
        let _e1474 = uv_10;
        param_531 = _e1474;
        param_532 = clamp(log2((_e1465 * (0.01f + (0.075f * _e1468)))), 2f, 9f);
        let _e1475 = size_3;
        param_533 = _e1475;
        let _e1478 = unnamed_5.B_X.blurScale;
        param_534 = _e1478;
        let _e1479 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_531), (&param_532), (&param_533), (&param_534));
        bd = _e1479;
        let _e1480 = bd;
        lbd = dot(_e1480, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1482 = lbd;
        let _e1484 = bd;
        let _e1487 = unnamed_1.B_P[23i];
        let _e1494 = unnamed_1.B_P[23i];
        bs = (mix(vec3(_e1482), _e1484, vec3((1f + (0.3f * _e1487)))) * (1f + (0.45f * _e1494)));
        let _e1498 = c_20;
        let _e1501 = bs;
        let _e1504 = unnamed_1.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1498) * (vec3(1f) - clamp((_e1501 * (0.85f * _e1504)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1513 = c_20;
        let _e1514 = bd;
        let _e1517 = unnamed_1.B_P[23i];
        soft = mix(_e1513, _e1514, vec3((0.62f * _e1517)));
        let _e1521 = scr;
        let _e1522 = soft;
        c_20 = mix(_e1521, _e1522, vec3(0.45f));
        let _e1525 = c_20;
        let _e1526 = c_20;
        let _e1531 = unnamed_1.B_P[23i];
        c_20 = mix(_e1525, vec3(dot(_e1526, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1531)));
        let _e1535 = d0_;
        let _e1536 = c_20;
        let _e1539 = unnamed_1.B_P[25i];
        c_20 = mix(_e1535, _e1536, vec3(_e1539));
    }
    let _e1545 = unnamed_2.B_LY[0i][0u];
    if (_e1545 > 0.5f) {
        let _e1547 = c_20;
        param_535 = _e1547;
        let _e1548 = fuv_5;
        param_536 = _e1548;
        param_537 = 0i;
        let _e1549 = outSize_7;
        param_538 = _e1549;
        let _e1552 = unnamed_5.B_X.dustLod;
        param_539 = _e1552;
        let _e1553 = pmV;
        param_540 = _e1553;
        let _e1554 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_535), (&param_536), (&param_537), (&param_538), (&param_539), (&param_540));
        cl0_ = _e1554;
        let _e1555 = cl0_;
        let _e1556 = c_20;
        let _e1558 = org;
        org = (_e1558 + (_e1555 - _e1556));
        let _e1560 = cl0_;
        c_20 = _e1560;
    }
    lunaH = 0f;
    let _e1563 = unnamed_5.B_X.mnR;
    if (_e1563 > 0f) {
        let _e1565 = sp_3;
        let _e1568 = unnamed_5.B_X.mnX;
        let _e1571 = unnamed_5.B_X.mnY;
        let _e1573 = size_3;
        let _e1579 = unnamed_5.B_X.mnR;
        let _e1580 = maxdim;
        d_2 = (length((_e1565 - (vec2<f32>(_e1568, _e1571) * _e1573))) / (_e1579 * _e1580));
        let _e1583 = wide0_;
        y0_ = dot(clamp(_e1583, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1586 = d_2;
        let _e1589 = unnamed_5.B_X.mnHalo;
        let _e1592 = (_e1586 < (1.35f + (1.6f * _e1589)));
        phi_8716_ = _e1592;
        if _e1592 {
            let _e1593 = y0_;
            let _e1596 = unnamed_5.B_X.mnRing;
            phi_8716_ = (_e1593 > _e1596);
        }
        let _e1599 = phi_8716_;
        if _e1599 {
            let _e1602 = unnamed_5.B_X.mnLow;
            let _e1605 = unnamed_5.B_X.mnRing;
            gap = max((_e1602 - _e1605), 0.001f);
            let _e1610 = unnamed_5.B_X.mnT;
            let _e1613 = unnamed_5.B_X.mnLow;
            let _e1616 = unnamed_5.B_X.mnMid;
            let _e1620 = unnamed_5.B_X.mnK;
            let _e1625 = unnamed_5.B_X.mnRing;
            let _e1626 = gap;
            low = max((_e1610 * pow((_e1613 / _e1616), _e1620)), (_e1625 + (0.08f * _e1626)));
            let _e1630 = y0_;
            let _e1633 = unnamed_5.B_X.mnLow;
            if (_e1630 > _e1633) {
                let _e1637 = unnamed_5.B_X.mnT;
                let _e1638 = y0_;
                let _e1641 = unnamed_5.B_X.mnMid;
                let _e1645 = unnamed_5.B_X.mnK;
                let _e1648 = low;
                local_29 = max((_e1637 * pow((_e1638 / _e1641), _e1645)), _e1648);
            } else {
                let _e1652 = unnamed_5.B_X.mnRing;
                let _e1653 = y0_;
                let _e1656 = unnamed_5.B_X.mnRing;
                let _e1658 = low;
                let _e1661 = unnamed_5.B_X.mnRing;
                let _e1664 = gap;
                local_29 = (_e1652 + (((_e1653 - _e1656) * (_e1658 - _e1661)) / _e1664));
            }
            let _e1667 = local_29;
            y1_ = _e1667;
            let _e1670 = unnamed_5.B_X.mnHalo;
            let _e1673 = d_2;
            let _e1678 = unnamed_1.B_P[50i];
            let _e1685 = unnamed_1.B_P[23i];
            let _e1688 = unnamed_1.B_P[25i];
            w_4 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e1670)), _e1673)) * (1f - clamp((_e1678 * 8f), 0f, 1f))) * (1f - clamp((_e1685 * _e1688), 0f, 1f)));
            let _e1693 = y1_;
            let _e1694 = y0_;
            let _e1697 = w_4;
            let _e1700 = c_20;
            c_20 = (_e1700 * (1f + (((_e1693 / _e1694) - 1f) * _e1697)));
            let _e1702 = wide0_;
            b0_ = clamp(_e1702, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1706 = unnamed_5.B_X.mnRing;
            let _e1709 = unnamed_5.B_X.mnSkyR;
            let _e1712 = unnamed_5.B_X.mnSkyR;
            let _e1717 = unnamed_5.B_X.mnSkyB;
            let _e1723 = unnamed_5.B_X.mnSkyB;
            S_3 = (vec3<f32>(_e1709, (((1f - (0.2126f * _e1712)) - (0.0722f * _e1717)) / 0.7152f), _e1723) * _e1706);
            let _e1726 = y0_;
            let _e1729 = unnamed_5.B_X.mnRing;
            let _e1731 = gap;
            t_4 = ((_e1726 - _e1729) / _e1731);
            let _e1735 = unnamed_5.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1735 > 0f));
            let _e1738 = S_3;
            let _e1739 = b0_;
            let _e1740 = S_3;
            let _e1742 = y1_;
            let _e1745 = unnamed_5.B_X.mnRing;
            let _e1747 = y0_;
            let _e1750 = unnamed_5.B_X.mnRing;
            let _e1755 = b0_;
            let _e1756 = y1_;
            let _e1757 = y0_;
            let _e1761 = w_4;
            let _e1762 = t_4;
            let _e1765 = y0_;
            let _e1768 = unnamed_5.B_X.mnLow;
            let _e1772 = unnamed_5.B_X.mnMid;
            let _e1775 = unnamed_5.B_X.mnLow;
            let _e1777 = gap;
            let _e1784 = edge;
            let _e1786 = edge;
            let _e1787 = d_2;
            let _e1791 = c_20;
            c_20 = (_e1791 + (((_e1738 + ((_e1739 - _e1740) * ((_e1742 - _e1745) / (_e1747 - _e1750)))) - (_e1755 * (_e1756 / _e1757))) * (((_e1761 * smoothstep(0f, 0.3f, _e1762)) * (1f - smoothstep(0f, 1f, ((_e1765 - _e1768) / max((_e1772 - _e1775), (0.35f * _e1777)))))) * smoothstep((_e1784 - 0.11f), _e1786, _e1787))));
            let _e1793 = w_4;
            let _e1796 = unnamed_5.B_X.mnDim;
            let _e1798 = t_4;
            lunaH = ((_e1793 * _e1796) * min(_e1798, 1f));
        }
    }
    let _e1803 = unnamed_5.B_X.lutAmt;
    withLut = (_e1803 > 0f);
    let _e1807 = unnamed_1.B_P[17i];
    let _e1810 = unnamed_1.B_P[19i];
    let _e1814 = unnamed_1.B_P[29i];
    let _e1818 = unnamed_1.B_P[34i];
    let _e1823 = unnamed_1.B_P[26i];
    let _e1827 = unnamed_1.B_P[28i];
    let _e1832 = unnamed_1.B_P[20i];
    let _e1836 = unnamed_1.B_P[22i];
    let _e1841 = unnamed_1.B_P[23i];
    let _e1845 = unnamed_1.B_P[25i];
    riskX = (((((_e1807 * _e1810) + ((0.5f * _e1814) * _e1818)) + ((0.4f * _e1823) * _e1827)) + ((0.3f * _e1832) * _e1836)) + ((0.25f * _e1841) * _e1845));
    let _e1848 = c_20;
    param_541 = _e1848;
    let _e1849 = toLin22_u0028_vf3_u003b((&param_541));
    lin_1 = _e1849;
    let _e1852 = unnamed_1.B_P[0i];
    let _e1854 = lin_1;
    lin_1 = (_e1854 * exp2(_e1852));
    let _e1858 = unnamed_1.B_P[8i];
    let _e1862 = lin_1[0u];
    lin_1[0u] = (_e1862 * (1f + (_e1858 * 0.3f)));
    let _e1867 = unnamed_1.B_P[8i];
    let _e1871 = lin_1[2u];
    lin_1[2u] = (_e1871 * (1f - (_e1867 * 0.3f)));
    let _e1876 = unnamed_1.B_P[9i];
    let _e1880 = lin_1[1u];
    lin_1[1u] = (_e1880 * (1f - (_e1876 * 0.15f)));
    let _e1885 = unnamed_1.B_P[9i];
    let _e1889 = lin_1[0u];
    lin_1[0u] = (_e1889 * (1f + (_e1885 * 0.05f)));
    let _e1894 = unnamed_1.B_P[9i];
    let _e1898 = lin_1[2u];
    lin_1[2u] = (_e1898 * (1f + (_e1894 * 0.05f)));
    let _e1903 = unnamed_5.B_X.r1_;
    if (_e1903 > 0.5f) {
        let _e1905 = uv_10;
        let _e1906 = textureSampleLevel(T_maskT, sLin, _e1905, 0f);
        mk = _e1906;
        let _e1909 = unnamed_5.B_X.r1_;
        if (_e1909 > 1.5f) {
            let _e1911 = org;
            vv_1 = (_e1911 * 0.5f);
            let _e1913 = vv_1;
            let _e1915 = mk[2u];
            vv_1 = mix(_e1913, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e1915 * 0.75f), 0f, 0.75f)));
            let _e1920 = vv_1;
            let _e1922 = mk[0u];
            vv_1 = mix(_e1920, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e1922 * 0.9f), 0f, 0.9f)));
            let _e1927 = vv_1;
            let _e1929 = mk[1u];
            vv_1 = mix(_e1927, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e1929 * 0.9f), 0f, 0.9f)));
            let _e1934 = gid;
            let _e1937 = unnamed.TILE;
            let _e1941 = vv_1;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1934) - bitcast<vec2<i32>>(_e1937.xy)), vec4<f32>(_e1941.x, _e1941.y, _e1941.z, 1f));
            return;
        }
        let _e1947 = mk[1u];
        let _e1950 = lin_1;
        lin_1 = (_e1950 * exp2((-2.2f * _e1947)));
        let _e1952 = lin_1;
        lc2_ = clamp(_e1952, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1954 = lc2_;
        let _e1958 = mk[0u];
        let _e1965 = lc2_;
        let _e1967 = lin_1;
        lin_1 = (_e1967 + ((vec3(1f) - pow((vec3(1f) - _e1954), vec3((1f + (1.9f * _e1958))))) - _e1965));
    }
    let _e1969 = withLut;
    if !(_e1969) {
        let _e1973 = unnamed_1.B_P[17i];
        if (_e1973 > 0f) {
            let _e1975 = lin_1;
            param_542 = _e1975;
            let _e1976 = fuv_5;
            param_543 = _e1976;
            let _e1977 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_542), (&param_543));
            lin_1 = _e1977;
        }
        let _e1980 = unnamed_1.B_P[29i];
        if (_e1980 > 0f) {
            let _e1982 = fuv_5;
            param_544 = _e1982;
            let _e1983 = outSize_7;
            param_545 = _e1983;
            let _e1984 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_544), (&param_545));
            let _e1987 = unnamed_1.B_P[34i];
            let _e1989 = lin_1;
            lin_1 = (_e1989 + (_e1984 * _e1987));
        }
    }
    let _e1993 = unnamed_1.B_P[0i];
    let _e1996 = withLut;
    let _e1997 = riskX;
    risk = clamp(((0.35f * max(_e1993, 0f)) + select(_e1997, 0f, _e1996)), 0f, 1f);
    let _e2001 = risk;
    if (_e2001 > 0f) {
        let _e2003 = risk;
        let _e2006 = lin_1;
        param_546 = _e2006;
        param_547 = (1f - (0.45f * _e2003));
        let _e2007 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_546), (&param_547));
        lin_1 = _e2007;
    }
    let _e2008 = lin_1;
    param_548 = _e2008;
    let _e2009 = toSrgb22_u0028_vf3_u003b((&param_548));
    c_20 = _e2009;
    let _e2012 = unnamed_1.B_P[4i];
    wp = (1f - (_e2012 * 0.2f));
    let _e2017 = unnamed_1.B_P[5i];
    bp = (-(_e2017) * 0.1f);
    let _e2020 = c_20;
    let _e2021 = bp;
    let _e2024 = wp;
    let _e2025 = bp;
    c_20 = ((_e2020 - vec3(_e2021)) / vec3((_e2024 - _e2025)));
    let _e2029 = c_20;
    l_8 = dot(_e2029, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2031 = l_8;
    sm_1 = pow(clamp((1f - _e2031), 0f, 1f), 2f);
    let _e2035 = l_8;
    hm = pow(clamp(_e2035, 0f, 1f), 2f);
    let _e2040 = unnamed_1.B_P[3i];
    let _e2042 = sm_1;
    let _e2044 = c_20;
    c_20 = (_e2044 + vec3(((_e2040 * 0.3f) * _e2042)));
    let _e2049 = unnamed_1.B_P[2i];
    let _e2051 = hm;
    let _e2053 = c_20;
    c_20 = (_e2053 + vec3(((_e2049 * 0.3f) * _e2051)));
    let _e2056 = c_20;
    c_20 = max(_e2056, vec3<f32>(0f, 0f, 0f));
    let _e2060 = unnamed_5.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2060, 0.25f, 0.7f), 0.6f);
    let _e2063 = c_20;
    cc_2 = clamp(_e2063, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2065 = cc_2;
    let _e2067 = pv;
    let _e2070 = cc_2;
    let _e2071 = pv;
    let _e2075 = pv;
    let _e2081 = pv;
    let _e2083 = cc_2;
    param_549 = _e2083;
    param_550 = vec3(_e2081);
    let _e2084 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_549), (&param_550));
    param_551 = vec3<f32>(0f, 0f, 0f);
    param_552 = vec3<f32>(1f, 1f, 1f);
    param_553 = _e2084;
    let _e2085 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_551), (&param_552), (&param_553));
    tt_5 = mix(((_e2065 * 0.5f) / vec3(_e2067)), (vec3(0.5f) + (((_e2070 - vec3(_e2071)) * 0.5f) / vec3((1f - _e2075)))), _e2085);
    let _e2087 = tt_5;
    let _e2088 = tt_5;
    let _e2090 = tt_5;
    ss = ((_e2087 * _e2088) * (vec3(3f) - (_e2090 * 2f)));
    let _e2095 = ss;
    let _e2097 = pv;
    let _e2099 = pv;
    let _e2100 = ss;
    let _e2104 = pv;
    let _e2109 = ss;
    param_554 = _e2109;
    param_555 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2110 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_554), (&param_555));
    param_556 = vec3<f32>(0f, 0f, 0f);
    param_557 = vec3<f32>(1f, 1f, 1f);
    param_558 = _e2110;
    let _e2111 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_556), (&param_557), (&param_558));
    sc_4 = mix(((_e2095 * 2f) * _e2097), (vec3(_e2099) + (((_e2100 - vec3(0.5f)) * 2f) * (1f - _e2104))), _e2111);
    let _e2113 = c_20;
    let _e2114 = sc_4;
    let _e2117 = unnamed_1.B_P[1i];
    c_20 = mix(_e2113, _e2114, vec3(clamp(_e2117, 0f, 1f)));
    let _e2123 = unnamed_1.B_P[1i];
    if (_e2123 < 0f) {
        let _e2125 = c_20;
        let _e2126 = pv;
        let _e2130 = pv;
        let _e2131 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2125 - vec3(_e2126))) / vec3(max(_e2130, (1f - _e2131)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2139 = c_20;
        let _e2140 = pv;
        let _e2144 = unnamed_1.B_P[1i];
        let _e2147 = w_5;
        c_20 = mix(_e2139, vec3(_e2140), (_e2147 * (-(_e2144) * 0.5f)));
    }
    let _e2152 = unnamed_1.B_P[15i];
    if (_e2152 > 0f) {
        let _e2156 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e2156, 0.7f)));
        let _e2160 = c_20;
        let _e2161 = kn;
        over = max((_e2160 - vec3(_e2161)), vec3<f32>(0f, 0f, 0f));
        let _e2165 = c_20;
        let _e2166 = over;
        let _e2168 = kn;
        let _e2170 = over;
        let _e2171 = kn;
        c_20 = ((_e2165 - _e2166) + (tanh((_e2170 / vec3((1f - _e2171)))) * (1f - _e2168)));
    }
    let _e2178 = withLut;
    if !(_e2178) {
        let _e2182 = unnamed_1.B_P[14i];
        if (_e2182 > 0f) {
            let _e2184 = c_20;
            param_559 = _e2184;
            let _e2187 = unnamed_5.B_X.imgBlack;
            param_560 = _e2187;
            let _e2188 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_559), (&param_560));
            c_20 = _e2188;
        }
    }
    let _e2189 = c_20;
    g0_ = dot(_e2189, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2192 = c_20[0u];
    let _e2194 = c_20[1u];
    let _e2196 = c_20[2u];
    let _e2200 = c_20[0u];
    let _e2202 = c_20[1u];
    let _e2204 = c_20[2u];
    satM = (max(_e2192, max(_e2194, _e2196)) - min(_e2200, min(_e2202, _e2204)));
    let _e2210 = unnamed_1.B_P[10i];
    let _e2214 = unnamed_1.B_P[11i];
    let _e2215 = satM;
    k_11 = ((1f + _e2210) * (1f + (_e2214 * (1f - clamp((_e2215 * 1.5f), 0f, 1f)))));
    let _e2222 = k_11;
    dk_2 = (_e2222 - 1f);
    let _e2224 = dk_2;
    if (_e2224 > 0f) {
        let _e2226 = g0_;
        let _e2230 = g0_;
        let _e2235 = dk_2;
        dk_2 = (_e2235 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2226))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2230)))));
    }
    let _e2237 = dk_2;
    k_11 = (1f + _e2237);
    let _e2239 = g0_;
    let _e2241 = c_20;
    let _e2242 = k_11;
    c_20 = max(mix(vec3(_e2239), _e2241, vec3(_e2242)), vec3<f32>(0f, 0f, 0f));
    let _e2246 = withLut;
    if !(_e2246) {
        let _e2250 = unnamed_1.B_P[17i];
        if (_e2250 > 0f) {
            let _e2252 = c_20;
            param_561 = _e2252;
            let _e2253 = flashBurn_u0028_vf3_u003b((&param_561));
            c_20 = _e2253;
        }
    }
    let _e2254 = c_20;
    param_562 = _e2254;
    let _e2255 = uv_10;
    param_563 = _e2255;
    let _e2258 = unnamed_5.B_X.skinGain;
    param_564 = _e2258;
    let _e2259 = size_3;
    param_565 = _e2259;
    let _e2262 = unnamed_5.B_X.blurScale;
    param_566 = _e2262;
    let _e2265 = unnamed_5.B_X.r2_;
    param_567 = _e2265;
    param_568 = 0f;
    let _e2266 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_562), (&param_563), (&param_564), (&param_565), (&param_566), (&param_567), (&param_568));
    c_20 = _e2266;
    let _e2269 = unnamed_5.B_X.hslAny;
    if (_e2269 > 0.5f) {
        let _e2271 = c_20;
        param_569 = clamp(_e2271, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2273 = rgb2hsv_u0028_vf3_u003b((&param_569));
        hsv = _e2273;
        let _e2275 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2275);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2278 = hsv[0u];
        param_570 = _e2278;
        param_571 = 0f;
        let _e2281 = unnamed_1.B_P[90i];
        param_572 = _e2281;
        let _e2284 = unnamed_1.B_P[98i];
        param_573 = _e2284;
        let _e2287 = unnamed_1.B_P[106i];
        param_574 = _e2287;
        let _e2288 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_570), (&param_571), (&param_572), (&param_573), (&param_574));
        let _e2289 = d_3;
        d_3 = (_e2289 + _e2288);
        let _e2292 = hsv[0u];
        param_575 = _e2292;
        param_576 = 30f;
        let _e2295 = unnamed_1.B_P[91i];
        param_577 = _e2295;
        let _e2298 = unnamed_1.B_P[99i];
        param_578 = _e2298;
        let _e2301 = unnamed_1.B_P[107i];
        param_579 = _e2301;
        let _e2302 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_575), (&param_576), (&param_577), (&param_578), (&param_579));
        let _e2303 = d_3;
        d_3 = (_e2303 + _e2302);
        let _e2306 = hsv[0u];
        param_580 = _e2306;
        param_581 = 60f;
        let _e2309 = unnamed_1.B_P[92i];
        param_582 = _e2309;
        let _e2312 = unnamed_1.B_P[100i];
        param_583 = _e2312;
        let _e2315 = unnamed_1.B_P[108i];
        param_584 = _e2315;
        let _e2316 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_580), (&param_581), (&param_582), (&param_583), (&param_584));
        let _e2317 = d_3;
        d_3 = (_e2317 + _e2316);
        let _e2320 = hsv[0u];
        param_585 = _e2320;
        param_586 = 120f;
        let _e2323 = unnamed_1.B_P[93i];
        param_587 = _e2323;
        let _e2326 = unnamed_1.B_P[101i];
        param_588 = _e2326;
        let _e2329 = unnamed_1.B_P[109i];
        param_589 = _e2329;
        let _e2330 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_585), (&param_586), (&param_587), (&param_588), (&param_589));
        let _e2331 = d_3;
        d_3 = (_e2331 + _e2330);
        let _e2334 = hsv[0u];
        param_590 = _e2334;
        param_591 = 180f;
        let _e2337 = unnamed_1.B_P[94i];
        param_592 = _e2337;
        let _e2340 = unnamed_1.B_P[102i];
        param_593 = _e2340;
        let _e2343 = unnamed_1.B_P[110i];
        param_594 = _e2343;
        let _e2344 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_590), (&param_591), (&param_592), (&param_593), (&param_594));
        let _e2345 = d_3;
        d_3 = (_e2345 + _e2344);
        let _e2348 = hsv[0u];
        param_595 = _e2348;
        param_596 = 240f;
        let _e2351 = unnamed_1.B_P[95i];
        param_597 = _e2351;
        let _e2354 = unnamed_1.B_P[103i];
        param_598 = _e2354;
        let _e2357 = unnamed_1.B_P[111i];
        param_599 = _e2357;
        let _e2358 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_595), (&param_596), (&param_597), (&param_598), (&param_599));
        let _e2359 = d_3;
        d_3 = (_e2359 + _e2358);
        let _e2362 = hsv[0u];
        param_600 = _e2362;
        param_601 = 280f;
        let _e2365 = unnamed_1.B_P[96i];
        param_602 = _e2365;
        let _e2368 = unnamed_1.B_P[104i];
        param_603 = _e2368;
        let _e2371 = unnamed_1.B_P[112i];
        param_604 = _e2371;
        let _e2372 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_600), (&param_601), (&param_602), (&param_603), (&param_604));
        let _e2373 = d_3;
        d_3 = (_e2373 + _e2372);
        let _e2376 = hsv[0u];
        param_605 = _e2376;
        param_606 = 320f;
        let _e2379 = unnamed_1.B_P[97i];
        param_607 = _e2379;
        let _e2382 = unnamed_1.B_P[105i];
        param_608 = _e2382;
        let _e2385 = unnamed_1.B_P[113i];
        param_609 = _e2385;
        let _e2386 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_605), (&param_606), (&param_607), (&param_608), (&param_609));
        let _e2387 = d_3;
        d_3 = (_e2387 + _e2386);
        let _e2390 = hsv[0u];
        let _e2392 = d_3[0u];
        let _e2393 = sw_2;
        hsv[0u] = fract((_e2390 + (((_e2392 * _e2393) * 30f) / 360f)));
        let _e2401 = hsv[1u];
        let _e2403 = d_3[1u];
        let _e2404 = sw_2;
        hsv[1u] = clamp((_e2401 * (1f + (_e2403 * _e2404))), 0f, 1f);
        let _e2411 = hsv[2u];
        let _e2413 = d_3[2u];
        let _e2414 = sw_2;
        hsv[2u] = clamp((_e2411 * (1f + ((_e2413 * _e2414) * 0.5f))), 0f, 1f);
        let _e2421 = hsv;
        param_610 = _e2421;
        let _e2422 = hsv2rgb_u0028_vf3_u003b((&param_610));
        c_20 = _e2422;
    }
    let _e2423 = withLut;
    if _e2423 {
        let _e2424 = c_20;
        q_8 = ((clamp(_e2424, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2429 = q_8;
        let _e2430 = textureSampleLevel(T_lut, sLin, _e2429, 0f);
        lc_1 = _e2430.xyz;
        let _e2432 = c_20;
        let _e2433 = lc_1;
        let _e2434 = c_20;
        let _e2438 = unnamed_5.B_X.lutAmt;
        o_3 = (_e2432 + ((_e2433 - _e2434) * _e2438));
        let _e2443 = unnamed_5.B_X.lutAmt;
        if (_e2443 > 1f) {
            let _e2445 = o_3;
            yo = dot(_e2445, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2447 = c_20;
            let _e2448 = c_20;
            cc_3 = (_e2447 - vec3(dot(_e2448, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2452 = o_3;
            let _e2453 = yo;
            co = (_e2452 - vec3(_e2453));
            let _e2456 = cc_3;
            n_2 = length(_e2456);
            let _e2458 = n_2;
            if (_e2458 > 0.00001f) {
                let _e2460 = cc_3;
                let _e2461 = n_2;
                u_1 = (_e2460 / vec3(_e2461));
                let _e2464 = lc_1;
                let _e2465 = lc_1;
                let _e2469 = u_1;
                pf = min(dot((_e2464 - vec3(dot(_e2465, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2469), 0f);
                let _e2472 = co;
                let _e2473 = u_1;
                po = dot(_e2472, _e2473);
                let _e2475 = po;
                let _e2476 = pf;
                if (_e2475 < _e2476) {
                    let _e2478 = pf;
                    let _e2479 = po;
                    let _e2481 = u_1;
                    let _e2483 = co;
                    co = (_e2483 + (_e2481 * (_e2478 - _e2479)));
                }
            }
            let _e2485 = yo;
            let _e2486 = co;
            o_3 = (vec3(_e2485) + _e2486);
        }
        let _e2489 = o_3;
        c_20 = clamp(_e2489, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2491 = riskX;
        if (_e2491 > 0f) {
            let _e2493 = c_20;
            param_611 = _e2493;
            let _e2494 = toLin22_u0028_vf3_u003b((&param_611));
            l2_ = _e2494;
            let _e2497 = unnamed_1.B_P[17i];
            if (_e2497 > 0f) {
                let _e2499 = l2_;
                param_612 = _e2499;
                let _e2500 = fuv_5;
                param_613 = _e2500;
                let _e2501 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_612), (&param_613));
                l2_ = _e2501;
            }
            let _e2504 = unnamed_1.B_P[29i];
            if (_e2504 > 0f) {
                let _e2506 = fuv_5;
                param_614 = _e2506;
                let _e2507 = outSize_7;
                param_615 = _e2507;
                let _e2508 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_614), (&param_615));
                let _e2511 = unnamed_1.B_P[34i];
                let _e2513 = l2_;
                l2_ = (_e2513 + (_e2508 * _e2511));
            }
            let _e2515 = riskX;
            let _e2519 = l2_;
            param_616 = _e2519;
            param_617 = (1f - (0.45f * min(_e2515, 1f)));
            let _e2520 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_616), (&param_617));
            param_618 = _e2520;
            let _e2521 = toSrgb22_u0028_vf3_u003b((&param_618));
            c_20 = _e2521;
        }
        let _e2524 = unnamed_1.B_P[14i];
        if (_e2524 > 0f) {
            let _e2526 = c_20;
            param_619 = _e2526;
            let _e2529 = unnamed_5.B_X.imgBlack;
            param_620 = _e2529;
            let _e2530 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_619), (&param_620));
            c_20 = _e2530;
        }
        let _e2533 = unnamed_1.B_P[17i];
        if (_e2533 > 0f) {
            let _e2535 = c_20;
            param_621 = _e2535;
            let _e2536 = flashBurn_u0028_vf3_u003b((&param_621));
            c_20 = _e2536;
        }
    }
    let _e2539 = unnamed_1.B_P[75i];
    let _e2540 = (_e2539 > 0f);
    phi_9785_ = _e2540;
    if !(_e2540) {
        let _e2544 = unnamed_1.B_P[77i];
        phi_9785_ = (_e2544 > 0f);
    }
    let _e2547 = phi_9785_;
    phi_9793_ = _e2547;
    if !(_e2547) {
        let _e2551 = unnamed_1.B_P[79i];
        phi_9793_ = (_e2551 > 0f);
    }
    let _e2554 = phi_9793_;
    if _e2554 {
        let _e2555 = c_20;
        c_20 = max(_e2555, vec3<f32>(0f, 0f, 0f));
        let _e2557 = c_20;
        lq = dot(clamp(_e2557, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2560 = lq;
        shM = pow(clamp((1f - _e2560), 0f, 1f), 1.4f);
        let _e2564 = lq;
        hiM = pow(clamp(_e2564, 0f, 1f), 1.4f);
        let _e2567 = lq;
        mdM = (1f - abs(((2f * _e2567) - 1f)));
        let _e2572 = mdM;
        let _e2573 = mdM;
        let _e2575 = mdM;
        mdM = ((_e2572 * _e2573) * (3f - (2f * _e2575)));
        let _e2581 = unnamed_1.B_P[74i];
        param_622 = (_e2581 / 360f);
        let _e2583 = hue2rgb_u0028_f1_u003b((&param_622));
        sc3_ = _e2583;
        let _e2586 = unnamed_1.B_P[76i];
        param_623 = (_e2586 / 360f);
        let _e2588 = hue2rgb_u0028_f1_u003b((&param_623));
        hc3_ = _e2588;
        let _e2591 = unnamed_1.B_P[78i];
        param_624 = (_e2591 / 360f);
        let _e2593 = hue2rgb_u0028_f1_u003b((&param_624));
        mc3_ = _e2593;
        let _e2594 = c_20;
        let _e2595 = sc3_;
        let _e2600 = unnamed_1.B_P[75i];
        let _e2602 = shM;
        let _e2609 = hc3_;
        let _e2614 = unnamed_1.B_P[77i];
        let _e2616 = hiM;
        let _e2623 = mc3_;
        let _e2628 = unnamed_1.B_P[79i];
        let _e2630 = mdM;
        ct = (((_e2594 * (vec3(1f) + ((_e2595 - vec3(1f)) * min(((_e2600 * 0.9f) * _e2602), 1f)))) * (vec3(1f) + ((_e2609 - vec3(1f)) * min(((_e2614 * 0.4f) * _e2616), 1f)))) * (vec3(1f) + ((_e2623 - vec3(1f)) * min(((_e2628 * 0.7f) * _e2630), 1f))));
        let _e2637 = ct;
        let _e2638 = c_20;
        let _e2640 = ct;
        c_20 = (_e2637 * min((dot(_e2638, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2640, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2648 = unnamed_5.B_X.capOn;
    if (_e2648 > 0.5f) {
        let _e2650 = org;
        lo_1 = dot(_e2650, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2652 = c_20;
        lc_2 = dot(_e2652, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2654 = c_20;
        let _e2655 = lc_2;
        cn3_ = (_e2654 - vec3(_e2655));
        let _e2658 = org;
        let _e2659 = lo_1;
        co_1 = length((_e2658 - vec3(_e2659)));
        let _e2663 = cn3_;
        cn = length(_e2663);
        let _e2665 = cn;
        if (_e2665 > 0.0001f) {
            let _e2667 = lc_2;
            lq_1 = clamp(_e2667, 0f, 1f);
            let _e2669 = lq_1;
            let _e2672 = lq_1;
            let _e2678 = unnamed_5.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2669)) * clamp((_e2672 / 0.4f), 0.2f, 1f)) * _e2678);
            let _e2680 = co_1;
            let _e2683 = unnamed_5.B_X.capY;
            let _e2685 = budget;
            allow = ((_e2680 * _e2683) + _e2685);
            let _e2687 = cn;
            let _e2688 = allow;
            xq = (_e2687 / _e2688);
            let _e2690 = xq;
            if (_e2690 < 0.7f) {
                let _e2692 = xq;
                local_30 = _e2692;
            } else {
                let _e2693 = xq;
                local_30 = (0.7f + (0.3f * tanh(((_e2693 - 0.7f) / 0.3f))));
            }
            let _e2699 = local_30;
            yq = _e2699;
            let _e2700 = lc_2;
            let _e2701 = cn3_;
            let _e2702 = yq;
            let _e2703 = allow;
            let _e2705 = cn;
            c_20 = (vec3(_e2700) + (_e2701 * ((_e2702 * _e2703) / _e2705)));
        }
    }
    let _e2712 = unnamed_5.B_X.curveOn;
    if (_e2712 > 0.5f) {
        let _e2714 = c_20;
        q_9 = clamp(_e2714, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2717 = q_9[0u];
        param_625 = _e2717;
        let _e2718 = tbl_u0028_f1_u003b((&param_625));
        param_626 = 256i;
        let _e2720 = q_9[1u];
        param_627 = _e2720;
        let _e2721 = tbl_1_u0028_i1_u003b_f1_u003b((&param_626), (&param_627));
        param_628 = 512i;
        let _e2723 = q_9[2u];
        param_629 = _e2723;
        let _e2724 = tbl_1_u0028_i1_u003b_f1_u003b((&param_628), (&param_629));
        c_20 = vec3<f32>(_e2718, _e2721, _e2724);
    }
    let _e2726 = fuv_5;
    r_7 = (length((_e2726 - vec2(0.5f))) * 1.4142f);
    let _e2733 = unnamed_1.B_P[16i];
    let _e2735 = r_7;
    let _e2739 = c_20;
    c_20 = (_e2739 * (1f + ((_e2733 * 0.8f) * smoothstep(0.25f, 1f, _e2735))));
    let _e2743 = unnamed_1.B_P[35i];
    if (_e2743 > 0f) {
        let _e2746 = fuv_5[0u];
        let _e2748 = fuv_5[1u];
        let _e2751 = outSize_7;
        let _e2754 = outSize_7[0u];
        let _e2756 = outSize_7[1u];
        dq = ((vec2<f32>(_e2746, (1f - _e2748)) * _e2751) / vec2(max(_e2754, _e2756)));
        let _e2760 = dq;
        let _e2763 = unnamed_5.B_X.dustLod;
        let _e2764 = textureSampleLevel(T_dustT, sDust, _e2760, _e2763);
        D_2 = _e2764;
        let _e2767 = unnamed_1.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2767);
        let _e2771 = unnamed_1.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2771);
        let _e2774 = D_2[0u];
        let _e2775 = w1_3;
        let _e2778 = D_2[1u];
        let _e2779 = w2_1;
        lt_1 = clamp(((_e2774 * _e2775) + (_e2778 * _e2779)), 0f, 1f);
        let _e2784 = D_2[2u];
        let _e2785 = w1_3;
        let _e2788 = D_2[3u];
        let _e2789 = w2_1;
        dkk = clamp(((_e2784 * _e2785) + (_e2788 * _e2789)), 0f, 1f);
        let _e2793 = c_20;
        let _e2794 = lt_1;
        let _e2797 = unnamed_1.B_P[35i];
        let _e2803 = unnamed_1.B_P[36i];
        c_20 = mix(_e2793, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2794 * (0.3f + (0.55f * _e2797))) * _e2803)));
        let _e2807 = dkk;
        let _e2810 = unnamed_1.B_P[35i];
        let _e2816 = unnamed_1.B_P[36i];
        let _e2819 = c_20;
        c_20 = (_e2819 * (1f - ((_e2807 * (0.3f + (0.45f * _e2810))) * _e2816)));
    }
    let _e2823 = unnamed_5.B_X.r4_;
    if (_e2823 > 0.5f) {
        let _e2825 = org;
        let _e2826 = org;
        co_2 = (_e2825 - vec3(dot(_e2826, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2830 = c_20;
        cf_1 = clamp(_e2830, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2832 = cf_1;
        let _e2834 = cf_1;
        cf_1 = (_e2834 - vec3(dot(_e2832, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2837 = cf_1;
        let _e2838 = co_2;
        let _e2840 = co_2;
        let _e2841 = co_2;
        keep = clamp((dot(_e2837, _e2838) / max(dot(_e2840, _e2841), 0.0001f)), 0f, 1f);
        let _e2846 = keep;
        let _e2849 = unnamed_5.B_X.r0_;
        let _e2855 = unnamed_1.B_P[23i];
        let _e2858 = unnamed_1.B_P[25i];
        let _e2863 = wide;
        wide = (_e2863 * ((_e2846 * select(1f, 0f, (_e2849 > 0.5f))) * (1f - clamp((_e2855 * _e2858), 0f, 1f))));
    }
    let _e2867 = unnamed_1.B_P[40i];
    if (_e2867 > 0f) {
        let _e2869 = c_20;
        cg = clamp(_e2869, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2871 = cg;
        lum_1 = dot(_e2871, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2873 = dU;
        let _e2874 = outSize_7;
        let _e2879 = unnamed_5.B_X.grainScale;
        posFull = ((_e2873 + (_e2874 * 0.5f)) * _e2879);
        let _e2881 = posFull;
        param_630 = (_e2881 / vec2(1024f));
        let _e2886 = unnamed_5.B_X.grainLod;
        param_631 = _e2886;
        let _e2887 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_630), (&param_631));
        gt = _e2887;
        let _e2889 = gt[0u];
        g3_ = vec3(_e2889);
        let _e2893 = unnamed_1.B_P[43i];
        if (_e2893 > 0f) {
            let _e2897 = unnamed_1.B_P[43i];
            let _e2901 = gt[0u];
            let _e2906 = unnamed_1.B_P[43i];
            let _e2908 = gt;
            g3_ = ((vec3(_e2901) * sqrt((1f - _e2897))) + (_e2908.yzw * sqrt(_e2906)));
        }
        let _e2912 = lum_1;
        param_632 = _e2912;
        let _e2913 = grainCurve_u0028_f1_u003b((&param_632));
        let _e2916 = cg[0u];
        param_633 = _e2916;
        let _e2917 = grainCurve_u0028_f1_u003b((&param_633));
        let _e2919 = cg[1u];
        param_634 = _e2919;
        let _e2920 = grainCurve_u0028_f1_u003b((&param_634));
        let _e2922 = cg[2u];
        param_635 = _e2922;
        let _e2923 = grainCurve_u0028_f1_u003b((&param_635));
        curve = mix(vec3(_e2913), vec3<f32>(_e2917, _e2920, _e2923), vec3(0.85f));
        let _e2929 = unnamed_5.B_X.refLong;
        ampL = clamp(pow((_e2929 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2933 = g3_;
        let _e2934 = curve;
        let _e2938 = unnamed_1.B_P[40i];
        let _e2940 = ampL;
        let _e2944 = unnamed_5.B_X.grainGain;
        let _e2946 = lum_1;
        param_636 = _e2946;
        let _e2949 = unnamed_1.B_P[47i];
        param_637 = _e2949;
        let _e2952 = unnamed_1.B_P[48i];
        param_638 = _e2952;
        let _e2955 = unnamed_1.B_P[49i];
        param_639 = _e2955;
        let _e2956 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_636), (&param_637), (&param_638), (&param_639));
        let _e2959 = c_20;
        c_20 = (_e2959 + ((_e2933 * _e2934) * ((((_e2938 * 0.117f) * _e2940) * _e2944) * _e2956)));
    }
    let _e2963 = unnamed_1.B_P[71i];
    if (_e2963 > 0f) {
        let _e2965 = c_20;
        cg_1 = clamp(_e2965, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2967 = cg_1;
        lum_2 = dot(_e2967, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2969 = dU;
        let _e2970 = outSize_7;
        let _e2975 = unnamed_5.B_X.grainScale;
        posFull_1 = ((_e2969 + (_e2970 * 0.5f)) * _e2975);
        let _e2977 = posFull_1;
        param_640 = (_e2977 / vec2(1024f));
        let _e2982 = unnamed_5.B_X.dzGrainLod;
        param_641 = _e2982;
        let _e2983 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_640), (&param_641));
        gt_1 = _e2983;
        let _e2986 = unnamed_1.B_P[73i];
        if (_e2986 < 0.5f) {
            local_31 = 2f;
        } else {
            let _e2990 = unnamed_1.B_P[73i];
            local_31 = floor((_e2990 + 0.5f));
        }
        let _e2993 = local_31;
        gmode = _e2993;
        let _e2994 = gmode;
        colAmt = select(0.017f, 0.25f, (_e2994 > 3.5f));
        let _e2997 = gmode;
        if (_e2997 < 1.5f) {
            local_32 = 0.8f;
        } else {
            let _e2999 = gmode;
            let _e3001 = gmode;
            local_32 = select(1f, 1.6f, ((_e2999 > 2.5f) && (_e3001 < 3.5f)));
        }
        let _e3005 = local_32;
        amul = _e3005;
        let _e3006 = colAmt;
        let _e3010 = gt_1[0u];
        let _e3013 = colAmt;
        let _e3015 = gt_1;
        g3_1 = ((vec3(_e3010) * sqrt((1f - _e3006))) + (_e3015.yzw * sqrt(_e3013)));
        let _e3019 = lum_2;
        let _e3023 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3019))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3023))));
        let _e3028 = g3_1;
        let _e3031 = unnamed_1.B_P[71i];
        let _e3033 = amul;
        let _e3037 = unnamed_5.B_X.dzGrainGain;
        let _e3039 = tw_3;
        let _e3042 = c_20;
        c_20 = (_e3042 + (_e3028 * ((((_e3031 * 0.085f) * _e3033) * _e3037) * _e3039)));
    }
    let _e3044 = c_20;
    res = clamp(_e3044, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3046 = frL;
    frC = clamp(_e3046.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3049 = wide;
    let _e3050 = res;
    res = (_e3050 + _e3049);
    let _e3053 = fg.on;
    if _e3053 {
        let _e3054 = res;
        let _e3055 = frC;
        let _e3057 = frL[3u];
        res = mix(_e3054, _e3055, vec3(_e3057));
    }
    let _e3060 = gid;
    let _e3063 = unnamed.TILE;
    let _e3067 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3060) - bitcast<vec2<i32>>(_e3063.xy)), vec4<f32>(_e3067.x, _e3067.y, _e3067.z, 1f));
    return;
}

fn s2lx_u0028_vf3_u003b(c_21: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_642: vec3<f32>;

    let _e494 = (*c_21);
    let _e496 = (*c_21);
    param_642 = abs(_e496);
    let _e498 = s2l_u0028_vf3_u003b((&param_642));
    return (sign(_e494) * _e498);
}

fn srgb2p3_u0028_vf3_u003b(c_22: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_9: vec3<f32>;
    var param_643: vec3<f32>;
    var p_12: vec3<f32>;
    var param_644: f32;
    var param_645: f32;
    var param_646: f32;

    let _e499 = (*c_22);
    param_643 = _e499;
    let _e500 = s2lx_u0028_vf3_u003b((&param_643));
    l_9 = _e500;
    let _e501 = l_9;
    let _e503 = l_9;
    let _e505 = l_9;
    p_12 = vec3<f32>(dot(_e501, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e503, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e505, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e509 = p_12[0u];
    param_644 = clamp(_e509, 0f, 1f);
    let _e511 = l2s1_u0028_f1_u003b((&param_644));
    let _e513 = p_12[1u];
    param_645 = clamp(_e513, 0f, 1f);
    let _e515 = l2s1_u0028_f1_u003b((&param_645));
    let _e517 = p_12[2u];
    param_646 = clamp(_e517, 0f, 1f);
    let _e519 = l2s1_u0028_f1_u003b((&param_646));
    return vec3<f32>(_e511, _e515, _e519);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
