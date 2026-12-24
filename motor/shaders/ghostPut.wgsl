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
    PAL_FL: array<vec3<f32>, 6>,
    D2_COOL: array<array<vec3<f32>, 18>, 6>,
    D2_BLK: array<vec3<f32>, 6>,
    D2_L: array<f32, 18>,
}

@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(1) @binding(15)
var<storage> unnamed_1: Tablas;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(4)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_colT: texture_2d<f32>;
@group(0) @binding(6)
var T_hueT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(1)
var T_wrapT: texture_2d<f32>;
@group(0) @binding(5)
var T_backT: texture_2d<f32>;
@group(0) @binding(2)
var T_d1T: texture_2d<f32>;
@group(0) @binding(3)
var T_d2T: texture_2d<f32>;

fn select_u0028_vf3_u003b_vf3_u003b_vb3_u003b(a: ptr<function, vec3<f32>>, b: ptr<function, vec3<f32>>, c: ptr<function, vec3<bool>>) -> vec3<f32> {
    let _e67 = (*a);
    let _e68 = (*b);
    let _e69 = (*c);
    return select(_e67, _e68, _e69);
}

fn c_le_u0028_vf3_u003b_vf3_u003b(a_1: ptr<function, vec3<f32>>, b_1: ptr<function, vec3<f32>>) -> vec3<bool> {
    let _e66 = (*a_1);
    let _e67 = (*b_1);
    return (_e66 <= _e67);
}

fn fxS2L_u0028_vf3_u003b(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var lo: vec3<f32>;
    var hi: vec3<f32>;
    var param: vec3<f32>;
    var param_1: vec3<f32>;
    var param_2: vec3<f32>;
    var param_3: vec3<f32>;
    var param_4: vec3<bool>;

    let _e72 = (*c_1);
    lo = (_e72 / vec3(12.92f));
    let _e75 = (*c_1);
    hi = pow(((max(_e75, vec3<f32>(0f, 0f, 0f)) + vec3(0.055f)) / vec3(1.055f)), vec3<f32>(2.4f, 2.4f, 2.4f));
    let _e82 = (*c_1);
    param = _e82;
    param_1 = vec3<f32>(0.04045f, 0.04045f, 0.04045f);
    let _e83 = c_le_u0028_vf3_u003b_vf3_u003b((&param), (&param_1));
    let _e84 = hi;
    param_2 = _e84;
    let _e85 = lo;
    param_3 = _e85;
    param_4 = _e83;
    let _e86 = select_u0028_vf3_u003b_vf3_u003b_vb3_u003b((&param_2), (&param_3), (&param_4));
    return _e86;
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_2: ptr<function, f32>, b_2: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e68 = (*x);
    let _e69 = (*a_2);
    let _e71 = (*b_2);
    let _e72 = (*a_2);
    t = clamp(((_e68 - _e69) / (_e71 - _e72)), 0f, 1f);
    let _e76 = t;
    let _e77 = t;
    let _e79 = t;
    return ((_e76 * _e77) * (3f - (2f * _e79)));
}

fn fxL2S1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var local: f32;

    let _e66 = (*v);
    (*v) = max(_e66, 0f);
    let _e68 = (*v);
    if (_e68 <= 0.0031308f) {
        let _e70 = (*v);
        local = (_e70 * 12.92f);
    } else {
        let _e72 = (*v);
        local = ((1.055f * pow(_e72, 0.41666666f)) - 0.055f);
    }
    let _e76 = local;
    return _e76;
}

fn fxL2S_u0028_vf3_u003b(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_5: f32;
    var param_6: f32;
    var param_7: f32;

    let _e69 = (*v_1)[0u];
    param_5 = _e69;
    let _e70 = fxL2S1_u0028_f1_u003b((&param_5));
    let _e72 = (*v_1)[1u];
    param_6 = _e72;
    let _e73 = fxL2S1_u0028_f1_u003b((&param_6));
    let _e75 = (*v_1)[2u];
    param_7 = _e75;
    let _e76 = fxL2S1_u0028_f1_u003b((&param_7));
    return vec3<f32>(_e70, _e73, _e76);
}

fn d2Ramp_u0028_f1_u003b_i1_u003b(L: ptr<function, f32>, _ix_t: ptr<function, i32>) -> vec3<f32> {
    var i: i32;

    let _e67 = (*L);
    let _e70 = unnamed_1.D2_L[0i];
    if (_e67 <= _e70) {
        let _e72 = (*_ix_t);
        let _e76 = unnamed_1.D2_COOL[_e72][0i];
        return _e76;
    }
    i = 1i;
    loop {
        let _e77 = i;
        if (_e77 < 18i) {
            let _e79 = (*L);
            let _e80 = i;
            let _e83 = unnamed_1.D2_L[_e80];
            if (_e79 <= _e83) {
                let _e85 = (*_ix_t);
                let _e86 = i;
                let _e91 = unnamed_1.D2_COOL[_e85][(_e86 - 1i)];
                let _e92 = (*_ix_t);
                let _e93 = i;
                let _e97 = unnamed_1.D2_COOL[_e92][_e93];
                let _e98 = (*L);
                let _e99 = i;
                let _e103 = unnamed_1.D2_L[(_e99 - 1i)];
                let _e105 = i;
                let _e108 = unnamed_1.D2_L[_e105];
                let _e109 = i;
                let _e113 = unnamed_1.D2_L[(_e109 - 1i)];
                return mix(_e91, _e97, vec3(((_e98 - _e103) / (_e108 - _e113))));
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e118 = i;
            i = (_e118 + 1i);
        }
    }
    let _e120 = (*_ix_t);
    let _e124 = unnamed_1.D2_COOL[_e120][17i];
    return _e124;
}

fn fxPal_u0028_() -> i32 {
    let _e66 = unnamed.B_U.pal;
    return clamp(i32((_e66 + 0.5f)), 0i, 5i);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var r: vec3<f32>;
    var h: vec3<f32>;
    var w: vec3<f32>;
    var c_2: vec3<f32>;
    var param_8: f32;
    var param_9: i32;
    var param_10: vec3<f32>;
    var dark: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var param_15: f32;
    var param_16: f32;
    var v_2: f32;
    var k: f32;
    var D: f32;
    var fl: vec3<f32>;
    var local_1: vec3<f32>;
    var sh: vec3<f32>;
    var o: f32;
    var param_17: vec3<f32>;
    var param_18: vec3<f32>;
    var param_19: vec3<f32>;
    var phi_273_: bool;

    let _e90 = gl_GlobalInvocationID_1;
    gid = _e90.xy;
    let _e93 = gid[0u];
    let _e94 = textureDimensions(T_outT);
    let _e98 = (_e93 >= bitcast<u32>(vec2<i32>(_e94).x));
    phi_273_ = _e98;
    if !(_e98) {
        let _e101 = gid[1u];
        let _e102 = textureDimensions(T_outT);
        phi_273_ = (_e101 >= bitcast<u32>(vec2<i32>(_e102).y));
    }
    let _e108 = phi_273_;
    if _e108 {
        return;
    }
    let _e109 = gid;
    let _e113 = textureDimensions(T_outT);
    let _e118 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e109) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e113).x)), f32(bitcast<u32>(vec2<i32>(_e118).y))));
    let _e125 = gid;
    let _e127 = textureLoad(T_colT, bitcast<vec2<i32>>(_e125), 0i);
    r = clamp(_e127.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e132 = unnamed.B_U.kind;
    if (_e132 > 1.5f) {
        let _e134 = uv;
        let _e135 = textureSampleLevel(T_hueT, fxLin, _e134, 0f);
        h = max(_e135.xyz, vec3<f32>(0f, 0f, 0f));
        let _e138 = uv;
        let _e139 = textureSampleLevel(T_wrapT, fxLin, _e138, 0f);
        w = _e139.xyz;
        let _e141 = fxPal_u0028_();
        param_8 = 46f;
        param_9 = _e141;
        let _e142 = d2Ramp_u0028_f1_u003b_i1_u003b((&param_8), (&param_9));
        param_10 = _e142;
        let _e143 = fxL2S_u0028_vf3_u003b((&param_10));
        c_2 = max(_e143, vec3<f32>(0f, 0f, 0f));
        let _e145 = h;
        let _e147 = h[0u];
        let _e149 = h[1u];
        let _e151 = h[2u];
        let _e157 = c_2;
        let _e159 = c_2[0u];
        let _e161 = c_2[1u];
        let _e163 = c_2[2u];
        h = mix((_e145 / vec3(max(max(_e147, max(_e149, _e151)), 0.001f))), (_e157 / vec3(max(max(_e159, max(_e161, _e163)), 0.001f))), vec3(0.85f));
        let _e171 = w;
        param_11 = 0.08f;
        param_12 = 0.26f;
        param_13 = dot(_e171, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
        let _e173 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_11), (&param_12), (&param_13));
        dark = (1f - _e173);
        let _e175 = r;
        let _e178 = h;
        let _e180 = h;
        let _e182 = dark;
        let _e184 = uv;
        let _e185 = textureSampleLevel(T_backT, fxLin, _e184, 0f);
        param_14 = 0.02f;
        param_15 = 0.42f;
        param_16 = _e185.x;
        let _e187 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_14), (&param_15), (&param_16));
        let _e191 = unnamed.B_U.sil;
        let _e195 = r;
        r = (_e195 + ((((vec3(1f) - _e175) * _e178) * _e180) * (((0.26f * _e182) * _e187) * clamp(_e191, 0f, 1f))));
    }
    let _e198 = uv[1u];
    let _e201 = unnamed.B_U.ghostY0_;
    let _e205 = unnamed.B_U.ghostY1_;
    let _e208 = unnamed.B_U.ghostY0_;
    v_2 = clamp(((_e198 - _e201) / max((_e205 - _e208), 0.001f)), 0f, 1f);
    let _e213 = v_2;
    let _e215 = v_2;
    k = (0.45f + ((0.45f * _e213) * _e215));
    let _e218 = uv;
    let _e219 = textureSampleLevel(T_d1T, fxLin, _e218, 0f);
    let _e221 = uv;
    let _e222 = textureSampleLevel(T_d2T, fxLin, _e221, 0f);
    let _e224 = k;
    D = clamp((1.08f * mix(_e219.x, _e222.x, _e224)), 0f, 1f);
    let _e230 = unnamed.B_U.kind;
    if (_e230 > 1.5f) {
        let _e232 = fxPal_u0028_();
        let _e235 = unnamed_1.D2_BLK[_e232];
        local_1 = (_e235 * 0.96f);
    } else {
        let _e237 = fxPal_u0028_();
        let _e240 = unnamed_1.PAL_FL[_e237];
        local_1 = ((_e240 * 1.25f) + vec3(0.012f));
    }
    let _e244 = local_1;
    fl = _e244;
    let _e245 = fl;
    let _e246 = uv;
    let _e247 = textureSampleLevel(T_wrapT, fxLin, _e246, 0f);
    let _e251 = r;
    sh = min((_e245 + (_e247.xyz * 0.06f)), _e251);
    let _e253 = D;
    let _e256 = unnamed.B_U.sil;
    o = ((_e253 * pow(clamp(_e256, 0f, 1f), 0.65f)) * 0.97f);
    let _e261 = gid;
    let _e263 = r;
    param_17 = _e263;
    let _e264 = fxS2L_u0028_vf3_u003b((&param_17));
    let _e265 = sh;
    param_18 = _e265;
    let _e266 = fxS2L_u0028_vf3_u003b((&param_18));
    let _e267 = o;
    param_19 = mix(_e264, _e266, vec3(_e267));
    let _e270 = fxL2S_u0028_vf3_u003b((&param_19));
    textureStore(T_outT, bitcast<vec2<i32>>(_e261), vec4<f32>(_e270.x, _e270.y, _e270.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
