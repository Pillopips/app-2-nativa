var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(0)
var T_inT: texture_2d<f32>;
@group(0) @binding(1)
var T_outT: texture_storage_2d<rgba16float,write>;

fn main_1() {
    var gid: vec2<u32>;
    var s: vec4<f32>;
    var W: u32;
    var H: u32;
    var y: u32;
    var x: u32;
    var phi_28_: bool;

    let _e17 = gl_GlobalInvocationID_1;
    gid = _e17.xy;
    let _e20 = gid[0u];
    let _e21 = (_e20 > 0u);
    phi_28_ = _e21;
    if !(_e21) {
        let _e24 = gid[1u];
        phi_28_ = (_e24 > 0u);
    }
    let _e27 = phi_28_;
    if _e27 {
        return;
    }
    s = vec4<f32>(0f, 0f, 0f, 0f);
    let _e28 = textureDimensions(T_inT, 0i);
    W = bitcast<u32>(vec2<i32>(_e28).x);
    let _e32 = textureDimensions(T_inT, 0i);
    H = bitcast<u32>(vec2<i32>(_e32).y);
    y = 0u;
    loop {
        let _e36 = y;
        let _e37 = H;
        if (_e36 < _e37) {
            x = 0u;
            loop {
                let _e39 = x;
                let _e40 = W;
                if (_e39 < _e40) {
                    let _e42 = x;
                    let _e43 = y;
                    let _e46 = textureLoad(T_inT, bitcast<vec2<i32>>(vec2<u32>(_e42, _e43)), 0i);
                    let _e47 = s;
                    s = (_e47 + _e46);
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e49 = x;
                    x = (_e49 + u32(1i));
                }
            }
            continue;
        } else {
            break;
        }
        continuing {
            let _e52 = y;
            y = (_e52 + u32(1i));
        }
    }
    let _e55 = gid;
    let _e57 = s;
    let _e58 = W;
    let _e59 = H;
    textureStore(T_outT, bitcast<vec2<i32>>(_e55), (_e57 / vec4(f32((_e58 * _e59)))));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
