struct FXU {
    workW: f32,
    workH: f32,
    anchor: f32,
    lowKey: f32,
    strength: f32,
    sil: f32,
    hasMask: f32,
    m0_: f32,
    m1_: f32,
    m2_: f32,
    m3_: f32,
    offX: f32,
    offY: f32,
    outW: f32,
    outH: f32,
    srcW: f32,
    srcH: f32,
    pal: f32,
    yh: f32,
    skyOn: f32,
    ghostY0_: f32,
    ghostY1_: f32,
    hdrGain: f32,
    grainRef: f32,
    grainAmt: f32,
    vig: f32,
    ca: f32,
    kind: f32,
    dstW: f32,
    dstH: f32,
    blurAmt: f32,
    sharp: f32,
    ugAmt: f32,
    ugColor: f32,
    ugSh: f32,
    ugMid: f32,
    ugHi: f32,
    ugLod: f32,
    ugGain: f32,
    ugScale: f32,
    ugAmpL: f32,
    wbR: f32,
    wbG: f32,
    wbB: f32,
    warm0_: f32,
    lift: f32,
    hair: f32,
    sweep: f32,
}

struct BB0_ {
    B_U: FXU,
}

var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(6)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(4)
var T_s12T: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(5)
var T_subT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_skyT: texture_2d<f32>;
@group(0) @binding(3)
var T_s09T: texture_2d<f32>;
@group(0) @binding(2)
var T_s004T: texture_2d<f32>;
@group(0) @binding(7)
var T_farT: texture_2d<f32>;

fn fxLabF_u0028_f1_u003b(t: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e304 = (*t);
    if (_e304 > 0.008856f) {
        let _e306 = (*t);
        local = pow(_e306, 0.33333334f);
    } else {
        let _e308 = (*t);
        local = ((7.787f * _e308) + 0.13793103f);
    }
    let _e311 = local;
    return _e311;
}

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e305 = (*a);
    let _e306 = (*b);
    let _e307 = (*c);
    return select(_e305, _e306, _e307);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e304 = (*a_1);
    let _e305 = (*b_1);
    return (_e304 <= _e305);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e310 = (*c_1);
    lo = (_e310 / vec3(12.92f));
    let _e313 = (*c_1);
    hi = pow(((max(_e313, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e320 = (*c_1);
    param = _e320;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e321 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e322 = hi;
    param_2 = _e322;
    let _e323 = lo;
    param_3 = _e323;
    param_4 = _e321;
    let _e324 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e324;
}

fn fxRgb2Lab_u0028_vf3_u003b(s: ptr<function, vec3<f32>>) -> vec3<f32> {
    var l: vec3<f32>;
    var param_5: vec3<f32>;
    var X: f32;
    var Y: f32;
    var Z: f32;
    var fx: f32;
    var param_6: f32;
    var fy: f32;
    var param_7: f32;
    var fz: f32;
    var param_8: f32;
    var L: f32;
    var local_1: f32;

    let _e316 = (*s);
    param_5 = clamp(_e316, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e318 = fxS2L_u0028_vf3_u003b((&param_5));
    l = _e318;
    let _e320 = l[0u];
    let _e323 = l[1u];
    let _e327 = l[2u];
    X = ((((0.412453f * _e320) + (0.35758f * _e323)) + (0.180423f * _e327)) / 0.950456f);
    let _e332 = l[0u];
    let _e335 = l[1u];
    let _e339 = l[2u];
    Y = (((0.212671f * _e332) + (0.71516f * _e335)) + (0.072169f * _e339));
    let _e343 = l[0u];
    let _e346 = l[1u];
    let _e350 = l[2u];
    Z = ((((0.019334f * _e343) + (0.119193f * _e346)) + (0.950227f * _e350)) / 1.088754f);
    let _e354 = X;
    param_6 = _e354;
    let _e355 = fxLabF_u0028_f1_u003b((&param_6));
    fx = _e355;
    let _e356 = Y;
    param_7 = _e356;
    let _e357 = fxLabF_u0028_f1_u003b((&param_7));
    fy = _e357;
    let _e358 = Z;
    param_8 = _e358;
    let _e359 = fxLabF_u0028_f1_u003b((&param_8));
    fz = _e359;
    let _e360 = Y;
    if (_e360 > 0.008856f) {
        let _e362 = fy;
        local_1 = ((116f * _e362) - 16f);
    } else {
        let _e365 = Y;
        local_1 = (903.3f * _e365);
    }
    let _e367 = local_1;
    L = _e367;
    let _e368 = L;
    let _e369 = fx;
    let _e370 = fy;
    let _e373 = fy;
    let _e374 = fz;
    return vec3<f32>(_e368, (500f * (_e369 - _e370)), (200f * (_e373 - _e374)));
}

fn fxSkyRgb_u0028_i1_u003b_f1_u003b(p: ptr<function, i32>, t_1: ptr<function, f32>) -> vec3<f32> {
    var i: i32;
    var a_2: vec4<f32>;
    var indexable: array<array<vec4<f32>, 8>, 8>;
    var b_2: vec4<f32>;
    var indexable_1: array<array<vec4<f32>, 8>, 8>;

    i = 1i;
    loop {
        let _e309 = i;
        if (_e309 < 8i) {
            let _e311 = (*p);
            let _e312 = i;
            indexable = array<array<vec4<f32>, 8>, 8>(array<vec4<f32>, 8>(vec4<f32>(0f, 226f, 100f, 118f), vec4<f32>(0.35f, 221f, 105f, 122f), vec4<f32>(0.6f, 196f, 116f, 128f), vec4<f32>(1f, 150f, 124f, 140f), vec4<f32>(2f, 150f, 124f, 140f), vec4<f32>(3f, 150f, 124f, 140f), vec4<f32>(4f, 150f, 124f, 140f), vec4<f32>(5f, 150f, 124f, 140f)), array<vec4<f32>, 8>(vec4<f32>(0f, 253f, 130f, 130f), vec4<f32>(0.15f, 250f, 138f, 108f), vec4<f32>(0.3f, 230f, 150f, 66f), vec4<f32>(0.42f, 192f, 154f, 66f), vec4<f32>(0.55f, 128f, 156f, 82f), vec4<f32>(0.68f, 94f, 152f, 98f), vec4<f32>(0.82f, 82f, 142f, 134f), vec4<f32>(1f, 74f, 134f, 162f)), array<vec4<f32>, 8>(vec4<f32>(0f, 250f, 206f, 150f), vec4<f32>(0.16f, 244f, 150f, 112f), vec4<f32>(0.32f, 218f, 98f, 92f), vec4<f32>(0.48f, 150f, 104f, 110f), vec4<f32>(0.64f, 84f, 128f, 130f), vec4<f32>(0.8f, 40f, 112f, 120f), vec4<f32>(1f, 24f, 82f, 100f), vec4<f32>(2f, 24f, 82f, 100f)), array<vec4<f32>, 8>(vec4<f32>(0f, 255f, 184f, 132f), vec4<f32>(0.16f, 250f, 132f, 132f), vec4<f32>(0.32f, 222f, 92f, 146f), vec4<f32>(0.48f, 166f, 84f, 166f), vec4<f32>(0.64f, 112f, 84f, 170f), vec4<f32>(0.8f, 70f, 78f, 156f), vec4<f32>(1f, 44f, 62f, 122f), vec4<f32>(2f, 44f, 62f, 122f)), array<vec4<f32>, 8>(vec4<f32>(0f, 255f, 216f, 116f), vec4<f32>(0.18f, 252f, 166f, 66f), vec4<f32>(0.36f, 236f, 104f, 54f), vec4<f32>(0.54f, 200f, 60f, 64f), vec4<f32>(0.72f, 142f, 44f, 72f), vec4<f32>(0.86f, 104f, 42f, 74f), vec4<f32>(1f, 72f, 38f, 66f), vec4<f32>(2f, 72f, 38f, 66f)), array<vec4<f32>, 8>(vec4<f32>(0f, 252f, 226f, 138f), vec4<f32>(0.18f, 206f, 210f, 104f), vec4<f32>(0.36f, 130f, 188f, 98f), vec4<f32>(0.54f, 66f, 160f, 108f), vec4<f32>(0.72f, 34f, 130f, 116f), vec4<f32>(0.86f, 28f, 104f, 116f), vec4<f32>(1f, 30f, 78f, 102f), vec4<f32>(2f, 30f, 78f, 102f)), array<vec4<f32>, 8>(vec4<f32>(0f, 128f, 226f, 214f), vec4<f32>(0.14f, 170f, 222f, 140f), vec4<f32>(0.28f, 222f, 218f, 84f), vec4<f32>(0.42f, 252f, 182f, 62f), vec4<f32>(0.56f, 242f, 116f, 50f), vec4<f32>(0.7f, 206f, 66f, 62f), vec4<f32>(0.85f, 142f, 54f, 98f), vec4<f32>(1f, 84f, 54f, 116f)), array<vec4<f32>, 8>(vec4<f32>(0f, 255f, 176f, 180f), vec4<f32>(0.2f, 255f, 202f, 160f), vec4<f32>(0.4f, 244f, 230f, 176f), vec4<f32>(0.6f, 184f, 220f, 186f), vec4<f32>(0.8f, 156f, 204f, 220f), vec4<f32>(1f, 172f, 170f, 216f), vec4<f32>(2f, 172f, 170f, 216f), vec4<f32>(3f, 172f, 170f, 216f)));
            let _e316 = indexable[_e311][(_e312 - 1i)];
            a_2 = _e316;
            let _e317 = (*p);
            let _e318 = i;
            indexable_1 = array<array<vec4<f32>, 8>, 8>(array<vec4<f32>, 8>(vec4<f32>(0f, 226f, 100f, 118f), vec4<f32>(0.35f, 221f, 105f, 122f), vec4<f32>(0.6f, 196f, 116f, 128f), vec4<f32>(1f, 150f, 124f, 140f), vec4<f32>(2f, 150f, 124f, 140f), vec4<f32>(3f, 150f, 124f, 140f), vec4<f32>(4f, 150f, 124f, 140f), vec4<f32>(5f, 150f, 124f, 140f)), array<vec4<f32>, 8>(vec4<f32>(0f, 253f, 130f, 130f), vec4<f32>(0.15f, 250f, 138f, 108f), vec4<f32>(0.3f, 230f, 150f, 66f), vec4<f32>(0.42f, 192f, 154f, 66f), vec4<f32>(0.55f, 128f, 156f, 82f), vec4<f32>(0.68f, 94f, 152f, 98f), vec4<f32>(0.82f, 82f, 142f, 134f), vec4<f32>(1f, 74f, 134f, 162f)), array<vec4<f32>, 8>(vec4<f32>(0f, 250f, 206f, 150f), vec4<f32>(0.16f, 244f, 150f, 112f), vec4<f32>(0.32f, 218f, 98f, 92f), vec4<f32>(0.48f, 150f, 104f, 110f), vec4<f32>(0.64f, 84f, 128f, 130f), vec4<f32>(0.8f, 40f, 112f, 120f), vec4<f32>(1f, 24f, 82f, 100f), vec4<f32>(2f, 24f, 82f, 100f)), array<vec4<f32>, 8>(vec4<f32>(0f, 255f, 184f, 132f), vec4<f32>(0.16f, 250f, 132f, 132f), vec4<f32>(0.32f, 222f, 92f, 146f), vec4<f32>(0.48f, 166f, 84f, 166f), vec4<f32>(0.64f, 112f, 84f, 170f), vec4<f32>(0.8f, 70f, 78f, 156f), vec4<f32>(1f, 44f, 62f, 122f), vec4<f32>(2f, 44f, 62f, 122f)), array<vec4<f32>, 8>(vec4<f32>(0f, 255f, 216f, 116f), vec4<f32>(0.18f, 252f, 166f, 66f), vec4<f32>(0.36f, 236f, 104f, 54f), vec4<f32>(0.54f, 200f, 60f, 64f), vec4<f32>(0.72f, 142f, 44f, 72f), vec4<f32>(0.86f, 104f, 42f, 74f), vec4<f32>(1f, 72f, 38f, 66f), vec4<f32>(2f, 72f, 38f, 66f)), array<vec4<f32>, 8>(vec4<f32>(0f, 252f, 226f, 138f), vec4<f32>(0.18f, 206f, 210f, 104f), vec4<f32>(0.36f, 130f, 188f, 98f), vec4<f32>(0.54f, 66f, 160f, 108f), vec4<f32>(0.72f, 34f, 130f, 116f), vec4<f32>(0.86f, 28f, 104f, 116f), vec4<f32>(1f, 30f, 78f, 102f), vec4<f32>(2f, 30f, 78f, 102f)), array<vec4<f32>, 8>(vec4<f32>(0f, 128f, 226f, 214f), vec4<f32>(0.14f, 170f, 222f, 140f), vec4<f32>(0.28f, 222f, 218f, 84f), vec4<f32>(0.42f, 252f, 182f, 62f), vec4<f32>(0.56f, 242f, 116f, 50f), vec4<f32>(0.7f, 206f, 66f, 62f), vec4<f32>(0.85f, 142f, 54f, 98f), vec4<f32>(1f, 84f, 54f, 116f)), array<vec4<f32>, 8>(vec4<f32>(0f, 255f, 176f, 180f), vec4<f32>(0.2f, 255f, 202f, 160f), vec4<f32>(0.4f, 244f, 230f, 176f), vec4<f32>(0.6f, 184f, 220f, 186f), vec4<f32>(0.8f, 156f, 204f, 220f), vec4<f32>(1f, 172f, 170f, 216f), vec4<f32>(2f, 172f, 170f, 216f), vec4<f32>(3f, 172f, 170f, 216f)));
            let _e321 = indexable_1[_e317][_e318];
            b_2 = _e321;
            let _e322 = (*t_1);
            let _e324 = b_2[0u];
            let _e326 = i;
            if ((_e322 <= _e324) || (_e326 == 7i)) {
                let _e329 = a_2;
                let _e331 = b_2;
                let _e333 = (*t_1);
                let _e335 = a_2[0u];
                let _e338 = b_2[0u];
                let _e340 = a_2[0u];
                return (mix(_e329.yzw, _e331.yzw, vec3(clamp(((_e333 - _e335) / max((_e338 - _e340), 0.0001f)), 0f, 1f))) / vec3(255f));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e349 = i;
            i = (_e349 + 1i);
        }
    }
    return vec3<f32>(0.5f, 0.5f, 0.5f);
}

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local_2: f32;

    let _e304 = (*v);
    (*v) = max(_e304, 0f);
    let _e306 = (*v);
    if (_e306 <= 0.0031308f) {
        let _e308 = (*v);
        local_2 = (_e308 * 12.92f);
    } else {
        let _e310 = (*v);
        local_2 = ((1.055f * pow(_e310, 0.41666666f)) - 0.055f);
    }
    let _e314 = local_2;
    return _e314;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;

    let _e307 = (*v_1)[0u];
    param_9 = _e307;
    let _e308 = fxL2S1_u0028_f1_u003b((&param_9));
    let _e310 = (*v_1)[1u];
    param_10 = _e310;
    let _e311 = fxL2S1_u0028_f1_u003b((&param_10));
    let _e313 = (*v_1)[2u];
    param_11 = _e313;
    let _e314 = fxL2S1_u0028_f1_u003b((&param_11));
    return vec3<f32>(_e308, _e311, _e314);
}

fn fxLabFi_u0028_f1_u003b(t_2: ptr<function, f32>) -> f32 {
    var local_3: f32;

    let _e304 = (*t_2);
    if (_e304 > 0.206893f) {
        let _e306 = (*t_2);
        let _e307 = (*t_2);
        let _e309 = (*t_2);
        local_3 = ((_e306 * _e307) * _e309);
    } else {
        let _e311 = (*t_2);
        local_3 = ((_e311 - 0.13793103f) / 7.787f);
    }
    let _e314 = local_3;
    return _e314;
}

fn fxLab2Rgb_u0028_vf3_u003b(lab: ptr<function, vec3<f32>>) -> vec3<f32> {
    var fy_1: f32;
    var fx_1: f32;
    var fz_1: f32;
    var X_1: f32;
    var param_12: f32;
    var Y_1: f32;
    var local_4: f32;
    var Z_1: f32;
    var param_13: f32;
    var l_1: vec3<f32>;
    var param_14: vec3<f32>;

    let _e315 = (*lab)[0u];
    fy_1 = ((_e315 + 16f) / 116f);
    let _e318 = fy_1;
    let _e320 = (*lab)[1u];
    fx_1 = (_e318 + (_e320 / 500f));
    let _e323 = fy_1;
    let _e325 = (*lab)[2u];
    fz_1 = (_e323 - (_e325 / 200f));
    let _e328 = fx_1;
    param_12 = _e328;
    let _e329 = fxLabFi_u0028_f1_u003b((&param_12));
    X_1 = (_e329 * 0.950456f);
    let _e332 = (*lab)[0u];
    if (_e332 > 7.9996f) {
        let _e334 = fy_1;
        let _e335 = fy_1;
        let _e337 = fy_1;
        local_4 = ((_e334 * _e335) * _e337);
    } else {
        let _e340 = (*lab)[0u];
        local_4 = (_e340 / 903.3f);
    }
    let _e342 = local_4;
    Y_1 = _e342;
    let _e343 = fz_1;
    param_13 = _e343;
    let _e344 = fxLabFi_u0028_f1_u003b((&param_13));
    Z_1 = (_e344 * 1.088754f);
    let _e346 = X_1;
    let _e348 = Y_1;
    let _e351 = Z_1;
    let _e354 = X_1;
    let _e356 = Y_1;
    let _e359 = Z_1;
    let _e362 = X_1;
    let _e364 = Y_1;
    let _e367 = Z_1;
    l_1 = vec3<f32>((((3.240479f * _e346) - (1.53715f * _e348)) - (0.498535f * _e351)), (((-0.969256f * _e354) + (1.875992f * _e356)) + (0.041556f * _e359)), (((0.055648f * _e362) - (0.204043f * _e364)) + (1.057311f * _e367)));
    let _e371 = l_1;
    param_14 = _e371;
    let _e372 = fxL2S_u0028_vf3_u003b((&param_14));
    return clamp(_e372, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn fxInterp_3_u0028_f1_u003b_i1_u003b(x: ptr<function, f32>, n: ptr<function, i32>) -> f32 {
    var i_1: i32;
    var indexable_2: array<f32, 5>;
    var t_3: f32;
    var indexable_3: array<f32, 5>;
    var indexable_4: array<f32, 5>;
    var indexable_5: array<f32, 5>;
    var indexable_6: array<f32, 5>;
    var indexable_7: array<f32, 5>;
    var indexable_8: array<f32, 5>;

    let _e313 = (*x);
    if (_e313 <= 0f) {
        return 3f;
    }
    i_1 = 1i;
    loop {
        let _e315 = i_1;
        let _e316 = (*n);
        if (_e315 < _e316) {
            let _e318 = (*x);
            let _e319 = i_1;
            indexable_2 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
            let _e321 = indexable_2[_e319];
            if (_e318 <= _e321) {
                let _e323 = (*x);
                let _e324 = i_1;
                indexable_3 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
                let _e327 = indexable_3[(_e324 - 1i)];
                let _e329 = i_1;
                indexable_4 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
                let _e331 = indexable_4[_e329];
                let _e332 = i_1;
                indexable_5 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
                let _e335 = indexable_5[(_e332 - 1i)];
                t_3 = ((_e323 - _e327) / max((_e331 - _e335), 0.000001f));
                let _e339 = i_1;
                indexable_6 = array<f32, 5>(3f, 10f, 16f, 24f, 16f);
                let _e342 = indexable_6[(_e339 - 1i)];
                let _e343 = i_1;
                indexable_7 = array<f32, 5>(3f, 10f, 16f, 24f, 16f);
                let _e345 = indexable_7[_e343];
                let _e346 = t_3;
                return mix(_e342, _e345, _e346);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e348 = i_1;
            i_1 = (_e348 + 1i);
        }
    }
    let _e350 = (*n);
    indexable_8 = array<f32, 5>(3f, 10f, 16f, 24f, 16f);
    let _e353 = indexable_8[(_e350 - 1i)];
    return _e353;
}

fn fxInterp_2_u0028_f1_u003b_i1_u003b(x_1: ptr<function, f32>, n_1: ptr<function, i32>) -> f32 {
    var i_2: i32;
    var indexable_9: array<f32, 5>;
    var t_4: f32;
    var indexable_10: array<f32, 5>;
    var indexable_11: array<f32, 5>;
    var indexable_12: array<f32, 5>;
    var indexable_13: array<f32, 5>;
    var indexable_14: array<f32, 5>;
    var indexable_15: array<f32, 5>;

    let _e313 = (*x_1);
    if (_e313 <= 0f) {
        return 1.5f;
    }
    i_2 = 1i;
    loop {
        let _e315 = i_2;
        let _e316 = (*n_1);
        if (_e315 < _e316) {
            let _e318 = (*x_1);
            let _e319 = i_2;
            indexable_9 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
            let _e321 = indexable_9[_e319];
            if (_e318 <= _e321) {
                let _e323 = (*x_1);
                let _e324 = i_2;
                indexable_10 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
                let _e327 = indexable_10[(_e324 - 1i)];
                let _e329 = i_2;
                indexable_11 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
                let _e331 = indexable_11[_e329];
                let _e332 = i_2;
                indexable_12 = array<f32, 5>(0f, 30f, 60f, 80f, 100f);
                let _e335 = indexable_12[(_e332 - 1i)];
                t_4 = ((_e323 - _e327) / max((_e331 - _e335), 0.000001f));
                let _e339 = i_2;
                indexable_13 = array<f32, 5>(1.5f, 4f, 4f, 3f, 1f);
                let _e342 = indexable_13[(_e339 - 1i)];
                let _e343 = i_2;
                indexable_14 = array<f32, 5>(1.5f, 4f, 4f, 3f, 1f);
                let _e345 = indexable_14[_e343];
                let _e346 = t_4;
                return mix(_e342, _e345, _e346);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e348 = i_2;
            i_2 = (_e348 + 1i);
        }
    }
    let _e350 = (*n_1);
    indexable_15 = array<f32, 5>(1.5f, 4f, 4f, 3f, 1f);
    let _e353 = indexable_15[(_e350 - 1i)];
    return _e353;
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_3: ptr<function, f32>, b_3: ptr<function, f32>, x_2: ptr<function, f32>) -> f32 {
    var t_5: f32;

    let _e306 = (*x_2);
    let _e307 = (*a_3);
    let _e309 = (*b_3);
    let _e310 = (*a_3);
    t_5 = clamp(((_e306 - _e307) / (_e309 - _e310)), 0f, 1f);
    let _e314 = t_5;
    let _e315 = t_5;
    let _e317 = t_5;
    return ((_e314 * _e315) * (3f - (2f * _e317)));
}

fn fxInterp_1_u0028_f1_u003b_i1_u003b(x_3: ptr<function, f32>, n_2: ptr<function, i32>) -> f32 {
    var i_3: i32;
    var indexable_16: array<f32, 11>;
    var t_6: f32;
    var indexable_17: array<f32, 11>;
    var indexable_18: array<f32, 11>;
    var indexable_19: array<f32, 11>;
    var indexable_20: array<f32, 11>;
    var indexable_21: array<f32, 11>;
    var indexable_22: array<f32, 11>;

    let _e313 = (*x_3);
    if (_e313 <= 0f) {
        return 4f;
    }
    i_3 = 1i;
    loop {
        let _e315 = i_3;
        let _e316 = (*n_2);
        if (_e315 < _e316) {
            let _e318 = (*x_3);
            let _e319 = i_3;
            indexable_16 = array<f32, 11>(0f, 10f, 20f, 30f, 40f, 50f, 60f, 70f, 80f, 90f, 100f);
            let _e321 = indexable_16[_e319];
            if (_e318 <= _e321) {
                let _e323 = (*x_3);
                let _e324 = i_3;
                indexable_17 = array<f32, 11>(0f, 10f, 20f, 30f, 40f, 50f, 60f, 70f, 80f, 90f, 100f);
                let _e327 = indexable_17[(_e324 - 1i)];
                let _e329 = i_3;
                indexable_18 = array<f32, 11>(0f, 10f, 20f, 30f, 40f, 50f, 60f, 70f, 80f, 90f, 100f);
                let _e331 = indexable_18[_e329];
                let _e332 = i_3;
                indexable_19 = array<f32, 11>(0f, 10f, 20f, 30f, 40f, 50f, 60f, 70f, 80f, 90f, 100f);
                let _e335 = indexable_19[(_e332 - 1i)];
                t_6 = ((_e323 - _e327) / max((_e331 - _e335), 0.000001f));
                let _e339 = i_3;
                indexable_20 = array<f32, 11>(4f, 6f, 10f, 24f, 36f, 54f, 68f, 76f, 72f, 55f, 22f);
                let _e342 = indexable_20[(_e339 - 1i)];
                let _e343 = i_3;
                indexable_21 = array<f32, 11>(4f, 6f, 10f, 24f, 36f, 54f, 68f, 76f, 72f, 55f, 22f);
                let _e345 = indexable_21[_e343];
                let _e346 = t_6;
                return mix(_e342, _e345, _e346);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e348 = i_3;
            i_3 = (_e348 + 1i);
        }
    }
    let _e350 = (*n_2);
    indexable_22 = array<f32, 11>(4f, 6f, 10f, 24f, 36f, 54f, 68f, 76f, 72f, 55f, 22f);
    let _e353 = indexable_22[(_e350 - 1i)];
    return _e353;
}

fn fxInterp_u0028_f1_u003b_i1_u003b(x_4: ptr<function, f32>, n_3: ptr<function, i32>) -> f32 {
    var i_4: i32;
    var indexable_23: array<f32, 12>;
    var t_7: f32;
    var indexable_24: array<f32, 12>;
    var indexable_25: array<f32, 12>;
    var indexable_26: array<f32, 12>;
    var indexable_27: array<f32, 12>;
    var indexable_28: array<f32, 12>;
    var indexable_29: array<f32, 12>;

    let _e313 = (*x_4);
    if (_e313 <= 0f) {
        return 16f;
    }
    i_4 = 1i;
    loop {
        let _e315 = i_4;
        let _e316 = (*n_3);
        if (_e315 < _e316) {
            let _e318 = (*x_4);
            let _e319 = i_4;
            indexable_23 = array<f32, 12>(0f, 30f, 60f, 90f, 120f, 160f, 200f, 240f, 270f, 300f, 330f, 360f);
            let _e321 = indexable_23[_e319];
            if (_e318 <= _e321) {
                let _e323 = (*x_4);
                let _e324 = i_4;
                indexable_24 = array<f32, 12>(0f, 30f, 60f, 90f, 120f, 160f, 200f, 240f, 270f, 300f, 330f, 360f);
                let _e327 = indexable_24[(_e324 - 1i)];
                let _e329 = i_4;
                indexable_25 = array<f32, 12>(0f, 30f, 60f, 90f, 120f, 160f, 200f, 240f, 270f, 300f, 330f, 360f);
                let _e331 = indexable_25[_e329];
                let _e332 = i_4;
                indexable_26 = array<f32, 12>(0f, 30f, 60f, 90f, 120f, 160f, 200f, 240f, 270f, 300f, 330f, 360f);
                let _e335 = indexable_26[(_e332 - 1i)];
                t_7 = ((_e323 - _e327) / max((_e331 - _e335), 0.000001f));
                let _e339 = i_4;
                indexable_27 = array<f32, 12>(16f, 34f, 58f, 84f, 122f, 150f, 205f, 226f, 240f, 330f, 366f, 376f);
                let _e342 = indexable_27[(_e339 - 1i)];
                let _e343 = i_4;
                indexable_28 = array<f32, 12>(16f, 34f, 58f, 84f, 122f, 150f, 205f, 226f, 240f, 330f, 366f, 376f);
                let _e345 = indexable_28[_e343];
                let _e346 = t_7;
                return mix(_e342, _e345, _e346);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e348 = i_4;
            i_4 = (_e348 + 1i);
        }
    }
    let _e350 = (*n_3);
    indexable_29 = array<f32, 12>(16f, 34f, 58f, 84f, 122f, 150f, 205f, 226f, 240f, 330f, 366f, 376f);
    let _e353 = indexable_29[(_e350 - 1i)];
    return _e353;
}

fn fmod_u0028_f1_u003b_f1_u003b(a_4: ptr<function, f32>, b_4: ptr<function, f32>) -> f32 {
    let _e304 = (*a_4);
    let _e305 = (*b_4);
    let _e306 = (*a_4);
    let _e307 = (*b_4);
    return (_e304 - (_e305 * trunc((_e306 / _e307))));
}

fn impInkLab_u0028_vf3_u003b_f1_u003b(s_1: ptr<function, vec3<f32>>, near: ptr<function, f32>) -> vec3<f32> {
    var lab_1: vec3<f32>;
    var param_15: vec3<f32>;
    var C: f32;
    var L_1: f32;
    var H: f32;
    var local_5: f32;
    var param_16: f32;
    var param_17: f32;
    var d: f32;
    var param_18: f32;
    var param_19: i32;
    var param_20: f32;
    var param_21: f32;
    var Hn: f32;
    var cm: f32;
    var param_22: f32;
    var param_23: i32;
    var Cn: f32;
    var param_24: f32;
    var param_25: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var param_29: f32;
    var neu: f32;
    var cool: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;
    var param_34: f32;
    var param_35: f32;
    var a_5: f32;
    var param_36: f32;
    var param_37: i32;
    var b_5: f32;
    var param_38: f32;
    var param_39: i32;

    let _e342 = (*s_1);
    param_15 = _e342;
    let _e343 = fxRgb2Lab_u0028_vf3_u003b((&param_15));
    lab_1 = _e343;
    let _e344 = lab_1;
    C = length(_e344.yz);
    let _e348 = lab_1[0u];
    L_1 = _e348;
    let _e349 = C;
    if (_e349 > 0.001f) {
        let _e352 = lab_1[2u];
        let _e354 = lab_1[1u];
        param_16 = ((atan2(_e352, _e354) * 57.29578f) + 360f);
        param_17 = 360f;
        let _e358 = fmod_u0028_f1_u003b_f1_u003b((&param_16), (&param_17));
        local_5 = _e358;
    } else {
        local_5 = 0f;
    }
    let _e359 = local_5;
    H = _e359;
    let _e360 = H;
    param_18 = _e360;
    param_19 = 12i;
    let _e361 = fxInterp_u0028_f1_u003b_i1_u003b((&param_18), (&param_19));
    let _e362 = H;
    param_20 = ((_e361 - _e362) + 540f);
    param_21 = 360f;
    let _e365 = fmod_u0028_f1_u003b_f1_u003b((&param_20), (&param_21));
    d = (_e365 - 180f);
    let _e367 = H;
    let _e368 = d;
    Hn = ((_e367 + (0.85f * _e368)) * 0.01745329f);
    let _e372 = L_1;
    param_22 = _e372;
    param_23 = 11i;
    let _e373 = fxInterp_1_u0028_f1_u003b_i1_u003b((&param_22), (&param_23));
    cm = _e373;
    let _e374 = cm;
    let _e375 = C;
    let _e377 = cm;
    Cn = (_e374 * tanh(min(((_e375 * 2.2f) / max(_e377, 0.001f)), 9f)));
    param_24 = 255f;
    param_25 = 280f;
    let _e383 = H;
    param_26 = _e383;
    let _e384 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_24), (&param_25), (&param_26));
    param_27 = 290f;
    param_28 = 318f;
    let _e386 = H;
    param_29 = _e386;
    let _e387 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_27), (&param_28), (&param_29));
    let _e391 = Cn;
    Cn = (_e391 * (1f - ((0.5f * _e384) * (1f - _e387))));
    let _e393 = C;
    neu = clamp((1f - (_e393 / 14f)), 0f, 1f);
    let _e397 = (*near);
    param_30 = 12f;
    param_31 = 30f;
    let _e398 = L_1;
    param_32 = _e398;
    let _e399 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_30), (&param_31), (&param_32));
    param_33 = 58f;
    param_34 = 82f;
    let _e401 = L_1;
    param_35 = _e401;
    let _e402 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_33), (&param_34), (&param_35));
    cool = ((_e397 * _e399) * (1f - _e402));
    let _e405 = Cn;
    let _e406 = Hn;
    let _e409 = neu;
    let _e410 = L_1;
    param_36 = _e410;
    param_37 = 5i;
    let _e411 = fxInterp_2_u0028_f1_u003b_i1_u003b((&param_36), (&param_37));
    let _e412 = cool;
    let _e415 = cool;
    a_5 = ((_e405 * cos(_e406)) + (_e409 * ((_e411 * (1f - _e412)) - (11f * _e415))));
    let _e420 = Cn;
    let _e421 = Hn;
    let _e424 = neu;
    let _e425 = L_1;
    param_38 = _e425;
    param_39 = 5i;
    let _e426 = fxInterp_3_u0028_f1_u003b_i1_u003b((&param_38), (&param_39));
    let _e427 = cool;
    let _e430 = cool;
    b_5 = ((_e420 * sin(_e421)) + (_e424 * ((_e426 * (1f - _e427)) - (12f * _e430))));
    let _e435 = L_1;
    let _e436 = a_5;
    let _e437 = b_5;
    return vec3<f32>(_e435, _e436, _e437);
}

fn fxClean1_u0028_f1_u003b(v_2: ptr<function, f32>) -> f32 {
    var b_6: u32;
    var phi_138_: bool;

    let _e304 = (*v_2);
    b_6 = bitcast<u32>(_e304);
    let _e306 = b_6;
    if ((_e306 & 2139095040u) != 2139095040u) {
        let _e309 = (*v_2);
        return _e309;
    }
    let _e310 = b_6;
    let _e312 = ((_e310 & 8388607u) == 0u);
    phi_138_ = _e312;
    if _e312 {
        let _e313 = b_6;
        phi_138_ = ((_e313 >> u32(31i)) == 0u);
    }
    let _e318 = phi_138_;
    return select(0f, 1f, _e318);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;

    let _e307 = (*c_2)[0u];
    param_40 = _e307;
    let _e308 = fxClean1_u0028_f1_u003b((&param_40));
    let _e310 = (*c_2)[1u];
    param_41 = _e310;
    let _e311 = fxClean1_u0028_f1_u003b((&param_41));
    let _e313 = (*c_2)[2u];
    param_42 = _e313;
    let _e314 = fxClean1_u0028_f1_u003b((&param_42));
    return vec3<f32>(_e308, _e311, _e314);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var x_5: vec3<f32>;
    var param_43: vec3<f32>;
    var s_2: vec3<f32>;
    var param_44: vec3<f32>;
    var near_1: f32;
    var local_6: f32;
    var lab_2: vec3<f32>;
    var param_45: vec3<f32>;
    var param_46: f32;
    var sub: vec3<f32>;
    var param_47: vec3<f32>;
    var param_48: f32;
    var param_49: vec3<f32>;
    var param_50: vec3<f32>;
    var param_51: vec3<f32>;
    var param_52: vec3<f32>;
    var param_53: vec3<f32>;
    var param_54: vec3<f32>;
    var ws: f32;
    var t_8: f32;
    var g: vec3<f32>;
    var param_55: i32;
    var param_56: f32;
    var param_57: vec3<f32>;
    var q: vec4<f32>;
    var rel: f32;
    var local_7: f32;
    var param_58: vec3<f32>;
    var param_59: vec3<f32>;
    var param_60: vec3<f32>;
    var phi_1185_: bool;

    let _e334 = gl_GlobalInvocationID_1;
    gid = _e334.xy;
    let _e337 = gid[0u];
    let _e338 = textureDimensions(T_outT);
    let _e342 = (_e337 >= bitcast<u32>(vec2<i32>(_e338).x));
    phi_1185_ = _e342;
    if !(_e342) {
        let _e345 = gid[1u];
        let _e346 = textureDimensions(T_outT);
        phi_1185_ = (_e345 >= bitcast<u32>(vec2<i32>(_e346).y));
    }
    let _e352 = phi_1185_;
    if _e352 {
        return;
    }
    let _e353 = gid;
    let _e357 = textureDimensions(T_outT);
    let _e362 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e353) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e357).x)), f32(bitcast<u32>(vec2<i32>(_e362).y))));
    let _e369 = gid;
    let _e371 = textureLoad(T_linT, bitcast<vec2<i32>>(_e369), 0i);
    param_43 = _e371.xyz;
    let _e373 = fxClean_u0028_vf3_u003b((&param_43));
    x_5 = max(_e373, vec3<f32>(0f, 0f, 0f));
    let _e375 = x_5;
    let _e376 = x_5;
    param_44 = clamp(((_e375 / (_e376 + vec3(0.62f))) * 1.62f), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e382 = fxL2S_u0028_vf3_u003b((&param_44));
    s_2 = _e382;
    let _e385 = unnamed.B_U.skyOn;
    if (_e385 > 0.5f) {
        let _e387 = uv;
        let _e388 = textureSampleLevel(T_s12T, fxLin, _e387, 0f);
        local_6 = clamp((_e388.x * 2.2f), 0f, 1f);
    } else {
        local_6 = 0.35f;
    }
    let _e392 = local_6;
    near_1 = _e392;
    let _e393 = s_2;
    param_45 = _e393;
    let _e394 = near_1;
    param_46 = _e394;
    let _e395 = impInkLab_u0028_vf3_u003b_f1_u003b((&param_45), (&param_46));
    lab_2 = _e395;
    let _e396 = s_2;
    param_47 = _e396;
    param_48 = 0f;
    let _e397 = impInkLab_u0028_vf3_u003b_f1_u003b((&param_47), (&param_48));
    param_49 = _e397;
    let _e398 = fxLab2Rgb_u0028_vf3_u003b((&param_49));
    param_50 = _e398;
    let _e399 = fxClean_u0028_vf3_u003b((&param_50));
    param_51 = _e399;
    let _e400 = fxS2L_u0028_vf3_u003b((&param_51));
    sub = _e400;
    let _e401 = gid;
    let _e403 = sub;
    textureStore(T_subT, bitcast<vec2<i32>>(_e401), vec4<f32>(_e403.x, _e403.y, _e403.z, 1f));
    let _e410 = unnamed.B_U.skyOn;
    if (_e410 < 0.5f) {
        let _e412 = gid;
        let _e414 = lab_2;
        param_52 = _e414;
        let _e415 = fxLab2Rgb_u0028_vf3_u003b((&param_52));
        param_53 = _e415;
        let _e416 = fxClean_u0028_vf3_u003b((&param_53));
        param_54 = _e416;
        let _e417 = fxS2L_u0028_vf3_u003b((&param_54));
        textureStore(T_outT, bitcast<vec2<i32>>(_e412), vec4<f32>(_e417.x, _e417.y, _e417.z, 1f));
        return;
    }
    let _e422 = uv;
    let _e423 = textureSampleLevel(T_skyT, fxLin, _e422, 0f);
    ws = clamp(_e423.x, 0f, 1f);
    let _e428 = unnamed.B_U.yh;
    let _e430 = uv[1u];
    let _e434 = unnamed.B_U.yh;
    t_8 = clamp(((_e428 - _e430) / max(_e434, 0.001f)), 0f, 1f);
    let _e440 = unnamed.B_U.pal;
    param_55 = clamp(i32((_e440 + 0.5f)), 0i, 7i);
    let _e444 = t_8;
    param_56 = _e444;
    let _e445 = fxSkyRgb_u0028_i1_u003b_f1_u003b((&param_55), (&param_56));
    param_57 = _e445;
    let _e446 = fxRgb2Lab_u0028_vf3_u003b((&param_57));
    g = _e446;
    let _e447 = uv;
    let _e448 = textureSampleLevel(T_s09T, fxLin, _e447, 0f);
    q = _e448;
    let _e449 = uv;
    let _e450 = textureSampleLevel(T_s004T, fxLin, _e449, 0f);
    let _e453 = q[1u];
    let _e455 = q[0u];
    rel = (0.62f * clamp((_e450.z - (_e453 / max(_e455, 0.001f))), -20f, 20f));
    let _e461 = rel;
    if (_e461 > 0f) {
        let _e463 = rel;
        let _e464 = uv;
        let _e465 = textureSampleLevel(T_farT, fxLin, _e464, 0f);
        local_7 = (_e463 * _e465.z);
    } else {
        let _e468 = rel;
        local_7 = _e468;
    }
    let _e469 = local_7;
    let _e471 = g[0u];
    g[0u] = (_e471 + _e469);
    let _e474 = gid;
    let _e476 = lab_2;
    let _e477 = g;
    let _e478 = ws;
    param_58 = mix(_e476, _e477, vec3(_e478));
    let _e481 = fxLab2Rgb_u0028_vf3_u003b((&param_58));
    param_59 = _e481;
    let _e482 = fxClean_u0028_vf3_u003b((&param_59));
    param_60 = _e482;
    let _e483 = fxS2L_u0028_vf3_u003b((&param_60));
    textureStore(T_outT, bitcast<vec2<i32>>(_e474), vec4<f32>(_e483.x, _e483.y, _e483.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
