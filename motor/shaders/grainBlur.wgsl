struct BlurP {
    T: i32,
    dx: i32,
    dy: i32,
    R: i32,
    sig: f32,
    scale: f32,
    p0_: f32,
    p1_: f32,
}

struct BB0_ {
    B_p: BlurP,
}

var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(0)
var T_s: texture_2d<f32>;
@group(0) @binding(1)
var T_o: texture_storage_2d<rgba16float,write>;

fn main_1() {
    var gid: vec2<u32>;
    var pp: vec2<i32>;
    var a: vec4<f32>;
    var sum: f32;
    var inv: f32;
    var mask: vec2<i32>;
    var k: i32;
    var fk: f32;
    var w: f32;

    let _e25 = gl_GlobalInvocationID_1;
    gid = _e25.xy;
    let _e27 = gid;
    pp = bitcast<vec2<i32>>(_e27);
    a = vec4<f32>(0f, 0f, 0f, 0f);
    sum = 0f;
    let _e31 = unnamed.B_p.sig;
    let _e34 = unnamed.B_p.sig;
    inv = (0.5f / (_e31 * _e34));
    let _e39 = unnamed.B_p.T;
    mask = vec2((_e39 - 1i));
    let _e44 = unnamed.B_p.R;
    k = -(_e44);
    loop {
        let _e46 = k;
        let _e49 = unnamed.B_p.R;
        if (_e46 <= _e49) {
            let _e51 = k;
            fk = f32(_e51);
            let _e53 = fk;
            let _e55 = fk;
            let _e57 = inv;
            w = exp(((-(_e53) * _e55) * _e57));
            let _e60 = w;
            let _e61 = pp;
            let _e64 = unnamed.B_p.dx;
            let _e67 = unnamed.B_p.dy;
            let _e69 = k;
            let _e73 = mask;
            let _e77 = textureLoad(T_s, bitcast<vec2<i32>>(bitcast<vec2<u32>>(((_e61 + (vec2<i32>(_e64, _e67) * vec2(_e69))) & _e73))), 0i);
            let _e79 = a;
            a = (_e79 + (_e77 * _e60));
            let _e81 = w;
            let _e82 = sum;
            sum = (_e82 + _e81);
            continue;
        } else {
            break;
        }
        continuing {
            let _e84 = k;
            k = (_e84 + 1i);
        }
    }
    let _e86 = gid;
    let _e88 = a;
    let _e89 = sum;
    let _e94 = unnamed.B_p.scale;
    textureStore(T_o, bitcast<vec2<i32>>(_e86), ((_e88 / vec4(_e89)) * _e94));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
