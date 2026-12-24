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

struct BB3_ {
    B_LY: array<vec4<f32>>,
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
@group(1) @binding(2)
var<storage> unnamed_2: BB2_;
@group(0) @binding(6)
var T_grainT: texture_2d<f32>;
@group(2) @binding(3)
var sGrain: sampler;
@group(1) @binding(15)
var<storage> unnamed_3: Tablas;
@group(0) @binding(8)
var T_dzGrainT: texture_2d<f32>;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(1)
var<storage> unnamed_4: BB1_;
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
var<storage> unnamed_5: BB3_;
@group(1) @binding(4)
var<storage> unnamed_6: BB4_;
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
    let _e470 = (*a);
    let _e471 = (*b);
    let _e472 = (*c);
    return select(_e470, _e471, _e472);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e469 = (*a_1);
    let _e470 = (*b_1);
    return (_e469 >= _e470);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e477 = (*uv);
    let _e478 = (*cell);
    f = (_e477 - _e478);
    let _e480 = (*cell);
    let _e482 = (*cell);
    let _e484 = (*cell);
    let _e486 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e480, vec2<f32>(127.1f, 311.7f)), dot(_e482, vec2<f32>(269.5f, 183.3f)), dot(_e484, vec2<f32>(419.2f, 371.9f)), dot(_e486, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e492 = f;
    let _e493 = f;
    let _e496 = h;
    param = _e496.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e498 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e498;
    let _e499 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e501 = h;
    f = (mix(_e492, (vec2(1f) - _e493), _e499) + _e501.zw);
    let _e504 = f;
    let _e505 = (*lod);
    let _e506 = textureSampleLevel(T_dzGrainT, sGrain, _e504, _e505);
    return _e506;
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

    let _e494 = (*uv_1);
    cell_1 = floor(_e494);
    let _e496 = (*uv_1);
    let _e497 = cell_1;
    f_1 = (_e496 - _e497);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e500 = f_1[0u];
    if (_e500 < 0.07f) {
        nb[0u] = -1f;
        let _e504 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e504 / 0.07f)));
    } else {
        let _e510 = f_1[0u];
        if (_e510 > 0.93f) {
            nb[0u] = 1f;
            let _e514 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e514) / 0.07f)));
        }
    }
    let _e521 = f_1[1u];
    if (_e521 < 0.07f) {
        nb[1u] = -1f;
        let _e525 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e525 / 0.07f)));
    } else {
        let _e531 = f_1[1u];
        if (_e531 > 0.93f) {
            nb[1u] = 1f;
            let _e535 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e535) / 0.07f)));
        }
    }
    let _e541 = w1_;
    let _e542 = w1_;
    let _e544 = w1_;
    w1_ = ((_e541 * _e542) * (vec2(3f) - (_e544 * 2f)));
    let _e550 = w1_[0u];
    let _e552 = w1_[1u];
    if ((_e550 + _e552) == 0f) {
        let _e555 = (*uv_1);
        param_5 = _e555;
        let _e556 = cell_1;
        param_6 = _e556;
        let _e557 = (*lod_1);
        param_7 = _e557;
        let _e558 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e558;
    }
    let _e559 = w1_;
    w0_ = (vec2(1f) - _e559);
    let _e563 = w0_[0u];
    let _e565 = w0_[1u];
    wa = (_e563 * _e565);
    let _e568 = w1_[0u];
    let _e570 = w0_[1u];
    wb = (_e568 * _e570);
    let _e573 = w0_[0u];
    let _e575 = w1_[1u];
    wc = (_e573 * _e575);
    let _e578 = w1_[0u];
    let _e580 = w1_[1u];
    wd = (_e578 * _e580);
    let _e582 = wa;
    let _e583 = (*uv_1);
    param_8 = _e583;
    let _e584 = cell_1;
    param_9 = _e584;
    let _e585 = (*lod_1);
    param_10 = _e585;
    let _e586 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e586 * _e582);
    let _e588 = wb;
    if (_e588 > 0f) {
        let _e590 = wb;
        let _e591 = cell_1;
        let _e593 = nb[0u];
        let _e596 = (*uv_1);
        param_11 = _e596;
        param_12 = (_e591 + vec2<f32>(_e593, 0f));
        let _e597 = (*lod_1);
        param_13 = _e597;
        let _e598 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e600 = r;
        r = (_e600 + (_e598 * _e590));
    }
    let _e602 = wc;
    if (_e602 > 0f) {
        let _e604 = wc;
        let _e605 = cell_1;
        let _e607 = nb[1u];
        let _e610 = (*uv_1);
        param_14 = _e610;
        param_15 = (_e605 + vec2<f32>(0f, _e607));
        let _e611 = (*lod_1);
        param_16 = _e611;
        let _e612 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e614 = r;
        r = (_e614 + (_e612 * _e604));
    }
    let _e616 = wd;
    if (_e616 > 0f) {
        let _e618 = wd;
        let _e619 = cell_1;
        let _e620 = nb;
        let _e622 = (*uv_1);
        param_17 = _e622;
        param_18 = (_e619 + _e620);
        let _e623 = (*lod_1);
        param_19 = _e623;
        let _e624 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e626 = r;
        r = (_e626 + (_e624 * _e618));
    }
    let _e628 = r;
    let _e629 = wa;
    let _e630 = wa;
    let _e632 = wb;
    let _e633 = wb;
    let _e636 = wc;
    let _e637 = wc;
    let _e640 = wd;
    let _e641 = wd;
    return (_e628 * inverseSqrt(((((_e629 * _e630) + (_e632 * _e633)) + (_e636 * _e637)) + (_e640 * _e641))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e474 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e474));
    let _e477 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e477);
    let _e479 = ws;
    let _e481 = wh;
    wm = max(((1f - _e479) - _e481), 0f);
    let _e484 = (*gs);
    let _e485 = ws;
    let _e487 = (*gm);
    let _e488 = wm;
    let _e491 = (*gh);
    let _e492 = wh;
    return (((_e484 * _e485) + (_e487 * _e488)) + (_e491 * _e492));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e470 = (*l_1);
    x = (clamp(_e470, 0f, 1f) * 32f);
    let _e473 = x;
    i = i32(min(floor(_e473), 31f));
    let _e477 = i;
    let _e480 = unnamed_3.GN[_e477];
    let _e481 = i;
    let _e485 = unnamed_3.GN[(_e481 + 1i)];
    let _e486 = x;
    let _e487 = i;
    return mix(_e480, _e485, (_e486 - f32(_e487)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<bool>;

    let _e477 = (*uv_2);
    let _e478 = (*cell_2);
    f_2 = (_e477 - _e478);
    let _e480 = (*cell_2);
    let _e482 = (*cell_2);
    let _e484 = (*cell_2);
    let _e486 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e480, vec2<f32>(127.1f, 311.7f)), dot(_e482, vec2<f32>(269.5f, 183.3f)), dot(_e484, vec2<f32>(419.2f, 371.9f)), dot(_e486, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e492 = f_2;
    let _e493 = f_2;
    let _e496 = h_1;
    param_20 = _e496.xy;
    param_21 = vec2<f32>(0.5f, 0.5f);
    let _e498 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, 0f);
    param_23 = vec2<f32>(1f, 1f);
    param_24 = _e498;
    let _e499 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_22), (&param_23), (&param_24));
    let _e501 = h_1;
    f_2 = (mix(_e492, (vec2(1f) - _e493), _e499) + _e501.zw);
    let _e504 = f_2;
    let _e505 = (*lod_2);
    let _e506 = textureSampleLevel(T_grainT, sGrain, _e504, _e505);
    return _e506;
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

    let _e494 = (*uv_3);
    cell_3 = floor(_e494);
    let _e496 = (*uv_3);
    let _e497 = cell_3;
    f_3 = (_e496 - _e497);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e500 = f_3[0u];
    if (_e500 < 0.07f) {
        nb_1[0u] = -1f;
        let _e504 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e504 / 0.07f)));
    } else {
        let _e510 = f_3[0u];
        if (_e510 > 0.93f) {
            nb_1[0u] = 1f;
            let _e514 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e514) / 0.07f)));
        }
    }
    let _e521 = f_3[1u];
    if (_e521 < 0.07f) {
        nb_1[1u] = -1f;
        let _e525 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e525 / 0.07f)));
    } else {
        let _e531 = f_3[1u];
        if (_e531 > 0.93f) {
            nb_1[1u] = 1f;
            let _e535 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e535) / 0.07f)));
        }
    }
    let _e541 = w1_1;
    let _e542 = w1_1;
    let _e544 = w1_1;
    w1_1 = ((_e541 * _e542) * (vec2(3f) - (_e544 * 2f)));
    let _e550 = w1_1[0u];
    let _e552 = w1_1[1u];
    if ((_e550 + _e552) == 0f) {
        let _e555 = (*uv_3);
        param_25 = _e555;
        let _e556 = cell_3;
        param_26 = _e556;
        let _e557 = (*lod_3);
        param_27 = _e557;
        let _e558 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
        return _e558;
    }
    let _e559 = w1_1;
    w0_1 = (vec2(1f) - _e559);
    let _e563 = w0_1[0u];
    let _e565 = w0_1[1u];
    wa_1 = (_e563 * _e565);
    let _e568 = w1_1[0u];
    let _e570 = w0_1[1u];
    wb_1 = (_e568 * _e570);
    let _e573 = w0_1[0u];
    let _e575 = w1_1[1u];
    wc_1 = (_e573 * _e575);
    let _e578 = w1_1[0u];
    let _e580 = w1_1[1u];
    wd_1 = (_e578 * _e580);
    let _e582 = wa_1;
    let _e583 = (*uv_3);
    param_28 = _e583;
    let _e584 = cell_3;
    param_29 = _e584;
    let _e585 = (*lod_3);
    param_30 = _e585;
    let _e586 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    r_1 = (_e586 * _e582);
    let _e588 = wb_1;
    if (_e588 > 0f) {
        let _e590 = wb_1;
        let _e591 = cell_3;
        let _e593 = nb_1[0u];
        let _e596 = (*uv_3);
        param_31 = _e596;
        param_32 = (_e591 + vec2<f32>(_e593, 0f));
        let _e597 = (*lod_3);
        param_33 = _e597;
        let _e598 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        let _e600 = r_1;
        r_1 = (_e600 + (_e598 * _e590));
    }
    let _e602 = wc_1;
    if (_e602 > 0f) {
        let _e604 = wc_1;
        let _e605 = cell_3;
        let _e607 = nb_1[1u];
        let _e610 = (*uv_3);
        param_34 = _e610;
        param_35 = (_e605 + vec2<f32>(0f, _e607));
        let _e611 = (*lod_3);
        param_36 = _e611;
        let _e612 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
        let _e614 = r_1;
        r_1 = (_e614 + (_e612 * _e604));
    }
    let _e616 = wd_1;
    if (_e616 > 0f) {
        let _e618 = wd_1;
        let _e619 = cell_3;
        let _e620 = nb_1;
        let _e622 = (*uv_3);
        param_37 = _e622;
        param_38 = (_e619 + _e620);
        let _e623 = (*lod_3);
        param_39 = _e623;
        let _e624 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e626 = r_1;
        r_1 = (_e626 + (_e624 * _e618));
    }
    let _e628 = r_1;
    let _e629 = wa_1;
    let _e630 = wa_1;
    let _e632 = wb_1;
    let _e633 = wb_1;
    let _e636 = wc_1;
    let _e637 = wc_1;
    let _e640 = wd_1;
    let _e641 = wd_1;
    return (_e628 * inverseSqrt(((((_e629 * _e630) + (_e632 * _e633)) + (_e636 * _e637)) + (_e640 * _e641))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e471 = (*v);
    x_1 = (clamp(_e471, 0f, 1f) * 255f);
    let _e474 = x_1;
    i_1 = i32(min(floor(_e474), 254f));
    let _e478 = (*_ix_T);
    let _e479 = i_1;
    let _e483 = unnamed_2.B_CRV[(_e478 + _e479)];
    let _e484 = (*_ix_T);
    let _e485 = i_1;
    let _e490 = unnamed_2.B_CRV[(_e484 + (_e485 + 1i))];
    let _e491 = x_1;
    let _e492 = i_1;
    return mix(_e483, _e490, (_e491 - f32(_e492)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e470 = (*v_1);
    x_2 = (clamp(_e470, 0f, 1f) * 255f);
    let _e473 = x_2;
    i_2 = i32(min(floor(_e473), 254f));
    let _e477 = i_2;
    let _e480 = unnamed_2.B_CRV[_e477];
    let _e481 = i_2;
    let _e485 = unnamed_2.B_CRV[(_e481 + 1i)];
    let _e486 = x_2;
    let _e487 = i_2;
    return mix(_e480, _e485, (_e486 - f32(_e487)));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e471 = (*c_1)[0u];
    let _e473 = K;
    let _e479 = K[3u];
    p = abs(((fract((vec3(_e471) + _e473.xyz)) * 6f) - vec3(_e479)));
    let _e484 = (*c_1)[2u];
    let _e486 = K[0u];
    let _e488 = p;
    let _e490 = K[0u];
    let _e495 = (*c_1)[1u];
    return (mix(vec3(_e486), clamp((_e488 - vec3(_e490)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e495)) * _e484);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e471 = (*h_2);
    let _e473 = (*center);
    a_2 = (((_e471 * 360f) - _e473) + 180f);
    let _e476 = a_2;
    let _e477 = a_2;
    m = (_e476 - (360f * floor((_e477 / 360f))));
    let _e482 = m;
    return abs((_e482 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_40: f32;
    var param_41: f32;

    let _e475 = (*hue);
    param_40 = _e475;
    let _e476 = (*cen);
    param_41 = _e476;
    let _e477 = hueDist_u0028_f1_u003b_f1_u003b((&param_40), (&param_41));
    w = max((1f - (_e477 / 40f)), 0f);
    let _e481 = w;
    let _e482 = w;
    let _e484 = w;
    w = ((_e481 * _e482) * (3f - (2f * _e484)));
    let _e488 = w;
    let _e489 = (*dh);
    let _e490 = (*ds);
    let _e491 = (*dl);
    return (vec3<f32>(_e489, _e490, _e491) * _e488);
}

fn rgb2hsv_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K_1: vec4<f32>;
    var p_1: vec4<f32>;
    var local: vec4<f32>;
    var q: vec4<f32>;
    var local_1: vec4<f32>;
    var d: f32;
    var e: f32;

    K_1 = vec4<f32>(0f, -0.33333334f, 0.6666667f, -1f);
    let _e476 = (*c_2)[1u];
    let _e478 = (*c_2)[2u];
    if (_e476 >= _e478) {
        let _e481 = (*c_2)[1u];
        let _e483 = (*c_2)[2u];
        let _e485 = K_1[0u];
        let _e487 = K_1[1u];
        local = vec4<f32>(_e481, _e483, _e485, _e487);
    } else {
        let _e490 = (*c_2)[2u];
        let _e492 = (*c_2)[1u];
        let _e494 = K_1[3u];
        let _e496 = K_1[2u];
        local = vec4<f32>(_e490, _e492, _e494, _e496);
    }
    let _e498 = local;
    p_1 = _e498;
    let _e500 = (*c_2)[0u];
    let _e502 = p_1[0u];
    if (_e500 >= _e502) {
        let _e505 = (*c_2)[0u];
        let _e507 = p_1[1u];
        let _e509 = p_1[2u];
        let _e511 = p_1[0u];
        local_1 = vec4<f32>(_e505, _e507, _e509, _e511);
    } else {
        let _e514 = p_1[0u];
        let _e516 = p_1[1u];
        let _e518 = p_1[3u];
        let _e520 = (*c_2)[0u];
        local_1 = vec4<f32>(_e514, _e516, _e518, _e520);
    }
    let _e522 = local_1;
    q = _e522;
    let _e524 = q[0u];
    let _e526 = q[3u];
    let _e528 = q[1u];
    d = (_e524 - min(_e526, _e528));
    e = 0.0000000001f;
    let _e532 = q[2u];
    let _e534 = q[3u];
    let _e536 = q[1u];
    let _e538 = d;
    let _e540 = e;
    let _e545 = d;
    let _e547 = q[0u];
    let _e548 = e;
    let _e552 = q[0u];
    return vec3<f32>(abs((_e532 + ((_e534 - _e536) / ((6f * _e538) + _e540)))), (_e545 / (_e547 + _e548)), _e552);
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

    let _e481 = (*rgbIn);
    rgb = clamp(_e481, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e483 = rgb;
    y = dot(_e483, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e486 = rgb[2u];
    let _e487 = y;
    let _e491 = rgb[0u];
    let _e492 = y;
    cc = vec2<f32>(((_e486 - _e487) * 0.564f), ((_e491 - _e492) * 0.713f));
    let _e496 = cc;
    let _e498 = (*skinRange);
    q_1 = ((_e496 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e498)));
    let _e502 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e502)));
    let _e507 = rgb[0u];
    let _e509 = rgb[1u];
    let _e511 = rgb[2u];
    mx = max(_e507, max(_e509, _e511));
    let _e515 = rgb[0u];
    let _e517 = rgb[1u];
    let _e519 = rgb[2u];
    mn = min(_e515, min(_e517, _e519));
    let _e522 = mx;
    let _e523 = mn;
    let _e525 = mx;
    sat = ((_e522 - _e523) / max(_e525, 0.001f));
    let _e528 = sat;
    let _e530 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e528) * (1f - smoothstep(0.52f, 0.7f, _e530)));
    let _e535 = rgb[1u];
    let _e537 = rgb[2u];
    let _e540 = rgb[0u];
    let _e542 = rgb[2u];
    hr = ((_e535 - _e537) / max((_e540 - _e542), 0.001f));
    let _e546 = hr;
    let _e548 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e546) * (1f - smoothstep(0.52f, 0.66f, _e548)));
    let _e553 = rgb[0u];
    let _e555 = rgb[1u];
    let _e559 = rgb[1u];
    let _e561 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e553 - _e555)) * smoothstep(-0.01f, 0.04f, (_e559 - _e561)));
    let _e565 = e_1;
    let _e566 = sw;
    let _e568 = hw;
    let _e570 = ord;
    return (((_e565 * _e566) * _e568) * _e570);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e476 = (*lod_4);
    let _e479 = (*size);
    o = (vec2((exp2(_e476) * 0.6f)) / _e479);
    let _e482 = (*lod_4);
    let _e483 = (*blurScale);
    l_2 = max((_e482 - _e483), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e486 = (*uv_4);
    let _e487 = l_2;
    let _e488 = textureSampleLevel(T_blurT, sLin, _e486, _e487);
    let _e490 = z;
    let _e491 = u;
    s = (clamp(_e488.xyz, _e490, _e491) * 0.4f);
    let _e494 = (*uv_4);
    let _e496 = o[0u];
    let _e499 = l_2;
    let _e500 = textureSampleLevel(T_blurT, sLin, (_e494 + vec2<f32>(_e496, 0f)), _e499);
    let _e502 = z;
    let _e503 = u;
    let _e506 = s;
    s = (_e506 + (clamp(_e500.xyz, _e502, _e503) * 0.15f));
    let _e508 = (*uv_4);
    let _e510 = o[0u];
    let _e513 = l_2;
    let _e514 = textureSampleLevel(T_blurT, sLin, (_e508 - vec2<f32>(_e510, 0f)), _e513);
    let _e516 = z;
    let _e517 = u;
    let _e520 = s;
    s = (_e520 + (clamp(_e514.xyz, _e516, _e517) * 0.15f));
    let _e522 = (*uv_4);
    let _e524 = o[1u];
    let _e527 = l_2;
    let _e528 = textureSampleLevel(T_blurT, sLin, (_e522 + vec2<f32>(0f, _e524)), _e527);
    let _e530 = z;
    let _e531 = u;
    let _e534 = s;
    s = (_e534 + (clamp(_e528.xyz, _e530, _e531) * 0.15f));
    let _e536 = (*uv_4);
    let _e538 = o[1u];
    let _e541 = l_2;
    let _e542 = textureSampleLevel(T_blurT, sLin, (_e536 - vec2<f32>(0f, _e538)), _e541);
    let _e544 = z;
    let _e545 = u;
    let _e548 = s;
    s = (_e548 + (clamp(_e542.xyz, _e544, _e545) * 0.15f));
    let _e550 = s;
    return _e550;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_42: vec3<f32>;
    var param_43: f32;

    let _e472 = (*rgb_1);
    y_1 = dot(clamp(_e472, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e475 = (*rgb_1);
    param_42 = _e475;
    let _e476 = (*skinRange_1);
    param_43 = _e476;
    let _e477 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_42), (&param_43));
    let _e478 = y_1;
    let _e481 = y_1;
    return ((_e477 * smoothstep(0.07f, 0.2f, _e478)) * (1f - smoothstep(0.93f, 1f, _e481)));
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
    var phi_5476_: bool;

    let _e495 = unnamed_1.B_P[12i];
    let _e497 = (abs(_e495) > 0.001f);
    phi_5476_ = _e497;
    if _e497 {
        let _e498 = (*skinGain);
        let _e500 = (*skinReg);
        phi_5476_ = ((_e498 > 0f) || (_e500 > 0.5f));
    }
    let _e504 = phi_5476_;
    if !(_e504) {
        let _e506 = (*c_3);
        return _e506;
    }
    let _e509 = unnamed_1.B_P[13i];
    rng = _e509;
    let _e510 = (*c_3);
    param_44 = _e510;
    let _e511 = rng;
    param_45 = _e511;
    let _e512 = skinMask_u0028_vf3_u003b_f1_u003b((&param_44), (&param_45));
    sk = _e512;
    let _e513 = (*skinReg);
    if (_e513 > 0.5f) {
        let _e515 = (*regMask);
        let _e517 = sk;
        sk = (_e517 * smoothstep(0.08f, 0.55f, _e515));
    } else {
        let _e519 = (*skinGain);
        let _e520 = sk;
        sk = (_e520 * _e519);
    }
    let _e522 = sk;
    let _e524 = (*skinReg);
    if ((_e522 > 0f) && (_e524 < 0.5f)) {
        let _e528 = (*size_1)[0u];
        let _e530 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e528, _e530) * 0.008f)), 2f, 8f);
        let _e535 = (*uv_5);
        param_46 = _e535;
        let _e536 = lod_5;
        param_47 = _e536;
        let _e537 = (*size_1);
        param_48 = _e537;
        let _e538 = (*blurScale_1);
        param_49 = _e538;
        let _e539 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_46), (&param_47), (&param_48), (&param_49));
        param_50 = _e539;
        let _e540 = rng;
        param_51 = _e540;
        let _e541 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
        let _e543 = sk;
        sk = (_e543 * smoothstep(0.03f, 0.4f, _e541));
    }
    let _e545 = sk;
    if (_e545 > 0f) {
        let _e547 = (*c_3);
        yy = dot(_e547, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e549 = (*c_3);
        I = dot(_e549, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e551 = (*c_3);
        Q = dot(_e551, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e555 = unnamed_1.B_P[12i];
        let _e558 = sk;
        ang = ((-(_e555) * 0.32f) * _e558);
        let _e560 = ang;
        ca = cos(_e560);
        let _e562 = ang;
        sa = sin(_e562);
        let _e564 = I;
        let _e565 = ca;
        let _e567 = Q;
        let _e568 = sa;
        I2_ = ((_e564 * _e565) - (_e567 * _e568));
        let _e571 = I;
        let _e572 = sa;
        let _e574 = Q;
        let _e575 = ca;
        Q2_ = ((_e571 * _e572) + (_e574 * _e575));
        let _e578 = yy;
        let _e579 = I2_;
        let _e582 = Q2_;
        let _e585 = yy;
        let _e586 = I2_;
        let _e589 = Q2_;
        let _e592 = yy;
        let _e593 = I2_;
        let _e596 = Q2_;
        (*c_3) = max(vec3<f32>(((_e578 + (0.956f * _e579)) + (0.621f * _e582)), ((_e585 - (0.272f * _e586)) - (0.647f * _e589)), ((_e592 - (1.106f * _e593)) + (1.703f * _e596))), vec3<f32>(0f, 0f, 0f));
    }
    let _e601 = (*c_3);
    return _e601;
}

fn hue2rgb_u0028_f1_u003b(h_3: ptr<function, f32>) -> vec3<f32> {
    var p_2: vec3<f32>;

    let _e469 = (*h_3);
    p_2 = (abs(((fract((vec3(_e469) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e479 = p_2;
    return clamp(_e479, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_4: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e470 = (*a_3);
    let _e471 = (*b_2);
    let _e472 = (*c_4);
    return select(_e470, _e471, _e472);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e469 = (*a_4);
    let _e470 = (*b_3);
    return (_e469 >= _e470);
}

fn toSrgb22_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e468 = (*c_5);
    return pow(max(_e468, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e474 = (*x_3)[0u];
    let _e476 = (*x_3)[1u];
    let _e478 = (*x_3)[2u];
    m_1 = max(_e474, max(_e476, _e478));
    let _e481 = m_1;
    let _e482 = (*knee);
    if (_e481 <= _e482) {
        let _e484 = (*x_3);
        return _e484;
    }
    let _e485 = (*knee);
    a_5 = max((1f - _e485), 0.001f);
    let _e488 = (*knee);
    let _e489 = a_5;
    let _e490 = m_1;
    let _e491 = (*knee);
    let _e493 = a_5;
    m2_ = (_e488 + (_e489 * tanh(((_e490 - _e491) / _e493))));
    let _e498 = (*x_3);
    let _e499 = m2_;
    let _e500 = m_1;
    y_2 = (_e498 * (_e499 / _e500));
    let _e503 = y_2;
    let _e504 = m2_;
    let _e506 = m_1;
    return mix(_e503, vec3(_e504), vec3(smoothstep(1f, 2.2f, _e506)));
}

fn toLin22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e468 = (*c_6);
    return pow(max(_e468, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_52: f32;

    let _e471 = (*hueDeg);
    param_52 = fract((_e471 / 360f));
    let _e474 = hue2rgb_u0028_f1_u003b((&param_52));
    col = _e474;
    let _e475 = col;
    let _e477 = col;
    let _e478 = (*L);
    col = mix((_e475 * vec3<f32>(1f, 0.55f, 0.45f)), _e477, vec3(smoothstep(0.05f, 0.6f, _e478)));
    let _e482 = col;
    let _e483 = (*L);
    return mix(_e482, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e483))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e470 = (*p_3)[0u];
    let _e472 = (*p_3)[1u];
    let _e474 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e470, _e472, _e474) * 0.1031f));
    let _e478 = p3_;
    let _e479 = p3_;
    let _e484 = p3_;
    p3_ = (_e484 + vec3(dot(_e478, (_e479.yzx + vec3(33.33f)))));
    let _e488 = p3_[0u];
    let _e490 = p3_[1u];
    let _e493 = p3_[2u];
    return fract(((_e488 + _e490) * _e493));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_7: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_53: vec2<f32>;

    let _e470 = (*c_7);
    let _e471 = (*seed);
    param_53 = (_e470 + vec2(_e471));
    let _e474 = dl_hash12_u0028_vf2_u003b((&param_53));
    return ((_e474 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e469 = (*d_1);
    let _e470 = (*d_1);
    t = max(0f, (1f - ((_e469 * _e470) * 0.25f)));
    let _e475 = t;
    let _e476 = t;
    return (_e475 * _e476);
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
    var param_54: f32;
    var wy: array<f32, 4>;
    var param_55: f32;
    var acc: f32;
    var y_3: i32;
    var x_4: i32;
    var param_56: vec2<f32>;
    var param_57: f32;

    let _e487 = (*p_4);
    i_3 = floor(_e487);
    let _e489 = (*p_4);
    let _e490 = i_3;
    f_4 = (_e489 - _e490);
    let _e492 = (*sigma);
    let _e494 = (*sigma);
    inv = (1f / ((2f * _e492) * _e494));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e497 = k;
        if (_e497 < 4i) {
            let _e500 = f_4[0u];
            let _e501 = k;
            dx = (_e500 - f32((_e501 - 1i)));
            let _e506 = f_4[1u];
            let _e507 = k;
            dy = (_e506 - f32((_e507 - 1i)));
            let _e511 = k;
            let _e512 = dx;
            let _e514 = dx;
            let _e516 = inv;
            let _e519 = dx;
            param_54 = _e519;
            let _e520 = dl_win_u0028_f1_u003b((&param_54));
            wx[_e511] = (exp(((-(_e512) * _e514) * _e516)) * _e520);
            let _e523 = k;
            let _e524 = dy;
            let _e526 = dy;
            let _e528 = inv;
            let _e531 = dy;
            param_55 = _e531;
            let _e532 = dl_win_u0028_f1_u003b((&param_55));
            wy[_e523] = (exp(((-(_e524) * _e526) * _e528)) * _e532);
            let _e535 = k;
            let _e537 = wx[_e535];
            let _e538 = k;
            let _e540 = wx[_e538];
            let _e542 = nx;
            nx = (_e542 + (_e537 * _e540));
            let _e544 = k;
            let _e546 = wy[_e544];
            let _e547 = k;
            let _e549 = wy[_e547];
            let _e551 = ny;
            ny = (_e551 + (_e546 * _e549));
            continue;
        } else {
            break;
        }
        continuing {
            let _e553 = k;
            k = (_e553 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e555 = y_3;
        if (_e555 < 4i) {
            x_4 = 0i;
            loop {
                let _e557 = x_4;
                if (_e557 < 4i) {
                    let _e559 = x_4;
                    let _e561 = wx[_e559];
                    let _e562 = y_3;
                    let _e564 = wy[_e562];
                    let _e566 = i_3;
                    let _e567 = x_4;
                    let _e570 = y_3;
                    param_56 = (_e566 + vec2<f32>(f32((_e567 - 1i)), f32((_e570 - 1i))));
                    let _e575 = (*seed_1);
                    param_57 = _e575;
                    let _e576 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_56), (&param_57));
                    let _e578 = acc;
                    acc = (_e578 + ((_e561 * _e564) * _e576));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e580 = x_4;
                    x_4 = (_e580 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e582 = y_3;
            y_3 = (_e582 + 1i);
        }
    }
    let _e584 = acc;
    let _e585 = nx;
    let _e586 = ny;
    return (_e584 / sqrt((_e585 * _e586)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s_1: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_58: vec2<f32>;

    let _e470 = (*s_1);
    let _e472 = (*k_1);
    let _e475 = (*s_1);
    let _e477 = (*k_1);
    param_58 = vec2<f32>(((_e470 * 12.9898f) + (_e472 * 78.233f)), ((_e475 * 3.1731f) + (_e477 * 5.7131f)));
    let _e481 = dl_hash12_u0028_vf2_u003b((&param_58));
    return _e481;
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
    var s_2: f32;
    var ns: i32;
    var param_96: f32;
    var param_97: f32;
    var i_5: i32;
    var fi_1: f32;
    var k_2: f32;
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

    let _e632 = (*fuvDown)[0u];
    let _e634 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e632, (1f - _e634));
    let _e638 = (*outSize)[0u];
    let _e640 = (*outSize)[1u];
    mx_1 = max(_e638, _e640);
    let _e642 = (*leakSeed);
    if (_e642 > 0.5f) {
        let _e644 = (*leakSeed);
        param_59 = _e644;
        param_60 = 91f;
        let _e645 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_59), (&param_60));
        let _e646 = (*leakSeed);
        param_61 = _e646;
        param_62 = 92f;
        let _e647 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_61), (&param_62));
        local_2 = (vec2<f32>(_e645, _e647) * 60f);
    } else {
        local_2 = vec2<f32>(0f, 0f);
    }
    let _e650 = local_2;
    sv = _e650;
    let _e651 = (*outSize);
    let _e653 = mx_1;
    hx = ((_e651 * 0.5f) / vec2(_e653));
    let _e656 = fuv;
    let _e659 = (*outSize);
    let _e661 = mx_1;
    Q_1 = (((_e656 - vec2(0.5f)) * _e659) / vec2(_e661));
    let _e664 = (*leakType);
    ty = i32((_e664 + 0.5f));
    let _e667 = (*leakAngle);
    a0_ = (_e667 * 0.017453292f);
    let _e669 = a0_;
    let _e671 = a0_;
    dir = vec2<f32>(cos(_e669), -(sin(_e671)));
    let _e676 = dir[1u];
    let _e679 = dir[0u];
    per = vec2<f32>(-(_e676), _e679);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e681 = ty;
    if (_e681 == 0i) {
        i_4 = 0i;
        loop {
            let _e683 = i_4;
            if (_e683 < 2i) {
                let _e685 = i_4;
                fi = f32(_e685);
                let _e687 = a0_;
                let _e688 = fi;
                ang_1 = (_e687 + (_e688 * 2.4f));
                let _e691 = ang_1;
                let _e693 = ang_1;
                dr = vec2<f32>(cos(_e691), -(sin(_e693)));
                let _e697 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e697 * 0.6f));
                let _e700 = fuv;
                let _e701 = sc;
                let _e703 = (*outSize);
                let _e705 = mx_1;
                q_2 = (((_e700 - _e701) * _e703) / vec2(_e705));
                let _e708 = q_2;
                dist = length(_e708);
                let _e710 = q_2;
                let _e712 = dr[1u];
                let _e715 = dr[0u];
                along = dot(_e710, vec2<f32>(-(_e712), _e715));
                let _e718 = q_2;
                let _e719 = dr;
                radial = dot(_e718, _e719);
                let _e721 = q_2;
                let _e725 = fi;
                let _e729 = sv;
                let _e731 = fi;
                param_63 = ((((_e721 * 3f) + vec2(11f)) + vec2((_e725 * 17f))) + _e729);
                param_64 = 0.9f;
                param_65 = (5f + _e731);
                let _e733 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_63), (&param_64), (&param_65));
                n1_ = _e733;
                let _e734 = along;
                let _e736 = radial;
                let _e739 = fi;
                let _e743 = sv;
                let _e745 = fi;
                param_66 = ((vec2<f32>((_e734 * 5f), (_e736 * 0.8f)) + vec2((_e739 * 13f))) + _e743);
                param_67 = 0.8f;
                param_68 = (9f + _e745);
                let _e747 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_66), (&param_67), (&param_68));
                streak = _e747;
                let _e748 = dist;
                prof = exp((-(_e748) * 2.7f));
                let _e752 = prof;
                let _e753 = n1_;
                let _e758 = streak;
                let _e763 = (*leak);
                let _e766 = fi;
                L_1 = (((((_e752 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e753)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e758)))) * _e763) * 1.4f) / (1f + (0.9f * _e766)));
                let _e770 = (*leakHue);
                let _e771 = fi;
                let _e774 = L_1;
                param_69 = _e774;
                param_70 = (_e770 + (_e771 * 28f));
                let _e775 = leakColor_u0028_f1_u003b_f1_u003b((&param_69), (&param_70));
                param_71 = _e775;
                let _e776 = toLin22_u0028_vf3_u003b((&param_71));
                let _e777 = L_1;
                let _e780 = acc_1;
                acc_1 = (_e780 + ((_e776 * _e777) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e782 = i_4;
                i_4 = (_e782 + 1i);
            }
        }
    } else {
        let _e784 = ty;
        if (_e784 == 1i) {
            let _e787 = hx[0u];
            let _e789 = dir[0u];
            let _e794 = hx[1u];
            let _e796 = dir[1u];
            tt = min((_e787 / max(abs(_e789), 0.001f)), (_e794 / max(abs(_e796), 0.001f)));
            let _e801 = dir;
            let _e802 = tt;
            sc_1 = ((_e801 * _e802) * 1.02f);
            let _e805 = Q_1;
            let _e806 = sc_1;
            dist_1 = length((_e805 - _e806));
            let _e809 = Q_1;
            let _e813 = sv;
            param_72 = (((_e809 * 2.4f) + vec2(7f)) + _e813);
            param_73 = 0.9f;
            param_74 = 21f;
            let _e815 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
            n1_1 = _e815;
            let _e816 = dist_1;
            let _e821 = n1_1;
            let _e826 = (*leak);
            L_2 = (((exp(-(pow((_e816 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e821)))) * _e826) * 1.7f);
            let _e829 = L_2;
            param_75 = _e829;
            let _e830 = (*leakHue);
            param_76 = _e830;
            let _e831 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
            param_77 = _e831;
            let _e832 = toLin22_u0028_vf3_u003b((&param_77));
            let _e833 = L_2;
            let _e836 = acc_1;
            acc_1 = (_e836 + ((_e832 * _e833) * 0.8f));
        } else {
            let _e838 = ty;
            if (_e838 == 2i) {
                let _e840 = Q_1;
                let _e841 = dir;
                sp = dot(_e840, _e841);
                let _e843 = Q_1;
                let _e844 = per;
                tp = dot(_e843, _e844);
                let _e846 = sp;
                z1_ = ((_e846 - 0.27f) / 0.085f);
                let _e849 = sp;
                z2_ = ((_e849 - 0.27f) / 0.34f);
                let _e852 = z1_;
                let _e854 = z1_;
                let _e857 = z2_;
                let _e859 = z2_;
                band = (exp((-(_e852) * _e854)) + (0.35f * exp((-(_e857) * _e859))));
                let _e864 = tp;
                let _e869 = sv;
                param_78 = ((vec2<f32>((_e864 * 3.2f), 0.5f) + vec2(31f)) + _e869);
                param_79 = 0.8f;
                param_80 = 31f;
                let _e871 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
                v_2 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e871)));
                let _e875 = band;
                let _e876 = v_2;
                let _e878 = tp;
                let _e883 = (*leak);
                L_3 = ((((_e875 * _e876) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e878)))) * _e883) * 1.4f);
                let _e886 = (*leakHue);
                let _e887 = sp;
                let _e890 = L_3;
                param_81 = _e890;
                param_82 = (_e886 + (14f * _e887));
                let _e891 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
                param_83 = _e891;
                let _e892 = toLin22_u0028_vf3_u003b((&param_83));
                let _e893 = L_3;
                let _e896 = acc_1;
                acc_1 = (_e896 + ((_e892 * _e893) * 0.8f));
            } else {
                let _e898 = ty;
                if (_e898 == 3i) {
                    let _e901 = hx[0u];
                    let _e903 = dir[0u];
                    let _e908 = hx[1u];
                    let _e910 = dir[1u];
                    tt_1 = min((_e901 / max(abs(_e903), 0.001f)), (_e908 / max(abs(_e910), 0.001f)));
                    let _e915 = dir;
                    let _e916 = tt_1;
                    sc_2 = ((_e915 * _e916) * 1.05f);
                    let _e919 = dir;
                    ax = -(_e919);
                    let _e921 = Q_1;
                    let _e922 = sc_2;
                    r_2 = (_e921 - _e922);
                    let _e924 = r_2;
                    let _e925 = ax;
                    along_1 = dot(_e924, _e925);
                    let _e927 = r_2;
                    let _e929 = ax[1u];
                    let _e932 = ax[0u];
                    lat = dot(_e927, vec2<f32>(-(_e929), _e932));
                    let _e935 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e935, 0f)));
                    let _e939 = lat;
                    let _e941 = along_1;
                    let _e946 = sv;
                    param_84 = ((vec2<f32>((_e939 * 7f), (_e941 * 2f)) + vec2(41f)) + _e946);
                    param_85 = 0.8f;
                    param_86 = 33f;
                    let _e948 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                    n1_2 = _e948;
                    let _e949 = lat;
                    let _e950 = w_1;
                    zl = (_e949 / _e950);
                    let _e952 = zl;
                    let _e954 = zl;
                    let _e957 = along_1;
                    let _e963 = along_1;
                    let _e966 = n1_2;
                    let _e971 = (*leak);
                    L_4 = (((((exp((-(_e952) * _e954)) * exp((-(max(_e957, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e963)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e966)))) * _e971) * 2f);
                    let _e974 = (*leakHue);
                    let _e975 = along_1;
                    let _e978 = L_4;
                    param_87 = _e978;
                    param_88 = (_e974 + (20f * _e975));
                    let _e979 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                    param_89 = _e979;
                    let _e980 = toLin22_u0028_vf3_u003b((&param_89));
                    let _e981 = L_4;
                    let _e984 = acc_1;
                    acc_1 = (_e984 + ((_e980 * _e981) * 0.8f));
                } else {
                    let _e986 = ty;
                    if (_e986 == 4i) {
                        let _e988 = Q_1;
                        let _e989 = dir;
                        let _e991 = dir;
                        let _e993 = hx;
                        sp_1 = (dot(_e988, _e989) / max(dot(abs(_e991), _e993), 0.001f));
                        let _e997 = Q_1;
                        let _e1001 = sv;
                        param_90 = (((_e997 * 1.7f) + vec2(3f)) + _e1001);
                        param_91 = 1f;
                        param_92 = 41f;
                        let _e1003 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                        n1_3 = _e1003;
                        let _e1004 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e1004);
                        let _e1006 = sm;
                        let _e1007 = sm;
                        let _e1009 = n1_3;
                        let _e1014 = (*leak);
                        L_5 = ((((_e1006 * _e1007) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1009)))) * _e1014) * 1.15f);
                        let _e1017 = (*leakHue);
                        let _e1018 = sp_1;
                        let _e1021 = L_5;
                        param_93 = _e1021;
                        param_94 = (_e1017 + (22f * _e1018));
                        let _e1022 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                        param_95 = _e1022;
                        let _e1023 = toLin22_u0028_vf3_u003b((&param_95));
                        let _e1024 = L_5;
                        let _e1027 = acc_1;
                        acc_1 = (_e1027 + ((_e1023 * _e1024) * 0.8f));
                    } else {
                        let _e1029 = ty;
                        if (_e1029 == 6i) {
                            let _e1031 = (*leakSeed);
                            s_2 = (_e1031 + 1f);
                            let _e1033 = s_2;
                            param_96 = _e1033;
                            param_97 = 1f;
                            let _e1034 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_96), (&param_97));
                            ns = (1i + i32(floor((_e1034 * 2.999f))));
                            i_5 = 0i;
                            loop {
                                let _e1039 = i_5;
                                if (_e1039 < 3i) {
                                    let _e1041 = i_5;
                                    let _e1042 = ns;
                                    if (_e1041 >= _e1042) {
                                        break;
                                    }
                                    let _e1044 = i_5;
                                    fi_1 = f32(_e1044);
                                    let _e1046 = fi_1;
                                    k_2 = (10f * _e1046);
                                    let _e1048 = a0_;
                                    let _e1049 = k_2;
                                    let _e1051 = s_2;
                                    param_98 = _e1051;
                                    param_99 = (2f + _e1049);
                                    let _e1052 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_98), (&param_99));
                                    let _e1056 = fi_1;
                                    let _e1057 = k_2;
                                    let _e1059 = s_2;
                                    param_100 = _e1059;
                                    param_101 = (3f + _e1057);
                                    let _e1060 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_100), (&param_101));
                                    ang_2 = ((_e1048 + ((_e1052 - 0.5f) * 5.4f)) + (_e1056 * (1.5f + (1.8f * _e1060))));
                                    let _e1065 = ang_2;
                                    let _e1067 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1065), -(sin(_e1067)));
                                    let _e1072 = hx[0u];
                                    let _e1074 = dr_1[0u];
                                    let _e1079 = hx[1u];
                                    let _e1081 = dr_1[1u];
                                    tt_2 = min((_e1072 / max(abs(_e1074), 0.001f)), (_e1079 / max(abs(_e1081), 0.001f)));
                                    let _e1086 = dr_1;
                                    let _e1087 = tt_2;
                                    let _e1089 = k_2;
                                    let _e1091 = s_2;
                                    param_102 = _e1091;
                                    param_103 = (4f + _e1089);
                                    let _e1092 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                                    sc_3 = ((_e1086 * _e1087) * mix(0.8f, 1.14f, _e1092));
                                    let _e1095 = k_2;
                                    let _e1097 = s_2;
                                    param_104 = _e1097;
                                    param_105 = (5f + _e1095);
                                    let _e1098 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    phi = (_e1098 * 6.2832f);
                                    let _e1100 = k_2;
                                    let _e1102 = s_2;
                                    param_106 = _e1102;
                                    param_107 = (6f + _e1100);
                                    let _e1103 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    st = _e1103;
                                    let _e1104 = phi;
                                    let _e1106 = phi;
                                    e1_ = vec2<f32>(cos(_e1104), sin(_e1106));
                                    let _e1110 = e1_[1u];
                                    let _e1113 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1110), _e1113);
                                    let _e1115 = k_2;
                                    let _e1117 = s_2;
                                    param_108 = _e1117;
                                    param_109 = (7f + _e1115);
                                    let _e1118 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    ra = mix(0.12f, 0.52f, _e1118);
                                    let _e1120 = ra;
                                    let _e1121 = k_2;
                                    let _e1123 = s_2;
                                    param_110 = _e1123;
                                    param_111 = (8f + _e1121);
                                    let _e1124 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    rb = (_e1120 * mix(0.22f, 1f, _e1124));
                                    let _e1127 = st;
                                    let _e1129 = st;
                                    if ((_e1127 > 0.34f) && (_e1129 < 0.67f)) {
                                        let _e1132 = k_2;
                                        let _e1134 = s_2;
                                        param_112 = _e1134;
                                        param_113 = (9f + _e1132);
                                        let _e1135 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                        ra = mix(0.55f, 1.1f, _e1135);
                                        let _e1137 = k_2;
                                        let _e1139 = s_2;
                                        param_114 = _e1139;
                                        param_115 = (10f + _e1137);
                                        let _e1140 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                        rb = mix(0.035f, 0.11f, _e1140);
                                    }
                                    let _e1142 = Q_1;
                                    let _e1143 = sc_3;
                                    q_3 = (_e1142 - _e1143);
                                    let _e1145 = q_3;
                                    let _e1146 = e1_;
                                    let _e1148 = ra;
                                    uu = (dot(_e1145, _e1146) / _e1148);
                                    let _e1150 = q_3;
                                    let _e1151 = e2_;
                                    let _e1153 = rb;
                                    vv = (dot(_e1150, _e1151) / _e1153);
                                    let _e1155 = uu;
                                    let _e1156 = uu;
                                    let _e1158 = vv;
                                    let _e1159 = vv;
                                    d2_ = ((_e1155 * _e1156) + (_e1158 * _e1159));
                                    let _e1162 = d2_;
                                    lobe = exp((-(pow(_e1162, 0.8f)) * 1.3f));
                                    let _e1167 = st;
                                    if (_e1167 >= 0.67f) {
                                        let _e1169 = k_2;
                                        let _e1171 = s_2;
                                        param_116 = _e1171;
                                        param_117 = (11f + _e1169);
                                        let _e1172 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                        R = mix(0.22f, 0.42f, _e1172);
                                        let _e1174 = d2_;
                                        let _e1176 = ra;
                                        let _e1178 = R;
                                        zr = (((sqrt(_e1174) * _e1176) - _e1178) / 0.05f);
                                        let _e1181 = lobe;
                                        let _e1183 = zr;
                                        let _e1185 = zr;
                                        let _e1189 = d2_;
                                        lobe = ((0.8f * _e1181) + ((0.5f * exp((-(_e1183) * _e1185))) * exp((-(_e1189) * 0.25f))));
                                    }
                                    let _e1195 = uu;
                                    let _e1197 = vv;
                                    let _e1202 = fi_1;
                                    let _e1206 = sv;
                                    let _e1208 = fi_1;
                                    param_118 = (((vec2<f32>((_e1195 * 2.2f), (_e1197 * 3.4f)) + vec2(60f)) + vec2((_e1202 * 9f))) + _e1206);
                                    param_119 = 0.85f;
                                    param_120 = (61f + (_e1208 * 7f));
                                    let _e1211 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_118), (&param_119), (&param_120));
                                    n1_4 = _e1211;
                                    let _e1212 = k_2;
                                    let _e1214 = s_2;
                                    param_121 = _e1214;
                                    param_122 = (12f + _e1212);
                                    let _e1215 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_121), (&param_122));
                                    let _e1217 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1215) / (1f + (0.55f * _e1217)));
                                    let _e1221 = lobe;
                                    let _e1222 = n1_4;
                                    let _e1227 = amp;
                                    let _e1229 = (*leak);
                                    L_6 = ((((_e1221 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1222)))) * _e1227) * _e1229) * 1.7f);
                                    let _e1232 = (*leakHue);
                                    let _e1233 = k_2;
                                    let _e1235 = s_2;
                                    param_123 = _e1235;
                                    param_124 = (13f + _e1233);
                                    let _e1236 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_123), (&param_124));
                                    hue_1 = (_e1232 + ((_e1236 - 0.5f) * 80f));
                                    let _e1240 = L_6;
                                    param_125 = _e1240;
                                    let _e1241 = hue_1;
                                    param_126 = _e1241;
                                    let _e1242 = leakColor_u0028_f1_u003b_f1_u003b((&param_125), (&param_126));
                                    param_127 = _e1242;
                                    let _e1243 = toLin22_u0028_vf3_u003b((&param_127));
                                    let _e1244 = L_6;
                                    let _e1247 = acc_1;
                                    acc_1 = (_e1247 + ((_e1243 * _e1244) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1249 = i_5;
                                    i_5 = (_e1249 + 1i);
                                }
                            }
                        } else {
                            let _e1252 = hx[0u];
                            let _e1254 = Q_1[0u];
                            let _e1258 = hx[1u];
                            let _e1260 = Q_1[1u];
                            e_2 = min((_e1252 - abs(_e1254)), (_e1258 - abs(_e1260)));
                            let _e1265 = Q_1[1u];
                            let _e1267 = Q_1[0u];
                            an = atan2(_e1265, _e1267);
                            let _e1269 = Q_1;
                            let _e1270 = Q_1;
                            ud = (_e1269 / vec2(max(length(_e1270), 0.001f)));
                            let _e1275 = ud;
                            let _e1277 = e_2;
                            let _e1279 = e_2;
                            let _e1286 = sv;
                            param_128 = ((((_e1275 * 2.4f) + vec2<f32>((_e1277 * 4f), (-(_e1279) * 2.6f))) + vec2(17f)) + _e1286);
                            param_129 = 0.8f;
                            param_130 = 51f;
                            let _e1288 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_128), (&param_129), (&param_130));
                            n1_5 = _e1288;
                            let _e1289 = Q_1;
                            let _e1293 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1289 + vec2(0.0001f))), _e1293), -1f, 1f)));
                            let _e1298 = e_2;
                            let _e1303 = n1_5;
                            let _e1308 = side;
                            let _e1310 = (*leak);
                            L_7 = ((((exp((-(max(_e1298, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1303)))) * _e1308) * _e1310) * 1.15f);
                            let _e1313 = (*leakHue);
                            let _e1314 = an;
                            let _e1318 = L_7;
                            param_131 = _e1318;
                            param_132 = (_e1313 + (30f * sin(_e1314)));
                            let _e1319 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                            param_133 = _e1319;
                            let _e1320 = toLin22_u0028_vf3_u003b((&param_133));
                            let _e1321 = L_7;
                            let _e1324 = acc_1;
                            acc_1 = (_e1324 + ((_e1320 * _e1321) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1326 = acc_1;
    return _e1326;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_134: vec2<f32>;
    var param_135: vec2<f32>;
    var param_136: f32;
    var param_137: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e476 = (*fuvDown_1);
    param_134 = _e476;
    let _e477 = (*outSize_1);
    param_135 = _e477;
    let _e480 = unnamed_1.B_P[29i];
    param_136 = _e480;
    let _e483 = unnamed_1.B_P[32i];
    param_137 = _e483;
    let _e486 = unnamed_1.B_P[33i];
    param_138 = _e486;
    let _e489 = unnamed_1.B_P[31i];
    param_139 = _e489;
    let _e492 = unnamed_1.B_P[30i];
    param_140 = _e492;
    let _e493 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
    return _e493;
}

fn dzc_u0028_vf3_u003b(v_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_2: f32;

    let _e470 = (*v_3)[0u];
    let _e472 = (*v_3)[1u];
    let _e474 = (*v_3)[2u];
    m_2 = max(_e470, max(_e472, _e474));
    let _e477 = m_2;
    if (_e477 <= 1f) {
        let _e479 = (*v_3);
        return _e479;
    }
    let _e480 = (*v_3);
    let _e481 = m_2;
    let _e484 = m_2;
    let _e493 = unnamed_1.B_P[61i];
    return mix((_e480 / vec3(_e481)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e484 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e493)))));
}

fn dzSp_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_3: f32;
    var w_2: f32;
    var a_6: f32;
    var cs: f32;
    var sn: f32;
    var r_3: vec3<f32>;

    let _e477 = unnamed_1.B_P[61i];
    spec = _e477;
    let _e478 = spec;
    if (_e478 <= 0f) {
        let _e480 = (*v_4);
        return _e480;
    }
    let _e482 = (*v_4)[0u];
    let _e484 = (*v_4)[1u];
    let _e486 = (*v_4)[2u];
    m_3 = max(_e482, max(_e484, _e486));
    let _e489 = m_3;
    let _e492 = (*v_4)[0u];
    let _e494 = (*v_4)[2u];
    let _e496 = m_3;
    w_2 = (smoothstep(0.55f, 2.4f, _e489) * smoothstep(0.02f, 0.28f, ((_e492 - _e494) / max(_e496, 0.0001f))));
    let _e501 = w_2;
    if (_e501 <= 0f) {
        let _e503 = (*v_4);
        return _e503;
    }
    let _e504 = spec;
    let _e506 = w_2;
    a_6 = ((2.62f * _e504) * _e506);
    let _e508 = a_6;
    cs = cos(_e508);
    let _e510 = a_6;
    sn = sin(_e510);
    let _e512 = (*v_4);
    let _e513 = cs;
    let _e515 = (*v_4);
    let _e517 = sn;
    let _e520 = (*v_4);
    let _e523 = cs;
    r_3 = (((_e512 * _e513) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e515) * _e517)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e520)) * (1f - _e523)));
    let _e527 = r_3;
    return max(_e527, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_6: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_3: vec3<f32>;
    var param_141: vec3<f32>;
    var param_142: vec3<f32>;

    let _e473 = textureDimensions(T_dz, 0i);
    let _e478 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e473).x)), f32(bitcast<u32>(vec2<i32>(_e478).y))));
    let _e486 = (*p_5);
    let _e487 = px;
    let _e489 = (_e486 + (_e487 * vec2<f32>(1f, 1f)));
    let _e490 = (*i_6);
    let _e494 = vec3<f32>(_e489.x, _e489.y, f32(_e490));
    let _e500 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e494.x, _e494.y), i32(_e494.z), 0f);
    let _e502 = (*p_5);
    let _e503 = px;
    let _e505 = (_e502 + (_e503 * vec2<f32>(-1f, 1f)));
    let _e506 = (*i_6);
    let _e510 = vec3<f32>(_e505.x, _e505.y, f32(_e506));
    let _e516 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e510.x, _e510.y), i32(_e510.z), 0f);
    let _e519 = (*p_5);
    let _e520 = px;
    let _e522 = (_e519 + (_e520 * vec2<f32>(1f, -1f)));
    let _e523 = (*i_6);
    let _e527 = vec3<f32>(_e522.x, _e522.y, f32(_e523));
    let _e533 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e527.x, _e527.y), i32(_e527.z), 0f);
    let _e536 = (*p_5);
    let _e537 = px;
    let _e539 = (_e536 + (_e537 * vec2<f32>(-1f, -1f)));
    let _e540 = (*i_6);
    let _e544 = vec3<f32>(_e539.x, _e539.y, f32(_e540));
    let _e550 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e544.x, _e544.y), i32(_e544.z), 0f);
    s_3 = (((_e500.xyz + _e516.xyz) + _e533.xyz) + _e550.xyz);
    let _e553 = s_3;
    param_141 = (_e553 * 0.25f);
    let _e555 = dzSp_u0028_vf3_u003b((&param_141));
    param_142 = _e555;
    let _e556 = dzc_u0028_vf3_u003b((&param_142));
    return _e556;
}

fn applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b(cIn: ptr<function, vec3<f32>>, uv_6: ptr<function, vec2<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var c_8: vec3<f32>;
    var md: f32;
    var local_3: f32;
    var pp: vec2<f32>;
    var lc0_: f32;
    var m_4: f32;
    var ta: f32;
    var dist_2: f32;
    var hw_1: f32;
    var fr: f32;
    var t_1: f32;
    var bl: vec3<f32>;
    var param_143: vec2<f32>;
    var param_144: u32;
    var param_145: vec2<f32>;
    var param_146: u32;
    var param_147: vec2<f32>;
    var param_148: u32;
    var param_149: vec2<f32>;
    var param_150: u32;
    var param_151: vec2<f32>;
    var param_152: u32;
    var tw: f32;
    var tc: vec3<f32>;
    var param_153: f32;
    var bw: vec3<f32>;
    var param_154: vec2<f32>;
    var param_155: u32;
    var lw: f32;
    var gm_1: f32;
    var local_4: f32;
    var gb: vec3<f32>;
    var param_156: vec2<f32>;
    var param_157: u32;
    var gl2_: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_158: f32;
    var hb: vec3<f32>;
    var param_159: vec2<f32>;
    var param_160: u32;
    var param_161: f32;
    var mxc: f32;
    var phi_3516_: bool;
    var phi_3524_: bool;
    var phi_3532_: bool;

    let _e514 = (*cIn);
    c_8 = _e514;
    let _e517 = unnamed_1.B_P[50i];
    let _e518 = (_e517 > 0f);
    phi_3516_ = _e518;
    if !(_e518) {
        let _e522 = unnamed_1.B_P[60i];
        phi_3516_ = (_e522 > 0f);
    }
    let _e525 = phi_3516_;
    phi_3524_ = _e525;
    if !(_e525) {
        let _e529 = unnamed_1.B_P[63i];
        phi_3524_ = (_e529 > 0f);
    }
    let _e532 = phi_3524_;
    phi_3532_ = _e532;
    if !(_e532) {
        let _e536 = unnamed_1.B_P[67i];
        phi_3532_ = (_e536 > 0f);
    }
    let _e539 = phi_3532_;
    if !(_e539) {
        let _e541 = c_8;
        return _e541;
    }
    let _e544 = unnamed_1.B_P[50i];
    if (_e544 > 0f) {
        let _e548 = unnamed_1.B_P[51i];
        if (_e548 < 0.5f) {
            local_3 = 1f;
        } else {
            let _e552 = unnamed_1.B_P[51i];
            local_3 = floor((_e552 + 0.5f));
        }
        let _e555 = local_3;
        md = _e555;
        let _e557 = (*fuv_1)[0u];
        let _e559 = (*fuv_1)[1u];
        pp = ((vec2<f32>(_e557, (1f - _e559)) - vec2(0.5f)) * 2f);
        let _e565 = c_8;
        lc0_ = dot(_e565, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_4 = 1f;
        let _e567 = md;
        if (_e567 == 3f) {
            let _e571 = unnamed_1.B_P[52i];
            ta = (_e571 * 0.017453292f);
            let _e573 = pp;
            let _e574 = ta;
            let _e577 = ta;
            let _e583 = unnamed_1.B_P[56i];
            dist_2 = abs((dot(_e573, vec2<f32>(-(sin(_e574)), cos(_e577))) - _e583));
            let _e588 = unnamed_1.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e588);
            let _e590 = hw_1;
            let _e591 = hw_1;
            let _e593 = dist_2;
            m_4 = smoothstep(_e590, (_e591 + 0.5f), _e593);
        } else {
            let _e597 = unnamed_1.B_P[54i];
            if (_e597 > 0f) {
                let _e601 = unnamed_1.B_P[55i];
                fr = mix(0.1f, 0.8f, _e601);
                let _e603 = fr;
                let _e604 = fr;
                let _e606 = pp;
                let _e612 = unnamed_1.B_P[54i];
                m_4 = mix(1f, smoothstep(_e603, (_e604 + 0.5f), (length(_e606) * 0.7071f)), _e612);
            }
        }
        let _e616 = unnamed_1.B_P[57i];
        if (_e616 > 0f) {
            let _e618 = lc0_;
            let _e622 = unnamed_1.B_P[57i];
            let _e624 = m_4;
            m_4 = (_e624 * mix(1f, smoothstep(0.15f, 0.75f, _e618), _e622));
        } else {
            let _e628 = unnamed_1.B_P[57i];
            if (_e628 < 0f) {
                let _e630 = lc0_;
                let _e635 = unnamed_1.B_P[57i];
                let _e638 = m_4;
                m_4 = (_e638 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e630)), -(_e635)));
            }
        }
        let _e640 = m_4;
        t_1 = (clamp(_e640, 0f, 1f) * 3f);
        let _e643 = t_1;
        if (_e643 <= 1f) {
            let _e645 = c_8;
            let _e646 = (*uv_6);
            param_143 = _e646;
            param_144 = 0u;
            let _e647 = dzL_u0028_vf2_u003b_u1_u003b((&param_143), (&param_144));
            let _e648 = t_1;
            bl = mix(_e645, _e647, vec3(_e648));
        } else {
            let _e651 = t_1;
            if (_e651 <= 2f) {
                let _e653 = (*uv_6);
                param_145 = _e653;
                param_146 = 0u;
                let _e654 = dzL_u0028_vf2_u003b_u1_u003b((&param_145), (&param_146));
                let _e655 = (*uv_6);
                param_147 = _e655;
                param_148 = 1u;
                let _e656 = dzL_u0028_vf2_u003b_u1_u003b((&param_147), (&param_148));
                let _e657 = t_1;
                bl = mix(_e654, _e656, vec3((_e657 - 1f)));
            } else {
                let _e661 = (*uv_6);
                param_149 = _e661;
                param_150 = 1u;
                let _e662 = dzL_u0028_vf2_u003b_u1_u003b((&param_149), (&param_150));
                let _e663 = (*uv_6);
                param_151 = _e663;
                param_152 = 2u;
                let _e664 = dzL_u0028_vf2_u003b_u1_u003b((&param_151), (&param_152));
                let _e665 = t_1;
                bl = mix(_e662, _e664, vec3((_e665 - 2f)));
            }
        }
        let _e669 = t_1;
        tw = min(_e669, 1f);
        let _e671 = md;
        if (_e671 == 2f) {
            let _e673 = bl;
            let _e674 = c_8;
            let _e677 = bl;
            let _e685 = tw;
            bl = mix(_e673, (vec3(1f) - ((vec3(1f) - _e674) * (vec3(1f) - clamp((_e677 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e685)));
        }
        let _e691 = unnamed_1.B_P[53i];
        if (_e691 > 0f) {
            let _e693 = bl;
            let _e696 = unnamed_1.B_P[53i];
            let _e699 = bl;
            let _e703 = tw;
            let _e705 = bl;
            bl = (_e705 + ((((_e693 * _e696) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e699, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e703));
        }
        let _e709 = unnamed_1.B_P[58i];
        if (_e709 > 0f) {
            let _e713 = unnamed_1.B_P[59i];
            param_153 = (_e713 / 360f);
            let _e715 = hue2rgb_u0028_f1_u003b((&param_153));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e715, vec3(0.6f));
            let _e718 = tc;
            let _e720 = tc;
            tc = (_e720 / vec3(dot(_e718, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e723 = bl;
            let _e724 = bl;
            let _e726 = tc;
            let _e730 = unnamed_1.B_P[58i];
            let _e732 = tw;
            bl = mix(_e723, (_e726 * dot(_e724, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e730 * 0.85f) * _e732)));
        }
        let _e736 = bl;
        c_8 = _e736;
    }
    let _e739 = unnamed_1.B_P[60i];
    if (_e739 > 0f) {
        let _e741 = (*uv_6);
        param_154 = _e741;
        param_155 = 5u;
        let _e742 = dzL_u0028_vf2_u003b_u1_u003b((&param_154), (&param_155));
        bw = _e742;
        let _e743 = bw;
        lw = dot(_e743, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e745 = bw;
        let _e746 = lw;
        let _e751 = unnamed_1.B_P[60i];
        let _e754 = bw;
        let _e755 = bw;
        let _e759 = unnamed_1.B_P[60i];
        let _e763 = c_8;
        c_8 = (_e763 + ((((_e745 - vec3(_e746)) * _e751) * 1.1f) + (((_e754 * _e755) * _e759) * 0.1f)));
    }
    let _e767 = unnamed_1.B_P[63i];
    if (_e767 > 0f) {
        let _e771 = unnamed_1.B_P[65i];
        if (_e771 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e775 = unnamed_1.B_P[65i];
            local_4 = floor((_e775 + 0.5f));
        }
        let _e778 = local_4;
        gm_1 = _e778;
        let _e779 = (*uv_6);
        param_156 = _e779;
        param_157 = 3u;
        let _e780 = dzL_u0028_vf2_u003b_u1_u003b((&param_156), (&param_157));
        gb = _e780;
        let _e781 = gb;
        gl2_ = dot(_e781, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e785 = unnamed_1.B_P[63i];
        g = _e785;
        let _e786 = gm_1;
        if (_e786 == 2f) {
            let _e788 = c_8;
            let _e789 = c_8;
            let _e792 = gb;
            let _e800 = g;
            c_8 = mix(_e788, (vec3(1f) - ((vec3(1f) - _e789) * (vec3(1f) - clamp((_e792 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e800 * 0.85f)));
            let _e804 = c_8;
            let _e805 = gb;
            let _e806 = g;
            c_8 = mix(_e804, _e805, vec3((_e806 * 0.22f)));
            let _e810 = c_8;
            let _e814 = g;
            let _e816 = c_8;
            c_8 = (_e816 + (((vec3(1f) - _e810) * 0.05f) * _e814));
        } else {
            let _e818 = gb;
            let _e819 = gl2_;
            gc = (_e818 * smoothstep(0.2f, 0.85f, _e819));
            let _e822 = gm_1;
            if (_e822 == 3f) {
                let _e826 = unnamed_1.B_P[66i];
                param_158 = (_e826 / 360f);
                let _e828 = hue2rgb_u0028_f1_u003b((&param_158));
                tc_1 = _e828;
                let _e829 = gc;
                let _e830 = tc_1;
                let _e831 = gl2_;
                gc = mix(_e829, ((_e830 * smoothstep(0.12f, 0.8f, _e831)) * 1.1f), vec3(0.8f));
            }
            let _e837 = c_8;
            let _e840 = gc;
            let _e841 = g;
            c_8 = (vec3(1f) - ((vec3(1f) - _e837) * (vec3(1f) - clamp((_e840 * _e841), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e849 = c_8;
            let _e850 = gb;
            let _e851 = g;
            c_8 = mix(_e849, _e850, vec3((_e851 * 0.15f)));
        }
    }
    let _e857 = unnamed_1.B_P[67i];
    if (_e857 > 0f) {
        let _e859 = (*uv_6);
        param_159 = _e859;
        param_160 = 4u;
        let _e860 = dzL_u0028_vf2_u003b_u1_u003b((&param_159), (&param_160));
        hb = _e860;
        let _e863 = unnamed_1.B_P[69i];
        param_161 = (_e863 / 360f);
        let _e865 = hue2rgb_u0028_f1_u003b((&param_161));
        let _e866 = hb;
        let _e875 = unnamed_1.B_P[67i];
        let _e878 = c_8;
        c_8 = (_e878 + (((_e865 * (1f - exp((-(dot(_e866, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e875) * 0.95f));
    }
    let _e881 = c_8[0u];
    let _e883 = c_8[1u];
    let _e885 = c_8[2u];
    mxc = max(_e881, max(_e883, _e885));
    let _e888 = mxc;
    if (_e888 > 1.3f) {
        let _e890 = mxc;
        let _e892 = c_8;
        c_8 = (_e892 * (1.3f / _e890));
    }
    let _e894 = c_8;
    return max(_e894, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_9: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_7: vec3<f32>;
    var l_3: vec3<f32>;
    var s_4: vec3<f32>;

    let _e473 = unnamed.FULL[2u];
    if (_e473 == 0u) {
        let _e475 = (*c_9);
        return _e475;
    }
    let _e476 = (*c_9);
    a_7 = abs(_e476.xyz);
    let _e479 = (*c_9);
    let _e482 = a_7;
    let _e488 = a_7;
    let _e491 = a_7;
    l_3 = (sign(_e479.xyz) * select(pow(((_e482 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e488 / vec3(12.92f)), (_e491 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e495 = l_3;
    let _e497 = l_3;
    let _e499 = l_3;
    s_4 = vec3<f32>(dot(_e495, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e497, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e499, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e502 = s_4;
    a_7 = abs(_e502);
    let _e504 = s_4;
    let _e506 = a_7;
    let _e511 = a_7;
    let _e513 = a_7;
    let _e516 = (sign(_e504) * select(((pow(_e506, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e511 * 12.92f), (_e513 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e518 = (*c_9)[3u];
    return vec4<f32>(_e516.x, _e516.y, _e516.z, _e518);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_7: ptr<function, vec2<f32>>, fuv_2: ptr<function, vec2<f32>>, outSize_2: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_162: vec4<f32>;
    var param_163: vec4<f32>;

    let _e483 = unnamed_1.B_P[62i];
    if (_e483 <= 0f) {
        let _e485 = (*base);
        return _e485;
    }
    let _e486 = (*fuv_2);
    dv = (_e486 - vec2(0.5f));
    let _e489 = dv;
    dl_1 = length(_e489);
    let _e491 = dv;
    let _e492 = dl_1;
    let _e498 = unnamed_1.B_P[62i];
    sh = (((_e491 * (0.35f + (1.5f * _e492))) * _e498) * 0.03f);
    let _e501 = sh;
    let _e502 = (*outSize_2);
    dp = (_e501 * _e502);
    let _e505 = (*mv)[0u];
    let _e507 = dp[0u];
    let _e510 = (*mv)[1u];
    let _e512 = dp[1u];
    let _e516 = (*mv)[2u];
    let _e518 = dp[0u];
    let _e521 = (*mv)[3u];
    let _e523 = dp[1u];
    let _e527 = (*size_2);
    du = (vec2<f32>(((_e505 * _e507) + (_e510 * _e512)), ((_e516 * _e518) + (_e521 * _e523))) / _e527);
    let _e529 = (*base);
    ab = _e529;
    let _e530 = (*uv_7);
    let _e531 = du;
    let _e533 = textureSampleLevel(T_src, sLin, (_e530 + _e531), 0f);
    param_162 = _e533;
    let _e534 = srcFix_u0028_vf4_u003b((&param_162));
    ab[0u] = clamp(_e534.x, 0f, 1f);
    let _e538 = (*uv_7);
    let _e539 = du;
    let _e541 = textureSampleLevel(T_src, sLin, (_e538 - _e539), 0f);
    param_163 = _e541;
    let _e542 = srcFix_u0028_vf4_u003b((&param_163));
    ab[2u] = clamp(_e542.z, 0f, 1f);
    let _e546 = ab;
    return _e546;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_5: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e471 = (*x_5);
    let _e472 = (*e0_);
    let _e474 = (*e1_1);
    let _e475 = (*e0_);
    t_2 = clamp(((_e471 - _e472) / (_e474 - _e475)), 0f, 1f);
    let _e479 = t_2;
    let _e480 = t_2;
    let _e482 = t_2;
    return ((_e479 * _e480) * (3f - (2f * _e482)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_1: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_164: f32;
    var param_165: f32;
    var param_166: f32;
    var dk: f32;
    var param_167: f32;
    var param_168: f32;
    var param_169: f32;
    var c_10: vec3<f32>;

    let _e482 = (*cv)[0u];
    let _e485 = (*dO)[0u];
    let _e489 = (*cv)[1u];
    let _e492 = (*dO)[1u];
    de = min(((0.5f * _e482) - abs(_e485)), ((0.5f * _e489) - abs(_e492)));
    let _e496 = (*zoom);
    let _e498 = (*zoom);
    param_164 = (0.7f / _e496);
    param_165 = (1.5f / _e498);
    let _e500 = de;
    param_166 = _e500;
    let _e501 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_164), (&param_165), (&param_166));
    ln = (1f - _e501);
    let _e503 = (*fr_1);
    param_167 = 0.18f;
    param_168 = 0.38f;
    param_169 = dot(_e503.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e506 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_167), (&param_168), (&param_169));
    dk = (1f - _e506);
    let _e508 = (*fr_1);
    let _e510 = ln;
    let _e511 = dk;
    c_10 = mix(_e508.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e510 * _e511) * 0.9f)));
    let _e516 = c_10;
    let _e518 = (*fr_1)[3u];
    return vec4<f32>(_e516.x, _e516.y, _e516.z, _e518);
}

fn frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b(row: ptr<function, i32>, q_4: ptr<function, vec2<f32>>, h_4: ptr<function, f32>, tw4_: ptr<function, vec4<f32>>, zoom_1: ptr<function, f32>) -> f32 {
    var texel: f32;
    var tx: f32;
    var ty_1: f32;
    var tw_1: f32;
    var local_5: f32;
    var local_6: f32;
    var local_7: f32;
    var lod_6: f32;
    var tuv: vec2<f32>;

    let _e481 = (*h_4);
    texel = (_e481 / 36f);
    let _e483 = texel;
    if !((_e483 > 0f)) {
        return 0f;
    }
    let _e487 = (*q_4)[0u];
    let _e488 = texel;
    tx = (_e487 / _e488);
    let _e491 = (*q_4)[1u];
    let _e492 = texel;
    ty_1 = (_e491 / _e492);
    let _e494 = (*row);
    if (_e494 == 0i) {
        let _e497 = (*tw4_)[0u];
        local_5 = _e497;
    } else {
        let _e498 = (*row);
        if (_e498 == 1i) {
            let _e501 = (*tw4_)[1u];
            local_6 = _e501;
        } else {
            let _e502 = (*row);
            if (_e502 == 2i) {
                let _e505 = (*tw4_)[2u];
                local_7 = _e505;
            } else {
                let _e507 = (*tw4_)[3u];
                local_7 = _e507;
            }
            let _e508 = local_7;
            local_6 = _e508;
        }
        let _e509 = local_6;
        local_5 = _e509;
    }
    let _e510 = local_5;
    tw_1 = _e510;
    let _e511 = tx;
    let _e513 = tx;
    let _e514 = tw_1;
    let _e517 = ty_1;
    let _e520 = ty_1;
    if ((((_e511 < 0f) || (_e513 > _e514)) || (_e517 < -14f)) || (_e520 > 48f)) {
        return 0f;
    }
    let _e523 = texel;
    let _e524 = (*zoom_1);
    lod_6 = max(log2((1f / max((_e523 * _e524), 0.000001f))), 0f);
    let _e530 = tx;
    let _e532 = (*row);
    let _e536 = ty_1;
    tuv = vec2<f32>((_e530 / 4096f), ((((f32(_e532) * 64f) + 50f) - _e536) / 256f));
    let _e540 = tuv;
    let _e541 = lod_6;
    let _e542 = textureSampleLevel(T_frTex, frTxtSmp, _e540, _e541);
    return _e542.x;
}

fn fr_hash12_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e470 = (*p_6)[0u];
    let _e472 = (*p_6)[1u];
    let _e474 = (*p_6)[0u];
    p3_1 = fract((vec3<f32>(_e470, _e472, _e474) * 0.1031f));
    let _e478 = p3_1;
    let _e479 = p3_1;
    let _e484 = p3_1;
    p3_1 = (_e484 + vec3(dot(_e478, (_e479.yzx + vec3(33.33f)))));
    let _e488 = p3_1[0u];
    let _e490 = p3_1[1u];
    let _e493 = p3_1[2u];
    return fract(((_e488 + _e490) * _e493));
}

fn frN_u0028_vf2_u003b(p_7: ptr<function, vec2<f32>>) -> f32 {
    var i_7: vec2<f32>;
    var f_5: vec2<f32>;
    var a_8: f32;
    var param_170: vec2<f32>;
    var param_171: vec2<f32>;
    var b_4: f32;
    var param_172: vec2<f32>;
    var param_173: vec2<f32>;

    let _e476 = (*p_7);
    i_7 = floor(_e476);
    let _e478 = (*p_7);
    f_5 = fract(_e478);
    let _e480 = f_5;
    let _e481 = f_5;
    let _e483 = f_5;
    f_5 = ((_e480 * _e481) * (vec2(3f) - (_e483 * 2f)));
    let _e488 = i_7;
    param_170 = _e488;
    let _e489 = fr_hash12_u0028_vf2_u003b((&param_170));
    let _e490 = i_7;
    param_171 = (_e490 + vec2<f32>(1f, 0f));
    let _e492 = fr_hash12_u0028_vf2_u003b((&param_171));
    let _e494 = f_5[0u];
    a_8 = mix(_e489, _e492, _e494);
    let _e496 = i_7;
    param_172 = (_e496 + vec2<f32>(0f, 1f));
    let _e498 = fr_hash12_u0028_vf2_u003b((&param_172));
    let _e499 = i_7;
    param_173 = (_e499 + vec2<f32>(1f, 1f));
    let _e501 = fr_hash12_u0028_vf2_u003b((&param_173));
    let _e503 = f_5[0u];
    b_4 = mix(_e498, _e501, _e503);
    let _e505 = a_8;
    let _e506 = b_4;
    let _e508 = f_5[1u];
    return mix(_e505, _e506, _e508);
}

fn frFbm_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var s_5: f32;
    var a_9: f32;
    var k_3: i32;
    var param_174: vec2<f32>;

    s_5 = 0f;
    a_9 = 0.5f;
    k_3 = 0i;
    loop {
        let _e472 = k_3;
        if (_e472 < 5i) {
            let _e474 = a_9;
            let _e475 = (*p_8);
            param_174 = _e475;
            let _e476 = frN_u0028_vf2_u003b((&param_174));
            let _e478 = s_5;
            s_5 = (_e478 + (_e474 * _e476));
            let _e480 = (*p_8);
            (*p_8) = ((_e480 * 2.03f) + vec2(17.3f));
            let _e484 = a_9;
            a_9 = (_e484 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e486 = k_3;
            k_3 = (_e486 + 1i);
        }
    }
    let _e488 = s_5;
    return (_e488 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_10: ptr<function, f32>, c_11: ptr<function, vec3<f32>>) {
    var n: f32;

    let _e472 = (*A);
    let _e473 = (*a_10);
    let _e475 = (*A);
    let _e476 = (*a_10);
    n = ((_e472 + _e473) - (_e475 * _e476));
    let _e479 = (*C);
    let _e480 = (*A);
    let _e482 = (*a_10);
    let _e485 = (*c_11);
    let _e486 = (*a_10);
    let _e489 = n;
    (*C) = ((((_e479 * _e480) * (1f - _e482)) + (_e485 * _e486)) / vec3(max(_e489, 0.0001f)));
    let _e493 = n;
    (*A) = _e493;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_4: ptr<function, f32>) -> f32 {
    var param_175: vec2<f32>;

    let _e470 = (*seed_2);
    let _e472 = (*k_4);
    let _e475 = (*k_4);
    param_175 = vec2<f32>(((_e470 * 0.731f) + (_e472 * 7.13f)), (_e475 + 1.7f));
    let _e478 = fr_hash12_u0028_vf2_u003b((&param_175));
    return _e478;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_9: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_4: ptr<function, f32>) -> f32 {
    var q_5: vec2<f32>;

    let _e471 = (*p_9);
    let _e473 = (*hp);
    let _e475 = (*r_4);
    q_5 = ((abs(_e471) - _e473) + vec2(_e475));
    let _e478 = q_5;
    let _e482 = q_5[0u];
    let _e484 = q_5[1u];
    let _e488 = (*r_4);
    return ((length(max(_e478, vec2<f32>(0f, 0f))) + min(max(_e482, _e484), 0f)) - _e488);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_10: vec3<f32>;

    let _e469 = (*h_5);
    p_10 = (abs(((fract((vec3(_e469) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e479 = p_10;
    return clamp(_e479, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, cen_1: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T: ptr<function, f32>, st_1: ptr<function, i32>, outSize_3: ptr<function, vec2<f32>>, cv_1: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_11: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_176: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_177: vec2<f32>;
    var param_178: vec2<f32>;
    var param_179: f32;
    var cov: f32;
    var param_180: f32;
    var param_181: f32;
    var param_182: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_183: vec2<f32>;
    var param_184: vec2<f32>;
    var param_185: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_8: vec2<f32>;
    var shade: f32;
    var bw_1: f32;
    var ring: f32;
    var param_186: f32;
    var param_187: f32;
    var param_188: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_189: vec2<f32>;
    var param_190: vec2<f32>;
    var param_191: f32;
    var param_192: f32;
    var param_193: f32;
    var param_194: f32;
    var param_195: vec2<f32>;
    var param_196: vec2<f32>;
    var param_197: f32;
    var param_198: vec2<f32>;
    var param_199: vec2<f32>;
    var param_200: f32;
    var param_201: f32;
    var param_202: f32;
    var param_203: f32;
    var sdW: f32;
    var param_204: vec2<f32>;
    var param_205: vec2<f32>;
    var param_206: f32;
    var sh2_: f32;
    var tA: f32;
    var tC: vec3<f32>;
    var i_8: i32;
    var sx: f32;
    var a_11: f32;
    var v_5: vec2<f32>;
    var q_6: vec2<f32>;
    var tw_2: f32;
    var th: f32;
    var zig: f32;
    var ex: f32;
    var inT: f32;
    var param_207: f32;
    var param_208: f32;
    var param_209: f32;
    var hh: f32;
    var param_210: f32;
    var param_211: f32;
    var tc_2: vec3<f32>;
    var param_212: f32;
    var param_213: vec2<f32>;
    var param_214: f32;
    var param_215: f32;
    var param_216: f32;
    var param_217: f32;
    var param_218: vec3<f32>;
    var param_219: f32;
    var param_220: vec3<f32>;
    var v0_: f32;
    var param_221: f32;
    var param_222: f32;
    var v1_: f32;
    var param_223: f32;
    var param_224: f32;
    var v2_: f32;
    var param_225: f32;
    var param_226: f32;
    var v3_: f32;
    var param_227: f32;
    var param_228: f32;
    var v4_: f32;
    var param_229: f32;
    var param_230: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_231: vec2<f32>;
    var param_232: vec2<f32>;
    var sdP: f32;
    var param_233: vec2<f32>;
    var param_234: vec2<f32>;
    var param_235: f32;
    var param_236: f32;
    var param_237: f32;
    var param_238: f32;
    var wv: f32;
    var param_239: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_240: vec2<f32>;
    var param_241: vec2<f32>;
    var param_242: f32;
    var param_243: vec2<f32>;
    var blk: f32;
    var param_244: f32;
    var param_245: f32;
    var param_246: f32;
    var cell_4: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_247: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_248: f32;
    var param_249: f32;
    var param_250: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_251: vec2<f32>;
    var param_252: f32;
    var param_253: f32;
    var param_254: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_255: f32;
    var param_256: f32;
    var v1_1: f32;
    var param_257: f32;
    var param_258: f32;
    var v2_1: f32;
    var param_259: f32;
    var param_260: f32;
    var v3_1: f32;
    var param_261: f32;
    var param_262: f32;
    var v4_1: f32;
    var param_263: f32;
    var param_264: f32;
    var tm: i32;
    var local_9: i32;
    var local_10: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_11: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_265: vec2<f32>;
    var param_266: vec2<f32>;
    var param_267: f32;
    var nP_1: f32;
    var param_268: vec2<f32>;
    var param_269: vec2<f32>;
    var sdP_1: f32;
    var param_270: f32;
    var param_271: f32;
    var param_272: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_273: vec2<f32>;
    var param_274: vec2<f32>;
    var param_275: f32;
    var param_276: vec2<f32>;
    var param_277: vec2<f32>;
    var blk_1: f32;
    var param_278: f32;
    var param_279: f32;
    var param_280: f32;
    var nib: f32;
    var param_281: vec2<f32>;
    var param_282: f32;
    var param_283: f32;
    var param_284: f32;
    var param_285: f32;
    var param_286: f32;
    var param_287: f32;
    var mir: bool;
    var param_288: f32;
    var param_289: f32;
    var run: f32;
    var local_12: f32;
    var txt: f32;
    var h_6: f32;
    var t0_: f32;
    var param_290: i32;
    var param_291: vec2<f32>;
    var param_292: f32;
    var param_293: vec4<f32>;
    var param_294: f32;
    var t2_: f32;
    var param_295: i32;
    var param_296: vec2<f32>;
    var param_297: f32;
    var param_298: vec4<f32>;
    var param_299: f32;
    var param_300: i32;
    var param_301: vec2<f32>;
    var param_302: f32;
    var param_303: vec4<f32>;
    var param_304: f32;
    var param_305: i32;
    var param_306: vec2<f32>;
    var param_307: f32;
    var param_308: vec4<f32>;
    var param_309: f32;
    var r0_: f32;
    var param_310: f32;
    var param_311: f32;
    var r1_: f32;
    var param_312: f32;
    var param_313: f32;
    var r2_: f32;
    var param_314: f32;
    var param_315: f32;
    var r3_: f32;
    var param_316: f32;
    var param_317: f32;
    var r4_1: f32;
    var param_318: f32;
    var param_319: f32;
    var r5_: f32;
    var param_320: f32;
    var param_321: f32;
    var sideMode: i32;
    var local_13: i32;
    var ci: i32;
    var gc_1: vec3<f32>;
    var local_14: vec3<f32>;
    var local_15: vec3<f32>;
    var lc: vec3<f32>;
    var local_16: vec3<f32>;
    var local_17: vec3<f32>;
    var bk_2: f32;
    var rP_2: f32;
    var sdP_2: f32;
    var param_322: vec2<f32>;
    var param_323: vec2<f32>;
    var param_324: f32;
    var param_325: vec2<f32>;
    var param_326: f32;
    var param_327: f32;
    var param_328: f32;
    var sdB_2: f32;
    var param_329: vec2<f32>;
    var param_330: vec2<f32>;
    var param_331: f32;
    var param_332: vec2<f32>;
    var blk_2: f32;
    var param_333: f32;
    var param_334: f32;
    var param_335: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_9: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_18: f32;
    var ph: f32;
    var param_336: vec2<f32>;
    var pat: f32;
    var param_337: f32;
    var param_338: f32;
    var param_339: f32;
    var param_340: f32;
    var param_341: f32;
    var param_342: f32;
    var nn: f32;
    var param_343: vec2<f32>;
    var g_1: f32;
    var param_344: f32;
    var param_345: f32;
    var param_346: f32;
    var param_347: f32;
    var param_348: f32;
    var param_349: f32;
    var a1_: f32;
    var A_1: f32;
    var C_1: vec3<f32>;
    var param_350: f32;
    var param_351: vec3<f32>;
    var param_352: f32;
    var param_353: vec3<f32>;
    var param_354: f32;
    var param_355: vec3<f32>;
    var param_356: f32;
    var param_357: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc_1: vec2<f32>;
    var dl_2: f32;
    var lk: f32;
    var param_358: f32;
    var param_359: vec3<f32>;
    var param_360: f32;
    var param_361: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_19: vec2<f32>;
    var hq: vec2<f32>;
    var local_20: vec2<f32>;
    var Cq: vec2<f32>;
    var local_21: vec2<f32>;
    var s0_: f32;
    var param_362: f32;
    var param_363: f32;
    var s1_: f32;
    var param_364: f32;
    var param_365: f32;
    var s2_: f32;
    var param_366: f32;
    var param_367: f32;
    var s3_: f32;
    var param_368: f32;
    var param_369: f32;
    var s4_: f32;
    var param_370: f32;
    var param_371: f32;
    var rP_3: f32;
    var param_372: vec2<f32>;
    var param_373: vec2<f32>;
    var param_374: f32;
    var param_375: f32;
    var param_376: f32;
    var param_377: f32;
    var band_1: f32;
    var pitch: f32;
    var k_5: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_378: vec2<f32>;
    var param_379: vec2<f32>;
    var param_380: f32;
    var inBandZ: f32;
    var param_381: f32;
    var param_382: f32;
    var param_383: f32;
    var mir_1: bool;
    var sw_1: bool;
    var param_384: f32;
    var param_385: f32;
    var h_7: f32;
    var yl: f32;
    var run_1: f32;
    var local_22: f32;
    var top: f32;
    var param_386: i32;
    var param_387: vec2<f32>;
    var param_388: f32;
    var param_389: vec4<f32>;
    var param_390: f32;
    var bot: f32;
    var param_391: i32;
    var param_392: vec2<f32>;
    var param_393: f32;
    var param_394: vec4<f32>;
    var param_395: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_12: f32;
    var rgb_2: vec3<f32>;
    var local_23: vec3<f32>;
    var phi_2464_: bool;
    var phi_2473_: bool;

    let _e862 = (*zoom_2);
    aa = (0.8f / _e862);
    let _e864 = (*dO_1);
    let _e865 = (*cen_1);
    p_11 = (_e864 - _e865);
    let _e869 = unnamed_1.B_P[89i];
    seed_3 = (_e869 * 13.17f);
    let _e873 = unnamed_1.B_P[85i];
    lum = _e873;
    let _e874 = lum;
    let _e881 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e874) - 1f))) * _e881);
    let _e883 = lum;
    let _e885 = chroma;
    let _e888 = unnamed_1.B_P[83i];
    param_176 = (_e888 / 360f);
    let _e890 = fr_hue2rgb_u0028_f1_u003b((&param_176));
    col_1 = clamp((vec3(_e883) + ((_e890 - vec3(0.5f)) * _e885)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e897 = (*hp_1)[0u];
    let _e899 = (*hp_1)[1u];
    mh = min(_e897, _e899);
    let _e903 = unnamed_1.B_P[86i];
    let _e905 = mh;
    rr = ((_e903 * 0.35f) * _e905);
    let _e909 = unnamed_1.B_P[88i];
    rough = _e909;
    let _e910 = p_11;
    param_177 = _e910;
    let _e911 = (*hp_1);
    param_178 = _e911;
    let _e912 = rr;
    param_179 = _e912;
    let _e913 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_177), (&param_178), (&param_179));
    sd = _e913;
    let _e914 = aa;
    param_180 = -(_e914);
    let _e916 = aa;
    param_181 = _e916;
    let _e917 = sd;
    param_182 = _e917;
    let _e918 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_180), (&param_181), (&param_182));
    cov = (1f - _e918);
    let _e920 = col_1;
    fc = _e920;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e921 = p_11;
    let _e922 = (*T);
    param_183 = (_e921 + vec2<f32>(0f, (_e922 * 0.1f)));
    let _e926 = (*hp_1);
    param_184 = _e926;
    let _e927 = rr;
    param_185 = _e927;
    let _e928 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_183), (&param_184), (&param_185));
    sdS = _e928;
    let _e931 = unnamed_1.B_P[87i];
    let _e933 = sdS;
    let _e936 = (*T);
    shadow = ((_e931 * 0.6f) * exp((-(max(_e933, 0f)) / max((_e936 * 0.28f), 1f))));
    let _e942 = (*st_1);
    if (_e942 == 1i) {
        let _e944 = shadow;
        let _e946 = fc;
        fc = (_e946 * (1f - _e944));
    } else {
        let _e948 = (*st_1);
        if (_e948 == 2i) {
            let _e950 = (*T);
            tt_3 = (_e950 * 0.85f);
            let _e952 = sd;
            let _e955 = tt_3;
            let _e962 = fc;
            fc = (_e962 * (1f - (0.22f * exp((-(max(_e952, 0f)) / max((_e955 * 0.018f), 1f))))));
            let _e964 = shadow;
            let _e966 = fc;
            fc = (_e966 * (1f - _e964));
        } else {
            let _e968 = (*st_1);
            if (_e968 == 3i) {
                let _e970 = (*T);
                tt_4 = (_e970 * 1.7f);
                let _e972 = p_11;
                let _e974 = (*hp_1);
                qq = (abs(_e972) - _e974);
                let _e977 = qq[0u];
                let _e979 = qq[1u];
                if (_e977 > _e979) {
                    let _e982 = p_11[0u];
                    local_8 = vec2<f32>(sign(_e982), 0f);
                } else {
                    let _e986 = p_11[1u];
                    local_8 = vec2<f32>(0f, sign(_e986));
                }
                let _e989 = local_8;
                nrm = _e989;
                let _e990 = nrm;
                shade = dot(_e990, vec2<f32>(-0.7071f, 0.7071f));
                let _e992 = tt_4;
                bw_1 = (_e992 * 0.085f);
                let _e994 = bw_1;
                let _e995 = aa;
                let _e997 = bw_1;
                let _e998 = aa;
                param_186 = (_e994 - _e995);
                param_187 = (_e997 + _e998);
                let _e1000 = sd;
                param_188 = _e1000;
                let _e1001 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_186), (&param_187), (&param_188));
                let _e1003 = sd;
                ring = ((1f - _e1001) * step(0f, _e1003));
                let _e1006 = fc;
                let _e1007 = shade;
                let _e1011 = shade;
                lit = clamp(((_e1006 * (1f + (0.16f * _e1007))) + vec3((0.04f * _e1011))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1016 = fc;
                let _e1017 = lit;
                let _e1018 = ring;
                fc = mix(_e1016, _e1017, vec3(_e1018));
                let _e1021 = sd;
                let _e1024 = tt_4;
                let _e1031 = fc;
                fc = (_e1031 * (1f - (0.28f * exp((-(max(_e1021, 0f)) / max((_e1024 * 0.01f), 0.9f))))));
                let _e1033 = shadow;
                let _e1036 = fc;
                fc = (_e1036 * (1f - (_e1033 * 0.8f)));
            } else {
                let _e1038 = (*st_1);
                if (_e1038 == 4i) {
                    let _e1040 = mh;
                    let _e1044 = unnamed_1.B_P[86i];
                    let _e1046 = mh;
                    r4_ = ((0.018f * _e1040) + ((_e1044 * 0.3f) * _e1046));
                    let _e1049 = p_11;
                    param_189 = _e1049;
                    let _e1050 = (*hp_1);
                    param_190 = _e1050;
                    let _e1051 = r4_;
                    param_191 = _e1051;
                    let _e1052 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_189), (&param_190), (&param_191));
                    sd = _e1052;
                    let _e1053 = aa;
                    param_192 = -(_e1053);
                    let _e1055 = aa;
                    param_193 = _e1055;
                    let _e1056 = sd;
                    param_194 = _e1056;
                    let _e1057 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_192), (&param_193), (&param_194));
                    cov = (1f - _e1057);
                    let _e1059 = p_11;
                    let _e1060 = (*T);
                    param_195 = (_e1059 + vec2<f32>(0f, (_e1060 * 0.1f)));
                    let _e1064 = (*hp_1);
                    param_196 = _e1064;
                    let _e1065 = r4_;
                    param_197 = _e1065;
                    let _e1066 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                    sdS = _e1066;
                    let _e1067 = sd;
                    let _e1070 = (*T);
                    let _e1077 = fc;
                    fc = (_e1077 * (1f - (0.2f * exp((-(max(_e1067, 0f)) / max((_e1070 * 0.02f), 1f))))));
                    let _e1081 = unnamed_1.B_P[87i];
                    let _e1083 = sdS;
                    let _e1086 = (*T);
                    let _e1093 = fc;
                    fc = (_e1093 * (1f - ((_e1081 * 0.6f) * exp((-(max(_e1083, 0f)) / max((_e1086 * 0.28f), 1f))))));
                } else {
                    let _e1095 = (*st_1);
                    if (_e1095 == 5i) {
                        let _e1097 = rr;
                        let _e1099 = p_11;
                        param_198 = _e1099;
                        let _e1100 = (*hp_1);
                        param_199 = _e1100;
                        param_200 = (_e1097 * 0.5f);
                        let _e1101 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_198), (&param_199), (&param_200));
                        sd = _e1101;
                        let _e1102 = aa;
                        param_201 = -(_e1102);
                        let _e1104 = aa;
                        param_202 = _e1104;
                        let _e1105 = sd;
                        param_203 = _e1105;
                        let _e1106 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_201), (&param_202), (&param_203));
                        cov = (1f - _e1106);
                        let _e1108 = p_11;
                        let _e1109 = (*T);
                        let _e1111 = (*T);
                        param_204 = (_e1108 + vec2<f32>((_e1109 * 0.04f), (_e1111 * 0.1f)));
                        let _e1115 = (*hp_1);
                        param_205 = _e1115;
                        param_206 = 0f;
                        let _e1116 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_204), (&param_205), (&param_206));
                        sdW = _e1116;
                        let _e1119 = unnamed_1.B_P[87i];
                        let _e1122 = sdW;
                        let _e1125 = (*T);
                        sh2_ = ((max(_e1119, 0.35f) * 0.6f) * exp((-(max(_e1122, 0f)) / max((_e1125 * 0.3f), 1f))));
                        let _e1131 = col_1;
                        let _e1132 = sh2_;
                        fc = (_e1131 * (1f - _e1132));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_8 = 0i;
                        loop {
                            let _e1135 = i_8;
                            if (_e1135 < 2i) {
                                let _e1137 = i_8;
                                sx = select(1f, -1f, (_e1137 == 0i));
                                let _e1140 = i_8;
                                a_11 = select(-0.7854f, 0.7854f, (_e1140 == 0i));
                                let _e1143 = p_11;
                                let _e1144 = (*hp_1);
                                let _e1145 = sx;
                                let _e1149 = sx;
                                let _e1151 = (*T);
                                let _e1154 = (*T);
                                v_5 = ((_e1143 - (_e1144 * vec2<f32>(_e1145, 1f))) - vec2<f32>(((-(_e1149) * _e1151) * 0.1f), (-(_e1154) * 0.1f)));
                                let _e1159 = a_11;
                                let _e1162 = v_5[0u];
                                let _e1164 = a_11;
                                let _e1167 = v_5[1u];
                                let _e1170 = a_11;
                                let _e1174 = v_5[0u];
                                let _e1176 = a_11;
                                let _e1179 = v_5[1u];
                                q_6 = vec2<f32>(((cos(_e1159) * _e1162) + (sin(_e1164) * _e1167)), ((-(sin(_e1170)) * _e1174) + (cos(_e1176) * _e1179)));
                                let _e1183 = (*T);
                                tw_2 = (_e1183 * 1.9f);
                                let _e1185 = (*T);
                                th = (_e1185 * 0.68f);
                                let _e1188 = q_6[1u];
                                let _e1189 = th;
                                zig = (abs((fract((_e1188 / (_e1189 * 0.16f))) - 0.5f)) * 2f);
                                let _e1196 = tw_2;
                                let _e1198 = zig;
                                let _e1199 = th;
                                ex = ((_e1196 * 0.5f) - ((_e1198 * _e1199) * 0.1f));
                                let _e1203 = aa;
                                let _e1206 = q_6[0u];
                                let _e1208 = ex;
                                let _e1211 = q_6[1u];
                                let _e1213 = th;
                                param_207 = -(_e1203);
                                let _e1217 = aa;
                                param_208 = _e1217;
                                param_209 = max((abs(_e1206) - _e1208), (abs(_e1211) - (_e1213 * 0.5f)));
                                let _e1218 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_207), (&param_208), (&param_209));
                                inT = (1f - _e1218);
                                let _e1220 = seed_3;
                                param_210 = _e1220;
                                param_211 = 1f;
                                let _e1221 = frHv_u0028_f1_u003b_f1_u003b((&param_210), (&param_211));
                                let _e1222 = i_8;
                                hh = fract((_e1221 + (f32(_e1222) * 0.37f)));
                                let _e1227 = hh;
                                param_212 = _e1227;
                                let _e1228 = fr_hue2rgb_u0028_f1_u003b((&param_212));
                                tc_2 = mix(_e1228, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1231 = q_6[0u];
                                let _e1232 = (*T);
                                let _e1236 = q_6[1u];
                                let _e1237 = (*T);
                                let _e1241 = seed_3;
                                param_213 = (vec2<f32>((_e1231 / (_e1232 * 0.03f)), (_e1236 / (_e1237 * 0.6f))) + vec2(_e1241));
                                let _e1244 = frN_u0028_vf2_u003b((&param_213));
                                let _e1247 = tc_2;
                                tc_2 = (_e1247 * (0.94f + (0.06f * _e1244)));
                                let _e1249 = th;
                                let _e1252 = q_6[1u];
                                param_214 = 0f;
                                param_215 = (_e1249 * 0.5f);
                                param_216 = abs(_e1252);
                                let _e1254 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_214), (&param_215), (&param_216));
                                let _e1257 = tc_2;
                                tc_2 = (_e1257 + vec3((0.05f * (1f - _e1254))));
                                let _e1260 = inT;
                                let _e1262 = tA;
                                param_217 = _e1262;
                                let _e1263 = tC;
                                param_218 = _e1263;
                                param_219 = (_e1260 * 0.8f);
                                let _e1264 = tc_2;
                                param_220 = _e1264;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_217), (&param_218), (&param_219), (&param_220));
                                let _e1265 = param_217;
                                tA = _e1265;
                                let _e1266 = param_218;
                                tC = _e1266;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1267 = i_8;
                                i_8 = (_e1267 + 1i);
                            }
                        }
                        let _e1269 = fc;
                        let _e1270 = tC;
                        let _e1271 = tA;
                        fc = mix(_e1269, _e1270, vec3(_e1271));
                        let _e1274 = tA;
                        innerA = _e1274;
                        let _e1275 = tC;
                        innerC = _e1275;
                    } else {
                        let _e1276 = (*st_1);
                        if (_e1276 == 6i) {
                            let _e1278 = seed_3;
                            param_221 = _e1278;
                            param_222 = 1f;
                            let _e1279 = frHv_u0028_f1_u003b_f1_u003b((&param_221), (&param_222));
                            v0_ = _e1279;
                            let _e1280 = seed_3;
                            param_223 = _e1280;
                            param_224 = 2f;
                            let _e1281 = frHv_u0028_f1_u003b_f1_u003b((&param_223), (&param_224));
                            v1_ = _e1281;
                            let _e1282 = seed_3;
                            param_225 = _e1282;
                            param_226 = 3f;
                            let _e1283 = frHv_u0028_f1_u003b_f1_u003b((&param_225), (&param_226));
                            v2_ = _e1283;
                            let _e1284 = seed_3;
                            param_227 = _e1284;
                            param_228 = 4f;
                            let _e1285 = frHv_u0028_f1_u003b_f1_u003b((&param_227), (&param_228));
                            v3_ = _e1285;
                            let _e1286 = seed_3;
                            param_229 = _e1286;
                            param_230 = 5f;
                            let _e1287 = frHv_u0028_f1_u003b_f1_u003b((&param_229), (&param_230));
                            v4_ = _e1287;
                            let _e1288 = (*T);
                            let _e1289 = v0_;
                            let _e1294 = unnamed_1.B_P[81i];
                            bk = ((_e1288 * mix(0.45f, 0.95f, _e1289)) * ((0.7f + ((0.6f * _e1294) * 0f)) + 0f));
                            let _e1300 = v3_;
                            let _e1303 = mh;
                            let _e1307 = unnamed_1.B_P[86i];
                            let _e1309 = mh;
                            rP = (((0.004f + (0.03f * _e1300)) * _e1303) + ((_e1307 * 0.3f) * _e1309));
                            let _e1312 = p_11;
                            let _e1313 = (*T);
                            let _e1317 = seed_3;
                            param_231 = ((_e1312 / vec2((_e1313 * 0.7f))) + vec2(_e1317));
                            let _e1320 = frFbm_u0028_vf2_u003b((&param_231));
                            let _e1322 = p_11;
                            let _e1323 = (*T);
                            let _e1327 = seed_3;
                            param_232 = ((_e1322 / vec2((_e1323 * 0.1f))) + vec2(_e1327));
                            let _e1330 = frN_u0028_vf2_u003b((&param_232));
                            nP = ((_e1320 * 0.65f) + (_e1330 * 0.35f));
                            let _e1333 = p_11;
                            param_233 = _e1333;
                            let _e1334 = (*hp_1);
                            param_234 = _e1334;
                            let _e1335 = rP;
                            param_235 = _e1335;
                            let _e1336 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_233), (&param_234), (&param_235));
                            let _e1337 = nP;
                            let _e1338 = (*T);
                            let _e1341 = rough;
                            sdP = (_e1336 + (((_e1337 * _e1338) * 0.05f) * (0.4f + (_e1341 * 1.5f))));
                            let _e1346 = aa;
                            param_236 = -(_e1346);
                            let _e1348 = aa;
                            param_237 = _e1348;
                            let _e1349 = sdP;
                            param_238 = _e1349;
                            let _e1350 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_236), (&param_237), (&param_238));
                            cov = (1f - _e1350);
                            let _e1352 = p_11;
                            let _e1353 = (*T);
                            let _e1354 = v1_;
                            let _e1359 = seed_3;
                            param_239 = (((_e1352 / vec2((_e1353 * mix(1.2f, 3f, _e1354)))) + vec2((_e1359 * 1.1f))) + vec2(3f));
                            let _e1365 = frFbm_u0028_vf2_u003b((&param_239));
                            let _e1367 = bk;
                            let _e1369 = v2_;
                            let _e1372 = rough;
                            wv = ((((_e1365 - 0.5f) * _e1367) * mix(0.5f, 1.3f, _e1369)) * (0.5f + _e1372));
                            let _e1375 = bk;
                            let _e1376 = v4_;
                            let _e1379 = rP;
                            rO = ((_e1375 * mix(0.8f, 2.4f, _e1376)) + _e1379);
                            let _e1381 = (*hp_1);
                            let _e1382 = bk;
                            let _e1385 = p_11;
                            param_240 = _e1385;
                            param_241 = (_e1381 + vec2(_e1382));
                            let _e1386 = rO;
                            param_242 = _e1386;
                            let _e1387 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_240), (&param_241), (&param_242));
                            let _e1388 = wv;
                            let _e1390 = p_11;
                            let _e1391 = (*T);
                            let _e1395 = seed_3;
                            param_243 = (((_e1390 / vec2((_e1391 * 0.06f))) + vec2(_e1395)) + vec2(9f));
                            let _e1400 = frN_u0028_vf2_u003b((&param_243));
                            let _e1402 = (*T);
                            let _e1405 = rough;
                            sdB = ((_e1387 - _e1388) + ((((_e1400 - 0.5f) * _e1402) * 0.05f) * (0.3f + _e1405)));
                            let _e1409 = aa;
                            param_244 = -(_e1409);
                            let _e1411 = aa;
                            param_245 = _e1411;
                            let _e1412 = sdB;
                            param_246 = _e1412;
                            let _e1413 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_244), (&param_245), (&param_246));
                            blk = (1f - _e1413);
                            let _e1415 = (*T);
                            cell_4 = max((_e1415 * 0.07f), 1.5f);
                            let _e1418 = (*dO_1);
                            let _e1419 = cell_4;
                            cp = floor((_e1418 / vec2(_e1419)));
                            let _e1423 = cp;
                            let _e1424 = seed_3;
                            param_247 = (_e1423 + vec2((_e1424 * 0.37f)));
                            let _e1428 = fr_hash12_u0028_vf2_u003b((&param_247));
                            sp_2 = _e1428;
                            let _e1429 = sdB;
                            let _e1432 = (*T);
                            nearB = exp((-(max(_e1429, 0f)) / (_e1432 * 0.22f)));
                            let _e1436 = rough;
                            param_248 = (0.82f - (0.2f * _e1436));
                            param_249 = 0.97f;
                            let _e1439 = sp_2;
                            param_250 = _e1439;
                            let _e1440 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_248), (&param_249), (&param_250));
                            let _e1441 = nearB;
                            let _e1443 = sdB;
                            dotR = ((_e1440 * _e1441) * step(0f, _e1443));
                            let _e1446 = (*dO_1);
                            let _e1447 = cell_4;
                            cf = (fract((_e1446 / vec2(_e1447))) - vec2(0.5f));
                            let _e1453 = dotR;
                            let _e1454 = cf;
                            let _e1456 = cp;
                            param_251 = (_e1456 + vec2(7f));
                            let _e1459 = fr_hash12_u0028_vf2_u003b((&param_251));
                            param_252 = 0.25f;
                            param_253 = 0.5f;
                            param_254 = (length(_e1454) / (0.5f + (0.4f * _e1459)));
                            let _e1463 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_252), (&param_253), (&param_254));
                            spl = (_e1453 * (1f - _e1463));
                            let _e1466 = blk;
                            let _e1467 = spl;
                            blk = max(_e1466, _e1467);
                            let _e1469 = col_1;
                            paper = _e1469;
                            let _e1470 = paper;
                            let _e1471 = shadow;
                            let _e1475 = blk;
                            fc = mix((_e1470 * (1f - (_e1471 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1475));
                            let _e1478 = sdP;
                            let _e1482 = (*T);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1478), 0f)) / max((_e1482 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1489 = (*st_1);
                            if (_e1489 == 7i) {
                                let _e1491 = seed_3;
                                param_255 = _e1491;
                                param_256 = 1f;
                                let _e1492 = frHv_u0028_f1_u003b_f1_u003b((&param_255), (&param_256));
                                v0_1 = _e1492;
                                let _e1493 = seed_3;
                                param_257 = _e1493;
                                param_258 = 2f;
                                let _e1494 = frHv_u0028_f1_u003b_f1_u003b((&param_257), (&param_258));
                                v1_1 = _e1494;
                                let _e1495 = seed_3;
                                param_259 = _e1495;
                                param_260 = 3f;
                                let _e1496 = frHv_u0028_f1_u003b_f1_u003b((&param_259), (&param_260));
                                v2_1 = _e1496;
                                let _e1497 = seed_3;
                                param_261 = _e1497;
                                param_262 = 4f;
                                let _e1498 = frHv_u0028_f1_u003b_f1_u003b((&param_261), (&param_262));
                                v3_1 = _e1498;
                                let _e1499 = seed_3;
                                param_263 = _e1499;
                                param_264 = 5f;
                                let _e1500 = frHv_u0028_f1_u003b_f1_u003b((&param_263), (&param_264));
                                v4_1 = _e1500;
                                let _e1501 = v2_1;
                                if (_e1501 < 0.22f) {
                                    local_9 = 0i;
                                } else {
                                    let _e1503 = v2_1;
                                    if (_e1503 < 0.5f) {
                                        local_10 = 1i;
                                    } else {
                                        let _e1505 = v2_1;
                                        local_10 = select(3i, 2i, (_e1505 < 0.78f));
                                    }
                                    let _e1508 = local_10;
                                    local_9 = _e1508;
                                }
                                let _e1509 = local_9;
                                tm = _e1509;
                                let _e1510 = (*T);
                                let _e1511 = v0_1;
                                bk_1 = (_e1510 * mix(0.45f, 0.85f, _e1511));
                                let _e1514 = bk_1;
                                let _e1515 = tm;
                                if (_e1515 == 0i) {
                                    let _e1517 = (*T);
                                    let _e1519 = v1_1;
                                    local_11 = ((_e1517 * 0.15f) * _e1519);
                                } else {
                                    let _e1521 = (*T);
                                    let _e1522 = v1_1;
                                    local_11 = (_e1521 * mix(0.62f, 0.95f, _e1522));
                                }
                                let _e1525 = local_11;
                                bkB = (_e1514 + _e1525);
                                let _e1527 = v3_1;
                                let _e1530 = mh;
                                let _e1534 = unnamed_1.B_P[86i];
                                let _e1536 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1527)) * _e1530) + ((_e1534 * 0.3f) * _e1536));
                                let _e1539 = p_11;
                                param_265 = _e1539;
                                let _e1540 = (*hp_1);
                                param_266 = _e1540;
                                let _e1541 = rP_1;
                                param_267 = _e1541;
                                let _e1542 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_265), (&param_266), (&param_267));
                                sdPh = _e1542;
                                let _e1543 = p_11;
                                let _e1544 = (*T);
                                let _e1548 = seed_3;
                                param_268 = ((_e1543 / vec2((_e1544 * 0.5f))) + vec2(_e1548));
                                let _e1551 = frFbm_u0028_vf2_u003b((&param_268));
                                let _e1553 = p_11;
                                let _e1554 = (*T);
                                let _e1558 = seed_3;
                                param_269 = ((_e1553 / vec2((_e1554 * 0.08f))) + vec2(_e1558));
                                let _e1561 = frN_u0028_vf2_u003b((&param_269));
                                nP_1 = ((_e1551 * 0.7f) + (_e1561 * 0.3f));
                                let _e1564 = sdPh;
                                let _e1565 = nP_1;
                                let _e1566 = (*T);
                                let _e1569 = rough;
                                sdP_1 = (_e1564 + (((_e1565 * _e1566) * 0.07f) * (0.3f + (_e1569 * 1.4f))));
                                let _e1574 = aa;
                                param_270 = -(_e1574);
                                let _e1576 = aa;
                                param_271 = _e1576;
                                let _e1577 = sdP_1;
                                param_272 = _e1577;
                                let _e1578 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
                                cov = (1f - _e1578);
                                let _e1580 = (*hp_1);
                                let _e1581 = bk_1;
                                let _e1582 = bk_1;
                                let _e1583 = bkB;
                                hpB = (_e1580 + vec2<f32>(_e1581, ((_e1582 + _e1583) * 0.5f)));
                                let _e1588 = bk_1;
                                let _e1589 = bkB;
                                cB = vec2<f32>(0f, ((_e1588 - _e1589) * 0.5f));
                                let _e1593 = p_11;
                                let _e1594 = cB;
                                let _e1596 = bk_1;
                                let _e1597 = v3_1;
                                param_273 = (_e1593 - _e1594);
                                let _e1600 = hpB;
                                param_274 = _e1600;
                                param_275 = (_e1596 * mix(0.5f, 1.8f, _e1597));
                                let _e1601 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                                sdB_1 = _e1601;
                                let _e1602 = p_11;
                                let _e1603 = (*T);
                                let _e1607 = seed_3;
                                param_276 = (((_e1602 / vec2((_e1603 * 0.9f))) + vec2((_e1607 * 1.3f))) + vec2(5f));
                                let _e1613 = frFbm_u0028_vf2_u003b((&param_276));
                                let _e1615 = (*T);
                                let _e1618 = rough;
                                let _e1621 = p_11;
                                let _e1622 = (*T);
                                let _e1626 = seed_3;
                                param_277 = (((_e1621 / vec2((_e1622 * 0.12f))) + vec2(_e1626)) + vec2(11f));
                                let _e1631 = frN_u0028_vf2_u003b((&param_277));
                                let _e1633 = (*T);
                                let _e1637 = sdB_1;
                                sdB_1 = (_e1637 + (((((_e1613 - 0.5f) * _e1615) * 0.22f) * (0.3f + _e1618)) + (((_e1631 - 0.5f) * _e1633) * 0.05f)));
                                let _e1639 = aa;
                                param_278 = -(_e1639);
                                let _e1641 = aa;
                                param_279 = _e1641;
                                let _e1642 = sdB_1;
                                param_280 = _e1642;
                                let _e1643 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_278), (&param_279), (&param_280));
                                blk_1 = (1f - _e1643);
                                let _e1645 = v4_1;
                                let _e1647 = p_11;
                                let _e1648 = (*T);
                                let _e1652 = seed_3;
                                param_281 = ((_e1647 / vec2((_e1648 * 0.3f))) + vec2((_e1652 * 2f)));
                                let _e1656 = frN_u0028_vf2_u003b((&param_281));
                                param_282 = mix(0.95f, 0.72f, _e1645);
                                param_283 = 0.94f;
                                param_284 = _e1656;
                                let _e1657 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                                let _e1658 = (*T);
                                param_285 = (-(_e1658) * 0.25f);
                                param_286 = 0f;
                                let _e1661 = sdB_1;
                                param_287 = _e1661;
                                let _e1662 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                                nib = (_e1657 * _e1662);
                                let _e1664 = nib;
                                let _e1666 = blk_1;
                                blk_1 = (_e1666 * (1f - _e1664));
                                let _e1668 = col_1;
                                let _e1669 = shadow;
                                let _e1673 = blk_1;
                                fc = mix((_e1668 * (1f - (_e1669 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1673));
                                let _e1676 = seed_3;
                                param_288 = _e1676;
                                param_289 = 6f;
                                let _e1677 = frHv_u0028_f1_u003b_f1_u003b((&param_288), (&param_289));
                                mir = (_e1677 > 0.5f);
                                let _e1679 = mir;
                                if _e1679 {
                                    let _e1681 = (*hp_1)[0u];
                                    let _e1684 = p_11[0u];
                                    local_12 = ((_e1681 * 0.94f) - _e1684);
                                } else {
                                    let _e1687 = p_11[0u];
                                    let _e1689 = (*hp_1)[0u];
                                    local_12 = (_e1687 + (_e1689 * 0.94f));
                                }
                                let _e1692 = local_12;
                                run = _e1692;
                                txt = 0f;
                                let _e1693 = tm;
                                if (_e1693 == 3i) {
                                    let _e1695 = bkB;
                                    h_6 = (_e1695 * 0.16f);
                                    let _e1697 = run;
                                    let _e1699 = p_11[1u];
                                    let _e1701 = (*hp_1)[1u];
                                    let _e1702 = bkB;
                                    param_290 = 0i;
                                    param_291 = vec2<f32>(_e1697, (_e1699 + (_e1701 + (_e1702 * 0.36f))));
                                    let _e1707 = h_6;
                                    param_292 = _e1707;
                                    let _e1708 = (*txtW);
                                    param_293 = _e1708;
                                    let _e1709 = (*zoom_2);
                                    param_294 = _e1709;
                                    let _e1710 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_290), (&param_291), (&param_292), (&param_293), (&param_294));
                                    t0_ = _e1710;
                                    let _e1711 = run;
                                    let _e1713 = p_11[1u];
                                    let _e1715 = (*hp_1)[1u];
                                    let _e1716 = bkB;
                                    param_295 = 2i;
                                    param_296 = vec2<f32>(_e1711, (_e1713 + (_e1715 + (_e1716 * 0.7f))));
                                    let _e1721 = h_6;
                                    param_297 = _e1721;
                                    let _e1722 = (*txtW);
                                    param_298 = _e1722;
                                    let _e1723 = (*zoom_2);
                                    param_299 = _e1723;
                                    let _e1724 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_295), (&param_296), (&param_297), (&param_298), (&param_299));
                                    t2_ = _e1724;
                                    let _e1725 = t0_;
                                    let _e1726 = t2_;
                                    txt = max(_e1725, _e1726);
                                } else {
                                    let _e1728 = tm;
                                    if (_e1728 == 1i) {
                                        let _e1730 = run;
                                        let _e1732 = p_11[1u];
                                        let _e1734 = (*hp_1)[1u];
                                        let _e1735 = bkB;
                                        let _e1740 = bkB;
                                        param_300 = 0i;
                                        param_301 = vec2<f32>(_e1730, (_e1732 + (_e1734 + (_e1735 * 0.62f))));
                                        param_302 = (_e1740 * 0.24f);
                                        let _e1742 = (*txtW);
                                        param_303 = _e1742;
                                        let _e1743 = (*zoom_2);
                                        param_304 = _e1743;
                                        let _e1744 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_300), (&param_301), (&param_302), (&param_303), (&param_304));
                                        txt = _e1744;
                                    } else {
                                        let _e1745 = tm;
                                        if (_e1745 == 2i) {
                                            let _e1747 = run;
                                            let _e1749 = p_11[1u];
                                            let _e1751 = (*hp_1)[1u];
                                            let _e1752 = bkB;
                                            let _e1757 = bkB;
                                            param_305 = 2i;
                                            param_306 = vec2<f32>(_e1747, (_e1749 + (_e1751 + (_e1752 * 0.62f))));
                                            param_307 = (_e1757 * 0.24f);
                                            let _e1759 = (*txtW);
                                            param_308 = _e1759;
                                            let _e1760 = (*zoom_2);
                                            param_309 = _e1760;
                                            let _e1761 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_305), (&param_306), (&param_307), (&param_308), (&param_309));
                                            txt = _e1761;
                                        }
                                    }
                                }
                                let _e1762 = fc;
                                let _e1763 = (*txtC);
                                let _e1764 = txt;
                                let _e1765 = blk_1;
                                let _e1768 = p_11[0u];
                                let _e1771 = (*hp_1)[0u];
                                fc = mix(_e1762, _e1763, vec3((((_e1764 * _e1765) * step(abs(_e1768), (_e1771 * 0.97f))) * 0.9f)));
                                let _e1778 = sdP_1;
                                let _e1782 = (*T);
                                innerA = (0.55f * exp((-(max(-(_e1778), 0f)) / max((_e1782 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1788 = (*st_1);
                                if (_e1788 == 8i) {
                                    let _e1790 = seed_3;
                                    param_310 = _e1790;
                                    param_311 = 1f;
                                    let _e1791 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                                    r0_ = _e1791;
                                    let _e1792 = seed_3;
                                    param_312 = _e1792;
                                    param_313 = 2f;
                                    let _e1793 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                                    r1_ = _e1793;
                                    let _e1794 = seed_3;
                                    param_314 = _e1794;
                                    param_315 = 3f;
                                    let _e1795 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                                    r2_ = _e1795;
                                    let _e1796 = seed_3;
                                    param_316 = _e1796;
                                    param_317 = 4f;
                                    let _e1797 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                                    r3_ = _e1797;
                                    let _e1798 = seed_3;
                                    param_318 = _e1798;
                                    param_319 = 5f;
                                    let _e1799 = frHv_u0028_f1_u003b_f1_u003b((&param_318), (&param_319));
                                    r4_1 = _e1799;
                                    let _e1800 = seed_3;
                                    param_320 = _e1800;
                                    param_321 = 6f;
                                    let _e1801 = frHv_u0028_f1_u003b_f1_u003b((&param_320), (&param_321));
                                    r5_ = _e1801;
                                    let _e1802 = r0_;
                                    if (_e1802 < 0.45f) {
                                        local_13 = 0i;
                                    } else {
                                        let _e1804 = r0_;
                                        local_13 = select(2i, 1i, (_e1804 < 0.8f));
                                    }
                                    let _e1807 = local_13;
                                    sideMode = _e1807;
                                    let _e1808 = r1_;
                                    ci = i32(floor((_e1808 * 4f)));
                                    let _e1812 = ci;
                                    if (_e1812 == 0i) {
                                        local_14 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1814 = ci;
                                        if (_e1814 == 1i) {
                                            local_15 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1816 = ci;
                                            local_15 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1816 == 2i)));
                                        }
                                        let _e1820 = local_15;
                                        local_14 = _e1820;
                                    }
                                    let _e1821 = local_14;
                                    gc_1 = _e1821;
                                    let _e1822 = ci;
                                    if (_e1822 == 0i) {
                                        local_16 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1824 = ci;
                                        if (_e1824 == 1i) {
                                            local_17 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1826 = ci;
                                            local_17 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1826 == 2i)));
                                        }
                                        let _e1830 = local_17;
                                        local_16 = _e1830;
                                    }
                                    let _e1831 = local_16;
                                    lc = _e1831;
                                    let _e1832 = (*T);
                                    let _e1833 = r2_;
                                    bk_2 = (_e1832 * mix(0.3f, 0.75f, _e1833));
                                    let _e1836 = r3_;
                                    let _e1839 = mh;
                                    let _e1843 = unnamed_1.B_P[86i];
                                    let _e1845 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1836)) * _e1839) + ((_e1843 * 0.3f) * _e1845));
                                    let _e1848 = p_11;
                                    param_322 = _e1848;
                                    let _e1849 = (*hp_1);
                                    param_323 = _e1849;
                                    let _e1850 = rP_2;
                                    param_324 = _e1850;
                                    let _e1851 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_322), (&param_323), (&param_324));
                                    let _e1852 = p_11;
                                    let _e1853 = (*T);
                                    let _e1857 = seed_3;
                                    param_325 = ((_e1852 / vec2((_e1853 * 0.5f))) + vec2(_e1857));
                                    let _e1860 = frFbm_u0028_vf2_u003b((&param_325));
                                    let _e1861 = (*T);
                                    let _e1864 = rough;
                                    sdP_2 = (_e1851 + (((_e1860 * _e1861) * 0.03f) * (0.3f + _e1864)));
                                    let _e1868 = aa;
                                    param_326 = -(_e1868);
                                    let _e1870 = aa;
                                    param_327 = _e1870;
                                    let _e1871 = sdP_2;
                                    param_328 = _e1871;
                                    let _e1872 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_326), (&param_327), (&param_328));
                                    cov = (1f - _e1872);
                                    let _e1874 = (*hp_1);
                                    let _e1875 = bk_2;
                                    let _e1878 = rP_2;
                                    let _e1879 = bk_2;
                                    let _e1881 = p_11;
                                    param_329 = _e1881;
                                    param_330 = (_e1874 + vec2(_e1875));
                                    param_331 = (_e1878 + _e1879);
                                    let _e1882 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_329), (&param_330), (&param_331));
                                    let _e1883 = p_11;
                                    let _e1884 = (*T);
                                    let _e1888 = seed_3;
                                    param_332 = ((_e1883 / vec2((_e1884 * 0.8f))) + vec2((_e1888 * 1.3f)));
                                    let _e1892 = frFbm_u0028_vf2_u003b((&param_332));
                                    let _e1894 = (*T);
                                    let _e1897 = rough;
                                    sdB_2 = (_e1882 + ((((_e1892 - 0.5f) * _e1894) * 0.18f) * (0.3f + _e1897)));
                                    let _e1901 = aa;
                                    param_333 = -(_e1901);
                                    let _e1903 = aa;
                                    param_334 = _e1903;
                                    let _e1904 = sdB_2;
                                    param_335 = _e1904;
                                    let _e1905 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_333), (&param_334), (&param_335));
                                    blk_2 = (1f - _e1905);
                                    let _e1907 = col_1;
                                    let _e1908 = shadow;
                                    let _e1912 = blk_2;
                                    fc = mix((_e1907 * (1f - (_e1908 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1912));
                                    let _e1916 = (*hp_1)[1u];
                                    let _e1917 = r4_1;
                                    per_1 = (_e1916 * mix(0.3f, 0.6f, _e1917));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_9 = 0i;
                                    loop {
                                        let _e1920 = i_9;
                                        if (_e1920 < 2i) {
                                            let _e1922 = sideMode;
                                            let _e1923 = (_e1922 == 1i);
                                            phi_2464_ = _e1923;
                                            if !(_e1923) {
                                                let _e1925 = sideMode;
                                                let _e1927 = i_9;
                                                phi_2464_ = ((_e1925 == 0i) && (_e1927 == 0i));
                                            }
                                            let _e1931 = phi_2464_;
                                            phi_2473_ = _e1931;
                                            if !(_e1931) {
                                                let _e1933 = sideMode;
                                                let _e1935 = i_9;
                                                phi_2473_ = ((_e1933 == 2i) && (_e1935 == 1i));
                                            }
                                            let _e1939 = phi_2473_;
                                            on = _e1939;
                                            let _e1940 = on;
                                            if !(_e1940) {
                                                continue;
                                            }
                                            let _e1942 = i_9;
                                            fi_2 = f32(_e1942);
                                            let _e1944 = i_9;
                                            if (_e1944 == 0i) {
                                                let _e1947 = p_11[0u];
                                                let _e1949 = (*hp_1)[0u];
                                                local_18 = -((_e1947 + _e1949));
                                            } else {
                                                let _e1953 = p_11[0u];
                                                let _e1955 = (*hp_1)[0u];
                                                local_18 = (_e1953 - _e1955);
                                            }
                                            let _e1957 = local_18;
                                            xo = _e1957;
                                            let _e1959 = p_11[1u];
                                            let _e1961 = (*hp_1)[1u];
                                            let _e1963 = per_1;
                                            let _e1965 = seed_3;
                                            let _e1966 = fi_2;
                                            param_336 = vec2<f32>(_e1965, (1f + (_e1966 * 5f)));
                                            let _e1970 = frN_u0028_vf2_u003b((&param_336));
                                            let _e1973 = fi_2;
                                            ph = fract(((((_e1959 + _e1961) / _e1963) + (0.3f * _e1970)) + (_e1973 * 0.37f)));
                                            param_337 = 0.08f;
                                            param_338 = 0.2f;
                                            let _e1977 = ph;
                                            param_339 = _e1977;
                                            let _e1978 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_337), (&param_338), (&param_339));
                                            param_340 = 0.55f;
                                            param_341 = 0.7f;
                                            let _e1979 = ph;
                                            param_342 = _e1979;
                                            let _e1980 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_340), (&param_341), (&param_342));
                                            pat = (_e1978 * (1f - _e1980));
                                            let _e1983 = p_11;
                                            let _e1984 = (*T);
                                            let _e1989 = seed_3;
                                            let _e1992 = fi_2;
                                            param_343 = (((_e1983 / vec2(max((_e1984 * 0.15f), 1f))) + vec2(_e1989)) + vec2((_e1992 * 3f)));
                                            let _e1996 = frN_u0028_vf2_u003b((&param_343));
                                            nn = (0.65f + (0.35f * _e1996));
                                            let _e1999 = xo;
                                            let _e2000 = bk_2;
                                            let _e2005 = bk_2;
                                            let _e2010 = pat;
                                            let _e2012 = nn;
                                            g_1 = ((exp((-(abs((_e1999 + (_e2000 * 0.15f)))) / ((_e2005 * 0.9f) + 1f))) * _e2010) * _e2012);
                                            let _e2014 = gOutT;
                                            let _e2015 = g_1;
                                            let _e2016 = aa;
                                            param_344 = -(_e2016);
                                            let _e2018 = aa;
                                            param_345 = _e2018;
                                            let _e2019 = xo;
                                            param_346 = _e2019;
                                            let _e2020 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_344), (&param_345), (&param_346));
                                            gOutT = max(_e2014, (_e2015 * _e2020));
                                            let _e2023 = gInT;
                                            let _e2024 = g_1;
                                            let _e2025 = aa;
                                            param_347 = -(_e2025);
                                            let _e2027 = aa;
                                            param_348 = _e2027;
                                            let _e2028 = xo;
                                            param_349 = _e2028;
                                            let _e2029 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_347), (&param_348), (&param_349));
                                            gInT = max(_e2023, ((_e2024 * (1f - _e2029)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2034 = i_9;
                                            i_9 = (_e2034 + 1i);
                                        }
                                    }
                                    let _e2036 = fc;
                                    let _e2037 = gc_1;
                                    let _e2038 = gOutT;
                                    let _e2041 = blk_2;
                                    fc = mix(_e2036, _e2037, vec3((clamp((_e2038 * 0.95f), 0f, 1f) * _e2041)));
                                    let _e2045 = sdP_2;
                                    let _e2049 = (*T);
                                    a1_ = (0.4f * exp((-(max(-(_e2045), 0f)) / max((_e2049 * 0.04f), 1f))));
                                    A_1 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2055 = A_1;
                                    param_350 = _e2055;
                                    let _e2056 = C_1;
                                    param_351 = _e2056;
                                    let _e2057 = a1_;
                                    param_352 = _e2057;
                                    param_353 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_350), (&param_351), (&param_352), (&param_353));
                                    let _e2058 = param_350;
                                    A_1 = _e2058;
                                    let _e2059 = param_351;
                                    C_1 = _e2059;
                                    let _e2060 = A_1;
                                    param_354 = _e2060;
                                    let _e2061 = C_1;
                                    param_355 = _e2061;
                                    let _e2062 = gInT;
                                    param_356 = _e2062;
                                    let _e2063 = gc_1;
                                    param_357 = _e2063;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_354), (&param_355), (&param_356), (&param_357));
                                    let _e2064 = param_354;
                                    A_1 = _e2064;
                                    let _e2065 = param_355;
                                    C_1 = _e2065;
                                    let _e2066 = r5_;
                                    if (_e2066 > 0.45f) {
                                        let _e2068 = r5_;
                                        cx = select(-1f, 1f, (_e2068 > 0.72f));
                                        let _e2071 = r5_;
                                        let _e2073 = r5_;
                                        cy = select(-1f, 1f, ((_e2071 > 0.58f) && (_e2073 < 0.86f)));
                                        let _e2077 = cx;
                                        let _e2078 = cy;
                                        let _e2080 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2077, _e2078) * _e2080);
                                        let _e2082 = p_11;
                                        let _e2083 = cc_1;
                                        let _e2086 = mh;
                                        dl_2 = max((length((_e2082 - _e2083)) / (_e2086 * 0.5f)), 0.000001f);
                                        let _e2090 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2090, 1.6f))));
                                        let _e2095 = A_1;
                                        param_358 = _e2095;
                                        let _e2096 = C_1;
                                        param_359 = _e2096;
                                        let _e2097 = lk;
                                        param_360 = _e2097;
                                        let _e2098 = lc;
                                        param_361 = _e2098;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_358), (&param_359), (&param_360), (&param_361));
                                        let _e2099 = param_358;
                                        A_1 = _e2099;
                                        let _e2100 = param_359;
                                        C_1 = _e2100;
                                    }
                                    let _e2101 = A_1;
                                    innerA = _e2101;
                                    let _e2102 = C_1;
                                    innerC = _e2102;
                                } else {
                                    let _e2103 = (*st_1);
                                    if (_e2103 == 9i) {
                                        let _e2106 = (*outSize_3)[1u];
                                        let _e2108 = (*outSize_3)[0u];
                                        pt = (_e2106 > _e2108);
                                        let _e2110 = pt;
                                        if _e2110 {
                                            let _e2111 = p_11;
                                            local_19 = _e2111.yx;
                                        } else {
                                            let _e2113 = p_11;
                                            local_19 = _e2113;
                                        }
                                        let _e2114 = local_19;
                                        pq = _e2114;
                                        let _e2115 = pt;
                                        if _e2115 {
                                            let _e2116 = (*hp_1);
                                            local_20 = _e2116.yx;
                                        } else {
                                            let _e2118 = (*hp_1);
                                            local_20 = _e2118;
                                        }
                                        let _e2119 = local_20;
                                        hq = _e2119;
                                        let _e2120 = pt;
                                        if _e2120 {
                                            let _e2121 = (*cv_1);
                                            local_21 = _e2121.yx;
                                        } else {
                                            let _e2123 = (*cv_1);
                                            local_21 = _e2123;
                                        }
                                        let _e2124 = local_21;
                                        Cq = (_e2124 * 0.5f);
                                        let _e2126 = seed_3;
                                        param_362 = _e2126;
                                        param_363 = 1f;
                                        let _e2127 = frHv_u0028_f1_u003b_f1_u003b((&param_362), (&param_363));
                                        s0_ = _e2127;
                                        let _e2128 = seed_3;
                                        param_364 = _e2128;
                                        param_365 = 2f;
                                        let _e2129 = frHv_u0028_f1_u003b_f1_u003b((&param_364), (&param_365));
                                        s1_ = _e2129;
                                        let _e2130 = seed_3;
                                        param_366 = _e2130;
                                        param_367 = 3f;
                                        let _e2131 = frHv_u0028_f1_u003b_f1_u003b((&param_366), (&param_367));
                                        s2_ = _e2131;
                                        let _e2132 = seed_3;
                                        param_368 = _e2132;
                                        param_369 = 4f;
                                        let _e2133 = frHv_u0028_f1_u003b_f1_u003b((&param_368), (&param_369));
                                        s3_ = _e2133;
                                        let _e2134 = seed_3;
                                        param_370 = _e2134;
                                        param_371 = 5f;
                                        let _e2135 = frHv_u0028_f1_u003b_f1_u003b((&param_370), (&param_371));
                                        s4_ = _e2135;
                                        let _e2136 = s0_;
                                        let _e2139 = mh;
                                        let _e2143 = unnamed_1.B_P[86i];
                                        let _e2145 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2136)) * _e2139) + ((_e2143 * 0.3f) * _e2145));
                                        let _e2148 = p_11;
                                        param_372 = _e2148;
                                        let _e2149 = (*hp_1);
                                        param_373 = _e2149;
                                        let _e2150 = rP_3;
                                        param_374 = _e2150;
                                        let _e2151 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                        sd = _e2151;
                                        let _e2152 = aa;
                                        param_375 = -(_e2152);
                                        let _e2154 = aa;
                                        param_376 = _e2154;
                                        let _e2155 = sd;
                                        param_377 = _e2155;
                                        let _e2156 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_375), (&param_376), (&param_377));
                                        cov = (1f - _e2156);
                                        let _e2159 = Cq[1u];
                                        let _e2161 = hq[1u];
                                        let _e2163 = (*T);
                                        band_1 = min((_e2159 - _e2161), (_e2163 * 1.9f));
                                        let _e2166 = col_1;
                                        fc = _e2166;
                                        let _e2167 = band_1;
                                        let _e2168 = s1_;
                                        pitch = (_e2167 * mix(1f, 1.28f, _e2168));
                                        let _e2172 = pq[0u];
                                        let _e2173 = pitch;
                                        k_5 = floor(((_e2172 / _e2173) + 0.5f));
                                        let _e2178 = pq[0u];
                                        let _e2179 = k_5;
                                        let _e2180 = pitch;
                                        lx = (_e2178 - (_e2179 * _e2180));
                                        let _e2184 = pq[1u];
                                        let _e2187 = hq[1u];
                                        let _e2188 = band_1;
                                        ly = (abs(_e2184) - (_e2187 + (_e2188 * 0.42f)));
                                        let _e2192 = pitch;
                                        let _e2193 = s2_;
                                        let _e2196 = band_1;
                                        let _e2197 = s2_;
                                        holeHp = vec2<f32>((_e2192 * mix(0.24f, 0.34f, _e2193)), (_e2196 * mix(0.17f, 0.22f, _e2197)));
                                        let _e2201 = lx;
                                        let _e2202 = ly;
                                        let _e2204 = band_1;
                                        let _e2205 = s3_;
                                        param_378 = vec2<f32>(_e2201, _e2202);
                                        let _e2208 = holeHp;
                                        param_379 = _e2208;
                                        param_380 = (_e2204 * mix(0.03f, 0.12f, _e2205));
                                        let _e2209 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_378), (&param_379), (&param_380));
                                        hole = _e2209;
                                        let _e2211 = hq[1u];
                                        let _e2213 = pq[1u];
                                        inBandZ = step(_e2211, abs(_e2213));
                                        let _e2216 = fc;
                                        let _e2217 = aa;
                                        param_381 = -(_e2217);
                                        let _e2219 = aa;
                                        param_382 = _e2219;
                                        let _e2220 = hole;
                                        param_383 = _e2220;
                                        let _e2221 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_381), (&param_382), (&param_383));
                                        let _e2223 = inBandZ;
                                        fc = mix(_e2216, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2221) * _e2223)));
                                        let _e2227 = s4_;
                                        mir_1 = (_e2227 > 0.5f);
                                        let _e2229 = seed_3;
                                        param_384 = _e2229;
                                        param_385 = 6f;
                                        let _e2230 = frHv_u0028_f1_u003b_f1_u003b((&param_384), (&param_385));
                                        sw_1 = (_e2230 > 0.5f);
                                        let _e2232 = band_1;
                                        h_7 = (_e2232 * 0.15f);
                                        let _e2235 = hq[1u];
                                        let _e2236 = band_1;
                                        yl = (_e2235 + (_e2236 * 0.8f));
                                        let _e2239 = mir_1;
                                        if _e2239 {
                                            let _e2241 = hq[0u];
                                            let _e2244 = pq[0u];
                                            local_22 = ((_e2241 * 0.9f) - _e2244);
                                        } else {
                                            let _e2247 = pq[0u];
                                            let _e2249 = hq[0u];
                                            local_22 = (_e2247 + (_e2249 * 0.9f));
                                        }
                                        let _e2252 = local_22;
                                        run_1 = _e2252;
                                        let _e2253 = sw_1;
                                        let _e2255 = run_1;
                                        let _e2257 = pq[1u];
                                        let _e2259 = yl;
                                        param_386 = select(0i, 1i, _e2253);
                                        param_387 = vec2<f32>(_e2255, (abs(_e2257) - _e2259));
                                        let _e2262 = h_7;
                                        param_388 = _e2262;
                                        let _e2263 = (*txtW);
                                        param_389 = _e2263;
                                        let _e2264 = (*zoom_2);
                                        param_390 = _e2264;
                                        let _e2265 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_386), (&param_387), (&param_388), (&param_389), (&param_390));
                                        top = _e2265;
                                        let _e2266 = sw_1;
                                        let _e2268 = run_1;
                                        let _e2270 = pq[1u];
                                        let _e2272 = yl;
                                        param_391 = select(1i, 0i, _e2266);
                                        param_392 = vec2<f32>(_e2268, (abs(_e2270) - _e2272));
                                        let _e2275 = h_7;
                                        param_393 = _e2275;
                                        let _e2276 = (*txtW);
                                        param_394 = _e2276;
                                        let _e2277 = (*zoom_2);
                                        param_395 = _e2277;
                                        let _e2278 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_391), (&param_392), (&param_393), (&param_394), (&param_395));
                                        bot = _e2278;
                                        let _e2280 = pq[1u];
                                        let _e2282 = top;
                                        let _e2283 = bot;
                                        txt_1 = select(_e2283, _e2282, (_e2280 > 0f));
                                        let _e2285 = fc;
                                        let _e2286 = (*txtC);
                                        let _e2287 = txt_1;
                                        let _e2288 = inBandZ;
                                        let _e2291 = pq[0u];
                                        let _e2294 = hq[0u];
                                        fc = mix(_e2285, _e2286, vec3((((_e2287 * _e2288) * step(abs(_e2291), (_e2294 * 0.96f))) * 0.92f)));
                                        let _e2301 = sd;
                                        let _e2305 = (*T);
                                        innerA = (0.35f * exp((-(max(-(_e2301), 0f)) / max((_e2305 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2311 = shadow;
                                        let _e2313 = fc;
                                        fc = (_e2313 * (1f - _e2311));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2315 = cov;
    aOut = (1f - _e2315);
    let _e2317 = cov;
    let _e2318 = innerA;
    aIn = (_e2317 * _e2318);
    let _e2320 = aOut;
    let _e2321 = aIn;
    a_12 = (_e2320 + _e2321);
    let _e2323 = a_12;
    if (_e2323 > 0.0001f) {
        let _e2325 = fc;
        let _e2326 = aOut;
        let _e2328 = innerC;
        let _e2329 = aIn;
        let _e2332 = a_12;
        local_23 = (((_e2325 * _e2326) + (_e2328 * _e2329)) / vec3(_e2332));
    } else {
        let _e2335 = fc;
        local_23 = _e2335;
    }
    let _e2336 = local_23;
    rgb_2 = _e2336;
    let _e2337 = rgb_2;
    let _e2338 = a_12;
    return vec4<f32>(_e2337.x, _e2337.y, _e2337.z, _e2338);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_2: ptr<function, vec2<f32>>, g_2: ptr<function, FrameGeo>, outSize_4: ptr<function, vec2<f32>>, zoom_3: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_396: vec2<f32>;
    var param_397: vec2<f32>;
    var param_398: vec2<f32>;
    var param_399: f32;
    var param_400: i32;
    var param_401: vec2<f32>;
    var param_402: vec2<f32>;
    var param_403: f32;
    var param_404: vec4<f32>;
    var param_405: vec3<f32>;

    let _e483 = (*dO_2);
    param_396 = _e483;
    let _e485 = (*g_2).cen;
    param_397 = _e485;
    let _e487 = (*g_2).hp;
    param_398 = _e487;
    let _e489 = (*g_2).T;
    param_399 = _e489;
    let _e491 = (*g_2).st;
    param_400 = _e491;
    let _e492 = (*outSize_4);
    param_401 = _e492;
    let _e494 = (*g_2).cv;
    param_402 = _e494;
    let _e495 = (*zoom_3);
    param_403 = _e495;
    let _e496 = (*txtW_1);
    param_404 = _e496;
    let _e497 = (*txtC_1);
    param_405 = _e497;
    let _e498 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404), (&param_405));
    return _e498;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_1: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_5: vec3<f32>;

    m_5 = vec3<f32>(1f, 1f, 1f);
    let _e471 = (*st_2);
    if (_e471 == 2i) {
        m_5 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e473 = (*st_2);
        if (_e473 == 3i) {
            m_5 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e475 = (*st_2);
            if (_e475 == 4i) {
                m_5 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e477 = (*st_2);
                if (_e477 == 5i) {
                    m_5 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e479 = (*st_2);
                    if (_e479 == 6i) {
                        m_5 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e481 = (*st_2);
                        if (_e481 == 7i) {
                            m_5 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e483 = (*st_2);
                            if (_e483 == 9i) {
                                let _e485 = (*pt_1);
                                m_5 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e485));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e488 = m_5;
    let _e489 = (*T_1);
    return (_e488 * _e489);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_5: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_3: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_406: i32;
    var param_407: f32;
    var param_408: bool;
    var scx: f32;
    var scy: f32;
    var local_24: f32;
    var phi_521_: bool;
    var phi_591_: bool;

    let _e479 = (*enabled);
    phi_521_ = _e479;
    if _e479 {
        let _e482 = unnamed_1.B_P[80i];
        phi_521_ = (_e482 > 0.5f);
    }
    let _e485 = phi_521_;
    g_3.on = _e485;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e492 = (*outSize_5);
    g_3.cv = _e492;
    let _e495 = g_3.on;
    if !(_e495) {
        let _e497 = g_3;
        return _e497;
    }
    let _e500 = unnamed_1.B_P[82i];
    eq = (_e500 > 0.5f);
    let _e504 = unnamed_1.B_P[80i];
    g_3.st = i32((_e504 + 0.5f));
    let _e509 = (*outSize_5)[0u];
    let _e511 = (*outSize_5)[1u];
    let _e515 = unnamed_1.B_P[81i];
    g_3.T = (min(_e509, _e511) * (0.012f + (0.2f * _e515)));
    let _e521 = (*outSize_5)[1u];
    let _e523 = (*outSize_5)[0u];
    let _e526 = g_3.st;
    param_406 = _e526;
    let _e528 = g_3.T;
    param_407 = _e528;
    param_408 = (_e521 > _e523);
    let _e529 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_406), (&param_407), (&param_408));
    mg = _e529;
    let _e530 = eq;
    if _e530 {
        let _e531 = (*canvasSize);
        g_3.cv = _e531;
        let _e534 = (*canvasSize)[0u];
        let _e535 = (_e534 < 0.5f);
        phi_591_ = _e535;
        if !(_e535) {
            let _e538 = (*canvasSize)[1u];
            phi_591_ = (_e538 < 0.5f);
        }
        let _e541 = phi_591_;
        if _e541 {
            let _e543 = (*outSize_5)[0u];
            let _e545 = mg[0u];
            let _e549 = (*outSize_5)[1u];
            let _e551 = mg[1u];
            let _e554 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e543 + (2f * _e545)), ((_e549 + _e551) + _e554)) + vec2(0.5f)));
        }
    }
    let _e562 = (*outSize_5)[0u];
    let _e564 = mg[0u];
    let _e568 = (*outSize_5)[0u];
    scx = ((_e562 - (2f * _e564)) / _e568);
    let _e571 = (*outSize_5)[1u];
    let _e573 = mg[1u];
    let _e576 = mg[2u];
    let _e579 = (*outSize_5)[1u];
    scy = (((_e571 - _e573) - _e576) / _e579);
    let _e581 = eq;
    if _e581 {
        local_24 = 1f;
    } else {
        let _e582 = scx;
        let _e583 = scy;
        local_24 = max(min(_e582, _e583), 0.05f);
    }
    let _e586 = local_24;
    g_3.sc = _e586;
    let _e589 = mg[2u];
    let _e591 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e589 - _e591) * 0.5f));
    let _e596 = (*outSize_5);
    let _e599 = g_3.sc;
    g_3.hp = ((_e596 * 0.5f) * _e599);
    let _e602 = g_3;
    return _e602;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_6: vec2<f32>;
    var fg: FrameGeo;
    var param_409: vec2<f32>;
    var param_410: vec2<f32>;
    var param_411: bool;
    var cvSize: vec2<f32>;
    var size_3: vec2<f32>;
    var dO_3: vec2<f32>;
    var dU: vec2<f32>;
    var local_25: vec2<f32>;
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp_3: vec2<f32>;
    var uv_8: vec2<f32>;
    var fuv_3: vec2<f32>;
    var frL: vec4<f32>;
    var param_412: vec2<f32>;
    var param_413: FrameGeo;
    var param_414: vec2<f32>;
    var param_415: f32;
    var param_416: vec4<f32>;
    var param_417: vec3<f32>;
    var param_418: vec4<f32>;
    var param_419: vec2<f32>;
    var param_420: vec2<f32>;
    var param_421: f32;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var fo: vec3<f32>;
    var local_26: vec3<f32>;
    var param_422: vec3<f32>;
    var param_423: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_424: vec4<f32>;
    var base_1: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var dv_1: vec2<f32>;
    var ak: f32;
    var ab_1: vec3<f32>;
    var o_1: vec2<f32>;
    var da: vec2<f32>;
    var db: vec2<f32>;
    var ua: vec2<f32>;
    var ub: vec2<f32>;
    var param_425: vec4<f32>;
    var param_426: vec4<f32>;
    var param_427: vec3<f32>;
    var param_428: vec2<f32>;
    var param_429: vec2<f32>;
    var param_430: vec2<f32>;
    var param_431: vec2<f32>;
    var param_432: vec4<f32>;
    var org: vec3<f32>;
    var c_12: vec3<f32>;
    var t_3: vec2<f32>;
    var bl_1: vec3<f32>;
    var param_433: vec4<f32>;
    var param_434: vec4<f32>;
    var param_435: vec4<f32>;
    var param_436: vec4<f32>;
    var lod_7: f32;
    var bl_2: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var param_437: vec3<f32>;
    var param_438: vec2<f32>;
    var param_439: vec2<f32>;
    var texLong: f32;
    var c0_: vec3<f32>;
    var bl_3: vec3<f32>;
    var param_440: vec2<f32>;
    var param_441: f32;
    var param_442: vec2<f32>;
    var param_443: f32;
    var gc_2: vec3<f32>;
    var hb_1: vec3<f32>;
    var param_444: vec2<f32>;
    var param_445: f32;
    var param_446: vec2<f32>;
    var param_447: f32;
    var d0_: vec3<f32>;
    var bd: vec3<f32>;
    var param_448: vec2<f32>;
    var param_449: f32;
    var param_450: vec2<f32>;
    var param_451: f32;
    var lbd: f32;
    var bs: vec3<f32>;
    var scr: vec3<f32>;
    var soft: vec3<f32>;
    var lunaH: f32;
    var d_2: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_27: f32;
    var w_3: f32;
    var b0_: vec3<f32>;
    var S: vec3<f32>;
    var t_4: f32;
    var edge: f32;
    var q_7: vec3<f32>;
    var lc_1: vec3<f32>;
    var o_2: vec3<f32>;
    var yo: f32;
    var cc_2: vec3<f32>;
    var co: vec3<f32>;
    var n_1: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var lin: vec3<f32>;
    var param_452: vec3<f32>;
    var lin0_: vec3<f32>;
    var fr_2: f32;
    var fo_1: f32;
    var fl: vec3<f32>;
    var param_453: vec2<f32>;
    var param_454: vec2<f32>;
    var risk: f32;
    var param_455: vec3<f32>;
    var param_456: f32;
    var param_457: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_3: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_458: vec3<f32>;
    var param_459: vec3<f32>;
    var param_460: vec3<f32>;
    var param_461: vec3<f32>;
    var param_462: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_463: vec3<f32>;
    var param_464: vec3<f32>;
    var param_465: vec3<f32>;
    var param_466: vec3<f32>;
    var param_467: vec3<bool>;
    var w_4: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var fd: f32;
    var fog: vec3<f32>;
    var param_468: f32;
    var g0_: f32;
    var satM: f32;
    var k_6: f32;
    var dk_1: f32;
    var gl2_1: f32;
    var param_469: vec3<f32>;
    var param_470: vec2<f32>;
    var param_471: f32;
    var param_472: vec2<f32>;
    var param_473: f32;
    var param_474: f32;
    var param_475: f32;
    var hsv: vec3<f32>;
    var param_476: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
    var param_477: f32;
    var param_478: f32;
    var param_479: f32;
    var param_480: f32;
    var param_481: f32;
    var param_482: f32;
    var param_483: f32;
    var param_484: f32;
    var param_485: f32;
    var param_486: f32;
    var param_487: f32;
    var param_488: f32;
    var param_489: f32;
    var param_490: f32;
    var param_491: f32;
    var param_492: f32;
    var param_493: f32;
    var param_494: f32;
    var param_495: f32;
    var param_496: f32;
    var param_497: f32;
    var param_498: f32;
    var param_499: f32;
    var param_500: f32;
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
    var param_517: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_518: f32;
    var hc3_: vec3<f32>;
    var param_519: f32;
    var mc3_: vec3<f32>;
    var param_520: f32;
    var ct: vec3<f32>;
    var lo: f32;
    var lc_2: f32;
    var cn3_: vec3<f32>;
    var co_1: f32;
    var cn: f32;
    var lq_1: f32;
    var budget: f32;
    var allow: f32;
    var xq: f32;
    var yq: f32;
    var local_28: f32;
    var q_8: vec3<f32>;
    var param_521: f32;
    var param_522: i32;
    var param_523: f32;
    var param_524: i32;
    var param_525: f32;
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
    var param_526: vec2<f32>;
    var param_527: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_528: f32;
    var param_529: f32;
    var param_530: f32;
    var param_531: f32;
    var ampL: f32;
    var param_532: f32;
    var param_533: f32;
    var param_534: f32;
    var param_535: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_536: vec2<f32>;
    var param_537: f32;
    var gmode: f32;
    var local_29: f32;
    var colAmt: f32;
    var amul: f32;
    var local_30: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_6460_: bool;
    var phi_6628_: bool;
    var phi_6634_: bool;
    var phi_6640_: bool;
    var phi_6656_: bool;
    var phi_6666_: bool;
    var phi_6676_: bool;
    var phi_6686_: bool;
    var phi_7133_: bool;
    var phi_7363_: bool;
    var phi_8366_: bool;
    var phi_8374_: bool;

    let _e749 = gl_GlobalInvocationID_1;
    let _e752 = unnamed.TILE;
    gid = (_e749.xy + _e752.xy);
    let _e757 = unnamed_4.B_X.outW;
    let _e760 = unnamed_4.B_X.outH;
    outSize_6 = vec2<f32>(_e757, _e760);
    let _e764 = unnamed_4.B_X.canvasW;
    let _e767 = unnamed_4.B_X.canvasH;
    let _e771 = unnamed_4.B_X.frOn;
    let _e773 = outSize_6;
    param_409 = _e773;
    param_410 = vec2<f32>(_e764, _e767);
    param_411 = (_e771 > 0.5f);
    let _e774 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_409), (&param_410), (&param_411));
    fg = _e774;
    let _e776 = fg.cv;
    cvSize = _e776;
    let _e778 = gid[0u];
    let _e781 = cvSize[0u];
    let _e782 = (f32(_e778) >= _e781);
    phi_6460_ = _e782;
    if !(_e782) {
        let _e785 = gid[1u];
        let _e788 = cvSize[1u];
        phi_6460_ = (f32(_e785) >= _e788);
    }
    let _e791 = phi_6460_;
    if _e791 {
        return;
    }
    let _e792 = textureDimensions(T_src, 0i);
    let _e797 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e792).x)), f32(bitcast<u32>(vec2<i32>(_e797).y)));
    let _e804 = gid[0u];
    let _e808 = cvSize[0u];
    let _e812 = cvSize[1u];
    let _e815 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e804) + 0.5f) - (0.5f * _e808)), (((0.5f * _e812) - f32(_e815)) - 0.5f));
    let _e821 = fg.on;
    if _e821 {
        let _e822 = dO_3;
        let _e824 = fg.cen;
        let _e827 = fg.sc;
        local_25 = ((_e822 - _e824) / vec2(_e827));
    } else {
        let _e830 = dO_3;
        local_25 = _e830;
    }
    let _e831 = local_25;
    dU = _e831;
    let _e833 = dU[0u];
    let _e835 = dU[1u];
    dP = vec2<f32>(_e833, -(_e835));
    let _e838 = dP;
    let _e841 = unnamed_4.B_X.offX;
    let _e844 = unnamed_4.B_X.offY;
    dd = (_e838 + vec2<f32>(_e841, _e844));
    let _e847 = size_3;
    let _e851 = unnamed_4.B_X.m0_;
    let _e853 = dd[0u];
    let _e857 = unnamed_4.B_X.m1_;
    let _e859 = dd[1u];
    let _e864 = unnamed_4.B_X.m2_;
    let _e866 = dd[0u];
    let _e870 = unnamed_4.B_X.m3_;
    let _e872 = dd[1u];
    sp_3 = ((_e847 * 0.5f) + vec2<f32>(((_e851 * _e853) + (_e857 * _e859)), ((_e864 * _e866) + (_e870 * _e872))));
    let _e877 = sp_3;
    let _e878 = size_3;
    uv_8 = (_e877 / _e878);
    let _e880 = dP;
    let _e881 = outSize_6;
    fuv_3 = ((_e880 / _e881) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e886 = fg.on;
    if _e886 {
        let _e889 = unnamed_4.B_X.ftw0_;
        let _e892 = unnamed_4.B_X.ftw1_;
        let _e895 = unnamed_4.B_X.ftw2_;
        let _e899 = unnamed_4.B_X.ftc0_;
        let _e902 = unnamed_4.B_X.ftc1_;
        let _e905 = unnamed_4.B_X.ftc2_;
        let _e907 = dO_3;
        param_412 = _e907;
        let _e908 = fg;
        param_413 = _e908;
        let _e909 = outSize_6;
        param_414 = _e909;
        param_415 = 1f;
        param_416 = vec4<f32>(_e889, _e892, _e895, 1f);
        param_417 = vec3<f32>(_e899, _e902, _e905);
        let _e910 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_412), (&param_413), (&param_414), (&param_415), (&param_416), (&param_417));
        frL = _e910;
        let _e913 = unnamed_4.B_X.frEdge;
        if (_e913 > 0.5f) {
            let _e915 = frL;
            param_418 = _e915;
            let _e916 = dO_3;
            param_419 = _e916;
            let _e918 = fg.cv;
            param_420 = _e918;
            param_421 = 1f;
            let _e919 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_418), (&param_419), (&param_420), (&param_421));
            frL = _e919;
        }
    }
    let _e921 = fuv_3[0u];
    let _e922 = (_e921 >= 0f);
    phi_6628_ = _e922;
    if _e922 {
        let _e924 = fuv_3[0u];
        phi_6628_ = (_e924 <= 1f);
    }
    let _e927 = phi_6628_;
    phi_6634_ = _e927;
    if _e927 {
        let _e929 = fuv_3[1u];
        phi_6634_ = (_e929 >= 0f);
    }
    let _e932 = phi_6634_;
    phi_6640_ = _e932;
    if _e932 {
        let _e934 = fuv_3[1u];
        phi_6640_ = (_e934 <= 1f);
    }
    let _e937 = phi_6640_;
    inCrop = _e937;
    let _e938 = size_3;
    ep = (vec2(1.5f) / _e938);
    let _e941 = inCrop;
    let _e942 = !(_e941);
    phi_6656_ = _e942;
    if !(_e942) {
        let _e945 = uv_8[0u];
        let _e947 = ep[0u];
        phi_6656_ = (_e945 < -(_e947));
    }
    let _e951 = phi_6656_;
    phi_6666_ = _e951;
    if !(_e951) {
        let _e954 = uv_8[1u];
        let _e956 = ep[1u];
        phi_6666_ = (_e954 < -(_e956));
    }
    let _e960 = phi_6666_;
    phi_6676_ = _e960;
    if !(_e960) {
        let _e963 = uv_8[0u];
        let _e965 = ep[0u];
        phi_6676_ = (_e963 > (1f + _e965));
    }
    let _e969 = phi_6676_;
    phi_6686_ = _e969;
    if !(_e969) {
        let _e972 = uv_8[1u];
        let _e974 = ep[1u];
        phi_6686_ = (_e972 > (1f + _e974));
    }
    let _e978 = phi_6686_;
    if _e978 {
        let _e980 = fg.on;
        if !(_e980) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e982 = gid;
            let _e985 = unnamed.TILE;
            let _e989 = bgc;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e982) - bitcast<vec2<i32>>(_e985.xy)), _e989);
            return;
        }
        let _e990 = frL;
        fo = clamp(_e990.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e993 = gid;
        let _e996 = unnamed.TILE;
        let _e1000 = fo;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e993) - bitcast<vec2<i32>>(_e996.xy)), vec4<f32>(_e1000.x, _e1000.y, _e1000.z, 1f));
        return;
    }
    let _e1006 = size_3[0u];
    let _e1008 = size_3[1u];
    maxdim = max(_e1006, _e1008);
    let _e1010 = uv_8;
    let _e1011 = textureSampleLevel(T_src, sLin, _e1010, 0f);
    param_424 = _e1011;
    let _e1012 = srcFix_u0028_vf4_u003b((&param_424));
    wide0_ = _e1012.xyz;
    let _e1014 = wide0_;
    base_1 = clamp(_e1014, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1018 = unnamed_4.B_X.r4_;
    if (_e1018 > 0.5f) {
        let _e1020 = wide0_;
        let _e1021 = base_1;
        let _e1025 = wide0_[0u];
        let _e1027 = wide0_[1u];
        let _e1029 = wide0_[2u];
        wide = (clamp((_e1020 - _e1021), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1025, min(_e1027, _e1029)))));
    }
    pmV = 0f;
    let _e1037 = unnamed_1.B_P[38i];
    if (_e1037 > 0f) {
        let _e1039 = fuv_3;
        dv_1 = (_e1039 - vec2(0.5f));
        let _e1044 = unnamed_1.B_P[38i];
        ak = (_e1044 * 0.012f);
        let _e1046 = base_1;
        ab_1 = _e1046;
        let _e1049 = unnamed_4.B_X.offX;
        let _e1052 = unnamed_4.B_X.offY;
        o_1 = vec2<f32>(_e1049, _e1052);
        let _e1054 = fuv_3;
        let _e1055 = dv_1;
        let _e1056 = ak;
        let _e1061 = outSize_6;
        let _e1063 = o_1;
        da = ((((_e1054 + (_e1055 * _e1056)) - vec2(0.5f)) * _e1061) + _e1063);
        let _e1065 = fuv_3;
        let _e1066 = dv_1;
        let _e1067 = ak;
        let _e1072 = outSize_6;
        let _e1074 = o_1;
        db = ((((_e1065 - (_e1066 * _e1067)) - vec2(0.5f)) * _e1072) + _e1074);
        let _e1076 = size_3;
        let _e1080 = unnamed_4.B_X.m0_;
        let _e1082 = da[0u];
        let _e1086 = unnamed_4.B_X.m1_;
        let _e1088 = da[1u];
        let _e1093 = unnamed_4.B_X.m2_;
        let _e1095 = da[0u];
        let _e1099 = unnamed_4.B_X.m3_;
        let _e1101 = da[1u];
        let _e1106 = size_3;
        ua = (((_e1076 * 0.5f) + vec2<f32>(((_e1080 * _e1082) + (_e1086 * _e1088)), ((_e1093 * _e1095) + (_e1099 * _e1101)))) / _e1106);
        let _e1108 = size_3;
        let _e1112 = unnamed_4.B_X.m0_;
        let _e1114 = db[0u];
        let _e1118 = unnamed_4.B_X.m1_;
        let _e1120 = db[1u];
        let _e1125 = unnamed_4.B_X.m2_;
        let _e1127 = db[0u];
        let _e1131 = unnamed_4.B_X.m3_;
        let _e1133 = db[1u];
        let _e1138 = size_3;
        ub = (((_e1108 * 0.5f) + vec2<f32>(((_e1112 * _e1114) + (_e1118 * _e1120)), ((_e1125 * _e1127) + (_e1131 * _e1133)))) / _e1138);
        let _e1140 = ua;
        let _e1141 = textureSampleLevel(T_src, sLin, _e1140, 0f);
        param_425 = _e1141;
        let _e1142 = srcFix_u0028_vf4_u003b((&param_425));
        ab_1[0u] = clamp(_e1142.x, 0f, 1f);
        let _e1146 = ub;
        let _e1147 = textureSampleLevel(T_src, sLin, _e1146, 0f);
        param_426 = _e1147;
        let _e1148 = srcFix_u0028_vf4_u003b((&param_426));
        ab_1[2u] = clamp(_e1148.z, 0f, 1f);
        let _e1152 = base_1;
        let _e1153 = ab_1;
        let _e1156 = unnamed_1.B_P[39i];
        base_1 = mix(_e1152, _e1153, vec3(_e1156));
    }
    let _e1161 = unnamed_4.B_X.m0_;
    let _e1164 = unnamed_4.B_X.m1_;
    let _e1167 = unnamed_4.B_X.m2_;
    let _e1170 = unnamed_4.B_X.m3_;
    let _e1172 = base_1;
    param_427 = _e1172;
    let _e1173 = uv_8;
    param_428 = _e1173;
    let _e1174 = fuv_3;
    param_429 = _e1174;
    let _e1175 = outSize_6;
    param_430 = _e1175;
    let _e1176 = size_3;
    param_431 = _e1176;
    param_432 = vec4<f32>(_e1161, _e1164, _e1167, _e1170);
    let _e1177 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_427), (&param_428), (&param_429), (&param_430), (&param_431), (&param_432));
    base_1 = _e1177;
    let _e1178 = base_1;
    org = _e1178;
    let _e1179 = base_1;
    c_12 = _e1179;
    let _e1182 = unnamed_1.B_P[6i];
    if (_e1182 > 0f) {
        let _e1185 = outSize_6[0u];
        let _e1187 = outSize_6[1u];
        let _e1191 = unnamed_4.B_X.grainScale;
        let _e1197 = unnamed_4.B_X.grainScale;
        let _e1198 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1185, _e1187) * _e1191) / 1600f))) / (_e1198 * _e1197));
        let _e1202 = uv_8;
        let _e1204 = t_3[0u];
        let _e1207 = textureSampleLevel(T_src, sLin, (_e1202 + vec2<f32>(_e1204, 0f)), 0f);
        param_433 = _e1207;
        let _e1208 = srcFix_u0028_vf4_u003b((&param_433));
        let _e1211 = uv_8;
        let _e1213 = t_3[0u];
        let _e1216 = textureSampleLevel(T_src, sLin, (_e1211 - vec2<f32>(_e1213, 0f)), 0f);
        param_434 = _e1216;
        let _e1217 = srcFix_u0028_vf4_u003b((&param_434));
        let _e1221 = uv_8;
        let _e1223 = t_3[1u];
        let _e1226 = textureSampleLevel(T_src, sLin, (_e1221 + vec2<f32>(0f, _e1223)), 0f);
        param_435 = _e1226;
        let _e1227 = srcFix_u0028_vf4_u003b((&param_435));
        let _e1231 = uv_8;
        let _e1233 = t_3[1u];
        let _e1236 = textureSampleLevel(T_src, sLin, (_e1231 - vec2<f32>(0f, _e1233)), 0f);
        param_436 = _e1236;
        let _e1237 = srcFix_u0028_vf4_u003b((&param_436));
        bl_1 = ((((clamp(_e1208.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1217.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1227.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1237.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1242 = c_12;
        let _e1243 = bl_1;
        let _e1247 = unnamed_1.B_P[6i];
        let _e1250 = c_12;
        c_12 = (_e1250 + (((_e1242 - _e1243) * _e1247) * 2f));
    }
    let _e1254 = unnamed_1.B_P[7i];
    if (abs(_e1254) > 0.001f) {
        let _e1257 = maxdim;
        lod_7 = clamp(log2((_e1257 / 120f)), 2f, 9f);
        let _e1261 = uv_8;
        let _e1262 = lod_7;
        let _e1265 = unnamed_4.B_X.blurScale;
        let _e1268 = textureSampleLevel(T_blurT, sLin, _e1261, max((_e1262 - _e1265), 0f));
        bl_2 = clamp(_e1268.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1271 = c_12;
        lb = dot(_e1271, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1273 = bl_2;
        lbl = dot(_e1273, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1275 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1275, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1283 = lb;
        let _e1284 = lbl;
        let _e1288 = unnamed_1.B_P[7i];
        let _e1291 = mm;
        let _e1293 = c_12;
        c_12 = (_e1293 + vec3(((((_e1283 - _e1284) * _e1288) * 1.6f) * _e1291)));
    }
    let _e1298 = unnamed_4.B_X.r0_;
    if (_e1298 > 0.5f) {
        let _e1300 = c_12;
        param_437 = _e1300;
        let _e1301 = uv_8;
        param_438 = _e1301;
        let _e1302 = fuv_3;
        param_439 = _e1302;
        let _e1303 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_437), (&param_438), (&param_439));
        c_12 = _e1303;
    }
    let _e1306 = unnamed_1.B_P[20i];
    let _e1307 = (_e1306 > 0f);
    phi_7133_ = _e1307;
    if !(_e1307) {
        let _e1311 = unnamed_1.B_P[26i];
        phi_7133_ = (_e1311 > 0f);
    }
    let _e1314 = phi_7133_;
    if _e1314 {
        let _e1315 = maxdim;
        texLong = _e1315;
        let _e1318 = unnamed_1.B_P[20i];
        if (_e1318 > 0f) {
            let _e1320 = c_12;
            c0_ = _e1320;
            let _e1321 = texLong;
            let _e1324 = unnamed_1.B_P[21i];
            let _e1330 = uv_8;
            param_440 = _e1330;
            param_441 = clamp(log2((_e1321 * (0.012f + (0.05f * _e1324)))), 2f, 9f);
            let _e1331 = size_3;
            param_442 = _e1331;
            let _e1334 = unnamed_4.B_X.blurScale;
            param_443 = _e1334;
            let _e1335 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_440), (&param_441), (&param_442), (&param_443));
            bl_3 = _e1335;
            let _e1336 = bl_3;
            let _e1337 = bl_3;
            gc_2 = (_e1336 * smoothstep(0.2f, 0.85f, dot(_e1337, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1341 = c_12;
            let _e1344 = gc_2;
            let _e1347 = unnamed_1.B_P[20i];
            c_12 = (vec3(1f) - ((vec3(1f) - _e1341) * (vec3(1f) - clamp(((_e1344 * _e1347) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1356 = c_12;
            let _e1357 = bl_3;
            let _e1360 = unnamed_1.B_P[20i];
            c_12 = mix(_e1356, _e1357, vec3((_e1360 * 0.18f)));
            let _e1364 = c0_;
            let _e1365 = c_12;
            let _e1368 = unnamed_1.B_P[22i];
            c_12 = mix(_e1364, _e1365, vec3(_e1368));
        }
        let _e1373 = unnamed_1.B_P[26i];
        if (_e1373 > 0f) {
            let _e1375 = texLong;
            let _e1378 = unnamed_1.B_P[27i];
            let _e1384 = uv_8;
            param_444 = _e1384;
            param_445 = clamp(log2((_e1375 * (0.012f + (0.036f * _e1378)))), 2f, 9f);
            let _e1385 = size_3;
            param_446 = _e1385;
            let _e1388 = unnamed_4.B_X.blurScale;
            param_447 = _e1388;
            let _e1389 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_444), (&param_445), (&param_446), (&param_447));
            hb_1 = _e1389;
            let _e1390 = hb_1;
            let _e1396 = unnamed_1.B_P[26i];
            let _e1400 = unnamed_1.B_P[28i];
            let _e1403 = c_12;
            c_12 = (_e1403 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1390, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1396) * _e1400) * 0.6f));
        }
    }
    let _e1407 = unnamed_1.B_P[23i];
    if (_e1407 > 0f) {
        let _e1409 = c_12;
        d0_ = _e1409;
        let _e1410 = maxdim;
        let _e1413 = unnamed_1.B_P[24i];
        let _e1419 = uv_8;
        param_448 = _e1419;
        param_449 = clamp(log2((_e1410 * (0.01f + (0.075f * _e1413)))), 2f, 9f);
        let _e1420 = size_3;
        param_450 = _e1420;
        let _e1423 = unnamed_4.B_X.blurScale;
        param_451 = _e1423;
        let _e1424 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_448), (&param_449), (&param_450), (&param_451));
        bd = _e1424;
        let _e1425 = bd;
        lbd = dot(_e1425, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1427 = lbd;
        let _e1429 = bd;
        let _e1432 = unnamed_1.B_P[23i];
        let _e1439 = unnamed_1.B_P[23i];
        bs = (mix(vec3(_e1427), _e1429, vec3((1f + (0.3f * _e1432)))) * (1f + (0.45f * _e1439)));
        let _e1443 = c_12;
        let _e1446 = bs;
        let _e1449 = unnamed_1.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1443) * (vec3(1f) - clamp((_e1446 * (0.85f * _e1449)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1458 = c_12;
        let _e1459 = bd;
        let _e1462 = unnamed_1.B_P[23i];
        soft = mix(_e1458, _e1459, vec3((0.62f * _e1462)));
        let _e1466 = scr;
        let _e1467 = soft;
        c_12 = mix(_e1466, _e1467, vec3(0.45f));
        let _e1470 = c_12;
        let _e1471 = c_12;
        let _e1476 = unnamed_1.B_P[23i];
        c_12 = mix(_e1470, vec3(dot(_e1471, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1476)));
        let _e1480 = d0_;
        let _e1481 = c_12;
        let _e1484 = unnamed_1.B_P[25i];
        c_12 = mix(_e1480, _e1481, vec3(_e1484));
    }
    lunaH = 0f;
    let _e1489 = unnamed_4.B_X.mnR;
    if (_e1489 > 0f) {
        let _e1491 = sp_3;
        let _e1494 = unnamed_4.B_X.mnX;
        let _e1497 = unnamed_4.B_X.mnY;
        let _e1499 = size_3;
        let _e1505 = unnamed_4.B_X.mnR;
        let _e1506 = maxdim;
        d_2 = (length((_e1491 - (vec2<f32>(_e1494, _e1497) * _e1499))) / (_e1505 * _e1506));
        let _e1509 = wide0_;
        y0_ = dot(clamp(_e1509, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1512 = d_2;
        let _e1515 = unnamed_4.B_X.mnHalo;
        let _e1518 = (_e1512 < (1.35f + (1.6f * _e1515)));
        phi_7363_ = _e1518;
        if _e1518 {
            let _e1519 = y0_;
            let _e1522 = unnamed_4.B_X.mnRing;
            phi_7363_ = (_e1519 > _e1522);
        }
        let _e1525 = phi_7363_;
        if _e1525 {
            let _e1528 = unnamed_4.B_X.mnLow;
            let _e1531 = unnamed_4.B_X.mnRing;
            gap = max((_e1528 - _e1531), 0.001f);
            let _e1536 = unnamed_4.B_X.mnT;
            let _e1539 = unnamed_4.B_X.mnLow;
            let _e1542 = unnamed_4.B_X.mnMid;
            let _e1546 = unnamed_4.B_X.mnK;
            let _e1551 = unnamed_4.B_X.mnRing;
            let _e1552 = gap;
            low = max((_e1536 * pow((_e1539 / _e1542), _e1546)), (_e1551 + (0.08f * _e1552)));
            let _e1556 = y0_;
            let _e1559 = unnamed_4.B_X.mnLow;
            if (_e1556 > _e1559) {
                let _e1563 = unnamed_4.B_X.mnT;
                let _e1564 = y0_;
                let _e1567 = unnamed_4.B_X.mnMid;
                let _e1571 = unnamed_4.B_X.mnK;
                let _e1574 = low;
                local_27 = max((_e1563 * pow((_e1564 / _e1567), _e1571)), _e1574);
            } else {
                let _e1578 = unnamed_4.B_X.mnRing;
                let _e1579 = y0_;
                let _e1582 = unnamed_4.B_X.mnRing;
                let _e1584 = low;
                let _e1587 = unnamed_4.B_X.mnRing;
                let _e1590 = gap;
                local_27 = (_e1578 + (((_e1579 - _e1582) * (_e1584 - _e1587)) / _e1590));
            }
            let _e1593 = local_27;
            y1_ = _e1593;
            let _e1596 = unnamed_4.B_X.mnHalo;
            let _e1599 = d_2;
            let _e1604 = unnamed_1.B_P[50i];
            let _e1611 = unnamed_1.B_P[23i];
            let _e1614 = unnamed_1.B_P[25i];
            w_3 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e1596)), _e1599)) * (1f - clamp((_e1604 * 8f), 0f, 1f))) * (1f - clamp((_e1611 * _e1614), 0f, 1f)));
            let _e1619 = y1_;
            let _e1620 = y0_;
            let _e1623 = w_3;
            let _e1626 = c_12;
            c_12 = (_e1626 * (1f + (((_e1619 / _e1620) - 1f) * _e1623)));
            let _e1628 = wide0_;
            b0_ = clamp(_e1628, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1632 = unnamed_4.B_X.mnRing;
            let _e1635 = unnamed_4.B_X.mnSkyR;
            let _e1638 = unnamed_4.B_X.mnSkyR;
            let _e1643 = unnamed_4.B_X.mnSkyB;
            let _e1649 = unnamed_4.B_X.mnSkyB;
            S = (vec3<f32>(_e1635, (((1f - (0.2126f * _e1638)) - (0.0722f * _e1643)) / 0.7152f), _e1649) * _e1632);
            let _e1652 = y0_;
            let _e1655 = unnamed_4.B_X.mnRing;
            let _e1657 = gap;
            t_4 = ((_e1652 - _e1655) / _e1657);
            let _e1661 = unnamed_4.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1661 > 0f));
            let _e1664 = S;
            let _e1665 = b0_;
            let _e1666 = S;
            let _e1668 = y1_;
            let _e1671 = unnamed_4.B_X.mnRing;
            let _e1673 = y0_;
            let _e1676 = unnamed_4.B_X.mnRing;
            let _e1681 = b0_;
            let _e1682 = y1_;
            let _e1683 = y0_;
            let _e1687 = w_3;
            let _e1688 = t_4;
            let _e1691 = y0_;
            let _e1694 = unnamed_4.B_X.mnLow;
            let _e1698 = unnamed_4.B_X.mnMid;
            let _e1701 = unnamed_4.B_X.mnLow;
            let _e1703 = gap;
            let _e1710 = edge;
            let _e1712 = edge;
            let _e1713 = d_2;
            let _e1717 = c_12;
            c_12 = (_e1717 + (((_e1664 + ((_e1665 - _e1666) * ((_e1668 - _e1671) / (_e1673 - _e1676)))) - (_e1681 * (_e1682 / _e1683))) * (((_e1687 * smoothstep(0f, 0.3f, _e1688)) * (1f - smoothstep(0f, 1f, ((_e1691 - _e1694) / max((_e1698 - _e1701), (0.35f * _e1703)))))) * smoothstep((_e1710 - 0.11f), _e1712, _e1713))));
            let _e1719 = w_3;
            let _e1722 = unnamed_4.B_X.mnDim;
            let _e1724 = t_4;
            lunaH = ((_e1719 * _e1722) * min(_e1724, 1f));
        }
    }
    let _e1729 = unnamed_4.B_X.lutAmt;
    if (_e1729 > 0f) {
        let _e1731 = c_12;
        q_7 = ((clamp(_e1731, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1736 = q_7;
        let _e1737 = textureSampleLevel(T_lut, sLin, _e1736, 0f);
        lc_1 = _e1737.xyz;
        let _e1739 = c_12;
        let _e1740 = lc_1;
        let _e1741 = c_12;
        let _e1745 = unnamed_4.B_X.lutAmt;
        o_2 = (_e1739 + ((_e1740 - _e1741) * _e1745));
        let _e1750 = unnamed_4.B_X.lutAmt;
        if (_e1750 > 1f) {
            let _e1752 = o_2;
            yo = dot(_e1752, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1754 = c_12;
            let _e1755 = c_12;
            cc_2 = (_e1754 - vec3(dot(_e1755, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1759 = o_2;
            let _e1760 = yo;
            co = (_e1759 - vec3(_e1760));
            let _e1763 = cc_2;
            n_1 = length(_e1763);
            let _e1765 = n_1;
            if (_e1765 > 0.00001f) {
                let _e1767 = cc_2;
                let _e1768 = n_1;
                u_1 = (_e1767 / vec3(_e1768));
                let _e1771 = lc_1;
                let _e1772 = lc_1;
                let _e1776 = u_1;
                pf = min(dot((_e1771 - vec3(dot(_e1772, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1776), 0f);
                let _e1779 = co;
                let _e1780 = u_1;
                po = dot(_e1779, _e1780);
                let _e1782 = po;
                let _e1783 = pf;
                if (_e1782 < _e1783) {
                    let _e1785 = pf;
                    let _e1786 = po;
                    let _e1788 = u_1;
                    let _e1790 = co;
                    co = (_e1790 + (_e1788 * (_e1785 - _e1786)));
                }
            }
            let _e1792 = yo;
            let _e1793 = co;
            o_2 = (vec3(_e1792) + _e1793);
        }
        let _e1796 = o_2;
        c_12 = clamp(_e1796, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e1798 = c_12;
    param_452 = _e1798;
    let _e1799 = toLin22_u0028_vf3_u003b((&param_452));
    lin = _e1799;
    let _e1802 = unnamed_1.B_P[0i];
    let _e1804 = lin;
    lin = (_e1804 * exp2(_e1802));
    let _e1808 = unnamed_1.B_P[8i];
    let _e1812 = lin[0u];
    lin[0u] = (_e1812 * (1f + (_e1808 * 0.3f)));
    let _e1817 = unnamed_1.B_P[8i];
    let _e1821 = lin[2u];
    lin[2u] = (_e1821 * (1f - (_e1817 * 0.3f)));
    let _e1826 = unnamed_1.B_P[9i];
    let _e1830 = lin[1u];
    lin[1u] = (_e1830 * (1f - (_e1826 * 0.15f)));
    let _e1835 = unnamed_1.B_P[9i];
    let _e1839 = lin[0u];
    lin[0u] = (_e1839 * (1f + (_e1835 * 0.05f)));
    let _e1844 = unnamed_1.B_P[9i];
    let _e1848 = lin[2u];
    lin[2u] = (_e1848 * (1f + (_e1844 * 0.05f)));
    let _e1853 = unnamed_1.B_P[17i];
    if (_e1853 > 0f) {
        let _e1855 = lin;
        lin0_ = _e1855;
        let _e1856 = fuv_3;
        fr_2 = (length((_e1856 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
        let _e1860 = fr_2;
        let _e1863 = unnamed_1.B_P[18i];
        fo_1 = exp(-(pow((_e1860 / (0.35f + (0.65f * _e1863))), 2f)));
        let _e1870 = lin;
        fl = pow(max(_e1870, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
        let _e1873 = lin;
        let _e1876 = unnamed_1.B_P[17i];
        let _e1878 = fo_1;
        let _e1883 = fl;
        let _e1886 = unnamed_1.B_P[17i];
        let _e1888 = fo_1;
        lin = ((_e1873 * (1f - ((0.8f * _e1876) * (1f - _e1878)))) + (_e1883 * ((2.3f * _e1886) * _e1888)));
        let _e1892 = lin0_;
        let _e1893 = lin;
        let _e1896 = unnamed_1.B_P[19i];
        lin = mix(_e1892, _e1893, vec3(_e1896));
    }
    let _e1901 = unnamed_1.B_P[29i];
    if (_e1901 > 0f) {
        let _e1903 = fuv_3;
        param_453 = _e1903;
        let _e1904 = outSize_6;
        param_454 = _e1904;
        let _e1905 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_453), (&param_454));
        let _e1908 = unnamed_1.B_P[34i];
        let _e1910 = lin;
        lin = (_e1910 + (_e1905 * _e1908));
    }
    let _e1914 = unnamed_1.B_P[17i];
    let _e1917 = unnamed_1.B_P[19i];
    let _e1921 = unnamed_1.B_P[0i];
    let _e1927 = unnamed_1.B_P[29i];
    let _e1931 = unnamed_1.B_P[34i];
    let _e1936 = unnamed_1.B_P[26i];
    let _e1940 = unnamed_1.B_P[28i];
    let _e1945 = unnamed_1.B_P[20i];
    let _e1949 = unnamed_1.B_P[22i];
    let _e1954 = unnamed_1.B_P[23i];
    let _e1958 = unnamed_1.B_P[25i];
    risk = clamp(((((((_e1914 * _e1917) + (0.35f * max(_e1921, 0f))) + ((0.5f * _e1927) * _e1931)) + ((0.4f * _e1936) * _e1940)) + ((0.3f * _e1945) * _e1949)) + ((0.25f * _e1954) * _e1958)), 0f, 1f);
    let _e1962 = risk;
    if (_e1962 > 0f) {
        let _e1964 = risk;
        let _e1967 = lin;
        param_455 = _e1967;
        param_456 = (1f - (0.45f * _e1964));
        let _e1968 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_455), (&param_456));
        lin = _e1968;
    }
    let _e1969 = lin;
    param_457 = _e1969;
    let _e1970 = toSrgb22_u0028_vf3_u003b((&param_457));
    c_12 = _e1970;
    let _e1973 = unnamed_1.B_P[4i];
    wp = (1f - (_e1973 * 0.2f));
    let _e1978 = unnamed_1.B_P[5i];
    bp = (-(_e1978) * 0.1f);
    let _e1981 = c_12;
    let _e1982 = bp;
    let _e1985 = wp;
    let _e1986 = bp;
    c_12 = ((_e1981 - vec3(_e1982)) / vec3((_e1985 - _e1986)));
    let _e1990 = c_12;
    l_4 = dot(_e1990, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1992 = l_4;
    sm_1 = pow(clamp((1f - _e1992), 0f, 1f), 2f);
    let _e1996 = l_4;
    hm = pow(clamp(_e1996, 0f, 1f), 2f);
    let _e2001 = unnamed_1.B_P[3i];
    let _e2003 = sm_1;
    let _e2005 = c_12;
    c_12 = (_e2005 + vec3(((_e2001 * 0.3f) * _e2003)));
    let _e2010 = unnamed_1.B_P[2i];
    let _e2012 = hm;
    let _e2014 = c_12;
    c_12 = (_e2014 + vec3(((_e2010 * 0.3f) * _e2012)));
    let _e2017 = c_12;
    c_12 = max(_e2017, vec3<f32>(0f, 0f, 0f));
    let _e2021 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e2021, 0.25f, 0.7f), 0.6f);
    let _e2024 = c_12;
    cc_3 = clamp(_e2024, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2026 = cc_3;
    let _e2028 = pv;
    let _e2031 = cc_3;
    let _e2032 = pv;
    let _e2036 = pv;
    let _e2042 = pv;
    let _e2044 = cc_3;
    param_458 = _e2044;
    param_459 = vec3(_e2042);
    let _e2045 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_458), (&param_459));
    param_460 = vec3<f32>(0f, 0f, 0f);
    param_461 = vec3<f32>(1f, 1f, 1f);
    param_462 = _e2045;
    let _e2046 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_460), (&param_461), (&param_462));
    tt_5 = mix(((_e2026 * 0.5f) / vec3(_e2028)), (vec3(0.5f) + (((_e2031 - vec3(_e2032)) * 0.5f) / vec3((1f - _e2036)))), _e2046);
    let _e2048 = tt_5;
    let _e2049 = tt_5;
    let _e2051 = tt_5;
    ss = ((_e2048 * _e2049) * (vec3(3f) - (_e2051 * 2f)));
    let _e2056 = ss;
    let _e2058 = pv;
    let _e2060 = pv;
    let _e2061 = ss;
    let _e2065 = pv;
    let _e2070 = ss;
    param_463 = _e2070;
    param_464 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e2071 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_463), (&param_464));
    param_465 = vec3<f32>(0f, 0f, 0f);
    param_466 = vec3<f32>(1f, 1f, 1f);
    param_467 = _e2071;
    let _e2072 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_465), (&param_466), (&param_467));
    sc_4 = mix(((_e2056 * 2f) * _e2058), (vec3(_e2060) + (((_e2061 - vec3(0.5f)) * 2f) * (1f - _e2065))), _e2072);
    let _e2074 = c_12;
    let _e2075 = sc_4;
    let _e2078 = unnamed_1.B_P[1i];
    c_12 = mix(_e2074, _e2075, vec3(clamp(_e2078, 0f, 1f)));
    let _e2084 = unnamed_1.B_P[1i];
    if (_e2084 < 0f) {
        let _e2086 = c_12;
        let _e2087 = pv;
        let _e2091 = pv;
        let _e2092 = pv;
        w_4 = (vec3(1f) - clamp((abs((_e2086 - vec3(_e2087))) / vec3(max(_e2091, (1f - _e2092)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2100 = c_12;
        let _e2101 = pv;
        let _e2105 = unnamed_1.B_P[1i];
        let _e2108 = w_4;
        c_12 = mix(_e2100, vec3(_e2101), (_e2108 * (-(_e2105) * 0.5f)));
    }
    let _e2113 = unnamed_1.B_P[15i];
    if (_e2113 > 0f) {
        let _e2117 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e2117, 0.7f)));
        let _e2121 = c_12;
        let _e2122 = kn;
        over = max((_e2121 - vec3(_e2122)), vec3<f32>(0f, 0f, 0f));
        let _e2126 = c_12;
        let _e2127 = over;
        let _e2129 = kn;
        let _e2131 = over;
        let _e2132 = kn;
        c_12 = ((_e2126 - _e2127) + (tanh((_e2131 / vec3((1f - _e2132)))) * (1f - _e2129)));
    }
    let _e2141 = unnamed_1.B_P[14i];
    if (_e2141 > 0f) {
        let _e2145 = unnamed_1.B_P[14i];
        let _e2148 = unnamed_4.B_X.imgBlack;
        fd = (_e2145 * clamp((1f - (_e2148 / 0.14f)), 0.3f, 1f));
        let _e2155 = unnamed_1.B_P[74i];
        param_468 = (_e2155 / 360f);
        let _e2157 = hue2rgb_u0028_f1_u003b((&param_468));
        let _e2161 = unnamed_1.B_P[75i];
        fog = mix(vec3<f32>(1f, 1f, 1f), (_e2157 * 1.15f), vec3((clamp(_e2161, 0f, 1f) * 0.8f)));
        let _e2166 = c_12;
        let _e2167 = fd;
        let _e2171 = fd;
        let _e2173 = c_12;
        let _e2179 = fog;
        c_12 = ((_e2166 * (1f - (_e2167 * 0.04f))) + ((pow(clamp((vec3(1f) - _e2173), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e2171 * 0.17f)) * _e2179));
    }
    let _e2182 = c_12;
    g0_ = dot(_e2182, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2185 = c_12[0u];
    let _e2187 = c_12[1u];
    let _e2189 = c_12[2u];
    let _e2193 = c_12[0u];
    let _e2195 = c_12[1u];
    let _e2197 = c_12[2u];
    satM = (max(_e2185, max(_e2187, _e2189)) - min(_e2193, min(_e2195, _e2197)));
    let _e2203 = unnamed_1.B_P[10i];
    let _e2207 = unnamed_1.B_P[11i];
    let _e2208 = satM;
    k_6 = ((1f + _e2203) * (1f + (_e2207 * (1f - clamp((_e2208 * 1.5f), 0f, 1f)))));
    let _e2215 = k_6;
    dk_1 = (_e2215 - 1f);
    let _e2217 = dk_1;
    if (_e2217 > 0f) {
        let _e2219 = g0_;
        let _e2223 = g0_;
        let _e2228 = dk_1;
        dk_1 = (_e2228 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2219))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2223)))));
    }
    let _e2230 = dk_1;
    k_6 = (1f + _e2230);
    let _e2232 = g0_;
    let _e2234 = c_12;
    let _e2235 = k_6;
    c_12 = max(mix(vec3(_e2232), _e2234, vec3(_e2235)), vec3<f32>(0f, 0f, 0f));
    let _e2241 = unnamed_1.B_P[17i];
    if (_e2241 > 0f) {
        let _e2243 = c_12;
        gl2_1 = dot(_e2243, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2245 = c_12;
        let _e2246 = gl2_1;
        let _e2248 = gl2_1;
        let _e2253 = unnamed_1.B_P[17i];
        let _e2257 = unnamed_1.B_P[19i];
        c_12 = mix(_e2245, vec3(_e2246), vec3((((smoothstep(0.7f, 1.05f, _e2248) * 0.55f) * _e2253) * _e2257)));
    }
    let _e2261 = c_12;
    param_469 = _e2261;
    let _e2262 = uv_8;
    param_470 = _e2262;
    let _e2265 = unnamed_4.B_X.skinGain;
    param_471 = _e2265;
    let _e2266 = size_3;
    param_472 = _e2266;
    let _e2269 = unnamed_4.B_X.blurScale;
    param_473 = _e2269;
    let _e2272 = unnamed_4.B_X.r2_;
    param_474 = _e2272;
    param_475 = 0f;
    let _e2273 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_469), (&param_470), (&param_471), (&param_472), (&param_473), (&param_474), (&param_475));
    c_12 = _e2273;
    let _e2276 = unnamed_4.B_X.hslAny;
    if (_e2276 > 0.5f) {
        let _e2278 = c_12;
        param_476 = clamp(_e2278, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2280 = rgb2hsv_u0028_vf3_u003b((&param_476));
        hsv = _e2280;
        let _e2282 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2282);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2285 = hsv[0u];
        param_477 = _e2285;
        param_478 = 0f;
        let _e2288 = unnamed_1.B_P[90i];
        param_479 = _e2288;
        let _e2291 = unnamed_1.B_P[98i];
        param_480 = _e2291;
        let _e2294 = unnamed_1.B_P[106i];
        param_481 = _e2294;
        let _e2295 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_477), (&param_478), (&param_479), (&param_480), (&param_481));
        let _e2296 = d_3;
        d_3 = (_e2296 + _e2295);
        let _e2299 = hsv[0u];
        param_482 = _e2299;
        param_483 = 30f;
        let _e2302 = unnamed_1.B_P[91i];
        param_484 = _e2302;
        let _e2305 = unnamed_1.B_P[99i];
        param_485 = _e2305;
        let _e2308 = unnamed_1.B_P[107i];
        param_486 = _e2308;
        let _e2309 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_482), (&param_483), (&param_484), (&param_485), (&param_486));
        let _e2310 = d_3;
        d_3 = (_e2310 + _e2309);
        let _e2313 = hsv[0u];
        param_487 = _e2313;
        param_488 = 60f;
        let _e2316 = unnamed_1.B_P[92i];
        param_489 = _e2316;
        let _e2319 = unnamed_1.B_P[100i];
        param_490 = _e2319;
        let _e2322 = unnamed_1.B_P[108i];
        param_491 = _e2322;
        let _e2323 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_487), (&param_488), (&param_489), (&param_490), (&param_491));
        let _e2324 = d_3;
        d_3 = (_e2324 + _e2323);
        let _e2327 = hsv[0u];
        param_492 = _e2327;
        param_493 = 120f;
        let _e2330 = unnamed_1.B_P[93i];
        param_494 = _e2330;
        let _e2333 = unnamed_1.B_P[101i];
        param_495 = _e2333;
        let _e2336 = unnamed_1.B_P[109i];
        param_496 = _e2336;
        let _e2337 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_492), (&param_493), (&param_494), (&param_495), (&param_496));
        let _e2338 = d_3;
        d_3 = (_e2338 + _e2337);
        let _e2341 = hsv[0u];
        param_497 = _e2341;
        param_498 = 180f;
        let _e2344 = unnamed_1.B_P[94i];
        param_499 = _e2344;
        let _e2347 = unnamed_1.B_P[102i];
        param_500 = _e2347;
        let _e2350 = unnamed_1.B_P[110i];
        param_501 = _e2350;
        let _e2351 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_497), (&param_498), (&param_499), (&param_500), (&param_501));
        let _e2352 = d_3;
        d_3 = (_e2352 + _e2351);
        let _e2355 = hsv[0u];
        param_502 = _e2355;
        param_503 = 240f;
        let _e2358 = unnamed_1.B_P[95i];
        param_504 = _e2358;
        let _e2361 = unnamed_1.B_P[103i];
        param_505 = _e2361;
        let _e2364 = unnamed_1.B_P[111i];
        param_506 = _e2364;
        let _e2365 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_502), (&param_503), (&param_504), (&param_505), (&param_506));
        let _e2366 = d_3;
        d_3 = (_e2366 + _e2365);
        let _e2369 = hsv[0u];
        param_507 = _e2369;
        param_508 = 280f;
        let _e2372 = unnamed_1.B_P[96i];
        param_509 = _e2372;
        let _e2375 = unnamed_1.B_P[104i];
        param_510 = _e2375;
        let _e2378 = unnamed_1.B_P[112i];
        param_511 = _e2378;
        let _e2379 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_507), (&param_508), (&param_509), (&param_510), (&param_511));
        let _e2380 = d_3;
        d_3 = (_e2380 + _e2379);
        let _e2383 = hsv[0u];
        param_512 = _e2383;
        param_513 = 320f;
        let _e2386 = unnamed_1.B_P[97i];
        param_514 = _e2386;
        let _e2389 = unnamed_1.B_P[105i];
        param_515 = _e2389;
        let _e2392 = unnamed_1.B_P[113i];
        param_516 = _e2392;
        let _e2393 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_512), (&param_513), (&param_514), (&param_515), (&param_516));
        let _e2394 = d_3;
        d_3 = (_e2394 + _e2393);
        let _e2397 = hsv[0u];
        let _e2399 = d_3[0u];
        let _e2400 = sw_2;
        hsv[0u] = fract((_e2397 + (((_e2399 * _e2400) * 30f) / 360f)));
        let _e2408 = hsv[1u];
        let _e2410 = d_3[1u];
        let _e2411 = sw_2;
        hsv[1u] = clamp((_e2408 * (1f + (_e2410 * _e2411))), 0f, 1f);
        let _e2418 = hsv[2u];
        let _e2420 = d_3[2u];
        let _e2421 = sw_2;
        hsv[2u] = clamp((_e2418 * (1f + ((_e2420 * _e2421) * 0.5f))), 0f, 1f);
        let _e2428 = hsv;
        param_517 = _e2428;
        let _e2429 = hsv2rgb_u0028_vf3_u003b((&param_517));
        c_12 = _e2429;
    }
    let _e2432 = unnamed_1.B_P[75i];
    let _e2433 = (_e2432 > 0f);
    phi_8366_ = _e2433;
    if !(_e2433) {
        let _e2437 = unnamed_1.B_P[77i];
        phi_8366_ = (_e2437 > 0f);
    }
    let _e2440 = phi_8366_;
    phi_8374_ = _e2440;
    if !(_e2440) {
        let _e2444 = unnamed_1.B_P[79i];
        phi_8374_ = (_e2444 > 0f);
    }
    let _e2447 = phi_8374_;
    if _e2447 {
        let _e2448 = c_12;
        c_12 = max(_e2448, vec3<f32>(0f, 0f, 0f));
        let _e2450 = c_12;
        lq = dot(clamp(_e2450, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2453 = lq;
        shM = pow(clamp((1f - _e2453), 0f, 1f), 1.4f);
        let _e2457 = lq;
        hiM = pow(clamp(_e2457, 0f, 1f), 1.4f);
        let _e2460 = lq;
        mdM = (1f - abs(((2f * _e2460) - 1f)));
        let _e2465 = mdM;
        let _e2466 = mdM;
        let _e2468 = mdM;
        mdM = ((_e2465 * _e2466) * (3f - (2f * _e2468)));
        let _e2474 = unnamed_1.B_P[74i];
        param_518 = (_e2474 / 360f);
        let _e2476 = hue2rgb_u0028_f1_u003b((&param_518));
        sc3_ = _e2476;
        let _e2479 = unnamed_1.B_P[76i];
        param_519 = (_e2479 / 360f);
        let _e2481 = hue2rgb_u0028_f1_u003b((&param_519));
        hc3_ = _e2481;
        let _e2484 = unnamed_1.B_P[78i];
        param_520 = (_e2484 / 360f);
        let _e2486 = hue2rgb_u0028_f1_u003b((&param_520));
        mc3_ = _e2486;
        let _e2487 = c_12;
        let _e2488 = sc3_;
        let _e2493 = unnamed_1.B_P[75i];
        let _e2495 = shM;
        let _e2502 = hc3_;
        let _e2507 = unnamed_1.B_P[77i];
        let _e2509 = hiM;
        let _e2516 = mc3_;
        let _e2521 = unnamed_1.B_P[79i];
        let _e2523 = mdM;
        ct = (((_e2487 * (vec3(1f) + ((_e2488 - vec3(1f)) * min(((_e2493 * 0.9f) * _e2495), 1f)))) * (vec3(1f) + ((_e2502 - vec3(1f)) * min(((_e2507 * 0.4f) * _e2509), 1f)))) * (vec3(1f) + ((_e2516 - vec3(1f)) * min(((_e2521 * 0.7f) * _e2523), 1f))));
        let _e2530 = ct;
        let _e2531 = c_12;
        let _e2533 = ct;
        c_12 = (_e2530 * min((dot(_e2531, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2533, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2541 = unnamed_4.B_X.capOn;
    if (_e2541 > 0.5f) {
        let _e2543 = org;
        lo = dot(_e2543, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2545 = c_12;
        lc_2 = dot(_e2545, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2547 = c_12;
        let _e2548 = lc_2;
        cn3_ = (_e2547 - vec3(_e2548));
        let _e2551 = org;
        let _e2552 = lo;
        co_1 = length((_e2551 - vec3(_e2552)));
        let _e2556 = cn3_;
        cn = length(_e2556);
        let _e2558 = cn;
        if (_e2558 > 0.0001f) {
            let _e2560 = lc_2;
            lq_1 = clamp(_e2560, 0f, 1f);
            let _e2562 = lq_1;
            let _e2565 = lq_1;
            let _e2571 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2562)) * clamp((_e2565 / 0.4f), 0.2f, 1f)) * _e2571);
            let _e2573 = co_1;
            let _e2576 = unnamed_4.B_X.capY;
            let _e2578 = budget;
            allow = ((_e2573 * _e2576) + _e2578);
            let _e2580 = cn;
            let _e2581 = allow;
            xq = (_e2580 / _e2581);
            let _e2583 = xq;
            if (_e2583 < 0.7f) {
                let _e2585 = xq;
                local_28 = _e2585;
            } else {
                let _e2586 = xq;
                local_28 = (0.7f + (0.3f * tanh(((_e2586 - 0.7f) / 0.3f))));
            }
            let _e2592 = local_28;
            yq = _e2592;
            let _e2593 = lc_2;
            let _e2594 = cn3_;
            let _e2595 = yq;
            let _e2596 = allow;
            let _e2598 = cn;
            c_12 = (vec3(_e2593) + (_e2594 * ((_e2595 * _e2596) / _e2598)));
        }
    }
    let _e2605 = unnamed_4.B_X.curveOn;
    if (_e2605 > 0.5f) {
        let _e2607 = c_12;
        q_8 = clamp(_e2607, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2610 = q_8[0u];
        param_521 = _e2610;
        let _e2611 = tbl_u0028_f1_u003b((&param_521));
        param_522 = 256i;
        let _e2613 = q_8[1u];
        param_523 = _e2613;
        let _e2614 = tbl_1_u0028_i1_u003b_f1_u003b((&param_522), (&param_523));
        param_524 = 512i;
        let _e2616 = q_8[2u];
        param_525 = _e2616;
        let _e2617 = tbl_1_u0028_i1_u003b_f1_u003b((&param_524), (&param_525));
        c_12 = vec3<f32>(_e2611, _e2614, _e2617);
    }
    let _e2619 = fuv_3;
    r_5 = (length((_e2619 - vec2(0.5f))) * 1.4142f);
    let _e2626 = unnamed_1.B_P[16i];
    let _e2628 = r_5;
    let _e2632 = c_12;
    c_12 = (_e2632 * (1f + ((_e2626 * 0.8f) * smoothstep(0.25f, 1f, _e2628))));
    let _e2636 = unnamed_1.B_P[35i];
    if (_e2636 > 0f) {
        let _e2639 = fuv_3[0u];
        let _e2641 = fuv_3[1u];
        let _e2644 = outSize_6;
        let _e2647 = outSize_6[0u];
        let _e2649 = outSize_6[1u];
        dq = ((vec2<f32>(_e2639, (1f - _e2641)) * _e2644) / vec2(max(_e2647, _e2649)));
        let _e2653 = dq;
        let _e2656 = unnamed_4.B_X.dustLod;
        let _e2657 = textureSampleLevel(T_dustT, sDust, _e2653, _e2656);
        D = _e2657;
        let _e2660 = unnamed_1.B_P[35i];
        w1_2 = smoothstep(0f, 0.5f, _e2660);
        let _e2664 = unnamed_1.B_P[35i];
        w2_ = smoothstep(0.3f, 1f, _e2664);
        let _e2667 = D[0u];
        let _e2668 = w1_2;
        let _e2671 = D[1u];
        let _e2672 = w2_;
        lt = clamp(((_e2667 * _e2668) + (_e2671 * _e2672)), 0f, 1f);
        let _e2677 = D[2u];
        let _e2678 = w1_2;
        let _e2681 = D[3u];
        let _e2682 = w2_;
        dkk = clamp(((_e2677 * _e2678) + (_e2681 * _e2682)), 0f, 1f);
        let _e2686 = c_12;
        let _e2687 = lt;
        let _e2690 = unnamed_1.B_P[35i];
        let _e2696 = unnamed_1.B_P[36i];
        c_12 = mix(_e2686, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2687 * (0.3f + (0.55f * _e2690))) * _e2696)));
        let _e2700 = dkk;
        let _e2703 = unnamed_1.B_P[35i];
        let _e2709 = unnamed_1.B_P[36i];
        let _e2712 = c_12;
        c_12 = (_e2712 * (1f - ((_e2700 * (0.3f + (0.45f * _e2703))) * _e2709)));
    }
    let _e2716 = unnamed_4.B_X.r4_;
    if (_e2716 > 0.5f) {
        let _e2718 = org;
        let _e2719 = org;
        co_2 = (_e2718 - vec3(dot(_e2719, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2723 = c_12;
        cf_1 = clamp(_e2723, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2725 = cf_1;
        let _e2727 = cf_1;
        cf_1 = (_e2727 - vec3(dot(_e2725, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2730 = cf_1;
        let _e2731 = co_2;
        let _e2733 = co_2;
        let _e2734 = co_2;
        keep = clamp((dot(_e2730, _e2731) / max(dot(_e2733, _e2734), 0.0001f)), 0f, 1f);
        let _e2739 = keep;
        let _e2742 = unnamed_4.B_X.r0_;
        let _e2748 = unnamed_1.B_P[23i];
        let _e2751 = unnamed_1.B_P[25i];
        let _e2756 = wide;
        wide = (_e2756 * ((_e2739 * select(1f, 0f, (_e2742 > 0.5f))) * (1f - clamp((_e2748 * _e2751), 0f, 1f))));
    }
    let _e2760 = unnamed_1.B_P[40i];
    if (_e2760 > 0f) {
        let _e2762 = c_12;
        cg = clamp(_e2762, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2764 = cg;
        lum_1 = dot(_e2764, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2766 = dU;
        let _e2767 = outSize_6;
        let _e2772 = unnamed_4.B_X.grainScale;
        posFull = ((_e2766 + (_e2767 * 0.5f)) * _e2772);
        let _e2774 = posFull;
        param_526 = (_e2774 / vec2(1024f));
        let _e2779 = unnamed_4.B_X.grainLod;
        param_527 = _e2779;
        let _e2780 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_526), (&param_527));
        gt = _e2780;
        let _e2782 = gt[0u];
        g3_ = vec3(_e2782);
        let _e2786 = unnamed_1.B_P[43i];
        if (_e2786 > 0f) {
            let _e2790 = unnamed_1.B_P[43i];
            let _e2794 = gt[0u];
            let _e2799 = unnamed_1.B_P[43i];
            let _e2801 = gt;
            g3_ = ((vec3(_e2794) * sqrt((1f - _e2790))) + (_e2801.yzw * sqrt(_e2799)));
        }
        let _e2805 = lum_1;
        param_528 = _e2805;
        let _e2806 = grainCurve_u0028_f1_u003b((&param_528));
        let _e2809 = cg[0u];
        param_529 = _e2809;
        let _e2810 = grainCurve_u0028_f1_u003b((&param_529));
        let _e2812 = cg[1u];
        param_530 = _e2812;
        let _e2813 = grainCurve_u0028_f1_u003b((&param_530));
        let _e2815 = cg[2u];
        param_531 = _e2815;
        let _e2816 = grainCurve_u0028_f1_u003b((&param_531));
        curve = mix(vec3(_e2806), vec3<f32>(_e2810, _e2813, _e2816), vec3(0.85f));
        let _e2822 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e2822 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2826 = g3_;
        let _e2827 = curve;
        let _e2831 = unnamed_1.B_P[40i];
        let _e2833 = ampL;
        let _e2837 = unnamed_4.B_X.grainGain;
        let _e2839 = lum_1;
        param_532 = _e2839;
        let _e2842 = unnamed_1.B_P[47i];
        param_533 = _e2842;
        let _e2845 = unnamed_1.B_P[48i];
        param_534 = _e2845;
        let _e2848 = unnamed_1.B_P[49i];
        param_535 = _e2848;
        let _e2849 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_532), (&param_533), (&param_534), (&param_535));
        let _e2852 = c_12;
        c_12 = (_e2852 + ((_e2826 * _e2827) * ((((_e2831 * 0.117f) * _e2833) * _e2837) * _e2849)));
    }
    let _e2856 = unnamed_1.B_P[71i];
    if (_e2856 > 0f) {
        let _e2858 = c_12;
        cg_1 = clamp(_e2858, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2860 = cg_1;
        lum_2 = dot(_e2860, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2862 = dU;
        let _e2863 = outSize_6;
        let _e2868 = unnamed_4.B_X.grainScale;
        posFull_1 = ((_e2862 + (_e2863 * 0.5f)) * _e2868);
        let _e2870 = posFull_1;
        param_536 = (_e2870 / vec2(1024f));
        let _e2875 = unnamed_4.B_X.dzGrainLod;
        param_537 = _e2875;
        let _e2876 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_536), (&param_537));
        gt_1 = _e2876;
        let _e2879 = unnamed_1.B_P[73i];
        if (_e2879 < 0.5f) {
            local_29 = 2f;
        } else {
            let _e2883 = unnamed_1.B_P[73i];
            local_29 = floor((_e2883 + 0.5f));
        }
        let _e2886 = local_29;
        gmode = _e2886;
        let _e2887 = gmode;
        colAmt = select(0.017f, 0.25f, (_e2887 > 3.5f));
        let _e2890 = gmode;
        if (_e2890 < 1.5f) {
            local_30 = 0.8f;
        } else {
            let _e2892 = gmode;
            let _e2894 = gmode;
            local_30 = select(1f, 1.6f, ((_e2892 > 2.5f) && (_e2894 < 3.5f)));
        }
        let _e2898 = local_30;
        amul = _e2898;
        let _e2899 = colAmt;
        let _e2903 = gt_1[0u];
        let _e2906 = colAmt;
        let _e2908 = gt_1;
        g3_1 = ((vec3(_e2903) * sqrt((1f - _e2899))) + (_e2908.yzw * sqrt(_e2906)));
        let _e2912 = lum_2;
        let _e2916 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e2912))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e2916))));
        let _e2921 = g3_1;
        let _e2924 = unnamed_1.B_P[71i];
        let _e2926 = amul;
        let _e2930 = unnamed_4.B_X.dzGrainGain;
        let _e2932 = tw_3;
        let _e2935 = c_12;
        c_12 = (_e2935 + (_e2921 * ((((_e2924 * 0.085f) * _e2926) * _e2930) * _e2932)));
    }
    let _e2937 = c_12;
    res = clamp(_e2937, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2939 = frL;
    frC = clamp(_e2939.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2942 = wide;
    let _e2943 = res;
    res = (_e2943 + _e2942);
    let _e2946 = fg.on;
    if _e2946 {
        let _e2947 = res;
        let _e2948 = frC;
        let _e2950 = frL[3u];
        res = mix(_e2947, _e2948, vec3(_e2950));
    }
    let _e2953 = gid;
    let _e2956 = unnamed.TILE;
    let _e2960 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2953) - bitcast<vec2<i32>>(_e2956.xy)), vec4<f32>(_e2960.x, _e2960.y, _e2960.z, 1f));
    return;
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_13: ptr<function, vec3<f32>>, b_5: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e469 = (*a_13);
    let _e470 = (*b_5);
    return (_e469 <= _e470);
}

fn s2l_u0028_vf3_u003b(c_13: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo_1: vec3<f32>;
    var hi: vec3<f32>;
    var param_538: vec3<f32>;
    var param_539: vec3<f32>;
    var param_540: vec3<f32>;
    var param_541: vec3<f32>;
    var param_542: vec3<bool>;

    let _e475 = (*c_13);
    lo_1 = (_e475 / vec3(12.92f));
    let _e478 = (*c_13);
    hi = pow(((max(_e478, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e485 = (*c_13);
    param_538 = _e485;
    param_539 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e486 = c_le_u0028_vf3_u003b_vf3_u003b((&param_538), (&param_539));
    let _e487 = hi;
    param_540 = _e487;
    let _e488 = lo_1;
    param_541 = _e488;
    param_542 = _e486;
    let _e489 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_540), (&param_541), (&param_542));
    return _e489;
}

fn s2lx_u0028_vf3_u003b(c_14: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_543: vec3<f32>;

    let _e469 = (*c_14);
    let _e471 = (*c_14);
    param_543 = abs(_e471);
    let _e473 = s2l_u0028_vf3_u003b((&param_543));
    return (sign(_e469) * _e473);
}

fn l2s1_u0028_f1_u003b(v_6: ptr<function, f32>) -> f32 {
    var local_31: f32;

    let _e469 = (*v_6);
    if (_e469 <= 0.0031308f) {
        let _e471 = (*v_6);
        local_31 = (_e471 * 12.92f);
    } else {
        let _e473 = (*v_6);
        local_31 = ((1.055f * pow(_e473, 0.41666666f)) - 0.055f);
    }
    let _e477 = local_31;
    return _e477;
}

fn srgb2p3_u0028_vf3_u003b(c_15: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_544: vec3<f32>;
    var p_12: vec3<f32>;
    var param_545: f32;
    var param_546: f32;
    var param_547: f32;

    let _e474 = (*c_15);
    param_544 = _e474;
    let _e475 = s2lx_u0028_vf3_u003b((&param_544));
    l_5 = _e475;
    let _e476 = l_5;
    let _e478 = l_5;
    let _e480 = l_5;
    p_12 = vec3<f32>(dot(_e476, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e478, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e480, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e484 = p_12[0u];
    param_545 = clamp(_e484, 0f, 1f);
    let _e486 = l2s1_u0028_f1_u003b((&param_545));
    let _e488 = p_12[1u];
    param_546 = clamp(_e488, 0f, 1f);
    let _e490 = l2s1_u0028_f1_u003b((&param_546));
    let _e492 = p_12[2u];
    param_547 = clamp(_e492, 0f, 1f);
    let _e494 = l2s1_u0028_f1_u003b((&param_547));
    return vec3<f32>(_e486, _e490, _e494);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
