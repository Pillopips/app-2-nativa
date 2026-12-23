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

@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(4)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(5)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(6)
var T_ownT: texture_2d<f32>;
@group(0) @binding(1)
var T_subT: texture_2d<f32>;
@group(0) @binding(0)
var T_moveT: texture_2d<f32>;
@group(0) @binding(2)
var T_h1T: texture_2d<f32>;
@group(0) @binding(3)
var T_h2T: texture_2d<f32>;
@group(0) @binding(7)
var T_skyT: texture_2d<f32>;
@group(0) @binding(8)
var T_s022T: texture_2d<f32>;
@group(0) @binding(9)
var T_s006T: texture_2d<f32>;

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b: u32;
    var phi_177_: bool;

    let _e74 = (*v);
    b = bitcast<u32>(_e74);
    let _e76 = b;
    if ((_e76 & 2139095040u) != 2139095040u) {
        let _e79 = (*v);
        return _e79;
    }
    let _e80 = b;
    let _e82 = ((_e80 & 8388607u) == 0u);
    phi_177_ = _e82;
    if _e82 {
        let _e83 = b;
        phi_177_ = ((_e83 >> u32(31i)) == 0u);
    }
    let _e88 = phi_177_;
    return select(0f, 1f, _e88);
}

fn fxClean_u0028_vf3_u003b(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e77 = (*c)[0u];
    param = _e77;
    let _e78 = fxClean1_u0028_f1_u003b((&param));
    let _e80 = (*c)[1u];
    param_1 = _e80;
    let _e81 = fxClean1_u0028_f1_u003b((&param_1));
    let _e83 = (*c)[2u];
    param_2 = _e83;
    let _e84 = fxClean1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e78, _e81, _e84);
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e76 = (*x);
    let _e77 = (*a);
    let _e79 = (*b_1);
    let _e80 = (*a);
    t = clamp(((_e76 - _e77) / (_e79 - _e80)), 0f, 1f);
    let _e84 = t;
    let _e85 = t;
    let _e87 = t;
    return ((_e84 * _e85) * (3f - (2f * _e87)));
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s: f32;
    var j: i32;
    var i: i32;
    var w: f32;
    var local: f32;

    let _e82 = unnamed.B_U.hasMask;
    if (_e82 < 0.5f) {
        return 0f;
    }
    let _e84 = (*r);
    let _e85 = (*r);
    let _e88 = unnamed.B_U.workW;
    let _e92 = unnamed.B_U.workH;
    d = vec2<f32>(_e84, ((_e85 * _e88) / _e92));
    s = 0f;
    j = -1i;
    loop {
        let _e95 = j;
        if (_e95 <= 1i) {
            i = -1i;
            loop {
                let _e97 = i;
                if (_e97 <= 1i) {
                    let _e99 = i;
                    let _e101 = j;
                    if ((_e99 == 0i) && (_e101 == 0i)) {
                        local = 0.2f;
                    } else {
                        let _e104 = i;
                        let _e106 = j;
                        local = select(0.075f, 0.125f, ((_e104 == 0i) || (_e106 == 0i)));
                    }
                    let _e110 = local;
                    w = _e110;
                    let _e111 = w;
                    let _e112 = (*uv);
                    let _e113 = i;
                    let _e115 = j;
                    let _e118 = d;
                    let _e121 = textureSampleLevel(T_maskT, fxLin, (_e112 + (vec2<f32>(f32(_e113), f32(_e115)) * _e118)), 0f);
                    let _e124 = s;
                    s = (_e124 + (_e111 * _e121.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e126 = i;
                    i = (_e126 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e128 = j;
            j = (_e128 + 1i);
        }
    }
    let _e130 = s;
    return clamp(_e130, 0f, 1f);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv_1: vec2<f32>;
    var m0_: f32;
    var param_3: vec2<f32>;
    var param_4: f32;
    var sp: f32;
    var ow: vec4<f32>;
    var sub: vec3<f32>;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var o: vec3<f32>;
    var mo: vec4<f32>;
    var wd: vec4<f32>;
    var a_1: f32;
    var hal: f32;
    var rel: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: vec3<f32>;
    var m: f32;
    var kn: f32;
    var phi_227_: bool;

    let _e98 = gl_GlobalInvocationID_1;
    gid = _e98.xy;
    let _e101 = gid[0u];
    let _e102 = textureDimensions(T_outT);
    let _e106 = (_e101 >= bitcast<u32>(vec2<i32>(_e102).x));
    phi_227_ = _e106;
    if !(_e106) {
        let _e109 = gid[1u];
        let _e110 = textureDimensions(T_outT);
        phi_227_ = (_e109 >= bitcast<u32>(vec2<i32>(_e110).y));
    }
    let _e116 = phi_227_;
    if _e116 {
        return;
    }
    let _e117 = gid;
    let _e121 = textureDimensions(T_outT);
    let _e126 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e117) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e121).x)), f32(bitcast<u32>(vec2<i32>(_e126).y))));
    let _e133 = uv_1;
    param_3 = _e133;
    param_4 = 0.0012f;
    let _e134 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param_3), (&param_4));
    m0_ = _e134;
    let _e135 = m0_;
    let _e138 = unnamed.B_U.sharp;
    sp = (_e135 * _e138);
    let _e140 = uv_1;
    let _e141 = textureSampleLevel(T_ownT, fxLin, _e140, 0f);
    ow = _e141;
    let _e142 = gid;
    let _e144 = textureLoad(T_subT, bitcast<vec2<i32>>(_e142), 0i);
    sub = _e144.xyz;
    let _e146 = sub;
    let _e147 = ow;
    let _e150 = ow[3u];
    param_5 = 0.6f;
    param_6 = 0.98f;
    let _e154 = m0_;
    param_7 = _e154;
    let _e155 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
    param_8 = 0.01f;
    param_9 = 0.08f;
    let _e158 = ow[3u];
    param_10 = _e158;
    let _e159 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    sub = mix(_e146, (_e147.xyz / vec3(max(_e150, 0.001f))), vec3(((1f - _e155) * _e159)));
    let _e163 = gid;
    let _e165 = textureLoad(T_moveT, bitcast<vec2<i32>>(_e163), 0i);
    let _e167 = sub;
    let _e168 = sp;
    o = mix(_e165.xyz, _e167, vec3(_e168));
    let _e171 = uv_1;
    let _e172 = textureSampleLevel(T_h1T, fxLin, _e171, 0f);
    let _e175 = uv_1;
    let _e176 = textureSampleLevel(T_h2T, fxLin, _e175, 0f);
    let _e180 = sp;
    let _e184 = o;
    o = (_e184 + (((vec3<f32>(0.55f, 0.13f, 0.02f) * _e172.w) + (vec3<f32>(0.22f, 0.05f, 0.012f) * _e176.w)) * (1f - (0.7f * _e180))));
    let _e188 = unnamed.B_U.skyOn;
    if (_e188 > 0.5f) {
        let _e190 = uv_1;
        let _e191 = textureSampleLevel(T_skyT, fxLin, _e190, 0f);
        mo = _e191;
        let _e192 = uv_1;
        let _e193 = textureSampleLevel(T_s022T, fxLin, _e192, 0f);
        wd = _e193;
        let _e195 = mo[3u];
        a_1 = clamp(_e195, 0f, 1f);
        let _e198 = wd[3u];
        let _e200 = uv_1;
        let _e201 = textureSampleLevel(T_s006T, fxLin, _e200, 0f);
        hal = min(((0.42f * _e198) + (0.25f * _e201.w)), 0.5f);
        let _e207 = wd[1u];
        let _e209 = wd[3u];
        let _e213 = mo[2u];
        rel = clamp((1f - (((_e207 / max(_e209, 0.001f)) - _e213) / 42f)), 0.55f, 1.04f);
        let _e218 = rel;
        param_11 = 0.85f;
        param_12 = 1f;
        let _e219 = a_1;
        param_13 = _e219;
        let _e220 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        rel = mix(1f, _e218, _e220);
        let _e222 = o;
        let _e225 = hal;
        let _e227 = a_1;
        let _e230 = sp;
        let _e233 = o;
        o = (_e233 + ((((vec3<f32>(1f, 0.93f, 0.77f) - min(_e222, vec3<f32>(1f, 1f, 1f))) * _e225) * (1f - _e227)) * (1f - _e230)));
        let _e235 = o;
        let _e236 = rel;
        let _e239 = a_1;
        let _e240 = sp;
        o = mix(_e235, (vec3<f32>(0.93f, 0.8649f, 0.7161f) * pow(_e236, 2.2f)), vec3((_e239 * (1f - _e240))));
    }
    let _e245 = o;
    param_14 = _e245;
    let _e246 = fxClean_u0028_vf3_u003b((&param_14));
    o = max(_e246, vec3<f32>(0f, 0f, 0f));
    let _e249 = o[0u];
    let _e251 = o[1u];
    let _e253 = o[2u];
    m = max(_e249, max(_e251, _e253));
    kn = 0.72f;
    let _e256 = m;
    let _e257 = kn;
    if (_e256 > _e257) {
        let _e259 = kn;
        let _e260 = kn;
        let _e262 = m;
        let _e263 = kn;
        let _e265 = kn;
        let _e273 = m;
        let _e275 = o;
        o = (_e275 * ((_e259 + ((1f - _e260) * tanh(min((((_e262 - _e263) / (1f - _e265)) / 1.6f), 9f)))) / _e273));
    }
    let _e277 = o;
    let _e278 = m;
    o = mix(_e277, vec3<f32>(1f, 0.9f, 0.6f), vec3((0.32f * clamp((_e278 - 1.1f), 0f, 1.4f))));
    let _e284 = gid;
    let _e286 = o;
    textureStore(T_outT, bitcast<vec2<i32>>(_e284), vec4<f32>(_e286.x, _e286.y, _e286.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
