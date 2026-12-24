struct FrameGeo {
    on: bool,
    st: i32,
    T: f32,
    cen: vec2<f32>,
    hp: vec2<f32>,
    sc: f32,
    cv: vec2<f32>,
}

struct Azar {
    AZAR: array<f32>,
}

struct BB0_ {
    B_P: array<f32>,
}

struct BB2_ {
    B_LY: array<vec4<f32>>,
}

struct Trozo {
    TILE: vec4<u32>,
    FULL: vec4<u32>,
}

struct Stack {
    outW: f32,
    outH: f32,
    canvasW: f32,
    canvasH: f32,
    frOn: f32,
    frEdge: f32,
    hdr: f32,
    p3_: f32,
    ftw0_: f32,
    ftw1_: f32,
    ftw2_: f32,
    dustLod: f32,
    ftc0_: f32,
    ftc1_: f32,
    ftc2_: f32,
    r0_: f32,
}

struct BB1_ {
    B_X: Stack,
}

@group(1) @binding(3)
var<storage> unnamed: Azar;
@group(1) @binding(0)
var<storage> unnamed_1: BB0_;
@group(0) @binding(8)
var T_frTex: texture_2d<f32>;
@group(2) @binding(0)
var frTxtSmp: sampler;
@group(0) @binding(4)
var T_ly0_: texture_2d<f32>;
@group(2) @binding(1)
var sLin: sampler;
@group(0) @binding(5)
var T_ly1_: texture_2d<f32>;
@group(0) @binding(6)
var T_ly2_: texture_2d<f32>;
@group(0) @binding(7)
var T_ly3_: texture_2d<f32>;
@group(2) @binding(2)
var sDust: sampler;
@group(1) @binding(2)
var<storage> unnamed_2: BB2_;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(3) @binding(0)
var<uniform> unnamed_3: Trozo;
@group(1) @binding(1)
var<storage> unnamed_4: BB1_;
@group(0) @binding(0)
var T_inT: texture_2d<f32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_hdrInT: texture_2d<f32>;
@group(0) @binding(3)
var T_hdrOutT: texture_storage_2d<rgba16float,write>;

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e296 = (*a);
    let _e297 = (*b);
    let _e298 = (*c);
    return select(_e296, _e297, _e298);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e295 = (*a_1);
    let _e296 = (*b_1);
    return (_e295 <= _e296);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e301 = (*c_1);
    lo = (_e301 / vec3(12.92f));
    let _e304 = (*c_1);
    hi = pow(((max(_e304, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e311 = (*c_1);
    param = _e311;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e312 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e313 = hi;
    param_2 = _e313;
    let _e314 = lo;
    param_3 = _e314;
    param_4 = _e312;
    let _e315 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e315;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e295 = (*c_2);
    let _e297 = (*c_2);
    param_5 = abs(_e297);
    let _e299 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e295) * _e299);
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e295 = (*v);
    if (_e295 <= 0.0031308f) {
        let _e297 = (*v);
        local = (_e297 * 12.92f);
    } else {
        let _e299 = (*v);
        local = ((1.055f * pow(_e299, 0.41666666f)) - 0.055f);
    }
    let _e303 = local;
    return _e303;
}

fn srgb2p3_u0028_vf3_u003b(c_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l: vec3<f32>;
    var param_6: vec3<f32>;
    var p: vec3<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;

    let _e300 = (*c_3);
    param_6 = _e300;
    let _e301 = s2lx_u0028_vf3_u003b((&param_6));
    l = _e301;
    let _e302 = l;
    let _e304 = l;
    let _e306 = l;
    p = vec3<f32>(dot(_e302, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e304, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e306, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e310 = p[0u];
    param_7 = clamp(_e310, 0f, 1f);
    let _e312 = l2s1_u0028_f1_u003b((&param_7));
    let _e314 = p[1u];
    param_8 = clamp(_e314, 0f, 1f);
    let _e316 = l2s1_u0028_f1_u003b((&param_8));
    let _e318 = p[2u];
    param_9 = clamp(_e318, 0f, 1f);
    let _e320 = l2s1_u0028_f1_u003b((&param_9));
    return vec3<f32>(_e312, _e316, _e320);
}

fn lyLum_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> f32 {
    let _e294 = (*c_4);
    return dot(_e294, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_1: f32;
    var param_10: vec3<f32>;
    var n: f32;
    var x: f32;

    let _e298 = (*c_5);
    param_10 = _e298;
    let _e299 = lyLum_u0028_vf3_u003b((&param_10));
    l_1 = _e299;
    let _e301 = (*c_5)[0u];
    let _e303 = (*c_5)[1u];
    let _e305 = (*c_5)[2u];
    n = min(_e301, min(_e303, _e305));
    let _e309 = (*c_5)[0u];
    let _e311 = (*c_5)[1u];
    let _e313 = (*c_5)[2u];
    x = max(_e309, max(_e311, _e313));
    let _e316 = n;
    if (_e316 < 0f) {
        let _e318 = l_1;
        let _e319 = (*c_5);
        let _e320 = l_1;
        let _e323 = l_1;
        let _e325 = l_1;
        let _e326 = n;
        (*c_5) = (vec3(_e318) + (((_e319 - vec3(_e320)) * _e323) / vec3(max((_e325 - _e326), 0.00001f))));
    }
    let _e333 = x;
    if (_e333 > 1f) {
        let _e335 = l_1;
        let _e336 = (*c_5);
        let _e337 = l_1;
        let _e340 = l_1;
        let _e343 = x;
        let _e344 = l_1;
        (*c_5) = (vec3(_e335) + (((_e336 - vec3(_e337)) * (1f - _e340)) / vec3(max((_e343 - _e344), 0.00001f))));
    }
    let _e351 = (*c_5);
    return _e351;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_6: ptr<function, vec3<f32>>, l_2: ptr<function, f32>) -> vec3<f32> {
    var param_11: vec3<f32>;
    var param_12: vec3<f32>;

    let _e297 = (*c_6);
    let _e298 = (*l_2);
    let _e299 = (*c_6);
    param_11 = _e299;
    let _e300 = lyLum_u0028_vf3_u003b((&param_11));
    param_12 = (_e297 + vec3((_e298 - _e300)));
    let _e304 = lyClip_u0028_vf3_u003b((&param_12));
    return _e304;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;
    var param_15: f32;
    var param_16: vec3<f32>;
    var param_17: vec3<f32>;
    var param_18: f32;

    let _e303 = (*m);
    if (_e303 == 1i) {
        let _e305 = (*B);
        let _e306 = (*S);
        return (_e305 * _e306);
    }
    let _e308 = (*m);
    if (_e308 == 2i) {
        let _e310 = (*B);
        let _e313 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e310) * (vec3(1f) - _e313)));
    }
    let _e319 = (*m);
    if (_e319 == 3i) {
        let _e321 = (*B);
        let _e323 = (*S);
        let _e325 = (*B);
        let _e329 = (*S);
        let _e335 = (*B);
        return mix(((_e321 * 2f) * _e323), (vec3(1f) - (((vec3(1f) - _e325) * 2f) * (vec3(1f) - _e329))), step(vec3(0.5f), _e335));
    }
    let _e339 = (*m);
    if (_e339 == 4i) {
        let _e341 = (*B);
        let _e345 = (*B);
        let _e349 = (*B);
        let _e351 = (*B);
        let _e354 = (*B);
        D = mix((((((_e341 * 16f) - vec3(12f)) * _e345) + vec3(4f)) * _e349), sqrt(max(_e351, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e354));
        let _e358 = (*B);
        let _e359 = (*S);
        let _e363 = (*B);
        let _e365 = (*B);
        let _e370 = (*B);
        let _e371 = (*S);
        let _e375 = D;
        let _e376 = (*B);
        let _e380 = (*S);
        return mix((_e358 - (((vec3(1f) - (_e359 * 2f)) * _e363) * (vec3(1f) - _e365))), (_e370 + (((_e371 * 2f) - vec3(1f)) * (_e375 - _e376))), step(vec3(0.5f), _e380));
    }
    let _e384 = (*m);
    if (_e384 == 5i) {
        let _e386 = (*B);
        let _e388 = (*S);
        let _e390 = (*B);
        let _e394 = (*S);
        let _e400 = (*S);
        return mix(((_e386 * 2f) * _e388), (vec3(1f) - (((vec3(1f) - _e390) * 2f) * (vec3(1f) - _e394))), step(vec3(0.5f), _e400));
    }
    let _e404 = (*m);
    if (_e404 == 6i) {
        let _e406 = (*B);
        let _e407 = (*S);
        return min(_e406, _e407);
    }
    let _e409 = (*m);
    if (_e409 == 7i) {
        let _e411 = (*B);
        let _e412 = (*S);
        return max(_e411, _e412);
    }
    let _e414 = (*m);
    if (_e414 == 8i) {
        let _e416 = (*B);
        let _e417 = (*S);
        return min((_e416 / max((vec3(1f) - _e417), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e423 = (*m);
    if (_e423 == 9i) {
        let _e425 = (*B);
        let _e428 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e425) / max(_e428, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e434 = (*m);
    if (_e434 == 10i) {
        let _e436 = (*B);
        let _e437 = (*S);
        return abs((_e436 - _e437));
    }
    let _e440 = (*m);
    if (_e440 == 11i) {
        let _e442 = (*B);
        let _e443 = (*S);
        let _e445 = (*B);
        let _e447 = (*S);
        return ((_e442 + _e443) - ((_e445 * 2f) * _e447));
    }
    let _e450 = (*m);
    if (_e450 == 12i) {
        let _e452 = (*B);
        let _e453 = (*S);
        return min((_e452 + _e453), vec3<f32>(1f, 1f, 1f));
    }
    let _e456 = (*m);
    if (_e456 == 13i) {
        let _e458 = (*B);
        param_13 = _e458;
        let _e459 = lyLum_u0028_vf3_u003b((&param_13));
        let _e460 = (*S);
        param_14 = _e460;
        param_15 = _e459;
        let _e461 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_14), (&param_15));
        return _e461;
    }
    let _e462 = (*m);
    if (_e462 == 14i) {
        let _e464 = (*S);
        param_16 = _e464;
        let _e465 = lyLum_u0028_vf3_u003b((&param_16));
        let _e466 = (*B);
        param_17 = _e466;
        param_18 = _e465;
        let _e467 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_17), (&param_18));
        return _e467;
    }
    let _e468 = (*S);
    return _e468;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i: ptr<function, i32>, uv: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    let _e296 = (*i);
    if (_e296 == 0i) {
        let _e298 = (*uv);
        let _e299 = (*lod);
        let _e300 = textureSampleLevel(T_ly0_, sDust, _e298, _e299);
        return _e300;
    }
    let _e301 = (*i);
    if (_e301 == 1i) {
        let _e303 = (*uv);
        let _e304 = (*lod);
        let _e305 = textureSampleLevel(T_ly1_, sDust, _e303, _e304);
        return _e305;
    }
    let _e306 = (*i);
    if (_e306 == 2i) {
        let _e308 = (*uv);
        let _e309 = (*lod);
        let _e310 = textureSampleLevel(T_ly2_, sDust, _e308, _e309);
        return _e310;
    }
    let _e311 = (*uv);
    let _e312 = (*lod);
    let _e313 = textureSampleLevel(T_ly3_, sDust, _e311, _e312);
    return _e313;
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e294 = (*c_7);
    return pow(max(_e294, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e294 = (*c_8);
    return pow(max(_e294, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn hue2rgb_u0028_f1_u003b(h: ptr<function, f32>) -> vec3<f32> {
    var p_1: vec3<f32>;

    let _e295 = (*h);
    p_1 = (abs(((fract((vec3(_e295) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e305 = p_1;
    return clamp(_e305, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_19: f32;

    let _e297 = (*hueDeg);
    param_19 = fract((_e297 / 360f));
    let _e300 = hue2rgb_u0028_f1_u003b((&param_19));
    col = _e300;
    let _e301 = col;
    let _e303 = col;
    let _e304 = (*L);
    col = mix((_e301 * vec3<f32>(1f, 0.55f, 0.45f)), _e303, vec3(smoothstep(0.05f, 0.6f, _e304)));
    let _e308 = col;
    let _e309 = (*L);
    return mix(_e308, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e309))));
}

fn dl_hash12_u0028_vf2_u003b(p_2: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e296 = (*p_2)[0u];
    let _e298 = (*p_2)[1u];
    let _e300 = (*p_2)[0u];
    p3_ = fract((vec3<f32>(_e296, _e298, _e300) * 0.1031f));
    let _e304 = p3_;
    let _e305 = p3_;
    let _e310 = p3_;
    p3_ = (_e310 + vec3(dot(_e304, (_e305.yzx + vec3(33.33f)))));
    let _e314 = p3_[0u];
    let _e316 = p3_[1u];
    let _e319 = p3_[2u];
    return fract(((_e314 + _e316) * _e319));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_20: vec2<f32>;

    let _e296 = (*c_9);
    let _e297 = (*seed);
    param_20 = (_e296 + vec2(_e297));
    let _e300 = dl_hash12_u0028_vf2_u003b((&param_20));
    return ((_e300 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e295 = (*d);
    let _e296 = (*d);
    t = max(0f, (1f - ((_e295 * _e296) * 0.25f)));
    let _e301 = t;
    let _e302 = t;
    return (_e301 * _e302);
}

fn dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b(p_3: ptr<function, vec2<f32>>, sigma: ptr<function, f32>, seed_1: ptr<function, f32>) -> f32 {
    var i_1: vec2<f32>;
    var f: vec2<f32>;
    var inv: f32;
    var nx: f32;
    var ny: f32;
    var k: i32;
    var dx: f32;
    var dy: f32;
    var wx: array<f32, 4>;
    var param_21: f32;
    var wy: array<f32, 4>;
    var param_22: f32;
    var acc: f32;
    var y: i32;
    var x_1: i32;
    var param_23: vec2<f32>;
    var param_24: f32;

    let _e313 = (*p_3);
    i_1 = floor(_e313);
    let _e315 = (*p_3);
    let _e316 = i_1;
    f = (_e315 - _e316);
    let _e318 = (*sigma);
    let _e320 = (*sigma);
    inv = (1f / ((2f * _e318) * _e320));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e323 = k;
        if (_e323 < 4i) {
            let _e326 = f[0u];
            let _e327 = k;
            dx = (_e326 - f32((_e327 - 1i)));
            let _e332 = f[1u];
            let _e333 = k;
            dy = (_e332 - f32((_e333 - 1i)));
            let _e337 = k;
            let _e338 = dx;
            let _e340 = dx;
            let _e342 = inv;
            let _e345 = dx;
            param_21 = _e345;
            let _e346 = dl_win_u0028_f1_u003b((&param_21));
            wx[_e337] = (exp(((-(_e338) * _e340) * _e342)) * _e346);
            let _e349 = k;
            let _e350 = dy;
            let _e352 = dy;
            let _e354 = inv;
            let _e357 = dy;
            param_22 = _e357;
            let _e358 = dl_win_u0028_f1_u003b((&param_22));
            wy[_e349] = (exp(((-(_e350) * _e352) * _e354)) * _e358);
            let _e361 = k;
            let _e363 = wx[_e361];
            let _e364 = k;
            let _e366 = wx[_e364];
            let _e368 = nx;
            nx = (_e368 + (_e363 * _e366));
            let _e370 = k;
            let _e372 = wy[_e370];
            let _e373 = k;
            let _e375 = wy[_e373];
            let _e377 = ny;
            ny = (_e377 + (_e372 * _e375));
            continue;
        } else {
            break;
        }
        continuing {
            let _e379 = k;
            k = (_e379 + 1i);
        }
    }
    acc = 0f;
    y = 0i;
    loop {
        let _e381 = y;
        if (_e381 < 4i) {
            x_1 = 0i;
            loop {
                let _e383 = x_1;
                if (_e383 < 4i) {
                    let _e385 = x_1;
                    let _e387 = wx[_e385];
                    let _e388 = y;
                    let _e390 = wy[_e388];
                    let _e392 = i_1;
                    let _e393 = x_1;
                    let _e396 = y;
                    param_23 = (_e392 + vec2<f32>(f32((_e393 - 1i)), f32((_e396 - 1i))));
                    let _e401 = (*seed_1);
                    param_24 = _e401;
                    let _e402 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_23), (&param_24));
                    let _e404 = acc;
                    acc = (_e404 + ((_e387 * _e390) * _e402));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e406 = x_1;
                    x_1 = (_e406 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e408 = y;
            y = (_e408 + 1i);
        }
    }
    let _e410 = acc;
    let _e411 = nx;
    let _e412 = ny;
    return (_e410 / sqrt((_e411 * _e412)));
}

fn azar_u0028_f1_u003b_f1_u003b(semilla: ptr<function, f32>, n_1: ptr<function, f32>) -> f32 {
    var j: i32;
    var phi_273_: bool;

    j = 0i;
    loop {
        let _e296 = j;
        let _e297 = (_e296 < 3i);
        phi_273_ = _e297;
        if _e297 {
            let _e298 = j;
            let _e302 = unnamed.AZAR[(_e298 * 40i)];
            let _e303 = (*semilla);
            phi_273_ = (_e302 != _e303);
        }
        let _e306 = phi_273_;
        if _e306 {
            let _e307 = j;
            j = (_e307 + 1i);
            continue;
        } else {
            break;
        }
    }
    let _e309 = j;
    let _e312 = (*n_1);
    let _e318 = unnamed.AZAR[(((_e309 * 40i) + 1i) + i32((_e312 + 0.5f)))];
    return _e318;
}

fn leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(fuvDown: ptr<function, vec2<f32>>, outSize: ptr<function, vec2<f32>>, leak: ptr<function, f32>, leakHue: ptr<function, f32>, leakAngle: ptr<function, f32>, leakSeed: ptr<function, f32>, leakType: ptr<function, f32>) -> vec3<f32> {
    var fuv: vec2<f32>;
    var mx: f32;
    var sv: vec2<f32>;
    var local_1: vec2<f32>;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var hx: vec2<f32>;
    var Q: vec2<f32>;
    var ty: i32;
    var a0_: f32;
    var dir: vec2<f32>;
    var per: vec2<f32>;
    var acc_1: vec3<f32>;
    var i_2: i32;
    var fi: f32;
    var ang: f32;
    var dr: vec2<f32>;
    var sc: vec2<f32>;
    var q: vec2<f32>;
    var dist: f32;
    var along: f32;
    var radial: f32;
    var n1_: f32;
    var param_29: vec2<f32>;
    var param_30: f32;
    var param_31: f32;
    var streak: f32;
    var param_32: vec2<f32>;
    var param_33: f32;
    var param_34: f32;
    var prof: f32;
    var L_1: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: vec3<f32>;
    var tt: f32;
    var sc_1: vec2<f32>;
    var dist_1: f32;
    var n1_1: f32;
    var param_38: vec2<f32>;
    var param_39: f32;
    var param_40: f32;
    var L_2: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: vec3<f32>;
    var sp: f32;
    var tp: f32;
    var z1_: f32;
    var z2_: f32;
    var band: f32;
    var v_1: f32;
    var param_44: vec2<f32>;
    var param_45: f32;
    var param_46: f32;
    var L_3: f32;
    var param_47: f32;
    var param_48: f32;
    var param_49: vec3<f32>;
    var tt_1: f32;
    var sc_2: vec2<f32>;
    var ax: vec2<f32>;
    var r: vec2<f32>;
    var along_1: f32;
    var lat: f32;
    var w: f32;
    var n1_2: f32;
    var param_50: vec2<f32>;
    var param_51: f32;
    var param_52: f32;
    var zl: f32;
    var L_4: f32;
    var param_53: f32;
    var param_54: f32;
    var param_55: vec3<f32>;
    var sp_1: f32;
    var n1_3: f32;
    var param_56: vec2<f32>;
    var param_57: f32;
    var param_58: f32;
    var sm: f32;
    var L_5: f32;
    var param_59: f32;
    var param_60: f32;
    var param_61: vec3<f32>;
    var s: f32;
    var ns: i32;
    var param_62: f32;
    var param_63: f32;
    var i_3: i32;
    var fi_1: f32;
    var k_1: f32;
    var ang_1: f32;
    var param_64: f32;
    var param_65: f32;
    var param_66: f32;
    var param_67: f32;
    var dr_1: vec2<f32>;
    var tt_2: f32;
    var sc_3: vec2<f32>;
    var param_68: f32;
    var param_69: f32;
    var phi: f32;
    var param_70: f32;
    var param_71: f32;
    var st: f32;
    var param_72: f32;
    var param_73: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var ra: f32;
    var param_74: f32;
    var param_75: f32;
    var rb: f32;
    var param_76: f32;
    var param_77: f32;
    var param_78: f32;
    var param_79: f32;
    var param_80: f32;
    var param_81: f32;
    var q_1: vec2<f32>;
    var uu: f32;
    var vv: f32;
    var d2_: f32;
    var lobe: f32;
    var R: f32;
    var param_82: f32;
    var param_83: f32;
    var zr: f32;
    var n1_4: f32;
    var param_84: vec2<f32>;
    var param_85: f32;
    var param_86: f32;
    var amp: f32;
    var param_87: f32;
    var param_88: f32;
    var L_6: f32;
    var hue: f32;
    var param_89: f32;
    var param_90: f32;
    var param_91: f32;
    var param_92: f32;
    var param_93: vec3<f32>;
    var e: f32;
    var an: f32;
    var ud: vec2<f32>;
    var n1_5: f32;
    var param_94: vec2<f32>;
    var param_95: f32;
    var param_96: f32;
    var side: f32;
    var L_7: f32;
    var param_97: f32;
    var param_98: f32;
    var param_99: vec3<f32>;

    let _e458 = (*fuvDown)[0u];
    let _e460 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e458, (1f - _e460));
    let _e464 = (*outSize)[0u];
    let _e466 = (*outSize)[1u];
    mx = max(_e464, _e466);
    let _e468 = (*leakSeed);
    if (_e468 > 0.5f) {
        let _e470 = (*leakSeed);
        param_25 = _e470;
        param_26 = 0f;
        let _e471 = azar_u0028_f1_u003b_f1_u003b((&param_25), (&param_26));
        let _e472 = (*leakSeed);
        param_27 = _e472;
        param_28 = 1f;
        let _e473 = azar_u0028_f1_u003b_f1_u003b((&param_27), (&param_28));
        local_1 = (vec2<f32>(_e471, _e473) * 60f);
    } else {
        local_1 = vec2<f32>(0f, 0f);
    }
    let _e476 = local_1;
    sv = _e476;
    let _e477 = (*outSize);
    let _e479 = mx;
    hx = ((_e477 * 0.5f) / vec2(_e479));
    let _e482 = fuv;
    let _e485 = (*outSize);
    let _e487 = mx;
    Q = (((_e482 - vec2(0.5f)) * _e485) / vec2(_e487));
    let _e490 = (*leakType);
    ty = i32((_e490 + 0.5f));
    let _e493 = (*leakAngle);
    a0_ = (_e493 * 0.017453292f);
    let _e495 = a0_;
    let _e497 = a0_;
    dir = vec2<f32>(cos(_e495), -(sin(_e497)));
    let _e502 = dir[1u];
    let _e505 = dir[0u];
    per = vec2<f32>(-(_e502), _e505);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e507 = ty;
    if (_e507 == 0i) {
        i_2 = 0i;
        loop {
            let _e509 = i_2;
            if (_e509 < 2i) {
                let _e511 = i_2;
                fi = f32(_e511);
                let _e513 = a0_;
                let _e514 = fi;
                ang = (_e513 + (_e514 * 2.4f));
                let _e517 = ang;
                let _e519 = ang;
                dr = vec2<f32>(cos(_e517), -(sin(_e519)));
                let _e523 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e523 * 0.6f));
                let _e526 = fuv;
                let _e527 = sc;
                let _e529 = (*outSize);
                let _e531 = mx;
                q = (((_e526 - _e527) * _e529) / vec2(_e531));
                let _e534 = q;
                dist = length(_e534);
                let _e536 = q;
                let _e538 = dr[1u];
                let _e541 = dr[0u];
                along = dot(_e536, vec2<f32>(-(_e538), _e541));
                let _e544 = q;
                let _e545 = dr;
                radial = dot(_e544, _e545);
                let _e547 = q;
                let _e551 = fi;
                let _e555 = sv;
                let _e557 = fi;
                param_29 = ((((_e547 * 3f) + vec2(11f)) + vec2((_e551 * 17f))) + _e555);
                param_30 = 0.9f;
                param_31 = (5f + _e557);
                let _e559 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_29), (&param_30), (&param_31));
                n1_ = _e559;
                let _e560 = along;
                let _e562 = radial;
                let _e565 = fi;
                let _e569 = sv;
                let _e571 = fi;
                param_32 = ((vec2<f32>((_e560 * 5f), (_e562 * 0.8f)) + vec2((_e565 * 13f))) + _e569);
                param_33 = 0.8f;
                param_34 = (9f + _e571);
                let _e573 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_32), (&param_33), (&param_34));
                streak = _e573;
                let _e574 = dist;
                prof = exp((-(_e574) * 2.7f));
                let _e578 = prof;
                let _e579 = n1_;
                let _e584 = streak;
                let _e589 = (*leak);
                let _e592 = fi;
                L_1 = (((((_e578 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e579)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e584)))) * _e589) * 1.4f) / (1f + (0.9f * _e592)));
                let _e596 = (*leakHue);
                let _e597 = fi;
                let _e600 = L_1;
                param_35 = _e600;
                param_36 = (_e596 + (_e597 * 28f));
                let _e601 = leakColor_u0028_f1_u003b_f1_u003b((&param_35), (&param_36));
                param_37 = _e601;
                let _e602 = toLin22_u0028_vf3_u003b((&param_37));
                let _e603 = L_1;
                let _e606 = acc_1;
                acc_1 = (_e606 + ((_e602 * _e603) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e608 = i_2;
                i_2 = (_e608 + 1i);
            }
        }
    } else {
        let _e610 = ty;
        if (_e610 == 1i) {
            let _e613 = hx[0u];
            let _e615 = dir[0u];
            let _e620 = hx[1u];
            let _e622 = dir[1u];
            tt = min((_e613 / max(abs(_e615), 0.001f)), (_e620 / max(abs(_e622), 0.001f)));
            let _e627 = dir;
            let _e628 = tt;
            sc_1 = ((_e627 * _e628) * 1.02f);
            let _e631 = Q;
            let _e632 = sc_1;
            dist_1 = length((_e631 - _e632));
            let _e635 = Q;
            let _e639 = sv;
            param_38 = (((_e635 * 2.4f) + vec2(7f)) + _e639);
            param_39 = 0.9f;
            param_40 = 21f;
            let _e641 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_38), (&param_39), (&param_40));
            n1_1 = _e641;
            let _e642 = dist_1;
            let _e647 = n1_1;
            let _e652 = (*leak);
            L_2 = (((exp(-(pow((_e642 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e647)))) * _e652) * 1.7f);
            let _e655 = L_2;
            param_41 = _e655;
            let _e656 = (*leakHue);
            param_42 = _e656;
            let _e657 = leakColor_u0028_f1_u003b_f1_u003b((&param_41), (&param_42));
            param_43 = _e657;
            let _e658 = toLin22_u0028_vf3_u003b((&param_43));
            let _e659 = L_2;
            let _e662 = acc_1;
            acc_1 = (_e662 + ((_e658 * _e659) * 0.8f));
        } else {
            let _e664 = ty;
            if (_e664 == 2i) {
                let _e666 = Q;
                let _e667 = dir;
                sp = dot(_e666, _e667);
                let _e669 = Q;
                let _e670 = per;
                tp = dot(_e669, _e670);
                let _e672 = sp;
                z1_ = ((_e672 - 0.27f) / 0.085f);
                let _e675 = sp;
                z2_ = ((_e675 - 0.27f) / 0.34f);
                let _e678 = z1_;
                let _e680 = z1_;
                let _e683 = z2_;
                let _e685 = z2_;
                band = (exp((-(_e678) * _e680)) + (0.35f * exp((-(_e683) * _e685))));
                let _e690 = tp;
                let _e695 = sv;
                param_44 = ((vec2<f32>((_e690 * 3.2f), 0.5f) + vec2(31f)) + _e695);
                param_45 = 0.8f;
                param_46 = 31f;
                let _e697 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_44), (&param_45), (&param_46));
                v_1 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e697)));
                let _e701 = band;
                let _e702 = v_1;
                let _e704 = tp;
                let _e709 = (*leak);
                L_3 = ((((_e701 * _e702) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e704)))) * _e709) * 1.4f);
                let _e712 = (*leakHue);
                let _e713 = sp;
                let _e716 = L_3;
                param_47 = _e716;
                param_48 = (_e712 + (14f * _e713));
                let _e717 = leakColor_u0028_f1_u003b_f1_u003b((&param_47), (&param_48));
                param_49 = _e717;
                let _e718 = toLin22_u0028_vf3_u003b((&param_49));
                let _e719 = L_3;
                let _e722 = acc_1;
                acc_1 = (_e722 + ((_e718 * _e719) * 0.8f));
            } else {
                let _e724 = ty;
                if (_e724 == 3i) {
                    let _e727 = hx[0u];
                    let _e729 = dir[0u];
                    let _e734 = hx[1u];
                    let _e736 = dir[1u];
                    tt_1 = min((_e727 / max(abs(_e729), 0.001f)), (_e734 / max(abs(_e736), 0.001f)));
                    let _e741 = dir;
                    let _e742 = tt_1;
                    sc_2 = ((_e741 * _e742) * 1.05f);
                    let _e745 = dir;
                    ax = -(_e745);
                    let _e747 = Q;
                    let _e748 = sc_2;
                    r = (_e747 - _e748);
                    let _e750 = r;
                    let _e751 = ax;
                    along_1 = dot(_e750, _e751);
                    let _e753 = r;
                    let _e755 = ax[1u];
                    let _e758 = ax[0u];
                    lat = dot(_e753, vec2<f32>(-(_e755), _e758));
                    let _e761 = along_1;
                    w = (0.035f + (0.16f * max(_e761, 0f)));
                    let _e765 = lat;
                    let _e767 = along_1;
                    let _e772 = sv;
                    param_50 = ((vec2<f32>((_e765 * 7f), (_e767 * 2f)) + vec2(41f)) + _e772);
                    param_51 = 0.8f;
                    param_52 = 33f;
                    let _e774 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_50), (&param_51), (&param_52));
                    n1_2 = _e774;
                    let _e775 = lat;
                    let _e776 = w;
                    zl = (_e775 / _e776);
                    let _e778 = zl;
                    let _e780 = zl;
                    let _e783 = along_1;
                    let _e789 = along_1;
                    let _e792 = n1_2;
                    let _e797 = (*leak);
                    L_4 = (((((exp((-(_e778) * _e780)) * exp((-(max(_e783, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e789)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e792)))) * _e797) * 2f);
                    let _e800 = (*leakHue);
                    let _e801 = along_1;
                    let _e804 = L_4;
                    param_53 = _e804;
                    param_54 = (_e800 + (20f * _e801));
                    let _e805 = leakColor_u0028_f1_u003b_f1_u003b((&param_53), (&param_54));
                    param_55 = _e805;
                    let _e806 = toLin22_u0028_vf3_u003b((&param_55));
                    let _e807 = L_4;
                    let _e810 = acc_1;
                    acc_1 = (_e810 + ((_e806 * _e807) * 0.8f));
                } else {
                    let _e812 = ty;
                    if (_e812 == 4i) {
                        let _e814 = Q;
                        let _e815 = dir;
                        let _e817 = dir;
                        let _e819 = hx;
                        sp_1 = (dot(_e814, _e815) / max(dot(abs(_e817), _e819), 0.001f));
                        let _e823 = Q;
                        let _e827 = sv;
                        param_56 = (((_e823 * 1.7f) + vec2(3f)) + _e827);
                        param_57 = 1f;
                        param_58 = 41f;
                        let _e829 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_56), (&param_57), (&param_58));
                        n1_3 = _e829;
                        let _e830 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e830);
                        let _e832 = sm;
                        let _e833 = sm;
                        let _e835 = n1_3;
                        let _e840 = (*leak);
                        L_5 = ((((_e832 * _e833) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e835)))) * _e840) * 1.15f);
                        let _e843 = (*leakHue);
                        let _e844 = sp_1;
                        let _e847 = L_5;
                        param_59 = _e847;
                        param_60 = (_e843 + (22f * _e844));
                        let _e848 = leakColor_u0028_f1_u003b_f1_u003b((&param_59), (&param_60));
                        param_61 = _e848;
                        let _e849 = toLin22_u0028_vf3_u003b((&param_61));
                        let _e850 = L_5;
                        let _e853 = acc_1;
                        acc_1 = (_e853 + ((_e849 * _e850) * 0.8f));
                    } else {
                        let _e855 = ty;
                        if (_e855 == 6i) {
                            let _e857 = (*leakSeed);
                            s = (_e857 + 1f);
                            let _e859 = (*leakSeed);
                            param_62 = _e859;
                            param_63 = 2f;
                            let _e860 = azar_u0028_f1_u003b_f1_u003b((&param_62), (&param_63));
                            ns = (1i + i32(floor((_e860 * 2.999f))));
                            i_3 = 0i;
                            loop {
                                let _e865 = i_3;
                                if (_e865 < 3i) {
                                    let _e867 = i_3;
                                    let _e868 = ns;
                                    if (_e867 >= _e868) {
                                        break;
                                    }
                                    let _e870 = i_3;
                                    fi_1 = f32(_e870);
                                    let _e872 = fi_1;
                                    k_1 = (10f * _e872);
                                    let _e874 = a0_;
                                    let _e875 = k_1;
                                    let _e878 = (*leakSeed);
                                    param_64 = _e878;
                                    param_65 = (3f + (1.2f * _e875));
                                    let _e879 = azar_u0028_f1_u003b_f1_u003b((&param_64), (&param_65));
                                    let _e883 = fi_1;
                                    let _e884 = k_1;
                                    let _e887 = (*leakSeed);
                                    param_66 = _e887;
                                    param_67 = (4f + (1.2f * _e884));
                                    let _e888 = azar_u0028_f1_u003b_f1_u003b((&param_66), (&param_67));
                                    ang_1 = ((_e874 + ((_e879 - 0.5f) * 5.4f)) + (_e883 * (1.5f + (1.8f * _e888))));
                                    let _e893 = ang_1;
                                    let _e895 = ang_1;
                                    dr_1 = vec2<f32>(cos(_e893), -(sin(_e895)));
                                    let _e900 = hx[0u];
                                    let _e902 = dr_1[0u];
                                    let _e907 = hx[1u];
                                    let _e909 = dr_1[1u];
                                    tt_2 = min((_e900 / max(abs(_e902), 0.001f)), (_e907 / max(abs(_e909), 0.001f)));
                                    let _e914 = dr_1;
                                    let _e915 = tt_2;
                                    let _e917 = k_1;
                                    let _e920 = (*leakSeed);
                                    param_68 = _e920;
                                    param_69 = (5f + (1.2f * _e917));
                                    let _e921 = azar_u0028_f1_u003b_f1_u003b((&param_68), (&param_69));
                                    sc_3 = ((_e914 * _e915) * mix(0.8f, 1.14f, _e921));
                                    let _e924 = k_1;
                                    let _e927 = (*leakSeed);
                                    param_70 = _e927;
                                    param_71 = (6f + (1.2f * _e924));
                                    let _e928 = azar_u0028_f1_u003b_f1_u003b((&param_70), (&param_71));
                                    phi = (_e928 * 6.2832f);
                                    let _e930 = k_1;
                                    let _e933 = (*leakSeed);
                                    param_72 = _e933;
                                    param_73 = (7f + (1.2f * _e930));
                                    let _e934 = azar_u0028_f1_u003b_f1_u003b((&param_72), (&param_73));
                                    st = _e934;
                                    let _e935 = phi;
                                    let _e937 = phi;
                                    e1_ = vec2<f32>(cos(_e935), sin(_e937));
                                    let _e941 = e1_[1u];
                                    let _e944 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e941), _e944);
                                    let _e946 = k_1;
                                    let _e949 = (*leakSeed);
                                    param_74 = _e949;
                                    param_75 = (8f + (1.2f * _e946));
                                    let _e950 = azar_u0028_f1_u003b_f1_u003b((&param_74), (&param_75));
                                    ra = mix(0.12f, 0.52f, _e950);
                                    let _e952 = ra;
                                    let _e953 = k_1;
                                    let _e956 = (*leakSeed);
                                    param_76 = _e956;
                                    param_77 = (9f + (1.2f * _e953));
                                    let _e957 = azar_u0028_f1_u003b_f1_u003b((&param_76), (&param_77));
                                    rb = (_e952 * mix(0.22f, 1f, _e957));
                                    let _e960 = st;
                                    let _e962 = st;
                                    if ((_e960 > 0.34f) && (_e962 < 0.67f)) {
                                        let _e965 = k_1;
                                        let _e968 = (*leakSeed);
                                        param_78 = _e968;
                                        param_79 = (10f + (1.2f * _e965));
                                        let _e969 = azar_u0028_f1_u003b_f1_u003b((&param_78), (&param_79));
                                        ra = mix(0.55f, 1.1f, _e969);
                                        let _e971 = k_1;
                                        let _e974 = (*leakSeed);
                                        param_80 = _e974;
                                        param_81 = (11f + (1.2f * _e971));
                                        let _e975 = azar_u0028_f1_u003b_f1_u003b((&param_80), (&param_81));
                                        rb = mix(0.035f, 0.11f, _e975);
                                    }
                                    let _e977 = Q;
                                    let _e978 = sc_3;
                                    q_1 = (_e977 - _e978);
                                    let _e980 = q_1;
                                    let _e981 = e1_;
                                    let _e983 = ra;
                                    uu = (dot(_e980, _e981) / _e983);
                                    let _e985 = q_1;
                                    let _e986 = e2_;
                                    let _e988 = rb;
                                    vv = (dot(_e985, _e986) / _e988);
                                    let _e990 = uu;
                                    let _e991 = uu;
                                    let _e993 = vv;
                                    let _e994 = vv;
                                    d2_ = ((_e990 * _e991) + (_e993 * _e994));
                                    let _e997 = d2_;
                                    lobe = exp((-(pow(_e997, 0.8f)) * 1.3f));
                                    let _e1002 = st;
                                    if (_e1002 >= 0.67f) {
                                        let _e1004 = k_1;
                                        let _e1007 = (*leakSeed);
                                        param_82 = _e1007;
                                        param_83 = (12f + (1.2f * _e1004));
                                        let _e1008 = azar_u0028_f1_u003b_f1_u003b((&param_82), (&param_83));
                                        R = mix(0.22f, 0.42f, _e1008);
                                        let _e1010 = d2_;
                                        let _e1012 = ra;
                                        let _e1014 = R;
                                        zr = (((sqrt(_e1010) * _e1012) - _e1014) / 0.05f);
                                        let _e1017 = lobe;
                                        let _e1019 = zr;
                                        let _e1021 = zr;
                                        let _e1025 = d2_;
                                        lobe = ((0.8f * _e1017) + ((0.5f * exp((-(_e1019) * _e1021))) * exp((-(_e1025) * 0.25f))));
                                    }
                                    let _e1031 = uu;
                                    let _e1033 = vv;
                                    let _e1038 = fi_1;
                                    let _e1042 = sv;
                                    let _e1044 = fi_1;
                                    param_84 = (((vec2<f32>((_e1031 * 2.2f), (_e1033 * 3.4f)) + vec2(60f)) + vec2((_e1038 * 9f))) + _e1042);
                                    param_85 = 0.85f;
                                    param_86 = (61f + (_e1044 * 7f));
                                    let _e1047 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_84), (&param_85), (&param_86));
                                    n1_4 = _e1047;
                                    let _e1048 = k_1;
                                    let _e1051 = (*leakSeed);
                                    param_87 = _e1051;
                                    param_88 = (13f + (1.2f * _e1048));
                                    let _e1052 = azar_u0028_f1_u003b_f1_u003b((&param_87), (&param_88));
                                    let _e1054 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1052) / (1f + (0.55f * _e1054)));
                                    let _e1058 = lobe;
                                    let _e1059 = n1_4;
                                    let _e1064 = amp;
                                    let _e1066 = (*leak);
                                    L_6 = ((((_e1058 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1059)))) * _e1064) * _e1066) * 1.7f);
                                    let _e1069 = (*leakHue);
                                    let _e1070 = k_1;
                                    let _e1073 = (*leakSeed);
                                    param_89 = _e1073;
                                    param_90 = (14f + (1.2f * _e1070));
                                    let _e1074 = azar_u0028_f1_u003b_f1_u003b((&param_89), (&param_90));
                                    hue = (_e1069 + ((_e1074 - 0.5f) * 80f));
                                    let _e1078 = L_6;
                                    param_91 = _e1078;
                                    let _e1079 = hue;
                                    param_92 = _e1079;
                                    let _e1080 = leakColor_u0028_f1_u003b_f1_u003b((&param_91), (&param_92));
                                    param_93 = _e1080;
                                    let _e1081 = toLin22_u0028_vf3_u003b((&param_93));
                                    let _e1082 = L_6;
                                    let _e1085 = acc_1;
                                    acc_1 = (_e1085 + ((_e1081 * _e1082) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1087 = i_3;
                                    i_3 = (_e1087 + 1i);
                                }
                            }
                        } else {
                            let _e1090 = hx[0u];
                            let _e1092 = Q[0u];
                            let _e1096 = hx[1u];
                            let _e1098 = Q[1u];
                            e = min((_e1090 - abs(_e1092)), (_e1096 - abs(_e1098)));
                            let _e1103 = Q[1u];
                            let _e1105 = Q[0u];
                            an = atan2(_e1103, _e1105);
                            let _e1107 = Q;
                            let _e1108 = Q;
                            ud = (_e1107 / vec2(max(length(_e1108), 0.001f)));
                            let _e1113 = ud;
                            let _e1115 = e;
                            let _e1117 = e;
                            let _e1124 = sv;
                            param_94 = ((((_e1113 * 2.4f) + vec2<f32>((_e1115 * 4f), (-(_e1117) * 2.6f))) + vec2(17f)) + _e1124);
                            param_95 = 0.8f;
                            param_96 = 51f;
                            let _e1126 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_94), (&param_95), (&param_96));
                            n1_5 = _e1126;
                            let _e1127 = Q;
                            let _e1131 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1127 + vec2(0.0001f))), _e1131), -1f, 1f)));
                            let _e1136 = e;
                            let _e1141 = n1_5;
                            let _e1146 = side;
                            let _e1148 = (*leak);
                            L_7 = ((((exp((-(max(_e1136, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1141)))) * _e1146) * _e1148) * 1.15f);
                            let _e1151 = (*leakHue);
                            let _e1152 = an;
                            let _e1156 = L_7;
                            param_97 = _e1156;
                            param_98 = (_e1151 + (30f * sin(_e1152)));
                            let _e1157 = leakColor_u0028_f1_u003b_f1_u003b((&param_97), (&param_98));
                            param_99 = _e1157;
                            let _e1158 = toLin22_u0028_vf3_u003b((&param_99));
                            let _e1159 = L_7;
                            let _e1162 = acc_1;
                            acc_1 = (_e1162 + ((_e1158 * _e1159) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1164 = acc_1;
    return _e1164;
}

fn l2s_u0028_vf3_u003b(v_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_100: f32;
    var param_101: f32;
    var param_102: f32;

    let _e298 = (*v_2)[0u];
    param_100 = max(_e298, 0f);
    let _e300 = l2s1_u0028_f1_u003b((&param_100));
    let _e302 = (*v_2)[1u];
    param_101 = max(_e302, 0f);
    let _e304 = l2s1_u0028_f1_u003b((&param_101));
    let _e306 = (*v_2)[2u];
    param_102 = max(_e306, 0f);
    let _e308 = l2s1_u0028_f1_u003b((&param_102));
    return vec3<f32>(_e300, _e304, _e308);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_1: ptr<function, vec3<f32>>, k_2: ptr<function, f32>) -> vec3<f32> {
    var l_3: f32;

    let _e296 = (*r_1);
    (*r_1) = clamp(_e296, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e298 = (*r_1);
    l_3 = dot(_e298, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e300 = l_3;
    let _e302 = (*r_1);
    let _e303 = l_3;
    let _e306 = (*k_2);
    return clamp((vec3(_e300) + ((_e302 - vec3(_e303)) * _e306)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_1: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_4: vec3<f32>;
    var y2_: vec3<f32>;

    let _e297 = (*y_1);
    l_4 = log2((max(_e297, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e302 = l_4;
    let _e303 = (*contrast);
    y2_ = (exp2((_e302 * _e303)) * 0.18f);
    let _e307 = y2_;
    return (max((_e307 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_1: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    let _e295 = (*e_1);
    let _e296 = (*k_3);
    let _e297 = (*e_1);
    return (_e295 / (vec3(1f) + (_e297 * _e296)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_2: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e295 = (*y_2);
    let _e296 = (*k_4);
    let _e297 = (*y_2);
    return (_e295 / (vec3(1f) - (clamp(_e297, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e296)));
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_10: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_1: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
    var B_1: vec3<f32>;
    var param_103: vec3<f32>;
    var T: vec3<f32>;
    var param_104: vec3<f32>;
    var k_5: f32;
    var E: vec3<f32>;
    var param_105: vec3<f32>;
    var param_106: f32;
    var param_107: vec3<f32>;
    var param_108: f32;
    var r_2: vec3<f32>;
    var param_109: vec3<f32>;
    var param_110: f32;
    var param_111: vec3<f32>;
    var param_112: f32;
    var param_113: vec3<f32>;
    var param_114: f32;
    var k_6: f32;
    var sky: vec3<f32>;
    var Ti: vec3<f32>;
    var param_115: vec3<f32>;
    var param_116: f32;
    var inside: vec3<f32>;
    var param_117: vec3<f32>;
    var param_118: f32;
    var outside: vec3<f32>;
    var param_119: vec3<f32>;
    var param_120: f32;
    var E_1: vec3<f32>;
    var param_121: vec3<f32>;
    var param_122: f32;
    var param_123: vec3<f32>;
    var param_124: f32;
    var param_125: vec3<f32>;
    var param_126: f32;
    var param_127: vec3<f32>;
    var param_128: f32;
    var param_129: vec3<f32>;
    var param_130: f32;
    var H: vec3<f32>;
    var param_131: vec3<f32>;
    var param_132: f32;
    var param_133: vec3<f32>;
    var param_134: f32;
    var b2_: vec3<f32>;
    var param_135: vec3<f32>;
    var t2_: vec3<f32>;
    var param_136: vec3<f32>;
    var param_137: vec3<f32>;
    var param_138: vec3<f32>;

    let _e349 = (*c_10);
    param_103 = clamp(_e349, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e351 = s2l_u0028_vf3_u003b((&param_103));
    B_1 = _e351;
    let _e352 = (*S_1);
    param_104 = clamp(_e352, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e354 = s2l_u0028_vf3_u003b((&param_104));
    T = _e354;
    let _e355 = (*mode);
    let _e357 = (*mode);
    if ((_e355 == 15i) || (_e357 == 16i)) {
        let _e360 = (*mode);
        k_5 = select(0.55f, 0.82f, (_e360 == 15i));
        let _e363 = B_1;
        param_105 = _e363;
        let _e364 = k_5;
        param_106 = _e364;
        let _e365 = deExpand_u0028_vf3_u003b_f1_u003b((&param_105), (&param_106));
        let _e367 = (*Dp)[2u];
        let _e370 = T;
        param_107 = _e370;
        let _e371 = k_5;
        param_108 = _e371;
        let _e372 = deExpand_u0028_vf3_u003b_f1_u003b((&param_107), (&param_108));
        let _e374 = (*Dp)[1u];
        let _e377 = (*w_1);
        E = ((_e365 * exp2(_e367)) + ((_e372 * exp2(_e374)) * _e377));
        let _e380 = E;
        param_109 = _e380;
        let _e381 = k_5;
        param_110 = _e381;
        let _e382 = deCompress_u0028_vf3_u003b_f1_u003b((&param_109), (&param_110));
        let _e383 = (*mode);
        param_111 = _e382;
        param_112 = select(1.2544f, 1.12f, (_e383 == 15i));
        let _e386 = dePrint_u0028_vf3_u003b_f1_u003b((&param_111), (&param_112));
        r_2 = _e386;
        let _e387 = (*mode);
        let _e390 = r_2;
        param_113 = _e390;
        param_114 = select(1.232f, 1.12f, (_e387 == 15i));
        let _e391 = deSat_u0028_vf3_u003b_f1_u003b((&param_113), (&param_114));
        r_2 = _e391;
    } else {
        let _e392 = (*mode);
        if (_e392 == 22i) {
            k_6 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e394 = T;
            param_115 = _e394;
            let _e395 = k_6;
            param_116 = _e395;
            let _e396 = deExpand_u0028_vf3_u003b_f1_u003b((&param_115), (&param_116));
            let _e397 = (*w_1);
            Ti = (_e396 * _e397);
            let _e399 = B_1;
            param_117 = _e399;
            let _e400 = k_6;
            param_118 = _e400;
            let _e401 = deExpand_u0028_vf3_u003b_f1_u003b((&param_117), (&param_118));
            let _e403 = (*Dp)[2u];
            let _e407 = Ti;
            let _e409 = (*Dp)[1u];
            inside = ((_e401 * exp2((-2f + _e403))) + (_e407 * exp2((-0.25f + _e409))));
            let _e414 = sky;
            param_119 = _e414;
            let _e415 = k_6;
            param_120 = _e415;
            let _e416 = deExpand_u0028_vf3_u003b_f1_u003b((&param_119), (&param_120));
            let _e417 = Ti;
            let _e419 = (*Dp)[1u];
            outside = (_e416 + (_e417 * exp2((-2.5f + _e419))));
            let _e424 = outside;
            let _e425 = inside;
            let _e426 = (*pm);
            E_1 = mix(_e424, _e425, vec3(clamp(_e426, 0f, 1f)));
            let _e430 = E_1;
            param_121 = _e430;
            let _e431 = k_6;
            param_122 = _e431;
            let _e432 = deCompress_u0028_vf3_u003b_f1_u003b((&param_121), (&param_122));
            param_123 = _e432;
            param_124 = 1.15f;
            let _e433 = dePrint_u0028_vf3_u003b_f1_u003b((&param_123), (&param_124));
            param_125 = _e433;
            param_126 = 1.1f;
            let _e434 = deSat_u0028_vf3_u003b_f1_u003b((&param_125), (&param_126));
            r_2 = _e434;
        } else {
            let _e435 = (*mode);
            if (_e435 == 17i) {
                let _e437 = B_1;
                let _e438 = T;
                let _e440 = (*Dp)[1u];
                let _e447 = (*w_1);
                r_2 = (_e437 * (vec3(1f) + ((clamp((_e438 * exp2((_e440 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e447)));
                let _e452 = r_2;
                param_127 = clamp(_e452, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_128 = 1.064f;
                let _e454 = dePrint_u0028_vf3_u003b_f1_u003b((&param_127), (&param_128));
                param_129 = _e454;
                param_130 = 1.12f;
                let _e455 = deSat_u0028_vf3_u003b_f1_u003b((&param_129), (&param_130));
                r_2 = _e455;
            } else {
                let _e456 = (*mode);
                if (_e456 == 18i) {
                    let _e458 = B_1;
                    let _e460 = T;
                    let _e462 = B_1;
                    let _e463 = T;
                    H = (((_e458 * 2f) * _e460) / max((_e462 + _e463), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e467 = B_1;
                    let _e468 = H;
                    let _e469 = (*w_1);
                    param_131 = mix(_e467, _e468, vec3(_e469));
                    param_132 = 1.12f;
                    let _e472 = dePrint_u0028_vf3_u003b_f1_u003b((&param_131), (&param_132));
                    param_133 = _e472;
                    param_134 = 1.12f;
                    let _e473 = deSat_u0028_vf3_u003b_f1_u003b((&param_133), (&param_134));
                    r_2 = _e473;
                } else {
                    let _e474 = (*c_10);
                    param_135 = _e474;
                    let _e475 = toLin22_u0028_vf3_u003b((&param_135));
                    let _e477 = (*Dp)[2u];
                    b2_ = (_e475 * exp2(_e477));
                    let _e480 = (*S_1);
                    param_136 = clamp(_e480, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e482 = toLin22_u0028_vf3_u003b((&param_136));
                    let _e484 = (*Dp)[1u];
                    t2_ = (_e482 * exp2(_e484));
                    let _e487 = (*mode);
                    if (_e487 == 19i) {
                        let _e489 = b2_;
                        let _e490 = b2_;
                        let _e491 = t2_;
                        let _e494 = (*w_1);
                        r_2 = mix(_e489, ((_e490 + _e491) * 0.5f), vec3(_e494));
                    } else {
                        let _e497 = (*mode);
                        if (_e497 == 20i) {
                            let _e499 = b2_;
                            let _e500 = b2_;
                            let _e501 = t2_;
                            let _e503 = (*w_1);
                            r_2 = mix(_e499, max(_e500, _e501), vec3(_e503));
                        } else {
                            let _e506 = b2_;
                            let _e507 = b2_;
                            let _e508 = t2_;
                            let _e510 = (*w_1);
                            r_2 = mix(_e506, min(_e507, _e508), vec3(_e510));
                        }
                    }
                    let _e513 = r_2;
                    param_137 = _e513;
                    let _e514 = toSrgb22_u0028_vf3_u003b((&param_137));
                    return _e514;
                }
            }
        }
    }
    let _e515 = r_2;
    param_138 = _e515;
    let _e516 = l2s_u0028_vf3_u003b((&param_138));
    return _e516;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_4: ptr<function, i32>, uv_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>) -> vec4<f32> {
    let _e296 = (*i_4);
    if (_e296 == 0i) {
        let _e298 = (*uv_1);
        let _e299 = (*lod_1);
        let _e300 = textureSampleLevel(T_ly0_, sLin, _e298, _e299);
        return _e300;
    }
    let _e301 = (*i_4);
    if (_e301 == 1i) {
        let _e303 = (*uv_1);
        let _e304 = (*lod_1);
        let _e305 = textureSampleLevel(T_ly1_, sLin, _e303, _e304);
        return _e305;
    }
    let _e306 = (*i_4);
    if (_e306 == 2i) {
        let _e308 = (*uv_1);
        let _e309 = (*lod_1);
        let _e310 = textureSampleLevel(T_ly2_, sLin, _e308, _e309);
        return _e310;
    }
    let _e311 = (*uv_1);
    let _e312 = (*lod_1);
    let _e313 = textureSampleLevel(T_ly3_, sLin, _e311, _e312);
    return _e313;
}

fn applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b(c_11: ptr<function, vec3<f32>>, fuvDown_1: ptr<function, vec2<f32>>, stage: ptr<function, i32>, outSize_1: ptr<function, vec2<f32>>, dustLod: ptr<function, f32>, pm_1: ptr<function, f32>) -> vec3<f32> {
    var fuv_1: vec2<f32>;
    var nl: i32;
    var i_5: i32;
    var A: vec4<f32>;
    var kind: i32;
    var mode_1: i32;
    var op: f32;
    var Bp: vec4<f32>;
    var Cp: vec4<f32>;
    var Dp_1: vec4<f32>;
    var Bc: vec3<f32>;
    var S_2: vec3<f32>;
    var a_2: f32;
    var sz: vec2<f32>;
    var q_2: vec2<f32>;
    var cs: f32;
    var sn: f32;
    var s0_: f32;
    var lp: vec2<f32>;
    var lod_2: f32;
    var tuv: vec2<f32>;
    var T_1: vec4<f32>;
    var param_139: i32;
    var param_140: vec2<f32>;
    var param_141: f32;
    var e_2: f32;
    var cov: f32;
    var param_142: i32;
    var param_143: vec3<f32>;
    var param_144: vec3<f32>;
    var param_145: f32;
    var param_146: vec4<f32>;
    var param_147: f32;
    var L_8: vec3<f32>;
    var param_148: vec2<f32>;
    var param_149: vec2<f32>;
    var param_150: f32;
    var param_151: f32;
    var param_152: f32;
    var param_153: f32;
    var param_154: f32;
    var param_155: vec3<f32>;
    var param_156: i32;
    var param_157: vec2<f32>;
    var param_158: f32;
    var D_1: vec4<f32>;
    var param_159: i32;
    var param_160: vec2<f32>;
    var param_161: f32;
    var amt: f32;
    var w1_: f32;
    var w2_: f32;
    var lt: f32;
    var dk: f32;
    var param_162: i32;
    var param_163: vec3<f32>;
    var param_164: vec3<f32>;
    var param_165: i32;
    var param_166: vec3<f32>;
    var param_167: vec3<f32>;

    let _e360 = (*fuvDown_1)[0u];
    let _e362 = (*fuvDown_1)[1u];
    fuv_1 = vec2<f32>(_e360, (1f - _e362));
    let _e368 = unnamed_2.B_LY[0i][0u];
    nl = i32((_e368 + 0.5f));
    i_5 = 0i;
    loop {
        let _e371 = i_5;
        if (_e371 < 4i) {
            let _e373 = i_5;
            let _e374 = nl;
            if (_e373 >= _e374) {
                break;
            }
            let _e376 = i_5;
            let _e380 = unnamed_2.B_LY[(1i + _e376)];
            A = _e380;
            let _e382 = A[3u];
            let _e385 = (*stage);
            if (i32((_e382 + 0.5f)) != _e385) {
                continue;
            }
            let _e388 = A[0u];
            kind = i32((_e388 + 0.5f));
            let _e392 = A[2u];
            mode_1 = i32((_e392 + 0.5f));
            let _e396 = A[1u];
            op = _e396;
            let _e397 = i_5;
            let _e401 = unnamed_2.B_LY[(5i + _e397)];
            Bp = _e401;
            let _e402 = i_5;
            let _e406 = unnamed_2.B_LY[(9i + _e402)];
            Cp = _e406;
            let _e407 = i_5;
            let _e411 = unnamed_2.B_LY[(13i + _e407)];
            Dp_1 = _e411;
            let _e412 = (*c_11);
            Bc = clamp(_e412, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_2 = 0f;
            let _e414 = kind;
            if (_e414 == 0i) {
                let _e416 = Cp;
                sz = _e416.zw;
                let _e418 = fuv_1;
                let _e421 = (*outSize_1);
                let _e423 = Bp;
                let _e425 = (*outSize_1);
                q_2 = (((_e418 - vec2(0.5f)) * _e421) - (_e423.zw * _e425));
                let _e429 = Bp[1u];
                cs = cos(_e429);
                let _e432 = Bp[1u];
                sn = sin(_e432);
                let _e434 = cs;
                let _e436 = q_2[0u];
                let _e438 = sn;
                let _e440 = q_2[1u];
                let _e443 = sn;
                let _e446 = q_2[0u];
                let _e448 = cs;
                let _e450 = q_2[1u];
                q_2 = vec2<f32>(((_e434 * _e436) + (_e438 * _e440)), ((-(_e443) * _e446) + (_e448 * _e450)));
                let _e455 = (*outSize_1)[0u];
                let _e457 = sz[0u];
                let _e460 = (*outSize_1)[1u];
                let _e462 = sz[1u];
                let _e466 = Bp[0u];
                s0_ = (max((_e455 / _e457), (_e460 / _e462)) * _e466);
                let _e468 = q_2;
                let _e469 = s0_;
                let _e472 = Cp;
                let _e475 = sz;
                lp = (((_e468 / vec2(_e469)) * _e472.xy) + (_e475 * 0.5f));
                let _e478 = s0_;
                lod_2 = clamp(log2(max((1f / _e478), 1f)), 0f, 12f);
                let _e483 = lp;
                let _e484 = sz;
                tuv = clamp((_e483 / _e484), vec2(0f), vec2(1f));
                let _e490 = tuv[0u];
                let _e492 = tuv[1u];
                let _e495 = i_5;
                param_139 = _e495;
                param_140 = vec2<f32>(_e490, (1f - _e492));
                let _e496 = lod_2;
                param_141 = _e496;
                let _e497 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_139), (&param_140), (&param_141));
                T_1 = _e497;
                let _e499 = lp[0u];
                let _e501 = sz[0u];
                let _e503 = lp[0u];
                let _e507 = lp[1u];
                let _e509 = sz[1u];
                let _e511 = lp[1u];
                e_2 = min(min(_e499, (_e501 - _e503)), min(_e507, (_e509 - _e511)));
                let _e515 = e_2;
                let _e516 = s0_;
                cov = clamp(((_e515 * _e516) + 0.5f), 0f, 1f);
                let _e520 = T_1;
                S_2 = _e520.xyz;
                let _e523 = Dp_1[0u];
                if (_e523 > 0.5f) {
                    let _e525 = S_2;
                    S_2 = vec3(dot(_e525, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e528 = cov;
                let _e530 = T_1[3u];
                a_2 = (_e528 * _e530);
                let _e532 = mode_1;
                if (_e532 >= 15i) {
                    let _e534 = a_2;
                    let _e535 = op;
                    let _e538 = mode_1;
                    param_142 = _e538;
                    let _e539 = (*c_11);
                    param_143 = _e539;
                    let _e540 = S_2;
                    param_144 = _e540;
                    param_145 = clamp((_e534 * _e535), 0f, 1f);
                    let _e541 = Dp_1;
                    param_146 = _e541;
                    let _e542 = (*pm_1);
                    param_147 = _e542;
                    let _e543 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_142), (&param_143), (&param_144), (&param_145), (&param_146), (&param_147));
                    (*c_11) = _e543;
                    continue;
                }
            } else {
                let _e544 = kind;
                if (_e544 == 1i) {
                    let _e546 = (*fuvDown_1);
                    param_148 = _e546;
                    let _e547 = (*outSize_1);
                    param_149 = _e547;
                    let _e549 = Cp[0u];
                    param_150 = _e549;
                    let _e551 = Bp[1u];
                    param_151 = _e551;
                    let _e553 = Bp[3u];
                    param_152 = _e553;
                    let _e555 = Bp[2u];
                    param_153 = _e555;
                    let _e557 = Bp[0u];
                    param_154 = _e557;
                    let _e558 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_148), (&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154));
                    L_8 = _e558;
                    let _e559 = L_8;
                    param_155 = _e559;
                    let _e560 = toSrgb22_u0028_vf3_u003b((&param_155));
                    S_2 = clamp(_e560, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e563 = S_2[0u];
                    let _e565 = S_2[1u];
                    let _e567 = S_2[2u];
                    a_2 = clamp((max(_e563, max(_e565, _e567)) * 2.5f), 0f, 1f);
                } else {
                    let _e572 = kind;
                    if (_e572 == 3i) {
                        let _e574 = (*fuvDown_1);
                        let _e575 = Bp;
                        let _e578 = Bp;
                        let _e581 = i_5;
                        param_156 = _e581;
                        param_157 = ((_e574 - _e575.xy) * _e578.zw);
                        param_158 = 0f;
                        let _e582 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_156), (&param_157), (&param_158));
                        S_2 = _e582.xyz;
                        a_2 = 1f;
                        let _e584 = mode_1;
                        if (_e584 == 0i) {
                            let _e586 = (*c_11);
                            let _e587 = S_2;
                            let _e588 = op;
                            (*c_11) = mix(_e586, _e587, vec3(clamp(_e588, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e592 = fuv_1;
                        let _e593 = (*outSize_1);
                        let _e596 = (*outSize_1)[0u];
                        let _e598 = (*outSize_1)[1u];
                        let _e602 = i_5;
                        param_159 = _e602;
                        param_160 = ((_e592 * _e593) / vec2(max(_e596, _e598)));
                        let _e603 = (*dustLod);
                        param_161 = _e603;
                        let _e604 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_159), (&param_160), (&param_161));
                        D_1 = _e604;
                        let _e606 = Bp[0u];
                        amt = _e606;
                        let _e607 = amt;
                        w1_ = smoothstep(0f, 0.5f, _e607);
                        let _e609 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e609);
                        let _e612 = D_1[0u];
                        let _e613 = w1_;
                        let _e616 = D_1[1u];
                        let _e617 = w2_;
                        lt = clamp(((_e612 * _e613) + (_e616 * _e617)), 0f, 1f);
                        let _e622 = D_1[2u];
                        let _e623 = w1_;
                        let _e626 = D_1[3u];
                        let _e627 = w2_;
                        dk = clamp(((_e622 * _e623) + (_e626 * _e627)), 0f, 1f);
                        let _e631 = (*c_11);
                        let _e632 = mode_1;
                        param_162 = _e632;
                        let _e633 = Bc;
                        param_163 = _e633;
                        param_164 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e634 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_162), (&param_163), (&param_164));
                        let _e635 = lt;
                        let _e636 = amt;
                        let _e640 = op;
                        (*c_11) = mix(_e631, _e634, vec3(clamp(((_e635 * (0.3f + (0.55f * _e636))) * _e640), 0f, 1f)));
                        let _e645 = dk;
                        let _e646 = amt;
                        let _e650 = op;
                        let _e653 = (*c_11);
                        (*c_11) = (_e653 * (1f - ((_e645 * (0.3f + (0.45f * _e646))) * _e650)));
                        continue;
                    }
                }
            }
            let _e655 = (*c_11);
            let _e656 = S_2;
            let _e658 = mode_1;
            param_165 = _e658;
            let _e659 = Bc;
            param_166 = _e659;
            param_167 = clamp(_e656, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e660 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_165), (&param_166), (&param_167));
            let _e661 = a_2;
            let _e662 = op;
            (*c_11) = mix(_e655, _e660, vec3(clamp((_e661 * _e662), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e667 = i_5;
            i_5 = (_e667 + 1i);
        }
    }
    let _e669 = (*c_11);
    return _e669;
}

fn frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b(row: ptr<function, i32>, q_3: ptr<function, vec2<f32>>, h_1: ptr<function, f32>, tw4_: ptr<function, vec4<f32>>, zoom: ptr<function, f32>) -> f32 {
    var texel: f32;
    var tx: f32;
    var ty_1: f32;
    var tw: f32;
    var local_2: f32;
    var local_3: f32;
    var local_4: f32;
    var lod_3: f32;
    var tuv_1: vec2<f32>;

    let _e307 = (*h_1);
    texel = (_e307 / 36f);
    let _e309 = texel;
    if !((_e309 > 0f)) {
        return 0f;
    }
    let _e313 = (*q_3)[0u];
    let _e314 = texel;
    tx = (_e313 / _e314);
    let _e317 = (*q_3)[1u];
    let _e318 = texel;
    ty_1 = (_e317 / _e318);
    let _e320 = (*row);
    if (_e320 == 0i) {
        let _e323 = (*tw4_)[0u];
        local_2 = _e323;
    } else {
        let _e324 = (*row);
        if (_e324 == 1i) {
            let _e327 = (*tw4_)[1u];
            local_3 = _e327;
        } else {
            let _e328 = (*row);
            if (_e328 == 2i) {
                let _e331 = (*tw4_)[2u];
                local_4 = _e331;
            } else {
                let _e333 = (*tw4_)[3u];
                local_4 = _e333;
            }
            let _e334 = local_4;
            local_3 = _e334;
        }
        let _e335 = local_3;
        local_2 = _e335;
    }
    let _e336 = local_2;
    tw = _e336;
    let _e337 = tx;
    let _e339 = tx;
    let _e340 = tw;
    let _e343 = ty_1;
    let _e346 = ty_1;
    if ((((_e337 < 0f) || (_e339 > _e340)) || (_e343 < -14f)) || (_e346 > 48f)) {
        return 0f;
    }
    let _e349 = texel;
    let _e350 = (*zoom);
    lod_3 = max(log2((1f / max((_e349 * _e350), 0.000001f))), 0f);
    let _e356 = tx;
    let _e358 = (*row);
    let _e362 = ty_1;
    tuv_1 = vec2<f32>((_e356 / 4096f), ((((f32(_e358) * 64f) + 50f) - _e362) / 256f));
    let _e366 = tuv_1;
    let _e367 = lod_3;
    let _e368 = textureSampleLevel(T_frTex, frTxtSmp, _e366, _e367);
    return _e368.x;
}

fn fr_hash12_u0028_vf2_u003b(p_4: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e296 = (*p_4)[0u];
    let _e298 = (*p_4)[1u];
    let _e300 = (*p_4)[0u];
    p3_1 = fract((vec3<f32>(_e296, _e298, _e300) * 0.1031f));
    let _e304 = p3_1;
    let _e305 = p3_1;
    let _e310 = p3_1;
    p3_1 = (_e310 + vec3(dot(_e304, (_e305.yzx + vec3(33.33f)))));
    let _e314 = p3_1[0u];
    let _e316 = p3_1[1u];
    let _e319 = p3_1[2u];
    return fract(((_e314 + _e316) * _e319));
}

fn frN_u0028_vf2_u003b(p_5: ptr<function, vec2<f32>>) -> f32 {
    var i_6: vec2<f32>;
    var f_1: vec2<f32>;
    var a_3: f32;
    var param_168: vec2<f32>;
    var param_169: vec2<f32>;
    var b_2: f32;
    var param_170: vec2<f32>;
    var param_171: vec2<f32>;

    let _e302 = (*p_5);
    i_6 = floor(_e302);
    let _e304 = (*p_5);
    f_1 = fract(_e304);
    let _e306 = f_1;
    let _e307 = f_1;
    let _e309 = f_1;
    f_1 = ((_e306 * _e307) * (vec2(3f) - (_e309 * 2f)));
    let _e314 = i_6;
    param_168 = _e314;
    let _e315 = fr_hash12_u0028_vf2_u003b((&param_168));
    let _e316 = i_6;
    param_169 = (_e316 + vec2<f32>(1f, 0f));
    let _e318 = fr_hash12_u0028_vf2_u003b((&param_169));
    let _e320 = f_1[0u];
    a_3 = mix(_e315, _e318, _e320);
    let _e322 = i_6;
    param_170 = (_e322 + vec2<f32>(0f, 1f));
    let _e324 = fr_hash12_u0028_vf2_u003b((&param_170));
    let _e325 = i_6;
    param_171 = (_e325 + vec2<f32>(1f, 1f));
    let _e327 = fr_hash12_u0028_vf2_u003b((&param_171));
    let _e329 = f_1[0u];
    b_2 = mix(_e324, _e327, _e329);
    let _e331 = a_3;
    let _e332 = b_2;
    let _e334 = f_1[1u];
    return mix(_e331, _e332, _e334);
}

fn frFbm_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var s_1: f32;
    var a_4: f32;
    var k_7: i32;
    var param_172: vec2<f32>;

    s_1 = 0f;
    a_4 = 0.5f;
    k_7 = 0i;
    loop {
        let _e298 = k_7;
        if (_e298 < 5i) {
            let _e300 = a_4;
            let _e301 = (*p_6);
            param_172 = _e301;
            let _e302 = frN_u0028_vf2_u003b((&param_172));
            let _e304 = s_1;
            s_1 = (_e304 + (_e300 * _e302));
            let _e306 = (*p_6);
            (*p_6) = ((_e306 * 2.03f) + vec2(17.3f));
            let _e310 = a_4;
            a_4 = (_e310 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e312 = k_7;
            k_7 = (_e312 + 1i);
        }
    }
    let _e314 = s_1;
    return (_e314 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_5: ptr<function, f32>, c_12: ptr<function, vec3<f32>>) {
    var n_2: f32;

    let _e298 = (*A_1);
    let _e299 = (*a_5);
    let _e301 = (*A_1);
    let _e302 = (*a_5);
    n_2 = ((_e298 + _e299) - (_e301 * _e302));
    let _e305 = (*C);
    let _e306 = (*A_1);
    let _e308 = (*a_5);
    let _e311 = (*c_12);
    let _e312 = (*a_5);
    let _e315 = n_2;
    (*C) = ((((_e305 * _e306) * (1f - _e308)) + (_e311 * _e312)) / vec3(max(_e315, 0.0001f)));
    let _e319 = n_2;
    (*A_1) = _e319;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_8: ptr<function, f32>) -> f32 {
    var param_173: vec2<f32>;

    let _e296 = (*seed_2);
    let _e298 = (*k_8);
    let _e301 = (*k_8);
    param_173 = vec2<f32>(((_e296 * 0.731f) + (_e298 * 7.13f)), (_e301 + 1.7f));
    let _e304 = fr_hash12_u0028_vf2_u003b((&param_173));
    return _e304;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
    var t_1: f32;

    let _e297 = (*x_2);
    let _e298 = (*e0_);
    let _e300 = (*e1_1);
    let _e301 = (*e0_);
    t_1 = clamp(((_e297 - _e298) / (_e300 - _e301)), 0f, 1f);
    let _e305 = t_1;
    let _e306 = t_1;
    let _e308 = t_1;
    return ((_e305 * _e306) * (3f - (2f * _e308)));
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_7: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> f32 {
    var q_4: vec2<f32>;

    let _e297 = (*p_7);
    let _e299 = (*hp);
    let _e301 = (*r_3);
    q_4 = ((abs(_e297) - _e299) + vec2(_e301));
    let _e304 = q_4;
    let _e308 = q_4[0u];
    let _e310 = q_4[1u];
    let _e314 = (*r_3);
    return ((length(max(_e304, vec2<f32>(0f, 0f))) + min(max(_e308, _e310), 0f)) - _e314);
}

fn fr_hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p_8: vec3<f32>;

    let _e295 = (*h_2);
    p_8 = (abs(((fract((vec3(_e295) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e305 = p_8;
    return clamp(_e305, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO: ptr<function, vec2<f32>>, cen: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T_2: ptr<function, f32>, st_1: ptr<function, i32>, outSize_2: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom_1: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_9: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_174: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_175: vec2<f32>;
    var param_176: vec2<f32>;
    var param_177: f32;
    var cov_1: f32;
    var param_178: f32;
    var param_179: f32;
    var param_180: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_181: vec2<f32>;
    var param_182: vec2<f32>;
    var param_183: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_5: vec2<f32>;
    var shade: f32;
    var bw: f32;
    var ring: f32;
    var param_184: f32;
    var param_185: f32;
    var param_186: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_187: vec2<f32>;
    var param_188: vec2<f32>;
    var param_189: f32;
    var param_190: f32;
    var param_191: f32;
    var param_192: f32;
    var param_193: vec2<f32>;
    var param_194: vec2<f32>;
    var param_195: f32;
    var param_196: vec2<f32>;
    var param_197: vec2<f32>;
    var param_198: f32;
    var param_199: f32;
    var param_200: f32;
    var param_201: f32;
    var sdW: f32;
    var param_202: vec2<f32>;
    var param_203: vec2<f32>;
    var param_204: f32;
    var sh2_: f32;
    var tA: f32;
    var tC: vec3<f32>;
    var i_7: i32;
    var sx: f32;
    var a_6: f32;
    var v_3: vec2<f32>;
    var q_5: vec2<f32>;
    var tw_1: f32;
    var th: f32;
    var zig: f32;
    var ex: f32;
    var inT: f32;
    var param_205: f32;
    var param_206: f32;
    var param_207: f32;
    var hh: f32;
    var param_208: f32;
    var param_209: f32;
    var tc: vec3<f32>;
    var param_210: f32;
    var param_211: vec2<f32>;
    var param_212: f32;
    var param_213: f32;
    var param_214: f32;
    var param_215: f32;
    var param_216: vec3<f32>;
    var param_217: f32;
    var param_218: vec3<f32>;
    var v0_: f32;
    var param_219: f32;
    var param_220: f32;
    var v1_: f32;
    var param_221: f32;
    var param_222: f32;
    var v2_: f32;
    var param_223: f32;
    var param_224: f32;
    var v3_: f32;
    var param_225: f32;
    var param_226: f32;
    var v4_: f32;
    var param_227: f32;
    var param_228: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_229: vec2<f32>;
    var param_230: vec2<f32>;
    var sdP: f32;
    var param_231: vec2<f32>;
    var param_232: vec2<f32>;
    var param_233: f32;
    var param_234: f32;
    var param_235: f32;
    var param_236: f32;
    var wv: f32;
    var param_237: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_238: vec2<f32>;
    var param_239: vec2<f32>;
    var param_240: f32;
    var param_241: vec2<f32>;
    var blk: f32;
    var param_242: f32;
    var param_243: f32;
    var param_244: f32;
    var cell: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_245: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_246: f32;
    var param_247: f32;
    var param_248: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_249: vec2<f32>;
    var param_250: f32;
    var param_251: f32;
    var param_252: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_253: f32;
    var param_254: f32;
    var v1_1: f32;
    var param_255: f32;
    var param_256: f32;
    var v2_1: f32;
    var param_257: f32;
    var param_258: f32;
    var v3_1: f32;
    var param_259: f32;
    var param_260: f32;
    var v4_1: f32;
    var param_261: f32;
    var param_262: f32;
    var tm: i32;
    var local_6: i32;
    var local_7: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_8: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_263: vec2<f32>;
    var param_264: vec2<f32>;
    var param_265: f32;
    var nP_1: f32;
    var param_266: vec2<f32>;
    var param_267: vec2<f32>;
    var sdP_1: f32;
    var param_268: f32;
    var param_269: f32;
    var param_270: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_271: vec2<f32>;
    var param_272: vec2<f32>;
    var param_273: f32;
    var param_274: vec2<f32>;
    var param_275: vec2<f32>;
    var blk_1: f32;
    var param_276: f32;
    var param_277: f32;
    var param_278: f32;
    var nib: f32;
    var param_279: vec2<f32>;
    var param_280: f32;
    var param_281: f32;
    var param_282: f32;
    var param_283: f32;
    var param_284: f32;
    var param_285: f32;
    var mir: bool;
    var param_286: f32;
    var param_287: f32;
    var run: f32;
    var local_9: f32;
    var txt: f32;
    var h_3: f32;
    var t0_: f32;
    var param_288: i32;
    var param_289: vec2<f32>;
    var param_290: f32;
    var param_291: vec4<f32>;
    var param_292: f32;
    var t2_1: f32;
    var param_293: i32;
    var param_294: vec2<f32>;
    var param_295: f32;
    var param_296: vec4<f32>;
    var param_297: f32;
    var param_298: i32;
    var param_299: vec2<f32>;
    var param_300: f32;
    var param_301: vec4<f32>;
    var param_302: f32;
    var param_303: i32;
    var param_304: vec2<f32>;
    var param_305: f32;
    var param_306: vec4<f32>;
    var param_307: f32;
    var r0_: f32;
    var param_308: f32;
    var param_309: f32;
    var r1_: f32;
    var param_310: f32;
    var param_311: f32;
    var r2_: f32;
    var param_312: f32;
    var param_313: f32;
    var r3_: f32;
    var param_314: f32;
    var param_315: f32;
    var r4_1: f32;
    var param_316: f32;
    var param_317: f32;
    var r5_: f32;
    var param_318: f32;
    var param_319: f32;
    var sideMode: i32;
    var local_10: i32;
    var ci: i32;
    var gc: vec3<f32>;
    var local_11: vec3<f32>;
    var local_12: vec3<f32>;
    var lc: vec3<f32>;
    var local_13: vec3<f32>;
    var local_14: vec3<f32>;
    var bk_2: f32;
    var rP_2: f32;
    var sdP_2: f32;
    var param_320: vec2<f32>;
    var param_321: vec2<f32>;
    var param_322: f32;
    var param_323: vec2<f32>;
    var param_324: f32;
    var param_325: f32;
    var param_326: f32;
    var sdB_2: f32;
    var param_327: vec2<f32>;
    var param_328: vec2<f32>;
    var param_329: f32;
    var param_330: vec2<f32>;
    var blk_2: f32;
    var param_331: f32;
    var param_332: f32;
    var param_333: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_8: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_15: f32;
    var ph: f32;
    var param_334: vec2<f32>;
    var pat: f32;
    var param_335: f32;
    var param_336: f32;
    var param_337: f32;
    var param_338: f32;
    var param_339: f32;
    var param_340: f32;
    var nn: f32;
    var param_341: vec2<f32>;
    var g: f32;
    var param_342: f32;
    var param_343: f32;
    var param_344: f32;
    var param_345: f32;
    var param_346: f32;
    var param_347: f32;
    var a1_: f32;
    var A_2: f32;
    var C_1: vec3<f32>;
    var param_348: f32;
    var param_349: vec3<f32>;
    var param_350: f32;
    var param_351: vec3<f32>;
    var param_352: f32;
    var param_353: vec3<f32>;
    var param_354: f32;
    var param_355: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc: vec2<f32>;
    var dl: f32;
    var lk: f32;
    var param_356: f32;
    var param_357: vec3<f32>;
    var param_358: f32;
    var param_359: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_16: vec2<f32>;
    var hq: vec2<f32>;
    var local_17: vec2<f32>;
    var Cq: vec2<f32>;
    var local_18: vec2<f32>;
    var s0_1: f32;
    var param_360: f32;
    var param_361: f32;
    var s1_: f32;
    var param_362: f32;
    var param_363: f32;
    var s2_: f32;
    var param_364: f32;
    var param_365: f32;
    var s3_: f32;
    var param_366: f32;
    var param_367: f32;
    var s4_: f32;
    var param_368: f32;
    var param_369: f32;
    var rP_3: f32;
    var param_370: vec2<f32>;
    var param_371: vec2<f32>;
    var param_372: f32;
    var param_373: f32;
    var param_374: f32;
    var param_375: f32;
    var band_1: f32;
    var pitch: f32;
    var k_9: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_376: vec2<f32>;
    var param_377: vec2<f32>;
    var param_378: f32;
    var inBandZ: f32;
    var param_379: f32;
    var param_380: f32;
    var param_381: f32;
    var mir_1: bool;
    var sw: bool;
    var param_382: f32;
    var param_383: f32;
    var h_4: f32;
    var yl: f32;
    var run_1: f32;
    var local_19: f32;
    var top: f32;
    var param_384: i32;
    var param_385: vec2<f32>;
    var param_386: f32;
    var param_387: vec4<f32>;
    var param_388: f32;
    var bot: f32;
    var param_389: i32;
    var param_390: vec2<f32>;
    var param_391: f32;
    var param_392: vec4<f32>;
    var param_393: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_7: f32;
    var rgb: vec3<f32>;
    var local_20: vec3<f32>;
    var phi_2318_: bool;
    var phi_2327_: bool;

    let _e688 = (*zoom_1);
    aa = (0.8f / _e688);
    let _e690 = (*dO);
    let _e691 = (*cen);
    p_9 = (_e690 - _e691);
    let _e695 = unnamed_1.B_P[89i];
    seed_3 = (_e695 * 13.17f);
    let _e699 = unnamed_1.B_P[85i];
    lum = _e699;
    let _e700 = lum;
    let _e707 = unnamed_1.B_P[84i];
    chroma = ((1f - abs(((2f * _e700) - 1f))) * _e707);
    let _e709 = lum;
    let _e711 = chroma;
    let _e714 = unnamed_1.B_P[83i];
    param_174 = (_e714 / 360f);
    let _e716 = fr_hue2rgb_u0028_f1_u003b((&param_174));
    col_1 = clamp((vec3(_e709) + ((_e716 - vec3(0.5f)) * _e711)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e723 = (*hp_1)[0u];
    let _e725 = (*hp_1)[1u];
    mh = min(_e723, _e725);
    let _e729 = unnamed_1.B_P[86i];
    let _e731 = mh;
    rr = ((_e729 * 0.35f) * _e731);
    let _e735 = unnamed_1.B_P[88i];
    rough = _e735;
    let _e736 = p_9;
    param_175 = _e736;
    let _e737 = (*hp_1);
    param_176 = _e737;
    let _e738 = rr;
    param_177 = _e738;
    let _e739 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_175), (&param_176), (&param_177));
    sd = _e739;
    let _e740 = aa;
    param_178 = -(_e740);
    let _e742 = aa;
    param_179 = _e742;
    let _e743 = sd;
    param_180 = _e743;
    let _e744 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_178), (&param_179), (&param_180));
    cov_1 = (1f - _e744);
    let _e746 = col_1;
    fc = _e746;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e747 = p_9;
    let _e748 = (*T_2);
    param_181 = (_e747 + vec2<f32>(0f, (_e748 * 0.1f)));
    let _e752 = (*hp_1);
    param_182 = _e752;
    let _e753 = rr;
    param_183 = _e753;
    let _e754 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_181), (&param_182), (&param_183));
    sdS = _e754;
    let _e757 = unnamed_1.B_P[87i];
    let _e759 = sdS;
    let _e762 = (*T_2);
    shadow = ((_e757 * 0.6f) * exp((-(max(_e759, 0f)) / max((_e762 * 0.28f), 1f))));
    let _e768 = (*st_1);
    if (_e768 == 1i) {
        let _e770 = shadow;
        let _e772 = fc;
        fc = (_e772 * (1f - _e770));
    } else {
        let _e774 = (*st_1);
        if (_e774 == 2i) {
            let _e776 = (*T_2);
            tt_3 = (_e776 * 0.85f);
            let _e778 = sd;
            let _e781 = tt_3;
            let _e788 = fc;
            fc = (_e788 * (1f - (0.22f * exp((-(max(_e778, 0f)) / max((_e781 * 0.018f), 1f))))));
            let _e790 = shadow;
            let _e792 = fc;
            fc = (_e792 * (1f - _e790));
        } else {
            let _e794 = (*st_1);
            if (_e794 == 3i) {
                let _e796 = (*T_2);
                tt_4 = (_e796 * 1.7f);
                let _e798 = p_9;
                let _e800 = (*hp_1);
                qq = (abs(_e798) - _e800);
                let _e803 = qq[0u];
                let _e805 = qq[1u];
                if (_e803 > _e805) {
                    let _e808 = p_9[0u];
                    local_5 = vec2<f32>(sign(_e808), 0f);
                } else {
                    let _e812 = p_9[1u];
                    local_5 = vec2<f32>(0f, sign(_e812));
                }
                let _e815 = local_5;
                nrm = _e815;
                let _e816 = nrm;
                shade = dot(_e816, vec2<f32>(-0.7071f, 0.7071f));
                let _e818 = tt_4;
                bw = (_e818 * 0.085f);
                let _e820 = bw;
                let _e821 = aa;
                let _e823 = bw;
                let _e824 = aa;
                param_184 = (_e820 - _e821);
                param_185 = (_e823 + _e824);
                let _e826 = sd;
                param_186 = _e826;
                let _e827 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_184), (&param_185), (&param_186));
                let _e829 = sd;
                ring = ((1f - _e827) * step(0f, _e829));
                let _e832 = fc;
                let _e833 = shade;
                let _e837 = shade;
                lit = clamp(((_e832 * (1f + (0.16f * _e833))) + vec3((0.04f * _e837))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e842 = fc;
                let _e843 = lit;
                let _e844 = ring;
                fc = mix(_e842, _e843, vec3(_e844));
                let _e847 = sd;
                let _e850 = tt_4;
                let _e857 = fc;
                fc = (_e857 * (1f - (0.28f * exp((-(max(_e847, 0f)) / max((_e850 * 0.01f), 0.9f))))));
                let _e859 = shadow;
                let _e862 = fc;
                fc = (_e862 * (1f - (_e859 * 0.8f)));
            } else {
                let _e864 = (*st_1);
                if (_e864 == 4i) {
                    let _e866 = mh;
                    let _e870 = unnamed_1.B_P[86i];
                    let _e872 = mh;
                    r4_ = ((0.018f * _e866) + ((_e870 * 0.3f) * _e872));
                    let _e875 = p_9;
                    param_187 = _e875;
                    let _e876 = (*hp_1);
                    param_188 = _e876;
                    let _e877 = r4_;
                    param_189 = _e877;
                    let _e878 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_187), (&param_188), (&param_189));
                    sd = _e878;
                    let _e879 = aa;
                    param_190 = -(_e879);
                    let _e881 = aa;
                    param_191 = _e881;
                    let _e882 = sd;
                    param_192 = _e882;
                    let _e883 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_190), (&param_191), (&param_192));
                    cov_1 = (1f - _e883);
                    let _e885 = p_9;
                    let _e886 = (*T_2);
                    param_193 = (_e885 + vec2<f32>(0f, (_e886 * 0.1f)));
                    let _e890 = (*hp_1);
                    param_194 = _e890;
                    let _e891 = r4_;
                    param_195 = _e891;
                    let _e892 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_193), (&param_194), (&param_195));
                    sdS = _e892;
                    let _e893 = sd;
                    let _e896 = (*T_2);
                    let _e903 = fc;
                    fc = (_e903 * (1f - (0.2f * exp((-(max(_e893, 0f)) / max((_e896 * 0.02f), 1f))))));
                    let _e907 = unnamed_1.B_P[87i];
                    let _e909 = sdS;
                    let _e912 = (*T_2);
                    let _e919 = fc;
                    fc = (_e919 * (1f - ((_e907 * 0.6f) * exp((-(max(_e909, 0f)) / max((_e912 * 0.28f), 1f))))));
                } else {
                    let _e921 = (*st_1);
                    if (_e921 == 5i) {
                        let _e923 = rr;
                        let _e925 = p_9;
                        param_196 = _e925;
                        let _e926 = (*hp_1);
                        param_197 = _e926;
                        param_198 = (_e923 * 0.5f);
                        let _e927 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_196), (&param_197), (&param_198));
                        sd = _e927;
                        let _e928 = aa;
                        param_199 = -(_e928);
                        let _e930 = aa;
                        param_200 = _e930;
                        let _e931 = sd;
                        param_201 = _e931;
                        let _e932 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_199), (&param_200), (&param_201));
                        cov_1 = (1f - _e932);
                        let _e934 = p_9;
                        let _e935 = (*T_2);
                        let _e937 = (*T_2);
                        param_202 = (_e934 + vec2<f32>((_e935 * 0.04f), (_e937 * 0.1f)));
                        let _e941 = (*hp_1);
                        param_203 = _e941;
                        param_204 = 0f;
                        let _e942 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_202), (&param_203), (&param_204));
                        sdW = _e942;
                        let _e945 = unnamed_1.B_P[87i];
                        let _e948 = sdW;
                        let _e951 = (*T_2);
                        sh2_ = ((max(_e945, 0.35f) * 0.6f) * exp((-(max(_e948, 0f)) / max((_e951 * 0.3f), 1f))));
                        let _e957 = col_1;
                        let _e958 = sh2_;
                        fc = (_e957 * (1f - _e958));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_7 = 0i;
                        loop {
                            let _e961 = i_7;
                            if (_e961 < 2i) {
                                let _e963 = i_7;
                                sx = select(1f, -1f, (_e963 == 0i));
                                let _e966 = i_7;
                                a_6 = select(-0.7854f, 0.7854f, (_e966 == 0i));
                                let _e969 = p_9;
                                let _e970 = (*hp_1);
                                let _e971 = sx;
                                let _e975 = sx;
                                let _e977 = (*T_2);
                                let _e980 = (*T_2);
                                v_3 = ((_e969 - (_e970 * vec2<f32>(_e971, 1f))) - vec2<f32>(((-(_e975) * _e977) * 0.1f), (-(_e980) * 0.1f)));
                                let _e985 = a_6;
                                let _e988 = v_3[0u];
                                let _e990 = a_6;
                                let _e993 = v_3[1u];
                                let _e996 = a_6;
                                let _e1000 = v_3[0u];
                                let _e1002 = a_6;
                                let _e1005 = v_3[1u];
                                q_5 = vec2<f32>(((cos(_e985) * _e988) + (sin(_e990) * _e993)), ((-(sin(_e996)) * _e1000) + (cos(_e1002) * _e1005)));
                                let _e1009 = (*T_2);
                                tw_1 = (_e1009 * 1.9f);
                                let _e1011 = (*T_2);
                                th = (_e1011 * 0.68f);
                                let _e1014 = q_5[1u];
                                let _e1015 = th;
                                zig = (abs((fract((_e1014 / (_e1015 * 0.16f))) - 0.5f)) * 2f);
                                let _e1022 = tw_1;
                                let _e1024 = zig;
                                let _e1025 = th;
                                ex = ((_e1022 * 0.5f) - ((_e1024 * _e1025) * 0.1f));
                                let _e1029 = aa;
                                let _e1032 = q_5[0u];
                                let _e1034 = ex;
                                let _e1037 = q_5[1u];
                                let _e1039 = th;
                                param_205 = -(_e1029);
                                let _e1043 = aa;
                                param_206 = _e1043;
                                param_207 = max((abs(_e1032) - _e1034), (abs(_e1037) - (_e1039 * 0.5f)));
                                let _e1044 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_205), (&param_206), (&param_207));
                                inT = (1f - _e1044);
                                let _e1046 = seed_3;
                                param_208 = _e1046;
                                param_209 = 1f;
                                let _e1047 = frHv_u0028_f1_u003b_f1_u003b((&param_208), (&param_209));
                                let _e1048 = i_7;
                                hh = fract((_e1047 + (f32(_e1048) * 0.37f)));
                                let _e1053 = hh;
                                param_210 = _e1053;
                                let _e1054 = fr_hue2rgb_u0028_f1_u003b((&param_210));
                                tc = mix(_e1054, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1057 = q_5[0u];
                                let _e1058 = (*T_2);
                                let _e1062 = q_5[1u];
                                let _e1063 = (*T_2);
                                let _e1067 = seed_3;
                                param_211 = (vec2<f32>((_e1057 / (_e1058 * 0.03f)), (_e1062 / (_e1063 * 0.6f))) + vec2(_e1067));
                                let _e1070 = frN_u0028_vf2_u003b((&param_211));
                                let _e1073 = tc;
                                tc = (_e1073 * (0.94f + (0.06f * _e1070)));
                                let _e1075 = th;
                                let _e1078 = q_5[1u];
                                param_212 = 0f;
                                param_213 = (_e1075 * 0.5f);
                                param_214 = abs(_e1078);
                                let _e1080 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_212), (&param_213), (&param_214));
                                let _e1083 = tc;
                                tc = (_e1083 + vec3((0.05f * (1f - _e1080))));
                                let _e1086 = inT;
                                let _e1088 = tA;
                                param_215 = _e1088;
                                let _e1089 = tC;
                                param_216 = _e1089;
                                param_217 = (_e1086 * 0.8f);
                                let _e1090 = tc;
                                param_218 = _e1090;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_215), (&param_216), (&param_217), (&param_218));
                                let _e1091 = param_215;
                                tA = _e1091;
                                let _e1092 = param_216;
                                tC = _e1092;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1093 = i_7;
                                i_7 = (_e1093 + 1i);
                            }
                        }
                        let _e1095 = fc;
                        let _e1096 = tC;
                        let _e1097 = tA;
                        fc = mix(_e1095, _e1096, vec3(_e1097));
                        let _e1100 = tA;
                        innerA = _e1100;
                        let _e1101 = tC;
                        innerC = _e1101;
                    } else {
                        let _e1102 = (*st_1);
                        if (_e1102 == 6i) {
                            let _e1104 = seed_3;
                            param_219 = _e1104;
                            param_220 = 1f;
                            let _e1105 = frHv_u0028_f1_u003b_f1_u003b((&param_219), (&param_220));
                            v0_ = _e1105;
                            let _e1106 = seed_3;
                            param_221 = _e1106;
                            param_222 = 2f;
                            let _e1107 = frHv_u0028_f1_u003b_f1_u003b((&param_221), (&param_222));
                            v1_ = _e1107;
                            let _e1108 = seed_3;
                            param_223 = _e1108;
                            param_224 = 3f;
                            let _e1109 = frHv_u0028_f1_u003b_f1_u003b((&param_223), (&param_224));
                            v2_ = _e1109;
                            let _e1110 = seed_3;
                            param_225 = _e1110;
                            param_226 = 4f;
                            let _e1111 = frHv_u0028_f1_u003b_f1_u003b((&param_225), (&param_226));
                            v3_ = _e1111;
                            let _e1112 = seed_3;
                            param_227 = _e1112;
                            param_228 = 5f;
                            let _e1113 = frHv_u0028_f1_u003b_f1_u003b((&param_227), (&param_228));
                            v4_ = _e1113;
                            let _e1114 = (*T_2);
                            let _e1115 = v0_;
                            let _e1120 = unnamed_1.B_P[81i];
                            bk = ((_e1114 * mix(0.45f, 0.95f, _e1115)) * ((0.7f + ((0.6f * _e1120) * 0f)) + 0f));
                            let _e1126 = v3_;
                            let _e1129 = mh;
                            let _e1133 = unnamed_1.B_P[86i];
                            let _e1135 = mh;
                            rP = (((0.004f + (0.03f * _e1126)) * _e1129) + ((_e1133 * 0.3f) * _e1135));
                            let _e1138 = p_9;
                            let _e1139 = (*T_2);
                            let _e1143 = seed_3;
                            param_229 = ((_e1138 / vec2((_e1139 * 0.7f))) + vec2(_e1143));
                            let _e1146 = frFbm_u0028_vf2_u003b((&param_229));
                            let _e1148 = p_9;
                            let _e1149 = (*T_2);
                            let _e1153 = seed_3;
                            param_230 = ((_e1148 / vec2((_e1149 * 0.1f))) + vec2(_e1153));
                            let _e1156 = frN_u0028_vf2_u003b((&param_230));
                            nP = ((_e1146 * 0.65f) + (_e1156 * 0.35f));
                            let _e1159 = p_9;
                            param_231 = _e1159;
                            let _e1160 = (*hp_1);
                            param_232 = _e1160;
                            let _e1161 = rP;
                            param_233 = _e1161;
                            let _e1162 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_231), (&param_232), (&param_233));
                            let _e1163 = nP;
                            let _e1164 = (*T_2);
                            let _e1167 = rough;
                            sdP = (_e1162 + (((_e1163 * _e1164) * 0.05f) * (0.4f + (_e1167 * 1.5f))));
                            let _e1172 = aa;
                            param_234 = -(_e1172);
                            let _e1174 = aa;
                            param_235 = _e1174;
                            let _e1175 = sdP;
                            param_236 = _e1175;
                            let _e1176 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_234), (&param_235), (&param_236));
                            cov_1 = (1f - _e1176);
                            let _e1178 = p_9;
                            let _e1179 = (*T_2);
                            let _e1180 = v1_;
                            let _e1185 = seed_3;
                            param_237 = (((_e1178 / vec2((_e1179 * mix(1.2f, 3f, _e1180)))) + vec2((_e1185 * 1.1f))) + vec2(3f));
                            let _e1191 = frFbm_u0028_vf2_u003b((&param_237));
                            let _e1193 = bk;
                            let _e1195 = v2_;
                            let _e1198 = rough;
                            wv = ((((_e1191 - 0.5f) * _e1193) * mix(0.5f, 1.3f, _e1195)) * (0.5f + _e1198));
                            let _e1201 = bk;
                            let _e1202 = v4_;
                            let _e1205 = rP;
                            rO = ((_e1201 * mix(0.8f, 2.4f, _e1202)) + _e1205);
                            let _e1207 = (*hp_1);
                            let _e1208 = bk;
                            let _e1211 = p_9;
                            param_238 = _e1211;
                            param_239 = (_e1207 + vec2(_e1208));
                            let _e1212 = rO;
                            param_240 = _e1212;
                            let _e1213 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_238), (&param_239), (&param_240));
                            let _e1214 = wv;
                            let _e1216 = p_9;
                            let _e1217 = (*T_2);
                            let _e1221 = seed_3;
                            param_241 = (((_e1216 / vec2((_e1217 * 0.06f))) + vec2(_e1221)) + vec2(9f));
                            let _e1226 = frN_u0028_vf2_u003b((&param_241));
                            let _e1228 = (*T_2);
                            let _e1231 = rough;
                            sdB = ((_e1213 - _e1214) + ((((_e1226 - 0.5f) * _e1228) * 0.05f) * (0.3f + _e1231)));
                            let _e1235 = aa;
                            param_242 = -(_e1235);
                            let _e1237 = aa;
                            param_243 = _e1237;
                            let _e1238 = sdB;
                            param_244 = _e1238;
                            let _e1239 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_242), (&param_243), (&param_244));
                            blk = (1f - _e1239);
                            let _e1241 = (*T_2);
                            cell = max((_e1241 * 0.07f), 1.5f);
                            let _e1244 = (*dO);
                            let _e1245 = cell;
                            cp = floor((_e1244 / vec2(_e1245)));
                            let _e1249 = cp;
                            let _e1250 = seed_3;
                            param_245 = (_e1249 + vec2((_e1250 * 0.37f)));
                            let _e1254 = fr_hash12_u0028_vf2_u003b((&param_245));
                            sp_2 = _e1254;
                            let _e1255 = sdB;
                            let _e1258 = (*T_2);
                            nearB = exp((-(max(_e1255, 0f)) / (_e1258 * 0.22f)));
                            let _e1262 = rough;
                            param_246 = (0.82f - (0.2f * _e1262));
                            param_247 = 0.97f;
                            let _e1265 = sp_2;
                            param_248 = _e1265;
                            let _e1266 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_246), (&param_247), (&param_248));
                            let _e1267 = nearB;
                            let _e1269 = sdB;
                            dotR = ((_e1266 * _e1267) * step(0f, _e1269));
                            let _e1272 = (*dO);
                            let _e1273 = cell;
                            cf = (fract((_e1272 / vec2(_e1273))) - vec2(0.5f));
                            let _e1279 = dotR;
                            let _e1280 = cf;
                            let _e1282 = cp;
                            param_249 = (_e1282 + vec2(7f));
                            let _e1285 = fr_hash12_u0028_vf2_u003b((&param_249));
                            param_250 = 0.25f;
                            param_251 = 0.5f;
                            param_252 = (length(_e1280) / (0.5f + (0.4f * _e1285)));
                            let _e1289 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_250), (&param_251), (&param_252));
                            spl = (_e1279 * (1f - _e1289));
                            let _e1292 = blk;
                            let _e1293 = spl;
                            blk = max(_e1292, _e1293);
                            let _e1295 = col_1;
                            paper = _e1295;
                            let _e1296 = paper;
                            let _e1297 = shadow;
                            let _e1301 = blk;
                            fc = mix((_e1296 * (1f - (_e1297 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1301));
                            let _e1304 = sdP;
                            let _e1308 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1304), 0f)) / max((_e1308 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1315 = (*st_1);
                            if (_e1315 == 7i) {
                                let _e1317 = seed_3;
                                param_253 = _e1317;
                                param_254 = 1f;
                                let _e1318 = frHv_u0028_f1_u003b_f1_u003b((&param_253), (&param_254));
                                v0_1 = _e1318;
                                let _e1319 = seed_3;
                                param_255 = _e1319;
                                param_256 = 2f;
                                let _e1320 = frHv_u0028_f1_u003b_f1_u003b((&param_255), (&param_256));
                                v1_1 = _e1320;
                                let _e1321 = seed_3;
                                param_257 = _e1321;
                                param_258 = 3f;
                                let _e1322 = frHv_u0028_f1_u003b_f1_u003b((&param_257), (&param_258));
                                v2_1 = _e1322;
                                let _e1323 = seed_3;
                                param_259 = _e1323;
                                param_260 = 4f;
                                let _e1324 = frHv_u0028_f1_u003b_f1_u003b((&param_259), (&param_260));
                                v3_1 = _e1324;
                                let _e1325 = seed_3;
                                param_261 = _e1325;
                                param_262 = 5f;
                                let _e1326 = frHv_u0028_f1_u003b_f1_u003b((&param_261), (&param_262));
                                v4_1 = _e1326;
                                let _e1327 = v2_1;
                                if (_e1327 < 0.22f) {
                                    local_6 = 0i;
                                } else {
                                    let _e1329 = v2_1;
                                    if (_e1329 < 0.5f) {
                                        local_7 = 1i;
                                    } else {
                                        let _e1331 = v2_1;
                                        local_7 = select(3i, 2i, (_e1331 < 0.78f));
                                    }
                                    let _e1334 = local_7;
                                    local_6 = _e1334;
                                }
                                let _e1335 = local_6;
                                tm = _e1335;
                                let _e1336 = (*T_2);
                                let _e1337 = v0_1;
                                bk_1 = (_e1336 * mix(0.45f, 0.85f, _e1337));
                                let _e1340 = bk_1;
                                let _e1341 = tm;
                                if (_e1341 == 0i) {
                                    let _e1343 = (*T_2);
                                    let _e1345 = v1_1;
                                    local_8 = ((_e1343 * 0.15f) * _e1345);
                                } else {
                                    let _e1347 = (*T_2);
                                    let _e1348 = v1_1;
                                    local_8 = (_e1347 * mix(0.62f, 0.95f, _e1348));
                                }
                                let _e1351 = local_8;
                                bkB = (_e1340 + _e1351);
                                let _e1353 = v3_1;
                                let _e1356 = mh;
                                let _e1360 = unnamed_1.B_P[86i];
                                let _e1362 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1353)) * _e1356) + ((_e1360 * 0.3f) * _e1362));
                                let _e1365 = p_9;
                                param_263 = _e1365;
                                let _e1366 = (*hp_1);
                                param_264 = _e1366;
                                let _e1367 = rP_1;
                                param_265 = _e1367;
                                let _e1368 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_263), (&param_264), (&param_265));
                                sdPh = _e1368;
                                let _e1369 = p_9;
                                let _e1370 = (*T_2);
                                let _e1374 = seed_3;
                                param_266 = ((_e1369 / vec2((_e1370 * 0.5f))) + vec2(_e1374));
                                let _e1377 = frFbm_u0028_vf2_u003b((&param_266));
                                let _e1379 = p_9;
                                let _e1380 = (*T_2);
                                let _e1384 = seed_3;
                                param_267 = ((_e1379 / vec2((_e1380 * 0.08f))) + vec2(_e1384));
                                let _e1387 = frN_u0028_vf2_u003b((&param_267));
                                nP_1 = ((_e1377 * 0.7f) + (_e1387 * 0.3f));
                                let _e1390 = sdPh;
                                let _e1391 = nP_1;
                                let _e1392 = (*T_2);
                                let _e1395 = rough;
                                sdP_1 = (_e1390 + (((_e1391 * _e1392) * 0.07f) * (0.3f + (_e1395 * 1.4f))));
                                let _e1400 = aa;
                                param_268 = -(_e1400);
                                let _e1402 = aa;
                                param_269 = _e1402;
                                let _e1403 = sdP_1;
                                param_270 = _e1403;
                                let _e1404 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_268), (&param_269), (&param_270));
                                cov_1 = (1f - _e1404);
                                let _e1406 = (*hp_1);
                                let _e1407 = bk_1;
                                let _e1408 = bk_1;
                                let _e1409 = bkB;
                                hpB = (_e1406 + vec2<f32>(_e1407, ((_e1408 + _e1409) * 0.5f)));
                                let _e1414 = bk_1;
                                let _e1415 = bkB;
                                cB = vec2<f32>(0f, ((_e1414 - _e1415) * 0.5f));
                                let _e1419 = p_9;
                                let _e1420 = cB;
                                let _e1422 = bk_1;
                                let _e1423 = v3_1;
                                param_271 = (_e1419 - _e1420);
                                let _e1426 = hpB;
                                param_272 = _e1426;
                                param_273 = (_e1422 * mix(0.5f, 1.8f, _e1423));
                                let _e1427 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_271), (&param_272), (&param_273));
                                sdB_1 = _e1427;
                                let _e1428 = p_9;
                                let _e1429 = (*T_2);
                                let _e1433 = seed_3;
                                param_274 = (((_e1428 / vec2((_e1429 * 0.9f))) + vec2((_e1433 * 1.3f))) + vec2(5f));
                                let _e1439 = frFbm_u0028_vf2_u003b((&param_274));
                                let _e1441 = (*T_2);
                                let _e1444 = rough;
                                let _e1447 = p_9;
                                let _e1448 = (*T_2);
                                let _e1452 = seed_3;
                                param_275 = (((_e1447 / vec2((_e1448 * 0.12f))) + vec2(_e1452)) + vec2(11f));
                                let _e1457 = frN_u0028_vf2_u003b((&param_275));
                                let _e1459 = (*T_2);
                                let _e1463 = sdB_1;
                                sdB_1 = (_e1463 + (((((_e1439 - 0.5f) * _e1441) * 0.22f) * (0.3f + _e1444)) + (((_e1457 - 0.5f) * _e1459) * 0.05f)));
                                let _e1465 = aa;
                                param_276 = -(_e1465);
                                let _e1467 = aa;
                                param_277 = _e1467;
                                let _e1468 = sdB_1;
                                param_278 = _e1468;
                                let _e1469 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_276), (&param_277), (&param_278));
                                blk_1 = (1f - _e1469);
                                let _e1471 = v4_1;
                                let _e1473 = p_9;
                                let _e1474 = (*T_2);
                                let _e1478 = seed_3;
                                param_279 = ((_e1473 / vec2((_e1474 * 0.3f))) + vec2((_e1478 * 2f)));
                                let _e1482 = frN_u0028_vf2_u003b((&param_279));
                                param_280 = mix(0.95f, 0.72f, _e1471);
                                param_281 = 0.94f;
                                param_282 = _e1482;
                                let _e1483 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_280), (&param_281), (&param_282));
                                let _e1484 = (*T_2);
                                param_283 = (-(_e1484) * 0.25f);
                                param_284 = 0f;
                                let _e1487 = sdB_1;
                                param_285 = _e1487;
                                let _e1488 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_283), (&param_284), (&param_285));
                                nib = (_e1483 * _e1488);
                                let _e1490 = nib;
                                let _e1492 = blk_1;
                                blk_1 = (_e1492 * (1f - _e1490));
                                let _e1494 = col_1;
                                let _e1495 = shadow;
                                let _e1499 = blk_1;
                                fc = mix((_e1494 * (1f - (_e1495 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1499));
                                let _e1502 = seed_3;
                                param_286 = _e1502;
                                param_287 = 6f;
                                let _e1503 = frHv_u0028_f1_u003b_f1_u003b((&param_286), (&param_287));
                                mir = (_e1503 > 0.5f);
                                let _e1505 = mir;
                                if _e1505 {
                                    let _e1507 = (*hp_1)[0u];
                                    let _e1510 = p_9[0u];
                                    local_9 = ((_e1507 * 0.94f) - _e1510);
                                } else {
                                    let _e1513 = p_9[0u];
                                    let _e1515 = (*hp_1)[0u];
                                    local_9 = (_e1513 + (_e1515 * 0.94f));
                                }
                                let _e1518 = local_9;
                                run = _e1518;
                                txt = 0f;
                                let _e1519 = tm;
                                if (_e1519 == 3i) {
                                    let _e1521 = bkB;
                                    h_3 = (_e1521 * 0.16f);
                                    let _e1523 = run;
                                    let _e1525 = p_9[1u];
                                    let _e1527 = (*hp_1)[1u];
                                    let _e1528 = bkB;
                                    param_288 = 0i;
                                    param_289 = vec2<f32>(_e1523, (_e1525 + (_e1527 + (_e1528 * 0.36f))));
                                    let _e1533 = h_3;
                                    param_290 = _e1533;
                                    let _e1534 = (*txtW);
                                    param_291 = _e1534;
                                    let _e1535 = (*zoom_1);
                                    param_292 = _e1535;
                                    let _e1536 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_288), (&param_289), (&param_290), (&param_291), (&param_292));
                                    t0_ = _e1536;
                                    let _e1537 = run;
                                    let _e1539 = p_9[1u];
                                    let _e1541 = (*hp_1)[1u];
                                    let _e1542 = bkB;
                                    param_293 = 2i;
                                    param_294 = vec2<f32>(_e1537, (_e1539 + (_e1541 + (_e1542 * 0.7f))));
                                    let _e1547 = h_3;
                                    param_295 = _e1547;
                                    let _e1548 = (*txtW);
                                    param_296 = _e1548;
                                    let _e1549 = (*zoom_1);
                                    param_297 = _e1549;
                                    let _e1550 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_293), (&param_294), (&param_295), (&param_296), (&param_297));
                                    t2_1 = _e1550;
                                    let _e1551 = t0_;
                                    let _e1552 = t2_1;
                                    txt = max(_e1551, _e1552);
                                } else {
                                    let _e1554 = tm;
                                    if (_e1554 == 1i) {
                                        let _e1556 = run;
                                        let _e1558 = p_9[1u];
                                        let _e1560 = (*hp_1)[1u];
                                        let _e1561 = bkB;
                                        let _e1566 = bkB;
                                        param_298 = 0i;
                                        param_299 = vec2<f32>(_e1556, (_e1558 + (_e1560 + (_e1561 * 0.62f))));
                                        param_300 = (_e1566 * 0.24f);
                                        let _e1568 = (*txtW);
                                        param_301 = _e1568;
                                        let _e1569 = (*zoom_1);
                                        param_302 = _e1569;
                                        let _e1570 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_298), (&param_299), (&param_300), (&param_301), (&param_302));
                                        txt = _e1570;
                                    } else {
                                        let _e1571 = tm;
                                        if (_e1571 == 2i) {
                                            let _e1573 = run;
                                            let _e1575 = p_9[1u];
                                            let _e1577 = (*hp_1)[1u];
                                            let _e1578 = bkB;
                                            let _e1583 = bkB;
                                            param_303 = 2i;
                                            param_304 = vec2<f32>(_e1573, (_e1575 + (_e1577 + (_e1578 * 0.62f))));
                                            param_305 = (_e1583 * 0.24f);
                                            let _e1585 = (*txtW);
                                            param_306 = _e1585;
                                            let _e1586 = (*zoom_1);
                                            param_307 = _e1586;
                                            let _e1587 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_303), (&param_304), (&param_305), (&param_306), (&param_307));
                                            txt = _e1587;
                                        }
                                    }
                                }
                                let _e1588 = fc;
                                let _e1589 = (*txtC);
                                let _e1590 = txt;
                                let _e1591 = blk_1;
                                let _e1594 = p_9[0u];
                                let _e1597 = (*hp_1)[0u];
                                fc = mix(_e1588, _e1589, vec3((((_e1590 * _e1591) * step(abs(_e1594), (_e1597 * 0.97f))) * 0.9f)));
                                let _e1604 = sdP_1;
                                let _e1608 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1604), 0f)) / max((_e1608 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1614 = (*st_1);
                                if (_e1614 == 8i) {
                                    let _e1616 = seed_3;
                                    param_308 = _e1616;
                                    param_309 = 1f;
                                    let _e1617 = frHv_u0028_f1_u003b_f1_u003b((&param_308), (&param_309));
                                    r0_ = _e1617;
                                    let _e1618 = seed_3;
                                    param_310 = _e1618;
                                    param_311 = 2f;
                                    let _e1619 = frHv_u0028_f1_u003b_f1_u003b((&param_310), (&param_311));
                                    r1_ = _e1619;
                                    let _e1620 = seed_3;
                                    param_312 = _e1620;
                                    param_313 = 3f;
                                    let _e1621 = frHv_u0028_f1_u003b_f1_u003b((&param_312), (&param_313));
                                    r2_ = _e1621;
                                    let _e1622 = seed_3;
                                    param_314 = _e1622;
                                    param_315 = 4f;
                                    let _e1623 = frHv_u0028_f1_u003b_f1_u003b((&param_314), (&param_315));
                                    r3_ = _e1623;
                                    let _e1624 = seed_3;
                                    param_316 = _e1624;
                                    param_317 = 5f;
                                    let _e1625 = frHv_u0028_f1_u003b_f1_u003b((&param_316), (&param_317));
                                    r4_1 = _e1625;
                                    let _e1626 = seed_3;
                                    param_318 = _e1626;
                                    param_319 = 6f;
                                    let _e1627 = frHv_u0028_f1_u003b_f1_u003b((&param_318), (&param_319));
                                    r5_ = _e1627;
                                    let _e1628 = r0_;
                                    if (_e1628 < 0.45f) {
                                        local_10 = 0i;
                                    } else {
                                        let _e1630 = r0_;
                                        local_10 = select(2i, 1i, (_e1630 < 0.8f));
                                    }
                                    let _e1633 = local_10;
                                    sideMode = _e1633;
                                    let _e1634 = r1_;
                                    ci = i32(floor((_e1634 * 4f)));
                                    let _e1638 = ci;
                                    if (_e1638 == 0i) {
                                        local_11 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1640 = ci;
                                        if (_e1640 == 1i) {
                                            local_12 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1642 = ci;
                                            local_12 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1642 == 2i)));
                                        }
                                        let _e1646 = local_12;
                                        local_11 = _e1646;
                                    }
                                    let _e1647 = local_11;
                                    gc = _e1647;
                                    let _e1648 = ci;
                                    if (_e1648 == 0i) {
                                        local_13 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1650 = ci;
                                        if (_e1650 == 1i) {
                                            local_14 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1652 = ci;
                                            local_14 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1652 == 2i)));
                                        }
                                        let _e1656 = local_14;
                                        local_13 = _e1656;
                                    }
                                    let _e1657 = local_13;
                                    lc = _e1657;
                                    let _e1658 = (*T_2);
                                    let _e1659 = r2_;
                                    bk_2 = (_e1658 * mix(0.3f, 0.75f, _e1659));
                                    let _e1662 = r3_;
                                    let _e1665 = mh;
                                    let _e1669 = unnamed_1.B_P[86i];
                                    let _e1671 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1662)) * _e1665) + ((_e1669 * 0.3f) * _e1671));
                                    let _e1674 = p_9;
                                    param_320 = _e1674;
                                    let _e1675 = (*hp_1);
                                    param_321 = _e1675;
                                    let _e1676 = rP_2;
                                    param_322 = _e1676;
                                    let _e1677 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_320), (&param_321), (&param_322));
                                    let _e1678 = p_9;
                                    let _e1679 = (*T_2);
                                    let _e1683 = seed_3;
                                    param_323 = ((_e1678 / vec2((_e1679 * 0.5f))) + vec2(_e1683));
                                    let _e1686 = frFbm_u0028_vf2_u003b((&param_323));
                                    let _e1687 = (*T_2);
                                    let _e1690 = rough;
                                    sdP_2 = (_e1677 + (((_e1686 * _e1687) * 0.03f) * (0.3f + _e1690)));
                                    let _e1694 = aa;
                                    param_324 = -(_e1694);
                                    let _e1696 = aa;
                                    param_325 = _e1696;
                                    let _e1697 = sdP_2;
                                    param_326 = _e1697;
                                    let _e1698 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_324), (&param_325), (&param_326));
                                    cov_1 = (1f - _e1698);
                                    let _e1700 = (*hp_1);
                                    let _e1701 = bk_2;
                                    let _e1704 = rP_2;
                                    let _e1705 = bk_2;
                                    let _e1707 = p_9;
                                    param_327 = _e1707;
                                    param_328 = (_e1700 + vec2(_e1701));
                                    param_329 = (_e1704 + _e1705);
                                    let _e1708 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_327), (&param_328), (&param_329));
                                    let _e1709 = p_9;
                                    let _e1710 = (*T_2);
                                    let _e1714 = seed_3;
                                    param_330 = ((_e1709 / vec2((_e1710 * 0.8f))) + vec2((_e1714 * 1.3f)));
                                    let _e1718 = frFbm_u0028_vf2_u003b((&param_330));
                                    let _e1720 = (*T_2);
                                    let _e1723 = rough;
                                    sdB_2 = (_e1708 + ((((_e1718 - 0.5f) * _e1720) * 0.18f) * (0.3f + _e1723)));
                                    let _e1727 = aa;
                                    param_331 = -(_e1727);
                                    let _e1729 = aa;
                                    param_332 = _e1729;
                                    let _e1730 = sdB_2;
                                    param_333 = _e1730;
                                    let _e1731 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_331), (&param_332), (&param_333));
                                    blk_2 = (1f - _e1731);
                                    let _e1733 = col_1;
                                    let _e1734 = shadow;
                                    let _e1738 = blk_2;
                                    fc = mix((_e1733 * (1f - (_e1734 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1738));
                                    let _e1742 = (*hp_1)[1u];
                                    let _e1743 = r4_1;
                                    per_1 = (_e1742 * mix(0.3f, 0.6f, _e1743));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_8 = 0i;
                                    loop {
                                        let _e1746 = i_8;
                                        if (_e1746 < 2i) {
                                            let _e1748 = sideMode;
                                            let _e1749 = (_e1748 == 1i);
                                            phi_2318_ = _e1749;
                                            if !(_e1749) {
                                                let _e1751 = sideMode;
                                                let _e1753 = i_8;
                                                phi_2318_ = ((_e1751 == 0i) && (_e1753 == 0i));
                                            }
                                            let _e1757 = phi_2318_;
                                            phi_2327_ = _e1757;
                                            if !(_e1757) {
                                                let _e1759 = sideMode;
                                                let _e1761 = i_8;
                                                phi_2327_ = ((_e1759 == 2i) && (_e1761 == 1i));
                                            }
                                            let _e1765 = phi_2327_;
                                            on = _e1765;
                                            let _e1766 = on;
                                            if !(_e1766) {
                                                continue;
                                            }
                                            let _e1768 = i_8;
                                            fi_2 = f32(_e1768);
                                            let _e1770 = i_8;
                                            if (_e1770 == 0i) {
                                                let _e1773 = p_9[0u];
                                                let _e1775 = (*hp_1)[0u];
                                                local_15 = -((_e1773 + _e1775));
                                            } else {
                                                let _e1779 = p_9[0u];
                                                let _e1781 = (*hp_1)[0u];
                                                local_15 = (_e1779 - _e1781);
                                            }
                                            let _e1783 = local_15;
                                            xo = _e1783;
                                            let _e1785 = p_9[1u];
                                            let _e1787 = (*hp_1)[1u];
                                            let _e1789 = per_1;
                                            let _e1791 = seed_3;
                                            let _e1792 = fi_2;
                                            param_334 = vec2<f32>(_e1791, (1f + (_e1792 * 5f)));
                                            let _e1796 = frN_u0028_vf2_u003b((&param_334));
                                            let _e1799 = fi_2;
                                            ph = fract(((((_e1785 + _e1787) / _e1789) + (0.3f * _e1796)) + (_e1799 * 0.37f)));
                                            param_335 = 0.08f;
                                            param_336 = 0.2f;
                                            let _e1803 = ph;
                                            param_337 = _e1803;
                                            let _e1804 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_335), (&param_336), (&param_337));
                                            param_338 = 0.55f;
                                            param_339 = 0.7f;
                                            let _e1805 = ph;
                                            param_340 = _e1805;
                                            let _e1806 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_338), (&param_339), (&param_340));
                                            pat = (_e1804 * (1f - _e1806));
                                            let _e1809 = p_9;
                                            let _e1810 = (*T_2);
                                            let _e1815 = seed_3;
                                            let _e1818 = fi_2;
                                            param_341 = (((_e1809 / vec2(max((_e1810 * 0.15f), 1f))) + vec2(_e1815)) + vec2((_e1818 * 3f)));
                                            let _e1822 = frN_u0028_vf2_u003b((&param_341));
                                            nn = (0.65f + (0.35f * _e1822));
                                            let _e1825 = xo;
                                            let _e1826 = bk_2;
                                            let _e1831 = bk_2;
                                            let _e1836 = pat;
                                            let _e1838 = nn;
                                            g = ((exp((-(abs((_e1825 + (_e1826 * 0.15f)))) / ((_e1831 * 0.9f) + 1f))) * _e1836) * _e1838);
                                            let _e1840 = gOutT;
                                            let _e1841 = g;
                                            let _e1842 = aa;
                                            param_342 = -(_e1842);
                                            let _e1844 = aa;
                                            param_343 = _e1844;
                                            let _e1845 = xo;
                                            param_344 = _e1845;
                                            let _e1846 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_342), (&param_343), (&param_344));
                                            gOutT = max(_e1840, (_e1841 * _e1846));
                                            let _e1849 = gInT;
                                            let _e1850 = g;
                                            let _e1851 = aa;
                                            param_345 = -(_e1851);
                                            let _e1853 = aa;
                                            param_346 = _e1853;
                                            let _e1854 = xo;
                                            param_347 = _e1854;
                                            let _e1855 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_345), (&param_346), (&param_347));
                                            gInT = max(_e1849, ((_e1850 * (1f - _e1855)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e1860 = i_8;
                                            i_8 = (_e1860 + 1i);
                                        }
                                    }
                                    let _e1862 = fc;
                                    let _e1863 = gc;
                                    let _e1864 = gOutT;
                                    let _e1867 = blk_2;
                                    fc = mix(_e1862, _e1863, vec3((clamp((_e1864 * 0.95f), 0f, 1f) * _e1867)));
                                    let _e1871 = sdP_2;
                                    let _e1875 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e1871), 0f)) / max((_e1875 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e1881 = A_2;
                                    param_348 = _e1881;
                                    let _e1882 = C_1;
                                    param_349 = _e1882;
                                    let _e1883 = a1_;
                                    param_350 = _e1883;
                                    param_351 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_348), (&param_349), (&param_350), (&param_351));
                                    let _e1884 = param_348;
                                    A_2 = _e1884;
                                    let _e1885 = param_349;
                                    C_1 = _e1885;
                                    let _e1886 = A_2;
                                    param_352 = _e1886;
                                    let _e1887 = C_1;
                                    param_353 = _e1887;
                                    let _e1888 = gInT;
                                    param_354 = _e1888;
                                    let _e1889 = gc;
                                    param_355 = _e1889;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_352), (&param_353), (&param_354), (&param_355));
                                    let _e1890 = param_352;
                                    A_2 = _e1890;
                                    let _e1891 = param_353;
                                    C_1 = _e1891;
                                    let _e1892 = r5_;
                                    if (_e1892 > 0.45f) {
                                        let _e1894 = r5_;
                                        cx = select(-1f, 1f, (_e1894 > 0.72f));
                                        let _e1897 = r5_;
                                        let _e1899 = r5_;
                                        cy = select(-1f, 1f, ((_e1897 > 0.58f) && (_e1899 < 0.86f)));
                                        let _e1903 = cx;
                                        let _e1904 = cy;
                                        let _e1906 = (*hp_1);
                                        cc = (vec2<f32>(_e1903, _e1904) * _e1906);
                                        let _e1908 = p_9;
                                        let _e1909 = cc;
                                        let _e1912 = mh;
                                        dl = max((length((_e1908 - _e1909)) / (_e1912 * 0.5f)), 0.000001f);
                                        let _e1916 = dl;
                                        lk = (0.6f * exp(-(pow(_e1916, 1.6f))));
                                        let _e1921 = A_2;
                                        param_356 = _e1921;
                                        let _e1922 = C_1;
                                        param_357 = _e1922;
                                        let _e1923 = lk;
                                        param_358 = _e1923;
                                        let _e1924 = lc;
                                        param_359 = _e1924;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_356), (&param_357), (&param_358), (&param_359));
                                        let _e1925 = param_356;
                                        A_2 = _e1925;
                                        let _e1926 = param_357;
                                        C_1 = _e1926;
                                    }
                                    let _e1927 = A_2;
                                    innerA = _e1927;
                                    let _e1928 = C_1;
                                    innerC = _e1928;
                                } else {
                                    let _e1929 = (*st_1);
                                    if (_e1929 == 9i) {
                                        let _e1932 = (*outSize_2)[1u];
                                        let _e1934 = (*outSize_2)[0u];
                                        pt = (_e1932 > _e1934);
                                        let _e1936 = pt;
                                        if _e1936 {
                                            let _e1937 = p_9;
                                            local_16 = _e1937.yx;
                                        } else {
                                            let _e1939 = p_9;
                                            local_16 = _e1939;
                                        }
                                        let _e1940 = local_16;
                                        pq = _e1940;
                                        let _e1941 = pt;
                                        if _e1941 {
                                            let _e1942 = (*hp_1);
                                            local_17 = _e1942.yx;
                                        } else {
                                            let _e1944 = (*hp_1);
                                            local_17 = _e1944;
                                        }
                                        let _e1945 = local_17;
                                        hq = _e1945;
                                        let _e1946 = pt;
                                        if _e1946 {
                                            let _e1947 = (*cv);
                                            local_18 = _e1947.yx;
                                        } else {
                                            let _e1949 = (*cv);
                                            local_18 = _e1949;
                                        }
                                        let _e1950 = local_18;
                                        Cq = (_e1950 * 0.5f);
                                        let _e1952 = seed_3;
                                        param_360 = _e1952;
                                        param_361 = 1f;
                                        let _e1953 = frHv_u0028_f1_u003b_f1_u003b((&param_360), (&param_361));
                                        s0_1 = _e1953;
                                        let _e1954 = seed_3;
                                        param_362 = _e1954;
                                        param_363 = 2f;
                                        let _e1955 = frHv_u0028_f1_u003b_f1_u003b((&param_362), (&param_363));
                                        s1_ = _e1955;
                                        let _e1956 = seed_3;
                                        param_364 = _e1956;
                                        param_365 = 3f;
                                        let _e1957 = frHv_u0028_f1_u003b_f1_u003b((&param_364), (&param_365));
                                        s2_ = _e1957;
                                        let _e1958 = seed_3;
                                        param_366 = _e1958;
                                        param_367 = 4f;
                                        let _e1959 = frHv_u0028_f1_u003b_f1_u003b((&param_366), (&param_367));
                                        s3_ = _e1959;
                                        let _e1960 = seed_3;
                                        param_368 = _e1960;
                                        param_369 = 5f;
                                        let _e1961 = frHv_u0028_f1_u003b_f1_u003b((&param_368), (&param_369));
                                        s4_ = _e1961;
                                        let _e1962 = s0_1;
                                        let _e1965 = mh;
                                        let _e1969 = unnamed_1.B_P[86i];
                                        let _e1971 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e1962)) * _e1965) + ((_e1969 * 0.3f) * _e1971));
                                        let _e1974 = p_9;
                                        param_370 = _e1974;
                                        let _e1975 = (*hp_1);
                                        param_371 = _e1975;
                                        let _e1976 = rP_3;
                                        param_372 = _e1976;
                                        let _e1977 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_370), (&param_371), (&param_372));
                                        sd = _e1977;
                                        let _e1978 = aa;
                                        param_373 = -(_e1978);
                                        let _e1980 = aa;
                                        param_374 = _e1980;
                                        let _e1981 = sd;
                                        param_375 = _e1981;
                                        let _e1982 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_373), (&param_374), (&param_375));
                                        cov_1 = (1f - _e1982);
                                        let _e1985 = Cq[1u];
                                        let _e1987 = hq[1u];
                                        let _e1989 = (*T_2);
                                        band_1 = min((_e1985 - _e1987), (_e1989 * 1.9f));
                                        let _e1992 = col_1;
                                        fc = _e1992;
                                        let _e1993 = band_1;
                                        let _e1994 = s1_;
                                        pitch = (_e1993 * mix(1f, 1.28f, _e1994));
                                        let _e1998 = pq[0u];
                                        let _e1999 = pitch;
                                        k_9 = floor(((_e1998 / _e1999) + 0.5f));
                                        let _e2004 = pq[0u];
                                        let _e2005 = k_9;
                                        let _e2006 = pitch;
                                        lx = (_e2004 - (_e2005 * _e2006));
                                        let _e2010 = pq[1u];
                                        let _e2013 = hq[1u];
                                        let _e2014 = band_1;
                                        ly = (abs(_e2010) - (_e2013 + (_e2014 * 0.42f)));
                                        let _e2018 = pitch;
                                        let _e2019 = s2_;
                                        let _e2022 = band_1;
                                        let _e2023 = s2_;
                                        holeHp = vec2<f32>((_e2018 * mix(0.24f, 0.34f, _e2019)), (_e2022 * mix(0.17f, 0.22f, _e2023)));
                                        let _e2027 = lx;
                                        let _e2028 = ly;
                                        let _e2030 = band_1;
                                        let _e2031 = s3_;
                                        param_376 = vec2<f32>(_e2027, _e2028);
                                        let _e2034 = holeHp;
                                        param_377 = _e2034;
                                        param_378 = (_e2030 * mix(0.03f, 0.12f, _e2031));
                                        let _e2035 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_376), (&param_377), (&param_378));
                                        hole = _e2035;
                                        let _e2037 = hq[1u];
                                        let _e2039 = pq[1u];
                                        inBandZ = step(_e2037, abs(_e2039));
                                        let _e2042 = fc;
                                        let _e2043 = aa;
                                        param_379 = -(_e2043);
                                        let _e2045 = aa;
                                        param_380 = _e2045;
                                        let _e2046 = hole;
                                        param_381 = _e2046;
                                        let _e2047 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_379), (&param_380), (&param_381));
                                        let _e2049 = inBandZ;
                                        fc = mix(_e2042, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2047) * _e2049)));
                                        let _e2053 = s4_;
                                        mir_1 = (_e2053 > 0.5f);
                                        let _e2055 = seed_3;
                                        param_382 = _e2055;
                                        param_383 = 6f;
                                        let _e2056 = frHv_u0028_f1_u003b_f1_u003b((&param_382), (&param_383));
                                        sw = (_e2056 > 0.5f);
                                        let _e2058 = band_1;
                                        h_4 = (_e2058 * 0.15f);
                                        let _e2061 = hq[1u];
                                        let _e2062 = band_1;
                                        yl = (_e2061 + (_e2062 * 0.8f));
                                        let _e2065 = mir_1;
                                        if _e2065 {
                                            let _e2067 = hq[0u];
                                            let _e2070 = pq[0u];
                                            local_19 = ((_e2067 * 0.9f) - _e2070);
                                        } else {
                                            let _e2073 = pq[0u];
                                            let _e2075 = hq[0u];
                                            local_19 = (_e2073 + (_e2075 * 0.9f));
                                        }
                                        let _e2078 = local_19;
                                        run_1 = _e2078;
                                        let _e2079 = sw;
                                        let _e2081 = run_1;
                                        let _e2083 = pq[1u];
                                        let _e2085 = yl;
                                        param_384 = select(0i, 1i, _e2079);
                                        param_385 = vec2<f32>(_e2081, (abs(_e2083) - _e2085));
                                        let _e2088 = h_4;
                                        param_386 = _e2088;
                                        let _e2089 = (*txtW);
                                        param_387 = _e2089;
                                        let _e2090 = (*zoom_1);
                                        param_388 = _e2090;
                                        let _e2091 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_384), (&param_385), (&param_386), (&param_387), (&param_388));
                                        top = _e2091;
                                        let _e2092 = sw;
                                        let _e2094 = run_1;
                                        let _e2096 = pq[1u];
                                        let _e2098 = yl;
                                        param_389 = select(1i, 0i, _e2092);
                                        param_390 = vec2<f32>(_e2094, (abs(_e2096) - _e2098));
                                        let _e2101 = h_4;
                                        param_391 = _e2101;
                                        let _e2102 = (*txtW);
                                        param_392 = _e2102;
                                        let _e2103 = (*zoom_1);
                                        param_393 = _e2103;
                                        let _e2104 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_389), (&param_390), (&param_391), (&param_392), (&param_393));
                                        bot = _e2104;
                                        let _e2106 = pq[1u];
                                        let _e2108 = top;
                                        let _e2109 = bot;
                                        txt_1 = select(_e2109, _e2108, (_e2106 > 0f));
                                        let _e2111 = fc;
                                        let _e2112 = (*txtC);
                                        let _e2113 = txt_1;
                                        let _e2114 = inBandZ;
                                        let _e2117 = pq[0u];
                                        let _e2120 = hq[0u];
                                        fc = mix(_e2111, _e2112, vec3((((_e2113 * _e2114) * step(abs(_e2117), (_e2120 * 0.96f))) * 0.92f)));
                                        let _e2127 = sd;
                                        let _e2131 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2127), 0f)) / max((_e2131 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2137 = shadow;
                                        let _e2139 = fc;
                                        fc = (_e2139 * (1f - _e2137));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2141 = cov_1;
    aOut = (1f - _e2141);
    let _e2143 = cov_1;
    let _e2144 = innerA;
    aIn = (_e2143 * _e2144);
    let _e2146 = aOut;
    let _e2147 = aIn;
    a_7 = (_e2146 + _e2147);
    let _e2149 = a_7;
    if (_e2149 > 0.0001f) {
        let _e2151 = fc;
        let _e2152 = aOut;
        let _e2154 = innerC;
        let _e2155 = aIn;
        let _e2158 = a_7;
        local_20 = (((_e2151 * _e2152) + (_e2154 * _e2155)) / vec3(_e2158));
    } else {
        let _e2161 = fc;
        local_20 = _e2161;
    }
    let _e2162 = local_20;
    rgb = _e2162;
    let _e2163 = rgb;
    let _e2164 = a_7;
    return vec4<f32>(_e2163.x, _e2163.y, _e2163.z, _e2164);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, g_1: ptr<function, FrameGeo>, outSize_3: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_394: vec2<f32>;
    var param_395: vec2<f32>;
    var param_396: vec2<f32>;
    var param_397: f32;
    var param_398: i32;
    var param_399: vec2<f32>;
    var param_400: vec2<f32>;
    var param_401: f32;
    var param_402: vec4<f32>;
    var param_403: vec3<f32>;

    let _e309 = (*dO_1);
    param_394 = _e309;
    let _e311 = (*g_1).cen;
    param_395 = _e311;
    let _e313 = (*g_1).hp;
    param_396 = _e313;
    let _e315 = (*g_1).T;
    param_397 = _e315;
    let _e317 = (*g_1).st;
    param_398 = _e317;
    let _e318 = (*outSize_3);
    param_399 = _e318;
    let _e320 = (*g_1).cv;
    param_400 = _e320;
    let _e321 = (*zoom_2);
    param_401 = _e321;
    let _e322 = (*txtW_1);
    param_402 = _e322;
    let _e323 = (*txtC_1);
    param_403 = _e323;
    let _e324 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_394), (&param_395), (&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403));
    return _e324;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_1: vec3<f32>;

    m_1 = vec3<f32>(1f, 1f, 1f);
    let _e297 = (*st_2);
    if (_e297 == 2i) {
        m_1 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e299 = (*st_2);
        if (_e299 == 3i) {
            m_1 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e301 = (*st_2);
            if (_e301 == 4i) {
                m_1 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e303 = (*st_2);
                if (_e303 == 5i) {
                    m_1 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e305 = (*st_2);
                    if (_e305 == 6i) {
                        m_1 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e307 = (*st_2);
                        if (_e307 == 7i) {
                            m_1 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e309 = (*st_2);
                            if (_e309 == 9i) {
                                let _e311 = (*pt_1);
                                m_1 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e311));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e314 = m_1;
    let _e315 = (*T_3);
    return (_e314 * _e315);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_4: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_2: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_404: i32;
    var param_405: f32;
    var param_406: bool;
    var scx: f32;
    var scy: f32;
    var local_21: f32;
    var phi_369_: bool;
    var phi_442_: bool;

    let _e305 = (*enabled);
    phi_369_ = _e305;
    if _e305 {
        let _e308 = unnamed_1.B_P[80i];
        phi_369_ = (_e308 > 0.5f);
    }
    let _e311 = phi_369_;
    g_2.on = _e311;
    g_2.st = 0i;
    g_2.T = 0f;
    g_2.cen = vec2<f32>(0f, 0f);
    g_2.hp = vec2<f32>(0f, 0f);
    g_2.sc = 1f;
    let _e318 = (*outSize_4);
    g_2.cv = _e318;
    let _e321 = g_2.on;
    if !(_e321) {
        let _e323 = g_2;
        return _e323;
    }
    let _e326 = unnamed_1.B_P[82i];
    eq = (_e326 > 0.5f);
    let _e330 = unnamed_1.B_P[80i];
    g_2.st = i32((_e330 + 0.5f));
    let _e335 = (*outSize_4)[0u];
    let _e337 = (*outSize_4)[1u];
    let _e341 = unnamed_1.B_P[81i];
    g_2.T = (min(_e335, _e337) * (0.012f + (0.2f * _e341)));
    let _e347 = (*outSize_4)[1u];
    let _e349 = (*outSize_4)[0u];
    let _e352 = g_2.st;
    param_404 = _e352;
    let _e354 = g_2.T;
    param_405 = _e354;
    param_406 = (_e347 > _e349);
    let _e355 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_404), (&param_405), (&param_406));
    mg = _e355;
    let _e356 = eq;
    if _e356 {
        let _e357 = (*canvasSize);
        g_2.cv = _e357;
        let _e360 = (*canvasSize)[0u];
        let _e361 = (_e360 < 0.5f);
        phi_442_ = _e361;
        if !(_e361) {
            let _e364 = (*canvasSize)[1u];
            phi_442_ = (_e364 < 0.5f);
        }
        let _e367 = phi_442_;
        if _e367 {
            let _e369 = (*outSize_4)[0u];
            let _e371 = mg[0u];
            let _e375 = (*outSize_4)[1u];
            let _e377 = mg[1u];
            let _e380 = mg[2u];
            g_2.cv = floor((vec2<f32>((_e369 + (2f * _e371)), ((_e375 + _e377) + _e380)) + vec2(0.5f)));
        }
    }
    let _e388 = (*outSize_4)[0u];
    let _e390 = mg[0u];
    let _e394 = (*outSize_4)[0u];
    scx = ((_e388 - (2f * _e390)) / _e394);
    let _e397 = (*outSize_4)[1u];
    let _e399 = mg[1u];
    let _e402 = mg[2u];
    let _e405 = (*outSize_4)[1u];
    scy = (((_e397 - _e399) - _e402) / _e405);
    let _e407 = eq;
    if _e407 {
        local_21 = 1f;
    } else {
        let _e408 = scx;
        let _e409 = scy;
        local_21 = max(min(_e408, _e409), 0.05f);
    }
    let _e412 = local_21;
    g_2.sc = _e412;
    let _e415 = mg[2u];
    let _e417 = mg[1u];
    g_2.cen = vec2<f32>(0f, ((_e415 - _e417) * 0.5f));
    let _e422 = (*outSize_4);
    let _e425 = g_2.sc;
    g_2.hp = ((_e422 * 0.5f) * _e425);
    let _e428 = g_2;
    return _e428;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_5: vec2<f32>;
    var fg: FrameGeo;
    var param_407: vec2<f32>;
    var param_408: vec2<f32>;
    var param_409: bool;
    var cvSize: vec2<f32>;
    var dO_2: vec2<f32>;
    var dU: vec2<f32>;
    var local_22: vec2<f32>;
    var fuv_2: vec2<f32>;
    var b_3: vec3<f32>;
    var r_4: vec3<f32>;
    var keep: f32;
    var param_410: vec2<f32>;
    var param_411: FrameGeo;
    var param_412: vec2<f32>;
    var param_413: f32;
    var param_414: vec4<f32>;
    var param_415: vec3<f32>;
    var param_416: vec3<f32>;
    var param_417: vec2<f32>;
    var param_418: i32;
    var param_419: vec2<f32>;
    var param_420: f32;
    var param_421: f32;
    var local_23: vec3<f32>;
    var param_422: vec3<f32>;
    var h_5: vec3<f32>;
    var yb: f32;
    var param_423: vec3<f32>;
    var yh: f32;
    var gain: f32;
    var local_24: f32;
    var param_424: vec3<f32>;
    var phi_5375_: bool;
    var phi_5475_: bool;
    var phi_5481_: bool;
    var phi_5487_: bool;

    let _e328 = gl_GlobalInvocationID_1;
    let _e331 = unnamed_3.TILE;
    gid = (_e328.xy + _e331.xy);
    let _e335 = gid[0u];
    let _e338 = unnamed_3.FULL[0u];
    let _e339 = (_e335 >= _e338);
    phi_5375_ = _e339;
    if !(_e339) {
        let _e342 = gid[1u];
        let _e345 = unnamed_3.FULL[1u];
        phi_5375_ = (_e342 >= _e345);
    }
    let _e348 = phi_5375_;
    if _e348 {
        return;
    }
    let _e351 = unnamed_4.B_X.outW;
    let _e354 = unnamed_4.B_X.outH;
    outSize_5 = vec2<f32>(_e351, _e354);
    let _e358 = unnamed_4.B_X.canvasW;
    let _e361 = unnamed_4.B_X.canvasH;
    let _e365 = unnamed_4.B_X.frOn;
    let _e367 = outSize_5;
    param_407 = _e367;
    param_408 = vec2<f32>(_e358, _e361);
    param_409 = (_e365 > 0.5f);
    let _e368 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_407), (&param_408), (&param_409));
    fg = _e368;
    let _e370 = fg.cv;
    cvSize = _e370;
    let _e372 = gid[0u];
    let _e376 = cvSize[0u];
    let _e380 = cvSize[1u];
    let _e383 = gid[1u];
    dO_2 = vec2<f32>(((f32(_e372) + 0.5f) - (0.5f * _e376)), (((0.5f * _e380) - f32(_e383)) - 0.5f));
    let _e389 = fg.on;
    if _e389 {
        let _e390 = dO_2;
        let _e392 = fg.cen;
        let _e395 = fg.sc;
        local_22 = ((_e390 - _e392) / vec2(_e395));
    } else {
        let _e398 = dO_2;
        local_22 = _e398;
    }
    let _e399 = local_22;
    dU = _e399;
    let _e401 = dU[0u];
    let _e403 = dU[1u];
    let _e406 = outSize_5;
    fuv_2 = ((vec2<f32>(_e401, -(_e403)) / _e406) + vec2(0.5f));
    let _e410 = gid;
    let _e413 = unnamed_3.TILE;
    let _e417 = textureLoad(T_inT, (bitcast<vec2<i32>>(_e410) - bitcast<vec2<i32>>(_e413.xy)), 0i);
    b_3 = _e417.xyz;
    let _e419 = b_3;
    r_4 = _e419;
    let _e421 = fuv_2[0u];
    let _e422 = (_e421 >= 0f);
    phi_5475_ = _e422;
    if _e422 {
        let _e424 = fuv_2[0u];
        phi_5475_ = (_e424 <= 1f);
    }
    let _e427 = phi_5475_;
    phi_5481_ = _e427;
    if _e427 {
        let _e429 = fuv_2[1u];
        phi_5481_ = (_e429 >= 0f);
    }
    let _e432 = phi_5481_;
    phi_5487_ = _e432;
    if _e432 {
        let _e434 = fuv_2[1u];
        phi_5487_ = (_e434 <= 1f);
    }
    let _e437 = phi_5487_;
    if _e437 {
        keep = 0f;
        let _e439 = fg.on;
        if _e439 {
            let _e442 = unnamed_4.B_X.ftw0_;
            let _e445 = unnamed_4.B_X.ftw1_;
            let _e448 = unnamed_4.B_X.ftw2_;
            let _e452 = unnamed_4.B_X.ftc0_;
            let _e455 = unnamed_4.B_X.ftc1_;
            let _e458 = unnamed_4.B_X.ftc2_;
            let _e460 = dO_2;
            param_410 = _e460;
            let _e461 = fg;
            param_411 = _e461;
            let _e462 = outSize_5;
            param_412 = _e462;
            param_413 = 1f;
            param_414 = vec4<f32>(_e442, _e445, _e448, 1f);
            param_415 = vec3<f32>(_e452, _e455, _e458);
            let _e463 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_410), (&param_411), (&param_412), (&param_413), (&param_414), (&param_415));
            keep = clamp(_e463.w, 0f, 1f);
        }
        let _e466 = b_3;
        param_416 = _e466;
        let _e467 = fuv_2;
        param_417 = _e467;
        param_418 = 1i;
        let _e468 = outSize_5;
        param_419 = _e468;
        let _e471 = unnamed_4.B_X.dustLod;
        param_420 = _e471;
        param_421 = 0f;
        let _e472 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_416), (&param_417), (&param_418), (&param_419), (&param_420), (&param_421));
        let _e473 = b_3;
        let _e474 = keep;
        r_4 = mix(_e472, _e473, vec3(_e474));
    }
    let _e477 = gid;
    let _e480 = unnamed_3.TILE;
    let _e486 = unnamed_4.B_X.p3_;
    if (_e486 > 0.5f) {
        let _e488 = r_4;
        param_422 = _e488;
        let _e489 = srgb2p3_u0028_vf3_u003b((&param_422));
        local_23 = _e489;
    } else {
        let _e490 = r_4;
        local_23 = _e490;
    }
    let _e491 = local_23;
    textureStore(T_outT, (bitcast<vec2<i32>>(_e477) - bitcast<vec2<i32>>(_e480.xy)), vec4<f32>(_e491.x, _e491.y, _e491.z, 1f));
    let _e498 = unnamed_4.B_X.hdr;
    if (_e498 > 0.5f) {
        let _e500 = gid;
        let _e503 = unnamed_3.TILE;
        let _e507 = textureLoad(T_hdrInT, (bitcast<vec2<i32>>(_e500) - bitcast<vec2<i32>>(_e503.xy)), 0i);
        h_5 = _e507.xyz;
        let _e509 = b_3;
        param_423 = _e509;
        let _e510 = s2lx_u0028_vf3_u003b((&param_423));
        yb = dot(_e510, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e512 = h_5;
        yh = dot(_e512, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e514 = yb;
        if (_e514 > 0.0001f) {
            let _e516 = yh;
            let _e517 = yb;
            local_24 = clamp((_e516 / _e517), 0.5f, 16f);
        } else {
            local_24 = 1f;
        }
        let _e520 = local_24;
        gain = _e520;
        let _e521 = gid;
        let _e524 = unnamed_3.TILE;
        let _e528 = r_4;
        param_424 = _e528;
        let _e529 = s2lx_u0028_vf3_u003b((&param_424));
        let _e530 = gain;
        let _e531 = (_e529 * _e530);
        textureStore(T_hdrOutT, (bitcast<vec2<i32>>(_e521) - bitcast<vec2<i32>>(_e524.xy)), vec4<f32>(_e531.x, _e531.y, _e531.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
