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
    let _e498 = (*a);
    let _e499 = (*b);
    let _e500 = (*c);
    return select(_e498, _e499, _e500);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e497 = (*a_1);
    let _e498 = (*b_1);
    return (_e497 >= _e498);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e505 = (*uv);
    let _e506 = (*cell);
    f = (_e505 - _e506);
    let _e508 = (*cell);
    let _e510 = (*cell);
    let _e512 = (*cell);
    let _e514 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e508, vec2<f32>(127.1f, 311.7f)), dot(_e510, vec2<f32>(269.5f, 183.3f)), dot(_e512, vec2<f32>(419.2f, 371.9f)), dot(_e514, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e520 = f;
    let _e521 = f;
    let _e524 = h;
    param = _e524.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e526 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e526;
    let _e527 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e529 = h;
    f = (mix(_e520, (vec2(1f) - _e521), _e527) + _e529.zw);
    let _e532 = f;
    let _e533 = (*lod);
    let _e534 = textureSampleLevel(T_dzGrainT, sGrain, _e532, _e533);
    return _e534;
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

    let _e522 = (*uv_1);
    cell_1 = floor(_e522);
    let _e524 = (*uv_1);
    let _e525 = cell_1;
    f_1 = (_e524 - _e525);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e528 = f_1[0u];
    if (_e528 < 0.07f) {
        nb[0u] = -1f;
        let _e532 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e532 / 0.07f)));
    } else {
        let _e538 = f_1[0u];
        if (_e538 > 0.93f) {
            nb[0u] = 1f;
            let _e542 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e542) / 0.07f)));
        }
    }
    let _e549 = f_1[1u];
    if (_e549 < 0.07f) {
        nb[1u] = -1f;
        let _e553 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e553 / 0.07f)));
    } else {
        let _e559 = f_1[1u];
        if (_e559 > 0.93f) {
            nb[1u] = 1f;
            let _e563 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e563) / 0.07f)));
        }
    }
    let _e569 = w1_;
    let _e570 = w1_;
    let _e572 = w1_;
    w1_ = ((_e569 * _e570) * (vec2(3f) - (_e572 * 2f)));
    let _e578 = w1_[0u];
    let _e580 = w1_[1u];
    if ((_e578 + _e580) == 0f) {
        let _e583 = (*uv_1);
        param_5 = _e583;
        let _e584 = cell_1;
        param_6 = _e584;
        let _e585 = (*lod_1);
        param_7 = _e585;
        let _e586 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e586;
    }
    let _e587 = w1_;
    w0_ = (vec2(1f) - _e587);
    let _e591 = w0_[0u];
    let _e593 = w0_[1u];
    wa = (_e591 * _e593);
    let _e596 = w1_[0u];
    let _e598 = w0_[1u];
    wb = (_e596 * _e598);
    let _e601 = w0_[0u];
    let _e603 = w1_[1u];
    wc = (_e601 * _e603);
    let _e606 = w1_[0u];
    let _e608 = w1_[1u];
    wd = (_e606 * _e608);
    let _e610 = wa;
    let _e611 = (*uv_1);
    param_8 = _e611;
    let _e612 = cell_1;
    param_9 = _e612;
    let _e613 = (*lod_1);
    param_10 = _e613;
    let _e614 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e614 * _e610);
    let _e616 = wb;
    if (_e616 > 0f) {
        let _e618 = wb;
        let _e619 = cell_1;
        let _e621 = nb[0u];
        let _e624 = (*uv_1);
        param_11 = _e624;
        param_12 = (_e619 + vec2<f32>(_e621, 0f));
        let _e625 = (*lod_1);
        param_13 = _e625;
        let _e626 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e628 = r;
        r = (_e628 + (_e626 * _e618));
    }
    let _e630 = wc;
    if (_e630 > 0f) {
        let _e632 = wc;
        let _e633 = cell_1;
        let _e635 = nb[1u];
        let _e638 = (*uv_1);
        param_14 = _e638;
        param_15 = (_e633 + vec2<f32>(0f, _e635));
        let _e639 = (*lod_1);
        param_16 = _e639;
        let _e640 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e642 = r;
        r = (_e642 + (_e640 * _e632));
    }
    let _e644 = wd;
    if (_e644 > 0f) {
        let _e646 = wd;
        let _e647 = cell_1;
        let _e648 = nb;
        let _e650 = (*uv_1);
        param_17 = _e650;
        param_18 = (_e647 + _e648);
        let _e651 = (*lod_1);
        param_19 = _e651;
        let _e652 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e654 = r;
        r = (_e654 + (_e652 * _e646));
    }
    let _e656 = r;
    let _e657 = wa;
    let _e658 = wa;
    let _e660 = wb;
    let _e661 = wb;
    let _e664 = wc;
    let _e665 = wc;
    let _e668 = wd;
    let _e669 = wd;
    return (_e656 * inverseSqrt(((((_e657 * _e658) + (_e660 * _e661)) + (_e664 * _e665)) + (_e668 * _e669))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e502 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e502));
    let _e505 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e505);
    let _e507 = ws;
    let _e509 = wh;
    wm = max(((1f - _e507) - _e509), 0f);
    let _e512 = (*gs);
    let _e513 = ws;
    let _e515 = (*gm);
    let _e516 = wm;
    let _e519 = (*gh);
    let _e520 = wh;
    return (((_e512 * _e513) + (_e515 * _e516)) + (_e519 * _e520));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e498 = (*l_1);
    x = (clamp(_e498, 0f, 1f) * 32f);
    let _e501 = x;
    i = i32(min(floor(_e501), 31f));
    let _e505 = i;
    let _e508 = unnamed_5.GN[_e505];
    let _e509 = i;
    let _e513 = unnamed_5.GN[(_e509 + 1i)];
    let _e514 = x;
    let _e515 = i;
    return mix(_e508, _e513, (_e514 - f32(_e515)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<bool>;

    let _e505 = (*uv_2);
    let _e506 = (*cell_2);
    f_2 = (_e505 - _e506);
    let _e508 = (*cell_2);
    let _e510 = (*cell_2);
    let _e512 = (*cell_2);
    let _e514 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e508, vec2<f32>(127.1f, 311.7f)), dot(_e510, vec2<f32>(269.5f, 183.3f)), dot(_e512, vec2<f32>(419.2f, 371.9f)), dot(_e514, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e520 = f_2;
    let _e521 = f_2;
    let _e524 = h_1;
    param_20 = _e524.xy;
    param_21 = vec2<f32>(0.5f, 0.5f);
    let _e526 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, 0f);
    param_23 = vec2<f32>(1f, 1f);
    param_24 = _e526;
    let _e527 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_22), (&param_23), (&param_24));
    let _e529 = h_1;
    f_2 = (mix(_e520, (vec2(1f) - _e521), _e527) + _e529.zw);
    let _e532 = f_2;
    let _e533 = (*lod_2);
    let _e534 = textureSampleLevel(T_grainT, sGrain, _e532, _e533);
    return _e534;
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

    let _e522 = (*uv_3);
    cell_3 = floor(_e522);
    let _e524 = (*uv_3);
    let _e525 = cell_3;
    f_3 = (_e524 - _e525);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e528 = f_3[0u];
    if (_e528 < 0.07f) {
        nb_1[0u] = -1f;
        let _e532 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e532 / 0.07f)));
    } else {
        let _e538 = f_3[0u];
        if (_e538 > 0.93f) {
            nb_1[0u] = 1f;
            let _e542 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e542) / 0.07f)));
        }
    }
    let _e549 = f_3[1u];
    if (_e549 < 0.07f) {
        nb_1[1u] = -1f;
        let _e553 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e553 / 0.07f)));
    } else {
        let _e559 = f_3[1u];
        if (_e559 > 0.93f) {
            nb_1[1u] = 1f;
            let _e563 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e563) / 0.07f)));
        }
    }
    let _e569 = w1_1;
    let _e570 = w1_1;
    let _e572 = w1_1;
    w1_1 = ((_e569 * _e570) * (vec2(3f) - (_e572 * 2f)));
    let _e578 = w1_1[0u];
    let _e580 = w1_1[1u];
    if ((_e578 + _e580) == 0f) {
        let _e583 = (*uv_3);
        param_25 = _e583;
        let _e584 = cell_3;
        param_26 = _e584;
        let _e585 = (*lod_3);
        param_27 = _e585;
        let _e586 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
        return _e586;
    }
    let _e587 = w1_1;
    w0_1 = (vec2(1f) - _e587);
    let _e591 = w0_1[0u];
    let _e593 = w0_1[1u];
    wa_1 = (_e591 * _e593);
    let _e596 = w1_1[0u];
    let _e598 = w0_1[1u];
    wb_1 = (_e596 * _e598);
    let _e601 = w0_1[0u];
    let _e603 = w1_1[1u];
    wc_1 = (_e601 * _e603);
    let _e606 = w1_1[0u];
    let _e608 = w1_1[1u];
    wd_1 = (_e606 * _e608);
    let _e610 = wa_1;
    let _e611 = (*uv_3);
    param_28 = _e611;
    let _e612 = cell_3;
    param_29 = _e612;
    let _e613 = (*lod_3);
    param_30 = _e613;
    let _e614 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    r_1 = (_e614 * _e610);
    let _e616 = wb_1;
    if (_e616 > 0f) {
        let _e618 = wb_1;
        let _e619 = cell_3;
        let _e621 = nb_1[0u];
        let _e624 = (*uv_3);
        param_31 = _e624;
        param_32 = (_e619 + vec2<f32>(_e621, 0f));
        let _e625 = (*lod_3);
        param_33 = _e625;
        let _e626 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        let _e628 = r_1;
        r_1 = (_e628 + (_e626 * _e618));
    }
    let _e630 = wc_1;
    if (_e630 > 0f) {
        let _e632 = wc_1;
        let _e633 = cell_3;
        let _e635 = nb_1[1u];
        let _e638 = (*uv_3);
        param_34 = _e638;
        param_35 = (_e633 + vec2<f32>(0f, _e635));
        let _e639 = (*lod_3);
        param_36 = _e639;
        let _e640 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
        let _e642 = r_1;
        r_1 = (_e642 + (_e640 * _e632));
    }
    let _e644 = wd_1;
    if (_e644 > 0f) {
        let _e646 = wd_1;
        let _e647 = cell_3;
        let _e648 = nb_1;
        let _e650 = (*uv_3);
        param_37 = _e650;
        param_38 = (_e647 + _e648);
        let _e651 = (*lod_3);
        param_39 = _e651;
        let _e652 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e654 = r_1;
        r_1 = (_e654 + (_e652 * _e646));
    }
    let _e656 = r_1;
    let _e657 = wa_1;
    let _e658 = wa_1;
    let _e660 = wb_1;
    let _e661 = wb_1;
    let _e664 = wc_1;
    let _e665 = wc_1;
    let _e668 = wd_1;
    let _e669 = wd_1;
    return (_e656 * inverseSqrt(((((_e657 * _e658) + (_e660 * _e661)) + (_e664 * _e665)) + (_e668 * _e669))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e499 = (*v);
    x_1 = (clamp(_e499, 0f, 1f) * 255f);
    let _e502 = x_1;
    i_1 = i32(min(floor(_e502), 254f));
    let _e506 = (*_ix_T);
    let _e507 = i_1;
    let _e511 = unnamed_4.B_CRV[(_e506 + _e507)];
    let _e512 = (*_ix_T);
    let _e513 = i_1;
    let _e518 = unnamed_4.B_CRV[(_e512 + (_e513 + 1i))];
    let _e519 = x_1;
    let _e520 = i_1;
    return mix(_e511, _e518, (_e519 - f32(_e520)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e498 = (*v_1);
    x_2 = (clamp(_e498, 0f, 1f) * 255f);
    let _e501 = x_2;
    i_2 = i32(min(floor(_e501), 254f));
    let _e505 = i_2;
    let _e508 = unnamed_4.B_CRV[_e505];
    let _e509 = i_2;
    let _e513 = unnamed_4.B_CRV[(_e509 + 1i)];
    let _e514 = x_2;
    let _e515 = i_2;
    return mix(_e508, _e513, (_e514 - f32(_e515)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e497 = (*h_2);
    p = (abs(((fract((vec3(_e497) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e507 = p;
    return clamp(_e507, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e499 = (*c_1)[0u];
    let _e501 = K;
    let _e507 = K[3u];
    p_1 = abs(((fract((vec3(_e499) + _e501.xyz)) * 6f) - vec3(_e507)));
    let _e512 = (*c_1)[2u];
    let _e514 = K[0u];
    let _e516 = p_1;
    let _e518 = K[0u];
    let _e523 = (*c_1)[1u];
    return (mix(vec3(_e514), clamp((_e516 - vec3(_e518)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e523)) * _e512);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e499 = (*h_3);
    let _e501 = (*center);
    a_2 = (((_e499 * 360f) - _e501) + 180f);
    let _e504 = a_2;
    let _e505 = a_2;
    m = (_e504 - (360f * floor((_e505 / 360f))));
    let _e510 = m;
    return abs((_e510 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_40: f32;
    var param_41: f32;

    let _e503 = (*hue);
    param_40 = _e503;
    let _e504 = (*cen);
    param_41 = _e504;
    let _e505 = hueDist_u0028_f1_u003b_f1_u003b((&param_40), (&param_41));
    w = max((1f - (_e505 / 40f)), 0f);
    let _e509 = w;
    let _e510 = w;
    let _e512 = w;
    w = ((_e509 * _e510) * (3f - (2f * _e512)));
    let _e516 = w;
    let _e517 = (*dh);
    let _e518 = (*ds);
    let _e519 = (*dl);
    return (vec3<f32>(_e517, _e518, _e519) * _e516);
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
    let _e504 = (*c_2)[1u];
    let _e506 = (*c_2)[2u];
    if (_e504 >= _e506) {
        let _e509 = (*c_2)[1u];
        let _e511 = (*c_2)[2u];
        let _e513 = K_1[0u];
        let _e515 = K_1[1u];
        local = vec4<f32>(_e509, _e511, _e513, _e515);
    } else {
        let _e518 = (*c_2)[2u];
        let _e520 = (*c_2)[1u];
        let _e522 = K_1[3u];
        let _e524 = K_1[2u];
        local = vec4<f32>(_e518, _e520, _e522, _e524);
    }
    let _e526 = local;
    p_2 = _e526;
    let _e528 = (*c_2)[0u];
    let _e530 = p_2[0u];
    if (_e528 >= _e530) {
        let _e533 = (*c_2)[0u];
        let _e535 = p_2[1u];
        let _e537 = p_2[2u];
        let _e539 = p_2[0u];
        local_1 = vec4<f32>(_e533, _e535, _e537, _e539);
    } else {
        let _e542 = p_2[0u];
        let _e544 = p_2[1u];
        let _e546 = p_2[3u];
        let _e548 = (*c_2)[0u];
        local_1 = vec4<f32>(_e542, _e544, _e546, _e548);
    }
    let _e550 = local_1;
    q = _e550;
    let _e552 = q[0u];
    let _e554 = q[3u];
    let _e556 = q[1u];
    d = (_e552 - min(_e554, _e556));
    e = 0.0000000001f;
    let _e560 = q[2u];
    let _e562 = q[3u];
    let _e564 = q[1u];
    let _e566 = d;
    let _e568 = e;
    let _e573 = d;
    let _e575 = q[0u];
    let _e576 = e;
    let _e580 = q[0u];
    return vec3<f32>(abs((_e560 + ((_e562 - _e564) / ((6f * _e566) + _e568)))), (_e573 / (_e575 + _e576)), _e580);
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

    let _e509 = (*rgbIn);
    rgb = clamp(_e509, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e511 = rgb;
    y = dot(_e511, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e514 = rgb[2u];
    let _e515 = y;
    let _e519 = rgb[0u];
    let _e520 = y;
    cc = vec2<f32>(((_e514 - _e515) * 0.564f), ((_e519 - _e520) * 0.713f));
    let _e524 = cc;
    let _e526 = (*skinRange);
    q_1 = ((_e524 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e526)));
    let _e530 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e530)));
    let _e535 = rgb[0u];
    let _e537 = rgb[1u];
    let _e539 = rgb[2u];
    mx = max(_e535, max(_e537, _e539));
    let _e543 = rgb[0u];
    let _e545 = rgb[1u];
    let _e547 = rgb[2u];
    mn = min(_e543, min(_e545, _e547));
    let _e550 = mx;
    let _e551 = mn;
    let _e553 = mx;
    sat = ((_e550 - _e551) / max(_e553, 0.001f));
    let _e556 = sat;
    let _e558 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e556) * (1f - smoothstep(0.52f, 0.7f, _e558)));
    let _e563 = rgb[1u];
    let _e565 = rgb[2u];
    let _e568 = rgb[0u];
    let _e570 = rgb[2u];
    hr = ((_e563 - _e565) / max((_e568 - _e570), 0.001f));
    let _e574 = hr;
    let _e576 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e574) * (1f - smoothstep(0.52f, 0.66f, _e576)));
    let _e581 = rgb[0u];
    let _e583 = rgb[1u];
    let _e587 = rgb[1u];
    let _e589 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e581 - _e583)) * smoothstep(-0.01f, 0.04f, (_e587 - _e589)));
    let _e593 = e_1;
    let _e594 = sw;
    let _e596 = hw;
    let _e598 = ord;
    return (((_e593 * _e594) * _e596) * _e598);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e504 = (*lod_4);
    let _e507 = (*size);
    o = (vec2((exp2(_e504) * 0.6f)) / _e507);
    let _e510 = (*lod_4);
    let _e511 = (*blurScale);
    l_2 = max((_e510 - _e511), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e514 = (*uv_4);
    let _e515 = l_2;
    let _e516 = textureSampleLevel(T_blurT, sLin, _e514, _e515);
    let _e518 = z;
    let _e519 = u;
    s = (clamp(_e516.xyz, _e518, _e519) * 0.4f);
    let _e522 = (*uv_4);
    let _e524 = o[0u];
    let _e527 = l_2;
    let _e528 = textureSampleLevel(T_blurT, sLin, (_e522 + vec2<f32>(_e524, 0f)), _e527);
    let _e530 = z;
    let _e531 = u;
    let _e534 = s;
    s = (_e534 + (clamp(_e528.xyz, _e530, _e531) * 0.15f));
    let _e536 = (*uv_4);
    let _e538 = o[0u];
    let _e541 = l_2;
    let _e542 = textureSampleLevel(T_blurT, sLin, (_e536 - vec2<f32>(_e538, 0f)), _e541);
    let _e544 = z;
    let _e545 = u;
    let _e548 = s;
    s = (_e548 + (clamp(_e542.xyz, _e544, _e545) * 0.15f));
    let _e550 = (*uv_4);
    let _e552 = o[1u];
    let _e555 = l_2;
    let _e556 = textureSampleLevel(T_blurT, sLin, (_e550 + vec2<f32>(0f, _e552)), _e555);
    let _e558 = z;
    let _e559 = u;
    let _e562 = s;
    s = (_e562 + (clamp(_e556.xyz, _e558, _e559) * 0.15f));
    let _e564 = (*uv_4);
    let _e566 = o[1u];
    let _e569 = l_2;
    let _e570 = textureSampleLevel(T_blurT, sLin, (_e564 - vec2<f32>(0f, _e566)), _e569);
    let _e572 = z;
    let _e573 = u;
    let _e576 = s;
    s = (_e576 + (clamp(_e570.xyz, _e572, _e573) * 0.15f));
    let _e578 = s;
    return _e578;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_42: vec3<f32>;
    var param_43: f32;

    let _e500 = (*rgb_1);
    y_1 = dot(clamp(_e500, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e503 = (*rgb_1);
    param_42 = _e503;
    let _e504 = (*skinRange_1);
    param_43 = _e504;
    let _e505 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_42), (&param_43));
    let _e506 = y_1;
    let _e509 = y_1;
    return ((_e505 * smoothstep(0.07f, 0.2f, _e506)) * (1f - smoothstep(0.93f, 1f, _e509)));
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

    let _e523 = unnamed_2.B_P[12i];
    let _e525 = (abs(_e523) > 0.001f);
    phi_6820_ = _e525;
    if _e525 {
        let _e526 = (*skinGain);
        let _e528 = (*skinReg);
        phi_6820_ = ((_e526 > 0f) || (_e528 > 0.5f));
    }
    let _e532 = phi_6820_;
    if !(_e532) {
        let _e534 = (*c_3);
        return _e534;
    }
    let _e537 = unnamed_2.B_P[13i];
    rng = _e537;
    let _e538 = (*c_3);
    param_44 = _e538;
    let _e539 = rng;
    param_45 = _e539;
    let _e540 = skinMask_u0028_vf3_u003b_f1_u003b((&param_44), (&param_45));
    sk = _e540;
    let _e541 = (*skinReg);
    if (_e541 > 0.5f) {
        let _e543 = (*regMask);
        let _e545 = sk;
        sk = (_e545 * smoothstep(0.08f, 0.55f, _e543));
    } else {
        let _e547 = (*skinGain);
        let _e548 = sk;
        sk = (_e548 * _e547);
    }
    let _e550 = sk;
    let _e552 = (*skinReg);
    if ((_e550 > 0f) && (_e552 < 0.5f)) {
        let _e556 = (*size_1)[0u];
        let _e558 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e556, _e558) * 0.008f)), 2f, 8f);
        let _e563 = (*uv_5);
        param_46 = _e563;
        let _e564 = lod_5;
        param_47 = _e564;
        let _e565 = (*size_1);
        param_48 = _e565;
        let _e566 = (*blurScale_1);
        param_49 = _e566;
        let _e567 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_46), (&param_47), (&param_48), (&param_49));
        param_50 = _e567;
        let _e568 = rng;
        param_51 = _e568;
        let _e569 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
        let _e571 = sk;
        sk = (_e571 * smoothstep(0.03f, 0.4f, _e569));
    }
    let _e573 = sk;
    if (_e573 > 0f) {
        let _e575 = (*c_3);
        yy = dot(_e575, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e577 = (*c_3);
        I = dot(_e577, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e579 = (*c_3);
        Q = dot(_e579, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e583 = unnamed_2.B_P[12i];
        let _e586 = sk;
        ang = ((-(_e583) * 0.32f) * _e586);
        let _e588 = ang;
        ca = cos(_e588);
        let _e590 = ang;
        sa = sin(_e590);
        let _e592 = I;
        let _e593 = ca;
        let _e595 = Q;
        let _e596 = sa;
        I2_ = ((_e592 * _e593) - (_e595 * _e596));
        let _e599 = I;
        let _e600 = sa;
        let _e602 = Q;
        let _e603 = ca;
        Q2_ = ((_e599 * _e600) + (_e602 * _e603));
        let _e606 = yy;
        let _e607 = I2_;
        let _e610 = Q2_;
        let _e613 = yy;
        let _e614 = I2_;
        let _e617 = Q2_;
        let _e620 = yy;
        let _e621 = I2_;
        let _e624 = Q2_;
        (*c_3) = max(vec3<f32>(((_e606 + (0.956f * _e607)) + (0.621f * _e610)), ((_e613 - (0.272f * _e614)) - (0.647f * _e617)), ((_e620 - (1.106f * _e621)) + (1.703f * _e624))), vec3<f32>(0f, 0f, 0f));
    }
    let _e629 = (*c_3);
    return _e629;
}

fn flashBurn_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e497 = (*c_4);
    gl2_ = dot(_e497, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e499 = (*c_4);
    let _e500 = gl2_;
    let _e502 = gl2_;
    let _e507 = unnamed_2.B_P[17i];
    let _e511 = unnamed_2.B_P[19i];
    return mix(_e499, vec3(_e500), vec3((((smoothstep(0.7f, 1.05f, _e502) * 0.55f) * _e507) * _e511)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_5: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_52: f32;

    let _e502 = unnamed_2.B_P[14i];
    let _e503 = (*imgBlack);
    fd = (_e502 * clamp((1f - (_e503 / 0.14f)), 0.3f, 1f));
    let _e510 = unnamed_2.B_P[74i];
    param_52 = (_e510 / 360f);
    let _e512 = hue2rgb_u0028_f1_u003b((&param_52));
    let _e516 = unnamed_2.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e512 * 1.15f), vec3((clamp(_e516, 0f, 1f) * 0.8f)));
    let _e521 = (*c_5);
    let _e522 = fd;
    let _e526 = fd;
    let _e528 = (*c_5);
    let _e534 = fog;
    return ((_e521 * (1f - (_e522 * 0.04f))) + ((pow(clamp((vec3(1f) - _e528), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e526 * 0.17f)) * _e534));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e498 = (*a_3);
    let _e499 = (*b_2);
    let _e500 = (*c_6);
    return select(_e498, _e499, _e500);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e497 = (*a_4);
    let _e498 = (*b_3);
    return (_e497 >= _e498);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e496 = (*c_7);
    return pow(max(_e496, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e502 = (*x_3)[0u];
    let _e504 = (*x_3)[1u];
    let _e506 = (*x_3)[2u];
    m_1 = max(_e502, max(_e504, _e506));
    let _e509 = m_1;
    let _e510 = (*knee);
    if (_e509 <= _e510) {
        let _e512 = (*x_3);
        return _e512;
    }
    let _e513 = (*knee);
    a_5 = max((1f - _e513), 0.001f);
    let _e516 = (*knee);
    let _e517 = a_5;
    let _e518 = m_1;
    let _e519 = (*knee);
    let _e521 = a_5;
    m2_ = (_e516 + (_e517 * tanh(((_e518 - _e519) / _e521))));
    let _e526 = (*x_3);
    let _e527 = m2_;
    let _e528 = m_1;
    y_2 = (_e526 * (_e527 / _e528));
    let _e531 = y_2;
    let _e532 = m2_;
    let _e534 = m_1;
    return mix(_e531, vec3(_e532), vec3(smoothstep(1f, 2.2f, _e534)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e496 = (*c_8);
    return pow(max(_e496, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_53: f32;

    let _e499 = (*hueDeg);
    param_53 = fract((_e499 / 360f));
    let _e502 = hue2rgb_u0028_f1_u003b((&param_53));
    col = _e502;
    let _e503 = col;
    let _e505 = col;
    let _e506 = (*L);
    col = mix((_e503 * vec3<f32>(1f, 0.55f, 0.45f)), _e505, vec3(smoothstep(0.05f, 0.6f, _e506)));
    let _e510 = col;
    let _e511 = (*L);
    return mix(_e510, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e511))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e498 = (*p_3)[0u];
    let _e500 = (*p_3)[1u];
    let _e502 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e498, _e500, _e502) * 0.1031f));
    let _e506 = p3_;
    let _e507 = p3_;
    let _e512 = p3_;
    p3_ = (_e512 + vec3(dot(_e506, (_e507.yzx + vec3(33.33f)))));
    let _e516 = p3_[0u];
    let _e518 = p3_[1u];
    let _e521 = p3_[2u];
    return fract(((_e516 + _e518) * _e521));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_54: vec2<f32>;

    let _e498 = (*c_9);
    let _e499 = (*seed);
    param_54 = (_e498 + vec2(_e499));
    let _e502 = dl_hash12_u0028_vf2_u003b((&param_54));
    return ((_e502 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e497 = (*d_1);
    let _e498 = (*d_1);
    t = max(0f, (1f - ((_e497 * _e498) * 0.25f)));
    let _e503 = t;
    let _e504 = t;
    return (_e503 * _e504);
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

    let _e515 = (*p_4);
    i_3 = floor(_e515);
    let _e517 = (*p_4);
    let _e518 = i_3;
    f_4 = (_e517 - _e518);
    let _e520 = (*sigma);
    let _e522 = (*sigma);
    inv = (1f / ((2f * _e520) * _e522));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e525 = k;
        if (_e525 < 4i) {
            let _e528 = f_4[0u];
            let _e529 = k;
            dx = (_e528 - f32((_e529 - 1i)));
            let _e534 = f_4[1u];
            let _e535 = k;
            dy = (_e534 - f32((_e535 - 1i)));
            let _e539 = k;
            let _e540 = dx;
            let _e542 = dx;
            let _e544 = inv;
            let _e547 = dx;
            param_55 = _e547;
            let _e548 = dl_win_u0028_f1_u003b((&param_55));
            wx[_e539] = (exp(((-(_e540) * _e542) * _e544)) * _e548);
            let _e551 = k;
            let _e552 = dy;
            let _e554 = dy;
            let _e556 = inv;
            let _e559 = dy;
            param_56 = _e559;
            let _e560 = dl_win_u0028_f1_u003b((&param_56));
            wy[_e551] = (exp(((-(_e552) * _e554) * _e556)) * _e560);
            let _e563 = k;
            let _e565 = wx[_e563];
            let _e566 = k;
            let _e568 = wx[_e566];
            let _e570 = nx;
            nx = (_e570 + (_e565 * _e568));
            let _e572 = k;
            let _e574 = wy[_e572];
            let _e575 = k;
            let _e577 = wy[_e575];
            let _e579 = ny;
            ny = (_e579 + (_e574 * _e577));
            continue;
        } else {
            break;
        }
        continuing {
            let _e581 = k;
            k = (_e581 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e583 = y_3;
        if (_e583 < 4i) {
            x_4 = 0i;
            loop {
                let _e585 = x_4;
                if (_e585 < 4i) {
                    let _e587 = x_4;
                    let _e589 = wx[_e587];
                    let _e590 = y_3;
                    let _e592 = wy[_e590];
                    let _e594 = i_3;
                    let _e595 = x_4;
                    let _e598 = y_3;
                    param_57 = (_e594 + vec2<f32>(f32((_e595 - 1i)), f32((_e598 - 1i))));
                    let _e603 = (*seed_1);
                    param_58 = _e603;
                    let _e604 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_57), (&param_58));
                    let _e606 = acc;
                    acc = (_e606 + ((_e589 * _e592) * _e604));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e608 = x_4;
                    x_4 = (_e608 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e610 = y_3;
            y_3 = (_e610 + 1i);
        }
    }
    let _e612 = acc;
    let _e613 = nx;
    let _e614 = ny;
    return (_e612 / sqrt((_e613 * _e614)));
}

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_538_: bool;

    j = 0i;
    loop {
        let _e498 = j;
        let _e499 = (_e498 < 3i);
        phi_538_ = _e499;
        if _e499 {
            let _e500 = j;
            let _e504 = unnamed_1.AZAR[(_e500 * 40i)];
            let _e505 = (*semilla);
            phi_538_ = (_e504 != _e505);
        }
        let _e508 = phi_538_;
        if _e508 {
            let _e509 = j;
            j = (_e509 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e511 = j;
    let _e514 = (*n);
    let _e520 = unnamed_1.AZAR[(((_e511 * 40i) + 1i) + i32((_e514 + 0.5f)))];
    return _e520;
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

    let _e660 = (*fuvDown)[0u];
    let _e662 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e660, (1f - _e662));
    let _e666 = (*outSize)[0u];
    let _e668 = (*outSize)[1u];
    mx_1 = max(_e666, _e668);
    let _e670 = (*leakSeed);
    if (_e670 > 0.5f) {
        let _e672 = (*leakSeed);
        param_59 = _e672;
        param_60 = 0f;
        let _e673 = azar_u0028_f1_u003b_f1_u003b((&param_59), (&param_60));
        let _e674 = (*leakSeed);
        param_61 = _e674;
        param_62 = 1f;
        let _e675 = azar_u0028_f1_u003b_f1_u003b((&param_61), (&param_62));
        local_2 = (vec2<f32>(_e673, _e675) * 60f);
    } else {
        local_2 = vec2<f32>(0f, 0f);
    }
    let _e678 = local_2;
    sv = _e678;
    let _e679 = (*outSize);
    let _e681 = mx_1;
    hx = ((_e679 * 0.5f) / vec2(_e681));
    let _e684 = fuv;
    let _e687 = (*outSize);
    let _e689 = mx_1;
    Q_1 = (((_e684 - vec2(0.5f)) * _e687) / vec2(_e689));
    let _e692 = (*leakType);
    ty = i32((_e692 + 0.5f));
    let _e695 = (*leakAngle);
    a0_ = (_e695 * 0.017453292f);
    let _e697 = a0_;
    let _e699 = a0_;
    dir = vec2<f32>(cos(_e697), -(sin(_e699)));
    let _e704 = dir[1u];
    let _e707 = dir[0u];
    per = vec2<f32>(-(_e704), _e707);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e709 = ty;
    if (_e709 == 0i) {
        i_4 = 0i;
        loop {
            let _e711 = i_4;
            if (_e711 < 2i) {
                let _e713 = i_4;
                fi = f32(_e713);
                let _e715 = a0_;
                let _e716 = fi;
                ang_1 = (_e715 + (_e716 * 2.4f));
                let _e719 = ang_1;
                let _e721 = ang_1;
                dr = vec2<f32>(cos(_e719), -(sin(_e721)));
                let _e725 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e725 * 0.6f));
                let _e728 = fuv;
                let _e729 = sc;
                let _e731 = (*outSize);
                let _e733 = mx_1;
                q_2 = (((_e728 - _e729) * _e731) / vec2(_e733));
                let _e736 = q_2;
                dist = length(_e736);
                let _e738 = q_2;
                let _e740 = dr[1u];
                let _e743 = dr[0u];
                along = dot(_e738, vec2<f32>(-(_e740), _e743));
                let _e746 = q_2;
                let _e747 = dr;
                radial = dot(_e746, _e747);
                let _e749 = q_2;
                let _e753 = fi;
                let _e757 = sv;
                let _e759 = fi;
                param_63 = ((((_e749 * 3f) + vec2(11f)) + vec2((_e753 * 17f))) + _e757);
                param_64 = 0.9f;
                param_65 = (5f + _e759);
                let _e761 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_63), (&param_64), (&param_65));
                n1_ = _e761;
                let _e762 = along;
                let _e764 = radial;
                let _e767 = fi;
                let _e771 = sv;
                let _e773 = fi;
                param_66 = ((vec2<f32>((_e762 * 5f), (_e764 * 0.8f)) + vec2((_e767 * 13f))) + _e771);
                param_67 = 0.8f;
                param_68 = (9f + _e773);
                let _e775 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_66), (&param_67), (&param_68));
                streak = _e775;
                let _e776 = dist;
                prof = exp((-(_e776) * 2.7f));
                let _e780 = prof;
                let _e781 = n1_;
                let _e786 = streak;
                let _e791 = (*leak);
                let _e794 = fi;
                L_1 = (((((_e780 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e781)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e786)))) * _e791) * 1.4f) / (1f + (0.9f * _e794)));
                let _e798 = (*leakHue);
                let _e799 = fi;
                let _e802 = L_1;
                param_69 = _e802;
                param_70 = (_e798 + (_e799 * 28f));
                let _e803 = leakColor_u0028_f1_u003b_f1_u003b((&param_69), (&param_70));
                param_71 = _e803;
                let _e804 = toLin22_u0028_vf3_u003b((&param_71));
                let _e805 = L_1;
                let _e808 = acc_1;
                acc_1 = (_e808 + ((_e804 * _e805) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e810 = i_4;
                i_4 = (_e810 + 1i);
            }
        }
    } else {
        let _e812 = ty;
        if (_e812 == 1i) {
            let _e815 = hx[0u];
            let _e817 = dir[0u];
            let _e822 = hx[1u];
            let _e824 = dir[1u];
            tt = min((_e815 / max(abs(_e817), 0.001f)), (_e822 / max(abs(_e824), 0.001f)));
            let _e829 = dir;
            let _e830 = tt;
            sc_1 = ((_e829 * _e830) * 1.02f);
            let _e833 = Q_1;
            let _e834 = sc_1;
            dist_1 = length((_e833 - _e834));
            let _e837 = Q_1;
            let _e841 = sv;
            param_72 = (((_e837 * 2.4f) + vec2(7f)) + _e841);
            param_73 = 0.9f;
            param_74 = 21f;
            let _e843 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
            n1_1 = _e843;
            let _e844 = dist_1;
            let _e849 = n1_1;
            let _e854 = (*leak);
            L_2 = (((exp(-(pow((_e844 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e849)))) * _e854) * 1.7f);
            let _e857 = L_2;
            param_75 = _e857;
            let _e858 = (*leakHue);
            param_76 = _e858;
            let _e859 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
            param_77 = _e859;
            let _e860 = toLin22_u0028_vf3_u003b((&param_77));
            let _e861 = L_2;
            let _e864 = acc_1;
            acc_1 = (_e864 + ((_e860 * _e861) * 0.8f));
        } else {
            let _e866 = ty;
            if (_e866 == 2i) {
                let _e868 = Q_1;
                let _e869 = dir;
                sp = dot(_e868, _e869);
                let _e871 = Q_1;
                let _e872 = per;
                tp = dot(_e871, _e872);
                let _e874 = sp;
                z1_ = ((_e874 - 0.27f) / 0.085f);
                let _e877 = sp;
                z2_ = ((_e877 - 0.27f) / 0.34f);
                let _e880 = z1_;
                let _e882 = z1_;
                let _e885 = z2_;
                let _e887 = z2_;
                band = (exp((-(_e880) * _e882)) + (0.35f * exp((-(_e885) * _e887))));
                let _e892 = tp;
                let _e897 = sv;
                param_78 = ((vec2<f32>((_e892 * 3.2f), 0.5f) + vec2(31f)) + _e897);
                param_79 = 0.8f;
                param_80 = 31f;
                let _e899 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
                v_2 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e899)));
                let _e903 = band;
                let _e904 = v_2;
                let _e906 = tp;
                let _e911 = (*leak);
                L_3 = ((((_e903 * _e904) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e906)))) * _e911) * 1.4f);
                let _e914 = (*leakHue);
                let _e915 = sp;
                let _e918 = L_3;
                param_81 = _e918;
                param_82 = (_e914 + (14f * _e915));
                let _e919 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
                param_83 = _e919;
                let _e920 = toLin22_u0028_vf3_u003b((&param_83));
                let _e921 = L_3;
                let _e924 = acc_1;
                acc_1 = (_e924 + ((_e920 * _e921) * 0.8f));
            } else {
                let _e926 = ty;
                if (_e926 == 3i) {
                    let _e929 = hx[0u];
                    let _e931 = dir[0u];
                    let _e936 = hx[1u];
                    let _e938 = dir[1u];
                    tt_1 = min((_e929 / max(abs(_e931), 0.001f)), (_e936 / max(abs(_e938), 0.001f)));
                    let _e943 = dir;
                    let _e944 = tt_1;
                    sc_2 = ((_e943 * _e944) * 1.05f);
                    let _e947 = dir;
                    ax = -(_e947);
                    let _e949 = Q_1;
                    let _e950 = sc_2;
                    r_2 = (_e949 - _e950);
                    let _e952 = r_2;
                    let _e953 = ax;
                    along_1 = dot(_e952, _e953);
                    let _e955 = r_2;
                    let _e957 = ax[1u];
                    let _e960 = ax[0u];
                    lat = dot(_e955, vec2<f32>(-(_e957), _e960));
                    let _e963 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e963, 0f)));
                    let _e967 = lat;
                    let _e969 = along_1;
                    let _e974 = sv;
                    param_84 = ((vec2<f32>((_e967 * 7f), (_e969 * 2f)) + vec2(41f)) + _e974);
                    param_85 = 0.8f;
                    param_86 = 33f;
                    let _e976 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                    n1_2 = _e976;
                    let _e977 = lat;
                    let _e978 = w_1;
                    zl = (_e977 / _e978);
                    let _e980 = zl;
                    let _e982 = zl;
                    let _e985 = along_1;
                    let _e991 = along_1;
                    let _e994 = n1_2;
                    let _e999 = (*leak);
                    L_4 = (((((exp((-(_e980) * _e982)) * exp((-(max(_e985, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e991)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e994)))) * _e999) * 2f);
                    let _e1002 = (*leakHue);
                    let _e1003 = along_1;
                    let _e1006 = L_4;
                    param_87 = _e1006;
                    param_88 = (_e1002 + (20f * _e1003));
                    let _e1007 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                    param_89 = _e1007;
                    let _e1008 = toLin22_u0028_vf3_u003b((&param_89));
                    let _e1009 = L_4;
                    let _e1012 = acc_1;
                    acc_1 = (_e1012 + ((_e1008 * _e1009) * 0.8f));
                } else {
                    let _e1014 = ty;
                    if (_e1014 == 4i) {
                        let _e1016 = Q_1;
                        let _e1017 = dir;
                        let _e1019 = dir;
                        let _e1021 = hx;
                        sp_1 = (dot(_e1016, _e1017) / max(dot(abs(_e1019), _e1021), 0.001f));
                        let _e1025 = Q_1;
                        let _e1029 = sv;
                        param_90 = (((_e1025 * 1.7f) + vec2(3f)) + _e1029);
                        param_91 = 1f;
                        param_92 = 41f;
                        let _e1031 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                        n1_3 = _e1031;
                        let _e1032 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1032);
                        let _e1034 = sm;
                        let _e1035 = sm;
                        let _e1037 = n1_3;
                        let _e1042 = (*leak);
                        L_5 = ((((_e1034 * _e1035) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1037)))) * _e1042) * 1.15f);
                        let _e1045 = (*leakHue);
                        let _e1046 = sp_1;
                        let _e1049 = L_5;
                        param_93 = _e1049;
                        param_94 = (_e1045 + (22f * _e1046));
                        let _e1050 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                        param_95 = _e1050;
                        let _e1051 = toLin22_u0028_vf3_u003b((&param_95));
                        let _e1052 = L_5;
                        let _e1055 = acc_1;
                        acc_1 = (_e1055 + ((_e1051 * _e1052) * 0.8f));
                    } else {
                        let _e1057 = ty;
                        if (_e1057 == 6i) {
                            let _e1059 = (*leakSeed);
                            s_1 = (_e1059 + 1f);
                            let _e1061 = (*leakSeed);
                            param_96 = _e1061;
                            param_97 = 2f;
                            let _e1062 = azar_u0028_f1_u003b_f1_u003b((&param_96), (&param_97));
                            ns = (1i + i32(floor((_e1062 * 2.999f))));
                            i_5 = 0i;
                            loop {
                                let _e1067 = i_5;
                                if (_e1067 < 3i) {
                                    let _e1069 = i_5;
                                    let _e1070 = ns;
                                    if (_e1069 >= _e1070) {
                                        break;
                                    }
                                    let _e1072 = i_5;
                                    fi_1 = f32(_e1072);
                                    let _e1074 = fi_1;
                                    k_1 = (10f * _e1074);
                                    let _e1076 = a0_;
                                    let _e1077 = k_1;
                                    let _e1080 = (*leakSeed);
                                    param_98 = _e1080;
                                    param_99 = (3f + (1.2f * _e1077));
                                    let _e1081 = azar_u0028_f1_u003b_f1_u003b((&param_98), (&param_99));
                                    let _e1085 = fi_1;
                                    let _e1086 = k_1;
                                    let _e1089 = (*leakSeed);
                                    param_100 = _e1089;
                                    param_101 = (4f + (1.2f * _e1086));
                                    let _e1090 = azar_u0028_f1_u003b_f1_u003b((&param_100), (&param_101));
                                    ang_2 = ((_e1076 + ((_e1081 - 0.5f) * 5.4f)) + (_e1085 * (1.5f + (1.8f * _e1090))));
                                    let _e1095 = ang_2;
                                    let _e1097 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1095), -(sin(_e1097)));
                                    let _e1102 = hx[0u];
                                    let _e1104 = dr_1[0u];
                                    let _e1109 = hx[1u];
                                    let _e1111 = dr_1[1u];
                                    tt_2 = min((_e1102 / max(abs(_e1104), 0.001f)), (_e1109 / max(abs(_e1111), 0.001f)));
                                    let _e1116 = dr_1;
                                    let _e1117 = tt_2;
                                    let _e1119 = k_1;
                                    let _e1122 = (*leakSeed);
                                    param_102 = _e1122;
                                    param_103 = (5f + (1.2f * _e1119));
                                    let _e1123 = azar_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                                    sc_3 = ((_e1116 * _e1117) * mix(0.8f, 1.14f, _e1123));
                                    let _e1126 = k_1;
                                    let _e1129 = (*leakSeed);
                                    param_104 = _e1129;
                                    param_105 = (6f + (1.2f * _e1126));
                                    let _e1130 = azar_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    phi = (_e1130 * 6.2832f);
                                    let _e1132 = k_1;
                                    let _e1135 = (*leakSeed);
                                    param_106 = _e1135;
                                    param_107 = (7f + (1.2f * _e1132));
                                    let _e1136 = azar_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    st = _e1136;
                                    let _e1137 = phi;
                                    let _e1139 = phi;
                                    e1_ = vec2<f32>(cos(_e1137), sin(_e1139));
                                    let _e1143 = e1_[1u];
                                    let _e1146 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1143), _e1146);
                                    let _e1148 = k_1;
                                    let _e1151 = (*leakSeed);
                                    param_108 = _e1151;
                                    param_109 = (8f + (1.2f * _e1148));
                                    let _e1152 = azar_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    ra = mix(0.12f, 0.52f, _e1152);
                                    let _e1154 = ra;
                                    let _e1155 = k_1;
                                    let _e1158 = (*leakSeed);
                                    param_110 = _e1158;
                                    param_111 = (9f + (1.2f * _e1155));
                                    let _e1159 = azar_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    rb = (_e1154 * mix(0.22f, 1f, _e1159));
                                    let _e1162 = st;
                                    let _e1164 = st;
                                    if ((_e1162 > 0.34f) && (_e1164 < 0.67f)) {
                                        let _e1167 = k_1;
                                        let _e1170 = (*leakSeed);
                                        param_112 = _e1170;
                                        param_113 = (10f + (1.2f * _e1167));
                                        let _e1171 = azar_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                        ra = mix(0.55f, 1.1f, _e1171);
                                        let _e1173 = k_1;
                                        let _e1176 = (*leakSeed);
                                        param_114 = _e1176;
                                        param_115 = (11f + (1.2f * _e1173));
                                        let _e1177 = azar_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                        rb = mix(0.035f, 0.11f, _e1177);
                                    }
                                    let _e1179 = Q_1;
                                    let _e1180 = sc_3;
                                    q_3 = (_e1179 - _e1180);
                                    let _e1182 = q_3;
                                    let _e1183 = e1_;
                                    let _e1185 = ra;
                                    uu = (dot(_e1182, _e1183) / _e1185);
                                    let _e1187 = q_3;
                                    let _e1188 = e2_;
                                    let _e1190 = rb;
                                    vv = (dot(_e1187, _e1188) / _e1190);
                                    let _e1192 = uu;
                                    let _e1193 = uu;
                                    let _e1195 = vv;
                                    let _e1196 = vv;
                                    d2_ = ((_e1192 * _e1193) + (_e1195 * _e1196));
                                    let _e1199 = d2_;
                                    lobe = exp((-(pow(_e1199, 0.8f)) * 1.3f));
                                    let _e1204 = st;
                                    if (_e1204 >= 0.67f) {
                                        let _e1206 = k_1;
                                        let _e1209 = (*leakSeed);
                                        param_116 = _e1209;
                                        param_117 = (12f + (1.2f * _e1206));
                                        let _e1210 = azar_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                        R = mix(0.22f, 0.42f, _e1210);
                                        let _e1212 = d2_;
                                        let _e1214 = ra;
                                        let _e1216 = R;
                                        zr = (((sqrt(_e1212) * _e1214) - _e1216) / 0.05f);
                                        let _e1219 = lobe;
                                        let _e1221 = zr;
                                        let _e1223 = zr;
                                        let _e1227 = d2_;
                                        lobe = ((0.8f * _e1219) + ((0.5f * exp((-(_e1221) * _e1223))) * exp((-(_e1227) * 0.25f))));
                                    }
                                    let _e1233 = uu;
                                    let _e1235 = vv;
                                    let _e1240 = fi_1;
                                    let _e1244 = sv;
                                    let _e1246 = fi_1;
                                    param_118 = (((vec2<f32>((_e1233 * 2.2f), (_e1235 * 3.4f)) + vec2(60f)) + vec2((_e1240 * 9f))) + _e1244);
                                    param_119 = 0.85f;
                                    param_120 = (61f + (_e1246 * 7f));
                                    let _e1249 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_118), (&param_119), (&param_120));
                                    n1_4 = _e1249;
                                    let _e1250 = k_1;
                                    let _e1253 = (*leakSeed);
                                    param_121 = _e1253;
                                    param_122 = (13f + (1.2f * _e1250));
                                    let _e1254 = azar_u0028_f1_u003b_f1_u003b((&param_121), (&param_122));
                                    let _e1256 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1254) / (1f + (0.55f * _e1256)));
                                    let _e1260 = lobe;
                                    let _e1261 = n1_4;
                                    let _e1266 = amp;
                                    let _e1268 = (*leak);
                                    L_6 = ((((_e1260 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1261)))) * _e1266) * _e1268) * 1.7f);
                                    let _e1271 = (*leakHue);
                                    let _e1272 = k_1;
                                    let _e1275 = (*leakSeed);
                                    param_123 = _e1275;
                                    param_124 = (14f + (1.2f * _e1272));
                                    let _e1276 = azar_u0028_f1_u003b_f1_u003b((&param_123), (&param_124));
                                    hue_1 = (_e1271 + ((_e1276 - 0.5f) * 80f));
                                    let _e1280 = L_6;
                                    param_125 = _e1280;
                                    let _e1281 = hue_1;
                                    param_126 = _e1281;
                                    let _e1282 = leakColor_u0028_f1_u003b_f1_u003b((&param_125), (&param_126));
                                    param_127 = _e1282;
                                    let _e1283 = toLin22_u0028_vf3_u003b((&param_127));
                                    let _e1284 = L_6;
                                    let _e1287 = acc_1;
                                    acc_1 = (_e1287 + ((_e1283 * _e1284) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1289 = i_5;
                                    i_5 = (_e1289 + 1i);
                                }
                            }
                        } else {
                            let _e1292 = hx[0u];
                            let _e1294 = Q_1[0u];
                            let _e1298 = hx[1u];
                            let _e1300 = Q_1[1u];
                            e_2 = min((_e1292 - abs(_e1294)), (_e1298 - abs(_e1300)));
                            let _e1305 = Q_1[1u];
                            let _e1307 = Q_1[0u];
                            an = atan2(_e1305, _e1307);
                            let _e1309 = Q_1;
                            let _e1310 = Q_1;
                            ud = (_e1309 / vec2(max(length(_e1310), 0.001f)));
                            let _e1315 = ud;
                            let _e1317 = e_2;
                            let _e1319 = e_2;
                            let _e1326 = sv;
                            param_128 = ((((_e1315 * 2.4f) + vec2<f32>((_e1317 * 4f), (-(_e1319) * 2.6f))) + vec2(17f)) + _e1326);
                            param_129 = 0.8f;
                            param_130 = 51f;
                            let _e1328 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_128), (&param_129), (&param_130));
                            n1_5 = _e1328;
                            let _e1329 = Q_1;
                            let _e1333 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1329 + vec2(0.0001f))), _e1333), -1f, 1f)));
                            let _e1338 = e_2;
                            let _e1343 = n1_5;
                            let _e1348 = side;
                            let _e1350 = (*leak);
                            L_7 = ((((exp((-(max(_e1338, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1343)))) * _e1348) * _e1350) * 1.15f);
                            let _e1353 = (*leakHue);
                            let _e1354 = an;
                            let _e1358 = L_7;
                            param_131 = _e1358;
                            param_132 = (_e1353 + (30f * sin(_e1354)));
                            let _e1359 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                            param_133 = _e1359;
                            let _e1360 = toLin22_u0028_vf3_u003b((&param_133));
                            let _e1361 = L_7;
                            let _e1364 = acc_1;
                            acc_1 = (_e1364 + ((_e1360 * _e1361) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1366 = acc_1;
    return _e1366;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_134: vec2<f32>;
    var param_135: vec2<f32>;
    var param_136: f32;
    var param_137: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e504 = (*fuvDown_1);
    param_134 = _e504;
    let _e505 = (*outSize_1);
    param_135 = _e505;
    let _e508 = unnamed_2.B_P[29i];
    param_136 = _e508;
    let _e511 = unnamed_2.B_P[32i];
    param_137 = _e511;
    let _e514 = unnamed_2.B_P[33i];
    param_138 = _e514;
    let _e517 = unnamed_2.B_P[31i];
    param_139 = _e517;
    let _e520 = unnamed_2.B_P[30i];
    param_140 = _e520;
    let _e521 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
    return _e521;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e501 = (*fuv_1);
    fr = (length((_e501 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e505 = fr;
    let _e508 = unnamed_2.B_P[18i];
    fo = exp(-(pow((_e505 / (0.35f + (0.65f * _e508))), 2f)));
    let _e515 = (*lin);
    fl = pow(max(_e515, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e518 = (*lin);
    let _e521 = unnamed_2.B_P[17i];
    let _e523 = fo;
    let _e528 = fl;
    let _e531 = unnamed_2.B_P[17i];
    let _e533 = fo;
    o_1 = ((_e518 * (1f - ((0.8f * _e521) * (1f - _e523)))) + (_e528 * ((2.3f * _e531) * _e533)));
    let _e537 = (*lin);
    let _e538 = o_1;
    let _e541 = unnamed_2.B_P[19i];
    return mix(_e537, _e538, vec3(_e541));
}

fn l2s1_u0028_f1_u003b(v_3: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e497 = (*v_3);
    if (_e497 <= 0.0031308f) {
        let _e499 = (*v_3);
        local_3 = (_e499 * 12.92f);
    } else {
        let _e501 = (*v_3);
        local_3 = ((1.055f * pow(_e501, 0.41666666f)) - 0.055f);
    }
    let _e505 = local_3;
    return _e505;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_141: f32;
    var param_142: f32;
    var param_143: f32;

    let _e500 = (*v_4)[0u];
    param_141 = max(_e500, 0f);
    let _e502 = l2s1_u0028_f1_u003b((&param_141));
    let _e504 = (*v_4)[1u];
    param_142 = max(_e504, 0f);
    let _e506 = l2s1_u0028_f1_u003b((&param_142));
    let _e508 = (*v_4)[2u];
    param_143 = max(_e508, 0f);
    let _e510 = l2s1_u0028_f1_u003b((&param_143));
    return vec3<f32>(_e502, _e506, _e510);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_6: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e497 = (*a_6);
    let _e498 = (*b_4);
    return (_e497 <= _e498);
}

fn s2l_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param_144: vec3<f32>;
    var param_145: vec3<f32>;
    var param_146: vec3<f32>;
    var param_147: vec3<f32>;
    var param_148: vec3<bool>;

    let _e503 = (*c_10);
    lo = (_e503 / vec3(12.92f));
    let _e506 = (*c_10);
    hi = pow(((max(_e506, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e513 = (*c_10);
    param_144 = _e513;
    param_145 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e514 = c_le_u0028_vf3_u003b_vf3_u003b((&param_144), (&param_145));
    let _e515 = hi;
    param_146 = _e515;
    let _e516 = lo;
    param_147 = _e516;
    param_148 = _e514;
    let _e517 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_146), (&param_147), (&param_148));
    return _e517;
}

fn lyLum_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> f32 {
    let _e496 = (*c_11);
    return dot(_e496, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_149: vec3<f32>;
    var n_1: f32;
    var x_5: f32;

    let _e500 = (*c_12);
    param_149 = _e500;
    let _e501 = lyLum_u0028_vf3_u003b((&param_149));
    l_3 = _e501;
    let _e503 = (*c_12)[0u];
    let _e505 = (*c_12)[1u];
    let _e507 = (*c_12)[2u];
    n_1 = min(_e503, min(_e505, _e507));
    let _e511 = (*c_12)[0u];
    let _e513 = (*c_12)[1u];
    let _e515 = (*c_12)[2u];
    x_5 = max(_e511, max(_e513, _e515));
    let _e518 = n_1;
    if (_e518 < 0f) {
        let _e520 = l_3;
        let _e521 = (*c_12);
        let _e522 = l_3;
        let _e525 = l_3;
        let _e527 = l_3;
        let _e528 = n_1;
        (*c_12) = (vec3(_e520) + (((_e521 - vec3(_e522)) * _e525) / vec3(max((_e527 - _e528), 0.00001f))));
    }
    let _e535 = x_5;
    if (_e535 > 1f) {
        let _e537 = l_3;
        let _e538 = (*c_12);
        let _e539 = l_3;
        let _e542 = l_3;
        let _e545 = x_5;
        let _e546 = l_3;
        (*c_12) = (vec3(_e537) + (((_e538 - vec3(_e539)) * (1f - _e542)) / vec3(max((_e545 - _e546), 0.00001f))));
    }
    let _e553 = (*c_12);
    return _e553;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_13: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_150: vec3<f32>;
    var param_151: vec3<f32>;

    let _e499 = (*c_13);
    let _e500 = (*l_4);
    let _e501 = (*c_13);
    param_150 = _e501;
    let _e502 = lyLum_u0028_vf3_u003b((&param_150));
    param_151 = (_e499 + vec3((_e500 - _e502)));
    let _e506 = lyClip_u0028_vf3_u003b((&param_151));
    return _e506;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_152: vec3<f32>;
    var param_153: vec3<f32>;
    var param_154: f32;
    var param_155: vec3<f32>;
    var param_156: vec3<f32>;
    var param_157: f32;

    let _e505 = (*m_2);
    if (_e505 == 1i) {
        let _e507 = (*B);
        let _e508 = (*S);
        return (_e507 * _e508);
    }
    let _e510 = (*m_2);
    if (_e510 == 2i) {
        let _e512 = (*B);
        let _e515 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e512) * (vec3(1f) - _e515)));
    }
    let _e521 = (*m_2);
    if (_e521 == 3i) {
        let _e523 = (*B);
        let _e525 = (*S);
        let _e527 = (*B);
        let _e531 = (*S);
        let _e537 = (*B);
        return mix(((_e523 * 2f) * _e525), (vec3(1f) - (((vec3(1f) - _e527) * 2f) * (vec3(1f) - _e531))), step(vec3(0.5f), _e537));
    }
    let _e541 = (*m_2);
    if (_e541 == 4i) {
        let _e543 = (*B);
        let _e547 = (*B);
        let _e551 = (*B);
        let _e553 = (*B);
        let _e556 = (*B);
        D = mix((((((_e543 * 16f) - vec3(12f)) * _e547) + vec3(4f)) * _e551), sqrt(max(_e553, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e556));
        let _e560 = (*B);
        let _e561 = (*S);
        let _e565 = (*B);
        let _e567 = (*B);
        let _e572 = (*B);
        let _e573 = (*S);
        let _e577 = D;
        let _e578 = (*B);
        let _e582 = (*S);
        return mix((_e560 - (((vec3(1f) - (_e561 * 2f)) * _e565) * (vec3(1f) - _e567))), (_e572 + (((_e573 * 2f) - vec3(1f)) * (_e577 - _e578))), step(vec3(0.5f), _e582));
    }
    let _e586 = (*m_2);
    if (_e586 == 5i) {
        let _e588 = (*B);
        let _e590 = (*S);
        let _e592 = (*B);
        let _e596 = (*S);
        let _e602 = (*S);
        return mix(((_e588 * 2f) * _e590), (vec3(1f) - (((vec3(1f) - _e592) * 2f) * (vec3(1f) - _e596))), step(vec3(0.5f), _e602));
    }
    let _e606 = (*m_2);
    if (_e606 == 6i) {
        let _e608 = (*B);
        let _e609 = (*S);
        return min(_e608, _e609);
    }
    let _e611 = (*m_2);
    if (_e611 == 7i) {
        let _e613 = (*B);
        let _e614 = (*S);
        return max(_e613, _e614);
    }
    let _e616 = (*m_2);
    if (_e616 == 8i) {
        let _e618 = (*B);
        let _e619 = (*S);
        return min((_e618 / max((vec3(1f) - _e619), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e625 = (*m_2);
    if (_e625 == 9i) {
        let _e627 = (*B);
        let _e630 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e627) / max(_e630, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e636 = (*m_2);
    if (_e636 == 10i) {
        let _e638 = (*B);
        let _e639 = (*S);
        return abs((_e638 - _e639));
    }
    let _e642 = (*m_2);
    if (_e642 == 11i) {
        let _e644 = (*B);
        let _e645 = (*S);
        let _e647 = (*B);
        let _e649 = (*S);
        return ((_e644 + _e645) - ((_e647 * 2f) * _e649));
    }
    let _e652 = (*m_2);
    if (_e652 == 12i) {
        let _e654 = (*B);
        let _e655 = (*S);
        return min((_e654 + _e655), vec3<f32>(1f, 1f, 1f));
    }
    let _e658 = (*m_2);
    if (_e658 == 13i) {
        let _e660 = (*B);
        param_152 = _e660;
        let _e661 = lyLum_u0028_vf3_u003b((&param_152));
        let _e662 = (*S);
        param_153 = _e662;
        param_154 = _e661;
        let _e663 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_153), (&param_154));
        return _e663;
    }
    let _e664 = (*m_2);
    if (_e664 == 14i) {
        let _e666 = (*S);
        param_155 = _e666;
        let _e667 = lyLum_u0028_vf3_u003b((&param_155));
        let _e668 = (*B);
        param_156 = _e668;
        param_157 = _e667;
        let _e669 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_156), (&param_157));
        return _e669;
    }
    let _e670 = (*S);
    return _e670;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_6: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e498 = (*i_6);
    if (_e498 == 0i) {
        let _e500 = (*uv_6);
        let _e501 = (*lod_6);
        let _e502 = textureSampleLevel(T_ly0_, sDust, _e500, _e501);
        return _e502;
    }
    let _e503 = (*i_6);
    if (_e503 == 1i) {
        let _e505 = (*uv_6);
        let _e506 = (*lod_6);
        let _e507 = textureSampleLevel(T_ly1_, sDust, _e505, _e506);
        return _e507;
    }
    let _e508 = (*i_6);
    if (_e508 == 2i) {
        let _e510 = (*uv_6);
        let _e511 = (*lod_6);
        let _e512 = textureSampleLevel(T_ly2_, sDust, _e510, _e511);
        return _e512;
    }
    let _e513 = (*uv_6);
    let _e514 = (*lod_6);
    let _e515 = textureSampleLevel(T_ly3_, sDust, _e513, _e514);
    return _e515;
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e498 = (*r_3);
    (*r_3) = clamp(_e498, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e500 = (*r_3);
    l_5 = dot(_e500, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e502 = l_5;
    let _e504 = (*r_3);
    let _e505 = l_5;
    let _e508 = (*k_2);
    return clamp((vec3(_e502) + ((_e504 - vec3(_e505)) * _e508)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e499 = (*y_4);
    l_6 = log2((max(_e499, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e504 = l_6;
    let _e505 = (*contrast);
    y2_ = (exp2((_e504 * _e505)) * 0.18f);
    let _e509 = y2_;
    return (max((_e509 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    let _e497 = (*e_3);
    let _e498 = (*k_3);
    let _e499 = (*e_3);
    return (_e497 / (vec3(1f) + (_e499 * _e498)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e497 = (*y_5);
    let _e498 = (*k_4);
    let _e499 = (*y_5);
    return (_e497 / (vec3(1f) - (clamp(_e499, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e498)));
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

    let _e551 = (*c_14);
    param_158 = clamp(_e551, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e553 = s2l_u0028_vf3_u003b((&param_158));
    B_1 = _e553;
    let _e554 = (*S_1);
    param_159 = clamp(_e554, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e556 = s2l_u0028_vf3_u003b((&param_159));
    T = _e556;
    let _e557 = (*mode);
    let _e559 = (*mode);
    if ((_e557 == 15i) || (_e559 == 16i)) {
        let _e562 = (*mode);
        k_5 = select(0.55f, 0.82f, (_e562 == 15i));
        let _e565 = B_1;
        param_160 = _e565;
        let _e566 = k_5;
        param_161 = _e566;
        let _e567 = deExpand_u0028_vf3_u003b_f1_u003b((&param_160), (&param_161));
        let _e569 = (*Dp)[2u];
        let _e572 = T;
        param_162 = _e572;
        let _e573 = k_5;
        param_163 = _e573;
        let _e574 = deExpand_u0028_vf3_u003b_f1_u003b((&param_162), (&param_163));
        let _e576 = (*Dp)[1u];
        let _e579 = (*w_2);
        E = ((_e567 * exp2(_e569)) + ((_e574 * exp2(_e576)) * _e579));
        let _e582 = E;
        param_164 = _e582;
        let _e583 = k_5;
        param_165 = _e583;
        let _e584 = deCompress_u0028_vf3_u003b_f1_u003b((&param_164), (&param_165));
        let _e585 = (*mode);
        param_166 = _e584;
        param_167 = select(1.2544f, 1.12f, (_e585 == 15i));
        let _e588 = dePrint_u0028_vf3_u003b_f1_u003b((&param_166), (&param_167));
        r_4 = _e588;
        let _e589 = (*mode);
        let _e592 = r_4;
        param_168 = _e592;
        param_169 = select(1.232f, 1.12f, (_e589 == 15i));
        let _e593 = deSat_u0028_vf3_u003b_f1_u003b((&param_168), (&param_169));
        r_4 = _e593;
    } else {
        let _e594 = (*mode);
        if (_e594 == 22i) {
            k_6 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e596 = T;
            param_170 = _e596;
            let _e597 = k_6;
            param_171 = _e597;
            let _e598 = deExpand_u0028_vf3_u003b_f1_u003b((&param_170), (&param_171));
            let _e599 = (*w_2);
            Ti = (_e598 * _e599);
            let _e601 = B_1;
            param_172 = _e601;
            let _e602 = k_6;
            param_173 = _e602;
            let _e603 = deExpand_u0028_vf3_u003b_f1_u003b((&param_172), (&param_173));
            let _e605 = (*Dp)[2u];
            let _e609 = Ti;
            let _e611 = (*Dp)[1u];
            inside = ((_e603 * exp2((-2f + _e605))) + (_e609 * exp2((-0.25f + _e611))));
            let _e616 = sky;
            param_174 = _e616;
            let _e617 = k_6;
            param_175 = _e617;
            let _e618 = deExpand_u0028_vf3_u003b_f1_u003b((&param_174), (&param_175));
            let _e619 = Ti;
            let _e621 = (*Dp)[1u];
            outside = (_e618 + (_e619 * exp2((-2.5f + _e621))));
            let _e626 = outside;
            let _e627 = inside;
            let _e628 = (*pm);
            E_1 = mix(_e626, _e627, vec3(clamp(_e628, 0f, 1f)));
            let _e632 = E_1;
            param_176 = _e632;
            let _e633 = k_6;
            param_177 = _e633;
            let _e634 = deCompress_u0028_vf3_u003b_f1_u003b((&param_176), (&param_177));
            param_178 = _e634;
            param_179 = 1.15f;
            let _e635 = dePrint_u0028_vf3_u003b_f1_u003b((&param_178), (&param_179));
            param_180 = _e635;
            param_181 = 1.1f;
            let _e636 = deSat_u0028_vf3_u003b_f1_u003b((&param_180), (&param_181));
            r_4 = _e636;
        } else {
            let _e637 = (*mode);
            if (_e637 == 17i) {
                let _e639 = B_1;
                let _e640 = T;
                let _e642 = (*Dp)[1u];
                let _e649 = (*w_2);
                r_4 = (_e639 * (vec3(1f) + ((clamp((_e640 * exp2((_e642 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e649)));
                let _e654 = r_4;
                param_182 = clamp(_e654, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_183 = 1.064f;
                let _e656 = dePrint_u0028_vf3_u003b_f1_u003b((&param_182), (&param_183));
                param_184 = _e656;
                param_185 = 1.12f;
                let _e657 = deSat_u0028_vf3_u003b_f1_u003b((&param_184), (&param_185));
                r_4 = _e657;
            } else {
                let _e658 = (*mode);
                if (_e658 == 18i) {
                    let _e660 = B_1;
                    let _e662 = T;
                    let _e664 = B_1;
                    let _e665 = T;
                    H = (((_e660 * 2f) * _e662) / max((_e664 + _e665), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e669 = B_1;
                    let _e670 = H;
                    let _e671 = (*w_2);
                    param_186 = mix(_e669, _e670, vec3(_e671));
                    param_187 = 1.12f;
                    let _e674 = dePrint_u0028_vf3_u003b_f1_u003b((&param_186), (&param_187));
                    param_188 = _e674;
                    param_189 = 1.12f;
                    let _e675 = deSat_u0028_vf3_u003b_f1_u003b((&param_188), (&param_189));
                    r_4 = _e675;
                } else {
                    let _e676 = (*c_14);
                    param_190 = _e676;
                    let _e677 = toLin22_u0028_vf3_u003b((&param_190));
                    let _e679 = (*Dp)[2u];
                    b2_ = (_e677 * exp2(_e679));
                    let _e682 = (*S_1);
                    param_191 = clamp(_e682, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e684 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e686 = (*Dp)[1u];
                    t2_ = (_e684 * exp2(_e686));
                    let _e689 = (*mode);
                    if (_e689 == 19i) {
                        let _e691 = b2_;
                        let _e692 = b2_;
                        let _e693 = t2_;
                        let _e696 = (*w_2);
                        r_4 = mix(_e691, ((_e692 + _e693) * 0.5f), vec3(_e696));
                    } else {
                        let _e699 = (*mode);
                        if (_e699 == 20i) {
                            let _e701 = b2_;
                            let _e702 = b2_;
                            let _e703 = t2_;
                            let _e705 = (*w_2);
                            r_4 = mix(_e701, max(_e702, _e703), vec3(_e705));
                        } else {
                            let _e708 = b2_;
                            let _e709 = b2_;
                            let _e710 = t2_;
                            let _e712 = (*w_2);
                            r_4 = mix(_e708, min(_e709, _e710), vec3(_e712));
                        }
                    }
                    let _e715 = r_4;
                    param_192 = _e715;
                    let _e716 = toSrgb22_u0028_vf3_u003b((&param_192));
                    return _e716;
                }
            }
        }
    }
    let _e717 = r_4;
    param_193 = _e717;
    let _e718 = l2s_u0028_vf3_u003b((&param_193));
    return _e718;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_7: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e498 = (*i_7);
    if (_e498 == 0i) {
        let _e500 = (*uv_7);
        let _e501 = (*lod_7);
        let _e502 = textureSampleLevel(T_ly0_, sLin, _e500, _e501);
        return _e502;
    }
    let _e503 = (*i_7);
    if (_e503 == 1i) {
        let _e505 = (*uv_7);
        let _e506 = (*lod_7);
        let _e507 = textureSampleLevel(T_ly1_, sLin, _e505, _e506);
        return _e507;
    }
    let _e508 = (*i_7);
    if (_e508 == 2i) {
        let _e510 = (*uv_7);
        let _e511 = (*lod_7);
        let _e512 = textureSampleLevel(T_ly2_, sLin, _e510, _e511);
        return _e512;
    }
    let _e513 = (*uv_7);
    let _e514 = (*lod_7);
    let _e515 = textureSampleLevel(T_ly3_, sLin, _e513, _e514);
    return _e515;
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

    let _e562 = (*fuvDown_2)[0u];
    let _e564 = (*fuvDown_2)[1u];
    fuv_2 = vec2<f32>(_e562, (1f - _e564));
    let _e570 = unnamed_3.B_LY[0i][0u];
    nl = i32((_e570 + 0.5f));
    i_8 = 0i;
    loop {
        let _e573 = i_8;
        if (_e573 < 4i) {
            let _e575 = i_8;
            let _e576 = nl;
            if (_e575 >= _e576) {
                break;
            }
            let _e578 = i_8;
            let _e582 = unnamed_3.B_LY[(1i + _e578)];
            A = _e582;
            let _e584 = A[3u];
            let _e587 = (*stage);
            if (i32((_e584 + 0.5f)) != _e587) {
                continue;
            }
            let _e590 = A[0u];
            kind = i32((_e590 + 0.5f));
            let _e594 = A[2u];
            mode_1 = i32((_e594 + 0.5f));
            let _e598 = A[1u];
            op = _e598;
            let _e599 = i_8;
            let _e603 = unnamed_3.B_LY[(5i + _e599)];
            Bp = _e603;
            let _e604 = i_8;
            let _e608 = unnamed_3.B_LY[(9i + _e604)];
            Cp = _e608;
            let _e609 = i_8;
            let _e613 = unnamed_3.B_LY[(13i + _e609)];
            Dp_1 = _e613;
            let _e614 = (*c_15);
            Bc = clamp(_e614, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e616 = kind;
            if (_e616 == 0i) {
                let _e618 = Cp;
                sz = _e618.zw;
                let _e620 = fuv_2;
                let _e623 = (*outSize_2);
                let _e625 = Bp;
                let _e627 = (*outSize_2);
                q_4 = (((_e620 - vec2(0.5f)) * _e623) - (_e625.zw * _e627));
                let _e631 = Bp[1u];
                cs = cos(_e631);
                let _e634 = Bp[1u];
                sn = sin(_e634);
                let _e636 = cs;
                let _e638 = q_4[0u];
                let _e640 = sn;
                let _e642 = q_4[1u];
                let _e645 = sn;
                let _e648 = q_4[0u];
                let _e650 = cs;
                let _e652 = q_4[1u];
                q_4 = vec2<f32>(((_e636 * _e638) + (_e640 * _e642)), ((-(_e645) * _e648) + (_e650 * _e652)));
                let _e657 = (*outSize_2)[0u];
                let _e659 = sz[0u];
                let _e662 = (*outSize_2)[1u];
                let _e664 = sz[1u];
                let _e668 = Bp[0u];
                s0_ = (max((_e657 / _e659), (_e662 / _e664)) * _e668);
                let _e670 = q_4;
                let _e671 = s0_;
                let _e674 = Cp;
                let _e677 = sz;
                lp = (((_e670 / vec2(_e671)) * _e674.xy) + (_e677 * 0.5f));
                let _e680 = s0_;
                lod_8 = clamp(log2(max((1f / _e680), 1f)), 0f, 12f);
                let _e685 = lp;
                let _e686 = sz;
                tuv = clamp((_e685 / _e686), vec2(0f), vec2(1f));
                let _e692 = tuv[0u];
                let _e694 = tuv[1u];
                let _e697 = i_8;
                param_194 = _e697;
                param_195 = vec2<f32>(_e692, (1f - _e694));
                let _e698 = lod_8;
                param_196 = _e698;
                let _e699 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_194), (&param_195), (&param_196));
                T_1 = _e699;
                let _e701 = lp[0u];
                let _e703 = sz[0u];
                let _e705 = lp[0u];
                let _e709 = lp[1u];
                let _e711 = sz[1u];
                let _e713 = lp[1u];
                e_4 = min(min(_e701, (_e703 - _e705)), min(_e709, (_e711 - _e713)));
                let _e717 = e_4;
                let _e718 = s0_;
                cov = clamp(((_e717 * _e718) + 0.5f), 0f, 1f);
                let _e722 = T_1;
                S_2 = _e722.xyz;
                let _e725 = Dp_1[0u];
                if (_e725 > 0.5f) {
                    let _e727 = S_2;
                    S_2 = vec3(dot(_e727, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e730 = cov;
                let _e732 = T_1[3u];
                a_7 = (_e730 * _e732);
                let _e734 = mode_1;
                if (_e734 >= 15i) {
                    let _e736 = a_7;
                    let _e737 = op;
                    let _e740 = mode_1;
                    param_197 = _e740;
                    let _e741 = (*c_15);
                    param_198 = _e741;
                    let _e742 = S_2;
                    param_199 = _e742;
                    param_200 = clamp((_e736 * _e737), 0f, 1f);
                    let _e743 = Dp_1;
                    param_201 = _e743;
                    let _e744 = (*pm_1);
                    param_202 = _e744;
                    let _e745 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_197), (&param_198), (&param_199), (&param_200), (&param_201), (&param_202));
                    (*c_15) = _e745;
                    continue;
                }
            } else {
                let _e746 = kind;
                if (_e746 == 1i) {
                    let _e748 = (*fuvDown_2);
                    param_203 = _e748;
                    let _e749 = (*outSize_2);
                    param_204 = _e749;
                    let _e751 = Cp[0u];
                    param_205 = _e751;
                    let _e753 = Bp[1u];
                    param_206 = _e753;
                    let _e755 = Bp[3u];
                    param_207 = _e755;
                    let _e757 = Bp[2u];
                    param_208 = _e757;
                    let _e759 = Bp[0u];
                    param_209 = _e759;
                    let _e760 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_203), (&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209));
                    L_8 = _e760;
                    let _e761 = L_8;
                    param_210 = _e761;
                    let _e762 = toSrgb22_u0028_vf3_u003b((&param_210));
                    S_2 = clamp(_e762, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e765 = S_2[0u];
                    let _e767 = S_2[1u];
                    let _e769 = S_2[2u];
                    a_7 = clamp((max(_e765, max(_e767, _e769)) * 2.5f), 0f, 1f);
                } else {
                    let _e774 = kind;
                    if (_e774 == 3i) {
                        let _e776 = (*fuvDown_2);
                        let _e777 = Bp;
                        let _e780 = Bp;
                        let _e783 = i_8;
                        param_211 = _e783;
                        param_212 = ((_e776 - _e777.xy) * _e780.zw);
                        param_213 = 0f;
                        let _e784 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_211), (&param_212), (&param_213));
                        S_2 = _e784.xyz;
                        a_7 = 1f;
                        let _e786 = mode_1;
                        if (_e786 == 0i) {
                            let _e788 = (*c_15);
                            let _e789 = S_2;
                            let _e790 = op;
                            (*c_15) = mix(_e788, _e789, vec3(clamp(_e790, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e794 = fuv_2;
                        let _e795 = (*outSize_2);
                        let _e798 = (*outSize_2)[0u];
                        let _e800 = (*outSize_2)[1u];
                        let _e804 = i_8;
                        param_214 = _e804;
                        param_215 = ((_e794 * _e795) / vec2(max(_e798, _e800)));
                        let _e805 = (*dustLod);
                        param_216 = _e805;
                        let _e806 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_214), (&param_215), (&param_216));
                        D_1 = _e806;
                        let _e808 = Bp[0u];
                        amt = _e808;
                        let _e809 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e809);
                        let _e811 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e811);
                        let _e814 = D_1[0u];
                        let _e815 = w1_2;
                        let _e818 = D_1[1u];
                        let _e819 = w2_;
                        lt = clamp(((_e814 * _e815) + (_e818 * _e819)), 0f, 1f);
                        let _e824 = D_1[2u];
                        let _e825 = w1_2;
                        let _e828 = D_1[3u];
                        let _e829 = w2_;
                        dk = clamp(((_e824 * _e825) + (_e828 * _e829)), 0f, 1f);
                        let _e833 = (*c_15);
                        let _e834 = mode_1;
                        param_217 = _e834;
                        let _e835 = Bc;
                        param_218 = _e835;
                        param_219 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e836 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_217), (&param_218), (&param_219));
                        let _e837 = lt;
                        let _e838 = amt;
                        let _e842 = op;
                        (*c_15) = mix(_e833, _e836, vec3(clamp(((_e837 * (0.3f + (0.55f * _e838))) * _e842), 0f, 1f)));
                        let _e847 = dk;
                        let _e848 = amt;
                        let _e852 = op;
                        let _e855 = (*c_15);
                        (*c_15) = (_e855 * (1f - ((_e847 * (0.3f + (0.45f * _e848))) * _e852)));
                        continue;
                    }
                }
            }
            let _e857 = (*c_15);
            let _e858 = S_2;
            let _e860 = mode_1;
            param_220 = _e860;
            let _e861 = Bc;
            param_221 = _e861;
            param_222 = clamp(_e858, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e862 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_220), (&param_221), (&param_222));
            let _e863 = a_7;
            let _e864 = op;
            (*c_15) = mix(_e857, _e862, vec3(clamp((_e863 * _e864), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e869 = i_8;
            i_8 = (_e869 + 1i);
        }
    }
    let _e871 = (*c_15);
    return _e871;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e498 = (*v_5)[0u];
    let _e500 = (*v_5)[1u];
    let _e502 = (*v_5)[2u];
    m_3 = max(_e498, max(_e500, _e502));
    let _e505 = m_3;
    if (_e505 <= 1f) {
        let _e507 = (*v_5);
        return _e507;
    }
    let _e508 = (*v_5);
    let _e509 = m_3;
    let _e512 = m_3;
    let _e521 = unnamed_2.B_P[61i];
    return mix((_e508 / vec3(_e509)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e512 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e521)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e505 = unnamed_2.B_P[61i];
    spec = _e505;
    let _e506 = spec;
    if (_e506 <= 0f) {
        let _e508 = (*v_6);
        return _e508;
    }
    let _e510 = (*v_6)[0u];
    let _e512 = (*v_6)[1u];
    let _e514 = (*v_6)[2u];
    m_4 = max(_e510, max(_e512, _e514));
    let _e517 = m_4;
    let _e520 = (*v_6)[0u];
    let _e522 = (*v_6)[2u];
    let _e524 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e517) * smoothstep(0.02f, 0.28f, ((_e520 - _e522) / max(_e524, 0.0001f))));
    let _e529 = w_3;
    if (_e529 <= 0f) {
        let _e531 = (*v_6);
        return _e531;
    }
    let _e532 = spec;
    let _e534 = w_3;
    a_8 = ((2.62f * _e532) * _e534);
    let _e536 = a_8;
    cs_1 = cos(_e536);
    let _e538 = a_8;
    sn_1 = sin(_e538);
    let _e540 = (*v_6);
    let _e541 = cs_1;
    let _e543 = (*v_6);
    let _e545 = sn_1;
    let _e548 = (*v_6);
    let _e551 = cs_1;
    r_5 = (((_e540 * _e541) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e543) * _e545)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e548)) * (1f - _e551)));
    let _e555 = r_5;
    return max(_e555, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_9: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_2: vec3<f32>;
    var param_223: vec3<f32>;
    var param_224: vec3<f32>;

    let _e501 = textureDimensions(T_dz, 0i);
    let _e506 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e501).x)), f32(bitcast<u32>(vec2<i32>(_e506).y))));
    let _e514 = (*p_5);
    let _e515 = px;
    let _e517 = (_e514 + (_e515 * vec2<f32>(1f, 1f)));
    let _e518 = (*i_9);
    let _e522 = vec3<f32>(_e517.x, _e517.y, f32(_e518));
    let _e528 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e522.x, _e522.y), i32(_e522.z), 0f);
    let _e530 = (*p_5);
    let _e531 = px;
    let _e533 = (_e530 + (_e531 * vec2<f32>(-1f, 1f)));
    let _e534 = (*i_9);
    let _e538 = vec3<f32>(_e533.x, _e533.y, f32(_e534));
    let _e544 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e538.x, _e538.y), i32(_e538.z), 0f);
    let _e547 = (*p_5);
    let _e548 = px;
    let _e550 = (_e547 + (_e548 * vec2<f32>(1f, -1f)));
    let _e551 = (*i_9);
    let _e555 = vec3<f32>(_e550.x, _e550.y, f32(_e551));
    let _e561 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e555.x, _e555.y), i32(_e555.z), 0f);
    let _e564 = (*p_5);
    let _e565 = px;
    let _e567 = (_e564 + (_e565 * vec2<f32>(-1f, -1f)));
    let _e568 = (*i_9);
    let _e572 = vec3<f32>(_e567.x, _e567.y, f32(_e568));
    let _e578 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e572.x, _e572.y), i32(_e572.z), 0f);
    s_2 = (((_e528.xyz + _e544.xyz) + _e561.xyz) + _e578.xyz);
    let _e581 = s_2;
    param_223 = (_e581 * 0.25f);
    let _e583 = dzSp_u0028_vf3_u003b((&param_223));
    param_224 = _e583;
    let _e584 = dzc_u0028_vf3_u003b((&param_224));
    return _e584;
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

    let _e542 = (*cIn);
    c_16 = _e542;
    let _e545 = unnamed_2.B_P[50i];
    let _e546 = (_e545 > 0f);
    phi_3628_ = _e546;
    if !(_e546) {
        let _e550 = unnamed_2.B_P[60i];
        phi_3628_ = (_e550 > 0f);
    }
    let _e553 = phi_3628_;
    phi_3636_ = _e553;
    if !(_e553) {
        let _e557 = unnamed_2.B_P[63i];
        phi_3636_ = (_e557 > 0f);
    }
    let _e560 = phi_3636_;
    phi_3644_ = _e560;
    if !(_e560) {
        let _e564 = unnamed_2.B_P[67i];
        phi_3644_ = (_e564 > 0f);
    }
    let _e567 = phi_3644_;
    if !(_e567) {
        let _e569 = c_16;
        return _e569;
    }
    let _e572 = unnamed_2.B_P[50i];
    if (_e572 > 0f) {
        let _e576 = unnamed_2.B_P[51i];
        if (_e576 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e580 = unnamed_2.B_P[51i];
            local_4 = floor((_e580 + 0.5f));
        }
        let _e583 = local_4;
        md = _e583;
        let _e585 = (*fuv_3)[0u];
        let _e587 = (*fuv_3)[1u];
        pp = ((vec2<f32>(_e585, (1f - _e587)) - vec2(0.5f)) * 2f);
        let _e593 = c_16;
        lc0_ = dot(_e593, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e595 = md;
        if (_e595 == 3f) {
            let _e599 = unnamed_2.B_P[52i];
            ta = (_e599 * 0.017453292f);
            let _e601 = pp;
            let _e602 = ta;
            let _e605 = ta;
            let _e611 = unnamed_2.B_P[56i];
            dist_2 = abs((dot(_e601, vec2<f32>(-(sin(_e602)), cos(_e605))) - _e611));
            let _e616 = unnamed_2.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e616);
            let _e618 = hw_1;
            let _e619 = hw_1;
            let _e621 = dist_2;
            m_5 = smoothstep(_e618, (_e619 + 0.5f), _e621);
        } else {
            let _e625 = unnamed_2.B_P[54i];
            if (_e625 > 0f) {
                let _e629 = unnamed_2.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e629);
                let _e631 = fr_1;
                let _e632 = fr_1;
                let _e634 = pp;
                let _e640 = unnamed_2.B_P[54i];
                m_5 = mix(1f, smoothstep(_e631, (_e632 + 0.5f), (length(_e634) * 0.7071f)), _e640);
            }
        }
        let _e644 = unnamed_2.B_P[57i];
        if (_e644 > 0f) {
            let _e646 = lc0_;
            let _e650 = unnamed_2.B_P[57i];
            let _e652 = m_5;
            m_5 = (_e652 * mix(1f, smoothstep(0.15f, 0.75f, _e646), _e650));
        } else {
            let _e656 = unnamed_2.B_P[57i];
            if (_e656 < 0f) {
                let _e658 = lc0_;
                let _e663 = unnamed_2.B_P[57i];
                let _e666 = m_5;
                m_5 = (_e666 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e658)), -(_e663)));
            }
        }
        let _e668 = m_5;
        t_1 = (clamp(_e668, 0f, 1f) * 3f);
        let _e671 = t_1;
        if (_e671 <= 1f) {
            let _e673 = c_16;
            let _e674 = (*uv_8);
            param_225 = _e674;
            param_226 = 0u;
            let _e675 = dzL_u0028_vf2_u003b_u1_u003b((&param_225), (&param_226));
            let _e676 = t_1;
            bl = mix(_e673, _e675, vec3(_e676));
        } else {
            let _e679 = t_1;
            if (_e679 <= 2f) {
                let _e681 = (*uv_8);
                param_227 = _e681;
                param_228 = 0u;
                let _e682 = dzL_u0028_vf2_u003b_u1_u003b((&param_227), (&param_228));
                let _e683 = (*uv_8);
                param_229 = _e683;
                param_230 = 1u;
                let _e684 = dzL_u0028_vf2_u003b_u1_u003b((&param_229), (&param_230));
                let _e685 = t_1;
                bl = mix(_e682, _e684, vec3((_e685 - 1f)));
            } else {
                let _e689 = (*uv_8);
                param_231 = _e689;
                param_232 = 1u;
                let _e690 = dzL_u0028_vf2_u003b_u1_u003b((&param_231), (&param_232));
                let _e691 = (*uv_8);
                param_233 = _e691;
                param_234 = 2u;
                let _e692 = dzL_u0028_vf2_u003b_u1_u003b((&param_233), (&param_234));
                let _e693 = t_1;
                bl = mix(_e690, _e692, vec3((_e693 - 2f)));
            }
        }
        let _e697 = t_1;
        tw = min(_e697, 1f);
        let _e699 = md;
        if (_e699 == 2f) {
            let _e701 = bl;
            let _e702 = c_16;
            let _e705 = bl;
            let _e713 = tw;
            bl = mix(_e701, (vec3(1f) - ((vec3(1f) - _e702) * (vec3(1f) - clamp((_e705 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e713)));
        }
        let _e719 = unnamed_2.B_P[53i];
        if (_e719 > 0f) {
            let _e721 = bl;
            let _e724 = unnamed_2.B_P[53i];
            let _e727 = bl;
            let _e731 = tw;
            let _e733 = bl;
            bl = (_e733 + ((((_e721 * _e724) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e727, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e731));
        }
        let _e737 = unnamed_2.B_P[58i];
        if (_e737 > 0f) {
            let _e741 = unnamed_2.B_P[59i];
            param_235 = (_e741 / 360f);
            let _e743 = hue2rgb_u0028_f1_u003b((&param_235));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e743, vec3(0.6f));
            let _e746 = tc;
            let _e748 = tc;
            tc = (_e748 / vec3(dot(_e746, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e751 = bl;
            let _e752 = bl;
            let _e754 = tc;
            let _e758 = unnamed_2.B_P[58i];
            let _e760 = tw;
            bl = mix(_e751, (_e754 * dot(_e752, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e758 * 0.85f) * _e760)));
        }
        let _e764 = bl;
        c_16 = _e764;
    }
    let _e767 = unnamed_2.B_P[60i];
    if (_e767 > 0f) {
        let _e769 = (*uv_8);
        param_236 = _e769;
        param_237 = 5u;
        let _e770 = dzL_u0028_vf2_u003b_u1_u003b((&param_236), (&param_237));
        bw = _e770;
        let _e771 = bw;
        lw = dot(_e771, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e773 = bw;
        let _e774 = lw;
        let _e779 = unnamed_2.B_P[60i];
        let _e782 = bw;
        let _e783 = bw;
        let _e787 = unnamed_2.B_P[60i];
        let _e791 = c_16;
        c_16 = (_e791 + ((((_e773 - vec3(_e774)) * _e779) * 1.1f) + (((_e782 * _e783) * _e787) * 0.1f)));
    }
    let _e795 = unnamed_2.B_P[63i];
    if (_e795 > 0f) {
        let _e799 = unnamed_2.B_P[65i];
        if (_e799 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e803 = unnamed_2.B_P[65i];
            local_5 = floor((_e803 + 0.5f));
        }
        let _e806 = local_5;
        gm_1 = _e806;
        let _e807 = (*uv_8);
        param_238 = _e807;
        param_239 = 3u;
        let _e808 = dzL_u0028_vf2_u003b_u1_u003b((&param_238), (&param_239));
        gb = _e808;
        let _e809 = gb;
        gl2_1 = dot(_e809, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e813 = unnamed_2.B_P[63i];
        g = _e813;
        let _e814 = gm_1;
        if (_e814 == 2f) {
            let _e816 = c_16;
            let _e817 = c_16;
            let _e820 = gb;
            let _e828 = g;
            c_16 = mix(_e816, (vec3(1f) - ((vec3(1f) - _e817) * (vec3(1f) - clamp((_e820 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e828 * 0.85f)));
            let _e832 = c_16;
            let _e833 = gb;
            let _e834 = g;
            c_16 = mix(_e832, _e833, vec3((_e834 * 0.22f)));
            let _e838 = c_16;
            let _e842 = g;
            let _e844 = c_16;
            c_16 = (_e844 + (((vec3(1f) - _e838) * 0.05f) * _e842));
        } else {
            let _e846 = gb;
            let _e847 = gl2_1;
            gc = (_e846 * smoothstep(0.2f, 0.85f, _e847));
            let _e850 = gm_1;
            if (_e850 == 3f) {
                let _e854 = unnamed_2.B_P[66i];
                param_240 = (_e854 / 360f);
                let _e856 = hue2rgb_u0028_f1_u003b((&param_240));
                tc_1 = _e856;
                let _e857 = gc;
                let _e858 = tc_1;
                let _e859 = gl2_1;
                gc = mix(_e857, ((_e858 * smoothstep(0.12f, 0.8f, _e859)) * 1.1f), vec3(0.8f));
            }
            let _e865 = c_16;
            let _e868 = gc;
            let _e869 = g;
            c_16 = (vec3(1f) - ((vec3(1f) - _e865) * (vec3(1f) - clamp((_e868 * _e869), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e877 = c_16;
            let _e878 = gb;
            let _e879 = g;
            c_16 = mix(_e877, _e878, vec3((_e879 * 0.15f)));
        }
    }
    let _e885 = unnamed_2.B_P[67i];
    if (_e885 > 0f) {
        let _e887 = (*uv_8);
        param_241 = _e887;
        param_242 = 4u;
        let _e888 = dzL_u0028_vf2_u003b_u1_u003b((&param_241), (&param_242));
        hb = _e888;
        let _e891 = unnamed_2.B_P[69i];
        param_243 = (_e891 / 360f);
        let _e893 = hue2rgb_u0028_f1_u003b((&param_243));
        let _e894 = hb;
        let _e903 = unnamed_2.B_P[67i];
        let _e906 = c_16;
        c_16 = (_e906 + (((_e893 * (1f - exp((-(dot(_e894, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e903) * 0.95f));
    }
    let _e909 = c_16[0u];
    let _e911 = c_16[1u];
    let _e913 = c_16[2u];
    mxc = max(_e909, max(_e911, _e913));
    let _e916 = mxc;
    if (_e916 > 1.3f) {
        let _e918 = mxc;
        let _e920 = c_16;
        c_16 = (_e920 * (1.3f / _e918));
    }
    let _e922 = c_16;
    return max(_e922, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_17: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_3: vec3<f32>;

    let _e501 = unnamed.FULL[2u];
    if (_e501 == 0u) {
        let _e503 = (*c_17);
        return _e503;
    }
    let _e504 = (*c_17);
    a_9 = abs(_e504.xyz);
    let _e507 = (*c_17);
    let _e510 = a_9;
    let _e516 = a_9;
    let _e519 = a_9;
    l_7 = (sign(_e507.xyz) * select(pow(((_e510 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e516 / vec3(12.92f)), (_e519 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e523 = l_7;
    let _e525 = l_7;
    let _e527 = l_7;
    s_3 = vec3<f32>(dot(_e523, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e525, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e527, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e530 = s_3;
    a_9 = abs(_e530);
    let _e532 = s_3;
    let _e534 = a_9;
    let _e539 = a_9;
    let _e541 = a_9;
    let _e544 = (sign(_e532) * select(((pow(_e534, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e539 * 12.92f), (_e541 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e546 = (*c_17)[3u];
    return vec4<f32>(_e544.x, _e544.y, _e544.z, _e546);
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

    let _e511 = unnamed_2.B_P[62i];
    if (_e511 <= 0f) {
        let _e513 = (*base);
        return _e513;
    }
    let _e514 = (*fuv_4);
    dv = (_e514 - vec2(0.5f));
    let _e517 = dv;
    dl_1 = length(_e517);
    let _e519 = dv;
    let _e520 = dl_1;
    let _e526 = unnamed_2.B_P[62i];
    sh = (((_e519 * (0.35f + (1.5f * _e520))) * _e526) * 0.03f);
    let _e529 = sh;
    let _e530 = (*outSize_3);
    dp = (_e529 * _e530);
    let _e533 = (*mv)[0u];
    let _e535 = dp[0u];
    let _e538 = (*mv)[1u];
    let _e540 = dp[1u];
    let _e544 = (*mv)[2u];
    let _e546 = dp[0u];
    let _e549 = (*mv)[3u];
    let _e551 = dp[1u];
    let _e555 = (*size_2);
    du = (vec2<f32>(((_e533 * _e535) + (_e538 * _e540)), ((_e544 * _e546) + (_e549 * _e551))) / _e555);
    let _e557 = (*base);
    ab = _e557;
    let _e558 = (*uv_9);
    let _e559 = du;
    let _e561 = textureSampleLevel(T_src, sLin, (_e558 + _e559), 0f);
    param_244 = _e561;
    let _e562 = srcFix_u0028_vf4_u003b((&param_244));
    ab[0u] = clamp(_e562.x, 0f, 1f);
    let _e566 = (*uv_9);
    let _e567 = du;
    let _e569 = textureSampleLevel(T_src, sLin, (_e566 - _e567), 0f);
    param_245 = _e569;
    let _e570 = srcFix_u0028_vf4_u003b((&param_245));
    ab[2u] = clamp(_e570.z, 0f, 1f);
    let _e574 = ab;
    return _e574;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_6: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e499 = (*x_6);
    let _e500 = (*e0_);
    let _e502 = (*e1_1);
    let _e503 = (*e0_);
    t_2 = clamp(((_e499 - _e500) / (_e502 - _e503)), 0f, 1f);
    let _e507 = t_2;
    let _e508 = t_2;
    let _e510 = t_2;
    return ((_e507 * _e508) * (3f - (2f * _e510)));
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

    let _e510 = (*cv)[0u];
    let _e513 = (*dO)[0u];
    let _e517 = (*cv)[1u];
    let _e520 = (*dO)[1u];
    de = min(((0.5f * _e510) - abs(_e513)), ((0.5f * _e517) - abs(_e520)));
    let _e524 = (*zoom);
    let _e526 = (*zoom);
    param_246 = (0.7f / _e524);
    param_247 = (1.5f / _e526);
    let _e528 = de;
    param_248 = _e528;
    let _e529 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_246), (&param_247), (&param_248));
    ln = (1f - _e529);
    let _e531 = (*fr_2);
    param_249 = 0.18f;
    param_250 = 0.38f;
    param_251 = dot(_e531.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e534 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_249), (&param_250), (&param_251));
    dk_1 = (1f - _e534);
    let _e536 = (*fr_2);
    let _e538 = ln;
    let _e539 = dk_1;
    c_18 = mix(_e536.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e538 * _e539) * 0.9f)));
    let _e544 = c_18;
    let _e546 = (*fr_2)[3u];
    return vec4<f32>(_e544.x, _e544.y, _e544.z, _e546);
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

    let _e509 = (*h_4);
    texel = (_e509 / 36f);
    let _e511 = texel;
    if !((_e511 > 0f)) {
        return 0f;
    }
    let _e515 = (*q_5)[0u];
    let _e516 = texel;
    tx = (_e515 / _e516);
    let _e519 = (*q_5)[1u];
    let _e520 = texel;
    ty_1 = (_e519 / _e520);
    let _e522 = (*row);
    if (_e522 == 0i) {
        let _e525 = (*tw4_)[0u];
        local_6 = _e525;
    } else {
        let _e526 = (*row);
        if (_e526 == 1i) {
            let _e529 = (*tw4_)[1u];
            local_7 = _e529;
        } else {
            let _e530 = (*row);
            if (_e530 == 2i) {
                let _e533 = (*tw4_)[2u];
                local_8 = _e533;
            } else {
                let _e535 = (*tw4_)[3u];
                local_8 = _e535;
            }
            let _e536 = local_8;
            local_7 = _e536;
        }
        let _e537 = local_7;
        local_6 = _e537;
    }
    let _e538 = local_6;
    tw_1 = _e538;
    let _e539 = tx;
    let _e541 = tx;
    let _e542 = tw_1;
    let _e545 = ty_1;
    let _e548 = ty_1;
    if ((((_e539 < 0f) || (_e541 > _e542)) || (_e545 < -14f)) || (_e548 > 48f)) {
        return 0f;
    }
    let _e551 = texel;
    let _e552 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e551 * _e552), 0.000001f))), 0f);
    let _e558 = tx;
    let _e560 = (*row);
    let _e564 = ty_1;
    tuv_1 = vec2<f32>((_e558 / 4096f), ((((f32(_e560) * 64f) + 50f) - _e564) / 256f));
    let _e568 = tuv_1;
    let _e569 = lod_9;
    let _e570 = textureSampleLevel(T_frTex, frTxtSmp, _e568, _e569);
    return _e570.x;
}

fn fr_hash12_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e498 = (*p_6)[0u];
    let _e500 = (*p_6)[1u];
    let _e502 = (*p_6)[0u];
    p3_1 = fract((vec3<f32>(_e498, _e500, _e502) * 0.1031f));
    let _e506 = p3_1;
    let _e507 = p3_1;
    let _e512 = p3_1;
    p3_1 = (_e512 + vec3(dot(_e506, (_e507.yzx + vec3(33.33f)))));
    let _e516 = p3_1[0u];
    let _e518 = p3_1[1u];
    let _e521 = p3_1[2u];
    return fract(((_e516 + _e518) * _e521));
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

    let _e504 = (*p_7);
    i_10 = floor(_e504);
    let _e506 = (*p_7);
    f_5 = fract(_e506);
    let _e508 = f_5;
    let _e509 = f_5;
    let _e511 = f_5;
    f_5 = ((_e508 * _e509) * (vec2(3f) - (_e511 * 2f)));
    let _e516 = i_10;
    param_252 = _e516;
    let _e517 = fr_hash12_u0028_vf2_u003b((&param_252));
    let _e518 = i_10;
    param_253 = (_e518 + vec2<f32>(1f, 0f));
    let _e520 = fr_hash12_u0028_vf2_u003b((&param_253));
    let _e522 = f_5[0u];
    a_10 = mix(_e517, _e520, _e522);
    let _e524 = i_10;
    param_254 = (_e524 + vec2<f32>(0f, 1f));
    let _e526 = fr_hash12_u0028_vf2_u003b((&param_254));
    let _e527 = i_10;
    param_255 = (_e527 + vec2<f32>(1f, 1f));
    let _e529 = fr_hash12_u0028_vf2_u003b((&param_255));
    let _e531 = f_5[0u];
    b_5 = mix(_e526, _e529, _e531);
    let _e533 = a_10;
    let _e534 = b_5;
    let _e536 = f_5[1u];
    return mix(_e533, _e534, _e536);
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
        let _e500 = k_7;
        if (_e500 < 5i) {
            let _e502 = a_11;
            let _e503 = (*p_8);
            param_256 = _e503;
            let _e504 = frN_u0028_vf2_u003b((&param_256));
            let _e506 = s_4;
            s_4 = (_e506 + (_e502 * _e504));
            let _e508 = (*p_8);
            (*p_8) = ((_e508 * 2.03f) + vec2(17.3f));
            let _e512 = a_11;
            a_11 = (_e512 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e514 = k_7;
            k_7 = (_e514 + 1i);
        }
    }
    let _e516 = s_4;
    return (_e516 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_19: ptr<function, vec3<f32>>) {
    var n_2: f32;

    let _e500 = (*A_1);
    let _e501 = (*a_12);
    let _e503 = (*A_1);
    let _e504 = (*a_12);
    n_2 = ((_e500 + _e501) - (_e503 * _e504));
    let _e507 = (*C);
    let _e508 = (*A_1);
    let _e510 = (*a_12);
    let _e513 = (*c_19);
    let _e514 = (*a_12);
    let _e517 = n_2;
    (*C) = ((((_e507 * _e508) * (1f - _e510)) + (_e513 * _e514)) / vec3(max(_e517, 0.0001f)));
    let _e521 = n_2;
    (*A_1) = _e521;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_8: ptr<function, f32>) -> f32 {
    var param_257: vec2<f32>;

    let _e498 = (*seed_2);
    let _e500 = (*k_8);
    let _e503 = (*k_8);
    param_257 = vec2<f32>(((_e498 * 0.731f) + (_e500 * 7.13f)), (_e503 + 1.7f));
    let _e506 = fr_hash12_u0028_vf2_u003b((&param_257));
    return _e506;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_9: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e499 = (*p_9);
    let _e501 = (*hp);
    let _e503 = (*r_6);
    q_6 = ((abs(_e499) - _e501) + vec2(_e503));
    let _e506 = q_6;
    let _e510 = q_6[0u];
    let _e512 = q_6[1u];
    let _e516 = (*r_6);
    return ((length(max(_e506, vec2<f32>(0f, 0f))) + min(max(_e510, _e512), 0f)) - _e516);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_10: vec3<f32>;

    let _e497 = (*h_5);
    p_10 = (abs(((fract((vec3(_e497) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e507 = p_10;
    return clamp(_e507, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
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

    let _e890 = (*zoom_2);
    aa = (0.8f / _e890);
    let _e892 = (*dO_1);
    let _e893 = (*cen_1);
    p_11 = (_e892 - _e893);
    let _e897 = unnamed_2.B_P[89i];
    seed_3 = (_e897 * 13.17f);
    let _e901 = unnamed_2.B_P[85i];
    lum = _e901;
    let _e902 = lum;
    let _e909 = unnamed_2.B_P[84i];
    chroma = ((1f - abs(((2f * _e902) - 1f))) * _e909);
    let _e911 = lum;
    let _e913 = chroma;
    let _e916 = unnamed_2.B_P[83i];
    param_258 = (_e916 / 360f);
    let _e918 = fr_hue2rgb_u0028_f1_u003b((&param_258));
    col_1 = clamp((vec3(_e911) + ((_e918 - vec3(0.5f)) * _e913)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e925 = (*hp_1)[0u];
    let _e927 = (*hp_1)[1u];
    mh = min(_e925, _e927);
    let _e931 = unnamed_2.B_P[86i];
    let _e933 = mh;
    rr = ((_e931 * 0.35f) * _e933);
    let _e937 = unnamed_2.B_P[88i];
    rough = _e937;
    let _e938 = p_11;
    param_259 = _e938;
    let _e939 = (*hp_1);
    param_260 = _e939;
    let _e940 = rr;
    param_261 = _e940;
    let _e941 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_259), (&param_260), (&param_261));
    sd = _e941;
    let _e942 = aa;
    param_262 = -(_e942);
    let _e944 = aa;
    param_263 = _e944;
    let _e945 = sd;
    param_264 = _e945;
    let _e946 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_262), (&param_263), (&param_264));
    cov_1 = (1f - _e946);
    let _e948 = col_1;
    fc = _e948;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e949 = p_11;
    let _e950 = (*T_2);
    param_265 = (_e949 + vec2<f32>(0f, (_e950 * 0.1f)));
    let _e954 = (*hp_1);
    param_266 = _e954;
    let _e955 = rr;
    param_267 = _e955;
    let _e956 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_265), (&param_266), (&param_267));
    sdS = _e956;
    let _e959 = unnamed_2.B_P[87i];
    let _e961 = sdS;
    let _e964 = (*T_2);
    shadow = ((_e959 * 0.6f) * exp((-(max(_e961, 0f)) / max((_e964 * 0.28f), 1f))));
    let _e970 = (*st_1);
    if (_e970 == 1i) {
        let _e972 = shadow;
        let _e974 = fc;
        fc = (_e974 * (1f - _e972));
    } else {
        let _e976 = (*st_1);
        if (_e976 == 2i) {
            let _e978 = (*T_2);
            tt_3 = (_e978 * 0.85f);
            let _e980 = sd;
            let _e983 = tt_3;
            let _e990 = fc;
            fc = (_e990 * (1f - (0.22f * exp((-(max(_e980, 0f)) / max((_e983 * 0.018f), 1f))))));
            let _e992 = shadow;
            let _e994 = fc;
            fc = (_e994 * (1f - _e992));
        } else {
            let _e996 = (*st_1);
            if (_e996 == 3i) {
                let _e998 = (*T_2);
                tt_4 = (_e998 * 1.7f);
                let _e1000 = p_11;
                let _e1002 = (*hp_1);
                qq = (abs(_e1000) - _e1002);
                let _e1005 = qq[0u];
                let _e1007 = qq[1u];
                if (_e1005 > _e1007) {
                    let _e1010 = p_11[0u];
                    local_9 = vec2<f32>(sign(_e1010), 0f);
                } else {
                    let _e1014 = p_11[1u];
                    local_9 = vec2<f32>(0f, sign(_e1014));
                }
                let _e1017 = local_9;
                nrm = _e1017;
                let _e1018 = nrm;
                shade = dot(_e1018, vec2<f32>(-0.7071f, 0.7071f));
                let _e1020 = tt_4;
                bw_1 = (_e1020 * 0.085f);
                let _e1022 = bw_1;
                let _e1023 = aa;
                let _e1025 = bw_1;
                let _e1026 = aa;
                param_268 = (_e1022 - _e1023);
                param_269 = (_e1025 + _e1026);
                let _e1028 = sd;
                param_270 = _e1028;
                let _e1029 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_268), (&param_269), (&param_270));
                let _e1031 = sd;
                ring = ((1f - _e1029) * step(0f, _e1031));
                let _e1034 = fc;
                let _e1035 = shade;
                let _e1039 = shade;
                lit = clamp(((_e1034 * (1f + (0.16f * _e1035))) + vec3((0.04f * _e1039))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1044 = fc;
                let _e1045 = lit;
                let _e1046 = ring;
                fc = mix(_e1044, _e1045, vec3(_e1046));
                let _e1049 = sd;
                let _e1052 = tt_4;
                let _e1059 = fc;
                fc = (_e1059 * (1f - (0.28f * exp((-(max(_e1049, 0f)) / max((_e1052 * 0.01f), 0.9f))))));
                let _e1061 = shadow;
                let _e1064 = fc;
                fc = (_e1064 * (1f - (_e1061 * 0.8f)));
            } else {
                let _e1066 = (*st_1);
                if (_e1066 == 4i) {
                    let _e1068 = mh;
                    let _e1072 = unnamed_2.B_P[86i];
                    let _e1074 = mh;
                    r4_ = ((0.018f * _e1068) + ((_e1072 * 0.3f) * _e1074));
                    let _e1077 = p_11;
                    param_271 = _e1077;
                    let _e1078 = (*hp_1);
                    param_272 = _e1078;
                    let _e1079 = r4_;
                    param_273 = _e1079;
                    let _e1080 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_271), (&param_272), (&param_273));
                    sd = _e1080;
                    let _e1081 = aa;
                    param_274 = -(_e1081);
                    let _e1083 = aa;
                    param_275 = _e1083;
                    let _e1084 = sd;
                    param_276 = _e1084;
                    let _e1085 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_274), (&param_275), (&param_276));
                    cov_1 = (1f - _e1085);
                    let _e1087 = p_11;
                    let _e1088 = (*T_2);
                    param_277 = (_e1087 + vec2<f32>(0f, (_e1088 * 0.1f)));
                    let _e1092 = (*hp_1);
                    param_278 = _e1092;
                    let _e1093 = r4_;
                    param_279 = _e1093;
                    let _e1094 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_277), (&param_278), (&param_279));
                    sdS = _e1094;
                    let _e1095 = sd;
                    let _e1098 = (*T_2);
                    let _e1105 = fc;
                    fc = (_e1105 * (1f - (0.2f * exp((-(max(_e1095, 0f)) / max((_e1098 * 0.02f), 1f))))));
                    let _e1109 = unnamed_2.B_P[87i];
                    let _e1111 = sdS;
                    let _e1114 = (*T_2);
                    let _e1121 = fc;
                    fc = (_e1121 * (1f - ((_e1109 * 0.6f) * exp((-(max(_e1111, 0f)) / max((_e1114 * 0.28f), 1f))))));
                } else {
                    let _e1123 = (*st_1);
                    if (_e1123 == 5i) {
                        let _e1125 = rr;
                        let _e1127 = p_11;
                        param_280 = _e1127;
                        let _e1128 = (*hp_1);
                        param_281 = _e1128;
                        param_282 = (_e1125 * 0.5f);
                        let _e1129 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_280), (&param_281), (&param_282));
                        sd = _e1129;
                        let _e1130 = aa;
                        param_283 = -(_e1130);
                        let _e1132 = aa;
                        param_284 = _e1132;
                        let _e1133 = sd;
                        param_285 = _e1133;
                        let _e1134 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_283), (&param_284), (&param_285));
                        cov_1 = (1f - _e1134);
                        let _e1136 = p_11;
                        let _e1137 = (*T_2);
                        let _e1139 = (*T_2);
                        param_286 = (_e1136 + vec2<f32>((_e1137 * 0.04f), (_e1139 * 0.1f)));
                        let _e1143 = (*hp_1);
                        param_287 = _e1143;
                        param_288 = 0f;
                        let _e1144 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_286), (&param_287), (&param_288));
                        sdW = _e1144;
                        let _e1147 = unnamed_2.B_P[87i];
                        let _e1150 = sdW;
                        let _e1153 = (*T_2);
                        sh2_ = ((max(_e1147, 0.35f) * 0.6f) * exp((-(max(_e1150, 0f)) / max((_e1153 * 0.3f), 1f))));
                        let _e1159 = col_1;
                        let _e1160 = sh2_;
                        fc = (_e1159 * (1f - _e1160));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_11 = 0i;
                        loop {
                            let _e1163 = i_11;
                            if (_e1163 < 2i) {
                                let _e1165 = i_11;
                                sx = select(1f, -1f, (_e1165 == 0i));
                                let _e1168 = i_11;
                                a_13 = select(-0.7854f, 0.7854f, (_e1168 == 0i));
                                let _e1171 = p_11;
                                let _e1172 = (*hp_1);
                                let _e1173 = sx;
                                let _e1177 = sx;
                                let _e1179 = (*T_2);
                                let _e1182 = (*T_2);
                                v_7 = ((_e1171 - (_e1172 * vec2<f32>(_e1173, 1f))) - vec2<f32>(((-(_e1177) * _e1179) * 0.1f), (-(_e1182) * 0.1f)));
                                let _e1187 = a_13;
                                let _e1190 = v_7[0u];
                                let _e1192 = a_13;
                                let _e1195 = v_7[1u];
                                let _e1198 = a_13;
                                let _e1202 = v_7[0u];
                                let _e1204 = a_13;
                                let _e1207 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1187) * _e1190) + (sin(_e1192) * _e1195)), ((-(sin(_e1198)) * _e1202) + (cos(_e1204) * _e1207)));
                                let _e1211 = (*T_2);
                                tw_2 = (_e1211 * 1.9f);
                                let _e1213 = (*T_2);
                                th = (_e1213 * 0.68f);
                                let _e1216 = q_7[1u];
                                let _e1217 = th;
                                zig = (abs((fract((_e1216 / (_e1217 * 0.16f))) - 0.5f)) * 2f);
                                let _e1224 = tw_2;
                                let _e1226 = zig;
                                let _e1227 = th;
                                ex = ((_e1224 * 0.5f) - ((_e1226 * _e1227) * 0.1f));
                                let _e1231 = aa;
                                let _e1234 = q_7[0u];
                                let _e1236 = ex;
                                let _e1239 = q_7[1u];
                                let _e1241 = th;
                                param_289 = -(_e1231);
                                let _e1245 = aa;
                                param_290 = _e1245;
                                param_291 = max((abs(_e1234) - _e1236), (abs(_e1239) - (_e1241 * 0.5f)));
                                let _e1246 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_289), (&param_290), (&param_291));
                                inT = (1f - _e1246);
                                let _e1248 = seed_3;
                                param_292 = _e1248;
                                param_293 = 1f;
                                let _e1249 = frHv_u0028_f1_u003b_f1_u003b((&param_292), (&param_293));
                                let _e1250 = i_11;
                                hh = fract((_e1249 + (f32(_e1250) * 0.37f)));
                                let _e1255 = hh;
                                param_294 = _e1255;
                                let _e1256 = fr_hue2rgb_u0028_f1_u003b((&param_294));
                                tc_2 = mix(_e1256, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1259 = q_7[0u];
                                let _e1260 = (*T_2);
                                let _e1264 = q_7[1u];
                                let _e1265 = (*T_2);
                                let _e1269 = seed_3;
                                param_295 = (vec2<f32>((_e1259 / (_e1260 * 0.03f)), (_e1264 / (_e1265 * 0.6f))) + vec2(_e1269));
                                let _e1272 = frN_u0028_vf2_u003b((&param_295));
                                let _e1275 = tc_2;
                                tc_2 = (_e1275 * (0.94f + (0.06f * _e1272)));
                                let _e1277 = th;
                                let _e1280 = q_7[1u];
                                param_296 = 0f;
                                param_297 = (_e1277 * 0.5f);
                                param_298 = abs(_e1280);
                                let _e1282 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_296), (&param_297), (&param_298));
                                let _e1285 = tc_2;
                                tc_2 = (_e1285 + vec3((0.05f * (1f - _e1282))));
                                let _e1288 = inT;
                                let _e1290 = tA;
                                param_299 = _e1290;
                                let _e1291 = tC;
                                param_300 = _e1291;
                                param_301 = (_e1288 * 0.8f);
                                let _e1292 = tc_2;
                                param_302 = _e1292;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_299), (&param_300), (&param_301), (&param_302));
                                let _e1293 = param_299;
                                tA = _e1293;
                                let _e1294 = param_300;
                                tC = _e1294;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1295 = i_11;
                                i_11 = (_e1295 + 1i);
                            }
                        }
                        let _e1297 = fc;
                        let _e1298 = tC;
                        let _e1299 = tA;
                        fc = mix(_e1297, _e1298, vec3(_e1299));
                        let _e1302 = tA;
                        innerA = _e1302;
                        let _e1303 = tC;
                        innerC = _e1303;
                    } else {
                        let _e1304 = (*st_1);
                        if (_e1304 == 6i) {
                            let _e1306 = seed_3;
                            param_303 = _e1306;
                            param_304 = 1f;
                            let _e1307 = frHv_u0028_f1_u003b_f1_u003b((&param_303), (&param_304));
                            v0_ = _e1307;
                            let _e1308 = seed_3;
                            param_305 = _e1308;
                            param_306 = 2f;
                            let _e1309 = frHv_u0028_f1_u003b_f1_u003b((&param_305), (&param_306));
                            v1_ = _e1309;
                            let _e1310 = seed_3;
                            param_307 = _e1310;
                            param_308 = 3f;
                            let _e1311 = frHv_u0028_f1_u003b_f1_u003b((&param_307), (&param_308));
                            v2_ = _e1311;
                            let _e1312 = seed_3;
                            param_309 = _e1312;
                            param_310 = 4f;
                            let _e1313 = frHv_u0028_f1_u003b_f1_u003b((&param_309), (&param_310));
                            v3_ = _e1313;
                            let _e1314 = seed_3;
                            param_311 = _e1314;
                            param_312 = 5f;
                            let _e1315 = frHv_u0028_f1_u003b_f1_u003b((&param_311), (&param_312));
                            v4_ = _e1315;
                            let _e1316 = (*T_2);
                            let _e1317 = v0_;
                            let _e1322 = unnamed_2.B_P[81i];
                            bk = ((_e1316 * mix(0.45f, 0.95f, _e1317)) * ((0.7f + ((0.6f * _e1322) * 0f)) + 0f));
                            let _e1328 = v3_;
                            let _e1331 = mh;
                            let _e1335 = unnamed_2.B_P[86i];
                            let _e1337 = mh;
                            rP = (((0.004f + (0.03f * _e1328)) * _e1331) + ((_e1335 * 0.3f) * _e1337));
                            let _e1340 = p_11;
                            let _e1341 = (*T_2);
                            let _e1345 = seed_3;
                            param_313 = ((_e1340 / vec2((_e1341 * 0.7f))) + vec2(_e1345));
                            let _e1348 = frFbm_u0028_vf2_u003b((&param_313));
                            let _e1350 = p_11;
                            let _e1351 = (*T_2);
                            let _e1355 = seed_3;
                            param_314 = ((_e1350 / vec2((_e1351 * 0.1f))) + vec2(_e1355));
                            let _e1358 = frN_u0028_vf2_u003b((&param_314));
                            nP = ((_e1348 * 0.65f) + (_e1358 * 0.35f));
                            let _e1361 = p_11;
                            param_315 = _e1361;
                            let _e1362 = (*hp_1);
                            param_316 = _e1362;
                            let _e1363 = rP;
                            param_317 = _e1363;
                            let _e1364 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_315), (&param_316), (&param_317));
                            let _e1365 = nP;
                            let _e1366 = (*T_2);
                            let _e1369 = rough;
                            sdP = (_e1364 + (((_e1365 * _e1366) * 0.05f) * (0.4f + (_e1369 * 1.5f))));
                            let _e1374 = aa;
                            param_318 = -(_e1374);
                            let _e1376 = aa;
                            param_319 = _e1376;
                            let _e1377 = sdP;
                            param_320 = _e1377;
                            let _e1378 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_318), (&param_319), (&param_320));
                            cov_1 = (1f - _e1378);
                            let _e1380 = p_11;
                            let _e1381 = (*T_2);
                            let _e1382 = v1_;
                            let _e1387 = seed_3;
                            param_321 = (((_e1380 / vec2((_e1381 * mix(1.2f, 3f, _e1382)))) + vec2((_e1387 * 1.1f))) + vec2(3f));
                            let _e1393 = frFbm_u0028_vf2_u003b((&param_321));
                            let _e1395 = bk;
                            let _e1397 = v2_;
                            let _e1400 = rough;
                            wv = ((((_e1393 - 0.5f) * _e1395) * mix(0.5f, 1.3f, _e1397)) * (0.5f + _e1400));
                            let _e1403 = bk;
                            let _e1404 = v4_;
                            let _e1407 = rP;
                            rO = ((_e1403 * mix(0.8f, 2.4f, _e1404)) + _e1407);
                            let _e1409 = (*hp_1);
                            let _e1410 = bk;
                            let _e1413 = p_11;
                            param_322 = _e1413;
                            param_323 = (_e1409 + vec2(_e1410));
                            let _e1414 = rO;
                            param_324 = _e1414;
                            let _e1415 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_322), (&param_323), (&param_324));
                            let _e1416 = wv;
                            let _e1418 = p_11;
                            let _e1419 = (*T_2);
                            let _e1423 = seed_3;
                            param_325 = (((_e1418 / vec2((_e1419 * 0.06f))) + vec2(_e1423)) + vec2(9f));
                            let _e1428 = frN_u0028_vf2_u003b((&param_325));
                            let _e1430 = (*T_2);
                            let _e1433 = rough;
                            sdB = ((_e1415 - _e1416) + ((((_e1428 - 0.5f) * _e1430) * 0.05f) * (0.3f + _e1433)));
                            let _e1437 = aa;
                            param_326 = -(_e1437);
                            let _e1439 = aa;
                            param_327 = _e1439;
                            let _e1440 = sdB;
                            param_328 = _e1440;
                            let _e1441 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_326), (&param_327), (&param_328));
                            blk = (1f - _e1441);
                            let _e1443 = (*T_2);
                            cell_4 = max((_e1443 * 0.07f), 1.5f);
                            let _e1446 = (*dO_1);
                            let _e1447 = cell_4;
                            cp = floor((_e1446 / vec2(_e1447)));
                            let _e1451 = cp;
                            let _e1452 = seed_3;
                            param_329 = (_e1451 + vec2((_e1452 * 0.37f)));
                            let _e1456 = fr_hash12_u0028_vf2_u003b((&param_329));
                            sp_2 = _e1456;
                            let _e1457 = sdB;
                            let _e1460 = (*T_2);
                            nearB = exp((-(max(_e1457, 0f)) / (_e1460 * 0.22f)));
                            let _e1464 = rough;
                            param_330 = (0.82f - (0.2f * _e1464));
                            param_331 = 0.97f;
                            let _e1467 = sp_2;
                            param_332 = _e1467;
                            let _e1468 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_330), (&param_331), (&param_332));
                            let _e1469 = nearB;
                            let _e1471 = sdB;
                            dotR = ((_e1468 * _e1469) * step(0f, _e1471));
                            let _e1474 = (*dO_1);
                            let _e1475 = cell_4;
                            cf = (fract((_e1474 / vec2(_e1475))) - vec2(0.5f));
                            let _e1481 = dotR;
                            let _e1482 = cf;
                            let _e1484 = cp;
                            param_333 = (_e1484 + vec2(7f));
                            let _e1487 = fr_hash12_u0028_vf2_u003b((&param_333));
                            param_334 = 0.25f;
                            param_335 = 0.5f;
                            param_336 = (length(_e1482) / (0.5f + (0.4f * _e1487)));
                            let _e1491 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_334), (&param_335), (&param_336));
                            spl = (_e1481 * (1f - _e1491));
                            let _e1494 = blk;
                            let _e1495 = spl;
                            blk = max(_e1494, _e1495);
                            let _e1497 = col_1;
                            paper = _e1497;
                            let _e1498 = paper;
                            let _e1499 = shadow;
                            let _e1503 = blk;
                            fc = mix((_e1498 * (1f - (_e1499 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1503));
                            let _e1506 = sdP;
                            let _e1510 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1506), 0f)) / max((_e1510 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1517 = (*st_1);
                            if (_e1517 == 7i) {
                                let _e1519 = seed_3;
                                param_337 = _e1519;
                                param_338 = 1f;
                                let _e1520 = frHv_u0028_f1_u003b_f1_u003b((&param_337), (&param_338));
                                v0_1 = _e1520;
                                let _e1521 = seed_3;
                                param_339 = _e1521;
                                param_340 = 2f;
                                let _e1522 = frHv_u0028_f1_u003b_f1_u003b((&param_339), (&param_340));
                                v1_1 = _e1522;
                                let _e1523 = seed_3;
                                param_341 = _e1523;
                                param_342 = 3f;
                                let _e1524 = frHv_u0028_f1_u003b_f1_u003b((&param_341), (&param_342));
                                v2_1 = _e1524;
                                let _e1525 = seed_3;
                                param_343 = _e1525;
                                param_344 = 4f;
                                let _e1526 = frHv_u0028_f1_u003b_f1_u003b((&param_343), (&param_344));
                                v3_1 = _e1526;
                                let _e1527 = seed_3;
                                param_345 = _e1527;
                                param_346 = 5f;
                                let _e1528 = frHv_u0028_f1_u003b_f1_u003b((&param_345), (&param_346));
                                v4_1 = _e1528;
                                let _e1529 = v2_1;
                                if (_e1529 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1531 = v2_1;
                                    if (_e1531 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1533 = v2_1;
                                        local_11 = select(3i, 2i, (_e1533 < 0.78f));
                                    }
                                    let _e1536 = local_11;
                                    local_10 = _e1536;
                                }
                                let _e1537 = local_10;
                                tm = _e1537;
                                let _e1538 = (*T_2);
                                let _e1539 = v0_1;
                                bk_1 = (_e1538 * mix(0.45f, 0.85f, _e1539));
                                let _e1542 = bk_1;
                                let _e1543 = tm;
                                if (_e1543 == 0i) {
                                    let _e1545 = (*T_2);
                                    let _e1547 = v1_1;
                                    local_12 = ((_e1545 * 0.15f) * _e1547);
                                } else {
                                    let _e1549 = (*T_2);
                                    let _e1550 = v1_1;
                                    local_12 = (_e1549 * mix(0.62f, 0.95f, _e1550));
                                }
                                let _e1553 = local_12;
                                bkB = (_e1542 + _e1553);
                                let _e1555 = v3_1;
                                let _e1558 = mh;
                                let _e1562 = unnamed_2.B_P[86i];
                                let _e1564 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1555)) * _e1558) + ((_e1562 * 0.3f) * _e1564));
                                let _e1567 = p_11;
                                param_347 = _e1567;
                                let _e1568 = (*hp_1);
                                param_348 = _e1568;
                                let _e1569 = rP_1;
                                param_349 = _e1569;
                                let _e1570 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_347), (&param_348), (&param_349));
                                sdPh = _e1570;
                                let _e1571 = p_11;
                                let _e1572 = (*T_2);
                                let _e1576 = seed_3;
                                param_350 = ((_e1571 / vec2((_e1572 * 0.5f))) + vec2(_e1576));
                                let _e1579 = frFbm_u0028_vf2_u003b((&param_350));
                                let _e1581 = p_11;
                                let _e1582 = (*T_2);
                                let _e1586 = seed_3;
                                param_351 = ((_e1581 / vec2((_e1582 * 0.08f))) + vec2(_e1586));
                                let _e1589 = frN_u0028_vf2_u003b((&param_351));
                                nP_1 = ((_e1579 * 0.7f) + (_e1589 * 0.3f));
                                let _e1592 = sdPh;
                                let _e1593 = nP_1;
                                let _e1594 = (*T_2);
                                let _e1597 = rough;
                                sdP_1 = (_e1592 + (((_e1593 * _e1594) * 0.07f) * (0.3f + (_e1597 * 1.4f))));
                                let _e1602 = aa;
                                param_352 = -(_e1602);
                                let _e1604 = aa;
                                param_353 = _e1604;
                                let _e1605 = sdP_1;
                                param_354 = _e1605;
                                let _e1606 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                cov_1 = (1f - _e1606);
                                let _e1608 = (*hp_1);
                                let _e1609 = bk_1;
                                let _e1610 = bk_1;
                                let _e1611 = bkB;
                                hpB = (_e1608 + vec2<f32>(_e1609, ((_e1610 + _e1611) * 0.5f)));
                                let _e1616 = bk_1;
                                let _e1617 = bkB;
                                cB = vec2<f32>(0f, ((_e1616 - _e1617) * 0.5f));
                                let _e1621 = p_11;
                                let _e1622 = cB;
                                let _e1624 = bk_1;
                                let _e1625 = v3_1;
                                param_355 = (_e1621 - _e1622);
                                let _e1628 = hpB;
                                param_356 = _e1628;
                                param_357 = (_e1624 * mix(0.5f, 1.8f, _e1625));
                                let _e1629 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_355), (&param_356), (&param_357));
                                sdB_1 = _e1629;
                                let _e1630 = p_11;
                                let _e1631 = (*T_2);
                                let _e1635 = seed_3;
                                param_358 = (((_e1630 / vec2((_e1631 * 0.9f))) + vec2((_e1635 * 1.3f))) + vec2(5f));
                                let _e1641 = frFbm_u0028_vf2_u003b((&param_358));
                                let _e1643 = (*T_2);
                                let _e1646 = rough;
                                let _e1649 = p_11;
                                let _e1650 = (*T_2);
                                let _e1654 = seed_3;
                                param_359 = (((_e1649 / vec2((_e1650 * 0.12f))) + vec2(_e1654)) + vec2(11f));
                                let _e1659 = frN_u0028_vf2_u003b((&param_359));
                                let _e1661 = (*T_2);
                                let _e1665 = sdB_1;
                                sdB_1 = (_e1665 + (((((_e1641 - 0.5f) * _e1643) * 0.22f) * (0.3f + _e1646)) + (((_e1659 - 0.5f) * _e1661) * 0.05f)));
                                let _e1667 = aa;
                                param_360 = -(_e1667);
                                let _e1669 = aa;
                                param_361 = _e1669;
                                let _e1670 = sdB_1;
                                param_362 = _e1670;
                                let _e1671 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                blk_1 = (1f - _e1671);
                                let _e1673 = v4_1;
                                let _e1675 = p_11;
                                let _e1676 = (*T_2);
                                let _e1680 = seed_3;
                                param_363 = ((_e1675 / vec2((_e1676 * 0.3f))) + vec2((_e1680 * 2f)));
                                let _e1684 = frN_u0028_vf2_u003b((&param_363));
                                param_364 = mix(0.95f, 0.72f, _e1673);
                                param_365 = 0.94f;
                                param_366 = _e1684;
                                let _e1685 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_364), (&param_365), (&param_366));
                                let _e1686 = (*T_2);
                                param_367 = (-(_e1686) * 0.25f);
                                param_368 = 0f;
                                let _e1689 = sdB_1;
                                param_369 = _e1689;
                                let _e1690 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_367), (&param_368), (&param_369));
                                nib = (_e1685 * _e1690);
                                let _e1692 = nib;
                                let _e1694 = blk_1;
                                blk_1 = (_e1694 * (1f - _e1692));
                                let _e1696 = col_1;
                                let _e1697 = shadow;
                                let _e1701 = blk_1;
                                fc = mix((_e1696 * (1f - (_e1697 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1701));
                                let _e1704 = seed_3;
                                param_370 = _e1704;
                                param_371 = 6f;
                                let _e1705 = frHv_u0028_f1_u003b_f1_u003b((&param_370), (&param_371));
                                mir = (_e1705 > 0.5f);
                                let _e1707 = mir;
                                if _e1707 {
                                    let _e1709 = (*hp_1)[0u];
                                    let _e1712 = p_11[0u];
                                    local_13 = ((_e1709 * 0.94f) - _e1712);
                                } else {
                                    let _e1715 = p_11[0u];
                                    let _e1717 = (*hp_1)[0u];
                                    local_13 = (_e1715 + (_e1717 * 0.94f));
                                }
                                let _e1720 = local_13;
                                run = _e1720;
                                txt = 0f;
                                let _e1721 = tm;
                                if (_e1721 == 3i) {
                                    let _e1723 = bkB;
                                    h_6 = (_e1723 * 0.16f);
                                    let _e1725 = run;
                                    let _e1727 = p_11[1u];
                                    let _e1729 = (*hp_1)[1u];
                                    let _e1730 = bkB;
                                    param_372 = 0i;
                                    param_373 = vec2<f32>(_e1725, (_e1727 + (_e1729 + (_e1730 * 0.36f))));
                                    let _e1735 = h_6;
                                    param_374 = _e1735;
                                    let _e1736 = (*txtW);
                                    param_375 = _e1736;
                                    let _e1737 = (*zoom_2);
                                    param_376 = _e1737;
                                    let _e1738 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_372), (&param_373), (&param_374), (&param_375), (&param_376));
                                    t0_ = _e1738;
                                    let _e1739 = run;
                                    let _e1741 = p_11[1u];
                                    let _e1743 = (*hp_1)[1u];
                                    let _e1744 = bkB;
                                    param_377 = 2i;
                                    param_378 = vec2<f32>(_e1739, (_e1741 + (_e1743 + (_e1744 * 0.7f))));
                                    let _e1749 = h_6;
                                    param_379 = _e1749;
                                    let _e1750 = (*txtW);
                                    param_380 = _e1750;
                                    let _e1751 = (*zoom_2);
                                    param_381 = _e1751;
                                    let _e1752 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t2_1 = _e1752;
                                    let _e1753 = t0_;
                                    let _e1754 = t2_1;
                                    txt = max(_e1753, _e1754);
                                } else {
                                    let _e1756 = tm;
                                    if (_e1756 == 1i) {
                                        let _e1758 = run;
                                        let _e1760 = p_11[1u];
                                        let _e1762 = (*hp_1)[1u];
                                        let _e1763 = bkB;
                                        let _e1768 = bkB;
                                        param_382 = 0i;
                                        param_383 = vec2<f32>(_e1758, (_e1760 + (_e1762 + (_e1763 * 0.62f))));
                                        param_384 = (_e1768 * 0.24f);
                                        let _e1770 = (*txtW);
                                        param_385 = _e1770;
                                        let _e1771 = (*zoom_2);
                                        param_386 = _e1771;
                                        let _e1772 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                        txt = _e1772;
                                    } else {
                                        let _e1773 = tm;
                                        if (_e1773 == 2i) {
                                            let _e1775 = run;
                                            let _e1777 = p_11[1u];
                                            let _e1779 = (*hp_1)[1u];
                                            let _e1780 = bkB;
                                            let _e1785 = bkB;
                                            param_387 = 2i;
                                            param_388 = vec2<f32>(_e1775, (_e1777 + (_e1779 + (_e1780 * 0.62f))));
                                            param_389 = (_e1785 * 0.24f);
                                            let _e1787 = (*txtW);
                                            param_390 = _e1787;
                                            let _e1788 = (*zoom_2);
                                            param_391 = _e1788;
                                            let _e1789 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                            txt = _e1789;
                                        }
                                    }
                                }
                                let _e1790 = fc;
                                let _e1791 = (*txtC);
                                let _e1792 = txt;
                                let _e1793 = blk_1;
                                let _e1796 = p_11[0u];
                                let _e1799 = (*hp_1)[0u];
                                fc = mix(_e1790, _e1791, vec3((((_e1792 * _e1793) * step(abs(_e1796), (_e1799 * 0.97f))) * 0.9f)));
                                let _e1806 = sdP_1;
                                let _e1810 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1806), 0f)) / max((_e1810 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1816 = (*st_1);
                                if (_e1816 == 8i) {
                                    let _e1818 = seed_3;
                                    param_392 = _e1818;
                                    param_393 = 1f;
                                    let _e1819 = frHv_u0028_f1_u003b_f1_u003b((&param_392), (&param_393));
                                    r0_ = _e1819;
                                    let _e1820 = seed_3;
                                    param_394 = _e1820;
                                    param_395 = 2f;
                                    let _e1821 = frHv_u0028_f1_u003b_f1_u003b((&param_394), (&param_395));
                                    r1_ = _e1821;
                                    let _e1822 = seed_3;
                                    param_396 = _e1822;
                                    param_397 = 3f;
                                    let _e1823 = frHv_u0028_f1_u003b_f1_u003b((&param_396), (&param_397));
                                    r2_ = _e1823;
                                    let _e1824 = seed_3;
                                    param_398 = _e1824;
                                    param_399 = 4f;
                                    let _e1825 = frHv_u0028_f1_u003b_f1_u003b((&param_398), (&param_399));
                                    r3_ = _e1825;
                                    let _e1826 = seed_3;
                                    param_400 = _e1826;
                                    param_401 = 5f;
                                    let _e1827 = frHv_u0028_f1_u003b_f1_u003b((&param_400), (&param_401));
                                    r4_1 = _e1827;
                                    let _e1828 = seed_3;
                                    param_402 = _e1828;
                                    param_403 = 6f;
                                    let _e1829 = frHv_u0028_f1_u003b_f1_u003b((&param_402), (&param_403));
                                    r5_ = _e1829;
                                    let _e1830 = r0_;
                                    if (_e1830 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1832 = r0_;
                                        local_14 = select(2i, 1i, (_e1832 < 0.8f));
                                    }
                                    let _e1835 = local_14;
                                    sideMode = _e1835;
                                    let _e1836 = r1_;
                                    ci = i32(floor((_e1836 * 4f)));
                                    let _e1840 = ci;
                                    if (_e1840 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1842 = ci;
                                        if (_e1842 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1844 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1844 == 2i)));
                                        }
                                        let _e1848 = local_16;
                                        local_15 = _e1848;
                                    }
                                    let _e1849 = local_15;
                                    gc_1 = _e1849;
                                    let _e1850 = ci;
                                    if (_e1850 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1852 = ci;
                                        if (_e1852 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1854 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1854 == 2i)));
                                        }
                                        let _e1858 = local_18;
                                        local_17 = _e1858;
                                    }
                                    let _e1859 = local_17;
                                    lc = _e1859;
                                    let _e1860 = (*T_2);
                                    let _e1861 = r2_;
                                    bk_2 = (_e1860 * mix(0.3f, 0.75f, _e1861));
                                    let _e1864 = r3_;
                                    let _e1867 = mh;
                                    let _e1871 = unnamed_2.B_P[86i];
                                    let _e1873 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1864)) * _e1867) + ((_e1871 * 0.3f) * _e1873));
                                    let _e1876 = p_11;
                                    param_404 = _e1876;
                                    let _e1877 = (*hp_1);
                                    param_405 = _e1877;
                                    let _e1878 = rP_2;
                                    param_406 = _e1878;
                                    let _e1879 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_404), (&param_405), (&param_406));
                                    let _e1880 = p_11;
                                    let _e1881 = (*T_2);
                                    let _e1885 = seed_3;
                                    param_407 = ((_e1880 / vec2((_e1881 * 0.5f))) + vec2(_e1885));
                                    let _e1888 = frFbm_u0028_vf2_u003b((&param_407));
                                    let _e1889 = (*T_2);
                                    let _e1892 = rough;
                                    sdP_2 = (_e1879 + (((_e1888 * _e1889) * 0.03f) * (0.3f + _e1892)));
                                    let _e1896 = aa;
                                    param_408 = -(_e1896);
                                    let _e1898 = aa;
                                    param_409 = _e1898;
                                    let _e1899 = sdP_2;
                                    param_410 = _e1899;
                                    let _e1900 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_408), (&param_409), (&param_410));
                                    cov_1 = (1f - _e1900);
                                    let _e1902 = (*hp_1);
                                    let _e1903 = bk_2;
                                    let _e1906 = rP_2;
                                    let _e1907 = bk_2;
                                    let _e1909 = p_11;
                                    param_411 = _e1909;
                                    param_412 = (_e1902 + vec2(_e1903));
                                    param_413 = (_e1906 + _e1907);
                                    let _e1910 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_411), (&param_412), (&param_413));
                                    let _e1911 = p_11;
                                    let _e1912 = (*T_2);
                                    let _e1916 = seed_3;
                                    param_414 = ((_e1911 / vec2((_e1912 * 0.8f))) + vec2((_e1916 * 1.3f)));
                                    let _e1920 = frFbm_u0028_vf2_u003b((&param_414));
                                    let _e1922 = (*T_2);
                                    let _e1925 = rough;
                                    sdB_2 = (_e1910 + ((((_e1920 - 0.5f) * _e1922) * 0.18f) * (0.3f + _e1925)));
                                    let _e1929 = aa;
                                    param_415 = -(_e1929);
                                    let _e1931 = aa;
                                    param_416 = _e1931;
                                    let _e1932 = sdB_2;
                                    param_417 = _e1932;
                                    let _e1933 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_415), (&param_416), (&param_417));
                                    blk_2 = (1f - _e1933);
                                    let _e1935 = col_1;
                                    let _e1936 = shadow;
                                    let _e1940 = blk_2;
                                    fc = mix((_e1935 * (1f - (_e1936 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1940));
                                    let _e1944 = (*hp_1)[1u];
                                    let _e1945 = r4_1;
                                    per_1 = (_e1944 * mix(0.3f, 0.6f, _e1945));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_12 = 0i;
                                    loop {
                                        let _e1948 = i_12;
                                        if (_e1948 < 2i) {
                                            let _e1950 = sideMode;
                                            let _e1951 = (_e1950 == 1i);
                                            phi_2576_ = _e1951;
                                            if !(_e1951) {
                                                let _e1953 = sideMode;
                                                let _e1955 = i_12;
                                                phi_2576_ = ((_e1953 == 0i) && (_e1955 == 0i));
                                            }
                                            let _e1959 = phi_2576_;
                                            phi_2585_ = _e1959;
                                            if !(_e1959) {
                                                let _e1961 = sideMode;
                                                let _e1963 = i_12;
                                                phi_2585_ = ((_e1961 == 2i) && (_e1963 == 1i));
                                            }
                                            let _e1967 = phi_2585_;
                                            on = _e1967;
                                            let _e1968 = on;
                                            if !(_e1968) {
                                                continue;
                                            }
                                            let _e1970 = i_12;
                                            fi_2 = f32(_e1970);
                                            let _e1972 = i_12;
                                            if (_e1972 == 0i) {
                                                let _e1975 = p_11[0u];
                                                let _e1977 = (*hp_1)[0u];
                                                local_19 = -((_e1975 + _e1977));
                                            } else {
                                                let _e1981 = p_11[0u];
                                                let _e1983 = (*hp_1)[0u];
                                                local_19 = (_e1981 - _e1983);
                                            }
                                            let _e1985 = local_19;
                                            xo = _e1985;
                                            let _e1987 = p_11[1u];
                                            let _e1989 = (*hp_1)[1u];
                                            let _e1991 = per_1;
                                            let _e1993 = seed_3;
                                            let _e1994 = fi_2;
                                            param_418 = vec2<f32>(_e1993, (1f + (_e1994 * 5f)));
                                            let _e1998 = frN_u0028_vf2_u003b((&param_418));
                                            let _e2001 = fi_2;
                                            ph = fract(((((_e1987 + _e1989) / _e1991) + (0.3f * _e1998)) + (_e2001 * 0.37f)));
                                            param_419 = 0.08f;
                                            param_420 = 0.2f;
                                            let _e2005 = ph;
                                            param_421 = _e2005;
                                            let _e2006 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_419), (&param_420), (&param_421));
                                            param_422 = 0.55f;
                                            param_423 = 0.7f;
                                            let _e2007 = ph;
                                            param_424 = _e2007;
                                            let _e2008 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_422), (&param_423), (&param_424));
                                            pat = (_e2006 * (1f - _e2008));
                                            let _e2011 = p_11;
                                            let _e2012 = (*T_2);
                                            let _e2017 = seed_3;
                                            let _e2020 = fi_2;
                                            param_425 = (((_e2011 / vec2(max((_e2012 * 0.15f), 1f))) + vec2(_e2017)) + vec2((_e2020 * 3f)));
                                            let _e2024 = frN_u0028_vf2_u003b((&param_425));
                                            nn = (0.65f + (0.35f * _e2024));
                                            let _e2027 = xo;
                                            let _e2028 = bk_2;
                                            let _e2033 = bk_2;
                                            let _e2038 = pat;
                                            let _e2040 = nn;
                                            g_1 = ((exp((-(abs((_e2027 + (_e2028 * 0.15f)))) / ((_e2033 * 0.9f) + 1f))) * _e2038) * _e2040);
                                            let _e2042 = gOutT;
                                            let _e2043 = g_1;
                                            let _e2044 = aa;
                                            param_426 = -(_e2044);
                                            let _e2046 = aa;
                                            param_427 = _e2046;
                                            let _e2047 = xo;
                                            param_428 = _e2047;
                                            let _e2048 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_426), (&param_427), (&param_428));
                                            gOutT = max(_e2042, (_e2043 * _e2048));
                                            let _e2051 = gInT;
                                            let _e2052 = g_1;
                                            let _e2053 = aa;
                                            param_429 = -(_e2053);
                                            let _e2055 = aa;
                                            param_430 = _e2055;
                                            let _e2056 = xo;
                                            param_431 = _e2056;
                                            let _e2057 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_429), (&param_430), (&param_431));
                                            gInT = max(_e2051, ((_e2052 * (1f - _e2057)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2062 = i_12;
                                            i_12 = (_e2062 + 1i);
                                        }
                                    }
                                    let _e2064 = fc;
                                    let _e2065 = gc_1;
                                    let _e2066 = gOutT;
                                    let _e2069 = blk_2;
                                    fc = mix(_e2064, _e2065, vec3((clamp((_e2066 * 0.95f), 0f, 1f) * _e2069)));
                                    let _e2073 = sdP_2;
                                    let _e2077 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2073), 0f)) / max((_e2077 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2083 = A_2;
                                    param_432 = _e2083;
                                    let _e2084 = C_1;
                                    param_433 = _e2084;
                                    let _e2085 = a1_;
                                    param_434 = _e2085;
                                    param_435 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_432), (&param_433), (&param_434), (&param_435));
                                    let _e2086 = param_432;
                                    A_2 = _e2086;
                                    let _e2087 = param_433;
                                    C_1 = _e2087;
                                    let _e2088 = A_2;
                                    param_436 = _e2088;
                                    let _e2089 = C_1;
                                    param_437 = _e2089;
                                    let _e2090 = gInT;
                                    param_438 = _e2090;
                                    let _e2091 = gc_1;
                                    param_439 = _e2091;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_436), (&param_437), (&param_438), (&param_439));
                                    let _e2092 = param_436;
                                    A_2 = _e2092;
                                    let _e2093 = param_437;
                                    C_1 = _e2093;
                                    let _e2094 = r5_;
                                    if (_e2094 > 0.45f) {
                                        let _e2096 = r5_;
                                        cx = select(-1f, 1f, (_e2096 > 0.72f));
                                        let _e2099 = r5_;
                                        let _e2101 = r5_;
                                        cy = select(-1f, 1f, ((_e2099 > 0.58f) && (_e2101 < 0.86f)));
                                        let _e2105 = cx;
                                        let _e2106 = cy;
                                        let _e2108 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2105, _e2106) * _e2108);
                                        let _e2110 = p_11;
                                        let _e2111 = cc_1;
                                        let _e2114 = mh;
                                        dl_2 = max((length((_e2110 - _e2111)) / (_e2114 * 0.5f)), 0.000001f);
                                        let _e2118 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2118, 1.6f))));
                                        let _e2123 = A_2;
                                        param_440 = _e2123;
                                        let _e2124 = C_1;
                                        param_441 = _e2124;
                                        let _e2125 = lk;
                                        param_442 = _e2125;
                                        let _e2126 = lc;
                                        param_443 = _e2126;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_440), (&param_441), (&param_442), (&param_443));
                                        let _e2127 = param_440;
                                        A_2 = _e2127;
                                        let _e2128 = param_441;
                                        C_1 = _e2128;
                                    }
                                    let _e2129 = A_2;
                                    innerA = _e2129;
                                    let _e2130 = C_1;
                                    innerC = _e2130;
                                } else {
                                    let _e2131 = (*st_1);
                                    if (_e2131 == 9i) {
                                        let _e2134 = (*outSize_4)[1u];
                                        let _e2136 = (*outSize_4)[0u];
                                        pt = (_e2134 > _e2136);
                                        let _e2138 = pt;
                                        if _e2138 {
                                            let _e2139 = p_11;
                                            local_20 = _e2139.yx;
                                        } else {
                                            let _e2141 = p_11;
                                            local_20 = _e2141;
                                        }
                                        let _e2142 = local_20;
                                        pq = _e2142;
                                        let _e2143 = pt;
                                        if _e2143 {
                                            let _e2144 = (*hp_1);
                                            local_21 = _e2144.yx;
                                        } else {
                                            let _e2146 = (*hp_1);
                                            local_21 = _e2146;
                                        }
                                        let _e2147 = local_21;
                                        hq = _e2147;
                                        let _e2148 = pt;
                                        if _e2148 {
                                            let _e2149 = (*cv_1);
                                            local_22 = _e2149.yx;
                                        } else {
                                            let _e2151 = (*cv_1);
                                            local_22 = _e2151;
                                        }
                                        let _e2152 = local_22;
                                        Cq = (_e2152 * 0.5f);
                                        let _e2154 = seed_3;
                                        param_444 = _e2154;
                                        param_445 = 1f;
                                        let _e2155 = frHv_u0028_f1_u003b_f1_u003b((&param_444), (&param_445));
                                        s0_1 = _e2155;
                                        let _e2156 = seed_3;
                                        param_446 = _e2156;
                                        param_447 = 2f;
                                        let _e2157 = frHv_u0028_f1_u003b_f1_u003b((&param_446), (&param_447));
                                        s1_ = _e2157;
                                        let _e2158 = seed_3;
                                        param_448 = _e2158;
                                        param_449 = 3f;
                                        let _e2159 = frHv_u0028_f1_u003b_f1_u003b((&param_448), (&param_449));
                                        s2_ = _e2159;
                                        let _e2160 = seed_3;
                                        param_450 = _e2160;
                                        param_451 = 4f;
                                        let _e2161 = frHv_u0028_f1_u003b_f1_u003b((&param_450), (&param_451));
                                        s3_ = _e2161;
                                        let _e2162 = seed_3;
                                        param_452 = _e2162;
                                        param_453 = 5f;
                                        let _e2163 = frHv_u0028_f1_u003b_f1_u003b((&param_452), (&param_453));
                                        s4_ = _e2163;
                                        let _e2164 = s0_1;
                                        let _e2167 = mh;
                                        let _e2171 = unnamed_2.B_P[86i];
                                        let _e2173 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2164)) * _e2167) + ((_e2171 * 0.3f) * _e2173));
                                        let _e2176 = p_11;
                                        param_454 = _e2176;
                                        let _e2177 = (*hp_1);
                                        param_455 = _e2177;
                                        let _e2178 = rP_3;
                                        param_456 = _e2178;
                                        let _e2179 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_454), (&param_455), (&param_456));
                                        sd = _e2179;
                                        let _e2180 = aa;
                                        param_457 = -(_e2180);
                                        let _e2182 = aa;
                                        param_458 = _e2182;
                                        let _e2183 = sd;
                                        param_459 = _e2183;
                                        let _e2184 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_457), (&param_458), (&param_459));
                                        cov_1 = (1f - _e2184);
                                        let _e2187 = Cq[1u];
                                        let _e2189 = hq[1u];
                                        let _e2191 = (*T_2);
                                        band_1 = min((_e2187 - _e2189), (_e2191 * 1.9f));
                                        let _e2194 = col_1;
                                        fc = _e2194;
                                        let _e2195 = band_1;
                                        let _e2196 = s1_;
                                        pitch = (_e2195 * mix(1f, 1.28f, _e2196));
                                        let _e2200 = pq[0u];
                                        let _e2201 = pitch;
                                        k_9 = floor(((_e2200 / _e2201) + 0.5f));
                                        let _e2206 = pq[0u];
                                        let _e2207 = k_9;
                                        let _e2208 = pitch;
                                        lx = (_e2206 - (_e2207 * _e2208));
                                        let _e2212 = pq[1u];
                                        let _e2215 = hq[1u];
                                        let _e2216 = band_1;
                                        ly = (abs(_e2212) - (_e2215 + (_e2216 * 0.42f)));
                                        let _e2220 = pitch;
                                        let _e2221 = s2_;
                                        let _e2224 = band_1;
                                        let _e2225 = s2_;
                                        holeHp = vec2<f32>((_e2220 * mix(0.24f, 0.34f, _e2221)), (_e2224 * mix(0.17f, 0.22f, _e2225)));
                                        let _e2229 = lx;
                                        let _e2230 = ly;
                                        let _e2232 = band_1;
                                        let _e2233 = s3_;
                                        param_460 = vec2<f32>(_e2229, _e2230);
                                        let _e2236 = holeHp;
                                        param_461 = _e2236;
                                        param_462 = (_e2232 * mix(0.03f, 0.12f, _e2233));
                                        let _e2237 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_460), (&param_461), (&param_462));
                                        hole = _e2237;
                                        let _e2239 = hq[1u];
                                        let _e2241 = pq[1u];
                                        inBandZ = step(_e2239, abs(_e2241));
                                        let _e2244 = fc;
                                        let _e2245 = aa;
                                        param_463 = -(_e2245);
                                        let _e2247 = aa;
                                        param_464 = _e2247;
                                        let _e2248 = hole;
                                        param_465 = _e2248;
                                        let _e2249 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_463), (&param_464), (&param_465));
                                        let _e2251 = inBandZ;
                                        fc = mix(_e2244, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2249) * _e2251)));
                                        let _e2255 = s4_;
                                        mir_1 = (_e2255 > 0.5f);
                                        let _e2257 = seed_3;
                                        param_466 = _e2257;
                                        param_467 = 6f;
                                        let _e2258 = frHv_u0028_f1_u003b_f1_u003b((&param_466), (&param_467));
                                        sw_1 = (_e2258 > 0.5f);
                                        let _e2260 = band_1;
                                        h_7 = (_e2260 * 0.15f);
                                        let _e2263 = hq[1u];
                                        let _e2264 = band_1;
                                        yl = (_e2263 + (_e2264 * 0.8f));
                                        let _e2267 = mir_1;
                                        if _e2267 {
                                            let _e2269 = hq[0u];
                                            let _e2272 = pq[0u];
                                            local_23 = ((_e2269 * 0.9f) - _e2272);
                                        } else {
                                            let _e2275 = pq[0u];
                                            let _e2277 = hq[0u];
                                            local_23 = (_e2275 + (_e2277 * 0.9f));
                                        }
                                        let _e2280 = local_23;
                                        run_1 = _e2280;
                                        let _e2281 = sw_1;
                                        let _e2283 = run_1;
                                        let _e2285 = pq[1u];
                                        let _e2287 = yl;
                                        param_468 = select(0i, 1i, _e2281);
                                        param_469 = vec2<f32>(_e2283, (abs(_e2285) - _e2287));
                                        let _e2290 = h_7;
                                        param_470 = _e2290;
                                        let _e2291 = (*txtW);
                                        param_471 = _e2291;
                                        let _e2292 = (*zoom_2);
                                        param_472 = _e2292;
                                        let _e2293 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_468), (&param_469), (&param_470), (&param_471), (&param_472));
                                        top = _e2293;
                                        let _e2294 = sw_1;
                                        let _e2296 = run_1;
                                        let _e2298 = pq[1u];
                                        let _e2300 = yl;
                                        param_473 = select(1i, 0i, _e2294);
                                        param_474 = vec2<f32>(_e2296, (abs(_e2298) - _e2300));
                                        let _e2303 = h_7;
                                        param_475 = _e2303;
                                        let _e2304 = (*txtW);
                                        param_476 = _e2304;
                                        let _e2305 = (*zoom_2);
                                        param_477 = _e2305;
                                        let _e2306 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        bot = _e2306;
                                        let _e2308 = pq[1u];
                                        let _e2310 = top;
                                        let _e2311 = bot;
                                        txt_1 = select(_e2311, _e2310, (_e2308 > 0f));
                                        let _e2313 = fc;
                                        let _e2314 = (*txtC);
                                        let _e2315 = txt_1;
                                        let _e2316 = inBandZ;
                                        let _e2319 = pq[0u];
                                        let _e2322 = hq[0u];
                                        fc = mix(_e2313, _e2314, vec3((((_e2315 * _e2316) * step(abs(_e2319), (_e2322 * 0.96f))) * 0.92f)));
                                        let _e2329 = sd;
                                        let _e2333 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2329), 0f)) / max((_e2333 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2339 = shadow;
                                        let _e2341 = fc;
                                        fc = (_e2341 * (1f - _e2339));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2343 = cov_1;
    aOut = (1f - _e2343);
    let _e2345 = cov_1;
    let _e2346 = innerA;
    aIn = (_e2345 * _e2346);
    let _e2348 = aOut;
    let _e2349 = aIn;
    a_14 = (_e2348 + _e2349);
    let _e2351 = a_14;
    if (_e2351 > 0.0001f) {
        let _e2353 = fc;
        let _e2354 = aOut;
        let _e2356 = innerC;
        let _e2357 = aIn;
        let _e2360 = a_14;
        local_24 = (((_e2353 * _e2354) + (_e2356 * _e2357)) / vec3(_e2360));
    } else {
        let _e2363 = fc;
        local_24 = _e2363;
    }
    let _e2364 = local_24;
    rgb_2 = _e2364;
    let _e2365 = rgb_2;
    let _e2366 = a_14;
    return vec4<f32>(_e2365.x, _e2365.y, _e2365.z, _e2366);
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

    let _e511 = (*dO_2);
    param_478 = _e511;
    let _e513 = (*g_2).cen;
    param_479 = _e513;
    let _e515 = (*g_2).hp;
    param_480 = _e515;
    let _e517 = (*g_2).T;
    param_481 = _e517;
    let _e519 = (*g_2).st;
    param_482 = _e519;
    let _e520 = (*outSize_5);
    param_483 = _e520;
    let _e522 = (*g_2).cv;
    param_484 = _e522;
    let _e523 = (*zoom_3);
    param_485 = _e523;
    let _e524 = (*txtW_1);
    param_486 = _e524;
    let _e525 = (*txtC_1);
    param_487 = _e525;
    let _e526 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482), (&param_483), (&param_484), (&param_485), (&param_486), (&param_487));
    return _e526;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e499 = (*st_2);
    if (_e499 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e501 = (*st_2);
        if (_e501 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e503 = (*st_2);
            if (_e503 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e505 = (*st_2);
                if (_e505 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e507 = (*st_2);
                    if (_e507 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e509 = (*st_2);
                        if (_e509 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e511 = (*st_2);
                            if (_e511 == 9i) {
                                let _e513 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e513));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e516 = m_6;
    let _e517 = (*T_3);
    return (_e516 * _e517);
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

    let _e507 = (*enabled);
    phi_633_ = _e507;
    if _e507 {
        let _e510 = unnamed_2.B_P[80i];
        phi_633_ = (_e510 > 0.5f);
    }
    let _e513 = phi_633_;
    g_3.on = _e513;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e520 = (*outSize_6);
    g_3.cv = _e520;
    let _e523 = g_3.on;
    if !(_e523) {
        let _e525 = g_3;
        return _e525;
    }
    let _e528 = unnamed_2.B_P[82i];
    eq = (_e528 > 0.5f);
    let _e532 = unnamed_2.B_P[80i];
    g_3.st = i32((_e532 + 0.5f));
    let _e537 = (*outSize_6)[0u];
    let _e539 = (*outSize_6)[1u];
    let _e543 = unnamed_2.B_P[81i];
    g_3.T = (min(_e537, _e539) * (0.012f + (0.2f * _e543)));
    let _e549 = (*outSize_6)[1u];
    let _e551 = (*outSize_6)[0u];
    let _e554 = g_3.st;
    param_488 = _e554;
    let _e556 = g_3.T;
    param_489 = _e556;
    param_490 = (_e549 > _e551);
    let _e557 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_488), (&param_489), (&param_490));
    mg = _e557;
    let _e558 = eq;
    if _e558 {
        let _e559 = (*canvasSize);
        g_3.cv = _e559;
        let _e562 = (*canvasSize)[0u];
        let _e563 = (_e562 < 0.5f);
        phi_703_ = _e563;
        if !(_e563) {
            let _e566 = (*canvasSize)[1u];
            phi_703_ = (_e566 < 0.5f);
        }
        let _e569 = phi_703_;
        if _e569 {
            let _e571 = (*outSize_6)[0u];
            let _e573 = mg[0u];
            let _e577 = (*outSize_6)[1u];
            let _e579 = mg[1u];
            let _e582 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e571 + (2f * _e573)), ((_e577 + _e579) + _e582)) + vec2(0.5f)));
        }
    }
    let _e590 = (*outSize_6)[0u];
    let _e592 = mg[0u];
    let _e596 = (*outSize_6)[0u];
    scx = ((_e590 - (2f * _e592)) / _e596);
    let _e599 = (*outSize_6)[1u];
    let _e601 = mg[1u];
    let _e604 = mg[2u];
    let _e607 = (*outSize_6)[1u];
    scy = (((_e599 - _e601) - _e604) / _e607);
    let _e609 = eq;
    if _e609 {
        local_25 = 1f;
    } else {
        let _e610 = scx;
        let _e611 = scy;
        local_25 = max(min(_e610, _e611), 0.05f);
    }
    let _e614 = local_25;
    g_3.sc = _e614;
    let _e617 = mg[2u];
    let _e619 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e617 - _e619) * 0.5f));
    let _e624 = (*outSize_6);
    let _e627 = g_3.sc;
    g_3.hp = ((_e624 * 0.5f) * _e627);
    let _e630 = g_3;
    return _e630;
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
    var q_8: vec2<f32>;
    var d_2: f32;
    var b0_: vec3<f32>;
    var back: vec3<f32>;
    var y0_: f32;
    var isSky: f32;
    var S_3: vec3<f32>;
    var ring0_: f32;
    var a0_1: f32;
    var stay: f32;
    var e_5: f32;
    var glow: vec3<f32>;
    var local_29: f32;
    var shine: f32;
    var param_540: vec3<f32>;
    var param_541: vec3<f32>;
    var param_542: vec3<f32>;
    var param_543: vec3<f32>;
    var ring_1: f32;
    var gap: f32;
    var t_4: f32;
    var low: f32;
    var a_15: f32;
    var m_7: vec3<f32>;
    var y1_: f32;
    var local_30: f32;
    var edge: f32;
    var far: f32;
    var l0_: vec3<f32>;
    var param_544: vec3<f32>;
    var g_4: vec3<f32>;
    var u_1: vec3<f32>;
    var v_8: vec3<f32>;
    var param_545: vec3<f32>;
    var param_546: vec3<f32>;
    var w_4: f32;
    var local_31: f32;
    var x_7: f32;
    var g_5: vec3<f32>;
    var l0_1: vec3<f32>;
    var param_547: vec3<f32>;
    var param_548: vec3<f32>;
    var param_549: vec3<f32>;
    var param_550: vec3<f32>;
    var param_551: vec3<f32>;
    var withLut: bool;
    var riskX: f32;
    var lin_1: vec3<f32>;
    var param_552: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var lc2_: vec3<f32>;
    var param_553: vec3<f32>;
    var param_554: vec2<f32>;
    var param_555: vec2<f32>;
    var param_556: vec2<f32>;
    var risk: f32;
    var param_557: vec3<f32>;
    var param_558: f32;
    var param_559: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_8: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_560: vec3<f32>;
    var param_561: vec3<f32>;
    var param_562: vec3<f32>;
    var param_563: vec3<f32>;
    var param_564: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_565: vec3<f32>;
    var param_566: vec3<f32>;
    var param_567: vec3<f32>;
    var param_568: vec3<f32>;
    var param_569: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_570: vec3<f32>;
    var param_571: f32;
    var g0_: f32;
    var satM: f32;
    var k_10: f32;
    var dk_2: f32;
    var param_572: vec3<f32>;
    var param_573: vec3<f32>;
    var param_574: vec2<f32>;
    var param_575: f32;
    var param_576: vec2<f32>;
    var param_577: f32;
    var param_578: f32;
    var param_579: f32;
    var hsv: vec3<f32>;
    var param_580: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_610: f32;
    var param_611: f32;
    var param_612: f32;
    var param_613: f32;
    var param_614: f32;
    var param_615: f32;
    var param_616: f32;
    var param_617: f32;
    var param_618: f32;
    var param_619: f32;
    var param_620: f32;
    var param_621: vec3<f32>;
    var q_9: vec3<f32>;
    var lc_1: vec3<f32>;
    var o_3: vec3<f32>;
    var yo: f32;
    var cc_3: vec3<f32>;
    var co: vec3<f32>;
    var n_3: f32;
    var u_2: vec3<f32>;
    var pf: f32;
    var po: f32;
    var l2_: vec3<f32>;
    var param_622: vec3<f32>;
    var param_623: vec3<f32>;
    var param_624: vec2<f32>;
    var param_625: vec2<f32>;
    var param_626: vec2<f32>;
    var param_627: vec3<f32>;
    var param_628: f32;
    var param_629: vec3<f32>;
    var param_630: vec3<f32>;
    var param_631: f32;
    var param_632: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_633: f32;
    var hc3_: vec3<f32>;
    var param_634: f32;
    var mc3_: vec3<f32>;
    var param_635: f32;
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
    var local_32: f32;
    var q_10: vec3<f32>;
    var param_636: f32;
    var param_637: i32;
    var param_638: f32;
    var param_639: i32;
    var param_640: f32;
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
    var param_641: vec2<f32>;
    var param_642: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_643: f32;
    var param_644: f32;
    var param_645: f32;
    var param_646: f32;
    var ampL: f32;
    var param_647: f32;
    var param_648: f32;
    var param_649: f32;
    var param_650: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_651: vec2<f32>;
    var param_652: f32;
    var gmode: f32;
    var local_33: f32;
    var colAmt: f32;
    var amul: f32;
    var local_34: f32;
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
    var phi_9084_: bool;
    var phi_10178_: bool;
    var phi_10185_: bool;

    let _e833 = gl_GlobalInvocationID_1;
    let _e836 = unnamed.TILE;
    gid = (_e833.xy + _e836.xy);
    let _e841 = unnamed_6.B_X.outW;
    let _e844 = unnamed_6.B_X.outH;
    outSize_7 = vec2<f32>(_e841, _e844);
    let _e848 = unnamed_6.B_X.canvasW;
    let _e851 = unnamed_6.B_X.canvasH;
    let _e855 = unnamed_6.B_X.frOn;
    let _e857 = outSize_7;
    param_491 = _e857;
    param_492 = vec2<f32>(_e848, _e851);
    param_493 = (_e855 > 0.5f);
    let _e858 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_491), (&param_492), (&param_493));
    fg = _e858;
    let _e860 = fg.cv;
    cvSize = _e860;
    let _e862 = gid[0u];
    let _e865 = cvSize[0u];
    let _e866 = (f32(_e862) >= _e865);
    phi_7801_ = _e866;
    if !(_e866) {
        let _e869 = gid[1u];
        let _e872 = cvSize[1u];
        phi_7801_ = (f32(_e869) >= _e872);
    }
    let _e875 = phi_7801_;
    if _e875 {
        return;
    }
    let _e876 = textureDimensions(T_src, 0i);
    let _e881 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e876).x)), f32(bitcast<u32>(vec2<i32>(_e881).y)));
    let _e888 = gid[0u];
    let _e892 = cvSize[0u];
    let _e896 = cvSize[1u];
    let _e899 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e888) + 0.5f) - (0.5f * _e892)), (((0.5f * _e896) - f32(_e899)) - 0.5f));
    let _e905 = fg.on;
    if _e905 {
        let _e906 = dO_3;
        let _e908 = fg.cen;
        let _e911 = fg.sc;
        local_26 = ((_e906 - _e908) / vec2(_e911));
    } else {
        let _e914 = dO_3;
        local_26 = _e914;
    }
    let _e915 = local_26;
    dU = _e915;
    let _e917 = dU[0u];
    let _e919 = dU[1u];
    dP = vec2<f32>(_e917, -(_e919));
    let _e922 = dP;
    let _e925 = unnamed_6.B_X.offX;
    let _e928 = unnamed_6.B_X.offY;
    dd = (_e922 + vec2<f32>(_e925, _e928));
    let _e931 = size_3;
    let _e935 = unnamed_6.B_X.m0_;
    let _e937 = dd[0u];
    let _e941 = unnamed_6.B_X.m1_;
    let _e943 = dd[1u];
    let _e948 = unnamed_6.B_X.m2_;
    let _e950 = dd[0u];
    let _e954 = unnamed_6.B_X.m3_;
    let _e956 = dd[1u];
    sp_3 = ((_e931 * 0.5f) + vec2<f32>(((_e935 * _e937) + (_e941 * _e943)), ((_e948 * _e950) + (_e954 * _e956))));
    let _e961 = sp_3;
    let _e962 = size_3;
    uv_10 = (_e961 / _e962);
    let _e964 = dP;
    let _e965 = outSize_7;
    fuv_5 = ((_e964 / _e965) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e970 = fg.on;
    if _e970 {
        let _e973 = unnamed_6.B_X.ftw0_;
        let _e976 = unnamed_6.B_X.ftw1_;
        let _e979 = unnamed_6.B_X.ftw2_;
        let _e983 = unnamed_6.B_X.ftc0_;
        let _e986 = unnamed_6.B_X.ftc1_;
        let _e989 = unnamed_6.B_X.ftc2_;
        let _e991 = dO_3;
        param_494 = _e991;
        let _e992 = fg;
        param_495 = _e992;
        let _e993 = outSize_7;
        param_496 = _e993;
        param_497 = 1f;
        param_498 = vec4<f32>(_e973, _e976, _e979, 1f);
        param_499 = vec3<f32>(_e983, _e986, _e989);
        let _e994 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_494), (&param_495), (&param_496), (&param_497), (&param_498), (&param_499));
        frL = _e994;
        let _e997 = unnamed_6.B_X.frEdge;
        if (_e997 > 0.5f) {
            let _e999 = frL;
            param_500 = _e999;
            let _e1000 = dO_3;
            param_501 = _e1000;
            let _e1002 = fg.cv;
            param_502 = _e1002;
            param_503 = 1f;
            let _e1003 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_500), (&param_501), (&param_502), (&param_503));
            frL = _e1003;
        }
    }
    let _e1005 = fuv_5[0u];
    let _e1006 = (_e1005 >= 0f);
    phi_7967_ = _e1006;
    if _e1006 {
        let _e1008 = fuv_5[0u];
        phi_7967_ = (_e1008 <= 1f);
    }
    let _e1011 = phi_7967_;
    phi_7973_ = _e1011;
    if _e1011 {
        let _e1013 = fuv_5[1u];
        phi_7973_ = (_e1013 >= 0f);
    }
    let _e1016 = phi_7973_;
    phi_7979_ = _e1016;
    if _e1016 {
        let _e1018 = fuv_5[1u];
        phi_7979_ = (_e1018 <= 1f);
    }
    let _e1021 = phi_7979_;
    inCrop = _e1021;
    let _e1022 = size_3;
    ep = (vec2(1.5f) / _e1022);
    let _e1025 = inCrop;
    let _e1026 = !(_e1025);
    phi_7995_ = _e1026;
    if !(_e1026) {
        let _e1029 = uv_10[0u];
        let _e1031 = ep[0u];
        phi_7995_ = (_e1029 < -(_e1031));
    }
    let _e1035 = phi_7995_;
    phi_8005_ = _e1035;
    if !(_e1035) {
        let _e1038 = uv_10[1u];
        let _e1040 = ep[1u];
        phi_8005_ = (_e1038 < -(_e1040));
    }
    let _e1044 = phi_8005_;
    phi_8015_ = _e1044;
    if !(_e1044) {
        let _e1047 = uv_10[0u];
        let _e1049 = ep[0u];
        phi_8015_ = (_e1047 > (1f + _e1049));
    }
    let _e1053 = phi_8015_;
    phi_8025_ = _e1053;
    if !(_e1053) {
        let _e1056 = uv_10[1u];
        let _e1058 = ep[1u];
        phi_8025_ = (_e1056 > (1f + _e1058));
    }
    let _e1062 = phi_8025_;
    if _e1062 {
        let _e1064 = fg.on;
        if !(_e1064) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1066 = gid;
            let _e1069 = unnamed.TILE;
            let _e1073 = bgc;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1066) - bitcast<vec2<i32>>(_e1069.xy)), _e1073);
            return;
        }
        let _e1074 = frL;
        fo_1 = clamp(_e1074.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1077 = gid;
        let _e1080 = unnamed.TILE;
        let _e1084 = fo_1;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1077) - bitcast<vec2<i32>>(_e1080.xy)), vec4<f32>(_e1084.x, _e1084.y, _e1084.z, 1f));
        return;
    }
    let _e1090 = size_3[0u];
    let _e1092 = size_3[1u];
    maxdim = max(_e1090, _e1092);
    let _e1094 = uv_10;
    let _e1095 = textureSampleLevel(T_src, sLin, _e1094, 0f);
    param_506 = _e1095;
    let _e1096 = srcFix_u0028_vf4_u003b((&param_506));
    wide0_ = _e1096.xyz;
    let _e1098 = wide0_;
    base_1 = clamp(_e1098, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1102 = unnamed_6.B_X.r4_;
    if (_e1102 > 0.5f) {
        let _e1104 = wide0_;
        let _e1105 = base_1;
        let _e1109 = wide0_[0u];
        let _e1111 = wide0_[1u];
        let _e1113 = wide0_[2u];
        wide = (clamp((_e1104 - _e1105), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1109, min(_e1111, _e1113)))));
    }
    let _e1121 = unnamed_6.B_X.r3_;
    if (_e1121 > 0.5f) {
        let _e1123 = uv_10;
        let _e1124 = textureSampleLevel(T_personT, sLin, _e1123, 0f);
        local_28 = _e1124.x;
    } else {
        local_28 = 0f;
    }
    let _e1126 = local_28;
    pmV = _e1126;
    let _e1129 = unnamed_2.B_P[38i];
    if (_e1129 > 0f) {
        let _e1131 = fuv_5;
        dv_1 = (_e1131 - vec2(0.5f));
        let _e1136 = unnamed_2.B_P[38i];
        ak = (_e1136 * 0.012f);
        let _e1138 = base_1;
        ab_1 = _e1138;
        let _e1141 = unnamed_6.B_X.offX;
        let _e1144 = unnamed_6.B_X.offY;
        o_2 = vec2<f32>(_e1141, _e1144);
        let _e1146 = fuv_5;
        let _e1147 = dv_1;
        let _e1148 = ak;
        let _e1153 = outSize_7;
        let _e1155 = o_2;
        da = ((((_e1146 + (_e1147 * _e1148)) - vec2(0.5f)) * _e1153) + _e1155);
        let _e1157 = fuv_5;
        let _e1158 = dv_1;
        let _e1159 = ak;
        let _e1164 = outSize_7;
        let _e1166 = o_2;
        db = ((((_e1157 - (_e1158 * _e1159)) - vec2(0.5f)) * _e1164) + _e1166);
        let _e1168 = size_3;
        let _e1172 = unnamed_6.B_X.m0_;
        let _e1174 = da[0u];
        let _e1178 = unnamed_6.B_X.m1_;
        let _e1180 = da[1u];
        let _e1185 = unnamed_6.B_X.m2_;
        let _e1187 = da[0u];
        let _e1191 = unnamed_6.B_X.m3_;
        let _e1193 = da[1u];
        let _e1198 = size_3;
        ua = (((_e1168 * 0.5f) + vec2<f32>(((_e1172 * _e1174) + (_e1178 * _e1180)), ((_e1185 * _e1187) + (_e1191 * _e1193)))) / _e1198);
        let _e1200 = size_3;
        let _e1204 = unnamed_6.B_X.m0_;
        let _e1206 = db[0u];
        let _e1210 = unnamed_6.B_X.m1_;
        let _e1212 = db[1u];
        let _e1217 = unnamed_6.B_X.m2_;
        let _e1219 = db[0u];
        let _e1223 = unnamed_6.B_X.m3_;
        let _e1225 = db[1u];
        let _e1230 = size_3;
        ub = (((_e1200 * 0.5f) + vec2<f32>(((_e1204 * _e1206) + (_e1210 * _e1212)), ((_e1217 * _e1219) + (_e1223 * _e1225)))) / _e1230);
        let _e1232 = ua;
        let _e1233 = textureSampleLevel(T_src, sLin, _e1232, 0f);
        param_507 = _e1233;
        let _e1234 = srcFix_u0028_vf4_u003b((&param_507));
        ab_1[0u] = clamp(_e1234.x, 0f, 1f);
        let _e1238 = ub;
        let _e1239 = textureSampleLevel(T_src, sLin, _e1238, 0f);
        param_508 = _e1239;
        let _e1240 = srcFix_u0028_vf4_u003b((&param_508));
        ab_1[2u] = clamp(_e1240.z, 0f, 1f);
        let _e1244 = base_1;
        let _e1245 = ab_1;
        let _e1248 = unnamed_2.B_P[39i];
        base_1 = mix(_e1244, _e1245, vec3(_e1248));
    }
    let _e1253 = unnamed_6.B_X.m0_;
    let _e1256 = unnamed_6.B_X.m1_;
    let _e1259 = unnamed_6.B_X.m2_;
    let _e1262 = unnamed_6.B_X.m3_;
    let _e1264 = base_1;
    param_509 = _e1264;
    let _e1265 = uv_10;
    param_510 = _e1265;
    let _e1266 = fuv_5;
    param_511 = _e1266;
    let _e1267 = outSize_7;
    param_512 = _e1267;
    let _e1268 = size_3;
    param_513 = _e1268;
    param_514 = vec4<f32>(_e1253, _e1256, _e1259, _e1262);
    let _e1269 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_509), (&param_510), (&param_511), (&param_512), (&param_513), (&param_514));
    base_1 = _e1269;
    let _e1270 = base_1;
    org = _e1270;
    let _e1271 = base_1;
    c_20 = _e1271;
    let _e1274 = unnamed_2.B_P[6i];
    if (_e1274 > 0f) {
        let _e1277 = outSize_7[0u];
        let _e1279 = outSize_7[1u];
        let _e1283 = unnamed_6.B_X.grainScale;
        let _e1289 = unnamed_6.B_X.grainScale;
        let _e1290 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1277, _e1279) * _e1283) / 1600f))) / (_e1290 * _e1289));
        let _e1294 = uv_10;
        let _e1296 = t_3[0u];
        let _e1299 = textureSampleLevel(T_src, sLin, (_e1294 + vec2<f32>(_e1296, 0f)), 0f);
        param_515 = _e1299;
        let _e1300 = srcFix_u0028_vf4_u003b((&param_515));
        let _e1303 = uv_10;
        let _e1305 = t_3[0u];
        let _e1308 = textureSampleLevel(T_src, sLin, (_e1303 - vec2<f32>(_e1305, 0f)), 0f);
        param_516 = _e1308;
        let _e1309 = srcFix_u0028_vf4_u003b((&param_516));
        let _e1313 = uv_10;
        let _e1315 = t_3[1u];
        let _e1318 = textureSampleLevel(T_src, sLin, (_e1313 + vec2<f32>(0f, _e1315)), 0f);
        param_517 = _e1318;
        let _e1319 = srcFix_u0028_vf4_u003b((&param_517));
        let _e1323 = uv_10;
        let _e1325 = t_3[1u];
        let _e1328 = textureSampleLevel(T_src, sLin, (_e1323 - vec2<f32>(0f, _e1325)), 0f);
        param_518 = _e1328;
        let _e1329 = srcFix_u0028_vf4_u003b((&param_518));
        bl_1 = ((((clamp(_e1300.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1309.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1319.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1329.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1334 = c_20;
        let _e1335 = bl_1;
        let _e1339 = unnamed_2.B_P[6i];
        let _e1342 = c_20;
        c_20 = (_e1342 + (((_e1334 - _e1335) * _e1339) * 2f));
    }
    let _e1346 = unnamed_2.B_P[7i];
    if (abs(_e1346) > 0.001f) {
        let _e1349 = maxdim;
        lod_10 = clamp(log2((_e1349 / 120f)), 2f, 9f);
        let _e1353 = uv_10;
        let _e1354 = lod_10;
        let _e1357 = unnamed_6.B_X.blurScale;
        let _e1360 = textureSampleLevel(T_blurT, sLin, _e1353, max((_e1354 - _e1357), 0f));
        bl_2 = clamp(_e1360.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1363 = c_20;
        lb = dot(_e1363, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1365 = bl_2;
        lbl = dot(_e1365, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1367 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1367, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1375 = lb;
        let _e1376 = lbl;
        let _e1380 = unnamed_2.B_P[7i];
        let _e1383 = mm;
        let _e1385 = c_20;
        c_20 = (_e1385 + vec3(((((_e1375 - _e1376) * _e1380) * 1.6f) * _e1383)));
    }
    let _e1390 = unnamed_6.B_X.r0_;
    if (_e1390 > 0.5f) {
        let _e1392 = c_20;
        param_519 = _e1392;
        let _e1393 = uv_10;
        param_520 = _e1393;
        let _e1394 = fuv_5;
        param_521 = _e1394;
        let _e1395 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_519), (&param_520), (&param_521));
        c_20 = _e1395;
    }
    let _e1398 = unnamed_2.B_P[20i];
    let _e1399 = (_e1398 > 0f);
    phi_8486_ = _e1399;
    if !(_e1399) {
        let _e1403 = unnamed_2.B_P[26i];
        phi_8486_ = (_e1403 > 0f);
    }
    let _e1406 = phi_8486_;
    if _e1406 {
        let _e1407 = maxdim;
        texLong = _e1407;
        let _e1410 = unnamed_2.B_P[20i];
        if (_e1410 > 0f) {
            let _e1412 = c_20;
            c0_ = _e1412;
            let _e1413 = texLong;
            let _e1416 = unnamed_2.B_P[21i];
            let _e1422 = uv_10;
            param_522 = _e1422;
            param_523 = clamp(log2((_e1413 * (0.012f + (0.05f * _e1416)))), 2f, 9f);
            let _e1423 = size_3;
            param_524 = _e1423;
            let _e1426 = unnamed_6.B_X.blurScale;
            param_525 = _e1426;
            let _e1427 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_522), (&param_523), (&param_524), (&param_525));
            bl_3 = _e1427;
            let _e1428 = bl_3;
            let _e1429 = bl_3;
            gc_2 = (_e1428 * smoothstep(0.2f, 0.85f, dot(_e1429, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1433 = c_20;
            let _e1436 = gc_2;
            let _e1439 = unnamed_2.B_P[20i];
            c_20 = (vec3(1f) - ((vec3(1f) - _e1433) * (vec3(1f) - clamp(((_e1436 * _e1439) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1448 = c_20;
            let _e1449 = bl_3;
            let _e1452 = unnamed_2.B_P[20i];
            c_20 = mix(_e1448, _e1449, vec3((_e1452 * 0.18f)));
            let _e1456 = c0_;
            let _e1457 = c_20;
            let _e1460 = unnamed_2.B_P[22i];
            c_20 = mix(_e1456, _e1457, vec3(_e1460));
        }
        let _e1465 = unnamed_2.B_P[26i];
        if (_e1465 > 0f) {
            let _e1467 = texLong;
            let _e1470 = unnamed_2.B_P[27i];
            let _e1476 = uv_10;
            param_526 = _e1476;
            param_527 = clamp(log2((_e1467 * (0.012f + (0.036f * _e1470)))), 2f, 9f);
            let _e1477 = size_3;
            param_528 = _e1477;
            let _e1480 = unnamed_6.B_X.blurScale;
            param_529 = _e1480;
            let _e1481 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_526), (&param_527), (&param_528), (&param_529));
            hb_1 = _e1481;
            let _e1482 = hb_1;
            let _e1488 = unnamed_2.B_P[26i];
            let _e1492 = unnamed_2.B_P[28i];
            let _e1495 = c_20;
            c_20 = (_e1495 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1482, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1488) * _e1492) * 0.6f));
        }
    }
    let _e1499 = unnamed_2.B_P[23i];
    if (_e1499 > 0f) {
        let _e1501 = c_20;
        d0_ = _e1501;
        let _e1502 = maxdim;
        let _e1505 = unnamed_2.B_P[24i];
        let _e1511 = uv_10;
        param_530 = _e1511;
        param_531 = clamp(log2((_e1502 * (0.01f + (0.075f * _e1505)))), 2f, 9f);
        let _e1512 = size_3;
        param_532 = _e1512;
        let _e1515 = unnamed_6.B_X.blurScale;
        param_533 = _e1515;
        let _e1516 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_530), (&param_531), (&param_532), (&param_533));
        bd = _e1516;
        let _e1517 = bd;
        lbd = dot(_e1517, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1519 = lbd;
        let _e1521 = bd;
        let _e1524 = unnamed_2.B_P[23i];
        let _e1531 = unnamed_2.B_P[23i];
        bs = (mix(vec3(_e1519), _e1521, vec3((1f + (0.3f * _e1524)))) * (1f + (0.45f * _e1531)));
        let _e1535 = c_20;
        let _e1538 = bs;
        let _e1541 = unnamed_2.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1535) * (vec3(1f) - clamp((_e1538 * (0.85f * _e1541)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1550 = c_20;
        let _e1551 = bd;
        let _e1554 = unnamed_2.B_P[23i];
        soft = mix(_e1550, _e1551, vec3((0.62f * _e1554)));
        let _e1558 = scr;
        let _e1559 = soft;
        c_20 = mix(_e1558, _e1559, vec3(0.45f));
        let _e1562 = c_20;
        let _e1563 = c_20;
        let _e1568 = unnamed_2.B_P[23i];
        c_20 = mix(_e1562, vec3(dot(_e1563, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1568)));
        let _e1572 = d0_;
        let _e1573 = c_20;
        let _e1576 = unnamed_2.B_P[25i];
        c_20 = mix(_e1572, _e1573, vec3(_e1576));
    }
    let _e1582 = unnamed_3.B_LY[0i][0u];
    if (_e1582 > 0.5f) {
        let _e1584 = c_20;
        param_534 = _e1584;
        let _e1585 = fuv_5;
        param_535 = _e1585;
        param_536 = 0i;
        let _e1586 = outSize_7;
        param_537 = _e1586;
        let _e1589 = unnamed_6.B_X.dustLod;
        param_538 = _e1589;
        let _e1590 = pmV;
        param_539 = _e1590;
        let _e1591 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_534), (&param_535), (&param_536), (&param_537), (&param_538), (&param_539));
        cl0_ = _e1591;
        let _e1592 = cl0_;
        let _e1593 = c_20;
        let _e1595 = org;
        org = (_e1595 + (_e1592 - _e1593));
        let _e1597 = cl0_;
        c_20 = _e1597;
    }
    lunaH = 0f;
    let _e1600 = unnamed_6.B_X.mnR;
    if (_e1600 > 0f) {
        let _e1602 = sp_3;
        let _e1605 = unnamed_6.B_X.mnX;
        let _e1608 = unnamed_6.B_X.mnY;
        let _e1610 = size_3;
        let _e1615 = unnamed_6.B_X.mnR;
        let _e1616 = maxdim;
        q_8 = ((_e1602 - (vec2<f32>(_e1605, _e1608) * _e1610)) / vec2((_e1615 * _e1616)));
        let _e1620 = q_8;
        d_2 = length(_e1620);
        let _e1622 = wide0_;
        b0_ = clamp(_e1622, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        back = vec3<f32>(0f, 0f, 0f);
        let _e1624 = b0_;
        y0_ = dot(_e1624, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        isSky = 1f;
        let _e1626 = d_2;
        let _e1629 = unnamed_6.B_X.mnZone;
        if (_e1626 < _e1629) {
            let _e1633 = unnamed_6.B_X.mnA0_;
            let _e1636 = unnamed_6.B_X.mnA1_;
            let _e1639 = unnamed_6.B_X.mnA2_;
            let _e1643 = unnamed_6.B_X.mnB0_;
            let _e1646 = unnamed_6.B_X.mnB1_;
            let _e1649 = unnamed_6.B_X.mnB2_;
            let _e1652 = q_8[0u];
            let _e1657 = unnamed_6.B_X.mnC0_;
            let _e1660 = unnamed_6.B_X.mnC1_;
            let _e1663 = unnamed_6.B_X.mnC2_;
            let _e1666 = q_8[1u];
            let _e1671 = unnamed_6.B_X.mnD0_;
            let _e1674 = unnamed_6.B_X.mnD1_;
            let _e1677 = unnamed_6.B_X.mnD2_;
            let _e1680 = q_8[0u];
            let _e1682 = q_8[0u];
            let _e1685 = q_8[1u];
            let _e1687 = q_8[1u];
            let _e1694 = unnamed_6.B_X.mnE0_;
            let _e1697 = unnamed_6.B_X.mnE1_;
            let _e1700 = unnamed_6.B_X.mnE2_;
            let _e1703 = q_8[0u];
            let _e1706 = q_8[1u];
            S_3 = clamp(((((vec3<f32>(_e1633, _e1636, _e1639) + (vec3<f32>(_e1643, _e1646, _e1649) * _e1652)) + (vec3<f32>(_e1657, _e1660, _e1663) * _e1666)) + (vec3<f32>(_e1671, _e1674, _e1677) * ((_e1680 * _e1682) - (_e1685 * _e1687)))) + (vec3<f32>(_e1694, _e1697, _e1700) * ((2f * _e1703) * _e1706))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1711 = S_3;
            ring0_ = dot(_e1711, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1715 = unnamed_6.B_X.mnT;
            let _e1718 = unnamed_6.B_X.mnLow;
            let _e1721 = unnamed_6.B_X.mnMid;
            let _e1725 = unnamed_6.B_X.mnK;
            let _e1728 = ring0_;
            let _e1732 = unnamed_6.B_X.mnLow;
            let _e1733 = ring0_;
            a0_1 = clamp((((_e1715 * pow((_e1718 / _e1721), _e1725)) - _e1728) / max((_e1732 - _e1733), 0.001f)), 0.12f, 1f);
            let _e1738 = a0_1;
            let _e1742 = unnamed_6.B_X.mnOut;
            stay = (1f - ((1f - _e1738) * _e1742));
            let _e1745 = d_2;
            e_5 = (_e1745 - 1.15f);
            let _e1749 = unnamed_6.B_X.mnGR;
            let _e1752 = unnamed_6.B_X.mnGG;
            let _e1755 = unnamed_6.B_X.mnGB;
            let _e1759 = unnamed_6.B_X.mnG0_;
            let _e1760 = e_5;
            if (_e1760 > 0f) {
                let _e1762 = e_5;
                let _e1765 = unnamed_6.B_X.mnG1_;
                let _e1766 = e_5;
                let _e1769 = unnamed_6.B_X.mnG2_;
                local_29 = (_e1762 * (_e1765 + (_e1766 * _e1769)));
            } else {
                let _e1773 = e_5;
                let _e1777 = unnamed_6.B_X.mnG1_;
                local_29 = (max(_e1773, -0.3f) * max(_e1777, -1.2f));
            }
            let _e1780 = local_29;
            glow = (vec3<f32>(_e1749, _e1752, _e1755) * exp((_e1759 + _e1780)));
            let _e1784 = ring0_;
            shine = _e1784;
            let _e1787 = unnamed_6.B_X.mnGG;
            let _e1789 = d_2;
            if ((_e1787 > 0f) && (_e1789 > 0.75f)) {
                let _e1792 = S_3;
                param_540 = _e1792;
                let _e1793 = s2l_u0028_vf3_u003b((&param_540));
                let _e1794 = glow;
                param_541 = (_e1793 + _e1794);
                let _e1796 = l2s_u0028_vf3_u003b((&param_541));
                shine = dot(_e1796, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
                let _e1798 = S_3;
                param_542 = _e1798;
                let _e1799 = s2l_u0028_vf3_u003b((&param_542));
                let _e1800 = glow;
                let _e1801 = stay;
                let _e1802 = d_2;
                param_543 = (_e1799 + (_e1800 * (_e1801 * smoothstep(0.75f, 0.9f, _e1802))));
                let _e1807 = l2s_u0028_vf3_u003b((&param_543));
                S_3 = _e1807;
            }
            let _e1808 = S_3;
            back = _e1808;
            let _e1809 = S_3;
            ring_1 = dot(_e1809, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1813 = unnamed_6.B_X.mnLow;
            let _e1814 = ring_1;
            gap = max((_e1813 - _e1814), 0.001f);
            let _e1817 = y0_;
            let _e1818 = ring_1;
            let _e1821 = gap;
            t_4 = (max((_e1817 - _e1818), 0f) / _e1821);
            let _e1825 = unnamed_6.B_X.mnT;
            let _e1828 = unnamed_6.B_X.mnLow;
            let _e1831 = unnamed_6.B_X.mnMid;
            let _e1835 = unnamed_6.B_X.mnK;
            let _e1838 = ring_1;
            let _e1839 = gap;
            low = max((_e1825 * pow((_e1828 / _e1831), _e1835)), (_e1838 + (0.08f * _e1839)));
            let _e1843 = low;
            let _e1844 = ring_1;
            let _e1846 = gap;
            a_15 = ((((_e1843 - _e1844) / _e1846) - 0.03f) / 0.97f);
            let _e1850 = b0_;
            m_7 = _e1850;
            let _e1851 = y0_;
            let _e1852 = ring_1;
            if (_e1851 > (_e1852 + 0.00001f)) {
                let _e1855 = y0_;
                let _e1858 = unnamed_6.B_X.mnLow;
                if (_e1855 > _e1858) {
                    let _e1862 = unnamed_6.B_X.mnT;
                    let _e1863 = y0_;
                    let _e1866 = unnamed_6.B_X.mnMid;
                    let _e1870 = unnamed_6.B_X.mnK;
                    let _e1873 = low;
                    local_30 = max((_e1862 * pow((_e1863 / _e1866), _e1870)), _e1873);
                } else {
                    let _e1875 = ring_1;
                    let _e1876 = gap;
                    let _e1877 = a_15;
                    let _e1878 = t_4;
                    let _e1880 = a_15;
                    let _e1883 = t_4;
                    local_30 = (_e1875 + (_e1876 * ((_e1877 * _e1878) + (((1f - _e1880) * 0.03f) * (1f - exp((-(_e1883) / 0.03f)))))));
                }
                let _e1892 = local_30;
                y1_ = _e1892;
                let _e1893 = b0_;
                let _e1894 = y1_;
                let _e1895 = y0_;
                m_7 = (_e1893 * (_e1894 / _e1895));
                let _e1900 = unnamed_6.B_X.mnHalo;
                edge = select(0.97f, 0.85f, (_e1900 > 0f));
                let _e1903 = S_3;
                let _e1904 = b0_;
                let _e1905 = S_3;
                let _e1907 = y1_;
                let _e1908 = ring_1;
                let _e1910 = y0_;
                let _e1911 = ring_1;
                let _e1916 = m_7;
                let _e1918 = y0_;
                let _e1921 = unnamed_6.B_X.mnLow;
                let _e1925 = unnamed_6.B_X.mnMid;
                let _e1928 = unnamed_6.B_X.mnLow;
                let _e1930 = gap;
                let _e1936 = edge;
                let _e1938 = edge;
                let _e1939 = d_2;
                let _e1943 = m_7;
                m_7 = (_e1943 + (((_e1903 + ((_e1904 - _e1905) * ((_e1907 - _e1908) / (_e1910 - _e1911)))) - _e1916) * ((1f - smoothstep(0f, 1f, ((_e1918 - _e1921) / max((_e1925 - _e1928), (0.35f * _e1930))))) * smoothstep((_e1936 - 0.11f), _e1938, _e1939))));
            }
            let _e1945 = d_2;
            let _e1947 = d_2;
            let _e1949 = shine;
            let _e1951 = shine;
            let _e1955 = unnamed_6.B_X.mnLow;
            let _e1956 = shine;
            let _e1961 = y0_;
            far = max(smoothstep(1f, 1.12f, _e1945), (smoothstep(0.82f, 0.9f, _e1947) * (1f - smoothstep((_e1949 + 0.05f), ((_e1951 + 0.08f) + (0.6f * max((_e1955 - _e1956), 0f))), _e1961))));
            let _e1966 = far;
            let _e1967 = (_e1966 > 0f);
            phi_9084_ = _e1967;
            if _e1967 {
                let _e1970 = unnamed_6.B_X.mnGG;
                phi_9084_ = (_e1970 > 0f);
            }
            let _e1973 = phi_9084_;
            if _e1973 {
                let _e1974 = b0_;
                param_544 = _e1974;
                let _e1975 = s2l_u0028_vf3_u003b((&param_544));
                l0_ = max(_e1975, vec3<f32>(0.00001f, 0.00001f, 0.00001f));
                let _e1977 = glow;
                let _e1978 = stay;
                g_4 = (_e1977 * (1f - _e1978));
                let _e1981 = g_4;
                let _e1982 = l0_;
                u_1 = (_e1981 / _e1982);
                let _e1984 = u_1;
                let _e1985 = u_1;
                u_1 = (_e1985 * _e1984);
                let _e1987 = l0_;
                let _e1988 = g_4;
                let _e1989 = u_1;
                let _e1990 = u_1;
                let _e1998 = l0_;
                let _e1999 = S_3;
                param_545 = _e1999;
                let _e2000 = s2l_u0028_vf3_u003b((&param_545));
                let _e2001 = d_2;
                v_8 = max((_e1987 - (_e1988 / sqrt(sqrt((vec3(1f) + (_e1989 * _e1990)))))), min(_e1998, (_e2000 * (0.95f * (1f - smoothstep(1.15f, 1.6f, _e2001))))));
                let _e2008 = m_7;
                let _e2009 = v_8;
                param_546 = _e2009;
                let _e2010 = l2s_u0028_vf3_u003b((&param_546));
                let _e2011 = far;
                m_7 = mix(_e2008, _e2010, vec3(_e2011));
            }
            let _e2016 = unnamed_6.B_X.mnGG;
            if (_e2016 > 0f) {
                let _e2020 = unnamed_6.B_X.mnZone;
                local_31 = (0.8f * _e2020);
            } else {
                let _e2024 = unnamed_6.B_X.mnZone;
                local_31 = min(1.08f, (0.8f * _e2024));
            }
            let _e2027 = local_31;
            let _e2030 = unnamed_6.B_X.mnZone;
            let _e2031 = d_2;
            let _e2036 = unnamed_2.B_P[50i];
            let _e2043 = unnamed_2.B_P[23i];
            let _e2046 = unnamed_2.B_P[25i];
            w_4 = (((1f - smoothstep(_e2027, _e2030, _e2031)) * (1f - clamp((_e2036 * 8f), 0f, 1f))) * (1f - clamp((_e2043 * _e2046), 0f, 1f)));
            let _e2051 = m_7;
            let _e2052 = b0_;
            let _e2054 = w_4;
            let _e2056 = c_20;
            c_20 = (_e2056 + ((_e2051 - _e2052) * _e2054));
            let _e2058 = w_4;
            let _e2061 = unnamed_6.B_X.mnDim;
            let _e2063 = t_4;
            lunaH = ((_e2058 * _e2061) * min(_e2063, 1f));
            let _e2066 = d_2;
            let _e2068 = y0_;
            let _e2069 = shine;
            let _e2073 = unnamed_6.B_X.mnLow;
            let _e2074 = shine;
            isSky = max(smoothstep(0.93f, 1.03f, _e2066), (1f - clamp(((_e2068 - _e2069) / max((_e2073 - _e2074), 0.02f)), 0f, 1f)));
        }
        let _e2083 = unnamed_6.B_X.mnAdd;
        let _e2085 = d_2;
        if ((_e2083 > 0f) && (_e2085 < 12f)) {
            let _e2088 = q_8;
            let _e2091 = unnamed_6.B_X.mnLitX;
            let _e2094 = unnamed_6.B_X.mnLitY;
            let _e2100 = unnamed_6.B_X.mnLitR;
            let _e2105 = unnamed_6.B_X.mnWide;
            x_7 = (max((length((_e2088 - vec2<f32>(_e2091, _e2094))) - _e2100), 0f) / _e2105);
            let _e2109 = unnamed_6.B_X.mnHR;
            let _e2112 = unnamed_6.B_X.mnHG;
            let _e2115 = unnamed_6.B_X.mnHB;
            let _e2119 = unnamed_6.B_X.mnAdd;
            let _e2120 = x_7;
            let _e2124 = x_7;
            let _e2130 = d_2;
            g_5 = (vec3<f32>(_e2109, _e2112, _e2115) * ((_e2119 * ((0.5f * exp((-1.6f * _e2120))) + (0.5f * exp((-0.45f * _e2124))))) * (1f - smoothstep(7f, 12f, _e2130))));
            let _e2135 = c_20;
            param_547 = clamp(_e2135, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e2137 = s2l_u0028_vf3_u003b((&param_547));
            l0_1 = _e2137;
            let _e2138 = l0_1;
            let _e2139 = g_5;
            let _e2140 = isSky;
            let _e2142 = l0_1;
            param_548 = (_e2138 + ((_e2139 * _e2140) * (vec3(1f) - _e2142)));
            let _e2147 = l2s_u0028_vf3_u003b((&param_548));
            let _e2148 = l0_1;
            param_549 = _e2148;
            let _e2149 = l2s_u0028_vf3_u003b((&param_549));
            let _e2151 = c_20;
            c_20 = (_e2151 + (_e2147 - _e2149));
            let _e2153 = back;
            param_550 = _e2153;
            let _e2154 = s2l_u0028_vf3_u003b((&param_550));
            l0_1 = _e2154;
            let _e2155 = l0_1;
            let _e2156 = g_5;
            let _e2157 = l0_1;
            param_551 = (_e2155 + (_e2156 * (vec3(1f) - _e2157)));
            let _e2162 = l2s_u0028_vf3_u003b((&param_551));
            let _e2163 = c_20;
            let _e2166 = d_2;
            let _e2168 = d_2;
            let _e2173 = c_20;
            c_20 = (_e2173 + (max((_e2162 - _e2163), vec3<f32>(0f, 0f, 0f)) * (smoothstep(0.8f, 0.92f, _e2166) * (1f - smoothstep(1.1f, 1.4f, _e2168)))));
        }
    }
    let _e2177 = unnamed_6.B_X.lutAmt;
    withLut = (_e2177 > 0f);
    let _e2181 = unnamed_2.B_P[17i];
    let _e2184 = unnamed_2.B_P[19i];
    let _e2188 = unnamed_2.B_P[29i];
    let _e2192 = unnamed_2.B_P[34i];
    let _e2197 = unnamed_2.B_P[26i];
    let _e2201 = unnamed_2.B_P[28i];
    let _e2206 = unnamed_2.B_P[20i];
    let _e2210 = unnamed_2.B_P[22i];
    let _e2215 = unnamed_2.B_P[23i];
    let _e2219 = unnamed_2.B_P[25i];
    riskX = (((((_e2181 * _e2184) + ((0.5f * _e2188) * _e2192)) + ((0.4f * _e2197) * _e2201)) + ((0.3f * _e2206) * _e2210)) + ((0.25f * _e2215) * _e2219));
    let _e2222 = c_20;
    param_552 = _e2222;
    let _e2223 = toLin22_u0028_vf3_u003b((&param_552));
    lin_1 = _e2223;
    let _e2226 = unnamed_2.B_P[0i];
    let _e2228 = lin_1;
    lin_1 = (_e2228 * exp2(_e2226));
    let _e2232 = unnamed_2.B_P[8i];
    let _e2236 = lin_1[0u];
    lin_1[0u] = (_e2236 * (1f + (_e2232 * 0.3f)));
    let _e2241 = unnamed_2.B_P[8i];
    let _e2245 = lin_1[2u];
    lin_1[2u] = (_e2245 * (1f - (_e2241 * 0.3f)));
    let _e2250 = unnamed_2.B_P[9i];
    let _e2254 = lin_1[1u];
    lin_1[1u] = (_e2254 * (1f - (_e2250 * 0.15f)));
    let _e2259 = unnamed_2.B_P[9i];
    let _e2263 = lin_1[0u];
    lin_1[0u] = (_e2263 * (1f + (_e2259 * 0.05f)));
    let _e2268 = unnamed_2.B_P[9i];
    let _e2272 = lin_1[2u];
    lin_1[2u] = (_e2272 * (1f + (_e2268 * 0.05f)));
    let _e2277 = unnamed_6.B_X.r1_;
    if (_e2277 > 0.5f) {
        let _e2279 = uv_10;
        let _e2280 = textureSampleLevel(T_maskT, sLin, _e2279, 0f);
        mk = _e2280;
        let _e2283 = unnamed_6.B_X.r1_;
        if (_e2283 > 1.5f) {
            let _e2285 = org;
            vv_1 = (_e2285 * 0.5f);
            let _e2287 = vv_1;
            let _e2289 = mk[2u];
            vv_1 = mix(_e2287, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e2289 * 0.75f), 0f, 0.75f)));
            let _e2294 = vv_1;
            let _e2296 = mk[0u];
            vv_1 = mix(_e2294, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e2296 * 0.9f), 0f, 0.9f)));
            let _e2301 = vv_1;
            let _e2303 = mk[1u];
            vv_1 = mix(_e2301, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e2303 * 0.9f), 0f, 0.9f)));
            let _e2308 = gid;
            let _e2311 = unnamed.TILE;
            let _e2315 = vv_1;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2308) - bitcast<vec2<i32>>(_e2311.xy)), vec4<f32>(_e2315.x, _e2315.y, _e2315.z, 1f));
            return;
        }
        let _e2321 = mk[1u];
        let _e2324 = lin_1;
        lin_1 = (_e2324 * exp2((-2.2f * _e2321)));
        let _e2326 = lin_1;
        lc2_ = clamp(_e2326, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2328 = lc2_;
        let _e2332 = mk[0u];
        let _e2339 = lc2_;
        let _e2341 = lin_1;
        lin_1 = (_e2341 + ((vec3(1f) - pow((vec3(1f) - _e2328), vec3((1f + (1.9f * _e2332))))) - _e2339));
    }
    let _e2343 = withLut;
    if !(_e2343) {
        let _e2347 = unnamed_2.B_P[17i];
        if (_e2347 > 0f) {
            let _e2349 = lin_1;
            param_553 = _e2349;
            let _e2350 = fuv_5;
            param_554 = _e2350;
            let _e2351 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_553), (&param_554));
            lin_1 = _e2351;
        }
        let _e2354 = unnamed_2.B_P[29i];
        if (_e2354 > 0f) {
            let _e2356 = fuv_5;
            param_555 = _e2356;
            let _e2357 = outSize_7;
            param_556 = _e2357;
            let _e2358 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_555), (&param_556));
            let _e2361 = unnamed_2.B_P[34i];
            let _e2363 = lin_1;
            lin_1 = (_e2363 + (_e2358 * _e2361));
        }
    }
    let _e2367 = unnamed_2.B_P[0i];
    let _e2370 = withLut;
    let _e2371 = riskX;
    risk = clamp(((0.35f * max(_e2367, 0f)) + select(_e2371, 0f, _e2370)), 0f, 1f);
    let _e2375 = risk;
    if (_e2375 > 0f) {
        let _e2377 = risk;
        let _e2380 = lin_1;
        param_557 = _e2380;
        param_558 = (1f - (0.45f * _e2377));
        let _e2381 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_557), (&param_558));
        lin_1 = _e2381;
    }
    let _e2382 = lin_1;
    param_559 = _e2382;
    let _e2383 = toSrgb22_u0028_vf3_u003b((&param_559));
    c_20 = _e2383;
    let _e2386 = unnamed_2.B_P[4i];
    wp = (1f - (_e2386 * 0.2f));
    let _e2391 = unnamed_2.B_P[5i];
    bp = (-(_e2391) * 0.1f);
    let _e2394 = c_20;
    let _e2395 = bp;
    let _e2398 = wp;
    let _e2399 = bp;
    c_20 = ((_e2394 - vec3(_e2395)) / vec3((_e2398 - _e2399)));
    let _e2403 = c_20;
    l_8 = dot(_e2403, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2405 = l_8;
    sm_1 = pow(clamp((1f - _e2405), 0f, 1f), 2f);
    let _e2409 = l_8;
    hm = pow(clamp(_e2409, 0f, 1f), 2f);
    let _e2414 = unnamed_2.B_P[3i];
    let _e2416 = sm_1;
    let _e2418 = c_20;
    c_20 = (_e2418 + vec3(((_e2414 * 0.3f) * _e2416)));
    let _e2423 = unnamed_2.B_P[2i];
    let _e2425 = hm;
    let _e2427 = c_20;
    c_20 = (_e2427 + vec3(((_e2423 * 0.3f) * _e2425)));
    let _e2430 = c_20;
    c_20 = max(_e2430, vec3<f32>(0f, 0f, 0f));
    let _e2434 = unnamed_6.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2434, 0.25f, 0.7f), 0.6f);
    let _e2437 = c_20;
    cc_2 = clamp(_e2437, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2439 = cc_2;
    let _e2441 = pv;
    let _e2444 = cc_2;
    let _e2445 = pv;
    let _e2449 = pv;
    let _e2455 = pv;
    let _e2457 = cc_2;
    param_560 = _e2457;
    param_561 = vec3(_e2455);
    let _e2458 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_560), (&param_561));
    param_562 = vec3<f32>(0f, 0f, 0f);
    param_563 = vec3<f32>(1f, 1f, 1f);
    param_564 = _e2458;
    let _e2459 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_562), (&param_563), (&param_564));
    tt_5 = mix(((_e2439 * 0.5f) / vec3(_e2441)), (vec3(0.5f) + (((_e2444 - vec3(_e2445)) * 0.5f) / vec3((1f - _e2449)))), _e2459);
    let _e2461 = tt_5;
    let _e2462 = tt_5;
    let _e2464 = tt_5;
    ss = ((_e2461 * _e2462) * (vec3(3f) - (_e2464 * 2f)));
    let _e2469 = ss;
    let _e2471 = pv;
    let _e2473 = pv;
    let _e2474 = ss;
    let _e2478 = pv;
    let _e2483 = ss;
    param_565 = _e2483;
    param_566 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2484 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_565), (&param_566));
    param_567 = vec3<f32>(0f, 0f, 0f);
    param_568 = vec3<f32>(1f, 1f, 1f);
    param_569 = _e2484;
    let _e2485 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_567), (&param_568), (&param_569));
    sc_4 = mix(((_e2469 * 2f) * _e2471), (vec3(_e2473) + (((_e2474 - vec3(0.5f)) * 2f) * (1f - _e2478))), _e2485);
    let _e2487 = c_20;
    let _e2488 = sc_4;
    let _e2491 = unnamed_2.B_P[1i];
    c_20 = mix(_e2487, _e2488, vec3(clamp(_e2491, 0f, 1f)));
    let _e2497 = unnamed_2.B_P[1i];
    if (_e2497 < 0f) {
        let _e2499 = c_20;
        let _e2500 = pv;
        let _e2504 = pv;
        let _e2505 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2499 - vec3(_e2500))) / vec3(max(_e2504, (1f - _e2505)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2513 = c_20;
        let _e2514 = pv;
        let _e2518 = unnamed_2.B_P[1i];
        let _e2521 = w_5;
        c_20 = mix(_e2513, vec3(_e2514), (_e2521 * (-(_e2518) * 0.5f)));
    }
    let _e2526 = unnamed_2.B_P[15i];
    if (_e2526 > 0f) {
        let _e2530 = unnamed_2.B_P[15i];
        kn = (1f - (0.5f * pow(_e2530, 0.7f)));
        let _e2534 = c_20;
        let _e2535 = kn;
        over = max((_e2534 - vec3(_e2535)), vec3<f32>(0f, 0f, 0f));
        let _e2539 = c_20;
        let _e2540 = over;
        let _e2542 = kn;
        let _e2544 = over;
        let _e2545 = kn;
        c_20 = ((_e2539 - _e2540) + (tanh((_e2544 / vec3((1f - _e2545)))) * (1f - _e2542)));
    }
    let _e2552 = withLut;
    if !(_e2552) {
        let _e2556 = unnamed_2.B_P[14i];
        if (_e2556 > 0f) {
            let _e2558 = c_20;
            param_570 = _e2558;
            let _e2561 = unnamed_6.B_X.imgBlack;
            param_571 = _e2561;
            let _e2562 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_570), (&param_571));
            c_20 = _e2562;
        }
    }
    let _e2563 = c_20;
    g0_ = dot(_e2563, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2566 = c_20[0u];
    let _e2568 = c_20[1u];
    let _e2570 = c_20[2u];
    let _e2574 = c_20[0u];
    let _e2576 = c_20[1u];
    let _e2578 = c_20[2u];
    satM = (max(_e2566, max(_e2568, _e2570)) - min(_e2574, min(_e2576, _e2578)));
    let _e2584 = unnamed_2.B_P[10i];
    let _e2588 = unnamed_2.B_P[11i];
    let _e2589 = satM;
    k_10 = ((1f + _e2584) * (1f + (_e2588 * (1f - clamp((_e2589 * 1.5f), 0f, 1f)))));
    let _e2596 = k_10;
    dk_2 = (_e2596 - 1f);
    let _e2598 = dk_2;
    if (_e2598 > 0f) {
        let _e2600 = g0_;
        let _e2604 = g0_;
        let _e2609 = dk_2;
        dk_2 = (_e2609 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2600))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2604)))));
    }
    let _e2611 = dk_2;
    k_10 = (1f + _e2611);
    let _e2613 = g0_;
    let _e2615 = c_20;
    let _e2616 = k_10;
    c_20 = max(mix(vec3(_e2613), _e2615, vec3(_e2616)), vec3<f32>(0f, 0f, 0f));
    let _e2620 = withLut;
    if !(_e2620) {
        let _e2624 = unnamed_2.B_P[17i];
        if (_e2624 > 0f) {
            let _e2626 = c_20;
            param_572 = _e2626;
            let _e2627 = flashBurn_u0028_vf3_u003b((&param_572));
            c_20 = _e2627;
        }
    }
    let _e2628 = c_20;
    param_573 = _e2628;
    let _e2629 = uv_10;
    param_574 = _e2629;
    let _e2632 = unnamed_6.B_X.skinGain;
    param_575 = _e2632;
    let _e2633 = size_3;
    param_576 = _e2633;
    let _e2636 = unnamed_6.B_X.blurScale;
    param_577 = _e2636;
    let _e2639 = unnamed_6.B_X.r2_;
    param_578 = _e2639;
    param_579 = 0f;
    let _e2640 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_573), (&param_574), (&param_575), (&param_576), (&param_577), (&param_578), (&param_579));
    c_20 = _e2640;
    let _e2643 = unnamed_6.B_X.hslAny;
    if (_e2643 > 0.5f) {
        let _e2645 = c_20;
        param_580 = clamp(_e2645, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2647 = rgb2hsv_u0028_vf3_u003b((&param_580));
        hsv = _e2647;
        let _e2649 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2649);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2652 = hsv[0u];
        param_581 = _e2652;
        param_582 = 0f;
        let _e2655 = unnamed_2.B_P[90i];
        param_583 = _e2655;
        let _e2658 = unnamed_2.B_P[98i];
        param_584 = _e2658;
        let _e2661 = unnamed_2.B_P[106i];
        param_585 = _e2661;
        let _e2662 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_581), (&param_582), (&param_583), (&param_584), (&param_585));
        let _e2663 = d_3;
        d_3 = (_e2663 + _e2662);
        let _e2666 = hsv[0u];
        param_586 = _e2666;
        param_587 = 30f;
        let _e2669 = unnamed_2.B_P[91i];
        param_588 = _e2669;
        let _e2672 = unnamed_2.B_P[99i];
        param_589 = _e2672;
        let _e2675 = unnamed_2.B_P[107i];
        param_590 = _e2675;
        let _e2676 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_586), (&param_587), (&param_588), (&param_589), (&param_590));
        let _e2677 = d_3;
        d_3 = (_e2677 + _e2676);
        let _e2680 = hsv[0u];
        param_591 = _e2680;
        param_592 = 60f;
        let _e2683 = unnamed_2.B_P[92i];
        param_593 = _e2683;
        let _e2686 = unnamed_2.B_P[100i];
        param_594 = _e2686;
        let _e2689 = unnamed_2.B_P[108i];
        param_595 = _e2689;
        let _e2690 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_591), (&param_592), (&param_593), (&param_594), (&param_595));
        let _e2691 = d_3;
        d_3 = (_e2691 + _e2690);
        let _e2694 = hsv[0u];
        param_596 = _e2694;
        param_597 = 120f;
        let _e2697 = unnamed_2.B_P[93i];
        param_598 = _e2697;
        let _e2700 = unnamed_2.B_P[101i];
        param_599 = _e2700;
        let _e2703 = unnamed_2.B_P[109i];
        param_600 = _e2703;
        let _e2704 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_596), (&param_597), (&param_598), (&param_599), (&param_600));
        let _e2705 = d_3;
        d_3 = (_e2705 + _e2704);
        let _e2708 = hsv[0u];
        param_601 = _e2708;
        param_602 = 180f;
        let _e2711 = unnamed_2.B_P[94i];
        param_603 = _e2711;
        let _e2714 = unnamed_2.B_P[102i];
        param_604 = _e2714;
        let _e2717 = unnamed_2.B_P[110i];
        param_605 = _e2717;
        let _e2718 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_601), (&param_602), (&param_603), (&param_604), (&param_605));
        let _e2719 = d_3;
        d_3 = (_e2719 + _e2718);
        let _e2722 = hsv[0u];
        param_606 = _e2722;
        param_607 = 240f;
        let _e2725 = unnamed_2.B_P[95i];
        param_608 = _e2725;
        let _e2728 = unnamed_2.B_P[103i];
        param_609 = _e2728;
        let _e2731 = unnamed_2.B_P[111i];
        param_610 = _e2731;
        let _e2732 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_606), (&param_607), (&param_608), (&param_609), (&param_610));
        let _e2733 = d_3;
        d_3 = (_e2733 + _e2732);
        let _e2736 = hsv[0u];
        param_611 = _e2736;
        param_612 = 280f;
        let _e2739 = unnamed_2.B_P[96i];
        param_613 = _e2739;
        let _e2742 = unnamed_2.B_P[104i];
        param_614 = _e2742;
        let _e2745 = unnamed_2.B_P[112i];
        param_615 = _e2745;
        let _e2746 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_611), (&param_612), (&param_613), (&param_614), (&param_615));
        let _e2747 = d_3;
        d_3 = (_e2747 + _e2746);
        let _e2750 = hsv[0u];
        param_616 = _e2750;
        param_617 = 320f;
        let _e2753 = unnamed_2.B_P[97i];
        param_618 = _e2753;
        let _e2756 = unnamed_2.B_P[105i];
        param_619 = _e2756;
        let _e2759 = unnamed_2.B_P[113i];
        param_620 = _e2759;
        let _e2760 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_616), (&param_617), (&param_618), (&param_619), (&param_620));
        let _e2761 = d_3;
        d_3 = (_e2761 + _e2760);
        let _e2764 = hsv[0u];
        let _e2766 = d_3[0u];
        let _e2767 = sw_2;
        hsv[0u] = fract((_e2764 + (((_e2766 * _e2767) * 30f) / 360f)));
        let _e2775 = hsv[1u];
        let _e2777 = d_3[1u];
        let _e2778 = sw_2;
        hsv[1u] = clamp((_e2775 * (1f + (_e2777 * _e2778))), 0f, 1f);
        let _e2785 = hsv[2u];
        let _e2787 = d_3[2u];
        let _e2788 = sw_2;
        hsv[2u] = clamp((_e2785 * (1f + ((_e2787 * _e2788) * 0.5f))), 0f, 1f);
        let _e2795 = hsv;
        param_621 = _e2795;
        let _e2796 = hsv2rgb_u0028_vf3_u003b((&param_621));
        c_20 = _e2796;
    }
    let _e2797 = withLut;
    if _e2797 {
        let _e2798 = c_20;
        q_9 = ((clamp(_e2798, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2803 = q_9;
        let _e2804 = textureSampleLevel(T_lut, sLin, _e2803, 0f);
        lc_1 = _e2804.xyz;
        let _e2806 = c_20;
        let _e2807 = lc_1;
        let _e2808 = c_20;
        let _e2812 = unnamed_6.B_X.lutAmt;
        o_3 = (_e2806 + ((_e2807 - _e2808) * _e2812));
        let _e2817 = unnamed_6.B_X.lutAmt;
        if (_e2817 > 1f) {
            let _e2819 = o_3;
            yo = dot(_e2819, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2821 = c_20;
            let _e2822 = c_20;
            cc_3 = (_e2821 - vec3(dot(_e2822, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2826 = o_3;
            let _e2827 = yo;
            co = (_e2826 - vec3(_e2827));
            let _e2830 = cc_3;
            n_3 = length(_e2830);
            let _e2832 = n_3;
            if (_e2832 > 0.00001f) {
                let _e2834 = cc_3;
                let _e2835 = n_3;
                u_2 = (_e2834 / vec3(_e2835));
                let _e2838 = lc_1;
                let _e2839 = lc_1;
                let _e2843 = u_2;
                pf = min(dot((_e2838 - vec3(dot(_e2839, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2843), 0f);
                let _e2846 = co;
                let _e2847 = u_2;
                po = dot(_e2846, _e2847);
                let _e2849 = po;
                let _e2850 = pf;
                if (_e2849 < _e2850) {
                    let _e2852 = pf;
                    let _e2853 = po;
                    let _e2855 = u_2;
                    let _e2857 = co;
                    co = (_e2857 + (_e2855 * (_e2852 - _e2853)));
                }
            }
            let _e2859 = yo;
            let _e2860 = co;
            o_3 = (vec3(_e2859) + _e2860);
        }
        let _e2863 = o_3;
        c_20 = clamp(_e2863, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2865 = riskX;
        if (_e2865 > 0f) {
            let _e2867 = c_20;
            param_622 = _e2867;
            let _e2868 = toLin22_u0028_vf3_u003b((&param_622));
            l2_ = _e2868;
            let _e2871 = unnamed_2.B_P[17i];
            if (_e2871 > 0f) {
                let _e2873 = l2_;
                param_623 = _e2873;
                let _e2874 = fuv_5;
                param_624 = _e2874;
                let _e2875 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_623), (&param_624));
                l2_ = _e2875;
            }
            let _e2878 = unnamed_2.B_P[29i];
            if (_e2878 > 0f) {
                let _e2880 = fuv_5;
                param_625 = _e2880;
                let _e2881 = outSize_7;
                param_626 = _e2881;
                let _e2882 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_625), (&param_626));
                let _e2885 = unnamed_2.B_P[34i];
                let _e2887 = l2_;
                l2_ = (_e2887 + (_e2882 * _e2885));
            }
            let _e2889 = riskX;
            let _e2893 = l2_;
            param_627 = _e2893;
            param_628 = (1f - (0.45f * min(_e2889, 1f)));
            let _e2894 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_627), (&param_628));
            param_629 = _e2894;
            let _e2895 = toSrgb22_u0028_vf3_u003b((&param_629));
            c_20 = _e2895;
        }
        let _e2898 = unnamed_2.B_P[14i];
        if (_e2898 > 0f) {
            let _e2900 = c_20;
            param_630 = _e2900;
            let _e2903 = unnamed_6.B_X.imgBlack;
            param_631 = _e2903;
            let _e2904 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_630), (&param_631));
            c_20 = _e2904;
        }
        let _e2907 = unnamed_2.B_P[17i];
        if (_e2907 > 0f) {
            let _e2909 = c_20;
            param_632 = _e2909;
            let _e2910 = flashBurn_u0028_vf3_u003b((&param_632));
            c_20 = _e2910;
        }
    }
    let _e2913 = unnamed_2.B_P[75i];
    let _e2914 = (_e2913 > 0f);
    phi_10178_ = _e2914;
    if !(_e2914) {
        let _e2918 = unnamed_2.B_P[77i];
        phi_10178_ = (_e2918 > 0f);
    }
    let _e2921 = phi_10178_;
    phi_10185_ = _e2921;
    if !(_e2921) {
        let _e2925 = unnamed_2.B_P[79i];
        phi_10185_ = (_e2925 > 0f);
    }
    let _e2928 = phi_10185_;
    if _e2928 {
        let _e2929 = c_20;
        c_20 = max(_e2929, vec3<f32>(0f, 0f, 0f));
        let _e2931 = c_20;
        lq = dot(clamp(_e2931, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2934 = lq;
        shM = pow(clamp((1f - _e2934), 0f, 1f), 1.4f);
        let _e2938 = lq;
        hiM = pow(clamp(_e2938, 0f, 1f), 1.4f);
        let _e2941 = lq;
        mdM = (1f - abs(((2f * _e2941) - 1f)));
        let _e2946 = mdM;
        let _e2947 = mdM;
        let _e2949 = mdM;
        mdM = ((_e2946 * _e2947) * (3f - (2f * _e2949)));
        let _e2955 = unnamed_2.B_P[74i];
        param_633 = (_e2955 / 360f);
        let _e2957 = hue2rgb_u0028_f1_u003b((&param_633));
        sc3_ = _e2957;
        let _e2960 = unnamed_2.B_P[76i];
        param_634 = (_e2960 / 360f);
        let _e2962 = hue2rgb_u0028_f1_u003b((&param_634));
        hc3_ = _e2962;
        let _e2965 = unnamed_2.B_P[78i];
        param_635 = (_e2965 / 360f);
        let _e2967 = hue2rgb_u0028_f1_u003b((&param_635));
        mc3_ = _e2967;
        let _e2968 = c_20;
        let _e2969 = sc3_;
        let _e2974 = unnamed_2.B_P[75i];
        let _e2976 = shM;
        let _e2983 = hc3_;
        let _e2988 = unnamed_2.B_P[77i];
        let _e2990 = hiM;
        let _e2997 = mc3_;
        let _e3002 = unnamed_2.B_P[79i];
        let _e3004 = mdM;
        ct = (((_e2968 * (vec3(1f) + ((_e2969 - vec3(1f)) * min(((_e2974 * 0.9f) * _e2976), 1f)))) * (vec3(1f) + ((_e2983 - vec3(1f)) * min(((_e2988 * 0.4f) * _e2990), 1f)))) * (vec3(1f) + ((_e2997 - vec3(1f)) * min(((_e3002 * 0.7f) * _e3004), 1f))));
        let _e3011 = ct;
        let _e3012 = c_20;
        let _e3014 = ct;
        c_20 = (_e3011 * min((dot(_e3012, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e3014, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e3022 = unnamed_6.B_X.capOn;
    if (_e3022 > 0.5f) {
        let _e3024 = org;
        lo_1 = dot(_e3024, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3026 = c_20;
        lc_2 = dot(_e3026, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3028 = c_20;
        let _e3029 = lc_2;
        cn3_ = (_e3028 - vec3(_e3029));
        let _e3032 = org;
        let _e3033 = lo_1;
        co_1 = length((_e3032 - vec3(_e3033)));
        let _e3037 = cn3_;
        cn = length(_e3037);
        let _e3039 = cn;
        if (_e3039 > 0.0001f) {
            let _e3041 = lc_2;
            lq_1 = clamp(_e3041, 0f, 1f);
            let _e3043 = lq_1;
            let _e3046 = lq_1;
            let _e3052 = unnamed_6.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e3043)) * clamp((_e3046 / 0.4f), 0.2f, 1f)) * _e3052);
            let _e3054 = co_1;
            let _e3057 = unnamed_6.B_X.capY;
            let _e3059 = budget;
            allow = ((_e3054 * _e3057) + _e3059);
            let _e3061 = cn;
            let _e3062 = allow;
            xq = (_e3061 / _e3062);
            let _e3064 = xq;
            if (_e3064 < 0.7f) {
                let _e3066 = xq;
                local_32 = _e3066;
            } else {
                let _e3067 = xq;
                local_32 = (0.7f + (0.3f * tanh(((_e3067 - 0.7f) / 0.3f))));
            }
            let _e3073 = local_32;
            yq = _e3073;
            let _e3074 = lc_2;
            let _e3075 = cn3_;
            let _e3076 = yq;
            let _e3077 = allow;
            let _e3079 = cn;
            c_20 = (vec3(_e3074) + (_e3075 * ((_e3076 * _e3077) / _e3079)));
        }
    }
    let _e3086 = unnamed_6.B_X.curveOn;
    if (_e3086 > 0.5f) {
        let _e3088 = c_20;
        q_10 = clamp(_e3088, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3091 = q_10[0u];
        param_636 = _e3091;
        let _e3092 = tbl_u0028_f1_u003b((&param_636));
        param_637 = 256i;
        let _e3094 = q_10[1u];
        param_638 = _e3094;
        let _e3095 = tbl_1_u0028_i1_u003b_f1_u003b((&param_637), (&param_638));
        param_639 = 512i;
        let _e3097 = q_10[2u];
        param_640 = _e3097;
        let _e3098 = tbl_1_u0028_i1_u003b_f1_u003b((&param_639), (&param_640));
        c_20 = vec3<f32>(_e3092, _e3095, _e3098);
    }
    let _e3100 = fuv_5;
    r_7 = (length((_e3100 - vec2(0.5f))) * 1.4142f);
    let _e3107 = unnamed_2.B_P[16i];
    let _e3109 = r_7;
    let _e3113 = c_20;
    c_20 = (_e3113 * (1f + ((_e3107 * 0.8f) * smoothstep(0.25f, 1f, _e3109))));
    let _e3117 = unnamed_2.B_P[35i];
    if (_e3117 > 0f) {
        let _e3120 = fuv_5[0u];
        let _e3122 = fuv_5[1u];
        let _e3125 = outSize_7;
        let _e3128 = outSize_7[0u];
        let _e3130 = outSize_7[1u];
        dq = ((vec2<f32>(_e3120, (1f - _e3122)) * _e3125) / vec2(max(_e3128, _e3130)));
        let _e3134 = dq;
        let _e3137 = unnamed_6.B_X.dustLod;
        let _e3138 = textureSampleLevel(T_dustT, sDust, _e3134, _e3137);
        D_2 = _e3138;
        let _e3141 = unnamed_2.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e3141);
        let _e3145 = unnamed_2.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e3145);
        let _e3148 = D_2[0u];
        let _e3149 = w1_3;
        let _e3152 = D_2[1u];
        let _e3153 = w2_1;
        lt_1 = clamp(((_e3148 * _e3149) + (_e3152 * _e3153)), 0f, 1f);
        let _e3158 = D_2[2u];
        let _e3159 = w1_3;
        let _e3162 = D_2[3u];
        let _e3163 = w2_1;
        dkk = clamp(((_e3158 * _e3159) + (_e3162 * _e3163)), 0f, 1f);
        let _e3167 = c_20;
        let _e3168 = lt_1;
        let _e3171 = unnamed_2.B_P[35i];
        let _e3177 = unnamed_2.B_P[36i];
        c_20 = mix(_e3167, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e3168 * (0.3f + (0.55f * _e3171))) * _e3177)));
        let _e3181 = dkk;
        let _e3184 = unnamed_2.B_P[35i];
        let _e3190 = unnamed_2.B_P[36i];
        let _e3193 = c_20;
        c_20 = (_e3193 * (1f - ((_e3181 * (0.3f + (0.45f * _e3184))) * _e3190)));
    }
    let _e3197 = unnamed_6.B_X.r4_;
    if (_e3197 > 0.5f) {
        let _e3199 = org;
        let _e3200 = org;
        co_2 = (_e3199 - vec3(dot(_e3200, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3204 = c_20;
        cf_1 = clamp(_e3204, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3206 = cf_1;
        let _e3208 = cf_1;
        cf_1 = (_e3208 - vec3(dot(_e3206, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3211 = cf_1;
        let _e3212 = co_2;
        let _e3214 = co_2;
        let _e3215 = co_2;
        keep = clamp((dot(_e3211, _e3212) / max(dot(_e3214, _e3215), 0.0001f)), 0f, 1f);
        let _e3220 = keep;
        let _e3223 = unnamed_6.B_X.r0_;
        let _e3229 = unnamed_2.B_P[23i];
        let _e3232 = unnamed_2.B_P[25i];
        let _e3237 = wide;
        wide = (_e3237 * ((_e3220 * select(1f, 0f, (_e3223 > 0.5f))) * (1f - clamp((_e3229 * _e3232), 0f, 1f))));
    }
    let _e3241 = unnamed_2.B_P[40i];
    if (_e3241 > 0f) {
        let _e3243 = c_20;
        cg = clamp(_e3243, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3245 = cg;
        lum_1 = dot(_e3245, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3247 = dU;
        let _e3248 = outSize_7;
        let _e3253 = unnamed_6.B_X.grainScale;
        posFull = ((_e3247 + (_e3248 * 0.5f)) * _e3253);
        let _e3255 = posFull;
        param_641 = (_e3255 / vec2(1024f));
        let _e3260 = unnamed_6.B_X.grainLod;
        param_642 = _e3260;
        let _e3261 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_641), (&param_642));
        gt = _e3261;
        let _e3263 = gt[0u];
        g3_ = vec3(_e3263);
        let _e3267 = unnamed_2.B_P[43i];
        if (_e3267 > 0f) {
            let _e3271 = unnamed_2.B_P[43i];
            let _e3275 = gt[0u];
            let _e3280 = unnamed_2.B_P[43i];
            let _e3282 = gt;
            g3_ = ((vec3(_e3275) * sqrt((1f - _e3271))) + (_e3282.yzw * sqrt(_e3280)));
        }
        let _e3286 = lum_1;
        param_643 = _e3286;
        let _e3287 = grainCurve_u0028_f1_u003b((&param_643));
        let _e3290 = cg[0u];
        param_644 = _e3290;
        let _e3291 = grainCurve_u0028_f1_u003b((&param_644));
        let _e3293 = cg[1u];
        param_645 = _e3293;
        let _e3294 = grainCurve_u0028_f1_u003b((&param_645));
        let _e3296 = cg[2u];
        param_646 = _e3296;
        let _e3297 = grainCurve_u0028_f1_u003b((&param_646));
        curve = mix(vec3(_e3287), vec3<f32>(_e3291, _e3294, _e3297), vec3(0.85f));
        let _e3303 = unnamed_6.B_X.refLong;
        ampL = clamp(pow((_e3303 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e3307 = g3_;
        let _e3308 = curve;
        let _e3312 = unnamed_2.B_P[40i];
        let _e3314 = ampL;
        let _e3318 = unnamed_6.B_X.grainGain;
        let _e3320 = lum_1;
        param_647 = _e3320;
        let _e3323 = unnamed_2.B_P[47i];
        param_648 = _e3323;
        let _e3326 = unnamed_2.B_P[48i];
        param_649 = _e3326;
        let _e3329 = unnamed_2.B_P[49i];
        param_650 = _e3329;
        let _e3330 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_647), (&param_648), (&param_649), (&param_650));
        let _e3333 = c_20;
        c_20 = (_e3333 + ((_e3307 * _e3308) * ((((_e3312 * 0.117f) * _e3314) * _e3318) * _e3330)));
    }
    let _e3337 = unnamed_2.B_P[71i];
    if (_e3337 > 0f) {
        let _e3339 = c_20;
        cg_1 = clamp(_e3339, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3341 = cg_1;
        lum_2 = dot(_e3341, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3343 = dU;
        let _e3344 = outSize_7;
        let _e3349 = unnamed_6.B_X.grainScale;
        posFull_1 = ((_e3343 + (_e3344 * 0.5f)) * _e3349);
        let _e3351 = posFull_1;
        param_651 = (_e3351 / vec2(1024f));
        let _e3356 = unnamed_6.B_X.dzGrainLod;
        param_652 = _e3356;
        let _e3357 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_651), (&param_652));
        gt_1 = _e3357;
        let _e3360 = unnamed_2.B_P[73i];
        if (_e3360 < 0.5f) {
            local_33 = 2f;
        } else {
            let _e3364 = unnamed_2.B_P[73i];
            local_33 = floor((_e3364 + 0.5f));
        }
        let _e3367 = local_33;
        gmode = _e3367;
        let _e3368 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3368 > 3.5f));
        let _e3371 = gmode;
        if (_e3371 < 1.5f) {
            local_34 = 0.8f;
        } else {
            let _e3373 = gmode;
            let _e3375 = gmode;
            local_34 = select(1f, 1.6f, ((_e3373 > 2.5f) && (_e3375 < 3.5f)));
        }
        let _e3379 = local_34;
        amul = _e3379;
        let _e3380 = colAmt;
        let _e3384 = gt_1[0u];
        let _e3387 = colAmt;
        let _e3389 = gt_1;
        g3_1 = ((vec3(_e3384) * sqrt((1f - _e3380))) + (_e3389.yzw * sqrt(_e3387)));
        let _e3393 = lum_2;
        let _e3397 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3393))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3397))));
        let _e3402 = g3_1;
        let _e3405 = unnamed_2.B_P[71i];
        let _e3407 = amul;
        let _e3411 = unnamed_6.B_X.dzGrainGain;
        let _e3413 = tw_3;
        let _e3416 = c_20;
        c_20 = (_e3416 + (_e3402 * ((((_e3405 * 0.085f) * _e3407) * _e3411) * _e3413)));
    }
    let _e3418 = c_20;
    res = clamp(_e3418, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3420 = frL;
    frC = clamp(_e3420.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3423 = wide;
    let _e3424 = res;
    res = (_e3424 + _e3423);
    let _e3427 = fg.on;
    if _e3427 {
        let _e3428 = res;
        let _e3429 = frC;
        let _e3431 = frL[3u];
        res = mix(_e3428, _e3429, vec3(_e3431));
    }
    let _e3434 = gid;
    let _e3437 = unnamed.TILE;
    let _e3441 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3434) - bitcast<vec2<i32>>(_e3437.xy)), vec4<f32>(_e3441.x, _e3441.y, _e3441.z, 1f));
    return;
}

fn s2lx_u0028_vf3_u003b(c_21: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_653: vec3<f32>;

    let _e497 = (*c_21);
    let _e499 = (*c_21);
    param_653 = abs(_e499);
    let _e501 = s2l_u0028_vf3_u003b((&param_653));
    return (sign(_e497) * _e501);
}

fn srgb2p3_u0028_vf3_u003b(c_22: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_9: vec3<f32>;
    var param_654: vec3<f32>;
    var p_12: vec3<f32>;
    var param_655: f32;
    var param_656: f32;
    var param_657: f32;

    let _e502 = (*c_22);
    param_654 = _e502;
    let _e503 = s2lx_u0028_vf3_u003b((&param_654));
    l_9 = _e503;
    let _e504 = l_9;
    let _e506 = l_9;
    let _e508 = l_9;
    p_12 = vec3<f32>(dot(_e504, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e506, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e508, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e512 = p_12[0u];
    param_655 = clamp(_e512, 0f, 1f);
    let _e514 = l2s1_u0028_f1_u003b((&param_655));
    let _e516 = p_12[1u];
    param_656 = clamp(_e516, 0f, 1f);
    let _e518 = l2s1_u0028_f1_u003b((&param_656));
    let _e520 = p_12[2u];
    param_657 = clamp(_e520, 0f, 1f);
    let _e522 = l2s1_u0028_f1_u003b((&param_657));
    return vec3<f32>(_e514, _e518, _e522);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
