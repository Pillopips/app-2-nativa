//! El texto de los marcos Escáner y Tira 35 mm: la película, los números de fotograma y los datos de la foto. Lo mismo que FrameText.swift.
//! La letra del iPhone (Courier New) no se puede repartir; aquí va Courier Prime, que es libre (OFL, en motor/fuentes) y ocupa lo mismo.
use ab_glyph::{point, Font, FontRef, Glyph, GlyphId, PxScale, ScaleFont};

pub const ANCHO: usize = 4096;
pub const ALTO: usize = 256;
static LETRA: &[u8] = include_bytes!("../fuentes/CourierPrime-Bold.ttf");
/// Películas: el nombre del borde y el color del texto.
const PELICULAS: [(&str, [f32; 3]); 12] = [("KODAK PORTRA 400", [1., 0.62, 0.15]), ("KODAK GOLD 200", [1., 0.78, 0.15]), ("KODAK EKTAR 100", [1., 0.6, 0.2]), ("FUJI SUPERIA 400", [0.55, 0.92, 0.4]), ("CINESTILL 800T", [1., 0.5, 0.2]), ("ILFORD HP5 PLUS 400", [0.95, 0.95, 0.9]),
    ("KODAK TRI-X 400", [1., 0.85, 0.3]), ("ILFORD DELTA 100", [0.95, 0.95, 0.9]), ("AGFA VISTA 200", [1., 0.55, 0.15]), ("KODAK T-MAX 400", [1., 0.85, 0.3]), ("FUJICOLOR C200", [0.5, 0.9, 0.45]), ("LOMOGRAPHY 400", [1., 0.7, 0.3])];

/// Lo que se sabe de la foto. `dia` = la fecha del archivo («2026.12.24»), por si la foto no trae la suya.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Ficha { pub nombre: String, pub marca: String, pub modelo: String, pub fecha: String, pub dia: String, pub iso: u32, pub exp: f64, pub f: f64, pub focal: f64 }

fn sin_cero(s: String) -> String { s.strip_suffix(".0").map(|t| t.to_string()).unwrap_or(s) }
fn fijo(x: f64, d: i32) -> String { let p = 10f64.powi(d); let n = (x * p).round(); if d == 0 { format!("{n:.0}") } else { format!("{:.*}", d as usize, n / p) } }
impl Ficha {
    /// La fecha de la foto, o la del archivo.
    fn cuando(&self) -> String {
        if self.fecha.is_empty() { return self.dia.clone(); } let c: Vec<char> = self.fecha.chars().collect();
        if c.len() >= 10 && c[4] == ':' && c[7] == ':' && [0, 1, 2, 3, 5, 6, 8, 9].iter().all(|i| c[*i].is_ascii_digit()) { c[..10].iter().map(|v| if *v == ':' { '.' } else { *v }).collect() } else { self.fecha.clone() }
    }
    fn tiempo(&self, corto: bool) -> Option<String> { (self.exp > 0.).then(|| if self.exp >= 1. { fijo(self.exp, if corto && self.exp >= 10. { 0 } else { 1 }) + "S" } else { format!("1/{}", (1. / self.exp + 0.5).floor()) }) }
    fn diafragma(&self) -> Option<String> { (self.f > 0.).then(|| format!("F{}", sin_cero(fijo(self.f, 1)))) }
    fn objetivo(&self) -> Option<String> { (self.focal > 0.).then(|| sin_cero(fijo(self.focal, if self.focal < 10. { 1 } else { 0 })) + "MM") }
    fn sensible(&self) -> Option<String> { (self.iso > 0).then(|| format!("ISO {}", self.iso)) }
    /// Cámara, ISO, velocidad, diafragma, focal y fecha.
    fn linea(&self) -> String {
        let cam = if !self.marca.is_empty() && !self.modelo.is_empty() && !self.modelo.to_uppercase().starts_with(&self.marca.to_uppercase()) { format!("{} {}", self.marca, self.modelo) } else { self.modelo.clone() }; let cam = cam.trim().to_string();
        let mut p: Vec<String> = [(!cam.is_empty()).then_some(cam), self.sensible(), self.tiempo(true), self.diafragma(), self.objetivo()].into_iter().flatten().collect(); p.push(self.cuando());
        if p.len() < 3 { p.insert(0, self.nombre.clone()); } p.join("   ").to_uppercase()
    }
    /// El último número del nombre del archivo.
    fn numero(&self) -> Option<i64> { self.nombre.split(|c: char| !c.is_ascii_digit()).filter(|s| !s.is_empty()).next_back().and_then(|s| s.parse().ok()) }
}

/// La textura (RGBA de 8 bits, blanco sobre negro; una fila cada 64 píxeles), el ancho útil de cada fila y el color del texto.
pub fn dibuja(m: &Ficha, semilla: i64) -> (Vec<u8>, [f32; 3], [f32; 3]) {
    let mezcla = (semilla.wrapping_mul(2654435761)).rem_euclid(1 << 32) as f64 / 4294967296.; let peli = PELICULAS[(mezcla * 12.) as usize % 12]; let base = m.numero().unwrap_or(1 + semilla.rem_euclid(36));
    let mut dat: Vec<String> = [m.sensible(), m.diafragma(), m.tiempo(false), m.objetivo()].into_iter().flatten().collect(); let linea = m.linea(); if dat.is_empty() { dat.push(m.cuando()); }
    let unidad = format!("▸ {}    ", dat.join("  ▸ ")); let letra = FontRef::try_from_slice(LETRA).expect("la letra de los marcos"); let mut px = vec![0u8; ANCHO * ALTO];
    let mut llena = |fila: usize, f: &dyn Fn(i64) -> String| { let mut t = String::new(); let mut k = 0; while (t.chars().count() as f32) * PASO < 4200. && k < 400 { t += &f(k); k += 1; } escribe(&letra, &mut px, fila, &t); };
    llena(0, &|k| format!("{}   ▸ {n}   ▸ {n}A   ", peli.0, n = base + k)); llena(1, &|k| format!("{unidad}{}    ", base + k)); let w = escribe(&letra, &mut px, 2, &linea);
    (px.iter().flat_map(|v| [*v, *v, *v, 255]).collect(), [ANCHO as f32, ANCHO as f32, w.min(ANCHO as f32)], peli.1)
}
/// Lo que avanza cada letra: 0,6 × 62 px y 3 de separación, como en el iPhone.
const PASO: f32 = 0.6 * 62. + 3.;
fn escribe(letra: &FontRef, px: &mut [u8], fila: usize, t: &str) -> f32 {
    let y0 = (fila * 64 + 50) as f32; let alto = letra.height_unscaled() / letra.units_per_em().unwrap_or(2048.); let e = PxScale::from(62. * alto); let f = letra.as_scaled(e); let mut x = 0f32;
    for c in t.chars() {
        let mut pon = |x: i32, y: i32, v: f32| if x >= 0 && (x as usize) < ANCHO && y >= (fila * 64) as i32 && y < (fila * 64 + 64) as i32 { let p = &mut px[y as usize * ANCHO + x as usize]; *p = (*p).max((v.clamp(0., 1.) * 255. + 0.5) as u8); };
        if c == '▸' {            // no está en la letra: un triángulo del alto de las minúsculas
            for j in 0..30 { for i in 0..26 { let (u, v) = (i as f32 + 0.5, (j as f32 + 0.5 - 15.).abs()); let d = ((22. - u) * 13. / 20. - v).min(u - 2.); pon((x + 5.) as i32 + i, y0 as i32 - 33 + j, d + 0.5); } }
        } else {
            let id: GlyphId = letra.glyph_id(c); let id = if id.0 == 0 && !c.is_whitespace() { letra.glyph_id('?') } else { id }; let dx = (0.6 * 62. - f.h_advance(id)) / 2.; let g: Glyph = id.with_scale_and_position(e, point(x + dx, y0));
            if let Some(o) = letra.outline_glyph(g) { let b = o.px_bounds(); o.draw(|i, j, v| pon(b.min.x as i32 + i as i32, b.min.y as i32 + j as i32, v)); }
        }
        x += PASO; if x > ANCHO as f32 { break; }
    }
    t.chars().count() as f32 * PASO
}
