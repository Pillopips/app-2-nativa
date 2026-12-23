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

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e81 = (*v);
    (*v) = max(_e81, 0f);
    let _e83 = (*v);
    if (_e83 <= 0.0031308f) {
        let _e85 = (*v);
        local = (_e85 * 12.92f);
    } else {
        let _e87 = (*v);
        local = ((1.055f * pow(_e87, 0.41666666f)) - 0.055f);
    }
    let _e91 = local;
    return _e91;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e84 = (*v_1)[0u];
    param = _e84;
    let _e85 = fxL2S1_u0028_f1_u003b((&param));
    let _e87 = (*v_1)[1u];
    param_1 = _e87;
    let _e88 = fxL2S1_u0028_f1_u003b((&param_1));
    let _e90 = (*v_1)[2u];
    param_2 = _e90;
    let _e91 = fxL2S1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e85, _e88, _e91);
}

fn fxPal_u0028_() -> i32 {
    let _e81 = unnamed.B_U.pal;
    return clamp(i32((_e81 + 0.5f)), 0i, 5i);
}

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s: f32;
    var j: i32;
    var i: i32;
    var w: f32;
    var local_1: f32;

    let _e89 = unnamed.B_U.hasMask;
    if (_e89 < 0.5f) {
        return 0f;
    }
    let _e91 = (*r);
    let _e92 = (*r);
    let _e95 = unnamed.B_U.workW;
    let _e99 = unnamed.B_U.workH;
    d = vec2<f32>(_e91, ((_e92 * _e95) / _e99));
    s = 0f;
    j = -1i;
    loop {
        let _e102 = j;
        if (_e102 <= 1i) {
            i = -1i;
            loop {
                let _e104 = i;
                if (_e104 <= 1i) {
                    let _e106 = i;
                    let _e108 = j;
                    if ((_e106 == 0i) && (_e108 == 0i)) {
                        local_1 = 0.2f;
                    } else {
                        let _e111 = i;
                        let _e113 = j;
                        local_1 = select(0.075f, 0.125f, ((_e111 == 0i) || (_e113 == 0i)));
                    }
                    let _e117 = local_1;
                    w = _e117;
                    let _e118 = w;
                    let _e119 = (*uv);
                    let _e120 = i;
                    let _e122 = j;
                    let _e125 = d;
                    let _e128 = textureSampleLevel(T_maskT, fxLin, (_e119 + (vec2<f32>(f32(_e120), f32(_e122)) * _e125)), 0f);
                    let _e131 = s;
                    s = (_e131 + (_e118 * _e128.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e133 = i;
                    i = (_e133 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e135 = j;
            j = (_e135 + 1i);
        }
    }
    let _e137 = s;
    return clamp(_e137, 0f, 1f);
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
    var indexable: array<vec3<f32>, 6>;
    var cc: f32;
    var k: f32;
    var t: vec3<f32>;
    var param_6: vec3<f32>;
    var phi_210_: bool;

    let _e101 = gl_GlobalInvocationID_1;
    gid = _e101.xy;
    let _e104 = gid[0u];
    let _e105 = textureDimensions(T_outT);
    let _e109 = (_e104 >= bitcast<u32>(vec2<i32>(_e105).x));
    phi_210_ = _e109;
    if !(_e109) {
        let _e112 = gid[1u];
        let _e113 = textureDimensions(T_outT);
        phi_210_ = (_e112 >= bitcast<u32>(vec2<i32>(_e113).y));
    }
    let _e119 = phi_210_;
    if _e119 {
        return;
    }
    let _e120 = gid;
    let _e124 = textureDimensions(T_outT);
    let _e129 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e120) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e124).x)), f32(bitcast<u32>(vec2<i32>(_e129).y))));
    let _e136 = uv_1;
    let _e137 = textureSampleLevel(T_baseT, fxLin, _e136, 0f);
    lv1_ = _e137.xyz;
    let _e139 = uv_1;
    let _e140 = textureSampleLevel(T_lv2T, fxLin, _e139, 0f);
    lv2_ = _e140.xyz;
    let _e142 = uv_1;
    let _e143 = textureSampleLevel(T_lv3aT, fxLin, _e142, 0f);
    let _e146 = uv_1;
    let _e147 = textureSampleLevel(T_lv3bT, fxLin, _e146, 0f);
    lv3_ = ((_e143.xyz * 0.5f) + (_e147.xyz * 0.5f));
    let _e151 = uv_1;
    let _e152 = textureSampleLevel(T_l01T, fxLin, _e151, 0f);
    param_3 = dot(_e152.xyz, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e155 = fxL2S1_u0028_f1_u003b((&param_3));
    yLs = clamp(_e155, 0f, 1f);
    let _e157 = yLs;
    t2_ = clamp(((_e157 - 0.12f) / 0.18f), 0f, 1f);
    let _e161 = yLs;
    t3_ = clamp(((_e161 - 0.4f) / 0.22f), 0f, 1f);
    let _e165 = lv1_;
    let _e166 = lv2_;
    let _e167 = t2_;
    b = mix(_e165, _e166, vec3(_e167));
    let _e170 = b;
    let _e171 = lv3_;
    let _e172 = t3_;
    b = mix(_e170, _e171, vec3(_e172));
    let _e175 = uv_1;
    param_4 = _e175;
    param_5 = 0.012f;
    let _e176 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param_4), (&param_5));
    let _e179 = unnamed.B_U.sharp;
    sp = (_e176 * _e179);
    let _e181 = b;
    let _e182 = uv_1;
    let _e183 = textureSampleLevel(T_linT, fxLin, _e182, 0f);
    let _e185 = lv1_;
    let _e188 = sp;
    b = mix(_e181, mix(_e183.xyz, _e185, vec3(0.5f)), vec3(_e188));
    let _e191 = sp;
    lk = (1f - (0.85f * _e191));
    let _e194 = lk;
    let _e196 = uv_1;
    let _e197 = textureSampleLevel(T_streakT, fxLin, _e196, 0f);
    let _e200 = b;
    b = (_e200 + (_e197.xyz * (1.3f * _e194)));
    let _e202 = uv_1;
    let _e203 = textureSampleLevel(T_g10T, fxLin, _e202, 0f);
    wide = _e203.w;
    let _e205 = uv_1;
    let _e206 = textureSampleLevel(T_g045T, fxLin, _e205, 0f);
    let _e208 = uv_1;
    let _e209 = textureSampleLevel(T_g028T, fxLin, _e208, 0f);
    let _e212 = uv_1;
    let _e213 = textureSampleLevel(T_g016T, fxLin, _e212, 0f);
    mid = vec3<f32>(_e206.w, (0.75f * _e209.w), (0.45f * _e213.w));
    let _e217 = uv_1;
    let _e218 = textureSampleLevel(T_g008T, fxLin, _e217, 0f);
    core = _e218.w;
    let _e220 = lk;
    let _e222 = wide;
    let _e224 = fxPal_u0028_();
    indexable = array<vec3<f32>, 6>(vec3<f32>(1f, 0.36f, 0.1f), vec3<f32>(1f, 0.3f, 0.08f), vec3<f32>(1f, 0.28f, 0.34f), vec3<f32>(1f, 0.3f, 0.04f), vec3<f32>(1f, 0.42f, 0.08f), vec3<f32>(1f, 0.3f, 0.08f));
    let _e226 = indexable[_e224];
    let _e228 = mid;
    let _e231 = core;
    let _e236 = b;
    b = (_e236 + ((((_e226 * (1.6f * _e222)) + (_e228 * 0.55f)) + (vec3<f32>(1f, 0.95f, 0.9f) * (0.15f * _e231))) * (0.6f * _e220)));
    let _e238 = b;
    cc = clamp(((dot(_e238, vec3<f32>(0.2126f, 0.7152f, 0.0722f)) - 1f) / 2f), 0f, 1f);
    let _e243 = cc;
    let _e247 = b[0u];
    b[0u] = (_e247 * (1f - (0.08f * _e243)));
    k = 0.55f;
    let _e250 = b;
    let _e251 = b;
    let _e252 = k;
    let _e256 = k;
    t = ((_e250 / (_e251 + vec3(_e252))) * (1f + _e256));
    let _e259 = gid;
    let _e261 = t;
    param_6 = clamp(_e261, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e263 = fxL2S_u0028_vf3_u003b((&param_6));
    let _e264 = clamp(_e263, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    textureStore(T_outT, bitcast<vec2<i32>>(_e259), vec4<f32>(_e264.x, _e264.y, _e264.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
