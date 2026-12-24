//! Comprobación de colores en el propio aparato: compara unas ediciones con lo que da el código original del iPhone (motor/pruebas/muestras.py).
use crate::{edicion::Edicion, gpu::R, sesion::Sesion};
macro_rules! m { ($($f:literal),*) => { [$(include_bytes!(concat!("../muestras/", $f, ".png"))),*] } }
static FOTO: &[u8] = include_bytes!("../muestras/foto.png");
static ESPERADO: [&[u8]; 9] = m!["0", "1", "2", "3", "4", "5", "6", "7", "8"];

/// (diferencia media, diferencia máxima) de cada edición, en niveles de 0 a 255.
pub fn comprueba() -> R<Vec<(String, f32, u8)>> {
    let c: Vec<serde_json::Value> = serde_json::from_str(include_str!("../muestras/casos.json")).map_err(|e| e.to_string())?; let mut s = Sesion::abre(FOTO.to_vec(), 2048)?; let mut o = vec![];
    for (e, b) in c.iter().zip(ESPERADO) {
        let r = image::load_from_memory(b).map_err(|e| e.to_string())?.into_rgb8();
        let (a, x) = s.vista(&Edicion::de_json(&e.to_string()), false, false, |p, _, _| { let (mut t, mut x) = (0u64, 0u8); for (p, q) in p.chunks_exact(4).zip(r.pixels()) { for k in 0..3 { let d = p[k].abs_diff(q[k]); t += d as u64; x = x.max(d); } } (t as f32 / (r.len() as f32), x) })?;
        o.push((e["filterId"].as_str().unwrap_or("ajustes").to_string(), a, x));
    }
    Ok(o)
}
/// Una línea para enseñar.
pub fn resumen() -> String {
    match comprueba() { Ok(v) => { let (n, a, x) = v.iter().max_by_key(|x| x.2).unwrap().clone(); if x <= 4 { format!("Colores: iguales que en el iPhone ({} pruebas, diferencia máxima {x} de 255)", v.len()) } else { format!("Colores: ALGO DISTINTO en «{n}» (media {a:.2}, máxima {x})") } } Err(e) => format!("Colores: no se han podido comprobar ({e})") }
}
/// Busca a la persona de la muestra: qué parte de la foto ocupa (la prueba de que las redes van bien en esta gráfica).
pub fn sujeto() -> R<f32> { let mut s = Sesion::abre(FOTO.to_vec(), 2048)?; s.sujeto()?; Ok(s.sujeto_ocupa()) }
