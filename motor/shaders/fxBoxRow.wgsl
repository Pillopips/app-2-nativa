struct BB0_ {
    B_r: i32,
}

@group(0) @binding(0)
var T_src: texture_2d<f32>;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(1)
var T_dst: texture_storage_2d<rgba16float,write>;

fn fxClean1_u0028_f1_u003b(v: ptr<function, f32>) -> f32 {
    var b: u32;
    var phi_51_: bool;

    let _e21 = (*v);
    b = bitcast<u32>(_e21);
    let _e23 = b;
    if ((_e23 & 2139095040u) != 2139095040u) {
        let _e26 = (*v);
        return _e26;
    }
    let _e27 = b;
    let _e29 = ((_e27 & 8388607u) == 0u);
    phi_51_ = _e29;
    if _e29 {
        let _e30 = b;
        phi_51_ = ((_e30 >> u32(31i)) == 0u);
    }
    let _e35 = phi_51_;
    return select(0f, 1f, _e35);
}

fn fxClean_u0028_vf3_u003b(c: ptr<function, vec3<f32>>) -> vec3<f32> {
    var param: f32;
    var param_1: f32;
    var param_2: f32;

    let _e24 = (*c)[0u];
    param = _e24;
    let _e25 = fxClean1_u0028_f1_u003b((&param));
    let _e27 = (*c)[1u];
    param_1 = _e27;
    let _e28 = fxClean1_u0028_f1_u003b((&param_1));
    let _e30 = (*c)[2u];
    param_2 = _e30;
    let _e31 = fxClean1_u0028_f1_u003b((&param_2));
    return vec3<f32>(_e25, _e28, _e31);
}

fn fxRead4_u0028_vu2_u003b(p: ptr<function, vec2<u32>>) -> vec4<f32> {
    var c_1: vec4<f32>;
    var param_3: vec3<f32>;
    var param_4: f32;

    let _e23 = (*p);
    let _e25 = textureLoad(T_src, bitcast<vec2<i32>>(_e23), 0i);
    c_1 = _e25;
    let _e26 = c_1;
    param_3 = _e26.xyz;
    let _e28 = fxClean_u0028_vf3_u003b((&param_3));
    let _e30 = c_1[3u];
    param_4 = _e30;
    let _e31 = fxClean1_u0028_f1_u003b((&param_4));
    return vec4<f32>(_e28.x, _e28.y, _e28.z, _e31);
}

fn main_1() {
    var gid: u32;
    var W: i32;
    var H: i32;
    var y: u32;
    var acc: vec4<f32>;
    var i: i32;
    var param_5: vec2<u32>;
    var inv: f32;
    var x: i32;
    var param_6: vec2<u32>;
    var param_7: vec2<u32>;

    let _e31 = gl_GlobalInvocationID_1[0u];
    gid = _e31;
    let _e32 = textureDimensions(T_src, 0i);
    W = bitcast<i32>(bitcast<u32>(vec2<i32>(_e32).x));
    let _e37 = textureDimensions(T_src, 0i);
    H = bitcast<i32>(bitcast<u32>(vec2<i32>(_e37).y));
    let _e42 = gid;
    let _e44 = H;
    if (bitcast<i32>(_e42) >= _e44) {
        return;
    }
    let _e46 = gid;
    y = _e46;
    acc = vec4<f32>(0f, 0f, 0f, 0f);
    let _e48 = unnamed.B_r;
    i = -(_e48);
    loop {
        let _e50 = i;
        let _e52 = unnamed.B_r;
        if (_e50 <= _e52) {
            let _e54 = i;
            let _e55 = W;
            let _e59 = y;
            param_5 = vec2<u32>(bitcast<u32>(clamp(_e54, 0i, (_e55 - 1i))), _e59);
            let _e61 = fxRead4_u0028_vu2_u003b((&param_5));
            let _e62 = acc;
            acc = (_e62 + _e61);
            continue;
        } else {
            break;
        }
        continuing {
            let _e64 = i;
            i = (_e64 + 1i);
        }
    }
    let _e67 = unnamed.B_r;
    inv = (1f / f32(((2i * _e67) + 1i)));
    x = 0i;
    loop {
        let _e72 = x;
        let _e73 = W;
        if (_e72 < _e73) {
            let _e75 = x;
            let _e77 = y;
            let _e80 = acc;
            let _e81 = inv;
            textureStore(T_dst, bitcast<vec2<i32>>(vec2<u32>(bitcast<u32>(_e75), _e77)), (_e80 * _e81));
            let _e83 = x;
            let _e85 = unnamed.B_r;
            let _e88 = W;
            let _e92 = y;
            param_6 = vec2<u32>(bitcast<u32>(min(((_e83 + _e85) + 1i), (_e88 - 1i))), _e92);
            let _e94 = fxRead4_u0028_vu2_u003b((&param_6));
            let _e95 = acc;
            acc = (_e95 + _e94);
            let _e97 = x;
            let _e99 = unnamed.B_r;
            let _e103 = y;
            param_7 = vec2<u32>(bitcast<u32>(max((_e97 - _e99), 0i)), _e103);
            let _e105 = fxRead4_u0028_vu2_u003b((&param_7));
            let _e106 = acc;
            acc = (_e106 - _e105);
            continue;
        } else {
            break;
        }
        continuing {
            let _e108 = x;
            x = (_e108 + 1i);
        }
    }
    return;
}

@compute @workgroup_size(8, 1, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
