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
    TX: array<f32, 21>,
    TY: array<f32, 21>,
    GX: array<f32, 12>,
    GY: array<f32, 12>,
    PCN: array<f32, 21>,
    GN: array<f32, 33>,
}

struct BB4_ {
    B_HB: array<f32>,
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
@group(1) @binding(4)
var<storage> unnamed_6: BB4_;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(1)
var<storage> unnamed_7: BB1_;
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

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e495 = (*a);
    let _e496 = (*b);
    let _e497 = (*c);
    return select(_e495, _e496, _e497);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e494 = (*a_1);
    let _e495 = (*b_1);
    return (_e494 <= _e495);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e500 = (*c_1);
    lo = (_e500 / vec3(12.92f));
    let _e503 = (*c_1);
    hi = pow(((max(_e503, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e510 = (*c_1);
    param = _e510;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e511 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e512 = hi;
    param_2 = _e512;
    let _e513 = lo;
    param_3 = _e513;
    param_4 = _e511;
    let _e514 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e514;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e494 = (*c_2);
    let _e496 = (*c_2);
    param_5 = abs(_e496);
    let _e498 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e494) * _e498);
}

fn gsh_u0028_f1_u003b(e: ptr<function, f32>) -> f32 {
    var i: i32;

    i = 1i;
    loop {
        let _e494 = i;
        if (_e494 < 12i) {
            let _e496 = (*e);
            let _e497 = i;
            let _e500 = unnamed_5.GX[_e497];
            if (_e496 <= _e500) {
                let _e502 = i;
                let _e506 = unnamed_5.GY[(_e502 - 1i)];
                let _e507 = i;
                let _e510 = unnamed_5.GY[_e507];
                let _e511 = i;
                let _e515 = unnamed_5.GY[(_e511 - 1i)];
                let _e517 = (*e);
                let _e518 = i;
                let _e522 = unnamed_5.GX[(_e518 - 1i)];
                let _e525 = i;
                let _e528 = unnamed_5.GX[_e525];
                let _e529 = i;
                let _e533 = unnamed_5.GX[(_e529 - 1i)];
                return (_e506 + (((_e510 - _e515) * (_e517 - _e522)) / (_e528 - _e533)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e537 = i;
            i = (_e537 + 1i);
        }
    }
    let _e541 = unnamed_5.GY[11i];
    return _e541;
}

fn tcv_u0028_f1_u003b(e_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i_1: i32;

    let _e495 = (*e_1);
    x = (_e495 * 255f);
    i_1 = 1i;
    loop {
        let _e497 = i_1;
        if (_e497 < 21i) {
            let _e499 = x;
            let _e500 = i_1;
            let _e503 = unnamed_5.TX[_e500];
            if (_e499 <= _e503) {
                let _e505 = i_1;
                let _e509 = unnamed_5.TY[(_e505 - 1i)];
                let _e510 = i_1;
                let _e513 = unnamed_5.TY[_e510];
                let _e514 = i_1;
                let _e518 = unnamed_5.TY[(_e514 - 1i)];
                let _e520 = x;
                let _e521 = i_1;
                let _e525 = unnamed_5.TX[(_e521 - 1i)];
                let _e528 = i_1;
                let _e531 = unnamed_5.TX[_e528];
                let _e532 = i_1;
                let _e536 = unnamed_5.TX[(_e532 - 1i)];
                return ((_e509 + (((_e513 - _e518) * (_e520 - _e525)) / (_e531 - _e536))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e541 = i_1;
            i_1 = (_e541 + 1i);
        }
    }
    let _e545 = unnamed_5.TY[20i];
    return (_e545 / 255f);
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e494 = (*v);
    if (_e494 <= 0.0031308f) {
        let _e496 = (*v);
        local = (_e496 * 12.92f);
    } else {
        let _e498 = (*v);
        local = ((1.055f * pow(_e498, 0.41666666f)) - 0.055f);
    }
    let _e502 = local;
    return _e502;
}

fn pcurve_2_u0028_f1_u003b(e_2: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_2: i32;

    let _e495 = (*e_2);
    x_1 = (_e495 * 255f);
    i_2 = 1i;
    loop {
        let _e497 = i_2;
        if (_e497 < 21i) {
            let _e499 = x_1;
            let _e500 = i_2;
            let _e503 = unnamed_5.TX[_e500];
            if (_e499 <= _e503) {
                let _e505 = i_2;
                let _e509 = unnamed_5.PCN[(_e505 - 1i)];
                let _e510 = i_2;
                let _e513 = unnamed_5.PCN[_e510];
                let _e514 = i_2;
                let _e518 = unnamed_5.PCN[(_e514 - 1i)];
                let _e520 = x_1;
                let _e521 = i_2;
                let _e525 = unnamed_5.TX[(_e521 - 1i)];
                let _e528 = i_2;
                let _e531 = unnamed_5.TX[_e528];
                let _e532 = i_2;
                let _e536 = unnamed_5.TX[(_e532 - 1i)];
                return ((_e509 + (((_e513 - _e518) * (_e520 - _e525)) / (_e531 - _e536))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e541 = i_2;
            i_2 = (_e541 + 1i);
        }
    }
    let _e545 = unnamed_5.PCN[20i];
    return (_e545 / 255f);
}

fn pcurve_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, e_3: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_3: i32;

    let _e496 = (*e_3);
    x_2 = (_e496 * 255f);
    i_3 = 1i;
    loop {
        let _e498 = i_3;
        if (_e498 < 21i) {
            let _e500 = x_2;
            let _e501 = i_3;
            let _e504 = unnamed_5.TX[_e501];
            if (_e500 <= _e504) {
                let _e506 = (*_ix_T);
                let _e507 = i_3;
                let _e512 = unnamed_6.B_HB[(_e506 + (_e507 - 1i))];
                let _e513 = (*_ix_T);
                let _e514 = i_3;
                let _e518 = unnamed_6.B_HB[(_e513 + _e514)];
                let _e519 = (*_ix_T);
                let _e520 = i_3;
                let _e525 = unnamed_6.B_HB[(_e519 + (_e520 - 1i))];
                let _e527 = x_2;
                let _e528 = i_3;
                let _e532 = unnamed_5.TX[(_e528 - 1i)];
                let _e535 = i_3;
                let _e538 = unnamed_5.TX[_e535];
                let _e539 = i_3;
                let _e543 = unnamed_5.TX[(_e539 - 1i)];
                return ((_e512 + (((_e518 - _e525) * (_e527 - _e532)) / (_e538 - _e543))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e548 = i_3;
            i_3 = (_e548 + 1i);
        }
    }
    let _e550 = (*_ix_T);
    let _e554 = unnamed_6.B_HB[(_e550 + 20i)];
    return (_e554 / 255f);
}

fn pcurve_u0028_f1_u003b(e_4: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var i_4: i32;

    let _e495 = (*e_4);
    x_3 = (_e495 * 255f);
    i_4 = 1i;
    loop {
        let _e497 = i_4;
        if (_e497 < 21i) {
            let _e499 = x_3;
            let _e500 = i_4;
            let _e503 = unnamed_5.TX[_e500];
            if (_e499 <= _e503) {
                let _e505 = i_4;
                let _e509 = unnamed_6.B_HB[(_e505 - 1i)];
                let _e510 = i_4;
                let _e513 = unnamed_6.B_HB[_e510];
                let _e514 = i_4;
                let _e518 = unnamed_6.B_HB[(_e514 - 1i)];
                let _e520 = x_3;
                let _e521 = i_4;
                let _e525 = unnamed_5.TX[(_e521 - 1i)];
                let _e528 = i_4;
                let _e531 = unnamed_5.TX[_e528];
                let _e532 = i_4;
                let _e536 = unnamed_5.TX[(_e532 - 1i)];
                return ((_e509 + (((_e513 - _e518) * (_e520 - _e525)) / (_e531 - _e536))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e541 = i_4;
            i_4 = (_e541 + 1i);
        }
    }
    let _e545 = unnamed_6.B_HB[20i];
    return (_e545 / 255f);
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_3: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e495 = (*a_2);
    let _e496 = (*b_2);
    let _e497 = (*c_3);
    return select(_e495, _e496, _e497);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e494 = (*a_3);
    let _e495 = (*b_3);
    return (_e494 >= _e495);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<bool>;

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
    param_6 = _e521.xy;
    param_7 = vec2<f32>(0.5f, 0.5f);
    let _e523 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_6), (&param_7));
    param_8 = vec2<f32>(0f, 0f);
    param_9 = vec2<f32>(1f, 1f);
    param_10 = _e523;
    let _e524 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_8), (&param_9), (&param_10));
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
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var w0_: vec2<f32>;
    var wa: f32;
    var wb: f32;
    var wc: f32;
    var wd: f32;
    var r: vec4<f32>;
    var param_14: vec2<f32>;
    var param_15: vec2<f32>;
    var param_16: f32;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: vec2<f32>;
    var param_24: vec2<f32>;
    var param_25: f32;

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
        param_11 = _e580;
        let _e581 = cell_1;
        param_12 = _e581;
        let _e582 = (*lod_1);
        param_13 = _e582;
        let _e583 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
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
    param_14 = _e608;
    let _e609 = cell_1;
    param_15 = _e609;
    let _e610 = (*lod_1);
    param_16 = _e610;
    let _e611 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    r = (_e611 * _e607);
    let _e613 = wb;
    if (_e613 > 0f) {
        let _e615 = wb;
        let _e616 = cell_1;
        let _e618 = nb[0u];
        let _e621 = (*uv_1);
        param_17 = _e621;
        param_18 = (_e616 + vec2<f32>(_e618, 0f));
        let _e622 = (*lod_1);
        param_19 = _e622;
        let _e623 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e625 = r;
        r = (_e625 + (_e623 * _e615));
    }
    let _e627 = wc;
    if (_e627 > 0f) {
        let _e629 = wc;
        let _e630 = cell_1;
        let _e632 = nb[1u];
        let _e635 = (*uv_1);
        param_20 = _e635;
        param_21 = (_e630 + vec2<f32>(0f, _e632));
        let _e636 = (*lod_1);
        param_22 = _e636;
        let _e637 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
        let _e639 = r;
        r = (_e639 + (_e637 * _e629));
    }
    let _e641 = wd;
    if (_e641 > 0f) {
        let _e643 = wd;
        let _e644 = cell_1;
        let _e645 = nb;
        let _e647 = (*uv_1);
        param_23 = _e647;
        param_24 = (_e644 + _e645);
        let _e648 = (*lod_1);
        param_25 = _e648;
        let _e649 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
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
    var x_4: f32;
    var i_5: i32;

    let _e495 = (*l_1);
    x_4 = (clamp(_e495, 0f, 1f) * 32f);
    let _e498 = x_4;
    i_5 = i32(min(floor(_e498), 31f));
    let _e502 = i_5;
    let _e505 = unnamed_5.GN[_e502];
    let _e506 = i_5;
    let _e510 = unnamed_5.GN[(_e506 + 1i)];
    let _e511 = x_4;
    let _e512 = i_5;
    return mix(_e505, _e510, (_e511 - f32(_e512)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<bool>;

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
    param_26 = _e521.xy;
    param_27 = vec2<f32>(0.5f, 0.5f);
    let _e523 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_26), (&param_27));
    param_28 = vec2<f32>(0f, 0f);
    param_29 = vec2<f32>(1f, 1f);
    param_30 = _e523;
    let _e524 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_28), (&param_29), (&param_30));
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
    var param_31: vec2<f32>;
    var param_32: vec2<f32>;
    var param_33: f32;
    var w0_1: vec2<f32>;
    var wa_1: f32;
    var wb_1: f32;
    var wc_1: f32;
    var wd_1: f32;
    var r_1: vec4<f32>;
    var param_34: vec2<f32>;
    var param_35: vec2<f32>;
    var param_36: f32;
    var param_37: vec2<f32>;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: vec2<f32>;
    var param_41: vec2<f32>;
    var param_42: f32;
    var param_43: vec2<f32>;
    var param_44: vec2<f32>;
    var param_45: f32;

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
        param_31 = _e580;
        let _e581 = cell_3;
        param_32 = _e581;
        let _e582 = (*lod_3);
        param_33 = _e582;
        let _e583 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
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
    param_34 = _e608;
    let _e609 = cell_3;
    param_35 = _e609;
    let _e610 = (*lod_3);
    param_36 = _e610;
    let _e611 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    r_1 = (_e611 * _e607);
    let _e613 = wb_1;
    if (_e613 > 0f) {
        let _e615 = wb_1;
        let _e616 = cell_3;
        let _e618 = nb_1[0u];
        let _e621 = (*uv_3);
        param_37 = _e621;
        param_38 = (_e616 + vec2<f32>(_e618, 0f));
        let _e622 = (*lod_3);
        param_39 = _e622;
        let _e623 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e625 = r_1;
        r_1 = (_e625 + (_e623 * _e615));
    }
    let _e627 = wc_1;
    if (_e627 > 0f) {
        let _e629 = wc_1;
        let _e630 = cell_3;
        let _e632 = nb_1[1u];
        let _e635 = (*uv_3);
        param_40 = _e635;
        param_41 = (_e630 + vec2<f32>(0f, _e632));
        let _e636 = (*lod_3);
        param_42 = _e636;
        let _e637 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
        let _e639 = r_1;
        r_1 = (_e639 + (_e637 * _e629));
    }
    let _e641 = wd_1;
    if (_e641 > 0f) {
        let _e643 = wd_1;
        let _e644 = cell_3;
        let _e645 = nb_1;
        let _e647 = (*uv_3);
        param_43 = _e647;
        param_44 = (_e644 + _e645);
        let _e648 = (*lod_3);
        param_45 = _e648;
        let _e649 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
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

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T_1: ptr<function, i32>, v_1: ptr<function, f32>) -> f32 {
    var x_5: f32;
    var i_6: i32;

    let _e496 = (*v_1);
    x_5 = (clamp(_e496, 0f, 1f) * 255f);
    let _e499 = x_5;
    i_6 = i32(min(floor(_e499), 254f));
    let _e503 = (*_ix_T_1);
    let _e504 = i_6;
    let _e508 = unnamed_4.B_CRV[(_e503 + _e504)];
    let _e509 = (*_ix_T_1);
    let _e510 = i_6;
    let _e515 = unnamed_4.B_CRV[(_e509 + (_e510 + 1i))];
    let _e516 = x_5;
    let _e517 = i_6;
    return mix(_e508, _e515, (_e516 - f32(_e517)));
}

fn tbl_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var x_6: f32;
    var i_7: i32;

    let _e495 = (*v_2);
    x_6 = (clamp(_e495, 0f, 1f) * 255f);
    let _e498 = x_6;
    i_7 = i32(min(floor(_e498), 254f));
    let _e502 = i_7;
    let _e505 = unnamed_4.B_CRV[_e502];
    let _e506 = i_7;
    let _e510 = unnamed_4.B_CRV[(_e506 + 1i)];
    let _e511 = x_6;
    let _e512 = i_7;
    return mix(_e505, _e510, (_e511 - f32(_e512)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e494 = (*h_2);
    p = (abs(((fract((vec3(_e494) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e504 = p;
    return clamp(_e504, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e496 = (*c_4)[0u];
    let _e498 = K;
    let _e504 = K[3u];
    p_1 = abs(((fract((vec3(_e496) + _e498.xyz)) * 6f) - vec3(_e504)));
    let _e509 = (*c_4)[2u];
    let _e511 = K[0u];
    let _e513 = p_1;
    let _e515 = K[0u];
    let _e520 = (*c_4)[1u];
    return (mix(vec3(_e511), clamp((_e513 - vec3(_e515)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e520)) * _e509);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_4: f32;
    var m: f32;

    let _e496 = (*h_3);
    let _e498 = (*center);
    a_4 = (((_e496 * 360f) - _e498) + 180f);
    let _e501 = a_4;
    let _e502 = a_4;
    m = (_e501 - (360f * floor((_e502 / 360f))));
    let _e507 = m;
    return abs((_e507 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_46: f32;
    var param_47: f32;

    let _e500 = (*hue);
    param_46 = _e500;
    let _e501 = (*cen);
    param_47 = _e501;
    let _e502 = hueDist_u0028_f1_u003b_f1_u003b((&param_46), (&param_47));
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

fn rgb2hsv_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K_1: vec4<f32>;
    var p_2: vec4<f32>;
    var local_1: vec4<f32>;
    var q: vec4<f32>;
    var local_2: vec4<f32>;
    var d: f32;
    var e_5: f32;

    K_1 = vec4<f32>(0f, -0.33333334f, 0.6666667f, -1f);
    let _e501 = (*c_5)[1u];
    let _e503 = (*c_5)[2u];
    if (_e501 >= _e503) {
        let _e506 = (*c_5)[1u];
        let _e508 = (*c_5)[2u];
        let _e510 = K_1[0u];
        let _e512 = K_1[1u];
        local_1 = vec4<f32>(_e506, _e508, _e510, _e512);
    } else {
        let _e515 = (*c_5)[2u];
        let _e517 = (*c_5)[1u];
        let _e519 = K_1[3u];
        let _e521 = K_1[2u];
        local_1 = vec4<f32>(_e515, _e517, _e519, _e521);
    }
    let _e523 = local_1;
    p_2 = _e523;
    let _e525 = (*c_5)[0u];
    let _e527 = p_2[0u];
    if (_e525 >= _e527) {
        let _e530 = (*c_5)[0u];
        let _e532 = p_2[1u];
        let _e534 = p_2[2u];
        let _e536 = p_2[0u];
        local_2 = vec4<f32>(_e530, _e532, _e534, _e536);
    } else {
        let _e539 = p_2[0u];
        let _e541 = p_2[1u];
        let _e543 = p_2[3u];
        let _e545 = (*c_5)[0u];
        local_2 = vec4<f32>(_e539, _e541, _e543, _e545);
    }
    let _e547 = local_2;
    q = _e547;
    let _e549 = q[0u];
    let _e551 = q[3u];
    let _e553 = q[1u];
    d = (_e549 - min(_e551, _e553));
    e_5 = 0.0000000001f;
    let _e557 = q[2u];
    let _e559 = q[3u];
    let _e561 = q[1u];
    let _e563 = d;
    let _e565 = e_5;
    let _e570 = d;
    let _e572 = q[0u];
    let _e573 = e_5;
    let _e577 = q[0u];
    return vec3<f32>(abs((_e557 + ((_e559 - _e561) / ((6f * _e563) + _e565)))), (_e570 / (_e572 + _e573)), _e577);
}

fn skinChroma_u0028_vf3_u003b_f1_u003b(rgbIn: ptr<function, vec3<f32>>, skinRange: ptr<function, f32>) -> f32 {
    var rgb: vec3<f32>;
    var y: f32;
    var cc: vec2<f32>;
    var q_1: vec2<f32>;
    var e_6: f32;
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
    e_6 = (1f - smoothstep(0.75f, 1.25f, length(_e527)));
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
    let _e590 = e_6;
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
    var param_48: vec3<f32>;
    var param_49: f32;

    let _e497 = (*rgb_1);
    y_1 = dot(clamp(_e497, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e500 = (*rgb_1);
    param_48 = _e500;
    let _e501 = (*skinRange_1);
    param_49 = _e501;
    let _e502 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_48), (&param_49));
    let _e503 = y_1;
    let _e506 = y_1;
    return ((_e502 * smoothstep(0.07f, 0.2f, _e503)) * (1f - smoothstep(0.93f, 1f, _e506)));
}

fn applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b(c_6: ptr<function, vec3<f32>>, uv_5: ptr<function, vec2<f32>>, skinGain: ptr<function, f32>, size_1: ptr<function, vec2<f32>>, blurScale_1: ptr<function, f32>, skinReg: ptr<function, f32>, regMask: ptr<function, f32>) -> vec3<f32> {
    var rng: f32;
    var sk: f32;
    var param_50: vec3<f32>;
    var param_51: f32;
    var lod_5: f32;
    var param_52: vec2<f32>;
    var param_53: f32;
    var param_54: vec2<f32>;
    var param_55: f32;
    var param_56: vec3<f32>;
    var param_57: f32;
    var yy: f32;
    var I: f32;
    var Q: f32;
    var ang: f32;
    var ca: f32;
    var sa: f32;
    var I2_: f32;
    var Q2_: f32;
    var phi_6836_: bool;

    let _e520 = unnamed_2.B_P[12i];
    let _e522 = (abs(_e520) > 0.001f);
    phi_6836_ = _e522;
    if _e522 {
        let _e523 = (*skinGain);
        let _e525 = (*skinReg);
        phi_6836_ = ((_e523 > 0f) || (_e525 > 0.5f));
    }
    let _e529 = phi_6836_;
    if !(_e529) {
        let _e531 = (*c_6);
        return _e531;
    }
    let _e534 = unnamed_2.B_P[13i];
    rng = _e534;
    let _e535 = (*c_6);
    param_50 = _e535;
    let _e536 = rng;
    param_51 = _e536;
    let _e537 = skinMask_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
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
        param_52 = _e560;
        let _e561 = lod_5;
        param_53 = _e561;
        let _e562 = (*size_1);
        param_54 = _e562;
        let _e563 = (*blurScale_1);
        param_55 = _e563;
        let _e564 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_52), (&param_53), (&param_54), (&param_55));
        param_56 = _e564;
        let _e565 = rng;
        param_57 = _e565;
        let _e566 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_56), (&param_57));
        let _e568 = sk;
        sk = (_e568 * smoothstep(0.03f, 0.4f, _e566));
    }
    let _e570 = sk;
    if (_e570 > 0f) {
        let _e572 = (*c_6);
        yy = dot(_e572, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e574 = (*c_6);
        I = dot(_e574, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e576 = (*c_6);
        Q = dot(_e576, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e580 = unnamed_2.B_P[12i];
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
        (*c_6) = max(vec3<f32>(((_e603 + (0.956f * _e604)) + (0.621f * _e607)), ((_e610 - (0.272f * _e611)) - (0.647f * _e614)), ((_e617 - (1.106f * _e618)) + (1.703f * _e621))), vec3<f32>(0f, 0f, 0f));
    }
    let _e626 = (*c_6);
    return _e626;
}

fn flashBurn_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e494 = (*c_7);
    gl2_ = dot(_e494, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e496 = (*c_7);
    let _e497 = gl2_;
    let _e499 = gl2_;
    let _e504 = unnamed_2.B_P[17i];
    let _e508 = unnamed_2.B_P[19i];
    return mix(_e496, vec3(_e497), vec3((((smoothstep(0.7f, 1.05f, _e499) * 0.55f) * _e504) * _e508)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_8: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_58: f32;

    let _e499 = unnamed_2.B_P[14i];
    let _e500 = (*imgBlack);
    fd = (_e499 * clamp((1f - (_e500 / 0.14f)), 0.3f, 1f));
    let _e507 = unnamed_2.B_P[74i];
    param_58 = (_e507 / 360f);
    let _e509 = hue2rgb_u0028_f1_u003b((&param_58));
    let _e513 = unnamed_2.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e509 * 1.15f), vec3((clamp(_e513, 0f, 1f) * 0.8f)));
    let _e518 = (*c_8);
    let _e519 = fd;
    let _e523 = fd;
    let _e525 = (*c_8);
    let _e531 = fog;
    return ((_e518 * (1f - (_e519 * 0.04f))) + ((pow(clamp((vec3(1f) - _e525), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e523 * 0.17f)) * _e531));
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_5: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e494 = (*a_5);
    let _e495 = (*b_4);
    return (_e494 >= _e495);
}

fn toSrgb22_u0028_vf3_u003b(c_9: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e493 = (*c_9);
    return pow(max(_e493, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_7: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_6: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e499 = (*x_7)[0u];
    let _e501 = (*x_7)[1u];
    let _e503 = (*x_7)[2u];
    m_1 = max(_e499, max(_e501, _e503));
    let _e506 = m_1;
    let _e507 = (*knee);
    if (_e506 <= _e507) {
        let _e509 = (*x_7);
        return _e509;
    }
    let _e510 = (*knee);
    a_6 = max((1f - _e510), 0.001f);
    let _e513 = (*knee);
    let _e514 = a_6;
    let _e515 = m_1;
    let _e516 = (*knee);
    let _e518 = a_6;
    m2_ = (_e513 + (_e514 * tanh(((_e515 - _e516) / _e518))));
    let _e523 = (*x_7);
    let _e524 = m2_;
    let _e525 = m_1;
    y_2 = (_e523 * (_e524 / _e525));
    let _e528 = y_2;
    let _e529 = m2_;
    let _e531 = m_1;
    return mix(_e528, vec3(_e529), vec3(smoothstep(1f, 2.2f, _e531)));
}

fn toLin22_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e493 = (*c_10);
    return pow(max(_e493, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_59: f32;

    let _e496 = (*hueDeg);
    param_59 = fract((_e496 / 360f));
    let _e499 = hue2rgb_u0028_f1_u003b((&param_59));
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

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_11: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_60: vec2<f32>;

    let _e495 = (*c_11);
    let _e496 = (*seed);
    param_60 = (_e495 + vec2(_e496));
    let _e499 = dl_hash12_u0028_vf2_u003b((&param_60));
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
    var i_8: vec2<f32>;
    var f_4: vec2<f32>;
    var inv: f32;
    var nx: f32;
    var ny: f32;
    var k: i32;
    var dx: f32;
    var dy: f32;
    var wx: array<f32, 4>;
    var param_61: f32;
    var wy: array<f32, 4>;
    var param_62: f32;
    var acc: f32;
    var y_3: i32;
    var x_8: i32;
    var param_63: vec2<f32>;
    var param_64: f32;

    let _e512 = (*p_4);
    i_8 = floor(_e512);
    let _e514 = (*p_4);
    let _e515 = i_8;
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
            param_61 = _e544;
            let _e545 = dl_win_u0028_f1_u003b((&param_61));
            wx[_e536] = (exp(((-(_e537) * _e539) * _e541)) * _e545);
            let _e548 = k;
            let _e549 = dy;
            let _e551 = dy;
            let _e553 = inv;
            let _e556 = dy;
            param_62 = _e556;
            let _e557 = dl_win_u0028_f1_u003b((&param_62));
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
            x_8 = 0i;
            loop {
                let _e582 = x_8;
                if (_e582 < 4i) {
                    let _e584 = x_8;
                    let _e586 = wx[_e584];
                    let _e587 = y_3;
                    let _e589 = wy[_e587];
                    let _e591 = i_8;
                    let _e592 = x_8;
                    let _e595 = y_3;
                    param_63 = (_e591 + vec2<f32>(f32((_e592 - 1i)), f32((_e595 - 1i))));
                    let _e600 = (*seed_1);
                    param_64 = _e600;
                    let _e601 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_63), (&param_64));
                    let _e603 = acc;
                    acc = (_e603 + ((_e586 * _e589) * _e601));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e605 = x_8;
                    x_8 = (_e605 + 1i);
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

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_554_: bool;

    j = 0i;
    loop {
        let _e495 = j;
        let _e496 = (_e495 < 3i);
        phi_554_ = _e496;
        if _e496 {
            let _e497 = j;
            let _e501 = unnamed_1.AZAR[(_e497 * 40i)];
            let _e502 = (*semilla);
            phi_554_ = (_e501 != _e502);
        }
        let _e505 = phi_554_;
        if _e505 {
            let _e506 = j;
            j = (_e506 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e508 = j;
    let _e511 = (*n);
    let _e517 = unnamed_1.AZAR[(((_e508 * 40i) + 1i) + i32((_e511 + 0.5f)))];
    return _e517;
}

fn leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(fuvDown: ptr<function, vec2<f32>>, outSize: ptr<function, vec2<f32>>, leak: ptr<function, f32>, leakHue: ptr<function, f32>, leakAngle: ptr<function, f32>, leakSeed: ptr<function, f32>, leakType: ptr<function, f32>) -> vec3<f32> {
    var fuv: vec2<f32>;
    var mx_1: f32;
    var sv: vec2<f32>;
    var local_3: vec2<f32>;
    var param_65: f32;
    var param_66: f32;
    var param_67: f32;
    var param_68: f32;
    var hx: vec2<f32>;
    var Q_1: vec2<f32>;
    var ty: i32;
    var a0_: f32;
    var dir: vec2<f32>;
    var per: vec2<f32>;
    var acc_1: vec3<f32>;
    var i_9: i32;
    var fi: f32;
    var ang_1: f32;
    var dr: vec2<f32>;
    var sc: vec2<f32>;
    var q_2: vec2<f32>;
    var dist: f32;
    var along: f32;
    var radial: f32;
    var n1_: f32;
    var param_69: vec2<f32>;
    var param_70: f32;
    var param_71: f32;
    var streak: f32;
    var param_72: vec2<f32>;
    var param_73: f32;
    var param_74: f32;
    var prof: f32;
    var L_1: f32;
    var param_75: f32;
    var param_76: f32;
    var param_77: vec3<f32>;
    var tt: f32;
    var sc_1: vec2<f32>;
    var dist_1: f32;
    var n1_1: f32;
    var param_78: vec2<f32>;
    var param_79: f32;
    var param_80: f32;
    var L_2: f32;
    var param_81: f32;
    var param_82: f32;
    var param_83: vec3<f32>;
    var sp: f32;
    var tp: f32;
    var z1_: f32;
    var z2_: f32;
    var band: f32;
    var v_3: f32;
    var param_84: vec2<f32>;
    var param_85: f32;
    var param_86: f32;
    var L_3: f32;
    var param_87: f32;
    var param_88: f32;
    var param_89: vec3<f32>;
    var tt_1: f32;
    var sc_2: vec2<f32>;
    var ax: vec2<f32>;
    var r_2: vec2<f32>;
    var along_1: f32;
    var lat: f32;
    var w_1: f32;
    var n1_2: f32;
    var param_90: vec2<f32>;
    var param_91: f32;
    var param_92: f32;
    var zl: f32;
    var L_4: f32;
    var param_93: f32;
    var param_94: f32;
    var param_95: vec3<f32>;
    var sp_1: f32;
    var n1_3: f32;
    var param_96: vec2<f32>;
    var param_97: f32;
    var param_98: f32;
    var sm: f32;
    var L_5: f32;
    var param_99: f32;
    var param_100: f32;
    var param_101: vec3<f32>;
    var s_1: f32;
    var ns: i32;
    var param_102: f32;
    var param_103: f32;
    var i_10: i32;
    var fi_1: f32;
    var k_1: f32;
    var ang_2: f32;
    var param_104: f32;
    var param_105: f32;
    var param_106: f32;
    var param_107: f32;
    var dr_1: vec2<f32>;
    var tt_2: f32;
    var sc_3: vec2<f32>;
    var param_108: f32;
    var param_109: f32;
    var phi: f32;
    var param_110: f32;
    var param_111: f32;
    var st: f32;
    var param_112: f32;
    var param_113: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var ra: f32;
    var param_114: f32;
    var param_115: f32;
    var rb: f32;
    var param_116: f32;
    var param_117: f32;
    var param_118: f32;
    var param_119: f32;
    var param_120: f32;
    var param_121: f32;
    var q_3: vec2<f32>;
    var uu: f32;
    var vv: f32;
    var d2_: f32;
    var lobe: f32;
    var R: f32;
    var param_122: f32;
    var param_123: f32;
    var zr: f32;
    var n1_4: f32;
    var param_124: vec2<f32>;
    var param_125: f32;
    var param_126: f32;
    var amp: f32;
    var param_127: f32;
    var param_128: f32;
    var L_6: f32;
    var hue_1: f32;
    var param_129: f32;
    var param_130: f32;
    var param_131: f32;
    var param_132: f32;
    var param_133: vec3<f32>;
    var e_7: f32;
    var an: f32;
    var ud: vec2<f32>;
    var n1_5: f32;
    var param_134: vec2<f32>;
    var param_135: f32;
    var param_136: f32;
    var side: f32;
    var L_7: f32;
    var param_137: f32;
    var param_138: f32;
    var param_139: vec3<f32>;

    let _e657 = (*fuvDown)[0u];
    let _e659 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e657, (1f - _e659));
    let _e663 = (*outSize)[0u];
    let _e665 = (*outSize)[1u];
    mx_1 = max(_e663, _e665);
    let _e667 = (*leakSeed);
    if (_e667 > 0.5f) {
        let _e669 = (*leakSeed);
        param_65 = _e669;
        param_66 = 0f;
        let _e670 = azar_u0028_f1_u003b_f1_u003b((&param_65), (&param_66));
        let _e671 = (*leakSeed);
        param_67 = _e671;
        param_68 = 1f;
        let _e672 = azar_u0028_f1_u003b_f1_u003b((&param_67), (&param_68));
        local_3 = (vec2<f32>(_e670, _e672) * 60f);
    } else {
        local_3 = vec2<f32>(0f, 0f);
    }
    let _e675 = local_3;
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
        i_9 = 0i;
        loop {
            let _e708 = i_9;
            if (_e708 < 2i) {
                let _e710 = i_9;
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
                param_69 = ((((_e746 * 3f) + vec2(11f)) + vec2((_e750 * 17f))) + _e754);
                param_70 = 0.9f;
                param_71 = (5f + _e756);
                let _e758 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_69), (&param_70), (&param_71));
                n1_ = _e758;
                let _e759 = along;
                let _e761 = radial;
                let _e764 = fi;
                let _e768 = sv;
                let _e770 = fi;
                param_72 = ((vec2<f32>((_e759 * 5f), (_e761 * 0.8f)) + vec2((_e764 * 13f))) + _e768);
                param_73 = 0.8f;
                param_74 = (9f + _e770);
                let _e772 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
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
                param_75 = _e799;
                param_76 = (_e795 + (_e796 * 28f));
                let _e800 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
                param_77 = _e800;
                let _e801 = toLin22_u0028_vf3_u003b((&param_77));
                let _e802 = L_1;
                let _e805 = acc_1;
                acc_1 = (_e805 + ((_e801 * _e802) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e807 = i_9;
                i_9 = (_e807 + 1i);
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
            param_78 = (((_e834 * 2.4f) + vec2(7f)) + _e838);
            param_79 = 0.9f;
            param_80 = 21f;
            let _e840 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
            n1_1 = _e840;
            let _e841 = dist_1;
            let _e846 = n1_1;
            let _e851 = (*leak);
            L_2 = (((exp(-(pow((_e841 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e846)))) * _e851) * 1.7f);
            let _e854 = L_2;
            param_81 = _e854;
            let _e855 = (*leakHue);
            param_82 = _e855;
            let _e856 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
            param_83 = _e856;
            let _e857 = toLin22_u0028_vf3_u003b((&param_83));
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
                param_84 = ((vec2<f32>((_e889 * 3.2f), 0.5f) + vec2(31f)) + _e894);
                param_85 = 0.8f;
                param_86 = 31f;
                let _e896 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                v_3 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e896)));
                let _e900 = band;
                let _e901 = v_3;
                let _e903 = tp;
                let _e908 = (*leak);
                L_3 = ((((_e900 * _e901) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e903)))) * _e908) * 1.4f);
                let _e911 = (*leakHue);
                let _e912 = sp;
                let _e915 = L_3;
                param_87 = _e915;
                param_88 = (_e911 + (14f * _e912));
                let _e916 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                param_89 = _e916;
                let _e917 = toLin22_u0028_vf3_u003b((&param_89));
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
                    param_90 = ((vec2<f32>((_e964 * 7f), (_e966 * 2f)) + vec2(41f)) + _e971);
                    param_91 = 0.8f;
                    param_92 = 33f;
                    let _e973 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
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
                    param_93 = _e1003;
                    param_94 = (_e999 + (20f * _e1000));
                    let _e1004 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                    param_95 = _e1004;
                    let _e1005 = toLin22_u0028_vf3_u003b((&param_95));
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
                        param_96 = (((_e1022 * 1.7f) + vec2(3f)) + _e1026);
                        param_97 = 1f;
                        param_98 = 41f;
                        let _e1028 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_96), (&param_97), (&param_98));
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
                        param_99 = _e1046;
                        param_100 = (_e1042 + (22f * _e1043));
                        let _e1047 = leakColor_u0028_f1_u003b_f1_u003b((&param_99), (&param_100));
                        param_101 = _e1047;
                        let _e1048 = toLin22_u0028_vf3_u003b((&param_101));
                        let _e1049 = L_5;
                        let _e1052 = acc_1;
                        acc_1 = (_e1052 + ((_e1048 * _e1049) * 0.8f));
                    } else {
                        let _e1054 = ty;
                        if (_e1054 == 6i) {
                            let _e1056 = (*leakSeed);
                            s_1 = (_e1056 + 1f);
                            let _e1058 = (*leakSeed);
                            param_102 = _e1058;
                            param_103 = 2f;
                            let _e1059 = azar_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                            ns = (1i + i32(floor((_e1059 * 2.999f))));
                            i_10 = 0i;
                            loop {
                                let _e1064 = i_10;
                                if (_e1064 < 3i) {
                                    let _e1066 = i_10;
                                    let _e1067 = ns;
                                    if (_e1066 >= _e1067) {
                                        break;
                                    }
                                    let _e1069 = i_10;
                                    fi_1 = f32(_e1069);
                                    let _e1071 = fi_1;
                                    k_1 = (10f * _e1071);
                                    let _e1073 = a0_;
                                    let _e1074 = k_1;
                                    let _e1077 = (*leakSeed);
                                    param_104 = _e1077;
                                    param_105 = (3f + (1.2f * _e1074));
                                    let _e1078 = azar_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    let _e1082 = fi_1;
                                    let _e1083 = k_1;
                                    let _e1086 = (*leakSeed);
                                    param_106 = _e1086;
                                    param_107 = (4f + (1.2f * _e1083));
                                    let _e1087 = azar_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    ang_2 = ((_e1073 + ((_e1078 - 0.5f) * 5.4f)) + (_e1082 * (1.5f + (1.8f * _e1087))));
                                    let _e1092 = ang_2;
                                    let _e1094 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1092), -(sin(_e1094)));
                                    let _e1099 = hx[0u];
                                    let _e1101 = dr_1[0u];
                                    let _e1106 = hx[1u];
                                    let _e1108 = dr_1[1u];
                                    tt_2 = min((_e1099 / max(abs(_e1101), 0.001f)), (_e1106 / max(abs(_e1108), 0.001f)));
                                    let _e1113 = dr_1;
                                    let _e1114 = tt_2;
                                    let _e1116 = k_1;
                                    let _e1119 = (*leakSeed);
                                    param_108 = _e1119;
                                    param_109 = (5f + (1.2f * _e1116));
                                    let _e1120 = azar_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    sc_3 = ((_e1113 * _e1114) * mix(0.8f, 1.14f, _e1120));
                                    let _e1123 = k_1;
                                    let _e1126 = (*leakSeed);
                                    param_110 = _e1126;
                                    param_111 = (6f + (1.2f * _e1123));
                                    let _e1127 = azar_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    phi = (_e1127 * 6.2832f);
                                    let _e1129 = k_1;
                                    let _e1132 = (*leakSeed);
                                    param_112 = _e1132;
                                    param_113 = (7f + (1.2f * _e1129));
                                    let _e1133 = azar_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                    st = _e1133;
                                    let _e1134 = phi;
                                    let _e1136 = phi;
                                    e1_ = vec2<f32>(cos(_e1134), sin(_e1136));
                                    let _e1140 = e1_[1u];
                                    let _e1143 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1140), _e1143);
                                    let _e1145 = k_1;
                                    let _e1148 = (*leakSeed);
                                    param_114 = _e1148;
                                    param_115 = (8f + (1.2f * _e1145));
                                    let _e1149 = azar_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                    ra = mix(0.12f, 0.52f, _e1149);
                                    let _e1151 = ra;
                                    let _e1152 = k_1;
                                    let _e1155 = (*leakSeed);
                                    param_116 = _e1155;
                                    param_117 = (9f + (1.2f * _e1152));
                                    let _e1156 = azar_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                    rb = (_e1151 * mix(0.22f, 1f, _e1156));
                                    let _e1159 = st;
                                    let _e1161 = st;
                                    if ((_e1159 > 0.34f) && (_e1161 < 0.67f)) {
                                        let _e1164 = k_1;
                                        let _e1167 = (*leakSeed);
                                        param_118 = _e1167;
                                        param_119 = (10f + (1.2f * _e1164));
                                        let _e1168 = azar_u0028_f1_u003b_f1_u003b((&param_118), (&param_119));
                                        ra = mix(0.55f, 1.1f, _e1168);
                                        let _e1170 = k_1;
                                        let _e1173 = (*leakSeed);
                                        param_120 = _e1173;
                                        param_121 = (11f + (1.2f * _e1170));
                                        let _e1174 = azar_u0028_f1_u003b_f1_u003b((&param_120), (&param_121));
                                        rb = mix(0.035f, 0.11f, _e1174);
                                    }
                                    let _e1176 = Q_1;
                                    let _e1177 = sc_3;
                                    q_3 = (_e1176 - _e1177);
                                    let _e1179 = q_3;
                                    let _e1180 = e1_;
                                    let _e1182 = ra;
                                    uu = (dot(_e1179, _e1180) / _e1182);
                                    let _e1184 = q_3;
                                    let _e1185 = e2_;
                                    let _e1187 = rb;
                                    vv = (dot(_e1184, _e1185) / _e1187);
                                    let _e1189 = uu;
                                    let _e1190 = uu;
                                    let _e1192 = vv;
                                    let _e1193 = vv;
                                    d2_ = ((_e1189 * _e1190) + (_e1192 * _e1193));
                                    let _e1196 = d2_;
                                    lobe = exp((-(pow(_e1196, 0.8f)) * 1.3f));
                                    let _e1201 = st;
                                    if (_e1201 >= 0.67f) {
                                        let _e1203 = k_1;
                                        let _e1206 = (*leakSeed);
                                        param_122 = _e1206;
                                        param_123 = (12f + (1.2f * _e1203));
                                        let _e1207 = azar_u0028_f1_u003b_f1_u003b((&param_122), (&param_123));
                                        R = mix(0.22f, 0.42f, _e1207);
                                        let _e1209 = d2_;
                                        let _e1211 = ra;
                                        let _e1213 = R;
                                        zr = (((sqrt(_e1209) * _e1211) - _e1213) / 0.05f);
                                        let _e1216 = lobe;
                                        let _e1218 = zr;
                                        let _e1220 = zr;
                                        let _e1224 = d2_;
                                        lobe = ((0.8f * _e1216) + ((0.5f * exp((-(_e1218) * _e1220))) * exp((-(_e1224) * 0.25f))));
                                    }
                                    let _e1230 = uu;
                                    let _e1232 = vv;
                                    let _e1237 = fi_1;
                                    let _e1241 = sv;
                                    let _e1243 = fi_1;
                                    param_124 = (((vec2<f32>((_e1230 * 2.2f), (_e1232 * 3.4f)) + vec2(60f)) + vec2((_e1237 * 9f))) + _e1241);
                                    param_125 = 0.85f;
                                    param_126 = (61f + (_e1243 * 7f));
                                    let _e1246 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_124), (&param_125), (&param_126));
                                    n1_4 = _e1246;
                                    let _e1247 = k_1;
                                    let _e1250 = (*leakSeed);
                                    param_127 = _e1250;
                                    param_128 = (13f + (1.2f * _e1247));
                                    let _e1251 = azar_u0028_f1_u003b_f1_u003b((&param_127), (&param_128));
                                    let _e1253 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1251) / (1f + (0.55f * _e1253)));
                                    let _e1257 = lobe;
                                    let _e1258 = n1_4;
                                    let _e1263 = amp;
                                    let _e1265 = (*leak);
                                    L_6 = ((((_e1257 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1258)))) * _e1263) * _e1265) * 1.7f);
                                    let _e1268 = (*leakHue);
                                    let _e1269 = k_1;
                                    let _e1272 = (*leakSeed);
                                    param_129 = _e1272;
                                    param_130 = (14f + (1.2f * _e1269));
                                    let _e1273 = azar_u0028_f1_u003b_f1_u003b((&param_129), (&param_130));
                                    hue_1 = (_e1268 + ((_e1273 - 0.5f) * 80f));
                                    let _e1277 = L_6;
                                    param_131 = _e1277;
                                    let _e1278 = hue_1;
                                    param_132 = _e1278;
                                    let _e1279 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                                    param_133 = _e1279;
                                    let _e1280 = toLin22_u0028_vf3_u003b((&param_133));
                                    let _e1281 = L_6;
                                    let _e1284 = acc_1;
                                    acc_1 = (_e1284 + ((_e1280 * _e1281) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1286 = i_10;
                                    i_10 = (_e1286 + 1i);
                                }
                            }
                        } else {
                            let _e1289 = hx[0u];
                            let _e1291 = Q_1[0u];
                            let _e1295 = hx[1u];
                            let _e1297 = Q_1[1u];
                            e_7 = min((_e1289 - abs(_e1291)), (_e1295 - abs(_e1297)));
                            let _e1302 = Q_1[1u];
                            let _e1304 = Q_1[0u];
                            an = atan2(_e1302, _e1304);
                            let _e1306 = Q_1;
                            let _e1307 = Q_1;
                            ud = (_e1306 / vec2(max(length(_e1307), 0.001f)));
                            let _e1312 = ud;
                            let _e1314 = e_7;
                            let _e1316 = e_7;
                            let _e1323 = sv;
                            param_134 = ((((_e1312 * 2.4f) + vec2<f32>((_e1314 * 4f), (-(_e1316) * 2.6f))) + vec2(17f)) + _e1323);
                            param_135 = 0.8f;
                            param_136 = 51f;
                            let _e1325 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136));
                            n1_5 = _e1325;
                            let _e1326 = Q_1;
                            let _e1330 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1326 + vec2(0.0001f))), _e1330), -1f, 1f)));
                            let _e1335 = e_7;
                            let _e1340 = n1_5;
                            let _e1345 = side;
                            let _e1347 = (*leak);
                            L_7 = ((((exp((-(max(_e1335, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1340)))) * _e1345) * _e1347) * 1.15f);
                            let _e1350 = (*leakHue);
                            let _e1351 = an;
                            let _e1355 = L_7;
                            param_137 = _e1355;
                            param_138 = (_e1350 + (30f * sin(_e1351)));
                            let _e1356 = leakColor_u0028_f1_u003b_f1_u003b((&param_137), (&param_138));
                            param_139 = _e1356;
                            let _e1357 = toLin22_u0028_vf3_u003b((&param_139));
                            let _e1358 = L_7;
                            let _e1361 = acc_1;
                            acc_1 = (_e1361 + ((_e1357 * _e1358) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1363 = acc_1;
    return _e1363;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_140: vec2<f32>;
    var param_141: vec2<f32>;
    var param_142: f32;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;

    let _e501 = (*fuvDown_1);
    param_140 = _e501;
    let _e502 = (*outSize_1);
    param_141 = _e502;
    let _e505 = unnamed_2.B_P[29i];
    param_142 = _e505;
    let _e508 = unnamed_2.B_P[32i];
    param_143 = _e508;
    let _e511 = unnamed_2.B_P[33i];
    param_144 = _e511;
    let _e514 = unnamed_2.B_P[31i];
    param_145 = _e514;
    let _e517 = unnamed_2.B_P[30i];
    param_146 = _e517;
    let _e518 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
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
    let _e505 = unnamed_2.B_P[18i];
    fo = exp(-(pow((_e502 / (0.35f + (0.65f * _e505))), 2f)));
    let _e512 = (*lin);
    fl = pow(max(_e512, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e515 = (*lin);
    let _e518 = unnamed_2.B_P[17i];
    let _e520 = fo;
    let _e525 = fl;
    let _e528 = unnamed_2.B_P[17i];
    let _e530 = fo;
    o_1 = ((_e515 * (1f - ((0.8f * _e518) * (1f - _e520)))) + (_e525 * ((2.3f * _e528) * _e530)));
    let _e534 = (*lin);
    let _e535 = o_1;
    let _e538 = unnamed_2.B_P[19i];
    return mix(_e534, _e535, vec3(_e538));
}

fn lyLum_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> f32 {
    let _e493 = (*c_12);
    return dot(_e493, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_13: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_147: vec3<f32>;
    var n_1: f32;
    var x_9: f32;

    let _e497 = (*c_13);
    param_147 = _e497;
    let _e498 = lyLum_u0028_vf3_u003b((&param_147));
    l_3 = _e498;
    let _e500 = (*c_13)[0u];
    let _e502 = (*c_13)[1u];
    let _e504 = (*c_13)[2u];
    n_1 = min(_e500, min(_e502, _e504));
    let _e508 = (*c_13)[0u];
    let _e510 = (*c_13)[1u];
    let _e512 = (*c_13)[2u];
    x_9 = max(_e508, max(_e510, _e512));
    let _e515 = n_1;
    if (_e515 < 0f) {
        let _e517 = l_3;
        let _e518 = (*c_13);
        let _e519 = l_3;
        let _e522 = l_3;
        let _e524 = l_3;
        let _e525 = n_1;
        (*c_13) = (vec3(_e517) + (((_e518 - vec3(_e519)) * _e522) / vec3(max((_e524 - _e525), 0.00001f))));
    }
    let _e532 = x_9;
    if (_e532 > 1f) {
        let _e534 = l_3;
        let _e535 = (*c_13);
        let _e536 = l_3;
        let _e539 = l_3;
        let _e542 = x_9;
        let _e543 = l_3;
        (*c_13) = (vec3(_e534) + (((_e535 - vec3(_e536)) * (1f - _e539)) / vec3(max((_e542 - _e543), 0.00001f))));
    }
    let _e550 = (*c_13);
    return _e550;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_14: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_148: vec3<f32>;
    var param_149: vec3<f32>;

    let _e496 = (*c_14);
    let _e497 = (*l_4);
    let _e498 = (*c_14);
    param_148 = _e498;
    let _e499 = lyLum_u0028_vf3_u003b((&param_148));
    param_149 = (_e496 + vec3((_e497 - _e499)));
    let _e503 = lyClip_u0028_vf3_u003b((&param_149));
    return _e503;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_150: vec3<f32>;
    var param_151: vec3<f32>;
    var param_152: f32;
    var param_153: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: f32;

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
        param_150 = _e657;
        let _e658 = lyLum_u0028_vf3_u003b((&param_150));
        let _e659 = (*S);
        param_151 = _e659;
        param_152 = _e658;
        let _e660 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_151), (&param_152));
        return _e660;
    }
    let _e661 = (*m_2);
    if (_e661 == 14i) {
        let _e663 = (*S);
        param_153 = _e663;
        let _e664 = lyLum_u0028_vf3_u003b((&param_153));
        let _e665 = (*B);
        param_154 = _e665;
        param_155 = _e664;
        let _e666 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_154), (&param_155));
        return _e666;
    }
    let _e667 = (*S);
    return _e667;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_11: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e495 = (*i_11);
    if (_e495 == 0i) {
        let _e497 = (*uv_6);
        let _e498 = (*lod_6);
        let _e499 = textureSampleLevel(T_ly0_, sDust, _e497, _e498);
        return _e499;
    }
    let _e500 = (*i_11);
    if (_e500 == 1i) {
        let _e502 = (*uv_6);
        let _e503 = (*lod_6);
        let _e504 = textureSampleLevel(T_ly1_, sDust, _e502, _e503);
        return _e504;
    }
    let _e505 = (*i_11);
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

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_156: f32;
    var param_157: f32;
    var param_158: f32;

    let _e497 = (*v_4)[0u];
    param_156 = max(_e497, 0f);
    let _e499 = l2s1_u0028_f1_u003b((&param_156));
    let _e501 = (*v_4)[1u];
    param_157 = max(_e501, 0f);
    let _e503 = l2s1_u0028_f1_u003b((&param_157));
    let _e505 = (*v_4)[2u];
    param_158 = max(_e505, 0f);
    let _e507 = l2s1_u0028_f1_u003b((&param_158));
    return vec3<f32>(_e499, _e503, _e507);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e495 = (*r_3);
    (*r_3) = clamp(_e495, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e497 = (*r_3);
    l_5 = dot(_e497, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e499 = l_5;
    let _e501 = (*r_3);
    let _e502 = l_5;
    let _e505 = (*k_2);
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

fn deCompress_u0028_vf3_u003b_f1_u003b(e_8: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    let _e494 = (*e_8);
    let _e495 = (*k_3);
    let _e496 = (*e_8);
    return (_e494 / (vec3(1f) + (_e496 * _e495)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e494 = (*y_5);
    let _e495 = (*k_4);
    let _e496 = (*y_5);
    return (_e494 / (vec3(1f) - (clamp(_e496, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e495)));
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_15: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_2: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
    var B_1: vec3<f32>;
    var param_159: vec3<f32>;
    var T: vec3<f32>;
    var param_160: vec3<f32>;
    var k_5: f32;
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
    var k_6: f32;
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

    let _e548 = (*c_15);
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
        k_5 = select(0.55f, 0.82f, (_e559 == 15i));
        let _e562 = B_1;
        param_161 = _e562;
        let _e563 = k_5;
        param_162 = _e563;
        let _e564 = deExpand_u0028_vf3_u003b_f1_u003b((&param_161), (&param_162));
        let _e566 = (*Dp)[2u];
        let _e569 = T;
        param_163 = _e569;
        let _e570 = k_5;
        param_164 = _e570;
        let _e571 = deExpand_u0028_vf3_u003b_f1_u003b((&param_163), (&param_164));
        let _e573 = (*Dp)[1u];
        let _e576 = (*w_2);
        E = ((_e564 * exp2(_e566)) + ((_e571 * exp2(_e573)) * _e576));
        let _e579 = E;
        param_165 = _e579;
        let _e580 = k_5;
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
            k_6 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e593 = T;
            param_171 = _e593;
            let _e594 = k_6;
            param_172 = _e594;
            let _e595 = deExpand_u0028_vf3_u003b_f1_u003b((&param_171), (&param_172));
            let _e596 = (*w_2);
            Ti = (_e595 * _e596);
            let _e598 = B_1;
            param_173 = _e598;
            let _e599 = k_6;
            param_174 = _e599;
            let _e600 = deExpand_u0028_vf3_u003b_f1_u003b((&param_173), (&param_174));
            let _e602 = (*Dp)[2u];
            let _e606 = Ti;
            let _e608 = (*Dp)[1u];
            inside = ((_e600 * exp2((-2f + _e602))) + (_e606 * exp2((-0.25f + _e608))));
            let _e613 = sky;
            param_175 = _e613;
            let _e614 = k_6;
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
            let _e630 = k_6;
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
                    let _e673 = (*c_15);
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

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_12: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e495 = (*i_12);
    if (_e495 == 0i) {
        let _e497 = (*uv_7);
        let _e498 = (*lod_7);
        let _e499 = textureSampleLevel(T_ly0_, sLin, _e497, _e498);
        return _e499;
    }
    let _e500 = (*i_12);
    if (_e500 == 1i) {
        let _e502 = (*uv_7);
        let _e503 = (*lod_7);
        let _e504 = textureSampleLevel(T_ly1_, sLin, _e502, _e503);
        return _e504;
    }
    let _e505 = (*i_12);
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

fn applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b(c_16: ptr<function, vec3<f32>>, fuvDown_2: ptr<function, vec2<f32>>, stage: ptr<function, i32>, outSize_2: ptr<function, vec2<f32>>, dustLod: ptr<function, f32>, pm_1: ptr<function, f32>) -> vec3<f32> {
    var fuv_2: vec2<f32>;
    var nl: i32;
    var i_13: i32;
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
    var e_9: f32;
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
    let _e567 = unnamed_3.B_LY[0i][0u];
    nl = i32((_e567 + 0.5f));
    i_13 = 0i;
    loop {
        let _e570 = i_13;
        if (_e570 < 4i) {
            let _e572 = i_13;
            let _e573 = nl;
            if (_e572 >= _e573) {
                break;
            }
            let _e575 = i_13;
            let _e579 = unnamed_3.B_LY[(1i + _e575)];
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
            let _e596 = i_13;
            let _e600 = unnamed_3.B_LY[(5i + _e596)];
            Bp = _e600;
            let _e601 = i_13;
            let _e605 = unnamed_3.B_LY[(9i + _e601)];
            Cp = _e605;
            let _e606 = i_13;
            let _e610 = unnamed_3.B_LY[(13i + _e606)];
            Dp_1 = _e610;
            let _e611 = (*c_16);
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
                let _e694 = i_13;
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
                e_9 = min(min(_e698, (_e700 - _e702)), min(_e706, (_e708 - _e710)));
                let _e714 = e_9;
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
                    let _e738 = (*c_16);
                    param_199 = _e738;
                    let _e739 = S_2;
                    param_200 = _e739;
                    param_201 = clamp((_e733 * _e734), 0f, 1f);
                    let _e740 = Dp_1;
                    param_202 = _e740;
                    let _e741 = (*pm_1);
                    param_203 = _e741;
                    let _e742 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
                    (*c_16) = _e742;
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
                        let _e780 = i_13;
                        param_212 = _e780;
                        param_213 = ((_e773 - _e774.xy) * _e777.zw);
                        param_214 = 0f;
                        let _e781 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        S_2 = _e781.xyz;
                        a_7 = 1f;
                        let _e783 = mode_1;
                        if (_e783 == 0i) {
                            let _e785 = (*c_16);
                            let _e786 = S_2;
                            let _e787 = op;
                            (*c_16) = mix(_e785, _e786, vec3(clamp(_e787, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e791 = fuv_2;
                        let _e792 = (*outSize_2);
                        let _e795 = (*outSize_2)[0u];
                        let _e797 = (*outSize_2)[1u];
                        let _e801 = i_13;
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
                        let _e830 = (*c_16);
                        let _e831 = mode_1;
                        param_218 = _e831;
                        let _e832 = Bc;
                        param_219 = _e832;
                        param_220 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e833 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_218), (&param_219), (&param_220));
                        let _e834 = lt;
                        let _e835 = amt;
                        let _e839 = op;
                        (*c_16) = mix(_e830, _e833, vec3(clamp(((_e834 * (0.3f + (0.55f * _e835))) * _e839), 0f, 1f)));
                        let _e844 = dk;
                        let _e845 = amt;
                        let _e849 = op;
                        let _e852 = (*c_16);
                        (*c_16) = (_e852 * (1f - ((_e844 * (0.3f + (0.45f * _e845))) * _e849)));
                        continue;
                    }
                }
            }
            let _e854 = (*c_16);
            let _e855 = S_2;
            let _e857 = mode_1;
            param_221 = _e857;
            let _e858 = Bc;
            param_222 = _e858;
            param_223 = clamp(_e855, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e859 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_221), (&param_222), (&param_223));
            let _e860 = a_7;
            let _e861 = op;
            (*c_16) = mix(_e854, _e859, vec3(clamp((_e860 * _e861), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e866 = i_13;
            i_13 = (_e866 + 1i);
        }
    }
    let _e868 = (*c_16);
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
    let _e518 = unnamed_2.B_P[61i];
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

    let _e502 = unnamed_2.B_P[61i];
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

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_14: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_2: vec3<f32>;
    var param_224: vec3<f32>;
    var param_225: vec3<f32>;

    let _e498 = textureDimensions(T_dz, 0i);
    let _e503 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e498).x)), f32(bitcast<u32>(vec2<i32>(_e503).y))));
    let _e511 = (*p_5);
    let _e512 = px;
    let _e514 = (_e511 + (_e512 * vec2<f32>(1f, 1f)));
    let _e515 = (*i_14);
    let _e519 = vec3<f32>(_e514.x, _e514.y, f32(_e515));
    let _e525 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e519.x, _e519.y), i32(_e519.z), 0f);
    let _e527 = (*p_5);
    let _e528 = px;
    let _e530 = (_e527 + (_e528 * vec2<f32>(-1f, 1f)));
    let _e531 = (*i_14);
    let _e535 = vec3<f32>(_e530.x, _e530.y, f32(_e531));
    let _e541 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e535.x, _e535.y), i32(_e535.z), 0f);
    let _e544 = (*p_5);
    let _e545 = px;
    let _e547 = (_e544 + (_e545 * vec2<f32>(1f, -1f)));
    let _e548 = (*i_14);
    let _e552 = vec3<f32>(_e547.x, _e547.y, f32(_e548));
    let _e558 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e552.x, _e552.y), i32(_e552.z), 0f);
    let _e561 = (*p_5);
    let _e562 = px;
    let _e564 = (_e561 + (_e562 * vec2<f32>(-1f, -1f)));
    let _e565 = (*i_14);
    let _e569 = vec3<f32>(_e564.x, _e564.y, f32(_e565));
    let _e575 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e569.x, _e569.y), i32(_e569.z), 0f);
    s_2 = (((_e525.xyz + _e541.xyz) + _e558.xyz) + _e575.xyz);
    let _e578 = s_2;
    param_224 = (_e578 * 0.25f);
    let _e580 = dzSp_u0028_vf3_u003b((&param_224));
    param_225 = _e580;
    let _e581 = dzc_u0028_vf3_u003b((&param_225));
    return _e581;
}

fn applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b(cIn: ptr<function, vec3<f32>>, uv_8: ptr<function, vec2<f32>>, fuv_3: ptr<function, vec2<f32>>) -> vec3<f32> {
    var c_17: vec3<f32>;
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
    var phi_3644_: bool;
    var phi_3652_: bool;
    var phi_3660_: bool;

    let _e539 = (*cIn);
    c_17 = _e539;
    let _e542 = unnamed_2.B_P[50i];
    let _e543 = (_e542 > 0f);
    phi_3644_ = _e543;
    if !(_e543) {
        let _e547 = unnamed_2.B_P[60i];
        phi_3644_ = (_e547 > 0f);
    }
    let _e550 = phi_3644_;
    phi_3652_ = _e550;
    if !(_e550) {
        let _e554 = unnamed_2.B_P[63i];
        phi_3652_ = (_e554 > 0f);
    }
    let _e557 = phi_3652_;
    phi_3660_ = _e557;
    if !(_e557) {
        let _e561 = unnamed_2.B_P[67i];
        phi_3660_ = (_e561 > 0f);
    }
    let _e564 = phi_3660_;
    if !(_e564) {
        let _e566 = c_17;
        return _e566;
    }
    let _e569 = unnamed_2.B_P[50i];
    if (_e569 > 0f) {
        let _e573 = unnamed_2.B_P[51i];
        if (_e573 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e577 = unnamed_2.B_P[51i];
            local_4 = floor((_e577 + 0.5f));
        }
        let _e580 = local_4;
        md = _e580;
        let _e582 = (*fuv_3)[0u];
        let _e584 = (*fuv_3)[1u];
        pp = ((vec2<f32>(_e582, (1f - _e584)) - vec2(0.5f)) * 2f);
        let _e590 = c_17;
        lc0_ = dot(_e590, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e592 = md;
        if (_e592 == 3f) {
            let _e596 = unnamed_2.B_P[52i];
            ta = (_e596 * 0.017453292f);
            let _e598 = pp;
            let _e599 = ta;
            let _e602 = ta;
            let _e608 = unnamed_2.B_P[56i];
            dist_2 = abs((dot(_e598, vec2<f32>(-(sin(_e599)), cos(_e602))) - _e608));
            let _e613 = unnamed_2.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e613);
            let _e615 = hw_1;
            let _e616 = hw_1;
            let _e618 = dist_2;
            m_5 = smoothstep(_e615, (_e616 + 0.5f), _e618);
        } else {
            let _e622 = unnamed_2.B_P[54i];
            if (_e622 > 0f) {
                let _e626 = unnamed_2.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e626);
                let _e628 = fr_1;
                let _e629 = fr_1;
                let _e631 = pp;
                let _e637 = unnamed_2.B_P[54i];
                m_5 = mix(1f, smoothstep(_e628, (_e629 + 0.5f), (length(_e631) * 0.7071f)), _e637);
            }
        }
        let _e641 = unnamed_2.B_P[57i];
        if (_e641 > 0f) {
            let _e643 = lc0_;
            let _e647 = unnamed_2.B_P[57i];
            let _e649 = m_5;
            m_5 = (_e649 * mix(1f, smoothstep(0.15f, 0.75f, _e643), _e647));
        } else {
            let _e653 = unnamed_2.B_P[57i];
            if (_e653 < 0f) {
                let _e655 = lc0_;
                let _e660 = unnamed_2.B_P[57i];
                let _e663 = m_5;
                m_5 = (_e663 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e655)), -(_e660)));
            }
        }
        let _e665 = m_5;
        t_1 = (clamp(_e665, 0f, 1f) * 3f);
        let _e668 = t_1;
        if (_e668 <= 1f) {
            let _e670 = c_17;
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
            let _e699 = c_17;
            let _e702 = bl;
            let _e710 = tw;
            bl = mix(_e698, (vec3(1f) - ((vec3(1f) - _e699) * (vec3(1f) - clamp((_e702 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e710)));
        }
        let _e716 = unnamed_2.B_P[53i];
        if (_e716 > 0f) {
            let _e718 = bl;
            let _e721 = unnamed_2.B_P[53i];
            let _e724 = bl;
            let _e728 = tw;
            let _e730 = bl;
            bl = (_e730 + ((((_e718 * _e721) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e724, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e728));
        }
        let _e734 = unnamed_2.B_P[58i];
        if (_e734 > 0f) {
            let _e738 = unnamed_2.B_P[59i];
            param_236 = (_e738 / 360f);
            let _e740 = hue2rgb_u0028_f1_u003b((&param_236));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e740, vec3(0.6f));
            let _e743 = tc;
            let _e745 = tc;
            tc = (_e745 / vec3(dot(_e743, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e748 = bl;
            let _e749 = bl;
            let _e751 = tc;
            let _e755 = unnamed_2.B_P[58i];
            let _e757 = tw;
            bl = mix(_e748, (_e751 * dot(_e749, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e755 * 0.85f) * _e757)));
        }
        let _e761 = bl;
        c_17 = _e761;
    }
    let _e764 = unnamed_2.B_P[60i];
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
        let _e776 = unnamed_2.B_P[60i];
        let _e779 = bw;
        let _e780 = bw;
        let _e784 = unnamed_2.B_P[60i];
        let _e788 = c_17;
        c_17 = (_e788 + ((((_e770 - vec3(_e771)) * _e776) * 1.1f) + (((_e779 * _e780) * _e784) * 0.1f)));
    }
    let _e792 = unnamed_2.B_P[63i];
    if (_e792 > 0f) {
        let _e796 = unnamed_2.B_P[65i];
        if (_e796 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e800 = unnamed_2.B_P[65i];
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
        let _e810 = unnamed_2.B_P[63i];
        g = _e810;
        let _e811 = gm_1;
        if (_e811 == 2f) {
            let _e813 = c_17;
            let _e814 = c_17;
            let _e817 = gb;
            let _e825 = g;
            c_17 = mix(_e813, (vec3(1f) - ((vec3(1f) - _e814) * (vec3(1f) - clamp((_e817 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e825 * 0.85f)));
            let _e829 = c_17;
            let _e830 = gb;
            let _e831 = g;
            c_17 = mix(_e829, _e830, vec3((_e831 * 0.22f)));
            let _e835 = c_17;
            let _e839 = g;
            let _e841 = c_17;
            c_17 = (_e841 + (((vec3(1f) - _e835) * 0.05f) * _e839));
        } else {
            let _e843 = gb;
            let _e844 = gl2_1;
            gc = (_e843 * smoothstep(0.2f, 0.85f, _e844));
            let _e847 = gm_1;
            if (_e847 == 3f) {
                let _e851 = unnamed_2.B_P[66i];
                param_241 = (_e851 / 360f);
                let _e853 = hue2rgb_u0028_f1_u003b((&param_241));
                tc_1 = _e853;
                let _e854 = gc;
                let _e855 = tc_1;
                let _e856 = gl2_1;
                gc = mix(_e854, ((_e855 * smoothstep(0.12f, 0.8f, _e856)) * 1.1f), vec3(0.8f));
            }
            let _e862 = c_17;
            let _e865 = gc;
            let _e866 = g;
            c_17 = (vec3(1f) - ((vec3(1f) - _e862) * (vec3(1f) - clamp((_e865 * _e866), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e874 = c_17;
            let _e875 = gb;
            let _e876 = g;
            c_17 = mix(_e874, _e875, vec3((_e876 * 0.15f)));
        }
    }
    let _e882 = unnamed_2.B_P[67i];
    if (_e882 > 0f) {
        let _e884 = (*uv_8);
        param_242 = _e884;
        param_243 = 4u;
        let _e885 = dzL_u0028_vf2_u003b_u1_u003b((&param_242), (&param_243));
        hb = _e885;
        let _e888 = unnamed_2.B_P[69i];
        param_244 = (_e888 / 360f);
        let _e890 = hue2rgb_u0028_f1_u003b((&param_244));
        let _e891 = hb;
        let _e900 = unnamed_2.B_P[67i];
        let _e903 = c_17;
        c_17 = (_e903 + (((_e890 * (1f - exp((-(dot(_e891, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e900) * 0.95f));
    }
    let _e906 = c_17[0u];
    let _e908 = c_17[1u];
    let _e910 = c_17[2u];
    mxc = max(_e906, max(_e908, _e910));
    let _e913 = mxc;
    if (_e913 > 1.3f) {
        let _e915 = mxc;
        let _e917 = c_17;
        c_17 = (_e917 * (1.3f / _e915));
    }
    let _e919 = c_17;
    return max(_e919, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_18: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_3: vec3<f32>;

    let _e498 = unnamed.FULL[2u];
    if (_e498 == 0u) {
        let _e500 = (*c_18);
        return _e500;
    }
    let _e501 = (*c_18);
    a_9 = abs(_e501.xyz);
    let _e504 = (*c_18);
    let _e507 = a_9;
    let _e513 = a_9;
    let _e516 = a_9;
    l_7 = (sign(_e504.xyz) * select(pow(((_e507 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e513 / vec3(12.92f)), (_e516 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e520 = l_7;
    let _e522 = l_7;
    let _e524 = l_7;
    s_3 = vec3<f32>(dot(_e520, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e522, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e524, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e527 = s_3;
    a_9 = abs(_e527);
    let _e529 = s_3;
    let _e531 = a_9;
    let _e536 = a_9;
    let _e538 = a_9;
    let _e541 = (sign(_e529) * select(((pow(_e531, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e536 * 12.92f), (_e538 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e543 = (*c_18)[3u];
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

    let _e508 = unnamed_2.B_P[62i];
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
    let _e523 = unnamed_2.B_P[62i];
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

fn srgb2p3_u0028_vf3_u003b(c_19: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_8: vec3<f32>;
    var param_247: vec3<f32>;
    var p_6: vec3<f32>;
    var param_248: f32;
    var param_249: f32;
    var param_250: f32;

    let _e499 = (*c_19);
    param_247 = _e499;
    let _e500 = s2lx_u0028_vf3_u003b((&param_247));
    l_8 = _e500;
    let _e501 = l_8;
    let _e503 = l_8;
    let _e505 = l_8;
    p_6 = vec3<f32>(dot(_e501, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e503, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e505, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e509 = p_6[0u];
    param_248 = clamp(_e509, 0f, 1f);
    let _e511 = l2s1_u0028_f1_u003b((&param_248));
    let _e513 = p_6[1u];
    param_249 = clamp(_e513, 0f, 1f);
    let _e515 = l2s1_u0028_f1_u003b((&param_249));
    let _e517 = p_6[2u];
    param_250 = clamp(_e517, 0f, 1f);
    let _e519 = l2s1_u0028_f1_u003b((&param_250));
    return vec3<f32>(_e511, _e515, _e519);
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_10: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e496 = (*x_10);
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
    var param_251: f32;
    var param_252: f32;
    var param_253: f32;
    var dk_1: f32;
    var param_254: f32;
    var param_255: f32;
    var param_256: f32;
    var c_20: vec3<f32>;

    let _e507 = (*cv)[0u];
    let _e510 = (*dO)[0u];
    let _e514 = (*cv)[1u];
    let _e517 = (*dO)[1u];
    de = min(((0.5f * _e507) - abs(_e510)), ((0.5f * _e514) - abs(_e517)));
    let _e521 = (*zoom);
    let _e523 = (*zoom);
    param_251 = (0.7f / _e521);
    param_252 = (1.5f / _e523);
    let _e525 = de;
    param_253 = _e525;
    let _e526 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_251), (&param_252), (&param_253));
    ln = (1f - _e526);
    let _e528 = (*fr_2);
    param_254 = 0.18f;
    param_255 = 0.38f;
    param_256 = dot(_e528.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e531 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_254), (&param_255), (&param_256));
    dk_1 = (1f - _e531);
    let _e533 = (*fr_2);
    let _e535 = ln;
    let _e536 = dk_1;
    c_20 = mix(_e533.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e535 * _e536) * 0.9f)));
    let _e541 = c_20;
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

fn fr_hash12_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e495 = (*p_7)[0u];
    let _e497 = (*p_7)[1u];
    let _e499 = (*p_7)[0u];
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

fn frN_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var i_15: vec2<f32>;
    var f_5: vec2<f32>;
    var a_10: f32;
    var param_257: vec2<f32>;
    var param_258: vec2<f32>;
    var b_5: f32;
    var param_259: vec2<f32>;
    var param_260: vec2<f32>;

    let _e501 = (*p_8);
    i_15 = floor(_e501);
    let _e503 = (*p_8);
    f_5 = fract(_e503);
    let _e505 = f_5;
    let _e506 = f_5;
    let _e508 = f_5;
    f_5 = ((_e505 * _e506) * (vec2(3f) - (_e508 * 2f)));
    let _e513 = i_15;
    param_257 = _e513;
    let _e514 = fr_hash12_u0028_vf2_u003b((&param_257));
    let _e515 = i_15;
    param_258 = (_e515 + vec2<f32>(1f, 0f));
    let _e517 = fr_hash12_u0028_vf2_u003b((&param_258));
    let _e519 = f_5[0u];
    a_10 = mix(_e514, _e517, _e519);
    let _e521 = i_15;
    param_259 = (_e521 + vec2<f32>(0f, 1f));
    let _e523 = fr_hash12_u0028_vf2_u003b((&param_259));
    let _e524 = i_15;
    param_260 = (_e524 + vec2<f32>(1f, 1f));
    let _e526 = fr_hash12_u0028_vf2_u003b((&param_260));
    let _e528 = f_5[0u];
    b_5 = mix(_e523, _e526, _e528);
    let _e530 = a_10;
    let _e531 = b_5;
    let _e533 = f_5[1u];
    return mix(_e530, _e531, _e533);
}

fn frFbm_u0028_vf2_u003b(p_9: ptr<function, vec2<f32>>) -> f32 {
    var s_4: f32;
    var a_11: f32;
    var k_7: i32;
    var param_261: vec2<f32>;

    s_4 = 0f;
    a_11 = 0.5f;
    k_7 = 0i;
    loop {
        let _e497 = k_7;
        if (_e497 < 5i) {
            let _e499 = a_11;
            let _e500 = (*p_9);
            param_261 = _e500;
            let _e501 = frN_u0028_vf2_u003b((&param_261));
            let _e503 = s_4;
            s_4 = (_e503 + (_e499 * _e501));
            let _e505 = (*p_9);
            (*p_9) = ((_e505 * 2.03f) + vec2(17.3f));
            let _e509 = a_11;
            a_11 = (_e509 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e511 = k_7;
            k_7 = (_e511 + 1i);
        }
    }
    let _e513 = s_4;
    return (_e513 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_21: ptr<function, vec3<f32>>) {
    var n_2: f32;

    let _e497 = (*A_1);
    let _e498 = (*a_12);
    let _e500 = (*A_1);
    let _e501 = (*a_12);
    n_2 = ((_e497 + _e498) - (_e500 * _e501));
    let _e504 = (*C);
    let _e505 = (*A_1);
    let _e507 = (*a_12);
    let _e510 = (*c_21);
    let _e511 = (*a_12);
    let _e514 = n_2;
    (*C) = ((((_e504 * _e505) * (1f - _e507)) + (_e510 * _e511)) / vec3(max(_e514, 0.0001f)));
    let _e518 = n_2;
    (*A_1) = _e518;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_8: ptr<function, f32>) -> f32 {
    var param_262: vec2<f32>;

    let _e495 = (*seed_2);
    let _e497 = (*k_8);
    let _e500 = (*k_8);
    param_262 = vec2<f32>(((_e495 * 0.731f) + (_e497 * 7.13f)), (_e500 + 1.7f));
    let _e503 = fr_hash12_u0028_vf2_u003b((&param_262));
    return _e503;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_10: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e496 = (*p_10);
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
    var p_11: vec3<f32>;

    let _e494 = (*h_5);
    p_11 = (abs(((fract((vec3(_e494) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e504 = p_11;
    return clamp(_e504, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, cen_1: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T_2: ptr<function, f32>, st_1: ptr<function, i32>, outSize_4: ptr<function, vec2<f32>>, cv_1: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_12: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_263: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_264: vec2<f32>;
    var param_265: vec2<f32>;
    var param_266: f32;
    var cov_1: f32;
    var param_267: f32;
    var param_268: f32;
    var param_269: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_270: vec2<f32>;
    var param_271: vec2<f32>;
    var param_272: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_9: vec2<f32>;
    var shade: f32;
    var bw_1: f32;
    var ring: f32;
    var param_273: f32;
    var param_274: f32;
    var param_275: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_276: vec2<f32>;
    var param_277: vec2<f32>;
    var param_278: f32;
    var param_279: f32;
    var param_280: f32;
    var param_281: f32;
    var param_282: vec2<f32>;
    var param_283: vec2<f32>;
    var param_284: f32;
    var param_285: vec2<f32>;
    var param_286: vec2<f32>;
    var param_287: f32;
    var param_288: f32;
    var param_289: f32;
    var param_290: f32;
    var sdW: f32;
    var param_291: vec2<f32>;
    var param_292: vec2<f32>;
    var param_293: f32;
    var sh2_: f32;
    var tA: f32;
    var tC: vec3<f32>;
    var i_16: i32;
    var sx: f32;
    var a_13: f32;
    var v_7: vec2<f32>;
    var q_7: vec2<f32>;
    var tw_2: f32;
    var th: f32;
    var zig: f32;
    var ex: f32;
    var inT: f32;
    var param_294: f32;
    var param_295: f32;
    var param_296: f32;
    var hh: f32;
    var param_297: f32;
    var param_298: f32;
    var tc_2: vec3<f32>;
    var param_299: f32;
    var param_300: vec2<f32>;
    var param_301: f32;
    var param_302: f32;
    var param_303: f32;
    var param_304: f32;
    var param_305: vec3<f32>;
    var param_306: f32;
    var param_307: vec3<f32>;
    var v0_: f32;
    var param_308: f32;
    var param_309: f32;
    var v1_: f32;
    var param_310: f32;
    var param_311: f32;
    var v2_: f32;
    var param_312: f32;
    var param_313: f32;
    var v3_: f32;
    var param_314: f32;
    var param_315: f32;
    var v4_: f32;
    var param_316: f32;
    var param_317: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_318: vec2<f32>;
    var param_319: vec2<f32>;
    var sdP: f32;
    var param_320: vec2<f32>;
    var param_321: vec2<f32>;
    var param_322: f32;
    var param_323: f32;
    var param_324: f32;
    var param_325: f32;
    var wv: f32;
    var param_326: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_327: vec2<f32>;
    var param_328: vec2<f32>;
    var param_329: f32;
    var param_330: vec2<f32>;
    var blk: f32;
    var param_331: f32;
    var param_332: f32;
    var param_333: f32;
    var cell_4: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_334: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_335: f32;
    var param_336: f32;
    var param_337: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_338: vec2<f32>;
    var param_339: f32;
    var param_340: f32;
    var param_341: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_342: f32;
    var param_343: f32;
    var v1_1: f32;
    var param_344: f32;
    var param_345: f32;
    var v2_1: f32;
    var param_346: f32;
    var param_347: f32;
    var v3_1: f32;
    var param_348: f32;
    var param_349: f32;
    var v4_1: f32;
    var param_350: f32;
    var param_351: f32;
    var tm: i32;
    var local_10: i32;
    var local_11: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_12: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_352: vec2<f32>;
    var param_353: vec2<f32>;
    var param_354: f32;
    var nP_1: f32;
    var param_355: vec2<f32>;
    var param_356: vec2<f32>;
    var sdP_1: f32;
    var param_357: f32;
    var param_358: f32;
    var param_359: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_360: vec2<f32>;
    var param_361: vec2<f32>;
    var param_362: f32;
    var param_363: vec2<f32>;
    var param_364: vec2<f32>;
    var blk_1: f32;
    var param_365: f32;
    var param_366: f32;
    var param_367: f32;
    var nib: f32;
    var param_368: vec2<f32>;
    var param_369: f32;
    var param_370: f32;
    var param_371: f32;
    var param_372: f32;
    var param_373: f32;
    var param_374: f32;
    var mir: bool;
    var param_375: f32;
    var param_376: f32;
    var run: f32;
    var local_13: f32;
    var txt: f32;
    var h_6: f32;
    var t0_: f32;
    var param_377: i32;
    var param_378: vec2<f32>;
    var param_379: f32;
    var param_380: vec4<f32>;
    var param_381: f32;
    var t2_1: f32;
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
    var param_392: i32;
    var param_393: vec2<f32>;
    var param_394: f32;
    var param_395: vec4<f32>;
    var param_396: f32;
    var r0_: f32;
    var param_397: f32;
    var param_398: f32;
    var r1_: f32;
    var param_399: f32;
    var param_400: f32;
    var r2_: f32;
    var param_401: f32;
    var param_402: f32;
    var r3_: f32;
    var param_403: f32;
    var param_404: f32;
    var r4_1: f32;
    var param_405: f32;
    var param_406: f32;
    var r5_: f32;
    var param_407: f32;
    var param_408: f32;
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
    var param_409: vec2<f32>;
    var param_410: vec2<f32>;
    var param_411: f32;
    var param_412: vec2<f32>;
    var param_413: f32;
    var param_414: f32;
    var param_415: f32;
    var sdB_2: f32;
    var param_416: vec2<f32>;
    var param_417: vec2<f32>;
    var param_418: f32;
    var param_419: vec2<f32>;
    var blk_2: f32;
    var param_420: f32;
    var param_421: f32;
    var param_422: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_17: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_19: f32;
    var ph: f32;
    var param_423: vec2<f32>;
    var pat: f32;
    var param_424: f32;
    var param_425: f32;
    var param_426: f32;
    var param_427: f32;
    var param_428: f32;
    var param_429: f32;
    var nn: f32;
    var param_430: vec2<f32>;
    var g_1: f32;
    var param_431: f32;
    var param_432: f32;
    var param_433: f32;
    var param_434: f32;
    var param_435: f32;
    var param_436: f32;
    var a1_: f32;
    var A_2: f32;
    var C_1: vec3<f32>;
    var param_437: f32;
    var param_438: vec3<f32>;
    var param_439: f32;
    var param_440: vec3<f32>;
    var param_441: f32;
    var param_442: vec3<f32>;
    var param_443: f32;
    var param_444: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc_1: vec2<f32>;
    var dl_2: f32;
    var lk: f32;
    var param_445: f32;
    var param_446: vec3<f32>;
    var param_447: f32;
    var param_448: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_20: vec2<f32>;
    var hq: vec2<f32>;
    var local_21: vec2<f32>;
    var Cq: vec2<f32>;
    var local_22: vec2<f32>;
    var s0_1: f32;
    var param_449: f32;
    var param_450: f32;
    var s1_: f32;
    var param_451: f32;
    var param_452: f32;
    var s2_: f32;
    var param_453: f32;
    var param_454: f32;
    var s3_: f32;
    var param_455: f32;
    var param_456: f32;
    var s4_: f32;
    var param_457: f32;
    var param_458: f32;
    var rP_3: f32;
    var param_459: vec2<f32>;
    var param_460: vec2<f32>;
    var param_461: f32;
    var param_462: f32;
    var param_463: f32;
    var param_464: f32;
    var band_1: f32;
    var pitch: f32;
    var k_9: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_465: vec2<f32>;
    var param_466: vec2<f32>;
    var param_467: f32;
    var inBandZ: f32;
    var param_468: f32;
    var param_469: f32;
    var param_470: f32;
    var mir_1: bool;
    var sw_1: bool;
    var param_471: f32;
    var param_472: f32;
    var h_7: f32;
    var yl: f32;
    var run_1: f32;
    var local_23: f32;
    var top: f32;
    var param_473: i32;
    var param_474: vec2<f32>;
    var param_475: f32;
    var param_476: vec4<f32>;
    var param_477: f32;
    var bot: f32;
    var param_478: i32;
    var param_479: vec2<f32>;
    var param_480: f32;
    var param_481: vec4<f32>;
    var param_482: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_14: f32;
    var rgb_2: vec3<f32>;
    var local_24: vec3<f32>;
    var phi_2592_: bool;
    var phi_2601_: bool;

    let _e887 = (*zoom_2);
    aa = (0.8f / _e887);
    let _e889 = (*dO_1);
    let _e890 = (*cen_1);
    p_12 = (_e889 - _e890);
    let _e894 = unnamed_2.B_P[89i];
    seed_3 = (_e894 * 13.17f);
    let _e898 = unnamed_2.B_P[85i];
    lum = _e898;
    let _e899 = lum;
    let _e906 = unnamed_2.B_P[84i];
    chroma = ((1f - abs(((2f * _e899) - 1f))) * _e906);
    let _e908 = lum;
    let _e910 = chroma;
    let _e913 = unnamed_2.B_P[83i];
    param_263 = (_e913 / 360f);
    let _e915 = fr_hue2rgb_u0028_f1_u003b((&param_263));
    col_1 = clamp((vec3(_e908) + ((_e915 - vec3(0.5f)) * _e910)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e922 = (*hp_1)[0u];
    let _e924 = (*hp_1)[1u];
    mh = min(_e922, _e924);
    let _e928 = unnamed_2.B_P[86i];
    let _e930 = mh;
    rr = ((_e928 * 0.35f) * _e930);
    let _e934 = unnamed_2.B_P[88i];
    rough = _e934;
    let _e935 = p_12;
    param_264 = _e935;
    let _e936 = (*hp_1);
    param_265 = _e936;
    let _e937 = rr;
    param_266 = _e937;
    let _e938 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_264), (&param_265), (&param_266));
    sd = _e938;
    let _e939 = aa;
    param_267 = -(_e939);
    let _e941 = aa;
    param_268 = _e941;
    let _e942 = sd;
    param_269 = _e942;
    let _e943 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_267), (&param_268), (&param_269));
    cov_1 = (1f - _e943);
    let _e945 = col_1;
    fc = _e945;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e946 = p_12;
    let _e947 = (*T_2);
    param_270 = (_e946 + vec2<f32>(0f, (_e947 * 0.1f)));
    let _e951 = (*hp_1);
    param_271 = _e951;
    let _e952 = rr;
    param_272 = _e952;
    let _e953 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
    sdS = _e953;
    let _e956 = unnamed_2.B_P[87i];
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
                let _e997 = p_12;
                let _e999 = (*hp_1);
                qq = (abs(_e997) - _e999);
                let _e1002 = qq[0u];
                let _e1004 = qq[1u];
                if (_e1002 > _e1004) {
                    let _e1007 = p_12[0u];
                    local_9 = vec2<f32>(sign(_e1007), 0f);
                } else {
                    let _e1011 = p_12[1u];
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
                param_273 = (_e1019 - _e1020);
                param_274 = (_e1022 + _e1023);
                let _e1025 = sd;
                param_275 = _e1025;
                let _e1026 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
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
                    let _e1069 = unnamed_2.B_P[86i];
                    let _e1071 = mh;
                    r4_ = ((0.018f * _e1065) + ((_e1069 * 0.3f) * _e1071));
                    let _e1074 = p_12;
                    param_276 = _e1074;
                    let _e1075 = (*hp_1);
                    param_277 = _e1075;
                    let _e1076 = r4_;
                    param_278 = _e1076;
                    let _e1077 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_276), (&param_277), (&param_278));
                    sd = _e1077;
                    let _e1078 = aa;
                    param_279 = -(_e1078);
                    let _e1080 = aa;
                    param_280 = _e1080;
                    let _e1081 = sd;
                    param_281 = _e1081;
                    let _e1082 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_279), (&param_280), (&param_281));
                    cov_1 = (1f - _e1082);
                    let _e1084 = p_12;
                    let _e1085 = (*T_2);
                    param_282 = (_e1084 + vec2<f32>(0f, (_e1085 * 0.1f)));
                    let _e1089 = (*hp_1);
                    param_283 = _e1089;
                    let _e1090 = r4_;
                    param_284 = _e1090;
                    let _e1091 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                    sdS = _e1091;
                    let _e1092 = sd;
                    let _e1095 = (*T_2);
                    let _e1102 = fc;
                    fc = (_e1102 * (1f - (0.2f * exp((-(max(_e1092, 0f)) / max((_e1095 * 0.02f), 1f))))));
                    let _e1106 = unnamed_2.B_P[87i];
                    let _e1108 = sdS;
                    let _e1111 = (*T_2);
                    let _e1118 = fc;
                    fc = (_e1118 * (1f - ((_e1106 * 0.6f) * exp((-(max(_e1108, 0f)) / max((_e1111 * 0.28f), 1f))))));
                } else {
                    let _e1120 = (*st_1);
                    if (_e1120 == 5i) {
                        let _e1122 = rr;
                        let _e1124 = p_12;
                        param_285 = _e1124;
                        let _e1125 = (*hp_1);
                        param_286 = _e1125;
                        param_287 = (_e1122 * 0.5f);
                        let _e1126 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                        sd = _e1126;
                        let _e1127 = aa;
                        param_288 = -(_e1127);
                        let _e1129 = aa;
                        param_289 = _e1129;
                        let _e1130 = sd;
                        param_290 = _e1130;
                        let _e1131 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_288), (&param_289), (&param_290));
                        cov_1 = (1f - _e1131);
                        let _e1133 = p_12;
                        let _e1134 = (*T_2);
                        let _e1136 = (*T_2);
                        param_291 = (_e1133 + vec2<f32>((_e1134 * 0.04f), (_e1136 * 0.1f)));
                        let _e1140 = (*hp_1);
                        param_292 = _e1140;
                        param_293 = 0f;
                        let _e1141 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_291), (&param_292), (&param_293));
                        sdW = _e1141;
                        let _e1144 = unnamed_2.B_P[87i];
                        let _e1147 = sdW;
                        let _e1150 = (*T_2);
                        sh2_ = ((max(_e1144, 0.35f) * 0.6f) * exp((-(max(_e1147, 0f)) / max((_e1150 * 0.3f), 1f))));
                        let _e1156 = col_1;
                        let _e1157 = sh2_;
                        fc = (_e1156 * (1f - _e1157));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_16 = 0i;
                        loop {
                            let _e1160 = i_16;
                            if (_e1160 < 2i) {
                                let _e1162 = i_16;
                                sx = select(1f, -1f, (_e1162 == 0i));
                                let _e1165 = i_16;
                                a_13 = select(-0.7854f, 0.7854f, (_e1165 == 0i));
                                let _e1168 = p_12;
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
                                param_294 = -(_e1228);
                                let _e1242 = aa;
                                param_295 = _e1242;
                                param_296 = max((abs(_e1231) - _e1233), (abs(_e1236) - (_e1238 * 0.5f)));
                                let _e1243 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_294), (&param_295), (&param_296));
                                inT = (1f - _e1243);
                                let _e1245 = seed_3;
                                param_297 = _e1245;
                                param_298 = 1f;
                                let _e1246 = frHv_u0028_f1_u003b_f1_u003b((&param_297), (&param_298));
                                let _e1247 = i_16;
                                hh = fract((_e1246 + (f32(_e1247) * 0.37f)));
                                let _e1252 = hh;
                                param_299 = _e1252;
                                let _e1253 = fr_hue2rgb_u0028_f1_u003b((&param_299));
                                tc_2 = mix(_e1253, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1256 = q_7[0u];
                                let _e1257 = (*T_2);
                                let _e1261 = q_7[1u];
                                let _e1262 = (*T_2);
                                let _e1266 = seed_3;
                                param_300 = (vec2<f32>((_e1256 / (_e1257 * 0.03f)), (_e1261 / (_e1262 * 0.6f))) + vec2(_e1266));
                                let _e1269 = frN_u0028_vf2_u003b((&param_300));
                                let _e1272 = tc_2;
                                tc_2 = (_e1272 * (0.94f + (0.06f * _e1269)));
                                let _e1274 = th;
                                let _e1277 = q_7[1u];
                                param_301 = 0f;
                                param_302 = (_e1274 * 0.5f);
                                param_303 = abs(_e1277);
                                let _e1279 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_301), (&param_302), (&param_303));
                                let _e1282 = tc_2;
                                tc_2 = (_e1282 + vec3((0.05f * (1f - _e1279))));
                                let _e1285 = inT;
                                let _e1287 = tA;
                                param_304 = _e1287;
                                let _e1288 = tC;
                                param_305 = _e1288;
                                param_306 = (_e1285 * 0.8f);
                                let _e1289 = tc_2;
                                param_307 = _e1289;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_304), (&param_305), (&param_306), (&param_307));
                                let _e1290 = param_304;
                                tA = _e1290;
                                let _e1291 = param_305;
                                tC = _e1291;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1292 = i_16;
                                i_16 = (_e1292 + 1i);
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
                            param_308 = _e1303;
                            param_309 = 1f;
                            let _e1304 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                            v0_ = _e1304;
                            let _e1305 = seed_3;
                            param_310 = _e1305;
                            param_311 = 2f;
                            let _e1306 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                            v1_ = _e1306;
                            let _e1307 = seed_3;
                            param_312 = _e1307;
                            param_313 = 3f;
                            let _e1308 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                            v2_ = _e1308;
                            let _e1309 = seed_3;
                            param_314 = _e1309;
                            param_315 = 4f;
                            let _e1310 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                            v3_ = _e1310;
                            let _e1311 = seed_3;
                            param_316 = _e1311;
                            param_317 = 5f;
                            let _e1312 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                            v4_ = _e1312;
                            let _e1313 = (*T_2);
                            let _e1314 = v0_;
                            let _e1319 = unnamed_2.B_P[81i];
                            bk = ((_e1313 * mix(0.45f, 0.95f, _e1314)) * ((0.7f + ((0.6f * _e1319) * 0f)) + 0f));
                            let _e1325 = v3_;
                            let _e1328 = mh;
                            let _e1332 = unnamed_2.B_P[86i];
                            let _e1334 = mh;
                            rP = (((0.004f + (0.03f * _e1325)) * _e1328) + ((_e1332 * 0.3f) * _e1334));
                            let _e1337 = p_12;
                            let _e1338 = (*T_2);
                            let _e1342 = seed_3;
                            param_318 = ((_e1337 / vec2((_e1338 * 0.7f))) + vec2(_e1342));
                            let _e1345 = frFbm_u0028_vf2_u003b((&param_318));
                            let _e1347 = p_12;
                            let _e1348 = (*T_2);
                            let _e1352 = seed_3;
                            param_319 = ((_e1347 / vec2((_e1348 * 0.1f))) + vec2(_e1352));
                            let _e1355 = frN_u0028_vf2_u003b((&param_319));
                            nP = ((_e1345 * 0.65f) + (_e1355 * 0.35f));
                            let _e1358 = p_12;
                            param_320 = _e1358;
                            let _e1359 = (*hp_1);
                            param_321 = _e1359;
                            let _e1360 = rP;
                            param_322 = _e1360;
                            let _e1361 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_320), (&param_321), (&param_322));
                            let _e1362 = nP;
                            let _e1363 = (*T_2);
                            let _e1366 = rough;
                            sdP = (_e1361 + (((_e1362 * _e1363) * 0.05f) * (0.4f + (_e1366 * 1.5f))));
                            let _e1371 = aa;
                            param_323 = -(_e1371);
                            let _e1373 = aa;
                            param_324 = _e1373;
                            let _e1374 = sdP;
                            param_325 = _e1374;
                            let _e1375 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_323), (&param_324), (&param_325));
                            cov_1 = (1f - _e1375);
                            let _e1377 = p_12;
                            let _e1378 = (*T_2);
                            let _e1379 = v1_;
                            let _e1384 = seed_3;
                            param_326 = (((_e1377 / vec2((_e1378 * mix(1.2f, 3f, _e1379)))) + vec2((_e1384 * 1.1f))) + vec2(3f));
                            let _e1390 = frFbm_u0028_vf2_u003b((&param_326));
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
                            let _e1410 = p_12;
                            param_327 = _e1410;
                            param_328 = (_e1406 + vec2(_e1407));
                            let _e1411 = rO;
                            param_329 = _e1411;
                            let _e1412 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                            let _e1413 = wv;
                            let _e1415 = p_12;
                            let _e1416 = (*T_2);
                            let _e1420 = seed_3;
                            param_330 = (((_e1415 / vec2((_e1416 * 0.06f))) + vec2(_e1420)) + vec2(9f));
                            let _e1425 = frN_u0028_vf2_u003b((&param_330));
                            let _e1427 = (*T_2);
                            let _e1430 = rough;
                            sdB = ((_e1412 - _e1413) + ((((_e1425 - 0.5f) * _e1427) * 0.05f) * (0.3f + _e1430)));
                            let _e1434 = aa;
                            param_331 = -(_e1434);
                            let _e1436 = aa;
                            param_332 = _e1436;
                            let _e1437 = sdB;
                            param_333 = _e1437;
                            let _e1438 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                            blk = (1f - _e1438);
                            let _e1440 = (*T_2);
                            cell_4 = max((_e1440 * 0.07f), 1.5f);
                            let _e1443 = (*dO_1);
                            let _e1444 = cell_4;
                            cp = floor((_e1443 / vec2(_e1444)));
                            let _e1448 = cp;
                            let _e1449 = seed_3;
                            param_334 = (_e1448 + vec2((_e1449 * 0.37f)));
                            let _e1453 = fr_hash12_u0028_vf2_u003b((&param_334));
                            sp_2 = _e1453;
                            let _e1454 = sdB;
                            let _e1457 = (*T_2);
                            nearB = exp((-(max(_e1454, 0f)) / (_e1457 * 0.22f)));
                            let _e1461 = rough;
                            param_335 = (0.82f - (0.2f * _e1461));
                            param_336 = 0.97f;
                            let _e1464 = sp_2;
                            param_337 = _e1464;
                            let _e1465 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                            let _e1466 = nearB;
                            let _e1468 = sdB;
                            dotR = ((_e1465 * _e1466) * step(0f, _e1468));
                            let _e1471 = (*dO_1);
                            let _e1472 = cell_4;
                            cf = (fract((_e1471 / vec2(_e1472))) - vec2(0.5f));
                            let _e1478 = dotR;
                            let _e1479 = cf;
                            let _e1481 = cp;
                            param_338 = (_e1481 + vec2(7f));
                            let _e1484 = fr_hash12_u0028_vf2_u003b((&param_338));
                            param_339 = 0.25f;
                            param_340 = 0.5f;
                            param_341 = (length(_e1479) / (0.5f + (0.4f * _e1484)));
                            let _e1488 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_339), (&param_340), (&param_341));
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
                                param_342 = _e1516;
                                param_343 = 1f;
                                let _e1517 = frHv_u0028_f1_u003b_f1_u003b((&param_342), (&param_343));
                                v0_1 = _e1517;
                                let _e1518 = seed_3;
                                param_344 = _e1518;
                                param_345 = 2f;
                                let _e1519 = frHv_u0028_f1_u003b_f1_u003b((&param_344), (&param_345));
                                v1_1 = _e1519;
                                let _e1520 = seed_3;
                                param_346 = _e1520;
                                param_347 = 3f;
                                let _e1521 = frHv_u0028_f1_u003b_f1_u003b((&param_346), (&param_347));
                                v2_1 = _e1521;
                                let _e1522 = seed_3;
                                param_348 = _e1522;
                                param_349 = 4f;
                                let _e1523 = frHv_u0028_f1_u003b_f1_u003b((&param_348), (&param_349));
                                v3_1 = _e1523;
                                let _e1524 = seed_3;
                                param_350 = _e1524;
                                param_351 = 5f;
                                let _e1525 = frHv_u0028_f1_u003b_f1_u003b((&param_350), (&param_351));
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
                                let _e1559 = unnamed_2.B_P[86i];
                                let _e1561 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1552)) * _e1555) + ((_e1559 * 0.3f) * _e1561));
                                let _e1564 = p_12;
                                param_352 = _e1564;
                                let _e1565 = (*hp_1);
                                param_353 = _e1565;
                                let _e1566 = rP_1;
                                param_354 = _e1566;
                                let _e1567 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                sdPh = _e1567;
                                let _e1568 = p_12;
                                let _e1569 = (*T_2);
                                let _e1573 = seed_3;
                                param_355 = ((_e1568 / vec2((_e1569 * 0.5f))) + vec2(_e1573));
                                let _e1576 = frFbm_u0028_vf2_u003b((&param_355));
                                let _e1578 = p_12;
                                let _e1579 = (*T_2);
                                let _e1583 = seed_3;
                                param_356 = ((_e1578 / vec2((_e1579 * 0.08f))) + vec2(_e1583));
                                let _e1586 = frN_u0028_vf2_u003b((&param_356));
                                nP_1 = ((_e1576 * 0.7f) + (_e1586 * 0.3f));
                                let _e1589 = sdPh;
                                let _e1590 = nP_1;
                                let _e1591 = (*T_2);
                                let _e1594 = rough;
                                sdP_1 = (_e1589 + (((_e1590 * _e1591) * 0.07f) * (0.3f + (_e1594 * 1.4f))));
                                let _e1599 = aa;
                                param_357 = -(_e1599);
                                let _e1601 = aa;
                                param_358 = _e1601;
                                let _e1602 = sdP_1;
                                param_359 = _e1602;
                                let _e1603 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_357), (&param_358), (&param_359));
                                cov_1 = (1f - _e1603);
                                let _e1605 = (*hp_1);
                                let _e1606 = bk_1;
                                let _e1607 = bk_1;
                                let _e1608 = bkB;
                                hpB = (_e1605 + vec2<f32>(_e1606, ((_e1607 + _e1608) * 0.5f)));
                                let _e1613 = bk_1;
                                let _e1614 = bkB;
                                cB = vec2<f32>(0f, ((_e1613 - _e1614) * 0.5f));
                                let _e1618 = p_12;
                                let _e1619 = cB;
                                let _e1621 = bk_1;
                                let _e1622 = v3_1;
                                param_360 = (_e1618 - _e1619);
                                let _e1625 = hpB;
                                param_361 = _e1625;
                                param_362 = (_e1621 * mix(0.5f, 1.8f, _e1622));
                                let _e1626 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                sdB_1 = _e1626;
                                let _e1627 = p_12;
                                let _e1628 = (*T_2);
                                let _e1632 = seed_3;
                                param_363 = (((_e1627 / vec2((_e1628 * 0.9f))) + vec2((_e1632 * 1.3f))) + vec2(5f));
                                let _e1638 = frFbm_u0028_vf2_u003b((&param_363));
                                let _e1640 = (*T_2);
                                let _e1643 = rough;
                                let _e1646 = p_12;
                                let _e1647 = (*T_2);
                                let _e1651 = seed_3;
                                param_364 = (((_e1646 / vec2((_e1647 * 0.12f))) + vec2(_e1651)) + vec2(11f));
                                let _e1656 = frN_u0028_vf2_u003b((&param_364));
                                let _e1658 = (*T_2);
                                let _e1662 = sdB_1;
                                sdB_1 = (_e1662 + (((((_e1638 - 0.5f) * _e1640) * 0.22f) * (0.3f + _e1643)) + (((_e1656 - 0.5f) * _e1658) * 0.05f)));
                                let _e1664 = aa;
                                param_365 = -(_e1664);
                                let _e1666 = aa;
                                param_366 = _e1666;
                                let _e1667 = sdB_1;
                                param_367 = _e1667;
                                let _e1668 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_365), (&param_366), (&param_367));
                                blk_1 = (1f - _e1668);
                                let _e1670 = v4_1;
                                let _e1672 = p_12;
                                let _e1673 = (*T_2);
                                let _e1677 = seed_3;
                                param_368 = ((_e1672 / vec2((_e1673 * 0.3f))) + vec2((_e1677 * 2f)));
                                let _e1681 = frN_u0028_vf2_u003b((&param_368));
                                param_369 = mix(0.95f, 0.72f, _e1670);
                                param_370 = 0.94f;
                                param_371 = _e1681;
                                let _e1682 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_369), (&param_370), (&param_371));
                                let _e1683 = (*T_2);
                                param_372 = (-(_e1683) * 0.25f);
                                param_373 = 0f;
                                let _e1686 = sdB_1;
                                param_374 = _e1686;
                                let _e1687 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                nib = (_e1682 * _e1687);
                                let _e1689 = nib;
                                let _e1691 = blk_1;
                                blk_1 = (_e1691 * (1f - _e1689));
                                let _e1693 = col_1;
                                let _e1694 = shadow;
                                let _e1698 = blk_1;
                                fc = mix((_e1693 * (1f - (_e1694 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1698));
                                let _e1701 = seed_3;
                                param_375 = _e1701;
                                param_376 = 6f;
                                let _e1702 = frHv_u0028_f1_u003b_f1_u003b((&param_375), (&param_376));
                                mir = (_e1702 > 0.5f);
                                let _e1704 = mir;
                                if _e1704 {
                                    let _e1706 = (*hp_1)[0u];
                                    let _e1709 = p_12[0u];
                                    local_13 = ((_e1706 * 0.94f) - _e1709);
                                } else {
                                    let _e1712 = p_12[0u];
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
                                    let _e1724 = p_12[1u];
                                    let _e1726 = (*hp_1)[1u];
                                    let _e1727 = bkB;
                                    param_377 = 0i;
                                    param_378 = vec2<f32>(_e1722, (_e1724 + (_e1726 + (_e1727 * 0.36f))));
                                    let _e1732 = h_6;
                                    param_379 = _e1732;
                                    let _e1733 = (*txtW);
                                    param_380 = _e1733;
                                    let _e1734 = (*zoom_2);
                                    param_381 = _e1734;
                                    let _e1735 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t0_ = _e1735;
                                    let _e1736 = run;
                                    let _e1738 = p_12[1u];
                                    let _e1740 = (*hp_1)[1u];
                                    let _e1741 = bkB;
                                    param_382 = 2i;
                                    param_383 = vec2<f32>(_e1736, (_e1738 + (_e1740 + (_e1741 * 0.7f))));
                                    let _e1746 = h_6;
                                    param_384 = _e1746;
                                    let _e1747 = (*txtW);
                                    param_385 = _e1747;
                                    let _e1748 = (*zoom_2);
                                    param_386 = _e1748;
                                    let _e1749 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                    t2_1 = _e1749;
                                    let _e1750 = t0_;
                                    let _e1751 = t2_1;
                                    txt = max(_e1750, _e1751);
                                } else {
                                    let _e1753 = tm;
                                    if (_e1753 == 1i) {
                                        let _e1755 = run;
                                        let _e1757 = p_12[1u];
                                        let _e1759 = (*hp_1)[1u];
                                        let _e1760 = bkB;
                                        let _e1765 = bkB;
                                        param_387 = 0i;
                                        param_388 = vec2<f32>(_e1755, (_e1757 + (_e1759 + (_e1760 * 0.62f))));
                                        param_389 = (_e1765 * 0.24f);
                                        let _e1767 = (*txtW);
                                        param_390 = _e1767;
                                        let _e1768 = (*zoom_2);
                                        param_391 = _e1768;
                                        let _e1769 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                        txt = _e1769;
                                    } else {
                                        let _e1770 = tm;
                                        if (_e1770 == 2i) {
                                            let _e1772 = run;
                                            let _e1774 = p_12[1u];
                                            let _e1776 = (*hp_1)[1u];
                                            let _e1777 = bkB;
                                            let _e1782 = bkB;
                                            param_392 = 2i;
                                            param_393 = vec2<f32>(_e1772, (_e1774 + (_e1776 + (_e1777 * 0.62f))));
                                            param_394 = (_e1782 * 0.24f);
                                            let _e1784 = (*txtW);
                                            param_395 = _e1784;
                                            let _e1785 = (*zoom_2);
                                            param_396 = _e1785;
                                            let _e1786 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_392), (&param_393), (&param_394), (&param_395), (&param_396));
                                            txt = _e1786;
                                        }
                                    }
                                }
                                let _e1787 = fc;
                                let _e1788 = (*txtC);
                                let _e1789 = txt;
                                let _e1790 = blk_1;
                                let _e1793 = p_12[0u];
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
                                    param_397 = _e1815;
                                    param_398 = 1f;
                                    let _e1816 = frHv_u0028_f1_u003b_f1_u003b((&param_397), (&param_398));
                                    r0_ = _e1816;
                                    let _e1817 = seed_3;
                                    param_399 = _e1817;
                                    param_400 = 2f;
                                    let _e1818 = frHv_u0028_f1_u003b_f1_u003b((&param_399), (&param_400));
                                    r1_ = _e1818;
                                    let _e1819 = seed_3;
                                    param_401 = _e1819;
                                    param_402 = 3f;
                                    let _e1820 = frHv_u0028_f1_u003b_f1_u003b((&param_401), (&param_402));
                                    r2_ = _e1820;
                                    let _e1821 = seed_3;
                                    param_403 = _e1821;
                                    param_404 = 4f;
                                    let _e1822 = frHv_u0028_f1_u003b_f1_u003b((&param_403), (&param_404));
                                    r3_ = _e1822;
                                    let _e1823 = seed_3;
                                    param_405 = _e1823;
                                    param_406 = 5f;
                                    let _e1824 = frHv_u0028_f1_u003b_f1_u003b((&param_405), (&param_406));
                                    r4_1 = _e1824;
                                    let _e1825 = seed_3;
                                    param_407 = _e1825;
                                    param_408 = 6f;
                                    let _e1826 = frHv_u0028_f1_u003b_f1_u003b((&param_407), (&param_408));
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
                                    let _e1868 = unnamed_2.B_P[86i];
                                    let _e1870 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1861)) * _e1864) + ((_e1868 * 0.3f) * _e1870));
                                    let _e1873 = p_12;
                                    param_409 = _e1873;
                                    let _e1874 = (*hp_1);
                                    param_410 = _e1874;
                                    let _e1875 = rP_2;
                                    param_411 = _e1875;
                                    let _e1876 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_409), (&param_410), (&param_411));
                                    let _e1877 = p_12;
                                    let _e1878 = (*T_2);
                                    let _e1882 = seed_3;
                                    param_412 = ((_e1877 / vec2((_e1878 * 0.5f))) + vec2(_e1882));
                                    let _e1885 = frFbm_u0028_vf2_u003b((&param_412));
                                    let _e1886 = (*T_2);
                                    let _e1889 = rough;
                                    sdP_2 = (_e1876 + (((_e1885 * _e1886) * 0.03f) * (0.3f + _e1889)));
                                    let _e1893 = aa;
                                    param_413 = -(_e1893);
                                    let _e1895 = aa;
                                    param_414 = _e1895;
                                    let _e1896 = sdP_2;
                                    param_415 = _e1896;
                                    let _e1897 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_413), (&param_414), (&param_415));
                                    cov_1 = (1f - _e1897);
                                    let _e1899 = (*hp_1);
                                    let _e1900 = bk_2;
                                    let _e1903 = rP_2;
                                    let _e1904 = bk_2;
                                    let _e1906 = p_12;
                                    param_416 = _e1906;
                                    param_417 = (_e1899 + vec2(_e1900));
                                    param_418 = (_e1903 + _e1904);
                                    let _e1907 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_416), (&param_417), (&param_418));
                                    let _e1908 = p_12;
                                    let _e1909 = (*T_2);
                                    let _e1913 = seed_3;
                                    param_419 = ((_e1908 / vec2((_e1909 * 0.8f))) + vec2((_e1913 * 1.3f)));
                                    let _e1917 = frFbm_u0028_vf2_u003b((&param_419));
                                    let _e1919 = (*T_2);
                                    let _e1922 = rough;
                                    sdB_2 = (_e1907 + ((((_e1917 - 0.5f) * _e1919) * 0.18f) * (0.3f + _e1922)));
                                    let _e1926 = aa;
                                    param_420 = -(_e1926);
                                    let _e1928 = aa;
                                    param_421 = _e1928;
                                    let _e1929 = sdB_2;
                                    param_422 = _e1929;
                                    let _e1930 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_420), (&param_421), (&param_422));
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
                                    i_17 = 0i;
                                    loop {
                                        let _e1945 = i_17;
                                        if (_e1945 < 2i) {
                                            let _e1947 = sideMode;
                                            let _e1948 = (_e1947 == 1i);
                                            phi_2592_ = _e1948;
                                            if !(_e1948) {
                                                let _e1950 = sideMode;
                                                let _e1952 = i_17;
                                                phi_2592_ = ((_e1950 == 0i) && (_e1952 == 0i));
                                            }
                                            let _e1956 = phi_2592_;
                                            phi_2601_ = _e1956;
                                            if !(_e1956) {
                                                let _e1958 = sideMode;
                                                let _e1960 = i_17;
                                                phi_2601_ = ((_e1958 == 2i) && (_e1960 == 1i));
                                            }
                                            let _e1964 = phi_2601_;
                                            on = _e1964;
                                            let _e1965 = on;
                                            if !(_e1965) {
                                                continue;
                                            }
                                            let _e1967 = i_17;
                                            fi_2 = f32(_e1967);
                                            let _e1969 = i_17;
                                            if (_e1969 == 0i) {
                                                let _e1972 = p_12[0u];
                                                let _e1974 = (*hp_1)[0u];
                                                local_19 = -((_e1972 + _e1974));
                                            } else {
                                                let _e1978 = p_12[0u];
                                                let _e1980 = (*hp_1)[0u];
                                                local_19 = (_e1978 - _e1980);
                                            }
                                            let _e1982 = local_19;
                                            xo = _e1982;
                                            let _e1984 = p_12[1u];
                                            let _e1986 = (*hp_1)[1u];
                                            let _e1988 = per_1;
                                            let _e1990 = seed_3;
                                            let _e1991 = fi_2;
                                            param_423 = vec2<f32>(_e1990, (1f + (_e1991 * 5f)));
                                            let _e1995 = frN_u0028_vf2_u003b((&param_423));
                                            let _e1998 = fi_2;
                                            ph = fract(((((_e1984 + _e1986) / _e1988) + (0.3f * _e1995)) + (_e1998 * 0.37f)));
                                            param_424 = 0.08f;
                                            param_425 = 0.2f;
                                            let _e2002 = ph;
                                            param_426 = _e2002;
                                            let _e2003 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_424), (&param_425), (&param_426));
                                            param_427 = 0.55f;
                                            param_428 = 0.7f;
                                            let _e2004 = ph;
                                            param_429 = _e2004;
                                            let _e2005 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_427), (&param_428), (&param_429));
                                            pat = (_e2003 * (1f - _e2005));
                                            let _e2008 = p_12;
                                            let _e2009 = (*T_2);
                                            let _e2014 = seed_3;
                                            let _e2017 = fi_2;
                                            param_430 = (((_e2008 / vec2(max((_e2009 * 0.15f), 1f))) + vec2(_e2014)) + vec2((_e2017 * 3f)));
                                            let _e2021 = frN_u0028_vf2_u003b((&param_430));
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
                                            param_431 = -(_e2041);
                                            let _e2043 = aa;
                                            param_432 = _e2043;
                                            let _e2044 = xo;
                                            param_433 = _e2044;
                                            let _e2045 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_431), (&param_432), (&param_433));
                                            gOutT = max(_e2039, (_e2040 * _e2045));
                                            let _e2048 = gInT;
                                            let _e2049 = g_1;
                                            let _e2050 = aa;
                                            param_434 = -(_e2050);
                                            let _e2052 = aa;
                                            param_435 = _e2052;
                                            let _e2053 = xo;
                                            param_436 = _e2053;
                                            let _e2054 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_434), (&param_435), (&param_436));
                                            gInT = max(_e2048, ((_e2049 * (1f - _e2054)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2059 = i_17;
                                            i_17 = (_e2059 + 1i);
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
                                    param_437 = _e2080;
                                    let _e2081 = C_1;
                                    param_438 = _e2081;
                                    let _e2082 = a1_;
                                    param_439 = _e2082;
                                    param_440 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_437), (&param_438), (&param_439), (&param_440));
                                    let _e2083 = param_437;
                                    A_2 = _e2083;
                                    let _e2084 = param_438;
                                    C_1 = _e2084;
                                    let _e2085 = A_2;
                                    param_441 = _e2085;
                                    let _e2086 = C_1;
                                    param_442 = _e2086;
                                    let _e2087 = gInT;
                                    param_443 = _e2087;
                                    let _e2088 = gc_1;
                                    param_444 = _e2088;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_441), (&param_442), (&param_443), (&param_444));
                                    let _e2089 = param_441;
                                    A_2 = _e2089;
                                    let _e2090 = param_442;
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
                                        let _e2107 = p_12;
                                        let _e2108 = cc_1;
                                        let _e2111 = mh;
                                        dl_2 = max((length((_e2107 - _e2108)) / (_e2111 * 0.5f)), 0.000001f);
                                        let _e2115 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2115, 1.6f))));
                                        let _e2120 = A_2;
                                        param_445 = _e2120;
                                        let _e2121 = C_1;
                                        param_446 = _e2121;
                                        let _e2122 = lk;
                                        param_447 = _e2122;
                                        let _e2123 = lc;
                                        param_448 = _e2123;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_445), (&param_446), (&param_447), (&param_448));
                                        let _e2124 = param_445;
                                        A_2 = _e2124;
                                        let _e2125 = param_446;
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
                                            let _e2136 = p_12;
                                            local_20 = _e2136.yx;
                                        } else {
                                            let _e2138 = p_12;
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
                                        param_449 = _e2151;
                                        param_450 = 1f;
                                        let _e2152 = frHv_u0028_f1_u003b_f1_u003b((&param_449), (&param_450));
                                        s0_1 = _e2152;
                                        let _e2153 = seed_3;
                                        param_451 = _e2153;
                                        param_452 = 2f;
                                        let _e2154 = frHv_u0028_f1_u003b_f1_u003b((&param_451), (&param_452));
                                        s1_ = _e2154;
                                        let _e2155 = seed_3;
                                        param_453 = _e2155;
                                        param_454 = 3f;
                                        let _e2156 = frHv_u0028_f1_u003b_f1_u003b((&param_453), (&param_454));
                                        s2_ = _e2156;
                                        let _e2157 = seed_3;
                                        param_455 = _e2157;
                                        param_456 = 4f;
                                        let _e2158 = frHv_u0028_f1_u003b_f1_u003b((&param_455), (&param_456));
                                        s3_ = _e2158;
                                        let _e2159 = seed_3;
                                        param_457 = _e2159;
                                        param_458 = 5f;
                                        let _e2160 = frHv_u0028_f1_u003b_f1_u003b((&param_457), (&param_458));
                                        s4_ = _e2160;
                                        let _e2161 = s0_1;
                                        let _e2164 = mh;
                                        let _e2168 = unnamed_2.B_P[86i];
                                        let _e2170 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2161)) * _e2164) + ((_e2168 * 0.3f) * _e2170));
                                        let _e2173 = p_12;
                                        param_459 = _e2173;
                                        let _e2174 = (*hp_1);
                                        param_460 = _e2174;
                                        let _e2175 = rP_3;
                                        param_461 = _e2175;
                                        let _e2176 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_459), (&param_460), (&param_461));
                                        sd = _e2176;
                                        let _e2177 = aa;
                                        param_462 = -(_e2177);
                                        let _e2179 = aa;
                                        param_463 = _e2179;
                                        let _e2180 = sd;
                                        param_464 = _e2180;
                                        let _e2181 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_462), (&param_463), (&param_464));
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
                                        k_9 = floor(((_e2197 / _e2198) + 0.5f));
                                        let _e2203 = pq[0u];
                                        let _e2204 = k_9;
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
                                        param_465 = vec2<f32>(_e2226, _e2227);
                                        let _e2233 = holeHp;
                                        param_466 = _e2233;
                                        param_467 = (_e2229 * mix(0.03f, 0.12f, _e2230));
                                        let _e2234 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_465), (&param_466), (&param_467));
                                        hole = _e2234;
                                        let _e2236 = hq[1u];
                                        let _e2238 = pq[1u];
                                        inBandZ = step(_e2236, abs(_e2238));
                                        let _e2241 = fc;
                                        let _e2242 = aa;
                                        param_468 = -(_e2242);
                                        let _e2244 = aa;
                                        param_469 = _e2244;
                                        let _e2245 = hole;
                                        param_470 = _e2245;
                                        let _e2246 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_468), (&param_469), (&param_470));
                                        let _e2248 = inBandZ;
                                        fc = mix(_e2241, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2246) * _e2248)));
                                        let _e2252 = s4_;
                                        mir_1 = (_e2252 > 0.5f);
                                        let _e2254 = seed_3;
                                        param_471 = _e2254;
                                        param_472 = 6f;
                                        let _e2255 = frHv_u0028_f1_u003b_f1_u003b((&param_471), (&param_472));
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
                                        param_473 = select(0i, 1i, _e2278);
                                        param_474 = vec2<f32>(_e2280, (abs(_e2282) - _e2284));
                                        let _e2287 = h_7;
                                        param_475 = _e2287;
                                        let _e2288 = (*txtW);
                                        param_476 = _e2288;
                                        let _e2289 = (*zoom_2);
                                        param_477 = _e2289;
                                        let _e2290 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        top = _e2290;
                                        let _e2291 = sw_1;
                                        let _e2293 = run_1;
                                        let _e2295 = pq[1u];
                                        let _e2297 = yl;
                                        param_478 = select(1i, 0i, _e2291);
                                        param_479 = vec2<f32>(_e2293, (abs(_e2295) - _e2297));
                                        let _e2300 = h_7;
                                        param_480 = _e2300;
                                        let _e2301 = (*txtW);
                                        param_481 = _e2301;
                                        let _e2302 = (*zoom_2);
                                        param_482 = _e2302;
                                        let _e2303 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482));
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
    var param_483: vec2<f32>;
    var param_484: vec2<f32>;
    var param_485: vec2<f32>;
    var param_486: f32;
    var param_487: i32;
    var param_488: vec2<f32>;
    var param_489: vec2<f32>;
    var param_490: f32;
    var param_491: vec4<f32>;
    var param_492: vec3<f32>;

    let _e508 = (*dO_2);
    param_483 = _e508;
    let _e510 = (*g_2).cen;
    param_484 = _e510;
    let _e512 = (*g_2).hp;
    param_485 = _e512;
    let _e514 = (*g_2).T;
    param_486 = _e514;
    let _e516 = (*g_2).st;
    param_487 = _e516;
    let _e517 = (*outSize_5);
    param_488 = _e517;
    let _e519 = (*g_2).cv;
    param_489 = _e519;
    let _e520 = (*zoom_3);
    param_490 = _e520;
    let _e521 = (*txtW_1);
    param_491 = _e521;
    let _e522 = (*txtC_1);
    param_492 = _e522;
    let _e523 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492));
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
    var param_493: i32;
    var param_494: f32;
    var param_495: bool;
    var scx: f32;
    var scy: f32;
    var local_25: f32;
    var phi_649_: bool;
    var phi_719_: bool;

    let _e504 = (*enabled);
    phi_649_ = _e504;
    if _e504 {
        let _e507 = unnamed_2.B_P[80i];
        phi_649_ = (_e507 > 0.5f);
    }
    let _e510 = phi_649_;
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
    let _e525 = unnamed_2.B_P[82i];
    eq = (_e525 > 0.5f);
    let _e529 = unnamed_2.B_P[80i];
    g_3.st = i32((_e529 + 0.5f));
    let _e534 = (*outSize_6)[0u];
    let _e536 = (*outSize_6)[1u];
    let _e540 = unnamed_2.B_P[81i];
    g_3.T = (min(_e534, _e536) * (0.012f + (0.2f * _e540)));
    let _e546 = (*outSize_6)[1u];
    let _e548 = (*outSize_6)[0u];
    let _e551 = g_3.st;
    param_493 = _e551;
    let _e553 = g_3.T;
    param_494 = _e553;
    param_495 = (_e546 > _e548);
    let _e554 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_493), (&param_494), (&param_495));
    mg = _e554;
    let _e555 = eq;
    if _e555 {
        let _e556 = (*canvasSize);
        g_3.cv = _e556;
        let _e559 = (*canvasSize)[0u];
        let _e560 = (_e559 < 0.5f);
        phi_719_ = _e560;
        if !(_e560) {
            let _e563 = (*canvasSize)[1u];
            phi_719_ = (_e563 < 0.5f);
        }
        let _e566 = phi_719_;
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
    var param_496: vec2<f32>;
    var param_497: vec2<f32>;
    var param_498: bool;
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
    var param_499: vec2<f32>;
    var param_500: FrameGeo;
    var param_501: vec2<f32>;
    var param_502: f32;
    var param_503: vec4<f32>;
    var param_504: vec3<f32>;
    var param_505: vec4<f32>;
    var param_506: vec2<f32>;
    var param_507: vec2<f32>;
    var param_508: f32;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var local_27: vec3<f32>;
    var param_509: vec3<f32>;
    var param_510: vec3<f32>;
    var fo_1: vec3<f32>;
    var local_28: vec3<f32>;
    var param_511: vec3<f32>;
    var param_512: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_513: vec4<f32>;
    var base_1: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var local_29: f32;
    var dv_1: vec2<f32>;
    var ak: f32;
    var ab_1: vec3<f32>;
    var o_2: vec2<f32>;
    var da: vec2<f32>;
    var db: vec2<f32>;
    var ua: vec2<f32>;
    var ub: vec2<f32>;
    var param_514: vec4<f32>;
    var param_515: vec4<f32>;
    var param_516: vec3<f32>;
    var param_517: vec2<f32>;
    var param_518: vec2<f32>;
    var param_519: vec2<f32>;
    var param_520: vec2<f32>;
    var param_521: vec4<f32>;
    var org: vec3<f32>;
    var c_22: vec3<f32>;
    var t_3: vec2<f32>;
    var bl_1: vec3<f32>;
    var param_522: vec4<f32>;
    var param_523: vec4<f32>;
    var param_524: vec4<f32>;
    var param_525: vec4<f32>;
    var lod_10: f32;
    var bl_2: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var param_526: vec3<f32>;
    var param_527: vec2<f32>;
    var param_528: vec2<f32>;
    var texLong: f32;
    var c0_: vec3<f32>;
    var bl_3: vec3<f32>;
    var param_529: vec2<f32>;
    var param_530: f32;
    var param_531: vec2<f32>;
    var param_532: f32;
    var gc_2: vec3<f32>;
    var hb_1: vec3<f32>;
    var param_533: vec2<f32>;
    var param_534: f32;
    var param_535: vec2<f32>;
    var param_536: f32;
    var d0_: vec3<f32>;
    var bd: vec3<f32>;
    var param_537: vec2<f32>;
    var param_538: f32;
    var param_539: vec2<f32>;
    var param_540: f32;
    var lbd: f32;
    var bs: vec3<f32>;
    var scr: vec3<f32>;
    var soft: vec3<f32>;
    var cl0_: vec3<f32>;
    var param_541: vec3<f32>;
    var param_542: vec2<f32>;
    var param_543: i32;
    var param_544: vec2<f32>;
    var param_545: f32;
    var param_546: f32;
    var lunaH: f32;
    var d_2: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_30: f32;
    var w_4: f32;
    var b0_: vec3<f32>;
    var S_3: vec3<f32>;
    var t_4: f32;
    var edge: f32;
    var withLut: bool;
    var riskX: f32;
    var lin_1: vec3<f32>;
    var param_547: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var param_548: vec3<f32>;
    var lc2_: vec3<f32>;
    var param_549: vec3<f32>;
    var param_550: vec2<f32>;
    var param_551: vec2<f32>;
    var param_552: vec2<f32>;
    var risk: f32;
    var param_553: vec3<f32>;
    var param_554: f32;
    var param_555: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_9: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_556: vec3<f32>;
    var param_557: vec3<f32>;
    var param_558: vec3<f32>;
    var param_559: vec3<f32>;
    var param_560: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_561: vec3<f32>;
    var param_562: vec3<f32>;
    var param_563: vec3<f32>;
    var param_564: vec3<f32>;
    var param_565: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_566: vec3<f32>;
    var param_567: f32;
    var g0_: f32;
    var satM: f32;
    var k_10: f32;
    var dk_2: f32;
    var param_568: vec3<f32>;
    var local_31: f32;
    var param_569: vec3<f32>;
    var param_570: vec2<f32>;
    var param_571: f32;
    var param_572: vec2<f32>;
    var param_573: f32;
    var param_574: f32;
    var param_575: f32;
    var hsv: vec3<f32>;
    var param_576: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_610: f32;
    var param_611: f32;
    var param_612: f32;
    var param_613: f32;
    var param_614: f32;
    var param_615: f32;
    var param_616: f32;
    var param_617: vec3<f32>;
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
    var param_618: vec3<f32>;
    var param_619: vec3<f32>;
    var param_620: vec2<f32>;
    var param_621: vec2<f32>;
    var param_622: vec2<f32>;
    var param_623: vec3<f32>;
    var param_624: f32;
    var param_625: vec3<f32>;
    var param_626: vec3<f32>;
    var param_627: f32;
    var param_628: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_629: f32;
    var hc3_: vec3<f32>;
    var param_630: f32;
    var mc3_: vec3<f32>;
    var param_631: f32;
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
    var q_9: vec3<f32>;
    var param_632: f32;
    var param_633: i32;
    var param_634: f32;
    var param_635: i32;
    var param_636: f32;
    var r_7: f32;
    var dq: vec2<f32>;
    var D_2: vec4<f32>;
    var w1_3: f32;
    var w2_1: f32;
    var lt_1: f32;
    var dkk: f32;
    var param_637: vec3<f32>;
    var param_638: vec2<f32>;
    var param_639: i32;
    var param_640: vec2<f32>;
    var param_641: f32;
    var param_642: f32;
    var co_2: vec3<f32>;
    var cf_1: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum_1: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_643: vec2<f32>;
    var param_644: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_645: f32;
    var param_646: f32;
    var param_647: f32;
    var param_648: f32;
    var ampL: f32;
    var param_649: f32;
    var param_650: f32;
    var param_651: f32;
    var param_652: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_653: vec2<f32>;
    var param_654: f32;
    var gmode: f32;
    var local_33: f32;
    var colAmt: f32;
    var amul: f32;
    var local_34: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var pcf: vec3<f32>;
    var param_655: f32;
    var param_656: i32;
    var param_657: f32;
    var param_658: i32;
    var param_659: f32;
    var pcn: vec3<f32>;
    var param_660: f32;
    var param_661: f32;
    var param_662: f32;
    var pc: vec3<f32>;
    var b_6: vec3<f32>;
    var y_6: f32;
    var param_663: vec3<f32>;
    var e_10: f32;
    var param_664: f32;
    var e2_1: f32;
    var param_665: f32;
    var gn: f32;
    var param_666: f32;
    var lit_1: f32;
    var hdr: vec3<f32>;
    var param_667: vec3<f32>;
    var param_668: vec3<f32>;
    var param_669: vec3<f32>;
    var phi_8112_: bool;
    var phi_8277_: bool;
    var phi_8283_: bool;
    var phi_8289_: bool;
    var phi_8305_: bool;
    var phi_8315_: bool;
    var phi_8325_: bool;
    var phi_8335_: bool;
    var phi_8849_: bool;
    var phi_9104_: bool;
    var phi_10221_: bool;
    var phi_10229_: bool;

    let _e832 = gl_GlobalInvocationID_1;
    let _e835 = unnamed.TILE;
    gid = (_e832.xy + _e835.xy);
    let _e840 = unnamed_7.B_X.outW;
    let _e843 = unnamed_7.B_X.outH;
    outSize_7 = vec2<f32>(_e840, _e843);
    let _e847 = unnamed_7.B_X.canvasW;
    let _e850 = unnamed_7.B_X.canvasH;
    let _e854 = unnamed_7.B_X.frOn;
    let _e856 = outSize_7;
    param_496 = _e856;
    param_497 = vec2<f32>(_e847, _e850);
    param_498 = (_e854 > 0.5f);
    let _e857 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_496), (&param_497), (&param_498));
    fg = _e857;
    let _e859 = fg.cv;
    cvSize = _e859;
    let _e861 = gid[0u];
    let _e864 = cvSize[0u];
    let _e865 = (f32(_e861) >= _e864);
    phi_8112_ = _e865;
    if !(_e865) {
        let _e868 = gid[1u];
        let _e871 = cvSize[1u];
        phi_8112_ = (f32(_e868) >= _e871);
    }
    let _e874 = phi_8112_;
    if _e874 {
        return;
    }
    let _e875 = textureDimensions(T_src, 0i);
    let _e880 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e875).x)), f32(bitcast<u32>(vec2<i32>(_e880).y)));
    let _e887 = gid[0u];
    let _e891 = cvSize[0u];
    let _e895 = cvSize[1u];
    let _e898 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e887) + 0.5f) - (0.5f * _e891)), (((0.5f * _e895) - f32(_e898)) - 0.5f));
    let _e904 = fg.on;
    if _e904 {
        let _e905 = dO_3;
        let _e907 = fg.cen;
        let _e910 = fg.sc;
        local_26 = ((_e905 - _e907) / vec2(_e910));
    } else {
        let _e913 = dO_3;
        local_26 = _e913;
    }
    let _e914 = local_26;
    dU = _e914;
    let _e916 = dU[0u];
    let _e918 = dU[1u];
    dP = vec2<f32>(_e916, -(_e918));
    let _e921 = dP;
    let _e924 = unnamed_7.B_X.offX;
    let _e927 = unnamed_7.B_X.offY;
    dd = (_e921 + vec2<f32>(_e924, _e927));
    let _e930 = size_3;
    let _e934 = unnamed_7.B_X.m0_;
    let _e936 = dd[0u];
    let _e940 = unnamed_7.B_X.m1_;
    let _e942 = dd[1u];
    let _e947 = unnamed_7.B_X.m2_;
    let _e949 = dd[0u];
    let _e953 = unnamed_7.B_X.m3_;
    let _e955 = dd[1u];
    sp_3 = ((_e930 * 0.5f) + vec2<f32>(((_e934 * _e936) + (_e940 * _e942)), ((_e947 * _e949) + (_e953 * _e955))));
    let _e960 = sp_3;
    let _e961 = size_3;
    uv_10 = (_e960 / _e961);
    let _e963 = dP;
    let _e964 = outSize_7;
    fuv_5 = ((_e963 / _e964) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e969 = fg.on;
    if _e969 {
        let _e972 = unnamed_7.B_X.ftw0_;
        let _e975 = unnamed_7.B_X.ftw1_;
        let _e978 = unnamed_7.B_X.ftw2_;
        let _e982 = unnamed_7.B_X.ftc0_;
        let _e985 = unnamed_7.B_X.ftc1_;
        let _e988 = unnamed_7.B_X.ftc2_;
        let _e990 = dO_3;
        param_499 = _e990;
        let _e991 = fg;
        param_500 = _e991;
        let _e992 = outSize_7;
        param_501 = _e992;
        param_502 = 1f;
        param_503 = vec4<f32>(_e972, _e975, _e978, 1f);
        param_504 = vec3<f32>(_e982, _e985, _e988);
        let _e993 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_499), (&param_500), (&param_501), (&param_502), (&param_503), (&param_504));
        frL = _e993;
        let _e996 = unnamed_7.B_X.frEdge;
        if (_e996 > 0.5f) {
            let _e998 = frL;
            param_505 = _e998;
            let _e999 = dO_3;
            param_506 = _e999;
            let _e1001 = fg.cv;
            param_507 = _e1001;
            param_508 = 1f;
            let _e1002 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_505), (&param_506), (&param_507), (&param_508));
            frL = _e1002;
        }
    }
    let _e1004 = fuv_5[0u];
    let _e1005 = (_e1004 >= 0f);
    phi_8277_ = _e1005;
    if _e1005 {
        let _e1007 = fuv_5[0u];
        phi_8277_ = (_e1007 <= 1f);
    }
    let _e1010 = phi_8277_;
    phi_8283_ = _e1010;
    if _e1010 {
        let _e1012 = fuv_5[1u];
        phi_8283_ = (_e1012 >= 0f);
    }
    let _e1015 = phi_8283_;
    phi_8289_ = _e1015;
    if _e1015 {
        let _e1017 = fuv_5[1u];
        phi_8289_ = (_e1017 <= 1f);
    }
    let _e1020 = phi_8289_;
    inCrop = _e1020;
    let _e1021 = size_3;
    ep = (vec2(1.5f) / _e1021);
    let _e1024 = inCrop;
    let _e1025 = !(_e1024);
    phi_8305_ = _e1025;
    if !(_e1025) {
        let _e1028 = uv_10[0u];
        let _e1030 = ep[0u];
        phi_8305_ = (_e1028 < -(_e1030));
    }
    let _e1034 = phi_8305_;
    phi_8315_ = _e1034;
    if !(_e1034) {
        let _e1037 = uv_10[1u];
        let _e1039 = ep[1u];
        phi_8315_ = (_e1037 < -(_e1039));
    }
    let _e1043 = phi_8315_;
    phi_8325_ = _e1043;
    if !(_e1043) {
        let _e1046 = uv_10[0u];
        let _e1048 = ep[0u];
        phi_8325_ = (_e1046 > (1f + _e1048));
    }
    let _e1052 = phi_8325_;
    phi_8335_ = _e1052;
    if !(_e1052) {
        let _e1055 = uv_10[1u];
        let _e1057 = ep[1u];
        phi_8335_ = (_e1055 > (1f + _e1057));
    }
    let _e1061 = phi_8335_;
    if _e1061 {
        let _e1063 = fg.on;
        if !(_e1063) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1067 = unnamed_7.B_X.hdr;
            if (_e1067 < 0.5f) {
                let _e1069 = gid;
                let _e1072 = unnamed.TILE;
                let _e1076 = bgc;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1069) - bitcast<vec2<i32>>(_e1072.xy)), _e1076);
            } else {
                let _e1077 = gid;
                let _e1080 = unnamed.TILE;
                let _e1086 = unnamed_7.B_X.r5_;
                if (_e1086 > 0.5f) {
                    let _e1088 = bgc;
                    param_509 = _e1088.xyz;
                    let _e1090 = srgb2p3_u0028_vf3_u003b((&param_509));
                    local_27 = _e1090;
                } else {
                    let _e1091 = bgc;
                    local_27 = _e1091.xyz;
                }
                let _e1093 = local_27;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1077) - bitcast<vec2<i32>>(_e1080.xy)), vec4<f32>(_e1093.x, _e1093.y, _e1093.z, 1f));
                let _e1098 = gid;
                let _e1101 = unnamed.TILE;
                let _e1105 = bgc;
                param_510 = _e1105.xyz;
                let _e1107 = s2l_u0028_vf3_u003b((&param_510));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1098) - bitcast<vec2<i32>>(_e1101.xy)), vec4<f32>(_e1107.x, _e1107.y, _e1107.z, 1f));
            }
            return;
        }
        let _e1112 = frL;
        fo_1 = clamp(_e1112.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1117 = unnamed_7.B_X.hdr;
        if (_e1117 < 0.5f) {
            let _e1119 = gid;
            let _e1122 = unnamed.TILE;
            let _e1126 = fo_1;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1119) - bitcast<vec2<i32>>(_e1122.xy)), vec4<f32>(_e1126.x, _e1126.y, _e1126.z, 1f));
            return;
        }
        let _e1131 = gid;
        let _e1134 = unnamed.TILE;
        let _e1140 = unnamed_7.B_X.r5_;
        if (_e1140 > 0.5f) {
            let _e1142 = fo_1;
            param_511 = _e1142;
            let _e1143 = srgb2p3_u0028_vf3_u003b((&param_511));
            local_28 = _e1143;
        } else {
            let _e1144 = fo_1;
            local_28 = _e1144;
        }
        let _e1145 = local_28;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e1131) - bitcast<vec2<i32>>(_e1134.xy)), vec4<f32>(_e1145.x, _e1145.y, _e1145.z, 1f));
        let _e1150 = gid;
        let _e1153 = unnamed.TILE;
        let _e1157 = fo_1;
        param_512 = _e1157;
        let _e1158 = s2l_u0028_vf3_u003b((&param_512));
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1150) - bitcast<vec2<i32>>(_e1153.xy)), vec4<f32>(_e1158.x, _e1158.y, _e1158.z, 1f));
        return;
    }
    let _e1164 = size_3[0u];
    let _e1166 = size_3[1u];
    maxdim = max(_e1164, _e1166);
    let _e1168 = uv_10;
    let _e1169 = textureSampleLevel(T_src, sLin, _e1168, 0f);
    param_513 = _e1169;
    let _e1170 = srcFix_u0028_vf4_u003b((&param_513));
    wide0_ = _e1170.xyz;
    let _e1172 = wide0_;
    base_1 = clamp(_e1172, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1176 = unnamed_7.B_X.r4_;
    if (_e1176 > 0.5f) {
        let _e1178 = wide0_;
        let _e1179 = base_1;
        let _e1183 = wide0_[0u];
        let _e1185 = wide0_[1u];
        let _e1187 = wide0_[2u];
        wide = (clamp((_e1178 - _e1179), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1183, min(_e1185, _e1187)))));
    }
    let _e1195 = unnamed_7.B_X.r3_;
    if (_e1195 > 0.5f) {
        let _e1197 = uv_10;
        let _e1198 = textureSampleLevel(T_personT, sLin, _e1197, 0f);
        local_29 = _e1198.x;
    } else {
        local_29 = 0f;
    }
    let _e1200 = local_29;
    pmV = _e1200;
    let _e1203 = unnamed_2.B_P[38i];
    if (_e1203 > 0f) {
        let _e1205 = fuv_5;
        dv_1 = (_e1205 - vec2(0.5f));
        let _e1210 = unnamed_2.B_P[38i];
        ak = (_e1210 * 0.012f);
        let _e1212 = base_1;
        ab_1 = _e1212;
        let _e1215 = unnamed_7.B_X.offX;
        let _e1218 = unnamed_7.B_X.offY;
        o_2 = vec2<f32>(_e1215, _e1218);
        let _e1220 = fuv_5;
        let _e1221 = dv_1;
        let _e1222 = ak;
        let _e1227 = outSize_7;
        let _e1229 = o_2;
        da = ((((_e1220 + (_e1221 * _e1222)) - vec2(0.5f)) * _e1227) + _e1229);
        let _e1231 = fuv_5;
        let _e1232 = dv_1;
        let _e1233 = ak;
        let _e1238 = outSize_7;
        let _e1240 = o_2;
        db = ((((_e1231 - (_e1232 * _e1233)) - vec2(0.5f)) * _e1238) + _e1240);
        let _e1242 = size_3;
        let _e1246 = unnamed_7.B_X.m0_;
        let _e1248 = da[0u];
        let _e1252 = unnamed_7.B_X.m1_;
        let _e1254 = da[1u];
        let _e1259 = unnamed_7.B_X.m2_;
        let _e1261 = da[0u];
        let _e1265 = unnamed_7.B_X.m3_;
        let _e1267 = da[1u];
        let _e1272 = size_3;
        ua = (((_e1242 * 0.5f) + vec2<f32>(((_e1246 * _e1248) + (_e1252 * _e1254)), ((_e1259 * _e1261) + (_e1265 * _e1267)))) / _e1272);
        let _e1274 = size_3;
        let _e1278 = unnamed_7.B_X.m0_;
        let _e1280 = db[0u];
        let _e1284 = unnamed_7.B_X.m1_;
        let _e1286 = db[1u];
        let _e1291 = unnamed_7.B_X.m2_;
        let _e1293 = db[0u];
        let _e1297 = unnamed_7.B_X.m3_;
        let _e1299 = db[1u];
        let _e1304 = size_3;
        ub = (((_e1274 * 0.5f) + vec2<f32>(((_e1278 * _e1280) + (_e1284 * _e1286)), ((_e1291 * _e1293) + (_e1297 * _e1299)))) / _e1304);
        let _e1306 = ua;
        let _e1307 = textureSampleLevel(T_src, sLin, _e1306, 0f);
        param_514 = _e1307;
        let _e1308 = srcFix_u0028_vf4_u003b((&param_514));
        ab_1[0u] = clamp(_e1308.x, 0f, 1f);
        let _e1312 = ub;
        let _e1313 = textureSampleLevel(T_src, sLin, _e1312, 0f);
        param_515 = _e1313;
        let _e1314 = srcFix_u0028_vf4_u003b((&param_515));
        ab_1[2u] = clamp(_e1314.z, 0f, 1f);
        let _e1318 = base_1;
        let _e1319 = ab_1;
        let _e1322 = unnamed_2.B_P[39i];
        base_1 = mix(_e1318, _e1319, vec3(_e1322));
    }
    let _e1327 = unnamed_7.B_X.m0_;
    let _e1330 = unnamed_7.B_X.m1_;
    let _e1333 = unnamed_7.B_X.m2_;
    let _e1336 = unnamed_7.B_X.m3_;
    let _e1338 = base_1;
    param_516 = _e1338;
    let _e1339 = uv_10;
    param_517 = _e1339;
    let _e1340 = fuv_5;
    param_518 = _e1340;
    let _e1341 = outSize_7;
    param_519 = _e1341;
    let _e1342 = size_3;
    param_520 = _e1342;
    param_521 = vec4<f32>(_e1327, _e1330, _e1333, _e1336);
    let _e1343 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521));
    base_1 = _e1343;
    let _e1344 = base_1;
    org = _e1344;
    let _e1345 = base_1;
    c_22 = _e1345;
    let _e1348 = unnamed_2.B_P[6i];
    if (_e1348 > 0f) {
        let _e1351 = outSize_7[0u];
        let _e1353 = outSize_7[1u];
        let _e1357 = unnamed_7.B_X.grainScale;
        let _e1363 = unnamed_7.B_X.grainScale;
        let _e1364 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1351, _e1353) * _e1357) / 1600f))) / (_e1364 * _e1363));
        let _e1368 = uv_10;
        let _e1370 = t_3[0u];
        let _e1373 = textureSampleLevel(T_src, sLin, (_e1368 + vec2<f32>(_e1370, 0f)), 0f);
        param_522 = _e1373;
        let _e1374 = srcFix_u0028_vf4_u003b((&param_522));
        let _e1377 = uv_10;
        let _e1379 = t_3[0u];
        let _e1382 = textureSampleLevel(T_src, sLin, (_e1377 - vec2<f32>(_e1379, 0f)), 0f);
        param_523 = _e1382;
        let _e1383 = srcFix_u0028_vf4_u003b((&param_523));
        let _e1387 = uv_10;
        let _e1389 = t_3[1u];
        let _e1392 = textureSampleLevel(T_src, sLin, (_e1387 + vec2<f32>(0f, _e1389)), 0f);
        param_524 = _e1392;
        let _e1393 = srcFix_u0028_vf4_u003b((&param_524));
        let _e1397 = uv_10;
        let _e1399 = t_3[1u];
        let _e1402 = textureSampleLevel(T_src, sLin, (_e1397 - vec2<f32>(0f, _e1399)), 0f);
        param_525 = _e1402;
        let _e1403 = srcFix_u0028_vf4_u003b((&param_525));
        bl_1 = ((((clamp(_e1374.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1383.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1393.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1403.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1408 = c_22;
        let _e1409 = bl_1;
        let _e1413 = unnamed_2.B_P[6i];
        let _e1416 = c_22;
        c_22 = (_e1416 + (((_e1408 - _e1409) * _e1413) * 2f));
    }
    let _e1420 = unnamed_2.B_P[7i];
    if (abs(_e1420) > 0.001f) {
        let _e1423 = maxdim;
        lod_10 = clamp(log2((_e1423 / 120f)), 2f, 9f);
        let _e1427 = uv_10;
        let _e1428 = lod_10;
        let _e1431 = unnamed_7.B_X.blurScale;
        let _e1434 = textureSampleLevel(T_blurT, sLin, _e1427, max((_e1428 - _e1431), 0f));
        bl_2 = clamp(_e1434.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1437 = c_22;
        lb = dot(_e1437, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1439 = bl_2;
        lbl = dot(_e1439, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1441 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1441, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1449 = lb;
        let _e1450 = lbl;
        let _e1454 = unnamed_2.B_P[7i];
        let _e1457 = mm;
        let _e1459 = c_22;
        c_22 = (_e1459 + vec3(((((_e1449 - _e1450) * _e1454) * 1.6f) * _e1457)));
    }
    let _e1464 = unnamed_7.B_X.r0_;
    if (_e1464 > 0.5f) {
        let _e1466 = c_22;
        param_526 = _e1466;
        let _e1467 = uv_10;
        param_527 = _e1467;
        let _e1468 = fuv_5;
        param_528 = _e1468;
        let _e1469 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_526), (&param_527), (&param_528));
        c_22 = _e1469;
    }
    let _e1472 = unnamed_2.B_P[20i];
    let _e1473 = (_e1472 > 0f);
    phi_8849_ = _e1473;
    if !(_e1473) {
        let _e1477 = unnamed_2.B_P[26i];
        phi_8849_ = (_e1477 > 0f);
    }
    let _e1480 = phi_8849_;
    if _e1480 {
        let _e1481 = maxdim;
        texLong = _e1481;
        let _e1484 = unnamed_2.B_P[20i];
        if (_e1484 > 0f) {
            let _e1486 = c_22;
            c0_ = _e1486;
            let _e1487 = texLong;
            let _e1490 = unnamed_2.B_P[21i];
            let _e1496 = uv_10;
            param_529 = _e1496;
            param_530 = clamp(log2((_e1487 * (0.012f + (0.05f * _e1490)))), 2f, 9f);
            let _e1497 = size_3;
            param_531 = _e1497;
            let _e1500 = unnamed_7.B_X.blurScale;
            param_532 = _e1500;
            let _e1501 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_529), (&param_530), (&param_531), (&param_532));
            bl_3 = _e1501;
            let _e1502 = bl_3;
            let _e1503 = bl_3;
            gc_2 = (_e1502 * smoothstep(0.2f, 0.85f, dot(_e1503, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1507 = c_22;
            let _e1510 = gc_2;
            let _e1513 = unnamed_2.B_P[20i];
            c_22 = (vec3(1f) - ((vec3(1f) - _e1507) * (vec3(1f) - clamp(((_e1510 * _e1513) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1522 = c_22;
            let _e1523 = bl_3;
            let _e1526 = unnamed_2.B_P[20i];
            c_22 = mix(_e1522, _e1523, vec3((_e1526 * 0.18f)));
            let _e1530 = c0_;
            let _e1531 = c_22;
            let _e1534 = unnamed_2.B_P[22i];
            c_22 = mix(_e1530, _e1531, vec3(_e1534));
        }
        let _e1539 = unnamed_2.B_P[26i];
        if (_e1539 > 0f) {
            let _e1541 = texLong;
            let _e1544 = unnamed_2.B_P[27i];
            let _e1550 = uv_10;
            param_533 = _e1550;
            param_534 = clamp(log2((_e1541 * (0.012f + (0.036f * _e1544)))), 2f, 9f);
            let _e1551 = size_3;
            param_535 = _e1551;
            let _e1554 = unnamed_7.B_X.blurScale;
            param_536 = _e1554;
            let _e1555 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_533), (&param_534), (&param_535), (&param_536));
            hb_1 = _e1555;
            let _e1556 = hb_1;
            let _e1562 = unnamed_2.B_P[26i];
            let _e1566 = unnamed_2.B_P[28i];
            let _e1569 = c_22;
            c_22 = (_e1569 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1556, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1562) * _e1566) * 0.6f));
        }
    }
    let _e1573 = unnamed_2.B_P[23i];
    if (_e1573 > 0f) {
        let _e1575 = c_22;
        d0_ = _e1575;
        let _e1576 = maxdim;
        let _e1579 = unnamed_2.B_P[24i];
        let _e1585 = uv_10;
        param_537 = _e1585;
        param_538 = clamp(log2((_e1576 * (0.01f + (0.075f * _e1579)))), 2f, 9f);
        let _e1586 = size_3;
        param_539 = _e1586;
        let _e1589 = unnamed_7.B_X.blurScale;
        param_540 = _e1589;
        let _e1590 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_537), (&param_538), (&param_539), (&param_540));
        bd = _e1590;
        let _e1591 = bd;
        lbd = dot(_e1591, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1593 = lbd;
        let _e1595 = bd;
        let _e1598 = unnamed_2.B_P[23i];
        let _e1605 = unnamed_2.B_P[23i];
        bs = (mix(vec3(_e1593), _e1595, vec3((1f + (0.3f * _e1598)))) * (1f + (0.45f * _e1605)));
        let _e1609 = c_22;
        let _e1612 = bs;
        let _e1615 = unnamed_2.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1609) * (vec3(1f) - clamp((_e1612 * (0.85f * _e1615)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1624 = c_22;
        let _e1625 = bd;
        let _e1628 = unnamed_2.B_P[23i];
        soft = mix(_e1624, _e1625, vec3((0.62f * _e1628)));
        let _e1632 = scr;
        let _e1633 = soft;
        c_22 = mix(_e1632, _e1633, vec3(0.45f));
        let _e1636 = c_22;
        let _e1637 = c_22;
        let _e1642 = unnamed_2.B_P[23i];
        c_22 = mix(_e1636, vec3(dot(_e1637, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1642)));
        let _e1646 = d0_;
        let _e1647 = c_22;
        let _e1650 = unnamed_2.B_P[25i];
        c_22 = mix(_e1646, _e1647, vec3(_e1650));
    }
    let _e1656 = unnamed_3.B_LY[0i][0u];
    if (_e1656 > 0.5f) {
        let _e1658 = c_22;
        param_541 = _e1658;
        let _e1659 = fuv_5;
        param_542 = _e1659;
        param_543 = 0i;
        let _e1660 = outSize_7;
        param_544 = _e1660;
        let _e1663 = unnamed_7.B_X.dustLod;
        param_545 = _e1663;
        let _e1664 = pmV;
        param_546 = _e1664;
        let _e1665 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_541), (&param_542), (&param_543), (&param_544), (&param_545), (&param_546));
        cl0_ = _e1665;
        let _e1666 = cl0_;
        let _e1667 = c_22;
        let _e1669 = org;
        org = (_e1669 + (_e1666 - _e1667));
        let _e1671 = cl0_;
        c_22 = _e1671;
    }
    lunaH = 0f;
    let _e1674 = unnamed_7.B_X.mnR;
    if (_e1674 > 0f) {
        let _e1676 = sp_3;
        let _e1679 = unnamed_7.B_X.mnX;
        let _e1682 = unnamed_7.B_X.mnY;
        let _e1684 = size_3;
        let _e1690 = unnamed_7.B_X.mnR;
        let _e1691 = maxdim;
        d_2 = (length((_e1676 - (vec2<f32>(_e1679, _e1682) * _e1684))) / (_e1690 * _e1691));
        let _e1694 = wide0_;
        y0_ = dot(clamp(_e1694, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1697 = d_2;
        let _e1700 = unnamed_7.B_X.mnHalo;
        let _e1703 = (_e1697 < (1.35f + (1.6f * _e1700)));
        phi_9104_ = _e1703;
        if _e1703 {
            let _e1704 = y0_;
            let _e1707 = unnamed_7.B_X.mnRing;
            phi_9104_ = (_e1704 > _e1707);
        }
        let _e1710 = phi_9104_;
        if _e1710 {
            let _e1713 = unnamed_7.B_X.mnLow;
            let _e1716 = unnamed_7.B_X.mnRing;
            gap = max((_e1713 - _e1716), 0.001f);
            let _e1721 = unnamed_7.B_X.mnT;
            let _e1724 = unnamed_7.B_X.mnLow;
            let _e1727 = unnamed_7.B_X.mnMid;
            let _e1731 = unnamed_7.B_X.mnK;
            let _e1736 = unnamed_7.B_X.mnRing;
            let _e1737 = gap;
            low = max((_e1721 * pow((_e1724 / _e1727), _e1731)), (_e1736 + (0.08f * _e1737)));
            let _e1741 = y0_;
            let _e1744 = unnamed_7.B_X.mnLow;
            if (_e1741 > _e1744) {
                let _e1748 = unnamed_7.B_X.mnT;
                let _e1749 = y0_;
                let _e1752 = unnamed_7.B_X.mnMid;
                let _e1756 = unnamed_7.B_X.mnK;
                let _e1759 = low;
                local_30 = max((_e1748 * pow((_e1749 / _e1752), _e1756)), _e1759);
            } else {
                let _e1763 = unnamed_7.B_X.mnRing;
                let _e1764 = y0_;
                let _e1767 = unnamed_7.B_X.mnRing;
                let _e1769 = low;
                let _e1772 = unnamed_7.B_X.mnRing;
                let _e1775 = gap;
                local_30 = (_e1763 + (((_e1764 - _e1767) * (_e1769 - _e1772)) / _e1775));
            }
            let _e1778 = local_30;
            y1_ = _e1778;
            let _e1781 = unnamed_7.B_X.mnHalo;
            let _e1784 = d_2;
            let _e1789 = unnamed_2.B_P[50i];
            let _e1796 = unnamed_2.B_P[23i];
            let _e1799 = unnamed_2.B_P[25i];
            w_4 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e1781)), _e1784)) * (1f - clamp((_e1789 * 8f), 0f, 1f))) * (1f - clamp((_e1796 * _e1799), 0f, 1f)));
            let _e1804 = y1_;
            let _e1805 = y0_;
            let _e1808 = w_4;
            let _e1811 = c_22;
            c_22 = (_e1811 * (1f + (((_e1804 / _e1805) - 1f) * _e1808)));
            let _e1813 = wide0_;
            b0_ = clamp(_e1813, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1817 = unnamed_7.B_X.mnRing;
            let _e1820 = unnamed_7.B_X.mnSkyR;
            let _e1823 = unnamed_7.B_X.mnSkyR;
            let _e1828 = unnamed_7.B_X.mnSkyB;
            let _e1834 = unnamed_7.B_X.mnSkyB;
            S_3 = (vec3<f32>(_e1820, (((1f - (0.2126f * _e1823)) - (0.0722f * _e1828)) / 0.7152f), _e1834) * _e1817);
            let _e1837 = y0_;
            let _e1840 = unnamed_7.B_X.mnRing;
            let _e1842 = gap;
            t_4 = ((_e1837 - _e1840) / _e1842);
            let _e1846 = unnamed_7.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1846 > 0f));
            let _e1849 = S_3;
            let _e1850 = b0_;
            let _e1851 = S_3;
            let _e1853 = y1_;
            let _e1856 = unnamed_7.B_X.mnRing;
            let _e1858 = y0_;
            let _e1861 = unnamed_7.B_X.mnRing;
            let _e1866 = b0_;
            let _e1867 = y1_;
            let _e1868 = y0_;
            let _e1872 = w_4;
            let _e1873 = t_4;
            let _e1876 = y0_;
            let _e1879 = unnamed_7.B_X.mnLow;
            let _e1883 = unnamed_7.B_X.mnMid;
            let _e1886 = unnamed_7.B_X.mnLow;
            let _e1888 = gap;
            let _e1895 = edge;
            let _e1897 = edge;
            let _e1898 = d_2;
            let _e1902 = c_22;
            c_22 = (_e1902 + (((_e1849 + ((_e1850 - _e1851) * ((_e1853 - _e1856) / (_e1858 - _e1861)))) - (_e1866 * (_e1867 / _e1868))) * (((_e1872 * smoothstep(0f, 0.3f, _e1873)) * (1f - smoothstep(0f, 1f, ((_e1876 - _e1879) / max((_e1883 - _e1886), (0.35f * _e1888)))))) * smoothstep((_e1895 - 0.11f), _e1897, _e1898))));
            let _e1904 = w_4;
            let _e1907 = unnamed_7.B_X.mnDim;
            let _e1909 = t_4;
            lunaH = ((_e1904 * _e1907) * min(_e1909, 1f));
        }
    }
    let _e1914 = unnamed_7.B_X.lutAmt;
    withLut = (_e1914 > 0f);
    let _e1918 = unnamed_2.B_P[17i];
    let _e1921 = unnamed_2.B_P[19i];
    let _e1925 = unnamed_2.B_P[29i];
    let _e1929 = unnamed_2.B_P[34i];
    let _e1934 = unnamed_2.B_P[26i];
    let _e1938 = unnamed_2.B_P[28i];
    let _e1943 = unnamed_2.B_P[20i];
    let _e1947 = unnamed_2.B_P[22i];
    let _e1952 = unnamed_2.B_P[23i];
    let _e1956 = unnamed_2.B_P[25i];
    riskX = (((((_e1918 * _e1921) + ((0.5f * _e1925) * _e1929)) + ((0.4f * _e1934) * _e1938)) + ((0.3f * _e1943) * _e1947)) + ((0.25f * _e1952) * _e1956));
    let _e1959 = c_22;
    param_547 = _e1959;
    let _e1960 = toLin22_u0028_vf3_u003b((&param_547));
    lin_1 = _e1960;
    let _e1963 = unnamed_2.B_P[0i];
    let _e1965 = lin_1;
    lin_1 = (_e1965 * exp2(_e1963));
    let _e1969 = unnamed_2.B_P[8i];
    let _e1973 = lin_1[0u];
    lin_1[0u] = (_e1973 * (1f + (_e1969 * 0.3f)));
    let _e1978 = unnamed_2.B_P[8i];
    let _e1982 = lin_1[2u];
    lin_1[2u] = (_e1982 * (1f - (_e1978 * 0.3f)));
    let _e1987 = unnamed_2.B_P[9i];
    let _e1991 = lin_1[1u];
    lin_1[1u] = (_e1991 * (1f - (_e1987 * 0.15f)));
    let _e1996 = unnamed_2.B_P[9i];
    let _e2000 = lin_1[0u];
    lin_1[0u] = (_e2000 * (1f + (_e1996 * 0.05f)));
    let _e2005 = unnamed_2.B_P[9i];
    let _e2009 = lin_1[2u];
    lin_1[2u] = (_e2009 * (1f + (_e2005 * 0.05f)));
    let _e2014 = unnamed_7.B_X.r1_;
    if (_e2014 > 0.5f) {
        let _e2016 = uv_10;
        let _e2017 = textureSampleLevel(T_maskT, sLin, _e2016, 0f);
        mk = _e2017;
        let _e2020 = unnamed_7.B_X.r1_;
        if (_e2020 > 1.5f) {
            let _e2022 = org;
            vv_1 = (_e2022 * 0.5f);
            let _e2024 = vv_1;
            let _e2026 = mk[2u];
            vv_1 = mix(_e2024, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e2026 * 0.75f), 0f, 0.75f)));
            let _e2031 = vv_1;
            let _e2033 = mk[0u];
            vv_1 = mix(_e2031, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e2033 * 0.9f), 0f, 0.9f)));
            let _e2038 = vv_1;
            let _e2040 = mk[1u];
            vv_1 = mix(_e2038, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e2040 * 0.9f), 0f, 0.9f)));
            let _e2047 = unnamed_7.B_X.hdr;
            if (_e2047 < 0.5f) {
                let _e2049 = gid;
                let _e2052 = unnamed.TILE;
                let _e2056 = vv_1;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2049) - bitcast<vec2<i32>>(_e2052.xy)), vec4<f32>(_e2056.x, _e2056.y, _e2056.z, 1f));
            } else {
                let _e2061 = gid;
                let _e2064 = unnamed.TILE;
                let _e2068 = vv_1;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e2061) - bitcast<vec2<i32>>(_e2064.xy)), vec4<f32>(_e2068.x, _e2068.y, _e2068.z, 1f));
                let _e2073 = gid;
                let _e2076 = unnamed.TILE;
                let _e2080 = vv_1;
                param_548 = _e2080;
                let _e2081 = s2l_u0028_vf3_u003b((&param_548));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e2073) - bitcast<vec2<i32>>(_e2076.xy)), vec4<f32>(_e2081.x, _e2081.y, _e2081.z, 1f));
            }
            return;
        }
        let _e2087 = mk[1u];
        let _e2090 = lin_1;
        lin_1 = (_e2090 * exp2((-2.2f * _e2087)));
        let _e2092 = lin_1;
        lc2_ = clamp(_e2092, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2094 = lc2_;
        let _e2098 = mk[0u];
        let _e2105 = lc2_;
        let _e2107 = lin_1;
        lin_1 = (_e2107 + ((vec3(1f) - pow((vec3(1f) - _e2094), vec3((1f + (1.9f * _e2098))))) - _e2105));
    }
    let _e2109 = withLut;
    if !(_e2109) {
        let _e2113 = unnamed_2.B_P[17i];
        if (_e2113 > 0f) {
            let _e2115 = lin_1;
            param_549 = _e2115;
            let _e2116 = fuv_5;
            param_550 = _e2116;
            let _e2117 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_549), (&param_550));
            lin_1 = _e2117;
        }
        let _e2120 = unnamed_2.B_P[29i];
        if (_e2120 > 0f) {
            let _e2122 = fuv_5;
            param_551 = _e2122;
            let _e2123 = outSize_7;
            param_552 = _e2123;
            let _e2124 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_551), (&param_552));
            let _e2127 = unnamed_2.B_P[34i];
            let _e2129 = lin_1;
            lin_1 = (_e2129 + (_e2124 * _e2127));
        }
    }
    let _e2133 = unnamed_2.B_P[0i];
    let _e2136 = withLut;
    let _e2137 = riskX;
    risk = clamp(((0.35f * max(_e2133, 0f)) + select(_e2137, 0f, _e2136)), 0f, 1f);
    let _e2141 = risk;
    if (_e2141 > 0f) {
        let _e2143 = risk;
        let _e2146 = lin_1;
        param_553 = _e2146;
        param_554 = (1f - (0.45f * _e2143));
        let _e2147 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_553), (&param_554));
        lin_1 = _e2147;
    }
    let _e2148 = lin_1;
    param_555 = _e2148;
    let _e2149 = toSrgb22_u0028_vf3_u003b((&param_555));
    c_22 = _e2149;
    let _e2152 = unnamed_2.B_P[4i];
    wp = (1f - (_e2152 * 0.2f));
    let _e2157 = unnamed_2.B_P[5i];
    bp = (-(_e2157) * 0.1f);
    let _e2160 = c_22;
    let _e2161 = bp;
    let _e2164 = wp;
    let _e2165 = bp;
    c_22 = ((_e2160 - vec3(_e2161)) / vec3((_e2164 - _e2165)));
    let _e2169 = c_22;
    l_9 = dot(_e2169, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2171 = l_9;
    sm_1 = pow(clamp((1f - _e2171), 0f, 1f), 2f);
    let _e2175 = l_9;
    hm = pow(clamp(_e2175, 0f, 1f), 2f);
    let _e2180 = unnamed_2.B_P[3i];
    let _e2182 = sm_1;
    let _e2184 = c_22;
    c_22 = (_e2184 + vec3(((_e2180 * 0.3f) * _e2182)));
    let _e2189 = unnamed_2.B_P[2i];
    let _e2191 = hm;
    let _e2193 = c_22;
    c_22 = (_e2193 + vec3(((_e2189 * 0.3f) * _e2191)));
    let _e2196 = c_22;
    c_22 = max(_e2196, vec3<f32>(0f, 0f, 0f));
    let _e2200 = unnamed_7.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2200, 0.25f, 0.7f), 0.6f);
    let _e2203 = c_22;
    cc_2 = clamp(_e2203, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2205 = cc_2;
    let _e2207 = pv;
    let _e2210 = cc_2;
    let _e2211 = pv;
    let _e2215 = pv;
    let _e2221 = pv;
    let _e2223 = cc_2;
    param_556 = _e2223;
    param_557 = vec3(_e2221);
    let _e2224 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_556), (&param_557));
    param_558 = vec3<f32>(0f, 0f, 0f);
    param_559 = vec3<f32>(1f, 1f, 1f);
    param_560 = _e2224;
    let _e2225 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_558), (&param_559), (&param_560));
    tt_5 = mix(((_e2205 * 0.5f) / vec3(_e2207)), (vec3(0.5f) + (((_e2210 - vec3(_e2211)) * 0.5f) / vec3((1f - _e2215)))), _e2225);
    let _e2227 = tt_5;
    let _e2228 = tt_5;
    let _e2230 = tt_5;
    ss = ((_e2227 * _e2228) * (vec3(3f) - (_e2230 * 2f)));
    let _e2235 = ss;
    let _e2237 = pv;
    let _e2239 = pv;
    let _e2240 = ss;
    let _e2244 = pv;
    let _e2249 = ss;
    param_561 = _e2249;
    param_562 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2250 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_561), (&param_562));
    param_563 = vec3<f32>(0f, 0f, 0f);
    param_564 = vec3<f32>(1f, 1f, 1f);
    param_565 = _e2250;
    let _e2251 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_563), (&param_564), (&param_565));
    sc_4 = mix(((_e2235 * 2f) * _e2237), (vec3(_e2239) + (((_e2240 - vec3(0.5f)) * 2f) * (1f - _e2244))), _e2251);
    let _e2253 = c_22;
    let _e2254 = sc_4;
    let _e2257 = unnamed_2.B_P[1i];
    c_22 = mix(_e2253, _e2254, vec3(clamp(_e2257, 0f, 1f)));
    let _e2263 = unnamed_2.B_P[1i];
    if (_e2263 < 0f) {
        let _e2265 = c_22;
        let _e2266 = pv;
        let _e2270 = pv;
        let _e2271 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2265 - vec3(_e2266))) / vec3(max(_e2270, (1f - _e2271)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2279 = c_22;
        let _e2280 = pv;
        let _e2284 = unnamed_2.B_P[1i];
        let _e2287 = w_5;
        c_22 = mix(_e2279, vec3(_e2280), (_e2287 * (-(_e2284) * 0.5f)));
    }
    let _e2292 = unnamed_2.B_P[15i];
    if (_e2292 > 0f) {
        let _e2296 = unnamed_2.B_P[15i];
        kn = (1f - (0.5f * pow(_e2296, 0.7f)));
        let _e2300 = c_22;
        let _e2301 = kn;
        over = max((_e2300 - vec3(_e2301)), vec3<f32>(0f, 0f, 0f));
        let _e2305 = c_22;
        let _e2306 = over;
        let _e2308 = kn;
        let _e2310 = over;
        let _e2311 = kn;
        c_22 = ((_e2305 - _e2306) + (tanh((_e2310 / vec3((1f - _e2311)))) * (1f - _e2308)));
    }
    let _e2318 = withLut;
    if !(_e2318) {
        let _e2322 = unnamed_2.B_P[14i];
        if (_e2322 > 0f) {
            let _e2324 = c_22;
            param_566 = _e2324;
            let _e2327 = unnamed_7.B_X.imgBlack;
            param_567 = _e2327;
            let _e2328 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_566), (&param_567));
            c_22 = _e2328;
        }
    }
    let _e2329 = c_22;
    g0_ = dot(_e2329, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2332 = c_22[0u];
    let _e2334 = c_22[1u];
    let _e2336 = c_22[2u];
    let _e2340 = c_22[0u];
    let _e2342 = c_22[1u];
    let _e2344 = c_22[2u];
    satM = (max(_e2332, max(_e2334, _e2336)) - min(_e2340, min(_e2342, _e2344)));
    let _e2350 = unnamed_2.B_P[10i];
    let _e2354 = unnamed_2.B_P[11i];
    let _e2355 = satM;
    k_10 = ((1f + _e2350) * (1f + (_e2354 * (1f - clamp((_e2355 * 1.5f), 0f, 1f)))));
    let _e2362 = k_10;
    dk_2 = (_e2362 - 1f);
    let _e2364 = dk_2;
    if (_e2364 > 0f) {
        let _e2366 = g0_;
        let _e2370 = g0_;
        let _e2375 = dk_2;
        dk_2 = (_e2375 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2366))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2370)))));
    }
    let _e2377 = dk_2;
    k_10 = (1f + _e2377);
    let _e2379 = g0_;
    let _e2381 = c_22;
    let _e2382 = k_10;
    c_22 = max(mix(vec3(_e2379), _e2381, vec3(_e2382)), vec3<f32>(0f, 0f, 0f));
    let _e2386 = withLut;
    if !(_e2386) {
        let _e2390 = unnamed_2.B_P[17i];
        if (_e2390 > 0f) {
            let _e2392 = c_22;
            param_568 = _e2392;
            let _e2393 = flashBurn_u0028_vf3_u003b((&param_568));
            c_22 = _e2393;
        }
    }
    let _e2396 = unnamed_7.B_X.r2_;
    if (_e2396 > 0.5f) {
        let _e2398 = uv_10;
        let _e2399 = textureSampleLevel(T_maskT, sLin, _e2398, 0f);
        local_31 = _e2399.z;
    } else {
        local_31 = 0f;
    }
    let _e2401 = c_22;
    param_569 = _e2401;
    let _e2402 = uv_10;
    param_570 = _e2402;
    let _e2405 = unnamed_7.B_X.skinGain;
    param_571 = _e2405;
    let _e2406 = size_3;
    param_572 = _e2406;
    let _e2409 = unnamed_7.B_X.blurScale;
    param_573 = _e2409;
    let _e2412 = unnamed_7.B_X.r2_;
    param_574 = _e2412;
    let _e2413 = local_31;
    param_575 = _e2413;
    let _e2414 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_569), (&param_570), (&param_571), (&param_572), (&param_573), (&param_574), (&param_575));
    c_22 = _e2414;
    let _e2417 = unnamed_7.B_X.hslAny;
    if (_e2417 > 0.5f) {
        let _e2419 = c_22;
        param_576 = clamp(_e2419, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2421 = rgb2hsv_u0028_vf3_u003b((&param_576));
        hsv = _e2421;
        let _e2423 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2423);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2426 = hsv[0u];
        param_577 = _e2426;
        param_578 = 0f;
        let _e2429 = unnamed_2.B_P[90i];
        param_579 = _e2429;
        let _e2432 = unnamed_2.B_P[98i];
        param_580 = _e2432;
        let _e2435 = unnamed_2.B_P[106i];
        param_581 = _e2435;
        let _e2436 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_577), (&param_578), (&param_579), (&param_580), (&param_581));
        let _e2437 = d_3;
        d_3 = (_e2437 + _e2436);
        let _e2440 = hsv[0u];
        param_582 = _e2440;
        param_583 = 30f;
        let _e2443 = unnamed_2.B_P[91i];
        param_584 = _e2443;
        let _e2446 = unnamed_2.B_P[99i];
        param_585 = _e2446;
        let _e2449 = unnamed_2.B_P[107i];
        param_586 = _e2449;
        let _e2450 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_582), (&param_583), (&param_584), (&param_585), (&param_586));
        let _e2451 = d_3;
        d_3 = (_e2451 + _e2450);
        let _e2454 = hsv[0u];
        param_587 = _e2454;
        param_588 = 60f;
        let _e2457 = unnamed_2.B_P[92i];
        param_589 = _e2457;
        let _e2460 = unnamed_2.B_P[100i];
        param_590 = _e2460;
        let _e2463 = unnamed_2.B_P[108i];
        param_591 = _e2463;
        let _e2464 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_587), (&param_588), (&param_589), (&param_590), (&param_591));
        let _e2465 = d_3;
        d_3 = (_e2465 + _e2464);
        let _e2468 = hsv[0u];
        param_592 = _e2468;
        param_593 = 120f;
        let _e2471 = unnamed_2.B_P[93i];
        param_594 = _e2471;
        let _e2474 = unnamed_2.B_P[101i];
        param_595 = _e2474;
        let _e2477 = unnamed_2.B_P[109i];
        param_596 = _e2477;
        let _e2478 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_592), (&param_593), (&param_594), (&param_595), (&param_596));
        let _e2479 = d_3;
        d_3 = (_e2479 + _e2478);
        let _e2482 = hsv[0u];
        param_597 = _e2482;
        param_598 = 180f;
        let _e2485 = unnamed_2.B_P[94i];
        param_599 = _e2485;
        let _e2488 = unnamed_2.B_P[102i];
        param_600 = _e2488;
        let _e2491 = unnamed_2.B_P[110i];
        param_601 = _e2491;
        let _e2492 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_597), (&param_598), (&param_599), (&param_600), (&param_601));
        let _e2493 = d_3;
        d_3 = (_e2493 + _e2492);
        let _e2496 = hsv[0u];
        param_602 = _e2496;
        param_603 = 240f;
        let _e2499 = unnamed_2.B_P[95i];
        param_604 = _e2499;
        let _e2502 = unnamed_2.B_P[103i];
        param_605 = _e2502;
        let _e2505 = unnamed_2.B_P[111i];
        param_606 = _e2505;
        let _e2506 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_602), (&param_603), (&param_604), (&param_605), (&param_606));
        let _e2507 = d_3;
        d_3 = (_e2507 + _e2506);
        let _e2510 = hsv[0u];
        param_607 = _e2510;
        param_608 = 280f;
        let _e2513 = unnamed_2.B_P[96i];
        param_609 = _e2513;
        let _e2516 = unnamed_2.B_P[104i];
        param_610 = _e2516;
        let _e2519 = unnamed_2.B_P[112i];
        param_611 = _e2519;
        let _e2520 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_607), (&param_608), (&param_609), (&param_610), (&param_611));
        let _e2521 = d_3;
        d_3 = (_e2521 + _e2520);
        let _e2524 = hsv[0u];
        param_612 = _e2524;
        param_613 = 320f;
        let _e2527 = unnamed_2.B_P[97i];
        param_614 = _e2527;
        let _e2530 = unnamed_2.B_P[105i];
        param_615 = _e2530;
        let _e2533 = unnamed_2.B_P[113i];
        param_616 = _e2533;
        let _e2534 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_612), (&param_613), (&param_614), (&param_615), (&param_616));
        let _e2535 = d_3;
        d_3 = (_e2535 + _e2534);
        let _e2538 = hsv[0u];
        let _e2540 = d_3[0u];
        let _e2541 = sw_2;
        hsv[0u] = fract((_e2538 + (((_e2540 * _e2541) * 30f) / 360f)));
        let _e2549 = hsv[1u];
        let _e2551 = d_3[1u];
        let _e2552 = sw_2;
        hsv[1u] = clamp((_e2549 * (1f + (_e2551 * _e2552))), 0f, 1f);
        let _e2559 = hsv[2u];
        let _e2561 = d_3[2u];
        let _e2562 = sw_2;
        hsv[2u] = clamp((_e2559 * (1f + ((_e2561 * _e2562) * 0.5f))), 0f, 1f);
        let _e2569 = hsv;
        param_617 = _e2569;
        let _e2570 = hsv2rgb_u0028_vf3_u003b((&param_617));
        c_22 = _e2570;
    }
    let _e2571 = withLut;
    if _e2571 {
        let _e2572 = c_22;
        q_8 = ((clamp(_e2572, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2577 = q_8;
        let _e2578 = textureSampleLevel(T_lut, sLin, _e2577, 0f);
        lc_1 = _e2578.xyz;
        let _e2580 = c_22;
        let _e2581 = lc_1;
        let _e2582 = c_22;
        let _e2586 = unnamed_7.B_X.lutAmt;
        o_3 = (_e2580 + ((_e2581 - _e2582) * _e2586));
        let _e2591 = unnamed_7.B_X.lutAmt;
        if (_e2591 > 1f) {
            let _e2593 = o_3;
            yo = dot(_e2593, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2595 = c_22;
            let _e2596 = c_22;
            cc_3 = (_e2595 - vec3(dot(_e2596, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2600 = o_3;
            let _e2601 = yo;
            co = (_e2600 - vec3(_e2601));
            let _e2604 = cc_3;
            n_3 = length(_e2604);
            let _e2606 = n_3;
            if (_e2606 > 0.00001f) {
                let _e2608 = cc_3;
                let _e2609 = n_3;
                u_1 = (_e2608 / vec3(_e2609));
                let _e2612 = lc_1;
                let _e2613 = lc_1;
                let _e2617 = u_1;
                pf = min(dot((_e2612 - vec3(dot(_e2613, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2617), 0f);
                let _e2620 = co;
                let _e2621 = u_1;
                po = dot(_e2620, _e2621);
                let _e2623 = po;
                let _e2624 = pf;
                if (_e2623 < _e2624) {
                    let _e2626 = pf;
                    let _e2627 = po;
                    let _e2629 = u_1;
                    let _e2631 = co;
                    co = (_e2631 + (_e2629 * (_e2626 - _e2627)));
                }
            }
            let _e2633 = yo;
            let _e2634 = co;
            o_3 = (vec3(_e2633) + _e2634);
        }
        let _e2637 = o_3;
        c_22 = clamp(_e2637, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2639 = riskX;
        if (_e2639 > 0f) {
            let _e2641 = c_22;
            param_618 = _e2641;
            let _e2642 = toLin22_u0028_vf3_u003b((&param_618));
            l2_ = _e2642;
            let _e2645 = unnamed_2.B_P[17i];
            if (_e2645 > 0f) {
                let _e2647 = l2_;
                param_619 = _e2647;
                let _e2648 = fuv_5;
                param_620 = _e2648;
                let _e2649 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_619), (&param_620));
                l2_ = _e2649;
            }
            let _e2652 = unnamed_2.B_P[29i];
            if (_e2652 > 0f) {
                let _e2654 = fuv_5;
                param_621 = _e2654;
                let _e2655 = outSize_7;
                param_622 = _e2655;
                let _e2656 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_621), (&param_622));
                let _e2659 = unnamed_2.B_P[34i];
                let _e2661 = l2_;
                l2_ = (_e2661 + (_e2656 * _e2659));
            }
            let _e2663 = riskX;
            let _e2667 = l2_;
            param_623 = _e2667;
            param_624 = (1f - (0.45f * min(_e2663, 1f)));
            let _e2668 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_623), (&param_624));
            param_625 = _e2668;
            let _e2669 = toSrgb22_u0028_vf3_u003b((&param_625));
            c_22 = _e2669;
        }
        let _e2672 = unnamed_2.B_P[14i];
        if (_e2672 > 0f) {
            let _e2674 = c_22;
            param_626 = _e2674;
            let _e2677 = unnamed_7.B_X.imgBlack;
            param_627 = _e2677;
            let _e2678 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_626), (&param_627));
            c_22 = _e2678;
        }
        let _e2681 = unnamed_2.B_P[17i];
        if (_e2681 > 0f) {
            let _e2683 = c_22;
            param_628 = _e2683;
            let _e2684 = flashBurn_u0028_vf3_u003b((&param_628));
            c_22 = _e2684;
        }
    }
    let _e2687 = unnamed_2.B_P[75i];
    let _e2688 = (_e2687 > 0f);
    phi_10221_ = _e2688;
    if !(_e2688) {
        let _e2692 = unnamed_2.B_P[77i];
        phi_10221_ = (_e2692 > 0f);
    }
    let _e2695 = phi_10221_;
    phi_10229_ = _e2695;
    if !(_e2695) {
        let _e2699 = unnamed_2.B_P[79i];
        phi_10229_ = (_e2699 > 0f);
    }
    let _e2702 = phi_10229_;
    if _e2702 {
        let _e2703 = c_22;
        c_22 = max(_e2703, vec3<f32>(0f, 0f, 0f));
        let _e2705 = c_22;
        lq = dot(clamp(_e2705, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2708 = lq;
        shM = pow(clamp((1f - _e2708), 0f, 1f), 1.4f);
        let _e2712 = lq;
        hiM = pow(clamp(_e2712, 0f, 1f), 1.4f);
        let _e2715 = lq;
        mdM = (1f - abs(((2f * _e2715) - 1f)));
        let _e2720 = mdM;
        let _e2721 = mdM;
        let _e2723 = mdM;
        mdM = ((_e2720 * _e2721) * (3f - (2f * _e2723)));
        let _e2729 = unnamed_2.B_P[74i];
        param_629 = (_e2729 / 360f);
        let _e2731 = hue2rgb_u0028_f1_u003b((&param_629));
        sc3_ = _e2731;
        let _e2734 = unnamed_2.B_P[76i];
        param_630 = (_e2734 / 360f);
        let _e2736 = hue2rgb_u0028_f1_u003b((&param_630));
        hc3_ = _e2736;
        let _e2739 = unnamed_2.B_P[78i];
        param_631 = (_e2739 / 360f);
        let _e2741 = hue2rgb_u0028_f1_u003b((&param_631));
        mc3_ = _e2741;
        let _e2742 = c_22;
        let _e2743 = sc3_;
        let _e2748 = unnamed_2.B_P[75i];
        let _e2750 = shM;
        let _e2757 = hc3_;
        let _e2762 = unnamed_2.B_P[77i];
        let _e2764 = hiM;
        let _e2771 = mc3_;
        let _e2776 = unnamed_2.B_P[79i];
        let _e2778 = mdM;
        ct = (((_e2742 * (vec3(1f) + ((_e2743 - vec3(1f)) * min(((_e2748 * 0.9f) * _e2750), 1f)))) * (vec3(1f) + ((_e2757 - vec3(1f)) * min(((_e2762 * 0.4f) * _e2764), 1f)))) * (vec3(1f) + ((_e2771 - vec3(1f)) * min(((_e2776 * 0.7f) * _e2778), 1f))));
        let _e2785 = ct;
        let _e2786 = c_22;
        let _e2788 = ct;
        c_22 = (_e2785 * min((dot(_e2786, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2788, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2796 = unnamed_7.B_X.capOn;
    if (_e2796 > 0.5f) {
        let _e2798 = org;
        lo_1 = dot(_e2798, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2800 = c_22;
        lc_2 = dot(_e2800, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2802 = c_22;
        let _e2803 = lc_2;
        cn3_ = (_e2802 - vec3(_e2803));
        let _e2806 = org;
        let _e2807 = lo_1;
        co_1 = length((_e2806 - vec3(_e2807)));
        let _e2811 = cn3_;
        cn = length(_e2811);
        let _e2813 = cn;
        if (_e2813 > 0.0001f) {
            let _e2815 = lc_2;
            lq_1 = clamp(_e2815, 0f, 1f);
            let _e2817 = lq_1;
            let _e2820 = lq_1;
            let _e2826 = unnamed_7.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2817)) * clamp((_e2820 / 0.4f), 0.2f, 1f)) * _e2826);
            let _e2828 = co_1;
            let _e2831 = unnamed_7.B_X.capY;
            let _e2833 = budget;
            allow = ((_e2828 * _e2831) + _e2833);
            let _e2835 = cn;
            let _e2836 = allow;
            xq = (_e2835 / _e2836);
            let _e2838 = xq;
            if (_e2838 < 0.7f) {
                let _e2840 = xq;
                local_32 = _e2840;
            } else {
                let _e2841 = xq;
                local_32 = (0.7f + (0.3f * tanh(((_e2841 - 0.7f) / 0.3f))));
            }
            let _e2847 = local_32;
            yq = _e2847;
            let _e2848 = lc_2;
            let _e2849 = cn3_;
            let _e2850 = yq;
            let _e2851 = allow;
            let _e2853 = cn;
            c_22 = (vec3(_e2848) + (_e2849 * ((_e2850 * _e2851) / _e2853)));
        }
    }
    let _e2860 = unnamed_7.B_X.curveOn;
    if (_e2860 > 0.5f) {
        let _e2862 = c_22;
        q_9 = clamp(_e2862, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2865 = q_9[0u];
        param_632 = _e2865;
        let _e2866 = tbl_u0028_f1_u003b((&param_632));
        param_633 = 256i;
        let _e2868 = q_9[1u];
        param_634 = _e2868;
        let _e2869 = tbl_1_u0028_i1_u003b_f1_u003b((&param_633), (&param_634));
        param_635 = 512i;
        let _e2871 = q_9[2u];
        param_636 = _e2871;
        let _e2872 = tbl_1_u0028_i1_u003b_f1_u003b((&param_635), (&param_636));
        c_22 = vec3<f32>(_e2866, _e2869, _e2872);
    }
    let _e2874 = fuv_5;
    r_7 = (length((_e2874 - vec2(0.5f))) * 1.4142f);
    let _e2881 = unnamed_2.B_P[16i];
    let _e2883 = r_7;
    let _e2887 = c_22;
    c_22 = (_e2887 * (1f + ((_e2881 * 0.8f) * smoothstep(0.25f, 1f, _e2883))));
    let _e2891 = unnamed_2.B_P[35i];
    if (_e2891 > 0f) {
        let _e2894 = fuv_5[0u];
        let _e2896 = fuv_5[1u];
        let _e2899 = outSize_7;
        let _e2902 = outSize_7[0u];
        let _e2904 = outSize_7[1u];
        dq = ((vec2<f32>(_e2894, (1f - _e2896)) * _e2899) / vec2(max(_e2902, _e2904)));
        let _e2908 = dq;
        let _e2911 = unnamed_7.B_X.dustLod;
        let _e2912 = textureSampleLevel(T_dustT, sDust, _e2908, _e2911);
        D_2 = _e2912;
        let _e2915 = unnamed_2.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2915);
        let _e2919 = unnamed_2.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2919);
        let _e2922 = D_2[0u];
        let _e2923 = w1_3;
        let _e2926 = D_2[1u];
        let _e2927 = w2_1;
        lt_1 = clamp(((_e2922 * _e2923) + (_e2926 * _e2927)), 0f, 1f);
        let _e2932 = D_2[2u];
        let _e2933 = w1_3;
        let _e2936 = D_2[3u];
        let _e2937 = w2_1;
        dkk = clamp(((_e2932 * _e2933) + (_e2936 * _e2937)), 0f, 1f);
        let _e2941 = c_22;
        let _e2942 = lt_1;
        let _e2945 = unnamed_2.B_P[35i];
        let _e2951 = unnamed_2.B_P[36i];
        c_22 = mix(_e2941, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2942 * (0.3f + (0.55f * _e2945))) * _e2951)));
        let _e2955 = dkk;
        let _e2958 = unnamed_2.B_P[35i];
        let _e2964 = unnamed_2.B_P[36i];
        let _e2967 = c_22;
        c_22 = (_e2967 * (1f - ((_e2955 * (0.3f + (0.45f * _e2958))) * _e2964)));
    }
    let _e2972 = unnamed_3.B_LY[0i][0u];
    if (_e2972 > 0.5f) {
        let _e2974 = c_22;
        param_637 = _e2974;
        let _e2975 = fuv_5;
        param_638 = _e2975;
        param_639 = 1i;
        let _e2976 = outSize_7;
        param_640 = _e2976;
        let _e2979 = unnamed_7.B_X.dustLod;
        param_641 = _e2979;
        let _e2980 = pmV;
        param_642 = _e2980;
        let _e2981 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_637), (&param_638), (&param_639), (&param_640), (&param_641), (&param_642));
        c_22 = _e2981;
    }
    let _e2984 = unnamed_7.B_X.r4_;
    if (_e2984 > 0.5f) {
        let _e2986 = org;
        let _e2987 = org;
        co_2 = (_e2986 - vec3(dot(_e2987, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2991 = c_22;
        cf_1 = clamp(_e2991, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2993 = cf_1;
        let _e2995 = cf_1;
        cf_1 = (_e2995 - vec3(dot(_e2993, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2998 = cf_1;
        let _e2999 = co_2;
        let _e3001 = co_2;
        let _e3002 = co_2;
        keep = clamp((dot(_e2998, _e2999) / max(dot(_e3001, _e3002), 0.0001f)), 0f, 1f);
        let _e3007 = keep;
        let _e3010 = unnamed_7.B_X.r0_;
        let _e3016 = unnamed_2.B_P[23i];
        let _e3019 = unnamed_2.B_P[25i];
        let _e3024 = wide;
        wide = (_e3024 * ((_e3007 * select(1f, 0f, (_e3010 > 0.5f))) * (1f - clamp((_e3016 * _e3019), 0f, 1f))));
    }
    let _e3028 = unnamed_2.B_P[40i];
    if (_e3028 > 0f) {
        let _e3030 = c_22;
        cg = clamp(_e3030, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3032 = cg;
        lum_1 = dot(_e3032, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3034 = dU;
        let _e3035 = outSize_7;
        let _e3040 = unnamed_7.B_X.grainScale;
        posFull = ((_e3034 + (_e3035 * 0.5f)) * _e3040);
        let _e3042 = posFull;
        param_643 = (_e3042 / vec2(1024f));
        let _e3047 = unnamed_7.B_X.grainLod;
        param_644 = _e3047;
        let _e3048 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_643), (&param_644));
        gt = _e3048;
        let _e3050 = gt[0u];
        g3_ = vec3(_e3050);
        let _e3054 = unnamed_2.B_P[43i];
        if (_e3054 > 0f) {
            let _e3058 = unnamed_2.B_P[43i];
            let _e3062 = gt[0u];
            let _e3067 = unnamed_2.B_P[43i];
            let _e3069 = gt;
            g3_ = ((vec3(_e3062) * sqrt((1f - _e3058))) + (_e3069.yzw * sqrt(_e3067)));
        }
        let _e3073 = lum_1;
        param_645 = _e3073;
        let _e3074 = grainCurve_u0028_f1_u003b((&param_645));
        let _e3077 = cg[0u];
        param_646 = _e3077;
        let _e3078 = grainCurve_u0028_f1_u003b((&param_646));
        let _e3080 = cg[1u];
        param_647 = _e3080;
        let _e3081 = grainCurve_u0028_f1_u003b((&param_647));
        let _e3083 = cg[2u];
        param_648 = _e3083;
        let _e3084 = grainCurve_u0028_f1_u003b((&param_648));
        curve = mix(vec3(_e3074), vec3<f32>(_e3078, _e3081, _e3084), vec3(0.85f));
        let _e3090 = unnamed_7.B_X.refLong;
        ampL = clamp(pow((_e3090 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e3094 = g3_;
        let _e3095 = curve;
        let _e3099 = unnamed_2.B_P[40i];
        let _e3101 = ampL;
        let _e3105 = unnamed_7.B_X.grainGain;
        let _e3107 = lum_1;
        param_649 = _e3107;
        let _e3110 = unnamed_2.B_P[47i];
        param_650 = _e3110;
        let _e3113 = unnamed_2.B_P[48i];
        param_651 = _e3113;
        let _e3116 = unnamed_2.B_P[49i];
        param_652 = _e3116;
        let _e3117 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_649), (&param_650), (&param_651), (&param_652));
        let _e3120 = c_22;
        c_22 = (_e3120 + ((_e3094 * _e3095) * ((((_e3099 * 0.117f) * _e3101) * _e3105) * _e3117)));
    }
    let _e3124 = unnamed_2.B_P[71i];
    if (_e3124 > 0f) {
        let _e3126 = c_22;
        cg_1 = clamp(_e3126, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3128 = cg_1;
        lum_2 = dot(_e3128, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3130 = dU;
        let _e3131 = outSize_7;
        let _e3136 = unnamed_7.B_X.grainScale;
        posFull_1 = ((_e3130 + (_e3131 * 0.5f)) * _e3136);
        let _e3138 = posFull_1;
        param_653 = (_e3138 / vec2(1024f));
        let _e3143 = unnamed_7.B_X.dzGrainLod;
        param_654 = _e3143;
        let _e3144 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_653), (&param_654));
        gt_1 = _e3144;
        let _e3147 = unnamed_2.B_P[73i];
        if (_e3147 < 0.5f) {
            local_33 = 2f;
        } else {
            let _e3151 = unnamed_2.B_P[73i];
            local_33 = floor((_e3151 + 0.5f));
        }
        let _e3154 = local_33;
        gmode = _e3154;
        let _e3155 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3155 > 3.5f));
        let _e3158 = gmode;
        if (_e3158 < 1.5f) {
            local_34 = 0.8f;
        } else {
            let _e3160 = gmode;
            let _e3162 = gmode;
            local_34 = select(1f, 1.6f, ((_e3160 > 2.5f) && (_e3162 < 3.5f)));
        }
        let _e3166 = local_34;
        amul = _e3166;
        let _e3167 = colAmt;
        let _e3171 = gt_1[0u];
        let _e3174 = colAmt;
        let _e3176 = gt_1;
        g3_1 = ((vec3(_e3171) * sqrt((1f - _e3167))) + (_e3176.yzw * sqrt(_e3174)));
        let _e3180 = lum_2;
        let _e3184 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3180))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3184))));
        let _e3189 = g3_1;
        let _e3192 = unnamed_2.B_P[71i];
        let _e3194 = amul;
        let _e3198 = unnamed_7.B_X.dzGrainGain;
        let _e3200 = tw_3;
        let _e3203 = c_22;
        c_22 = (_e3203 + (_e3189 * ((((_e3192 * 0.085f) * _e3194) * _e3198) * _e3200)));
    }
    let _e3205 = c_22;
    res = clamp(_e3205, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3207 = frL;
    frC = clamp(_e3207.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3212 = unnamed_7.B_X.hdr;
    if (_e3212 < 0.5f) {
        let _e3214 = wide;
        let _e3215 = res;
        res = (_e3215 + _e3214);
        let _e3218 = fg.on;
        if _e3218 {
            let _e3219 = res;
            let _e3220 = frC;
            let _e3222 = frL[3u];
            res = mix(_e3219, _e3220, vec3(_e3222));
        }
        let _e3225 = gid;
        let _e3228 = unnamed.TILE;
        let _e3232 = res;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3225) - bitcast<vec2<i32>>(_e3228.xy)), vec4<f32>(_e3232.x, _e3232.y, _e3232.z, 1f));
    }
    let _e3239 = unnamed_7.B_X.hdr;
    if (_e3239 > 0.5f) {
        let _e3242 = res[0u];
        param_655 = _e3242;
        let _e3243 = pcurve_u0028_f1_u003b((&param_655));
        param_656 = 21i;
        let _e3245 = res[1u];
        param_657 = _e3245;
        let _e3246 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_656), (&param_657));
        param_658 = 42i;
        let _e3248 = res[2u];
        param_659 = _e3248;
        let _e3249 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_658), (&param_659));
        pcf = vec3<f32>(_e3243, _e3246, _e3249);
        let _e3252 = res[0u];
        param_660 = _e3252;
        let _e3253 = pcurve_2_u0028_f1_u003b((&param_660));
        let _e3255 = res[1u];
        param_661 = _e3255;
        let _e3256 = pcurve_2_u0028_f1_u003b((&param_661));
        let _e3258 = res[2u];
        param_662 = _e3258;
        let _e3259 = pcurve_2_u0028_f1_u003b((&param_662));
        pcn = vec3<f32>(_e3253, _e3256, _e3259);
        let _e3261 = pcn;
        let _e3262 = pcf;
        let _e3265 = unnamed_7.B_X.lutAmt;
        pc = mix(_e3261, _e3262, vec3(clamp(_e3265, 0f, 1f)));
        let _e3269 = res;
        let _e3272 = unnamed_7.B_X.bodyK;
        let _e3273 = pc;
        let _e3274 = res;
        b_6 = (_e3269 + ((_e3273 - _e3274) * _e3272));
        let _e3278 = res;
        param_663 = _e3278;
        let _e3279 = s2l_u0028_vf3_u003b((&param_663));
        y_6 = dot(_e3279, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3281 = y_6;
        param_664 = _e3281;
        let _e3282 = l2s1_u0028_f1_u003b((&param_664));
        e_10 = _e3282;
        let _e3283 = e_10;
        let _e3286 = unnamed_7.B_X.bodyK;
        let _e3287 = e_10;
        param_665 = _e3287;
        let _e3288 = tcv_u0028_f1_u003b((&param_665));
        let _e3289 = e_10;
        e2_1 = (_e3283 + (_e3286 * (_e3288 - _e3289)));
        let _e3295 = unnamed_7.B_X.bodyK;
        let _e3299 = unnamed_7.B_X.hdrAmt;
        let _e3301 = y_6;
        let _e3306 = unnamed_7.B_X.bodyK;
        let _e3308 = e2_1;
        param_666 = _e3308;
        let _e3309 = gsh_u0028_f1_u003b((&param_666));
        gn = ((((1f - _e3295) * _e3299) * smoothstep(0.3f, 1f, _e3301)) + ((_e3306 * 1.3f) * _e3309));
        let _e3313 = wide0_[0u];
        let _e3315 = wide0_[1u];
        let _e3317 = wide0_[2u];
        lit_1 = smoothstep(0.955f, 0.995f, max(_e3313, max(_e3315, _e3317)));
        let _e3321 = gn;
        let _e3323 = gn;
        let _e3326 = lit_1;
        let _e3331 = unnamed_7.B_X.r6_;
        let _e3334 = lunaH;
        gn = (((min(_e3321, 0.5f) + (max((_e3323 - 0.5f), 0f) * _e3326)) * (1f - _e3331)) * (1f - _e3334));
        let _e3337 = b_6;
        let _e3339 = wide;
        b_6 = (clamp(_e3337, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + _e3339);
        let _e3341 = b_6;
        param_667 = _e3341;
        let _e3342 = s2lx_u0028_vf3_u003b((&param_667));
        let _e3343 = gn;
        hdr = (_e3342 * exp2(_e3343));
        let _e3347 = fg.on;
        if _e3347 {
            let _e3348 = b_6;
            let _e3349 = frC;
            let _e3351 = frL[3u];
            b_6 = mix(_e3348, _e3349, vec3(_e3351));
            let _e3354 = hdr;
            let _e3355 = frC;
            param_668 = _e3355;
            let _e3356 = s2l_u0028_vf3_u003b((&param_668));
            let _e3358 = frL[3u];
            hdr = mix(_e3354, _e3356, vec3(_e3358));
        }
        let _e3363 = unnamed_7.B_X.r5_;
        if (_e3363 > 0.5f) {
            let _e3365 = b_6;
            param_669 = _e3365;
            let _e3366 = srgb2p3_u0028_vf3_u003b((&param_669));
            b_6 = _e3366;
        }
        let _e3367 = gid;
        let _e3370 = unnamed.TILE;
        let _e3374 = b_6;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e3367) - bitcast<vec2<i32>>(_e3370.xy)), vec4<f32>(_e3374.x, _e3374.y, _e3374.z, 1f));
        let _e3379 = gid;
        let _e3382 = unnamed.TILE;
        let _e3386 = hdr;
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e3379) - bitcast<vec2<i32>>(_e3382.xy)), vec4<f32>(_e3386.x, _e3386.y, _e3386.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
