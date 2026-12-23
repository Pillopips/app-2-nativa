struct DzBakeP {
    texW: f32,
    texH: f32,
    dstW: f32,
    dstH: f32,
    rad: f32,
    kind: f32,
    dirX: f32,
    dirY: f32,
    bloom: f32,
    peak: f32,
    thr: f32,
    slice: f32,
}

struct BB0_ {
    B_p: DzBakeP,
}

@group(0) @binding(0)
var T_src: texture_2d<f32>;
@group(2) @binding(0)
var dzbS: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(1)
var T_pk: texture_storage_2d<rgba16float,write>;

fn dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b(uv: ptr<function, vec2<f32>>, o: ptr<function, vec2<f32>>, lod: ptr<function, f32>, ts: ptr<function, vec2<f32>>) -> vec3<f32> {
    var q: vec2<f32>;

    let _e34 = (*uv);
    let _e36 = (*o)[0u];
    let _e38 = (*o)[1u];
    let _e41 = (*ts);
    q = (_e34 + (vec2<f32>(_e36, -(_e38)) / _e41));
    let _e44 = q;
    let _e45 = (*lod);
    let _e46 = textureSampleLevel(T_src, dzbS, _e44, _e45);
    return clamp(_e46.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn main_1() {
    var gid: vec2<u32>;
    var dst: vec2<f32>;
    var ts_1: vec2<f32>;
    var uv_1: vec2<f32>;
    var tl: f32;
    var b: f32;
    var l0_: f32;
    var param: vec2<f32>;
    var param_1: vec2<f32>;
    var param_2: f32;
    var param_3: vec2<f32>;
    var pkv: f32;
    var ri: i32;
    var rho: f32;
    var lodr: f32;
    var mx: f32;
    var k: i32;
    var a: f32;
    var o_1: vec2<f32>;
    var param_4: vec2<f32>;
    var param_5: vec2<f32>;
    var param_6: f32;
    var param_7: vec2<f32>;
    var phi_94_: bool;

    let _e52 = gl_GlobalInvocationID_1;
    gid = _e52.xy;
    let _e56 = unnamed.B_p.dstW;
    let _e59 = unnamed.B_p.dstH;
    dst = vec2<f32>(_e56, _e59);
    let _e62 = gid[0u];
    let _e65 = dst[0u];
    let _e66 = (f32(_e62) >= _e65);
    phi_94_ = _e66;
    if !(_e66) {
        let _e69 = gid[1u];
        let _e72 = dst[1u];
        phi_94_ = (f32(_e69) >= _e72);
    }
    let _e75 = phi_94_;
    if _e75 {
        return;
    }
    let _e78 = unnamed.B_p.texW;
    let _e81 = unnamed.B_p.texH;
    ts_1 = vec2<f32>(_e78, _e81);
    let _e83 = gid;
    let _e87 = dst;
    uv_1 = ((vec2<f32>(_e83) + vec2(0.5f)) / _e87);
    let _e90 = ts_1[0u];
    let _e92 = ts_1[1u];
    tl = max(_e90, _e92);
    let _e94 = tl;
    let _e96 = dst[0u];
    let _e98 = dst[1u];
    b = max(0f, log2((_e94 / max(_e96, _e98))));
    let _e103 = b;
    let _e105 = uv_1;
    param = _e105;
    param_1 = vec2<f32>(0f, 0f);
    param_2 = (_e103 + 0.5f);
    let _e106 = ts_1;
    param_3 = _e106;
    let _e107 = dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b((&param), (&param_1), (&param_2), (&param_3));
    l0_ = dot(_e107, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    pkv = 0f;
    ri = 0i;
    loop {
        let _e109 = ri;
        if (_e109 < 2i) {
            let _e111 = ri;
            let _e114 = tl;
            rho = (select(0.034f, 0.014f, (_e111 == 0i)) * _e114);
            let _e116 = b;
            let _e117 = ri;
            lodr = (_e116 + select(2.2f, 1f, (_e117 == 0i)));
            mx = 0f;
            k = 0i;
            loop {
                let _e121 = k;
                if (_e121 < 8i) {
                    let _e123 = k;
                    a = ((f32(_e123) * 0.7853982f) + 0.3f);
                    let _e127 = rho;
                    let _e128 = a;
                    let _e130 = a;
                    o_1 = (vec2<f32>(cos(_e128), sin(_e130)) * _e127);
                    let _e134 = mx;
                    let _e135 = uv_1;
                    param_4 = _e135;
                    let _e136 = o_1;
                    param_5 = _e136;
                    let _e137 = lodr;
                    param_6 = _e137;
                    let _e138 = ts_1;
                    param_7 = _e138;
                    let _e139 = dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b((&param_4), (&param_5), (&param_6), (&param_7));
                    mx = max(_e134, dot(_e139, vec3<f32>(0.2126f, 0.7152f, 0.0722f)));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e142 = k;
                    k = (_e142 + 1i);
                }
            }
            let _e144 = pkv;
            let _e145 = l0_;
            let _e146 = mx;
            pkv = max(_e144, (_e145 - _e146));
            continue;
        } else {
            break;
        }
        continuing {
            let _e149 = ri;
            ri = (_e149 + 1i);
        }
    }
    let _e151 = gid;
    let _e153 = pkv;
    let _e155 = l0_;
    textureStore(T_pk, bitcast<vec2<i32>>(_e151), vec4<f32>(clamp(_e153, 0f, 1f), clamp(_e155, 0f, 1f), 0f, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
