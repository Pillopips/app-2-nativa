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
@group(0) @binding(7)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(8)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(1)
var T_moveT: texture_2d<f32>;
@group(0) @binding(2)
var T_wideT: texture_2d<f32>;
@group(0) @binding(0)
var T_gT: texture_2d<f32>;
@group(0) @binding(5)
var T_meanT: texture_2d<f32>;
@group(0) @binding(4)
var T_litMoveT: texture_2d<f32>;
@group(0) @binding(3)
var T_litT: texture_2d<f32>;
@group(0) @binding(6)
var T_skyT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e61 = (*x);
    let _e62 = (*a);
    let _e64 = (*b);
    let _e65 = (*a);
    t = clamp(((_e61 - _e62) / (_e64 - _e65)), 0f, 1f);
    let _e69 = t;
    let _e70 = t;
    let _e72 = t;
    return ((_e69 * _e70) * (3f - (2f * _e72)));
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s: f32;
    var j: i32;
    var i: i32;
    var w: f32;
    var local: f32;

    let _e67 = unnamed.B_U.hasMask;
    if (_e67 < 0.5f) {
        return 0f;
    }
    let _e69 = (*r);
    let _e70 = (*r);
    let _e73 = unnamed.B_U.workW;
    let _e77 = unnamed.B_U.workH;
    d = vec2<f32>(_e69, ((_e70 * _e73) / _e77));
    s = 0f;
    j = -1i;
    loop {
        let _e80 = j;
        if (_e80 <= 1i) {
            i = -1i;
            loop {
                let _e82 = i;
                if (_e82 <= 1i) {
                    let _e84 = i;
                    let _e86 = j;
                    if ((_e84 == 0i) && (_e86 == 0i)) {
                        local = 0.2f;
                    } else {
                        let _e89 = i;
                        let _e91 = j;
                        local = select(0.075f, 0.125f, ((_e89 == 0i) || (_e91 == 0i)));
                    }
                    let _e95 = local;
                    w = _e95;
                    let _e96 = w;
                    let _e97 = (*uv);
                    let _e98 = i;
                    let _e100 = j;
                    let _e103 = d;
                    let _e106 = textureSampleLevel(T_maskT, fxLin, (_e97 + (vec2<f32>(f32(_e98), f32(_e100)) * _e103)), 0f);
                    let _e109 = s;
                    s = (_e109 + (_e96 * _e106.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e111 = i;
                    i = (_e111 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e113 = j;
            j = (_e113 + 1i);
        }
    }
    let _e115 = s;
    return clamp(_e115, 0f, 1f);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv_1: vec2<f32>;
    var sp: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var n: vec4<f32>;
    var wd: vec4<f32>;
    var wide: vec3<f32>;
    var M: vec3<f32>;
    var local_1: vec3<f32>;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var G: vec3<f32>;
    var nl: vec4<f32>;
    var nr: vec4<f32>;
    var side: f32;
    var pole: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var gain: f32;
    var lit: vec3<f32>;
    var ex: f32;
    var phi_176_: bool;

    let _e87 = gl_GlobalInvocationID_1;
    gid = _e87.xy;
    let _e90 = gid[0u];
    let _e91 = textureDimensions(T_outT);
    let _e95 = (_e90 >= bitcast<u32>(vec2<i32>(_e91).x));
    phi_176_ = _e95;
    if !(_e95) {
        let _e98 = gid[1u];
        let _e99 = textureDimensions(T_outT);
        phi_176_ = (_e98 >= bitcast<u32>(vec2<i32>(_e99).y));
    }
    let _e105 = phi_176_;
    if _e105 {
        return;
    }
    let _e106 = gid;
    let _e110 = textureDimensions(T_outT);
    let _e115 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e106) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e110).x)), f32(bitcast<u32>(vec2<i32>(_e115).y))));
    let _e122 = uv_1;
    param = _e122;
    param_1 = 0.0012f;
    let _e123 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param), (&param_1));
    let _e126 = unnamed.B_U.sharp;
    sp = (_e123 * _e126);
    let _e128 = uv_1;
    let _e129 = textureSampleLevel(T_moveT, fxLin, _e128, 0f);
    n = _e129;
    let _e130 = uv_1;
    let _e131 = textureSampleLevel(T_wideT, fxLin, _e130, 0f);
    wd = _e131;
    let _e132 = wd;
    let _e135 = wd[3u];
    wide = (_e132.xyz / vec3(max(_e135, 0.001f)));
    let _e140 = n[3u];
    if (_e140 > 0.02f) {
        let _e142 = n;
        let _e145 = n[3u];
        local_1 = (_e142.xyz / vec3(_e145));
    } else {
        let _e148 = wide;
        local_1 = _e148;
    }
    let _e149 = local_1;
    M = _e149;
    let _e150 = wide;
    let _e151 = M;
    param_2 = 0f;
    param_3 = 0.25f;
    let _e153 = n[3u];
    param_4 = _e153;
    let _e154 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_2), (&param_3), (&param_4));
    M = mix(_e150, _e151, vec3(_e154));
    let _e157 = gid;
    let _e159 = textureLoad(T_gT, bitcast<vec2<i32>>(_e157), 0i);
    G = _e159.xyz;
    let _e161 = uv_1;
    let _e164 = unnamed.B_U.sweep;
    let _e167 = textureSampleLevel(T_moveT, fxLin, (_e161 - vec2<f32>(_e164, 0f)), 0f);
    nl = _e167;
    let _e168 = uv_1;
    let _e171 = unnamed.B_U.sweep;
    let _e174 = textureSampleLevel(T_moveT, fxLin, (_e168 + vec2<f32>(_e171, 0f)), 0f);
    nr = _e174;
    let _e175 = nl;
    let _e179 = nl[3u];
    let _e182 = nr;
    let _e186 = nr[3u];
    side = min((dot(_e175.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(_e179, 0.05f)), (dot(_e182.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(_e186, 0.05f)));
    let _e190 = G;
    let _e192 = side;
    param_5 = 0.5f;
    param_6 = 0.88f;
    param_7 = (1f - (dot(_e190, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) / max(_e192, 0.001f)));
    let _e196 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_5), (&param_6), (&param_7));
    param_8 = 0.03f;
    param_9 = 0.12f;
    let _e197 = side;
    param_10 = _e197;
    let _e198 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_8), (&param_9), (&param_10));
    param_11 = 0.004f;
    param_12 = 0.012f;
    let _e202 = unnamed.B_U.sweep;
    param_13 = _e202;
    let _e203 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
    pole = ((_e196 * _e198) * _e203);
    let _e205 = M;
    let _e206 = G;
    let _e207 = pole;
    M = mix(_e205, _e206, vec3((0.14f + (0.34f * _e207))));
    let _e212 = textureLoad(T_meanT, vec2<i32>(0i, 0i), 0i);
    gain = min(7f, (0.03f / max(_e212.w, 0.0001f)));
    let _e217 = gid;
    let _e219 = textureLoad(T_litMoveT, bitcast<vec2<i32>>(_e217), 0i);
    let _e221 = gain;
    let _e223 = gid;
    let _e225 = textureLoad(T_litT, bitcast<vec2<i32>>(_e223), 0i);
    let _e229 = sp;
    lit = (((_e219.xyz * _e221) + (_e225.xyz * 0.6f)) * (1f - (0.9f * _e229)));
    let _e233 = M;
    let _e234 = lit;
    M = max((_e233 + _e234), vec3<f32>(0f, 0f, 0f));
    let _e238 = M[0u];
    let _e240 = M[1u];
    let _e242 = M[2u];
    let _e248 = lit[0u];
    let _e250 = lit[1u];
    let _e252 = lit[2u];
    ex = (max((max(_e238, max(_e240, _e242)) - 0.55f), 0f) + (1.2f * max(_e248, max(_e250, _e252))));
    let _e257 = ex;
    let _e259 = uv_1;
    let _e260 = textureSampleLevel(T_skyT, fxLin, _e259, 0f);
    ex = (min(_e257, 1.5f) * (1f - clamp(_e260.x, 0f, 1f)));
    let _e265 = gid;
    let _e267 = M;
    let _e268 = ex;
    textureStore(T_outT, bitcast<vec2<i32>>(_e265), vec4<f32>(_e267.x, _e267.y, _e267.z, _e268));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
