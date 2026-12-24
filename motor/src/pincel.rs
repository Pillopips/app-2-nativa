//! El pincel de Subexponer y Sobreexponer: lo mismo que BrushMask.swift. Una máscara con signo por píxel (−1 oscurecer … +1 aclarar), de hasta
//! 2048 px de lado largo y sobre la foto ORIGINAL (no gira ni se recorta: los trazos siguen a la foto aunque cambie el recorte).
//! Cada trazo es una versión de la máscara; guarda las losas de 64 × 64 que tocó (antes y después) y así deshacer y rehacer van con el historial.
use crate::gpu::{Gpu, Tex};
use std::{collections::HashMap, io::{Read, Write}};

pub const LARGO: u32 = 2048; const L: usize = 64;
struct Losa { x0: usize, y0: usize, x1: usize, y1: usize, antes: Vec<f32>, despues: Vec<f32> }
/// Lo que se está pintando. `cob` = cobertura por losa; `lado` = lo mismo según por qué lado pasó el pincel (8 lados por píxel, y cuál es el mayor).
struct Trazo { losas: HashMap<(usize, usize), (Losa, Vec<f32>, Vec<u8>)>, recta: Vec<f32>, ultimo: (f64, f64), resto: f64, r: f64, oscurece: bool }
pub struct Pincel { pub w: usize, pub h: usize, f: Vec<f32>, by: Vec<u8>, sucio: Option<(usize, usize)>, tex: Option<Tex>, trazo: Option<Trazo>, partes: HashMap<i32, (i32, Vec<Losa>)>, version: i32, alguno: bool, cambios: u64 }

/// Suavidad del borde: la que lleva la app de iPhone (EditorModel.brushSoft).
const SUAVE: f64 = 1.0; const FUERZA: f32 = 0.2;
/// Diámetro del pincel (0…1 en la barra) en fracción del lado largo del recorte.
pub fn diametro(t: f32) -> f64 { 0.075 * 3.2f64.powf(t as f64) }

/// Con una pasada recta, un píxel que recibe `i / 255` de frente recibe esto (0…255) en diagonal, por delante y por detrás.
fn lados_recta(borde: f64) -> Vec<f32> {
    let w = |d: f64| { let t = ((1. - d) / borde).clamp(0., 1.); t * t * (3. - 2. * t) }; let mut d = 1.0f64;
    (0..256).map(|i| { while d > 0. && w(d) < i as f64 / 255. { d -= 0.002; } (w(2.55 * d.max(0.)) * 255. + 6.) as f32 }).collect()
}

impl Pincel {
    pub fn nuevo(fw: u32, fh: u32) -> Pincel {
        let k = (LARGO as f64 / fw.max(fh) as f64).min(1.); let (w, h) = (((fw as f64 * k).round() as usize).max(1), ((fh as f64 * k).round() as usize).max(1)); let mut by = vec![0u8; w * h * 4]; for p in by.chunks_exact_mut(4) { p[3] = 255; }
        Pincel { w, h, f: vec![0.; w * h], by, sucio: None, tex: None, trazo: None, partes: HashMap::new(), version: 0, alguno: false, cambios: 0 }
    }
    /// ¿Hay algo pintado?
    pub fn hay(&self) -> bool { self.alguno }
    /// Cambia cada vez que cambia la máscara.
    pub fn sello(&self) -> u64 { if self.alguno { self.cambios } else { 0 } }
    pub fn mascara(&self) -> &[f32] { &self.f }

    fn pon(&mut self, i: usize, v: f32) { self.f[i] = v; let p = i * 4; self.by[p] = if v > 0. { (v * 255.).round().min(255.) as u8 } else { 0 }; self.by[p + 1] = if v < 0. { (-v * 255.).round().min(255.) as u8 } else { 0 }; }
    fn ensucia(&mut self, a: usize, b: usize) { self.sucio = Some(self.sucio.map_or((a, b), |(x, y)| (x.min(a), y.max(b)))); self.cambios += 1; }
    fn mira(&mut self) { self.alguno = self.f.iter().any(|v| v.abs() > 0.002); }
    fn coge(&self, x0: usize, y0: usize, x1: usize, y1: usize) -> Vec<f32> { (y0..y1).flat_map(|y| self.f[y * self.w + x0..y * self.w + x1].iter().copied()).collect() }
    fn losa(&self, tx: usize, ty: usize) -> Losa { let (x0, y0) = (tx * L, ty * L); let (x1, y1) = (self.w.min(x0 + L), self.h.min(y0 + L)); Losa { x0, y0, x1, y1, antes: self.coge(x0, y0, x1, y1), despues: vec![] } }
    fn aplica(&mut self, l: &Losa, a: &[f32]) { let tw = l.x1 - l.x0; for y in l.y0..l.y1 { for x in l.x0..l.x1 { self.pon(y * self.w + x, a[(y - l.y0) * tw + x - l.x0]); } } self.ensucia(l.y0, l.y1 - 1); }

    // ---------- trazo ----------
    /// `x`, `y` y `r`, en píxeles de la máscara.
    pub fn empieza(&mut self, x: f64, y: f64, r: f64, oscurece: bool) { self.cancela(); let r = r.max(0.8); let borde = (SUAVE * 0.98).max(0.02).max(1.2 / r); self.trazo = Some(Trazo { losas: HashMap::new(), recta: lados_recta(borde), ultimo: (x, y), resto: 0., r, oscurece }); self.toque(x, y); }
    /// Un toque del pincel. Cada trazo lleva su «cobertura» (lo más cerca del centro que ha pasado el pincel por cada píxel), así repasar dentro del mismo
    /// trazo no lo va oscureciendo a manchas. Al rellenar un cielo en zigzag se suma lo que llega por cada lado: si no, quedaban franjas de luz.
    fn toque(&mut self, cx: f64, cy: f64) {
        let Some(mut s) = self.trazo.take() else { return }; let r = s.r; let (w, h) = (self.w as i64, self.h as i64);
        let (x0, x1, y0, y1) = (((cx - r).floor() as i64).max(0), ((cx + r).ceil() as i64 + 1).min(w), ((cy - r).floor() as i64).max(0), ((cy + r).ceil() as i64 + 1).min(h)); if x1 <= x0 || y1 <= y0 { self.trazo = Some(s); return; }
        let (x0, x1, y0, y1) = (x0 as usize, x1 as usize, y0 as usize, y1 as usize); let borde = (SUAVE * 0.98).max(0.02).max(1.2 / r); let r2 = r * r;
        for ty in y0 / L..=(y1 - 1) / L { for tx in x0 / L..=(x1 - 1) / L {
            if !s.losas.contains_key(&(tx, ty)) { let l = self.losa(tx, ty); let n = l.antes.len(); s.losas.insert((tx, ty), (l, vec![0.; n], vec![0; n * 9])); }
            let (l, cv, sd) = s.losas.get_mut(&(tx, ty)).unwrap(); let tw = l.x1 - l.x0;
            for y in y0.max(l.y0)..y1.min(l.y1) { let dy = y as f64 + 0.5 - cy; let dy2 = dy * dy; if dy2 >= r2 { continue; }
                for x in x0.max(l.x0)..x1.min(l.x1) {
                    let dx = x as f64 + 0.5 - cx; let d2 = dx * dx + dy2; if d2 >= r2 { continue; } let q = (y - l.y0) * tw + x - l.x0; if cv[q] >= 1. { continue; }
                    let t = ((1. - d2.sqrt() / r) / borde).min(1.); let wg = (t * t * (3. - 2. * t)) as f32;
                    // de qué lado queda el píxel: 0 derecha, 2 abajo, 4 izquierda, 6 arriba y las diagonales entre medias
                    let (ax, ay) = (dx.abs(), dy.abs()); let k = if ay < 0.4142 * ax { if dx > 0. { 0 } else { 4 } } else if ax < 0.4142 * ay { if dy > 0. { 2 } else { 6 } } else if dy > 0. { if dx > 0. { 1 } else { 3 } } else if dx > 0. { 7 } else { 5 };
                    let o = q * 9; let w8 = (wg * 255. + 0.5) as u8;
                    if w8 > sd[o + k] { sd[o + k] = w8; if w8 > sd[o + sd[o + 8] as usize] { sd[o + 8] = k as u8; } } else if wg <= cv[q] { continue; }
                    // lo que llega por el lado más cercano, por el de enfrente y, en las esquinas del zigzag, por los otros dos (menos lo que ya deja una pasada recta)
                    let m = sd[o + 8] as usize; let dos = sd[o + m] as f32 + sd[o + ((m + 4) & 7)] as f32; let gira = (sd[o + ((m + 2) & 7)].min(sd[o + ((m + 6) & 7)]) as f32 - s.recta[sd[o + m] as usize]).max(0.);
                    let c = wg.max((dos + gira) / 255.).min(1.); if c <= cv[q] { continue; } cv[q] = c;
                    let (c, v0) = (FUERZA * c, l.antes[q]); let v = v0 + (if s.oscurece { -1. } else { 1. } - v0) * c; self.pon(y * self.w + x, v);
                } }
        } }
        self.alguno = true; self.ensucia(y0, y1 - 1); self.trazo = Some(s);
    }
    pub fn mueve(&mut self, x: f64, y: f64) {
        let Some(s) = &self.trazo else { return }; let (r, u, resto) = (s.r, s.ultimo, s.resto); let sp = (0.08 * r).max(0.6); let (dx, dy) = (x - u.0, y - u.1); let len = (dx * dx + dy * dy).sqrt(); if len <= 1e-6 { return; }
        let mut t = sp - resto; while t <= len { self.toque(u.0 + dx * t / len, u.1 + dy * t / len); t += sp; } if let Some(s) = &mut self.trazo { s.resto = len - (t - sp); s.ultimo = (x, y); }
    }
    /// Termina el trazo: es la versión `v` de la máscara.
    pub fn acaba(&mut self, v: i32) { let Some(s) = self.trazo.take() else { return }; let mut p: Vec<Losa> = s.losas.into_values().map(|l| l.0).collect(); for l in &mut p { l.despues = self.coge(l.x0, l.y0, l.x1, l.y1); } self.mira(); self.partes.insert(v, (self.version, p)); self.version = v; }
    pub fn cancela(&mut self) { if let Some(s) = self.trazo.take() { for (l, ..) in s.losas.values() { self.aplica(l, &l.antes); } self.mira(); } }
    /// Quita todo lo pintado (es otra versión, así que se puede deshacer).
    pub fn borra(&mut self, v: i32) {
        self.cancela(); let mut p = vec![]; for ty in 0..self.h.div_ceil(L) { for tx in 0..self.w.div_ceil(L) { let mut l = self.losa(tx, ty); if l.antes.iter().all(|v| *v == 0.) { continue; } l.despues = vec![0.; l.antes.len()]; self.aplica(&l, &l.despues); p.push(l); } }
        self.alguno = false; self.partes.insert(v, (self.version, p)); self.version = v;
    }
    /// Lleva la máscara a la versión `v`, deshaciendo y rehaciendo trazos por el árbol de versiones.
    pub fn ve_a(&mut self, v: i32) {
        if v == self.version { return; } self.cancela(); if v != 0 && !self.partes.contains_key(&v) { return; }
        let cadena = |x: i32| { let (mut a, mut x) = (vec![x], x); while x != 0 { let Some(p) = self.partes.get(&x) else { break }; x = p.0; a.push(x); } a }; let (a, b) = (cadena(self.version), cadena(v)); let comun = a.iter().copied().find(|x| b.contains(x)).unwrap_or(0);
        let baja: Vec<i32> = a.into_iter().take_while(|x| *x != comun).collect(); let mut sube: Vec<i32> = b.into_iter().take_while(|x| *x != comun).collect(); sube.reverse(); let partes = std::mem::take(&mut self.partes);
        for x in baja { if let Some(p) = partes.get(&x) { for l in &p.1 { self.aplica(l, &l.antes); } } } for x in sube { if let Some(p) = partes.get(&x) { for l in &p.1 { self.aplica(l, &l.despues); } } } self.partes = partes; self.version = v; self.mira();
    }

    /// En la gráfica (R = aclarar, G = oscurecer). Solo sube las filas que han cambiado.
    pub fn textura(&mut self, g: &Gpu) -> Tex {
        let (w, h) = (self.w as u32, self.h as u32); if self.tex.is_none() { self.tex = Some(g.tex_n(w, h, 1, 1, wgpu::TextureFormat::Rgba8Unorm)); self.sucio = Some((0, self.h - 1)); }
        let t = self.tex.clone().unwrap(); if let Some((a, b)) = self.sucio.take() { g.escribe_filas(&t, &self.by[a * self.w * 4..(b + 1) * self.w * 4], a as u32, (b + 1 - a) as u32); } t
    }

    // ---------- guardar: igual que en el iPhone («PMSK», tamaño, tono con signo y piel de 1 byte cada uno, comprimido) ----------
    pub fn guarda(&self) -> Vec<u8> {
        if !self.alguno { return vec![]; } let mut c: Vec<u8> = self.f.iter().map(|v| (v * 127.).round().clamp(-127., 127.) as i8 as u8).collect(); c.resize(2 * self.w * self.h, 0);
        let mut o = b"PMSK".to_vec(); o.extend((self.w as u32).to_le_bytes()); o.extend((self.h as u32).to_le_bytes()); let mut z = flate2::write::DeflateEncoder::new(o, flate2::Compression::new(5)); let _ = z.write_all(&c); z.finish().unwrap_or_default()
    }
    pub fn lee(b: &[u8], fw: u32, fh: u32) -> Option<Pincel> {
        let mut p = Pincel::nuevo(fw, fh); if b.len() <= 12 || !b.starts_with(b"PMSK") { return None; } let n = |i: usize| u32::from_le_bytes(b[i..i + 4].try_into().unwrap()) as usize; if (n(4), n(8)) != (p.w, p.h) { return None; }
        let mut c = vec![0u8; 2 * p.w * p.h]; flate2::read::DeflateDecoder::new(&b[12..]).read_exact(&mut c).ok()?; for i in 0..p.w * p.h { p.pon(i, c[i] as i8 as f32 / 127.); } p.cambios = 1; p.mira(); Some(p)
    }
}
