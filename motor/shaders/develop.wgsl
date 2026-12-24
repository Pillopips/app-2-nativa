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
@group(1) @binding(4)
var<storage> unnamed_5: BB4_;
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

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e500 = (*a);
    let _e501 = (*b);
    let _e502 = (*c);
    return select(_e500, _e501, _e502);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e499 = (*a_1);
    let _e500 = (*b_1);
    return (_e499 <= _e500);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e505 = (*c_1);
    lo = (_e505 / vec3(12.92f));
    let _e508 = (*c_1);
    hi = pow(((max(_e508, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e515 = (*c_1);
    param = _e515;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e516 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e517 = hi;
    param_2 = _e517;
    let _e518 = lo;
    param_3 = _e518;
    param_4 = _e516;
    let _e519 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e519;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e499 = (*c_2);
    let _e501 = (*c_2);
    param_5 = abs(_e501);
    let _e503 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e499) * _e503);
}

fn gsh_u0028_f1_u003b(e: ptr<function, f32>) -> f32 {
    var i: i32;

    i = 1i;
    loop {
        let _e499 = i;
        if (_e499 < 12i) {
            let _e501 = (*e);
            let _e502 = i;
            let _e505 = unnamed_4.GX[_e502];
            if (_e501 <= _e505) {
                let _e507 = i;
                let _e511 = unnamed_4.GY[(_e507 - 1i)];
                let _e512 = i;
                let _e515 = unnamed_4.GY[_e512];
                let _e516 = i;
                let _e520 = unnamed_4.GY[(_e516 - 1i)];
                let _e522 = (*e);
                let _e523 = i;
                let _e527 = unnamed_4.GX[(_e523 - 1i)];
                let _e530 = i;
                let _e533 = unnamed_4.GX[_e530];
                let _e534 = i;
                let _e538 = unnamed_4.GX[(_e534 - 1i)];
                return (_e511 + (((_e515 - _e520) * (_e522 - _e527)) / (_e533 - _e538)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e542 = i;
            i = (_e542 + 1i);
        }
    }
    let _e546 = unnamed_4.GY[11i];
    return _e546;
}

fn tcv_u0028_f1_u003b(e_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i_1: i32;

    let _e500 = (*e_1);
    x = (_e500 * 255f);
    i_1 = 1i;
    loop {
        let _e502 = i_1;
        if (_e502 < 21i) {
            let _e504 = x;
            let _e505 = i_1;
            let _e508 = unnamed_4.TX[_e505];
            if (_e504 <= _e508) {
                let _e510 = i_1;
                let _e514 = unnamed_4.TY[(_e510 - 1i)];
                let _e515 = i_1;
                let _e518 = unnamed_4.TY[_e515];
                let _e519 = i_1;
                let _e523 = unnamed_4.TY[(_e519 - 1i)];
                let _e525 = x;
                let _e526 = i_1;
                let _e530 = unnamed_4.TX[(_e526 - 1i)];
                let _e533 = i_1;
                let _e536 = unnamed_4.TX[_e533];
                let _e537 = i_1;
                let _e541 = unnamed_4.TX[(_e537 - 1i)];
                return ((_e514 + (((_e518 - _e523) * (_e525 - _e530)) / (_e536 - _e541))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e546 = i_1;
            i_1 = (_e546 + 1i);
        }
    }
    let _e550 = unnamed_4.TY[20i];
    return (_e550 / 255f);
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e499 = (*v);
    if (_e499 <= 0.0031308f) {
        let _e501 = (*v);
        local = (_e501 * 12.92f);
    } else {
        let _e503 = (*v);
        local = ((1.055f * pow(_e503, 0.41666666f)) - 0.055f);
    }
    let _e507 = local;
    return _e507;
}

fn pcurve_2_u0028_f1_u003b(e_2: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_2: i32;

    let _e500 = (*e_2);
    x_1 = (_e500 * 255f);
    i_2 = 1i;
    loop {
        let _e502 = i_2;
        if (_e502 < 21i) {
            let _e504 = x_1;
            let _e505 = i_2;
            let _e508 = unnamed_4.TX[_e505];
            if (_e504 <= _e508) {
                let _e510 = i_2;
                let _e514 = unnamed_4.PCN[(_e510 - 1i)];
                let _e515 = i_2;
                let _e518 = unnamed_4.PCN[_e515];
                let _e519 = i_2;
                let _e523 = unnamed_4.PCN[(_e519 - 1i)];
                let _e525 = x_1;
                let _e526 = i_2;
                let _e530 = unnamed_4.TX[(_e526 - 1i)];
                let _e533 = i_2;
                let _e536 = unnamed_4.TX[_e533];
                let _e537 = i_2;
                let _e541 = unnamed_4.TX[(_e537 - 1i)];
                return ((_e514 + (((_e518 - _e523) * (_e525 - _e530)) / (_e536 - _e541))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e546 = i_2;
            i_2 = (_e546 + 1i);
        }
    }
    let _e550 = unnamed_4.PCN[20i];
    return (_e550 / 255f);
}

fn pcurve_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, e_3: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_3: i32;

    let _e501 = (*e_3);
    x_2 = (_e501 * 255f);
    i_3 = 1i;
    loop {
        let _e503 = i_3;
        if (_e503 < 21i) {
            let _e505 = x_2;
            let _e506 = i_3;
            let _e509 = unnamed_4.TX[_e506];
            if (_e505 <= _e509) {
                let _e511 = (*_ix_T);
                let _e512 = i_3;
                let _e517 = unnamed_5.B_HB[(_e511 + (_e512 - 1i))];
                let _e518 = (*_ix_T);
                let _e519 = i_3;
                let _e523 = unnamed_5.B_HB[(_e518 + _e519)];
                let _e524 = (*_ix_T);
                let _e525 = i_3;
                let _e530 = unnamed_5.B_HB[(_e524 + (_e525 - 1i))];
                let _e532 = x_2;
                let _e533 = i_3;
                let _e537 = unnamed_4.TX[(_e533 - 1i)];
                let _e540 = i_3;
                let _e543 = unnamed_4.TX[_e540];
                let _e544 = i_3;
                let _e548 = unnamed_4.TX[(_e544 - 1i)];
                return ((_e517 + (((_e523 - _e530) * (_e532 - _e537)) / (_e543 - _e548))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e553 = i_3;
            i_3 = (_e553 + 1i);
        }
    }
    let _e555 = (*_ix_T);
    let _e559 = unnamed_5.B_HB[(_e555 + 20i)];
    return (_e559 / 255f);
}

fn pcurve_u0028_f1_u003b(e_4: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var i_4: i32;

    let _e500 = (*e_4);
    x_3 = (_e500 * 255f);
    i_4 = 1i;
    loop {
        let _e502 = i_4;
        if (_e502 < 21i) {
            let _e504 = x_3;
            let _e505 = i_4;
            let _e508 = unnamed_4.TX[_e505];
            if (_e504 <= _e508) {
                let _e510 = i_4;
                let _e514 = unnamed_5.B_HB[(_e510 - 1i)];
                let _e515 = i_4;
                let _e518 = unnamed_5.B_HB[_e515];
                let _e519 = i_4;
                let _e523 = unnamed_5.B_HB[(_e519 - 1i)];
                let _e525 = x_3;
                let _e526 = i_4;
                let _e530 = unnamed_4.TX[(_e526 - 1i)];
                let _e533 = i_4;
                let _e536 = unnamed_4.TX[_e533];
                let _e537 = i_4;
                let _e541 = unnamed_4.TX[(_e537 - 1i)];
                return ((_e514 + (((_e518 - _e523) * (_e525 - _e530)) / (_e536 - _e541))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e546 = i_4;
            i_4 = (_e546 + 1i);
        }
    }
    let _e550 = unnamed_5.B_HB[20i];
    return (_e550 / 255f);
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_3: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e500 = (*a_2);
    let _e501 = (*b_2);
    let _e502 = (*c_3);
    return select(_e500, _e501, _e502);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e499 = (*a_3);
    let _e500 = (*b_3);
    return (_e499 >= _e500);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<bool>;

    let _e507 = (*uv);
    let _e508 = (*cell);
    f = (_e507 - _e508);
    let _e510 = (*cell);
    let _e512 = (*cell);
    let _e514 = (*cell);
    let _e516 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e510, vec2<f32>(127.1f, 311.7f)), dot(_e512, vec2<f32>(269.5f, 183.3f)), dot(_e514, vec2<f32>(419.2f, 371.9f)), dot(_e516, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e522 = f;
    let _e523 = f;
    let _e526 = h;
    param_6 = _e526.xy;
    param_7 = vec2<f32>(0.5f, 0.5f);
    let _e528 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_6), (&param_7));
    param_8 = vec2<f32>(0f, 0f);
    param_9 = vec2<f32>(1f, 1f);
    param_10 = _e528;
    let _e529 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_8), (&param_9), (&param_10));
    let _e531 = h;
    f = (mix(_e522, (vec2(1f) - _e523), _e529) + _e531.zw);
    let _e534 = f;
    let _e535 = (*lod);
    let _e536 = textureSampleLevel(T_dzGrainT, sGrain, _e534, _e535);
    return _e536;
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

    let _e524 = (*uv_1);
    cell_1 = floor(_e524);
    let _e526 = (*uv_1);
    let _e527 = cell_1;
    f_1 = (_e526 - _e527);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e530 = f_1[0u];
    if (_e530 < 0.07f) {
        nb[0u] = -1f;
        let _e534 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e534 / 0.07f)));
    } else {
        let _e540 = f_1[0u];
        if (_e540 > 0.93f) {
            nb[0u] = 1f;
            let _e544 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e544) / 0.07f)));
        }
    }
    let _e551 = f_1[1u];
    if (_e551 < 0.07f) {
        nb[1u] = -1f;
        let _e555 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e555 / 0.07f)));
    } else {
        let _e561 = f_1[1u];
        if (_e561 > 0.93f) {
            nb[1u] = 1f;
            let _e565 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e565) / 0.07f)));
        }
    }
    let _e571 = w1_;
    let _e572 = w1_;
    let _e574 = w1_;
    w1_ = ((_e571 * _e572) * (vec2(3f) - (_e574 * 2f)));
    let _e580 = w1_[0u];
    let _e582 = w1_[1u];
    if ((_e580 + _e582) == 0f) {
        let _e585 = (*uv_1);
        param_11 = _e585;
        let _e586 = cell_1;
        param_12 = _e586;
        let _e587 = (*lod_1);
        param_13 = _e587;
        let _e588 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        return _e588;
    }
    let _e589 = w1_;
    w0_ = (vec2(1f) - _e589);
    let _e593 = w0_[0u];
    let _e595 = w0_[1u];
    wa = (_e593 * _e595);
    let _e598 = w1_[0u];
    let _e600 = w0_[1u];
    wb = (_e598 * _e600);
    let _e603 = w0_[0u];
    let _e605 = w1_[1u];
    wc = (_e603 * _e605);
    let _e608 = w1_[0u];
    let _e610 = w1_[1u];
    wd = (_e608 * _e610);
    let _e612 = wa;
    let _e613 = (*uv_1);
    param_14 = _e613;
    let _e614 = cell_1;
    param_15 = _e614;
    let _e615 = (*lod_1);
    param_16 = _e615;
    let _e616 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    r = (_e616 * _e612);
    let _e618 = wb;
    if (_e618 > 0f) {
        let _e620 = wb;
        let _e621 = cell_1;
        let _e623 = nb[0u];
        let _e626 = (*uv_1);
        param_17 = _e626;
        param_18 = (_e621 + vec2<f32>(_e623, 0f));
        let _e627 = (*lod_1);
        param_19 = _e627;
        let _e628 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e630 = r;
        r = (_e630 + (_e628 * _e620));
    }
    let _e632 = wc;
    if (_e632 > 0f) {
        let _e634 = wc;
        let _e635 = cell_1;
        let _e637 = nb[1u];
        let _e640 = (*uv_1);
        param_20 = _e640;
        param_21 = (_e635 + vec2<f32>(0f, _e637));
        let _e641 = (*lod_1);
        param_22 = _e641;
        let _e642 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
        let _e644 = r;
        r = (_e644 + (_e642 * _e634));
    }
    let _e646 = wd;
    if (_e646 > 0f) {
        let _e648 = wd;
        let _e649 = cell_1;
        let _e650 = nb;
        let _e652 = (*uv_1);
        param_23 = _e652;
        param_24 = (_e649 + _e650);
        let _e653 = (*lod_1);
        param_25 = _e653;
        let _e654 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
        let _e656 = r;
        r = (_e656 + (_e654 * _e648));
    }
    let _e658 = r;
    let _e659 = wa;
    let _e660 = wa;
    let _e662 = wb;
    let _e663 = wb;
    let _e666 = wc;
    let _e667 = wc;
    let _e670 = wd;
    let _e671 = wd;
    return (_e658 * inverseSqrt(((((_e659 * _e660) + (_e662 * _e663)) + (_e666 * _e667)) + (_e670 * _e671))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e504 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e504));
    let _e507 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e507);
    let _e509 = ws;
    let _e511 = wh;
    wm = max(((1f - _e509) - _e511), 0f);
    let _e514 = (*gs);
    let _e515 = ws;
    let _e517 = (*gm);
    let _e518 = wm;
    let _e521 = (*gh);
    let _e522 = wh;
    return (((_e514 * _e515) + (_e517 * _e518)) + (_e521 * _e522));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_4: f32;
    var i_5: i32;

    let _e500 = (*l_1);
    x_4 = (clamp(_e500, 0f, 1f) * 32f);
    let _e503 = x_4;
    i_5 = i32(min(floor(_e503), 31f));
    let _e507 = i_5;
    let _e510 = unnamed_4.GN[_e507];
    let _e511 = i_5;
    let _e515 = unnamed_4.GN[(_e511 + 1i)];
    let _e516 = x_4;
    let _e517 = i_5;
    return mix(_e510, _e515, (_e516 - f32(_e517)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<bool>;

    let _e507 = (*uv_2);
    let _e508 = (*cell_2);
    f_2 = (_e507 - _e508);
    let _e510 = (*cell_2);
    let _e512 = (*cell_2);
    let _e514 = (*cell_2);
    let _e516 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e510, vec2<f32>(127.1f, 311.7f)), dot(_e512, vec2<f32>(269.5f, 183.3f)), dot(_e514, vec2<f32>(419.2f, 371.9f)), dot(_e516, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e522 = f_2;
    let _e523 = f_2;
    let _e526 = h_1;
    param_26 = _e526.xy;
    param_27 = vec2<f32>(0.5f, 0.5f);
    let _e528 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_26), (&param_27));
    param_28 = vec2<f32>(0f, 0f);
    param_29 = vec2<f32>(1f, 1f);
    param_30 = _e528;
    let _e529 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_28), (&param_29), (&param_30));
    let _e531 = h_1;
    f_2 = (mix(_e522, (vec2(1f) - _e523), _e529) + _e531.zw);
    let _e534 = f_2;
    let _e535 = (*lod_2);
    let _e536 = textureSampleLevel(T_grainT, sGrain, _e534, _e535);
    return _e536;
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

    let _e524 = (*uv_3);
    cell_3 = floor(_e524);
    let _e526 = (*uv_3);
    let _e527 = cell_3;
    f_3 = (_e526 - _e527);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e530 = f_3[0u];
    if (_e530 < 0.07f) {
        nb_1[0u] = -1f;
        let _e534 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e534 / 0.07f)));
    } else {
        let _e540 = f_3[0u];
        if (_e540 > 0.93f) {
            nb_1[0u] = 1f;
            let _e544 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e544) / 0.07f)));
        }
    }
    let _e551 = f_3[1u];
    if (_e551 < 0.07f) {
        nb_1[1u] = -1f;
        let _e555 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e555 / 0.07f)));
    } else {
        let _e561 = f_3[1u];
        if (_e561 > 0.93f) {
            nb_1[1u] = 1f;
            let _e565 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e565) / 0.07f)));
        }
    }
    let _e571 = w1_1;
    let _e572 = w1_1;
    let _e574 = w1_1;
    w1_1 = ((_e571 * _e572) * (vec2(3f) - (_e574 * 2f)));
    let _e580 = w1_1[0u];
    let _e582 = w1_1[1u];
    if ((_e580 + _e582) == 0f) {
        let _e585 = (*uv_3);
        param_31 = _e585;
        let _e586 = cell_3;
        param_32 = _e586;
        let _e587 = (*lod_3);
        param_33 = _e587;
        let _e588 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        return _e588;
    }
    let _e589 = w1_1;
    w0_1 = (vec2(1f) - _e589);
    let _e593 = w0_1[0u];
    let _e595 = w0_1[1u];
    wa_1 = (_e593 * _e595);
    let _e598 = w1_1[0u];
    let _e600 = w0_1[1u];
    wb_1 = (_e598 * _e600);
    let _e603 = w0_1[0u];
    let _e605 = w1_1[1u];
    wc_1 = (_e603 * _e605);
    let _e608 = w1_1[0u];
    let _e610 = w1_1[1u];
    wd_1 = (_e608 * _e610);
    let _e612 = wa_1;
    let _e613 = (*uv_3);
    param_34 = _e613;
    let _e614 = cell_3;
    param_35 = _e614;
    let _e615 = (*lod_3);
    param_36 = _e615;
    let _e616 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    r_1 = (_e616 * _e612);
    let _e618 = wb_1;
    if (_e618 > 0f) {
        let _e620 = wb_1;
        let _e621 = cell_3;
        let _e623 = nb_1[0u];
        let _e626 = (*uv_3);
        param_37 = _e626;
        param_38 = (_e621 + vec2<f32>(_e623, 0f));
        let _e627 = (*lod_3);
        param_39 = _e627;
        let _e628 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e630 = r_1;
        r_1 = (_e630 + (_e628 * _e620));
    }
    let _e632 = wc_1;
    if (_e632 > 0f) {
        let _e634 = wc_1;
        let _e635 = cell_3;
        let _e637 = nb_1[1u];
        let _e640 = (*uv_3);
        param_40 = _e640;
        param_41 = (_e635 + vec2<f32>(0f, _e637));
        let _e641 = (*lod_3);
        param_42 = _e641;
        let _e642 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
        let _e644 = r_1;
        r_1 = (_e644 + (_e642 * _e634));
    }
    let _e646 = wd_1;
    if (_e646 > 0f) {
        let _e648 = wd_1;
        let _e649 = cell_3;
        let _e650 = nb_1;
        let _e652 = (*uv_3);
        param_43 = _e652;
        param_44 = (_e649 + _e650);
        let _e653 = (*lod_3);
        param_45 = _e653;
        let _e654 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
        let _e656 = r_1;
        r_1 = (_e656 + (_e654 * _e648));
    }
    let _e658 = r_1;
    let _e659 = wa_1;
    let _e660 = wa_1;
    let _e662 = wb_1;
    let _e663 = wb_1;
    let _e666 = wc_1;
    let _e667 = wc_1;
    let _e670 = wd_1;
    let _e671 = wd_1;
    return (_e658 * inverseSqrt(((((_e659 * _e660) + (_e662 * _e663)) + (_e666 * _e667)) + (_e670 * _e671))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T_1: ptr<function, i32>, v_1: ptr<function, f32>) -> f32 {
    var x_5: f32;
    var i_6: i32;

    let _e501 = (*v_1);
    x_5 = (clamp(_e501, 0f, 1f) * 255f);
    let _e504 = x_5;
    i_6 = i32(min(floor(_e504), 254f));
    let _e508 = (*_ix_T_1);
    let _e509 = i_6;
    let _e513 = unnamed_3.B_CRV[(_e508 + _e509)];
    let _e514 = (*_ix_T_1);
    let _e515 = i_6;
    let _e520 = unnamed_3.B_CRV[(_e514 + (_e515 + 1i))];
    let _e521 = x_5;
    let _e522 = i_6;
    return mix(_e513, _e520, (_e521 - f32(_e522)));
}

fn tbl_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var x_6: f32;
    var i_7: i32;

    let _e500 = (*v_2);
    x_6 = (clamp(_e500, 0f, 1f) * 255f);
    let _e503 = x_6;
    i_7 = i32(min(floor(_e503), 254f));
    let _e507 = i_7;
    let _e510 = unnamed_3.B_CRV[_e507];
    let _e511 = i_7;
    let _e515 = unnamed_3.B_CRV[(_e511 + 1i)];
    let _e516 = x_6;
    let _e517 = i_7;
    return mix(_e510, _e515, (_e516 - f32(_e517)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e499 = (*h_2);
    p = (abs(((fract((vec3(_e499) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e509 = p;
    return clamp(_e509, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e501 = (*c_4)[0u];
    let _e503 = K;
    let _e509 = K[3u];
    p_1 = abs(((fract((vec3(_e501) + _e503.xyz)) * 6f) - vec3(_e509)));
    let _e514 = (*c_4)[2u];
    let _e516 = K[0u];
    let _e518 = p_1;
    let _e520 = K[0u];
    let _e525 = (*c_4)[1u];
    return (mix(vec3(_e516), clamp((_e518 - vec3(_e520)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e525)) * _e514);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_4: f32;
    var m: f32;

    let _e501 = (*h_3);
    let _e503 = (*center);
    a_4 = (((_e501 * 360f) - _e503) + 180f);
    let _e506 = a_4;
    let _e507 = a_4;
    m = (_e506 - (360f * floor((_e507 / 360f))));
    let _e512 = m;
    return abs((_e512 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_46: f32;
    var param_47: f32;

    let _e505 = (*hue);
    param_46 = _e505;
    let _e506 = (*cen);
    param_47 = _e506;
    let _e507 = hueDist_u0028_f1_u003b_f1_u003b((&param_46), (&param_47));
    w = max((1f - (_e507 / 40f)), 0f);
    let _e511 = w;
    let _e512 = w;
    let _e514 = w;
    w = ((_e511 * _e512) * (3f - (2f * _e514)));
    let _e518 = w;
    let _e519 = (*dh);
    let _e520 = (*ds);
    let _e521 = (*dl);
    return (vec3<f32>(_e519, _e520, _e521) * _e518);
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
    let _e506 = (*c_5)[1u];
    let _e508 = (*c_5)[2u];
    if (_e506 >= _e508) {
        let _e511 = (*c_5)[1u];
        let _e513 = (*c_5)[2u];
        let _e515 = K_1[0u];
        let _e517 = K_1[1u];
        local_1 = vec4<f32>(_e511, _e513, _e515, _e517);
    } else {
        let _e520 = (*c_5)[2u];
        let _e522 = (*c_5)[1u];
        let _e524 = K_1[3u];
        let _e526 = K_1[2u];
        local_1 = vec4<f32>(_e520, _e522, _e524, _e526);
    }
    let _e528 = local_1;
    p_2 = _e528;
    let _e530 = (*c_5)[0u];
    let _e532 = p_2[0u];
    if (_e530 >= _e532) {
        let _e535 = (*c_5)[0u];
        let _e537 = p_2[1u];
        let _e539 = p_2[2u];
        let _e541 = p_2[0u];
        local_2 = vec4<f32>(_e535, _e537, _e539, _e541);
    } else {
        let _e544 = p_2[0u];
        let _e546 = p_2[1u];
        let _e548 = p_2[3u];
        let _e550 = (*c_5)[0u];
        local_2 = vec4<f32>(_e544, _e546, _e548, _e550);
    }
    let _e552 = local_2;
    q = _e552;
    let _e554 = q[0u];
    let _e556 = q[3u];
    let _e558 = q[1u];
    d = (_e554 - min(_e556, _e558));
    e_5 = 0.0000000001f;
    let _e562 = q[2u];
    let _e564 = q[3u];
    let _e566 = q[1u];
    let _e568 = d;
    let _e570 = e_5;
    let _e575 = d;
    let _e577 = q[0u];
    let _e578 = e_5;
    let _e582 = q[0u];
    return vec3<f32>(abs((_e562 + ((_e564 - _e566) / ((6f * _e568) + _e570)))), (_e575 / (_e577 + _e578)), _e582);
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

    let _e511 = (*rgbIn);
    rgb = clamp(_e511, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e513 = rgb;
    y = dot(_e513, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e516 = rgb[2u];
    let _e517 = y;
    let _e521 = rgb[0u];
    let _e522 = y;
    cc = vec2<f32>(((_e516 - _e517) * 0.564f), ((_e521 - _e522) * 0.713f));
    let _e526 = cc;
    let _e528 = (*skinRange);
    q_1 = ((_e526 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e528)));
    let _e532 = q_1;
    e_6 = (1f - smoothstep(0.75f, 1.25f, length(_e532)));
    let _e537 = rgb[0u];
    let _e539 = rgb[1u];
    let _e541 = rgb[2u];
    mx = max(_e537, max(_e539, _e541));
    let _e545 = rgb[0u];
    let _e547 = rgb[1u];
    let _e549 = rgb[2u];
    mn = min(_e545, min(_e547, _e549));
    let _e552 = mx;
    let _e553 = mn;
    let _e555 = mx;
    sat = ((_e552 - _e553) / max(_e555, 0.001f));
    let _e558 = sat;
    let _e560 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e558) * (1f - smoothstep(0.52f, 0.7f, _e560)));
    let _e565 = rgb[1u];
    let _e567 = rgb[2u];
    let _e570 = rgb[0u];
    let _e572 = rgb[2u];
    hr = ((_e565 - _e567) / max((_e570 - _e572), 0.001f));
    let _e576 = hr;
    let _e578 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e576) * (1f - smoothstep(0.52f, 0.66f, _e578)));
    let _e583 = rgb[0u];
    let _e585 = rgb[1u];
    let _e589 = rgb[1u];
    let _e591 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e583 - _e585)) * smoothstep(-0.01f, 0.04f, (_e589 - _e591)));
    let _e595 = e_6;
    let _e596 = sw;
    let _e598 = hw;
    let _e600 = ord;
    return (((_e595 * _e596) * _e598) * _e600);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e506 = (*lod_4);
    let _e509 = (*size);
    o = (vec2((exp2(_e506) * 0.6f)) / _e509);
    let _e512 = (*lod_4);
    let _e513 = (*blurScale);
    l_2 = max((_e512 - _e513), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e516 = (*uv_4);
    let _e517 = l_2;
    let _e518 = textureSampleLevel(T_blurT, sLin, _e516, _e517);
    let _e520 = z;
    let _e521 = u;
    s = (clamp(_e518.xyz, _e520, _e521) * 0.4f);
    let _e524 = (*uv_4);
    let _e526 = o[0u];
    let _e529 = l_2;
    let _e530 = textureSampleLevel(T_blurT, sLin, (_e524 + vec2<f32>(_e526, 0f)), _e529);
    let _e532 = z;
    let _e533 = u;
    let _e536 = s;
    s = (_e536 + (clamp(_e530.xyz, _e532, _e533) * 0.15f));
    let _e538 = (*uv_4);
    let _e540 = o[0u];
    let _e543 = l_2;
    let _e544 = textureSampleLevel(T_blurT, sLin, (_e538 - vec2<f32>(_e540, 0f)), _e543);
    let _e546 = z;
    let _e547 = u;
    let _e550 = s;
    s = (_e550 + (clamp(_e544.xyz, _e546, _e547) * 0.15f));
    let _e552 = (*uv_4);
    let _e554 = o[1u];
    let _e557 = l_2;
    let _e558 = textureSampleLevel(T_blurT, sLin, (_e552 + vec2<f32>(0f, _e554)), _e557);
    let _e560 = z;
    let _e561 = u;
    let _e564 = s;
    s = (_e564 + (clamp(_e558.xyz, _e560, _e561) * 0.15f));
    let _e566 = (*uv_4);
    let _e568 = o[1u];
    let _e571 = l_2;
    let _e572 = textureSampleLevel(T_blurT, sLin, (_e566 - vec2<f32>(0f, _e568)), _e571);
    let _e574 = z;
    let _e575 = u;
    let _e578 = s;
    s = (_e578 + (clamp(_e572.xyz, _e574, _e575) * 0.15f));
    let _e580 = s;
    return _e580;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_48: vec3<f32>;
    var param_49: f32;

    let _e502 = (*rgb_1);
    y_1 = dot(clamp(_e502, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e505 = (*rgb_1);
    param_48 = _e505;
    let _e506 = (*skinRange_1);
    param_49 = _e506;
    let _e507 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_48), (&param_49));
    let _e508 = y_1;
    let _e511 = y_1;
    return ((_e507 * smoothstep(0.07f, 0.2f, _e508)) * (1f - smoothstep(0.93f, 1f, _e511)));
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
    var phi_6810_: bool;

    let _e525 = unnamed_1.B_P[12i];
    let _e527 = (abs(_e525) > 0.001f);
    phi_6810_ = _e527;
    if _e527 {
        let _e528 = (*skinGain);
        let _e530 = (*skinReg);
        phi_6810_ = ((_e528 > 0f) || (_e530 > 0.5f));
    }
    let _e534 = phi_6810_;
    if !(_e534) {
        let _e536 = (*c_6);
        return _e536;
    }
    let _e539 = unnamed_1.B_P[13i];
    rng = _e539;
    let _e540 = (*c_6);
    param_50 = _e540;
    let _e541 = rng;
    param_51 = _e541;
    let _e542 = skinMask_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
    sk = _e542;
    let _e543 = (*skinReg);
    if (_e543 > 0.5f) {
        let _e545 = (*regMask);
        let _e547 = sk;
        sk = (_e547 * smoothstep(0.08f, 0.55f, _e545));
    } else {
        let _e549 = (*skinGain);
        let _e550 = sk;
        sk = (_e550 * _e549);
    }
    let _e552 = sk;
    let _e554 = (*skinReg);
    if ((_e552 > 0f) && (_e554 < 0.5f)) {
        let _e558 = (*size_1)[0u];
        let _e560 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e558, _e560) * 0.008f)), 2f, 8f);
        let _e565 = (*uv_5);
        param_52 = _e565;
        let _e566 = lod_5;
        param_53 = _e566;
        let _e567 = (*size_1);
        param_54 = _e567;
        let _e568 = (*blurScale_1);
        param_55 = _e568;
        let _e569 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_52), (&param_53), (&param_54), (&param_55));
        param_56 = _e569;
        let _e570 = rng;
        param_57 = _e570;
        let _e571 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_56), (&param_57));
        let _e573 = sk;
        sk = (_e573 * smoothstep(0.03f, 0.4f, _e571));
    }
    let _e575 = sk;
    if (_e575 > 0f) {
        let _e577 = (*c_6);
        yy = dot(_e577, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e579 = (*c_6);
        I = dot(_e579, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e581 = (*c_6);
        Q = dot(_e581, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e585 = unnamed_1.B_P[12i];
        let _e588 = sk;
        ang = ((-(_e585) * 0.32f) * _e588);
        let _e590 = ang;
        ca = cos(_e590);
        let _e592 = ang;
        sa = sin(_e592);
        let _e594 = I;
        let _e595 = ca;
        let _e597 = Q;
        let _e598 = sa;
        I2_ = ((_e594 * _e595) - (_e597 * _e598));
        let _e601 = I;
        let _e602 = sa;
        let _e604 = Q;
        let _e605 = ca;
        Q2_ = ((_e601 * _e602) + (_e604 * _e605));
        let _e608 = yy;
        let _e609 = I2_;
        let _e612 = Q2_;
        let _e615 = yy;
        let _e616 = I2_;
        let _e619 = Q2_;
        let _e622 = yy;
        let _e623 = I2_;
        let _e626 = Q2_;
        (*c_6) = max(vec3<f32>(((_e608 + (0.956f * _e609)) + (0.621f * _e612)), ((_e615 - (0.272f * _e616)) - (0.647f * _e619)), ((_e622 - (1.106f * _e623)) + (1.703f * _e626))), vec3<f32>(0f, 0f, 0f));
    }
    let _e631 = (*c_6);
    return _e631;
}

fn flashBurn_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e499 = (*c_7);
    gl2_ = dot(_e499, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e501 = (*c_7);
    let _e502 = gl2_;
    let _e504 = gl2_;
    let _e509 = unnamed_1.B_P[17i];
    let _e513 = unnamed_1.B_P[19i];
    return mix(_e501, vec3(_e502), vec3((((smoothstep(0.7f, 1.05f, _e504) * 0.55f) * _e509) * _e513)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_8: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_58: f32;

    let _e504 = unnamed_1.B_P[14i];
    let _e505 = (*imgBlack);
    fd = (_e504 * clamp((1f - (_e505 / 0.14f)), 0.3f, 1f));
    let _e512 = unnamed_1.B_P[74i];
    param_58 = (_e512 / 360f);
    let _e514 = hue2rgb_u0028_f1_u003b((&param_58));
    let _e518 = unnamed_1.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e514 * 1.15f), vec3((clamp(_e518, 0f, 1f) * 0.8f)));
    let _e523 = (*c_8);
    let _e524 = fd;
    let _e528 = fd;
    let _e530 = (*c_8);
    let _e536 = fog;
    return ((_e523 * (1f - (_e524 * 0.04f))) + ((pow(clamp((vec3(1f) - _e530), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e528 * 0.17f)) * _e536));
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_5: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e499 = (*a_5);
    let _e500 = (*b_4);
    return (_e499 >= _e500);
}

fn toSrgb22_u0028_vf3_u003b(c_9: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e498 = (*c_9);
    return pow(max(_e498, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_7: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_6: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e504 = (*x_7)[0u];
    let _e506 = (*x_7)[1u];
    let _e508 = (*x_7)[2u];
    m_1 = max(_e504, max(_e506, _e508));
    let _e511 = m_1;
    let _e512 = (*knee);
    if (_e511 <= _e512) {
        let _e514 = (*x_7);
        return _e514;
    }
    let _e515 = (*knee);
    a_6 = max((1f - _e515), 0.001f);
    let _e518 = (*knee);
    let _e519 = a_6;
    let _e520 = m_1;
    let _e521 = (*knee);
    let _e523 = a_6;
    m2_ = (_e518 + (_e519 * tanh(((_e520 - _e521) / _e523))));
    let _e528 = (*x_7);
    let _e529 = m2_;
    let _e530 = m_1;
    y_2 = (_e528 * (_e529 / _e530));
    let _e533 = y_2;
    let _e534 = m2_;
    let _e536 = m_1;
    return mix(_e533, vec3(_e534), vec3(smoothstep(1f, 2.2f, _e536)));
}

fn toLin22_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e498 = (*c_10);
    return pow(max(_e498, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_59: f32;

    let _e501 = (*hueDeg);
    param_59 = fract((_e501 / 360f));
    let _e504 = hue2rgb_u0028_f1_u003b((&param_59));
    col = _e504;
    let _e505 = col;
    let _e507 = col;
    let _e508 = (*L);
    col = mix((_e505 * vec3<f32>(1f, 0.55f, 0.45f)), _e507, vec3(smoothstep(0.05f, 0.6f, _e508)));
    let _e512 = col;
    let _e513 = (*L);
    return mix(_e512, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e513))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e500 = (*p_3)[0u];
    let _e502 = (*p_3)[1u];
    let _e504 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e500, _e502, _e504) * 0.1031f));
    let _e508 = p3_;
    let _e509 = p3_;
    let _e514 = p3_;
    p3_ = (_e514 + vec3(dot(_e508, (_e509.yzx + vec3(33.33f)))));
    let _e518 = p3_[0u];
    let _e520 = p3_[1u];
    let _e523 = p3_[2u];
    return fract(((_e518 + _e520) * _e523));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_11: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_60: vec2<f32>;

    let _e500 = (*c_11);
    let _e501 = (*seed);
    param_60 = (_e500 + vec2(_e501));
    let _e504 = dl_hash12_u0028_vf2_u003b((&param_60));
    return ((_e504 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e499 = (*d_1);
    let _e500 = (*d_1);
    t = max(0f, (1f - ((_e499 * _e500) * 0.25f)));
    let _e505 = t;
    let _e506 = t;
    return (_e505 * _e506);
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

    let _e517 = (*p_4);
    i_8 = floor(_e517);
    let _e519 = (*p_4);
    let _e520 = i_8;
    f_4 = (_e519 - _e520);
    let _e522 = (*sigma);
    let _e524 = (*sigma);
    inv = (1f / ((2f * _e522) * _e524));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e527 = k;
        if (_e527 < 4i) {
            let _e530 = f_4[0u];
            let _e531 = k;
            dx = (_e530 - f32((_e531 - 1i)));
            let _e536 = f_4[1u];
            let _e537 = k;
            dy = (_e536 - f32((_e537 - 1i)));
            let _e541 = k;
            let _e542 = dx;
            let _e544 = dx;
            let _e546 = inv;
            let _e549 = dx;
            param_61 = _e549;
            let _e550 = dl_win_u0028_f1_u003b((&param_61));
            wx[_e541] = (exp(((-(_e542) * _e544) * _e546)) * _e550);
            let _e553 = k;
            let _e554 = dy;
            let _e556 = dy;
            let _e558 = inv;
            let _e561 = dy;
            param_62 = _e561;
            let _e562 = dl_win_u0028_f1_u003b((&param_62));
            wy[_e553] = (exp(((-(_e554) * _e556) * _e558)) * _e562);
            let _e565 = k;
            let _e567 = wx[_e565];
            let _e568 = k;
            let _e570 = wx[_e568];
            let _e572 = nx;
            nx = (_e572 + (_e567 * _e570));
            let _e574 = k;
            let _e576 = wy[_e574];
            let _e577 = k;
            let _e579 = wy[_e577];
            let _e581 = ny;
            ny = (_e581 + (_e576 * _e579));
            continue;
        } else {
            break;
        }
        continuing {
            let _e583 = k;
            k = (_e583 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e585 = y_3;
        if (_e585 < 4i) {
            x_8 = 0i;
            loop {
                let _e587 = x_8;
                if (_e587 < 4i) {
                    let _e589 = x_8;
                    let _e591 = wx[_e589];
                    let _e592 = y_3;
                    let _e594 = wy[_e592];
                    let _e596 = i_8;
                    let _e597 = x_8;
                    let _e600 = y_3;
                    param_63 = (_e596 + vec2<f32>(f32((_e597 - 1i)), f32((_e600 - 1i))));
                    let _e605 = (*seed_1);
                    param_64 = _e605;
                    let _e606 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_63), (&param_64));
                    let _e608 = acc;
                    acc = (_e608 + ((_e591 * _e594) * _e606));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e610 = x_8;
                    x_8 = (_e610 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e612 = y_3;
            y_3 = (_e612 + 1i);
        }
    }
    let _e614 = acc;
    let _e615 = nx;
    let _e616 = ny;
    return (_e614 / sqrt((_e615 * _e616)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_65: vec2<f32>;

    let _e500 = (*s_1);
    let _e502 = (*k_1);
    let _e505 = (*s_1);
    let _e507 = (*k_1);
    param_65 = vec2<f32>(((_e500 * 12.9898f) + (_e502 * 78.233f)), ((_e505 * 3.1731f) + (_e507 * 5.7131f)));
    let _e511 = dl_hash12_u0028_vf2_u003b((&param_65));
    return _e511;
}

fn leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(fuvDown: ptr<function, vec2<f32>>, outSize: ptr<function, vec2<f32>>, leak: ptr<function, f32>, leakHue: ptr<function, f32>, leakAngle: ptr<function, f32>, leakSeed: ptr<function, f32>, leakType: ptr<function, f32>) -> vec3<f32> {
    var fuv: vec2<f32>;
    var mx_1: f32;
    var sv: vec2<f32>;
    var local_3: vec2<f32>;
    var param_66: f32;
    var param_67: f32;
    var param_68: f32;
    var param_69: f32;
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
    var param_70: vec2<f32>;
    var param_71: f32;
    var param_72: f32;
    var streak: f32;
    var param_73: vec2<f32>;
    var param_74: f32;
    var param_75: f32;
    var prof: f32;
    var L_1: f32;
    var param_76: f32;
    var param_77: f32;
    var param_78: vec3<f32>;
    var tt: f32;
    var sc_1: vec2<f32>;
    var dist_1: f32;
    var n1_1: f32;
    var param_79: vec2<f32>;
    var param_80: f32;
    var param_81: f32;
    var L_2: f32;
    var param_82: f32;
    var param_83: f32;
    var param_84: vec3<f32>;
    var sp: f32;
    var tp: f32;
    var z1_: f32;
    var z2_: f32;
    var band: f32;
    var v_3: f32;
    var param_85: vec2<f32>;
    var param_86: f32;
    var param_87: f32;
    var L_3: f32;
    var param_88: f32;
    var param_89: f32;
    var param_90: vec3<f32>;
    var tt_1: f32;
    var sc_2: vec2<f32>;
    var ax: vec2<f32>;
    var r_2: vec2<f32>;
    var along_1: f32;
    var lat: f32;
    var w_1: f32;
    var n1_2: f32;
    var param_91: vec2<f32>;
    var param_92: f32;
    var param_93: f32;
    var zl: f32;
    var L_4: f32;
    var param_94: f32;
    var param_95: f32;
    var param_96: vec3<f32>;
    var sp_1: f32;
    var n1_3: f32;
    var param_97: vec2<f32>;
    var param_98: f32;
    var param_99: f32;
    var sm: f32;
    var L_5: f32;
    var param_100: f32;
    var param_101: f32;
    var param_102: vec3<f32>;
    var s_2: f32;
    var ns: i32;
    var param_103: f32;
    var param_104: f32;
    var i_10: i32;
    var fi_1: f32;
    var k_2: f32;
    var ang_2: f32;
    var param_105: f32;
    var param_106: f32;
    var param_107: f32;
    var param_108: f32;
    var dr_1: vec2<f32>;
    var tt_2: f32;
    var sc_3: vec2<f32>;
    var param_109: f32;
    var param_110: f32;
    var phi: f32;
    var param_111: f32;
    var param_112: f32;
    var st: f32;
    var param_113: f32;
    var param_114: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var ra: f32;
    var param_115: f32;
    var param_116: f32;
    var rb: f32;
    var param_117: f32;
    var param_118: f32;
    var param_119: f32;
    var param_120: f32;
    var param_121: f32;
    var param_122: f32;
    var q_3: vec2<f32>;
    var uu: f32;
    var vv: f32;
    var d2_: f32;
    var lobe: f32;
    var R: f32;
    var param_123: f32;
    var param_124: f32;
    var zr: f32;
    var n1_4: f32;
    var param_125: vec2<f32>;
    var param_126: f32;
    var param_127: f32;
    var amp: f32;
    var param_128: f32;
    var param_129: f32;
    var L_6: f32;
    var hue_1: f32;
    var param_130: f32;
    var param_131: f32;
    var param_132: f32;
    var param_133: f32;
    var param_134: vec3<f32>;
    var e_7: f32;
    var an: f32;
    var ud: vec2<f32>;
    var n1_5: f32;
    var param_135: vec2<f32>;
    var param_136: f32;
    var param_137: f32;
    var side: f32;
    var L_7: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: vec3<f32>;

    let _e662 = (*fuvDown)[0u];
    let _e664 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e662, (1f - _e664));
    let _e668 = (*outSize)[0u];
    let _e670 = (*outSize)[1u];
    mx_1 = max(_e668, _e670);
    let _e672 = (*leakSeed);
    if (_e672 > 0.5f) {
        let _e674 = (*leakSeed);
        param_66 = _e674;
        param_67 = 91f;
        let _e675 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_66), (&param_67));
        let _e676 = (*leakSeed);
        param_68 = _e676;
        param_69 = 92f;
        let _e677 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_68), (&param_69));
        local_3 = (vec2<f32>(_e675, _e677) * 60f);
    } else {
        local_3 = vec2<f32>(0f, 0f);
    }
    let _e680 = local_3;
    sv = _e680;
    let _e681 = (*outSize);
    let _e683 = mx_1;
    hx = ((_e681 * 0.5f) / vec2(_e683));
    let _e686 = fuv;
    let _e689 = (*outSize);
    let _e691 = mx_1;
    Q_1 = (((_e686 - vec2(0.5f)) * _e689) / vec2(_e691));
    let _e694 = (*leakType);
    ty = i32((_e694 + 0.5f));
    let _e697 = (*leakAngle);
    a0_ = (_e697 * 0.017453292f);
    let _e699 = a0_;
    let _e701 = a0_;
    dir = vec2<f32>(cos(_e699), -(sin(_e701)));
    let _e706 = dir[1u];
    let _e709 = dir[0u];
    per = vec2<f32>(-(_e706), _e709);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e711 = ty;
    if (_e711 == 0i) {
        i_9 = 0i;
        loop {
            let _e713 = i_9;
            if (_e713 < 2i) {
                let _e715 = i_9;
                fi = f32(_e715);
                let _e717 = a0_;
                let _e718 = fi;
                ang_1 = (_e717 + (_e718 * 2.4f));
                let _e721 = ang_1;
                let _e723 = ang_1;
                dr = vec2<f32>(cos(_e721), -(sin(_e723)));
                let _e727 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e727 * 0.6f));
                let _e730 = fuv;
                let _e731 = sc;
                let _e733 = (*outSize);
                let _e735 = mx_1;
                q_2 = (((_e730 - _e731) * _e733) / vec2(_e735));
                let _e738 = q_2;
                dist = length(_e738);
                let _e740 = q_2;
                let _e742 = dr[1u];
                let _e745 = dr[0u];
                along = dot(_e740, vec2<f32>(-(_e742), _e745));
                let _e748 = q_2;
                let _e749 = dr;
                radial = dot(_e748, _e749);
                let _e751 = q_2;
                let _e755 = fi;
                let _e759 = sv;
                let _e761 = fi;
                param_70 = ((((_e751 * 3f) + vec2(11f)) + vec2((_e755 * 17f))) + _e759);
                param_71 = 0.9f;
                param_72 = (5f + _e761);
                let _e763 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_70), (&param_71), (&param_72));
                n1_ = _e763;
                let _e764 = along;
                let _e766 = radial;
                let _e769 = fi;
                let _e773 = sv;
                let _e775 = fi;
                param_73 = ((vec2<f32>((_e764 * 5f), (_e766 * 0.8f)) + vec2((_e769 * 13f))) + _e773);
                param_74 = 0.8f;
                param_75 = (9f + _e775);
                let _e777 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_73), (&param_74), (&param_75));
                streak = _e777;
                let _e778 = dist;
                prof = exp((-(_e778) * 2.7f));
                let _e782 = prof;
                let _e783 = n1_;
                let _e788 = streak;
                let _e793 = (*leak);
                let _e796 = fi;
                L_1 = (((((_e782 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e783)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e788)))) * _e793) * 1.4f) / (1f + (0.9f * _e796)));
                let _e800 = (*leakHue);
                let _e801 = fi;
                let _e804 = L_1;
                param_76 = _e804;
                param_77 = (_e800 + (_e801 * 28f));
                let _e805 = leakColor_u0028_f1_u003b_f1_u003b((&param_76), (&param_77));
                param_78 = _e805;
                let _e806 = toLin22_u0028_vf3_u003b((&param_78));
                let _e807 = L_1;
                let _e810 = acc_1;
                acc_1 = (_e810 + ((_e806 * _e807) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e812 = i_9;
                i_9 = (_e812 + 1i);
            }
        }
    } else {
        let _e814 = ty;
        if (_e814 == 1i) {
            let _e817 = hx[0u];
            let _e819 = dir[0u];
            let _e824 = hx[1u];
            let _e826 = dir[1u];
            tt = min((_e817 / max(abs(_e819), 0.001f)), (_e824 / max(abs(_e826), 0.001f)));
            let _e831 = dir;
            let _e832 = tt;
            sc_1 = ((_e831 * _e832) * 1.02f);
            let _e835 = Q_1;
            let _e836 = sc_1;
            dist_1 = length((_e835 - _e836));
            let _e839 = Q_1;
            let _e843 = sv;
            param_79 = (((_e839 * 2.4f) + vec2(7f)) + _e843);
            param_80 = 0.9f;
            param_81 = 21f;
            let _e845 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_79), (&param_80), (&param_81));
            n1_1 = _e845;
            let _e846 = dist_1;
            let _e851 = n1_1;
            let _e856 = (*leak);
            L_2 = (((exp(-(pow((_e846 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e851)))) * _e856) * 1.7f);
            let _e859 = L_2;
            param_82 = _e859;
            let _e860 = (*leakHue);
            param_83 = _e860;
            let _e861 = leakColor_u0028_f1_u003b_f1_u003b((&param_82), (&param_83));
            param_84 = _e861;
            let _e862 = toLin22_u0028_vf3_u003b((&param_84));
            let _e863 = L_2;
            let _e866 = acc_1;
            acc_1 = (_e866 + ((_e862 * _e863) * 0.8f));
        } else {
            let _e868 = ty;
            if (_e868 == 2i) {
                let _e870 = Q_1;
                let _e871 = dir;
                sp = dot(_e870, _e871);
                let _e873 = Q_1;
                let _e874 = per;
                tp = dot(_e873, _e874);
                let _e876 = sp;
                z1_ = ((_e876 - 0.27f) / 0.085f);
                let _e879 = sp;
                z2_ = ((_e879 - 0.27f) / 0.34f);
                let _e882 = z1_;
                let _e884 = z1_;
                let _e887 = z2_;
                let _e889 = z2_;
                band = (exp((-(_e882) * _e884)) + (0.35f * exp((-(_e887) * _e889))));
                let _e894 = tp;
                let _e899 = sv;
                param_85 = ((vec2<f32>((_e894 * 3.2f), 0.5f) + vec2(31f)) + _e899);
                param_86 = 0.8f;
                param_87 = 31f;
                let _e901 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_85), (&param_86), (&param_87));
                v_3 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e901)));
                let _e905 = band;
                let _e906 = v_3;
                let _e908 = tp;
                let _e913 = (*leak);
                L_3 = ((((_e905 * _e906) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e908)))) * _e913) * 1.4f);
                let _e916 = (*leakHue);
                let _e917 = sp;
                let _e920 = L_3;
                param_88 = _e920;
                param_89 = (_e916 + (14f * _e917));
                let _e921 = leakColor_u0028_f1_u003b_f1_u003b((&param_88), (&param_89));
                param_90 = _e921;
                let _e922 = toLin22_u0028_vf3_u003b((&param_90));
                let _e923 = L_3;
                let _e926 = acc_1;
                acc_1 = (_e926 + ((_e922 * _e923) * 0.8f));
            } else {
                let _e928 = ty;
                if (_e928 == 3i) {
                    let _e931 = hx[0u];
                    let _e933 = dir[0u];
                    let _e938 = hx[1u];
                    let _e940 = dir[1u];
                    tt_1 = min((_e931 / max(abs(_e933), 0.001f)), (_e938 / max(abs(_e940), 0.001f)));
                    let _e945 = dir;
                    let _e946 = tt_1;
                    sc_2 = ((_e945 * _e946) * 1.05f);
                    let _e949 = dir;
                    ax = -(_e949);
                    let _e951 = Q_1;
                    let _e952 = sc_2;
                    r_2 = (_e951 - _e952);
                    let _e954 = r_2;
                    let _e955 = ax;
                    along_1 = dot(_e954, _e955);
                    let _e957 = r_2;
                    let _e959 = ax[1u];
                    let _e962 = ax[0u];
                    lat = dot(_e957, vec2<f32>(-(_e959), _e962));
                    let _e965 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e965, 0f)));
                    let _e969 = lat;
                    let _e971 = along_1;
                    let _e976 = sv;
                    param_91 = ((vec2<f32>((_e969 * 7f), (_e971 * 2f)) + vec2(41f)) + _e976);
                    param_92 = 0.8f;
                    param_93 = 33f;
                    let _e978 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_91), (&param_92), (&param_93));
                    n1_2 = _e978;
                    let _e979 = lat;
                    let _e980 = w_1;
                    zl = (_e979 / _e980);
                    let _e982 = zl;
                    let _e984 = zl;
                    let _e987 = along_1;
                    let _e993 = along_1;
                    let _e996 = n1_2;
                    let _e1001 = (*leak);
                    L_4 = (((((exp((-(_e982) * _e984)) * exp((-(max(_e987, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e993)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e996)))) * _e1001) * 2f);
                    let _e1004 = (*leakHue);
                    let _e1005 = along_1;
                    let _e1008 = L_4;
                    param_94 = _e1008;
                    param_95 = (_e1004 + (20f * _e1005));
                    let _e1009 = leakColor_u0028_f1_u003b_f1_u003b((&param_94), (&param_95));
                    param_96 = _e1009;
                    let _e1010 = toLin22_u0028_vf3_u003b((&param_96));
                    let _e1011 = L_4;
                    let _e1014 = acc_1;
                    acc_1 = (_e1014 + ((_e1010 * _e1011) * 0.8f));
                } else {
                    let _e1016 = ty;
                    if (_e1016 == 4i) {
                        let _e1018 = Q_1;
                        let _e1019 = dir;
                        let _e1021 = dir;
                        let _e1023 = hx;
                        sp_1 = (dot(_e1018, _e1019) / max(dot(abs(_e1021), _e1023), 0.001f));
                        let _e1027 = Q_1;
                        let _e1031 = sv;
                        param_97 = (((_e1027 * 1.7f) + vec2(3f)) + _e1031);
                        param_98 = 1f;
                        param_99 = 41f;
                        let _e1033 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_97), (&param_98), (&param_99));
                        n1_3 = _e1033;
                        let _e1034 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1034);
                        let _e1036 = sm;
                        let _e1037 = sm;
                        let _e1039 = n1_3;
                        let _e1044 = (*leak);
                        L_5 = ((((_e1036 * _e1037) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1039)))) * _e1044) * 1.15f);
                        let _e1047 = (*leakHue);
                        let _e1048 = sp_1;
                        let _e1051 = L_5;
                        param_100 = _e1051;
                        param_101 = (_e1047 + (22f * _e1048));
                        let _e1052 = leakColor_u0028_f1_u003b_f1_u003b((&param_100), (&param_101));
                        param_102 = _e1052;
                        let _e1053 = toLin22_u0028_vf3_u003b((&param_102));
                        let _e1054 = L_5;
                        let _e1057 = acc_1;
                        acc_1 = (_e1057 + ((_e1053 * _e1054) * 0.8f));
                    } else {
                        let _e1059 = ty;
                        if (_e1059 == 6i) {
                            let _e1061 = (*leakSeed);
                            s_2 = (_e1061 + 1f);
                            let _e1063 = s_2;
                            param_103 = _e1063;
                            param_104 = 1f;
                            let _e1064 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_103), (&param_104));
                            ns = (1i + i32(floor((_e1064 * 2.999f))));
                            i_10 = 0i;
                            loop {
                                let _e1069 = i_10;
                                if (_e1069 < 3i) {
                                    let _e1071 = i_10;
                                    let _e1072 = ns;
                                    if (_e1071 >= _e1072) {
                                        break;
                                    }
                                    let _e1074 = i_10;
                                    fi_1 = f32(_e1074);
                                    let _e1076 = fi_1;
                                    k_2 = (10f * _e1076);
                                    let _e1078 = a0_;
                                    let _e1079 = k_2;
                                    let _e1081 = s_2;
                                    param_105 = _e1081;
                                    param_106 = (2f + _e1079);
                                    let _e1082 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_105), (&param_106));
                                    let _e1086 = fi_1;
                                    let _e1087 = k_2;
                                    let _e1089 = s_2;
                                    param_107 = _e1089;
                                    param_108 = (3f + _e1087);
                                    let _e1090 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_107), (&param_108));
                                    ang_2 = ((_e1078 + ((_e1082 - 0.5f) * 5.4f)) + (_e1086 * (1.5f + (1.8f * _e1090))));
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
                                    let _e1119 = k_2;
                                    let _e1121 = s_2;
                                    param_109 = _e1121;
                                    param_110 = (4f + _e1119);
                                    let _e1122 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_109), (&param_110));
                                    sc_3 = ((_e1116 * _e1117) * mix(0.8f, 1.14f, _e1122));
                                    let _e1125 = k_2;
                                    let _e1127 = s_2;
                                    param_111 = _e1127;
                                    param_112 = (5f + _e1125);
                                    let _e1128 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_111), (&param_112));
                                    phi = (_e1128 * 6.2832f);
                                    let _e1130 = k_2;
                                    let _e1132 = s_2;
                                    param_113 = _e1132;
                                    param_114 = (6f + _e1130);
                                    let _e1133 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_113), (&param_114));
                                    st = _e1133;
                                    let _e1134 = phi;
                                    let _e1136 = phi;
                                    e1_ = vec2<f32>(cos(_e1134), sin(_e1136));
                                    let _e1140 = e1_[1u];
                                    let _e1143 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1140), _e1143);
                                    let _e1145 = k_2;
                                    let _e1147 = s_2;
                                    param_115 = _e1147;
                                    param_116 = (7f + _e1145);
                                    let _e1148 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_115), (&param_116));
                                    ra = mix(0.12f, 0.52f, _e1148);
                                    let _e1150 = ra;
                                    let _e1151 = k_2;
                                    let _e1153 = s_2;
                                    param_117 = _e1153;
                                    param_118 = (8f + _e1151);
                                    let _e1154 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_117), (&param_118));
                                    rb = (_e1150 * mix(0.22f, 1f, _e1154));
                                    let _e1157 = st;
                                    let _e1159 = st;
                                    if ((_e1157 > 0.34f) && (_e1159 < 0.67f)) {
                                        let _e1162 = k_2;
                                        let _e1164 = s_2;
                                        param_119 = _e1164;
                                        param_120 = (9f + _e1162);
                                        let _e1165 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_119), (&param_120));
                                        ra = mix(0.55f, 1.1f, _e1165);
                                        let _e1167 = k_2;
                                        let _e1169 = s_2;
                                        param_121 = _e1169;
                                        param_122 = (10f + _e1167);
                                        let _e1170 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_121), (&param_122));
                                        rb = mix(0.035f, 0.11f, _e1170);
                                    }
                                    let _e1172 = Q_1;
                                    let _e1173 = sc_3;
                                    q_3 = (_e1172 - _e1173);
                                    let _e1175 = q_3;
                                    let _e1176 = e1_;
                                    let _e1178 = ra;
                                    uu = (dot(_e1175, _e1176) / _e1178);
                                    let _e1180 = q_3;
                                    let _e1181 = e2_;
                                    let _e1183 = rb;
                                    vv = (dot(_e1180, _e1181) / _e1183);
                                    let _e1185 = uu;
                                    let _e1186 = uu;
                                    let _e1188 = vv;
                                    let _e1189 = vv;
                                    d2_ = ((_e1185 * _e1186) + (_e1188 * _e1189));
                                    let _e1192 = d2_;
                                    lobe = exp((-(pow(_e1192, 0.8f)) * 1.3f));
                                    let _e1197 = st;
                                    if (_e1197 >= 0.67f) {
                                        let _e1199 = k_2;
                                        let _e1201 = s_2;
                                        param_123 = _e1201;
                                        param_124 = (11f + _e1199);
                                        let _e1202 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_123), (&param_124));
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
                                    param_125 = (((vec2<f32>((_e1225 * 2.2f), (_e1227 * 3.4f)) + vec2(60f)) + vec2((_e1232 * 9f))) + _e1236);
                                    param_126 = 0.85f;
                                    param_127 = (61f + (_e1238 * 7f));
                                    let _e1241 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_125), (&param_126), (&param_127));
                                    n1_4 = _e1241;
                                    let _e1242 = k_2;
                                    let _e1244 = s_2;
                                    param_128 = _e1244;
                                    param_129 = (12f + _e1242);
                                    let _e1245 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_128), (&param_129));
                                    let _e1247 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1245) / (1f + (0.55f * _e1247)));
                                    let _e1251 = lobe;
                                    let _e1252 = n1_4;
                                    let _e1257 = amp;
                                    let _e1259 = (*leak);
                                    L_6 = ((((_e1251 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1252)))) * _e1257) * _e1259) * 1.7f);
                                    let _e1262 = (*leakHue);
                                    let _e1263 = k_2;
                                    let _e1265 = s_2;
                                    param_130 = _e1265;
                                    param_131 = (13f + _e1263);
                                    let _e1266 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_130), (&param_131));
                                    hue_1 = (_e1262 + ((_e1266 - 0.5f) * 80f));
                                    let _e1270 = L_6;
                                    param_132 = _e1270;
                                    let _e1271 = hue_1;
                                    param_133 = _e1271;
                                    let _e1272 = leakColor_u0028_f1_u003b_f1_u003b((&param_132), (&param_133));
                                    param_134 = _e1272;
                                    let _e1273 = toLin22_u0028_vf3_u003b((&param_134));
                                    let _e1274 = L_6;
                                    let _e1277 = acc_1;
                                    acc_1 = (_e1277 + ((_e1273 * _e1274) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1279 = i_10;
                                    i_10 = (_e1279 + 1i);
                                }
                            }
                        } else {
                            let _e1282 = hx[0u];
                            let _e1284 = Q_1[0u];
                            let _e1288 = hx[1u];
                            let _e1290 = Q_1[1u];
                            e_7 = min((_e1282 - abs(_e1284)), (_e1288 - abs(_e1290)));
                            let _e1295 = Q_1[1u];
                            let _e1297 = Q_1[0u];
                            an = atan2(_e1295, _e1297);
                            let _e1299 = Q_1;
                            let _e1300 = Q_1;
                            ud = (_e1299 / vec2(max(length(_e1300), 0.001f)));
                            let _e1305 = ud;
                            let _e1307 = e_7;
                            let _e1309 = e_7;
                            let _e1316 = sv;
                            param_135 = ((((_e1305 * 2.4f) + vec2<f32>((_e1307 * 4f), (-(_e1309) * 2.6f))) + vec2(17f)) + _e1316);
                            param_136 = 0.8f;
                            param_137 = 51f;
                            let _e1318 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_135), (&param_136), (&param_137));
                            n1_5 = _e1318;
                            let _e1319 = Q_1;
                            let _e1323 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1319 + vec2(0.0001f))), _e1323), -1f, 1f)));
                            let _e1328 = e_7;
                            let _e1333 = n1_5;
                            let _e1338 = side;
                            let _e1340 = (*leak);
                            L_7 = ((((exp((-(max(_e1328, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1333)))) * _e1338) * _e1340) * 1.15f);
                            let _e1343 = (*leakHue);
                            let _e1344 = an;
                            let _e1348 = L_7;
                            param_138 = _e1348;
                            param_139 = (_e1343 + (30f * sin(_e1344)));
                            let _e1349 = leakColor_u0028_f1_u003b_f1_u003b((&param_138), (&param_139));
                            param_140 = _e1349;
                            let _e1350 = toLin22_u0028_vf3_u003b((&param_140));
                            let _e1351 = L_7;
                            let _e1354 = acc_1;
                            acc_1 = (_e1354 + ((_e1350 * _e1351) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1356 = acc_1;
    return _e1356;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_141: vec2<f32>;
    var param_142: vec2<f32>;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;
    var param_147: f32;

    let _e506 = (*fuvDown_1);
    param_141 = _e506;
    let _e507 = (*outSize_1);
    param_142 = _e507;
    let _e510 = unnamed_1.B_P[29i];
    param_143 = _e510;
    let _e513 = unnamed_1.B_P[32i];
    param_144 = _e513;
    let _e516 = unnamed_1.B_P[33i];
    param_145 = _e516;
    let _e519 = unnamed_1.B_P[31i];
    param_146 = _e519;
    let _e522 = unnamed_1.B_P[30i];
    param_147 = _e522;
    let _e523 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147));
    return _e523;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e503 = (*fuv_1);
    fr = (length((_e503 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e507 = fr;
    let _e510 = unnamed_1.B_P[18i];
    fo = exp(-(pow((_e507 / (0.35f + (0.65f * _e510))), 2f)));
    let _e517 = (*lin);
    fl = pow(max(_e517, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e520 = (*lin);
    let _e523 = unnamed_1.B_P[17i];
    let _e525 = fo;
    let _e530 = fl;
    let _e533 = unnamed_1.B_P[17i];
    let _e535 = fo;
    o_1 = ((_e520 * (1f - ((0.8f * _e523) * (1f - _e525)))) + (_e530 * ((2.3f * _e533) * _e535)));
    let _e539 = (*lin);
    let _e540 = o_1;
    let _e543 = unnamed_1.B_P[19i];
    return mix(_e539, _e540, vec3(_e543));
}

fn lyLum_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> f32 {
    let _e498 = (*c_12);
    return dot(_e498, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_13: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_148: vec3<f32>;
    var n: f32;
    var x_9: f32;

    let _e502 = (*c_13);
    param_148 = _e502;
    let _e503 = lyLum_u0028_vf3_u003b((&param_148));
    l_3 = _e503;
    let _e505 = (*c_13)[0u];
    let _e507 = (*c_13)[1u];
    let _e509 = (*c_13)[2u];
    n = min(_e505, min(_e507, _e509));
    let _e513 = (*c_13)[0u];
    let _e515 = (*c_13)[1u];
    let _e517 = (*c_13)[2u];
    x_9 = max(_e513, max(_e515, _e517));
    let _e520 = n;
    if (_e520 < 0f) {
        let _e522 = l_3;
        let _e523 = (*c_13);
        let _e524 = l_3;
        let _e527 = l_3;
        let _e529 = l_3;
        let _e530 = n;
        (*c_13) = (vec3(_e522) + (((_e523 - vec3(_e524)) * _e527) / vec3(max((_e529 - _e530), 0.00001f))));
    }
    let _e537 = x_9;
    if (_e537 > 1f) {
        let _e539 = l_3;
        let _e540 = (*c_13);
        let _e541 = l_3;
        let _e544 = l_3;
        let _e547 = x_9;
        let _e548 = l_3;
        (*c_13) = (vec3(_e539) + (((_e540 - vec3(_e541)) * (1f - _e544)) / vec3(max((_e547 - _e548), 0.00001f))));
    }
    let _e555 = (*c_13);
    return _e555;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_14: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_149: vec3<f32>;
    var param_150: vec3<f32>;

    let _e501 = (*c_14);
    let _e502 = (*l_4);
    let _e503 = (*c_14);
    param_149 = _e503;
    let _e504 = lyLum_u0028_vf3_u003b((&param_149));
    param_150 = (_e501 + vec3((_e502 - _e504)));
    let _e508 = lyClip_u0028_vf3_u003b((&param_150));
    return _e508;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_151: vec3<f32>;
    var param_152: vec3<f32>;
    var param_153: f32;
    var param_154: vec3<f32>;
    var param_155: vec3<f32>;
    var param_156: f32;

    let _e507 = (*m_2);
    if (_e507 == 1i) {
        let _e509 = (*B);
        let _e510 = (*S);
        return (_e509 * _e510);
    }
    let _e512 = (*m_2);
    if (_e512 == 2i) {
        let _e514 = (*B);
        let _e517 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e514) * (vec3(1f) - _e517)));
    }
    let _e523 = (*m_2);
    if (_e523 == 3i) {
        let _e525 = (*B);
        let _e527 = (*S);
        let _e529 = (*B);
        let _e533 = (*S);
        let _e539 = (*B);
        return mix(((_e525 * 2f) * _e527), (vec3(1f) - (((vec3(1f) - _e529) * 2f) * (vec3(1f) - _e533))), step(vec3(0.5f), _e539));
    }
    let _e543 = (*m_2);
    if (_e543 == 4i) {
        let _e545 = (*B);
        let _e549 = (*B);
        let _e553 = (*B);
        let _e555 = (*B);
        let _e558 = (*B);
        D = mix((((((_e545 * 16f) - vec3(12f)) * _e549) + vec3(4f)) * _e553), sqrt(max(_e555, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e558));
        let _e562 = (*B);
        let _e563 = (*S);
        let _e567 = (*B);
        let _e569 = (*B);
        let _e574 = (*B);
        let _e575 = (*S);
        let _e579 = D;
        let _e580 = (*B);
        let _e584 = (*S);
        return mix((_e562 - (((vec3(1f) - (_e563 * 2f)) * _e567) * (vec3(1f) - _e569))), (_e574 + (((_e575 * 2f) - vec3(1f)) * (_e579 - _e580))), step(vec3(0.5f), _e584));
    }
    let _e588 = (*m_2);
    if (_e588 == 5i) {
        let _e590 = (*B);
        let _e592 = (*S);
        let _e594 = (*B);
        let _e598 = (*S);
        let _e604 = (*S);
        return mix(((_e590 * 2f) * _e592), (vec3(1f) - (((vec3(1f) - _e594) * 2f) * (vec3(1f) - _e598))), step(vec3(0.5f), _e604));
    }
    let _e608 = (*m_2);
    if (_e608 == 6i) {
        let _e610 = (*B);
        let _e611 = (*S);
        return min(_e610, _e611);
    }
    let _e613 = (*m_2);
    if (_e613 == 7i) {
        let _e615 = (*B);
        let _e616 = (*S);
        return max(_e615, _e616);
    }
    let _e618 = (*m_2);
    if (_e618 == 8i) {
        let _e620 = (*B);
        let _e621 = (*S);
        return min((_e620 / max((vec3(1f) - _e621), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e627 = (*m_2);
    if (_e627 == 9i) {
        let _e629 = (*B);
        let _e632 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e629) / max(_e632, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e638 = (*m_2);
    if (_e638 == 10i) {
        let _e640 = (*B);
        let _e641 = (*S);
        return abs((_e640 - _e641));
    }
    let _e644 = (*m_2);
    if (_e644 == 11i) {
        let _e646 = (*B);
        let _e647 = (*S);
        let _e649 = (*B);
        let _e651 = (*S);
        return ((_e646 + _e647) - ((_e649 * 2f) * _e651));
    }
    let _e654 = (*m_2);
    if (_e654 == 12i) {
        let _e656 = (*B);
        let _e657 = (*S);
        return min((_e656 + _e657), vec3<f32>(1f, 1f, 1f));
    }
    let _e660 = (*m_2);
    if (_e660 == 13i) {
        let _e662 = (*B);
        param_151 = _e662;
        let _e663 = lyLum_u0028_vf3_u003b((&param_151));
        let _e664 = (*S);
        param_152 = _e664;
        param_153 = _e663;
        let _e665 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_152), (&param_153));
        return _e665;
    }
    let _e666 = (*m_2);
    if (_e666 == 14i) {
        let _e668 = (*S);
        param_154 = _e668;
        let _e669 = lyLum_u0028_vf3_u003b((&param_154));
        let _e670 = (*B);
        param_155 = _e670;
        param_156 = _e669;
        let _e671 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_155), (&param_156));
        return _e671;
    }
    let _e672 = (*S);
    return _e672;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_11: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e500 = (*i_11);
    if (_e500 == 0i) {
        let _e502 = (*uv_6);
        let _e503 = (*lod_6);
        let _e504 = textureSampleLevel(T_ly0_, sDust, _e502, _e503);
        return _e504;
    }
    let _e505 = (*i_11);
    if (_e505 == 1i) {
        let _e507 = (*uv_6);
        let _e508 = (*lod_6);
        let _e509 = textureSampleLevel(T_ly1_, sDust, _e507, _e508);
        return _e509;
    }
    let _e510 = (*i_11);
    if (_e510 == 2i) {
        let _e512 = (*uv_6);
        let _e513 = (*lod_6);
        let _e514 = textureSampleLevel(T_ly2_, sDust, _e512, _e513);
        return _e514;
    }
    let _e515 = (*uv_6);
    let _e516 = (*lod_6);
    let _e517 = textureSampleLevel(T_ly3_, sDust, _e515, _e516);
    return _e517;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_157: f32;
    var param_158: f32;
    var param_159: f32;

    let _e502 = (*v_4)[0u];
    param_157 = max(_e502, 0f);
    let _e504 = l2s1_u0028_f1_u003b((&param_157));
    let _e506 = (*v_4)[1u];
    param_158 = max(_e506, 0f);
    let _e508 = l2s1_u0028_f1_u003b((&param_158));
    let _e510 = (*v_4)[2u];
    param_159 = max(_e510, 0f);
    let _e512 = l2s1_u0028_f1_u003b((&param_159));
    return vec3<f32>(_e504, _e508, _e512);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e500 = (*r_3);
    (*r_3) = clamp(_e500, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e502 = (*r_3);
    l_5 = dot(_e502, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e504 = l_5;
    let _e506 = (*r_3);
    let _e507 = l_5;
    let _e510 = (*k_3);
    return clamp((vec3(_e504) + ((_e506 - vec3(_e507)) * _e510)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e501 = (*y_4);
    l_6 = log2((max(_e501, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e506 = l_6;
    let _e507 = (*contrast);
    y2_ = (exp2((_e506 * _e507)) * 0.18f);
    let _e511 = y2_;
    return (max((_e511 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_8: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e499 = (*e_8);
    let _e500 = (*k_4);
    let _e501 = (*e_8);
    return (_e499 / (vec3(1f) + (_e501 * _e500)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_5: ptr<function, f32>) -> vec3<f32> {
    let _e499 = (*y_5);
    let _e500 = (*k_5);
    let _e501 = (*y_5);
    return (_e499 / (vec3(1f) - (clamp(_e501, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e500)));
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_15: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_2: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
    var B_1: vec3<f32>;
    var param_160: vec3<f32>;
    var T: vec3<f32>;
    var param_161: vec3<f32>;
    var k_6: f32;
    var E: vec3<f32>;
    var param_162: vec3<f32>;
    var param_163: f32;
    var param_164: vec3<f32>;
    var param_165: f32;
    var r_4: vec3<f32>;
    var param_166: vec3<f32>;
    var param_167: f32;
    var param_168: vec3<f32>;
    var param_169: f32;
    var param_170: vec3<f32>;
    var param_171: f32;
    var k_7: f32;
    var sky: vec3<f32>;
    var Ti: vec3<f32>;
    var param_172: vec3<f32>;
    var param_173: f32;
    var inside: vec3<f32>;
    var param_174: vec3<f32>;
    var param_175: f32;
    var outside: vec3<f32>;
    var param_176: vec3<f32>;
    var param_177: f32;
    var E_1: vec3<f32>;
    var param_178: vec3<f32>;
    var param_179: f32;
    var param_180: vec3<f32>;
    var param_181: f32;
    var param_182: vec3<f32>;
    var param_183: f32;
    var param_184: vec3<f32>;
    var param_185: f32;
    var param_186: vec3<f32>;
    var param_187: f32;
    var H: vec3<f32>;
    var param_188: vec3<f32>;
    var param_189: f32;
    var param_190: vec3<f32>;
    var param_191: f32;
    var b2_: vec3<f32>;
    var param_192: vec3<f32>;
    var t2_: vec3<f32>;
    var param_193: vec3<f32>;
    var param_194: vec3<f32>;
    var param_195: vec3<f32>;

    let _e553 = (*c_15);
    param_160 = clamp(_e553, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e555 = s2l_u0028_vf3_u003b((&param_160));
    B_1 = _e555;
    let _e556 = (*S_1);
    param_161 = clamp(_e556, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e558 = s2l_u0028_vf3_u003b((&param_161));
    T = _e558;
    let _e559 = (*mode);
    let _e561 = (*mode);
    if ((_e559 == 15i) || (_e561 == 16i)) {
        let _e564 = (*mode);
        k_6 = select(0.55f, 0.82f, (_e564 == 15i));
        let _e567 = B_1;
        param_162 = _e567;
        let _e568 = k_6;
        param_163 = _e568;
        let _e569 = deExpand_u0028_vf3_u003b_f1_u003b((&param_162), (&param_163));
        let _e571 = (*Dp)[2u];
        let _e574 = T;
        param_164 = _e574;
        let _e575 = k_6;
        param_165 = _e575;
        let _e576 = deExpand_u0028_vf3_u003b_f1_u003b((&param_164), (&param_165));
        let _e578 = (*Dp)[1u];
        let _e581 = (*w_2);
        E = ((_e569 * exp2(_e571)) + ((_e576 * exp2(_e578)) * _e581));
        let _e584 = E;
        param_166 = _e584;
        let _e585 = k_6;
        param_167 = _e585;
        let _e586 = deCompress_u0028_vf3_u003b_f1_u003b((&param_166), (&param_167));
        let _e587 = (*mode);
        param_168 = _e586;
        param_169 = select(1.2544f, 1.12f, (_e587 == 15i));
        let _e590 = dePrint_u0028_vf3_u003b_f1_u003b((&param_168), (&param_169));
        r_4 = _e590;
        let _e591 = (*mode);
        let _e594 = r_4;
        param_170 = _e594;
        param_171 = select(1.232f, 1.12f, (_e591 == 15i));
        let _e595 = deSat_u0028_vf3_u003b_f1_u003b((&param_170), (&param_171));
        r_4 = _e595;
    } else {
        let _e596 = (*mode);
        if (_e596 == 22i) {
            k_7 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e598 = T;
            param_172 = _e598;
            let _e599 = k_7;
            param_173 = _e599;
            let _e600 = deExpand_u0028_vf3_u003b_f1_u003b((&param_172), (&param_173));
            let _e601 = (*w_2);
            Ti = (_e600 * _e601);
            let _e603 = B_1;
            param_174 = _e603;
            let _e604 = k_7;
            param_175 = _e604;
            let _e605 = deExpand_u0028_vf3_u003b_f1_u003b((&param_174), (&param_175));
            let _e607 = (*Dp)[2u];
            let _e611 = Ti;
            let _e613 = (*Dp)[1u];
            inside = ((_e605 * exp2((-2f + _e607))) + (_e611 * exp2((-0.25f + _e613))));
            let _e618 = sky;
            param_176 = _e618;
            let _e619 = k_7;
            param_177 = _e619;
            let _e620 = deExpand_u0028_vf3_u003b_f1_u003b((&param_176), (&param_177));
            let _e621 = Ti;
            let _e623 = (*Dp)[1u];
            outside = (_e620 + (_e621 * exp2((-2.5f + _e623))));
            let _e628 = outside;
            let _e629 = inside;
            let _e630 = (*pm);
            E_1 = mix(_e628, _e629, vec3(clamp(_e630, 0f, 1f)));
            let _e634 = E_1;
            param_178 = _e634;
            let _e635 = k_7;
            param_179 = _e635;
            let _e636 = deCompress_u0028_vf3_u003b_f1_u003b((&param_178), (&param_179));
            param_180 = _e636;
            param_181 = 1.15f;
            let _e637 = dePrint_u0028_vf3_u003b_f1_u003b((&param_180), (&param_181));
            param_182 = _e637;
            param_183 = 1.1f;
            let _e638 = deSat_u0028_vf3_u003b_f1_u003b((&param_182), (&param_183));
            r_4 = _e638;
        } else {
            let _e639 = (*mode);
            if (_e639 == 17i) {
                let _e641 = B_1;
                let _e642 = T;
                let _e644 = (*Dp)[1u];
                let _e651 = (*w_2);
                r_4 = (_e641 * (vec3(1f) + ((clamp((_e642 * exp2((_e644 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e651)));
                let _e656 = r_4;
                param_184 = clamp(_e656, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_185 = 1.064f;
                let _e658 = dePrint_u0028_vf3_u003b_f1_u003b((&param_184), (&param_185));
                param_186 = _e658;
                param_187 = 1.12f;
                let _e659 = deSat_u0028_vf3_u003b_f1_u003b((&param_186), (&param_187));
                r_4 = _e659;
            } else {
                let _e660 = (*mode);
                if (_e660 == 18i) {
                    let _e662 = B_1;
                    let _e664 = T;
                    let _e666 = B_1;
                    let _e667 = T;
                    H = (((_e662 * 2f) * _e664) / max((_e666 + _e667), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e671 = B_1;
                    let _e672 = H;
                    let _e673 = (*w_2);
                    param_188 = mix(_e671, _e672, vec3(_e673));
                    param_189 = 1.12f;
                    let _e676 = dePrint_u0028_vf3_u003b_f1_u003b((&param_188), (&param_189));
                    param_190 = _e676;
                    param_191 = 1.12f;
                    let _e677 = deSat_u0028_vf3_u003b_f1_u003b((&param_190), (&param_191));
                    r_4 = _e677;
                } else {
                    let _e678 = (*c_15);
                    param_192 = _e678;
                    let _e679 = toLin22_u0028_vf3_u003b((&param_192));
                    let _e681 = (*Dp)[2u];
                    b2_ = (_e679 * exp2(_e681));
                    let _e684 = (*S_1);
                    param_193 = clamp(_e684, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e686 = toLin22_u0028_vf3_u003b((&param_193));
                    let _e688 = (*Dp)[1u];
                    t2_ = (_e686 * exp2(_e688));
                    let _e691 = (*mode);
                    if (_e691 == 19i) {
                        let _e693 = b2_;
                        let _e694 = b2_;
                        let _e695 = t2_;
                        let _e698 = (*w_2);
                        r_4 = mix(_e693, ((_e694 + _e695) * 0.5f), vec3(_e698));
                    } else {
                        let _e701 = (*mode);
                        if (_e701 == 20i) {
                            let _e703 = b2_;
                            let _e704 = b2_;
                            let _e705 = t2_;
                            let _e707 = (*w_2);
                            r_4 = mix(_e703, max(_e704, _e705), vec3(_e707));
                        } else {
                            let _e710 = b2_;
                            let _e711 = b2_;
                            let _e712 = t2_;
                            let _e714 = (*w_2);
                            r_4 = mix(_e710, min(_e711, _e712), vec3(_e714));
                        }
                    }
                    let _e717 = r_4;
                    param_194 = _e717;
                    let _e718 = toSrgb22_u0028_vf3_u003b((&param_194));
                    return _e718;
                }
            }
        }
    }
    let _e719 = r_4;
    param_195 = _e719;
    let _e720 = l2s_u0028_vf3_u003b((&param_195));
    return _e720;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_12: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e500 = (*i_12);
    if (_e500 == 0i) {
        let _e502 = (*uv_7);
        let _e503 = (*lod_7);
        let _e504 = textureSampleLevel(T_ly0_, sLin, _e502, _e503);
        return _e504;
    }
    let _e505 = (*i_12);
    if (_e505 == 1i) {
        let _e507 = (*uv_7);
        let _e508 = (*lod_7);
        let _e509 = textureSampleLevel(T_ly1_, sLin, _e507, _e508);
        return _e509;
    }
    let _e510 = (*i_12);
    if (_e510 == 2i) {
        let _e512 = (*uv_7);
        let _e513 = (*lod_7);
        let _e514 = textureSampleLevel(T_ly2_, sLin, _e512, _e513);
        return _e514;
    }
    let _e515 = (*uv_7);
    let _e516 = (*lod_7);
    let _e517 = textureSampleLevel(T_ly3_, sLin, _e515, _e516);
    return _e517;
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
    var param_196: i32;
    var param_197: vec2<f32>;
    var param_198: f32;
    var e_9: f32;
    var cov: f32;
    var param_199: i32;
    var param_200: vec3<f32>;
    var param_201: vec3<f32>;
    var param_202: f32;
    var param_203: vec4<f32>;
    var param_204: f32;
    var L_8: vec3<f32>;
    var param_205: vec2<f32>;
    var param_206: vec2<f32>;
    var param_207: f32;
    var param_208: f32;
    var param_209: f32;
    var param_210: f32;
    var param_211: f32;
    var param_212: vec3<f32>;
    var param_213: i32;
    var param_214: vec2<f32>;
    var param_215: f32;
    var D_1: vec4<f32>;
    var param_216: i32;
    var param_217: vec2<f32>;
    var param_218: f32;
    var amt: f32;
    var w1_2: f32;
    var w2_: f32;
    var lt: f32;
    var dk: f32;
    var param_219: i32;
    var param_220: vec3<f32>;
    var param_221: vec3<f32>;
    var param_222: i32;
    var param_223: vec3<f32>;
    var param_224: vec3<f32>;

    let _e564 = (*fuvDown_2)[0u];
    let _e566 = (*fuvDown_2)[1u];
    fuv_2 = vec2<f32>(_e564, (1f - _e566));
    let _e572 = unnamed_2.B_LY[0i][0u];
    nl = i32((_e572 + 0.5f));
    i_13 = 0i;
    loop {
        let _e575 = i_13;
        if (_e575 < 4i) {
            let _e577 = i_13;
            let _e578 = nl;
            if (_e577 >= _e578) {
                break;
            }
            let _e580 = i_13;
            let _e584 = unnamed_2.B_LY[(1i + _e580)];
            A = _e584;
            let _e586 = A[3u];
            let _e589 = (*stage);
            if (i32((_e586 + 0.5f)) != _e589) {
                continue;
            }
            let _e592 = A[0u];
            kind = i32((_e592 + 0.5f));
            let _e596 = A[2u];
            mode_1 = i32((_e596 + 0.5f));
            let _e600 = A[1u];
            op = _e600;
            let _e601 = i_13;
            let _e605 = unnamed_2.B_LY[(5i + _e601)];
            Bp = _e605;
            let _e606 = i_13;
            let _e610 = unnamed_2.B_LY[(9i + _e606)];
            Cp = _e610;
            let _e611 = i_13;
            let _e615 = unnamed_2.B_LY[(13i + _e611)];
            Dp_1 = _e615;
            let _e616 = (*c_16);
            Bc = clamp(_e616, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e618 = kind;
            if (_e618 == 0i) {
                let _e620 = Cp;
                sz = _e620.zw;
                let _e622 = fuv_2;
                let _e625 = (*outSize_2);
                let _e627 = Bp;
                let _e629 = (*outSize_2);
                q_4 = (((_e622 - vec2(0.5f)) * _e625) - (_e627.zw * _e629));
                let _e633 = Bp[1u];
                cs = cos(_e633);
                let _e636 = Bp[1u];
                sn = sin(_e636);
                let _e638 = cs;
                let _e640 = q_4[0u];
                let _e642 = sn;
                let _e644 = q_4[1u];
                let _e647 = sn;
                let _e650 = q_4[0u];
                let _e652 = cs;
                let _e654 = q_4[1u];
                q_4 = vec2<f32>(((_e638 * _e640) + (_e642 * _e644)), ((-(_e647) * _e650) + (_e652 * _e654)));
                let _e659 = (*outSize_2)[0u];
                let _e661 = sz[0u];
                let _e664 = (*outSize_2)[1u];
                let _e666 = sz[1u];
                let _e670 = Bp[0u];
                s0_ = (max((_e659 / _e661), (_e664 / _e666)) * _e670);
                let _e672 = q_4;
                let _e673 = s0_;
                let _e676 = Cp;
                let _e679 = sz;
                lp = (((_e672 / vec2(_e673)) * _e676.xy) + (_e679 * 0.5f));
                let _e682 = s0_;
                lod_8 = clamp(log2(max((1f / _e682), 1f)), 0f, 12f);
                let _e687 = lp;
                let _e688 = sz;
                tuv = clamp((_e687 / _e688), vec2(0f), vec2(1f));
                let _e694 = tuv[0u];
                let _e696 = tuv[1u];
                let _e699 = i_13;
                param_196 = _e699;
                param_197 = vec2<f32>(_e694, (1f - _e696));
                let _e700 = lod_8;
                param_198 = _e700;
                let _e701 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_196), (&param_197), (&param_198));
                T_1 = _e701;
                let _e703 = lp[0u];
                let _e705 = sz[0u];
                let _e707 = lp[0u];
                let _e711 = lp[1u];
                let _e713 = sz[1u];
                let _e715 = lp[1u];
                e_9 = min(min(_e703, (_e705 - _e707)), min(_e711, (_e713 - _e715)));
                let _e719 = e_9;
                let _e720 = s0_;
                cov = clamp(((_e719 * _e720) + 0.5f), 0f, 1f);
                let _e724 = T_1;
                S_2 = _e724.xyz;
                let _e727 = Dp_1[0u];
                if (_e727 > 0.5f) {
                    let _e729 = S_2;
                    S_2 = vec3(dot(_e729, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e732 = cov;
                let _e734 = T_1[3u];
                a_7 = (_e732 * _e734);
                let _e736 = mode_1;
                if (_e736 >= 15i) {
                    let _e738 = a_7;
                    let _e739 = op;
                    let _e742 = mode_1;
                    param_199 = _e742;
                    let _e743 = (*c_16);
                    param_200 = _e743;
                    let _e744 = S_2;
                    param_201 = _e744;
                    param_202 = clamp((_e738 * _e739), 0f, 1f);
                    let _e745 = Dp_1;
                    param_203 = _e745;
                    let _e746 = (*pm_1);
                    param_204 = _e746;
                    let _e747 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_199), (&param_200), (&param_201), (&param_202), (&param_203), (&param_204));
                    (*c_16) = _e747;
                    continue;
                }
            } else {
                let _e748 = kind;
                if (_e748 == 1i) {
                    let _e750 = (*fuvDown_2);
                    param_205 = _e750;
                    let _e751 = (*outSize_2);
                    param_206 = _e751;
                    let _e753 = Cp[0u];
                    param_207 = _e753;
                    let _e755 = Bp[1u];
                    param_208 = _e755;
                    let _e757 = Bp[3u];
                    param_209 = _e757;
                    let _e759 = Bp[2u];
                    param_210 = _e759;
                    let _e761 = Bp[0u];
                    param_211 = _e761;
                    let _e762 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210), (&param_211));
                    L_8 = _e762;
                    let _e763 = L_8;
                    param_212 = _e763;
                    let _e764 = toSrgb22_u0028_vf3_u003b((&param_212));
                    S_2 = clamp(_e764, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e767 = S_2[0u];
                    let _e769 = S_2[1u];
                    let _e771 = S_2[2u];
                    a_7 = clamp((max(_e767, max(_e769, _e771)) * 2.5f), 0f, 1f);
                } else {
                    let _e776 = kind;
                    if (_e776 == 3i) {
                        let _e778 = (*fuvDown_2);
                        let _e779 = Bp;
                        let _e782 = Bp;
                        let _e785 = i_13;
                        param_213 = _e785;
                        param_214 = ((_e778 - _e779.xy) * _e782.zw);
                        param_215 = 0f;
                        let _e786 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_213), (&param_214), (&param_215));
                        S_2 = _e786.xyz;
                        a_7 = 1f;
                        let _e788 = mode_1;
                        if (_e788 == 0i) {
                            let _e790 = (*c_16);
                            let _e791 = S_2;
                            let _e792 = op;
                            (*c_16) = mix(_e790, _e791, vec3(clamp(_e792, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e796 = fuv_2;
                        let _e797 = (*outSize_2);
                        let _e800 = (*outSize_2)[0u];
                        let _e802 = (*outSize_2)[1u];
                        let _e806 = i_13;
                        param_216 = _e806;
                        param_217 = ((_e796 * _e797) / vec2(max(_e800, _e802)));
                        let _e807 = (*dustLod);
                        param_218 = _e807;
                        let _e808 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_216), (&param_217), (&param_218));
                        D_1 = _e808;
                        let _e810 = Bp[0u];
                        amt = _e810;
                        let _e811 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e811);
                        let _e813 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e813);
                        let _e816 = D_1[0u];
                        let _e817 = w1_2;
                        let _e820 = D_1[1u];
                        let _e821 = w2_;
                        lt = clamp(((_e816 * _e817) + (_e820 * _e821)), 0f, 1f);
                        let _e826 = D_1[2u];
                        let _e827 = w1_2;
                        let _e830 = D_1[3u];
                        let _e831 = w2_;
                        dk = clamp(((_e826 * _e827) + (_e830 * _e831)), 0f, 1f);
                        let _e835 = (*c_16);
                        let _e836 = mode_1;
                        param_219 = _e836;
                        let _e837 = Bc;
                        param_220 = _e837;
                        param_221 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e838 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_219), (&param_220), (&param_221));
                        let _e839 = lt;
                        let _e840 = amt;
                        let _e844 = op;
                        (*c_16) = mix(_e835, _e838, vec3(clamp(((_e839 * (0.3f + (0.55f * _e840))) * _e844), 0f, 1f)));
                        let _e849 = dk;
                        let _e850 = amt;
                        let _e854 = op;
                        let _e857 = (*c_16);
                        (*c_16) = (_e857 * (1f - ((_e849 * (0.3f + (0.45f * _e850))) * _e854)));
                        continue;
                    }
                }
            }
            let _e859 = (*c_16);
            let _e860 = S_2;
            let _e862 = mode_1;
            param_222 = _e862;
            let _e863 = Bc;
            param_223 = _e863;
            param_224 = clamp(_e860, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e864 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_222), (&param_223), (&param_224));
            let _e865 = a_7;
            let _e866 = op;
            (*c_16) = mix(_e859, _e864, vec3(clamp((_e865 * _e866), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e871 = i_13;
            i_13 = (_e871 + 1i);
        }
    }
    let _e873 = (*c_16);
    return _e873;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e500 = (*v_5)[0u];
    let _e502 = (*v_5)[1u];
    let _e504 = (*v_5)[2u];
    m_3 = max(_e500, max(_e502, _e504));
    let _e507 = m_3;
    if (_e507 <= 1f) {
        let _e509 = (*v_5);
        return _e509;
    }
    let _e510 = (*v_5);
    let _e511 = m_3;
    let _e514 = m_3;
    let _e523 = unnamed_1.B_P[61i];
    return mix((_e510 / vec3(_e511)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e514 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e523)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e507 = unnamed_1.B_P[61i];
    spec = _e507;
    let _e508 = spec;
    if (_e508 <= 0f) {
        let _e510 = (*v_6);
        return _e510;
    }
    let _e512 = (*v_6)[0u];
    let _e514 = (*v_6)[1u];
    let _e516 = (*v_6)[2u];
    m_4 = max(_e512, max(_e514, _e516));
    let _e519 = m_4;
    let _e522 = (*v_6)[0u];
    let _e524 = (*v_6)[2u];
    let _e526 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e519) * smoothstep(0.02f, 0.28f, ((_e522 - _e524) / max(_e526, 0.0001f))));
    let _e531 = w_3;
    if (_e531 <= 0f) {
        let _e533 = (*v_6);
        return _e533;
    }
    let _e534 = spec;
    let _e536 = w_3;
    a_8 = ((2.62f * _e534) * _e536);
    let _e538 = a_8;
    cs_1 = cos(_e538);
    let _e540 = a_8;
    sn_1 = sin(_e540);
    let _e542 = (*v_6);
    let _e543 = cs_1;
    let _e545 = (*v_6);
    let _e547 = sn_1;
    let _e550 = (*v_6);
    let _e553 = cs_1;
    r_5 = (((_e542 * _e543) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e545) * _e547)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e550)) * (1f - _e553)));
    let _e557 = r_5;
    return max(_e557, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_14: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_3: vec3<f32>;
    var param_225: vec3<f32>;
    var param_226: vec3<f32>;

    let _e503 = textureDimensions(T_dz, 0i);
    let _e508 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e503).x)), f32(bitcast<u32>(vec2<i32>(_e508).y))));
    let _e516 = (*p_5);
    let _e517 = px;
    let _e519 = (_e516 + (_e517 * vec2<f32>(1f, 1f)));
    let _e520 = (*i_14);
    let _e524 = vec3<f32>(_e519.x, _e519.y, f32(_e520));
    let _e530 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e524.x, _e524.y), i32(_e524.z), 0f);
    let _e532 = (*p_5);
    let _e533 = px;
    let _e535 = (_e532 + (_e533 * vec2<f32>(-1f, 1f)));
    let _e536 = (*i_14);
    let _e540 = vec3<f32>(_e535.x, _e535.y, f32(_e536));
    let _e546 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e540.x, _e540.y), i32(_e540.z), 0f);
    let _e549 = (*p_5);
    let _e550 = px;
    let _e552 = (_e549 + (_e550 * vec2<f32>(1f, -1f)));
    let _e553 = (*i_14);
    let _e557 = vec3<f32>(_e552.x, _e552.y, f32(_e553));
    let _e563 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e557.x, _e557.y), i32(_e557.z), 0f);
    let _e566 = (*p_5);
    let _e567 = px;
    let _e569 = (_e566 + (_e567 * vec2<f32>(-1f, -1f)));
    let _e570 = (*i_14);
    let _e574 = vec3<f32>(_e569.x, _e569.y, f32(_e570));
    let _e580 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e574.x, _e574.y), i32(_e574.z), 0f);
    s_3 = (((_e530.xyz + _e546.xyz) + _e563.xyz) + _e580.xyz);
    let _e583 = s_3;
    param_225 = (_e583 * 0.25f);
    let _e585 = dzSp_u0028_vf3_u003b((&param_225));
    param_226 = _e585;
    let _e586 = dzc_u0028_vf3_u003b((&param_226));
    return _e586;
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
    var param_227: vec2<f32>;
    var param_228: u32;
    var param_229: vec2<f32>;
    var param_230: u32;
    var param_231: vec2<f32>;
    var param_232: u32;
    var param_233: vec2<f32>;
    var param_234: u32;
    var param_235: vec2<f32>;
    var param_236: u32;
    var tw: f32;
    var tc: vec3<f32>;
    var param_237: f32;
    var bw: vec3<f32>;
    var param_238: vec2<f32>;
    var param_239: u32;
    var lw: f32;
    var gm_1: f32;
    var local_5: f32;
    var gb: vec3<f32>;
    var param_240: vec2<f32>;
    var param_241: u32;
    var gl2_1: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_242: f32;
    var hb: vec3<f32>;
    var param_243: vec2<f32>;
    var param_244: u32;
    var param_245: f32;
    var mxc: f32;
    var phi_3609_: bool;
    var phi_3617_: bool;
    var phi_3625_: bool;

    let _e544 = (*cIn);
    c_17 = _e544;
    let _e547 = unnamed_1.B_P[50i];
    let _e548 = (_e547 > 0f);
    phi_3609_ = _e548;
    if !(_e548) {
        let _e552 = unnamed_1.B_P[60i];
        phi_3609_ = (_e552 > 0f);
    }
    let _e555 = phi_3609_;
    phi_3617_ = _e555;
    if !(_e555) {
        let _e559 = unnamed_1.B_P[63i];
        phi_3617_ = (_e559 > 0f);
    }
    let _e562 = phi_3617_;
    phi_3625_ = _e562;
    if !(_e562) {
        let _e566 = unnamed_1.B_P[67i];
        phi_3625_ = (_e566 > 0f);
    }
    let _e569 = phi_3625_;
    if !(_e569) {
        let _e571 = c_17;
        return _e571;
    }
    let _e574 = unnamed_1.B_P[50i];
    if (_e574 > 0f) {
        let _e578 = unnamed_1.B_P[51i];
        if (_e578 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e582 = unnamed_1.B_P[51i];
            local_4 = floor((_e582 + 0.5f));
        }
        let _e585 = local_4;
        md = _e585;
        let _e587 = (*fuv_3)[0u];
        let _e589 = (*fuv_3)[1u];
        pp = ((vec2<f32>(_e587, (1f - _e589)) - vec2(0.5f)) * 2f);
        let _e595 = c_17;
        lc0_ = dot(_e595, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e597 = md;
        if (_e597 == 3f) {
            let _e601 = unnamed_1.B_P[52i];
            ta = (_e601 * 0.017453292f);
            let _e603 = pp;
            let _e604 = ta;
            let _e607 = ta;
            let _e613 = unnamed_1.B_P[56i];
            dist_2 = abs((dot(_e603, vec2<f32>(-(sin(_e604)), cos(_e607))) - _e613));
            let _e618 = unnamed_1.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e618);
            let _e620 = hw_1;
            let _e621 = hw_1;
            let _e623 = dist_2;
            m_5 = smoothstep(_e620, (_e621 + 0.5f), _e623);
        } else {
            let _e627 = unnamed_1.B_P[54i];
            if (_e627 > 0f) {
                let _e631 = unnamed_1.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e631);
                let _e633 = fr_1;
                let _e634 = fr_1;
                let _e636 = pp;
                let _e642 = unnamed_1.B_P[54i];
                m_5 = mix(1f, smoothstep(_e633, (_e634 + 0.5f), (length(_e636) * 0.7071f)), _e642);
            }
        }
        let _e646 = unnamed_1.B_P[57i];
        if (_e646 > 0f) {
            let _e648 = lc0_;
            let _e652 = unnamed_1.B_P[57i];
            let _e654 = m_5;
            m_5 = (_e654 * mix(1f, smoothstep(0.15f, 0.75f, _e648), _e652));
        } else {
            let _e658 = unnamed_1.B_P[57i];
            if (_e658 < 0f) {
                let _e660 = lc0_;
                let _e665 = unnamed_1.B_P[57i];
                let _e668 = m_5;
                m_5 = (_e668 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e660)), -(_e665)));
            }
        }
        let _e670 = m_5;
        t_1 = (clamp(_e670, 0f, 1f) * 3f);
        let _e673 = t_1;
        if (_e673 <= 1f) {
            let _e675 = c_17;
            let _e676 = (*uv_8);
            param_227 = _e676;
            param_228 = 0u;
            let _e677 = dzL_u0028_vf2_u003b_u1_u003b((&param_227), (&param_228));
            let _e678 = t_1;
            bl = mix(_e675, _e677, vec3(_e678));
        } else {
            let _e681 = t_1;
            if (_e681 <= 2f) {
                let _e683 = (*uv_8);
                param_229 = _e683;
                param_230 = 0u;
                let _e684 = dzL_u0028_vf2_u003b_u1_u003b((&param_229), (&param_230));
                let _e685 = (*uv_8);
                param_231 = _e685;
                param_232 = 1u;
                let _e686 = dzL_u0028_vf2_u003b_u1_u003b((&param_231), (&param_232));
                let _e687 = t_1;
                bl = mix(_e684, _e686, vec3((_e687 - 1f)));
            } else {
                let _e691 = (*uv_8);
                param_233 = _e691;
                param_234 = 1u;
                let _e692 = dzL_u0028_vf2_u003b_u1_u003b((&param_233), (&param_234));
                let _e693 = (*uv_8);
                param_235 = _e693;
                param_236 = 2u;
                let _e694 = dzL_u0028_vf2_u003b_u1_u003b((&param_235), (&param_236));
                let _e695 = t_1;
                bl = mix(_e692, _e694, vec3((_e695 - 2f)));
            }
        }
        let _e699 = t_1;
        tw = min(_e699, 1f);
        let _e701 = md;
        if (_e701 == 2f) {
            let _e703 = bl;
            let _e704 = c_17;
            let _e707 = bl;
            let _e715 = tw;
            bl = mix(_e703, (vec3(1f) - ((vec3(1f) - _e704) * (vec3(1f) - clamp((_e707 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e715)));
        }
        let _e721 = unnamed_1.B_P[53i];
        if (_e721 > 0f) {
            let _e723 = bl;
            let _e726 = unnamed_1.B_P[53i];
            let _e729 = bl;
            let _e733 = tw;
            let _e735 = bl;
            bl = (_e735 + ((((_e723 * _e726) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e729, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e733));
        }
        let _e739 = unnamed_1.B_P[58i];
        if (_e739 > 0f) {
            let _e743 = unnamed_1.B_P[59i];
            param_237 = (_e743 / 360f);
            let _e745 = hue2rgb_u0028_f1_u003b((&param_237));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e745, vec3(0.6f));
            let _e748 = tc;
            let _e750 = tc;
            tc = (_e750 / vec3(dot(_e748, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e753 = bl;
            let _e754 = bl;
            let _e756 = tc;
            let _e760 = unnamed_1.B_P[58i];
            let _e762 = tw;
            bl = mix(_e753, (_e756 * dot(_e754, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e760 * 0.85f) * _e762)));
        }
        let _e766 = bl;
        c_17 = _e766;
    }
    let _e769 = unnamed_1.B_P[60i];
    if (_e769 > 0f) {
        let _e771 = (*uv_8);
        param_238 = _e771;
        param_239 = 5u;
        let _e772 = dzL_u0028_vf2_u003b_u1_u003b((&param_238), (&param_239));
        bw = _e772;
        let _e773 = bw;
        lw = dot(_e773, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e775 = bw;
        let _e776 = lw;
        let _e781 = unnamed_1.B_P[60i];
        let _e784 = bw;
        let _e785 = bw;
        let _e789 = unnamed_1.B_P[60i];
        let _e793 = c_17;
        c_17 = (_e793 + ((((_e775 - vec3(_e776)) * _e781) * 1.1f) + (((_e784 * _e785) * _e789) * 0.1f)));
    }
    let _e797 = unnamed_1.B_P[63i];
    if (_e797 > 0f) {
        let _e801 = unnamed_1.B_P[65i];
        if (_e801 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e805 = unnamed_1.B_P[65i];
            local_5 = floor((_e805 + 0.5f));
        }
        let _e808 = local_5;
        gm_1 = _e808;
        let _e809 = (*uv_8);
        param_240 = _e809;
        param_241 = 3u;
        let _e810 = dzL_u0028_vf2_u003b_u1_u003b((&param_240), (&param_241));
        gb = _e810;
        let _e811 = gb;
        gl2_1 = dot(_e811, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e815 = unnamed_1.B_P[63i];
        g = _e815;
        let _e816 = gm_1;
        if (_e816 == 2f) {
            let _e818 = c_17;
            let _e819 = c_17;
            let _e822 = gb;
            let _e830 = g;
            c_17 = mix(_e818, (vec3(1f) - ((vec3(1f) - _e819) * (vec3(1f) - clamp((_e822 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e830 * 0.85f)));
            let _e834 = c_17;
            let _e835 = gb;
            let _e836 = g;
            c_17 = mix(_e834, _e835, vec3((_e836 * 0.22f)));
            let _e840 = c_17;
            let _e844 = g;
            let _e846 = c_17;
            c_17 = (_e846 + (((vec3(1f) - _e840) * 0.05f) * _e844));
        } else {
            let _e848 = gb;
            let _e849 = gl2_1;
            gc = (_e848 * smoothstep(0.2f, 0.85f, _e849));
            let _e852 = gm_1;
            if (_e852 == 3f) {
                let _e856 = unnamed_1.B_P[66i];
                param_242 = (_e856 / 360f);
                let _e858 = hue2rgb_u0028_f1_u003b((&param_242));
                tc_1 = _e858;
                let _e859 = gc;
                let _e860 = tc_1;
                let _e861 = gl2_1;
                gc = mix(_e859, ((_e860 * smoothstep(0.12f, 0.8f, _e861)) * 1.1f), vec3(0.8f));
            }
            let _e867 = c_17;
            let _e870 = gc;
            let _e871 = g;
            c_17 = (vec3(1f) - ((vec3(1f) - _e867) * (vec3(1f) - clamp((_e870 * _e871), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e879 = c_17;
            let _e880 = gb;
            let _e881 = g;
            c_17 = mix(_e879, _e880, vec3((_e881 * 0.15f)));
        }
    }
    let _e887 = unnamed_1.B_P[67i];
    if (_e887 > 0f) {
        let _e889 = (*uv_8);
        param_243 = _e889;
        param_244 = 4u;
        let _e890 = dzL_u0028_vf2_u003b_u1_u003b((&param_243), (&param_244));
        hb = _e890;
        let _e893 = unnamed_1.B_P[69i];
        param_245 = (_e893 / 360f);
        let _e895 = hue2rgb_u0028_f1_u003b((&param_245));
        let _e896 = hb;
        let _e905 = unnamed_1.B_P[67i];
        let _e908 = c_17;
        c_17 = (_e908 + (((_e895 * (1f - exp((-(dot(_e896, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e905) * 0.95f));
    }
    let _e911 = c_17[0u];
    let _e913 = c_17[1u];
    let _e915 = c_17[2u];
    mxc = max(_e911, max(_e913, _e915));
    let _e918 = mxc;
    if (_e918 > 1.3f) {
        let _e920 = mxc;
        let _e922 = c_17;
        c_17 = (_e922 * (1.3f / _e920));
    }
    let _e924 = c_17;
    return max(_e924, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_18: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_4: vec3<f32>;

    let _e503 = unnamed.FULL[2u];
    if (_e503 == 0u) {
        let _e505 = (*c_18);
        return _e505;
    }
    let _e506 = (*c_18);
    a_9 = abs(_e506.xyz);
    let _e509 = (*c_18);
    let _e512 = a_9;
    let _e518 = a_9;
    let _e521 = a_9;
    l_7 = (sign(_e509.xyz) * select(pow(((_e512 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e518 / vec3(12.92f)), (_e521 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e525 = l_7;
    let _e527 = l_7;
    let _e529 = l_7;
    s_4 = vec3<f32>(dot(_e525, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e527, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e529, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e532 = s_4;
    a_9 = abs(_e532);
    let _e534 = s_4;
    let _e536 = a_9;
    let _e541 = a_9;
    let _e543 = a_9;
    let _e546 = (sign(_e534) * select(((pow(_e536, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e541 * 12.92f), (_e543 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e548 = (*c_18)[3u];
    return vec4<f32>(_e546.x, _e546.y, _e546.z, _e548);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_9: ptr<function, vec2<f32>>, fuv_4: ptr<function, vec2<f32>>, outSize_3: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_246: vec4<f32>;
    var param_247: vec4<f32>;

    let _e513 = unnamed_1.B_P[62i];
    if (_e513 <= 0f) {
        let _e515 = (*base);
        return _e515;
    }
    let _e516 = (*fuv_4);
    dv = (_e516 - vec2(0.5f));
    let _e519 = dv;
    dl_1 = length(_e519);
    let _e521 = dv;
    let _e522 = dl_1;
    let _e528 = unnamed_1.B_P[62i];
    sh = (((_e521 * (0.35f + (1.5f * _e522))) * _e528) * 0.03f);
    let _e531 = sh;
    let _e532 = (*outSize_3);
    dp = (_e531 * _e532);
    let _e535 = (*mv)[0u];
    let _e537 = dp[0u];
    let _e540 = (*mv)[1u];
    let _e542 = dp[1u];
    let _e546 = (*mv)[2u];
    let _e548 = dp[0u];
    let _e551 = (*mv)[3u];
    let _e553 = dp[1u];
    let _e557 = (*size_2);
    du = (vec2<f32>(((_e535 * _e537) + (_e540 * _e542)), ((_e546 * _e548) + (_e551 * _e553))) / _e557);
    let _e559 = (*base);
    ab = _e559;
    let _e560 = (*uv_9);
    let _e561 = du;
    let _e563 = textureSampleLevel(T_src, sLin, (_e560 + _e561), 0f);
    param_246 = _e563;
    let _e564 = srcFix_u0028_vf4_u003b((&param_246));
    ab[0u] = clamp(_e564.x, 0f, 1f);
    let _e568 = (*uv_9);
    let _e569 = du;
    let _e571 = textureSampleLevel(T_src, sLin, (_e568 - _e569), 0f);
    param_247 = _e571;
    let _e572 = srcFix_u0028_vf4_u003b((&param_247));
    ab[2u] = clamp(_e572.z, 0f, 1f);
    let _e576 = ab;
    return _e576;
}

fn srgb2p3_u0028_vf3_u003b(c_19: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_8: vec3<f32>;
    var param_248: vec3<f32>;
    var p_6: vec3<f32>;
    var param_249: f32;
    var param_250: f32;
    var param_251: f32;

    let _e504 = (*c_19);
    param_248 = _e504;
    let _e505 = s2lx_u0028_vf3_u003b((&param_248));
    l_8 = _e505;
    let _e506 = l_8;
    let _e508 = l_8;
    let _e510 = l_8;
    p_6 = vec3<f32>(dot(_e506, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e508, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e510, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e514 = p_6[0u];
    param_249 = clamp(_e514, 0f, 1f);
    let _e516 = l2s1_u0028_f1_u003b((&param_249));
    let _e518 = p_6[1u];
    param_250 = clamp(_e518, 0f, 1f);
    let _e520 = l2s1_u0028_f1_u003b((&param_250));
    let _e522 = p_6[2u];
    param_251 = clamp(_e522, 0f, 1f);
    let _e524 = l2s1_u0028_f1_u003b((&param_251));
    return vec3<f32>(_e516, _e520, _e524);
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_10: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e501 = (*x_10);
    let _e502 = (*e0_);
    let _e504 = (*e1_1);
    let _e505 = (*e0_);
    t_2 = clamp(((_e501 - _e502) / (_e504 - _e505)), 0f, 1f);
    let _e509 = t_2;
    let _e510 = t_2;
    let _e512 = t_2;
    return ((_e509 * _e510) * (3f - (2f * _e512)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_2: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_252: f32;
    var param_253: f32;
    var param_254: f32;
    var dk_1: f32;
    var param_255: f32;
    var param_256: f32;
    var param_257: f32;
    var c_20: vec3<f32>;

    let _e512 = (*cv)[0u];
    let _e515 = (*dO)[0u];
    let _e519 = (*cv)[1u];
    let _e522 = (*dO)[1u];
    de = min(((0.5f * _e512) - abs(_e515)), ((0.5f * _e519) - abs(_e522)));
    let _e526 = (*zoom);
    let _e528 = (*zoom);
    param_252 = (0.7f / _e526);
    param_253 = (1.5f / _e528);
    let _e530 = de;
    param_254 = _e530;
    let _e531 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_252), (&param_253), (&param_254));
    ln = (1f - _e531);
    let _e533 = (*fr_2);
    param_255 = 0.18f;
    param_256 = 0.38f;
    param_257 = dot(_e533.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e536 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_255), (&param_256), (&param_257));
    dk_1 = (1f - _e536);
    let _e538 = (*fr_2);
    let _e540 = ln;
    let _e541 = dk_1;
    c_20 = mix(_e538.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e540 * _e541) * 0.9f)));
    let _e546 = c_20;
    let _e548 = (*fr_2)[3u];
    return vec4<f32>(_e546.x, _e546.y, _e546.z, _e548);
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

    let _e511 = (*h_4);
    texel = (_e511 / 36f);
    let _e513 = texel;
    if !((_e513 > 0f)) {
        return 0f;
    }
    let _e517 = (*q_5)[0u];
    let _e518 = texel;
    tx = (_e517 / _e518);
    let _e521 = (*q_5)[1u];
    let _e522 = texel;
    ty_1 = (_e521 / _e522);
    let _e524 = (*row);
    if (_e524 == 0i) {
        let _e527 = (*tw4_)[0u];
        local_6 = _e527;
    } else {
        let _e528 = (*row);
        if (_e528 == 1i) {
            let _e531 = (*tw4_)[1u];
            local_7 = _e531;
        } else {
            let _e532 = (*row);
            if (_e532 == 2i) {
                let _e535 = (*tw4_)[2u];
                local_8 = _e535;
            } else {
                let _e537 = (*tw4_)[3u];
                local_8 = _e537;
            }
            let _e538 = local_8;
            local_7 = _e538;
        }
        let _e539 = local_7;
        local_6 = _e539;
    }
    let _e540 = local_6;
    tw_1 = _e540;
    let _e541 = tx;
    let _e543 = tx;
    let _e544 = tw_1;
    let _e547 = ty_1;
    let _e550 = ty_1;
    if ((((_e541 < 0f) || (_e543 > _e544)) || (_e547 < -14f)) || (_e550 > 48f)) {
        return 0f;
    }
    let _e553 = texel;
    let _e554 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e553 * _e554), 0.000001f))), 0f);
    let _e560 = tx;
    let _e562 = (*row);
    let _e566 = ty_1;
    tuv_1 = vec2<f32>((_e560 / 4096f), ((((f32(_e562) * 64f) + 50f) - _e566) / 256f));
    let _e570 = tuv_1;
    let _e571 = lod_9;
    let _e572 = textureSampleLevel(T_frTex, frTxtSmp, _e570, _e571);
    return _e572.x;
}

fn fr_hash12_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e500 = (*p_7)[0u];
    let _e502 = (*p_7)[1u];
    let _e504 = (*p_7)[0u];
    p3_1 = fract((vec3<f32>(_e500, _e502, _e504) * 0.1031f));
    let _e508 = p3_1;
    let _e509 = p3_1;
    let _e514 = p3_1;
    p3_1 = (_e514 + vec3(dot(_e508, (_e509.yzx + vec3(33.33f)))));
    let _e518 = p3_1[0u];
    let _e520 = p3_1[1u];
    let _e523 = p3_1[2u];
    return fract(((_e518 + _e520) * _e523));
}

fn frN_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var i_15: vec2<f32>;
    var f_5: vec2<f32>;
    var a_10: f32;
    var param_258: vec2<f32>;
    var param_259: vec2<f32>;
    var b_5: f32;
    var param_260: vec2<f32>;
    var param_261: vec2<f32>;

    let _e506 = (*p_8);
    i_15 = floor(_e506);
    let _e508 = (*p_8);
    f_5 = fract(_e508);
    let _e510 = f_5;
    let _e511 = f_5;
    let _e513 = f_5;
    f_5 = ((_e510 * _e511) * (vec2(3f) - (_e513 * 2f)));
    let _e518 = i_15;
    param_258 = _e518;
    let _e519 = fr_hash12_u0028_vf2_u003b((&param_258));
    let _e520 = i_15;
    param_259 = (_e520 + vec2<f32>(1f, 0f));
    let _e522 = fr_hash12_u0028_vf2_u003b((&param_259));
    let _e524 = f_5[0u];
    a_10 = mix(_e519, _e522, _e524);
    let _e526 = i_15;
    param_260 = (_e526 + vec2<f32>(0f, 1f));
    let _e528 = fr_hash12_u0028_vf2_u003b((&param_260));
    let _e529 = i_15;
    param_261 = (_e529 + vec2<f32>(1f, 1f));
    let _e531 = fr_hash12_u0028_vf2_u003b((&param_261));
    let _e533 = f_5[0u];
    b_5 = mix(_e528, _e531, _e533);
    let _e535 = a_10;
    let _e536 = b_5;
    let _e538 = f_5[1u];
    return mix(_e535, _e536, _e538);
}

fn frFbm_u0028_vf2_u003b(p_9: ptr<function, vec2<f32>>) -> f32 {
    var s_5: f32;
    var a_11: f32;
    var k_8: i32;
    var param_262: vec2<f32>;

    s_5 = 0f;
    a_11 = 0.5f;
    k_8 = 0i;
    loop {
        let _e502 = k_8;
        if (_e502 < 5i) {
            let _e504 = a_11;
            let _e505 = (*p_9);
            param_262 = _e505;
            let _e506 = frN_u0028_vf2_u003b((&param_262));
            let _e508 = s_5;
            s_5 = (_e508 + (_e504 * _e506));
            let _e510 = (*p_9);
            (*p_9) = ((_e510 * 2.03f) + vec2(17.3f));
            let _e514 = a_11;
            a_11 = (_e514 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e516 = k_8;
            k_8 = (_e516 + 1i);
        }
    }
    let _e518 = s_5;
    return (_e518 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_21: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e502 = (*A_1);
    let _e503 = (*a_12);
    let _e505 = (*A_1);
    let _e506 = (*a_12);
    n_1 = ((_e502 + _e503) - (_e505 * _e506));
    let _e509 = (*C);
    let _e510 = (*A_1);
    let _e512 = (*a_12);
    let _e515 = (*c_21);
    let _e516 = (*a_12);
    let _e519 = n_1;
    (*C) = ((((_e509 * _e510) * (1f - _e512)) + (_e515 * _e516)) / vec3(max(_e519, 0.0001f)));
    let _e523 = n_1;
    (*A_1) = _e523;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_9: ptr<function, f32>) -> f32 {
    var param_263: vec2<f32>;

    let _e500 = (*seed_2);
    let _e502 = (*k_9);
    let _e505 = (*k_9);
    param_263 = vec2<f32>(((_e500 * 0.731f) + (_e502 * 7.13f)), (_e505 + 1.7f));
    let _e508 = fr_hash12_u0028_vf2_u003b((&param_263));
    return _e508;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_10: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e501 = (*p_10);
    let _e503 = (*hp);
    let _e505 = (*r_6);
    q_6 = ((abs(_e501) - _e503) + vec2(_e505));
    let _e508 = q_6;
    let _e512 = q_6[0u];
    let _e514 = q_6[1u];
    let _e518 = (*r_6);
    return ((length(max(_e508, vec2<f32>(0f, 0f))) + min(max(_e512, _e514), 0f)) - _e518);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_11: vec3<f32>;

    let _e499 = (*h_5);
    p_11 = (abs(((fract((vec3(_e499) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e509 = p_11;
    return clamp(_e509, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, cen_1: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T_2: ptr<function, f32>, st_1: ptr<function, i32>, outSize_4: ptr<function, vec2<f32>>, cv_1: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_12: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_264: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_265: vec2<f32>;
    var param_266: vec2<f32>;
    var param_267: f32;
    var cov_1: f32;
    var param_268: f32;
    var param_269: f32;
    var param_270: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_271: vec2<f32>;
    var param_272: vec2<f32>;
    var param_273: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_9: vec2<f32>;
    var shade: f32;
    var bw_1: f32;
    var ring: f32;
    var param_274: f32;
    var param_275: f32;
    var param_276: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_277: vec2<f32>;
    var param_278: vec2<f32>;
    var param_279: f32;
    var param_280: f32;
    var param_281: f32;
    var param_282: f32;
    var param_283: vec2<f32>;
    var param_284: vec2<f32>;
    var param_285: f32;
    var param_286: vec2<f32>;
    var param_287: vec2<f32>;
    var param_288: f32;
    var param_289: f32;
    var param_290: f32;
    var param_291: f32;
    var sdW: f32;
    var param_292: vec2<f32>;
    var param_293: vec2<f32>;
    var param_294: f32;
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
    var param_295: f32;
    var param_296: f32;
    var param_297: f32;
    var hh: f32;
    var param_298: f32;
    var param_299: f32;
    var tc_2: vec3<f32>;
    var param_300: f32;
    var param_301: vec2<f32>;
    var param_302: f32;
    var param_303: f32;
    var param_304: f32;
    var param_305: f32;
    var param_306: vec3<f32>;
    var param_307: f32;
    var param_308: vec3<f32>;
    var v0_: f32;
    var param_309: f32;
    var param_310: f32;
    var v1_: f32;
    var param_311: f32;
    var param_312: f32;
    var v2_: f32;
    var param_313: f32;
    var param_314: f32;
    var v3_: f32;
    var param_315: f32;
    var param_316: f32;
    var v4_: f32;
    var param_317: f32;
    var param_318: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_319: vec2<f32>;
    var param_320: vec2<f32>;
    var sdP: f32;
    var param_321: vec2<f32>;
    var param_322: vec2<f32>;
    var param_323: f32;
    var param_324: f32;
    var param_325: f32;
    var param_326: f32;
    var wv: f32;
    var param_327: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_328: vec2<f32>;
    var param_329: vec2<f32>;
    var param_330: f32;
    var param_331: vec2<f32>;
    var blk: f32;
    var param_332: f32;
    var param_333: f32;
    var param_334: f32;
    var cell_4: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_335: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_336: f32;
    var param_337: f32;
    var param_338: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_339: vec2<f32>;
    var param_340: f32;
    var param_341: f32;
    var param_342: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_343: f32;
    var param_344: f32;
    var v1_1: f32;
    var param_345: f32;
    var param_346: f32;
    var v2_1: f32;
    var param_347: f32;
    var param_348: f32;
    var v3_1: f32;
    var param_349: f32;
    var param_350: f32;
    var v4_1: f32;
    var param_351: f32;
    var param_352: f32;
    var tm: i32;
    var local_10: i32;
    var local_11: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_12: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_353: vec2<f32>;
    var param_354: vec2<f32>;
    var param_355: f32;
    var nP_1: f32;
    var param_356: vec2<f32>;
    var param_357: vec2<f32>;
    var sdP_1: f32;
    var param_358: f32;
    var param_359: f32;
    var param_360: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_361: vec2<f32>;
    var param_362: vec2<f32>;
    var param_363: f32;
    var param_364: vec2<f32>;
    var param_365: vec2<f32>;
    var blk_1: f32;
    var param_366: f32;
    var param_367: f32;
    var param_368: f32;
    var nib: f32;
    var param_369: vec2<f32>;
    var param_370: f32;
    var param_371: f32;
    var param_372: f32;
    var param_373: f32;
    var param_374: f32;
    var param_375: f32;
    var mir: bool;
    var param_376: f32;
    var param_377: f32;
    var run: f32;
    var local_13: f32;
    var txt: f32;
    var h_6: f32;
    var t0_: f32;
    var param_378: i32;
    var param_379: vec2<f32>;
    var param_380: f32;
    var param_381: vec4<f32>;
    var param_382: f32;
    var t2_1: f32;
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
    var param_393: i32;
    var param_394: vec2<f32>;
    var param_395: f32;
    var param_396: vec4<f32>;
    var param_397: f32;
    var r0_: f32;
    var param_398: f32;
    var param_399: f32;
    var r1_: f32;
    var param_400: f32;
    var param_401: f32;
    var r2_: f32;
    var param_402: f32;
    var param_403: f32;
    var r3_: f32;
    var param_404: f32;
    var param_405: f32;
    var r4_1: f32;
    var param_406: f32;
    var param_407: f32;
    var r5_: f32;
    var param_408: f32;
    var param_409: f32;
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
    var param_410: vec2<f32>;
    var param_411: vec2<f32>;
    var param_412: f32;
    var param_413: vec2<f32>;
    var param_414: f32;
    var param_415: f32;
    var param_416: f32;
    var sdB_2: f32;
    var param_417: vec2<f32>;
    var param_418: vec2<f32>;
    var param_419: f32;
    var param_420: vec2<f32>;
    var blk_2: f32;
    var param_421: f32;
    var param_422: f32;
    var param_423: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_17: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_19: f32;
    var ph: f32;
    var param_424: vec2<f32>;
    var pat: f32;
    var param_425: f32;
    var param_426: f32;
    var param_427: f32;
    var param_428: f32;
    var param_429: f32;
    var param_430: f32;
    var nn: f32;
    var param_431: vec2<f32>;
    var g_1: f32;
    var param_432: f32;
    var param_433: f32;
    var param_434: f32;
    var param_435: f32;
    var param_436: f32;
    var param_437: f32;
    var a1_: f32;
    var A_2: f32;
    var C_1: vec3<f32>;
    var param_438: f32;
    var param_439: vec3<f32>;
    var param_440: f32;
    var param_441: vec3<f32>;
    var param_442: f32;
    var param_443: vec3<f32>;
    var param_444: f32;
    var param_445: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc_1: vec2<f32>;
    var dl_2: f32;
    var lk: f32;
    var param_446: f32;
    var param_447: vec3<f32>;
    var param_448: f32;
    var param_449: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_20: vec2<f32>;
    var hq: vec2<f32>;
    var local_21: vec2<f32>;
    var Cq: vec2<f32>;
    var local_22: vec2<f32>;
    var s0_1: f32;
    var param_450: f32;
    var param_451: f32;
    var s1_: f32;
    var param_452: f32;
    var param_453: f32;
    var s2_: f32;
    var param_454: f32;
    var param_455: f32;
    var s3_: f32;
    var param_456: f32;
    var param_457: f32;
    var s4_: f32;
    var param_458: f32;
    var param_459: f32;
    var rP_3: f32;
    var param_460: vec2<f32>;
    var param_461: vec2<f32>;
    var param_462: f32;
    var param_463: f32;
    var param_464: f32;
    var param_465: f32;
    var band_1: f32;
    var pitch: f32;
    var k_10: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_466: vec2<f32>;
    var param_467: vec2<f32>;
    var param_468: f32;
    var inBandZ: f32;
    var param_469: f32;
    var param_470: f32;
    var param_471: f32;
    var mir_1: bool;
    var sw_1: bool;
    var param_472: f32;
    var param_473: f32;
    var h_7: f32;
    var yl: f32;
    var run_1: f32;
    var local_23: f32;
    var top: f32;
    var param_474: i32;
    var param_475: vec2<f32>;
    var param_476: f32;
    var param_477: vec4<f32>;
    var param_478: f32;
    var bot: f32;
    var param_479: i32;
    var param_480: vec2<f32>;
    var param_481: f32;
    var param_482: vec4<f32>;
    var param_483: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_14: f32;
    var rgb_2: vec3<f32>;
    var local_24: vec3<f32>;
    var phi_2557_: bool;
    var phi_2566_: bool;

    let _e892 = (*zoom_2);
    aa = (0.8f / _e892);
    let _e894 = (*dO_1);
    let _e895 = (*cen_1);
    p_12 = (_e894 - _e895);
    let _e899 = unnamed_1.B_P[89i];
    seed_3 = (_e899 * 13.17f);
    let _e903 = unnamed_1.B_P[85i];
    lum = _e903;
    let _e904 = lum;
    let _e911 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e904) - 1f))) * _e911);
    let _e913 = lum;
    let _e915 = chroma;
    let _e918 = unnamed_1.B_P[83i];
    param_264 = (_e918 / 360f);
    let _e920 = fr_hue2rgb_u0028_f1_u003b((&param_264));
    col_1 = clamp((vec3(_e913) + ((_e920 - vec3(0.5f)) * _e915)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e927 = (*hp_1)[0u];
    let _e929 = (*hp_1)[1u];
    mh = min(_e927, _e929);
    let _e933 = unnamed_1.B_P[86i];
    let _e935 = mh;
    rr = ((_e933 * 0.35f) * _e935);
    let _e939 = unnamed_1.B_P[88i];
    rough = _e939;
    let _e940 = p_12;
    param_265 = _e940;
    let _e941 = (*hp_1);
    param_266 = _e941;
    let _e942 = rr;
    param_267 = _e942;
    let _e943 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_265), (&param_266), (&param_267));
    sd = _e943;
    let _e944 = aa;
    param_268 = -(_e944);
    let _e946 = aa;
    param_269 = _e946;
    let _e947 = sd;
    param_270 = _e947;
    let _e948 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_268), (&param_269), (&param_270));
    cov_1 = (1f - _e948);
    let _e950 = col_1;
    fc = _e950;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e951 = p_12;
    let _e952 = (*T_2);
    param_271 = (_e951 + vec2<f32>(0f, (_e952 * 0.1f)));
    let _e956 = (*hp_1);
    param_272 = _e956;
    let _e957 = rr;
    param_273 = _e957;
    let _e958 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_271), (&param_272), (&param_273));
    sdS = _e958;
    let _e961 = unnamed_1.B_P[87i];
    let _e963 = sdS;
    let _e966 = (*T_2);
    shadow = ((_e961 * 0.6f) * exp((-(max(_e963, 0f)) / max((_e966 * 0.28f), 1f))));
    let _e972 = (*st_1);
    if (_e972 == 1i) {
        let _e974 = shadow;
        let _e976 = fc;
        fc = (_e976 * (1f - _e974));
    } else {
        let _e978 = (*st_1);
        if (_e978 == 2i) {
            let _e980 = (*T_2);
            tt_3 = (_e980 * 0.85f);
            let _e982 = sd;
            let _e985 = tt_3;
            let _e992 = fc;
            fc = (_e992 * (1f - (0.22f * exp((-(max(_e982, 0f)) / max((_e985 * 0.018f), 1f))))));
            let _e994 = shadow;
            let _e996 = fc;
            fc = (_e996 * (1f - _e994));
        } else {
            let _e998 = (*st_1);
            if (_e998 == 3i) {
                let _e1000 = (*T_2);
                tt_4 = (_e1000 * 1.7f);
                let _e1002 = p_12;
                let _e1004 = (*hp_1);
                qq = (abs(_e1002) - _e1004);
                let _e1007 = qq[0u];
                let _e1009 = qq[1u];
                if (_e1007 > _e1009) {
                    let _e1012 = p_12[0u];
                    local_9 = vec2<f32>(sign(_e1012), 0f);
                } else {
                    let _e1016 = p_12[1u];
                    local_9 = vec2<f32>(0f, sign(_e1016));
                }
                let _e1019 = local_9;
                nrm = _e1019;
                let _e1020 = nrm;
                shade = dot(_e1020, vec2<f32>(-0.7071f, 0.7071f));
                let _e1022 = tt_4;
                bw_1 = (_e1022 * 0.085f);
                let _e1024 = bw_1;
                let _e1025 = aa;
                let _e1027 = bw_1;
                let _e1028 = aa;
                param_274 = (_e1024 - _e1025);
                param_275 = (_e1027 + _e1028);
                let _e1030 = sd;
                param_276 = _e1030;
                let _e1031 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_274), (&param_275), (&param_276));
                let _e1033 = sd;
                ring = ((1f - _e1031) * step(0f, _e1033));
                let _e1036 = fc;
                let _e1037 = shade;
                let _e1041 = shade;
                lit = clamp(((_e1036 * (1f + (0.16f * _e1037))) + vec3((0.04f * _e1041))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1046 = fc;
                let _e1047 = lit;
                let _e1048 = ring;
                fc = mix(_e1046, _e1047, vec3(_e1048));
                let _e1051 = sd;
                let _e1054 = tt_4;
                let _e1061 = fc;
                fc = (_e1061 * (1f - (0.28f * exp((-(max(_e1051, 0f)) / max((_e1054 * 0.01f), 0.9f))))));
                let _e1063 = shadow;
                let _e1066 = fc;
                fc = (_e1066 * (1f - (_e1063 * 0.8f)));
            } else {
                let _e1068 = (*st_1);
                if (_e1068 == 4i) {
                    let _e1070 = mh;
                    let _e1074 = unnamed_1.B_P[86i];
                    let _e1076 = mh;
                    r4_ = ((0.018f * _e1070) + ((_e1074 * 0.3f) * _e1076));
                    let _e1079 = p_12;
                    param_277 = _e1079;
                    let _e1080 = (*hp_1);
                    param_278 = _e1080;
                    let _e1081 = r4_;
                    param_279 = _e1081;
                    let _e1082 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_277), (&param_278), (&param_279));
                    sd = _e1082;
                    let _e1083 = aa;
                    param_280 = -(_e1083);
                    let _e1085 = aa;
                    param_281 = _e1085;
                    let _e1086 = sd;
                    param_282 = _e1086;
                    let _e1087 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_280), (&param_281), (&param_282));
                    cov_1 = (1f - _e1087);
                    let _e1089 = p_12;
                    let _e1090 = (*T_2);
                    param_283 = (_e1089 + vec2<f32>(0f, (_e1090 * 0.1f)));
                    let _e1094 = (*hp_1);
                    param_284 = _e1094;
                    let _e1095 = r4_;
                    param_285 = _e1095;
                    let _e1096 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_283), (&param_284), (&param_285));
                    sdS = _e1096;
                    let _e1097 = sd;
                    let _e1100 = (*T_2);
                    let _e1107 = fc;
                    fc = (_e1107 * (1f - (0.2f * exp((-(max(_e1097, 0f)) / max((_e1100 * 0.02f), 1f))))));
                    let _e1111 = unnamed_1.B_P[87i];
                    let _e1113 = sdS;
                    let _e1116 = (*T_2);
                    let _e1123 = fc;
                    fc = (_e1123 * (1f - ((_e1111 * 0.6f) * exp((-(max(_e1113, 0f)) / max((_e1116 * 0.28f), 1f))))));
                } else {
                    let _e1125 = (*st_1);
                    if (_e1125 == 5i) {
                        let _e1127 = rr;
                        let _e1129 = p_12;
                        param_286 = _e1129;
                        let _e1130 = (*hp_1);
                        param_287 = _e1130;
                        param_288 = (_e1127 * 0.5f);
                        let _e1131 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_286), (&param_287), (&param_288));
                        sd = _e1131;
                        let _e1132 = aa;
                        param_289 = -(_e1132);
                        let _e1134 = aa;
                        param_290 = _e1134;
                        let _e1135 = sd;
                        param_291 = _e1135;
                        let _e1136 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_289), (&param_290), (&param_291));
                        cov_1 = (1f - _e1136);
                        let _e1138 = p_12;
                        let _e1139 = (*T_2);
                        let _e1141 = (*T_2);
                        param_292 = (_e1138 + vec2<f32>((_e1139 * 0.04f), (_e1141 * 0.1f)));
                        let _e1145 = (*hp_1);
                        param_293 = _e1145;
                        param_294 = 0f;
                        let _e1146 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_292), (&param_293), (&param_294));
                        sdW = _e1146;
                        let _e1149 = unnamed_1.B_P[87i];
                        let _e1152 = sdW;
                        let _e1155 = (*T_2);
                        sh2_ = ((max(_e1149, 0.35f) * 0.6f) * exp((-(max(_e1152, 0f)) / max((_e1155 * 0.3f), 1f))));
                        let _e1161 = col_1;
                        let _e1162 = sh2_;
                        fc = (_e1161 * (1f - _e1162));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_16 = 0i;
                        loop {
                            let _e1165 = i_16;
                            if (_e1165 < 2i) {
                                let _e1167 = i_16;
                                sx = select(1f, -1f, (_e1167 == 0i));
                                let _e1170 = i_16;
                                a_13 = select(-0.7854f, 0.7854f, (_e1170 == 0i));
                                let _e1173 = p_12;
                                let _e1174 = (*hp_1);
                                let _e1175 = sx;
                                let _e1179 = sx;
                                let _e1181 = (*T_2);
                                let _e1184 = (*T_2);
                                v_7 = ((_e1173 - (_e1174 * vec2<f32>(_e1175, 1f))) - vec2<f32>(((-(_e1179) * _e1181) * 0.1f), (-(_e1184) * 0.1f)));
                                let _e1189 = a_13;
                                let _e1192 = v_7[0u];
                                let _e1194 = a_13;
                                let _e1197 = v_7[1u];
                                let _e1200 = a_13;
                                let _e1204 = v_7[0u];
                                let _e1206 = a_13;
                                let _e1209 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1189) * _e1192) + (sin(_e1194) * _e1197)), ((-(sin(_e1200)) * _e1204) + (cos(_e1206) * _e1209)));
                                let _e1213 = (*T_2);
                                tw_2 = (_e1213 * 1.9f);
                                let _e1215 = (*T_2);
                                th = (_e1215 * 0.68f);
                                let _e1218 = q_7[1u];
                                let _e1219 = th;
                                zig = (abs((fract((_e1218 / (_e1219 * 0.16f))) - 0.5f)) * 2f);
                                let _e1226 = tw_2;
                                let _e1228 = zig;
                                let _e1229 = th;
                                ex = ((_e1226 * 0.5f) - ((_e1228 * _e1229) * 0.1f));
                                let _e1233 = aa;
                                let _e1236 = q_7[0u];
                                let _e1238 = ex;
                                let _e1241 = q_7[1u];
                                let _e1243 = th;
                                param_295 = -(_e1233);
                                let _e1247 = aa;
                                param_296 = _e1247;
                                param_297 = max((abs(_e1236) - _e1238), (abs(_e1241) - (_e1243 * 0.5f)));
                                let _e1248 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_295), (&param_296), (&param_297));
                                inT = (1f - _e1248);
                                let _e1250 = seed_3;
                                param_298 = _e1250;
                                param_299 = 1f;
                                let _e1251 = frHv_u0028_f1_u003b_f1_u003b((&param_298), (&param_299));
                                let _e1252 = i_16;
                                hh = fract((_e1251 + (f32(_e1252) * 0.37f)));
                                let _e1257 = hh;
                                param_300 = _e1257;
                                let _e1258 = fr_hue2rgb_u0028_f1_u003b((&param_300));
                                tc_2 = mix(_e1258, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1261 = q_7[0u];
                                let _e1262 = (*T_2);
                                let _e1266 = q_7[1u];
                                let _e1267 = (*T_2);
                                let _e1271 = seed_3;
                                param_301 = (vec2<f32>((_e1261 / (_e1262 * 0.03f)), (_e1266 / (_e1267 * 0.6f))) + vec2(_e1271));
                                let _e1274 = frN_u0028_vf2_u003b((&param_301));
                                let _e1277 = tc_2;
                                tc_2 = (_e1277 * (0.94f + (0.06f * _e1274)));
                                let _e1279 = th;
                                let _e1282 = q_7[1u];
                                param_302 = 0f;
                                param_303 = (_e1279 * 0.5f);
                                param_304 = abs(_e1282);
                                let _e1284 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_302), (&param_303), (&param_304));
                                let _e1287 = tc_2;
                                tc_2 = (_e1287 + vec3((0.05f * (1f - _e1284))));
                                let _e1290 = inT;
                                let _e1292 = tA;
                                param_305 = _e1292;
                                let _e1293 = tC;
                                param_306 = _e1293;
                                param_307 = (_e1290 * 0.8f);
                                let _e1294 = tc_2;
                                param_308 = _e1294;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_305), (&param_306), (&param_307), (&param_308));
                                let _e1295 = param_305;
                                tA = _e1295;
                                let _e1296 = param_306;
                                tC = _e1296;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1297 = i_16;
                                i_16 = (_e1297 + 1i);
                            }
                        }
                        let _e1299 = fc;
                        let _e1300 = tC;
                        let _e1301 = tA;
                        fc = mix(_e1299, _e1300, vec3(_e1301));
                        let _e1304 = tA;
                        innerA = _e1304;
                        let _e1305 = tC;
                        innerC = _e1305;
                    } else {
                        let _e1306 = (*st_1);
                        if (_e1306 == 6i) {
                            let _e1308 = seed_3;
                            param_309 = _e1308;
                            param_310 = 1f;
                            let _e1309 = frHv_u0028_f1_u003b_f1_u003b((&param_309), (&param_310));
                            v0_ = _e1309;
                            let _e1310 = seed_3;
                            param_311 = _e1310;
                            param_312 = 2f;
                            let _e1311 = frHv_u0028_f1_u003b_f1_u003b((&param_311), (&param_312));
                            v1_ = _e1311;
                            let _e1312 = seed_3;
                            param_313 = _e1312;
                            param_314 = 3f;
                            let _e1313 = frHv_u0028_f1_u003b_f1_u003b((&param_313), (&param_314));
                            v2_ = _e1313;
                            let _e1314 = seed_3;
                            param_315 = _e1314;
                            param_316 = 4f;
                            let _e1315 = frHv_u0028_f1_u003b_f1_u003b((&param_315), (&param_316));
                            v3_ = _e1315;
                            let _e1316 = seed_3;
                            param_317 = _e1316;
                            param_318 = 5f;
                            let _e1317 = frHv_u0028_f1_u003b_f1_u003b((&param_317), (&param_318));
                            v4_ = _e1317;
                            let _e1318 = (*T_2);
                            let _e1319 = v0_;
                            let _e1324 = unnamed_1.B_P[81i];
                            bk = ((_e1318 * mix(0.45f, 0.95f, _e1319)) * ((0.7f + ((0.6f * _e1324) * 0f)) + 0f));
                            let _e1330 = v3_;
                            let _e1333 = mh;
                            let _e1337 = unnamed_1.B_P[86i];
                            let _e1339 = mh;
                            rP = (((0.004f + (0.03f * _e1330)) * _e1333) + ((_e1337 * 0.3f) * _e1339));
                            let _e1342 = p_12;
                            let _e1343 = (*T_2);
                            let _e1347 = seed_3;
                            param_319 = ((_e1342 / vec2((_e1343 * 0.7f))) + vec2(_e1347));
                            let _e1350 = frFbm_u0028_vf2_u003b((&param_319));
                            let _e1352 = p_12;
                            let _e1353 = (*T_2);
                            let _e1357 = seed_3;
                            param_320 = ((_e1352 / vec2((_e1353 * 0.1f))) + vec2(_e1357));
                            let _e1360 = frN_u0028_vf2_u003b((&param_320));
                            nP = ((_e1350 * 0.65f) + (_e1360 * 0.35f));
                            let _e1363 = p_12;
                            param_321 = _e1363;
                            let _e1364 = (*hp_1);
                            param_322 = _e1364;
                            let _e1365 = rP;
                            param_323 = _e1365;
                            let _e1366 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_321), (&param_322), (&param_323));
                            let _e1367 = nP;
                            let _e1368 = (*T_2);
                            let _e1371 = rough;
                            sdP = (_e1366 + (((_e1367 * _e1368) * 0.05f) * (0.4f + (_e1371 * 1.5f))));
                            let _e1376 = aa;
                            param_324 = -(_e1376);
                            let _e1378 = aa;
                            param_325 = _e1378;
                            let _e1379 = sdP;
                            param_326 = _e1379;
                            let _e1380 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_324), (&param_325), (&param_326));
                            cov_1 = (1f - _e1380);
                            let _e1382 = p_12;
                            let _e1383 = (*T_2);
                            let _e1384 = v1_;
                            let _e1389 = seed_3;
                            param_327 = (((_e1382 / vec2((_e1383 * mix(1.2f, 3f, _e1384)))) + vec2((_e1389 * 1.1f))) + vec2(3f));
                            let _e1395 = frFbm_u0028_vf2_u003b((&param_327));
                            let _e1397 = bk;
                            let _e1399 = v2_;
                            let _e1402 = rough;
                            wv = ((((_e1395 - 0.5f) * _e1397) * mix(0.5f, 1.3f, _e1399)) * (0.5f + _e1402));
                            let _e1405 = bk;
                            let _e1406 = v4_;
                            let _e1409 = rP;
                            rO = ((_e1405 * mix(0.8f, 2.4f, _e1406)) + _e1409);
                            let _e1411 = (*hp_1);
                            let _e1412 = bk;
                            let _e1415 = p_12;
                            param_328 = _e1415;
                            param_329 = (_e1411 + vec2(_e1412));
                            let _e1416 = rO;
                            param_330 = _e1416;
                            let _e1417 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_328), (&param_329), (&param_330));
                            let _e1418 = wv;
                            let _e1420 = p_12;
                            let _e1421 = (*T_2);
                            let _e1425 = seed_3;
                            param_331 = (((_e1420 / vec2((_e1421 * 0.06f))) + vec2(_e1425)) + vec2(9f));
                            let _e1430 = frN_u0028_vf2_u003b((&param_331));
                            let _e1432 = (*T_2);
                            let _e1435 = rough;
                            sdB = ((_e1417 - _e1418) + ((((_e1430 - 0.5f) * _e1432) * 0.05f) * (0.3f + _e1435)));
                            let _e1439 = aa;
                            param_332 = -(_e1439);
                            let _e1441 = aa;
                            param_333 = _e1441;
                            let _e1442 = sdB;
                            param_334 = _e1442;
                            let _e1443 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_332), (&param_333), (&param_334));
                            blk = (1f - _e1443);
                            let _e1445 = (*T_2);
                            cell_4 = max((_e1445 * 0.07f), 1.5f);
                            let _e1448 = (*dO_1);
                            let _e1449 = cell_4;
                            cp = floor((_e1448 / vec2(_e1449)));
                            let _e1453 = cp;
                            let _e1454 = seed_3;
                            param_335 = (_e1453 + vec2((_e1454 * 0.37f)));
                            let _e1458 = fr_hash12_u0028_vf2_u003b((&param_335));
                            sp_2 = _e1458;
                            let _e1459 = sdB;
                            let _e1462 = (*T_2);
                            nearB = exp((-(max(_e1459, 0f)) / (_e1462 * 0.22f)));
                            let _e1466 = rough;
                            param_336 = (0.82f - (0.2f * _e1466));
                            param_337 = 0.97f;
                            let _e1469 = sp_2;
                            param_338 = _e1469;
                            let _e1470 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_336), (&param_337), (&param_338));
                            let _e1471 = nearB;
                            let _e1473 = sdB;
                            dotR = ((_e1470 * _e1471) * step(0f, _e1473));
                            let _e1476 = (*dO_1);
                            let _e1477 = cell_4;
                            cf = (fract((_e1476 / vec2(_e1477))) - vec2(0.5f));
                            let _e1483 = dotR;
                            let _e1484 = cf;
                            let _e1486 = cp;
                            param_339 = (_e1486 + vec2(7f));
                            let _e1489 = fr_hash12_u0028_vf2_u003b((&param_339));
                            param_340 = 0.25f;
                            param_341 = 0.5f;
                            param_342 = (length(_e1484) / (0.5f + (0.4f * _e1489)));
                            let _e1493 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_340), (&param_341), (&param_342));
                            spl = (_e1483 * (1f - _e1493));
                            let _e1496 = blk;
                            let _e1497 = spl;
                            blk = max(_e1496, _e1497);
                            let _e1499 = col_1;
                            paper = _e1499;
                            let _e1500 = paper;
                            let _e1501 = shadow;
                            let _e1505 = blk;
                            fc = mix((_e1500 * (1f - (_e1501 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1505));
                            let _e1508 = sdP;
                            let _e1512 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1508), 0f)) / max((_e1512 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1519 = (*st_1);
                            if (_e1519 == 7i) {
                                let _e1521 = seed_3;
                                param_343 = _e1521;
                                param_344 = 1f;
                                let _e1522 = frHv_u0028_f1_u003b_f1_u003b((&param_343), (&param_344));
                                v0_1 = _e1522;
                                let _e1523 = seed_3;
                                param_345 = _e1523;
                                param_346 = 2f;
                                let _e1524 = frHv_u0028_f1_u003b_f1_u003b((&param_345), (&param_346));
                                v1_1 = _e1524;
                                let _e1525 = seed_3;
                                param_347 = _e1525;
                                param_348 = 3f;
                                let _e1526 = frHv_u0028_f1_u003b_f1_u003b((&param_347), (&param_348));
                                v2_1 = _e1526;
                                let _e1527 = seed_3;
                                param_349 = _e1527;
                                param_350 = 4f;
                                let _e1528 = frHv_u0028_f1_u003b_f1_u003b((&param_349), (&param_350));
                                v3_1 = _e1528;
                                let _e1529 = seed_3;
                                param_351 = _e1529;
                                param_352 = 5f;
                                let _e1530 = frHv_u0028_f1_u003b_f1_u003b((&param_351), (&param_352));
                                v4_1 = _e1530;
                                let _e1531 = v2_1;
                                if (_e1531 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1533 = v2_1;
                                    if (_e1533 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1535 = v2_1;
                                        local_11 = select(3i, 2i, (_e1535 < 0.78f));
                                    }
                                    let _e1538 = local_11;
                                    local_10 = _e1538;
                                }
                                let _e1539 = local_10;
                                tm = _e1539;
                                let _e1540 = (*T_2);
                                let _e1541 = v0_1;
                                bk_1 = (_e1540 * mix(0.45f, 0.85f, _e1541));
                                let _e1544 = bk_1;
                                let _e1545 = tm;
                                if (_e1545 == 0i) {
                                    let _e1547 = (*T_2);
                                    let _e1549 = v1_1;
                                    local_12 = ((_e1547 * 0.15f) * _e1549);
                                } else {
                                    let _e1551 = (*T_2);
                                    let _e1552 = v1_1;
                                    local_12 = (_e1551 * mix(0.62f, 0.95f, _e1552));
                                }
                                let _e1555 = local_12;
                                bkB = (_e1544 + _e1555);
                                let _e1557 = v3_1;
                                let _e1560 = mh;
                                let _e1564 = unnamed_1.B_P[86i];
                                let _e1566 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1557)) * _e1560) + ((_e1564 * 0.3f) * _e1566));
                                let _e1569 = p_12;
                                param_353 = _e1569;
                                let _e1570 = (*hp_1);
                                param_354 = _e1570;
                                let _e1571 = rP_1;
                                param_355 = _e1571;
                                let _e1572 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_353), (&param_354), (&param_355));
                                sdPh = _e1572;
                                let _e1573 = p_12;
                                let _e1574 = (*T_2);
                                let _e1578 = seed_3;
                                param_356 = ((_e1573 / vec2((_e1574 * 0.5f))) + vec2(_e1578));
                                let _e1581 = frFbm_u0028_vf2_u003b((&param_356));
                                let _e1583 = p_12;
                                let _e1584 = (*T_2);
                                let _e1588 = seed_3;
                                param_357 = ((_e1583 / vec2((_e1584 * 0.08f))) + vec2(_e1588));
                                let _e1591 = frN_u0028_vf2_u003b((&param_357));
                                nP_1 = ((_e1581 * 0.7f) + (_e1591 * 0.3f));
                                let _e1594 = sdPh;
                                let _e1595 = nP_1;
                                let _e1596 = (*T_2);
                                let _e1599 = rough;
                                sdP_1 = (_e1594 + (((_e1595 * _e1596) * 0.07f) * (0.3f + (_e1599 * 1.4f))));
                                let _e1604 = aa;
                                param_358 = -(_e1604);
                                let _e1606 = aa;
                                param_359 = _e1606;
                                let _e1607 = sdP_1;
                                param_360 = _e1607;
                                let _e1608 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_358), (&param_359), (&param_360));
                                cov_1 = (1f - _e1608);
                                let _e1610 = (*hp_1);
                                let _e1611 = bk_1;
                                let _e1612 = bk_1;
                                let _e1613 = bkB;
                                hpB = (_e1610 + vec2<f32>(_e1611, ((_e1612 + _e1613) * 0.5f)));
                                let _e1618 = bk_1;
                                let _e1619 = bkB;
                                cB = vec2<f32>(0f, ((_e1618 - _e1619) * 0.5f));
                                let _e1623 = p_12;
                                let _e1624 = cB;
                                let _e1626 = bk_1;
                                let _e1627 = v3_1;
                                param_361 = (_e1623 - _e1624);
                                let _e1630 = hpB;
                                param_362 = _e1630;
                                param_363 = (_e1626 * mix(0.5f, 1.8f, _e1627));
                                let _e1631 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_361), (&param_362), (&param_363));
                                sdB_1 = _e1631;
                                let _e1632 = p_12;
                                let _e1633 = (*T_2);
                                let _e1637 = seed_3;
                                param_364 = (((_e1632 / vec2((_e1633 * 0.9f))) + vec2((_e1637 * 1.3f))) + vec2(5f));
                                let _e1643 = frFbm_u0028_vf2_u003b((&param_364));
                                let _e1645 = (*T_2);
                                let _e1648 = rough;
                                let _e1651 = p_12;
                                let _e1652 = (*T_2);
                                let _e1656 = seed_3;
                                param_365 = (((_e1651 / vec2((_e1652 * 0.12f))) + vec2(_e1656)) + vec2(11f));
                                let _e1661 = frN_u0028_vf2_u003b((&param_365));
                                let _e1663 = (*T_2);
                                let _e1667 = sdB_1;
                                sdB_1 = (_e1667 + (((((_e1643 - 0.5f) * _e1645) * 0.22f) * (0.3f + _e1648)) + (((_e1661 - 0.5f) * _e1663) * 0.05f)));
                                let _e1669 = aa;
                                param_366 = -(_e1669);
                                let _e1671 = aa;
                                param_367 = _e1671;
                                let _e1672 = sdB_1;
                                param_368 = _e1672;
                                let _e1673 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_366), (&param_367), (&param_368));
                                blk_1 = (1f - _e1673);
                                let _e1675 = v4_1;
                                let _e1677 = p_12;
                                let _e1678 = (*T_2);
                                let _e1682 = seed_3;
                                param_369 = ((_e1677 / vec2((_e1678 * 0.3f))) + vec2((_e1682 * 2f)));
                                let _e1686 = frN_u0028_vf2_u003b((&param_369));
                                param_370 = mix(0.95f, 0.72f, _e1675);
                                param_371 = 0.94f;
                                param_372 = _e1686;
                                let _e1687 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_370), (&param_371), (&param_372));
                                let _e1688 = (*T_2);
                                param_373 = (-(_e1688) * 0.25f);
                                param_374 = 0f;
                                let _e1691 = sdB_1;
                                param_375 = _e1691;
                                let _e1692 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_373), (&param_374), (&param_375));
                                nib = (_e1687 * _e1692);
                                let _e1694 = nib;
                                let _e1696 = blk_1;
                                blk_1 = (_e1696 * (1f - _e1694));
                                let _e1698 = col_1;
                                let _e1699 = shadow;
                                let _e1703 = blk_1;
                                fc = mix((_e1698 * (1f - (_e1699 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1703));
                                let _e1706 = seed_3;
                                param_376 = _e1706;
                                param_377 = 6f;
                                let _e1707 = frHv_u0028_f1_u003b_f1_u003b((&param_376), (&param_377));
                                mir = (_e1707 > 0.5f);
                                let _e1709 = mir;
                                if _e1709 {
                                    let _e1711 = (*hp_1)[0u];
                                    let _e1714 = p_12[0u];
                                    local_13 = ((_e1711 * 0.94f) - _e1714);
                                } else {
                                    let _e1717 = p_12[0u];
                                    let _e1719 = (*hp_1)[0u];
                                    local_13 = (_e1717 + (_e1719 * 0.94f));
                                }
                                let _e1722 = local_13;
                                run = _e1722;
                                txt = 0f;
                                let _e1723 = tm;
                                if (_e1723 == 3i) {
                                    let _e1725 = bkB;
                                    h_6 = (_e1725 * 0.16f);
                                    let _e1727 = run;
                                    let _e1729 = p_12[1u];
                                    let _e1731 = (*hp_1)[1u];
                                    let _e1732 = bkB;
                                    param_378 = 0i;
                                    param_379 = vec2<f32>(_e1727, (_e1729 + (_e1731 + (_e1732 * 0.36f))));
                                    let _e1737 = h_6;
                                    param_380 = _e1737;
                                    let _e1738 = (*txtW);
                                    param_381 = _e1738;
                                    let _e1739 = (*zoom_2);
                                    param_382 = _e1739;
                                    let _e1740 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_378), (&param_379), (&param_380), (&param_381), (&param_382));
                                    t0_ = _e1740;
                                    let _e1741 = run;
                                    let _e1743 = p_12[1u];
                                    let _e1745 = (*hp_1)[1u];
                                    let _e1746 = bkB;
                                    param_383 = 2i;
                                    param_384 = vec2<f32>(_e1741, (_e1743 + (_e1745 + (_e1746 * 0.7f))));
                                    let _e1751 = h_6;
                                    param_385 = _e1751;
                                    let _e1752 = (*txtW);
                                    param_386 = _e1752;
                                    let _e1753 = (*zoom_2);
                                    param_387 = _e1753;
                                    let _e1754 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_383), (&param_384), (&param_385), (&param_386), (&param_387));
                                    t2_1 = _e1754;
                                    let _e1755 = t0_;
                                    let _e1756 = t2_1;
                                    txt = max(_e1755, _e1756);
                                } else {
                                    let _e1758 = tm;
                                    if (_e1758 == 1i) {
                                        let _e1760 = run;
                                        let _e1762 = p_12[1u];
                                        let _e1764 = (*hp_1)[1u];
                                        let _e1765 = bkB;
                                        let _e1770 = bkB;
                                        param_388 = 0i;
                                        param_389 = vec2<f32>(_e1760, (_e1762 + (_e1764 + (_e1765 * 0.62f))));
                                        param_390 = (_e1770 * 0.24f);
                                        let _e1772 = (*txtW);
                                        param_391 = _e1772;
                                        let _e1773 = (*zoom_2);
                                        param_392 = _e1773;
                                        let _e1774 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_388), (&param_389), (&param_390), (&param_391), (&param_392));
                                        txt = _e1774;
                                    } else {
                                        let _e1775 = tm;
                                        if (_e1775 == 2i) {
                                            let _e1777 = run;
                                            let _e1779 = p_12[1u];
                                            let _e1781 = (*hp_1)[1u];
                                            let _e1782 = bkB;
                                            let _e1787 = bkB;
                                            param_393 = 2i;
                                            param_394 = vec2<f32>(_e1777, (_e1779 + (_e1781 + (_e1782 * 0.62f))));
                                            param_395 = (_e1787 * 0.24f);
                                            let _e1789 = (*txtW);
                                            param_396 = _e1789;
                                            let _e1790 = (*zoom_2);
                                            param_397 = _e1790;
                                            let _e1791 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_393), (&param_394), (&param_395), (&param_396), (&param_397));
                                            txt = _e1791;
                                        }
                                    }
                                }
                                let _e1792 = fc;
                                let _e1793 = (*txtC);
                                let _e1794 = txt;
                                let _e1795 = blk_1;
                                let _e1798 = p_12[0u];
                                let _e1801 = (*hp_1)[0u];
                                fc = mix(_e1792, _e1793, vec3((((_e1794 * _e1795) * step(abs(_e1798), (_e1801 * 0.97f))) * 0.9f)));
                                let _e1808 = sdP_1;
                                let _e1812 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1808), 0f)) / max((_e1812 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1818 = (*st_1);
                                if (_e1818 == 8i) {
                                    let _e1820 = seed_3;
                                    param_398 = _e1820;
                                    param_399 = 1f;
                                    let _e1821 = frHv_u0028_f1_u003b_f1_u003b((&param_398), (&param_399));
                                    r0_ = _e1821;
                                    let _e1822 = seed_3;
                                    param_400 = _e1822;
                                    param_401 = 2f;
                                    let _e1823 = frHv_u0028_f1_u003b_f1_u003b((&param_400), (&param_401));
                                    r1_ = _e1823;
                                    let _e1824 = seed_3;
                                    param_402 = _e1824;
                                    param_403 = 3f;
                                    let _e1825 = frHv_u0028_f1_u003b_f1_u003b((&param_402), (&param_403));
                                    r2_ = _e1825;
                                    let _e1826 = seed_3;
                                    param_404 = _e1826;
                                    param_405 = 4f;
                                    let _e1827 = frHv_u0028_f1_u003b_f1_u003b((&param_404), (&param_405));
                                    r3_ = _e1827;
                                    let _e1828 = seed_3;
                                    param_406 = _e1828;
                                    param_407 = 5f;
                                    let _e1829 = frHv_u0028_f1_u003b_f1_u003b((&param_406), (&param_407));
                                    r4_1 = _e1829;
                                    let _e1830 = seed_3;
                                    param_408 = _e1830;
                                    param_409 = 6f;
                                    let _e1831 = frHv_u0028_f1_u003b_f1_u003b((&param_408), (&param_409));
                                    r5_ = _e1831;
                                    let _e1832 = r0_;
                                    if (_e1832 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1834 = r0_;
                                        local_14 = select(2i, 1i, (_e1834 < 0.8f));
                                    }
                                    let _e1837 = local_14;
                                    sideMode = _e1837;
                                    let _e1838 = r1_;
                                    ci = i32(floor((_e1838 * 4f)));
                                    let _e1842 = ci;
                                    if (_e1842 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1844 = ci;
                                        if (_e1844 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1846 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1846 == 2i)));
                                        }
                                        let _e1850 = local_16;
                                        local_15 = _e1850;
                                    }
                                    let _e1851 = local_15;
                                    gc_1 = _e1851;
                                    let _e1852 = ci;
                                    if (_e1852 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1854 = ci;
                                        if (_e1854 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1856 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1856 == 2i)));
                                        }
                                        let _e1860 = local_18;
                                        local_17 = _e1860;
                                    }
                                    let _e1861 = local_17;
                                    lc = _e1861;
                                    let _e1862 = (*T_2);
                                    let _e1863 = r2_;
                                    bk_2 = (_e1862 * mix(0.3f, 0.75f, _e1863));
                                    let _e1866 = r3_;
                                    let _e1869 = mh;
                                    let _e1873 = unnamed_1.B_P[86i];
                                    let _e1875 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1866)) * _e1869) + ((_e1873 * 0.3f) * _e1875));
                                    let _e1878 = p_12;
                                    param_410 = _e1878;
                                    let _e1879 = (*hp_1);
                                    param_411 = _e1879;
                                    let _e1880 = rP_2;
                                    param_412 = _e1880;
                                    let _e1881 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_410), (&param_411), (&param_412));
                                    let _e1882 = p_12;
                                    let _e1883 = (*T_2);
                                    let _e1887 = seed_3;
                                    param_413 = ((_e1882 / vec2((_e1883 * 0.5f))) + vec2(_e1887));
                                    let _e1890 = frFbm_u0028_vf2_u003b((&param_413));
                                    let _e1891 = (*T_2);
                                    let _e1894 = rough;
                                    sdP_2 = (_e1881 + (((_e1890 * _e1891) * 0.03f) * (0.3f + _e1894)));
                                    let _e1898 = aa;
                                    param_414 = -(_e1898);
                                    let _e1900 = aa;
                                    param_415 = _e1900;
                                    let _e1901 = sdP_2;
                                    param_416 = _e1901;
                                    let _e1902 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_414), (&param_415), (&param_416));
                                    cov_1 = (1f - _e1902);
                                    let _e1904 = (*hp_1);
                                    let _e1905 = bk_2;
                                    let _e1908 = rP_2;
                                    let _e1909 = bk_2;
                                    let _e1911 = p_12;
                                    param_417 = _e1911;
                                    param_418 = (_e1904 + vec2(_e1905));
                                    param_419 = (_e1908 + _e1909);
                                    let _e1912 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_417), (&param_418), (&param_419));
                                    let _e1913 = p_12;
                                    let _e1914 = (*T_2);
                                    let _e1918 = seed_3;
                                    param_420 = ((_e1913 / vec2((_e1914 * 0.8f))) + vec2((_e1918 * 1.3f)));
                                    let _e1922 = frFbm_u0028_vf2_u003b((&param_420));
                                    let _e1924 = (*T_2);
                                    let _e1927 = rough;
                                    sdB_2 = (_e1912 + ((((_e1922 - 0.5f) * _e1924) * 0.18f) * (0.3f + _e1927)));
                                    let _e1931 = aa;
                                    param_421 = -(_e1931);
                                    let _e1933 = aa;
                                    param_422 = _e1933;
                                    let _e1934 = sdB_2;
                                    param_423 = _e1934;
                                    let _e1935 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_421), (&param_422), (&param_423));
                                    blk_2 = (1f - _e1935);
                                    let _e1937 = col_1;
                                    let _e1938 = shadow;
                                    let _e1942 = blk_2;
                                    fc = mix((_e1937 * (1f - (_e1938 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1942));
                                    let _e1946 = (*hp_1)[1u];
                                    let _e1947 = r4_1;
                                    per_1 = (_e1946 * mix(0.3f, 0.6f, _e1947));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_17 = 0i;
                                    loop {
                                        let _e1950 = i_17;
                                        if (_e1950 < 2i) {
                                            let _e1952 = sideMode;
                                            let _e1953 = (_e1952 == 1i);
                                            phi_2557_ = _e1953;
                                            if !(_e1953) {
                                                let _e1955 = sideMode;
                                                let _e1957 = i_17;
                                                phi_2557_ = ((_e1955 == 0i) && (_e1957 == 0i));
                                            }
                                            let _e1961 = phi_2557_;
                                            phi_2566_ = _e1961;
                                            if !(_e1961) {
                                                let _e1963 = sideMode;
                                                let _e1965 = i_17;
                                                phi_2566_ = ((_e1963 == 2i) && (_e1965 == 1i));
                                            }
                                            let _e1969 = phi_2566_;
                                            on = _e1969;
                                            let _e1970 = on;
                                            if !(_e1970) {
                                                continue;
                                            }
                                            let _e1972 = i_17;
                                            fi_2 = f32(_e1972);
                                            let _e1974 = i_17;
                                            if (_e1974 == 0i) {
                                                let _e1977 = p_12[0u];
                                                let _e1979 = (*hp_1)[0u];
                                                local_19 = -((_e1977 + _e1979));
                                            } else {
                                                let _e1983 = p_12[0u];
                                                let _e1985 = (*hp_1)[0u];
                                                local_19 = (_e1983 - _e1985);
                                            }
                                            let _e1987 = local_19;
                                            xo = _e1987;
                                            let _e1989 = p_12[1u];
                                            let _e1991 = (*hp_1)[1u];
                                            let _e1993 = per_1;
                                            let _e1995 = seed_3;
                                            let _e1996 = fi_2;
                                            param_424 = vec2<f32>(_e1995, (1f + (_e1996 * 5f)));
                                            let _e2000 = frN_u0028_vf2_u003b((&param_424));
                                            let _e2003 = fi_2;
                                            ph = fract(((((_e1989 + _e1991) / _e1993) + (0.3f * _e2000)) + (_e2003 * 0.37f)));
                                            param_425 = 0.08f;
                                            param_426 = 0.2f;
                                            let _e2007 = ph;
                                            param_427 = _e2007;
                                            let _e2008 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_425), (&param_426), (&param_427));
                                            param_428 = 0.55f;
                                            param_429 = 0.7f;
                                            let _e2009 = ph;
                                            param_430 = _e2009;
                                            let _e2010 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_428), (&param_429), (&param_430));
                                            pat = (_e2008 * (1f - _e2010));
                                            let _e2013 = p_12;
                                            let _e2014 = (*T_2);
                                            let _e2019 = seed_3;
                                            let _e2022 = fi_2;
                                            param_431 = (((_e2013 / vec2(max((_e2014 * 0.15f), 1f))) + vec2(_e2019)) + vec2((_e2022 * 3f)));
                                            let _e2026 = frN_u0028_vf2_u003b((&param_431));
                                            nn = (0.65f + (0.35f * _e2026));
                                            let _e2029 = xo;
                                            let _e2030 = bk_2;
                                            let _e2035 = bk_2;
                                            let _e2040 = pat;
                                            let _e2042 = nn;
                                            g_1 = ((exp((-(abs((_e2029 + (_e2030 * 0.15f)))) / ((_e2035 * 0.9f) + 1f))) * _e2040) * _e2042);
                                            let _e2044 = gOutT;
                                            let _e2045 = g_1;
                                            let _e2046 = aa;
                                            param_432 = -(_e2046);
                                            let _e2048 = aa;
                                            param_433 = _e2048;
                                            let _e2049 = xo;
                                            param_434 = _e2049;
                                            let _e2050 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_432), (&param_433), (&param_434));
                                            gOutT = max(_e2044, (_e2045 * _e2050));
                                            let _e2053 = gInT;
                                            let _e2054 = g_1;
                                            let _e2055 = aa;
                                            param_435 = -(_e2055);
                                            let _e2057 = aa;
                                            param_436 = _e2057;
                                            let _e2058 = xo;
                                            param_437 = _e2058;
                                            let _e2059 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_435), (&param_436), (&param_437));
                                            gInT = max(_e2053, ((_e2054 * (1f - _e2059)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2064 = i_17;
                                            i_17 = (_e2064 + 1i);
                                        }
                                    }
                                    let _e2066 = fc;
                                    let _e2067 = gc_1;
                                    let _e2068 = gOutT;
                                    let _e2071 = blk_2;
                                    fc = mix(_e2066, _e2067, vec3((clamp((_e2068 * 0.95f), 0f, 1f) * _e2071)));
                                    let _e2075 = sdP_2;
                                    let _e2079 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2075), 0f)) / max((_e2079 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2085 = A_2;
                                    param_438 = _e2085;
                                    let _e2086 = C_1;
                                    param_439 = _e2086;
                                    let _e2087 = a1_;
                                    param_440 = _e2087;
                                    param_441 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_438), (&param_439), (&param_440), (&param_441));
                                    let _e2088 = param_438;
                                    A_2 = _e2088;
                                    let _e2089 = param_439;
                                    C_1 = _e2089;
                                    let _e2090 = A_2;
                                    param_442 = _e2090;
                                    let _e2091 = C_1;
                                    param_443 = _e2091;
                                    let _e2092 = gInT;
                                    param_444 = _e2092;
                                    let _e2093 = gc_1;
                                    param_445 = _e2093;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_442), (&param_443), (&param_444), (&param_445));
                                    let _e2094 = param_442;
                                    A_2 = _e2094;
                                    let _e2095 = param_443;
                                    C_1 = _e2095;
                                    let _e2096 = r5_;
                                    if (_e2096 > 0.45f) {
                                        let _e2098 = r5_;
                                        cx = select(-1f, 1f, (_e2098 > 0.72f));
                                        let _e2101 = r5_;
                                        let _e2103 = r5_;
                                        cy = select(-1f, 1f, ((_e2101 > 0.58f) && (_e2103 < 0.86f)));
                                        let _e2107 = cx;
                                        let _e2108 = cy;
                                        let _e2110 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2107, _e2108) * _e2110);
                                        let _e2112 = p_12;
                                        let _e2113 = cc_1;
                                        let _e2116 = mh;
                                        dl_2 = max((length((_e2112 - _e2113)) / (_e2116 * 0.5f)), 0.000001f);
                                        let _e2120 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2120, 1.6f))));
                                        let _e2125 = A_2;
                                        param_446 = _e2125;
                                        let _e2126 = C_1;
                                        param_447 = _e2126;
                                        let _e2127 = lk;
                                        param_448 = _e2127;
                                        let _e2128 = lc;
                                        param_449 = _e2128;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_446), (&param_447), (&param_448), (&param_449));
                                        let _e2129 = param_446;
                                        A_2 = _e2129;
                                        let _e2130 = param_447;
                                        C_1 = _e2130;
                                    }
                                    let _e2131 = A_2;
                                    innerA = _e2131;
                                    let _e2132 = C_1;
                                    innerC = _e2132;
                                } else {
                                    let _e2133 = (*st_1);
                                    if (_e2133 == 9i) {
                                        let _e2136 = (*outSize_4)[1u];
                                        let _e2138 = (*outSize_4)[0u];
                                        pt = (_e2136 > _e2138);
                                        let _e2140 = pt;
                                        if _e2140 {
                                            let _e2141 = p_12;
                                            local_20 = _e2141.yx;
                                        } else {
                                            let _e2143 = p_12;
                                            local_20 = _e2143;
                                        }
                                        let _e2144 = local_20;
                                        pq = _e2144;
                                        let _e2145 = pt;
                                        if _e2145 {
                                            let _e2146 = (*hp_1);
                                            local_21 = _e2146.yx;
                                        } else {
                                            let _e2148 = (*hp_1);
                                            local_21 = _e2148;
                                        }
                                        let _e2149 = local_21;
                                        hq = _e2149;
                                        let _e2150 = pt;
                                        if _e2150 {
                                            let _e2151 = (*cv_1);
                                            local_22 = _e2151.yx;
                                        } else {
                                            let _e2153 = (*cv_1);
                                            local_22 = _e2153;
                                        }
                                        let _e2154 = local_22;
                                        Cq = (_e2154 * 0.5f);
                                        let _e2156 = seed_3;
                                        param_450 = _e2156;
                                        param_451 = 1f;
                                        let _e2157 = frHv_u0028_f1_u003b_f1_u003b((&param_450), (&param_451));
                                        s0_1 = _e2157;
                                        let _e2158 = seed_3;
                                        param_452 = _e2158;
                                        param_453 = 2f;
                                        let _e2159 = frHv_u0028_f1_u003b_f1_u003b((&param_452), (&param_453));
                                        s1_ = _e2159;
                                        let _e2160 = seed_3;
                                        param_454 = _e2160;
                                        param_455 = 3f;
                                        let _e2161 = frHv_u0028_f1_u003b_f1_u003b((&param_454), (&param_455));
                                        s2_ = _e2161;
                                        let _e2162 = seed_3;
                                        param_456 = _e2162;
                                        param_457 = 4f;
                                        let _e2163 = frHv_u0028_f1_u003b_f1_u003b((&param_456), (&param_457));
                                        s3_ = _e2163;
                                        let _e2164 = seed_3;
                                        param_458 = _e2164;
                                        param_459 = 5f;
                                        let _e2165 = frHv_u0028_f1_u003b_f1_u003b((&param_458), (&param_459));
                                        s4_ = _e2165;
                                        let _e2166 = s0_1;
                                        let _e2169 = mh;
                                        let _e2173 = unnamed_1.B_P[86i];
                                        let _e2175 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2166)) * _e2169) + ((_e2173 * 0.3f) * _e2175));
                                        let _e2178 = p_12;
                                        param_460 = _e2178;
                                        let _e2179 = (*hp_1);
                                        param_461 = _e2179;
                                        let _e2180 = rP_3;
                                        param_462 = _e2180;
                                        let _e2181 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_460), (&param_461), (&param_462));
                                        sd = _e2181;
                                        let _e2182 = aa;
                                        param_463 = -(_e2182);
                                        let _e2184 = aa;
                                        param_464 = _e2184;
                                        let _e2185 = sd;
                                        param_465 = _e2185;
                                        let _e2186 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_463), (&param_464), (&param_465));
                                        cov_1 = (1f - _e2186);
                                        let _e2189 = Cq[1u];
                                        let _e2191 = hq[1u];
                                        let _e2193 = (*T_2);
                                        band_1 = min((_e2189 - _e2191), (_e2193 * 1.9f));
                                        let _e2196 = col_1;
                                        fc = _e2196;
                                        let _e2197 = band_1;
                                        let _e2198 = s1_;
                                        pitch = (_e2197 * mix(1f, 1.28f, _e2198));
                                        let _e2202 = pq[0u];
                                        let _e2203 = pitch;
                                        k_10 = floor(((_e2202 / _e2203) + 0.5f));
                                        let _e2208 = pq[0u];
                                        let _e2209 = k_10;
                                        let _e2210 = pitch;
                                        lx = (_e2208 - (_e2209 * _e2210));
                                        let _e2214 = pq[1u];
                                        let _e2217 = hq[1u];
                                        let _e2218 = band_1;
                                        ly = (abs(_e2214) - (_e2217 + (_e2218 * 0.42f)));
                                        let _e2222 = pitch;
                                        let _e2223 = s2_;
                                        let _e2226 = band_1;
                                        let _e2227 = s2_;
                                        holeHp = vec2<f32>((_e2222 * mix(0.24f, 0.34f, _e2223)), (_e2226 * mix(0.17f, 0.22f, _e2227)));
                                        let _e2231 = lx;
                                        let _e2232 = ly;
                                        let _e2234 = band_1;
                                        let _e2235 = s3_;
                                        param_466 = vec2<f32>(_e2231, _e2232);
                                        let _e2238 = holeHp;
                                        param_467 = _e2238;
                                        param_468 = (_e2234 * mix(0.03f, 0.12f, _e2235));
                                        let _e2239 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_466), (&param_467), (&param_468));
                                        hole = _e2239;
                                        let _e2241 = hq[1u];
                                        let _e2243 = pq[1u];
                                        inBandZ = step(_e2241, abs(_e2243));
                                        let _e2246 = fc;
                                        let _e2247 = aa;
                                        param_469 = -(_e2247);
                                        let _e2249 = aa;
                                        param_470 = _e2249;
                                        let _e2250 = hole;
                                        param_471 = _e2250;
                                        let _e2251 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_469), (&param_470), (&param_471));
                                        let _e2253 = inBandZ;
                                        fc = mix(_e2246, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2251) * _e2253)));
                                        let _e2257 = s4_;
                                        mir_1 = (_e2257 > 0.5f);
                                        let _e2259 = seed_3;
                                        param_472 = _e2259;
                                        param_473 = 6f;
                                        let _e2260 = frHv_u0028_f1_u003b_f1_u003b((&param_472), (&param_473));
                                        sw_1 = (_e2260 > 0.5f);
                                        let _e2262 = band_1;
                                        h_7 = (_e2262 * 0.15f);
                                        let _e2265 = hq[1u];
                                        let _e2266 = band_1;
                                        yl = (_e2265 + (_e2266 * 0.8f));
                                        let _e2269 = mir_1;
                                        if _e2269 {
                                            let _e2271 = hq[0u];
                                            let _e2274 = pq[0u];
                                            local_23 = ((_e2271 * 0.9f) - _e2274);
                                        } else {
                                            let _e2277 = pq[0u];
                                            let _e2279 = hq[0u];
                                            local_23 = (_e2277 + (_e2279 * 0.9f));
                                        }
                                        let _e2282 = local_23;
                                        run_1 = _e2282;
                                        let _e2283 = sw_1;
                                        let _e2285 = run_1;
                                        let _e2287 = pq[1u];
                                        let _e2289 = yl;
                                        param_474 = select(0i, 1i, _e2283);
                                        param_475 = vec2<f32>(_e2285, (abs(_e2287) - _e2289));
                                        let _e2292 = h_7;
                                        param_476 = _e2292;
                                        let _e2293 = (*txtW);
                                        param_477 = _e2293;
                                        let _e2294 = (*zoom_2);
                                        param_478 = _e2294;
                                        let _e2295 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_474), (&param_475), (&param_476), (&param_477), (&param_478));
                                        top = _e2295;
                                        let _e2296 = sw_1;
                                        let _e2298 = run_1;
                                        let _e2300 = pq[1u];
                                        let _e2302 = yl;
                                        param_479 = select(1i, 0i, _e2296);
                                        param_480 = vec2<f32>(_e2298, (abs(_e2300) - _e2302));
                                        let _e2305 = h_7;
                                        param_481 = _e2305;
                                        let _e2306 = (*txtW);
                                        param_482 = _e2306;
                                        let _e2307 = (*zoom_2);
                                        param_483 = _e2307;
                                        let _e2308 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_479), (&param_480), (&param_481), (&param_482), (&param_483));
                                        bot = _e2308;
                                        let _e2310 = pq[1u];
                                        let _e2312 = top;
                                        let _e2313 = bot;
                                        txt_1 = select(_e2313, _e2312, (_e2310 > 0f));
                                        let _e2315 = fc;
                                        let _e2316 = (*txtC);
                                        let _e2317 = txt_1;
                                        let _e2318 = inBandZ;
                                        let _e2321 = pq[0u];
                                        let _e2324 = hq[0u];
                                        fc = mix(_e2315, _e2316, vec3((((_e2317 * _e2318) * step(abs(_e2321), (_e2324 * 0.96f))) * 0.92f)));
                                        let _e2331 = sd;
                                        let _e2335 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2331), 0f)) / max((_e2335 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2341 = shadow;
                                        let _e2343 = fc;
                                        fc = (_e2343 * (1f - _e2341));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2345 = cov_1;
    aOut = (1f - _e2345);
    let _e2347 = cov_1;
    let _e2348 = innerA;
    aIn = (_e2347 * _e2348);
    let _e2350 = aOut;
    let _e2351 = aIn;
    a_14 = (_e2350 + _e2351);
    let _e2353 = a_14;
    if (_e2353 > 0.0001f) {
        let _e2355 = fc;
        let _e2356 = aOut;
        let _e2358 = innerC;
        let _e2359 = aIn;
        let _e2362 = a_14;
        local_24 = (((_e2355 * _e2356) + (_e2358 * _e2359)) / vec3(_e2362));
    } else {
        let _e2365 = fc;
        local_24 = _e2365;
    }
    let _e2366 = local_24;
    rgb_2 = _e2366;
    let _e2367 = rgb_2;
    let _e2368 = a_14;
    return vec4<f32>(_e2367.x, _e2367.y, _e2367.z, _e2368);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_2: ptr<function, vec2<f32>>, g_2: ptr<function, FrameGeo>, outSize_5: ptr<function, vec2<f32>>, zoom_3: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_484: vec2<f32>;
    var param_485: vec2<f32>;
    var param_486: vec2<f32>;
    var param_487: f32;
    var param_488: i32;
    var param_489: vec2<f32>;
    var param_490: vec2<f32>;
    var param_491: f32;
    var param_492: vec4<f32>;
    var param_493: vec3<f32>;

    let _e513 = (*dO_2);
    param_484 = _e513;
    let _e515 = (*g_2).cen;
    param_485 = _e515;
    let _e517 = (*g_2).hp;
    param_486 = _e517;
    let _e519 = (*g_2).T;
    param_487 = _e519;
    let _e521 = (*g_2).st;
    param_488 = _e521;
    let _e522 = (*outSize_5);
    param_489 = _e522;
    let _e524 = (*g_2).cv;
    param_490 = _e524;
    let _e525 = (*zoom_3);
    param_491 = _e525;
    let _e526 = (*txtW_1);
    param_492 = _e526;
    let _e527 = (*txtC_1);
    param_493 = _e527;
    let _e528 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_484), (&param_485), (&param_486), (&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492), (&param_493));
    return _e528;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e501 = (*st_2);
    if (_e501 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e503 = (*st_2);
        if (_e503 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e505 = (*st_2);
            if (_e505 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e507 = (*st_2);
                if (_e507 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e509 = (*st_2);
                    if (_e509 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e511 = (*st_2);
                        if (_e511 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e513 = (*st_2);
                            if (_e513 == 9i) {
                                let _e515 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e515));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e518 = m_6;
    let _e519 = (*T_3);
    return (_e518 * _e519);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_6: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_3: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_494: i32;
    var param_495: f32;
    var param_496: bool;
    var scx: f32;
    var scy: f32;
    var local_25: f32;
    var phi_614_: bool;
    var phi_684_: bool;

    let _e509 = (*enabled);
    phi_614_ = _e509;
    if _e509 {
        let _e512 = unnamed_1.B_P[80i];
        phi_614_ = (_e512 > 0.5f);
    }
    let _e515 = phi_614_;
    g_3.on = _e515;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e522 = (*outSize_6);
    g_3.cv = _e522;
    let _e525 = g_3.on;
    if !(_e525) {
        let _e527 = g_3;
        return _e527;
    }
    let _e530 = unnamed_1.B_P[82i];
    eq = (_e530 > 0.5f);
    let _e534 = unnamed_1.B_P[80i];
    g_3.st = i32((_e534 + 0.5f));
    let _e539 = (*outSize_6)[0u];
    let _e541 = (*outSize_6)[1u];
    let _e545 = unnamed_1.B_P[81i];
    g_3.T = (min(_e539, _e541) * (0.012f + (0.2f * _e545)));
    let _e551 = (*outSize_6)[1u];
    let _e553 = (*outSize_6)[0u];
    let _e556 = g_3.st;
    param_494 = _e556;
    let _e558 = g_3.T;
    param_495 = _e558;
    param_496 = (_e551 > _e553);
    let _e559 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_494), (&param_495), (&param_496));
    mg = _e559;
    let _e560 = eq;
    if _e560 {
        let _e561 = (*canvasSize);
        g_3.cv = _e561;
        let _e564 = (*canvasSize)[0u];
        let _e565 = (_e564 < 0.5f);
        phi_684_ = _e565;
        if !(_e565) {
            let _e568 = (*canvasSize)[1u];
            phi_684_ = (_e568 < 0.5f);
        }
        let _e571 = phi_684_;
        if _e571 {
            let _e573 = (*outSize_6)[0u];
            let _e575 = mg[0u];
            let _e579 = (*outSize_6)[1u];
            let _e581 = mg[1u];
            let _e584 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e573 + (2f * _e575)), ((_e579 + _e581) + _e584)) + vec2(0.5f)));
        }
    }
    let _e592 = (*outSize_6)[0u];
    let _e594 = mg[0u];
    let _e598 = (*outSize_6)[0u];
    scx = ((_e592 - (2f * _e594)) / _e598);
    let _e601 = (*outSize_6)[1u];
    let _e603 = mg[1u];
    let _e606 = mg[2u];
    let _e609 = (*outSize_6)[1u];
    scy = (((_e601 - _e603) - _e606) / _e609);
    let _e611 = eq;
    if _e611 {
        local_25 = 1f;
    } else {
        let _e612 = scx;
        let _e613 = scy;
        local_25 = max(min(_e612, _e613), 0.05f);
    }
    let _e616 = local_25;
    g_3.sc = _e616;
    let _e619 = mg[2u];
    let _e621 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e619 - _e621) * 0.5f));
    let _e626 = (*outSize_6);
    let _e629 = g_3.sc;
    g_3.hp = ((_e626 * 0.5f) * _e629);
    let _e632 = g_3;
    return _e632;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_7: vec2<f32>;
    var fg: FrameGeo;
    var param_497: vec2<f32>;
    var param_498: vec2<f32>;
    var param_499: bool;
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
    var param_500: vec2<f32>;
    var param_501: FrameGeo;
    var param_502: vec2<f32>;
    var param_503: f32;
    var param_504: vec4<f32>;
    var param_505: vec3<f32>;
    var param_506: vec4<f32>;
    var param_507: vec2<f32>;
    var param_508: vec2<f32>;
    var param_509: f32;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var local_27: vec3<f32>;
    var param_510: vec3<f32>;
    var param_511: vec3<f32>;
    var fo_1: vec3<f32>;
    var local_28: vec3<f32>;
    var param_512: vec3<f32>;
    var param_513: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_514: vec4<f32>;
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
    var param_515: vec4<f32>;
    var param_516: vec4<f32>;
    var param_517: vec3<f32>;
    var param_518: vec2<f32>;
    var param_519: vec2<f32>;
    var param_520: vec2<f32>;
    var param_521: vec2<f32>;
    var param_522: vec4<f32>;
    var org: vec3<f32>;
    var c_22: vec3<f32>;
    var t_3: vec2<f32>;
    var bl_1: vec3<f32>;
    var param_523: vec4<f32>;
    var param_524: vec4<f32>;
    var param_525: vec4<f32>;
    var param_526: vec4<f32>;
    var lod_10: f32;
    var bl_2: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var param_527: vec3<f32>;
    var param_528: vec2<f32>;
    var param_529: vec2<f32>;
    var texLong: f32;
    var c0_: vec3<f32>;
    var bl_3: vec3<f32>;
    var param_530: vec2<f32>;
    var param_531: f32;
    var param_532: vec2<f32>;
    var param_533: f32;
    var gc_2: vec3<f32>;
    var hb_1: vec3<f32>;
    var param_534: vec2<f32>;
    var param_535: f32;
    var param_536: vec2<f32>;
    var param_537: f32;
    var d0_: vec3<f32>;
    var bd: vec3<f32>;
    var param_538: vec2<f32>;
    var param_539: f32;
    var param_540: vec2<f32>;
    var param_541: f32;
    var lbd: f32;
    var bs: vec3<f32>;
    var scr: vec3<f32>;
    var soft: vec3<f32>;
    var cl0_: vec3<f32>;
    var param_542: vec3<f32>;
    var param_543: vec2<f32>;
    var param_544: i32;
    var param_545: vec2<f32>;
    var param_546: f32;
    var param_547: f32;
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
    var param_548: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var param_549: vec3<f32>;
    var lc2_: vec3<f32>;
    var param_550: vec3<f32>;
    var param_551: vec2<f32>;
    var param_552: vec2<f32>;
    var param_553: vec2<f32>;
    var risk: f32;
    var param_554: vec3<f32>;
    var param_555: f32;
    var param_556: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_9: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_557: vec3<f32>;
    var param_558: vec3<f32>;
    var param_559: vec3<f32>;
    var param_560: vec3<f32>;
    var param_561: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_562: vec3<f32>;
    var param_563: vec3<f32>;
    var param_564: vec3<f32>;
    var param_565: vec3<f32>;
    var param_566: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_567: vec3<f32>;
    var param_568: f32;
    var g0_: f32;
    var satM: f32;
    var k_11: f32;
    var dk_2: f32;
    var param_569: vec3<f32>;
    var local_31: f32;
    var param_570: vec3<f32>;
    var param_571: vec2<f32>;
    var param_572: f32;
    var param_573: vec2<f32>;
    var param_574: f32;
    var param_575: f32;
    var param_576: f32;
    var hsv: vec3<f32>;
    var param_577: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_617: f32;
    var param_618: vec3<f32>;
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
    var param_619: vec3<f32>;
    var param_620: vec3<f32>;
    var param_621: vec2<f32>;
    var param_622: vec2<f32>;
    var param_623: vec2<f32>;
    var param_624: vec3<f32>;
    var param_625: f32;
    var param_626: vec3<f32>;
    var param_627: vec3<f32>;
    var param_628: f32;
    var param_629: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_630: f32;
    var hc3_: vec3<f32>;
    var param_631: f32;
    var mc3_: vec3<f32>;
    var param_632: f32;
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
    var param_633: f32;
    var param_634: i32;
    var param_635: f32;
    var param_636: i32;
    var param_637: f32;
    var r_7: f32;
    var dq: vec2<f32>;
    var D_2: vec4<f32>;
    var w1_3: f32;
    var w2_1: f32;
    var lt_1: f32;
    var dkk: f32;
    var param_638: vec3<f32>;
    var param_639: vec2<f32>;
    var param_640: i32;
    var param_641: vec2<f32>;
    var param_642: f32;
    var param_643: f32;
    var co_2: vec3<f32>;
    var cf_1: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum_1: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_644: vec2<f32>;
    var param_645: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_646: f32;
    var param_647: f32;
    var param_648: f32;
    var param_649: f32;
    var ampL: f32;
    var param_650: f32;
    var param_651: f32;
    var param_652: f32;
    var param_653: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_654: vec2<f32>;
    var param_655: f32;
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
    var param_656: f32;
    var param_657: i32;
    var param_658: f32;
    var param_659: i32;
    var param_660: f32;
    var pcn: vec3<f32>;
    var param_661: f32;
    var param_662: f32;
    var param_663: f32;
    var pc: vec3<f32>;
    var b_6: vec3<f32>;
    var y_6: f32;
    var param_664: vec3<f32>;
    var e_10: f32;
    var param_665: f32;
    var e2_1: f32;
    var param_666: f32;
    var gn: f32;
    var param_667: f32;
    var lit_1: f32;
    var hdr: vec3<f32>;
    var param_668: vec3<f32>;
    var param_669: vec3<f32>;
    var param_670: vec3<f32>;
    var phi_8086_: bool;
    var phi_8251_: bool;
    var phi_8257_: bool;
    var phi_8263_: bool;
    var phi_8279_: bool;
    var phi_8289_: bool;
    var phi_8299_: bool;
    var phi_8309_: bool;
    var phi_8824_: bool;
    var phi_9079_: bool;
    var phi_10196_: bool;
    var phi_10204_: bool;

    let _e837 = gl_GlobalInvocationID_1;
    let _e840 = unnamed.TILE;
    gid = (_e837.xy + _e840.xy);
    let _e845 = unnamed_6.B_X.outW;
    let _e848 = unnamed_6.B_X.outH;
    outSize_7 = vec2<f32>(_e845, _e848);
    let _e852 = unnamed_6.B_X.canvasW;
    let _e855 = unnamed_6.B_X.canvasH;
    let _e859 = unnamed_6.B_X.frOn;
    let _e861 = outSize_7;
    param_497 = _e861;
    param_498 = vec2<f32>(_e852, _e855);
    param_499 = (_e859 > 0.5f);
    let _e862 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_497), (&param_498), (&param_499));
    fg = _e862;
    let _e864 = fg.cv;
    cvSize = _e864;
    let _e866 = gid[0u];
    let _e869 = cvSize[0u];
    let _e870 = (f32(_e866) >= _e869);
    phi_8086_ = _e870;
    if !(_e870) {
        let _e873 = gid[1u];
        let _e876 = cvSize[1u];
        phi_8086_ = (f32(_e873) >= _e876);
    }
    let _e879 = phi_8086_;
    if _e879 {
        return;
    }
    let _e880 = textureDimensions(T_src, 0i);
    let _e885 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e880).x)), f32(bitcast<u32>(vec2<i32>(_e885).y)));
    let _e892 = gid[0u];
    let _e896 = cvSize[0u];
    let _e900 = cvSize[1u];
    let _e903 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e892) + 0.5f) - (0.5f * _e896)), (((0.5f * _e900) - f32(_e903)) - 0.5f));
    let _e909 = fg.on;
    if _e909 {
        let _e910 = dO_3;
        let _e912 = fg.cen;
        let _e915 = fg.sc;
        local_26 = ((_e910 - _e912) / vec2(_e915));
    } else {
        let _e918 = dO_3;
        local_26 = _e918;
    }
    let _e919 = local_26;
    dU = _e919;
    let _e921 = dU[0u];
    let _e923 = dU[1u];
    dP = vec2<f32>(_e921, -(_e923));
    let _e926 = dP;
    let _e929 = unnamed_6.B_X.offX;
    let _e932 = unnamed_6.B_X.offY;
    dd = (_e926 + vec2<f32>(_e929, _e932));
    let _e935 = size_3;
    let _e939 = unnamed_6.B_X.m0_;
    let _e941 = dd[0u];
    let _e945 = unnamed_6.B_X.m1_;
    let _e947 = dd[1u];
    let _e952 = unnamed_6.B_X.m2_;
    let _e954 = dd[0u];
    let _e958 = unnamed_6.B_X.m3_;
    let _e960 = dd[1u];
    sp_3 = ((_e935 * 0.5f) + vec2<f32>(((_e939 * _e941) + (_e945 * _e947)), ((_e952 * _e954) + (_e958 * _e960))));
    let _e965 = sp_3;
    let _e966 = size_3;
    uv_10 = (_e965 / _e966);
    let _e968 = dP;
    let _e969 = outSize_7;
    fuv_5 = ((_e968 / _e969) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e974 = fg.on;
    if _e974 {
        let _e977 = unnamed_6.B_X.ftw0_;
        let _e980 = unnamed_6.B_X.ftw1_;
        let _e983 = unnamed_6.B_X.ftw2_;
        let _e987 = unnamed_6.B_X.ftc0_;
        let _e990 = unnamed_6.B_X.ftc1_;
        let _e993 = unnamed_6.B_X.ftc2_;
        let _e995 = dO_3;
        param_500 = _e995;
        let _e996 = fg;
        param_501 = _e996;
        let _e997 = outSize_7;
        param_502 = _e997;
        param_503 = 1f;
        param_504 = vec4<f32>(_e977, _e980, _e983, 1f);
        param_505 = vec3<f32>(_e987, _e990, _e993);
        let _e998 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_500), (&param_501), (&param_502), (&param_503), (&param_504), (&param_505));
        frL = _e998;
        let _e1001 = unnamed_6.B_X.frEdge;
        if (_e1001 > 0.5f) {
            let _e1003 = frL;
            param_506 = _e1003;
            let _e1004 = dO_3;
            param_507 = _e1004;
            let _e1006 = fg.cv;
            param_508 = _e1006;
            param_509 = 1f;
            let _e1007 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_506), (&param_507), (&param_508), (&param_509));
            frL = _e1007;
        }
    }
    let _e1009 = fuv_5[0u];
    let _e1010 = (_e1009 >= 0f);
    phi_8251_ = _e1010;
    if _e1010 {
        let _e1012 = fuv_5[0u];
        phi_8251_ = (_e1012 <= 1f);
    }
    let _e1015 = phi_8251_;
    phi_8257_ = _e1015;
    if _e1015 {
        let _e1017 = fuv_5[1u];
        phi_8257_ = (_e1017 >= 0f);
    }
    let _e1020 = phi_8257_;
    phi_8263_ = _e1020;
    if _e1020 {
        let _e1022 = fuv_5[1u];
        phi_8263_ = (_e1022 <= 1f);
    }
    let _e1025 = phi_8263_;
    inCrop = _e1025;
    let _e1026 = size_3;
    ep = (vec2(1.5f) / _e1026);
    let _e1029 = inCrop;
    let _e1030 = !(_e1029);
    phi_8279_ = _e1030;
    if !(_e1030) {
        let _e1033 = uv_10[0u];
        let _e1035 = ep[0u];
        phi_8279_ = (_e1033 < -(_e1035));
    }
    let _e1039 = phi_8279_;
    phi_8289_ = _e1039;
    if !(_e1039) {
        let _e1042 = uv_10[1u];
        let _e1044 = ep[1u];
        phi_8289_ = (_e1042 < -(_e1044));
    }
    let _e1048 = phi_8289_;
    phi_8299_ = _e1048;
    if !(_e1048) {
        let _e1051 = uv_10[0u];
        let _e1053 = ep[0u];
        phi_8299_ = (_e1051 > (1f + _e1053));
    }
    let _e1057 = phi_8299_;
    phi_8309_ = _e1057;
    if !(_e1057) {
        let _e1060 = uv_10[1u];
        let _e1062 = ep[1u];
        phi_8309_ = (_e1060 > (1f + _e1062));
    }
    let _e1066 = phi_8309_;
    if _e1066 {
        let _e1068 = fg.on;
        if !(_e1068) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1072 = unnamed_6.B_X.hdr;
            if (_e1072 < 0.5f) {
                let _e1074 = gid;
                let _e1077 = unnamed.TILE;
                let _e1081 = bgc;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1074) - bitcast<vec2<i32>>(_e1077.xy)), _e1081);
            } else {
                let _e1082 = gid;
                let _e1085 = unnamed.TILE;
                let _e1091 = unnamed_6.B_X.r5_;
                if (_e1091 > 0.5f) {
                    let _e1093 = bgc;
                    param_510 = _e1093.xyz;
                    let _e1095 = srgb2p3_u0028_vf3_u003b((&param_510));
                    local_27 = _e1095;
                } else {
                    let _e1096 = bgc;
                    local_27 = _e1096.xyz;
                }
                let _e1098 = local_27;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1082) - bitcast<vec2<i32>>(_e1085.xy)), vec4<f32>(_e1098.x, _e1098.y, _e1098.z, 1f));
                let _e1103 = gid;
                let _e1106 = unnamed.TILE;
                let _e1110 = bgc;
                param_511 = _e1110.xyz;
                let _e1112 = s2l_u0028_vf3_u003b((&param_511));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1103) - bitcast<vec2<i32>>(_e1106.xy)), vec4<f32>(_e1112.x, _e1112.y, _e1112.z, 1f));
            }
            return;
        }
        let _e1117 = frL;
        fo_1 = clamp(_e1117.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1122 = unnamed_6.B_X.hdr;
        if (_e1122 < 0.5f) {
            let _e1124 = gid;
            let _e1127 = unnamed.TILE;
            let _e1131 = fo_1;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1124) - bitcast<vec2<i32>>(_e1127.xy)), vec4<f32>(_e1131.x, _e1131.y, _e1131.z, 1f));
            return;
        }
        let _e1136 = gid;
        let _e1139 = unnamed.TILE;
        let _e1145 = unnamed_6.B_X.r5_;
        if (_e1145 > 0.5f) {
            let _e1147 = fo_1;
            param_512 = _e1147;
            let _e1148 = srgb2p3_u0028_vf3_u003b((&param_512));
            local_28 = _e1148;
        } else {
            let _e1149 = fo_1;
            local_28 = _e1149;
        }
        let _e1150 = local_28;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e1136) - bitcast<vec2<i32>>(_e1139.xy)), vec4<f32>(_e1150.x, _e1150.y, _e1150.z, 1f));
        let _e1155 = gid;
        let _e1158 = unnamed.TILE;
        let _e1162 = fo_1;
        param_513 = _e1162;
        let _e1163 = s2l_u0028_vf3_u003b((&param_513));
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1155) - bitcast<vec2<i32>>(_e1158.xy)), vec4<f32>(_e1163.x, _e1163.y, _e1163.z, 1f));
        return;
    }
    let _e1169 = size_3[0u];
    let _e1171 = size_3[1u];
    maxdim = max(_e1169, _e1171);
    let _e1173 = uv_10;
    let _e1174 = textureSampleLevel(T_src, sLin, _e1173, 0f);
    param_514 = _e1174;
    let _e1175 = srcFix_u0028_vf4_u003b((&param_514));
    wide0_ = _e1175.xyz;
    let _e1177 = wide0_;
    base_1 = clamp(_e1177, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1181 = unnamed_6.B_X.r4_;
    if (_e1181 > 0.5f) {
        let _e1183 = wide0_;
        let _e1184 = base_1;
        let _e1188 = wide0_[0u];
        let _e1190 = wide0_[1u];
        let _e1192 = wide0_[2u];
        wide = (clamp((_e1183 - _e1184), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1188, min(_e1190, _e1192)))));
    }
    let _e1200 = unnamed_6.B_X.r3_;
    if (_e1200 > 0.5f) {
        let _e1202 = uv_10;
        let _e1203 = textureSampleLevel(T_personT, sLin, _e1202, 0f);
        local_29 = _e1203.x;
    } else {
        local_29 = 0f;
    }
    let _e1205 = local_29;
    pmV = _e1205;
    let _e1208 = unnamed_1.B_P[38i];
    if (_e1208 > 0f) {
        let _e1210 = fuv_5;
        dv_1 = (_e1210 - vec2(0.5f));
        let _e1215 = unnamed_1.B_P[38i];
        ak = (_e1215 * 0.012f);
        let _e1217 = base_1;
        ab_1 = _e1217;
        let _e1220 = unnamed_6.B_X.offX;
        let _e1223 = unnamed_6.B_X.offY;
        o_2 = vec2<f32>(_e1220, _e1223);
        let _e1225 = fuv_5;
        let _e1226 = dv_1;
        let _e1227 = ak;
        let _e1232 = outSize_7;
        let _e1234 = o_2;
        da = ((((_e1225 + (_e1226 * _e1227)) - vec2(0.5f)) * _e1232) + _e1234);
        let _e1236 = fuv_5;
        let _e1237 = dv_1;
        let _e1238 = ak;
        let _e1243 = outSize_7;
        let _e1245 = o_2;
        db = ((((_e1236 - (_e1237 * _e1238)) - vec2(0.5f)) * _e1243) + _e1245);
        let _e1247 = size_3;
        let _e1251 = unnamed_6.B_X.m0_;
        let _e1253 = da[0u];
        let _e1257 = unnamed_6.B_X.m1_;
        let _e1259 = da[1u];
        let _e1264 = unnamed_6.B_X.m2_;
        let _e1266 = da[0u];
        let _e1270 = unnamed_6.B_X.m3_;
        let _e1272 = da[1u];
        let _e1277 = size_3;
        ua = (((_e1247 * 0.5f) + vec2<f32>(((_e1251 * _e1253) + (_e1257 * _e1259)), ((_e1264 * _e1266) + (_e1270 * _e1272)))) / _e1277);
        let _e1279 = size_3;
        let _e1283 = unnamed_6.B_X.m0_;
        let _e1285 = db[0u];
        let _e1289 = unnamed_6.B_X.m1_;
        let _e1291 = db[1u];
        let _e1296 = unnamed_6.B_X.m2_;
        let _e1298 = db[0u];
        let _e1302 = unnamed_6.B_X.m3_;
        let _e1304 = db[1u];
        let _e1309 = size_3;
        ub = (((_e1279 * 0.5f) + vec2<f32>(((_e1283 * _e1285) + (_e1289 * _e1291)), ((_e1296 * _e1298) + (_e1302 * _e1304)))) / _e1309);
        let _e1311 = ua;
        let _e1312 = textureSampleLevel(T_src, sLin, _e1311, 0f);
        param_515 = _e1312;
        let _e1313 = srcFix_u0028_vf4_u003b((&param_515));
        ab_1[0u] = clamp(_e1313.x, 0f, 1f);
        let _e1317 = ub;
        let _e1318 = textureSampleLevel(T_src, sLin, _e1317, 0f);
        param_516 = _e1318;
        let _e1319 = srcFix_u0028_vf4_u003b((&param_516));
        ab_1[2u] = clamp(_e1319.z, 0f, 1f);
        let _e1323 = base_1;
        let _e1324 = ab_1;
        let _e1327 = unnamed_1.B_P[39i];
        base_1 = mix(_e1323, _e1324, vec3(_e1327));
    }
    let _e1332 = unnamed_6.B_X.m0_;
    let _e1335 = unnamed_6.B_X.m1_;
    let _e1338 = unnamed_6.B_X.m2_;
    let _e1341 = unnamed_6.B_X.m3_;
    let _e1343 = base_1;
    param_517 = _e1343;
    let _e1344 = uv_10;
    param_518 = _e1344;
    let _e1345 = fuv_5;
    param_519 = _e1345;
    let _e1346 = outSize_7;
    param_520 = _e1346;
    let _e1347 = size_3;
    param_521 = _e1347;
    param_522 = vec4<f32>(_e1332, _e1335, _e1338, _e1341);
    let _e1348 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_517), (&param_518), (&param_519), (&param_520), (&param_521), (&param_522));
    base_1 = _e1348;
    let _e1349 = base_1;
    org = _e1349;
    let _e1350 = base_1;
    c_22 = _e1350;
    let _e1353 = unnamed_1.B_P[6i];
    if (_e1353 > 0f) {
        let _e1356 = outSize_7[0u];
        let _e1358 = outSize_7[1u];
        let _e1362 = unnamed_6.B_X.grainScale;
        let _e1368 = unnamed_6.B_X.grainScale;
        let _e1369 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1356, _e1358) * _e1362) / 1600f))) / (_e1369 * _e1368));
        let _e1373 = uv_10;
        let _e1375 = t_3[0u];
        let _e1378 = textureSampleLevel(T_src, sLin, (_e1373 + vec2<f32>(_e1375, 0f)), 0f);
        param_523 = _e1378;
        let _e1379 = srcFix_u0028_vf4_u003b((&param_523));
        let _e1382 = uv_10;
        let _e1384 = t_3[0u];
        let _e1387 = textureSampleLevel(T_src, sLin, (_e1382 - vec2<f32>(_e1384, 0f)), 0f);
        param_524 = _e1387;
        let _e1388 = srcFix_u0028_vf4_u003b((&param_524));
        let _e1392 = uv_10;
        let _e1394 = t_3[1u];
        let _e1397 = textureSampleLevel(T_src, sLin, (_e1392 + vec2<f32>(0f, _e1394)), 0f);
        param_525 = _e1397;
        let _e1398 = srcFix_u0028_vf4_u003b((&param_525));
        let _e1402 = uv_10;
        let _e1404 = t_3[1u];
        let _e1407 = textureSampleLevel(T_src, sLin, (_e1402 - vec2<f32>(0f, _e1404)), 0f);
        param_526 = _e1407;
        let _e1408 = srcFix_u0028_vf4_u003b((&param_526));
        bl_1 = ((((clamp(_e1379.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1388.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1398.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1408.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1413 = c_22;
        let _e1414 = bl_1;
        let _e1418 = unnamed_1.B_P[6i];
        let _e1421 = c_22;
        c_22 = (_e1421 + (((_e1413 - _e1414) * _e1418) * 2f));
    }
    let _e1425 = unnamed_1.B_P[7i];
    if (abs(_e1425) > 0.001f) {
        let _e1428 = maxdim;
        lod_10 = clamp(log2((_e1428 / 120f)), 2f, 9f);
        let _e1432 = uv_10;
        let _e1433 = lod_10;
        let _e1436 = unnamed_6.B_X.blurScale;
        let _e1439 = textureSampleLevel(T_blurT, sLin, _e1432, max((_e1433 - _e1436), 0f));
        bl_2 = clamp(_e1439.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1442 = c_22;
        lb = dot(_e1442, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1444 = bl_2;
        lbl = dot(_e1444, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1446 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1446, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1454 = lb;
        let _e1455 = lbl;
        let _e1459 = unnamed_1.B_P[7i];
        let _e1462 = mm;
        let _e1464 = c_22;
        c_22 = (_e1464 + vec3(((((_e1454 - _e1455) * _e1459) * 1.6f) * _e1462)));
    }
    let _e1469 = unnamed_6.B_X.r0_;
    if (_e1469 > 0.5f) {
        let _e1471 = c_22;
        param_527 = _e1471;
        let _e1472 = uv_10;
        param_528 = _e1472;
        let _e1473 = fuv_5;
        param_529 = _e1473;
        let _e1474 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_527), (&param_528), (&param_529));
        c_22 = _e1474;
    }
    let _e1477 = unnamed_1.B_P[20i];
    let _e1478 = (_e1477 > 0f);
    phi_8824_ = _e1478;
    if !(_e1478) {
        let _e1482 = unnamed_1.B_P[26i];
        phi_8824_ = (_e1482 > 0f);
    }
    let _e1485 = phi_8824_;
    if _e1485 {
        let _e1486 = maxdim;
        texLong = _e1486;
        let _e1489 = unnamed_1.B_P[20i];
        if (_e1489 > 0f) {
            let _e1491 = c_22;
            c0_ = _e1491;
            let _e1492 = texLong;
            let _e1495 = unnamed_1.B_P[21i];
            let _e1501 = uv_10;
            param_530 = _e1501;
            param_531 = clamp(log2((_e1492 * (0.012f + (0.05f * _e1495)))), 2f, 9f);
            let _e1502 = size_3;
            param_532 = _e1502;
            let _e1505 = unnamed_6.B_X.blurScale;
            param_533 = _e1505;
            let _e1506 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_530), (&param_531), (&param_532), (&param_533));
            bl_3 = _e1506;
            let _e1507 = bl_3;
            let _e1508 = bl_3;
            gc_2 = (_e1507 * smoothstep(0.2f, 0.85f, dot(_e1508, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1512 = c_22;
            let _e1515 = gc_2;
            let _e1518 = unnamed_1.B_P[20i];
            c_22 = (vec3(1f) - ((vec3(1f) - _e1512) * (vec3(1f) - clamp(((_e1515 * _e1518) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1527 = c_22;
            let _e1528 = bl_3;
            let _e1531 = unnamed_1.B_P[20i];
            c_22 = mix(_e1527, _e1528, vec3((_e1531 * 0.18f)));
            let _e1535 = c0_;
            let _e1536 = c_22;
            let _e1539 = unnamed_1.B_P[22i];
            c_22 = mix(_e1535, _e1536, vec3(_e1539));
        }
        let _e1544 = unnamed_1.B_P[26i];
        if (_e1544 > 0f) {
            let _e1546 = texLong;
            let _e1549 = unnamed_1.B_P[27i];
            let _e1555 = uv_10;
            param_534 = _e1555;
            param_535 = clamp(log2((_e1546 * (0.012f + (0.036f * _e1549)))), 2f, 9f);
            let _e1556 = size_3;
            param_536 = _e1556;
            let _e1559 = unnamed_6.B_X.blurScale;
            param_537 = _e1559;
            let _e1560 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_534), (&param_535), (&param_536), (&param_537));
            hb_1 = _e1560;
            let _e1561 = hb_1;
            let _e1567 = unnamed_1.B_P[26i];
            let _e1571 = unnamed_1.B_P[28i];
            let _e1574 = c_22;
            c_22 = (_e1574 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1561, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1567) * _e1571) * 0.6f));
        }
    }
    let _e1578 = unnamed_1.B_P[23i];
    if (_e1578 > 0f) {
        let _e1580 = c_22;
        d0_ = _e1580;
        let _e1581 = maxdim;
        let _e1584 = unnamed_1.B_P[24i];
        let _e1590 = uv_10;
        param_538 = _e1590;
        param_539 = clamp(log2((_e1581 * (0.01f + (0.075f * _e1584)))), 2f, 9f);
        let _e1591 = size_3;
        param_540 = _e1591;
        let _e1594 = unnamed_6.B_X.blurScale;
        param_541 = _e1594;
        let _e1595 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_538), (&param_539), (&param_540), (&param_541));
        bd = _e1595;
        let _e1596 = bd;
        lbd = dot(_e1596, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1598 = lbd;
        let _e1600 = bd;
        let _e1603 = unnamed_1.B_P[23i];
        let _e1610 = unnamed_1.B_P[23i];
        bs = (mix(vec3(_e1598), _e1600, vec3((1f + (0.3f * _e1603)))) * (1f + (0.45f * _e1610)));
        let _e1614 = c_22;
        let _e1617 = bs;
        let _e1620 = unnamed_1.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1614) * (vec3(1f) - clamp((_e1617 * (0.85f * _e1620)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1629 = c_22;
        let _e1630 = bd;
        let _e1633 = unnamed_1.B_P[23i];
        soft = mix(_e1629, _e1630, vec3((0.62f * _e1633)));
        let _e1637 = scr;
        let _e1638 = soft;
        c_22 = mix(_e1637, _e1638, vec3(0.45f));
        let _e1641 = c_22;
        let _e1642 = c_22;
        let _e1647 = unnamed_1.B_P[23i];
        c_22 = mix(_e1641, vec3(dot(_e1642, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1647)));
        let _e1651 = d0_;
        let _e1652 = c_22;
        let _e1655 = unnamed_1.B_P[25i];
        c_22 = mix(_e1651, _e1652, vec3(_e1655));
    }
    let _e1661 = unnamed_2.B_LY[0i][0u];
    if (_e1661 > 0.5f) {
        let _e1663 = c_22;
        param_542 = _e1663;
        let _e1664 = fuv_5;
        param_543 = _e1664;
        param_544 = 0i;
        let _e1665 = outSize_7;
        param_545 = _e1665;
        let _e1668 = unnamed_6.B_X.dustLod;
        param_546 = _e1668;
        let _e1669 = pmV;
        param_547 = _e1669;
        let _e1670 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_542), (&param_543), (&param_544), (&param_545), (&param_546), (&param_547));
        cl0_ = _e1670;
        let _e1671 = cl0_;
        let _e1672 = c_22;
        let _e1674 = org;
        org = (_e1674 + (_e1671 - _e1672));
        let _e1676 = cl0_;
        c_22 = _e1676;
    }
    lunaH = 0f;
    let _e1679 = unnamed_6.B_X.mnR;
    if (_e1679 > 0f) {
        let _e1681 = sp_3;
        let _e1684 = unnamed_6.B_X.mnX;
        let _e1687 = unnamed_6.B_X.mnY;
        let _e1689 = size_3;
        let _e1695 = unnamed_6.B_X.mnR;
        let _e1696 = maxdim;
        d_2 = (length((_e1681 - (vec2<f32>(_e1684, _e1687) * _e1689))) / (_e1695 * _e1696));
        let _e1699 = wide0_;
        y0_ = dot(clamp(_e1699, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1702 = d_2;
        let _e1705 = unnamed_6.B_X.mnHalo;
        let _e1708 = (_e1702 < (1.35f + (1.6f * _e1705)));
        phi_9079_ = _e1708;
        if _e1708 {
            let _e1709 = y0_;
            let _e1712 = unnamed_6.B_X.mnRing;
            phi_9079_ = (_e1709 > _e1712);
        }
        let _e1715 = phi_9079_;
        if _e1715 {
            let _e1718 = unnamed_6.B_X.mnLow;
            let _e1721 = unnamed_6.B_X.mnRing;
            gap = max((_e1718 - _e1721), 0.001f);
            let _e1726 = unnamed_6.B_X.mnT;
            let _e1729 = unnamed_6.B_X.mnLow;
            let _e1732 = unnamed_6.B_X.mnMid;
            let _e1736 = unnamed_6.B_X.mnK;
            let _e1741 = unnamed_6.B_X.mnRing;
            let _e1742 = gap;
            low = max((_e1726 * pow((_e1729 / _e1732), _e1736)), (_e1741 + (0.08f * _e1742)));
            let _e1746 = y0_;
            let _e1749 = unnamed_6.B_X.mnLow;
            if (_e1746 > _e1749) {
                let _e1753 = unnamed_6.B_X.mnT;
                let _e1754 = y0_;
                let _e1757 = unnamed_6.B_X.mnMid;
                let _e1761 = unnamed_6.B_X.mnK;
                let _e1764 = low;
                local_30 = max((_e1753 * pow((_e1754 / _e1757), _e1761)), _e1764);
            } else {
                let _e1768 = unnamed_6.B_X.mnRing;
                let _e1769 = y0_;
                let _e1772 = unnamed_6.B_X.mnRing;
                let _e1774 = low;
                let _e1777 = unnamed_6.B_X.mnRing;
                let _e1780 = gap;
                local_30 = (_e1768 + (((_e1769 - _e1772) * (_e1774 - _e1777)) / _e1780));
            }
            let _e1783 = local_30;
            y1_ = _e1783;
            let _e1786 = unnamed_6.B_X.mnHalo;
            let _e1789 = d_2;
            let _e1794 = unnamed_1.B_P[50i];
            let _e1801 = unnamed_1.B_P[23i];
            let _e1804 = unnamed_1.B_P[25i];
            w_4 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e1786)), _e1789)) * (1f - clamp((_e1794 * 8f), 0f, 1f))) * (1f - clamp((_e1801 * _e1804), 0f, 1f)));
            let _e1809 = y1_;
            let _e1810 = y0_;
            let _e1813 = w_4;
            let _e1816 = c_22;
            c_22 = (_e1816 * (1f + (((_e1809 / _e1810) - 1f) * _e1813)));
            let _e1818 = wide0_;
            b0_ = clamp(_e1818, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1822 = unnamed_6.B_X.mnRing;
            let _e1825 = unnamed_6.B_X.mnSkyR;
            let _e1828 = unnamed_6.B_X.mnSkyR;
            let _e1833 = unnamed_6.B_X.mnSkyB;
            let _e1839 = unnamed_6.B_X.mnSkyB;
            S_3 = (vec3<f32>(_e1825, (((1f - (0.2126f * _e1828)) - (0.0722f * _e1833)) / 0.7152f), _e1839) * _e1822);
            let _e1842 = y0_;
            let _e1845 = unnamed_6.B_X.mnRing;
            let _e1847 = gap;
            t_4 = ((_e1842 - _e1845) / _e1847);
            let _e1851 = unnamed_6.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1851 > 0f));
            let _e1854 = S_3;
            let _e1855 = b0_;
            let _e1856 = S_3;
            let _e1858 = y1_;
            let _e1861 = unnamed_6.B_X.mnRing;
            let _e1863 = y0_;
            let _e1866 = unnamed_6.B_X.mnRing;
            let _e1871 = b0_;
            let _e1872 = y1_;
            let _e1873 = y0_;
            let _e1877 = w_4;
            let _e1878 = t_4;
            let _e1881 = y0_;
            let _e1884 = unnamed_6.B_X.mnLow;
            let _e1888 = unnamed_6.B_X.mnMid;
            let _e1891 = unnamed_6.B_X.mnLow;
            let _e1893 = gap;
            let _e1900 = edge;
            let _e1902 = edge;
            let _e1903 = d_2;
            let _e1907 = c_22;
            c_22 = (_e1907 + (((_e1854 + ((_e1855 - _e1856) * ((_e1858 - _e1861) / (_e1863 - _e1866)))) - (_e1871 * (_e1872 / _e1873))) * (((_e1877 * smoothstep(0f, 0.3f, _e1878)) * (1f - smoothstep(0f, 1f, ((_e1881 - _e1884) / max((_e1888 - _e1891), (0.35f * _e1893)))))) * smoothstep((_e1900 - 0.11f), _e1902, _e1903))));
            let _e1909 = w_4;
            let _e1912 = unnamed_6.B_X.mnDim;
            let _e1914 = t_4;
            lunaH = ((_e1909 * _e1912) * min(_e1914, 1f));
        }
    }
    let _e1919 = unnamed_6.B_X.lutAmt;
    withLut = (_e1919 > 0f);
    let _e1923 = unnamed_1.B_P[17i];
    let _e1926 = unnamed_1.B_P[19i];
    let _e1930 = unnamed_1.B_P[29i];
    let _e1934 = unnamed_1.B_P[34i];
    let _e1939 = unnamed_1.B_P[26i];
    let _e1943 = unnamed_1.B_P[28i];
    let _e1948 = unnamed_1.B_P[20i];
    let _e1952 = unnamed_1.B_P[22i];
    let _e1957 = unnamed_1.B_P[23i];
    let _e1961 = unnamed_1.B_P[25i];
    riskX = (((((_e1923 * _e1926) + ((0.5f * _e1930) * _e1934)) + ((0.4f * _e1939) * _e1943)) + ((0.3f * _e1948) * _e1952)) + ((0.25f * _e1957) * _e1961));
    let _e1964 = c_22;
    param_548 = _e1964;
    let _e1965 = toLin22_u0028_vf3_u003b((&param_548));
    lin_1 = _e1965;
    let _e1968 = unnamed_1.B_P[0i];
    let _e1970 = lin_1;
    lin_1 = (_e1970 * exp2(_e1968));
    let _e1974 = unnamed_1.B_P[8i];
    let _e1978 = lin_1[0u];
    lin_1[0u] = (_e1978 * (1f + (_e1974 * 0.3f)));
    let _e1983 = unnamed_1.B_P[8i];
    let _e1987 = lin_1[2u];
    lin_1[2u] = (_e1987 * (1f - (_e1983 * 0.3f)));
    let _e1992 = unnamed_1.B_P[9i];
    let _e1996 = lin_1[1u];
    lin_1[1u] = (_e1996 * (1f - (_e1992 * 0.15f)));
    let _e2001 = unnamed_1.B_P[9i];
    let _e2005 = lin_1[0u];
    lin_1[0u] = (_e2005 * (1f + (_e2001 * 0.05f)));
    let _e2010 = unnamed_1.B_P[9i];
    let _e2014 = lin_1[2u];
    lin_1[2u] = (_e2014 * (1f + (_e2010 * 0.05f)));
    let _e2019 = unnamed_6.B_X.r1_;
    if (_e2019 > 0.5f) {
        let _e2021 = uv_10;
        let _e2022 = textureSampleLevel(T_maskT, sLin, _e2021, 0f);
        mk = _e2022;
        let _e2025 = unnamed_6.B_X.r1_;
        if (_e2025 > 1.5f) {
            let _e2027 = org;
            vv_1 = (_e2027 * 0.5f);
            let _e2029 = vv_1;
            let _e2031 = mk[2u];
            vv_1 = mix(_e2029, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e2031 * 0.75f), 0f, 0.75f)));
            let _e2036 = vv_1;
            let _e2038 = mk[0u];
            vv_1 = mix(_e2036, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e2038 * 0.9f), 0f, 0.9f)));
            let _e2043 = vv_1;
            let _e2045 = mk[1u];
            vv_1 = mix(_e2043, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e2045 * 0.9f), 0f, 0.9f)));
            let _e2052 = unnamed_6.B_X.hdr;
            if (_e2052 < 0.5f) {
                let _e2054 = gid;
                let _e2057 = unnamed.TILE;
                let _e2061 = vv_1;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2054) - bitcast<vec2<i32>>(_e2057.xy)), vec4<f32>(_e2061.x, _e2061.y, _e2061.z, 1f));
            } else {
                let _e2066 = gid;
                let _e2069 = unnamed.TILE;
                let _e2073 = vv_1;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e2066) - bitcast<vec2<i32>>(_e2069.xy)), vec4<f32>(_e2073.x, _e2073.y, _e2073.z, 1f));
                let _e2078 = gid;
                let _e2081 = unnamed.TILE;
                let _e2085 = vv_1;
                param_549 = _e2085;
                let _e2086 = s2l_u0028_vf3_u003b((&param_549));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e2078) - bitcast<vec2<i32>>(_e2081.xy)), vec4<f32>(_e2086.x, _e2086.y, _e2086.z, 1f));
            }
            return;
        }
        let _e2092 = mk[1u];
        let _e2095 = lin_1;
        lin_1 = (_e2095 * exp2((-2.2f * _e2092)));
        let _e2097 = lin_1;
        lc2_ = clamp(_e2097, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2099 = lc2_;
        let _e2103 = mk[0u];
        let _e2110 = lc2_;
        let _e2112 = lin_1;
        lin_1 = (_e2112 + ((vec3(1f) - pow((vec3(1f) - _e2099), vec3((1f + (1.9f * _e2103))))) - _e2110));
    }
    let _e2114 = withLut;
    if !(_e2114) {
        let _e2118 = unnamed_1.B_P[17i];
        if (_e2118 > 0f) {
            let _e2120 = lin_1;
            param_550 = _e2120;
            let _e2121 = fuv_5;
            param_551 = _e2121;
            let _e2122 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_550), (&param_551));
            lin_1 = _e2122;
        }
        let _e2125 = unnamed_1.B_P[29i];
        if (_e2125 > 0f) {
            let _e2127 = fuv_5;
            param_552 = _e2127;
            let _e2128 = outSize_7;
            param_553 = _e2128;
            let _e2129 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_552), (&param_553));
            let _e2132 = unnamed_1.B_P[34i];
            let _e2134 = lin_1;
            lin_1 = (_e2134 + (_e2129 * _e2132));
        }
    }
    let _e2138 = unnamed_1.B_P[0i];
    let _e2141 = withLut;
    let _e2142 = riskX;
    risk = clamp(((0.35f * max(_e2138, 0f)) + select(_e2142, 0f, _e2141)), 0f, 1f);
    let _e2146 = risk;
    if (_e2146 > 0f) {
        let _e2148 = risk;
        let _e2151 = lin_1;
        param_554 = _e2151;
        param_555 = (1f - (0.45f * _e2148));
        let _e2152 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_554), (&param_555));
        lin_1 = _e2152;
    }
    let _e2153 = lin_1;
    param_556 = _e2153;
    let _e2154 = toSrgb22_u0028_vf3_u003b((&param_556));
    c_22 = _e2154;
    let _e2157 = unnamed_1.B_P[4i];
    wp = (1f - (_e2157 * 0.2f));
    let _e2162 = unnamed_1.B_P[5i];
    bp = (-(_e2162) * 0.1f);
    let _e2165 = c_22;
    let _e2166 = bp;
    let _e2169 = wp;
    let _e2170 = bp;
    c_22 = ((_e2165 - vec3(_e2166)) / vec3((_e2169 - _e2170)));
    let _e2174 = c_22;
    l_9 = dot(_e2174, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2176 = l_9;
    sm_1 = pow(clamp((1f - _e2176), 0f, 1f), 2f);
    let _e2180 = l_9;
    hm = pow(clamp(_e2180, 0f, 1f), 2f);
    let _e2185 = unnamed_1.B_P[3i];
    let _e2187 = sm_1;
    let _e2189 = c_22;
    c_22 = (_e2189 + vec3(((_e2185 * 0.3f) * _e2187)));
    let _e2194 = unnamed_1.B_P[2i];
    let _e2196 = hm;
    let _e2198 = c_22;
    c_22 = (_e2198 + vec3(((_e2194 * 0.3f) * _e2196)));
    let _e2201 = c_22;
    c_22 = max(_e2201, vec3<f32>(0f, 0f, 0f));
    let _e2205 = unnamed_6.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2205, 0.25f, 0.7f), 0.6f);
    let _e2208 = c_22;
    cc_2 = clamp(_e2208, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2210 = cc_2;
    let _e2212 = pv;
    let _e2215 = cc_2;
    let _e2216 = pv;
    let _e2220 = pv;
    let _e2226 = pv;
    let _e2228 = cc_2;
    param_557 = _e2228;
    param_558 = vec3(_e2226);
    let _e2229 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_557), (&param_558));
    param_559 = vec3<f32>(0f, 0f, 0f);
    param_560 = vec3<f32>(1f, 1f, 1f);
    param_561 = _e2229;
    let _e2230 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_559), (&param_560), (&param_561));
    tt_5 = mix(((_e2210 * 0.5f) / vec3(_e2212)), (vec3(0.5f) + (((_e2215 - vec3(_e2216)) * 0.5f) / vec3((1f - _e2220)))), _e2230);
    let _e2232 = tt_5;
    let _e2233 = tt_5;
    let _e2235 = tt_5;
    ss = ((_e2232 * _e2233) * (vec3(3f) - (_e2235 * 2f)));
    let _e2240 = ss;
    let _e2242 = pv;
    let _e2244 = pv;
    let _e2245 = ss;
    let _e2249 = pv;
    let _e2254 = ss;
    param_562 = _e2254;
    param_563 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2255 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_562), (&param_563));
    param_564 = vec3<f32>(0f, 0f, 0f);
    param_565 = vec3<f32>(1f, 1f, 1f);
    param_566 = _e2255;
    let _e2256 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_564), (&param_565), (&param_566));
    sc_4 = mix(((_e2240 * 2f) * _e2242), (vec3(_e2244) + (((_e2245 - vec3(0.5f)) * 2f) * (1f - _e2249))), _e2256);
    let _e2258 = c_22;
    let _e2259 = sc_4;
    let _e2262 = unnamed_1.B_P[1i];
    c_22 = mix(_e2258, _e2259, vec3(clamp(_e2262, 0f, 1f)));
    let _e2268 = unnamed_1.B_P[1i];
    if (_e2268 < 0f) {
        let _e2270 = c_22;
        let _e2271 = pv;
        let _e2275 = pv;
        let _e2276 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2270 - vec3(_e2271))) / vec3(max(_e2275, (1f - _e2276)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2284 = c_22;
        let _e2285 = pv;
        let _e2289 = unnamed_1.B_P[1i];
        let _e2292 = w_5;
        c_22 = mix(_e2284, vec3(_e2285), (_e2292 * (-(_e2289) * 0.5f)));
    }
    let _e2297 = unnamed_1.B_P[15i];
    if (_e2297 > 0f) {
        let _e2301 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e2301, 0.7f)));
        let _e2305 = c_22;
        let _e2306 = kn;
        over = max((_e2305 - vec3(_e2306)), vec3<f32>(0f, 0f, 0f));
        let _e2310 = c_22;
        let _e2311 = over;
        let _e2313 = kn;
        let _e2315 = over;
        let _e2316 = kn;
        c_22 = ((_e2310 - _e2311) + (tanh((_e2315 / vec3((1f - _e2316)))) * (1f - _e2313)));
    }
    let _e2323 = withLut;
    if !(_e2323) {
        let _e2327 = unnamed_1.B_P[14i];
        if (_e2327 > 0f) {
            let _e2329 = c_22;
            param_567 = _e2329;
            let _e2332 = unnamed_6.B_X.imgBlack;
            param_568 = _e2332;
            let _e2333 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_567), (&param_568));
            c_22 = _e2333;
        }
    }
    let _e2334 = c_22;
    g0_ = dot(_e2334, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2337 = c_22[0u];
    let _e2339 = c_22[1u];
    let _e2341 = c_22[2u];
    let _e2345 = c_22[0u];
    let _e2347 = c_22[1u];
    let _e2349 = c_22[2u];
    satM = (max(_e2337, max(_e2339, _e2341)) - min(_e2345, min(_e2347, _e2349)));
    let _e2355 = unnamed_1.B_P[10i];
    let _e2359 = unnamed_1.B_P[11i];
    let _e2360 = satM;
    k_11 = ((1f + _e2355) * (1f + (_e2359 * (1f - clamp((_e2360 * 1.5f), 0f, 1f)))));
    let _e2367 = k_11;
    dk_2 = (_e2367 - 1f);
    let _e2369 = dk_2;
    if (_e2369 > 0f) {
        let _e2371 = g0_;
        let _e2375 = g0_;
        let _e2380 = dk_2;
        dk_2 = (_e2380 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2371))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2375)))));
    }
    let _e2382 = dk_2;
    k_11 = (1f + _e2382);
    let _e2384 = g0_;
    let _e2386 = c_22;
    let _e2387 = k_11;
    c_22 = max(mix(vec3(_e2384), _e2386, vec3(_e2387)), vec3<f32>(0f, 0f, 0f));
    let _e2391 = withLut;
    if !(_e2391) {
        let _e2395 = unnamed_1.B_P[17i];
        if (_e2395 > 0f) {
            let _e2397 = c_22;
            param_569 = _e2397;
            let _e2398 = flashBurn_u0028_vf3_u003b((&param_569));
            c_22 = _e2398;
        }
    }
    let _e2401 = unnamed_6.B_X.r2_;
    if (_e2401 > 0.5f) {
        let _e2403 = uv_10;
        let _e2404 = textureSampleLevel(T_maskT, sLin, _e2403, 0f);
        local_31 = _e2404.z;
    } else {
        local_31 = 0f;
    }
    let _e2406 = c_22;
    param_570 = _e2406;
    let _e2407 = uv_10;
    param_571 = _e2407;
    let _e2410 = unnamed_6.B_X.skinGain;
    param_572 = _e2410;
    let _e2411 = size_3;
    param_573 = _e2411;
    let _e2414 = unnamed_6.B_X.blurScale;
    param_574 = _e2414;
    let _e2417 = unnamed_6.B_X.r2_;
    param_575 = _e2417;
    let _e2418 = local_31;
    param_576 = _e2418;
    let _e2419 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_570), (&param_571), (&param_572), (&param_573), (&param_574), (&param_575), (&param_576));
    c_22 = _e2419;
    let _e2422 = unnamed_6.B_X.hslAny;
    if (_e2422 > 0.5f) {
        let _e2424 = c_22;
        param_577 = clamp(_e2424, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2426 = rgb2hsv_u0028_vf3_u003b((&param_577));
        hsv = _e2426;
        let _e2428 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2428);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2431 = hsv[0u];
        param_578 = _e2431;
        param_579 = 0f;
        let _e2434 = unnamed_1.B_P[90i];
        param_580 = _e2434;
        let _e2437 = unnamed_1.B_P[98i];
        param_581 = _e2437;
        let _e2440 = unnamed_1.B_P[106i];
        param_582 = _e2440;
        let _e2441 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_578), (&param_579), (&param_580), (&param_581), (&param_582));
        let _e2442 = d_3;
        d_3 = (_e2442 + _e2441);
        let _e2445 = hsv[0u];
        param_583 = _e2445;
        param_584 = 30f;
        let _e2448 = unnamed_1.B_P[91i];
        param_585 = _e2448;
        let _e2451 = unnamed_1.B_P[99i];
        param_586 = _e2451;
        let _e2454 = unnamed_1.B_P[107i];
        param_587 = _e2454;
        let _e2455 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_583), (&param_584), (&param_585), (&param_586), (&param_587));
        let _e2456 = d_3;
        d_3 = (_e2456 + _e2455);
        let _e2459 = hsv[0u];
        param_588 = _e2459;
        param_589 = 60f;
        let _e2462 = unnamed_1.B_P[92i];
        param_590 = _e2462;
        let _e2465 = unnamed_1.B_P[100i];
        param_591 = _e2465;
        let _e2468 = unnamed_1.B_P[108i];
        param_592 = _e2468;
        let _e2469 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_588), (&param_589), (&param_590), (&param_591), (&param_592));
        let _e2470 = d_3;
        d_3 = (_e2470 + _e2469);
        let _e2473 = hsv[0u];
        param_593 = _e2473;
        param_594 = 120f;
        let _e2476 = unnamed_1.B_P[93i];
        param_595 = _e2476;
        let _e2479 = unnamed_1.B_P[101i];
        param_596 = _e2479;
        let _e2482 = unnamed_1.B_P[109i];
        param_597 = _e2482;
        let _e2483 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_593), (&param_594), (&param_595), (&param_596), (&param_597));
        let _e2484 = d_3;
        d_3 = (_e2484 + _e2483);
        let _e2487 = hsv[0u];
        param_598 = _e2487;
        param_599 = 180f;
        let _e2490 = unnamed_1.B_P[94i];
        param_600 = _e2490;
        let _e2493 = unnamed_1.B_P[102i];
        param_601 = _e2493;
        let _e2496 = unnamed_1.B_P[110i];
        param_602 = _e2496;
        let _e2497 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_598), (&param_599), (&param_600), (&param_601), (&param_602));
        let _e2498 = d_3;
        d_3 = (_e2498 + _e2497);
        let _e2501 = hsv[0u];
        param_603 = _e2501;
        param_604 = 240f;
        let _e2504 = unnamed_1.B_P[95i];
        param_605 = _e2504;
        let _e2507 = unnamed_1.B_P[103i];
        param_606 = _e2507;
        let _e2510 = unnamed_1.B_P[111i];
        param_607 = _e2510;
        let _e2511 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_603), (&param_604), (&param_605), (&param_606), (&param_607));
        let _e2512 = d_3;
        d_3 = (_e2512 + _e2511);
        let _e2515 = hsv[0u];
        param_608 = _e2515;
        param_609 = 280f;
        let _e2518 = unnamed_1.B_P[96i];
        param_610 = _e2518;
        let _e2521 = unnamed_1.B_P[104i];
        param_611 = _e2521;
        let _e2524 = unnamed_1.B_P[112i];
        param_612 = _e2524;
        let _e2525 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_608), (&param_609), (&param_610), (&param_611), (&param_612));
        let _e2526 = d_3;
        d_3 = (_e2526 + _e2525);
        let _e2529 = hsv[0u];
        param_613 = _e2529;
        param_614 = 320f;
        let _e2532 = unnamed_1.B_P[97i];
        param_615 = _e2532;
        let _e2535 = unnamed_1.B_P[105i];
        param_616 = _e2535;
        let _e2538 = unnamed_1.B_P[113i];
        param_617 = _e2538;
        let _e2539 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_613), (&param_614), (&param_615), (&param_616), (&param_617));
        let _e2540 = d_3;
        d_3 = (_e2540 + _e2539);
        let _e2543 = hsv[0u];
        let _e2545 = d_3[0u];
        let _e2546 = sw_2;
        hsv[0u] = fract((_e2543 + (((_e2545 * _e2546) * 30f) / 360f)));
        let _e2554 = hsv[1u];
        let _e2556 = d_3[1u];
        let _e2557 = sw_2;
        hsv[1u] = clamp((_e2554 * (1f + (_e2556 * _e2557))), 0f, 1f);
        let _e2564 = hsv[2u];
        let _e2566 = d_3[2u];
        let _e2567 = sw_2;
        hsv[2u] = clamp((_e2564 * (1f + ((_e2566 * _e2567) * 0.5f))), 0f, 1f);
        let _e2574 = hsv;
        param_618 = _e2574;
        let _e2575 = hsv2rgb_u0028_vf3_u003b((&param_618));
        c_22 = _e2575;
    }
    let _e2576 = withLut;
    if _e2576 {
        let _e2577 = c_22;
        q_8 = ((clamp(_e2577, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2582 = q_8;
        let _e2583 = textureSampleLevel(T_lut, sLin, _e2582, 0f);
        lc_1 = _e2583.xyz;
        let _e2585 = c_22;
        let _e2586 = lc_1;
        let _e2587 = c_22;
        let _e2591 = unnamed_6.B_X.lutAmt;
        o_3 = (_e2585 + ((_e2586 - _e2587) * _e2591));
        let _e2596 = unnamed_6.B_X.lutAmt;
        if (_e2596 > 1f) {
            let _e2598 = o_3;
            yo = dot(_e2598, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2600 = c_22;
            let _e2601 = c_22;
            cc_3 = (_e2600 - vec3(dot(_e2601, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2605 = o_3;
            let _e2606 = yo;
            co = (_e2605 - vec3(_e2606));
            let _e2609 = cc_3;
            n_2 = length(_e2609);
            let _e2611 = n_2;
            if (_e2611 > 0.00001f) {
                let _e2613 = cc_3;
                let _e2614 = n_2;
                u_1 = (_e2613 / vec3(_e2614));
                let _e2617 = lc_1;
                let _e2618 = lc_1;
                let _e2622 = u_1;
                pf = min(dot((_e2617 - vec3(dot(_e2618, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2622), 0f);
                let _e2625 = co;
                let _e2626 = u_1;
                po = dot(_e2625, _e2626);
                let _e2628 = po;
                let _e2629 = pf;
                if (_e2628 < _e2629) {
                    let _e2631 = pf;
                    let _e2632 = po;
                    let _e2634 = u_1;
                    let _e2636 = co;
                    co = (_e2636 + (_e2634 * (_e2631 - _e2632)));
                }
            }
            let _e2638 = yo;
            let _e2639 = co;
            o_3 = (vec3(_e2638) + _e2639);
        }
        let _e2642 = o_3;
        c_22 = clamp(_e2642, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2644 = riskX;
        if (_e2644 > 0f) {
            let _e2646 = c_22;
            param_619 = _e2646;
            let _e2647 = toLin22_u0028_vf3_u003b((&param_619));
            l2_ = _e2647;
            let _e2650 = unnamed_1.B_P[17i];
            if (_e2650 > 0f) {
                let _e2652 = l2_;
                param_620 = _e2652;
                let _e2653 = fuv_5;
                param_621 = _e2653;
                let _e2654 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_620), (&param_621));
                l2_ = _e2654;
            }
            let _e2657 = unnamed_1.B_P[29i];
            if (_e2657 > 0f) {
                let _e2659 = fuv_5;
                param_622 = _e2659;
                let _e2660 = outSize_7;
                param_623 = _e2660;
                let _e2661 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_622), (&param_623));
                let _e2664 = unnamed_1.B_P[34i];
                let _e2666 = l2_;
                l2_ = (_e2666 + (_e2661 * _e2664));
            }
            let _e2668 = riskX;
            let _e2672 = l2_;
            param_624 = _e2672;
            param_625 = (1f - (0.45f * min(_e2668, 1f)));
            let _e2673 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_624), (&param_625));
            param_626 = _e2673;
            let _e2674 = toSrgb22_u0028_vf3_u003b((&param_626));
            c_22 = _e2674;
        }
        let _e2677 = unnamed_1.B_P[14i];
        if (_e2677 > 0f) {
            let _e2679 = c_22;
            param_627 = _e2679;
            let _e2682 = unnamed_6.B_X.imgBlack;
            param_628 = _e2682;
            let _e2683 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_627), (&param_628));
            c_22 = _e2683;
        }
        let _e2686 = unnamed_1.B_P[17i];
        if (_e2686 > 0f) {
            let _e2688 = c_22;
            param_629 = _e2688;
            let _e2689 = flashBurn_u0028_vf3_u003b((&param_629));
            c_22 = _e2689;
        }
    }
    let _e2692 = unnamed_1.B_P[75i];
    let _e2693 = (_e2692 > 0f);
    phi_10196_ = _e2693;
    if !(_e2693) {
        let _e2697 = unnamed_1.B_P[77i];
        phi_10196_ = (_e2697 > 0f);
    }
    let _e2700 = phi_10196_;
    phi_10204_ = _e2700;
    if !(_e2700) {
        let _e2704 = unnamed_1.B_P[79i];
        phi_10204_ = (_e2704 > 0f);
    }
    let _e2707 = phi_10204_;
    if _e2707 {
        let _e2708 = c_22;
        c_22 = max(_e2708, vec3<f32>(0f, 0f, 0f));
        let _e2710 = c_22;
        lq = dot(clamp(_e2710, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2713 = lq;
        shM = pow(clamp((1f - _e2713), 0f, 1f), 1.4f);
        let _e2717 = lq;
        hiM = pow(clamp(_e2717, 0f, 1f), 1.4f);
        let _e2720 = lq;
        mdM = (1f - abs(((2f * _e2720) - 1f)));
        let _e2725 = mdM;
        let _e2726 = mdM;
        let _e2728 = mdM;
        mdM = ((_e2725 * _e2726) * (3f - (2f * _e2728)));
        let _e2734 = unnamed_1.B_P[74i];
        param_630 = (_e2734 / 360f);
        let _e2736 = hue2rgb_u0028_f1_u003b((&param_630));
        sc3_ = _e2736;
        let _e2739 = unnamed_1.B_P[76i];
        param_631 = (_e2739 / 360f);
        let _e2741 = hue2rgb_u0028_f1_u003b((&param_631));
        hc3_ = _e2741;
        let _e2744 = unnamed_1.B_P[78i];
        param_632 = (_e2744 / 360f);
        let _e2746 = hue2rgb_u0028_f1_u003b((&param_632));
        mc3_ = _e2746;
        let _e2747 = c_22;
        let _e2748 = sc3_;
        let _e2753 = unnamed_1.B_P[75i];
        let _e2755 = shM;
        let _e2762 = hc3_;
        let _e2767 = unnamed_1.B_P[77i];
        let _e2769 = hiM;
        let _e2776 = mc3_;
        let _e2781 = unnamed_1.B_P[79i];
        let _e2783 = mdM;
        ct = (((_e2747 * (vec3(1f) + ((_e2748 - vec3(1f)) * min(((_e2753 * 0.9f) * _e2755), 1f)))) * (vec3(1f) + ((_e2762 - vec3(1f)) * min(((_e2767 * 0.4f) * _e2769), 1f)))) * (vec3(1f) + ((_e2776 - vec3(1f)) * min(((_e2781 * 0.7f) * _e2783), 1f))));
        let _e2790 = ct;
        let _e2791 = c_22;
        let _e2793 = ct;
        c_22 = (_e2790 * min((dot(_e2791, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2793, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2801 = unnamed_6.B_X.capOn;
    if (_e2801 > 0.5f) {
        let _e2803 = org;
        lo_1 = dot(_e2803, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2805 = c_22;
        lc_2 = dot(_e2805, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2807 = c_22;
        let _e2808 = lc_2;
        cn3_ = (_e2807 - vec3(_e2808));
        let _e2811 = org;
        let _e2812 = lo_1;
        co_1 = length((_e2811 - vec3(_e2812)));
        let _e2816 = cn3_;
        cn = length(_e2816);
        let _e2818 = cn;
        if (_e2818 > 0.0001f) {
            let _e2820 = lc_2;
            lq_1 = clamp(_e2820, 0f, 1f);
            let _e2822 = lq_1;
            let _e2825 = lq_1;
            let _e2831 = unnamed_6.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2822)) * clamp((_e2825 / 0.4f), 0.2f, 1f)) * _e2831);
            let _e2833 = co_1;
            let _e2836 = unnamed_6.B_X.capY;
            let _e2838 = budget;
            allow = ((_e2833 * _e2836) + _e2838);
            let _e2840 = cn;
            let _e2841 = allow;
            xq = (_e2840 / _e2841);
            let _e2843 = xq;
            if (_e2843 < 0.7f) {
                let _e2845 = xq;
                local_32 = _e2845;
            } else {
                let _e2846 = xq;
                local_32 = (0.7f + (0.3f * tanh(((_e2846 - 0.7f) / 0.3f))));
            }
            let _e2852 = local_32;
            yq = _e2852;
            let _e2853 = lc_2;
            let _e2854 = cn3_;
            let _e2855 = yq;
            let _e2856 = allow;
            let _e2858 = cn;
            c_22 = (vec3(_e2853) + (_e2854 * ((_e2855 * _e2856) / _e2858)));
        }
    }
    let _e2865 = unnamed_6.B_X.curveOn;
    if (_e2865 > 0.5f) {
        let _e2867 = c_22;
        q_9 = clamp(_e2867, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2870 = q_9[0u];
        param_633 = _e2870;
        let _e2871 = tbl_u0028_f1_u003b((&param_633));
        param_634 = 256i;
        let _e2873 = q_9[1u];
        param_635 = _e2873;
        let _e2874 = tbl_1_u0028_i1_u003b_f1_u003b((&param_634), (&param_635));
        param_636 = 512i;
        let _e2876 = q_9[2u];
        param_637 = _e2876;
        let _e2877 = tbl_1_u0028_i1_u003b_f1_u003b((&param_636), (&param_637));
        c_22 = vec3<f32>(_e2871, _e2874, _e2877);
    }
    let _e2879 = fuv_5;
    r_7 = (length((_e2879 - vec2(0.5f))) * 1.4142f);
    let _e2886 = unnamed_1.B_P[16i];
    let _e2888 = r_7;
    let _e2892 = c_22;
    c_22 = (_e2892 * (1f + ((_e2886 * 0.8f) * smoothstep(0.25f, 1f, _e2888))));
    let _e2896 = unnamed_1.B_P[35i];
    if (_e2896 > 0f) {
        let _e2899 = fuv_5[0u];
        let _e2901 = fuv_5[1u];
        let _e2904 = outSize_7;
        let _e2907 = outSize_7[0u];
        let _e2909 = outSize_7[1u];
        dq = ((vec2<f32>(_e2899, (1f - _e2901)) * _e2904) / vec2(max(_e2907, _e2909)));
        let _e2913 = dq;
        let _e2916 = unnamed_6.B_X.dustLod;
        let _e2917 = textureSampleLevel(T_dustT, sDust, _e2913, _e2916);
        D_2 = _e2917;
        let _e2920 = unnamed_1.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2920);
        let _e2924 = unnamed_1.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2924);
        let _e2927 = D_2[0u];
        let _e2928 = w1_3;
        let _e2931 = D_2[1u];
        let _e2932 = w2_1;
        lt_1 = clamp(((_e2927 * _e2928) + (_e2931 * _e2932)), 0f, 1f);
        let _e2937 = D_2[2u];
        let _e2938 = w1_3;
        let _e2941 = D_2[3u];
        let _e2942 = w2_1;
        dkk = clamp(((_e2937 * _e2938) + (_e2941 * _e2942)), 0f, 1f);
        let _e2946 = c_22;
        let _e2947 = lt_1;
        let _e2950 = unnamed_1.B_P[35i];
        let _e2956 = unnamed_1.B_P[36i];
        c_22 = mix(_e2946, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2947 * (0.3f + (0.55f * _e2950))) * _e2956)));
        let _e2960 = dkk;
        let _e2963 = unnamed_1.B_P[35i];
        let _e2969 = unnamed_1.B_P[36i];
        let _e2972 = c_22;
        c_22 = (_e2972 * (1f - ((_e2960 * (0.3f + (0.45f * _e2963))) * _e2969)));
    }
    let _e2977 = unnamed_2.B_LY[0i][0u];
    if (_e2977 > 0.5f) {
        let _e2979 = c_22;
        param_638 = _e2979;
        let _e2980 = fuv_5;
        param_639 = _e2980;
        param_640 = 1i;
        let _e2981 = outSize_7;
        param_641 = _e2981;
        let _e2984 = unnamed_6.B_X.dustLod;
        param_642 = _e2984;
        let _e2985 = pmV;
        param_643 = _e2985;
        let _e2986 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_638), (&param_639), (&param_640), (&param_641), (&param_642), (&param_643));
        c_22 = _e2986;
    }
    let _e2989 = unnamed_6.B_X.r4_;
    if (_e2989 > 0.5f) {
        let _e2991 = org;
        let _e2992 = org;
        co_2 = (_e2991 - vec3(dot(_e2992, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2996 = c_22;
        cf_1 = clamp(_e2996, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2998 = cf_1;
        let _e3000 = cf_1;
        cf_1 = (_e3000 - vec3(dot(_e2998, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3003 = cf_1;
        let _e3004 = co_2;
        let _e3006 = co_2;
        let _e3007 = co_2;
        keep = clamp((dot(_e3003, _e3004) / max(dot(_e3006, _e3007), 0.0001f)), 0f, 1f);
        let _e3012 = keep;
        let _e3015 = unnamed_6.B_X.r0_;
        let _e3021 = unnamed_1.B_P[23i];
        let _e3024 = unnamed_1.B_P[25i];
        let _e3029 = wide;
        wide = (_e3029 * ((_e3012 * select(1f, 0f, (_e3015 > 0.5f))) * (1f - clamp((_e3021 * _e3024), 0f, 1f))));
    }
    let _e3033 = unnamed_1.B_P[40i];
    if (_e3033 > 0f) {
        let _e3035 = c_22;
        cg = clamp(_e3035, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3037 = cg;
        lum_1 = dot(_e3037, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3039 = dU;
        let _e3040 = outSize_7;
        let _e3045 = unnamed_6.B_X.grainScale;
        posFull = ((_e3039 + (_e3040 * 0.5f)) * _e3045);
        let _e3047 = posFull;
        param_644 = (_e3047 / vec2(1024f));
        let _e3052 = unnamed_6.B_X.grainLod;
        param_645 = _e3052;
        let _e3053 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_644), (&param_645));
        gt = _e3053;
        let _e3055 = gt[0u];
        g3_ = vec3(_e3055);
        let _e3059 = unnamed_1.B_P[43i];
        if (_e3059 > 0f) {
            let _e3063 = unnamed_1.B_P[43i];
            let _e3067 = gt[0u];
            let _e3072 = unnamed_1.B_P[43i];
            let _e3074 = gt;
            g3_ = ((vec3(_e3067) * sqrt((1f - _e3063))) + (_e3074.yzw * sqrt(_e3072)));
        }
        let _e3078 = lum_1;
        param_646 = _e3078;
        let _e3079 = grainCurve_u0028_f1_u003b((&param_646));
        let _e3082 = cg[0u];
        param_647 = _e3082;
        let _e3083 = grainCurve_u0028_f1_u003b((&param_647));
        let _e3085 = cg[1u];
        param_648 = _e3085;
        let _e3086 = grainCurve_u0028_f1_u003b((&param_648));
        let _e3088 = cg[2u];
        param_649 = _e3088;
        let _e3089 = grainCurve_u0028_f1_u003b((&param_649));
        curve = mix(vec3(_e3079), vec3<f32>(_e3083, _e3086, _e3089), vec3(0.85f));
        let _e3095 = unnamed_6.B_X.refLong;
        ampL = clamp(pow((_e3095 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e3099 = g3_;
        let _e3100 = curve;
        let _e3104 = unnamed_1.B_P[40i];
        let _e3106 = ampL;
        let _e3110 = unnamed_6.B_X.grainGain;
        let _e3112 = lum_1;
        param_650 = _e3112;
        let _e3115 = unnamed_1.B_P[47i];
        param_651 = _e3115;
        let _e3118 = unnamed_1.B_P[48i];
        param_652 = _e3118;
        let _e3121 = unnamed_1.B_P[49i];
        param_653 = _e3121;
        let _e3122 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_650), (&param_651), (&param_652), (&param_653));
        let _e3125 = c_22;
        c_22 = (_e3125 + ((_e3099 * _e3100) * ((((_e3104 * 0.117f) * _e3106) * _e3110) * _e3122)));
    }
    let _e3129 = unnamed_1.B_P[71i];
    if (_e3129 > 0f) {
        let _e3131 = c_22;
        cg_1 = clamp(_e3131, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3133 = cg_1;
        lum_2 = dot(_e3133, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3135 = dU;
        let _e3136 = outSize_7;
        let _e3141 = unnamed_6.B_X.grainScale;
        posFull_1 = ((_e3135 + (_e3136 * 0.5f)) * _e3141);
        let _e3143 = posFull_1;
        param_654 = (_e3143 / vec2(1024f));
        let _e3148 = unnamed_6.B_X.dzGrainLod;
        param_655 = _e3148;
        let _e3149 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_654), (&param_655));
        gt_1 = _e3149;
        let _e3152 = unnamed_1.B_P[73i];
        if (_e3152 < 0.5f) {
            local_33 = 2f;
        } else {
            let _e3156 = unnamed_1.B_P[73i];
            local_33 = floor((_e3156 + 0.5f));
        }
        let _e3159 = local_33;
        gmode = _e3159;
        let _e3160 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3160 > 3.5f));
        let _e3163 = gmode;
        if (_e3163 < 1.5f) {
            local_34 = 0.8f;
        } else {
            let _e3165 = gmode;
            let _e3167 = gmode;
            local_34 = select(1f, 1.6f, ((_e3165 > 2.5f) && (_e3167 < 3.5f)));
        }
        let _e3171 = local_34;
        amul = _e3171;
        let _e3172 = colAmt;
        let _e3176 = gt_1[0u];
        let _e3179 = colAmt;
        let _e3181 = gt_1;
        g3_1 = ((vec3(_e3176) * sqrt((1f - _e3172))) + (_e3181.yzw * sqrt(_e3179)));
        let _e3185 = lum_2;
        let _e3189 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3185))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3189))));
        let _e3194 = g3_1;
        let _e3197 = unnamed_1.B_P[71i];
        let _e3199 = amul;
        let _e3203 = unnamed_6.B_X.dzGrainGain;
        let _e3205 = tw_3;
        let _e3208 = c_22;
        c_22 = (_e3208 + (_e3194 * ((((_e3197 * 0.085f) * _e3199) * _e3203) * _e3205)));
    }
    let _e3210 = c_22;
    res = clamp(_e3210, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3212 = frL;
    frC = clamp(_e3212.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3217 = unnamed_6.B_X.hdr;
    if (_e3217 < 0.5f) {
        let _e3219 = wide;
        let _e3220 = res;
        res = (_e3220 + _e3219);
        let _e3223 = fg.on;
        if _e3223 {
            let _e3224 = res;
            let _e3225 = frC;
            let _e3227 = frL[3u];
            res = mix(_e3224, _e3225, vec3(_e3227));
        }
        let _e3230 = gid;
        let _e3233 = unnamed.TILE;
        let _e3237 = res;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3230) - bitcast<vec2<i32>>(_e3233.xy)), vec4<f32>(_e3237.x, _e3237.y, _e3237.z, 1f));
    }
    let _e3244 = unnamed_6.B_X.hdr;
    if (_e3244 > 0.5f) {
        let _e3247 = res[0u];
        param_656 = _e3247;
        let _e3248 = pcurve_u0028_f1_u003b((&param_656));
        param_657 = 21i;
        let _e3250 = res[1u];
        param_658 = _e3250;
        let _e3251 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_657), (&param_658));
        param_659 = 42i;
        let _e3253 = res[2u];
        param_660 = _e3253;
        let _e3254 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_659), (&param_660));
        pcf = vec3<f32>(_e3248, _e3251, _e3254);
        let _e3257 = res[0u];
        param_661 = _e3257;
        let _e3258 = pcurve_2_u0028_f1_u003b((&param_661));
        let _e3260 = res[1u];
        param_662 = _e3260;
        let _e3261 = pcurve_2_u0028_f1_u003b((&param_662));
        let _e3263 = res[2u];
        param_663 = _e3263;
        let _e3264 = pcurve_2_u0028_f1_u003b((&param_663));
        pcn = vec3<f32>(_e3258, _e3261, _e3264);
        let _e3266 = pcn;
        let _e3267 = pcf;
        let _e3270 = unnamed_6.B_X.lutAmt;
        pc = mix(_e3266, _e3267, vec3(clamp(_e3270, 0f, 1f)));
        let _e3274 = res;
        let _e3277 = unnamed_6.B_X.bodyK;
        let _e3278 = pc;
        let _e3279 = res;
        b_6 = (_e3274 + ((_e3278 - _e3279) * _e3277));
        let _e3283 = res;
        param_664 = _e3283;
        let _e3284 = s2l_u0028_vf3_u003b((&param_664));
        y_6 = dot(_e3284, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3286 = y_6;
        param_665 = _e3286;
        let _e3287 = l2s1_u0028_f1_u003b((&param_665));
        e_10 = _e3287;
        let _e3288 = e_10;
        let _e3291 = unnamed_6.B_X.bodyK;
        let _e3292 = e_10;
        param_666 = _e3292;
        let _e3293 = tcv_u0028_f1_u003b((&param_666));
        let _e3294 = e_10;
        e2_1 = (_e3288 + (_e3291 * (_e3293 - _e3294)));
        let _e3300 = unnamed_6.B_X.bodyK;
        let _e3304 = unnamed_6.B_X.hdrAmt;
        let _e3306 = y_6;
        let _e3311 = unnamed_6.B_X.bodyK;
        let _e3313 = e2_1;
        param_667 = _e3313;
        let _e3314 = gsh_u0028_f1_u003b((&param_667));
        gn = ((((1f - _e3300) * _e3304) * smoothstep(0.3f, 1f, _e3306)) + ((_e3311 * 1.3f) * _e3314));
        let _e3318 = wide0_[0u];
        let _e3320 = wide0_[1u];
        let _e3322 = wide0_[2u];
        lit_1 = smoothstep(0.955f, 0.995f, max(_e3318, max(_e3320, _e3322)));
        let _e3326 = gn;
        let _e3328 = gn;
        let _e3331 = lit_1;
        let _e3336 = unnamed_6.B_X.r6_;
        let _e3339 = lunaH;
        gn = (((min(_e3326, 0.5f) + (max((_e3328 - 0.5f), 0f) * _e3331)) * (1f - _e3336)) * (1f - _e3339));
        let _e3342 = b_6;
        let _e3344 = wide;
        b_6 = (clamp(_e3342, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + _e3344);
        let _e3346 = b_6;
        param_668 = _e3346;
        let _e3347 = s2lx_u0028_vf3_u003b((&param_668));
        let _e3348 = gn;
        hdr = (_e3347 * exp2(_e3348));
        let _e3352 = fg.on;
        if _e3352 {
            let _e3353 = b_6;
            let _e3354 = frC;
            let _e3356 = frL[3u];
            b_6 = mix(_e3353, _e3354, vec3(_e3356));
            let _e3359 = hdr;
            let _e3360 = frC;
            param_669 = _e3360;
            let _e3361 = s2l_u0028_vf3_u003b((&param_669));
            let _e3363 = frL[3u];
            hdr = mix(_e3359, _e3361, vec3(_e3363));
        }
        let _e3368 = unnamed_6.B_X.r5_;
        if (_e3368 > 0.5f) {
            let _e3370 = b_6;
            param_670 = _e3370;
            let _e3371 = srgb2p3_u0028_vf3_u003b((&param_670));
            b_6 = _e3371;
        }
        let _e3372 = gid;
        let _e3375 = unnamed.TILE;
        let _e3379 = b_6;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e3372) - bitcast<vec2<i32>>(_e3375.xy)), vec4<f32>(_e3379.x, _e3379.y, _e3379.z, 1f));
        let _e3384 = gid;
        let _e3387 = unnamed.TILE;
        let _e3391 = hdr;
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e3384) - bitcast<vec2<i32>>(_e3387.xy)), vec4<f32>(_e3391.x, _e3391.y, _e3391.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
