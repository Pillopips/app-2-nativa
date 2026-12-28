//! La luna de la foto: encontrarla sola (un disco claro con relieve sobre cielo liso) o medirla donde se toca (también pequeña, creciente,
//! quemada o de día), y calcular dónde hay que dejarla ANTES del filtro para que salga como dice el control «Luna»: a 0, sin tocar; a 12,
//! apagada y con las manchas marcadas. Lo aplica el sombreador `develop`.
//! Es la misma cuenta que Luna.swift y tools/procesador/luna.py: si cambia una, cambiar las tres.
use crate::datos::N;
use std::{f32::consts::{FRAC_PI_4, PI}, sync::Arc};

#[derive(Clone, Debug)]
pub struct Luna {
    /// Centro (fracción de la foto) y radio (fracción del lado largo).
    pub x: f32, pub y: f32, pub r: f32,
    /// Brillo del cielo que la rodea, y de la luna: de lo más oscuro a lo más claro.
    pub ring: f32, pub p2: f32, pub p10: f32, pub p50: f32, pub p90: f32,
    /// Su color, con brillo 1, y el del cielo.
    pub col: [f32; 3], pub cielo: [f32; 3],
    /// Hasta dónde llega su resplandor (en radios, de más).
    pub halo: f32,
    /// El cielo de alrededor por casillas (`NA` direcciones × `ND` distancias): su color medio y cuántos puntos tiene.
    pub mapa: Arc<Vec<[f32; 4]>>,
    /// De dónde sale su luz: el centro de lo iluminado (en radios) y el radio de un disco igual de grande. Llena, 0, 0 y 1.
    pub luz: [f32; 3],
}
/// El control a 12 con un filtro: brillo y contraste que hay que darle antes de la tabla, y el brillo que sale sin tocarla y así.
#[derive(Clone, Copy, Debug)]
pub struct Ajuste { pub t: f32, pub k: f32, pub de: f32, pub a: f32 }

/// Lado largo de la copia en la que se busca, y de la copia en la que se mide al tocarla.
pub const LADO: u32 = 768;
pub const LADO_TOCA: u32 = 2048;
/// Por dónde empieza el control al poner un filtro de VSCO.
pub const EMPIEZA: f32 = 8.;
/// Lo más oscuro de la luna nunca llega al cielo (LUNA_FLOOR en Develop.metal).
const SUELO: f32 = 0.08;
/// El mapa del cielo de alrededor: 24 direcciones y 38 distancias, cada cuarto de radio desde 1,15.
const NA: usize = 24;
const ND: usize = 38;
const D0: f32 = 1.15;
const DP: f32 = 0.25;
/// Cuántos números recibe el sombreador.
pub const NUMEROS: usize = 40;

fn luma(c: [f32; 3]) -> f32 { 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2] }
fn cuantil(v: &[f32], q: f32) -> f32 { let p = q * (v.len() - 1) as f32; let i = p as usize; v[i] + (v[(i + 1).min(v.len() - 1)] - v[i]) * (p - i as f32) }
fn hip(a: f32, b: f32) -> f32 { (a * a + b * b).sqrt() }

/// La foto en pequeño: RGBA de 8 bits y su brillo.
struct Foto<'a> { px: &'a [u8], y: Vec<f32>, w: usize, h: usize }
impl Foto<'_> {
    fn nueva(px: &[u8], w: usize, h: usize) -> Foto<'_> { let mut f = Foto { px, y: vec![], w, h }; f.y = (0..w * h).map(|i| luma(f.rgb(i))).collect(); f }
    fn rgb(&self, i: usize) -> [f32; 3] { [self.px[i * 4] as f32 / 255., self.px[i * 4 + 1] as f32 / 255., self.px[i * 4 + 2] as f32 / 255.] }
    fn largo(&self) -> f32 { self.w.max(self.h) as f32 }
    fn media(&self, ids: &[usize]) -> [f32; 3] { let mut s = [0f32; 3]; for &p in ids { let c = self.rgb(p); for k in 0..3 { s[k] += c[k]; } } s.map(|v| v / ids.len() as f32) }
    /// El color de la luna, con brillo 1: el de los puntos de brillo medio.
    fn tinte(&self, ids: &[usize], p50: f32) -> [f32; 3] {
        let mut c = [0f32; 3]; for &p in ids { if (self.y[p] - p50).abs() <= 0.02 { let q = self.rgb(p); for k in 0..3 { c[k] += q[k]; } } }
        let l = luma(c); if l > 1e-4 { c.map(|v| v / l) } else { [1.; 3] }
    }
}

// ---------- encontrarla sola ----------

/// Busca la luna en la foto reducida a `LADO` px como mucho, en RGBA de 8 bits.
pub fn busca(px: &[u8], w: usize, h: usize) -> Option<Luna> {
    let f = Foto::nueva(px, w, h); let y = &f.y; let (largo, corto) = (f.largo(), w.min(h) as f32);
    let mut vistas: Vec<Luna> = vec![]; let mut et = vec![0u32; w * h]; let mut n = 0u32; let mut pila: Vec<usize> = vec![];
    for i in 0..20 {
        let t = 0.92 - 0.04 * i as f32; let base = n;
        for s in 0..w * h {
            if y[s] <= t || et[s] > base { continue; }
            // una mancha: todo lo que pasa del umbral y se toca
            n += 1; et[s] = n; pila.push(s); let (mut x0, mut x1, mut y0, mut y1, mut area) = (w, 0, h, 0, 0usize);
            while let Some(p) = pila.pop() {
                let (a, b) = (p % w, p / w); area += 1; x0 = x0.min(a); x1 = x1.max(a); y0 = y0.min(b); y1 = y1.max(b);
                let mut ve = |q: usize| if y[q] > t && et[q] <= base { et[q] = n; pila.push(q); };
                if a > 0 { ve(p - 1); } if a + 1 < w { ve(p + 1); } if b > 0 { ve(p - w); } if b + 1 < h { ve(p + w); }
            }
            // ¿es redonda y de un tamaño razonable?
            let (bw, bh) = ((x1 - x0 + 1) as f32, (y1 - y0 + 1) as f32); let r = bw.max(bh) / 2.; let lleno = area as f32 / (FRAC_PI_4 * bw * bh);
            if area < 50 || area as f32 > 0.30 * (w * h) as f32 || 2. * r > 0.70 * corto || r < 0.0075 * largo || bw.min(bh) < 0.78 * 2. * r || !(lleno > 0.86 && lleno < 1.12) { continue; }
            let Some(q) = mira(&f, &et, n, x0 as f32 + bw / 2. - 0.5, y0 as f32 + bh / 2. - 0.5, r) else { continue };
            match vistas.iter_mut().find(|o| hip((o.x - q.x) * w as f32, (o.y - q.y) * h as f32) < o.r.max(q.r) * largo) {
                None => vistas.push(q), Some(o) => if q.r < 1.6 * o.r { *o = q }          // se queda con el disco entero: el umbral más bajo con el que sigue siendo redondo
            }
        }
    }
    vistas.into_iter().reduce(|a, b| if b.r > a.r { b } else { a }).map(|l| resplandor(&f, l))             // luna solo hay una
}

/// En cuántas de 36 direcciones llena casi hasta el borde y no pasa de él (una luna, en casi todas; una cara o un letrero, no).
fn redonda(et: &[u32], id: u32, w: usize, h: usize, cx: f32, cy: f32, r: f32) -> usize {
    (0..36).filter(|k| { let g = *k as f32 * PI / 18.; let (c, s) = (g.cos(), g.sin());
        let dentro = |q: f32| { let (a, b) = ((cx + q * c + 0.5).floor(), (cy + q * s + 0.5).floor()); a >= 0. && b >= 0. && (a as usize) < w && (b as usize) < h && et[b as usize * w + a as usize] == id };
        dentro(0.85 * r) && !dentro(1.15 * r + 1.) }).count()
}

/// Mira el disco y el anillo de cielo que lo rodea: ¿clara, con relieve, sin quemar y sobre un cielo liso y más oscuro?
fn mira(f: &Foto, et: &[u32], id: u32, cx: f32, cy: f32, r: f32) -> Option<Luna> {
    let (w, h) = (f.w, f.h); let vueltas = redonda(et, id, w, h, cx, cy, r); if vueltas < 27 { return None; }
    let (ra, rb) = (1.25 * r + 1., 1.9 * r + 2.); let (mut fuera, mut ids) = (vec![], vec![]);
    for b in (cy - rb).floor().max(0.) as usize..=((cy + rb).ceil() as usize).min(h - 1) { for a in (cx - rb).floor().max(0.) as usize..=((cx + rb).ceil() as usize).min(w - 1) {
        let d = hip(a as f32 - cx, b as f32 - cy); let p = b * w + a; if d > ra && d < rb { fuera.push(p); } else if d < r - 1. && et[p] == id { ids.push(p); }
    } }
    if ids.len() < 9 || (fuera.len() as f32) < 0.62 * PI * (rb * rb - ra * ra) { return None; }
    let orden = |l: &[usize]| { let mut v: Vec<f32> = l.iter().map(|&p| f.y[p]).collect(); v.sort_by(f32::total_cmp); v }; let (cielo, disco) = (orden(&fuera), orden(&ids));
    let ring = cuantil(&cielo, 0.8); let (p2, p10, p50, p90) = (cuantil(&disco, 0.02), cuantil(&disco, 0.1), cuantil(&disco, 0.5), cuantil(&disco, 0.9)); let quemado = disco.iter().filter(|v| **v > 0.97).count() as f32 / disco.len() as f32;
    // con más relieve es un letrero o un reloj; si no es bien redonda, una cara
    if !(p50 >= 0.55 && p90 >= 0.72 && cuantil(&cielo, 0.9) - cuantil(&cielo, 0.1) <= 0.11 && p10 - ring >= 0.10 && p50 - ring >= 0.22 && quemado <= 0.55 && p90 - p10 >= 0.012 && p90 - p10 <= if vueltas >= 33 { 0.45 } else { 0.35 }) { return None; }
    Some(Luna { x: (cx + 0.5) / w as f32, y: (cy + 0.5) / h as f32, r: r / f.largo(), ring, p2, p10, p50, p90, col: f.tinte(&ids, p50), cielo: f.media(&fuera), halo: 0., mapa: Default::default(), luz: [0., 0., 1.] })
}

/// Lo último, para las dos maneras de encontrarla: su tamaño de verdad, hasta dónde llega su luz y cómo es el cielo de alrededor.
fn resplandor(f: &Foto, l: Luna) -> Luna { let mut l = halo(f, afina(f, l)); l.mapa = Arc::new(alrededor(f, &l)); l.luz = iluminada(f, &l); l }
fn iluminada(f: &Foto, l: &Luna) -> [f32; 3] {
    let (w, h) = (f.w, f.h); let (r, x, y) = (l.r * f.largo(), l.x * w as f32 - 0.5, l.y * h as f32 - 0.5); let t = 0.5 * (l.ring + l.p50); let (mut n, mut k, mut sx, mut sy) = (0f64, 0f64, 0f64, 0f64);
    for b in (y - r).max(0.) as usize..=((y + r).max(0.) as usize + 1).min(h - 1) { for a in (x - r).max(0.) as usize..=((x + r).max(0.) as usize + 1).min(w - 1) { let (dx, dy) = ((a as f32 - x) / r, (b as f32 - y) / r); if hip(dx, dy) < 0.97 { n += 1.; if f.y[b * w + a] > t { k += 1.; sx += dx as f64; sy += dy as f64; } } } }
    let q = k / n.max(1.); if q > 0.8 || k < 5. { [0., 0., 1.] } else { [(sx / k) as f32, (sy / k) as f32, q.sqrt() as f32] }
}

/// Con mucho resplandor, la mancha clara es más grande que la luna: si más adentro hay un borde mucho más marcado, la luna es esa.
fn afina(f: &Foto, l: Luna) -> Luna {
    let (w, h) = (f.w, f.h); let r = l.r * f.largo(); let (x0, y0) = (l.x * w as f32 - 0.5, l.y * h as f32 - 0.5); let (de, paso) = ((0.06 * r).max(1.), (0.02 * r).max(0.25)); if w < 3 || h < 3 { return l; }
    let dir: Vec<(f32, f32)> = (0..36).map(|k| { let a = k as f32 * PI / 18.; (a.cos(), a.sin()) }).collect();
    let en = |q: f32, x: f32, y: f32, d: (f32, f32)| { let (a, b) = ((x + q * d.0).clamp(0., w as f32 - 1.001), (y + q * d.1).clamp(0., h as f32 - 1.001)); let (i, j) = (a as usize, b as usize); let (u, v) = (a - i as f32, b - j as f32); let p = j * w + i;
        (f.y[p] * (1. - u) + f.y[p + 1] * u) * (1. - v) + (f.y[p + w] * (1. - u) + f.y[p + w + 1] * u) * v };
    let baja = |q: f32, x: f32, y: f32, d: (f32, f32)| en(q - de, x, y, d) - en(q + de, x, y, d);
    // el escalón más marcado entre dos distancias: cuánto baja el brillo (en la dirección del medio) y dónde
    let escalon = |a: f32, b: f32, x: f32, y: f32| { let mut m = (f32::MIN, 0.); for i in 0..=((b - a) / paso) as usize { let q = a + paso * i as f32; let mut v: Vec<f32> = dir.iter().map(|&d| baja(q, x, y, d)).collect(); v.sort_by(f32::total_cmp); let c = cuantil(&v, 0.5); if c > m.0 { m = (c, q); } } m };
    // la mancha puede estar descentrada (más resplandor o nubes por un lado): el centro sale de lo más claro, si es redondo
    let cerca = |x: f32, y: f32, al: f32| { let (a0, a1, b0, b1) = ((x - al).max(0.) as usize, ((x + al).max(0.) as usize + 1).min(w - 1), (y - al).max(0.) as usize, ((y + al).max(0.) as usize + 1).min(h - 1)); (b0..=b1).flat_map(move |b| (a0..=a1).map(move |a| (b * w + a, hip(a as f32 - x, b as f32 - y)))) };
    let orden = |v: &[usize]| { let mut v: Vec<f32> = v.iter().map(|&p| f.y[p]).collect(); v.sort_by(f32::total_cmp); v };
    let den: Vec<usize> = cerca(x0, y0, r).filter(|p| p.1 < r).map(|p| p.0).collect(); if den.is_empty() { return l; } let t = cuantil(&orden(&den), 0.98) - 0.05;
    let (mut n, mut sx, mut sy, mut sq) = (0f64, 0f64, 0f64, 0f64); for &p in &den { if f.y[p] > t { let (a, b) = ((p % w) as f64 - x0 as f64, (p / w) as f64 - y0 as f64); n += 1.; sx += a; sy += b; sq += a * a + b * b; } }
    let (mx, my) = (sx / n.max(1.), sy / n.max(1.)); let rc = (n / std::f64::consts::PI).sqrt(); let ex = (2. * (sq / n.max(1.) - mx * mx - my * my)).max(0.).sqrt(); let (cx, cy) = if n > 0. && ex < 1.12 * rc && rc > 0.25 * r as f64 { (x0 + mx as f32, y0 + my as f32) } else { (x0, y0) };
    let (m, q) = escalon(0.3 * r, 0.88 * r, cx, cy); if m < 0.05 || m < 1.5 * escalon(0.9 * r, 1.12 * r, x0, y0).0 { return l; }
    let mut borde = vec![]; for &d in &dir { let (mut b, mut en) = (f32::MIN, 0.); for i in -8..=8 { let v = i as f32 / 8. * 0.22 * q; let c = baja(q + v, cx, cy, d); if c > b { b = c; en = q + v; } } if b > 0.5 * m { borde.push((cx + en * d.0, cy + en * d.1)); } }
    if borde.len() < 12 { return l; } let Some((x, y, r1)) = circulo(&borde) else { return l }; let r1 = r1 - 0.5; if (r1 - q).abs() > 0.25 * q || hip(x - x0, y - y0) > 0.8 * r || r1 < 2. { return l; }
    let (mut dentro, mut anillo) = (vec![], vec![]); for (p, d) in cerca(x, y, 1.9 * r1 + 3.) { if d < (r1 - 1.).max(0.75 * r1) { dentro.push(p); } else if d > 1.25 * r1 + 1. && d < 1.9 * r1 + 2. { anillo.push(p); } } if dentro.len() < 5 || anillo.len() < 8 { return l; }
    let v = orden(&dentro); let ring = cuantil(&orden(&anillo), 0.8); let a = |q: f32| cuantil(&v, q).max(ring + 0.02); let p50 = a(0.5);
    Luna { x: (x + 0.5) / w as f32, y: (y + 0.5) / h as f32, r: r1 / f.largo(), ring, p2: a(0.02), p10: a(0.1), p50, p90: a(0.9), col: f.tinte(&dentro, p50), cielo: f.media(&anillo), halo: 0., ..l }
}

/// El color medio del cielo en cada casilla de alrededor, y cuántos puntos tiene.
fn alrededor(f: &Foto, l: &Luna) -> Vec<[f32; 4]> {
    let (w, h) = (f.w, f.h); let (r, x, y) = (l.r * f.largo(), l.x * w as f32 - 0.5, l.y * h as f32 - 0.5); let al = (D0 + ND as f32 * DP) * r; let mut s = vec![[0f64; 4]; NA * ND];
    for b in (y - al).max(0.) as usize..=((y + al).max(0.) as usize + 1).min(h - 1) { for a in (x - al).max(0.) as usize..=((x + al).max(0.) as usize + 1).min(w - 1) {
        let (dx, dy) = (a as f32 - x, b as f32 - y); let d = hip(dx, dy) / r; if d < D0 { continue; } let j = ((d - D0) / DP) as usize; if j >= ND { continue; }
        let g = ((dy.atan2(dx) / (2. * PI) + 0.5) * NA as f32).floor() as usize % NA; let c = f.rgb(b * w + a); let q = &mut s[j * NA + g]; for k in 0..3 { q[k] += c[k] as f64; } q[3] += 1.;
    } }
    s.iter().map(|q| { let n = q[3].max(1.); [(q[0] / n) as f32, (q[1] / n) as f32, (q[2] / n) as f32, q[3] as f32] }).collect()
}

/// Una luna quemada lleva luz alrededor: hasta dónde llega y cómo es el cielo de detrás.
fn halo(f: &Foto, l: Luna) -> Luna {
    let (w, h) = (f.w, f.h); let (r, cx, cy) = (l.r * f.largo(), l.x * w as f32 - 0.5, l.y * h as f32 - 0.5); let al = 5.2 * r + 4.;
    let (a0, a1, b0, b1) = ((cx - al).max(0.) as usize, ((cx + al).max(0.) as usize + 1).min(w - 1), (cy - al).max(0.) as usize, ((cy + al).max(0.) as usize + 1).min(h - 1));
    let banda = |de: f32, a: f32| { let mut o = vec![]; for y in b0..=b1 { for x in a0..=a1 { let d = hip(x as f32 - cx, y as f32 - cy); if d > de && d < a { o.push(y * w + x); } } } o };
    let orden = |l: &[usize]| { let mut v: Vec<f32> = l.iter().map(|&p| f.y[p]).collect(); v.sort_by(f32::total_cmp); v };
    let medio = |j: i32| { let i = 1.25 * r + 1. + 0.4 * r * j as f32; let v = orden(&banda(i, i + 0.4 * r + 1.)); (v.len() > 8).then(|| cuantil(&v, 0.5)) };
    let Some(mut m) = medio(0) else { return l }; let mut j = 0;
    while j < 8 { match medio(j + 1) { Some(n) if m - n >= 0.015 => { m = n; j += 1; } _ => break } }
    if j == 0 { return l; } let mas = 0.4 * r * j as f32; let ids = banda(1.25 * r + 1. + mas, 1.9 * r + 2. + mas); if ids.len() <= 8 { return l; }
    Luna { halo: 0.4 * j as f32, ring: cuantil(&orden(&ids), 0.8).min(l.ring), cielo: f.media(&ids), ..l }
}

// ---------- medirla donde se toca ----------

/// La luna que hay donde se toca (`tx`, `ty`: fracción de la foto), en la foto reducida a `LADO_TOCA`. En cualquier fase.
pub fn toca(px: &[u8], w: usize, h: usize, tx: f32, ty: f32) -> Option<Luna> {
    let f = Foto::nueva(px, w, h); let mut mejor: Option<Luna> = None;
    // tres ventanas: lunas pequeñas, medianas y grandes; se queda con la más grande que salga
    for s in [0.07, 0.18, 0.45] { if let Some(l) = ventana(&f, tx * w as f32, ty * h as f32, s * f.largo()) { if l.r > 1.02 * mejor.as_ref().map_or(0., |m| m.r) { mejor = Some(l); } } }
    mejor.map(|l| resplandor(&f, l))
}

fn ventana(f: &Foto, tx: f32, ty: f32, medio: f32) -> Option<Luna> {
    let (w, h, y, largo) = (f.w, f.h, &f.y, f.largo());
    let (a0, a1, b0, b1) = ((tx - medio).max(0.) as usize, ((tx + medio).max(0.) as usize).min(w - 1), (ty - medio).max(0.) as usize, ((ty + medio).max(0.) as usize).min(h - 1)); if a1 <= a0 || b1 <= b0 { return None; }
    let mut todo = Vec::with_capacity((a1 - a0 + 1) * (b1 - b0 + 1)); let (mut semilla, mut pico) = (usize::MAX, -1f32);
    for b in b0..=b1 { for a in a0..=a1 { let v = y[b * w + a]; todo.push(v); if v > pico && hip(a as f32 + 0.5 - tx, b as f32 + 0.5 - ty) < 0.04 * largo { pico = v; semilla = b * w + a; } } }          // lo más claro junto al dedo
    todo.sort_unstable_by(f32::total_cmp); let cielo = cuantil(&todo, 0.5); if semilla == usize::MAX || pico - cielo < 0.06 { return None; }
    for q in [0.25, 0.35, 0.45, 0.55, 0.65, 0.75] {
        let t = cielo + q * (pico - cielo); if y[semilla] <= t { continue; }
        // la mancha que toca el dedo
        let mut on = vec![false; w * h]; let (mut pila, mut ids) = (vec![semilla], vec![]); on[semilla] = true; let (mut x0, mut x1, mut y0, mut y1) = (w, 0, h, 0);
        while let Some(p) = pila.pop() {
            let (a, b) = (p % w, p / w); ids.push(p); x0 = x0.min(a); x1 = x1.max(a); y0 = y0.min(b); y1 = y1.max(b);
            let mut ve = |q: usize| if !on[q] && y[q] > t { on[q] = true; pila.push(q); };
            if a > a0 { ve(p - 1); } if a < a1 { ve(p + 1); } if b > b0 { ve(p - w); } if b < b1 { ve(p + w); }
        }
        if ids.len() < 12 || (x0 == a0 && a0 > 0) || (y0 == b0 && b0 > 0) || (x1 == a1 && a1 < w - 1) || (y1 == b1 && b1 < h - 1) { continue; }      // se sale de la ventana
        ids.sort_unstable(); let borde: Vec<(f32, f32)> = ids.iter().filter(|&&p| { let (a, b) = (p % w, p / w); a == a0 || a == a1 || b == b0 || b == b1 || !on[p - 1] || !on[p + 1] || !on[p - w] || !on[p + w] }).map(|&p| ((p % w) as f32, (p / w) as f32)).collect();
        let Some((cx, cy, r)) = circulo(&borde) else { continue }; if !(r >= 2. && r <= 0.35 * largo) { continue; }
        let tol = (0.07 * r).max(1.); let mut arco = [false; 36]; let mut fuera = 0;
        for &(ex, ey) in &borde { let (dx, dy) = (ex - cx, ey - cy); let d = hip(dx, dy); if (d - r + 0.5).abs() <= tol { arco[((dy.atan2(dx) / (2. * PI) + 0.5) * 36.).floor() as usize % 36] = true; } if d > r + tol { fuera += 1; } }
        // una luna, en cualquier fase, tiene al menos medio borde redondo
        if arco.iter().filter(|v| **v).count() < 14 || (ids.len() as f32) < 0.05 * PI * r * r || fuera as f32 > 0.04 * borde.len() as f32 { continue; }
        let (ra, rb) = (1.25 * r + 1., 1.9 * r + 2.); let mut anillo = vec![];
        for b in (cy - rb).max(0.) as usize..=((cy + rb).max(0.) as usize + 1).min(h - 1) { for a in (cx - rb).max(0.) as usize..=((cx + rb).max(0.) as usize + 1).min(w - 1) { let d = hip(a as f32 - cx, b as f32 - cy); if d > ra && d < rb { anillo.push(b * w + a); } } }
        let dentro: Vec<usize> = ids.into_iter().filter(|&p| hip((p % w) as f32 - cx, (p / w) as f32 - cy) < (r - 1.).max(0.75 * r)).collect(); if dentro.len() < 5 || anillo.len() < 8 { continue; }
        let orden = |l: &[usize]| { let mut v: Vec<f32> = l.iter().map(|&p| y[p]).collect(); v.sort_by(f32::total_cmp); v }; let v = orden(&dentro); let ring = cuantil(&orden(&anillo), 0.8);
        let en = |q: f32| cuantil(&v, q).max(ring + 0.02); let p50 = en(0.5); if p50 - ring < 0.05 { continue; }
        return Some(Luna { x: (cx + 0.5) / w as f32, y: (cy + 0.5) / h as f32, r: r / largo, ring, p2: en(0.02), p10: en(0.1), p50, p90: en(0.9), col: f.tinte(&dentro, p50), cielo: f.media(&anillo), halo: 0., mapa: Default::default(), luz: [0., 0., 1.] });
    }
    None
}

/// El círculo del borde de fuera: los dos puntos más separados (los cuernos) y el más alejado de su línea; luego se afina.
fn circulo(v: &[(f32, f32)]) -> Option<(f32, f32, f32)> {
    let n = v.len(); if n < 6 { return None; }
    let lejos = |a: f32, b: f32| { let (mut k, mut m) = (0, -1f32); for (i, p) in v.iter().enumerate() { let d = (p.0 - a) * (p.0 - a) + (p.1 - b) * (p.1 - b); if d > m { m = d; k = i; } } k };
    let mut i = lejos(v.iter().map(|p| p.0).sum::<f32>() / n as f32, v.iter().map(|p| p.1).sum::<f32>() / n as f32); let mut j = i; for _ in 0..4 { j = i; i = lejos(v[i].0, v[i].1); }
    let ((ax, ay), (bx, by)) = (v[i], v[j]); let (mut k, mut m) = (0, -1f32); for (q, p) in v.iter().enumerate() { let d = ((bx - ax) * (p.1 - ay) - (by - ay) * (p.0 - ax)).abs(); if d > m { m = d; k = q; } }
    // (respecto al primer punto: con números grandes se perderían decimales)
    let (px, py, qx, qy) = (bx - ax, by - ay, v[k].0 - ax, v[k].1 - ay); let (p2, q2, e) = (px * px + py * py, qx * qx + qy * qy, 2. * (px * qy - py * qx)); if e.abs() < 1e-6 { return None; }
    let (ux, uy) = ((qy * p2 - py * q2) / e, (px * q2 - qx * p2) / e); let (mut u, mut w, mut r) = (ax + ux, ay + uy, hip(ux, uy));
    for _ in 0..4 {
        let c: Vec<(f32, f32)> = v.iter().map(|p| (p.0 - u, p.1 - w)).filter(|p| (hip(p.0, p.1) - r).abs() <= (0.07 * r).max(1.)).collect(); if c.len() < 6 { break; }
        let m = c.len() as f32; let (mx, my, mz) = (c.iter().map(|p| p.0).sum::<f32>() / m, c.iter().map(|p| p.1).sum::<f32>() / m, c.iter().map(|p| p.0 * p.0 + p.1 * p.1).sum::<f32>() / m);
        let (mut sxx, mut syy, mut sxy, mut sxz, mut syz) = (0f32, 0f32, 0f32, 0f32, 0f32); for p in &c { let (dx, dy, dz) = (p.0 - mx, p.1 - my, p.0 * p.0 + p.1 * p.1 - mz); sxx += dx * dx; syy += dy * dy; sxy += dx * dy; sxz += dx * dz; syz += dy * dz; }
        let d = sxx * syy - sxy * sxy; if d <= 1e-6 * sxx * syy { break; }
        let (a, b) = ((sxz * syy - syz * sxy) / (2. * d), (syz * sxx - sxz * sxy) / (2. * d)); r = (a * a + b * b + mz - 2. * (a * mx + b * my)).max(0.).sqrt(); u += a; w += b;
    }
    Some((u, w, r + 0.5))
}

// ---------- dejarla en su sitio ----------

/// Brillo que da la tabla del filtro (RGB de 8 bits), a su intensidad, a un color. Sin tabla, el suyo.
fn sale(tabla: Option<&[u8]>, mezcla: f32, c: [f32; 3]) -> f32 {
    let c = c.map(|v| v.clamp(0., 1.)); let suyo = luma(c); let Some(t) = tabla else { return suyo };
    let q = c.map(|v| v * 24.); let a = q.map(|v| (v as usize).min(23)); let f = [q[0] - a[0] as f32, q[1] - a[1] as f32, q[2] - a[2] as f32]; let mut o = 0.;
    for n in 0..8 { let d = [n & 1, (n >> 1) & 1, (n >> 2) & 1]; let mut p = 1.; for j in 0..3 { p *= if d[j] == 1 { f[j] } else { 1. - f[j] }; }
        if p > 0. { let i = (((a[2] + d[2]) * 25 + a[1] + d[1]) * 25 + a[0] + d[0]) * 3; o += p * luma([t[i] as f32 / 255., t[i + 1] as f32 / 255., t[i + 2] as f32 / 255.]); } }
    suyo + (o - suyo) * mezcla
}

/// De sRGB a luz lineal.
fn lin(v: f64) -> f64 { if v <= 0.04045 { v.max(0.) / 12.92 } else { ((v + 0.055) / 1.055).powf(2.4) } }
fn luma64(c: [f64; 3]) -> f64 { 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2] }
/// Resuelve un sistema de N ecuaciones con M columnas a la derecha (Gauss, con el pivote más grande).
fn resuelve<const N: usize, const M: usize>(mut a: [[f64; N]; N], mut b: [[f64; M]; N]) -> [[f64; M]; N] {
    for i in 0..N {
        let p = (i..N).max_by(|x, y| a[*x][i].abs().total_cmp(&a[*y][i].abs())).unwrap(); a.swap(i, p); b.swap(i, p); let q = if a[i][i].abs() < 1e-15 { 1e-15 } else { a[i][i] };
        for j in 0..N { if j != i { let f = a[j][i] / q; for k in i..N { a[j][k] -= f * a[i][k]; } for k in 0..M { b[j][k] -= f * b[i][k]; } } }
    }
    for i in 0..N { let q = if a[i][i].abs() < 1e-15 { 1e-15 } else { a[i][i] }; for k in 0..M { b[i][k] /= q; } } b
}
/// La casilla `g` a la distancia `d`: sitio en radios.
fn sitio(g: usize, d: f64) -> (f64, f64) { let a = ((g as f64 + 0.5) / NA as f64 - 0.5) * 2. * std::f64::consts::PI; (d * a.cos(), d * a.sin()) }
fn formas(x: f64, y: f64) -> [f64; 5] { [1., x, y, x * x - y * y, 2. * x * y] }

impl Luna {
    /// Hasta dónde se corrige, en radios. El control «Tamaño» va de -6 (solo la luna) a 6 (casi el doble); a 0, lo que mide la app. Con
    /// resplandor, por debajo de 0 lo que baja es cuánto se quita: si se acortara la zona saldría un cerco.
    pub fn zona(&self, tam: f32) -> f32 { let z = 1.35 + 1.6 * self.halo; let f = if tam > 0. { (1.8 * z).max(3.) } else if self.halo > 0. { z } else { 1.2 }; (z * (f / z).powf(tam.abs().min(6.) / 6.)).min(8.) }
    /// Lo que enseña el círculo al mover «Tamaño»: hasta dónde llega, en radios (a -6, el borde de la luna).
    pub fn aro(&self, tam: f32) -> f32 { if tam < 0. { 1.05 + (self.zona(0.) - 1.05) * (1. + tam.max(-6.) / 6.) } else { self.zona(tam) } }
    /// El cielo que habría sin la luna: los números que mejor siguen al que hay en el borde de la zona, sin contar lo oscuro que asome (ramas, tejados).
    fn fondo(&self, zona: f32) -> [[f64; 3]; 5] {
        let z = zona.max(1.2) as f64; let mut c = [[0f64; 3]; 5]; c[0] = self.cielo.map(|v| v as f64); if self.mapa.len() < NA * ND { return c; } let mut v = vec![];
        for j in 0..ND { let d = D0 as f64 + DP as f64 * (j as f64 + 0.5); if (d - z).abs() <= (0.13 * z).max(0.25) { for g in 0..NA { let q = self.mapa[j * NA + g]; if q[3] > 0. { let (x, y) = sitio(g, d / z); let q = q.map(|v| v as f64); v.push((formas(x, y), [q[0], q[1], q[2]], q[3])); } } } }
        if v.len() < 5 { return c; } let total: f64 = v.iter().map(|q| q.2).sum(); let mut o: Vec<f64> = v.iter().map(|q| luma64(q.1)).collect(); let y = o.clone(); o.sort_by(f64::total_cmp); let m = o[((0.6 * o.len() as f64) as usize).min(o.len() - 1)]; let mut e: Vec<f64> = y.iter().map(|q| q - m).collect();
        for _ in 0..6 {
            let (mut a, mut b, mut s) = ([[0f64; 5]; 5], [[0f64; 3]; 5], 0.);
            for (i, q) in v.iter().enumerate() { let t = e[i] / if e[i] < 0. { 0.04 } else { 0.12 }; let p = q.2 / total / (1. + t * t); s += p; for k in 0..5 { for n in 0..5 { a[k][n] += p * q.0[k] * q.0[n]; } for n in 0..3 { b[k][n] += p * q.0[k] * q.1[n]; } } }
            for (k, l) in [0., 0.01, 0.01, 0.04, 0.04].iter().enumerate() { a[k][k] += l * s; } c = resuelve(a, b); let l = c.map(luma64); for (i, q) in v.iter().enumerate() { e[i] = y[i] - (0..5).map(|k| q.0[k] * l[k]).sum::<f64>(); }
        }
        for (k, q) in [1., z, z, z * z, z * z].iter().enumerate() { c[k] = c[k].map(|v| v / q); } c
    }
    /// La luz que suelta la luna alrededor (lineal, lo que pasa del cielo de detrás): cuánta según se aleja, exp(g0 + g1·x + g2·x²) con x = d - 1,15, y de qué color.
    fn suelta(&self, zona: f32, c: &[[f64; 3]; 5]) -> [f32; 6] {
        if zona < 1.6 || self.mapa.len() < NA * ND { return [0.; 6]; } let (mut v, mut tono, mut todas) = (vec![], [0f64; 3], vec![]);
        for j in 0..ND {
            let d = D0 as f64 + DP as f64 * (j as f64 + 0.5); if d > zona as f64 { break; } let mut e = vec![];
            for g in 0..NA { let q = self.mapa[j * NA + g]; if q[3] <= 0. { continue; } let (x, y) = sitio(g, d); let b = formas(x, y); let mut k = [0f64; 3]; for n in 0..3 { k[n] = lin(q[n] as f64) - lin((0..5).map(|i| b[i] * c[i][n]).sum::<f64>().clamp(0., 1.)); } e.push((luma64(k), k)); }
            if e.len() < 5 { continue; } let cu = |mut l: Vec<f64>, q: f64| { l.sort_by(f64::total_cmp); let p = q * (l.len() - 1) as f64; let i = p as usize; l[i] + (l[(i + 1).min(l.len() - 1)] - l[i]) * (p - i as f64) };
            let q = cu(e.iter().map(|k| k.0).collect(), 0.45); let m = cu(e.iter().map(|k| (k.0 - q).abs()).collect(), 0.5) + 1e-6; let si: Vec<_> = e.iter().filter(|k| (k.0 - q).abs() <= m).collect();
            for n in 0..3 { tono[n] += (si.iter().map(|k| k.1[n]).sum::<f64>() / si.len() as f64).max(0.) * q.max(0.); } todas.push(q); if q > 2e-4 { v.push((d - D0 as f64, q.ln(), q)); }
        }
        if self.halo <= 0. && todas.len() > 1 && todas[0] > 2e-4 && todas[1] < 0.45 * todas[0] { v.remove(0); }          // (si no tenía resplandor y cae de golpe, es el filo de una luna pequeña)
        let l = luma64(tono); if v.len() < if self.halo > 0. { 2 } else { 3 } || l < 1e-9 { return [0.; 6]; } let n: f64 = v.iter().map(|q| q.2).sum(); let (mx, my) = (v.iter().map(|q| q.2 * q.0).sum::<f64>() / n, v.iter().map(|q| q.2 * q.1).sum::<f64>() / n);
        let sxx: f64 = v.iter().map(|q| q.2 * (q.0 - mx) * (q.0 - mx)).sum(); let g1 = (v.iter().map(|q| q.2 * (q.0 - mx) * (q.1 - my)).sum::<f64>() / sxx.max(1e-9)).min(0.); let mut g = [my - g1 * mx, g1, 0.];
        if v.len() > 3 {
            let (mut a, mut b) = ([[0f64; 3]; 3], [[0f64; 1]; 3]); for q in &v { let f = [1., q.0, q.0 * q.0]; for i in 0..3 { for k in 0..3 { a[i][k] += q.2 * f[i] * f[k]; } b[i][0] += q.2 * f[i] * q.1; } } a[2][2] += 1e-3 * n;
            let r = resuelve(a, b); if r[1][0] <= 0. && r[1][0] + 2. * r[2][0] * (zona - D0) as f64 <= 0. { g = [r[0][0], r[1][0], r[2][0]]; }          // (siempre menos luz cuanto más lejos)
        }
        let (suyo, ls) = self.tono(); let t = |n: usize| (((tono[n] / l).clamp(0.6, 1.5) + (suyo[n] / ls).clamp(0.6, 1.5)) / 2.) as f32; [g[0] as f32, g[1] as f32, g[2] as f32, t(0), t(1), t(2)]
    }
    /// Qué necesita la luna para que con este filtro, a esta intensidad, quede como dice el control a 12.
    pub fn ajusta(&self, tabla: Option<&[u8]>, mezcla: f32) -> Ajuste {
        debug_assert!(tabla.is_none_or(|t| t.len() == N)); let (y5, ring) = (self.p50, self.ring); let por = |v: f32| sale(tabla, mezcla, self.col.map(|c| c * v.min(1.)));
        let (n5, cielo) = (sale(tabla, mezcla, self.col.map(|c| c * y5)), sale(tabla, mezcla, self.cielo));
        // nunca tan apagada que se confunda con el cielo; las manchas, hasta el doble de marcadas mientras quepan entre el cielo y la luna
        let meta = n5.min((cielo + 0.38 * (n5 - cielo).max(0.)).max(0.38)); let rel = (2.2 * (self.p90 - self.p10)).min(2.2 * (meta - cielo).max(0.)).min(0.75 * meta); let fondo = ring + SUELO * (self.p2 - ring);
        let mut mejor = (f32::MAX, Ajuste { t: y5, k: 1., de: n5, a: n5 });
        for j in 0..36 {
            let k = 0.7 + 0.1 * j as f32; let (q2, q1, q9) = ((self.p2 / y5).powf(k), (self.p10 / y5).powf(k), (self.p90 / y5).powf(k));
            for i in 0..76 {
                let t = y5 - 0.01 * i as f32; if t <= ring + 0.1 * (y5 - ring) { break; } let l0 = t * q2; let low = l0.max(fondo);
                let (a, b) = (por((t * q1).max(low)), por(t.max(low))); let d = por((t * q9).max(low)) - a;
                let e = 3. * (b - meta).abs() + 2. * (d - rel).abs() + 2. * (fondo - l0).max(0.) + 0.004 * (k - 1.).abs(); if e < mejor.0 { mejor = (e, Ajuste { t, k, de: n5, a: b }); }
            }
        }
        mejor.1
    }
    /// Los números que recibe el sombreador con el control en `valor` (0 a 12) su «Tamaño» en `tam` (-6 a 6) y su «Resplandor» en `brilla` (0 a 12).
    pub fn numeros(&self, f: Ajuste, valor: f32, tabla: Option<&[u8]>, mezcla: f32, tam: f32, brilla: f32) -> [f32; NUMEROS] {
        if valor <= 0. && brilla <= 0. { return [0.; NUMEROS]; } let s = (valor.max(0.) / 12.).min(1.); let meta = f.de + (f.a - f.de) * s; let (mut u0, mut u1) = (0f32, 1f32);
        // el brillo de la luna baja a paso constante con el control, dé lo que dé la tabla
        for _ in 0..16 { let u = (u0 + u1) / 2.; let v = self.p50 + (f.t - self.p50) * u; if sale(tabla, mezcla, self.col.map(|c| c * v)) > meta { u0 = u } else { u1 = u } }
        let u = (u0 + u1) / 2.; let z = self.zona(tam); let c = self.fondo(z); let mut o = [0f32; NUMEROS];
        let t = self.p50 + (f.t - self.p50) * u; o[..10].copy_from_slice(&[self.x, self.y, self.r, t, 1. + (f.k - 1.) * s, self.p50, self.p2, self.halo, (1.5 * s).min(1.), z]);
        let g = self.suelta(z, &c); for i in 0..15 { o[10 + i] = c[i / 3][i % 3] as f32; } o[25..31].copy_from_slice(&g); let (quita, mas, ancho) = self.resplandece(t, c[0], &g, brilla); let (h, lh) = self.tono();
        o[31] = quita * (1. + tam.clamp(-6., 0.) / 6.); o[32] = mas; o[33] = ancho * 1.8f32.powf(tam.clamp(-6., 6.) / 6.) * (0.4 + 0.6 * self.luz[2]); for i in 0..3 { o[34 + i] = (h[i] / lh).clamp(0.6, 1.5) as f32; } o[37..40].copy_from_slice(&self.luz); o
    }
    fn tono(&self) -> ([f64; 3], f64) { let c = self.col.map(|v| lin(v.min(1.) as f64)); (c, luma64(c).max(1e-9)) }
    /// El control «Resplandor» (0 a 12): cuánta de su luz se quita, cuánta se añade y cómo de ancha. A 0 baja con la luna; hasta 6 vuelve la que
    /// tenía en la foto; de ahí a 12, más. Si no tenía, se añade desde el principio.
    fn resplandece(&self, t: f32, cielo: [f64; 3], g: &[f32; 6], brilla: f32) -> (f32, f32, f32) {
        let v = brilla.clamp(0., 12.) as f64; let g1 = if g[4] > 0. { (g[0] as f64 - 0.15 * (g[1] as f64).max(-1.2)).exp() } else { 0. };
        let (l, c) = (lin(t.min(1.) as f64), luma64(cielo.map(|v| lin(v.clamp(0., 1.))))); let hueco = (0.75 * l - c).max(0.);          // (junto al borde, nunca más clara que la luna)
        let tenia = (g1 / 0.15).min(1.); let k = (v / 6.).min(1.).min(if g1 > 0. { hueco / g1 } else { 1. }); let s = v / 12. * (1. - tenia) + (v - 6.).max(0.) / 6. * tenia;
        // si no tenía, la que se añade cuenta también con lo clara que era antes de bajarla: si no, apenas se vería
        let nueva = (0.75 * (l + 0.25 * (lin(self.p50.min(1.) as f64) - l).max(0.)) - c).max(0.); let hueco = hueco + (nueva - hueco) * (1. - tenia);
        ((1. - k) as f32, (s.powf(1.3) * (hueco - k.max(0.12) * g1).max(0.5 * hueco)) as f32, (1. + s) as f32)
    }
}
