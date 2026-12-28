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
    let _e503 = (*a);
    let _e504 = (*b);
    let _e505 = (*c);
    return select(_e503, _e504, _e505);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e502 = (*a_1);
    let _e503 = (*b_1);
    return (_e502 <= _e503);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e508 = (*c_1);
    lo = (_e508 / vec3(12.92f));
    let _e511 = (*c_1);
    hi = pow(((max(_e511, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e518 = (*c_1);
    param = _e518;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e519 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e520 = hi;
    param_2 = _e520;
    let _e521 = lo;
    param_3 = _e521;
    param_4 = _e519;
    let _e522 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e522;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e502 = (*c_2);
    let _e504 = (*c_2);
    param_5 = abs(_e504);
    let _e506 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e502) * _e506);
}

fn gsh_u0028_f1_u003b(e: ptr<function, f32>) -> f32 {
    var i: i32;

    i = 1i;
    loop {
        let _e502 = i;
        if (_e502 < 12i) {
            let _e504 = (*e);
            let _e505 = i;
            let _e508 = unnamed_5.GX[_e505];
            if (_e504 <= _e508) {
                let _e510 = i;
                let _e514 = unnamed_5.GY[(_e510 - 1i)];
                let _e515 = i;
                let _e518 = unnamed_5.GY[_e515];
                let _e519 = i;
                let _e523 = unnamed_5.GY[(_e519 - 1i)];
                let _e525 = (*e);
                let _e526 = i;
                let _e530 = unnamed_5.GX[(_e526 - 1i)];
                let _e533 = i;
                let _e536 = unnamed_5.GX[_e533];
                let _e537 = i;
                let _e541 = unnamed_5.GX[(_e537 - 1i)];
                return (_e514 + (((_e518 - _e523) * (_e525 - _e530)) / (_e536 - _e541)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e545 = i;
            i = (_e545 + 1i);
        }
    }
    let _e549 = unnamed_5.GY[11i];
    return _e549;
}

fn tcv_u0028_f1_u003b(e_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i_1: i32;

    let _e503 = (*e_1);
    x = (_e503 * 255f);
    i_1 = 1i;
    loop {
        let _e505 = i_1;
        if (_e505 < 21i) {
            let _e507 = x;
            let _e508 = i_1;
            let _e511 = unnamed_5.TX[_e508];
            if (_e507 <= _e511) {
                let _e513 = i_1;
                let _e517 = unnamed_5.TY[(_e513 - 1i)];
                let _e518 = i_1;
                let _e521 = unnamed_5.TY[_e518];
                let _e522 = i_1;
                let _e526 = unnamed_5.TY[(_e522 - 1i)];
                let _e528 = x;
                let _e529 = i_1;
                let _e533 = unnamed_5.TX[(_e529 - 1i)];
                let _e536 = i_1;
                let _e539 = unnamed_5.TX[_e536];
                let _e540 = i_1;
                let _e544 = unnamed_5.TX[(_e540 - 1i)];
                return ((_e517 + (((_e521 - _e526) * (_e528 - _e533)) / (_e539 - _e544))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e549 = i_1;
            i_1 = (_e549 + 1i);
        }
    }
    let _e553 = unnamed_5.TY[20i];
    return (_e553 / 255f);
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e502 = (*v);
    if (_e502 <= 0.0031308f) {
        let _e504 = (*v);
        local = (_e504 * 12.92f);
    } else {
        let _e506 = (*v);
        local = ((1.055f * pow(_e506, 0.41666666f)) - 0.055f);
    }
    let _e510 = local;
    return _e510;
}

fn pcurve_2_u0028_f1_u003b(e_2: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_2: i32;

    let _e503 = (*e_2);
    x_1 = (_e503 * 255f);
    i_2 = 1i;
    loop {
        let _e505 = i_2;
        if (_e505 < 21i) {
            let _e507 = x_1;
            let _e508 = i_2;
            let _e511 = unnamed_5.TX[_e508];
            if (_e507 <= _e511) {
                let _e513 = i_2;
                let _e517 = unnamed_5.PCN[(_e513 - 1i)];
                let _e518 = i_2;
                let _e521 = unnamed_5.PCN[_e518];
                let _e522 = i_2;
                let _e526 = unnamed_5.PCN[(_e522 - 1i)];
                let _e528 = x_1;
                let _e529 = i_2;
                let _e533 = unnamed_5.TX[(_e529 - 1i)];
                let _e536 = i_2;
                let _e539 = unnamed_5.TX[_e536];
                let _e540 = i_2;
                let _e544 = unnamed_5.TX[(_e540 - 1i)];
                return ((_e517 + (((_e521 - _e526) * (_e528 - _e533)) / (_e539 - _e544))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e549 = i_2;
            i_2 = (_e549 + 1i);
        }
    }
    let _e553 = unnamed_5.PCN[20i];
    return (_e553 / 255f);
}

fn pcurve_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, e_3: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_3: i32;

    let _e504 = (*e_3);
    x_2 = (_e504 * 255f);
    i_3 = 1i;
    loop {
        let _e506 = i_3;
        if (_e506 < 21i) {
            let _e508 = x_2;
            let _e509 = i_3;
            let _e512 = unnamed_5.TX[_e509];
            if (_e508 <= _e512) {
                let _e514 = (*_ix_T);
                let _e515 = i_3;
                let _e520 = unnamed_6.B_HB[(_e514 + (_e515 - 1i))];
                let _e521 = (*_ix_T);
                let _e522 = i_3;
                let _e526 = unnamed_6.B_HB[(_e521 + _e522)];
                let _e527 = (*_ix_T);
                let _e528 = i_3;
                let _e533 = unnamed_6.B_HB[(_e527 + (_e528 - 1i))];
                let _e535 = x_2;
                let _e536 = i_3;
                let _e540 = unnamed_5.TX[(_e536 - 1i)];
                let _e543 = i_3;
                let _e546 = unnamed_5.TX[_e543];
                let _e547 = i_3;
                let _e551 = unnamed_5.TX[(_e547 - 1i)];
                return ((_e520 + (((_e526 - _e533) * (_e535 - _e540)) / (_e546 - _e551))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e556 = i_3;
            i_3 = (_e556 + 1i);
        }
    }
    let _e558 = (*_ix_T);
    let _e562 = unnamed_6.B_HB[(_e558 + 20i)];
    return (_e562 / 255f);
}

fn pcurve_u0028_f1_u003b(e_4: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var i_4: i32;

    let _e503 = (*e_4);
    x_3 = (_e503 * 255f);
    i_4 = 1i;
    loop {
        let _e505 = i_4;
        if (_e505 < 21i) {
            let _e507 = x_3;
            let _e508 = i_4;
            let _e511 = unnamed_5.TX[_e508];
            if (_e507 <= _e511) {
                let _e513 = i_4;
                let _e517 = unnamed_6.B_HB[(_e513 - 1i)];
                let _e518 = i_4;
                let _e521 = unnamed_6.B_HB[_e518];
                let _e522 = i_4;
                let _e526 = unnamed_6.B_HB[(_e522 - 1i)];
                let _e528 = x_3;
                let _e529 = i_4;
                let _e533 = unnamed_5.TX[(_e529 - 1i)];
                let _e536 = i_4;
                let _e539 = unnamed_5.TX[_e536];
                let _e540 = i_4;
                let _e544 = unnamed_5.TX[(_e540 - 1i)];
                return ((_e517 + (((_e521 - _e526) * (_e528 - _e533)) / (_e539 - _e544))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e549 = i_4;
            i_4 = (_e549 + 1i);
        }
    }
    let _e553 = unnamed_6.B_HB[20i];
    return (_e553 / 255f);
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_3: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e503 = (*a_2);
    let _e504 = (*b_2);
    let _e505 = (*c_3);
    return select(_e503, _e504, _e505);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e502 = (*a_3);
    let _e503 = (*b_3);
    return (_e502 >= _e503);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<bool>;

    let _e510 = (*uv);
    let _e511 = (*cell);
    f = (_e510 - _e511);
    let _e513 = (*cell);
    let _e515 = (*cell);
    let _e517 = (*cell);
    let _e519 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e513, vec2<f32>(127.1f, 311.7f)), dot(_e515, vec2<f32>(269.5f, 183.3f)), dot(_e517, vec2<f32>(419.2f, 371.9f)), dot(_e519, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e525 = f;
    let _e526 = f;
    let _e529 = h;
    param_6 = _e529.xy;
    param_7 = vec2<f32>(0.5f, 0.5f);
    let _e531 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_6), (&param_7));
    param_8 = vec2<f32>(0f, 0f);
    param_9 = vec2<f32>(1f, 1f);
    param_10 = _e531;
    let _e532 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_8), (&param_9), (&param_10));
    let _e534 = h;
    f = (mix(_e525, (vec2(1f) - _e526), _e532) + _e534.zw);
    let _e537 = f;
    let _e538 = (*lod);
    let _e539 = textureSampleLevel(T_dzGrainT, sGrain, _e537, _e538);
    return _e539;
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

    let _e527 = (*uv_1);
    cell_1 = floor(_e527);
    let _e529 = (*uv_1);
    let _e530 = cell_1;
    f_1 = (_e529 - _e530);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e533 = f_1[0u];
    if (_e533 < 0.07f) {
        nb[0u] = -1f;
        let _e537 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e537 / 0.07f)));
    } else {
        let _e543 = f_1[0u];
        if (_e543 > 0.93f) {
            nb[0u] = 1f;
            let _e547 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e547) / 0.07f)));
        }
    }
    let _e554 = f_1[1u];
    if (_e554 < 0.07f) {
        nb[1u] = -1f;
        let _e558 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e558 / 0.07f)));
    } else {
        let _e564 = f_1[1u];
        if (_e564 > 0.93f) {
            nb[1u] = 1f;
            let _e568 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e568) / 0.07f)));
        }
    }
    let _e574 = w1_;
    let _e575 = w1_;
    let _e577 = w1_;
    w1_ = ((_e574 * _e575) * (vec2(3f) - (_e577 * 2f)));
    let _e583 = w1_[0u];
    let _e585 = w1_[1u];
    if ((_e583 + _e585) == 0f) {
        let _e588 = (*uv_1);
        param_11 = _e588;
        let _e589 = cell_1;
        param_12 = _e589;
        let _e590 = (*lod_1);
        param_13 = _e590;
        let _e591 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        return _e591;
    }
    let _e592 = w1_;
    w0_ = (vec2(1f) - _e592);
    let _e596 = w0_[0u];
    let _e598 = w0_[1u];
    wa = (_e596 * _e598);
    let _e601 = w1_[0u];
    let _e603 = w0_[1u];
    wb = (_e601 * _e603);
    let _e606 = w0_[0u];
    let _e608 = w1_[1u];
    wc = (_e606 * _e608);
    let _e611 = w1_[0u];
    let _e613 = w1_[1u];
    wd = (_e611 * _e613);
    let _e615 = wa;
    let _e616 = (*uv_1);
    param_14 = _e616;
    let _e617 = cell_1;
    param_15 = _e617;
    let _e618 = (*lod_1);
    param_16 = _e618;
    let _e619 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    r = (_e619 * _e615);
    let _e621 = wb;
    if (_e621 > 0f) {
        let _e623 = wb;
        let _e624 = cell_1;
        let _e626 = nb[0u];
        let _e629 = (*uv_1);
        param_17 = _e629;
        param_18 = (_e624 + vec2<f32>(_e626, 0f));
        let _e630 = (*lod_1);
        param_19 = _e630;
        let _e631 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e633 = r;
        r = (_e633 + (_e631 * _e623));
    }
    let _e635 = wc;
    if (_e635 > 0f) {
        let _e637 = wc;
        let _e638 = cell_1;
        let _e640 = nb[1u];
        let _e643 = (*uv_1);
        param_20 = _e643;
        param_21 = (_e638 + vec2<f32>(0f, _e640));
        let _e644 = (*lod_1);
        param_22 = _e644;
        let _e645 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
        let _e647 = r;
        r = (_e647 + (_e645 * _e637));
    }
    let _e649 = wd;
    if (_e649 > 0f) {
        let _e651 = wd;
        let _e652 = cell_1;
        let _e653 = nb;
        let _e655 = (*uv_1);
        param_23 = _e655;
        param_24 = (_e652 + _e653);
        let _e656 = (*lod_1);
        param_25 = _e656;
        let _e657 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
        let _e659 = r;
        r = (_e659 + (_e657 * _e651));
    }
    let _e661 = r;
    let _e662 = wa;
    let _e663 = wa;
    let _e665 = wb;
    let _e666 = wb;
    let _e669 = wc;
    let _e670 = wc;
    let _e673 = wd;
    let _e674 = wd;
    return (_e661 * inverseSqrt(((((_e662 * _e663) + (_e665 * _e666)) + (_e669 * _e670)) + (_e673 * _e674))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e507 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e507));
    let _e510 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e510);
    let _e512 = ws;
    let _e514 = wh;
    wm = max(((1f - _e512) - _e514), 0f);
    let _e517 = (*gs);
    let _e518 = ws;
    let _e520 = (*gm);
    let _e521 = wm;
    let _e524 = (*gh);
    let _e525 = wh;
    return (((_e517 * _e518) + (_e520 * _e521)) + (_e524 * _e525));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_4: f32;
    var i_5: i32;

    let _e503 = (*l_1);
    x_4 = (clamp(_e503, 0f, 1f) * 32f);
    let _e506 = x_4;
    i_5 = i32(min(floor(_e506), 31f));
    let _e510 = i_5;
    let _e513 = unnamed_5.GN[_e510];
    let _e514 = i_5;
    let _e518 = unnamed_5.GN[(_e514 + 1i)];
    let _e519 = x_4;
    let _e520 = i_5;
    return mix(_e513, _e518, (_e519 - f32(_e520)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<bool>;

    let _e510 = (*uv_2);
    let _e511 = (*cell_2);
    f_2 = (_e510 - _e511);
    let _e513 = (*cell_2);
    let _e515 = (*cell_2);
    let _e517 = (*cell_2);
    let _e519 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e513, vec2<f32>(127.1f, 311.7f)), dot(_e515, vec2<f32>(269.5f, 183.3f)), dot(_e517, vec2<f32>(419.2f, 371.9f)), dot(_e519, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e525 = f_2;
    let _e526 = f_2;
    let _e529 = h_1;
    param_26 = _e529.xy;
    param_27 = vec2<f32>(0.5f, 0.5f);
    let _e531 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_26), (&param_27));
    param_28 = vec2<f32>(0f, 0f);
    param_29 = vec2<f32>(1f, 1f);
    param_30 = _e531;
    let _e532 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_28), (&param_29), (&param_30));
    let _e534 = h_1;
    f_2 = (mix(_e525, (vec2(1f) - _e526), _e532) + _e534.zw);
    let _e537 = f_2;
    let _e538 = (*lod_2);
    let _e539 = textureSampleLevel(T_grainT, sGrain, _e537, _e538);
    return _e539;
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

    let _e527 = (*uv_3);
    cell_3 = floor(_e527);
    let _e529 = (*uv_3);
    let _e530 = cell_3;
    f_3 = (_e529 - _e530);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e533 = f_3[0u];
    if (_e533 < 0.07f) {
        nb_1[0u] = -1f;
        let _e537 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e537 / 0.07f)));
    } else {
        let _e543 = f_3[0u];
        if (_e543 > 0.93f) {
            nb_1[0u] = 1f;
            let _e547 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e547) / 0.07f)));
        }
    }
    let _e554 = f_3[1u];
    if (_e554 < 0.07f) {
        nb_1[1u] = -1f;
        let _e558 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e558 / 0.07f)));
    } else {
        let _e564 = f_3[1u];
        if (_e564 > 0.93f) {
            nb_1[1u] = 1f;
            let _e568 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e568) / 0.07f)));
        }
    }
    let _e574 = w1_1;
    let _e575 = w1_1;
    let _e577 = w1_1;
    w1_1 = ((_e574 * _e575) * (vec2(3f) - (_e577 * 2f)));
    let _e583 = w1_1[0u];
    let _e585 = w1_1[1u];
    if ((_e583 + _e585) == 0f) {
        let _e588 = (*uv_3);
        param_31 = _e588;
        let _e589 = cell_3;
        param_32 = _e589;
        let _e590 = (*lod_3);
        param_33 = _e590;
        let _e591 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        return _e591;
    }
    let _e592 = w1_1;
    w0_1 = (vec2(1f) - _e592);
    let _e596 = w0_1[0u];
    let _e598 = w0_1[1u];
    wa_1 = (_e596 * _e598);
    let _e601 = w1_1[0u];
    let _e603 = w0_1[1u];
    wb_1 = (_e601 * _e603);
    let _e606 = w0_1[0u];
    let _e608 = w1_1[1u];
    wc_1 = (_e606 * _e608);
    let _e611 = w1_1[0u];
    let _e613 = w1_1[1u];
    wd_1 = (_e611 * _e613);
    let _e615 = wa_1;
    let _e616 = (*uv_3);
    param_34 = _e616;
    let _e617 = cell_3;
    param_35 = _e617;
    let _e618 = (*lod_3);
    param_36 = _e618;
    let _e619 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    r_1 = (_e619 * _e615);
    let _e621 = wb_1;
    if (_e621 > 0f) {
        let _e623 = wb_1;
        let _e624 = cell_3;
        let _e626 = nb_1[0u];
        let _e629 = (*uv_3);
        param_37 = _e629;
        param_38 = (_e624 + vec2<f32>(_e626, 0f));
        let _e630 = (*lod_3);
        param_39 = _e630;
        let _e631 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e633 = r_1;
        r_1 = (_e633 + (_e631 * _e623));
    }
    let _e635 = wc_1;
    if (_e635 > 0f) {
        let _e637 = wc_1;
        let _e638 = cell_3;
        let _e640 = nb_1[1u];
        let _e643 = (*uv_3);
        param_40 = _e643;
        param_41 = (_e638 + vec2<f32>(0f, _e640));
        let _e644 = (*lod_3);
        param_42 = _e644;
        let _e645 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
        let _e647 = r_1;
        r_1 = (_e647 + (_e645 * _e637));
    }
    let _e649 = wd_1;
    if (_e649 > 0f) {
        let _e651 = wd_1;
        let _e652 = cell_3;
        let _e653 = nb_1;
        let _e655 = (*uv_3);
        param_43 = _e655;
        param_44 = (_e652 + _e653);
        let _e656 = (*lod_3);
        param_45 = _e656;
        let _e657 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
        let _e659 = r_1;
        r_1 = (_e659 + (_e657 * _e651));
    }
    let _e661 = r_1;
    let _e662 = wa_1;
    let _e663 = wa_1;
    let _e665 = wb_1;
    let _e666 = wb_1;
    let _e669 = wc_1;
    let _e670 = wc_1;
    let _e673 = wd_1;
    let _e674 = wd_1;
    return (_e661 * inverseSqrt(((((_e662 * _e663) + (_e665 * _e666)) + (_e669 * _e670)) + (_e673 * _e674))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T_1: ptr<function, i32>, v_1: ptr<function, f32>) -> f32 {
    var x_5: f32;
    var i_6: i32;

    let _e504 = (*v_1);
    x_5 = (clamp(_e504, 0f, 1f) * 255f);
    let _e507 = x_5;
    i_6 = i32(min(floor(_e507), 254f));
    let _e511 = (*_ix_T_1);
    let _e512 = i_6;
    let _e516 = unnamed_4.B_CRV[(_e511 + _e512)];
    let _e517 = (*_ix_T_1);
    let _e518 = i_6;
    let _e523 = unnamed_4.B_CRV[(_e517 + (_e518 + 1i))];
    let _e524 = x_5;
    let _e525 = i_6;
    return mix(_e516, _e523, (_e524 - f32(_e525)));
}

fn tbl_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var x_6: f32;
    var i_7: i32;

    let _e503 = (*v_2);
    x_6 = (clamp(_e503, 0f, 1f) * 255f);
    let _e506 = x_6;
    i_7 = i32(min(floor(_e506), 254f));
    let _e510 = i_7;
    let _e513 = unnamed_4.B_CRV[_e510];
    let _e514 = i_7;
    let _e518 = unnamed_4.B_CRV[(_e514 + 1i)];
    let _e519 = x_6;
    let _e520 = i_7;
    return mix(_e513, _e518, (_e519 - f32(_e520)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e502 = (*h_2);
    p = (abs(((fract((vec3(_e502) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e512 = p;
    return clamp(_e512, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e504 = (*c_4)[0u];
    let _e506 = K;
    let _e512 = K[3u];
    p_1 = abs(((fract((vec3(_e504) + _e506.xyz)) * 6f) - vec3(_e512)));
    let _e517 = (*c_4)[2u];
    let _e519 = K[0u];
    let _e521 = p_1;
    let _e523 = K[0u];
    let _e528 = (*c_4)[1u];
    return (mix(vec3(_e519), clamp((_e521 - vec3(_e523)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e528)) * _e517);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_4: f32;
    var m: f32;

    let _e504 = (*h_3);
    let _e506 = (*center);
    a_4 = (((_e504 * 360f) - _e506) + 180f);
    let _e509 = a_4;
    let _e510 = a_4;
    m = (_e509 - (360f * floor((_e510 / 360f))));
    let _e515 = m;
    return abs((_e515 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_46: f32;
    var param_47: f32;

    let _e508 = (*hue);
    param_46 = _e508;
    let _e509 = (*cen);
    param_47 = _e509;
    let _e510 = hueDist_u0028_f1_u003b_f1_u003b((&param_46), (&param_47));
    w = max((1f - (_e510 / 40f)), 0f);
    let _e514 = w;
    let _e515 = w;
    let _e517 = w;
    w = ((_e514 * _e515) * (3f - (2f * _e517)));
    let _e521 = w;
    let _e522 = (*dh);
    let _e523 = (*ds);
    let _e524 = (*dl);
    return (vec3<f32>(_e522, _e523, _e524) * _e521);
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
    let _e509 = (*c_5)[1u];
    let _e511 = (*c_5)[2u];
    if (_e509 >= _e511) {
        let _e514 = (*c_5)[1u];
        let _e516 = (*c_5)[2u];
        let _e518 = K_1[0u];
        let _e520 = K_1[1u];
        local_1 = vec4<f32>(_e514, _e516, _e518, _e520);
    } else {
        let _e523 = (*c_5)[2u];
        let _e525 = (*c_5)[1u];
        let _e527 = K_1[3u];
        let _e529 = K_1[2u];
        local_1 = vec4<f32>(_e523, _e525, _e527, _e529);
    }
    let _e531 = local_1;
    p_2 = _e531;
    let _e533 = (*c_5)[0u];
    let _e535 = p_2[0u];
    if (_e533 >= _e535) {
        let _e538 = (*c_5)[0u];
        let _e540 = p_2[1u];
        let _e542 = p_2[2u];
        let _e544 = p_2[0u];
        local_2 = vec4<f32>(_e538, _e540, _e542, _e544);
    } else {
        let _e547 = p_2[0u];
        let _e549 = p_2[1u];
        let _e551 = p_2[3u];
        let _e553 = (*c_5)[0u];
        local_2 = vec4<f32>(_e547, _e549, _e551, _e553);
    }
    let _e555 = local_2;
    q = _e555;
    let _e557 = q[0u];
    let _e559 = q[3u];
    let _e561 = q[1u];
    d = (_e557 - min(_e559, _e561));
    e_5 = 0.0000000001f;
    let _e565 = q[2u];
    let _e567 = q[3u];
    let _e569 = q[1u];
    let _e571 = d;
    let _e573 = e_5;
    let _e578 = d;
    let _e580 = q[0u];
    let _e581 = e_5;
    let _e585 = q[0u];
    return vec3<f32>(abs((_e565 + ((_e567 - _e569) / ((6f * _e571) + _e573)))), (_e578 / (_e580 + _e581)), _e585);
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

    let _e514 = (*rgbIn);
    rgb = clamp(_e514, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e516 = rgb;
    y = dot(_e516, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e519 = rgb[2u];
    let _e520 = y;
    let _e524 = rgb[0u];
    let _e525 = y;
    cc = vec2<f32>(((_e519 - _e520) * 0.564f), ((_e524 - _e525) * 0.713f));
    let _e529 = cc;
    let _e531 = (*skinRange);
    q_1 = ((_e529 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e531)));
    let _e535 = q_1;
    e_6 = (1f - smoothstep(0.75f, 1.25f, length(_e535)));
    let _e540 = rgb[0u];
    let _e542 = rgb[1u];
    let _e544 = rgb[2u];
    mx = max(_e540, max(_e542, _e544));
    let _e548 = rgb[0u];
    let _e550 = rgb[1u];
    let _e552 = rgb[2u];
    mn = min(_e548, min(_e550, _e552));
    let _e555 = mx;
    let _e556 = mn;
    let _e558 = mx;
    sat = ((_e555 - _e556) / max(_e558, 0.001f));
    let _e561 = sat;
    let _e563 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e561) * (1f - smoothstep(0.52f, 0.7f, _e563)));
    let _e568 = rgb[1u];
    let _e570 = rgb[2u];
    let _e573 = rgb[0u];
    let _e575 = rgb[2u];
    hr = ((_e568 - _e570) / max((_e573 - _e575), 0.001f));
    let _e579 = hr;
    let _e581 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e579) * (1f - smoothstep(0.52f, 0.66f, _e581)));
    let _e586 = rgb[0u];
    let _e588 = rgb[1u];
    let _e592 = rgb[1u];
    let _e594 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e586 - _e588)) * smoothstep(-0.01f, 0.04f, (_e592 - _e594)));
    let _e598 = e_6;
    let _e599 = sw;
    let _e601 = hw;
    let _e603 = ord;
    return (((_e598 * _e599) * _e601) * _e603);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e509 = (*lod_4);
    let _e512 = (*size);
    o = (vec2((exp2(_e509) * 0.6f)) / _e512);
    let _e515 = (*lod_4);
    let _e516 = (*blurScale);
    l_2 = max((_e515 - _e516), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e519 = (*uv_4);
    let _e520 = l_2;
    let _e521 = textureSampleLevel(T_blurT, sLin, _e519, _e520);
    let _e523 = z;
    let _e524 = u;
    s = (clamp(_e521.xyz, _e523, _e524) * 0.4f);
    let _e527 = (*uv_4);
    let _e529 = o[0u];
    let _e532 = l_2;
    let _e533 = textureSampleLevel(T_blurT, sLin, (_e527 + vec2<f32>(_e529, 0f)), _e532);
    let _e535 = z;
    let _e536 = u;
    let _e539 = s;
    s = (_e539 + (clamp(_e533.xyz, _e535, _e536) * 0.15f));
    let _e541 = (*uv_4);
    let _e543 = o[0u];
    let _e546 = l_2;
    let _e547 = textureSampleLevel(T_blurT, sLin, (_e541 - vec2<f32>(_e543, 0f)), _e546);
    let _e549 = z;
    let _e550 = u;
    let _e553 = s;
    s = (_e553 + (clamp(_e547.xyz, _e549, _e550) * 0.15f));
    let _e555 = (*uv_4);
    let _e557 = o[1u];
    let _e560 = l_2;
    let _e561 = textureSampleLevel(T_blurT, sLin, (_e555 + vec2<f32>(0f, _e557)), _e560);
    let _e563 = z;
    let _e564 = u;
    let _e567 = s;
    s = (_e567 + (clamp(_e561.xyz, _e563, _e564) * 0.15f));
    let _e569 = (*uv_4);
    let _e571 = o[1u];
    let _e574 = l_2;
    let _e575 = textureSampleLevel(T_blurT, sLin, (_e569 - vec2<f32>(0f, _e571)), _e574);
    let _e577 = z;
    let _e578 = u;
    let _e581 = s;
    s = (_e581 + (clamp(_e575.xyz, _e577, _e578) * 0.15f));
    let _e583 = s;
    return _e583;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_48: vec3<f32>;
    var param_49: f32;

    let _e505 = (*rgb_1);
    y_1 = dot(clamp(_e505, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e508 = (*rgb_1);
    param_48 = _e508;
    let _e509 = (*skinRange_1);
    param_49 = _e509;
    let _e510 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_48), (&param_49));
    let _e511 = y_1;
    let _e514 = y_1;
    return ((_e510 * smoothstep(0.07f, 0.2f, _e511)) * (1f - smoothstep(0.93f, 1f, _e514)));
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

    let _e528 = unnamed_2.B_P[12i];
    let _e530 = (abs(_e528) > 0.001f);
    phi_6836_ = _e530;
    if _e530 {
        let _e531 = (*skinGain);
        let _e533 = (*skinReg);
        phi_6836_ = ((_e531 > 0f) || (_e533 > 0.5f));
    }
    let _e537 = phi_6836_;
    if !(_e537) {
        let _e539 = (*c_6);
        return _e539;
    }
    let _e542 = unnamed_2.B_P[13i];
    rng = _e542;
    let _e543 = (*c_6);
    param_50 = _e543;
    let _e544 = rng;
    param_51 = _e544;
    let _e545 = skinMask_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
    sk = _e545;
    let _e546 = (*skinReg);
    if (_e546 > 0.5f) {
        let _e548 = (*regMask);
        let _e550 = sk;
        sk = (_e550 * smoothstep(0.08f, 0.55f, _e548));
    } else {
        let _e552 = (*skinGain);
        let _e553 = sk;
        sk = (_e553 * _e552);
    }
    let _e555 = sk;
    let _e557 = (*skinReg);
    if ((_e555 > 0f) && (_e557 < 0.5f)) {
        let _e561 = (*size_1)[0u];
        let _e563 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e561, _e563) * 0.008f)), 2f, 8f);
        let _e568 = (*uv_5);
        param_52 = _e568;
        let _e569 = lod_5;
        param_53 = _e569;
        let _e570 = (*size_1);
        param_54 = _e570;
        let _e571 = (*blurScale_1);
        param_55 = _e571;
        let _e572 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_52), (&param_53), (&param_54), (&param_55));
        param_56 = _e572;
        let _e573 = rng;
        param_57 = _e573;
        let _e574 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_56), (&param_57));
        let _e576 = sk;
        sk = (_e576 * smoothstep(0.03f, 0.4f, _e574));
    }
    let _e578 = sk;
    if (_e578 > 0f) {
        let _e580 = (*c_6);
        yy = dot(_e580, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e582 = (*c_6);
        I = dot(_e582, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e584 = (*c_6);
        Q = dot(_e584, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e588 = unnamed_2.B_P[12i];
        let _e591 = sk;
        ang = ((-(_e588) * 0.32f) * _e591);
        let _e593 = ang;
        ca = cos(_e593);
        let _e595 = ang;
        sa = sin(_e595);
        let _e597 = I;
        let _e598 = ca;
        let _e600 = Q;
        let _e601 = sa;
        I2_ = ((_e597 * _e598) - (_e600 * _e601));
        let _e604 = I;
        let _e605 = sa;
        let _e607 = Q;
        let _e608 = ca;
        Q2_ = ((_e604 * _e605) + (_e607 * _e608));
        let _e611 = yy;
        let _e612 = I2_;
        let _e615 = Q2_;
        let _e618 = yy;
        let _e619 = I2_;
        let _e622 = Q2_;
        let _e625 = yy;
        let _e626 = I2_;
        let _e629 = Q2_;
        (*c_6) = max(vec3<f32>(((_e611 + (0.956f * _e612)) + (0.621f * _e615)), ((_e618 - (0.272f * _e619)) - (0.647f * _e622)), ((_e625 - (1.106f * _e626)) + (1.703f * _e629))), vec3<f32>(0f, 0f, 0f));
    }
    let _e634 = (*c_6);
    return _e634;
}

fn flashBurn_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e502 = (*c_7);
    gl2_ = dot(_e502, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e504 = (*c_7);
    let _e505 = gl2_;
    let _e507 = gl2_;
    let _e512 = unnamed_2.B_P[17i];
    let _e516 = unnamed_2.B_P[19i];
    return mix(_e504, vec3(_e505), vec3((((smoothstep(0.7f, 1.05f, _e507) * 0.55f) * _e512) * _e516)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_8: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_58: f32;

    let _e507 = unnamed_2.B_P[14i];
    let _e508 = (*imgBlack);
    fd = (_e507 * clamp((1f - (_e508 / 0.14f)), 0.3f, 1f));
    let _e515 = unnamed_2.B_P[74i];
    param_58 = (_e515 / 360f);
    let _e517 = hue2rgb_u0028_f1_u003b((&param_58));
    let _e521 = unnamed_2.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e517 * 1.15f), vec3((clamp(_e521, 0f, 1f) * 0.8f)));
    let _e526 = (*c_8);
    let _e527 = fd;
    let _e531 = fd;
    let _e533 = (*c_8);
    let _e539 = fog;
    return ((_e526 * (1f - (_e527 * 0.04f))) + ((pow(clamp((vec3(1f) - _e533), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e531 * 0.17f)) * _e539));
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_5: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e502 = (*a_5);
    let _e503 = (*b_4);
    return (_e502 >= _e503);
}

fn toSrgb22_u0028_vf3_u003b(c_9: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e501 = (*c_9);
    return pow(max(_e501, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_7: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_6: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e507 = (*x_7)[0u];
    let _e509 = (*x_7)[1u];
    let _e511 = (*x_7)[2u];
    m_1 = max(_e507, max(_e509, _e511));
    let _e514 = m_1;
    let _e515 = (*knee);
    if (_e514 <= _e515) {
        let _e517 = (*x_7);
        return _e517;
    }
    let _e518 = (*knee);
    a_6 = max((1f - _e518), 0.001f);
    let _e521 = (*knee);
    let _e522 = a_6;
    let _e523 = m_1;
    let _e524 = (*knee);
    let _e526 = a_6;
    m2_ = (_e521 + (_e522 * tanh(((_e523 - _e524) / _e526))));
    let _e531 = (*x_7);
    let _e532 = m2_;
    let _e533 = m_1;
    y_2 = (_e531 * (_e532 / _e533));
    let _e536 = y_2;
    let _e537 = m2_;
    let _e539 = m_1;
    return mix(_e536, vec3(_e537), vec3(smoothstep(1f, 2.2f, _e539)));
}

fn toLin22_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e501 = (*c_10);
    return pow(max(_e501, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_59: f32;

    let _e504 = (*hueDeg);
    param_59 = fract((_e504 / 360f));
    let _e507 = hue2rgb_u0028_f1_u003b((&param_59));
    col = _e507;
    let _e508 = col;
    let _e510 = col;
    let _e511 = (*L);
    col = mix((_e508 * vec3<f32>(1f, 0.55f, 0.45f)), _e510, vec3(smoothstep(0.05f, 0.6f, _e511)));
    let _e515 = col;
    let _e516 = (*L);
    return mix(_e515, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e516))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e503 = (*p_3)[0u];
    let _e505 = (*p_3)[1u];
    let _e507 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e503, _e505, _e507) * 0.1031f));
    let _e511 = p3_;
    let _e512 = p3_;
    let _e517 = p3_;
    p3_ = (_e517 + vec3(dot(_e511, (_e512.yzx + vec3(33.33f)))));
    let _e521 = p3_[0u];
    let _e523 = p3_[1u];
    let _e526 = p3_[2u];
    return fract(((_e521 + _e523) * _e526));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_11: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_60: vec2<f32>;

    let _e503 = (*c_11);
    let _e504 = (*seed);
    param_60 = (_e503 + vec2(_e504));
    let _e507 = dl_hash12_u0028_vf2_u003b((&param_60));
    return ((_e507 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e502 = (*d_1);
    let _e503 = (*d_1);
    t = max(0f, (1f - ((_e502 * _e503) * 0.25f)));
    let _e508 = t;
    let _e509 = t;
    return (_e508 * _e509);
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

    let _e520 = (*p_4);
    i_8 = floor(_e520);
    let _e522 = (*p_4);
    let _e523 = i_8;
    f_4 = (_e522 - _e523);
    let _e525 = (*sigma);
    let _e527 = (*sigma);
    inv = (1f / ((2f * _e525) * _e527));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e530 = k;
        if (_e530 < 4i) {
            let _e533 = f_4[0u];
            let _e534 = k;
            dx = (_e533 - f32((_e534 - 1i)));
            let _e539 = f_4[1u];
            let _e540 = k;
            dy = (_e539 - f32((_e540 - 1i)));
            let _e544 = k;
            let _e545 = dx;
            let _e547 = dx;
            let _e549 = inv;
            let _e552 = dx;
            param_61 = _e552;
            let _e553 = dl_win_u0028_f1_u003b((&param_61));
            wx[_e544] = (exp(((-(_e545) * _e547) * _e549)) * _e553);
            let _e556 = k;
            let _e557 = dy;
            let _e559 = dy;
            let _e561 = inv;
            let _e564 = dy;
            param_62 = _e564;
            let _e565 = dl_win_u0028_f1_u003b((&param_62));
            wy[_e556] = (exp(((-(_e557) * _e559) * _e561)) * _e565);
            let _e568 = k;
            let _e570 = wx[_e568];
            let _e571 = k;
            let _e573 = wx[_e571];
            let _e575 = nx;
            nx = (_e575 + (_e570 * _e573));
            let _e577 = k;
            let _e579 = wy[_e577];
            let _e580 = k;
            let _e582 = wy[_e580];
            let _e584 = ny;
            ny = (_e584 + (_e579 * _e582));
            continue;
        } else {
            break;
        }
        continuing {
            let _e586 = k;
            k = (_e586 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e588 = y_3;
        if (_e588 < 4i) {
            x_8 = 0i;
            loop {
                let _e590 = x_8;
                if (_e590 < 4i) {
                    let _e592 = x_8;
                    let _e594 = wx[_e592];
                    let _e595 = y_3;
                    let _e597 = wy[_e595];
                    let _e599 = i_8;
                    let _e600 = x_8;
                    let _e603 = y_3;
                    param_63 = (_e599 + vec2<f32>(f32((_e600 - 1i)), f32((_e603 - 1i))));
                    let _e608 = (*seed_1);
                    param_64 = _e608;
                    let _e609 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_63), (&param_64));
                    let _e611 = acc;
                    acc = (_e611 + ((_e594 * _e597) * _e609));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e613 = x_8;
                    x_8 = (_e613 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e615 = y_3;
            y_3 = (_e615 + 1i);
        }
    }
    let _e617 = acc;
    let _e618 = nx;
    let _e619 = ny;
    return (_e617 / sqrt((_e618 * _e619)));
}

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_554_: bool;

    j = 0i;
    loop {
        let _e503 = j;
        let _e504 = (_e503 < 3i);
        phi_554_ = _e504;
        if _e504 {
            let _e505 = j;
            let _e509 = unnamed_1.AZAR[(_e505 * 40i)];
            let _e510 = (*semilla);
            phi_554_ = (_e509 != _e510);
        }
        let _e513 = phi_554_;
        if _e513 {
            let _e514 = j;
            j = (_e514 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e516 = j;
    let _e519 = (*n);
    let _e525 = unnamed_1.AZAR[(((_e516 * 40i) + 1i) + i32((_e519 + 0.5f)))];
    return _e525;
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

    let _e665 = (*fuvDown)[0u];
    let _e667 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e665, (1f - _e667));
    let _e671 = (*outSize)[0u];
    let _e673 = (*outSize)[1u];
    mx_1 = max(_e671, _e673);
    let _e675 = (*leakSeed);
    if (_e675 > 0.5f) {
        let _e677 = (*leakSeed);
        param_65 = _e677;
        param_66 = 0f;
        let _e678 = azar_u0028_f1_u003b_f1_u003b((&param_65), (&param_66));
        let _e679 = (*leakSeed);
        param_67 = _e679;
        param_68 = 1f;
        let _e680 = azar_u0028_f1_u003b_f1_u003b((&param_67), (&param_68));
        local_3 = (vec2<f32>(_e678, _e680) * 60f);
    } else {
        local_3 = vec2<f32>(0f, 0f);
    }
    let _e683 = local_3;
    sv = _e683;
    let _e684 = (*outSize);
    let _e686 = mx_1;
    hx = ((_e684 * 0.5f) / vec2(_e686));
    let _e689 = fuv;
    let _e692 = (*outSize);
    let _e694 = mx_1;
    Q_1 = (((_e689 - vec2(0.5f)) * _e692) / vec2(_e694));
    let _e697 = (*leakType);
    ty = i32((_e697 + 0.5f));
    let _e700 = (*leakAngle);
    a0_ = (_e700 * 0.017453292f);
    let _e702 = a0_;
    let _e704 = a0_;
    dir = vec2<f32>(cos(_e702), -(sin(_e704)));
    let _e709 = dir[1u];
    let _e712 = dir[0u];
    per = vec2<f32>(-(_e709), _e712);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e714 = ty;
    if (_e714 == 0i) {
        i_9 = 0i;
        loop {
            let _e716 = i_9;
            if (_e716 < 2i) {
                let _e718 = i_9;
                fi = f32(_e718);
                let _e720 = a0_;
                let _e721 = fi;
                ang_1 = (_e720 + (_e721 * 2.4f));
                let _e724 = ang_1;
                let _e726 = ang_1;
                dr = vec2<f32>(cos(_e724), -(sin(_e726)));
                let _e730 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e730 * 0.6f));
                let _e733 = fuv;
                let _e734 = sc;
                let _e736 = (*outSize);
                let _e738 = mx_1;
                q_2 = (((_e733 - _e734) * _e736) / vec2(_e738));
                let _e741 = q_2;
                dist = length(_e741);
                let _e743 = q_2;
                let _e745 = dr[1u];
                let _e748 = dr[0u];
                along = dot(_e743, vec2<f32>(-(_e745), _e748));
                let _e751 = q_2;
                let _e752 = dr;
                radial = dot(_e751, _e752);
                let _e754 = q_2;
                let _e758 = fi;
                let _e762 = sv;
                let _e764 = fi;
                param_69 = ((((_e754 * 3f) + vec2(11f)) + vec2((_e758 * 17f))) + _e762);
                param_70 = 0.9f;
                param_71 = (5f + _e764);
                let _e766 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_69), (&param_70), (&param_71));
                n1_ = _e766;
                let _e767 = along;
                let _e769 = radial;
                let _e772 = fi;
                let _e776 = sv;
                let _e778 = fi;
                param_72 = ((vec2<f32>((_e767 * 5f), (_e769 * 0.8f)) + vec2((_e772 * 13f))) + _e776);
                param_73 = 0.8f;
                param_74 = (9f + _e778);
                let _e780 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
                streak = _e780;
                let _e781 = dist;
                prof = exp((-(_e781) * 2.7f));
                let _e785 = prof;
                let _e786 = n1_;
                let _e791 = streak;
                let _e796 = (*leak);
                let _e799 = fi;
                L_1 = (((((_e785 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e786)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e791)))) * _e796) * 1.4f) / (1f + (0.9f * _e799)));
                let _e803 = (*leakHue);
                let _e804 = fi;
                let _e807 = L_1;
                param_75 = _e807;
                param_76 = (_e803 + (_e804 * 28f));
                let _e808 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
                param_77 = _e808;
                let _e809 = toLin22_u0028_vf3_u003b((&param_77));
                let _e810 = L_1;
                let _e813 = acc_1;
                acc_1 = (_e813 + ((_e809 * _e810) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e815 = i_9;
                i_9 = (_e815 + 1i);
            }
        }
    } else {
        let _e817 = ty;
        if (_e817 == 1i) {
            let _e820 = hx[0u];
            let _e822 = dir[0u];
            let _e827 = hx[1u];
            let _e829 = dir[1u];
            tt = min((_e820 / max(abs(_e822), 0.001f)), (_e827 / max(abs(_e829), 0.001f)));
            let _e834 = dir;
            let _e835 = tt;
            sc_1 = ((_e834 * _e835) * 1.02f);
            let _e838 = Q_1;
            let _e839 = sc_1;
            dist_1 = length((_e838 - _e839));
            let _e842 = Q_1;
            let _e846 = sv;
            param_78 = (((_e842 * 2.4f) + vec2(7f)) + _e846);
            param_79 = 0.9f;
            param_80 = 21f;
            let _e848 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
            n1_1 = _e848;
            let _e849 = dist_1;
            let _e854 = n1_1;
            let _e859 = (*leak);
            L_2 = (((exp(-(pow((_e849 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e854)))) * _e859) * 1.7f);
            let _e862 = L_2;
            param_81 = _e862;
            let _e863 = (*leakHue);
            param_82 = _e863;
            let _e864 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
            param_83 = _e864;
            let _e865 = toLin22_u0028_vf3_u003b((&param_83));
            let _e866 = L_2;
            let _e869 = acc_1;
            acc_1 = (_e869 + ((_e865 * _e866) * 0.8f));
        } else {
            let _e871 = ty;
            if (_e871 == 2i) {
                let _e873 = Q_1;
                let _e874 = dir;
                sp = dot(_e873, _e874);
                let _e876 = Q_1;
                let _e877 = per;
                tp = dot(_e876, _e877);
                let _e879 = sp;
                z1_ = ((_e879 - 0.27f) / 0.085f);
                let _e882 = sp;
                z2_ = ((_e882 - 0.27f) / 0.34f);
                let _e885 = z1_;
                let _e887 = z1_;
                let _e890 = z2_;
                let _e892 = z2_;
                band = (exp((-(_e885) * _e887)) + (0.35f * exp((-(_e890) * _e892))));
                let _e897 = tp;
                let _e902 = sv;
                param_84 = ((vec2<f32>((_e897 * 3.2f), 0.5f) + vec2(31f)) + _e902);
                param_85 = 0.8f;
                param_86 = 31f;
                let _e904 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                v_3 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e904)));
                let _e908 = band;
                let _e909 = v_3;
                let _e911 = tp;
                let _e916 = (*leak);
                L_3 = ((((_e908 * _e909) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e911)))) * _e916) * 1.4f);
                let _e919 = (*leakHue);
                let _e920 = sp;
                let _e923 = L_3;
                param_87 = _e923;
                param_88 = (_e919 + (14f * _e920));
                let _e924 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                param_89 = _e924;
                let _e925 = toLin22_u0028_vf3_u003b((&param_89));
                let _e926 = L_3;
                let _e929 = acc_1;
                acc_1 = (_e929 + ((_e925 * _e926) * 0.8f));
            } else {
                let _e931 = ty;
                if (_e931 == 3i) {
                    let _e934 = hx[0u];
                    let _e936 = dir[0u];
                    let _e941 = hx[1u];
                    let _e943 = dir[1u];
                    tt_1 = min((_e934 / max(abs(_e936), 0.001f)), (_e941 / max(abs(_e943), 0.001f)));
                    let _e948 = dir;
                    let _e949 = tt_1;
                    sc_2 = ((_e948 * _e949) * 1.05f);
                    let _e952 = dir;
                    ax = -(_e952);
                    let _e954 = Q_1;
                    let _e955 = sc_2;
                    r_2 = (_e954 - _e955);
                    let _e957 = r_2;
                    let _e958 = ax;
                    along_1 = dot(_e957, _e958);
                    let _e960 = r_2;
                    let _e962 = ax[1u];
                    let _e965 = ax[0u];
                    lat = dot(_e960, vec2<f32>(-(_e962), _e965));
                    let _e968 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e968, 0f)));
                    let _e972 = lat;
                    let _e974 = along_1;
                    let _e979 = sv;
                    param_90 = ((vec2<f32>((_e972 * 7f), (_e974 * 2f)) + vec2(41f)) + _e979);
                    param_91 = 0.8f;
                    param_92 = 33f;
                    let _e981 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                    n1_2 = _e981;
                    let _e982 = lat;
                    let _e983 = w_1;
                    zl = (_e982 / _e983);
                    let _e985 = zl;
                    let _e987 = zl;
                    let _e990 = along_1;
                    let _e996 = along_1;
                    let _e999 = n1_2;
                    let _e1004 = (*leak);
                    L_4 = (((((exp((-(_e985) * _e987)) * exp((-(max(_e990, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e996)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e999)))) * _e1004) * 2f);
                    let _e1007 = (*leakHue);
                    let _e1008 = along_1;
                    let _e1011 = L_4;
                    param_93 = _e1011;
                    param_94 = (_e1007 + (20f * _e1008));
                    let _e1012 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                    param_95 = _e1012;
                    let _e1013 = toLin22_u0028_vf3_u003b((&param_95));
                    let _e1014 = L_4;
                    let _e1017 = acc_1;
                    acc_1 = (_e1017 + ((_e1013 * _e1014) * 0.8f));
                } else {
                    let _e1019 = ty;
                    if (_e1019 == 4i) {
                        let _e1021 = Q_1;
                        let _e1022 = dir;
                        let _e1024 = dir;
                        let _e1026 = hx;
                        sp_1 = (dot(_e1021, _e1022) / max(dot(abs(_e1024), _e1026), 0.001f));
                        let _e1030 = Q_1;
                        let _e1034 = sv;
                        param_96 = (((_e1030 * 1.7f) + vec2(3f)) + _e1034);
                        param_97 = 1f;
                        param_98 = 41f;
                        let _e1036 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_96), (&param_97), (&param_98));
                        n1_3 = _e1036;
                        let _e1037 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1037);
                        let _e1039 = sm;
                        let _e1040 = sm;
                        let _e1042 = n1_3;
                        let _e1047 = (*leak);
                        L_5 = ((((_e1039 * _e1040) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1042)))) * _e1047) * 1.15f);
                        let _e1050 = (*leakHue);
                        let _e1051 = sp_1;
                        let _e1054 = L_5;
                        param_99 = _e1054;
                        param_100 = (_e1050 + (22f * _e1051));
                        let _e1055 = leakColor_u0028_f1_u003b_f1_u003b((&param_99), (&param_100));
                        param_101 = _e1055;
                        let _e1056 = toLin22_u0028_vf3_u003b((&param_101));
                        let _e1057 = L_5;
                        let _e1060 = acc_1;
                        acc_1 = (_e1060 + ((_e1056 * _e1057) * 0.8f));
                    } else {
                        let _e1062 = ty;
                        if (_e1062 == 6i) {
                            let _e1064 = (*leakSeed);
                            s_1 = (_e1064 + 1f);
                            let _e1066 = (*leakSeed);
                            param_102 = _e1066;
                            param_103 = 2f;
                            let _e1067 = azar_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                            ns = (1i + i32(floor((_e1067 * 2.999f))));
                            i_10 = 0i;
                            loop {
                                let _e1072 = i_10;
                                if (_e1072 < 3i) {
                                    let _e1074 = i_10;
                                    let _e1075 = ns;
                                    if (_e1074 >= _e1075) {
                                        break;
                                    }
                                    let _e1077 = i_10;
                                    fi_1 = f32(_e1077);
                                    let _e1079 = fi_1;
                                    k_1 = (10f * _e1079);
                                    let _e1081 = a0_;
                                    let _e1082 = k_1;
                                    let _e1085 = (*leakSeed);
                                    param_104 = _e1085;
                                    param_105 = (3f + (1.2f * _e1082));
                                    let _e1086 = azar_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    let _e1090 = fi_1;
                                    let _e1091 = k_1;
                                    let _e1094 = (*leakSeed);
                                    param_106 = _e1094;
                                    param_107 = (4f + (1.2f * _e1091));
                                    let _e1095 = azar_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    ang_2 = ((_e1081 + ((_e1086 - 0.5f) * 5.4f)) + (_e1090 * (1.5f + (1.8f * _e1095))));
                                    let _e1100 = ang_2;
                                    let _e1102 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1100), -(sin(_e1102)));
                                    let _e1107 = hx[0u];
                                    let _e1109 = dr_1[0u];
                                    let _e1114 = hx[1u];
                                    let _e1116 = dr_1[1u];
                                    tt_2 = min((_e1107 / max(abs(_e1109), 0.001f)), (_e1114 / max(abs(_e1116), 0.001f)));
                                    let _e1121 = dr_1;
                                    let _e1122 = tt_2;
                                    let _e1124 = k_1;
                                    let _e1127 = (*leakSeed);
                                    param_108 = _e1127;
                                    param_109 = (5f + (1.2f * _e1124));
                                    let _e1128 = azar_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    sc_3 = ((_e1121 * _e1122) * mix(0.8f, 1.14f, _e1128));
                                    let _e1131 = k_1;
                                    let _e1134 = (*leakSeed);
                                    param_110 = _e1134;
                                    param_111 = (6f + (1.2f * _e1131));
                                    let _e1135 = azar_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    phi = (_e1135 * 6.2832f);
                                    let _e1137 = k_1;
                                    let _e1140 = (*leakSeed);
                                    param_112 = _e1140;
                                    param_113 = (7f + (1.2f * _e1137));
                                    let _e1141 = azar_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                    st = _e1141;
                                    let _e1142 = phi;
                                    let _e1144 = phi;
                                    e1_ = vec2<f32>(cos(_e1142), sin(_e1144));
                                    let _e1148 = e1_[1u];
                                    let _e1151 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1148), _e1151);
                                    let _e1153 = k_1;
                                    let _e1156 = (*leakSeed);
                                    param_114 = _e1156;
                                    param_115 = (8f + (1.2f * _e1153));
                                    let _e1157 = azar_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                    ra = mix(0.12f, 0.52f, _e1157);
                                    let _e1159 = ra;
                                    let _e1160 = k_1;
                                    let _e1163 = (*leakSeed);
                                    param_116 = _e1163;
                                    param_117 = (9f + (1.2f * _e1160));
                                    let _e1164 = azar_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                    rb = (_e1159 * mix(0.22f, 1f, _e1164));
                                    let _e1167 = st;
                                    let _e1169 = st;
                                    if ((_e1167 > 0.34f) && (_e1169 < 0.67f)) {
                                        let _e1172 = k_1;
                                        let _e1175 = (*leakSeed);
                                        param_118 = _e1175;
                                        param_119 = (10f + (1.2f * _e1172));
                                        let _e1176 = azar_u0028_f1_u003b_f1_u003b((&param_118), (&param_119));
                                        ra = mix(0.55f, 1.1f, _e1176);
                                        let _e1178 = k_1;
                                        let _e1181 = (*leakSeed);
                                        param_120 = _e1181;
                                        param_121 = (11f + (1.2f * _e1178));
                                        let _e1182 = azar_u0028_f1_u003b_f1_u003b((&param_120), (&param_121));
                                        rb = mix(0.035f, 0.11f, _e1182);
                                    }
                                    let _e1184 = Q_1;
                                    let _e1185 = sc_3;
                                    q_3 = (_e1184 - _e1185);
                                    let _e1187 = q_3;
                                    let _e1188 = e1_;
                                    let _e1190 = ra;
                                    uu = (dot(_e1187, _e1188) / _e1190);
                                    let _e1192 = q_3;
                                    let _e1193 = e2_;
                                    let _e1195 = rb;
                                    vv = (dot(_e1192, _e1193) / _e1195);
                                    let _e1197 = uu;
                                    let _e1198 = uu;
                                    let _e1200 = vv;
                                    let _e1201 = vv;
                                    d2_ = ((_e1197 * _e1198) + (_e1200 * _e1201));
                                    let _e1204 = d2_;
                                    lobe = exp((-(pow(_e1204, 0.8f)) * 1.3f));
                                    let _e1209 = st;
                                    if (_e1209 >= 0.67f) {
                                        let _e1211 = k_1;
                                        let _e1214 = (*leakSeed);
                                        param_122 = _e1214;
                                        param_123 = (12f + (1.2f * _e1211));
                                        let _e1215 = azar_u0028_f1_u003b_f1_u003b((&param_122), (&param_123));
                                        R = mix(0.22f, 0.42f, _e1215);
                                        let _e1217 = d2_;
                                        let _e1219 = ra;
                                        let _e1221 = R;
                                        zr = (((sqrt(_e1217) * _e1219) - _e1221) / 0.05f);
                                        let _e1224 = lobe;
                                        let _e1226 = zr;
                                        let _e1228 = zr;
                                        let _e1232 = d2_;
                                        lobe = ((0.8f * _e1224) + ((0.5f * exp((-(_e1226) * _e1228))) * exp((-(_e1232) * 0.25f))));
                                    }
                                    let _e1238 = uu;
                                    let _e1240 = vv;
                                    let _e1245 = fi_1;
                                    let _e1249 = sv;
                                    let _e1251 = fi_1;
                                    param_124 = (((vec2<f32>((_e1238 * 2.2f), (_e1240 * 3.4f)) + vec2(60f)) + vec2((_e1245 * 9f))) + _e1249);
                                    param_125 = 0.85f;
                                    param_126 = (61f + (_e1251 * 7f));
                                    let _e1254 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_124), (&param_125), (&param_126));
                                    n1_4 = _e1254;
                                    let _e1255 = k_1;
                                    let _e1258 = (*leakSeed);
                                    param_127 = _e1258;
                                    param_128 = (13f + (1.2f * _e1255));
                                    let _e1259 = azar_u0028_f1_u003b_f1_u003b((&param_127), (&param_128));
                                    let _e1261 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1259) / (1f + (0.55f * _e1261)));
                                    let _e1265 = lobe;
                                    let _e1266 = n1_4;
                                    let _e1271 = amp;
                                    let _e1273 = (*leak);
                                    L_6 = ((((_e1265 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1266)))) * _e1271) * _e1273) * 1.7f);
                                    let _e1276 = (*leakHue);
                                    let _e1277 = k_1;
                                    let _e1280 = (*leakSeed);
                                    param_129 = _e1280;
                                    param_130 = (14f + (1.2f * _e1277));
                                    let _e1281 = azar_u0028_f1_u003b_f1_u003b((&param_129), (&param_130));
                                    hue_1 = (_e1276 + ((_e1281 - 0.5f) * 80f));
                                    let _e1285 = L_6;
                                    param_131 = _e1285;
                                    let _e1286 = hue_1;
                                    param_132 = _e1286;
                                    let _e1287 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                                    param_133 = _e1287;
                                    let _e1288 = toLin22_u0028_vf3_u003b((&param_133));
                                    let _e1289 = L_6;
                                    let _e1292 = acc_1;
                                    acc_1 = (_e1292 + ((_e1288 * _e1289) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1294 = i_10;
                                    i_10 = (_e1294 + 1i);
                                }
                            }
                        } else {
                            let _e1297 = hx[0u];
                            let _e1299 = Q_1[0u];
                            let _e1303 = hx[1u];
                            let _e1305 = Q_1[1u];
                            e_7 = min((_e1297 - abs(_e1299)), (_e1303 - abs(_e1305)));
                            let _e1310 = Q_1[1u];
                            let _e1312 = Q_1[0u];
                            an = atan2(_e1310, _e1312);
                            let _e1314 = Q_1;
                            let _e1315 = Q_1;
                            ud = (_e1314 / vec2(max(length(_e1315), 0.001f)));
                            let _e1320 = ud;
                            let _e1322 = e_7;
                            let _e1324 = e_7;
                            let _e1331 = sv;
                            param_134 = ((((_e1320 * 2.4f) + vec2<f32>((_e1322 * 4f), (-(_e1324) * 2.6f))) + vec2(17f)) + _e1331);
                            param_135 = 0.8f;
                            param_136 = 51f;
                            let _e1333 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136));
                            n1_5 = _e1333;
                            let _e1334 = Q_1;
                            let _e1338 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1334 + vec2(0.0001f))), _e1338), -1f, 1f)));
                            let _e1343 = e_7;
                            let _e1348 = n1_5;
                            let _e1353 = side;
                            let _e1355 = (*leak);
                            L_7 = ((((exp((-(max(_e1343, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1348)))) * _e1353) * _e1355) * 1.15f);
                            let _e1358 = (*leakHue);
                            let _e1359 = an;
                            let _e1363 = L_7;
                            param_137 = _e1363;
                            param_138 = (_e1358 + (30f * sin(_e1359)));
                            let _e1364 = leakColor_u0028_f1_u003b_f1_u003b((&param_137), (&param_138));
                            param_139 = _e1364;
                            let _e1365 = toLin22_u0028_vf3_u003b((&param_139));
                            let _e1366 = L_7;
                            let _e1369 = acc_1;
                            acc_1 = (_e1369 + ((_e1365 * _e1366) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1371 = acc_1;
    return _e1371;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_140: vec2<f32>;
    var param_141: vec2<f32>;
    var param_142: f32;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;

    let _e509 = (*fuvDown_1);
    param_140 = _e509;
    let _e510 = (*outSize_1);
    param_141 = _e510;
    let _e513 = unnamed_2.B_P[29i];
    param_142 = _e513;
    let _e516 = unnamed_2.B_P[32i];
    param_143 = _e516;
    let _e519 = unnamed_2.B_P[33i];
    param_144 = _e519;
    let _e522 = unnamed_2.B_P[31i];
    param_145 = _e522;
    let _e525 = unnamed_2.B_P[30i];
    param_146 = _e525;
    let _e526 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
    return _e526;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e506 = (*fuv_1);
    fr = (length((_e506 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e510 = fr;
    let _e513 = unnamed_2.B_P[18i];
    fo = exp(-(pow((_e510 / (0.35f + (0.65f * _e513))), 2f)));
    let _e520 = (*lin);
    fl = pow(max(_e520, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e523 = (*lin);
    let _e526 = unnamed_2.B_P[17i];
    let _e528 = fo;
    let _e533 = fl;
    let _e536 = unnamed_2.B_P[17i];
    let _e538 = fo;
    o_1 = ((_e523 * (1f - ((0.8f * _e526) * (1f - _e528)))) + (_e533 * ((2.3f * _e536) * _e538)));
    let _e542 = (*lin);
    let _e543 = o_1;
    let _e546 = unnamed_2.B_P[19i];
    return mix(_e542, _e543, vec3(_e546));
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_147: f32;
    var param_148: f32;
    var param_149: f32;

    let _e505 = (*v_4)[0u];
    param_147 = max(_e505, 0f);
    let _e507 = l2s1_u0028_f1_u003b((&param_147));
    let _e509 = (*v_4)[1u];
    param_148 = max(_e509, 0f);
    let _e511 = l2s1_u0028_f1_u003b((&param_148));
    let _e513 = (*v_4)[2u];
    param_149 = max(_e513, 0f);
    let _e515 = l2s1_u0028_f1_u003b((&param_149));
    return vec3<f32>(_e507, _e511, _e515);
}

fn lyLum_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> f32 {
    let _e501 = (*c_12);
    return dot(_e501, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_13: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_150: vec3<f32>;
    var n_1: f32;
    var x_9: f32;

    let _e505 = (*c_13);
    param_150 = _e505;
    let _e506 = lyLum_u0028_vf3_u003b((&param_150));
    l_3 = _e506;
    let _e508 = (*c_13)[0u];
    let _e510 = (*c_13)[1u];
    let _e512 = (*c_13)[2u];
    n_1 = min(_e508, min(_e510, _e512));
    let _e516 = (*c_13)[0u];
    let _e518 = (*c_13)[1u];
    let _e520 = (*c_13)[2u];
    x_9 = max(_e516, max(_e518, _e520));
    let _e523 = n_1;
    if (_e523 < 0f) {
        let _e525 = l_3;
        let _e526 = (*c_13);
        let _e527 = l_3;
        let _e530 = l_3;
        let _e532 = l_3;
        let _e533 = n_1;
        (*c_13) = (vec3(_e525) + (((_e526 - vec3(_e527)) * _e530) / vec3(max((_e532 - _e533), 0.00001f))));
    }
    let _e540 = x_9;
    if (_e540 > 1f) {
        let _e542 = l_3;
        let _e543 = (*c_13);
        let _e544 = l_3;
        let _e547 = l_3;
        let _e550 = x_9;
        let _e551 = l_3;
        (*c_13) = (vec3(_e542) + (((_e543 - vec3(_e544)) * (1f - _e547)) / vec3(max((_e550 - _e551), 0.00001f))));
    }
    let _e558 = (*c_13);
    return _e558;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_14: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_151: vec3<f32>;
    var param_152: vec3<f32>;

    let _e504 = (*c_14);
    let _e505 = (*l_4);
    let _e506 = (*c_14);
    param_151 = _e506;
    let _e507 = lyLum_u0028_vf3_u003b((&param_151));
    param_152 = (_e504 + vec3((_e505 - _e507)));
    let _e511 = lyClip_u0028_vf3_u003b((&param_152));
    return _e511;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_153: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: f32;
    var param_156: vec3<f32>;
    var param_157: vec3<f32>;
    var param_158: f32;

    let _e510 = (*m_2);
    if (_e510 == 1i) {
        let _e512 = (*B);
        let _e513 = (*S);
        return (_e512 * _e513);
    }
    let _e515 = (*m_2);
    if (_e515 == 2i) {
        let _e517 = (*B);
        let _e520 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e517) * (vec3(1f) - _e520)));
    }
    let _e526 = (*m_2);
    if (_e526 == 3i) {
        let _e528 = (*B);
        let _e530 = (*S);
        let _e532 = (*B);
        let _e536 = (*S);
        let _e542 = (*B);
        return mix(((_e528 * 2f) * _e530), (vec3(1f) - (((vec3(1f) - _e532) * 2f) * (vec3(1f) - _e536))), step(vec3(0.5f), _e542));
    }
    let _e546 = (*m_2);
    if (_e546 == 4i) {
        let _e548 = (*B);
        let _e552 = (*B);
        let _e556 = (*B);
        let _e558 = (*B);
        let _e561 = (*B);
        D = mix((((((_e548 * 16f) - vec3(12f)) * _e552) + vec3(4f)) * _e556), sqrt(max(_e558, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e561));
        let _e565 = (*B);
        let _e566 = (*S);
        let _e570 = (*B);
        let _e572 = (*B);
        let _e577 = (*B);
        let _e578 = (*S);
        let _e582 = D;
        let _e583 = (*B);
        let _e587 = (*S);
        return mix((_e565 - (((vec3(1f) - (_e566 * 2f)) * _e570) * (vec3(1f) - _e572))), (_e577 + (((_e578 * 2f) - vec3(1f)) * (_e582 - _e583))), step(vec3(0.5f), _e587));
    }
    let _e591 = (*m_2);
    if (_e591 == 5i) {
        let _e593 = (*B);
        let _e595 = (*S);
        let _e597 = (*B);
        let _e601 = (*S);
        let _e607 = (*S);
        return mix(((_e593 * 2f) * _e595), (vec3(1f) - (((vec3(1f) - _e597) * 2f) * (vec3(1f) - _e601))), step(vec3(0.5f), _e607));
    }
    let _e611 = (*m_2);
    if (_e611 == 6i) {
        let _e613 = (*B);
        let _e614 = (*S);
        return min(_e613, _e614);
    }
    let _e616 = (*m_2);
    if (_e616 == 7i) {
        let _e618 = (*B);
        let _e619 = (*S);
        return max(_e618, _e619);
    }
    let _e621 = (*m_2);
    if (_e621 == 8i) {
        let _e623 = (*B);
        let _e624 = (*S);
        return min((_e623 / max((vec3(1f) - _e624), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e630 = (*m_2);
    if (_e630 == 9i) {
        let _e632 = (*B);
        let _e635 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e632) / max(_e635, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e641 = (*m_2);
    if (_e641 == 10i) {
        let _e643 = (*B);
        let _e644 = (*S);
        return abs((_e643 - _e644));
    }
    let _e647 = (*m_2);
    if (_e647 == 11i) {
        let _e649 = (*B);
        let _e650 = (*S);
        let _e652 = (*B);
        let _e654 = (*S);
        return ((_e649 + _e650) - ((_e652 * 2f) * _e654));
    }
    let _e657 = (*m_2);
    if (_e657 == 12i) {
        let _e659 = (*B);
        let _e660 = (*S);
        return min((_e659 + _e660), vec3<f32>(1f, 1f, 1f));
    }
    let _e663 = (*m_2);
    if (_e663 == 13i) {
        let _e665 = (*B);
        param_153 = _e665;
        let _e666 = lyLum_u0028_vf3_u003b((&param_153));
        let _e667 = (*S);
        param_154 = _e667;
        param_155 = _e666;
        let _e668 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_154), (&param_155));
        return _e668;
    }
    let _e669 = (*m_2);
    if (_e669 == 14i) {
        let _e671 = (*S);
        param_156 = _e671;
        let _e672 = lyLum_u0028_vf3_u003b((&param_156));
        let _e673 = (*B);
        param_157 = _e673;
        param_158 = _e672;
        let _e674 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_157), (&param_158));
        return _e674;
    }
    let _e675 = (*S);
    return _e675;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_11: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e503 = (*i_11);
    if (_e503 == 0i) {
        let _e505 = (*uv_6);
        let _e506 = (*lod_6);
        let _e507 = textureSampleLevel(T_ly0_, sDust, _e505, _e506);
        return _e507;
    }
    let _e508 = (*i_11);
    if (_e508 == 1i) {
        let _e510 = (*uv_6);
        let _e511 = (*lod_6);
        let _e512 = textureSampleLevel(T_ly1_, sDust, _e510, _e511);
        return _e512;
    }
    let _e513 = (*i_11);
    if (_e513 == 2i) {
        let _e515 = (*uv_6);
        let _e516 = (*lod_6);
        let _e517 = textureSampleLevel(T_ly2_, sDust, _e515, _e516);
        return _e517;
    }
    let _e518 = (*uv_6);
    let _e519 = (*lod_6);
    let _e520 = textureSampleLevel(T_ly3_, sDust, _e518, _e519);
    return _e520;
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e503 = (*r_3);
    (*r_3) = clamp(_e503, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e505 = (*r_3);
    l_5 = dot(_e505, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e507 = l_5;
    let _e509 = (*r_3);
    let _e510 = l_5;
    let _e513 = (*k_2);
    return clamp((vec3(_e507) + ((_e509 - vec3(_e510)) * _e513)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e504 = (*y_4);
    l_6 = log2((max(_e504, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e509 = l_6;
    let _e510 = (*contrast);
    y2_ = (exp2((_e509 * _e510)) * 0.18f);
    let _e514 = y2_;
    return (max((_e514 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_8: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    let _e502 = (*e_8);
    let _e503 = (*k_3);
    let _e504 = (*e_8);
    return (_e502 / (vec3(1f) + (_e504 * _e503)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e502 = (*y_5);
    let _e503 = (*k_4);
    let _e504 = (*y_5);
    return (_e502 / (vec3(1f) - (clamp(_e504, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e503)));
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

    let _e556 = (*c_15);
    param_159 = clamp(_e556, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e558 = s2l_u0028_vf3_u003b((&param_159));
    B_1 = _e558;
    let _e559 = (*S_1);
    param_160 = clamp(_e559, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e561 = s2l_u0028_vf3_u003b((&param_160));
    T = _e561;
    let _e562 = (*mode);
    let _e564 = (*mode);
    if ((_e562 == 15i) || (_e564 == 16i)) {
        let _e567 = (*mode);
        k_5 = select(0.55f, 0.82f, (_e567 == 15i));
        let _e570 = B_1;
        param_161 = _e570;
        let _e571 = k_5;
        param_162 = _e571;
        let _e572 = deExpand_u0028_vf3_u003b_f1_u003b((&param_161), (&param_162));
        let _e574 = (*Dp)[2u];
        let _e577 = T;
        param_163 = _e577;
        let _e578 = k_5;
        param_164 = _e578;
        let _e579 = deExpand_u0028_vf3_u003b_f1_u003b((&param_163), (&param_164));
        let _e581 = (*Dp)[1u];
        let _e584 = (*w_2);
        E = ((_e572 * exp2(_e574)) + ((_e579 * exp2(_e581)) * _e584));
        let _e587 = E;
        param_165 = _e587;
        let _e588 = k_5;
        param_166 = _e588;
        let _e589 = deCompress_u0028_vf3_u003b_f1_u003b((&param_165), (&param_166));
        let _e590 = (*mode);
        param_167 = _e589;
        param_168 = select(1.2544f, 1.12f, (_e590 == 15i));
        let _e593 = dePrint_u0028_vf3_u003b_f1_u003b((&param_167), (&param_168));
        r_4 = _e593;
        let _e594 = (*mode);
        let _e597 = r_4;
        param_169 = _e597;
        param_170 = select(1.232f, 1.12f, (_e594 == 15i));
        let _e598 = deSat_u0028_vf3_u003b_f1_u003b((&param_169), (&param_170));
        r_4 = _e598;
    } else {
        let _e599 = (*mode);
        if (_e599 == 22i) {
            k_6 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e601 = T;
            param_171 = _e601;
            let _e602 = k_6;
            param_172 = _e602;
            let _e603 = deExpand_u0028_vf3_u003b_f1_u003b((&param_171), (&param_172));
            let _e604 = (*w_2);
            Ti = (_e603 * _e604);
            let _e606 = B_1;
            param_173 = _e606;
            let _e607 = k_6;
            param_174 = _e607;
            let _e608 = deExpand_u0028_vf3_u003b_f1_u003b((&param_173), (&param_174));
            let _e610 = (*Dp)[2u];
            let _e614 = Ti;
            let _e616 = (*Dp)[1u];
            inside = ((_e608 * exp2((-2f + _e610))) + (_e614 * exp2((-0.25f + _e616))));
            let _e621 = sky;
            param_175 = _e621;
            let _e622 = k_6;
            param_176 = _e622;
            let _e623 = deExpand_u0028_vf3_u003b_f1_u003b((&param_175), (&param_176));
            let _e624 = Ti;
            let _e626 = (*Dp)[1u];
            outside = (_e623 + (_e624 * exp2((-2.5f + _e626))));
            let _e631 = outside;
            let _e632 = inside;
            let _e633 = (*pm);
            E_1 = mix(_e631, _e632, vec3(clamp(_e633, 0f, 1f)));
            let _e637 = E_1;
            param_177 = _e637;
            let _e638 = k_6;
            param_178 = _e638;
            let _e639 = deCompress_u0028_vf3_u003b_f1_u003b((&param_177), (&param_178));
            param_179 = _e639;
            param_180 = 1.15f;
            let _e640 = dePrint_u0028_vf3_u003b_f1_u003b((&param_179), (&param_180));
            param_181 = _e640;
            param_182 = 1.1f;
            let _e641 = deSat_u0028_vf3_u003b_f1_u003b((&param_181), (&param_182));
            r_4 = _e641;
        } else {
            let _e642 = (*mode);
            if (_e642 == 17i) {
                let _e644 = B_1;
                let _e645 = T;
                let _e647 = (*Dp)[1u];
                let _e654 = (*w_2);
                r_4 = (_e644 * (vec3(1f) + ((clamp((_e645 * exp2((_e647 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e654)));
                let _e659 = r_4;
                param_183 = clamp(_e659, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_184 = 1.064f;
                let _e661 = dePrint_u0028_vf3_u003b_f1_u003b((&param_183), (&param_184));
                param_185 = _e661;
                param_186 = 1.12f;
                let _e662 = deSat_u0028_vf3_u003b_f1_u003b((&param_185), (&param_186));
                r_4 = _e662;
            } else {
                let _e663 = (*mode);
                if (_e663 == 18i) {
                    let _e665 = B_1;
                    let _e667 = T;
                    let _e669 = B_1;
                    let _e670 = T;
                    H = (((_e665 * 2f) * _e667) / max((_e669 + _e670), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e674 = B_1;
                    let _e675 = H;
                    let _e676 = (*w_2);
                    param_187 = mix(_e674, _e675, vec3(_e676));
                    param_188 = 1.12f;
                    let _e679 = dePrint_u0028_vf3_u003b_f1_u003b((&param_187), (&param_188));
                    param_189 = _e679;
                    param_190 = 1.12f;
                    let _e680 = deSat_u0028_vf3_u003b_f1_u003b((&param_189), (&param_190));
                    r_4 = _e680;
                } else {
                    let _e681 = (*c_15);
                    param_191 = _e681;
                    let _e682 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e684 = (*Dp)[2u];
                    b2_ = (_e682 * exp2(_e684));
                    let _e687 = (*S_1);
                    param_192 = clamp(_e687, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e689 = toLin22_u0028_vf3_u003b((&param_192));
                    let _e691 = (*Dp)[1u];
                    t2_ = (_e689 * exp2(_e691));
                    let _e694 = (*mode);
                    if (_e694 == 19i) {
                        let _e696 = b2_;
                        let _e697 = b2_;
                        let _e698 = t2_;
                        let _e701 = (*w_2);
                        r_4 = mix(_e696, ((_e697 + _e698) * 0.5f), vec3(_e701));
                    } else {
                        let _e704 = (*mode);
                        if (_e704 == 20i) {
                            let _e706 = b2_;
                            let _e707 = b2_;
                            let _e708 = t2_;
                            let _e710 = (*w_2);
                            r_4 = mix(_e706, max(_e707, _e708), vec3(_e710));
                        } else {
                            let _e713 = b2_;
                            let _e714 = b2_;
                            let _e715 = t2_;
                            let _e717 = (*w_2);
                            r_4 = mix(_e713, min(_e714, _e715), vec3(_e717));
                        }
                    }
                    let _e720 = r_4;
                    param_193 = _e720;
                    let _e721 = toSrgb22_u0028_vf3_u003b((&param_193));
                    return _e721;
                }
            }
        }
    }
    let _e722 = r_4;
    param_194 = _e722;
    let _e723 = l2s_u0028_vf3_u003b((&param_194));
    return _e723;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_12: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e503 = (*i_12);
    if (_e503 == 0i) {
        let _e505 = (*uv_7);
        let _e506 = (*lod_7);
        let _e507 = textureSampleLevel(T_ly0_, sLin, _e505, _e506);
        return _e507;
    }
    let _e508 = (*i_12);
    if (_e508 == 1i) {
        let _e510 = (*uv_7);
        let _e511 = (*lod_7);
        let _e512 = textureSampleLevel(T_ly1_, sLin, _e510, _e511);
        return _e512;
    }
    let _e513 = (*i_12);
    if (_e513 == 2i) {
        let _e515 = (*uv_7);
        let _e516 = (*lod_7);
        let _e517 = textureSampleLevel(T_ly2_, sLin, _e515, _e516);
        return _e517;
    }
    let _e518 = (*uv_7);
    let _e519 = (*lod_7);
    let _e520 = textureSampleLevel(T_ly3_, sLin, _e518, _e519);
    return _e520;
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

    let _e567 = (*fuvDown_2)[0u];
    let _e569 = (*fuvDown_2)[1u];
    fuv_2 = vec2<f32>(_e567, (1f - _e569));
    let _e575 = unnamed_3.B_LY[0i][0u];
    nl = i32((_e575 + 0.5f));
    i_13 = 0i;
    loop {
        let _e578 = i_13;
        if (_e578 < 4i) {
            let _e580 = i_13;
            let _e581 = nl;
            if (_e580 >= _e581) {
                break;
            }
            let _e583 = i_13;
            let _e587 = unnamed_3.B_LY[(1i + _e583)];
            A = _e587;
            let _e589 = A[3u];
            let _e592 = (*stage);
            if (i32((_e589 + 0.5f)) != _e592) {
                continue;
            }
            let _e595 = A[0u];
            kind = i32((_e595 + 0.5f));
            let _e599 = A[2u];
            mode_1 = i32((_e599 + 0.5f));
            let _e603 = A[1u];
            op = _e603;
            let _e604 = i_13;
            let _e608 = unnamed_3.B_LY[(5i + _e604)];
            Bp = _e608;
            let _e609 = i_13;
            let _e613 = unnamed_3.B_LY[(9i + _e609)];
            Cp = _e613;
            let _e614 = i_13;
            let _e618 = unnamed_3.B_LY[(13i + _e614)];
            Dp_1 = _e618;
            let _e619 = (*c_16);
            Bc = clamp(_e619, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e621 = kind;
            if (_e621 == 0i) {
                let _e623 = Cp;
                sz = _e623.zw;
                let _e625 = fuv_2;
                let _e628 = (*outSize_2);
                let _e630 = Bp;
                let _e632 = (*outSize_2);
                q_4 = (((_e625 - vec2(0.5f)) * _e628) - (_e630.zw * _e632));
                let _e636 = Bp[1u];
                cs = cos(_e636);
                let _e639 = Bp[1u];
                sn = sin(_e639);
                let _e641 = cs;
                let _e643 = q_4[0u];
                let _e645 = sn;
                let _e647 = q_4[1u];
                let _e650 = sn;
                let _e653 = q_4[0u];
                let _e655 = cs;
                let _e657 = q_4[1u];
                q_4 = vec2<f32>(((_e641 * _e643) + (_e645 * _e647)), ((-(_e650) * _e653) + (_e655 * _e657)));
                let _e662 = (*outSize_2)[0u];
                let _e664 = sz[0u];
                let _e667 = (*outSize_2)[1u];
                let _e669 = sz[1u];
                let _e673 = Bp[0u];
                s0_ = (max((_e662 / _e664), (_e667 / _e669)) * _e673);
                let _e675 = q_4;
                let _e676 = s0_;
                let _e679 = Cp;
                let _e682 = sz;
                lp = (((_e675 / vec2(_e676)) * _e679.xy) + (_e682 * 0.5f));
                let _e685 = s0_;
                lod_8 = clamp(log2(max((1f / _e685), 1f)), 0f, 12f);
                let _e690 = lp;
                let _e691 = sz;
                tuv = clamp((_e690 / _e691), vec2(0f), vec2(1f));
                let _e697 = tuv[0u];
                let _e699 = tuv[1u];
                let _e702 = i_13;
                param_195 = _e702;
                param_196 = vec2<f32>(_e697, (1f - _e699));
                let _e703 = lod_8;
                param_197 = _e703;
                let _e704 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                T_1 = _e704;
                let _e706 = lp[0u];
                let _e708 = sz[0u];
                let _e710 = lp[0u];
                let _e714 = lp[1u];
                let _e716 = sz[1u];
                let _e718 = lp[1u];
                e_9 = min(min(_e706, (_e708 - _e710)), min(_e714, (_e716 - _e718)));
                let _e722 = e_9;
                let _e723 = s0_;
                cov = clamp(((_e722 * _e723) + 0.5f), 0f, 1f);
                let _e727 = T_1;
                S_2 = _e727.xyz;
                let _e730 = Dp_1[0u];
                if (_e730 > 0.5f) {
                    let _e732 = S_2;
                    S_2 = vec3(dot(_e732, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e735 = cov;
                let _e737 = T_1[3u];
                a_7 = (_e735 * _e737);
                let _e739 = mode_1;
                if (_e739 >= 15i) {
                    let _e741 = a_7;
                    let _e742 = op;
                    let _e745 = mode_1;
                    param_198 = _e745;
                    let _e746 = (*c_16);
                    param_199 = _e746;
                    let _e747 = S_2;
                    param_200 = _e747;
                    param_201 = clamp((_e741 * _e742), 0f, 1f);
                    let _e748 = Dp_1;
                    param_202 = _e748;
                    let _e749 = (*pm_1);
                    param_203 = _e749;
                    let _e750 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
                    (*c_16) = _e750;
                    continue;
                }
            } else {
                let _e751 = kind;
                if (_e751 == 1i) {
                    let _e753 = (*fuvDown_2);
                    param_204 = _e753;
                    let _e754 = (*outSize_2);
                    param_205 = _e754;
                    let _e756 = Cp[0u];
                    param_206 = _e756;
                    let _e758 = Bp[1u];
                    param_207 = _e758;
                    let _e760 = Bp[3u];
                    param_208 = _e760;
                    let _e762 = Bp[2u];
                    param_209 = _e762;
                    let _e764 = Bp[0u];
                    param_210 = _e764;
                    let _e765 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210));
                    L_8 = _e765;
                    let _e766 = L_8;
                    param_211 = _e766;
                    let _e767 = toSrgb22_u0028_vf3_u003b((&param_211));
                    S_2 = clamp(_e767, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e770 = S_2[0u];
                    let _e772 = S_2[1u];
                    let _e774 = S_2[2u];
                    a_7 = clamp((max(_e770, max(_e772, _e774)) * 2.5f), 0f, 1f);
                } else {
                    let _e779 = kind;
                    if (_e779 == 3i) {
                        let _e781 = (*fuvDown_2);
                        let _e782 = Bp;
                        let _e785 = Bp;
                        let _e788 = i_13;
                        param_212 = _e788;
                        param_213 = ((_e781 - _e782.xy) * _e785.zw);
                        param_214 = 0f;
                        let _e789 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        S_2 = _e789.xyz;
                        a_7 = 1f;
                        let _e791 = mode_1;
                        if (_e791 == 0i) {
                            let _e793 = (*c_16);
                            let _e794 = S_2;
                            let _e795 = op;
                            (*c_16) = mix(_e793, _e794, vec3(clamp(_e795, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e799 = fuv_2;
                        let _e800 = (*outSize_2);
                        let _e803 = (*outSize_2)[0u];
                        let _e805 = (*outSize_2)[1u];
                        let _e809 = i_13;
                        param_215 = _e809;
                        param_216 = ((_e799 * _e800) / vec2(max(_e803, _e805)));
                        let _e810 = (*dustLod);
                        param_217 = _e810;
                        let _e811 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_215), (&param_216), (&param_217));
                        D_1 = _e811;
                        let _e813 = Bp[0u];
                        amt = _e813;
                        let _e814 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e814);
                        let _e816 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e816);
                        let _e819 = D_1[0u];
                        let _e820 = w1_2;
                        let _e823 = D_1[1u];
                        let _e824 = w2_;
                        lt = clamp(((_e819 * _e820) + (_e823 * _e824)), 0f, 1f);
                        let _e829 = D_1[2u];
                        let _e830 = w1_2;
                        let _e833 = D_1[3u];
                        let _e834 = w2_;
                        dk = clamp(((_e829 * _e830) + (_e833 * _e834)), 0f, 1f);
                        let _e838 = (*c_16);
                        let _e839 = mode_1;
                        param_218 = _e839;
                        let _e840 = Bc;
                        param_219 = _e840;
                        param_220 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e841 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_218), (&param_219), (&param_220));
                        let _e842 = lt;
                        let _e843 = amt;
                        let _e847 = op;
                        (*c_16) = mix(_e838, _e841, vec3(clamp(((_e842 * (0.3f + (0.55f * _e843))) * _e847), 0f, 1f)));
                        let _e852 = dk;
                        let _e853 = amt;
                        let _e857 = op;
                        let _e860 = (*c_16);
                        (*c_16) = (_e860 * (1f - ((_e852 * (0.3f + (0.45f * _e853))) * _e857)));
                        continue;
                    }
                }
            }
            let _e862 = (*c_16);
            let _e863 = S_2;
            let _e865 = mode_1;
            param_221 = _e865;
            let _e866 = Bc;
            param_222 = _e866;
            param_223 = clamp(_e863, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e867 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_221), (&param_222), (&param_223));
            let _e868 = a_7;
            let _e869 = op;
            (*c_16) = mix(_e862, _e867, vec3(clamp((_e868 * _e869), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e874 = i_13;
            i_13 = (_e874 + 1i);
        }
    }
    let _e876 = (*c_16);
    return _e876;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e503 = (*v_5)[0u];
    let _e505 = (*v_5)[1u];
    let _e507 = (*v_5)[2u];
    m_3 = max(_e503, max(_e505, _e507));
    let _e510 = m_3;
    if (_e510 <= 1f) {
        let _e512 = (*v_5);
        return _e512;
    }
    let _e513 = (*v_5);
    let _e514 = m_3;
    let _e517 = m_3;
    let _e526 = unnamed_2.B_P[61i];
    return mix((_e513 / vec3(_e514)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e517 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e526)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e510 = unnamed_2.B_P[61i];
    spec = _e510;
    let _e511 = spec;
    if (_e511 <= 0f) {
        let _e513 = (*v_6);
        return _e513;
    }
    let _e515 = (*v_6)[0u];
    let _e517 = (*v_6)[1u];
    let _e519 = (*v_6)[2u];
    m_4 = max(_e515, max(_e517, _e519));
    let _e522 = m_4;
    let _e525 = (*v_6)[0u];
    let _e527 = (*v_6)[2u];
    let _e529 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e522) * smoothstep(0.02f, 0.28f, ((_e525 - _e527) / max(_e529, 0.0001f))));
    let _e534 = w_3;
    if (_e534 <= 0f) {
        let _e536 = (*v_6);
        return _e536;
    }
    let _e537 = spec;
    let _e539 = w_3;
    a_8 = ((2.62f * _e537) * _e539);
    let _e541 = a_8;
    cs_1 = cos(_e541);
    let _e543 = a_8;
    sn_1 = sin(_e543);
    let _e545 = (*v_6);
    let _e546 = cs_1;
    let _e548 = (*v_6);
    let _e550 = sn_1;
    let _e553 = (*v_6);
    let _e556 = cs_1;
    r_5 = (((_e545 * _e546) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e548) * _e550)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e553)) * (1f - _e556)));
    let _e560 = r_5;
    return max(_e560, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_14: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_2: vec3<f32>;
    var param_224: vec3<f32>;
    var param_225: vec3<f32>;

    let _e506 = textureDimensions(T_dz, 0i);
    let _e511 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e506).x)), f32(bitcast<u32>(vec2<i32>(_e511).y))));
    let _e519 = (*p_5);
    let _e520 = px;
    let _e522 = (_e519 + (_e520 * vec2<f32>(1f, 1f)));
    let _e523 = (*i_14);
    let _e527 = vec3<f32>(_e522.x, _e522.y, f32(_e523));
    let _e533 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e527.x, _e527.y), i32(_e527.z), 0f);
    let _e535 = (*p_5);
    let _e536 = px;
    let _e538 = (_e535 + (_e536 * vec2<f32>(-1f, 1f)));
    let _e539 = (*i_14);
    let _e543 = vec3<f32>(_e538.x, _e538.y, f32(_e539));
    let _e549 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e543.x, _e543.y), i32(_e543.z), 0f);
    let _e552 = (*p_5);
    let _e553 = px;
    let _e555 = (_e552 + (_e553 * vec2<f32>(1f, -1f)));
    let _e556 = (*i_14);
    let _e560 = vec3<f32>(_e555.x, _e555.y, f32(_e556));
    let _e566 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e560.x, _e560.y), i32(_e560.z), 0f);
    let _e569 = (*p_5);
    let _e570 = px;
    let _e572 = (_e569 + (_e570 * vec2<f32>(-1f, -1f)));
    let _e573 = (*i_14);
    let _e577 = vec3<f32>(_e572.x, _e572.y, f32(_e573));
    let _e583 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e577.x, _e577.y), i32(_e577.z), 0f);
    s_2 = (((_e533.xyz + _e549.xyz) + _e566.xyz) + _e583.xyz);
    let _e586 = s_2;
    param_224 = (_e586 * 0.25f);
    let _e588 = dzSp_u0028_vf3_u003b((&param_224));
    param_225 = _e588;
    let _e589 = dzc_u0028_vf3_u003b((&param_225));
    return _e589;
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

    let _e547 = (*cIn);
    c_17 = _e547;
    let _e550 = unnamed_2.B_P[50i];
    let _e551 = (_e550 > 0f);
    phi_3644_ = _e551;
    if !(_e551) {
        let _e555 = unnamed_2.B_P[60i];
        phi_3644_ = (_e555 > 0f);
    }
    let _e558 = phi_3644_;
    phi_3652_ = _e558;
    if !(_e558) {
        let _e562 = unnamed_2.B_P[63i];
        phi_3652_ = (_e562 > 0f);
    }
    let _e565 = phi_3652_;
    phi_3660_ = _e565;
    if !(_e565) {
        let _e569 = unnamed_2.B_P[67i];
        phi_3660_ = (_e569 > 0f);
    }
    let _e572 = phi_3660_;
    if !(_e572) {
        let _e574 = c_17;
        return _e574;
    }
    let _e577 = unnamed_2.B_P[50i];
    if (_e577 > 0f) {
        let _e581 = unnamed_2.B_P[51i];
        if (_e581 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e585 = unnamed_2.B_P[51i];
            local_4 = floor((_e585 + 0.5f));
        }
        let _e588 = local_4;
        md = _e588;
        let _e590 = (*fuv_3)[0u];
        let _e592 = (*fuv_3)[1u];
        pp = ((vec2<f32>(_e590, (1f - _e592)) - vec2(0.5f)) * 2f);
        let _e598 = c_17;
        lc0_ = dot(_e598, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e600 = md;
        if (_e600 == 3f) {
            let _e604 = unnamed_2.B_P[52i];
            ta = (_e604 * 0.017453292f);
            let _e606 = pp;
            let _e607 = ta;
            let _e610 = ta;
            let _e616 = unnamed_2.B_P[56i];
            dist_2 = abs((dot(_e606, vec2<f32>(-(sin(_e607)), cos(_e610))) - _e616));
            let _e621 = unnamed_2.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e621);
            let _e623 = hw_1;
            let _e624 = hw_1;
            let _e626 = dist_2;
            m_5 = smoothstep(_e623, (_e624 + 0.5f), _e626);
        } else {
            let _e630 = unnamed_2.B_P[54i];
            if (_e630 > 0f) {
                let _e634 = unnamed_2.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e634);
                let _e636 = fr_1;
                let _e637 = fr_1;
                let _e639 = pp;
                let _e645 = unnamed_2.B_P[54i];
                m_5 = mix(1f, smoothstep(_e636, (_e637 + 0.5f), (length(_e639) * 0.7071f)), _e645);
            }
        }
        let _e649 = unnamed_2.B_P[57i];
        if (_e649 > 0f) {
            let _e651 = lc0_;
            let _e655 = unnamed_2.B_P[57i];
            let _e657 = m_5;
            m_5 = (_e657 * mix(1f, smoothstep(0.15f, 0.75f, _e651), _e655));
        } else {
            let _e661 = unnamed_2.B_P[57i];
            if (_e661 < 0f) {
                let _e663 = lc0_;
                let _e668 = unnamed_2.B_P[57i];
                let _e671 = m_5;
                m_5 = (_e671 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e663)), -(_e668)));
            }
        }
        let _e673 = m_5;
        t_1 = (clamp(_e673, 0f, 1f) * 3f);
        let _e676 = t_1;
        if (_e676 <= 1f) {
            let _e678 = c_17;
            let _e679 = (*uv_8);
            param_226 = _e679;
            param_227 = 0u;
            let _e680 = dzL_u0028_vf2_u003b_u1_u003b((&param_226), (&param_227));
            let _e681 = t_1;
            bl = mix(_e678, _e680, vec3(_e681));
        } else {
            let _e684 = t_1;
            if (_e684 <= 2f) {
                let _e686 = (*uv_8);
                param_228 = _e686;
                param_229 = 0u;
                let _e687 = dzL_u0028_vf2_u003b_u1_u003b((&param_228), (&param_229));
                let _e688 = (*uv_8);
                param_230 = _e688;
                param_231 = 1u;
                let _e689 = dzL_u0028_vf2_u003b_u1_u003b((&param_230), (&param_231));
                let _e690 = t_1;
                bl = mix(_e687, _e689, vec3((_e690 - 1f)));
            } else {
                let _e694 = (*uv_8);
                param_232 = _e694;
                param_233 = 1u;
                let _e695 = dzL_u0028_vf2_u003b_u1_u003b((&param_232), (&param_233));
                let _e696 = (*uv_8);
                param_234 = _e696;
                param_235 = 2u;
                let _e697 = dzL_u0028_vf2_u003b_u1_u003b((&param_234), (&param_235));
                let _e698 = t_1;
                bl = mix(_e695, _e697, vec3((_e698 - 2f)));
            }
        }
        let _e702 = t_1;
        tw = min(_e702, 1f);
        let _e704 = md;
        if (_e704 == 2f) {
            let _e706 = bl;
            let _e707 = c_17;
            let _e710 = bl;
            let _e718 = tw;
            bl = mix(_e706, (vec3(1f) - ((vec3(1f) - _e707) * (vec3(1f) - clamp((_e710 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e718)));
        }
        let _e724 = unnamed_2.B_P[53i];
        if (_e724 > 0f) {
            let _e726 = bl;
            let _e729 = unnamed_2.B_P[53i];
            let _e732 = bl;
            let _e736 = tw;
            let _e738 = bl;
            bl = (_e738 + ((((_e726 * _e729) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e732, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e736));
        }
        let _e742 = unnamed_2.B_P[58i];
        if (_e742 > 0f) {
            let _e746 = unnamed_2.B_P[59i];
            param_236 = (_e746 / 360f);
            let _e748 = hue2rgb_u0028_f1_u003b((&param_236));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e748, vec3(0.6f));
            let _e751 = tc;
            let _e753 = tc;
            tc = (_e753 / vec3(dot(_e751, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e756 = bl;
            let _e757 = bl;
            let _e759 = tc;
            let _e763 = unnamed_2.B_P[58i];
            let _e765 = tw;
            bl = mix(_e756, (_e759 * dot(_e757, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e763 * 0.85f) * _e765)));
        }
        let _e769 = bl;
        c_17 = _e769;
    }
    let _e772 = unnamed_2.B_P[60i];
    if (_e772 > 0f) {
        let _e774 = (*uv_8);
        param_237 = _e774;
        param_238 = 5u;
        let _e775 = dzL_u0028_vf2_u003b_u1_u003b((&param_237), (&param_238));
        bw = _e775;
        let _e776 = bw;
        lw = dot(_e776, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e778 = bw;
        let _e779 = lw;
        let _e784 = unnamed_2.B_P[60i];
        let _e787 = bw;
        let _e788 = bw;
        let _e792 = unnamed_2.B_P[60i];
        let _e796 = c_17;
        c_17 = (_e796 + ((((_e778 - vec3(_e779)) * _e784) * 1.1f) + (((_e787 * _e788) * _e792) * 0.1f)));
    }
    let _e800 = unnamed_2.B_P[63i];
    if (_e800 > 0f) {
        let _e804 = unnamed_2.B_P[65i];
        if (_e804 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e808 = unnamed_2.B_P[65i];
            local_5 = floor((_e808 + 0.5f));
        }
        let _e811 = local_5;
        gm_1 = _e811;
        let _e812 = (*uv_8);
        param_239 = _e812;
        param_240 = 3u;
        let _e813 = dzL_u0028_vf2_u003b_u1_u003b((&param_239), (&param_240));
        gb = _e813;
        let _e814 = gb;
        gl2_1 = dot(_e814, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e818 = unnamed_2.B_P[63i];
        g = _e818;
        let _e819 = gm_1;
        if (_e819 == 2f) {
            let _e821 = c_17;
            let _e822 = c_17;
            let _e825 = gb;
            let _e833 = g;
            c_17 = mix(_e821, (vec3(1f) - ((vec3(1f) - _e822) * (vec3(1f) - clamp((_e825 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e833 * 0.85f)));
            let _e837 = c_17;
            let _e838 = gb;
            let _e839 = g;
            c_17 = mix(_e837, _e838, vec3((_e839 * 0.22f)));
            let _e843 = c_17;
            let _e847 = g;
            let _e849 = c_17;
            c_17 = (_e849 + (((vec3(1f) - _e843) * 0.05f) * _e847));
        } else {
            let _e851 = gb;
            let _e852 = gl2_1;
            gc = (_e851 * smoothstep(0.2f, 0.85f, _e852));
            let _e855 = gm_1;
            if (_e855 == 3f) {
                let _e859 = unnamed_2.B_P[66i];
                param_241 = (_e859 / 360f);
                let _e861 = hue2rgb_u0028_f1_u003b((&param_241));
                tc_1 = _e861;
                let _e862 = gc;
                let _e863 = tc_1;
                let _e864 = gl2_1;
                gc = mix(_e862, ((_e863 * smoothstep(0.12f, 0.8f, _e864)) * 1.1f), vec3(0.8f));
            }
            let _e870 = c_17;
            let _e873 = gc;
            let _e874 = g;
            c_17 = (vec3(1f) - ((vec3(1f) - _e870) * (vec3(1f) - clamp((_e873 * _e874), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e882 = c_17;
            let _e883 = gb;
            let _e884 = g;
            c_17 = mix(_e882, _e883, vec3((_e884 * 0.15f)));
        }
    }
    let _e890 = unnamed_2.B_P[67i];
    if (_e890 > 0f) {
        let _e892 = (*uv_8);
        param_242 = _e892;
        param_243 = 4u;
        let _e893 = dzL_u0028_vf2_u003b_u1_u003b((&param_242), (&param_243));
        hb = _e893;
        let _e896 = unnamed_2.B_P[69i];
        param_244 = (_e896 / 360f);
        let _e898 = hue2rgb_u0028_f1_u003b((&param_244));
        let _e899 = hb;
        let _e908 = unnamed_2.B_P[67i];
        let _e911 = c_17;
        c_17 = (_e911 + (((_e898 * (1f - exp((-(dot(_e899, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e908) * 0.95f));
    }
    let _e914 = c_17[0u];
    let _e916 = c_17[1u];
    let _e918 = c_17[2u];
    mxc = max(_e914, max(_e916, _e918));
    let _e921 = mxc;
    if (_e921 > 1.3f) {
        let _e923 = mxc;
        let _e925 = c_17;
        c_17 = (_e925 * (1.3f / _e923));
    }
    let _e927 = c_17;
    return max(_e927, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_18: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_3: vec3<f32>;

    let _e506 = unnamed.FULL[2u];
    if (_e506 == 0u) {
        let _e508 = (*c_18);
        return _e508;
    }
    let _e509 = (*c_18);
    a_9 = abs(_e509.xyz);
    let _e512 = (*c_18);
    let _e515 = a_9;
    let _e521 = a_9;
    let _e524 = a_9;
    l_7 = (sign(_e512.xyz) * select(pow(((_e515 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e521 / vec3(12.92f)), (_e524 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e528 = l_7;
    let _e530 = l_7;
    let _e532 = l_7;
    s_3 = vec3<f32>(dot(_e528, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e530, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e532, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e535 = s_3;
    a_9 = abs(_e535);
    let _e537 = s_3;
    let _e539 = a_9;
    let _e544 = a_9;
    let _e546 = a_9;
    let _e549 = (sign(_e537) * select(((pow(_e539, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e544 * 12.92f), (_e546 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e551 = (*c_18)[3u];
    return vec4<f32>(_e549.x, _e549.y, _e549.z, _e551);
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

    let _e516 = unnamed_2.B_P[62i];
    if (_e516 <= 0f) {
        let _e518 = (*base);
        return _e518;
    }
    let _e519 = (*fuv_4);
    dv = (_e519 - vec2(0.5f));
    let _e522 = dv;
    dl_1 = length(_e522);
    let _e524 = dv;
    let _e525 = dl_1;
    let _e531 = unnamed_2.B_P[62i];
    sh = (((_e524 * (0.35f + (1.5f * _e525))) * _e531) * 0.03f);
    let _e534 = sh;
    let _e535 = (*outSize_3);
    dp = (_e534 * _e535);
    let _e538 = (*mv)[0u];
    let _e540 = dp[0u];
    let _e543 = (*mv)[1u];
    let _e545 = dp[1u];
    let _e549 = (*mv)[2u];
    let _e551 = dp[0u];
    let _e554 = (*mv)[3u];
    let _e556 = dp[1u];
    let _e560 = (*size_2);
    du = (vec2<f32>(((_e538 * _e540) + (_e543 * _e545)), ((_e549 * _e551) + (_e554 * _e556))) / _e560);
    let _e562 = (*base);
    ab = _e562;
    let _e563 = (*uv_9);
    let _e564 = du;
    let _e566 = textureSampleLevel(T_src, sLin, (_e563 + _e564), 0f);
    param_245 = _e566;
    let _e567 = srcFix_u0028_vf4_u003b((&param_245));
    ab[0u] = clamp(_e567.x, 0f, 1f);
    let _e571 = (*uv_9);
    let _e572 = du;
    let _e574 = textureSampleLevel(T_src, sLin, (_e571 - _e572), 0f);
    param_246 = _e574;
    let _e575 = srcFix_u0028_vf4_u003b((&param_246));
    ab[2u] = clamp(_e575.z, 0f, 1f);
    let _e579 = ab;
    return _e579;
}

fn srgb2p3_u0028_vf3_u003b(c_19: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_8: vec3<f32>;
    var param_247: vec3<f32>;
    var p_6: vec3<f32>;
    var param_248: f32;
    var param_249: f32;
    var param_250: f32;

    let _e507 = (*c_19);
    param_247 = _e507;
    let _e508 = s2lx_u0028_vf3_u003b((&param_247));
    l_8 = _e508;
    let _e509 = l_8;
    let _e511 = l_8;
    let _e513 = l_8;
    p_6 = vec3<f32>(dot(_e509, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e511, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e513, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e517 = p_6[0u];
    param_248 = clamp(_e517, 0f, 1f);
    let _e519 = l2s1_u0028_f1_u003b((&param_248));
    let _e521 = p_6[1u];
    param_249 = clamp(_e521, 0f, 1f);
    let _e523 = l2s1_u0028_f1_u003b((&param_249));
    let _e525 = p_6[2u];
    param_250 = clamp(_e525, 0f, 1f);
    let _e527 = l2s1_u0028_f1_u003b((&param_250));
    return vec3<f32>(_e519, _e523, _e527);
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_10: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e504 = (*x_10);
    let _e505 = (*e0_);
    let _e507 = (*e1_1);
    let _e508 = (*e0_);
    t_2 = clamp(((_e504 - _e505) / (_e507 - _e508)), 0f, 1f);
    let _e512 = t_2;
    let _e513 = t_2;
    let _e515 = t_2;
    return ((_e512 * _e513) * (3f - (2f * _e515)));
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

    let _e515 = (*cv)[0u];
    let _e518 = (*dO)[0u];
    let _e522 = (*cv)[1u];
    let _e525 = (*dO)[1u];
    de = min(((0.5f * _e515) - abs(_e518)), ((0.5f * _e522) - abs(_e525)));
    let _e529 = (*zoom);
    let _e531 = (*zoom);
    param_251 = (0.7f / _e529);
    param_252 = (1.5f / _e531);
    let _e533 = de;
    param_253 = _e533;
    let _e534 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_251), (&param_252), (&param_253));
    ln = (1f - _e534);
    let _e536 = (*fr_2);
    param_254 = 0.18f;
    param_255 = 0.38f;
    param_256 = dot(_e536.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e539 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_254), (&param_255), (&param_256));
    dk_1 = (1f - _e539);
    let _e541 = (*fr_2);
    let _e543 = ln;
    let _e544 = dk_1;
    c_20 = mix(_e541.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e543 * _e544) * 0.9f)));
    let _e549 = c_20;
    let _e551 = (*fr_2)[3u];
    return vec4<f32>(_e549.x, _e549.y, _e549.z, _e551);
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

    let _e514 = (*h_4);
    texel = (_e514 / 36f);
    let _e516 = texel;
    if !((_e516 > 0f)) {
        return 0f;
    }
    let _e520 = (*q_5)[0u];
    let _e521 = texel;
    tx = (_e520 / _e521);
    let _e524 = (*q_5)[1u];
    let _e525 = texel;
    ty_1 = (_e524 / _e525);
    let _e527 = (*row);
    if (_e527 == 0i) {
        let _e530 = (*tw4_)[0u];
        local_6 = _e530;
    } else {
        let _e531 = (*row);
        if (_e531 == 1i) {
            let _e534 = (*tw4_)[1u];
            local_7 = _e534;
        } else {
            let _e535 = (*row);
            if (_e535 == 2i) {
                let _e538 = (*tw4_)[2u];
                local_8 = _e538;
            } else {
                let _e540 = (*tw4_)[3u];
                local_8 = _e540;
            }
            let _e541 = local_8;
            local_7 = _e541;
        }
        let _e542 = local_7;
        local_6 = _e542;
    }
    let _e543 = local_6;
    tw_1 = _e543;
    let _e544 = tx;
    let _e546 = tx;
    let _e547 = tw_1;
    let _e550 = ty_1;
    let _e553 = ty_1;
    if ((((_e544 < 0f) || (_e546 > _e547)) || (_e550 < -14f)) || (_e553 > 48f)) {
        return 0f;
    }
    let _e556 = texel;
    let _e557 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e556 * _e557), 0.000001f))), 0f);
    let _e563 = tx;
    let _e565 = (*row);
    let _e569 = ty_1;
    tuv_1 = vec2<f32>((_e563 / 4096f), ((((f32(_e565) * 64f) + 50f) - _e569) / 256f));
    let _e573 = tuv_1;
    let _e574 = lod_9;
    let _e575 = textureSampleLevel(T_frTex, frTxtSmp, _e573, _e574);
    return _e575.x;
}

fn fr_hash12_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e503 = (*p_7)[0u];
    let _e505 = (*p_7)[1u];
    let _e507 = (*p_7)[0u];
    p3_1 = fract((vec3<f32>(_e503, _e505, _e507) * 0.1031f));
    let _e511 = p3_1;
    let _e512 = p3_1;
    let _e517 = p3_1;
    p3_1 = (_e517 + vec3(dot(_e511, (_e512.yzx + vec3(33.33f)))));
    let _e521 = p3_1[0u];
    let _e523 = p3_1[1u];
    let _e526 = p3_1[2u];
    return fract(((_e521 + _e523) * _e526));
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

    let _e509 = (*p_8);
    i_15 = floor(_e509);
    let _e511 = (*p_8);
    f_5 = fract(_e511);
    let _e513 = f_5;
    let _e514 = f_5;
    let _e516 = f_5;
    f_5 = ((_e513 * _e514) * (vec2(3f) - (_e516 * 2f)));
    let _e521 = i_15;
    param_257 = _e521;
    let _e522 = fr_hash12_u0028_vf2_u003b((&param_257));
    let _e523 = i_15;
    param_258 = (_e523 + vec2<f32>(1f, 0f));
    let _e525 = fr_hash12_u0028_vf2_u003b((&param_258));
    let _e527 = f_5[0u];
    a_10 = mix(_e522, _e525, _e527);
    let _e529 = i_15;
    param_259 = (_e529 + vec2<f32>(0f, 1f));
    let _e531 = fr_hash12_u0028_vf2_u003b((&param_259));
    let _e532 = i_15;
    param_260 = (_e532 + vec2<f32>(1f, 1f));
    let _e534 = fr_hash12_u0028_vf2_u003b((&param_260));
    let _e536 = f_5[0u];
    b_5 = mix(_e531, _e534, _e536);
    let _e538 = a_10;
    let _e539 = b_5;
    let _e541 = f_5[1u];
    return mix(_e538, _e539, _e541);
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
        let _e505 = k_7;
        if (_e505 < 5i) {
            let _e507 = a_11;
            let _e508 = (*p_9);
            param_261 = _e508;
            let _e509 = frN_u0028_vf2_u003b((&param_261));
            let _e511 = s_4;
            s_4 = (_e511 + (_e507 * _e509));
            let _e513 = (*p_9);
            (*p_9) = ((_e513 * 2.03f) + vec2(17.3f));
            let _e517 = a_11;
            a_11 = (_e517 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e519 = k_7;
            k_7 = (_e519 + 1i);
        }
    }
    let _e521 = s_4;
    return (_e521 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_21: ptr<function, vec3<f32>>) {
    var n_2: f32;

    let _e505 = (*A_1);
    let _e506 = (*a_12);
    let _e508 = (*A_1);
    let _e509 = (*a_12);
    n_2 = ((_e505 + _e506) - (_e508 * _e509));
    let _e512 = (*C);
    let _e513 = (*A_1);
    let _e515 = (*a_12);
    let _e518 = (*c_21);
    let _e519 = (*a_12);
    let _e522 = n_2;
    (*C) = ((((_e512 * _e513) * (1f - _e515)) + (_e518 * _e519)) / vec3(max(_e522, 0.0001f)));
    let _e526 = n_2;
    (*A_1) = _e526;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_8: ptr<function, f32>) -> f32 {
    var param_262: vec2<f32>;

    let _e503 = (*seed_2);
    let _e505 = (*k_8);
    let _e508 = (*k_8);
    param_262 = vec2<f32>(((_e503 * 0.731f) + (_e505 * 7.13f)), (_e508 + 1.7f));
    let _e511 = fr_hash12_u0028_vf2_u003b((&param_262));
    return _e511;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_10: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e504 = (*p_10);
    let _e506 = (*hp);
    let _e508 = (*r_6);
    q_6 = ((abs(_e504) - _e506) + vec2(_e508));
    let _e511 = q_6;
    let _e515 = q_6[0u];
    let _e517 = q_6[1u];
    let _e521 = (*r_6);
    return ((length(max(_e511, vec2<f32>(0f, 0f))) + min(max(_e515, _e517), 0f)) - _e521);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_11: vec3<f32>;

    let _e502 = (*h_5);
    p_11 = (abs(((fract((vec3(_e502) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e512 = p_11;
    return clamp(_e512, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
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

    let _e895 = (*zoom_2);
    aa = (0.8f / _e895);
    let _e897 = (*dO_1);
    let _e898 = (*cen_1);
    p_12 = (_e897 - _e898);
    let _e902 = unnamed_2.B_P[89i];
    seed_3 = (_e902 * 13.17f);
    let _e906 = unnamed_2.B_P[85i];
    lum = _e906;
    let _e907 = lum;
    let _e914 = unnamed_2.B_P[84i];
    chroma = ((1f - abs(((2f * _e907) - 1f))) * _e914);
    let _e916 = lum;
    let _e918 = chroma;
    let _e921 = unnamed_2.B_P[83i];
    param_263 = (_e921 / 360f);
    let _e923 = fr_hue2rgb_u0028_f1_u003b((&param_263));
    col_1 = clamp((vec3(_e916) + ((_e923 - vec3(0.5f)) * _e918)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e930 = (*hp_1)[0u];
    let _e932 = (*hp_1)[1u];
    mh = min(_e930, _e932);
    let _e936 = unnamed_2.B_P[86i];
    let _e938 = mh;
    rr = ((_e936 * 0.35f) * _e938);
    let _e942 = unnamed_2.B_P[88i];
    rough = _e942;
    let _e943 = p_12;
    param_264 = _e943;
    let _e944 = (*hp_1);
    param_265 = _e944;
    let _e945 = rr;
    param_266 = _e945;
    let _e946 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_264), (&param_265), (&param_266));
    sd = _e946;
    let _e947 = aa;
    param_267 = -(_e947);
    let _e949 = aa;
    param_268 = _e949;
    let _e950 = sd;
    param_269 = _e950;
    let _e951 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_267), (&param_268), (&param_269));
    cov_1 = (1f - _e951);
    let _e953 = col_1;
    fc = _e953;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e954 = p_12;
    let _e955 = (*T_2);
    param_270 = (_e954 + vec2<f32>(0f, (_e955 * 0.1f)));
    let _e959 = (*hp_1);
    param_271 = _e959;
    let _e960 = rr;
    param_272 = _e960;
    let _e961 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
    sdS = _e961;
    let _e964 = unnamed_2.B_P[87i];
    let _e966 = sdS;
    let _e969 = (*T_2);
    shadow = ((_e964 * 0.6f) * exp((-(max(_e966, 0f)) / max((_e969 * 0.28f), 1f))));
    let _e975 = (*st_1);
    if (_e975 == 1i) {
        let _e977 = shadow;
        let _e979 = fc;
        fc = (_e979 * (1f - _e977));
    } else {
        let _e981 = (*st_1);
        if (_e981 == 2i) {
            let _e983 = (*T_2);
            tt_3 = (_e983 * 0.85f);
            let _e985 = sd;
            let _e988 = tt_3;
            let _e995 = fc;
            fc = (_e995 * (1f - (0.22f * exp((-(max(_e985, 0f)) / max((_e988 * 0.018f), 1f))))));
            let _e997 = shadow;
            let _e999 = fc;
            fc = (_e999 * (1f - _e997));
        } else {
            let _e1001 = (*st_1);
            if (_e1001 == 3i) {
                let _e1003 = (*T_2);
                tt_4 = (_e1003 * 1.7f);
                let _e1005 = p_12;
                let _e1007 = (*hp_1);
                qq = (abs(_e1005) - _e1007);
                let _e1010 = qq[0u];
                let _e1012 = qq[1u];
                if (_e1010 > _e1012) {
                    let _e1015 = p_12[0u];
                    local_9 = vec2<f32>(sign(_e1015), 0f);
                } else {
                    let _e1019 = p_12[1u];
                    local_9 = vec2<f32>(0f, sign(_e1019));
                }
                let _e1022 = local_9;
                nrm = _e1022;
                let _e1023 = nrm;
                shade = dot(_e1023, vec2<f32>(-0.7071f, 0.7071f));
                let _e1025 = tt_4;
                bw_1 = (_e1025 * 0.085f);
                let _e1027 = bw_1;
                let _e1028 = aa;
                let _e1030 = bw_1;
                let _e1031 = aa;
                param_273 = (_e1027 - _e1028);
                param_274 = (_e1030 + _e1031);
                let _e1033 = sd;
                param_275 = _e1033;
                let _e1034 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                let _e1036 = sd;
                ring = ((1f - _e1034) * step(0f, _e1036));
                let _e1039 = fc;
                let _e1040 = shade;
                let _e1044 = shade;
                lit = clamp(((_e1039 * (1f + (0.16f * _e1040))) + vec3((0.04f * _e1044))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1049 = fc;
                let _e1050 = lit;
                let _e1051 = ring;
                fc = mix(_e1049, _e1050, vec3(_e1051));
                let _e1054 = sd;
                let _e1057 = tt_4;
                let _e1064 = fc;
                fc = (_e1064 * (1f - (0.28f * exp((-(max(_e1054, 0f)) / max((_e1057 * 0.01f), 0.9f))))));
                let _e1066 = shadow;
                let _e1069 = fc;
                fc = (_e1069 * (1f - (_e1066 * 0.8f)));
            } else {
                let _e1071 = (*st_1);
                if (_e1071 == 4i) {
                    let _e1073 = mh;
                    let _e1077 = unnamed_2.B_P[86i];
                    let _e1079 = mh;
                    r4_ = ((0.018f * _e1073) + ((_e1077 * 0.3f) * _e1079));
                    let _e1082 = p_12;
                    param_276 = _e1082;
                    let _e1083 = (*hp_1);
                    param_277 = _e1083;
                    let _e1084 = r4_;
                    param_278 = _e1084;
                    let _e1085 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_276), (&param_277), (&param_278));
                    sd = _e1085;
                    let _e1086 = aa;
                    param_279 = -(_e1086);
                    let _e1088 = aa;
                    param_280 = _e1088;
                    let _e1089 = sd;
                    param_281 = _e1089;
                    let _e1090 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_279), (&param_280), (&param_281));
                    cov_1 = (1f - _e1090);
                    let _e1092 = p_12;
                    let _e1093 = (*T_2);
                    param_282 = (_e1092 + vec2<f32>(0f, (_e1093 * 0.1f)));
                    let _e1097 = (*hp_1);
                    param_283 = _e1097;
                    let _e1098 = r4_;
                    param_284 = _e1098;
                    let _e1099 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                    sdS = _e1099;
                    let _e1100 = sd;
                    let _e1103 = (*T_2);
                    let _e1110 = fc;
                    fc = (_e1110 * (1f - (0.2f * exp((-(max(_e1100, 0f)) / max((_e1103 * 0.02f), 1f))))));
                    let _e1114 = unnamed_2.B_P[87i];
                    let _e1116 = sdS;
                    let _e1119 = (*T_2);
                    let _e1126 = fc;
                    fc = (_e1126 * (1f - ((_e1114 * 0.6f) * exp((-(max(_e1116, 0f)) / max((_e1119 * 0.28f), 1f))))));
                } else {
                    let _e1128 = (*st_1);
                    if (_e1128 == 5i) {
                        let _e1130 = rr;
                        let _e1132 = p_12;
                        param_285 = _e1132;
                        let _e1133 = (*hp_1);
                        param_286 = _e1133;
                        param_287 = (_e1130 * 0.5f);
                        let _e1134 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                        sd = _e1134;
                        let _e1135 = aa;
                        param_288 = -(_e1135);
                        let _e1137 = aa;
                        param_289 = _e1137;
                        let _e1138 = sd;
                        param_290 = _e1138;
                        let _e1139 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_288), (&param_289), (&param_290));
                        cov_1 = (1f - _e1139);
                        let _e1141 = p_12;
                        let _e1142 = (*T_2);
                        let _e1144 = (*T_2);
                        param_291 = (_e1141 + vec2<f32>((_e1142 * 0.04f), (_e1144 * 0.1f)));
                        let _e1148 = (*hp_1);
                        param_292 = _e1148;
                        param_293 = 0f;
                        let _e1149 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_291), (&param_292), (&param_293));
                        sdW = _e1149;
                        let _e1152 = unnamed_2.B_P[87i];
                        let _e1155 = sdW;
                        let _e1158 = (*T_2);
                        sh2_ = ((max(_e1152, 0.35f) * 0.6f) * exp((-(max(_e1155, 0f)) / max((_e1158 * 0.3f), 1f))));
                        let _e1164 = col_1;
                        let _e1165 = sh2_;
                        fc = (_e1164 * (1f - _e1165));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_16 = 0i;
                        loop {
                            let _e1168 = i_16;
                            if (_e1168 < 2i) {
                                let _e1170 = i_16;
                                sx = select(1f, -1f, (_e1170 == 0i));
                                let _e1173 = i_16;
                                a_13 = select(-0.7854f, 0.7854f, (_e1173 == 0i));
                                let _e1176 = p_12;
                                let _e1177 = (*hp_1);
                                let _e1178 = sx;
                                let _e1182 = sx;
                                let _e1184 = (*T_2);
                                let _e1187 = (*T_2);
                                v_7 = ((_e1176 - (_e1177 * vec2<f32>(_e1178, 1f))) - vec2<f32>(((-(_e1182) * _e1184) * 0.1f), (-(_e1187) * 0.1f)));
                                let _e1192 = a_13;
                                let _e1195 = v_7[0u];
                                let _e1197 = a_13;
                                let _e1200 = v_7[1u];
                                let _e1203 = a_13;
                                let _e1207 = v_7[0u];
                                let _e1209 = a_13;
                                let _e1212 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1192) * _e1195) + (sin(_e1197) * _e1200)), ((-(sin(_e1203)) * _e1207) + (cos(_e1209) * _e1212)));
                                let _e1216 = (*T_2);
                                tw_2 = (_e1216 * 1.9f);
                                let _e1218 = (*T_2);
                                th = (_e1218 * 0.68f);
                                let _e1221 = q_7[1u];
                                let _e1222 = th;
                                zig = (abs((fract((_e1221 / (_e1222 * 0.16f))) - 0.5f)) * 2f);
                                let _e1229 = tw_2;
                                let _e1231 = zig;
                                let _e1232 = th;
                                ex = ((_e1229 * 0.5f) - ((_e1231 * _e1232) * 0.1f));
                                let _e1236 = aa;
                                let _e1239 = q_7[0u];
                                let _e1241 = ex;
                                let _e1244 = q_7[1u];
                                let _e1246 = th;
                                param_294 = -(_e1236);
                                let _e1250 = aa;
                                param_295 = _e1250;
                                param_296 = max((abs(_e1239) - _e1241), (abs(_e1244) - (_e1246 * 0.5f)));
                                let _e1251 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_294), (&param_295), (&param_296));
                                inT = (1f - _e1251);
                                let _e1253 = seed_3;
                                param_297 = _e1253;
                                param_298 = 1f;
                                let _e1254 = frHv_u0028_f1_u003b_f1_u003b((&param_297), (&param_298));
                                let _e1255 = i_16;
                                hh = fract((_e1254 + (f32(_e1255) * 0.37f)));
                                let _e1260 = hh;
                                param_299 = _e1260;
                                let _e1261 = fr_hue2rgb_u0028_f1_u003b((&param_299));
                                tc_2 = mix(_e1261, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1264 = q_7[0u];
                                let _e1265 = (*T_2);
                                let _e1269 = q_7[1u];
                                let _e1270 = (*T_2);
                                let _e1274 = seed_3;
                                param_300 = (vec2<f32>((_e1264 / (_e1265 * 0.03f)), (_e1269 / (_e1270 * 0.6f))) + vec2(_e1274));
                                let _e1277 = frN_u0028_vf2_u003b((&param_300));
                                let _e1280 = tc_2;
                                tc_2 = (_e1280 * (0.94f + (0.06f * _e1277)));
                                let _e1282 = th;
                                let _e1285 = q_7[1u];
                                param_301 = 0f;
                                param_302 = (_e1282 * 0.5f);
                                param_303 = abs(_e1285);
                                let _e1287 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_301), (&param_302), (&param_303));
                                let _e1290 = tc_2;
                                tc_2 = (_e1290 + vec3((0.05f * (1f - _e1287))));
                                let _e1293 = inT;
                                let _e1295 = tA;
                                param_304 = _e1295;
                                let _e1296 = tC;
                                param_305 = _e1296;
                                param_306 = (_e1293 * 0.8f);
                                let _e1297 = tc_2;
                                param_307 = _e1297;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_304), (&param_305), (&param_306), (&param_307));
                                let _e1298 = param_304;
                                tA = _e1298;
                                let _e1299 = param_305;
                                tC = _e1299;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1300 = i_16;
                                i_16 = (_e1300 + 1i);
                            }
                        }
                        let _e1302 = fc;
                        let _e1303 = tC;
                        let _e1304 = tA;
                        fc = mix(_e1302, _e1303, vec3(_e1304));
                        let _e1307 = tA;
                        innerA = _e1307;
                        let _e1308 = tC;
                        innerC = _e1308;
                    } else {
                        let _e1309 = (*st_1);
                        if (_e1309 == 6i) {
                            let _e1311 = seed_3;
                            param_308 = _e1311;
                            param_309 = 1f;
                            let _e1312 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                            v0_ = _e1312;
                            let _e1313 = seed_3;
                            param_310 = _e1313;
                            param_311 = 2f;
                            let _e1314 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                            v1_ = _e1314;
                            let _e1315 = seed_3;
                            param_312 = _e1315;
                            param_313 = 3f;
                            let _e1316 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                            v2_ = _e1316;
                            let _e1317 = seed_3;
                            param_314 = _e1317;
                            param_315 = 4f;
                            let _e1318 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                            v3_ = _e1318;
                            let _e1319 = seed_3;
                            param_316 = _e1319;
                            param_317 = 5f;
                            let _e1320 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                            v4_ = _e1320;
                            let _e1321 = (*T_2);
                            let _e1322 = v0_;
                            let _e1327 = unnamed_2.B_P[81i];
                            bk = ((_e1321 * mix(0.45f, 0.95f, _e1322)) * ((0.7f + ((0.6f * _e1327) * 0f)) + 0f));
                            let _e1333 = v3_;
                            let _e1336 = mh;
                            let _e1340 = unnamed_2.B_P[86i];
                            let _e1342 = mh;
                            rP = (((0.004f + (0.03f * _e1333)) * _e1336) + ((_e1340 * 0.3f) * _e1342));
                            let _e1345 = p_12;
                            let _e1346 = (*T_2);
                            let _e1350 = seed_3;
                            param_318 = ((_e1345 / vec2((_e1346 * 0.7f))) + vec2(_e1350));
                            let _e1353 = frFbm_u0028_vf2_u003b((&param_318));
                            let _e1355 = p_12;
                            let _e1356 = (*T_2);
                            let _e1360 = seed_3;
                            param_319 = ((_e1355 / vec2((_e1356 * 0.1f))) + vec2(_e1360));
                            let _e1363 = frN_u0028_vf2_u003b((&param_319));
                            nP = ((_e1353 * 0.65f) + (_e1363 * 0.35f));
                            let _e1366 = p_12;
                            param_320 = _e1366;
                            let _e1367 = (*hp_1);
                            param_321 = _e1367;
                            let _e1368 = rP;
                            param_322 = _e1368;
                            let _e1369 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_320), (&param_321), (&param_322));
                            let _e1370 = nP;
                            let _e1371 = (*T_2);
                            let _e1374 = rough;
                            sdP = (_e1369 + (((_e1370 * _e1371) * 0.05f) * (0.4f + (_e1374 * 1.5f))));
                            let _e1379 = aa;
                            param_323 = -(_e1379);
                            let _e1381 = aa;
                            param_324 = _e1381;
                            let _e1382 = sdP;
                            param_325 = _e1382;
                            let _e1383 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_323), (&param_324), (&param_325));
                            cov_1 = (1f - _e1383);
                            let _e1385 = p_12;
                            let _e1386 = (*T_2);
                            let _e1387 = v1_;
                            let _e1392 = seed_3;
                            param_326 = (((_e1385 / vec2((_e1386 * mix(1.2f, 3f, _e1387)))) + vec2((_e1392 * 1.1f))) + vec2(3f));
                            let _e1398 = frFbm_u0028_vf2_u003b((&param_326));
                            let _e1400 = bk;
                            let _e1402 = v2_;
                            let _e1405 = rough;
                            wv = ((((_e1398 - 0.5f) * _e1400) * mix(0.5f, 1.3f, _e1402)) * (0.5f + _e1405));
                            let _e1408 = bk;
                            let _e1409 = v4_;
                            let _e1412 = rP;
                            rO = ((_e1408 * mix(0.8f, 2.4f, _e1409)) + _e1412);
                            let _e1414 = (*hp_1);
                            let _e1415 = bk;
                            let _e1418 = p_12;
                            param_327 = _e1418;
                            param_328 = (_e1414 + vec2(_e1415));
                            let _e1419 = rO;
                            param_329 = _e1419;
                            let _e1420 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                            let _e1421 = wv;
                            let _e1423 = p_12;
                            let _e1424 = (*T_2);
                            let _e1428 = seed_3;
                            param_330 = (((_e1423 / vec2((_e1424 * 0.06f))) + vec2(_e1428)) + vec2(9f));
                            let _e1433 = frN_u0028_vf2_u003b((&param_330));
                            let _e1435 = (*T_2);
                            let _e1438 = rough;
                            sdB = ((_e1420 - _e1421) + ((((_e1433 - 0.5f) * _e1435) * 0.05f) * (0.3f + _e1438)));
                            let _e1442 = aa;
                            param_331 = -(_e1442);
                            let _e1444 = aa;
                            param_332 = _e1444;
                            let _e1445 = sdB;
                            param_333 = _e1445;
                            let _e1446 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                            blk = (1f - _e1446);
                            let _e1448 = (*T_2);
                            cell_4 = max((_e1448 * 0.07f), 1.5f);
                            let _e1451 = (*dO_1);
                            let _e1452 = cell_4;
                            cp = floor((_e1451 / vec2(_e1452)));
                            let _e1456 = cp;
                            let _e1457 = seed_3;
                            param_334 = (_e1456 + vec2((_e1457 * 0.37f)));
                            let _e1461 = fr_hash12_u0028_vf2_u003b((&param_334));
                            sp_2 = _e1461;
                            let _e1462 = sdB;
                            let _e1465 = (*T_2);
                            nearB = exp((-(max(_e1462, 0f)) / (_e1465 * 0.22f)));
                            let _e1469 = rough;
                            param_335 = (0.82f - (0.2f * _e1469));
                            param_336 = 0.97f;
                            let _e1472 = sp_2;
                            param_337 = _e1472;
                            let _e1473 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                            let _e1474 = nearB;
                            let _e1476 = sdB;
                            dotR = ((_e1473 * _e1474) * step(0f, _e1476));
                            let _e1479 = (*dO_1);
                            let _e1480 = cell_4;
                            cf = (fract((_e1479 / vec2(_e1480))) - vec2(0.5f));
                            let _e1486 = dotR;
                            let _e1487 = cf;
                            let _e1489 = cp;
                            param_338 = (_e1489 + vec2(7f));
                            let _e1492 = fr_hash12_u0028_vf2_u003b((&param_338));
                            param_339 = 0.25f;
                            param_340 = 0.5f;
                            param_341 = (length(_e1487) / (0.5f + (0.4f * _e1492)));
                            let _e1496 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_339), (&param_340), (&param_341));
                            spl = (_e1486 * (1f - _e1496));
                            let _e1499 = blk;
                            let _e1500 = spl;
                            blk = max(_e1499, _e1500);
                            let _e1502 = col_1;
                            paper = _e1502;
                            let _e1503 = paper;
                            let _e1504 = shadow;
                            let _e1508 = blk;
                            fc = mix((_e1503 * (1f - (_e1504 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1508));
                            let _e1511 = sdP;
                            let _e1515 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1511), 0f)) / max((_e1515 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1522 = (*st_1);
                            if (_e1522 == 7i) {
                                let _e1524 = seed_3;
                                param_342 = _e1524;
                                param_343 = 1f;
                                let _e1525 = frHv_u0028_f1_u003b_f1_u003b((&param_342), (&param_343));
                                v0_1 = _e1525;
                                let _e1526 = seed_3;
                                param_344 = _e1526;
                                param_345 = 2f;
                                let _e1527 = frHv_u0028_f1_u003b_f1_u003b((&param_344), (&param_345));
                                v1_1 = _e1527;
                                let _e1528 = seed_3;
                                param_346 = _e1528;
                                param_347 = 3f;
                                let _e1529 = frHv_u0028_f1_u003b_f1_u003b((&param_346), (&param_347));
                                v2_1 = _e1529;
                                let _e1530 = seed_3;
                                param_348 = _e1530;
                                param_349 = 4f;
                                let _e1531 = frHv_u0028_f1_u003b_f1_u003b((&param_348), (&param_349));
                                v3_1 = _e1531;
                                let _e1532 = seed_3;
                                param_350 = _e1532;
                                param_351 = 5f;
                                let _e1533 = frHv_u0028_f1_u003b_f1_u003b((&param_350), (&param_351));
                                v4_1 = _e1533;
                                let _e1534 = v2_1;
                                if (_e1534 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1536 = v2_1;
                                    if (_e1536 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1538 = v2_1;
                                        local_11 = select(3i, 2i, (_e1538 < 0.78f));
                                    }
                                    let _e1541 = local_11;
                                    local_10 = _e1541;
                                }
                                let _e1542 = local_10;
                                tm = _e1542;
                                let _e1543 = (*T_2);
                                let _e1544 = v0_1;
                                bk_1 = (_e1543 * mix(0.45f, 0.85f, _e1544));
                                let _e1547 = bk_1;
                                let _e1548 = tm;
                                if (_e1548 == 0i) {
                                    let _e1550 = (*T_2);
                                    let _e1552 = v1_1;
                                    local_12 = ((_e1550 * 0.15f) * _e1552);
                                } else {
                                    let _e1554 = (*T_2);
                                    let _e1555 = v1_1;
                                    local_12 = (_e1554 * mix(0.62f, 0.95f, _e1555));
                                }
                                let _e1558 = local_12;
                                bkB = (_e1547 + _e1558);
                                let _e1560 = v3_1;
                                let _e1563 = mh;
                                let _e1567 = unnamed_2.B_P[86i];
                                let _e1569 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1560)) * _e1563) + ((_e1567 * 0.3f) * _e1569));
                                let _e1572 = p_12;
                                param_352 = _e1572;
                                let _e1573 = (*hp_1);
                                param_353 = _e1573;
                                let _e1574 = rP_1;
                                param_354 = _e1574;
                                let _e1575 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                sdPh = _e1575;
                                let _e1576 = p_12;
                                let _e1577 = (*T_2);
                                let _e1581 = seed_3;
                                param_355 = ((_e1576 / vec2((_e1577 * 0.5f))) + vec2(_e1581));
                                let _e1584 = frFbm_u0028_vf2_u003b((&param_355));
                                let _e1586 = p_12;
                                let _e1587 = (*T_2);
                                let _e1591 = seed_3;
                                param_356 = ((_e1586 / vec2((_e1587 * 0.08f))) + vec2(_e1591));
                                let _e1594 = frN_u0028_vf2_u003b((&param_356));
                                nP_1 = ((_e1584 * 0.7f) + (_e1594 * 0.3f));
                                let _e1597 = sdPh;
                                let _e1598 = nP_1;
                                let _e1599 = (*T_2);
                                let _e1602 = rough;
                                sdP_1 = (_e1597 + (((_e1598 * _e1599) * 0.07f) * (0.3f + (_e1602 * 1.4f))));
                                let _e1607 = aa;
                                param_357 = -(_e1607);
                                let _e1609 = aa;
                                param_358 = _e1609;
                                let _e1610 = sdP_1;
                                param_359 = _e1610;
                                let _e1611 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_357), (&param_358), (&param_359));
                                cov_1 = (1f - _e1611);
                                let _e1613 = (*hp_1);
                                let _e1614 = bk_1;
                                let _e1615 = bk_1;
                                let _e1616 = bkB;
                                hpB = (_e1613 + vec2<f32>(_e1614, ((_e1615 + _e1616) * 0.5f)));
                                let _e1621 = bk_1;
                                let _e1622 = bkB;
                                cB = vec2<f32>(0f, ((_e1621 - _e1622) * 0.5f));
                                let _e1626 = p_12;
                                let _e1627 = cB;
                                let _e1629 = bk_1;
                                let _e1630 = v3_1;
                                param_360 = (_e1626 - _e1627);
                                let _e1633 = hpB;
                                param_361 = _e1633;
                                param_362 = (_e1629 * mix(0.5f, 1.8f, _e1630));
                                let _e1634 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                sdB_1 = _e1634;
                                let _e1635 = p_12;
                                let _e1636 = (*T_2);
                                let _e1640 = seed_3;
                                param_363 = (((_e1635 / vec2((_e1636 * 0.9f))) + vec2((_e1640 * 1.3f))) + vec2(5f));
                                let _e1646 = frFbm_u0028_vf2_u003b((&param_363));
                                let _e1648 = (*T_2);
                                let _e1651 = rough;
                                let _e1654 = p_12;
                                let _e1655 = (*T_2);
                                let _e1659 = seed_3;
                                param_364 = (((_e1654 / vec2((_e1655 * 0.12f))) + vec2(_e1659)) + vec2(11f));
                                let _e1664 = frN_u0028_vf2_u003b((&param_364));
                                let _e1666 = (*T_2);
                                let _e1670 = sdB_1;
                                sdB_1 = (_e1670 + (((((_e1646 - 0.5f) * _e1648) * 0.22f) * (0.3f + _e1651)) + (((_e1664 - 0.5f) * _e1666) * 0.05f)));
                                let _e1672 = aa;
                                param_365 = -(_e1672);
                                let _e1674 = aa;
                                param_366 = _e1674;
                                let _e1675 = sdB_1;
                                param_367 = _e1675;
                                let _e1676 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_365), (&param_366), (&param_367));
                                blk_1 = (1f - _e1676);
                                let _e1678 = v4_1;
                                let _e1680 = p_12;
                                let _e1681 = (*T_2);
                                let _e1685 = seed_3;
                                param_368 = ((_e1680 / vec2((_e1681 * 0.3f))) + vec2((_e1685 * 2f)));
                                let _e1689 = frN_u0028_vf2_u003b((&param_368));
                                param_369 = mix(0.95f, 0.72f, _e1678);
                                param_370 = 0.94f;
                                param_371 = _e1689;
                                let _e1690 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_369), (&param_370), (&param_371));
                                let _e1691 = (*T_2);
                                param_372 = (-(_e1691) * 0.25f);
                                param_373 = 0f;
                                let _e1694 = sdB_1;
                                param_374 = _e1694;
                                let _e1695 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                nib = (_e1690 * _e1695);
                                let _e1697 = nib;
                                let _e1699 = blk_1;
                                blk_1 = (_e1699 * (1f - _e1697));
                                let _e1701 = col_1;
                                let _e1702 = shadow;
                                let _e1706 = blk_1;
                                fc = mix((_e1701 * (1f - (_e1702 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1706));
                                let _e1709 = seed_3;
                                param_375 = _e1709;
                                param_376 = 6f;
                                let _e1710 = frHv_u0028_f1_u003b_f1_u003b((&param_375), (&param_376));
                                mir = (_e1710 > 0.5f);
                                let _e1712 = mir;
                                if _e1712 {
                                    let _e1714 = (*hp_1)[0u];
                                    let _e1717 = p_12[0u];
                                    local_13 = ((_e1714 * 0.94f) - _e1717);
                                } else {
                                    let _e1720 = p_12[0u];
                                    let _e1722 = (*hp_1)[0u];
                                    local_13 = (_e1720 + (_e1722 * 0.94f));
                                }
                                let _e1725 = local_13;
                                run = _e1725;
                                txt = 0f;
                                let _e1726 = tm;
                                if (_e1726 == 3i) {
                                    let _e1728 = bkB;
                                    h_6 = (_e1728 * 0.16f);
                                    let _e1730 = run;
                                    let _e1732 = p_12[1u];
                                    let _e1734 = (*hp_1)[1u];
                                    let _e1735 = bkB;
                                    param_377 = 0i;
                                    param_378 = vec2<f32>(_e1730, (_e1732 + (_e1734 + (_e1735 * 0.36f))));
                                    let _e1740 = h_6;
                                    param_379 = _e1740;
                                    let _e1741 = (*txtW);
                                    param_380 = _e1741;
                                    let _e1742 = (*zoom_2);
                                    param_381 = _e1742;
                                    let _e1743 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t0_ = _e1743;
                                    let _e1744 = run;
                                    let _e1746 = p_12[1u];
                                    let _e1748 = (*hp_1)[1u];
                                    let _e1749 = bkB;
                                    param_382 = 2i;
                                    param_383 = vec2<f32>(_e1744, (_e1746 + (_e1748 + (_e1749 * 0.7f))));
                                    let _e1754 = h_6;
                                    param_384 = _e1754;
                                    let _e1755 = (*txtW);
                                    param_385 = _e1755;
                                    let _e1756 = (*zoom_2);
                                    param_386 = _e1756;
                                    let _e1757 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                    t2_1 = _e1757;
                                    let _e1758 = t0_;
                                    let _e1759 = t2_1;
                                    txt = max(_e1758, _e1759);
                                } else {
                                    let _e1761 = tm;
                                    if (_e1761 == 1i) {
                                        let _e1763 = run;
                                        let _e1765 = p_12[1u];
                                        let _e1767 = (*hp_1)[1u];
                                        let _e1768 = bkB;
                                        let _e1773 = bkB;
                                        param_387 = 0i;
                                        param_388 = vec2<f32>(_e1763, (_e1765 + (_e1767 + (_e1768 * 0.62f))));
                                        param_389 = (_e1773 * 0.24f);
                                        let _e1775 = (*txtW);
                                        param_390 = _e1775;
                                        let _e1776 = (*zoom_2);
                                        param_391 = _e1776;
                                        let _e1777 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                        txt = _e1777;
                                    } else {
                                        let _e1778 = tm;
                                        if (_e1778 == 2i) {
                                            let _e1780 = run;
                                            let _e1782 = p_12[1u];
                                            let _e1784 = (*hp_1)[1u];
                                            let _e1785 = bkB;
                                            let _e1790 = bkB;
                                            param_392 = 2i;
                                            param_393 = vec2<f32>(_e1780, (_e1782 + (_e1784 + (_e1785 * 0.62f))));
                                            param_394 = (_e1790 * 0.24f);
                                            let _e1792 = (*txtW);
                                            param_395 = _e1792;
                                            let _e1793 = (*zoom_2);
                                            param_396 = _e1793;
                                            let _e1794 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_392), (&param_393), (&param_394), (&param_395), (&param_396));
                                            txt = _e1794;
                                        }
                                    }
                                }
                                let _e1795 = fc;
                                let _e1796 = (*txtC);
                                let _e1797 = txt;
                                let _e1798 = blk_1;
                                let _e1801 = p_12[0u];
                                let _e1804 = (*hp_1)[0u];
                                fc = mix(_e1795, _e1796, vec3((((_e1797 * _e1798) * step(abs(_e1801), (_e1804 * 0.97f))) * 0.9f)));
                                let _e1811 = sdP_1;
                                let _e1815 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1811), 0f)) / max((_e1815 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1821 = (*st_1);
                                if (_e1821 == 8i) {
                                    let _e1823 = seed_3;
                                    param_397 = _e1823;
                                    param_398 = 1f;
                                    let _e1824 = frHv_u0028_f1_u003b_f1_u003b((&param_397), (&param_398));
                                    r0_ = _e1824;
                                    let _e1825 = seed_3;
                                    param_399 = _e1825;
                                    param_400 = 2f;
                                    let _e1826 = frHv_u0028_f1_u003b_f1_u003b((&param_399), (&param_400));
                                    r1_ = _e1826;
                                    let _e1827 = seed_3;
                                    param_401 = _e1827;
                                    param_402 = 3f;
                                    let _e1828 = frHv_u0028_f1_u003b_f1_u003b((&param_401), (&param_402));
                                    r2_ = _e1828;
                                    let _e1829 = seed_3;
                                    param_403 = _e1829;
                                    param_404 = 4f;
                                    let _e1830 = frHv_u0028_f1_u003b_f1_u003b((&param_403), (&param_404));
                                    r3_ = _e1830;
                                    let _e1831 = seed_3;
                                    param_405 = _e1831;
                                    param_406 = 5f;
                                    let _e1832 = frHv_u0028_f1_u003b_f1_u003b((&param_405), (&param_406));
                                    r4_1 = _e1832;
                                    let _e1833 = seed_3;
                                    param_407 = _e1833;
                                    param_408 = 6f;
                                    let _e1834 = frHv_u0028_f1_u003b_f1_u003b((&param_407), (&param_408));
                                    r5_ = _e1834;
                                    let _e1835 = r0_;
                                    if (_e1835 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1837 = r0_;
                                        local_14 = select(2i, 1i, (_e1837 < 0.8f));
                                    }
                                    let _e1840 = local_14;
                                    sideMode = _e1840;
                                    let _e1841 = r1_;
                                    ci = i32(floor((_e1841 * 4f)));
                                    let _e1845 = ci;
                                    if (_e1845 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1847 = ci;
                                        if (_e1847 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1849 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1849 == 2i)));
                                        }
                                        let _e1853 = local_16;
                                        local_15 = _e1853;
                                    }
                                    let _e1854 = local_15;
                                    gc_1 = _e1854;
                                    let _e1855 = ci;
                                    if (_e1855 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1857 = ci;
                                        if (_e1857 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1859 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1859 == 2i)));
                                        }
                                        let _e1863 = local_18;
                                        local_17 = _e1863;
                                    }
                                    let _e1864 = local_17;
                                    lc = _e1864;
                                    let _e1865 = (*T_2);
                                    let _e1866 = r2_;
                                    bk_2 = (_e1865 * mix(0.3f, 0.75f, _e1866));
                                    let _e1869 = r3_;
                                    let _e1872 = mh;
                                    let _e1876 = unnamed_2.B_P[86i];
                                    let _e1878 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1869)) * _e1872) + ((_e1876 * 0.3f) * _e1878));
                                    let _e1881 = p_12;
                                    param_409 = _e1881;
                                    let _e1882 = (*hp_1);
                                    param_410 = _e1882;
                                    let _e1883 = rP_2;
                                    param_411 = _e1883;
                                    let _e1884 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_409), (&param_410), (&param_411));
                                    let _e1885 = p_12;
                                    let _e1886 = (*T_2);
                                    let _e1890 = seed_3;
                                    param_412 = ((_e1885 / vec2((_e1886 * 0.5f))) + vec2(_e1890));
                                    let _e1893 = frFbm_u0028_vf2_u003b((&param_412));
                                    let _e1894 = (*T_2);
                                    let _e1897 = rough;
                                    sdP_2 = (_e1884 + (((_e1893 * _e1894) * 0.03f) * (0.3f + _e1897)));
                                    let _e1901 = aa;
                                    param_413 = -(_e1901);
                                    let _e1903 = aa;
                                    param_414 = _e1903;
                                    let _e1904 = sdP_2;
                                    param_415 = _e1904;
                                    let _e1905 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_413), (&param_414), (&param_415));
                                    cov_1 = (1f - _e1905);
                                    let _e1907 = (*hp_1);
                                    let _e1908 = bk_2;
                                    let _e1911 = rP_2;
                                    let _e1912 = bk_2;
                                    let _e1914 = p_12;
                                    param_416 = _e1914;
                                    param_417 = (_e1907 + vec2(_e1908));
                                    param_418 = (_e1911 + _e1912);
                                    let _e1915 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_416), (&param_417), (&param_418));
                                    let _e1916 = p_12;
                                    let _e1917 = (*T_2);
                                    let _e1921 = seed_3;
                                    param_419 = ((_e1916 / vec2((_e1917 * 0.8f))) + vec2((_e1921 * 1.3f)));
                                    let _e1925 = frFbm_u0028_vf2_u003b((&param_419));
                                    let _e1927 = (*T_2);
                                    let _e1930 = rough;
                                    sdB_2 = (_e1915 + ((((_e1925 - 0.5f) * _e1927) * 0.18f) * (0.3f + _e1930)));
                                    let _e1934 = aa;
                                    param_420 = -(_e1934);
                                    let _e1936 = aa;
                                    param_421 = _e1936;
                                    let _e1937 = sdB_2;
                                    param_422 = _e1937;
                                    let _e1938 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_420), (&param_421), (&param_422));
                                    blk_2 = (1f - _e1938);
                                    let _e1940 = col_1;
                                    let _e1941 = shadow;
                                    let _e1945 = blk_2;
                                    fc = mix((_e1940 * (1f - (_e1941 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1945));
                                    let _e1949 = (*hp_1)[1u];
                                    let _e1950 = r4_1;
                                    per_1 = (_e1949 * mix(0.3f, 0.6f, _e1950));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_17 = 0i;
                                    loop {
                                        let _e1953 = i_17;
                                        if (_e1953 < 2i) {
                                            let _e1955 = sideMode;
                                            let _e1956 = (_e1955 == 1i);
                                            phi_2592_ = _e1956;
                                            if !(_e1956) {
                                                let _e1958 = sideMode;
                                                let _e1960 = i_17;
                                                phi_2592_ = ((_e1958 == 0i) && (_e1960 == 0i));
                                            }
                                            let _e1964 = phi_2592_;
                                            phi_2601_ = _e1964;
                                            if !(_e1964) {
                                                let _e1966 = sideMode;
                                                let _e1968 = i_17;
                                                phi_2601_ = ((_e1966 == 2i) && (_e1968 == 1i));
                                            }
                                            let _e1972 = phi_2601_;
                                            on = _e1972;
                                            let _e1973 = on;
                                            if !(_e1973) {
                                                continue;
                                            }
                                            let _e1975 = i_17;
                                            fi_2 = f32(_e1975);
                                            let _e1977 = i_17;
                                            if (_e1977 == 0i) {
                                                let _e1980 = p_12[0u];
                                                let _e1982 = (*hp_1)[0u];
                                                local_19 = -((_e1980 + _e1982));
                                            } else {
                                                let _e1986 = p_12[0u];
                                                let _e1988 = (*hp_1)[0u];
                                                local_19 = (_e1986 - _e1988);
                                            }
                                            let _e1990 = local_19;
                                            xo = _e1990;
                                            let _e1992 = p_12[1u];
                                            let _e1994 = (*hp_1)[1u];
                                            let _e1996 = per_1;
                                            let _e1998 = seed_3;
                                            let _e1999 = fi_2;
                                            param_423 = vec2<f32>(_e1998, (1f + (_e1999 * 5f)));
                                            let _e2003 = frN_u0028_vf2_u003b((&param_423));
                                            let _e2006 = fi_2;
                                            ph = fract(((((_e1992 + _e1994) / _e1996) + (0.3f * _e2003)) + (_e2006 * 0.37f)));
                                            param_424 = 0.08f;
                                            param_425 = 0.2f;
                                            let _e2010 = ph;
                                            param_426 = _e2010;
                                            let _e2011 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_424), (&param_425), (&param_426));
                                            param_427 = 0.55f;
                                            param_428 = 0.7f;
                                            let _e2012 = ph;
                                            param_429 = _e2012;
                                            let _e2013 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_427), (&param_428), (&param_429));
                                            pat = (_e2011 * (1f - _e2013));
                                            let _e2016 = p_12;
                                            let _e2017 = (*T_2);
                                            let _e2022 = seed_3;
                                            let _e2025 = fi_2;
                                            param_430 = (((_e2016 / vec2(max((_e2017 * 0.15f), 1f))) + vec2(_e2022)) + vec2((_e2025 * 3f)));
                                            let _e2029 = frN_u0028_vf2_u003b((&param_430));
                                            nn = (0.65f + (0.35f * _e2029));
                                            let _e2032 = xo;
                                            let _e2033 = bk_2;
                                            let _e2038 = bk_2;
                                            let _e2043 = pat;
                                            let _e2045 = nn;
                                            g_1 = ((exp((-(abs((_e2032 + (_e2033 * 0.15f)))) / ((_e2038 * 0.9f) + 1f))) * _e2043) * _e2045);
                                            let _e2047 = gOutT;
                                            let _e2048 = g_1;
                                            let _e2049 = aa;
                                            param_431 = -(_e2049);
                                            let _e2051 = aa;
                                            param_432 = _e2051;
                                            let _e2052 = xo;
                                            param_433 = _e2052;
                                            let _e2053 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_431), (&param_432), (&param_433));
                                            gOutT = max(_e2047, (_e2048 * _e2053));
                                            let _e2056 = gInT;
                                            let _e2057 = g_1;
                                            let _e2058 = aa;
                                            param_434 = -(_e2058);
                                            let _e2060 = aa;
                                            param_435 = _e2060;
                                            let _e2061 = xo;
                                            param_436 = _e2061;
                                            let _e2062 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_434), (&param_435), (&param_436));
                                            gInT = max(_e2056, ((_e2057 * (1f - _e2062)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2067 = i_17;
                                            i_17 = (_e2067 + 1i);
                                        }
                                    }
                                    let _e2069 = fc;
                                    let _e2070 = gc_1;
                                    let _e2071 = gOutT;
                                    let _e2074 = blk_2;
                                    fc = mix(_e2069, _e2070, vec3((clamp((_e2071 * 0.95f), 0f, 1f) * _e2074)));
                                    let _e2078 = sdP_2;
                                    let _e2082 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2078), 0f)) / max((_e2082 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2088 = A_2;
                                    param_437 = _e2088;
                                    let _e2089 = C_1;
                                    param_438 = _e2089;
                                    let _e2090 = a1_;
                                    param_439 = _e2090;
                                    param_440 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_437), (&param_438), (&param_439), (&param_440));
                                    let _e2091 = param_437;
                                    A_2 = _e2091;
                                    let _e2092 = param_438;
                                    C_1 = _e2092;
                                    let _e2093 = A_2;
                                    param_441 = _e2093;
                                    let _e2094 = C_1;
                                    param_442 = _e2094;
                                    let _e2095 = gInT;
                                    param_443 = _e2095;
                                    let _e2096 = gc_1;
                                    param_444 = _e2096;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_441), (&param_442), (&param_443), (&param_444));
                                    let _e2097 = param_441;
                                    A_2 = _e2097;
                                    let _e2098 = param_442;
                                    C_1 = _e2098;
                                    let _e2099 = r5_;
                                    if (_e2099 > 0.45f) {
                                        let _e2101 = r5_;
                                        cx = select(-1f, 1f, (_e2101 > 0.72f));
                                        let _e2104 = r5_;
                                        let _e2106 = r5_;
                                        cy = select(-1f, 1f, ((_e2104 > 0.58f) && (_e2106 < 0.86f)));
                                        let _e2110 = cx;
                                        let _e2111 = cy;
                                        let _e2113 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2110, _e2111) * _e2113);
                                        let _e2115 = p_12;
                                        let _e2116 = cc_1;
                                        let _e2119 = mh;
                                        dl_2 = max((length((_e2115 - _e2116)) / (_e2119 * 0.5f)), 0.000001f);
                                        let _e2123 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2123, 1.6f))));
                                        let _e2128 = A_2;
                                        param_445 = _e2128;
                                        let _e2129 = C_1;
                                        param_446 = _e2129;
                                        let _e2130 = lk;
                                        param_447 = _e2130;
                                        let _e2131 = lc;
                                        param_448 = _e2131;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_445), (&param_446), (&param_447), (&param_448));
                                        let _e2132 = param_445;
                                        A_2 = _e2132;
                                        let _e2133 = param_446;
                                        C_1 = _e2133;
                                    }
                                    let _e2134 = A_2;
                                    innerA = _e2134;
                                    let _e2135 = C_1;
                                    innerC = _e2135;
                                } else {
                                    let _e2136 = (*st_1);
                                    if (_e2136 == 9i) {
                                        let _e2139 = (*outSize_4)[1u];
                                        let _e2141 = (*outSize_4)[0u];
                                        pt = (_e2139 > _e2141);
                                        let _e2143 = pt;
                                        if _e2143 {
                                            let _e2144 = p_12;
                                            local_20 = _e2144.yx;
                                        } else {
                                            let _e2146 = p_12;
                                            local_20 = _e2146;
                                        }
                                        let _e2147 = local_20;
                                        pq = _e2147;
                                        let _e2148 = pt;
                                        if _e2148 {
                                            let _e2149 = (*hp_1);
                                            local_21 = _e2149.yx;
                                        } else {
                                            let _e2151 = (*hp_1);
                                            local_21 = _e2151;
                                        }
                                        let _e2152 = local_21;
                                        hq = _e2152;
                                        let _e2153 = pt;
                                        if _e2153 {
                                            let _e2154 = (*cv_1);
                                            local_22 = _e2154.yx;
                                        } else {
                                            let _e2156 = (*cv_1);
                                            local_22 = _e2156;
                                        }
                                        let _e2157 = local_22;
                                        Cq = (_e2157 * 0.5f);
                                        let _e2159 = seed_3;
                                        param_449 = _e2159;
                                        param_450 = 1f;
                                        let _e2160 = frHv_u0028_f1_u003b_f1_u003b((&param_449), (&param_450));
                                        s0_1 = _e2160;
                                        let _e2161 = seed_3;
                                        param_451 = _e2161;
                                        param_452 = 2f;
                                        let _e2162 = frHv_u0028_f1_u003b_f1_u003b((&param_451), (&param_452));
                                        s1_ = _e2162;
                                        let _e2163 = seed_3;
                                        param_453 = _e2163;
                                        param_454 = 3f;
                                        let _e2164 = frHv_u0028_f1_u003b_f1_u003b((&param_453), (&param_454));
                                        s2_ = _e2164;
                                        let _e2165 = seed_3;
                                        param_455 = _e2165;
                                        param_456 = 4f;
                                        let _e2166 = frHv_u0028_f1_u003b_f1_u003b((&param_455), (&param_456));
                                        s3_ = _e2166;
                                        let _e2167 = seed_3;
                                        param_457 = _e2167;
                                        param_458 = 5f;
                                        let _e2168 = frHv_u0028_f1_u003b_f1_u003b((&param_457), (&param_458));
                                        s4_ = _e2168;
                                        let _e2169 = s0_1;
                                        let _e2172 = mh;
                                        let _e2176 = unnamed_2.B_P[86i];
                                        let _e2178 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2169)) * _e2172) + ((_e2176 * 0.3f) * _e2178));
                                        let _e2181 = p_12;
                                        param_459 = _e2181;
                                        let _e2182 = (*hp_1);
                                        param_460 = _e2182;
                                        let _e2183 = rP_3;
                                        param_461 = _e2183;
                                        let _e2184 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_459), (&param_460), (&param_461));
                                        sd = _e2184;
                                        let _e2185 = aa;
                                        param_462 = -(_e2185);
                                        let _e2187 = aa;
                                        param_463 = _e2187;
                                        let _e2188 = sd;
                                        param_464 = _e2188;
                                        let _e2189 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_462), (&param_463), (&param_464));
                                        cov_1 = (1f - _e2189);
                                        let _e2192 = Cq[1u];
                                        let _e2194 = hq[1u];
                                        let _e2196 = (*T_2);
                                        band_1 = min((_e2192 - _e2194), (_e2196 * 1.9f));
                                        let _e2199 = col_1;
                                        fc = _e2199;
                                        let _e2200 = band_1;
                                        let _e2201 = s1_;
                                        pitch = (_e2200 * mix(1f, 1.28f, _e2201));
                                        let _e2205 = pq[0u];
                                        let _e2206 = pitch;
                                        k_9 = floor(((_e2205 / _e2206) + 0.5f));
                                        let _e2211 = pq[0u];
                                        let _e2212 = k_9;
                                        let _e2213 = pitch;
                                        lx = (_e2211 - (_e2212 * _e2213));
                                        let _e2217 = pq[1u];
                                        let _e2220 = hq[1u];
                                        let _e2221 = band_1;
                                        ly = (abs(_e2217) - (_e2220 + (_e2221 * 0.42f)));
                                        let _e2225 = pitch;
                                        let _e2226 = s2_;
                                        let _e2229 = band_1;
                                        let _e2230 = s2_;
                                        holeHp = vec2<f32>((_e2225 * mix(0.24f, 0.34f, _e2226)), (_e2229 * mix(0.17f, 0.22f, _e2230)));
                                        let _e2234 = lx;
                                        let _e2235 = ly;
                                        let _e2237 = band_1;
                                        let _e2238 = s3_;
                                        param_465 = vec2<f32>(_e2234, _e2235);
                                        let _e2241 = holeHp;
                                        param_466 = _e2241;
                                        param_467 = (_e2237 * mix(0.03f, 0.12f, _e2238));
                                        let _e2242 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_465), (&param_466), (&param_467));
                                        hole = _e2242;
                                        let _e2244 = hq[1u];
                                        let _e2246 = pq[1u];
                                        inBandZ = step(_e2244, abs(_e2246));
                                        let _e2249 = fc;
                                        let _e2250 = aa;
                                        param_468 = -(_e2250);
                                        let _e2252 = aa;
                                        param_469 = _e2252;
                                        let _e2253 = hole;
                                        param_470 = _e2253;
                                        let _e2254 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_468), (&param_469), (&param_470));
                                        let _e2256 = inBandZ;
                                        fc = mix(_e2249, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2254) * _e2256)));
                                        let _e2260 = s4_;
                                        mir_1 = (_e2260 > 0.5f);
                                        let _e2262 = seed_3;
                                        param_471 = _e2262;
                                        param_472 = 6f;
                                        let _e2263 = frHv_u0028_f1_u003b_f1_u003b((&param_471), (&param_472));
                                        sw_1 = (_e2263 > 0.5f);
                                        let _e2265 = band_1;
                                        h_7 = (_e2265 * 0.15f);
                                        let _e2268 = hq[1u];
                                        let _e2269 = band_1;
                                        yl = (_e2268 + (_e2269 * 0.8f));
                                        let _e2272 = mir_1;
                                        if _e2272 {
                                            let _e2274 = hq[0u];
                                            let _e2277 = pq[0u];
                                            local_23 = ((_e2274 * 0.9f) - _e2277);
                                        } else {
                                            let _e2280 = pq[0u];
                                            let _e2282 = hq[0u];
                                            local_23 = (_e2280 + (_e2282 * 0.9f));
                                        }
                                        let _e2285 = local_23;
                                        run_1 = _e2285;
                                        let _e2286 = sw_1;
                                        let _e2288 = run_1;
                                        let _e2290 = pq[1u];
                                        let _e2292 = yl;
                                        param_473 = select(0i, 1i, _e2286);
                                        param_474 = vec2<f32>(_e2288, (abs(_e2290) - _e2292));
                                        let _e2295 = h_7;
                                        param_475 = _e2295;
                                        let _e2296 = (*txtW);
                                        param_476 = _e2296;
                                        let _e2297 = (*zoom_2);
                                        param_477 = _e2297;
                                        let _e2298 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        top = _e2298;
                                        let _e2299 = sw_1;
                                        let _e2301 = run_1;
                                        let _e2303 = pq[1u];
                                        let _e2305 = yl;
                                        param_478 = select(1i, 0i, _e2299);
                                        param_479 = vec2<f32>(_e2301, (abs(_e2303) - _e2305));
                                        let _e2308 = h_7;
                                        param_480 = _e2308;
                                        let _e2309 = (*txtW);
                                        param_481 = _e2309;
                                        let _e2310 = (*zoom_2);
                                        param_482 = _e2310;
                                        let _e2311 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482));
                                        bot = _e2311;
                                        let _e2313 = pq[1u];
                                        let _e2315 = top;
                                        let _e2316 = bot;
                                        txt_1 = select(_e2316, _e2315, (_e2313 > 0f));
                                        let _e2318 = fc;
                                        let _e2319 = (*txtC);
                                        let _e2320 = txt_1;
                                        let _e2321 = inBandZ;
                                        let _e2324 = pq[0u];
                                        let _e2327 = hq[0u];
                                        fc = mix(_e2318, _e2319, vec3((((_e2320 * _e2321) * step(abs(_e2324), (_e2327 * 0.96f))) * 0.92f)));
                                        let _e2334 = sd;
                                        let _e2338 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2334), 0f)) / max((_e2338 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2344 = shadow;
                                        let _e2346 = fc;
                                        fc = (_e2346 * (1f - _e2344));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2348 = cov_1;
    aOut = (1f - _e2348);
    let _e2350 = cov_1;
    let _e2351 = innerA;
    aIn = (_e2350 * _e2351);
    let _e2353 = aOut;
    let _e2354 = aIn;
    a_14 = (_e2353 + _e2354);
    let _e2356 = a_14;
    if (_e2356 > 0.0001f) {
        let _e2358 = fc;
        let _e2359 = aOut;
        let _e2361 = innerC;
        let _e2362 = aIn;
        let _e2365 = a_14;
        local_24 = (((_e2358 * _e2359) + (_e2361 * _e2362)) / vec3(_e2365));
    } else {
        let _e2368 = fc;
        local_24 = _e2368;
    }
    let _e2369 = local_24;
    rgb_2 = _e2369;
    let _e2370 = rgb_2;
    let _e2371 = a_14;
    return vec4<f32>(_e2370.x, _e2370.y, _e2370.z, _e2371);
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

    let _e516 = (*dO_2);
    param_483 = _e516;
    let _e518 = (*g_2).cen;
    param_484 = _e518;
    let _e520 = (*g_2).hp;
    param_485 = _e520;
    let _e522 = (*g_2).T;
    param_486 = _e522;
    let _e524 = (*g_2).st;
    param_487 = _e524;
    let _e525 = (*outSize_5);
    param_488 = _e525;
    let _e527 = (*g_2).cv;
    param_489 = _e527;
    let _e528 = (*zoom_3);
    param_490 = _e528;
    let _e529 = (*txtW_1);
    param_491 = _e529;
    let _e530 = (*txtC_1);
    param_492 = _e530;
    let _e531 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492));
    return _e531;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e504 = (*st_2);
    if (_e504 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e506 = (*st_2);
        if (_e506 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e508 = (*st_2);
            if (_e508 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e510 = (*st_2);
                if (_e510 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e512 = (*st_2);
                    if (_e512 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e514 = (*st_2);
                        if (_e514 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e516 = (*st_2);
                            if (_e516 == 9i) {
                                let _e518 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e518));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e521 = m_6;
    let _e522 = (*T_3);
    return (_e521 * _e522);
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

    let _e512 = (*enabled);
    phi_649_ = _e512;
    if _e512 {
        let _e515 = unnamed_2.B_P[80i];
        phi_649_ = (_e515 > 0.5f);
    }
    let _e518 = phi_649_;
    g_3.on = _e518;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e525 = (*outSize_6);
    g_3.cv = _e525;
    let _e528 = g_3.on;
    if !(_e528) {
        let _e530 = g_3;
        return _e530;
    }
    let _e533 = unnamed_2.B_P[82i];
    eq = (_e533 > 0.5f);
    let _e537 = unnamed_2.B_P[80i];
    g_3.st = i32((_e537 + 0.5f));
    let _e542 = (*outSize_6)[0u];
    let _e544 = (*outSize_6)[1u];
    let _e548 = unnamed_2.B_P[81i];
    g_3.T = (min(_e542, _e544) * (0.012f + (0.2f * _e548)));
    let _e554 = (*outSize_6)[1u];
    let _e556 = (*outSize_6)[0u];
    let _e559 = g_3.st;
    param_493 = _e559;
    let _e561 = g_3.T;
    param_494 = _e561;
    param_495 = (_e554 > _e556);
    let _e562 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_493), (&param_494), (&param_495));
    mg = _e562;
    let _e563 = eq;
    if _e563 {
        let _e564 = (*canvasSize);
        g_3.cv = _e564;
        let _e567 = (*canvasSize)[0u];
        let _e568 = (_e567 < 0.5f);
        phi_719_ = _e568;
        if !(_e568) {
            let _e571 = (*canvasSize)[1u];
            phi_719_ = (_e571 < 0.5f);
        }
        let _e574 = phi_719_;
        if _e574 {
            let _e576 = (*outSize_6)[0u];
            let _e578 = mg[0u];
            let _e582 = (*outSize_6)[1u];
            let _e584 = mg[1u];
            let _e587 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e576 + (2f * _e578)), ((_e582 + _e584) + _e587)) + vec2(0.5f)));
        }
    }
    let _e595 = (*outSize_6)[0u];
    let _e597 = mg[0u];
    let _e601 = (*outSize_6)[0u];
    scx = ((_e595 - (2f * _e597)) / _e601);
    let _e604 = (*outSize_6)[1u];
    let _e606 = mg[1u];
    let _e609 = mg[2u];
    let _e612 = (*outSize_6)[1u];
    scy = (((_e604 - _e606) - _e609) / _e612);
    let _e614 = eq;
    if _e614 {
        local_25 = 1f;
    } else {
        let _e615 = scx;
        let _e616 = scy;
        local_25 = max(min(_e615, _e616), 0.05f);
    }
    let _e619 = local_25;
    g_3.sc = _e619;
    let _e622 = mg[2u];
    let _e624 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e622 - _e624) * 0.5f));
    let _e629 = (*outSize_6);
    let _e632 = g_3.sc;
    g_3.hp = ((_e629 * 0.5f) * _e632);
    let _e635 = g_3;
    return _e635;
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
    var e_10: f32;
    var glow: vec3<f32>;
    var local_30: f32;
    var shine: f32;
    var param_547: vec3<f32>;
    var param_548: vec3<f32>;
    var param_549: vec3<f32>;
    var param_550: vec3<f32>;
    var ring_1: f32;
    var gap: f32;
    var t_4: f32;
    var low: f32;
    var a_15: f32;
    var m_7: vec3<f32>;
    var y1_: f32;
    var local_31: f32;
    var edge: f32;
    var far: f32;
    var l0_: vec3<f32>;
    var param_551: vec3<f32>;
    var g_4: vec3<f32>;
    var u_1: vec3<f32>;
    var v_8: vec3<f32>;
    var param_552: vec3<f32>;
    var param_553: vec3<f32>;
    var w_4: f32;
    var local_32: f32;
    var x_11: f32;
    var g_5: vec3<f32>;
    var l0_1: vec3<f32>;
    var param_554: vec3<f32>;
    var param_555: vec3<f32>;
    var param_556: vec3<f32>;
    var param_557: vec3<f32>;
    var param_558: vec3<f32>;
    var withLut: bool;
    var riskX: f32;
    var lin_1: vec3<f32>;
    var param_559: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var param_560: vec3<f32>;
    var lc2_: vec3<f32>;
    var param_561: vec3<f32>;
    var param_562: vec2<f32>;
    var param_563: vec2<f32>;
    var param_564: vec2<f32>;
    var risk: f32;
    var param_565: vec3<f32>;
    var param_566: f32;
    var param_567: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_9: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_568: vec3<f32>;
    var param_569: vec3<f32>;
    var param_570: vec3<f32>;
    var param_571: vec3<f32>;
    var param_572: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_573: vec3<f32>;
    var param_574: vec3<f32>;
    var param_575: vec3<f32>;
    var param_576: vec3<f32>;
    var param_577: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_578: vec3<f32>;
    var param_579: f32;
    var g0_: f32;
    var satM: f32;
    var k_10: f32;
    var dk_2: f32;
    var param_580: vec3<f32>;
    var local_33: f32;
    var param_581: vec3<f32>;
    var param_582: vec2<f32>;
    var param_583: f32;
    var param_584: vec2<f32>;
    var param_585: f32;
    var param_586: f32;
    var param_587: f32;
    var hsv: vec3<f32>;
    var param_588: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_621: f32;
    var param_622: f32;
    var param_623: f32;
    var param_624: f32;
    var param_625: f32;
    var param_626: f32;
    var param_627: f32;
    var param_628: f32;
    var param_629: vec3<f32>;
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
    var param_630: vec3<f32>;
    var param_631: vec3<f32>;
    var param_632: vec2<f32>;
    var param_633: vec2<f32>;
    var param_634: vec2<f32>;
    var param_635: vec3<f32>;
    var param_636: f32;
    var param_637: vec3<f32>;
    var param_638: vec3<f32>;
    var param_639: f32;
    var param_640: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_641: f32;
    var hc3_: vec3<f32>;
    var param_642: f32;
    var mc3_: vec3<f32>;
    var param_643: f32;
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
    var local_34: f32;
    var q_10: vec3<f32>;
    var param_644: f32;
    var param_645: i32;
    var param_646: f32;
    var param_647: i32;
    var param_648: f32;
    var r_7: f32;
    var dq: vec2<f32>;
    var D_2: vec4<f32>;
    var w1_3: f32;
    var w2_1: f32;
    var lt_1: f32;
    var dkk: f32;
    var param_649: vec3<f32>;
    var param_650: vec2<f32>;
    var param_651: i32;
    var param_652: vec2<f32>;
    var param_653: f32;
    var param_654: f32;
    var co_2: vec3<f32>;
    var cf_1: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum_1: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_655: vec2<f32>;
    var param_656: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_657: f32;
    var param_658: f32;
    var param_659: f32;
    var param_660: f32;
    var ampL: f32;
    var param_661: f32;
    var param_662: f32;
    var param_663: f32;
    var param_664: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_665: vec2<f32>;
    var param_666: f32;
    var gmode: f32;
    var local_35: f32;
    var colAmt: f32;
    var amul: f32;
    var local_36: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var pcf: vec3<f32>;
    var param_667: f32;
    var param_668: i32;
    var param_669: f32;
    var param_670: i32;
    var param_671: f32;
    var pcn: vec3<f32>;
    var param_672: f32;
    var param_673: f32;
    var param_674: f32;
    var pc: vec3<f32>;
    var b_6: vec3<f32>;
    var y_6: f32;
    var param_675: vec3<f32>;
    var e_11: f32;
    var param_676: f32;
    var e2_1: f32;
    var param_677: f32;
    var gn: f32;
    var param_678: f32;
    var lit_1: f32;
    var hdr: vec3<f32>;
    var param_679: vec3<f32>;
    var param_680: vec3<f32>;
    var param_681: vec3<f32>;
    var phi_8112_: bool;
    var phi_8277_: bool;
    var phi_8283_: bool;
    var phi_8289_: bool;
    var phi_8305_: bool;
    var phi_8315_: bool;
    var phi_8325_: bool;
    var phi_8335_: bool;
    var phi_8849_: bool;
    var phi_9447_: bool;
    var phi_10589_: bool;
    var phi_10596_: bool;

    let _e874 = gl_GlobalInvocationID_1;
    let _e877 = unnamed.TILE;
    gid = (_e874.xy + _e877.xy);
    let _e882 = unnamed_7.B_X.outW;
    let _e885 = unnamed_7.B_X.outH;
    outSize_7 = vec2<f32>(_e882, _e885);
    let _e889 = unnamed_7.B_X.canvasW;
    let _e892 = unnamed_7.B_X.canvasH;
    let _e896 = unnamed_7.B_X.frOn;
    let _e898 = outSize_7;
    param_496 = _e898;
    param_497 = vec2<f32>(_e889, _e892);
    param_498 = (_e896 > 0.5f);
    let _e899 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_496), (&param_497), (&param_498));
    fg = _e899;
    let _e901 = fg.cv;
    cvSize = _e901;
    let _e903 = gid[0u];
    let _e906 = cvSize[0u];
    let _e907 = (f32(_e903) >= _e906);
    phi_8112_ = _e907;
    if !(_e907) {
        let _e910 = gid[1u];
        let _e913 = cvSize[1u];
        phi_8112_ = (f32(_e910) >= _e913);
    }
    let _e916 = phi_8112_;
    if _e916 {
        return;
    }
    let _e917 = textureDimensions(T_src, 0i);
    let _e922 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e917).x)), f32(bitcast<u32>(vec2<i32>(_e922).y)));
    let _e929 = gid[0u];
    let _e933 = cvSize[0u];
    let _e937 = cvSize[1u];
    let _e940 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e929) + 0.5f) - (0.5f * _e933)), (((0.5f * _e937) - f32(_e940)) - 0.5f));
    let _e946 = fg.on;
    if _e946 {
        let _e947 = dO_3;
        let _e949 = fg.cen;
        let _e952 = fg.sc;
        local_26 = ((_e947 - _e949) / vec2(_e952));
    } else {
        let _e955 = dO_3;
        local_26 = _e955;
    }
    let _e956 = local_26;
    dU = _e956;
    let _e958 = dU[0u];
    let _e960 = dU[1u];
    dP = vec2<f32>(_e958, -(_e960));
    let _e963 = dP;
    let _e966 = unnamed_7.B_X.offX;
    let _e969 = unnamed_7.B_X.offY;
    dd = (_e963 + vec2<f32>(_e966, _e969));
    let _e972 = size_3;
    let _e976 = unnamed_7.B_X.m0_;
    let _e978 = dd[0u];
    let _e982 = unnamed_7.B_X.m1_;
    let _e984 = dd[1u];
    let _e989 = unnamed_7.B_X.m2_;
    let _e991 = dd[0u];
    let _e995 = unnamed_7.B_X.m3_;
    let _e997 = dd[1u];
    sp_3 = ((_e972 * 0.5f) + vec2<f32>(((_e976 * _e978) + (_e982 * _e984)), ((_e989 * _e991) + (_e995 * _e997))));
    let _e1002 = sp_3;
    let _e1003 = size_3;
    uv_10 = (_e1002 / _e1003);
    let _e1005 = dP;
    let _e1006 = outSize_7;
    fuv_5 = ((_e1005 / _e1006) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e1011 = fg.on;
    if _e1011 {
        let _e1014 = unnamed_7.B_X.ftw0_;
        let _e1017 = unnamed_7.B_X.ftw1_;
        let _e1020 = unnamed_7.B_X.ftw2_;
        let _e1024 = unnamed_7.B_X.ftc0_;
        let _e1027 = unnamed_7.B_X.ftc1_;
        let _e1030 = unnamed_7.B_X.ftc2_;
        let _e1032 = dO_3;
        param_499 = _e1032;
        let _e1033 = fg;
        param_500 = _e1033;
        let _e1034 = outSize_7;
        param_501 = _e1034;
        param_502 = 1f;
        param_503 = vec4<f32>(_e1014, _e1017, _e1020, 1f);
        param_504 = vec3<f32>(_e1024, _e1027, _e1030);
        let _e1035 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_499), (&param_500), (&param_501), (&param_502), (&param_503), (&param_504));
        frL = _e1035;
        let _e1038 = unnamed_7.B_X.frEdge;
        if (_e1038 > 0.5f) {
            let _e1040 = frL;
            param_505 = _e1040;
            let _e1041 = dO_3;
            param_506 = _e1041;
            let _e1043 = fg.cv;
            param_507 = _e1043;
            param_508 = 1f;
            let _e1044 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_505), (&param_506), (&param_507), (&param_508));
            frL = _e1044;
        }
    }
    let _e1046 = fuv_5[0u];
    let _e1047 = (_e1046 >= 0f);
    phi_8277_ = _e1047;
    if _e1047 {
        let _e1049 = fuv_5[0u];
        phi_8277_ = (_e1049 <= 1f);
    }
    let _e1052 = phi_8277_;
    phi_8283_ = _e1052;
    if _e1052 {
        let _e1054 = fuv_5[1u];
        phi_8283_ = (_e1054 >= 0f);
    }
    let _e1057 = phi_8283_;
    phi_8289_ = _e1057;
    if _e1057 {
        let _e1059 = fuv_5[1u];
        phi_8289_ = (_e1059 <= 1f);
    }
    let _e1062 = phi_8289_;
    inCrop = _e1062;
    let _e1063 = size_3;
    ep = (vec2(1.5f) / _e1063);
    let _e1066 = inCrop;
    let _e1067 = !(_e1066);
    phi_8305_ = _e1067;
    if !(_e1067) {
        let _e1070 = uv_10[0u];
        let _e1072 = ep[0u];
        phi_8305_ = (_e1070 < -(_e1072));
    }
    let _e1076 = phi_8305_;
    phi_8315_ = _e1076;
    if !(_e1076) {
        let _e1079 = uv_10[1u];
        let _e1081 = ep[1u];
        phi_8315_ = (_e1079 < -(_e1081));
    }
    let _e1085 = phi_8315_;
    phi_8325_ = _e1085;
    if !(_e1085) {
        let _e1088 = uv_10[0u];
        let _e1090 = ep[0u];
        phi_8325_ = (_e1088 > (1f + _e1090));
    }
    let _e1094 = phi_8325_;
    phi_8335_ = _e1094;
    if !(_e1094) {
        let _e1097 = uv_10[1u];
        let _e1099 = ep[1u];
        phi_8335_ = (_e1097 > (1f + _e1099));
    }
    let _e1103 = phi_8335_;
    if _e1103 {
        let _e1105 = fg.on;
        if !(_e1105) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1109 = unnamed_7.B_X.hdr;
            if (_e1109 < 0.5f) {
                let _e1111 = gid;
                let _e1114 = unnamed.TILE;
                let _e1118 = bgc;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1111) - bitcast<vec2<i32>>(_e1114.xy)), _e1118);
            } else {
                let _e1119 = gid;
                let _e1122 = unnamed.TILE;
                let _e1128 = unnamed_7.B_X.r5_;
                if (_e1128 > 0.5f) {
                    let _e1130 = bgc;
                    param_509 = _e1130.xyz;
                    let _e1132 = srgb2p3_u0028_vf3_u003b((&param_509));
                    local_27 = _e1132;
                } else {
                    let _e1133 = bgc;
                    local_27 = _e1133.xyz;
                }
                let _e1135 = local_27;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1119) - bitcast<vec2<i32>>(_e1122.xy)), vec4<f32>(_e1135.x, _e1135.y, _e1135.z, 1f));
                let _e1140 = gid;
                let _e1143 = unnamed.TILE;
                let _e1147 = bgc;
                param_510 = _e1147.xyz;
                let _e1149 = s2l_u0028_vf3_u003b((&param_510));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1140) - bitcast<vec2<i32>>(_e1143.xy)), vec4<f32>(_e1149.x, _e1149.y, _e1149.z, 1f));
            }
            return;
        }
        let _e1154 = frL;
        fo_1 = clamp(_e1154.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1159 = unnamed_7.B_X.hdr;
        if (_e1159 < 0.5f) {
            let _e1161 = gid;
            let _e1164 = unnamed.TILE;
            let _e1168 = fo_1;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1161) - bitcast<vec2<i32>>(_e1164.xy)), vec4<f32>(_e1168.x, _e1168.y, _e1168.z, 1f));
            return;
        }
        let _e1173 = gid;
        let _e1176 = unnamed.TILE;
        let _e1182 = unnamed_7.B_X.r5_;
        if (_e1182 > 0.5f) {
            let _e1184 = fo_1;
            param_511 = _e1184;
            let _e1185 = srgb2p3_u0028_vf3_u003b((&param_511));
            local_28 = _e1185;
        } else {
            let _e1186 = fo_1;
            local_28 = _e1186;
        }
        let _e1187 = local_28;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e1173) - bitcast<vec2<i32>>(_e1176.xy)), vec4<f32>(_e1187.x, _e1187.y, _e1187.z, 1f));
        let _e1192 = gid;
        let _e1195 = unnamed.TILE;
        let _e1199 = fo_1;
        param_512 = _e1199;
        let _e1200 = s2l_u0028_vf3_u003b((&param_512));
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1192) - bitcast<vec2<i32>>(_e1195.xy)), vec4<f32>(_e1200.x, _e1200.y, _e1200.z, 1f));
        return;
    }
    let _e1206 = size_3[0u];
    let _e1208 = size_3[1u];
    maxdim = max(_e1206, _e1208);
    let _e1210 = uv_10;
    let _e1211 = textureSampleLevel(T_src, sLin, _e1210, 0f);
    param_513 = _e1211;
    let _e1212 = srcFix_u0028_vf4_u003b((&param_513));
    wide0_ = _e1212.xyz;
    let _e1214 = wide0_;
    base_1 = clamp(_e1214, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1218 = unnamed_7.B_X.r4_;
    if (_e1218 > 0.5f) {
        let _e1220 = wide0_;
        let _e1221 = base_1;
        let _e1225 = wide0_[0u];
        let _e1227 = wide0_[1u];
        let _e1229 = wide0_[2u];
        wide = (clamp((_e1220 - _e1221), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1225, min(_e1227, _e1229)))));
    }
    let _e1237 = unnamed_7.B_X.r3_;
    if (_e1237 > 0.5f) {
        let _e1239 = uv_10;
        let _e1240 = textureSampleLevel(T_personT, sLin, _e1239, 0f);
        local_29 = _e1240.x;
    } else {
        local_29 = 0f;
    }
    let _e1242 = local_29;
    pmV = _e1242;
    let _e1245 = unnamed_2.B_P[38i];
    if (_e1245 > 0f) {
        let _e1247 = fuv_5;
        dv_1 = (_e1247 - vec2(0.5f));
        let _e1252 = unnamed_2.B_P[38i];
        ak = (_e1252 * 0.012f);
        let _e1254 = base_1;
        ab_1 = _e1254;
        let _e1257 = unnamed_7.B_X.offX;
        let _e1260 = unnamed_7.B_X.offY;
        o_2 = vec2<f32>(_e1257, _e1260);
        let _e1262 = fuv_5;
        let _e1263 = dv_1;
        let _e1264 = ak;
        let _e1269 = outSize_7;
        let _e1271 = o_2;
        da = ((((_e1262 + (_e1263 * _e1264)) - vec2(0.5f)) * _e1269) + _e1271);
        let _e1273 = fuv_5;
        let _e1274 = dv_1;
        let _e1275 = ak;
        let _e1280 = outSize_7;
        let _e1282 = o_2;
        db = ((((_e1273 - (_e1274 * _e1275)) - vec2(0.5f)) * _e1280) + _e1282);
        let _e1284 = size_3;
        let _e1288 = unnamed_7.B_X.m0_;
        let _e1290 = da[0u];
        let _e1294 = unnamed_7.B_X.m1_;
        let _e1296 = da[1u];
        let _e1301 = unnamed_7.B_X.m2_;
        let _e1303 = da[0u];
        let _e1307 = unnamed_7.B_X.m3_;
        let _e1309 = da[1u];
        let _e1314 = size_3;
        ua = (((_e1284 * 0.5f) + vec2<f32>(((_e1288 * _e1290) + (_e1294 * _e1296)), ((_e1301 * _e1303) + (_e1307 * _e1309)))) / _e1314);
        let _e1316 = size_3;
        let _e1320 = unnamed_7.B_X.m0_;
        let _e1322 = db[0u];
        let _e1326 = unnamed_7.B_X.m1_;
        let _e1328 = db[1u];
        let _e1333 = unnamed_7.B_X.m2_;
        let _e1335 = db[0u];
        let _e1339 = unnamed_7.B_X.m3_;
        let _e1341 = db[1u];
        let _e1346 = size_3;
        ub = (((_e1316 * 0.5f) + vec2<f32>(((_e1320 * _e1322) + (_e1326 * _e1328)), ((_e1333 * _e1335) + (_e1339 * _e1341)))) / _e1346);
        let _e1348 = ua;
        let _e1349 = textureSampleLevel(T_src, sLin, _e1348, 0f);
        param_514 = _e1349;
        let _e1350 = srcFix_u0028_vf4_u003b((&param_514));
        ab_1[0u] = clamp(_e1350.x, 0f, 1f);
        let _e1354 = ub;
        let _e1355 = textureSampleLevel(T_src, sLin, _e1354, 0f);
        param_515 = _e1355;
        let _e1356 = srcFix_u0028_vf4_u003b((&param_515));
        ab_1[2u] = clamp(_e1356.z, 0f, 1f);
        let _e1360 = base_1;
        let _e1361 = ab_1;
        let _e1364 = unnamed_2.B_P[39i];
        base_1 = mix(_e1360, _e1361, vec3(_e1364));
    }
    let _e1369 = unnamed_7.B_X.m0_;
    let _e1372 = unnamed_7.B_X.m1_;
    let _e1375 = unnamed_7.B_X.m2_;
    let _e1378 = unnamed_7.B_X.m3_;
    let _e1380 = base_1;
    param_516 = _e1380;
    let _e1381 = uv_10;
    param_517 = _e1381;
    let _e1382 = fuv_5;
    param_518 = _e1382;
    let _e1383 = outSize_7;
    param_519 = _e1383;
    let _e1384 = size_3;
    param_520 = _e1384;
    param_521 = vec4<f32>(_e1369, _e1372, _e1375, _e1378);
    let _e1385 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521));
    base_1 = _e1385;
    let _e1386 = base_1;
    org = _e1386;
    let _e1387 = base_1;
    c_22 = _e1387;
    let _e1390 = unnamed_2.B_P[6i];
    if (_e1390 > 0f) {
        let _e1393 = outSize_7[0u];
        let _e1395 = outSize_7[1u];
        let _e1399 = unnamed_7.B_X.grainScale;
        let _e1405 = unnamed_7.B_X.grainScale;
        let _e1406 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1393, _e1395) * _e1399) / 1600f))) / (_e1406 * _e1405));
        let _e1410 = uv_10;
        let _e1412 = t_3[0u];
        let _e1415 = textureSampleLevel(T_src, sLin, (_e1410 + vec2<f32>(_e1412, 0f)), 0f);
        param_522 = _e1415;
        let _e1416 = srcFix_u0028_vf4_u003b((&param_522));
        let _e1419 = uv_10;
        let _e1421 = t_3[0u];
        let _e1424 = textureSampleLevel(T_src, sLin, (_e1419 - vec2<f32>(_e1421, 0f)), 0f);
        param_523 = _e1424;
        let _e1425 = srcFix_u0028_vf4_u003b((&param_523));
        let _e1429 = uv_10;
        let _e1431 = t_3[1u];
        let _e1434 = textureSampleLevel(T_src, sLin, (_e1429 + vec2<f32>(0f, _e1431)), 0f);
        param_524 = _e1434;
        let _e1435 = srcFix_u0028_vf4_u003b((&param_524));
        let _e1439 = uv_10;
        let _e1441 = t_3[1u];
        let _e1444 = textureSampleLevel(T_src, sLin, (_e1439 - vec2<f32>(0f, _e1441)), 0f);
        param_525 = _e1444;
        let _e1445 = srcFix_u0028_vf4_u003b((&param_525));
        bl_1 = ((((clamp(_e1416.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1425.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1435.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1445.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1450 = c_22;
        let _e1451 = bl_1;
        let _e1455 = unnamed_2.B_P[6i];
        let _e1458 = c_22;
        c_22 = (_e1458 + (((_e1450 - _e1451) * _e1455) * 2f));
    }
    let _e1462 = unnamed_2.B_P[7i];
    if (abs(_e1462) > 0.001f) {
        let _e1465 = maxdim;
        lod_10 = clamp(log2((_e1465 / 120f)), 2f, 9f);
        let _e1469 = uv_10;
        let _e1470 = lod_10;
        let _e1473 = unnamed_7.B_X.blurScale;
        let _e1476 = textureSampleLevel(T_blurT, sLin, _e1469, max((_e1470 - _e1473), 0f));
        bl_2 = clamp(_e1476.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1479 = c_22;
        lb = dot(_e1479, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1481 = bl_2;
        lbl = dot(_e1481, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1483 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1483, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1491 = lb;
        let _e1492 = lbl;
        let _e1496 = unnamed_2.B_P[7i];
        let _e1499 = mm;
        let _e1501 = c_22;
        c_22 = (_e1501 + vec3(((((_e1491 - _e1492) * _e1496) * 1.6f) * _e1499)));
    }
    let _e1506 = unnamed_7.B_X.r0_;
    if (_e1506 > 0.5f) {
        let _e1508 = c_22;
        param_526 = _e1508;
        let _e1509 = uv_10;
        param_527 = _e1509;
        let _e1510 = fuv_5;
        param_528 = _e1510;
        let _e1511 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_526), (&param_527), (&param_528));
        c_22 = _e1511;
    }
    let _e1514 = unnamed_2.B_P[20i];
    let _e1515 = (_e1514 > 0f);
    phi_8849_ = _e1515;
    if !(_e1515) {
        let _e1519 = unnamed_2.B_P[26i];
        phi_8849_ = (_e1519 > 0f);
    }
    let _e1522 = phi_8849_;
    if _e1522 {
        let _e1523 = maxdim;
        texLong = _e1523;
        let _e1526 = unnamed_2.B_P[20i];
        if (_e1526 > 0f) {
            let _e1528 = c_22;
            c0_ = _e1528;
            let _e1529 = texLong;
            let _e1532 = unnamed_2.B_P[21i];
            let _e1538 = uv_10;
            param_529 = _e1538;
            param_530 = clamp(log2((_e1529 * (0.012f + (0.05f * _e1532)))), 2f, 9f);
            let _e1539 = size_3;
            param_531 = _e1539;
            let _e1542 = unnamed_7.B_X.blurScale;
            param_532 = _e1542;
            let _e1543 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_529), (&param_530), (&param_531), (&param_532));
            bl_3 = _e1543;
            let _e1544 = bl_3;
            let _e1545 = bl_3;
            gc_2 = (_e1544 * smoothstep(0.2f, 0.85f, dot(_e1545, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1549 = c_22;
            let _e1552 = gc_2;
            let _e1555 = unnamed_2.B_P[20i];
            c_22 = (vec3(1f) - ((vec3(1f) - _e1549) * (vec3(1f) - clamp(((_e1552 * _e1555) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1564 = c_22;
            let _e1565 = bl_3;
            let _e1568 = unnamed_2.B_P[20i];
            c_22 = mix(_e1564, _e1565, vec3((_e1568 * 0.18f)));
            let _e1572 = c0_;
            let _e1573 = c_22;
            let _e1576 = unnamed_2.B_P[22i];
            c_22 = mix(_e1572, _e1573, vec3(_e1576));
        }
        let _e1581 = unnamed_2.B_P[26i];
        if (_e1581 > 0f) {
            let _e1583 = texLong;
            let _e1586 = unnamed_2.B_P[27i];
            let _e1592 = uv_10;
            param_533 = _e1592;
            param_534 = clamp(log2((_e1583 * (0.012f + (0.036f * _e1586)))), 2f, 9f);
            let _e1593 = size_3;
            param_535 = _e1593;
            let _e1596 = unnamed_7.B_X.blurScale;
            param_536 = _e1596;
            let _e1597 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_533), (&param_534), (&param_535), (&param_536));
            hb_1 = _e1597;
            let _e1598 = hb_1;
            let _e1604 = unnamed_2.B_P[26i];
            let _e1608 = unnamed_2.B_P[28i];
            let _e1611 = c_22;
            c_22 = (_e1611 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1598, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1604) * _e1608) * 0.6f));
        }
    }
    let _e1615 = unnamed_2.B_P[23i];
    if (_e1615 > 0f) {
        let _e1617 = c_22;
        d0_ = _e1617;
        let _e1618 = maxdim;
        let _e1621 = unnamed_2.B_P[24i];
        let _e1627 = uv_10;
        param_537 = _e1627;
        param_538 = clamp(log2((_e1618 * (0.01f + (0.075f * _e1621)))), 2f, 9f);
        let _e1628 = size_3;
        param_539 = _e1628;
        let _e1631 = unnamed_7.B_X.blurScale;
        param_540 = _e1631;
        let _e1632 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_537), (&param_538), (&param_539), (&param_540));
        bd = _e1632;
        let _e1633 = bd;
        lbd = dot(_e1633, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1635 = lbd;
        let _e1637 = bd;
        let _e1640 = unnamed_2.B_P[23i];
        let _e1647 = unnamed_2.B_P[23i];
        bs = (mix(vec3(_e1635), _e1637, vec3((1f + (0.3f * _e1640)))) * (1f + (0.45f * _e1647)));
        let _e1651 = c_22;
        let _e1654 = bs;
        let _e1657 = unnamed_2.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1651) * (vec3(1f) - clamp((_e1654 * (0.85f * _e1657)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1666 = c_22;
        let _e1667 = bd;
        let _e1670 = unnamed_2.B_P[23i];
        soft = mix(_e1666, _e1667, vec3((0.62f * _e1670)));
        let _e1674 = scr;
        let _e1675 = soft;
        c_22 = mix(_e1674, _e1675, vec3(0.45f));
        let _e1678 = c_22;
        let _e1679 = c_22;
        let _e1684 = unnamed_2.B_P[23i];
        c_22 = mix(_e1678, vec3(dot(_e1679, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1684)));
        let _e1688 = d0_;
        let _e1689 = c_22;
        let _e1692 = unnamed_2.B_P[25i];
        c_22 = mix(_e1688, _e1689, vec3(_e1692));
    }
    let _e1698 = unnamed_3.B_LY[0i][0u];
    if (_e1698 > 0.5f) {
        let _e1700 = c_22;
        param_541 = _e1700;
        let _e1701 = fuv_5;
        param_542 = _e1701;
        param_543 = 0i;
        let _e1702 = outSize_7;
        param_544 = _e1702;
        let _e1705 = unnamed_7.B_X.dustLod;
        param_545 = _e1705;
        let _e1706 = pmV;
        param_546 = _e1706;
        let _e1707 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_541), (&param_542), (&param_543), (&param_544), (&param_545), (&param_546));
        cl0_ = _e1707;
        let _e1708 = cl0_;
        let _e1709 = c_22;
        let _e1711 = org;
        org = (_e1711 + (_e1708 - _e1709));
        let _e1713 = cl0_;
        c_22 = _e1713;
    }
    lunaH = 0f;
    let _e1716 = unnamed_7.B_X.mnR;
    if (_e1716 > 0f) {
        let _e1718 = sp_3;
        let _e1721 = unnamed_7.B_X.mnX;
        let _e1724 = unnamed_7.B_X.mnY;
        let _e1726 = size_3;
        let _e1731 = unnamed_7.B_X.mnR;
        let _e1732 = maxdim;
        q_8 = ((_e1718 - (vec2<f32>(_e1721, _e1724) * _e1726)) / vec2((_e1731 * _e1732)));
        let _e1736 = q_8;
        d_2 = length(_e1736);
        let _e1738 = wide0_;
        b0_ = clamp(_e1738, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        back = vec3<f32>(0f, 0f, 0f);
        let _e1740 = b0_;
        y0_ = dot(_e1740, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        isSky = 1f;
        let _e1742 = d_2;
        let _e1745 = unnamed_7.B_X.mnZone;
        if (_e1742 < _e1745) {
            let _e1749 = unnamed_7.B_X.mnA0_;
            let _e1752 = unnamed_7.B_X.mnA1_;
            let _e1755 = unnamed_7.B_X.mnA2_;
            let _e1759 = unnamed_7.B_X.mnB0_;
            let _e1762 = unnamed_7.B_X.mnB1_;
            let _e1765 = unnamed_7.B_X.mnB2_;
            let _e1768 = q_8[0u];
            let _e1773 = unnamed_7.B_X.mnC0_;
            let _e1776 = unnamed_7.B_X.mnC1_;
            let _e1779 = unnamed_7.B_X.mnC2_;
            let _e1782 = q_8[1u];
            let _e1787 = unnamed_7.B_X.mnD0_;
            let _e1790 = unnamed_7.B_X.mnD1_;
            let _e1793 = unnamed_7.B_X.mnD2_;
            let _e1796 = q_8[0u];
            let _e1798 = q_8[0u];
            let _e1801 = q_8[1u];
            let _e1803 = q_8[1u];
            let _e1810 = unnamed_7.B_X.mnE0_;
            let _e1813 = unnamed_7.B_X.mnE1_;
            let _e1816 = unnamed_7.B_X.mnE2_;
            let _e1819 = q_8[0u];
            let _e1822 = q_8[1u];
            S_3 = clamp(((((vec3<f32>(_e1749, _e1752, _e1755) + (vec3<f32>(_e1759, _e1762, _e1765) * _e1768)) + (vec3<f32>(_e1773, _e1776, _e1779) * _e1782)) + (vec3<f32>(_e1787, _e1790, _e1793) * ((_e1796 * _e1798) - (_e1801 * _e1803)))) + (vec3<f32>(_e1810, _e1813, _e1816) * ((2f * _e1819) * _e1822))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1827 = S_3;
            ring0_ = dot(_e1827, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1831 = unnamed_7.B_X.mnT;
            let _e1834 = unnamed_7.B_X.mnLow;
            let _e1837 = unnamed_7.B_X.mnMid;
            let _e1841 = unnamed_7.B_X.mnK;
            let _e1844 = ring0_;
            let _e1848 = unnamed_7.B_X.mnLow;
            let _e1849 = ring0_;
            a0_1 = clamp((((_e1831 * pow((_e1834 / _e1837), _e1841)) - _e1844) / max((_e1848 - _e1849), 0.001f)), 0.12f, 1f);
            let _e1854 = a0_1;
            let _e1858 = unnamed_7.B_X.mnOut;
            stay = (1f - ((1f - _e1854) * _e1858));
            let _e1861 = d_2;
            e_10 = (_e1861 - 1.15f);
            let _e1865 = unnamed_7.B_X.mnGR;
            let _e1868 = unnamed_7.B_X.mnGG;
            let _e1871 = unnamed_7.B_X.mnGB;
            let _e1875 = unnamed_7.B_X.mnG0_;
            let _e1876 = e_10;
            if (_e1876 > 0f) {
                let _e1878 = e_10;
                let _e1881 = unnamed_7.B_X.mnG1_;
                let _e1882 = e_10;
                let _e1885 = unnamed_7.B_X.mnG2_;
                local_30 = (_e1878 * (_e1881 + (_e1882 * _e1885)));
            } else {
                let _e1889 = e_10;
                let _e1893 = unnamed_7.B_X.mnG1_;
                local_30 = (max(_e1889, -0.3f) * max(_e1893, -1.2f));
            }
            let _e1896 = local_30;
            glow = (vec3<f32>(_e1865, _e1868, _e1871) * exp((_e1875 + _e1896)));
            let _e1900 = ring0_;
            shine = _e1900;
            let _e1903 = unnamed_7.B_X.mnGG;
            let _e1905 = d_2;
            if ((_e1903 > 0f) && (_e1905 > 0.75f)) {
                let _e1908 = S_3;
                param_547 = _e1908;
                let _e1909 = s2l_u0028_vf3_u003b((&param_547));
                let _e1910 = glow;
                param_548 = (_e1909 + _e1910);
                let _e1912 = l2s_u0028_vf3_u003b((&param_548));
                shine = dot(_e1912, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
                let _e1914 = S_3;
                param_549 = _e1914;
                let _e1915 = s2l_u0028_vf3_u003b((&param_549));
                let _e1916 = glow;
                let _e1917 = stay;
                let _e1918 = d_2;
                param_550 = (_e1915 + (_e1916 * (_e1917 * smoothstep(0.75f, 0.9f, _e1918))));
                let _e1923 = l2s_u0028_vf3_u003b((&param_550));
                S_3 = _e1923;
            }
            let _e1924 = S_3;
            back = _e1924;
            let _e1925 = S_3;
            ring_1 = dot(_e1925, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1929 = unnamed_7.B_X.mnLow;
            let _e1930 = ring_1;
            gap = max((_e1929 - _e1930), 0.001f);
            let _e1933 = y0_;
            let _e1934 = ring_1;
            let _e1937 = gap;
            t_4 = (max((_e1933 - _e1934), 0f) / _e1937);
            let _e1941 = unnamed_7.B_X.mnT;
            let _e1944 = unnamed_7.B_X.mnLow;
            let _e1947 = unnamed_7.B_X.mnMid;
            let _e1951 = unnamed_7.B_X.mnK;
            let _e1954 = ring_1;
            let _e1955 = gap;
            low = max((_e1941 * pow((_e1944 / _e1947), _e1951)), (_e1954 + (0.08f * _e1955)));
            let _e1959 = low;
            let _e1960 = ring_1;
            let _e1962 = gap;
            a_15 = ((((_e1959 - _e1960) / _e1962) - 0.03f) / 0.97f);
            let _e1966 = b0_;
            m_7 = _e1966;
            let _e1967 = y0_;
            let _e1968 = ring_1;
            if (_e1967 > (_e1968 + 0.00001f)) {
                let _e1971 = y0_;
                let _e1974 = unnamed_7.B_X.mnLow;
                if (_e1971 > _e1974) {
                    let _e1978 = unnamed_7.B_X.mnT;
                    let _e1979 = y0_;
                    let _e1982 = unnamed_7.B_X.mnMid;
                    let _e1986 = unnamed_7.B_X.mnK;
                    let _e1989 = low;
                    local_31 = max((_e1978 * pow((_e1979 / _e1982), _e1986)), _e1989);
                } else {
                    let _e1991 = ring_1;
                    let _e1992 = gap;
                    let _e1993 = a_15;
                    let _e1994 = t_4;
                    let _e1996 = a_15;
                    let _e1999 = t_4;
                    local_31 = (_e1991 + (_e1992 * ((_e1993 * _e1994) + (((1f - _e1996) * 0.03f) * (1f - exp((-(_e1999) / 0.03f)))))));
                }
                let _e2008 = local_31;
                y1_ = _e2008;
                let _e2009 = b0_;
                let _e2010 = y1_;
                let _e2011 = y0_;
                m_7 = (_e2009 * (_e2010 / _e2011));
                let _e2016 = unnamed_7.B_X.mnHalo;
                edge = select(0.97f, 0.85f, (_e2016 > 0f));
                let _e2019 = S_3;
                let _e2020 = b0_;
                let _e2021 = S_3;
                let _e2023 = y1_;
                let _e2024 = ring_1;
                let _e2026 = y0_;
                let _e2027 = ring_1;
                let _e2032 = m_7;
                let _e2034 = y0_;
                let _e2037 = unnamed_7.B_X.mnLow;
                let _e2041 = unnamed_7.B_X.mnMid;
                let _e2044 = unnamed_7.B_X.mnLow;
                let _e2046 = gap;
                let _e2052 = edge;
                let _e2054 = edge;
                let _e2055 = d_2;
                let _e2059 = m_7;
                m_7 = (_e2059 + (((_e2019 + ((_e2020 - _e2021) * ((_e2023 - _e2024) / (_e2026 - _e2027)))) - _e2032) * ((1f - smoothstep(0f, 1f, ((_e2034 - _e2037) / max((_e2041 - _e2044), (0.35f * _e2046))))) * smoothstep((_e2052 - 0.11f), _e2054, _e2055))));
            }
            let _e2061 = d_2;
            let _e2063 = d_2;
            let _e2065 = shine;
            let _e2067 = shine;
            let _e2071 = unnamed_7.B_X.mnLow;
            let _e2072 = shine;
            let _e2077 = y0_;
            far = max(smoothstep(1f, 1.12f, _e2061), (smoothstep(0.82f, 0.9f, _e2063) * (1f - smoothstep((_e2065 + 0.05f), ((_e2067 + 0.08f) + (0.6f * max((_e2071 - _e2072), 0f))), _e2077))));
            let _e2082 = far;
            let _e2083 = (_e2082 > 0f);
            phi_9447_ = _e2083;
            if _e2083 {
                let _e2086 = unnamed_7.B_X.mnGG;
                phi_9447_ = (_e2086 > 0f);
            }
            let _e2089 = phi_9447_;
            if _e2089 {
                let _e2090 = b0_;
                param_551 = _e2090;
                let _e2091 = s2l_u0028_vf3_u003b((&param_551));
                l0_ = max(_e2091, vec3<f32>(0.00001f, 0.00001f, 0.00001f));
                let _e2093 = glow;
                let _e2094 = stay;
                g_4 = (_e2093 * (1f - _e2094));
                let _e2097 = g_4;
                let _e2098 = l0_;
                u_1 = (_e2097 / _e2098);
                let _e2100 = u_1;
                let _e2101 = u_1;
                u_1 = (_e2101 * _e2100);
                let _e2103 = l0_;
                let _e2104 = g_4;
                let _e2105 = u_1;
                let _e2106 = u_1;
                let _e2114 = l0_;
                let _e2115 = S_3;
                param_552 = _e2115;
                let _e2116 = s2l_u0028_vf3_u003b((&param_552));
                let _e2117 = d_2;
                v_8 = max((_e2103 - (_e2104 / sqrt(sqrt((vec3(1f) + (_e2105 * _e2106)))))), min(_e2114, (_e2116 * (0.95f * (1f - smoothstep(1.15f, 1.6f, _e2117))))));
                let _e2124 = m_7;
                let _e2125 = v_8;
                param_553 = _e2125;
                let _e2126 = l2s_u0028_vf3_u003b((&param_553));
                let _e2127 = far;
                m_7 = mix(_e2124, _e2126, vec3(_e2127));
            }
            let _e2132 = unnamed_7.B_X.mnGG;
            if (_e2132 > 0f) {
                let _e2136 = unnamed_7.B_X.mnZone;
                local_32 = (0.8f * _e2136);
            } else {
                let _e2140 = unnamed_7.B_X.mnZone;
                local_32 = min(1.08f, (0.8f * _e2140));
            }
            let _e2143 = local_32;
            let _e2146 = unnamed_7.B_X.mnZone;
            let _e2147 = d_2;
            let _e2152 = unnamed_2.B_P[50i];
            let _e2159 = unnamed_2.B_P[23i];
            let _e2162 = unnamed_2.B_P[25i];
            w_4 = (((1f - smoothstep(_e2143, _e2146, _e2147)) * (1f - clamp((_e2152 * 8f), 0f, 1f))) * (1f - clamp((_e2159 * _e2162), 0f, 1f)));
            let _e2167 = m_7;
            let _e2168 = b0_;
            let _e2170 = w_4;
            let _e2172 = c_22;
            c_22 = (_e2172 + ((_e2167 - _e2168) * _e2170));
            let _e2174 = w_4;
            let _e2177 = unnamed_7.B_X.mnDim;
            let _e2179 = t_4;
            lunaH = ((_e2174 * _e2177) * min(_e2179, 1f));
            let _e2182 = d_2;
            let _e2184 = y0_;
            let _e2185 = shine;
            let _e2189 = unnamed_7.B_X.mnLow;
            let _e2190 = shine;
            isSky = max(smoothstep(0.93f, 1.03f, _e2182), (1f - clamp(((_e2184 - _e2185) / max((_e2189 - _e2190), 0.02f)), 0f, 1f)));
        }
        let _e2199 = unnamed_7.B_X.mnAdd;
        let _e2201 = d_2;
        if ((_e2199 > 0f) && (_e2201 < 12f)) {
            let _e2204 = q_8;
            let _e2207 = unnamed_7.B_X.mnLitX;
            let _e2210 = unnamed_7.B_X.mnLitY;
            let _e2216 = unnamed_7.B_X.mnLitR;
            let _e2221 = unnamed_7.B_X.mnWide;
            x_11 = (max((length((_e2204 - vec2<f32>(_e2207, _e2210))) - _e2216), 0f) / _e2221);
            let _e2225 = unnamed_7.B_X.mnHR;
            let _e2228 = unnamed_7.B_X.mnHG;
            let _e2231 = unnamed_7.B_X.mnHB;
            let _e2235 = unnamed_7.B_X.mnAdd;
            let _e2236 = x_11;
            let _e2240 = x_11;
            let _e2246 = d_2;
            g_5 = (vec3<f32>(_e2225, _e2228, _e2231) * ((_e2235 * ((0.5f * exp((-1.6f * _e2236))) + (0.5f * exp((-0.45f * _e2240))))) * (1f - smoothstep(7f, 12f, _e2246))));
            let _e2251 = c_22;
            param_554 = clamp(_e2251, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e2253 = s2l_u0028_vf3_u003b((&param_554));
            l0_1 = _e2253;
            let _e2254 = l0_1;
            let _e2255 = g_5;
            let _e2256 = isSky;
            let _e2258 = l0_1;
            param_555 = (_e2254 + ((_e2255 * _e2256) * (vec3(1f) - _e2258)));
            let _e2263 = l2s_u0028_vf3_u003b((&param_555));
            let _e2264 = l0_1;
            param_556 = _e2264;
            let _e2265 = l2s_u0028_vf3_u003b((&param_556));
            let _e2267 = c_22;
            c_22 = (_e2267 + (_e2263 - _e2265));
            let _e2269 = back;
            param_557 = _e2269;
            let _e2270 = s2l_u0028_vf3_u003b((&param_557));
            l0_1 = _e2270;
            let _e2271 = l0_1;
            let _e2272 = g_5;
            let _e2273 = l0_1;
            param_558 = (_e2271 + (_e2272 * (vec3(1f) - _e2273)));
            let _e2278 = l2s_u0028_vf3_u003b((&param_558));
            let _e2279 = c_22;
            let _e2282 = d_2;
            let _e2284 = d_2;
            let _e2289 = c_22;
            c_22 = (_e2289 + (max((_e2278 - _e2279), vec3<f32>(0f, 0f, 0f)) * (smoothstep(0.8f, 0.92f, _e2282) * (1f - smoothstep(1.1f, 1.4f, _e2284)))));
        }
    }
    let _e2293 = unnamed_7.B_X.lutAmt;
    withLut = (_e2293 > 0f);
    let _e2297 = unnamed_2.B_P[17i];
    let _e2300 = unnamed_2.B_P[19i];
    let _e2304 = unnamed_2.B_P[29i];
    let _e2308 = unnamed_2.B_P[34i];
    let _e2313 = unnamed_2.B_P[26i];
    let _e2317 = unnamed_2.B_P[28i];
    let _e2322 = unnamed_2.B_P[20i];
    let _e2326 = unnamed_2.B_P[22i];
    let _e2331 = unnamed_2.B_P[23i];
    let _e2335 = unnamed_2.B_P[25i];
    riskX = (((((_e2297 * _e2300) + ((0.5f * _e2304) * _e2308)) + ((0.4f * _e2313) * _e2317)) + ((0.3f * _e2322) * _e2326)) + ((0.25f * _e2331) * _e2335));
    let _e2338 = c_22;
    param_559 = _e2338;
    let _e2339 = toLin22_u0028_vf3_u003b((&param_559));
    lin_1 = _e2339;
    let _e2342 = unnamed_2.B_P[0i];
    let _e2344 = lin_1;
    lin_1 = (_e2344 * exp2(_e2342));
    let _e2348 = unnamed_2.B_P[8i];
    let _e2352 = lin_1[0u];
    lin_1[0u] = (_e2352 * (1f + (_e2348 * 0.3f)));
    let _e2357 = unnamed_2.B_P[8i];
    let _e2361 = lin_1[2u];
    lin_1[2u] = (_e2361 * (1f - (_e2357 * 0.3f)));
    let _e2366 = unnamed_2.B_P[9i];
    let _e2370 = lin_1[1u];
    lin_1[1u] = (_e2370 * (1f - (_e2366 * 0.15f)));
    let _e2375 = unnamed_2.B_P[9i];
    let _e2379 = lin_1[0u];
    lin_1[0u] = (_e2379 * (1f + (_e2375 * 0.05f)));
    let _e2384 = unnamed_2.B_P[9i];
    let _e2388 = lin_1[2u];
    lin_1[2u] = (_e2388 * (1f + (_e2384 * 0.05f)));
    let _e2393 = unnamed_7.B_X.r1_;
    if (_e2393 > 0.5f) {
        let _e2395 = uv_10;
        let _e2396 = textureSampleLevel(T_maskT, sLin, _e2395, 0f);
        mk = _e2396;
        let _e2399 = unnamed_7.B_X.r1_;
        if (_e2399 > 1.5f) {
            let _e2401 = org;
            vv_1 = (_e2401 * 0.5f);
            let _e2403 = vv_1;
            let _e2405 = mk[2u];
            vv_1 = mix(_e2403, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e2405 * 0.75f), 0f, 0.75f)));
            let _e2410 = vv_1;
            let _e2412 = mk[0u];
            vv_1 = mix(_e2410, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e2412 * 0.9f), 0f, 0.9f)));
            let _e2417 = vv_1;
            let _e2419 = mk[1u];
            vv_1 = mix(_e2417, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e2419 * 0.9f), 0f, 0.9f)));
            let _e2426 = unnamed_7.B_X.hdr;
            if (_e2426 < 0.5f) {
                let _e2428 = gid;
                let _e2431 = unnamed.TILE;
                let _e2435 = vv_1;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2428) - bitcast<vec2<i32>>(_e2431.xy)), vec4<f32>(_e2435.x, _e2435.y, _e2435.z, 1f));
            } else {
                let _e2440 = gid;
                let _e2443 = unnamed.TILE;
                let _e2447 = vv_1;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e2440) - bitcast<vec2<i32>>(_e2443.xy)), vec4<f32>(_e2447.x, _e2447.y, _e2447.z, 1f));
                let _e2452 = gid;
                let _e2455 = unnamed.TILE;
                let _e2459 = vv_1;
                param_560 = _e2459;
                let _e2460 = s2l_u0028_vf3_u003b((&param_560));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e2452) - bitcast<vec2<i32>>(_e2455.xy)), vec4<f32>(_e2460.x, _e2460.y, _e2460.z, 1f));
            }
            return;
        }
        let _e2466 = mk[1u];
        let _e2469 = lin_1;
        lin_1 = (_e2469 * exp2((-2.2f * _e2466)));
        let _e2471 = lin_1;
        lc2_ = clamp(_e2471, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2473 = lc2_;
        let _e2477 = mk[0u];
        let _e2484 = lc2_;
        let _e2486 = lin_1;
        lin_1 = (_e2486 + ((vec3(1f) - pow((vec3(1f) - _e2473), vec3((1f + (1.9f * _e2477))))) - _e2484));
    }
    let _e2488 = withLut;
    if !(_e2488) {
        let _e2492 = unnamed_2.B_P[17i];
        if (_e2492 > 0f) {
            let _e2494 = lin_1;
            param_561 = _e2494;
            let _e2495 = fuv_5;
            param_562 = _e2495;
            let _e2496 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_561), (&param_562));
            lin_1 = _e2496;
        }
        let _e2499 = unnamed_2.B_P[29i];
        if (_e2499 > 0f) {
            let _e2501 = fuv_5;
            param_563 = _e2501;
            let _e2502 = outSize_7;
            param_564 = _e2502;
            let _e2503 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_563), (&param_564));
            let _e2506 = unnamed_2.B_P[34i];
            let _e2508 = lin_1;
            lin_1 = (_e2508 + (_e2503 * _e2506));
        }
    }
    let _e2512 = unnamed_2.B_P[0i];
    let _e2515 = withLut;
    let _e2516 = riskX;
    risk = clamp(((0.35f * max(_e2512, 0f)) + select(_e2516, 0f, _e2515)), 0f, 1f);
    let _e2520 = risk;
    if (_e2520 > 0f) {
        let _e2522 = risk;
        let _e2525 = lin_1;
        param_565 = _e2525;
        param_566 = (1f - (0.45f * _e2522));
        let _e2526 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_565), (&param_566));
        lin_1 = _e2526;
    }
    let _e2527 = lin_1;
    param_567 = _e2527;
    let _e2528 = toSrgb22_u0028_vf3_u003b((&param_567));
    c_22 = _e2528;
    let _e2531 = unnamed_2.B_P[4i];
    wp = (1f - (_e2531 * 0.2f));
    let _e2536 = unnamed_2.B_P[5i];
    bp = (-(_e2536) * 0.1f);
    let _e2539 = c_22;
    let _e2540 = bp;
    let _e2543 = wp;
    let _e2544 = bp;
    c_22 = ((_e2539 - vec3(_e2540)) / vec3((_e2543 - _e2544)));
    let _e2548 = c_22;
    l_9 = dot(_e2548, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2550 = l_9;
    sm_1 = pow(clamp((1f - _e2550), 0f, 1f), 2f);
    let _e2554 = l_9;
    hm = pow(clamp(_e2554, 0f, 1f), 2f);
    let _e2559 = unnamed_2.B_P[3i];
    let _e2561 = sm_1;
    let _e2563 = c_22;
    c_22 = (_e2563 + vec3(((_e2559 * 0.3f) * _e2561)));
    let _e2568 = unnamed_2.B_P[2i];
    let _e2570 = hm;
    let _e2572 = c_22;
    c_22 = (_e2572 + vec3(((_e2568 * 0.3f) * _e2570)));
    let _e2575 = c_22;
    c_22 = max(_e2575, vec3<f32>(0f, 0f, 0f));
    let _e2579 = unnamed_7.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2579, 0.25f, 0.7f), 0.6f);
    let _e2582 = c_22;
    cc_2 = clamp(_e2582, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2584 = cc_2;
    let _e2586 = pv;
    let _e2589 = cc_2;
    let _e2590 = pv;
    let _e2594 = pv;
    let _e2600 = pv;
    let _e2602 = cc_2;
    param_568 = _e2602;
    param_569 = vec3(_e2600);
    let _e2603 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_568), (&param_569));
    param_570 = vec3<f32>(0f, 0f, 0f);
    param_571 = vec3<f32>(1f, 1f, 1f);
    param_572 = _e2603;
    let _e2604 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_570), (&param_571), (&param_572));
    tt_5 = mix(((_e2584 * 0.5f) / vec3(_e2586)), (vec3(0.5f) + (((_e2589 - vec3(_e2590)) * 0.5f) / vec3((1f - _e2594)))), _e2604);
    let _e2606 = tt_5;
    let _e2607 = tt_5;
    let _e2609 = tt_5;
    ss = ((_e2606 * _e2607) * (vec3(3f) - (_e2609 * 2f)));
    let _e2614 = ss;
    let _e2616 = pv;
    let _e2618 = pv;
    let _e2619 = ss;
    let _e2623 = pv;
    let _e2628 = ss;
    param_573 = _e2628;
    param_574 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2629 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_573), (&param_574));
    param_575 = vec3<f32>(0f, 0f, 0f);
    param_576 = vec3<f32>(1f, 1f, 1f);
    param_577 = _e2629;
    let _e2630 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_575), (&param_576), (&param_577));
    sc_4 = mix(((_e2614 * 2f) * _e2616), (vec3(_e2618) + (((_e2619 - vec3(0.5f)) * 2f) * (1f - _e2623))), _e2630);
    let _e2632 = c_22;
    let _e2633 = sc_4;
    let _e2636 = unnamed_2.B_P[1i];
    c_22 = mix(_e2632, _e2633, vec3(clamp(_e2636, 0f, 1f)));
    let _e2642 = unnamed_2.B_P[1i];
    if (_e2642 < 0f) {
        let _e2644 = c_22;
        let _e2645 = pv;
        let _e2649 = pv;
        let _e2650 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2644 - vec3(_e2645))) / vec3(max(_e2649, (1f - _e2650)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2658 = c_22;
        let _e2659 = pv;
        let _e2663 = unnamed_2.B_P[1i];
        let _e2666 = w_5;
        c_22 = mix(_e2658, vec3(_e2659), (_e2666 * (-(_e2663) * 0.5f)));
    }
    let _e2671 = unnamed_2.B_P[15i];
    if (_e2671 > 0f) {
        let _e2675 = unnamed_2.B_P[15i];
        kn = (1f - (0.5f * pow(_e2675, 0.7f)));
        let _e2679 = c_22;
        let _e2680 = kn;
        over = max((_e2679 - vec3(_e2680)), vec3<f32>(0f, 0f, 0f));
        let _e2684 = c_22;
        let _e2685 = over;
        let _e2687 = kn;
        let _e2689 = over;
        let _e2690 = kn;
        c_22 = ((_e2684 - _e2685) + (tanh((_e2689 / vec3((1f - _e2690)))) * (1f - _e2687)));
    }
    let _e2697 = withLut;
    if !(_e2697) {
        let _e2701 = unnamed_2.B_P[14i];
        if (_e2701 > 0f) {
            let _e2703 = c_22;
            param_578 = _e2703;
            let _e2706 = unnamed_7.B_X.imgBlack;
            param_579 = _e2706;
            let _e2707 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_578), (&param_579));
            c_22 = _e2707;
        }
    }
    let _e2708 = c_22;
    g0_ = dot(_e2708, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2711 = c_22[0u];
    let _e2713 = c_22[1u];
    let _e2715 = c_22[2u];
    let _e2719 = c_22[0u];
    let _e2721 = c_22[1u];
    let _e2723 = c_22[2u];
    satM = (max(_e2711, max(_e2713, _e2715)) - min(_e2719, min(_e2721, _e2723)));
    let _e2729 = unnamed_2.B_P[10i];
    let _e2733 = unnamed_2.B_P[11i];
    let _e2734 = satM;
    k_10 = ((1f + _e2729) * (1f + (_e2733 * (1f - clamp((_e2734 * 1.5f), 0f, 1f)))));
    let _e2741 = k_10;
    dk_2 = (_e2741 - 1f);
    let _e2743 = dk_2;
    if (_e2743 > 0f) {
        let _e2745 = g0_;
        let _e2749 = g0_;
        let _e2754 = dk_2;
        dk_2 = (_e2754 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2745))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2749)))));
    }
    let _e2756 = dk_2;
    k_10 = (1f + _e2756);
    let _e2758 = g0_;
    let _e2760 = c_22;
    let _e2761 = k_10;
    c_22 = max(mix(vec3(_e2758), _e2760, vec3(_e2761)), vec3<f32>(0f, 0f, 0f));
    let _e2765 = withLut;
    if !(_e2765) {
        let _e2769 = unnamed_2.B_P[17i];
        if (_e2769 > 0f) {
            let _e2771 = c_22;
            param_580 = _e2771;
            let _e2772 = flashBurn_u0028_vf3_u003b((&param_580));
            c_22 = _e2772;
        }
    }
    let _e2775 = unnamed_7.B_X.r2_;
    if (_e2775 > 0.5f) {
        let _e2777 = uv_10;
        let _e2778 = textureSampleLevel(T_maskT, sLin, _e2777, 0f);
        local_33 = _e2778.z;
    } else {
        local_33 = 0f;
    }
    let _e2780 = c_22;
    param_581 = _e2780;
    let _e2781 = uv_10;
    param_582 = _e2781;
    let _e2784 = unnamed_7.B_X.skinGain;
    param_583 = _e2784;
    let _e2785 = size_3;
    param_584 = _e2785;
    let _e2788 = unnamed_7.B_X.blurScale;
    param_585 = _e2788;
    let _e2791 = unnamed_7.B_X.r2_;
    param_586 = _e2791;
    let _e2792 = local_33;
    param_587 = _e2792;
    let _e2793 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_581), (&param_582), (&param_583), (&param_584), (&param_585), (&param_586), (&param_587));
    c_22 = _e2793;
    let _e2796 = unnamed_7.B_X.hslAny;
    if (_e2796 > 0.5f) {
        let _e2798 = c_22;
        param_588 = clamp(_e2798, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2800 = rgb2hsv_u0028_vf3_u003b((&param_588));
        hsv = _e2800;
        let _e2802 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2802);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2805 = hsv[0u];
        param_589 = _e2805;
        param_590 = 0f;
        let _e2808 = unnamed_2.B_P[90i];
        param_591 = _e2808;
        let _e2811 = unnamed_2.B_P[98i];
        param_592 = _e2811;
        let _e2814 = unnamed_2.B_P[106i];
        param_593 = _e2814;
        let _e2815 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_589), (&param_590), (&param_591), (&param_592), (&param_593));
        let _e2816 = d_3;
        d_3 = (_e2816 + _e2815);
        let _e2819 = hsv[0u];
        param_594 = _e2819;
        param_595 = 30f;
        let _e2822 = unnamed_2.B_P[91i];
        param_596 = _e2822;
        let _e2825 = unnamed_2.B_P[99i];
        param_597 = _e2825;
        let _e2828 = unnamed_2.B_P[107i];
        param_598 = _e2828;
        let _e2829 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_594), (&param_595), (&param_596), (&param_597), (&param_598));
        let _e2830 = d_3;
        d_3 = (_e2830 + _e2829);
        let _e2833 = hsv[0u];
        param_599 = _e2833;
        param_600 = 60f;
        let _e2836 = unnamed_2.B_P[92i];
        param_601 = _e2836;
        let _e2839 = unnamed_2.B_P[100i];
        param_602 = _e2839;
        let _e2842 = unnamed_2.B_P[108i];
        param_603 = _e2842;
        let _e2843 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_599), (&param_600), (&param_601), (&param_602), (&param_603));
        let _e2844 = d_3;
        d_3 = (_e2844 + _e2843);
        let _e2847 = hsv[0u];
        param_604 = _e2847;
        param_605 = 120f;
        let _e2850 = unnamed_2.B_P[93i];
        param_606 = _e2850;
        let _e2853 = unnamed_2.B_P[101i];
        param_607 = _e2853;
        let _e2856 = unnamed_2.B_P[109i];
        param_608 = _e2856;
        let _e2857 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_604), (&param_605), (&param_606), (&param_607), (&param_608));
        let _e2858 = d_3;
        d_3 = (_e2858 + _e2857);
        let _e2861 = hsv[0u];
        param_609 = _e2861;
        param_610 = 180f;
        let _e2864 = unnamed_2.B_P[94i];
        param_611 = _e2864;
        let _e2867 = unnamed_2.B_P[102i];
        param_612 = _e2867;
        let _e2870 = unnamed_2.B_P[110i];
        param_613 = _e2870;
        let _e2871 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_609), (&param_610), (&param_611), (&param_612), (&param_613));
        let _e2872 = d_3;
        d_3 = (_e2872 + _e2871);
        let _e2875 = hsv[0u];
        param_614 = _e2875;
        param_615 = 240f;
        let _e2878 = unnamed_2.B_P[95i];
        param_616 = _e2878;
        let _e2881 = unnamed_2.B_P[103i];
        param_617 = _e2881;
        let _e2884 = unnamed_2.B_P[111i];
        param_618 = _e2884;
        let _e2885 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_614), (&param_615), (&param_616), (&param_617), (&param_618));
        let _e2886 = d_3;
        d_3 = (_e2886 + _e2885);
        let _e2889 = hsv[0u];
        param_619 = _e2889;
        param_620 = 280f;
        let _e2892 = unnamed_2.B_P[96i];
        param_621 = _e2892;
        let _e2895 = unnamed_2.B_P[104i];
        param_622 = _e2895;
        let _e2898 = unnamed_2.B_P[112i];
        param_623 = _e2898;
        let _e2899 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_619), (&param_620), (&param_621), (&param_622), (&param_623));
        let _e2900 = d_3;
        d_3 = (_e2900 + _e2899);
        let _e2903 = hsv[0u];
        param_624 = _e2903;
        param_625 = 320f;
        let _e2906 = unnamed_2.B_P[97i];
        param_626 = _e2906;
        let _e2909 = unnamed_2.B_P[105i];
        param_627 = _e2909;
        let _e2912 = unnamed_2.B_P[113i];
        param_628 = _e2912;
        let _e2913 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_624), (&param_625), (&param_626), (&param_627), (&param_628));
        let _e2914 = d_3;
        d_3 = (_e2914 + _e2913);
        let _e2917 = hsv[0u];
        let _e2919 = d_3[0u];
        let _e2920 = sw_2;
        hsv[0u] = fract((_e2917 + (((_e2919 * _e2920) * 30f) / 360f)));
        let _e2928 = hsv[1u];
        let _e2930 = d_3[1u];
        let _e2931 = sw_2;
        hsv[1u] = clamp((_e2928 * (1f + (_e2930 * _e2931))), 0f, 1f);
        let _e2938 = hsv[2u];
        let _e2940 = d_3[2u];
        let _e2941 = sw_2;
        hsv[2u] = clamp((_e2938 * (1f + ((_e2940 * _e2941) * 0.5f))), 0f, 1f);
        let _e2948 = hsv;
        param_629 = _e2948;
        let _e2949 = hsv2rgb_u0028_vf3_u003b((&param_629));
        c_22 = _e2949;
    }
    let _e2950 = withLut;
    if _e2950 {
        let _e2951 = c_22;
        q_9 = ((clamp(_e2951, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2956 = q_9;
        let _e2957 = textureSampleLevel(T_lut, sLin, _e2956, 0f);
        lc_1 = _e2957.xyz;
        let _e2959 = c_22;
        let _e2960 = lc_1;
        let _e2961 = c_22;
        let _e2965 = unnamed_7.B_X.lutAmt;
        o_3 = (_e2959 + ((_e2960 - _e2961) * _e2965));
        let _e2970 = unnamed_7.B_X.lutAmt;
        if (_e2970 > 1f) {
            let _e2972 = o_3;
            yo = dot(_e2972, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2974 = c_22;
            let _e2975 = c_22;
            cc_3 = (_e2974 - vec3(dot(_e2975, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2979 = o_3;
            let _e2980 = yo;
            co = (_e2979 - vec3(_e2980));
            let _e2983 = cc_3;
            n_3 = length(_e2983);
            let _e2985 = n_3;
            if (_e2985 > 0.00001f) {
                let _e2987 = cc_3;
                let _e2988 = n_3;
                u_2 = (_e2987 / vec3(_e2988));
                let _e2991 = lc_1;
                let _e2992 = lc_1;
                let _e2996 = u_2;
                pf = min(dot((_e2991 - vec3(dot(_e2992, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2996), 0f);
                let _e2999 = co;
                let _e3000 = u_2;
                po = dot(_e2999, _e3000);
                let _e3002 = po;
                let _e3003 = pf;
                if (_e3002 < _e3003) {
                    let _e3005 = pf;
                    let _e3006 = po;
                    let _e3008 = u_2;
                    let _e3010 = co;
                    co = (_e3010 + (_e3008 * (_e3005 - _e3006)));
                }
            }
            let _e3012 = yo;
            let _e3013 = co;
            o_3 = (vec3(_e3012) + _e3013);
        }
        let _e3016 = o_3;
        c_22 = clamp(_e3016, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3018 = riskX;
        if (_e3018 > 0f) {
            let _e3020 = c_22;
            param_630 = _e3020;
            let _e3021 = toLin22_u0028_vf3_u003b((&param_630));
            l2_ = _e3021;
            let _e3024 = unnamed_2.B_P[17i];
            if (_e3024 > 0f) {
                let _e3026 = l2_;
                param_631 = _e3026;
                let _e3027 = fuv_5;
                param_632 = _e3027;
                let _e3028 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_631), (&param_632));
                l2_ = _e3028;
            }
            let _e3031 = unnamed_2.B_P[29i];
            if (_e3031 > 0f) {
                let _e3033 = fuv_5;
                param_633 = _e3033;
                let _e3034 = outSize_7;
                param_634 = _e3034;
                let _e3035 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_633), (&param_634));
                let _e3038 = unnamed_2.B_P[34i];
                let _e3040 = l2_;
                l2_ = (_e3040 + (_e3035 * _e3038));
            }
            let _e3042 = riskX;
            let _e3046 = l2_;
            param_635 = _e3046;
            param_636 = (1f - (0.45f * min(_e3042, 1f)));
            let _e3047 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_635), (&param_636));
            param_637 = _e3047;
            let _e3048 = toSrgb22_u0028_vf3_u003b((&param_637));
            c_22 = _e3048;
        }
        let _e3051 = unnamed_2.B_P[14i];
        if (_e3051 > 0f) {
            let _e3053 = c_22;
            param_638 = _e3053;
            let _e3056 = unnamed_7.B_X.imgBlack;
            param_639 = _e3056;
            let _e3057 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_638), (&param_639));
            c_22 = _e3057;
        }
        let _e3060 = unnamed_2.B_P[17i];
        if (_e3060 > 0f) {
            let _e3062 = c_22;
            param_640 = _e3062;
            let _e3063 = flashBurn_u0028_vf3_u003b((&param_640));
            c_22 = _e3063;
        }
    }
    let _e3066 = unnamed_2.B_P[75i];
    let _e3067 = (_e3066 > 0f);
    phi_10589_ = _e3067;
    if !(_e3067) {
        let _e3071 = unnamed_2.B_P[77i];
        phi_10589_ = (_e3071 > 0f);
    }
    let _e3074 = phi_10589_;
    phi_10596_ = _e3074;
    if !(_e3074) {
        let _e3078 = unnamed_2.B_P[79i];
        phi_10596_ = (_e3078 > 0f);
    }
    let _e3081 = phi_10596_;
    if _e3081 {
        let _e3082 = c_22;
        c_22 = max(_e3082, vec3<f32>(0f, 0f, 0f));
        let _e3084 = c_22;
        lq = dot(clamp(_e3084, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3087 = lq;
        shM = pow(clamp((1f - _e3087), 0f, 1f), 1.4f);
        let _e3091 = lq;
        hiM = pow(clamp(_e3091, 0f, 1f), 1.4f);
        let _e3094 = lq;
        mdM = (1f - abs(((2f * _e3094) - 1f)));
        let _e3099 = mdM;
        let _e3100 = mdM;
        let _e3102 = mdM;
        mdM = ((_e3099 * _e3100) * (3f - (2f * _e3102)));
        let _e3108 = unnamed_2.B_P[74i];
        param_641 = (_e3108 / 360f);
        let _e3110 = hue2rgb_u0028_f1_u003b((&param_641));
        sc3_ = _e3110;
        let _e3113 = unnamed_2.B_P[76i];
        param_642 = (_e3113 / 360f);
        let _e3115 = hue2rgb_u0028_f1_u003b((&param_642));
        hc3_ = _e3115;
        let _e3118 = unnamed_2.B_P[78i];
        param_643 = (_e3118 / 360f);
        let _e3120 = hue2rgb_u0028_f1_u003b((&param_643));
        mc3_ = _e3120;
        let _e3121 = c_22;
        let _e3122 = sc3_;
        let _e3127 = unnamed_2.B_P[75i];
        let _e3129 = shM;
        let _e3136 = hc3_;
        let _e3141 = unnamed_2.B_P[77i];
        let _e3143 = hiM;
        let _e3150 = mc3_;
        let _e3155 = unnamed_2.B_P[79i];
        let _e3157 = mdM;
        ct = (((_e3121 * (vec3(1f) + ((_e3122 - vec3(1f)) * min(((_e3127 * 0.9f) * _e3129), 1f)))) * (vec3(1f) + ((_e3136 - vec3(1f)) * min(((_e3141 * 0.4f) * _e3143), 1f)))) * (vec3(1f) + ((_e3150 - vec3(1f)) * min(((_e3155 * 0.7f) * _e3157), 1f))));
        let _e3164 = ct;
        let _e3165 = c_22;
        let _e3167 = ct;
        c_22 = (_e3164 * min((dot(_e3165, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e3167, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e3175 = unnamed_7.B_X.capOn;
    if (_e3175 > 0.5f) {
        let _e3177 = org;
        lo_1 = dot(_e3177, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3179 = c_22;
        lc_2 = dot(_e3179, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3181 = c_22;
        let _e3182 = lc_2;
        cn3_ = (_e3181 - vec3(_e3182));
        let _e3185 = org;
        let _e3186 = lo_1;
        co_1 = length((_e3185 - vec3(_e3186)));
        let _e3190 = cn3_;
        cn = length(_e3190);
        let _e3192 = cn;
        if (_e3192 > 0.0001f) {
            let _e3194 = lc_2;
            lq_1 = clamp(_e3194, 0f, 1f);
            let _e3196 = lq_1;
            let _e3199 = lq_1;
            let _e3205 = unnamed_7.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e3196)) * clamp((_e3199 / 0.4f), 0.2f, 1f)) * _e3205);
            let _e3207 = co_1;
            let _e3210 = unnamed_7.B_X.capY;
            let _e3212 = budget;
            allow = ((_e3207 * _e3210) + _e3212);
            let _e3214 = cn;
            let _e3215 = allow;
            xq = (_e3214 / _e3215);
            let _e3217 = xq;
            if (_e3217 < 0.7f) {
                let _e3219 = xq;
                local_34 = _e3219;
            } else {
                let _e3220 = xq;
                local_34 = (0.7f + (0.3f * tanh(((_e3220 - 0.7f) / 0.3f))));
            }
            let _e3226 = local_34;
            yq = _e3226;
            let _e3227 = lc_2;
            let _e3228 = cn3_;
            let _e3229 = yq;
            let _e3230 = allow;
            let _e3232 = cn;
            c_22 = (vec3(_e3227) + (_e3228 * ((_e3229 * _e3230) / _e3232)));
        }
    }
    let _e3239 = unnamed_7.B_X.curveOn;
    if (_e3239 > 0.5f) {
        let _e3241 = c_22;
        q_10 = clamp(_e3241, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3244 = q_10[0u];
        param_644 = _e3244;
        let _e3245 = tbl_u0028_f1_u003b((&param_644));
        param_645 = 256i;
        let _e3247 = q_10[1u];
        param_646 = _e3247;
        let _e3248 = tbl_1_u0028_i1_u003b_f1_u003b((&param_645), (&param_646));
        param_647 = 512i;
        let _e3250 = q_10[2u];
        param_648 = _e3250;
        let _e3251 = tbl_1_u0028_i1_u003b_f1_u003b((&param_647), (&param_648));
        c_22 = vec3<f32>(_e3245, _e3248, _e3251);
    }
    let _e3253 = fuv_5;
    r_7 = (length((_e3253 - vec2(0.5f))) * 1.4142f);
    let _e3260 = unnamed_2.B_P[16i];
    let _e3262 = r_7;
    let _e3266 = c_22;
    c_22 = (_e3266 * (1f + ((_e3260 * 0.8f) * smoothstep(0.25f, 1f, _e3262))));
    let _e3270 = unnamed_2.B_P[35i];
    if (_e3270 > 0f) {
        let _e3273 = fuv_5[0u];
        let _e3275 = fuv_5[1u];
        let _e3278 = outSize_7;
        let _e3281 = outSize_7[0u];
        let _e3283 = outSize_7[1u];
        dq = ((vec2<f32>(_e3273, (1f - _e3275)) * _e3278) / vec2(max(_e3281, _e3283)));
        let _e3287 = dq;
        let _e3290 = unnamed_7.B_X.dustLod;
        let _e3291 = textureSampleLevel(T_dustT, sDust, _e3287, _e3290);
        D_2 = _e3291;
        let _e3294 = unnamed_2.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e3294);
        let _e3298 = unnamed_2.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e3298);
        let _e3301 = D_2[0u];
        let _e3302 = w1_3;
        let _e3305 = D_2[1u];
        let _e3306 = w2_1;
        lt_1 = clamp(((_e3301 * _e3302) + (_e3305 * _e3306)), 0f, 1f);
        let _e3311 = D_2[2u];
        let _e3312 = w1_3;
        let _e3315 = D_2[3u];
        let _e3316 = w2_1;
        dkk = clamp(((_e3311 * _e3312) + (_e3315 * _e3316)), 0f, 1f);
        let _e3320 = c_22;
        let _e3321 = lt_1;
        let _e3324 = unnamed_2.B_P[35i];
        let _e3330 = unnamed_2.B_P[36i];
        c_22 = mix(_e3320, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e3321 * (0.3f + (0.55f * _e3324))) * _e3330)));
        let _e3334 = dkk;
        let _e3337 = unnamed_2.B_P[35i];
        let _e3343 = unnamed_2.B_P[36i];
        let _e3346 = c_22;
        c_22 = (_e3346 * (1f - ((_e3334 * (0.3f + (0.45f * _e3337))) * _e3343)));
    }
    let _e3351 = unnamed_3.B_LY[0i][0u];
    if (_e3351 > 0.5f) {
        let _e3353 = c_22;
        param_649 = _e3353;
        let _e3354 = fuv_5;
        param_650 = _e3354;
        param_651 = 1i;
        let _e3355 = outSize_7;
        param_652 = _e3355;
        let _e3358 = unnamed_7.B_X.dustLod;
        param_653 = _e3358;
        let _e3359 = pmV;
        param_654 = _e3359;
        let _e3360 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_649), (&param_650), (&param_651), (&param_652), (&param_653), (&param_654));
        c_22 = _e3360;
    }
    let _e3363 = unnamed_7.B_X.r4_;
    if (_e3363 > 0.5f) {
        let _e3365 = org;
        let _e3366 = org;
        co_2 = (_e3365 - vec3(dot(_e3366, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3370 = c_22;
        cf_1 = clamp(_e3370, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3372 = cf_1;
        let _e3374 = cf_1;
        cf_1 = (_e3374 - vec3(dot(_e3372, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3377 = cf_1;
        let _e3378 = co_2;
        let _e3380 = co_2;
        let _e3381 = co_2;
        keep = clamp((dot(_e3377, _e3378) / max(dot(_e3380, _e3381), 0.0001f)), 0f, 1f);
        let _e3386 = keep;
        let _e3389 = unnamed_7.B_X.r0_;
        let _e3395 = unnamed_2.B_P[23i];
        let _e3398 = unnamed_2.B_P[25i];
        let _e3403 = wide;
        wide = (_e3403 * ((_e3386 * select(1f, 0f, (_e3389 > 0.5f))) * (1f - clamp((_e3395 * _e3398), 0f, 1f))));
    }
    let _e3407 = unnamed_2.B_P[40i];
    if (_e3407 > 0f) {
        let _e3409 = c_22;
        cg = clamp(_e3409, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3411 = cg;
        lum_1 = dot(_e3411, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3413 = dU;
        let _e3414 = outSize_7;
        let _e3419 = unnamed_7.B_X.grainScale;
        posFull = ((_e3413 + (_e3414 * 0.5f)) * _e3419);
        let _e3421 = posFull;
        param_655 = (_e3421 / vec2(1024f));
        let _e3426 = unnamed_7.B_X.grainLod;
        param_656 = _e3426;
        let _e3427 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_655), (&param_656));
        gt = _e3427;
        let _e3429 = gt[0u];
        g3_ = vec3(_e3429);
        let _e3433 = unnamed_2.B_P[43i];
        if (_e3433 > 0f) {
            let _e3437 = unnamed_2.B_P[43i];
            let _e3441 = gt[0u];
            let _e3446 = unnamed_2.B_P[43i];
            let _e3448 = gt;
            g3_ = ((vec3(_e3441) * sqrt((1f - _e3437))) + (_e3448.yzw * sqrt(_e3446)));
        }
        let _e3452 = lum_1;
        param_657 = _e3452;
        let _e3453 = grainCurve_u0028_f1_u003b((&param_657));
        let _e3456 = cg[0u];
        param_658 = _e3456;
        let _e3457 = grainCurve_u0028_f1_u003b((&param_658));
        let _e3459 = cg[1u];
        param_659 = _e3459;
        let _e3460 = grainCurve_u0028_f1_u003b((&param_659));
        let _e3462 = cg[2u];
        param_660 = _e3462;
        let _e3463 = grainCurve_u0028_f1_u003b((&param_660));
        curve = mix(vec3(_e3453), vec3<f32>(_e3457, _e3460, _e3463), vec3(0.85f));
        let _e3469 = unnamed_7.B_X.refLong;
        ampL = clamp(pow((_e3469 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e3473 = g3_;
        let _e3474 = curve;
        let _e3478 = unnamed_2.B_P[40i];
        let _e3480 = ampL;
        let _e3484 = unnamed_7.B_X.grainGain;
        let _e3486 = lum_1;
        param_661 = _e3486;
        let _e3489 = unnamed_2.B_P[47i];
        param_662 = _e3489;
        let _e3492 = unnamed_2.B_P[48i];
        param_663 = _e3492;
        let _e3495 = unnamed_2.B_P[49i];
        param_664 = _e3495;
        let _e3496 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_661), (&param_662), (&param_663), (&param_664));
        let _e3499 = c_22;
        c_22 = (_e3499 + ((_e3473 * _e3474) * ((((_e3478 * 0.117f) * _e3480) * _e3484) * _e3496)));
    }
    let _e3503 = unnamed_2.B_P[71i];
    if (_e3503 > 0f) {
        let _e3505 = c_22;
        cg_1 = clamp(_e3505, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3507 = cg_1;
        lum_2 = dot(_e3507, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3509 = dU;
        let _e3510 = outSize_7;
        let _e3515 = unnamed_7.B_X.grainScale;
        posFull_1 = ((_e3509 + (_e3510 * 0.5f)) * _e3515);
        let _e3517 = posFull_1;
        param_665 = (_e3517 / vec2(1024f));
        let _e3522 = unnamed_7.B_X.dzGrainLod;
        param_666 = _e3522;
        let _e3523 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_665), (&param_666));
        gt_1 = _e3523;
        let _e3526 = unnamed_2.B_P[73i];
        if (_e3526 < 0.5f) {
            local_35 = 2f;
        } else {
            let _e3530 = unnamed_2.B_P[73i];
            local_35 = floor((_e3530 + 0.5f));
        }
        let _e3533 = local_35;
        gmode = _e3533;
        let _e3534 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3534 > 3.5f));
        let _e3537 = gmode;
        if (_e3537 < 1.5f) {
            local_36 = 0.8f;
        } else {
            let _e3539 = gmode;
            let _e3541 = gmode;
            local_36 = select(1f, 1.6f, ((_e3539 > 2.5f) && (_e3541 < 3.5f)));
        }
        let _e3545 = local_36;
        amul = _e3545;
        let _e3546 = colAmt;
        let _e3550 = gt_1[0u];
        let _e3553 = colAmt;
        let _e3555 = gt_1;
        g3_1 = ((vec3(_e3550) * sqrt((1f - _e3546))) + (_e3555.yzw * sqrt(_e3553)));
        let _e3559 = lum_2;
        let _e3563 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3559))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3563))));
        let _e3568 = g3_1;
        let _e3571 = unnamed_2.B_P[71i];
        let _e3573 = amul;
        let _e3577 = unnamed_7.B_X.dzGrainGain;
        let _e3579 = tw_3;
        let _e3582 = c_22;
        c_22 = (_e3582 + (_e3568 * ((((_e3571 * 0.085f) * _e3573) * _e3577) * _e3579)));
    }
    let _e3584 = c_22;
    res = clamp(_e3584, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3586 = frL;
    frC = clamp(_e3586.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3591 = unnamed_7.B_X.hdr;
    if (_e3591 < 0.5f) {
        let _e3593 = wide;
        let _e3594 = res;
        res = (_e3594 + _e3593);
        let _e3597 = fg.on;
        if _e3597 {
            let _e3598 = res;
            let _e3599 = frC;
            let _e3601 = frL[3u];
            res = mix(_e3598, _e3599, vec3(_e3601));
        }
        let _e3604 = gid;
        let _e3607 = unnamed.TILE;
        let _e3611 = res;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3604) - bitcast<vec2<i32>>(_e3607.xy)), vec4<f32>(_e3611.x, _e3611.y, _e3611.z, 1f));
    }
    let _e3618 = unnamed_7.B_X.hdr;
    if (_e3618 > 0.5f) {
        let _e3621 = res[0u];
        param_667 = _e3621;
        let _e3622 = pcurve_u0028_f1_u003b((&param_667));
        param_668 = 21i;
        let _e3624 = res[1u];
        param_669 = _e3624;
        let _e3625 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_668), (&param_669));
        param_670 = 42i;
        let _e3627 = res[2u];
        param_671 = _e3627;
        let _e3628 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_670), (&param_671));
        pcf = vec3<f32>(_e3622, _e3625, _e3628);
        let _e3631 = res[0u];
        param_672 = _e3631;
        let _e3632 = pcurve_2_u0028_f1_u003b((&param_672));
        let _e3634 = res[1u];
        param_673 = _e3634;
        let _e3635 = pcurve_2_u0028_f1_u003b((&param_673));
        let _e3637 = res[2u];
        param_674 = _e3637;
        let _e3638 = pcurve_2_u0028_f1_u003b((&param_674));
        pcn = vec3<f32>(_e3632, _e3635, _e3638);
        let _e3640 = pcn;
        let _e3641 = pcf;
        let _e3644 = unnamed_7.B_X.lutAmt;
        pc = mix(_e3640, _e3641, vec3(clamp(_e3644, 0f, 1f)));
        let _e3648 = res;
        let _e3651 = unnamed_7.B_X.bodyK;
        let _e3652 = pc;
        let _e3653 = res;
        b_6 = (_e3648 + ((_e3652 - _e3653) * _e3651));
        let _e3657 = res;
        param_675 = _e3657;
        let _e3658 = s2l_u0028_vf3_u003b((&param_675));
        y_6 = dot(_e3658, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3660 = y_6;
        param_676 = _e3660;
        let _e3661 = l2s1_u0028_f1_u003b((&param_676));
        e_11 = _e3661;
        let _e3662 = e_11;
        let _e3665 = unnamed_7.B_X.bodyK;
        let _e3666 = e_11;
        param_677 = _e3666;
        let _e3667 = tcv_u0028_f1_u003b((&param_677));
        let _e3668 = e_11;
        e2_1 = (_e3662 + (_e3665 * (_e3667 - _e3668)));
        let _e3674 = unnamed_7.B_X.bodyK;
        let _e3678 = unnamed_7.B_X.hdrAmt;
        let _e3680 = y_6;
        let _e3685 = unnamed_7.B_X.bodyK;
        let _e3687 = e2_1;
        param_678 = _e3687;
        let _e3688 = gsh_u0028_f1_u003b((&param_678));
        gn = ((((1f - _e3674) * _e3678) * smoothstep(0.3f, 1f, _e3680)) + ((_e3685 * 1.3f) * _e3688));
        let _e3692 = wide0_[0u];
        let _e3694 = wide0_[1u];
        let _e3696 = wide0_[2u];
        lit_1 = smoothstep(0.955f, 0.995f, max(_e3692, max(_e3694, _e3696)));
        let _e3700 = gn;
        let _e3702 = gn;
        let _e3705 = lit_1;
        let _e3710 = unnamed_7.B_X.r6_;
        let _e3713 = lunaH;
        gn = (((min(_e3700, 0.5f) + (max((_e3702 - 0.5f), 0f) * _e3705)) * (1f - _e3710)) * (1f - _e3713));
        let _e3716 = b_6;
        let _e3718 = wide;
        b_6 = (clamp(_e3716, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + _e3718);
        let _e3720 = b_6;
        param_679 = _e3720;
        let _e3721 = s2lx_u0028_vf3_u003b((&param_679));
        let _e3722 = gn;
        hdr = (_e3721 * exp2(_e3722));
        let _e3726 = fg.on;
        if _e3726 {
            let _e3727 = b_6;
            let _e3728 = frC;
            let _e3730 = frL[3u];
            b_6 = mix(_e3727, _e3728, vec3(_e3730));
            let _e3733 = hdr;
            let _e3734 = frC;
            param_680 = _e3734;
            let _e3735 = s2l_u0028_vf3_u003b((&param_680));
            let _e3737 = frL[3u];
            hdr = mix(_e3733, _e3735, vec3(_e3737));
        }
        let _e3742 = unnamed_7.B_X.r5_;
        if (_e3742 > 0.5f) {
            let _e3744 = b_6;
            param_681 = _e3744;
            let _e3745 = srgb2p3_u0028_vf3_u003b((&param_681));
            b_6 = _e3745;
        }
        let _e3746 = gid;
        let _e3749 = unnamed.TILE;
        let _e3753 = b_6;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e3746) - bitcast<vec2<i32>>(_e3749.xy)), vec4<f32>(_e3753.x, _e3753.y, _e3753.z, 1f));
        let _e3758 = gid;
        let _e3761 = unnamed.TILE;
        let _e3765 = hdr;
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e3758) - bitcast<vec2<i32>>(_e3761.xy)), vec4<f32>(_e3765.x, _e3765.y, _e3765.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
