//! Puente con la interfaz (Kotlin): com.pillopips.editor2.Motor. Las sesiones viajan como un número.
use crate::{datos::datos, edicion::Edicion, foto, gpu::gpu, sesion::Sesion};
use jni::{objects::{JByteArray, JByteBuffer, JFloatArray, JObject, JString}, sys::{jboolean, jbyteArray, jfloat, jfloatArray, jint, jlong, jstring}, JNIEnv};
use std::{panic::{catch_unwind, AssertUnwindSafe}, ptr::null_mut, sync::{atomic::{AtomicU32, Ordering}, Mutex}};

type S = Mutex<Sesion>;
fn lanza<T>(env: &mut JNIEnv, r: std::thread::Result<Result<T, String>>, mal: T) -> T {
    let m = match r { Ok(Ok(v)) => return v, Ok(Err(e)) => e, Err(p) => p.downcast_ref::<String>().cloned().or_else(|| p.downcast_ref::<&str>().map(|s| s.to_string())).unwrap_or_else(|| "fallo del motor".into()) };
    let _ = env.throw_new("java/lang/RuntimeException", m); mal
}
fn texto(env: &mut JNIEnv, s: &JString) -> Option<String> { if s.is_null() { None } else { env.get_string(s).ok().map(|s| s.into()) } }
fn lista(env: &JNIEnv, v: &[f32]) -> jfloatArray { env.new_float_array(v.len() as i32).and_then(|a| env.set_float_array_region(&a, 0, v).map(|_| a.into_raw())).unwrap_or(null_mut()) }
unsafe fn ses<'a>(p: jlong) -> &'a S { &*(p as *const S) }

/// Cuenta lo que se está haciendo (solo lo mira la prueba automática).
static HACIENDO: AtomicU32 = AtomicU32::new(0);
struct Trabajo; impl Trabajo { fn nuevo() -> Trabajo { HACIENDO.fetch_add(1, Ordering::SeqCst); Trabajo } } impl Drop for Trabajo { fn drop(&mut self) { HACIENDO.fetch_sub(1, Ordering::SeqCst); } }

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
    let _t = Trabajo::nuevo(); let v = env.convert_byte_array(&b).map_err(|e| e.to_string());
    let r = catch_unwind(AssertUnwindSafe(|| Sesion::abre(v?, lado as u32).map(|s| Box::into_raw(Box::new(Mutex::new(s))) as jlong))); lanza(&mut env, r, 0)
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_cierra(_env: JNIEnv, _o: JObject, s: jlong) { if s != 0 { drop(unsafe { Box::from_raw(s as *mut S) }); } }

/// Ancho, alto, 1 si es P3, 1 si se ha tenido que reducir y qué es (0, foto normal; 1, RAW; 2, el JPG de la cámara de un RAW que no se sabe leer).
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_medidas(env: JNIEnv, _o: JObject, s: jlong) -> jfloatArray {
    let Ok(s) = unsafe { ses(s) }.lock() else { return null_mut() }; let v = [s.w as f32, s.h as f32, s.p3 as i32 as f32, s.reducida as i32 as f32, s.clase as f32];
    env.new_float_array(5).and_then(|a| env.set_float_array_region(&a, 0, &v).map(|_| a.into_raw())).unwrap_or(null_mut())
}
/// ¿Es un RAW? Basta con el principio del archivo.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_esRaw(env: JNIEnv, _o: JObject, b: JByteArray) -> jboolean { env.convert_byte_array(&b).map_or(false, |v| crate::crudo::es_raw(&v)) as jboolean }
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_vista(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString, todo: jboolean, rapida: jint, b: JByteBuffer) -> jlong {
    let _t = Trabajo::nuevo(); let j = texto(&mut env, &ed).unwrap_or_default(); let e2 = unsafe { env.unsafe_clone() };
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); s.vista(&Edicion::de_json(&j), todo != 0, rapida.clamp(0, 2) as u8, |p, w, h| copia(&e2, &b, p, w, h))? })); lanza(&mut env, r, 0)
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_miniatura(mut env: JNIEnv, _o: JObject, s: jlong, id: JString, b: JByteBuffer) -> jlong {
    let _t = Trabajo::nuevo(); let id = texto(&mut env, &id); let e2 = unsafe { env.unsafe_clone() };
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); s.miniatura(id.as_deref(), |p, w, h| copia(&e2, &b, p, w, h))? })); lanza(&mut env, r, 0)
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_exporta(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString, png: jboolean, q: jint) -> jbyteArray {
    let j = texto(&mut env, &ed).unwrap_or_default();
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); s.exporta(&Edicion::de_json(&j), png != 0, q.clamp(1, 100) as u8) }));
    let v = lanza(&mut env, r, vec![]); if v.is_empty() { return null_mut(); } env.byte_array_from_slice(&v).map(|a| a.into_raw()).unwrap_or(null_mut())
}
/// Dónde están las fotos de las capas.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_carpetaCapas(mut env: JNIEnv, _o: JObject, d: JString) { if let Some(d) = texto(&mut env, &d) { crate::sesion::carpeta_fotos(&d); } }
/// Una foto preparada para ir encima de otra: derecha, en sRGB y a lo sumo de `lado` píxeles, en JPG.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_paraCapa(mut env: JNIEnv, _o: JObject, b: JByteArray, lado: jint, calidad: jint) -> jbyteArray {
    let v = env.convert_byte_array(&b).map_err(|e| e.to_string()); let r = catch_unwind(AssertUnwindSafe(|| foto::para_capa(&v?, lado as u32, calidad.clamp(1, 100) as u8))); let v = lanza(&mut env, r, vec![]); if v.is_empty() { return null_mut(); } env.byte_array_from_slice(&v).map(|a| a.into_raw()).unwrap_or(null_mut())
}
/// Pincel: `xy` = puntos de la vista (0…1). El primero, con `empieza`, abre un trazo.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_pinta(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString, xy: JFloatArray, empieza: jboolean, tam: jfloat, oscurece: jboolean) {
    let _t = Trabajo::nuevo(); let j = texto(&mut env, &ed).unwrap_or_default(); let mut v = vec![0f32; env.get_array_length(&xy).unwrap_or(0) as usize]; let _ = env.get_float_array_region(&xy, 0, &mut v);
    let r = catch_unwind(AssertUnwindSafe(|| { let mut s = unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()); let e = Edicion::de_json(&j); let mut v = &v[..]; if empieza != 0 && v.len() > 1 { s.pincel_empieza(&e, v[0], v[1], tam, oscurece != 0); v = &v[2..]; } s.pincel_mueve(&e, v); Ok(()) })); lanza(&mut env, r, ())
}
/// Termina el trazo como versión `v` de lo pintado (negativo: lo descarta).
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_acabaTrazo(_env: JNIEnv, _o: JObject, s: jlong, v: jint) { let _ = catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).pincel_acaba(v))); }
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_borraTrazos(_env: JNIEnv, _o: JObject, s: jlong, v: jint) { let _ = catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).pincel_borra(v))); }
/// Lo pintado en la versión `v`, para guardarlo con la foto. Vacío si no hay nada.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_mascara(mut env: JNIEnv, _o: JObject, s: jlong, v: jint) -> jbyteArray {
    let r = catch_unwind(AssertUnwindSafe(|| Ok(unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).mascara(v)))); let v = lanza(&mut env, r, vec![]); env.byte_array_from_slice(&v).map(|a| a.into_raw()).unwrap_or(null_mut())
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_ponMascara(env: JNIEnv, _o: JObject, s: jlong, b: JByteArray) -> jboolean {
    let Ok(v) = env.convert_byte_array(&b) else { return 0 }; catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).pon_mascara(&v))).unwrap_or(false) as jboolean
}
/// Cómo se llama el archivo y de qué día es: sale en los marcos con texto. `orig` = el archivo tal cual, si lo que se abrió ya venía en píxeles (HEIC en Android).
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_nombra(mut env: JNIEnv, _o: JObject, s: jlong, nombre: JString, dia: JString, orig: JByteArray) {
    let o = if orig.is_null() { None } else { env.convert_byte_array(&orig).ok() };
    let (n, d) = (texto(&mut env, &nombre).unwrap_or_default(), texto(&mut env, &dia).unwrap_or_default()); let _ = catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).nombra(&n, &d, o.as_deref())));
}
fn con_aros(l: &crate::luna::Luna) -> Vec<f32> { [l.x, l.y, l.r].into_iter().chain((-6..=6).map(|t| l.aro(t as f32))).collect() }
/// La luna de esta edición: centro (fracción de la foto), radio (fracción del lado largo) y hasta dónde llega la zona, en radios, con «Tamaño» de -6 a 6 (13 números). Vacío si no hay.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_luna(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString) -> jfloatArray {
    let _t = Trabajo::nuevo(); let j = texto(&mut env, &ed).unwrap_or_default();
    let r = catch_unwind(AssertUnwindSafe(|| { let e = Edicion::de_json(&j); unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).luna_de(&e).map(|l| l.map_or(vec![], |l| con_aros(&l))) })); let v = lanza(&mut env, r, vec![]); lista(&env, &v)
}
/// La luna que hay donde se toca: lo mismo y, si no es la que ya veía la app, el sitio que hay que apuntar en la edición. Vacío si ahí no hay ninguna.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_tocaLuna(mut env: JNIEnv, _o: JObject, s: jlong, x: jfloat, y: jfloat) -> jfloatArray {
    let _t = Trabajo::nuevo(); let r = catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).toca_luna(x, y).map(|l| l.map_or(vec![], |(l, en)| [con_aros(&l), en.map_or(vec![], |e| e.to_vec())].concat()))));
    let v = lanza(&mut env, r, vec![]); lista(&env, &v)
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
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_adelanta(mut env: JNIEnv, _o: JObject, s: jlong) -> jboolean {
    let r = catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).adelanta())); lanza(&mut env, r, false) as jboolean
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_trabajando(_env: JNIEnv, _o: JObject) -> jboolean { (HACIENDO.load(Ordering::SeqCst) > 0) as jboolean }
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_mini(mut env: JNIEnv, _o: JObject, b: JByteArray, lado: jint) -> jbyteArray {
    let _t = Trabajo::nuevo(); let v = env.convert_byte_array(&b).map_err(|e| e.to_string()); let r = catch_unwind(AssertUnwindSafe(|| foto::mini(&v?, lado as u32)));
    let v = lanza(&mut env, r, vec![]); if v.is_empty() { return null_mut(); } env.byte_array_from_slice(&v).map(|a| a.into_raw()).unwrap_or(null_mut())
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_fecha(env: JNIEnv, _o: JObject, b: JByteArray) -> jlong {
    let Ok(v) = env.convert_byte_array(&b) else { return 0 }; catch_unwind(|| foto::fecha(&v)).unwrap_or(0) as jlong
}
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_desglose(mut env: JNIEnv, _o: JObject, s: jlong, ed: JString) -> jstring {
    let j = texto(&mut env, &ed).unwrap_or_default(); let r = catch_unwind(AssertUnwindSafe(|| unsafe { ses(s) }.lock().unwrap_or_else(|p| p.into_inner()).desglose(&Edicion::de_json(&j)))); let s = lanza(&mut env, r, String::new()); env.new_string(s).map(|s| s.into_raw()).unwrap_or(null_mut())
}
/// La ventana de Windows de «elegir carpeta». En los demás sistemas no hace nada.
#[no_mangle]
pub extern "system" fn Java_com_pillopips_editor2_Motor_eligeCarpeta(mut env: JNIEnv, _o: JObject, ventana: jlong, titulo: JString) -> jstring {
    let t = texto(&mut env, &titulo).unwrap_or_default(); let r = catch_unwind(|| elige_carpeta(ventana as isize, &t)).ok().flatten(); r.and_then(|s| env.new_string(s).ok()).map(|s| s.into_raw()).unwrap_or(null_mut())
}
#[cfg(windows)]
fn elige_carpeta(ventana: isize, titulo: &str) -> Option<String> {
    use raw_window_handle::*;
    struct V(std::num::NonZeroIsize);
    impl HasWindowHandle for V { fn window_handle(&self) -> Result<WindowHandle<'_>, HandleError> { Ok(unsafe { WindowHandle::borrow_raw(RawWindowHandle::Win32(Win32WindowHandle::new(self.0))) }) } }
    impl HasDisplayHandle for V { fn display_handle(&self) -> Result<DisplayHandle<'_>, HandleError> { Ok(DisplayHandle::windows()) } }
    let mut d = rfd::FileDialog::new().set_title(titulo); if let Some(v) = std::num::NonZeroIsize::new(ventana) { d = d.set_parent(&V(v)); } d.pick_folder().map(|p| p.to_string_lossy().into_owned())
}
#[cfg(not(windows))]
fn elige_carpeta(_: isize, _: &str) -> Option<String> { None }
