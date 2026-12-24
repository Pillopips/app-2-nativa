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

fn tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b(l: ptr<function, f32>, gs: ptr<function, f32>, gm: ptr<function, f32>, gh: ptr<function, f32>) -> f32 {
    var ws: f32;
    var wh: f32;
    var wm: f32;

    let _e318 = (*l);
    ws = (1f - smoothstep(0.08f, 0.45f, _e318));
    let _e321 = (*l);
    wh = smoothstep(0.55f, 0.9f, _e321);
    let _e323 = ws;
    let _e325 = wh;
    wm = max(((1f - _e323) - _e325), 0f);
    let _e328 = (*gs);
    let _e329 = ws;
    let _e331 = (*gm);
    let _e332 = wm;
    let _e335 = (*gh);
    let _e336 = wh;
    return (((_e328 * _e329) + (_e331 * _e332)) + (_e335 * _e336));
}

fn grainCurve_u0028_f1_u003b(l_1: ptr<function, f32>) -> f32 {
    var x: f32;
    var i: i32;

    let _e314 = (*l_1);
    x = (clamp(_e314, 0f, 1f) * 32f);
    let _e317 = x;
    i = i32(min(floor(_e317), 31f));
    let _e321 = i;
    let _e324 = unnamed_3.GN[_e321];
    let _e325 = i;
    let _e329 = unnamed_3.GN[(_e325 + 1i)];
    let _e330 = x;
    let _e331 = i;
    return mix(_e324, _e329, (_e330 - f32(_e331)));
}

fn select_u0028_vf2_u003b_vf2_u003b_vb2_u003b(a: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>, c: ptr<function, vec2<bool>>) -> vec2<f32> {
    let _e314 = (*a);
    let _e315 = (*b);
    let _e316 = (*c);
    return select(_e314, _e315, _e316);
}

fn c_ge_u0028_vf2_u003b_vf2_u003b(a_1: ptr<function, vec2<f32>>, b_1: ptr<function, vec2<f32>>) -> vec2<bool> {
    let _e313 = (*a_1);
    let _e314 = (*b_1);
    return (_e313 >= _e314);
}

fn grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, cell: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    var f: vec2<f32>;
    var h: vec4<f32>;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: vec2<bool>;

    let _e321 = (*uv);
    let _e322 = (*cell);
    f = (_e321 - _e322);
    let _e324 = (*cell);
    let _e326 = (*cell);
    let _e328 = (*cell);
    let _e330 = (*cell);
    h = fract((sin(vec4<f32>(dot(_e324, vec2<f32>(127.1f, 311.7f)), dot(_e326, vec2<f32>(269.5f, 183.3f)), dot(_e328, vec2<f32>(419.2f, 371.9f)), dot(_e330, vec2<f32>(83.7f, 229.1f)))) * 43758.547f));
    let _e336 = f;
    let _e337 = f;
    let _e340 = h;
    param = _e340.xy;
    param_1 = vec2<f32>(0.5f, 0.5f);
    let _e342 = c_ge_u0028_vf2_u003b_vf2_u003b((&param), (&param_1));
    param_2 = vec2<f32>(0f, 0f);
    param_3 = vec2<f32>(1f, 1f);
    param_4 = _e342;
    let _e343 = select_u0028_vf2_u003b_vf2_u003b_vb2_u003b((&param_2), (&param_3), (&param_4));
    let _e345 = h;
    f = (mix(_e336, (vec2(1f) - _e337), _e343) + _e345.zw);
    let _e348 = f;
    let _e349 = (*lod);
    let _e350 = textureSampleLevel(T_grainT, sGrain, _e348, _e349);
    return _e350;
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

    let _e338 = (*uv_1);
    cell_1 = floor(_e338);
    let _e340 = (*uv_1);
    let _e341 = cell_1;
    f_1 = (_e340 - _e341);
    nb = vec2<f32>(0f, 0f);
    w1_ = vec2<f32>(0f, 0f);
    let _e344 = f_1[0u];
    if (_e344 < 0.07f) {
        nb[0u] = -1f;
        let _e348 = f_1[0u];
        w1_[0u] = (0.5f * (1f - (_e348 / 0.07f)));
    } else {
        let _e354 = f_1[0u];
        if (_e354 > 0.93f) {
            nb[0u] = 1f;
            let _e358 = f_1[0u];
            w1_[0u] = (0.5f * (1f - ((1f - _e358) / 0.07f)));
        }
    }
    let _e365 = f_1[1u];
    if (_e365 < 0.07f) {
        nb[1u] = -1f;
        let _e369 = f_1[1u];
        w1_[1u] = (0.5f * (1f - (_e369 / 0.07f)));
    } else {
        let _e375 = f_1[1u];
        if (_e375 > 0.93f) {
            nb[1u] = 1f;
            let _e379 = f_1[1u];
            w1_[1u] = (0.5f * (1f - ((1f - _e379) / 0.07f)));
        }
    }
    let _e385 = w1_;
    let _e386 = w1_;
    let _e388 = w1_;
    w1_ = ((_e385 * _e386) * (vec2(3f) - (_e388 * 2f)));
    let _e394 = w1_[0u];
    let _e396 = w1_[1u];
    if ((_e394 + _e396) == 0f) {
        let _e399 = (*uv_1);
        param_5 = _e399;
        let _e400 = cell_1;
        param_6 = _e400;
        let _e401 = (*lod_1);
        param_7 = _e401;
        let _e402 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
        return _e402;
    }
    let _e403 = w1_;
    w0_ = (vec2(1f) - _e403);
    let _e407 = w0_[0u];
    let _e409 = w0_[1u];
    wa = (_e407 * _e409);
    let _e412 = w1_[0u];
    let _e414 = w0_[1u];
    wb = (_e412 * _e414);
    let _e417 = w0_[0u];
    let _e419 = w1_[1u];
    wc = (_e417 * _e419);
    let _e422 = w1_[0u];
    let _e424 = w1_[1u];
    wd = (_e422 * _e424);
    let _e426 = wa;
    let _e427 = (*uv_1);
    param_8 = _e427;
    let _e428 = cell_1;
    param_9 = _e428;
    let _e429 = (*lod_1);
    param_10 = _e429;
    let _e430 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    r = (_e430 * _e426);
    let _e432 = wb;
    if (_e432 > 0f) {
        let _e434 = wb;
        let _e435 = cell_1;
        let _e437 = nb[0u];
        let _e440 = (*uv_1);
        param_11 = _e440;
        param_12 = (_e435 + vec2<f32>(_e437, 0f));
        let _e441 = (*lod_1);
        param_13 = _e441;
        let _e442 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        let _e444 = r;
        r = (_e444 + (_e442 * _e434));
    }
    let _e446 = wc;
    if (_e446 > 0f) {
        let _e448 = wc;
        let _e449 = cell_1;
        let _e451 = nb[1u];
        let _e454 = (*uv_1);
        param_14 = _e454;
        param_15 = (_e449 + vec2<f32>(0f, _e451));
        let _e455 = (*lod_1);
        param_16 = _e455;
        let _e456 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e458 = r;
        r = (_e458 + (_e456 * _e448));
    }
    let _e460 = wd;
    if (_e460 > 0f) {
        let _e462 = wd;
        let _e463 = cell_1;
        let _e464 = nb;
        let _e466 = (*uv_1);
        param_17 = _e466;
        param_18 = (_e463 + _e464);
        let _e467 = (*lod_1);
        param_19 = _e467;
        let _e468 = grainCell_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
        let _e470 = r;
        r = (_e470 + (_e468 * _e462));
    }
    let _e472 = r;
    let _e473 = wa;
    let _e474 = wa;
    let _e476 = wb;
    let _e477 = wb;
    let _e480 = wc;
    let _e481 = wc;
    let _e484 = wd;
    let _e485 = wd;
    return (_e472 * inverseSqrt(((((_e473 * _e474) + (_e476 * _e477)) + (_e480 * _e481)) + (_e484 * _e485))));
}

fn tbl_1_u0028_i1_u003b_f1_u003b(_ix_T: ptr<function, i32>, v: ptr<function, f32>) -> f32 {
    var x_1: f32;
    var i_1: i32;

    let _e315 = (*v);
    x_1 = (clamp(_e315, 0f, 1f) * 255f);
    let _e318 = x_1;
    i_1 = i32(min(floor(_e318), 254f));
    let _e322 = (*_ix_T);
    let _e323 = i_1;
    let _e327 = unnamed_2.B_CRV[(_e322 + _e323)];
    let _e328 = (*_ix_T);
    let _e329 = i_1;
    let _e334 = unnamed_2.B_CRV[(_e328 + (_e329 + 1i))];
    let _e335 = x_1;
    let _e336 = i_1;
    return mix(_e327, _e334, (_e335 - f32(_e336)));
}

fn tbl_u0028_f1_u003b(v_1: ptr<function, f32>) -> f32 {
    var x_2: f32;
    var i_2: i32;

    let _e314 = (*v_1);
    x_2 = (clamp(_e314, 0f, 1f) * 255f);
    let _e317 = x_2;
    i_2 = i32(min(floor(_e317), 254f));
    let _e321 = i_2;
    let _e324 = unnamed_2.B_CRV[_e321];
    let _e325 = i_2;
    let _e329 = unnamed_2.B_CRV[(_e325 + 1i)];
    let _e330 = x_2;
    let _e331 = i_2;
    return mix(_e324, _e329, (_e330 - f32(_e331)));
}

fn hsv2rgb_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var K: vec4<f32>;
    var p: vec3<f32>;

    K = vec4<f32>(1f, 0.6666667f, 0.33333334f, 3f);
    let _e315 = (*c_1)[0u];
    let _e317 = K;
    let _e323 = K[3u];
    p = abs(((fract((vec3(_e315) + _e317.xyz)) * 6f) - vec3(_e323)));
    let _e328 = (*c_1)[2u];
    let _e330 = K[0u];
    let _e332 = p;
    let _e334 = K[0u];
    let _e339 = (*c_1)[1u];
    return (mix(vec3(_e330), clamp((_e332 - vec3(_e334)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e339)) * _e328);
}

fn hueDist_u0028_f1_u003b_f1_u003b(h_1: ptr<function, f32>, center: ptr<function, f32>) -> f32 {
    var a_2: f32;
    var m: f32;

    let _e315 = (*h_1);
    let _e317 = (*center);
    a_2 = (((_e315 * 360f) - _e317) + 180f);
    let _e320 = a_2;
    let _e321 = a_2;
    m = (_e320 - (360f * floor((_e321 / 360f))));
    let _e326 = m;
    return abs((_e326 - 180f));
}

fn hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(hue: ptr<function, f32>, cen: ptr<function, f32>, dh: ptr<function, f32>, ds: ptr<function, f32>, dl: ptr<function, f32>) -> vec3<f32> {
    var w: f32;
    var param_20: f32;
    var param_21: f32;

    let _e319 = (*hue);
    param_20 = _e319;
    let _e320 = (*cen);
    param_21 = _e320;
    let _e321 = hueDist_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    w = max((1f - (_e321 / 40f)), 0f);
    let _e325 = w;
    let _e326 = w;
    let _e328 = w;
    w = ((_e325 * _e326) * (3f - (2f * _e328)));
    let _e332 = w;
    let _e333 = (*dh);
    let _e334 = (*ds);
    let _e335 = (*dl);
    return (vec3<f32>(_e333, _e334, _e335) * _e332);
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
    let _e320 = (*c_2)[1u];
    let _e322 = (*c_2)[2u];
    if (_e320 >= _e322) {
        let _e325 = (*c_2)[1u];
        let _e327 = (*c_2)[2u];
        let _e329 = K_1[0u];
        let _e331 = K_1[1u];
        local = vec4<f32>(_e325, _e327, _e329, _e331);
    } else {
        let _e334 = (*c_2)[2u];
        let _e336 = (*c_2)[1u];
        let _e338 = K_1[3u];
        let _e340 = K_1[2u];
        local = vec4<f32>(_e334, _e336, _e338, _e340);
    }
    let _e342 = local;
    p_1 = _e342;
    let _e344 = (*c_2)[0u];
    let _e346 = p_1[0u];
    if (_e344 >= _e346) {
        let _e349 = (*c_2)[0u];
        let _e351 = p_1[1u];
        let _e353 = p_1[2u];
        let _e355 = p_1[0u];
        local_1 = vec4<f32>(_e349, _e351, _e353, _e355);
    } else {
        let _e358 = p_1[0u];
        let _e360 = p_1[1u];
        let _e362 = p_1[3u];
        let _e364 = (*c_2)[0u];
        local_1 = vec4<f32>(_e358, _e360, _e362, _e364);
    }
    let _e366 = local_1;
    q = _e366;
    let _e368 = q[0u];
    let _e370 = q[3u];
    let _e372 = q[1u];
    d = (_e368 - min(_e370, _e372));
    e = 0.0000000001f;
    let _e376 = q[2u];
    let _e378 = q[3u];
    let _e380 = q[1u];
    let _e382 = d;
    let _e384 = e;
    let _e389 = d;
    let _e391 = q[0u];
    let _e392 = e;
    let _e396 = q[0u];
    return vec3<f32>(abs((_e376 + ((_e378 - _e380) / ((6f * _e382) + _e384)))), (_e389 / (_e391 + _e392)), _e396);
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

    let _e325 = (*rgbIn);
    rgb = clamp(_e325, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e327 = rgb;
    y = dot(_e327, vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e330 = rgb[2u];
    let _e331 = y;
    let _e335 = rgb[0u];
    let _e336 = y;
    cc = vec2<f32>(((_e330 - _e331) * 0.564f), ((_e335 - _e336) * 0.713f));
    let _e340 = cc;
    let _e342 = (*skinRange);
    q_1 = ((_e340 - vec2<f32>(-0.095f, 0.095f)) / (vec2<f32>(0.06f, 0.056f) * (0.6f + _e342)));
    let _e346 = q_1;
    e_1 = (1f - smoothstep(0.75f, 1.25f, length(_e346)));
    let _e351 = rgb[0u];
    let _e353 = rgb[1u];
    let _e355 = rgb[2u];
    mx = max(_e351, max(_e353, _e355));
    let _e359 = rgb[0u];
    let _e361 = rgb[1u];
    let _e363 = rgb[2u];
    mn = min(_e359, min(_e361, _e363));
    let _e366 = mx;
    let _e367 = mn;
    let _e369 = mx;
    sat = ((_e366 - _e367) / max(_e369, 0.001f));
    let _e372 = sat;
    let _e374 = sat;
    sw = (smoothstep(0.14f, 0.26f, _e372) * (1f - smoothstep(0.52f, 0.7f, _e374)));
    let _e379 = rgb[1u];
    let _e381 = rgb[2u];
    let _e384 = rgb[0u];
    let _e386 = rgb[2u];
    hr = ((_e379 - _e381) / max((_e384 - _e386), 0.001f));
    let _e390 = hr;
    let _e392 = hr;
    hw = (smoothstep(0.1f, 0.2f, _e390) * (1f - smoothstep(0.52f, 0.66f, _e392)));
    let _e397 = rgb[0u];
    let _e399 = rgb[1u];
    let _e403 = rgb[1u];
    let _e405 = rgb[2u];
    ord = (smoothstep(-0.01f, 0.03f, (_e397 - _e399)) * smoothstep(-0.01f, 0.04f, (_e403 - _e405)));
    let _e409 = e_1;
    let _e410 = sw;
    let _e412 = hw;
    let _e414 = ord;
    return (((_e409 * _e410) * _e412) * _e414);
}

fn blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b(uv_2: ptr<function, vec2<f32>>, lod_2: ptr<function, f32>, size: ptr<function, vec2<f32>>, blurScale: ptr<function, f32>) -> vec3<f32> {
    var o: vec2<f32>;
    var l_2: f32;
    var z: vec3<f32>;
    var u: vec3<f32>;
    var s: vec3<f32>;

    let _e320 = (*lod_2);
    let _e323 = (*size);
    o = (vec2((exp2(_e320) * 0.6f)) / _e323);
    let _e326 = (*lod_2);
    let _e327 = (*blurScale);
    l_2 = max((_e326 - _e327), 0f);
    z = vec3<f32>(0f, 0f, 0f);
    u = vec3<f32>(1f, 1f, 1f);
    let _e330 = (*uv_2);
    let _e331 = l_2;
    let _e332 = textureSampleLevel(T_blurT, sLin, _e330, _e331);
    let _e334 = z;
    let _e335 = u;
    s = (clamp(_e332.xyz, _e334, _e335) * 0.4f);
    let _e338 = (*uv_2);
    let _e340 = o[0u];
    let _e343 = l_2;
    let _e344 = textureSampleLevel(T_blurT, sLin, (_e338 + vec2<f32>(_e340, 0f)), _e343);
    let _e346 = z;
    let _e347 = u;
    let _e350 = s;
    s = (_e350 + (clamp(_e344.xyz, _e346, _e347) * 0.15f));
    let _e352 = (*uv_2);
    let _e354 = o[0u];
    let _e357 = l_2;
    let _e358 = textureSampleLevel(T_blurT, sLin, (_e352 - vec2<f32>(_e354, 0f)), _e357);
    let _e360 = z;
    let _e361 = u;
    let _e364 = s;
    s = (_e364 + (clamp(_e358.xyz, _e360, _e361) * 0.15f));
    let _e366 = (*uv_2);
    let _e368 = o[1u];
    let _e371 = l_2;
    let _e372 = textureSampleLevel(T_blurT, sLin, (_e366 + vec2<f32>(0f, _e368)), _e371);
    let _e374 = z;
    let _e375 = u;
    let _e378 = s;
    s = (_e378 + (clamp(_e372.xyz, _e374, _e375) * 0.15f));
    let _e380 = (*uv_2);
    let _e382 = o[1u];
    let _e385 = l_2;
    let _e386 = textureSampleLevel(T_blurT, sLin, (_e380 - vec2<f32>(0f, _e382)), _e385);
    let _e388 = z;
    let _e389 = u;
    let _e392 = s;
    s = (_e392 + (clamp(_e386.xyz, _e388, _e389) * 0.15f));
    let _e394 = s;
    return _e394;
}

fn skinMask_u0028_vf3_u003b_f1_u003b(rgb_1: ptr<function, vec3<f32>>, skinRange_1: ptr<function, f32>) -> f32 {
    var y_1: f32;
    var param_22: vec3<f32>;
    var param_23: f32;

    let _e316 = (*rgb_1);
    y_1 = dot(clamp(_e316, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.299f, 0.587f, 0.114f));
    let _e319 = (*rgb_1);
    param_22 = _e319;
    let _e320 = (*skinRange_1);
    param_23 = _e320;
    let _e321 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_22), (&param_23));
    let _e322 = y_1;
    let _e325 = y_1;
    return ((_e321 * smoothstep(0.07f, 0.2f, _e322)) * (1f - smoothstep(0.93f, 1f, _e325)));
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
    var phi_951_: bool;

    let _e339 = unnamed_1.B_P[12i];
    let _e341 = (abs(_e339) > 0.001f);
    phi_951_ = _e341;
    if _e341 {
        let _e342 = (*skinGain);
        let _e344 = (*skinReg);
        phi_951_ = ((_e342 > 0f) || (_e344 > 0.5f));
    }
    let _e348 = phi_951_;
    if !(_e348) {
        let _e350 = (*c_3);
        return _e350;
    }
    let _e353 = unnamed_1.B_P[13i];
    rng = _e353;
    let _e354 = (*c_3);
    param_24 = _e354;
    let _e355 = rng;
    param_25 = _e355;
    let _e356 = skinMask_u0028_vf3_u003b_f1_u003b((&param_24), (&param_25));
    sk = _e356;
    let _e357 = (*skinReg);
    if (_e357 > 0.5f) {
        let _e359 = (*regMask);
        let _e361 = sk;
        sk = (_e361 * smoothstep(0.08f, 0.55f, _e359));
    } else {
        let _e363 = (*skinGain);
        let _e364 = sk;
        sk = (_e364 * _e363);
    }
    let _e366 = sk;
    let _e368 = (*skinReg);
    if ((_e366 > 0f) && (_e368 < 0.5f)) {
        let _e372 = (*size_1)[0u];
        let _e374 = (*size_1)[1u];
        lod_3 = clamp(log2((max(_e372, _e374) * 0.008f)), 2f, 8f);
        let _e379 = (*uv_3);
        param_26 = _e379;
        let _e380 = lod_3;
        param_27 = _e380;
        let _e381 = (*size_1);
        param_28 = _e381;
        let _e382 = (*blurScale_1);
        param_29 = _e382;
        let _e383 = blurAt_u0028_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b((&param_26), (&param_27), (&param_28), (&param_29));
        param_30 = _e383;
        let _e384 = rng;
        param_31 = _e384;
        let _e385 = skinChroma_u0028_vf3_u003b_f1_u003b((&param_30), (&param_31));
        let _e387 = sk;
        sk = (_e387 * smoothstep(0.03f, 0.4f, _e385));
    }
    let _e389 = sk;
    if (_e389 > 0f) {
        let _e391 = (*c_3);
        yy = dot(_e391, vec3<f32>(0.299f, 0.587f, 0.114f));
        let _e393 = (*c_3);
        I = dot(_e393, vec3<f32>(0.596f, -0.274f, -0.322f));
        let _e395 = (*c_3);
        Q = dot(_e395, vec3<f32>(0.211f, -0.523f, 0.312f));
        let _e399 = unnamed_1.B_P[12i];
        let _e402 = sk;
        ang = ((-(_e399) * 0.32f) * _e402);
        let _e404 = ang;
        ca = cos(_e404);
        let _e406 = ang;
        sa = sin(_e406);
        let _e408 = I;
        let _e409 = ca;
        let _e411 = Q;
        let _e412 = sa;
        I2_ = ((_e408 * _e409) - (_e411 * _e412));
        let _e415 = I;
        let _e416 = sa;
        let _e418 = Q;
        let _e419 = ca;
        Q2_ = ((_e415 * _e416) + (_e418 * _e419));
        let _e422 = yy;
        let _e423 = I2_;
        let _e426 = Q2_;
        let _e429 = yy;
        let _e430 = I2_;
        let _e433 = Q2_;
        let _e436 = yy;
        let _e437 = I2_;
        let _e440 = Q2_;
        (*c_3) = max(vec3<f32>(((_e422 + (0.956f * _e423)) + (0.621f * _e426)), ((_e429 - (0.272f * _e430)) - (0.647f * _e433)), ((_e436 - (1.106f * _e437)) + (1.703f * _e440))), vec3<f32>(0f, 0f, 0f));
    }
    let _e445 = (*c_3);
    return _e445;
}

fn hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p_2: vec3<f32>;

    let _e313 = (*h_2);
    p_2 = (abs(((fract((vec3(_e313) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e323 = p_2;
    return clamp(_e323, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a_3: ptr<function, vec3<f32>>, b_2: ptr<function, vec3<f32>>, c_4: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e314 = (*a_3);
    let _e315 = (*b_2);
    let _e316 = (*c_4);
    return select(_e314, _e315, _e316);
}

fn c_ge_u0028_vf3_u003b_vf3_u003b(a_4: ptr<function, vec3<f32>>, b_3: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e313 = (*a_4);
    let _e314 = (*b_3);
    return (_e313 >= _e314);
}

fn toSrgb22_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e312 = (*c_5);
    return pow(max(_e312, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn highlightCompress_u0028_vf3_u003b_f1_u003b(x_3: ptr<function, vec3<f32>>, knee: ptr<function, f32>) -> vec3<f32> {
    var m_1: f32;
    var a_5: f32;
    var m2_: f32;
    var y_2: vec3<f32>;

    let _e318 = (*x_3)[0u];
    let _e320 = (*x_3)[1u];
    let _e322 = (*x_3)[2u];
    m_1 = max(_e318, max(_e320, _e322));
    let _e325 = m_1;
    let _e326 = (*knee);
    if (_e325 <= _e326) {
        let _e328 = (*x_3);
        return _e328;
    }
    let _e329 = (*knee);
    a_5 = max((1f - _e329), 0.001f);
    let _e332 = (*knee);
    let _e333 = a_5;
    let _e334 = m_1;
    let _e335 = (*knee);
    let _e337 = a_5;
    m2_ = (_e332 + (_e333 * tanh(((_e334 - _e335) / _e337))));
    let _e342 = (*x_3);
    let _e343 = m2_;
    let _e344 = m_1;
    y_2 = (_e342 * (_e343 / _e344));
    let _e347 = y_2;
    let _e348 = m2_;
    let _e350 = m_1;
    return mix(_e347, vec3(_e348), vec3(smoothstep(1f, 2.2f, _e350)));
}

fn toLin22_u0028_vf3_u003b(c_6: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e312 = (*c_6);
    return pow(max(_e312, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn srcFix_u0028_vf4_u003b(c_7: ptr<function, vec4<f32>>) -> vec4<f32> {
    var a_6: vec3<f32>;
    var l_3: vec3<f32>;
    var s_1: vec3<f32>;

    let _e317 = unnamed.FULL[2u];
    if (_e317 == 0u) {
        let _e319 = (*c_7);
        return _e319;
    }
    let _e320 = (*c_7);
    a_6 = abs(_e320.xyz);
    let _e323 = (*c_7);
    let _e326 = a_6;
    let _e332 = a_6;
    let _e335 = a_6;
    l_3 = (sign(_e323.xyz) * select(pow(((_e326 + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f)), (_e332 / vec3(12.92f)), (_e335 <= vec3<f32>(0.04045f, 0.04045f, 0.04045f))));
    let _e339 = l_3;
    let _e341 = l_3;
    let _e343 = l_3;
    s_1 = vec3<f32>(dot(_e339, vec3<f32>(1.2249401f, -0.2249404f, 0f)), dot(_e341, vec3<f32>(-0.0420569f, 1.0420572f, 0f)), dot(_e343, vec3<f32>(-0.0196376f, -0.0786361f, 1.0982735f)));
    let _e346 = s_1;
    a_6 = abs(_e346);
    let _e348 = s_1;
    let _e350 = a_6;
    let _e355 = a_6;
    let _e357 = a_6;
    let _e360 = (sign(_e348) * select(((pow(_e350, vec3<f32>(0.41666666f, 0.41666666f, 0.41666666f)) * 1.055f) - vec3(0.055f)), (_e355 * 12.92f), (_e357 <= vec3<f32>(0.0031308f, 0.0031308f, 0.0031308f))));
    let _e362 = (*c_7)[3u];
    return vec4<f32>(_e360.x, _e360.y, _e360.z, _e362);
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st: ptr<function, i32>, T: ptr<function, f32>, pt: ptr<function, bool>) -> vec3<f32> {
    var m_2: vec3<f32>;

    m_2 = vec3<f32>(1f, 1f, 1f);
    let _e315 = (*st);
    if (_e315 == 2i) {
        m_2 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e317 = (*st);
        if (_e317 == 3i) {
            m_2 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e319 = (*st);
            if (_e319 == 4i) {
                m_2 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e321 = (*st);
                if (_e321 == 5i) {
                    m_2 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e323 = (*st);
                    if (_e323 == 6i) {
                        m_2 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e325 = (*st);
                        if (_e325 == 7i) {
                            m_2 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e327 = (*st);
                            if (_e327 == 9i) {
                                let _e329 = (*pt);
                                m_2 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e329));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e332 = m_2;
    let _e333 = (*T);
    return (_e332 * _e333);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_32: i32;
    var param_33: f32;
    var param_34: bool;
    var scx: f32;
    var scy: f32;
    var local_2: f32;
    var phi_371_: bool;
    var phi_441_: bool;

    let _e323 = (*enabled);
    phi_371_ = _e323;
    if _e323 {
        let _e326 = unnamed_1.B_P[80i];
        phi_371_ = (_e326 > 0.5f);
    }
    let _e329 = phi_371_;
    g.on = _e329;
    g.st = 0i;
    g.T = 0f;
    g.cen = vec2<f32>(0f, 0f);
    g.hp = vec2<f32>(0f, 0f);
    g.sc = 1f;
    let _e336 = (*outSize);
    g.cv = _e336;
    let _e339 = g.on;
    if !(_e339) {
        let _e341 = g;
        return _e341;
    }
    let _e344 = unnamed_1.B_P[82i];
    eq = (_e344 > 0.5f);
    let _e348 = unnamed_1.B_P[80i];
    g.st = i32((_e348 + 0.5f));
    let _e353 = (*outSize)[0u];
    let _e355 = (*outSize)[1u];
    let _e359 = unnamed_1.B_P[81i];
    g.T = (min(_e353, _e355) * (0.012f + (0.2f * _e359)));
    let _e365 = (*outSize)[1u];
    let _e367 = (*outSize)[0u];
    let _e370 = g.st;
    param_32 = _e370;
    let _e372 = g.T;
    param_33 = _e372;
    param_34 = (_e365 > _e367);
    let _e373 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_32), (&param_33), (&param_34));
    mg = _e373;
    let _e374 = eq;
    if _e374 {
        let _e375 = (*canvasSize);
        g.cv = _e375;
        let _e378 = (*canvasSize)[0u];
        let _e379 = (_e378 < 0.5f);
        phi_441_ = _e379;
        if !(_e379) {
            let _e382 = (*canvasSize)[1u];
            phi_441_ = (_e382 < 0.5f);
        }
        let _e385 = phi_441_;
        if _e385 {
            let _e387 = (*outSize)[0u];
            let _e389 = mg[0u];
            let _e393 = (*outSize)[1u];
            let _e395 = mg[1u];
            let _e398 = mg[2u];
            g.cv = floor((vec2<f32>((_e387 + (2f * _e389)), ((_e393 + _e395) + _e398)) + vec2(0.5f)));
        }
    }
    let _e406 = (*outSize)[0u];
    let _e408 = mg[0u];
    let _e412 = (*outSize)[0u];
    scx = ((_e406 - (2f * _e408)) / _e412);
    let _e415 = (*outSize)[1u];
    let _e417 = mg[1u];
    let _e420 = mg[2u];
    let _e423 = (*outSize)[1u];
    scy = (((_e415 - _e417) - _e420) / _e423);
    let _e425 = eq;
    if _e425 {
        local_2 = 1f;
    } else {
        let _e426 = scx;
        let _e427 = scy;
        local_2 = max(min(_e426, _e427), 0.05f);
    }
    let _e430 = local_2;
    g.sc = _e430;
    let _e433 = mg[2u];
    let _e435 = mg[1u];
    g.cen = vec2<f32>(0f, ((_e433 - _e435) * 0.5f));
    let _e440 = (*outSize);
    let _e443 = g.sc;
    g.hp = ((_e440 * 0.5f) * _e443);
    let _e446 = g;
    return _e446;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_1: vec2<f32>;
    var fg: FrameGeo;
    var param_35: vec2<f32>;
    var param_36: vec2<f32>;
    var param_37: bool;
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
    var param_38: vec3<f32>;
    var param_39: vec3<f32>;
    var maxdim: f32;
    var wide0_: vec3<f32>;
    var param_40: vec4<f32>;
    var base: vec3<f32>;
    var wide: vec3<f32>;
    var pmV: f32;
    var org: vec3<f32>;
    var c_8: vec3<f32>;
    var t: vec2<f32>;
    var bl: vec3<f32>;
    var param_41: vec4<f32>;
    var param_42: vec4<f32>;
    var param_43: vec4<f32>;
    var param_44: vec4<f32>;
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
    var q_2: vec3<f32>;
    var lc: vec3<f32>;
    var o_1: vec3<f32>;
    var yo: f32;
    var cc_1: vec3<f32>;
    var co: vec3<f32>;
    var n: f32;
    var u_1: vec3<f32>;
    var pf: f32;
    var po: f32;
    var lin: vec3<f32>;
    var param_45: vec3<f32>;
    var risk: f32;
    var param_46: vec3<f32>;
    var param_47: f32;
    var param_48: vec3<f32>;
    var wp: f32;
    var bp: f32;
    var l_4: f32;
    var sm: f32;
    var hm: f32;
    var pv: f32;
    var cc_2: vec3<f32>;
    var tt: vec3<f32>;
    var param_49: vec3<f32>;
    var param_50: vec3<f32>;
    var param_51: vec3<f32>;
    var param_52: vec3<f32>;
    var param_53: vec3<bool>;
    var ss: vec3<f32>;
    var sc: vec3<f32>;
    var param_54: vec3<f32>;
    var param_55: vec3<f32>;
    var param_56: vec3<f32>;
    var param_57: vec3<f32>;
    var param_58: vec3<bool>;
    var w_2: vec3<f32>;
    var kn: f32;
    var over: vec3<f32>;
    var fd: f32;
    var fog: vec3<f32>;
    var param_59: f32;
    var g0_: f32;
    var satM: f32;
    var k: f32;
    var dk: f32;
    var param_60: vec3<f32>;
    var param_61: vec2<f32>;
    var param_62: f32;
    var param_63: vec2<f32>;
    var param_64: f32;
    var param_65: f32;
    var param_66: f32;
    var hsv: vec3<f32>;
    var param_67: vec3<f32>;
    var sw_1: f32;
    var d_2: vec3<f32>;
    var param_68: f32;
    var param_69: f32;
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
    var param_108: vec3<f32>;
    var lq: f32;
    var shM: f32;
    var hiM: f32;
    var mdM: f32;
    var sc3_: vec3<f32>;
    var param_109: f32;
    var hc3_: vec3<f32>;
    var param_110: f32;
    var mc3_: vec3<f32>;
    var param_111: f32;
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
    var param_112: f32;
    var param_113: i32;
    var param_114: f32;
    var param_115: i32;
    var param_116: f32;
    var r_1: f32;
    var co_2: vec3<f32>;
    var cf: vec3<f32>;
    var keep: f32;
    var cg: vec3<f32>;
    var lum: f32;
    var posFull: vec2<f32>;
    var gt: vec4<f32>;
    var param_117: vec2<f32>;
    var param_118: f32;
    var g3_: vec3<f32>;
    var curve: vec3<f32>;
    var param_119: f32;
    var param_120: f32;
    var param_121: f32;
    var param_122: f32;
    var ampL: f32;
    var param_123: f32;
    var param_124: f32;
    var param_125: f32;
    var param_126: f32;
    var res: vec3<f32>;
    var frC: vec3<f32>;
    var phi_1704_: bool;
    var phi_1811_: bool;
    var phi_1817_: bool;
    var phi_1823_: bool;
    var phi_1840_: bool;
    var phi_1850_: bool;
    var phi_1860_: bool;
    var phi_1870_: bool;
    var phi_2192_: bool;
    var phi_3131_: bool;
    var phi_3139_: bool;

    let _e514 = gl_GlobalInvocationID_1;
    let _e517 = unnamed.TILE;
    gid = (_e514.xy + _e517.xy);
    let _e522 = unnamed_4.B_X.outW;
    let _e525 = unnamed_4.B_X.outH;
    outSize_1 = vec2<f32>(_e522, _e525);
    let _e529 = unnamed_4.B_X.canvasW;
    let _e532 = unnamed_4.B_X.canvasH;
    let _e534 = outSize_1;
    param_35 = _e534;
    param_36 = vec2<f32>(_e529, _e532);
    param_37 = false;
    let _e535 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_35), (&param_36), (&param_37));
    fg = _e535;
    let _e537 = fg.cv;
    cvSize = _e537;
    let _e539 = gid[0u];
    let _e542 = cvSize[0u];
    let _e543 = (f32(_e539) >= _e542);
    phi_1704_ = _e543;
    if !(_e543) {
        let _e546 = gid[1u];
        let _e549 = cvSize[1u];
        phi_1704_ = (f32(_e546) >= _e549);
    }
    let _e552 = phi_1704_;
    if _e552 {
        return;
    }
    let _e553 = textureDimensions(T_src, 0i);
    let _e558 = textureDimensions(T_src, 0i);
    size_2 = vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e553).x)), f32(bitcast<u32>(vec2<i32>(_e558).y)));
    let _e565 = gid[0u];
    let _e569 = cvSize[0u];
    let _e573 = cvSize[1u];
    let _e576 = gid[1u];
    dO = vec2<f32>(((f32(_e565) + 0.5f) - (0.5f * _e569)), (((0.5f * _e573) - f32(_e576)) - 0.5f));
    let _e581 = dO;
    dU = _e581;
    let _e583 = dU[0u];
    let _e585 = dU[1u];
    dP = vec2<f32>(_e583, -(_e585));
    let _e588 = dP;
    let _e591 = unnamed_4.B_X.offX;
    let _e594 = unnamed_4.B_X.offY;
    dd = (_e588 + vec2<f32>(_e591, _e594));
    let _e597 = size_2;
    let _e601 = unnamed_4.B_X.m0_;
    let _e603 = dd[0u];
    let _e607 = unnamed_4.B_X.m1_;
    let _e609 = dd[1u];
    let _e614 = unnamed_4.B_X.m2_;
    let _e616 = dd[0u];
    let _e620 = unnamed_4.B_X.m3_;
    let _e622 = dd[1u];
    sp = ((_e597 * 0.5f) + vec2<f32>(((_e601 * _e603) + (_e607 * _e609)), ((_e614 * _e616) + (_e620 * _e622))));
    let _e627 = sp;
    let _e628 = size_2;
    uv_4 = (_e627 / _e628);
    let _e630 = dP;
    let _e631 = outSize_1;
    fuv = ((_e630 / _e631) + vec2(0.5f));
    frL = vec4<f32>(0f, 0f, 0f, 0f);
    let _e636 = fuv[0u];
    let _e637 = (_e636 >= 0f);
    phi_1811_ = _e637;
    if _e637 {
        let _e639 = fuv[0u];
        phi_1811_ = (_e639 <= 1f);
    }
    let _e642 = phi_1811_;
    phi_1817_ = _e642;
    if _e642 {
        let _e644 = fuv[1u];
        phi_1817_ = (_e644 >= 0f);
    }
    let _e647 = phi_1817_;
    phi_1823_ = _e647;
    if _e647 {
        let _e649 = fuv[1u];
        phi_1823_ = (_e649 <= 1f);
    }
    let _e652 = phi_1823_;
    inCrop = _e652;
    let _e653 = size_2;
    ep = (vec2(1.5f) / _e653);
    let _e656 = inCrop;
    let _e657 = !(_e656);
    phi_1840_ = _e657;
    if !(_e657) {
        let _e660 = uv_4[0u];
        let _e662 = ep[0u];
        phi_1840_ = (_e660 < -(_e662));
    }
    let _e666 = phi_1840_;
    phi_1850_ = _e666;
    if !(_e666) {
        let _e669 = uv_4[1u];
        let _e671 = ep[1u];
        phi_1850_ = (_e669 < -(_e671));
    }
    let _e675 = phi_1850_;
    phi_1860_ = _e675;
    if !(_e675) {
        let _e678 = uv_4[0u];
        let _e680 = ep[0u];
        phi_1860_ = (_e678 > (1f + _e680));
    }
    let _e684 = phi_1860_;
    phi_1870_ = _e684;
    if !(_e684) {
        let _e687 = uv_4[1u];
        let _e689 = ep[1u];
        phi_1870_ = (_e687 > (1f + _e689));
    }
    let _e693 = phi_1870_;
    if _e693 {
        bgc = vec4<f32>(0.06f, 0.06f, 0.07f, 1f);
        let _e694 = gid;
        let _e697 = unnamed.TILE;
        let _e701 = bgc;
        textureStore(T_outSDR, (bitcast<vec2<i32>>(_e694) - bitcast<vec2<i32>>(_e697.xy)), _e701);
        return;
    }
    let _e703 = size_2[0u];
    let _e705 = size_2[1u];
    maxdim = max(_e703, _e705);
    let _e707 = uv_4;
    let _e708 = textureSampleLevel(T_src, sLin, _e707, 0f);
    param_40 = _e708;
    let _e709 = srcFix_u0028_vf4_u003b((&param_40));
    wide0_ = _e709.xyz;
    let _e711 = wide0_;
    base = clamp(_e711, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    wide = vec3<f32>(0f, 0f, 0f);
    let _e715 = unnamed_4.B_X.r4_;
    if (_e715 > 0.5f) {
        let _e717 = wide0_;
        let _e718 = base;
        let _e722 = wide0_[0u];
        let _e724 = wide0_[1u];
        let _e726 = wide0_[2u];
        wide = (clamp((_e717 - _e718), vec3<f32>(-0.55f, -0.55f, -0.55f), vec3<f32>(0.12f, 0.12f, 0.12f)) * (1f - smoothstep(0.6f, 0.95f, min(_e722, min(_e724, _e726)))));
    }
    pmV = 0f;
    let _e732 = base;
    org = _e732;
    let _e733 = base;
    c_8 = _e733;
    let _e736 = unnamed_1.B_P[6i];
    if (_e736 > 0f) {
        let _e739 = outSize_1[0u];
        let _e741 = outSize_1[1u];
        let _e745 = unnamed_4.B_X.grainScale;
        let _e751 = unnamed_4.B_X.grainScale;
        let _e752 = size_2;
        t = (vec2(max(1f, ((max(_e739, _e741) * _e745) / 1600f))) / (_e752 * _e751));
        let _e756 = uv_4;
        let _e758 = t[0u];
        let _e761 = textureSampleLevel(T_src, sLin, (_e756 + vec2<f32>(_e758, 0f)), 0f);
        param_41 = _e761;
        let _e762 = srcFix_u0028_vf4_u003b((&param_41));
        let _e765 = uv_4;
        let _e767 = t[0u];
        let _e770 = textureSampleLevel(T_src, sLin, (_e765 - vec2<f32>(_e767, 0f)), 0f);
        param_42 = _e770;
        let _e771 = srcFix_u0028_vf4_u003b((&param_42));
        let _e775 = uv_4;
        let _e777 = t[1u];
        let _e780 = textureSampleLevel(T_src, sLin, (_e775 + vec2<f32>(0f, _e777)), 0f);
        param_43 = _e780;
        let _e781 = srcFix_u0028_vf4_u003b((&param_43));
        let _e785 = uv_4;
        let _e787 = t[1u];
        let _e790 = textureSampleLevel(T_src, sLin, (_e785 - vec2<f32>(0f, _e787)), 0f);
        param_44 = _e790;
        let _e791 = srcFix_u0028_vf4_u003b((&param_44));
        bl = ((((clamp(_e762.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) + clamp(_e771.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e781.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) + clamp(_e791.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f))) * 0.25f);
        let _e796 = c_8;
        let _e797 = bl;
        let _e801 = unnamed_1.B_P[6i];
        let _e804 = c_8;
        c_8 = (_e804 + (((_e796 - _e797) * _e801) * 2f));
    }
    let _e808 = unnamed_1.B_P[7i];
    if (abs(_e808) > 0.001f) {
        let _e811 = maxdim;
        lod_4 = clamp(log2((_e811 / 120f)), 2f, 9f);
        let _e815 = uv_4;
        let _e816 = lod_4;
        let _e819 = unnamed_4.B_X.blurScale;
        let _e822 = textureSampleLevel(T_blurT, sLin, _e815, max((_e816 - _e819), 0f));
        bl_1 = clamp(_e822.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e825 = c_8;
        lb = dot(_e825, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e827 = bl_1;
        lbl = dot(_e827, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e829 = lb;
        mm = (1f - (pow(abs(((2f * clamp(_e829, 0f, 1f)) - 1f)), 2f) * 0.7f));
        let _e837 = lb;
        let _e838 = lbl;
        let _e842 = unnamed_1.B_P[7i];
        let _e845 = mm;
        let _e847 = c_8;
        c_8 = (_e847 + vec3(((((_e837 - _e838) * _e842) * 1.6f) * _e845)));
    }
    lunaH = 0f;
    let _e852 = unnamed_4.B_X.mnR;
    if (_e852 > 0f) {
        let _e854 = sp;
        let _e857 = unnamed_4.B_X.mnX;
        let _e860 = unnamed_4.B_X.mnY;
        let _e862 = size_2;
        let _e868 = unnamed_4.B_X.mnR;
        let _e869 = maxdim;
        d_1 = (length((_e854 - (vec2<f32>(_e857, _e860) * _e862))) / (_e868 * _e869));
        let _e872 = wide0_;
        y0_ = dot(clamp(_e872, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e875 = d_1;
        let _e878 = unnamed_4.B_X.mnHalo;
        let _e881 = (_e875 < (1.35f + (1.6f * _e878)));
        phi_2192_ = _e881;
        if _e881 {
            let _e882 = y0_;
            let _e885 = unnamed_4.B_X.mnRing;
            phi_2192_ = (_e882 > _e885);
        }
        let _e888 = phi_2192_;
        if _e888 {
            let _e891 = unnamed_4.B_X.mnLow;
            let _e894 = unnamed_4.B_X.mnRing;
            gap = max((_e891 - _e894), 0.001f);
            let _e899 = unnamed_4.B_X.mnT;
            let _e902 = unnamed_4.B_X.mnLow;
            let _e905 = unnamed_4.B_X.mnMid;
            let _e909 = unnamed_4.B_X.mnK;
            let _e914 = unnamed_4.B_X.mnRing;
            let _e915 = gap;
            low = max((_e899 * pow((_e902 / _e905), _e909)), (_e914 + (0.08f * _e915)));
            let _e919 = y0_;
            let _e922 = unnamed_4.B_X.mnLow;
            if (_e919 > _e922) {
                let _e926 = unnamed_4.B_X.mnT;
                let _e927 = y0_;
                let _e930 = unnamed_4.B_X.mnMid;
                let _e934 = unnamed_4.B_X.mnK;
                let _e937 = low;
                local_4 = max((_e926 * pow((_e927 / _e930), _e934)), _e937);
            } else {
                let _e941 = unnamed_4.B_X.mnRing;
                let _e942 = y0_;
                let _e945 = unnamed_4.B_X.mnRing;
                let _e947 = low;
                let _e950 = unnamed_4.B_X.mnRing;
                let _e953 = gap;
                local_4 = (_e941 + (((_e942 - _e945) * (_e947 - _e950)) / _e953));
            }
            let _e956 = local_4;
            y1_ = _e956;
            let _e959 = unnamed_4.B_X.mnHalo;
            let _e962 = d_1;
            let _e967 = unnamed_1.B_P[50i];
            let _e974 = unnamed_1.B_P[23i];
            let _e977 = unnamed_1.B_P[25i];
            w_1 = (((1f - smoothstep(1.08f, (1.35f + (1.6f * _e959)), _e962)) * (1f - clamp((_e967 * 8f), 0f, 1f))) * (1f - clamp((_e974 * _e977), 0f, 1f)));
            let _e982 = y1_;
            let _e983 = y0_;
            let _e986 = w_1;
            let _e989 = c_8;
            c_8 = (_e989 * (1f + (((_e982 / _e983) - 1f) * _e986)));
            let _e991 = wide0_;
            b0_ = clamp(_e991, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e995 = unnamed_4.B_X.mnRing;
            let _e998 = unnamed_4.B_X.mnSkyR;
            let _e1001 = unnamed_4.B_X.mnSkyR;
            let _e1006 = unnamed_4.B_X.mnSkyB;
            let _e1012 = unnamed_4.B_X.mnSkyB;
            S = (vec3<f32>(_e998, (((1f - (0.2126f * _e1001)) - (0.0722f * _e1006)) / 0.7152f), _e1012) * _e995);
            let _e1015 = y0_;
            let _e1018 = unnamed_4.B_X.mnRing;
            let _e1020 = gap;
            t_1 = ((_e1015 - _e1018) / _e1020);
            let _e1024 = unnamed_4.B_X.mnHalo;
            edge = select(0.97f, 0.85f, (_e1024 > 0f));
            let _e1027 = S;
            let _e1028 = b0_;
            let _e1029 = S;
            let _e1031 = y1_;
            let _e1034 = unnamed_4.B_X.mnRing;
            let _e1036 = y0_;
            let _e1039 = unnamed_4.B_X.mnRing;
            let _e1044 = b0_;
            let _e1045 = y1_;
            let _e1046 = y0_;
            let _e1050 = w_1;
            let _e1051 = t_1;
            let _e1054 = y0_;
            let _e1057 = unnamed_4.B_X.mnLow;
            let _e1061 = unnamed_4.B_X.mnMid;
            let _e1064 = unnamed_4.B_X.mnLow;
            let _e1066 = gap;
            let _e1073 = edge;
            let _e1075 = edge;
            let _e1076 = d_1;
            let _e1080 = c_8;
            c_8 = (_e1080 + (((_e1027 + ((_e1028 - _e1029) * ((_e1031 - _e1034) / (_e1036 - _e1039)))) - (_e1044 * (_e1045 / _e1046))) * (((_e1050 * smoothstep(0f, 0.3f, _e1051)) * (1f - smoothstep(0f, 1f, ((_e1054 - _e1057) / max((_e1061 - _e1064), (0.35f * _e1066)))))) * smoothstep((_e1073 - 0.11f), _e1075, _e1076))));
            let _e1082 = w_1;
            let _e1085 = unnamed_4.B_X.mnDim;
            let _e1087 = t_1;
            lunaH = ((_e1082 * _e1085) * min(_e1087, 1f));
        }
    }
    let _e1092 = unnamed_4.B_X.lutAmt;
    if (_e1092 > 0f) {
        let _e1094 = c_8;
        q_2 = ((clamp(_e1094, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)) * 0.96f) + vec3(0.02f));
        let _e1099 = q_2;
        let _e1100 = textureSampleLevel(T_lut, sLin, _e1099, 0f);
        lc = _e1100.xyz;
        let _e1102 = c_8;
        let _e1103 = lc;
        let _e1104 = c_8;
        let _e1108 = unnamed_4.B_X.lutAmt;
        o_1 = (_e1102 + ((_e1103 - _e1104) * _e1108));
        let _e1113 = unnamed_4.B_X.lutAmt;
        if (_e1113 > 1f) {
            let _e1115 = o_1;
            yo = dot(_e1115, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
            let _e1117 = c_8;
            let _e1118 = c_8;
            cc_1 = (_e1117 - vec3(dot(_e1118, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
            let _e1122 = o_1;
            let _e1123 = yo;
            co = (_e1122 - vec3(_e1123));
            let _e1126 = cc_1;
            n = length(_e1126);
            let _e1128 = n;
            if (_e1128 > 0.00001f) {
                let _e1130 = cc_1;
                let _e1131 = n;
                u_1 = (_e1130 / vec3(_e1131));
                let _e1134 = lc;
                let _e1135 = lc;
                let _e1139 = u_1;
                pf = min(dot((_e1134 - vec3(dot(_e1135, vec3<f32>(0.2126f, 0.7152f, 0.0722f)))), _e1139), 0f);
                let _e1142 = co;
                let _e1143 = u_1;
                po = dot(_e1142, _e1143);
                let _e1145 = po;
                let _e1146 = pf;
                if (_e1145 < _e1146) {
                    let _e1148 = pf;
                    let _e1149 = po;
                    let _e1151 = u_1;
                    let _e1153 = co;
                    co = (_e1153 + (_e1151 * (_e1148 - _e1149)));
                }
            }
            let _e1155 = yo;
            let _e1156 = co;
            o_1 = (vec3(_e1155) + _e1156);
        }
        let _e1159 = o_1;
        c_8 = clamp(_e1159, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    }
    let _e1161 = c_8;
    param_45 = _e1161;
    let _e1162 = toLin22_u0028_vf3_u003b((&param_45));
    lin = _e1162;
    let _e1165 = unnamed_1.B_P[0i];
    let _e1167 = lin;
    lin = (_e1167 * exp2(_e1165));
    let _e1171 = unnamed_1.B_P[8i];
    let _e1175 = lin[0u];
    lin[0u] = (_e1175 * (1f + (_e1171 * 0.3f)));
    let _e1180 = unnamed_1.B_P[8i];
    let _e1184 = lin[2u];
    lin[2u] = (_e1184 * (1f - (_e1180 * 0.3f)));
    let _e1189 = unnamed_1.B_P[9i];
    let _e1193 = lin[1u];
    lin[1u] = (_e1193 * (1f - (_e1189 * 0.15f)));
    let _e1198 = unnamed_1.B_P[9i];
    let _e1202 = lin[0u];
    lin[0u] = (_e1202 * (1f + (_e1198 * 0.05f)));
    let _e1207 = unnamed_1.B_P[9i];
    let _e1211 = lin[2u];
    lin[2u] = (_e1211 * (1f + (_e1207 * 0.05f)));
    let _e1216 = unnamed_1.B_P[17i];
    let _e1219 = unnamed_1.B_P[19i];
    let _e1223 = unnamed_1.B_P[0i];
    let _e1229 = unnamed_1.B_P[29i];
    let _e1233 = unnamed_1.B_P[34i];
    let _e1238 = unnamed_1.B_P[26i];
    let _e1242 = unnamed_1.B_P[28i];
    let _e1247 = unnamed_1.B_P[20i];
    let _e1251 = unnamed_1.B_P[22i];
    let _e1256 = unnamed_1.B_P[23i];
    let _e1260 = unnamed_1.B_P[25i];
    risk = clamp(((((((_e1216 * _e1219) + (0.35f * max(_e1223, 0f))) + ((0.5f * _e1229) * _e1233)) + ((0.4f * _e1238) * _e1242)) + ((0.3f * _e1247) * _e1251)) + ((0.25f * _e1256) * _e1260)), 0f, 1f);
    let _e1264 = risk;
    if (_e1264 > 0f) {
        let _e1266 = risk;
        let _e1269 = lin;
        param_46 = _e1269;
        param_47 = (1f - (0.45f * _e1266));
        let _e1270 = highlightCompress_u0028_vf3_u003b_f1_u003b((&param_46), (&param_47));
        lin = _e1270;
    }
    let _e1271 = lin;
    param_48 = _e1271;
    let _e1272 = toSrgb22_u0028_vf3_u003b((&param_48));
    c_8 = _e1272;
    let _e1275 = unnamed_1.B_P[4i];
    wp = (1f - (_e1275 * 0.2f));
    let _e1280 = unnamed_1.B_P[5i];
    bp = (-(_e1280) * 0.1f);
    let _e1283 = c_8;
    let _e1284 = bp;
    let _e1287 = wp;
    let _e1288 = bp;
    c_8 = ((_e1283 - vec3(_e1284)) / vec3((_e1287 - _e1288)));
    let _e1292 = c_8;
    l_4 = dot(_e1292, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1294 = l_4;
    sm = pow(clamp((1f - _e1294), 0f, 1f), 2f);
    let _e1298 = l_4;
    hm = pow(clamp(_e1298, 0f, 1f), 2f);
    let _e1303 = unnamed_1.B_P[3i];
    let _e1305 = sm;
    let _e1307 = c_8;
    c_8 = (_e1307 + vec3(((_e1303 * 0.3f) * _e1305)));
    let _e1312 = unnamed_1.B_P[2i];
    let _e1314 = hm;
    let _e1316 = c_8;
    c_8 = (_e1316 + vec3(((_e1312 * 0.3f) * _e1314)));
    let _e1319 = c_8;
    c_8 = max(_e1319, vec3<f32>(0f, 0f, 0f));
    let _e1323 = unnamed_4.B_X.imgMean;
    pv = mix(0.5f, clamp(_e1323, 0.25f, 0.7f), 0.6f);
    let _e1326 = c_8;
    cc_2 = clamp(_e1326, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e1328 = cc_2;
    let _e1330 = pv;
    let _e1333 = cc_2;
    let _e1334 = pv;
    let _e1338 = pv;
    let _e1344 = pv;
    let _e1346 = cc_2;
    param_49 = _e1346;
    param_50 = vec3(_e1344);
    let _e1347 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_49), (&param_50));
    param_51 = vec3<f32>(0f, 0f, 0f);
    param_52 = vec3<f32>(1f, 1f, 1f);
    param_53 = _e1347;
    let _e1348 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_51), (&param_52), (&param_53));
    tt = mix(((_e1328 * 0.5f) / vec3(_e1330)), (vec3(0.5f) + (((_e1333 - vec3(_e1334)) * 0.5f) / vec3((1f - _e1338)))), _e1348);
    let _e1350 = tt;
    let _e1351 = tt;
    let _e1353 = tt;
    ss = ((_e1350 * _e1351) * (vec3(3f) - (_e1353 * 2f)));
    let _e1358 = ss;
    let _e1360 = pv;
    let _e1362 = pv;
    let _e1363 = ss;
    let _e1367 = pv;
    let _e1372 = ss;
    param_54 = _e1372;
    param_55 = vec3<f32>(0.5f, 0.5f, 0.5f);
    let _e1373 = c_ge_u0028_vf3_u003b_vf3_u003b((&param_54), (&param_55));
    param_56 = vec3<f32>(0f, 0f, 0f);
    param_57 = vec3<f32>(1f, 1f, 1f);
    param_58 = _e1373;
    let _e1374 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_56), (&param_57), (&param_58));
    sc = mix(((_e1358 * 2f) * _e1360), (vec3(_e1362) + (((_e1363 - vec3(0.5f)) * 2f) * (1f - _e1367))), _e1374);
    let _e1376 = c_8;
    let _e1377 = sc;
    let _e1380 = unnamed_1.B_P[1i];
    c_8 = mix(_e1376, _e1377, vec3(clamp(_e1380, 0f, 1f)));
    let _e1386 = unnamed_1.B_P[1i];
    if (_e1386 < 0f) {
        let _e1388 = c_8;
        let _e1389 = pv;
        let _e1393 = pv;
        let _e1394 = pv;
        w_2 = (vec3(1f) - clamp((abs((_e1388 - vec3(_e1389))) / vec3(max(_e1393, (1f - _e1394)))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)));
        let _e1402 = c_8;
        let _e1403 = pv;
        let _e1407 = unnamed_1.B_P[1i];
        let _e1410 = w_2;
        c_8 = mix(_e1402, vec3(_e1403), (_e1410 * (-(_e1407) * 0.5f)));
    }
    let _e1415 = unnamed_1.B_P[15i];
    if (_e1415 > 0f) {
        let _e1419 = unnamed_1.B_P[15i];
        kn = (1f - (0.5f * pow(_e1419, 0.7f)));
        let _e1423 = c_8;
        let _e1424 = kn;
        over = max((_e1423 - vec3(_e1424)), vec3<f32>(0f, 0f, 0f));
        let _e1428 = c_8;
        let _e1429 = over;
        let _e1431 = kn;
        let _e1433 = over;
        let _e1434 = kn;
        c_8 = ((_e1428 - _e1429) + (tanh((_e1433 / vec3((1f - _e1434)))) * (1f - _e1431)));
    }
    let _e1443 = unnamed_1.B_P[14i];
    if (_e1443 > 0f) {
        let _e1447 = unnamed_1.B_P[14i];
        let _e1450 = unnamed_4.B_X.imgBlack;
        fd = (_e1447 * clamp((1f - (_e1450 / 0.14f)), 0.3f, 1f));
        let _e1457 = unnamed_1.B_P[74i];
        param_59 = (_e1457 / 360f);
        let _e1459 = hue2rgb_u0028_f1_u003b((&param_59));
        let _e1463 = unnamed_1.B_P[75i];
        fog = mix(vec3<f32>(1f, 1f, 1f), (_e1459 * 1.15f), vec3((clamp(_e1463, 0f, 1f) * 0.8f)));
        let _e1468 = c_8;
        let _e1469 = fd;
        let _e1473 = fd;
        let _e1475 = c_8;
        let _e1481 = fog;
        c_8 = ((_e1468 * (1f - (_e1469 * 0.04f))) + ((pow(clamp((vec3(1f) - _e1475), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(2f, 2f, 2f)) * (_e1473 * 0.17f)) * _e1481));
    }
    let _e1484 = c_8;
    g0_ = dot(_e1484, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e1487 = c_8[0u];
    let _e1489 = c_8[1u];
    let _e1491 = c_8[2u];
    let _e1495 = c_8[0u];
    let _e1497 = c_8[1u];
    let _e1499 = c_8[2u];
    satM = (max(_e1487, max(_e1489, _e1491)) - min(_e1495, min(_e1497, _e1499)));
    let _e1505 = unnamed_1.B_P[10i];
    let _e1509 = unnamed_1.B_P[11i];
    let _e1510 = satM;
    k = ((1f + _e1505) * (1f + (_e1509 * (1f - clamp((_e1510 * 1.5f), 0f, 1f)))));
    let _e1517 = k;
    dk = (_e1517 - 1f);
    let _e1519 = dk;
    if (_e1519 > 0f) {
        let _e1521 = g0_;
        let _e1525 = g0_;
        let _e1530 = dk;
        dk = (_e1530 * ((1f - (0.22f * smoothstep(0.78f, 1f, _e1521))) - (0.18f * (1f - smoothstep(0f, 0.12f, _e1525)))));
    }
    let _e1532 = dk;
    k = (1f + _e1532);
    let _e1534 = g0_;
    let _e1536 = c_8;
    let _e1537 = k;
    c_8 = max(mix(vec3(_e1534), _e1536, vec3(_e1537)), vec3<f32>(0f, 0f, 0f));
    let _e1541 = c_8;
    param_60 = _e1541;
    let _e1542 = uv_4;
    param_61 = _e1542;
    let _e1545 = unnamed_4.B_X.skinGain;
    param_62 = _e1545;
    let _e1546 = size_2;
    param_63 = _e1546;
    let _e1549 = unnamed_4.B_X.blurScale;
    param_64 = _e1549;
    let _e1552 = unnamed_4.B_X.r2_;
    param_65 = _e1552;
    param_66 = 0f;
    let _e1553 = applySkin_u0028_vf3_u003b_vf2_u003b_f1_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b((&param_60), (&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66));
    c_8 = _e1553;
    let _e1556 = unnamed_4.B_X.hslAny;
    if (_e1556 > 0.5f) {
        let _e1558 = c_8;
        param_67 = clamp(_e1558, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1560 = rgb2hsv_u0028_vf3_u003b((&param_67));
        hsv = _e1560;
        let _e1562 = hsv[1u];
        sw_1 = smoothstep(0.02f, 0.2f, _e1562);
        d_2 = vec3<f32>(0f, 0f, 0f);
        let _e1565 = hsv[0u];
        param_68 = _e1565;
        param_69 = 0f;
        let _e1568 = unnamed_1.B_P[90i];
        param_70 = _e1568;
        let _e1571 = unnamed_1.B_P[98i];
        param_71 = _e1571;
        let _e1574 = unnamed_1.B_P[106i];
        param_72 = _e1574;
        let _e1575 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
        let _e1576 = d_2;
        d_2 = (_e1576 + _e1575);
        let _e1579 = hsv[0u];
        param_73 = _e1579;
        param_74 = 30f;
        let _e1582 = unnamed_1.B_P[91i];
        param_75 = _e1582;
        let _e1585 = unnamed_1.B_P[99i];
        param_76 = _e1585;
        let _e1588 = unnamed_1.B_P[107i];
        param_77 = _e1588;
        let _e1589 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
        let _e1590 = d_2;
        d_2 = (_e1590 + _e1589);
        let _e1593 = hsv[0u];
        param_78 = _e1593;
        param_79 = 60f;
        let _e1596 = unnamed_1.B_P[92i];
        param_80 = _e1596;
        let _e1599 = unnamed_1.B_P[100i];
        param_81 = _e1599;
        let _e1602 = unnamed_1.B_P[108i];
        param_82 = _e1602;
        let _e1603 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_78), (&param_79), (&param_80), (&param_81), (&param_82));
        let _e1604 = d_2;
        d_2 = (_e1604 + _e1603);
        let _e1607 = hsv[0u];
        param_83 = _e1607;
        param_84 = 120f;
        let _e1610 = unnamed_1.B_P[93i];
        param_85 = _e1610;
        let _e1613 = unnamed_1.B_P[101i];
        param_86 = _e1613;
        let _e1616 = unnamed_1.B_P[109i];
        param_87 = _e1616;
        let _e1617 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_83), (&param_84), (&param_85), (&param_86), (&param_87));
        let _e1618 = d_2;
        d_2 = (_e1618 + _e1617);
        let _e1621 = hsv[0u];
        param_88 = _e1621;
        param_89 = 180f;
        let _e1624 = unnamed_1.B_P[94i];
        param_90 = _e1624;
        let _e1627 = unnamed_1.B_P[102i];
        param_91 = _e1627;
        let _e1630 = unnamed_1.B_P[110i];
        param_92 = _e1630;
        let _e1631 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
        let _e1632 = d_2;
        d_2 = (_e1632 + _e1631);
        let _e1635 = hsv[0u];
        param_93 = _e1635;
        param_94 = 240f;
        let _e1638 = unnamed_1.B_P[95i];
        param_95 = _e1638;
        let _e1641 = unnamed_1.B_P[103i];
        param_96 = _e1641;
        let _e1644 = unnamed_1.B_P[111i];
        param_97 = _e1644;
        let _e1645 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_93), (&param_94), (&param_95), (&param_96), (&param_97));
        let _e1646 = d_2;
        d_2 = (_e1646 + _e1645);
        let _e1649 = hsv[0u];
        param_98 = _e1649;
        param_99 = 280f;
        let _e1652 = unnamed_1.B_P[96i];
        param_100 = _e1652;
        let _e1655 = unnamed_1.B_P[104i];
        param_101 = _e1655;
        let _e1658 = unnamed_1.B_P[112i];
        param_102 = _e1658;
        let _e1659 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
        let _e1660 = d_2;
        d_2 = (_e1660 + _e1659);
        let _e1663 = hsv[0u];
        param_103 = _e1663;
        param_104 = 320f;
        let _e1666 = unnamed_1.B_P[97i];
        param_105 = _e1666;
        let _e1669 = unnamed_1.B_P[105i];
        param_106 = _e1669;
        let _e1672 = unnamed_1.B_P[113i];
        param_107 = _e1672;
        let _e1673 = hslBand_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
        let _e1674 = d_2;
        d_2 = (_e1674 + _e1673);
        let _e1677 = hsv[0u];
        let _e1679 = d_2[0u];
        let _e1680 = sw_1;
        hsv[0u] = fract((_e1677 + (((_e1679 * _e1680) * 30f) / 360f)));
        let _e1688 = hsv[1u];
        let _e1690 = d_2[1u];
        let _e1691 = sw_1;
        hsv[1u] = clamp((_e1688 * (1f + (_e1690 * _e1691))), 0f, 1f);
        let _e1698 = hsv[2u];
        let _e1700 = d_2[2u];
        let _e1701 = sw_1;
        hsv[2u] = clamp((_e1698 * (1f + ((_e1700 * _e1701) * 0.5f))), 0f, 1f);
        let _e1708 = hsv;
        param_108 = _e1708;
        let _e1709 = hsv2rgb_u0028_vf3_u003b((&param_108));
        c_8 = _e1709;
    }
    let _e1712 = unnamed_1.B_P[75i];
    let _e1713 = (_e1712 > 0f);
    phi_3131_ = _e1713;
    if !(_e1713) {
        let _e1717 = unnamed_1.B_P[77i];
        phi_3131_ = (_e1717 > 0f);
    }
    let _e1720 = phi_3131_;
    phi_3139_ = _e1720;
    if !(_e1720) {
        let _e1724 = unnamed_1.B_P[79i];
        phi_3139_ = (_e1724 > 0f);
    }
    let _e1727 = phi_3139_;
    if _e1727 {
        let _e1728 = c_8;
        c_8 = max(_e1728, vec3<f32>(0f, 0f, 0f));
        let _e1730 = c_8;
        lq = dot(clamp(_e1730, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1733 = lq;
        shM = pow(clamp((1f - _e1733), 0f, 1f), 1.4f);
        let _e1737 = lq;
        hiM = pow(clamp(_e1737, 0f, 1f), 1.4f);
        let _e1740 = lq;
        mdM = (1f - abs(((2f * _e1740) - 1f)));
        let _e1745 = mdM;
        let _e1746 = mdM;
        let _e1748 = mdM;
        mdM = ((_e1745 * _e1746) * (3f - (2f * _e1748)));
        let _e1754 = unnamed_1.B_P[74i];
        param_109 = (_e1754 / 360f);
        let _e1756 = hue2rgb_u0028_f1_u003b((&param_109));
        sc3_ = _e1756;
        let _e1759 = unnamed_1.B_P[76i];
        param_110 = (_e1759 / 360f);
        let _e1761 = hue2rgb_u0028_f1_u003b((&param_110));
        hc3_ = _e1761;
        let _e1764 = unnamed_1.B_P[78i];
        param_111 = (_e1764 / 360f);
        let _e1766 = hue2rgb_u0028_f1_u003b((&param_111));
        mc3_ = _e1766;
        let _e1767 = c_8;
        let _e1768 = sc3_;
        let _e1773 = unnamed_1.B_P[75i];
        let _e1775 = shM;
        let _e1782 = hc3_;
        let _e1787 = unnamed_1.B_P[77i];
        let _e1789 = hiM;
        let _e1796 = mc3_;
        let _e1801 = unnamed_1.B_P[79i];
        let _e1803 = mdM;
        ct = (((_e1767 * (vec3(1f) + ((_e1768 - vec3(1f)) * min(((_e1773 * 0.9f) * _e1775), 1f)))) * (vec3(1f) + ((_e1782 - vec3(1f)) * min(((_e1787 * 0.4f) * _e1789), 1f)))) * (vec3(1f) + ((_e1796 - vec3(1f)) * min(((_e1801 * 0.7f) * _e1803), 1f))));
        let _e1810 = ct;
        let _e1811 = c_8;
        let _e1813 = ct;
        c_8 = (_e1810 * min((dot(_e1811, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(dot(_e1813, vec3<f32>(0.2126f, 0.7152f, 0.0722f)), 0.001f)), 3f));
    }
    let _e1821 = unnamed_4.B_X.capOn;
    if (_e1821 > 0.5f) {
        let _e1823 = org;
        lo = dot(_e1823, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1825 = c_8;
        lc_1 = dot(_e1825, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1827 = c_8;
        let _e1828 = lc_1;
        cn3_ = (_e1827 - vec3(_e1828));
        let _e1831 = org;
        let _e1832 = lo;
        co_1 = length((_e1831 - vec3(_e1832)));
        let _e1836 = cn3_;
        cn = length(_e1836);
        let _e1838 = cn;
        if (_e1838 > 0.0001f) {
            let _e1840 = lc_1;
            lq_1 = clamp(_e1840, 0f, 1f);
            let _e1842 = lq_1;
            let _e1845 = lq_1;
            let _e1851 = unnamed_4.B_X.capZ;
            budget = ((mix(0.115f, 0.022f, smoothstep(0.6f, 0.95f, _e1842)) * clamp((_e1845 / 0.4f), 0.2f, 1f)) * _e1851);
            let _e1853 = co_1;
            let _e1856 = unnamed_4.B_X.capY;
            let _e1858 = budget;
            allow = ((_e1853 * _e1856) + _e1858);
            let _e1860 = cn;
            let _e1861 = allow;
            xq = (_e1860 / _e1861);
            let _e1863 = xq;
            if (_e1863 < 0.7f) {
                let _e1865 = xq;
                local_5 = _e1865;
            } else {
                let _e1866 = xq;
                local_5 = (0.7f + (0.3f * tanh(((_e1866 - 0.7f) / 0.3f))));
            }
            let _e1872 = local_5;
            yq = _e1872;
            let _e1873 = lc_1;
            let _e1874 = cn3_;
            let _e1875 = yq;
            let _e1876 = allow;
            let _e1878 = cn;
            c_8 = (vec3(_e1873) + (_e1874 * ((_e1875 * _e1876) / _e1878)));
        }
    }
    let _e1885 = unnamed_4.B_X.curveOn;
    if (_e1885 > 0.5f) {
        let _e1887 = c_8;
        q_3 = clamp(_e1887, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1890 = q_3[0u];
        param_112 = _e1890;
        let _e1891 = tbl_u0028_f1_u003b((&param_112));
        param_113 = 256i;
        let _e1893 = q_3[1u];
        param_114 = _e1893;
        let _e1894 = tbl_1_u0028_i1_u003b_f1_u003b((&param_113), (&param_114));
        param_115 = 512i;
        let _e1896 = q_3[2u];
        param_116 = _e1896;
        let _e1897 = tbl_1_u0028_i1_u003b_f1_u003b((&param_115), (&param_116));
        c_8 = vec3<f32>(_e1891, _e1894, _e1897);
    }
    let _e1899 = fuv;
    r_1 = (length((_e1899 - vec2(0.5f))) * 1.4142f);
    let _e1906 = unnamed_1.B_P[16i];
    let _e1908 = r_1;
    let _e1912 = c_8;
    c_8 = (_e1912 * (1f + ((_e1906 * 0.8f) * smoothstep(0.25f, 1f, _e1908))));
    let _e1916 = unnamed_4.B_X.r4_;
    if (_e1916 > 0.5f) {
        let _e1918 = org;
        let _e1919 = org;
        co_2 = (_e1918 - vec3(dot(_e1919, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1923 = c_8;
        cf = clamp(_e1923, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1925 = cf;
        let _e1927 = cf;
        cf = (_e1927 - vec3(dot(_e1925, vec3<f32>(0.2126f, 0.7152f, 0.0722f))));
        let _e1930 = cf;
        let _e1931 = co_2;
        let _e1933 = co_2;
        let _e1934 = co_2;
        keep = clamp((dot(_e1930, _e1931) / max(dot(_e1933, _e1934), 0.0001f)), 0f, 1f);
        let _e1939 = keep;
        let _e1943 = unnamed_1.B_P[23i];
        let _e1946 = unnamed_1.B_P[25i];
        let _e1951 = wide;
        wide = (_e1951 * ((_e1939 * 1f) * (1f - clamp((_e1943 * _e1946), 0f, 1f))));
    }
    let _e1955 = unnamed_1.B_P[40i];
    if (_e1955 > 0f) {
        let _e1957 = c_8;
        cg = clamp(_e1957, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
        let _e1959 = cg;
        lum = dot(_e1959, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e1961 = dU;
        let _e1962 = outSize_1;
        let _e1967 = unnamed_4.B_X.grainScale;
        posFull = ((_e1961 + (_e1962 * 0.5f)) * _e1967);
        let _e1969 = posFull;
        param_117 = (_e1969 / vec2(1024f));
        let _e1974 = unnamed_4.B_X.grainLod;
        param_118 = _e1974;
        let _e1975 = grainFetch_u0028_vf2_u003b_f1_u003b((&param_117), (&param_118));
        gt = _e1975;
        let _e1977 = gt[0u];
        g3_ = vec3(_e1977);
        let _e1981 = unnamed_1.B_P[43i];
        if (_e1981 > 0f) {
            let _e1985 = unnamed_1.B_P[43i];
            let _e1989 = gt[0u];
            let _e1994 = unnamed_1.B_P[43i];
            let _e1996 = gt;
            g3_ = ((vec3(_e1989) * sqrt((1f - _e1985))) + (_e1996.yzw * sqrt(_e1994)));
        }
        let _e2000 = lum;
        param_119 = _e2000;
        let _e2001 = grainCurve_u0028_f1_u003b((&param_119));
        let _e2004 = cg[0u];
        param_120 = _e2004;
        let _e2005 = grainCurve_u0028_f1_u003b((&param_120));
        let _e2007 = cg[1u];
        param_121 = _e2007;
        let _e2008 = grainCurve_u0028_f1_u003b((&param_121));
        let _e2010 = cg[2u];
        param_122 = _e2010;
        let _e2011 = grainCurve_u0028_f1_u003b((&param_122));
        curve = mix(vec3(_e2001), vec3<f32>(_e2005, _e2008, _e2011), vec3(0.85f));
        let _e2017 = unnamed_4.B_X.refLong;
        ampL = clamp(pow((_e2017 / 4032f), -0.33f), 0.5f, 2.5f);
        let _e2021 = g3_;
        let _e2022 = curve;
        let _e2026 = unnamed_1.B_P[40i];
        let _e2028 = ampL;
        let _e2032 = unnamed_4.B_X.grainGain;
        let _e2034 = lum;
        param_123 = _e2034;
        let _e2037 = unnamed_1.B_P[47i];
        param_124 = _e2037;
        let _e2040 = unnamed_1.B_P[48i];
        param_125 = _e2040;
        let _e2043 = unnamed_1.B_P[49i];
        param_126 = _e2043;
        let _e2044 = tonalWeight_u0028_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_123), (&param_124), (&param_125), (&param_126));
        let _e2047 = c_8;
        c_8 = (_e2047 + ((_e2021 * _e2022) * ((((_e2026 * 0.117f) * _e2028) * _e2032) * _e2044)));
    }
    let _e2049 = c_8;
    res = clamp(_e2049, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2051 = frL;
    frC = clamp(_e2051.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e2054 = wide;
    let _e2055 = res;
    res = (_e2055 + _e2054);
    let _e2057 = gid;
    let _e2060 = unnamed.TILE;
    let _e2064 = res;
    textureStore(T_outSDR, (bitcast<vec2<i32>>(_e2057) - bitcast<vec2<i32>>(_e2060.xy)), vec4<f32>(_e2064.x, _e2064.y, _e2064.z, 1f));
    return;
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_7: ptr<function, vec3<f32>>, b_4: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e313 = (*a_7);
    let _e314 = (*b_4);
    return (_e313 <= _e314);
}

fn s2l_u0028_vf3_u003b(c_9: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo_1: vec3<f32>;
    var hi: vec3<f32>;
    var param_127: vec3<f32>;
    var param_128: vec3<f32>;
    var param_129: vec3<f32>;
    var param_130: vec3<f32>;
    var param_131: vec3<bool>;

    let _e319 = (*c_9);
    lo_1 = (_e319 / vec3(12.92f));
    let _e322 = (*c_9);
    hi = pow(((max(_e322, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e329 = (*c_9);
    param_127 = _e329;
    param_128 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e330 = c_le_u0028_vf3_u003b_vf3_u003b((&param_127), (&param_128));
    let _e331 = hi;
    param_129 = _e331;
    let _e332 = lo_1;
    param_130 = _e332;
    param_131 = _e330;
    let _e333 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_129), (&param_130), (&param_131));
    return _e333;
}

fn s2lx_u0028_vf3_u003b(c_10: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_132: vec3<f32>;

    let _e313 = (*c_10);
    let _e315 = (*c_10);
    param_132 = abs(_e315);
    let _e317 = s2l_u0028_vf3_u003b((&param_132));
    return (sign(_e313) * _e317);
}

fn l2s1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var local_6: f32;

    let _e313 = (*v_2);
    if (_e313 <= 0.0031308f) {
        let _e315 = (*v_2);
        local_6 = (_e315 * 12.92f);
    } else {
        let _e317 = (*v_2);
        local_6 = ((1.055f * pow(_e317, 0.41666666f)) - 0.055f);
    }
    let _e321 = local_6;
    return _e321;
}

fn srgb2p3_u0028_vf3_u003b(c_11: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_5: vec3<f32>;
    var param_133: vec3<f32>;
    var p_3: vec3<f32>;
    var param_134: f32;
    var param_135: f32;
    var param_136: f32;

    let _e318 = (*c_11);
    param_133 = _e318;
    let _e319 = s2lx_u0028_vf3_u003b((&param_133));
    l_5 = _e319;
    let _e320 = l_5;
    let _e322 = l_5;
    let _e324 = l_5;
    p_3 = vec3<f32>(dot(_e320, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e322, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e324, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e328 = p_3[0u];
    param_134 = clamp(_e328, 0f, 1f);
    let _e330 = l2s1_u0028_f1_u003b((&param_134));
    let _e332 = p_3[1u];
    param_135 = clamp(_e332, 0f, 1f);
    let _e334 = l2s1_u0028_f1_u003b((&param_135));
    let _e336 = p_3[2u];
    param_136 = clamp(_e336, 0f, 1f);
    let _e338 = l2s1_u0028_f1_u003b((&param_136));
    return vec3<f32>(_e330, _e334, _e338);
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
