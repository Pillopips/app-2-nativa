//! Puente con la interfaz (Kotlin): com.pillopips.editor2.Motor. Las sesiones viajan como un número.
use crate::{datos::datos, edicion::Edicion, gpu::gpu, sesion::Sesion};
use jni::{objects::{JByteArray, JByteBuffer, JObject, JString}, sys::{jboolean, jbyteArray, jfloatArray, jint, jlong, jstring}, JNIEnv};
use std::{panic::{catch_unwind, AssertUnwindSafe}, ptr::null_mut, sync::Mutex};

type S = Mutex<Sesion>;
fn lanza<T>(env: &mut JNIEnv, r: std::thread::Result<Result<T, String>>, mal: T) -> T {
    let m = match r { Ok(Ok(v)) => return v, Ok(Err(e)) => e, Err(p) => p.downcast_ref::<String>().cloned().or_else(|| p.downcast_ref::<&str>().map(|s| s.to_string())).unwrap_or_else(|| "fallo del motor".into()) };
    let _ = env.throw_new("java/lang/RuntimeException", m); mal
}
fn texto(env: &mut JNIEnv, s: &JString) -> Option<String> { if s.is_null() { None } else { env.get_string(s).ok().map(|s| s.into()) } }
unsafe fn ses<'a>(p: jlong) -> &'a S { &*(p as *const S) }

/// Copia los píxeles al búfer de la interfaz. Devuelve (ancho << 32 | alto), o −(bytes que hacen falta) si no cabe.
fn copia(env: &JNIEnv, b: &JByteBuffer, p: &[u8], w: u32, h: u32) -> Result<jlong, String> {
    let n = env.get_direct_buffer_capacity(b).map_err(|e| e.to_string())?; if n < p.len() { return Ok(-(p.len() as jlong)); }
    let d = env.get_direct_buffer_address(b).map_err(|e| e.to_string())?; unsafe { std::ptr::copy_nonoverlapping(p.as_ptr(), d, p.len()); } Ok(((w as i64) << 32) | h as i64)
}

#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_nombre(mut env: JNIEnv, _o: JObject) -> jstring {
    let r = catch_unwind(|| gpu().map(|g| g.nombre())); let s = lanza(&mut env, r, String::new()); env.new_string(s).map(|s| s.into_raw()).unwrap_or(null_mut())
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_abre(mut env: JNIEnv, _o: JObject, b: JByteArray, lado: jint) -> jlong {
    let v = env.convert_byte_array(&b).map_err(|e| e.to_string());
    let r = catch_unwind(AssertUnwindSafe(|| Sesion::abre(v?, lado as u32).map(|s| Box::into_raw(Box::new(Mutex::new(s))) as jlong))); lanza(&mut env, r, 0)
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_cierra(_env: JNIEnv, _o: JObject, s: jlong) { if s != 0 { drop(unsafe { Box::from_raw(s as *mut S) }); } }

/// Ancho, alto, 1 si es P3 y 1 si se ha tenido que reducir.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_medidas(env: JNIEnv, _o: JObject, s: jlong) -> jfloatArray {
    let Ok(s) = unsafe { ses(s) }.lock() else { return null_mut() }; let v = [s.w as f32, s.h as f32, s.p3 as i32 as f32, s.reducida as i32 as f32];
    env.new_float_array(4).and_then(|a| env.set_float_array_region(&a, 0, &v).map(|_| a.into_raw())).unwrap_or(null_mut())
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_vista(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString, todo: jboolean, b: JByteBuffer) -> jlong {
    let j = texto(&mut env, &ed).unwrap_or_default(); let e2 = unsafe { env.unsafe_clone() };
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); s.vista(&Edicion::de_json(&j), todo != 0, |p, w, h| copia(&e2, &b, p, w, h))? })); lanza(&mut env, r, 0)
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_miniatura(mut env: JNIEnv, _o: JObject, s: jlong, id: JString, b: JByteBuffer) -> jlong {
    let id = texto(&mut env, &id); let e2 = unsafe { env.unsafe_clone() };
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); s.miniatura(id.as_deref(), |p, w, h| copia(&e2, &b, p, w, h))? })); lanza(&mut env, r, 0)
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_exporta(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString, png: jboolean, q: jint) -> jbyteArray {
    let j = texto(&mut env, &ed).unwrap_or_default();
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); s.exporta(&Edicion::de_json(&j), png != 0, q.clamp(1, 100) as u8) }));
    let v = lanza(&mut env, r, vec![]); if v.is_empty() { return null_mut(); } env.byte_array_from_slice(&v).map(|a| a.into_raw()).unwrap_or(null_mut())
}
/// Recorte que se aplica: ancho, alto y centro, en píxeles de la foto completa.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_recorte(mut env: JNIEnv, _o: JObject, w: jint, h: jint, ed: JString) -> jfloatArray {
    let j = texto(&mut env, &ed).unwrap_or_default(); let r = Edicion::de_json(&j).geo.recorte(w as f32, h as f32, false);
    env.new_float_array(4).and_then(|a| env.set_float_array_region(&a, 0, &[r.0, r.1, r.2, r.3]).map(|_| a.into_raw())).unwrap_or(null_mut())
}
/// 0 = el filtro no tiene Carácter, 1 = Carácter, 2 = Carácter y Calidez.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_subajustes(mut env: JNIEnv, _o: JObject, id: JString) -> jint {
    texto(&mut env, &id).map_or(0, |i| { let s = datos().subajustes(&i); s.0 as jint + s.1 as jint })
}
/// Las tablas de la app (params, filters, looks, ui, icons), en JSON.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_tabla(mut env: JNIEnv, _o: JObject, n: JString) -> jstring {
    let n = texto(&mut env, &n).unwrap_or_default(); env.new_string(crate::datos::json(&n)).map(|s| s.into_raw()).unwrap_or(null_mut())
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_comprueba(mut env: JNIEnv, _o: JObject) -> jstring {
    let r = catch_unwind(|| Ok(crate::muestras::resumen())); let s = lanza(&mut env, r, String::new()); env.new_string(s).map(|s| s.into_raw()).unwrap_or(null_mut())
}
