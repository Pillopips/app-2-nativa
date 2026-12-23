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
@group(0) @binding(1)
var T_maskT: texture_2d<f32>;
@group(2) @binding(0)
var fxLin: sampler;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d<rgba16float,write>;
@group(0) @binding(0)
var T_gT: texture_2d<f32>;

fn fxPersonSoft_u0028_vf2_u003b_f1_u003b(uv: ptr<function, vec2<f32>>, r: ptr<function, f32>) -> f32 {
    var d: vec2<f32>;
    var s: f32;
    var j: i32;
    var i: i32;
    var w: f32;
    var local: f32;

    let _e32 = unnamed.B_U.hasMask;
    if (_e32 < 0.5f) {
        return 0f;
    }
    let _e34 = (*r);
    let _e35 = (*r);
    let _e38 = unnamed.B_U.workW;
    let _e42 = unnamed.B_U.workH;
    d = vec2<f32>(_e34, ((_e35 * _e38) / _e42));
    s = 0f;
    j = -1i;
    loop {
        let _e45 = j;
        if (_e45 <= 1i) {
            i = -1i;
            loop {
                let _e47 = i;
                if (_e47 <= 1i) {
                    let _e49 = i;
                    let _e51 = j;
                    if ((_e49 == 0i) && (_e51 == 0i)) {
                        local = 0.2f;
                    } else {
                        let _e54 = i;
                        let _e56 = j;
                        local = select(0.075f, 0.125f, ((_e54 == 0i) || (_e56 == 0i)));
                    }
                    let _e60 = local;
                    w = _e60;
                    let _e61 = w;
                    let _e62 = (*uv);
                    let _e63 = i;
                    let _e65 = j;
                    let _e68 = d;
                    let _e71 = textureSampleLevel(T_maskT, fxLin, (_e62 + (vec2<f32>(f32(_e63), f32(_e65)) * _e68)), 0f);
                    let _e74 = s;
                    s = (_e74 + (_e61 * _e71.x));
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e76 = i;
                    i = (_e76 + 1i);
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e78 = j;
            j = (_e78 + 1i);
        }
    }
    let _e80 = s;
    return clamp(_e80, 0f, 1f);
}

fn main_1() {
    var gid: vec2<u32>;
    var uv_1: vec2<f32>;
    var k: f32;
    var param: vec2<f32>;
    var param_1: f32;
    var phi_150_: bool;

    let _e27 = gl_GlobalInvocationID_1;
    gid = _e27.xy;
    let _e30 = gid[0u];
    let _e31 = textureDimensions(T_outT);
    let _e35 = (_e30 >= bitcast<u32>(vec2<i32>(_e31).x));
    phi_150_ = _e35;
    if !(_e35) {
        let _e38 = gid[1u];
        let _e39 = textureDimensions(T_outT);
        phi_150_ = (_e38 >= bitcast<u32>(vec2<i32>(_e39).y));
    }
    let _e45 = phi_150_;
    if _e45 {
        return;
    }
    let _e46 = gid;
    let _e50 = textureDimensions(T_outT);
    let _e55 = textureDimensions(T_outT);
    uv_1 = ((vec2<f32>(_e46) + vec2(0.5f)) / vec2<f32>(f32(bitcast<u32>(vec2<i32>(_e50).x)), f32(bitcast<u32>(vec2<i32>(_e55).y))));
    let _e62 = uv_1;
    param = _e62;
    param_1 = 0.0012f;
    let _e63 = fxPersonSoft_u0028_vf2_u003b_f1_u003b((&param), (&param_1));
    let _e66 = unnamed.B_U.sharp;
    k = (1f - (_e63 * _e66));
    let _e69 = gid;
    let _e71 = gid;
    let _e73 = textureLoad(T_gT, bitcast<vec2<i32>>(_e71), 0i);
    let _e75 = k;
    let _e76 = (_e73.xyz * _e75);
    let _e77 = k;
    textureStore(T_outT, bitcast<vec2<i32>>(_e69), vec4<f32>(_e76.x, _e76.y, _e76.z, _e77));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
