//! Prueba desde la terminal: editor2-prueba foto.jpg salida.png '{"filterId":"…"}' [lado]
use editor2::{edicion::Edicion, gpu::gpu, sesion::Sesion};
use std::time::Instant;
fn main() {
    let a: Vec<String> = std::env::args().collect(); let t = Instant::now(); println!("{}", gpu().map(|g| g.nombre()).unwrap_or_else(|e| e)); println!("arranque {:?}", t.elapsed());
    if a.len() < 3 { println!("{}", editor2::muestras::resumen()); for (n, m, x) in editor2::muestras::comprueba().unwrap() { println!("  {n}: media {m:.3}, máxima {x}"); } return; }
    let t = Instant::now(); let mut s = Sesion::abre(std::fs::read(&a[1]).unwrap(), a.get(4).and_then(|v| v.parse().ok()).unwrap_or(2048)).unwrap(); println!("abrir {}x{} p3={} {:?}", s.w, s.h, s.p3, t.elapsed()); let t = Instant::now(); if let Some(l) = s.la_luna().unwrap() { println!("luna en {:.3},{:.3} r={:.4} {:?}", l.x, l.y, l.r, t.elapsed()); }
    let e = Edicion::de_json(&a[3]);
    if a[2].ends_with(".jpg") { let t = Instant::now(); let b = s.exporta(&e, false, 95).unwrap(); println!("exportar {:?} · {} KB", t.elapsed(), b.len() / 1024); std::fs::write(&a[2], b).unwrap(); return; }
    for i in 0..4 { let t = Instant::now(); s.vista(&e, false, |p, w, h| if i == 3 { image::save_buffer(&a[2], p, w, h, image::ColorType::Rgba8).unwrap() }).unwrap(); println!("vista {i} {:?}", t.elapsed()); }
}
