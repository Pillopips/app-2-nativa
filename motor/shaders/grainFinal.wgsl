struct FinP {
    T: i32,
    R1_: i32,
    R2_: i32,
    pad: i32,
    sig1_: f32,
    sig2_: f32,
    w2_: f32,
    invN: f32,
    clump: f32,
    clumpN: f32,
    outl: f32,
    outlN: f32,
    platy: f32,
    platyN: f32,
    q0_: f32,
    q1_: f32,
}

struct BB0_ {
    B_p: FinP,
}

var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(0)
var T_h1_: texture_2d<f32>;
@group(0) @binding(1)
var T_h2_: texture_2d<f32>;
@group(0) @binding(2)
var T_cl: texture_2d<f32>;
@group(0) @binding(3)
var T_o: texture_storage_2d<rgba16float,write>;

fn main_1() {
    var gid: vec2<u32>;
    var pp: vec2<i32>;
    var a1_: vec4<f32>;
    var a2_: vec4<f32>;
    var s1_: f32;
    var s2_: f32;
    var i1_: f32;
    var i2_: f32;
    var R: i32;
    var k: i32;
    var y: i32;
    var fk: f32;
    var w: f32;
    var w_1: f32;
    var z: vec4<f32>;

    let _e51 = gl_GlobalInvocationID_1;
    gid = _e51.xy;
    let _e53 = gid;
    pp = bitcast<vec2<i32>>(_e53);
    a1_ = vec4<f32>(0f, 0f, 0f, 0f);
    a2_ = vec4<f32>(0f, 0f, 0f, 0f);
    s1_ = 0f;
    s2_ = 0f;
    let _e57 = unnamed.B_p.sig1_;
    let _e60 = unnamed.B_p.sig1_;
    i1_ = (0.5f / (_e57 * _e60));
    let _e65 = unnamed.B_p.sig2_;
    let _e68 = unnamed.B_p.sig2_;
    i2_ = (0.5f / (_e65 * _e68));
    let _e73 = unnamed.B_p.R1_;
    let _e76 = unnamed.B_p.R2_;
    R = max(_e73, _e76);
    let _e78 = R;
    k = -(_e78);
    loop {
        let _e80 = k;
        let _e81 = R;
        if (_e80 <= _e81) {
            let _e84 = pp[1u];
            let _e85 = k;
            let _e89 = unnamed.B_p.T;
            y = ((_e84 + _e85) & (_e89 - 1i));
            let _e92 = k;
            fk = f32(_e92);
            let _e94 = k;
            let _e98 = unnamed.B_p.R1_;
            if (abs(_e94) <= _e98) {
                let _e100 = fk;
                let _e102 = fk;
                let _e104 = i1_;
                w = exp(((-(_e100) * _e102) * _e104));
                let _e107 = w;
                let _e109 = pp[0u];
                let _e111 = y;
                let _e115 = textureLoad(T_h1_, bitcast<vec2<i32>>(vec2<u32>(bitcast<u32>(_e109), bitcast<u32>(_e111))), 0i);
                let _e117 = a1_;
                a1_ = (_e117 + (_e115 * _e107));
                let _e119 = w;
                let _e120 = s1_;
                s1_ = (_e120 + _e119);
            }
            let _e122 = k;
            let _e126 = unnamed.B_p.R2_;
            if (abs(_e122) <= _e126) {
                let _e128 = fk;
                let _e130 = fk;
                let _e132 = i2_;
                w_1 = exp(((-(_e128) * _e130) * _e132));
                let _e135 = w_1;
                let _e137 = pp[0u];
                let _e139 = y;
                let _e143 = textureLoad(T_h2_, bitcast<vec2<i32>>(vec2<u32>(bitcast<u32>(_e137), bitcast<u32>(_e139))), 0i);
                let _e145 = a2_;
                a2_ = (_e145 + (_e143 * _e135));
                let _e147 = w_1;
                let _e148 = s2_;
                s2_ = (_e148 + _e147);
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e150 = k;
            k = (_e150 + 1i);
        }
    }
    let _e152 = a1_;
    let _e153 = s1_;
    let _e158 = unnamed.B_p.w2_;
    let _e159 = a2_;
    let _e160 = s2_;
    let _e167 = unnamed.B_p.invN;
    z = (((_e152 / vec4(_e153)) + ((_e159 / vec4(_e160)) * _e158)) * _e167);
    let _e171 = unnamed.B_p.clump;
    if (_e171 > 0f) {
        let _e174 = z[0u];
        let _e177 = unnamed.B_p.clump;
        let _e178 = gid;
        let _e180 = textureLoad(T_cl, bitcast<vec2<i32>>(_e178), 0i);
        let _e186 = unnamed.B_p.clumpN;
        z[0u] = ((_e174 + (_e177 * _e180.x)) * _e186);
    }
    let _e189 = z;
    z = clamp(_e189, vec4<f32>(-4f, -4f, -4f, -4f), vec4<f32>(4f, 4f, 4f, 4f));
    let _e191 = z;
    let _e194 = unnamed.B_p.outl;
    let _e196 = z;
    let _e197 = z;
    let _e199 = z;
    let _e201 = z;
    let _e208 = unnamed.B_p.outlN;
    z = clamp(((_e191 + ((((_e196 * _e197) * _e199) - (_e201 * 3f)) * (_e194 * 0.25f))) * _e208), vec4<f32>(-5f, -5f, -5f, -5f), vec4<f32>(5f, 5f, 5f, 5f));
    let _e211 = gid;
    let _e213 = z;
    let _e216 = unnamed.B_p.platy;
    let _e217 = z;
    let _e219 = z;
    let _e221 = z;
    let _e226 = unnamed.B_p.platyN;
    textureStore(T_o, bitcast<vec2<i32>>(_e211), ((_e213 - (((_e217 * _e216) * _e219) * _e221)) * _e226));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
