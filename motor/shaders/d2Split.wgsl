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
@group(0) @binding(2)
var T_xT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_linT: texture_2d<f32>;
@group(0) @binding(1)
var T_surT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(3)
var T_yT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(4)
var T_zT: texture_storage_2d<rgba16float,write>;

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e71 = (*x);
    let _e72 = (*a);
    let _e74 = (*b);
    let _e75 = (*a);
    t = clamp(((_e71 - _e72) / (_e74 - _e75)), 0f, 1f);
    let _e79 = t;
    let _e80 = t;
    let _e82 = t;
    return ((_e79 * _e80) * (3f - (2f * _e82)));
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

    let _e90 = (*c)[0u];
    let _e92 = (*c)[1u];
    let _e94 = (*c)[2u];
    mx = max(max(_e90, max(_e92, _e94)), 0.0001f);
    let _e100 = unnamed.B_U.warm0_;
    let _e103 = (*c)[0u];
    let _e105 = (*c)[2u];
    let _e107 = mx;
    let _e111 = unnamed.B_U.warm0_;
    param = _e111;
    param_1 = (_e100 + 0.5f);
    param_2 = ((_e103 - _e105) / _e107);
    let _e112 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param), (&param_1), (&param_2));
    let _e114 = (*c)[0u];
    let _e116 = (*c)[1u];
    let _e118 = mx;
    param_3 = 0.22f;
    param_4 = 0.75f;
    param_5 = ((_e114 - _e116) / _e118);
    let _e120 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_3), (&param_4), (&param_5));
    om = max(_e112, (0.85f * _e120));
    let _e123 = (*c);
    let _e126 = unnamed.B_U.wbR;
    let _e129 = unnamed.B_U.wbG;
    let _e132 = unnamed.B_U.wbB;
    o = (_e123 / vec3<f32>(_e126, _e129, _e132));
    let _e136 = o[0u];
    let _e138 = o[1u];
    let _e140 = o[2u];
    mo = max(max(_e136, max(_e138, _e140)), 0.0001f);
    let _e145 = o[0u];
    let _e147 = o[2u];
    let _e149 = mo;
    param_6 = 0.1f;
    param_7 = 0.44f;
    param_8 = ((_e145 - _e147) / _e149);
    let _e151 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_6), (&param_7), (&param_8));
    let _e153 = o[0u];
    let _e155 = o[1u];
    let _e157 = mo;
    param_9 = 0.4f;
    param_10 = 0.85f;
    param_11 = ((_e153 - _e155) / _e157);
    let _e159 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_9), (&param_10), (&param_11));
    param_12 = 0.25f;
    param_13 = 0.7f;
    let _e162 = (*q)[0u];
    param_14 = _e162;
    let _e163 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_12), (&param_13), (&param_14));
    own = (max(_e151, _e159) * _e163);
    let _e165 = om;
    let _e166 = own;
    let _e170 = (*q)[1u];
    return (max(_e165, (0.92f * _e166)) * (1f - (0.4f * _e170)));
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

    let _e77 = (*c_1)[0u];
    let _e79 = (*c_1)[1u];
    let _e81 = (*c_1)[2u];
    mx_1 = max(max(_e77, max(_e79, _e81)), 0.0001f);
    let _e86 = (*c_1)[1u];
    let _e88 = (*c_1)[0u];
    let _e90 = mx_1;
    param_15 = -0.1f;
    param_16 = 0.25f;
    param_17 = ((_e86 - _e88) / _e90);
    let _e92 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_15), (&param_16), (&param_17));
    let _e94 = (*c_1)[1u];
    let _e96 = (*c_1)[2u];
    let _e98 = mx_1;
    param_18 = 0.1f;
    param_19 = 0.5f;
    param_20 = ((_e94 - _e96) / _e98);
    let _e100 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_18), (&param_19), (&param_20));
    gr = (_e92 * _e100);
    let _e102 = (*c_1);
    let _e105 = mx_1;
    let _e108 = gr;
    let _e112 = gr;
    return vec2<f32>((((0.6f * dot(_e102, vec3<f32>(0.2126f, 0.7152f, 0.0722f))) + (0.4f * _e105)) * (1f - (0.55f * _e108))), _e112);
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_1: u32;
    var phi_61_: bool;

    let _e69 = (*v);
    b_1 = bitcast<u32>(_e69);
    let _e71 = b_1;
    if ((_e71 & 2139095040u) != 2139095040u) {
        let _e74 = (*v);
        return _e74;
    }
    let _e75 = b_1;
    let _e77 = ((_e75 & 8388607u) == 0u);
    phi_61_ = _e77;
    if _e77 {
        let _e78 = b_1;
        phi_61_ = ((_e78 >> u32(31i)) == 0u);
    }
    let _e83 = phi_61_;
    return select(0f, 1f, _e83);
}

fn fxClean_u0028_vf3_u003b(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;

    let _e72 = (*c_2)[0u];
    param_21 = _e72;
    let _e73 = fxClean1_u0028_f1_u003b((&param_21));
    let _e75 = (*c_2)[1u];
    param_22 = _e75;
    let _e76 = fxClean1_u0028_f1_u003b((&param_22));
    let _e78 = (*c_2)[2u];
    param_23 = _e78;
    let _e79 = fxClean1_u0028_f1_u003b((&param_23));
    return vec3<f32>(_e73, _e76, _e79);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var c_3: vec3<f32>;
    var param_24: vec3<f32>;
    var mx_2: f32;
    var q_1: vec2<f32>;
    var param_25: vec3<f32>;
    var v_1: f32;
    var om_1: f32;
    var param_26: vec3<f32>;
    var param_27: vec2<f32>;
    var br: f32;
    var sur: vec2<f32>;
    var pk: f32;
    var param_28: f32;
    var param_29: f32;
    var param_30: f32;
    var param_31: f32;
    var param_32: f32;
    var param_33: f32;
    var oc: vec3<f32>;
    var hue: f32;
    var burnt: f32;
    var param_34: f32;
    var param_35: f32;
    var param_36: f32;
    var param_37: f32;
    var param_38: f32;
    var param_39: f32;
    var param_40: f32;
    var param_41: f32;
    var param_42: f32;
    var param_43: f32;
    var param_44: f32;
    var param_45: f32;
    var lamp: f32;
    var param_46: f32;
    var param_47: f32;
    var param_48: f32;
    var pale: f32;
    var param_49: f32;
    var param_50: f32;
    var param_51: f32;
    var param_52: f32;
    var param_53: f32;
    var param_54: f32;
    var ew: f32;
    var param_55: f32;
    var param_56: f32;
    var param_57: f32;
    var ec: f32;
    var vi: f32;
    var sw: f32;
    var sc: f32;
    var phi_311_: bool;

    let _e121 = gl_GlobalInvocationID_1;
    gid = _e121.xy;
    let _e124 = gid[0u];
    let _e125 = textureDimensions(T_xT);
    let _e129 = (_e124 >= bitcast<u32>(vec2<i32>(_e125).x));
    phi_311_ = _e129;
    if !(_e129) {
        let _e132 = gid[1u];
        let _e133 = textureDimensions(T_xT);
        phi_311_ = (_e132 >= bitcast<u32>(vec2<i32>(_e133).y));
    }
    let _e139 = phi_311_;
    if _e139 {
        return;
    }
    let _e140 = gid;
    let _e144 = textureDimensions(T_xT);
    let _e149 = textureDimensions(T_xT);
    uv = ((vec2<f32>(_e140) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e144).x)), f32(bitcast<u32>(vec2<i32>(_e149).y))));
    let _e156 = gid;
    let _e158 = textureLoad(T_linT, bitcast<vec2<i32>>(_e156), 0i);
    param_24 = _e158.xyz;
    let _e160 = fxClean_u0028_vf3_u003b((&param_24));
    c_3 = max(_e160, vec3<f32>(0f, 0f, 0f));
    let _e163 = c_3[0u];
    let _e165 = c_3[1u];
    let _e167 = c_3[2u];
    mx_2 = max(max(_e163, max(_e165, _e167)), 0.0001f);
    let _e171 = c_3;
    param_25 = _e171;
    let _e172 = d2Value_u0028_vf3_u003b((&param_25));
    q_1 = _e172;
    let _e174 = q_1[0u];
    v_1 = _e174;
    let _e175 = c_3;
    param_26 = _e175;
    let _e176 = q_1;
    param_27 = _e176;
    let _e177 = d2Warm_u0028_vf3_u003b_vf2_u003b((&param_26), (&param_27));
    om_1 = _e177;
    let _e179 = c_3[2u];
    let _e181 = c_3[0u];
    br = (_e179 / max(_e181, 0.0001f));
    let _e184 = uv;
    let _e185 = textureSampleLevel(T_surT, fxLin, _e184, 0f);
    sur = _e185.xy;
    let _e187 = v_1;
    let _e189 = sur[0u];
    param_28 = 1.5f;
    param_29 = 3.7f;
    param_30 = (_e187 / (_e189 + 0.05f));
    let _e192 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_28), (&param_29), (&param_30));
    param_31 = 0.45f;
    param_32 = 0.95f;
    let _e193 = v_1;
    param_33 = _e193;
    let _e194 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_31), (&param_32), (&param_33));
    pk = (_e192 * _e194);
    let _e196 = om_1;
    let _e197 = pk;
    om_1 = max(_e196, (0.85f * _e197));
    let _e200 = c_3;
    let _e203 = unnamed.B_U.wbR;
    let _e206 = unnamed.B_U.wbG;
    let _e209 = unnamed.B_U.wbB;
    oc = (_e200 / vec3<f32>(_e203, _e206, _e209));
    let _e213 = oc[0u];
    let _e215 = oc[2u];
    let _e218 = oc[0u];
    let _e220 = oc[1u];
    let _e222 = oc[2u];
    hue = ((_e213 - _e215) / max(max(_e218, max(_e220, _e222)), 0.0001f));
    param_34 = 0.6f;
    param_35 = 1f;
    let _e227 = v_1;
    param_36 = _e227;
    let _e228 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_34), (&param_35), (&param_36));
    let _e230 = sur[1u];
    let _e232 = sur[0u];
    param_37 = 0.05f;
    param_38 = 0.24f;
    param_39 = (_e230 / (_e232 + 0.02f));
    let _e235 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_37), (&param_38), (&param_39));
    param_40 = -0.35f;
    param_41 = -0.05f;
    let _e237 = hue;
    param_42 = _e237;
    let _e238 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_40), (&param_41), (&param_42));
    param_43 = 0.22f;
    param_44 = 0.42f;
    let _e240 = hue;
    param_45 = _e240;
    let _e241 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_43), (&param_44), (&param_45));
    burnt = (((_e228 * _e235) * _e238) * (1f - _e241));
    let _e244 = om_1;
    let _e245 = burnt;
    om_1 = max(_e244, (0.95f * _e245));
    let _e248 = pk;
    let _e249 = burnt;
    let _e250 = v_1;
    let _e252 = sur[0u];
    param_46 = 1.2f;
    param_47 = 2.3f;
    param_48 = (_e250 / (_e252 + 0.05f));
    let _e255 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_46), (&param_47), (&param_48));
    lamp = max(_e248, (_e249 * _e255));
    let _e258 = pk;
    let _e259 = burnt;
    pk = max(_e258, _e259);
    let _e261 = lamp;
    let _e263 = burnt;
    param_49 = 0.42f;
    param_50 = 0.72f;
    let _e266 = hue;
    param_51 = _e266;
    let _e267 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_49), (&param_50), (&param_51));
    param_52 = 0.3f;
    param_53 = 0.8f;
    let _e270 = v_1;
    param_54 = _e270;
    let _e271 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_52), (&param_53), (&param_54));
    pale = ((((1f - _e261) * (1f - _e263)) * (1f - _e267)) * _e271);
    let _e273 = v_1;
    let _e274 = pale;
    let _e278 = lamp;
    param_55 = 0.7f;
    param_56 = 1.15f;
    let _e281 = v_1;
    param_57 = _e281;
    let _e282 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_55), (&param_56), (&param_57));
    let _e284 = lamp;
    let _e290 = om_1;
    ew = (((_e273 * (1f - (0.55f * _e274))) * ((0.86f + (0.14f * _e278)) + ((3.2f * _e282) * (0.14f + (0.86f * _e284))))) * _e290);
    let _e292 = v_1;
    let _e295 = unnamed.B_U.lift;
    let _e298 = om_1;
    let _e299 = br;
    let _e302 = pk;
    let _e303 = pale;
    ec = (min((_e292 * _e295), 1.3f) * (1f - (_e298 * (1f - ((0.7f * clamp(_e299, 0f, 1f)) * (1f - max(_e302, (0.7f * _e303))))))));
    let _e313 = c_3[0u];
    let _e315 = c_3[1u];
    let _e317 = mx_2;
    let _e320 = om_1;
    vi = (clamp(((_e313 - _e315) / _e317), -0.5f, 0.5f) * (1f - _e320));
    let _e323 = ew;
    ew = min(_e323, 600f);
    let _e325 = ew;
    sw = sqrt(_e325);
    let _e327 = ec;
    sc = sqrt(max(_e327, 0f));
    let _e330 = gid;
    let _e332 = sw;
    let _e333 = sc;
    let _e334 = ew;
    let _e335 = pale;
    let _e338 = br;
    let _e343 = ew;
    textureStore(T_xT, bitcast<vec2<i32>>(_e330), vec4<f32>(_e332, _e333, (((_e334 * (1f - _e335)) * clamp((_e338 - 0.25f), 0f, 0.75f)) / 0.75f), _e343));
    let _e345 = gid;
    let _e347 = sw;
    let _e348 = sc;
    let _e349 = vi;
    let _e350 = ec;
    let _e352 = om_1;
    let _e354 = ec;
    textureStore(T_yT, bitcast<vec2<i32>>(_e345), vec4<f32>(_e347, _e348, (_e349 * _e350), ((1f - _e352) * _e354)));
    let _e357 = gid;
    let _e359 = ew;
    let _e360 = ec;
    textureStore(T_zT, bitcast<vec2<i32>>(_e357), vec4<f32>(_e359, min(_e360, 1f), 0f, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
