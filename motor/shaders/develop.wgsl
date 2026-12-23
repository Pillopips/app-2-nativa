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
@group(0) @binding(8)
var T_dzGrainT: texture_2d<f32>;
@group(1) @binding(4)
var<storage> unnamed_4: BB4_;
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
@group(0) @binding(2)
var T_lut: texture_3d<f32>;
@group(0) @binding(15)
var T_maskT: texture_2d<f32>;
@group(0) @binding(7)
var T_dustT: texture_2d<f32>;

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e595 = (*a);
    let _e596 = (*b);
    let _e597 = (*c);
    return select(_e595, _e596, _e597);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e594 = (*a_1);
    let _e595 = (*b_1);
    return (_e594 <= _e595);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e600 = (*c_1);
    lo = (_e600 / vec3(12.92f));
    let _e603 = (*c_1);
    hi = pow(((max(_e603, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e610 = (*c_1);
    param = _e610;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e611 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e612 = hi;
    param_2 = _e612;
    let _e613 = lo;
    param_3 = _e613;
    param_4 = _e611;
    let _e614 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e614;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e594 = (*c_2);
    let _e596 = (*c_2);
    param_5 = abs(_e596);
    let _e598 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e594) * _e598);
}

fn gsh_u0028_f1_u003b(e: ptr<function, f32>) -> f32 {
    var i: i32;
    var indexable: array<f32, 12>;
    var indexable_1: array<f32, 12>;
    var indexable_2: array<f32, 12>;
    var indexable_3: array<f32, 12>;
    var indexable_4: array<f32, 12>;
    var indexable_5: array<f32, 12>;
    var indexable_6: array<f32, 12>;

    i = 1i;
    loop {
        let _e601 = i;
        if (_e601 < 12i) {
            let _e603 = (*e);
            let _e604 = i;
            indexable = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
            let _e606 = indexable[_e604];
            if (_e603 <= _e606) {
                let _e608 = i;
                indexable_1 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e611 = indexable_1[(_e608 - 1i)];
                let _e612 = i;
                indexable_2 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e614 = indexable_2[_e612];
                let _e615 = i;
                indexable_3 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e618 = indexable_3[(_e615 - 1i)];
                let _e620 = (*e);
                let _e621 = i;
                indexable_4 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e624 = indexable_4[(_e621 - 1i)];
                let _e627 = i;
                indexable_5 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e629 = indexable_5[_e627];
                let _e630 = i;
                indexable_6 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e633 = indexable_6[(_e630 - 1i)];
                return (_e611 + (((_e614 - _e618) * (_e620 - _e624)) / (_e629 - _e633)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e637 = i;
            i = (_e637 + 1i);
        }
    }
    return 1f;
}

fn tcv_u0028_f1_u003b(e_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i_1: i32;
    var indexable_7: array<f32, 21>;
    var indexable_8: array<f32, 21>;
    var indexable_9: array<f32, 21>;
    var indexable_10: array<f32, 21>;
    var indexable_11: array<f32, 21>;
    var indexable_12: array<f32, 21>;
    var indexable_13: array<f32, 21>;

    let _e602 = (*e_1);
    x = (_e602 * 255f);
    i_1 = 1i;
    loop {
        let _e604 = i_1;
        if (_e604 < 21i) {
            let _e606 = x;
            let _e607 = i_1;
            indexable_7 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e609 = indexable_7[_e607];
            if (_e606 <= _e609) {
                let _e611 = i_1;
                indexable_8 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e614 = indexable_8[(_e611 - 1i)];
                let _e615 = i_1;
                indexable_9 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e617 = indexable_9[_e615];
                let _e618 = i_1;
                indexable_10 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e621 = indexable_10[(_e618 - 1i)];
                let _e623 = x;
                let _e624 = i_1;
                indexable_11 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e627 = indexable_11[(_e624 - 1i)];
                let _e630 = i_1;
                indexable_12 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e632 = indexable_12[_e630];
                let _e633 = i_1;
                indexable_13 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e636 = indexable_13[(_e633 - 1i)];
                return ((_e614 + (((_e617 - _e621) * (_e623 - _e627)) / (_e632 - _e636))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e641 = i_1;
            i_1 = (_e641 + 1i);
        }
    }
    return 0.98039216f;
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e594 = (*v);
    if (_e594 <= 0.0031308f) {
        let _e596 = (*v);
        local = (_e596 * 12.92f);
    } else {
        let _e598 = (*v);
        local = ((1.055f * pow(_e598, 0.41666666f)) - 0.055f);
    }
    let _e602 = local;
    return _e602;
}

fn pcurve_2_u0028_f1_u003b(e_2: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_2: i32;
    var indexable_14: array<f32, 21>;
    var indexable_15: array<f32, 21>;
    var indexable_16: array<f32, 21>;
    var indexable_17: array<f32, 21>;
    var indexable_18: array<f32, 21>;
    var indexable_19: array<f32, 21>;
    var indexable_20: array<f32, 21>;

    let _e602 = (*e_2);
    x_1 = (_e602 * 255f);
    i_2 = 1i;
    loop {
        let _e604 = i_2;
        if (_e604 < 21i) {
            let _e606 = x_1;
            let _e607 = i_2;
            indexable_14 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e609 = indexable_14[_e607];
            if (_e606 <= _e609) {
                let _e611 = i_2;
                indexable_15 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e614 = indexable_15[(_e611 - 1i)];
                let _e615 = i_2;
                indexable_16 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e617 = indexable_16[_e615];
                let _e618 = i_2;
                indexable_17 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e621 = indexable_17[(_e618 - 1i)];
                let _e623 = x_1;
                let _e624 = i_2;
                indexable_18 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e627 = indexable_18[(_e624 - 1i)];
                let _e630 = i_2;
                indexable_19 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e632 = indexable_19[_e630];
                let _e633 = i_2;
                indexable_20 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e636 = indexable_20[(_e633 - 1i)];
                return ((_e614 + (((_e617 - _e621) * (_e623 - _e627)) / (_e632 - _e636))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e641 = i_2;
            i_2 = (_e641 + 1i);
        }
    }
    return 1f;
}

fn pcurve_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, e_3: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_3: i32;
    var indexable_21: array<f32, 21>;
    var indexable_22: array<f32, 21>;
    var indexable_23: array<f32, 21>;
    var indexable_24: array<f32, 21>;

    let _e600 = (*e_3);
    x_2 = (_e600 * 255f);
    i_3 = 1i;
    loop {
        let _e602 = i_3;
        if (_e602 < 21i) {
            let _e604 = x_2;
            let _e605 = i_3;
            indexable_21 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e607 = indexable_21[_e605];
            if (_e604 <= _e607) {
                let _e609 = (*_ix_T);
                let _e610 = i_3;
                let _e615 = unnamed_4.B_HB[(_e609 + (_e610 - 1i))];
                let _e616 = (*_ix_T);
                let _e617 = i_3;
                let _e621 = unnamed_4.B_HB[(_e616 + _e617)];
                let _e622 = (*_ix_T);
                let _e623 = i_3;
                let _e628 = unnamed_4.B_HB[(_e622 + (_e623 - 1i))];
                let _e630 = x_2;
                let _e631 = i_3;
                indexable_22 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e634 = indexable_22[(_e631 - 1i)];
                let _e637 = i_3;
                indexable_23 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e639 = indexable_23[_e637];
                let _e640 = i_3;
                indexable_24 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e643 = indexable_24[(_e640 - 1i)];
                return ((_e615 + (((_e621 - _e628) * (_e630 - _e634)) / (_e639 - _e643))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e648 = i_3;
            i_3 = (_e648 + 1i);
        }
    }
    let _e650 = (*_ix_T);
    let _e654 = unnamed_4.B_HB[(_e650 + 20i)];
    return (_e654 / 255f);
}

fn pcurve_u0028_f1_u003b(e_4: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var i_4: i32;
    var indexable_25: array<f32, 21>;
    var indexable_26: array<f32, 21>;
    var indexable_27: array<f32, 21>;
    var indexable_28: array<f32, 21>;

    let _e599 = (*e_4);
    x_3 = (_e599 * 255f);
    i_4 = 1i;
    loop {
        let _e601 = i_4;
        if (_e601 < 21i) {
            let _e603 = x_3;
            let _e604 = i_4;
            indexable_25 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e606 = indexable_25[_e604];
            if (_e603 <= _e606) {
                let _e608 = i_4;
                let _e612 = unnamed_4.B_HB[(_e608 - 1i)];
                let _e613 = i_4;
                let _e616 = unnamed_4.B_HB[_e613];
                let _e617 = i_4;
                let _e621 = unnamed_4.B_HB[(_e617 - 1i)];
                let _e623 = x_3;
                let _e624 = i_4;
                indexable_26 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e627 = indexable_26[(_e624 - 1i)];
                let _e630 = i_4;
                indexable_27 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e632 = indexable_27[_e630];
                let _e633 = i_4;
                indexable_28 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e636 = indexable_28[(_e633 - 1i)];
                return ((_e612 + (((_e616 - _e621) * (_e623 - _e627)) / (_e632 - _e636))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e641 = i_4;
            i_4 = (_e641 + 1i);
        }
    }
    let _e645 = unnamed_4.B_HB[20i];
    return (_e645 / 255f);
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_3: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e595 = (*a_2);
    let _e596 = (*b_2);
    let _e597 = (*c_3);
    return select(_e595, _e596, _e597);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e594 = (*a_3);
    let _e595 = (*b_3);
    return (_e594 >= _e595);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<bool>;

    let _e602 = (*uv);
    let _e603 = (*cell);
    f = (_e602 - _e603);
    let _e605 = (*cell);
    let _e607 = (*cell);
    let _e609 = (*cell);
    let _e611 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e605, vec2<f32>(127.1f, 311.7f)), dot(_e607, vec2<f32>(269.5f, 183.3f)), dot(_e609, vec2<f32>(419.2f, 371.9f)), dot(_e611, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e617 = f;
    let _e618 = f;
    let _e621 = h;
    param_6 = _e621.xy;
    param_7 = vec2<f32>(0.5f, 0.5f);
    let _e623 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_6), (&param_7));
    param_8 = vec2<f32>(0f, 0f);
    param_9 = vec2<f32>(1f, 1f);
    param_10 = _e623;
    let _e624 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_8), (&param_9), (&param_10));
    let _e626 = h;
    f = (mix(_e617, (vec2(1f) - _e618), _e624) + _e626.zw);
    let _e629 = f;
    let _e630 = (*lod);
    let _e631 = textureSampleLevel(T_dzGrainT, sGrain, _e629, _e630);
    return _e631;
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

    let _e619 = (*uv_1);
    cell_1 = floor(_e619);
    let _e621 = (*uv_1);
    let _e622 = cell_1;
    f_1 = (_e621 - _e622);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e625 = f_1[0u];
    if (_e625 < 0.07f) {
        nb[0u] = -1f;
        let _e629 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e629 / 0.07f)));
    } else {
        let _e635 = f_1[0u];
        if (_e635 > 0.93f) {
            nb[0u] = 1f;
            let _e639 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e639) / 0.07f)));
        }
    }
    let _e646 = f_1[1u];
    if (_e646 < 0.07f) {
        nb[1u] = -1f;
        let _e650 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e650 / 0.07f)));
    } else {
        let _e656 = f_1[1u];
        if (_e656 > 0.93f) {
            nb[1u] = 1f;
            let _e660 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e660) / 0.07f)));
        }
    }
    let _e666 = w1_;
    let _e667 = w1_;
    let _e669 = w1_;
    w1_ = ((_e666 * _e667) * (vec2(3f) - (_e669 * 2f)));
    let _e675 = w1_[0u];
    let _e677 = w1_[1u];
    if ((_e675 + _e677) == 0f) {
        let _e680 = (*uv_1);
        param_11 = _e680;
        let _e681 = cell_1;
        param_12 = _e681;
        let _e682 = (*lod_1);
        param_13 = _e682;
        let _e683 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        return _e683;
    }
    let _e684 = w1_;
    w0_ = (vec2(1f) - _e684);
    let _e688 = w0_[0u];
    let _e690 = w0_[1u];
    wa = (_e688 * _e690);
    let _e693 = w1_[0u];
    let _e695 = w0_[1u];
    wb = (_e693 * _e695);
    let _e698 = w0_[0u];
    let _e700 = w1_[1u];
    wc = (_e698 * _e700);
    let _e703 = w1_[0u];
    let _e705 = w1_[1u];
    wd = (_e703 * _e705);
    let _e707 = wa;
    let _e708 = (*uv_1);
    param_14 = _e708;
    let _e709 = cell_1;
    param_15 = _e709;
    let _e710 = (*lod_1);
    param_16 = _e710;
    let _e711 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    r = (_e711 * _e707);
    let _e713 = wb;
    if (_e713 > 0f) {
        let _e715 = wb;
        let _e716 = cell_1;
        let _e718 = nb[0u];
        let _e721 = (*uv_1);
        param_17 = _e721;
        param_18 = (_e716 + vec2<f32>(_e718, 0f));
        let _e722 = (*lod_1);
        param_19 = _e722;
        let _e723 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e725 = r;
        r = (_e725 + (_e723 * _e715));
    }
    let _e727 = wc;
    if (_e727 > 0f) {
        let _e729 = wc;
        let _e730 = cell_1;
        let _e732 = nb[1u];
        let _e735 = (*uv_1);
        param_20 = _e735;
        param_21 = (_e730 + vec2<f32>(0f, _e732));
        let _e736 = (*lod_1);
        param_22 = _e736;
        let _e737 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
        let _e739 = r;
        r = (_e739 + (_e737 * _e729));
    }
    let _e741 = wd;
    if (_e741 > 0f) {
        let _e743 = wd;
        let _e744 = cell_1;
        let _e745 = nb;
        let _e747 = (*uv_1);
        param_23 = _e747;
        param_24 = (_e744 + _e745);
        let _e748 = (*lod_1);
        param_25 = _e748;
        let _e749 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
        let _e751 = r;
        r = (_e751 + (_e749 * _e743));
    }
    let _e753 = r;
    let _e754 = wa;
    let _e755 = wa;
    let _e757 = wb;
    let _e758 = wb;
    let _e761 = wc;
    let _e762 = wc;
    let _e765 = wd;
    let _e766 = wd;
    return (_e753 * inverseSqrt(((((_e754 * _e755) + (_e757 * _e758)) + (_e761 * _e762)) + (_e765 * _e766))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e599 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e599));
    let _e602 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e602);
    let _e604 = ws;
    let _e606 = wh;
    wm = max(((1f - _e604) - _e606), 0f);
    let _e609 = (*gs);
    let _e610 = ws;
    let _e612 = (*gm);
    let _e613 = wm;
    let _e616 = (*gh);
    let _e617 = wh;
    return (((_e609 * _e610) + (_e612 * _e613)) + (_e616 * _e617));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_4: f32;
    var i_5: i32;
    var indexable_29: array<f32, 33>;
    var indexable_30: array<f32, 33>;

    let _e597 = (*l_1);
    x_4 = (clamp(_e597, 0f, 1f) * 32f);
    let _e600 = x_4;
    i_5 = i32(min(floor(_e600), 31f));
    let _e604 = i_5;
    indexable_29 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e606 = indexable_29[_e604];
    let _e607 = i_5;
    indexable_30 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e610 = indexable_30[(_e607 + 1i)];
    let _e611 = x_4;
    let _e612 = i_5;
    return mix(_e606, _e610, (_e611 - f32(_e612)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<bool>;

    let _e602 = (*uv_2);
    let _e603 = (*cell_2);
    f_2 = (_e602 - _e603);
    let _e605 = (*cell_2);
    let _e607 = (*cell_2);
    let _e609 = (*cell_2);
    let _e611 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e605, vec2<f32>(127.1f, 311.7f)), dot(_e607, vec2<f32>(269.5f, 183.3f)), dot(_e609, vec2<f32>(419.2f, 371.9f)), dot(_e611, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e617 = f_2;
    let _e618 = f_2;
    let _e621 = h_1;
    param_26 = _e621.xy;
    param_27 = vec2<f32>(0.5f, 0.5f);
    let _e623 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_26), (&param_27));
    param_28 = vec2<f32>(0f, 0f);
    param_29 = vec2<f32>(1f, 1f);
    param_30 = _e623;
    let _e624 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_28), (&param_29), (&param_30));
    let _e626 = h_1;
    f_2 = (mix(_e617, (vec2(1f) - _e618), _e624) + _e626.zw);
    let _e629 = f_2;
    let _e630 = (*lod_2);
    let _e631 = textureSampleLevel(T_grainT, sGrain, _e629, _e630);
    return _e631;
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

    let _e619 = (*uv_3);
    cell_3 = floor(_e619);
    let _e621 = (*uv_3);
    let _e622 = cell_3;
    f_3 = (_e621 - _e622);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e625 = f_3[0u];
    if (_e625 < 0.07f) {
        nb_1[0u] = -1f;
        let _e629 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e629 / 0.07f)));
    } else {
        let _e635 = f_3[0u];
        if (_e635 > 0.93f) {
            nb_1[0u] = 1f;
            let _e639 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e639) / 0.07f)));
        }
    }
    let _e646 = f_3[1u];
    if (_e646 < 0.07f) {
        nb_1[1u] = -1f;
        let _e650 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e650 / 0.07f)));
    } else {
        let _e656 = f_3[1u];
        if (_e656 > 0.93f) {
            nb_1[1u] = 1f;
            let _e660 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e660) / 0.07f)));
        }
    }
    let _e666 = w1_1;
    let _e667 = w1_1;
    let _e669 = w1_1;
    w1_1 = ((_e666 * _e667) * (vec2(3f) - (_e669 * 2f)));
    let _e675 = w1_1[0u];
    let _e677 = w1_1[1u];
    if ((_e675 + _e677) == 0f) {
        let _e680 = (*uv_3);
        param_31 = _e680;
        let _e681 = cell_3;
        param_32 = _e681;
        let _e682 = (*lod_3);
        param_33 = _e682;
        let _e683 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        return _e683;
    }
    let _e684 = w1_1;
    w0_1 = (vec2(1f) - _e684);
    let _e688 = w0_1[0u];
    let _e690 = w0_1[1u];
    wa_1 = (_e688 * _e690);
    let _e693 = w1_1[0u];
    let _e695 = w0_1[1u];
    wb_1 = (_e693 * _e695);
    let _e698 = w0_1[0u];
    let _e700 = w1_1[1u];
    wc_1 = (_e698 * _e700);
    let _e703 = w1_1[0u];
    let _e705 = w1_1[1u];
    wd_1 = (_e703 * _e705);
    let _e707 = wa_1;
    let _e708 = (*uv_3);
    param_34 = _e708;
    let _e709 = cell_3;
    param_35 = _e709;
    let _e710 = (*lod_3);
    param_36 = _e710;
    let _e711 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    r_1 = (_e711 * _e707);
    let _e713 = wb_1;
    if (_e713 > 0f) {
        let _e715 = wb_1;
        let _e716 = cell_3;
        let _e718 = nb_1[0u];
        let _e721 = (*uv_3);
        param_37 = _e721;
        param_38 = (_e716 + vec2<f32>(_e718, 0f));
        let _e722 = (*lod_3);
        param_39 = _e722;
        let _e723 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e725 = r_1;
        r_1 = (_e725 + (_e723 * _e715));
    }
    let _e727 = wc_1;
    if (_e727 > 0f) {
        let _e729 = wc_1;
        let _e730 = cell_3;
        let _e732 = nb_1[1u];
        let _e735 = (*uv_3);
        param_40 = _e735;
        param_41 = (_e730 + vec2<f32>(0f, _e732));
        let _e736 = (*lod_3);
        param_42 = _e736;
        let _e737 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
        let _e739 = r_1;
        r_1 = (_e739 + (_e737 * _e729));
    }
    let _e741 = wd_1;
    if (_e741 > 0f) {
        let _e743 = wd_1;
        let _e744 = cell_3;
        let _e745 = nb_1;
        let _e747 = (*uv_3);
        param_43 = _e747;
        param_44 = (_e744 + _e745);
        let _e748 = (*lod_3);
        param_45 = _e748;
        let _e749 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
        let _e751 = r_1;
        r_1 = (_e751 + (_e749 * _e743));
    }
    let _e753 = r_1;
    let _e754 = wa_1;
    let _e755 = wa_1;
    let _e757 = wb_1;
    let _e758 = wb_1;
    let _e761 = wc_1;
    let _e762 = wc_1;
    let _e765 = wd_1;
    let _e766 = wd_1;
    return (_e753 * inverseSqrt(((((_e754 * _e755) + (_e757 * _e758)) + (_e761 * _e762)) + (_e765 * _e766))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T_1: ptr<function, i32>, v_1: ptr<function, f32>) -> f32 {
    var x_5: f32;
    var i_6: i32;

    let _e596 = (*v_1);
    x_5 = (clamp(_e596, 0f, 1f) * 255f);
    let _e599 = x_5;
    i_6 = i32(min(floor(_e599), 254f));
    let _e603 = (*_ix_T_1);
    let _e604 = i_6;
    let _e608 = unnamed_3.B_CRV[(_e603 + _e604)];
    let _e609 = (*_ix_T_1);
    let _e610 = i_6;
    let _e615 = unnamed_3.B_CRV[(_e609 + (_e610 + 1i))];
    let _e616 = x_5;
    let _e617 = i_6;
    return mix(_e608, _e615, (_e616 - f32(_e617)));
}

fn tbl_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var x_6: f32;
    var i_7: i32;

    let _e595 = (*v_2);
    x_6 = (clamp(_e595, 0f, 1f) * 255f);
    let _e598 = x_6;
    i_7 = i32(min(floor(_e598), 254f));
    let _e602 = i_7;
    let _e605 = unnamed_3.B_CRV[_e602];
    let _e606 = i_7;
    let _e610 = unnamed_3.B_CRV[(_e606 + 1i)];
    let _e611 = x_6;
    let _e612 = i_7;
    return mix(_e605, _e610, (_e611 - f32(_e612)));
}

fn hsv2rgb_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e596 = (*c_4)[0u];
    let _e598 = K;
    let _e604 = K[3u];
    p = abs(((fract((vec3(_e596) + _e598.xyz)) * 6f) - vec3(_e604)));
    let _e609 = (*c_4)[2u];
    let _e611 = K[0u];
    let _e613 = p;
    let _e615 = K[0u];
    let _e620 = (*c_4)[1u];
    return (mix(vec3(_e611), clamp((_e613 - vec3(_e615)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e620)) * _e609);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_4: f32;
    var m: f32;

    let _e596 = (*h_2);
    let _e598 = (*center);
    a_4 = (((_e596 * 360f) - _e598) + 180f);
    let _e601 = a_4;
    let _e602 = a_4;
    m = (_e601 - (360f * floor((_e602 / 360f))));
    let _e607 = m;
    return abs((_e607 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_46: f32;
    var param_47: f32;

    let _e600 = (*hue);
    param_46 = _e600;
    let _e601 = (*cen);
    param_47 = _e601;
    let _e602 = hueDist_u0028_f1_u003b_f1_u003b((&param_46), (&param_47));
    w = max((1f - (_e602 / 40f)), 0f);
    let _e606 = w;
    let _e607 = w;
    let _e609 = w;
    w = ((_e606 * _e607) * (3f - (2f * _e609)));
    let _e613 = w;
    let _e614 = (*dh);
    let _e615 = (*ds);
    let _e616 = (*dl);
    return (vec3<f32>(_e614, _e615, _e616) * _e613);
}

fn rgb2hsv_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K_1: vec4<f32>;
    var p_1: vec4<f32>;
    var local_1: vec4<f32>;
    var q: vec4<f32>;
    var local_2: vec4<f32>;
    var d: f32;
    var e_5: f32;

    K_1 = vec4<f32>(0f, -0.33333334f, 0.6666667f, -1f);
    let _e601 = (*c_5)[1u];
    let _e603 = (*c_5)[2u];
    if (_e601 >= _e603) {
        let _e606 = (*c_5)[1u];
        let _e608 = (*c_5)[2u];
        let _e610 = K_1[0u];
        let _e612 = K_1[1u];
        local_1 = vec4<f32>(_e606, _e608, _e610, _e612);
    } else {
        let _e615 = (*c_5)[2u];
        let _e617 = (*c_5)[1u];
        let _e619 = K_1[3u];
        let _e621 = K_1[2u];
        local_1 = vec4<f32>(_e615, _e617, _e619, _e621);
    }
    let _e623 = local_1;
    p_1 = _e623;
    let _e625 = (*c_5)[0u];
    let _e627 = p_1[0u];
    if (_e625 >= _e627) {
        let _e630 = (*c_5)[0u];
        let _e632 = p_1[1u];
        let _e634 = p_1[2u];
        let _e636 = p_1[0u];
        local_2 = vec4<f32>(_e630, _e632, _e634, _e636);
    } else {
        let _e639 = p_1[0u];
        let _e641 = p_1[1u];
        let _e643 = p_1[3u];
        let _e645 = (*c_5)[0u];
        local_2 = vec4<f32>(_e639, _e641, _e643, _e645);
    }
    let _e647 = local_2;
    q = _e647;
    let _e649 = q[0u];
    let _e651 = q[3u];
    let _e653 = q[1u];
    d = (_e649 - min(_e651, _e653));
    e_5 = 0.0000000001f;
    let _e657 = q[2u];
    let _e659 = q[3u];
    let _e661 = q[1u];
    let _e663 = d;
    let _e665 = e_5;
    let _e670 = d;
    let _e672 = q[0u];
    let _e673 = e_5;
    let _e677 = q[0u];
    return vec3<f32>(abs((_e657 + ((_e659 - _e661) / ((6f * _e663) + _e665)))), (_e670 / (_e672 + _e673)), _e677);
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

    let _e606 = (*rgbIn);
    rgb = clamp(_e606, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e608 = rgb;
    y = dot(_e608, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e611 = rgb[2u];
    let _e612 = y;
    let _e616 = rgb[0u];
    let _e617 = y;
    cc = vec2<f32>(((_e611 - _e612) * 0.564f), ((_e616 - _e617) * 0.713f));
    let _e621 = cc;
    let _e623 = (*skinRange);
    q_1 = ((_e621 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e623)));
    let _e627 = q_1;
    e_6 = (1f - smoothstep(0.75f, 1.25f, length(_e627)));
    let _e632 = rgb[0u];
    let _e634 = rgb[1u];
    let _e636 = rgb[2u];
    mx = max(_e632, max(_e634, _e636));
    let _e640 = rgb[0u];
    let _e642 = rgb[1u];
    let _e644 = rgb[2u];
    mn = min(_e640, min(_e642, _e644));
    let _e647 = mx;
    let _e648 = mn;
    let _e650 = mx;
    sat = ((_e647 - _e648) / max(_e650, 0.001f));
    let _e653 = sat;
    let _e655 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e653) * (1f - smoothstep(0.52f, 0.7f, _e655)));
    let _e660 = rgb[1u];
    let _e662 = rgb[2u];
    let _e665 = rgb[0u];
    let _e667 = rgb[2u];
    hr = ((_e660 - _e662) / max((_e665 - _e667), 0.001f));
    let _e671 = hr;
    let _e673 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e671) * (1f - smoothstep(0.52f, 0.66f, _e673)));
    let _e678 = rgb[0u];
    let _e680 = rgb[1u];
    let _e684 = rgb[1u];
    let _e686 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e678 - _e680)) * smoothstep(-0.01f, 0.04f, (_e684 - _e686)));
    let _e690 = e_6;
    let _e691 = sw;
    let _e693 = hw;
    let _e695 = ord;
    return (((_e690 * _e691) * _e693) * _e695);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e601 = (*lod_4);
    let _e604 = (*size);
    o = (vec2((exp2(_e601) * 0.6f)) / _e604);
    let _e607 = (*lod_4);
    let _e608 = (*blurScale);
    l_2 = max((_e607 - _e608), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e611 = (*uv_4);
    let _e612 = l_2;
    let _e613 = textureSampleLevel(T_blurT, sLin, _e611, _e612);
    let _e615 = z;
    let _e616 = u;
    s = (clamp(_e613.xyz, _e615, _e616) * 0.4f);
    let _e619 = (*uv_4);
    let _e621 = o[0u];
    let _e624 = l_2;
    let _e625 = textureSampleLevel(T_blurT, sLin, (_e619 + vec2<f32>(_e621, 0f)), _e624);
    let _e627 = z;
    let _e628 = u;
    let _e631 = s;
    s = (_e631 + (clamp(_e625.xyz, _e627, _e628) * 0.15f));
    let _e633 = (*uv_4);
    let _e635 = o[0u];
    let _e638 = l_2;
    let _e639 = textureSampleLevel(T_blurT, sLin, (_e633 - vec2<f32>(_e635, 0f)), _e638);
    let _e641 = z;
    let _e642 = u;
    let _e645 = s;
    s = (_e645 + (clamp(_e639.xyz, _e641, _e642) * 0.15f));
    let _e647 = (*uv_4);
    let _e649 = o[1u];
    let _e652 = l_2;
    let _e653 = textureSampleLevel(T_blurT, sLin, (_e647 + vec2<f32>(0f, _e649)), _e652);
    let _e655 = z;
    let _e656 = u;
    let _e659 = s;
    s = (_e659 + (clamp(_e653.xyz, _e655, _e656) * 0.15f));
    let _e661 = (*uv_4);
    let _e663 = o[1u];
    let _e666 = l_2;
    let _e667 = textureSampleLevel(T_blurT, sLin, (_e661 - vec2<f32>(0f, _e663)), _e666);
    let _e669 = z;
    let _e670 = u;
    let _e673 = s;
    s = (_e673 + (clamp(_e667.xyz, _e669, _e670) * 0.15f));
    let _e675 = s;
    return _e675;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_48: vec3<f32>;
    var param_49: f32;

    let _e597 = (*rgb_1);
    y_1 = dot(clamp(_e597, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e600 = (*rgb_1);
    param_48 = _e600;
    let _e601 = (*skinRange_1);
    param_49 = _e601;
    let _e602 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_48), (&param_49));
    let _e603 = y_1;
    let _e606 = y_1;
    return ((_e602 * smoothstep(0.07f, 0.2f, _e603)) * (1f - smoothstep(0.93f, 1f, _e606)));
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
    var phi_6682_: bool;

    let _e620 = unnamed_1.B_P[12i];
    let _e622 = (abs(_e620) > 0.001f);
    phi_6682_ = _e622;
    if _e622 {
        let _e623 = (*skinGain);
        let _e625 = (*skinReg);
        phi_6682_ = ((_e623 > 0f) || (_e625 > 0.5f));
    }
    let _e629 = phi_6682_;
    if !(_e629) {
        let _e631 = (*c_6);
        return _e631;
    }
    let _e634 = unnamed_1.B_P[13i];
    rng = _e634;
    let _e635 = (*c_6);
    param_50 = _e635;
    let _e636 = rng;
    param_51 = _e636;
    let _e637 = skinMask_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
    sk = _e637;
    let _e638 = (*skinReg);
    if (_e638 > 0.5f) {
        let _e640 = (*regMask);
        let _e642 = sk;
        sk = (_e642 * smoothstep(0.08f, 0.55f, _e640));
    } else {
        let _e644 = (*skinGain);
        let _e645 = sk;
        sk = (_e645 * _e644);
    }
    let _e647 = sk;
    let _e649 = (*skinReg);
    if ((_e647 > 0f) && (_e649 < 0.5f)) {
        let _e653 = (*size_1)[0u];
        let _e655 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e653, _e655) * 0.008f)), 2f, 8f);
        let _e660 = (*uv_5);
        param_52 = _e660;
        let _e661 = lod_5;
        param_53 = _e661;
        let _e662 = (*size_1);
        param_54 = _e662;
        let _e663 = (*blurScale_1);
        param_55 = _e663;
        let _e664 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_52), (&param_53), (&param_54), (&param_55));
        param_56 = _e664;
        let _e665 = rng;
        param_57 = _e665;
        let _e666 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_56), (&param_57));
        let _e668 = sk;
        sk = (_e668 * smoothstep(0.03f, 0.4f, _e666));
    }
    let _e670 = sk;
    if (_e670 > 0f) {
        let _e672 = (*c_6);
        yy = dot(_e672, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e674 = (*c_6);
        I = dot(_e674, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e676 = (*c_6);
        Q = dot(_e676, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e680 = unnamed_1.B_P[12i];
        let _e683 = sk;
        ang = ((-(_e680) * 0.32f) * _e683);
        let _e685 = ang;
        ca = cos(_e685);
        let _e687 = ang;
        sa = sin(_e687);
        let _e689 = I;
        let _e690 = ca;
        let _e692 = Q;
        let _e693 = sa;
        I2_ = ((_e689 * _e690) - (_e692 * _e693));
        let _e696 = I;
        let _e697 = sa;
        let _e699 = Q;
        let _e700 = ca;
        Q2_ = ((_e696 * _e697) + (_e699 * _e700));
        let _e703 = yy;
        let _e704 = I2_;
        let _e707 = Q2_;
        let _e710 = yy;
        let _e711 = I2_;
        let _e714 = Q2_;
        let _e717 = yy;
        let _e718 = I2_;
        let _e721 = Q2_;
        (*c_6) = max(vec3<f32>(((_e703 + (0.956f * _e704)) + (0.621f * _e707)), ((_e710 - (0.272f * _e711)) - (0.647f * _e714)), ((_e717 - (1.106f * _e718)) + (1.703f * _e721))), vec3<f32>(0f, 0f, 0f));
    }
    let _e726 = (*c_6);
    return _e726;
}

fn hue2rgb_u0028_f1_u003b(h_3: ptr<function, f32>) -> vec3<f32> {
    var p_2: vec3<f32>;

    let _e594 = (*h_3);
    p_2 = (abs(((fract((vec3(_e594) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e604 = p_2;
    return clamp(_e604, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_5: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e594 = (*a_5);
    let _e595 = (*b_4);
    return (_e594 >= _e595);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e593 = (*c_7);
    return pow(max(_e593, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_7: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_6: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e599 = (*x_7)[0u];
    let _e601 = (*x_7)[1u];
    let _e603 = (*x_7)[2u];
    m_1 = max(_e599, max(_e601, _e603));
    let _e606 = m_1;
    let _e607 = (*knee);
    if (_e606 <= _e607) {
        let _e609 = (*x_7);
        return _e609;
    }
    let _e610 = (*knee);
    a_6 = max((1f - _e610), 0.001f);
    let _e613 = (*knee);
    let _e614 = a_6;
    let _e615 = m_1;
    let _e616 = (*knee);
    let _e618 = a_6;
    m2_ = (_e613 + (_e614 * tanh(((_e615 - _e616) / _e618))));
    let _e623 = (*x_7);
    let _e624 = m2_;
    let _e625 = m_1;
    y_2 = (_e623 * (_e624 / _e625));
    let _e628 = y_2;
    let _e629 = m2_;
    let _e631 = m_1;
    return mix(_e628, vec3(_e629), vec3(smoothstep(1f, 2.2f, _e631)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e593 = (*c_8);
    return pow(max(_e593, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_58: f32;

    let _e596 = (*hueDeg);
    param_58 = fract((_e596 / 360f));
    let _e599 = hue2rgb_u0028_f1_u003b((&param_58));
    col = _e599;
    let _e600 = col;
    let _e602 = col;
    let _e603 = (*L);
    col = mix((_e600 * vec3<f32>(1f, 0.55f, 0.45f)), _e602, vec3(smoothstep(0.05f, 0.6f, _e603)));
    let _e607 = col;
    let _e608 = (*L);
    return mix(_e607, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e608))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e595 = (*p_3)[0u];
    let _e597 = (*p_3)[1u];
    let _e599 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e595, _e597, _e599) * 0.1031f));
    let _e603 = p3_;
    let _e604 = p3_;
    let _e609 = p3_;
    p3_ = (_e609 + vec3(dot(_e603, (_e604.yzx + vec3(33.33f)))));
    let _e613 = p3_[0u];
    let _e615 = p3_[1u];
    let _e618 = p3_[2u];
    return fract(((_e613 + _e615) * _e618));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_59: vec2<f32>;

    let _e595 = (*c_9);
    let _e596 = (*seed);
    param_59 = (_e595 + vec2(_e596));
    let _e599 = dl_hash12_u0028_vf2_u003b((&param_59));
    return ((_e599 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e594 = (*d_1);
    let _e595 = (*d_1);
    t = max(0f, (1f - ((_e594 * _e595) * 0.25f)));
    let _e600 = t;
    let _e601 = t;
    return (_e600 * _e601);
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
    var param_60: f32;
    var wy: array<f32, 4>;
    var param_61: f32;
    var acc: f32;
    var y_3: i32;
    var x_8: i32;
    var param_62: vec2<f32>;
    var param_63: f32;

    let _e612 = (*p_4);
    i_8 = floor(_e612);
    let _e614 = (*p_4);
    let _e615 = i_8;
    f_4 = (_e614 - _e615);
    let _e617 = (*sigma);
    let _e619 = (*sigma);
    inv = (1f / ((2f * _e617) * _e619));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e622 = k;
        if (_e622 < 4i) {
            let _e625 = f_4[0u];
            let _e626 = k;
            dx = (_e625 - f32((_e626 - 1i)));
            let _e631 = f_4[1u];
            let _e632 = k;
            dy = (_e631 - f32((_e632 - 1i)));
            let _e636 = k;
            let _e637 = dx;
            let _e639 = dx;
            let _e641 = inv;
            let _e644 = dx;
            param_60 = _e644;
            let _e645 = dl_win_u0028_f1_u003b((&param_60));
            wx[_e636] = (exp(((-(_e637) * _e639) * _e641)) * _e645);
            let _e648 = k;
            let _e649 = dy;
            let _e651 = dy;
            let _e653 = inv;
            let _e656 = dy;
            param_61 = _e656;
            let _e657 = dl_win_u0028_f1_u003b((&param_61));
            wy[_e648] = (exp(((-(_e649) * _e651) * _e653)) * _e657);
            let _e660 = k;
            let _e662 = wx[_e660];
            let _e663 = k;
            let _e665 = wx[_e663];
            let _e667 = nx;
            nx = (_e667 + (_e662 * _e665));
            let _e669 = k;
            let _e671 = wy[_e669];
            let _e672 = k;
            let _e674 = wy[_e672];
            let _e676 = ny;
            ny = (_e676 + (_e671 * _e674));
            continue;
        } else {
            break;
        }
        continuing {
            let _e678 = k;
            k = (_e678 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e680 = y_3;
        if (_e680 < 4i) {
            x_8 = 0i;
            loop {
                let _e682 = x_8;
                if (_e682 < 4i) {
                    let _e684 = x_8;
                    let _e686 = wx[_e684];
                    let _e687 = y_3;
                    let _e689 = wy[_e687];
                    let _e691 = i_8;
                    let _e692 = x_8;
                    let _e695 = y_3;
                    param_62 = (_e691 + vec2<f32>(f32((_e692 - 1i)), f32((_e695 - 1i))));
                    let _e700 = (*seed_1);
                    param_63 = _e700;
                    let _e701 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_62), (&param_63));
                    let _e703 = acc;
                    acc = (_e703 + ((_e686 * _e689) * _e701));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e705 = x_8;
                    x_8 = (_e705 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e707 = y_3;
            y_3 = (_e707 + 1i);
        }
    }
    let _e709 = acc;
    let _e710 = nx;
    let _e711 = ny;
    return (_e709 / sqrt((_e710 * _e711)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_64: vec2<f32>;

    let _e595 = (*s_1);
    let _e597 = (*k_1);
    let _e600 = (*s_1);
    let _e602 = (*k_1);
    param_64 = vec2<f32>(((_e595 * 12.9898f) + (_e597 * 78.233f)), ((_e600 * 3.1731f) + (_e602 * 5.7131f)));
    let _e606 = dl_hash12_u0028_vf2_u003b((&param_64));
    return _e606;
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
    var s_2: f32;
    var ns: i32;
    var param_102: f32;
    var param_103: f32;
    var i_10: i32;
    var fi_1: f32;
    var k_2: f32;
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

    let _e757 = (*fuvDown)[0u];
    let _e759 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e757, (1f - _e759));
    let _e763 = (*outSize)[0u];
    let _e765 = (*outSize)[1u];
    mx_1 = max(_e763, _e765);
    let _e767 = (*leakSeed);
    if (_e767 > 0.5f) {
        let _e769 = (*leakSeed);
        param_65 = _e769;
        param_66 = 91f;
        let _e770 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_65), (&param_66));
        let _e771 = (*leakSeed);
        param_67 = _e771;
        param_68 = 92f;
        let _e772 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_67), (&param_68));
        local_3 = (vec2<f32>(_e770, _e772) * 60f);
    } else {
        local_3 = vec2<f32>(0f, 0f);
    }
    let _e775 = local_3;
    sv = _e775;
    let _e776 = (*outSize);
    let _e778 = mx_1;
    hx = ((_e776 * 0.5f) / vec2(_e778));
    let _e781 = fuv;
    let _e784 = (*outSize);
    let _e786 = mx_1;
    Q_1 = (((_e781 - vec2(0.5f)) * _e784) / vec2(_e786));
    let _e789 = (*leakType);
    ty = i32((_e789 + 0.5f));
    let _e792 = (*leakAngle);
    a0_ = (_e792 * 0.017453292f);
    let _e794 = a0_;
    let _e796 = a0_;
    dir = vec2<f32>(cos(_e794), -(sin(_e796)));
    let _e801 = dir[1u];
    let _e804 = dir[0u];
    per = vec2<f32>(-(_e801), _e804);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e806 = ty;
    if (_e806 == 0i) {
        i_9 = 0i;
        loop {
            let _e808 = i_9;
            if (_e808 < 2i) {
                let _e810 = i_9;
                fi = f32(_e810);
                let _e812 = a0_;
                let _e813 = fi;
                ang_1 = (_e812 + (_e813 * 2.4f));
                let _e816 = ang_1;
                let _e818 = ang_1;
                dr = vec2<f32>(cos(_e816), -(sin(_e818)));
                let _e822 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e822 * 0.6f));
                let _e825 = fuv;
                let _e826 = sc;
                let _e828 = (*outSize);
                let _e830 = mx_1;
                q_2 = (((_e825 - _e826) * _e828) / vec2(_e830));
                let _e833 = q_2;
                dist = length(_e833);
                let _e835 = q_2;
                let _e837 = dr[1u];
                let _e840 = dr[0u];
                along = dot(_e835, vec2<f32>(-(_e837), _e840));
                let _e843 = q_2;
                let _e844 = dr;
                radial = dot(_e843, _e844);
                let _e846 = q_2;
                let _e850 = fi;
                let _e854 = sv;
                let _e856 = fi;
                param_69 = ((((_e846 * 3f) + vec2(11f)) + vec2((_e850 * 17f))) + _e854);
                param_70 = 0.9f;
                param_71 = (5f + _e856);
                let _e858 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_69), (&param_70), (&param_71));
                n1_ = _e858;
                let _e859 = along;
                let _e861 = radial;
                let _e864 = fi;
                let _e868 = sv;
                let _e870 = fi;
                param_72 = ((vec2<f32>((_e859 * 5f), (_e861 * 0.8f)) + vec2((_e864 * 13f))) + _e868);
                param_73 = 0.8f;
                param_74 = (9f + _e870);
                let _e872 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
                streak = _e872;
                let _e873 = dist;
                prof = exp((-(_e873) * 2.7f));
                let _e877 = prof;
                let _e878 = n1_;
                let _e883 = streak;
                let _e888 = (*leak);
                let _e891 = fi;
                L_1 = (((((_e877 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e878)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e883)))) * _e888) * 1.4f) / (1f + (0.9f * _e891)));
                let _e895 = (*leakHue);
                let _e896 = fi;
                let _e899 = L_1;
                param_75 = _e899;
                param_76 = (_e895 + (_e896 * 28f));
                let _e900 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
                param_77 = _e900;
                let _e901 = toLin22_u0028_vf3_u003b((&param_77));
                let _e902 = L_1;
                let _e905 = acc_1;
                acc_1 = (_e905 + ((_e901 * _e902) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e907 = i_9;
                i_9 = (_e907 + 1i);
            }
        }
    } else {
        let _e909 = ty;
        if (_e909 == 1i) {
            let _e912 = hx[0u];
            let _e914 = dir[0u];
            let _e919 = hx[1u];
            let _e921 = dir[1u];
            tt = min((_e912 / max(abs(_e914), 0.001f)), (_e919 / max(abs(_e921), 0.001f)));
            let _e926 = dir;
            let _e927 = tt;
            sc_1 = ((_e926 * _e927) * 1.02f);
            let _e930 = Q_1;
            let _e931 = sc_1;
            dist_1 = length((_e930 - _e931));
            let _e934 = Q_1;
            let _e938 = sv;
            param_78 = (((_e934 * 2.4f) + vec2(7f)) + _e938);
            param_79 = 0.9f;
            param_80 = 21f;
            let _e940 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
            n1_1 = _e940;
            let _e941 = dist_1;
            let _e946 = n1_1;
            let _e951 = (*leak);
            L_2 = (((exp(-(pow((_e941 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e946)))) * _e951) * 1.7f);
            let _e954 = L_2;
            param_81 = _e954;
            let _e955 = (*leakHue);
            param_82 = _e955;
            let _e956 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
            param_83 = _e956;
            let _e957 = toLin22_u0028_vf3_u003b((&param_83));
            let _e958 = L_2;
            let _e961 = acc_1;
            acc_1 = (_e961 + ((_e957 * _e958) * 0.8f));
        } else {
            let _e963 = ty;
            if (_e963 == 2i) {
                let _e965 = Q_1;
                let _e966 = dir;
                sp = dot(_e965, _e966);
                let _e968 = Q_1;
                let _e969 = per;
                tp = dot(_e968, _e969);
                let _e971 = sp;
                z1_ = ((_e971 - 0.27f) / 0.085f);
                let _e974 = sp;
                z2_ = ((_e974 - 0.27f) / 0.34f);
                let _e977 = z1_;
                let _e979 = z1_;
                let _e982 = z2_;
                let _e984 = z2_;
                band = (exp((-(_e977) * _e979)) + (0.35f * exp((-(_e982) * _e984))));
                let _e989 = tp;
                let _e994 = sv;
                param_84 = ((vec2<f32>((_e989 * 3.2f), 0.5f) + vec2(31f)) + _e994);
                param_85 = 0.8f;
                param_86 = 31f;
                let _e996 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                v_3 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e996)));
                let _e1000 = band;
                let _e1001 = v_3;
                let _e1003 = tp;
                let _e1008 = (*leak);
                L_3 = ((((_e1000 * _e1001) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e1003)))) * _e1008) * 1.4f);
                let _e1011 = (*leakHue);
                let _e1012 = sp;
                let _e1015 = L_3;
                param_87 = _e1015;
                param_88 = (_e1011 + (14f * _e1012));
                let _e1016 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                param_89 = _e1016;
                let _e1017 = toLin22_u0028_vf3_u003b((&param_89));
                let _e1018 = L_3;
                let _e1021 = acc_1;
                acc_1 = (_e1021 + ((_e1017 * _e1018) * 0.8f));
            } else {
                let _e1023 = ty;
                if (_e1023 == 3i) {
                    let _e1026 = hx[0u];
                    let _e1028 = dir[0u];
                    let _e1033 = hx[1u];
                    let _e1035 = dir[1u];
                    tt_1 = min((_e1026 / max(abs(_e1028), 0.001f)), (_e1033 / max(abs(_e1035), 0.001f)));
                    let _e1040 = dir;
                    let _e1041 = tt_1;
                    sc_2 = ((_e1040 * _e1041) * 1.05f);
                    let _e1044 = dir;
                    ax = -(_e1044);
                    let _e1046 = Q_1;
                    let _e1047 = sc_2;
                    r_2 = (_e1046 - _e1047);
                    let _e1049 = r_2;
                    let _e1050 = ax;
                    along_1 = dot(_e1049, _e1050);
                    let _e1052 = r_2;
                    let _e1054 = ax[1u];
                    let _e1057 = ax[0u];
                    lat = dot(_e1052, vec2<f32>(-(_e1054), _e1057));
                    let _e1060 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e1060, 0f)));
                    let _e1064 = lat;
                    let _e1066 = along_1;
                    let _e1071 = sv;
                    param_90 = ((vec2<f32>((_e1064 * 7f), (_e1066 * 2f)) + vec2(41f)) + _e1071);
                    param_91 = 0.8f;
                    param_92 = 33f;
                    let _e1073 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                    n1_2 = _e1073;
                    let _e1074 = lat;
                    let _e1075 = w_1;
                    zl = (_e1074 / _e1075);
                    let _e1077 = zl;
                    let _e1079 = zl;
                    let _e1082 = along_1;
                    let _e1088 = along_1;
                    let _e1091 = n1_2;
                    let _e1096 = (*leak);
                    L_4 = (((((exp((-(_e1077) * _e1079)) * exp((-(max(_e1082, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e1088)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e1091)))) * _e1096) * 2f);
                    let _e1099 = (*leakHue);
                    let _e1100 = along_1;
                    let _e1103 = L_4;
                    param_93 = _e1103;
                    param_94 = (_e1099 + (20f * _e1100));
                    let _e1104 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                    param_95 = _e1104;
                    let _e1105 = toLin22_u0028_vf3_u003b((&param_95));
                    let _e1106 = L_4;
                    let _e1109 = acc_1;
                    acc_1 = (_e1109 + ((_e1105 * _e1106) * 0.8f));
                } else {
                    let _e1111 = ty;
                    if (_e1111 == 4i) {
                        let _e1113 = Q_1;
                        let _e1114 = dir;
                        let _e1116 = dir;
                        let _e1118 = hx;
                        sp_1 = (dot(_e1113, _e1114) / max(dot(abs(_e1116), _e1118), 0.001f));
                        let _e1122 = Q_1;
                        let _e1126 = sv;
                        param_96 = (((_e1122 * 1.7f) + vec2(3f)) + _e1126);
                        param_97 = 1f;
                        param_98 = 41f;
                        let _e1128 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_96), (&param_97), (&param_98));
                        n1_3 = _e1128;
                        let _e1129 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1129);
                        let _e1131 = sm;
                        let _e1132 = sm;
                        let _e1134 = n1_3;
                        let _e1139 = (*leak);
                        L_5 = ((((_e1131 * _e1132) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1134)))) * _e1139) * 1.15f);
                        let _e1142 = (*leakHue);
                        let _e1143 = sp_1;
                        let _e1146 = L_5;
                        param_99 = _e1146;
                        param_100 = (_e1142 + (22f * _e1143));
                        let _e1147 = leakColor_u0028_f1_u003b_f1_u003b((&param_99), (&param_100));
                        param_101 = _e1147;
                        let _e1148 = toLin22_u0028_vf3_u003b((&param_101));
                        let _e1149 = L_5;
                        let _e1152 = acc_1;
                        acc_1 = (_e1152 + ((_e1148 * _e1149) * 0.8f));
                    } else {
                        let _e1154 = ty;
                        if (_e1154 == 6i) {
                            let _e1156 = (*leakSeed);
                            s_2 = (_e1156 + 1f);
                            let _e1158 = s_2;
                            param_102 = _e1158;
                            param_103 = 1f;
                            let _e1159 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                            ns = (1i + i32(floor((_e1159 * 2.999f))));
                            i_10 = 0i;
                            loop {
                                let _e1164 = i_10;
                                if (_e1164 < 3i) {
                                    let _e1166 = i_10;
                                    let _e1167 = ns;
                                    if (_e1166 >= _e1167) {
                                        break;
                                    }
                                    let _e1169 = i_10;
                                    fi_1 = f32(_e1169);
                                    let _e1171 = fi_1;
                                    k_2 = (10f * _e1171);
                                    let _e1173 = a0_;
                                    let _e1174 = k_2;
                                    let _e1176 = s_2;
                                    param_104 = _e1176;
                                    param_105 = (2f + _e1174);
                                    let _e1177 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    let _e1181 = fi_1;
                                    let _e1182 = k_2;
                                    let _e1184 = s_2;
                                    param_106 = _e1184;
                                    param_107 = (3f + _e1182);
                                    let _e1185 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    ang_2 = ((_e1173 + ((_e1177 - 0.5f) * 5.4f)) + (_e1181 * (1.5f + (1.8f * _e1185))));
                                    let _e1190 = ang_2;
                                    let _e1192 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1190), -(sin(_e1192)));
                                    let _e1197 = hx[0u];
                                    let _e1199 = dr_1[0u];
                                    let _e1204 = hx[1u];
                                    let _e1206 = dr_1[1u];
                                    tt_2 = min((_e1197 / max(abs(_e1199), 0.001f)), (_e1204 / max(abs(_e1206), 0.001f)));
                                    let _e1211 = dr_1;
                                    let _e1212 = tt_2;
                                    let _e1214 = k_2;
                                    let _e1216 = s_2;
                                    param_108 = _e1216;
                                    param_109 = (4f + _e1214);
                                    let _e1217 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    sc_3 = ((_e1211 * _e1212) * mix(0.8f, 1.14f, _e1217));
                                    let _e1220 = k_2;
                                    let _e1222 = s_2;
                                    param_110 = _e1222;
                                    param_111 = (5f + _e1220);
                                    let _e1223 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    phi = (_e1223 * 6.2832f);
                                    let _e1225 = k_2;
                                    let _e1227 = s_2;
                                    param_112 = _e1227;
                                    param_113 = (6f + _e1225);
                                    let _e1228 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                    st = _e1228;
                                    let _e1229 = phi;
                                    let _e1231 = phi;
                                    e1_ = vec2<f32>(cos(_e1229), sin(_e1231));
                                    let _e1235 = e1_[1u];
                                    let _e1238 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1235), _e1238);
                                    let _e1240 = k_2;
                                    let _e1242 = s_2;
                                    param_114 = _e1242;
                                    param_115 = (7f + _e1240);
                                    let _e1243 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                    ra = mix(0.12f, 0.52f, _e1243);
                                    let _e1245 = ra;
                                    let _e1246 = k_2;
                                    let _e1248 = s_2;
                                    param_116 = _e1248;
                                    param_117 = (8f + _e1246);
                                    let _e1249 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                    rb = (_e1245 * mix(0.22f, 1f, _e1249));
                                    let _e1252 = st;
                                    let _e1254 = st;
                                    if ((_e1252 > 0.34f) && (_e1254 < 0.67f)) {
                                        let _e1257 = k_2;
                                        let _e1259 = s_2;
                                        param_118 = _e1259;
                                        param_119 = (9f + _e1257);
                                        let _e1260 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_118), (&param_119));
                                        ra = mix(0.55f, 1.1f, _e1260);
                                        let _e1262 = k_2;
                                        let _e1264 = s_2;
                                        param_120 = _e1264;
                                        param_121 = (10f + _e1262);
                                        let _e1265 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_120), (&param_121));
                                        rb = mix(0.035f, 0.11f, _e1265);
                                    }
                                    let _e1267 = Q_1;
                                    let _e1268 = sc_3;
                                    q_3 = (_e1267 - _e1268);
                                    let _e1270 = q_3;
                                    let _e1271 = e1_;
                                    let _e1273 = ra;
                                    uu = (dot(_e1270, _e1271) / _e1273);
                                    let _e1275 = q_3;
                                    let _e1276 = e2_;
                                    let _e1278 = rb;
                                    vv = (dot(_e1275, _e1276) / _e1278);
                                    let _e1280 = uu;
                                    let _e1281 = uu;
                                    let _e1283 = vv;
                                    let _e1284 = vv;
                                    d2_ = ((_e1280 * _e1281) + (_e1283 * _e1284));
                                    let _e1287 = d2_;
                                    lobe = exp((-(pow(_e1287, 0.8f)) * 1.3f));
                                    let _e1292 = st;
                                    if (_e1292 >= 0.67f) {
                                        let _e1294 = k_2;
                                        let _e1296 = s_2;
                                        param_122 = _e1296;
                                        param_123 = (11f + _e1294);
                                        let _e1297 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_122), (&param_123));
                                        R = mix(0.22f, 0.42f, _e1297);
                                        let _e1299 = d2_;
                                        let _e1301 = ra;
                                        let _e1303 = R;
                                        zr = (((sqrt(_e1299) * _e1301) - _e1303) / 0.05f);
                                        let _e1306 = lobe;
                                        let _e1308 = zr;
                                        let _e1310 = zr;
                                        let _e1314 = d2_;
                                        lobe = ((0.8f * _e1306) + ((0.5f * exp((-(_e1308) * _e1310))) * exp((-(_e1314) * 0.25f))));
                                    }
                                    let _e1320 = uu;
                                    let _e1322 = vv;
                                    let _e1327 = fi_1;
                                    let _e1331 = sv;
                                    let _e1333 = fi_1;
                                    param_124 = (((vec2<f32>((_e1320 * 2.2f), (_e1322 * 3.4f)) + vec2(60f)) + vec2((_e1327 * 9f))) + _e1331);
                                    param_125 = 0.85f;
                                    param_126 = (61f + (_e1333 * 7f));
                                    let _e1336 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_124), (&param_125), (&param_126));
                                    n1_4 = _e1336;
                                    let _e1337 = k_2;
                                    let _e1339 = s_2;
                                    param_127 = _e1339;
                                    param_128 = (12f + _e1337);
                                    let _e1340 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_127), (&param_128));
                                    let _e1342 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1340) / (1f + (0.55f * _e1342)));
                                    let _e1346 = lobe;
                                    let _e1347 = n1_4;
                                    let _e1352 = amp;
                                    let _e1354 = (*leak);
                                    L_6 = ((((_e1346 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1347)))) * _e1352) * _e1354) * 1.7f);
                                    let _e1357 = (*leakHue);
                                    let _e1358 = k_2;
                                    let _e1360 = s_2;
                                    param_129 = _e1360;
                                    param_130 = (13f + _e1358);
                                    let _e1361 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_129), (&param_130));
                                    hue_1 = (_e1357 + ((_e1361 - 0.5f) * 80f));
                                    let _e1365 = L_6;
                                    param_131 = _e1365;
                                    let _e1366 = hue_1;
                                    param_132 = _e1366;
                                    let _e1367 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                                    param_133 = _e1367;
                                    let _e1368 = toLin22_u0028_vf3_u003b((&param_133));
                                    let _e1369 = L_6;
                                    let _e1372 = acc_1;
                                    acc_1 = (_e1372 + ((_e1368 * _e1369) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1374 = i_10;
                                    i_10 = (_e1374 + 1i);
                                }
                            }
                        } else {
                            let _e1377 = hx[0u];
                            let _e1379 = Q_1[0u];
                            let _e1383 = hx[1u];
                            let _e1385 = Q_1[1u];
                            e_7 = min((_e1377 - abs(_e1379)), (_e1383 - abs(_e1385)));
                            let _e1390 = Q_1[1u];
                            let _e1392 = Q_1[0u];
                            an = atan2(_e1390, _e1392);
                            let _e1394 = Q_1;
                            let _e1395 = Q_1;
                            ud = (_e1394 / vec2(max(length(_e1395), 0.001f)));
                            let _e1400 = ud;
                            let _e1402 = e_7;
                            let _e1404 = e_7;
                            let _e1411 = sv;
                            param_134 = ((((_e1400 * 2.4f) + vec2<f32>((_e1402 * 4f), (-(_e1404) * 2.6f))) + vec2(17f)) + _e1411);
                            param_135 = 0.8f;
                            param_136 = 51f;
                            let _e1413 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136));
                            n1_5 = _e1413;
                            let _e1414 = Q_1;
                            let _e1418 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1414 + vec2(0.0001f))), _e1418), -1f, 1f)));
                            let _e1423 = e_7;
                            let _e1428 = n1_5;
                            let _e1433 = side;
                            let _e1435 = (*leak);
                            L_7 = ((((exp((-(max(_e1423, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1428)))) * _e1433) * _e1435) * 1.15f);
                            let _e1438 = (*leakHue);
                            let _e1439 = an;
                            let _e1443 = L_7;
                            param_137 = _e1443;
                            param_138 = (_e1438 + (30f * sin(_e1439)));
                            let _e1444 = leakColor_u0028_f1_u003b_f1_u003b((&param_137), (&param_138));
                            param_139 = _e1444;
                            let _e1445 = toLin22_u0028_vf3_u003b((&param_139));
                            let _e1446 = L_7;
                            let _e1449 = acc_1;
                            acc_1 = (_e1449 + ((_e1445 * _e1446) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1451 = acc_1;
    return _e1451;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_140: vec2<f32>;
    var param_141: vec2<f32>;
    var param_142: f32;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;

    let _e601 = (*fuvDown_1);
    param_140 = _e601;
    let _e602 = (*outSize_1);
    param_141 = _e602;
    let _e605 = unnamed_1.B_P[29i];
    param_142 = _e605;
    let _e608 = unnamed_1.B_P[32i];
    param_143 = _e608;
    let _e611 = unnamed_1.B_P[33i];
    param_144 = _e611;
    let _e614 = unnamed_1.B_P[31i];
    param_145 = _e614;
    let _e617 = unnamed_1.B_P[30i];
    param_146 = _e617;
    let _e618 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
    return _e618;
}

fn lyLum_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> f32 {
    let _e593 = (*c_10);
    return dot(_e593, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_147: vec3<f32>;
    var n: f32;
    var x_9: f32;

    let _e597 = (*c_11);
    param_147 = _e597;
    let _e598 = lyLum_u0028_vf3_u003b((&param_147));
    l_3 = _e598;
    let _e600 = (*c_11)[0u];
    let _e602 = (*c_11)[1u];
    let _e604 = (*c_11)[2u];
    n = min(_e600, min(_e602, _e604));
    let _e608 = (*c_11)[0u];
    let _e610 = (*c_11)[1u];
    let _e612 = (*c_11)[2u];
    x_9 = max(_e608, max(_e610, _e612));
    let _e615 = n;
    if (_e615 < 0f) {
        let _e617 = l_3;
        let _e618 = (*c_11);
        let _e619 = l_3;
        let _e622 = l_3;
        let _e624 = l_3;
        let _e625 = n;
        (*c_11) = (vec3(_e617) + (((_e618 - vec3(_e619)) * _e622) / vec3(max((_e624 - _e625), 0.00001f))));
    }
    let _e632 = x_9;
    if (_e632 > 1f) {
        let _e634 = l_3;
        let _e635 = (*c_11);
        let _e636 = l_3;
        let _e639 = l_3;
        let _e642 = x_9;
        let _e643 = l_3;
        (*c_11) = (vec3(_e634) + (((_e635 - vec3(_e636)) * (1f - _e639)) / vec3(max((_e642 - _e643), 0.00001f))));
    }
    let _e650 = (*c_11);
    return _e650;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_12: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_148: vec3<f32>;
    var param_149: vec3<f32>;

    let _e596 = (*c_12);
    let _e597 = (*l_4);
    let _e598 = (*c_12);
    param_148 = _e598;
    let _e599 = lyLum_u0028_vf3_u003b((&param_148));
    param_149 = (_e596 + vec3((_e597 - _e599)));
    let _e603 = lyClip_u0028_vf3_u003b((&param_149));
    return _e603;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_150: vec3<f32>;
    var param_151: vec3<f32>;
    var param_152: f32;
    var param_153: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: f32;

    let _e602 = (*m_2);
    if (_e602 == 1i) {
        let _e604 = (*B);
        let _e605 = (*S);
        return (_e604 * _e605);
    }
    let _e607 = (*m_2);
    if (_e607 == 2i) {
        let _e609 = (*B);
        let _e612 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e609) * (vec3(1f) - _e612)));
    }
    let _e618 = (*m_2);
    if (_e618 == 3i) {
        let _e620 = (*B);
        let _e622 = (*S);
        let _e624 = (*B);
        let _e628 = (*S);
        let _e634 = (*B);
        return mix(((_e620 * 2f) * _e622), (vec3(1f) - (((vec3(1f) - _e624) * 2f) * (vec3(1f) - _e628))), step(vec3(0.5f), _e634));
    }
    let _e638 = (*m_2);
    if (_e638 == 4i) {
        let _e640 = (*B);
        let _e644 = (*B);
        let _e648 = (*B);
        let _e650 = (*B);
        let _e653 = (*B);
        D = mix((((((_e640 * 16f) - vec3(12f)) * _e644) + vec3(4f)) * _e648), sqrt(max(_e650, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e653));
        let _e657 = (*B);
        let _e658 = (*S);
        let _e662 = (*B);
        let _e664 = (*B);
        let _e669 = (*B);
        let _e670 = (*S);
        let _e674 = D;
        let _e675 = (*B);
        let _e679 = (*S);
        return mix((_e657 - (((vec3(1f) - (_e658 * 2f)) * _e662) * (vec3(1f) - _e664))), (_e669 + (((_e670 * 2f) - vec3(1f)) * (_e674 - _e675))), step(vec3(0.5f), _e679));
    }
    let _e683 = (*m_2);
    if (_e683 == 5i) {
        let _e685 = (*B);
        let _e687 = (*S);
        let _e689 = (*B);
        let _e693 = (*S);
        let _e699 = (*S);
        return mix(((_e685 * 2f) * _e687), (vec3(1f) - (((vec3(1f) - _e689) * 2f) * (vec3(1f) - _e693))), step(vec3(0.5f), _e699));
    }
    let _e703 = (*m_2);
    if (_e703 == 6i) {
        let _e705 = (*B);
        let _e706 = (*S);
        return min(_e705, _e706);
    }
    let _e708 = (*m_2);
    if (_e708 == 7i) {
        let _e710 = (*B);
        let _e711 = (*S);
        return max(_e710, _e711);
    }
    let _e713 = (*m_2);
    if (_e713 == 8i) {
        let _e715 = (*B);
        let _e716 = (*S);
        return min((_e715 / max((vec3(1f) - _e716), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e722 = (*m_2);
    if (_e722 == 9i) {
        let _e724 = (*B);
        let _e727 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e724) / max(_e727, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e733 = (*m_2);
    if (_e733 == 10i) {
        let _e735 = (*B);
        let _e736 = (*S);
        return abs((_e735 - _e736));
    }
    let _e739 = (*m_2);
    if (_e739 == 11i) {
        let _e741 = (*B);
        let _e742 = (*S);
        let _e744 = (*B);
        let _e746 = (*S);
        return ((_e741 + _e742) - ((_e744 * 2f) * _e746));
    }
    let _e749 = (*m_2);
    if (_e749 == 12i) {
        let _e751 = (*B);
        let _e752 = (*S);
        return min((_e751 + _e752), vec3<f32>(1f, 1f, 1f));
    }
    let _e755 = (*m_2);
    if (_e755 == 13i) {
        let _e757 = (*B);
        param_150 = _e757;
        let _e758 = lyLum_u0028_vf3_u003b((&param_150));
        let _e759 = (*S);
        param_151 = _e759;
        param_152 = _e758;
        let _e760 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_151), (&param_152));
        return _e760;
    }
    let _e761 = (*m_2);
    if (_e761 == 14i) {
        let _e763 = (*S);
        param_153 = _e763;
        let _e764 = lyLum_u0028_vf3_u003b((&param_153));
        let _e765 = (*B);
        param_154 = _e765;
        param_155 = _e764;
        let _e766 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_154), (&param_155));
        return _e766;
    }
    let _e767 = (*S);
    return _e767;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_11: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e595 = (*i_11);
    if (_e595 == 0i) {
        let _e597 = (*uv_6);
        let _e598 = (*lod_6);
        let _e599 = textureSampleLevel(T_ly0_, sDust, _e597, _e598);
        return _e599;
    }
    let _e600 = (*i_11);
    if (_e600 == 1i) {
        let _e602 = (*uv_6);
        let _e603 = (*lod_6);
        let _e604 = textureSampleLevel(T_ly1_, sDust, _e602, _e603);
        return _e604;
    }
    let _e605 = (*i_11);
    if (_e605 == 2i) {
        let _e607 = (*uv_6);
        let _e608 = (*lod_6);
        let _e609 = textureSampleLevel(T_ly2_, sDust, _e607, _e608);
        return _e609;
    }
    let _e610 = (*uv_6);
    let _e611 = (*lod_6);
    let _e612 = textureSampleLevel(T_ly3_, sDust, _e610, _e611);
    return _e612;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_156: f32;
    var param_157: f32;
    var param_158: f32;

    let _e597 = (*v_4)[0u];
    param_156 = max(_e597, 0f);
    let _e599 = l2s1_u0028_f1_u003b((&param_156));
    let _e601 = (*v_4)[1u];
    param_157 = max(_e601, 0f);
    let _e603 = l2s1_u0028_f1_u003b((&param_157));
    let _e605 = (*v_4)[2u];
    param_158 = max(_e605, 0f);
    let _e607 = l2s1_u0028_f1_u003b((&param_158));
    return vec3<f32>(_e599, _e603, _e607);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e595 = (*r_3);
    (*r_3) = clamp(_e595, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e597 = (*r_3);
    l_5 = dot(_e597, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e599 = l_5;
    let _e601 = (*r_3);
    let _e602 = l_5;
    let _e605 = (*k_3);
    return clamp((vec3(_e599) + ((_e601 - vec3(_e602)) * _e605)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e596 = (*y_4);
    l_6 = log2((max(_e596, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e601 = l_6;
    let _e602 = (*contrast);
    y2_ = (exp2((_e601 * _e602)) * 0.18f);
    let _e606 = y2_;
    return (max((_e606 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_8: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e594 = (*e_8);
    let _e595 = (*k_4);
    let _e596 = (*e_8);
    return (_e594 / (vec3(1f) + (_e596 * _e595)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_5: ptr<function, f32>) -> vec3<f32> {
    let _e594 = (*y_5);
    let _e595 = (*k_5);
    let _e596 = (*y_5);
    return (_e594 / (vec3(1f) - (clamp(_e596, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e595)));
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_13: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_2: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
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

    let _e648 = (*c_13);
    param_159 = clamp(_e648, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e650 = s2l_u0028_vf3_u003b((&param_159));
    B_1 = _e650;
    let _e651 = (*S_1);
    param_160 = clamp(_e651, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e653 = s2l_u0028_vf3_u003b((&param_160));
    T = _e653;
    let _e654 = (*mode);
    let _e656 = (*mode);
    if ((_e654 == 15i) || (_e656 == 16i)) {
        let _e659 = (*mode);
        k_6 = select(0.55f, 0.82f, (_e659 == 15i));
        let _e662 = B_1;
        param_161 = _e662;
        let _e663 = k_6;
        param_162 = _e663;
        let _e664 = deExpand_u0028_vf3_u003b_f1_u003b((&param_161), (&param_162));
        let _e666 = (*Dp)[2u];
        let _e669 = T;
        param_163 = _e669;
        let _e670 = k_6;
        param_164 = _e670;
        let _e671 = deExpand_u0028_vf3_u003b_f1_u003b((&param_163), (&param_164));
        let _e673 = (*Dp)[1u];
        let _e676 = (*w_2);
        E = ((_e664 * exp2(_e666)) + ((_e671 * exp2(_e673)) * _e676));
        let _e679 = E;
        param_165 = _e679;
        let _e680 = k_6;
        param_166 = _e680;
        let _e681 = deCompress_u0028_vf3_u003b_f1_u003b((&param_165), (&param_166));
        let _e682 = (*mode);
        param_167 = _e681;
        param_168 = select(1.2544f, 1.12f, (_e682 == 15i));
        let _e685 = dePrint_u0028_vf3_u003b_f1_u003b((&param_167), (&param_168));
        r_4 = _e685;
        let _e686 = (*mode);
        let _e689 = r_4;
        param_169 = _e689;
        param_170 = select(1.232f, 1.12f, (_e686 == 15i));
        let _e690 = deSat_u0028_vf3_u003b_f1_u003b((&param_169), (&param_170));
        r_4 = _e690;
    } else {
        let _e691 = (*mode);
        if (_e691 == 22i) {
            k_7 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e693 = T;
            param_171 = _e693;
            let _e694 = k_7;
            param_172 = _e694;
            let _e695 = deExpand_u0028_vf3_u003b_f1_u003b((&param_171), (&param_172));
            let _e696 = (*w_2);
            Ti = (_e695 * _e696);
            let _e698 = B_1;
            param_173 = _e698;
            let _e699 = k_7;
            param_174 = _e699;
            let _e700 = deExpand_u0028_vf3_u003b_f1_u003b((&param_173), (&param_174));
            let _e702 = (*Dp)[2u];
            let _e706 = Ti;
            let _e708 = (*Dp)[1u];
            inside = ((_e700 * exp2((-2f + _e702))) + (_e706 * exp2((-0.25f + _e708))));
            let _e713 = sky;
            param_175 = _e713;
            let _e714 = k_7;
            param_176 = _e714;
            let _e715 = deExpand_u0028_vf3_u003b_f1_u003b((&param_175), (&param_176));
            let _e716 = Ti;
            let _e718 = (*Dp)[1u];
            outside = (_e715 + (_e716 * exp2((-2.5f + _e718))));
            let _e723 = outside;
            let _e724 = inside;
            let _e725 = (*pm);
            E_1 = mix(_e723, _e724, vec3(clamp(_e725, 0f, 1f)));
            let _e729 = E_1;
            param_177 = _e729;
            let _e730 = k_7;
            param_178 = _e730;
            let _e731 = deCompress_u0028_vf3_u003b_f1_u003b((&param_177), (&param_178));
            param_179 = _e731;
            param_180 = 1.15f;
            let _e732 = dePrint_u0028_vf3_u003b_f1_u003b((&param_179), (&param_180));
            param_181 = _e732;
            param_182 = 1.1f;
            let _e733 = deSat_u0028_vf3_u003b_f1_u003b((&param_181), (&param_182));
            r_4 = _e733;
        } else {
            let _e734 = (*mode);
            if (_e734 == 17i) {
                let _e736 = B_1;
                let _e737 = T;
                let _e739 = (*Dp)[1u];
                let _e746 = (*w_2);
                r_4 = (_e736 * (vec3(1f) + ((clamp((_e737 * exp2((_e739 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e746)));
                let _e751 = r_4;
                param_183 = clamp(_e751, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_184 = 1.064f;
                let _e753 = dePrint_u0028_vf3_u003b_f1_u003b((&param_183), (&param_184));
                param_185 = _e753;
                param_186 = 1.12f;
                let _e754 = deSat_u0028_vf3_u003b_f1_u003b((&param_185), (&param_186));
                r_4 = _e754;
            } else {
                let _e755 = (*mode);
                if (_e755 == 18i) {
                    let _e757 = B_1;
                    let _e759 = T;
                    let _e761 = B_1;
                    let _e762 = T;
                    H = (((_e757 * 2f) * _e759) / max((_e761 + _e762), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e766 = B_1;
                    let _e767 = H;
                    let _e768 = (*w_2);
                    param_187 = mix(_e766, _e767, vec3(_e768));
                    param_188 = 1.12f;
                    let _e771 = dePrint_u0028_vf3_u003b_f1_u003b((&param_187), (&param_188));
                    param_189 = _e771;
                    param_190 = 1.12f;
                    let _e772 = deSat_u0028_vf3_u003b_f1_u003b((&param_189), (&param_190));
                    r_4 = _e772;
                } else {
                    let _e773 = (*c_13);
                    param_191 = _e773;
                    let _e774 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e776 = (*Dp)[2u];
                    b2_ = (_e774 * exp2(_e776));
                    let _e779 = (*S_1);
                    param_192 = clamp(_e779, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e781 = toLin22_u0028_vf3_u003b((&param_192));
                    let _e783 = (*Dp)[1u];
                    t2_ = (_e781 * exp2(_e783));
                    let _e786 = (*mode);
                    if (_e786 == 19i) {
                        let _e788 = b2_;
                        let _e789 = b2_;
                        let _e790 = t2_;
                        let _e793 = (*w_2);
                        r_4 = mix(_e788, ((_e789 + _e790) * 0.5f), vec3(_e793));
                    } else {
                        let _e796 = (*mode);
                        if (_e796 == 20i) {
                            let _e798 = b2_;
                            let _e799 = b2_;
                            let _e800 = t2_;
                            let _e802 = (*w_2);
                            r_4 = mix(_e798, max(_e799, _e800), vec3(_e802));
                        } else {
                            let _e805 = b2_;
                            let _e806 = b2_;
                            let _e807 = t2_;
                            let _e809 = (*w_2);
                            r_4 = mix(_e805, min(_e806, _e807), vec3(_e809));
                        }
                    }
                    let _e812 = r_4;
                    param_193 = _e812;
                    let _e813 = toSrgb22_u0028_vf3_u003b((&param_193));
                    return _e813;
                }
            }
        }
    }
    let _e814 = r_4;
    param_194 = _e814;
    let _e815 = l2s_u0028_vf3_u003b((&param_194));
    return _e815;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_12: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e595 = (*i_12);
    if (_e595 == 0i) {
        let _e597 = (*uv_7);
        let _e598 = (*lod_7);
        let _e599 = textureSampleLevel(T_ly0_, sLin, _e597, _e598);
        return _e599;
    }
    let _e600 = (*i_12);
    if (_e600 == 1i) {
        let _e602 = (*uv_7);
        let _e603 = (*lod_7);
        let _e604 = textureSampleLevel(T_ly1_, sLin, _e602, _e603);
        return _e604;
    }
    let _e605 = (*i_12);
    if (_e605 == 2i) {
        let _e607 = (*uv_7);
        let _e608 = (*lod_7);
        let _e609 = textureSampleLevel(T_ly2_, sLin, _e607, _e608);
        return _e609;
    }
    let _e610 = (*uv_7);
    let _e611 = (*lod_7);
    let _e612 = textureSampleLevel(T_ly3_, sLin, _e610, _e611);
    return _e612;
}

fn applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b(c_14: ptr<function, vec3<f32>>, fuvDown_2: ptr<function, vec2<f32>>, stage: ptr<function, i32>, outSize_2: ptr<function, vec2<f32>>, dustLod: ptr<function, f32>, pm_1: ptr<function, f32>) -> vec3<f32> {
    var fuv_1: vec2<f32>;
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

    let _e659 = (*fuvDown_2)[0u];
    let _e661 = (*fuvDown_2)[1u];
    fuv_1 = vec2<f32>(_e659, (1f - _e661));
    let _e667 = unnamed_2.B_LY[0i][0u];
    nl = i32((_e667 + 0.5f));
    i_13 = 0i;
    loop {
        let _e670 = i_13;
        if (_e670 < 4i) {
            let _e672 = i_13;
            let _e673 = nl;
            if (_e672 >= _e673) {
                break;
            }
            let _e675 = i_13;
            let _e679 = unnamed_2.B_LY[(1i + _e675)];
            A = _e679;
            let _e681 = A[3u];
            let _e684 = (*stage);
            if (i32((_e681 + 0.5f)) != _e684) {
                continue;
            }
            let _e687 = A[0u];
            kind = i32((_e687 + 0.5f));
            let _e691 = A[2u];
            mode_1 = i32((_e691 + 0.5f));
            let _e695 = A[1u];
            op = _e695;
            let _e696 = i_13;
            let _e700 = unnamed_2.B_LY[(5i + _e696)];
            Bp = _e700;
            let _e701 = i_13;
            let _e705 = unnamed_2.B_LY[(9i + _e701)];
            Cp = _e705;
            let _e706 = i_13;
            let _e710 = unnamed_2.B_LY[(13i + _e706)];
            Dp_1 = _e710;
            let _e711 = (*c_14);
            Bc = clamp(_e711, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e713 = kind;
            if (_e713 == 0i) {
                let _e715 = Cp;
                sz = _e715.zw;
                let _e717 = fuv_1;
                let _e720 = (*outSize_2);
                let _e722 = Bp;
                let _e724 = (*outSize_2);
                q_4 = (((_e717 - vec2(0.5f)) * _e720) - (_e722.zw * _e724));
                let _e728 = Bp[1u];
                cs = cos(_e728);
                let _e731 = Bp[1u];
                sn = sin(_e731);
                let _e733 = cs;
                let _e735 = q_4[0u];
                let _e737 = sn;
                let _e739 = q_4[1u];
                let _e742 = sn;
                let _e745 = q_4[0u];
                let _e747 = cs;
                let _e749 = q_4[1u];
                q_4 = vec2<f32>(((_e733 * _e735) + (_e737 * _e739)), ((-(_e742) * _e745) + (_e747 * _e749)));
                let _e754 = (*outSize_2)[0u];
                let _e756 = sz[0u];
                let _e759 = (*outSize_2)[1u];
                let _e761 = sz[1u];
                let _e765 = Bp[0u];
                s0_ = (max((_e754 / _e756), (_e759 / _e761)) * _e765);
                let _e767 = q_4;
                let _e768 = s0_;
                let _e771 = Cp;
                let _e774 = sz;
                lp = (((_e767 / vec2(_e768)) * _e771.xy) + (_e774 * 0.5f));
                let _e777 = s0_;
                lod_8 = clamp(log2(max((1f / _e777), 1f)), 0f, 12f);
                let _e782 = lp;
                let _e783 = sz;
                tuv = clamp((_e782 / _e783), vec2(0f), vec2(1f));
                let _e789 = tuv[0u];
                let _e791 = tuv[1u];
                let _e794 = i_13;
                param_195 = _e794;
                param_196 = vec2<f32>(_e789, (1f - _e791));
                let _e795 = lod_8;
                param_197 = _e795;
                let _e796 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                T_1 = _e796;
                let _e798 = lp[0u];
                let _e800 = sz[0u];
                let _e802 = lp[0u];
                let _e806 = lp[1u];
                let _e808 = sz[1u];
                let _e810 = lp[1u];
                e_9 = min(min(_e798, (_e800 - _e802)), min(_e806, (_e808 - _e810)));
                let _e814 = e_9;
                let _e815 = s0_;
                cov = clamp(((_e814 * _e815) + 0.5f), 0f, 1f);
                let _e819 = T_1;
                S_2 = _e819.xyz;
                let _e822 = Dp_1[0u];
                if (_e822 > 0.5f) {
                    let _e824 = S_2;
                    S_2 = vec3(dot(_e824, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e827 = cov;
                let _e829 = T_1[3u];
                a_7 = (_e827 * _e829);
                let _e831 = mode_1;
                if (_e831 >= 15i) {
                    let _e833 = a_7;
                    let _e834 = op;
                    let _e837 = mode_1;
                    param_198 = _e837;
                    let _e838 = (*c_14);
                    param_199 = _e838;
                    let _e839 = S_2;
                    param_200 = _e839;
                    param_201 = clamp((_e833 * _e834), 0f, 1f);
                    let _e840 = Dp_1;
                    param_202 = _e840;
                    let _e841 = (*pm_1);
                    param_203 = _e841;
                    let _e842 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
                    (*c_14) = _e842;
                    continue;
                }
            } else {
                let _e843 = kind;
                if (_e843 == 1i) {
                    let _e845 = (*fuvDown_2);
                    param_204 = _e845;
                    let _e846 = (*outSize_2);
                    param_205 = _e846;
                    let _e848 = Cp[0u];
                    param_206 = _e848;
                    let _e850 = Bp[1u];
                    param_207 = _e850;
                    let _e852 = Bp[3u];
                    param_208 = _e852;
                    let _e854 = Bp[2u];
                    param_209 = _e854;
                    let _e856 = Bp[0u];
                    param_210 = _e856;
                    let _e857 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210));
                    L_8 = _e857;
                    let _e858 = L_8;
                    param_211 = _e858;
                    let _e859 = toSrgb22_u0028_vf3_u003b((&param_211));
                    S_2 = clamp(_e859, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e862 = S_2[0u];
                    let _e864 = S_2[1u];
                    let _e866 = S_2[2u];
                    a_7 = clamp((max(_e862, max(_e864, _e866)) * 2.5f), 0f, 1f);
                } else {
                    let _e871 = kind;
                    if (_e871 == 3i) {
                        let _e873 = i_13;
                        param_212 = _e873;
                        let _e874 = (*fuvDown_2);
                        param_213 = _e874;
                        param_214 = 0f;
                        let _e875 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        S_2 = _e875.xyz;
                        a_7 = 1f;
                        let _e877 = mode_1;
                        if (_e877 == 0i) {
                            let _e879 = (*c_14);
                            let _e880 = S_2;
                            let _e881 = op;
                            (*c_14) = mix(_e879, _e880, vec3(clamp(_e881, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e885 = fuv_1;
                        let _e886 = (*outSize_2);
                        let _e889 = (*outSize_2)[0u];
                        let _e891 = (*outSize_2)[1u];
                        let _e895 = i_13;
                        param_215 = _e895;
                        param_216 = ((_e885 * _e886) / vec2(max(_e889, _e891)));
                        let _e896 = (*dustLod);
                        param_217 = _e896;
                        let _e897 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_215), (&param_216), (&param_217));
                        D_1 = _e897;
                        let _e899 = Bp[0u];
                        amt = _e899;
                        let _e900 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e900);
                        let _e902 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e902);
                        let _e905 = D_1[0u];
                        let _e906 = w1_2;
                        let _e909 = D_1[1u];
                        let _e910 = w2_;
                        lt = clamp(((_e905 * _e906) + (_e909 * _e910)), 0f, 1f);
                        let _e915 = D_1[2u];
                        let _e916 = w1_2;
                        let _e919 = D_1[3u];
                        let _e920 = w2_;
                        dk = clamp(((_e915 * _e916) + (_e919 * _e920)), 0f, 1f);
                        let _e924 = (*c_14);
                        let _e925 = mode_1;
                        param_218 = _e925;
                        let _e926 = Bc;
                        param_219 = _e926;
                        param_220 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e927 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_218), (&param_219), (&param_220));
                        let _e928 = lt;
                        let _e929 = amt;
                        let _e933 = op;
                        (*c_14) = mix(_e924, _e927, vec3(clamp(((_e928 * (0.3f + (0.55f * _e929))) * _e933), 0f, 1f)));
                        let _e938 = dk;
                        let _e939 = amt;
                        let _e943 = op;
                        let _e946 = (*c_14);
                        (*c_14) = (_e946 * (1f - ((_e938 * (0.3f + (0.45f * _e939))) * _e943)));
                        continue;
                    }
                }
            }
            let _e948 = (*c_14);
            let _e949 = S_2;
            let _e951 = mode_1;
            param_221 = _e951;
            let _e952 = Bc;
            param_222 = _e952;
            param_223 = clamp(_e949, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e953 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_221), (&param_222), (&param_223));
            let _e954 = a_7;
            let _e955 = op;
            (*c_14) = mix(_e948, _e953, vec3(clamp((_e954 * _e955), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e960 = i_13;
            i_13 = (_e960 + 1i);
        }
    }
    let _e962 = (*c_14);
    return _e962;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e595 = (*v_5)[0u];
    let _e597 = (*v_5)[1u];
    let _e599 = (*v_5)[2u];
    m_3 = max(_e595, max(_e597, _e599));
    let _e602 = m_3;
    if (_e602 <= 1f) {
        let _e604 = (*v_5);
        return _e604;
    }
    let _e605 = (*v_5);
    let _e606 = m_3;
    let _e609 = m_3;
    let _e618 = unnamed_1.B_P[61i];
    return mix((_e605 / vec3(_e606)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e609 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e618)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e602 = unnamed_1.B_P[61i];
    spec = _e602;
    let _e603 = spec;
    if (_e603 <= 0f) {
        let _e605 = (*v_6);
        return _e605;
    }
    let _e607 = (*v_6)[0u];
    let _e609 = (*v_6)[1u];
    let _e611 = (*v_6)[2u];
    m_4 = max(_e607, max(_e609, _e611));
    let _e614 = m_4;
    let _e617 = (*v_6)[0u];
    let _e619 = (*v_6)[2u];
    let _e621 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e614) * smoothstep(0.02f, 0.28f, ((_e617 - _e619) / max(_e621, 0.0001f))));
    let _e626 = w_3;
    if (_e626 <= 0f) {
        let _e628 = (*v_6);
        return _e628;
    }
    let _e629 = spec;
    let _e631 = w_3;
    a_8 = ((2.62f * _e629) * _e631);
    let _e633 = a_8;
    cs_1 = cos(_e633);
    let _e635 = a_8;
    sn_1 = sin(_e635);
    let _e637 = (*v_6);
    let _e638 = cs_1;
    let _e640 = (*v_6);
    let _e642 = sn_1;
    let _e645 = (*v_6);
    let _e648 = cs_1;
    r_5 = (((_e637 * _e638) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e640) * _e642)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e645)) * (1f - _e648)));
    let _e652 = r_5;
    return max(_e652, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_14: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_3: vec3<f32>;
    var param_224: vec3<f32>;
    var param_225: vec3<f32>;

    let _e598 = textureDimensions(T_dz, 0i);
    let _e603 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e598).x)), f32(bitcast<u32>(vec2<i32>(_e603).y))));
    let _e611 = (*p_5);
    let _e612 = px;
    let _e614 = (_e611 + (_e612 * vec2<f32>(1f, 1f)));
    let _e615 = (*i_14);
    let _e619 = vec3<f32>(_e614.x, _e614.y, f32(_e615));
    let _e625 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e619.x, _e619.y), i32(_e619.z), 0f);
    let _e627 = (*p_5);
    let _e628 = px;
    let _e630 = (_e627 + (_e628 * vec2<f32>(-1f, 1f)));
    let _e631 = (*i_14);
    let _e635 = vec3<f32>(_e630.x, _e630.y, f32(_e631));
    let _e641 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e635.x, _e635.y), i32(_e635.z), 0f);
    let _e644 = (*p_5);
    let _e645 = px;
    let _e647 = (_e644 + (_e645 * vec2<f32>(1f, -1f)));
    let _e648 = (*i_14);
    let _e652 = vec3<f32>(_e647.x, _e647.y, f32(_e648));
    let _e658 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e652.x, _e652.y), i32(_e652.z), 0f);
    let _e661 = (*p_5);
    let _e662 = px;
    let _e664 = (_e661 + (_e662 * vec2<f32>(-1f, -1f)));
    let _e665 = (*i_14);
    let _e669 = vec3<f32>(_e664.x, _e664.y, f32(_e665));
    let _e675 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e669.x, _e669.y), i32(_e669.z), 0f);
    s_3 = (((_e625.xyz + _e641.xyz) + _e658.xyz) + _e675.xyz);
    let _e678 = s_3;
    param_224 = (_e678 * 0.25f);
    let _e680 = dzSp_u0028_vf3_u003b((&param_224));
    param_225 = _e680;
    let _e681 = dzc_u0028_vf3_u003b((&param_225));
    return _e681;
}

fn applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b(cIn: ptr<function, vec3<f32>>, uv_8: ptr<function, vec2<f32>>, fuv_2: ptr<function, vec2<f32>>) -> vec3<f32> {
    var c_15: vec3<f32>;
    var md: f32;
    var local_4: f32;
    var pp: vec2<f32>;
    var lc0_: f32;
    var m_5: f32;
    var ta: f32;
    var dist_2: f32;
    var hw_1: f32;
    var fr: f32;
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
    var gl2_: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_241: f32;
    var hb: vec3<f32>;
    var param_242: vec2<f32>;
    var param_243: u32;
    var param_244: f32;
    var mxc: f32;
    var phi_3597_: bool;
    var phi_3605_: bool;
    var phi_3613_: bool;

    let _e639 = (*cIn);
    c_15 = _e639;
    let _e642 = unnamed_1.B_P[50i];
    let _e643 = (_e642 > 0f);
    phi_3597_ = _e643;
    if !(_e643) {
        let _e647 = unnamed_1.B_P[60i];
        phi_3597_ = (_e647 > 0f);
    }
    let _e650 = phi_3597_;
    phi_3605_ = _e650;
    if !(_e650) {
        let _e654 = unnamed_1.B_P[63i];
        phi_3605_ = (_e654 > 0f);
    }
    let _e657 = phi_3605_;
    phi_3613_ = _e657;
    if !(_e657) {
        let _e661 = unnamed_1.B_P[67i];
        phi_3613_ = (_e661 > 0f);
    }
    let _e664 = phi_3613_;
    if !(_e664) {
        let _e666 = c_15;
        return _e666;
    }
    let _e669 = unnamed_1.B_P[50i];
    if (_e669 > 0f) {
        let _e673 = unnamed_1.B_P[51i];
        if (_e673 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e677 = unnamed_1.B_P[51i];
            local_4 = floor((_e677 + 0.5f));
        }
        let _e680 = local_4;
        md = _e680;
        let _e682 = (*fuv_2)[0u];
        let _e684 = (*fuv_2)[1u];
        pp = ((vec2<f32>(_e682, (1f - _e684)) - vec2(0.5f)) * 2f);
        let _e690 = c_15;
        lc0_ = dot(_e690, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e692 = md;
        if (_e692 == 3f) {
            let _e696 = unnamed_1.B_P[52i];
            ta = (_e696 * 0.017453292f);
            let _e698 = pp;
            let _e699 = ta;
            let _e702 = ta;
            let _e708 = unnamed_1.B_P[56i];
            dist_2 = abs((dot(_e698, vec2<f32>(-(sin(_e699)), cos(_e702))) - _e708));
            let _e713 = unnamed_1.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e713);
            let _e715 = hw_1;
            let _e716 = hw_1;
            let _e718 = dist_2;
            m_5 = smoothstep(_e715, (_e716 + 0.5f), _e718);
        } else {
            let _e722 = unnamed_1.B_P[54i];
            if (_e722 > 0f) {
                let _e726 = unnamed_1.B_P[55i];
                fr = mix(0.1f, 0.8f, _e726);
                let _e728 = fr;
                let _e729 = fr;
                let _e731 = pp;
                let _e737 = unnamed_1.B_P[54i];
                m_5 = mix(1f, smoothstep(_e728, (_e729 + 0.5f), (length(_e731) * 0.7071f)), _e737);
            }
        }
        let _e741 = unnamed_1.B_P[57i];
        if (_e741 > 0f) {
            let _e743 = lc0_;
            let _e747 = unnamed_1.B_P[57i];
            let _e749 = m_5;
            m_5 = (_e749 * mix(1f, smoothstep(0.15f, 0.75f, _e743), _e747));
        } else {
            let _e753 = unnamed_1.B_P[57i];
            if (_e753 < 0f) {
                let _e755 = lc0_;
                let _e760 = unnamed_1.B_P[57i];
                let _e763 = m_5;
                m_5 = (_e763 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e755)), -(_e760)));
            }
        }
        let _e765 = m_5;
        t_1 = (clamp(_e765, 0f, 1f) * 3f);
        let _e768 = t_1;
        if (_e768 <= 1f) {
            let _e770 = c_15;
            let _e771 = (*uv_8);
            param_226 = _e771;
            param_227 = 0u;
            let _e772 = dzL_u0028_vf2_u003b_u1_u003b((&param_226), (&param_227));
            let _e773 = t_1;
            bl = mix(_e770, _e772, vec3(_e773));
        } else {
            let _e776 = t_1;
            if (_e776 <= 2f) {
                let _e778 = (*uv_8);
                param_228 = _e778;
                param_229 = 0u;
                let _e779 = dzL_u0028_vf2_u003b_u1_u003b((&param_228), (&param_229));
                let _e780 = (*uv_8);
                param_230 = _e780;
                param_231 = 1u;
                let _e781 = dzL_u0028_vf2_u003b_u1_u003b((&param_230), (&param_231));
                let _e782 = t_1;
                bl = mix(_e779, _e781, vec3((_e782 - 1f)));
            } else {
                let _e786 = (*uv_8);
                param_232 = _e786;
                param_233 = 1u;
                let _e787 = dzL_u0028_vf2_u003b_u1_u003b((&param_232), (&param_233));
                let _e788 = (*uv_8);
                param_234 = _e788;
                param_235 = 2u;
                let _e789 = dzL_u0028_vf2_u003b_u1_u003b((&param_234), (&param_235));
                let _e790 = t_1;
                bl = mix(_e787, _e789, vec3((_e790 - 2f)));
            }
        }
        let _e794 = t_1;
        tw = min(_e794, 1f);
        let _e796 = md;
        if (_e796 == 2f) {
            let _e798 = bl;
            let _e799 = c_15;
            let _e802 = bl;
            let _e810 = tw;
            bl = mix(_e798, (vec3(1f) - ((vec3(1f) - _e799) * (vec3(1f) - clamp((_e802 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e810)));
        }
        let _e816 = unnamed_1.B_P[53i];
        if (_e816 > 0f) {
            let _e818 = bl;
            let _e821 = unnamed_1.B_P[53i];
            let _e824 = bl;
            let _e828 = tw;
            let _e830 = bl;
            bl = (_e830 + ((((_e818 * _e821) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e824, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e828));
        }
        let _e834 = unnamed_1.B_P[58i];
        if (_e834 > 0f) {
            let _e838 = unnamed_1.B_P[59i];
            param_236 = (_e838 / 360f);
            let _e840 = hue2rgb_u0028_f1_u003b((&param_236));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e840, vec3(0.6f));
            let _e843 = tc;
            let _e845 = tc;
            tc = (_e845 / vec3(dot(_e843, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e848 = bl;
            let _e849 = bl;
            let _e851 = tc;
            let _e855 = unnamed_1.B_P[58i];
            let _e857 = tw;
            bl = mix(_e848, (_e851 * dot(_e849, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e855 * 0.85f) * _e857)));
        }
        let _e861 = bl;
        c_15 = _e861;
    }
    let _e864 = unnamed_1.B_P[60i];
    if (_e864 > 0f) {
        let _e866 = (*uv_8);
        param_237 = _e866;
        param_238 = 5u;
        let _e867 = dzL_u0028_vf2_u003b_u1_u003b((&param_237), (&param_238));
        bw = _e867;
        let _e868 = bw;
        lw = dot(_e868, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e870 = bw;
        let _e871 = lw;
        let _e876 = unnamed_1.B_P[60i];
        let _e879 = bw;
        let _e880 = bw;
        let _e884 = unnamed_1.B_P[60i];
        let _e888 = c_15;
        c_15 = (_e888 + ((((_e870 - vec3(_e871)) * _e876) * 1.1f) + (((_e879 * _e880) * _e884) * 0.1f)));
    }
    let _e892 = unnamed_1.B_P[63i];
    if (_e892 > 0f) {
        let _e896 = unnamed_1.B_P[65i];
        if (_e896 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e900 = unnamed_1.B_P[65i];
            local_5 = floor((_e900 + 0.5f));
        }
        let _e903 = local_5;
        gm_1 = _e903;
        let _e904 = (*uv_8);
        param_239 = _e904;
        param_240 = 3u;
        let _e905 = dzL_u0028_vf2_u003b_u1_u003b((&param_239), (&param_240));
        gb = _e905;
        let _e906 = gb;
        gl2_ = dot(_e906, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e910 = unnamed_1.B_P[63i];
        g = _e910;
        let _e911 = gm_1;
        if (_e911 == 2f) {
            let _e913 = c_15;
            let _e914 = c_15;
            let _e917 = gb;
            let _e925 = g;
            c_15 = mix(_e913, (vec3(1f) - ((vec3(1f) - _e914) * (vec3(1f) - clamp((_e917 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e925 * 0.85f)));
            let _e929 = c_15;
            let _e930 = gb;
            let _e931 = g;
            c_15 = mix(_e929, _e930, vec3((_e931 * 0.22f)));
            let _e935 = c_15;
            let _e939 = g;
            let _e941 = c_15;
            c_15 = (_e941 + (((vec3(1f) - _e935) * 0.05f) * _e939));
        } else {
            let _e943 = gb;
            let _e944 = gl2_;
            gc = (_e943 * smoothstep(0.2f, 0.85f, _e944));
            let _e947 = gm_1;
            if (_e947 == 3f) {
                let _e951 = unnamed_1.B_P[66i];
                param_241 = (_e951 / 360f);
                let _e953 = hue2rgb_u0028_f1_u003b((&param_241));
                tc_1 = _e953;
                let _e954 = gc;
                let _e955 = tc_1;
                let _e956 = gl2_;
                gc = mix(_e954, ((_e955 * smoothstep(0.12f, 0.8f, _e956)) * 1.1f), vec3(0.8f));
            }
            let _e962 = c_15;
            let _e965 = gc;
            let _e966 = g;
            c_15 = (vec3(1f) - ((vec3(1f) - _e962) * (vec3(1f) - clamp((_e965 * _e966), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e974 = c_15;
            let _e975 = gb;
            let _e976 = g;
            c_15 = mix(_e974, _e975, vec3((_e976 * 0.15f)));
        }
    }
    let _e982 = unnamed_1.B_P[67i];
    if (_e982 > 0f) {
        let _e984 = (*uv_8);
        param_242 = _e984;
        param_243 = 4u;
        let _e985 = dzL_u0028_vf2_u003b_u1_u003b((&param_242), (&param_243));
        hb = _e985;
        let _e988 = unnamed_1.B_P[69i];
        param_244 = (_e988 / 360f);
        let _e990 = hue2rgb_u0028_f1_u003b((&param_244));
        let _e991 = hb;
        let _e1000 = unnamed_1.B_P[67i];
        let _e1003 = c_15;
        c_15 = (_e1003 + (((_e990 * (1f - exp((-(dot(_e991, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e1000) * 0.95f));
    }
    let _e1006 = c_15[0u];
    let _e1008 = c_15[1u];
    let _e1010 = c_15[2u];
    mxc = max(_e1006, max(_e1008, _e1010));
    let _e1013 = mxc;
    if (_e1013 > 1.3f) {
        let _e1015 = mxc;
        let _e1017 = c_15;
        c_15 = (_e1017 * (1.3f / _e1015));
    }
    let _e1019 = c_15;
    return max(_e1019, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_16: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_4: vec3<f32>;

    let _e598 = unnamed.FULL[2u];
    if (_e598 == 0u) {
        let _e600 = (*c_16);
        return _e600;
    }
    let _e601 = (*c_16);
    a_9 = abs(_e601.xyz);
    let _e604 = (*c_16);
    let _e607 = a_9;
    let _e613 = a_9;
    let _e616 = a_9;
    l_7 = (sign(_e604.xyz) * select(pow(((_e607 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e613 / vec3(12.92f)), (_e616 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e620 = l_7;
    let _e622 = l_7;
    let _e624 = l_7;
    s_4 = vec3<f32>(dot(_e620, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e622, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e624, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e627 = s_4;
    a_9 = abs(_e627);
    let _e629 = s_4;
    let _e631 = a_9;
    let _e636 = a_9;
    let _e638 = a_9;
    let _e641 = (sign(_e629) * select(((pow(_e631, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e636 * 12.92f), (_e638 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e643 = (*c_16)[3u];
    return vec4<f32>(_e641.x, _e641.y, _e641.z, _e643);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_9: ptr<function, vec2<f32>>, fuv_3: ptr<function, vec2<f32>>, outSize_3: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_245: vec4<f32>;
    var param_246: vec4<f32>;

    let _e608 = unnamed_1.B_P[62i];
    if (_e608 <= 0f) {
        let _e610 = (*base);
        return _e610;
    }
    let _e611 = (*fuv_3);
    dv = (_e611 - vec2(0.5f));
    let _e614 = dv;
    dl_1 = length(_e614);
    let _e616 = dv;
    let _e617 = dl_1;
    let _e623 = unnamed_1.B_P[62i];
    sh = (((_e616 * (0.35f + (1.5f * _e617))) * _e623) * 0.03f);
    let _e626 = sh;
    let _e627 = (*outSize_3);
    dp = (_e626 * _e627);
    let _e630 = (*mv)[0u];
    let _e632 = dp[0u];
    let _e635 = (*mv)[1u];
    let _e637 = dp[1u];
    let _e641 = (*mv)[2u];
    let _e643 = dp[0u];
    let _e646 = (*mv)[3u];
    let _e648 = dp[1u];
    let _e652 = (*size_2);
    du = (vec2<f32>(((_e630 * _e632) + (_e635 * _e637)), ((_e641 * _e643) + (_e646 * _e648))) / _e652);
    let _e654 = (*base);
    ab = _e654;
    let _e655 = (*uv_9);
    let _e656 = du;
    let _e658 = textureSampleLevel(T_src, sLin, (_e655 + _e656), 0f);
    param_245 = _e658;
    let _e659 = srcFix_u0028_vf4_u003b((&param_245));
    ab[0u] = clamp(_e659.x, 0f, 1f);
    let _e663 = (*uv_9);
    let _e664 = du;
    let _e666 = textureSampleLevel(T_src, sLin, (_e663 - _e664), 0f);
    param_246 = _e666;
    let _e667 = srcFix_u0028_vf4_u003b((&param_246));
    ab[2u] = clamp(_e667.z, 0f, 1f);
    let _e671 = ab;
    return _e671;
}

fn srgb2p3_u0028_vf3_u003b(c_17: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_8: vec3<f32>;
    var param_247: vec3<f32>;
    var p_6: vec3<f32>;
    var param_248: f32;
    var param_249: f32;
    var param_250: f32;

    let _e599 = (*c_17);
    param_247 = _e599;
    let _e600 = s2lx_u0028_vf3_u003b((&param_247));
    l_8 = _e600;
    let _e601 = l_8;
    let _e603 = l_8;
    let _e605 = l_8;
    p_6 = vec3<f32>(dot(_e601, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e603, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e605, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e609 = p_6[0u];
    param_248 = clamp(_e609, 0f, 1f);
    let _e611 = l2s1_u0028_f1_u003b((&param_248));
    let _e613 = p_6[1u];
    param_249 = clamp(_e613, 0f, 1f);
    let _e615 = l2s1_u0028_f1_u003b((&param_249));
    let _e617 = p_6[2u];
    param_250 = clamp(_e617, 0f, 1f);
    let _e619 = l2s1_u0028_f1_u003b((&param_250));
    return vec3<f32>(_e611, _e615, _e619);
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_10: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e596 = (*x_10);
    let _e597 = (*e0_);
    let _e599 = (*e1_1);
    let _e600 = (*e0_);
    t_2 = clamp(((_e596 - _e597) / (_e599 - _e600)), 0f, 1f);
    let _e604 = t_2;
    let _e605 = t_2;
    let _e607 = t_2;
    return ((_e604 * _e605) * (3f - (2f * _e607)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_1: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_251: f32;
    var param_252: f32;
    var param_253: f32;
    var dk_1: f32;
    var param_254: f32;
    var param_255: f32;
    var param_256: f32;
    var c_18: vec3<f32>;

    let _e607 = (*cv)[0u];
    let _e610 = (*dO)[0u];
    let _e614 = (*cv)[1u];
    let _e617 = (*dO)[1u];
    de = min(((0.5f * _e607) - abs(_e610)), ((0.5f * _e614) - abs(_e617)));
    let _e621 = (*zoom);
    let _e623 = (*zoom);
    param_251 = (0.7f / _e621);
    param_252 = (1.5f / _e623);
    let _e625 = de;
    param_253 = _e625;
    let _e626 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_251), (&param_252), (&param_253));
    ln = (1f - _e626);
    let _e628 = (*fr_1);
    param_254 = 0.18f;
    param_255 = 0.38f;
    param_256 = dot(_e628.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e631 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_254), (&param_255), (&param_256));
    dk_1 = (1f - _e631);
    let _e633 = (*fr_1);
    let _e635 = ln;
    let _e636 = dk_1;
    c_18 = mix(_e633.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e635 * _e636) * 0.9f)));
    let _e641 = c_18;
    let _e643 = (*fr_1)[3u];
    return vec4<f32>(_e641.x, _e641.y, _e641.z, _e643);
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

    let _e606 = (*h_4);
    texel = (_e606 / 36f);
    let _e608 = texel;
    if !((_e608 > 0f)) {
        return 0f;
    }
    let _e612 = (*q_5)[0u];
    let _e613 = texel;
    tx = (_e612 / _e613);
    let _e616 = (*q_5)[1u];
    let _e617 = texel;
    ty_1 = (_e616 / _e617);
    let _e619 = (*row);
    if (_e619 == 0i) {
        let _e622 = (*tw4_)[0u];
        local_6 = _e622;
    } else {
        let _e623 = (*row);
        if (_e623 == 1i) {
            let _e626 = (*tw4_)[1u];
            local_7 = _e626;
        } else {
            let _e627 = (*row);
            if (_e627 == 2i) {
                let _e630 = (*tw4_)[2u];
                local_8 = _e630;
            } else {
                let _e632 = (*tw4_)[3u];
                local_8 = _e632;
            }
            let _e633 = local_8;
            local_7 = _e633;
        }
        let _e634 = local_7;
        local_6 = _e634;
    }
    let _e635 = local_6;
    tw_1 = _e635;
    let _e636 = tx;
    let _e638 = tx;
    let _e639 = tw_1;
    let _e642 = ty_1;
    let _e645 = ty_1;
    if ((((_e636 < 0f) || (_e638 > _e639)) || (_e642 < -14f)) || (_e645 > 48f)) {
        return 0f;
    }
    let _e648 = texel;
    let _e649 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e648 * _e649), 0.000001f))), 0f);
    let _e655 = tx;
    let _e657 = (*row);
    let _e661 = ty_1;
    tuv_1 = vec2<f32>((_e655 / 4096f), ((((f32(_e657) * 64f) + 50f) - _e661) / 256f));
    let _e665 = tuv_1;
    let _e666 = lod_9;
    let _e667 = textureSampleLevel(T_frTex, frTxtSmp, _e665, _e666);
    return _e667.x;
}

fn fr_hash12_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e595 = (*p_7)[0u];
    let _e597 = (*p_7)[1u];
    let _e599 = (*p_7)[0u];
    p3_1 = fract((vec3<f32>(_e595, _e597, _e599) * 0.1031f));
    let _e603 = p3_1;
    let _e604 = p3_1;
    let _e609 = p3_1;
    p3_1 = (_e609 + vec3(dot(_e603, (_e604.yzx + vec3(33.33f)))));
    let _e613 = p3_1[0u];
    let _e615 = p3_1[1u];
    let _e618 = p3_1[2u];
    return fract(((_e613 + _e615) * _e618));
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

    let _e601 = (*p_8);
    i_15 = floor(_e601);
    let _e603 = (*p_8);
    f_5 = fract(_e603);
    let _e605 = f_5;
    let _e606 = f_5;
    let _e608 = f_5;
    f_5 = ((_e605 * _e606) * (vec2(3f) - (_e608 * 2f)));
    let _e613 = i_15;
    param_257 = _e613;
    let _e614 = fr_hash12_u0028_vf2_u003b((&param_257));
    let _e615 = i_15;
    param_258 = (_e615 + vec2<f32>(1f, 0f));
    let _e617 = fr_hash12_u0028_vf2_u003b((&param_258));
    let _e619 = f_5[0u];
    a_10 = mix(_e614, _e617, _e619);
    let _e621 = i_15;
    param_259 = (_e621 + vec2<f32>(0f, 1f));
    let _e623 = fr_hash12_u0028_vf2_u003b((&param_259));
    let _e624 = i_15;
    param_260 = (_e624 + vec2<f32>(1f, 1f));
    let _e626 = fr_hash12_u0028_vf2_u003b((&param_260));
    let _e628 = f_5[0u];
    b_5 = mix(_e623, _e626, _e628);
    let _e630 = a_10;
    let _e631 = b_5;
    let _e633 = f_5[1u];
    return mix(_e630, _e631, _e633);
}

fn frFbm_u0028_vf2_u003b(p_9: ptr<function, vec2<f32>>) -> f32 {
    var s_5: f32;
    var a_11: f32;
    var k_8: i32;
    var param_261: vec2<f32>;

    s_5 = 0f;
    a_11 = 0.5f;
    k_8 = 0i;
    loop {
        let _e597 = k_8;
        if (_e597 < 5i) {
            let _e599 = a_11;
            let _e600 = (*p_9);
            param_261 = _e600;
            let _e601 = frN_u0028_vf2_u003b((&param_261));
            let _e603 = s_5;
            s_5 = (_e603 + (_e599 * _e601));
            let _e605 = (*p_9);
            (*p_9) = ((_e605 * 2.03f) + vec2(17.3f));
            let _e609 = a_11;
            a_11 = (_e609 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e611 = k_8;
            k_8 = (_e611 + 1i);
        }
    }
    let _e613 = s_5;
    return (_e613 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_19: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e597 = (*A_1);
    let _e598 = (*a_12);
    let _e600 = (*A_1);
    let _e601 = (*a_12);
    n_1 = ((_e597 + _e598) - (_e600 * _e601));
    let _e604 = (*C);
    let _e605 = (*A_1);
    let _e607 = (*a_12);
    let _e610 = (*c_19);
    let _e611 = (*a_12);
    let _e614 = n_1;
    (*C) = ((((_e604 * _e605) * (1f - _e607)) + (_e610 * _e611)) / vec3(max(_e614, 0.0001f)));
    let _e618 = n_1;
    (*A_1) = _e618;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_9: ptr<function, f32>) -> f32 {
    var param_262: vec2<f32>;

    let _e595 = (*seed_2);
    let _e597 = (*k_9);
    let _e600 = (*k_9);
    param_262 = vec2<f32>(((_e595 * 0.731f) + (_e597 * 7.13f)), (_e600 + 1.7f));
    let _e603 = fr_hash12_u0028_vf2_u003b((&param_262));
    return _e603;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_10: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e596 = (*p_10);
    let _e598 = (*hp);
    let _e600 = (*r_6);
    q_6 = ((abs(_e596) - _e598) + vec2(_e600));
    let _e603 = q_6;
    let _e607 = q_6[0u];
    let _e609 = q_6[1u];
    let _e613 = (*r_6);
    return ((length(max(_e603, vec2<f32>(0f, 0f))) + min(max(_e607, _e609), 0f)) - _e613);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_11: vec3<f32>;

    let _e594 = (*h_5);
    p_11 = (abs(((fract((vec3(_e594) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e604 = p_11;
    return clamp(_e604, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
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
    var k_10: f32;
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
    var phi_2545_: bool;
    var phi_2554_: bool;

    let _e987 = (*zoom_2);
    aa = (0.8f / _e987);
    let _e989 = (*dO_1);
    let _e990 = (*cen_1);
    p_12 = (_e989 - _e990);
    let _e994 = unnamed_1.B_P[89i];
    seed_3 = (_e994 * 13.17f);
    let _e998 = unnamed_1.B_P[85i];
    lum = _e998;
    let _e999 = lum;
    let _e1006 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e999) - 1f))) * _e1006);
    let _e1008 = lum;
    let _e1010 = chroma;
    let _e1013 = unnamed_1.B_P[83i];
    param_263 = (_e1013 / 360f);
    let _e1015 = fr_hue2rgb_u0028_f1_u003b((&param_263));
    col_1 = clamp((vec3(_e1008) + ((_e1015 - vec3(0.5f)) * _e1010)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1022 = (*hp_1)[0u];
    let _e1024 = (*hp_1)[1u];
    mh = min(_e1022, _e1024);
    let _e1028 = unnamed_1.B_P[86i];
    let _e1030 = mh;
    rr = ((_e1028 * 0.35f) * _e1030);
    let _e1034 = unnamed_1.B_P[88i];
    rough = _e1034;
    let _e1035 = p_12;
    param_264 = _e1035;
    let _e1036 = (*hp_1);
    param_265 = _e1036;
    let _e1037 = rr;
    param_266 = _e1037;
    let _e1038 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_264), (&param_265), (&param_266));
    sd = _e1038;
    let _e1039 = aa;
    param_267 = -(_e1039);
    let _e1041 = aa;
    param_268 = _e1041;
    let _e1042 = sd;
    param_269 = _e1042;
    let _e1043 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_267), (&param_268), (&param_269));
    cov_1 = (1f - _e1043);
    let _e1045 = col_1;
    fc = _e1045;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e1046 = p_12;
    let _e1047 = (*T_2);
    param_270 = (_e1046 + vec2<f32>(0f, (_e1047 * 0.1f)));
    let _e1051 = (*hp_1);
    param_271 = _e1051;
    let _e1052 = rr;
    param_272 = _e1052;
    let _e1053 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
    sdS = _e1053;
    let _e1056 = unnamed_1.B_P[87i];
    let _e1058 = sdS;
    let _e1061 = (*T_2);
    shadow = ((_e1056 * 0.6f) * exp((-(max(_e1058, 0f)) / max((_e1061 * 0.28f), 1f))));
    let _e1067 = (*st_1);
    if (_e1067 == 1i) {
        let _e1069 = shadow;
        let _e1071 = fc;
        fc = (_e1071 * (1f - _e1069));
    } else {
        let _e1073 = (*st_1);
        if (_e1073 == 2i) {
            let _e1075 = (*T_2);
            tt_3 = (_e1075 * 0.85f);
            let _e1077 = sd;
            let _e1080 = tt_3;
            let _e1087 = fc;
            fc = (_e1087 * (1f - (0.22f * exp((-(max(_e1077, 0f)) / max((_e1080 * 0.018f), 1f))))));
            let _e1089 = shadow;
            let _e1091 = fc;
            fc = (_e1091 * (1f - _e1089));
        } else {
            let _e1093 = (*st_1);
            if (_e1093 == 3i) {
                let _e1095 = (*T_2);
                tt_4 = (_e1095 * 1.7f);
                let _e1097 = p_12;
                let _e1099 = (*hp_1);
                qq = (abs(_e1097) - _e1099);
                let _e1102 = qq[0u];
                let _e1104 = qq[1u];
                if (_e1102 > _e1104) {
                    let _e1107 = p_12[0u];
                    local_9 = vec2<f32>(sign(_e1107), 0f);
                } else {
                    let _e1111 = p_12[1u];
                    local_9 = vec2<f32>(0f, sign(_e1111));
                }
                let _e1114 = local_9;
                nrm = _e1114;
                let _e1115 = nrm;
                shade = dot(_e1115, vec2<f32>(-0.7071f, 0.7071f));
                let _e1117 = tt_4;
                bw_1 = (_e1117 * 0.085f);
                let _e1119 = bw_1;
                let _e1120 = aa;
                let _e1122 = bw_1;
                let _e1123 = aa;
                param_273 = (_e1119 - _e1120);
                param_274 = (_e1122 + _e1123);
                let _e1125 = sd;
                param_275 = _e1125;
                let _e1126 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                let _e1128 = sd;
                ring = ((1f - _e1126) * step(0f, _e1128));
                let _e1131 = fc;
                let _e1132 = shade;
                let _e1136 = shade;
                lit = clamp(((_e1131 * (1f + (0.16f * _e1132))) + vec3((0.04f * _e1136))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1141 = fc;
                let _e1142 = lit;
                let _e1143 = ring;
                fc = mix(_e1141, _e1142, vec3(_e1143));
                let _e1146 = sd;
                let _e1149 = tt_4;
                let _e1156 = fc;
                fc = (_e1156 * (1f - (0.28f * exp((-(max(_e1146, 0f)) / max((_e1149 * 0.01f), 0.9f))))));
                let _e1158 = shadow;
                let _e1161 = fc;
                fc = (_e1161 * (1f - (_e1158 * 0.8f)));
            } else {
                let _e1163 = (*st_1);
                if (_e1163 == 4i) {
                    let _e1165 = mh;
                    let _e1169 = unnamed_1.B_P[86i];
                    let _e1171 = mh;
                    r4_ = ((0.018f * _e1165) + ((_e1169 * 0.3f) * _e1171));
                    let _e1174 = p_12;
                    param_276 = _e1174;
                    let _e1175 = (*hp_1);
                    param_277 = _e1175;
                    let _e1176 = r4_;
                    param_278 = _e1176;
                    let _e1177 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_276), (&param_277), (&param_278));
                    sd = _e1177;
                    let _e1178 = aa;
                    param_279 = -(_e1178);
                    let _e1180 = aa;
                    param_280 = _e1180;
                    let _e1181 = sd;
                    param_281 = _e1181;
                    let _e1182 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_279), (&param_280), (&param_281));
                    cov_1 = (1f - _e1182);
                    let _e1184 = p_12;
                    let _e1185 = (*T_2);
                    param_282 = (_e1184 + vec2<f32>(0f, (_e1185 * 0.1f)));
                    let _e1189 = (*hp_1);
                    param_283 = _e1189;
                    let _e1190 = r4_;
                    param_284 = _e1190;
                    let _e1191 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                    sdS = _e1191;
                    let _e1192 = sd;
                    let _e1195 = (*T_2);
                    let _e1202 = fc;
                    fc = (_e1202 * (1f - (0.2f * exp((-(max(_e1192, 0f)) / max((_e1195 * 0.02f), 1f))))));
                    let _e1206 = unnamed_1.B_P[87i];
                    let _e1208 = sdS;
                    let _e1211 = (*T_2);
                    let _e1218 = fc;
                    fc = (_e1218 * (1f - ((_e1206 * 0.6f) * exp((-(max(_e1208, 0f)) / max((_e1211 * 0.28f), 1f))))));
                } else {
                    let _e1220 = (*st_1);
                    if (_e1220 == 5i) {
                        let _e1222 = rr;
                        let _e1224 = p_12;
                        param_285 = _e1224;
                        let _e1225 = (*hp_1);
                        param_286 = _e1225;
                        param_287 = (_e1222 * 0.5f);
                        let _e1226 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                        sd = _e1226;
                        let _e1227 = aa;
                        param_288 = -(_e1227);
                        let _e1229 = aa;
                        param_289 = _e1229;
                        let _e1230 = sd;
                        param_290 = _e1230;
                        let _e1231 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_288), (&param_289), (&param_290));
                        cov_1 = (1f - _e1231);
                        let _e1233 = p_12;
                        let _e1234 = (*T_2);
                        let _e1236 = (*T_2);
                        param_291 = (_e1233 + vec2<f32>((_e1234 * 0.04f), (_e1236 * 0.1f)));
                        let _e1240 = (*hp_1);
                        param_292 = _e1240;
                        param_293 = 0f;
                        let _e1241 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_291), (&param_292), (&param_293));
                        sdW = _e1241;
                        let _e1244 = unnamed_1.B_P[87i];
                        let _e1247 = sdW;
                        let _e1250 = (*T_2);
                        sh2_ = ((max(_e1244, 0.35f) * 0.6f) * exp((-(max(_e1247, 0f)) / max((_e1250 * 0.3f), 1f))));
                        let _e1256 = col_1;
                        let _e1257 = sh2_;
                        fc = (_e1256 * (1f - _e1257));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_16 = 0i;
                        loop {
                            let _e1260 = i_16;
                            if (_e1260 < 2i) {
                                let _e1262 = i_16;
                                sx = select(1f, -1f, (_e1262 == 0i));
                                let _e1265 = i_16;
                                a_13 = select(-0.7854f, 0.7854f, (_e1265 == 0i));
                                let _e1268 = p_12;
                                let _e1269 = (*hp_1);
                                let _e1270 = sx;
                                let _e1274 = sx;
                                let _e1276 = (*T_2);
                                let _e1279 = (*T_2);
                                v_7 = ((_e1268 - (_e1269 * vec2<f32>(_e1270, 1f))) - vec2<f32>(((-(_e1274) * _e1276) * 0.1f), (-(_e1279) * 0.1f)));
                                let _e1284 = a_13;
                                let _e1287 = v_7[0u];
                                let _e1289 = a_13;
                                let _e1292 = v_7[1u];
                                let _e1295 = a_13;
                                let _e1299 = v_7[0u];
                                let _e1301 = a_13;
                                let _e1304 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1284) * _e1287) + (sin(_e1289) * _e1292)), ((-(sin(_e1295)) * _e1299) + (cos(_e1301) * _e1304)));
                                let _e1308 = (*T_2);
                                tw_2 = (_e1308 * 1.9f);
                                let _e1310 = (*T_2);
                                th = (_e1310 * 0.68f);
                                let _e1313 = q_7[1u];
                                let _e1314 = th;
                                zig = (abs((fract((_e1313 / (_e1314 * 0.16f))) - 0.5f)) * 2f);
                                let _e1321 = tw_2;
                                let _e1323 = zig;
                                let _e1324 = th;
                                ex = ((_e1321 * 0.5f) - ((_e1323 * _e1324) * 0.1f));
                                let _e1328 = aa;
                                let _e1331 = q_7[0u];
                                let _e1333 = ex;
                                let _e1336 = q_7[1u];
                                let _e1338 = th;
                                param_294 = -(_e1328);
                                let _e1342 = aa;
                                param_295 = _e1342;
                                param_296 = max((abs(_e1331) - _e1333), (abs(_e1336) - (_e1338 * 0.5f)));
                                let _e1343 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_294), (&param_295), (&param_296));
                                inT = (1f - _e1343);
                                let _e1345 = seed_3;
                                param_297 = _e1345;
                                param_298 = 1f;
                                let _e1346 = frHv_u0028_f1_u003b_f1_u003b((&param_297), (&param_298));
                                let _e1347 = i_16;
                                hh = fract((_e1346 + (f32(_e1347) * 0.37f)));
                                let _e1352 = hh;
                                param_299 = _e1352;
                                let _e1353 = fr_hue2rgb_u0028_f1_u003b((&param_299));
                                tc_2 = mix(_e1353, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1356 = q_7[0u];
                                let _e1357 = (*T_2);
                                let _e1361 = q_7[1u];
                                let _e1362 = (*T_2);
                                let _e1366 = seed_3;
                                param_300 = (vec2<f32>((_e1356 / (_e1357 * 0.03f)), (_e1361 / (_e1362 * 0.6f))) + vec2(_e1366));
                                let _e1369 = frN_u0028_vf2_u003b((&param_300));
                                let _e1372 = tc_2;
                                tc_2 = (_e1372 * (0.94f + (0.06f * _e1369)));
                                let _e1374 = th;
                                let _e1377 = q_7[1u];
                                param_301 = 0f;
                                param_302 = (_e1374 * 0.5f);
                                param_303 = abs(_e1377);
                                let _e1379 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_301), (&param_302), (&param_303));
                                let _e1382 = tc_2;
                                tc_2 = (_e1382 + vec3((0.05f * (1f - _e1379))));
                                let _e1385 = inT;
                                let _e1387 = tA;
                                param_304 = _e1387;
                                let _e1388 = tC;
                                param_305 = _e1388;
                                param_306 = (_e1385 * 0.8f);
                                let _e1389 = tc_2;
                                param_307 = _e1389;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_304), (&param_305), (&param_306), (&param_307));
                                let _e1390 = param_304;
                                tA = _e1390;
                                let _e1391 = param_305;
                                tC = _e1391;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1392 = i_16;
                                i_16 = (_e1392 + 1i);
                            }
                        }
                        let _e1394 = fc;
                        let _e1395 = tC;
                        let _e1396 = tA;
                        fc = mix(_e1394, _e1395, vec3(_e1396));
                        let _e1399 = tA;
                        innerA = _e1399;
                        let _e1400 = tC;
                        innerC = _e1400;
                    } else {
                        let _e1401 = (*st_1);
                        if (_e1401 == 6i) {
                            let _e1403 = seed_3;
                            param_308 = _e1403;
                            param_309 = 1f;
                            let _e1404 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                            v0_ = _e1404;
                            let _e1405 = seed_3;
                            param_310 = _e1405;
                            param_311 = 2f;
                            let _e1406 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                            v1_ = _e1406;
                            let _e1407 = seed_3;
                            param_312 = _e1407;
                            param_313 = 3f;
                            let _e1408 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                            v2_ = _e1408;
                            let _e1409 = seed_3;
                            param_314 = _e1409;
                            param_315 = 4f;
                            let _e1410 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                            v3_ = _e1410;
                            let _e1411 = seed_3;
                            param_316 = _e1411;
                            param_317 = 5f;
                            let _e1412 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                            v4_ = _e1412;
                            let _e1413 = (*T_2);
                            let _e1414 = v0_;
                            let _e1419 = unnamed_1.B_P[81i];
                            bk = ((_e1413 * mix(0.45f, 0.95f, _e1414)) * ((0.7f + ((0.6f * _e1419) * 0f)) + 0f));
                            let _e1425 = v3_;
                            let _e1428 = mh;
                            let _e1432 = unnamed_1.B_P[86i];
                            let _e1434 = mh;
                            rP = (((0.004f + (0.03f * _e1425)) * _e1428) + ((_e1432 * 0.3f) * _e1434));
                            let _e1437 = p_12;
                            let _e1438 = (*T_2);
                            let _e1442 = seed_3;
                            param_318 = ((_e1437 / vec2((_e1438 * 0.7f))) + vec2(_e1442));
                            let _e1445 = frFbm_u0028_vf2_u003b((&param_318));
                            let _e1447 = p_12;
                            let _e1448 = (*T_2);
                            let _e1452 = seed_3;
                            param_319 = ((_e1447 / vec2((_e1448 * 0.1f))) + vec2(_e1452));
                            let _e1455 = frN_u0028_vf2_u003b((&param_319));
                            nP = ((_e1445 * 0.65f) + (_e1455 * 0.35f));
                            let _e1458 = p_12;
                            param_320 = _e1458;
                            let _e1459 = (*hp_1);
                            param_321 = _e1459;
                            let _e1460 = rP;
                            param_322 = _e1460;
                            let _e1461 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_320), (&param_321), (&param_322));
                            let _e1462 = nP;
                            let _e1463 = (*T_2);
                            let _e1466 = rough;
                            sdP = (_e1461 + (((_e1462 * _e1463) * 0.05f) * (0.4f + (_e1466 * 1.5f))));
                            let _e1471 = aa;
                            param_323 = -(_e1471);
                            let _e1473 = aa;
                            param_324 = _e1473;
                            let _e1474 = sdP;
                            param_325 = _e1474;
                            let _e1475 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_323), (&param_324), (&param_325));
                            cov_1 = (1f - _e1475);
                            let _e1477 = p_12;
                            let _e1478 = (*T_2);
                            let _e1479 = v1_;
                            let _e1484 = seed_3;
                            param_326 = (((_e1477 / vec2((_e1478 * mix(1.2f, 3f, _e1479)))) + vec2((_e1484 * 1.1f))) + vec2(3f));
                            let _e1490 = frFbm_u0028_vf2_u003b((&param_326));
                            let _e1492 = bk;
                            let _e1494 = v2_;
                            let _e1497 = rough;
                            wv = ((((_e1490 - 0.5f) * _e1492) * mix(0.5f, 1.3f, _e1494)) * (0.5f + _e1497));
                            let _e1500 = bk;
                            let _e1501 = v4_;
                            let _e1504 = rP;
                            rO = ((_e1500 * mix(0.8f, 2.4f, _e1501)) + _e1504);
                            let _e1506 = (*hp_1);
                            let _e1507 = bk;
                            let _e1510 = p_12;
                            param_327 = _e1510;
                            param_328 = (_e1506 + vec2(_e1507));
                            let _e1511 = rO;
                            param_329 = _e1511;
                            let _e1512 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                            let _e1513 = wv;
                            let _e1515 = p_12;
                            let _e1516 = (*T_2);
                            let _e1520 = seed_3;
                            param_330 = (((_e1515 / vec2((_e1516 * 0.06f))) + vec2(_e1520)) + vec2(9f));
                            let _e1525 = frN_u0028_vf2_u003b((&param_330));
                            let _e1527 = (*T_2);
                            let _e1530 = rough;
                            sdB = ((_e1512 - _e1513) + ((((_e1525 - 0.5f) * _e1527) * 0.05f) * (0.3f + _e1530)));
                            let _e1534 = aa;
                            param_331 = -(_e1534);
                            let _e1536 = aa;
                            param_332 = _e1536;
                            let _e1537 = sdB;
                            param_333 = _e1537;
                            let _e1538 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                            blk = (1f - _e1538);
                            let _e1540 = (*T_2);
                            cell_4 = max((_e1540 * 0.07f), 1.5f);
                            let _e1543 = (*dO_1);
                            let _e1544 = cell_4;
                            cp = floor((_e1543 / vec2(_e1544)));
                            let _e1548 = cp;
                            let _e1549 = seed_3;
                            param_334 = (_e1548 + vec2((_e1549 * 0.37f)));
                            let _e1553 = fr_hash12_u0028_vf2_u003b((&param_334));
                            sp_2 = _e1553;
                            let _e1554 = sdB;
                            let _e1557 = (*T_2);
                            nearB = exp((-(max(_e1554, 0f)) / (_e1557 * 0.22f)));
                            let _e1561 = rough;
                            param_335 = (0.82f - (0.2f * _e1561));
                            param_336 = 0.97f;
                            let _e1564 = sp_2;
                            param_337 = _e1564;
                            let _e1565 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                            let _e1566 = nearB;
                            let _e1568 = sdB;
                            dotR = ((_e1565 * _e1566) * step(0f, _e1568));
                            let _e1571 = (*dO_1);
                            let _e1572 = cell_4;
                            cf = (fract((_e1571 / vec2(_e1572))) - vec2(0.5f));
                            let _e1578 = dotR;
                            let _e1579 = cf;
                            let _e1581 = cp;
                            param_338 = (_e1581 + vec2(7f));
                            let _e1584 = fr_hash12_u0028_vf2_u003b((&param_338));
                            param_339 = 0.25f;
                            param_340 = 0.5f;
                            param_341 = (length(_e1579) / (0.5f + (0.4f * _e1584)));
                            let _e1588 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_339), (&param_340), (&param_341));
                            spl = (_e1578 * (1f - _e1588));
                            let _e1591 = blk;
                            let _e1592 = spl;
                            blk = max(_e1591, _e1592);
                            let _e1594 = col_1;
                            paper = _e1594;
                            let _e1595 = paper;
                            let _e1596 = shadow;
                            let _e1600 = blk;
                            fc = mix((_e1595 * (1f - (_e1596 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1600));
                            let _e1603 = sdP;
                            let _e1607 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1603), 0f)) / max((_e1607 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1614 = (*st_1);
                            if (_e1614 == 7i) {
                                let _e1616 = seed_3;
                                param_342 = _e1616;
                                param_343 = 1f;
                                let _e1617 = frHv_u0028_f1_u003b_f1_u003b((&param_342), (&param_343));
                                v0_1 = _e1617;
                                let _e1618 = seed_3;
                                param_344 = _e1618;
                                param_345 = 2f;
                                let _e1619 = frHv_u0028_f1_u003b_f1_u003b((&param_344), (&param_345));
                                v1_1 = _e1619;
                                let _e1620 = seed_3;
                                param_346 = _e1620;
                                param_347 = 3f;
                                let _e1621 = frHv_u0028_f1_u003b_f1_u003b((&param_346), (&param_347));
                                v2_1 = _e1621;
                                let _e1622 = seed_3;
                                param_348 = _e1622;
                                param_349 = 4f;
                                let _e1623 = frHv_u0028_f1_u003b_f1_u003b((&param_348), (&param_349));
                                v3_1 = _e1623;
                                let _e1624 = seed_3;
                                param_350 = _e1624;
                                param_351 = 5f;
                                let _e1625 = frHv_u0028_f1_u003b_f1_u003b((&param_350), (&param_351));
                                v4_1 = _e1625;
                                let _e1626 = v2_1;
                                if (_e1626 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1628 = v2_1;
                                    if (_e1628 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1630 = v2_1;
                                        local_11 = select(3i, 2i, (_e1630 < 0.78f));
                                    }
                                    let _e1633 = local_11;
                                    local_10 = _e1633;
                                }
                                let _e1634 = local_10;
                                tm = _e1634;
                                let _e1635 = (*T_2);
                                let _e1636 = v0_1;
                                bk_1 = (_e1635 * mix(0.45f, 0.85f, _e1636));
                                let _e1639 = bk_1;
                                let _e1640 = tm;
                                if (_e1640 == 0i) {
                                    let _e1642 = (*T_2);
                                    let _e1644 = v1_1;
                                    local_12 = ((_e1642 * 0.15f) * _e1644);
                                } else {
                                    let _e1646 = (*T_2);
                                    let _e1647 = v1_1;
                                    local_12 = (_e1646 * mix(0.62f, 0.95f, _e1647));
                                }
                                let _e1650 = local_12;
                                bkB = (_e1639 + _e1650);
                                let _e1652 = v3_1;
                                let _e1655 = mh;
                                let _e1659 = unnamed_1.B_P[86i];
                                let _e1661 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1652)) * _e1655) + ((_e1659 * 0.3f) * _e1661));
                                let _e1664 = p_12;
                                param_352 = _e1664;
                                let _e1665 = (*hp_1);
                                param_353 = _e1665;
                                let _e1666 = rP_1;
                                param_354 = _e1666;
                                let _e1667 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                sdPh = _e1667;
                                let _e1668 = p_12;
                                let _e1669 = (*T_2);
                                let _e1673 = seed_3;
                                param_355 = ((_e1668 / vec2((_e1669 * 0.5f))) + vec2(_e1673));
                                let _e1676 = frFbm_u0028_vf2_u003b((&param_355));
                                let _e1678 = p_12;
                                let _e1679 = (*T_2);
                                let _e1683 = seed_3;
                                param_356 = ((_e1678 / vec2((_e1679 * 0.08f))) + vec2(_e1683));
                                let _e1686 = frN_u0028_vf2_u003b((&param_356));
                                nP_1 = ((_e1676 * 0.7f) + (_e1686 * 0.3f));
                                let _e1689 = sdPh;
                                let _e1690 = nP_1;
                                let _e1691 = (*T_2);
                                let _e1694 = rough;
                                sdP_1 = (_e1689 + (((_e1690 * _e1691) * 0.07f) * (0.3f + (_e1694 * 1.4f))));
                                let _e1699 = aa;
                                param_357 = -(_e1699);
                                let _e1701 = aa;
                                param_358 = _e1701;
                                let _e1702 = sdP_1;
                                param_359 = _e1702;
                                let _e1703 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_357), (&param_358), (&param_359));
                                cov_1 = (1f - _e1703);
                                let _e1705 = (*hp_1);
                                let _e1706 = bk_1;
                                let _e1707 = bk_1;
                                let _e1708 = bkB;
                                hpB = (_e1705 + vec2<f32>(_e1706, ((_e1707 + _e1708) * 0.5f)));
                                let _e1713 = bk_1;
                                let _e1714 = bkB;
                                cB = vec2<f32>(0f, ((_e1713 - _e1714) * 0.5f));
                                let _e1718 = p_12;
                                let _e1719 = cB;
                                let _e1721 = bk_1;
                                let _e1722 = v3_1;
                                param_360 = (_e1718 - _e1719);
                                let _e1725 = hpB;
                                param_361 = _e1725;
                                param_362 = (_e1721 * mix(0.5f, 1.8f, _e1722));
                                let _e1726 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                sdB_1 = _e1726;
                                let _e1727 = p_12;
                                let _e1728 = (*T_2);
                                let _e1732 = seed_3;
                                param_363 = (((_e1727 / vec2((_e1728 * 0.9f))) + vec2((_e1732 * 1.3f))) + vec2(5f));
                                let _e1738 = frFbm_u0028_vf2_u003b((&param_363));
                                let _e1740 = (*T_2);
                                let _e1743 = rough;
                                let _e1746 = p_12;
                                let _e1747 = (*T_2);
                                let _e1751 = seed_3;
                                param_364 = (((_e1746 / vec2((_e1747 * 0.12f))) + vec2(_e1751)) + vec2(11f));
                                let _e1756 = frN_u0028_vf2_u003b((&param_364));
                                let _e1758 = (*T_2);
                                let _e1762 = sdB_1;
                                sdB_1 = (_e1762 + (((((_e1738 - 0.5f) * _e1740) * 0.22f) * (0.3f + _e1743)) + (((_e1756 - 0.5f) * _e1758) * 0.05f)));
                                let _e1764 = aa;
                                param_365 = -(_e1764);
                                let _e1766 = aa;
                                param_366 = _e1766;
                                let _e1767 = sdB_1;
                                param_367 = _e1767;
                                let _e1768 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_365), (&param_366), (&param_367));
                                blk_1 = (1f - _e1768);
                                let _e1770 = v4_1;
                                let _e1772 = p_12;
                                let _e1773 = (*T_2);
                                let _e1777 = seed_3;
                                param_368 = ((_e1772 / vec2((_e1773 * 0.3f))) + vec2((_e1777 * 2f)));
                                let _e1781 = frN_u0028_vf2_u003b((&param_368));
                                param_369 = mix(0.95f, 0.72f, _e1770);
                                param_370 = 0.94f;
                                param_371 = _e1781;
                                let _e1782 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_369), (&param_370), (&param_371));
                                let _e1783 = (*T_2);
                                param_372 = (-(_e1783) * 0.25f);
                                param_373 = 0f;
                                let _e1786 = sdB_1;
                                param_374 = _e1786;
                                let _e1787 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                nib = (_e1782 * _e1787);
                                let _e1789 = nib;
                                let _e1791 = blk_1;
                                blk_1 = (_e1791 * (1f - _e1789));
                                let _e1793 = col_1;
                                let _e1794 = shadow;
                                let _e1798 = blk_1;
                                fc = mix((_e1793 * (1f - (_e1794 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1798));
                                let _e1801 = seed_3;
                                param_375 = _e1801;
                                param_376 = 6f;
                                let _e1802 = frHv_u0028_f1_u003b_f1_u003b((&param_375), (&param_376));
                                mir = (_e1802 > 0.5f);
                                let _e1804 = mir;
                                if _e1804 {
                                    let _e1806 = (*hp_1)[0u];
                                    let _e1809 = p_12[0u];
                                    local_13 = ((_e1806 * 0.94f) - _e1809);
                                } else {
                                    let _e1812 = p_12[0u];
                                    let _e1814 = (*hp_1)[0u];
                                    local_13 = (_e1812 + (_e1814 * 0.94f));
                                }
                                let _e1817 = local_13;
                                run = _e1817;
                                txt = 0f;
                                let _e1818 = tm;
                                if (_e1818 == 3i) {
                                    let _e1820 = bkB;
                                    h_6 = (_e1820 * 0.16f);
                                    let _e1822 = run;
                                    let _e1824 = p_12[1u];
                                    let _e1826 = (*hp_1)[1u];
                                    let _e1827 = bkB;
                                    param_377 = 0i;
                                    param_378 = vec2<f32>(_e1822, (_e1824 + (_e1826 + (_e1827 * 0.36f))));
                                    let _e1832 = h_6;
                                    param_379 = _e1832;
                                    let _e1833 = (*txtW);
                                    param_380 = _e1833;
                                    let _e1834 = (*zoom_2);
                                    param_381 = _e1834;
                                    let _e1835 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t0_ = _e1835;
                                    let _e1836 = run;
                                    let _e1838 = p_12[1u];
                                    let _e1840 = (*hp_1)[1u];
                                    let _e1841 = bkB;
                                    param_382 = 2i;
                                    param_383 = vec2<f32>(_e1836, (_e1838 + (_e1840 + (_e1841 * 0.7f))));
                                    let _e1846 = h_6;
                                    param_384 = _e1846;
                                    let _e1847 = (*txtW);
                                    param_385 = _e1847;
                                    let _e1848 = (*zoom_2);
                                    param_386 = _e1848;
                                    let _e1849 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                    t2_1 = _e1849;
                                    let _e1850 = t0_;
                                    let _e1851 = t2_1;
                                    txt = max(_e1850, _e1851);
                                } else {
                                    let _e1853 = tm;
                                    if (_e1853 == 1i) {
                                        let _e1855 = run;
                                        let _e1857 = p_12[1u];
                                        let _e1859 = (*hp_1)[1u];
                                        let _e1860 = bkB;
                                        let _e1865 = bkB;
                                        param_387 = 0i;
                                        param_388 = vec2<f32>(_e1855, (_e1857 + (_e1859 + (_e1860 * 0.62f))));
                                        param_389 = (_e1865 * 0.24f);
                                        let _e1867 = (*txtW);
                                        param_390 = _e1867;
                                        let _e1868 = (*zoom_2);
                                        param_391 = _e1868;
                                        let _e1869 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                        txt = _e1869;
                                    } else {
                                        let _e1870 = tm;
                                        if (_e1870 == 2i) {
                                            let _e1872 = run;
                                            let _e1874 = p_12[1u];
                                            let _e1876 = (*hp_1)[1u];
                                            let _e1877 = bkB;
                                            let _e1882 = bkB;
                                            param_392 = 2i;
                                            param_393 = vec2<f32>(_e1872, (_e1874 + (_e1876 + (_e1877 * 0.62f))));
                                            param_394 = (_e1882 * 0.24f);
                                            let _e1884 = (*txtW);
                                            param_395 = _e1884;
                                            let _e1885 = (*zoom_2);
                                            param_396 = _e1885;
                                            let _e1886 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_392), (&param_393), (&param_394), (&param_395), (&param_396));
                                            txt = _e1886;
                                        }
                                    }
                                }
                                let _e1887 = fc;
                                let _e1888 = (*txtC);
                                let _e1889 = txt;
                                let _e1890 = blk_1;
                                let _e1893 = p_12[0u];
                                let _e1896 = (*hp_1)[0u];
                                fc = mix(_e1887, _e1888, vec3((((_e1889 * _e1890) * step(abs(_e1893), (_e1896 * 0.97f))) * 0.9f)));
                                let _e1903 = sdP_1;
                                let _e1907 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1903), 0f)) / max((_e1907 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1913 = (*st_1);
                                if (_e1913 == 8i) {
                                    let _e1915 = seed_3;
                                    param_397 = _e1915;
                                    param_398 = 1f;
                                    let _e1916 = frHv_u0028_f1_u003b_f1_u003b((&param_397), (&param_398));
                                    r0_ = _e1916;
                                    let _e1917 = seed_3;
                                    param_399 = _e1917;
                                    param_400 = 2f;
                                    let _e1918 = frHv_u0028_f1_u003b_f1_u003b((&param_399), (&param_400));
                                    r1_ = _e1918;
                                    let _e1919 = seed_3;
                                    param_401 = _e1919;
                                    param_402 = 3f;
                                    let _e1920 = frHv_u0028_f1_u003b_f1_u003b((&param_401), (&param_402));
                                    r2_ = _e1920;
                                    let _e1921 = seed_3;
                                    param_403 = _e1921;
                                    param_404 = 4f;
                                    let _e1922 = frHv_u0028_f1_u003b_f1_u003b((&param_403), (&param_404));
                                    r3_ = _e1922;
                                    let _e1923 = seed_3;
                                    param_405 = _e1923;
                                    param_406 = 5f;
                                    let _e1924 = frHv_u0028_f1_u003b_f1_u003b((&param_405), (&param_406));
                                    r4_1 = _e1924;
                                    let _e1925 = seed_3;
                                    param_407 = _e1925;
                                    param_408 = 6f;
                                    let _e1926 = frHv_u0028_f1_u003b_f1_u003b((&param_407), (&param_408));
                                    r5_ = _e1926;
                                    let _e1927 = r0_;
                                    if (_e1927 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1929 = r0_;
                                        local_14 = select(2i, 1i, (_e1929 < 0.8f));
                                    }
                                    let _e1932 = local_14;
                                    sideMode = _e1932;
                                    let _e1933 = r1_;
                                    ci = i32(floor((_e1933 * 4f)));
                                    let _e1937 = ci;
                                    if (_e1937 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1939 = ci;
                                        if (_e1939 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1941 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1941 == 2i)));
                                        }
                                        let _e1945 = local_16;
                                        local_15 = _e1945;
                                    }
                                    let _e1946 = local_15;
                                    gc_1 = _e1946;
                                    let _e1947 = ci;
                                    if (_e1947 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1949 = ci;
                                        if (_e1949 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1951 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1951 == 2i)));
                                        }
                                        let _e1955 = local_18;
                                        local_17 = _e1955;
                                    }
                                    let _e1956 = local_17;
                                    lc = _e1956;
                                    let _e1957 = (*T_2);
                                    let _e1958 = r2_;
                                    bk_2 = (_e1957 * mix(0.3f, 0.75f, _e1958));
                                    let _e1961 = r3_;
                                    let _e1964 = mh;
                                    let _e1968 = unnamed_1.B_P[86i];
                                    let _e1970 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1961)) * _e1964) + ((_e1968 * 0.3f) * _e1970));
                                    let _e1973 = p_12;
                                    param_409 = _e1973;
                                    let _e1974 = (*hp_1);
                                    param_410 = _e1974;
                                    let _e1975 = rP_2;
                                    param_411 = _e1975;
                                    let _e1976 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_409), (&param_410), (&param_411));
                                    let _e1977 = p_12;
                                    let _e1978 = (*T_2);
                                    let _e1982 = seed_3;
                                    param_412 = ((_e1977 / vec2((_e1978 * 0.5f))) + vec2(_e1982));
                                    let _e1985 = frFbm_u0028_vf2_u003b((&param_412));
                                    let _e1986 = (*T_2);
                                    let _e1989 = rough;
                                    sdP_2 = (_e1976 + (((_e1985 * _e1986) * 0.03f) * (0.3f + _e1989)));
                                    let _e1993 = aa;
                                    param_413 = -(_e1993);
                                    let _e1995 = aa;
                                    param_414 = _e1995;
                                    let _e1996 = sdP_2;
                                    param_415 = _e1996;
                                    let _e1997 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_413), (&param_414), (&param_415));
                                    cov_1 = (1f - _e1997);
                                    let _e1999 = (*hp_1);
                                    let _e2000 = bk_2;
                                    let _e2003 = rP_2;
                                    let _e2004 = bk_2;
                                    let _e2006 = p_12;
                                    param_416 = _e2006;
                                    param_417 = (_e1999 + vec2(_e2000));
                                    param_418 = (_e2003 + _e2004);
                                    let _e2007 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_416), (&param_417), (&param_418));
                                    let _e2008 = p_12;
                                    let _e2009 = (*T_2);
                                    let _e2013 = seed_3;
                                    param_419 = ((_e2008 / vec2((_e2009 * 0.8f))) + vec2((_e2013 * 1.3f)));
                                    let _e2017 = frFbm_u0028_vf2_u003b((&param_419));
                                    let _e2019 = (*T_2);
                                    let _e2022 = rough;
                                    sdB_2 = (_e2007 + ((((_e2017 - 0.5f) * _e2019) * 0.18f) * (0.3f + _e2022)));
                                    let _e2026 = aa;
                                    param_420 = -(_e2026);
                                    let _e2028 = aa;
                                    param_421 = _e2028;
                                    let _e2029 = sdB_2;
                                    param_422 = _e2029;
                                    let _e2030 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_420), (&param_421), (&param_422));
                                    blk_2 = (1f - _e2030);
                                    let _e2032 = col_1;
                                    let _e2033 = shadow;
                                    let _e2037 = blk_2;
                                    fc = mix((_e2032 * (1f - (_e2033 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e2037));
                                    let _e2041 = (*hp_1)[1u];
                                    let _e2042 = r4_1;
                                    per_1 = (_e2041 * mix(0.3f, 0.6f, _e2042));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_17 = 0i;
                                    loop {
                                        let _e2045 = i_17;
                                        if (_e2045 < 2i) {
                                            let _e2047 = sideMode;
                                            let _e2048 = (_e2047 == 1i);
                                            phi_2545_ = _e2048;
                                            if !(_e2048) {
                                                let _e2050 = sideMode;
                                                let _e2052 = i_17;
                                                phi_2545_ = ((_e2050 == 0i) && (_e2052 == 0i));
                                            }
                                            let _e2056 = phi_2545_;
                                            phi_2554_ = _e2056;
                                            if !(_e2056) {
                                                let _e2058 = sideMode;
                                                let _e2060 = i_17;
                                                phi_2554_ = ((_e2058 == 2i) && (_e2060 == 1i));
                                            }
                                            let _e2064 = phi_2554_;
                                            on = _e2064;
                                            let _e2065 = on;
                                            if !(_e2065) {
                                                continue;
                                            }
                                            let _e2067 = i_17;
                                            fi_2 = f32(_e2067);
                                            let _e2069 = i_17;
                                            if (_e2069 == 0i) {
                                                let _e2072 = p_12[0u];
                                                let _e2074 = (*hp_1)[0u];
                                                local_19 = -((_e2072 + _e2074));
                                            } else {
                                                let _e2078 = p_12[0u];
                                                let _e2080 = (*hp_1)[0u];
                                                local_19 = (_e2078 - _e2080);
                                            }
                                            let _e2082 = local_19;
                                            xo = _e2082;
                                            let _e2084 = p_12[1u];
                                            let _e2086 = (*hp_1)[1u];
                                            let _e2088 = per_1;
                                            let _e2090 = seed_3;
                                            let _e2091 = fi_2;
                                            param_423 = vec2<f32>(_e2090, (1f + (_e2091 * 5f)));
                                            let _e2095 = frN_u0028_vf2_u003b((&param_423));
                                            let _e2098 = fi_2;
                                            ph = fract(((((_e2084 + _e2086) / _e2088) + (0.3f * _e2095)) + (_e2098 * 0.37f)));
                                            param_424 = 0.08f;
                                            param_425 = 0.2f;
                                            let _e2102 = ph;
                                            param_426 = _e2102;
                                            let _e2103 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_424), (&param_425), (&param_426));
                                            param_427 = 0.55f;
                                            param_428 = 0.7f;
                                            let _e2104 = ph;
                                            param_429 = _e2104;
                                            let _e2105 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_427), (&param_428), (&param_429));
                                            pat = (_e2103 * (1f - _e2105));
                                            let _e2108 = p_12;
                                            let _e2109 = (*T_2);
                                            let _e2114 = seed_3;
                                            let _e2117 = fi_2;
                                            param_430 = (((_e2108 / vec2(max((_e2109 * 0.15f), 1f))) + vec2(_e2114)) + vec2((_e2117 * 3f)));
                                            let _e2121 = frN_u0028_vf2_u003b((&param_430));
                                            nn = (0.65f + (0.35f * _e2121));
                                            let _e2124 = xo;
                                            let _e2125 = bk_2;
                                            let _e2130 = bk_2;
                                            let _e2135 = pat;
                                            let _e2137 = nn;
                                            g_1 = ((exp((-(abs((_e2124 + (_e2125 * 0.15f)))) / ((_e2130 * 0.9f) + 1f))) * _e2135) * _e2137);
                                            let _e2139 = gOutT;
                                            let _e2140 = g_1;
                                            let _e2141 = aa;
                                            param_431 = -(_e2141);
                                            let _e2143 = aa;
                                            param_432 = _e2143;
                                            let _e2144 = xo;
                                            param_433 = _e2144;
                                            let _e2145 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_431), (&param_432), (&param_433));
                                            gOutT = max(_e2139, (_e2140 * _e2145));
                                            let _e2148 = gInT;
                                            let _e2149 = g_1;
                                            let _e2150 = aa;
                                            param_434 = -(_e2150);
                                            let _e2152 = aa;
                                            param_435 = _e2152;
                                            let _e2153 = xo;
                                            param_436 = _e2153;
                                            let _e2154 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_434), (&param_435), (&param_436));
                                            gInT = max(_e2148, ((_e2149 * (1f - _e2154)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2159 = i_17;
                                            i_17 = (_e2159 + 1i);
                                        }
                                    }
                                    let _e2161 = fc;
                                    let _e2162 = gc_1;
                                    let _e2163 = gOutT;
                                    let _e2166 = blk_2;
                                    fc = mix(_e2161, _e2162, vec3((clamp((_e2163 * 0.95f), 0f, 1f) * _e2166)));
                                    let _e2170 = sdP_2;
                                    let _e2174 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2170), 0f)) / max((_e2174 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2180 = A_2;
                                    param_437 = _e2180;
                                    let _e2181 = C_1;
                                    param_438 = _e2181;
                                    let _e2182 = a1_;
                                    param_439 = _e2182;
                                    param_440 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_437), (&param_438), (&param_439), (&param_440));
                                    let _e2183 = param_437;
                                    A_2 = _e2183;
                                    let _e2184 = param_438;
                                    C_1 = _e2184;
                                    let _e2185 = A_2;
                                    param_441 = _e2185;
                                    let _e2186 = C_1;
                                    param_442 = _e2186;
                                    let _e2187 = gInT;
                                    param_443 = _e2187;
                                    let _e2188 = gc_1;
                                    param_444 = _e2188;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_441), (&param_442), (&param_443), (&param_444));
                                    let _e2189 = param_441;
                                    A_2 = _e2189;
                                    let _e2190 = param_442;
                                    C_1 = _e2190;
                                    let _e2191 = r5_;
                                    if (_e2191 > 0.45f) {
                                        let _e2193 = r5_;
                                        cx = select(-1f, 1f, (_e2193 > 0.72f));
                                        let _e2196 = r5_;
                                        let _e2198 = r5_;
                                        cy = select(-1f, 1f, ((_e2196 > 0.58f) && (_e2198 < 0.86f)));
                                        let _e2202 = cx;
                                        let _e2203 = cy;
                                        let _e2205 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2202, _e2203) * _e2205);
                                        let _e2207 = p_12;
                                        let _e2208 = cc_1;
                                        let _e2211 = mh;
                                        dl_2 = max((length((_e2207 - _e2208)) / (_e2211 * 0.5f)), 0.000001f);
                                        let _e2215 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2215, 1.6f))));
                                        let _e2220 = A_2;
                                        param_445 = _e2220;
                                        let _e2221 = C_1;
                                        param_446 = _e2221;
                                        let _e2222 = lk;
                                        param_447 = _e2222;
                                        let _e2223 = lc;
                                        param_448 = _e2223;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_445), (&param_446), (&param_447), (&param_448));
                                        let _e2224 = param_445;
                                        A_2 = _e2224;
                                        let _e2225 = param_446;
                                        C_1 = _e2225;
                                    }
                                    let _e2226 = A_2;
                                    innerA = _e2226;
                                    let _e2227 = C_1;
                                    innerC = _e2227;
                                } else {
                                    let _e2228 = (*st_1);
                                    if (_e2228 == 9i) {
                                        let _e2231 = (*outSize_4)[1u];
                                        let _e2233 = (*outSize_4)[0u];
                                        pt = (_e2231 > _e2233);
                                        let _e2235 = pt;
                                        if _e2235 {
                                            let _e2236 = p_12;
                                            local_20 = _e2236.yx;
                                        } else {
                                            let _e2238 = p_12;
                                            local_20 = _e2238;
                                        }
                                        let _e2239 = local_20;
                                        pq = _e2239;
                                        let _e2240 = pt;
                                        if _e2240 {
                                            let _e2241 = (*hp_1);
                                            local_21 = _e2241.yx;
                                        } else {
                                            let _e2243 = (*hp_1);
                                            local_21 = _e2243;
                                        }
                                        let _e2244 = local_21;
                                        hq = _e2244;
                                        let _e2245 = pt;
                                        if _e2245 {
                                            let _e2246 = (*cv_1);
                                            local_22 = _e2246.yx;
                                        } else {
                                            let _e2248 = (*cv_1);
                                            local_22 = _e2248;
                                        }
                                        let _e2249 = local_22;
                                        Cq = (_e2249 * 0.5f);
                                        let _e2251 = seed_3;
                                        param_449 = _e2251;
                                        param_450 = 1f;
                                        let _e2252 = frHv_u0028_f1_u003b_f1_u003b((&param_449), (&param_450));
                                        s0_1 = _e2252;
                                        let _e2253 = seed_3;
                                        param_451 = _e2253;
                                        param_452 = 2f;
                                        let _e2254 = frHv_u0028_f1_u003b_f1_u003b((&param_451), (&param_452));
                                        s1_ = _e2254;
                                        let _e2255 = seed_3;
                                        param_453 = _e2255;
                                        param_454 = 3f;
                                        let _e2256 = frHv_u0028_f1_u003b_f1_u003b((&param_453), (&param_454));
                                        s2_ = _e2256;
                                        let _e2257 = seed_3;
                                        param_455 = _e2257;
                                        param_456 = 4f;
                                        let _e2258 = frHv_u0028_f1_u003b_f1_u003b((&param_455), (&param_456));
                                        s3_ = _e2258;
                                        let _e2259 = seed_3;
                                        param_457 = _e2259;
                                        param_458 = 5f;
                                        let _e2260 = frHv_u0028_f1_u003b_f1_u003b((&param_457), (&param_458));
                                        s4_ = _e2260;
                                        let _e2261 = s0_1;
                                        let _e2264 = mh;
                                        let _e2268 = unnamed_1.B_P[86i];
                                        let _e2270 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2261)) * _e2264) + ((_e2268 * 0.3f) * _e2270));
                                        let _e2273 = p_12;
                                        param_459 = _e2273;
                                        let _e2274 = (*hp_1);
                                        param_460 = _e2274;
                                        let _e2275 = rP_3;
                                        param_461 = _e2275;
                                        let _e2276 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_459), (&param_460), (&param_461));
                                        sd = _e2276;
                                        let _e2277 = aa;
                                        param_462 = -(_e2277);
                                        let _e2279 = aa;
                                        param_463 = _e2279;
                                        let _e2280 = sd;
                                        param_464 = _e2280;
                                        let _e2281 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_462), (&param_463), (&param_464));
                                        cov_1 = (1f - _e2281);
                                        let _e2284 = Cq[1u];
                                        let _e2286 = hq[1u];
                                        let _e2288 = (*T_2);
                                        band_1 = min((_e2284 - _e2286), (_e2288 * 1.9f));
                                        let _e2291 = col_1;
                                        fc = _e2291;
                                        let _e2292 = band_1;
                                        let _e2293 = s1_;
                                        pitch = (_e2292 * mix(1f, 1.28f, _e2293));
                                        let _e2297 = pq[0u];
                                        let _e2298 = pitch;
                                        k_10 = floor(((_e2297 / _e2298) + 0.5f));
                                        let _e2303 = pq[0u];
                                        let _e2304 = k_10;
                                        let _e2305 = pitch;
                                        lx = (_e2303 - (_e2304 * _e2305));
                                        let _e2309 = pq[1u];
                                        let _e2312 = hq[1u];
                                        let _e2313 = band_1;
                                        ly = (abs(_e2309) - (_e2312 + (_e2313 * 0.42f)));
                                        let _e2317 = pitch;
                                        let _e2318 = s2_;
                                        let _e2321 = band_1;
                                        let _e2322 = s2_;
                                        holeHp = vec2<f32>((_e2317 * mix(0.24f, 0.34f, _e2318)), (_e2321 * mix(0.17f, 0.22f, _e2322)));
                                        let _e2326 = lx;
                                        let _e2327 = ly;
                                        let _e2329 = band_1;
                                        let _e2330 = s3_;
                                        param_465 = vec2<f32>(_e2326, _e2327);
                                        let _e2333 = holeHp;
                                        param_466 = _e2333;
                                        param_467 = (_e2329 * mix(0.03f, 0.12f, _e2330));
                                        let _e2334 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_465), (&param_466), (&param_467));
                                        hole = _e2334;
                                        let _e2336 = hq[1u];
                                        let _e2338 = pq[1u];
                                        inBandZ = step(_e2336, abs(_e2338));
                                        let _e2341 = fc;
                                        let _e2342 = aa;
                                        param_468 = -(_e2342);
                                        let _e2344 = aa;
                                        param_469 = _e2344;
                                        let _e2345 = hole;
                                        param_470 = _e2345;
                                        let _e2346 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_468), (&param_469), (&param_470));
                                        let _e2348 = inBandZ;
                                        fc = mix(_e2341, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2346) * _e2348)));
                                        let _e2352 = s4_;
                                        mir_1 = (_e2352 > 0.5f);
                                        let _e2354 = seed_3;
                                        param_471 = _e2354;
                                        param_472 = 6f;
                                        let _e2355 = frHv_u0028_f1_u003b_f1_u003b((&param_471), (&param_472));
                                        sw_1 = (_e2355 > 0.5f);
                                        let _e2357 = band_1;
                                        h_7 = (_e2357 * 0.15f);
                                        let _e2360 = hq[1u];
                                        let _e2361 = band_1;
                                        yl = (_e2360 + (_e2361 * 0.8f));
                                        let _e2364 = mir_1;
                                        if _e2364 {
                                            let _e2366 = hq[0u];
                                            let _e2369 = pq[0u];
                                            local_23 = ((_e2366 * 0.9f) - _e2369);
                                        } else {
                                            let _e2372 = pq[0u];
                                            let _e2374 = hq[0u];
                                            local_23 = (_e2372 + (_e2374 * 0.9f));
                                        }
                                        let _e2377 = local_23;
                                        run_1 = _e2377;
                                        let _e2378 = sw_1;
                                        let _e2380 = run_1;
                                        let _e2382 = pq[1u];
                                        let _e2384 = yl;
                                        param_473 = select(0i, 1i, _e2378);
                                        param_474 = vec2<f32>(_e2380, (abs(_e2382) - _e2384));
                                        let _e2387 = h_7;
                                        param_475 = _e2387;
                                        let _e2388 = (*txtW);
                                        param_476 = _e2388;
                                        let _e2389 = (*zoom_2);
                                        param_477 = _e2389;
                                        let _e2390 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        top = _e2390;
                                        let _e2391 = sw_1;
                                        let _e2393 = run_1;
                                        let _e2395 = pq[1u];
                                        let _e2397 = yl;
                                        param_478 = select(1i, 0i, _e2391);
                                        param_479 = vec2<f32>(_e2393, (abs(_e2395) - _e2397));
                                        let _e2400 = h_7;
                                        param_480 = _e2400;
                                        let _e2401 = (*txtW);
                                        param_481 = _e2401;
                                        let _e2402 = (*zoom_2);
                                        param_482 = _e2402;
                                        let _e2403 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482));
                                        bot = _e2403;
                                        let _e2405 = pq[1u];
                                        let _e2407 = top;
                                        let _e2408 = bot;
                                        txt_1 = select(_e2408, _e2407, (_e2405 > 0f));
                                        let _e2410 = fc;
                                        let _e2411 = (*txtC);
                                        let _e2412 = txt_1;
                                        let _e2413 = inBandZ;
                                        let _e2416 = pq[0u];
                                        let _e2419 = hq[0u];
                                        fc = mix(_e2410, _e2411, vec3((((_e2412 * _e2413) * step(abs(_e2416), (_e2419 * 0.96f))) * 0.92f)));
                                        let _e2426 = sd;
                                        let _e2430 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2426), 0f)) / max((_e2430 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2436 = shadow;
                                        let _e2438 = fc;
                                        fc = (_e2438 * (1f - _e2436));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2440 = cov_1;
    aOut = (1f - _e2440);
    let _e2442 = cov_1;
    let _e2443 = innerA;
    aIn = (_e2442 * _e2443);
    let _e2445 = aOut;
    let _e2446 = aIn;
    a_14 = (_e2445 + _e2446);
    let _e2448 = a_14;
    if (_e2448 > 0.0001f) {
        let _e2450 = fc;
        let _e2451 = aOut;
        let _e2453 = innerC;
        let _e2454 = aIn;
        let _e2457 = a_14;
        local_24 = (((_e2450 * _e2451) + (_e2453 * _e2454)) / vec3(_e2457));
    } else {
        let _e2460 = fc;
        local_24 = _e2460;
    }
    let _e2461 = local_24;
    rgb_2 = _e2461;
    let _e2462 = rgb_2;
    let _e2463 = a_14;
    return vec4<f32>(_e2462.x, _e2462.y, _e2462.z, _e2463);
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

    let _e608 = (*dO_2);
    param_483 = _e608;
    let _e610 = (*g_2).cen;
    param_484 = _e610;
    let _e612 = (*g_2).hp;
    param_485 = _e612;
    let _e614 = (*g_2).T;
    param_486 = _e614;
    let _e616 = (*g_2).st;
    param_487 = _e616;
    let _e617 = (*outSize_5);
    param_488 = _e617;
    let _e619 = (*g_2).cv;
    param_489 = _e619;
    let _e620 = (*zoom_3);
    param_490 = _e620;
    let _e621 = (*txtW_1);
    param_491 = _e621;
    let _e622 = (*txtC_1);
    param_492 = _e622;
    let _e623 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492));
    return _e623;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e596 = (*st_2);
    if (_e596 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e598 = (*st_2);
        if (_e598 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e600 = (*st_2);
            if (_e600 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e602 = (*st_2);
                if (_e602 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e604 = (*st_2);
                    if (_e604 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e606 = (*st_2);
                        if (_e606 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e608 = (*st_2);
                            if (_e608 == 9i) {
                                let _e610 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e610));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e613 = m_6;
    let _e614 = (*T_3);
    return (_e613 * _e614);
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
    var phi_602_: bool;
    var phi_672_: bool;

    let _e604 = (*enabled);
    phi_602_ = _e604;
    if _e604 {
        let _e607 = unnamed_1.B_P[80i];
        phi_602_ = (_e607 > 0.5f);
    }
    let _e610 = phi_602_;
    g_3.on = _e610;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e617 = (*outSize_6);
    g_3.cv = _e617;
    let _e620 = g_3.on;
    if !(_e620) {
        let _e622 = g_3;
        return _e622;
    }
    let _e625 = unnamed_1.B_P[82i];
    eq = (_e625 > 0.5f);
    let _e629 = unnamed_1.B_P[80i];
    g_3.st = i32((_e629 + 0.5f));
    let _e634 = (*outSize_6)[0u];
    let _e636 = (*outSize_6)[1u];
    let _e640 = unnamed_1.B_P[81i];
    g_3.T = (min(_e634, _e636) * (0.012f + (0.2f * _e640)));
    let _e646 = (*outSize_6)[1u];
    let _e648 = (*outSize_6)[0u];
    let _e651 = g_3.st;
    param_493 = _e651;
    let _e653 = g_3.T;
    param_494 = _e653;
    param_495 = (_e646 > _e648);
    let _e654 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_493), (&param_494), (&param_495));
    mg = _e654;
    let _e655 = eq;
    if _e655 {
        let _e656 = (*canvasSize);
        g_3.cv = _e656;
        let _e659 = (*canvasSize)[0u];
        let _e660 = (_e659 < 0.5f);
        phi_672_ = _e660;
        if !(_e660) {
            let _e663 = (*canvasSize)[1u];
            phi_672_ = (_e663 < 0.5f);
        }
        let _e666 = phi_672_;
        if _e666 {
            let _e668 = (*outSize_6)[0u];
            let _e670 = mg[0u];
            let _e674 = (*outSize_6)[1u];
            let _e676 = mg[1u];
            let _e679 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e668 + (2f * _e670)), ((_e674 + _e676) + _e679)) + vec2(0.5f)));
        }
    }
    let _e687 = (*outSize_6)[0u];
    let _e689 = mg[0u];
    let _e693 = (*outSize_6)[0u];
    scx = ((_e687 - (2f * _e689)) / _e693);
    let _e696 = (*outSize_6)[1u];
    let _e698 = mg[1u];
    let _e701 = mg[2u];
    let _e704 = (*outSize_6)[1u];
    scy = (((_e696 - _e698) - _e701) / _e704);
    let _e706 = eq;
    if _e706 {
        local_25 = 1f;
    } else {
        let _e707 = scx;
        let _e708 = scy;
        local_25 = max(min(_e707, _e708), 0.05f);
    }
    let _e711 = local_25;
    g_3.sc = _e711;
    let _e714 = mg[2u];
    let _e716 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e714 - _e716) * 0.5f));
    let _e721 = (*outSize_6);
    let _e724 = g_3.sc;
    g_3.hp = ((_e721 * 0.5f) * _e724);
    let _e727 = g_3;
    return _e727;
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
    var fuv_4: vec2<f32>;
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
    var fo: vec3<f32>;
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
    var o_1: vec2<f32>;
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
    var c_20: vec3<f32>;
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
    var d_2: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_30: f32;
    var w_4: f32;
    var q_8: vec3<f32>;
    var lc_1: vec3<f32>;
    var o_2: vec3<f32>;
    var yo: f32;
    var cc_2: vec3<f32>;
    var co: vec3<f32>;
    var n_2: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var lin: vec3<f32>;
    var param_547: vec3<f32>;
    var mk: vec4<f32>;
    var vv_1: vec3<f32>;
    var param_548: vec3<f32>;
    var lc2_: vec3<f32>;
    var lin0_: vec3<f32>;
    var fr_2: f32;
    var fo_1: f32;
    var fl: vec3<f32>;
    var param_549: vec2<f32>;
    var param_550: vec2<f32>;
    var risk: f32;
    var param_551: vec3<f32>;
    var param_552: f32;
    var param_553: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_9: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_3: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_554: vec3<f32>;
    var param_555: vec3<f32>;
    var param_556: vec3<f32>;
    var param_557: vec3<f32>;
    var param_558: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_559: vec3<f32>;
    var param_560: vec3<f32>;
    var param_561: vec3<f32>;
    var param_562: vec3<f32>;
    var param_563: vec3<bool>;
    var w_5: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var fd: f32;
    var fog: vec3<f32>;
    var param_564: f32;
    var g0_: f32;
    var satM: f32;
    var k_11: f32;
    var dk_2: f32;
    var gl2_1: f32;
    var local_31: f32;
    var param_565: vec3<f32>;
    var param_566: vec2<f32>;
    var param_567: f32;
    var param_568: vec2<f32>;
    var param_569: f32;
    var param_570: f32;
    var param_571: f32;
    var hsv: vec3<f32>;
    var param_572: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_610: f32;
    var param_611: f32;
    var param_612: f32;
    var param_613: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_614: f32;
    var hc3_: vec3<f32>;
    var param_615: f32;
    var mc3_: vec3<f32>;
    var param_616: f32;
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
    var param_617: f32;
    var param_618: i32;
    var param_619: f32;
    var param_620: i32;
    var param_621: f32;
    var r_7: f32;
    var dq: vec2<f32>;
    var D_2: vec4<f32>;
    var w1_3: f32;
    var w2_1: f32;
    var lt_1: f32;
    var dkk: f32;
    var param_622: vec3<f32>;
    var param_623: vec2<f32>;
    var param_624: i32;
    var param_625: vec2<f32>;
    var param_626: f32;
    var param_627: f32;
    var co_2: vec3<f32>;
    var cf_1: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum_1: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_628: vec2<f32>;
    var param_629: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_630: f32;
    var param_631: f32;
    var param_632: f32;
    var param_633: f32;
    var ampL: f32;
    var param_634: f32;
    var param_635: f32;
    var param_636: f32;
    var param_637: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_638: vec2<f32>;
    var param_639: f32;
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
    var param_640: f32;
    var param_641: i32;
    var param_642: f32;
    var param_643: i32;
    var param_644: f32;
    var pcn: vec3<f32>;
    var param_645: f32;
    var param_646: f32;
    var param_647: f32;
    var pc: vec3<f32>;
    var b_6: vec3<f32>;
    var y_6: f32;
    var param_648: vec3<f32>;
    var e_10: f32;
    var param_649: f32;
    var e2_1: f32;
    var param_650: f32;
    var gn: f32;
    var param_651: f32;
    var lit_1: f32;
    var hdr: vec3<f32>;
    var param_652: vec3<f32>;
    var param_653: vec3<f32>;
    var param_654: vec3<f32>;
    var phi_8074_: bool;
    var phi_8239_: bool;
    var phi_8245_: bool;
    var phi_8251_: bool;
    var phi_8267_: bool;
    var phi_8277_: bool;
    var phi_8287_: bool;
    var phi_8297_: bool;
    var phi_8812_: bool;
    var phi_9034_: bool;
    var phi_9068_: bool;
    var phi_10107_: bool;
    var phi_10115_: bool;

    let _e916 = gl_GlobalInvocationID_1;
    let _e919 = unnamed.TILE;
    gid = (_e916.xy + _e919.xy);
    let _e924 = unnamed_5.B_X.outW;
    let _e927 = unnamed_5.B_X.outH;
    outSize_7 = vec2<f32>(_e924, _e927);
    let _e931 = unnamed_5.B_X.canvasW;
    let _e934 = unnamed_5.B_X.canvasH;
    let _e938 = unnamed_5.B_X.frOn;
    let _e940 = outSize_7;
    param_496 = _e940;
    param_497 = vec2<f32>(_e931, _e934);
    param_498 = (_e938 > 0.5f);
    let _e941 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_496), (&param_497), (&param_498));
    fg = _e941;
    let _e943 = fg.cv;
    cvSize = _e943;
    let _e945 = gid[0u];
    let _e948 = cvSize[0u];
    let _e949 = (f32(_e945) >= _e948);
    phi_8074_ = _e949;
    if !(_e949) {
        let _e952 = gid[1u];
        let _e955 = cvSize[1u];
        phi_8074_ = (f32(_e952) >= _e955);
    }
    let _e958 = phi_8074_;
    if _e958 {
        return;
    }
    let _e959 = textureDimensions(T_src, 0i);
    let _e964 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e959).x)), f32(bitcast<u32>(vec2<i32>(_e964).y)));
    let _e971 = gid[0u];
    let _e975 = cvSize[0u];
    let _e979 = cvSize[1u];
    let _e982 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e971) + 0.5f) - (0.5f * _e975)), (((0.5f * _e979) - f32(_e982)) - 0.5f));
    let _e988 = fg.on;
    if _e988 {
        let _e989 = dO_3;
        let _e991 = fg.cen;
        let _e994 = fg.sc;
        local_26 = ((_e989 - _e991) / vec2(_e994));
    } else {
        let _e997 = dO_3;
        local_26 = _e997;
    }
    let _e998 = local_26;
    dU = _e998;
    let _e1000 = dU[0u];
    let _e1002 = dU[1u];
    dP = vec2<f32>(_e1000, -(_e1002));
    let _e1005 = dP;
    let _e1008 = unnamed_5.B_X.offX;
    let _e1011 = unnamed_5.B_X.offY;
    dd = (_e1005 + vec2<f32>(_e1008, _e1011));
    let _e1014 = size_3;
    let _e1018 = unnamed_5.B_X.m0_;
    let _e1020 = dd[0u];
    let _e1024 = unnamed_5.B_X.m1_;
    let _e1026 = dd[1u];
    let _e1031 = unnamed_5.B_X.m2_;
    let _e1033 = dd[0u];
    let _e1037 = unnamed_5.B_X.m3_;
    let _e1039 = dd[1u];
    sp_3 = ((_e1014 * 0.5f) + vec2<f32>(((_e1018 * _e1020) + (_e1024 * _e1026)), ((_e1031 * _e1033) + (_e1037 * _e1039))));
    let _e1044 = sp_3;
    let _e1045 = size_3;
    uv_10 = (_e1044 / _e1045);
    let _e1047 = dP;
    let _e1048 = outSize_7;
    fuv_4 = ((_e1047 / _e1048) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e1053 = fg.on;
    if _e1053 {
        let _e1056 = unnamed_5.B_X.ftw0_;
        let _e1059 = unnamed_5.B_X.ftw1_;
        let _e1062 = unnamed_5.B_X.ftw2_;
        let _e1066 = unnamed_5.B_X.ftc0_;
        let _e1069 = unnamed_5.B_X.ftc1_;
        let _e1072 = unnamed_5.B_X.ftc2_;
        let _e1074 = dO_3;
        param_499 = _e1074;
        let _e1075 = fg;
        param_500 = _e1075;
        let _e1076 = outSize_7;
        param_501 = _e1076;
        param_502 = 1f;
        param_503 = vec4<f32>(_e1056, _e1059, _e1062, 1f);
        param_504 = vec3<f32>(_e1066, _e1069, _e1072);
        let _e1077 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_499), (&param_500), (&param_501), (&param_502), (&param_503), (&param_504));
        frL = _e1077;
        let _e1080 = unnamed_5.B_X.frEdge;
        if (_e1080 > 0.5f) {
            let _e1082 = frL;
            param_505 = _e1082;
            let _e1083 = dO_3;
            param_506 = _e1083;
            let _e1085 = fg.cv;
            param_507 = _e1085;
            param_508 = 1f;
            let _e1086 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_505), (&param_506), (&param_507), (&param_508));
            frL = _e1086;
        }
    }
    let _e1088 = fuv_4[0u];
    let _e1089 = (_e1088 >= 0f);
    phi_8239_ = _e1089;
    if _e1089 {
        let _e1091 = fuv_4[0u];
        phi_8239_ = (_e1091 <= 1f);
    }
    let _e1094 = phi_8239_;
    phi_8245_ = _e1094;
    if _e1094 {
        let _e1096 = fuv_4[1u];
        phi_8245_ = (_e1096 >= 0f);
    }
    let _e1099 = phi_8245_;
    phi_8251_ = _e1099;
    if _e1099 {
        let _e1101 = fuv_4[1u];
        phi_8251_ = (_e1101 <= 1f);
    }
    let _e1104 = phi_8251_;
    inCrop = _e1104;
    let _e1105 = size_3;
    ep = (vec2(1.5f) / _e1105);
    let _e1108 = inCrop;
    let _e1109 = !(_e1108);
    phi_8267_ = _e1109;
    if !(_e1109) {
        let _e1112 = uv_10[0u];
        let _e1114 = ep[0u];
        phi_8267_ = (_e1112 < -(_e1114));
    }
    let _e1118 = phi_8267_;
    phi_8277_ = _e1118;
    if !(_e1118) {
        let _e1121 = uv_10[1u];
        let _e1123 = ep[1u];
        phi_8277_ = (_e1121 < -(_e1123));
    }
    let _e1127 = phi_8277_;
    phi_8287_ = _e1127;
    if !(_e1127) {
        let _e1130 = uv_10[0u];
        let _e1132 = ep[0u];
        phi_8287_ = (_e1130 > (1f + _e1132));
    }
    let _e1136 = phi_8287_;
    phi_8297_ = _e1136;
    if !(_e1136) {
        let _e1139 = uv_10[1u];
        let _e1141 = ep[1u];
        phi_8297_ = (_e1139 > (1f + _e1141));
    }
    let _e1145 = phi_8297_;
    if _e1145 {
        let _e1147 = fg.on;
        if !(_e1147) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1151 = unnamed_5.B_X.hdr;
            if (_e1151 < 0.5f) {
                let _e1153 = gid;
                let _e1156 = unnamed.TILE;
                let _e1160 = bgc;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1153) - bitcast<vec2<i32>>(_e1156.xy)), _e1160);
            } else {
                let _e1161 = gid;
                let _e1164 = unnamed.TILE;
                let _e1170 = unnamed_5.B_X.r5_;
                if (_e1170 > 0.5f) {
                    let _e1172 = bgc;
                    param_509 = _e1172.xyz;
                    let _e1174 = srgb2p3_u0028_vf3_u003b((&param_509));
                    local_27 = _e1174;
                } else {
                    let _e1175 = bgc;
                    local_27 = _e1175.xyz;
                }
                let _e1177 = local_27;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1161) - bitcast<vec2<i32>>(_e1164.xy)), vec4<f32>(_e1177.x, _e1177.y, _e1177.z, 1f));
                let _e1182 = gid;
                let _e1185 = unnamed.TILE;
                let _e1189 = bgc;
                param_510 = _e1189.xyz;
                let _e1191 = s2l_u0028_vf3_u003b((&param_510));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1182) - bitcast<vec2<i32>>(_e1185.xy)), vec4<f32>(_e1191.x, _e1191.y, _e1191.z, 1f));
            }
            return;
        }
        let _e1196 = frL;
        fo = clamp(_e1196.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1201 = unnamed_5.B_X.hdr;
        if (_e1201 < 0.5f) {
            let _e1203 = gid;
            let _e1206 = unnamed.TILE;
            let _e1210 = fo;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1203) - bitcast<vec2<i32>>(_e1206.xy)), vec4<f32>(_e1210.x, _e1210.y, _e1210.z, 1f));
            return;
        }
        let _e1215 = gid;
        let _e1218 = unnamed.TILE;
        let _e1224 = unnamed_5.B_X.r5_;
        if (_e1224 > 0.5f) {
            let _e1226 = fo;
            param_511 = _e1226;
            let _e1227 = srgb2p3_u0028_vf3_u003b((&param_511));
            local_28 = _e1227;
        } else {
            let _e1228 = fo;
            local_28 = _e1228;
        }
        let _e1229 = local_28;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e1215) - bitcast<vec2<i32>>(_e1218.xy)), vec4<f32>(_e1229.x, _e1229.y, _e1229.z, 1f));
        let _e1234 = gid;
        let _e1237 = unnamed.TILE;
        let _e1241 = fo;
        param_512 = _e1241;
        let _e1242 = s2l_u0028_vf3_u003b((&param_512));
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1234) - bitcast<vec2<i32>>(_e1237.xy)), vec4<f32>(_e1242.x, _e1242.y, _e1242.z, 1f));
        return;
    }
    let _e1248 = size_3[0u];
    let _e1250 = size_3[1u];
    maxdim = max(_e1248, _e1250);
    let _e1252 = uv_10;
    let _e1253 = textureSampleLevel(T_src, sLin, _e1252, 0f);
    param_513 = _e1253;
    let _e1254 = srcFix_u0028_vf4_u003b((&param_513));
    wide0_ = _e1254.xyz;
    let _e1256 = wide0_;
    base_1 = clamp(_e1256, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1260 = unnamed_5.B_X.r4_;
    if (_e1260 > 0.5f) {
        let _e1262 = wide0_;
        let _e1263 = base_1;
        let _e1267 = wide0_[0u];
        let _e1269 = wide0_[1u];
        let _e1271 = wide0_[2u];
        wide = (clamp((_e1262 - _e1263), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1267, min(_e1269, _e1271)))));
    }
    let _e1279 = unnamed_5.B_X.r3_;
    if (_e1279 > 0.5f) {
        let _e1281 = uv_10;
        let _e1282 = textureSampleLevel(T_personT, sLin, _e1281, 0f);
        local_29 = _e1282.x;
    } else {
        local_29 = 0f;
    }
    let _e1284 = local_29;
    pmV = _e1284;
    let _e1287 = unnamed_1.B_P[38i];
    if (_e1287 > 0f) {
        let _e1289 = fuv_4;
        dv_1 = (_e1289 - vec2(0.5f));
        let _e1294 = unnamed_1.B_P[38i];
        ak = (_e1294 * 0.012f);
        let _e1296 = base_1;
        ab_1 = _e1296;
        let _e1299 = unnamed_5.B_X.offX;
        let _e1302 = unnamed_5.B_X.offY;
        o_1 = vec2<f32>(_e1299, _e1302);
        let _e1304 = fuv_4;
        let _e1305 = dv_1;
        let _e1306 = ak;
        let _e1311 = outSize_7;
        let _e1313 = o_1;
        da = ((((_e1304 + (_e1305 * _e1306)) - vec2(0.5f)) * _e1311) + _e1313);
        let _e1315 = fuv_4;
        let _e1316 = dv_1;
        let _e1317 = ak;
        let _e1322 = outSize_7;
        let _e1324 = o_1;
        db = ((((_e1315 - (_e1316 * _e1317)) - vec2(0.5f)) * _e1322) + _e1324);
        let _e1326 = size_3;
        let _e1330 = unnamed_5.B_X.m0_;
        let _e1332 = da[0u];
        let _e1336 = unnamed_5.B_X.m1_;
        let _e1338 = da[1u];
        let _e1343 = unnamed_5.B_X.m2_;
        let _e1345 = da[0u];
        let _e1349 = unnamed_5.B_X.m3_;
        let _e1351 = da[1u];
        let _e1356 = size_3;
        ua = (((_e1326 * 0.5f) + vec2<f32>(((_e1330 * _e1332) + (_e1336 * _e1338)), ((_e1343 * _e1345) + (_e1349 * _e1351)))) / _e1356);
        let _e1358 = size_3;
        let _e1362 = unnamed_5.B_X.m0_;
        let _e1364 = db[0u];
        let _e1368 = unnamed_5.B_X.m1_;
        let _e1370 = db[1u];
        let _e1375 = unnamed_5.B_X.m2_;
        let _e1377 = db[0u];
        let _e1381 = unnamed_5.B_X.m3_;
        let _e1383 = db[1u];
        let _e1388 = size_3;
        ub = (((_e1358 * 0.5f) + vec2<f32>(((_e1362 * _e1364) + (_e1368 * _e1370)), ((_e1375 * _e1377) + (_e1381 * _e1383)))) / _e1388);
        let _e1390 = ua;
        let _e1391 = textureSampleLevel(T_src, sLin, _e1390, 0f);
        param_514 = _e1391;
        let _e1392 = srcFix_u0028_vf4_u003b((&param_514));
        ab_1[0u] = clamp(_e1392.x, 0f, 1f);
        let _e1396 = ub;
        let _e1397 = textureSampleLevel(T_src, sLin, _e1396, 0f);
        param_515 = _e1397;
        let _e1398 = srcFix_u0028_vf4_u003b((&param_515));
        ab_1[2u] = clamp(_e1398.z, 0f, 1f);
        let _e1402 = base_1;
        let _e1403 = ab_1;
        let _e1406 = unnamed_1.B_P[39i];
        base_1 = mix(_e1402, _e1403, vec3(_e1406));
    }
    let _e1411 = unnamed_5.B_X.m0_;
    let _e1414 = unnamed_5.B_X.m1_;
    let _e1417 = unnamed_5.B_X.m2_;
    let _e1420 = unnamed_5.B_X.m3_;
    let _e1422 = base_1;
    param_516 = _e1422;
    let _e1423 = uv_10;
    param_517 = _e1423;
    let _e1424 = fuv_4;
    param_518 = _e1424;
    let _e1425 = outSize_7;
    param_519 = _e1425;
    let _e1426 = size_3;
    param_520 = _e1426;
    param_521 = vec4<f32>(_e1411, _e1414, _e1417, _e1420);
    let _e1427 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521));
    base_1 = _e1427;
    let _e1428 = base_1;
    org = _e1428;
    let _e1429 = base_1;
    c_20 = _e1429;
    let _e1432 = unnamed_1.B_P[6i];
    if (_e1432 > 0f) {
        let _e1435 = outSize_7[0u];
        let _e1437 = outSize_7[1u];
        let _e1441 = unnamed_5.B_X.grainScale;
        let _e1447 = unnamed_5.B_X.grainScale;
        let _e1448 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1435, _e1437) * _e1441) / 1600f))) / (_e1448 * _e1447));
        let _e1452 = uv_10;
        let _e1454 = t_3[0u];
        let _e1457 = textureSampleLevel(T_src, sLin, (_e1452 + vec2<f32>(_e1454, 0f)), 0f);
        param_522 = _e1457;
        let _e1458 = srcFix_u0028_vf4_u003b((&param_522));
        let _e1461 = uv_10;
        let _e1463 = t_3[0u];
        let _e1466 = textureSampleLevel(T_src, sLin, (_e1461 - vec2<f32>(_e1463, 0f)), 0f);
        param_523 = _e1466;
        let _e1467 = srcFix_u0028_vf4_u003b((&param_523));
        let _e1471 = uv_10;
        let _e1473 = t_3[1u];
        let _e1476 = textureSampleLevel(T_src, sLin, (_e1471 + vec2<f32>(0f, _e1473)), 0f);
        param_524 = _e1476;
        let _e1477 = srcFix_u0028_vf4_u003b((&param_524));
        let _e1481 = uv_10;
        let _e1483 = t_3[1u];
        let _e1486 = textureSampleLevel(T_src, sLin, (_e1481 - vec2<f32>(0f, _e1483)), 0f);
        param_525 = _e1486;
        let _e1487 = srcFix_u0028_vf4_u003b((&param_525));
        bl_1 = ((((clamp(_e1458.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1467.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1477.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1487.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1492 = c_20;
        let _e1493 = bl_1;
        let _e1497 = unnamed_1.B_P[6i];
        let _e1500 = c_20;
        c_20 = (_e1500 + (((_e1492 - _e1493) * _e1497) * 2f));
    }
    let _e1504 = unnamed_1.B_P[7i];
    if (abs(_e1504) > 0.001f) {
        let _e1507 = maxdim;
        lod_10 = clamp(log2((_e1507 / 120f)), 2f, 9f);
        let _e1511 = uv_10;
        let _e1512 = lod_10;
        let _e1515 = unnamed_5.B_X.blurScale;
        let _e1518 = textureSampleLevel(T_blurT, sLin, _e1511, max((_e1512 - _e1515), 0f));
        bl_2 = clamp(_e1518.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1521 = c_20;
        lb = dot(_e1521, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1523 = bl_2;
        lbl = dot(_e1523, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1525 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1525, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1533 = lb;
        let _e1534 = lbl;
        let _e1538 = unnamed_1.B_P[7i];
        let _e1541 = mm;
        let _e1543 = c_20;
        c_20 = (_e1543 + vec3(((((_e1533 - _e1534) * _e1538) * 1.6f) * _e1541)));
    }
    let _e1548 = unnamed_5.B_X.r0_;
    if (_e1548 > 0.5f) {
        let _e1550 = c_20;
        param_526 = _e1550;
        let _e1551 = uv_10;
        param_527 = _e1551;
        let _e1552 = fuv_4;
        param_528 = _e1552;
        let _e1553 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_526), (&param_527), (&param_528));
        c_20 = _e1553;
    }
    let _e1556 = unnamed_1.B_P[20i];
    let _e1557 = (_e1556 > 0f);
    phi_8812_ = _e1557;
    if !(_e1557) {
        let _e1561 = unnamed_1.B_P[26i];
        phi_8812_ = (_e1561 > 0f);
    }
    let _e1564 = phi_8812_;
    if _e1564 {
        let _e1565 = maxdim;
        texLong = _e1565;
        let _e1568 = unnamed_1.B_P[20i];
        if (_e1568 > 0f) {
            let _e1570 = c_20;
            c0_ = _e1570;
            let _e1571 = texLong;
            let _e1574 = unnamed_1.B_P[21i];
            let _e1580 = uv_10;
            param_529 = _e1580;
            param_530 = clamp(log2((_e1571 * (0.012f + (0.05f * _e1574)))), 2f, 9f);
            let _e1581 = size_3;
            param_531 = _e1581;
            let _e1584 = unnamed_5.B_X.blurScale;
            param_532 = _e1584;
            let _e1585 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_529), (&param_530), (&param_531), (&param_532));
            bl_3 = _e1585;
            let _e1586 = bl_3;
            let _e1587 = bl_3;
            gc_2 = (_e1586 * smoothstep(0.2f, 0.85f, dot(_e1587, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1591 = c_20;
            let _e1594 = gc_2;
            let _e1597 = unnamed_1.B_P[20i];
            c_20 = (vec3(1f) - ((vec3(1f) - _e1591) * (vec3(1f) - clamp(((_e1594 * _e1597) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1606 = c_20;
            let _e1607 = bl_3;
            let _e1610 = unnamed_1.B_P[20i];
            c_20 = mix(_e1606, _e1607, vec3((_e1610 * 0.18f)));
            let _e1614 = c0_;
            let _e1615 = c_20;
            let _e1618 = unnamed_1.B_P[22i];
            c_20 = mix(_e1614, _e1615, vec3(_e1618));
        }
        let _e1623 = unnamed_1.B_P[26i];
        if (_e1623 > 0f) {
            let _e1625 = texLong;
            let _e1628 = unnamed_1.B_P[27i];
            let _e1634 = uv_10;
            param_533 = _e1634;
            param_534 = clamp(log2((_e1625 * (0.012f + (0.036f * _e1628)))), 2f, 9f);
            let _e1635 = size_3;
            param_535 = _e1635;
            let _e1638 = unnamed_5.B_X.blurScale;
            param_536 = _e1638;
            let _e1639 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_533), (&param_534), (&param_535), (&param_536));
            hb_1 = _e1639;
            let _e1640 = hb_1;
            let _e1646 = unnamed_1.B_P[26i];
            let _e1650 = unnamed_1.B_P[28i];
            let _e1653 = c_20;
            c_20 = (_e1653 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1640, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1646) * _e1650) * 0.6f));
        }
    }
    let _e1657 = unnamed_1.B_P[23i];
    if (_e1657 > 0f) {
        let _e1659 = c_20;
        d0_ = _e1659;
        let _e1660 = maxdim;
        let _e1663 = unnamed_1.B_P[24i];
        let _e1669 = uv_10;
        param_537 = _e1669;
        param_538 = clamp(log2((_e1660 * (0.01f + (0.075f * _e1663)))), 2f, 9f);
        let _e1670 = size_3;
        param_539 = _e1670;
        let _e1673 = unnamed_5.B_X.blurScale;
        param_540 = _e1673;
        let _e1674 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_537), (&param_538), (&param_539), (&param_540));
        bd = _e1674;
        let _e1675 = bd;
        lbd = dot(_e1675, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1677 = lbd;
        let _e1679 = bd;
        let _e1682 = unnamed_1.B_P[23i];
        let _e1689 = unnamed_1.B_P[23i];
        bs = (mix(vec3(_e1677), _e1679, vec3((1f + (0.3f * _e1682)))) * (1f + (0.45f * _e1689)));
        let _e1693 = c_20;
        let _e1696 = bs;
        let _e1699 = unnamed_1.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1693) * (vec3(1f) - clamp((_e1696 * (0.85f * _e1699)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1708 = c_20;
        let _e1709 = bd;
        let _e1712 = unnamed_1.B_P[23i];
        soft = mix(_e1708, _e1709, vec3((0.62f * _e1712)));
        let _e1716 = scr;
        let _e1717 = soft;
        c_20 = mix(_e1716, _e1717, vec3(0.45f));
        let _e1720 = c_20;
        let _e1721 = c_20;
        let _e1726 = unnamed_1.B_P[23i];
        c_20 = mix(_e1720, vec3(dot(_e1721, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1726)));
        let _e1730 = d0_;
        let _e1731 = c_20;
        let _e1734 = unnamed_1.B_P[25i];
        c_20 = mix(_e1730, _e1731, vec3(_e1734));
    }
    let _e1740 = unnamed_2.B_LY[0i][0u];
    if (_e1740 > 0.5f) {
        let _e1742 = c_20;
        param_541 = _e1742;
        let _e1743 = fuv_4;
        param_542 = _e1743;
        param_543 = 0i;
        let _e1744 = outSize_7;
        param_544 = _e1744;
        let _e1747 = unnamed_5.B_X.dustLod;
        param_545 = _e1747;
        let _e1748 = pmV;
        param_546 = _e1748;
        let _e1749 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_541), (&param_542), (&param_543), (&param_544), (&param_545), (&param_546));
        cl0_ = _e1749;
        let _e1750 = cl0_;
        let _e1751 = c_20;
        let _e1753 = org;
        org = (_e1753 + (_e1750 - _e1751));
        let _e1755 = cl0_;
        c_20 = _e1755;
    }
    let _e1758 = unnamed_5.B_X.lutAmt;
    let _e1759 = (_e1758 > 0f);
    phi_9034_ = _e1759;
    if _e1759 {
        let _e1762 = unnamed_5.B_X.mnR;
        phi_9034_ = (_e1762 > 0f);
    }
    let _e1765 = phi_9034_;
    if _e1765 {
        let _e1766 = sp_3;
        let _e1769 = unnamed_5.B_X.mnX;
        let _e1772 = unnamed_5.B_X.mnY;
        let _e1774 = size_3;
        let _e1780 = unnamed_5.B_X.mnR;
        let _e1781 = maxdim;
        d_2 = (length((_e1766 - (vec2<f32>(_e1769, _e1772) * _e1774))) / (_e1780 * _e1781));
        let _e1784 = wide0_;
        y0_ = dot(clamp(_e1784, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1787 = d_2;
        let _e1788 = (_e1787 < 1.35f);
        phi_9068_ = _e1788;
        if _e1788 {
            let _e1789 = y0_;
            let _e1792 = unnamed_5.B_X.mnRing;
            phi_9068_ = (_e1789 > _e1792);
        }
        let _e1795 = phi_9068_;
        if _e1795 {
            let _e1798 = unnamed_5.B_X.mnLow;
            let _e1801 = unnamed_5.B_X.mnRing;
            gap = max((_e1798 - _e1801), 0.001f);
            let _e1806 = unnamed_5.B_X.mnT;
            let _e1809 = unnamed_5.B_X.mnLow;
            let _e1812 = unnamed_5.B_X.mnMid;
            let _e1816 = unnamed_5.B_X.mnK;
            let _e1821 = unnamed_5.B_X.mnRing;
            let _e1822 = gap;
            low = max((_e1806 * pow((_e1809 / _e1812), _e1816)), (_e1821 + (0.25f * _e1822)));
            let _e1826 = y0_;
            let _e1829 = unnamed_5.B_X.mnLow;
            if (_e1826 > _e1829) {
                let _e1833 = unnamed_5.B_X.mnT;
                let _e1834 = y0_;
                let _e1837 = unnamed_5.B_X.mnMid;
                let _e1841 = unnamed_5.B_X.mnK;
                let _e1844 = low;
                local_30 = max((_e1833 * pow((_e1834 / _e1837), _e1841)), _e1844);
            } else {
                let _e1848 = unnamed_5.B_X.mnRing;
                let _e1849 = y0_;
                let _e1852 = unnamed_5.B_X.mnRing;
                let _e1854 = low;
                let _e1857 = unnamed_5.B_X.mnRing;
                let _e1860 = gap;
                local_30 = (_e1848 + (((_e1849 - _e1852) * (_e1854 - _e1857)) / _e1860));
            }
            let _e1863 = local_30;
            y1_ = _e1863;
            let _e1864 = d_2;
            let _e1869 = unnamed_5.B_X.lutAmt;
            let _e1874 = unnamed_1.B_P[50i];
            let _e1881 = unnamed_1.B_P[23i];
            let _e1884 = unnamed_1.B_P[25i];
            w_4 = ((((1f - smoothstep(1.08f, 1.35f, _e1864)) * min(_e1869, 1f)) * (1f - clamp((_e1874 * 8f), 0f, 1f))) * (1f - clamp((_e1881 * _e1884), 0f, 1f)));
            let _e1889 = y1_;
            let _e1890 = y0_;
            let _e1893 = w_4;
            let _e1896 = c_20;
            c_20 = (_e1896 * (1f + (((_e1889 / _e1890) - 1f) * _e1893)));
        }
    }
    let _e1900 = unnamed_5.B_X.lutAmt;
    if (_e1900 > 0f) {
        let _e1902 = c_20;
        q_8 = ((clamp(_e1902, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1907 = q_8;
        let _e1908 = textureSampleLevel(T_lut, sLin, _e1907, 0f);
        lc_1 = _e1908.xyz;
        let _e1910 = c_20;
        let _e1911 = lc_1;
        let _e1912 = c_20;
        let _e1916 = unnamed_5.B_X.lutAmt;
        o_2 = (_e1910 + ((_e1911 - _e1912) * _e1916));
        let _e1921 = unnamed_5.B_X.lutAmt;
        if (_e1921 > 1f) {
            let _e1923 = o_2;
            yo = dot(_e1923, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1925 = c_20;
            let _e1926 = c_20;
            cc_2 = (_e1925 - vec3(dot(_e1926, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1930 = o_2;
            let _e1931 = yo;
            co = (_e1930 - vec3(_e1931));
            let _e1934 = cc_2;
            n_2 = length(_e1934);
            let _e1936 = n_2;
            if (_e1936 > 0.00001f) {
                let _e1938 = cc_2;
                let _e1939 = n_2;
                u_1 = (_e1938 / vec3(_e1939));
                let _e1942 = lc_1;
                let _e1943 = lc_1;
                let _e1947 = u_1;
                pf = min(dot((_e1942 - vec3(dot(_e1943, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1947), 0f);
                let _e1950 = co;
                let _e1951 = u_1;
                po = dot(_e1950, _e1951);
                let _e1953 = po;
                let _e1954 = pf;
                if (_e1953 < _e1954) {
                    let _e1956 = pf;
                    let _e1957 = po;
                    let _e1959 = u_1;
                    let _e1961 = co;
                    co = (_e1961 + (_e1959 * (_e1956 - _e1957)));
                }
            }
            let _e1963 = yo;
            let _e1964 = co;
            o_2 = (vec3(_e1963) + _e1964);
        }
        let _e1967 = o_2;
        c_20 = clamp(_e1967, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e1969 = c_20;
    param_547 = _e1969;
    let _e1970 = toLin22_u0028_vf3_u003b((&param_547));
    lin = _e1970;
    let _e1973 = unnamed_1.B_P[0i];
    let _e1975 = lin;
    lin = (_e1975 * exp2(_e1973));
    let _e1979 = unnamed_1.B_P[8i];
    let _e1983 = lin[0u];
    lin[0u] = (_e1983 * (1f + (_e1979 * 0.3f)));
    let _e1988 = unnamed_1.B_P[8i];
    let _e1992 = lin[2u];
    lin[2u] = (_e1992 * (1f - (_e1988 * 0.3f)));
    let _e1997 = unnamed_1.B_P[9i];
    let _e2001 = lin[1u];
    lin[1u] = (_e2001 * (1f - (_e1997 * 0.15f)));
    let _e2006 = unnamed_1.B_P[9i];
    let _e2010 = lin[0u];
    lin[0u] = (_e2010 * (1f + (_e2006 * 0.05f)));
    let _e2015 = unnamed_1.B_P[9i];
    let _e2019 = lin[2u];
    lin[2u] = (_e2019 * (1f + (_e2015 * 0.05f)));
    let _e2024 = unnamed_5.B_X.r1_;
    if (_e2024 > 0.5f) {
        let _e2026 = uv_10;
        let _e2027 = textureSampleLevel(T_maskT, sLin, _e2026, 0f);
        mk = _e2027;
        let _e2030 = unnamed_5.B_X.r1_;
        if (_e2030 > 1.5f) {
            let _e2032 = org;
            vv_1 = (_e2032 * 0.5f);
            let _e2034 = vv_1;
            let _e2036 = mk[2u];
            vv_1 = mix(_e2034, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e2036 * 0.75f), 0f, 0.75f)));
            let _e2041 = vv_1;
            let _e2043 = mk[0u];
            vv_1 = mix(_e2041, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e2043 * 0.9f), 0f, 0.9f)));
            let _e2048 = vv_1;
            let _e2050 = mk[1u];
            vv_1 = mix(_e2048, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e2050 * 0.9f), 0f, 0.9f)));
            let _e2057 = unnamed_5.B_X.hdr;
            if (_e2057 < 0.5f) {
                let _e2059 = gid;
                let _e2062 = unnamed.TILE;
                let _e2066 = vv_1;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2059) - bitcast<vec2<i32>>(_e2062.xy)), vec4<f32>(_e2066.x, _e2066.y, _e2066.z, 1f));
            } else {
                let _e2071 = gid;
                let _e2074 = unnamed.TILE;
                let _e2078 = vv_1;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e2071) - bitcast<vec2<i32>>(_e2074.xy)), vec4<f32>(_e2078.x, _e2078.y, _e2078.z, 1f));
                let _e2083 = gid;
                let _e2086 = unnamed.TILE;
                let _e2090 = vv_1;
                param_548 = _e2090;
                let _e2091 = s2l_u0028_vf3_u003b((&param_548));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e2083) - bitcast<vec2<i32>>(_e2086.xy)), vec4<f32>(_e2091.x, _e2091.y, _e2091.z, 1f));
            }
            return;
        }
        let _e2097 = mk[1u];
        let _e2100 = lin;
        lin = (_e2100 * exp2((-2.2f * _e2097)));
        let _e2102 = lin;
        lc2_ = clamp(_e2102, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2104 = lc2_;
        let _e2108 = mk[0u];
        let _e2115 = lc2_;
        let _e2117 = lin;
        lin = (_e2117 + ((vec3(1f) - pow((vec3(1f) - _e2104), vec3((1f + (1.9f * _e2108))))) - _e2115));
    }
    let _e2121 = unnamed_1.B_P[17i];
    if (_e2121 > 0f) {
        let _e2123 = lin;
        lin0_ = _e2123;
        let _e2124 = fuv_4;
        fr_2 = (length((_e2124 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
        let _e2128 = fr_2;
        let _e2131 = unnamed_1.B_P[18i];
        fo_1 = exp(-(pow((_e2128 / (0.35f + (0.65f * _e2131))), 2f)));
        let _e2138 = lin;
        fl = pow(max(_e2138, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
        let _e2141 = lin;
        let _e2144 = unnamed_1.B_P[17i];
        let _e2146 = fo_1;
        let _e2151 = fl;
        let _e2154 = unnamed_1.B_P[17i];
        let _e2156 = fo_1;
        lin = ((_e2141 * (1f - ((0.8f * _e2144) * (1f - _e2146)))) + (_e2151 * ((2.3f * _e2154) * _e2156)));
        let _e2160 = lin0_;
        let _e2161 = lin;
        let _e2164 = unnamed_1.B_P[19i];
        lin = mix(_e2160, _e2161, vec3(_e2164));
    }
    let _e2169 = unnamed_1.B_P[29i];
    if (_e2169 > 0f) {
        let _e2171 = fuv_4;
        param_549 = _e2171;
        let _e2172 = outSize_7;
        param_550 = _e2172;
        let _e2173 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_549), (&param_550));
        let _e2176 = unnamed_1.B_P[34i];
        let _e2178 = lin;
        lin = (_e2178 + (_e2173 * _e2176));
    }
    let _e2182 = unnamed_1.B_P[17i];
    let _e2185 = unnamed_1.B_P[19i];
    let _e2189 = unnamed_1.B_P[0i];
    let _e2195 = unnamed_1.B_P[29i];
    let _e2199 = unnamed_1.B_P[34i];
    let _e2204 = unnamed_1.B_P[26i];
    let _e2208 = unnamed_1.B_P[28i];
    let _e2213 = unnamed_1.B_P[20i];
    let _e2217 = unnamed_1.B_P[22i];
    let _e2222 = unnamed_1.B_P[23i];
    let _e2226 = unnamed_1.B_P[25i];
    risk = clamp(((((((_e2182 * _e2185) + (0.35f * max(_e2189, 0f))) + ((0.5f * _e2195) * _e2199)) + ((0.4f * _e2204) * _e2208)) + ((0.3f * _e2213) * _e2217)) + ((0.25f * _e2222) * _e2226)), 0f, 1f);
    let _e2230 = risk;
    if (_e2230 > 0f) {
        let _e2232 = risk;
        let _e2235 = lin;
        param_551 = _e2235;
        param_552 = (1f - (0.45f * _e2232));
        let _e2236 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_551), (&param_552));
        lin = _e2236;
    }
    let _e2237 = lin;
    param_553 = _e2237;
    let _e2238 = toSrgb22_u0028_vf3_u003b((&param_553));
    c_20 = _e2238;
    let _e2241 = unnamed_1.B_P[4i];
    wp = (1f - (_e2241 * 0.2f));
    let _e2246 = unnamed_1.B_P[5i];
    bp = (-(_e2246) * 0.1f);
    let _e2249 = c_20;
    let _e2250 = bp;
    let _e2253 = wp;
    let _e2254 = bp;
    c_20 = ((_e2249 - vec3(_e2250)) / vec3((_e2253 - _e2254)));
    let _e2258 = c_20;
    l_9 = dot(_e2258, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2260 = l_9;
    sm_1 = pow(clamp((1f - _e2260), 0f, 1f), 2f);
    let _e2264 = l_9;
    hm = pow(clamp(_e2264, 0f, 1f), 2f);
    let _e2269 = unnamed_1.B_P[3i];
    let _e2271 = sm_1;
    let _e2273 = c_20;
    c_20 = (_e2273 + vec3(((_e2269 * 0.3f) * _e2271)));
    let _e2278 = unnamed_1.B_P[2i];
    let _e2280 = hm;
    let _e2282 = c_20;
    c_20 = (_e2282 + vec3(((_e2278 * 0.3f) * _e2280)));
    let _e2285 = c_20;
    c_20 = max(_e2285, vec3<f32>(0f, 0f, 0f));
    let _e2289 = unnamed_5.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2289, 0.25f, 0.7f), 0.6f);
    let _e2292 = c_20;
    cc_3 = clamp(_e2292, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2294 = cc_3;
    let _e2296 = pv;
    let _e2299 = cc_3;
    let _e2300 = pv;
    let _e2304 = pv;
    let _e2310 = pv;
    let _e2312 = cc_3;
    param_554 = _e2312;
    param_555 = vec3(_e2310);
    let _e2313 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_554), (&param_555));
    param_556 = vec3<f32>(0f, 0f, 0f);
    param_557 = vec3<f32>(1f, 1f, 1f);
    param_558 = _e2313;
    let _e2314 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_556), (&param_557), (&param_558));
    tt_5 = mix(((_e2294 * 0.5f) / vec3(_e2296)), (vec3(0.5f) + (((_e2299 - vec3(_e2300)) * 0.5f) / vec3((1f - _e2304)))), _e2314);
    let _e2316 = tt_5;
    let _e2317 = tt_5;
    let _e2319 = tt_5;
    ss = ((_e2316 * _e2317) * (vec3(3f) - (_e2319 * 2f)));
    let _e2324 = ss;
    let _e2326 = pv;
    let _e2328 = pv;
    let _e2329 = ss;
    let _e2333 = pv;
    let _e2338 = ss;
    param_559 = _e2338;
    param_560 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2339 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_559), (&param_560));
    param_561 = vec3<f32>(0f, 0f, 0f);
    param_562 = vec3<f32>(1f, 1f, 1f);
    param_563 = _e2339;
    let _e2340 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_561), (&param_562), (&param_563));
    sc_4 = mix(((_e2324 * 2f) * _e2326), (vec3(_e2328) + (((_e2329 - vec3(0.5f)) * 2f) * (1f - _e2333))), _e2340);
    let _e2342 = c_20;
    let _e2343 = sc_4;
    let _e2346 = unnamed_1.B_P[1i];
    c_20 = mix(_e2342, _e2343, vec3(clamp(_e2346, 0f, 1f)));
    let _e2352 = unnamed_1.B_P[1i];
    if (_e2352 < 0f) {
        let _e2354 = c_20;
        let _e2355 = pv;
        let _e2359 = pv;
        let _e2360 = pv;
        w_5 = (vec3(1f) - clamp((abs((_e2354 - vec3(_e2355))) / vec3(max(_e2359, (1f - _e2360)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2368 = c_20;
        let _e2369 = pv;
        let _e2373 = unnamed_1.B_P[1i];
        let _e2376 = w_5;
        c_20 = mix(_e2368, vec3(_e2369), (_e2376 * (-(_e2373) * 0.5f)));
    }
    let _e2381 = unnamed_1.B_P[15i];
    if (_e2381 > 0f) {
        let _e2385 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e2385, 0.7f)));
        let _e2389 = c_20;
        let _e2390 = kn;
        over = max((_e2389 - vec3(_e2390)), vec3<f32>(0f, 0f, 0f));
        let _e2394 = c_20;
        let _e2395 = over;
        let _e2397 = kn;
        let _e2399 = over;
        let _e2400 = kn;
        c_20 = ((_e2394 - _e2395) + (tanh((_e2399 / vec3((1f - _e2400)))) * (1f - _e2397)));
    }
    let _e2409 = unnamed_1.B_P[14i];
    if (_e2409 > 0f) {
        let _e2413 = unnamed_1.B_P[14i];
        let _e2416 = unnamed_5.B_X.imgBlack;
        fd = (_e2413 * clamp((1f - (_e2416 / 0.14f)), 0.3f, 1f));
        let _e2423 = unnamed_1.B_P[74i];
        param_564 = (_e2423 / 360f);
        let _e2425 = hue2rgb_u0028_f1_u003b((&param_564));
        let _e2429 = unnamed_1.B_P[75i];
        fog = mix(vec3<f32>(1f, 1f, 1f), (_e2425 * 1.15f), vec3((clamp(_e2429, 0f, 1f) * 0.8f)));
        let _e2434 = c_20;
        let _e2435 = fd;
        let _e2439 = fd;
        let _e2441 = c_20;
        let _e2447 = fog;
        c_20 = ((_e2434 * (1f - (_e2435 * 0.04f))) + ((pow(clamp((vec3(1f) - _e2441), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e2439 * 0.17f)) * _e2447));
    }
    let _e2450 = c_20;
    g0_ = dot(_e2450, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2453 = c_20[0u];
    let _e2455 = c_20[1u];
    let _e2457 = c_20[2u];
    let _e2461 = c_20[0u];
    let _e2463 = c_20[1u];
    let _e2465 = c_20[2u];
    satM = (max(_e2453, max(_e2455, _e2457)) - min(_e2461, min(_e2463, _e2465)));
    let _e2471 = unnamed_1.B_P[10i];
    let _e2475 = unnamed_1.B_P[11i];
    let _e2476 = satM;
    k_11 = ((1f + _e2471) * (1f + (_e2475 * (1f - clamp((_e2476 * 1.5f), 0f, 1f)))));
    let _e2483 = k_11;
    dk_2 = (_e2483 - 1f);
    let _e2485 = dk_2;
    if (_e2485 > 0f) {
        let _e2487 = g0_;
        let _e2491 = g0_;
        let _e2496 = dk_2;
        dk_2 = (_e2496 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2487))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2491)))));
    }
    let _e2498 = dk_2;
    k_11 = (1f + _e2498);
    let _e2500 = g0_;
    let _e2502 = c_20;
    let _e2503 = k_11;
    c_20 = max(mix(vec3(_e2500), _e2502, vec3(_e2503)), vec3<f32>(0f, 0f, 0f));
    let _e2509 = unnamed_1.B_P[17i];
    if (_e2509 > 0f) {
        let _e2511 = c_20;
        gl2_1 = dot(_e2511, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2513 = c_20;
        let _e2514 = gl2_1;
        let _e2516 = gl2_1;
        let _e2521 = unnamed_1.B_P[17i];
        let _e2525 = unnamed_1.B_P[19i];
        c_20 = mix(_e2513, vec3(_e2514), vec3((((smoothstep(0.7f, 1.05f, _e2516) * 0.55f) * _e2521) * _e2525)));
    }
    let _e2531 = unnamed_5.B_X.r2_;
    if (_e2531 > 0.5f) {
        let _e2533 = uv_10;
        let _e2534 = textureSampleLevel(T_maskT, sLin, _e2533, 0f);
        local_31 = _e2534.z;
    } else {
        local_31 = 0f;
    }
    let _e2536 = c_20;
    param_565 = _e2536;
    let _e2537 = uv_10;
    param_566 = _e2537;
    let _e2540 = unnamed_5.B_X.skinGain;
    param_567 = _e2540;
    let _e2541 = size_3;
    param_568 = _e2541;
    let _e2544 = unnamed_5.B_X.blurScale;
    param_569 = _e2544;
    let _e2547 = unnamed_5.B_X.r2_;
    param_570 = _e2547;
    let _e2548 = local_31;
    param_571 = _e2548;
    let _e2549 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_565), (&param_566), (&param_567), (&param_568), (&param_569), (&param_570), (&param_571));
    c_20 = _e2549;
    let _e2552 = unnamed_5.B_X.hslAny;
    if (_e2552 > 0.5f) {
        let _e2554 = c_20;
        param_572 = clamp(_e2554, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2556 = rgb2hsv_u0028_vf3_u003b((&param_572));
        hsv = _e2556;
        let _e2558 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2558);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2561 = hsv[0u];
        param_573 = _e2561;
        param_574 = 0f;
        let _e2564 = unnamed_1.B_P[90i];
        param_575 = _e2564;
        let _e2567 = unnamed_1.B_P[98i];
        param_576 = _e2567;
        let _e2570 = unnamed_1.B_P[106i];
        param_577 = _e2570;
        let _e2571 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_573), (&param_574), (&param_575), (&param_576), (&param_577));
        let _e2572 = d_3;
        d_3 = (_e2572 + _e2571);
        let _e2575 = hsv[0u];
        param_578 = _e2575;
        param_579 = 30f;
        let _e2578 = unnamed_1.B_P[91i];
        param_580 = _e2578;
        let _e2581 = unnamed_1.B_P[99i];
        param_581 = _e2581;
        let _e2584 = unnamed_1.B_P[107i];
        param_582 = _e2584;
        let _e2585 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_578), (&param_579), (&param_580), (&param_581), (&param_582));
        let _e2586 = d_3;
        d_3 = (_e2586 + _e2585);
        let _e2589 = hsv[0u];
        param_583 = _e2589;
        param_584 = 60f;
        let _e2592 = unnamed_1.B_P[92i];
        param_585 = _e2592;
        let _e2595 = unnamed_1.B_P[100i];
        param_586 = _e2595;
        let _e2598 = unnamed_1.B_P[108i];
        param_587 = _e2598;
        let _e2599 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_583), (&param_584), (&param_585), (&param_586), (&param_587));
        let _e2600 = d_3;
        d_3 = (_e2600 + _e2599);
        let _e2603 = hsv[0u];
        param_588 = _e2603;
        param_589 = 120f;
        let _e2606 = unnamed_1.B_P[93i];
        param_590 = _e2606;
        let _e2609 = unnamed_1.B_P[101i];
        param_591 = _e2609;
        let _e2612 = unnamed_1.B_P[109i];
        param_592 = _e2612;
        let _e2613 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_588), (&param_589), (&param_590), (&param_591), (&param_592));
        let _e2614 = d_3;
        d_3 = (_e2614 + _e2613);
        let _e2617 = hsv[0u];
        param_593 = _e2617;
        param_594 = 180f;
        let _e2620 = unnamed_1.B_P[94i];
        param_595 = _e2620;
        let _e2623 = unnamed_1.B_P[102i];
        param_596 = _e2623;
        let _e2626 = unnamed_1.B_P[110i];
        param_597 = _e2626;
        let _e2627 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_593), (&param_594), (&param_595), (&param_596), (&param_597));
        let _e2628 = d_3;
        d_3 = (_e2628 + _e2627);
        let _e2631 = hsv[0u];
        param_598 = _e2631;
        param_599 = 240f;
        let _e2634 = unnamed_1.B_P[95i];
        param_600 = _e2634;
        let _e2637 = unnamed_1.B_P[103i];
        param_601 = _e2637;
        let _e2640 = unnamed_1.B_P[111i];
        param_602 = _e2640;
        let _e2641 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_598), (&param_599), (&param_600), (&param_601), (&param_602));
        let _e2642 = d_3;
        d_3 = (_e2642 + _e2641);
        let _e2645 = hsv[0u];
        param_603 = _e2645;
        param_604 = 280f;
        let _e2648 = unnamed_1.B_P[96i];
        param_605 = _e2648;
        let _e2651 = unnamed_1.B_P[104i];
        param_606 = _e2651;
        let _e2654 = unnamed_1.B_P[112i];
        param_607 = _e2654;
        let _e2655 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_603), (&param_604), (&param_605), (&param_606), (&param_607));
        let _e2656 = d_3;
        d_3 = (_e2656 + _e2655);
        let _e2659 = hsv[0u];
        param_608 = _e2659;
        param_609 = 320f;
        let _e2662 = unnamed_1.B_P[97i];
        param_610 = _e2662;
        let _e2665 = unnamed_1.B_P[105i];
        param_611 = _e2665;
        let _e2668 = unnamed_1.B_P[113i];
        param_612 = _e2668;
        let _e2669 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_608), (&param_609), (&param_610), (&param_611), (&param_612));
        let _e2670 = d_3;
        d_3 = (_e2670 + _e2669);
        let _e2673 = hsv[0u];
        let _e2675 = d_3[0u];
        let _e2676 = sw_2;
        hsv[0u] = fract((_e2673 + (((_e2675 * _e2676) * 30f) / 360f)));
        let _e2684 = hsv[1u];
        let _e2686 = d_3[1u];
        let _e2687 = sw_2;
        hsv[1u] = clamp((_e2684 * (1f + (_e2686 * _e2687))), 0f, 1f);
        let _e2694 = hsv[2u];
        let _e2696 = d_3[2u];
        let _e2697 = sw_2;
        hsv[2u] = clamp((_e2694 * (1f + ((_e2696 * _e2697) * 0.5f))), 0f, 1f);
        let _e2704 = hsv;
        param_613 = _e2704;
        let _e2705 = hsv2rgb_u0028_vf3_u003b((&param_613));
        c_20 = _e2705;
    }
    let _e2708 = unnamed_1.B_P[75i];
    let _e2709 = (_e2708 > 0f);
    phi_10107_ = _e2709;
    if !(_e2709) {
        let _e2713 = unnamed_1.B_P[77i];
        phi_10107_ = (_e2713 > 0f);
    }
    let _e2716 = phi_10107_;
    phi_10115_ = _e2716;
    if !(_e2716) {
        let _e2720 = unnamed_1.B_P[79i];
        phi_10115_ = (_e2720 > 0f);
    }
    let _e2723 = phi_10115_;
    if _e2723 {
        let _e2724 = c_20;
        c_20 = max(_e2724, vec3<f32>(0f, 0f, 0f));
        let _e2726 = c_20;
        lq = dot(clamp(_e2726, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2729 = lq;
        shM = pow(clamp((1f - _e2729), 0f, 1f), 1.4f);
        let _e2733 = lq;
        hiM = pow(clamp(_e2733, 0f, 1f), 1.4f);
        let _e2736 = lq;
        mdM = (1f - abs(((2f * _e2736) - 1f)));
        let _e2741 = mdM;
        let _e2742 = mdM;
        let _e2744 = mdM;
        mdM = ((_e2741 * _e2742) * (3f - (2f * _e2744)));
        let _e2750 = unnamed_1.B_P[74i];
        param_614 = (_e2750 / 360f);
        let _e2752 = hue2rgb_u0028_f1_u003b((&param_614));
        sc3_ = _e2752;
        let _e2755 = unnamed_1.B_P[76i];
        param_615 = (_e2755 / 360f);
        let _e2757 = hue2rgb_u0028_f1_u003b((&param_615));
        hc3_ = _e2757;
        let _e2760 = unnamed_1.B_P[78i];
        param_616 = (_e2760 / 360f);
        let _e2762 = hue2rgb_u0028_f1_u003b((&param_616));
        mc3_ = _e2762;
        let _e2763 = c_20;
        let _e2764 = sc3_;
        let _e2769 = unnamed_1.B_P[75i];
        let _e2771 = shM;
        let _e2778 = hc3_;
        let _e2783 = unnamed_1.B_P[77i];
        let _e2785 = hiM;
        let _e2792 = mc3_;
        let _e2797 = unnamed_1.B_P[79i];
        let _e2799 = mdM;
        ct = (((_e2763 * (vec3(1f) + ((_e2764 - vec3(1f)) * min(((_e2769 * 0.9f) * _e2771), 1f)))) * (vec3(1f) + ((_e2778 - vec3(1f)) * min(((_e2783 * 0.4f) * _e2785), 1f)))) * (vec3(1f) + ((_e2792 - vec3(1f)) * min(((_e2797 * 0.7f) * _e2799), 1f))));
        let _e2806 = ct;
        let _e2807 = c_20;
        let _e2809 = ct;
        c_20 = (_e2806 * min((dot(_e2807, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2809, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2817 = unnamed_5.B_X.capOn;
    if (_e2817 > 0.5f) {
        let _e2819 = org;
        lo_1 = dot(_e2819, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2821 = c_20;
        lc_2 = dot(_e2821, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2823 = c_20;
        let _e2824 = lc_2;
        cn3_ = (_e2823 - vec3(_e2824));
        let _e2827 = org;
        let _e2828 = lo_1;
        co_1 = length((_e2827 - vec3(_e2828)));
        let _e2832 = cn3_;
        cn = length(_e2832);
        let _e2834 = cn;
        if (_e2834 > 0.0001f) {
            let _e2836 = lc_2;
            lq_1 = clamp(_e2836, 0f, 1f);
            let _e2838 = lq_1;
            let _e2841 = lq_1;
            let _e2847 = unnamed_5.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2838)) * clamp((_e2841 / 0.4f), 0.2f, 1f)) * _e2847);
            let _e2849 = co_1;
            let _e2852 = unnamed_5.B_X.capY;
            let _e2854 = budget;
            allow = ((_e2849 * _e2852) + _e2854);
            let _e2856 = cn;
            let _e2857 = allow;
            xq = (_e2856 / _e2857);
            let _e2859 = xq;
            if (_e2859 < 0.7f) {
                let _e2861 = xq;
                local_32 = _e2861;
            } else {
                let _e2862 = xq;
                local_32 = (0.7f + (0.3f * tanh(((_e2862 - 0.7f) / 0.3f))));
            }
            let _e2868 = local_32;
            yq = _e2868;
            let _e2869 = lc_2;
            let _e2870 = cn3_;
            let _e2871 = yq;
            let _e2872 = allow;
            let _e2874 = cn;
            c_20 = (vec3(_e2869) + (_e2870 * ((_e2871 * _e2872) / _e2874)));
        }
    }
    let _e2881 = unnamed_5.B_X.curveOn;
    if (_e2881 > 0.5f) {
        let _e2883 = c_20;
        q_9 = clamp(_e2883, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2886 = q_9[0u];
        param_617 = _e2886;
        let _e2887 = tbl_u0028_f1_u003b((&param_617));
        param_618 = 256i;
        let _e2889 = q_9[1u];
        param_619 = _e2889;
        let _e2890 = tbl_1_u0028_i1_u003b_f1_u003b((&param_618), (&param_619));
        param_620 = 512i;
        let _e2892 = q_9[2u];
        param_621 = _e2892;
        let _e2893 = tbl_1_u0028_i1_u003b_f1_u003b((&param_620), (&param_621));
        c_20 = vec3<f32>(_e2887, _e2890, _e2893);
    }
    let _e2895 = fuv_4;
    r_7 = (length((_e2895 - vec2(0.5f))) * 1.4142f);
    let _e2902 = unnamed_1.B_P[16i];
    let _e2904 = r_7;
    let _e2908 = c_20;
    c_20 = (_e2908 * (1f + ((_e2902 * 0.8f) * smoothstep(0.25f, 1f, _e2904))));
    let _e2912 = unnamed_1.B_P[35i];
    if (_e2912 > 0f) {
        let _e2915 = fuv_4[0u];
        let _e2917 = fuv_4[1u];
        let _e2920 = outSize_7;
        let _e2923 = outSize_7[0u];
        let _e2925 = outSize_7[1u];
        dq = ((vec2<f32>(_e2915, (1f - _e2917)) * _e2920) / vec2(max(_e2923, _e2925)));
        let _e2929 = dq;
        let _e2932 = unnamed_5.B_X.dustLod;
        let _e2933 = textureSampleLevel(T_dustT, sDust, _e2929, _e2932);
        D_2 = _e2933;
        let _e2936 = unnamed_1.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2936);
        let _e2940 = unnamed_1.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2940);
        let _e2943 = D_2[0u];
        let _e2944 = w1_3;
        let _e2947 = D_2[1u];
        let _e2948 = w2_1;
        lt_1 = clamp(((_e2943 * _e2944) + (_e2947 * _e2948)), 0f, 1f);
        let _e2953 = D_2[2u];
        let _e2954 = w1_3;
        let _e2957 = D_2[3u];
        let _e2958 = w2_1;
        dkk = clamp(((_e2953 * _e2954) + (_e2957 * _e2958)), 0f, 1f);
        let _e2962 = c_20;
        let _e2963 = lt_1;
        let _e2966 = unnamed_1.B_P[35i];
        let _e2972 = unnamed_1.B_P[36i];
        c_20 = mix(_e2962, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2963 * (0.3f + (0.55f * _e2966))) * _e2972)));
        let _e2976 = dkk;
        let _e2979 = unnamed_1.B_P[35i];
        let _e2985 = unnamed_1.B_P[36i];
        let _e2988 = c_20;
        c_20 = (_e2988 * (1f - ((_e2976 * (0.3f + (0.45f * _e2979))) * _e2985)));
    }
    let _e2993 = unnamed_2.B_LY[0i][0u];
    if (_e2993 > 0.5f) {
        let _e2995 = c_20;
        param_622 = _e2995;
        let _e2996 = fuv_4;
        param_623 = _e2996;
        param_624 = 1i;
        let _e2997 = outSize_7;
        param_625 = _e2997;
        let _e3000 = unnamed_5.B_X.dustLod;
        param_626 = _e3000;
        let _e3001 = pmV;
        param_627 = _e3001;
        let _e3002 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_622), (&param_623), (&param_624), (&param_625), (&param_626), (&param_627));
        c_20 = _e3002;
    }
    let _e3005 = unnamed_5.B_X.r4_;
    if (_e3005 > 0.5f) {
        let _e3007 = org;
        let _e3008 = org;
        co_2 = (_e3007 - vec3(dot(_e3008, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3012 = c_20;
        cf_1 = clamp(_e3012, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3014 = cf_1;
        let _e3016 = cf_1;
        cf_1 = (_e3016 - vec3(dot(_e3014, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e3019 = cf_1;
        let _e3020 = co_2;
        let _e3022 = co_2;
        let _e3023 = co_2;
        keep = clamp((dot(_e3019, _e3020) / max(dot(_e3022, _e3023), 0.0001f)), 0f, 1f);
        let _e3028 = keep;
        let _e3031 = unnamed_5.B_X.r0_;
        let _e3037 = unnamed_1.B_P[23i];
        let _e3040 = unnamed_1.B_P[25i];
        let _e3045 = wide;
        wide = (_e3045 * ((_e3028 * select(1f, 0f, (_e3031 > 0.5f))) * (1f - clamp((_e3037 * _e3040), 0f, 1f))));
    }
    let _e3049 = unnamed_1.B_P[40i];
    if (_e3049 > 0f) {
        let _e3051 = c_20;
        cg = clamp(_e3051, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3053 = cg;
        lum_1 = dot(_e3053, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3055 = dU;
        let _e3056 = outSize_7;
        let _e3061 = unnamed_5.B_X.grainScale;
        posFull = ((_e3055 + (_e3056 * 0.5f)) * _e3061);
        let _e3063 = posFull;
        param_628 = (_e3063 / vec2(1024f));
        let _e3068 = unnamed_5.B_X.grainLod;
        param_629 = _e3068;
        let _e3069 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_628), (&param_629));
        gt = _e3069;
        let _e3071 = gt[0u];
        g3_ = vec3(_e3071);
        let _e3075 = unnamed_1.B_P[43i];
        if (_e3075 > 0f) {
            let _e3079 = unnamed_1.B_P[43i];
            let _e3083 = gt[0u];
            let _e3088 = unnamed_1.B_P[43i];
            let _e3090 = gt;
            g3_ = ((vec3(_e3083) * sqrt((1f - _e3079))) + (_e3090.yzw * sqrt(_e3088)));
        }
        let _e3094 = lum_1;
        param_630 = _e3094;
        let _e3095 = grainCurve_u0028_f1_u003b((&param_630));
        let _e3098 = cg[0u];
        param_631 = _e3098;
        let _e3099 = grainCurve_u0028_f1_u003b((&param_631));
        let _e3101 = cg[1u];
        param_632 = _e3101;
        let _e3102 = grainCurve_u0028_f1_u003b((&param_632));
        let _e3104 = cg[2u];
        param_633 = _e3104;
        let _e3105 = grainCurve_u0028_f1_u003b((&param_633));
        curve = mix(vec3(_e3095), vec3<f32>(_e3099, _e3102, _e3105), vec3(0.85f));
        let _e3111 = unnamed_5.B_X.refLong;
        ampL = clamp(pow((_e3111 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e3115 = g3_;
        let _e3116 = curve;
        let _e3120 = unnamed_1.B_P[40i];
        let _e3122 = ampL;
        let _e3126 = unnamed_5.B_X.grainGain;
        let _e3128 = lum_1;
        param_634 = _e3128;
        let _e3131 = unnamed_1.B_P[47i];
        param_635 = _e3131;
        let _e3134 = unnamed_1.B_P[48i];
        param_636 = _e3134;
        let _e3137 = unnamed_1.B_P[49i];
        param_637 = _e3137;
        let _e3138 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_634), (&param_635), (&param_636), (&param_637));
        let _e3141 = c_20;
        c_20 = (_e3141 + ((_e3115 * _e3116) * ((((_e3120 * 0.117f) * _e3122) * _e3126) * _e3138)));
    }
    let _e3145 = unnamed_1.B_P[71i];
    if (_e3145 > 0f) {
        let _e3147 = c_20;
        cg_1 = clamp(_e3147, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e3149 = cg_1;
        lum_2 = dot(_e3149, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3151 = dU;
        let _e3152 = outSize_7;
        let _e3157 = unnamed_5.B_X.grainScale;
        posFull_1 = ((_e3151 + (_e3152 * 0.5f)) * _e3157);
        let _e3159 = posFull_1;
        param_638 = (_e3159 / vec2(1024f));
        let _e3164 = unnamed_5.B_X.dzGrainLod;
        param_639 = _e3164;
        let _e3165 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_638), (&param_639));
        gt_1 = _e3165;
        let _e3168 = unnamed_1.B_P[73i];
        if (_e3168 < 0.5f) {
            local_33 = 2f;
        } else {
            let _e3172 = unnamed_1.B_P[73i];
            local_33 = floor((_e3172 + 0.5f));
        }
        let _e3175 = local_33;
        gmode = _e3175;
        let _e3176 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3176 > 3.5f));
        let _e3179 = gmode;
        if (_e3179 < 1.5f) {
            local_34 = 0.8f;
        } else {
            let _e3181 = gmode;
            let _e3183 = gmode;
            local_34 = select(1f, 1.6f, ((_e3181 > 2.5f) && (_e3183 < 3.5f)));
        }
        let _e3187 = local_34;
        amul = _e3187;
        let _e3188 = colAmt;
        let _e3192 = gt_1[0u];
        let _e3195 = colAmt;
        let _e3197 = gt_1;
        g3_1 = ((vec3(_e3192) * sqrt((1f - _e3188))) + (_e3197.yzw * sqrt(_e3195)));
        let _e3201 = lum_2;
        let _e3205 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3201))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3205))));
        let _e3210 = g3_1;
        let _e3213 = unnamed_1.B_P[71i];
        let _e3215 = amul;
        let _e3219 = unnamed_5.B_X.dzGrainGain;
        let _e3221 = tw_3;
        let _e3224 = c_20;
        c_20 = (_e3224 + (_e3210 * ((((_e3213 * 0.085f) * _e3215) * _e3219) * _e3221)));
    }
    let _e3226 = c_20;
    res = clamp(_e3226, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3228 = frL;
    frC = clamp(_e3228.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3233 = unnamed_5.B_X.hdr;
    if (_e3233 < 0.5f) {
        let _e3235 = wide;
        let _e3236 = res;
        res = (_e3236 + _e3235);
        let _e3239 = fg.on;
        if _e3239 {
            let _e3240 = res;
            let _e3241 = frC;
            let _e3243 = frL[3u];
            res = mix(_e3240, _e3241, vec3(_e3243));
        }
        let _e3246 = gid;
        let _e3249 = unnamed.TILE;
        let _e3253 = res;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3246) - bitcast<vec2<i32>>(_e3249.xy)), vec4<f32>(_e3253.x, _e3253.y, _e3253.z, 1f));
    }
    let _e3260 = unnamed_5.B_X.hdr;
    if (_e3260 > 0.5f) {
        let _e3263 = res[0u];
        param_640 = _e3263;
        let _e3264 = pcurve_u0028_f1_u003b((&param_640));
        param_641 = 21i;
        let _e3266 = res[1u];
        param_642 = _e3266;
        let _e3267 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_641), (&param_642));
        param_643 = 42i;
        let _e3269 = res[2u];
        param_644 = _e3269;
        let _e3270 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_643), (&param_644));
        pcf = vec3<f32>(_e3264, _e3267, _e3270);
        let _e3273 = res[0u];
        param_645 = _e3273;
        let _e3274 = pcurve_2_u0028_f1_u003b((&param_645));
        let _e3276 = res[1u];
        param_646 = _e3276;
        let _e3277 = pcurve_2_u0028_f1_u003b((&param_646));
        let _e3279 = res[2u];
        param_647 = _e3279;
        let _e3280 = pcurve_2_u0028_f1_u003b((&param_647));
        pcn = vec3<f32>(_e3274, _e3277, _e3280);
        let _e3282 = pcn;
        let _e3283 = pcf;
        let _e3286 = unnamed_5.B_X.lutAmt;
        pc = mix(_e3282, _e3283, vec3(clamp(_e3286, 0f, 1f)));
        let _e3290 = res;
        let _e3293 = unnamed_5.B_X.bodyK;
        let _e3294 = pc;
        let _e3295 = res;
        b_6 = (_e3290 + ((_e3294 - _e3295) * _e3293));
        let _e3299 = res;
        param_648 = _e3299;
        let _e3300 = s2l_u0028_vf3_u003b((&param_648));
        y_6 = dot(_e3300, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3302 = y_6;
        param_649 = _e3302;
        let _e3303 = l2s1_u0028_f1_u003b((&param_649));
        e_10 = _e3303;
        let _e3304 = e_10;
        let _e3307 = unnamed_5.B_X.bodyK;
        let _e3308 = e_10;
        param_650 = _e3308;
        let _e3309 = tcv_u0028_f1_u003b((&param_650));
        let _e3310 = e_10;
        e2_1 = (_e3304 + (_e3307 * (_e3309 - _e3310)));
        let _e3316 = unnamed_5.B_X.bodyK;
        let _e3320 = unnamed_5.B_X.hdrAmt;
        let _e3322 = y_6;
        let _e3327 = unnamed_5.B_X.bodyK;
        let _e3329 = e2_1;
        param_651 = _e3329;
        let _e3330 = gsh_u0028_f1_u003b((&param_651));
        gn = ((((1f - _e3316) * _e3320) * smoothstep(0.3f, 1f, _e3322)) + ((_e3327 * 1.3f) * _e3330));
        let _e3334 = wide0_[0u];
        let _e3336 = wide0_[1u];
        let _e3338 = wide0_[2u];
        lit_1 = smoothstep(0.955f, 0.995f, max(_e3334, max(_e3336, _e3338)));
        let _e3342 = gn;
        let _e3344 = gn;
        let _e3347 = lit_1;
        let _e3352 = unnamed_5.B_X.r6_;
        gn = ((min(_e3342, 0.5f) + (max((_e3344 - 0.5f), 0f) * _e3347)) * (1f - _e3352));
        let _e3355 = b_6;
        let _e3357 = wide;
        b_6 = (clamp(_e3355, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + _e3357);
        let _e3359 = b_6;
        param_652 = _e3359;
        let _e3360 = s2lx_u0028_vf3_u003b((&param_652));
        let _e3361 = gn;
        hdr = (_e3360 * exp2(_e3361));
        let _e3365 = fg.on;
        if _e3365 {
            let _e3366 = b_6;
            let _e3367 = frC;
            let _e3369 = frL[3u];
            b_6 = mix(_e3366, _e3367, vec3(_e3369));
            let _e3372 = hdr;
            let _e3373 = frC;
            param_653 = _e3373;
            let _e3374 = s2l_u0028_vf3_u003b((&param_653));
            let _e3376 = frL[3u];
            hdr = mix(_e3372, _e3374, vec3(_e3376));
        }
        let _e3381 = unnamed_5.B_X.r5_;
        if (_e3381 > 0.5f) {
            let _e3383 = b_6;
            param_654 = _e3383;
            let _e3384 = srgb2p3_u0028_vf3_u003b((&param_654));
            b_6 = _e3384;
        }
        let _e3385 = gid;
        let _e3388 = unnamed.TILE;
        let _e3392 = b_6;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e3385) - bitcast<vec2<i32>>(_e3388.xy)), vec4<f32>(_e3392.x, _e3392.y, _e3392.z, 1f));
        let _e3397 = gid;
        let _e3400 = unnamed.TILE;
        let _e3404 = hdr;
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e3397) - bitcast<vec2<i32>>(_e3400.xy)), vec4<f32>(_e3404.x, _e3404.y, _e3404.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
