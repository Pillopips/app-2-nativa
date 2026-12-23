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
    let _e590 = (*a);
    let _e591 = (*b);
    let _e592 = (*c);
    return select(_e590, _e591, _e592);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e589 = (*a_1);
    let _e590 = (*b_1);
    return (_e589 <= _e590);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e595 = (*c_1);
    lo = (_e595 / vec3(12.92f));
    let _e598 = (*c_1);
    hi = pow(((max(_e598, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e605 = (*c_1);
    param = _e605;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e606 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e607 = hi;
    param_2 = _e607;
    let _e608 = lo;
    param_3 = _e608;
    param_4 = _e606;
    let _e609 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e609;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e589 = (*c_2);
    let _e591 = (*c_2);
    param_5 = abs(_e591);
    let _e593 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e589) * _e593);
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
        let _e596 = i;
        if (_e596 < 12i) {
            let _e598 = (*e);
            let _e599 = i;
            indexable = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
            let _e601 = indexable[_e599];
            if (_e598 <= _e601) {
                let _e603 = i;
                indexable_1 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e606 = indexable_1[(_e603 - 1i)];
                let _e607 = i;
                indexable_2 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e609 = indexable_2[_e607];
                let _e610 = i;
                indexable_3 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e613 = indexable_3[(_e610 - 1i)];
                let _e615 = (*e);
                let _e616 = i;
                indexable_4 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e619 = indexable_4[(_e616 - 1i)];
                let _e622 = i;
                indexable_5 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e624 = indexable_5[_e622];
                let _e625 = i;
                indexable_6 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e628 = indexable_6[(_e625 - 1i)];
                return (_e606 + (((_e609 - _e613) * (_e615 - _e619)) / (_e624 - _e628)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e632 = i;
            i = (_e632 + 1i);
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

    let _e597 = (*e_1);
    x = (_e597 * 255f);
    i_1 = 1i;
    loop {
        let _e599 = i_1;
        if (_e599 < 21i) {
            let _e601 = x;
            let _e602 = i_1;
            indexable_7 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e604 = indexable_7[_e602];
            if (_e601 <= _e604) {
                let _e606 = i_1;
                indexable_8 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e609 = indexable_8[(_e606 - 1i)];
                let _e610 = i_1;
                indexable_9 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e612 = indexable_9[_e610];
                let _e613 = i_1;
                indexable_10 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e616 = indexable_10[(_e613 - 1i)];
                let _e618 = x;
                let _e619 = i_1;
                indexable_11 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e622 = indexable_11[(_e619 - 1i)];
                let _e625 = i_1;
                indexable_12 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e627 = indexable_12[_e625];
                let _e628 = i_1;
                indexable_13 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e631 = indexable_13[(_e628 - 1i)];
                return ((_e609 + (((_e612 - _e616) * (_e618 - _e622)) / (_e627 - _e631))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e636 = i_1;
            i_1 = (_e636 + 1i);
        }
    }
    return 0.98039216f;
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e589 = (*v);
    if (_e589 <= 0.0031308f) {
        let _e591 = (*v);
        local = (_e591 * 12.92f);
    } else {
        let _e593 = (*v);
        local = ((1.055f * pow(_e593, 0.41666666f)) - 0.055f);
    }
    let _e597 = local;
    return _e597;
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

    let _e597 = (*e_2);
    x_1 = (_e597 * 255f);
    i_2 = 1i;
    loop {
        let _e599 = i_2;
        if (_e599 < 21i) {
            let _e601 = x_1;
            let _e602 = i_2;
            indexable_14 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e604 = indexable_14[_e602];
            if (_e601 <= _e604) {
                let _e606 = i_2;
                indexable_15 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e609 = indexable_15[(_e606 - 1i)];
                let _e610 = i_2;
                indexable_16 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e612 = indexable_16[_e610];
                let _e613 = i_2;
                indexable_17 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e616 = indexable_17[(_e613 - 1i)];
                let _e618 = x_1;
                let _e619 = i_2;
                indexable_18 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e622 = indexable_18[(_e619 - 1i)];
                let _e625 = i_2;
                indexable_19 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e627 = indexable_19[_e625];
                let _e628 = i_2;
                indexable_20 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e631 = indexable_20[(_e628 - 1i)];
                return ((_e609 + (((_e612 - _e616) * (_e618 - _e622)) / (_e627 - _e631))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e636 = i_2;
            i_2 = (_e636 + 1i);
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

    let _e595 = (*e_3);
    x_2 = (_e595 * 255f);
    i_3 = 1i;
    loop {
        let _e597 = i_3;
        if (_e597 < 21i) {
            let _e599 = x_2;
            let _e600 = i_3;
            indexable_21 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e602 = indexable_21[_e600];
            if (_e599 <= _e602) {
                let _e604 = (*_ix_T);
                let _e605 = i_3;
                let _e610 = unnamed_4.B_HB[(_e604 + (_e605 - 1i))];
                let _e611 = (*_ix_T);
                let _e612 = i_3;
                let _e616 = unnamed_4.B_HB[(_e611 + _e612)];
                let _e617 = (*_ix_T);
                let _e618 = i_3;
                let _e623 = unnamed_4.B_HB[(_e617 + (_e618 - 1i))];
                let _e625 = x_2;
                let _e626 = i_3;
                indexable_22 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e629 = indexable_22[(_e626 - 1i)];
                let _e632 = i_3;
                indexable_23 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e634 = indexable_23[_e632];
                let _e635 = i_3;
                indexable_24 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e638 = indexable_24[(_e635 - 1i)];
                return ((_e610 + (((_e616 - _e623) * (_e625 - _e629)) / (_e634 - _e638))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e643 = i_3;
            i_3 = (_e643 + 1i);
        }
    }
    let _e645 = (*_ix_T);
    let _e649 = unnamed_4.B_HB[(_e645 + 20i)];
    return (_e649 / 255f);
}

fn pcurve_u0028_f1_u003b(e_4: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var i_4: i32;
    var indexable_25: array<f32, 21>;
    var indexable_26: array<f32, 21>;
    var indexable_27: array<f32, 21>;
    var indexable_28: array<f32, 21>;

    let _e594 = (*e_4);
    x_3 = (_e594 * 255f);
    i_4 = 1i;
    loop {
        let _e596 = i_4;
        if (_e596 < 21i) {
            let _e598 = x_3;
            let _e599 = i_4;
            indexable_25 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e601 = indexable_25[_e599];
            if (_e598 <= _e601) {
                let _e603 = i_4;
                let _e607 = unnamed_4.B_HB[(_e603 - 1i)];
                let _e608 = i_4;
                let _e611 = unnamed_4.B_HB[_e608];
                let _e612 = i_4;
                let _e616 = unnamed_4.B_HB[(_e612 - 1i)];
                let _e618 = x_3;
                let _e619 = i_4;
                indexable_26 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e622 = indexable_26[(_e619 - 1i)];
                let _e625 = i_4;
                indexable_27 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e627 = indexable_27[_e625];
                let _e628 = i_4;
                indexable_28 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e631 = indexable_28[(_e628 - 1i)];
                return ((_e607 + (((_e611 - _e616) * (_e618 - _e622)) / (_e627 - _e631))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e636 = i_4;
            i_4 = (_e636 + 1i);
        }
    }
    let _e640 = unnamed_4.B_HB[20i];
    return (_e640 / 255f);
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_3: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e590 = (*a_2);
    let _e591 = (*b_2);
    let _e592 = (*c_3);
    return select(_e590, _e591, _e592);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e589 = (*a_3);
    let _e590 = (*b_3);
    return (_e589 >= _e590);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<bool>;

    let _e597 = (*uv);
    let _e598 = (*cell);
    f = (_e597 - _e598);
    let _e600 = (*cell);
    let _e602 = (*cell);
    let _e604 = (*cell);
    let _e606 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e600, vec2<f32>(127.1f, 311.7f)), dot(_e602, vec2<f32>(269.5f, 183.3f)), dot(_e604, vec2<f32>(419.2f, 371.9f)), dot(_e606, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e612 = f;
    let _e613 = f;
    let _e616 = h;
    param_6 = _e616.xy;
    param_7 = vec2<f32>(0.5f, 0.5f);
    let _e618 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_6), (&param_7));
    param_8 = vec2<f32>(0f, 0f);
    param_9 = vec2<f32>(1f, 1f);
    param_10 = _e618;
    let _e619 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_8), (&param_9), (&param_10));
    let _e621 = h;
    f = (mix(_e612, (vec2(1f) - _e613), _e619) + _e621.zw);
    let _e624 = f;
    let _e625 = (*lod);
    let _e626 = textureSampleLevel(T_dzGrainT, sGrain, _e624, _e625);
    return _e626;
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

    let _e614 = (*uv_1);
    cell_1 = floor(_e614);
    let _e616 = (*uv_1);
    let _e617 = cell_1;
    f_1 = (_e616 - _e617);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e620 = f_1[0u];
    if (_e620 < 0.07f) {
        nb[0u] = -1f;
        let _e624 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e624 / 0.07f)));
    } else {
        let _e630 = f_1[0u];
        if (_e630 > 0.93f) {
            nb[0u] = 1f;
            let _e634 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e634) / 0.07f)));
        }
    }
    let _e641 = f_1[1u];
    if (_e641 < 0.07f) {
        nb[1u] = -1f;
        let _e645 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e645 / 0.07f)));
    } else {
        let _e651 = f_1[1u];
        if (_e651 > 0.93f) {
            nb[1u] = 1f;
            let _e655 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e655) / 0.07f)));
        }
    }
    let _e661 = w1_;
    let _e662 = w1_;
    let _e664 = w1_;
    w1_ = ((_e661 * _e662) * (vec2(3f) - (_e664 * 2f)));
    let _e670 = w1_[0u];
    let _e672 = w1_[1u];
    if ((_e670 + _e672) == 0f) {
        let _e675 = (*uv_1);
        param_11 = _e675;
        let _e676 = cell_1;
        param_12 = _e676;
        let _e677 = (*lod_1);
        param_13 = _e677;
        let _e678 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        return _e678;
    }
    let _e679 = w1_;
    w0_ = (vec2(1f) - _e679);
    let _e683 = w0_[0u];
    let _e685 = w0_[1u];
    wa = (_e683 * _e685);
    let _e688 = w1_[0u];
    let _e690 = w0_[1u];
    wb = (_e688 * _e690);
    let _e693 = w0_[0u];
    let _e695 = w1_[1u];
    wc = (_e693 * _e695);
    let _e698 = w1_[0u];
    let _e700 = w1_[1u];
    wd = (_e698 * _e700);
    let _e702 = wa;
    let _e703 = (*uv_1);
    param_14 = _e703;
    let _e704 = cell_1;
    param_15 = _e704;
    let _e705 = (*lod_1);
    param_16 = _e705;
    let _e706 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    r = (_e706 * _e702);
    let _e708 = wb;
    if (_e708 > 0f) {
        let _e710 = wb;
        let _e711 = cell_1;
        let _e713 = nb[0u];
        let _e716 = (*uv_1);
        param_17 = _e716;
        param_18 = (_e711 + vec2<f32>(_e713, 0f));
        let _e717 = (*lod_1);
        param_19 = _e717;
        let _e718 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e720 = r;
        r = (_e720 + (_e718 * _e710));
    }
    let _e722 = wc;
    if (_e722 > 0f) {
        let _e724 = wc;
        let _e725 = cell_1;
        let _e727 = nb[1u];
        let _e730 = (*uv_1);
        param_20 = _e730;
        param_21 = (_e725 + vec2<f32>(0f, _e727));
        let _e731 = (*lod_1);
        param_22 = _e731;
        let _e732 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
        let _e734 = r;
        r = (_e734 + (_e732 * _e724));
    }
    let _e736 = wd;
    if (_e736 > 0f) {
        let _e738 = wd;
        let _e739 = cell_1;
        let _e740 = nb;
        let _e742 = (*uv_1);
        param_23 = _e742;
        param_24 = (_e739 + _e740);
        let _e743 = (*lod_1);
        param_25 = _e743;
        let _e744 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
        let _e746 = r;
        r = (_e746 + (_e744 * _e738));
    }
    let _e748 = r;
    let _e749 = wa;
    let _e750 = wa;
    let _e752 = wb;
    let _e753 = wb;
    let _e756 = wc;
    let _e757 = wc;
    let _e760 = wd;
    let _e761 = wd;
    return (_e748 * inverseSqrt(((((_e749 * _e750) + (_e752 * _e753)) + (_e756 * _e757)) + (_e760 * _e761))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e594 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e594));
    let _e597 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e597);
    let _e599 = ws;
    let _e601 = wh;
    wm = max(((1f - _e599) - _e601), 0f);
    let _e604 = (*gs);
    let _e605 = ws;
    let _e607 = (*gm);
    let _e608 = wm;
    let _e611 = (*gh);
    let _e612 = wh;
    return (((_e604 * _e605) + (_e607 * _e608)) + (_e611 * _e612));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_4: f32;
    var i_5: i32;
    var indexable_29: array<f32, 33>;
    var indexable_30: array<f32, 33>;

    let _e592 = (*l_1);
    x_4 = (clamp(_e592, 0f, 1f) * 32f);
    let _e595 = x_4;
    i_5 = i32(min(floor(_e595), 31f));
    let _e599 = i_5;
    indexable_29 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e601 = indexable_29[_e599];
    let _e602 = i_5;
    indexable_30 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e605 = indexable_30[(_e602 + 1i)];
    let _e606 = x_4;
    let _e607 = i_5;
    return mix(_e601, _e605, (_e606 - f32(_e607)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<bool>;

    let _e597 = (*uv_2);
    let _e598 = (*cell_2);
    f_2 = (_e597 - _e598);
    let _e600 = (*cell_2);
    let _e602 = (*cell_2);
    let _e604 = (*cell_2);
    let _e606 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e600, vec2<f32>(127.1f, 311.7f)), dot(_e602, vec2<f32>(269.5f, 183.3f)), dot(_e604, vec2<f32>(419.2f, 371.9f)), dot(_e606, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e612 = f_2;
    let _e613 = f_2;
    let _e616 = h_1;
    param_26 = _e616.xy;
    param_27 = vec2<f32>(0.5f, 0.5f);
    let _e618 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_26), (&param_27));
    param_28 = vec2<f32>(0f, 0f);
    param_29 = vec2<f32>(1f, 1f);
    param_30 = _e618;
    let _e619 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_28), (&param_29), (&param_30));
    let _e621 = h_1;
    f_2 = (mix(_e612, (vec2(1f) - _e613), _e619) + _e621.zw);
    let _e624 = f_2;
    let _e625 = (*lod_2);
    let _e626 = textureSampleLevel(T_grainT, sGrain, _e624, _e625);
    return _e626;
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

    let _e614 = (*uv_3);
    cell_3 = floor(_e614);
    let _e616 = (*uv_3);
    let _e617 = cell_3;
    f_3 = (_e616 - _e617);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e620 = f_3[0u];
    if (_e620 < 0.07f) {
        nb_1[0u] = -1f;
        let _e624 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e624 / 0.07f)));
    } else {
        let _e630 = f_3[0u];
        if (_e630 > 0.93f) {
            nb_1[0u] = 1f;
            let _e634 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e634) / 0.07f)));
        }
    }
    let _e641 = f_3[1u];
    if (_e641 < 0.07f) {
        nb_1[1u] = -1f;
        let _e645 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e645 / 0.07f)));
    } else {
        let _e651 = f_3[1u];
        if (_e651 > 0.93f) {
            nb_1[1u] = 1f;
            let _e655 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e655) / 0.07f)));
        }
    }
    let _e661 = w1_1;
    let _e662 = w1_1;
    let _e664 = w1_1;
    w1_1 = ((_e661 * _e662) * (vec2(3f) - (_e664 * 2f)));
    let _e670 = w1_1[0u];
    let _e672 = w1_1[1u];
    if ((_e670 + _e672) == 0f) {
        let _e675 = (*uv_3);
        param_31 = _e675;
        let _e676 = cell_3;
        param_32 = _e676;
        let _e677 = (*lod_3);
        param_33 = _e677;
        let _e678 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        return _e678;
    }
    let _e679 = w1_1;
    w0_1 = (vec2(1f) - _e679);
    let _e683 = w0_1[0u];
    let _e685 = w0_1[1u];
    wa_1 = (_e683 * _e685);
    let _e688 = w1_1[0u];
    let _e690 = w0_1[1u];
    wb_1 = (_e688 * _e690);
    let _e693 = w0_1[0u];
    let _e695 = w1_1[1u];
    wc_1 = (_e693 * _e695);
    let _e698 = w1_1[0u];
    let _e700 = w1_1[1u];
    wd_1 = (_e698 * _e700);
    let _e702 = wa_1;
    let _e703 = (*uv_3);
    param_34 = _e703;
    let _e704 = cell_3;
    param_35 = _e704;
    let _e705 = (*lod_3);
    param_36 = _e705;
    let _e706 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    r_1 = (_e706 * _e702);
    let _e708 = wb_1;
    if (_e708 > 0f) {
        let _e710 = wb_1;
        let _e711 = cell_3;
        let _e713 = nb_1[0u];
        let _e716 = (*uv_3);
        param_37 = _e716;
        param_38 = (_e711 + vec2<f32>(_e713, 0f));
        let _e717 = (*lod_3);
        param_39 = _e717;
        let _e718 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e720 = r_1;
        r_1 = (_e720 + (_e718 * _e710));
    }
    let _e722 = wc_1;
    if (_e722 > 0f) {
        let _e724 = wc_1;
        let _e725 = cell_3;
        let _e727 = nb_1[1u];
        let _e730 = (*uv_3);
        param_40 = _e730;
        param_41 = (_e725 + vec2<f32>(0f, _e727));
        let _e731 = (*lod_3);
        param_42 = _e731;
        let _e732 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
        let _e734 = r_1;
        r_1 = (_e734 + (_e732 * _e724));
    }
    let _e736 = wd_1;
    if (_e736 > 0f) {
        let _e738 = wd_1;
        let _e739 = cell_3;
        let _e740 = nb_1;
        let _e742 = (*uv_3);
        param_43 = _e742;
        param_44 = (_e739 + _e740);
        let _e743 = (*lod_3);
        param_45 = _e743;
        let _e744 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
        let _e746 = r_1;
        r_1 = (_e746 + (_e744 * _e738));
    }
    let _e748 = r_1;
    let _e749 = wa_1;
    let _e750 = wa_1;
    let _e752 = wb_1;
    let _e753 = wb_1;
    let _e756 = wc_1;
    let _e757 = wc_1;
    let _e760 = wd_1;
    let _e761 = wd_1;
    return (_e748 * inverseSqrt(((((_e749 * _e750) + (_e752 * _e753)) + (_e756 * _e757)) + (_e760 * _e761))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T_1: ptr<function, i32>, v_1: ptr<function, f32>) -> f32 {
    var x_5: f32;
    var i_6: i32;

    let _e591 = (*v_1);
    x_5 = (clamp(_e591, 0f, 1f) * 255f);
    let _e594 = x_5;
    i_6 = i32(min(floor(_e594), 254f));
    let _e598 = (*_ix_T_1);
    let _e599 = i_6;
    let _e603 = unnamed_3.B_CRV[(_e598 + _e599)];
    let _e604 = (*_ix_T_1);
    let _e605 = i_6;
    let _e610 = unnamed_3.B_CRV[(_e604 + (_e605 + 1i))];
    let _e611 = x_5;
    let _e612 = i_6;
    return mix(_e603, _e610, (_e611 - f32(_e612)));
}

fn tbl_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var x_6: f32;
    var i_7: i32;

    let _e590 = (*v_2);
    x_6 = (clamp(_e590, 0f, 1f) * 255f);
    let _e593 = x_6;
    i_7 = i32(min(floor(_e593), 254f));
    let _e597 = i_7;
    let _e600 = unnamed_3.B_CRV[_e597];
    let _e601 = i_7;
    let _e605 = unnamed_3.B_CRV[(_e601 + 1i)];
    let _e606 = x_6;
    let _e607 = i_7;
    return mix(_e600, _e605, (_e606 - f32(_e607)));
}

fn hsv2rgb_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e591 = (*c_4)[0u];
    let _e593 = K;
    let _e599 = K[3u];
    p = abs(((fract((vec3(_e591) + _e593.xyz)) * 6f) - vec3(_e599)));
    let _e604 = (*c_4)[2u];
    let _e606 = K[0u];
    let _e608 = p;
    let _e610 = K[0u];
    let _e615 = (*c_4)[1u];
    return (mix(vec3(_e606), clamp((_e608 - vec3(_e610)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e615)) * _e604);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_4: f32;
    var m: f32;

    let _e591 = (*h_2);
    let _e593 = (*center);
    a_4 = (((_e591 * 360f) - _e593) + 180f);
    let _e596 = a_4;
    let _e597 = a_4;
    m = (_e596 - (360f * floor((_e597 / 360f))));
    let _e602 = m;
    return abs((_e602 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_46: f32;
    var param_47: f32;

    let _e595 = (*hue);
    param_46 = _e595;
    let _e596 = (*cen);
    param_47 = _e596;
    let _e597 = hueDist_u0028_f1_u003b_f1_u003b((&param_46), (&param_47));
    w = max((1f - (_e597 / 40f)), 0f);
    let _e601 = w;
    let _e602 = w;
    let _e604 = w;
    w = ((_e601 * _e602) * (3f - (2f * _e604)));
    let _e608 = w;
    let _e609 = (*dh);
    let _e610 = (*ds);
    let _e611 = (*dl);
    return (vec3<f32>(_e609, _e610, _e611) * _e608);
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
    let _e596 = (*c_5)[1u];
    let _e598 = (*c_5)[2u];
    if (_e596 >= _e598) {
        let _e601 = (*c_5)[1u];
        let _e603 = (*c_5)[2u];
        let _e605 = K_1[0u];
        let _e607 = K_1[1u];
        local_1 = vec4<f32>(_e601, _e603, _e605, _e607);
    } else {
        let _e610 = (*c_5)[2u];
        let _e612 = (*c_5)[1u];
        let _e614 = K_1[3u];
        let _e616 = K_1[2u];
        local_1 = vec4<f32>(_e610, _e612, _e614, _e616);
    }
    let _e618 = local_1;
    p_1 = _e618;
    let _e620 = (*c_5)[0u];
    let _e622 = p_1[0u];
    if (_e620 >= _e622) {
        let _e625 = (*c_5)[0u];
        let _e627 = p_1[1u];
        let _e629 = p_1[2u];
        let _e631 = p_1[0u];
        local_2 = vec4<f32>(_e625, _e627, _e629, _e631);
    } else {
        let _e634 = p_1[0u];
        let _e636 = p_1[1u];
        let _e638 = p_1[3u];
        let _e640 = (*c_5)[0u];
        local_2 = vec4<f32>(_e634, _e636, _e638, _e640);
    }
    let _e642 = local_2;
    q = _e642;
    let _e644 = q[0u];
    let _e646 = q[3u];
    let _e648 = q[1u];
    d = (_e644 - min(_e646, _e648));
    e_5 = 0.0000000001f;
    let _e652 = q[2u];
    let _e654 = q[3u];
    let _e656 = q[1u];
    let _e658 = d;
    let _e660 = e_5;
    let _e665 = d;
    let _e667 = q[0u];
    let _e668 = e_5;
    let _e672 = q[0u];
    return vec3<f32>(abs((_e652 + ((_e654 - _e656) / ((6f * _e658) + _e660)))), (_e665 / (_e667 + _e668)), _e672);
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

    let _e601 = (*rgbIn);
    rgb = clamp(_e601, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e603 = rgb;
    y = dot(_e603, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e606 = rgb[2u];
    let _e607 = y;
    let _e611 = rgb[0u];
    let _e612 = y;
    cc = vec2<f32>(((_e606 - _e607) * 0.564f), ((_e611 - _e612) * 0.713f));
    let _e616 = cc;
    let _e618 = (*skinRange);
    q_1 = ((_e616 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e618)));
    let _e622 = q_1;
    e_6 = (1f - smoothstep(0.75f, 1.25f, length(_e622)));
    let _e627 = rgb[0u];
    let _e629 = rgb[1u];
    let _e631 = rgb[2u];
    mx = max(_e627, max(_e629, _e631));
    let _e635 = rgb[0u];
    let _e637 = rgb[1u];
    let _e639 = rgb[2u];
    mn = min(_e635, min(_e637, _e639));
    let _e642 = mx;
    let _e643 = mn;
    let _e645 = mx;
    sat = ((_e642 - _e643) / max(_e645, 0.001f));
    let _e648 = sat;
    let _e650 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e648) * (1f - smoothstep(0.52f, 0.7f, _e650)));
    let _e655 = rgb[1u];
    let _e657 = rgb[2u];
    let _e660 = rgb[0u];
    let _e662 = rgb[2u];
    hr = ((_e655 - _e657) / max((_e660 - _e662), 0.001f));
    let _e666 = hr;
    let _e668 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e666) * (1f - smoothstep(0.52f, 0.66f, _e668)));
    let _e673 = rgb[0u];
    let _e675 = rgb[1u];
    let _e679 = rgb[1u];
    let _e681 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e673 - _e675)) * smoothstep(-0.01f, 0.04f, (_e679 - _e681)));
    let _e685 = e_6;
    let _e686 = sw;
    let _e688 = hw;
    let _e690 = ord;
    return (((_e685 * _e686) * _e688) * _e690);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e596 = (*lod_4);
    let _e599 = (*size);
    o = (vec2((exp2(_e596) * 0.6f)) / _e599);
    let _e602 = (*lod_4);
    let _e603 = (*blurScale);
    l_2 = max((_e602 - _e603), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e606 = (*uv_4);
    let _e607 = l_2;
    let _e608 = textureSampleLevel(T_blurT, sLin, _e606, _e607);
    let _e610 = z;
    let _e611 = u;
    s = (clamp(_e608.xyz, _e610, _e611) * 0.4f);
    let _e614 = (*uv_4);
    let _e616 = o[0u];
    let _e619 = l_2;
    let _e620 = textureSampleLevel(T_blurT, sLin, (_e614 + vec2<f32>(_e616, 0f)), _e619);
    let _e622 = z;
    let _e623 = u;
    let _e626 = s;
    s = (_e626 + (clamp(_e620.xyz, _e622, _e623) * 0.15f));
    let _e628 = (*uv_4);
    let _e630 = o[0u];
    let _e633 = l_2;
    let _e634 = textureSampleLevel(T_blurT, sLin, (_e628 - vec2<f32>(_e630, 0f)), _e633);
    let _e636 = z;
    let _e637 = u;
    let _e640 = s;
    s = (_e640 + (clamp(_e634.xyz, _e636, _e637) * 0.15f));
    let _e642 = (*uv_4);
    let _e644 = o[1u];
    let _e647 = l_2;
    let _e648 = textureSampleLevel(T_blurT, sLin, (_e642 + vec2<f32>(0f, _e644)), _e647);
    let _e650 = z;
    let _e651 = u;
    let _e654 = s;
    s = (_e654 + (clamp(_e648.xyz, _e650, _e651) * 0.15f));
    let _e656 = (*uv_4);
    let _e658 = o[1u];
    let _e661 = l_2;
    let _e662 = textureSampleLevel(T_blurT, sLin, (_e656 - vec2<f32>(0f, _e658)), _e661);
    let _e664 = z;
    let _e665 = u;
    let _e668 = s;
    s = (_e668 + (clamp(_e662.xyz, _e664, _e665) * 0.15f));
    let _e670 = s;
    return _e670;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_48: vec3<f32>;
    var param_49: f32;

    let _e592 = (*rgb_1);
    y_1 = dot(clamp(_e592, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e595 = (*rgb_1);
    param_48 = _e595;
    let _e596 = (*skinRange_1);
    param_49 = _e596;
    let _e597 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_48), (&param_49));
    let _e598 = y_1;
    let _e601 = y_1;
    return ((_e597 * smoothstep(0.07f, 0.2f, _e598)) * (1f - smoothstep(0.93f, 1f, _e601)));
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

    let _e615 = unnamed_1.B_P[12i];
    let _e617 = (abs(_e615) > 0.001f);
    phi_6682_ = _e617;
    if _e617 {
        let _e618 = (*skinGain);
        let _e620 = (*skinReg);
        phi_6682_ = ((_e618 > 0f) || (_e620 > 0.5f));
    }
    let _e624 = phi_6682_;
    if !(_e624) {
        let _e626 = (*c_6);
        return _e626;
    }
    let _e629 = unnamed_1.B_P[13i];
    rng = _e629;
    let _e630 = (*c_6);
    param_50 = _e630;
    let _e631 = rng;
    param_51 = _e631;
    let _e632 = skinMask_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
    sk = _e632;
    let _e633 = (*skinReg);
    if (_e633 > 0.5f) {
        let _e635 = (*regMask);
        let _e637 = sk;
        sk = (_e637 * smoothstep(0.08f, 0.55f, _e635));
    } else {
        let _e639 = (*skinGain);
        let _e640 = sk;
        sk = (_e640 * _e639);
    }
    let _e642 = sk;
    let _e644 = (*skinReg);
    if ((_e642 > 0f) && (_e644 < 0.5f)) {
        let _e648 = (*size_1)[0u];
        let _e650 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e648, _e650) * 0.008f)), 2f, 8f);
        let _e655 = (*uv_5);
        param_52 = _e655;
        let _e656 = lod_5;
        param_53 = _e656;
        let _e657 = (*size_1);
        param_54 = _e657;
        let _e658 = (*blurScale_1);
        param_55 = _e658;
        let _e659 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_52), (&param_53), (&param_54), (&param_55));
        param_56 = _e659;
        let _e660 = rng;
        param_57 = _e660;
        let _e661 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_56), (&param_57));
        let _e663 = sk;
        sk = (_e663 * smoothstep(0.03f, 0.4f, _e661));
    }
    let _e665 = sk;
    if (_e665 > 0f) {
        let _e667 = (*c_6);
        yy = dot(_e667, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e669 = (*c_6);
        I = dot(_e669, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e671 = (*c_6);
        Q = dot(_e671, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e675 = unnamed_1.B_P[12i];
        let _e678 = sk;
        ang = ((-(_e675) * 0.32f) * _e678);
        let _e680 = ang;
        ca = cos(_e680);
        let _e682 = ang;
        sa = sin(_e682);
        let _e684 = I;
        let _e685 = ca;
        let _e687 = Q;
        let _e688 = sa;
        I2_ = ((_e684 * _e685) - (_e687 * _e688));
        let _e691 = I;
        let _e692 = sa;
        let _e694 = Q;
        let _e695 = ca;
        Q2_ = ((_e691 * _e692) + (_e694 * _e695));
        let _e698 = yy;
        let _e699 = I2_;
        let _e702 = Q2_;
        let _e705 = yy;
        let _e706 = I2_;
        let _e709 = Q2_;
        let _e712 = yy;
        let _e713 = I2_;
        let _e716 = Q2_;
        (*c_6) = max(vec3<f32>(((_e698 + (0.956f * _e699)) + (0.621f * _e702)), ((_e705 - (0.272f * _e706)) - (0.647f * _e709)), ((_e712 - (1.106f * _e713)) + (1.703f * _e716))), vec3<f32>(0f, 0f, 0f));
    }
    let _e721 = (*c_6);
    return _e721;
}

fn hue2rgb_u0028_f1_u003b(h_3: ptr<function, f32>) -> vec3<f32> {
    var p_2: vec3<f32>;

    let _e589 = (*h_3);
    p_2 = (abs(((fract((vec3(_e589) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e599 = p_2;
    return clamp(_e599, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_5: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e589 = (*a_5);
    let _e590 = (*b_4);
    return (_e589 >= _e590);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e588 = (*c_7);
    return pow(max(_e588, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_7: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_6: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e594 = (*x_7)[0u];
    let _e596 = (*x_7)[1u];
    let _e598 = (*x_7)[2u];
    m_1 = max(_e594, max(_e596, _e598));
    let _e601 = m_1;
    let _e602 = (*knee);
    if (_e601 <= _e602) {
        let _e604 = (*x_7);
        return _e604;
    }
    let _e605 = (*knee);
    a_6 = max((1f - _e605), 0.001f);
    let _e608 = (*knee);
    let _e609 = a_6;
    let _e610 = m_1;
    let _e611 = (*knee);
    let _e613 = a_6;
    m2_ = (_e608 + (_e609 * tanh(((_e610 - _e611) / _e613))));
    let _e618 = (*x_7);
    let _e619 = m2_;
    let _e620 = m_1;
    y_2 = (_e618 * (_e619 / _e620));
    let _e623 = y_2;
    let _e624 = m2_;
    let _e626 = m_1;
    return mix(_e623, vec3(_e624), vec3(smoothstep(1f, 2.2f, _e626)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e588 = (*c_8);
    return pow(max(_e588, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_58: f32;

    let _e591 = (*hueDeg);
    param_58 = fract((_e591 / 360f));
    let _e594 = hue2rgb_u0028_f1_u003b((&param_58));
    col = _e594;
    let _e595 = col;
    let _e597 = col;
    let _e598 = (*L);
    col = mix((_e595 * vec3<f32>(1f, 0.55f, 0.45f)), _e597, vec3(smoothstep(0.05f, 0.6f, _e598)));
    let _e602 = col;
    let _e603 = (*L);
    return mix(_e602, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e603))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e590 = (*p_3)[0u];
    let _e592 = (*p_3)[1u];
    let _e594 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e590, _e592, _e594) * 0.1031f));
    let _e598 = p3_;
    let _e599 = p3_;
    let _e604 = p3_;
    p3_ = (_e604 + vec3(dot(_e598, (_e599.yzx + vec3(33.33f)))));
    let _e608 = p3_[0u];
    let _e610 = p3_[1u];
    let _e613 = p3_[2u];
    return fract(((_e608 + _e610) * _e613));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_59: vec2<f32>;

    let _e590 = (*c_9);
    let _e591 = (*seed);
    param_59 = (_e590 + vec2(_e591));
    let _e594 = dl_hash12_u0028_vf2_u003b((&param_59));
    return ((_e594 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e589 = (*d_1);
    let _e590 = (*d_1);
    t = max(0f, (1f - ((_e589 * _e590) * 0.25f)));
    let _e595 = t;
    let _e596 = t;
    return (_e595 * _e596);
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

    let _e607 = (*p_4);
    i_8 = floor(_e607);
    let _e609 = (*p_4);
    let _e610 = i_8;
    f_4 = (_e609 - _e610);
    let _e612 = (*sigma);
    let _e614 = (*sigma);
    inv = (1f / ((2f * _e612) * _e614));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e617 = k;
        if (_e617 < 4i) {
            let _e620 = f_4[0u];
            let _e621 = k;
            dx = (_e620 - f32((_e621 - 1i)));
            let _e626 = f_4[1u];
            let _e627 = k;
            dy = (_e626 - f32((_e627 - 1i)));
            let _e631 = k;
            let _e632 = dx;
            let _e634 = dx;
            let _e636 = inv;
            let _e639 = dx;
            param_60 = _e639;
            let _e640 = dl_win_u0028_f1_u003b((&param_60));
            wx[_e631] = (exp(((-(_e632) * _e634) * _e636)) * _e640);
            let _e643 = k;
            let _e644 = dy;
            let _e646 = dy;
            let _e648 = inv;
            let _e651 = dy;
            param_61 = _e651;
            let _e652 = dl_win_u0028_f1_u003b((&param_61));
            wy[_e643] = (exp(((-(_e644) * _e646) * _e648)) * _e652);
            let _e655 = k;
            let _e657 = wx[_e655];
            let _e658 = k;
            let _e660 = wx[_e658];
            let _e662 = nx;
            nx = (_e662 + (_e657 * _e660));
            let _e664 = k;
            let _e666 = wy[_e664];
            let _e667 = k;
            let _e669 = wy[_e667];
            let _e671 = ny;
            ny = (_e671 + (_e666 * _e669));
            continue;
        } else {
            break;
        }
        continuing {
            let _e673 = k;
            k = (_e673 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e675 = y_3;
        if (_e675 < 4i) {
            x_8 = 0i;
            loop {
                let _e677 = x_8;
                if (_e677 < 4i) {
                    let _e679 = x_8;
                    let _e681 = wx[_e679];
                    let _e682 = y_3;
                    let _e684 = wy[_e682];
                    let _e686 = i_8;
                    let _e687 = x_8;
                    let _e690 = y_3;
                    param_62 = (_e686 + vec2<f32>(f32((_e687 - 1i)), f32((_e690 - 1i))));
                    let _e695 = (*seed_1);
                    param_63 = _e695;
                    let _e696 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_62), (&param_63));
                    let _e698 = acc;
                    acc = (_e698 + ((_e681 * _e684) * _e696));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e700 = x_8;
                    x_8 = (_e700 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e702 = y_3;
            y_3 = (_e702 + 1i);
        }
    }
    let _e704 = acc;
    let _e705 = nx;
    let _e706 = ny;
    return (_e704 / sqrt((_e705 * _e706)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_64: vec2<f32>;

    let _e590 = (*s_1);
    let _e592 = (*k_1);
    let _e595 = (*s_1);
    let _e597 = (*k_1);
    param_64 = vec2<f32>(((_e590 * 12.9898f) + (_e592 * 78.233f)), ((_e595 * 3.1731f) + (_e597 * 5.7131f)));
    let _e601 = dl_hash12_u0028_vf2_u003b((&param_64));
    return _e601;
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

    let _e752 = (*fuvDown)[0u];
    let _e754 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e752, (1f - _e754));
    let _e758 = (*outSize)[0u];
    let _e760 = (*outSize)[1u];
    mx_1 = max(_e758, _e760);
    let _e762 = (*leakSeed);
    if (_e762 > 0.5f) {
        let _e764 = (*leakSeed);
        param_65 = _e764;
        param_66 = 91f;
        let _e765 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_65), (&param_66));
        let _e766 = (*leakSeed);
        param_67 = _e766;
        param_68 = 92f;
        let _e767 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_67), (&param_68));
        local_3 = (vec2<f32>(_e765, _e767) * 60f);
    } else {
        local_3 = vec2<f32>(0f, 0f);
    }
    let _e770 = local_3;
    sv = _e770;
    let _e771 = (*outSize);
    let _e773 = mx_1;
    hx = ((_e771 * 0.5f) / vec2(_e773));
    let _e776 = fuv;
    let _e779 = (*outSize);
    let _e781 = mx_1;
    Q_1 = (((_e776 - vec2(0.5f)) * _e779) / vec2(_e781));
    let _e784 = (*leakType);
    ty = i32((_e784 + 0.5f));
    let _e787 = (*leakAngle);
    a0_ = (_e787 * 0.017453292f);
    let _e789 = a0_;
    let _e791 = a0_;
    dir = vec2<f32>(cos(_e789), -(sin(_e791)));
    let _e796 = dir[1u];
    let _e799 = dir[0u];
    per = vec2<f32>(-(_e796), _e799);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e801 = ty;
    if (_e801 == 0i) {
        i_9 = 0i;
        loop {
            let _e803 = i_9;
            if (_e803 < 2i) {
                let _e805 = i_9;
                fi = f32(_e805);
                let _e807 = a0_;
                let _e808 = fi;
                ang_1 = (_e807 + (_e808 * 2.4f));
                let _e811 = ang_1;
                let _e813 = ang_1;
                dr = vec2<f32>(cos(_e811), -(sin(_e813)));
                let _e817 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e817 * 0.6f));
                let _e820 = fuv;
                let _e821 = sc;
                let _e823 = (*outSize);
                let _e825 = mx_1;
                q_2 = (((_e820 - _e821) * _e823) / vec2(_e825));
                let _e828 = q_2;
                dist = length(_e828);
                let _e830 = q_2;
                let _e832 = dr[1u];
                let _e835 = dr[0u];
                along = dot(_e830, vec2<f32>(-(_e832), _e835));
                let _e838 = q_2;
                let _e839 = dr;
                radial = dot(_e838, _e839);
                let _e841 = q_2;
                let _e845 = fi;
                let _e849 = sv;
                let _e851 = fi;
                param_69 = ((((_e841 * 3f) + vec2(11f)) + vec2((_e845 * 17f))) + _e849);
                param_70 = 0.9f;
                param_71 = (5f + _e851);
                let _e853 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_69), (&param_70), (&param_71));
                n1_ = _e853;
                let _e854 = along;
                let _e856 = radial;
                let _e859 = fi;
                let _e863 = sv;
                let _e865 = fi;
                param_72 = ((vec2<f32>((_e854 * 5f), (_e856 * 0.8f)) + vec2((_e859 * 13f))) + _e863);
                param_73 = 0.8f;
                param_74 = (9f + _e865);
                let _e867 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
                streak = _e867;
                let _e868 = dist;
                prof = exp((-(_e868) * 2.7f));
                let _e872 = prof;
                let _e873 = n1_;
                let _e878 = streak;
                let _e883 = (*leak);
                let _e886 = fi;
                L_1 = (((((_e872 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e873)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e878)))) * _e883) * 1.4f) / (1f + (0.9f * _e886)));
                let _e890 = (*leakHue);
                let _e891 = fi;
                let _e894 = L_1;
                param_75 = _e894;
                param_76 = (_e890 + (_e891 * 28f));
                let _e895 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
                param_77 = _e895;
                let _e896 = toLin22_u0028_vf3_u003b((&param_77));
                let _e897 = L_1;
                let _e900 = acc_1;
                acc_1 = (_e900 + ((_e896 * _e897) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e902 = i_9;
                i_9 = (_e902 + 1i);
            }
        }
    } else {
        let _e904 = ty;
        if (_e904 == 1i) {
            let _e907 = hx[0u];
            let _e909 = dir[0u];
            let _e914 = hx[1u];
            let _e916 = dir[1u];
            tt = min((_e907 / max(abs(_e909), 0.001f)), (_e914 / max(abs(_e916), 0.001f)));
            let _e921 = dir;
            let _e922 = tt;
            sc_1 = ((_e921 * _e922) * 1.02f);
            let _e925 = Q_1;
            let _e926 = sc_1;
            dist_1 = length((_e925 - _e926));
            let _e929 = Q_1;
            let _e933 = sv;
            param_78 = (((_e929 * 2.4f) + vec2(7f)) + _e933);
            param_79 = 0.9f;
            param_80 = 21f;
            let _e935 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
            n1_1 = _e935;
            let _e936 = dist_1;
            let _e941 = n1_1;
            let _e946 = (*leak);
            L_2 = (((exp(-(pow((_e936 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e941)))) * _e946) * 1.7f);
            let _e949 = L_2;
            param_81 = _e949;
            let _e950 = (*leakHue);
            param_82 = _e950;
            let _e951 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
            param_83 = _e951;
            let _e952 = toLin22_u0028_vf3_u003b((&param_83));
            let _e953 = L_2;
            let _e956 = acc_1;
            acc_1 = (_e956 + ((_e952 * _e953) * 0.8f));
        } else {
            let _e958 = ty;
            if (_e958 == 2i) {
                let _e960 = Q_1;
                let _e961 = dir;
                sp = dot(_e960, _e961);
                let _e963 = Q_1;
                let _e964 = per;
                tp = dot(_e963, _e964);
                let _e966 = sp;
                z1_ = ((_e966 - 0.27f) / 0.085f);
                let _e969 = sp;
                z2_ = ((_e969 - 0.27f) / 0.34f);
                let _e972 = z1_;
                let _e974 = z1_;
                let _e977 = z2_;
                let _e979 = z2_;
                band = (exp((-(_e972) * _e974)) + (0.35f * exp((-(_e977) * _e979))));
                let _e984 = tp;
                let _e989 = sv;
                param_84 = ((vec2<f32>((_e984 * 3.2f), 0.5f) + vec2(31f)) + _e989);
                param_85 = 0.8f;
                param_86 = 31f;
                let _e991 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                v_3 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e991)));
                let _e995 = band;
                let _e996 = v_3;
                let _e998 = tp;
                let _e1003 = (*leak);
                L_3 = ((((_e995 * _e996) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e998)))) * _e1003) * 1.4f);
                let _e1006 = (*leakHue);
                let _e1007 = sp;
                let _e1010 = L_3;
                param_87 = _e1010;
                param_88 = (_e1006 + (14f * _e1007));
                let _e1011 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                param_89 = _e1011;
                let _e1012 = toLin22_u0028_vf3_u003b((&param_89));
                let _e1013 = L_3;
                let _e1016 = acc_1;
                acc_1 = (_e1016 + ((_e1012 * _e1013) * 0.8f));
            } else {
                let _e1018 = ty;
                if (_e1018 == 3i) {
                    let _e1021 = hx[0u];
                    let _e1023 = dir[0u];
                    let _e1028 = hx[1u];
                    let _e1030 = dir[1u];
                    tt_1 = min((_e1021 / max(abs(_e1023), 0.001f)), (_e1028 / max(abs(_e1030), 0.001f)));
                    let _e1035 = dir;
                    let _e1036 = tt_1;
                    sc_2 = ((_e1035 * _e1036) * 1.05f);
                    let _e1039 = dir;
                    ax = -(_e1039);
                    let _e1041 = Q_1;
                    let _e1042 = sc_2;
                    r_2 = (_e1041 - _e1042);
                    let _e1044 = r_2;
                    let _e1045 = ax;
                    along_1 = dot(_e1044, _e1045);
                    let _e1047 = r_2;
                    let _e1049 = ax[1u];
                    let _e1052 = ax[0u];
                    lat = dot(_e1047, vec2<f32>(-(_e1049), _e1052));
                    let _e1055 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e1055, 0f)));
                    let _e1059 = lat;
                    let _e1061 = along_1;
                    let _e1066 = sv;
                    param_90 = ((vec2<f32>((_e1059 * 7f), (_e1061 * 2f)) + vec2(41f)) + _e1066);
                    param_91 = 0.8f;
                    param_92 = 33f;
                    let _e1068 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                    n1_2 = _e1068;
                    let _e1069 = lat;
                    let _e1070 = w_1;
                    zl = (_e1069 / _e1070);
                    let _e1072 = zl;
                    let _e1074 = zl;
                    let _e1077 = along_1;
                    let _e1083 = along_1;
                    let _e1086 = n1_2;
                    let _e1091 = (*leak);
                    L_4 = (((((exp((-(_e1072) * _e1074)) * exp((-(max(_e1077, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e1083)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e1086)))) * _e1091) * 2f);
                    let _e1094 = (*leakHue);
                    let _e1095 = along_1;
                    let _e1098 = L_4;
                    param_93 = _e1098;
                    param_94 = (_e1094 + (20f * _e1095));
                    let _e1099 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                    param_95 = _e1099;
                    let _e1100 = toLin22_u0028_vf3_u003b((&param_95));
                    let _e1101 = L_4;
                    let _e1104 = acc_1;
                    acc_1 = (_e1104 + ((_e1100 * _e1101) * 0.8f));
                } else {
                    let _e1106 = ty;
                    if (_e1106 == 4i) {
                        let _e1108 = Q_1;
                        let _e1109 = dir;
                        let _e1111 = dir;
                        let _e1113 = hx;
                        sp_1 = (dot(_e1108, _e1109) / max(dot(abs(_e1111), _e1113), 0.001f));
                        let _e1117 = Q_1;
                        let _e1121 = sv;
                        param_96 = (((_e1117 * 1.7f) + vec2(3f)) + _e1121);
                        param_97 = 1f;
                        param_98 = 41f;
                        let _e1123 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_96), (&param_97), (&param_98));
                        n1_3 = _e1123;
                        let _e1124 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1124);
                        let _e1126 = sm;
                        let _e1127 = sm;
                        let _e1129 = n1_3;
                        let _e1134 = (*leak);
                        L_5 = ((((_e1126 * _e1127) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1129)))) * _e1134) * 1.15f);
                        let _e1137 = (*leakHue);
                        let _e1138 = sp_1;
                        let _e1141 = L_5;
                        param_99 = _e1141;
                        param_100 = (_e1137 + (22f * _e1138));
                        let _e1142 = leakColor_u0028_f1_u003b_f1_u003b((&param_99), (&param_100));
                        param_101 = _e1142;
                        let _e1143 = toLin22_u0028_vf3_u003b((&param_101));
                        let _e1144 = L_5;
                        let _e1147 = acc_1;
                        acc_1 = (_e1147 + ((_e1143 * _e1144) * 0.8f));
                    } else {
                        let _e1149 = ty;
                        if (_e1149 == 6i) {
                            let _e1151 = (*leakSeed);
                            s_2 = (_e1151 + 1f);
                            let _e1153 = s_2;
                            param_102 = _e1153;
                            param_103 = 1f;
                            let _e1154 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                            ns = (1i + i32(floor((_e1154 * 2.999f))));
                            i_10 = 0i;
                            loop {
                                let _e1159 = i_10;
                                if (_e1159 < 3i) {
                                    let _e1161 = i_10;
                                    let _e1162 = ns;
                                    if (_e1161 >= _e1162) {
                                        break;
                                    }
                                    let _e1164 = i_10;
                                    fi_1 = f32(_e1164);
                                    let _e1166 = fi_1;
                                    k_2 = (10f * _e1166);
                                    let _e1168 = a0_;
                                    let _e1169 = k_2;
                                    let _e1171 = s_2;
                                    param_104 = _e1171;
                                    param_105 = (2f + _e1169);
                                    let _e1172 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    let _e1176 = fi_1;
                                    let _e1177 = k_2;
                                    let _e1179 = s_2;
                                    param_106 = _e1179;
                                    param_107 = (3f + _e1177);
                                    let _e1180 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    ang_2 = ((_e1168 + ((_e1172 - 0.5f) * 5.4f)) + (_e1176 * (1.5f + (1.8f * _e1180))));
                                    let _e1185 = ang_2;
                                    let _e1187 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1185), -(sin(_e1187)));
                                    let _e1192 = hx[0u];
                                    let _e1194 = dr_1[0u];
                                    let _e1199 = hx[1u];
                                    let _e1201 = dr_1[1u];
                                    tt_2 = min((_e1192 / max(abs(_e1194), 0.001f)), (_e1199 / max(abs(_e1201), 0.001f)));
                                    let _e1206 = dr_1;
                                    let _e1207 = tt_2;
                                    let _e1209 = k_2;
                                    let _e1211 = s_2;
                                    param_108 = _e1211;
                                    param_109 = (4f + _e1209);
                                    let _e1212 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    sc_3 = ((_e1206 * _e1207) * mix(0.8f, 1.14f, _e1212));
                                    let _e1215 = k_2;
                                    let _e1217 = s_2;
                                    param_110 = _e1217;
                                    param_111 = (5f + _e1215);
                                    let _e1218 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    phi = (_e1218 * 6.2832f);
                                    let _e1220 = k_2;
                                    let _e1222 = s_2;
                                    param_112 = _e1222;
                                    param_113 = (6f + _e1220);
                                    let _e1223 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                    st = _e1223;
                                    let _e1224 = phi;
                                    let _e1226 = phi;
                                    e1_ = vec2<f32>(cos(_e1224), sin(_e1226));
                                    let _e1230 = e1_[1u];
                                    let _e1233 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1230), _e1233);
                                    let _e1235 = k_2;
                                    let _e1237 = s_2;
                                    param_114 = _e1237;
                                    param_115 = (7f + _e1235);
                                    let _e1238 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                    ra = mix(0.12f, 0.52f, _e1238);
                                    let _e1240 = ra;
                                    let _e1241 = k_2;
                                    let _e1243 = s_2;
                                    param_116 = _e1243;
                                    param_117 = (8f + _e1241);
                                    let _e1244 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                    rb = (_e1240 * mix(0.22f, 1f, _e1244));
                                    let _e1247 = st;
                                    let _e1249 = st;
                                    if ((_e1247 > 0.34f) && (_e1249 < 0.67f)) {
                                        let _e1252 = k_2;
                                        let _e1254 = s_2;
                                        param_118 = _e1254;
                                        param_119 = (9f + _e1252);
                                        let _e1255 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_118), (&param_119));
                                        ra = mix(0.55f, 1.1f, _e1255);
                                        let _e1257 = k_2;
                                        let _e1259 = s_2;
                                        param_120 = _e1259;
                                        param_121 = (10f + _e1257);
                                        let _e1260 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_120), (&param_121));
                                        rb = mix(0.035f, 0.11f, _e1260);
                                    }
                                    let _e1262 = Q_1;
                                    let _e1263 = sc_3;
                                    q_3 = (_e1262 - _e1263);
                                    let _e1265 = q_3;
                                    let _e1266 = e1_;
                                    let _e1268 = ra;
                                    uu = (dot(_e1265, _e1266) / _e1268);
                                    let _e1270 = q_3;
                                    let _e1271 = e2_;
                                    let _e1273 = rb;
                                    vv = (dot(_e1270, _e1271) / _e1273);
                                    let _e1275 = uu;
                                    let _e1276 = uu;
                                    let _e1278 = vv;
                                    let _e1279 = vv;
                                    d2_ = ((_e1275 * _e1276) + (_e1278 * _e1279));
                                    let _e1282 = d2_;
                                    lobe = exp((-(pow(_e1282, 0.8f)) * 1.3f));
                                    let _e1287 = st;
                                    if (_e1287 >= 0.67f) {
                                        let _e1289 = k_2;
                                        let _e1291 = s_2;
                                        param_122 = _e1291;
                                        param_123 = (11f + _e1289);
                                        let _e1292 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_122), (&param_123));
                                        R = mix(0.22f, 0.42f, _e1292);
                                        let _e1294 = d2_;
                                        let _e1296 = ra;
                                        let _e1298 = R;
                                        zr = (((sqrt(_e1294) * _e1296) - _e1298) / 0.05f);
                                        let _e1301 = lobe;
                                        let _e1303 = zr;
                                        let _e1305 = zr;
                                        let _e1309 = d2_;
                                        lobe = ((0.8f * _e1301) + ((0.5f * exp((-(_e1303) * _e1305))) * exp((-(_e1309) * 0.25f))));
                                    }
                                    let _e1315 = uu;
                                    let _e1317 = vv;
                                    let _e1322 = fi_1;
                                    let _e1326 = sv;
                                    let _e1328 = fi_1;
                                    param_124 = (((vec2<f32>((_e1315 * 2.2f), (_e1317 * 3.4f)) + vec2(60f)) + vec2((_e1322 * 9f))) + _e1326);
                                    param_125 = 0.85f;
                                    param_126 = (61f + (_e1328 * 7f));
                                    let _e1331 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_124), (&param_125), (&param_126));
                                    n1_4 = _e1331;
                                    let _e1332 = k_2;
                                    let _e1334 = s_2;
                                    param_127 = _e1334;
                                    param_128 = (12f + _e1332);
                                    let _e1335 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_127), (&param_128));
                                    let _e1337 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1335) / (1f + (0.55f * _e1337)));
                                    let _e1341 = lobe;
                                    let _e1342 = n1_4;
                                    let _e1347 = amp;
                                    let _e1349 = (*leak);
                                    L_6 = ((((_e1341 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1342)))) * _e1347) * _e1349) * 1.7f);
                                    let _e1352 = (*leakHue);
                                    let _e1353 = k_2;
                                    let _e1355 = s_2;
                                    param_129 = _e1355;
                                    param_130 = (13f + _e1353);
                                    let _e1356 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_129), (&param_130));
                                    hue_1 = (_e1352 + ((_e1356 - 0.5f) * 80f));
                                    let _e1360 = L_6;
                                    param_131 = _e1360;
                                    let _e1361 = hue_1;
                                    param_132 = _e1361;
                                    let _e1362 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                                    param_133 = _e1362;
                                    let _e1363 = toLin22_u0028_vf3_u003b((&param_133));
                                    let _e1364 = L_6;
                                    let _e1367 = acc_1;
                                    acc_1 = (_e1367 + ((_e1363 * _e1364) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1369 = i_10;
                                    i_10 = (_e1369 + 1i);
                                }
                            }
                        } else {
                            let _e1372 = hx[0u];
                            let _e1374 = Q_1[0u];
                            let _e1378 = hx[1u];
                            let _e1380 = Q_1[1u];
                            e_7 = min((_e1372 - abs(_e1374)), (_e1378 - abs(_e1380)));
                            let _e1385 = Q_1[1u];
                            let _e1387 = Q_1[0u];
                            an = atan2(_e1385, _e1387);
                            let _e1389 = Q_1;
                            let _e1390 = Q_1;
                            ud = (_e1389 / vec2(max(length(_e1390), 0.001f)));
                            let _e1395 = ud;
                            let _e1397 = e_7;
                            let _e1399 = e_7;
                            let _e1406 = sv;
                            param_134 = ((((_e1395 * 2.4f) + vec2<f32>((_e1397 * 4f), (-(_e1399) * 2.6f))) + vec2(17f)) + _e1406);
                            param_135 = 0.8f;
                            param_136 = 51f;
                            let _e1408 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136));
                            n1_5 = _e1408;
                            let _e1409 = Q_1;
                            let _e1413 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1409 + vec2(0.0001f))), _e1413), -1f, 1f)));
                            let _e1418 = e_7;
                            let _e1423 = n1_5;
                            let _e1428 = side;
                            let _e1430 = (*leak);
                            L_7 = ((((exp((-(max(_e1418, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1423)))) * _e1428) * _e1430) * 1.15f);
                            let _e1433 = (*leakHue);
                            let _e1434 = an;
                            let _e1438 = L_7;
                            param_137 = _e1438;
                            param_138 = (_e1433 + (30f * sin(_e1434)));
                            let _e1439 = leakColor_u0028_f1_u003b_f1_u003b((&param_137), (&param_138));
                            param_139 = _e1439;
                            let _e1440 = toLin22_u0028_vf3_u003b((&param_139));
                            let _e1441 = L_7;
                            let _e1444 = acc_1;
                            acc_1 = (_e1444 + ((_e1440 * _e1441) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1446 = acc_1;
    return _e1446;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_140: vec2<f32>;
    var param_141: vec2<f32>;
    var param_142: f32;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;

    let _e596 = (*fuvDown_1);
    param_140 = _e596;
    let _e597 = (*outSize_1);
    param_141 = _e597;
    let _e600 = unnamed_1.B_P[29i];
    param_142 = _e600;
    let _e603 = unnamed_1.B_P[32i];
    param_143 = _e603;
    let _e606 = unnamed_1.B_P[33i];
    param_144 = _e606;
    let _e609 = unnamed_1.B_P[31i];
    param_145 = _e609;
    let _e612 = unnamed_1.B_P[30i];
    param_146 = _e612;
    let _e613 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
    return _e613;
}

fn lyLum_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> f32 {
    let _e588 = (*c_10);
    return dot(_e588, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_147: vec3<f32>;
    var n: f32;
    var x_9: f32;

    let _e592 = (*c_11);
    param_147 = _e592;
    let _e593 = lyLum_u0028_vf3_u003b((&param_147));
    l_3 = _e593;
    let _e595 = (*c_11)[0u];
    let _e597 = (*c_11)[1u];
    let _e599 = (*c_11)[2u];
    n = min(_e595, min(_e597, _e599));
    let _e603 = (*c_11)[0u];
    let _e605 = (*c_11)[1u];
    let _e607 = (*c_11)[2u];
    x_9 = max(_e603, max(_e605, _e607));
    let _e610 = n;
    if (_e610 < 0f) {
        let _e612 = l_3;
        let _e613 = (*c_11);
        let _e614 = l_3;
        let _e617 = l_3;
        let _e619 = l_3;
        let _e620 = n;
        (*c_11) = (vec3(_e612) + (((_e613 - vec3(_e614)) * _e617) / vec3(max((_e619 - _e620), 0.00001f))));
    }
    let _e627 = x_9;
    if (_e627 > 1f) {
        let _e629 = l_3;
        let _e630 = (*c_11);
        let _e631 = l_3;
        let _e634 = l_3;
        let _e637 = x_9;
        let _e638 = l_3;
        (*c_11) = (vec3(_e629) + (((_e630 - vec3(_e631)) * (1f - _e634)) / vec3(max((_e637 - _e638), 0.00001f))));
    }
    let _e645 = (*c_11);
    return _e645;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_12: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_148: vec3<f32>;
    var param_149: vec3<f32>;

    let _e591 = (*c_12);
    let _e592 = (*l_4);
    let _e593 = (*c_12);
    param_148 = _e593;
    let _e594 = lyLum_u0028_vf3_u003b((&param_148));
    param_149 = (_e591 + vec3((_e592 - _e594)));
    let _e598 = lyClip_u0028_vf3_u003b((&param_149));
    return _e598;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_150: vec3<f32>;
    var param_151: vec3<f32>;
    var param_152: f32;
    var param_153: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: f32;

    let _e597 = (*m_2);
    if (_e597 == 1i) {
        let _e599 = (*B);
        let _e600 = (*S);
        return (_e599 * _e600);
    }
    let _e602 = (*m_2);
    if (_e602 == 2i) {
        let _e604 = (*B);
        let _e607 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e604) * (vec3(1f) - _e607)));
    }
    let _e613 = (*m_2);
    if (_e613 == 3i) {
        let _e615 = (*B);
        let _e617 = (*S);
        let _e619 = (*B);
        let _e623 = (*S);
        let _e629 = (*B);
        return mix(((_e615 * 2f) * _e617), (vec3(1f) - (((vec3(1f) - _e619) * 2f) * (vec3(1f) - _e623))), step(vec3(0.5f), _e629));
    }
    let _e633 = (*m_2);
    if (_e633 == 4i) {
        let _e635 = (*B);
        let _e639 = (*B);
        let _e643 = (*B);
        let _e645 = (*B);
        let _e648 = (*B);
        D = mix((((((_e635 * 16f) - vec3(12f)) * _e639) + vec3(4f)) * _e643), sqrt(max(_e645, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e648));
        let _e652 = (*B);
        let _e653 = (*S);
        let _e657 = (*B);
        let _e659 = (*B);
        let _e664 = (*B);
        let _e665 = (*S);
        let _e669 = D;
        let _e670 = (*B);
        let _e674 = (*S);
        return mix((_e652 - (((vec3(1f) - (_e653 * 2f)) * _e657) * (vec3(1f) - _e659))), (_e664 + (((_e665 * 2f) - vec3(1f)) * (_e669 - _e670))), step(vec3(0.5f), _e674));
    }
    let _e678 = (*m_2);
    if (_e678 == 5i) {
        let _e680 = (*B);
        let _e682 = (*S);
        let _e684 = (*B);
        let _e688 = (*S);
        let _e694 = (*S);
        return mix(((_e680 * 2f) * _e682), (vec3(1f) - (((vec3(1f) - _e684) * 2f) * (vec3(1f) - _e688))), step(vec3(0.5f), _e694));
    }
    let _e698 = (*m_2);
    if (_e698 == 6i) {
        let _e700 = (*B);
        let _e701 = (*S);
        return min(_e700, _e701);
    }
    let _e703 = (*m_2);
    if (_e703 == 7i) {
        let _e705 = (*B);
        let _e706 = (*S);
        return max(_e705, _e706);
    }
    let _e708 = (*m_2);
    if (_e708 == 8i) {
        let _e710 = (*B);
        let _e711 = (*S);
        return min((_e710 / max((vec3(1f) - _e711), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e717 = (*m_2);
    if (_e717 == 9i) {
        let _e719 = (*B);
        let _e722 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e719) / max(_e722, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e728 = (*m_2);
    if (_e728 == 10i) {
        let _e730 = (*B);
        let _e731 = (*S);
        return abs((_e730 - _e731));
    }
    let _e734 = (*m_2);
    if (_e734 == 11i) {
        let _e736 = (*B);
        let _e737 = (*S);
        let _e739 = (*B);
        let _e741 = (*S);
        return ((_e736 + _e737) - ((_e739 * 2f) * _e741));
    }
    let _e744 = (*m_2);
    if (_e744 == 12i) {
        let _e746 = (*B);
        let _e747 = (*S);
        return min((_e746 + _e747), vec3<f32>(1f, 1f, 1f));
    }
    let _e750 = (*m_2);
    if (_e750 == 13i) {
        let _e752 = (*B);
        param_150 = _e752;
        let _e753 = lyLum_u0028_vf3_u003b((&param_150));
        let _e754 = (*S);
        param_151 = _e754;
        param_152 = _e753;
        let _e755 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_151), (&param_152));
        return _e755;
    }
    let _e756 = (*m_2);
    if (_e756 == 14i) {
        let _e758 = (*S);
        param_153 = _e758;
        let _e759 = lyLum_u0028_vf3_u003b((&param_153));
        let _e760 = (*B);
        param_154 = _e760;
        param_155 = _e759;
        let _e761 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_154), (&param_155));
        return _e761;
    }
    let _e762 = (*S);
    return _e762;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_11: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e590 = (*i_11);
    if (_e590 == 0i) {
        let _e592 = (*uv_6);
        let _e593 = (*lod_6);
        let _e594 = textureSampleLevel(T_ly0_, sDust, _e592, _e593);
        return _e594;
    }
    let _e595 = (*i_11);
    if (_e595 == 1i) {
        let _e597 = (*uv_6);
        let _e598 = (*lod_6);
        let _e599 = textureSampleLevel(T_ly1_, sDust, _e597, _e598);
        return _e599;
    }
    let _e600 = (*i_11);
    if (_e600 == 2i) {
        let _e602 = (*uv_6);
        let _e603 = (*lod_6);
        let _e604 = textureSampleLevel(T_ly2_, sDust, _e602, _e603);
        return _e604;
    }
    let _e605 = (*uv_6);
    let _e606 = (*lod_6);
    let _e607 = textureSampleLevel(T_ly3_, sDust, _e605, _e606);
    return _e607;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_156: f32;
    var param_157: f32;
    var param_158: f32;

    let _e592 = (*v_4)[0u];
    param_156 = max(_e592, 0f);
    let _e594 = l2s1_u0028_f1_u003b((&param_156));
    let _e596 = (*v_4)[1u];
    param_157 = max(_e596, 0f);
    let _e598 = l2s1_u0028_f1_u003b((&param_157));
    let _e600 = (*v_4)[2u];
    param_158 = max(_e600, 0f);
    let _e602 = l2s1_u0028_f1_u003b((&param_158));
    return vec3<f32>(_e594, _e598, _e602);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e590 = (*r_3);
    (*r_3) = clamp(_e590, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e592 = (*r_3);
    l_5 = dot(_e592, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e594 = l_5;
    let _e596 = (*r_3);
    let _e597 = l_5;
    let _e600 = (*k_3);
    return clamp((vec3(_e594) + ((_e596 - vec3(_e597)) * _e600)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e591 = (*y_4);
    l_6 = log2((max(_e591, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e596 = l_6;
    let _e597 = (*contrast);
    y2_ = (exp2((_e596 * _e597)) * 0.18f);
    let _e601 = y2_;
    return (max((_e601 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_8: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e589 = (*e_8);
    let _e590 = (*k_4);
    let _e591 = (*e_8);
    return (_e589 / (vec3(1f) + (_e591 * _e590)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_5: ptr<function, f32>) -> vec3<f32> {
    let _e589 = (*y_5);
    let _e590 = (*k_5);
    let _e591 = (*y_5);
    return (_e589 / (vec3(1f) - (clamp(_e591, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e590)));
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

    let _e643 = (*c_13);
    param_159 = clamp(_e643, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e645 = s2l_u0028_vf3_u003b((&param_159));
    B_1 = _e645;
    let _e646 = (*S_1);
    param_160 = clamp(_e646, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e648 = s2l_u0028_vf3_u003b((&param_160));
    T = _e648;
    let _e649 = (*mode);
    let _e651 = (*mode);
    if ((_e649 == 15i) || (_e651 == 16i)) {
        let _e654 = (*mode);
        k_6 = select(0.55f, 0.82f, (_e654 == 15i));
        let _e657 = B_1;
        param_161 = _e657;
        let _e658 = k_6;
        param_162 = _e658;
        let _e659 = deExpand_u0028_vf3_u003b_f1_u003b((&param_161), (&param_162));
        let _e661 = (*Dp)[2u];
        let _e664 = T;
        param_163 = _e664;
        let _e665 = k_6;
        param_164 = _e665;
        let _e666 = deExpand_u0028_vf3_u003b_f1_u003b((&param_163), (&param_164));
        let _e668 = (*Dp)[1u];
        let _e671 = (*w_2);
        E = ((_e659 * exp2(_e661)) + ((_e666 * exp2(_e668)) * _e671));
        let _e674 = E;
        param_165 = _e674;
        let _e675 = k_6;
        param_166 = _e675;
        let _e676 = deCompress_u0028_vf3_u003b_f1_u003b((&param_165), (&param_166));
        let _e677 = (*mode);
        param_167 = _e676;
        param_168 = select(1.2544f, 1.12f, (_e677 == 15i));
        let _e680 = dePrint_u0028_vf3_u003b_f1_u003b((&param_167), (&param_168));
        r_4 = _e680;
        let _e681 = (*mode);
        let _e684 = r_4;
        param_169 = _e684;
        param_170 = select(1.232f, 1.12f, (_e681 == 15i));
        let _e685 = deSat_u0028_vf3_u003b_f1_u003b((&param_169), (&param_170));
        r_4 = _e685;
    } else {
        let _e686 = (*mode);
        if (_e686 == 22i) {
            k_7 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e688 = T;
            param_171 = _e688;
            let _e689 = k_7;
            param_172 = _e689;
            let _e690 = deExpand_u0028_vf3_u003b_f1_u003b((&param_171), (&param_172));
            let _e691 = (*w_2);
            Ti = (_e690 * _e691);
            let _e693 = B_1;
            param_173 = _e693;
            let _e694 = k_7;
            param_174 = _e694;
            let _e695 = deExpand_u0028_vf3_u003b_f1_u003b((&param_173), (&param_174));
            let _e697 = (*Dp)[2u];
            let _e701 = Ti;
            let _e703 = (*Dp)[1u];
            inside = ((_e695 * exp2((-2f + _e697))) + (_e701 * exp2((-0.25f + _e703))));
            let _e708 = sky;
            param_175 = _e708;
            let _e709 = k_7;
            param_176 = _e709;
            let _e710 = deExpand_u0028_vf3_u003b_f1_u003b((&param_175), (&param_176));
            let _e711 = Ti;
            let _e713 = (*Dp)[1u];
            outside = (_e710 + (_e711 * exp2((-2.5f + _e713))));
            let _e718 = outside;
            let _e719 = inside;
            let _e720 = (*pm);
            E_1 = mix(_e718, _e719, vec3(clamp(_e720, 0f, 1f)));
            let _e724 = E_1;
            param_177 = _e724;
            let _e725 = k_7;
            param_178 = _e725;
            let _e726 = deCompress_u0028_vf3_u003b_f1_u003b((&param_177), (&param_178));
            param_179 = _e726;
            param_180 = 1.15f;
            let _e727 = dePrint_u0028_vf3_u003b_f1_u003b((&param_179), (&param_180));
            param_181 = _e727;
            param_182 = 1.1f;
            let _e728 = deSat_u0028_vf3_u003b_f1_u003b((&param_181), (&param_182));
            r_4 = _e728;
        } else {
            let _e729 = (*mode);
            if (_e729 == 17i) {
                let _e731 = B_1;
                let _e732 = T;
                let _e734 = (*Dp)[1u];
                let _e741 = (*w_2);
                r_4 = (_e731 * (vec3(1f) + ((clamp((_e732 * exp2((_e734 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e741)));
                let _e746 = r_4;
                param_183 = clamp(_e746, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_184 = 1.064f;
                let _e748 = dePrint_u0028_vf3_u003b_f1_u003b((&param_183), (&param_184));
                param_185 = _e748;
                param_186 = 1.12f;
                let _e749 = deSat_u0028_vf3_u003b_f1_u003b((&param_185), (&param_186));
                r_4 = _e749;
            } else {
                let _e750 = (*mode);
                if (_e750 == 18i) {
                    let _e752 = B_1;
                    let _e754 = T;
                    let _e756 = B_1;
                    let _e757 = T;
                    H = (((_e752 * 2f) * _e754) / max((_e756 + _e757), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e761 = B_1;
                    let _e762 = H;
                    let _e763 = (*w_2);
                    param_187 = mix(_e761, _e762, vec3(_e763));
                    param_188 = 1.12f;
                    let _e766 = dePrint_u0028_vf3_u003b_f1_u003b((&param_187), (&param_188));
                    param_189 = _e766;
                    param_190 = 1.12f;
                    let _e767 = deSat_u0028_vf3_u003b_f1_u003b((&param_189), (&param_190));
                    r_4 = _e767;
                } else {
                    let _e768 = (*c_13);
                    param_191 = _e768;
                    let _e769 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e771 = (*Dp)[2u];
                    b2_ = (_e769 * exp2(_e771));
                    let _e774 = (*S_1);
                    param_192 = clamp(_e774, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e776 = toLin22_u0028_vf3_u003b((&param_192));
                    let _e778 = (*Dp)[1u];
                    t2_ = (_e776 * exp2(_e778));
                    let _e781 = (*mode);
                    if (_e781 == 19i) {
                        let _e783 = b2_;
                        let _e784 = b2_;
                        let _e785 = t2_;
                        let _e788 = (*w_2);
                        r_4 = mix(_e783, ((_e784 + _e785) * 0.5f), vec3(_e788));
                    } else {
                        let _e791 = (*mode);
                        if (_e791 == 20i) {
                            let _e793 = b2_;
                            let _e794 = b2_;
                            let _e795 = t2_;
                            let _e797 = (*w_2);
                            r_4 = mix(_e793, max(_e794, _e795), vec3(_e797));
                        } else {
                            let _e800 = b2_;
                            let _e801 = b2_;
                            let _e802 = t2_;
                            let _e804 = (*w_2);
                            r_4 = mix(_e800, min(_e801, _e802), vec3(_e804));
                        }
                    }
                    let _e807 = r_4;
                    param_193 = _e807;
                    let _e808 = toSrgb22_u0028_vf3_u003b((&param_193));
                    return _e808;
                }
            }
        }
    }
    let _e809 = r_4;
    param_194 = _e809;
    let _e810 = l2s_u0028_vf3_u003b((&param_194));
    return _e810;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_12: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e590 = (*i_12);
    if (_e590 == 0i) {
        let _e592 = (*uv_7);
        let _e593 = (*lod_7);
        let _e594 = textureSampleLevel(T_ly0_, sLin, _e592, _e593);
        return _e594;
    }
    let _e595 = (*i_12);
    if (_e595 == 1i) {
        let _e597 = (*uv_7);
        let _e598 = (*lod_7);
        let _e599 = textureSampleLevel(T_ly1_, sLin, _e597, _e598);
        return _e599;
    }
    let _e600 = (*i_12);
    if (_e600 == 2i) {
        let _e602 = (*uv_7);
        let _e603 = (*lod_7);
        let _e604 = textureSampleLevel(T_ly2_, sLin, _e602, _e603);
        return _e604;
    }
    let _e605 = (*uv_7);
    let _e606 = (*lod_7);
    let _e607 = textureSampleLevel(T_ly3_, sLin, _e605, _e606);
    return _e607;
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

    let _e654 = (*fuvDown_2)[0u];
    let _e656 = (*fuvDown_2)[1u];
    fuv_1 = vec2<f32>(_e654, (1f - _e656));
    let _e662 = unnamed_2.B_LY[0i][0u];
    nl = i32((_e662 + 0.5f));
    i_13 = 0i;
    loop {
        let _e665 = i_13;
        if (_e665 < 4i) {
            let _e667 = i_13;
            let _e668 = nl;
            if (_e667 >= _e668) {
                break;
            }
            let _e670 = i_13;
            let _e674 = unnamed_2.B_LY[(1i + _e670)];
            A = _e674;
            let _e676 = A[3u];
            let _e679 = (*stage);
            if (i32((_e676 + 0.5f)) != _e679) {
                continue;
            }
            let _e682 = A[0u];
            kind = i32((_e682 + 0.5f));
            let _e686 = A[2u];
            mode_1 = i32((_e686 + 0.5f));
            let _e690 = A[1u];
            op = _e690;
            let _e691 = i_13;
            let _e695 = unnamed_2.B_LY[(5i + _e691)];
            Bp = _e695;
            let _e696 = i_13;
            let _e700 = unnamed_2.B_LY[(9i + _e696)];
            Cp = _e700;
            let _e701 = i_13;
            let _e705 = unnamed_2.B_LY[(13i + _e701)];
            Dp_1 = _e705;
            let _e706 = (*c_14);
            Bc = clamp(_e706, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e708 = kind;
            if (_e708 == 0i) {
                let _e710 = Cp;
                sz = _e710.zw;
                let _e712 = fuv_1;
                let _e715 = (*outSize_2);
                let _e717 = Bp;
                let _e719 = (*outSize_2);
                q_4 = (((_e712 - vec2(0.5f)) * _e715) - (_e717.zw * _e719));
                let _e723 = Bp[1u];
                cs = cos(_e723);
                let _e726 = Bp[1u];
                sn = sin(_e726);
                let _e728 = cs;
                let _e730 = q_4[0u];
                let _e732 = sn;
                let _e734 = q_4[1u];
                let _e737 = sn;
                let _e740 = q_4[0u];
                let _e742 = cs;
                let _e744 = q_4[1u];
                q_4 = vec2<f32>(((_e728 * _e730) + (_e732 * _e734)), ((-(_e737) * _e740) + (_e742 * _e744)));
                let _e749 = (*outSize_2)[0u];
                let _e751 = sz[0u];
                let _e754 = (*outSize_2)[1u];
                let _e756 = sz[1u];
                let _e760 = Bp[0u];
                s0_ = (max((_e749 / _e751), (_e754 / _e756)) * _e760);
                let _e762 = q_4;
                let _e763 = s0_;
                let _e766 = Cp;
                let _e769 = sz;
                lp = (((_e762 / vec2(_e763)) * _e766.xy) + (_e769 * 0.5f));
                let _e772 = s0_;
                lod_8 = clamp(log2(max((1f / _e772), 1f)), 0f, 12f);
                let _e777 = lp;
                let _e778 = sz;
                tuv = clamp((_e777 / _e778), vec2(0f), vec2(1f));
                let _e784 = tuv[0u];
                let _e786 = tuv[1u];
                let _e789 = i_13;
                param_195 = _e789;
                param_196 = vec2<f32>(_e784, (1f - _e786));
                let _e790 = lod_8;
                param_197 = _e790;
                let _e791 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                T_1 = _e791;
                let _e793 = lp[0u];
                let _e795 = sz[0u];
                let _e797 = lp[0u];
                let _e801 = lp[1u];
                let _e803 = sz[1u];
                let _e805 = lp[1u];
                e_9 = min(min(_e793, (_e795 - _e797)), min(_e801, (_e803 - _e805)));
                let _e809 = e_9;
                let _e810 = s0_;
                cov = clamp(((_e809 * _e810) + 0.5f), 0f, 1f);
                let _e814 = T_1;
                S_2 = _e814.xyz;
                let _e817 = Dp_1[0u];
                if (_e817 > 0.5f) {
                    let _e819 = S_2;
                    S_2 = vec3(dot(_e819, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e822 = cov;
                let _e824 = T_1[3u];
                a_7 = (_e822 * _e824);
                let _e826 = mode_1;
                if (_e826 >= 15i) {
                    let _e828 = a_7;
                    let _e829 = op;
                    let _e832 = mode_1;
                    param_198 = _e832;
                    let _e833 = (*c_14);
                    param_199 = _e833;
                    let _e834 = S_2;
                    param_200 = _e834;
                    param_201 = clamp((_e828 * _e829), 0f, 1f);
                    let _e835 = Dp_1;
                    param_202 = _e835;
                    let _e836 = (*pm_1);
                    param_203 = _e836;
                    let _e837 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
                    (*c_14) = _e837;
                    continue;
                }
            } else {
                let _e838 = kind;
                if (_e838 == 1i) {
                    let _e840 = (*fuvDown_2);
                    param_204 = _e840;
                    let _e841 = (*outSize_2);
                    param_205 = _e841;
                    let _e843 = Cp[0u];
                    param_206 = _e843;
                    let _e845 = Bp[1u];
                    param_207 = _e845;
                    let _e847 = Bp[3u];
                    param_208 = _e847;
                    let _e849 = Bp[2u];
                    param_209 = _e849;
                    let _e851 = Bp[0u];
                    param_210 = _e851;
                    let _e852 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210));
                    L_8 = _e852;
                    let _e853 = L_8;
                    param_211 = _e853;
                    let _e854 = toSrgb22_u0028_vf3_u003b((&param_211));
                    S_2 = clamp(_e854, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e857 = S_2[0u];
                    let _e859 = S_2[1u];
                    let _e861 = S_2[2u];
                    a_7 = clamp((max(_e857, max(_e859, _e861)) * 2.5f), 0f, 1f);
                } else {
                    let _e866 = kind;
                    if (_e866 == 3i) {
                        let _e868 = i_13;
                        param_212 = _e868;
                        let _e869 = (*fuvDown_2);
                        param_213 = _e869;
                        param_214 = 0f;
                        let _e870 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        S_2 = _e870.xyz;
                        a_7 = 1f;
                        let _e872 = mode_1;
                        if (_e872 == 0i) {
                            let _e874 = (*c_14);
                            let _e875 = S_2;
                            let _e876 = op;
                            (*c_14) = mix(_e874, _e875, vec3(clamp(_e876, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e880 = fuv_1;
                        let _e881 = (*outSize_2);
                        let _e884 = (*outSize_2)[0u];
                        let _e886 = (*outSize_2)[1u];
                        let _e890 = i_13;
                        param_215 = _e890;
                        param_216 = ((_e880 * _e881) / vec2(max(_e884, _e886)));
                        let _e891 = (*dustLod);
                        param_217 = _e891;
                        let _e892 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_215), (&param_216), (&param_217));
                        D_1 = _e892;
                        let _e894 = Bp[0u];
                        amt = _e894;
                        let _e895 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e895);
                        let _e897 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e897);
                        let _e900 = D_1[0u];
                        let _e901 = w1_2;
                        let _e904 = D_1[1u];
                        let _e905 = w2_;
                        lt = clamp(((_e900 * _e901) + (_e904 * _e905)), 0f, 1f);
                        let _e910 = D_1[2u];
                        let _e911 = w1_2;
                        let _e914 = D_1[3u];
                        let _e915 = w2_;
                        dk = clamp(((_e910 * _e911) + (_e914 * _e915)), 0f, 1f);
                        let _e919 = (*c_14);
                        let _e920 = mode_1;
                        param_218 = _e920;
                        let _e921 = Bc;
                        param_219 = _e921;
                        param_220 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e922 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_218), (&param_219), (&param_220));
                        let _e923 = lt;
                        let _e924 = amt;
                        let _e928 = op;
                        (*c_14) = mix(_e919, _e922, vec3(clamp(((_e923 * (0.3f + (0.55f * _e924))) * _e928), 0f, 1f)));
                        let _e933 = dk;
                        let _e934 = amt;
                        let _e938 = op;
                        let _e941 = (*c_14);
                        (*c_14) = (_e941 * (1f - ((_e933 * (0.3f + (0.45f * _e934))) * _e938)));
                        continue;
                    }
                }
            }
            let _e943 = (*c_14);
            let _e944 = S_2;
            let _e946 = mode_1;
            param_221 = _e946;
            let _e947 = Bc;
            param_222 = _e947;
            param_223 = clamp(_e944, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e948 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_221), (&param_222), (&param_223));
            let _e949 = a_7;
            let _e950 = op;
            (*c_14) = mix(_e943, _e948, vec3(clamp((_e949 * _e950), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e955 = i_13;
            i_13 = (_e955 + 1i);
        }
    }
    let _e957 = (*c_14);
    return _e957;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e590 = (*v_5)[0u];
    let _e592 = (*v_5)[1u];
    let _e594 = (*v_5)[2u];
    m_3 = max(_e590, max(_e592, _e594));
    let _e597 = m_3;
    if (_e597 <= 1f) {
        let _e599 = (*v_5);
        return _e599;
    }
    let _e600 = (*v_5);
    let _e601 = m_3;
    let _e604 = m_3;
    let _e613 = unnamed_1.B_P[61i];
    return mix((_e600 / vec3(_e601)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e604 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e613)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e597 = unnamed_1.B_P[61i];
    spec = _e597;
    let _e598 = spec;
    if (_e598 <= 0f) {
        let _e600 = (*v_6);
        return _e600;
    }
    let _e602 = (*v_6)[0u];
    let _e604 = (*v_6)[1u];
    let _e606 = (*v_6)[2u];
    m_4 = max(_e602, max(_e604, _e606));
    let _e609 = m_4;
    let _e612 = (*v_6)[0u];
    let _e614 = (*v_6)[2u];
    let _e616 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e609) * smoothstep(0.02f, 0.28f, ((_e612 - _e614) / max(_e616, 0.0001f))));
    let _e621 = w_3;
    if (_e621 <= 0f) {
        let _e623 = (*v_6);
        return _e623;
    }
    let _e624 = spec;
    let _e626 = w_3;
    a_8 = ((2.62f * _e624) * _e626);
    let _e628 = a_8;
    cs_1 = cos(_e628);
    let _e630 = a_8;
    sn_1 = sin(_e630);
    let _e632 = (*v_6);
    let _e633 = cs_1;
    let _e635 = (*v_6);
    let _e637 = sn_1;
    let _e640 = (*v_6);
    let _e643 = cs_1;
    r_5 = (((_e632 * _e633) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e635) * _e637)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e640)) * (1f - _e643)));
    let _e647 = r_5;
    return max(_e647, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_14: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_3: vec3<f32>;
    var param_224: vec3<f32>;
    var param_225: vec3<f32>;

    let _e593 = textureDimensions(T_dz, 0i);
    let _e598 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e593).x)), f32(bitcast<u32>(vec2<i32>(_e598).y))));
    let _e606 = (*p_5);
    let _e607 = px;
    let _e609 = (_e606 + (_e607 * vec2<f32>(1f, 1f)));
    let _e610 = (*i_14);
    let _e614 = vec3<f32>(_e609.x, _e609.y, f32(_e610));
    let _e620 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e614.x, _e614.y), i32(_e614.z), 0f);
    let _e622 = (*p_5);
    let _e623 = px;
    let _e625 = (_e622 + (_e623 * vec2<f32>(-1f, 1f)));
    let _e626 = (*i_14);
    let _e630 = vec3<f32>(_e625.x, _e625.y, f32(_e626));
    let _e636 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e630.x, _e630.y), i32(_e630.z), 0f);
    let _e639 = (*p_5);
    let _e640 = px;
    let _e642 = (_e639 + (_e640 * vec2<f32>(1f, -1f)));
    let _e643 = (*i_14);
    let _e647 = vec3<f32>(_e642.x, _e642.y, f32(_e643));
    let _e653 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e647.x, _e647.y), i32(_e647.z), 0f);
    let _e656 = (*p_5);
    let _e657 = px;
    let _e659 = (_e656 + (_e657 * vec2<f32>(-1f, -1f)));
    let _e660 = (*i_14);
    let _e664 = vec3<f32>(_e659.x, _e659.y, f32(_e660));
    let _e670 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e664.x, _e664.y), i32(_e664.z), 0f);
    s_3 = (((_e620.xyz + _e636.xyz) + _e653.xyz) + _e670.xyz);
    let _e673 = s_3;
    param_224 = (_e673 * 0.25f);
    let _e675 = dzSp_u0028_vf3_u003b((&param_224));
    param_225 = _e675;
    let _e676 = dzc_u0028_vf3_u003b((&param_225));
    return _e676;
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

    let _e634 = (*cIn);
    c_15 = _e634;
    let _e637 = unnamed_1.B_P[50i];
    let _e638 = (_e637 > 0f);
    phi_3597_ = _e638;
    if !(_e638) {
        let _e642 = unnamed_1.B_P[60i];
        phi_3597_ = (_e642 > 0f);
    }
    let _e645 = phi_3597_;
    phi_3605_ = _e645;
    if !(_e645) {
        let _e649 = unnamed_1.B_P[63i];
        phi_3605_ = (_e649 > 0f);
    }
    let _e652 = phi_3605_;
    phi_3613_ = _e652;
    if !(_e652) {
        let _e656 = unnamed_1.B_P[67i];
        phi_3613_ = (_e656 > 0f);
    }
    let _e659 = phi_3613_;
    if !(_e659) {
        let _e661 = c_15;
        return _e661;
    }
    let _e664 = unnamed_1.B_P[50i];
    if (_e664 > 0f) {
        let _e668 = unnamed_1.B_P[51i];
        if (_e668 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e672 = unnamed_1.B_P[51i];
            local_4 = floor((_e672 + 0.5f));
        }
        let _e675 = local_4;
        md = _e675;
        let _e677 = (*fuv_2)[0u];
        let _e679 = (*fuv_2)[1u];
        pp = ((vec2<f32>(_e677, (1f - _e679)) - vec2(0.5f)) * 2f);
        let _e685 = c_15;
        lc0_ = dot(_e685, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e687 = md;
        if (_e687 == 3f) {
            let _e691 = unnamed_1.B_P[52i];
            ta = (_e691 * 0.017453292f);
            let _e693 = pp;
            let _e694 = ta;
            let _e697 = ta;
            let _e703 = unnamed_1.B_P[56i];
            dist_2 = abs((dot(_e693, vec2<f32>(-(sin(_e694)), cos(_e697))) - _e703));
            let _e708 = unnamed_1.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e708);
            let _e710 = hw_1;
            let _e711 = hw_1;
            let _e713 = dist_2;
            m_5 = smoothstep(_e710, (_e711 + 0.5f), _e713);
        } else {
            let _e717 = unnamed_1.B_P[54i];
            if (_e717 > 0f) {
                let _e721 = unnamed_1.B_P[55i];
                fr = mix(0.1f, 0.8f, _e721);
                let _e723 = fr;
                let _e724 = fr;
                let _e726 = pp;
                let _e732 = unnamed_1.B_P[54i];
                m_5 = mix(1f, smoothstep(_e723, (_e724 + 0.5f), (length(_e726) * 0.7071f)), _e732);
            }
        }
        let _e736 = unnamed_1.B_P[57i];
        if (_e736 > 0f) {
            let _e738 = lc0_;
            let _e742 = unnamed_1.B_P[57i];
            let _e744 = m_5;
            m_5 = (_e744 * mix(1f, smoothstep(0.15f, 0.75f, _e738), _e742));
        } else {
            let _e748 = unnamed_1.B_P[57i];
            if (_e748 < 0f) {
                let _e750 = lc0_;
                let _e755 = unnamed_1.B_P[57i];
                let _e758 = m_5;
                m_5 = (_e758 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e750)), -(_e755)));
            }
        }
        let _e760 = m_5;
        t_1 = (clamp(_e760, 0f, 1f) * 3f);
        let _e763 = t_1;
        if (_e763 <= 1f) {
            let _e765 = c_15;
            let _e766 = (*uv_8);
            param_226 = _e766;
            param_227 = 0u;
            let _e767 = dzL_u0028_vf2_u003b_u1_u003b((&param_226), (&param_227));
            let _e768 = t_1;
            bl = mix(_e765, _e767, vec3(_e768));
        } else {
            let _e771 = t_1;
            if (_e771 <= 2f) {
                let _e773 = (*uv_8);
                param_228 = _e773;
                param_229 = 0u;
                let _e774 = dzL_u0028_vf2_u003b_u1_u003b((&param_228), (&param_229));
                let _e775 = (*uv_8);
                param_230 = _e775;
                param_231 = 1u;
                let _e776 = dzL_u0028_vf2_u003b_u1_u003b((&param_230), (&param_231));
                let _e777 = t_1;
                bl = mix(_e774, _e776, vec3((_e777 - 1f)));
            } else {
                let _e781 = (*uv_8);
                param_232 = _e781;
                param_233 = 1u;
                let _e782 = dzL_u0028_vf2_u003b_u1_u003b((&param_232), (&param_233));
                let _e783 = (*uv_8);
                param_234 = _e783;
                param_235 = 2u;
                let _e784 = dzL_u0028_vf2_u003b_u1_u003b((&param_234), (&param_235));
                let _e785 = t_1;
                bl = mix(_e782, _e784, vec3((_e785 - 2f)));
            }
        }
        let _e789 = t_1;
        tw = min(_e789, 1f);
        let _e791 = md;
        if (_e791 == 2f) {
            let _e793 = bl;
            let _e794 = c_15;
            let _e797 = bl;
            let _e805 = tw;
            bl = mix(_e793, (vec3(1f) - ((vec3(1f) - _e794) * (vec3(1f) - clamp((_e797 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e805)));
        }
        let _e811 = unnamed_1.B_P[53i];
        if (_e811 > 0f) {
            let _e813 = bl;
            let _e816 = unnamed_1.B_P[53i];
            let _e819 = bl;
            let _e823 = tw;
            let _e825 = bl;
            bl = (_e825 + ((((_e813 * _e816) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e819, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e823));
        }
        let _e829 = unnamed_1.B_P[58i];
        if (_e829 > 0f) {
            let _e833 = unnamed_1.B_P[59i];
            param_236 = (_e833 / 360f);
            let _e835 = hue2rgb_u0028_f1_u003b((&param_236));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e835, vec3(0.6f));
            let _e838 = tc;
            let _e840 = tc;
            tc = (_e840 / vec3(dot(_e838, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e843 = bl;
            let _e844 = bl;
            let _e846 = tc;
            let _e850 = unnamed_1.B_P[58i];
            let _e852 = tw;
            bl = mix(_e843, (_e846 * dot(_e844, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e850 * 0.85f) * _e852)));
        }
        let _e856 = bl;
        c_15 = _e856;
    }
    let _e859 = unnamed_1.B_P[60i];
    if (_e859 > 0f) {
        let _e861 = (*uv_8);
        param_237 = _e861;
        param_238 = 5u;
        let _e862 = dzL_u0028_vf2_u003b_u1_u003b((&param_237), (&param_238));
        bw = _e862;
        let _e863 = bw;
        lw = dot(_e863, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e865 = bw;
        let _e866 = lw;
        let _e871 = unnamed_1.B_P[60i];
        let _e874 = bw;
        let _e875 = bw;
        let _e879 = unnamed_1.B_P[60i];
        let _e883 = c_15;
        c_15 = (_e883 + ((((_e865 - vec3(_e866)) * _e871) * 1.1f) + (((_e874 * _e875) * _e879) * 0.1f)));
    }
    let _e887 = unnamed_1.B_P[63i];
    if (_e887 > 0f) {
        let _e891 = unnamed_1.B_P[65i];
        if (_e891 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e895 = unnamed_1.B_P[65i];
            local_5 = floor((_e895 + 0.5f));
        }
        let _e898 = local_5;
        gm_1 = _e898;
        let _e899 = (*uv_8);
        param_239 = _e899;
        param_240 = 3u;
        let _e900 = dzL_u0028_vf2_u003b_u1_u003b((&param_239), (&param_240));
        gb = _e900;
        let _e901 = gb;
        gl2_ = dot(_e901, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e905 = unnamed_1.B_P[63i];
        g = _e905;
        let _e906 = gm_1;
        if (_e906 == 2f) {
            let _e908 = c_15;
            let _e909 = c_15;
            let _e912 = gb;
            let _e920 = g;
            c_15 = mix(_e908, (vec3(1f) - ((vec3(1f) - _e909) * (vec3(1f) - clamp((_e912 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e920 * 0.85f)));
            let _e924 = c_15;
            let _e925 = gb;
            let _e926 = g;
            c_15 = mix(_e924, _e925, vec3((_e926 * 0.22f)));
            let _e930 = c_15;
            let _e934 = g;
            let _e936 = c_15;
            c_15 = (_e936 + (((vec3(1f) - _e930) * 0.05f) * _e934));
        } else {
            let _e938 = gb;
            let _e939 = gl2_;
            gc = (_e938 * smoothstep(0.2f, 0.85f, _e939));
            let _e942 = gm_1;
            if (_e942 == 3f) {
                let _e946 = unnamed_1.B_P[66i];
                param_241 = (_e946 / 360f);
                let _e948 = hue2rgb_u0028_f1_u003b((&param_241));
                tc_1 = _e948;
                let _e949 = gc;
                let _e950 = tc_1;
                let _e951 = gl2_;
                gc = mix(_e949, ((_e950 * smoothstep(0.12f, 0.8f, _e951)) * 1.1f), vec3(0.8f));
            }
            let _e957 = c_15;
            let _e960 = gc;
            let _e961 = g;
            c_15 = (vec3(1f) - ((vec3(1f) - _e957) * (vec3(1f) - clamp((_e960 * _e961), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e969 = c_15;
            let _e970 = gb;
            let _e971 = g;
            c_15 = mix(_e969, _e970, vec3((_e971 * 0.15f)));
        }
    }
    let _e977 = unnamed_1.B_P[67i];
    if (_e977 > 0f) {
        let _e979 = (*uv_8);
        param_242 = _e979;
        param_243 = 4u;
        let _e980 = dzL_u0028_vf2_u003b_u1_u003b((&param_242), (&param_243));
        hb = _e980;
        let _e983 = unnamed_1.B_P[69i];
        param_244 = (_e983 / 360f);
        let _e985 = hue2rgb_u0028_f1_u003b((&param_244));
        let _e986 = hb;
        let _e995 = unnamed_1.B_P[67i];
        let _e998 = c_15;
        c_15 = (_e998 + (((_e985 * (1f - exp((-(dot(_e986, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e995) * 0.95f));
    }
    let _e1001 = c_15[0u];
    let _e1003 = c_15[1u];
    let _e1005 = c_15[2u];
    mxc = max(_e1001, max(_e1003, _e1005));
    let _e1008 = mxc;
    if (_e1008 > 1.3f) {
        let _e1010 = mxc;
        let _e1012 = c_15;
        c_15 = (_e1012 * (1.3f / _e1010));
    }
    let _e1014 = c_15;
    return max(_e1014, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_16: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_4: vec3<f32>;

    let _e593 = unnamed.FULL[2u];
    if (_e593 == 0u) {
        let _e595 = (*c_16);
        return _e595;
    }
    let _e596 = (*c_16);
    a_9 = abs(_e596.xyz);
    let _e599 = (*c_16);
    let _e602 = a_9;
    let _e608 = a_9;
    let _e611 = a_9;
    l_7 = (sign(_e599.xyz) * select(pow(((_e602 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e608 / vec3(12.92f)), (_e611 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e615 = l_7;
    let _e617 = l_7;
    let _e619 = l_7;
    s_4 = vec3<f32>(dot(_e615, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e617, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e619, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e622 = s_4;
    a_9 = abs(_e622);
    let _e624 = s_4;
    let _e626 = a_9;
    let _e631 = a_9;
    let _e633 = a_9;
    let _e636 = (sign(_e624) * select(((pow(_e626, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e631 * 12.92f), (_e633 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e638 = (*c_16)[3u];
    return vec4<f32>(_e636.x, _e636.y, _e636.z, _e638);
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

    let _e603 = unnamed_1.B_P[62i];
    if (_e603 <= 0f) {
        let _e605 = (*base);
        return _e605;
    }
    let _e606 = (*fuv_3);
    dv = (_e606 - vec2(0.5f));
    let _e609 = dv;
    dl_1 = length(_e609);
    let _e611 = dv;
    let _e612 = dl_1;
    let _e618 = unnamed_1.B_P[62i];
    sh = (((_e611 * (0.35f + (1.5f * _e612))) * _e618) * 0.03f);
    let _e621 = sh;
    let _e622 = (*outSize_3);
    dp = (_e621 * _e622);
    let _e625 = (*mv)[0u];
    let _e627 = dp[0u];
    let _e630 = (*mv)[1u];
    let _e632 = dp[1u];
    let _e636 = (*mv)[2u];
    let _e638 = dp[0u];
    let _e641 = (*mv)[3u];
    let _e643 = dp[1u];
    let _e647 = (*size_2);
    du = (vec2<f32>(((_e625 * _e627) + (_e630 * _e632)), ((_e636 * _e638) + (_e641 * _e643))) / _e647);
    let _e649 = (*base);
    ab = _e649;
    let _e650 = (*uv_9);
    let _e651 = du;
    let _e653 = textureSampleLevel(T_src, sLin, (_e650 + _e651), 0f);
    param_245 = _e653;
    let _e654 = srcFix_u0028_vf4_u003b((&param_245));
    ab[0u] = clamp(_e654.x, 0f, 1f);
    let _e658 = (*uv_9);
    let _e659 = du;
    let _e661 = textureSampleLevel(T_src, sLin, (_e658 - _e659), 0f);
    param_246 = _e661;
    let _e662 = srcFix_u0028_vf4_u003b((&param_246));
    ab[2u] = clamp(_e662.z, 0f, 1f);
    let _e666 = ab;
    return _e666;
}

fn srgb2p3_u0028_vf3_u003b(c_17: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_8: vec3<f32>;
    var param_247: vec3<f32>;
    var p_6: vec3<f32>;
    var param_248: f32;
    var param_249: f32;
    var param_250: f32;

    let _e594 = (*c_17);
    param_247 = _e594;
    let _e595 = s2lx_u0028_vf3_u003b((&param_247));
    l_8 = _e595;
    let _e596 = l_8;
    let _e598 = l_8;
    let _e600 = l_8;
    p_6 = vec3<f32>(dot(_e596, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e598, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e600, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e604 = p_6[0u];
    param_248 = clamp(_e604, 0f, 1f);
    let _e606 = l2s1_u0028_f1_u003b((&param_248));
    let _e608 = p_6[1u];
    param_249 = clamp(_e608, 0f, 1f);
    let _e610 = l2s1_u0028_f1_u003b((&param_249));
    let _e612 = p_6[2u];
    param_250 = clamp(_e612, 0f, 1f);
    let _e614 = l2s1_u0028_f1_u003b((&param_250));
    return vec3<f32>(_e606, _e610, _e614);
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_10: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e591 = (*x_10);
    let _e592 = (*e0_);
    let _e594 = (*e1_1);
    let _e595 = (*e0_);
    t_2 = clamp(((_e591 - _e592) / (_e594 - _e595)), 0f, 1f);
    let _e599 = t_2;
    let _e600 = t_2;
    let _e602 = t_2;
    return ((_e599 * _e600) * (3f - (2f * _e602)));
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

    let _e602 = (*cv)[0u];
    let _e605 = (*dO)[0u];
    let _e609 = (*cv)[1u];
    let _e612 = (*dO)[1u];
    de = min(((0.5f * _e602) - abs(_e605)), ((0.5f * _e609) - abs(_e612)));
    let _e616 = (*zoom);
    let _e618 = (*zoom);
    param_251 = (0.7f / _e616);
    param_252 = (1.5f / _e618);
    let _e620 = de;
    param_253 = _e620;
    let _e621 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_251), (&param_252), (&param_253));
    ln = (1f - _e621);
    let _e623 = (*fr_1);
    param_254 = 0.18f;
    param_255 = 0.38f;
    param_256 = dot(_e623.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e626 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_254), (&param_255), (&param_256));
    dk_1 = (1f - _e626);
    let _e628 = (*fr_1);
    let _e630 = ln;
    let _e631 = dk_1;
    c_18 = mix(_e628.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e630 * _e631) * 0.9f)));
    let _e636 = c_18;
    let _e638 = (*fr_1)[3u];
    return vec4<f32>(_e636.x, _e636.y, _e636.z, _e638);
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

    let _e601 = (*h_4);
    texel = (_e601 / 36f);
    let _e603 = texel;
    if !((_e603 > 0f)) {
        return 0f;
    }
    let _e607 = (*q_5)[0u];
    let _e608 = texel;
    tx = (_e607 / _e608);
    let _e611 = (*q_5)[1u];
    let _e612 = texel;
    ty_1 = (_e611 / _e612);
    let _e614 = (*row);
    if (_e614 == 0i) {
        let _e617 = (*tw4_)[0u];
        local_6 = _e617;
    } else {
        let _e618 = (*row);
        if (_e618 == 1i) {
            let _e621 = (*tw4_)[1u];
            local_7 = _e621;
        } else {
            let _e622 = (*row);
            if (_e622 == 2i) {
                let _e625 = (*tw4_)[2u];
                local_8 = _e625;
            } else {
                let _e627 = (*tw4_)[3u];
                local_8 = _e627;
            }
            let _e628 = local_8;
            local_7 = _e628;
        }
        let _e629 = local_7;
        local_6 = _e629;
    }
    let _e630 = local_6;
    tw_1 = _e630;
    let _e631 = tx;
    let _e633 = tx;
    let _e634 = tw_1;
    let _e637 = ty_1;
    let _e640 = ty_1;
    if ((((_e631 < 0f) || (_e633 > _e634)) || (_e637 < -14f)) || (_e640 > 48f)) {
        return 0f;
    }
    let _e643 = texel;
    let _e644 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e643 * _e644), 0.000001f))), 0f);
    let _e650 = tx;
    let _e652 = (*row);
    let _e656 = ty_1;
    tuv_1 = vec2<f32>((_e650 / 4096f), ((((f32(_e652) * 64f) + 50f) - _e656) / 256f));
    let _e660 = tuv_1;
    let _e661 = lod_9;
    let _e662 = textureSampleLevel(T_frTex, frTxtSmp, _e660, _e661);
    return _e662.x;
}

fn fr_hash12_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e590 = (*p_7)[0u];
    let _e592 = (*p_7)[1u];
    let _e594 = (*p_7)[0u];
    p3_1 = fract((vec3<f32>(_e590, _e592, _e594) * 0.1031f));
    let _e598 = p3_1;
    let _e599 = p3_1;
    let _e604 = p3_1;
    p3_1 = (_e604 + vec3(dot(_e598, (_e599.yzx + vec3(33.33f)))));
    let _e608 = p3_1[0u];
    let _e610 = p3_1[1u];
    let _e613 = p3_1[2u];
    return fract(((_e608 + _e610) * _e613));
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

    let _e596 = (*p_8);
    i_15 = floor(_e596);
    let _e598 = (*p_8);
    f_5 = fract(_e598);
    let _e600 = f_5;
    let _e601 = f_5;
    let _e603 = f_5;
    f_5 = ((_e600 * _e601) * (vec2(3f) - (_e603 * 2f)));
    let _e608 = i_15;
    param_257 = _e608;
    let _e609 = fr_hash12_u0028_vf2_u003b((&param_257));
    let _e610 = i_15;
    param_258 = (_e610 + vec2<f32>(1f, 0f));
    let _e612 = fr_hash12_u0028_vf2_u003b((&param_258));
    let _e614 = f_5[0u];
    a_10 = mix(_e609, _e612, _e614);
    let _e616 = i_15;
    param_259 = (_e616 + vec2<f32>(0f, 1f));
    let _e618 = fr_hash12_u0028_vf2_u003b((&param_259));
    let _e619 = i_15;
    param_260 = (_e619 + vec2<f32>(1f, 1f));
    let _e621 = fr_hash12_u0028_vf2_u003b((&param_260));
    let _e623 = f_5[0u];
    b_5 = mix(_e618, _e621, _e623);
    let _e625 = a_10;
    let _e626 = b_5;
    let _e628 = f_5[1u];
    return mix(_e625, _e626, _e628);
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
        let _e592 = k_8;
        if (_e592 < 5i) {
            let _e594 = a_11;
            let _e595 = (*p_9);
            param_261 = _e595;
            let _e596 = frN_u0028_vf2_u003b((&param_261));
            let _e598 = s_5;
            s_5 = (_e598 + (_e594 * _e596));
            let _e600 = (*p_9);
            (*p_9) = ((_e600 * 2.03f) + vec2(17.3f));
            let _e604 = a_11;
            a_11 = (_e604 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e606 = k_8;
            k_8 = (_e606 + 1i);
        }
    }
    let _e608 = s_5;
    return (_e608 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_19: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e592 = (*A_1);
    let _e593 = (*a_12);
    let _e595 = (*A_1);
    let _e596 = (*a_12);
    n_1 = ((_e592 + _e593) - (_e595 * _e596));
    let _e599 = (*C);
    let _e600 = (*A_1);
    let _e602 = (*a_12);
    let _e605 = (*c_19);
    let _e606 = (*a_12);
    let _e609 = n_1;
    (*C) = ((((_e599 * _e600) * (1f - _e602)) + (_e605 * _e606)) / vec3(max(_e609, 0.0001f)));
    let _e613 = n_1;
    (*A_1) = _e613;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_9: ptr<function, f32>) -> f32 {
    var param_262: vec2<f32>;

    let _e590 = (*seed_2);
    let _e592 = (*k_9);
    let _e595 = (*k_9);
    param_262 = vec2<f32>(((_e590 * 0.731f) + (_e592 * 7.13f)), (_e595 + 1.7f));
    let _e598 = fr_hash12_u0028_vf2_u003b((&param_262));
    return _e598;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_10: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e591 = (*p_10);
    let _e593 = (*hp);
    let _e595 = (*r_6);
    q_6 = ((abs(_e591) - _e593) + vec2(_e595));
    let _e598 = q_6;
    let _e602 = q_6[0u];
    let _e604 = q_6[1u];
    let _e608 = (*r_6);
    return ((length(max(_e598, vec2<f32>(0f, 0f))) + min(max(_e602, _e604), 0f)) - _e608);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_11: vec3<f32>;

    let _e589 = (*h_5);
    p_11 = (abs(((fract((vec3(_e589) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e599 = p_11;
    return clamp(_e599, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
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

    let _e982 = (*zoom_2);
    aa = (0.8f / _e982);
    let _e984 = (*dO_1);
    let _e985 = (*cen_1);
    p_12 = (_e984 - _e985);
    let _e989 = unnamed_1.B_P[89i];
    seed_3 = (_e989 * 13.17f);
    let _e993 = unnamed_1.B_P[85i];
    lum = _e993;
    let _e994 = lum;
    let _e1001 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e994) - 1f))) * _e1001);
    let _e1003 = lum;
    let _e1005 = chroma;
    let _e1008 = unnamed_1.B_P[83i];
    param_263 = (_e1008 / 360f);
    let _e1010 = fr_hue2rgb_u0028_f1_u003b((&param_263));
    col_1 = clamp((vec3(_e1003) + ((_e1010 - vec3(0.5f)) * _e1005)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1017 = (*hp_1)[0u];
    let _e1019 = (*hp_1)[1u];
    mh = min(_e1017, _e1019);
    let _e1023 = unnamed_1.B_P[86i];
    let _e1025 = mh;
    rr = ((_e1023 * 0.35f) * _e1025);
    let _e1029 = unnamed_1.B_P[88i];
    rough = _e1029;
    let _e1030 = p_12;
    param_264 = _e1030;
    let _e1031 = (*hp_1);
    param_265 = _e1031;
    let _e1032 = rr;
    param_266 = _e1032;
    let _e1033 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_264), (&param_265), (&param_266));
    sd = _e1033;
    let _e1034 = aa;
    param_267 = -(_e1034);
    let _e1036 = aa;
    param_268 = _e1036;
    let _e1037 = sd;
    param_269 = _e1037;
    let _e1038 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_267), (&param_268), (&param_269));
    cov_1 = (1f - _e1038);
    let _e1040 = col_1;
    fc = _e1040;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e1041 = p_12;
    let _e1042 = (*T_2);
    param_270 = (_e1041 + vec2<f32>(0f, (_e1042 * 0.1f)));
    let _e1046 = (*hp_1);
    param_271 = _e1046;
    let _e1047 = rr;
    param_272 = _e1047;
    let _e1048 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
    sdS = _e1048;
    let _e1051 = unnamed_1.B_P[87i];
    let _e1053 = sdS;
    let _e1056 = (*T_2);
    shadow = ((_e1051 * 0.6f) * exp((-(max(_e1053, 0f)) / max((_e1056 * 0.28f), 1f))));
    let _e1062 = (*st_1);
    if (_e1062 == 1i) {
        let _e1064 = shadow;
        let _e1066 = fc;
        fc = (_e1066 * (1f - _e1064));
    } else {
        let _e1068 = (*st_1);
        if (_e1068 == 2i) {
            let _e1070 = (*T_2);
            tt_3 = (_e1070 * 0.85f);
            let _e1072 = sd;
            let _e1075 = tt_3;
            let _e1082 = fc;
            fc = (_e1082 * (1f - (0.22f * exp((-(max(_e1072, 0f)) / max((_e1075 * 0.018f), 1f))))));
            let _e1084 = shadow;
            let _e1086 = fc;
            fc = (_e1086 * (1f - _e1084));
        } else {
            let _e1088 = (*st_1);
            if (_e1088 == 3i) {
                let _e1090 = (*T_2);
                tt_4 = (_e1090 * 1.7f);
                let _e1092 = p_12;
                let _e1094 = (*hp_1);
                qq = (abs(_e1092) - _e1094);
                let _e1097 = qq[0u];
                let _e1099 = qq[1u];
                if (_e1097 > _e1099) {
                    let _e1102 = p_12[0u];
                    local_9 = vec2<f32>(sign(_e1102), 0f);
                } else {
                    let _e1106 = p_12[1u];
                    local_9 = vec2<f32>(0f, sign(_e1106));
                }
                let _e1109 = local_9;
                nrm = _e1109;
                let _e1110 = nrm;
                shade = dot(_e1110, vec2<f32>(-0.7071f, 0.7071f));
                let _e1112 = tt_4;
                bw_1 = (_e1112 * 0.085f);
                let _e1114 = bw_1;
                let _e1115 = aa;
                let _e1117 = bw_1;
                let _e1118 = aa;
                param_273 = (_e1114 - _e1115);
                param_274 = (_e1117 + _e1118);
                let _e1120 = sd;
                param_275 = _e1120;
                let _e1121 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                let _e1123 = sd;
                ring = ((1f - _e1121) * step(0f, _e1123));
                let _e1126 = fc;
                let _e1127 = shade;
                let _e1131 = shade;
                lit = clamp(((_e1126 * (1f + (0.16f * _e1127))) + vec3((0.04f * _e1131))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1136 = fc;
                let _e1137 = lit;
                let _e1138 = ring;
                fc = mix(_e1136, _e1137, vec3(_e1138));
                let _e1141 = sd;
                let _e1144 = tt_4;
                let _e1151 = fc;
                fc = (_e1151 * (1f - (0.28f * exp((-(max(_e1141, 0f)) / max((_e1144 * 0.01f), 0.9f))))));
                let _e1153 = shadow;
                let _e1156 = fc;
                fc = (_e1156 * (1f - (_e1153 * 0.8f)));
            } else {
                let _e1158 = (*st_1);
                if (_e1158 == 4i) {
                    let _e1160 = mh;
                    let _e1164 = unnamed_1.B_P[86i];
                    let _e1166 = mh;
                    r4_ = ((0.018f * _e1160) + ((_e1164 * 0.3f) * _e1166));
                    let _e1169 = p_12;
                    param_276 = _e1169;
                    let _e1170 = (*hp_1);
                    param_277 = _e1170;
                    let _e1171 = r4_;
                    param_278 = _e1171;
                    let _e1172 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_276), (&param_277), (&param_278));
                    sd = _e1172;
                    let _e1173 = aa;
                    param_279 = -(_e1173);
                    let _e1175 = aa;
                    param_280 = _e1175;
                    let _e1176 = sd;
                    param_281 = _e1176;
                    let _e1177 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_279), (&param_280), (&param_281));
                    cov_1 = (1f - _e1177);
                    let _e1179 = p_12;
                    let _e1180 = (*T_2);
                    param_282 = (_e1179 + vec2<f32>(0f, (_e1180 * 0.1f)));
                    let _e1184 = (*hp_1);
                    param_283 = _e1184;
                    let _e1185 = r4_;
                    param_284 = _e1185;
                    let _e1186 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                    sdS = _e1186;
                    let _e1187 = sd;
                    let _e1190 = (*T_2);
                    let _e1197 = fc;
                    fc = (_e1197 * (1f - (0.2f * exp((-(max(_e1187, 0f)) / max((_e1190 * 0.02f), 1f))))));
                    let _e1201 = unnamed_1.B_P[87i];
                    let _e1203 = sdS;
                    let _e1206 = (*T_2);
                    let _e1213 = fc;
                    fc = (_e1213 * (1f - ((_e1201 * 0.6f) * exp((-(max(_e1203, 0f)) / max((_e1206 * 0.28f), 1f))))));
                } else {
                    let _e1215 = (*st_1);
                    if (_e1215 == 5i) {
                        let _e1217 = rr;
                        let _e1219 = p_12;
                        param_285 = _e1219;
                        let _e1220 = (*hp_1);
                        param_286 = _e1220;
                        param_287 = (_e1217 * 0.5f);
                        let _e1221 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                        sd = _e1221;
                        let _e1222 = aa;
                        param_288 = -(_e1222);
                        let _e1224 = aa;
                        param_289 = _e1224;
                        let _e1225 = sd;
                        param_290 = _e1225;
                        let _e1226 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_288), (&param_289), (&param_290));
                        cov_1 = (1f - _e1226);
                        let _e1228 = p_12;
                        let _e1229 = (*T_2);
                        let _e1231 = (*T_2);
                        param_291 = (_e1228 + vec2<f32>((_e1229 * 0.04f), (_e1231 * 0.1f)));
                        let _e1235 = (*hp_1);
                        param_292 = _e1235;
                        param_293 = 0f;
                        let _e1236 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_291), (&param_292), (&param_293));
                        sdW = _e1236;
                        let _e1239 = unnamed_1.B_P[87i];
                        let _e1242 = sdW;
                        let _e1245 = (*T_2);
                        sh2_ = ((max(_e1239, 0.35f) * 0.6f) * exp((-(max(_e1242, 0f)) / max((_e1245 * 0.3f), 1f))));
                        let _e1251 = col_1;
                        let _e1252 = sh2_;
                        fc = (_e1251 * (1f - _e1252));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_16 = 0i;
                        loop {
                            let _e1255 = i_16;
                            if (_e1255 < 2i) {
                                let _e1257 = i_16;
                                sx = select(1f, -1f, (_e1257 == 0i));
                                let _e1260 = i_16;
                                a_13 = select(-0.7854f, 0.7854f, (_e1260 == 0i));
                                let _e1263 = p_12;
                                let _e1264 = (*hp_1);
                                let _e1265 = sx;
                                let _e1269 = sx;
                                let _e1271 = (*T_2);
                                let _e1274 = (*T_2);
                                v_7 = ((_e1263 - (_e1264 * vec2<f32>(_e1265, 1f))) - vec2<f32>(((-(_e1269) * _e1271) * 0.1f), (-(_e1274) * 0.1f)));
                                let _e1279 = a_13;
                                let _e1282 = v_7[0u];
                                let _e1284 = a_13;
                                let _e1287 = v_7[1u];
                                let _e1290 = a_13;
                                let _e1294 = v_7[0u];
                                let _e1296 = a_13;
                                let _e1299 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1279) * _e1282) + (sin(_e1284) * _e1287)), ((-(sin(_e1290)) * _e1294) + (cos(_e1296) * _e1299)));
                                let _e1303 = (*T_2);
                                tw_2 = (_e1303 * 1.9f);
                                let _e1305 = (*T_2);
                                th = (_e1305 * 0.68f);
                                let _e1308 = q_7[1u];
                                let _e1309 = th;
                                zig = (abs((fract((_e1308 / (_e1309 * 0.16f))) - 0.5f)) * 2f);
                                let _e1316 = tw_2;
                                let _e1318 = zig;
                                let _e1319 = th;
                                ex = ((_e1316 * 0.5f) - ((_e1318 * _e1319) * 0.1f));
                                let _e1323 = aa;
                                let _e1326 = q_7[0u];
                                let _e1328 = ex;
                                let _e1331 = q_7[1u];
                                let _e1333 = th;
                                param_294 = -(_e1323);
                                let _e1337 = aa;
                                param_295 = _e1337;
                                param_296 = max((abs(_e1326) - _e1328), (abs(_e1331) - (_e1333 * 0.5f)));
                                let _e1338 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_294), (&param_295), (&param_296));
                                inT = (1f - _e1338);
                                let _e1340 = seed_3;
                                param_297 = _e1340;
                                param_298 = 1f;
                                let _e1341 = frHv_u0028_f1_u003b_f1_u003b((&param_297), (&param_298));
                                let _e1342 = i_16;
                                hh = fract((_e1341 + (f32(_e1342) * 0.37f)));
                                let _e1347 = hh;
                                param_299 = _e1347;
                                let _e1348 = fr_hue2rgb_u0028_f1_u003b((&param_299));
                                tc_2 = mix(_e1348, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1351 = q_7[0u];
                                let _e1352 = (*T_2);
                                let _e1356 = q_7[1u];
                                let _e1357 = (*T_2);
                                let _e1361 = seed_3;
                                param_300 = (vec2<f32>((_e1351 / (_e1352 * 0.03f)), (_e1356 / (_e1357 * 0.6f))) + vec2(_e1361));
                                let _e1364 = frN_u0028_vf2_u003b((&param_300));
                                let _e1367 = tc_2;
                                tc_2 = (_e1367 * (0.94f + (0.06f * _e1364)));
                                let _e1369 = th;
                                let _e1372 = q_7[1u];
                                param_301 = 0f;
                                param_302 = (_e1369 * 0.5f);
                                param_303 = abs(_e1372);
                                let _e1374 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_301), (&param_302), (&param_303));
                                let _e1377 = tc_2;
                                tc_2 = (_e1377 + vec3((0.05f * (1f - _e1374))));
                                let _e1380 = inT;
                                let _e1382 = tA;
                                param_304 = _e1382;
                                let _e1383 = tC;
                                param_305 = _e1383;
                                param_306 = (_e1380 * 0.8f);
                                let _e1384 = tc_2;
                                param_307 = _e1384;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_304), (&param_305), (&param_306), (&param_307));
                                let _e1385 = param_304;
                                tA = _e1385;
                                let _e1386 = param_305;
                                tC = _e1386;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1387 = i_16;
                                i_16 = (_e1387 + 1i);
                            }
                        }
                        let _e1389 = fc;
                        let _e1390 = tC;
                        let _e1391 = tA;
                        fc = mix(_e1389, _e1390, vec3(_e1391));
                        let _e1394 = tA;
                        innerA = _e1394;
                        let _e1395 = tC;
                        innerC = _e1395;
                    } else {
                        let _e1396 = (*st_1);
                        if (_e1396 == 6i) {
                            let _e1398 = seed_3;
                            param_308 = _e1398;
                            param_309 = 1f;
                            let _e1399 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                            v0_ = _e1399;
                            let _e1400 = seed_3;
                            param_310 = _e1400;
                            param_311 = 2f;
                            let _e1401 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                            v1_ = _e1401;
                            let _e1402 = seed_3;
                            param_312 = _e1402;
                            param_313 = 3f;
                            let _e1403 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                            v2_ = _e1403;
                            let _e1404 = seed_3;
                            param_314 = _e1404;
                            param_315 = 4f;
                            let _e1405 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                            v3_ = _e1405;
                            let _e1406 = seed_3;
                            param_316 = _e1406;
                            param_317 = 5f;
                            let _e1407 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                            v4_ = _e1407;
                            let _e1408 = (*T_2);
                            let _e1409 = v0_;
                            let _e1414 = unnamed_1.B_P[81i];
                            bk = ((_e1408 * mix(0.45f, 0.95f, _e1409)) * ((0.7f + ((0.6f * _e1414) * 0f)) + 0f));
                            let _e1420 = v3_;
                            let _e1423 = mh;
                            let _e1427 = unnamed_1.B_P[86i];
                            let _e1429 = mh;
                            rP = (((0.004f + (0.03f * _e1420)) * _e1423) + ((_e1427 * 0.3f) * _e1429));
                            let _e1432 = p_12;
                            let _e1433 = (*T_2);
                            let _e1437 = seed_3;
                            param_318 = ((_e1432 / vec2((_e1433 * 0.7f))) + vec2(_e1437));
                            let _e1440 = frFbm_u0028_vf2_u003b((&param_318));
                            let _e1442 = p_12;
                            let _e1443 = (*T_2);
                            let _e1447 = seed_3;
                            param_319 = ((_e1442 / vec2((_e1443 * 0.1f))) + vec2(_e1447));
                            let _e1450 = frN_u0028_vf2_u003b((&param_319));
                            nP = ((_e1440 * 0.65f) + (_e1450 * 0.35f));
                            let _e1453 = p_12;
                            param_320 = _e1453;
                            let _e1454 = (*hp_1);
                            param_321 = _e1454;
                            let _e1455 = rP;
                            param_322 = _e1455;
                            let _e1456 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_320), (&param_321), (&param_322));
                            let _e1457 = nP;
                            let _e1458 = (*T_2);
                            let _e1461 = rough;
                            sdP = (_e1456 + (((_e1457 * _e1458) * 0.05f) * (0.4f + (_e1461 * 1.5f))));
                            let _e1466 = aa;
                            param_323 = -(_e1466);
                            let _e1468 = aa;
                            param_324 = _e1468;
                            let _e1469 = sdP;
                            param_325 = _e1469;
                            let _e1470 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_323), (&param_324), (&param_325));
                            cov_1 = (1f - _e1470);
                            let _e1472 = p_12;
                            let _e1473 = (*T_2);
                            let _e1474 = v1_;
                            let _e1479 = seed_3;
                            param_326 = (((_e1472 / vec2((_e1473 * mix(1.2f, 3f, _e1474)))) + vec2((_e1479 * 1.1f))) + vec2(3f));
                            let _e1485 = frFbm_u0028_vf2_u003b((&param_326));
                            let _e1487 = bk;
                            let _e1489 = v2_;
                            let _e1492 = rough;
                            wv = ((((_e1485 - 0.5f) * _e1487) * mix(0.5f, 1.3f, _e1489)) * (0.5f + _e1492));
                            let _e1495 = bk;
                            let _e1496 = v4_;
                            let _e1499 = rP;
                            rO = ((_e1495 * mix(0.8f, 2.4f, _e1496)) + _e1499);
                            let _e1501 = (*hp_1);
                            let _e1502 = bk;
                            let _e1505 = p_12;
                            param_327 = _e1505;
                            param_328 = (_e1501 + vec2(_e1502));
                            let _e1506 = rO;
                            param_329 = _e1506;
                            let _e1507 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                            let _e1508 = wv;
                            let _e1510 = p_12;
                            let _e1511 = (*T_2);
                            let _e1515 = seed_3;
                            param_330 = (((_e1510 / vec2((_e1511 * 0.06f))) + vec2(_e1515)) + vec2(9f));
                            let _e1520 = frN_u0028_vf2_u003b((&param_330));
                            let _e1522 = (*T_2);
                            let _e1525 = rough;
                            sdB = ((_e1507 - _e1508) + ((((_e1520 - 0.5f) * _e1522) * 0.05f) * (0.3f + _e1525)));
                            let _e1529 = aa;
                            param_331 = -(_e1529);
                            let _e1531 = aa;
                            param_332 = _e1531;
                            let _e1532 = sdB;
                            param_333 = _e1532;
                            let _e1533 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                            blk = (1f - _e1533);
                            let _e1535 = (*T_2);
                            cell_4 = max((_e1535 * 0.07f), 1.5f);
                            let _e1538 = (*dO_1);
                            let _e1539 = cell_4;
                            cp = floor((_e1538 / vec2(_e1539)));
                            let _e1543 = cp;
                            let _e1544 = seed_3;
                            param_334 = (_e1543 + vec2((_e1544 * 0.37f)));
                            let _e1548 = fr_hash12_u0028_vf2_u003b((&param_334));
                            sp_2 = _e1548;
                            let _e1549 = sdB;
                            let _e1552 = (*T_2);
                            nearB = exp((-(max(_e1549, 0f)) / (_e1552 * 0.22f)));
                            let _e1556 = rough;
                            param_335 = (0.82f - (0.2f * _e1556));
                            param_336 = 0.97f;
                            let _e1559 = sp_2;
                            param_337 = _e1559;
                            let _e1560 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                            let _e1561 = nearB;
                            let _e1563 = sdB;
                            dotR = ((_e1560 * _e1561) * step(0f, _e1563));
                            let _e1566 = (*dO_1);
                            let _e1567 = cell_4;
                            cf = (fract((_e1566 / vec2(_e1567))) - vec2(0.5f));
                            let _e1573 = dotR;
                            let _e1574 = cf;
                            let _e1576 = cp;
                            param_338 = (_e1576 + vec2(7f));
                            let _e1579 = fr_hash12_u0028_vf2_u003b((&param_338));
                            param_339 = 0.25f;
                            param_340 = 0.5f;
                            param_341 = (length(_e1574) / (0.5f + (0.4f * _e1579)));
                            let _e1583 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_339), (&param_340), (&param_341));
                            spl = (_e1573 * (1f - _e1583));
                            let _e1586 = blk;
                            let _e1587 = spl;
                            blk = max(_e1586, _e1587);
                            let _e1589 = col_1;
                            paper = _e1589;
                            let _e1590 = paper;
                            let _e1591 = shadow;
                            let _e1595 = blk;
                            fc = mix((_e1590 * (1f - (_e1591 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1595));
                            let _e1598 = sdP;
                            let _e1602 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1598), 0f)) / max((_e1602 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1609 = (*st_1);
                            if (_e1609 == 7i) {
                                let _e1611 = seed_3;
                                param_342 = _e1611;
                                param_343 = 1f;
                                let _e1612 = frHv_u0028_f1_u003b_f1_u003b((&param_342), (&param_343));
                                v0_1 = _e1612;
                                let _e1613 = seed_3;
                                param_344 = _e1613;
                                param_345 = 2f;
                                let _e1614 = frHv_u0028_f1_u003b_f1_u003b((&param_344), (&param_345));
                                v1_1 = _e1614;
                                let _e1615 = seed_3;
                                param_346 = _e1615;
                                param_347 = 3f;
                                let _e1616 = frHv_u0028_f1_u003b_f1_u003b((&param_346), (&param_347));
                                v2_1 = _e1616;
                                let _e1617 = seed_3;
                                param_348 = _e1617;
                                param_349 = 4f;
                                let _e1618 = frHv_u0028_f1_u003b_f1_u003b((&param_348), (&param_349));
                                v3_1 = _e1618;
                                let _e1619 = seed_3;
                                param_350 = _e1619;
                                param_351 = 5f;
                                let _e1620 = frHv_u0028_f1_u003b_f1_u003b((&param_350), (&param_351));
                                v4_1 = _e1620;
                                let _e1621 = v2_1;
                                if (_e1621 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1623 = v2_1;
                                    if (_e1623 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1625 = v2_1;
                                        local_11 = select(3i, 2i, (_e1625 < 0.78f));
                                    }
                                    let _e1628 = local_11;
                                    local_10 = _e1628;
                                }
                                let _e1629 = local_10;
                                tm = _e1629;
                                let _e1630 = (*T_2);
                                let _e1631 = v0_1;
                                bk_1 = (_e1630 * mix(0.45f, 0.85f, _e1631));
                                let _e1634 = bk_1;
                                let _e1635 = tm;
                                if (_e1635 == 0i) {
                                    let _e1637 = (*T_2);
                                    let _e1639 = v1_1;
                                    local_12 = ((_e1637 * 0.15f) * _e1639);
                                } else {
                                    let _e1641 = (*T_2);
                                    let _e1642 = v1_1;
                                    local_12 = (_e1641 * mix(0.62f, 0.95f, _e1642));
                                }
                                let _e1645 = local_12;
                                bkB = (_e1634 + _e1645);
                                let _e1647 = v3_1;
                                let _e1650 = mh;
                                let _e1654 = unnamed_1.B_P[86i];
                                let _e1656 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1647)) * _e1650) + ((_e1654 * 0.3f) * _e1656));
                                let _e1659 = p_12;
                                param_352 = _e1659;
                                let _e1660 = (*hp_1);
                                param_353 = _e1660;
                                let _e1661 = rP_1;
                                param_354 = _e1661;
                                let _e1662 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                sdPh = _e1662;
                                let _e1663 = p_12;
                                let _e1664 = (*T_2);
                                let _e1668 = seed_3;
                                param_355 = ((_e1663 / vec2((_e1664 * 0.5f))) + vec2(_e1668));
                                let _e1671 = frFbm_u0028_vf2_u003b((&param_355));
                                let _e1673 = p_12;
                                let _e1674 = (*T_2);
                                let _e1678 = seed_3;
                                param_356 = ((_e1673 / vec2((_e1674 * 0.08f))) + vec2(_e1678));
                                let _e1681 = frN_u0028_vf2_u003b((&param_356));
                                nP_1 = ((_e1671 * 0.7f) + (_e1681 * 0.3f));
                                let _e1684 = sdPh;
                                let _e1685 = nP_1;
                                let _e1686 = (*T_2);
                                let _e1689 = rough;
                                sdP_1 = (_e1684 + (((_e1685 * _e1686) * 0.07f) * (0.3f + (_e1689 * 1.4f))));
                                let _e1694 = aa;
                                param_357 = -(_e1694);
                                let _e1696 = aa;
                                param_358 = _e1696;
                                let _e1697 = sdP_1;
                                param_359 = _e1697;
                                let _e1698 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_357), (&param_358), (&param_359));
                                cov_1 = (1f - _e1698);
                                let _e1700 = (*hp_1);
                                let _e1701 = bk_1;
                                let _e1702 = bk_1;
                                let _e1703 = bkB;
                                hpB = (_e1700 + vec2<f32>(_e1701, ((_e1702 + _e1703) * 0.5f)));
                                let _e1708 = bk_1;
                                let _e1709 = bkB;
                                cB = vec2<f32>(0f, ((_e1708 - _e1709) * 0.5f));
                                let _e1713 = p_12;
                                let _e1714 = cB;
                                let _e1716 = bk_1;
                                let _e1717 = v3_1;
                                param_360 = (_e1713 - _e1714);
                                let _e1720 = hpB;
                                param_361 = _e1720;
                                param_362 = (_e1716 * mix(0.5f, 1.8f, _e1717));
                                let _e1721 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                sdB_1 = _e1721;
                                let _e1722 = p_12;
                                let _e1723 = (*T_2);
                                let _e1727 = seed_3;
                                param_363 = (((_e1722 / vec2((_e1723 * 0.9f))) + vec2((_e1727 * 1.3f))) + vec2(5f));
                                let _e1733 = frFbm_u0028_vf2_u003b((&param_363));
                                let _e1735 = (*T_2);
                                let _e1738 = rough;
                                let _e1741 = p_12;
                                let _e1742 = (*T_2);
                                let _e1746 = seed_3;
                                param_364 = (((_e1741 / vec2((_e1742 * 0.12f))) + vec2(_e1746)) + vec2(11f));
                                let _e1751 = frN_u0028_vf2_u003b((&param_364));
                                let _e1753 = (*T_2);
                                let _e1757 = sdB_1;
                                sdB_1 = (_e1757 + (((((_e1733 - 0.5f) * _e1735) * 0.22f) * (0.3f + _e1738)) + (((_e1751 - 0.5f) * _e1753) * 0.05f)));
                                let _e1759 = aa;
                                param_365 = -(_e1759);
                                let _e1761 = aa;
                                param_366 = _e1761;
                                let _e1762 = sdB_1;
                                param_367 = _e1762;
                                let _e1763 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_365), (&param_366), (&param_367));
                                blk_1 = (1f - _e1763);
                                let _e1765 = v4_1;
                                let _e1767 = p_12;
                                let _e1768 = (*T_2);
                                let _e1772 = seed_3;
                                param_368 = ((_e1767 / vec2((_e1768 * 0.3f))) + vec2((_e1772 * 2f)));
                                let _e1776 = frN_u0028_vf2_u003b((&param_368));
                                param_369 = mix(0.95f, 0.72f, _e1765);
                                param_370 = 0.94f;
                                param_371 = _e1776;
                                let _e1777 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_369), (&param_370), (&param_371));
                                let _e1778 = (*T_2);
                                param_372 = (-(_e1778) * 0.25f);
                                param_373 = 0f;
                                let _e1781 = sdB_1;
                                param_374 = _e1781;
                                let _e1782 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                nib = (_e1777 * _e1782);
                                let _e1784 = nib;
                                let _e1786 = blk_1;
                                blk_1 = (_e1786 * (1f - _e1784));
                                let _e1788 = col_1;
                                let _e1789 = shadow;
                                let _e1793 = blk_1;
                                fc = mix((_e1788 * (1f - (_e1789 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1793));
                                let _e1796 = seed_3;
                                param_375 = _e1796;
                                param_376 = 6f;
                                let _e1797 = frHv_u0028_f1_u003b_f1_u003b((&param_375), (&param_376));
                                mir = (_e1797 > 0.5f);
                                let _e1799 = mir;
                                if _e1799 {
                                    let _e1801 = (*hp_1)[0u];
                                    let _e1804 = p_12[0u];
                                    local_13 = ((_e1801 * 0.94f) - _e1804);
                                } else {
                                    let _e1807 = p_12[0u];
                                    let _e1809 = (*hp_1)[0u];
                                    local_13 = (_e1807 + (_e1809 * 0.94f));
                                }
                                let _e1812 = local_13;
                                run = _e1812;
                                txt = 0f;
                                let _e1813 = tm;
                                if (_e1813 == 3i) {
                                    let _e1815 = bkB;
                                    h_6 = (_e1815 * 0.16f);
                                    let _e1817 = run;
                                    let _e1819 = p_12[1u];
                                    let _e1821 = (*hp_1)[1u];
                                    let _e1822 = bkB;
                                    param_377 = 0i;
                                    param_378 = vec2<f32>(_e1817, (_e1819 + (_e1821 + (_e1822 * 0.36f))));
                                    let _e1827 = h_6;
                                    param_379 = _e1827;
                                    let _e1828 = (*txtW);
                                    param_380 = _e1828;
                                    let _e1829 = (*zoom_2);
                                    param_381 = _e1829;
                                    let _e1830 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t0_ = _e1830;
                                    let _e1831 = run;
                                    let _e1833 = p_12[1u];
                                    let _e1835 = (*hp_1)[1u];
                                    let _e1836 = bkB;
                                    param_382 = 2i;
                                    param_383 = vec2<f32>(_e1831, (_e1833 + (_e1835 + (_e1836 * 0.7f))));
                                    let _e1841 = h_6;
                                    param_384 = _e1841;
                                    let _e1842 = (*txtW);
                                    param_385 = _e1842;
                                    let _e1843 = (*zoom_2);
                                    param_386 = _e1843;
                                    let _e1844 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                    t2_1 = _e1844;
                                    let _e1845 = t0_;
                                    let _e1846 = t2_1;
                                    txt = max(_e1845, _e1846);
                                } else {
                                    let _e1848 = tm;
                                    if (_e1848 == 1i) {
                                        let _e1850 = run;
                                        let _e1852 = p_12[1u];
                                        let _e1854 = (*hp_1)[1u];
                                        let _e1855 = bkB;
                                        let _e1860 = bkB;
                                        param_387 = 0i;
                                        param_388 = vec2<f32>(_e1850, (_e1852 + (_e1854 + (_e1855 * 0.62f))));
                                        param_389 = (_e1860 * 0.24f);
                                        let _e1862 = (*txtW);
                                        param_390 = _e1862;
                                        let _e1863 = (*zoom_2);
                                        param_391 = _e1863;
                                        let _e1864 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                        txt = _e1864;
                                    } else {
                                        let _e1865 = tm;
                                        if (_e1865 == 2i) {
                                            let _e1867 = run;
                                            let _e1869 = p_12[1u];
                                            let _e1871 = (*hp_1)[1u];
                                            let _e1872 = bkB;
                                            let _e1877 = bkB;
                                            param_392 = 2i;
                                            param_393 = vec2<f32>(_e1867, (_e1869 + (_e1871 + (_e1872 * 0.62f))));
                                            param_394 = (_e1877 * 0.24f);
                                            let _e1879 = (*txtW);
                                            param_395 = _e1879;
                                            let _e1880 = (*zoom_2);
                                            param_396 = _e1880;
                                            let _e1881 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_392), (&param_393), (&param_394), (&param_395), (&param_396));
                                            txt = _e1881;
                                        }
                                    }
                                }
                                let _e1882 = fc;
                                let _e1883 = (*txtC);
                                let _e1884 = txt;
                                let _e1885 = blk_1;
                                let _e1888 = p_12[0u];
                                let _e1891 = (*hp_1)[0u];
                                fc = mix(_e1882, _e1883, vec3((((_e1884 * _e1885) * step(abs(_e1888), (_e1891 * 0.97f))) * 0.9f)));
                                let _e1898 = sdP_1;
                                let _e1902 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1898), 0f)) / max((_e1902 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1908 = (*st_1);
                                if (_e1908 == 8i) {
                                    let _e1910 = seed_3;
                                    param_397 = _e1910;
                                    param_398 = 1f;
                                    let _e1911 = frHv_u0028_f1_u003b_f1_u003b((&param_397), (&param_398));
                                    r0_ = _e1911;
                                    let _e1912 = seed_3;
                                    param_399 = _e1912;
                                    param_400 = 2f;
                                    let _e1913 = frHv_u0028_f1_u003b_f1_u003b((&param_399), (&param_400));
                                    r1_ = _e1913;
                                    let _e1914 = seed_3;
                                    param_401 = _e1914;
                                    param_402 = 3f;
                                    let _e1915 = frHv_u0028_f1_u003b_f1_u003b((&param_401), (&param_402));
                                    r2_ = _e1915;
                                    let _e1916 = seed_3;
                                    param_403 = _e1916;
                                    param_404 = 4f;
                                    let _e1917 = frHv_u0028_f1_u003b_f1_u003b((&param_403), (&param_404));
                                    r3_ = _e1917;
                                    let _e1918 = seed_3;
                                    param_405 = _e1918;
                                    param_406 = 5f;
                                    let _e1919 = frHv_u0028_f1_u003b_f1_u003b((&param_405), (&param_406));
                                    r4_1 = _e1919;
                                    let _e1920 = seed_3;
                                    param_407 = _e1920;
                                    param_408 = 6f;
                                    let _e1921 = frHv_u0028_f1_u003b_f1_u003b((&param_407), (&param_408));
                                    r5_ = _e1921;
                                    let _e1922 = r0_;
                                    if (_e1922 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1924 = r0_;
                                        local_14 = select(2i, 1i, (_e1924 < 0.8f));
                                    }
                                    let _e1927 = local_14;
                                    sideMode = _e1927;
                                    let _e1928 = r1_;
                                    ci = i32(floor((_e1928 * 4f)));
                                    let _e1932 = ci;
                                    if (_e1932 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1934 = ci;
                                        if (_e1934 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1936 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1936 == 2i)));
                                        }
                                        let _e1940 = local_16;
                                        local_15 = _e1940;
                                    }
                                    let _e1941 = local_15;
                                    gc_1 = _e1941;
                                    let _e1942 = ci;
                                    if (_e1942 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1944 = ci;
                                        if (_e1944 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1946 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1946 == 2i)));
                                        }
                                        let _e1950 = local_18;
                                        local_17 = _e1950;
                                    }
                                    let _e1951 = local_17;
                                    lc = _e1951;
                                    let _e1952 = (*T_2);
                                    let _e1953 = r2_;
                                    bk_2 = (_e1952 * mix(0.3f, 0.75f, _e1953));
                                    let _e1956 = r3_;
                                    let _e1959 = mh;
                                    let _e1963 = unnamed_1.B_P[86i];
                                    let _e1965 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1956)) * _e1959) + ((_e1963 * 0.3f) * _e1965));
                                    let _e1968 = p_12;
                                    param_409 = _e1968;
                                    let _e1969 = (*hp_1);
                                    param_410 = _e1969;
                                    let _e1970 = rP_2;
                                    param_411 = _e1970;
                                    let _e1971 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_409), (&param_410), (&param_411));
                                    let _e1972 = p_12;
                                    let _e1973 = (*T_2);
                                    let _e1977 = seed_3;
                                    param_412 = ((_e1972 / vec2((_e1973 * 0.5f))) + vec2(_e1977));
                                    let _e1980 = frFbm_u0028_vf2_u003b((&param_412));
                                    let _e1981 = (*T_2);
                                    let _e1984 = rough;
                                    sdP_2 = (_e1971 + (((_e1980 * _e1981) * 0.03f) * (0.3f + _e1984)));
                                    let _e1988 = aa;
                                    param_413 = -(_e1988);
                                    let _e1990 = aa;
                                    param_414 = _e1990;
                                    let _e1991 = sdP_2;
                                    param_415 = _e1991;
                                    let _e1992 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_413), (&param_414), (&param_415));
                                    cov_1 = (1f - _e1992);
                                    let _e1994 = (*hp_1);
                                    let _e1995 = bk_2;
                                    let _e1998 = rP_2;
                                    let _e1999 = bk_2;
                                    let _e2001 = p_12;
                                    param_416 = _e2001;
                                    param_417 = (_e1994 + vec2(_e1995));
                                    param_418 = (_e1998 + _e1999);
                                    let _e2002 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_416), (&param_417), (&param_418));
                                    let _e2003 = p_12;
                                    let _e2004 = (*T_2);
                                    let _e2008 = seed_3;
                                    param_419 = ((_e2003 / vec2((_e2004 * 0.8f))) + vec2((_e2008 * 1.3f)));
                                    let _e2012 = frFbm_u0028_vf2_u003b((&param_419));
                                    let _e2014 = (*T_2);
                                    let _e2017 = rough;
                                    sdB_2 = (_e2002 + ((((_e2012 - 0.5f) * _e2014) * 0.18f) * (0.3f + _e2017)));
                                    let _e2021 = aa;
                                    param_420 = -(_e2021);
                                    let _e2023 = aa;
                                    param_421 = _e2023;
                                    let _e2024 = sdB_2;
                                    param_422 = _e2024;
                                    let _e2025 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_420), (&param_421), (&param_422));
                                    blk_2 = (1f - _e2025);
                                    let _e2027 = col_1;
                                    let _e2028 = shadow;
                                    let _e2032 = blk_2;
                                    fc = mix((_e2027 * (1f - (_e2028 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e2032));
                                    let _e2036 = (*hp_1)[1u];
                                    let _e2037 = r4_1;
                                    per_1 = (_e2036 * mix(0.3f, 0.6f, _e2037));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_17 = 0i;
                                    loop {
                                        let _e2040 = i_17;
                                        if (_e2040 < 2i) {
                                            let _e2042 = sideMode;
                                            let _e2043 = (_e2042 == 1i);
                                            phi_2545_ = _e2043;
                                            if !(_e2043) {
                                                let _e2045 = sideMode;
                                                let _e2047 = i_17;
                                                phi_2545_ = ((_e2045 == 0i) && (_e2047 == 0i));
                                            }
                                            let _e2051 = phi_2545_;
                                            phi_2554_ = _e2051;
                                            if !(_e2051) {
                                                let _e2053 = sideMode;
                                                let _e2055 = i_17;
                                                phi_2554_ = ((_e2053 == 2i) && (_e2055 == 1i));
                                            }
                                            let _e2059 = phi_2554_;
                                            on = _e2059;
                                            let _e2060 = on;
                                            if !(_e2060) {
                                                continue;
                                            }
                                            let _e2062 = i_17;
                                            fi_2 = f32(_e2062);
                                            let _e2064 = i_17;
                                            if (_e2064 == 0i) {
                                                let _e2067 = p_12[0u];
                                                let _e2069 = (*hp_1)[0u];
                                                local_19 = -((_e2067 + _e2069));
                                            } else {
                                                let _e2073 = p_12[0u];
                                                let _e2075 = (*hp_1)[0u];
                                                local_19 = (_e2073 - _e2075);
                                            }
                                            let _e2077 = local_19;
                                            xo = _e2077;
                                            let _e2079 = p_12[1u];
                                            let _e2081 = (*hp_1)[1u];
                                            let _e2083 = per_1;
                                            let _e2085 = seed_3;
                                            let _e2086 = fi_2;
                                            param_423 = vec2<f32>(_e2085, (1f + (_e2086 * 5f)));
                                            let _e2090 = frN_u0028_vf2_u003b((&param_423));
                                            let _e2093 = fi_2;
                                            ph = fract(((((_e2079 + _e2081) / _e2083) + (0.3f * _e2090)) + (_e2093 * 0.37f)));
                                            param_424 = 0.08f;
                                            param_425 = 0.2f;
                                            let _e2097 = ph;
                                            param_426 = _e2097;
                                            let _e2098 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_424), (&param_425), (&param_426));
                                            param_427 = 0.55f;
                                            param_428 = 0.7f;
                                            let _e2099 = ph;
                                            param_429 = _e2099;
                                            let _e2100 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_427), (&param_428), (&param_429));
                                            pat = (_e2098 * (1f - _e2100));
                                            let _e2103 = p_12;
                                            let _e2104 = (*T_2);
                                            let _e2109 = seed_3;
                                            let _e2112 = fi_2;
                                            param_430 = (((_e2103 / vec2(max((_e2104 * 0.15f), 1f))) + vec2(_e2109)) + vec2((_e2112 * 3f)));
                                            let _e2116 = frN_u0028_vf2_u003b((&param_430));
                                            nn = (0.65f + (0.35f * _e2116));
                                            let _e2119 = xo;
                                            let _e2120 = bk_2;
                                            let _e2125 = bk_2;
                                            let _e2130 = pat;
                                            let _e2132 = nn;
                                            g_1 = ((exp((-(abs((_e2119 + (_e2120 * 0.15f)))) / ((_e2125 * 0.9f) + 1f))) * _e2130) * _e2132);
                                            let _e2134 = gOutT;
                                            let _e2135 = g_1;
                                            let _e2136 = aa;
                                            param_431 = -(_e2136);
                                            let _e2138 = aa;
                                            param_432 = _e2138;
                                            let _e2139 = xo;
                                            param_433 = _e2139;
                                            let _e2140 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_431), (&param_432), (&param_433));
                                            gOutT = max(_e2134, (_e2135 * _e2140));
                                            let _e2143 = gInT;
                                            let _e2144 = g_1;
                                            let _e2145 = aa;
                                            param_434 = -(_e2145);
                                            let _e2147 = aa;
                                            param_435 = _e2147;
                                            let _e2148 = xo;
                                            param_436 = _e2148;
                                            let _e2149 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_434), (&param_435), (&param_436));
                                            gInT = max(_e2143, ((_e2144 * (1f - _e2149)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2154 = i_17;
                                            i_17 = (_e2154 + 1i);
                                        }
                                    }
                                    let _e2156 = fc;
                                    let _e2157 = gc_1;
                                    let _e2158 = gOutT;
                                    let _e2161 = blk_2;
                                    fc = mix(_e2156, _e2157, vec3((clamp((_e2158 * 0.95f), 0f, 1f) * _e2161)));
                                    let _e2165 = sdP_2;
                                    let _e2169 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2165), 0f)) / max((_e2169 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2175 = A_2;
                                    param_437 = _e2175;
                                    let _e2176 = C_1;
                                    param_438 = _e2176;
                                    let _e2177 = a1_;
                                    param_439 = _e2177;
                                    param_440 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_437), (&param_438), (&param_439), (&param_440));
                                    let _e2178 = param_437;
                                    A_2 = _e2178;
                                    let _e2179 = param_438;
                                    C_1 = _e2179;
                                    let _e2180 = A_2;
                                    param_441 = _e2180;
                                    let _e2181 = C_1;
                                    param_442 = _e2181;
                                    let _e2182 = gInT;
                                    param_443 = _e2182;
                                    let _e2183 = gc_1;
                                    param_444 = _e2183;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_441), (&param_442), (&param_443), (&param_444));
                                    let _e2184 = param_441;
                                    A_2 = _e2184;
                                    let _e2185 = param_442;
                                    C_1 = _e2185;
                                    let _e2186 = r5_;
                                    if (_e2186 > 0.45f) {
                                        let _e2188 = r5_;
                                        cx = select(-1f, 1f, (_e2188 > 0.72f));
                                        let _e2191 = r5_;
                                        let _e2193 = r5_;
                                        cy = select(-1f, 1f, ((_e2191 > 0.58f) && (_e2193 < 0.86f)));
                                        let _e2197 = cx;
                                        let _e2198 = cy;
                                        let _e2200 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2197, _e2198) * _e2200);
                                        let _e2202 = p_12;
                                        let _e2203 = cc_1;
                                        let _e2206 = mh;
                                        dl_2 = max((length((_e2202 - _e2203)) / (_e2206 * 0.5f)), 0.000001f);
                                        let _e2210 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2210, 1.6f))));
                                        let _e2215 = A_2;
                                        param_445 = _e2215;
                                        let _e2216 = C_1;
                                        param_446 = _e2216;
                                        let _e2217 = lk;
                                        param_447 = _e2217;
                                        let _e2218 = lc;
                                        param_448 = _e2218;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_445), (&param_446), (&param_447), (&param_448));
                                        let _e2219 = param_445;
                                        A_2 = _e2219;
                                        let _e2220 = param_446;
                                        C_1 = _e2220;
                                    }
                                    let _e2221 = A_2;
                                    innerA = _e2221;
                                    let _e2222 = C_1;
                                    innerC = _e2222;
                                } else {
                                    let _e2223 = (*st_1);
                                    if (_e2223 == 9i) {
                                        let _e2226 = (*outSize_4)[1u];
                                        let _e2228 = (*outSize_4)[0u];
                                        pt = (_e2226 > _e2228);
                                        let _e2230 = pt;
                                        if _e2230 {
                                            let _e2231 = p_12;
                                            local_20 = _e2231.yx;
                                        } else {
                                            let _e2233 = p_12;
                                            local_20 = _e2233;
                                        }
                                        let _e2234 = local_20;
                                        pq = _e2234;
                                        let _e2235 = pt;
                                        if _e2235 {
                                            let _e2236 = (*hp_1);
                                            local_21 = _e2236.yx;
                                        } else {
                                            let _e2238 = (*hp_1);
                                            local_21 = _e2238;
                                        }
                                        let _e2239 = local_21;
                                        hq = _e2239;
                                        let _e2240 = pt;
                                        if _e2240 {
                                            let _e2241 = (*cv_1);
                                            local_22 = _e2241.yx;
                                        } else {
                                            let _e2243 = (*cv_1);
                                            local_22 = _e2243;
                                        }
                                        let _e2244 = local_22;
                                        Cq = (_e2244 * 0.5f);
                                        let _e2246 = seed_3;
                                        param_449 = _e2246;
                                        param_450 = 1f;
                                        let _e2247 = frHv_u0028_f1_u003b_f1_u003b((&param_449), (&param_450));
                                        s0_1 = _e2247;
                                        let _e2248 = seed_3;
                                        param_451 = _e2248;
                                        param_452 = 2f;
                                        let _e2249 = frHv_u0028_f1_u003b_f1_u003b((&param_451), (&param_452));
                                        s1_ = _e2249;
                                        let _e2250 = seed_3;
                                        param_453 = _e2250;
                                        param_454 = 3f;
                                        let _e2251 = frHv_u0028_f1_u003b_f1_u003b((&param_453), (&param_454));
                                        s2_ = _e2251;
                                        let _e2252 = seed_3;
                                        param_455 = _e2252;
                                        param_456 = 4f;
                                        let _e2253 = frHv_u0028_f1_u003b_f1_u003b((&param_455), (&param_456));
                                        s3_ = _e2253;
                                        let _e2254 = seed_3;
                                        param_457 = _e2254;
                                        param_458 = 5f;
                                        let _e2255 = frHv_u0028_f1_u003b_f1_u003b((&param_457), (&param_458));
                                        s4_ = _e2255;
                                        let _e2256 = s0_1;
                                        let _e2259 = mh;
                                        let _e2263 = unnamed_1.B_P[86i];
                                        let _e2265 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2256)) * _e2259) + ((_e2263 * 0.3f) * _e2265));
                                        let _e2268 = p_12;
                                        param_459 = _e2268;
                                        let _e2269 = (*hp_1);
                                        param_460 = _e2269;
                                        let _e2270 = rP_3;
                                        param_461 = _e2270;
                                        let _e2271 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_459), (&param_460), (&param_461));
                                        sd = _e2271;
                                        let _e2272 = aa;
                                        param_462 = -(_e2272);
                                        let _e2274 = aa;
                                        param_463 = _e2274;
                                        let _e2275 = sd;
                                        param_464 = _e2275;
                                        let _e2276 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_462), (&param_463), (&param_464));
                                        cov_1 = (1f - _e2276);
                                        let _e2279 = Cq[1u];
                                        let _e2281 = hq[1u];
                                        let _e2283 = (*T_2);
                                        band_1 = min((_e2279 - _e2281), (_e2283 * 1.9f));
                                        let _e2286 = col_1;
                                        fc = _e2286;
                                        let _e2287 = band_1;
                                        let _e2288 = s1_;
                                        pitch = (_e2287 * mix(1f, 1.28f, _e2288));
                                        let _e2292 = pq[0u];
                                        let _e2293 = pitch;
                                        k_10 = floor(((_e2292 / _e2293) + 0.5f));
                                        let _e2298 = pq[0u];
                                        let _e2299 = k_10;
                                        let _e2300 = pitch;
                                        lx = (_e2298 - (_e2299 * _e2300));
                                        let _e2304 = pq[1u];
                                        let _e2307 = hq[1u];
                                        let _e2308 = band_1;
                                        ly = (abs(_e2304) - (_e2307 + (_e2308 * 0.42f)));
                                        let _e2312 = pitch;
                                        let _e2313 = s2_;
                                        let _e2316 = band_1;
                                        let _e2317 = s2_;
                                        holeHp = vec2<f32>((_e2312 * mix(0.24f, 0.34f, _e2313)), (_e2316 * mix(0.17f, 0.22f, _e2317)));
                                        let _e2321 = lx;
                                        let _e2322 = ly;
                                        let _e2324 = band_1;
                                        let _e2325 = s3_;
                                        param_465 = vec2<f32>(_e2321, _e2322);
                                        let _e2328 = holeHp;
                                        param_466 = _e2328;
                                        param_467 = (_e2324 * mix(0.03f, 0.12f, _e2325));
                                        let _e2329 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_465), (&param_466), (&param_467));
                                        hole = _e2329;
                                        let _e2331 = hq[1u];
                                        let _e2333 = pq[1u];
                                        inBandZ = step(_e2331, abs(_e2333));
                                        let _e2336 = fc;
                                        let _e2337 = aa;
                                        param_468 = -(_e2337);
                                        let _e2339 = aa;
                                        param_469 = _e2339;
                                        let _e2340 = hole;
                                        param_470 = _e2340;
                                        let _e2341 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_468), (&param_469), (&param_470));
                                        let _e2343 = inBandZ;
                                        fc = mix(_e2336, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2341) * _e2343)));
                                        let _e2347 = s4_;
                                        mir_1 = (_e2347 > 0.5f);
                                        let _e2349 = seed_3;
                                        param_471 = _e2349;
                                        param_472 = 6f;
                                        let _e2350 = frHv_u0028_f1_u003b_f1_u003b((&param_471), (&param_472));
                                        sw_1 = (_e2350 > 0.5f);
                                        let _e2352 = band_1;
                                        h_7 = (_e2352 * 0.15f);
                                        let _e2355 = hq[1u];
                                        let _e2356 = band_1;
                                        yl = (_e2355 + (_e2356 * 0.8f));
                                        let _e2359 = mir_1;
                                        if _e2359 {
                                            let _e2361 = hq[0u];
                                            let _e2364 = pq[0u];
                                            local_23 = ((_e2361 * 0.9f) - _e2364);
                                        } else {
                                            let _e2367 = pq[0u];
                                            let _e2369 = hq[0u];
                                            local_23 = (_e2367 + (_e2369 * 0.9f));
                                        }
                                        let _e2372 = local_23;
                                        run_1 = _e2372;
                                        let _e2373 = sw_1;
                                        let _e2375 = run_1;
                                        let _e2377 = pq[1u];
                                        let _e2379 = yl;
                                        param_473 = select(0i, 1i, _e2373);
                                        param_474 = vec2<f32>(_e2375, (abs(_e2377) - _e2379));
                                        let _e2382 = h_7;
                                        param_475 = _e2382;
                                        let _e2383 = (*txtW);
                                        param_476 = _e2383;
                                        let _e2384 = (*zoom_2);
                                        param_477 = _e2384;
                                        let _e2385 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        top = _e2385;
                                        let _e2386 = sw_1;
                                        let _e2388 = run_1;
                                        let _e2390 = pq[1u];
                                        let _e2392 = yl;
                                        param_478 = select(1i, 0i, _e2386);
                                        param_479 = vec2<f32>(_e2388, (abs(_e2390) - _e2392));
                                        let _e2395 = h_7;
                                        param_480 = _e2395;
                                        let _e2396 = (*txtW);
                                        param_481 = _e2396;
                                        let _e2397 = (*zoom_2);
                                        param_482 = _e2397;
                                        let _e2398 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482));
                                        bot = _e2398;
                                        let _e2400 = pq[1u];
                                        let _e2402 = top;
                                        let _e2403 = bot;
                                        txt_1 = select(_e2403, _e2402, (_e2400 > 0f));
                                        let _e2405 = fc;
                                        let _e2406 = (*txtC);
                                        let _e2407 = txt_1;
                                        let _e2408 = inBandZ;
                                        let _e2411 = pq[0u];
                                        let _e2414 = hq[0u];
                                        fc = mix(_e2405, _e2406, vec3((((_e2407 * _e2408) * step(abs(_e2411), (_e2414 * 0.96f))) * 0.92f)));
                                        let _e2421 = sd;
                                        let _e2425 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2421), 0f)) / max((_e2425 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2431 = shadow;
                                        let _e2433 = fc;
                                        fc = (_e2433 * (1f - _e2431));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2435 = cov_1;
    aOut = (1f - _e2435);
    let _e2437 = cov_1;
    let _e2438 = innerA;
    aIn = (_e2437 * _e2438);
    let _e2440 = aOut;
    let _e2441 = aIn;
    a_14 = (_e2440 + _e2441);
    let _e2443 = a_14;
    if (_e2443 > 0.0001f) {
        let _e2445 = fc;
        let _e2446 = aOut;
        let _e2448 = innerC;
        let _e2449 = aIn;
        let _e2452 = a_14;
        local_24 = (((_e2445 * _e2446) + (_e2448 * _e2449)) / vec3(_e2452));
    } else {
        let _e2455 = fc;
        local_24 = _e2455;
    }
    let _e2456 = local_24;
    rgb_2 = _e2456;
    let _e2457 = rgb_2;
    let _e2458 = a_14;
    return vec4<f32>(_e2457.x, _e2457.y, _e2457.z, _e2458);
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

    let _e603 = (*dO_2);
    param_483 = _e603;
    let _e605 = (*g_2).cen;
    param_484 = _e605;
    let _e607 = (*g_2).hp;
    param_485 = _e607;
    let _e609 = (*g_2).T;
    param_486 = _e609;
    let _e611 = (*g_2).st;
    param_487 = _e611;
    let _e612 = (*outSize_5);
    param_488 = _e612;
    let _e614 = (*g_2).cv;
    param_489 = _e614;
    let _e615 = (*zoom_3);
    param_490 = _e615;
    let _e616 = (*txtW_1);
    param_491 = _e616;
    let _e617 = (*txtC_1);
    param_492 = _e617;
    let _e618 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492));
    return _e618;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e591 = (*st_2);
    if (_e591 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e593 = (*st_2);
        if (_e593 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e595 = (*st_2);
            if (_e595 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e597 = (*st_2);
                if (_e597 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e599 = (*st_2);
                    if (_e599 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e601 = (*st_2);
                        if (_e601 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e603 = (*st_2);
                            if (_e603 == 9i) {
                                let _e605 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e605));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e608 = m_6;
    let _e609 = (*T_3);
    return (_e608 * _e609);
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

    let _e599 = (*enabled);
    phi_602_ = _e599;
    if _e599 {
        let _e602 = unnamed_1.B_P[80i];
        phi_602_ = (_e602 > 0.5f);
    }
    let _e605 = phi_602_;
    g_3.on = _e605;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e612 = (*outSize_6);
    g_3.cv = _e612;
    let _e615 = g_3.on;
    if !(_e615) {
        let _e617 = g_3;
        return _e617;
    }
    let _e620 = unnamed_1.B_P[82i];
    eq = (_e620 > 0.5f);
    let _e624 = unnamed_1.B_P[80i];
    g_3.st = i32((_e624 + 0.5f));
    let _e629 = (*outSize_6)[0u];
    let _e631 = (*outSize_6)[1u];
    let _e635 = unnamed_1.B_P[81i];
    g_3.T = (min(_e629, _e631) * (0.012f + (0.2f * _e635)));
    let _e641 = (*outSize_6)[1u];
    let _e643 = (*outSize_6)[0u];
    let _e646 = g_3.st;
    param_493 = _e646;
    let _e648 = g_3.T;
    param_494 = _e648;
    param_495 = (_e641 > _e643);
    let _e649 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_493), (&param_494), (&param_495));
    mg = _e649;
    let _e650 = eq;
    if _e650 {
        let _e651 = (*canvasSize);
        g_3.cv = _e651;
        let _e654 = (*canvasSize)[0u];
        let _e655 = (_e654 < 0.5f);
        phi_672_ = _e655;
        if !(_e655) {
            let _e658 = (*canvasSize)[1u];
            phi_672_ = (_e658 < 0.5f);
        }
        let _e661 = phi_672_;
        if _e661 {
            let _e663 = (*outSize_6)[0u];
            let _e665 = mg[0u];
            let _e669 = (*outSize_6)[1u];
            let _e671 = mg[1u];
            let _e674 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e663 + (2f * _e665)), ((_e669 + _e671) + _e674)) + vec2(0.5f)));
        }
    }
    let _e682 = (*outSize_6)[0u];
    let _e684 = mg[0u];
    let _e688 = (*outSize_6)[0u];
    scx = ((_e682 - (2f * _e684)) / _e688);
    let _e691 = (*outSize_6)[1u];
    let _e693 = mg[1u];
    let _e696 = mg[2u];
    let _e699 = (*outSize_6)[1u];
    scy = (((_e691 - _e693) - _e696) / _e699);
    let _e701 = eq;
    if _e701 {
        local_25 = 1f;
    } else {
        let _e702 = scx;
        let _e703 = scy;
        local_25 = max(min(_e702, _e703), 0.05f);
    }
    let _e706 = local_25;
    g_3.sc = _e706;
    let _e709 = mg[2u];
    let _e711 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e709 - _e711) * 0.5f));
    let _e716 = (*outSize_6);
    let _e719 = g_3.sc;
    g_3.hp = ((_e716 * 0.5f) * _e719);
    let _e722 = g_3;
    return _e722;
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
    var w_4: vec3<f32>;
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
    var local_30: f32;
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
    var d_2: vec3<f32>;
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
    var local_31: f32;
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
    var local_32: f32;
    var colAmt: f32;
    var amul: f32;
    var local_33: f32;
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
    var phi_9969_: bool;
    var phi_9977_: bool;

    let _e903 = gl_GlobalInvocationID_1;
    let _e906 = unnamed.TILE;
    gid = (_e903.xy + _e906.xy);
    let _e911 = unnamed_5.B_X.outW;
    let _e914 = unnamed_5.B_X.outH;
    outSize_7 = vec2<f32>(_e911, _e914);
    let _e918 = unnamed_5.B_X.canvasW;
    let _e921 = unnamed_5.B_X.canvasH;
    let _e925 = unnamed_5.B_X.frOn;
    let _e927 = outSize_7;
    param_496 = _e927;
    param_497 = vec2<f32>(_e918, _e921);
    param_498 = (_e925 > 0.5f);
    let _e928 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_496), (&param_497), (&param_498));
    fg = _e928;
    let _e930 = fg.cv;
    cvSize = _e930;
    let _e932 = gid[0u];
    let _e935 = cvSize[0u];
    let _e936 = (f32(_e932) >= _e935);
    phi_8074_ = _e936;
    if !(_e936) {
        let _e939 = gid[1u];
        let _e942 = cvSize[1u];
        phi_8074_ = (f32(_e939) >= _e942);
    }
    let _e945 = phi_8074_;
    if _e945 {
        return;
    }
    let _e946 = textureDimensions(T_src, 0i);
    let _e951 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e946).x)), f32(bitcast<u32>(vec2<i32>(_e951).y)));
    let _e958 = gid[0u];
    let _e962 = cvSize[0u];
    let _e966 = cvSize[1u];
    let _e969 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e958) + 0.5f) - (0.5f * _e962)), (((0.5f * _e966) - f32(_e969)) - 0.5f));
    let _e975 = fg.on;
    if _e975 {
        let _e976 = dO_3;
        let _e978 = fg.cen;
        let _e981 = fg.sc;
        local_26 = ((_e976 - _e978) / vec2(_e981));
    } else {
        let _e984 = dO_3;
        local_26 = _e984;
    }
    let _e985 = local_26;
    dU = _e985;
    let _e987 = dU[0u];
    let _e989 = dU[1u];
    dP = vec2<f32>(_e987, -(_e989));
    let _e992 = dP;
    let _e995 = unnamed_5.B_X.offX;
    let _e998 = unnamed_5.B_X.offY;
    dd = (_e992 + vec2<f32>(_e995, _e998));
    let _e1001 = size_3;
    let _e1005 = unnamed_5.B_X.m0_;
    let _e1007 = dd[0u];
    let _e1011 = unnamed_5.B_X.m1_;
    let _e1013 = dd[1u];
    let _e1018 = unnamed_5.B_X.m2_;
    let _e1020 = dd[0u];
    let _e1024 = unnamed_5.B_X.m3_;
    let _e1026 = dd[1u];
    sp_3 = ((_e1001 * 0.5f) + vec2<f32>(((_e1005 * _e1007) + (_e1011 * _e1013)), ((_e1018 * _e1020) + (_e1024 * _e1026))));
    let _e1031 = sp_3;
    let _e1032 = size_3;
    uv_10 = (_e1031 / _e1032);
    let _e1034 = dP;
    let _e1035 = outSize_7;
    fuv_4 = ((_e1034 / _e1035) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e1040 = fg.on;
    if _e1040 {
        let _e1043 = unnamed_5.B_X.ftw0_;
        let _e1046 = unnamed_5.B_X.ftw1_;
        let _e1049 = unnamed_5.B_X.ftw2_;
        let _e1053 = unnamed_5.B_X.ftc0_;
        let _e1056 = unnamed_5.B_X.ftc1_;
        let _e1059 = unnamed_5.B_X.ftc2_;
        let _e1061 = dO_3;
        param_499 = _e1061;
        let _e1062 = fg;
        param_500 = _e1062;
        let _e1063 = outSize_7;
        param_501 = _e1063;
        param_502 = 1f;
        param_503 = vec4<f32>(_e1043, _e1046, _e1049, 1f);
        param_504 = vec3<f32>(_e1053, _e1056, _e1059);
        let _e1064 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_499), (&param_500), (&param_501), (&param_502), (&param_503), (&param_504));
        frL = _e1064;
        let _e1067 = unnamed_5.B_X.frEdge;
        if (_e1067 > 0.5f) {
            let _e1069 = frL;
            param_505 = _e1069;
            let _e1070 = dO_3;
            param_506 = _e1070;
            let _e1072 = fg.cv;
            param_507 = _e1072;
            param_508 = 1f;
            let _e1073 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_505), (&param_506), (&param_507), (&param_508));
            frL = _e1073;
        }
    }
    let _e1075 = fuv_4[0u];
    let _e1076 = (_e1075 >= 0f);
    phi_8239_ = _e1076;
    if _e1076 {
        let _e1078 = fuv_4[0u];
        phi_8239_ = (_e1078 <= 1f);
    }
    let _e1081 = phi_8239_;
    phi_8245_ = _e1081;
    if _e1081 {
        let _e1083 = fuv_4[1u];
        phi_8245_ = (_e1083 >= 0f);
    }
    let _e1086 = phi_8245_;
    phi_8251_ = _e1086;
    if _e1086 {
        let _e1088 = fuv_4[1u];
        phi_8251_ = (_e1088 <= 1f);
    }
    let _e1091 = phi_8251_;
    inCrop = _e1091;
    let _e1092 = size_3;
    ep = (vec2(1.5f) / _e1092);
    let _e1095 = inCrop;
    let _e1096 = !(_e1095);
    phi_8267_ = _e1096;
    if !(_e1096) {
        let _e1099 = uv_10[0u];
        let _e1101 = ep[0u];
        phi_8267_ = (_e1099 < -(_e1101));
    }
    let _e1105 = phi_8267_;
    phi_8277_ = _e1105;
    if !(_e1105) {
        let _e1108 = uv_10[1u];
        let _e1110 = ep[1u];
        phi_8277_ = (_e1108 < -(_e1110));
    }
    let _e1114 = phi_8277_;
    phi_8287_ = _e1114;
    if !(_e1114) {
        let _e1117 = uv_10[0u];
        let _e1119 = ep[0u];
        phi_8287_ = (_e1117 > (1f + _e1119));
    }
    let _e1123 = phi_8287_;
    phi_8297_ = _e1123;
    if !(_e1123) {
        let _e1126 = uv_10[1u];
        let _e1128 = ep[1u];
        phi_8297_ = (_e1126 > (1f + _e1128));
    }
    let _e1132 = phi_8297_;
    if _e1132 {
        let _e1134 = fg.on;
        if !(_e1134) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1138 = unnamed_5.B_X.hdr;
            if (_e1138 < 0.5f) {
                let _e1140 = gid;
                let _e1143 = unnamed.TILE;
                let _e1147 = bgc;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1140) - bitcast<vec2<i32>>(_e1143.xy)), _e1147);
            } else {
                let _e1148 = gid;
                let _e1151 = unnamed.TILE;
                let _e1157 = unnamed_5.B_X.r5_;
                if (_e1157 > 0.5f) {
                    let _e1159 = bgc;
                    param_509 = _e1159.xyz;
                    let _e1161 = srgb2p3_u0028_vf3_u003b((&param_509));
                    local_27 = _e1161;
                } else {
                    let _e1162 = bgc;
                    local_27 = _e1162.xyz;
                }
                let _e1164 = local_27;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1148) - bitcast<vec2<i32>>(_e1151.xy)), vec4<f32>(_e1164.x, _e1164.y, _e1164.z, 1f));
                let _e1169 = gid;
                let _e1172 = unnamed.TILE;
                let _e1176 = bgc;
                param_510 = _e1176.xyz;
                let _e1178 = s2l_u0028_vf3_u003b((&param_510));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1169) - bitcast<vec2<i32>>(_e1172.xy)), vec4<f32>(_e1178.x, _e1178.y, _e1178.z, 1f));
            }
            return;
        }
        let _e1183 = frL;
        fo = clamp(_e1183.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1188 = unnamed_5.B_X.hdr;
        if (_e1188 < 0.5f) {
            let _e1190 = gid;
            let _e1193 = unnamed.TILE;
            let _e1197 = fo;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1190) - bitcast<vec2<i32>>(_e1193.xy)), vec4<f32>(_e1197.x, _e1197.y, _e1197.z, 1f));
            return;
        }
        let _e1202 = gid;
        let _e1205 = unnamed.TILE;
        let _e1211 = unnamed_5.B_X.r5_;
        if (_e1211 > 0.5f) {
            let _e1213 = fo;
            param_511 = _e1213;
            let _e1214 = srgb2p3_u0028_vf3_u003b((&param_511));
            local_28 = _e1214;
        } else {
            let _e1215 = fo;
            local_28 = _e1215;
        }
        let _e1216 = local_28;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e1202) - bitcast<vec2<i32>>(_e1205.xy)), vec4<f32>(_e1216.x, _e1216.y, _e1216.z, 1f));
        let _e1221 = gid;
        let _e1224 = unnamed.TILE;
        let _e1228 = fo;
        param_512 = _e1228;
        let _e1229 = s2l_u0028_vf3_u003b((&param_512));
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1221) - bitcast<vec2<i32>>(_e1224.xy)), vec4<f32>(_e1229.x, _e1229.y, _e1229.z, 1f));
        return;
    }
    let _e1235 = size_3[0u];
    let _e1237 = size_3[1u];
    maxdim = max(_e1235, _e1237);
    let _e1239 = uv_10;
    let _e1240 = textureSampleLevel(T_src, sLin, _e1239, 0f);
    param_513 = _e1240;
    let _e1241 = srcFix_u0028_vf4_u003b((&param_513));
    wide0_ = _e1241.xyz;
    let _e1243 = wide0_;
    base_1 = clamp(_e1243, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1247 = unnamed_5.B_X.r4_;
    if (_e1247 > 0.5f) {
        let _e1249 = wide0_;
        let _e1250 = base_1;
        let _e1254 = wide0_[0u];
        let _e1256 = wide0_[1u];
        let _e1258 = wide0_[2u];
        wide = (clamp((_e1249 - _e1250), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1254, min(_e1256, _e1258)))));
    }
    let _e1266 = unnamed_5.B_X.r3_;
    if (_e1266 > 0.5f) {
        let _e1268 = uv_10;
        let _e1269 = textureSampleLevel(T_personT, sLin, _e1268, 0f);
        local_29 = _e1269.x;
    } else {
        local_29 = 0f;
    }
    let _e1271 = local_29;
    pmV = _e1271;
    let _e1274 = unnamed_1.B_P[38i];
    if (_e1274 > 0f) {
        let _e1276 = fuv_4;
        dv_1 = (_e1276 - vec2(0.5f));
        let _e1281 = unnamed_1.B_P[38i];
        ak = (_e1281 * 0.012f);
        let _e1283 = base_1;
        ab_1 = _e1283;
        let _e1286 = unnamed_5.B_X.offX;
        let _e1289 = unnamed_5.B_X.offY;
        o_1 = vec2<f32>(_e1286, _e1289);
        let _e1291 = fuv_4;
        let _e1292 = dv_1;
        let _e1293 = ak;
        let _e1298 = outSize_7;
        let _e1300 = o_1;
        da = ((((_e1291 + (_e1292 * _e1293)) - vec2(0.5f)) * _e1298) + _e1300);
        let _e1302 = fuv_4;
        let _e1303 = dv_1;
        let _e1304 = ak;
        let _e1309 = outSize_7;
        let _e1311 = o_1;
        db = ((((_e1302 - (_e1303 * _e1304)) - vec2(0.5f)) * _e1309) + _e1311);
        let _e1313 = size_3;
        let _e1317 = unnamed_5.B_X.m0_;
        let _e1319 = da[0u];
        let _e1323 = unnamed_5.B_X.m1_;
        let _e1325 = da[1u];
        let _e1330 = unnamed_5.B_X.m2_;
        let _e1332 = da[0u];
        let _e1336 = unnamed_5.B_X.m3_;
        let _e1338 = da[1u];
        let _e1343 = size_3;
        ua = (((_e1313 * 0.5f) + vec2<f32>(((_e1317 * _e1319) + (_e1323 * _e1325)), ((_e1330 * _e1332) + (_e1336 * _e1338)))) / _e1343);
        let _e1345 = size_3;
        let _e1349 = unnamed_5.B_X.m0_;
        let _e1351 = db[0u];
        let _e1355 = unnamed_5.B_X.m1_;
        let _e1357 = db[1u];
        let _e1362 = unnamed_5.B_X.m2_;
        let _e1364 = db[0u];
        let _e1368 = unnamed_5.B_X.m3_;
        let _e1370 = db[1u];
        let _e1375 = size_3;
        ub = (((_e1345 * 0.5f) + vec2<f32>(((_e1349 * _e1351) + (_e1355 * _e1357)), ((_e1362 * _e1364) + (_e1368 * _e1370)))) / _e1375);
        let _e1377 = ua;
        let _e1378 = textureSampleLevel(T_src, sLin, _e1377, 0f);
        param_514 = _e1378;
        let _e1379 = srcFix_u0028_vf4_u003b((&param_514));
        ab_1[0u] = clamp(_e1379.x, 0f, 1f);
        let _e1383 = ub;
        let _e1384 = textureSampleLevel(T_src, sLin, _e1383, 0f);
        param_515 = _e1384;
        let _e1385 = srcFix_u0028_vf4_u003b((&param_515));
        ab_1[2u] = clamp(_e1385.z, 0f, 1f);
        let _e1389 = base_1;
        let _e1390 = ab_1;
        let _e1393 = unnamed_1.B_P[39i];
        base_1 = mix(_e1389, _e1390, vec3(_e1393));
    }
    let _e1398 = unnamed_5.B_X.m0_;
    let _e1401 = unnamed_5.B_X.m1_;
    let _e1404 = unnamed_5.B_X.m2_;
    let _e1407 = unnamed_5.B_X.m3_;
    let _e1409 = base_1;
    param_516 = _e1409;
    let _e1410 = uv_10;
    param_517 = _e1410;
    let _e1411 = fuv_4;
    param_518 = _e1411;
    let _e1412 = outSize_7;
    param_519 = _e1412;
    let _e1413 = size_3;
    param_520 = _e1413;
    param_521 = vec4<f32>(_e1398, _e1401, _e1404, _e1407);
    let _e1414 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521));
    base_1 = _e1414;
    let _e1415 = base_1;
    org = _e1415;
    let _e1416 = base_1;
    c_20 = _e1416;
    let _e1419 = unnamed_1.B_P[6i];
    if (_e1419 > 0f) {
        let _e1422 = outSize_7[0u];
        let _e1424 = outSize_7[1u];
        let _e1428 = unnamed_5.B_X.grainScale;
        let _e1434 = unnamed_5.B_X.grainScale;
        let _e1435 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1422, _e1424) * _e1428) / 1600f))) / (_e1435 * _e1434));
        let _e1439 = uv_10;
        let _e1441 = t_3[0u];
        let _e1444 = textureSampleLevel(T_src, sLin, (_e1439 + vec2<f32>(_e1441, 0f)), 0f);
        param_522 = _e1444;
        let _e1445 = srcFix_u0028_vf4_u003b((&param_522));
        let _e1448 = uv_10;
        let _e1450 = t_3[0u];
        let _e1453 = textureSampleLevel(T_src, sLin, (_e1448 - vec2<f32>(_e1450, 0f)), 0f);
        param_523 = _e1453;
        let _e1454 = srcFix_u0028_vf4_u003b((&param_523));
        let _e1458 = uv_10;
        let _e1460 = t_3[1u];
        let _e1463 = textureSampleLevel(T_src, sLin, (_e1458 + vec2<f32>(0f, _e1460)), 0f);
        param_524 = _e1463;
        let _e1464 = srcFix_u0028_vf4_u003b((&param_524));
        let _e1468 = uv_10;
        let _e1470 = t_3[1u];
        let _e1473 = textureSampleLevel(T_src, sLin, (_e1468 - vec2<f32>(0f, _e1470)), 0f);
        param_525 = _e1473;
        let _e1474 = srcFix_u0028_vf4_u003b((&param_525));
        bl_1 = ((((clamp(_e1445.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1454.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1464.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1474.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1479 = c_20;
        let _e1480 = bl_1;
        let _e1484 = unnamed_1.B_P[6i];
        let _e1487 = c_20;
        c_20 = (_e1487 + (((_e1479 - _e1480) * _e1484) * 2f));
    }
    let _e1491 = unnamed_1.B_P[7i];
    if (abs(_e1491) > 0.001f) {
        let _e1494 = maxdim;
        lod_10 = clamp(log2((_e1494 / 120f)), 2f, 9f);
        let _e1498 = uv_10;
        let _e1499 = lod_10;
        let _e1502 = unnamed_5.B_X.blurScale;
        let _e1505 = textureSampleLevel(T_blurT, sLin, _e1498, max((_e1499 - _e1502), 0f));
        bl_2 = clamp(_e1505.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1508 = c_20;
        lb = dot(_e1508, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1510 = bl_2;
        lbl = dot(_e1510, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1512 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1512, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1520 = lb;
        let _e1521 = lbl;
        let _e1525 = unnamed_1.B_P[7i];
        let _e1528 = mm;
        let _e1530 = c_20;
        c_20 = (_e1530 + vec3(((((_e1520 - _e1521) * _e1525) * 1.6f) * _e1528)));
    }
    let _e1535 = unnamed_5.B_X.r0_;
    if (_e1535 > 0.5f) {
        let _e1537 = c_20;
        param_526 = _e1537;
        let _e1538 = uv_10;
        param_527 = _e1538;
        let _e1539 = fuv_4;
        param_528 = _e1539;
        let _e1540 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_526), (&param_527), (&param_528));
        c_20 = _e1540;
    }
    let _e1543 = unnamed_1.B_P[20i];
    let _e1544 = (_e1543 > 0f);
    phi_8812_ = _e1544;
    if !(_e1544) {
        let _e1548 = unnamed_1.B_P[26i];
        phi_8812_ = (_e1548 > 0f);
    }
    let _e1551 = phi_8812_;
    if _e1551 {
        let _e1552 = maxdim;
        texLong = _e1552;
        let _e1555 = unnamed_1.B_P[20i];
        if (_e1555 > 0f) {
            let _e1557 = c_20;
            c0_ = _e1557;
            let _e1558 = texLong;
            let _e1561 = unnamed_1.B_P[21i];
            let _e1567 = uv_10;
            param_529 = _e1567;
            param_530 = clamp(log2((_e1558 * (0.012f + (0.05f * _e1561)))), 2f, 9f);
            let _e1568 = size_3;
            param_531 = _e1568;
            let _e1571 = unnamed_5.B_X.blurScale;
            param_532 = _e1571;
            let _e1572 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_529), (&param_530), (&param_531), (&param_532));
            bl_3 = _e1572;
            let _e1573 = bl_3;
            let _e1574 = bl_3;
            gc_2 = (_e1573 * smoothstep(0.2f, 0.85f, dot(_e1574, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1578 = c_20;
            let _e1581 = gc_2;
            let _e1584 = unnamed_1.B_P[20i];
            c_20 = (vec3(1f) - ((vec3(1f) - _e1578) * (vec3(1f) - clamp(((_e1581 * _e1584) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1593 = c_20;
            let _e1594 = bl_3;
            let _e1597 = unnamed_1.B_P[20i];
            c_20 = mix(_e1593, _e1594, vec3((_e1597 * 0.18f)));
            let _e1601 = c0_;
            let _e1602 = c_20;
            let _e1605 = unnamed_1.B_P[22i];
            c_20 = mix(_e1601, _e1602, vec3(_e1605));
        }
        let _e1610 = unnamed_1.B_P[26i];
        if (_e1610 > 0f) {
            let _e1612 = texLong;
            let _e1615 = unnamed_1.B_P[27i];
            let _e1621 = uv_10;
            param_533 = _e1621;
            param_534 = clamp(log2((_e1612 * (0.012f + (0.036f * _e1615)))), 2f, 9f);
            let _e1622 = size_3;
            param_535 = _e1622;
            let _e1625 = unnamed_5.B_X.blurScale;
            param_536 = _e1625;
            let _e1626 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_533), (&param_534), (&param_535), (&param_536));
            hb_1 = _e1626;
            let _e1627 = hb_1;
            let _e1633 = unnamed_1.B_P[26i];
            let _e1637 = unnamed_1.B_P[28i];
            let _e1640 = c_20;
            c_20 = (_e1640 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1627, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1633) * _e1637) * 0.6f));
        }
    }
    let _e1644 = unnamed_1.B_P[23i];
    if (_e1644 > 0f) {
        let _e1646 = c_20;
        d0_ = _e1646;
        let _e1647 = maxdim;
        let _e1650 = unnamed_1.B_P[24i];
        let _e1656 = uv_10;
        param_537 = _e1656;
        param_538 = clamp(log2((_e1647 * (0.01f + (0.075f * _e1650)))), 2f, 9f);
        let _e1657 = size_3;
        param_539 = _e1657;
        let _e1660 = unnamed_5.B_X.blurScale;
        param_540 = _e1660;
        let _e1661 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_537), (&param_538), (&param_539), (&param_540));
        bd = _e1661;
        let _e1662 = bd;
        lbd = dot(_e1662, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1664 = lbd;
        let _e1666 = bd;
        let _e1669 = unnamed_1.B_P[23i];
        let _e1676 = unnamed_1.B_P[23i];
        bs = (mix(vec3(_e1664), _e1666, vec3((1f + (0.3f * _e1669)))) * (1f + (0.45f * _e1676)));
        let _e1680 = c_20;
        let _e1683 = bs;
        let _e1686 = unnamed_1.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1680) * (vec3(1f) - clamp((_e1683 * (0.85f * _e1686)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1695 = c_20;
        let _e1696 = bd;
        let _e1699 = unnamed_1.B_P[23i];
        soft = mix(_e1695, _e1696, vec3((0.62f * _e1699)));
        let _e1703 = scr;
        let _e1704 = soft;
        c_20 = mix(_e1703, _e1704, vec3(0.45f));
        let _e1707 = c_20;
        let _e1708 = c_20;
        let _e1713 = unnamed_1.B_P[23i];
        c_20 = mix(_e1707, vec3(dot(_e1708, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1713)));
        let _e1717 = d0_;
        let _e1718 = c_20;
        let _e1721 = unnamed_1.B_P[25i];
        c_20 = mix(_e1717, _e1718, vec3(_e1721));
    }
    let _e1727 = unnamed_2.B_LY[0i][0u];
    if (_e1727 > 0.5f) {
        let _e1729 = c_20;
        param_541 = _e1729;
        let _e1730 = fuv_4;
        param_542 = _e1730;
        param_543 = 0i;
        let _e1731 = outSize_7;
        param_544 = _e1731;
        let _e1734 = unnamed_5.B_X.dustLod;
        param_545 = _e1734;
        let _e1735 = pmV;
        param_546 = _e1735;
        let _e1736 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_541), (&param_542), (&param_543), (&param_544), (&param_545), (&param_546));
        cl0_ = _e1736;
        let _e1737 = cl0_;
        let _e1738 = c_20;
        let _e1740 = org;
        org = (_e1740 + (_e1737 - _e1738));
        let _e1742 = cl0_;
        c_20 = _e1742;
    }
    let _e1745 = unnamed_5.B_X.lutAmt;
    if (_e1745 > 0f) {
        let _e1747 = c_20;
        q_8 = ((clamp(_e1747, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1752 = q_8;
        let _e1753 = textureSampleLevel(T_lut, sLin, _e1752, 0f);
        lc_1 = _e1753.xyz;
        let _e1755 = c_20;
        let _e1756 = lc_1;
        let _e1757 = c_20;
        let _e1761 = unnamed_5.B_X.lutAmt;
        o_2 = (_e1755 + ((_e1756 - _e1757) * _e1761));
        let _e1766 = unnamed_5.B_X.lutAmt;
        if (_e1766 > 1f) {
            let _e1768 = o_2;
            yo = dot(_e1768, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1770 = c_20;
            let _e1771 = c_20;
            cc_2 = (_e1770 - vec3(dot(_e1771, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1775 = o_2;
            let _e1776 = yo;
            co = (_e1775 - vec3(_e1776));
            let _e1779 = cc_2;
            n_2 = length(_e1779);
            let _e1781 = n_2;
            if (_e1781 > 0.00001f) {
                let _e1783 = cc_2;
                let _e1784 = n_2;
                u_1 = (_e1783 / vec3(_e1784));
                let _e1787 = lc_1;
                let _e1788 = lc_1;
                let _e1792 = u_1;
                pf = min(dot((_e1787 - vec3(dot(_e1788, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1792), 0f);
                let _e1795 = co;
                let _e1796 = u_1;
                po = dot(_e1795, _e1796);
                let _e1798 = po;
                let _e1799 = pf;
                if (_e1798 < _e1799) {
                    let _e1801 = pf;
                    let _e1802 = po;
                    let _e1804 = u_1;
                    let _e1806 = co;
                    co = (_e1806 + (_e1804 * (_e1801 - _e1802)));
                }
            }
            let _e1808 = yo;
            let _e1809 = co;
            o_2 = (vec3(_e1808) + _e1809);
        }
        let _e1812 = o_2;
        c_20 = clamp(_e1812, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e1814 = c_20;
    param_547 = _e1814;
    let _e1815 = toLin22_u0028_vf3_u003b((&param_547));
    lin = _e1815;
    let _e1818 = unnamed_1.B_P[0i];
    let _e1820 = lin;
    lin = (_e1820 * exp2(_e1818));
    let _e1824 = unnamed_1.B_P[8i];
    let _e1828 = lin[0u];
    lin[0u] = (_e1828 * (1f + (_e1824 * 0.3f)));
    let _e1833 = unnamed_1.B_P[8i];
    let _e1837 = lin[2u];
    lin[2u] = (_e1837 * (1f - (_e1833 * 0.3f)));
    let _e1842 = unnamed_1.B_P[9i];
    let _e1846 = lin[1u];
    lin[1u] = (_e1846 * (1f - (_e1842 * 0.15f)));
    let _e1851 = unnamed_1.B_P[9i];
    let _e1855 = lin[0u];
    lin[0u] = (_e1855 * (1f + (_e1851 * 0.05f)));
    let _e1860 = unnamed_1.B_P[9i];
    let _e1864 = lin[2u];
    lin[2u] = (_e1864 * (1f + (_e1860 * 0.05f)));
    let _e1869 = unnamed_5.B_X.r1_;
    if (_e1869 > 0.5f) {
        let _e1871 = uv_10;
        let _e1872 = textureSampleLevel(T_maskT, sLin, _e1871, 0f);
        mk = _e1872;
        let _e1875 = unnamed_5.B_X.r1_;
        if (_e1875 > 1.5f) {
            let _e1877 = org;
            vv_1 = (_e1877 * 0.5f);
            let _e1879 = vv_1;
            let _e1881 = mk[2u];
            vv_1 = mix(_e1879, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e1881 * 0.75f), 0f, 0.75f)));
            let _e1886 = vv_1;
            let _e1888 = mk[0u];
            vv_1 = mix(_e1886, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e1888 * 0.9f), 0f, 0.9f)));
            let _e1893 = vv_1;
            let _e1895 = mk[1u];
            vv_1 = mix(_e1893, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e1895 * 0.9f), 0f, 0.9f)));
            let _e1902 = unnamed_5.B_X.hdr;
            if (_e1902 < 0.5f) {
                let _e1904 = gid;
                let _e1907 = unnamed.TILE;
                let _e1911 = vv_1;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1904) - bitcast<vec2<i32>>(_e1907.xy)), vec4<f32>(_e1911.x, _e1911.y, _e1911.z, 1f));
            } else {
                let _e1916 = gid;
                let _e1919 = unnamed.TILE;
                let _e1923 = vv_1;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1916) - bitcast<vec2<i32>>(_e1919.xy)), vec4<f32>(_e1923.x, _e1923.y, _e1923.z, 1f));
                let _e1928 = gid;
                let _e1931 = unnamed.TILE;
                let _e1935 = vv_1;
                param_548 = _e1935;
                let _e1936 = s2l_u0028_vf3_u003b((&param_548));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1928) - bitcast<vec2<i32>>(_e1931.xy)), vec4<f32>(_e1936.x, _e1936.y, _e1936.z, 1f));
            }
            return;
        }
        let _e1942 = mk[1u];
        let _e1945 = lin;
        lin = (_e1945 * exp2((-2.2f * _e1942)));
        let _e1947 = lin;
        lc2_ = clamp(_e1947, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1949 = lc2_;
        let _e1953 = mk[0u];
        let _e1960 = lc2_;
        let _e1962 = lin;
        lin = (_e1962 + ((vec3(1f) - pow((vec3(1f) - _e1949), vec3((1f + (1.9f * _e1953))))) - _e1960));
    }
    let _e1966 = unnamed_1.B_P[17i];
    if (_e1966 > 0f) {
        let _e1968 = lin;
        lin0_ = _e1968;
        let _e1969 = fuv_4;
        fr_2 = (length((_e1969 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
        let _e1973 = fr_2;
        let _e1976 = unnamed_1.B_P[18i];
        fo_1 = exp(-(pow((_e1973 / (0.35f + (0.65f * _e1976))), 2f)));
        let _e1983 = lin;
        fl = pow(max(_e1983, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
        let _e1986 = lin;
        let _e1989 = unnamed_1.B_P[17i];
        let _e1991 = fo_1;
        let _e1996 = fl;
        let _e1999 = unnamed_1.B_P[17i];
        let _e2001 = fo_1;
        lin = ((_e1986 * (1f - ((0.8f * _e1989) * (1f - _e1991)))) + (_e1996 * ((2.3f * _e1999) * _e2001)));
        let _e2005 = lin0_;
        let _e2006 = lin;
        let _e2009 = unnamed_1.B_P[19i];
        lin = mix(_e2005, _e2006, vec3(_e2009));
    }
    let _e2014 = unnamed_1.B_P[29i];
    if (_e2014 > 0f) {
        let _e2016 = fuv_4;
        param_549 = _e2016;
        let _e2017 = outSize_7;
        param_550 = _e2017;
        let _e2018 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_549), (&param_550));
        let _e2021 = unnamed_1.B_P[34i];
        let _e2023 = lin;
        lin = (_e2023 + (_e2018 * _e2021));
    }
    let _e2027 = unnamed_1.B_P[17i];
    let _e2030 = unnamed_1.B_P[19i];
    let _e2034 = unnamed_1.B_P[0i];
    let _e2040 = unnamed_1.B_P[29i];
    let _e2044 = unnamed_1.B_P[34i];
    let _e2049 = unnamed_1.B_P[26i];
    let _e2053 = unnamed_1.B_P[28i];
    let _e2058 = unnamed_1.B_P[20i];
    let _e2062 = unnamed_1.B_P[22i];
    let _e2067 = unnamed_1.B_P[23i];
    let _e2071 = unnamed_1.B_P[25i];
    risk = clamp(((((((_e2027 * _e2030) + (0.35f * max(_e2034, 0f))) + ((0.5f * _e2040) * _e2044)) + ((0.4f * _e2049) * _e2053)) + ((0.3f * _e2058) * _e2062)) + ((0.25f * _e2067) * _e2071)), 0f, 1f);
    let _e2075 = risk;
    if (_e2075 > 0f) {
        let _e2077 = risk;
        let _e2080 = lin;
        param_551 = _e2080;
        param_552 = (1f - (0.45f * _e2077));
        let _e2081 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_551), (&param_552));
        lin = _e2081;
    }
    let _e2082 = lin;
    param_553 = _e2082;
    let _e2083 = toSrgb22_u0028_vf3_u003b((&param_553));
    c_20 = _e2083;
    let _e2086 = unnamed_1.B_P[4i];
    wp = (1f - (_e2086 * 0.2f));
    let _e2091 = unnamed_1.B_P[5i];
    bp = (-(_e2091) * 0.1f);
    let _e2094 = c_20;
    let _e2095 = bp;
    let _e2098 = wp;
    let _e2099 = bp;
    c_20 = ((_e2094 - vec3(_e2095)) / vec3((_e2098 - _e2099)));
    let _e2103 = c_20;
    l_9 = dot(_e2103, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2105 = l_9;
    sm_1 = pow(clamp((1f - _e2105), 0f, 1f), 2f);
    let _e2109 = l_9;
    hm = pow(clamp(_e2109, 0f, 1f), 2f);
    let _e2114 = unnamed_1.B_P[3i];
    let _e2116 = sm_1;
    let _e2118 = c_20;
    c_20 = (_e2118 + vec3(((_e2114 * 0.3f) * _e2116)));
    let _e2123 = unnamed_1.B_P[2i];
    let _e2125 = hm;
    let _e2127 = c_20;
    c_20 = (_e2127 + vec3(((_e2123 * 0.3f) * _e2125)));
    let _e2130 = c_20;
    c_20 = max(_e2130, vec3<f32>(0f, 0f, 0f));
    let _e2134 = unnamed_5.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2134, 0.25f, 0.7f), 0.6f);
    let _e2137 = c_20;
    cc_3 = clamp(_e2137, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2139 = cc_3;
    let _e2141 = pv;
    let _e2144 = cc_3;
    let _e2145 = pv;
    let _e2149 = pv;
    let _e2155 = pv;
    let _e2157 = cc_3;
    param_554 = _e2157;
    param_555 = vec3(_e2155);
    let _e2158 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_554), (&param_555));
    param_556 = vec3<f32>(0f, 0f, 0f);
    param_557 = vec3<f32>(1f, 1f, 1f);
    param_558 = _e2158;
    let _e2159 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_556), (&param_557), (&param_558));
    tt_5 = mix(((_e2139 * 0.5f) / vec3(_e2141)), (vec3(0.5f) + (((_e2144 - vec3(_e2145)) * 0.5f) / vec3((1f - _e2149)))), _e2159);
    let _e2161 = tt_5;
    let _e2162 = tt_5;
    let _e2164 = tt_5;
    ss = ((_e2161 * _e2162) * (vec3(3f) - (_e2164 * 2f)));
    let _e2169 = ss;
    let _e2171 = pv;
    let _e2173 = pv;
    let _e2174 = ss;
    let _e2178 = pv;
    let _e2183 = ss;
    param_559 = _e2183;
    param_560 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2184 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_559), (&param_560));
    param_561 = vec3<f32>(0f, 0f, 0f);
    param_562 = vec3<f32>(1f, 1f, 1f);
    param_563 = _e2184;
    let _e2185 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_561), (&param_562), (&param_563));
    sc_4 = mix(((_e2169 * 2f) * _e2171), (vec3(_e2173) + (((_e2174 - vec3(0.5f)) * 2f) * (1f - _e2178))), _e2185);
    let _e2187 = c_20;
    let _e2188 = sc_4;
    let _e2191 = unnamed_1.B_P[1i];
    c_20 = mix(_e2187, _e2188, vec3(clamp(_e2191, 0f, 1f)));
    let _e2197 = unnamed_1.B_P[1i];
    if (_e2197 < 0f) {
        let _e2199 = c_20;
        let _e2200 = pv;
        let _e2204 = pv;
        let _e2205 = pv;
        w_4 = (vec3(1f) - clamp((abs((_e2199 - vec3(_e2200))) / vec3(max(_e2204, (1f - _e2205)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2213 = c_20;
        let _e2214 = pv;
        let _e2218 = unnamed_1.B_P[1i];
        let _e2221 = w_4;
        c_20 = mix(_e2213, vec3(_e2214), (_e2221 * (-(_e2218) * 0.5f)));
    }
    let _e2226 = unnamed_1.B_P[15i];
    if (_e2226 > 0f) {
        let _e2230 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e2230, 0.7f)));
        let _e2234 = c_20;
        let _e2235 = kn;
        over = max((_e2234 - vec3(_e2235)), vec3<f32>(0f, 0f, 0f));
        let _e2239 = c_20;
        let _e2240 = over;
        let _e2242 = kn;
        let _e2244 = over;
        let _e2245 = kn;
        c_20 = ((_e2239 - _e2240) + (tanh((_e2244 / vec3((1f - _e2245)))) * (1f - _e2242)));
    }
    let _e2254 = unnamed_1.B_P[14i];
    if (_e2254 > 0f) {
        let _e2258 = unnamed_1.B_P[14i];
        let _e2261 = unnamed_5.B_X.imgBlack;
        fd = (_e2258 * clamp((1f - (_e2261 / 0.14f)), 0.3f, 1f));
        let _e2268 = unnamed_1.B_P[74i];
        param_564 = (_e2268 / 360f);
        let _e2270 = hue2rgb_u0028_f1_u003b((&param_564));
        let _e2274 = unnamed_1.B_P[75i];
        fog = mix(vec3<f32>(1f, 1f, 1f), (_e2270 * 1.15f), vec3((clamp(_e2274, 0f, 1f) * 0.8f)));
        let _e2279 = c_20;
        let _e2280 = fd;
        let _e2284 = fd;
        let _e2286 = c_20;
        let _e2292 = fog;
        c_20 = ((_e2279 * (1f - (_e2280 * 0.04f))) + ((pow(clamp((vec3(1f) - _e2286), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e2284 * 0.17f)) * _e2292));
    }
    let _e2295 = c_20;
    g0_ = dot(_e2295, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2298 = c_20[0u];
    let _e2300 = c_20[1u];
    let _e2302 = c_20[2u];
    let _e2306 = c_20[0u];
    let _e2308 = c_20[1u];
    let _e2310 = c_20[2u];
    satM = (max(_e2298, max(_e2300, _e2302)) - min(_e2306, min(_e2308, _e2310)));
    let _e2316 = unnamed_1.B_P[10i];
    let _e2320 = unnamed_1.B_P[11i];
    let _e2321 = satM;
    k_11 = ((1f + _e2316) * (1f + (_e2320 * (1f - clamp((_e2321 * 1.5f), 0f, 1f)))));
    let _e2328 = k_11;
    dk_2 = (_e2328 - 1f);
    let _e2330 = dk_2;
    if (_e2330 > 0f) {
        let _e2332 = g0_;
        let _e2336 = g0_;
        let _e2341 = dk_2;
        dk_2 = (_e2341 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2332))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2336)))));
    }
    let _e2343 = dk_2;
    k_11 = (1f + _e2343);
    let _e2345 = g0_;
    let _e2347 = c_20;
    let _e2348 = k_11;
    c_20 = max(mix(vec3(_e2345), _e2347, vec3(_e2348)), vec3<f32>(0f, 0f, 0f));
    let _e2354 = unnamed_1.B_P[17i];
    if (_e2354 > 0f) {
        let _e2356 = c_20;
        gl2_1 = dot(_e2356, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2358 = c_20;
        let _e2359 = gl2_1;
        let _e2361 = gl2_1;
        let _e2366 = unnamed_1.B_P[17i];
        let _e2370 = unnamed_1.B_P[19i];
        c_20 = mix(_e2358, vec3(_e2359), vec3((((smoothstep(0.7f, 1.05f, _e2361) * 0.55f) * _e2366) * _e2370)));
    }
    let _e2376 = unnamed_5.B_X.r2_;
    if (_e2376 > 0.5f) {
        let _e2378 = uv_10;
        let _e2379 = textureSampleLevel(T_maskT, sLin, _e2378, 0f);
        local_30 = _e2379.z;
    } else {
        local_30 = 0f;
    }
    let _e2381 = c_20;
    param_565 = _e2381;
    let _e2382 = uv_10;
    param_566 = _e2382;
    let _e2385 = unnamed_5.B_X.skinGain;
    param_567 = _e2385;
    let _e2386 = size_3;
    param_568 = _e2386;
    let _e2389 = unnamed_5.B_X.blurScale;
    param_569 = _e2389;
    let _e2392 = unnamed_5.B_X.r2_;
    param_570 = _e2392;
    let _e2393 = local_30;
    param_571 = _e2393;
    let _e2394 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_565), (&param_566), (&param_567), (&param_568), (&param_569), (&param_570), (&param_571));
    c_20 = _e2394;
    let _e2397 = unnamed_5.B_X.hslAny;
    if (_e2397 > 0.5f) {
        let _e2399 = c_20;
        param_572 = clamp(_e2399, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2401 = rgb2hsv_u0028_vf3_u003b((&param_572));
        hsv = _e2401;
        let _e2403 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2403);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e2406 = hsv[0u];
        param_573 = _e2406;
        param_574 = 0f;
        let _e2409 = unnamed_1.B_P[90i];
        param_575 = _e2409;
        let _e2412 = unnamed_1.B_P[98i];
        param_576 = _e2412;
        let _e2415 = unnamed_1.B_P[106i];
        param_577 = _e2415;
        let _e2416 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_573), (&param_574), (&param_575), (&param_576), (&param_577));
        let _e2417 = d_2;
        d_2 = (_e2417 + _e2416);
        let _e2420 = hsv[0u];
        param_578 = _e2420;
        param_579 = 30f;
        let _e2423 = unnamed_1.B_P[91i];
        param_580 = _e2423;
        let _e2426 = unnamed_1.B_P[99i];
        param_581 = _e2426;
        let _e2429 = unnamed_1.B_P[107i];
        param_582 = _e2429;
        let _e2430 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_578), (&param_579), (&param_580), (&param_581), (&param_582));
        let _e2431 = d_2;
        d_2 = (_e2431 + _e2430);
        let _e2434 = hsv[0u];
        param_583 = _e2434;
        param_584 = 60f;
        let _e2437 = unnamed_1.B_P[92i];
        param_585 = _e2437;
        let _e2440 = unnamed_1.B_P[100i];
        param_586 = _e2440;
        let _e2443 = unnamed_1.B_P[108i];
        param_587 = _e2443;
        let _e2444 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_583), (&param_584), (&param_585), (&param_586), (&param_587));
        let _e2445 = d_2;
        d_2 = (_e2445 + _e2444);
        let _e2448 = hsv[0u];
        param_588 = _e2448;
        param_589 = 120f;
        let _e2451 = unnamed_1.B_P[93i];
        param_590 = _e2451;
        let _e2454 = unnamed_1.B_P[101i];
        param_591 = _e2454;
        let _e2457 = unnamed_1.B_P[109i];
        param_592 = _e2457;
        let _e2458 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_588), (&param_589), (&param_590), (&param_591), (&param_592));
        let _e2459 = d_2;
        d_2 = (_e2459 + _e2458);
        let _e2462 = hsv[0u];
        param_593 = _e2462;
        param_594 = 180f;
        let _e2465 = unnamed_1.B_P[94i];
        param_595 = _e2465;
        let _e2468 = unnamed_1.B_P[102i];
        param_596 = _e2468;
        let _e2471 = unnamed_1.B_P[110i];
        param_597 = _e2471;
        let _e2472 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_593), (&param_594), (&param_595), (&param_596), (&param_597));
        let _e2473 = d_2;
        d_2 = (_e2473 + _e2472);
        let _e2476 = hsv[0u];
        param_598 = _e2476;
        param_599 = 240f;
        let _e2479 = unnamed_1.B_P[95i];
        param_600 = _e2479;
        let _e2482 = unnamed_1.B_P[103i];
        param_601 = _e2482;
        let _e2485 = unnamed_1.B_P[111i];
        param_602 = _e2485;
        let _e2486 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_598), (&param_599), (&param_600), (&param_601), (&param_602));
        let _e2487 = d_2;
        d_2 = (_e2487 + _e2486);
        let _e2490 = hsv[0u];
        param_603 = _e2490;
        param_604 = 280f;
        let _e2493 = unnamed_1.B_P[96i];
        param_605 = _e2493;
        let _e2496 = unnamed_1.B_P[104i];
        param_606 = _e2496;
        let _e2499 = unnamed_1.B_P[112i];
        param_607 = _e2499;
        let _e2500 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_603), (&param_604), (&param_605), (&param_606), (&param_607));
        let _e2501 = d_2;
        d_2 = (_e2501 + _e2500);
        let _e2504 = hsv[0u];
        param_608 = _e2504;
        param_609 = 320f;
        let _e2507 = unnamed_1.B_P[97i];
        param_610 = _e2507;
        let _e2510 = unnamed_1.B_P[105i];
        param_611 = _e2510;
        let _e2513 = unnamed_1.B_P[113i];
        param_612 = _e2513;
        let _e2514 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_608), (&param_609), (&param_610), (&param_611), (&param_612));
        let _e2515 = d_2;
        d_2 = (_e2515 + _e2514);
        let _e2518 = hsv[0u];
        let _e2520 = d_2[0u];
        let _e2521 = sw_2;
        hsv[0u] = fract((_e2518 + (((_e2520 * _e2521) * 30f) / 360f)));
        let _e2529 = hsv[1u];
        let _e2531 = d_2[1u];
        let _e2532 = sw_2;
        hsv[1u] = clamp((_e2529 * (1f + (_e2531 * _e2532))), 0f, 1f);
        let _e2539 = hsv[2u];
        let _e2541 = d_2[2u];
        let _e2542 = sw_2;
        hsv[2u] = clamp((_e2539 * (1f + ((_e2541 * _e2542) * 0.5f))), 0f, 1f);
        let _e2549 = hsv;
        param_613 = _e2549;
        let _e2550 = hsv2rgb_u0028_vf3_u003b((&param_613));
        c_20 = _e2550;
    }
    let _e2553 = unnamed_1.B_P[75i];
    let _e2554 = (_e2553 > 0f);
    phi_9969_ = _e2554;
    if !(_e2554) {
        let _e2558 = unnamed_1.B_P[77i];
        phi_9969_ = (_e2558 > 0f);
    }
    let _e2561 = phi_9969_;
    phi_9977_ = _e2561;
    if !(_e2561) {
        let _e2565 = unnamed_1.B_P[79i];
        phi_9977_ = (_e2565 > 0f);
    }
    let _e2568 = phi_9977_;
    if _e2568 {
        let _e2569 = c_20;
        c_20 = max(_e2569, vec3<f32>(0f, 0f, 0f));
        let _e2571 = c_20;
        lq = dot(clamp(_e2571, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2574 = lq;
        shM = pow(clamp((1f - _e2574), 0f, 1f), 1.4f);
        let _e2578 = lq;
        hiM = pow(clamp(_e2578, 0f, 1f), 1.4f);
        let _e2581 = lq;
        mdM = (1f - abs(((2f * _e2581) - 1f)));
        let _e2586 = mdM;
        let _e2587 = mdM;
        let _e2589 = mdM;
        mdM = ((_e2586 * _e2587) * (3f - (2f * _e2589)));
        let _e2595 = unnamed_1.B_P[74i];
        param_614 = (_e2595 / 360f);
        let _e2597 = hue2rgb_u0028_f1_u003b((&param_614));
        sc3_ = _e2597;
        let _e2600 = unnamed_1.B_P[76i];
        param_615 = (_e2600 / 360f);
        let _e2602 = hue2rgb_u0028_f1_u003b((&param_615));
        hc3_ = _e2602;
        let _e2605 = unnamed_1.B_P[78i];
        param_616 = (_e2605 / 360f);
        let _e2607 = hue2rgb_u0028_f1_u003b((&param_616));
        mc3_ = _e2607;
        let _e2608 = c_20;
        let _e2609 = sc3_;
        let _e2614 = unnamed_1.B_P[75i];
        let _e2616 = shM;
        let _e2623 = hc3_;
        let _e2628 = unnamed_1.B_P[77i];
        let _e2630 = hiM;
        let _e2637 = mc3_;
        let _e2642 = unnamed_1.B_P[79i];
        let _e2644 = mdM;
        ct = (((_e2608 * (vec3(1f) + ((_e2609 - vec3(1f)) * min(((_e2614 * 0.9f) * _e2616), 1f)))) * (vec3(1f) + ((_e2623 - vec3(1f)) * min(((_e2628 * 0.4f) * _e2630), 1f)))) * (vec3(1f) + ((_e2637 - vec3(1f)) * min(((_e2642 * 0.7f) * _e2644), 1f))));
        let _e2651 = ct;
        let _e2652 = c_20;
        let _e2654 = ct;
        c_20 = (_e2651 * min((dot(_e2652, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2654, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2662 = unnamed_5.B_X.capOn;
    if (_e2662 > 0.5f) {
        let _e2664 = org;
        lo_1 = dot(_e2664, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2666 = c_20;
        lc_2 = dot(_e2666, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2668 = c_20;
        let _e2669 = lc_2;
        cn3_ = (_e2668 - vec3(_e2669));
        let _e2672 = org;
        let _e2673 = lo_1;
        co_1 = length((_e2672 - vec3(_e2673)));
        let _e2677 = cn3_;
        cn = length(_e2677);
        let _e2679 = cn;
        if (_e2679 > 0.0001f) {
            let _e2681 = lc_2;
            lq_1 = clamp(_e2681, 0f, 1f);
            let _e2683 = lq_1;
            let _e2686 = lq_1;
            let _e2692 = unnamed_5.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2683)) * clamp((_e2686 / 0.4f), 0.2f, 1f)) * _e2692);
            let _e2694 = co_1;
            let _e2697 = unnamed_5.B_X.capY;
            let _e2699 = budget;
            allow = ((_e2694 * _e2697) + _e2699);
            let _e2701 = cn;
            let _e2702 = allow;
            xq = (_e2701 / _e2702);
            let _e2704 = xq;
            if (_e2704 < 0.7f) {
                let _e2706 = xq;
                local_31 = _e2706;
            } else {
                let _e2707 = xq;
                local_31 = (0.7f + (0.3f * tanh(((_e2707 - 0.7f) / 0.3f))));
            }
            let _e2713 = local_31;
            yq = _e2713;
            let _e2714 = lc_2;
            let _e2715 = cn3_;
            let _e2716 = yq;
            let _e2717 = allow;
            let _e2719 = cn;
            c_20 = (vec3(_e2714) + (_e2715 * ((_e2716 * _e2717) / _e2719)));
        }
    }
    let _e2726 = unnamed_5.B_X.curveOn;
    if (_e2726 > 0.5f) {
        let _e2728 = c_20;
        q_9 = clamp(_e2728, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2731 = q_9[0u];
        param_617 = _e2731;
        let _e2732 = tbl_u0028_f1_u003b((&param_617));
        param_618 = 256i;
        let _e2734 = q_9[1u];
        param_619 = _e2734;
        let _e2735 = tbl_1_u0028_i1_u003b_f1_u003b((&param_618), (&param_619));
        param_620 = 512i;
        let _e2737 = q_9[2u];
        param_621 = _e2737;
        let _e2738 = tbl_1_u0028_i1_u003b_f1_u003b((&param_620), (&param_621));
        c_20 = vec3<f32>(_e2732, _e2735, _e2738);
    }
    let _e2740 = fuv_4;
    r_7 = (length((_e2740 - vec2(0.5f))) * 1.4142f);
    let _e2747 = unnamed_1.B_P[16i];
    let _e2749 = r_7;
    let _e2753 = c_20;
    c_20 = (_e2753 * (1f + ((_e2747 * 0.8f) * smoothstep(0.25f, 1f, _e2749))));
    let _e2757 = unnamed_1.B_P[35i];
    if (_e2757 > 0f) {
        let _e2760 = fuv_4[0u];
        let _e2762 = fuv_4[1u];
        let _e2765 = outSize_7;
        let _e2768 = outSize_7[0u];
        let _e2770 = outSize_7[1u];
        dq = ((vec2<f32>(_e2760, (1f - _e2762)) * _e2765) / vec2(max(_e2768, _e2770)));
        let _e2774 = dq;
        let _e2777 = unnamed_5.B_X.dustLod;
        let _e2778 = textureSampleLevel(T_dustT, sDust, _e2774, _e2777);
        D_2 = _e2778;
        let _e2781 = unnamed_1.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2781);
        let _e2785 = unnamed_1.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2785);
        let _e2788 = D_2[0u];
        let _e2789 = w1_3;
        let _e2792 = D_2[1u];
        let _e2793 = w2_1;
        lt_1 = clamp(((_e2788 * _e2789) + (_e2792 * _e2793)), 0f, 1f);
        let _e2798 = D_2[2u];
        let _e2799 = w1_3;
        let _e2802 = D_2[3u];
        let _e2803 = w2_1;
        dkk = clamp(((_e2798 * _e2799) + (_e2802 * _e2803)), 0f, 1f);
        let _e2807 = c_20;
        let _e2808 = lt_1;
        let _e2811 = unnamed_1.B_P[35i];
        let _e2817 = unnamed_1.B_P[36i];
        c_20 = mix(_e2807, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2808 * (0.3f + (0.55f * _e2811))) * _e2817)));
        let _e2821 = dkk;
        let _e2824 = unnamed_1.B_P[35i];
        let _e2830 = unnamed_1.B_P[36i];
        let _e2833 = c_20;
        c_20 = (_e2833 * (1f - ((_e2821 * (0.3f + (0.45f * _e2824))) * _e2830)));
    }
    let _e2838 = unnamed_2.B_LY[0i][0u];
    if (_e2838 > 0.5f) {
        let _e2840 = c_20;
        param_622 = _e2840;
        let _e2841 = fuv_4;
        param_623 = _e2841;
        param_624 = 1i;
        let _e2842 = outSize_7;
        param_625 = _e2842;
        let _e2845 = unnamed_5.B_X.dustLod;
        param_626 = _e2845;
        let _e2846 = pmV;
        param_627 = _e2846;
        let _e2847 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_622), (&param_623), (&param_624), (&param_625), (&param_626), (&param_627));
        c_20 = _e2847;
    }
    let _e2850 = unnamed_5.B_X.r4_;
    if (_e2850 > 0.5f) {
        let _e2852 = org;
        let _e2853 = org;
        co_2 = (_e2852 - vec3(dot(_e2853, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2857 = c_20;
        cf_1 = clamp(_e2857, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2859 = cf_1;
        let _e2861 = cf_1;
        cf_1 = (_e2861 - vec3(dot(_e2859, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2864 = cf_1;
        let _e2865 = co_2;
        let _e2867 = co_2;
        let _e2868 = co_2;
        keep = clamp((dot(_e2864, _e2865) / max(dot(_e2867, _e2868), 0.0001f)), 0f, 1f);
        let _e2873 = keep;
        let _e2876 = unnamed_5.B_X.r0_;
        let _e2882 = unnamed_1.B_P[23i];
        let _e2885 = unnamed_1.B_P[25i];
        let _e2890 = wide;
        wide = (_e2890 * ((_e2873 * select(1f, 0f, (_e2876 > 0.5f))) * (1f - clamp((_e2882 * _e2885), 0f, 1f))));
    }
    let _e2894 = unnamed_1.B_P[40i];
    if (_e2894 > 0f) {
        let _e2896 = c_20;
        cg = clamp(_e2896, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2898 = cg;
        lum_1 = dot(_e2898, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2900 = dU;
        let _e2901 = outSize_7;
        let _e2906 = unnamed_5.B_X.grainScale;
        posFull = ((_e2900 + (_e2901 * 0.5f)) * _e2906);
        let _e2908 = posFull;
        param_628 = (_e2908 / vec2(1024f));
        let _e2913 = unnamed_5.B_X.grainLod;
        param_629 = _e2913;
        let _e2914 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_628), (&param_629));
        gt = _e2914;
        let _e2916 = gt[0u];
        g3_ = vec3(_e2916);
        let _e2920 = unnamed_1.B_P[43i];
        if (_e2920 > 0f) {
            let _e2924 = unnamed_1.B_P[43i];
            let _e2928 = gt[0u];
            let _e2933 = unnamed_1.B_P[43i];
            let _e2935 = gt;
            g3_ = ((vec3(_e2928) * sqrt((1f - _e2924))) + (_e2935.yzw * sqrt(_e2933)));
        }
        let _e2939 = lum_1;
        param_630 = _e2939;
        let _e2940 = grainCurve_u0028_f1_u003b((&param_630));
        let _e2943 = cg[0u];
        param_631 = _e2943;
        let _e2944 = grainCurve_u0028_f1_u003b((&param_631));
        let _e2946 = cg[1u];
        param_632 = _e2946;
        let _e2947 = grainCurve_u0028_f1_u003b((&param_632));
        let _e2949 = cg[2u];
        param_633 = _e2949;
        let _e2950 = grainCurve_u0028_f1_u003b((&param_633));
        curve = mix(vec3(_e2940), vec3<f32>(_e2944, _e2947, _e2950), vec3(0.85f));
        let _e2956 = unnamed_5.B_X.refLong;
        ampL = clamp(pow((_e2956 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2960 = g3_;
        let _e2961 = curve;
        let _e2965 = unnamed_1.B_P[40i];
        let _e2967 = ampL;
        let _e2971 = unnamed_5.B_X.grainGain;
        let _e2973 = lum_1;
        param_634 = _e2973;
        let _e2976 = unnamed_1.B_P[47i];
        param_635 = _e2976;
        let _e2979 = unnamed_1.B_P[48i];
        param_636 = _e2979;
        let _e2982 = unnamed_1.B_P[49i];
        param_637 = _e2982;
        let _e2983 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_634), (&param_635), (&param_636), (&param_637));
        let _e2986 = c_20;
        c_20 = (_e2986 + ((_e2960 * _e2961) * ((((_e2965 * 0.117f) * _e2967) * _e2971) * _e2983)));
    }
    let _e2990 = unnamed_1.B_P[71i];
    if (_e2990 > 0f) {
        let _e2992 = c_20;
        cg_1 = clamp(_e2992, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2994 = cg_1;
        lum_2 = dot(_e2994, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2996 = dU;
        let _e2997 = outSize_7;
        let _e3002 = unnamed_5.B_X.grainScale;
        posFull_1 = ((_e2996 + (_e2997 * 0.5f)) * _e3002);
        let _e3004 = posFull_1;
        param_638 = (_e3004 / vec2(1024f));
        let _e3009 = unnamed_5.B_X.dzGrainLod;
        param_639 = _e3009;
        let _e3010 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_638), (&param_639));
        gt_1 = _e3010;
        let _e3013 = unnamed_1.B_P[73i];
        if (_e3013 < 0.5f) {
            local_32 = 2f;
        } else {
            let _e3017 = unnamed_1.B_P[73i];
            local_32 = floor((_e3017 + 0.5f));
        }
        let _e3020 = local_32;
        gmode = _e3020;
        let _e3021 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3021 > 3.5f));
        let _e3024 = gmode;
        if (_e3024 < 1.5f) {
            local_33 = 0.8f;
        } else {
            let _e3026 = gmode;
            let _e3028 = gmode;
            local_33 = select(1f, 1.6f, ((_e3026 > 2.5f) && (_e3028 < 3.5f)));
        }
        let _e3032 = local_33;
        amul = _e3032;
        let _e3033 = colAmt;
        let _e3037 = gt_1[0u];
        let _e3040 = colAmt;
        let _e3042 = gt_1;
        g3_1 = ((vec3(_e3037) * sqrt((1f - _e3033))) + (_e3042.yzw * sqrt(_e3040)));
        let _e3046 = lum_2;
        let _e3050 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3046))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3050))));
        let _e3055 = g3_1;
        let _e3058 = unnamed_1.B_P[71i];
        let _e3060 = amul;
        let _e3064 = unnamed_5.B_X.dzGrainGain;
        let _e3066 = tw_3;
        let _e3069 = c_20;
        c_20 = (_e3069 + (_e3055 * ((((_e3058 * 0.085f) * _e3060) * _e3064) * _e3066)));
    }
    let _e3071 = c_20;
    res = clamp(_e3071, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3073 = frL;
    frC = clamp(_e3073.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3078 = unnamed_5.B_X.hdr;
    if (_e3078 < 0.5f) {
        let _e3080 = wide;
        let _e3081 = res;
        res = (_e3081 + _e3080);
        let _e3084 = fg.on;
        if _e3084 {
            let _e3085 = res;
            let _e3086 = frC;
            let _e3088 = frL[3u];
            res = mix(_e3085, _e3086, vec3(_e3088));
        }
        let _e3091 = gid;
        let _e3094 = unnamed.TILE;
        let _e3098 = res;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3091) - bitcast<vec2<i32>>(_e3094.xy)), vec4<f32>(_e3098.x, _e3098.y, _e3098.z, 1f));
    }
    let _e3105 = unnamed_5.B_X.hdr;
    if (_e3105 > 0.5f) {
        let _e3108 = res[0u];
        param_640 = _e3108;
        let _e3109 = pcurve_u0028_f1_u003b((&param_640));
        param_641 = 21i;
        let _e3111 = res[1u];
        param_642 = _e3111;
        let _e3112 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_641), (&param_642));
        param_643 = 42i;
        let _e3114 = res[2u];
        param_644 = _e3114;
        let _e3115 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_643), (&param_644));
        pcf = vec3<f32>(_e3109, _e3112, _e3115);
        let _e3118 = res[0u];
        param_645 = _e3118;
        let _e3119 = pcurve_2_u0028_f1_u003b((&param_645));
        let _e3121 = res[1u];
        param_646 = _e3121;
        let _e3122 = pcurve_2_u0028_f1_u003b((&param_646));
        let _e3124 = res[2u];
        param_647 = _e3124;
        let _e3125 = pcurve_2_u0028_f1_u003b((&param_647));
        pcn = vec3<f32>(_e3119, _e3122, _e3125);
        let _e3127 = pcn;
        let _e3128 = pcf;
        let _e3131 = unnamed_5.B_X.lutAmt;
        pc = mix(_e3127, _e3128, vec3(clamp(_e3131, 0f, 1f)));
        let _e3135 = res;
        let _e3138 = unnamed_5.B_X.bodyK;
        let _e3139 = pc;
        let _e3140 = res;
        b_6 = (_e3135 + ((_e3139 - _e3140) * _e3138));
        let _e3144 = res;
        param_648 = _e3144;
        let _e3145 = s2l_u0028_vf3_u003b((&param_648));
        y_6 = dot(_e3145, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3147 = y_6;
        param_649 = _e3147;
        let _e3148 = l2s1_u0028_f1_u003b((&param_649));
        e_10 = _e3148;
        let _e3149 = e_10;
        let _e3152 = unnamed_5.B_X.bodyK;
        let _e3153 = e_10;
        param_650 = _e3153;
        let _e3154 = tcv_u0028_f1_u003b((&param_650));
        let _e3155 = e_10;
        e2_1 = (_e3149 + (_e3152 * (_e3154 - _e3155)));
        let _e3161 = unnamed_5.B_X.bodyK;
        let _e3165 = unnamed_5.B_X.hdrAmt;
        let _e3167 = y_6;
        let _e3172 = unnamed_5.B_X.bodyK;
        let _e3174 = e2_1;
        param_651 = _e3174;
        let _e3175 = gsh_u0028_f1_u003b((&param_651));
        gn = ((((1f - _e3161) * _e3165) * smoothstep(0.3f, 1f, _e3167)) + ((_e3172 * 1.3f) * _e3175));
        let _e3178 = b_6;
        let _e3180 = wide;
        b_6 = (clamp(_e3178, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + _e3180);
        let _e3182 = b_6;
        param_652 = _e3182;
        let _e3183 = s2lx_u0028_vf3_u003b((&param_652));
        let _e3184 = gn;
        hdr = (_e3183 * exp2(_e3184));
        let _e3188 = fg.on;
        if _e3188 {
            let _e3189 = b_6;
            let _e3190 = frC;
            let _e3192 = frL[3u];
            b_6 = mix(_e3189, _e3190, vec3(_e3192));
            let _e3195 = hdr;
            let _e3196 = frC;
            param_653 = _e3196;
            let _e3197 = s2l_u0028_vf3_u003b((&param_653));
            let _e3199 = frL[3u];
            hdr = mix(_e3195, _e3197, vec3(_e3199));
        }
        let _e3204 = unnamed_5.B_X.r5_;
        if (_e3204 > 0.5f) {
            let _e3206 = b_6;
            param_654 = _e3206;
            let _e3207 = srgb2p3_u0028_vf3_u003b((&param_654));
            b_6 = _e3207;
        }
        let _e3208 = gid;
        let _e3211 = unnamed.TILE;
        let _e3215 = b_6;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e3208) - bitcast<vec2<i32>>(_e3211.xy)), vec4<f32>(_e3215.x, _e3215.y, _e3215.z, 1f));
        let _e3220 = gid;
        let _e3223 = unnamed.TILE;
        let _e3227 = hdr;
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e3220) - bitcast<vec2<i32>>(_e3223.xy)), vec4<f32>(_e3227.x, _e3227.y, _e3227.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
