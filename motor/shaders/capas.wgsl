struct FrameGeo {
    on: bool,
    st: i32,
    T: f32,
    cen: vec2<f32>,
    hp: vec2<f32>,
    sc: f32,
    cv: vec2<f32>,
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

@group(1) @binding(0)
var<storage> unnamed: BB0_;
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
var<storage> unnamed_1: BB2_;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(3) @binding(0)
var<uniform> unnamed_2: Trozo;
@group(1) @binding(1)
var<storage> unnamed_3: BB1_;
@group(0) @binding(0)
var T_inT: texture_2d<f32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_hdrInT: texture_2d<f32>;
@group(0) @binding(3)
var T_hdrOutT: texture_storage_2d<rgba16float,write>;

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e300 = (*a);
    let _e301 = (*b);
    let _e302 = (*c);
    return select(_e300, _e301, _e302);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e299 = (*a_1);
    let _e300 = (*b_1);
    return (_e299 <= _e300);
}

fn s2l_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e305 = (*c_1);
    lo = (_e305 / vec3(12.92f));
    let _e308 = (*c_1);
    hi = pow(((max(_e308, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e315 = (*c_1);
    param = _e315;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e316 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e317 = hi;
    param_2 = _e317;
    let _e318 = lo;
    param_3 = _e318;
    param_4 = _e316;
    let _e319 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e319;
}

fn s2lx_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: vec3<f32>;

    let _e299 = (*c_2);
    let _e301 = (*c_2);
    param_5 = abs(_e301);
    let _e303 = s2l_u0028_vf3_u003b((&param_5));
    return (sign(_e299) * _e303);
}

fn l2s1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e299 = (*v);
    if (_e299 <= 0.0031308f) {
        let _e301 = (*v);
        local = (_e301 * 12.92f);
    } else {
        let _e303 = (*v);
        local = ((1.055f * pow(_e303, 0.41666666f)) - 0.055f);
    }
    let _e307 = local;
    return _e307;
}

fn srgb2p3_u0028_vf3_u003b(c_3: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l: vec3<f32>;
    var param_6: vec3<f32>;
    var p: vec3<f32>;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;

    let _e304 = (*c_3);
    param_6 = _e304;
    let _e305 = s2lx_u0028_vf3_u003b((&param_6));
    l = _e305;
    let _e306 = l;
    let _e308 = l;
    let _e310 = l;
    p = vec3<f32>(dot(_e306, vec3<f32>(0.8224621f, 0.177538f, 0f)), dot(_e308, vec3<f32>(0.0331941f, 0.9668058f, 0f)), dot(_e310, vec3<f32>(0.0170827f, 0.0723974f, 0.9105199f)));
    let _e314 = p[0u];
    param_7 = clamp(_e314, 0f, 1f);
    let _e316 = l2s1_u0028_f1_u003b((&param_7));
    let _e318 = p[1u];
    param_8 = clamp(_e318, 0f, 1f);
    let _e320 = l2s1_u0028_f1_u003b((&param_8));
    let _e322 = p[2u];
    param_9 = clamp(_e322, 0f, 1f);
    let _e324 = l2s1_u0028_f1_u003b((&param_9));
    return vec3<f32>(_e316, _e320, _e324);
}

fn lyLum_u0028_vf3_u003b(c_4: ptr<function, vec3<f32>>) -> f32 {
    let _e298 = (*c_4);
    return dot(_e298, vec3<f32>(0.3f, 0.59f, 0.11f));
}

fn lyClip_u0028_vf3_u003b(c_5: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l_1: f32;
    var param_10: vec3<f32>;
    var n: f32;
    var x: f32;

    let _e302 = (*c_5);
    param_10 = _e302;
    let _e303 = lyLum_u0028_vf3_u003b((&param_10));
    l_1 = _e303;
    let _e305 = (*c_5)[0u];
    let _e307 = (*c_5)[1u];
    let _e309 = (*c_5)[2u];
    n = min(_e305, min(_e307, _e309));
    let _e313 = (*c_5)[0u];
    let _e315 = (*c_5)[1u];
    let _e317 = (*c_5)[2u];
    x = max(_e313, max(_e315, _e317));
    let _e320 = n;
    if (_e320 < 0f) {
        let _e322 = l_1;
        let _e323 = (*c_5);
        let _e324 = l_1;
        let _e327 = l_1;
        let _e329 = l_1;
        let _e330 = n;
        (*c_5) = (vec3(_e322) + (((_e323 - vec3(_e324)) * _e327) / vec3(max((_e329 - _e330), 0.00001f))));
    }
    let _e337 = x;
    if (_e337 > 1f) {
        let _e339 = l_1;
        let _e340 = (*c_5);
        let _e341 = l_1;
        let _e344 = l_1;
        let _e347 = x;
        let _e348 = l_1;
        (*c_5) = (vec3(_e339) + (((_e340 - vec3(_e341)) * (1f - _e344)) / vec3(max((_e347 - _e348), 0.00001f))));
    }
    let _e355 = (*c_5);
    return _e355;
}

fn lySetLum_u0028_vf3_u003b_f1_u003b(c_6: ptr<function, vec3<f32>>, l_2: ptr<function, f32>) -> vec3<f32> {
    var param_11: vec3<f32>;
    var param_12: vec3<f32>;

    let _e301 = (*c_6);
    let _e302 = (*l_2);
    let _e303 = (*c_6);
    param_11 = _e303;
    let _e304 = lyLum_u0028_vf3_u003b((&param_11));
    param_12 = (_e301 + vec3((_e302 - _e304)));
    let _e308 = lyClip_u0028_vf3_u003b((&param_12));
    return _e308;
}

fn lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b(m: ptr<function, i32>, B: ptr<function, vec3<f32>>, S: ptr<function, vec3<f32>>) -> vec3<f32> {
    var D: vec3<f32>;
    var param_13: vec3<f32>;
    var param_14: vec3<f32>;
    var param_15: f32;
    var param_16: vec3<f32>;
    var param_17: vec3<f32>;
    var param_18: f32;

    let _e307 = (*m);
    if (_e307 == 1i) {
        let _e309 = (*B);
        let _e310 = (*S);
        return (_e309 * _e310);
    }
    let _e312 = (*m);
    if (_e312 == 2i) {
        let _e314 = (*B);
        let _e317 = (*S);
        return (vec3(1f) - ((vec3(1f) - _e314) * (vec3(1f) - _e317)));
    }
    let _e323 = (*m);
    if (_e323 == 3i) {
        let _e325 = (*B);
        let _e327 = (*S);
        let _e329 = (*B);
        let _e333 = (*S);
        let _e339 = (*B);
        return mix(((_e325 * 2f) * _e327), (vec3(1f) - (((vec3(1f) - _e329) * 2f) * (vec3(1f) - _e333))), step(vec3(0.5f), _e339));
    }
    let _e343 = (*m);
    if (_e343 == 4i) {
        let _e345 = (*B);
        let _e349 = (*B);
        let _e353 = (*B);
        let _e355 = (*B);
        let _e358 = (*B);
        D = mix((((((_e345 * 16f) - vec3(12f)) * _e349) + vec3(4f)) * _e353), sqrt(max(_e355, vec3<f32>(0f, 0f, 0f))), step(vec3(0.25f), _e358));
        let _e362 = (*B);
        let _e363 = (*S);
        let _e367 = (*B);
        let _e369 = (*B);
        let _e374 = (*B);
        let _e375 = (*S);
        let _e379 = D;
        let _e380 = (*B);
        let _e384 = (*S);
        return mix((_e362 - (((vec3(1f) - (_e363 * 2f)) * _e367) * (vec3(1f) - _e369))), (_e374 + (((_e375 * 2f) - vec3(1f)) * (_e379 - _e380))), step(vec3(0.5f), _e384));
    }
    let _e388 = (*m);
    if (_e388 == 5i) {
        let _e390 = (*B);
        let _e392 = (*S);
        let _e394 = (*B);
        let _e398 = (*S);
        let _e404 = (*S);
        return mix(((_e390 * 2f) * _e392), (vec3(1f) - (((vec3(1f) - _e394) * 2f) * (vec3(1f) - _e398))), step(vec3(0.5f), _e404));
    }
    let _e408 = (*m);
    if (_e408 == 6i) {
        let _e410 = (*B);
        let _e411 = (*S);
        return min(_e410, _e411);
    }
    let _e413 = (*m);
    if (_e413 == 7i) {
        let _e415 = (*B);
        let _e416 = (*S);
        return max(_e415, _e416);
    }
    let _e418 = (*m);
    if (_e418 == 8i) {
        let _e420 = (*B);
        let _e421 = (*S);
        return min((_e420 / max((vec3(1f) - _e421), vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f));
    }
    let _e427 = (*m);
    if (_e427 == 9i) {
        let _e429 = (*B);
        let _e432 = (*S);
        return (vec3(1f) - min(((vec3(1f) - _e429) / max(_e432, vec3<f32>(0.001f, 0.001f, 0.001f))), vec3<f32>(1f, 1f, 1f)));
    }
    let _e438 = (*m);
    if (_e438 == 10i) {
        let _e440 = (*B);
        let _e441 = (*S);
        return abs((_e440 - _e441));
    }
    let _e444 = (*m);
    if (_e444 == 11i) {
        let _e446 = (*B);
        let _e447 = (*S);
        let _e449 = (*B);
        let _e451 = (*S);
        return ((_e446 + _e447) - ((_e449 * 2f) * _e451));
    }
    let _e454 = (*m);
    if (_e454 == 12i) {
        let _e456 = (*B);
        let _e457 = (*S);
        return min((_e456 + _e457), vec3<f32>(1f, 1f, 1f));
    }
    let _e460 = (*m);
    if (_e460 == 13i) {
        let _e462 = (*B);
        param_13 = _e462;
        let _e463 = lyLum_u0028_vf3_u003b((&param_13));
        let _e464 = (*S);
        param_14 = _e464;
        param_15 = _e463;
        let _e465 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_14), (&param_15));
        return _e465;
    }
    let _e466 = (*m);
    if (_e466 == 14i) {
        let _e468 = (*S);
        param_16 = _e468;
        let _e469 = lyLum_u0028_vf3_u003b((&param_16));
        let _e470 = (*B);
        param_17 = _e470;
        param_18 = _e469;
        let _e471 = lySetLum_u0028_vf3_u003b_f1_u003b((&param_17), (&param_18));
        return _e471;
    }
    let _e472 = (*S);
    return _e472;
}

fn lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b(i: ptr<function, i32>, uv: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec4<f32> {
    let _e300 = (*i);
    if (_e300 == 0i) {
        let _e302 = (*uv);
        let _e303 = (*lod);
        let _e304 = textureSampleLevel(T_ly0_, sDust, _e302, _e303);
        return _e304;
    }
    let _e305 = (*i);
    if (_e305 == 1i) {
        let _e307 = (*uv);
        let _e308 = (*lod);
        let _e309 = textureSampleLevel(T_ly1_, sDust, _e307, _e308);
        return _e309;
    }
    let _e310 = (*i);
    if (_e310 == 2i) {
        let _e312 = (*uv);
        let _e313 = (*lod);
        let _e314 = textureSampleLevel(T_ly2_, sDust, _e312, _e313);
        return _e314;
    }
    let _e315 = (*uv);
    let _e316 = (*lod);
    let _e317 = textureSampleLevel(T_ly3_, sDust, _e315, _e316);
    return _e317;
}

fn toSrgb22_u0028_vf3_u003b(c_7: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e298 = (*c_7);
    return pow(max(_e298, vec3<f32>(0f, 0f, 0f)), vec3<f32>(0.45454547f, 0.45454547f, 0.45454547f));
}

fn toLin22_u0028_vf3_u003b(c_8: ptr<function, vec3<f32>>) -> vec3<f32> {
    let _e298 = (*c_8);
    return pow(max(_e298, vec3<f32>(0f, 0f, 0f)), vec3<f32>(2.2f, 2.2f, 2.2f));
}

fn hue2rgb_u0028_f1_u003b(h: ptr<function, f32>) -> vec3<f32> {
    var p_1: vec3<f32>;

    let _e299 = (*h);
    p_1 = (abs(((fract((vec3(_e299) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e309 = p_1;
    return clamp(_e309, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn leakColor_u0028_f1_u003b_f1_u003b(L: ptr<function, f32>, hueDeg: ptr<function, f32>) -> vec3<f32> {
    var col: vec3<f32>;
    var param_19: f32;

    let _e301 = (*hueDeg);
    param_19 = fract((_e301 / 360f));
    let _e304 = hue2rgb_u0028_f1_u003b((&param_19));
    col = _e304;
    let _e305 = col;
    let _e307 = col;
    let _e308 = (*L);
    col = mix((_e305 * vec3<f32>(1f, 0.55f, 0.45f)), _e307, vec3(smoothstep(0.05f, 0.6f, _e308)));
    let _e312 = col;
    let _e313 = (*L);
    return mix(_e312, vec3<f32>(1f, 0.86f, 0.6f), vec3((0.55f * smoothstep(0.35f, 1.3f, _e313))));
}

fn dl_hash12_u0028_vf2_u003b(p_2: ptr<function, vec2<f32>>) -> f32 {
    var p3_: vec3<f32>;

    let _e300 = (*p_2)[0u];
    let _e302 = (*p_2)[1u];
    let _e304 = (*p_2)[0u];
    p3_ = fract((vec3<f32>(_e300, _e302, _e304) * 0.1031f));
    let _e308 = p3_;
    let _e309 = p3_;
    let _e314 = p3_;
    p3_ = (_e314 + vec3(dot(_e308, (_e309.yzx + vec3(33.33f)))));
    let _e318 = p3_[0u];
    let _e320 = p3_[1u];
    let _e323 = p3_[2u];
    return fract(((_e318 + _e320) * _e323));
}

fn dl_wn_u0028_vf2_u003b_f1_u003b(c_9: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
    var param_20: vec2<f32>;

    let _e300 = (*c_9);
    let _e301 = (*seed);
    param_20 = (_e300 + vec2(_e301));
    let _e304 = dl_hash12_u0028_vf2_u003b((&param_20));
    return ((_e304 - 0.5f) * 3.4641016f);
}

fn dl_win_u0028_f1_u003b(d: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e299 = (*d);
    let _e300 = (*d);
    t = max(0f, (1f - ((_e299 * _e300) * 0.25f)));
    let _e305 = t;
    let _e306 = t;
    return (_e305 * _e306);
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

    let _e317 = (*p_3);
    i_1 = floor(_e317);
    let _e319 = (*p_3);
    let _e320 = i_1;
    f = (_e319 - _e320);
    let _e322 = (*sigma);
    let _e324 = (*sigma);
    inv = (1f / ((2f * _e322) * _e324));
    nx = 0f;
    ny = 0f;
    k = 0i;
    loop {
        let _e327 = k;
        if (_e327 < 4i) {
            let _e330 = f[0u];
            let _e331 = k;
            dx = (_e330 - f32((_e331 - 1i)));
            let _e336 = f[1u];
            let _e337 = k;
            dy = (_e336 - f32((_e337 - 1i)));
            let _e341 = k;
            let _e342 = dx;
            let _e344 = dx;
            let _e346 = inv;
            let _e349 = dx;
            param_21 = _e349;
            let _e350 = dl_win_u0028_f1_u003b((&param_21));
            wx[_e341] = (exp(((-(_e342) * _e344) * _e346)) * _e350);
            let _e353 = k;
            let _e354 = dy;
            let _e356 = dy;
            let _e358 = inv;
            let _e361 = dy;
            param_22 = _e361;
            let _e362 = dl_win_u0028_f1_u003b((&param_22));
            wy[_e353] = (exp(((-(_e354) * _e356) * _e358)) * _e362);
            let _e365 = k;
            let _e367 = wx[_e365];
            let _e368 = k;
            let _e370 = wx[_e368];
            let _e372 = nx;
            nx = (_e372 + (_e367 * _e370));
            let _e374 = k;
            let _e376 = wy[_e374];
            let _e377 = k;
            let _e379 = wy[_e377];
            let _e381 = ny;
            ny = (_e381 + (_e376 * _e379));
            continue;
        } else {
            break;
        }
        continuing {
            let _e383 = k;
            k = (_e383 + 1i);
        }
    }
    acc = 0f;
    y = 0i;
    loop {
        let _e385 = y;
        if (_e385 < 4i) {
            x_1 = 0i;
            loop {
                let _e387 = x_1;
                if (_e387 < 4i) {
                    let _e389 = x_1;
                    let _e391 = wx[_e389];
                    let _e392 = y;
                    let _e394 = wy[_e392];
                    let _e396 = i_1;
                    let _e397 = x_1;
                    let _e400 = y;
                    param_23 = (_e396 + vec2<f32>(f32((_e397 - 1i)), f32((_e400 - 1i))));
                    let _e405 = (*seed_1);
                    param_24 = _e405;
                    let _e406 = dl_wn_u0028_vf2_u003b_f1_u003b((&param_23), (&param_24));
                    let _e408 = acc;
                    acc = (_e408 + ((_e391 * _e394) * _e406));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e410 = x_1;
                    x_1 = (_e410 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e412 = y;
            y = (_e412 + 1i);
        }
    }
    let _e414 = acc;
    let _e415 = nx;
    let _e416 = ny;
    return (_e414 / sqrt((_e415 * _e416)));
}

fn dl_sh1_u0028_f1_u003b_f1_u003b(s: ptr<function, f32>, k_1: ptr<function, f32>) -> f32 {
    var param_25: vec2<f32>;

    let _e300 = (*s);
    let _e302 = (*k_1);
    let _e305 = (*s);
    let _e307 = (*k_1);
    param_25 = vec2<f32>(((_e300 * 12.9898f) + (_e302 * 78.233f)), ((_e305 * 3.1731f) + (_e307 * 5.7131f)));
    let _e311 = dl_hash12_u0028_vf2_u003b((&param_25));
    return _e311;
}

fn leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b(fuvDown: ptr<function, vec2<f32>>, outSize: ptr<function, vec2<f32>>, leak: ptr<function, f32>, leakHue: ptr<function, f32>, leakAngle: ptr<function, f32>, leakSeed: ptr<function, f32>, leakType: ptr<function, f32>) -> vec3<f32> {
    var fuv: vec2<f32>;
    var mx: f32;
    var sv: vec2<f32>;
    var local_1: vec2<f32>;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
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
    var param_30: vec2<f32>;
    var param_31: f32;
    var param_32: f32;
    var streak: f32;
    var param_33: vec2<f32>;
    var param_34: f32;
    var param_35: f32;
    var prof: f32;
    var L_1: f32;
    var param_36: f32;
    var param_37: f32;
    var param_38: vec3<f32>;
    var tt: f32;
    var sc_1: vec2<f32>;
    var dist_1: f32;
    var n1_1: f32;
    var param_39: vec2<f32>;
    var param_40: f32;
    var param_41: f32;
    var L_2: f32;
    var param_42: f32;
    var param_43: f32;
    var param_44: vec3<f32>;
    var sp: f32;
    var tp: f32;
    var z1_: f32;
    var z2_: f32;
    var band: f32;
    var v_1: f32;
    var param_45: vec2<f32>;
    var param_46: f32;
    var param_47: f32;
    var L_3: f32;
    var param_48: f32;
    var param_49: f32;
    var param_50: vec3<f32>;
    var tt_1: f32;
    var sc_2: vec2<f32>;
    var ax: vec2<f32>;
    var r: vec2<f32>;
    var along_1: f32;
    var lat: f32;
    var w: f32;
    var n1_2: f32;
    var param_51: vec2<f32>;
    var param_52: f32;
    var param_53: f32;
    var zl: f32;
    var L_4: f32;
    var param_54: f32;
    var param_55: f32;
    var param_56: vec3<f32>;
    var sp_1: f32;
    var n1_3: f32;
    var param_57: vec2<f32>;
    var param_58: f32;
    var param_59: f32;
    var sm: f32;
    var L_5: f32;
    var param_60: f32;
    var param_61: f32;
    var param_62: vec3<f32>;
    var s_1: f32;
    var ns: i32;
    var param_63: f32;
    var param_64: f32;
    var i_3: i32;
    var fi_1: f32;
    var k_2: f32;
    var ang_1: f32;
    var param_65: f32;
    var param_66: f32;
    var param_67: f32;
    var param_68: f32;
    var dr_1: vec2<f32>;
    var tt_2: f32;
    var sc_3: vec2<f32>;
    var param_69: f32;
    var param_70: f32;
    var phi: f32;
    var param_71: f32;
    var param_72: f32;
    var st: f32;
    var param_73: f32;
    var param_74: f32;
    var e1_: vec2<f32>;
    var e2_: vec2<f32>;
    var ra: f32;
    var param_75: f32;
    var param_76: f32;
    var rb: f32;
    var param_77: f32;
    var param_78: f32;
    var param_79: f32;
    var param_80: f32;
    var param_81: f32;
    var param_82: f32;
    var q_1: vec2<f32>;
    var uu: f32;
    var vv: f32;
    var d2_: f32;
    var lobe: f32;
    var R: f32;
    var param_83: f32;
    var param_84: f32;
    var zr: f32;
    var n1_4: f32;
    var param_85: vec2<f32>;
    var param_86: f32;
    var param_87: f32;
    var amp: f32;
    var param_88: f32;
    var param_89: f32;
    var L_6: f32;
    var hue: f32;
    var param_90: f32;
    var param_91: f32;
    var param_92: f32;
    var param_93: f32;
    var param_94: vec3<f32>;
    var e: f32;
    var an: f32;
    var ud: vec2<f32>;
    var n1_5: f32;
    var param_95: vec2<f32>;
    var param_96: f32;
    var param_97: f32;
    var side: f32;
    var L_7: f32;
    var param_98: f32;
    var param_99: f32;
    var param_100: vec3<f32>;

    let _e462 = (*fuvDown)[0u];
    let _e464 = (*fuvDown)[1u];
    fuv = vec2<f32>(_e462, (1f - _e464));
    let _e468 = (*outSize)[0u];
    let _e470 = (*outSize)[1u];
    mx = max(_e468, _e470);
    let _e472 = (*leakSeed);
    if (_e472 > 0.5f) {
        let _e474 = (*leakSeed);
        param_26 = _e474;
        param_27 = 91f;
        let _e475 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_26), (&param_27));
        let _e476 = (*leakSeed);
        param_28 = _e476;
        param_29 = 92f;
        let _e477 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_28), (&param_29));
        local_1 = (vec2<f32>(_e475, _e477) * 60f);
    } else {
        local_1 = vec2<f32>(0f, 0f);
    }
    let _e480 = local_1;
    sv = _e480;
    let _e481 = (*outSize);
    let _e483 = mx;
    hx = ((_e481 * 0.5f) / vec2(_e483));
    let _e486 = fuv;
    let _e489 = (*outSize);
    let _e491 = mx;
    Q = (((_e486 - vec2(0.5f)) * _e489) / vec2(_e491));
    let _e494 = (*leakType);
    ty = i32((_e494 + 0.5f));
    let _e497 = (*leakAngle);
    a0_ = (_e497 * 0.017453292f);
    let _e499 = a0_;
    let _e501 = a0_;
    dir = vec2<f32>(cos(_e499), -(sin(_e501)));
    let _e506 = dir[1u];
    let _e509 = dir[0u];
    per = vec2<f32>(-(_e506), _e509);
    acc_1 = vec3<f32>(0f, 0f, 0f);
    let _e511 = ty;
    if (_e511 == 0i) {
        i_2 = 0i;
        loop {
            let _e513 = i_2;
            if (_e513 < 2i) {
                let _e515 = i_2;
                fi = f32(_e515);
                let _e517 = a0_;
                let _e518 = fi;
                ang = (_e517 + (_e518 * 2.4f));
                let _e521 = ang;
                let _e523 = ang;
                dr = vec2<f32>(cos(_e521), -(sin(_e523)));
                let _e527 = dr;
                sc = (vec2<f32>(0.5f, 0.5f) + (_e527 * 0.6f));
                let _e530 = fuv;
                let _e531 = sc;
                let _e533 = (*outSize);
                let _e535 = mx;
                q = (((_e530 - _e531) * _e533) / vec2(_e535));
                let _e538 = q;
                dist = length(_e538);
                let _e540 = q;
                let _e542 = dr[1u];
                let _e545 = dr[0u];
                along = dot(_e540, vec2<f32>(-(_e542), _e545));
                let _e548 = q;
                let _e549 = dr;
                radial = dot(_e548, _e549);
                let _e551 = q;
                let _e555 = fi;
                let _e559 = sv;
                let _e561 = fi;
                param_30 = ((((_e551 * 3f) + vec2(11f)) + vec2((_e555 * 17f))) + _e559);
                param_31 = 0.9f;
                param_32 = (5f + _e561);
                let _e563 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_30), (&param_31), (&param_32));
                n1_ = _e563;
                let _e564 = along;
                let _e566 = radial;
                let _e569 = fi;
                let _e573 = sv;
                let _e575 = fi;
                param_33 = ((vec2<f32>((_e564 * 5f), (_e566 * 0.8f)) + vec2((_e569 * 13f))) + _e573);
                param_34 = 0.8f;
                param_35 = (9f + _e575);
                let _e577 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_33), (&param_34), (&param_35));
                streak = _e577;
                let _e578 = dist;
                prof = exp((-(_e578) * 2.7f));
                let _e582 = prof;
                let _e583 = n1_;
                let _e588 = streak;
                let _e593 = (*leak);
                let _e596 = fi;
                L_1 = (((((_e582 * (0.55f + (0.9f * smoothstep(-0.9f, 1.2f, _e583)))) * (0.7f + (0.6f * smoothstep(-1f, 1f, _e588)))) * _e593) * 1.4f) / (1f + (0.9f * _e596)));
                let _e600 = (*leakHue);
                let _e601 = fi;
                let _e604 = L_1;
                param_36 = _e604;
                param_37 = (_e600 + (_e601 * 28f));
                let _e605 = leakColor_u0028_f1_u003b_f1_u003b((&param_36), (&param_37));
                param_38 = _e605;
                let _e606 = toLin22_u0028_vf3_u003b((&param_38));
                let _e607 = L_1;
                let _e610 = acc_1;
                acc_1 = (_e610 + ((_e606 * _e607) * 0.8f));
                continue;
            } else {
                break;
            }
            continuing {
                let _e612 = i_2;
                i_2 = (_e612 + 1i);
            }
        }
    } else {
        let _e614 = ty;
        if (_e614 == 1i) {
            let _e617 = hx[0u];
            let _e619 = dir[0u];
            let _e624 = hx[1u];
            let _e626 = dir[1u];
            tt = min((_e617 / max(abs(_e619), 0.001f)), (_e624 / max(abs(_e626), 0.001f)));
            let _e631 = dir;
            let _e632 = tt;
            sc_1 = ((_e631 * _e632) * 1.02f);
            let _e635 = Q;
            let _e636 = sc_1;
            dist_1 = length((_e635 - _e636));
            let _e639 = Q;
            let _e643 = sv;
            param_39 = (((_e639 * 2.4f) + vec2(7f)) + _e643);
            param_40 = 0.9f;
            param_41 = 21f;
            let _e645 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_39), (&param_40), (&param_41));
            n1_1 = _e645;
            let _e646 = dist_1;
            let _e651 = n1_1;
            let _e656 = (*leak);
            L_2 = (((exp(-(pow((_e646 / 0.46f), 1.6f))) * (0.72f + (0.55f * smoothstep(-1f, 1.2f, _e651)))) * _e656) * 1.7f);
            let _e659 = L_2;
            param_42 = _e659;
            let _e660 = (*leakHue);
            param_43 = _e660;
            let _e661 = leakColor_u0028_f1_u003b_f1_u003b((&param_42), (&param_43));
            param_44 = _e661;
            let _e662 = toLin22_u0028_vf3_u003b((&param_44));
            let _e663 = L_2;
            let _e666 = acc_1;
            acc_1 = (_e666 + ((_e662 * _e663) * 0.8f));
        } else {
            let _e668 = ty;
            if (_e668 == 2i) {
                let _e670 = Q;
                let _e671 = dir;
                sp = dot(_e670, _e671);
                let _e673 = Q;
                let _e674 = per;
                tp = dot(_e673, _e674);
                let _e676 = sp;
                z1_ = ((_e676 - 0.27f) / 0.085f);
                let _e679 = sp;
                z2_ = ((_e679 - 0.27f) / 0.34f);
                let _e682 = z1_;
                let _e684 = z1_;
                let _e687 = z2_;
                let _e689 = z2_;
                band = (exp((-(_e682) * _e684)) + (0.35f * exp((-(_e687) * _e689))));
                let _e694 = tp;
                let _e699 = sv;
                param_45 = ((vec2<f32>((_e694 * 3.2f), 0.5f) + vec2(31f)) + _e699);
                param_46 = 0.8f;
                param_47 = 31f;
                let _e701 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_45), (&param_46), (&param_47));
                v_1 = (0.6f + (0.8f * smoothstep(-1f, 1f, _e701)));
                let _e705 = band;
                let _e706 = v_1;
                let _e708 = tp;
                let _e713 = (*leak);
                L_3 = ((((_e705 * _e706) * (0.75f + (0.25f * smoothstep(-0.7f, 0.7f, _e708)))) * _e713) * 1.4f);
                let _e716 = (*leakHue);
                let _e717 = sp;
                let _e720 = L_3;
                param_48 = _e720;
                param_49 = (_e716 + (14f * _e717));
                let _e721 = leakColor_u0028_f1_u003b_f1_u003b((&param_48), (&param_49));
                param_50 = _e721;
                let _e722 = toLin22_u0028_vf3_u003b((&param_50));
                let _e723 = L_3;
                let _e726 = acc_1;
                acc_1 = (_e726 + ((_e722 * _e723) * 0.8f));
            } else {
                let _e728 = ty;
                if (_e728 == 3i) {
                    let _e731 = hx[0u];
                    let _e733 = dir[0u];
                    let _e738 = hx[1u];
                    let _e740 = dir[1u];
                    tt_1 = min((_e731 / max(abs(_e733), 0.001f)), (_e738 / max(abs(_e740), 0.001f)));
                    let _e745 = dir;
                    let _e746 = tt_1;
                    sc_2 = ((_e745 * _e746) * 1.05f);
                    let _e749 = dir;
                    ax = -(_e749);
                    let _e751 = Q;
                    let _e752 = sc_2;
                    r = (_e751 - _e752);
                    let _e754 = r;
                    let _e755 = ax;
                    along_1 = dot(_e754, _e755);
                    let _e757 = r;
                    let _e759 = ax[1u];
                    let _e762 = ax[0u];
                    lat = dot(_e757, vec2<f32>(-(_e759), _e762));
                    let _e765 = along_1;
                    w = (0.035f + (0.16f * max(_e765, 0f)));
                    let _e769 = lat;
                    let _e771 = along_1;
                    let _e776 = sv;
                    param_51 = ((vec2<f32>((_e769 * 7f), (_e771 * 2f)) + vec2(41f)) + _e776);
                    param_52 = 0.8f;
                    param_53 = 33f;
                    let _e778 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_51), (&param_52), (&param_53));
                    n1_2 = _e778;
                    let _e779 = lat;
                    let _e780 = w;
                    zl = (_e779 / _e780);
                    let _e782 = zl;
                    let _e784 = zl;
                    let _e787 = along_1;
                    let _e793 = along_1;
                    let _e796 = n1_2;
                    let _e801 = (*leak);
                    L_4 = (((((exp((-(_e782) * _e784)) * exp((-(max(_e787, 0f)) * 1.15f))) * smoothstep(-0.05f, 0.08f, _e793)) * (0.65f + (0.7f * smoothstep(-1f, 1f, _e796)))) * _e801) * 2f);
                    let _e804 = (*leakHue);
                    let _e805 = along_1;
                    let _e808 = L_4;
                    param_54 = _e808;
                    param_55 = (_e804 + (20f * _e805));
                    let _e809 = leakColor_u0028_f1_u003b_f1_u003b((&param_54), (&param_55));
                    param_56 = _e809;
                    let _e810 = toLin22_u0028_vf3_u003b((&param_56));
                    let _e811 = L_4;
                    let _e814 = acc_1;
                    acc_1 = (_e814 + ((_e810 * _e811) * 0.8f));
                } else {
                    let _e816 = ty;
                    if (_e816 == 4i) {
                        let _e818 = Q;
                        let _e819 = dir;
                        let _e821 = dir;
                        let _e823 = hx;
                        sp_1 = (dot(_e818, _e819) / max(dot(abs(_e821), _e823), 0.001f));
                        let _e827 = Q;
                        let _e831 = sv;
                        param_57 = (((_e827 * 1.7f) + vec2(3f)) + _e831);
                        param_58 = 1f;
                        param_59 = 41f;
                        let _e833 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_57), (&param_58), (&param_59));
                        n1_3 = _e833;
                        let _e834 = sp_1;
                        sm = smoothstep(-0.15f, 1f, _e834);
                        let _e836 = sm;
                        let _e837 = sm;
                        let _e839 = n1_3;
                        let _e844 = (*leak);
                        L_5 = ((((_e836 * _e837) * (0.72f + (0.5f * smoothstep(-1f, 1f, _e839)))) * _e844) * 1.15f);
                        let _e847 = (*leakHue);
                        let _e848 = sp_1;
                        let _e851 = L_5;
                        param_60 = _e851;
                        param_61 = (_e847 + (22f * _e848));
                        let _e852 = leakColor_u0028_f1_u003b_f1_u003b((&param_60), (&param_61));
                        param_62 = _e852;
                        let _e853 = toLin22_u0028_vf3_u003b((&param_62));
                        let _e854 = L_5;
                        let _e857 = acc_1;
                        acc_1 = (_e857 + ((_e853 * _e854) * 0.8f));
                    } else {
                        let _e859 = ty;
                        if (_e859 == 6i) {
                            let _e861 = (*leakSeed);
                            s_1 = (_e861 + 1f);
                            let _e863 = s_1;
                            param_63 = _e863;
                            param_64 = 1f;
                            let _e864 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_63), (&param_64));
                            ns = (1i + i32(floor((_e864 * 2.999f))));
                            i_3 = 0i;
                            loop {
                                let _e869 = i_3;
                                if (_e869 < 3i) {
                                    let _e871 = i_3;
                                    let _e872 = ns;
                                    if (_e871 >= _e872) {
                                        break;
                                    }
                                    let _e874 = i_3;
                                    fi_1 = f32(_e874);
                                    let _e876 = fi_1;
                                    k_2 = (10f * _e876);
                                    let _e878 = a0_;
                                    let _e879 = k_2;
                                    let _e881 = s_1;
                                    param_65 = _e881;
                                    param_66 = (2f + _e879);
                                    let _e882 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_65), (&param_66));
                                    let _e886 = fi_1;
                                    let _e887 = k_2;
                                    let _e889 = s_1;
                                    param_67 = _e889;
                                    param_68 = (3f + _e887);
                                    let _e890 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_67), (&param_68));
                                    ang_1 = ((_e878 + ((_e882 - 0.5f) * 5.4f)) + (_e886 * (1.5f + (1.8f * _e890))));
                                    let _e895 = ang_1;
                                    let _e897 = ang_1;
                                    dr_1 = vec2<f32>(cos(_e895), -(sin(_e897)));
                                    let _e902 = hx[0u];
                                    let _e904 = dr_1[0u];
                                    let _e909 = hx[1u];
                                    let _e911 = dr_1[1u];
                                    tt_2 = min((_e902 / max(abs(_e904), 0.001f)), (_e909 / max(abs(_e911), 0.001f)));
                                    let _e916 = dr_1;
                                    let _e917 = tt_2;
                                    let _e919 = k_2;
                                    let _e921 = s_1;
                                    param_69 = _e921;
                                    param_70 = (4f + _e919);
                                    let _e922 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_69), (&param_70));
                                    sc_3 = ((_e916 * _e917) * mix(0.8f, 1.14f, _e922));
                                    let _e925 = k_2;
                                    let _e927 = s_1;
                                    param_71 = _e927;
                                    param_72 = (5f + _e925);
                                    let _e928 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_71), (&param_72));
                                    phi = (_e928 * 6.2832f);
                                    let _e930 = k_2;
                                    let _e932 = s_1;
                                    param_73 = _e932;
                                    param_74 = (6f + _e930);
                                    let _e933 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_73), (&param_74));
                                    st = _e933;
                                    let _e934 = phi;
                                    let _e936 = phi;
                                    e1_ = vec2<f32>(cos(_e934), sin(_e936));
                                    let _e940 = e1_[1u];
                                    let _e943 = e1_[0u];
                                    e2_ = vec2<f32>(-(_e940), _e943);
                                    let _e945 = k_2;
                                    let _e947 = s_1;
                                    param_75 = _e947;
                                    param_76 = (7f + _e945);
                                    let _e948 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_75), (&param_76));
                                    ra = mix(0.12f, 0.52f, _e948);
                                    let _e950 = ra;
                                    let _e951 = k_2;
                                    let _e953 = s_1;
                                    param_77 = _e953;
                                    param_78 = (8f + _e951);
                                    let _e954 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_77), (&param_78));
                                    rb = (_e950 * mix(0.22f, 1f, _e954));
                                    let _e957 = st;
                                    let _e959 = st;
                                    if ((_e957 > 0.34f) && (_e959 < 0.67f)) {
                                        let _e962 = k_2;
                                        let _e964 = s_1;
                                        param_79 = _e964;
                                        param_80 = (9f + _e962);
                                        let _e965 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_79), (&param_80));
                                        ra = mix(0.55f, 1.1f, _e965);
                                        let _e967 = k_2;
                                        let _e969 = s_1;
                                        param_81 = _e969;
                                        param_82 = (10f + _e967);
                                        let _e970 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_81), (&param_82));
                                        rb = mix(0.035f, 0.11f, _e970);
                                    }
                                    let _e972 = Q;
                                    let _e973 = sc_3;
                                    q_1 = (_e972 - _e973);
                                    let _e975 = q_1;
                                    let _e976 = e1_;
                                    let _e978 = ra;
                                    uu = (dot(_e975, _e976) / _e978);
                                    let _e980 = q_1;
                                    let _e981 = e2_;
                                    let _e983 = rb;
                                    vv = (dot(_e980, _e981) / _e983);
                                    let _e985 = uu;
                                    let _e986 = uu;
                                    let _e988 = vv;
                                    let _e989 = vv;
                                    d2_ = ((_e985 * _e986) + (_e988 * _e989));
                                    let _e992 = d2_;
                                    lobe = exp((-(pow(_e992, 0.8f)) * 1.3f));
                                    let _e997 = st;
                                    if (_e997 >= 0.67f) {
                                        let _e999 = k_2;
                                        let _e1001 = s_1;
                                        param_83 = _e1001;
                                        param_84 = (11f + _e999);
                                        let _e1002 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_83), (&param_84));
                                        R = mix(0.22f, 0.42f, _e1002);
                                        let _e1004 = d2_;
                                        let _e1006 = ra;
                                        let _e1008 = R;
                                        zr = (((sqrt(_e1004) * _e1006) - _e1008) / 0.05f);
                                        let _e1011 = lobe;
                                        let _e1013 = zr;
                                        let _e1015 = zr;
                                        let _e1019 = d2_;
                                        lobe = ((0.8f * _e1011) + ((0.5f * exp((-(_e1013) * _e1015))) * exp((-(_e1019) * 0.25f))));
                                    }
                                    let _e1025 = uu;
                                    let _e1027 = vv;
                                    let _e1032 = fi_1;
                                    let _e1036 = sv;
                                    let _e1038 = fi_1;
                                    param_85 = (((vec2<f32>((_e1025 * 2.2f), (_e1027 * 3.4f)) + vec2(60f)) + vec2((_e1032 * 9f))) + _e1036);
                                    param_86 = 0.85f;
                                    param_87 = (61f + (_e1038 * 7f));
                                    let _e1041 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_85), (&param_86), (&param_87));
                                    n1_4 = _e1041;
                                    let _e1042 = k_2;
                                    let _e1044 = s_1;
                                    param_88 = _e1044;
                                    param_89 = (12f + _e1042);
                                    let _e1045 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_88), (&param_89));
                                    let _e1047 = fi_1;
                                    amp = (mix(0.65f, 1.25f, _e1045) / (1f + (0.55f * _e1047)));
                                    let _e1051 = lobe;
                                    let _e1052 = n1_4;
                                    let _e1057 = amp;
                                    let _e1059 = (*leak);
                                    L_6 = ((((_e1051 * (0.62f + (0.8f * smoothstep(-1f, 1.2f, _e1052)))) * _e1057) * _e1059) * 1.7f);
                                    let _e1062 = (*leakHue);
                                    let _e1063 = k_2;
                                    let _e1065 = s_1;
                                    param_90 = _e1065;
                                    param_91 = (13f + _e1063);
                                    let _e1066 = dl_sh1_u0028_f1_u003b_f1_u003b((&param_90), (&param_91));
                                    hue = (_e1062 + ((_e1066 - 0.5f) * 80f));
                                    let _e1070 = L_6;
                                    param_92 = _e1070;
                                    let _e1071 = hue;
                                    param_93 = _e1071;
                                    let _e1072 = leakColor_u0028_f1_u003b_f1_u003b((&param_92), (&param_93));
                                    param_94 = _e1072;
                                    let _e1073 = toLin22_u0028_vf3_u003b((&param_94));
                                    let _e1074 = L_6;
                                    let _e1077 = acc_1;
                                    acc_1 = (_e1077 + ((_e1073 * _e1074) * 0.8f));
                                    continue;
                                } else {
                                    break;
                                }
                                continuing {
                                    let _e1079 = i_3;
                                    i_3 = (_e1079 + 1i);
                                }
                            }
                        } else {
                            let _e1082 = hx[0u];
                            let _e1084 = Q[0u];
                            let _e1088 = hx[1u];
                            let _e1090 = Q[1u];
                            e = min((_e1082 - abs(_e1084)), (_e1088 - abs(_e1090)));
                            let _e1095 = Q[1u];
                            let _e1097 = Q[0u];
                            an = atan2(_e1095, _e1097);
                            let _e1099 = Q;
                            let _e1100 = Q;
                            ud = (_e1099 / vec2(max(length(_e1100), 0.001f)));
                            let _e1105 = ud;
                            let _e1107 = e;
                            let _e1109 = e;
                            let _e1116 = sv;
                            param_95 = ((((_e1105 * 2.4f) + vec2<f32>((_e1107 * 4f), (-(_e1109) * 2.6f))) + vec2(17f)) + _e1116);
                            param_96 = 0.8f;
                            param_97 = 51f;
                            let _e1118 = dl_bandNoise_u0028_vf2_u003b_f1_u003b_f1_u003b((&param_95), (&param_96), (&param_97));
                            n1_5 = _e1118;
                            let _e1119 = Q;
                            let _e1123 = dir;
                            side = (0.55f + (0.45f * clamp(dot(normalize((_e1119 + vec2(0.0001f))), _e1123), -1f, 1f)));
                            let _e1128 = e;
                            let _e1133 = n1_5;
                            let _e1138 = side;
                            let _e1140 = (*leak);
                            L_7 = ((((exp((-(max(_e1128, 0f)) / 0.07f)) * (0.45f + (0.9f * smoothstep(-1f, 1.3f, _e1133)))) * _e1138) * _e1140) * 1.15f);
                            let _e1143 = (*leakHue);
                            let _e1144 = an;
                            let _e1148 = L_7;
                            param_98 = _e1148;
                            param_99 = (_e1143 + (30f * sin(_e1144)));
                            let _e1149 = leakColor_u0028_f1_u003b_f1_u003b((&param_98), (&param_99));
                            param_100 = _e1149;
                            let _e1150 = toLin22_u0028_vf3_u003b((&param_100));
                            let _e1151 = L_7;
                            let _e1154 = acc_1;
                            acc_1 = (_e1154 + ((_e1150 * _e1151) * 0.8f));
                        }
                    }
                }
            }
        }
    }
    let _e1156 = acc_1;
    return _e1156;
}

fn l2s_u0028_vf3_u003b(v_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_101: f32;
    var param_102: f32;
    var param_103: f32;

    let _e302 = (*v_2)[0u];
    param_101 = max(_e302, 0f);
    let _e304 = l2s1_u0028_f1_u003b((&param_101));
    let _e306 = (*v_2)[1u];
    param_102 = max(_e306, 0f);
    let _e308 = l2s1_u0028_f1_u003b((&param_102));
    let _e310 = (*v_2)[2u];
    param_103 = max(_e310, 0f);
    let _e312 = l2s1_u0028_f1_u003b((&param_103));
    return vec3<f32>(_e304, _e308, _e312);
}

fn deSat_u0028_vf3_u003b_f1_u003b(r_1: ptr<function, vec3<f32>>, k_3: ptr<function, f32>) -> vec3<f32> {
    var l_3: f32;

    let _e300 = (*r_1);
    (*r_1) = clamp(_e300, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e302 = (*r_1);
    l_3 = dot(_e302, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e304 = l_3;
    let _e306 = (*r_1);
    let _e307 = l_3;
    let _e310 = (*k_3);
    return clamp((vec3(_e304) + ((_e306 - vec3(_e307)) * _e310)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dePrint_u0028_vf3_u003b_f1_u003b(y_1: ptr<function, vec3<f32>>, contrast: ptr<function, f32>) -> vec3<f32> {
    var l_4: vec3<f32>;
    var y2_: vec3<f32>;

    let _e301 = (*y_1);
    l_4 = log2((max(_e301, vec3<f32>(0.000001f, 0.000001f, 0.000001f)) / vec3(0.18f)));
    let _e306 = l_4;
    let _e307 = (*contrast);
    y2_ = (exp2((_e306 * _e307)) * 0.18f);
    let _e311 = y2_;
    return (max((_e311 - vec3(0.004f)), vec3<f32>(0f, 0f, 0f)) * 1.004f);
}

fn deCompress_u0028_vf3_u003b_f1_u003b(e_1: ptr<function, vec3<f32>>, k_4: ptr<function, f32>) -> vec3<f32> {
    let _e299 = (*e_1);
    let _e300 = (*k_4);
    let _e301 = (*e_1);
    return (_e299 / (vec3(1f) + (_e301 * _e300)));
}

fn deExpand_u0028_vf3_u003b_f1_u003b(y_2: ptr<function, vec3<f32>>, k_5: ptr<function, f32>) -> vec3<f32> {
    let _e299 = (*y_2);
    let _e300 = (*k_5);
    let _e301 = (*y_2);
    return (_e299 / (vec3(1f) - (clamp(_e301, vec3<f32>(0f, 0f, 0f), vec3<f32>(0.999f, 0.999f, 0.999f)) * _e300)));
}

fn deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b(mode: ptr<function, i32>, c_10: ptr<function, vec3<f32>>, S_1: ptr<function, vec3<f32>>, w_1: ptr<function, f32>, Dp: ptr<function, vec4<f32>>, pm: ptr<function, f32>) -> vec3<f32> {
    var B_1: vec3<f32>;
    var param_104: vec3<f32>;
    var T: vec3<f32>;
    var param_105: vec3<f32>;
    var k_6: f32;
    var E: vec3<f32>;
    var param_106: vec3<f32>;
    var param_107: f32;
    var param_108: vec3<f32>;
    var param_109: f32;
    var r_2: vec3<f32>;
    var param_110: vec3<f32>;
    var param_111: f32;
    var param_112: vec3<f32>;
    var param_113: f32;
    var param_114: vec3<f32>;
    var param_115: f32;
    var k_7: f32;
    var sky: vec3<f32>;
    var Ti: vec3<f32>;
    var param_116: vec3<f32>;
    var param_117: f32;
    var inside: vec3<f32>;
    var param_118: vec3<f32>;
    var param_119: f32;
    var outside: vec3<f32>;
    var param_120: vec3<f32>;
    var param_121: f32;
    var E_1: vec3<f32>;
    var param_122: vec3<f32>;
    var param_123: f32;
    var param_124: vec3<f32>;
    var param_125: f32;
    var param_126: vec3<f32>;
    var param_127: f32;
    var param_128: vec3<f32>;
    var param_129: f32;
    var param_130: vec3<f32>;
    var param_131: f32;
    var H: vec3<f32>;
    var param_132: vec3<f32>;
    var param_133: f32;
    var param_134: vec3<f32>;
    var param_135: f32;
    var b2_: vec3<f32>;
    var param_136: vec3<f32>;
    var t2_: vec3<f32>;
    var param_137: vec3<f32>;
    var param_138: vec3<f32>;
    var param_139: vec3<f32>;

    let _e353 = (*c_10);
    param_104 = clamp(_e353, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e355 = s2l_u0028_vf3_u003b((&param_104));
    B_1 = _e355;
    let _e356 = (*S_1);
    param_105 = clamp(_e356, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e358 = s2l_u0028_vf3_u003b((&param_105));
    T = _e358;
    let _e359 = (*mode);
    let _e361 = (*mode);
    if ((_e359 == 15i) || (_e361 == 16i)) {
        let _e364 = (*mode);
        k_6 = select(0.55f, 0.82f, (_e364 == 15i));
        let _e367 = B_1;
        param_106 = _e367;
        let _e368 = k_6;
        param_107 = _e368;
        let _e369 = deExpand_u0028_vf3_u003b_f1_u003b((&param_106), (&param_107));
        let _e371 = (*Dp)[2u];
        let _e374 = T;
        param_108 = _e374;
        let _e375 = k_6;
        param_109 = _e375;
        let _e376 = deExpand_u0028_vf3_u003b_f1_u003b((&param_108), (&param_109));
        let _e378 = (*Dp)[1u];
        let _e381 = (*w_1);
        E = ((_e369 * exp2(_e371)) + ((_e376 * exp2(_e378)) * _e381));
        let _e384 = E;
        param_110 = _e384;
        let _e385 = k_6;
        param_111 = _e385;
        let _e386 = deCompress_u0028_vf3_u003b_f1_u003b((&param_110), (&param_111));
        let _e387 = (*mode);
        param_112 = _e386;
        param_113 = select(1.2544f, 1.12f, (_e387 == 15i));
        let _e390 = dePrint_u0028_vf3_u003b_f1_u003b((&param_112), (&param_113));
        r_2 = _e390;
        let _e391 = (*mode);
        let _e394 = r_2;
        param_114 = _e394;
        param_115 = select(1.232f, 1.12f, (_e391 == 15i));
        let _e395 = deSat_u0028_vf3_u003b_f1_u003b((&param_114), (&param_115));
        r_2 = _e395;
    } else {
        let _e396 = (*mode);
        if (_e396 == 22i) {
            k_7 = 0.82f;
            sky = vec3<f32>(0.92f, 0.8924f, 0.8556f);
            let _e398 = T;
            param_116 = _e398;
            let _e399 = k_7;
            param_117 = _e399;
            let _e400 = deExpand_u0028_vf3_u003b_f1_u003b((&param_116), (&param_117));
            let _e401 = (*w_1);
            Ti = (_e400 * _e401);
            let _e403 = B_1;
            param_118 = _e403;
            let _e404 = k_7;
            param_119 = _e404;
            let _e405 = deExpand_u0028_vf3_u003b_f1_u003b((&param_118), (&param_119));
            let _e407 = (*Dp)[2u];
            let _e411 = Ti;
            let _e413 = (*Dp)[1u];
            inside = ((_e405 * exp2((-2f + _e407))) + (_e411 * exp2((-0.25f + _e413))));
            let _e418 = sky;
            param_120 = _e418;
            let _e419 = k_7;
            param_121 = _e419;
            let _e420 = deExpand_u0028_vf3_u003b_f1_u003b((&param_120), (&param_121));
            let _e421 = Ti;
            let _e423 = (*Dp)[1u];
            outside = (_e420 + (_e421 * exp2((-2.5f + _e423))));
            let _e428 = outside;
            let _e429 = inside;
            let _e430 = (*pm);
            E_1 = mix(_e428, _e429, vec3(clamp(_e430, 0f, 1f)));
            let _e434 = E_1;
            param_122 = _e434;
            let _e435 = k_7;
            param_123 = _e435;
            let _e436 = deCompress_u0028_vf3_u003b_f1_u003b((&param_122), (&param_123));
            param_124 = _e436;
            param_125 = 1.15f;
            let _e437 = dePrint_u0028_vf3_u003b_f1_u003b((&param_124), (&param_125));
            param_126 = _e437;
            param_127 = 1.1f;
            let _e438 = deSat_u0028_vf3_u003b_f1_u003b((&param_126), (&param_127));
            r_2 = _e438;
        } else {
            let _e439 = (*mode);
            if (_e439 == 17i) {
                let _e441 = B_1;
                let _e442 = T;
                let _e444 = (*Dp)[1u];
                let _e451 = (*w_1);
                r_2 = (_e441 * (vec3(1f) + ((clamp((_e442 * exp2((_e444 + 2f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(4f, 4f, 4f)) - vec3(1f)) * _e451)));
                let _e456 = r_2;
                param_128 = clamp(_e456, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                param_129 = 1.064f;
                let _e458 = dePrint_u0028_vf3_u003b_f1_u003b((&param_128), (&param_129));
                param_130 = _e458;
                param_131 = 1.12f;
                let _e459 = deSat_u0028_vf3_u003b_f1_u003b((&param_130), (&param_131));
                r_2 = _e459;
            } else {
                let _e460 = (*mode);
                if (_e460 == 18i) {
                    let _e462 = B_1;
                    let _e464 = T;
                    let _e466 = B_1;
                    let _e467 = T;
                    H = (((_e462 * 2f) * _e464) / max((_e466 + _e467), vec3<f32>(0.00001f, 0.00001f, 0.00001f)));
                    let _e471 = B_1;
                    let _e472 = H;
                    let _e473 = (*w_1);
                    param_132 = mix(_e471, _e472, vec3(_e473));
                    param_133 = 1.12f;
                    let _e476 = dePrint_u0028_vf3_u003b_f1_u003b((&param_132), (&param_133));
                    param_134 = _e476;
                    param_135 = 1.12f;
                    let _e477 = deSat_u0028_vf3_u003b_f1_u003b((&param_134), (&param_135));
                    r_2 = _e477;
                } else {
                    let _e478 = (*c_10);
                    param_136 = _e478;
                    let _e479 = toLin22_u0028_vf3_u003b((&param_136));
                    let _e481 = (*Dp)[2u];
                    b2_ = (_e479 * exp2(_e481));
                    let _e484 = (*S_1);
                    param_137 = clamp(_e484, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e486 = toLin22_u0028_vf3_u003b((&param_137));
                    let _e488 = (*Dp)[1u];
                    t2_ = (_e486 * exp2(_e488));
                    let _e491 = (*mode);
                    if (_e491 == 19i) {
                        let _e493 = b2_;
                        let _e494 = b2_;
                        let _e495 = t2_;
                        let _e498 = (*w_1);
                        r_2 = mix(_e493, ((_e494 + _e495) * 0.5f), vec3(_e498));
                    } else {
                        let _e501 = (*mode);
                        if (_e501 == 20i) {
                            let _e503 = b2_;
                            let _e504 = b2_;
                            let _e505 = t2_;
                            let _e507 = (*w_1);
                            r_2 = mix(_e503, max(_e504, _e505), vec3(_e507));
                        } else {
                            let _e510 = b2_;
                            let _e511 = b2_;
                            let _e512 = t2_;
                            let _e514 = (*w_1);
                            r_2 = mix(_e510, min(_e511, _e512), vec3(_e514));
                        }
                    }
                    let _e517 = r_2;
                    param_138 = _e517;
                    let _e518 = toSrgb22_u0028_vf3_u003b((&param_138));
                    return _e518;
                }
            }
        }
    }
    let _e519 = r_2;
    param_139 = _e519;
    let _e520 = l2s_u0028_vf3_u003b((&param_139));
    return _e520;
}

fn lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b(i_4: ptr<function, i32>, uv_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>) -> vec4<f32> {
    let _e300 = (*i_4);
    if (_e300 == 0i) {
        let _e302 = (*uv_1);
        let _e303 = (*lod_1);
        let _e304 = textureSampleLevel(T_ly0_, sLin, _e302, _e303);
        return _e304;
    }
    let _e305 = (*i_4);
    if (_e305 == 1i) {
        let _e307 = (*uv_1);
        let _e308 = (*lod_1);
        let _e309 = textureSampleLevel(T_ly1_, sLin, _e307, _e308);
        return _e309;
    }
    let _e310 = (*i_4);
    if (_e310 == 2i) {
        let _e312 = (*uv_1);
        let _e313 = (*lod_1);
        let _e314 = textureSampleLevel(T_ly2_, sLin, _e312, _e313);
        return _e314;
    }
    let _e315 = (*uv_1);
    let _e316 = (*lod_1);
    let _e317 = textureSampleLevel(T_ly3_, sLin, _e315, _e316);
    return _e317;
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
    var param_140: i32;
    var param_141: vec2<f32>;
    var param_142: f32;
    var e_2: f32;
    var cov: f32;
    var param_143: i32;
    var param_144: vec3<f32>;
    var param_145: vec3<f32>;
    var param_146: f32;
    var param_147: vec4<f32>;
    var param_148: f32;
    var L_8: vec3<f32>;
    var param_149: vec2<f32>;
    var param_150: vec2<f32>;
    var param_151: f32;
    var param_152: f32;
    var param_153: f32;
    var param_154: f32;
    var param_155: f32;
    var param_156: vec3<f32>;
    var param_157: i32;
    var param_158: vec2<f32>;
    var param_159: f32;
    var D_1: vec4<f32>;
    var param_160: i32;
    var param_161: vec2<f32>;
    var param_162: f32;
    var amt: f32;
    var w1_: f32;
    var w2_: f32;
    var lt: f32;
    var dk: f32;
    var param_163: i32;
    var param_164: vec3<f32>;
    var param_165: vec3<f32>;
    var param_166: i32;
    var param_167: vec3<f32>;
    var param_168: vec3<f32>;

    let _e364 = (*fuvDown_1)[0u];
    let _e366 = (*fuvDown_1)[1u];
    fuv_1 = vec2<f32>(_e364, (1f - _e366));
    let _e372 = unnamed_1.B_LY[0i][0u];
    nl = i32((_e372 + 0.5f));
    i_5 = 0i;
    loop {
        let _e375 = i_5;
        if (_e375 < 4i) {
            let _e377 = i_5;
            let _e378 = nl;
            if (_e377 >= _e378) {
                break;
            }
            let _e380 = i_5;
            let _e384 = unnamed_1.B_LY[(1i + _e380)];
            A = _e384;
            let _e386 = A[3u];
            let _e389 = (*stage);
            if (i32((_e386 + 0.5f)) != _e389) {
                continue;
            }
            let _e392 = A[0u];
            kind = i32((_e392 + 0.5f));
            let _e396 = A[2u];
            mode_1 = i32((_e396 + 0.5f));
            let _e400 = A[1u];
            op = _e400;
            let _e401 = i_5;
            let _e405 = unnamed_1.B_LY[(5i + _e401)];
            Bp = _e405;
            let _e406 = i_5;
            let _e410 = unnamed_1.B_LY[(9i + _e406)];
            Cp = _e410;
            let _e411 = i_5;
            let _e415 = unnamed_1.B_LY[(13i + _e411)];
            Dp_1 = _e415;
            let _e416 = (*c_11);
            Bc = clamp(_e416, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            S_2 = vec3<f32>(0f, 0f, 0f);
            a_2 = 0f;
            let _e418 = kind;
            if (_e418 == 0i) {
                let _e420 = Cp;
                sz = _e420.zw;
                let _e422 = fuv_1;
                let _e425 = (*outSize_1);
                let _e427 = Bp;
                let _e429 = (*outSize_1);
                q_2 = (((_e422 - vec2(0.5f)) * _e425) - (_e427.zw * _e429));
                let _e433 = Bp[1u];
                cs = cos(_e433);
                let _e436 = Bp[1u];
                sn = sin(_e436);
                let _e438 = cs;
                let _e440 = q_2[0u];
                let _e442 = sn;
                let _e444 = q_2[1u];
                let _e447 = sn;
                let _e450 = q_2[0u];
                let _e452 = cs;
                let _e454 = q_2[1u];
                q_2 = vec2<f32>(((_e438 * _e440) + (_e442 * _e444)), ((-(_e447) * _e450) + (_e452 * _e454)));
                let _e459 = (*outSize_1)[0u];
                let _e461 = sz[0u];
                let _e464 = (*outSize_1)[1u];
                let _e466 = sz[1u];
                let _e470 = Bp[0u];
                s0_ = (max((_e459 / _e461), (_e464 / _e466)) * _e470);
                let _e472 = q_2;
                let _e473 = s0_;
                let _e476 = Cp;
                let _e479 = sz;
                lp = (((_e472 / vec2(_e473)) * _e476.xy) + (_e479 * 0.5f));
                let _e482 = s0_;
                lod_2 = clamp(log2(max((1f / _e482), 1f)), 0f, 12f);
                let _e487 = lp;
                let _e488 = sz;
                tuv = clamp((_e487 / _e488), vec2(0f), vec2(1f));
                let _e494 = tuv[0u];
                let _e496 = tuv[1u];
                let _e499 = i_5;
                param_140 = _e499;
                param_141 = vec2<f32>(_e494, (1f - _e496));
                let _e500 = lod_2;
                param_142 = _e500;
                let _e501 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_140), (&param_141), (&param_142));
                T_1 = _e501;
                let _e503 = lp[0u];
                let _e505 = sz[0u];
                let _e507 = lp[0u];
                let _e511 = lp[1u];
                let _e513 = sz[1u];
                let _e515 = lp[1u];
                e_2 = min(min(_e503, (_e505 - _e507)), min(_e511, (_e513 - _e515)));
                let _e519 = e_2;
                let _e520 = s0_;
                cov = clamp(((_e519 * _e520) + 0.5f), 0f, 1f);
                let _e524 = T_1;
                S_2 = _e524.xyz;
                let _e527 = Dp_1[0u];
                if (_e527 > 0.5f) {
                    let _e529 = S_2;
                    S_2 = vec3(dot(_e529, vec3<f32>(0.299f, 0.587f, 0.114f)));
                }
                let _e532 = cov;
                let _e534 = T_1[3u];
                a_2 = (_e532 * _e534);
                let _e536 = mode_1;
                if (_e536 >= 15i) {
                    let _e538 = a_2;
                    let _e539 = op;
                    let _e542 = mode_1;
                    param_143 = _e542;
                    let _e543 = (*c_11);
                    param_144 = _e543;
                    let _e544 = S_2;
                    param_145 = _e544;
                    param_146 = clamp((_e538 * _e539), 0f, 1f);
                    let _e545 = Dp_1;
                    param_147 = _e545;
                    let _e546 = (*pm_1);
                    param_148 = _e546;
                    let _e547 = deBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_143), (&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
                    (*c_11) = _e547;
                    continue;
                }
            } else {
                let _e548 = kind;
                if (_e548 == 1i) {
                    let _e550 = (*fuvDown_1);
                    param_149 = _e550;
                    let _e551 = (*outSize_1);
                    param_150 = _e551;
                    let _e553 = Cp[0u];
                    param_151 = _e553;
                    let _e555 = Bp[1u];
                    param_152 = _e555;
                    let _e557 = Bp[3u];
                    param_153 = _e557;
                    let _e559 = Bp[2u];
                    param_154 = _e559;
                    let _e561 = Bp[0u];
                    param_155 = _e561;
                    let _e562 = leakLightV_u0028_vf2_u003b_vf2_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b_f1_u003b((&param_149), (&param_150), (&param_151), (&param_152), (&param_153), (&param_154), (&param_155));
                    L_8 = _e562;
                    let _e563 = L_8;
                    param_156 = _e563;
                    let _e564 = toSrgb22_u0028_vf3_u003b((&param_156));
                    S_2 = clamp(_e564, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                    let _e567 = S_2[0u];
                    let _e569 = S_2[1u];
                    let _e571 = S_2[2u];
                    a_2 = clamp((max(_e567, max(_e569, _e571)) * 2.5f), 0f, 1f);
                } else {
                    let _e576 = kind;
                    if (_e576 == 3i) {
                        let _e578 = (*fuvDown_1);
                        let _e579 = Bp;
                        let _e582 = Bp;
                        let _e585 = i_5;
                        param_157 = _e585;
                        param_158 = ((_e578 - _e579.xy) * _e582.zw);
                        param_159 = 0f;
                        let _e586 = lyTex_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_157), (&param_158), (&param_159));
                        S_2 = _e586.xyz;
                        a_2 = 1f;
                        let _e588 = mode_1;
                        if (_e588 == 0i) {
                            let _e590 = (*c_11);
                            let _e591 = S_2;
                            let _e592 = op;
                            (*c_11) = mix(_e590, _e591, vec3(clamp(_e592, 0f, 1f)));
                            continue;
                        }
                    } else {
                        let _e596 = fuv_1;
                        let _e597 = (*outSize_1);
                        let _e600 = (*outSize_1)[0u];
                        let _e602 = (*outSize_1)[1u];
                        let _e606 = i_5;
                        param_160 = _e606;
                        param_161 = ((_e596 * _e597) / vec2(max(_e600, _e602)));
                        let _e607 = (*dustLod);
                        param_162 = _e607;
                        let _e608 = lyTex_1_u0028_i1_u003b_vf2_u003b_f1_u003b((&param_160), (&param_161), (&param_162));
                        D_1 = _e608;
                        let _e610 = Bp[0u];
                        amt = _e610;
                        let _e611 = amt;
                        w1_ = smoothstep(0f, 0.5f, _e611);
                        let _e613 = amt;
                        w2_ = smoothstep(0.3f, 1f, _e613);
                        let _e616 = D_1[0u];
                        let _e617 = w1_;
                        let _e620 = D_1[1u];
                        let _e621 = w2_;
                        lt = clamp(((_e616 * _e617) + (_e620 * _e621)), 0f, 1f);
                        let _e626 = D_1[2u];
                        let _e627 = w1_;
                        let _e630 = D_1[3u];
                        let _e631 = w2_;
                        dk = clamp(((_e626 * _e627) + (_e630 * _e631)), 0f, 1f);
                        let _e635 = (*c_11);
                        let _e636 = mode_1;
                        param_163 = _e636;
                        let _e637 = Bc;
                        param_164 = _e637;
                        param_165 = vec3<f32>(1f, 0.97f, 0.92f);
                        let _e638 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_163), (&param_164), (&param_165));
                        let _e639 = lt;
                        let _e640 = amt;
                        let _e644 = op;
                        (*c_11) = mix(_e635, _e638, vec3(clamp(((_e639 * (0.3f + (0.55f * _e640))) * _e644), 0f, 1f)));
                        let _e649 = dk;
                        let _e650 = amt;
                        let _e654 = op;
                        let _e657 = (*c_11);
                        (*c_11) = (_e657 * (1f - ((_e649 * (0.3f + (0.45f * _e650))) * _e654)));
                        continue;
                    }
                }
            }
            let _e659 = (*c_11);
            let _e660 = S_2;
            let _e662 = mode_1;
            param_166 = _e662;
            let _e663 = Bc;
            param_167 = _e663;
            param_168 = clamp(_e660, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
            let _e664 = lyBlend_u0028_i1_u003b_vf3_u003b_vf3_u003b((&param_166), (&param_167), (&param_168));
            let _e665 = a_2;
            let _e666 = op;
            (*c_11) = mix(_e659, _e664, vec3(clamp((_e665 * _e666), 0f, 1f)));
            continue;
        } else {
            break;
        }
        continuing {
            let _e671 = i_5;
            i_5 = (_e671 + 1i);
        }
    }
    let _e673 = (*c_11);
    return _e673;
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

    let _e311 = (*h_1);
    texel = (_e311 / 36f);
    let _e313 = texel;
    if !((_e313 > 0f)) {
        return 0f;
    }
    let _e317 = (*q_3)[0u];
    let _e318 = texel;
    tx = (_e317 / _e318);
    let _e321 = (*q_3)[1u];
    let _e322 = texel;
    ty_1 = (_e321 / _e322);
    let _e324 = (*row);
    if (_e324 == 0i) {
        let _e327 = (*tw4_)[0u];
        local_2 = _e327;
    } else {
        let _e328 = (*row);
        if (_e328 == 1i) {
            let _e331 = (*tw4_)[1u];
            local_3 = _e331;
        } else {
            let _e332 = (*row);
            if (_e332 == 2i) {
                let _e335 = (*tw4_)[2u];
                local_4 = _e335;
            } else {
                let _e337 = (*tw4_)[3u];
                local_4 = _e337;
            }
            let _e338 = local_4;
            local_3 = _e338;
        }
        let _e339 = local_3;
        local_2 = _e339;
    }
    let _e340 = local_2;
    tw = _e340;
    let _e341 = tx;
    let _e343 = tx;
    let _e344 = tw;
    let _e347 = ty_1;
    let _e350 = ty_1;
    if ((((_e341 < 0f) || (_e343 > _e344)) || (_e347 < -14f)) || (_e350 > 48f)) {
        return 0f;
    }
    let _e353 = texel;
    let _e354 = (*zoom);
    lod_3 = max(log2((1f / max((_e353 * _e354), 0.000001f))), 0f);
    let _e360 = tx;
    let _e362 = (*row);
    let _e366 = ty_1;
    tuv_1 = vec2<f32>((_e360 / 4096f), ((((f32(_e362) * 64f) + 50f) - _e366) / 256f));
    let _e370 = tuv_1;
    let _e371 = lod_3;
    let _e372 = textureSampleLevel(T_frTex, frTxtSmp, _e370, _e371);
    return _e372.x;
}

fn fr_hash12_u0028_vf2_u003b(p_4: ptr<function, vec2<f32>>) -> f32 {
    var p3_1: vec3<f32>;

    let _e300 = (*p_4)[0u];
    let _e302 = (*p_4)[1u];
    let _e304 = (*p_4)[0u];
    p3_1 = fract((vec3<f32>(_e300, _e302, _e304) * 0.1031f));
    let _e308 = p3_1;
    let _e309 = p3_1;
    let _e314 = p3_1;
    p3_1 = (_e314 + vec3(dot(_e308, (_e309.yzx + vec3(33.33f)))));
    let _e318 = p3_1[0u];
    let _e320 = p3_1[1u];
    let _e323 = p3_1[2u];
    return fract(((_e318 + _e320) * _e323));
}

fn frN_u0028_vf2_u003b(p_5: ptr<function, vec2<f32>>) -> f32 {
    var i_6: vec2<f32>;
    var f_1: vec2<f32>;
    var a_3: f32;
    var param_169: vec2<f32>;
    var param_170: vec2<f32>;
    var b_2: f32;
    var param_171: vec2<f32>;
    var param_172: vec2<f32>;

    let _e306 = (*p_5);
    i_6 = floor(_e306);
    let _e308 = (*p_5);
    f_1 = fract(_e308);
    let _e310 = f_1;
    let _e311 = f_1;
    let _e313 = f_1;
    f_1 = ((_e310 * _e311) * (vec2(3f) - (_e313 * 2f)));
    let _e318 = i_6;
    param_169 = _e318;
    let _e319 = fr_hash12_u0028_vf2_u003b((&param_169));
    let _e320 = i_6;
    param_170 = (_e320 + vec2<f32>(1f, 0f));
    let _e322 = fr_hash12_u0028_vf2_u003b((&param_170));
    let _e324 = f_1[0u];
    a_3 = mix(_e319, _e322, _e324);
    let _e326 = i_6;
    param_171 = (_e326 + vec2<f32>(0f, 1f));
    let _e328 = fr_hash12_u0028_vf2_u003b((&param_171));
    let _e329 = i_6;
    param_172 = (_e329 + vec2<f32>(1f, 1f));
    let _e331 = fr_hash12_u0028_vf2_u003b((&param_172));
    let _e333 = f_1[0u];
    b_2 = mix(_e328, _e331, _e333);
    let _e335 = a_3;
    let _e336 = b_2;
    let _e338 = f_1[1u];
    return mix(_e335, _e336, _e338);
}

fn frFbm_u0028_vf2_u003b(p_6: ptr<function, vec2<f32>>) -> f32 {
    var s_2: f32;
    var a_4: f32;
    var k_8: i32;
    var param_173: vec2<f32>;

    s_2 = 0f;
    a_4 = 0.5f;
    k_8 = 0i;
    loop {
        let _e302 = k_8;
        if (_e302 < 5i) {
            let _e304 = a_4;
            let _e305 = (*p_6);
            param_173 = _e305;
            let _e306 = frN_u0028_vf2_u003b((&param_173));
            let _e308 = s_2;
            s_2 = (_e308 + (_e304 * _e306));
            let _e310 = (*p_6);
            (*p_6) = ((_e310 * 2.03f) + vec2(17.3f));
            let _e314 = a_4;
            a_4 = (_e314 * 0.5f);
            continue;
        } else {
            break;
        }
        continuing {
            let _e316 = k_8;
            k_8 = (_e316 + 1i);
        }
    }
    let _e318 = s_2;
    return (_e318 / 0.96875f);
}

fn frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b(A_1: ptr<function, f32>, C: ptr<function, vec3<f32>>, a_5: ptr<function, f32>, c_12: ptr<function, vec3<f32>>) {
    var n_1: f32;

    let _e302 = (*A_1);
    let _e303 = (*a_5);
    let _e305 = (*A_1);
    let _e306 = (*a_5);
    n_1 = ((_e302 + _e303) - (_e305 * _e306));
    let _e309 = (*C);
    let _e310 = (*A_1);
    let _e312 = (*a_5);
    let _e315 = (*c_12);
    let _e316 = (*a_5);
    let _e319 = n_1;
    (*C) = ((((_e309 * _e310) * (1f - _e312)) + (_e315 * _e316)) / vec3(max(_e319, 0.0001f)));
    let _e323 = n_1;
    (*A_1) = _e323;
    return;
}

fn frHv_u0028_f1_u003b_f1_u003b(seed_2: ptr<function, f32>, k_9: ptr<function, f32>) -> f32 {
    var param_174: vec2<f32>;

    let _e300 = (*seed_2);
    let _e302 = (*k_9);
    let _e305 = (*k_9);
    param_174 = vec2<f32>(((_e300 * 0.731f) + (_e302 * 7.13f)), (_e305 + 1.7f));
    let _e308 = fr_hash12_u0028_vf2_u003b((&param_174));
    return _e308;
}

fn fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b(e0_: ptr<function, f32>, e1_1: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
    var t_1: f32;

    let _e301 = (*x_2);
    let _e302 = (*e0_);
    let _e304 = (*e1_1);
    let _e305 = (*e0_);
    t_1 = clamp(((_e301 - _e302) / (_e304 - _e305)), 0f, 1f);
    let _e309 = t_1;
    let _e310 = t_1;
    let _e312 = t_1;
    return ((_e309 * _e310) * (3f - (2f * _e312)));
}

fn frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b(p_7: ptr<function, vec2<f32>>, hp: ptr<function, vec2<f32>>, r_3: ptr<function, f32>) -> f32 {
    var q_4: vec2<f32>;

    let _e301 = (*p_7);
    let _e303 = (*hp);
    let _e305 = (*r_3);
    q_4 = ((abs(_e301) - _e303) + vec2(_e305));
    let _e308 = q_4;
    let _e312 = q_4[0u];
    let _e314 = q_4[1u];
    let _e318 = (*r_3);
    return ((length(max(_e308, vec2<f32>(0f, 0f))) + min(max(_e312, _e314), 0f)) - _e318);
}

fn fr_hue2rgb_u0028_f1_u003b(h_2: ptr<function, f32>) -> vec3<f32> {
    var p_8: vec3<f32>;

    let _e299 = (*h_2);
    p_8 = (abs(((fract((vec3(_e299) + vec3<f32>(0f, 0.6666667f, 0.33333334f))) * 6f) - vec3(3f))) - vec3(1f));
    let _e309 = p_8;
    return clamp(_e309, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO: ptr<function, vec2<f32>>, cen: ptr<function, vec2<f32>>, hp_1: ptr<function, vec2<f32>>, T_2: ptr<function, f32>, st_1: ptr<function, i32>, outSize_2: ptr<function, vec2<f32>>, cv: ptr<function, vec2<f32>>, zoom_1: ptr<function, f32>, txtW: ptr<function, vec4<f32>>, txtC: ptr<function, vec3<f32>>) -> vec4<f32> {
    var aa: f32;
    var p_9: vec2<f32>;
    var seed_3: f32;
    var lum: f32;
    var chroma: f32;
    var col_1: vec3<f32>;
    var param_175: f32;
    var mh: f32;
    var rr: f32;
    var rough: f32;
    var sd: f32;
    var param_176: vec2<f32>;
    var param_177: vec2<f32>;
    var param_178: f32;
    var cov_1: f32;
    var param_179: f32;
    var param_180: f32;
    var param_181: f32;
    var fc: vec3<f32>;
    var innerA: f32;
    var innerC: vec3<f32>;
    var sdS: f32;
    var param_182: vec2<f32>;
    var param_183: vec2<f32>;
    var param_184: f32;
    var shadow: f32;
    var tt_3: f32;
    var tt_4: f32;
    var qq: vec2<f32>;
    var nrm: vec2<f32>;
    var local_5: vec2<f32>;
    var shade: f32;
    var bw: f32;
    var ring: f32;
    var param_185: f32;
    var param_186: f32;
    var param_187: f32;
    var lit: vec3<f32>;
    var r4_: f32;
    var param_188: vec2<f32>;
    var param_189: vec2<f32>;
    var param_190: f32;
    var param_191: f32;
    var param_192: f32;
    var param_193: f32;
    var param_194: vec2<f32>;
    var param_195: vec2<f32>;
    var param_196: f32;
    var param_197: vec2<f32>;
    var param_198: vec2<f32>;
    var param_199: f32;
    var param_200: f32;
    var param_201: f32;
    var param_202: f32;
    var sdW: f32;
    var param_203: vec2<f32>;
    var param_204: vec2<f32>;
    var param_205: f32;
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
    var param_206: f32;
    var param_207: f32;
    var param_208: f32;
    var hh: f32;
    var param_209: f32;
    var param_210: f32;
    var tc: vec3<f32>;
    var param_211: f32;
    var param_212: vec2<f32>;
    var param_213: f32;
    var param_214: f32;
    var param_215: f32;
    var param_216: f32;
    var param_217: vec3<f32>;
    var param_218: f32;
    var param_219: vec3<f32>;
    var v0_: f32;
    var param_220: f32;
    var param_221: f32;
    var v1_: f32;
    var param_222: f32;
    var param_223: f32;
    var v2_: f32;
    var param_224: f32;
    var param_225: f32;
    var v3_: f32;
    var param_226: f32;
    var param_227: f32;
    var v4_: f32;
    var param_228: f32;
    var param_229: f32;
    var bk: f32;
    var rP: f32;
    var nP: f32;
    var param_230: vec2<f32>;
    var param_231: vec2<f32>;
    var sdP: f32;
    var param_232: vec2<f32>;
    var param_233: vec2<f32>;
    var param_234: f32;
    var param_235: f32;
    var param_236: f32;
    var param_237: f32;
    var wv: f32;
    var param_238: vec2<f32>;
    var rO: f32;
    var sdB: f32;
    var param_239: vec2<f32>;
    var param_240: vec2<f32>;
    var param_241: f32;
    var param_242: vec2<f32>;
    var blk: f32;
    var param_243: f32;
    var param_244: f32;
    var param_245: f32;
    var cell: f32;
    var cp: vec2<f32>;
    var sp_2: f32;
    var param_246: vec2<f32>;
    var nearB: f32;
    var dotR: f32;
    var param_247: f32;
    var param_248: f32;
    var param_249: f32;
    var cf: vec2<f32>;
    var spl: f32;
    var param_250: vec2<f32>;
    var param_251: f32;
    var param_252: f32;
    var param_253: f32;
    var paper: vec3<f32>;
    var v0_1: f32;
    var param_254: f32;
    var param_255: f32;
    var v1_1: f32;
    var param_256: f32;
    var param_257: f32;
    var v2_1: f32;
    var param_258: f32;
    var param_259: f32;
    var v3_1: f32;
    var param_260: f32;
    var param_261: f32;
    var v4_1: f32;
    var param_262: f32;
    var param_263: f32;
    var tm: i32;
    var local_6: i32;
    var local_7: i32;
    var bk_1: f32;
    var bkB: f32;
    var local_8: f32;
    var rP_1: f32;
    var sdPh: f32;
    var param_264: vec2<f32>;
    var param_265: vec2<f32>;
    var param_266: f32;
    var nP_1: f32;
    var param_267: vec2<f32>;
    var param_268: vec2<f32>;
    var sdP_1: f32;
    var param_269: f32;
    var param_270: f32;
    var param_271: f32;
    var hpB: vec2<f32>;
    var cB: vec2<f32>;
    var sdB_1: f32;
    var param_272: vec2<f32>;
    var param_273: vec2<f32>;
    var param_274: f32;
    var param_275: vec2<f32>;
    var param_276: vec2<f32>;
    var blk_1: f32;
    var param_277: f32;
    var param_278: f32;
    var param_279: f32;
    var nib: f32;
    var param_280: vec2<f32>;
    var param_281: f32;
    var param_282: f32;
    var param_283: f32;
    var param_284: f32;
    var param_285: f32;
    var param_286: f32;
    var mir: bool;
    var param_287: f32;
    var param_288: f32;
    var run: f32;
    var local_9: f32;
    var txt: f32;
    var h_3: f32;
    var t0_: f32;
    var param_289: i32;
    var param_290: vec2<f32>;
    var param_291: f32;
    var param_292: vec4<f32>;
    var param_293: f32;
    var t2_1: f32;
    var param_294: i32;
    var param_295: vec2<f32>;
    var param_296: f32;
    var param_297: vec4<f32>;
    var param_298: f32;
    var param_299: i32;
    var param_300: vec2<f32>;
    var param_301: f32;
    var param_302: vec4<f32>;
    var param_303: f32;
    var param_304: i32;
    var param_305: vec2<f32>;
    var param_306: f32;
    var param_307: vec4<f32>;
    var param_308: f32;
    var r0_: f32;
    var param_309: f32;
    var param_310: f32;
    var r1_: f32;
    var param_311: f32;
    var param_312: f32;
    var r2_: f32;
    var param_313: f32;
    var param_314: f32;
    var r3_: f32;
    var param_315: f32;
    var param_316: f32;
    var r4_1: f32;
    var param_317: f32;
    var param_318: f32;
    var r5_: f32;
    var param_319: f32;
    var param_320: f32;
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
    var param_321: vec2<f32>;
    var param_322: vec2<f32>;
    var param_323: f32;
    var param_324: vec2<f32>;
    var param_325: f32;
    var param_326: f32;
    var param_327: f32;
    var sdB_2: f32;
    var param_328: vec2<f32>;
    var param_329: vec2<f32>;
    var param_330: f32;
    var param_331: vec2<f32>;
    var blk_2: f32;
    var param_332: f32;
    var param_333: f32;
    var param_334: f32;
    var per_1: f32;
    var gOutT: f32;
    var gInT: f32;
    var i_8: i32;
    var on: bool;
    var fi_2: f32;
    var xo: f32;
    var local_15: f32;
    var ph: f32;
    var param_335: vec2<f32>;
    var pat: f32;
    var param_336: f32;
    var param_337: f32;
    var param_338: f32;
    var param_339: f32;
    var param_340: f32;
    var param_341: f32;
    var nn: f32;
    var param_342: vec2<f32>;
    var g: f32;
    var param_343: f32;
    var param_344: f32;
    var param_345: f32;
    var param_346: f32;
    var param_347: f32;
    var param_348: f32;
    var a1_: f32;
    var A_2: f32;
    var C_1: vec3<f32>;
    var param_349: f32;
    var param_350: vec3<f32>;
    var param_351: f32;
    var param_352: vec3<f32>;
    var param_353: f32;
    var param_354: vec3<f32>;
    var param_355: f32;
    var param_356: vec3<f32>;
    var cx: f32;
    var cy: f32;
    var cc: vec2<f32>;
    var dl: f32;
    var lk: f32;
    var param_357: f32;
    var param_358: vec3<f32>;
    var param_359: f32;
    var param_360: vec3<f32>;
    var pt: bool;
    var pq: vec2<f32>;
    var local_16: vec2<f32>;
    var hq: vec2<f32>;
    var local_17: vec2<f32>;
    var Cq: vec2<f32>;
    var local_18: vec2<f32>;
    var s0_1: f32;
    var param_361: f32;
    var param_362: f32;
    var s1_: f32;
    var param_363: f32;
    var param_364: f32;
    var s2_: f32;
    var param_365: f32;
    var param_366: f32;
    var s3_: f32;
    var param_367: f32;
    var param_368: f32;
    var s4_: f32;
    var param_369: f32;
    var param_370: f32;
    var rP_3: f32;
    var param_371: vec2<f32>;
    var param_372: vec2<f32>;
    var param_373: f32;
    var param_374: f32;
    var param_375: f32;
    var param_376: f32;
    var band_1: f32;
    var pitch: f32;
    var k_10: f32;
    var lx: f32;
    var ly: f32;
    var holeHp: vec2<f32>;
    var hole: f32;
    var param_377: vec2<f32>;
    var param_378: vec2<f32>;
    var param_379: f32;
    var inBandZ: f32;
    var param_380: f32;
    var param_381: f32;
    var param_382: f32;
    var mir_1: bool;
    var sw: bool;
    var param_383: f32;
    var param_384: f32;
    var h_4: f32;
    var yl: f32;
    var run_1: f32;
    var local_19: f32;
    var top: f32;
    var param_385: i32;
    var param_386: vec2<f32>;
    var param_387: f32;
    var param_388: vec4<f32>;
    var param_389: f32;
    var bot: f32;
    var param_390: i32;
    var param_391: vec2<f32>;
    var param_392: f32;
    var param_393: vec4<f32>;
    var param_394: f32;
    var txt_1: f32;
    var aOut: f32;
    var aIn: f32;
    var a_7: f32;
    var rgb: vec3<f32>;
    var local_20: vec3<f32>;
    var phi_2283_: bool;
    var phi_2292_: bool;

    let _e692 = (*zoom_1);
    aa = (0.8f / _e692);
    let _e694 = (*dO);
    let _e695 = (*cen);
    p_9 = (_e694 - _e695);
    let _e699 = unnamed.B_P[89i];
    seed_3 = (_e699 * 13.17f);
    let _e703 = unnamed.B_P[85i];
    lum = _e703;
    let _e704 = lum;
    let _e711 = unnamed.B_P[84i];
    chroma = ((1f - abs(((2f * _e704) - 1f))) * _e711);
    let _e713 = lum;
    let _e715 = chroma;
    let _e718 = unnamed.B_P[83i];
    param_175 = (_e718 / 360f);
    let _e720 = fr_hue2rgb_u0028_f1_u003b((&param_175));
    col_1 = clamp((vec3(_e713) + ((_e720 - vec3(0.5f)) * _e715)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e727 = (*hp_1)[0u];
    let _e729 = (*hp_1)[1u];
    mh = min(_e727, _e729);
    let _e733 = unnamed.B_P[86i];
    let _e735 = mh;
    rr = ((_e733 * 0.35f) * _e735);
    let _e739 = unnamed.B_P[88i];
    rough = _e739;
    let _e740 = p_9;
    param_176 = _e740;
    let _e741 = (*hp_1);
    param_177 = _e741;
    let _e742 = rr;
    param_178 = _e742;
    let _e743 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_176), (&param_177), (&param_178));
    sd = _e743;
    let _e744 = aa;
    param_179 = -(_e744);
    let _e746 = aa;
    param_180 = _e746;
    let _e747 = sd;
    param_181 = _e747;
    let _e748 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_179), (&param_180), (&param_181));
    cov_1 = (1f - _e748);
    let _e750 = col_1;
    fc = _e750;
    innerA = 0f;
    innerC = vec3<f32>(0f, 0f, 0f);
    let _e751 = p_9;
    let _e752 = (*T_2);
    param_182 = (_e751 + vec2<f32>(0f, (_e752 * 0.1f)));
    let _e756 = (*hp_1);
    param_183 = _e756;
    let _e757 = rr;
    param_184 = _e757;
    let _e758 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_182), (&param_183), (&param_184));
    sdS = _e758;
    let _e761 = unnamed.B_P[87i];
    let _e763 = sdS;
    let _e766 = (*T_2);
    shadow = ((_e761 * 0.6f) * exp((-(max(_e763, 0f)) / max((_e766 * 0.28f), 1f))));
    let _e772 = (*st_1);
    if (_e772 == 1i) {
        let _e774 = shadow;
        let _e776 = fc;
        fc = (_e776 * (1f - _e774));
    } else {
        let _e778 = (*st_1);
        if (_e778 == 2i) {
            let _e780 = (*T_2);
            tt_3 = (_e780 * 0.85f);
            let _e782 = sd;
            let _e785 = tt_3;
            let _e792 = fc;
            fc = (_e792 * (1f - (0.22f * exp((-(max(_e782, 0f)) / max((_e785 * 0.018f), 1f))))));
            let _e794 = shadow;
            let _e796 = fc;
            fc = (_e796 * (1f - _e794));
        } else {
            let _e798 = (*st_1);
            if (_e798 == 3i) {
                let _e800 = (*T_2);
                tt_4 = (_e800 * 1.7f);
                let _e802 = p_9;
                let _e804 = (*hp_1);
                qq = (abs(_e802) - _e804);
                let _e807 = qq[0u];
                let _e809 = qq[1u];
                if (_e807 > _e809) {
                    let _e812 = p_9[0u];
                    local_5 = vec2<f32>(sign(_e812), 0f);
                } else {
                    let _e816 = p_9[1u];
                    local_5 = vec2<f32>(0f, sign(_e816));
                }
                let _e819 = local_5;
                nrm = _e819;
                let _e820 = nrm;
                shade = dot(_e820, vec2<f32>(-0.7071f, 0.7071f));
                let _e822 = tt_4;
                bw = (_e822 * 0.085f);
                let _e824 = bw;
                let _e825 = aa;
                let _e827 = bw;
                let _e828 = aa;
                param_185 = (_e824 - _e825);
                param_186 = (_e827 + _e828);
                let _e830 = sd;
                param_187 = _e830;
                let _e831 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_185), (&param_186), (&param_187));
                let _e833 = sd;
                ring = ((1f - _e831) * step(0f, _e833));
                let _e836 = fc;
                let _e837 = shade;
                let _e841 = shade;
                lit = clamp(((_e836 * (1f + (0.16f * _e837))) + vec3((0.04f * _e841))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
                let _e846 = fc;
                let _e847 = lit;
                let _e848 = ring;
                fc = mix(_e846, _e847, vec3(_e848));
                let _e851 = sd;
                let _e854 = tt_4;
                let _e861 = fc;
                fc = (_e861 * (1f - (0.28f * exp((-(max(_e851, 0f)) / max((_e854 * 0.01f), 0.9f))))));
                let _e863 = shadow;
                let _e866 = fc;
                fc = (_e866 * (1f - (_e863 * 0.8f)));
            } else {
                let _e868 = (*st_1);
                if (_e868 == 4i) {
                    let _e870 = mh;
                    let _e874 = unnamed.B_P[86i];
                    let _e876 = mh;
                    r4_ = ((0.018f * _e870) + ((_e874 * 0.3f) * _e876));
                    let _e879 = p_9;
                    param_188 = _e879;
                    let _e880 = (*hp_1);
                    param_189 = _e880;
                    let _e881 = r4_;
                    param_190 = _e881;
                    let _e882 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_188), (&param_189), (&param_190));
                    sd = _e882;
                    let _e883 = aa;
                    param_191 = -(_e883);
                    let _e885 = aa;
                    param_192 = _e885;
                    let _e886 = sd;
                    param_193 = _e886;
                    let _e887 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_191), (&param_192), (&param_193));
                    cov_1 = (1f - _e887);
                    let _e889 = p_9;
                    let _e890 = (*T_2);
                    param_194 = (_e889 + vec2<f32>(0f, (_e890 * 0.1f)));
                    let _e894 = (*hp_1);
                    param_195 = _e894;
                    let _e895 = r4_;
                    param_196 = _e895;
                    let _e896 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_194), (&param_195), (&param_196));
                    sdS = _e896;
                    let _e897 = sd;
                    let _e900 = (*T_2);
                    let _e907 = fc;
                    fc = (_e907 * (1f - (0.2f * exp((-(max(_e897, 0f)) / max((_e900 * 0.02f), 1f))))));
                    let _e911 = unnamed.B_P[87i];
                    let _e913 = sdS;
                    let _e916 = (*T_2);
                    let _e923 = fc;
                    fc = (_e923 * (1f - ((_e911 * 0.6f) * exp((-(max(_e913, 0f)) / max((_e916 * 0.28f), 1f))))));
                } else {
                    let _e925 = (*st_1);
                    if (_e925 == 5i) {
                        let _e927 = rr;
                        let _e929 = p_9;
                        param_197 = _e929;
                        let _e930 = (*hp_1);
                        param_198 = _e930;
                        param_199 = (_e927 * 0.5f);
                        let _e931 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_197), (&param_198), (&param_199));
                        sd = _e931;
                        let _e932 = aa;
                        param_200 = -(_e932);
                        let _e934 = aa;
                        param_201 = _e934;
                        let _e935 = sd;
                        param_202 = _e935;
                        let _e936 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_200), (&param_201), (&param_202));
                        cov_1 = (1f - _e936);
                        let _e938 = p_9;
                        let _e939 = (*T_2);
                        let _e941 = (*T_2);
                        param_203 = (_e938 + vec2<f32>((_e939 * 0.04f), (_e941 * 0.1f)));
                        let _e945 = (*hp_1);
                        param_204 = _e945;
                        param_205 = 0f;
                        let _e946 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_203), (&param_204), (&param_205));
                        sdW = _e946;
                        let _e949 = unnamed.B_P[87i];
                        let _e952 = sdW;
                        let _e955 = (*T_2);
                        sh2_ = ((max(_e949, 0.35f) * 0.6f) * exp((-(max(_e952, 0f)) / max((_e955 * 0.3f), 1f))));
                        let _e961 = col_1;
                        let _e962 = sh2_;
                        fc = (_e961 * (1f - _e962));
                        tA = 0f;
                        tC = vec3<f32>(0f, 0f, 0f);
                        i_7 = 0i;
                        loop {
                            let _e965 = i_7;
                            if (_e965 < 2i) {
                                let _e967 = i_7;
                                sx = select(1f, -1f, (_e967 == 0i));
                                let _e970 = i_7;
                                a_6 = select(-0.7854f, 0.7854f, (_e970 == 0i));
                                let _e973 = p_9;
                                let _e974 = (*hp_1);
                                let _e975 = sx;
                                let _e979 = sx;
                                let _e981 = (*T_2);
                                let _e984 = (*T_2);
                                v_3 = ((_e973 - (_e974 * vec2<f32>(_e975, 1f))) - vec2<f32>(((-(_e979) * _e981) * 0.1f), (-(_e984) * 0.1f)));
                                let _e989 = a_6;
                                let _e992 = v_3[0u];
                                let _e994 = a_6;
                                let _e997 = v_3[1u];
                                let _e1000 = a_6;
                                let _e1004 = v_3[0u];
                                let _e1006 = a_6;
                                let _e1009 = v_3[1u];
                                q_5 = vec2<f32>(((cos(_e989) * _e992) + (sin(_e994) * _e997)), ((-(sin(_e1000)) * _e1004) + (cos(_e1006) * _e1009)));
                                let _e1013 = (*T_2);
                                tw_1 = (_e1013 * 1.9f);
                                let _e1015 = (*T_2);
                                th = (_e1015 * 0.68f);
                                let _e1018 = q_5[1u];
                                let _e1019 = th;
                                zig = (abs((fract((_e1018 / (_e1019 * 0.16f))) - 0.5f)) * 2f);
                                let _e1026 = tw_1;
                                let _e1028 = zig;
                                let _e1029 = th;
                                ex = ((_e1026 * 0.5f) - ((_e1028 * _e1029) * 0.1f));
                                let _e1033 = aa;
                                let _e1036 = q_5[0u];
                                let _e1038 = ex;
                                let _e1041 = q_5[1u];
                                let _e1043 = th;
                                param_206 = -(_e1033);
                                let _e1047 = aa;
                                param_207 = _e1047;
                                param_208 = max((abs(_e1036) - _e1038), (abs(_e1041) - (_e1043 * 0.5f)));
                                let _e1048 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_206), (&param_207), (&param_208));
                                inT = (1f - _e1048);
                                let _e1050 = seed_3;
                                param_209 = _e1050;
                                param_210 = 1f;
                                let _e1051 = frHv_u0028_f1_u003b_f1_u003b((&param_209), (&param_210));
                                let _e1052 = i_7;
                                hh = fract((_e1051 + (f32(_e1052) * 0.37f)));
                                let _e1057 = hh;
                                param_211 = _e1057;
                                let _e1058 = fr_hue2rgb_u0028_f1_u003b((&param_211));
                                tc = mix(_e1058, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f));
                                let _e1061 = q_5[0u];
                                let _e1062 = (*T_2);
                                let _e1066 = q_5[1u];
                                let _e1067 = (*T_2);
                                let _e1071 = seed_3;
                                param_212 = (vec2<f32>((_e1061 / (_e1062 * 0.03f)), (_e1066 / (_e1067 * 0.6f))) + vec2(_e1071));
                                let _e1074 = frN_u0028_vf2_u003b((&param_212));
                                let _e1077 = tc;
                                tc = (_e1077 * (0.94f + (0.06f * _e1074)));
                                let _e1079 = th;
                                let _e1082 = q_5[1u];
                                param_213 = 0f;
                                param_214 = (_e1079 * 0.5f);
                                param_215 = abs(_e1082);
                                let _e1084 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_213), (&param_214), (&param_215));
                                let _e1087 = tc;
                                tc = (_e1087 + vec3((0.05f * (1f - _e1084))));
                                let _e1090 = inT;
                                let _e1092 = tA;
                                param_216 = _e1092;
                                let _e1093 = tC;
                                param_217 = _e1093;
                                param_218 = (_e1090 * 0.8f);
                                let _e1094 = tc;
                                param_219 = _e1094;
                                frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_216), (&param_217), (&param_218), (&param_219));
                                let _e1095 = param_216;
                                tA = _e1095;
                                let _e1096 = param_217;
                                tC = _e1096;
                                continue;
                            } else {
                                break;
                            }
                            continuing {
                                let _e1097 = i_7;
                                i_7 = (_e1097 + 1i);
                            }
                        }
                        let _e1099 = fc;
                        let _e1100 = tC;
                        let _e1101 = tA;
                        fc = mix(_e1099, _e1100, vec3(_e1101));
                        let _e1104 = tA;
                        innerA = _e1104;
                        let _e1105 = tC;
                        innerC = _e1105;
                    } else {
                        let _e1106 = (*st_1);
                        if (_e1106 == 6i) {
                            let _e1108 = seed_3;
                            param_220 = _e1108;
                            param_221 = 1f;
                            let _e1109 = frHv_u0028_f1_u003b_f1_u003b((&param_220), (&param_221));
                            v0_ = _e1109;
                            let _e1110 = seed_3;
                            param_222 = _e1110;
                            param_223 = 2f;
                            let _e1111 = frHv_u0028_f1_u003b_f1_u003b((&param_222), (&param_223));
                            v1_ = _e1111;
                            let _e1112 = seed_3;
                            param_224 = _e1112;
                            param_225 = 3f;
                            let _e1113 = frHv_u0028_f1_u003b_f1_u003b((&param_224), (&param_225));
                            v2_ = _e1113;
                            let _e1114 = seed_3;
                            param_226 = _e1114;
                            param_227 = 4f;
                            let _e1115 = frHv_u0028_f1_u003b_f1_u003b((&param_226), (&param_227));
                            v3_ = _e1115;
                            let _e1116 = seed_3;
                            param_228 = _e1116;
                            param_229 = 5f;
                            let _e1117 = frHv_u0028_f1_u003b_f1_u003b((&param_228), (&param_229));
                            v4_ = _e1117;
                            let _e1118 = (*T_2);
                            let _e1119 = v0_;
                            let _e1124 = unnamed.B_P[81i];
                            bk = ((_e1118 * mix(0.45f, 0.95f, _e1119)) * ((0.7f + ((0.6f * _e1124) * 0f)) + 0f));
                            let _e1130 = v3_;
                            let _e1133 = mh;
                            let _e1137 = unnamed.B_P[86i];
                            let _e1139 = mh;
                            rP = (((0.004f + (0.03f * _e1130)) * _e1133) + ((_e1137 * 0.3f) * _e1139));
                            let _e1142 = p_9;
                            let _e1143 = (*T_2);
                            let _e1147 = seed_3;
                            param_230 = ((_e1142 / vec2((_e1143 * 0.7f))) + vec2(_e1147));
                            let _e1150 = frFbm_u0028_vf2_u003b((&param_230));
                            let _e1152 = p_9;
                            let _e1153 = (*T_2);
                            let _e1157 = seed_3;
                            param_231 = ((_e1152 / vec2((_e1153 * 0.1f))) + vec2(_e1157));
                            let _e1160 = frN_u0028_vf2_u003b((&param_231));
                            nP = ((_e1150 * 0.65f) + (_e1160 * 0.35f));
                            let _e1163 = p_9;
                            param_232 = _e1163;
                            let _e1164 = (*hp_1);
                            param_233 = _e1164;
                            let _e1165 = rP;
                            param_234 = _e1165;
                            let _e1166 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_232), (&param_233), (&param_234));
                            let _e1167 = nP;
                            let _e1168 = (*T_2);
                            let _e1171 = rough;
                            sdP = (_e1166 + (((_e1167 * _e1168) * 0.05f) * (0.4f + (_e1171 * 1.5f))));
                            let _e1176 = aa;
                            param_235 = -(_e1176);
                            let _e1178 = aa;
                            param_236 = _e1178;
                            let _e1179 = sdP;
                            param_237 = _e1179;
                            let _e1180 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_235), (&param_236), (&param_237));
                            cov_1 = (1f - _e1180);
                            let _e1182 = p_9;
                            let _e1183 = (*T_2);
                            let _e1184 = v1_;
                            let _e1189 = seed_3;
                            param_238 = (((_e1182 / vec2((_e1183 * mix(1.2f, 3f, _e1184)))) + vec2((_e1189 * 1.1f))) + vec2(3f));
                            let _e1195 = frFbm_u0028_vf2_u003b((&param_238));
                            let _e1197 = bk;
                            let _e1199 = v2_;
                            let _e1202 = rough;
                            wv = ((((_e1195 - 0.5f) * _e1197) * mix(0.5f, 1.3f, _e1199)) * (0.5f + _e1202));
                            let _e1205 = bk;
                            let _e1206 = v4_;
                            let _e1209 = rP;
                            rO = ((_e1205 * mix(0.8f, 2.4f, _e1206)) + _e1209);
                            let _e1211 = (*hp_1);
                            let _e1212 = bk;
                            let _e1215 = p_9;
                            param_239 = _e1215;
                            param_240 = (_e1211 + vec2(_e1212));
                            let _e1216 = rO;
                            param_241 = _e1216;
                            let _e1217 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_239), (&param_240), (&param_241));
                            let _e1218 = wv;
                            let _e1220 = p_9;
                            let _e1221 = (*T_2);
                            let _e1225 = seed_3;
                            param_242 = (((_e1220 / vec2((_e1221 * 0.06f))) + vec2(_e1225)) + vec2(9f));
                            let _e1230 = frN_u0028_vf2_u003b((&param_242));
                            let _e1232 = (*T_2);
                            let _e1235 = rough;
                            sdB = ((_e1217 - _e1218) + ((((_e1230 - 0.5f) * _e1232) * 0.05f) * (0.3f + _e1235)));
                            let _e1239 = aa;
                            param_243 = -(_e1239);
                            let _e1241 = aa;
                            param_244 = _e1241;
                            let _e1242 = sdB;
                            param_245 = _e1242;
                            let _e1243 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_243), (&param_244), (&param_245));
                            blk = (1f - _e1243);
                            let _e1245 = (*T_2);
                            cell = max((_e1245 * 0.07f), 1.5f);
                            let _e1248 = (*dO);
                            let _e1249 = cell;
                            cp = floor((_e1248 / vec2(_e1249)));
                            let _e1253 = cp;
                            let _e1254 = seed_3;
                            param_246 = (_e1253 + vec2((_e1254 * 0.37f)));
                            let _e1258 = fr_hash12_u0028_vf2_u003b((&param_246));
                            sp_2 = _e1258;
                            let _e1259 = sdB;
                            let _e1262 = (*T_2);
                            nearB = exp((-(max(_e1259, 0f)) / (_e1262 * 0.22f)));
                            let _e1266 = rough;
                            param_247 = (0.82f - (0.2f * _e1266));
                            param_248 = 0.97f;
                            let _e1269 = sp_2;
                            param_249 = _e1269;
                            let _e1270 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_247), (&param_248), (&param_249));
                            let _e1271 = nearB;
                            let _e1273 = sdB;
                            dotR = ((_e1270 * _e1271) * step(0f, _e1273));
                            let _e1276 = (*dO);
                            let _e1277 = cell;
                            cf = (fract((_e1276 / vec2(_e1277))) - vec2(0.5f));
                            let _e1283 = dotR;
                            let _e1284 = cf;
                            let _e1286 = cp;
                            param_250 = (_e1286 + vec2(7f));
                            let _e1289 = fr_hash12_u0028_vf2_u003b((&param_250));
                            param_251 = 0.25f;
                            param_252 = 0.5f;
                            param_253 = (length(_e1284) / (0.5f + (0.4f * _e1289)));
                            let _e1293 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_251), (&param_252), (&param_253));
                            spl = (_e1283 * (1f - _e1293));
                            let _e1296 = blk;
                            let _e1297 = spl;
                            blk = max(_e1296, _e1297);
                            let _e1299 = col_1;
                            paper = _e1299;
                            let _e1300 = paper;
                            let _e1301 = shadow;
                            let _e1305 = blk;
                            fc = mix((_e1300 * (1f - (_e1301 * 0.6f))), vec3<f32>(0.03f, 0.028f, 0.026f), vec3(_e1305));
                            let _e1308 = sdP;
                            let _e1312 = (*T_2);
                            innerA = (0f + (0.45f * exp((-(max(-(_e1308), 0f)) / max((_e1312 * 0.05f), 1f)))));
                            innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                        } else {
                            let _e1319 = (*st_1);
                            if (_e1319 == 7i) {
                                let _e1321 = seed_3;
                                param_254 = _e1321;
                                param_255 = 1f;
                                let _e1322 = frHv_u0028_f1_u003b_f1_u003b((&param_254), (&param_255));
                                v0_1 = _e1322;
                                let _e1323 = seed_3;
                                param_256 = _e1323;
                                param_257 = 2f;
                                let _e1324 = frHv_u0028_f1_u003b_f1_u003b((&param_256), (&param_257));
                                v1_1 = _e1324;
                                let _e1325 = seed_3;
                                param_258 = _e1325;
                                param_259 = 3f;
                                let _e1326 = frHv_u0028_f1_u003b_f1_u003b((&param_258), (&param_259));
                                v2_1 = _e1326;
                                let _e1327 = seed_3;
                                param_260 = _e1327;
                                param_261 = 4f;
                                let _e1328 = frHv_u0028_f1_u003b_f1_u003b((&param_260), (&param_261));
                                v3_1 = _e1328;
                                let _e1329 = seed_3;
                                param_262 = _e1329;
                                param_263 = 5f;
                                let _e1330 = frHv_u0028_f1_u003b_f1_u003b((&param_262), (&param_263));
                                v4_1 = _e1330;
                                let _e1331 = v2_1;
                                if (_e1331 < 0.22f) {
                                    local_6 = 0i;
                                } else {
                                    let _e1333 = v2_1;
                                    if (_e1333 < 0.5f) {
                                        local_7 = 1i;
                                    } else {
                                        let _e1335 = v2_1;
                                        local_7 = select(3i, 2i, (_e1335 < 0.78f));
                                    }
                                    let _e1338 = local_7;
                                    local_6 = _e1338;
                                }
                                let _e1339 = local_6;
                                tm = _e1339;
                                let _e1340 = (*T_2);
                                let _e1341 = v0_1;
                                bk_1 = (_e1340 * mix(0.45f, 0.85f, _e1341));
                                let _e1344 = bk_1;
                                let _e1345 = tm;
                                if (_e1345 == 0i) {
                                    let _e1347 = (*T_2);
                                    let _e1349 = v1_1;
                                    local_8 = ((_e1347 * 0.15f) * _e1349);
                                } else {
                                    let _e1351 = (*T_2);
                                    let _e1352 = v1_1;
                                    local_8 = (_e1351 * mix(0.62f, 0.95f, _e1352));
                                }
                                let _e1355 = local_8;
                                bkB = (_e1344 + _e1355);
                                let _e1357 = v3_1;
                                let _e1360 = mh;
                                let _e1364 = unnamed.B_P[86i];
                                let _e1366 = mh;
                                rP_1 = (((0.006f + (0.02f * _e1357)) * _e1360) + ((_e1364 * 0.3f) * _e1366));
                                let _e1369 = p_9;
                                param_264 = _e1369;
                                let _e1370 = (*hp_1);
                                param_265 = _e1370;
                                let _e1371 = rP_1;
                                param_266 = _e1371;
                                let _e1372 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_264), (&param_265), (&param_266));
                                sdPh = _e1372;
                                let _e1373 = p_9;
                                let _e1374 = (*T_2);
                                let _e1378 = seed_3;
                                param_267 = ((_e1373 / vec2((_e1374 * 0.5f))) + vec2(_e1378));
                                let _e1381 = frFbm_u0028_vf2_u003b((&param_267));
                                let _e1383 = p_9;
                                let _e1384 = (*T_2);
                                let _e1388 = seed_3;
                                param_268 = ((_e1383 / vec2((_e1384 * 0.08f))) + vec2(_e1388));
                                let _e1391 = frN_u0028_vf2_u003b((&param_268));
                                nP_1 = ((_e1381 * 0.7f) + (_e1391 * 0.3f));
                                let _e1394 = sdPh;
                                let _e1395 = nP_1;
                                let _e1396 = (*T_2);
                                let _e1399 = rough;
                                sdP_1 = (_e1394 + (((_e1395 * _e1396) * 0.07f) * (0.3f + (_e1399 * 1.4f))));
                                let _e1404 = aa;
                                param_269 = -(_e1404);
                                let _e1406 = aa;
                                param_270 = _e1406;
                                let _e1407 = sdP_1;
                                param_271 = _e1407;
                                let _e1408 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_269), (&param_270), (&param_271));
                                cov_1 = (1f - _e1408);
                                let _e1410 = (*hp_1);
                                let _e1411 = bk_1;
                                let _e1412 = bk_1;
                                let _e1413 = bkB;
                                hpB = (_e1410 + vec2<f32>(_e1411, ((_e1412 + _e1413) * 0.5f)));
                                let _e1418 = bk_1;
                                let _e1419 = bkB;
                                cB = vec2<f32>(0f, ((_e1418 - _e1419) * 0.5f));
                                let _e1423 = p_9;
                                let _e1424 = cB;
                                let _e1426 = bk_1;
                                let _e1427 = v3_1;
                                param_272 = (_e1423 - _e1424);
                                let _e1430 = hpB;
                                param_273 = _e1430;
                                param_274 = (_e1426 * mix(0.5f, 1.8f, _e1427));
                                let _e1431 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_272), (&param_273), (&param_274));
                                sdB_1 = _e1431;
                                let _e1432 = p_9;
                                let _e1433 = (*T_2);
                                let _e1437 = seed_3;
                                param_275 = (((_e1432 / vec2((_e1433 * 0.9f))) + vec2((_e1437 * 1.3f))) + vec2(5f));
                                let _e1443 = frFbm_u0028_vf2_u003b((&param_275));
                                let _e1445 = (*T_2);
                                let _e1448 = rough;
                                let _e1451 = p_9;
                                let _e1452 = (*T_2);
                                let _e1456 = seed_3;
                                param_276 = (((_e1451 / vec2((_e1452 * 0.12f))) + vec2(_e1456)) + vec2(11f));
                                let _e1461 = frN_u0028_vf2_u003b((&param_276));
                                let _e1463 = (*T_2);
                                let _e1467 = sdB_1;
                                sdB_1 = (_e1467 + (((((_e1443 - 0.5f) * _e1445) * 0.22f) * (0.3f + _e1448)) + (((_e1461 - 0.5f) * _e1463) * 0.05f)));
                                let _e1469 = aa;
                                param_277 = -(_e1469);
                                let _e1471 = aa;
                                param_278 = _e1471;
                                let _e1472 = sdB_1;
                                param_279 = _e1472;
                                let _e1473 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_277), (&param_278), (&param_279));
                                blk_1 = (1f - _e1473);
                                let _e1475 = v4_1;
                                let _e1477 = p_9;
                                let _e1478 = (*T_2);
                                let _e1482 = seed_3;
                                param_280 = ((_e1477 / vec2((_e1478 * 0.3f))) + vec2((_e1482 * 2f)));
                                let _e1486 = frN_u0028_vf2_u003b((&param_280));
                                param_281 = mix(0.95f, 0.72f, _e1475);
                                param_282 = 0.94f;
                                param_283 = _e1486;
                                let _e1487 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_281), (&param_282), (&param_283));
                                let _e1488 = (*T_2);
                                param_284 = (-(_e1488) * 0.25f);
                                param_285 = 0f;
                                let _e1491 = sdB_1;
                                param_286 = _e1491;
                                let _e1492 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_284), (&param_285), (&param_286));
                                nib = (_e1487 * _e1492);
                                let _e1494 = nib;
                                let _e1496 = blk_1;
                                blk_1 = (_e1496 * (1f - _e1494));
                                let _e1498 = col_1;
                                let _e1499 = shadow;
                                let _e1503 = blk_1;
                                fc = mix((_e1498 * (1f - (_e1499 * 0.5f))), vec3<f32>(0.025f, 0.022f, 0.02f), vec3(_e1503));
                                let _e1506 = seed_3;
                                param_287 = _e1506;
                                param_288 = 6f;
                                let _e1507 = frHv_u0028_f1_u003b_f1_u003b((&param_287), (&param_288));
                                mir = (_e1507 > 0.5f);
                                let _e1509 = mir;
                                if _e1509 {
                                    let _e1511 = (*hp_1)[0u];
                                    let _e1514 = p_9[0u];
                                    local_9 = ((_e1511 * 0.94f) - _e1514);
                                } else {
                                    let _e1517 = p_9[0u];
                                    let _e1519 = (*hp_1)[0u];
                                    local_9 = (_e1517 + (_e1519 * 0.94f));
                                }
                                let _e1522 = local_9;
                                run = _e1522;
                                txt = 0f;
                                let _e1523 = tm;
                                if (_e1523 == 3i) {
                                    let _e1525 = bkB;
                                    h_3 = (_e1525 * 0.16f);
                                    let _e1527 = run;
                                    let _e1529 = p_9[1u];
                                    let _e1531 = (*hp_1)[1u];
                                    let _e1532 = bkB;
                                    param_289 = 0i;
                                    param_290 = vec2<f32>(_e1527, (_e1529 + (_e1531 + (_e1532 * 0.36f))));
                                    let _e1537 = h_3;
                                    param_291 = _e1537;
                                    let _e1538 = (*txtW);
                                    param_292 = _e1538;
                                    let _e1539 = (*zoom_1);
                                    param_293 = _e1539;
                                    let _e1540 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_289), (&param_290), (&param_291), (&param_292), (&param_293));
                                    t0_ = _e1540;
                                    let _e1541 = run;
                                    let _e1543 = p_9[1u];
                                    let _e1545 = (*hp_1)[1u];
                                    let _e1546 = bkB;
                                    param_294 = 2i;
                                    param_295 = vec2<f32>(_e1541, (_e1543 + (_e1545 + (_e1546 * 0.7f))));
                                    let _e1551 = h_3;
                                    param_296 = _e1551;
                                    let _e1552 = (*txtW);
                                    param_297 = _e1552;
                                    let _e1553 = (*zoom_1);
                                    param_298 = _e1553;
                                    let _e1554 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_294), (&param_295), (&param_296), (&param_297), (&param_298));
                                    t2_1 = _e1554;
                                    let _e1555 = t0_;
                                    let _e1556 = t2_1;
                                    txt = max(_e1555, _e1556);
                                } else {
                                    let _e1558 = tm;
                                    if (_e1558 == 1i) {
                                        let _e1560 = run;
                                        let _e1562 = p_9[1u];
                                        let _e1564 = (*hp_1)[1u];
                                        let _e1565 = bkB;
                                        let _e1570 = bkB;
                                        param_299 = 0i;
                                        param_300 = vec2<f32>(_e1560, (_e1562 + (_e1564 + (_e1565 * 0.62f))));
                                        param_301 = (_e1570 * 0.24f);
                                        let _e1572 = (*txtW);
                                        param_302 = _e1572;
                                        let _e1573 = (*zoom_1);
                                        param_303 = _e1573;
                                        let _e1574 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_299), (&param_300), (&param_301), (&param_302), (&param_303));
                                        txt = _e1574;
                                    } else {
                                        let _e1575 = tm;
                                        if (_e1575 == 2i) {
                                            let _e1577 = run;
                                            let _e1579 = p_9[1u];
                                            let _e1581 = (*hp_1)[1u];
                                            let _e1582 = bkB;
                                            let _e1587 = bkB;
                                            param_304 = 2i;
                                            param_305 = vec2<f32>(_e1577, (_e1579 + (_e1581 + (_e1582 * 0.62f))));
                                            param_306 = (_e1587 * 0.24f);
                                            let _e1589 = (*txtW);
                                            param_307 = _e1589;
                                            let _e1590 = (*zoom_1);
                                            param_308 = _e1590;
                                            let _e1591 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_304), (&param_305), (&param_306), (&param_307), (&param_308));
                                            txt = _e1591;
                                        }
                                    }
                                }
                                let _e1592 = fc;
                                let _e1593 = (*txtC);
                                let _e1594 = txt;
                                let _e1595 = blk_1;
                                let _e1598 = p_9[0u];
                                let _e1601 = (*hp_1)[0u];
                                fc = mix(_e1592, _e1593, vec3((((_e1594 * _e1595) * step(abs(_e1598), (_e1601 * 0.97f))) * 0.9f)));
                                let _e1608 = sdP_1;
                                let _e1612 = (*T_2);
                                innerA = (0.55f * exp((-(max(-(_e1608), 0f)) / max((_e1612 * 0.05f), 1f))));
                                innerC = vec3<f32>(0.02f, 0.02f, 0.02f);
                            } else {
                                let _e1618 = (*st_1);
                                if (_e1618 == 8i) {
                                    let _e1620 = seed_3;
                                    param_309 = _e1620;
                                    param_310 = 1f;
                                    let _e1621 = frHv_u0028_f1_u003b_f1_u003b((&param_309), (&param_310));
                                    r0_ = _e1621;
                                    let _e1622 = seed_3;
                                    param_311 = _e1622;
                                    param_312 = 2f;
                                    let _e1623 = frHv_u0028_f1_u003b_f1_u003b((&param_311), (&param_312));
                                    r1_ = _e1623;
                                    let _e1624 = seed_3;
                                    param_313 = _e1624;
                                    param_314 = 3f;
                                    let _e1625 = frHv_u0028_f1_u003b_f1_u003b((&param_313), (&param_314));
                                    r2_ = _e1625;
                                    let _e1626 = seed_3;
                                    param_315 = _e1626;
                                    param_316 = 4f;
                                    let _e1627 = frHv_u0028_f1_u003b_f1_u003b((&param_315), (&param_316));
                                    r3_ = _e1627;
                                    let _e1628 = seed_3;
                                    param_317 = _e1628;
                                    param_318 = 5f;
                                    let _e1629 = frHv_u0028_f1_u003b_f1_u003b((&param_317), (&param_318));
                                    r4_1 = _e1629;
                                    let _e1630 = seed_3;
                                    param_319 = _e1630;
                                    param_320 = 6f;
                                    let _e1631 = frHv_u0028_f1_u003b_f1_u003b((&param_319), (&param_320));
                                    r5_ = _e1631;
                                    let _e1632 = r0_;
                                    if (_e1632 < 0.45f) {
                                        local_10 = 0i;
                                    } else {
                                        let _e1634 = r0_;
                                        local_10 = select(2i, 1i, (_e1634 < 0.8f));
                                    }
                                    let _e1637 = local_10;
                                    sideMode = _e1637;
                                    let _e1638 = r1_;
                                    ci = i32(floor((_e1638 * 4f)));
                                    let _e1642 = ci;
                                    if (_e1642 == 0i) {
                                        local_11 = vec3<f32>(1f, 0.3f, 0.05f);
                                    } else {
                                        let _e1644 = ci;
                                        if (_e1644 == 1i) {
                                            local_12 = vec3<f32>(1f, 0.12f, 0.06f);
                                        } else {
                                            let _e1646 = ci;
                                            local_12 = select(vec3<f32>(0.95f, 0.2f, 0.5f), vec3<f32>(1f, 0.62f, 0.1f), vec3((_e1646 == 2i)));
                                        }
                                        let _e1650 = local_12;
                                        local_11 = _e1650;
                                    }
                                    let _e1651 = local_11;
                                    gc = _e1651;
                                    let _e1652 = ci;
                                    if (_e1652 == 0i) {
                                        local_13 = vec3<f32>(0.95f, 0.2f, 0.5f);
                                    } else {
                                        let _e1654 = ci;
                                        if (_e1654 == 1i) {
                                            local_14 = vec3<f32>(1f, 0.62f, 0.1f);
                                        } else {
                                            let _e1656 = ci;
                                            local_14 = select(vec3<f32>(1f, 0.3f, 0.05f), vec3<f32>(0.2f, 0.35f, 1f), vec3((_e1656 == 2i)));
                                        }
                                        let _e1660 = local_14;
                                        local_13 = _e1660;
                                    }
                                    let _e1661 = local_13;
                                    lc = _e1661;
                                    let _e1662 = (*T_2);
                                    let _e1663 = r2_;
                                    bk_2 = (_e1662 * mix(0.3f, 0.75f, _e1663));
                                    let _e1666 = r3_;
                                    let _e1669 = mh;
                                    let _e1673 = unnamed.B_P[86i];
                                    let _e1675 = mh;
                                    rP_2 = (((0.02f + (0.05f * _e1666)) * _e1669) + ((_e1673 * 0.3f) * _e1675));
                                    let _e1678 = p_9;
                                    param_321 = _e1678;
                                    let _e1679 = (*hp_1);
                                    param_322 = _e1679;
                                    let _e1680 = rP_2;
                                    param_323 = _e1680;
                                    let _e1681 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_321), (&param_322), (&param_323));
                                    let _e1682 = p_9;
                                    let _e1683 = (*T_2);
                                    let _e1687 = seed_3;
                                    param_324 = ((_e1682 / vec2((_e1683 * 0.5f))) + vec2(_e1687));
                                    let _e1690 = frFbm_u0028_vf2_u003b((&param_324));
                                    let _e1691 = (*T_2);
                                    let _e1694 = rough;
                                    sdP_2 = (_e1681 + (((_e1690 * _e1691) * 0.03f) * (0.3f + _e1694)));
                                    let _e1698 = aa;
                                    param_325 = -(_e1698);
                                    let _e1700 = aa;
                                    param_326 = _e1700;
                                    let _e1701 = sdP_2;
                                    param_327 = _e1701;
                                    let _e1702 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_325), (&param_326), (&param_327));
                                    cov_1 = (1f - _e1702);
                                    let _e1704 = (*hp_1);
                                    let _e1705 = bk_2;
                                    let _e1708 = rP_2;
                                    let _e1709 = bk_2;
                                    let _e1711 = p_9;
                                    param_328 = _e1711;
                                    param_329 = (_e1704 + vec2(_e1705));
                                    param_330 = (_e1708 + _e1709);
                                    let _e1712 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_328), (&param_329), (&param_330));
                                    let _e1713 = p_9;
                                    let _e1714 = (*T_2);
                                    let _e1718 = seed_3;
                                    param_331 = ((_e1713 / vec2((_e1714 * 0.8f))) + vec2((_e1718 * 1.3f)));
                                    let _e1722 = frFbm_u0028_vf2_u003b((&param_331));
                                    let _e1724 = (*T_2);
                                    let _e1727 = rough;
                                    sdB_2 = (_e1712 + ((((_e1722 - 0.5f) * _e1724) * 0.18f) * (0.3f + _e1727)));
                                    let _e1731 = aa;
                                    param_332 = -(_e1731);
                                    let _e1733 = aa;
                                    param_333 = _e1733;
                                    let _e1734 = sdB_2;
                                    param_334 = _e1734;
                                    let _e1735 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_332), (&param_333), (&param_334));
                                    blk_2 = (1f - _e1735);
                                    let _e1737 = col_1;
                                    let _e1738 = shadow;
                                    let _e1742 = blk_2;
                                    fc = mix((_e1737 * (1f - (_e1738 * 0.5f))), vec3<f32>(0.03f, 0.025f, 0.02f), vec3(_e1742));
                                    let _e1746 = (*hp_1)[1u];
                                    let _e1747 = r4_1;
                                    per_1 = (_e1746 * mix(0.3f, 0.6f, _e1747));
                                    gOutT = 0f;
                                    gInT = 0f;
                                    i_8 = 0i;
                                    loop {
                                        let _e1750 = i_8;
                                        if (_e1750 < 2i) {
                                            let _e1752 = sideMode;
                                            let _e1753 = (_e1752 == 1i);
                                            phi_2283_ = _e1753;
                                            if !(_e1753) {
                                                let _e1755 = sideMode;
                                                let _e1757 = i_8;
                                                phi_2283_ = ((_e1755 == 0i) && (_e1757 == 0i));
                                            }
                                            let _e1761 = phi_2283_;
                                            phi_2292_ = _e1761;
                                            if !(_e1761) {
                                                let _e1763 = sideMode;
                                                let _e1765 = i_8;
                                                phi_2292_ = ((_e1763 == 2i) && (_e1765 == 1i));
                                            }
                                            let _e1769 = phi_2292_;
                                            on = _e1769;
                                            let _e1770 = on;
                                            if !(_e1770) {
                                                continue;
                                            }
                                            let _e1772 = i_8;
                                            fi_2 = f32(_e1772);
                                            let _e1774 = i_8;
                                            if (_e1774 == 0i) {
                                                let _e1777 = p_9[0u];
                                                let _e1779 = (*hp_1)[0u];
                                                local_15 = -((_e1777 + _e1779));
                                            } else {
                                                let _e1783 = p_9[0u];
                                                let _e1785 = (*hp_1)[0u];
                                                local_15 = (_e1783 - _e1785);
                                            }
                                            let _e1787 = local_15;
                                            xo = _e1787;
                                            let _e1789 = p_9[1u];
                                            let _e1791 = (*hp_1)[1u];
                                            let _e1793 = per_1;
                                            let _e1795 = seed_3;
                                            let _e1796 = fi_2;
                                            param_335 = vec2<f32>(_e1795, (1f + (_e1796 * 5f)));
                                            let _e1800 = frN_u0028_vf2_u003b((&param_335));
                                            let _e1803 = fi_2;
                                            ph = fract(((((_e1789 + _e1791) / _e1793) + (0.3f * _e1800)) + (_e1803 * 0.37f)));
                                            param_336 = 0.08f;
                                            param_337 = 0.2f;
                                            let _e1807 = ph;
                                            param_338 = _e1807;
                                            let _e1808 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_336), (&param_337), (&param_338));
                                            param_339 = 0.55f;
                                            param_340 = 0.7f;
                                            let _e1809 = ph;
                                            param_341 = _e1809;
                                            let _e1810 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_339), (&param_340), (&param_341));
                                            pat = (_e1808 * (1f - _e1810));
                                            let _e1813 = p_9;
                                            let _e1814 = (*T_2);
                                            let _e1819 = seed_3;
                                            let _e1822 = fi_2;
                                            param_342 = (((_e1813 / vec2(max((_e1814 * 0.15f), 1f))) + vec2(_e1819)) + vec2((_e1822 * 3f)));
                                            let _e1826 = frN_u0028_vf2_u003b((&param_342));
                                            nn = (0.65f + (0.35f * _e1826));
                                            let _e1829 = xo;
                                            let _e1830 = bk_2;
                                            let _e1835 = bk_2;
                                            let _e1840 = pat;
                                            let _e1842 = nn;
                                            g = ((exp((-(abs((_e1829 + (_e1830 * 0.15f)))) / ((_e1835 * 0.9f) + 1f))) * _e1840) * _e1842);
                                            let _e1844 = gOutT;
                                            let _e1845 = g;
                                            let _e1846 = aa;
                                            param_343 = -(_e1846);
                                            let _e1848 = aa;
                                            param_344 = _e1848;
                                            let _e1849 = xo;
                                            param_345 = _e1849;
                                            let _e1850 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_343), (&param_344), (&param_345));
                                            gOutT = max(_e1844, (_e1845 * _e1850));
                                            let _e1853 = gInT;
                                            let _e1854 = g;
                                            let _e1855 = aa;
                                            param_346 = -(_e1855);
                                            let _e1857 = aa;
                                            param_347 = _e1857;
                                            let _e1858 = xo;
                                            param_348 = _e1858;
                                            let _e1859 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_346), (&param_347), (&param_348));
                                            gInT = max(_e1853, ((_e1854 * (1f - _e1859)) * 0.8f));
                                            continue;
                                        } else {
                                            break;
                                        }
                                        continuing {
                                            let _e1864 = i_8;
                                            i_8 = (_e1864 + 1i);
                                        }
                                    }
                                    let _e1866 = fc;
                                    let _e1867 = gc;
                                    let _e1868 = gOutT;
                                    let _e1871 = blk_2;
                                    fc = mix(_e1866, _e1867, vec3((clamp((_e1868 * 0.95f), 0f, 1f) * _e1871)));
                                    let _e1875 = sdP_2;
                                    let _e1879 = (*T_2);
                                    a1_ = (0.4f * exp((-(max(-(_e1875), 0f)) / max((_e1879 * 0.04f), 1f))));
                                    A_2 = 0f;
                                    C_1 = vec3<f32>(0f, 0f, 0f);
                                    let _e1885 = A_2;
                                    param_349 = _e1885;
                                    let _e1886 = C_1;
                                    param_350 = _e1886;
                                    let _e1887 = a1_;
                                    param_351 = _e1887;
                                    param_352 = vec3<f32>(0.02f, 0.02f, 0.02f);
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_349), (&param_350), (&param_351), (&param_352));
                                    let _e1888 = param_349;
                                    A_2 = _e1888;
                                    let _e1889 = param_350;
                                    C_1 = _e1889;
                                    let _e1890 = A_2;
                                    param_353 = _e1890;
                                    let _e1891 = C_1;
                                    param_354 = _e1891;
                                    let _e1892 = gInT;
                                    param_355 = _e1892;
                                    let _e1893 = gc;
                                    param_356 = _e1893;
                                    frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_353), (&param_354), (&param_355), (&param_356));
                                    let _e1894 = param_353;
                                    A_2 = _e1894;
                                    let _e1895 = param_354;
                                    C_1 = _e1895;
                                    let _e1896 = r5_;
                                    if (_e1896 > 0.45f) {
                                        let _e1898 = r5_;
                                        cx = select(-1f, 1f, (_e1898 > 0.72f));
                                        let _e1901 = r5_;
                                        let _e1903 = r5_;
                                        cy = select(-1f, 1f, ((_e1901 > 0.58f) && (_e1903 < 0.86f)));
                                        let _e1907 = cx;
                                        let _e1908 = cy;
                                        let _e1910 = (*hp_1);
                                        cc = (vec2<f32>(_e1907, _e1908) * _e1910);
                                        let _e1912 = p_9;
                                        let _e1913 = cc;
                                        let _e1916 = mh;
                                        dl = max((length((_e1912 - _e1913)) / (_e1916 * 0.5f)), 0.000001f);
                                        let _e1920 = dl;
                                        lk = (0.6f * exp(-(pow(_e1920, 1.6f))));
                                        let _e1925 = A_2;
                                        param_357 = _e1925;
                                        let _e1926 = C_1;
                                        param_358 = _e1926;
                                        let _e1927 = lk;
                                        param_359 = _e1927;
                                        let _e1928 = lc;
                                        param_360 = _e1928;
                                        frOver_u0028_f1_u003b_vf3_u003b_f1_u003b_vf3_u003b((&param_357), (&param_358), (&param_359), (&param_360));
                                        let _e1929 = param_357;
                                        A_2 = _e1929;
                                        let _e1930 = param_358;
                                        C_1 = _e1930;
                                    }
                                    let _e1931 = A_2;
                                    innerA = _e1931;
                                    let _e1932 = C_1;
                                    innerC = _e1932;
                                } else {
                                    let _e1933 = (*st_1);
                                    if (_e1933 == 9i) {
                                        let _e1936 = (*outSize_2)[1u];
                                        let _e1938 = (*outSize_2)[0u];
                                        pt = (_e1936 > _e1938);
                                        let _e1940 = pt;
                                        if _e1940 {
                                            let _e1941 = p_9;
                                            local_16 = _e1941.yx;
                                        } else {
                                            let _e1943 = p_9;
                                            local_16 = _e1943;
                                        }
                                        let _e1944 = local_16;
                                        pq = _e1944;
                                        let _e1945 = pt;
                                        if _e1945 {
                                            let _e1946 = (*hp_1);
                                            local_17 = _e1946.yx;
                                        } else {
                                            let _e1948 = (*hp_1);
                                            local_17 = _e1948;
                                        }
                                        let _e1949 = local_17;
                                        hq = _e1949;
                                        let _e1950 = pt;
                                        if _e1950 {
                                            let _e1951 = (*cv);
                                            local_18 = _e1951.yx;
                                        } else {
                                            let _e1953 = (*cv);
                                            local_18 = _e1953;
                                        }
                                        let _e1954 = local_18;
                                        Cq = (_e1954 * 0.5f);
                                        let _e1956 = seed_3;
                                        param_361 = _e1956;
                                        param_362 = 1f;
                                        let _e1957 = frHv_u0028_f1_u003b_f1_u003b((&param_361), (&param_362));
                                        s0_1 = _e1957;
                                        let _e1958 = seed_3;
                                        param_363 = _e1958;
                                        param_364 = 2f;
                                        let _e1959 = frHv_u0028_f1_u003b_f1_u003b((&param_363), (&param_364));
                                        s1_ = _e1959;
                                        let _e1960 = seed_3;
                                        param_365 = _e1960;
                                        param_366 = 3f;
                                        let _e1961 = frHv_u0028_f1_u003b_f1_u003b((&param_365), (&param_366));
                                        s2_ = _e1961;
                                        let _e1962 = seed_3;
                                        param_367 = _e1962;
                                        param_368 = 4f;
                                        let _e1963 = frHv_u0028_f1_u003b_f1_u003b((&param_367), (&param_368));
                                        s3_ = _e1963;
                                        let _e1964 = seed_3;
                                        param_369 = _e1964;
                                        param_370 = 5f;
                                        let _e1965 = frHv_u0028_f1_u003b_f1_u003b((&param_369), (&param_370));
                                        s4_ = _e1965;
                                        let _e1966 = s0_1;
                                        let _e1969 = mh;
                                        let _e1973 = unnamed.B_P[86i];
                                        let _e1975 = mh;
                                        rP_3 = (((0.004f + (0.03f * _e1966)) * _e1969) + ((_e1973 * 0.3f) * _e1975));
                                        let _e1978 = p_9;
                                        param_371 = _e1978;
                                        let _e1979 = (*hp_1);
                                        param_372 = _e1979;
                                        let _e1980 = rP_3;
                                        param_373 = _e1980;
                                        let _e1981 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_371), (&param_372), (&param_373));
                                        sd = _e1981;
                                        let _e1982 = aa;
                                        param_374 = -(_e1982);
                                        let _e1984 = aa;
                                        param_375 = _e1984;
                                        let _e1985 = sd;
                                        param_376 = _e1985;
                                        let _e1986 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_374), (&param_375), (&param_376));
                                        cov_1 = (1f - _e1986);
                                        let _e1989 = Cq[1u];
                                        let _e1991 = hq[1u];
                                        let _e1993 = (*T_2);
                                        band_1 = min((_e1989 - _e1991), (_e1993 * 1.9f));
                                        let _e1996 = col_1;
                                        fc = _e1996;
                                        let _e1997 = band_1;
                                        let _e1998 = s1_;
                                        pitch = (_e1997 * mix(1f, 1.28f, _e1998));
                                        let _e2002 = pq[0u];
                                        let _e2003 = pitch;
                                        k_10 = floor(((_e2002 / _e2003) + 0.5f));
                                        let _e2008 = pq[0u];
                                        let _e2009 = k_10;
                                        let _e2010 = pitch;
                                        lx = (_e2008 - (_e2009 * _e2010));
                                        let _e2014 = pq[1u];
                                        let _e2017 = hq[1u];
                                        let _e2018 = band_1;
                                        ly = (abs(_e2014) - (_e2017 + (_e2018 * 0.42f)));
                                        let _e2022 = pitch;
                                        let _e2023 = s2_;
                                        let _e2026 = band_1;
                                        let _e2027 = s2_;
                                        holeHp = vec2<f32>((_e2022 * mix(0.24f, 0.34f, _e2023)), (_e2026 * mix(0.17f, 0.22f, _e2027)));
                                        let _e2031 = lx;
                                        let _e2032 = ly;
                                        let _e2034 = band_1;
                                        let _e2035 = s3_;
                                        param_377 = vec2<f32>(_e2031, _e2032);
                                        let _e2038 = holeHp;
                                        param_378 = _e2038;
                                        param_379 = (_e2034 * mix(0.03f, 0.12f, _e2035));
                                        let _e2039 = frBox_u0028_vf2_u003b_vf2_u003b_f1_u003b((&param_377), (&param_378), (&param_379));
                                        hole = _e2039;
                                        let _e2041 = hq[1u];
                                        let _e2043 = pq[1u];
                                        inBandZ = step(_e2041, abs(_e2043));
                                        let _e2046 = fc;
                                        let _e2047 = aa;
                                        param_380 = -(_e2047);
                                        let _e2049 = aa;
                                        param_381 = _e2049;
                                        let _e2050 = hole;
                                        param_382 = _e2050;
                                        let _e2051 = fr_ss_u0028_f1_u003b_f1_u003b_f1_u003b((&param_380), (&param_381), (&param_382));
                                        let _e2053 = inBandZ;
                                        fc = mix(_e2046, vec3<f32>(0.8832f, 0.8648f, 0.828f), vec3(((1f - _e2051) * _e2053)));
                                        let _e2057 = s4_;
                                        mir_1 = (_e2057 > 0.5f);
                                        let _e2059 = seed_3;
                                        param_383 = _e2059;
                                        param_384 = 6f;
                                        let _e2060 = frHv_u0028_f1_u003b_f1_u003b((&param_383), (&param_384));
                                        sw = (_e2060 > 0.5f);
                                        let _e2062 = band_1;
                                        h_4 = (_e2062 * 0.15f);
                                        let _e2065 = hq[1u];
                                        let _e2066 = band_1;
                                        yl = (_e2065 + (_e2066 * 0.8f));
                                        let _e2069 = mir_1;
                                        if _e2069 {
                                            let _e2071 = hq[0u];
                                            let _e2074 = pq[0u];
                                            local_19 = ((_e2071 * 0.9f) - _e2074);
                                        } else {
                                            let _e2077 = pq[0u];
                                            let _e2079 = hq[0u];
                                            local_19 = (_e2077 + (_e2079 * 0.9f));
                                        }
                                        let _e2082 = local_19;
                                        run_1 = _e2082;
                                        let _e2083 = sw;
                                        let _e2085 = run_1;
                                        let _e2087 = pq[1u];
                                        let _e2089 = yl;
                                        param_385 = select(0i, 1i, _e2083);
                                        param_386 = vec2<f32>(_e2085, (abs(_e2087) - _e2089));
                                        let _e2092 = h_4;
                                        param_387 = _e2092;
                                        let _e2093 = (*txtW);
                                        param_388 = _e2093;
                                        let _e2094 = (*zoom_1);
                                        param_389 = _e2094;
                                        let _e2095 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_385), (&param_386), (&param_387), (&param_388), (&param_389));
                                        top = _e2095;
                                        let _e2096 = sw;
                                        let _e2098 = run_1;
                                        let _e2100 = pq[1u];
                                        let _e2102 = yl;
                                        param_390 = select(1i, 0i, _e2096);
                                        param_391 = vec2<f32>(_e2098, (abs(_e2100) - _e2102));
                                        let _e2105 = h_4;
                                        param_392 = _e2105;
                                        let _e2106 = (*txtW);
                                        param_393 = _e2106;
                                        let _e2107 = (*zoom_1);
                                        param_394 = _e2107;
                                        let _e2108 = frTxt_u0028_i1_u003b_vf2_u003b_f1_u003b_vf4_u003b_f1_u003b((&param_390), (&param_391), (&param_392), (&param_393), (&param_394));
                                        bot = _e2108;
                                        let _e2110 = pq[1u];
                                        let _e2112 = top;
                                        let _e2113 = bot;
                                        txt_1 = select(_e2113, _e2112, (_e2110 > 0f));
                                        let _e2115 = fc;
                                        let _e2116 = (*txtC);
                                        let _e2117 = txt_1;
                                        let _e2118 = inBandZ;
                                        let _e2121 = pq[0u];
                                        let _e2124 = hq[0u];
                                        fc = mix(_e2115, _e2116, vec3((((_e2117 * _e2118) * step(abs(_e2121), (_e2124 * 0.96f))) * 0.92f)));
                                        let _e2131 = sd;
                                        let _e2135 = (*T_2);
                                        innerA = (0.35f * exp((-(max(-(_e2131), 0f)) / max((_e2135 * 0.03f), 1f))));
                                        innerC = vec3<f32>(0.03f, 0.02f, 0.01f);
                                    } else {
                                        let _e2141 = shadow;
                                        let _e2143 = fc;
                                        fc = (_e2143 * (1f - _e2141));
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    let _e2145 = cov_1;
    aOut = (1f - _e2145);
    let _e2147 = cov_1;
    let _e2148 = innerA;
    aIn = (_e2147 * _e2148);
    let _e2150 = aOut;
    let _e2151 = aIn;
    a_7 = (_e2150 + _e2151);
    let _e2153 = a_7;
    if (_e2153 > 0.0001f) {
        let _e2155 = fc;
        let _e2156 = aOut;
        let _e2158 = innerC;
        let _e2159 = aIn;
        let _e2162 = a_7;
        local_20 = (((_e2155 * _e2156) + (_e2158 * _e2159)) / vec3(_e2162));
    } else {
        let _e2165 = fc;
        local_20 = _e2165;
    }
    let _e2166 = local_20;
    rgb = _e2166;
    let _e2167 = rgb;
    let _e2168 = a_7;
    return vec4<f32>(_e2167.x, _e2167.y, _e2167.z, _e2168);
}

fn frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b(dO_1: ptr<function, vec2<f32>>, g_1: ptr<function, FrameGeo>, outSize_3: ptr<function, vec2<f32>>, zoom_2: ptr<function, f32>, txtW_1: ptr<function, vec4<f32>>, txtC_1: ptr<function, vec3<f32>>) -> vec4<f32> {
    var param_395: vec2<f32>;
    var param_396: vec2<f32>;
    var param_397: vec2<f32>;
    var param_398: f32;
    var param_399: i32;
    var param_400: vec2<f32>;
    var param_401: vec2<f32>;
    var param_402: f32;
    var param_403: vec4<f32>;
    var param_404: vec3<f32>;

    let _e313 = (*dO_1);
    param_395 = _e313;
    let _e315 = (*g_1).cen;
    param_396 = _e315;
    let _e317 = (*g_1).hp;
    param_397 = _e317;
    let _e319 = (*g_1).T;
    param_398 = _e319;
    let _e321 = (*g_1).st;
    param_399 = _e321;
    let _e322 = (*outSize_3);
    param_400 = _e322;
    let _e324 = (*g_1).cv;
    param_401 = _e324;
    let _e325 = (*zoom_2);
    param_402 = _e325;
    let _e326 = (*txtW_1);
    param_403 = _e326;
    let _e327 = (*txtC_1);
    param_404 = _e327;
    let _e328 = frameLayer_u0028_vf2_u003b_vf2_u003b_vf2_u003b_f1_u003b_i1_u003b_vf2_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_395), (&param_396), (&param_397), (&param_398), (&param_399), (&param_400), (&param_401), (&param_402), (&param_403), (&param_404));
    return _e328;
}

fn frMargins_u0028_i1_u003b_f1_u003b_b1_u003b(st_2: ptr<function, i32>, T_3: ptr<function, f32>, pt_1: ptr<function, bool>) -> vec3<f32> {
    var m_1: vec3<f32>;

    m_1 = vec3<f32>(1f, 1f, 1f);
    let _e301 = (*st_2);
    if (_e301 == 2i) {
        m_1 = vec3<f32>(0.85f, 0.85f, 2.89f);
    } else {
        let _e303 = (*st_2);
        if (_e303 == 3i) {
            m_1 = vec3<f32>(1.7f, 1.7f, 1.7f);
        } else {
            let _e305 = (*st_2);
            if (_e305 == 4i) {
                m_1 = vec3<f32>(1.1f, 1.1f, 3.6f);
            } else {
                let _e307 = (*st_2);
                if (_e307 == 5i) {
                    m_1 = vec3<f32>(1.3f, 1.3f, 1.3f);
                } else {
                    let _e309 = (*st_2);
                    if (_e309 == 6i) {
                        m_1 = vec3<f32>(1.25f, 1.25f, 1.25f);
                    } else {
                        let _e311 = (*st_2);
                        if (_e311 == 7i) {
                            m_1 = vec3<f32>(1f, 1f, 1.9f);
                        } else {
                            let _e313 = (*st_2);
                            if (_e313 == 9i) {
                                let _e315 = (*pt_1);
                                m_1 = select(vec3<f32>(0.35f, 1.9f, 1.9f), vec3<f32>(1.9f, 0.35f, 0.35f), vec3(_e315));
                            }
                        }
                    }
                }
            }
        }
    }
    let _e318 = m_1;
    let _e319 = (*T_3);
    return (_e318 * _e319);
}

fn frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b(outSize_4: ptr<function, vec2<f32>>, canvasSize: ptr<function, vec2<f32>>, enabled: ptr<function, bool>) -> FrameGeo {
    var g_2: FrameGeo;
    var eq: bool;
    var mg: vec3<f32>;
    var param_405: i32;
    var param_406: f32;
    var param_407: bool;
    var scx: f32;
    var scy: f32;
    var local_21: f32;
    var phi_333_: bool;
    var phi_407_: bool;

    let _e309 = (*enabled);
    phi_333_ = _e309;
    if _e309 {
        let _e312 = unnamed.B_P[80i];
        phi_333_ = (_e312 > 0.5f);
    }
    let _e315 = phi_333_;
    g_2.on = _e315;
    g_2.st = 0i;
    g_2.T = 0f;
    g_2.cen = vec2<f32>(0f, 0f);
    g_2.hp = vec2<f32>(0f, 0f);
    g_2.sc = 1f;
    let _e322 = (*outSize_4);
    g_2.cv = _e322;
    let _e325 = g_2.on;
    if !(_e325) {
        let _e327 = g_2;
        return _e327;
    }
    let _e330 = unnamed.B_P[82i];
    eq = (_e330 > 0.5f);
    let _e334 = unnamed.B_P[80i];
    g_2.st = i32((_e334 + 0.5f));
    let _e339 = (*outSize_4)[0u];
    let _e341 = (*outSize_4)[1u];
    let _e345 = unnamed.B_P[81i];
    g_2.T = (min(_e339, _e341) * (0.012f + (0.2f * _e345)));
    let _e351 = (*outSize_4)[1u];
    let _e353 = (*outSize_4)[0u];
    let _e356 = g_2.st;
    param_405 = _e356;
    let _e358 = g_2.T;
    param_406 = _e358;
    param_407 = (_e351 > _e353);
    let _e359 = frMargins_u0028_i1_u003b_f1_u003b_b1_u003b((&param_405), (&param_406), (&param_407));
    mg = _e359;
    let _e360 = eq;
    if _e360 {
        let _e361 = (*canvasSize);
        g_2.cv = _e361;
        let _e364 = (*canvasSize)[0u];
        let _e365 = (_e364 < 0.5f);
        phi_407_ = _e365;
        if !(_e365) {
            let _e368 = (*canvasSize)[1u];
            phi_407_ = (_e368 < 0.5f);
        }
        let _e371 = phi_407_;
        if _e371 {
            let _e373 = (*outSize_4)[0u];
            let _e375 = mg[0u];
            let _e379 = (*outSize_4)[1u];
            let _e381 = mg[1u];
            let _e384 = mg[2u];
            g_2.cv = floor((vec2<f32>((_e373 + (2f * _e375)), ((_e379 + _e381) + _e384)) + vec2(0.5f)));
        }
    }
    let _e392 = (*outSize_4)[0u];
    let _e394 = mg[0u];
    let _e398 = (*outSize_4)[0u];
    scx = ((_e392 - (2f * _e394)) / _e398);
    let _e401 = (*outSize_4)[1u];
    let _e403 = mg[1u];
    let _e406 = mg[2u];
    let _e409 = (*outSize_4)[1u];
    scy = (((_e401 - _e403) - _e406) / _e409);
    let _e411 = eq;
    if _e411 {
        local_21 = 1f;
    } else {
        let _e412 = scx;
        let _e413 = scy;
        local_21 = max(min(_e412, _e413), 0.05f);
    }
    let _e416 = local_21;
    g_2.sc = _e416;
    let _e419 = mg[2u];
    let _e421 = mg[1u];
    g_2.cen = vec2<f32>(0f, ((_e419 - _e421) * 0.5f));
    let _e426 = (*outSize_4);
    let _e429 = g_2.sc;
    g_2.hp = ((_e426 * 0.5f) * _e429);
    let _e432 = g_2;
    return _e432;
}

fn main_1() {
    var gid: vec2<u32>;
    var outSize_5: vec2<f32>;
    var fg: FrameGeo;
    var param_408: vec2<f32>;
    var param_409: vec2<f32>;
    var param_410: bool;
    var cvSize: vec2<f32>;
    var dO_2: vec2<f32>;
    var dU: vec2<f32>;
    var local_22: vec2<f32>;
    var fuv_2: vec2<f32>;
    var b_3: vec3<f32>;
    var r_4: vec3<f32>;
    var keep: f32;
    var param_411: vec2<f32>;
    var param_412: FrameGeo;
    var param_413: vec2<f32>;
    var param_414: f32;
    var param_415: vec4<f32>;
    var param_416: vec3<f32>;
    var param_417: vec3<f32>;
    var param_418: vec2<f32>;
    var param_419: i32;
    var param_420: vec2<f32>;
    var param_421: f32;
    var param_422: f32;
    var local_23: vec3<f32>;
    var param_423: vec3<f32>;
    var h_5: vec3<f32>;
    var yb: f32;
    var param_424: vec3<f32>;
    var yh: f32;
    var gain: f32;
    var local_24: f32;
    var param_425: vec3<f32>;
    var phi_5349_: bool;
    var phi_5449_: bool;
    var phi_5455_: bool;
    var phi_5461_: bool;

    let _e332 = gl_GlobalInvocationID_1;
    let _e335 = unnamed_2.TILE;
    gid = (_e332.xy + _e335.xy);
    let _e339 = gid[0u];
    let _e342 = unnamed_2.FULL[0u];
    let _e343 = (_e339 >= _e342);
    phi_5349_ = _e343;
    if !(_e343) {
        let _e346 = gid[1u];
        let _e349 = unnamed_2.FULL[1u];
        phi_5349_ = (_e346 >= _e349);
    }
    let _e352 = phi_5349_;
    if _e352 {
        return;
    }
    let _e355 = unnamed_3.B_X.outW;
    let _e358 = unnamed_3.B_X.outH;
    outSize_5 = vec2<f32>(_e355, _e358);
    let _e362 = unnamed_3.B_X.canvasW;
    let _e365 = unnamed_3.B_X.canvasH;
    let _e369 = unnamed_3.B_X.frOn;
    let _e371 = outSize_5;
    param_408 = _e371;
    param_409 = vec2<f32>(_e362, _e365);
    param_410 = (_e369 > 0.5f);
    let _e372 = frGeometry_u0028_vf2_u003b_vf2_u003b_b1_u003b((&param_408), (&param_409), (&param_410));
    fg = _e372;
    let _e374 = fg.cv;
    cvSize = _e374;
    let _e376 = gid[0u];
    let _e380 = cvSize[0u];
    let _e384 = cvSize[1u];
    let _e387 = gid[1u];
    dO_2 = vec2<f32>(((f32(_e376) + 0.5f) - (0.5f * _e380)), (((0.5f * _e384) - f32(_e387)) - 0.5f));
    let _e393 = fg.on;
    if _e393 {
        let _e394 = dO_2;
        let _e396 = fg.cen;
        let _e399 = fg.sc;
        local_22 = ((_e394 - _e396) / vec2(_e399));
    } else {
        let _e402 = dO_2;
        local_22 = _e402;
    }
    let _e403 = local_22;
    dU = _e403;
    let _e405 = dU[0u];
    let _e407 = dU[1u];
    let _e410 = outSize_5;
    fuv_2 = ((vec2<f32>(_e405, -(_e407)) / _e410) + vec2(0.5f));
    let _e414 = gid;
    let _e417 = unnamed_2.TILE;
    let _e421 = textureLoad(T_inT, (bitcast<vec2<i32>>(_e414) - bitcast<vec2<i32>>(_e417.xy)), 0i);
    b_3 = _e421.xyz;
    let _e423 = b_3;
    r_4 = _e423;
    let _e425 = fuv_2[0u];
    let _e426 = (_e425 >= 0f);
    phi_5449_ = _e426;
    if _e426 {
        let _e428 = fuv_2[0u];
        phi_5449_ = (_e428 <= 1f);
    }
    let _e431 = phi_5449_;
    phi_5455_ = _e431;
    if _e431 {
        let _e433 = fuv_2[1u];
        phi_5455_ = (_e433 >= 0f);
    }
    let _e436 = phi_5455_;
    phi_5461_ = _e436;
    if _e436 {
        let _e438 = fuv_2[1u];
        phi_5461_ = (_e438 <= 1f);
    }
    let _e441 = phi_5461_;
    if _e441 {
        keep = 0f;
        let _e443 = fg.on;
        if _e443 {
            let _e446 = unnamed_3.B_X.ftw0_;
            let _e449 = unnamed_3.B_X.ftw1_;
            let _e452 = unnamed_3.B_X.ftw2_;
            let _e456 = unnamed_3.B_X.ftc0_;
            let _e459 = unnamed_3.B_X.ftc1_;
            let _e462 = unnamed_3.B_X.ftc2_;
            let _e464 = dO_2;
            param_411 = _e464;
            let _e465 = fg;
            param_412 = _e465;
            let _e466 = outSize_5;
            param_413 = _e466;
            param_414 = 1f;
            param_415 = vec4<f32>(_e446, _e449, _e452, 1f);
            param_416 = vec3<f32>(_e456, _e459, _e462);
            let _e467 = frameLayerG_u0028_vf2_u003b_struct_u002d_FrameGeo_u002d_b1_u002d_i1_u002d_f1_u002d_vf2_u002d_vf2_u002d_f1_u002d_vf21_u003b_vf2_u003b_f1_u003b_vf4_u003b_vf3_u003b((&param_411), (&param_412), (&param_413), (&param_414), (&param_415), (&param_416));
            keep = clamp(_e467.w, 0f, 1f);
        }
        let _e470 = b_3;
        param_417 = _e470;
        let _e471 = fuv_2;
        param_418 = _e471;
        param_419 = 1i;
        let _e472 = outSize_5;
        param_420 = _e472;
        let _e475 = unnamed_3.B_X.dustLod;
        param_421 = _e475;
        param_422 = 0f;
        let _e476 = applyLayers_u0028_vf3_u003b_vf2_u003b_i1_u003b_vf2_u003b_f1_u003b_f1_u003b((&param_417), (&param_418), (&param_419), (&param_420), (&param_421), (&param_422));
        let _e477 = b_3;
        let _e478 = keep;
        r_4 = mix(_e476, _e477, vec3(_e478));
    }
    let _e481 = gid;
    let _e484 = unnamed_2.TILE;
    let _e490 = unnamed_3.B_X.p3_;
    if (_e490 > 0.5f) {
        let _e492 = r_4;
        param_423 = _e492;
        let _e493 = srgb2p3_u0028_vf3_u003b((&param_423));
        local_23 = _e493;
    } else {
        let _e494 = r_4;
        local_23 = _e494;
    }
    let _e495 = local_23;
    textureStore(T_outT, (bitcast<vec2<i32>>(_e481) - bitcast<vec2<i32>>(_e484.xy)), vec4<f32>(_e495.x, _e495.y, _e495.z, 1f));
    let _e502 = unnamed_3.B_X.hdr;
    if (_e502 > 0.5f) {
        let _e504 = gid;
        let _e507 = unnamed_2.TILE;
        let _e511 = textureLoad(T_hdrInT, (bitcast<vec2<i32>>(_e504) - bitcast<vec2<i32>>(_e507.xy)), 0i);
        h_5 = _e511.xyz;
        let _e513 = b_3;
        param_424 = _e513;
        let _e514 = s2lx_u0028_vf3_u003b((&param_424));
        yb = dot(_e514, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e516 = h_5;
        yh = dot(_e516, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e518 = yb;
        if (_e518 > 0.0001f) {
            let _e520 = yh;
            let _e521 = yb;
            local_24 = clamp((_e520 / _e521), 0.5f, 16f);
        } else {
            local_24 = 1f;
        }
        let _e524 = local_24;
        gain = _e524;
        let _e525 = gid;
        let _e528 = unnamed_2.TILE;
        let _e532 = r_4;
        param_425 = _e532;
        let _e533 = s2lx_u0028_vf3_u003b((&param_425));
        let _e534 = gain;
        let _e535 = (_e533 * _e534);
        textureStore(T_hdrOutT, (bitcast<vec2<i32>>(_e525) - bitcast<vec2<i32>>(_e528.xy)), vec4<f32>(_e535.x, _e535.y, _e535.z, 1f));
    }
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
