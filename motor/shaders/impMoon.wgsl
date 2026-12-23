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
var T_skyT: texture_2d<f32>;
@group(0) @binding(1)
var T_speckT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(4)
var T_locT: texture_2d<f32>;
@group(0) @binding(2)
var T_noiseT: texture_2d<f32>;
@group(0) @binding(3)
var T_nearT: texture_2d<f32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(5)
var T_moonT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e44 = (*x);
    let _e45 = (*a);
    let _e47 = (*b);
    let _e48 = (*a);
    t = clamp(((_e44 - _e45) / (_e47 - _e48)), 0f, 1f);
    let _e52 = t;
    let _e53 = t;
    let _e55 = t;
    return ((_e52 * _e53) * (3f - (2f * _e55)));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var s: vec4<f32>;
    var sk: f32;
    var locL: f32;
    var star: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var px: vec2<f32>;
    var line: f32;
    var i: i32;
    var d: vec2<f32>;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var mo: vec2<f32>;
    var moon: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var a_1: f32;
    var phi_71_: bool;

    let _e71 = gl_GlobalInvocationID_1;
    gid = _e71.xy;
    let _e74 = gid[0u];
    let _e75 = textureDimensions(T_outT);
    let _e79 = (_e74 >= bitcast<u32>(vec2<i32>(_e75).x));
    phi_71_ = _e79;
    if !(_e79) {
        let _e82 = gid[1u];
        let _e83 = textureDimensions(T_outT);
        phi_71_ = (_e82 >= bitcast<u32>(vec2<i32>(_e83).y));
    }
    let _e89 = phi_71_;
    if _e89 {
        return;
    }
    let _e90 = gid;
    let _e94 = textureDimensions(T_outT);
    let _e99 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e90) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e94).x)), f32(bitcast<u32>(vec2<i32>(_e99).y))));
    let _e106 = gid;
    let _e108 = textureLoad(T_skyT, bitcast<vec2<i32>>(_e106), 0i);
    s = _e108;
    let _e109 = uv;
    let _e110 = textureSampleLevel(T_speckT, fxLin, _e109, 0f);
    sk = _e110.x;
    let _e112 = uv;
    let _e113 = textureSampleLevel(T_locT, fxLin, _e112, 0f);
    locL = _e113.x;
    let _e115 = sk;
    let _e116 = uv;
    let _e117 = textureSampleLevel(T_noiseT, fxLin, _e116, 0f);
    param = 7f;
    param_1 = 20f;
    param_2 = (_e115 - (2.5f * _e117.x));
    let _e121 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    let _e122 = uv;
    let _e123 = textureSampleLevel(T_nearT, fxLin, _e122, 0f);
    param_3 = 0.975f;
    param_4 = 0.995f;
    param_5 = _e123.x;
    let _e125 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_3), (&param_4), (&param_5));
    let _e129 = unnamed.B_U.yh;
    param_6 = (_e129 - 0.03f);
    let _e133 = unnamed.B_U.yh;
    param_7 = _e133;
    let _e135 = uv[1u];
    param_8 = _e135;
    let _e136 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_6), (&param_7), (&param_8));
    param_9 = 44f;
    param_10 = 56f;
    let _e139 = locL;
    param_11 = _e139;
    let _e140 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_9), (&param_10), (&param_11));
    star = (((_e121 * _e125) * (1f - _e136)) * (1f - _e140));
    let _e143 = star;
    if (_e143 > 0f) {
        let _e147 = unnamed.B_U.workW;
        let _e150 = unnamed.B_U.workH;
        px = (vec2<f32>(1f, (_e147 / _e150)) * 0.0065f);
        line = 0f;
        i = 0i;
        loop {
            let _e154 = i;
            if (_e154 < 12i) {
                let _e156 = i;
                let _e160 = i;
                let _e165 = px;
                d = (vec2<f32>(cos((f32(_e156) * 0.2618f)), sin((f32(_e160) * 0.2618f))) * _e165);
                let _e167 = line;
                let _e168 = uv;
                let _e169 = d;
                let _e171 = textureSampleLevel(T_speckT, fxLin, (_e168 + _e169), 0f);
                let _e173 = uv;
                let _e174 = d;
                let _e176 = textureSampleLevel(T_speckT, fxLin, (_e173 - _e174), 0f);
                line = max(_e167, min(_e171.x, _e176.x));
                continue;
            } else {
                break;
            }
            continuing {
                let _e180 = i;
                i = (_e180 + 1i);
            }
        }
        let _e182 = line;
        let _e183 = uv;
        let _e184 = textureSampleLevel(T_noiseT, fxLin, _e183, 0f);
        let _e188 = sk;
        param_12 = 0.05f;
        param_13 = 0.22f;
        param_14 = ((_e182 - (1.5f * _e184.x)) / max(_e188, 1f));
        let _e191 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_12), (&param_13), (&param_14));
        let _e193 = star;
        star = (_e193 * (1f - _e191));
    }
    let _e195 = uv;
    let _e196 = textureSampleLevel(T_moonT, fxLin, _e195, 0f);
    mo = _e196.xy;
    let _e199 = mo[0u];
    let _e202 = s[2u];
    let _e203 = locL;
    let _e206 = mo[1u];
    param_15 = 0.34f;
    param_16 = 0.66f;
    param_17 = ((_e202 - _e203) / max(_e206, 8f));
    let _e209 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_15), (&param_16), (&param_17));
    moon = (clamp(_e199, 0f, 1f) * _e209);
    let _e211 = star;
    let _e212 = moon;
    a_1 = max(_e211, _e212);
    let _e214 = gid;
    let _e217 = s[0u];
    let _e219 = s[2u];
    let _e220 = a_1;
    let _e223 = s[2u];
    let _e224 = a_1;
    textureStore(T_outT, bitcast<vec2<i32>>(_e214), vec4<f32>(_e217, (_e219 * _e220), _e223, _e224));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
