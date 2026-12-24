//! La luna de la foto: encontrarla sola (un disco claro con relieve sobre cielo liso) o medirla donde se toca (también pequeña, creciente,
//! quemada o de día), y calcular dónde hay que dejarla ANTES del filtro para que salga como dice el control «Luna»: a 0, sin tocar; a 12,
//! apagada y con las manchas marcadas. Lo aplica el sombreador `develop`.
//! Es la misma cuenta que Luna.swift y tools/procesador/luna.py: si cambia una, cambiar las tres.
use crate::datos::N;
use std::f32::consts::{FRAC_PI_4, PI};

#[derive(Clone, Copy, Debug)]
pub struct Luna {
    /// Centro (fracción de la foto) y radio (fracción del lado largo).
    pub x: f32, pub y: f32, pub r: f32,
    /// Brillo del cielo que la rodea, y de la luna: de lo más oscuro a lo más claro.
    pub ring: f32, pub p2: f32, pub p10: f32, pub p50: f32, pub p90: f32,
    /// Su color, con brillo 1, y el del cielo.
    pub col: [f32; 3], pub cielo: [f32; 3],
    /// Hasta dónde llega su resplandor (en radios, de más).
    pub halo: f32,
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
    Some(Luna { x: (cx + 0.5) / w as f32, y: (cy + 0.5) / h as f32, r: r / f.largo(), ring, p2, p10, p50, p90, col: f.tinte(&ids, p50), cielo: f.media(&fuera), halo: 0. })
}

/// Una luna quemada lleva luz alrededor: hasta dónde llega y cómo es el cielo de detrás.
fn resplandor(f: &Foto, l: Luna) -> Luna {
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
    for s in [0.07, 0.18, 0.45] { if let Some(l) = ventana(&f, tx * w as f32, ty * h as f32, s * f.largo()) { if l.r > 1.02 * mejor.map_or(0., |m| m.r) { mejor = Some(l); } } }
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
        return Some(Luna { x: (cx + 0.5) / w as f32, y: (cy + 0.5) / h as f32, r: r / largo, ring, p2: en(0.02), p10: en(0.1), p50, p90: en(0.9), col: f.tinte(&dentro, p50), cielo: f.media(&anillo), halo: 0. });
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

impl Luna {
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
    /// Los doce números que recibe el sombreador con el control en `valor` (0 a 12).
    pub fn numeros(&self, f: Ajuste, valor: f32, tabla: Option<&[u8]>, mezcla: f32) -> [f32; 12] {
        let s = (valor.max(0.) / 12.).min(1.); let meta = f.de + (f.a - f.de) * s; let (mut u0, mut u1) = (0f32, 1f32);
        // el brillo de la luna baja a paso constante con el control, dé lo que dé la tabla
        for _ in 0..16 { let u = (u0 + u1) / 2.; let v = self.p50 + (f.t - self.p50) * u; if sale(tabla, mezcla, self.col.map(|c| c * v)) > meta { u0 = u } else { u1 = u } }
        let u = (u0 + u1) / 2.; let l = luma(self.cielo).max(1e-3);
        [self.x, self.y, self.r, self.p50 + (f.t - self.p50) * u, 1. + (f.k - 1.) * s, self.p50, self.p2, self.ring, self.halo, (1.5 * s).min(1.), (self.cielo[0] / l).min(3.), (self.cielo[2] / l).min(3.)]
    }
}
