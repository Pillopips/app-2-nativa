//! RAW: de los datos del sensor a una foto en P3, con más de 8 bits por color. Los archivos los descifra `rawler`; el revelado es propio.
//! Orden: negro y blanco del sensor → balance de la cámara → luces quemadas → color de cada píxel → color real → mapa de luz (ProRAW y Samsung)
//! → exposición y curva → ruido de color y nitidez.
use crate::foto::{Foto, Hondo};
use rawler::{cfa::CFA, decoders::RawDecodeParams, imgop::xyz::Illuminant, rawimage::{RawImageData, RawPhotometricInterpretation}, rawsource::RawSource, RawImage};
use rayon::prelude::*;

type R<T> = Result<T, String>;
type V3 = [f32; 3];
type M3 = [[f32; 3]; 3];

// ---------- reconocerlos ----------

/// Las etiquetas de un TIFF (los RAW lo son casi todos por dentro).
struct Tiff<'a> { b: &'a [u8], le: bool }
impl<'a> Tiff<'a> {
    fn de(b: &'a [u8]) -> Option<Tiff<'a>> { if b.len() < 64 { return None; } let le = match &b[..2] { b"II" => true, b"MM" => false, _ => return None }; Some(Tiff { b, le }) }
    fn u16(&self, i: usize) -> usize { self.b.get(i..i + 2).map_or(0, |v| if self.le { u16::from_le_bytes([v[0], v[1]]) } else { u16::from_be_bytes([v[0], v[1]]) } as usize) }
    fn u32(&self, i: usize) -> usize { self.b.get(i..i + 4).map_or(0, |v| { let v = [v[0], v[1], v[2], v[3]]; if self.le { u32::from_le_bytes(v) } else { u32::from_be_bytes(v) } } as usize) }
    /// (etiqueta, tipo, cuántos, dónde están los datos)
    fn ifd(&self, o: usize) -> Vec<(usize, usize, usize, usize)> {
        let n = self.u16(o); if o < 8 || n == 0 || n > 400 || o + 2 + n * 12 > self.b.len() { return vec![]; }
        (0..n).map(|k| { let i = o + 2 + k * 12; let (t, c) = (self.u16(i + 2), self.u32(i + 4)); let tam = [0, 1, 1, 2, 4, 8, 1, 1, 2, 4, 8, 4, 8, 4].get(t).copied().unwrap_or(1) * c; (self.u16(i), t, c, if tam > 4 { self.u32(i + 8) } else { i + 8 }) }).collect()
    }
    fn num(&self, e: &(usize, usize, usize, usize), k: usize) -> f64 {
        let (t, o) = (e.1, e.3); match t { 1 | 7 => self.b.get(o + k).copied().unwrap_or(0) as f64, 3 => self.u16(o + k * 2) as f64, 4 | 13 => self.u32(o + k * 4) as f64, 8 => self.u16(o + k * 2) as u16 as i16 as f64, 9 => self.u32(o + k * 4) as u32 as i32 as f64, 11 => f32::from_bits(self.u32(o + k * 4) as u32) as f64,
            5 => self.u32(o + k * 8) as f64 / (self.u32(o + k * 8 + 4) as f64).max(1.), 10 => self.u32(o + k * 8) as u32 as i32 as f64 / match self.u32(o + k * 8 + 4) as u32 as i32 { 0 => 1, v => v } as f64, _ => 0. }
    }
    fn datos(&self, e: &(usize, usize, usize, usize)) -> &'a [u8] { self.b.get(e.3..e.3 + e.2).unwrap_or(&[]) }
    fn texto(&self, e: &(usize, usize, usize, usize)) -> String { String::from_utf8_lossy(self.datos(e)).to_uppercase() }
    /// La primera carpeta de etiquetas y las que cuelgan de ella.
    fn todas(&self) -> Vec<Vec<(usize, usize, usize, usize)>> { let a = self.ifd(self.u32(4)); let mut r: Vec<_> = a.iter().find(|e| e.0 == 330).map_or(vec![], |e| (0..e.2.min(8)).map(|k| self.ifd(self.num(e, k) as usize)).collect()); r.insert(0, a); r }
}

/// ¿Es un RAW? Mira los bytes, no el nombre. Un TIFF exportado por un programa no lo es, aunque diga de qué cámara salió.
pub fn es_raw(b: &[u8]) -> bool {
    if b.len() < 64 { return false; } if b.starts_with(b"FUJIFILMCCD-RAW") || &b[4..12] == b"ftypcrx " || b.starts_with(b"IIU\0") || b.starts_with(b"IIRO") || b.starts_with(b"IIRS") || b.starts_with(b"MMOR") || b.starts_with(b"FOVb") { return true; }
    let Some(t) = Tiff::de(b) else { return false }; if t.u16(2) != 42 { return false; } if &b[8..10] == b"CR" { return true; }
    let a = t.ifd(t.u32(4)); let hay = |n: usize| a.iter().find(|e| e.0 == n); if hay(50706).is_some() { return true; }      // DNG
    let (chica, sub) = (hay(254).is_some_and(|e| t.num(e, 0) as usize & 1 == 1), hay(330).is_some()); if !chica && !sub { return false; } let m = hay(271).map(|e| t.texto(e)).unwrap_or_default();
    if ["NIKON", "SONY"].iter().any(|c| m.starts_with(c)) { chica && sub } else { ["PENTAX", "RICOH", "SAMSUNG", "HASSELBLAD", "EPSON", "KODAK", "LEICA", "PHASE", "MAMIYA", "LEAF"].iter().any(|c| m.starts_with(c)) }
}

// ---------- el JPG que la cámara guarda dentro ----------

/// Dónde empieza cada JPG que hay dentro, con su ancho y su alto.
fn jpgs(b: &[u8]) -> Vec<(usize, u32, u32)> {
    let mut v = vec![]; let mut i = 0; while i + 3 < b.len() {
        let Some(k) = b[i..b.len() - 2].iter().position(|c| *c == 0xff) else { break }; i += k;
        if b[i + 1] == 0xd8 && b[i + 2] == 0xff { if let Some((w, h)) = medidas(&b[i..]) { v.push((i, w, h)); if v.len() > 40 { break; } } i += 3 } else { i += 1 }
    } v
}
/// Ancho y alto de un JPG normal (los que van comprimidos sin pérdida, que son los datos del RAW, no cuentan).
fn medidas(b: &[u8]) -> Option<(u32, u32)> {
    let mut i = 2; for _ in 0..60 { if *b.get(i)? != 0xff { return None; } let m = *b.get(i + 1)?; if m == 0xff { i += 1; continue; } let n = u16::from_be_bytes([*b.get(i + 2)?, *b.get(i + 3)?]) as usize;
        if matches!(m, 0xc0..=0xc2) { let v = |k: usize| b.get(i + k).map(|a| (*a as u32) << 8 | b[i + k + 1] as u32); return Some((v(7)?, v(5)?)); } if matches!(m, 0xc3 | 0xd9 | 0xda) || n < 2 { return None; } i += 2 + n } None
}
/// El JPG grande de la cámara, para los RAW que no se saben leer.
pub fn jpg_de_camara(b: &[u8]) -> Option<&[u8]> { jpgs(b).into_iter().filter(|j| j.1.max(j.2) >= 640).max_by_key(|j| j.1 as u64 * j.2 as u64).map(|j| &b[j.0..]) }
/// Cómo hay que girar la foto según el RAW (1 a 8, como en el EXIF).
pub fn giro(b: &[u8]) -> u8 { exif(b).and_then(|e| { let t = Tiff::de(&e)?; let v = t.ifd(t.u32(4)); v.iter().find(|x| x.0 == 0x112).map(|x| t.num(x, 0) as u8) }).filter(|v| (1..=8).contains(v)).unwrap_or(1) }

/// Lo que el EXIF dice de la foto (cámara, fecha, exposición y objetivo), para los marcos con texto. `e` empieza en «II» o «MM».
pub fn ficha(e: &[u8]) -> Option<crate::texto::Ficha> {
    // (un EXIF muy corto también vale)
    let mut e = e.to_vec(); e.resize(e.len().max(64), 0); let t = Tiff::de(&e)?; let a = t.ifd(t.u32(4)); let x = a.iter().find(|q| q.0 == 0x8769).map_or(vec![], |q| t.ifd(t.num(q, 0) as usize)); let hay = |l: &[Etq], n: usize| l.iter().find(|q| q.0 == n).copied();
    let texto = |q: Option<Etq>| q.map_or(String::new(), |q| String::from_utf8_lossy(t.datos(&q)).trim_matches(|c: char| c == '\0' || c.is_whitespace()).to_string());
    let entre = |n: usize, a: f64, b: f64| hay(&x, n).map(|q| t.num(&q, 0)).filter(|v| *v >= a && *v <= b).unwrap_or(0.);
    let f = texto(hay(&x, 0x9003)); Some(crate::texto::Ficha { marca: texto(hay(&a, 0x10f)), modelo: texto(hay(&a, 0x110)), fecha: if f.is_empty() { texto(hay(&a, 0x132)) } else { f }, iso: entre(0x8827, 6., 3.2e6) as u32, exp: entre(0x829a, 1. / 20000., 3599.9), f: entre(0x829d, 0.7, 64.), focal: entre(0x920a, 1., 2000.), ..Default::default() })
}

/// El EXIF de un RAW, para pasarlo al JPG: solo lo que interesa (cámara, fecha, exposición, objetivo, sitio), sin los datos del sensor.
pub fn exif(b: &[u8]) -> Option<Vec<u8>> {
    let base: &[u8] = if b.starts_with(b"FUJIFILMCCD-RAW") || &b[4..8] == b"ftyp" { let i = if b.starts_with(b"FUJI") { b.windows(6).take(4 << 20).position(|v| v == b"Exif\0\0")? + 6 } else { return exif_cr3(b) }; &b[i..] } else { b };
    let t = Tiff::de(base)?; let a = t.ifd(t.u32(4)); let sub = |n: usize| a.iter().find(|e| e.0 == n).map_or(vec![], |e| t.ifd(t.num(e, 0) as usize)); Some(junta(&[(&t, a.clone())], (&t, sub(0x8769)), (&t, sub(0x8825))))
}
/// En los CR3 de Canon van en cajas aparte: CMT1 (cámara y fecha), CMT2 (exposición) y CMT4 (sitio).
fn exif_cr3(b: &[u8]) -> Option<Vec<u8>> {
    let caja = |n: &[u8; 4]| b.windows(4).take(1 << 20).position(|v| v == n).map(|i| &b[i + 4..]); let t = |n: &[u8; 4]| caja(n).and_then(Tiff::de); let (a, e, g) = (t(b"CMT1")?, t(b"CMT2"), t(b"CMT4")); let l = |t: &Option<Tiff>| t.as_ref().map_or(vec![], |t| t.ifd(t.u32(4)));
    let (le, lg) = (l(&e), l(&g)); let ia = a.ifd(a.u32(4)); Some(junta(&[(&a, ia)], (e.as_ref().unwrap_or(&a), le), (g.as_ref().unwrap_or(&a), lg)))
}
type Etq = (usize, usize, usize, usize);
fn junta(a: &[(&Tiff, Vec<Etq>)], e: (&Tiff, Vec<Etq>), g: (&Tiff, Vec<Etq>)) -> Vec<u8> {
    let tam = |t: usize| [0usize, 1, 1, 2, 4, 8, 1, 1, 2, 4, 8, 4, 8].get(t).copied().unwrap_or(0);
    // cada carpeta: se copian los datos en «II», dándoles la vuelta si hace falta
    let pon = |o: &mut Vec<u8>, t: &Tiff, l: &[Etq], vale: &dyn Fn(usize) -> bool, extra: &[(usize, u32)]| -> u32 {
        let mut v: Vec<(usize, usize, usize, Vec<u8>)> = l.iter().filter(|x| vale(x.0) && tam(x.1) > 0 && x.2 > 0 && x.2 * tam(x.1) < 4000).filter_map(|x| { let k = tam(x.1); let d = t.b.get(x.3..x.3 + x.2 * k)?; let u = match x.1 { 5 | 10 => 4, _ => k }; Some((x.0, x.1, x.2, if t.le || u == 1 { d.to_vec() } else { d.chunks_exact(u).flat_map(|c| c.iter().rev().copied().collect::<Vec<_>>()).collect() })) }).collect();
        v.extend(extra.iter().map(|x| (x.0, 4, 1, x.1.to_le_bytes().to_vec()))); v.sort_by_key(|x| x.0); v.dedup_by_key(|x| x.0); if v.is_empty() { return 0; }
        if o.len() % 2 == 1 { o.push(0); } let ini = o.len(); let mut datos = ini + 2 + v.len() * 12 + 4; let mut cola: Vec<u8> = vec![]; o.extend((v.len() as u16).to_le_bytes());
        for (n, t, c, mut d) in v { o.extend((n as u16).to_le_bytes()); o.extend((t as u16).to_le_bytes()); o.extend((c as u32).to_le_bytes()); if d.len() <= 4 { d.resize(4, 0); o.extend(d); } else { o.extend((datos as u32).to_le_bytes()); if d.len() % 2 == 1 { d.push(0); } datos += d.len(); cola.extend(d); } }
        o.extend(0u32.to_le_bytes()); o.extend(cola); ini as u32 };
    let mut o = b"II*\0\0\0\0\0".to_vec(); let oe = pon(&mut o, e.0, &e.1, &|n| !matches!(n, 0x927c | 0xa005 | 0x9286 | 0xa002 | 0xa003 | 0xa001 | 0xc4a5 | 0xea1c), &[]); let og = pon(&mut o, g.0, &g.1, &|n| n < 0x20, &[]); let mut ex = vec![]; if oe > 0 { ex.push((0x8769, oe)); } if og > 0 { ex.push((0x8825, og)); }
    let i = pon(&mut o, a[0].0, &a[0].1, &|n| matches!(n, 0x10e | 0x10f | 0x110 | 0x112 | 0x131 | 0x132 | 0x13b | 0x8298), &ex); o[4..8].copy_from_slice(&i.to_le_bytes()); o
}

// ---------- cuentas de color ----------

fn por(a: &M3, b: &M3) -> M3 { let mut r = [[0.; 3]; 3]; for i in 0..3 { for j in 0..3 { r[i][j] = (0..3).map(|k| a[i][k] * b[k][j]).sum(); } } r }
#[inline(always)] fn ap(m: &M3, v: V3) -> V3 { [m[0][0] * v[0] + m[0][1] * v[1] + m[0][2] * v[2], m[1][0] * v[0] + m[1][1] * v[1] + m[1][2] * v[2], m[2][0] * v[0] + m[2][1] * v[1] + m[2][2] * v[2]] }
fn inv(m: &M3) -> M3 {
    let c = |a: usize, b: usize, c: usize, d: usize| m[a][b] * m[c][d] - m[a][d] * m[c][b]; let d = m[0][0] * c(1, 1, 2, 2) - m[0][1] * c(1, 0, 2, 2) + m[0][2] * c(1, 0, 2, 1); if d.abs() < 1e-9 { return [[1., 0., 0.], [0., 1., 0.], [0., 0., 1.]]; } let k = 1. / d;
    [[c(1, 1, 2, 2) * k, -c(0, 1, 2, 2) * k, c(0, 1, 1, 2) * k], [-c(1, 0, 2, 2) * k, c(0, 0, 2, 2) * k, -c(0, 0, 1, 2) * k], [c(1, 0, 2, 1) * k, -c(0, 0, 2, 1) * k, c(0, 0, 1, 1) * k]]
}
const BRADFORD: M3 = [[0.8951, 0.2664, -0.1614], [-0.7502, 1.7135, 0.0367], [0.0389, -0.0685, 1.0296]];
const D65: V3 = [0.95047, 1., 1.08883];
const XYZ_P3: M3 = [[2.4934969, -0.9313836, -0.4027108], [-0.829489, 1.7626641, 0.0236247], [0.0358458, -0.0761724, 0.9568845]];
/// De la cámara (ya con su balance) a P3 lineal. `neutro` = lo que da la cámara para un gris; la matriz va entre las de luz cálida (A) y de día (D65) según la luz de la foto.
fn matriz(r: &RawImage, neutro: V3, ab: V3) -> R<M3> {
    let m = |i: Illuminant| r.color_matrix.get(&i).filter(|m| m.len() == 9).map(|m| std::array::from_fn(|i| std::array::from_fn(|j| m[i * 3 + j] * ab[i])));
    let m = |i: Illuminant| -> Option<M3> { m(i) }; let (a, d) = (m(Illuminant::A), m(Illuminant::D65)); let una = a.or(d).or_else(|| r.color_matrix.iter().find_map(|(i, _)| m(*i))).ok_or("cámara sin datos de color")?; let (a, d) = (a.unwrap_or(d.unwrap_or(una)), d.unwrap_or(una));
    let mezcla = |t: f32| { let k = ((1. / t - 1. / 6504.) / (1. / 2856. - 1. / 6504.)).clamp(0., 1.); let mut o = d; for i in 0..3 { for j in 0..3 { o[i][j] = d[i][j] + (a[i][j] - d[i][j]) * k; } } o };
    let mut t = 5000f32; let mut blanco = D65; for _ in 0..30 { let b = ap(&inv(&mezcla(t)), neutro); let s = (b[0] + b[1] + b[2]).max(1e-6); let (x, y) = (b[0] / s, b[1] / s); let n = (x - 0.3320) / (0.1858 - y); let u = (437. * n * n * n + 3601. * n * n + 6861. * n + 5517.).clamp(2000., 25000.); blanco = [b[0] / b[1], 1., b[2] / b[1]]; if (u - t).abs() < 2. { break; } t = u; }
    let (p, q) = (ap(&BRADFORD, blanco), ap(&BRADFORD, D65)); let ad = por(&inv(&BRADFORD), &por(&[[q[0] / p[0], 0., 0.], [0., q[1] / p[1], 0.], [0., 0., q[2] / p[2]]], &BRADFORD));
    let mut c = por(&XYZ_P3, &por(&ad, &inv(&mezcla(t)))); for f in &mut c { for j in 0..3 { f[j] *= neutro[j]; } }      // aquí entra ya con el balance hecho
    for f in &mut c { let s: f32 = f.iter().sum(); for v in f { *v /= s; } } Ok(c)
}

// ---------- mapas que trae el DNG ----------

/// Corrección de luz por zonas (viñeteo y manchas de color del objetivo): imprescindible en los móviles.
struct Ganancia { top: f32, left: f32, bottom: f32, right: f32, plano: usize, planos: usize, py: usize, px: usize, nv: usize, nh: usize, sv: f32, sh: f32, ov: f32, oh: f32, np: usize, g: Vec<f32> }
impl Ganancia {
    fn en(&self, x: f32, y: f32, c: usize) -> f32 {
        let (h, w) = ((self.bottom - self.top).max(1.), (self.right - self.left).max(1.)); let v = (((y - self.top) / h - self.ov) / self.sv).clamp(0., self.nv as f32 - 1.); let u = (((x - self.left) / w - self.oh) / self.sh).clamp(0., self.nh as f32 - 1.);
        let (i, j) = ((v as usize).min(self.nv.saturating_sub(2)), (u as usize).min(self.nh.saturating_sub(2))); let (fv, fu) = (v - i as f32, u - j as f32); let c = c.min(self.np - 1); let g = |a: usize, b: usize| self.g[(a.min(self.nv - 1) * self.nh + b.min(self.nh - 1)) * self.np + c];
        (g(i, j) * (1. - fu) + g(i, j + 1) * fu) * (1. - fv) + (g(i + 1, j) * (1. - fu) + g(i + 1, j + 1) * fu) * fv
    }
}
/// Quitar la deformación del objetivo. (coeficientes por color, centro)
struct Deforma { k: Vec<[f64; 6]>, cx: f64, cy: f64 }
/// Mapa de luz del ProRAW: cuánto aclarar cada zona según lo oscura que sea.
struct Mapa { nv: usize, nh: usize, n: usize, sv: f32, sh: f32, ov: f32, oh: f32, pesos: [f32; 5], g: Vec<f32> }
impl Mapa {
    fn lee(d: &[u8], le: bool) -> Option<Mapa> {
        let q = |i: usize| -> Option<u32> { d.get(i..i + 4).map(|v| { let v = [v[0], v[1], v[2], v[3]]; if le { u32::from_le_bytes(v) } else { u32::from_be_bytes(v) } }) }; let f = |i: usize| q(i).map(f32::from_bits); let e = |i: usize| -> Option<f32> { let v: [u8; 8] = d.get(i..i + 8)?.try_into().ok()?; Some(if le { f64::from_le_bytes(v) } else { f64::from_be_bytes(v) } as f32) };
        let (nv, nh, n) = (q(0)? as usize, q(4)? as usize, q(40)? as usize); if nv * nh * n == 0 || nv * nh * n > 40_000_000 || d.len() < 64 + nv * nh * n * 4 { return None; }
        Some(Mapa { nv, nh, n, sv: e(8)?, sh: e(16)?, ov: e(24)?, oh: e(32)?, pesos: [f(44)?, f(48)?, f(52)?, f(56)?, f(60)?], g: (0..nv * nh * n).map(|i| f(64 + i * 4).unwrap()).collect() })
    }
    fn en(&self, x: f32, y: f32, c: V3) -> f32 {
        let p = &self.pesos; let w = (p[0] * c[0] + p[1] * c[1] + p[2] * c[2] + p[3] * c[0].min(c[1]).min(c[2]) + p[4] * c[0].max(c[1]).max(c[2])).clamp(0., 1.) * self.n as f32; let k = (w as usize).min(self.n - 1); let k1 = (k + 1).min(self.n - 1); let f = (w - k as f32).min(1.);
        let eje = |v: f32, o: f32, s: f32, n: usize| { let u = ((v - o) / s.max(1e-6)).clamp(0., n as f32 - 1.); let i = (u as usize).min(n - 1); (i, (i + 1).min(n - 1), u - i as f32) }; let ((i, i1, fv), (j, j1, fu)) = (eje(y, self.ov, self.sv, self.nv), eje(x, self.oh, self.sh, self.nh));
        let g = |a: usize, b: usize| { let o = (a * self.nh + b) * self.n; self.g[o + k] * (1. - f) + self.g[o + k1] * f }; (g(i, j) * (1. - fu) + g(i, j1) * fu) * (1. - fv) + (g(i1, j) * (1. - fu) + g(i1, j1) * fu) * fv
    }
}
struct Dng { balance: V3, base: f32, apple: bool, ganancias: Vec<Ganancia>, deforma: Option<Deforma>, mapa: Option<Mapa>, curva: Vec<[f32; 2]> }
fn dng(b: &[u8]) -> Dng {
    let mut d = Dng { balance: [1.; 3], base: 0., apple: false, ganancias: vec![], deforma: None, mapa: None, curva: vec![] }; let Some(t) = Tiff::de(b) else { return d }; let v = t.todas(); if !v[0].iter().any(|e| e.0 == 50706) { return d; }
    d.apple = v[0].iter().find(|e| e.0 == 271).is_some_and(|e| t.texto(e).starts_with("APPLE"));
    for e in v.iter().flatten() { match e.0 {
        50727 if e.2 == 3 => d.balance = std::array::from_fn(|k| (t.num(e, k) as f32).max(1e-3)), 50730 => d.base = t.num(e, 0) as f32, 50940 => d.curva = (0..e.2 / 2).map(|k| [t.num(e, k * 2) as f32, t.num(e, k * 2 + 1) as f32]).collect(), 52525 => d.mapa = Mapa::lee(t.datos(e), t.le),
        51009 | 51022 => { let o = t.datos(e); let q = |i: usize| o.get(i..i + 4).map_or(0, |v| u32::from_be_bytes(v.try_into().unwrap())) as usize; let f = |i: usize| o.get(i..i + 8).map_or(0., |v| f64::from_be_bytes(v.try_into().unwrap())); let mut i = 4;
            for _ in 0..q(0).min(64) { let (id, n) = (q(i), q(i + 12)); let p = i + 16; if p + n > o.len() { break; } match id {
                9 if n >= 76 => { let (nv, nh, np) = (q(p + 32), q(p + 36), q(p + 72)); if nv * nh * np > 0 && n >= 76 + nv * nh * np * 4 { d.ganancias.push(Ganancia { top: q(p) as f32, left: q(p + 4) as f32, bottom: q(p + 8) as f32, right: q(p + 12) as f32, plano: q(p + 16), planos: q(p + 20), py: q(p + 24).max(1), px: q(p + 28).max(1), nv, nh, sv: (f(p + 40) as f32).max(1e-6), sh: (f(p + 48) as f32).max(1e-6), ov: f(p + 56) as f32, oh: f(p + 64) as f32, np, g: (0..nv * nh * np).map(|k| f32::from_bits(q(p + 76 + k * 4) as u32)).collect() }) } }
                1 => { let np = q(p).clamp(1, 4); if n >= 4 + np * 48 + 16 { d.deforma = Some(Deforma { k: (0..np).map(|c| std::array::from_fn(|k| f(p + 4 + c * 48 + k * 8))).collect(), cx: f(p + 4 + np * 48), cy: f(p + 12 + np * 48) }) } } _ => {} } i = p + n; } }
        _ => {} } } d
}

// ---------- el sensor ----------

struct Sensor { r: RawImage, d: Vec<u16>, cfa: Option<CFA>, xtrans: bool, x0: usize, y0: usize, w: usize, h: usize, negro: Vec<f32>, nx: usize, ny: usize, esc: V3, blanco: V3, wb: V3, m: M3, dng: Dng, ax: f32, ay: f32 }
#[inline(always)] fn espejo(i: isize, n: usize) -> usize { let n = n as isize; let i = if i < 0 { -i } else { i }; let i = if i >= n { 2 * n - 2 - i } else { i }; i.clamp(0, n - 1) as usize }

impl Sensor {
    fn lee(b: std::sync::Arc<Vec<u8>>) -> R<Sensor> {
        let d = dng(&b); let s = RawSource::new_from_shared_vec(b); let dec = rawler::get_decoder(&s).map_err(|e| e.to_string())?; let mut r = dec.raw_image(&s, &RawDecodeParams::default(), false).map_err(|e| e.to_string())?;
        let cfa = match &r.photometric { RawPhotometricInterpretation::Cfa(c) => { if !c.cfa.is_rgb() { return Err("sensor de un tipo raro".into()); } Some(c.cfa.clone()) } _ => None }; if (cfa.is_some() && r.cpp != 1) || (cfa.is_none() && r.cpp != 3) || r.fuji_rotation_width.is_some() { return Err("sensor de un tipo raro".into()); }
        let (w, h) = (r.width, r.height); let blancos = r.whitelevel.as_vec(); let blanco: V3 = std::array::from_fn(|c| blancos[c.min(blancos.len() - 1)]); let mut esc = [1f32; 3];
        let px = match std::mem::replace(&mut r.data, RawImageData::Integer(vec![])) { RawImageData::Integer(v) => v, RawImageData::Float(v) => { let m = blanco[1].max(1e-6); for e in &mut esc { *e = m / 65535.; } v.iter().map(|x| (x / m * 65535.).clamp(0., 65535.) as u16).collect() } };
        if px.len() < w * h * r.cpp { return Err("archivo incompleto".into()); }
        let area = r.active_area.unwrap_or(rawler::imgop::Rect::new(rawler::imgop::Point::zero(), rawler::imgop::Dim2::new(w, h))); let c = r.crop_area.unwrap_or(area); let (mut x0, mut y0, mut cw, mut ch) = (c.p.x, c.p.y, c.d.w, c.d.h); if x0 >= w || y0 >= h || cw < 16 || ch < 16 { (x0, y0, cw, ch) = (0, 0, w, h); } cw = cw.min(w - x0); ch = ch.min(h - y0);
        let v = r.blacklevel.as_vec(); let (nx, ny) = (r.blacklevel.width.max(1), r.blacklevel.height.max(1)); let negro: Vec<f32> = if v.is_empty() { vec![0.] } else { v }; let (nx, ny) = if negro.len() >= nx * ny { (nx, ny) } else { (1, 1) };
        let g = r.wb_coeffs[1]; let mut wb = [r.wb_coeffs[0], g, r.wb_coeffs[2]]; if wb.iter().any(|v| !v.is_finite() || *v <= 0.) { wb = [1., 1., 1.]; } let k = wb[1]; for v in &mut wb { *v /= k; } let neutro = wb.map(|v| 1. / v); let m = matriz(&r, neutro, d.balance)?;
        // el balance se pone de modo que ningún color quede por debajo de lo que da el sensor lleno
        let min = wb.iter().copied().fold(f32::MAX, f32::min); for v in &mut wb { *v /= min; } let xtrans = cfa.as_ref().is_some_and(|c| c.width == 6);
        Ok(Sensor { d: px, cfa, xtrans, x0, y0, w: cw, h: ch, negro, nx, ny, esc, blanco, wb, m, dng: d, ax: area.p.x as f32, ay: area.p.y as f32, r })
    }
    /// Lo que hay en un punto del sensor, de 0 a 1 (sin balance).
    #[inline(always)] fn punto(&self, x: usize, y: usize, c: usize) -> f32 {
        let n = self.negro[if self.cfa.is_some() { let (a, b) = if self.nx > 1 { ((x - self.r.active_area.map_or(0, |a| a.p.x).min(x)) % self.nx, (y - self.r.active_area.map_or(0, |a| a.p.y).min(y)) % self.ny) } else { (0, 0) }; b * self.nx + a } else { 0 }];
        let i = if self.cfa.is_some() { y * self.r.width + x } else { (y * self.r.width + x) * 3 + c }; let mut v = (self.d[i] as f32 * self.esc[c] - n) / (self.blanco[c] - n).max(1e-6);
        for g in &self.dng.ganancias { let (gx, gy) = (x as f32 - self.ax, y as f32 - self.ay); if gx < g.left || gy < g.top || gx >= g.right || gy >= g.bottom { continue; } if self.cfa.is_some() { if (gx - g.left) as usize % g.px != 0 || (gy - g.top) as usize % g.py != 0 { continue; } v *= g.en(gx, gy, 0); } else if c >= g.plano && c < g.plano + g.planos { v *= g.en(gx, gy, c - g.plano); } } v
    }
    /// Con el balance hecho y las luces quemadas arregladas: si un color se ha llenado, se saca de los otros; si se han llenado todos, blanco.
    #[inline(always)] fn luces(&self, c: V3) -> V3 {
        if self.cfa.is_none() { return [c[0] * self.wb[0], c[1] * self.wb[1], c[2] * self.wb[2]]; } let k = c.map(|v| { let t = ((v - 0.88) / 0.11).clamp(0., 1.); t * t * (3. - 2. * t) }); let v: V3 = std::array::from_fn(|i| c[i] * self.wb[i]); if k[0] + k[1] + k[2] <= 0. { return v; }
        let mut o = v; for i in 0..3 { if k[i] <= 0. { continue; } let (mut s, mut p) = (0., 0.); for j in 0..3 { if j != i { let q = 1.001 - k[j]; s += v[j] * q; p += q; } } o[i] = v[i] + ((s / p).max(v[i]) - v[i]) * k[i]; }
        let t = k[0] * k[1] * k[2]; let mx = o[0].max(o[1]).max(o[2]); o.map(|v| v + (mx - v) * t)
    }
    /// Lo que da la cámara (con su balance), en pequeño: `n` puntos del sensor por cada uno (múltiplo de 2, o de 3 en Fuji).
    fn chica_camara(&self, n: usize) -> (Vec<V3>, usize, usize) {
        let paso = if self.xtrans { n.div_ceil(3) * 3 } else { n.div_ceil(2) * 2 }; let (w, h) = ((self.w / paso).max(1), (self.h / paso).max(1)); let salto = if paso > 16 { paso / 6 } else { 0 };
        let v = (0..h).into_par_iter().flat_map_iter(|j| (0..w).map(move |i| {
            let (mut s, mut p) = ([0f32; 3], [0f32; 3]); let (bx, by) = (self.x0 + i * paso, self.y0 + j * paso); let cel = if self.xtrans { 3 } else { 2 }; let av = if salto > 0 { cel * (salto / cel).max(1) } else { cel };
            let mut y = 0; while y + cel <= paso && by + y + cel <= self.r.height { let mut x = 0; while x + cel <= paso && bx + x + cel <= self.r.width { for a in 0..cel { for b in 0..cel { let (px, py) = (bx + x + b, by + y + a); if let Some(f) = &self.cfa { let c = f.color_at(py, px); s[c] += if paso == 2 && c != 1 { self.centrado(px, py, a, b, c) } else { self.punto(px, py, c) }; p[c] += 1.; } else { for c in 0..3 { s[c] += self.punto(px, py, c); p[c] += 1.; } } } } x += av; } y += av; }
            self.luces(std::array::from_fn(|c| (s[c] / p[c].max(1.)).max(0.))) }).collect::<Vec<_>>()).collect(); (v, w, h)
    }
    /// El rojo o el azul de un cuadrado de 2 × 2, llevado a su centro con los de al lado (si no, los bordes finos salen con un filo de color).
    #[inline(always)] fn centrado(&self, x: usize, y: usize, a: usize, b: usize, c: usize) -> f32 {
        let v = |x: usize, y: usize| self.punto(x.min(self.r.width - 1), y.min(self.r.height - 1), c); let x2 = if b == 0 { if x + 2 < self.r.width { x + 2 } else { x } } else if x >= 2 { x - 2 } else { x }; let y2 = if a == 0 { if y + 2 < self.r.height { y + 2 } else { y } } else if y >= 2 { y - 2 } else { y };
        0.5625 * v(x, y) + 0.1875 * (v(x2, y) + v(x, y2)) + 0.0625 * v(x2, y2)
    }
    /// La foto en pequeño, en P3 lineal.
    fn chica(&self, n: usize, ruido: [f32; 2]) -> (Vec<V3>, usize, usize) {
        let (mut v, w, h) = self.chica_camara(n); let k = 1. / (n as f32 * if self.cfa.is_some() { 0.5 } else { 1. }).max(1.); limpia(&mut v, w, h, ruido.map(|r| r * k)); (v.into_par_iter().enumerate().map(|(q, c)| self.color(c, ((q % w) as f32 + 0.5) / w as f32, ((q / w) as f32 + 0.5) / h as f32)).collect(), w, h)
    }
    /// De la cámara a P3 lineal, con la exposición y el mapa de luz que trae el archivo. El del iPhone, a medias (en pasos de luz): así lo revela Apple.
    #[inline(always)] fn color(&self, c: V3, u: f32, v: f32) -> V3 {
        let c = ap(&self.m, c); let Some(m) = &self.dng.mapa else { return c }; let k = 2f32.powf(self.dng.base); let mut g = m.en(u, v, c.map(|v| (v * k).max(0.))); if self.dng.apple { g = g.max(0.).sqrt(); } c.map(|v| v * g * k)
    }
    /// Una fila del sensor, de 0 a 1 y con las correcciones del objetivo, desde la columna `x0` (puede salirse: se refleja en el borde). `col` = qué color es cada punto (3 = no hay).
    fn fila(&self, y: isize, x0: isize, out: &mut [f32], col: &mut [u8]) {
        let cfa = self.cfa.as_ref().unwrap(); let (ax, ay, aw, ah) = self.r.active_area.map_or((0, 0, self.r.width, self.r.height), |a| (a.p.x, a.p.y, a.d.w, a.d.h)); let yi = y - ay as isize; if self.xtrans && (yi < 0 || yi >= ah as isize) { col.fill(3); out.fill(0.); return; }
        let ys = ay + espejo(yi, ah); let f = &self.d[ys * self.r.width..(ys + 1) * self.r.width]; let q = self.nx.max(1); let base = ((ys - ay) % self.ny) * self.nx;
        for (i, (o, c)) in out.iter_mut().zip(col.iter_mut()).enumerate() { let xi = x0 + i as isize - ax as isize; if self.xtrans && (xi < 0 || xi >= aw as isize) { *c = 3; *o = 0.; continue; } let xs = ax + espejo(xi, aw); let k = cfa.color_at(ys, xs); let n = self.negro[base + (xs - ax) % q]; *c = k as u8; *o = (f[xs] as f32 * self.esc[k] - n) / (self.blanco[k] - n).max(1e-6); }
        let gy = (ys - ay) as f32; for g in &self.dng.ganancias { if gy < g.top || gy >= g.bottom || (gy - g.top) as usize % g.py != 0 { continue; }
            // a lo largo de la fila cambia despacio: se calcula cada 16 puntos
            let v: Vec<f32> = (0..=aw / 16 + 1).map(|k| g.en(k as f32 * 16., gy, 0)).collect();
            for (i, o) in out.iter_mut().enumerate() { let xs = espejo(x0 + i as isize - ax as isize, aw); let x = xs as f32; if x < g.left || x >= g.right || (x - g.left) as usize % g.px != 0 { continue; } let k = xs / 16; let t = (xs % 16) as f32 / 16.; *o *= v[k] + (v[k + 1] - v[k]) * t; } }
    }
    /// Los tres colores de cada punto de una franja, con el balance y las luces arregladas. `m` = margen que se añade por los cuatro lados.
    fn franja(&self, y0: usize, n: usize, m: usize) -> Vec<V3> {
        let (w, h) = (self.w + 2 * m, n + 2 * m);
        if self.cfa.is_none() { let mut o = Vec::with_capacity(w * h); for j in 0..h { let y = self.y0 + espejo((y0 + j) as isize - m as isize, self.h); for i in 0..w { let x = self.x0 + espejo(i as isize - m as isize, self.w); o.push(self.luces(std::array::from_fn(|c| self.punto(x, y, c).max(0.)))); } } return o; }
        const B: usize = 10; let (bw, bh) = (w + 2 * B, h + 2 * B); let mut v = vec![0f32; bw * bh]; let mut c = vec![3u8; bw * bh]; let (ox, oy) = (self.x0 as isize - (m + B) as isize, (self.y0 + y0) as isize - (m + B) as isize);
        for ((f, k), y) in v.chunks_exact_mut(bw).zip(c.chunks_exact_mut(bw)).zip(oy..) { self.fila(y, ox, f, k); for (f, k) in f.iter_mut().zip(k.iter()) { if *k < 3 { *f = f.max(0.) * self.wb[*k as usize]; } } }
        let rgb = if self.xtrans { fuji(&v, &c, bw, bh) } else { bayer(&v, &c, bw, bh) }; let q = self.wb.map(|v| 1. / v); let mut o = Vec::with_capacity(w * h);
        for j in B..B + h { for i in B..B + w { let p = rgb[j * bw + i]; o.push(self.luces([p[0].max(0.) * q[0], p[1].max(0.) * q[1], p[2].max(0.) * q[2]])); } } o
    }
}

// ---------- el color de cada punto ----------

/// Sensores normales (Bayer). Es el método RCD (L. Sanz Rodríguez), el que usan darktable y RawTherapee: mira hacia dónde van las líneas y reparte por ahí.
fn bayer(v: &[f32], c: &[u8], w: usize, h: usize) -> Vec<V3> {
    const E: f32 = 1e-5; const E2: f32 = 1e-10; let n = w * h; let (w1, w2, w3, w4) = (w, 2 * w, 3 * w, 4 * w); let mut o: Vec<V3> = vec![[0.; 3]; n]; for i in 0..n { o[i][c[i] as usize] = v[i]; }
    let paso_alto = |i: usize, s: usize| { let a = (v[i - 3 * s] - v[i - s] - v[i + s] + v[i + 3 * s]) - 3. * (v[i - 2 * s] + v[i + 2 * s]) + 6. * v[i]; a * a };
    // hacia dónde van las líneas: 0 = a lo alto, 1 = a lo ancho
    let mut vh = vec![0.5f32; n]; let (mut pv, mut ph) = (vec![0f32; n], vec![0f32; n]); for y in 3..h - 3 { for x in 3..w - 3 { let i = y * w + x; pv[i] = paso_alto(i, w1); ph[i] = paso_alto(i, 1); } }
    for y in 4..h - 4 { for x in 4..w - 4 { let i = y * w + x; let a = (pv[i - w1] + pv[i] + pv[i + w1]).max(E2); let b = (ph[i - 1] + ph[i] + ph[i + 1]).max(E2); vh[i] = a / (a + b); } }
    let elige = |d: &[f32], i: usize| { let m = d[i]; let k = 0.25 * (d[i - w1 - 1] + d[i - w1 + 1] + d[i + w1 - 1] + d[i + w1 + 1]); if (0.5 - m).abs() < (0.5 - k).abs() { k } else { m } };
    let mut lp = vec![0f32; n]; for y in 1..h - 1 { for x in 1..w - 1 { let i = y * w + x; if c[i] != 1 { lp[i] = v[i] + 0.5 * (v[i - w1] + v[i + w1] + v[i - 1] + v[i + 1]) + 0.25 * (v[i - w1 - 1] + v[i - w1 + 1] + v[i + w1 - 1] + v[i + w1 + 1]); } } }
    // el verde donde no lo hay
    for y in 5..h - 5 { for x in 5..w - 5 { let i = y * w + x; if c[i] == 1 { continue; } let q = elige(&vh, i); let d = |a: usize, b: usize| (v[a] - v[b]).abs();
        let gn = E + d(i - w1, i + w1) + d(i, i - w2) + d(i - w1, i - w3) + d(i - w2, i - w4); let gs = E + d(i - w1, i + w1) + d(i, i + w2) + d(i + w1, i + w3) + d(i + w2, i + w4); let go = E + d(i - 1, i + 1) + d(i, i - 2) + d(i - 1, i - 3) + d(i - 2, i - 4); let ge = E + d(i - 1, i + 1) + d(i, i + 2) + d(i + 1, i + 3) + d(i + 2, i + 4);
        let e = |a: usize, b: usize| v[a] * (1. + (lp[i] - lp[b]) / (E + lp[i] + lp[b])); let (n_, s, o_, r) = (e(i - w1, i - w2), e(i + w1, i + w2), e(i - 1, i - 2), e(i + 1, i + 2));
        let ve = (gs * n_ + gn * s) / (gn + gs); let ho = (go * r + ge * o_) / (ge + go); o[i][1] = q * ho + (1. - q) * ve; } }
    // el rojo donde está el azul, y al revés: en diagonal
    let mut pq = vec![0.5f32; n]; for y in 4..h - 4 { for x in 4..w - 4 { let i = y * w + x; if c[i] == 1 { continue; } let s = |k: usize| { let f = |i: usize| paso_alto_d(v, i, k); (f(i - k) + f(i) + f(i + k)).max(E2) }; let (a, b) = (s(w1 + 1), s(w1 - 1)); pq[i] = a / (a + b); } }
    for y in 7..h - 7 { for x in 7..w - 7 { let i = y * w + x; if c[i] == 1 { continue; } let k = 2 - c[i] as usize; let q = elige(&pq, i); let g = |i: usize| o[i][1]; let r = |i: usize| o[i][k];
        let gr = |s: isize| { let p = |m: isize| (i as isize + m * s) as usize; E + (r(p(1)) - r(p(-1))).abs() + (r(p(1)) - r(p(3))).abs() + (g(i) - g(p(2))).abs() }; let di = |s: isize| { let p = (i as isize + s) as usize; r(p) - g(p) }; let w = w as isize;
        let (a, b, d, e) = (gr(-w - 1), gr(w + 1), gr(-w + 1), gr(w - 1)); let p = (a * di(w + 1) + b * di(-w - 1)) / (a + b); let s = (d * di(w - 1) + e * di(-w + 1)) / (d + e); let z = g(i) + (1. - q) * p + q * s; o[i][k] = z; } }
    // el rojo y el azul donde está el verde
    for y in 8..h - 8 { for x in 8..w - 8 { let i = y * w + x; if c[i] != 1 { continue; } let q = elige(&vh, i); for k in [0, 2] { let g = |i: usize| o[i][1]; let r = |i: usize| o[i][k];
        let gr = |s: isize| { let p = |m: isize| (i as isize + m * s) as usize; E + (g(i) - g(p(2))).abs() + (r(p(1)) - r(p(-1))).abs() + (r(p(1)) - r(p(3))).abs() }; let di = |s: isize| { let p = (i as isize + s) as usize; r(p) - g(p) }; let w = w as isize;
        let (a, b, d, e) = (gr(-w), gr(w), gr(-1), gr(1)); let ve = (a * di(w) + b * di(-w)) / (a + b); let ho = (d * di(1) + e * di(-1)) / (d + e); let z = g(i) + (1. - q) * ve + q * ho; o[i][k] = z; } } }
    o
}
#[inline(always)] fn paso_alto_d(v: &[f32], i: usize, s: usize) -> f32 { if i < 3 * s || i + 3 * s >= v.len() { return 0.; } let a = (v[i - 3 * s] - v[i - s] - v[i + s] + v[i + 3 * s]) - 3. * (v[i - 2 * s] + v[i + 2 * s]) + 6. * v[i]; a * a }

/// Fuji (X-Trans): el verde, por la dirección que menos cambia; el rojo y el azul, por su diferencia con el verde, sin cruzar bordes.
fn fuji(v: &[f32], c: &[u8], w: usize, h: usize) -> Vec<V3> {
    let n = w * h; let mut g = vec![0f32; n]; let (mut eh, mut ev) = (vec![[0f32; 2]; n], vec![[0f32; 2]; n]);
    let mira = |i: usize, s: usize| -> [f32; 2] { // (verde entre los dos más cercanos de esa línea, cuánto cambia)
        let f = |d: isize| (1..=3).map(|k| ((i as isize + d * k * s as isize) as usize, k)).find(|(j, _)| c[*j] == 1); match (f(-1), f(1)) { (Some((a, p)), Some((b, q))) => { let (p, q) = (p as f32, q as f32); [(v[a] * q + v[b] * p) / (p + q), (v[a] - v[b]).abs() / (p + q)] } (Some((a, _)), None) | (None, Some((a, _))) => [v[a], 1.], _ => [v[i], 10.] } };
    for y in 3..h - 3 { for x in 3..w - 3 { let i = y * w + x; eh[i] = mira(i, 1); ev[i] = mira(i, w); } }
    for y in 0..h { for x in 0..w { let i = y * w + x; g[i] = if c[i] == 1 { v[i] } else if y < 5 || x < 5 || y >= h - 5 || x >= w - 5 { eh[i][0].max(0.) } else { let (mut a, mut b) = (1e-5f32, 1e-5f32); for dy in 0..5 { for dx in 0..5 { let j = i + dy * w + dx - 2 * w - 2; a += eh[j][1]; b += ev[j][1]; } } let (a, b) = (1. / (a * a), 1. / (b * b)); (eh[i][0] * a + ev[i][0] * b) / (a + b) }; } }
    const P: [f32; 4] = [1., 0.72, 0.27, 0.05]; let mut o = vec![[0f32; 3]; n];
    for y in 0..h { for x in 0..w { let i = y * w + x; if y < 3 || x < 3 || y >= h - 3 || x >= w - 3 { o[i] = [g[i]; 3]; continue; } let gi = g[i]; let q = 1. / (0.02 + 0.25 * gi); let (mut s, mut p) = ([0f32; 3], [1e-9f32; 3]);
        for dy in 0..7usize { for dx in 0..7usize { let j = i + dy * w + dx - 3 * w - 3; let k = c[j] as usize; if k == 1 || k == 3 { continue; } let d = (g[j] - gi) * q; let t = P[dy.abs_diff(3)] * P[dx.abs_diff(3)] / (1. + d * d * 4.); s[k] += t * (v[j] - g[j]); p[k] += t; } }
        o[i] = [gi + s[0] / p[0], gi, gi + s[2] / p[2]]; } } o
}

// ---------- de la luz a la foto ----------

/// Cuánto brilla en pantalla (0 a 1) cada nivel de luz (en pasos). Medida contra lo que revela Apple con 23 cámaras: una sola curva vale para todas.
const PASOS: (f32, f32) = (-9., 11.5 / 12.);
const CURVA: [f32; 13] = [0., 0.006, 0.022, 0.057, 0.125, 0.211, 0.340, 0.514, 0.707, 0.876, 0.976, 0.996, 1.];
const SATURA: f32 = 1.054;
const EXPO: f32 = 0.8;                       // si la foto no trae un JPG con el que compararla
const Y: V3 = [0.2290, 0.6917, 0.0793];      // cuánto pesa cada color en la claridad (P3)
fn a_luz(v: f32) -> f32 { if v <= 0.04045 { v / 12.92 } else { ((v + 0.055) / 1.055).powf(2.4) } }
fn a_pantalla(v: f32) -> f32 { if v <= 0.0031308 { 12.92 * v } else { 1.055 * v.powf(1. / 2.4) - 0.055 } }

/// Una función guardada en una tabla que se mira por los bits del número: muchos puntos en lo oscuro y pocos en lo claro.
struct Tabla(Vec<f32>);
const T0: u32 = 0x3780_0000; const T1: usize = 21 * 256;      // de 2⁻¹⁶ a 2⁵
impl Tabla { fn de(f: impl Fn(f32) -> f32) -> Tabla { Tabla((0..=T1 + 1).map(|i| f(f32::from_bits(T0 + ((i as u32) << 15)))).collect()) }
    #[inline(always)] fn en(&self, v: f32) -> f32 { if !(v > 1.6e-5) { return self.0[0] * v.max(0.) * 65536.; } let b = v.to_bits() - T0; let i = ((b >> 15) as usize).min(T1); let t = (b & 0x7fff) as f32 / 32768.; self.0[i] + (self.0[i + 1] - self.0[i]) * t } }

/// La curva de arriba, suave entre punto y punto y sin rebotes (Fritsch–Carlson).
fn curva(v: f32) -> f32 {
    let x = ((v.max(1e-6).log2() - PASOS.0) / PASOS.1).clamp(0., 12.); let i = (x as usize).min(11); let t = x - i as f32; let d = |k: usize| CURVA[k + 1] - CURVA[k]; let m = |k: usize| if k == 0 { d(0) } else if k == 12 { d(11) } else { let (a, b) = (d(k - 1), d(k)); if a * b <= 0. { 0. } else { 2. * a * b / (a + b) } };
    let (t2, t3) = (t * t, t * t * t); CURVA[i] * (2. * t3 - 3. * t2 + 1.) + m(i) * (t3 - 2. * t2 + t) + CURVA[i + 1] * (3. * t2 - 2. * t3) + m(i + 1) * (t3 - t2)
}
struct Tono { luz: Tabla, pantalla: Tabla, k: f32 }
impl Tono {
    /// `propia` = la curva que trae el archivo (solo se usa la del iPhone).
    fn nuevo(expo: f32, propia: Option<&[[f32; 2]]>) -> Tono {
        let luz = match propia { Some(c) => Tabla::de(|v| { let v = v.min(1.); let i = c.partition_point(|p| p[0] <= v).clamp(1, c.len() - 1); let (a, b) = (c[i - 1], c[i]); a[1] + (b[1] - a[1]) * ((v - a[0]) / (b[0] - a[0]).max(1e-9)).clamp(0., 1.) }), None => Tabla::de(|v| a_luz(curva(v))) };
        Tono { luz, pantalla: Tabla::de(|v| a_pantalla(v.min(1.))), k: 2f32.powf(expo) }
    }
    #[inline(always)] fn en(&self, c: V3) -> V3 {
        // un color que no cabe en P3 pierde un poco de fuerza en vez de quedarse a cero
        let mut c = c; let mn = c[0].min(c[1]).min(c[2]); if mn < 0. { let y = (c[0] * Y[0] + c[1] * Y[1] + c[2] * Y[2]).max(0.); let t = y / (y - mn).max(1e-9); c = c.map(|v| (y + (v - y) * t).max(0.)); }
        let l = c.map(|v| self.luz.en(v * self.k)); let y = l[0] * Y[0] + l[1] * Y[1] + l[2] * Y[2]; l.map(|v| self.pantalla.en((y + (v - y) * SATURA).max(0.)))
    }
}

/// La exposición con la que la foto queda tan clara como el JPG de la cámara (si lo trae).
fn exposicion(s: &Sensor, b: &[u8]) -> f32 {
    let base = if s.dng.apple && s.dng.mapa.is_some() { 0. } else { EXPO }; let v = jpgs(b); let Some(j) = v.iter().filter(|j| j.1.max(j.2) >= 300).min_by_key(|j| j.1 * j.2).or(v.first()) else { return base };
    let Ok(im) = image::load_from_memory_with_format(&b[j.0..], image::ImageFormat::Jpeg) else { return base }; let im = im.into_rgb8(); let (w, h) = (im.width() as usize, im.height() as usize); let p = (w.max(h) / 160).max(1);
    let lum = |r: f32, g: f32, b: f32| 0.2126 * r + 0.7152 * g + 0.0722 * b; let filas: Vec<Vec<f32>> = (0..h / p).map(|y| (0..w / p).map(|x| { let mut s = 0.; for a in 0..p { for b in 0..p { let q = im.get_pixel((x * p + b) as u32, (y * p + a) as u32); s += lum(q[0] as f32, q[1] as f32, q[2] as f32); } } s / (p * p) as f32 / 255. }).collect()).collect();
    // algunas cámaras ponen barras negras arriba y abajo
    let negra = |f: &Vec<f32>| f.iter().filter(|v| **v > 0.03).count() * 20 < f.len(); let a = filas.iter().position(|f| !negra(f)).unwrap_or(0); let z = filas.iter().rposition(|f| !negra(f)).unwrap_or(filas.len().max(1) - 1); let mut l: Vec<f32> = filas[a.min(z)..(z + 1).min(filas.len())].concat(); if l.len() < 200 { return base; } l.sort_by(f32::total_cmp);
    let cu = |l: &[f32]| -> [f32; 17] { std::array::from_fn(|i| l[((0.1 + 0.05 * i as f32) * (l.len() - 1) as f32) as usize]) }; let ref_ = cu(&l); let mia = s.chica((s.w.max(s.h) / 160).max(2), [0.; 2]).0; let propia = s.dng.propia();
    let err = |e: f32| { let t = Tono::nuevo(e, propia); let mut m: Vec<f32> = mia.iter().map(|c| { let c = t.en(*c); lum(c[0], c[1], c[2]) }).collect(); m.sort_by(f32::total_cmp); let m = cu(&m); let (mut a, mut b) = (0., 0.); for i in 0..17 { let k = (-((ref_[i] - 0.5) / 0.3).powi(2)).exp(); a += (m[i] - ref_[i]).abs() * k; b += k; } a / b };
    let (mut mejor, mut e) = ((f32::MAX, base), base); for (r, d) in [(1.8f32, 0.3f32), (0.3, 0.05)] { let c = e; let n = (r / d).round() as i32; for i in -n..=n { let x = c + i as f32 * d; let v = err(x); if v < mejor.0 { mejor = (v, x); } } e = mejor.1; } if mejor.0 > 0.12 { base } else { e }
}
impl Dng { fn propia(&self) -> Option<&[[f32; 2]]> { (self.apple && self.mapa.is_some() && self.curva.len() > 2).then_some(&self.curva[..]) } }

/// Un RAW listo para revelar.
pub struct Crudo { s: Sensor, t: Tono, giro: u8, ruido: [f32; 2] }
/// Escribe cada píxel una sola vez y en su sitio, aunque trabajen varios hilos.
#[derive(Clone, Copy)] struct Destino(*mut u8); unsafe impl Send for Destino {} unsafe impl Sync for Destino {}

impl Crudo {
    pub fn abre(b: std::sync::Arc<Vec<u8>>) -> R<Crudo> { let bytes = b.clone(); let r = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| { let s = Sensor::lee(b)?; let e = exposicion(&s, &bytes); let t = Tono::nuevo(e, s.dng.propia()); let ruido = s.ruido(); Ok::<_, String>(Crudo { giro: giro(&bytes), s, t, ruido }) })); match r { Ok(Ok(c)) => Ok(c), _ => Err("Este RAW está dañado o es de una cámara que no conozco".into()) } }
    /// Ancho y alto de la foto ya derecha.
    pub fn medidas(&self) -> (u32, u32) { if self.giro >= 5 { (self.s.h as u32, self.s.w as u32) } else { (self.s.w as u32, self.s.h as u32) } }
    pub fn expo(&self) -> f32 { self.t.k.log2() }
    pub fn que_ruido(&self) -> [f32; 2] { self.ruido }

    /// En pequeño y deprisa (cada punto sale de varios del sensor), con el lado largo de al menos `lado`: para la vista previa y las miniaturas.
    pub fn pequena(&self, lado: u32) -> Foto {
        let n = (self.s.w.max(self.s.h) / lado.max(1) as usize).max(if self.s.xtrans { 3 } else { 2 }); let n = if self.s.xtrans { n / 3 * 3 } else { n / 2 * 2 }; let (v, w, h) = self.s.chica(n, self.ruido); let v: Vec<V3> = v.into_par_iter().map(|c| self.t.en(c)).collect();
        let mut px = vec![0u8; w * h * 8]; for (q, c) in v.iter().enumerate() { px[q * 8..q * 8 + 8].copy_from_slice(&Hondo::Medio.mete(*c, 0.)); } let o = Foto { px, w: w as u32, h: h as u32, p3: true, hondo: Hondo::Medio }; self.acaba(o, 1)
    }
    /// Entera. Va por franjas, para que lo de paso no ocupe memoria; las muy grandes se guardan en 10 bits por color (en vez de 16).
    pub fn entera(&self) -> Foto {
        let (w, h) = (self.s.w, self.s.h); let tope = if cfg!(target_os = "android") { 30_000_000 } else { 70_000_000 }; let f = if w * h > tope { Hondo::Diez } else { Hondo::Medio }; let k = f.bytes(); let mut px = vec![0u8; w * h * k]; let d = Destino(px.as_mut_ptr()); const N: usize = 64;
        let m = 2 + limpia_margen(self.ruido); let gira = if self.s.dng.deforma.is_some() { 1 } else { self.giro }; let ruido = self.ruido[0];
        (0..h.div_ceil(N)).into_par_iter().for_each(|b| { let d = d; let y0 = b * N; let n = N.min(h - y0); let mut lin = self.s.franja(y0, n, m); let bw = w + 2 * m; limpia(&mut lin, bw, n + 2 * m, self.ruido);
            // solo hacen falta dos píxeles de margen para afilar
            let (e, bh) = (m - 2, n + 4); let mut p: Vec<V3> = Vec::with_capacity((w + 4) * bh); for j in 0..bh { let v = (y0 as f32 + j as f32 - 1.5) / h as f32; for i in 0..w + 4 { p.push(self.t.en(self.s.color(lin[(j + e) * bw + i + e], (i as f32 - 1.5) / w as f32, v))); } } drop(lin);
            if self.s.cfa.is_some() { p = afila(&p, w + 4, bh, ruido); } for y in 0..n { for x in 0..w { let s = sitio(gira, x, y0 + y, w, h) * k; let q = f.mete(p[(y + 2) * (w + 4) + x + 2], trama(x, y0 + y)); unsafe { std::ptr::copy_nonoverlapping(q.as_ptr(), d.0.add(s), k); } } } });
        let (w, h) = if gira >= 5 { (h, w) } else { (w, h) }; self.acaba(Foto { px, w: w as u32, h: h as u32, p3: true, hondo: f }, gira)
    }
    /// Quita la deformación del objetivo (si el archivo dice cuál es) y pone la foto derecha. `hecho` = el giro que ya lleva.
    fn acaba(&self, mut o: Foto, hecho: u8) -> Foto {
        if let Some(d) = &self.s.dng.deforma { endereza(&mut o, d); } if hecho == self.giro { return o; }
        let (w, h, k) = (o.w as usize, o.h as usize, o.hondo.bytes()); let mut px = vec![0u8; o.px.len()]; for y in 0..h { for x in 0..w { let (a, b) = ((y * w + x) * k, sitio(self.giro, x, y, w, h) * k); px[b..b + k].copy_from_slice(&o.px[a..a + k]); } } let (w, h) = if self.giro >= 5 { (o.h, o.w) } else { (o.w, o.h) }; Foto { px, w, h, ..o }
    }
}
/// Dónde cae cada píxel al girar la foto (1 a 8, como en el EXIF).
#[inline(always)] fn sitio(giro: u8, x: usize, y: usize, w: usize, h: usize) -> usize { match giro { 2 => y * w + w - 1 - x, 3 => (h - 1 - y) * w + w - 1 - x, 4 => (h - 1 - y) * w + x, 5 => x * h + y, 6 => x * h + h - 1 - y, 7 => (w - 1 - x) * h + h - 1 - y, 8 => (w - 1 - x) * h + y, _ => y * w + x } }

impl Sensor {
    /// Cuánto ruido tiene la foto (claridad y color, en la escala de `limpia`): lo que cambia un punto con el de tres más allá en las zonas más lisas.
    fn ruido(&self) -> [f32; 2] {
        if self.h < 64 || self.w < 256 { return [0.; 2]; }
        let mut v: Vec<[f32; 3]> = (0..32usize).into_par_iter().flat_map_iter(|k| { let y = self.h / 33 * (k + 1); let y = y.min(self.h - 8); let l: Vec<V3> = self.franja(y, 8, 0).into_iter().map(separa).collect(); (0..self.w / 32).filter_map(|a| { let (mut s, mut n) = ([0f32; 3], 0.); let mut luz = 0.; for j in 0..8 { for i in 0..29 { let q = j * self.w + a * 32 + i; for c in 0..3 { s[c] += (l[q][c] - l[q + 3][c]).powi(2); } luz += l[q][0]; n += 1.; } } luz /= n; let s = s.map(|v| (v / n / 2.).sqrt()); (luz > 0.12 && luz < 0.9).then_some([s[0], ((s[1] * s[1] + s[2] * s[2]) / 2.).sqrt(), luz]) }).collect::<Vec<_>>() }).collect();
        if v.len() < 50 { return [0.; 2]; } let k = v.len() / 6; let mut q = |c: usize| { v.sort_by(|a, b| a[c].total_cmp(&b[c])); v[k][c] }; [q(0), q(1)]
    }
}
/// Claridad y dos colores, en una escala en la que el ruido es igual en lo claro que en lo oscuro.
#[inline(always)] fn separa(c: V3) -> V3 { let r = c.map(|v| v.max(0.).sqrt()); [0.25 * r[0] + 0.5 * r[1] + 0.25 * r[2], r[0] - r[1], r[2] - r[1]] }
#[inline(always)] fn junta3(v: V3) -> V3 { let g = v[0] - 0.25 * (v[1] + v[2]); let r = [g + v[1], g, g + v[2]]; r.map(|v| if v > 0. { v * v } else { 0. }) }
/// Cuántas pasadas hacen falta para el ruido de color: cada una mira el doble de lejos que la anterior.
fn pasadas(r: [f32; 2]) -> usize { if r[1] < 0.006 { 0 } else if r[1] < 0.012 { 2 } else if r[1] < 0.025 { 3 } else { 4 } }
fn limpia_margen(r: [f32; 2]) -> usize { (1 << pasadas(r)) - 1 }
/// Quita el ruido antes de dar brillo: el de color casi entero y el de claridad a medias (que quede algo de grano), sin cruzar bordes.
/// Son pasadas de 3 × 3 cada vez más abiertas; cada vecino cuenta según lo que se parece.
fn limpia(v: &mut [V3], w: usize, h: usize, r: [f32; 2]) {
    let n = pasadas(r); if n == 0 || w < 8 || h < 8 { return; } let mut a: [Vec<f32>; 3] = std::array::from_fn(|_| Vec::with_capacity(v.len())); for c in v.iter() { let s = separa(*c); for i in 0..3 { a[i].push(s[i]); } }
    let claro = a[0].clone(); let mut o: [Vec<f32>; 3] = std::array::from_fn(|_| vec![0f32; v.len()]);
    for q in 0..n {
        let s = 1isize << q; let f = 0.72f32.powi(q as i32); let (kl, kc) = (1. / (11. * (r[0] * f).powi(2) + 1e-9), 1. / (26. * (r[1] * f).powi(2) + 1e-9)); let kx = 1. / (30. * r[0] * r[0] + 1e-9);
        let fila = |y: usize, ol: &mut [f32], oa: &mut [f32], ob: &mut [f32]| {
            let (l0, a0, b0) = (&a[0][y * w..][..w], &a[1][y * w..][..w], &a[2][y * w..][..w]); let mut pl = vec![1f32; w]; let mut pc = vec![1f32; w]; ol.copy_from_slice(l0); oa.copy_from_slice(a0); ob.copy_from_slice(b0);
            for dy in [-s, 0, s] { for dx in [-s, 0, s] { if dx == 0 && dy == 0 { continue; } let yy = espejo(y as isize + dy, h); let (l1, a1, b1) = (&a[0][yy * w..][..w], &a[1][yy * w..][..w], &a[2][yy * w..][..w]); let g = if dx == 0 || dy == 0 { 0.8 } else { 0.6 };
                let (x0, x1) = ((-dx).max(0) as usize, (w as isize - dx.max(0)) as usize); if x1 <= x0 { continue; } let m = x1 - x0; let z = (x0 as isize + dx) as usize;
                let (l0, a0, b0, l1, a1, b1) = (&l0[x0..x1], &a0[x0..x1], &b0[x0..x1], &l1[z..z + m], &a1[z..z + m], &b1[z..z + m]); let (ol, oa, ob, pl, pc) = (&mut ol[x0..x1], &mut oa[x0..x1], &mut ob[x0..x1], &mut pl[x0..x1], &mut pc[x0..x1]);
                for i in 0..m { let (d, e, f) = (l1[i] - l0[i], a1[i] - a0[i], b1[i] - b0[i]); let t = 1. / (1. + d * d * kl); let t = g * t * t; ol[i] += l1[i] * t; pl[i] += t; let u = 1. / (1. + (e * e + f * f) * kc + d * d * kx); let u = g * u * u; oa[i] += a1[i] * u; ob[i] += b1[i] * u; pc[i] += u; } } }
            for i in 0..w { ol[i] /= pl[i]; oa[i] /= pc[i]; ob[i] /= pc[i]; } };
        let [o0, o1, o2] = &mut o; for (y, ((x, y1), z)) in o0.chunks_exact_mut(w).zip(o1.chunks_exact_mut(w)).zip(o2.chunks_exact_mut(w)).enumerate() { fila(y, x, y1, z); } if q >= 2 { o[0].copy_from_slice(&a[0]); } std::mem::swap(&mut a, &mut o);
    }
    let cuanto = 0.5 + 0.35 * ((r[0] - 0.006) / 0.02).clamp(0., 1.); for (i, c) in v.iter_mut().enumerate() { *c = junta3([claro[i] + (a[0][i] - claro[i]) * cuanto, a[1][i], a[2][i]]); }
}

/// Un poco de desorden para que en 10 bits no se vean escalones en los cielos.
#[inline(always)] fn trama(x: usize, y: usize) -> f32 { let v = 0.06711056 * x as f32 + 0.00583715 * y as f32; (52.982918 * (v - v.floor())).fract() - 0.5 }

/// Afila lo que ablanda el sensor, sin subir el ruido ni dejar cercos. Los dos píxeles del borde no los toca.
fn afila(p: &[V3], w: usize, h: usize, ruido: f32) -> Vec<V3> {
    let y: Vec<f32> = p.iter().map(|c| c[0] * Y[0] + c[1] * Y[1] + c[2] * Y[2]).collect(); let k = 6. * ruido * ruido + 1e-7; let mut o = p.to_vec();
    for j in 1..h - 1 { for i in 1..w - 1 { let q = j * w + i; let l = y[q]; let v = [y[q - 1], y[q + 1], y[q - w], y[q + w]]; let b = 0.25 * l + 0.125 * (v[0] + v[1] + v[2] + v[3]) + 0.0625 * (y[q - w - 1] + y[q - w + 1] + y[q + w - 1] + y[q + w + 1]); let d = l - b; let u = d * d / (d * d + k);
        let (mn, mx) = v.iter().fold((l, l), |a, v| (a.0.min(*v), a.1.max(*v))); let e = (l + NITIDEZ * d * u).clamp(mn - 0.03, mx + 0.03) - l; o[q] = p[q].map(|v| (v + e).clamp(0., 1.)); } } o
}
const NITIDEZ: f32 = 0.9;

/// Deshace la deformación del objetivo con los números que trae el DNG (drones, compactas…).
fn endereza(f: &mut Foto, d: &Deforma) {
    let (w, h) = (f.w as usize, f.h as usize); let k = f.hondo.bytes(); let (cx, cy) = (d.cx * w as f64, d.cy * h as f64); let m = [(0., 0.), (w as f64, 0.), (0., h as f64), (w as f64, h as f64)].iter().map(|(x, y)| (x - cx).hypot(y - cy)).fold(0., f64::max); let src = &f.px; let hondo = f.hondo; let mut o = vec![0u8; src.len()];
    let lee = |x: isize, y: isize| hondo.saca(&src[(y.clamp(0, h as isize - 1) as usize * w + x.clamp(0, w as isize - 1) as usize) * k..]); let cub = |t: f32| [((-0.5 * t + 1.) * t - 0.5) * t, (1.5 * t - 2.5) * t * t + 1., ((-1.5 * t + 2.) * t + 0.5) * t, (0.5 * t - 0.5) * t * t];
    o.par_chunks_exact_mut(w * k).enumerate().for_each(|(y, fila)| for (x, s) in fila.chunks_exact_mut(k).enumerate() {
        let (dx, dy) = ((x as f64 + 0.5 - cx) / m, (y as f64 + 0.5 - cy) / m); let r = dx * dx + dy * dy; let mut c = [0f32; 3]; for q in 0..3 { if q > 0 && d.k.len() == 1 { break; } let a = &d.k[q.min(d.k.len() - 1)]; let g = a[0] + r * (a[1] + r * (a[2] + r * a[3])); let (sx, sy) = (cx + m * (g * dx + 2. * a[4] * dx * dy + a[5] * (r + 2. * dx * dx)) - 0.5, cy + m * (g * dy + 2. * a[5] * dx * dy + a[4] * (r + 2. * dy * dy)) - 0.5);
            let (ix, iy) = (sx.floor(), sy.floor()); let (px, py) = (cub((sx - ix) as f32), cub((sy - iy) as f32)); let mut v = [0f32; 3]; for j in 0..4 { for i in 0..4 { let p = lee(ix as isize + i as isize - 1, iy as isize + j as isize - 1); let t = px[i] * py[j]; for e in 0..3 { v[e] += p[e] * t; } } } if d.k.len() == 1 { c = v; } else { c[q] = v[q]; } }
        s.copy_from_slice(&hondo.mete(c.map(|v| v.clamp(0., 1.)), 0.)[..k]); }); f.px = o;
}
