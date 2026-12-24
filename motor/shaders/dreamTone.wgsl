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

struct Tablas {
    PAL_HALO: array<vec3<f32>, 6>,
}

@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(13)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(11)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_baseT: texture_2d<f32>;
@group(0) @binding(1)
var T_lv2T: texture_2d<f32>;
@group(0) @binding(2)
var T_lv3aT: texture_2d<f32>;
@group(0) @binding(3)
var T_lv3bT: texture_2d<f32>;
@group(0) @binding(4)
var T_l01T: texture_2d<f32>;
@group(0) @binding(12)
var T_linT: texture_2d<f32>;
@group(0) @binding(5)
var T_streakT: texture_2d<f32>;
@group(0) @binding(6)
var T_g10T: texture_2d<f32>;
@group(0) @binding(7)
var T_g045T: texture_2d<f32>;
@group(0) @binding(8)
var T_g028T: texture_2d<f32>;
@group(0) @binding(9)
var T_g016T: texture_2d<f32>;
@group(0) @binding(10)
var T_g008T: texture_2d<f32>;
@group(1) @binding(15)
var<storage> unnamed_1: Tablas;

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e69 = (*v);
    (*v) = max(_e69, 0f);
    let _e71 = (*v);
    if (_e71 <= 0.0031308f) {
        let _e73 = (*v);
        local = (_e73 * 12.92f);
    } else {
        let _e75 = (*v);
        local = ((1.055f * pow(_e75, 0.41666666f)) - 0.055f);
    }
    let _e79 = local;
    return _e79;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e72 = (*v_1)[0u];
    param = _e72;
    let _e73 = fxL2S1_u0028_f1_u003b((&param));
    let _e75 = (*v_1)[1u];
    param_1 = _e75;
    let _e76 = fxL2S1_u0028_f1_u003b((&param_1));
    let _e78 = (*v_1)[2u];
    param_2 = _e78;
    let _e79 = fxL2S1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e73, _e76, _e79);
}

fn fxPal_u0028_() -> i32 {
    let _e69 = unnamed.B_U.pal;
    return clamp(i32((_e69 + 0.5f)), 0i, 5i);
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s: f32;
    var j: i32;
    var i: i32;
    var w: f32;
    var local_1: f32;

    let _e77 = unnamed.B_U.hasMask;
    if (_e77 < 0.5f) {
        return 0f;
    }
    let _e79 = (*r);
    let _e80 = (*r);
    let _e83 = unnamed.B_U.workW;
    let _e87 = unnamed.B_U.workH;
    d = vec2<f32>(_e79, ((_e80 * _e83) / _e87));
    s = 0f;
    j = -1i;
    loop {
        let _e90 = j;
        if (_e90 <= 1i) {
            i = -1i;
            loop {
                let _e92 = i;
                if (_e92 <= 1i) {
                    let _e94 = i;
                    let _e96 = j;
                    if ((_e94 == 0i) && (_e96 == 0i)) {
                        local_1 = 0.2f;
                    } else {
                        let _e99 = i;
                        let _e101 = j;
                        local_1 = select(0.075f, 0.125f, ((_e99 == 0i) || (_e101 == 0i)));
                    }
                    let _e105 = local_1;
                    w = _e105;
                    let _e106 = w;
                    let _e107 = (*uv);
                    let _e108 = i;
                    let _e110 = j;
                    let _e113 = d;
                    let _e116 = textureSampleLevel(T_maskT, fxLin, (_e107 + (vec2<f32>(f32(_e108), f32(_e110)) * _e113)), 0f);
                    let _e119 = s;
                    s = (_e119 + (_e106 * _e116.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e121 = i;
                    i = (_e121 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e123 = j;
            j = (_e123 + 1i);
        }
    }
    let _e125 = s;
    return clamp(_e125, 0f, 1f);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv_1: vec2<f32>;
    var lv1_: vec3<f32>;
    var lv2_: vec3<f32>;
    var lv3_: vec3<f32>;
    var yLs: f32;
    var param_3: f32;
    var t2_: f32;
    var t3_: f32;
    var b: vec3<f32>;
    var sp: f32;
    var param_4: vec2<f32>;
    var param_5: f32;
    var lk: f32;
    var wide: f32;
    var mid: vec3<f32>;
    var core: f32;
    var cc: f32;
    var k: f32;
    var t: vec3<f32>;
    var param_6: vec3<f32>;
    var phi_210_: bool;

    let _e88 = gl_GlobalInvocationID_1;
    gid = _e88.xy;
    let _e91 = gid[0u];
    let _e92 = textureDimensions(T_outT);
    let _e96 = (_e91 >= bitcast<u32>(vec2<i32>(_e92).x));
    phi_210_ = _e96;
    if !(_e96) {
        let _e99 = gid[1u];
        let _e100 = textureDimensions(T_outT);
        phi_210_ = (_e99 >= bitcast<u32>(vec2<i32>(_e100).y));
    }
    let _e106 = phi_210_;
    if _e106 {
        return;
    }
    let _e107 = gid;
    let _e111 = textureDimensions(T_outT);
    let _e116 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e107) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e111).x)), f32(bitcast<u32>(vec2<i32>(_e116).y))));
    let _e123 = uv_1;
    let _e124 = textureSampleLevel(T_baseT, fxLin, _e123, 0f);
    lv1_ = _e124.xyz;
    let _e126 = uv_1;
    let _e127 = textureSampleLevel(T_lv2T, fxLin, _e126, 0f);
    lv2_ = _e127.xyz;
    let _e129 = uv_1;
    let _e130 = textureSampleLevel(T_lv3aT, fxLin, _e129, 0f);
    let _e133 = uv_1;
    let _e134 = textureSampleLevel(T_lv3bT, fxLin, _e133, 0f);
    lv3_ = ((_e130.xyz * 0.5f) + (_e134.xyz * 0.5f));
    let _e138 = uv_1;
    let _e139 = textureSampleLevel(T_l01T, fxLin, _e138, 0f);
    param_3 = dot(_e139.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e142 = fxL2S1_u0028_f1_u003b((&param_3));
    yLs = clamp(_e142, 0f, 1f);
    let _e144 = yLs;
    t2_ = clamp(((_e144 - 0.12f) / 0.18f), 0f, 1f);
    let _e148 = yLs;
    t3_ = clamp(((_e148 - 0.4f) / 0.22f), 0f, 1f);
    let _e152 = lv1_;
    let _e153 = lv2_;
    let _e154 = t2_;
    b = mix(_e152, _e153, vec3(_e154));
    let _e157 = b;
    let _e158 = lv3_;
    let _e159 = t3_;
    b = mix(_e157, _e158, vec3(_e159));
    let _e162 = uv_1;
    param_4 = _e162;
    param_5 = 0.012f;
    let _e163 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param_4), (&param_5));
    let _e166 = unnamed.B_U.sharp;
    sp = (_e163 * _e166);
    let _e168 = b;
    let _e169 = uv_1;
    let _e170 = textureSampleLevel(T_linT, fxLin, _e169, 0f);
    let _e172 = lv1_;
    let _e175 = sp;
    b = mix(_e168, mix(_e170.xyz, _e172, vec3(0.5f)), vec3(_e175));
    let _e178 = sp;
    lk = (1f - (0.85f * _e178));
    let _e181 = lk;
    let _e183 = uv_1;
    let _e184 = textureSampleLevel(T_streakT, fxLin, _e183, 0f);
    let _e187 = b;
    b = (_e187 + (_e184.xyz * (1.3f * _e181)));
    let _e189 = uv_1;
    let _e190 = textureSampleLevel(T_g10T, fxLin, _e189, 0f);
    wide = _e190.w;
    let _e192 = uv_1;
    let _e193 = textureSampleLevel(T_g045T, fxLin, _e192, 0f);
    let _e195 = uv_1;
    let _e196 = textureSampleLevel(T_g028T, fxLin, _e195, 0f);
    let _e199 = uv_1;
    let _e200 = textureSampleLevel(T_g016T, fxLin, _e199, 0f);
    mid = vec3<f32>(_e193.w, (0.75f * _e196.w), (0.45f * _e200.w));
    let _e204 = uv_1;
    let _e205 = textureSampleLevel(T_g008T, fxLin, _e204, 0f);
    core = _e205.w;
    let _e207 = lk;
    let _e209 = wide;
    let _e211 = fxPal_u0028_();
    let _e214 = unnamed_1.PAL_HALO[_e211];
    let _e216 = mid;
    let _e219 = core;
    let _e224 = b;
    b = (_e224 + ((((_e214 * (1.6f * _e209)) + (_e216 * 0.55f)) + (vec3<f32>(1f, 0.95f, 0.9f) * (0.15f * _e219))) * (0.6f * _e207)));
    let _e226 = b;
    cc = clamp(((dot(_e226, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) - 1f) / 2f), 0f, 1f);
    let _e231 = cc;
    let _e235 = b[0u];
    b[0u] = (_e235 * (1f - (0.08f * _e231)));
    k = 0.55f;
    let _e238 = b;
    let _e239 = b;
    let _e240 = k;
    let _e244 = k;
    t = ((_e238 / (_e239 + vec3(_e240))) * (1f + _e244));
    let _e247 = gid;
    let _e249 = t;
    param_6 = clamp(_e249, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e251 = fxL2S_u0028_vf3_u003b((&param_6));
    let _e252 = clamp(_e251, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    textureStore(T_outT, bitcast<vec2<i32>>(_e247), vec4<f32>(_e252.x, _e252.y, _e252.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
