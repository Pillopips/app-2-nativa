//! Prueba desde la terminal: editor2-prueba foto.jpg salida.png '{"filterId":"…"}' [lado]
use editor2::{edicion::Edicion, gpu::gpu, sesion::Sesion};
use std::time::Instant;
fn main() {
    let a: Vec<String> = std::env::args().collect(); let t = Instant::now(); println!("{}", gpu().map(|g| g.nombre()).unwrap_or_else(|e| e)); println!("arranque {:?}", t.elapsed());
    if a.get(2).is_some_and(|v| v == "--red") {            // solo la red: entrada.f32 (320 × 320 × 3) → salida.f32
        let v: Vec<f32> = std::fs::read(&a[1]).unwrap().chunks_exact(4).map(|c| f32::from_le_bytes([c[0], c[1], c[2], c[3]])).collect(); let t = Instant::now();
        let o = editor2::red::mascara(gpu().unwrap(), if a[4] == "objetos" { editor2::red::Red::Objetos } else { editor2::red::Red::Personas }, &v).unwrap(); println!("red {:?}", t.elapsed()); std::fs::write(&a[3], bytemuck::cast_slice(&o)).unwrap(); return;
    }
    if a.get(1).is_some_and(|v| v == "--cielo") {          // solo el cielo: ancho alto entrada.f32 salida.f32 [sujeto.f32], como tools/procesador/cielo
        let lee = |f: &String| -> Vec<f32> { std::fs::read(f).unwrap().chunks_exact(4).map(|c| f32::from_le_bytes([c[0], c[1], c[2], c[3]])).collect() }; let (w, h) = (a[2].parse().unwrap(), a[3].parse().unwrap()); let (px, su) = (lee(&a[4]), a.get(6).map(lee).unwrap_or_default()); let t = Instant::now();
        let Some(c) = editor2::cielo::busca(&px, w, h, &su, false) else { println!("sin cielo"); return };
        println!("{} ms horizonte {:.3} luna {} parecido {:.3}", t.elapsed().as_millis(), c.horizonte, (0..w * h).filter(|i| c.luna[i * 4] > 0.5).count(), editor2::cielo::parecido(&px, w, h, &c, &su));
        std::fs::write(&a[5], bytemuck::cast_slice(&[c.loc, c.reach, c.luna].concat())).unwrap(); return;
    }
    if a.get(1).is_some_and(|v| v == "--pincel") {         // solo la máscara: ancho alto trazos.txt salida.f32, como tools/procesador/pincel. Prueba también deshacer, rehacer y guardar
        let (w, h) = (a[2].parse().unwrap(), a[3].parse().unwrap()); let mut m = editor2::pincel::Pincel::nuevo(w, h); let t = Instant::now(); let mut v = 0; let mut antes = vec![];
        for l in std::fs::read_to_string(&a[4]).unwrap().lines() { let c: Vec<&str> = l.split(' ').collect(); let n: Vec<f64> = c[1..].iter().map(|v| v.parse().unwrap()).collect(); antes.push(m.mascara().to_vec()); m.empieza(n[1], n[2], n[0], c[0] == "D"); for p in n[3..].chunks_exact(2) { m.mueve(p[0], p[1]); } v += 1; m.acaba(v); }
        println!("{} trazos {:?}", v, t.elapsed()); let fin = m.mascara().to_vec(); for (i, x) in antes.iter().enumerate().rev() { m.ve_a(i as i32); assert!(m.mascara() == &x[..], "deshacer {i}"); } m.ve_a(v); assert!(m.mascara() == &fin[..], "rehacer");
        m.empieza(5., 5., 40., true); m.mueve(90., 90.); m.cancela(); assert!(m.mascara() == &fin[..], "cancelar"); m.borra(v + 1); assert!(!m.hay()); m.ve_a(v); assert!(m.mascara() == &fin[..] && m.hay(), "deshacer el borrado");
        let q = editor2::pincel::Pincel::lee(&m.guarda(), w, h).unwrap(); let d = q.mascara().iter().zip(&fin).map(|(a, b)| (a - b).abs()).fold(0f32, f32::max); assert!(d < 0.005, "guardar: {d}"); std::fs::write(&a[5], bytemuck::cast_slice(&fin)).unwrap(); return;
    }
    if a.get(1).is_some_and(|v| v == "--luna") {           // solo la luna: ancho alto foto.rgba x y (x < 0: la que ve sola) [valor[/tamaño[/resplandor]] filtro|- intensidad …], como tools/procesador/luna
        let (w, h, px) = (a[2].parse().unwrap(), a[3].parse().unwrap(), std::fs::read(&a[4]).unwrap()); let (x, y): (f32, f32) = (a[5].parse().unwrap(), a[6].parse().unwrap()); let t = Instant::now();
        let Some(l) = (if x >= 0. { editor2::luna::toca(&px, w, h, x, y) } else { editor2::luna::busca(&px, w, h) }) else { println!("sin luna"); return }; println!("{} {} {} {} {} {} {} {} {} {} ms", l.x, l.y, l.r, l.ring, l.p2, l.p10, l.p50, l.p90, l.halo, t.elapsed().as_millis());
        for c in a[7..].chunks_exact(3) { let (t, i) = (editor2::datos::datos().tabla(&c[1], 0., 0.), c[2].parse().unwrap()); let t = t.as_deref(); println!("{}", l.numeros(l.ajusta(t, i), c[0].split('/').next().unwrap().parse().unwrap(), t, i, c[0].split('/').nth(1).map_or(0., |v| v.parse().unwrap()), c[0].split('/').nth(2).map_or(0., |v| v.parse().unwrap())).map(|v| v.to_string()).join(" ")); } return;
    }
    if a.get(1).is_some_and(|v| v == "--texto") {          // solo el texto de los marcos: foto nombre semilla salida.png
        let mut f = editor2::foto::ficha(&std::fs::read(&a[2]).unwrap()); f.nombre = a[3].clone(); f.dia = "2026.12.28".into(); println!("{f:?}"); let (px, w, c) = editor2::texto::dibuja(&f, a[4].parse().unwrap()); println!("{w:?} {c:?}"); image::save_buffer(&a[5], &px, 4096, 256, image::ColorType::Rgba8).unwrap(); return;
    }
    if a.len() < 3 { println!("{}", editor2::muestras::resumen()); for (n, m, x) in editor2::muestras::comprueba().unwrap() { println!("  {n}: media {m:.3}, máxima {x}"); } let t = Instant::now(); println!("Persona: ocupa {:.3} de la foto ({:?})", editor2::muestras::sujeto().unwrap(), t.elapsed()); return; }
    let t = Instant::now(); let mut s = Sesion::abre(std::fs::read(&a[1]).unwrap(), a.get(4).and_then(|v| v.parse().ok()).unwrap_or(2048)).unwrap(); println!("abrir {}x{} p3={} {:?}", s.w, s.h, s.p3, t.elapsed()); let t = Instant::now(); if let Some(l) = s.la_luna().unwrap() { println!("luna en {:.3},{:.3} r={:.4} {:?}", l.x, l.y, l.r, t.elapsed()); }
    if let Ok(d) = std::env::var("CAPAS") { editor2::sesion::carpeta_fotos(&d); } if let Ok(f) = std::env::var("MASCARA") { println!("máscara {}", s.pon_mascara(&std::fs::read(f).unwrap())); } if let Ok(n) = std::env::var("NOMBRE") { s.nombra(&n, "2026.12.28", None); } let e = Edicion::de_json(&a[3]);
    if a[2].ends_with(".jpg") { let t = Instant::now(); let b = s.exporta(&e, false, 95).unwrap(); println!("exportar {:?} · {} KB", t.elapsed(), b.len() / 1024); std::fs::write(&a[2], b).unwrap(); return; }
    let n: usize = std::env::var("VECES").ok().and_then(|v| v.parse().ok()).unwrap_or(4);
    if let Ok(l) = serde_json::from_str::<Vec<serde_json::Value>>(&a[3]) {            // varias ediciones de la misma foto: salida-0.png, salida-1.png…
        for (i, e) in l.iter().enumerate() { let t = Instant::now(); s.vista(&Edicion::de_json(&e.to_string()), false, e["rapida"].as_u64().unwrap_or(0) as u8, |p, w, h| image::save_buffer(a[2].replace(".png", &format!("-{i}.png")), p, w, h, image::ColorType::Rgba8).unwrap()).unwrap(); println!("{i} {:?}", t.elapsed()); } return;
    }
    let rapida: u8 = std::env::var("RAPIDA").ok().and_then(|v| v.parse().ok()).unwrap_or(0); if std::env::var("DESGLOSE").is_ok() { println!("{}", s.desglose(&e).unwrap()); }
    if let Ok(f) = std::env::var("MINI") { let t = Instant::now(); let b = std::fs::read(&a[1]).unwrap(); let m = editor2::foto::mini(&b, 720).unwrap(); println!("mini {} KB {:?} · fecha {}", m.len() / 1024, t.elapsed(), editor2::foto::fecha(&b)); std::fs::write(f, m).unwrap(); }
    for i in 0..n { let t = Instant::now(); s.vista(&e, false, rapida, |p, w, h| if i == n - 1 { image::save_buffer(&a[2], p, w, h, image::ColorType::Rgba8).unwrap() }).unwrap(); println!("vista {i} {:?}", t.elapsed()); }
}
