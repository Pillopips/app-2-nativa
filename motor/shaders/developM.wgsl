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
@group(0) @binding(2)
var T_lut: texture_3d<f32>;
@group(0) @binding(7)
var T_dustT: texture_2d<f32>;
@group(2) @binding(2)
var sDust: sampler;
@group(1) @binding(3)
var<storage> unnamed_6: BB3_;
@group(1) @binding(4)
var<storage> unnamed_7: BB4_;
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
    let _e465 = (*a);
    let _e466 = (*b);
    let _e467 = (*c);
    return select(_e465, _e466, _e467);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e464 = (*a_1);
    let _e465 = (*b_1);
    return (_e464 >= _e465);
}

fn grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e472 = (*uv);
    let _e473 = (*cell);
    f = (_e472 - _e473);
    let _e475 = (*cell);
    let _e477 = (*cell);
    let _e479 = (*cell);
    let _e481 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e475, vec2<f32>(127.1f, 311.7f)), dot(_e477, vec2<f32>(269.5f, 183.3f)), dot(_e479, vec2<f32>(419.2f, 371.9f)), dot(_e481, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e487 = f;
    let _e488 = f;
    let _e491 = h;
    param = _e491.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e493 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e493;
    let _e494 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e496 = h;
    f = (mix(_e487, (vec2(1f) - _e488), _e494) + _e496.zw);
    let _e499 = f;
    let _e500 = (*lod);
    let _e501 = textureSampleLevel(T_dzGrainT, sGrain, _e499, _e500);
    return _e501;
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

    let _e489 = (*uv_1);
    cell_1 = floor(_e489);
    let _e491 = (*uv_1);
    let _e492 = cell_1;
    f_1 = (_e491 - _e492);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e495 = f_1[0u];
    if (_e495 < 0.07f) {
        nb[0u] = -1f;
        let _e499 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e499 / 0.07f)));
    } else {
        let _e505 = f_1[0u];
        if (_e505 > 0.93f) {
            nb[0u] = 1f;
            let _e509 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e509) / 0.07f)));
        }
    }
    let _e516 = f_1[1u];
    if (_e516 < 0.07f) {
        nb[1u] = -1f;
        let _e520 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e520 / 0.07f)));
    } else {
        let _e526 = f_1[1u];
        if (_e526 > 0.93f) {
            nb[1u] = 1f;
            let _e530 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e530) / 0.07f)));
        }
    }
    let _e536 = w1_;
    let _e537 = w1_;
    let _e539 = w1_;
    w1_ = ((_e536 * _e537) * (vec2(3f) - (_e539 * 2f)));
    let _e545 = w1_[0u];
    let _e547 = w1_[1u];
    if ((_e545 + _e547) == 0f) {
        let _e550 = (*uv_1);
        param_5 = _e550;
        let _e551 = cell_1;
        param_6 = _e551;
        let _e552 = (*lod_1);
        param_7 = _e552;
        let _e553 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e553;
    }
    let _e554 = w1_;
    w0_ = (vec2(1f) - _e554);
    let _e558 = w0_[0u];
    let _e560 = w0_[1u];
    wa = (_e558 * _e560);
    let _e563 = w1_[0u];
    let _e565 = w0_[1u];
    wb = (_e563 * _e565);
    let _e568 = w0_[0u];
    let _e570 = w1_[1u];
    wc = (_e568 * _e570);
    let _e573 = w1_[0u];
    let _e575 = w1_[1u];
    wd = (_e573 * _e575);
    let _e577 = wa;
    let _e578 = (*uv_1);
    param_8 = _e578;
    let _e579 = cell_1;
    param_9 = _e579;
    let _e580 = (*lod_1);
    param_10 = _e580;
    let _e581 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e581 * _e577);
    let _e583 = wb;
    if (_e583 > 0f) {
        let _e585 = wb;
        let _e586 = cell_1;
        let _e588 = nb[0u];
        let _e591 = (*uv_1);
        param_11 = _e591;
        param_12 = (_e586 + vec2<f32>(_e588, 0f));
        let _e592 = (*lod_1);
        param_13 = _e592;
        let _e593 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e595 = r;
        r = (_e595 + (_e593 * _e585));
    }
    let _e597 = wc;
    if (_e597 > 0f) {
        let _e599 = wc;
        let _e600 = cell_1;
        let _e602 = nb[1u];
        let _e605 = (*uv_1);
        param_14 = _e605;
        param_15 = (_e600 + vec2<f32>(0f, _e602));
        let _e606 = (*lod_1);
        param_16 = _e606;
        let _e607 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e609 = r;
        r = (_e609 + (_e607 * _e599));
    }
    let _e611 = wd;
    if (_e611 > 0f) {
        let _e613 = wd;
        let _e614 = cell_1;
        let _e615 = nb;
        let _e617 = (*uv_1);
        param_17 = _e617;
        param_18 = (_e614 + _e615);
        let _e618 = (*lod_1);
        param_19 = _e618;
        let _e619 = grainCell_1_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e621 = r;
        r = (_e621 + (_e619 * _e613));
    }
    let _e623 = r;
    let _e624 = wa;
    let _e625 = wa;
    let _e627 = wb;
    let _e628 = wb;
    let _e631 = wc;
    let _e632 = wc;
    let _e635 = wd;
    let _e636 = wd;
    return (_e623 * inverseSqrt(((((_e624 * _e625) + (_e627 * _e628)) + (_e631 * _e632)) + (_e635 * _e636))));
}

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e469 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e469));
    let _e472 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e472);
    let _e474 = ws;
    let _e476 = wh;
    wm = max(((1f - _e474) - _e476), 0f);
    let _e479 = (*gs);
    let _e480 = ws;
    let _e482 = (*gm);
    let _e483 = wm;
    let _e486 = (*gh);
    let _e487 = wh;
    return (((_e479 * _e480) + (_e482 * _e483)) + (_e486 * _e487));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e465 = (*l_1);
    x = (clamp(_e465, 0f, 1f) * 32f);
    let _e468 = x;
    i = i32(min(floor(_e468), 31f));
    let _e472 = i;
    let _e475 = unnamed_4.GN[_e472];
    let _e476 = i;
    let _e480 = unnamed_4.GN[(_e476 + 1i)];
    let _e481 = x;
    let _e482 = i;
    return mix(_e475, _e480, (_e481 - f32(_e482)));
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, cell_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>) -> vec4<f32> {
    var f_2: vec2<f32>;
    var h_1: vec4<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: vec2<f32>;
    var param_23: vec2<f32>;
    var param_24: vec2<bool>;

    let _e472 = (*uv_2);
    let _e473 = (*cell_2);
    f_2 = (_e472 - _e473);
    let _e475 = (*cell_2);
    let _e477 = (*cell_2);
    let _e479 = (*cell_2);
    let _e481 = (*cell_2);
    h_1 = fract((sin(vec4<f32>(dot(_e475, vec2<f32>(127.1f, 311.7f)), dot(_e477, vec2<f32>(269.5f, 183.3f)), dot(_e479, vec2<f32>(419.2f, 371.9f)), dot(_e481, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e487 = f_2;
    let _e488 = f_2;
    let _e491 = h_1;
    param_20 = _e491.xy;
    param_21 = vec2<f32>(0.5f, 0.5f);
    let _e493 = c_ge_u0028_vf2_u003b_vf2_u003b((&param_20), (&param_21));
    param_22 = vec2<f32>(0f, 0f);
    param_23 = vec2<f32>(1f, 1f);
    param_24 = _e493;
    let _e494 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_22), (&param_23), (&param_24));
    let _e496 = h_1;
    f_2 = (mix(_e487, (vec2(1f) - _e488), _e494) + _e496.zw);
    let _e499 = f_2;
    let _e500 = (*lod_2);
    let _e501 = textureSampleLevel(T_grainT, sGrain, _e499, _e500);
    return _e501;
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

    let _e489 = (*uv_3);
    cell_3 = floor(_e489);
    let _e491 = (*uv_3);
    let _e492 = cell_3;
    f_3 = (_e491 - _e492);
    nb_1 = vec2<f32>(0f, 0f);
    w1_1 = vec2<f32>(0f, 0f);
    let _e495 = f_3[0u];
    if (_e495 < 0.07f) {
        nb_1[0u] = -1f;
        let _e499 = f_3[0u];
        w1_1[0u] = (0.5f * (1f - (_e499 / 0.07f)));
    } else {
        let _e505 = f_3[0u];
        if (_e505 > 0.93f) {
            nb_1[0u] = 1f;
            let _e509 = f_3[0u];
            w1_1[0u] = (0.5f * (1f - ((1f - _e509) / 0.07f)));
        }
    }
    let _e516 = f_3[1u];
    if (_e516 < 0.07f) {
        nb_1[1u] = -1f;
        let _e520 = f_3[1u];
        w1_1[1u] = (0.5f * (1f - (_e520 / 0.07f)));
    } else {
        let _e526 = f_3[1u];
        if (_e526 > 0.93f) {
            nb_1[1u] = 1f;
            let _e530 = f_3[1u];
            w1_1[1u] = (0.5f * (1f - ((1f - _e530) / 0.07f)));
        }
    }
    let _e536 = w1_1;
    let _e537 = w1_1;
    let _e539 = w1_1;
    w1_1 = ((_e536 * _e537) * (vec2(3f) - (_e539 * 2f)));
    let _e545 = w1_1[0u];
    let _e547 = w1_1[1u];
    if ((_e545 + _e547) == 0f) {
        let _e550 = (*uv_3);
        param_25 = _e550;
        let _e551 = cell_3;
        param_26 = _e551;
        let _e552 = (*lod_3);
        param_27 = _e552;
        let _e553 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27));
        return _e553;
    }
    let _e554 = w1_1;
    w0_1 = (vec2(1f) - _e554);
    let _e558 = w0_1[0u];
    let _e560 = w0_1[1u];
    wa_1 = (_e558 * _e560);
    let _e563 = w1_1[0u];
    let _e565 = w0_1[1u];
    wb_1 = (_e563 * _e565);
    let _e568 = w0_1[0u];
    let _e570 = w1_1[1u];
    wc_1 = (_e568 * _e570);
    let _e573 = w1_1[0u];
    let _e575 = w1_1[1u];
    wd_1 = (_e573 * _e575);
    let _e577 = wa_1;
    let _e578 = (*uv_3);
    param_28 = _e578;
    let _e579 = cell_3;
    param_29 = _e579;
    let _e580 = (*lod_3);
    param_30 = _e580;
    let _e581 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    r_1 = (_e581 * _e577);
    let _e583 = wb_1;
    if (_e583 > 0f) {
        let _e585 = wb_1;
        let _e586 = cell_3;
        let _e588 = nb_1[0u];
        let _e591 = (*uv_3);
        param_31 = _e591;
        param_32 = (_e586 + vec2<f32>(_e588, 0f));
        let _e592 = (*lod_3);
        param_33 = _e592;
        let _e593 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
        let _e595 = r_1;
        r_1 = (_e595 + (_e593 * _e585));
    }
    let _e597 = wc_1;
    if (_e597 > 0f) {
        let _e599 = wc_1;
        let _e600 = cell_3;
        let _e602 = nb_1[1u];
        let _e605 = (*uv_3);
        param_34 = _e605;
        param_35 = (_e600 + vec2<f32>(0f, _e602));
        let _e606 = (*lod_3);
        param_36 = _e606;
        let _e607 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
        let _e609 = r_1;
        r_1 = (_e609 + (_e607 * _e599));
    }
    let _e611 = wd_1;
    if (_e611 > 0f) {
        let _e613 = wd_1;
        let _e614 = cell_3;
        let _e615 = nb_1;
        let _e617 = (*uv_3);
        param_37 = _e617;
        param_38 = (_e614 + _e615);
        let _e618 = (*lod_3);
        param_39 = _e618;
        let _e619 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
        let _e621 = r_1;
        r_1 = (_e621 + (_e619 * _e613));
    }
    let _e623 = r_1;
    let _e624 = wa_1;
    let _e625 = wa_1;
    let _e627 = wb_1;
    let _e628 = wb_1;
    let _e631 = wc_1;
    let _e632 = wc_1;
    let _e635 = wd_1;
    let _e636 = wd_1;
    return (_e623 * inverseSqrt(((((_e624 * _e625) + (_e627 * _e628)) + (_e631 * _e632)) + (_e635 * _e636))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e466 = (*v);
    x_1 = (clamp(_e466, 0f, 1f) * 255f);
    let _e469 = x_1;
    i_1 = i32(min(floor(_e469), 254f));
    let _e473 = (*_ix_T);
    let _e474 = i_1;
    let _e478 = unnamed_3.B_CRV[(_e473 + _e474)];
    let _e479 = (*_ix_T);
    let _e480 = i_1;
    let _e485 = unnamed_3.B_CRV[(_e479 + (_e480 + 1i))];
    let _e486 = x_1;
    let _e487 = i_1;
    return mix(_e478, _e485, (_e486 - f32(_e487)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e465 = (*v_1);
    x_2 = (clamp(_e465, 0f, 1f) * 255f);
    let _e468 = x_2;
    i_2 = i32(min(floor(_e468), 254f));
    let _e472 = i_2;
    let _e475 = unnamed_3.B_CRV[_e472];
    let _e476 = i_2;
    let _e480 = unnamed_3.B_CRV[(_e476 + 1i)];
    let _e481 = x_2;
    let _e482 = i_2;
    return mix(_e475, _e480, (_e481 - f32(_e482)));
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e464 = (*h_2);
    p = (abs(((fract((vec3(_e464) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e474 = p;
    return clamp(_e474, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e466 = (*c_1)[0u];
    let _e468 = K;
    let _e474 = K[3u];
    p_1 = abs(((fract((vec3(_e466) + _e468.xyz)) * 6f) - vec3(_e474)));
    let _e479 = (*c_1)[2u];
    let _e481 = K[0u];
    let _e483 = p_1;
    let _e485 = K[0u];
    let _e490 = (*c_1)[1u];
    return (mix(vec3(_e481), clamp((_e483 - vec3(_e485)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e490)) * _e479);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_3: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e466 = (*h_3);
    let _e468 = (*center);
    a_2 = (((_e466 * 360f) - _e468) + 180f);
    let _e471 = a_2;
    let _e472 = a_2;
    m = (_e471 - (360f * floor((_e472 / 360f))));
    let _e477 = m;
    return abs((_e477 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_40: f32;
    var param_41: f32;

    let _e470 = (*hue);
    param_40 = _e470;
    let _e471 = (*cen);
    param_41 = _e471;
    let _e472 = hueDist_u0028_f1_u003b_f1_u003b((&param_40), (&param_41));
    w = max((1f - (_e472 / 40f)), 0f);
    let _e476 = w;
    let _e477 = w;
    let _e479 = w;
    w = ((_e476 * _e477) * (3f - (2f * _e479)));
    let _e483 = w;
    let _e484 = (*dh);
    let _e485 = (*ds);
    let _e486 = (*dl);
    return (vec3<f32>(_e484, _e485, _e486) * _e483);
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
    let _e471 = (*c_2)[1u];
    let _e473 = (*c_2)[2u];
    if (_e471 >= _e473) {
        let _e476 = (*c_2)[1u];
        let _e478 = (*c_2)[2u];
        let _e480 = K_1[0u];
        let _e482 = K_1[1u];
        local = vec4<f32>(_e476, _e478, _e480, _e482);
    } else {
        let _e485 = (*c_2)[2u];
        let _e487 = (*c_2)[1u];
        let _e489 = K_1[3u];
        let _e491 = K_1[2u];
        local = vec4<f32>(_e485, _e487, _e489, _e491);
    }
    let _e493 = local;
    p_2 = _e493;
    let _e495 = (*c_2)[0u];
    let _e497 = p_2[0u];
    if (_e495 >= _e497) {
        let _e500 = (*c_2)[0u];
        let _e502 = p_2[1u];
        let _e504 = p_2[2u];
        let _e506 = p_2[0u];
        local_1 = vec4<f32>(_e500, _e502, _e504, _e506);
    } else {
        let _e509 = p_2[0u];
        let _e511 = p_2[1u];
        let _e513 = p_2[3u];
        let _e515 = (*c_2)[0u];
        local_1 = vec4<f32>(_e509, _e511, _e513, _e515);
    }
    let _e517 = local_1;
    q = _e517;
    let _e519 = q[0u];
    let _e521 = q[3u];
    let _e523 = q[1u];
    d = (_e519 - min(_e521, _e523));
    e = 0.0000000001f;
    let _e527 = q[2u];
    let _e529 = q[3u];
    let _e531 = q[1u];
    let _e533 = d;
    let _e535 = e;
    let _e540 = d;
    let _e542 = q[0u];
    let _e543 = e;
    let _e547 = q[0u];
    return vec3<f32>(abs((_e527 + ((_e529 - _e531) / ((6f * _e533) + _e535)))), (_e540 / (_e542 + _e543)), _e547);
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

    let _e476 = (*rgbIn);
    rgb = clamp(_e476, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e478 = rgb;
    y = dot(_e478, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e481 = rgb[2u];
    let _e482 = y;
    let _e486 = rgb[0u];
    let _e487 = y;
    cc = vec2<f32>(((_e481 - _e482) * 0.564f), ((_e486 - _e487) * 0.713f));
    let _e491 = cc;
    let _e493 = (*skinRange);
    q_1 = ((_e491 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e493)));
    let _e497 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e497)));
    let _e502 = rgb[0u];
    let _e504 = rgb[1u];
    let _e506 = rgb[2u];
    mx = max(_e502, max(_e504, _e506));
    let _e510 = rgb[0u];
    let _e512 = rgb[1u];
    let _e514 = rgb[2u];
    mn = min(_e510, min(_e512, _e514));
    let _e517 = mx;
    let _e518 = mn;
    let _e520 = mx;
    sat = ((_e517 - _e518) / max(_e520, 0.001f));
    let _e523 = sat;
    let _e525 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e523) * (1f - smoothstep(0.52f, 0.7f, _e525)));
    let _e530 = rgb[1u];
    let _e532 = rgb[2u];
    let _e535 = rgb[0u];
    let _e537 = rgb[2u];
    hr = ((_e530 - _e532) / max((_e535 - _e537), 0.001f));
    let _e541 = hr;
    let _e543 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e541) * (1f - smoothstep(0.52f, 0.66f, _e543)));
    let _e548 = rgb[0u];
    let _e550 = rgb[1u];
    let _e554 = rgb[1u];
    let _e556 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e548 - _e550)) * smoothstep(-0.01f, 0.04f, (_e554 - _e556)));
    let _e560 = e_1;
    let _e561 = sw;
    let _e563 = hw;
    let _e565 = ord;
    return (((_e560 * _e561) * _e563) * _e565);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_4: ptr<function, vec2<f32>>, lod_4: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e471 = (*lod_4);
    let _e474 = (*size);
    o = (vec2((exp2(_e471) * 0.6f)) / _e474);
    let _e477 = (*lod_4);
    let _e478 = (*blurScale);
    l_2 = max((_e477 - _e478), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e481 = (*uv_4);
    let _e482 = l_2;
    let _e483 = textureSampleLevel(T_blurT, sLin, _e481, _e482);
    let _e485 = z;
    let _e486 = u;
    s = (clamp(_e483.xyz, _e485, _e486) * 0.4f);
    let _e489 = (*uv_4);
    let _e491 = o[0u];
    let _e494 = l_2;
    let _e495 = textureSampleLevel(T_blurT, sLin, (_e489 + vec2<f32>(_e491, 0f)), _e494);
    let _e497 = z;
    let _e498 = u;
    let _e501 = s;
    s = (_e501 + (clamp(_e495.xyz, _e497, _e498) * 0.15f));
    let _e503 = (*uv_4);
    let _e505 = o[0u];
    let _e508 = l_2;
    let _e509 = textureSampleLevel(T_blurT, sLin, (_e503 - vec2<f32>(_e505, 0f)), _e508);
    let _e511 = z;
    let _e512 = u;
    let _e515 = s;
    s = (_e515 + (clamp(_e509.xyz, _e511, _e512) * 0.15f));
    let _e517 = (*uv_4);
    let _e519 = o[1u];
    let _e522 = l_2;
    let _e523 = textureSampleLevel(T_blurT, sLin, (_e517 + vec2<f32>(0f, _e519)), _e522);
    let _e525 = z;
    let _e526 = u;
    let _e529 = s;
    s = (_e529 + (clamp(_e523.xyz, _e525, _e526) * 0.15f));
    let _e531 = (*uv_4);
    let _e533 = o[1u];
    let _e536 = l_2;
    let _e537 = textureSampleLevel(T_blurT, sLin, (_e531 - vec2<f32>(0f, _e533)), _e536);
    let _e539 = z;
    let _e540 = u;
    let _e543 = s;
    s = (_e543 + (clamp(_e537.xyz, _e539, _e540) * 0.15f));
    let _e545 = s;
    return _e545;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_42: vec3<f32>;
    var param_43: f32;

    let _e467 = (*rgb_1);
    y_1 = dot(clamp(_e467, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e470 = (*rgb_1);
    param_42 = _e470;
    let _e471 = (*skinRange_1);
    param_43 = _e471;
    let _e472 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_42), (&param_43));
    let _e473 = y_1;
    let _e476 = y_1;
    return ((_e472 * smoothstep(0.07f, 0.2f, _e473)) * (1f - smoothstep(0.93f, 1f, _e476)));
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
    var phi_5628_: bool;

    let _e490 = unnamed_2.B_P[12i];
    let _e492 = (abs(_e490) > 0.001f);
    phi_5628_ = _e492;
    if _e492 {
        let _e493 = (*skinGain);
        let _e495 = (*skinReg);
        phi_5628_ = ((_e493 > 0f) || (_e495 > 0.5f));
    }
    let _e499 = phi_5628_;
    if !(_e499) {
        let _e501 = (*c_3);
        return _e501;
    }
    let _e504 = unnamed_2.B_P[13i];
    rng = _e504;
    let _e505 = (*c_3);
    param_44 = _e505;
    let _e506 = rng;
    param_45 = _e506;
    let _e507 = skinMask_u0028_vf3_u003b_f1_u003b((&param_44), (&param_45));
    sk = _e507;
    let _e508 = (*skinReg);
    if (_e508 > 0.5f) {
        let _e510 = (*regMask);
        let _e512 = sk;
        sk = (_e512 * smoothstep(0.08f, 0.55f, _e510));
    } else {
        let _e514 = (*skinGain);
        let _e515 = sk;
        sk = (_e515 * _e514);
    }
    let _e517 = sk;
    let _e519 = (*skinReg);
    if ((_e517 > 0f) && (_e519 < 0.5f)) {
        let _e523 = (*size_1)[0u];
        let _e525 = (*size_1)[1u];
        lod_5 = clamp(log2((max(_e523, _e525) * 0.008f)), 2f, 8f);
        let _e530 = (*uv_5);
        param_46 = _e530;
        let _e531 = lod_5;
        param_47 = _e531;
        let _e532 = (*size_1);
        param_48 = _e532;
        let _e533 = (*blurScale_1);
        param_49 = _e533;
        let _e534 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_46), (&param_47), (&param_48), (&param_49));
        param_50 = _e534;
        let _e535 = rng;
        param_51 = _e535;
        let _e536 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_50), (&param_51));
        let _e538 = sk;
        sk = (_e538 * smoothstep(0.03f, 0.4f, _e536));
    }
    let _e540 = sk;
    if (_e540 > 0f) {
        let _e542 = (*c_3);
        yy = dot(_e542, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e544 = (*c_3);
        I = dot(_e544, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e546 = (*c_3);
        Q = dot(_e546, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e550 = unnamed_2.B_P[12i];
        let _e553 = sk;
        ang = ((-(_e550) * 0.32f) * _e553);
        let _e555 = ang;
        ca = cos(_e555);
        let _e557 = ang;
        sa = sin(_e557);
        let _e559 = I;
        let _e560 = ca;
        let _e562 = Q;
        let _e563 = sa;
        I2_ = ((_e559 * _e560) - (_e562 * _e563));
        let _e566 = I;
        let _e567 = sa;
        let _e569 = Q;
        let _e570 = ca;
        Q2_ = ((_e566 * _e567) + (_e569 * _e570));
        let _e573 = yy;
        let _e574 = I2_;
        let _e577 = Q2_;
        let _e580 = yy;
        let _e581 = I2_;
        let _e584 = Q2_;
        let _e587 = yy;
        let _e588 = I2_;
        let _e591 = Q2_;
        (*c_3) = max(vec3<f32>(((_e573 + (0.956f * _e574)) + (0.621f * _e577)), ((_e580 - (0.272f * _e581)) - (0.647f * _e584)), ((_e587 - (1.106f * _e588)) + (1.703f * _e591))), vec3<f32>(0f, 0f, 0f));
    }
    let _e596 = (*c_3);
    return _e596;
}

fn flashBurn_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var gl2_: f32;

    let _e464 = (*c_4);
    gl2_ = dot(_e464, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e466 = (*c_4);
    let _e467 = gl2_;
    let _e469 = gl2_;
    let _e474 = unnamed_2.B_P[17i];
    let _e478 = unnamed_2.B_P[19i];
    return mix(_e466, vec3(_e467), vec3((((smoothstep(0.7f, 1.05f, _e469) * 0.55f) * _e474) * _e478)));
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_5: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_52: f32;

    let _e469 = unnamed_2.B_P[14i];
    let _e470 = (*imgBlack);
    fd = (_e469 * clamp((1f - (_e470 / 0.14f)), 0.3f, 1f));
    let _e477 = unnamed_2.B_P[74i];
    param_52 = (_e477 / 360f);
    let _e479 = hue2rgb_u0028_f1_u003b((&param_52));
    let _e483 = unnamed_2.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e479 * 1.15f), vec3((clamp(_e483, 0f, 1f) * 0.8f)));
    let _e488 = (*c_5);
    let _e489 = fd;
    let _e493 = fd;
    let _e495 = (*c_5);
    let _e501 = fog;
    return ((_e488 * (1f - (_e489 * 0.04f))) + ((pow(clamp((vec3(1f) - _e495), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e493 * 0.17f)) * _e501));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_6: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e465 = (*a_3);
    let _e466 = (*b_2);
    let _e467 = (*c_6);
    return select(_e465, _e466, _e467);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e464 = (*a_4);
    let _e465 = (*b_3);
    return (_e464 >= _e465);
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e463 = (*c_7);
    return pow(max(_e463, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e469 = (*x_3)[0u];
    let _e471 = (*x_3)[1u];
    let _e473 = (*x_3)[2u];
    m_1 = max(_e469, max(_e471, _e473));
    let _e476 = m_1;
    let _e477 = (*knee);
    if (_e476 <= _e477) {
        let _e479 = (*x_3);
        return _e479;
    }
    let _e480 = (*knee);
    a_5 = max((1f - _e480), 0.001f);
    let _e483 = (*knee);
    let _e484 = a_5;
    let _e485 = m_1;
    let _e486 = (*knee);
    let _e488 = a_5;
    m2_ = (_e483 + (_e484 * tanh(((_e485 - _e486) / _e488))));
    let _e493 = (*x_3);
    let _e494 = m2_;
    let _e495 = m_1;
    y_2 = (_e493 * (_e494 / _e495));
    let _e498 = y_2;
    let _e499 = m2_;
    let _e501 = m_1;
    return mix(_e498, vec3(_e499), vec3(smoothstep(1f, 2.2f, _e501)));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e463 = (*c_8);
    return pow(max(_e463, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_53: f32;

    let _e466 = (*hueDeg);
    param_53 = fract((_e466 / 360f));
    let _e469 = hue2rgb_u0028_f1_u003b((&param_53));
    col = _e469;
    let _e470 = col;
    let _e472 = col;
    let _e473 = (*L);
    col = mix((_e470 * vec3<f32>(1f, 0.55f, 0.45f)), _e472, vec3(smoothstep(0.05f, 0.6f, _e473)));
    let _e477 = col;
    let _e478 = (*L);
    return mix(_e477, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e478))));
}

fn dl_hash12_u0028_vf2_u003b(p_3: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e465 = (*p_3)[0u];
    let _e467 = (*p_3)[1u];
    let _e469 = (*p_3)[0u];
    p3_ = fract((vec3<f32>(_e465, _e467, _e469) * 0.1031f));
    let _e473 = p3_;
    let _e474 = p3_;
    let _e479 = p3_;
    p3_ = (_e479 + vec3(dot(_e473, (_e474.yzx + vec3(33.33f)))));
    let _e483 = p3_[0u];
    let _e485 = p3_[1u];
    let _e488 = p3_[2u];
    return fract(((_e483 + _e485) * _e488));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_54: vec2<f32>;

    let _e465 = (*c_9);
    let _e466 = (*seed);
    param_54 = (_e465 + vec2(_e466));
    let _e469 = dl_hash12_u0028_vf2_u003b((&param_54));
    return ((_e469 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d_1: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e464 = (*d_1);
    let _e465 = (*d_1);
    t = max(0f, (1f - ((_e464 * _e465) * 0.25f)));
    let _e470 = t;
    let _e471 = t;
    return (_e470 * _e471);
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

    let _e482 = (*p_4);
    i_3 = floor(_e482);
    let _e484 = (*p_4);
    let _e485 = i_3;
    f_4 = (_e484 - _e485);
    let _e487 = (*sigma);
    let _e489 = (*sigma);
    inv = (1f / ((2f * _e487) * _e489));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e492 = k;
        if (_e492 < 4i) {
            let _e495 = f_4[0u];
            let _e496 = k;
            dx = (_e495 - f32((_e496 - 1i)));
            let _e501 = f_4[1u];
            let _e502 = k;
            dy = (_e501 - f32((_e502 - 1i)));
            let _e506 = k;
            let _e507 = dx;
            let _e509 = dx;
            let _e511 = inv;
            let _e514 = dx;
            param_55 = _e514;
            let _e515 = dl_win_u0028_f1_u003b((&param_55));
            wx[_e506] = (exp(((-(_e507) * _e509) * _e511)) * _e515);
            let _e518 = k;
            let _e519 = dy;
            let _e521 = dy;
            let _e523 = inv;
            let _e526 = dy;
            param_56 = _e526;
            let _e527 = dl_win_u0028_f1_u003b((&param_56));
            wy[_e518] = (exp(((-(_e519) * _e521) * _e523)) * _e527);
            let _e530 = k;
            let _e532 = wx[_e530];
            let _e533 = k;
            let _e535 = wx[_e533];
            let _e537 = nx;
            nx = (_e537 + (_e532 * _e535));
            let _e539 = k;
            let _e541 = wy[_e539];
            let _e542 = k;
            let _e544 = wy[_e542];
            let _e546 = ny;
            ny = (_e546 + (_e541 * _e544));
            continue;
        } else {
            break;
        }
        continuing {
            let _e548 = k;
            k = (_e548 + 1i);
        }
    }
    acc = 0f;
    y_3 = 0i;
    loop {
        let _e550 = y_3;
        if (_e550 < 4i) {
            x_4 = 0i;
            loop {
                let _e552 = x_4;
                if (_e552 < 4i) {
                    let _e554 = x_4;
                    let _e556 = wx[_e554];
                    let _e557 = y_3;
                    let _e559 = wy[_e557];
                    let _e561 = i_3;
                    let _e562 = x_4;
                    let _e565 = y_3;
                    param_57 = (_e561 + vec2<f32>(f32((_e562 - 1i)), f32((_e565 - 1i))));
                    let _e570 = (*seed_1);
                    param_58 = _e570;
                    let _e571 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_57), (&param_58));
                    let _e573 = acc;
                    acc = (_e573 + ((_e556 * _e559) * _e571));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e575 = x_4;
                    x_4 = (_e575 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e577 = y_3;
            y_3 = (_e577 + 1i);
        }
    }
    let _e579 = acc;
    let _e580 = nx;
    let _e581 = ny;
    return (_e579 / sqrt((_e580 * _e581)));
}

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_473_: bool;

    j = 0i;
    loop {
        let _e465 = j;
        let _e466 = (_e465 < 3i);
        phi_473_ = _e466;
        if _e466 {
            let _e467 = j;
            let _e471 = unnamed_1.AZAR[(_e467 * 40i)];
            let _e472 = (*semilla);
            phi_473_ = (_e471 != _e472);
        }
        let _e475 = phi_473_;
        if _e475 {
            let _e476 = j;
            j = (_e476 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e478 = j;
    let _e481 = (*n);
    let _e487 = unnamed_1.AZAR[(((_e478 * 40i) + 1i) + i32((_e481 + 0.5f)))];
    return _e487;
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

    let _e627 = (*fuvDown)[0u];
    let _e629 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e627, (1f - _e629));
    let _e633 = (*outSize)[0u];
    let _e635 = (*outSize)[1u];
    mx_1 = max(_e633, _e635);
    let _e637 = (*leakSeed);
    if (_e637 > 0.5f) {
        let _e639 = (*leakSeed);
        param_59 = _e639;
        param_60 = 0f;
        let _e640 = azar_u0028_f1_u003b_f1_u003b((&param_59), (&param_60));
        let _e641 = (*leakSeed);
        param_61 = _e641;
        param_62 = 1f;
        let _e642 = azar_u0028_f1_u003b_f1_u003b((&param_61), (&param_62));
        local_2 = (vec2<f32>(_e640, _e642) * 60f);
    } else {
        local_2 = vec2<f32>(0f, 0f);
    }
    let _e645 = local_2;
    sv = _e645;
    let _e646 = (*outSize);
    let _e648 = mx_1;
    hx = ((_e646 * 0.5f) / vec2(_e648));
    let _e651 = fuv;
    let _e654 = (*outSize);
    let _e656 = mx_1;
    Q_1 = (((_e651 - vec2(0.5f)) * _e654) / vec2(_e656));
    let _e659 = (*leakType);
    ty = i32((_e659 + 0.5f));
    let _e662 = (*leakAngle);
    a0_ = (_e662 * 0.017453292f);
    let _e664 = a0_;
    let _e666 = a0_;
    dir = vec2<f32>(cos(_e664), -(sin(_e666)));
    let _e671 = dir[1u];
    let _e674 = dir[0u];
    per = vec2<f32>(-(_e671), _e674);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e676 = ty;
    if (_e676 == 0i) {
        i_4 = 0i;
        loop {
            let _e678 = i_4;
            if (_e678 < 2i) {
                let _e680 = i_4;
                fi = f32(_e680);
                let _e682 = a0_;
                let _e683 = fi;
                ang_1 = (_e682 + (_e683 * 2.4f));
                let _e686 = ang_1;
                let _e688 = ang_1;
                dr = vec2<f32>(cos(_e686), -(sin(_e688)));
                let _e692 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e692 * 0.6f));
                let _e695 = fuv;
                let _e696 = sc;
                let _e698 = (*outSize);
                let _e700 = mx_1;
                q_2 = (((_e695 - _e696) * _e698) / vec2(_e700));
                let _e703 = q_2;
                dist = length(_e703);
                let _e705 = q_2;
                let _e707 = dr[1u];
                let _e710 = dr[0u];
                along = dot(_e705, vec2<f32>(-(_e707), _e710));
                let _e713 = q_2;
                let _e714 = dr;
                radial = dot(_e713, _e714);
                let _e716 = q_2;
                let _e720 = fi;
                let _e724 = sv;
                let _e726 = fi;
                param_63 = ((((_e716 * 3f) + vec2(11f)) + vec2((_e720 * 17f))) + _e724);
                param_64 = 0.9f;
                param_65 = (5f + _e726);
                let _e728 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_63), (&param_64), (&param_65));
                n1_ = _e728;
                let _e729 = along;
                let _e731 = radial;
                let _e734 = fi;
                let _e738 = sv;
                let _e740 = fi;
                param_66 = ((vec2<f32>((_e729 * 5f), (_e731 * 0.8f)) + vec2((_e734 * 13f))) + _e738);
                param_67 = 0.8f;
                param_68 = (9f + _e740);
                let _e742 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_66), (&param_67), (&param_68));
                streak = _e742;
                let _e743 = dist;
                prof = exp((-(_e743) * 2.7f));
                let _e747 = prof;
                let _e748 = n1_;
                let _e753 = streak;
                let _e758 = (*leak);
                let _e761 = fi;
                L_1 = (((((_e747 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e748)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e753)))) * _e758) * 1.4f) / (1f + (0.9f * _e761)));
                let _e765 = (*leakHue);
                let _e766 = fi;
                let _e769 = L_1;
                param_69 = _e769;
                param_70 = (_e765 + (_e766 * 28f));
                let _e770 = leakColor_u0028_f1_u003b_f1_u003b((&param_69), (&param_70));
                param_71 = _e770;
                let _e771 = toLin22_u0028_vf3_u003b((&param_71));
                let _e772 = L_1;
                let _e775 = acc_1;
                acc_1 = (_e775 + ((_e771 * _e772) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e777 = i_4;
                i_4 = (_e777 + 1i);
            }
        }
    } else {
        let _e779 = ty;
        if (_e779 == 1i) {
            let _e782 = hx[0u];
            let _e784 = dir[0u];
            let _e789 = hx[1u];
            let _e791 = dir[1u];
            tt = min((_e782 / max(abs(_e784), 0.001f)), (_e789 / max(abs(_e791), 0.001f)));
            let _e796 = dir;
            let _e797 = tt;
            sc_1 = ((_e796 * _e797) * 1.02f);
            let _e800 = Q_1;
            let _e801 = sc_1;
            dist_1 = length((_e800 - _e801));
            let _e804 = Q_1;
            let _e808 = sv;
            param_72 = (((_e804 * 2.4f) + vec2(7f)) + _e808);
            param_73 = 0.9f;
            param_74 = 21f;
            let _e810 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_72), (&param_73), (&param_74));
            n1_1 = _e810;
            let _e811 = dist_1;
            let _e816 = n1_1;
            let _e821 = (*leak);
            L_2 = (((exp(-(pow((_e811 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e816)))) * _e821) * 1.7f);
            let _e824 = L_2;
            param_75 = _e824;
            let _e825 = (*leakHue);
            param_76 = _e825;
            let _e826 = leakColor_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
            param_77 = _e826;
            let _e827 = toLin22_u0028_vf3_u003b((&param_77));
            let _e828 = L_2;
            let _e831 = acc_1;
            acc_1 = (_e831 + ((_e827 * _e828) * 0.8f));
        } else {
            let _e833 = ty;
            if (_e833 == 2i) {
                let _e835 = Q_1;
                let _e836 = dir;
                sp = dot(_e835, _e836);
                let _e838 = Q_1;
                let _e839 = per;
                tp = dot(_e838, _e839);
                let _e841 = sp;
                z1_ = ((_e841 - 0.27f) / 0.085f);
                let _e844 = sp;
                z2_ = ((_e844 - 0.27f) / 0.34f);
                let _e847 = z1_;
                let _e849 = z1_;
                let _e852 = z2_;
                let _e854 = z2_;
                band = (exp((-(_e847) * _e849)) + (0.35f * exp((-(_e852) * _e854))));
                let _e859 = tp;
                let _e864 = sv;
                param_78 = ((vec2<f32>((_e859 * 3.2f), 0.5f) + vec2(31f)) + _e864);
                param_79 = 0.8f;
                param_80 = 31f;
                let _e866 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80));
                v_2 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e866)));
                let _e870 = band;
                let _e871 = v_2;
                let _e873 = tp;
                let _e878 = (*leak);
                L_3 = ((((_e870 * _e871) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e873)))) * _e878) * 1.4f);
                let _e881 = (*leakHue);
                let _e882 = sp;
                let _e885 = L_3;
                param_81 = _e885;
                param_82 = (_e881 + (14f * _e882));
                let _e886 = leakColor_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
                param_83 = _e886;
                let _e887 = toLin22_u0028_vf3_u003b((&param_83));
                let _e888 = L_3;
                let _e891 = acc_1;
                acc_1 = (_e891 + ((_e887 * _e888) * 0.8f));
            } else {
                let _e893 = ty;
                if (_e893 == 3i) {
                    let _e896 = hx[0u];
                    let _e898 = dir[0u];
                    let _e903 = hx[1u];
                    let _e905 = dir[1u];
                    tt_1 = min((_e896 / max(abs(_e898), 0.001f)), (_e903 / max(abs(_e905), 0.001f)));
                    let _e910 = dir;
                    let _e911 = tt_1;
                    sc_2 = ((_e910 * _e911) * 1.05f);
                    let _e914 = dir;
                    ax = -(_e914);
                    let _e916 = Q_1;
                    let _e917 = sc_2;
                    r_2 = (_e916 - _e917);
                    let _e919 = r_2;
                    let _e920 = ax;
                    along_1 = dot(_e919, _e920);
                    let _e922 = r_2;
                    let _e924 = ax[1u];
                    let _e927 = ax[0u];
                    lat = dot(_e922, vec2<f32>(-(_e924), _e927));
                    let _e930 = along_1;
                    w_1 = (0.035f + (0.16f * max(_e930, 0f)));
                    let _e934 = lat;
                    let _e936 = along_1;
                    let _e941 = sv;
                    param_84 = ((vec2<f32>((_e934 * 7f), (_e936 * 2f)) + vec2(41f)) + _e941);
                    param_85 = 0.8f;
                    param_86 = 33f;
                    let _e943 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                    n1_2 = _e943;
                    let _e944 = lat;
                    let _e945 = w_1;
                    zl = (_e944 / _e945);
                    let _e947 = zl;
                    let _e949 = zl;
                    let _e952 = along_1;
                    let _e958 = along_1;
                    let _e961 = n1_2;
                    let _e966 = (*leak);
                    L_4 = (((((exp((-(_e947) * _e949)) * exp((-(max(_e952, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e958)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e961)))) * _e966) * 2f);
                    let _e969 = (*leakHue);
                    let _e970 = along_1;
                    let _e973 = L_4;
                    param_87 = _e973;
                    param_88 = (_e969 + (20f * _e970));
                    let _e974 = leakColor_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                    param_89 = _e974;
                    let _e975 = toLin22_u0028_vf3_u003b((&param_89));
                    let _e976 = L_4;
                    let _e979 = acc_1;
                    acc_1 = (_e979 + ((_e975 * _e976) * 0.8f));
                } else {
                    let _e981 = ty;
                    if (_e981 == 4i) {
                        let _e983 = Q_1;
                        let _e984 = dir;
                        let _e986 = dir;
                        let _e988 = hx;
                        sp_1 = (dot(_e983, _e984) / max(dot(abs(_e986), _e988), 0.001f));
                        let _e992 = Q_1;
                        let _e996 = sv;
                        param_90 = (((_e992 * 1.7f) + vec2(3f)) + _e996);
                        param_91 = 1f;
                        param_92 = 41f;
                        let _e998 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92));
                        n1_3 = _e998;
                        let _e999 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e999);
                        let _e1001 = sm;
                        let _e1002 = sm;
                        let _e1004 = n1_3;
                        let _e1009 = (*leak);
                        L_5 = ((((_e1001 * _e1002) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e1004)))) * _e1009) * 1.15f);
                        let _e1012 = (*leakHue);
                        let _e1013 = sp_1;
                        let _e1016 = L_5;
                        param_93 = _e1016;
                        param_94 = (_e1012 + (22f * _e1013));
                        let _e1017 = leakColor_u0028_f1_u003b_f1_u003b((&param_93), (&param_94));
                        param_95 = _e1017;
                        let _e1018 = toLin22_u0028_vf3_u003b((&param_95));
                        let _e1019 = L_5;
                        let _e1022 = acc_1;
                        acc_1 = (_e1022 + ((_e1018 * _e1019) * 0.8f));
                    } else {
                        let _e1024 = ty;
                        if (_e1024 == 6i) {
                            let _e1026 = (*leakSeed);
                            s_1 = (_e1026 + 1f);
                            let _e1028 = (*leakSeed);
                            param_96 = _e1028;
                            param_97 = 2f;
                            let _e1029 = azar_u0028_f1_u003b_f1_u003b((&param_96), (&param_97));
                            ns = (1i + i32(floor((_e1029 * 2.999f))));
                            i_5 = 0i;
                            loop {
                                let _e1034 = i_5;
                                if (_e1034 < 3i) {
                                    let _e1036 = i_5;
                                    let _e1037 = ns;
                                    if (_e1036 >= _e1037) {
                                        break;
                                    }
                                    let _e1039 = i_5;
                                    fi_1 = f32(_e1039);
                                    let _e1041 = fi_1;
                                    k_1 = (10f * _e1041);
                                    let _e1043 = a0_;
                                    let _e1044 = k_1;
                                    let _e1047 = (*leakSeed);
                                    param_98 = _e1047;
                                    param_99 = (3f + (1.2f * _e1044));
                                    let _e1048 = azar_u0028_f1_u003b_f1_u003b((&param_98), (&param_99));
                                    let _e1052 = fi_1;
                                    let _e1053 = k_1;
                                    let _e1056 = (*leakSeed);
                                    param_100 = _e1056;
                                    param_101 = (4f + (1.2f * _e1053));
                                    let _e1057 = azar_u0028_f1_u003b_f1_u003b((&param_100), (&param_101));
                                    ang_2 = ((_e1043 + ((_e1048 - 0.5f) * 5.4f)) + (_e1052 * (1.5f + (1.8f * _e1057))));
                                    let _e1062 = ang_2;
                                    let _e1064 = ang_2;
                                    dr_1 = vec2<f32>(cos(_e1062), -(sin(_e1064)));
                                    let _e1069 = hx[0u];
                                    let _e1071 = dr_1[0u];
                                    let _e1076 = hx[1u];
                                    let _e1078 = dr_1[1u];
                                    tt_2 = min((_e1069 / max(abs(_e1071), 0.001f)), (_e1076 / max(abs(_e1078), 0.001f)));
                                    let _e1083 = dr_1;
                                    let _e1084 = tt_2;
                                    let _e1086 = k_1;
                                    let _e1089 = (*leakSeed);
                                    param_102 = _e1089;
                                    param_103 = (5f + (1.2f * _e1086));
                                    let _e1090 = azar_u0028_f1_u003b_f1_u003b((&param_102), (&param_103));
                                    sc_3 = ((_e1083 * _e1084) * mix(0.8f, 1.14f, _e1090));
                                    let _e1093 = k_1;
                                    let _e1096 = (*leakSeed);
                                    param_104 = _e1096;
                                    param_105 = (6f + (1.2f * _e1093));
                                    let _e1097 = azar_u0028_f1_u003b_f1_u003b((&param_104), (&param_105));
                                    phi = (_e1097 * 6.2832f);
                                    let _e1099 = k_1;
                                    let _e1102 = (*leakSeed);
                                    param_106 = _e1102;
                                    param_107 = (7f + (1.2f * _e1099));
                                    let _e1103 = azar_u0028_f1_u003b_f1_u003b((&param_106), (&param_107));
                                    st = _e1103;
                                    let _e1104 = phi;
                                    let _e1106 = phi;
                                    e1_ = vec2<f32>(cos(_e1104), sin(_e1106));
                                    let _e1110 = e1_[1u];
                                    let _e1113 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e1110), _e1113);
                                    let _e1115 = k_1;
                                    let _e1118 = (*leakSeed);
                                    param_108 = _e1118;
                                    param_109 = (8f + (1.2f * _e1115));
                                    let _e1119 = azar_u0028_f1_u003b_f1_u003b((&param_108), (&param_109));
                                    ra = mix(0.12f, 0.52f, _e1119);
                                    let _e1121 = ra;
                                    let _e1122 = k_1;
                                    let _e1125 = (*leakSeed);
                                    param_110 = _e1125;
                                    param_111 = (9f + (1.2f * _e1122));
                                    let _e1126 = azar_u0028_f1_u003b_f1_u003b((&param_110), (&param_111));
                                    rb = (_e1121 * mix(0.22f, 1f, _e1126));
                                    let _e1129 = st;
                                    let _e1131 = st;
                                    if ((_e1129 > 0.34f) && (_e1131 < 0.67f)) {
                                        let _e1134 = k_1;
                                        let _e1137 = (*leakSeed);
                                        param_112 = _e1137;
                                        param_113 = (10f + (1.2f * _e1134));
                                        let _e1138 = azar_u0028_f1_u003b_f1_u003b((&param_112), (&param_113));
                                        ra = mix(0.55f, 1.1f, _e1138);
                                        let _e1140 = k_1;
                                        let _e1143 = (*leakSeed);
                                        param_114 = _e1143;
                                        param_115 = (11f + (1.2f * _e1140));
                                        let _e1144 = azar_u0028_f1_u003b_f1_u003b((&param_114), (&param_115));
                                        rb = mix(0.035f, 0.11f, _e1144);
                                    }
                                    let _e1146 = Q_1;
                                    let _e1147 = sc_3;
                                    q_3 = (_e1146 - _e1147);
                                    let _e1149 = q_3;
                                    let _e1150 = e1_;
                                    let _e1152 = ra;
                                    uu = (dot(_e1149, _e1150) / _e1152);
                                    let _e1154 = q_3;
                                    let _e1155 = e2_;
                                    let _e1157 = rb;
                                    vv = (dot(_e1154, _e1155) / _e1157);
                                    let _e1159 = uu;
                                    let _e1160 = uu;
                                    let _e1162 = vv;
                                    let _e1163 = vv;
                                    d2_ = ((_e1159 * _e1160) + (_e1162 * _e1163));
                                    let _e1166 = d2_;
                                    lobe = exp((-(pow(_e1166, 0.8f)) * 1.3f));
                                    let _e1171 = st;
                                    if (_e1171 >= 0.67f) {
                                        let _e1173 = k_1;
                                        let _e1176 = (*leakSeed);
                                        param_116 = _e1176;
                                        param_117 = (12f + (1.2f * _e1173));
                                        let _e1177 = azar_u0028_f1_u003b_f1_u003b((&param_116), (&param_117));
                                        R = mix(0.22f, 0.42f, _e1177);
                                        let _e1179 = d2_;
                                        let _e1181 = ra;
                                        let _e1183 = R;
                                        zr = (((sqrt(_e1179) * _e1181) - _e1183) / 0.05f);
                                        let _e1186 = lobe;
                                        let _e1188 = zr;
                                        let _e1190 = zr;
                                        let _e1194 = d2_;
                                        lobe = ((0.8f * _e1186) + ((0.5f * exp((-(_e1188) * _e1190))) * exp((-(_e1194) * 0.25f))));
                                    }
                                    let _e1200 = uu;
                                    let _e1202 = vv;
                                    let _e1207 = fi_1;
                                    let _e1211 = sv;
                                    let _e1213 = fi_1;
                                    param_118 = (((vec2<f32>((_e1200 * 2.2f), (_e1202 * 3.4f)) + vec2(60f)) + vec2((_e1207 * 9f))) + _e1211);
                                    param_119 = 0.85f;
                                    param_120 = (61f + (_e1213 * 7f));
                                    let _e1216 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_118), (&param_119), (&param_120));
                                    n1_4 = _e1216;
                                    let _e1217 = k_1;
                                    let _e1220 = (*leakSeed);
                                    param_121 = _e1220;
                                    param_122 = (13f + (1.2f * _e1217));
                                    let _e1221 = azar_u0028_f1_u003b_f1_u003b((&param_121), (&param_122));
                                    let _e1223 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1221) / (1f + (0.55f * _e1223)));
                                    let _e1227 = lobe;
                                    let _e1228 = n1_4;
                                    let _e1233 = amp;
                                    let _e1235 = (*leak);
                                    L_6 = ((((_e1227 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1228)))) * _e1233) * _e1235) * 1.7f);
                                    let _e1238 = (*leakHue);
                                    let _e1239 = k_1;
                                    let _e1242 = (*leakSeed);
                                    param_123 = _e1242;
                                    param_124 = (14f + (1.2f * _e1239));
                                    let _e1243 = azar_u0028_f1_u003b_f1_u003b((&param_123), (&param_124));
                                    hue_1 = (_e1238 + ((_e1243 - 0.5f) * 80f));
                                    let _e1247 = L_6;
                                    param_125 = _e1247;
                                    let _e1248 = hue_1;
                                    param_126 = _e1248;
                                    let _e1249 = leakColor_u0028_f1_u003b_f1_u003b((&param_125), (&param_126));
                                    param_127 = _e1249;
                                    let _e1250 = toLin22_u0028_vf3_u003b((&param_127));
                                    let _e1251 = L_6;
                                    let _e1254 = acc_1;
                                    acc_1 = (_e1254 + ((_e1250 * _e1251) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1256 = i_5;
                                    i_5 = (_e1256 + 1i);
                                }
                            }
                        } else {
                            let _e1259 = hx[0u];
                            let _e1261 = Q_1[0u];
                            let _e1265 = hx[1u];
                            let _e1267 = Q_1[1u];
                            e_2 = min((_e1259 - abs(_e1261)), (_e1265 - abs(_e1267)));
                            let _e1272 = Q_1[1u];
                            let _e1274 = Q_1[0u];
                            an = atan2(_e1272, _e1274);
                            let _e1276 = Q_1;
                            let _e1277 = Q_1;
                            ud = (_e1276 / vec2(max(length(_e1277), 0.001f)));
                            let _e1282 = ud;
                            let _e1284 = e_2;
                            let _e1286 = e_2;
                            let _e1293 = sv;
                            param_128 = ((((_e1282 * 2.4f) + vec2<f32>((_e1284 * 4f), (-(_e1286) * 2.6f))) + vec2(17f)) + _e1293);
                            param_129 = 0.8f;
                            param_130 = 51f;
                            let _e1295 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_128), (&param_129), (&param_130));
                            n1_5 = _e1295;
                            let _e1296 = Q_1;
                            let _e1300 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1296 + vec2(0.0001f))), _e1300), -1f, 1f)));
                            let _e1305 = e_2;
                            let _e1310 = n1_5;
                            let _e1315 = side;
                            let _e1317 = (*leak);
                            L_7 = ((((exp((-(max(_e1305, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1310)))) * _e1315) * _e1317) * 1.15f);
                            let _e1320 = (*leakHue);
                            let _e1321 = an;
                            let _e1325 = L_7;
                            param_131 = _e1325;
                            param_132 = (_e1320 + (30f * sin(_e1321)));
                            let _e1326 = leakColor_u0028_f1_u003b_f1_u003b((&param_131), (&param_132));
                            param_133 = _e1326;
                            let _e1327 = toLin22_u0028_vf3_u003b((&param_133));
                            let _e1328 = L_7;
                            let _e1331 = acc_1;
                            acc_1 = (_e1331 + ((_e1327 * _e1328) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1333 = acc_1;
    return _e1333;
}

fn leakLightP_u0028_vf2_u003b_vf2_u003b(fuvDown_1: ptr<function, vec2<f32>>, outSize_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var param_134: vec2<f32>;
    var param_135: vec2<f32>;
    var param_136: f32;
    var param_137: f32;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e471 = (*fuvDown_1);
    param_134 = _e471;
    let _e472 = (*outSize_1);
    param_135 = _e472;
    let _e475 = unnamed_2.B_P[29i];
    param_136 = _e475;
    let _e478 = unnamed_2.B_P[32i];
    param_137 = _e478;
    let _e481 = unnamed_2.B_P[33i];
    param_138 = _e481;
    let _e484 = unnamed_2.B_P[31i];
    param_139 = _e484;
    let _e487 = unnamed_2.B_P[30i];
    param_140 = _e487;
    let _e488 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_134), (&param_135), (&param_136), (&param_137), (&param_138), (&param_139), (&param_140));
    return _e488;
}

fn flashLight_u0028_vf3_u003b_vf2_u003b(lin: ptr<function, vec3<f32>>, fuv_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var fr: f32;
    var fo: f32;
    var fl: vec3<f32>;
    var o_1: vec3<f32>;

    let _e468 = (*fuv_1);
    fr = (length((_e468 - vec2<f32>(0.5f, 0.52f))) * 1.4142f);
    let _e472 = fr;
    let _e475 = unnamed_2.B_P[18i];
    fo = exp(-(pow((_e472 / (0.35f + (0.65f * _e475))), 2f)));
    let _e482 = (*lin);
    fl = pow(max(_e482, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.72f, 0.72f, 0.72f));
    let _e485 = (*lin);
    let _e488 = unnamed_2.B_P[17i];
    let _e490 = fo;
    let _e495 = fl;
    let _e498 = unnamed_2.B_P[17i];
    let _e500 = fo;
    o_1 = ((_e485 * (1f - ((0.8f * _e488) * (1f - _e490)))) + (_e495 * ((2.3f * _e498) * _e500)));
    let _e504 = (*lin);
    let _e505 = o_1;
    let _e508 = unnamed_2.B_P[19i];
    return mix(_e504, _e505, vec3(_e508));
}

fn dzc_u0028_vf3_u003b(v_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var m_2: f32;

    let _e465 = (*v_3)[0u];
    let _e467 = (*v_3)[1u];
    let _e469 = (*v_3)[2u];
    m_2 = max(_e465, max(_e467, _e469));
    let _e472 = m_2;
    if (_e472 <= 1f) {
        let _e474 = (*v_3);
        return _e474;
    }
    let _e475 = (*v_3);
    let _e476 = m_2;
    let _e479 = m_2;
    let _e488 = unnamed_2.B_P[61i];
    return mix((_e475 / vec3(_e476)), vec3<f32>(1f, 1f, 1f), vec3((((1f - exp((-((_e479 - 1f)) * 0.35f))) * 0.6f) * (1f - (0.8f * _e488)))));
}

fn dzSp_u0028_vf3_u003b(v_4: ptr<function, vec3<f32>>) -> vec3<f32> {
    var spec: f32;
    var m_3: f32;
    var w_2: f32;
    var a_6: f32;
    var cs: f32;
    var sn: f32;
    var r_3: vec3<f32>;

    let _e472 = unnamed_2.B_P[61i];
    spec = _e472;
    let _e473 = spec;
    if (_e473 <= 0f) {
        let _e475 = (*v_4);
        return _e475;
    }
    let _e477 = (*v_4)[0u];
    let _e479 = (*v_4)[1u];
    let _e481 = (*v_4)[2u];
    m_3 = max(_e477, max(_e479, _e481));
    let _e484 = m_3;
    let _e487 = (*v_4)[0u];
    let _e489 = (*v_4)[2u];
    let _e491 = m_3;
    w_2 = (smoothstep(0.55f, 2.4f, _e484) * smoothstep(0.02f, 0.28f, ((_e487 - _e489) / max(_e491, 0.0001f))));
    let _e496 = w_2;
    if (_e496 <= 0f) {
        let _e498 = (*v_4);
        return _e498;
    }
    let _e499 = spec;
    let _e501 = w_2;
    a_6 = ((2.62f * _e499) * _e501);
    let _e503 = a_6;
    cs = cos(_e503);
    let _e505 = a_6;
    sn = sin(_e505);
    let _e507 = (*v_4);
    let _e508 = cs;
    let _e510 = (*v_4);
    let _e512 = sn;
    let _e515 = (*v_4);
    let _e518 = cs;
    r_3 = (((_e507 * _e508) + (cross(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e510) * _e512)) + ((vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f) * dot(vec3<f32>(0.57735026f, 0.57735026f, 0.57735026f), _e515)) * (1f - _e518)));
    let _e522 = r_3;
    return max(_e522, vec3<f32>(0f, 0f, 0f));
}

fn dzL_u0028_vf2_u003b_u1_u003b(p_5: ptr<function, vec2<f32>>, i_6: ptr<function, u32>) -> vec3<f32> {
    var px: vec2<f32>;
    var s_2: vec3<f32>;
    var param_141: vec3<f32>;
    var param_142: vec3<f32>;

    let _e468 = textureDimensions(T_dz, 0i);
    let _e473 = textureDimensions(T_dz, 0i);
    px = (vec2(0.75f) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e468).x)), f32(bitcast<u32>(vec2<i32>(_e473).y))));
    let _e481 = (*p_5);
    let _e482 = px;
    let _e484 = (_e481 + (_e482 * vec2<f32>(1f, 1f)));
    let _e485 = (*i_6);
    let _e489 = vec3<f32>(_e484.x, _e484.y, f32(_e485));
    let _e495 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e489.x, _e489.y), i32(_e489.z), 0f);
    let _e497 = (*p_5);
    let _e498 = px;
    let _e500 = (_e497 + (_e498 * vec2<f32>(-1f, 1f)));
    let _e501 = (*i_6);
    let _e505 = vec3<f32>(_e500.x, _e500.y, f32(_e501));
    let _e511 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e505.x, _e505.y), i32(_e505.z), 0f);
    let _e514 = (*p_5);
    let _e515 = px;
    let _e517 = (_e514 + (_e515 * vec2<f32>(1f, -1f)));
    let _e518 = (*i_6);
    let _e522 = vec3<f32>(_e517.x, _e517.y, f32(_e518));
    let _e528 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e522.x, _e522.y), i32(_e522.z), 0f);
    let _e531 = (*p_5);
    let _e532 = px;
    let _e534 = (_e531 + (_e532 * vec2<f32>(-1f, -1f)));
    let _e535 = (*i_6);
    let _e539 = vec3<f32>(_e534.x, _e534.y, f32(_e535));
    let _e545 = textureSampleLevel(T_dz, sLin, vec2<f32>(_e539.x, _e539.y), i32(_e539.z), 0f);
    s_2 = (((_e495.xyz + _e511.xyz) + _e528.xyz) + _e545.xyz);
    let _e548 = s_2;
    param_141 = (_e548 * 0.25f);
    let _e550 = dzSp_u0028_vf3_u003b((&param_141));
    param_142 = _e550;
    let _e551 = dzc_u0028_vf3_u003b((&param_142));
    return _e551;
}

fn applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b(cIn: ptr<function, vec3<f32>>, uv_6: ptr<function, vec2<f32>>, fuv_2: ptr<function, vec2<f32>>) -> vec3<f32> {
    var c_10: vec3<f32>;
    var md: f32;
    var local_3: f32;
    var pp: vec2<f32>;
    var lc0_: f32;
    var m_4: f32;
    var ta: f32;
    var dist_2: f32;
    var hw_1: f32;
    var fr_1: f32;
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
    var gl2_1: f32;
    var g: f32;
    var gc: vec3<f32>;
    var tc_1: vec3<f32>;
    var param_158: f32;
    var hb: vec3<f32>;
    var param_159: vec2<f32>;
    var param_160: u32;
    var param_161: f32;
    var mxc: f32;
    var phi_3563_: bool;
    var phi_3571_: bool;
    var phi_3579_: bool;

    let _e509 = (*cIn);
    c_10 = _e509;
    let _e512 = unnamed_2.B_P[50i];
    let _e513 = (_e512 > 0f);
    phi_3563_ = _e513;
    if !(_e513) {
        let _e517 = unnamed_2.B_P[60i];
        phi_3563_ = (_e517 > 0f);
    }
    let _e520 = phi_3563_;
    phi_3571_ = _e520;
    if !(_e520) {
        let _e524 = unnamed_2.B_P[63i];
        phi_3571_ = (_e524 > 0f);
    }
    let _e527 = phi_3571_;
    phi_3579_ = _e527;
    if !(_e527) {
        let _e531 = unnamed_2.B_P[67i];
        phi_3579_ = (_e531 > 0f);
    }
    let _e534 = phi_3579_;
    if !(_e534) {
        let _e536 = c_10;
        return _e536;
    }
    let _e539 = unnamed_2.B_P[50i];
    if (_e539 > 0f) {
        let _e543 = unnamed_2.B_P[51i];
        if (_e543 < 0.5f) {
            local_3 = 1f;
        } else {
            let _e547 = unnamed_2.B_P[51i];
            local_3 = floor((_e547 + 0.5f));
        }
        let _e550 = local_3;
        md = _e550;
        let _e552 = (*fuv_2)[0u];
        let _e554 = (*fuv_2)[1u];
        pp = ((vec2<f32>(_e552, (1f - _e554)) - vec2(0.5f)) * 2f);
        let _e560 = c_10;
        lc0_ = dot(_e560, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        m_4 = 1f;
        let _e562 = md;
        if (_e562 == 3f) {
            let _e566 = unnamed_2.B_P[52i];
            ta = (_e566 * 0.017453292f);
            let _e568 = pp;
            let _e569 = ta;
            let _e572 = ta;
            let _e578 = unnamed_2.B_P[56i];
            dist_2 = abs((dot(_e568, vec2<f32>(-(sin(_e569)), cos(_e572))) - _e578));
            let _e583 = unnamed_2.B_P[55i];
            hw_1 = mix(0.06f, 0.55f, _e583);
            let _e585 = hw_1;
            let _e586 = hw_1;
            let _e588 = dist_2;
            m_4 = smoothstep(_e585, (_e586 + 0.5f), _e588);
        } else {
            let _e592 = unnamed_2.B_P[54i];
            if (_e592 > 0f) {
                let _e596 = unnamed_2.B_P[55i];
                fr_1 = mix(0.1f, 0.8f, _e596);
                let _e598 = fr_1;
                let _e599 = fr_1;
                let _e601 = pp;
                let _e607 = unnamed_2.B_P[54i];
                m_4 = mix(1f, smoothstep(_e598, (_e599 + 0.5f), (length(_e601) * 0.7071f)), _e607);
            }
        }
        let _e611 = unnamed_2.B_P[57i];
        if (_e611 > 0f) {
            let _e613 = lc0_;
            let _e617 = unnamed_2.B_P[57i];
            let _e619 = m_4;
            m_4 = (_e619 * mix(1f, smoothstep(0.15f, 0.75f, _e613), _e617));
        } else {
            let _e623 = unnamed_2.B_P[57i];
            if (_e623 < 0f) {
                let _e625 = lc0_;
                let _e630 = unnamed_2.B_P[57i];
                let _e633 = m_4;
                m_4 = (_e633 * mix(1f, (1f - smoothstep(0.25f, 0.85f, _e625)), -(_e630)));
            }
        }
        let _e635 = m_4;
        t_1 = (clamp(_e635, 0f, 1f) * 3f);
        let _e638 = t_1;
        if (_e638 <= 1f) {
            let _e640 = c_10;
            let _e641 = (*uv_6);
            param_143 = _e641;
            param_144 = 0u;
            let _e642 = dzL_u0028_vf2_u003b_u1_u003b((&param_143), (&param_144));
            let _e643 = t_1;
            bl = mix(_e640, _e642, vec3(_e643));
        } else {
            let _e646 = t_1;
            if (_e646 <= 2f) {
                let _e648 = (*uv_6);
                param_145 = _e648;
                param_146 = 0u;
                let _e649 = dzL_u0028_vf2_u003b_u1_u003b((&param_145), (&param_146));
                let _e650 = (*uv_6);
                param_147 = _e650;
                param_148 = 1u;
                let _e651 = dzL_u0028_vf2_u003b_u1_u003b((&param_147), (&param_148));
                let _e652 = t_1;
                bl = mix(_e649, _e651, vec3((_e652 - 1f)));
            } else {
                let _e656 = (*uv_6);
                param_149 = _e656;
                param_150 = 1u;
                let _e657 = dzL_u0028_vf2_u003b_u1_u003b((&param_149), (&param_150));
                let _e658 = (*uv_6);
                param_151 = _e658;
                param_152 = 2u;
                let _e659 = dzL_u0028_vf2_u003b_u1_u003b((&param_151), (&param_152));
                let _e660 = t_1;
                bl = mix(_e657, _e659, vec3((_e660 - 2f)));
            }
        }
        let _e664 = t_1;
        tw = min(_e664, 1f);
        let _e666 = md;
        if (_e666 == 2f) {
            let _e668 = bl;
            let _e669 = c_10;
            let _e672 = bl;
            let _e680 = tw;
            bl = mix(_e668, (vec3(1f) - ((vec3(1f) - _e669) * (vec3(1f) - clamp((_e672 * 0.9f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((0.55f * _e680)));
        }
        let _e686 = unnamed_2.B_P[53i];
        if (_e686 > 0f) {
            let _e688 = bl;
            let _e691 = unnamed_2.B_P[53i];
            let _e694 = bl;
            let _e698 = tw;
            let _e700 = bl;
            bl = (_e700 + ((((_e688 * _e691) * 0.5f) * smoothstep(0.35f, 0.95f, dot(_e694, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e698));
        }
        let _e704 = unnamed_2.B_P[58i];
        if (_e704 > 0f) {
            let _e708 = unnamed_2.B_P[59i];
            param_153 = (_e708 / 360f);
            let _e710 = hue2rgb_u0028_f1_u003b((&param_153));
            tc = mix(vec3<f32>(1f, 1f, 1f), _e710, vec3(0.6f));
            let _e713 = tc;
            let _e715 = tc;
            tc = (_e715 / vec3(dot(_e713, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e718 = bl;
            let _e719 = bl;
            let _e721 = tc;
            let _e725 = unnamed_2.B_P[58i];
            let _e727 = tw;
            bl = mix(_e718, (_e721 * dot(_e719, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3(((_e725 * 0.85f) * _e727)));
        }
        let _e731 = bl;
        c_10 = _e731;
    }
    let _e734 = unnamed_2.B_P[60i];
    if (_e734 > 0f) {
        let _e736 = (*uv_6);
        param_154 = _e736;
        param_155 = 5u;
        let _e737 = dzL_u0028_vf2_u003b_u1_u003b((&param_154), (&param_155));
        bw = _e737;
        let _e738 = bw;
        lw = dot(_e738, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e740 = bw;
        let _e741 = lw;
        let _e746 = unnamed_2.B_P[60i];
        let _e749 = bw;
        let _e750 = bw;
        let _e754 = unnamed_2.B_P[60i];
        let _e758 = c_10;
        c_10 = (_e758 + ((((_e740 - vec3(_e741)) * _e746) * 1.1f) + (((_e749 * _e750) * _e754) * 0.1f)));
    }
    let _e762 = unnamed_2.B_P[63i];
    if (_e762 > 0f) {
        let _e766 = unnamed_2.B_P[65i];
        if (_e766 < 0.5f) {
            local_4 = 1f;
        } else {
            let _e770 = unnamed_2.B_P[65i];
            local_4 = floor((_e770 + 0.5f));
        }
        let _e773 = local_4;
        gm_1 = _e773;
        let _e774 = (*uv_6);
        param_156 = _e774;
        param_157 = 3u;
        let _e775 = dzL_u0028_vf2_u003b_u1_u003b((&param_156), (&param_157));
        gb = _e775;
        let _e776 = gb;
        gl2_1 = dot(_e776, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e780 = unnamed_2.B_P[63i];
        g = _e780;
        let _e781 = gm_1;
        if (_e781 == 2f) {
            let _e783 = c_10;
            let _e784 = c_10;
            let _e787 = gb;
            let _e795 = g;
            c_10 = mix(_e783, (vec3(1f) - ((vec3(1f) - _e784) * (vec3(1f) - clamp((_e787 * 0.85f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))))), vec3((_e795 * 0.85f)));
            let _e799 = c_10;
            let _e800 = gb;
            let _e801 = g;
            c_10 = mix(_e799, _e800, vec3((_e801 * 0.22f)));
            let _e805 = c_10;
            let _e809 = g;
            let _e811 = c_10;
            c_10 = (_e811 + (((vec3(1f) - _e805) * 0.05f) * _e809));
        } else {
            let _e813 = gb;
            let _e814 = gl2_1;
            gc = (_e813 * smoothstep(0.2f, 0.85f, _e814));
            let _e817 = gm_1;
            if (_e817 == 3f) {
                let _e821 = unnamed_2.B_P[66i];
                param_158 = (_e821 / 360f);
                let _e823 = hue2rgb_u0028_f1_u003b((&param_158));
                tc_1 = _e823;
                let _e824 = gc;
                let _e825 = tc_1;
                let _e826 = gl2_1;
                gc = mix(_e824, ((_e825 * smoothstep(0.12f, 0.8f, _e826)) * 1.1f), vec3(0.8f));
            }
            let _e832 = c_10;
            let _e835 = gc;
            let _e836 = g;
            c_10 = (vec3(1f) - ((vec3(1f) - _e832) * (vec3(1f) - clamp((_e835 * _e836), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e844 = c_10;
            let _e845 = gb;
            let _e846 = g;
            c_10 = mix(_e844, _e845, vec3((_e846 * 0.15f)));
        }
    }
    let _e852 = unnamed_2.B_P[67i];
    if (_e852 > 0f) {
        let _e854 = (*uv_6);
        param_159 = _e854;
        param_160 = 4u;
        let _e855 = dzL_u0028_vf2_u003b_u1_u003b((&param_159), (&param_160));
        hb = _e855;
        let _e858 = unnamed_2.B_P[69i];
        param_161 = (_e858 / 360f);
        let _e860 = hue2rgb_u0028_f1_u003b((&param_161));
        let _e861 = hb;
        let _e870 = unnamed_2.B_P[67i];
        let _e873 = c_10;
        c_10 = (_e873 + (((_e860 * (1f - exp((-(dot(_e861, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) * 4f)))) * _e870) * 0.95f));
    }
    let _e876 = c_10[0u];
    let _e878 = c_10[1u];
    let _e880 = c_10[2u];
    mxc = max(_e876, max(_e878, _e880));
    let _e883 = mxc;
    if (_e883 > 1.3f) {
        let _e885 = mxc;
        let _e887 = c_10;
        c_10 = (_e887 * (1.3f / _e885));
    }
    let _e889 = c_10;
    return max(_e889, vec3<f32>(0f, 0f, 0f));
}

fn srcFix_u0028_vf4_u003b(c_11: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_7: vec3<f32>;
    var l_3: vec3<f32>;
    var s_3: vec3<f32>;

    let _e468 = unnamed.FULL[2u];
    if (_e468 == 0u) {
        let _e470 = (*c_11);
        return _e470;
    }
    let _e471 = (*c_11);
    a_7 = abs(_e471.xyz);
    let _e474 = (*c_11);
    let _e477 = a_7;
    let _e483 = a_7;
    let _e486 = a_7;
    l_3 = (sign(_e474.xyz) * select(pow(((_e477 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e483 / vec3(12.92f)), (_e486 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e490 = l_3;
    let _e492 = l_3;
    let _e494 = l_3;
    s_3 = vec3<f32>(dot(_e490, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e492, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e494, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e497 = s_3;
    a_7 = abs(_e497);
    let _e499 = s_3;
    let _e501 = a_7;
    let _e506 = a_7;
    let _e508 = a_7;
    let _e511 = (sign(_e499) * select(((pow(_e501, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e506 * 12.92f), (_e508 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e513 = (*c_11)[3u];
    return vec4<f32>(_e511.x, _e511.y, _e511.z, _e513);
}

fn applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b(base: ptr<function, vec3<f32>>, uv_7: ptr<function, vec2<f32>>, fuv_3: ptr<function, vec2<f32>>, outSize_2: ptr<function, vec2<f32>>, size_2: ptr<function, vec2<f32>>, mv: ptr<function, vec4<f32>>) -> vec3<f32> {
    var dv: vec2<f32>;
    var dl_1: f32;
    var sh: vec2<f32>;
    var dp: vec2<f32>;
    var du: vec2<f32>;
    var ab: vec3<f32>;
    var param_162: vec4<f32>;
    var param_163: vec4<f32>;

    let _e478 = unnamed_2.B_P[62i];
    if (_e478 <= 0f) {
        let _e480 = (*base);
        return _e480;
    }
    let _e481 = (*fuv_3);
    dv = (_e481 - vec2(0.5f));
    let _e484 = dv;
    dl_1 = length(_e484);
    let _e486 = dv;
    let _e487 = dl_1;
    let _e493 = unnamed_2.B_P[62i];
    sh = (((_e486 * (0.35f + (1.5f * _e487))) * _e493) * 0.03f);
    let _e496 = sh;
    let _e497 = (*outSize_2);
    dp = (_e496 * _e497);
    let _e500 = (*mv)[0u];
    let _e502 = dp[0u];
    let _e505 = (*mv)[1u];
    let _e507 = dp[1u];
    let _e511 = (*mv)[2u];
    let _e513 = dp[0u];
    let _e516 = (*mv)[3u];
    let _e518 = dp[1u];
    let _e522 = (*size_2);
    du = (vec2<f32>(((_e500 * _e502) + (_e505 * _e507)), ((_e511 * _e513) + (_e516 * _e518))) / _e522);
    let _e524 = (*base);
    ab = _e524;
    let _e525 = (*uv_7);
    let _e526 = du;
    let _e528 = textureSampleLevel(T_src, sLin, (_e525 + _e526), 0f);
    param_162 = _e528;
    let _e529 = srcFix_u0028_vf4_u003b((&param_162));
    ab[0u] = clamp(_e529.x, 0f, 1f);
    let _e533 = (*uv_7);
    let _e534 = du;
    let _e536 = textureSampleLevel(T_src, sLin, (_e533 - _e534), 0f);
    param_163 = _e536;
    let _e537 = srcFix_u0028_vf4_u003b((&param_163));
    ab[2u] = clamp(_e537.z, 0f, 1f);
    let _e541 = ab;
    return _e541;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_5: ptr<function, f32>) -> f32 {
    var t_2: f32;

    let _e466 = (*x_5);
    let _e467 = (*e0_);
    let _e469 = (*e1_1);
    let _e470 = (*e0_);
    t_2 = clamp(((_e466 - _e467) / (_e469 - _e470)), 0f, 1f);
    let _e474 = t_2;
    let _e475 = t_2;
    let _e477 = t_2;
    return ((_e474 * _e475) * (3f - (2f * _e477)));
}

fn frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b(fr_2: ptr<function, vec4<f32>>, dO: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom: ptr<function, f32>) -> vec4<f32> {
    var de: f32;
    var ln: f32;
    var param_164: f32;
    var param_165: f32;
    var param_166: f32;
    var dk: f32;
    var param_167: f32;
    var param_168: f32;
    var param_169: f32;
    var c_12: vec3<f32>;

    let _e477 = (*cv)[0u];
    let _e480 = (*dO)[0u];
    let _e484 = (*cv)[1u];
    let _e487 = (*dO)[1u];
    de = min(((0.5f * _e477) - abs(_e480)), ((0.5f * _e484) - abs(_e487)));
    let _e491 = (*zoom);
    let _e493 = (*zoom);
    param_164 = (0.7f / _e491);
    param_165 = (1.5f / _e493);
    let _e495 = de;
    param_166 = _e495;
    let _e496 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_164), (&param_165), (&param_166));
    ln = (1f - _e496);
    let _e498 = (*fr_2);
    param_167 = 0.18f;
    param_168 = 0.38f;
    param_169 = dot(_e498.xyz, vec3<f32>(0.3f, 0.6f, 0.1f));
    let _e501 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_167), (&param_168), (&param_169));
    dk = (1f - _e501);
    let _e503 = (*fr_2);
    let _e505 = ln;
    let _e506 = dk;
    c_12 = mix(_e503.xyz, vec3<f32>(0.4f, 0.4f, 0.4f), vec3(((_e505 * _e506) * 0.9f)));
    let _e511 = c_12;
    let _e513 = (*fr_2)[3u];
    return vec4<f32>(_e511.x, _e511.y, _e511.z, _e513);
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

    let _e476 = (*h_4);
    texel = (_e476 / 36f);
    let _e478 = texel;
    if !((_e478 > 0f)) {
        return 0f;
    }
    let _e482 = (*q_4)[0u];
    let _e483 = texel;
    tx = (_e482 / _e483);
    let _e486 = (*q_4)[1u];
    let _e487 = texel;
    ty_1 = (_e486 / _e487);
    let _e489 = (*row);
    if (_e489 == 0i) {
        let _e492 = (*tw4_)[0u];
        local_5 = _e492;
    } else {
        let _e493 = (*row);
        if (_e493 == 1i) {
            let _e496 = (*tw4_)[1u];
            local_6 = _e496;
        } else {
            let _e497 = (*row);
            if (_e497 == 2i) {
                let _e500 = (*tw4_)[2u];
                local_7 = _e500;
            } else {
                let _e502 = (*tw4_)[3u];
                local_7 = _e502;
            }
            let _e503 = local_7;
            local_6 = _e503;
        }
        let _e504 = local_6;
        local_5 = _e504;
    }
    let _e505 = local_5;
    tw_1 = _e505;
    let _e506 = tx;
    let _e508 = tx;
    let _e509 = tw_1;
    let _e512 = ty_1;
    let _e515 = ty_1;
    if ((((_e506 < 0f) || (_e508 > _e509)) || (_e512 < -14f)) || (_e515 > 48f)) {
        return 0f;
    }
    let _e518 = texel;
    let _e519 = (*zoom_1);
    lod_6 = max(log2((1f / max((_e518 * _e519), 0.000001f))), 0f);
    let _e525 = tx;
    let _e527 = (*row);
    let _e531 = ty_1;
    tuv = vec2<f32>((_e525 / 4096f), ((((f32(_e527) * 64f) + 50f) - _e531) / 256f));
    let _e535 = tuv;
    let _e536 = lod_6;
    let _e537 = textureSampleLevel(T_frTex, frTxtSmp, _e535, _e536);
    return _e537.x;
}

fn fr_hash12_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e465 = (*p_6)[0u];
    let _e467 = (*p_6)[1u];
    let _e469 = (*p_6)[0u];
    p3_1 = fract((vec3<f32>(_e465, _e467, _e469) * 0.1031f));
    let _e473 = p3_1;
    let _e474 = p3_1;
    let _e479 = p3_1;
    p3_1 = (_e479 + vec3(dot(_e473, (_e474.yzx + vec3(33.33f)))));
    let _e483 = p3_1[0u];
    let _e485 = p3_1[1u];
    let _e488 = p3_1[2u];
    return fract(((_e483 + _e485) * _e488));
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

    let _e471 = (*p_7);
    i_7 = floor(_e471);
    let _e473 = (*p_7);
    f_5 = fract(_e473);
    let _e475 = f_5;
    let _e476 = f_5;
    let _e478 = f_5;
    f_5 = ((_e475 * _e476) * (vec2(3f) - (_e478 * 2f)));
    let _e483 = i_7;
    param_170 = _e483;
    let _e484 = fr_hash12_u0028_vf2_u003b((&param_170));
    let _e485 = i_7;
    param_171 = (_e485 + vec2<f32>(1f, 0f));
    let _e487 = fr_hash12_u0028_vf2_u003b((&param_171));
    let _e489 = f_5[0u];
    a_8 = mix(_e484, _e487, _e489);
    let _e491 = i_7;
    param_172 = (_e491 + vec2<f32>(0f, 1f));
    let _e493 = fr_hash12_u0028_vf2_u003b((&param_172));
    let _e494 = i_7;
    param_173 = (_e494 + vec2<f32>(1f, 1f));
    let _e496 = fr_hash12_u0028_vf2_u003b((&param_173));
    let _e498 = f_5[0u];
    b_4 = mix(_e493, _e496, _e498);
    let _e500 = a_8;
    let _e501 = b_4;
    let _e503 = f_5[1u];
    return mix(_e500, _e501, _e503);
}

fn frFbm_u0028_vf2_u003b(p_8: ptr<function, vec2<f32>>) -> f32 {
    var s_4: f32;
    var a_9: f32;
    var k_2: i32;
    var param_174: vec2<f32>;

    s_4 = 0f;
    a_9 = 0.5f;
    k_2 = 0i;
    loop {
        let _e467 = k_2;
        if (_e467 < 5i) {
            let _e469 = a_9;
            let _e470 = (*p_8);
            param_174 = _e470;
            let _e471 = frN_u0028_vf2_u003b((&param_174));
            let _e473 = s_4;
            s_4 = (_e473 + (_e469 * _e471));
            let _e475 = (*p_8);
            (*p_8) = ((_e475 * 2.03f) + vec2(17.3f));
            let _e479 = a_9;
            a_9 = (_e479 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e481 = k_2;
            k_2 = (_e481 + 1i);
        }
    }
    let _e483 = s_4;
    return (_e483 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_10: ptr<function, f32>, c_13: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e467 = (*A);
    let _e468 = (*a_10);
    let _e470 = (*A);
    let _e471 = (*a_10);
    n_1 = ((_e467 + _e468) - (_e470 * _e471));
    let _e474 = (*C);
    let _e475 = (*A);
    let _e477 = (*a_10);
    let _e480 = (*c_13);
    let _e481 = (*a_10);
    let _e484 = n_1;
    (*C) = ((((_e474 * _e475) * (1f - _e477)) + (_e480 * _e481)) / vec3(max(_e484, 0.0001f)));
    let _e488 = n_1;
    (*A) = _e488;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_3: ptr<function, f32>) -> f32 {
    var param_175: vec2<f32>;

    let _e465 = (*seed_2);
    let _e467 = (*k_3);
    let _e470 = (*k_3);
    param_175 = vec2<f32>(((_e465 * 0.731f) + (_e467 * 7.13f)), (_e470 + 1.7f));
    let _e473 = fr_hash12_u0028_vf2_u003b((&param_175));
    return _e473;
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_9: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_4: ptr<function, f32>) -> f32 {
    var q_5: vec2<f32>;

    let _e466 = (*p_9);
    let _e468 = (*hp);
    let _e470 = (*r_4);
    q_5 = ((abs(_e466) - _e468) + vec2(_e470));
    let _e473 = q_5;
    let _e477 = q_5[0u];
    let _e479 = q_5[1u];
    let _e483 = (*r_4);
    return ((length(max(_e473, vec2<f32>(0f, 0f))) + min(max(_e477, _e479), 0f)) - _e483);
}

fn fr_hue2rgb_u0028_f1_u003b(h_5: ptr<function, f32>) -> vec3<f32> {
    var p_10: vec3<f32>;

    let _e464 = (*h_5);
    p_10 = (abs(((fract((vec3(_e464) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e474 = p_10;
    return clamp(_e474, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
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
    var k_4: f32;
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
    var phi_2511_: bool;
    var phi_2520_: bool;

    let _e857 = (*zoom_2);
    aa = (0.8f / _e857);
    let _e859 = (*dO_1);
    let _e860 = (*cen_1);
    p_11 = (_e859 - _e860);
    let _e864 = unnamed_2.B_P[89i];
    seed_3 = (_e864 * 13.17f);
    let _e868 = unnamed_2.B_P[85i];
    lum = _e868;
    let _e869 = lum;
    let _e876 = unnamed_2.B_P[84i];
    chroma = ((1f - abs(((2f * _e869) - 1f))) * _e876);
    let _e878 = lum;
    let _e880 = chroma;
    let _e883 = unnamed_2.B_P[83i];
    param_176 = (_e883 / 360f);
    let _e885 = fr_hue2rgb_u0028_f1_u003b((&param_176));
    col_1 = clamp((vec3(_e878) + ((_e885 - vec3(0.5f)) * _e880)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e892 = (*hp_1)[0u];
    let _e894 = (*hp_1)[1u];
    mh = min(_e892, _e894);
    let _e898 = unnamed_2.B_P[86i];
    let _e900 = mh;
    rr = ((_e898 * 0.35f) * _e900);
    let _e904 = unnamed_2.B_P[88i];
    rough = _e904;
    let _e905 = p_11;
    param_177 = _e905;
    let _e906 = (*hp_1);
    param_178 = _e906;
    let _e907 = rr;
    param_179 = _e907;
    let _e908 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_177), (&param_178), (&param_179));
    sd = _e908;
    let _e909 = aa;
    param_180 = -(_e909);
    let _e911 = aa;
    param_181 = _e911;
    let _e912 = sd;
    param_182 = _e912;
    let _e913 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_180), (&param_181), (&param_182));
    cov = (1f - _e913);
    let _e915 = col_1;
    fc = _e915;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e916 = p_11;
    let _e917 = (*T);
    param_183 = (_e916 + vec2<f32>(0f, (_e917 * 0.1f)));
    let _e921 = (*hp_1);
    param_184 = _e921;
    let _e922 = rr;
    param_185 = _e922;
    let _e923 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_183), (&param_184), (&param_185));
    sdS = _e923;
    let _e926 = unnamed_2.B_P[87i];
    let _e928 = sdS;
    let _e931 = (*T);
    shadow = ((_e926 * 0.6f) * exp((-(max(_e928, 0f)) / max((_e931 * 0.28f), 1f))));
    let _e937 = (*st_1);
    if (_e937 == 1i) {
        let _e939 = shadow;
        let _e941 = fc;
        fc = (_e941 * (1f - _e939));
    } else {
        let _e943 = (*st_1);
        if (_e943 == 2i) {
            let _e945 = (*T);
            tt_3 = (_e945 * 0.85f);
            let _e947 = sd;
            let _e950 = tt_3;
            let _e957 = fc;
            fc = (_e957 * (1f - (0.22f * exp((-(max(_e947, 0f)) / max((_e950 * 0.018f), 1f))))));
            let _e959 = shadow;
            let _e961 = fc;
            fc = (_e961 * (1f - _e959));
        } else {
            let _e963 = (*st_1);
            if (_e963 == 3i) {
                let _e965 = (*T);
                tt_4 = (_e965 * 1.7f);
                let _e967 = p_11;
                let _e969 = (*hp_1);
                qq = (abs(_e967) - _e969);
                let _e972 = qq[0u];
                let _e974 = qq[1u];
                if (_e972 > _e974) {
                    let _e977 = p_11[0u];
                    local_8 = vec2<f32>(sign(_e977), 0f);
                } else {
                    let _e981 = p_11[1u];
                    local_8 = vec2<f32>(0f, sign(_e981));
                }
                let _e984 = local_8;
                nrm = _e984;
                let _e985 = nrm;
                shade = dot(_e985, vec2<f32>(-0.7071f, 0.7071f));
                let _e987 = tt_4;
                bw_1 = (_e987 * 0.085f);
                let _e989 = bw_1;
                let _e990 = aa;
                let _e992 = bw_1;
                let _e993 = aa;
                param_186 = (_e989 - _e990);
                param_187 = (_e992 + _e993);
                let _e995 = sd;
                param_188 = _e995;
                let _e996 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_186), (&param_187), (&param_188));
                let _e998 = sd;
                ring = ((1f - _e996) * step(0f, _e998));
                let _e1001 = fc;
                let _e1002 = shade;
                let _e1006 = shade;
                lit = clamp(((_e1001 * (1f + (0.16f * _e1002))) + vec3((0.04f * _e1006))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e1011 = fc;
                let _e1012 = lit;
                let _e1013 = ring;
                fc = mix(_e1011, _e1012, vec3(_e1013));
                let _e1016 = sd;
                let _e1019 = tt_4;
                let _e1026 = fc;
                fc = (_e1026 * (1f - (0.28f * exp((-(max(_e1016, 0f)) / max((_e1019 * 0.01f), 0.9f))))));
                let _e1028 = shadow;
                let _e1031 = fc;
                fc = (_e1031 * (1f - (_e1028 * 0.8f)));
            } else {
                let _e1033 = (*st_1);
                if (_e1033 == 4i) {
                    let _e1035 = mh;
                    let _e1039 = unnamed_2.B_P[86i];
                    let _e1041 = mh;
                    r4_ = ((0.018f * _e1035) + ((_e1039 * 0.3f) * _e1041));
                    let _e1044 = p_11;
                    param_189 = _e1044;
                    let _e1045 = (*hp_1);
                    param_190 = _e1045;
                    let _e1046 = r4_;
                    param_191 = _e1046;
                    let _e1047 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_189), (&param_190), (&param_191));
                    sd = _e1047;
                    let _e1048 = aa;
                    param_192 = -(_e1048);
                    let _e1050 = aa;
                    param_193 = _e1050;
                    let _e1051 = sd;
                    param_194 = _e1051;
                    let _e1052 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_192), (&param_193), (&param_194));
                    cov = (1f - _e1052);
                    let _e1054 = p_11;
                    let _e1055 = (*T);
                    param_195 = (_e1054 + vec2<f32>(0f, (_e1055 * 0.1f)));
                    let _e1059 = (*hp_1);
                    param_196 = _e1059;
                    let _e1060 = r4_;
                    param_197 = _e1060;
                    let _e1061 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_195), (&param_196), (&param_197));
                    sdS = _e1061;
                    let _e1062 = sd;
                    let _e1065 = (*T);
                    let _e1072 = fc;
                    fc = (_e1072 * (1f - (0.2f * exp((-(max(_e1062, 0f)) / max((_e1065 * 0.02f), 1f))))));
                    let _e1076 = unnamed_2.B_P[87i];
                    let _e1078 = sdS;
                    let _e1081 = (*T);
                    let _e1088 = fc;
                    fc = (_e1088 * (1f - ((_e1076 * 0.6f) * exp((-(max(_e1078, 0f)) / max((_e1081 * 0.28f), 1f))))));
                } else {
                    let _e1090 = (*st_1);
                    if (_e1090 == 5i) {
                        let _e1092 = rr;
                        let _e1094 = p_11;
                        param_198 = _e1094;
                        let _e1095 = (*hp_1);
                        param_199 = _e1095;
                        param_200 = (_e1092 * 0.5f);
                        let _e1096 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_198), (&param_199), (&param_200));
                        sd = _e1096;
                        let _e1097 = aa;
                        param_201 = -(_e1097);
                        let _e1099 = aa;
                        param_202 = _e1099;
                        let _e1100 = sd;
                        param_203 = _e1100;
                        let _e1101 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_201), (&param_202), (&param_203));
                        cov = (1f - _e1101);
                        let _e1103 = p_11;
                        let _e1104 = (*T);
                        let _e1106 = (*T);
                        param_204 = (_e1103 + vec2<f32>((_e1104 * 0.04f), (_e1106 * 0.1f)));
                        let _e1110 = (*hp_1);
                        param_205 = _e1110;
                        param_206 = 0f;
                        let _e1111 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_204), (&param_205), (&param_206));
                        sdW = _e1111;
                        let _e1114 = unnamed_2.B_P[87i];
                        let _e1117 = sdW;
                        let _e1120 = (*T);
                        sh2_ = ((max(_e1114, 0.35f) * 0.6f) * exp((-(max(_e1117, 0f)) / max((_e1120 * 0.3f), 1f))));
                        let _e1126 = col_1;
                        let _e1127 = sh2_;
                        fc = (_e1126 * (1f - _e1127));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_8 = 0i;
                        loop {
                            let _e1130 = i_8;
                            if (_e1130 < 2i) {
                                let _e1132 = i_8;
                                sx = select(1f, -1f, (_e1132 == 0i));
                                let _e1135 = i_8;
                                a_11 = select(-0.7854f, 0.7854f, (_e1135 == 0i));
                                let _e1138 = p_11;
                                let _e1139 = (*hp_1);
                                let _e1140 = sx;
                                let _e1144 = sx;
                                let _e1146 = (*T);
                                let _e1149 = (*T);
                                v_5 = ((_e1138 - (_e1139 * vec2<f32>(_e1140, 1f))) - vec2<f32>(((-(_e1144) * _e1146) * 0.1f), (-(_e1149) * 0.1f)));
                                let _e1154 = a_11;
                                let _e1157 = v_5[0u];
                                let _e1159 = a_11;
                                let _e1162 = v_5[1u];
                                let _e1165 = a_11;
                                let _e1169 = v_5[0u];
                                let _e1171 = a_11;
                                let _e1174 = v_5[1u];
                                q_6 = vec2<f32>(((cos(_e1154) * _e1157) + (sin(_e1159) * _e1162)), ((-(sin(_e1165)) * _e1169) + (cos(_e1171) * _e1174)));
                                let _e1178 = (*T);
                                tw_2 = (_e1178 * 1.9f);
                                let _e1180 = (*T);
                                th = (_e1180 * 0.68f);
                                let _e1183 = q_6[1u];
                                let _e1184 = th;
                                zig = (abs((fract((_e1183 / (_e1184 * 0.16f))) - 0.5f)) * 2f);
                                let _e1191 = tw_2;
                                let _e1193 = zig;
                                let _e1194 = th;
                                ex = ((_e1191 * 0.5f) - ((_e1193 * _e1194) * 0.1f));
                                let _e1198 = aa;
                                let _e1201 = q_6[0u];
                                let _e1203 = ex;
                                let _e1206 = q_6[1u];
                                let _e1208 = th;
                                param_207 = -(_e1198);
                                let _e1212 = aa;
                                param_208 = _e1212;
                                param_209 = max((abs(_e1201) - _e1203), (abs(_e1206) - (_e1208 * 0.5f)));
                                let _e1213 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_207), (&param_208), (&param_209));
                                inT = (1f - _e1213);
                                let _e1215 = seed_3;
                                param_210 = _e1215;
                                param_211 = 1f;
                                let _e1216 = frHv_u0028_f1_u003b_f1_u003b((&param_210), (&param_211));
                                let _e1217 = i_8;
                                hh = fract((_e1216 + (f32(_e1217) * 0.37f)));
                                let _e1222 = hh;
                                param_212 = _e1222;
                                let _e1223 = fr_hue2rgb_u0028_f1_u003b((&param_212));
                                tc_2 = mix(_e1223, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1226 = q_6[0u];
                                let _e1227 = (*T);
                                let _e1231 = q_6[1u];
                                let _e1232 = (*T);
                                let _e1236 = seed_3;
                                param_213 = (vec2<f32>((_e1226 / (_e1227 * 0.03f)), (_e1231 / (_e1232 * 0.6f))) + vec2(_e1236));
                                let _e1239 = frN_u0028_vf2_u003b((&param_213));
                                let _e1242 = tc_2;
                                tc_2 = (_e1242 * (0.94f + (0.06f * _e1239)));
                                let _e1244 = th;
                                let _e1247 = q_6[1u];
                                param_214 = 0f;
                                param_215 = (_e1244 * 0.5f);
                                param_216 = abs(_e1247);
                                let _e1249 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_214), (&param_215), (&param_216));
                                let _e1252 = tc_2;
                                tc_2 = (_e1252 + vec3((0.05f * (1f - _e1249))));
                                let _e1255 = inT;
                                let _e1257 = tA;
                                param_217 = _e1257;
                                let _e1258 = tC;
                                param_218 = _e1258;
                                param_219 = (_e1255 * 0.8f);
                                let _e1259 = tc_2;
                                param_220 = _e1259;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_217), (&param_218), (&param_219), (&param_220));
                                let _e1260 = param_217;
                                tA = _e1260;
                                let _e1261 = param_218;
                                tC = _e1261;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1262 = i_8;
                                i_8 = (_e1262 + 1i);
                            }
                        }
                        let _e1264 = fc;
                        let _e1265 = tC;
                        let _e1266 = tA;
                        fc = mix(_e1264, _e1265, vec3(_e1266));
                        let _e1269 = tA;
                        innerA = _e1269;
                        let _e1270 = tC;
                        innerC = _e1270;
                    } else {
                        let _e1271 = (*st_1);
                        if (_e1271 == 6i) {
                            let _e1273 = seed_3;
                            param_221 = _e1273;
                            param_222 = 1f;
                            let _e1274 = frHv_u0028_f1_u003b_f1_u003b((&param_221), (&param_222));
                            v0_ = _e1274;
                            let _e1275 = seed_3;
                            param_223 = _e1275;
                            param_224 = 2f;
                            let _e1276 = frHv_u0028_f1_u003b_f1_u003b((&param_223), (&param_224));
                            v1_ = _e1276;
                            let _e1277 = seed_3;
                            param_225 = _e1277;
                            param_226 = 3f;
                            let _e1278 = frHv_u0028_f1_u003b_f1_u003b((&param_225), (&param_226));
                            v2_ = _e1278;
                            let _e1279 = seed_3;
                            param_227 = _e1279;
                            param_228 = 4f;
                            let _e1280 = frHv_u0028_f1_u003b_f1_u003b((&param_227), (&param_228));
                            v3_ = _e1280;
                            let _e1281 = seed_3;
                            param_229 = _e1281;
                            param_230 = 5f;
                            let _e1282 = frHv_u0028_f1_u003b_f1_u003b((&param_229), (&param_230));
                            v4_ = _e1282;
                            let _e1283 = (*T);
                            let _e1284 = v0_;
                            let _e1289 = unnamed_2.B_P[81i];
                            bk = ((_e1283 * mix(0.45f, 0.95f, _e1284)) * ((0.7f + ((0.6f * _e1289) * 0f)) + 0f));
                            let _e1295 = v3_;
                            let _e1298 = mh;
                            let _e1302 = unnamed_2.B_P[86i];
                            let _e1304 = mh;
                            rP = (((0.004f + (0.03f * _e1295)) * _e1298) + ((_e1302 * 0.3f) * _e1304));
                            let _e1307 = p_11;
                            let _e1308 = (*T);
                            let _e1312 = seed_3;
                            param_231 = ((_e1307 / vec2((_e1308 * 0.7f))) + vec2(_e1312));
                            let _e1315 = frFbm_u0028_vf2_u003b((&param_231));
                            let _e1317 = p_11;
                            let _e1318 = (*T);
                            let _e1322 = seed_3;
                            param_232 = ((_e1317 / vec2((_e1318 * 0.1f))) + vec2(_e1322));
                            let _e1325 = frN_u0028_vf2_u003b((&param_232));
                            nP = ((_e1315 * 0.65f) + (_e1325 * 0.35f));
                            let _e1328 = p_11;
                            param_233 = _e1328;
                            let _e1329 = (*hp_1);
                            param_234 = _e1329;
                            let _e1330 = rP;
                            param_235 = _e1330;
                            let _e1331 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_233), (&param_234), (&param_235));
                            let _e1332 = nP;
                            let _e1333 = (*T);
                            let _e1336 = rough;
                            sdP = (_e1331 + (((_e1332 * _e1333) * 0.05f) * (0.4f + (_e1336 * 1.5f))));
                            let _e1341 = aa;
                            param_236 = -(_e1341);
                            let _e1343 = aa;
                            param_237 = _e1343;
                            let _e1344 = sdP;
                            param_238 = _e1344;
                            let _e1345 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_236), (&param_237), (&param_238));
                            cov = (1f - _e1345);
                            let _e1347 = p_11;
                            let _e1348 = (*T);
                            let _e1349 = v1_;
                            let _e1354 = seed_3;
                            param_239 = (((_e1347 / vec2((_e1348 * mix(1.2f, 3f, _e1349)))) + vec2((_e1354 * 1.1f))) + vec2(3f));
                            let _e1360 = frFbm_u0028_vf2_u003b((&param_239));
                            let _e1362 = bk;
                            let _e1364 = v2_;
                            let _e1367 = rough;
                            wv = ((((_e1360 - 0.5f) * _e1362) * mix(0.5f, 1.3f, _e1364)) * (0.5f + _e1367));
                            let _e1370 = bk;
                            let _e1371 = v4_;
                            let _e1374 = rP;
                            rO = ((_e1370 * mix(0.8f, 2.4f, _e1371)) + _e1374);
                            let _e1376 = (*hp_1);
                            let _e1377 = bk;
                            let _e1380 = p_11;
                            param_240 = _e1380;
                            param_241 = (_e1376 + vec2(_e1377));
                            let _e1381 = rO;
                            param_242 = _e1381;
                            let _e1382 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_240), (&param_241), (&param_242));
                            let _e1383 = wv;
                            let _e1385 = p_11;
                            let _e1386 = (*T);
                            let _e1390 = seed_3;
                            param_243 = (((_e1385 / vec2((_e1386 * 0.06f))) + vec2(_e1390)) + vec2(9f));
                            let _e1395 = frN_u0028_vf2_u003b((&param_243));
                            let _e1397 = (*T);
                            let _e1400 = rough;
                            sdB = ((_e1382 - _e1383) + ((((_e1395 - 0.5f) * _e1397) * 0.05f) * (0.3f + _e1400)));
                            let _e1404 = aa;
                            param_244 = -(_e1404);
                            let _e1406 = aa;
                            param_245 = _e1406;
                            let _e1407 = sdB;
                            param_246 = _e1407;
                            let _e1408 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_244), (&param_245), (&param_246));
                            blk = (1f - _e1408);
                            let _e1410 = (*T);
                            cell_4 = max((_e1410 * 0.07f), 1.5f);
                            let _e1413 = (*dO_1);
                            let _e1414 = cell_4;
                            cp = floor((_e1413 / vec2(_e1414)));
                            let _e1418 = cp;
                            let _e1419 = seed_3;
                            param_247 = (_e1418 + vec2((_e1419 * 0.37f)));
                            let _e1423 = fr_hash12_u0028_vf2_u003b((&param_247));
                            sp_2 = _e1423;
                            let _e1424 = sdB;
                            let _e1427 = (*T);
                            nearB = exp((-(max(_e1424, 0f)) / (_e1427 * 0.22f)));
                            let _e1431 = rough;
                            param_248 = (0.82f - (0.2f * _e1431));
                            param_249 = 0.97f;
                            let _e1434 = sp_2;
                            param_250 = _e1434;
                            let _e1435 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_248), (&param_249), (&param_250));
                            let _e1436 = nearB;
                            let _e1438 = sdB;
                            dotR = ((_e1435 * _e1436) * step(0f, _e1438));
                            let _e1441 = (*dO_1);
                            let _e1442 = cell_4;
                            cf = (fract((_e1441 / vec2(_e1442))) - vec2(0.5f));
                            let _e1448 = dotR;
                            let _e1449 = cf;
                            let _e1451 = cp;
                            param_251 = (_e1451 + vec2(7f));
                            let _e1454 = fr_hash12_u0028_vf2_u003b((&param_251));
                            param_252 = 0.25f;
                            param_253 = 0.5f;
                            param_254 = (length(_e1449) / (0.5f + (0.4f * _e1454)));
                            let _e1458 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_252), (&param_253), (&param_254));
                            spl = (_e1448 * (1f - _e1458));
                            let _e1461 = blk;
                            let _e1462 = spl;
                            blk = max(_e1461, _e1462);
                            let _e1464 = col_1;
                            paper = _e1464;
                            let _e1465 = paper;
                            let _e1466 = shadow;
                            let _e1470 = blk;
                            fc = mix((_e1465 * (1f - (_e1466 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1470));
                            let _e1473 = sdP;
                            let _e1477 = (*T);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1473), 0f)) / max((_e1477 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1484 = (*st_1);
                            if (_e1484 == 7i) {
                                let _e1486 = seed_3;
                                param_255 = _e1486;
                                param_256 = 1f;
                                let _e1487 = frHv_u0028_f1_u003b_f1_u003b((&param_255), (&param_256));
                                v0_1 = _e1487;
                                let _e1488 = seed_3;
                                param_257 = _e1488;
                                param_258 = 2f;
                                let _e1489 = frHv_u0028_f1_u003b_f1_u003b((&param_257), (&param_258));
                                v1_1 = _e1489;
                                let _e1490 = seed_3;
                                param_259 = _e1490;
                                param_260 = 3f;
                                let _e1491 = frHv_u0028_f1_u003b_f1_u003b((&param_259), (&param_260));
                                v2_1 = _e1491;
                                let _e1492 = seed_3;
                                param_261 = _e1492;
                                param_262 = 4f;
                                let _e1493 = frHv_u0028_f1_u003b_f1_u003b((&param_261), (&param_262));
                                v3_1 = _e1493;
                                let _e1494 = seed_3;
                                param_263 = _e1494;
                                param_264 = 5f;
                                let _e1495 = frHv_u0028_f1_u003b_f1_u003b((&param_263), (&param_264));
                                v4_1 = _e1495;
                                let _e1496 = v2_1;
                                if (_e1496 < 0.22f) {
                                    local_9 = 0i;
                                } else {
                                    let _e1498 = v2_1;
                                    if (_e1498 < 0.5f) {
                                        local_10 = 1i;
                                    } else {
                                        let _e1500 = v2_1;
                                        local_10 = select(3i, 2i, (_e1500 < 0.78f));
                                    }
                                    let _e1503 = local_10;
                                    local_9 = _e1503;
                                }
                                let _e1504 = local_9;
                                tm = _e1504;
                                let _e1505 = (*T);
                                let _e1506 = v0_1;
                                bk_1 = (_e1505 * mix(0.45f, 0.85f, _e1506));
                                let _e1509 = bk_1;
                                let _e1510 = tm;
                                if (_e1510 == 0i) {
                                    let _e1512 = (*T);
                                    let _e1514 = v1_1;
                                    local_11 = ((_e1512 * 0.15f) * _e1514);
                                } else {
                                    let _e1516 = (*T);
                                    let _e1517 = v1_1;
                                    local_11 = (_e1516 * mix(0.62f, 0.95f, _e1517));
                                }
                                let _e1520 = local_11;
                                bkB = (_e1509 + _e1520);
                                let _e1522 = v3_1;
                                let _e1525 = mh;
                                let _e1529 = unnamed_2.B_P[86i];
                                let _e1531 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1522)) * _e1525) + ((_e1529 * 0.3f) * _e1531));
                                let _e1534 = p_11;
                                param_265 = _e1534;
                                let _e1535 = (*hp_1);
                                param_266 = _e1535;
                                let _e1536 = rP_1;
                                param_267 = _e1536;
                                let _e1537 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_265), (&param_266), (&param_267));
                                sdPh = _e1537;
                                let _e1538 = p_11;
                                let _e1539 = (*T);
                                let _e1543 = seed_3;
                                param_268 = ((_e1538 / vec2((_e1539 * 0.5f))) + vec2(_e1543));
                                let _e1546 = frFbm_u0028_vf2_u003b((&param_268));
                                let _e1548 = p_11;
                                let _e1549 = (*T);
                                let _e1553 = seed_3;
                                param_269 = ((_e1548 / vec2((_e1549 * 0.08f))) + vec2(_e1553));
                                let _e1556 = frN_u0028_vf2_u003b((&param_269));
                                nP_1 = ((_e1546 * 0.7f) + (_e1556 * 0.3f));
                                let _e1559 = sdPh;
                                let _e1560 = nP_1;
                                let _e1561 = (*T);
                                let _e1564 = rough;
                                sdP_1 = (_e1559 + (((_e1560 * _e1561) * 0.07f) * (0.3f + (_e1564 * 1.4f))));
                                let _e1569 = aa;
                                param_270 = -(_e1569);
                                let _e1571 = aa;
                                param_271 = _e1571;
                                let _e1572 = sdP_1;
                                param_272 = _e1572;
                                let _e1573 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_270), (&param_271), (&param_272));
                                cov = (1f - _e1573);
                                let _e1575 = (*hp_1);
                                let _e1576 = bk_1;
                                let _e1577 = bk_1;
                                let _e1578 = bkB;
                                hpB = (_e1575 + vec2<f32>(_e1576, ((_e1577 + _e1578) * 0.5f)));
                                let _e1583 = bk_1;
                                let _e1584 = bkB;
                                cB = vec2<f32>(0f, ((_e1583 - _e1584) * 0.5f));
                                let _e1588 = p_11;
                                let _e1589 = cB;
                                let _e1591 = bk_1;
                                let _e1592 = v3_1;
                                param_273 = (_e1588 - _e1589);
                                let _e1595 = hpB;
                                param_274 = _e1595;
                                param_275 = (_e1591 * mix(0.5f, 1.8f, _e1592));
                                let _e1596 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_273), (&param_274), (&param_275));
                                sdB_1 = _e1596;
                                let _e1597 = p_11;
                                let _e1598 = (*T);
                                let _e1602 = seed_3;
                                param_276 = (((_e1597 / vec2((_e1598 * 0.9f))) + vec2((_e1602 * 1.3f))) + vec2(5f));
                                let _e1608 = frFbm_u0028_vf2_u003b((&param_276));
                                let _e1610 = (*T);
                                let _e1613 = rough;
                                let _e1616 = p_11;
                                let _e1617 = (*T);
                                let _e1621 = seed_3;
                                param_277 = (((_e1616 / vec2((_e1617 * 0.12f))) + vec2(_e1621)) + vec2(11f));
                                let _e1626 = frN_u0028_vf2_u003b((&param_277));
                                let _e1628 = (*T);
                                let _e1632 = sdB_1;
                                sdB_1 = (_e1632 + (((((_e1608 - 0.5f) * _e1610) * 0.22f) * (0.3f + _e1613)) + (((_e1626 - 0.5f) * _e1628) * 0.05f)));
                                let _e1634 = aa;
                                param_278 = -(_e1634);
                                let _e1636 = aa;
                                param_279 = _e1636;
                                let _e1637 = sdB_1;
                                param_280 = _e1637;
                                let _e1638 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_278), (&param_279), (&param_280));
                                blk_1 = (1f - _e1638);
                                let _e1640 = v4_1;
                                let _e1642 = p_11;
                                let _e1643 = (*T);
                                let _e1647 = seed_3;
                                param_281 = ((_e1642 / vec2((_e1643 * 0.3f))) + vec2((_e1647 * 2f)));
                                let _e1651 = frN_u0028_vf2_u003b((&param_281));
                                param_282 = mix(0.95f, 0.72f, _e1640);
                                param_283 = 0.94f;
                                param_284 = _e1651;
                                let _e1652 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_282), (&param_283), (&param_284));
                                let _e1653 = (*T);
                                param_285 = (-(_e1653) * 0.25f);
                                param_286 = 0f;
                                let _e1656 = sdB_1;
                                param_287 = _e1656;
                                let _e1657 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_285), (&param_286), (&param_287));
                                nib = (_e1652 * _e1657);
                                let _e1659 = nib;
                                let _e1661 = blk_1;
                                blk_1 = (_e1661 * (1f - _e1659));
                                let _e1663 = col_1;
                                let _e1664 = shadow;
                                let _e1668 = blk_1;
                                fc = mix((_e1663 * (1f - (_e1664 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1668));
                                let _e1671 = seed_3;
                                param_288 = _e1671;
                                param_289 = 6f;
                                let _e1672 = frHv_u0028_f1_u003b_f1_u003b((&param_288), (&param_289));
                                mir = (_e1672 > 0.5f);
                                let _e1674 = mir;
                                if _e1674 {
                                    let _e1676 = (*hp_1)[0u];
                                    let _e1679 = p_11[0u];
                                    local_12 = ((_e1676 * 0.94f) - _e1679);
                                } else {
                                    let _e1682 = p_11[0u];
                                    let _e1684 = (*hp_1)[0u];
                                    local_12 = (_e1682 + (_e1684 * 0.94f));
                                }
                                let _e1687 = local_12;
                                run = _e1687;
                                txt = 0f;
                                let _e1688 = tm;
                                if (_e1688 == 3i) {
                                    let _e1690 = bkB;
                                    h_6 = (_e1690 * 0.16f);
                                    let _e1692 = run;
                                    let _e1694 = p_11[1u];
                                    let _e1696 = (*hp_1)[1u];
                                    let _e1697 = bkB;
                                    param_290 = 0i;
                                    param_291 = vec2<f32>(_e1692, (_e1694 + (_e1696 + (_e1697 * 0.36f))));
                                    let _e1702 = h_6;
                                    param_292 = _e1702;
                                    let _e1703 = (*txtW);
                                    param_293 = _e1703;
                                    let _e1704 = (*zoom_2);
                                    param_294 = _e1704;
                                    let _e1705 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_290), (&param_291), (&param_292), (&param_293), (&param_294));
                                    t0_ = _e1705;
                                    let _e1706 = run;
                                    let _e1708 = p_11[1u];
                                    let _e1710 = (*hp_1)[1u];
                                    let _e1711 = bkB;
                                    param_295 = 2i;
                                    param_296 = vec2<f32>(_e1706, (_e1708 + (_e1710 + (_e1711 * 0.7f))));
                                    let _e1716 = h_6;
                                    param_297 = _e1716;
                                    let _e1717 = (*txtW);
                                    param_298 = _e1717;
                                    let _e1718 = (*zoom_2);
                                    param_299 = _e1718;
                                    let _e1719 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_295), (&param_296), (&param_297), (&param_298), (&param_299));
                                    t2_ = _e1719;
                                    let _e1720 = t0_;
                                    let _e1721 = t2_;
                                    txt = max(_e1720, _e1721);
                                } else {
                                    let _e1723 = tm;
                                    if (_e1723 == 1i) {
                                        let _e1725 = run;
                                        let _e1727 = p_11[1u];
                                        let _e1729 = (*hp_1)[1u];
                                        let _e1730 = bkB;
                                        let _e1735 = bkB;
                                        param_300 = 0i;
                                        param_301 = vec2<f32>(_e1725, (_e1727 + (_e1729 + (_e1730 * 0.62f))));
                                        param_302 = (_e1735 * 0.24f);
                                        let _e1737 = (*txtW);
                                        param_303 = _e1737;
                                        let _e1738 = (*zoom_2);
                                        param_304 = _e1738;
                                        let _e1739 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_300), (&param_301), (&param_302), (&param_303), (&param_304));
                                        txt = _e1739;
                                    } else {
                                        let _e1740 = tm;
                                        if (_e1740 == 2i) {
                                            let _e1742 = run;
                                            let _e1744 = p_11[1u];
                                            let _e1746 = (*hp_1)[1u];
                                            let _e1747 = bkB;
                                            let _e1752 = bkB;
                                            param_305 = 2i;
                                            param_306 = vec2<f32>(_e1742, (_e1744 + (_e1746 + (_e1747 * 0.62f))));
                                            param_307 = (_e1752 * 0.24f);
                                            let _e1754 = (*txtW);
                                            param_308 = _e1754;
                                            let _e1755 = (*zoom_2);
                                            param_309 = _e1755;
                                            let _e1756 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_305), (&param_306), (&param_307), (&param_308), (&param_309));
                                            txt = _e1756;
                                        }
                                    }
                                }
                                let _e1757 = fc;
                                let _e1758 = (*txtC);
                                let _e1759 = txt;
                                let _e1760 = blk_1;
                                let _e1763 = p_11[0u];
                                let _e1766 = (*hp_1)[0u];
                                fc = mix(_e1757, _e1758, vec3((((_e1759 * _e1760) * step(abs(_e1763), (_e1766 * 0.97f))) * 0.9f)));
                                let _e1773 = sdP_1;
                                let _e1777 = (*T);
                                innerA = (0.55f * exp((-(max(-(_e1773), 0f)) / max((_e1777 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1783 = (*st_1);
                                if (_e1783 == 8i) {
                                    let _e1785 = seed_3;
                                    param_310 = _e1785;
                                    param_311 = 1f;
                                    let _e1786 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                                    r0_ = _e1786;
                                    let _e1787 = seed_3;
                                    param_312 = _e1787;
                                    param_313 = 2f;
                                    let _e1788 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                                    r1_ = _e1788;
                                    let _e1789 = seed_3;
                                    param_314 = _e1789;
                                    param_315 = 3f;
                                    let _e1790 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                                    r2_ = _e1790;
                                    let _e1791 = seed_3;
                                    param_316 = _e1791;
                                    param_317 = 4f;
                                    let _e1792 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                                    r3_ = _e1792;
                                    let _e1793 = seed_3;
                                    param_318 = _e1793;
                                    param_319 = 5f;
                                    let _e1794 = frHv_u0028_f1_u003b_f1_u003b((&param_318), (&param_319));
                                    r4_1 = _e1794;
                                    let _e1795 = seed_3;
                                    param_320 = _e1795;
                                    param_321 = 6f;
                                    let _e1796 = frHv_u0028_f1_u003b_f1_u003b((&param_320), (&param_321));
                                    r5_ = _e1796;
                                    let _e1797 = r0_;
                                    if (_e1797 < 0.45f) {
                                        local_13 = 0i;
                                    } else {
                                        let _e1799 = r0_;
                                        local_13 = select(2i, 1i, (_e1799 < 0.8f));
                                    }
                                    let _e1802 = local_13;
                                    sideMode = _e1802;
                                    let _e1803 = r1_;
                                    ci = i32(floor((_e1803 * 4f)));
                                    let _e1807 = ci;
                                    if (_e1807 == 0i) {
                                        local_14 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1809 = ci;
                                        if (_e1809 == 1i) {
                                            local_15 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1811 = ci;
                                            local_15 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1811 == 2i)));
                                        }
                                        let _e1815 = local_15;
                                        local_14 = _e1815;
                                    }
                                    let _e1816 = local_14;
                                    gc_1 = _e1816;
                                    let _e1817 = ci;
                                    if (_e1817 == 0i) {
                                        local_16 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1819 = ci;
                                        if (_e1819 == 1i) {
                                            local_17 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1821 = ci;
                                            local_17 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1821 == 2i)));
                                        }
                                        let _e1825 = local_17;
                                        local_16 = _e1825;
                                    }
                                    let _e1826 = local_16;
                                    lc = _e1826;
                                    let _e1827 = (*T);
                                    let _e1828 = r2_;
                                    bk_2 = (_e1827 * mix(0.3f, 0.75f, _e1828));
                                    let _e1831 = r3_;
                                    let _e1834 = mh;
                                    let _e1838 = unnamed_2.B_P[86i];
                                    let _e1840 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1831)) * _e1834) + ((_e1838 * 0.3f) * _e1840));
                                    let _e1843 = p_11;
                                    param_322 = _e1843;
                                    let _e1844 = (*hp_1);
                                    param_323 = _e1844;
                                    let _e1845 = rP_2;
                                    param_324 = _e1845;
                                    let _e1846 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_322), (&param_323), (&param_324));
                                    let _e1847 = p_11;
                                    let _e1848 = (*T);
                                    let _e1852 = seed_3;
                                    param_325 = ((_e1847 / vec2((_e1848 * 0.5f))) + vec2(_e1852));
                                    let _e1855 = frFbm_u0028_vf2_u003b((&param_325));
                                    let _e1856 = (*T);
                                    let _e1859 = rough;
                                    sdP_2 = (_e1846 + (((_e1855 * _e1856) * 0.03f) * (0.3f + _e1859)));
                                    let _e1863 = aa;
                                    param_326 = -(_e1863);
                                    let _e1865 = aa;
                                    param_327 = _e1865;
                                    let _e1866 = sdP_2;
                                    param_328 = _e1866;
                                    let _e1867 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_326), (&param_327), (&param_328));
                                    cov = (1f - _e1867);
                                    let _e1869 = (*hp_1);
                                    let _e1870 = bk_2;
                                    let _e1873 = rP_2;
                                    let _e1874 = bk_2;
                                    let _e1876 = p_11;
                                    param_329 = _e1876;
                                    param_330 = (_e1869 + vec2(_e1870));
                                    param_331 = (_e1873 + _e1874);
                                    let _e1877 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_329), (&param_330), (&param_331));
                                    let _e1878 = p_11;
                                    let _e1879 = (*T);
                                    let _e1883 = seed_3;
                                    param_332 = ((_e1878 / vec2((_e1879 * 0.8f))) + vec2((_e1883 * 1.3f)));
                                    let _e1887 = frFbm_u0028_vf2_u003b((&param_332));
                                    let _e1889 = (*T);
                                    let _e1892 = rough;
                                    sdB_2 = (_e1877 + ((((_e1887 - 0.5f) * _e1889) * 0.18f) * (0.3f + _e1892)));
                                    let _e1896 = aa;
                                    param_333 = -(_e1896);
                                    let _e1898 = aa;
                                    param_334 = _e1898;
                                    let _e1899 = sdB_2;
                                    param_335 = _e1899;
                                    let _e1900 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_333), (&param_334), (&param_335));
                                    blk_2 = (1f - _e1900);
                                    let _e1902 = col_1;
                                    let _e1903 = shadow;
                                    let _e1907 = blk_2;
                                    fc = mix((_e1902 * (1f - (_e1903 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1907));
                                    let _e1911 = (*hp_1)[1u];
                                    let _e1912 = r4_1;
                                    per_1 = (_e1911 * mix(0.3f, 0.6f, _e1912));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_9 = 0i;
                                    loop {
                                        let _e1915 = i_9;
                                        if (_e1915 < 2i) {
                                            let _e1917 = sideMode;
                                            let _e1918 = (_e1917 == 1i);
                                            phi_2511_ = _e1918;
                                            if !(_e1918) {
                                                let _e1920 = sideMode;
                                                let _e1922 = i_9;
                                                phi_2511_ = ((_e1920 == 0i) && (_e1922 == 0i));
                                            }
                                            let _e1926 = phi_2511_;
                                            phi_2520_ = _e1926;
                                            if !(_e1926) {
                                                let _e1928 = sideMode;
                                                let _e1930 = i_9;
                                                phi_2520_ = ((_e1928 == 2i) && (_e1930 == 1i));
                                            }
                                            let _e1934 = phi_2520_;
                                            on = _e1934;
                                            let _e1935 = on;
                                            if !(_e1935) {
                                                continue;
                                            }
                                            let _e1937 = i_9;
                                            fi_2 = f32(_e1937);
                                            let _e1939 = i_9;
                                            if (_e1939 == 0i) {
                                                let _e1942 = p_11[0u];
                                                let _e1944 = (*hp_1)[0u];
                                                local_18 = -((_e1942 + _e1944));
                                            } else {
                                                let _e1948 = p_11[0u];
                                                let _e1950 = (*hp_1)[0u];
                                                local_18 = (_e1948 - _e1950);
                                            }
                                            let _e1952 = local_18;
                                            xo = _e1952;
                                            let _e1954 = p_11[1u];
                                            let _e1956 = (*hp_1)[1u];
                                            let _e1958 = per_1;
                                            let _e1960 = seed_3;
                                            let _e1961 = fi_2;
                                            param_336 = vec2<f32>(_e1960, (1f + (_e1961 * 5f)));
                                            let _e1965 = frN_u0028_vf2_u003b((&param_336));
                                            let _e1968 = fi_2;
                                            ph = fract(((((_e1954 + _e1956) / _e1958) + (0.3f * _e1965)) + (_e1968 * 0.37f)));
                                            param_337 = 0.08f;
                                            param_338 = 0.2f;
                                            let _e1972 = ph;
                                            param_339 = _e1972;
                                            let _e1973 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_337), (&param_338), (&param_339));
                                            param_340 = 0.55f;
                                            param_341 = 0.7f;
                                            let _e1974 = ph;
                                            param_342 = _e1974;
                                            let _e1975 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_340), (&param_341), (&param_342));
                                            pat = (_e1973 * (1f - _e1975));
                                            let _e1978 = p_11;
                                            let _e1979 = (*T);
                                            let _e1984 = seed_3;
                                            let _e1987 = fi_2;
                                            param_343 = (((_e1978 / vec2(max((_e1979 * 0.15f), 1f))) + vec2(_e1984)) + vec2((_e1987 * 3f)));
                                            let _e1991 = frN_u0028_vf2_u003b((&param_343));
                                            nn = (0.65f + (0.35f * _e1991));
                                            let _e1994 = xo;
                                            let _e1995 = bk_2;
                                            let _e2000 = bk_2;
                                            let _e2005 = pat;
                                            let _e2007 = nn;
                                            g_1 = ((exp((-(abs((_e1994 + (_e1995 * 0.15f)))) / ((_e2000 * 0.9f) + 1f))) * _e2005) * _e2007);
                                            let _e2009 = gOutT;
                                            let _e2010 = g_1;
                                            let _e2011 = aa;
                                            param_344 = -(_e2011);
                                            let _e2013 = aa;
                                            param_345 = _e2013;
                                            let _e2014 = xo;
                                            param_346 = _e2014;
                                            let _e2015 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_344), (&param_345), (&param_346));
                                            gOutT = max(_e2009, (_e2010 * _e2015));
                                            let _e2018 = gInT;
                                            let _e2019 = g_1;
                                            let _e2020 = aa;
                                            param_347 = -(_e2020);
                                            let _e2022 = aa;
                                            param_348 = _e2022;
                                            let _e2023 = xo;
                                            param_349 = _e2023;
                                            let _e2024 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_347), (&param_348), (&param_349));
                                            gInT = max(_e2018, ((_e2019 * (1f - _e2024)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e2029 = i_9;
                                            i_9 = (_e2029 + 1i);
                                        }
                                    }
                                    let _e2031 = fc;
                                    let _e2032 = gc_1;
                                    let _e2033 = gOutT;
                                    let _e2036 = blk_2;
                                    fc = mix(_e2031, _e2032, vec3((clamp((_e2033 * 0.95f), 0f, 1f) * _e2036)));
                                    let _e2040 = sdP_2;
                                    let _e2044 = (*T);
                                    a1_ = (0.4f * exp((-(max(-(_e2040), 0f)) / max((_e2044 * 0.04f), 1f))));
                                    A_1 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e2050 = A_1;
                                    param_350 = _e2050;
                                    let _e2051 = C_1;
                                    param_351 = _e2051;
                                    let _e2052 = a1_;
                                    param_352 = _e2052;
                                    param_353 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_350), (&param_351), (&param_352), (&param_353));
                                    let _e2053 = param_350;
                                    A_1 = _e2053;
                                    let _e2054 = param_351;
                                    C_1 = _e2054;
                                    let _e2055 = A_1;
                                    param_354 = _e2055;
                                    let _e2056 = C_1;
                                    param_355 = _e2056;
                                    let _e2057 = gInT;
                                    param_356 = _e2057;
                                    let _e2058 = gc_1;
                                    param_357 = _e2058;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_354), (&param_355), (&param_356), (&param_357));
                                    let _e2059 = param_354;
                                    A_1 = _e2059;
                                    let _e2060 = param_355;
                                    C_1 = _e2060;
                                    let _e2061 = r5_;
                                    if (_e2061 > 0.45f) {
                                        let _e2063 = r5_;
                                        cx = select(-1f, 1f, (_e2063 > 0.72f));
                                        let _e2066 = r5_;
                                        let _e2068 = r5_;
                                        cy = select(-1f, 1f, ((_e2066 > 0.58f) && (_e2068 < 0.86f)));
                                        let _e2072 = cx;
                                        let _e2073 = cy;
                                        let _e2075 = (*hp_1);
                                        cc_1 = (vec2<f32>(_e2072, _e2073) * _e2075);
                                        let _e2077 = p_11;
                                        let _e2078 = cc_1;
                                        let _e2081 = mh;
                                        dl_2 = max((length((_e2077 - _e2078)) / (_e2081 * 0.5f)), 0.000001f);
                                        let _e2085 = dl_2;
                                        lk = (0.6f * exp(-(pow(_e2085, 1.6f))));
                                        let _e2090 = A_1;
                                        param_358 = _e2090;
                                        let _e2091 = C_1;
                                        param_359 = _e2091;
                                        let _e2092 = lk;
                                        param_360 = _e2092;
                                        let _e2093 = lc;
                                        param_361 = _e2093;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_358), (&param_359), (&param_360), (&param_361));
                                        let _e2094 = param_358;
                                        A_1 = _e2094;
                                        let _e2095 = param_359;
                                        C_1 = _e2095;
                                    }
                                    let _e2096 = A_1;
                                    innerA = _e2096;
                                    let _e2097 = C_1;
                                    innerC = _e2097;
                                } else {
                                    let _e2098 = (*st_1);
                                    if (_e2098 == 9i) {
                                        let _e2101 = (*outSize_3)[1u];
                                        let _e2103 = (*outSize_3)[0u];
                                        pt = (_e2101 > _e2103);
                                        let _e2105 = pt;
                                        if _e2105 {
                                            let _e2106 = p_11;
                                            local_19 = _e2106.yx;
                                        } else {
                                            let _e2108 = p_11;
                                            local_19 = _e2108;
                                        }
                                        let _e2109 = local_19;
                                        pq = _e2109;
                                        let _e2110 = pt;
                                        if _e2110 {
                                            let _e2111 = (*hp_1);
                                            local_20 = _e2111.yx;
                                        } else {
                                            let _e2113 = (*hp_1);
                                            local_20 = _e2113;
                                        }
                                        let _e2114 = local_20;
                                        hq = _e2114;
                                        let _e2115 = pt;
                                        if _e2115 {
                                            let _e2116 = (*cv_1);
                                            local_21 = _e2116.yx;
                                        } else {
                                            let _e2118 = (*cv_1);
                                            local_21 = _e2118;
                                        }
                                        let _e2119 = local_21;
                                        Cq = (_e2119 * 0.5f);
                                        let _e2121 = seed_3;
                                        param_362 = _e2121;
                                        param_363 = 1f;
                                        let _e2122 = frHv_u0028_f1_u003b_f1_u003b((&param_362), (&param_363));
                                        s0_ = _e2122;
                                        let _e2123 = seed_3;
                                        param_364 = _e2123;
                                        param_365 = 2f;
                                        let _e2124 = frHv_u0028_f1_u003b_f1_u003b((&param_364), (&param_365));
                                        s1_ = _e2124;
                                        let _e2125 = seed_3;
                                        param_366 = _e2125;
                                        param_367 = 3f;
                                        let _e2126 = frHv_u0028_f1_u003b_f1_u003b((&param_366), (&param_367));
                                        s2_ = _e2126;
                                        let _e2127 = seed_3;
                                        param_368 = _e2127;
                                        param_369 = 4f;
                                        let _e2128 = frHv_u0028_f1_u003b_f1_u003b((&param_368), (&param_369));
                                        s3_ = _e2128;
                                        let _e2129 = seed_3;
                                        param_370 = _e2129;
                                        param_371 = 5f;
                                        let _e2130 = frHv_u0028_f1_u003b_f1_u003b((&param_370), (&param_371));
                                        s4_ = _e2130;
                                        let _e2131 = s0_;
                                        let _e2134 = mh;
                                        let _e2138 = unnamed_2.B_P[86i];
                                        let _e2140 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e2131)) * _e2134) + ((_e2138 * 0.3f) * _e2140));
                                        let _e2143 = p_11;
                                        param_372 = _e2143;
                                        let _e2144 = (*hp_1);
                                        param_373 = _e2144;
                                        let _e2145 = rP_3;
                                        param_374 = _e2145;
                                        let _e2146 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_372), (&param_373), (&param_374));
                                        sd = _e2146;
                                        let _e2147 = aa;
                                        param_375 = -(_e2147);
                                        let _e2149 = aa;
                                        param_376 = _e2149;
                                        let _e2150 = sd;
                                        param_377 = _e2150;
                                        let _e2151 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_375), (&param_376), (&param_377));
                                        cov = (1f - _e2151);
                                        let _e2154 = Cq[1u];
                                        let _e2156 = hq[1u];
                                        let _e2158 = (*T);
                                        band_1 = min((_e2154 - _e2156), (_e2158 * 1.9f));
                                        let _e2161 = col_1;
                                        fc = _e2161;
                                        let _e2162 = band_1;
                                        let _e2163 = s1_;
                                        pitch = (_e2162 * mix(1f, 1.28f, _e2163));
                                        let _e2167 = pq[0u];
                                        let _e2168 = pitch;
                                        k_4 = floor(((_e2167 / _e2168) + 0.5f));
                                        let _e2173 = pq[0u];
                                        let _e2174 = k_4;
                                        let _e2175 = pitch;
                                        lx = (_e2173 - (_e2174 * _e2175));
                                        let _e2179 = pq[1u];
                                        let _e2182 = hq[1u];
                                        let _e2183 = band_1;
                                        ly = (abs(_e2179) - (_e2182 + (_e2183 * 0.42f)));
                                        let _e2187 = pitch;
                                        let _e2188 = s2_;
                                        let _e2191 = band_1;
                                        let _e2192 = s2_;
                                        holeHp = vec2<f32>((_e2187 * mix(0.24f, 0.34f, _e2188)), (_e2191 * mix(0.17f, 0.22f, _e2192)));
                                        let _e2196 = lx;
                                        let _e2197 = ly;
                                        let _e2199 = band_1;
                                        let _e2200 = s3_;
                                        param_378 = vec2<f32>(_e2196, _e2197);
                                        let _e2203 = holeHp;
                                        param_379 = _e2203;
                                        param_380 = (_e2199 * mix(0.03f, 0.12f, _e2200));
                                        let _e2204 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_378), (&param_379), (&param_380));
                                        hole = _e2204;
                                        let _e2206 = hq[1u];
                                        let _e2208 = pq[1u];
                                        inBandZ = step(_e2206, abs(_e2208));
                                        let _e2211 = fc;
                                        let _e2212 = aa;
                                        param_381 = -(_e2212);
                                        let _e2214 = aa;
                                        param_382 = _e2214;
                                        let _e2215 = hole;
                                        param_383 = _e2215;
                                        let _e2216 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_381), (&param_382), (&param_383));
                                        let _e2218 = inBandZ;
                                        fc = mix(_e2211, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2216) * _e2218)));
                                        let _e2222 = s4_;
                                        mir_1 = (_e2222 > 0.5f);
                                        let _e2224 = seed_3;
                                        param_384 = _e2224;
                                        param_385 = 6f;
                                        let _e2225 = frHv_u0028_f1_u003b_f1_u003b((&param_384), (&param_385));
                                        sw_1 = (_e2225 > 0.5f);
                                        let _e2227 = band_1;
                                        h_7 = (_e2227 * 0.15f);
                                        let _e2230 = hq[1u];
                                        let _e2231 = band_1;
                                        yl = (_e2230 + (_e2231 * 0.8f));
                                        let _e2234 = mir_1;
                                        if _e2234 {
                                            let _e2236 = hq[0u];
                                            let _e2239 = pq[0u];
                                            local_22 = ((_e2236 * 0.9f) - _e2239);
                                        } else {
                                            let _e2242 = pq[0u];
                                            let _e2244 = hq[0u];
                                            local_22 = (_e2242 + (_e2244 * 0.9f));
                                        }
                                        let _e2247 = local_22;
                                        run_1 = _e2247;
                                        let _e2248 = sw_1;
                                        let _e2250 = run_1;
                                        let _e2252 = pq[1u];
                                        let _e2254 = yl;
                                        param_386 = select(0i, 1i, _e2248);
                                        param_387 = vec2<f32>(_e2250, (abs(_e2252) - _e2254));
                                        let _e2257 = h_7;
                                        param_388 = _e2257;
                                        let _e2258 = (*txtW);
                                        param_389 = _e2258;
                                        let _e2259 = (*zoom_2);
                                        param_390 = _e2259;
                                        let _e2260 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_386), (&param_387), (&param_388), (&param_389), (&param_390));
                                        top = _e2260;
                                        let _e2261 = sw_1;
                                        let _e2263 = run_1;
                                        let _e2265 = pq[1u];
                                        let _e2267 = yl;
                                        param_391 = select(1i, 0i, _e2261);
                                        param_392 = vec2<f32>(_e2263, (abs(_e2265) - _e2267));
                                        let _e2270 = h_7;
                                        param_393 = _e2270;
                                        let _e2271 = (*txtW);
                                        param_394 = _e2271;
                                        let _e2272 = (*zoom_2);
                                        param_395 = _e2272;
                                        let _e2273 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_391), (&param_392), (&param_393), (&param_394), (&param_395));
                                        bot = _e2273;
                                        let _e2275 = pq[1u];
                                        let _e2277 = top;
                                        let _e2278 = bot;
                                        txt_1 = select(_e2278, _e2277, (_e2275 > 0f));
                                        let _e2280 = fc;
                                        let _e2281 = (*txtC);
                                        let _e2282 = txt_1;
                                        let _e2283 = inBandZ;
                                        let _e2286 = pq[0u];
                                        let _e2289 = hq[0u];
                                        fc = mix(_e2280, _e2281, vec3((((_e2282 * _e2283) * step(abs(_e2286), (_e2289 * 0.96f))) * 0.92f)));
                                        let _e2296 = sd;
                                        let _e2300 = (*T);
                                        innerA = (0.35f * exp((-(max(-(_e2296), 0f)) / max((_e2300 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2306 = shadow;
                                        let _e2308 = fc;
                                        fc = (_e2308 * (1f - _e2306));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2310 = cov;
    aOut = (1f - _e2310);
    let _e2312 = cov;
    let _e2313 = innerA;
    aIn = (_e2312 * _e2313);
    let _e2315 = aOut;
    let _e2316 = aIn;
    a_12 = (_e2315 + _e2316);
    let _e2318 = a_12;
    if (_e2318 > 0.0001f) {
        let _e2320 = fc;
        let _e2321 = aOut;
        let _e2323 = innerC;
        let _e2324 = aIn;
        let _e2327 = a_12;
        local_23 = (((_e2320 * _e2321) + (_e2323 * _e2324)) / vec3(_e2327));
    } else {
        let _e2330 = fc;
        local_23 = _e2330;
    }
    let _e2331 = local_23;
    rgb_2 = _e2331;
    let _e2332 = rgb_2;
    let _e2333 = a_12;
    return vec4<f32>(_e2332.x, _e2332.y, _e2332.z, _e2333);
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

    let _e478 = (*dO_2);
    param_396 = _e478;
    let _e480 = (*g_2).cen;
    param_397 = _e480;
    let _e482 = (*g_2).hp;
    param_398 = _e482;
    let _e484 = (*g_2).T;
    param_399 = _e484;
    let _e486 = (*g_2).st;
    param_400 = _e486;
    let _e487 = (*outSize_4);
    param_401 = _e487;
    let _e489 = (*g_2).cv;
    param_402 = _e489;
    let _e490 = (*zoom_3);
    param_403 = _e490;
    let _e491 = (*txtW_1);
    param_404 = _e491;
    let _e492 = (*txtC_1);
    param_405 = _e492;
    let _e493 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404), (&param_405));
    return _e493;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_1: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_5: vec3<f32>;

    m_5 = vec3<f32>(1f, 1f, 1f);
    let _e466 = (*st_2);
    if (_e466 == 2i) {
        m_5 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e468 = (*st_2);
        if (_e468 == 3i) {
            m_5 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e470 = (*st_2);
            if (_e470 == 4i) {
                m_5 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e472 = (*st_2);
                if (_e472 == 5i) {
                    m_5 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e474 = (*st_2);
                    if (_e474 == 6i) {
                        m_5 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e476 = (*st_2);
                        if (_e476 == 7i) {
                            m_5 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e478 = (*st_2);
                            if (_e478 == 9i) {
                                let _e480 = (*pt_1);
                                m_5 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e480));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e483 = m_5;
    let _e484 = (*T_1);
    return (_e483 * _e484);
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
    var phi_568_: bool;
    var phi_638_: bool;

    let _e474 = (*enabled);
    phi_568_ = _e474;
    if _e474 {
        let _e477 = unnamed_2.B_P[80i];
        phi_568_ = (_e477 > 0.5f);
    }
    let _e480 = phi_568_;
    g_3.on = _e480;
    g_3.st = 0i;
    g_3.T = 0f;
    g_3.cen = vec2<f32>(0f, 0f);
    g_3.hp = vec2<f32>(0f, 0f);
    g_3.sc = 1f;
    let _e487 = (*outSize_5);
    g_3.cv = _e487;
    let _e490 = g_3.on;
    if !(_e490) {
        let _e492 = g_3;
        return _e492;
    }
    let _e495 = unnamed_2.B_P[82i];
    eq = (_e495 > 0.5f);
    let _e499 = unnamed_2.B_P[80i];
    g_3.st = i32((_e499 + 0.5f));
    let _e504 = (*outSize_5)[0u];
    let _e506 = (*outSize_5)[1u];
    let _e510 = unnamed_2.B_P[81i];
    g_3.T = (min(_e504, _e506) * (0.012f + (0.2f * _e510)));
    let _e516 = (*outSize_5)[1u];
    let _e518 = (*outSize_5)[0u];
    let _e521 = g_3.st;
    param_406 = _e521;
    let _e523 = g_3.T;
    param_407 = _e523;
    param_408 = (_e516 > _e518);
    let _e524 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_406), (&param_407), (&param_408));
    mg = _e524;
    let _e525 = eq;
    if _e525 {
        let _e526 = (*canvasSize);
        g_3.cv = _e526;
        let _e529 = (*canvasSize)[0u];
        let _e530 = (_e529 < 0.5f);
        phi_638_ = _e530;
        if !(_e530) {
            let _e533 = (*canvasSize)[1u];
            phi_638_ = (_e533 < 0.5f);
        }
        let _e536 = phi_638_;
        if _e536 {
            let _e538 = (*outSize_5)[0u];
            let _e540 = mg[0u];
            let _e544 = (*outSize_5)[1u];
            let _e546 = mg[1u];
            let _e549 = mg[2u];
            g_3.cv = floor((vec2<f32>((_e538 + (2f * _e540)), ((_e544 + _e546) + _e549)) + vec2(0.5f)));
        }
    }
    let _e557 = (*outSize_5)[0u];
    let _e559 = mg[0u];
    let _e563 = (*outSize_5)[0u];
    scx = ((_e557 - (2f * _e559)) / _e563);
    let _e566 = (*outSize_5)[1u];
    let _e568 = mg[1u];
    let _e571 = mg[2u];
    let _e574 = (*outSize_5)[1u];
    scy = (((_e566 - _e568) - _e571) / _e574);
    let _e576 = eq;
    if _e576 {
        local_24 = 1f;
    } else {
        let _e577 = scx;
        let _e578 = scy;
        local_24 = max(min(_e577, _e578), 0.05f);
    }
    let _e581 = local_24;
    g_3.sc = _e581;
    let _e584 = mg[2u];
    let _e586 = mg[1u];
    g_3.cen = vec2<f32>(0f, ((_e584 - _e586) * 0.5f));
    let _e591 = (*outSize_5);
    let _e594 = g_3.sc;
    g_3.hp = ((_e591 * 0.5f) * _e594);
    let _e597 = g_3;
    return _e597;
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
    var fuv_4: vec2<f32>;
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
    var fo_1: vec3<f32>;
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
    var o_2: vec2<f32>;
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
    var c_14: vec3<f32>;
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
    var withLut: bool;
    var riskX: f32;
    var lin_1: vec3<f32>;
    var param_452: vec3<f32>;
    var param_453: vec3<f32>;
    var param_454: vec2<f32>;
    var param_455: vec2<f32>;
    var param_456: vec2<f32>;
    var risk: f32;
    var param_457: vec3<f32>;
    var param_458: f32;
    var param_459: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm_1: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt_5: vec3<f32>;
    var param_460: vec3<f32>;
    var param_461: vec3<f32>;
    var param_462: vec3<f32>;
    var param_463: vec3<f32>;
    var param_464: vec3<bool>;
    var ss: vec3<f32>;
    var sc_4: vec3<f32>;
    var param_465: vec3<f32>;
    var param_466: vec3<f32>;
    var param_467: vec3<f32>;
    var param_468: vec3<f32>;
    var param_469: vec3<bool>;
    var w_4: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_470: vec3<f32>;
    var param_471: f32;
    var g0_: f32;
    var satM: f32;
    var k_5: f32;
    var dk_1: f32;
    var param_472: vec3<f32>;
    var param_473: vec3<f32>;
    var param_474: vec2<f32>;
    var param_475: f32;
    var param_476: vec2<f32>;
    var param_477: f32;
    var param_478: f32;
    var param_479: f32;
    var hsv: vec3<f32>;
    var param_480: vec3<f32>;
    var sw_2: f32;
    var d_3: vec3<f32>;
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
    var param_517: f32;
    var param_518: f32;
    var param_519: f32;
    var param_520: f32;
    var param_521: vec3<f32>;
    var q_7: vec3<f32>;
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
    var param_522: vec3<f32>;
    var param_523: vec3<f32>;
    var param_524: vec2<f32>;
    var param_525: vec2<f32>;
    var param_526: vec2<f32>;
    var param_527: vec3<f32>;
    var param_528: f32;
    var param_529: vec3<f32>;
    var param_530: vec3<f32>;
    var param_531: f32;
    var param_532: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_533: f32;
    var hc3_: vec3<f32>;
    var param_534: f32;
    var mc3_: vec3<f32>;
    var param_535: f32;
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
    var param_536: f32;
    var param_537: i32;
    var param_538: f32;
    var param_539: i32;
    var param_540: f32;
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
    var param_541: vec2<f32>;
    var param_542: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_543: f32;
    var param_544: f32;
    var param_545: f32;
    var param_546: f32;
    var ampL: f32;
    var param_547: f32;
    var param_548: f32;
    var param_549: f32;
    var param_550: f32;
    var cg_1: vec3<f32>;
    var lum_2: f32;
    var posFull_1: vec2<f32>;
    var gt_1: vec4<f32>;
    var param_551: vec2<f32>;
    var param_552: f32;
    var gmode: f32;
    var local_29: f32;
    var colAmt: f32;
    var amul: f32;
    var local_30: f32;
    var g3_1: vec3<f32>;
    var tw_3: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_6610_: bool;
    var phi_6778_: bool;
    var phi_6784_: bool;
    var phi_6790_: bool;
    var phi_6806_: bool;
    var phi_6816_: bool;
    var phi_6826_: bool;
    var phi_6836_: bool;
    var phi_7282_: bool;
    var phi_7512_: bool;
    var phi_8501_: bool;
    var phi_8509_: bool;

    let _e755 = gl_GlobalInvocationID_1;
    let _e758 = unnamed.TILE;
    gid = (_e755.xy + _e758.xy);
    let _e763 = unnamed_5.B_X.outW;
    let _e766 = unnamed_5.B_X.outH;
    outSize_6 = vec2<f32>(_e763, _e766);
    let _e770 = unnamed_5.B_X.canvasW;
    let _e773 = unnamed_5.B_X.canvasH;
    let _e777 = unnamed_5.B_X.frOn;
    let _e779 = outSize_6;
    param_409 = _e779;
    param_410 = vec2<f32>(_e770, _e773);
    param_411 = (_e777 > 0.5f);
    let _e780 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_409), (&param_410), (&param_411));
    fg = _e780;
    let _e782 = fg.cv;
    cvSize = _e782;
    let _e784 = gid[0u];
    let _e787 = cvSize[0u];
    let _e788 = (f32(_e784) >= _e787);
    phi_6610_ = _e788;
    if !(_e788) {
        let _e791 = gid[1u];
        let _e794 = cvSize[1u];
        phi_6610_ = (f32(_e791) >= _e794);
    }
    let _e797 = phi_6610_;
    if _e797 {
        return;
    }
    let _e798 = textureDimensions(T_src, 0i);
    let _e803 = textureDimensions(T_src, 0i);
    size_3 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e798).x)), f32(bitcast<u32>(vec2<i32>(_e803).y)));
    let _e810 = gid[0u];
    let _e814 = cvSize[0u];
    let _e818 = cvSize[1u];
    let _e821 = gid[1u];
    dO_3 = vec2<f32>(((f32(_e810) + 0.5f) - (0.5f * _e814)), (((0.5f * _e818) - f32(_e821)) - 0.5f));
    let _e827 = fg.on;
    if _e827 {
        let _e828 = dO_3;
        let _e830 = fg.cen;
        let _e833 = fg.sc;
        local_25 = ((_e828 - _e830) / vec2(_e833));
    } else {
        let _e836 = dO_3;
        local_25 = _e836;
    }
    let _e837 = local_25;
    dU = _e837;
    let _e839 = dU[0u];
    let _e841 = dU[1u];
    dP = vec2<f32>(_e839, -(_e841));
    let _e844 = dP;
    let _e847 = unnamed_5.B_X.offX;
    let _e850 = unnamed_5.B_X.offY;
    dd = (_e844 + vec2<f32>(_e847, _e850));
    let _e853 = size_3;
    let _e857 = unnamed_5.B_X.m0_;
    let _e859 = dd[0u];
    let _e863 = unnamed_5.B_X.m1_;
    let _e865 = dd[1u];
    let _e870 = unnamed_5.B_X.m2_;
    let _e872 = dd[0u];
    let _e876 = unnamed_5.B_X.m3_;
    let _e878 = dd[1u];
    sp_3 = ((_e853 * 0.5f) + vec2<f32>(((_e857 * _e859) + (_e863 * _e865)), ((_e870 * _e872) + (_e876 * _e878))));
    let _e883 = sp_3;
    let _e884 = size_3;
    uv_8 = (_e883 / _e884);
    let _e886 = dP;
    let _e887 = outSize_6;
    fuv_4 = ((_e886 / _e887) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e892 = fg.on;
    if _e892 {
        let _e895 = unnamed_5.B_X.ftw0_;
        let _e898 = unnamed_5.B_X.ftw1_;
        let _e901 = unnamed_5.B_X.ftw2_;
        let _e905 = unnamed_5.B_X.ftc0_;
        let _e908 = unnamed_5.B_X.ftc1_;
        let _e911 = unnamed_5.B_X.ftc2_;
        let _e913 = dO_3;
        param_412 = _e913;
        let _e914 = fg;
        param_413 = _e914;
        let _e915 = outSize_6;
        param_414 = _e915;
        param_415 = 1f;
        param_416 = vec4<f32>(_e895, _e898, _e901, 1f);
        param_417 = vec3<f32>(_e905, _e908, _e911);
        let _e916 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_412), (&param_413), (&param_414), (&param_415), (&param_416), (&param_417));
        frL = _e916;
        let _e919 = unnamed_5.B_X.frEdge;
        if (_e919 > 0.5f) {
            let _e921 = frL;
            param_418 = _e921;
            let _e922 = dO_3;
            param_419 = _e922;
            let _e924 = fg.cv;
            param_420 = _e924;
            param_421 = 1f;
            let _e925 = frEdgeLine_u0028_vf4_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_418), (&param_419), (&param_420), (&param_421));
            frL = _e925;
        }
    }
    let _e927 = fuv_4[0u];
    let _e928 = (_e927 >= 0f);
    phi_6778_ = _e928;
    if _e928 {
        let _e930 = fuv_4[0u];
        phi_6778_ = (_e930 <= 1f);
    }
    let _e933 = phi_6778_;
    phi_6784_ = _e933;
    if _e933 {
        let _e935 = fuv_4[1u];
        phi_6784_ = (_e935 >= 0f);
    }
    let _e938 = phi_6784_;
    phi_6790_ = _e938;
    if _e938 {
        let _e940 = fuv_4[1u];
        phi_6790_ = (_e940 <= 1f);
    }
    let _e943 = phi_6790_;
    inCrop = _e943;
    let _e944 = size_3;
    ep = (vec2(1.5f) / _e944);
    let _e947 = inCrop;
    let _e948 = !(_e947);
    phi_6806_ = _e948;
    if !(_e948) {
        let _e951 = uv_8[0u];
        let _e953 = ep[0u];
        phi_6806_ = (_e951 < -(_e953));
    }
    let _e957 = phi_6806_;
    phi_6816_ = _e957;
    if !(_e957) {
        let _e960 = uv_8[1u];
        let _e962 = ep[1u];
        phi_6816_ = (_e960 < -(_e962));
    }
    let _e966 = phi_6816_;
    phi_6826_ = _e966;
    if !(_e966) {
        let _e969 = uv_8[0u];
        let _e971 = ep[0u];
        phi_6826_ = (_e969 > (1f + _e971));
    }
    let _e975 = phi_6826_;
    phi_6836_ = _e975;
    if !(_e975) {
        let _e978 = uv_8[1u];
        let _e980 = ep[1u];
        phi_6836_ = (_e978 > (1f + _e980));
    }
    let _e984 = phi_6836_;
    if _e984 {
        let _e986 = fg.on;
        if !(_e986) {
            bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
            let _e988 = gid;
            let _e991 = unnamed.TILE;
            let _e995 = bgc;
            textureStore(T_outSDR, (bitcast<vec2<i32>>(_e988) - bitcast<vec2<i32>>(_e991.xy)), _e995);
            return;
        }
        let _e996 = frL;
        fo_1 = clamp(_e996.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e999 = gid;
        let _e1002 = unnamed.TILE;
        let _e1006 = fo_1;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e999) - bitcast<vec2<i32>>(_e1002.xy)), vec4<f32>(_e1006.x, _e1006.y, _e1006.z, 1f));
        return;
    }
    let _e1012 = size_3[0u];
    let _e1014 = size_3[1u];
    maxdim = max(_e1012, _e1014);
    let _e1016 = uv_8;
    let _e1017 = textureSampleLevel(T_src, sLin, _e1016, 0f);
    param_424 = _e1017;
    let _e1018 = srcFix_u0028_vf4_u003b((&param_424));
    wide0_ = _e1018.xyz;
    let _e1020 = wide0_;
    base_1 = clamp(_e1020, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e1024 = unnamed_5.B_X.r4_;
    if (_e1024 > 0.5f) {
        let _e1026 = wide0_;
        let _e1027 = base_1;
        let _e1031 = wide0_[0u];
        let _e1033 = wide0_[1u];
        let _e1035 = wide0_[2u];
        wide = (clamp((_e1026 - _e1027), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e1031, min(_e1033, _e1035)))));
    }
    pmV = 0f;
    let _e1043 = unnamed_2.B_P[38i];
    if (_e1043 > 0f) {
        let _e1045 = fuv_4;
        dv_1 = (_e1045 - vec2(0.5f));
        let _e1050 = unnamed_2.B_P[38i];
        ak = (_e1050 * 0.012f);
        let _e1052 = base_1;
        ab_1 = _e1052;
        let _e1055 = unnamed_5.B_X.offX;
        let _e1058 = unnamed_5.B_X.offY;
        o_2 = vec2<f32>(_e1055, _e1058);
        let _e1060 = fuv_4;
        let _e1061 = dv_1;
        let _e1062 = ak;
        let _e1067 = outSize_6;
        let _e1069 = o_2;
        da = ((((_e1060 + (_e1061 * _e1062)) - vec2(0.5f)) * _e1067) + _e1069);
        let _e1071 = fuv_4;
        let _e1072 = dv_1;
        let _e1073 = ak;
        let _e1078 = outSize_6;
        let _e1080 = o_2;
        db = ((((_e1071 - (_e1072 * _e1073)) - vec2(0.5f)) * _e1078) + _e1080);
        let _e1082 = size_3;
        let _e1086 = unnamed_5.B_X.m0_;
        let _e1088 = da[0u];
        let _e1092 = unnamed_5.B_X.m1_;
        let _e1094 = da[1u];
        let _e1099 = unnamed_5.B_X.m2_;
        let _e1101 = da[0u];
        let _e1105 = unnamed_5.B_X.m3_;
        let _e1107 = da[1u];
        let _e1112 = size_3;
        ua = (((_e1082 * 0.5f) + vec2<f32>(((_e1086 * _e1088) + (_e1092 * _e1094)), ((_e1099 * _e1101) + (_e1105 * _e1107)))) / _e1112);
        let _e1114 = size_3;
        let _e1118 = unnamed_5.B_X.m0_;
        let _e1120 = db[0u];
        let _e1124 = unnamed_5.B_X.m1_;
        let _e1126 = db[1u];
        let _e1131 = unnamed_5.B_X.m2_;
        let _e1133 = db[0u];
        let _e1137 = unnamed_5.B_X.m3_;
        let _e1139 = db[1u];
        let _e1144 = size_3;
        ub = (((_e1114 * 0.5f) + vec2<f32>(((_e1118 * _e1120) + (_e1124 * _e1126)), ((_e1131 * _e1133) + (_e1137 * _e1139)))) / _e1144);
        let _e1146 = ua;
        let _e1147 = textureSampleLevel(T_src, sLin, _e1146, 0f);
        param_425 = _e1147;
        let _e1148 = srcFix_u0028_vf4_u003b((&param_425));
        ab_1[0u] = clamp(_e1148.x, 0f, 1f);
        let _e1152 = ub;
        let _e1153 = textureSampleLevel(T_src, sLin, _e1152, 0f);
        param_426 = _e1153;
        let _e1154 = srcFix_u0028_vf4_u003b((&param_426));
        ab_1[2u] = clamp(_e1154.z, 0f, 1f);
        let _e1158 = base_1;
        let _e1159 = ab_1;
        let _e1162 = unnamed_2.B_P[39i];
        base_1 = mix(_e1158, _e1159, vec3(_e1162));
    }
    let _e1167 = unnamed_5.B_X.m0_;
    let _e1170 = unnamed_5.B_X.m1_;
    let _e1173 = unnamed_5.B_X.m2_;
    let _e1176 = unnamed_5.B_X.m3_;
    let _e1178 = base_1;
    param_427 = _e1178;
    let _e1179 = uv_8;
    param_428 = _e1179;
    let _e1180 = fuv_4;
    param_429 = _e1180;
    let _e1181 = outSize_6;
    param_430 = _e1181;
    let _e1182 = size_3;
    param_431 = _e1182;
    param_432 = vec4<f32>(_e1167, _e1170, _e1173, _e1176);
    let _e1183 = applyDreamAberr_u0028_vf3_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf2_u003b_vf4_u003b((&param_427), (&param_428), (&param_429), (&param_430), (&param_431), (&param_432));
    base_1 = _e1183;
    let _e1184 = base_1;
    org = _e1184;
    let _e1185 = base_1;
    c_14 = _e1185;
    let _e1188 = unnamed_2.B_P[6i];
    if (_e1188 > 0f) {
        let _e1191 = outSize_6[0u];
        let _e1193 = outSize_6[1u];
        let _e1197 = unnamed_5.B_X.grainScale;
        let _e1203 = unnamed_5.B_X.grainScale;
        let _e1204 = size_3;
        t_3 = (vec2(max(1f, ((max(_e1191, _e1193) * _e1197) / 1600f))) / (_e1204 * _e1203));
        let _e1208 = uv_8;
        let _e1210 = t_3[0u];
        let _e1213 = textureSampleLevel(T_src, sLin, (_e1208 + vec2<f32>(_e1210, 0f)), 0f);
        param_433 = _e1213;
        let _e1214 = srcFix_u0028_vf4_u003b((&param_433));
        let _e1217 = uv_8;
        let _e1219 = t_3[0u];
        let _e1222 = textureSampleLevel(T_src, sLin, (_e1217 - vec2<f32>(_e1219, 0f)), 0f);
        param_434 = _e1222;
        let _e1223 = srcFix_u0028_vf4_u003b((&param_434));
        let _e1227 = uv_8;
        let _e1229 = t_3[1u];
        let _e1232 = textureSampleLevel(T_src, sLin, (_e1227 + vec2<f32>(0f, _e1229)), 0f);
        param_435 = _e1232;
        let _e1233 = srcFix_u0028_vf4_u003b((&param_435));
        let _e1237 = uv_8;
        let _e1239 = t_3[1u];
        let _e1242 = textureSampleLevel(T_src, sLin, (_e1237 - vec2<f32>(0f, _e1239)), 0f);
        param_436 = _e1242;
        let _e1243 = srcFix_u0028_vf4_u003b((&param_436));
        bl_1 = ((((clamp(_e1214.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e1223.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1233.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e1243.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e1248 = c_14;
        let _e1249 = bl_1;
        let _e1253 = unnamed_2.B_P[6i];
        let _e1256 = c_14;
        c_14 = (_e1256 + (((_e1248 - _e1249) * _e1253) * 2f));
    }
    let _e1260 = unnamed_2.B_P[7i];
    if (abs(_e1260) > 0.001f) {
        let _e1263 = maxdim;
        lod_7 = clamp(log2((_e1263 / 120f)), 2f, 9f);
        let _e1267 = uv_8;
        let _e1268 = lod_7;
        let _e1271 = unnamed_5.B_X.blurScale;
        let _e1274 = textureSampleLevel(T_blurT, sLin, _e1267, max((_e1268 - _e1271), 0f));
        bl_2 = clamp(_e1274.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1277 = c_14;
        lb = dot(_e1277, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1279 = bl_2;
        lbl = dot(_e1279, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1281 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e1281, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e1289 = lb;
        let _e1290 = lbl;
        let _e1294 = unnamed_2.B_P[7i];
        let _e1297 = mm;
        let _e1299 = c_14;
        c_14 = (_e1299 + vec3(((((_e1289 - _e1290) * _e1294) * 1.6f) * _e1297)));
    }
    let _e1304 = unnamed_5.B_X.r0_;
    if (_e1304 > 0.5f) {
        let _e1306 = c_14;
        param_437 = _e1306;
        let _e1307 = uv_8;
        param_438 = _e1307;
        let _e1308 = fuv_4;
        param_439 = _e1308;
        let _e1309 = applyDream_u0028_vf3_u003b_vf2_u003b_vf2_u003b((&param_437), (&param_438), (&param_439));
        c_14 = _e1309;
    }
    let _e1312 = unnamed_2.B_P[20i];
    let _e1313 = (_e1312 > 0f);
    phi_7282_ = _e1313;
    if !(_e1313) {
        let _e1317 = unnamed_2.B_P[26i];
        phi_7282_ = (_e1317 > 0f);
    }
    let _e1320 = phi_7282_;
    if _e1320 {
        let _e1321 = maxdim;
        texLong = _e1321;
        let _e1324 = unnamed_2.B_P[20i];
        if (_e1324 > 0f) {
            let _e1326 = c_14;
            c0_ = _e1326;
            let _e1327 = texLong;
            let _e1330 = unnamed_2.B_P[21i];
            let _e1336 = uv_8;
            param_440 = _e1336;
            param_441 = clamp(log2((_e1327 * (0.012f + (0.05f * _e1330)))), 2f, 9f);
            let _e1337 = size_3;
            param_442 = _e1337;
            let _e1340 = unnamed_5.B_X.blurScale;
            param_443 = _e1340;
            let _e1341 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_440), (&param_441), (&param_442), (&param_443));
            bl_3 = _e1341;
            let _e1342 = bl_3;
            let _e1343 = bl_3;
            gc_2 = (_e1342 * smoothstep(0.2f, 0.85f, dot(_e1343, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1347 = c_14;
            let _e1350 = gc_2;
            let _e1353 = unnamed_2.B_P[20i];
            c_14 = (vec3(1f) - ((vec3(1f) - _e1347) * (vec3(1f) - clamp(((_e1350 * _e1353) * 0.95f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
            let _e1362 = c_14;
            let _e1363 = bl_3;
            let _e1366 = unnamed_2.B_P[20i];
            c_14 = mix(_e1362, _e1363, vec3((_e1366 * 0.18f)));
            let _e1370 = c0_;
            let _e1371 = c_14;
            let _e1374 = unnamed_2.B_P[22i];
            c_14 = mix(_e1370, _e1371, vec3(_e1374));
        }
        let _e1379 = unnamed_2.B_P[26i];
        if (_e1379 > 0f) {
            let _e1381 = texLong;
            let _e1384 = unnamed_2.B_P[27i];
            let _e1390 = uv_8;
            param_444 = _e1390;
            param_445 = clamp(log2((_e1381 * (0.012f + (0.036f * _e1384)))), 2f, 9f);
            let _e1391 = size_3;
            param_446 = _e1391;
            let _e1394 = unnamed_5.B_X.blurScale;
            param_447 = _e1394;
            let _e1395 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_444), (&param_445), (&param_446), (&param_447));
            hb_1 = _e1395;
            let _e1396 = hb_1;
            let _e1402 = unnamed_2.B_P[26i];
            let _e1406 = unnamed_2.B_P[28i];
            let _e1409 = c_14;
            c_14 = (_e1409 + ((((vec3<f32>(1f, 0.3f, 0.08f) * smoothstep(0.55f, 0.95f, dot(_e1396, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))) * _e1402) * _e1406) * 0.6f));
        }
    }
    let _e1413 = unnamed_2.B_P[23i];
    if (_e1413 > 0f) {
        let _e1415 = c_14;
        d0_ = _e1415;
        let _e1416 = maxdim;
        let _e1419 = unnamed_2.B_P[24i];
        let _e1425 = uv_8;
        param_448 = _e1425;
        param_449 = clamp(log2((_e1416 * (0.01f + (0.075f * _e1419)))), 2f, 9f);
        let _e1426 = size_3;
        param_450 = _e1426;
        let _e1429 = unnamed_5.B_X.blurScale;
        param_451 = _e1429;
        let _e1430 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_448), (&param_449), (&param_450), (&param_451));
        bd = _e1430;
        let _e1431 = bd;
        lbd = dot(_e1431, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1433 = lbd;
        let _e1435 = bd;
        let _e1438 = unnamed_2.B_P[23i];
        let _e1445 = unnamed_2.B_P[23i];
        bs = (mix(vec3(_e1433), _e1435, vec3((1f + (0.3f * _e1438)))) * (1f + (0.45f * _e1445)));
        let _e1449 = c_14;
        let _e1452 = bs;
        let _e1455 = unnamed_2.B_P[23i];
        scr = (vec3(1f) - ((vec3(1f) - _e1449) * (vec3(1f) - clamp((_e1452 * (0.85f * _e1455)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)))));
        let _e1464 = c_14;
        let _e1465 = bd;
        let _e1468 = unnamed_2.B_P[23i];
        soft = mix(_e1464, _e1465, vec3((0.62f * _e1468)));
        let _e1472 = scr;
        let _e1473 = soft;
        c_14 = mix(_e1472, _e1473, vec3(0.45f));
        let _e1476 = c_14;
        let _e1477 = c_14;
        let _e1482 = unnamed_2.B_P[23i];
        c_14 = mix(_e1476, vec3(dot(_e1477, vec3<f32>(0.2126f, 0.7152f, 0.0722f))), vec3((0.1f * _e1482)));
        let _e1486 = d0_;
        let _e1487 = c_14;
        let _e1490 = unnamed_2.B_P[25i];
        c_14 = mix(_e1486, _e1487, vec3(_e1490));
    }
    lunaH = 0f;
    let _e1495 = unnamed_5.B_X.mnR;
    if (_e1495 > 0f) {
        let _e1497 = sp_3;
        let _e1500 = unnamed_5.B_X.mnX;
        let _e1503 = unnamed_5.B_X.mnY;
        let _e1505 = size_3;
        let _e1511 = unnamed_5.B_X.mnR;
        let _e1512 = maxdim;
        d_2 = (length((_e1497 - (vec2<f32>(_e1500, _e1503) * _e1505))) / (_e1511 * _e1512));
        let _e1515 = wide0_;
        y0_ = dot(clamp(_e1515, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1518 = d_2;
        let _e1521 = unnamed_5.B_X.mnHalo;
        let _e1524 = (_e1518 < (1.35f + (1.6f * _e1521)));
        phi_7512_ = _e1524;
        if _e1524 {
            let _e1525 = y0_;
            let _e1528 = unnamed_5.B_X.mnRing;
            phi_7512_ = (_e1525 > _e1528);
        }
        let _e1531 = phi_7512_;
        if _e1531 {
            let _e1534 = unnamed_5.B_X.mnLow;
            let _e1537 = unnamed_5.B_X.mnRing;
            gap = max((_e1534 - _e1537), 0.001f);
            let _e1542 = unnamed_5.B_X.mnT;
            let _e1545 = unnamed_5.B_X.mnLow;
            let _e1548 = unnamed_5.B_X.mnMid;
            let _e1552 = unnamed_5.B_X.mnK;
            let _e1557 = unnamed_5.B_X.mnRing;
            let _e1558 = gap;
            low = max((_e1542 * pow((_e1545 / _e1548), _e1552)), (_e1557 + (0.08f * _e1558)));
            let _e1562 = y0_;
            let _e1565 = unnamed_5.B_X.mnLow;
            if (_e1562 > _e1565) {
                let _e1569 = unnamed_5.B_X.mnT;
                let _e1570 = y0_;
                let _e1573 = unnamed_5.B_X.mnMid;
                let _e1577 = unnamed_5.B_X.mnK;
                let _e1580 = low;
                local_27 = max((_e1569 * pow((_e1570 / _e1573), _e1577)), _e1580);
            } else {
                let _e1584 = unnamed_5.B_X.mnRing;
                let _e1585 = y0_;
                let _e1588 = unnamed_5.B_X.mnRing;
                let _e1590 = low;
                let _e1593 = unnamed_5.B_X.mnRing;
                let _e1596 = gap;
                local_27 = (_e1584 + (((_e1585 - _e1588) * (_e1590 - _e1593)) / _e1596));
            }
            let _e1599 = local_27;
            y1_ = _e1599;
            let _e1602 = unnamed_5.B_X.mnHalo;
            let _e1605 = d_2;
            let _e1610 = unnamed_2.B_P[50i];
            let _e1617 = unnamed_2.B_P[23i];
            let _e1620 = unnamed_2.B_P[25i];
            w_3 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e1602)), _e1605)) * (1f - clamp((_e1610 * 8f), 0f, 1f))) * (1f - clamp((_e1617 * _e1620), 0f, 1f)));
            let _e1625 = y1_;
            let _e1626 = y0_;
            let _e1629 = w_3;
            let _e1632 = c_14;
            c_14 = (_e1632 * (1f + (((_e1625 / _e1626) - 1f) * _e1629)));
            let _e1634 = wide0_;
            b0_ = clamp(_e1634, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1638 = unnamed_5.B_X.mnRing;
            let _e1641 = unnamed_5.B_X.mnSkyR;
            let _e1644 = unnamed_5.B_X.mnSkyR;
            let _e1649 = unnamed_5.B_X.mnSkyB;
            let _e1655 = unnamed_5.B_X.mnSkyB;
            S = (vec3<f32>(_e1641, (((1f - (0.2126f * _e1644)) - (0.0722f * _e1649)) / 0.7152f), _e1655) * _e1638);
            let _e1658 = y0_;
            let _e1661 = unnamed_5.B_X.mnRing;
            let _e1663 = gap;
            t_4 = ((_e1658 - _e1661) / _e1663);
            let _e1667 = unnamed_5.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1667 > 0f));
            let _e1670 = S;
            let _e1671 = b0_;
            let _e1672 = S;
            let _e1674 = y1_;
            let _e1677 = unnamed_5.B_X.mnRing;
            let _e1679 = y0_;
            let _e1682 = unnamed_5.B_X.mnRing;
            let _e1687 = b0_;
            let _e1688 = y1_;
            let _e1689 = y0_;
            let _e1693 = w_3;
            let _e1694 = t_4;
            let _e1697 = y0_;
            let _e1700 = unnamed_5.B_X.mnLow;
            let _e1704 = unnamed_5.B_X.mnMid;
            let _e1707 = unnamed_5.B_X.mnLow;
            let _e1709 = gap;
            let _e1716 = edge;
            let _e1718 = edge;
            let _e1719 = d_2;
            let _e1723 = c_14;
            c_14 = (_e1723 + (((_e1670 + ((_e1671 - _e1672) * ((_e1674 - _e1677) / (_e1679 - _e1682)))) - (_e1687 * (_e1688 / _e1689))) * (((_e1693 * smoothstep(0f, 0.3f, _e1694)) * (1f - smoothstep(0f, 1f, ((_e1697 - _e1700) / max((_e1704 - _e1707), (0.35f * _e1709)))))) * smoothstep((_e1716 - 0.11f), _e1718, _e1719))));
            let _e1725 = w_3;
            let _e1728 = unnamed_5.B_X.mnDim;
            let _e1730 = t_4;
            lunaH = ((_e1725 * _e1728) * min(_e1730, 1f));
        }
    }
    let _e1735 = unnamed_5.B_X.lutAmt;
    withLut = (_e1735 > 0f);
    let _e1739 = unnamed_2.B_P[17i];
    let _e1742 = unnamed_2.B_P[19i];
    let _e1746 = unnamed_2.B_P[29i];
    let _e1750 = unnamed_2.B_P[34i];
    let _e1755 = unnamed_2.B_P[26i];
    let _e1759 = unnamed_2.B_P[28i];
    let _e1764 = unnamed_2.B_P[20i];
    let _e1768 = unnamed_2.B_P[22i];
    let _e1773 = unnamed_2.B_P[23i];
    let _e1777 = unnamed_2.B_P[25i];
    riskX = (((((_e1739 * _e1742) + ((0.5f * _e1746) * _e1750)) + ((0.4f * _e1755) * _e1759)) + ((0.3f * _e1764) * _e1768)) + ((0.25f * _e1773) * _e1777));
    let _e1780 = c_14;
    param_452 = _e1780;
    let _e1781 = toLin22_u0028_vf3_u003b((&param_452));
    lin_1 = _e1781;
    let _e1784 = unnamed_2.B_P[0i];
    let _e1786 = lin_1;
    lin_1 = (_e1786 * exp2(_e1784));
    let _e1790 = unnamed_2.B_P[8i];
    let _e1794 = lin_1[0u];
    lin_1[0u] = (_e1794 * (1f + (_e1790 * 0.3f)));
    let _e1799 = unnamed_2.B_P[8i];
    let _e1803 = lin_1[2u];
    lin_1[2u] = (_e1803 * (1f - (_e1799 * 0.3f)));
    let _e1808 = unnamed_2.B_P[9i];
    let _e1812 = lin_1[1u];
    lin_1[1u] = (_e1812 * (1f - (_e1808 * 0.15f)));
    let _e1817 = unnamed_2.B_P[9i];
    let _e1821 = lin_1[0u];
    lin_1[0u] = (_e1821 * (1f + (_e1817 * 0.05f)));
    let _e1826 = unnamed_2.B_P[9i];
    let _e1830 = lin_1[2u];
    lin_1[2u] = (_e1830 * (1f + (_e1826 * 0.05f)));
    let _e1833 = withLut;
    if !(_e1833) {
        let _e1837 = unnamed_2.B_P[17i];
        if (_e1837 > 0f) {
            let _e1839 = lin_1;
            param_453 = _e1839;
            let _e1840 = fuv_4;
            param_454 = _e1840;
            let _e1841 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_453), (&param_454));
            lin_1 = _e1841;
        }
        let _e1844 = unnamed_2.B_P[29i];
        if (_e1844 > 0f) {
            let _e1846 = fuv_4;
            param_455 = _e1846;
            let _e1847 = outSize_6;
            param_456 = _e1847;
            let _e1848 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_455), (&param_456));
            let _e1851 = unnamed_2.B_P[34i];
            let _e1853 = lin_1;
            lin_1 = (_e1853 + (_e1848 * _e1851));
        }
    }
    let _e1857 = unnamed_2.B_P[0i];
    let _e1860 = withLut;
    let _e1861 = riskX;
    risk = clamp(((0.35f * max(_e1857, 0f)) + select(_e1861, 0f, _e1860)), 0f, 1f);
    let _e1865 = risk;
    if (_e1865 > 0f) {
        let _e1867 = risk;
        let _e1870 = lin_1;
        param_457 = _e1870;
        param_458 = (1f - (0.45f * _e1867));
        let _e1871 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_457), (&param_458));
        lin_1 = _e1871;
    }
    let _e1872 = lin_1;
    param_459 = _e1872;
    let _e1873 = toSrgb22_u0028_vf3_u003b((&param_459));
    c_14 = _e1873;
    let _e1876 = unnamed_2.B_P[4i];
    wp = (1f - (_e1876 * 0.2f));
    let _e1881 = unnamed_2.B_P[5i];
    bp = (-(_e1881) * 0.1f);
    let _e1884 = c_14;
    let _e1885 = bp;
    let _e1888 = wp;
    let _e1889 = bp;
    c_14 = ((_e1884 - vec3(_e1885)) / vec3((_e1888 - _e1889)));
    let _e1893 = c_14;
    l_4 = dot(_e1893, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1895 = l_4;
    sm_1 = pow(clamp((1f - _e1895), 0f, 1f), 2f);
    let _e1899 = l_4;
    hm = pow(clamp(_e1899, 0f, 1f), 2f);
    let _e1904 = unnamed_2.B_P[3i];
    let _e1906 = sm_1;
    let _e1908 = c_14;
    c_14 = (_e1908 + vec3(((_e1904 * 0.3f) * _e1906)));
    let _e1913 = unnamed_2.B_P[2i];
    let _e1915 = hm;
    let _e1917 = c_14;
    c_14 = (_e1917 + vec3(((_e1913 * 0.3f) * _e1915)));
    let _e1920 = c_14;
    c_14 = max(_e1920, vec3<f32>(0f, 0f, 0f));
    let _e1924 = unnamed_5.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1924, 0.25f, 0.7f), 0.6f);
    let _e1927 = c_14;
    cc_2 = clamp(_e1927, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1929 = cc_2;
    let _e1931 = pv;
    let _e1934 = cc_2;
    let _e1935 = pv;
    let _e1939 = pv;
    let _e1945 = pv;
    let _e1947 = cc_2;
    param_460 = _e1947;
    param_461 = vec3(_e1945);
    let _e1948 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_460), (&param_461));
    param_462 = vec3<f32>(0f, 0f, 0f);
    param_463 = vec3<f32>(1f, 1f, 1f);
    param_464 = _e1948;
    let _e1949 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_462), (&param_463), (&param_464));
    tt_5 = mix(((_e1929 * 0.5f) / vec3(_e1931)), (vec3(0.5f) + (((_e1934 - vec3(_e1935)) * 0.5f) / vec3((1f - _e1939)))), _e1949);
    let _e1951 = tt_5;
    let _e1952 = tt_5;
    let _e1954 = tt_5;
    ss = ((_e1951 * _e1952) * (vec3(3f) - (_e1954 * 2f)));
    let _e1959 = ss;
    let _e1961 = pv;
    let _e1963 = pv;
    let _e1964 = ss;
    let _e1968 = pv;
    let _e1973 = ss;
    param_465 = _e1973;
    param_466 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1974 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_465), (&param_466));
    param_467 = vec3<f32>(0f, 0f, 0f);
    param_468 = vec3<f32>(1f, 1f, 1f);
    param_469 = _e1974;
    let _e1975 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_467), (&param_468), (&param_469));
    sc_4 = mix(((_e1959 * 2f) * _e1961), (vec3(_e1963) + (((_e1964 - vec3(0.5f)) * 2f) * (1f - _e1968))), _e1975);
    let _e1977 = c_14;
    let _e1978 = sc_4;
    let _e1981 = unnamed_2.B_P[1i];
    c_14 = mix(_e1977, _e1978, vec3(clamp(_e1981, 0f, 1f)));
    let _e1987 = unnamed_2.B_P[1i];
    if (_e1987 < 0f) {
        let _e1989 = c_14;
        let _e1990 = pv;
        let _e1994 = pv;
        let _e1995 = pv;
        w_4 = (vec3(1f) - clamp((abs((_e1989 - vec3(_e1990))) / vec3(max(_e1994, (1f - _e1995)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e2003 = c_14;
        let _e2004 = pv;
        let _e2008 = unnamed_2.B_P[1i];
        let _e2011 = w_4;
        c_14 = mix(_e2003, vec3(_e2004), (_e2011 * (-(_e2008) * 0.5f)));
    }
    let _e2016 = unnamed_2.B_P[15i];
    if (_e2016 > 0f) {
        let _e2020 = unnamed_2.B_P[15i];
        kn = (1f - (0.5f * pow(_e2020, 0.7f)));
        let _e2024 = c_14;
        let _e2025 = kn;
        over = max((_e2024 - vec3(_e2025)), vec3<f32>(0f, 0f, 0f));
        let _e2029 = c_14;
        let _e2030 = over;
        let _e2032 = kn;
        let _e2034 = over;
        let _e2035 = kn;
        c_14 = ((_e2029 - _e2030) + (tanh((_e2034 / vec3((1f - _e2035)))) * (1f - _e2032)));
    }
    let _e2042 = withLut;
    if !(_e2042) {
        let _e2046 = unnamed_2.B_P[14i];
        if (_e2046 > 0f) {
            let _e2048 = c_14;
            param_470 = _e2048;
            let _e2051 = unnamed_5.B_X.imgBlack;
            param_471 = _e2051;
            let _e2052 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_470), (&param_471));
            c_14 = _e2052;
        }
    }
    let _e2053 = c_14;
    g0_ = dot(_e2053, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e2056 = c_14[0u];
    let _e2058 = c_14[1u];
    let _e2060 = c_14[2u];
    let _e2064 = c_14[0u];
    let _e2066 = c_14[1u];
    let _e2068 = c_14[2u];
    satM = (max(_e2056, max(_e2058, _e2060)) - min(_e2064, min(_e2066, _e2068)));
    let _e2074 = unnamed_2.B_P[10i];
    let _e2078 = unnamed_2.B_P[11i];
    let _e2079 = satM;
    k_5 = ((1f + _e2074) * (1f + (_e2078 * (1f - clamp((_e2079 * 1.5f), 0f, 1f)))));
    let _e2086 = k_5;
    dk_1 = (_e2086 - 1f);
    let _e2088 = dk_1;
    if (_e2088 > 0f) {
        let _e2090 = g0_;
        let _e2094 = g0_;
        let _e2099 = dk_1;
        dk_1 = (_e2099 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e2090))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e2094)))));
    }
    let _e2101 = dk_1;
    k_5 = (1f + _e2101);
    let _e2103 = g0_;
    let _e2105 = c_14;
    let _e2106 = k_5;
    c_14 = max(mix(vec3(_e2103), _e2105, vec3(_e2106)), vec3<f32>(0f, 0f, 0f));
    let _e2110 = withLut;
    if !(_e2110) {
        let _e2114 = unnamed_2.B_P[17i];
        if (_e2114 > 0f) {
            let _e2116 = c_14;
            param_472 = _e2116;
            let _e2117 = flashBurn_u0028_vf3_u003b((&param_472));
            c_14 = _e2117;
        }
    }
    let _e2118 = c_14;
    param_473 = _e2118;
    let _e2119 = uv_8;
    param_474 = _e2119;
    let _e2122 = unnamed_5.B_X.skinGain;
    param_475 = _e2122;
    let _e2123 = size_3;
    param_476 = _e2123;
    let _e2126 = unnamed_5.B_X.blurScale;
    param_477 = _e2126;
    let _e2129 = unnamed_5.B_X.r2_;
    param_478 = _e2129;
    param_479 = 0f;
    let _e2130 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_473), (&param_474), (&param_475), (&param_476), (&param_477), (&param_478), (&param_479));
    c_14 = _e2130;
    let _e2133 = unnamed_5.B_X.hslAny;
    if (_e2133 > 0.5f) {
        let _e2135 = c_14;
        param_480 = clamp(_e2135, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2137 = rgb2hsv_u0028_vf3_u003b((&param_480));
        hsv = _e2137;
        let _e2139 = hsv[1u];
        sw_2 = smoothstep(0.02f, 0.2f, _e2139);
        d_3 = vec3<f32>(0f, 0f, 0f);
        let _e2142 = hsv[0u];
        param_481 = _e2142;
        param_482 = 0f;
        let _e2145 = unnamed_2.B_P[90i];
        param_483 = _e2145;
        let _e2148 = unnamed_2.B_P[98i];
        param_484 = _e2148;
        let _e2151 = unnamed_2.B_P[106i];
        param_485 = _e2151;
        let _e2152 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_481), (&param_482), (&param_483), (&param_484), (&param_485));
        let _e2153 = d_3;
        d_3 = (_e2153 + _e2152);
        let _e2156 = hsv[0u];
        param_486 = _e2156;
        param_487 = 30f;
        let _e2159 = unnamed_2.B_P[91i];
        param_488 = _e2159;
        let _e2162 = unnamed_2.B_P[99i];
        param_489 = _e2162;
        let _e2165 = unnamed_2.B_P[107i];
        param_490 = _e2165;
        let _e2166 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_486), (&param_487), (&param_488), (&param_489), (&param_490));
        let _e2167 = d_3;
        d_3 = (_e2167 + _e2166);
        let _e2170 = hsv[0u];
        param_491 = _e2170;
        param_492 = 60f;
        let _e2173 = unnamed_2.B_P[92i];
        param_493 = _e2173;
        let _e2176 = unnamed_2.B_P[100i];
        param_494 = _e2176;
        let _e2179 = unnamed_2.B_P[108i];
        param_495 = _e2179;
        let _e2180 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_491), (&param_492), (&param_493), (&param_494), (&param_495));
        let _e2181 = d_3;
        d_3 = (_e2181 + _e2180);
        let _e2184 = hsv[0u];
        param_496 = _e2184;
        param_497 = 120f;
        let _e2187 = unnamed_2.B_P[93i];
        param_498 = _e2187;
        let _e2190 = unnamed_2.B_P[101i];
        param_499 = _e2190;
        let _e2193 = unnamed_2.B_P[109i];
        param_500 = _e2193;
        let _e2194 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_496), (&param_497), (&param_498), (&param_499), (&param_500));
        let _e2195 = d_3;
        d_3 = (_e2195 + _e2194);
        let _e2198 = hsv[0u];
        param_501 = _e2198;
        param_502 = 180f;
        let _e2201 = unnamed_2.B_P[94i];
        param_503 = _e2201;
        let _e2204 = unnamed_2.B_P[102i];
        param_504 = _e2204;
        let _e2207 = unnamed_2.B_P[110i];
        param_505 = _e2207;
        let _e2208 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_501), (&param_502), (&param_503), (&param_504), (&param_505));
        let _e2209 = d_3;
        d_3 = (_e2209 + _e2208);
        let _e2212 = hsv[0u];
        param_506 = _e2212;
        param_507 = 240f;
        let _e2215 = unnamed_2.B_P[95i];
        param_508 = _e2215;
        let _e2218 = unnamed_2.B_P[103i];
        param_509 = _e2218;
        let _e2221 = unnamed_2.B_P[111i];
        param_510 = _e2221;
        let _e2222 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_506), (&param_507), (&param_508), (&param_509), (&param_510));
        let _e2223 = d_3;
        d_3 = (_e2223 + _e2222);
        let _e2226 = hsv[0u];
        param_511 = _e2226;
        param_512 = 280f;
        let _e2229 = unnamed_2.B_P[96i];
        param_513 = _e2229;
        let _e2232 = unnamed_2.B_P[104i];
        param_514 = _e2232;
        let _e2235 = unnamed_2.B_P[112i];
        param_515 = _e2235;
        let _e2236 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_511), (&param_512), (&param_513), (&param_514), (&param_515));
        let _e2237 = d_3;
        d_3 = (_e2237 + _e2236);
        let _e2240 = hsv[0u];
        param_516 = _e2240;
        param_517 = 320f;
        let _e2243 = unnamed_2.B_P[97i];
        param_518 = _e2243;
        let _e2246 = unnamed_2.B_P[105i];
        param_519 = _e2246;
        let _e2249 = unnamed_2.B_P[113i];
        param_520 = _e2249;
        let _e2250 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_516), (&param_517), (&param_518), (&param_519), (&param_520));
        let _e2251 = d_3;
        d_3 = (_e2251 + _e2250);
        let _e2254 = hsv[0u];
        let _e2256 = d_3[0u];
        let _e2257 = sw_2;
        hsv[0u] = fract((_e2254 + (((_e2256 * _e2257) * 30f) / 360f)));
        let _e2265 = hsv[1u];
        let _e2267 = d_3[1u];
        let _e2268 = sw_2;
        hsv[1u] = clamp((_e2265 * (1f + (_e2267 * _e2268))), 0f, 1f);
        let _e2275 = hsv[2u];
        let _e2277 = d_3[2u];
        let _e2278 = sw_2;
        hsv[2u] = clamp((_e2275 * (1f + ((_e2277 * _e2278) * 0.5f))), 0f, 1f);
        let _e2285 = hsv;
        param_521 = _e2285;
        let _e2286 = hsv2rgb_u0028_vf3_u003b((&param_521));
        c_14 = _e2286;
    }
    let _e2287 = withLut;
    if _e2287 {
        let _e2288 = c_14;
        q_7 = ((clamp(_e2288, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e2293 = q_7;
        let _e2294 = textureSampleLevel(T_lut, sLin, _e2293, 0f);
        lc_1 = _e2294.xyz;
        let _e2296 = c_14;
        let _e2297 = lc_1;
        let _e2298 = c_14;
        let _e2302 = unnamed_5.B_X.lutAmt;
        o_3 = (_e2296 + ((_e2297 - _e2298) * _e2302));
        let _e2307 = unnamed_5.B_X.lutAmt;
        if (_e2307 > 1f) {
            let _e2309 = o_3;
            yo = dot(_e2309, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e2311 = c_14;
            let _e2312 = c_14;
            cc_3 = (_e2311 - vec3(dot(_e2312, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e2316 = o_3;
            let _e2317 = yo;
            co = (_e2316 - vec3(_e2317));
            let _e2320 = cc_3;
            n_2 = length(_e2320);
            let _e2322 = n_2;
            if (_e2322 > 0.00001f) {
                let _e2324 = cc_3;
                let _e2325 = n_2;
                u_1 = (_e2324 / vec3(_e2325));
                let _e2328 = lc_1;
                let _e2329 = lc_1;
                let _e2333 = u_1;
                pf = min(dot((_e2328 - vec3(dot(_e2329, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e2333), 0f);
                let _e2336 = co;
                let _e2337 = u_1;
                po = dot(_e2336, _e2337);
                let _e2339 = po;
                let _e2340 = pf;
                if (_e2339 < _e2340) {
                    let _e2342 = pf;
                    let _e2343 = po;
                    let _e2345 = u_1;
                    let _e2347 = co;
                    co = (_e2347 + (_e2345 * (_e2342 - _e2343)));
                }
            }
            let _e2349 = yo;
            let _e2350 = co;
            o_3 = (vec3(_e2349) + _e2350);
        }
        let _e2353 = o_3;
        c_14 = clamp(_e2353, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2355 = riskX;
        if (_e2355 > 0f) {
            let _e2357 = c_14;
            param_522 = _e2357;
            let _e2358 = toLin22_u0028_vf3_u003b((&param_522));
            l2_ = _e2358;
            let _e2361 = unnamed_2.B_P[17i];
            if (_e2361 > 0f) {
                let _e2363 = l2_;
                param_523 = _e2363;
                let _e2364 = fuv_4;
                param_524 = _e2364;
                let _e2365 = flashLight_u0028_vf3_u003b_vf2_u003b((&param_523), (&param_524));
                l2_ = _e2365;
            }
            let _e2368 = unnamed_2.B_P[29i];
            if (_e2368 > 0f) {
                let _e2370 = fuv_4;
                param_525 = _e2370;
                let _e2371 = outSize_6;
                param_526 = _e2371;
                let _e2372 = leakLightP_u0028_vf2_u003b_vf2_u003b((&param_525), (&param_526));
                let _e2375 = unnamed_2.B_P[34i];
                let _e2377 = l2_;
                l2_ = (_e2377 + (_e2372 * _e2375));
            }
            let _e2379 = riskX;
            let _e2383 = l2_;
            param_527 = _e2383;
            param_528 = (1f - (0.45f * min(_e2379, 1f)));
            let _e2384 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_527), (&param_528));
            param_529 = _e2384;
            let _e2385 = toSrgb22_u0028_vf3_u003b((&param_529));
            c_14 = _e2385;
        }
        let _e2388 = unnamed_2.B_P[14i];
        if (_e2388 > 0f) {
            let _e2390 = c_14;
            param_530 = _e2390;
            let _e2393 = unnamed_5.B_X.imgBlack;
            param_531 = _e2393;
            let _e2394 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_530), (&param_531));
            c_14 = _e2394;
        }
        let _e2397 = unnamed_2.B_P[17i];
        if (_e2397 > 0f) {
            let _e2399 = c_14;
            param_532 = _e2399;
            let _e2400 = flashBurn_u0028_vf3_u003b((&param_532));
            c_14 = _e2400;
        }
    }
    let _e2403 = unnamed_2.B_P[75i];
    let _e2404 = (_e2403 > 0f);
    phi_8501_ = _e2404;
    if !(_e2404) {
        let _e2408 = unnamed_2.B_P[77i];
        phi_8501_ = (_e2408 > 0f);
    }
    let _e2411 = phi_8501_;
    phi_8509_ = _e2411;
    if !(_e2411) {
        let _e2415 = unnamed_2.B_P[79i];
        phi_8509_ = (_e2415 > 0f);
    }
    let _e2418 = phi_8509_;
    if _e2418 {
        let _e2419 = c_14;
        c_14 = max(_e2419, vec3<f32>(0f, 0f, 0f));
        let _e2421 = c_14;
        lq = dot(clamp(_e2421, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2424 = lq;
        shM = pow(clamp((1f - _e2424), 0f, 1f), 1.4f);
        let _e2428 = lq;
        hiM = pow(clamp(_e2428, 0f, 1f), 1.4f);
        let _e2431 = lq;
        mdM = (1f - abs(((2f * _e2431) - 1f)));
        let _e2436 = mdM;
        let _e2437 = mdM;
        let _e2439 = mdM;
        mdM = ((_e2436 * _e2437) * (3f - (2f * _e2439)));
        let _e2445 = unnamed_2.B_P[74i];
        param_533 = (_e2445 / 360f);
        let _e2447 = hue2rgb_u0028_f1_u003b((&param_533));
        sc3_ = _e2447;
        let _e2450 = unnamed_2.B_P[76i];
        param_534 = (_e2450 / 360f);
        let _e2452 = hue2rgb_u0028_f1_u003b((&param_534));
        hc3_ = _e2452;
        let _e2455 = unnamed_2.B_P[78i];
        param_535 = (_e2455 / 360f);
        let _e2457 = hue2rgb_u0028_f1_u003b((&param_535));
        mc3_ = _e2457;
        let _e2458 = c_14;
        let _e2459 = sc3_;
        let _e2464 = unnamed_2.B_P[75i];
        let _e2466 = shM;
        let _e2473 = hc3_;
        let _e2478 = unnamed_2.B_P[77i];
        let _e2480 = hiM;
        let _e2487 = mc3_;
        let _e2492 = unnamed_2.B_P[79i];
        let _e2494 = mdM;
        ct = (((_e2458 * (vec3(1f) + ((_e2459 - vec3(1f)) * min(((_e2464 * 0.9f) * _e2466), 1f)))) * (vec3(1f) + ((_e2473 - vec3(1f)) * min(((_e2478 * 0.4f) * _e2480), 1f)))) * (vec3(1f) + ((_e2487 - vec3(1f)) * min(((_e2492 * 0.7f) * _e2494), 1f))));
        let _e2501 = ct;
        let _e2502 = c_14;
        let _e2504 = ct;
        c_14 = (_e2501 * min((dot(_e2502, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e2504, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e2512 = unnamed_5.B_X.capOn;
    if (_e2512 > 0.5f) {
        let _e2514 = org;
        lo = dot(_e2514, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2516 = c_14;
        lc_2 = dot(_e2516, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2518 = c_14;
        let _e2519 = lc_2;
        cn3_ = (_e2518 - vec3(_e2519));
        let _e2522 = org;
        let _e2523 = lo;
        co_1 = length((_e2522 - vec3(_e2523)));
        let _e2527 = cn3_;
        cn = length(_e2527);
        let _e2529 = cn;
        if (_e2529 > 0.0001f) {
            let _e2531 = lc_2;
            lq_1 = clamp(_e2531, 0f, 1f);
            let _e2533 = lq_1;
            let _e2536 = lq_1;
            let _e2542 = unnamed_5.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e2533)) * clamp((_e2536 / 0.4f), 0.2f, 1f)) * _e2542);
            let _e2544 = co_1;
            let _e2547 = unnamed_5.B_X.capY;
            let _e2549 = budget;
            allow = ((_e2544 * _e2547) + _e2549);
            let _e2551 = cn;
            let _e2552 = allow;
            xq = (_e2551 / _e2552);
            let _e2554 = xq;
            if (_e2554 < 0.7f) {
                let _e2556 = xq;
                local_28 = _e2556;
            } else {
                let _e2557 = xq;
                local_28 = (0.7f + (0.3f * tanh(((_e2557 - 0.7f) / 0.3f))));
            }
            let _e2563 = local_28;
            yq = _e2563;
            let _e2564 = lc_2;
            let _e2565 = cn3_;
            let _e2566 = yq;
            let _e2567 = allow;
            let _e2569 = cn;
            c_14 = (vec3(_e2564) + (_e2565 * ((_e2566 * _e2567) / _e2569)));
        }
    }
    let _e2576 = unnamed_5.B_X.curveOn;
    if (_e2576 > 0.5f) {
        let _e2578 = c_14;
        q_8 = clamp(_e2578, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2581 = q_8[0u];
        param_536 = _e2581;
        let _e2582 = tbl_u0028_f1_u003b((&param_536));
        param_537 = 256i;
        let _e2584 = q_8[1u];
        param_538 = _e2584;
        let _e2585 = tbl_1_u0028_i1_u003b_f1_u003b((&param_537), (&param_538));
        param_539 = 512i;
        let _e2587 = q_8[2u];
        param_540 = _e2587;
        let _e2588 = tbl_1_u0028_i1_u003b_f1_u003b((&param_539), (&param_540));
        c_14 = vec3<f32>(_e2582, _e2585, _e2588);
    }
    let _e2590 = fuv_4;
    r_5 = (length((_e2590 - vec2(0.5f))) * 1.4142f);
    let _e2597 = unnamed_2.B_P[16i];
    let _e2599 = r_5;
    let _e2603 = c_14;
    c_14 = (_e2603 * (1f + ((_e2597 * 0.8f) * smoothstep(0.25f, 1f, _e2599))));
    let _e2607 = unnamed_2.B_P[35i];
    if (_e2607 > 0f) {
        let _e2610 = fuv_4[0u];
        let _e2612 = fuv_4[1u];
        let _e2615 = outSize_6;
        let _e2618 = outSize_6[0u];
        let _e2620 = outSize_6[1u];
        dq = ((vec2<f32>(_e2610, (1f - _e2612)) * _e2615) / vec2(max(_e2618, _e2620)));
        let _e2624 = dq;
        let _e2627 = unnamed_5.B_X.dustLod;
        let _e2628 = textureSampleLevel(T_dustT, sDust, _e2624, _e2627);
        D = _e2628;
        let _e2631 = unnamed_2.B_P[35i];
        w1_2 = smoothstep(0f, 0.5f, _e2631);
        let _e2635 = unnamed_2.B_P[35i];
        w2_ = smoothstep(0.3f, 1f, _e2635);
        let _e2638 = D[0u];
        let _e2639 = w1_2;
        let _e2642 = D[1u];
        let _e2643 = w2_;
        lt = clamp(((_e2638 * _e2639) + (_e2642 * _e2643)), 0f, 1f);
        let _e2648 = D[2u];
        let _e2649 = w1_2;
        let _e2652 = D[3u];
        let _e2653 = w2_;
        dkk = clamp(((_e2648 * _e2649) + (_e2652 * _e2653)), 0f, 1f);
        let _e2657 = c_14;
        let _e2658 = lt;
        let _e2661 = unnamed_2.B_P[35i];
        let _e2667 = unnamed_2.B_P[36i];
        c_14 = mix(_e2657, vec3<f32>(1f, 0.97f, 0.92f), vec3(((_e2658 * (0.3f + (0.55f * _e2661))) * _e2667)));
        let _e2671 = dkk;
        let _e2674 = unnamed_2.B_P[35i];
        let _e2680 = unnamed_2.B_P[36i];
        let _e2683 = c_14;
        c_14 = (_e2683 * (1f - ((_e2671 * (0.3f + (0.45f * _e2674))) * _e2680)));
    }
    let _e2687 = unnamed_5.B_X.r4_;
    if (_e2687 > 0.5f) {
        let _e2689 = org;
        let _e2690 = org;
        co_2 = (_e2689 - vec3(dot(_e2690, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2694 = c_14;
        cf_1 = clamp(_e2694, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2696 = cf_1;
        let _e2698 = cf_1;
        cf_1 = (_e2698 - vec3(dot(_e2696, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e2701 = cf_1;
        let _e2702 = co_2;
        let _e2704 = co_2;
        let _e2705 = co_2;
        keep = clamp((dot(_e2701, _e2702) / max(dot(_e2704, _e2705), 0.0001f)), 0f, 1f);
        let _e2710 = keep;
        let _e2713 = unnamed_5.B_X.r0_;
        let _e2719 = unnamed_2.B_P[23i];
        let _e2722 = unnamed_2.B_P[25i];
        let _e2727 = wide;
        wide = (_e2727 * ((_e2710 * select(1f, 0f, (_e2713 > 0.5f))) * (1f - clamp((_e2719 * _e2722), 0f, 1f))));
    }
    let _e2731 = unnamed_2.B_P[40i];
    if (_e2731 > 0f) {
        let _e2733 = c_14;
        cg = clamp(_e2733, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2735 = cg;
        lum_1 = dot(_e2735, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2737 = dU;
        let _e2738 = outSize_6;
        let _e2743 = unnamed_5.B_X.grainScale;
        posFull = ((_e2737 + (_e2738 * 0.5f)) * _e2743);
        let _e2745 = posFull;
        param_541 = (_e2745 / vec2(1024f));
        let _e2750 = unnamed_5.B_X.grainLod;
        param_542 = _e2750;
        let _e2751 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_541), (&param_542));
        gt = _e2751;
        let _e2753 = gt[0u];
        g3_ = vec3(_e2753);
        let _e2757 = unnamed_2.B_P[43i];
        if (_e2757 > 0f) {
            let _e2761 = unnamed_2.B_P[43i];
            let _e2765 = gt[0u];
            let _e2770 = unnamed_2.B_P[43i];
            let _e2772 = gt;
            g3_ = ((vec3(_e2765) * sqrt((1f - _e2761))) + (_e2772.yzw * sqrt(_e2770)));
        }
        let _e2776 = lum_1;
        param_543 = _e2776;
        let _e2777 = grainCurve_u0028_f1_u003b((&param_543));
        let _e2780 = cg[0u];
        param_544 = _e2780;
        let _e2781 = grainCurve_u0028_f1_u003b((&param_544));
        let _e2783 = cg[1u];
        param_545 = _e2783;
        let _e2784 = grainCurve_u0028_f1_u003b((&param_545));
        let _e2786 = cg[2u];
        param_546 = _e2786;
        let _e2787 = grainCurve_u0028_f1_u003b((&param_546));
        curve = mix(vec3(_e2777), vec3<f32>(_e2781, _e2784, _e2787), vec3(0.85f));
        let _e2793 = unnamed_5.B_X.refLong;
        ampL = clamp(pow((_e2793 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2797 = g3_;
        let _e2798 = curve;
        let _e2802 = unnamed_2.B_P[40i];
        let _e2804 = ampL;
        let _e2808 = unnamed_5.B_X.grainGain;
        let _e2810 = lum_1;
        param_547 = _e2810;
        let _e2813 = unnamed_2.B_P[47i];
        param_548 = _e2813;
        let _e2816 = unnamed_2.B_P[48i];
        param_549 = _e2816;
        let _e2819 = unnamed_2.B_P[49i];
        param_550 = _e2819;
        let _e2820 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_547), (&param_548), (&param_549), (&param_550));
        let _e2823 = c_14;
        c_14 = (_e2823 + ((_e2797 * _e2798) * ((((_e2802 * 0.117f) * _e2804) * _e2808) * _e2820)));
    }
    let _e2827 = unnamed_2.B_P[71i];
    if (_e2827 > 0f) {
        let _e2829 = c_14;
        cg_1 = clamp(_e2829, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e2831 = cg_1;
        lum_2 = dot(_e2831, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e2833 = dU;
        let _e2834 = outSize_6;
        let _e2839 = unnamed_5.B_X.grainScale;
        posFull_1 = ((_e2833 + (_e2834 * 0.5f)) * _e2839);
        let _e2841 = posFull_1;
        param_551 = (_e2841 / vec2(1024f));
        let _e2846 = unnamed_5.B_X.dzGrainLod;
        param_552 = _e2846;
        let _e2847 = grainFetch_1_u0028_vf2_u003b_f1_u003b((&param_551), (&param_552));
        gt_1 = _e2847;
        let _e2850 = unnamed_2.B_P[73i];
        if (_e2850 < 0.5f) {
            local_29 = 2f;
        } else {
            let _e2854 = unnamed_2.B_P[73i];
            local_29 = floor((_e2854 + 0.5f));
        }
        let _e2857 = local_29;
        gmode = _e2857;
        let _e2858 = gmode;
        colAmt = select(0.017f, 0.25f, (_e2858 > 3.5f));
        let _e2861 = gmode;
        if (_e2861 < 1.5f) {
            local_30 = 0.8f;
        } else {
            let _e2863 = gmode;
            let _e2865 = gmode;
            local_30 = select(1f, 1.6f, ((_e2863 > 2.5f) && (_e2865 < 3.5f)));
        }
        let _e2869 = local_30;
        amul = _e2869;
        let _e2870 = colAmt;
        let _e2874 = gt_1[0u];
        let _e2877 = colAmt;
        let _e2879 = gt_1;
        g3_1 = ((vec3(_e2874) * sqrt((1f - _e2870))) + (_e2879.yzw * sqrt(_e2877)));
        let _e2883 = lum_2;
        let _e2887 = lum_2;
        tw_3 = ((0.3f + (0.7f * smoothstep(0f, 0.28f, _e2883))) * (1f - (0.25f * smoothstep(0.8f, 1f, _e2887))));
        let _e2892 = g3_1;
        let _e2895 = unnamed_2.B_P[71i];
        let _e2897 = amul;
        let _e2901 = unnamed_5.B_X.dzGrainGain;
        let _e2903 = tw_3;
        let _e2906 = c_14;
        c_14 = (_e2906 + (_e2892 * ((((_e2895 * 0.085f) * _e2897) * _e2901) * _e2903)));
    }
    let _e2908 = c_14;
    res = clamp(_e2908, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2910 = frL;
    frC = clamp(_e2910.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2913 = wide;
    let _e2914 = res;
    res = (_e2914 + _e2913);
    let _e2917 = fg.on;
    if _e2917 {
        let _e2918 = res;
        let _e2919 = frC;
        let _e2921 = frL[3u];
        res = mix(_e2918, _e2919, vec3(_e2921));
    }
    let _e2924 = gid;
    let _e2927 = unnamed.TILE;
    let _e2931 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2924) - bitcast<vec2<i32>>(_e2927.xy)), vec4<f32>(_e2931.x, _e2931.y, _e2931.z, 1f));
    return;
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_13: ptr<function, vec3<f32>>, b_5: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e464 = (*a_13);
    let _e465 = (*b_5);
    return (_e464 <= _e465);
}

fn s2l_u0028_vf3_u003b(c_15: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo_1: vec3<f32>;
    var hi: vec3<f32>;
    var param_553: vec3<f32>;
    var param_554: vec3<f32>;
    var param_555: vec3<f32>;
    var param_556: vec3<f32>;
    var param_557: vec3<bool>;

    let _e470 = (*c_15);
    lo_1 = (_e470 / vec3(12.92f));
    let _e473 = (*c_15);
    hi = pow(((max(_e473, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e480 = (*c_15);
    param_553 = _e480;
    param_554 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e481 = c_le_u0028_vf3_u003b_vf3_u003b((&param_553), (&param_554));
    let _e482 = hi;
    param_555 = _e482;
    let _e483 = lo_1;
    param_556 = _e483;
    param_557 = _e481;
    let _e484 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_555), (&param_556), (&param_557));
    return _e484;
}

fn s2lx_u0028_vf3_u003b(c_16: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_558: vec3<f32>;

    let _e464 = (*c_16);
    let _e466 = (*c_16);
    param_558 = abs(_e466);
    let _e468 = s2l_u0028_vf3_u003b((&param_558));
    return (sign(_e464) * _e468);
}

fn l2s1_u0028_f1_u003b(v_6: ptr<function, f32>) -> f32 {
    var local_31: f32;

    let _e464 = (*v_6);
    if (_e464 <= 0.0031308f) {
        let _e466 = (*v_6);
        local_31 = (_e466 * 12.92f);
    } else {
        let _e468 = (*v_6);
        local_31 = ((1.055f * pow(_e468, 0.41666666f)) - 0.055f);
    }
    let _e472 = local_31;
    return _e472;
}

fn srgb2p3_u0028_vf3_u003b(c_17: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_559: vec3<f32>;
    var p_12: vec3<f32>;
    var param_560: f32;
    var param_561: f32;
    var param_562: f32;

    let _e469 = (*c_17);
    param_559 = _e469;
    let _e470 = s2lx_u0028_vf3_u003b((&param_559));
    l_5 = _e470;
    let _e471 = l_5;
    let _e473 = l_5;
    let _e475 = l_5;
    p_12 = vec3<f32>(dot(_e471, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e473, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e475, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e479 = p_12[0u];
    param_560 = clamp(_e479, 0f, 1f);
    let _e481 = l2s1_u0028_f1_u003b((&param_560));
    let _e483 = p_12[1u];
    param_561 = clamp(_e483, 0f, 1f);
    let _e485 = l2s1_u0028_f1_u003b((&param_561));
    let _e487 = p_12[2u];
    param_562 = clamp(_e487, 0f, 1f);
    let _e489 = l2s1_u0028_f1_u003b((&param_562));
    return vec3<f32>(_e481, _e485, _e489);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
