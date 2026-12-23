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
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e45 = (*x);
    let _e46 = (*a);
    let _e48 = (*b);
    let _e49 = (*a);
    t = clamp(((_e45 - _e46) / (_e48 - _e49)), 0f, 1f);
    let _e53 = t;
    let _e54 = t;
    let _e56 = t;
    return ((_e53 * _e54) * (3f - (2f * _e56)));
}

fn d2Warm_u0028_vf3_u003b_vf2_u003b(c: ptr<function, vec3<f32>>, q: ptr<function, vec2<f32>>) -> f32 {
    var mx: f32;
    var om: f32;
    var param: f32;
    var param_1: f32;
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;
    var param_5: f32;
    var o: vec3<f32>;
    var mo: f32;
    var own: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;

    let _e64 = (*c)[0u];
    let _e66 = (*c)[1u];
    let _e68 = (*c)[2u];
    mx = max(max(_e64, max(_e66, _e68)), 0.0001f);
    let _e74 = unnamed.B_U.warm0_;
    let _e77 = (*c)[0u];
    let _e79 = (*c)[2u];
    let _e81 = mx;
    let _e85 = unnamed.B_U.warm0_;
    param = _e85;
    param_1 = (_e74 + 0.5f);
    param_2 = ((_e77 - _e79) / _e81);
    let _e86 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    let _e88 = (*c)[0u];
    let _e90 = (*c)[1u];
    let _e92 = mx;
    param_3 = 0.22f;
    param_4 = 0.75f;
    param_5 = ((_e88 - _e90) / _e92);
    let _e94 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_3), (&param_4), (&param_5));
    om = max(_e86, (0.85f * _e94));
    let _e97 = (*c);
    let _e100 = unnamed.B_U.wbR;
    let _e103 = unnamed.B_U.wbG;
    let _e106 = unnamed.B_U.wbB;
    o = (_e97 / vec3<f32>(_e100, _e103, _e106));
    let _e110 = o[0u];
    let _e112 = o[1u];
    let _e114 = o[2u];
    mo = max(max(_e110, max(_e112, _e114)), 0.0001f);
    let _e119 = o[0u];
    let _e121 = o[2u];
    let _e123 = mo;
    param_6 = 0.1f;
    param_7 = 0.44f;
    param_8 = ((_e119 - _e121) / _e123);
    let _e125 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_6), (&param_7), (&param_8));
    let _e127 = o[0u];
    let _e129 = o[1u];
    let _e131 = mo;
    param_9 = 0.4f;
    param_10 = 0.85f;
    param_11 = ((_e127 - _e129) / _e131);
    let _e133 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_9), (&param_10), (&param_11));
    param_12 = 0.25f;
    param_13 = 0.7f;
    let _e136 = (*q)[0u];
    param_14 = _e136;
    let _e137 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_12), (&param_13), (&param_14));
    own = (max(_e125, _e133) * _e137);
    let _e139 = om;
    let _e140 = own;
    let _e144 = (*q)[1u];
    return (max(_e139, (0.92f * _e140)) * (1f - (0.4f * _e144)));
}

fn d2Value_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec2<f32> {
    var mx_1: f32;
    var gr: f32;
    var param_15: f32;
    var param_16: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var param_20: f32;

    let _e51 = (*c_1)[0u];
    let _e53 = (*c_1)[1u];
    let _e55 = (*c_1)[2u];
    mx_1 = max(max(_e51, max(_e53, _e55)), 0.0001f);
    let _e60 = (*c_1)[1u];
    let _e62 = (*c_1)[0u];
    let _e64 = mx_1;
    param_15 = -0.1f;
    param_16 = 0.25f;
    param_17 = ((_e60 - _e62) / _e64);
    let _e66 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_15), (&param_16), (&param_17));
    let _e68 = (*c_1)[1u];
    let _e70 = (*c_1)[2u];
    let _e72 = mx_1;
    param_18 = 0.1f;
    param_19 = 0.5f;
    param_20 = ((_e68 - _e70) / _e72);
    let _e74 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_18), (&param_19), (&param_20));
    gr = (_e66 * _e74);
    let _e76 = (*c_1);
    let _e79 = mx_1;
    let _e82 = gr;
    let _e86 = gr;
    return vec2<f32>((((0.6f * dot(_e76, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) + (0.4f * _e79)) * (1f - (0.55f * _e82))), _e86);
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_1: u32;
    var phi_61_: bool;

    let _e43 = (*v);
    b_1 = bitcast<u32>(_e43);
    let _e45 = b_1;
    if ((_e45 & 2139095040u) != 2139095040u) {
        let _e48 = (*v);
        return _e48;
    }
    let _e49 = b_1;
    let _e51 = ((_e49 & 8388607u) == 0u);
    phi_61_ = _e51;
    if _e51 {
        let _e52 = b_1;
        phi_61_ = ((_e52 >> u32(31i)) == 0u);
    }
    let _e57 = phi_61_;
    return select(0f, 1f, _e57);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;

    let _e46 = (*c_2)[0u];
    param_21 = _e46;
    let _e47 = fxClean1_u0028_f1_u003b((&param_21));
    let _e49 = (*c_2)[1u];
    param_22 = _e49;
    let _e50 = fxClean1_u0028_f1_u003b((&param_22));
    let _e52 = (*c_2)[2u];
    param_23 = _e52;
    let _e53 = fxClean1_u0028_f1_u003b((&param_23));
    return vec3<f32>(_e47, _e50, _e53);
}

fn main_1() {
    var gid: vec2<u32>;
    var c_3: vec3<f32>;
    var param_24: vec3<f32>;
    var q_1: vec2<f32>;
    var param_25: vec3<f32>;
    var v_1: f32;
    var param_26: vec3<f32>;
    var param_27: vec2<f32>;
    var phi_311_: bool;

    let _e49 = gl_GlobalInvocationID_1;
    gid = _e49.xy;
    let _e52 = gid[0u];
    let _e53 = textureDimensions(T_outT);
    let _e57 = (_e52 >= bitcast<u32>(vec2<i32>(_e53).x));
    phi_311_ = _e57;
    if !(_e57) {
        let _e60 = gid[1u];
        let _e61 = textureDimensions(T_outT);
        phi_311_ = (_e60 >= bitcast<u32>(vec2<i32>(_e61).y));
    }
    let _e67 = phi_311_;
    if _e67 {
        return;
    }
    let _e68 = gid;
    let _e70 = textureLoad(T_linT, bitcast<vec2<i32>>(_e68), 0i);
    param_24 = _e70.xyz;
    let _e72 = fxClean_u0028_vf3_u003b((&param_24));
    c_3 = max(_e72, vec3<f32>(0f, 0f, 0f));
    let _e74 = c_3;
    param_25 = _e74;
    let _e75 = d2Value_u0028_vf3_u003b((&param_25));
    q_1 = _e75;
    let _e77 = q_1[0u];
    v_1 = min(_e77, 1.5f);
    let _e79 = gid;
    let _e81 = v_1;
    let _e82 = v_1;
    let _e83 = c_3;
    param_26 = _e83;
    let _e84 = q_1;
    param_27 = _e84;
    let _e85 = d2Warm_u0028_vf3_u003b_vf2_u003b((&param_26), (&param_27));
    textureStore(T_outT, bitcast<vec2<i32>>(_e79), vec4<f32>(_e81, (_e82 * _e85), 0f, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
