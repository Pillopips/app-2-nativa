var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(6)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_pkT: texture_2d<f32>;
@group(0) @binding(1)
var T_ypT: texture_2d<f32>;
@group(0) @binding(2)
var T_openT: texture_2d<f32>;
@group(0) @binding(4)
var T_skyT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
@group(0) @binding(5)
var T_sky2T: texture_2d<f32>;
@group(0) @binding(3)
var T_workB: texture_2d<f32>;

fn fmod_u0028_f1_u003b_f1_u003b(a: ptr<function, f32>, b: ptr<function, f32>) -> f32 {
    let _e50 = (*a);
    let _e51 = (*b);
    let _e52 = (*a);
    let _e53 = (*b);
    return (_e50 - (_e51 * trunc((_e52 / _e53))));
}

fn fxRgb2Hsv_u0028_vf3_u003b(s: ptr<function, vec3<f32>>) -> vec3<f32> {
    var mx: f32;
    var mn: f32;
    var d: f32;
    var h: f32;
    var param: f32;
    var param_1: f32;
    var sat: f32;
    var local: f32;

    let _e58 = (*s)[0u];
    let _e60 = (*s)[1u];
    let _e62 = (*s)[2u];
    mx = max(_e58, max(_e60, _e62));
    let _e66 = (*s)[0u];
    let _e68 = (*s)[1u];
    let _e70 = (*s)[2u];
    mn = min(_e66, min(_e68, _e70));
    let _e73 = mx;
    let _e74 = mn;
    d = ((_e73 - _e74) + 0.000001f);
    let _e77 = mx;
    let _e79 = (*s)[0u];
    if (_e77 == _e79) {
        let _e82 = (*s)[1u];
        let _e84 = (*s)[2u];
        let _e86 = d;
        param = (((_e82 - _e84) / _e86) + 6f);
        param_1 = 6f;
        let _e89 = fmod_u0028_f1_u003b_f1_u003b((&param), (&param_1));
        h = _e89;
    } else {
        let _e90 = mx;
        let _e92 = (*s)[1u];
        if (_e90 == _e92) {
            let _e95 = (*s)[2u];
            let _e97 = (*s)[0u];
            let _e99 = d;
            h = (((_e95 - _e97) / _e99) + 2f);
        } else {
            let _e103 = (*s)[0u];
            let _e105 = (*s)[1u];
            let _e107 = d;
            h = (((_e103 - _e105) / _e107) + 4f);
        }
    }
    let _e110 = mx;
    if (_e110 > 0.000001f) {
        let _e112 = mx;
        let _e113 = mn;
        let _e115 = mx;
        local = ((_e112 - _e113) / (_e115 + 0.000001f));
    } else {
        local = 0f;
    }
    let _e118 = local;
    sat = _e118;
    let _e119 = h;
    let _e121 = sat;
    let _e122 = mx;
    return vec3<f32>((_e119 * 60f), _e121, _e122);
}

fn fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b(a_1: ptr<function, f32>, b_1: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
    var t: f32;

    let _e52 = (*x);
    let _e53 = (*a_1);
    let _e55 = (*b_1);
    let _e56 = (*a_1);
    t = clamp(((_e52 - _e53) / (_e55 - _e56)), 0f, 1f);
    let _e60 = t;
    let _e61 = t;
    let _e63 = t;
    return ((_e60 * _e61) * (3f - (2f * _e63)));
}

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b_2: u32;
    var phi_68_: bool;

    let _e50 = (*v);
    b_2 = bitcast<u32>(_e50);
    let _e52 = b_2;
    if ((_e52 & 2139095040u) != 2139095040u) {
        let _e55 = (*v);
        return _e55;
    }
    let _e56 = b_2;
    let _e58 = ((_e56 & 8388607u) == 0u);
    phi_68_ = _e58;
    if _e58 {
        let _e59 = b_2;
        phi_68_ = ((_e59 >> u32(31i)) == 0u);
    }
    let _e64 = phi_68_;
    return select(0f, 1f, _e64);
}

fn fxClean_u0028_vf3_u003b(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param_2: f32;
    var param_3: f32;
    var param_4: f32;

    let _e53 = (*c)[0u];
    param_2 = _e53;
    let _e54 = fxClean1_u0028_f1_u003b((&param_2));
    let _e56 = (*c)[1u];
    param_3 = _e56;
    let _e57 = fxClean1_u0028_f1_u003b((&param_3));
    let _e59 = (*c)[2u];
    param_4 = _e59;
    let _e60 = fxClean1_u0028_f1_u003b((&param_4));
    return vec3<f32>(_e54, _e57, _e60);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv: vec2<f32>;
    var pk: vec3<f32>;
    var param_5: vec3<f32>;
    var yp: f32;
    var op: f32;
    var k: f32;
    var param_6: f32;
    var param_7: f32;
    var param_8: f32;
    var param_9: f32;
    var param_10: f32;
    var param_11: f32;
    var param_12: f32;
    var param_13: f32;
    var param_14: f32;
    var hs: vec3<f32>;
    var param_15: vec3<f32>;
    var param_16: vec3<f32>;
    var red: f32;
    var param_17: f32;
    var param_18: f32;
    var param_19: f32;
    var green: f32;
    var param_20: f32;
    var param_21: f32;
    var param_22: f32;
    var param_23: f32;
    var param_24: f32;
    var param_25: f32;
    var own: f32;
    var param_26: f32;
    var param_27: f32;
    var param_28: f32;
    var c_1: vec3<f32>;
    var phi_230_: bool;

    let _e83 = gl_GlobalInvocationID_1;
    gid = _e83.xy;
    let _e86 = gid[0u];
    let _e87 = textureDimensions(T_outT);
    let _e91 = (_e86 >= bitcast<u32>(vec2<i32>(_e87).x));
    phi_230_ = _e91;
    if !(_e91) {
        let _e94 = gid[1u];
        let _e95 = textureDimensions(T_outT);
        phi_230_ = (_e94 >= bitcast<u32>(vec2<i32>(_e95).y));
    }
    let _e101 = phi_230_;
    if _e101 {
        return;
    }
    let _e102 = gid;
    let _e106 = textureDimensions(T_outT);
    let _e111 = textureDimensions(T_outT);
    uv = ((vec2<f32>(_e102) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e106).x)), f32(bitcast<u32>(vec2<i32>(_e111).y))));
    let _e118 = gid;
    let _e120 = textureLoad(T_pkT, bitcast<vec2<i32>>(_e118), 0i);
    param_5 = _e120.xyz;
    let _e122 = fxClean_u0028_vf3_u003b((&param_5));
    pk = max(_e122, vec3<f32>(0f, 0f, 0f));
    let _e124 = gid;
    let _e126 = textureLoad(T_ypT, bitcast<vec2<i32>>(_e124), 0i);
    yp = _e126.x;
    let _e128 = gid;
    let _e130 = textureLoad(T_openT, bitcast<vec2<i32>>(_e128), 0i);
    op = _e130.x;
    let _e132 = yp;
    let _e133 = op;
    param_6 = 0.3f;
    param_7 = 0.6f;
    let _e138 = yp;
    param_8 = _e138;
    let _e139 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_6), (&param_7), (&param_8));
    let _e141 = yp;
    let _e142 = op;
    param_9 = 2.2f;
    param_10 = 4.2f;
    param_11 = (_e141 / (_e142 + 0.04f));
    let _e145 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_9), (&param_10), (&param_11));
    k = ((max((max((_e132 - _e133), 0f) - 0.18f), 0f) * _e139) * _e145);
    let _e147 = uv;
    let _e148 = textureSampleLevel(T_skyT, fxLin, _e147, 0f);
    let _e152 = uv;
    let _e153 = textureSampleLevel(T_sky2T, fxLin, _e152, 0f);
    param_12 = 0.02f;
    param_13 = 0.3f;
    param_14 = _e153.x;
    let _e155 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_12), (&param_13), (&param_14));
    let _e158 = k;
    k = (_e158 * ((1f - clamp(_e148.x, 0f, 1f)) * (1f - _e155)));
    let _e160 = uv;
    let _e161 = textureSampleLevel(T_workB, fxLin, _e160, 0f);
    param_15 = _e161.xyz;
    let _e163 = fxClean_u0028_vf3_u003b((&param_15));
    param_16 = clamp(_e163, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
    let _e165 = fxRgb2Hsv_u0028_vf3_u003b((&param_16));
    hs = _e165;
    let _e167 = hs[0u];
    let _e169 = hs[0u];
    param_17 = 18f;
    param_18 = 32f;
    param_19 = min(_e167, (360f - _e169));
    let _e172 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_17), (&param_18), (&param_19));
    red = (1f - _e172);
    param_20 = 85f;
    param_21 = 110f;
    let _e175 = hs[0u];
    param_22 = _e175;
    let _e176 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_20), (&param_21), (&param_22));
    param_23 = 165f;
    param_24 = 185f;
    let _e178 = hs[0u];
    param_25 = _e178;
    let _e179 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_23), (&param_24), (&param_25));
    green = (_e176 * (1f - _e179));
    param_26 = 0.35f;
    param_27 = 0.65f;
    let _e183 = hs[1u];
    param_28 = _e183;
    let _e184 = fxSstep_u0028_f1_u003b_f1_u003b_f1_u003b((&param_26), (&param_27), (&param_28));
    let _e185 = red;
    let _e186 = green;
    own = (_e184 * max(_e185, _e186));
    let _e189 = pk;
    let _e191 = pk[0u];
    let _e193 = pk[1u];
    let _e195 = pk[2u];
    let _e201 = own;
    c_1 = mix(vec3<f32>(1f, 0.6f, 0.17f), (_e189 / vec3(max(max(_e191, max(_e193, _e195)), 0.001f))), vec3(_e201));
    let _e204 = gid;
    let _e206 = c_1;
    let _e207 = k;
    let _e208 = (_e206 * _e207);
    let _e209 = k;
    textureStore(T_outT, bitcast<vec2<i32>>(_e204), vec4<f32>(_e208.x, _e208.y, _e208.z, _e209));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
