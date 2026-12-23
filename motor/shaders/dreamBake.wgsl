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
@group(1) @binding(0)
var<storage> unnamed: BB0_;
@group(0) @binding(1)
var T_pkT: texture_2d<f32>;
var<private> gl_GlobalInvocationID_1: vec3<u32>;
@group(0) @binding(2)
var T_outT: texture_storage_2d_array<rgba16float,write>;

fn dzb_prep_u0028_vf3_u003b_vf2_u003b_vf2_u003b_f1_u003b(s: ptr<function, vec3<f32>>, uv: ptr<function, vec2<f32>>, o: ptr<function, vec2<f32>>, lod: ptr<function, f32>) -> vec3<f32> {
    var ts: vec2<f32>;
    var l: f32;
    var pl: f32;
    var pk: f32;
    var th: f32;
    var k: f32;
    var k_1: f32;

    let _e85 = unnamed.B_p.bloom;
    if (_e85 <= 0f) {
        let _e87 = (*s);
        return _e87;
    }
    let _e90 = unnamed.B_p.texW;
    let _e93 = unnamed.B_p.texH;
    ts = vec2<f32>(_e90, _e93);
    let _e95 = (*s);
    l = dot(_e95, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e97 = (*lod);
    let _e99 = ts[0u];
    let _e101 = ts[1u];
    let _e105 = unnamed.B_p.dstW;
    let _e108 = unnamed.B_p.dstH;
    pl = max(0f, (_e97 - log2((max(_e99, _e101) / max(_e105, _e108)))));
    let _e114 = (*uv);
    let _e116 = (*o)[0u];
    let _e118 = (*o)[1u];
    let _e121 = ts;
    let _e124 = pl;
    let _e125 = textureSampleLevel(T_pkT, dzbS, (_e114 + (vec2<f32>(_e116, -(_e118)) / _e121)), _e124);
    pk = _e125.x;
    let _e129 = unnamed.B_p.peak;
    if (_e129 > 0.5f) {
        let _e133 = unnamed.B_p.thr;
        th = mix(0.25f, 0.85f, _e133);
        let _e135 = pk;
        let _e137 = th;
        let _e139 = th;
        let _e141 = l;
        k = (smoothstep(0.03f, 0.22f, _e135) * smoothstep((_e137 - 0.2f), (_e139 + 0.15f), _e141));
        let _e144 = (*s);
        let _e145 = k;
        let _e149 = unnamed.B_p.bloom;
        return ((_e144 * _e145) * (1f + (_e149 * 32f)));
    }
    let _e153 = pk;
    let _e155 = l;
    k_1 = (smoothstep(0.2f, 0.52f, _e153) * smoothstep(0.45f, 0.85f, _e155));
    let _e158 = (*s);
    let _e161 = unnamed.B_p.bloom;
    let _e163 = k_1;
    return (_e158 * (1f + ((_e161 * 24f) * _e163)));
}

fn dzb_wt_u0028_vf3_u003b(s_1: ptr<function, vec3<f32>>) -> f32 {
    var l_1: f32;

    let _e76 = unnamed.B_p.peak;
    if (_e76 > 0.5f) {
        return 1f;
    }
    let _e78 = (*s_1);
    l_1 = dot(_e78, vec3<f32>(0.2126f, 0.7152f, 0.0722f));
    let _e82 = unnamed.B_p.bloom;
    let _e84 = l_1;
    let _e86 = l_1;
    let _e88 = l_1;
    return (1f + ((((_e82 * 9f) * _e84) * _e86) * _e88));
}

fn dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b(uv_1: ptr<function, vec2<f32>>, o_1: ptr<function, vec2<f32>>, lod_1: ptr<function, f32>, ts_1: ptr<function, vec2<f32>>) -> vec3<f32> {
    var q: vec2<f32>;

    let _e77 = (*uv_1);
    let _e79 = (*o_1)[0u];
    let _e81 = (*o_1)[1u];
    let _e84 = (*ts_1);
    q = (_e77 + (vec2<f32>(_e79, -(_e81)) / _e84));
    let _e87 = q;
    let _e88 = (*lod_1);
    let _e89 = textureSampleLevel(T_src, dzbS, _e87, _e88);
    return clamp(_e89.xyz, vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
}

fn dzb_hash_u0028_vf2_u003b(pIn: ptr<function, vec2<f32>>) -> f32 {
    var p: vec2<f32>;

    let _e74 = (*pIn);
    p = fract((_e74 * vec2<f32>(443.897f, 441.423f)));
    let _e77 = p;
    let _e78 = p;
    let _e83 = p;
    p = (_e83 + vec2(dot(_e77, (_e78.yx + vec2(19.19f)))));
    let _e87 = p[0u];
    let _e89 = p[1u];
    let _e92 = p[0u];
    return fract(((_e87 + _e89) * _e92));
}

fn main_1() {
    var gid: vec2<u32>;
    var dst: vec2<f32>;
    var ts_2: vec2<f32>;
    var fc: vec2<f32>;
    var uv_2: vec2<f32>;
    var rot: f32;
    var param: vec2<f32>;
    var R: f32;
    var kind: i32;
    var dir: vec2<f32>;
    var acc: vec3<f32>;
    var ws: f32;
    var lod_2: f32;
    var i: i32;
    var t: f32;
    var param_1: vec2<f32>;
    var o_2: vec2<f32>;
    var s_2: vec3<f32>;
    var param_2: vec2<f32>;
    var param_3: vec2<f32>;
    var param_4: f32;
    var param_5: vec2<f32>;
    var w: f32;
    var param_6: vec3<f32>;
    var param_7: vec3<f32>;
    var param_8: vec2<f32>;
    var param_9: vec2<f32>;
    var param_10: f32;
    var rho: f32;
    var lod_3: f32;
    var k_2: i32;
    var cen: vec2<f32>;
    var local: vec2<f32>;
    var local_1: vec2<f32>;
    var kw: f32;
    var local_2: f32;
    var j: i32;
    var u: f32;
    var a: f32;
    var o_3: vec2<f32>;
    var s_3: vec3<f32>;
    var param_11: vec2<f32>;
    var param_12: vec2<f32>;
    var param_13: f32;
    var param_14: vec2<f32>;
    var w_1: f32;
    var param_15: vec3<f32>;
    var param_16: vec3<f32>;
    var param_17: vec2<f32>;
    var param_18: vec2<f32>;
    var param_19: f32;
    var i_1: i32;
    var u_1: f32;
    var a_1: f32;
    var w2_: f32;
    var r: f32;
    var sg: f32;
    var local_3: f32;
    var lod_4: f32;
    var o_4: vec2<f32>;
    var s_4: vec3<f32>;
    var param_20: vec2<f32>;
    var param_21: vec2<f32>;
    var param_22: f32;
    var param_23: vec2<f32>;
    var w_2: f32;
    var param_24: vec3<f32>;
    var param_25: vec3<f32>;
    var param_26: vec2<f32>;
    var param_27: vec2<f32>;
    var param_28: f32;
    var phi_273_: bool;

    let _e143 = gl_GlobalInvocationID_1;
    gid = _e143.xy;
    let _e147 = unnamed.B_p.dstW;
    let _e150 = unnamed.B_p.dstH;
    dst = vec2<f32>(_e147, _e150);
    let _e153 = gid[0u];
    let _e156 = dst[0u];
    let _e157 = (f32(_e153) >= _e156);
    phi_273_ = _e157;
    if !(_e157) {
        let _e160 = gid[1u];
        let _e163 = dst[1u];
        phi_273_ = (f32(_e160) >= _e163);
    }
    let _e166 = phi_273_;
    if _e166 {
        return;
    }
    let _e169 = unnamed.B_p.texW;
    let _e172 = unnamed.B_p.texH;
    ts_2 = vec2<f32>(_e169, _e172);
    let _e175 = gid[0u];
    let _e179 = dst[1u];
    let _e181 = gid[1u];
    fc = vec2<f32>((f32(_e175) + 0.5f), ((_e179 - f32(_e181)) - 0.5f));
    let _e186 = gid;
    let _e190 = dst;
    uv_2 = ((vec2<f32>(_e186) + vec2(0.5f)) / _e190);
    let _e192 = fc;
    param = _e192;
    let _e193 = dzb_hash_u0028_vf2_u003b((&param));
    rot = (_e193 * 6.2831855f);
    let _e197 = unnamed.B_p.rad;
    R = max(_e197, 0f);
    let _e201 = unnamed.B_p.kind;
    kind = i32((_e201 + 0.5f));
    let _e206 = unnamed.B_p.dirX;
    let _e209 = unnamed.B_p.dirY;
    dir = vec2<f32>(_e206, _e209);
    acc = vec3<f32>(0f, 0f, 0f);
    ws = 0f;
    let _e211 = kind;
    if (_e211 == 2i) {
        let _e213 = R;
        lod_2 = max(0f, (log2(max(((2f * _e213) / 44f), 0.00000001f)) + 0.3f));
        i = 0i;
        loop {
            let _e220 = i;
            if (_e220 < 44i) {
                let _e222 = i;
                let _e225 = fc;
                let _e226 = i;
                param_1 = (_e225 + vec2(f32(_e226)));
                let _e230 = dzb_hash_u0028_vf2_u003b((&param_1));
                t = (((((f32(_e222) + 0.5f) + ((_e230 - 0.5f) * 0.9f)) / 44f) * 2f) - 1f);
                let _e237 = dir;
                let _e238 = t;
                let _e239 = R;
                o_2 = (_e237 * (_e238 * _e239));
                let _e242 = uv_2;
                param_2 = _e242;
                let _e243 = o_2;
                param_3 = _e243;
                let _e244 = lod_2;
                param_4 = _e244;
                let _e245 = ts_2;
                param_5 = _e245;
                let _e246 = dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b((&param_2), (&param_3), (&param_4), (&param_5));
                s_2 = _e246;
                let _e247 = s_2;
                param_6 = _e247;
                let _e248 = dzb_wt_u0028_vf3_u003b((&param_6));
                w = _e248;
                let _e249 = s_2;
                param_7 = _e249;
                let _e250 = uv_2;
                param_8 = _e250;
                let _e251 = o_2;
                param_9 = _e251;
                let _e252 = lod_2;
                param_10 = _e252;
                let _e253 = dzb_prep_u0028_vf3_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_7), (&param_8), (&param_9), (&param_10));
                let _e254 = w;
                let _e256 = acc;
                acc = (_e256 + (_e253 * _e254));
                let _e258 = w;
                let _e259 = ws;
                ws = (_e259 + _e258);
                continue;
            } else {
                break;
            }
            continuing {
                let _e261 = i;
                i = (_e261 + 1i);
            }
        }
    } else {
        let _e263 = kind;
        if (_e263 == 3i) {
            let _e265 = R;
            rho = max(1f, (0.14f * _e265));
            let _e268 = rho;
            lod_3 = max(0f, log2((_e268 * 0.55f)));
            k_2 = 0i;
            loop {
                let _e272 = k_2;
                if (_e272 < 3i) {
                    let _e274 = k_2;
                    if (_e274 == 0i) {
                        local = vec2<f32>(0f, 0f);
                    } else {
                        let _e276 = k_2;
                        if (_e276 == 1i) {
                            let _e278 = dir;
                            let _e279 = R;
                            local_1 = (_e278 * _e279);
                        } else {
                            let _e281 = dir;
                            let _e283 = R;
                            local_1 = ((-(_e281) * _e283) * 0.55f);
                        }
                        let _e286 = local_1;
                        local = _e286;
                    }
                    let _e287 = local;
                    cen = _e287;
                    let _e288 = k_2;
                    if (_e288 == 0i) {
                        local_2 = 0.46f;
                    } else {
                        let _e290 = k_2;
                        local_2 = select(0.2f, 0.34f, (_e290 == 1i));
                    }
                    let _e293 = local_2;
                    kw = _e293;
                    j = 0i;
                    loop {
                        let _e294 = j;
                        if (_e294 < 12i) {
                            let _e296 = j;
                            u = ((f32(_e296) + 0.5f) / 12f);
                            let _e300 = j;
                            let _e303 = rot;
                            let _e305 = k_2;
                            a = (((f32(_e300) * 2.3999631f) + _e303) + f32(_e305));
                            let _e308 = cen;
                            let _e309 = rho;
                            let _e310 = u;
                            let _e313 = a;
                            let _e315 = a;
                            o_3 = (_e308 + (vec2<f32>(cos(_e313), sin(_e315)) * (_e309 * sqrt(_e310))));
                            let _e320 = uv_2;
                            param_11 = _e320;
                            let _e321 = o_3;
                            param_12 = _e321;
                            let _e322 = lod_3;
                            param_13 = _e322;
                            let _e323 = ts_2;
                            param_14 = _e323;
                            let _e324 = dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b((&param_11), (&param_12), (&param_13), (&param_14));
                            s_3 = _e324;
                            let _e325 = s_3;
                            param_15 = _e325;
                            let _e326 = dzb_wt_u0028_vf3_u003b((&param_15));
                            let _e327 = kw;
                            w_1 = (_e326 * _e327);
                            let _e329 = s_3;
                            param_16 = _e329;
                            let _e330 = uv_2;
                            param_17 = _e330;
                            let _e331 = o_3;
                            param_18 = _e331;
                            let _e332 = lod_3;
                            param_19 = _e332;
                            let _e333 = dzb_prep_u0028_vf3_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_16), (&param_17), (&param_18), (&param_19));
                            let _e334 = w_1;
                            let _e336 = acc;
                            acc = (_e336 + (_e333 * _e334));
                            let _e338 = w_1;
                            let _e339 = ws;
                            ws = (_e339 + _e338);
                            continue;
                        } else {
                            break;
                        }
                        continuing {
                            let _e341 = j;
                            j = (_e341 + 1i);
                        }
                    }
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e343 = k_2;
                    k_2 = (_e343 + 1i);
                }
            }
        } else {
            i_1 = 0i;
            loop {
                let _e345 = i_1;
                if (_e345 < 88i) {
                    let _e347 = i_1;
                    u_1 = ((f32(_e347) + 0.5f) / 88f);
                    let _e351 = i_1;
                    let _e354 = rot;
                    a_1 = ((f32(_e351) * 2.3999631f) + _e354);
                    w2_ = 1f;
                    let _e356 = kind;
                    if (_e356 == 1i) {
                        let _e358 = R;
                        let _e359 = u_1;
                        r = (_e358 * sqrt(_e359));
                        let _e362 = r;
                        let _e363 = R;
                        w2_ = (0.75f + (0.5f * smoothstep(0.6f, 1f, (_e362 / max(_e363, 0.001f)))));
                    } else {
                        let _e369 = kind;
                        if (_e369 == 4i) {
                            let _e371 = i_1;
                            if ((_e371 & 1i) == 0i) {
                                let _e374 = R;
                                local_3 = (0.32f * _e374);
                            } else {
                                let _e376 = R;
                                local_3 = (0.8f * _e376);
                            }
                            let _e378 = local_3;
                            sg = _e378;
                            let _e379 = sg;
                            let _e380 = u_1;
                            r = (_e379 * sqrt((-2f * log((1f - (_e380 * 0.985f))))));
                        } else {
                            let _e387 = R;
                            let _e389 = u_1;
                            r = ((0.45f * _e387) * sqrt((-2f * log((1f - (_e389 * 0.985f))))));
                        }
                    }
                    let _e396 = r;
                    let _e398 = R;
                    lod_4 = max(0f, log2(max(max((0.34f * _e396), (0.17f * _e398)), 0.00000001f)));
                    let _e404 = r;
                    let _e405 = a_1;
                    let _e407 = a_1;
                    o_4 = (vec2<f32>(cos(_e405), sin(_e407)) * _e404);
                    let _e411 = uv_2;
                    param_20 = _e411;
                    let _e412 = o_4;
                    param_21 = _e412;
                    let _e413 = lod_4;
                    param_22 = _e413;
                    let _e414 = ts_2;
                    param_23 = _e414;
                    let _e415 = dzb_tap_u0028_vf2_u003b_vf2_u003b_f1_u003b_vf2_u003b((&param_20), (&param_21), (&param_22), (&param_23));
                    s_4 = _e415;
                    let _e416 = s_4;
                    param_24 = _e416;
                    let _e417 = dzb_wt_u0028_vf3_u003b((&param_24));
                    let _e418 = w2_;
                    w_2 = (_e417 * _e418);
                    let _e420 = s_4;
                    param_25 = _e420;
                    let _e421 = uv_2;
                    param_26 = _e421;
                    let _e422 = o_4;
                    param_27 = _e422;
                    let _e423 = lod_4;
                    param_28 = _e423;
                    let _e424 = dzb_prep_u0028_vf3_u003b_vf2_u003b_vf2_u003b_f1_u003b((&param_25), (&param_26), (&param_27), (&param_28));
                    let _e425 = w_2;
                    let _e427 = acc;
                    acc = (_e427 + (_e424 * _e425));
                    let _e429 = w_2;
                    let _e430 = ws;
                    ws = (_e430 + _e429);
                    continue;
                } else {
                    break;
                }
                continuing {
                    let _e432 = i_1;
                    i_1 = (_e432 + 1i);
                }
            }
        }
    }
    let _e434 = gid;
    let _e435 = bitcast<vec2<i32>>(_e434);
    let _e438 = unnamed.B_p.slice;
    let _e444 = vec3<i32>(_e435.x, _e435.y, bitcast<i32>(u32((_e438 + 0.5f))));
    let _e445 = acc;
    let _e446 = ws;
    let _e449 = (_e445 / vec3(max(_e446, 0.0001f)));
    textureStore(T_outT, vec2<i32>(_e444.x, _e444.y), i32(_e444.z), vec4<f32>(_e449.x, _e449.y, _e449.z, 1f));
    return;
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gl_GlobalInvocationID: vec3<u32>) {
    gl_GlobalInvocationID_1 = gl_GlobalInvocationID;
    main_1();
}
