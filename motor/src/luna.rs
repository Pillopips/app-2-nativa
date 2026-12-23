//! La luna de la foto: encontrarla y calcular dónde hay que dejarla antes del filtro para que ese filtro no la queme.
//! Es la misma cuenta que Luna.swift y tools/procesador/luna.py (si cambia una, cambiar las tres). La aplica el sombreador `develop`.
use crate::datos::N;

#[derive(Clone, Copy, Debug)]
pub struct Luna { pub x: f32, pub y: f32, pub r: f32, pub ring: f32, pub p2: f32, pub p10: f32, pub p50: f32, pub p90: f32, pub col: [f32; 3], pub cielo: [f32; 3] }

fn luma(c: [f32; 3]) -> f32 { 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2] }
fn cuantil(v: &[f32], q: f32) -> f32 { let p = q * (v.len() - 1) as f32; let i = p as usize; v[i] + (v[(i + 1).min(v.len() - 1)] - v[i]) * (p - i as f32) }

/// Busca la luna (un disco claro con relieve sobre cielo liso) en la foto reducida a 768 px como mucho, en RGBA de 8 bits.
pub fn busca(px: &[u8], w: usize, h: usize) -> Option<Luna> {
    let rgb = |i: usize| [px[i * 4] as f32 / 255., px[i * 4 + 1] as f32 / 255., px[i * 4 + 2] as f32 / 255.]; let y: Vec<f32> = (0..w * h).map(|i| luma(rgb(i))).collect();
    let (m, lado) = (w.max(h) as f32, w.min(h) as f32); let mut vistas: Vec<Luna> = vec![]; let mut et = vec![0u32; w * h]; let mut n = 0u32; let mut pila: Vec<usize> = vec![];
    for i in 0..20 {
        let t = 0.92 - 0.04 * i as f32; let base = n;
        for s in 0..w * h {
            if y[s] <= t || et[s] > base { continue; }
            n += 1; et[s] = n; pila.push(s); let (mut x0, mut x1, mut y0, mut y1, mut area) = (w, 0, h, 0, 0usize);
            while let Some(p) = pila.pop() {
                let (a, b) = (p % w, p / w); area += 1; x0 = x0.min(a); x1 = x1.max(a); y0 = y0.min(b); y1 = y1.max(b);
                let mut ve = |q: usize| if y[q] > t && et[q] <= base { et[q] = n; pila.push(q); };
                if a > 0 { ve(p - 1); } if a + 1 < w { ve(p + 1); } if b > 0 { ve(p - w); } if b + 1 < h { ve(p + w); }
            }
            let (bw, bh) = ((x1 - x0 + 1) as f32, (y1 - y0 + 1) as f32); let r = bw.max(bh) / 2.; let lleno = area as f32 / (std::f32::consts::FRAC_PI_4 * bw * bh);
            if area < 50 || area as f32 > 0.30 * (w * h) as f32 || 2. * r > 0.70 * lado || r < 0.0075 * m || bw.min(bh) < 0.78 * 2. * r || !(lleno > 0.86 && lleno < 1.12) { continue; }
            let (cx, cy) = (x0 as f32 + bw / 2. - 0.5, y0 as f32 + bh / 2. - 0.5); let (ra, rb) = (1.25 * r + 1., 1.9 * r + 2.);
            let (mut cielo, mut dentro, mut sc, mut ids) = (vec![], vec![], [0f32; 3], vec![]);
            for b in (cy - rb).floor().max(0.) as usize..=((cy + rb).ceil() as usize).min(h - 1) { for a in (cx - rb).floor().max(0.) as usize..=((cx + rb).ceil() as usize).min(w - 1) {
                let d = (a as f32 - cx).hypot(b as f32 - cy); let p = b * w + a;
                if d > ra && d < rb { cielo.push(y[p]); let c = rgb(p); for k in 0..3 { sc[k] += c[k]; } } else if d < r - 1. && et[p] == n { dentro.push(y[p]); ids.push(p); }
            } }
            if dentro.len() < 9 || (cielo.len() as f32) < 0.62 * std::f32::consts::PI * (rb * rb - ra * ra) { continue; }
            cielo.sort_by(f32::total_cmp); dentro.sort_by(f32::total_cmp);
            let ring = cuantil(&cielo, 0.8); let (p2, p10, p50, p90) = (cuantil(&dentro, 0.02), cuantil(&dentro, 0.1), cuantil(&dentro, 0.5), cuantil(&dentro, 0.9));
            let quemado = dentro.iter().filter(|v| **v > 0.97).count() as f32 / dentro.len() as f32;
            if !(p50 >= 0.55 && p90 >= 0.72 && cuantil(&cielo, 0.9) - cuantil(&cielo, 0.1) <= 0.11 && p10 - ring >= 0.10 && p50 - ring >= 0.22 && quemado <= 0.55 && p90 - p10 >= 0.012 && p90 - p10 <= 0.45) { continue; }
            let mut c = [0f32; 3]; for p in ids { if (y[p] - p50).abs() <= 0.02 { let q = rgb(p); for k in 0..3 { c[k] += q[k]; } } } let l = luma(c).max(1e-4);
            let q = Luna { x: (cx + 0.5) / w as f32, y: (cy + 0.5) / h as f32, r: r / m, ring, p2, p10, p50, p90, col: c.map(|v| v / l), cielo: sc.map(|v| v / cielo.len() as f32) };
            match vistas.iter_mut().find(|o| ((o.x - q.x) * w as f32).hypot((o.y - q.y) * h as f32) < o.r.max(q.r) * m) {
                None => vistas.push(q), Some(o) => if q.r < 1.6 * o.r { *o = q }          // se queda con el disco entero: el umbral más bajo con el que sigue siendo redondo
            }
        }
    }
    vistas.into_iter().reduce(|a, b| if b.r > a.r { b } else { a })             // luna solo hay una
}

/// Brillo que da la tabla del filtro a un color.
fn sale(t: &[u8], c: [f32; 3]) -> f32 {
    let q = c.map(|v| v.clamp(0., 1.) * 24.); let a = q.map(|v| (v as usize).min(23)); let f = [q[0] - a[0] as f32, q[1] - a[1] as f32, q[2] - a[2] as f32]; let mut o = 0.;
    for n in 0..8 { let d = [n & 1, (n >> 1) & 1, (n >> 2) & 1]; let mut p = 1.; for j in 0..3 { p *= if d[j] == 1 { f[j] } else { 1. - f[j] }; }
        if p > 0. { let i = (((a[2] + d[2]) * 25 + a[1] + d[1]) * 25 + a[0] + d[0]) * 3; o += p * luma([t[i] as f32 / 255., t[i + 1] as f32 / 255., t[i + 2] as f32 / 255.]); } }
    o
}

impl Luna {
    /// Los ocho números que recibe el sombreador: dónde está, cómo dejarla con esta tabla (brillo medio y contraste) y cómo es.
    pub fn ajusta(&self, tabla: &[u8]) -> [f32; 8] {
        debug_assert_eq!(tabla.len(), N); let (y5, ring) = (self.p50, self.ring); let por = |v: f32| sale(tabla, self.col.map(|c| c * v));
        let (n5, cielo) = (por(y5), sale(tabla, self.cielo)); let piso = (y5.min(n5) - 0.08).max(cielo + 0.72 * (n5 - cielo).min(y5 - ring)); let techo = (y5 + 0.02).max(piso);
        let (fondo, rel) = (ring + 0.25 * (self.p2 - ring), self.p90 - self.p10); let mut mejor = (f32::MAX, y5, 1.);
        for i in 0..73 { for j in 0..23 {
            let (t, k) = (y5 - 0.005 * i as f32, 0.7 + 0.05 * j as f32); let en = |q: f32| t * (q / y5).powf(k); let l0 = en(self.p2); let low = l0.max(fondo);
            let (a, b, c) = (por(en(self.p10).max(low)), por(t.max(low)), por(en(self.p90).max(low))); let d = c - a;
            let e = 3. * (b - techo).max(0.) + 4. * (piso - b).max(0.) + 4. * (0.95 * rel - d).max(0.) + 2. * (d - 1.15 * rel).max(0.) + 10. * (fondo - l0).max(0.) + 0.10 * (y5 - t) + 0.02 * (k - 1.).abs();
            if e < mejor.0 { mejor = (e, t, k); }
        } }
        [self.x, self.y, self.r, mejor.1, mejor.2, y5, self.p2, ring]
    }
}
