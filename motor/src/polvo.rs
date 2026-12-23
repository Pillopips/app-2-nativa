//! Polvo, pelos y arañazos: el mismo mapa que la web y el iPhone (DustMap.swift), con el mismo generador para la misma semilla.
pub const LADO: usize = 3072;
struct G { s: usize, d: Vec<u8>, seed: u32, con: bool }

pub fn mapa(semilla: i64) -> Vec<u8> {
    let mut seed = 90210u32;
    if semilla != 0 { seed = ((semilla + 17) as u32).wrapping_mul(2654435761) ^ 0x5bd1e995; for _ in 0..4 { seed = seed.wrapping_mul(1664525).wrapping_add(1013904223); } }
    let mut g = G { s: LADO, d: vec![0; LADO * LADO * 4], seed, con: semilla != 0 }; g.todo(); g.d
}
fn tramo(r: f64) -> usize { if r < 0.4 { 0 } else { 1 } }
fn tp(t: f64) -> f64 { (t.min(1. - t) * 6. + 0.25).min(1.) }

impl G {
    fn r(&mut self) -> f64 { self.seed = self.seed.wrapping_mul(1664525).wrapping_add(1013904223); self.seed as f64 / 4294967296. }
    fn gauss(&mut self) -> f64 { let mut u = self.r(); if u == 0. { u = 1e-9; } let v = self.r(); (-2. * u.ln()).sqrt() * (6.2831853 * v).cos() }
    fn jit(&mut self, n: usize) -> usize { if !self.con { return n; } let f = 0.65 + 0.7 * self.r(); ((n as f64 * f + 0.5).floor() as usize).max(1) }
    fn put(&mut self, x: i64, y: i64, ch: usize, v: f64) { let i = (y as usize * self.s + x as usize) * 4 + ch; let b = (v * 255. + 0.5) as i64; if b > self.d[i] as i64 { self.d[i] = b as u8; } }
    #[allow(clippy::too_many_arguments)]
    fn blob(&mut self, cx: f64, cy: f64, rx: f64, ry: f64, rot: f64, ch: usize, i: f64, soft: f64) {
        let rr = rx.max(ry) * 1.5 + 2.; let (sr, cr) = rot.sin_cos(); let m = self.s as i64 - 1;
        let (a1, a2, a3) = (0.10 + 0.22 * self.r(), 0.08 + 0.18 * self.r(), 0.05 + 0.12 * self.r()); let (p1, p2, p3) = (self.r() * 6.28, self.r() * 6.28, self.r() * 6.28);
        for y in ((cy - rr).floor() as i64).max(0)..=((cy + rr).ceil() as i64).min(m) { for x in ((cx - rr).floor() as i64).max(0)..=((cx + rr).ceil() as i64).min(m) {
            let (dx, dy) = (x as f64 + 0.5 - cx, y as f64 + 0.5 - cy); let (lx, ly) = ((dx * cr + dy * sr) / rx, (-dx * sr + dy * cr) / ry); let r = (lx * lx + ly * ly).sqrt();
            if r > 2. { continue; }
            let th = ly.atan2(lx); let edge = 1. + a1 * (2. * th + p1).cos() + a2 * (3. * th + p2).cos() + a3 * (5. * th + p3).cos();
            let c = ((edge - r) * rx.min(ry) / soft + 0.5).clamp(0., 1.); if c > 0. { self.put(x, y, ch, i * c); }
        } }
    }
    #[allow(clippy::too_many_arguments)]
    fn capsula(&mut self, ax: f64, ay: f64, bx: f64, by: f64, w0: f64, w1: f64, ch: usize, i0: f64, i1: f64) {
        let pad = w0.max(w1) / 2. + 2.; let m = self.s as i64 - 1; let (vx, vy) = (bx - ax, by - ay); let l2 = vx * vx + vy * vy; let l2 = if l2 == 0. || l2.is_nan() { 1. } else { l2 };
        for y in ((ay.min(by) - pad).floor() as i64).max(0)..=((ay.max(by) + pad).ceil() as i64).min(m) { for x in ((ax.min(bx) - pad).floor() as i64).max(0)..=((ax.max(bx) + pad).ceil() as i64).min(m) {
            let (px, py) = (x as f64 + 0.5 - ax, y as f64 + 0.5 - ay); let t = ((px * vx + py * vy) / l2).clamp(0., 1.); let (ex, ey) = (px - t * vx, py - t * vy);
            let c = ((w0 + (w1 - w0) * t) / 2. - (ex * ex + ey * ey).sqrt() + 0.5).clamp(0., 1.); if c > 0. { self.put(x, y, ch, (i0 + (i1 - i0) * t) * c); }
        } }
    }
    fn motas(&mut self, n: usize, base: usize, med: f64, imin: f64) {
        for k in 0..n {
            let ch = base + tramo(k as f64 / n as f64); let rr = (0.5 + (med.ln() + 0.65 * self.gauss()).exp()).min(11.); let el = 1. + self.r() * 1.4;
            let (cx, cy) = (self.r() * self.s as f64, self.r() * self.s as f64); let rot = self.r() * 3.14; let i = imin + (1. - imin) * self.r().powf(1.4);
            self.blob(cx, cy, rr * el, rr / el.sqrt(), rot, ch, i, 1. + rr * 0.12);
        }
    }
    fn pelo(&mut self, ch: usize, len: f64, wid: f64, i: f64) {
        let s = self.s as f64; let (mut x, mut y, mut th) = (self.r() * s, self.r() * s, self.r() * 6.2832); let mut ka = (self.r() - 0.5) * 0.02; let n = ((len / 5.) as usize).max(4);
        let (mut px, mut py) = (x, y);
        for k in 0..n {
            th += ka * 5. + self.gauss() * 0.035; if self.r() < 0.015 { ka = (self.r() - 0.5) * 0.04; }
            x += th.cos() * 5.; y += th.sin() * 5.; let (a, b) = (tp(k as f64 / n as f64), tp((k + 1) as f64 / n as f64));
            self.capsula(px, py, x, y, wid * a, wid * b, ch, i * a, i * b); px = x; py = y;
        }
        if self.r() < 0.7 { let (rx, ry, rot) = (wid * (1.1 + self.r()), wid * (1.1 + self.r()), self.r() * 3.); self.blob(px, py, rx, ry, rot, ch, (i * 1.1).min(1.), 1.); }
    }
    fn raya(&mut self, ch: usize, len: f64, wid: f64, i: f64) {
        let s = self.s as f64; let x0 = (0.03 + 0.94 * self.r()) * s; let y0 = self.r() * (s - len); let ph = self.r() * 6.28; let f1 = 0.004 + 0.006 * self.r(); let f2 = 0.02 + 0.03 * self.r();
        let amp = 2. + 5. * self.r(); let lean = (self.r() - 0.5) * 0.012; let gp = self.r() * 6.28; let gf = 0.006 + 0.012 * self.r(); let g2 = self.r() * 6.28;
        let (mut px, mut py, mut y) = (x0, y0, y0 + 4.);
        while y <= y0 + len {
            let x = x0 + lean * (y - y0) + amp * (y * f1 + ph).sin() + 0.8 * (y * f2).sin(); let g = 0.5 + 0.35 * (y * gf + gp).sin() + 0.25 * (y * gf * 3.1 + g2).sin();
            let i1 = i * ((g - 0.18) * 2.2).clamp(0., 1.); let ed = ((y - y0).min(y0 + len - y) / 30.).min(1.);
            if i1 > 0.02 { self.capsula(px, py, x, y, wid, wid, ch, i1 * ed, i1 * ed); }
            px = x; py = y; y += 4.;
        }
    }
    fn todo(&mut self) {
        let s = self.s as f64;
        let n = self.jit(1100); self.motas(n, 0, 0.95, 0.30); let n = self.jit(380); self.motas(n, 2, 1.25, 0.28);
        let nc = self.jit(9);
        for c in 0..nc {
            let (cx, cy) = (self.r() * s, self.r() * s); let n = 14 + (self.r() * 40.) as usize; let sp = 14. + self.r() * 50.; let ch = tramo(c as f64 / nc as f64);
            for _ in 0..n { let bx = cx + self.gauss() * sp; let by = cy + self.gauss() * sp; let (rx, ry, rot) = (0.55 + self.r() * 0.7, 0.55 + self.r() * 0.7, self.r() * 3.); let i = 0.3 + 0.6 * self.r(); self.blob(bx, by, rx, ry, rot, ch, i, 1.); }
        }
        let (h1, h2) = (self.jit(13), self.jit(5));
        for h in 0..h1 { let (l, w, i) = (70. + self.r() * 330., 1.5 + self.r() * 1.4, 0.55 + 0.45 * self.r()); self.pelo(tramo(h as f64 / h1 as f64), l, w, i); }
        for h in 0..h2 { let (l, w, i) = (60. + self.r() * 220., 1.7 + self.r() * 1.4, 0.45 + 0.4 * self.r()); self.pelo(2 + tramo(h as f64 / h2 as f64), l, w, i); }
        let ns = self.jit(9);
        for k in 0..ns {
            let l = s * (0.22 + 0.78 * self.r()); let ch = tramo(k as f64 / ns as f64); let (w, i) = (1. + 0.8 * self.r(), 0.28 + 0.5 * self.r()); self.raya(ch, l, w, i);
            if self.r() < 0.35 { let (l, w, i) = (l * (0.4 + 0.5 * self.r()), 0.9 + 0.5 * self.r(), 0.2 + 0.35 * self.r()); self.raya(ch, l, w, i); }
        }
        for j in 0..2 { let (l, i) = (s * (0.2 + 0.5 * self.r()), 0.35 + 0.3 * self.r()); self.raya(2 + j, l, 1.1, i); }
    }
}
