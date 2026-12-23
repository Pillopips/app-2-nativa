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
@group(0) @binding(5)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(2)
var T_f1_: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(3)
var T_f2_: texture_2d<f32>;
@group(0) @binding(4)
var T_f3_: texture_2d<f32>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;
@group(0) @binding(1)
var T_bigT: texture_2d<f32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e30 = (*x);
    let _e31 = (*a);
    let _e33 = (*b);
    let _e34 = (*a);
    t = clamp(((_e30 - _e31) / (_e33 - _e34)), 0f, 1f);
    let _e38 = t;
    let _e39 = t;
    let _e41 = t;
    return ((_e38 * _e39) * (3f - (2f * _e41)));
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var a_1: vec4<f32>;
    var b_1: vec4<f32>;
    var c: vec4<f32>;
    var sum: vec3<f32>;
    var w: f32;
    var k: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var lin: vec3<f32>;
    var fill: vec3<f32>;
    var local: vec3<f32>;
    var m: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var phi_71_: bool;

    let _e50 = gl_GlobalInvocationID_1;
    gid = _e50.xy;
    let _e53 = gid[0u];
    let _e54 = textureDimensions(T_outT);
    let _e58 = (_e53 >= bitcast<u32>(vec2<i32>(_e54).x));
    phi_71_ = _e58;
    if !(_e58) {
        let _e61 = gid[1u];
        let _e62 = textureDimensions(T_outT);
        phi_71_ = (_e61 >= bitcast<u32>(vec2<i32>(_e62).y));
    }
    let _e68 = phi_71_;
    if _e68 {
        return;
    }
    let _e69 = gid;
    let _e73 = textureDimensions(T_outT);
    let _e78 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e69) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e73).x)), f32(bitcast<u32>(vec2<i32>(_e78).y))));
    let _e85 = uv;
    let _e86 = textureSampleLevel(T_f1_, fxLin, _e85, 0f);
    a_1 = _e86;
    let _e87 = uv;
    let _e88 = textureSampleLevel(T_f2_, fxLin, _e87, 0f);
    b_1 = _e88;
    let _e89 = uv;
    let _e90 = textureSampleLevel(T_f3_, fxLin, _e89, 0f);
    c = _e90;
    sum = vec3<f32>(0f, 0f, 0f);
    w = 0f;
    param = 0.02f;
    param_1 = 0.2f;
    let _e92 = a_1[3u];
    param_2 = _e92;
    let _e93 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    k = _e93;
    let _e94 = a_1;
    let _e97 = a_1[3u];
    let _e101 = k;
    let _e103 = sum;
    sum = (_e103 + ((_e94.xyz / vec3(max(_e97, 0.001f))) * _e101));
    let _e105 = k;
    let _e106 = w;
    w = (_e106 + _e105);
    let _e108 = w;
    param_3 = 0.02f;
    param_4 = 0.2f;
    let _e111 = b_1[3u];
    param_5 = _e111;
    let _e112 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_3), (&param_4), (&param_5));
    k = ((1f - _e108) * _e112);
    let _e114 = b_1;
    let _e117 = b_1[3u];
    let _e121 = k;
    let _e123 = sum;
    sum = (_e123 + ((_e114.xyz / vec3(max(_e117, 0.001f))) * _e121));
    let _e125 = k;
    let _e126 = w;
    w = (_e126 + _e125);
    let _e128 = w;
    param_6 = 0.02f;
    param_7 = 0.2f;
    let _e131 = c[3u];
    param_8 = _e131;
    let _e132 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_6), (&param_7), (&param_8));
    k = ((1f - _e128) * _e132);
    let _e134 = c;
    let _e137 = c[3u];
    let _e141 = k;
    let _e143 = sum;
    sum = (_e143 + ((_e134.xyz / vec3(max(_e137, 0.001f))) * _e141));
    let _e145 = k;
    let _e146 = w;
    w = (_e146 + _e145);
    let _e148 = gid;
    let _e150 = textureLoad(T_linT, bitcast<vec2<i32>>(_e148), 0i);
    lin = _e150.xyz;
    let _e152 = w;
    if (_e152 > 0.001f) {
        let _e154 = sum;
        let _e155 = w;
        local = (_e154 / vec3(_e155));
    } else {
        let _e158 = lin;
        local = _e158;
    }
    let _e159 = local;
    fill = _e159;
    let _e160 = gid;
    let _e162 = textureLoad(T_bigT, bitcast<vec2<i32>>(_e160), 0i);
    param_9 = 0f;
    param_10 = 0.6f;
    let _e167 = unnamed.B_U.sil;
    param_11 = _e167;
    let _e168 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_9), (&param_10), (&param_11));
    m = (clamp(_e162.x, 0f, 1f) * _e168);
    let _e170 = gid;
    let _e172 = lin;
    let _e173 = fill;
    let _e174 = m;
    let _e176 = mix(_e172, _e173, vec3(_e174));
    textureStore(T_outT, bitcast<vec2<i32>>(_e170), vec4<f32>(_e176.x, _e176.y, _e176.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
