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
    let _e593 = (*a);
    let _e594 = (*b);
    let _e595 = (*c);
    return select(_e593, _e594, _e595);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e592 = (*a_1);
    let _e593 = (*b_1);
    return (_e592 <= _e593);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e598 = (*c_1);
    lo = (_e598 / vec3(12.92f));
    let _e601 = (*c_1);
    hi = pow(((max(_e601, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e608 = (*c_1);
    param = _e608;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e609 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e610 = hi;
    param_2 = _e610;
    let _e611 = lo;
    param_3 = _e611;
    param_4 = _e609;
    let _e612 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e612;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e592 = (*c_2);
    let _e594 = (*c_2);
    param_5 = abs(_e594);
    let _e596 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e592) * _e596);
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
        let _e599 = i;
        if (_e599 < 12i) {
            let _e601 = (*e);
            let _e602 = i;
            indexable = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
            let _e604 = indexable[_e602];
            if (_e601 <= _e604) {
                let _e606 = i;
                indexable_1 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e609 = indexable_1[(_e606 - 1i)];
                let _e610 = i;
                indexable_2 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e612 = indexable_2[_e610];
                let _e613 = i;
                indexable_3 = array<f32, 12>(0.2f, 0.2f, 0.22f, 0.28f, 0.32f, 0.37f, 0.39f, 0.39f, 0.41f, 0.48f, 0.8f, 1f);
                let _e616 = indexable_3[(_e613 - 1i)];
                let _e618 = (*e);
                let _e619 = i;
                indexable_4 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e622 = indexable_4[(_e619 - 1i)];
                let _e625 = i;
                indexable_5 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e627 = indexable_5[_e625];
                let _e628 = i;
                indexable_6 = array<f32, 12>(0f, 0.1f, 0.175f, 0.25f, 0.35f, 0.45f, 0.55f, 0.65f, 0.75f, 0.85f, 0.95f, 1f);
                let _e631 = indexable_6[(_e628 - 1i)];
                return (_e609 + (((_e612 - _e616) * (_e618 - _e622)) / (_e627 - _e631)));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e635 = i;
            i = (_e635 + 1i);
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

    let _e600 = (*e_1);
    x = (_e600 * 255f);
    i_1 = 1i;
    loop {
        let _e602 = i_1;
        if (_e602 < 21i) {
            let _e604 = x;
            let _e605 = i_1;
            indexable_7 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e607 = indexable_7[_e605];
            if (_e604 <= _e607) {
                let _e609 = i_1;
                indexable_8 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e612 = indexable_8[(_e609 - 1i)];
                let _e613 = i_1;
                indexable_9 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e615 = indexable_9[_e613];
                let _e616 = i_1;
                indexable_10 = array<f32, 21>(32f, 34f, 39f, 46f, 52f, 59f, 64f, 70f, 76f, 83f, 90f, 99f, 108.5f, 122f, 138f, 158f, 184f, 214f, 242f, 249f, 250f);
                let _e619 = indexable_10[(_e616 - 1i)];
                let _e621 = x;
                let _e622 = i_1;
                indexable_11 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e625 = indexable_11[(_e622 - 1i)];
                let _e628 = i_1;
                indexable_12 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e630 = indexable_12[_e628];
                let _e631 = i_1;
                indexable_13 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e634 = indexable_13[(_e631 - 1i)];
                return ((_e612 + (((_e615 - _e619) * (_e621 - _e625)) / (_e630 - _e634))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e639 = i_1;
            i_1 = (_e639 + 1i);
        }
    }
    return 0.98039216f;
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e592 = (*v);
    if (_e592 <= 0.0031308f) {
        let _e594 = (*v);
        local = (_e594 * 12.92f);
    } else {
        let _e596 = (*v);
        local = ((1.055f * pow(_e596, 0.41666666f)) - 0.055f);
    }
    let _e600 = local;
    return _e600;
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

    let _e600 = (*e_2);
    x_1 = (_e600 * 255f);
    i_2 = 1i;
    loop {
        let _e602 = i_2;
        if (_e602 < 21i) {
            let _e604 = x_1;
            let _e605 = i_2;
            indexable_14 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e607 = indexable_14[_e605];
            if (_e604 <= _e607) {
                let _e609 = i_2;
                indexable_15 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e612 = indexable_15[(_e609 - 1i)];
                let _e613 = i_2;
                indexable_16 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e615 = indexable_16[_e613];
                let _e616 = i_2;
                indexable_17 = array<f32, 21>(0f, 16.6f, 24.4f, 33.6f, 43.8f, 54.1f, 64.7f, 75.9f, 88.3f, 101f, 115.1f, 129.7f, 150.3f, 171f, 186.5f, 201.5f, 214.7f, 227.1f, 237.9f, 247.8f, 255f);
                let _e619 = indexable_17[(_e616 - 1i)];
                let _e621 = x_1;
                let _e622 = i_2;
                indexable_18 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e625 = indexable_18[(_e622 - 1i)];
                let _e628 = i_2;
                indexable_19 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e630 = indexable_19[_e628];
                let _e631 = i_2;
                indexable_20 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e634 = indexable_20[(_e631 - 1i)];
                return ((_e612 + (((_e615 - _e619) * (_e621 - _e625)) / (_e630 - _e634))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e639 = i_2;
            i_2 = (_e639 + 1i);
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

    let _e598 = (*e_3);
    x_2 = (_e598 * 255f);
    i_3 = 1i;
    loop {
        let _e600 = i_3;
        if (_e600 < 21i) {
            let _e602 = x_2;
            let _e603 = i_3;
            indexable_21 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e605 = indexable_21[_e603];
            if (_e602 <= _e605) {
                let _e607 = (*_ix_T);
                let _e608 = i_3;
                let _e613 = unnamed_4.B_HB[(_e607 + (_e608 - 1i))];
                let _e614 = (*_ix_T);
                let _e615 = i_3;
                let _e619 = unnamed_4.B_HB[(_e614 + _e615)];
                let _e620 = (*_ix_T);
                let _e621 = i_3;
                let _e626 = unnamed_4.B_HB[(_e620 + (_e621 - 1i))];
                let _e628 = x_2;
                let _e629 = i_3;
                indexable_22 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e632 = indexable_22[(_e629 - 1i)];
                let _e635 = i_3;
                indexable_23 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e637 = indexable_23[_e635];
                let _e638 = i_3;
                indexable_24 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e641 = indexable_24[(_e638 - 1i)];
                return ((_e613 + (((_e619 - _e626) * (_e628 - _e632)) / (_e637 - _e641))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e646 = i_3;
            i_3 = (_e646 + 1i);
        }
    }
    let _e648 = (*_ix_T);
    let _e652 = unnamed_4.B_HB[(_e648 + 20i)];
    return (_e652 / 255f);
}

fn pcurve_u0028_f1_u003b(e_4: ptr<function, f32>) -> f32 {
    var x_3: f32;
    var i_4: i32;
    var indexable_25: array<f32, 21>;
    var indexable_26: array<f32, 21>;
    var indexable_27: array<f32, 21>;
    var indexable_28: array<f32, 21>;

    let _e597 = (*e_4);
    x_3 = (_e597 * 255f);
    i_4 = 1i;
    loop {
        let _e599 = i_4;
        if (_e599 < 21i) {
            let _e601 = x_3;
            let _e602 = i_4;
            indexable_25 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
            let _e604 = indexable_25[_e602];
            if (_e601 <= _e604) {
                let _e606 = i_4;
                let _e610 = unnamed_4.B_HB[(_e606 - 1i)];
                let _e611 = i_4;
                let _e614 = unnamed_4.B_HB[_e611];
                let _e615 = i_4;
                let _e619 = unnamed_4.B_HB[(_e615 - 1i)];
                let _e621 = x_3;
                let _e622 = i_4;
                indexable_26 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e625 = indexable_26[(_e622 - 1i)];
                let _e628 = i_4;
                indexable_27 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e630 = indexable_27[_e628];
                let _e631 = i_4;
                indexable_28 = array<f32, 21>(0f, 21f, 33f, 45f, 57f, 69f, 81f, 93f, 105f, 117f, 129f, 141f, 153f, 165f, 177f, 189f, 201f, 213f, 225f, 237f, 255f);
                let _e634 = indexable_28[(_e631 - 1i)];
                return ((_e610 + (((_e614 - _e619) * (_e621 - _e625)) / (_e630 - _e634))) / 255f);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e639 = i_4;
            i_4 = (_e639 + 1i);
        }
    }
    let _e643 = unnamed_4.B_HB[20i];
    return (_e643 / 255f);
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a_2: ptr<function, vec2<f32>>, b_2: ptr<function, vec2<f32>>, c_3: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e593 = (*a_2);
    let _e594 = (*b_2);
    let _e595 = (*c_3);
    return select(_e593, _e594, _e595);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_3: ptr<function, vec2<f32>>, b_3: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e592 = (*a_3);
    let _e593 = (*b_3);
    return (_e592 >= _e593);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param_6: vec2<f32>;
    var param_7: vec2<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: vec2<bool>;

    let _e600 = (*uv);
    let _e601 = (*cell);
    f = (_e600 - _e601);
    let _e603 = (*cell);
    let _e605 = (*cell);
    let _e607 = (*cell);
    let _e609 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e603, vec2<f32>(127.1f, 311.7f)), dot(_e605, vec2<f32>(269.5f, 183.3f)), dot(_e607, vec2<f32>(419.2f, 371.9f)), dot(_e609, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e615 = f;
    let _e616 = f;
    let _e619 = h;
    param_6 = _e619.xy;
    param_7 = vec2<f32>(0.5f, 0.5f);
    let _e621 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_6), (&param_7));
    param_8 = vec2<f32>(0f, 0f);
    param_9 = vec2<f32>(1f, 1f);
    param_10 = _e621;
    let _e622 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_8), (&param_9), (&param_10));
    let _e624 = h;
    f = (mix(_e615, (vec2(1f) - _e616), _e622) + _e624.zw);
    let _e627 = f;
    let _e628 = (*lod);
    let _e629 = textureSampleLevel(T_dzGrainT, sGrain, _e627, _e628);
    return _e629;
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

    let _e617 = (*uv_1);
    cell_1 = floor(_e617);
    let _e619 = (*uv_1);
    let _e620 = cell_1;
    f_1 = (_e619 - _e620);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e623 = f_1[0u];
    if (_e623 < 0.07f) {
        nb[0u] = -1f;
        let _e627 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e627 / 0.07f)));
    } else {
        let _e633 = f_1[0u];
        if (_e633 > 0.93f) {
            nb[0u] = 1f;
            let _e637 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e637) / 0.07f)));
        }
    }
    let _e644 = f_1[1u];
    if (_e644 < 0.07f) {
        nb[1u] = -1f;
        let _e648 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e648 / 0.07f)));
    } else {
        let _e654 = f_1[1u];
        if (_e654 > 0.93f) {
            nb[1u] = 1f;
            let _e658 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e658) / 0.07f)));
        }
    }
    let _e664 = w1_;
    let _e665 = w1_;
    let _e667 = w1_;
    w1_ = ((_e664 * _e665) * (vec2(3f) - (_e667 * 2f)));
    let _e673 = w1_[0u];
    let _e675 = w1_[1u];
    if ((_e673 + _e675) == 0f) {
        let _e678 = (*uv_1);
        param_11 = _e678;
        let _e679 = cell_1;
        param_12 = _e679;
        let _e680 = (*lod_1);
        param_13 = _e680;
        let _e681 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        return _e681;
    }
    let _e682 = w1_;
    w0_ = (vec2(1f) - _e682);
    let _e686 = w0_[0u];
    let _e688 = w0_[1u];
    wa = (_e686 * _e688);
    let _e691 = w1_[0u];
    let _e693 = w0_[1u];
    wb = (_e691 * _e693);
    let _e696 = w0_[0u];
    let _e698 = w1_[1u];
    wc = (_e696 * _e698);
    let _e701 = w1_[0u];
    let _e703 = w1_[1u];
    wd = (_e701 * _e703);
    let _e705 = wa;
    let _e706 = (*uv_1);
    param_14 = _e706;
    let _e707 = cell_1;
    param_15 = _e707;
    let _e708 = (*lod_1);
    param_16 = _e708;
    let _e709 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
    r = (_e709 * _e705);
    let _e711 = wb;
    if (_e711 > 0f) {
        let _e713 = wb;
        let _e714 = cell_1;
        let _e716 = nb[0u];
        let _e719 = (*uv_1);
        param_17 = _e719;
        param_18 = (_e714 + vec2<f32>(_e716, 0f));
        let _e720 = (*lod_1);
        param_19 = _e720;
        let _e721 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e723 = r;
        r = (_e723 + (_e721 * _e713));
    }
    let _e725 = wc;
    if (_e725 > 0f) {
        let _e727 = wc;
        let _e728 = cell_1;
        let _e730 = nb[1u];
        let _e733 = (*uv_1);
        param_20 = _e733;
        param_21 = (_e728 + vec2<f32>(0f, _e730));
        let _e734 = (*lod_1);
        param_22 = _e734;
        let _e735 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
        let _e737 = r;
        r = (_e737 + (_e735 * _e727));
    }
    let _e739 = wd;
    if (_e739 > 0f) {
        let _e741 = wd;
        let _e742 = cell_1;
        let _e743 = nb;
        let _e745 = (*uv_1);
        param_23 = _e745;
        param_24 = (_e742 + _e743);
        let _e746 = (*lod_1);
        param_25 = _e746;
        let _e747 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
        let _e749 = r;
        r = (_e749 + (_e747 * _e741));
    }
    let _e751 = r;
    let _e752 = wa;
    let _e753 = wa;
    let _e755 = wb;
    let _e756 = wb;
    let _e759 = wc;
    let _e760 = wc;
    let _e763 = wd;
    let _e764 = wd;
    return (_e751 * inverseSqrt(((((_e752 * _e753) + (_e755 * _e756)) + (_e759 * _e760)) + (_e763 * _e764))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e597 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e597));
    let _e600 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e600);
    let _e602 = ws;
    let _e604 = wh;
    wm = max(((1f - _e602) - _e604), 0f);
    let _e607 = (*gs);
    let _e608 = ws;
    let _e610 = (*gm);
    let _e611 = wm;
    let _e614 = (*gh);
    let _e615 = wh;
    return (((_e607 * _e608) + (_e610 * _e611)) + (_e614 * _e615));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x_4: f32;
    var i_5: i32;
    var indexable_29: array<f32, 33>;
    var indexable_30: array<f32, 33>;

    let _e595 = (*l_1);
    x_4 = (clamp(_e595, 0f, 1f) * 32f);
    let _e598 = x_4;
    i_5 = i32(min(floor(_e598), 31f));
    let _e602 = i_5;
    indexable_29 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e604 = indexable_29[_e602];
    let _e605 = i_5;
    indexable_30 = array<f32, 33>(0f, 0.083f, 0.156f, 0.227f, 0.304f, 0.375f, 0.451f, 0.522f, 0.588f, 0.655f, 0.716f, 0.771f, 0.833f, 0.874f, 0.908f, 0.944f, 0.968f, 0.986f, 0.996f, 1f, 0.989f, 0.966f, 0.943f, 0.908f, 0.864f, 0.81f, 0.746f, 0.667f, 0.585f, 0.493f, 0.385f, 0.275f, 0.146f);
    let _e608 = indexable_30[(_e605 + 1i)];
    let _e609 = x_4;
    let _e610 = i_5;
    return mix(_e604, _e608, (_e609 - f32(_e610)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: vec2<f32>;
    var param_29: vec2<f32>;
    var param_30: vec2<bool>;

    let _e600 = (*uv_2);
    let _e601 = (*cell_2);
    f_2 = (_e600 - _e601);
    let _e603 = (*cell_2);
    let _e605 = (*cell_2);
    let _e607 = (*cell_2);
    let _e609 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e603, vec2<f32>(127.1f, 311.7f)), dot(_e605, vec2<f32>(269.5f, 183.3f)), dot(_e607, vec2<f32>(419.2f, 371.9f)), dot(_e609, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e615 = f_2;
    let _e616 = f_2;
    let _e619 = h_1;
    param_26 = _e619.xy;
    param_27 = vec2<f32>(0.5f, 0.5f);
    let _e621 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_26), (&param_27));
    param_28 = vec2<f32>(0f, 0f);
    param_29 = vec2<f32>(1f, 1f);
    param_30 = _e621;
    let _e622 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_28), (&param_29), (&param_30));
    let _e624 = h_1;
    f_2 = (mix(_e615, (vec2(1f) - _e616), _e622) + _e624.zw);
    let _e627 = f_2;
    let _e628 = (*lod_2);
    let _e629 = textureSampleLevel(T_grainT, sGrain, _e627, _e628);
    return _e629;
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

    let _e617 = (*uv_3);
    cell_3 = floor(_e617);
    let _e619 = (*uv_3);
    let _e620 = cell_3;
    f_3 = (_e619 - _e620);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e623 = f_3[0u];
    if (_e623 < 0.07f) {
        nb_1[0u] = -1f;
        let _e627 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e627 / 0.07f)));
    } else {
        let _e633 = f_3[0u];
        if (_e633 > 0.93f) {
            nb_1[0u] = 1f;
            let _e637 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e637) / 0.07f)));
        }
    }
    let _e644 = f_3[1u];
    if (_e644 < 0.07f) {
        nb_1[1u] = -1f;
        let _e648 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e648 / 0.07f)));
    } else {
        let _e654 = f_3[1u];
        if (_e654 > 0.93f) {
            nb_1[1u] = 1f;
            let _e658 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e658) / 0.07f)));
        }
    }
    let _e664 = w1_1;
    let _e665 = w1_1;
    let _e667 = w1_1;
    w1_1 = ((_e664 * _e665) * (vec2(3f) - (_e667 * 2f)));
    let _e673 = w1_1[0u];
    let _e675 = w1_1[1u];
    if ((_e673 + _e675) == 0f) {
        let _e678 = (*uv_3);
        param_31 = _e678;
        let _e679 = cell_3;
        param_32 = _e679;
        let _e680 = (*lod_3);
        param_33 = _e680;
        let _e681 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        return _e681;
    }
    let _e682 = w1_1;
    w0_1 = (vec2(1f) - _e682);
    let _e686 = w0_1[0u];
    let _e688 = w0_1[1u];
    wa_1 = (_e686 * _e688);
    let _e691 = w1_1[0u];
    let _e693 = w0_1[1u];
    wb_1 = (_e691 * _e693);
    let _e696 = w0_1[0u];
    let _e698 = w1_1[1u];
    wc_1 = (_e696 * _e698);
    let _e701 = w1_1[0u];
    let _e703 = w1_1[1u];
    wd_1 = (_e701 * _e703);
    let _e705 = wa_1;
    let _e706 = (*uv_3);
    param_34 = _e706;
    let _e707 = cell_3;
    param_35 = _e707;
    let _e708 = (*lod_3);
    param_36 = _e708;
    let _e709 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    r_1 = (_e709 * _e705);
    let _e711 = wb_1;
    if (_e711 > 0f) {
        let _e713 = wb_1;
        let _e714 = cell_3;
        let _e716 = nb_1[0u];
        let _e719 = (*uv_3);
        param_37 = _e719;
        param_38 = (_e714 + vec2<f32>(_e716, 0f));
        let _e720 = (*lod_3);
        param_39 = _e720;
        let _e721 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e723 = r_1;
        r_1 = (_e723 + (_e721 * _e713));
    }
    let _e725 = wc_1;
    if (_e725 > 0f) {
        let _e727 = wc_1;
        let _e728 = cell_3;
        let _e730 = nb_1[1u];
        let _e733 = (*uv_3);
        param_40 = _e733;
        param_41 = (_e728 + vec2<f32>(0f, _e730));
        let _e734 = (*lod_3);
        param_42 = _e734;
        let _e735 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
        let _e737 = r_1;
        r_1 = (_e737 + (_e735 * _e727));
    }
    let _e739 = wd_1;
    if (_e739 > 0f) {
        let _e741 = wd_1;
        let _e742 = cell_3;
        let _e743 = nb_1;
        let _e745 = (*uv_3);
        param_43 = _e745;
        param_44 = (_e742 + _e743);
        let _e746 = (*lod_3);
        param_45 = _e746;
        let _e747 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
        let _e749 = r_1;
        r_1 = (_e749 + (_e747 * _e741));
    }
    let _e751 = r_1;
    let _e752 = wa_1;
    let _e753 = wa_1;
    let _e755 = wb_1;
    let _e756 = wb_1;
    let _e759 = wc_1;
    let _e760 = wc_1;
    let _e763 = wd_1;
    let _e764 = wd_1;
    return (_e751 * inverseSqrt(((((_e752 * _e753) + (_e755 * _e756)) + (_e759 * _e760)) + (_e763 * _e764))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T_1: ptr<function, i32>, v_1: ptr<function, f32>) -> f32 {
    var x_5: f32;
    var i_6: i32;

    let _e594 = (*v_1);
    x_5 = (clamp(_e594, 0f, 1f) * 255f);
    let _e597 = x_5;
    i_6 = i32(min(floor(_e597), 254f));
    let _e601 = (*_ix_T_1);
    let _e602 = i_6;
    let _e606 = unnamed_3.B_CRV[(_e601 + _e602)];
    let _e607 = (*_ix_T_1);
    let _e608 = i_6;
    let _e613 = unnamed_3.B_CRV[(_e607 + (_e608 + 1i))];
    let _e614 = x_5;
    let _e615 = i_6;
    return mix(_e606, _e613, (_e614 - f32(_e615)));
}

fn tbl_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var x_6: f32;
    var i_7: i32;

    let _e593 = (*v_2);
    x_6 = (clamp(_e593, 0f, 1f) * 255f);
    let _e596 = x_6;
    i_7 = i32(min(floor(_e596), 254f));
    let _e600 = i_7;
    let _e603 = unnamed_3.B_CRV[_e600];
    let _e604 = i_7;
    let _e608 = unnamed_3.B_CRV[(_e604 + 1i)];
    let _e609 = x_6;
    let _e610 = i_7;
    return mix(_e603, _e608, (_e609 - f32(_e610)));
}

fn hsv2rgb_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e594 = (*c_4)[0u];
    let _e596 = K;
    let _e602 = K[3u];
    p = abs(((fract((vec3(_e594) + _e596.xyz)) * 6f) - vec3(_e602)));
    let _e607 = (*c_4)[2u];
    let _e609 = K[0u];
    let _e611 = p;
    let _e613 = K[0u];
    let _e618 = (*c_4)[1u];
    return (mix(vec3(_e609), clamp((_e611 - vec3(_e613)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e618)) * _e607);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_4: f32;
    var m: f32;

    let _e594 = (*h_2);
    let _e596 = (*center);
    a_4 = (((_e594 * 360f) - _e596) + 180f);
    let _e599 = a_4;
    let _e600 = a_4;
    m = (_e599 - (360f * floor((_e600 / 360f))));
    let _e605 = m;
    return abs((_e605 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_46: f32;
    var param_47: f32;

    let _e598 = (*hue);
    param_46 = _e598;
    let _e599 = (*cen);
    param_47 = _e599;
    let _e600 = hueDist_u0028_f1_u003b_f1_u003b((&param_46), (&param_47));
    w = max((1f - (_e600 / 40f)), 0f);
    let _e604 = w;
    let _e605 = w;
    let _e607 = w;
    w = ((_e604 * _e605) * (3f - (2f * _e607)));
    let _e611 = w;
    let _e612 = (*dh);
    let _e613 = (*ds);
    let _e614 = (*dl);
    return (vec3<f32>(_e612, _e613, _e614) * _e611);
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
    let _e599 = (*c_5)[1u];
    let _e601 = (*c_5)[2u];
    if (_e599 >= _e601) {
        let _e604 = (*c_5)[1u];
        let _e606 = (*c_5)[2u];
        let _e608 = K_1[0u];
        let _e610 = K_1[1u];
        local_1 = vec4<f32>(_e604, _e606, _e608, _e610);
    } else {
        let _e613 = (*c_5)[2u];
        let _e615 = (*c_5)[1u];
        let _e617 = K_1[3u];
        let _e619 = K_1[2u];
        local_1 = vec4<f32>(_e613, _e615, _e617, _e619);
    }
    let _e621 = local_1;
    p_1 = _e621;
    let _e623 = (*c_5)[0u];
    let _e625 = p_1[0u];
    if (_e623 >= _e625) {
        let _e628 = (*c_5)[0u];
        let _e630 = p_1[1u];
        let _e632 = p_1[2u];
        let _e634 = p_1[0u];
        local_2 = vec4<f32>(_e628, _e630, _e632, _e634);
    } else {
        let _e637 = p_1[0u];
        let _e639 = p_1[1u];
        let _e641 = p_1[3u];
        let _e643 = (*c_5)[0u];
        local_2 = vec4<f32>(_e637, _e639, _e641, _e643);
    }
    let _e645 = local_2;
    q = _e645;
    let _e647 = q[0u];
    let _e649 = q[3u];
    let _e651 = q[1u];
    d = (_e647 - min(_e649, _e651));
    e_5 = 0.0000000001f;
    let _e655 = q[2u];
    let _e657 = q[3u];
    let _e659 = q[1u];
    let _e661 = d;
    let _e663 = e_5;
    let _e668 = d;
    let _e670 = q[0u];
    let _e671 = e_5;
    let _e675 = q[0u];
    return vec3<f32>(abs((_e655 + ((_e657 - _e659) / ((6f * _e661) + _e663)))), (_e668 / (_e670 + _e671)), _e675);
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

    let _e604 = (*rgbIn);
    rgb = clamp(_e604, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e606 = rgb;
    y = dot(_e606, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e609 = rgb[2u];
    let _e610 = y;
    let _e614 = rgb[0u];
    let _e615 = y;
    cc = vec2<f32>(((_e609 - _e610) * 0.564f), ((_e614 - _e615) * 0.713f));
    let _e619 = cc;
    let _e621 = (*skinRange);
    q_1 = ((_e619 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e621)));
    let _e625 = q_1;
    e_6 = (1f - smoothstep(0.75f, 1.25f, length(_e625)));
    let _e630 = rgb[0u];
    let _e632 = rgb[1u];
    let _e634 = rgb[2u];
    mx = max(_e630, max(_e632, _e634));
    let _e638 = rgb[0u];
    let _e640 = rgb[1u];
    let _e642 = rgb[2u];
    mn = min(_e638, min(_e640, _e642));
    let _e645 = mx;
    let _e646 = mn;
    let _e648 = mx;
    sat = ((_e645 - _e646) / max(_e648, 0.001f));
    let _e651 = sat;
    let _e653 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e651) * (1f - smoothstep(0.52f, 0.7f, _e653)));
    let _e658 = rgb[1u];
    let _e660 = rgb[2u];
    let _e663 = rgb[0u];
    let _e665 = rgb[2u];
    hr = ((_e658 - _e660) / max((_e663 - _e665), 0.001f));
    let _e669 = hr;
    let _e671 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e669) * (1f - smoothstep(0.52f, 0.66f, _e671)));
    let _e676 = rgb[0u];
    let _e678 = rgb[1u];
    let _e682 = rgb[1u];
    let _e684 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e676 - _e678)) * smoothstep(-0.01f, 0.04f, (_e682 - _e684)));
    let _e688 = e_6;
    let _e689 = sw;
    let _e691 = hw;
    let _e693 = ord;
    return (((_e688 * _e689) * _e691) * _e693);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e599 = (*lod_4);
    let _e602 = (*size);
    o = (vec2((exp2(_e599) * 0.6f)) / _e602);
    let _e605 = (*lod_4);
    let _e606 = (*blurScale);
    l_2 = max((_e605 - _e606), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e609 = (*uv_4);
    let _e610 = l_2;
    let _e611 = textureSampleLevel(T_blurT, sLin, _e609, _e610);
    let _e613 = z;
    let _e614 = u;
    s = (clamp(_e611.xyz, _e613, _e614) * 0.4f);
    let _e617 = (*uv_4);
    let _e619 = o[0u];
    let _e622 = l_2;
    let _e623 = textureSampleLevel(T_blurT, sLin, (_e617 + vec2<f32>(_e619, 0f)), _e622);
    let _e625 = z;
    let _e626 = u;
    let _e629 = s;
    s = (_e629 + (clamp(_e623.xyz, _e625, _e626) * 0.15f));
    let _e631 = (*uv_4);
    let _e633 = o[0u];
    let _e636 = l_2;
    let _e637 = textureSampleLevel(T_blurT, sLin, (_e631 - vec2<f32>(_e633, 0f)), _e636);
    let _e639 = z;
    let _e640 = u;
    let _e643 = s;
    s = (_e643 + (clamp(_e637.xyz, _e639, _e640) * 0.15f));
    let _e645 = (*uv_4);
    let _e647 = o[1u];
    let _e650 = l_2;
    let _e651 = textureSampleLevel(T_blurT, sLin, (_e645 + vec2<f32>(0f, _e647)), _e650);
    let _e653 = z;
    let _e654 = u;
    let _e657 = s;
    s = (_e657 + (clamp(_e651.xyz, _e653, _e654) * 0.15f));
    let _e659 = (*uv_4);
    let _e661 = o[1u];
    let _e664 = l_2;
    let _e665 = textureSampleLevel(T_blurT, sLin, (_e659 - vec2<f32>(0f, _e661)), _e664);
    let _e667 = z;
    let _e668 = u;
    let _e671 = s;
    s = (_e671 + (clamp(_e665.xyz, _e667, _e668) * 0.15f));
    let _e673 = s;
    return _e673;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_48: vec3<f32>;
    var param_49: f32;

    let _e595 = (*rgb_1);
    y_1 = dot(clamp(_e595, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e598 = (*rgb_1);
    param_48 = _e598;
    let _e599 = (*skinRange_1);
    param_49 = _e599;
    let _e600 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_48), (&param_49));
    let _e601 = y_1;
    let _e604 = y_1;
    return ((_e600 * smoothstep(0.07f, 0.2f, _e601)) * (1f - smoothstep(0.93f, 1f, _e604)));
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

    let _e618 = unnamed_1.B_P[12i];
    let _e620 = (abs(_e618) > 0.001f);
    phi_6682_ = _e620;
    if _e620 {
        let _e621 = (*skinGain);
        let _e623 = (*skinReg);
        phi_6682_ = ((_e621 > 0f) || (_e623 > 0.5f));
    }
    let _e627 = phi_6682_;
    if !(_e627) {
        let _e629 = (*c_6);
        return _e629;
    }
    let _e632 = unnamed_1.B_P[13i];
    rng = _e632;
    let _e633 = (*c_6);
    param_50 = _e633;
    let _e634 = rng;
    param_51 = _e634;
    let _e635 = skinMask_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
    sk = _e635;
    let _e636 = (*skinReg);
    if (_e636 > 0.5f) {
        let _e638 = (*regMask);
        let _e640 = sk;
        sk = (_e640 * smoothstep(0.08f, 0.55f, _e638));
    } else {
        let _e642 = (*skinGain);
        let _e643 = sk;
        sk = (_e643 * _e642);
    }
    let _e645 = sk;
    let _e647 = (*skinReg);
    if ((_e645 > 0f) && (_e647 < 0.5f)) {
        let _e651 = (*size_1)[0u];
        let _e653 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e651, _e653) * 0.008f)), 2f, 8f);
        let _e658 = (*uv_5);
        param_52 = _e658;
        let _e659 = lod_5;
        param_53 = _e659;
        let _e660 = (*size_1);
        param_54 = _e660;
        let _e661 = (*blurScale_1);
        param_55 = _e661;
        let _e662 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_52), (&param_53), (&param_54), (&param_55));
        param_56 = _e662;
        let _e663 = rng;
        param_57 = _e663;
        let _e664 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_56), (&param_57));
        let _e666 = sk;
        sk = (_e666 * smoothstep(0.03f, 0.4f, _e664));
    }
    let _e668 = sk;
    if (_e668 > 0f) {
        let _e670 = (*c_6);
        yy = dot(_e670, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e672 = (*c_6);
        I = dot(_e672, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e674 = (*c_6);
        Q = dot(_e674, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e678 = unnamed_1.B_P[12i];
        let _e681 = sk;
        ang = ((-(_e678) * 0.32f) * _e681);
        let _e683 = ang;
        ca = cos(_e683);
        let _e685 = ang;
        sa = sin(_e685);
        let _e687 = I;
        let _e688 = ca;
        let _e690 = Q;
        let _e691 = sa;
        I2_ = ((_e687 * _e688) - (_e690 * _e691));
        let _e694 = I;
        let _e695 = sa;
        let _e697 = Q;
        let _e698 = ca;
        Q2_ = ((_e694 * _e695) + (_e697 * _e698));
        let _e701 = yy;
        let _e702 = I2_;
        let _e705 = Q2_;
        let _e708 = yy;
        let _e709 = I2_;
        let _e712 = Q2_;
        let _e715 = yy;
        let _e716 = I2_;
        let _e719 = Q2_;
        (*c_6) = max(vec3<f32>(((_e701 + (0.956f * _e702)) + (0.621f * _e705)), ((_e708 - (0.272f * _e709)) - (0.647f * _e712)), ((_e715 - (1.106f * _e716)) + (1.703f * _e719))), vec3<f32>(0f, 0f, 0f));
    }
    let _e724 = (*c_6);
    return _e724;
}

fn hue2rgb_u0028_f1_u003b(h_3: ptr<function, f32>) -> vec3<f32> {
    var p_2: vec3<f32>;

    let _e592 = (*h_3);
    p_2 = (abs(((fract((vec3(_e592) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e602 = p_2;
    return clamp(_e602, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_5: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e592 = (*a_5);
    let _e593 = (*b_4);
    return (_e592 >= _e593);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e591 = (*c_7);
    return pow(max(_e591, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_7: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_6: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e597 = (*x_7)[0u];
    let _e599 = (*x_7)[1u];
    let _e601 = (*x_7)[2u];
    m_1 = max(_e597, max(_e599, _e601));
    let _e604 = m_1;
    let _e605 = (*knee);
    if (_e604 <= _e605) {
        let _e607 = (*x_7);
        return _e607;
    }
    let _e608 = (*knee);
    a_6 = max((1f - _e608), 0.001f);
    let _e611 = (*knee);
    let _e612 = a_6;
    let _e613 = m_1;
    let _e614 = (*knee);
    let _e616 = a_6;
    m2_ = (_e611 + (_e612 * tanh(((_e613 - _e614) / _e616))));
    let _e621 = (*x_7);
    let _e622 = m2_;
    let _e623 = m_1;
    y_2 = (_e621 * (_e622 / _e623));
    let _e626 = y_2;
    let _e627 = m2_;
    let _e629 = m_1;
    return mix(_e626, vec3(_e627), vec3(smoothstep(1f, 2.2f, _e629)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e591 = (*c_8);
    return pow(max(_e591, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_58: f32;

    let _e594 = (*hueDeg);
    param_58 = fract((_e594 / 360f));
    let _e597 = hue2rgb_u0028_f1_u003b((&param_58));
    col = _e597;
    let _e598 = col;
    let _e600 = col;
    let _e601 = (*L);
    col = mix((_e598 * vec3<f32>(1f, 0.55f, 0.45f)), _e600, vec3(smoothstep(0.05f, 0.6f, _e601)));
    let _e605 = col;
    let _e606 = (*L);
    return mix(_e605, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e606))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e593 = (*p_3)[0u];
    let _e595 = (*p_3)[1u];
    let _e597 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e593, _e595, _e597) * 0.1031f));
    let _e601 = p3_;
    let _e602 = p3_;
    let _e607 = p3_;
    p3_ = (_e607 + vec3(dot(_e601, (_e602.yzx + vec3(33.33f)))));
    let _e611 = p3_[0u];
    let _e613 = p3_[1u];
    let _e616 = p3_[2u];
    return fract(((_e611 + _e613) * _e616));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_59: vec2<f32>;

    let _e593 = (*c_9);
    let _e594 = (*seed);
    param_59 = (_e593 + vec2(_e594));
    let _e597 = dl_hash12_u0028_vf2_u003b((&param_59));
    return ((_e597 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e592 = (*d_1);
    let _e593 = (*d_1);
    t = max(0f, (1f - ((_e592 * _e593) * 0.25f)));
    let _e598 = t;
    let _e599 = t;
    return (_e598 * _e599);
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

    let _e610 = (*p_4);
    i_8 = floor(_e610);
    let _e612 = (*p_4);
    let _e613 = i_8;
    f_4 = (_e612 - _e613);
    let _e615 = (*sigma);
    let _e617 = (*sigma);
    inv = (1f / ((2f * _e615) * _e617));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e620 = k;
        if (_e620 < 4i) {
            let _e623 = f_4[0u];
            let _e624 = k;
            dx = (_e623 - f32((_e624 - 1i)));
            let _e629 = f_4[1u];
            let _e630 = k;
            dy = (_e629 - f32((_e630 - 1i)));
            let _e634 = k;
            let _e635 = dx;
            let _e637 = dx;
            let _e639 = inv;
            let _e642 = dx;
            param_60 = _e642;
            let _e643 = dl_win_u0028_f1_u003b((&param_60));
            wx[_e634] = (exp(((-(_e635) * _e637) * _e639)) * _e643);
            let _e646 = k;
            let _e647 = dy;
            let _e649 = dy;
            let _e651 = inv;
            let _e654 = dy;
            param_61 = _e654;
            let _e655 = dl_win_u0028_f1_u003b((&param_61));
            wy[_e646] = (exp(((-(_e647) * _e649) * _e651)) * _e655);
            let _e658 = k;
            let _e660 = wx[_e658];
            let _e661 = k;
            let _e663 = wx[_e661];
            let _e665 = nx;
            nx = (_e665 + (_e660 * _e663));
            let _e667 = k;
            let _e669 = wy[_e667];
            let _e670 = k;
            let _e672 = wy[_e670];
            let _e674 = ny;
            ny = (_e674 + (_e669 * _e672));
            continue;
        } else {
            break;
        }
        continuing {
            let _e676 = k;
            k = (_e676 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e678 = y_3;
        if (_e678 < 4i) {
            x_8 = 0i;
            loop {
                let _e680 = x_8;
                if (_e680 < 4i) {
                    let _e682 = x_8;
                    let _e684 = wx[_e682];
                    let _e685 = y_3;
                    let _e687 = wy[_e685];
                    let _e689 = i_8;
                    let _e690 = x_8;
                    let _e693 = y_3;
                    param_62 = (_e689 + vec2<f32>(f32((_e690 - 1i)), f32((_e693 - 1i))));
                    let _e698 = (*seed_1);
                    param_63 = _e698;
                    let _e699 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_62), (&param_63));
                    let _e701 = acc;
                    acc = (_e701 + ((_e684 * _e687) * _e699));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e703 = x_8;
                    x_8 = (_e703 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e705 = y_3;
            y_3 = (_e705 + 1i);
        }
    }
    let _e707 = acc;
    let _e708 = nx;
    let _e709 = ny;
    return (_e707 / sqrt((_e708 * _e709)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_64: vec2<f32>;

    let _e593 = (*s_1);
    let _e595 = (*k_1);
    let _e598 = (*s_1);
    let _e600 = (*k_1);
    param_64 = vec2<f32>(((_e593 * 12.9898f) + (_e595 * 78.233f)), ((_e598 * 3.1731f) + (_e600 * 5.7131f)));
    let _e604 = dl_hash12_u0028_vf2_u003b((&param_64));
    return _e604;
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

    let _e755 = (*fuvDown)[0u];
    let _e757 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e755, (1f - _e757));
    let _e761 = (*outSize)[0u];
    let _e763 = (*outSize)[1u];
    mx_1 = max(_e761, _e763);
    let _e765 = (*leakSeed);
    if (_e765 > 0.5f) {
        let _e767 = (*leakSeed);
        param_65 = _e767;
        param_66 = 91f;
        let _e768 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_65), (&param_66));
        let _e769 = (*leakSeed);
        param_67 = _e769;
        param_68 = 92f;
        let _e770 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_67), (&param_68));
        local_3 = (vec2<f32>(_e768, _e770) * 60f);
    } else {
        local_3 = vec2<f32>(0f, 0f);
    }
    let _e773 = local_3;
    sv = _e773;
    let _e774 = (*outSize);
    let _e776 = mx_1;
    hx = ((_e774 * 0.5f) / vec2(_e776));
    let _e779 = fuv;
    let _e782 = (*outSize);
    let _e784 = mx_1;
    Q_1 = (((_e779 - vec2(0.5f)) * _e782) / vec2(_e784));
    let _e787 = (*leakType);
    ty = i32((_e787 + 0.5f));
    let _e790 = (*leakAngle);
    a0_ = (_e790 * 0.017453292f);
    let _e792 = a0_;
    let _e794 = a0_;
    dir = vec2<f32>(cos(_e792), -(sin(_e794)));
    let _e799 = dir[1u];
    let _e802 = dir[0u];
    per = vec2<f32>(-(_e799), _e802);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e804 = ty;
    if (_e804 == 0i) {
        i_9 = 0i;
        loop {
            let _e806 = i_9;
            if (_e806 < 2i) {
                let _e808 = i_9;
                fi = f32(_e808);
                let _e810 = a0_;
                let _e811 = fi;
                ang_1 = (_e810 + (_e811 * 2.4f));
                let _e814 = ang_1;
                let _e816 = ang_1;
                dr = vec2<f32>(cos(_e814), -(sin(_e816)));
                let _e820 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e820 * 0.6f));
                let _e823 = fuv;
                let _e824 = sc;
                let _e826 = (*outSize);
                let _e828 = mx_1;
                q_2 = (((_e823 - _e824) * _e826) / vec2(_e828));
                let _e831 = q_2;
                dist = length(_e831);
                let _e833 = q_2;
                let _e835 = dr[1u];
                let _e838 = dr[0u];
                along = dot(_e833, vec2<f32>(-(_e835), _e838));
                let _e841 = q_2;
                let _e842 = dr;
                radial = dot(_e841, _e842);
                let _e844 = q_2;
                let _e848 = fi;
                let _e852 = sv;
                let _e854 = fi;
                param_69 = ((((_e844 * 3f) + vec2(11f)) + vec2((_e848 * 17f))) + _e852);
                param_70 = 0.9f;
                param_71 = (5f + _e854);
                let _e856 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_69), (&param_70), (&param_71));
                n1_ = _e856;
                let _e857 = along;
                let _e859 = radial;
                let _e862 = fi;
                let _e866 = sv;
                let _e868 = fi;
                param_72 = ((vec2<f32>((_e857 * 5f), (_e859 * 0.8f)) + vec2((_e862 * 13f))) + _e866);
                param_73 = 0.8f;
                param_74 = (9f + _e868);
                let _e870 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
                streak = _e870;
                let _e871 = dist;
                prof = exp((-(_e871) * 2.7f));
                let _e875 = prof;
                let _e876 = n1_;
                let _e881 = streak;
                let _e886 = (*leak);
                let _e889 = fi;
                L_1 = (((((_e875 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e876)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e881)))) * _e886) * 1.4f) / (1f + (0.9f * _e889)));
                let _e893 = (*leakHue);
                let _e894 = fi;
                let _e897 = L_1;
                param_75 = _e897;
                param_76 = (_e893 + (_e894 * 28f));
                let _e898 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
                param_77 = _e898;
                let _e899 = toLin22_u0028_vf3_u003b((&param_77));
                let _e900 = L_1;
                let _e903 = acc_1;
                acc_1 = (_e903 + ((_e899 * _e900) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e905 = i_9;
                i_9 = (_e905 + 1i);
            }
        }
    } else {
        let _e907 = ty;
        if (_e907 == 1i) {
            let _e910 = hx[0u];
            let _e912 = dir[0u];
            let _e917 = hx[1u];
            let _e919 = dir[1u];
            tt = min((_e910 / max(abs(_e912), 0.001f)), (_e917 / max(abs(_e919), 0.001f)));
            let _e924 = dir;
            let _e925 = tt;
            sc_1 = ((_e924 * _e925) * 1.02f);
            let _e928 = Q_1;
            let _e929 = sc_1;
            dist_1 = length((_e928 - _e929));
            let _e932 = Q_1;
            let _e936 = sv;
            param_78 = (((_e932 * 2.4f) + vec2(7f)) + _e936);
            param_79 = 0.9f;
            param_80 = 21f;
            let _e938 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
            n1_1 = _e938;
            let _e939 = dist_1;
            let _e944 = n1_1;
            let _e949 = (*leak);
            L_2 = (((exp(-(pow((_e939 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e944)))) * _e949) * 1.7f);
            let _e952 = L_2;
            param_81 = _e952;
            let _e953 = (*leakHue);
            param_82 = _e953;
            let _e954 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
            param_83 = _e954;
            let _e955 = toLin22_u0028_vf3_u003b((&param_83));
            let _e956 = L_2;
            let _e959 = acc_1;
            acc_1 = (_e959 + ((_e955 * _e956) * 0.8f));
        } else {
            let _e961 = ty;
            if (_e961 == 2i) {
                let _e963 = Q_1;
                let _e964 = dir;
                sp = dot(_e963, _e964);
                let _e966 = Q_1;
                let _e967 = per;
                tp = dot(_e966, _e967);
                let _e969 = sp;
                z1_ = ((_e969 - 0.27f) / 0.085f);
                let _e972 = sp;
                z2_ = ((_e972 - 0.27f) / 0.34f);
                let _e975 = z1_;
                let _e977 = z1_;
                let _e980 = z2_;
                let _e982 = z2_;
                band = (exp((-(_e975) * _e977)) + (0.35f * exp((-(_e980) * _e982))));
                let _e987 = tp;
                let _e992 = sv;
                param_84 = ((vec2<f32>((_e987 * 3.2f), 0.5f) + vec2(31f)) + _e992);
                param_85 = 0.8f;
                param_86 = 31f;
                let _e994 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                v_3 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e994)));
                let _e998 = band;
                let _e999 = v_3;
                let _e1001 = tp;
                let _e1006 = (*leak);
                L_3 = ((((_e998 * _e999) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e1001)))) * _e1006) * 1.4f);
                let _e1009 = (*leakHue);
                let _e1010 = sp;
                let _e1013 = L_3;
                param_87 = _e1013;
                param_88 = (_e1009 + (14f * _e1010));
                let _e1014 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                param_89 = _e1014;
                let _e1015 = toLin22_u0028_vf3_u003b((&param_89));
                let _e1016 = L_3;
                let _e1019 = acc_1;
                acc_1 = (_e1019 + ((_e1015 * _e1016) * 0.8f));
            } else {
                let _e1021 = ty;
                if (_e1021 == 3i) {
                    let _e1024 = hx[0u];
                    let _e1026 = dir[0u];
                    let _e1031 = hx[1u];
                    let _e1033 = dir[1u];
                    tt_1 = min((_e1024 / max(abs(_e1026), 0.001f)), (_e1031 / max(abs(_e1033), 0.001f)));
                    let _e1038 = dir;
                    let _e1039 = tt_1;
                    sc_2 = ((_e1038 * _e1039) * 1.05f);
                    let _e1042 = dir;
                    ax = -(_e1042);
                    let _e1044 = Q_1;
                    let _e1045 = sc_2;
                    r_2 = (_e1044 - _e1045);
                    let _e1047 = r_2;
                    let _e1048 = ax;
                    along_1 = dot(_e1047, _e1048);
                    let _e1050 = r_2;
                    let _e1052 = ax[1u];
                    let _e1055 = ax[0u];
                    lat = dot(_e1050, vec2<f32>(-(_e1052), _e1055));
                    let _e1058 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e1058, 0f)));
                    let _e1062 = lat;
                    let _e1064 = along_1;
                    let _e1069 = sv;
                    param_90 = ((vec2<f32>((_e1062 * 7f), (_e1064 * 2f)) + vec2(41f)) + _e1069);
                    param_91 = 0.8f;
                    param_92 = 33f;
                    let _e1071 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                    n1_2 = _e1071;
                    let _e1072 = lat;
                    let _e1073 = w_1;
                    zl = (_e1072 / _e1073);
                    let _e1075 = zl;
                    let _e1077 = zl;
                    let _e1080 = along_1;
                    let _e1086 = along_1;
                    let _e1089 = n1_2;
                    let _e1094 = (*leak);
                    L_4 = (((((exp((-(_e1075) * _e1077)) * exp((-(max(_e1080, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e1086)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e1089)))) * _e1094) * 2f);
                    let _e1097 = (*leakHue);
                    let _e1098 = along_1;
                    let _e1101 = L_4;
                    param_93 = _e1101;
                    param_94 = (_e1097 + (20f * _e1098));
                    let _e1102 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                    param_95 = _e1102;
                    let _e1103 = toLin22_u0028_vf3_u003b((&param_95));
                    let _e1104 = L_4;
                    let _e1107 = acc_1;
                    acc_1 = (_e1107 + ((_e1103 * _e1104) * 0.8f));
                } else {
                    let _e1109 = ty;
                    if (_e1109 == 4i) {
                        let _e1111 = Q_1;
                        let _e1112 = dir;
                        let _e1114 = dir;
                        let _e1116 = hx;
                        sp_1 = (dot(_e1111, _e1112) / max(dot(abs(_e1114), _e1116), 0.001f));
                        let _e1120 = Q_1;
                        let _e1124 = sv;
                        param_96 = (((_e1120 * 1.7f) + vec2(3f)) + _e1124);
                        param_97 = 1f;
                        param_98 = 41f;
                        let _e1126 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_96), (&param_97), (&param_98));
                        n1_3 = _e1126;
                        let _e1127 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1127);
                        let _e1129 = sm;
                        let _e1130 = sm;
                        let _e1132 = n1_3;
                        let _e1137 = (*leak);
                        L_5 = ((((_e1129 * _e1130) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1132)))) * _e1137) * 1.15f);
                        let _e1140 = (*leakHue);
                        let _e1141 = sp_1;
                        let _e1144 = L_5;
                        param_99 = _e1144;
                        param_100 = (_e1140 + (22f * _e1141));
                        let _e1145 = leakColor_u0028_f1_u003b_f1_u003b((&param_99), (&param_100));
                        param_101 = _e1145;
                        let _e1146 = toLin22_u0028_vf3_u003b((&param_101));
                        let _e1147 = L_5;
                        let _e1150 = acc_1;
                        acc_1 = (_e1150 + ((_e1146 * _e1147) * 0.8f));
                    } else {
                        let _e1152 = ty;
                        if (_e1152 == 6i) {
                            let _e1154 = (*leakSeed);
                            s_2 = (_e1154 + 1f);
                            let _e1156 = s_2;
                            param_102 = _e1156;
                            param_103 = 1f;
                            let _e1157 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                            ns = (1i + i32(floor((_e1157 * 2.999f))));
                            i_10 = 0i;
                            loop {
                                let _e1162 = i_10;
                                if (_e1162 < 3i) {
                                    let _e1164 = i_10;
                                    let _e1165 = ns;
                                    if (_e1164 >= _e1165) {
                                        break;
                                    }
                                    let _e1167 = i_10;
                                    fi_1 = f32(_e1167);
                                    let _e1169 = fi_1;
                                    k_2 = (10f * _e1169);
                                    let _e1171 = a0_;
                                    let _e1172 = k_2;
                                    let _e1174 = s_2;
                                    param_104 = _e1174;
                                    param_105 = (2f + _e1172);
                                    let _e1175 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    let _e1179 = fi_1;
                                    let _e1180 = k_2;
                                    let _e1182 = s_2;
                                    param_106 = _e1182;
                                    param_107 = (3f + _e1180);
                                    let _e1183 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    ang_2 = ((_e1171 + ((_e1175 - 0.5f) * 5.4f)) + (_e1179 * (1.5f + (1.8f * _e1183))));
                                    let _e1188 = ang_2;
                                    let _e1190 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1188), -(sin(_e1190)));
                                    let _e1195 = hx[0u];
                                    let _e1197 = dr_1[0u];
                                    let _e1202 = hx[1u];
                                    let _e1204 = dr_1[1u];
                                    tt_2 = min((_e1195 / max(abs(_e1197), 0.001f)), (_e1202 / max(abs(_e1204), 0.001f)));
                                    let _e1209 = dr_1;
                                    let _e1210 = tt_2;
                                    let _e1212 = k_2;
                                    let _e1214 = s_2;
                                    param_108 = _e1214;
                                    param_109 = (4f + _e1212);
                                    let _e1215 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    sc_3 = ((_e1209 * _e1210) * mix(0.8f, 1.14f, _e1215));
                                    let _e1218 = k_2;
                                    let _e1220 = s_2;
                                    param_110 = _e1220;
                                    param_111 = (5f + _e1218);
                                    let _e1221 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    phi = (_e1221 * 6.2832f);
                                    let _e1223 = k_2;
                                    let _e1225 = s_2;
                                    param_112 = _e1225;
                                    param_113 = (6f + _e1223);
                                    let _e1226 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                    st = _e1226;
                                    let _e1227 = phi;
                                    let _e1229 = phi;
                                    e1_ = vec2<f32>(cos(_e1227), sin(_e1229));
                                    let _e1233 = e1_[1u];
                                    let _e1236 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1233), _e1236);
                                    let _e1238 = k_2;
                                    let _e1240 = s_2;
                                    param_114 = _e1240;
                                    param_115 = (7f + _e1238);
                                    let _e1241 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                    ra = mix(0.12f, 0.52f, _e1241);
                                    let _e1243 = ra;
                                    let _e1244 = k_2;
                                    let _e1246 = s_2;
                                    param_116 = _e1246;
                                    param_117 = (8f + _e1244);
                                    let _e1247 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                    rb = (_e1243 * mix(0.22f, 1f, _e1247));
                                    let _e1250 = st;
                                    let _e1252 = st;
                                    if ((_e1250 > 0.34f) && (_e1252 < 0.67f)) {
                                        let _e1255 = k_2;
                                        let _e1257 = s_2;
                                        param_118 = _e1257;
                                        param_119 = (9f + _e1255);
                                        let _e1258 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_118), (&param_119));
                                        ra = mix(0.55f, 1.1f, _e1258);
                                        let _e1260 = k_2;
                                        let _e1262 = s_2;
                                        param_120 = _e1262;
                                        param_121 = (10f + _e1260);
                                        let _e1263 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_120), (&param_121));
                                        rb = mix(0.035f, 0.11f, _e1263);
                                    }
                                    let _e1265 = Q_1;
                                    let _e1266 = sc_3;
                                    q_3 = (_e1265 - _e1266);
                                    let _e1268 = q_3;
                                    let _e1269 = e1_;
                                    let _e1271 = ra;
                                    uu = (dot(_e1268, _e1269) / _e1271);
                                    let _e1273 = q_3;
                                    let _e1274 = e2_;
                                    let _e1276 = rb;
                                    vv = (dot(_e1273, _e1274) / _e1276);
                                    let _e1278 = uu;
                                    let _e1279 = uu;
                                    let _e1281 = vv;
                                    let _e1282 = vv;
                                    d2_ = ((_e1278 * _e1279) + (_e1281 * _e1282));
                                    let _e1285 = d2_;
                                    lobe = exp((-(pow(_e1285, 0.8f)) * 1.3f));
                                    let _e1290 = st;
                                    if (_e1290 >= 0.67f) {
                                        let _e1292 = k_2;
                                        let _e1294 = s_2;
                                        param_122 = _e1294;
                                        param_123 = (11f + _e1292);
                                        let _e1295 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_122), (&param_123));
                                        R = mix(0.22f, 0.42f, _e1295);
                                        let _e1297 = d2_;
                                        let _e1299 = ra;
                                        let _e1301 = R;
                                        zr = (((sqrt(_e1297) * _e1299) - _e1301) / 0.05f);
                                        let _e1304 = lobe;
                                        let _e1306 = zr;
                                        let _e1308 = zr;
                                        let _e1312 = d2_;
                                        lobe = ((0.8f * _e1304) + ((0.5f * exp((-(_e1306) * _e1308))) * exp((-(_e1312) * 0.25f))));
                                    }
                                    let _e1318 = uu;
                                    let _e1320 = vv;
                                    let _e1325 = fi_1;
                                    let _e1329 = sv;
                                    let _e1331 = fi_1;
                                    param_124 = (((vec2<f32>((_e1318 * 2.2f), (_e1320 * 3.4f)) + vec2(60f)) + vec2((_e1325 * 9f))) + _e1329);
                                    param_125 = 0.85f;
                                    param_126 = (61f + (_e1331 * 7f));
                                    let _e1334 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_124), (&param_125), (&param_126));
                                    n1_4 = _e1334;
                                    let _e1335 = k_2;
                                    let _e1337 = s_2;
                                    param_127 = _e1337;
                                    param_128 = (12f + _e1335);
                                    let _e1338 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_127), (&param_128));
                                    let _e1340 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1338) / (1f + (0.55f * _e1340)));
                                    let _e1344 = lobe;
                                    let _e1345 = n1_4;
                                    let _e1350 = amp;
                                    let _e1352 = (*leak);
                                    L_6 = ((((_e1344 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1345)))) * _e1350) * _e1352) * 1.7f);
                                    let _e1355 = (*leakHue);
                                    let _e1356 = k_2;
                                    let _e1358 = s_2;
                                    param_129 = _e1358;
                                    param_130 = (13f + _e1356);
                                    let _e1359 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_129), (&param_130));
                                    hue_1 = (_e1355 + ((_e1359 - 0.5f) * 80f));
                                    let _e1363 = L_6;
                                    param_131 = _e1363;
                                    let _e1364 = hue_1;
                                    param_132 = _e1364;
                                    let _e1365 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                                    param_133 = _e1365;
                                    let _e1366 = toLin22_u0028_vf3_u003b((&param_133));
                                    let _e1367 = L_6;
                                    let _e1370 = acc_1;
                                    acc_1 = (_e1370 + ((_e1366 * _e1367) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1372 = i_10;
                                    i_10 = (_e1372 + 1i);
                                }
                            }
                        } else {
                            let _e1375 = hx[0u];
                            let _e1377 = Q_1[0u];
                            let _e1381 = hx[1u];
                            let _e1383 = Q_1[1u];
                            e_7 = min((_e1375 - abs(_e1377)), (_e1381 - abs(_e1383)));
                            let _e1388 = Q_1[1u];
                            let _e1390 = Q_1[0u];
                            an = atan2(_e1388, _e1390);
                            let _e1392 = Q_1;
                            let _e1393 = Q_1;
                            ud = (_e1392 / vec2(max(length(_e1393), 0.001f)));
                            let _e1398 = ud;
                            let _e1400 = e_7;
                            let _e1402 = e_7;
                            let _e1409 = sv;
                            param_134 = ((((_e1398 * 2.4f) + vec2<f32>((_e1400 * 4f), (-(_e1402) * 2.6f))) + vec2(17f)) + _e1409);
                            param_135 = 0.8f;
                            param_136 = 51f;
                            let _e1411 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136));
                            n1_5 = _e1411;
                            let _e1412 = Q_1;
                            let _e1416 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1412 + vec2(0.0001f))), _e1416), -1f, 1f)));
                            let _e1421 = e_7;
                            let _e1426 = n1_5;
                            let _e1431 = side;
                            let _e1433 = (*leak);
                            L_7 = ((((exp((-(max(_e1421, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1426)))) * _e1431) * _e1433) * 1.15f);
                            let _e1436 = (*leakHue);
                            let _e1437 = an;
                            let _e1441 = L_7;
                            param_137 = _e1441;
                            param_138 = (_e1436 + (30f * sin(_e1437)));
                            let _e1442 = leakColor_u0028_f1_u003b_f1_u003b((&param_137), (&param_138));
                            param_139 = _e1442;
                            let _e1443 = toLin22_u0028_vf3_u003b((&param_139));
                            let _e1444 = L_7;
                            let _e1447 = acc_1;
                            acc_1 = (_e1447 + ((_e1443 * _e1444) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1449 = acc_1;
    return _e1449;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_140: vec2<f32>;
    var param_141: vec2<f32>;
    var param_142: f32;
    var param_143: f32;
    var param_144: f32;
    var param_145: f32;
    var param_146: f32;

    let _e599 = (*fuvDown_1);
    param_140 = _e599;
    let _e600 = (*outSize_1);
    param_141 = _e600;
    let _e603 = unnamed_1.B_P[29i];
    param_142 = _e603;
    let _e606 = unnamed_1.B_P[32i];
    param_143 = _e606;
    let _e609 = unnamed_1.B_P[33i];
    param_144 = _e609;
    let _e612 = unnamed_1.B_P[31i];
    param_145 = _e612;
    let _e615 = unnamed_1.B_P[30i];
    param_146 = _e615;
    let _e616 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_140), (&param_141), (&param_142), (&param_143), (&param_144), (&param_145), (&param_146));
    return _e616;
}

fn lyLum_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> f32 {
    let _e591 = (*c_10);
    return dot(_e591, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_3: f32;
    var param_147: vec3<f32>;
    var n: f32;
    var x_9: f32;

    let _e595 = (*c_11);
    param_147 = _e595;
    let _e596 = lyLum_u0028_vf3_u003b((&param_147));
    l_3 = _e596;
    let _e598 = (*c_11)[0u];
    let _e600 = (*c_11)[1u];
    let _e602 = (*c_11)[2u];
    n = min(_e598, min(_e600, _e602));
    let _e606 = (*c_11)[0u];
    let _e608 = (*c_11)[1u];
    let _e610 = (*c_11)[2u];
    x_9 = max(_e606, max(_e608, _e610));
    let _e613 = n;
    if (_e613 < 0f) {
        let _e615 = l_3;
        let _e616 = (*c_11);
        let _e617 = l_3;
        let _e620 = l_3;
        let _e622 = l_3;
        let _e623 = n;
        (*c_11) = (vec3(_e615) + (((_e616 - vec3(_e617)) * _e620) / vec3(max((_e622 - _e623), 0.00001f))));
    }
    let _e630 = x_9;
    if (_e630 > 1f) {
        let _e632 = l_3;
        let _e633 = (*c_11);
        let _e634 = l_3;
        let _e637 = l_3;
        let _e640 = x_9;
        let _e641 = l_3;
        (*c_11) = (vec3(_e632) + (((_e633 - vec3(_e634)) * (1f - _e637)) / vec3(max((_e640 - _e641), 0.00001f))));
    }
    let _e648 = (*c_11);
    return _e648;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_12: ptr<function, vec3<f32>>, l_4: ptr<function, f32>) -> vec3<f32> {
    var param_148: vec3<f32>;
    var param_149: vec3<f32>;

    let _e594 = (*c_12);
    let _e595 = (*l_4);
    let _e596 = (*c_12);
    param_148 = _e596;
    let _e597 = lyLum_u0028_vf3_u003b((&param_148));
    param_149 = (_e594 + vec3((_e595 - _e597)));
    let _e601 = lyClip_u0028_vf3_u003b((&param_149));
    return _e601;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m_2: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_150: vec3<f32>;
    var param_151: vec3<f32>;
    var param_152: f32;
    var param_153: vec3<f32>;
    var param_154: vec3<f32>;
    var param_155: f32;

    let _e600 = (*m_2);
    if (_e600 == 1i) {
        let _e602 = (*B);
        let _e603 = (*S);
        return (_e602 * _e603);
    }
    let _e605 = (*m_2);
    if (_e605 == 2i) {
        let _e607 = (*B);
        let _e610 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e607) * (vec3(1f) - _e610)));
    }
    let _e616 = (*m_2);
    if (_e616 == 3i) {
        let _e618 = (*B);
        let _e620 = (*S);
        let _e622 = (*B);
        let _e626 = (*S);
        let _e632 = (*B);
        return mix(((_e618 * 2f) * _e620), (vec3(1f) - (((vec3(1f) - _e622) * 2f) * (vec3(1f) - _e626))), step(vec3(0.5f), _e632));
    }
    let _e636 = (*m_2);
    if (_e636 == 4i) {
        let _e638 = (*B);
        let _e642 = (*B);
        let _e646 = (*B);
        let _e648 = (*B);
        let _e651 = (*B);
        D = mix((((((_e638 * 16f) - vec3(12f)) * _e642) + vec3(4f)) * _e646), sqrt(max(_e648, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e651));
        let _e655 = (*B);
        let _e656 = (*S);
        let _e660 = (*B);
        let _e662 = (*B);
        let _e667 = (*B);
        let _e668 = (*S);
        let _e672 = D;
        let _e673 = (*B);
        let _e677 = (*S);
        return mix((_e655 - (((vec3(1f) - (_e656 * 2f)) * _e660) * (vec3(1f) - _e662))), (_e667 + (((_e668 * 2f) - vec3(1f)) * (_e672 - _e673))), step(vec3(0.5f), _e677));
    }
    let _e681 = (*m_2);
    if (_e681 == 5i) {
        let _e683 = (*B);
        let _e685 = (*S);
        let _e687 = (*B);
        let _e691 = (*S);
        let _e697 = (*S);
        return mix(((_e683 * 2f) * _e685), (vec3(1f) - (((vec3(1f) - _e687) * 2f) * (vec3(1f) - _e691))), step(vec3(0.5f), _e697));
    }
    let _e701 = (*m_2);
    if (_e701 == 6i) {
        let _e703 = (*B);
        let _e704 = (*S);
        return min(_e703, _e704);
    }
    let _e706 = (*m_2);
    if (_e706 == 7i) {
        let _e708 = (*B);
        let _e709 = (*S);
        return max(_e708, _e709);
    }
    let _e711 = (*m_2);
    if (_e711 == 8i) {
        let _e713 = (*B);
        let _e714 = (*S);
        return min((_e713 / max((vec3(1f) - _e714), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e720 = (*m_2);
    if (_e720 == 9i) {
        let _e722 = (*B);
        let _e725 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e722) / max(_e725, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e731 = (*m_2);
    if (_e731 == 10i) {
        let _e733 = (*B);
        let _e734 = (*S);
        return abs((_e733 - _e734));
    }
    let _e737 = (*m_2);
    if (_e737 == 11i) {
        let _e739 = (*B);
        let _e740 = (*S);
        let _e742 = (*B);
        let _e744 = (*S);
        return ((_e739 + _e740) - ((_e742 * 2f) * _e744));
    }
    let _e747 = (*m_2);
    if (_e747 == 12i) {
        let _e749 = (*B);
        let _e750 = (*S);
        return min((_e749 + _e750), vec3<f32>(1f, 1f, 1f));
    }
    let _e753 = (*m_2);
    if (_e753 == 13i) {
        let _e755 = (*B);
        param_150 = _e755;
        let _e756 = lyLum_u0028_vf3_u003b((&param_150));
        let _e757 = (*S);
        param_151 = _e757;
        param_152 = _e756;
        let _e758 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_151), (&param_152));
        return _e758;
    }
    let _e759 = (*m_2);
    if (_e759 == 14i) {
        let _e761 = (*S);
        param_153 = _e761;
        let _e762 = lyLum_u0028_vf3_u003b((&param_153));
        let _e763 = (*B);
        param_154 = _e763;
        param_155 = _e762;
        let _e764 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_154), (&param_155));
        return _e764;
    }
    let _e765 = (*S);
    return _e765;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i_11: ptr<function, i32>, uv_6: ptr<function, vec2<f32>>, lod_6: ptr<function, f32>) -> vec4<f32> {
    let _e593 = (*i_11);
    if (_e593 == 0i) {
        let _e595 = (*uv_6);
        let _e596 = (*lod_6);
        let _e597 = textureSampleLevel(T_ly0_, sDust, _e595, _e596);
        return _e597;
    }
    let _e598 = (*i_11);
    if (_e598 == 1i) {
        let _e600 = (*uv_6);
        let _e601 = (*lod_6);
        let _e602 = textureSampleLevel(T_ly1_, sDust, _e600, _e601);
        return _e602;
    }
    let _e603 = (*i_11);
    if (_e603 == 2i) {
        let _e605 = (*uv_6);
        let _e606 = (*lod_6);
        let _e607 = textureSampleLevel(T_ly2_, sDust, _e605, _e606);
        return _e607;
    }
    let _e608 = (*uv_6);
    let _e609 = (*lod_6);
    let _e610 = textureSampleLevel(T_ly3_, sDust, _e608, _e609);
    return _e610;
}

fn l2s_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_156: f32;
    var param_157: f32;
    var param_158: f32;

    let _e595 = (*v_4)[0u];
    param_156 = max(_e595, 0f);
    let _e597 = l2s1_u0028_f1_u003b((&param_156));
    let _e599 = (*v_4)[1u];
    param_157 = max(_e599, 0f);
    let _e601 = l2s1_u0028_f1_u003b((&param_157));
    let _e603 = (*v_4)[2u];
    param_158 = max(_e603, 0f);
    let _e605 = l2s1_u0028_f1_u003b((&param_158));
    return vec3<f32>(_e597, _e601, _e605);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_3: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    var l_5: f32;

    let _e593 = (*r_3);
    (*r_3) = clamp(_e593, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e595 = (*r_3);
    l_5 = dot(_e595, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e597 = l_5;
    let _e599 = (*r_3);
    let _e600 = l_5;
    let _e603 = (*k_3);
    return clamp((vec3(_e597) + ((_e599 - vec3(_e600)) * _e603)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_4: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_6: vec3<f32>;
    var y2_: vec3<f32>;

    let _e594 = (*y_4);
    l_6 = log2((max(_e594, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e599 = l_6;
    let _e600 = (*contrast);
    y2_ = (exp2((_e599 * _e600)) * 0.18f);
    let _e604 = y2_;
    return (max((_e604 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_8: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e592 = (*e_8);
    let _e593 = (*k_4);
    let _e594 = (*e_8);
    return (_e592 / (vec3(1f) + (_e594 * _e593)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_5: ptr<function, vec3<f32>>, k_5: ptr<function, f32>) -> vec3<f32> {
    let _e592 = (*y_5);
    let _e593 = (*k_5);
    let _e594 = (*y_5);
    return (_e592 / (vec3(1f) - (clamp(_e594, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e593)));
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

    let _e646 = (*c_13);
    param_159 = clamp(_e646, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e648 = s2l_u0028_vf3_u003b((&param_159));
    B_1 = _e648;
    let _e649 = (*S_1);
    param_160 = clamp(_e649, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e651 = s2l_u0028_vf3_u003b((&param_160));
    T = _e651;
    let _e652 = (*mode);
    let _e654 = (*mode);
    if ((_e652 == 15i) || (_e654 == 16i)) {
        let _e657 = (*mode);
        k_6 = select(0.55f, 0.82f, (_e657 == 15i));
        let _e660 = B_1;
        param_161 = _e660;
        let _e661 = k_6;
        param_162 = _e661;
        let _e662 = deExpand_u0028_vf3_u003b_f1_u003b((&param_161), (&param_162));
        let _e664 = (*Dp)[2u];
        let _e667 = T;
        param_163 = _e667;
        let _e668 = k_6;
        param_164 = _e668;
        let _e669 = deExpand_u0028_vf3_u003b_f1_u003b((&param_163), (&param_164));
        let _e671 = (*Dp)[1u];
        let _e674 = (*w_2);
        E = ((_e662 * exp2(_e664)) + ((_e669 * exp2(_e671)) * _e674));
        let _e677 = E;
        param_165 = _e677;
        let _e678 = k_6;
        param_166 = _e678;
        let _e679 = deCompress_u0028_vf3_u003b_f1_u003b((&param_165), (&param_166));
        let _e680 = (*mode);
        param_167 = _e679;
        param_168 = select(1.2544f, 1.12f, (_e680 == 15i));
        let _e683 = dePrint_u0028_vf3_u003b_f1_u003b((&param_167), (&param_168));
        r_4 = _e683;
        let _e684 = (*mode);
        let _e687 = r_4;
        param_169 = _e687;
        param_170 = select(1.232f, 1.12f, (_e684 == 15i));
        let _e688 = deSat_u0028_vf3_u003b_f1_u003b((&param_169), (&param_170));
        r_4 = _e688;
    } else {
        let _e689 = (*mode);
        if (_e689 == 22i) {
            k_7 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e691 = T;
            param_171 = _e691;
            let _e692 = k_7;
            param_172 = _e692;
            let _e693 = deExpand_u0028_vf3_u003b_f1_u003b((&param_171), (&param_172));
            let _e694 = (*w_2);
            Ti = (_e693 * _e694);
            let _e696 = B_1;
            param_173 = _e696;
            let _e697 = k_7;
            param_174 = _e697;
            let _e698 = deExpand_u0028_vf3_u003b_f1_u003b((&param_173), (&param_174));
            let _e700 = (*Dp)[2u];
            let _e704 = Ti;
            let _e706 = (*Dp)[1u];
            inside = ((_e698 * exp2((-2f + _e700))) + (_e704 * exp2((-0.25f + _e706))));
            let _e711 = sky;
            param_175 = _e711;
            let _e712 = k_7;
            param_176 = _e712;
            let _e713 = deExpand_u0028_vf3_u003b_f1_u003b((&param_175), (&param_176));
            let _e714 = Ti;
            let _e716 = (*Dp)[1u];
            outside = (_e713 + (_e714 * exp2((-2.5f + _e716))));
            let _e721 = outside;
            let _e722 = inside;
            let _e723 = (*pm);
            E_1 = mix(_e721, _e722, vec3(clamp(_e723, 0f, 1f)));
            let _e727 = E_1;
            param_177 = _e727;
            let _e728 = k_7;
            param_178 = _e728;
            let _e729 = deCompress_u0028_vf3_u003b_f1_u003b((&param_177), (&param_178));
            param_179 = _e729;
            param_180 = 1.15f;
            let _e730 = dePrint_u0028_vf3_u003b_f1_u003b((&param_179), (&param_180));
            param_181 = _e730;
            param_182 = 1.1f;
            let _e731 = deSat_u0028_vf3_u003b_f1_u003b((&param_181), (&param_182));
            r_4 = _e731;
        } else {
            let _e732 = (*mode);
            if (_e732 == 17i) {
                let _e734 = B_1;
                let _e735 = T;
                let _e737 = (*Dp)[1u];
                let _e744 = (*w_2);
                r_4 = (_e734 * (vec3(1f) + ((clamp((_e735 * exp2((_e737 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e744)));
                let _e749 = r_4;
                param_183 = clamp(_e749, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_184 = 1.064f;
                let _e751 = dePrint_u0028_vf3_u003b_f1_u003b((&param_183), (&param_184));
                param_185 = _e751;
                param_186 = 1.12f;
                let _e752 = deSat_u0028_vf3_u003b_f1_u003b((&param_185), (&param_186));
                r_4 = _e752;
            } else {
                let _e753 = (*mode);
                if (_e753 == 18i) {
                    let _e755 = B_1;
                    let _e757 = T;
                    let _e759 = B_1;
                    let _e760 = T;
                    H = (((_e755 * 2f) * _e757) / max((_e759 + _e760), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e764 = B_1;
                    let _e765 = H;
                    let _e766 = (*w_2);
                    param_187 = mix(_e764, _e765, vec3(_e766));
                    param_188 = 1.12f;
                    let _e769 = dePrint_u0028_vf3_u003b_f1_u003b((&param_187), (&param_188));
                    param_189 = _e769;
                    param_190 = 1.12f;
                    let _e770 = deSat_u0028_vf3_u003b_f1_u003b((&param_189), (&param_190));
                    r_4 = _e770;
                } else {
                    let _e771 = (*c_13);
                    param_191 = _e771;
                    let _e772 = toLin22_u0028_vf3_u003b((&param_191));
                    let _e774 = (*Dp)[2u];
                    b2_ = (_e772 * exp2(_e774));
                    let _e777 = (*S_1);
                    param_192 = clamp(_e777, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e779 = toLin22_u0028_vf3_u003b((&param_192));
                    let _e781 = (*Dp)[1u];
                    t2_ = (_e779 * exp2(_e781));
                    let _e784 = (*mode);
                    if (_e784 == 19i) {
                        let _e786 = b2_;
                        let _e787 = b2_;
                        let _e788 = t2_;
                        let _e791 = (*w_2);
                        r_4 = mix(_e786, ((_e787 + _e788) * 0.5f), vec3(_e791));
                    } else {
                        let _e794 = (*mode);
                        if (_e794 == 20i) {
                            let _e796 = b2_;
                            let _e797 = b2_;
                            let _e798 = t2_;
                            let _e800 = (*w_2);
                            r_4 = mix(_e796, max(_e797, _e798), vec3(_e800));
                        } else {
                            let _e803 = b2_;
                            let _e804 = b2_;
                            let _e805 = t2_;
                            let _e807 = (*w_2);
                            r_4 = mix(_e803, min(_e804, _e805), vec3(_e807));
                        }
                    }
                    let _e810 = r_4;
                    param_193 = _e810;
                    let _e811 = toSrgb22_u0028_vf3_u003b((&param_193));
                    return _e811;
                }
            }
        }
    }
    let _e812 = r_4;
    param_194 = _e812;
    let _e813 = l2s_u0028_vf3_u003b((&param_194));
    return _e813;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_12: ptr<function, i32>, uv_7: ptr<function, vec2<f32>>, lod_7: ptr<function, f32>) -> vec4<f32> {
    let _e593 = (*i_12);
    if (_e593 == 0i) {
        let _e595 = (*uv_7);
        let _e596 = (*lod_7);
        let _e597 = textureSampleLevel(T_ly0_, sLin, _e595, _e596);
        return _e597;
    }
    let _e598 = (*i_12);
    if (_e598 == 1i) {
        let _e600 = (*uv_7);
        let _e601 = (*lod_7);
        let _e602 = textureSampleLevel(T_ly1_, sLin, _e600, _e601);
        return _e602;
    }
    let _e603 = (*i_12);
    if (_e603 == 2i) {
        let _e605 = (*uv_7);
        let _e606 = (*lod_7);
        let _e607 = textureSampleLevel(T_ly2_, sLin, _e605, _e606);
        return _e607;
    }
    let _e608 = (*uv_7);
    let _e609 = (*lod_7);
    let _e610 = textureSampleLevel(T_ly3_, sLin, _e608, _e609);
    return _e610;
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

    let _e657 = (*fuvDown_2)[0u];
    let _e659 = (*fuvDown_2)[1u];
    fuv_1 = vec2<f32>(_e657, (1f - _e659));
    let _e665 = unnamed_2.B_LY[0i][0u];
    nl = i32((_e665 + 0.5f));
    i_13 = 0i;
    loop {
        let _e668 = i_13;
        if (_e668 < 4i) {
            let _e670 = i_13;
            let _e671 = nl;
            if (_e670 >= _e671) {
                break;
            }
            let _e673 = i_13;
            let _e677 = unnamed_2.B_LY[(1i + _e673)];
            A = _e677;
            let _e679 = A[3u];
            let _e682 = (*stage);
            if (i32((_e679 + 0.5f)) != _e682) {
                continue;
            }
            let _e685 = A[0u];
            kind = i32((_e685 + 0.5f));
            let _e689 = A[2u];
            mode_1 = i32((_e689 + 0.5f));
            let _e693 = A[1u];
            op = _e693;
            let _e694 = i_13;
            let _e698 = unnamed_2.B_LY[(5i + _e694)];
            Bp = _e698;
            let _e699 = i_13;
            let _e703 = unnamed_2.B_LY[(9i + _e699)];
            Cp = _e703;
            let _e704 = i_13;
            let _e708 = unnamed_2.B_LY[(13i + _e704)];
            Dp_1 = _e708;
            let _e709 = (*c_14);
            Bc = clamp(_e709, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_7 = 0f;
            let _e711 = kind;
            if (_e711 == 0i) {
                let _e713 = Cp;
                sz = _e713.zw;
                let _e715 = fuv_1;
                let _e718 = (*outSize_2);
                let _e720 = Bp;
                let _e722 = (*outSize_2);
                q_4 = (((_e715 - vec2(0.5f)) * _e718) - (_e720.zw * _e722));
                let _e726 = Bp[1u];
                cs = cos(_e726);
                let _e729 = Bp[1u];
                sn = sin(_e729);
                let _e731 = cs;
                let _e733 = q_4[0u];
                let _e735 = sn;
                let _e737 = q_4[1u];
                let _e740 = sn;
                let _e743 = q_4[0u];
                let _e745 = cs;
                let _e747 = q_4[1u];
                q_4 = vec2<f32>(((_e731 * _e733) + (_e735 * _e737)), ((-(_e740) * _e743) + (_e745 * _e747)));
                let _e752 = (*outSize_2)[0u];
                let _e754 = sz[0u];
                let _e757 = (*outSize_2)[1u];
                let _e759 = sz[1u];
                let _e763 = Bp[0u];
                s0_ = (max((_e752 / _e754), (_e757 / _e759)) * _e763);
                let _e765 = q_4;
                let _e766 = s0_;
                let _e769 = Cp;
                let _e772 = sz;
                lp = (((_e765 / vec2(_e766)) * _e769.xy) + (_e772 * 0.5f));
                let _e775 = s0_;
                lod_8 = clamp(log2(max((1f / _e775), 1f)), 0f, 12f);
                let _e780 = lp;
                let _e781 = sz;
                tuv = clamp((_e780 / _e781), vec2(0f), vec2(1f));
                let _e787 = tuv[0u];
                let _e789 = tuv[1u];
                let _e792 = i_13;
                param_195 = _e792;
                param_196 = vec2<f32>(_e787, (1f - _e789));
                let _e793 = lod_8;
                param_197 = _e793;
                let _e794 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                T_1 = _e794;
                let _e796 = lp[0u];
                let _e798 = sz[0u];
                let _e800 = lp[0u];
                let _e804 = lp[1u];
                let _e806 = sz[1u];
                let _e808 = lp[1u];
                e_9 = min(min(_e796, (_e798 - _e800)), min(_e804, (_e806 - _e808)));
                let _e812 = e_9;
                let _e813 = s0_;
                cov = clamp(((_e812 * _e813) + 0.5f), 0f, 1f);
                let _e817 = T_1;
                S_2 = _e817.xyz;
                let _e820 = Dp_1[0u];
                if (_e820 > 0.5f) {
                    let _e822 = S_2;
                    S_2 = vec3(dot(_e822, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e825 = cov;
                let _e827 = T_1[3u];
                a_7 = (_e825 * _e827);
                let _e829 = mode_1;
                if (_e829 >= 15i) {
                    let _e831 = a_7;
                    let _e832 = op;
                    let _e835 = mode_1;
                    param_198 = _e835;
                    let _e836 = (*c_14);
                    param_199 = _e836;
                    let _e837 = S_2;
                    param_200 = _e837;
                    param_201 = clamp((_e831 * _e832), 0f, 1f);
                    let _e838 = Dp_1;
                    param_202 = _e838;
                    let _e839 = (*pm_1);
                    param_203 = _e839;
                    let _e840 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_198), (&param_199), (&param_200), (&param_201), (&param_202), (&param_203));
                    (*c_14) = _e840;
                    continue;
                }
            } else {
                let _e841 = kind;
                if (_e841 == 1i) {
                    let _e843 = (*fuvDown_2);
                    param_204 = _e843;
                    let _e844 = (*outSize_2);
                    param_205 = _e844;
                    let _e846 = Cp[0u];
                    param_206 = _e846;
                    let _e848 = Bp[1u];
                    param_207 = _e848;
                    let _e850 = Bp[3u];
                    param_208 = _e850;
                    let _e852 = Bp[2u];
                    param_209 = _e852;
                    let _e854 = Bp[0u];
                    param_210 = _e854;
                    let _e855 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_204), (&param_205), (&param_206), (&param_207), (&param_208), (&param_209), (&param_210));
                    L_8 = _e855;
                    let _e856 = L_8;
                    param_211 = _e856;
                    let _e857 = toSrgb22_u0028_vf3_u003b((&param_211));
                    S_2 = clamp(_e857, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e860 = S_2[0u];
                    let _e862 = S_2[1u];
                    let _e864 = S_2[2u];
                    a_7 = clamp((max(_e860, max(_e862, _e864)) * 2.5f), 0f, 1f);
                } else {
                    let _e869 = kind;
                    if (_e869 == 3i) {
                        let _e871 = i_13;
                        param_212 = _e871;
                        let _e872 = (*fuvDown_2);
                        param_213 = _e872;
                        param_214 = 0f;
                        let _e873 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                        S_2 = _e873.xyz;
                        a_7 = 1f;
                        let _e875 = mode_1;
                        if (_e875 == 0i) {
                            let _e877 = (*c_14);
                            let _e878 = S_2;
                            let _e879 = op;
                            (*c_14) = mix(_e877, _e878, vec3(clamp(_e879, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e883 = fuv_1;
                        let _e884 = (*outSize_2);
                        let _e887 = (*outSize_2)[0u];
                        let _e889 = (*outSize_2)[1u];
                        let _e893 = i_13;
                        param_215 = _e893;
                        param_216 = ((_e883 * _e884) / vec2(max(_e887, _e889)));
                        let _e894 = (*dustLod);
                        param_217 = _e894;
                        let _e895 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_215), (&param_216), (&param_217));
                        D_1 = _e895;
                        let _e897 = Bp[0u];
                        amt = _e897;
                        let _e898 = amt;
                        w1_2 = smoothstep(0f, 0.5f, _e898);
                        let _e900 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e900);
                        let _e903 = D_1[0u];
                        let _e904 = w1_2;
                        let _e907 = D_1[1u];
                        let _e908 = w2_;
                        lt = clamp(((_e903 * _e904) + (_e907 * _e908)), 0f, 1f);
                        let _e913 = D_1[2u];
                        let _e914 = w1_2;
                        let _e917 = D_1[3u];
                        let _e918 = w2_;
                        dk = clamp(((_e913 * _e914) + (_e917 * _e918)), 0f, 1f);
                        let _e922 = (*c_14);
                        let _e923 = mode_1;
                        param_218 = _e923;
                        let _e924 = Bc;
                        param_219 = _e924;
                        param_220 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e925 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_218), (&param_219), (&param_220));
                        let _e926 = lt;
                        let _e927 = amt;
                        let _e931 = op;
                        (*c_14) = mix(_e922, _e925, vec3(clamp(((_e926 * (0.3f + (0.55f * _e927))) * _e931), 0f, 1f)));
                        let _e936 = dk;
                        let _e937 = amt;
                        let _e941 = op;
                        let _e944 = (*c_14);
                        (*c_14) = (_e944 * (1f - ((_e936 * (0.3f + (0.45f * _e937))) * _e941)));
                        continue;
                    }
                }
            }
            let _e946 = (*c_14);
            let _e947 = S_2;
            let _e949 = mode_1;
            param_221 = _e949;
            let _e950 = Bc;
            param_222 = _e950;
            param_223 = clamp(_e947, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e951 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_221), (&param_222), (&param_223));
            let _e952 = a_7;
            let _e953 = op;
            (*c_14) = mix(_e946, _e951, vec3(clamp((_e952 * _e953), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e958 = i_13;
            i_13 = (_e958 + 1i);
        }
    }
    let _e960 = (*c_14);
    return _e960;
}

fn dzc_u0028_vf3_u003b(v_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_3: f32;

    let _e593 = (*v_5)[0u];
    let _e595 = (*v_5)[1u];
    let _e597 = (*v_5)[2u];
    m_3 = max(_e593, max(_e595, _e597));
    let _e600 = m_3;
    if (_e600 <= 1f) {
        let _e602 = (*v_5);
        return _e602;
    }
    let _e603 = (*v_5);
    let _e604 = m_3;
    let _e607 = m_3;
    let _e616 = unnamed_1.B_P[61i];
    return mix((_e603 / vec3(_e604)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e607 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e616)))));
}

fn dzSp_u0028_vf3_u003b(v_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_4: f32;
    var w_3: f32;
    var a_8: f32;
    var cs_1: f32;
    var sn_1: f32;
    var r_5: vec3<f32>;

    let _e600 = unnamed_1.B_P[61i];
    spec = _e600;
    let _e601 = spec;
    if (_e601 <= 0f) {
        let _e603 = (*v_6);
        return _e603;
    }
    let _e605 = (*v_6)[0u];
    let _e607 = (*v_6)[1u];
    let _e609 = (*v_6)[2u];
    m_4 = max(_e605, max(_e607, _e609));
    let _e612 = m_4;
    let _e615 = (*v_6)[0u];
    let _e617 = (*v_6)[2u];
    let _e619 = m_4;
    w_3 = (smoothstep(0.55f, 2.4f, _e612) * smoothstep(0.02f, 0.28f, ((_e615 - _e617) / max(_e619, 0.0001f))));
    let _e624 = w_3;
    if (_e624 <= 0f) {
        let _e626 = (*v_6);
        return _e626;
    }
    let _e627 = spec;
    let _e629 = w_3;
    a_8 = ((2.62f * _e627) * _e629);
    let _e631 = a_8;
    cs_1 = cos(_e631);
    let _e633 = a_8;
    sn_1 = sin(_e633);
    let _e635 = (*v_6);
    let _e636 = cs_1;
    let _e638 = (*v_6);
    let _e640 = sn_1;
    let _e643 = (*v_6);
    let _e646 = cs_1;
    r_5 = (((_e635 * _e636) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e638) * _e640)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e643)) * (1f - _e646)));
    let _e650 = r_5;
    return max(_e650, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_14: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_3: vec3<f32>;
    var param_224: vec3<f32>;
    var param_225: vec3<f32>;

    let _e596 = textureDimensions(T_dz, 0i);
    let _e601 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e596).x)), f32(bitcast<u32>(vec2<i32>(_e601).y))));
    let _e609 = (*p_5);
    let _e610 = px;
    let _e612 = (_e609 + (_e610 * vec2<f32>(1f, 1f)));
    let _e613 = (*i_14);
    let _e617 = vec3<f32>(_e612.x, _e612.y, f32(_e613));
    let _e623 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e617.x, _e617.y), i32(_e617.z), 0f);
    let _e625 = (*p_5);
    let _e626 = px;
    let _e628 = (_e625 + (_e626 * vec2<f32>(-1f, 1f)));
    let _e629 = (*i_14);
    let _e633 = vec3<f32>(_e628.x, _e628.y, f32(_e629));
    let _e639 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e633.x, _e633.y), i32(_e633.z), 0f);
    let _e642 = (*p_5);
    let _e643 = px;
    let _e645 = (_e642 + (_e643 * vec2<f32>(1f, -1f)));
    let _e646 = (*i_14);
    let _e650 = vec3<f32>(_e645.x, _e645.y, f32(_e646));
    let _e656 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e650.x, _e650.y), i32(_e650.z), 0f);
    let _e659 = (*p_5);
    let _e660 = px;
    let _e662 = (_e659 + (_e660 * vec2<f32>(-1f, -1f)));
    let _e663 = (*i_14);
    let _e667 = vec3<f32>(_e662.x, _e662.y, f32(_e663));
    let _e673 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e667.x, _e667.y), i32(_e667.z), 0f);
    s_3 = (((_e623.xyz + _e639.xyz) + _e656.xyz) + _e673.xyz);
    let _e676 = s_3;
    param_224 = (_e676 * 0.25f);
    let _e678 = dzSp_u0028_vf3_u003b((&param_224));
    param_225 = _e678;
    let _e679 = dzc_u0028_vf3_u003b((&param_225));
    return _e679;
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

    let _e637 = (*cIn);
    c_15 = _e637;
    let _e640 = unnamed_1.B_P[50i];
    let _e641 = (_e640 > 0f);
    phi_3597_ = _e641;
    if !(_e641) {
        let _e645 = unnamed_1.B_P[60i];
        phi_3597_ = (_e645 > 0f);
    }
    let _e648 = phi_3597_;
    phi_3605_ = _e648;
    if !(_e648) {
        let _e652 = unnamed_1.B_P[63i];
        phi_3605_ = (_e652 > 0f);
    }
    let _e655 = phi_3605_;
    phi_3613_ = _e655;
    if !(_e655) {
        let _e659 = unnamed_1.B_P[67i];
        phi_3613_ = (_e659 > 0f);
    }
    let _e662 = phi_3613_;
    if !(_e662) {
        let _e664 = c_15;
        return _e664;
    }
    let _e667 = unnamed_1.B_P[50i];
    if (_e667 > 0f) {
        let _e671 = unnamed_1.B_P[51i];
        if (_e671 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e675 = unnamed_1.B_P[51i];
            local_4 = floor((_e675 + 0.5f));
        }
        let _e678 = local_4;
        md = _e678;
        let _e680 = (*fuv_2)[0u];
        let _e682 = (*fuv_2)[1u];
        pp = ((vec2<f32>(_e680, (1f - _e682)) - vec2(0.5f)) * 2f);
        let _e688 = c_15;
        lc0_ = dot(_e688, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_5 = 1f;
        let _e690 = md;
        if (_e690 == 3f) {
            let _e694 = unnamed_1.B_P[52i];
            ta = (_e694 * 0.017453292f);
            let _e696 = pp;
            let _e697 = ta;
            let _e700 = ta;
            let _e706 = unnamed_1.B_P[56i];
            dist_2 = abs((dot(_e696, vec2<f32>(-(sin(_e697)), cos(_e700))) - _e706));
            let _e711 = unnamed_1.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e711);
            let _e713 = hw_1;
            let _e714 = hw_1;
            let _e716 = dist_2;
            m_5 = smoothstep(_e713, (_e714 + 0.5f), _e716);
        } else {
            let _e720 = unnamed_1.B_P[54i];
            if (_e720 > 0f) {
                let _e724 = unnamed_1.B_P[55i];
                fr = mix(0.1f, 0.8f, _e724);
                let _e726 = fr;
                let _e727 = fr;
                let _e729 = pp;
                let _e735 = unnamed_1.B_P[54i];
                m_5 = mix(1f, smoothstep(_e726, (_e727 + 0.5f), (length(_e729) * 0.7071f)), _e735);
            }
        }
        let _e739 = unnamed_1.B_P[57i];
        if (_e739 > 0f) {
            let _e741 = lc0_;
            let _e745 = unnamed_1.B_P[57i];
            let _e747 = m_5;
            m_5 = (_e747 * mix(1f, smoothstep(0.15f, 0.75f, _e741), _e745));
        } else {
            let _e751 = unnamed_1.B_P[57i];
            if (_e751 < 0f) {
                let _e753 = lc0_;
                let _e758 = unnamed_1.B_P[57i];
                let _e761 = m_5;
                m_5 = (_e761 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e753)), -(_e758)));
            }
        }
        let _e763 = m_5;
        t_1 = (clamp(_e763, 0f, 1f) * 3f);
        let _e766 = t_1;
        if (_e766 <= 1f) {
            let _e768 = c_15;
            let _e769 = (*uv_8);
            param_226 = _e769;
            param_227 = 0u;
            let _e770 = dzL_u0028_vf2_u003b_u1_u003b((&param_226), (&param_227));
            let _e771 = t_1;
            bl = mix(_e768, _e770, vec3(_e771));
        } else {
            let _e774 = t_1;
            if (_e774 <= 2f) {
                let _e776 = (*uv_8);
                param_228 = _e776;
                param_229 = 0u;
                let _e777 = dzL_u0028_vf2_u003b_u1_u003b((&param_228), (&param_229));
                let _e778 = (*uv_8);
                param_230 = _e778;
                param_231 = 1u;
                let _e779 = dzL_u0028_vf2_u003b_u1_u003b((&param_230), (&param_231));
                let _e780 = t_1;
                bl = mix(_e777, _e779, vec3((_e780 - 1f)));
            } else {
                let _e784 = (*uv_8);
                param_232 = _e784;
                param_233 = 1u;
                let _e785 = dzL_u0028_vf2_u003b_u1_u003b((&param_232), (&param_233));
                let _e786 = (*uv_8);
                param_234 = _e786;
                param_235 = 2u;
                let _e787 = dzL_u0028_vf2_u003b_u1_u003b((&param_234), (&param_235));
                let _e788 = t_1;
                bl = mix(_e785, _e787, vec3((_e788 - 2f)));
            }
        }
        let _e792 = t_1;
        tw = min(_e792, 1f);
        let _e794 = md;
        if (_e794 == 2f) {
            let _e796 = bl;
            let _e797 = c_15;
            let _e800 = bl;
            let _e808 = tw;
            bl = mix(_e796, (vec3(1f) - ((vec3(1f) - _e797) * (vec3(1f) - clamp((_e800 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e808)));
        }
        let _e814 = unnamed_1.B_P[53i];
        if (_e814 > 0f) {
            let _e816 = bl;
            let _e819 = unnamed_1.B_P[53i];
            let _e822 = bl;
            let _e826 = tw;
            let _e828 = bl;
            bl = (_e828 + ((((_e816 * _e819) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e822, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e826));
        }
        let _e832 = unnamed_1.B_P[58i];
        if (_e832 > 0f) {
            let _e836 = unnamed_1.B_P[59i];
            param_236 = (_e836 / 360f);
            let _e838 = hue2rgb_u0028_f1_u003b((&param_236));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e838, vec3(0.6f));
            let _e841 = tc;
            let _e843 = tc;
            tc = (_e843 / vec3(dot(_e841, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e846 = bl;
            let _e847 = bl;
            let _e849 = tc;
            let _e853 = unnamed_1.B_P[58i];
            let _e855 = tw;
            bl = mix(_e846, (_e849 * dot(_e847, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e853 * 0.85f) * _e855)));
        }
        let _e859 = bl;
        c_15 = _e859;
    }
    let _e862 = unnamed_1.B_P[60i];
    if (_e862 > 0f) {
        let _e864 = (*uv_8);
        param_237 = _e864;
        param_238 = 5u;
        let _e865 = dzL_u0028_vf2_u003b_u1_u003b((&param_237), (&param_238));
        bw = _e865;
        let _e866 = bw;
        lw = dot(_e866, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e868 = bw;
        let _e869 = lw;
        let _e874 = unnamed_1.B_P[60i];
        let _e877 = bw;
        let _e878 = bw;
        let _e882 = unnamed_1.B_P[60i];
        let _e886 = c_15;
        c_15 = (_e886 + ((((_e868 - vec3(_e869)) * _e874) * 1.1f) + (((_e877 * _e878) * _e882) * 0.1f)));
    }
    let _e890 = unnamed_1.B_P[63i];
    if (_e890 > 0f) {
        let _e894 = unnamed_1.B_P[65i];
        if (_e894 < 0.5f) {
            local_5 = 1f;
        } else {
            let _e898 = unnamed_1.B_P[65i];
            local_5 = floor((_e898 + 0.5f));
        }
        let _e901 = local_5;
        gm_1 = _e901;
        let _e902 = (*uv_8);
        param_239 = _e902;
        param_240 = 3u;
        let _e903 = dzL_u0028_vf2_u003b_u1_u003b((&param_239), (&param_240));
        gb = _e903;
        let _e904 = gb;
        gl2_ = dot(_e904, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e908 = unnamed_1.B_P[63i];
        g = _e908;
        let _e909 = gm_1;
        if (_e909 == 2f) {
            let _e911 = c_15;
            let _e912 = c_15;
            let _e915 = gb;
            let _e923 = g;
            c_15 = mix(_e911, (vec3(1f) - ((vec3(1f) - _e912) * (vec3(1f) - clamp((_e915 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e923 * 0.85f)));
            let _e927 = c_15;
            let _e928 = gb;
            let _e929 = g;
            c_15 = mix(_e927, _e928, vec3((_e929 * 0.22f)));
            let _e933 = c_15;
            let _e937 = g;
            let _e939 = c_15;
            c_15 = (_e939 + (((vec3(1f) - _e933) * 0.05f) * _e937));
        } else {
            let _e941 = gb;
            let _e942 = gl2_;
            gc = (_e941 * smoothstep(0.2f, 0.85f, _e942));
            let _e945 = gm_1;
            if (_e945 == 3f) {
                let _e949 = unnamed_1.B_P[66i];
                param_241 = (_e949 / 360f);
                let _e951 = hue2rgb_u0028_f1_u003b((&param_241));
                tc_1 = _e951;
                let _e952 = gc;
                let _e953 = tc_1;
                let _e954 = gl2_;
                gc = mix(_e952, ((_e953 * smoothstep(0.12f, 0.8f, _e954)) * 1.1f), vec3(0.8f));
            }
            let _e960 = c_15;
            let _e963 = gc;
            let _e964 = g;
            c_15 = (vec3(1f) - ((vec3(1f) - _e960) * (vec3(1f) - clamp((_e963 * _e964), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e972 = c_15;
            let _e973 = gb;
            let _e974 = g;
            c_15 = mix(_e972, _e973, vec3((_e974 * 0.15f)));
        }
    }
    let _e980 = unnamed_1.B_P[67i];
    if (_e980 > 0f) {
        let _e982 = (*uv_8);
        param_242 = _e982;
        param_243 = 4u;
        let _e983 = dzL_u0028_vf2_u003b_u1_u003b((&param_242), (&param_243));
        hb = _e983;
        let _e986 = unnamed_1.B_P[69i];
        param_244 = (_e986 / 360f);
        let _e988 = hue2rgb_u0028_f1_u003b((&param_244));
        let _e989 = hb;
        let _e998 = unnamed_1.B_P[67i];
        let _e1001 = c_15;
        c_15 = (_e1001 + (((_e988 * (1f - exp((-(dot(_e989, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e998) * 0.95f));
    }
    let _e1004 = c_15[0u];
    let _e1006 = c_15[1u];
    let _e1008 = c_15[2u];
    mxc = max(_e1004, max(_e1006, _e1008));
    let _e1011 = mxc;
    if (_e1011 > 1.3f) {
        let _e1013 = mxc;
        let _e1015 = c_15;
        c_15 = (_e1015 * (1.3f / _e1013));
    }
    let _e1017 = c_15;
    return max(_e1017, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_16: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_9: vec3<f32>;
    var l_7: vec3<f32>;
    var s_4: vec3<f32>;

    let _e596 = unnamed.FULL[2u];
    if (_e596 == 0u) {
        let _e598 = (*c_16);
        return _e598;
    }
    let _e599 = (*c_16);
    a_9 = abs(_e599.xyz);
    let _e602 = (*c_16);
    let _e605 = a_9;
    let _e611 = a_9;
    let _e614 = a_9;
    l_7 = (sign(_e602.xyz) * select(pow(((_e605 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e611 / vec3(12.92f)), (_e614 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e618 = l_7;
    let _e620 = l_7;
    let _e622 = l_7;
    s_4 = vec3<f32>(dot(_e618, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e620, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e622, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e625 = s_4;
    a_9 = abs(_e625);
    let _e627 = s_4;
    let _e629 = a_9;
    let _e634 = a_9;
    let _e636 = a_9;
    let _e639 = (sign(_e627) * select(((pow(_e629, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e634 * 12.92f), (_e636 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e641 = (*c_16)[3u];
    return vec4<f32>(_e639.x, _e639.y, _e639.z, _e641);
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

    let _e606 = unnamed_1.B_P[62i];
    if (_e606 <= 0f) {
        let _e608 = (*base);
        return _e608;
    }
    let _e609 = (*fuv_3);
    dv = (_e609 - vec2(0.5f));
    let _e612 = dv;
    dl_1 = length(_e612);
    let _e614 = dv;
    let _e615 = dl_1;
    let _e621 = unnamed_1.B_P[62i];
    sh = (((_e614 * (0.35f + (1.5f * _e615))) * _e621) * 0.03f);
    let _e624 = sh;
    let _e625 = (*outSize_3);
    dp = (_e624 * _e625);
    let _e628 = (*mv)[0u];
    let _e630 = dp[0u];
    let _e633 = (*mv)[1u];
    let _e635 = dp[1u];
    let _e639 = (*mv)[2u];
    let _e641 = dp[0u];
    let _e644 = (*mv)[3u];
    let _e646 = dp[1u];
    let _e650 = (*size_2);
    du = (vec2<f32>(((_e628 * _e630) + (_e633 * _e635)), ((_e639 * _e641) + (_e644 * _e646))) / _e650);
    let _e652 = (*base);
    ab = _e652;
    let _e653 = (*uv_9);
    let _e654 = du;
    let _e656 = textureSampleLevel(T_src, sLin, (_e653 + _e654), 0f);
    param_245 = _e656;
    let _e657 = srcFix_u0028_vf4_u003b((&param_245));
    ab[0u] = clamp(_e657.x, 0f, 1f);
    let _e661 = (*uv_9);
    let _e662 = du;
    let _e664 = textureSampleLevel(T_src, sLin, (_e661 - _e662), 0f);
    param_246 = _e664;
    let _e665 = srcFix_u0028_vf4_u003b((&param_246));
    ab[2u] = clamp(_e665.z, 0f, 1f);
    let _e669 = ab;
    return _e669;
}

fn srgb2p3_u0028_vf3_u003b(c_17: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_8: vec3<f32>;
    var param_247: vec3<f32>;
    var p_6: vec3<f32>;
    var param_248: f32;
    var param_249: f32;
    var param_250: f32;

    let _e597 = (*c_17);
    param_247 = _e597;
    let _e598 = s2lx_u0028_vf3_u003b((&param_247));
    l_8 = _e598;
    let _e599 = l_8;
    let _e601 = l_8;
    let _e603 = l_8;
    p_6 = vec3<f32>(dot(_e599, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e601, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e603, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e607 = p_6[0u];
    param_248 = clamp(_e607, 0f, 1f);
    let _e609 = l2s1_u0028_f1_u003b((&param_248));
    let _e611 = p_6[1u];
    param_249 = clamp(_e611, 0f, 1f);
    let _e613 = l2s1_u0028_f1_u003b((&param_249));
    let _e615 = p_6[2u];
    param_250 = clamp(_e615, 0f, 1f);
    let _e617 = l2s1_u0028_f1_u003b((&param_250));
    return vec3<f32>(_e609, _e613, _e617);
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_10: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e594 = (*x_10);
    let _e595 = (*e0_);
    let _e597 = (*e1_1);
    let _e598 = (*e0_);
    t_2 = clamp(((_e594 - _e595) / (_e597 - _e598)), 0f, 1f);
    let _e602 = t_2;
    let _e603 = t_2;
    let _e605 = t_2;
    return ((_e602 * _e603) * (3f - (2f * _e605)));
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

    let _e605 = (*cv)[0u];
    let _e608 = (*dO)[0u];
    let _e612 = (*cv)[1u];
    let _e615 = (*dO)[1u];
    de = min(((0.5f * _e605) - abs(_e608)), ((0.5f * _e612) - abs(_e615)));
    let _e619 = (*zoom);
    let _e621 = (*zoom);
    param_251 = (0.7f / _e619);
    param_252 = (1.5f / _e621);
    let _e623 = de;
    param_253 = _e623;
    let _e624 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_251), (&param_252), (&param_253));
    ln = (1f - _e624);
    let _e626 = (*fr_1);
    param_254 = 0.18f;
    param_255 = 0.38f;
    param_256 = dot(_e626.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e629 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_254), (&param_255), (&param_256));
    dk_1 = (1f - _e629);
    let _e631 = (*fr_1);
    let _e633 = ln;
    let _e634 = dk_1;
    c_18 = mix(_e631.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e633 * _e634) * 0.9f)));
    let _e639 = c_18;
    let _e641 = (*fr_1)[3u];
    return vec4<f32>(_e639.x, _e639.y, _e639.z, _e641);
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

    let _e604 = (*h_4);
    texel = (_e604 / 36f);
    let _e606 = texel;
    if !((_e606 > 0f)) {
        return 0f;
    }
    let _e610 = (*q_5)[0u];
    let _e611 = texel;
    tx = (_e610 / _e611);
    let _e614 = (*q_5)[1u];
    let _e615 = texel;
    ty_1 = (_e614 / _e615);
    let _e617 = (*row);
    if (_e617 == 0i) {
        let _e620 = (*tw4_)[0u];
        local_6 = _e620;
    } else {
        let _e621 = (*row);
        if (_e621 == 1i) {
            let _e624 = (*tw4_)[1u];
            local_7 = _e624;
        } else {
            let _e625 = (*row);
            if (_e625 == 2i) {
                let _e628 = (*tw4_)[2u];
                local_8 = _e628;
            } else {
                let _e630 = (*tw4_)[3u];
                local_8 = _e630;
            }
            let _e631 = local_8;
            local_7 = _e631;
        }
        let _e632 = local_7;
        local_6 = _e632;
    }
    let _e633 = local_6;
    tw_1 = _e633;
    let _e634 = tx;
    let _e636 = tx;
    let _e637 = tw_1;
    let _e640 = ty_1;
    let _e643 = ty_1;
    if ((((_e634 < 0f) || (_e636 > _e637)) || (_e640 < -14f)) || (_e643 > 48f)) {
        return 0f;
    }
    let _e646 = texel;
    let _e647 = (*zoom_1);
    lod_9 = max(log2((1f / max((_e646 * _e647), 0.000001f))), 0f);
    let _e653 = tx;
    let _e655 = (*row);
    let _e659 = ty_1;
    tuv_1 = vec2<f32>((_e653 / 4096f), ((((f32(_e655) * 64f) + 50f) - _e659) / 256f));
    let _e663 = tuv_1;
    let _e664 = lod_9;
    let _e665 = textureSampleLevel(T_frTex, frTxtSmp, _e663, _e664);
    return _e665.x;
}

fn fr_hash12_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e593 = (*p_7)[0u];
    let _e595 = (*p_7)[1u];
    let _e597 = (*p_7)[0u];
    p3_1 = fract((vec3<f32>(_e593, _e595, _e597) * 0.1031f));
    let _e601 = p3_1;
    let _e602 = p3_1;
    let _e607 = p3_1;
    p3_1 = (_e607 + vec3(dot(_e601, (_e602.yzx + vec3(33.33f)))));
    let _e611 = p3_1[0u];
    let _e613 = p3_1[1u];
    let _e616 = p3_1[2u];
    return fract(((_e611 + _e613) * _e616));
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

    let _e599 = (*p_8);
    i_15 = floor(_e599);
    let _e601 = (*p_8);
    f_5 = fract(_e601);
    let _e603 = f_5;
    let _e604 = f_5;
    let _e606 = f_5;
    f_5 = ((_e603 * _e604) * (vec2(3f) - (_e606 * 2f)));
    let _e611 = i_15;
    param_257 = _e611;
    let _e612 = fr_hash12_u0028_vf2_u003b((&param_257));
    let _e613 = i_15;
    param_258 = (_e613 + vec2<f32>(1f, 0f));
    let _e615 = fr_hash12_u0028_vf2_u003b((&param_258));
    let _e617 = f_5[0u];
    a_10 = mix(_e612, _e615, _e617);
    let _e619 = i_15;
    param_259 = (_e619 + vec2<f32>(0f, 1f));
    let _e621 = fr_hash12_u0028_vf2_u003b((&param_259));
    let _e622 = i_15;
    param_260 = (_e622 + vec2<f32>(1f, 1f));
    let _e624 = fr_hash12_u0028_vf2_u003b((&param_260));
    let _e626 = f_5[0u];
    b_5 = mix(_e621, _e624, _e626);
    let _e628 = a_10;
    let _e629 = b_5;
    let _e631 = f_5[1u];
    return mix(_e628, _e629, _e631);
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
        let _e595 = k_8;
        if (_e595 < 5i) {
            let _e597 = a_11;
            let _e598 = (*p_9);
            param_261 = _e598;
            let _e599 = frN_u0028_vf2_u003b((&param_261));
            let _e601 = s_5;
            s_5 = (_e601 + (_e597 * _e599));
            let _e603 = (*p_9);
            (*p_9) = ((_e603 * 2.03f) + vec2(17.3f));
            let _e607 = a_11;
            a_11 = (_e607 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e609 = k_8;
            k_8 = (_e609 + 1i);
        }
    }
    let _e611 = s_5;
    return (_e611 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_12: ptr<function, f32>, c_19: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e595 = (*A_1);
    let _e596 = (*a_12);
    let _e598 = (*A_1);
    let _e599 = (*a_12);
    n_1 = ((_e595 + _e596) - (_e598 * _e599));
    let _e602 = (*C);
    let _e603 = (*A_1);
    let _e605 = (*a_12);
    let _e608 = (*c_19);
    let _e609 = (*a_12);
    let _e612 = n_1;
    (*C) = ((((_e602 * _e603) * (1f - _e605)) + (_e608 * _e609)) / vec3(max(_e612, 0.0001f)));
    let _e616 = n_1;
    (*A_1) = _e616;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_9: ptr<function, f32>) -> f32 {
    var param_262: vec2<f32>;

    let _e593 = (*seed_2);
    let _e595 = (*k_9);
    let _e598 = (*k_9);
    param_262 = vec2<f32>(((_e593 * 0.731f) + (_e595 * 7.13f)), (_e598 + 1.7f));
    let _e601 = fr_hash12_u0028_vf2_u003b((&param_262));
    return _e601;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_10: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_6: ptr<function, f32>) -> f32 {
    var q_6: vec2<f32>;

    let _e594 = (*p_10);
    let _e596 = (*hp);
    let _e598 = (*r_6);
    q_6 = ((abs(_e594) - _e596) + vec2(_e598));
    let _e601 = q_6;
    let _e605 = q_6[0u];
    let _e607 = q_6[1u];
    let _e611 = (*r_6);
    return ((length(max(_e601, vec2<f32>(0f, 0f))) + min(max(_e605, _e607), 0f)) - _e611);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_11: vec3<f32>;

    let _e592 = (*h_5);
    p_11 = (abs(((fract((vec3(_e592) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e602 = p_11;
    return clamp(_e602, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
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

    let _e985 = (*zoom_2);
    aa = (0.8f / _e985);
    let _e987 = (*dO_1);
    let _e988 = (*cen_1);
    p_12 = (_e987 - _e988);
    let _e992 = unnamed_1.B_P[89i];
    seed_3 = (_e992 * 13.17f);
    let _e996 = unnamed_1.B_P[85i];
    lum = _e996;
    let _e997 = lum;
    let _e1004 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e997) - 1f))) * _e1004);
    let _e1006 = lum;
    let _e1008 = chroma;
    let _e1011 = unnamed_1.B_P[83i];
    param_263 = (_e1011 / 360f);
    let _e1013 = fr_hue2rgb_u0028_f1_u003b((&param_263));
    col_1 = clamp((vec3(_e1006) + ((_e1013 - vec3(0.5f)) * _e1008)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1020 = (*hp_1)[0u];
    let _e1022 = (*hp_1)[1u];
    mh = min(_e1020, _e1022);
    let _e1026 = unnamed_1.B_P[86i];
    let _e1028 = mh;
    rr = ((_e1026 * 0.35f) * _e1028);
    let _e1032 = unnamed_1.B_P[88i];
    rough = _e1032;
    let _e1033 = p_12;
    param_264 = _e1033;
    let _e1034 = (*hp_1);
    param_265 = _e1034;
    let _e1035 = rr;
    param_266 = _e1035;
    let _e1036 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_264), (&param_265), (&param_266));
    sd = _e1036;
    let _e1037 = aa;
    param_267 = -(_e1037);
    let _e1039 = aa;
    param_268 = _e1039;
    let _e1040 = sd;
    param_269 = _e1040;
    let _e1041 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_267), (&param_268), (&param_269));
    cov_1 = (1f - _e1041);
    let _e1043 = col_1;
    fc = _e1043;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e1044 = p_12;
    let _e1045 = (*T_2);
    param_270 = (_e1044 + vec2<f32>(0f, (_e1045 * 0.1f)));
    let _e1049 = (*hp_1);
    param_271 = _e1049;
    let _e1050 = rr;
    param_272 = _e1050;
    let _e1051 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
    sdS = _e1051;
    let _e1054 = unnamed_1.B_P[87i];
    let _e1056 = sdS;
    let _e1059 = (*T_2);
    shadow = ((_e1054 * 0.6f) * exp((-(max(_e1056, 0f)) / max((_e1059 * 0.28f), 1f))));
    let _e1065 = (*st_1);
    if (_e1065 == 1i) {
        let _e1067 = shadow;
        let _e1069 = fc;
        fc = (_e1069 * (1f - _e1067));
    } else {
        let _e1071 = (*st_1);
        if (_e1071 == 2i) {
            let _e1073 = (*T_2);
            tt_3 = (_e1073 * 0.85f);
            let _e1075 = sd;
            let _e1078 = tt_3;
            let _e1085 = fc;
            fc = (_e1085 * (1f - (0.22f * exp((-(max(_e1075, 0f)) / max((_e1078 * 0.018f), 1f))))));
            let _e1087 = shadow;
            let _e1089 = fc;
            fc = (_e1089 * (1f - _e1087));
        } else {
            let _e1091 = (*st_1);
            if (_e1091 == 3i) {
                let _e1093 = (*T_2);
                tt_4 = (_e1093 * 1.7f);
                let _e1095 = p_12;
                let _e1097 = (*hp_1);
                qq = (abs(_e1095) - _e1097);
                let _e1100 = qq[0u];
                let _e1102 = qq[1u];
                if (_e1100 > _e1102) {
                    let _e1105 = p_12[0u];
                    local_9 = vec2<f32>(sign(_e1105), 0f);
                } else {
                    let _e1109 = p_12[1u];
                    local_9 = vec2<f32>(0f, sign(_e1109));
                }
                let _e1112 = local_9;
                nrm = _e1112;
                let _e1113 = nrm;
                shade = dot(_e1113, vec2<f32>(-0.7071f, 0.7071f));
                let _e1115 = tt_4;
                bw_1 = (_e1115 * 0.085f);
                let _e1117 = bw_1;
                let _e1118 = aa;
                let _e1120 = bw_1;
                let _e1121 = aa;
                param_273 = (_e1117 - _e1118);
                param_274 = (_e1120 + _e1121);
                let _e1123 = sd;
                param_275 = _e1123;
                let _e1124 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                let _e1126 = sd;
                ring = ((1f - _e1124) * step(0f, _e1126));
                let _e1129 = fc;
                let _e1130 = shade;
                let _e1134 = shade;
                lit = clamp(((_e1129 * (1f + (0.16f * _e1130))) + vec3((0.04f * _e1134))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1139 = fc;
                let _e1140 = lit;
                let _e1141 = ring;
                fc = mix(_e1139, _e1140, vec3(_e1141));
                let _e1144 = sd;
                let _e1147 = tt_4;
                let _e1154 = fc;
                fc = (_e1154 * (1f - (0.28f * exp((-(max(_e1144, 0f)) / max((_e1147 * 0.01f), 0.9f))))));
                let _e1156 = shadow;
                let _e1159 = fc;
                fc = (_e1159 * (1f - (_e1156 * 0.8f)));
            } else {
                let _e1161 = (*st_1);
                if (_e1161 == 4i) {
                    let _e1163 = mh;
                    let _e1167 = unnamed_1.B_P[86i];
                    let _e1169 = mh;
                    r4_ = ((0.018f * _e1163) + ((_e1167 * 0.3f) * _e1169));
                    let _e1172 = p_12;
                    param_276 = _e1172;
                    let _e1173 = (*hp_1);
                    param_277 = _e1173;
                    let _e1174 = r4_;
                    param_278 = _e1174;
                    let _e1175 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_276), (&param_277), (&param_278));
                    sd = _e1175;
                    let _e1176 = aa;
                    param_279 = -(_e1176);
                    let _e1178 = aa;
                    param_280 = _e1178;
                    let _e1179 = sd;
                    param_281 = _e1179;
                    let _e1180 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_279), (&param_280), (&param_281));
                    cov_1 = (1f - _e1180);
                    let _e1182 = p_12;
                    let _e1183 = (*T_2);
                    param_282 = (_e1182 + vec2<f32>(0f, (_e1183 * 0.1f)));
                    let _e1187 = (*hp_1);
                    param_283 = _e1187;
                    let _e1188 = r4_;
                    param_284 = _e1188;
                    let _e1189 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                    sdS = _e1189;
                    let _e1190 = sd;
                    let _e1193 = (*T_2);
                    let _e1200 = fc;
                    fc = (_e1200 * (1f - (0.2f * exp((-(max(_e1190, 0f)) / max((_e1193 * 0.02f), 1f))))));
                    let _e1204 = unnamed_1.B_P[87i];
                    let _e1206 = sdS;
                    let _e1209 = (*T_2);
                    let _e1216 = fc;
                    fc = (_e1216 * (1f - ((_e1204 * 0.6f) * exp((-(max(_e1206, 0f)) / max((_e1209 * 0.28f), 1f))))));
                } else {
                    let _e1218 = (*st_1);
                    if (_e1218 == 5i) {
                        let _e1220 = rr;
                        let _e1222 = p_12;
                        param_285 = _e1222;
                        let _e1223 = (*hp_1);
                        param_286 = _e1223;
                        param_287 = (_e1220 * 0.5f);
                        let _e1224 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                        sd = _e1224;
                        let _e1225 = aa;
                        param_288 = -(_e1225);
                        let _e1227 = aa;
                        param_289 = _e1227;
                        let _e1228 = sd;
                        param_290 = _e1228;
                        let _e1229 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_288), (&param_289), (&param_290));
                        cov_1 = (1f - _e1229);
                        let _e1231 = p_12;
                        let _e1232 = (*T_2);
                        let _e1234 = (*T_2);
                        param_291 = (_e1231 + vec2<f32>((_e1232 * 0.04f), (_e1234 * 0.1f)));
                        let _e1238 = (*hp_1);
                        param_292 = _e1238;
                        param_293 = 0f;
                        let _e1239 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_291), (&param_292), (&param_293));
                        sdW = _e1239;
                        let _e1242 = unnamed_1.B_P[87i];
                        let _e1245 = sdW;
                        let _e1248 = (*T_2);
                        sh2_ = ((max(_e1242, 0.35f) * 0.6f) * exp((-(max(_e1245, 0f)) / max((_e1248 * 0.3f), 1f))));
                        let _e1254 = col_1;
                        let _e1255 = sh2_;
                        fc = (_e1254 * (1f - _e1255));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_16 = 0i;
                        loop {
                            let _e1258 = i_16;
                            if (_e1258 < 2i) {
                                let _e1260 = i_16;
                                sx = select(1f, -1f, (_e1260 == 0i));
                                let _e1263 = i_16;
                                a_13 = select(-0.7854f, 0.7854f, (_e1263 == 0i));
                                let _e1266 = p_12;
                                let _e1267 = (*hp_1);
                                let _e1268 = sx;
                                let _e1272 = sx;
                                let _e1274 = (*T_2);
                                let _e1277 = (*T_2);
                                v_7 = ((_e1266 - (_e1267 * vec2<f32>(_e1268, 1f))) - vec2<f32>(((-(_e1272) * _e1274) * 0.1f), (-(_e1277) * 0.1f)));
                                let _e1282 = a_13;
                                let _e1285 = v_7[0u];
                                let _e1287 = a_13;
                                let _e1290 = v_7[1u];
                                let _e1293 = a_13;
                                let _e1297 = v_7[0u];
                                let _e1299 = a_13;
                                let _e1302 = v_7[1u];
                                q_7 = vec2<f32>(((cos(_e1282) * _e1285) + (sin(_e1287) * _e1290)), ((-(sin(_e1293)) * _e1297) + (cos(_e1299) * _e1302)));
                                let _e1306 = (*T_2);
                                tw_2 = (_e1306 * 1.9f);
                                let _e1308 = (*T_2);
                                th = (_e1308 * 0.68f);
                                let _e1311 = q_7[1u];
                                let _e1312 = th;
                                zig = (abs((fract((_e1311 / (_e1312 * 0.16f))) - 0.5f)) * 2f);
                                let _e1319 = tw_2;
                                let _e1321 = zig;
                                let _e1322 = th;
                                ex = ((_e1319 * 0.5f) - ((_e1321 * _e1322) * 0.1f));
                                let _e1326 = aa;
                                let _e1329 = q_7[0u];
                                let _e1331 = ex;
                                let _e1334 = q_7[1u];
                                let _e1336 = th;
                                param_294 = -(_e1326);
                                let _e1340 = aa;
                                param_295 = _e1340;
                                param_296 = max((abs(_e1329) - _e1331), (abs(_e1334) - (_e1336 * 0.5f)));
                                let _e1341 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_294), (&param_295), (&param_296));
                                inT = (1f - _e1341);
                                let _e1343 = seed_3;
                                param_297 = _e1343;
                                param_298 = 1f;
                                let _e1344 = frHv_u0028_f1_u003b_f1_u003b((&param_297), (&param_298));
                                let _e1345 = i_16;
                                hh = fract((_e1344 + (f32(_e1345) * 0.37f)));
                                let _e1350 = hh;
                                param_299 = _e1350;
                                let _e1351 = fr_hue2rgb_u0028_f1_u003b((&param_299));
                                tc_2 = mix(_e1351, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1354 = q_7[0u];
                                let _e1355 = (*T_2);
                                let _e1359 = q_7[1u];
                                let _e1360 = (*T_2);
                                let _e1364 = seed_3;
                                param_300 = (vec2<f32>((_e1354 / (_e1355 * 0.03f)), (_e1359 / (_e1360 * 0.6f))) + vec2(_e1364));
                                let _e1367 = frN_u0028_vf2_u003b((&param_300));
                                let _e1370 = tc_2;
                                tc_2 = (_e1370 * (0.94f + (0.06f * _e1367)));
                                let _e1372 = th;
                                let _e1375 = q_7[1u];
                                param_301 = 0f;
                                param_302 = (_e1372 * 0.5f);
                                param_303 = abs(_e1375);
                                let _e1377 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_301), (&param_302), (&param_303));
                                let _e1380 = tc_2;
                                tc_2 = (_e1380 + vec3((0.05f * (1f - _e1377))));
                                let _e1383 = inT;
                                let _e1385 = tA;
                                param_304 = _e1385;
                                let _e1386 = tC;
                                param_305 = _e1386;
                                param_306 = (_e1383 * 0.8f);
                                let _e1387 = tc_2;
                                param_307 = _e1387;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_304), (&param_305), (&param_306), (&param_307));
                                let _e1388 = param_304;
                                tA = _e1388;
                                let _e1389 = param_305;
                                tC = _e1389;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1390 = i_16;
                                i_16 = (_e1390 + 1i);
                            }
                        }
                        let _e1392 = fc;
                        let _e1393 = tC;
                        let _e1394 = tA;
                        fc = mix(_e1392, _e1393, vec3(_e1394));
                        let _e1397 = tA;
                        innerA = _e1397;
                        let _e1398 = tC;
                        innerC = _e1398;
                    } else {
                        let _e1399 = (*st_1);
                        if (_e1399 == 6i) {
                            let _e1401 = seed_3;
                            param_308 = _e1401;
                            param_309 = 1f;
                            let _e1402 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                            v0_ = _e1402;
                            let _e1403 = seed_3;
                            param_310 = _e1403;
                            param_311 = 2f;
                            let _e1404 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                            v1_ = _e1404;
                            let _e1405 = seed_3;
                            param_312 = _e1405;
                            param_313 = 3f;
                            let _e1406 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                            v2_ = _e1406;
                            let _e1407 = seed_3;
                            param_314 = _e1407;
                            param_315 = 4f;
                            let _e1408 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                            v3_ = _e1408;
                            let _e1409 = seed_3;
                            param_316 = _e1409;
                            param_317 = 5f;
                            let _e1410 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                            v4_ = _e1410;
                            let _e1411 = (*T_2);
                            let _e1412 = v0_;
                            let _e1417 = unnamed_1.B_P[81i];
                            bk = ((_e1411 * mix(0.45f, 0.95f, _e1412)) * ((0.7f + ((0.6f * _e1417) * 0f)) + 0f));
                            let _e1423 = v3_;
                            let _e1426 = mh;
                            let _e1430 = unnamed_1.B_P[86i];
                            let _e1432 = mh;
                            rP = (((0.004f + (0.03f * _e1423)) * _e1426) + ((_e1430 * 0.3f) * _e1432));
                            let _e1435 = p_12;
                            let _e1436 = (*T_2);
                            let _e1440 = seed_3;
                            param_318 = ((_e1435 / vec2((_e1436 * 0.7f))) + vec2(_e1440));
                            let _e1443 = frFbm_u0028_vf2_u003b((&param_318));
                            let _e1445 = p_12;
                            let _e1446 = (*T_2);
                            let _e1450 = seed_3;
                            param_319 = ((_e1445 / vec2((_e1446 * 0.1f))) + vec2(_e1450));
                            let _e1453 = frN_u0028_vf2_u003b((&param_319));
                            nP = ((_e1443 * 0.65f) + (_e1453 * 0.35f));
                            let _e1456 = p_12;
                            param_320 = _e1456;
                            let _e1457 = (*hp_1);
                            param_321 = _e1457;
                            let _e1458 = rP;
                            param_322 = _e1458;
                            let _e1459 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_320), (&param_321), (&param_322));
                            let _e1460 = nP;
                            let _e1461 = (*T_2);
                            let _e1464 = rough;
                            sdP = (_e1459 + (((_e1460 * _e1461) * 0.05f) * (0.4f + (_e1464 * 1.5f))));
                            let _e1469 = aa;
                            param_323 = -(_e1469);
                            let _e1471 = aa;
                            param_324 = _e1471;
                            let _e1472 = sdP;
                            param_325 = _e1472;
                            let _e1473 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_323), (&param_324), (&param_325));
                            cov_1 = (1f - _e1473);
                            let _e1475 = p_12;
                            let _e1476 = (*T_2);
                            let _e1477 = v1_;
                            let _e1482 = seed_3;
                            param_326 = (((_e1475 / vec2((_e1476 * mix(1.2f, 3f, _e1477)))) + vec2((_e1482 * 1.1f))) + vec2(3f));
                            let _e1488 = frFbm_u0028_vf2_u003b((&param_326));
                            let _e1490 = bk;
                            let _e1492 = v2_;
                            let _e1495 = rough;
                            wv = ((((_e1488 - 0.5f) * _e1490) * mix(0.5f, 1.3f, _e1492)) * (0.5f + _e1495));
                            let _e1498 = bk;
                            let _e1499 = v4_;
                            let _e1502 = rP;
                            rO = ((_e1498 * mix(0.8f, 2.4f, _e1499)) + _e1502);
                            let _e1504 = (*hp_1);
                            let _e1505 = bk;
                            let _e1508 = p_12;
                            param_327 = _e1508;
                            param_328 = (_e1504 + vec2(_e1505));
                            let _e1509 = rO;
                            param_329 = _e1509;
                            let _e1510 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                            let _e1511 = wv;
                            let _e1513 = p_12;
                            let _e1514 = (*T_2);
                            let _e1518 = seed_3;
                            param_330 = (((_e1513 / vec2((_e1514 * 0.06f))) + vec2(_e1518)) + vec2(9f));
                            let _e1523 = frN_u0028_vf2_u003b((&param_330));
                            let _e1525 = (*T_2);
                            let _e1528 = rough;
                            sdB = ((_e1510 - _e1511) + ((((_e1523 - 0.5f) * _e1525) * 0.05f) * (0.3f + _e1528)));
                            let _e1532 = aa;
                            param_331 = -(_e1532);
                            let _e1534 = aa;
                            param_332 = _e1534;
                            let _e1535 = sdB;
                            param_333 = _e1535;
                            let _e1536 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                            blk = (1f - _e1536);
                            let _e1538 = (*T_2);
                            cell_4 = max((_e1538 * 0.07f), 1.5f);
                            let _e1541 = (*dO_1);
                            let _e1542 = cell_4;
                            cp = floor((_e1541 / vec2(_e1542)));
                            let _e1546 = cp;
                            let _e1547 = seed_3;
                            param_334 = (_e1546 + vec2((_e1547 * 0.37f)));
                            let _e1551 = fr_hash12_u0028_vf2_u003b((&param_334));
                            sp_2 = _e1551;
                            let _e1552 = sdB;
                            let _e1555 = (*T_2);
                            nearB = exp((-(max(_e1552, 0f)) / (_e1555 * 0.22f)));
                            let _e1559 = rough;
                            param_335 = (0.82f - (0.2f * _e1559));
                            param_336 = 0.97f;
                            let _e1562 = sp_2;
                            param_337 = _e1562;
                            let _e1563 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                            let _e1564 = nearB;
                            let _e1566 = sdB;
                            dotR = ((_e1563 * _e1564) * step(0f, _e1566));
                            let _e1569 = (*dO_1);
                            let _e1570 = cell_4;
                            cf = (fract((_e1569 / vec2(_e1570))) - vec2(0.5f));
                            let _e1576 = dotR;
                            let _e1577 = cf;
                            let _e1579 = cp;
                            param_338 = (_e1579 + vec2(7f));
                            let _e1582 = fr_hash12_u0028_vf2_u003b((&param_338));
                            param_339 = 0.25f;
                            param_340 = 0.5f;
                            param_341 = (length(_e1577) / (0.5f + (0.4f * _e1582)));
                            let _e1586 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_339), (&param_340), (&param_341));
                            spl = (_e1576 * (1f - _e1586));
                            let _e1589 = blk;
                            let _e1590 = spl;
                            blk = max(_e1589, _e1590);
                            let _e1592 = col_1;
                            paper = _e1592;
                            let _e1593 = paper;
                            let _e1594 = shadow;
                            let _e1598 = blk;
                            fc = mix((_e1593 * (1f - (_e1594 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1598));
                            let _e1601 = sdP;
                            let _e1605 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1601), 0f)) / max((_e1605 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1612 = (*st_1);
                            if (_e1612 == 7i) {
                                let _e1614 = seed_3;
                                param_342 = _e1614;
                                param_343 = 1f;
                                let _e1615 = frHv_u0028_f1_u003b_f1_u003b((&param_342), (&param_343));
                                v0_1 = _e1615;
                                let _e1616 = seed_3;
                                param_344 = _e1616;
                                param_345 = 2f;
                                let _e1617 = frHv_u0028_f1_u003b_f1_u003b((&param_344), (&param_345));
                                v1_1 = _e1617;
                                let _e1618 = seed_3;
                                param_346 = _e1618;
                                param_347 = 3f;
                                let _e1619 = frHv_u0028_f1_u003b_f1_u003b((&param_346), (&param_347));
                                v2_1 = _e1619;
                                let _e1620 = seed_3;
                                param_348 = _e1620;
                                param_349 = 4f;
                                let _e1621 = frHv_u0028_f1_u003b_f1_u003b((&param_348), (&param_349));
                                v3_1 = _e1621;
                                let _e1622 = seed_3;
                                param_350 = _e1622;
                                param_351 = 5f;
                                let _e1623 = frHv_u0028_f1_u003b_f1_u003b((&param_350), (&param_351));
                                v4_1 = _e1623;
                                let _e1624 = v2_1;
                                if (_e1624 < 0.22f) {
                                    local_10 = 0i;
                                } else {
                                    let _e1626 = v2_1;
                                    if (_e1626 < 0.5f) {
                                        local_11 = 1i;
                                    } else {
                                        let _e1628 = v2_1;
                                        local_11 = select(3i, 2i, (_e1628 < 0.78f));
                                    }
                                    let _e1631 = local_11;
                                    local_10 = _e1631;
                                }
                                let _e1632 = local_10;
                                tm = _e1632;
                                let _e1633 = (*T_2);
                                let _e1634 = v0_1;
                                bk_1 = (_e1633 * mix(0.45f, 0.85f, _e1634));
                                let _e1637 = bk_1;
                                let _e1638 = tm;
                                if (_e1638 == 0i) {
                                    let _e1640 = (*T_2);
                                    let _e1642 = v1_1;
                                    local_12 = ((_e1640 * 0.15f) * _e1642);
                                } else {
                                    let _e1644 = (*T_2);
                                    let _e1645 = v1_1;
                                    local_12 = (_e1644 * mix(0.62f, 0.95f, _e1645));
                                }
                                let _e1648 = local_12;
                                bkB = (_e1637 + _e1648);
                                let _e1650 = v3_1;
                                let _e1653 = mh;
                                let _e1657 = unnamed_1.B_P[86i];
                                let _e1659 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1650)) * _e1653) + ((_e1657 * 0.3f) * _e1659));
                                let _e1662 = p_12;
                                param_352 = _e1662;
                                let _e1663 = (*hp_1);
                                param_353 = _e1663;
                                let _e1664 = rP_1;
                                param_354 = _e1664;
                                let _e1665 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_352), (&param_353), (&param_354));
                                sdPh = _e1665;
                                let _e1666 = p_12;
                                let _e1667 = (*T_2);
                                let _e1671 = seed_3;
                                param_355 = ((_e1666 / vec2((_e1667 * 0.5f))) + vec2(_e1671));
                                let _e1674 = frFbm_u0028_vf2_u003b((&param_355));
                                let _e1676 = p_12;
                                let _e1677 = (*T_2);
                                let _e1681 = seed_3;
                                param_356 = ((_e1676 / vec2((_e1677 * 0.08f))) + vec2(_e1681));
                                let _e1684 = frN_u0028_vf2_u003b((&param_356));
                                nP_1 = ((_e1674 * 0.7f) + (_e1684 * 0.3f));
                                let _e1687 = sdPh;
                                let _e1688 = nP_1;
                                let _e1689 = (*T_2);
                                let _e1692 = rough;
                                sdP_1 = (_e1687 + (((_e1688 * _e1689) * 0.07f) * (0.3f + (_e1692 * 1.4f))));
                                let _e1697 = aa;
                                param_357 = -(_e1697);
                                let _e1699 = aa;
                                param_358 = _e1699;
                                let _e1700 = sdP_1;
                                param_359 = _e1700;
                                let _e1701 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_357), (&param_358), (&param_359));
                                cov_1 = (1f - _e1701);
                                let _e1703 = (*hp_1);
                                let _e1704 = bk_1;
                                let _e1705 = bk_1;
                                let _e1706 = bkB;
                                hpB = (_e1703 + vec2<f32>(_e1704, ((_e1705 + _e1706) * 0.5f)));
                                let _e1711 = bk_1;
                                let _e1712 = bkB;
                                cB = vec2<f32>(0f, ((_e1711 - _e1712) * 0.5f));
                                let _e1716 = p_12;
                                let _e1717 = cB;
                                let _e1719 = bk_1;
                                let _e1720 = v3_1;
                                param_360 = (_e1716 - _e1717);
                                let _e1723 = hpB;
                                param_361 = _e1723;
                                param_362 = (_e1719 * mix(0.5f, 1.8f, _e1720));
                                let _e1724 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_360), (&param_361), (&param_362));
                                sdB_1 = _e1724;
                                let _e1725 = p_12;
                                let _e1726 = (*T_2);
                                let _e1730 = seed_3;
                                param_363 = (((_e1725 / vec2((_e1726 * 0.9f))) + vec2((_e1730 * 1.3f))) + vec2(5f));
                                let _e1736 = frFbm_u0028_vf2_u003b((&param_363));
                                let _e1738 = (*T_2);
                                let _e1741 = rough;
                                let _e1744 = p_12;
                                let _e1745 = (*T_2);
                                let _e1749 = seed_3;
                                param_364 = (((_e1744 / vec2((_e1745 * 0.12f))) + vec2(_e1749)) + vec2(11f));
                                let _e1754 = frN_u0028_vf2_u003b((&param_364));
                                let _e1756 = (*T_2);
                                let _e1760 = sdB_1;
                                sdB_1 = (_e1760 + (((((_e1736 - 0.5f) * _e1738) * 0.22f) * (0.3f + _e1741)) + (((_e1754 - 0.5f) * _e1756) * 0.05f)));
                                let _e1762 = aa;
                                param_365 = -(_e1762);
                                let _e1764 = aa;
                                param_366 = _e1764;
                                let _e1765 = sdB_1;
                                param_367 = _e1765;
                                let _e1766 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_365), (&param_366), (&param_367));
                                blk_1 = (1f - _e1766);
                                let _e1768 = v4_1;
                                let _e1770 = p_12;
                                let _e1771 = (*T_2);
                                let _e1775 = seed_3;
                                param_368 = ((_e1770 / vec2((_e1771 * 0.3f))) + vec2((_e1775 * 2f)));
                                let _e1779 = frN_u0028_vf2_u003b((&param_368));
                                param_369 = mix(0.95f, 0.72f, _e1768);
                                param_370 = 0.94f;
                                param_371 = _e1779;
                                let _e1780 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_369), (&param_370), (&param_371));
                                let _e1781 = (*T_2);
                                param_372 = (-(_e1781) * 0.25f);
                                param_373 = 0f;
                                let _e1784 = sdB_1;
                                param_374 = _e1784;
                                let _e1785 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                nib = (_e1780 * _e1785);
                                let _e1787 = nib;
                                let _e1789 = blk_1;
                                blk_1 = (_e1789 * (1f - _e1787));
                                let _e1791 = col_1;
                                let _e1792 = shadow;
                                let _e1796 = blk_1;
                                fc = mix((_e1791 * (1f - (_e1792 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1796));
                                let _e1799 = seed_3;
                                param_375 = _e1799;
                                param_376 = 6f;
                                let _e1800 = frHv_u0028_f1_u003b_f1_u003b((&param_375), (&param_376));
                                mir = (_e1800 > 0.5f);
                                let _e1802 = mir;
                                if _e1802 {
                                    let _e1804 = (*hp_1)[0u];
                                    let _e1807 = p_12[0u];
                                    local_13 = ((_e1804 * 0.94f) - _e1807);
                                } else {
                                    let _e1810 = p_12[0u];
                                    let _e1812 = (*hp_1)[0u];
                                    local_13 = (_e1810 + (_e1812 * 0.94f));
                                }
                                let _e1815 = local_13;
                                run = _e1815;
                                txt = 0f;
                                let _e1816 = tm;
                                if (_e1816 == 3i) {
                                    let _e1818 = bkB;
                                    h_6 = (_e1818 * 0.16f);
                                    let _e1820 = run;
                                    let _e1822 = p_12[1u];
                                    let _e1824 = (*hp_1)[1u];
                                    let _e1825 = bkB;
                                    param_377 = 0i;
                                    param_378 = vec2<f32>(_e1820, (_e1822 + (_e1824 + (_e1825 * 0.36f))));
                                    let _e1830 = h_6;
                                    param_379 = _e1830;
                                    let _e1831 = (*txtW);
                                    param_380 = _e1831;
                                    let _e1832 = (*zoom_2);
                                    param_381 = _e1832;
                                    let _e1833 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_377), (&param_378), (&param_379), (&param_380), (&param_381));
                                    t0_ = _e1833;
                                    let _e1834 = run;
                                    let _e1836 = p_12[1u];
                                    let _e1838 = (*hp_1)[1u];
                                    let _e1839 = bkB;
                                    param_382 = 2i;
                                    param_383 = vec2<f32>(_e1834, (_e1836 + (_e1838 + (_e1839 * 0.7f))));
                                    let _e1844 = h_6;
                                    param_384 = _e1844;
                                    let _e1845 = (*txtW);
                                    param_385 = _e1845;
                                    let _e1846 = (*zoom_2);
                                    param_386 = _e1846;
                                    let _e1847 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_382), (&param_383), (&param_384), (&param_385), (&param_386));
                                    t2_1 = _e1847;
                                    let _e1848 = t0_;
                                    let _e1849 = t2_1;
                                    txt = max(_e1848, _e1849);
                                } else {
                                    let _e1851 = tm;
                                    if (_e1851 == 1i) {
                                        let _e1853 = run;
                                        let _e1855 = p_12[1u];
                                        let _e1857 = (*hp_1)[1u];
                                        let _e1858 = bkB;
                                        let _e1863 = bkB;
                                        param_387 = 0i;
                                        param_388 = vec2<f32>(_e1853, (_e1855 + (_e1857 + (_e1858 * 0.62f))));
                                        param_389 = (_e1863 * 0.24f);
                                        let _e1865 = (*txtW);
                                        param_390 = _e1865;
                                        let _e1866 = (*zoom_2);
                                        param_391 = _e1866;
                                        let _e1867 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_387), (&param_388), (&param_389), (&param_390), (&param_391));
                                        txt = _e1867;
                                    } else {
                                        let _e1868 = tm;
                                        if (_e1868 == 2i) {
                                            let _e1870 = run;
                                            let _e1872 = p_12[1u];
                                            let _e1874 = (*hp_1)[1u];
                                            let _e1875 = bkB;
                                            let _e1880 = bkB;
                                            param_392 = 2i;
                                            param_393 = vec2<f32>(_e1870, (_e1872 + (_e1874 + (_e1875 * 0.62f))));
                                            param_394 = (_e1880 * 0.24f);
                                            let _e1882 = (*txtW);
                                            param_395 = _e1882;
                                            let _e1883 = (*zoom_2);
                                            param_396 = _e1883;
                                            let _e1884 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_392), (&param_393), (&param_394), (&param_395), (&param_396));
                                            txt = _e1884;
                                        }
                                    }
                                }
                                let _e1885 = fc;
                                let _e1886 = (*txtC);
                                let _e1887 = txt;
                                let _e1888 = blk_1;
                                let _e1891 = p_12[0u];
                                let _e1894 = (*hp_1)[0u];
                                fc = mix(_e1885, _e1886, vec3((((_e1887 * _e1888) * step(abs(_e1891), (_e1894 * 0.97f))) * 0.9f)));
                                let _e1901 = sdP_1;
                                let _e1905 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1901), 0f)) / max((_e1905 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1911 = (*st_1);
                                if (_e1911 == 8i) {
                                    let _e1913 = seed_3;
                                    param_397 = _e1913;
                                    param_398 = 1f;
                                    let _e1914 = frHv_u0028_f1_u003b_f1_u003b((&param_397), (&param_398));
                                    r0_ = _e1914;
                                    let _e1915 = seed_3;
                                    param_399 = _e1915;
                                    param_400 = 2f;
                                    let _e1916 = frHv_u0028_f1_u003b_f1_u003b((&param_399), (&param_400));
                                    r1_ = _e1916;
                                    let _e1917 = seed_3;
                                    param_401 = _e1917;
                                    param_402 = 3f;
                                    let _e1918 = frHv_u0028_f1_u003b_f1_u003b((&param_401), (&param_402));
                                    r2_ = _e1918;
                                    let _e1919 = seed_3;
                                    param_403 = _e1919;
                                    param_404 = 4f;
                                    let _e1920 = frHv_u0028_f1_u003b_f1_u003b((&param_403), (&param_404));
                                    r3_ = _e1920;
                                    let _e1921 = seed_3;
                                    param_405 = _e1921;
                                    param_406 = 5f;
                                    let _e1922 = frHv_u0028_f1_u003b_f1_u003b((&param_405), (&param_406));
                                    r4_1 = _e1922;
                                    let _e1923 = seed_3;
                                    param_407 = _e1923;
                                    param_408 = 6f;
                                    let _e1924 = frHv_u0028_f1_u003b_f1_u003b((&param_407), (&param_408));
                                    r5_ = _e1924;
                                    let _e1925 = r0_;
                                    if (_e1925 < 0.45f) {
                                        local_14 = 0i;
                                    } else {
                                        let _e1927 = r0_;
                                        local_14 = select(2i, 1i, (_e1927 < 0.8f));
                                    }
                                    let _e1930 = local_14;
                                    sideMode = _e1930;
                                    let _e1931 = r1_;
                                    ci = i32(floor((_e1931 * 4f)));
                                    let _e1935 = ci;
                                    if (_e1935 == 0i) {
                                        local_15 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1937 = ci;
                                        if (_e1937 == 1i) {
                                            local_16 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1939 = ci;
                                            local_16 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1939 == 2i)));
                                        }
                                        let _e1943 = local_16;
                                        local_15 = _e1943;
                                    }
                                    let _e1944 = local_15;
                                    gc_1 = _e1944;
                                    let _e1945 = ci;
                                    if (_e1945 == 0i) {
                                        local_17 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1947 = ci;
                                        if (_e1947 == 1i) {
                                            local_18 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1949 = ci;
                                            local_18 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1949 == 2i)));
                                        }
                                        let _e1953 = local_18;
                                        local_17 = _e1953;
                                    }
                                    let _e1954 = local_17;
                                    lc = _e1954;
                                    let _e1955 = (*T_2);
                                    let _e1956 = r2_;
                                    bk_2 = (_e1955 * mix(0.3f, 0.75f, _e1956));
                                    let _e1959 = r3_;
                                    let _e1962 = mh;
                                    let _e1966 = unnamed_1.B_P[86i];
                                    let _e1968 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1959)) * _e1962) + ((_e1966 * 0.3f) * _e1968));
                                    let _e1971 = p_12;
                                    param_409 = _e1971;
                                    let _e1972 = (*hp_1);
                                    param_410 = _e1972;
                                    let _e1973 = rP_2;
                                    param_411 = _e1973;
                                    let _e1974 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_409), (&param_410), (&param_411));
                                    let _e1975 = p_12;
                                    let _e1976 = (*T_2);
                                    let _e1980 = seed_3;
                                    param_412 = ((_e1975 / vec2((_e1976 * 0.5f))) + vec2(_e1980));
                                    let _e1983 = frFbm_u0028_vf2_u003b((&param_412));
                                    let _e1984 = (*T_2);
                                    let _e1987 = rough;
                                    sdP_2 = (_e1974 + (((_e1983 * _e1984) * 0.03f) * (0.3f + _e1987)));
                                    let _e1991 = aa;
                                    param_413 = -(_e1991);
                                    let _e1993 = aa;
                                    param_414 = _e1993;
                                    let _e1994 = sdP_2;
                                    param_415 = _e1994;
                                    let _e1995 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_413), (&param_414), (&param_415));
                                    cov_1 = (1f - _e1995);
                                    let _e1997 = (*hp_1);
                                    let _e1998 = bk_2;
                                    let _e2001 = rP_2;
                                    let _e2002 = bk_2;
                                    let _e2004 = p_12;
                                    param_416 = _e2004;
                                    param_417 = (_e1997 + vec2(_e1998));
                                    param_418 = (_e2001 + _e2002);
                                    let _e2005 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_416), (&param_417), (&param_418));
                                    let _e2006 = p_12;
                                    let _e2007 = (*T_2);
                                    let _e2011 = seed_3;
                                    param_419 = ((_e2006 / vec2((_e2007 * 0.8f))) + vec2((_e2011 * 1.3f)));
                                    let _e2015 = frFbm_u0028_vf2_u003b((&param_419));
                                    let _e2017 = (*T_2);
                                    let _e2020 = rough;
                                    sdB_2 = (_e2005 + ((((_e2015 - 0.5f) * _e2017) * 0.18f) * (0.3f + _e2020)));
                                    let _e2024 = aa;
                                    param_420 = -(_e2024);
                                    let _e2026 = aa;
                                    param_421 = _e2026;
                                    let _e2027 = sdB_2;
                                    param_422 = _e2027;
                                    let _e2028 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_420), (&param_421), (&param_422));
                                    blk_2 = (1f - _e2028);
                                    let _e2030 = col_1;
                                    let _e2031 = shadow;
                                    let _e2035 = blk_2;
                                    fc = mix((_e2030 * (1f - (_e2031 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e2035));
                                    let _e2039 = (*hp_1)[1u];
                                    let _e2040 = r4_1;
                                    per_1 = (_e2039 * mix(0.3f, 0.6f, _e2040));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_17 = 0i;
                                    loop {
                                        let _e2043 = i_17;
                                        if (_e2043 < 2i) {
                                            let _e2045 = sideMode;
                                            let _e2046 = (_e2045 == 1i);
                                            phi_2545_ = _e2046;
                                            if !(_e2046) {
                                                let _e2048 = sideMode;
                                                let _e2050 = i_17;
                                                phi_2545_ = ((_e2048 == 0i) && (_e2050 == 0i));
                                            }
                                            let _e2054 = phi_2545_;
                                            phi_2554_ = _e2054;
                                            if !(_e2054) {
                                                let _e2056 = sideMode;
                                                let _e2058 = i_17;
                                                phi_2554_ = ((_e2056 == 2i) && (_e2058 == 1i));
                                            }
                                            let _e2062 = phi_2554_;
                                            on = _e2062;
                                            let _e2063 = on;
                                            if !(_e2063) {
                                                continue;
                                            }
                                            let _e2065 = i_17;
                                            fi_2 = f32(_e2065);
                                            let _e2067 = i_17;
                                            if (_e2067 == 0i) {
                                                let _e2070 = p_12[0u];
                                                let _e2072 = (*hp_1)[0u];
                                                local_19 = -((_e2070 + _e2072));
                                            } else {
                                                let _e2076 = p_12[0u];
                                                let _e2078 = (*hp_1)[0u];
                                                local_19 = (_e2076 - _e2078);
                                            }
                                            let _e2080 = local_19;
                                            xo = _e2080;
                                            let _e2082 = p_12[1u];
                                            let _e2084 = (*hp_1)[1u];
                                            let _e2086 = per_1;
                                            let _e2088 = seed_3;
                                            let _e2089 = fi_2;
                                            param_423 = vec2<f32>(_e2088, (1f + (_e2089 * 5f)));
                                            let _e2093 = frN_u0028_vf2_u003b((&param_423));
                                            let _e2096 = fi_2;
                                            ph = fract(((((_e2082 + _e2084) / _e2086) + (0.3f * _e2093)) + (_e2096 * 0.37f)));
                                            param_424 = 0.08f;
                                            param_425 = 0.2f;
                                            let _e2100 = ph;
                                            param_426 = _e2100;
                                            let _e2101 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_424), (&param_425), (&param_426));
                                            param_427 = 0.55f;
                                            param_428 = 0.7f;
                                            let _e2102 = ph;
                                            param_429 = _e2102;
                                            let _e2103 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_427), (&param_428), (&param_429));
                                            pat = (_e2101 * (1f - _e2103));
                                            let _e2106 = p_12;
                                            let _e2107 = (*T_2);
                                            let _e2112 = seed_3;
                                            let _e2115 = fi_2;
                                            param_430 = (((_e2106 / vec2(max((_e2107 * 0.15f), 1f))) + vec2(_e2112)) + vec2((_e2115 * 3f)));
                                            let _e2119 = frN_u0028_vf2_u003b((&param_430));
                                            nn = (0.65f + (0.35f * _e2119));
                                            let _e2122 = xo;
                                            let _e2123 = bk_2;
                                            let _e2128 = bk_2;
                                            let _e2133 = pat;
                                            let _e2135 = nn;
                                            g_1 = ((exp((-(abs((_e2122 + (_e2123 * 0.15f)))) / ((_e2128 * 0.9f) + 1f))) * _e2133) * _e2135);
                                            let _e2137 = gOutT;
                                            let _e2138 = g_1;
                                            let _e2139 = aa;
                                            param_431 = -(_e2139);
                                            let _e2141 = aa;
                                            param_432 = _e2141;
                                            let _e2142 = xo;
                                            param_433 = _e2142;
                                            let _e2143 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_431), (&param_432), (&param_433));
                                            gOutT = max(_e2137, (_e2138 * _e2143));
                                            let _e2146 = gInT;
                                            let _e2147 = g_1;
                                            let _e2148 = aa;
                                            param_434 = -(_e2148);
                                            let _e2150 = aa;
                                            param_435 = _e2150;
                                            let _e2151 = xo;
                                            param_436 = _e2151;
                                            let _e2152 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_434), (&param_435), (&param_436));
                                            gInT = max(_e2146, ((_e2147 * (1f - _e2152)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2157 = i_17;
                                            i_17 = (_e2157 + 1i);
                                        }
                                    }
                                    let _e2159 = fc;
                                    let _e2160 = gc_1;
                                    let _e2161 = gOutT;
                                    let _e2164 = blk_2;
                                    fc = mix(_e2159, _e2160, vec3((clamp((_e2161 * 0.95f), 0f, 1f) * _e2164)));
                                    let _e2168 = sdP_2;
                                    let _e2172 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e2168), 0f)) / max((_e2172 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2178 = A_2;
                                    param_437 = _e2178;
                                    let _e2179 = C_1;
                                    param_438 = _e2179;
                                    let _e2180 = a1_;
                                    param_439 = _e2180;
                                    param_440 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_437), (&param_438), (&param_439), (&param_440));
                                    let _e2181 = param_437;
                                    A_2 = _e2181;
                                    let _e2182 = param_438;
                                    C_1 = _e2182;
                                    let _e2183 = A_2;
                                    param_441 = _e2183;
                                    let _e2184 = C_1;
                                    param_442 = _e2184;
                                    let _e2185 = gInT;
                                    param_443 = _e2185;
                                    let _e2186 = gc_1;
                                    param_444 = _e2186;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_441), (&param_442), (&param_443), (&param_444));
                                    let _e2187 = param_441;
                                    A_2 = _e2187;
                                    let _e2188 = param_442;
                                    C_1 = _e2188;
                                    let _e2189 = r5_;
                                    if (_e2189 > 0.45f) {
                                        let _e2191 = r5_;
                                        cx = select(-1f, 1f, (_e2191 > 0.72f));
                                        let _e2194 = r5_;
                                        let _e2196 = r5_;
                                        cy = select(-1f, 1f, ((_e2194 > 0.58f) && (_e2196 < 0.86f)));
                                        let _e2200 = cx;
                                        let _e2201 = cy;
                                        let _e2203 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2200, _e2201) * _e2203);
                                        let _e2205 = p_12;
                                        let _e2206 = cc_1;
                                        let _e2209 = mh;
                                        dl_2 = max((length((_e2205 - _e2206)) / (_e2209 * 0.5f)), 0.000001f);
                                        let _e2213 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2213, 1.6f))));
                                        let _e2218 = A_2;
                                        param_445 = _e2218;
                                        let _e2219 = C_1;
                                        param_446 = _e2219;
                                        let _e2220 = lk;
                                        param_447 = _e2220;
                                        let _e2221 = lc;
                                        param_448 = _e2221;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_445), (&param_446), (&param_447), (&param_448));
                                        let _e2222 = param_445;
                                        A_2 = _e2222;
                                        let _e2223 = param_446;
                                        C_1 = _e2223;
                                    }
                                    let _e2224 = A_2;
                                    innerA = _e2224;
                                    let _e2225 = C_1;
                                    innerC = _e2225;
                                } else {
                                    let _e2226 = (*st_1);
                                    if (_e2226 == 9i) {
                                        let _e2229 = (*outSize_4)[1u];
                                        let _e2231 = (*outSize_4)[0u];
                                        pt = (_e2229 > _e2231);
                                        let _e2233 = pt;
                                        if _e2233 {
                                            let _e2234 = p_12;
                                            local_20 = _e2234.yx;
                                        } else {
                                            let _e2236 = p_12;
                                            local_20 = _e2236;
                                        }
                                        let _e2237 = local_20;
                                        pq = _e2237;
                                        let _e2238 = pt;
                                        if _e2238 {
                                            let _e2239 = (*hp_1);
                                            local_21 = _e2239.yx;
                                        } else {
                                            let _e2241 = (*hp_1);
                                            local_21 = _e2241;
                                        }
                                        let _e2242 = local_21;
                                        hq = _e2242;
                                        let _e2243 = pt;
                                        if _e2243 {
                                            let _e2244 = (*cv_1);
                                            local_22 = _e2244.yx;
                                        } else {
                                            let _e2246 = (*cv_1);
                                            local_22 = _e2246;
                                        }
                                        let _e2247 = local_22;
                                        Cq = (_e2247 * 0.5f);
                                        let _e2249 = seed_3;
                                        param_449 = _e2249;
                                        param_450 = 1f;
                                        let _e2250 = frHv_u0028_f1_u003b_f1_u003b((&param_449), (&param_450));
                                        s0_1 = _e2250;
                                        let _e2251 = seed_3;
                                        param_451 = _e2251;
                                        param_452 = 2f;
                                        let _e2252 = frHv_u0028_f1_u003b_f1_u003b((&param_451), (&param_452));
                                        s1_ = _e2252;
                                        let _e2253 = seed_3;
                                        param_453 = _e2253;
                                        param_454 = 3f;
                                        let _e2254 = frHv_u0028_f1_u003b_f1_u003b((&param_453), (&param_454));
                                        s2_ = _e2254;
                                        let _e2255 = seed_3;
                                        param_455 = _e2255;
                                        param_456 = 4f;
                                        let _e2256 = frHv_u0028_f1_u003b_f1_u003b((&param_455), (&param_456));
                                        s3_ = _e2256;
                                        let _e2257 = seed_3;
                                        param_457 = _e2257;
                                        param_458 = 5f;
                                        let _e2258 = frHv_u0028_f1_u003b_f1_u003b((&param_457), (&param_458));
                                        s4_ = _e2258;
                                        let _e2259 = s0_1;
                                        let _e2262 = mh;
                                        let _e2266 = unnamed_1.B_P[86i];
                                        let _e2268 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2259)) * _e2262) + ((_e2266 * 0.3f) * _e2268));
                                        let _e2271 = p_12;
                                        param_459 = _e2271;
                                        let _e2272 = (*hp_1);
                                        param_460 = _e2272;
                                        let _e2273 = rP_3;
                                        param_461 = _e2273;
                                        let _e2274 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_459), (&param_460), (&param_461));
                                        sd = _e2274;
                                        let _e2275 = aa;
                                        param_462 = -(_e2275);
                                        let _e2277 = aa;
                                        param_463 = _e2277;
                                        let _e2278 = sd;
                                        param_464 = _e2278;
                                        let _e2279 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_462), (&param_463), (&param_464));
                                        cov_1 = (1f - _e2279);
                                        let _e2282 = Cq[1u];
                                        let _e2284 = hq[1u];
                                        let _e2286 = (*T_2);
                                        band_1 = min((_e2282 - _e2284), (_e2286 * 1.9f));
                                        let _e2289 = col_1;
                                        fc = _e2289;
                                        let _e2290 = band_1;
                                        let _e2291 = s1_;
                                        pitch = (_e2290 * mix(1f, 1.28f, _e2291));
                                        let _e2295 = pq[0u];
                                        let _e2296 = pitch;
                                        k_10 = floor(((_e2295 / _e2296) + 0.5f));
                                        let _e2301 = pq[0u];
                                        let _e2302 = k_10;
                                        let _e2303 = pitch;
                                        lx = (_e2301 - (_e2302 * _e2303));
                                        let _e2307 = pq[1u];
                                        let _e2310 = hq[1u];
                                        let _e2311 = band_1;
                                        ly = (abs(_e2307) - (_e2310 + (_e2311 * 0.42f)));
                                        let _e2315 = pitch;
                                        let _e2316 = s2_;
                                        let _e2319 = band_1;
                                        let _e2320 = s2_;
                                        holeHp = vec2<f32>((_e2315 * mix(0.24f, 0.34f, _e2316)), (_e2319 * mix(0.17f, 0.22f, _e2320)));
                                        let _e2324 = lx;
                                        let _e2325 = ly;
                                        let _e2327 = band_1;
                                        let _e2328 = s3_;
                                        param_465 = vec2<f32>(_e2324, _e2325);
                                        let _e2331 = holeHp;
                                        param_466 = _e2331;
                                        param_467 = (_e2327 * mix(0.03f, 0.12f, _e2328));
                                        let _e2332 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_465), (&param_466), (&param_467));
                                        hole = _e2332;
                                        let _e2334 = hq[1u];
                                        let _e2336 = pq[1u];
                                        inBandZ = step(_e2334, abs(_e2336));
                                        let _e2339 = fc;
                                        let _e2340 = aa;
                                        param_468 = -(_e2340);
                                        let _e2342 = aa;
                                        param_469 = _e2342;
                                        let _e2343 = hole;
                                        param_470 = _e2343;
                                        let _e2344 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_468), (&param_469), (&param_470));
                                        let _e2346 = inBandZ;
                                        fc = mix(_e2339, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2344) * _e2346)));
                                        let _e2350 = s4_;
                                        mir_1 = (_e2350 > 0.5f);
                                        let _e2352 = seed_3;
                                        param_471 = _e2352;
                                        param_472 = 6f;
                                        let _e2353 = frHv_u0028_f1_u003b_f1_u003b((&param_471), (&param_472));
                                        sw_1 = (_e2353 > 0.5f);
                                        let _e2355 = band_1;
                                        h_7 = (_e2355 * 0.15f);
                                        let _e2358 = hq[1u];
                                        let _e2359 = band_1;
                                        yl = (_e2358 + (_e2359 * 0.8f));
                                        let _e2362 = mir_1;
                                        if _e2362 {
                                            let _e2364 = hq[0u];
                                            let _e2367 = pq[0u];
                                            local_23 = ((_e2364 * 0.9f) - _e2367);
                                        } else {
                                            let _e2370 = pq[0u];
                                            let _e2372 = hq[0u];
                                            local_23 = (_e2370 + (_e2372 * 0.9f));
                                        }
                                        let _e2375 = local_23;
                                        run_1 = _e2375;
                                        let _e2376 = sw_1;
                                        let _e2378 = run_1;
                                        let _e2380 = pq[1u];
                                        let _e2382 = yl;
                                        param_473 = select(0i, 1i, _e2376);
                                        param_474 = vec2<f32>(_e2378, (abs(_e2380) - _e2382));
                                        let _e2385 = h_7;
                                        param_475 = _e2385;
                                        let _e2386 = (*txtW);
                                        param_476 = _e2386;
                                        let _e2387 = (*zoom_2);
                                        param_477 = _e2387;
                                        let _e2388 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477));
                                        top = _e2388;
                                        let _e2389 = sw_1;
                                        let _e2391 = run_1;
                                        let _e2393 = pq[1u];
                                        let _e2395 = yl;
                                        param_478 = select(1i, 0i, _e2389);
                                        param_479 = vec2<f32>(_e2391, (abs(_e2393) - _e2395));
                                        let _e2398 = h_7;
                                        param_480 = _e2398;
                                        let _e2399 = (*txtW);
                                        param_481 = _e2399;
                                        let _e2400 = (*zoom_2);
                                        param_482 = _e2400;
                                        let _e2401 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_478), (&param_479), (&param_480), (&param_481), (&param_482));
                                        bot = _e2401;
                                        let _e2403 = pq[1u];
                                        let _e2405 = top;
                                        let _e2406 = bot;
                                        txt_1 = select(_e2406, _e2405, (_e2403 > 0f));
                                        let _e2408 = fc;
                                        let _e2409 = (*txtC);
                                        let _e2410 = txt_1;
                                        let _e2411 = inBandZ;
                                        let _e2414 = pq[0u];
                                        let _e2417 = hq[0u];
                                        fc = mix(_e2408, _e2409, vec3((((_e2410 * _e2411) * step(abs(_e2414), (_e2417 * 0.96f))) * 0.92f)));
                                        let _e2424 = sd;
                                        let _e2428 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2424), 0f)) / max((_e2428 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2434 = shadow;
                                        let _e2436 = fc;
                                        fc = (_e2436 * (1f - _e2434));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2438 = cov_1;
    aOut = (1f - _e2438);
    let _e2440 = cov_1;
    let _e2441 = innerA;
    aIn = (_e2440 * _e2441);
    let _e2443 = aOut;
    let _e2444 = aIn;
    a_14 = (_e2443 + _e2444);
    let _e2446 = a_14;
    if (_e2446 > 0.0001f) {
        let _e2448 = fc;
        let _e2449 = aOut;
        let _e2451 = innerC;
        let _e2452 = aIn;
        let _e2455 = a_14;
        local_24 = (((_e2448 * _e2449) + (_e2451 * _e2452)) / vec3(_e2455));
    } else {
        let _e2458 = fc;
        local_24 = _e2458;
    }
    let _e2459 = local_24;
    rgb_2 = _e2459;
    let _e2460 = rgb_2;
    let _e2461 = a_14;
    return vec4<f32>(_e2460.x, _e2460.y, _e2460.z, _e2461);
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

    let _e606 = (*dO_2);
    param_483 = _e606;
    let _e608 = (*g_2).cen;
    param_484 = _e608;
    let _e610 = (*g_2).hp;
    param_485 = _e610;
    let _e612 = (*g_2).T;
    param_486 = _e612;
    let _e614 = (*g_2).st;
    param_487 = _e614;
    let _e615 = (*outSize_5);
    param_488 = _e615;
    let _e617 = (*g_2).cv;
    param_489 = _e617;
    let _e618 = (*zoom_3);
    param_490 = _e618;
    let _e619 = (*txtW_1);
    param_491 = _e619;
    let _e620 = (*txtC_1);
    param_492 = _e620;
    let _e621 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_483), (&param_484), (&param_485), (&param_486), (&param_487), (&param_488), (&param_489), (&param_490), (&param_491), (&param_492));
    return _e621;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_6: vec3<f32>;

    m_6 = vec3<f32>(1f, 1f, 1f);
    let _e594 = (*st_2);
    if (_e594 == 2i) {
        m_6 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e596 = (*st_2);
        if (_e596 == 3i) {
            m_6 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e598 = (*st_2);
            if (_e598 == 4i) {
                m_6 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e600 = (*st_2);
                if (_e600 == 5i) {
                    m_6 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e602 = (*st_2);
                    if (_e602 == 6i) {
                        m_6 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e604 = (*st_2);
                        if (_e604 == 7i) {
                            m_6 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e606 = (*st_2);
                            if (_e606 == 9i) {
                                let _e608 = (*pt_1);
                                m_6 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e608));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e611 = m_6;
    let _e612 = (*T_3);
    return (_e611 * _e612);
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

    let _e602 = (*enabled);
    phi_602_ = _e602;
    if _e602 {
        let _e605 = unnamed_1.B_P[80i];
        phi_602_ = (_e605 > 0.5f);
    }
    let _e608 = phi_602_;
    g_3.on = _e608;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e615 = (*outSize_6);
    g_3.cv = _e615;
    let _e618 = g_3.on;
    if !(_e618) {
        let _e620 = g_3;
        return _e620;
    }
    let _e623 = unnamed_1.B_P[82i];
    eq = (_e623 > 0.5f);
    let _e627 = unnamed_1.B_P[80i];
    g_3.st = i32((_e627 + 0.5f));
    let _e632 = (*outSize_6)[0u];
    let _e634 = (*outSize_6)[1u];
    let _e638 = unnamed_1.B_P[81i];
    g_3.T = (min(_e632, _e634) * (0.012f + (0.2f * _e638)));
    let _e644 = (*outSize_6)[1u];
    let _e646 = (*outSize_6)[0u];
    let _e649 = g_3.st;
    param_493 = _e649;
    let _e651 = g_3.T;
    param_494 = _e651;
    param_495 = (_e644 > _e646);
    let _e652 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_493), (&param_494), (&param_495));
    mg = _e652;
    let _e653 = eq;
    if _e653 {
        let _e654 = (*canvasSize);
        g_3.cv = _e654;
        let _e657 = (*canvasSize)[0u];
        let _e658 = (_e657 < 0.5f);
        phi_672_ = _e658;
        if !(_e658) {
            let _e661 = (*canvasSize)[1u];
            phi_672_ = (_e661 < 0.5f);
        }
        let _e664 = phi_672_;
        if _e664 {
            let _e666 = (*outSize_6)[0u];
            let _e668 = mg[0u];
            let _e672 = (*outSize_6)[1u];
            let _e674 = mg[1u];
            let _e677 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e666 + (2f * _e668)), ((_e672 + _e674) + _e677)) + vec2(0.5f)));
        }
    }
    let _e685 = (*outSize_6)[0u];
    let _e687 = mg[0u];
    let _e691 = (*outSize_6)[0u];
    scx = ((_e685 - (2f * _e687)) / _e691);
    let _e694 = (*outSize_6)[1u];
    let _e696 = mg[1u];
    let _e699 = mg[2u];
    let _e702 = (*outSize_6)[1u];
    scy = (((_e694 - _e696) - _e699) / _e702);
    let _e704 = eq;
    if _e704 {
        local_25 = 1f;
    } else {
        let _e705 = scx;
        let _e706 = scy;
        local_25 = max(min(_e705, _e706), 0.05f);
    }
    let _e709 = local_25;
    g_3.sc = _e709;
    let _e712 = mg[2u];
    let _e714 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e712 - _e714) * 0.5f));
    let _e719 = (*outSize_6);
    let _e722 = g_3.sc;
    g_3.hp = ((_e719 * 0.5f) * _e722);
    let _e725 = g_3;
    return _e725;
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
    var phi_9969_: bool;
    var phi_9977_: bool;

    let _e907 = gl_GlobalInvocationID_1;
    let _e910 = unnamed.TILE;
    gid = (_e907.xy + _e910.xy);
    let _e915 = unnamed_5.B_X.outW;
    let _e918 = unnamed_5.B_X.outH;
    outSize_7 = vec2<f32>(_e915, _e918);
    let _e922 = unnamed_5.B_X.canvasW;
    let _e925 = unnamed_5.B_X.canvasH;
    let _e929 = unnamed_5.B_X.frOn;
    let _e931 = outSize_7;
    param_496 = _e931;
    param_497 = vec2<f32>(_e922, _e925);
    param_498 = (_e929 > 0.5f);
    let _e932 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_496), (&param_497), (&param_498));
    fg = _e932;
    let _e934 = fg.cv;
    cvSize = _e934;
    let _e936 = gid[0u];
    let _e939 = cvSize[0u];
    let _e940 = (f32(_e936) >= _e939);
    phi_8074_ = _e940;
    if !(_e940) {
        let _e943 = gid[1u];
        let _e946 = cvSize[1u];
        phi_8074_ = (f32(_e943) >= _e946);
    }
    let _e949 = phi_8074_;
    if _e949 {
        return;
    }
    let _e950 = textureDimensions(T_src, 0i);
    let _e955 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e950).x)), f32(bitcast<u32>(vec2<i32>(_e955).y)));
    let _e962 = gid[0u];
    let _e966 = cvSize[0u];
    let _e970 = cvSize[1u];
    let _e973 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e962) + 0.5f) - (0.5f * _e966)), (((0.5f * _e970) - f32(_e973)) - 0.5f));
    let _e979 = fg.on;
    if _e979 {
        let _e980 = dO_3;
        let _e982 = fg.cen;
        let _e985 = fg.sc;
        local_26 = ((_e980 - _e982) / vec2(_e985));
    } else {
        let _e988 = dO_3;
        local_26 = _e988;
    }
    let _e989 = local_26;
    dU = _e989;
    let _e991 = dU[0u];
    let _e993 = dU[1u];
    dP = vec2<f32>(_e991, -(_e993));
    let _e996 = dP;
    let _e999 = unnamed_5.B_X.offX;
    let _e1002 = unnamed_5.B_X.offY;
    dd = (_e996 + vec2<f32>(_e999, _e1002));
    let _e1005 = size_3;
    let _e1009 = unnamed_5.B_X.m0_;
    let _e1011 = dd[0u];
    let _e1015 = unnamed_5.B_X.m1_;
    let _e1017 = dd[1u];
    let _e1022 = unnamed_5.B_X.m2_;
    let _e1024 = dd[0u];
    let _e1028 = unnamed_5.B_X.m3_;
    let _e1030 = dd[1u];
    sp_3 = ((_e1005 * 0.5f) + vec2<f32>(((_e1009 * _e1011) + (_e1015 * _e1017)), ((_e1022 * _e1024) + (_e1028 * _e1030))));
    let _e1035 = sp_3;
    let _e1036 = size_3;
    uv_10 = (_e1035 / _e1036);
    let _e1038 = dP;
    let _e1039 = outSize_7;
    fuv_4 = ((_e1038 / _e1039) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e1044 = fg.on;
    if _e1044 {
        let _e1047 = unnamed_5.B_X.ftw0_;
        let _e1050 = unnamed_5.B_X.ftw1_;
        let _e1053 = unnamed_5.B_X.ftw2_;
        let _e1057 = unnamed_5.B_X.ftc0_;
        let _e1060 = unnamed_5.B_X.ftc1_;
        let _e1063 = unnamed_5.B_X.ftc2_;
        let _e1065 = dO_3;
        param_499 = _e1065;
        let _e1066 = fg;
        param_500 = _e1066;
        let _e1067 = outSize_7;
        param_501 = _e1067;
        param_502 = 1f;
        param_503 = vec4<f32>(_e1047, _e1050, _e1053, 1f);
        param_504 = vec3<f32>(_e1057, _e1060, _e1063);
        let _e1068 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_499), (&param_500), (&param_501), (&param_502), (&param_503), (&param_504));
        frL = _e1068;
        let _e1071 = unnamed_5.B_X.frEdge;
        if (_e1071 > 0.5f) {
            let _e1073 = frL;
            param_505 = _e1073;
            let _e1074 = dO_3;
            param_506 = _e1074;
            let _e1076 = fg.cv;
            param_507 = _e1076;
            param_508 = 1f;
            let _e1077 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_505), (&param_506), (&param_507), (&param_508));
            frL = _e1077;
        }
    }
    let _e1079 = fuv_4[0u];
    let _e1080 = (_e1079 >= 0f);
    phi_8239_ = _e1080;
    if _e1080 {
        let _e1082 = fuv_4[0u];
        phi_8239_ = (_e1082 <= 1f);
    }
    let _e1085 = phi_8239_;
    phi_8245_ = _e1085;
    if _e1085 {
        let _e1087 = fuv_4[1u];
        phi_8245_ = (_e1087 >= 0f);
    }
    let _e1090 = phi_8245_;
    phi_8251_ = _e1090;
    if _e1090 {
        let _e1092 = fuv_4[1u];
        phi_8251_ = (_e1092 <= 1f);
    }
    let _e1095 = phi_8251_;
    inCrop = _e1095;
    let _e1096 = size_3;
    ep = (vec2(1.5f) / _e1096);
    let _e1099 = inCrop;
    let _e1100 = !(_e1099);
    phi_8267_ = _e1100;
    if !(_e1100) {
        let _e1103 = uv_10[0u];
        let _e1105 = ep[0u];
        phi_8267_ = (_e1103 < -(_e1105));
    }
    let _e1109 = phi_8267_;
    phi_8277_ = _e1109;
    if !(_e1109) {
        let _e1112 = uv_10[1u];
        let _e1114 = ep[1u];
        phi_8277_ = (_e1112 < -(_e1114));
    }
    let _e1118 = phi_8277_;
    phi_8287_ = _e1118;
    if !(_e1118) {
        let _e1121 = uv_10[0u];
        let _e1123 = ep[0u];
        phi_8287_ = (_e1121 > (1f + _e1123));
    }
    let _e1127 = phi_8287_;
    phi_8297_ = _e1127;
    if !(_e1127) {
        let _e1130 = uv_10[1u];
        let _e1132 = ep[1u];
        phi_8297_ = (_e1130 > (1f + _e1132));
    }
    let _e1136 = phi_8297_;
    if _e1136 {
        let _e1138 = fg.on;
        if !(_e1138) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e1142 = unnamed_5.B_X.hdr;
            if (_e1142 < 0.5f) {
                let _e1144 = gid;
                let _e1147 = unnamed.TILE;
                let _e1151 = bgc;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1144) - bitcast<vec2<i32>>(_e1147.xy)), _e1151);
            } else {
                let _e1152 = gid;
                let _e1155 = unnamed.TILE;
                let _e1161 = unnamed_5.B_X.r5_;
                if (_e1161 > 0.5f) {
                    let _e1163 = bgc;
                    param_509 = _e1163.xyz;
                    let _e1165 = srgb2p3_u0028_vf3_u003b((&param_509));
                    local_27 = _e1165;
                } else {
                    let _e1166 = bgc;
                    local_27 = _e1166.xyz;
                }
                let _e1168 = local_27;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1152) - bitcast<vec2<i32>>(_e1155.xy)), vec4<f32>(_e1168.x, _e1168.y, _e1168.z, 1f));
                let _e1173 = gid;
                let _e1176 = unnamed.TILE;
                let _e1180 = bgc;
                param_510 = _e1180.xyz;
                let _e1182 = s2l_u0028_vf3_u003b((&param_510));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1173) - bitcast<vec2<i32>>(_e1176.xy)), vec4<f32>(_e1182.x, _e1182.y, _e1182.z, 1f));
            }
            return;
        }
        let _e1187 = frL;
        fo = clamp(_e1187.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1192 = unnamed_5.B_X.hdr;
        if (_e1192 < 0.5f) {
            let _e1194 = gid;
            let _e1197 = unnamed.TILE;
            let _e1201 = fo;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1194) - bitcast<vec2<i32>>(_e1197.xy)), vec4<f32>(_e1201.x, _e1201.y, _e1201.z, 1f));
            return;
        }
        let _e1206 = gid;
        let _e1209 = unnamed.TILE;
        let _e1215 = unnamed_5.B_X.r5_;
        if (_e1215 > 0.5f) {
            let _e1217 = fo;
            param_511 = _e1217;
            let _e1218 = srgb2p3_u0028_vf3_u003b((&param_511));
            local_28 = _e1218;
        } else {
            let _e1219 = fo;
            local_28 = _e1219;
        }
        let _e1220 = local_28;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e1206) - bitcast<vec2<i32>>(_e1209.xy)), vec4<f32>(_e1220.x, _e1220.y, _e1220.z, 1f));
        let _e1225 = gid;
        let _e1228 = unnamed.TILE;
        let _e1232 = fo;
        param_512 = _e1232;
        let _e1233 = s2l_u0028_vf3_u003b((&param_512));
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1225) - bitcast<vec2<i32>>(_e1228.xy)), vec4<f32>(_e1233.x, _e1233.y, _e1233.z, 1f));
        return;
    }
    let _e1239 = size_3[0u];
    let _e1241 = size_3[1u];
    maxdim = max(_e1239, _e1241);
    let _e1243 = uv_10;
    let _e1244 = textureSampleLevel(T_src, sLin, _e1243, 0f);
    param_513 = _e1244;
    let _e1245 = srcFix_u0028_vf4_u003b((&param_513));
    wide0_ = _e1245.xyz;
    let _e1247 = wide0_;
    base_1 = clamp(_e1247, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1251 = unnamed_5.B_X.r4_;
    if (_e1251 > 0.5f) {
        let _e1253 = wide0_;
        let _e1254 = base_1;
        let _e1258 = wide0_[0u];
        let _e1260 = wide0_[1u];
        let _e1262 = wide0_[2u];
        wide = (clamp((_e1253 - _e1254), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1258, min(_e1260, _e1262)))));
    }
    let _e1270 = unnamed_5.B_X.r3_;
    if (_e1270 > 0.5f) {
        let _e1272 = uv_10;
        let _e1273 = textureSampleLevel(T_personT, sLin, _e1272, 0f);
        local_29 = _e1273.x;
    } else {
        local_29 = 0f;
    }
    let _e1275 = local_29;
    pmV = _e1275;
    let _e1278 = unnamed_1.B_P[38i];
    if (_e1278 > 0f) {
        let _e1280 = fuv_4;
        dv_1 = (_e1280 - vec2(0.5f));
        let _e1285 = unnamed_1.B_P[38i];
        ak = (_e1285 * 0.012f);
        let _e1287 = base_1;
        ab_1 = _e1287;
        let _e1290 = unnamed_5.B_X.offX;
        let _e1293 = unnamed_5.B_X.offY;
        o_1 = vec2<f32>(_e1290, _e1293);
        let _e1295 = fuv_4;
        let _e1296 = dv_1;
        let _e1297 = ak;
        let _e1302 = outSize_7;
        let _e1304 = o_1;
        da = ((((_e1295 + (_e1296 * _e1297)) - vec2(0.5f)) * _e1302) + _e1304);
        let _e1306 = fuv_4;
        let _e1307 = dv_1;
        let _e1308 = ak;
        let _e1313 = outSize_7;
        let _e1315 = o_1;
        db = ((((_e1306 - (_e1307 * _e1308)) - vec2(0.5f)) * _e1313) + _e1315);
        let _e1317 = size_3;
        let _e1321 = unnamed_5.B_X.m0_;
        let _e1323 = da[0u];
        let _e1327 = unnamed_5.B_X.m1_;
        let _e1329 = da[1u];
        let _e1334 = unnamed_5.B_X.m2_;
        let _e1336 = da[0u];
        let _e1340 = unnamed_5.B_X.m3_;
        let _e1342 = da[1u];
        let _e1347 = size_3;
        ua = (((_e1317 * 0.5f) + vec2<f32>(((_e1321 * _e1323) + (_e1327 * _e1329)), ((_e1334 * _e1336) + (_e1340 * _e1342)))) / _e1347);
        let _e1349 = size_3;
        let _e1353 = unnamed_5.B_X.m0_;
        let _e1355 = db[0u];
        let _e1359 = unnamed_5.B_X.m1_;
        let _e1361 = db[1u];
        let _e1366 = unnamed_5.B_X.m2_;
        let _e1368 = db[0u];
        let _e1372 = unnamed_5.B_X.m3_;
        let _e1374 = db[1u];
        let _e1379 = size_3;
        ub = (((_e1349 * 0.5f) + vec2<f32>(((_e1353 * _e1355) + (_e1359 * _e1361)), ((_e1366 * _e1368) + (_e1372 * _e1374)))) / _e1379);
        let _e1381 = ua;
        let _e1382 = textureSampleLevel(T_src, sLin, _e1381, 0f);
        param_514 = _e1382;
        let _e1383 = srcFix_u0028_vf4_u003b((&param_514));
        ab_1[0u] = clamp(_e1383.x, 0f, 1f);
        let _e1387 = ub;
        let _e1388 = textureSampleLevel(T_src, sLin, _e1387, 0f);
        param_515 = _e1388;
        let _e1389 = srcFix_u0028_vf4_u003b((&param_515));
        ab_1[2u] = clamp(_e1389.z, 0f, 1f);
        let _e1393 = base_1;
        let _e1394 = ab_1;
        let _e1397 = unnamed_1.B_P[39i];
        base_1 = mix(_e1393, _e1394, vec3(_e1397));
    }
    let _e1402 = unnamed_5.B_X.m0_;
    let _e1405 = unnamed_5.B_X.m1_;
    let _e1408 = unnamed_5.B_X.m2_;
    let _e1411 = unnamed_5.B_X.m3_;
    let _e1413 = base_1;
    param_516 = _e1413;
    let _e1414 = uv_10;
    param_517 = _e1414;
    let _e1415 = fuv_4;
    param_518 = _e1415;
    let _e1416 = outSize_7;
    param_519 = _e1416;
    let _e1417 = size_3;
    param_520 = _e1417;
    param_521 = vec4<f32>(_e1402, _e1405, _e1408, _e1411);
    let _e1418 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520), (&param_521));
    base_1 = _e1418;
    let _e1419 = base_1;
    org = _e1419;
    let _e1420 = base_1;
    c_20 = _e1420;
    let _e1423 = unnamed_1.B_P[6i];
    if (_e1423 > 0f) {
        let _e1426 = outSize_7[0u];
        let _e1428 = outSize_7[1u];
        let _e1432 = unnamed_5.B_X.grainScale;
        let _e1438 = unnamed_5.B_X.grainScale;
        let _e1439 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1426, _e1428) * _e1432) / 1600f))) / (_e1439 * _e1438));
        let _e1443 = uv_10;
        let _e1445 = t_3[0u];
        let _e1448 = textureSampleLevel(T_src, sLin, (_e1443 + vec2<f32>(_e1445, 0f)), 0f);
        param_522 = _e1448;
        let _e1449 = srcFix_u0028_vf4_u003b((&param_522));
        let _e1452 = uv_10;
        let _e1454 = t_3[0u];
        let _e1457 = textureSampleLevel(T_src, sLin, (_e1452 - vec2<f32>(_e1454, 0f)), 0f);
        param_523 = _e1457;
        let _e1458 = srcFix_u0028_vf4_u003b((&param_523));
        let _e1462 = uv_10;
        let _e1464 = t_3[1u];
        let _e1467 = textureSampleLevel(T_src, sLin, (_e1462 + vec2<f32>(0f, _e1464)), 0f);
        param_524 = _e1467;
        let _e1468 = srcFix_u0028_vf4_u003b((&param_524));
        let _e1472 = uv_10;
        let _e1474 = t_3[1u];
        let _e1477 = textureSampleLevel(T_src, sLin, (_e1472 - vec2<f32>(0f, _e1474)), 0f);
        param_525 = _e1477;
        let _e1478 = srcFix_u0028_vf4_u003b((&param_525));
        bl_1 = ((((clamp(_e1449.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1458.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1468.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1478.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1483 = c_20;
        let _e1484 = bl_1;
        let _e1488 = unnamed_1.B_P[6i];
        let _e1491 = c_20;
        c_20 = (_e1491 + (((_e1483 - _e1484) * _e1488) * 2f));
    }
    let _e1495 = unnamed_1.B_P[7i];
    if (abs(_e1495) > 0.001f) {
        let _e1498 = maxdim;
        lod_10 = clamp(log2((_e1498 / 120f)), 2f, 9f);
        let _e1502 = uv_10;
        let _e1503 = lod_10;
        let _e1506 = unnamed_5.B_X.blurScale;
        let _e1509 = textureSampleLevel(T_blurT, sLin, _e1502, max((_e1503 - _e1506), 0f));
        bl_2 = clamp(_e1509.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1512 = c_20;
        lb = dot(_e1512, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1514 = bl_2;
        lbl = dot(_e1514, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1516 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1516, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1524 = lb;
        let _e1525 = lbl;
        let _e1529 = unnamed_1.B_P[7i];
        let _e1532 = mm;
        let _e1534 = c_20;
        c_20 = (_e1534 + vec3(((((_e1524 - _e1525) * _e1529) * 1.6f) * _e1532)));
    }
    let _e1539 = unnamed_5.B_X.r0_;
    if (_e1539 > 0.5f) {
        let _e1541 = c_20;
        param_526 = _e1541;
        let _e1542 = uv_10;
        param_527 = _e1542;
        let _e1543 = fuv_4;
        param_528 = _e1543;
        let _e1544 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_526), (&param_527), (&param_528));
        c_20 = _e1544;
    }
    let _e1547 = unnamed_1.B_P[20i];
    let _e1548 = (_e1547 > 0f);
    phi_8812_ = _e1548;
    if !(_e1548) {
        let _e1552 = unnamed_1.B_P[26i];
        phi_8812_ = (_e1552 > 0f);
    }
    let _e1555 = phi_8812_;
    if _e1555 {
        let _e1556 = maxdim;
        texLong = _e1556;
        let _e1559 = unnamed_1.B_P[20i];
        if (_e1559 > 0f) {
            let _e1561 = c_20;
            c0_ = _e1561;
            let _e1562 = texLong;
            let _e1565 = unnamed_1.B_P[21i];
            let _e1571 = uv_10;
            param_529 = _e1571;
            param_530 = clamp(log2((_e1562 * (0.012f + (0.05f * _e1565)))), 2f, 9f);
            let _e1572 = size_3;
            param_531 = _e1572;
            let _e1575 = unnamed_5.B_X.blurScale;
            param_532 = _e1575;
            let _e1576 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_529), (&param_530), (&param_531), (&param_532));
            bl_3 = _e1576;
            let _e1577 = bl_3;
            let _e1578 = bl_3;
            gc_2 = (_e1577 * smoothstep(0.2f, 0.85f, dot(_e1578, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1582 = c_20;
            let _e1585 = gc_2;
            let _e1588 = unnamed_1.B_P[20i];
            c_20 = (vec3(1f) - ((vec3(1f) - _e1582) * (vec3(1f) - clamp(((_e1585 * _e1588) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1597 = c_20;
            let _e1598 = bl_3;
            let _e1601 = unnamed_1.B_P[20i];
            c_20 = mix(_e1597, _e1598, vec3((_e1601 * 0.18f)));
            let _e1605 = c0_;
            let _e1606 = c_20;
            let _e1609 = unnamed_1.B_P[22i];
            c_20 = mix(_e1605, _e1606, vec3(_e1609));
        }
        let _e1614 = unnamed_1.B_P[26i];
        if (_e1614 > 0f) {
            let _e1616 = texLong;
            let _e1619 = unnamed_1.B_P[27i];
            let _e1625 = uv_10;
            param_533 = _e1625;
            param_534 = clamp(log2((_e1616 * (0.012f + (0.036f * _e1619)))), 2f, 9f);
            let _e1626 = size_3;
            param_535 = _e1626;
            let _e1629 = unnamed_5.B_X.blurScale;
            param_536 = _e1629;
            let _e1630 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_533), (&param_534), (&param_535), (&param_536));
            hb_1 = _e1630;
            let _e1631 = hb_1;
            let _e1637 = unnamed_1.B_P[26i];
            let _e1641 = unnamed_1.B_P[28i];
            let _e1644 = c_20;
            c_20 = (_e1644 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1631, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1637) * _e1641) * 0.6f));
        }
    }
    let _e1648 = unnamed_1.B_P[23i];
    if (_e1648 > 0f) {
        let _e1650 = c_20;
        d0_ = _e1650;
        let _e1651 = maxdim;
        let _e1654 = unnamed_1.B_P[24i];
        let _e1660 = uv_10;
        param_537 = _e1660;
        param_538 = clamp(log2((_e1651 * (0.01f + (0.075f * _e1654)))), 2f, 9f);
        let _e1661 = size_3;
        param_539 = _e1661;
        let _e1664 = unnamed_5.B_X.blurScale;
        param_540 = _e1664;
        let _e1665 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_537), (&param_538), (&param_539), (&param_540));
        bd = _e1665;
        let _e1666 = bd;
        lbd = dot(_e1666, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1668 = lbd;
        let _e1670 = bd;
        let _e1673 = unnamed_1.B_P[23i];
        let _e1680 = unnamed_1.B_P[23i];
        bs = (mix(vec3(_e1668), _e1670, vec3((1f + (0.3f * _e1673)))) * (1f + (0.45f * _e1680)));
        let _e1684 = c_20;
        let _e1687 = bs;
        let _e1690 = unnamed_1.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1684) * (vec3(1f) - clamp((_e1687 * (0.85f * _e1690)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1699 = c_20;
        let _e1700 = bd;
        let _e1703 = unnamed_1.B_P[23i];
        soft = mix(_e1699, _e1700, vec3((0.62f * _e1703)));
        let _e1707 = scr;
        let _e1708 = soft;
        c_20 = mix(_e1707, _e1708, vec3(0.45f));
        let _e1711 = c_20;
        let _e1712 = c_20;
        let _e1717 = unnamed_1.B_P[23i];
        c_20 = mix(_e1711, vec3(dot(_e1712, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1717)));
        let _e1721 = d0_;
        let _e1722 = c_20;
        let _e1725 = unnamed_1.B_P[25i];
        c_20 = mix(_e1721, _e1722, vec3(_e1725));
    }
    let _e1731 = unnamed_2.B_LY[0i][0u];
    if (_e1731 > 0.5f) {
        let _e1733 = c_20;
        param_541 = _e1733;
        let _e1734 = fuv_4;
        param_542 = _e1734;
        param_543 = 0i;
        let _e1735 = outSize_7;
        param_544 = _e1735;
        let _e1738 = unnamed_5.B_X.dustLod;
        param_545 = _e1738;
        let _e1739 = pmV;
        param_546 = _e1739;
        let _e1740 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_541), (&param_542), (&param_543), (&param_544), (&param_545), (&param_546));
        cl0_ = _e1740;
        let _e1741 = cl0_;
        let _e1742 = c_20;
        let _e1744 = org;
        org = (_e1744 + (_e1741 - _e1742));
        let _e1746 = cl0_;
        c_20 = _e1746;
    }
    let _e1749 = unnamed_5.B_X.lutAmt;
    if (_e1749 > 0f) {
        let _e1751 = c_20;
        q_8 = ((clamp(_e1751, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1756 = q_8;
        let _e1757 = textureSampleLevel(T_lut, sLin, _e1756, 0f);
        lc_1 = _e1757.xyz;
        let _e1759 = c_20;
        let _e1760 = lc_1;
        let _e1761 = c_20;
        let _e1765 = unnamed_5.B_X.lutAmt;
        o_2 = (_e1759 + ((_e1760 - _e1761) * _e1765));
        let _e1770 = unnamed_5.B_X.lutAmt;
        if (_e1770 > 1f) {
            let _e1772 = o_2;
            yo = dot(_e1772, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1774 = c_20;
            let _e1775 = c_20;
            cc_2 = (_e1774 - vec3(dot(_e1775, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1779 = o_2;
            let _e1780 = yo;
            co = (_e1779 - vec3(_e1780));
            let _e1783 = cc_2;
            n_2 = length(_e1783);
            let _e1785 = n_2;
            if (_e1785 > 0.00001f) {
                let _e1787 = cc_2;
                let _e1788 = n_2;
                u_1 = (_e1787 / vec3(_e1788));
                let _e1791 = lc_1;
                let _e1792 = lc_1;
                let _e1796 = u_1;
                pf = min(dot((_e1791 - vec3(dot(_e1792, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1796), 0f);
                let _e1799 = co;
                let _e1800 = u_1;
                po = dot(_e1799, _e1800);
                let _e1802 = po;
                let _e1803 = pf;
                if (_e1802 < _e1803) {
                    let _e1805 = pf;
                    let _e1806 = po;
                    let _e1808 = u_1;
                    let _e1810 = co;
                    co = (_e1810 + (_e1808 * (_e1805 - _e1806)));
                }
            }
            let _e1812 = yo;
            let _e1813 = co;
            o_2 = (vec3(_e1812) + _e1813);
        }
        let _e1816 = o_2;
        c_20 = clamp(_e1816, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e1818 = c_20;
    param_547 = _e1818;
    let _e1819 = toLin22_u0028_vf3_u003b((&param_547));
    lin = _e1819;
    let _e1822 = unnamed_1.B_P[0i];
    let _e1824 = lin;
    lin = (_e1824 * exp2(_e1822));
    let _e1828 = unnamed_1.B_P[8i];
    let _e1832 = lin[0u];
    lin[0u] = (_e1832 * (1f + (_e1828 * 0.3f)));
    let _e1837 = unnamed_1.B_P[8i];
    let _e1841 = lin[2u];
    lin[2u] = (_e1841 * (1f - (_e1837 * 0.3f)));
    let _e1846 = unnamed_1.B_P[9i];
    let _e1850 = lin[1u];
    lin[1u] = (_e1850 * (1f - (_e1846 * 0.15f)));
    let _e1855 = unnamed_1.B_P[9i];
    let _e1859 = lin[0u];
    lin[0u] = (_e1859 * (1f + (_e1855 * 0.05f)));
    let _e1864 = unnamed_1.B_P[9i];
    let _e1868 = lin[2u];
    lin[2u] = (_e1868 * (1f + (_e1864 * 0.05f)));
    let _e1873 = unnamed_5.B_X.r1_;
    if (_e1873 > 0.5f) {
        let _e1875 = uv_10;
        let _e1876 = textureSampleLevel(T_maskT, sLin, _e1875, 0f);
        mk = _e1876;
        let _e1879 = unnamed_5.B_X.r1_;
        if (_e1879 > 1.5f) {
            let _e1881 = org;
            vv_1 = (_e1881 * 0.5f);
            let _e1883 = vv_1;
            let _e1885 = mk[2u];
            vv_1 = mix(_e1883, vec3<f32>(0.25f, 0.92f, 0.5f), vec3(clamp((_e1885 * 0.75f), 0f, 0.75f)));
            let _e1890 = vv_1;
            let _e1892 = mk[0u];
            vv_1 = mix(_e1890, vec3<f32>(1f, 0.82f, 0.3f), vec3(clamp((_e1892 * 0.9f), 0f, 0.9f)));
            let _e1897 = vv_1;
            let _e1899 = mk[1u];
            vv_1 = mix(_e1897, vec3<f32>(0.18f, 0.42f, 1f), vec3(clamp((_e1899 * 0.9f), 0f, 0.9f)));
            let _e1906 = unnamed_5.B_X.hdr;
            if (_e1906 < 0.5f) {
                let _e1908 = gid;
                let _e1911 = unnamed.TILE;
                let _e1915 = vv_1;
                textureStore(T_outSDR, (bitcast<vec2<i32>>(_e1908) - bitcast<vec2<i32>>(_e1911.xy)), vec4<f32>(_e1915.x, _e1915.y, _e1915.z, 1f));
            } else {
                let _e1920 = gid;
                let _e1923 = unnamed.TILE;
                let _e1927 = vv_1;
                textureStore(T_outBase, (bitcast<vec2<i32>>(_e1920) - bitcast<vec2<i32>>(_e1923.xy)), vec4<f32>(_e1927.x, _e1927.y, _e1927.z, 1f));
                let _e1932 = gid;
                let _e1935 = unnamed.TILE;
                let _e1939 = vv_1;
                param_548 = _e1939;
                let _e1940 = s2l_u0028_vf3_u003b((&param_548));
                textureStore(T_outHDR, (bitcast<vec2<i32>>(_e1932) - bitcast<vec2<i32>>(_e1935.xy)), vec4<f32>(_e1940.x, _e1940.y, _e1940.z, 1f));
            }
            return;
        }
        let _e1946 = mk[1u];
        let _e1949 = lin;
        lin = (_e1949 * exp2((-2.2f * _e1946)));
        let _e1951 = lin;
        lc2_ = clamp(_e1951, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1953 = lc2_;
        let _e1957 = mk[0u];
        let _e1964 = lc2_;
        let _e1966 = lin;
        lin = (_e1966 + ((vec3(1f) - pow((vec3(1f) - _e1953), vec3((1f + (1.9f * _e1957))))) - _e1964));
    }
    let _e1970 = unnamed_1.B_P[17i];
    if (_e1970 > 0f) {
        let _e1972 = lin;
        lin0_ = _e1972;
        let _e1973 = fuv_4;
        fr_2 = (length((_e1973 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
        let _e1977 = fr_2;
        let _e1980 = unnamed_1.B_P[18i];
        fo_1 = exp(-(pow((_e1977 / (0.35f + (0.65f * _e1980))), 2f)));
        let _e1987 = lin;
        fl = pow(max(_e1987, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
        let _e1990 = lin;
        let _e1993 = unnamed_1.B_P[17i];
        let _e1995 = fo_1;
        let _e2000 = fl;
        let _e2003 = unnamed_1.B_P[17i];
        let _e2005 = fo_1;
        lin = ((_e1990 * (1f - ((0.8f * _e1993) * (1f - _e1995)))) + (_e2000 * ((2.3f * _e2003) * _e2005)));
        let _e2009 = lin0_;
        let _e2010 = lin;
        let _e2013 = unnamed_1.B_P[19i];
        lin = mix(_e2009, _e2010, vec3(_e2013));
    }
    let _e2018 = unnamed_1.B_P[29i];
    if (_e2018 > 0f) {
        let _e2020 = fuv_4;
        param_549 = _e2020;
        let _e2021 = outSize_7;
        param_550 = _e2021;
        let _e2022 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_549), (&param_550));
        let _e2025 = unnamed_1.B_P[34i];
        let _e2027 = lin;
        lin = (_e2027 + (_e2022 * _e2025));
    }
    let _e2031 = unnamed_1.B_P[17i];
    let _e2034 = unnamed_1.B_P[19i];
    let _e2038 = unnamed_1.B_P[0i];
    let _e2044 = unnamed_1.B_P[29i];
    let _e2048 = unnamed_1.B_P[34i];
    let _e2053 = unnamed_1.B_P[26i];
    let _e2057 = unnamed_1.B_P[28i];
    let _e2062 = unnamed_1.B_P[20i];
    let _e2066 = unnamed_1.B_P[22i];
    let _e2071 = unnamed_1.B_P[23i];
    let _e2075 = unnamed_1.B_P[25i];
    risk = clamp(((((((_e2031 * _e2034) + (0.35f * max(_e2038, 0f))) + ((0.5f * _e2044) * _e2048)) + ((0.4f * _e2053) * _e2057)) + ((0.3f * _e2062) * _e2066)) + ((0.25f * _e2071) * _e2075)), 0f, 1f);
    let _e2079 = risk;
    if (_e2079 > 0f) {
        let _e2081 = risk;
        let _e2084 = lin;
        param_551 = _e2084;
        param_552 = (1f - (0.45f * _e2081));
        let _e2085 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_551), (&param_552));
        lin = _e2085;
    }
    let _e2086 = lin;
    param_553 = _e2086;
    let _e2087 = toSrgb22_u0028_vf3_u003b((&param_553));
    c_20 = _e2087;
    let _e2090 = unnamed_1.B_P[4i];
    wp = (1f - (_e2090 * 0.2f));
    let _e2095 = unnamed_1.B_P[5i];
    bp = (-(_e2095) * 0.1f);
    let _e2098 = c_20;
    let _e2099 = bp;
    let _e2102 = wp;
    let _e2103 = bp;
    c_20 = ((_e2098 - vec3(_e2099)) / vec3((_e2102 - _e2103)));
    let _e2107 = c_20;
    l_9 = dot(_e2107, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2109 = l_9;
    sm_1 = pow(clamp((1f - _e2109), 0f, 1f), 2f);
    let _e2113 = l_9;
    hm = pow(clamp(_e2113, 0f, 1f), 2f);
    let _e2118 = unnamed_1.B_P[3i];
    let _e2120 = sm_1;
    let _e2122 = c_20;
    c_20 = (_e2122 + vec3(((_e2118 * 0.3f) * _e2120)));
    let _e2127 = unnamed_1.B_P[2i];
    let _e2129 = hm;
    let _e2131 = c_20;
    c_20 = (_e2131 + vec3(((_e2127 * 0.3f) * _e2129)));
    let _e2134 = c_20;
    c_20 = max(_e2134, vec3<f32>(0f, 0f, 0f));
    let _e2138 = unnamed_5.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2138, 0.25f, 0.7f), 0.6f);
    let _e2141 = c_20;
    cc_3 = clamp(_e2141, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2143 = cc_3;
    let _e2145 = pv;
    let _e2148 = cc_3;
    let _e2149 = pv;
    let _e2153 = pv;
    let _e2159 = pv;
    let _e2161 = cc_3;
    param_554 = _e2161;
    param_555 = vec3(_e2159);
    let _e2162 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_554), (&param_555));
    param_556 = vec3<f32>(0f, 0f, 0f);
    param_557 = vec3<f32>(1f, 1f, 1f);
    param_558 = _e2162;
    let _e2163 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_556), (&param_557), (&param_558));
    tt_5 = mix(((_e2143 * 0.5f) / vec3(_e2145)), (vec3(0.5f) + (((_e2148 - vec3(_e2149)) * 0.5f) / vec3((1f - _e2153)))), _e2163);
    let _e2165 = tt_5;
    let _e2166 = tt_5;
    let _e2168 = tt_5;
    ss = ((_e2165 * _e2166) * (vec3(3f) - (_e2168 * 2f)));
    let _e2173 = ss;
    let _e2175 = pv;
    let _e2177 = pv;
    let _e2178 = ss;
    let _e2182 = pv;
    let _e2187 = ss;
    param_559 = _e2187;
    param_560 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2188 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_559), (&param_560));
    param_561 = vec3<f32>(0f, 0f, 0f);
    param_562 = vec3<f32>(1f, 1f, 1f);
    param_563 = _e2188;
    let _e2189 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_561), (&param_562), (&param_563));
    sc_4 = mix(((_e2173 * 2f) * _e2175), (vec3(_e2177) + (((_e2178 - vec3(0.5f)) * 2f) * (1f - _e2182))), _e2189);
    let _e2191 = c_20;
    let _e2192 = sc_4;
    let _e2195 = unnamed_1.B_P[1i];
    c_20 = mix(_e2191, _e2192, vec3(clamp(_e2195, 0f, 1f)));
    let _e2201 = unnamed_1.B_P[1i];
    if (_e2201 < 0f) {
        let _e2203 = c_20;
        let _e2204 = pv;
        let _e2208 = pv;
        let _e2209 = pv;
        w_4 = (vec3(1f) - clamp((abs((_e2203 - vec3(_e2204))) / vec3(max(_e2208, (1f - _e2209)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2217 = c_20;
        let _e2218 = pv;
        let _e2222 = unnamed_1.B_P[1i];
        let _e2225 = w_4;
        c_20 = mix(_e2217, vec3(_e2218), (_e2225 * (-(_e2222) * 0.5f)));
    }
    let _e2230 = unnamed_1.B_P[15i];
    if (_e2230 > 0f) {
        let _e2234 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e2234, 0.7f)));
        let _e2238 = c_20;
        let _e2239 = kn;
        over = max((_e2238 - vec3(_e2239)), vec3<f32>(0f, 0f, 0f));
        let _e2243 = c_20;
        let _e2244 = over;
        let _e2246 = kn;
        let _e2248 = over;
        let _e2249 = kn;
        c_20 = ((_e2243 - _e2244) + (tanh((_e2248 / vec3((1f - _e2249)))) * (1f - _e2246)));
    }
    let _e2258 = unnamed_1.B_P[14i];
    if (_e2258 > 0f) {
        let _e2262 = unnamed_1.B_P[14i];
        let _e2265 = unnamed_5.B_X.imgBlack;
        fd = (_e2262 * clamp((1f - (_e2265 / 0.14f)), 0.3f, 1f));
        let _e2272 = unnamed_1.B_P[74i];
        param_564 = (_e2272 / 360f);
        let _e2274 = hue2rgb_u0028_f1_u003b((&param_564));
        let _e2278 = unnamed_1.B_P[75i];
        fog = mix(vec3<f32>(1f, 1f, 1f), (_e2274 * 1.15f), vec3((clamp(_e2278, 0f, 1f) * 0.8f)));
        let _e2283 = c_20;
        let _e2284 = fd;
        let _e2288 = fd;
        let _e2290 = c_20;
        let _e2296 = fog;
        c_20 = ((_e2283 * (1f - (_e2284 * 0.04f))) + ((pow(clamp((vec3(1f) - _e2290), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e2288 * 0.17f)) * _e2296));
    }
    let _e2299 = c_20;
    g0_ = dot(_e2299, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2302 = c_20[0u];
    let _e2304 = c_20[1u];
    let _e2306 = c_20[2u];
    let _e2310 = c_20[0u];
    let _e2312 = c_20[1u];
    let _e2314 = c_20[2u];
    satM = (max(_e2302, max(_e2304, _e2306)) - min(_e2310, min(_e2312, _e2314)));
    let _e2320 = unnamed_1.B_P[10i];
    let _e2324 = unnamed_1.B_P[11i];
    let _e2325 = satM;
    k_11 = ((1f + _e2320) * (1f + (_e2324 * (1f - clamp((_e2325 * 1.5f), 0f, 1f)))));
    let _e2332 = k_11;
    dk_2 = (_e2332 - 1f);
    let _e2334 = dk_2;
    if (_e2334 > 0f) {
        let _e2336 = g0_;
        let _e2340 = g0_;
        let _e2345 = dk_2;
        dk_2 = (_e2345 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2336))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2340)))));
    }
    let _e2347 = dk_2;
    k_11 = (1f + _e2347);
    let _e2349 = g0_;
    let _e2351 = c_20;
    let _e2352 = k_11;
    c_20 = max(mix(vec3(_e2349), _e2351, vec3(_e2352)), vec3<f32>(0f, 0f, 0f));
    let _e2358 = unnamed_1.B_P[17i];
    if (_e2358 > 0f) {
        let _e2360 = c_20;
        gl2_1 = dot(_e2360, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2362 = c_20;
        let _e2363 = gl2_1;
        let _e2365 = gl2_1;
        let _e2370 = unnamed_1.B_P[17i];
        let _e2374 = unnamed_1.B_P[19i];
        c_20 = mix(_e2362, vec3(_e2363), vec3((((smoothstep(0.7f, 1.05f, _e2365) * 0.55f) * _e2370) * _e2374)));
    }
    let _e2380 = unnamed_5.B_X.r2_;
    if (_e2380 > 0.5f) {
        let _e2382 = uv_10;
        let _e2383 = textureSampleLevel(T_maskT, sLin, _e2382, 0f);
        local_30 = _e2383.z;
    } else {
        local_30 = 0f;
    }
    let _e2385 = c_20;
    param_565 = _e2385;
    let _e2386 = uv_10;
    param_566 = _e2386;
    let _e2389 = unnamed_5.B_X.skinGain;
    param_567 = _e2389;
    let _e2390 = size_3;
    param_568 = _e2390;
    let _e2393 = unnamed_5.B_X.blurScale;
    param_569 = _e2393;
    let _e2396 = unnamed_5.B_X.r2_;
    param_570 = _e2396;
    let _e2397 = local_30;
    param_571 = _e2397;
    let _e2398 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_565), (&param_566), (&param_567), (&param_568), (&param_569), (&param_570), (&param_571));
    c_20 = _e2398;
    let _e2401 = unnamed_5.B_X.hslAny;
    if (_e2401 > 0.5f) {
        let _e2403 = c_20;
        param_572 = clamp(_e2403, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2405 = rgb2hsv_u0028_vf3_u003b((&param_572));
        hsv = _e2405;
        let _e2407 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2407);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e2410 = hsv[0u];
        param_573 = _e2410;
        param_574 = 0f;
        let _e2413 = unnamed_1.B_P[90i];
        param_575 = _e2413;
        let _e2416 = unnamed_1.B_P[98i];
        param_576 = _e2416;
        let _e2419 = unnamed_1.B_P[106i];
        param_577 = _e2419;
        let _e2420 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_573), (&param_574), (&param_575), (&param_576), (&param_577));
        let _e2421 = d_2;
        d_2 = (_e2421 + _e2420);
        let _e2424 = hsv[0u];
        param_578 = _e2424;
        param_579 = 30f;
        let _e2427 = unnamed_1.B_P[91i];
        param_580 = _e2427;
        let _e2430 = unnamed_1.B_P[99i];
        param_581 = _e2430;
        let _e2433 = unnamed_1.B_P[107i];
        param_582 = _e2433;
        let _e2434 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_578), (&param_579), (&param_580), (&param_581), (&param_582));
        let _e2435 = d_2;
        d_2 = (_e2435 + _e2434);
        let _e2438 = hsv[0u];
        param_583 = _e2438;
        param_584 = 60f;
        let _e2441 = unnamed_1.B_P[92i];
        param_585 = _e2441;
        let _e2444 = unnamed_1.B_P[100i];
        param_586 = _e2444;
        let _e2447 = unnamed_1.B_P[108i];
        param_587 = _e2447;
        let _e2448 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_583), (&param_584), (&param_585), (&param_586), (&param_587));
        let _e2449 = d_2;
        d_2 = (_e2449 + _e2448);
        let _e2452 = hsv[0u];
        param_588 = _e2452;
        param_589 = 120f;
        let _e2455 = unnamed_1.B_P[93i];
        param_590 = _e2455;
        let _e2458 = unnamed_1.B_P[101i];
        param_591 = _e2458;
        let _e2461 = unnamed_1.B_P[109i];
        param_592 = _e2461;
        let _e2462 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_588), (&param_589), (&param_590), (&param_591), (&param_592));
        let _e2463 = d_2;
        d_2 = (_e2463 + _e2462);
        let _e2466 = hsv[0u];
        param_593 = _e2466;
        param_594 = 180f;
        let _e2469 = unnamed_1.B_P[94i];
        param_595 = _e2469;
        let _e2472 = unnamed_1.B_P[102i];
        param_596 = _e2472;
        let _e2475 = unnamed_1.B_P[110i];
        param_597 = _e2475;
        let _e2476 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_593), (&param_594), (&param_595), (&param_596), (&param_597));
        let _e2477 = d_2;
        d_2 = (_e2477 + _e2476);
        let _e2480 = hsv[0u];
        param_598 = _e2480;
        param_599 = 240f;
        let _e2483 = unnamed_1.B_P[95i];
        param_600 = _e2483;
        let _e2486 = unnamed_1.B_P[103i];
        param_601 = _e2486;
        let _e2489 = unnamed_1.B_P[111i];
        param_602 = _e2489;
        let _e2490 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_598), (&param_599), (&param_600), (&param_601), (&param_602));
        let _e2491 = d_2;
        d_2 = (_e2491 + _e2490);
        let _e2494 = hsv[0u];
        param_603 = _e2494;
        param_604 = 280f;
        let _e2497 = unnamed_1.B_P[96i];
        param_605 = _e2497;
        let _e2500 = unnamed_1.B_P[104i];
        param_606 = _e2500;
        let _e2503 = unnamed_1.B_P[112i];
        param_607 = _e2503;
        let _e2504 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_603), (&param_604), (&param_605), (&param_606), (&param_607));
        let _e2505 = d_2;
        d_2 = (_e2505 + _e2504);
        let _e2508 = hsv[0u];
        param_608 = _e2508;
        param_609 = 320f;
        let _e2511 = unnamed_1.B_P[97i];
        param_610 = _e2511;
        let _e2514 = unnamed_1.B_P[105i];
        param_611 = _e2514;
        let _e2517 = unnamed_1.B_P[113i];
        param_612 = _e2517;
        let _e2518 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_608), (&param_609), (&param_610), (&param_611), (&param_612));
        let _e2519 = d_2;
        d_2 = (_e2519 + _e2518);
        let _e2522 = hsv[0u];
        let _e2524 = d_2[0u];
        let _e2525 = sw_2;
        hsv[0u] = fract((_e2522 + (((_e2524 * _e2525) * 30f) / 360f)));
        let _e2533 = hsv[1u];
        let _e2535 = d_2[1u];
        let _e2536 = sw_2;
        hsv[1u] = clamp((_e2533 * (1f + (_e2535 * _e2536))), 0f, 1f);
        let _e2543 = hsv[2u];
        let _e2545 = d_2[2u];
        let _e2546 = sw_2;
        hsv[2u] = clamp((_e2543 * (1f + ((_e2545 * _e2546) * 0.5f))), 0f, 1f);
        let _e2553 = hsv;
        param_613 = _e2553;
        let _e2554 = hsv2rgb_u0028_vf3_u003b((&param_613));
        c_20 = _e2554;
    }
    let _e2557 = unnamed_1.B_P[75i];
    let _e2558 = (_e2557 > 0f);
    phi_9969_ = _e2558;
    if !(_e2558) {
        let _e2562 = unnamed_1.B_P[77i];
        phi_9969_ = (_e2562 > 0f);
    }
    let _e2565 = phi_9969_;
    phi_9977_ = _e2565;
    if !(_e2565) {
        let _e2569 = unnamed_1.B_P[79i];
        phi_9977_ = (_e2569 > 0f);
    }
    let _e2572 = phi_9977_;
    if _e2572 {
        let _e2573 = c_20;
        c_20 = max(_e2573, vec3<f32>(0f, 0f, 0f));
        let _e2575 = c_20;
        lq = dot(clamp(_e2575, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2578 = lq;
        shM = pow(clamp((1f - _e2578), 0f, 1f), 1.4f);
        let _e2582 = lq;
        hiM = pow(clamp(_e2582, 0f, 1f), 1.4f);
        let _e2585 = lq;
        mdM = (1f - abs(((2f * _e2585) - 1f)));
        let _e2590 = mdM;
        let _e2591 = mdM;
        let _e2593 = mdM;
        mdM = ((_e2590 * _e2591) * (3f - (2f * _e2593)));
        let _e2599 = unnamed_1.B_P[74i];
        param_614 = (_e2599 / 360f);
        let _e2601 = hue2rgb_u0028_f1_u003b((&param_614));
        sc3_ = _e2601;
        let _e2604 = unnamed_1.B_P[76i];
        param_615 = (_e2604 / 360f);
        let _e2606 = hue2rgb_u0028_f1_u003b((&param_615));
        hc3_ = _e2606;
        let _e2609 = unnamed_1.B_P[78i];
        param_616 = (_e2609 / 360f);
        let _e2611 = hue2rgb_u0028_f1_u003b((&param_616));
        mc3_ = _e2611;
        let _e2612 = c_20;
        let _e2613 = sc3_;
        let _e2618 = unnamed_1.B_P[75i];
        let _e2620 = shM;
        let _e2627 = hc3_;
        let _e2632 = unnamed_1.B_P[77i];
        let _e2634 = hiM;
        let _e2641 = mc3_;
        let _e2646 = unnamed_1.B_P[79i];
        let _e2648 = mdM;
        ct = (((_e2612 * (vec3(1f) + ((_e2613 - vec3(1f)) * min(((_e2618 * 0.9f) * _e2620), 1f)))) * (vec3(1f) + ((_e2627 - vec3(1f)) * min(((_e2632 * 0.4f) * _e2634), 1f)))) * (vec3(1f) + ((_e2641 - vec3(1f)) * min(((_e2646 * 0.7f) * _e2648), 1f))));
        let _e2655 = ct;
        let _e2656 = c_20;
        let _e2658 = ct;
        c_20 = (_e2655 * min((dot(_e2656, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2658, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2666 = unnamed_5.B_X.capOn;
    if (_e2666 > 0.5f) {
        let _e2668 = org;
        lo_1 = dot(_e2668, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2670 = c_20;
        lc_2 = dot(_e2670, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2672 = c_20;
        let _e2673 = lc_2;
        cn3_ = (_e2672 - vec3(_e2673));
        let _e2676 = org;
        let _e2677 = lo_1;
        co_1 = length((_e2676 - vec3(_e2677)));
        let _e2681 = cn3_;
        cn = length(_e2681);
        let _e2683 = cn;
        if (_e2683 > 0.0001f) {
            let _e2685 = lc_2;
            lq_1 = clamp(_e2685, 0f, 1f);
            let _e2687 = lq_1;
            let _e2690 = lq_1;
            let _e2696 = unnamed_5.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2687)) * clamp((_e2690 / 0.4f), 0.2f, 1f)) * _e2696);
            let _e2698 = co_1;
            let _e2701 = unnamed_5.B_X.capY;
            let _e2703 = budget;
            allow = ((_e2698 * _e2701) + _e2703);
            let _e2705 = cn;
            let _e2706 = allow;
            xq = (_e2705 / _e2706);
            let _e2708 = xq;
            if (_e2708 < 0.7f) {
                let _e2710 = xq;
                local_31 = _e2710;
            } else {
                let _e2711 = xq;
                local_31 = (0.7f + (0.3f * tanh(((_e2711 - 0.7f) / 0.3f))));
            }
            let _e2717 = local_31;
            yq = _e2717;
            let _e2718 = lc_2;
            let _e2719 = cn3_;
            let _e2720 = yq;
            let _e2721 = allow;
            let _e2723 = cn;
            c_20 = (vec3(_e2718) + (_e2719 * ((_e2720 * _e2721) / _e2723)));
        }
    }
    let _e2730 = unnamed_5.B_X.curveOn;
    if (_e2730 > 0.5f) {
        let _e2732 = c_20;
        q_9 = clamp(_e2732, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2735 = q_9[0u];
        param_617 = _e2735;
        let _e2736 = tbl_u0028_f1_u003b((&param_617));
        param_618 = 256i;
        let _e2738 = q_9[1u];
        param_619 = _e2738;
        let _e2739 = tbl_1_u0028_i1_u003b_f1_u003b((&param_618), (&param_619));
        param_620 = 512i;
        let _e2741 = q_9[2u];
        param_621 = _e2741;
        let _e2742 = tbl_1_u0028_i1_u003b_f1_u003b((&param_620), (&param_621));
        c_20 = vec3<f32>(_e2736, _e2739, _e2742);
    }
    let _e2744 = fuv_4;
    r_7 = (length((_e2744 - vec2(0.5f))) * 1.4142f);
    let _e2751 = unnamed_1.B_P[16i];
    let _e2753 = r_7;
    let _e2757 = c_20;
    c_20 = (_e2757 * (1f + ((_e2751 * 0.8f) * smoothstep(0.25f, 1f, _e2753))));
    let _e2761 = unnamed_1.B_P[35i];
    if (_e2761 > 0f) {
        let _e2764 = fuv_4[0u];
        let _e2766 = fuv_4[1u];
        let _e2769 = outSize_7;
        let _e2772 = outSize_7[0u];
        let _e2774 = outSize_7[1u];
        dq = ((vec2<f32>(_e2764, (1f - _e2766)) * _e2769) / vec2(max(_e2772, _e2774)));
        let _e2778 = dq;
        let _e2781 = unnamed_5.B_X.dustLod;
        let _e2782 = textureSampleLevel(T_dustT, sDust, _e2778, _e2781);
        D_2 = _e2782;
        let _e2785 = unnamed_1.B_P[35i];
        w1_3 = smoothstep(0f, 0.5f, _e2785);
        let _e2789 = unnamed_1.B_P[35i];
        w2_1 = smoothstep(0.3f, 1f, _e2789);
        let _e2792 = D_2[0u];
        let _e2793 = w1_3;
        let _e2796 = D_2[1u];
        let _e2797 = w2_1;
        lt_1 = clamp(((_e2792 * _e2793) + (_e2796 * _e2797)), 0f, 1f);
        let _e2802 = D_2[2u];
        let _e2803 = w1_3;
        let _e2806 = D_2[3u];
        let _e2807 = w2_1;
        dkk = clamp(((_e2802 * _e2803) + (_e2806 * _e2807)), 0f, 1f);
        let _e2811 = c_20;
        let _e2812 = lt_1;
        let _e2815 = unnamed_1.B_P[35i];
        let _e2821 = unnamed_1.B_P[36i];
        c_20 = mix(_e2811, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2812 * (0.3f + (0.55f * _e2815))) * _e2821)));
        let _e2825 = dkk;
        let _e2828 = unnamed_1.B_P[35i];
        let _e2834 = unnamed_1.B_P[36i];
        let _e2837 = c_20;
        c_20 = (_e2837 * (1f - ((_e2825 * (0.3f + (0.45f * _e2828))) * _e2834)));
    }
    let _e2842 = unnamed_2.B_LY[0i][0u];
    if (_e2842 > 0.5f) {
        let _e2844 = c_20;
        param_622 = _e2844;
        let _e2845 = fuv_4;
        param_623 = _e2845;
        param_624 = 1i;
        let _e2846 = outSize_7;
        param_625 = _e2846;
        let _e2849 = unnamed_5.B_X.dustLod;
        param_626 = _e2849;
        let _e2850 = pmV;
        param_627 = _e2850;
        let _e2851 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_622), (&param_623), (&param_624), (&param_625), (&param_626), (&param_627));
        c_20 = _e2851;
    }
    let _e2854 = unnamed_5.B_X.r4_;
    if (_e2854 > 0.5f) {
        let _e2856 = org;
        let _e2857 = org;
        co_2 = (_e2856 - vec3(dot(_e2857, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2861 = c_20;
        cf_1 = clamp(_e2861, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2863 = cf_1;
        let _e2865 = cf_1;
        cf_1 = (_e2865 - vec3(dot(_e2863, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2868 = cf_1;
        let _e2869 = co_2;
        let _e2871 = co_2;
        let _e2872 = co_2;
        keep = clamp((dot(_e2868, _e2869) / max(dot(_e2871, _e2872), 0.0001f)), 0f, 1f);
        let _e2877 = keep;
        let _e2880 = unnamed_5.B_X.r0_;
        let _e2886 = unnamed_1.B_P[23i];
        let _e2889 = unnamed_1.B_P[25i];
        let _e2894 = wide;
        wide = (_e2894 * ((_e2877 * select(1f, 0f, (_e2880 > 0.5f))) * (1f - clamp((_e2886 * _e2889), 0f, 1f))));
    }
    let _e2898 = unnamed_1.B_P[40i];
    if (_e2898 > 0f) {
        let _e2900 = c_20;
        cg = clamp(_e2900, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2902 = cg;
        lum_1 = dot(_e2902, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2904 = dU;
        let _e2905 = outSize_7;
        let _e2910 = unnamed_5.B_X.grainScale;
        posFull = ((_e2904 + (_e2905 * 0.5f)) * _e2910);
        let _e2912 = posFull;
        param_628 = (_e2912 / vec2(1024f));
        let _e2917 = unnamed_5.B_X.grainLod;
        param_629 = _e2917;
        let _e2918 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_628), (&param_629));
        gt = _e2918;
        let _e2920 = gt[0u];
        g3_ = vec3(_e2920);
        let _e2924 = unnamed_1.B_P[43i];
        if (_e2924 > 0f) {
            let _e2928 = unnamed_1.B_P[43i];
            let _e2932 = gt[0u];
            let _e2937 = unnamed_1.B_P[43i];
            let _e2939 = gt;
            g3_ = ((vec3(_e2932) * sqrt((1f - _e2928))) + (_e2939.yzw * sqrt(_e2937)));
        }
        let _e2943 = lum_1;
        param_630 = _e2943;
        let _e2944 = grainCurve_u0028_f1_u003b((&param_630));
        let _e2947 = cg[0u];
        param_631 = _e2947;
        let _e2948 = grainCurve_u0028_f1_u003b((&param_631));
        let _e2950 = cg[1u];
        param_632 = _e2950;
        let _e2951 = grainCurve_u0028_f1_u003b((&param_632));
        let _e2953 = cg[2u];
        param_633 = _e2953;
        let _e2954 = grainCurve_u0028_f1_u003b((&param_633));
        curve = mix(vec3(_e2944), vec3<f32>(_e2948, _e2951, _e2954), vec3(0.85f));
        let _e2960 = unnamed_5.B_X.refLong;
        ampL = clamp(pow((_e2960 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2964 = g3_;
        let _e2965 = curve;
        let _e2969 = unnamed_1.B_P[40i];
        let _e2971 = ampL;
        let _e2975 = unnamed_5.B_X.grainGain;
        let _e2977 = lum_1;
        param_634 = _e2977;
        let _e2980 = unnamed_1.B_P[47i];
        param_635 = _e2980;
        let _e2983 = unnamed_1.B_P[48i];
        param_636 = _e2983;
        let _e2986 = unnamed_1.B_P[49i];
        param_637 = _e2986;
        let _e2987 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_634), (&param_635), (&param_636), (&param_637));
        let _e2990 = c_20;
        c_20 = (_e2990 + ((_e2964 * _e2965) * ((((_e2969 * 0.117f) * _e2971) * _e2975) * _e2987)));
    }
    let _e2994 = unnamed_1.B_P[71i];
    if (_e2994 > 0f) {
        let _e2996 = c_20;
        cg_1 = clamp(_e2996, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2998 = cg_1;
        lum_2 = dot(_e2998, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3000 = dU;
        let _e3001 = outSize_7;
        let _e3006 = unnamed_5.B_X.grainScale;
        posFull_1 = ((_e3000 + (_e3001 * 0.5f)) * _e3006);
        let _e3008 = posFull_1;
        param_638 = (_e3008 / vec2(1024f));
        let _e3013 = unnamed_5.B_X.dzGrainLod;
        param_639 = _e3013;
        let _e3014 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_638), (&param_639));
        gt_1 = _e3014;
        let _e3017 = unnamed_1.B_P[73i];
        if (_e3017 < 0.5f) {
            local_32 = 2f;
        } else {
            let _e3021 = unnamed_1.B_P[73i];
            local_32 = floor((_e3021 + 0.5f));
        }
        let _e3024 = local_32;
        gmode = _e3024;
        let _e3025 = gmode;
        colAmt = select(0.017f, 0.25f, (_e3025 > 3.5f));
        let _e3028 = gmode;
        if (_e3028 < 1.5f) {
            local_33 = 0.8f;
        } else {
            let _e3030 = gmode;
            let _e3032 = gmode;
            local_33 = select(1f, 1.6f, ((_e3030 > 2.5f) && (_e3032 < 3.5f)));
        }
        let _e3036 = local_33;
        amul = _e3036;
        let _e3037 = colAmt;
        let _e3041 = gt_1[0u];
        let _e3044 = colAmt;
        let _e3046 = gt_1;
        g3_1 = ((vec3(_e3041) * sqrt((1f - _e3037))) + (_e3046.yzw * sqrt(_e3044)));
        let _e3050 = lum_2;
        let _e3054 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e3050))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e3054))));
        let _e3059 = g3_1;
        let _e3062 = unnamed_1.B_P[71i];
        let _e3064 = amul;
        let _e3068 = unnamed_5.B_X.dzGrainGain;
        let _e3070 = tw_3;
        let _e3073 = c_20;
        c_20 = (_e3073 + (_e3059 * ((((_e3062 * 0.085f) * _e3064) * _e3068) * _e3070)));
    }
    let _e3075 = c_20;
    res = clamp(_e3075, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3077 = frL;
    frC = clamp(_e3077.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e3082 = unnamed_5.B_X.hdr;
    if (_e3082 < 0.5f) {
        let _e3084 = wide;
        let _e3085 = res;
        res = (_e3085 + _e3084);
        let _e3088 = fg.on;
        if _e3088 {
            let _e3089 = res;
            let _e3090 = frC;
            let _e3092 = frL[3u];
            res = mix(_e3089, _e3090, vec3(_e3092));
        }
        let _e3095 = gid;
        let _e3098 = unnamed.TILE;
        let _e3102 = res;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e3095) - bitcast<vec2<i32>>(_e3098.xy)), vec4<f32>(_e3102.x, _e3102.y, _e3102.z, 1f));
    }
    let _e3109 = unnamed_5.B_X.hdr;
    if (_e3109 > 0.5f) {
        let _e3112 = res[0u];
        param_640 = _e3112;
        let _e3113 = pcurve_u0028_f1_u003b((&param_640));
        param_641 = 21i;
        let _e3115 = res[1u];
        param_642 = _e3115;
        let _e3116 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_641), (&param_642));
        param_643 = 42i;
        let _e3118 = res[2u];
        param_644 = _e3118;
        let _e3119 = pcurve_1_u0028_i1_u003b_f1_u003b((&param_643), (&param_644));
        pcf = vec3<f32>(_e3113, _e3116, _e3119);
        let _e3122 = res[0u];
        param_645 = _e3122;
        let _e3123 = pcurve_2_u0028_f1_u003b((&param_645));
        let _e3125 = res[1u];
        param_646 = _e3125;
        let _e3126 = pcurve_2_u0028_f1_u003b((&param_646));
        let _e3128 = res[2u];
        param_647 = _e3128;
        let _e3129 = pcurve_2_u0028_f1_u003b((&param_647));
        pcn = vec3<f32>(_e3123, _e3126, _e3129);
        let _e3131 = pcn;
        let _e3132 = pcf;
        let _e3135 = unnamed_5.B_X.lutAmt;
        pc = mix(_e3131, _e3132, vec3(clamp(_e3135, 0f, 1f)));
        let _e3139 = res;
        let _e3142 = unnamed_5.B_X.bodyK;
        let _e3143 = pc;
        let _e3144 = res;
        b_6 = (_e3139 + ((_e3143 - _e3144) * _e3142));
        let _e3148 = res;
        param_648 = _e3148;
        let _e3149 = s2l_u0028_vf3_u003b((&param_648));
        y_6 = dot(_e3149, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e3151 = y_6;
        param_649 = _e3151;
        let _e3152 = l2s1_u0028_f1_u003b((&param_649));
        e_10 = _e3152;
        let _e3153 = e_10;
        let _e3156 = unnamed_5.B_X.bodyK;
        let _e3157 = e_10;
        param_650 = _e3157;
        let _e3158 = tcv_u0028_f1_u003b((&param_650));
        let _e3159 = e_10;
        e2_1 = (_e3153 + (_e3156 * (_e3158 - _e3159)));
        let _e3165 = unnamed_5.B_X.bodyK;
        let _e3169 = unnamed_5.B_X.hdrAmt;
        let _e3171 = y_6;
        let _e3176 = unnamed_5.B_X.bodyK;
        let _e3178 = e2_1;
        param_651 = _e3178;
        let _e3179 = gsh_u0028_f1_u003b((&param_651));
        gn = ((((1f - _e3165) * _e3169) * smoothstep(0.3f, 1f, _e3171)) + ((_e3176 * 1.3f) * _e3179));
        let _e3183 = wide0_[0u];
        let _e3185 = wide0_[1u];
        let _e3187 = wide0_[2u];
        lit_1 = smoothstep(0.955f, 0.995f, max(_e3183, max(_e3185, _e3187)));
        let _e3191 = gn;
        let _e3193 = gn;
        let _e3196 = lit_1;
        let _e3201 = unnamed_5.B_X.r6_;
        gn = ((min(_e3191, 0.5f) + (max((_e3193 - 0.5f), 0f) * _e3196)) * (1f - _e3201));
        let _e3204 = b_6;
        let _e3206 = wide;
        b_6 = (clamp(_e3204, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + _e3206);
        let _e3208 = b_6;
        param_652 = _e3208;
        let _e3209 = s2lx_u0028_vf3_u003b((&param_652));
        let _e3210 = gn;
        hdr = (_e3209 * exp2(_e3210));
        let _e3214 = fg.on;
        if _e3214 {
            let _e3215 = b_6;
            let _e3216 = frC;
            let _e3218 = frL[3u];
            b_6 = mix(_e3215, _e3216, vec3(_e3218));
            let _e3221 = hdr;
            let _e3222 = frC;
            param_653 = _e3222;
            let _e3223 = s2l_u0028_vf3_u003b((&param_653));
            let _e3225 = frL[3u];
            hdr = mix(_e3221, _e3223, vec3(_e3225));
        }
        let _e3230 = unnamed_5.B_X.r5_;
        if (_e3230 > 0.5f) {
            let _e3232 = b_6;
            param_654 = _e3232;
            let _e3233 = srgb2p3_u0028_vf3_u003b((&param_654));
            b_6 = _e3233;
        }
        let _e3234 = gid;
        let _e3237 = unnamed.TILE;
        let _e3241 = b_6;
        textureStore(T_outBase, (bitcast<vec2<i32>>(_e3234) - bitcast<vec2<i32>>(_e3237.xy)), vec4<f32>(_e3241.x, _e3241.y, _e3241.z, 1f));
        let _e3246 = gid;
        let _e3249 = unnamed.TILE;
        let _e3253 = hdr;
        textureStore(T_outHDR, (bitcast<vec2<i32>>(_e3246) - bitcast<vec2<i32>>(_e3249.xy)), vec4<f32>(_e3253.x, _e3253.y, _e3253.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
