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
@group(0) @binding(1)
var T_blurT: texture_2d<f32>;
@group(2) @binding(0)
var sLin: sampler;
@group(1) @binding(2)
var<storage> unnamed_2: BB2_;
@group(0) @binding(6)
var T_grainT: texture_2d<f32>;
@group(2) @binding(1)
var sGrain: sampler;
@group(1) @binding(15)
var<storage> unnamed_3: Tablas;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(1)
var<storage> unnamed_4: BB1_;
@group(0) @binding(0)
var T_src: texture_2d<f32>;
@group(0) @binding(3)
var T_outSDR: texture_storage_2d<rgba16float,write>;
@group(0) @binding(4)
var T_outBase: texture_storage_2d<rgba16float,write>;
@group(0) @binding(5)
var T_outHDR: texture_storage_2d<rgba16float,write>;
@group(0) @binding(15)
var T_maskT: texture_2d<f32>;
@group(0) @binding(2)
var T_lut: texture_3d<f32>;
@group(0) @binding(7)
var T_dustT: texture_2d<f32>;
@group(0) @binding(8)
var T_dzGrainT: texture_2d<f32>;
@group(0) @binding(9)
var T_dz: texture_2d_array<f32>;
@group(0) @binding(10)
var T_frTex: texture_2d<f32>;
@group(1) @binding(3)
var<storage> unnamed_5: BB3_;
@group(1) @binding(4)
var<storage> unnamed_6: BB4_;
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

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e319 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e319));
    let _e322 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e322);
    let _e324 = ws;
    let _e326 = wh;
    wm = max(((1f - _e324) - _e326), 0f);
    let _e329 = (*gs);
    let _e330 = ws;
    let _e332 = (*gm);
    let _e333 = wm;
    let _e336 = (*gh);
    let _e337 = wh;
    return (((_e329 * _e330) + (_e332 * _e333)) + (_e336 * _e337));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e315 = (*l_1);
    x = (clamp(_e315, 0f, 1f) * 32f);
    let _e318 = x;
    i = i32(min(floor(_e318), 31f));
    let _e322 = i;
    let _e325 = unnamed_3.GN[_e322];
    let _e326 = i;
    let _e330 = unnamed_3.GN[(_e326 + 1i)];
    let _e331 = x;
    let _e332 = i;
    return mix(_e325, _e330, (_e331 - f32(_e332)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e315 = (*a);
    let _e316 = (*b);
    let _e317 = (*c);
    return select(_e315, _e316, _e317);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e314 = (*a_1);
    let _e315 = (*b_1);
    return (_e314 >= _e315);
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e322 = (*uv);
    let _e323 = (*cell);
    f = (_e322 - _e323);
    let _e325 = (*cell);
    let _e327 = (*cell);
    let _e329 = (*cell);
    let _e331 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e325, vec2<f32>(127.1f, 311.7f)), dot(_e327, vec2<f32>(269.5f, 183.3f)), dot(_e329, vec2<f32>(419.2f, 371.9f)), dot(_e331, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e337 = f;
    let _e338 = f;
    let _e341 = h;
    param = _e341.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e343 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e343;
    let _e344 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e346 = h;
    f = (mix(_e337, (vec2(1f) - _e338), _e344) + _e346.zw);
    let _e349 = f;
    let _e350 = (*lod);
    let _e351 = textureSampleLevel(T_grainT, sGrain, _e349, _e350);
    return _e351;
}

fn grainFetch_u0028_vf2_u003b_f1_u003b(uv_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>) -> vec4<f32> {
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

    let _e339 = (*uv_1);
    cell_1 = floor(_e339);
    let _e341 = (*uv_1);
    let _e342 = cell_1;
    f_1 = (_e341 - _e342);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e345 = f_1[0u];
    if (_e345 < 0.07f) {
        nb[0u] = -1f;
        let _e349 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e349 / 0.07f)));
    } else {
        let _e355 = f_1[0u];
        if (_e355 > 0.93f) {
            nb[0u] = 1f;
            let _e359 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e359) / 0.07f)));
        }
    }
    let _e366 = f_1[1u];
    if (_e366 < 0.07f) {
        nb[1u] = -1f;
        let _e370 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e370 / 0.07f)));
    } else {
        let _e376 = f_1[1u];
        if (_e376 > 0.93f) {
            nb[1u] = 1f;
            let _e380 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e380) / 0.07f)));
        }
    }
    let _e386 = w1_;
    let _e387 = w1_;
    let _e389 = w1_;
    w1_ = ((_e386 * _e387) * (vec2(3f) - (_e389 * 2f)));
    let _e395 = w1_[0u];
    let _e397 = w1_[1u];
    if ((_e395 + _e397) == 0f) {
        let _e400 = (*uv_1);
        param_5 = _e400;
        let _e401 = cell_1;
        param_6 = _e401;
        let _e402 = (*lod_1);
        param_7 = _e402;
        let _e403 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e403;
    }
    let _e404 = w1_;
    w0_ = (vec2(1f) - _e404);
    let _e408 = w0_[0u];
    let _e410 = w0_[1u];
    wa = (_e408 * _e410);
    let _e413 = w1_[0u];
    let _e415 = w0_[1u];
    wb = (_e413 * _e415);
    let _e418 = w0_[0u];
    let _e420 = w1_[1u];
    wc = (_e418 * _e420);
    let _e423 = w1_[0u];
    let _e425 = w1_[1u];
    wd = (_e423 * _e425);
    let _e427 = wa;
    let _e428 = (*uv_1);
    param_8 = _e428;
    let _e429 = cell_1;
    param_9 = _e429;
    let _e430 = (*lod_1);
    param_10 = _e430;
    let _e431 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e431 * _e427);
    let _e433 = wb;
    if (_e433 > 0f) {
        let _e435 = wb;
        let _e436 = cell_1;
        let _e438 = nb[0u];
        let _e441 = (*uv_1);
        param_11 = _e441;
        param_12 = (_e436 + vec2<f32>(_e438, 0f));
        let _e442 = (*lod_1);
        param_13 = _e442;
        let _e443 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e445 = r;
        r = (_e445 + (_e443 * _e435));
    }
    let _e447 = wc;
    if (_e447 > 0f) {
        let _e449 = wc;
        let _e450 = cell_1;
        let _e452 = nb[1u];
        let _e455 = (*uv_1);
        param_14 = _e455;
        param_15 = (_e450 + vec2<f32>(0f, _e452));
        let _e456 = (*lod_1);
        param_16 = _e456;
        let _e457 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e459 = r;
        r = (_e459 + (_e457 * _e449));
    }
    let _e461 = wd;
    if (_e461 > 0f) {
        let _e463 = wd;
        let _e464 = cell_1;
        let _e465 = nb;
        let _e467 = (*uv_1);
        param_17 = _e467;
        param_18 = (_e464 + _e465);
        let _e468 = (*lod_1);
        param_19 = _e468;
        let _e469 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e471 = r;
        r = (_e471 + (_e469 * _e463));
    }
    let _e473 = r;
    let _e474 = wa;
    let _e475 = wa;
    let _e477 = wb;
    let _e478 = wb;
    let _e481 = wc;
    let _e482 = wc;
    let _e485 = wd;
    let _e486 = wd;
    return (_e473 * inverseSqrt(((((_e474 * _e475) + (_e477 * _e478)) + (_e481 * _e482)) + (_e485 * _e486))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e316 = (*v);
    x_1 = (clamp(_e316, 0f, 1f) * 255f);
    let _e319 = x_1;
    i_1 = i32(min(floor(_e319), 254f));
    let _e323 = (*_ix_T);
    let _e324 = i_1;
    let _e328 = unnamed_2.B_CRV[(_e323 + _e324)];
    let _e329 = (*_ix_T);
    let _e330 = i_1;
    let _e335 = unnamed_2.B_CRV[(_e329 + (_e330 + 1i))];
    let _e336 = x_1;
    let _e337 = i_1;
    return mix(_e328, _e335, (_e336 - f32(_e337)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e315 = (*v_1);
    x_2 = (clamp(_e315, 0f, 1f) * 255f);
    let _e318 = x_2;
    i_2 = i32(min(floor(_e318), 254f));
    let _e322 = i_2;
    let _e325 = unnamed_2.B_CRV[_e322];
    let _e326 = i_2;
    let _e330 = unnamed_2.B_CRV[(_e326 + 1i)];
    let _e331 = x_2;
    let _e332 = i_2;
    return mix(_e325, _e330, (_e331 - f32(_e332)));
}

fn hue2rgb_u0028_f1_u003b(h_1: ptr<function, f32>) -> vec3<f32> {
    var p: vec3<f32>;

    let _e314 = (*h_1);
    p = (abs(((fract((vec3(_e314) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e324 = p;
    return clamp(_e324, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p_1: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e316 = (*c_1)[0u];
    let _e318 = K;
    let _e324 = K[3u];
    p_1 = abs(((fract((vec3(_e316) + _e318.xyz)) * 6f) - vec3(_e324)));
    let _e329 = (*c_1)[2u];
    let _e331 = K[0u];
    let _e333 = p_1;
    let _e335 = K[0u];
    let _e340 = (*c_1)[1u];
    return (mix(vec3(_e331), clamp((_e333 - vec3(_e335)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e340)) * _e329);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_2: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e316 = (*h_2);
    let _e318 = (*center);
    a_2 = (((_e316 * 360f) - _e318) + 180f);
    let _e321 = a_2;
    let _e322 = a_2;
    m = (_e321 - (360f * floor((_e322 / 360f))));
    let _e327 = m;
    return abs((_e327 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_20: f32;
    var param_21: f32;

    let _e320 = (*hue);
    param_20 = _e320;
    let _e321 = (*cen);
    param_21 = _e321;
    let _e322 = hueDist_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    w = max((1f - (_e322 / 40f)), 0f);
    let _e326 = w;
    let _e327 = w;
    let _e329 = w;
    w = ((_e326 * _e327) * (3f - (2f * _e329)));
    let _e333 = w;
    let _e334 = (*dh);
    let _e335 = (*ds);
    let _e336 = (*dl);
    return (vec3<f32>(_e334, _e335, _e336) * _e333);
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
    let _e321 = (*c_2)[1u];
    let _e323 = (*c_2)[2u];
    if (_e321 >= _e323) {
        let _e326 = (*c_2)[1u];
        let _e328 = (*c_2)[2u];
        let _e330 = K_1[0u];
        let _e332 = K_1[1u];
        local = vec4<f32>(_e326, _e328, _e330, _e332);
    } else {
        let _e335 = (*c_2)[2u];
        let _e337 = (*c_2)[1u];
        let _e339 = K_1[3u];
        let _e341 = K_1[2u];
        local = vec4<f32>(_e335, _e337, _e339, _e341);
    }
    let _e343 = local;
    p_2 = _e343;
    let _e345 = (*c_2)[0u];
    let _e347 = p_2[0u];
    if (_e345 >= _e347) {
        let _e350 = (*c_2)[0u];
        let _e352 = p_2[1u];
        let _e354 = p_2[2u];
        let _e356 = p_2[0u];
        local_1 = vec4<f32>(_e350, _e352, _e354, _e356);
    } else {
        let _e359 = p_2[0u];
        let _e361 = p_2[1u];
        let _e363 = p_2[3u];
        let _e365 = (*c_2)[0u];
        local_1 = vec4<f32>(_e359, _e361, _e363, _e365);
    }
    let _e367 = local_1;
    q = _e367;
    let _e369 = q[0u];
    let _e371 = q[3u];
    let _e373 = q[1u];
    d = (_e369 - min(_e371, _e373));
    e = 0.0000000001f;
    let _e377 = q[2u];
    let _e379 = q[3u];
    let _e381 = q[1u];
    let _e383 = d;
    let _e385 = e;
    let _e390 = d;
    let _e392 = q[0u];
    let _e393 = e;
    let _e397 = q[0u];
    return vec3<f32>(abs((_e377 + ((_e379 - _e381) / ((6f * _e383) + _e385)))), (_e390 / (_e392 + _e393)), _e397);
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

    let _e326 = (*rgbIn);
    rgb = clamp(_e326, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e328 = rgb;
    y = dot(_e328, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e331 = rgb[2u];
    let _e332 = y;
    let _e336 = rgb[0u];
    let _e337 = y;
    cc = vec2<f32>(((_e331 - _e332) * 0.564f), ((_e336 - _e337) * 0.713f));
    let _e341 = cc;
    let _e343 = (*skinRange);
    q_1 = ((_e341 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e343)));
    let _e347 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e347)));
    let _e352 = rgb[0u];
    let _e354 = rgb[1u];
    let _e356 = rgb[2u];
    mx = max(_e352, max(_e354, _e356));
    let _e360 = rgb[0u];
    let _e362 = rgb[1u];
    let _e364 = rgb[2u];
    mn = min(_e360, min(_e362, _e364));
    let _e367 = mx;
    let _e368 = mn;
    let _e370 = mx;
    sat = ((_e367 - _e368) / max(_e370, 0.001f));
    let _e373 = sat;
    let _e375 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e373) * (1f - smoothstep(0.52f, 0.7f, _e375)));
    let _e380 = rgb[1u];
    let _e382 = rgb[2u];
    let _e385 = rgb[0u];
    let _e387 = rgb[2u];
    hr = ((_e380 - _e382) / max((_e385 - _e387), 0.001f));
    let _e391 = hr;
    let _e393 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e391) * (1f - smoothstep(0.52f, 0.66f, _e393)));
    let _e398 = rgb[0u];
    let _e400 = rgb[1u];
    let _e404 = rgb[1u];
    let _e406 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e398 - _e400)) * smoothstep(-0.01f, 0.04f, (_e404 - _e406)));
    let _e410 = e_1;
    let _e411 = sw;
    let _e413 = hw;
    let _e415 = ord;
    return (((_e410 * _e411) * _e413) * _e415);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e321 = (*lod_2);
    let _e324 = (*size);
    o = (vec2((exp2(_e321) * 0.6f)) / _e324);
    let _e327 = (*lod_2);
    let _e328 = (*blurScale);
    l_2 = max((_e327 - _e328), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e331 = (*uv_2);
    let _e332 = l_2;
    let _e333 = textureSampleLevel(T_blurT, sLin, _e331, _e332);
    let _e335 = z;
    let _e336 = u;
    s = (clamp(_e333.xyz, _e335, _e336) * 0.4f);
    let _e339 = (*uv_2);
    let _e341 = o[0u];
    let _e344 = l_2;
    let _e345 = textureSampleLevel(T_blurT, sLin, (_e339 + vec2<f32>(_e341, 0f)), _e344);
    let _e347 = z;
    let _e348 = u;
    let _e351 = s;
    s = (_e351 + (clamp(_e345.xyz, _e347, _e348) * 0.15f));
    let _e353 = (*uv_2);
    let _e355 = o[0u];
    let _e358 = l_2;
    let _e359 = textureSampleLevel(T_blurT, sLin, (_e353 - vec2<f32>(_e355, 0f)), _e358);
    let _e361 = z;
    let _e362 = u;
    let _e365 = s;
    s = (_e365 + (clamp(_e359.xyz, _e361, _e362) * 0.15f));
    let _e367 = (*uv_2);
    let _e369 = o[1u];
    let _e372 = l_2;
    let _e373 = textureSampleLevel(T_blurT, sLin, (_e367 + vec2<f32>(0f, _e369)), _e372);
    let _e375 = z;
    let _e376 = u;
    let _e379 = s;
    s = (_e379 + (clamp(_e373.xyz, _e375, _e376) * 0.15f));
    let _e381 = (*uv_2);
    let _e383 = o[1u];
    let _e386 = l_2;
    let _e387 = textureSampleLevel(T_blurT, sLin, (_e381 - vec2<f32>(0f, _e383)), _e386);
    let _e389 = z;
    let _e390 = u;
    let _e393 = s;
    s = (_e393 + (clamp(_e387.xyz, _e389, _e390) * 0.15f));
    let _e395 = s;
    return _e395;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_22: vec3<f32>;
    var param_23: f32;

    let _e317 = (*rgb_1);
    y_1 = dot(clamp(_e317, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e320 = (*rgb_1);
    param_22 = _e320;
    let _e321 = (*skinRange_1);
    param_23 = _e321;
    let _e322 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_22), (&param_23));
    let _e323 = y_1;
    let _e326 = y_1;
    return ((_e322 * smoothstep(0.07f, 0.2f, _e323)) * (1f - smoothstep(0.93f, 1f, _e326)));
}

fn applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b(c_3: ptr<function, vec3<f32>>, uv_3: ptr<function, vec2<f32>>, skinGain: ptr<function, f32>, size_1: ptr<function, vec2<f32>>, blurScale_1: ptr<function, f32>, skinReg: ptr<function, f32>, regMask: ptr<function, f32>) -> vec3<f32> {
    var rng: f32;
    var sk: f32;
    var param_24: vec3<f32>;
    var param_25: f32;
    var lod_3: f32;
    var param_26: vec2<f32>;
    var param_27: f32;
    var param_28: vec2<f32>;
    var param_29: f32;
    var param_30: vec3<f32>;
    var param_31: f32;
    var yy: f32;
    var I: f32;
    var Q: f32;
    var ang: f32;
    var ca: f32;
    var sa: f32;
    var I2_: f32;
    var Q2_: f32;
    var phi_1003_: bool;

    let _e340 = unnamed_1.B_P[12i];
    let _e342 = (abs(_e340) > 0.001f);
    phi_1003_ = _e342;
    if _e342 {
        let _e343 = (*skinGain);
        let _e345 = (*skinReg);
        phi_1003_ = ((_e343 > 0f) || (_e345 > 0.5f));
    }
    let _e349 = phi_1003_;
    if !(_e349) {
        let _e351 = (*c_3);
        return _e351;
    }
    let _e354 = unnamed_1.B_P[13i];
    rng = _e354;
    let _e355 = (*c_3);
    param_24 = _e355;
    let _e356 = rng;
    param_25 = _e356;
    let _e357 = skinMask_u0028_vf3_u003b_f1_u003b((&param_24), (&param_25));
    sk = _e357;
    let _e358 = (*skinReg);
    if (_e358 > 0.5f) {
        let _e360 = (*regMask);
        let _e362 = sk;
        sk = (_e362 * smoothstep(0.08f, 0.55f, _e360));
    } else {
        let _e364 = (*skinGain);
        let _e365 = sk;
        sk = (_e365 * _e364);
    }
    let _e367 = sk;
    let _e369 = (*skinReg);
    if ((_e367 > 0f) && (_e369 < 0.5f)) {
        let _e373 = (*size_1)[0u];
        let _e375 = (*size_1)[1u];
        lod_3 = clamp(log2((max(_e373, _e375) * 0.008f)), 2f, 8f);
        let _e380 = (*uv_3);
        param_26 = _e380;
        let _e381 = lod_3;
        param_27 = _e381;
        let _e382 = (*size_1);
        param_28 = _e382;
        let _e383 = (*blurScale_1);
        param_29 = _e383;
        let _e384 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_26), (&param_27), (&param_28), (&param_29));
        param_30 = _e384;
        let _e385 = rng;
        param_31 = _e385;
        let _e386 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_30), (&param_31));
        let _e388 = sk;
        sk = (_e388 * smoothstep(0.03f, 0.4f, _e386));
    }
    let _e390 = sk;
    if (_e390 > 0f) {
        let _e392 = (*c_3);
        yy = dot(_e392, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e394 = (*c_3);
        I = dot(_e394, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e396 = (*c_3);
        Q = dot(_e396, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e400 = unnamed_1.B_P[12i];
        let _e403 = sk;
        ang = ((-(_e400) * 0.32f) * _e403);
        let _e405 = ang;
        ca = cos(_e405);
        let _e407 = ang;
        sa = sin(_e407);
        let _e409 = I;
        let _e410 = ca;
        let _e412 = Q;
        let _e413 = sa;
        I2_ = ((_e409 * _e410) - (_e412 * _e413));
        let _e416 = I;
        let _e417 = sa;
        let _e419 = Q;
        let _e420 = ca;
        Q2_ = ((_e416 * _e417) + (_e419 * _e420));
        let _e423 = yy;
        let _e424 = I2_;
        let _e427 = Q2_;
        let _e430 = yy;
        let _e431 = I2_;
        let _e434 = Q2_;
        let _e437 = yy;
        let _e438 = I2_;
        let _e441 = Q2_;
        (*c_3) = max(vec3<f32>(((_e423 + (0.956f * _e424)) + (0.621f * _e427)), ((_e430 - (0.272f * _e431)) - (0.647f * _e434)), ((_e437 - (1.106f * _e438)) + (1.703f * _e441))), vec3<f32>(0f, 0f, 0f));
    }
    let _e446 = (*c_3);
    return _e446;
}

fn fadeUp_u0028_vf3_u003b_f1_u003b(c_4: ptr<function, vec3<f32>>, imgBlack: ptr<function, f32>) -> vec3<f32> {
    var fd: f32;
    var fog: vec3<f32>;
    var param_32: f32;

    let _e319 = unnamed_1.B_P[14i];
    let _e320 = (*imgBlack);
    fd = (_e319 * clamp((1f - (_e320 / 0.14f)), 0.3f, 1f));
    let _e327 = unnamed_1.B_P[74i];
    param_32 = (_e327 / 360f);
    let _e329 = hue2rgb_u0028_f1_u003b((&param_32));
    let _e333 = unnamed_1.B_P[75i];
    fog = mix(vec3<f32>(1f, 1f, 1f), (_e329 * 1.15f), vec3((clamp(_e333, 0f, 1f) * 0.8f)));
    let _e338 = (*c_4);
    let _e339 = fd;
    let _e343 = fd;
    let _e345 = (*c_4);
    let _e351 = fog;
    return ((_e338 * (1f - (_e339 * 0.04f))) + ((pow(clamp((vec3(1f) - _e345), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e343 * 0.17f)) * _e351));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_5: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e315 = (*a_3);
    let _e316 = (*b_2);
    let _e317 = (*c_5);
    return select(_e315, _e316, _e317);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e314 = (*a_4);
    let _e315 = (*b_3);
    return (_e314 >= _e315);
}

fn toSrgb22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e313 = (*c_6);
    return pow(max(_e313, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e319 = (*x_3)[0u];
    let _e321 = (*x_3)[1u];
    let _e323 = (*x_3)[2u];
    m_1 = max(_e319, max(_e321, _e323));
    let _e326 = m_1;
    let _e327 = (*knee);
    if (_e326 <= _e327) {
        let _e329 = (*x_3);
        return _e329;
    }
    let _e330 = (*knee);
    a_5 = max((1f - _e330), 0.001f);
    let _e333 = (*knee);
    let _e334 = a_5;
    let _e335 = m_1;
    let _e336 = (*knee);
    let _e338 = a_5;
    m2_ = (_e333 + (_e334 * tanh(((_e335 - _e336) / _e338))));
    let _e343 = (*x_3);
    let _e344 = m2_;
    let _e345 = m_1;
    y_2 = (_e343 * (_e344 / _e345));
    let _e348 = y_2;
    let _e349 = m2_;
    let _e351 = m_1;
    return mix(_e348, vec3(_e349), vec3(smoothstep(1f, 2.2f, _e351)));
}

fn toLin22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e313 = (*c_7);
    return pow(max(_e313, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn srcFix_u0028_vf4_u003b(c_8: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_6: vec3<f32>;
    var l_3: vec3<f32>;
    var s_1: vec3<f32>;

    let _e318 = unnamed.FULL[2u];
    if (_e318 == 0u) {
        let _e320 = (*c_8);
        return _e320;
    }
    let _e321 = (*c_8);
    a_6 = abs(_e321.xyz);
    let _e324 = (*c_8);
    let _e327 = a_6;
    let _e333 = a_6;
    let _e336 = a_6;
    l_3 = (sign(_e324.xyz) * select(pow(((_e327 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e333 / vec3(12.92f)), (_e336 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e340 = l_3;
    let _e342 = l_3;
    let _e344 = l_3;
    s_1 = vec3<f32>(dot(_e340, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e342, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e344, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e347 = s_1;
    a_6 = abs(_e347);
    let _e349 = s_1;
    let _e351 = a_6;
    let _e356 = a_6;
    let _e358 = a_6;
    let _e361 = (sign(_e349) * select(((pow(_e351, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e356 * 12.92f), (_e358 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e363 = (*c_8)[3u];
    return vec4<f32>(_e361.x, _e361.y, _e361.z, _e363);
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st: ptr<function, i32>, T: ptr<function, f32>, pt: ptr<function, bool>) -> vec3<f32> {
    var m_2: vec3<f32>;

    m_2 = vec3<f32>(1f, 1f, 1f);
    let _e316 = (*st);
    if (_e316 == 2i) {
        m_2 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e318 = (*st);
        if (_e318 == 3i) {
            m_2 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e320 = (*st);
            if (_e320 == 4i) {
                m_2 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e322 = (*st);
                if (_e322 == 5i) {
                    m_2 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e324 = (*st);
                    if (_e324 == 6i) {
                        m_2 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e326 = (*st);
                        if (_e326 == 7i) {
                            m_2 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e328 = (*st);
                            if (_e328 == 9i) {
                                let _e330 = (*pt);
                                m_2 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e330));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e333 = m_2;
    let _e334 = (*T);
    return (_e333 * _e334);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_33: i32;
    var param_34: f32;
    var param_35: bool;
    var scx: f32;
    var scy: f32;
    var local_2: f32;
    var phi_375_: bool;
    var phi_445_: bool;

    let _e324 = (*enabled);
    phi_375_ = _e324;
    if _e324 {
        let _e327 = unnamed_1.B_P[80i];
        phi_375_ = (_e327 > 0.5f);
    }
    let _e330 = phi_375_;
    g.on = _e330;
    g.st = 0i;
    g.T = 0f;
    g.cen = vec2<f32>(0f, 0f);
    g.hp = vec2<f32>(0f, 0f);
    g.sc = 1f;
    let _e337 = (*outSize);
    g.cv = _e337;
    let _e340 = g.on;
    if !(_e340) {
        let _e342 = g;
        return _e342;
    }
    let _e345 = unnamed_1.B_P[82i];
    eq = (_e345 > 0.5f);
    let _e349 = unnamed_1.B_P[80i];
    g.st = i32((_e349 + 0.5f));
    let _e354 = (*outSize)[0u];
    let _e356 = (*outSize)[1u];
    let _e360 = unnamed_1.B_P[81i];
    g.T = (min(_e354, _e356) * (0.012f + (0.2f * _e360)));
    let _e366 = (*outSize)[1u];
    let _e368 = (*outSize)[0u];
    let _e371 = g.st;
    param_33 = _e371;
    let _e373 = g.T;
    param_34 = _e373;
    param_35 = (_e366 > _e368);
    let _e374 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_33), (&param_34), (&param_35));
    mg = _e374;
    let _e375 = eq;
    if _e375 {
        let _e376 = (*canvasSize);
        g.cv = _e376;
        let _e379 = (*canvasSize)[0u];
        let _e380 = (_e379 < 0.5f);
        phi_445_ = _e380;
        if !(_e380) {
            let _e383 = (*canvasSize)[1u];
            phi_445_ = (_e383 < 0.5f);
        }
        let _e386 = phi_445_;
        if _e386 {
            let _e388 = (*outSize)[0u];
            let _e390 = mg[0u];
            let _e394 = (*outSize)[1u];
            let _e396 = mg[1u];
            let _e399 = mg[2u];
            g.cv = floor((vec2<f32>((_e388 + (2f * _e390)), ((_e394 + _e396) + _e399)) + vec2(0.5f)));
        }
    }
    let _e407 = (*outSize)[0u];
    let _e409 = mg[0u];
    let _e413 = (*outSize)[0u];
    scx = ((_e407 - (2f * _e409)) / _e413);
    let _e416 = (*outSize)[1u];
    let _e418 = mg[1u];
    let _e421 = mg[2u];
    let _e424 = (*outSize)[1u];
    scy = (((_e416 - _e418) - _e421) / _e424);
    let _e426 = eq;
    if _e426 {
        local_2 = 1f;
    } else {
        let _e427 = scx;
        let _e428 = scy;
        local_2 = max(min(_e427, _e428), 0.05f);
    }
    let _e431 = local_2;
    g.sc = _e431;
    let _e434 = mg[2u];
    let _e436 = mg[1u];
    g.cen = vec2<f32>(0f, ((_e434 - _e436) * 0.5f));
    let _e441 = (*outSize);
    let _e444 = g.sc;
    g.hp = ((_e441 * 0.5f) * _e444);
    let _e447 = g;
    return _e447;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_1: vec2<f32>;
    var fg: FrameGeo;
    var param_36: vec2<f32>;
    var param_37: vec2<f32>;
    var param_38: bool;
    var cvSize: vec2<f32>;
    var size_2: vec2<f32>;
    var dO: vec2<f32>;
    var dU: vec2<f32>;
    var dP: vec2<f32>;
    var dd: vec2<f32>;
    var sp: vec2<f32>;
    var uv_4: vec2<f32>;
    var fuv: vec2<f32>;
    var frL: vec4<f32>;
    var inCrop: bool;
    var ep: vec2<f32>;
    var bgc: vec4<f32>;
    var fo: vec3<f32>;
    var local_3: vec3<f32>;
    var param_39: vec3<f32>;
    var param_40: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_41: vec4<f32>;
    var base: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var org: vec3<f32>;
    var c_9: vec3<f32>;
    var t: vec2<f32>;
    var bl: vec3<f32>;
    var param_42: vec4<f32>;
    var param_43: vec4<f32>;
    var param_44: vec4<f32>;
    var param_45: vec4<f32>;
    var lod_4: f32;
    var bl_1: vec3<f32>;
    var lb: f32;
    var lbl: f32;
    var mm: f32;
    var lunaH: f32;
    var d_1: f32;
    var y0_: f32;
    var gap: f32;
    var low: f32;
    var y1_: f32;
    var local_4: f32;
    var w_1: f32;
    var b0_: vec3<f32>;
    var S: vec3<f32>;
    var t_1: f32;
    var edge: f32;
    var withLut: bool;
    var riskX: f32;
    var lin: vec3<f32>;
    var param_46: vec3<f32>;
    var mk: vec4<f32>;
    var lc2_: vec3<f32>;
    var risk: f32;
    var param_47: vec3<f32>;
    var param_48: f32;
    var param_49: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm: f32;
    var hm: f32;
    var pv: f32;
    var cc_1: vec3<f32>;
    var tt: vec3<f32>;
    var param_50: vec3<f32>;
    var param_51: vec3<f32>;
    var param_52: vec3<f32>;
    var param_53: vec3<f32>;
    var param_54: vec3<bool>;
    var ss: vec3<f32>;
    var sc: vec3<f32>;
    var param_55: vec3<f32>;
    var param_56: vec3<f32>;
    var param_57: vec3<f32>;
    var param_58: vec3<f32>;
    var param_59: vec3<bool>;
    var w_2: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var param_60: vec3<f32>;
    var param_61: f32;
    var g0_: f32;
    var satM: f32;
    var k: f32;
    var dk: f32;
    var param_62: vec3<f32>;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: vec2<f32>;
    var param_66: f32;
    var param_67: f32;
    var param_68: f32;
    var hsv: vec3<f32>;
    var param_69: vec3<f32>;
    var sw_1: f32;
    var d_2: vec3<f32>;
    var param_70: f32;
    var param_71: f32;
    var param_72: f32;
    var param_73: f32;
    var param_74: f32;
    var param_75: f32;
    var param_76: f32;
    var param_77: f32;
    var param_78: f32;
    var param_79: f32;
    var param_80: f32;
    var param_81: f32;
    var param_82: f32;
    var param_83: f32;
    var param_84: f32;
    var param_85: f32;
    var param_86: f32;
    var param_87: f32;
    var param_88: f32;
    var param_89: f32;
    var param_90: f32;
    var param_91: f32;
    var param_92: f32;
    var param_93: f32;
    var param_94: f32;
    var param_95: f32;
    var param_96: f32;
    var param_97: f32;
    var param_98: f32;
    var param_99: f32;
    var param_100: f32;
    var param_101: f32;
    var param_102: f32;
    var param_103: f32;
    var param_104: f32;
    var param_105: f32;
    var param_106: f32;
    var param_107: f32;
    var param_108: f32;
    var param_109: f32;
    var param_110: vec3<f32>;
    var q_2: vec3<f32>;
    var lc: vec3<f32>;
    var o_1: vec3<f32>;
    var yo: f32;
    var cc_2: vec3<f32>;
    var co: vec3<f32>;
    var n: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var param_111: vec3<f32>;
    var param_112: f32;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_113: f32;
    var hc3_: vec3<f32>;
    var param_114: f32;
    var mc3_: vec3<f32>;
    var param_115: f32;
    var ct: vec3<f32>;
    var lo: f32;
    var lc_1: f32;
    var cn3_: vec3<f32>;
    var co_1: f32;
    var cn: f32;
    var lq_1: f32;
    var budget: f32;
    var allow: f32;
    var xq: f32;
    var yq: f32;
    var local_5: f32;
    var q_3: vec3<f32>;
    var param_116: f32;
    var param_117: i32;
    var param_118: f32;
    var param_119: i32;
    var param_120: f32;
    var r_1: f32;
    var co_2: vec3<f32>;
    var cf: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_121: vec2<f32>;
    var param_122: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_123: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var ampL: f32;
    var param_127: f32;
    var param_128: f32;
    var param_129: f32;
    var param_130: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_1755_: bool;
    var phi_1862_: bool;
    var phi_1868_: bool;
    var phi_1874_: bool;
    var phi_1891_: bool;
    var phi_1901_: bool;
    var phi_1911_: bool;
    var phi_1921_: bool;
    var phi_2243_: bool;
    var phi_3203_: bool;
    var phi_3211_: bool;

    let _e520 = gl_GlobalInvocationID_1;
    let _e523 = unnamed.TILE;
    gid = (_e520.xy + _e523.xy);
    let _e528 = unnamed_4.B_X.outW;
    let _e531 = unnamed_4.B_X.outH;
    outSize_1 = vec2<f32>(_e528, _e531);
    let _e535 = unnamed_4.B_X.canvasW;
    let _e538 = unnamed_4.B_X.canvasH;
    let _e540 = outSize_1;
    param_36 = _e540;
    param_37 = vec2<f32>(_e535, _e538);
    param_38 = false;
    let _e541 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_36), (&param_37), (&param_38));
    fg = _e541;
    let _e543 = fg.cv;
    cvSize = _e543;
    let _e545 = gid[0u];
    let _e548 = cvSize[0u];
    let _e549 = (f32(_e545) >= _e548);
    phi_1755_ = _e549;
    if !(_e549) {
        let _e552 = gid[1u];
        let _e555 = cvSize[1u];
        phi_1755_ = (f32(_e552) >= _e555);
    }
    let _e558 = phi_1755_;
    if _e558 {
        return;
    }
    let _e559 = textureDimensions(T_src, 0i);
    let _e564 = textureDimensions(T_src, 0i);
    size_2 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e559).x)), f32(bitcast<u32>(vec2<i32>(_e564).y)));
    let _e571 = gid[0u];
    let _e575 = cvSize[0u];
    let _e579 = cvSize[1u];
    let _e582 = gid[1u];
    dO = vec2<f32>(((f32(_e571) + 0.5f) - (0.5f * _e575)), (((0.5f * _e579) - f32(_e582)) - 0.5f));
    let _e587 = dO;
    dU = _e587;
    let _e589 = dU[0u];
    let _e591 = dU[1u];
    dP = vec2<f32>(_e589, -(_e591));
    let _e594 = dP;
    let _e597 = unnamed_4.B_X.offX;
    let _e600 = unnamed_4.B_X.offY;
    dd = (_e594 + vec2<f32>(_e597, _e600));
    let _e603 = size_2;
    let _e607 = unnamed_4.B_X.m0_;
    let _e609 = dd[0u];
    let _e613 = unnamed_4.B_X.m1_;
    let _e615 = dd[1u];
    let _e620 = unnamed_4.B_X.m2_;
    let _e622 = dd[0u];
    let _e626 = unnamed_4.B_X.m3_;
    let _e628 = dd[1u];
    sp = ((_e603 * 0.5f) + vec2<f32>(((_e607 * _e609) + (_e613 * _e615)), ((_e620 * _e622) + (_e626 * _e628))));
    let _e633 = sp;
    let _e634 = size_2;
    uv_4 = (_e633 / _e634);
    let _e636 = dP;
    let _e637 = outSize_1;
    fuv = ((_e636 / _e637) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e642 = fuv[0u];
    let _e643 = (_e642 >= 0f);
    phi_1862_ = _e643;
    if _e643 {
        let _e645 = fuv[0u];
        phi_1862_ = (_e645 <= 1f);
    }
    let _e648 = phi_1862_;
    phi_1868_ = _e648;
    if _e648 {
        let _e650 = fuv[1u];
        phi_1868_ = (_e650 >= 0f);
    }
    let _e653 = phi_1868_;
    phi_1874_ = _e653;
    if _e653 {
        let _e655 = fuv[1u];
        phi_1874_ = (_e655 <= 1f);
    }
    let _e658 = phi_1874_;
    inCrop = _e658;
    let _e659 = size_2;
    ep = (vec2(1.5f) / _e659);
    let _e662 = inCrop;
    let _e663 = !(_e662);
    phi_1891_ = _e663;
    if !(_e663) {
        let _e666 = uv_4[0u];
        let _e668 = ep[0u];
        phi_1891_ = (_e666 < -(_e668));
    }
    let _e672 = phi_1891_;
    phi_1901_ = _e672;
    if !(_e672) {
        let _e675 = uv_4[1u];
        let _e677 = ep[1u];
        phi_1901_ = (_e675 < -(_e677));
    }
    let _e681 = phi_1901_;
    phi_1911_ = _e681;
    if !(_e681) {
        let _e684 = uv_4[0u];
        let _e686 = ep[0u];
        phi_1911_ = (_e684 > (1f + _e686));
    }
    let _e690 = phi_1911_;
    phi_1921_ = _e690;
    if !(_e690) {
        let _e693 = uv_4[1u];
        let _e695 = ep[1u];
        phi_1921_ = (_e693 > (1f + _e695));
    }
    let _e699 = phi_1921_;
    if _e699 {
        bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
        let _e700 = gid;
        let _e703 = unnamed.TILE;
        let _e707 = bgc;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e700) - bitcast<vec2<i32>>(_e703.xy)), _e707);
        return;
    }
    let _e709 = size_2[0u];
    let _e711 = size_2[1u];
    maxdim = max(_e709, _e711);
    let _e713 = uv_4;
    let _e714 = textureSampleLevel(T_src, sLin, _e713, 0f);
    param_41 = _e714;
    let _e715 = srcFix_u0028_vf4_u003b((&param_41));
    wide0_ = _e715.xyz;
    let _e717 = wide0_;
    base = clamp(_e717, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e721 = unnamed_4.B_X.r4_;
    if (_e721 > 0.5f) {
        let _e723 = wide0_;
        let _e724 = base;
        let _e728 = wide0_[0u];
        let _e730 = wide0_[1u];
        let _e732 = wide0_[2u];
        wide = (clamp((_e723 - _e724), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e728, min(_e730, _e732)))));
    }
    pmV = 0f;
    let _e738 = base;
    org = _e738;
    let _e739 = base;
    c_9 = _e739;
    let _e742 = unnamed_1.B_P[6i];
    if (_e742 > 0f) {
        let _e745 = outSize_1[0u];
        let _e747 = outSize_1[1u];
        let _e751 = unnamed_4.B_X.grainScale;
        let _e757 = unnamed_4.B_X.grainScale;
        let _e758 = size_2;
        t = (vec2(max(1f, ((max(_e745, _e747) * _e751) / 1600f))) / (_e758 * _e757));
        let _e762 = uv_4;
        let _e764 = t[0u];
        let _e767 = textureSampleLevel(T_src, sLin, (_e762 + vec2<f32>(_e764, 0f)), 0f);
        param_42 = _e767;
        let _e768 = srcFix_u0028_vf4_u003b((&param_42));
        let _e771 = uv_4;
        let _e773 = t[0u];
        let _e776 = textureSampleLevel(T_src, sLin, (_e771 - vec2<f32>(_e773, 0f)), 0f);
        param_43 = _e776;
        let _e777 = srcFix_u0028_vf4_u003b((&param_43));
        let _e781 = uv_4;
        let _e783 = t[1u];
        let _e786 = textureSampleLevel(T_src, sLin, (_e781 + vec2<f32>(0f, _e783)), 0f);
        param_44 = _e786;
        let _e787 = srcFix_u0028_vf4_u003b((&param_44));
        let _e791 = uv_4;
        let _e793 = t[1u];
        let _e796 = textureSampleLevel(T_src, sLin, (_e791 - vec2<f32>(0f, _e793)), 0f);
        param_45 = _e796;
        let _e797 = srcFix_u0028_vf4_u003b((&param_45));
        bl = ((((clamp(_e768.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e777.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e787.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e797.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e802 = c_9;
        let _e803 = bl;
        let _e807 = unnamed_1.B_P[6i];
        let _e810 = c_9;
        c_9 = (_e810 + (((_e802 - _e803) * _e807) * 2f));
    }
    let _e814 = unnamed_1.B_P[7i];
    if (abs(_e814) > 0.001f) {
        let _e817 = maxdim;
        lod_4 = clamp(log2((_e817 / 120f)), 2f, 9f);
        let _e821 = uv_4;
        let _e822 = lod_4;
        let _e825 = unnamed_4.B_X.blurScale;
        let _e828 = textureSampleLevel(T_blurT, sLin, _e821, max((_e822 - _e825), 0f));
        bl_1 = clamp(_e828.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e831 = c_9;
        lb = dot(_e831, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e833 = bl_1;
        lbl = dot(_e833, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e835 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e835, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e843 = lb;
        let _e844 = lbl;
        let _e848 = unnamed_1.B_P[7i];
        let _e851 = mm;
        let _e853 = c_9;
        c_9 = (_e853 + vec3(((((_e843 - _e844) * _e848) * 1.6f) * _e851)));
    }
    lunaH = 0f;
    let _e858 = unnamed_4.B_X.mnR;
    if (_e858 > 0f) {
        let _e860 = sp;
        let _e863 = unnamed_4.B_X.mnX;
        let _e866 = unnamed_4.B_X.mnY;
        let _e868 = size_2;
        let _e874 = unnamed_4.B_X.mnR;
        let _e875 = maxdim;
        d_1 = (length((_e860 - (vec2<f32>(_e863, _e866) * _e868))) / (_e874 * _e875));
        let _e878 = wide0_;
        y0_ = dot(clamp(_e878, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e881 = d_1;
        let _e884 = unnamed_4.B_X.mnHalo;
        let _e887 = (_e881 < (1.35f + (1.6f * _e884)));
        phi_2243_ = _e887;
        if _e887 {
            let _e888 = y0_;
            let _e891 = unnamed_4.B_X.mnRing;
            phi_2243_ = (_e888 > _e891);
        }
        let _e894 = phi_2243_;
        if _e894 {
            let _e897 = unnamed_4.B_X.mnLow;
            let _e900 = unnamed_4.B_X.mnRing;
            gap = max((_e897 - _e900), 0.001f);
            let _e905 = unnamed_4.B_X.mnT;
            let _e908 = unnamed_4.B_X.mnLow;
            let _e911 = unnamed_4.B_X.mnMid;
            let _e915 = unnamed_4.B_X.mnK;
            let _e920 = unnamed_4.B_X.mnRing;
            let _e921 = gap;
            low = max((_e905 * pow((_e908 / _e911), _e915)), (_e920 + (0.08f * _e921)));
            let _e925 = y0_;
            let _e928 = unnamed_4.B_X.mnLow;
            if (_e925 > _e928) {
                let _e932 = unnamed_4.B_X.mnT;
                let _e933 = y0_;
                let _e936 = unnamed_4.B_X.mnMid;
                let _e940 = unnamed_4.B_X.mnK;
                let _e943 = low;
                local_4 = max((_e932 * pow((_e933 / _e936), _e940)), _e943);
            } else {
                let _e947 = unnamed_4.B_X.mnRing;
                let _e948 = y0_;
                let _e951 = unnamed_4.B_X.mnRing;
                let _e953 = low;
                let _e956 = unnamed_4.B_X.mnRing;
                let _e959 = gap;
                local_4 = (_e947 + (((_e948 - _e951) * (_e953 - _e956)) / _e959));
            }
            let _e962 = local_4;
            y1_ = _e962;
            let _e965 = unnamed_4.B_X.mnHalo;
            let _e968 = d_1;
            let _e973 = unnamed_1.B_P[50i];
            let _e980 = unnamed_1.B_P[23i];
            let _e983 = unnamed_1.B_P[25i];
            w_1 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e965)), _e968)) * (1f - clamp((_e973 * 8f), 0f, 1f))) * (1f - clamp((_e980 * _e983), 0f, 1f)));
            let _e988 = y1_;
            let _e989 = y0_;
            let _e992 = w_1;
            let _e995 = c_9;
            c_9 = (_e995 * (1f + (((_e988 / _e989) - 1f) * _e992)));
            let _e997 = wide0_;
            b0_ = clamp(_e997, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e1001 = unnamed_4.B_X.mnRing;
            let _e1004 = unnamed_4.B_X.mnSkyR;
            let _e1007 = unnamed_4.B_X.mnSkyR;
            let _e1012 = unnamed_4.B_X.mnSkyB;
            let _e1018 = unnamed_4.B_X.mnSkyB;
            S = (vec3<f32>(_e1004, (((1f - (0.2126f * _e1007)) - (0.0722f * _e1012)) / 0.7152f), _e1018) * _e1001);
            let _e1021 = y0_;
            let _e1024 = unnamed_4.B_X.mnRing;
            let _e1026 = gap;
            t_1 = ((_e1021 - _e1024) / _e1026);
            let _e1030 = unnamed_4.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1030 > 0f));
            let _e1033 = S;
            let _e1034 = b0_;
            let _e1035 = S;
            let _e1037 = y1_;
            let _e1040 = unnamed_4.B_X.mnRing;
            let _e1042 = y0_;
            let _e1045 = unnamed_4.B_X.mnRing;
            let _e1050 = b0_;
            let _e1051 = y1_;
            let _e1052 = y0_;
            let _e1056 = w_1;
            let _e1057 = t_1;
            let _e1060 = y0_;
            let _e1063 = unnamed_4.B_X.mnLow;
            let _e1067 = unnamed_4.B_X.mnMid;
            let _e1070 = unnamed_4.B_X.mnLow;
            let _e1072 = gap;
            let _e1079 = edge;
            let _e1081 = edge;
            let _e1082 = d_1;
            let _e1086 = c_9;
            c_9 = (_e1086 + (((_e1033 + ((_e1034 - _e1035) * ((_e1037 - _e1040) / (_e1042 - _e1045)))) - (_e1050 * (_e1051 / _e1052))) * (((_e1056 * smoothstep(0f, 0.3f, _e1057)) * (1f - smoothstep(0f, 1f, ((_e1060 - _e1063) / max((_e1067 - _e1070), (0.35f * _e1072)))))) * smoothstep((_e1079 - 0.11f), _e1081, _e1082))));
            let _e1088 = w_1;
            let _e1091 = unnamed_4.B_X.mnDim;
            let _e1093 = t_1;
            lunaH = ((_e1088 * _e1091) * min(_e1093, 1f));
        }
    }
    let _e1098 = unnamed_4.B_X.lutAmt;
    withLut = (_e1098 > 0f);
    let _e1102 = unnamed_1.B_P[17i];
    let _e1105 = unnamed_1.B_P[19i];
    let _e1109 = unnamed_1.B_P[29i];
    let _e1113 = unnamed_1.B_P[34i];
    let _e1118 = unnamed_1.B_P[26i];
    let _e1122 = unnamed_1.B_P[28i];
    let _e1127 = unnamed_1.B_P[20i];
    let _e1131 = unnamed_1.B_P[22i];
    let _e1136 = unnamed_1.B_P[23i];
    let _e1140 = unnamed_1.B_P[25i];
    riskX = (((((_e1102 * _e1105) + ((0.5f * _e1109) * _e1113)) + ((0.4f * _e1118) * _e1122)) + ((0.3f * _e1127) * _e1131)) + ((0.25f * _e1136) * _e1140));
    let _e1143 = c_9;
    param_46 = _e1143;
    let _e1144 = toLin22_u0028_vf3_u003b((&param_46));
    lin = _e1144;
    let _e1147 = unnamed_1.B_P[0i];
    let _e1149 = lin;
    lin = (_e1149 * exp2(_e1147));
    let _e1153 = unnamed_1.B_P[8i];
    let _e1157 = lin[0u];
    lin[0u] = (_e1157 * (1f + (_e1153 * 0.3f)));
    let _e1162 = unnamed_1.B_P[8i];
    let _e1166 = lin[2u];
    lin[2u] = (_e1166 * (1f - (_e1162 * 0.3f)));
    let _e1171 = unnamed_1.B_P[9i];
    let _e1175 = lin[1u];
    lin[1u] = (_e1175 * (1f - (_e1171 * 0.15f)));
    let _e1180 = unnamed_1.B_P[9i];
    let _e1184 = lin[0u];
    lin[0u] = (_e1184 * (1f + (_e1180 * 0.05f)));
    let _e1189 = unnamed_1.B_P[9i];
    let _e1193 = lin[2u];
    lin[2u] = (_e1193 * (1f + (_e1189 * 0.05f)));
    let _e1196 = uv_4;
    let _e1197 = textureSampleLevel(T_maskT, sLin, _e1196, 0f);
    mk = _e1197;
    let _e1199 = mk[1u];
    let _e1202 = lin;
    lin = (_e1202 * exp2((-2.2f * _e1199)));
    let _e1204 = lin;
    lc2_ = clamp(_e1204, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1206 = lc2_;
    let _e1210 = mk[0u];
    let _e1217 = lc2_;
    let _e1219 = lin;
    lin = (_e1219 + ((vec3(1f) - pow((vec3(1f) - _e1206), vec3((1f + (1.9f * _e1210))))) - _e1217));
    let _e1221 = withLut;
    if !(_e1221) {
    }
    let _e1225 = unnamed_1.B_P[0i];
    let _e1228 = withLut;
    let _e1229 = riskX;
    risk = clamp(((0.35f * max(_e1225, 0f)) + select(_e1229, 0f, _e1228)), 0f, 1f);
    let _e1233 = risk;
    if (_e1233 > 0f) {
        let _e1235 = risk;
        let _e1238 = lin;
        param_47 = _e1238;
        param_48 = (1f - (0.45f * _e1235));
        let _e1239 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_47), (&param_48));
        lin = _e1239;
    }
    let _e1240 = lin;
    param_49 = _e1240;
    let _e1241 = toSrgb22_u0028_vf3_u003b((&param_49));
    c_9 = _e1241;
    let _e1244 = unnamed_1.B_P[4i];
    wp = (1f - (_e1244 * 0.2f));
    let _e1249 = unnamed_1.B_P[5i];
    bp = (-(_e1249) * 0.1f);
    let _e1252 = c_9;
    let _e1253 = bp;
    let _e1256 = wp;
    let _e1257 = bp;
    c_9 = ((_e1252 - vec3(_e1253)) / vec3((_e1256 - _e1257)));
    let _e1261 = c_9;
    l_4 = dot(_e1261, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1263 = l_4;
    sm = pow(clamp((1f - _e1263), 0f, 1f), 2f);
    let _e1267 = l_4;
    hm = pow(clamp(_e1267, 0f, 1f), 2f);
    let _e1272 = unnamed_1.B_P[3i];
    let _e1274 = sm;
    let _e1276 = c_9;
    c_9 = (_e1276 + vec3(((_e1272 * 0.3f) * _e1274)));
    let _e1281 = unnamed_1.B_P[2i];
    let _e1283 = hm;
    let _e1285 = c_9;
    c_9 = (_e1285 + vec3(((_e1281 * 0.3f) * _e1283)));
    let _e1288 = c_9;
    c_9 = max(_e1288, vec3<f32>(0f, 0f, 0f));
    let _e1292 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1292, 0.25f, 0.7f), 0.6f);
    let _e1295 = c_9;
    cc_1 = clamp(_e1295, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1297 = cc_1;
    let _e1299 = pv;
    let _e1302 = cc_1;
    let _e1303 = pv;
    let _e1307 = pv;
    let _e1313 = pv;
    let _e1315 = cc_1;
    param_50 = _e1315;
    param_51 = vec3(_e1313);
    let _e1316 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_50), (&param_51));
    param_52 = vec3<f32>(0f, 0f, 0f);
    param_53 = vec3<f32>(1f, 1f, 1f);
    param_54 = _e1316;
    let _e1317 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_52), (&param_53), (&param_54));
    tt = mix(((_e1297 * 0.5f) / vec3(_e1299)), (vec3(0.5f) + (((_e1302 - vec3(_e1303)) * 0.5f) / vec3((1f - _e1307)))), _e1317);
    let _e1319 = tt;
    let _e1320 = tt;
    let _e1322 = tt;
    ss = ((_e1319 * _e1320) * (vec3(3f) - (_e1322 * 2f)));
    let _e1327 = ss;
    let _e1329 = pv;
    let _e1331 = pv;
    let _e1332 = ss;
    let _e1336 = pv;
    let _e1341 = ss;
    param_55 = _e1341;
    param_56 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1342 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_55), (&param_56));
    param_57 = vec3<f32>(0f, 0f, 0f);
    param_58 = vec3<f32>(1f, 1f, 1f);
    param_59 = _e1342;
    let _e1343 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_57), (&param_58), (&param_59));
    sc = mix(((_e1327 * 2f) * _e1329), (vec3(_e1331) + (((_e1332 - vec3(0.5f)) * 2f) * (1f - _e1336))), _e1343);
    let _e1345 = c_9;
    let _e1346 = sc;
    let _e1349 = unnamed_1.B_P[1i];
    c_9 = mix(_e1345, _e1346, vec3(clamp(_e1349, 0f, 1f)));
    let _e1355 = unnamed_1.B_P[1i];
    if (_e1355 < 0f) {
        let _e1357 = c_9;
        let _e1358 = pv;
        let _e1362 = pv;
        let _e1363 = pv;
        w_2 = (vec3(1f) - clamp((abs((_e1357 - vec3(_e1358))) / vec3(max(_e1362, (1f - _e1363)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e1371 = c_9;
        let _e1372 = pv;
        let _e1376 = unnamed_1.B_P[1i];
        let _e1379 = w_2;
        c_9 = mix(_e1371, vec3(_e1372), (_e1379 * (-(_e1376) * 0.5f)));
    }
    let _e1384 = unnamed_1.B_P[15i];
    if (_e1384 > 0f) {
        let _e1388 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e1388, 0.7f)));
        let _e1392 = c_9;
        let _e1393 = kn;
        over = max((_e1392 - vec3(_e1393)), vec3<f32>(0f, 0f, 0f));
        let _e1397 = c_9;
        let _e1398 = over;
        let _e1400 = kn;
        let _e1402 = over;
        let _e1403 = kn;
        c_9 = ((_e1397 - _e1398) + (tanh((_e1402 / vec3((1f - _e1403)))) * (1f - _e1400)));
    }
    let _e1410 = withLut;
    if !(_e1410) {
        let _e1414 = unnamed_1.B_P[14i];
        if (_e1414 > 0f) {
            let _e1416 = c_9;
            param_60 = _e1416;
            let _e1419 = unnamed_4.B_X.imgBlack;
            param_61 = _e1419;
            let _e1420 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_60), (&param_61));
            c_9 = _e1420;
        }
    }
    let _e1421 = c_9;
    g0_ = dot(_e1421, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1424 = c_9[0u];
    let _e1426 = c_9[1u];
    let _e1428 = c_9[2u];
    let _e1432 = c_9[0u];
    let _e1434 = c_9[1u];
    let _e1436 = c_9[2u];
    satM = (max(_e1424, max(_e1426, _e1428)) - min(_e1432, min(_e1434, _e1436)));
    let _e1442 = unnamed_1.B_P[10i];
    let _e1446 = unnamed_1.B_P[11i];
    let _e1447 = satM;
    k = ((1f + _e1442) * (1f + (_e1446 * (1f - clamp((_e1447 * 1.5f), 0f, 1f)))));
    let _e1454 = k;
    dk = (_e1454 - 1f);
    let _e1456 = dk;
    if (_e1456 > 0f) {
        let _e1458 = g0_;
        let _e1462 = g0_;
        let _e1467 = dk;
        dk = (_e1467 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e1458))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e1462)))));
    }
    let _e1469 = dk;
    k = (1f + _e1469);
    let _e1471 = g0_;
    let _e1473 = c_9;
    let _e1474 = k;
    c_9 = max(mix(vec3(_e1471), _e1473, vec3(_e1474)), vec3<f32>(0f, 0f, 0f));
    let _e1478 = withLut;
    if !(_e1478) {
    }
    let _e1480 = c_9;
    param_62 = _e1480;
    let _e1481 = uv_4;
    param_63 = _e1481;
    let _e1484 = unnamed_4.B_X.skinGain;
    param_64 = _e1484;
    let _e1485 = size_2;
    param_65 = _e1485;
    let _e1488 = unnamed_4.B_X.blurScale;
    param_66 = _e1488;
    let _e1491 = unnamed_4.B_X.r2_;
    param_67 = _e1491;
    param_68 = 0f;
    let _e1492 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67), (&param_68));
    c_9 = _e1492;
    let _e1495 = unnamed_4.B_X.hslAny;
    if (_e1495 > 0.5f) {
        let _e1497 = c_9;
        param_69 = clamp(_e1497, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1499 = rgb2hsv_u0028_vf3_u003b((&param_69));
        hsv = _e1499;
        let _e1501 = hsv[1u];
        sw_1 = smoothstep(0.02f, 0.2f, _e1501);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e1504 = hsv[0u];
        param_70 = _e1504;
        param_71 = 0f;
        let _e1507 = unnamed_1.B_P[90i];
        param_72 = _e1507;
        let _e1510 = unnamed_1.B_P[98i];
        param_73 = _e1510;
        let _e1513 = unnamed_1.B_P[106i];
        param_74 = _e1513;
        let _e1514 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_70), (&param_71), (&param_72), (&param_73), (&param_74));
        let _e1515 = d_2;
        d_2 = (_e1515 + _e1514);
        let _e1518 = hsv[0u];
        param_75 = _e1518;
        param_76 = 30f;
        let _e1521 = unnamed_1.B_P[91i];
        param_77 = _e1521;
        let _e1524 = unnamed_1.B_P[99i];
        param_78 = _e1524;
        let _e1527 = unnamed_1.B_P[107i];
        param_79 = _e1527;
        let _e1528 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_75), (&param_76), (&param_77), (&param_78), (&param_79));
        let _e1529 = d_2;
        d_2 = (_e1529 + _e1528);
        let _e1532 = hsv[0u];
        param_80 = _e1532;
        param_81 = 60f;
        let _e1535 = unnamed_1.B_P[92i];
        param_82 = _e1535;
        let _e1538 = unnamed_1.B_P[100i];
        param_83 = _e1538;
        let _e1541 = unnamed_1.B_P[108i];
        param_84 = _e1541;
        let _e1542 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
        let _e1543 = d_2;
        d_2 = (_e1543 + _e1542);
        let _e1546 = hsv[0u];
        param_85 = _e1546;
        param_86 = 120f;
        let _e1549 = unnamed_1.B_P[93i];
        param_87 = _e1549;
        let _e1552 = unnamed_1.B_P[101i];
        param_88 = _e1552;
        let _e1555 = unnamed_1.B_P[109i];
        param_89 = _e1555;
        let _e1556 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
        let _e1557 = d_2;
        d_2 = (_e1557 + _e1556);
        let _e1560 = hsv[0u];
        param_90 = _e1560;
        param_91 = 180f;
        let _e1563 = unnamed_1.B_P[94i];
        param_92 = _e1563;
        let _e1566 = unnamed_1.B_P[102i];
        param_93 = _e1566;
        let _e1569 = unnamed_1.B_P[110i];
        param_94 = _e1569;
        let _e1570 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_90), (&param_91), (&param_92), (&param_93), (&param_94));
        let _e1571 = d_2;
        d_2 = (_e1571 + _e1570);
        let _e1574 = hsv[0u];
        param_95 = _e1574;
        param_96 = 240f;
        let _e1577 = unnamed_1.B_P[95i];
        param_97 = _e1577;
        let _e1580 = unnamed_1.B_P[103i];
        param_98 = _e1580;
        let _e1583 = unnamed_1.B_P[111i];
        param_99 = _e1583;
        let _e1584 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_95), (&param_96), (&param_97), (&param_98), (&param_99));
        let _e1585 = d_2;
        d_2 = (_e1585 + _e1584);
        let _e1588 = hsv[0u];
        param_100 = _e1588;
        param_101 = 280f;
        let _e1591 = unnamed_1.B_P[96i];
        param_102 = _e1591;
        let _e1594 = unnamed_1.B_P[104i];
        param_103 = _e1594;
        let _e1597 = unnamed_1.B_P[112i];
        param_104 = _e1597;
        let _e1598 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_100), (&param_101), (&param_102), (&param_103), (&param_104));
        let _e1599 = d_2;
        d_2 = (_e1599 + _e1598);
        let _e1602 = hsv[0u];
        param_105 = _e1602;
        param_106 = 320f;
        let _e1605 = unnamed_1.B_P[97i];
        param_107 = _e1605;
        let _e1608 = unnamed_1.B_P[105i];
        param_108 = _e1608;
        let _e1611 = unnamed_1.B_P[113i];
        param_109 = _e1611;
        let _e1612 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_105), (&param_106), (&param_107), (&param_108), (&param_109));
        let _e1613 = d_2;
        d_2 = (_e1613 + _e1612);
        let _e1616 = hsv[0u];
        let _e1618 = d_2[0u];
        let _e1619 = sw_1;
        hsv[0u] = fract((_e1616 + (((_e1618 * _e1619) * 30f) / 360f)));
        let _e1627 = hsv[1u];
        let _e1629 = d_2[1u];
        let _e1630 = sw_1;
        hsv[1u] = clamp((_e1627 * (1f + (_e1629 * _e1630))), 0f, 1f);
        let _e1637 = hsv[2u];
        let _e1639 = d_2[2u];
        let _e1640 = sw_1;
        hsv[2u] = clamp((_e1637 * (1f + ((_e1639 * _e1640) * 0.5f))), 0f, 1f);
        let _e1647 = hsv;
        param_110 = _e1647;
        let _e1648 = hsv2rgb_u0028_vf3_u003b((&param_110));
        c_9 = _e1648;
    }
    let _e1649 = withLut;
    if _e1649 {
        let _e1650 = c_9;
        q_2 = ((clamp(_e1650, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1655 = q_2;
        let _e1656 = textureSampleLevel(T_lut, sLin, _e1655, 0f);
        lc = _e1656.xyz;
        let _e1658 = c_9;
        let _e1659 = lc;
        let _e1660 = c_9;
        let _e1664 = unnamed_4.B_X.lutAmt;
        o_1 = (_e1658 + ((_e1659 - _e1660) * _e1664));
        let _e1669 = unnamed_4.B_X.lutAmt;
        if (_e1669 > 1f) {
            let _e1671 = o_1;
            yo = dot(_e1671, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1673 = c_9;
            let _e1674 = c_9;
            cc_2 = (_e1673 - vec3(dot(_e1674, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1678 = o_1;
            let _e1679 = yo;
            co = (_e1678 - vec3(_e1679));
            let _e1682 = cc_2;
            n = length(_e1682);
            let _e1684 = n;
            if (_e1684 > 0.00001f) {
                let _e1686 = cc_2;
                let _e1687 = n;
                u_1 = (_e1686 / vec3(_e1687));
                let _e1690 = lc;
                let _e1691 = lc;
                let _e1695 = u_1;
                pf = min(dot((_e1690 - vec3(dot(_e1691, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1695), 0f);
                let _e1698 = co;
                let _e1699 = u_1;
                po = dot(_e1698, _e1699);
                let _e1701 = po;
                let _e1702 = pf;
                if (_e1701 < _e1702) {
                    let _e1704 = pf;
                    let _e1705 = po;
                    let _e1707 = u_1;
                    let _e1709 = co;
                    co = (_e1709 + (_e1707 * (_e1704 - _e1705)));
                }
            }
            let _e1711 = yo;
            let _e1712 = co;
            o_1 = (vec3(_e1711) + _e1712);
        }
        let _e1715 = o_1;
        c_9 = clamp(_e1715, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1719 = unnamed_1.B_P[14i];
        if (_e1719 > 0f) {
            let _e1721 = c_9;
            param_111 = _e1721;
            let _e1724 = unnamed_4.B_X.imgBlack;
            param_112 = _e1724;
            let _e1725 = fadeUp_u0028_vf3_u003b_f1_u003b((&param_111), (&param_112));
            c_9 = _e1725;
        }
    }
    let _e1728 = unnamed_1.B_P[75i];
    let _e1729 = (_e1728 > 0f);
    phi_3203_ = _e1729;
    if !(_e1729) {
        let _e1733 = unnamed_1.B_P[77i];
        phi_3203_ = (_e1733 > 0f);
    }
    let _e1736 = phi_3203_;
    phi_3211_ = _e1736;
    if !(_e1736) {
        let _e1740 = unnamed_1.B_P[79i];
        phi_3211_ = (_e1740 > 0f);
    }
    let _e1743 = phi_3211_;
    if _e1743 {
        let _e1744 = c_9;
        c_9 = max(_e1744, vec3<f32>(0f, 0f, 0f));
        let _e1746 = c_9;
        lq = dot(clamp(_e1746, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1749 = lq;
        shM = pow(clamp((1f - _e1749), 0f, 1f), 1.4f);
        let _e1753 = lq;
        hiM = pow(clamp(_e1753, 0f, 1f), 1.4f);
        let _e1756 = lq;
        mdM = (1f - abs(((2f * _e1756) - 1f)));
        let _e1761 = mdM;
        let _e1762 = mdM;
        let _e1764 = mdM;
        mdM = ((_e1761 * _e1762) * (3f - (2f * _e1764)));
        let _e1770 = unnamed_1.B_P[74i];
        param_113 = (_e1770 / 360f);
        let _e1772 = hue2rgb_u0028_f1_u003b((&param_113));
        sc3_ = _e1772;
        let _e1775 = unnamed_1.B_P[76i];
        param_114 = (_e1775 / 360f);
        let _e1777 = hue2rgb_u0028_f1_u003b((&param_114));
        hc3_ = _e1777;
        let _e1780 = unnamed_1.B_P[78i];
        param_115 = (_e1780 / 360f);
        let _e1782 = hue2rgb_u0028_f1_u003b((&param_115));
        mc3_ = _e1782;
        let _e1783 = c_9;
        let _e1784 = sc3_;
        let _e1789 = unnamed_1.B_P[75i];
        let _e1791 = shM;
        let _e1798 = hc3_;
        let _e1803 = unnamed_1.B_P[77i];
        let _e1805 = hiM;
        let _e1812 = mc3_;
        let _e1817 = unnamed_1.B_P[79i];
        let _e1819 = mdM;
        ct = (((_e1783 * (vec3(1f) + ((_e1784 - vec3(1f)) * min(((_e1789 * 0.9f) * _e1791), 1f)))) * (vec3(1f) + ((_e1798 - vec3(1f)) * min(((_e1803 * 0.4f) * _e1805), 1f)))) * (vec3(1f) + ((_e1812 - vec3(1f)) * min(((_e1817 * 0.7f) * _e1819), 1f))));
        let _e1826 = ct;
        let _e1827 = c_9;
        let _e1829 = ct;
        c_9 = (_e1826 * min((dot(_e1827, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e1829, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e1837 = unnamed_4.B_X.capOn;
    if (_e1837 > 0.5f) {
        let _e1839 = org;
        lo = dot(_e1839, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1841 = c_9;
        lc_1 = dot(_e1841, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1843 = c_9;
        let _e1844 = lc_1;
        cn3_ = (_e1843 - vec3(_e1844));
        let _e1847 = org;
        let _e1848 = lo;
        co_1 = length((_e1847 - vec3(_e1848)));
        let _e1852 = cn3_;
        cn = length(_e1852);
        let _e1854 = cn;
        if (_e1854 > 0.0001f) {
            let _e1856 = lc_1;
            lq_1 = clamp(_e1856, 0f, 1f);
            let _e1858 = lq_1;
            let _e1861 = lq_1;
            let _e1867 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e1858)) * clamp((_e1861 / 0.4f), 0.2f, 1f)) * _e1867);
            let _e1869 = co_1;
            let _e1872 = unnamed_4.B_X.capY;
            let _e1874 = budget;
            allow = ((_e1869 * _e1872) + _e1874);
            let _e1876 = cn;
            let _e1877 = allow;
            xq = (_e1876 / _e1877);
            let _e1879 = xq;
            if (_e1879 < 0.7f) {
                let _e1881 = xq;
                local_5 = _e1881;
            } else {
                let _e1882 = xq;
                local_5 = (0.7f + (0.3f * tanh(((_e1882 - 0.7f) / 0.3f))));
            }
            let _e1888 = local_5;
            yq = _e1888;
            let _e1889 = lc_1;
            let _e1890 = cn3_;
            let _e1891 = yq;
            let _e1892 = allow;
            let _e1894 = cn;
            c_9 = (vec3(_e1889) + (_e1890 * ((_e1891 * _e1892) / _e1894)));
        }
    }
    let _e1901 = unnamed_4.B_X.curveOn;
    if (_e1901 > 0.5f) {
        let _e1903 = c_9;
        q_3 = clamp(_e1903, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1906 = q_3[0u];
        param_116 = _e1906;
        let _e1907 = tbl_u0028_f1_u003b((&param_116));
        param_117 = 256i;
        let _e1909 = q_3[1u];
        param_118 = _e1909;
        let _e1910 = tbl_1_u0028_i1_u003b_f1_u003b((&param_117), (&param_118));
        param_119 = 512i;
        let _e1912 = q_3[2u];
        param_120 = _e1912;
        let _e1913 = tbl_1_u0028_i1_u003b_f1_u003b((&param_119), (&param_120));
        c_9 = vec3<f32>(_e1907, _e1910, _e1913);
    }
    let _e1915 = fuv;
    r_1 = (length((_e1915 - vec2(0.5f))) * 1.4142f);
    let _e1922 = unnamed_1.B_P[16i];
    let _e1924 = r_1;
    let _e1928 = c_9;
    c_9 = (_e1928 * (1f + ((_e1922 * 0.8f) * smoothstep(0.25f, 1f, _e1924))));
    let _e1932 = unnamed_4.B_X.r4_;
    if (_e1932 > 0.5f) {
        let _e1934 = org;
        let _e1935 = org;
        co_2 = (_e1934 - vec3(dot(_e1935, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1939 = c_9;
        cf = clamp(_e1939, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1941 = cf;
        let _e1943 = cf;
        cf = (_e1943 - vec3(dot(_e1941, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1946 = cf;
        let _e1947 = co_2;
        let _e1949 = co_2;
        let _e1950 = co_2;
        keep = clamp((dot(_e1946, _e1947) / max(dot(_e1949, _e1950), 0.0001f)), 0f, 1f);
        let _e1955 = keep;
        let _e1959 = unnamed_1.B_P[23i];
        let _e1962 = unnamed_1.B_P[25i];
        let _e1967 = wide;
        wide = (_e1967 * ((_e1955 * 1f) * (1f - clamp((_e1959 * _e1962), 0f, 1f))));
    }
    let _e1971 = unnamed_1.B_P[40i];
    if (_e1971 > 0f) {
        let _e1973 = c_9;
        cg = clamp(_e1973, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1975 = cg;
        lum = dot(_e1975, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1977 = dU;
        let _e1978 = outSize_1;
        let _e1983 = unnamed_4.B_X.grainScale;
        posFull = ((_e1977 + (_e1978 * 0.5f)) * _e1983);
        let _e1985 = posFull;
        param_121 = (_e1985 / vec2(1024f));
        let _e1990 = unnamed_4.B_X.grainLod;
        param_122 = _e1990;
        let _e1991 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_121), (&param_122));
        gt = _e1991;
        let _e1993 = gt[0u];
        g3_ = vec3(_e1993);
        let _e1997 = unnamed_1.B_P[43i];
        if (_e1997 > 0f) {
            let _e2001 = unnamed_1.B_P[43i];
            let _e2005 = gt[0u];
            let _e2010 = unnamed_1.B_P[43i];
            let _e2012 = gt;
            g3_ = ((vec3(_e2005) * sqrt((1f - _e2001))) + (_e2012.yzw * sqrt(_e2010)));
        }
        let _e2016 = lum;
        param_123 = _e2016;
        let _e2017 = grainCurve_u0028_f1_u003b((&param_123));
        let _e2020 = cg[0u];
        param_124 = _e2020;
        let _e2021 = grainCurve_u0028_f1_u003b((&param_124));
        let _e2023 = cg[1u];
        param_125 = _e2023;
        let _e2024 = grainCurve_u0028_f1_u003b((&param_125));
        let _e2026 = cg[2u];
        param_126 = _e2026;
        let _e2027 = grainCurve_u0028_f1_u003b((&param_126));
        curve = mix(vec3(_e2017), vec3<f32>(_e2021, _e2024, _e2027), vec3(0.85f));
        let _e2033 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e2033 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2037 = g3_;
        let _e2038 = curve;
        let _e2042 = unnamed_1.B_P[40i];
        let _e2044 = ampL;
        let _e2048 = unnamed_4.B_X.grainGain;
        let _e2050 = lum;
        param_127 = _e2050;
        let _e2053 = unnamed_1.B_P[47i];
        param_128 = _e2053;
        let _e2056 = unnamed_1.B_P[48i];
        param_129 = _e2056;
        let _e2059 = unnamed_1.B_P[49i];
        param_130 = _e2059;
        let _e2060 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_127), (&param_128), (&param_129), (&param_130));
        let _e2063 = c_9;
        c_9 = (_e2063 + ((_e2037 * _e2038) * ((((_e2042 * 0.117f) * _e2044) * _e2048) * _e2060)));
    }
    let _e2065 = c_9;
    res = clamp(_e2065, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2067 = frL;
    frC = clamp(_e2067.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2070 = wide;
    let _e2071 = res;
    res = (_e2071 + _e2070);
    let _e2073 = gid;
    let _e2076 = unnamed.TILE;
    let _e2080 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2073) - bitcast<vec2<i32>>(_e2076.xy)), vec4<f32>(_e2080.x, _e2080.y, _e2080.z, 1f));
    return;
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_7: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e314 = (*a_7);
    let _e315 = (*b_4);
    return (_e314 <= _e315);
}

fn s2l_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo_1: vec3<f32>;
    var hi: vec3<f32>;
    var param_131: vec3<f32>;
    var param_132: vec3<f32>;
    var param_133: vec3<f32>;
    var param_134: vec3<f32>;
    var param_135: vec3<bool>;

    let _e320 = (*c_10);
    lo_1 = (_e320 / vec3(12.92f));
    let _e323 = (*c_10);
    hi = pow(((max(_e323, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e330 = (*c_10);
    param_131 = _e330;
    param_132 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e331 = c_le_u0028_vf3_u003b_vf3_u003b((&param_131), (&param_132));
    let _e332 = hi;
    param_133 = _e332;
    let _e333 = lo_1;
    param_134 = _e333;
    param_135 = _e331;
    let _e334 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_133), (&param_134), (&param_135));
    return _e334;
}

fn s2lx_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_136: vec3<f32>;

    let _e314 = (*c_11);
    let _e316 = (*c_11);
    param_136 = abs(_e316);
    let _e318 = s2l_u0028_vf3_u003b((&param_136));
    return (sign(_e314) * _e318);
}

fn l2s1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var local_6: f32;

    let _e314 = (*v_2);
    if (_e314 <= 0.0031308f) {
        let _e316 = (*v_2);
        local_6 = (_e316 * 12.92f);
    } else {
        let _e318 = (*v_2);
        local_6 = ((1.055f * pow(_e318, 0.41666666f)) - 0.055f);
    }
    let _e322 = local_6;
    return _e322;
}

fn srgb2p3_u0028_vf3_u003b(c_12: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_137: vec3<f32>;
    var p_3: vec3<f32>;
    var param_138: f32;
    var param_139: f32;
    var param_140: f32;

    let _e319 = (*c_12);
    param_137 = _e319;
    let _e320 = s2lx_u0028_vf3_u003b((&param_137));
    l_5 = _e320;
    let _e321 = l_5;
    let _e323 = l_5;
    let _e325 = l_5;
    p_3 = vec3<f32>(dot(_e321, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e323, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e325, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e329 = p_3[0u];
    param_138 = clamp(_e329, 0f, 1f);
    let _e331 = l2s1_u0028_f1_u003b((&param_138));
    let _e333 = p_3[1u];
    param_139 = clamp(_e333, 0f, 1f);
    let _e335 = l2s1_u0028_f1_u003b((&param_139));
    let _e337 = p_3[2u];
    param_140 = clamp(_e337, 0f, 1f);
    let _e339 = l2s1_u0028_f1_u003b((&param_140));
    return vec3<f32>(_e331, _e335, _e339);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
