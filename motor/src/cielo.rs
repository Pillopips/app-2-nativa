//! Busca el cielo (o el fondo liso) de una foto pequeña para el Impreso rosa y arcoíris, y aparta la luna, el sol y las estrellas.
//! Es SkyFinder.swift paso a paso (allí están las explicaciones largas): si cambia uno, cambiar el otro. Se comparan con motor/pruebas/cielo.py.
use std::f32::consts::PI;

pub struct Cielo { pub loc: Vec<f32>, pub reach: Vec<f32>, pub horizonte: f32, pub luna: Vec<f32> }

fn paso(a: f32, b: f32, x: f32) -> f32 { let t = ((x - a) / (b - a)).clamp(0., 1.); t * t * (3. - 2. * t) }
fn s2l(c: f32) -> f32 { if c <= 0.04045 { c / 12.92 } else { ((c.max(0.) + 0.055) / 1.055).powf(2.4) } }
fn lab(p: &[f32]) -> [f32; 3] {
    let c = [0, 1, 2].map(|i| s2l(p[i].clamp(0., 1.)));
    let x = (0.412453 * c[0] + 0.357580 * c[1] + 0.180423 * c[2]) / 0.950456; let y = 0.212671 * c[0] + 0.715160 * c[1] + 0.072169 * c[2]; let z = (0.019334 * c[0] + 0.119193 * c[1] + 0.950227 * c[2]) / 1.088754;
    let f = |t: f32| if t > 0.008856 { t.powf(1. / 3.) } else { 7.787 * t + 16. / 116. };
    [if y > 0.008856 { 116. * f(y) - 16. } else { 903.3 * y }, 500. * (f(x) - f(y)), 200. * (f(y) - f(z))]
}
fn ordena(mut v: Vec<f32>) -> Vec<f32> { v.sort_by(f32::total_cmp); v }
fn pct(v: Vec<f32>, q: f32) -> f32 { let s = ordena(v); if s.is_empty() { 0. } else { s[(q * (s.len() - 1) as f32) as usize] } }

/// Media móvil de radio r por filas o columnas (borde repetido).
fn caja(a: &[f32], w: usize, h: usize, r: i32, filas: bool) -> Vec<f32> {
    let mut o = a.to_vec(); let (n, m, st, ln) = if filas { (w as i32, h, 1, w) } else { (h as i32, w, w, 1) }; let inv = 1. / (2 * r + 1) as f32;
    for j in 0..m { let b = j * ln; let s = |i: i32| a[b + i.clamp(0, n - 1) as usize * st]; let mut acc = 0f32; for i in -r..=r { acc += s(i); }
        for i in 0..n { o[b + i as usize * st] = acc * inv; acc += s(i + r + 1) - s(i - r); } }
    o
}
/// Gaussiano: exacto si es pequeño; si es grande, tres medias móviles seguidas.
fn suave(a: &[f32], w: usize, h: usize, sigma: f32) -> Vec<f32> {
    if sigma <= 0.3 { return a.to_vec(); }
    if sigma > 2.5 { let r = (((4. * sigma * sigma + 1.).sqrt() / 2. - 0.5).round() as i32).max(1); let mut o = a.to_vec(); for _ in 0..3 { o = caja(&o, w, h, r, true); o = caja(&o, w, h, r, false); } return o; }
    let r = ((sigma * 3.).ceil() as i32).max(1); let k: Vec<f32> = (-r..=r).map(|j| (-(j * j) as f32 / (2. * sigma * sigma)).exp()).collect(); let t: f32 = k.iter().sum(); let k: Vec<f32> = k.iter().map(|v| v / t).collect();
    let (wi, hi) = (w as i32, h as i32); let mut t = vec![0f32; w * h]; let mut o = t.clone();
    for y in 0..h { for x in 0..wi { t[y * w + x as usize] = (-r..=r).map(|j| k[(j + r) as usize] * a[y * w + (x + j).clamp(0, wi - 1) as usize]).sum(); } }
    for y in 0..hi { for x in 0..w { o[y as usize * w + x] = (-r..=r).map(|j| k[(j + r) as usize] * t[(y + j).clamp(0, hi - 1) as usize * w + x]).sum(); } }
    o
}
fn ensancha(a: &[f32], w: usize, h: usize, r: i32) -> Vec<f32> {
    let b = |v: Vec<f32>, l: f32| -> Vec<f32> { v.into_iter().map(|x| (x > l) as i32 as f32).collect() };
    b(caja(&b(caja(&b(a.to_vec(), 0.5), w, h, r, true), 1e-4), w, h, r, false), 1e-4)
}
/// Zonas conectadas (4 vecinos).
fn zonas(on: &[bool], w: usize, h: usize) -> Vec<Vec<usize>> {
    let mut visto: Vec<bool> = on.iter().map(|v| !v).collect(); let mut out = vec![];
    for i in 0..on.len() { if visto[i] { continue; } let mut q = vec![i]; let mut k = 0; visto[i] = true;
        while k < q.len() { let p = q[k]; k += 1; let (x, y) = (p % w, p / w); let mut ve = |j: usize| if !visto[j] { visto[j] = true; q.push(j); };
            if x > 0 { ve(p - 1); } if x < w - 1 { ve(p + 1); } if y > 0 { ve(p - w); } if y < h - 1 { ve(p + w); } }
        out.push(q); }
    out
}
/// El primero de los máximos, como `max(by:)` de Swift con los iguales.
fn mayor<T>(v: Vec<Vec<T>>) -> Option<Vec<T>> { v.into_iter().reduce(|a, b| if b.len() > a.len() { b } else { a }) }

struct Disco { x: f32, y: f32, r: f32, out: f32 }
struct Punto { x: usize, y: usize, r: f32, out: f32, up: f32 }

/// Lunas (o soles) grandes: círculos con casi todo el borde bajando de claro a oscuro hacia fuera.
fn discos(l0: &[f32], sky: &[f32], pm: &[f32], w: usize, h: usize, yh: usize) -> Vec<Disco> {
    let s = suave(l0, w, h, 0.8); let (r0, r1) = (((0.028 * w as f32) as i32).max(5), (0.24 * w as f32) as i32); if r1 <= r0 || h <= 4 || w <= 4 { return vec![]; }
    let mut voto = vec![0f32; w * h]; let (wi, hi) = (w as i32, h as i32);
    for y in 1..(h - 1).min(yh + 1).max(2) { for x in 1..w - 1 {
        let i = y * w + x; if sky[i] <= 0.5 || pm[i] >= 0.5 { continue; } let (gx, gy) = ((s[i + 1] - s[i - 1]) / 2., (s[i + w] - s[i - w]) / 2.); let g = (gx * gx + gy * gy).sqrt(); if g <= 1.2 { continue; }
        for r in r0..=r1 { let (cx, cy) = ((x as f32 + gx / g * r as f32).round() as i32, (y as f32 + gy / g * r as f32).round() as i32); if cx >= 0 && cx < wi && cy >= 0 && cy < hi { voto[(cy * wi + cx) as usize] += 1. / r as f32; } }
    } }
    voto = suave(&voto, w, h, 1.5); let en = |x: f32, y: f32| { let (a, b) = (x.round() as i32, y.round() as i32); (a >= 0 && a < wi && b >= 0 && b < hi).then(|| (b * wi + a) as usize) };
    let vuelta: Vec<(f32, f32)> = (0..48).map(|i| { let a = i as f32 * PI / 24.; (a.cos(), a.sin()) }).collect(); let mut hay: Vec<Disco> = vec![];
    for _ in 0..6 {
        let top = (0..w * h).reduce(|a, b| if voto[b] > voto[a] { b } else { a }).unwrap(); if voto[top] <= 0. { break; } let (px, py) = ((top % w) as i32, (top / w) as i32); let mut m = (0f32, 0f32, 0f32, 0f32);
        for dy in -3..=3 { for dx in -3..=3 { for r in r0..=r1 {
            let (cx, cy, rr) = ((px + dx) as f32, (py + dy) as f32, r as f32); let (mut hit, mut ok) = (0, 0);
            for &(c, n) in &vuelta { let (Some(a), Some(b)) = (en(cx + (rr - 1.5) * c, cy + (rr - 1.5) * n), en(cx + (rr + 1.5) * c, cy + (rr + 1.5) * n)) else { continue }; if sky[b] <= 0.5 || pm[b] >= 0.5 { continue; } ok += 1; if s[a] - s[b] > 3. { hit += 1; } }
            if ok >= 30 && hit as f32 / ok as f32 > m.0 { m = (hit as f32 / ok as f32, cx, cy, rr); }
        } } }
        for y in (py - 8).max(0)..=(py + 8).min(hi - 1) { for x in (px - 8).max(0)..=(px + 8).min(wi - 1) { voto[(y * wi + x) as usize] = 0.; } }
        let (hit, bx, by, r) = m; let chica = r < 0.06 * w as f32; if hit <= if chica { 0.9 } else { 0.75 } || hay.iter().any(|d| (d.x - bx).powi(2) + (d.y - by).powi(2) < d.r * d.r) { continue; }
        let (mut den, mut fue) = (vec![], vec![]); let lim = |v: f32, m: i32| (v as i32).min(m);
        for y in lim(by - r - 6., hi).max(0)..=lim(by + r + 6., hi - 1) { for x in lim(bx - r - 6., wi).max(0)..=lim(bx + r + 6., wi - 1) {
            let d = ((x as f32 - bx).powi(2) + (y as f32 - by).powi(2)).sqrt(); let v = l0[(y * wi + x) as usize]; if d < r - 1. { den.push(v) } else if d > r + 2. && d < r + 6. { fue.push(v) } } }
        if den.is_empty() || fue.is_empty() { continue; } let (den, fue) = (ordena(den), ordena(fue)); let out = fue[fue.len() / 2];
        let esc = ordena(vuelta.iter().filter_map(|&(c, n)| Some(s[en(bx + (r - 1.5) * c, by + (r - 1.5) * n)?] - s[en(bx + (r + 1.5) * c, by + (r + 1.5) * n)?])).collect());
        if esc[esc.len() / 2] <= 0.4 * (den[den.len() / 2] - out) { continue; }
        if den[den.len() / 2] - out > if chica { 15. } else { 8. } && den[den.len() / 4] > out - if chica { 0. } else { 3. } { hay.push(Disco { x: bx, y: by, r, out }); }
    }
    hay
}

/// Lunas pequeñas, también las de día.
fn puntos(l0: &[f32], m: &[f32], pm: &[f32], w: usize, h: usize, yh: usize) -> Vec<Punto> {
    let (a, b) = (suave(l0, w, h, 1.2), suave(l0, w, h, 0.025 * w as f32)); let top = ((0.035 * w as f32) as i32).max(8); let mut hay: Vec<Punto> = vec![]; let mut al = vec![];
    for dy in -(top + 4)..=top + 4 { for dx in -(top + 4)..=top + 4 { let d = ((dx * dx + dy * dy) as f32).sqrt(); let t = ((dy as f32).atan2(dx as f32) + PI) / (2. * PI); al.push((dx, dy, d, ((t * 8.) as usize).min(7))); } }
    for y in 2..(h - 2).min(yh).max(3) { for x in 2..w - 2 {
        let i = y * w + x; if a[i] - b[i] <= 1.5 || pm[i] >= 0.5 || a[i] < a[i - 1] || a[i] < a[i + 1] || a[i] < a[i - w] || a[i] < a[i + w] { continue; }
        let mut mj = (0f32, 0f32, 0f32, 0f32); let mut r = 1.5f32;
        while r <= top as f32 {
            let (mut into, mut ni, mut sum, mut cnt, mut bor, mut ne, mut all, mut sq, mut cie) = (0f32, 0f32, [0f32; 8], [0f32; 8], [0f32; 8], [0f32; 8], 0f32, 0f32, 0f32);
            for &(dx, dy, d, k) in al.iter().filter(|p| p.2 <= r + 3.5) {
                let (xx, yy) = (x as i32 + dx, y as i32 + dy); if xx < 0 || xx >= w as i32 || yy < 0 || yy >= h as i32 { continue; } let q = yy as usize * w + xx as usize; let v = l0[q];
                if d <= (r - 0.7).max(1.) { into += v; ni += 1.; } if d > r + 1.3 { sum[k] += v; cnt[k] += 1.; all += v; sq += v * v; if m[q] > 0.5 { cie += 1.; } } if d > r + 0.3 && d <= r + 1.6 { bor[k] += v; ne[k] += 1.; }
            }
            let n: f32 = cnt.iter().sum();
            if ni > 0. && cnt.iter().all(|c| *c > 0.) && cie > 0.8 * n {
                into /= ni; let out = all / n; let dev = (sq / n - out * out).max(0.).sqrt(); let up = into - out; let mut peor = 1000f32; let mut left = [0f32; 8];
                for k in 0..8 { peor = peor.min(into - sum[k] / cnt[k]); if ne[k] > 0. { left[k] = (bor[k] / ne[k] - out) / up.max(0.001); } } left.sort_by(f32::total_cmp); let soft = left[5];
                if up > 4. && peor > 0.7 * up && dev < 0.22 * up && soft < 0.55 && up * (1. - soft) > mj.3 { mj = (r, out, up, up * (1. - soft)); }
            }
            r += 0.5;
        }
        if mj.3 <= 0. || hay.iter().any(|f| { let (dx, dy, c) = (f.x as f32 - x as f32, f.y as f32 - y as f32, f.r + 2.); dx * dx + dy * dy < c * c }) { continue; }
        hay.push(Punto { x, y, r: mj.0, out: mj.1, up: mj.2 });
    } }
    hay.sort_by(|a, b| (b.up * b.r).total_cmp(&(a.up * a.r))); hay.truncate(12); hay
}

struct Hallazgo { ob: Vec<usize>, al: Vec<usize>, dia: bool, flojo: bool, trozo: bool }

/// Lo claro, compacto y de borde nítido rodeado de cielo: la zona (0/1) y el cielo de alrededor.
#[allow(clippy::too_many_arguments)]
fn lunas(l0: &[f32], lw: &[f32], m: &[f32], pm: &[f32], w: usize, h: usize, yh: usize) -> (Vec<f32>, Vec<f32>) {
    let n = w * h; let (wf, wi, hi) = (w as f32, w as i32, h as i32); let mut ob = vec![0f32; n]; let mut al = ob.clone(); let mut grad = ob.clone(); let cerca = ensancha(m, w, h, ((0.055 * wf) as i32).max(2)); let sky2 = ensancha(m, w, h, 2);
    for y in 0..h { for x in 0..w { let (x0, x1, a, b, c) = (x.saturating_sub(1), (x + 1).min(w - 1), y.saturating_sub(1) * w, y * w, (y + 1).min(h - 1) * w);
        let gx = l0[a + x1] - l0[a + x0] + 2. * (l0[b + x1] - l0[b + x0]) + l0[c + x1] - l0[c + x0]; let gy = l0[c + x0] - l0[a + x0] + 2. * (l0[c + x] - l0[a + x]) + l0[c + x1] - l0[a + x1]; grad[b + x] = (gx * gx + gy * gy).sqrt() / 8.; } }
    let mut marca = vec![0i32; n]; let mut id = 0; let (mut cables, mut chicos) = (0, vec![]); let mut hay: Vec<Hallazgo> = vec![]; let tope = n.min((yh + 1) * w); let ent = |v: f32| v as i32;
    let pon = |ob: &mut Vec<f32>, hay: &mut Vec<Hallazgo>, o: Vec<usize>, a: Vec<usize>, dia: bool, flojo: bool, trozo: bool| { for &i in &o { ob[i] = 1.; } hay.push(Hallazgo { ob: o, al: a, dia, flojo, trozo }); };
    for c in discos(l0, &sky2, pm, w, h, yh) {
        let rr = c.r * 1.3 + 2.5; let (mut o, mut ar) = (vec![], vec![]);
        for y in ent(c.y - rr).max(0)..=(ent(c.y + rr) + 1).min(hi - 1) { for x in ent(c.x - rr).max(0)..=(ent(c.x + rr) + 1).min(wi - 1) {
            let i = (y * wi + x) as usize; let d = ((x as f32 - c.x).powi(2) + (y as f32 - c.y).powi(2)).sqrt(); if d >= rr || l0[i] <= c.out - 6. { continue; } ar.push(i); if d < c.r + 0.3 { o.push(i); } } }
        pon(&mut ob, &mut hay, o, ar, c.out > 50., c.r < 0.06 * wf, false);
    }
    for c in puntos(l0, m, pm, w, h, yh).into_iter().filter(|c| c.out > 50. || c.up > 18.) {
        let rr = ent(c.r * 1.3 + 3.); let (cx, cy) = (c.x as i32, c.y as i32); let (mut o, mut ar) = (vec![], vec![]);
        for y in (cy - rr).max(0)..=(cy + rr).min(hi - 1) { for x in (cx - rr).max(0)..=(cx + rr).min(wi - 1) { let d = (((x - cx).pow(2) + (y - cy).pow(2)) as f32).sqrt(); let i = (y * wi + x) as usize; if d >= rr as f32 { continue; } ar.push(i); if d < c.r + 0.8 && l0[i] > c.out + 0.4 * c.up { o.push(i); } } }
        pon(&mut ob, &mut hay, o, ar, c.out > 50., c.up < 25., false);
    }
    let on: Vec<bool> = (0..n).map(|i| i < tope && cerca[i] > 0.5 && pm[i] < 0.5 && l0[i] > 96.).collect(); let mut quem: Vec<Vec<usize>> = zonas(&on, w, h).into_iter().filter(|c| c.len() > 12).collect(); let sol = !quem.is_empty(); let nq = quem.len();
    quem.sort_by_key(|c| std::cmp::Reverse(c.len()));
    for c in quem { if nq >= 4 || c.len() * 33 >= n { continue; }
        let mut uno = vec![0f32; n]; for &p in &c { uno[p] = 1.; } let lejos = ensancha(&uno, w, h, ((0.03 * wf) as i32).max(3)); let junto = ensancha(&uno, w, h, ((0.015 * wf) as i32).max(2)); let anillo: Vec<f32> = (0..n).filter(|&i| lejos[i] > 0.5 && junto[i] < 0.5).map(|i| l0[i]).collect();
        let (xs, ys) = (c.iter().map(|p| p % w), c.iter().map(|p| p / w)); let bw = (xs.clone().max().unwrap() - xs.min().unwrap() + 1) as f32; let bh = (ys.clone().max().unwrap() - ys.min().unwrap() + 1) as f32;
        if anillo.is_empty() || pct(anillo, 0.7) >= 90. || bw.max(bh) / bw.min(bh) >= 2.2 || c.len() as f32 <= 0.35 * bw * bh { continue; }
        let a = (0..n).filter(|&i| lejos[i] > 0.5 && l0[i] > 50.).collect(); pon(&mut ob, &mut hay, c, a, false, false, false); break;
    }
    for th in [45f32, 30., 20., 13., 9.] {
        let ya = ensancha(&ob, w, h, 1); let on: Vec<bool> = (0..n).map(|i| i < tope && cerca[i] > 0.5 && pm[i] < 0.5 && ya[i] < 0.5 && l0[i] - lw[i] > th.max(0.15 * lw[i])).collect();
        for c in zonas(&on, w, h).into_iter().filter(|c| c.len() * 10 <= n) {
            let ar = c.len() as f32; let den = id + 1; id += 3; for &p in &c { marca[p] = den; }
            let vec8 = |p: usize| { let (x, y) = (p % w, p / w); (y.saturating_sub(1)..=(y + 1).min(h - 1)).flat_map(move |yy| (x.saturating_sub(1)..=(x + 1).min(w - 1)).map(move |xx| yy * w + xx)) };
            let mut crece = |de: &[usize], k: i32| { let mut o = vec![]; for &p in de { for q in vec8(p) { if marca[q] < den { marca[q] = k; o.push(q); } } } o };
            let lado = crece(&c, den + 1); let anillo = crece(&lado, den + 2); if anillo.is_empty() { continue; }
            let mut borde = lado; for &p in &c { if vec8(p).any(|q| marca[q] != den) { borde.push(p); } }
            let (mut cx, mut cy) = (0f32, 0f32); for &p in &c { cx += (p % w) as f32; cy += (p / w) as f32; } cx /= ar; cy /= ar;
            let (mut sxx, mut syy, mut sxy, mut far2, mut slw) = (0f32, 0f32, 0f32, 0f32, 0f32); for &p in &c { let (dx, dy) = ((p % w) as f32 - cx, (p / w) as f32 - cy); sxx += dx * dx; syy += dy * dy; sxy += dx * dy; far2 = far2.max(dx * dx + dy * dy); slw += lw[p]; }
            let q = ar * ar / (2. * PI * (sxx + syy + ar / 6.)); let mut asp = 1f32;
            if c.len() > 2 { let k = 1. / (ar - 1.); let (a, b, d) = (sxx * k + 1. / 12., syy * k + 1. / 12., sxy * k); let half = (a + b) / 2.; let root = (half * half - (a * b - d * d)).max(0.).sqrt(); asp = ((half + root) / (half - root).max(1e-4)).sqrt(); }
            let out = pct(anillo.iter().map(|&i| l0[i]).collect(), 0.5); let d = pct(c.iter().map(|&i| l0[i]).collect(), 0.8) - out; let encielo = anillo.iter().filter(|&&i| sky2[i] > 0.5).count() as f32 / anillo.len() as f32; let nitido = pct(borde.iter().map(|&i| grad[i]).collect(), 0.6) / d.max(1.);
            if encielo <= 0.7 || out <= 0.55 * slw / ar { continue; } let (grande, mini) = (ar > 0.006 * n as f32, c.len() < 12);
            let ok = if grande { q > 0.88 && d > 11. && nitido > 0.16 } else if mini { asp < 2.6 && d > 14. } else { q > 0.30 && asp < 3.2 && d > if out < 50. { 24. } else { 15. } && nitido > 0.20 }; if !ok { continue; }
            let mut cable = false;
            if mini { let luz = |dx: f32, dy: f32| { let (x, y) = ((cx + dx).round() as i32, (cy + dy).round() as i32); x >= 0 && x < wi && y >= 0 && y < hi && l0[(y * wi + x) as usize] - out > 0.35 * d };
                for t in 0..16 { let (s, c) = (t as f32 * PI / 16.).sin_cos(); let r = far2.sqrt() + 3.; if (luz(r * c, r * s) || luz(1.5 * r * c, 1.5 * r * s)) && (luz(-r * c, -r * s) || luz(-1.5 * r * c, -1.5 * r * s)) { cable = true; break; } } }
            let rr = far2.sqrt() * 1.25 + 2.5; let mut halo = vec![];
            for y in ent(cy - rr).max(0)..=(ent(cy + rr) + 1).min(hi - 1) { for x in ent(cx - rr).max(0)..=(ent(cx + rr) + 1).min(wi - 1) { let (dx, dy, i) = (x as f32 - cx, y as f32 - cy, (y * wi + x) as usize); if dx * dx + dy * dy < rr * rr && l0[i] > 0.55 * lw[i] { halo.push(i); } } }
            let no = cable || (mini && out > 48. && d < 30.); if cable { cables += 1; } pon(&mut ob, &mut hay, c, if no { vec![] } else { halo }, out > 50., no, !grande); if mini { chicos.push(hay.len() - 1); }
        }
    }
    let nubes = hay.iter().filter(|f| f.trozo && f.dia).count() >= if sol { 1 } else { 3 }; let mut ob = vec![0f32; n]; if cables >= 5 { for i in chicos { hay[i].flojo = true; } }
    for f in hay.iter().filter(|f| !(f.trozo && f.flojo) && !(nubes && f.dia && (f.trozo || f.flojo))) { for &i in &f.ob { ob[i] = 1.; } for &i in &f.al { al[i] = 1.; } }
    (ob, al)
}

/// ¿Comparten color el sujeto y el fondo? (0…1)
pub fn parecido(px: &[f32], w: usize, h: usize, c: &Cielo, sujeto: &[f32]) -> f32 {
    if sujeto.len() != w * h { return 1.; } let out = ensancha(&sujeto.iter().map(|v| (*v <= 0.5) as i32 as f32).collect::<Vec<_>>(), w, h, ((0.03 * w as f32) as i32).max(2)); let (mut den, mut igual) = (0f32, 0f32);
    for i in (0..w * h).filter(|&i| out[i] < 0.5) { let q = lab(&px[i * 4..]); let l = &c.loc[i * 4..]; let v = paso(10., 32., (l[1] * l[1] + l[2] * l[2]).sqrt()); let d = q[0] - l[0]; let dl = d / if d < 0. { 5. + 15. * v } else { 5. + 9. * v };
        let dc = ((q[1] - l[1]).powi(2) + (q[2] - l[2]).powi(2)).sqrt() / (4. + 13. * v); den += 1.; if dl * dl + dc * dc < 1. { igual += 1.; } }
    if den < 40. { 1. } else { paso(0.02, 0.038, igual / den) }
}

/// `px` = foto pequeña en sRGB (RGBA 0…1); `sujeto` = máscara al mismo tamaño (vacía si no hay).
pub fn busca(px: &[f32], w: usize, h: usize, sujeto: &[f32], interior: bool) -> Option<Cielo> {
    let n = w * h; let wf = w as f32; if n <= 64 || h <= 8 { return None; } let pm = if sujeto.len() == n { sujeto.to_vec() } else { vec![0f32; n] };
    let (mut lab0, mut a, mut b) = (vec![0f32; n], vec![0f32; n], vec![0f32; n]); for i in 0..n { let c = lab(&px[i * 4..]); lab0[i] = c[0]; a[i] = c[1]; b[i] = c[2]; }
    let l = suave(&lab0, w, h, 0.004 * wf); let a = suave(&a, w, h, 0.004 * wf); let b = suave(&b, w, h, 0.004 * wf); let mut e = vec![0f32; n];
    for y in 0..h { for x in 0..w { let i = y * w + x; let g = |j: usize| { let (dl, da, db) = (l[i] - l[j], a[i] - a[j], b[i] - b[j]); (dl * dl + 0.36 * (da * da + db * db)).sqrt() }; e[i] = (if x > 0 { g(i - 1) } else { 0. }).max(if y > 0 { g(i - w) } else { 0. }); } }
    let fino = suave(&lab0, w, h, 0.006 * wf); let tex = suave(&(0..n).map(|i| (lab0[i] - fino[i]).abs()).collect::<Vec<_>>(), w, h, 0.012 * wf);
    let top = ((0.05 * h as f32) as usize).max(2); let tops = ordena(l[..top * w].to_vec()); let mut lt = tops[(0.75 * (tops.len() - 1) as f32) as usize]; let med = ordena(l.clone())[n / 2];
    let mut semilla: Vec<usize> = (0..top * w).filter(|&i| tex[i] < 2.2 && l[i] > 0.62 * lt && pm[i] < 0.5).collect(); let mut debajo = false;
    if lt < 0.35 * med || (semilla.len() as f32) < 0.35 * (top * w) as f32 {
        let hi = 45 * h / 100; let up = ordena(l[..hi * w].to_vec()); let p80 = up[(0.8 * (up.len() - 1) as f32) as usize]; let on: Vec<bool> = (0..n).map(|i| i < hi * w && tex[i] < 3. && e[i] < 5. && pm[i] < 0.5 && l[i] > (0.72 * p80).max(1.05 * med).max(18.)).collect();
        if let Some(c) = mayor(zonas(&on, w, h)) { if c.len() as f32 > 0.03 * n as f32 && c.len() > semilla.len() { debajo = true; lt = c.iter().map(|&i| l[i]).sum::<f32>() / c.len() as f32; semilla = c; } }
    }
    if lt < 0.35 * med { return None; } let suelo = 0.5 * lt; let (et, tt) = ((0.16 * lt).max(1.3).min(6.), (0.09 * lt).max(0.8).min(3.2));
    // 1. desde el borde de arriba, por lo liso y sin caer a zonas mucho más oscuras
    let (mut m, mut rf) = (vec![0f32; n], vec![0f32; n]); let mut q = vec![]; for i in semilla { m[i] = 1.; rf[i] = l[i]; q.push(i); } if !debajo && (q.len() as f32) < 0.12 * (top * w) as f32 { return None; }
    let mut k = 0;
    while k < q.len() { let p = q[k]; k += 1; let (x, y, r) = (p % w, p / w, rf[p]);
        let mut va = |j: usize| if m[j] == 0. && e[j] < et && tex[j] < tt && l[j] > suelo.max(0.72 * r) && pm[j] < 0.5 { m[j] = 1.; rf[j] = (0.985 * r).max(l[j].min(1.03 * r + 0.4)); q.push(j); };
        if y < h - 1 { va(p + w); } if y > 0 { va(p - w); } if x < w - 1 { va(p + 1); } if x > 0 { va(p - 1); } }
    let mut cum = vec![0f32; n];
    for x in 0..w { let mut s = 0f32; let mut y0 = 0; if debajo { while y0 < h - 1 && m[y0 * w + x] == 0. { y0 += 1; } } for y in y0..h { let i = y * w + x; s += m[i].max((pm[i] > 0.5) as i32 as f32); cum[i] = s / (y - y0 + 1) as f32; } }
    let cum = suave(&cum, w, h, 0.01 * wf); for i in 0..n { m[i] *= paso(0.15, 0.35, cum[i]); }
    // 2. cielo partido por postes o ramas: zonas lisas del mismo color a un salto corto
    let cand: Vec<bool> = (0..n).map(|i| e[i] < et && tex[i] < tt * 1.25 && pm[i] < 0.5 && l[i] > suelo).collect(); let salto = ((0.055 * wf) as i32).max(2);
    for _ in 0..4 {
        let c2 = suave(&m, w, h, 0.12 * wf); let media = |v: &[f32]| suave(&(0..n).map(|i| v[i] * m[i]).collect::<Vec<_>>(), w, h, 0.12 * wf); let (ml, ma, mb) = (media(&l), media(&a), media(&b));
        let dd: Vec<f32> = (0..n).map(|i| { let c = c2[i].max(1e-3); let (dl, da, db) = (l[i] - ml[i] / c, a[i] - ma[i] / c, b[i] - mb[i] / c); (dl * dl + 0.5 * (da * da + db * db)).sqrt() }).collect();
        let cerca = ensancha(&m, w, h, salto); let mut pila: Vec<usize> = (0..n).filter(|&i| dd[i] < 10. && cand[i] && cerca[i] > 0.5 && m[i] < 0.5).collect(); if pila.len() < 3 { break; } for &i in &pila { m[i] = 1.; } let mut pasos = (0.12 * wf) as i32;
        while !pila.is_empty() && pasos > 0 { pasos -= 1; let mut sig = vec![]; for p in pila { let (x, y) = (p % w, p / w); let mut va = |j: usize| if m[j] < 0.5 && cand[j] && dd[j] < 15. { m[j] = 1.; sig.push(j); }; if x > 0 { va(p - 1); } if x < w - 1 { va(p + 1); } if y > 0 { va(p - w); } if y < h - 1 { va(p + w); } } pila = sig; }
    }
    // 2b. el agua que refleja el cielo
    let mut orilla = h;
    for y in 6..(h - 4).max(7) { let (mut up, mut cut) = (0, 0);
        for x in 0..w { if m[(y - 4) * w + x] > 0.5 && m[(y - 5) * w + x] > 0.5 { up += 1; if (y - 2..=y + 2).any(|v| m[v * w + x] < 0.5 || e[v * w + x] > et) { cut += 1; } } }
        if up <= w / 6 || cut as f32 <= 0.95 * up as f32 { continue; } if m[(y + 3) * w..].iter().sum::<f32>() > 0.004 * n as f32 { orilla = (y + 1).min(h); for v in &mut m[orilla * w..] { *v = 0.; } } break; }
    // 3. nubes y claros por encima del horizonte
    let filas = |m: &[f32]| -> Vec<f32> { m.chunks_exact(w).map(|r| r.iter().sum::<f32>() / wf).collect() };
    let horiz = |f: &[f32]| { let k = (h / 8).max(2); let t = if debajo { f.iter().copied().fold(f32::MIN, f32::max) } else { f[..k.min(h)].iter().sum::<f32>() / k as f32 }; (t, f.iter().rposition(|v| *v > 0.3 * t.max(0.05)).unwrap_or(0)) };
    let y0 = horiz(&filas(&m)).1;
    for c in zonas(&m.iter().map(|v| *v < 0.5).collect::<Vec<_>>(), w, h).into_iter().filter(|c| c.len() > 8) { let baja = c.iter().map(|i| i / w).max().unwrap_or(h); if (baja + 1) as f32 >= 0.8 * y0 as f32 { continue; } let k = 1. / c.len() as f32;
        let (mut sp, mut st, mut sl) = (0f32, 0f32, 0f32); for &i in &c { sp += pm[i]; st += tex[i]; sl += l[i]; } if sp * k < 0.2 && st * k < 2.2 && sl * k > 0.3 * lt { for i in c { m[i] = 1.; } } }
    // 3b. hasta dónde baja
    let mut lim = if lt < 14. { 0.62f32 } else { 1.2 }; let fs: Vec<usize> = (0..h).filter(|&y| pm[y * w..(y + 1) * w].iter().filter(|v| **v > 0.5).count() as f32 > (0.015 * wf).max(1.)).collect();
    if lt < 35. || interior { if let (Some(&a), Some(&b)) = (fs.first(), fs.last()) { if b < 95 * h / 100 && b - a > h / 8 { lim = lim.min((a as f32 + 0.55 * (b - a) as f32) / h as f32); } } }
    let recorta = |v: &mut [f32]| if lim < 1. { for y in 0..h { let k = 1. - paso(lim - 0.10, lim + 0.06, y as f32 / h as f32); if k < 1. { for q in &mut v[y * w..(y + 1) * w] { *q *= k; } } } }; recorta(&mut m);
    let (t, yhi) = horiz(&filas(&m)); let area = m.iter().sum::<f32>() / n as f32; if t < 0.1 || area <= 0.03 || (area < 0.1 && lt < 0.6 * med) { return None; } let yh = yhi.max((0.18 * h as f32) as usize);
    // 3c. la luna, el sol y las estrellas
    let (s1, s2) = (0.045 * wf, 0.18 * wf); let wm = suave(&(0..n).map(|i| l[i] * m[i]).collect::<Vec<_>>(), w, h, s2); let wd = suave(&m, w, h, s2);
    let (ob, al) = lunas(&lab0, &(0..n).map(|i| wm[i] / wd[i].max(1e-4)).collect::<Vec<_>>(), &m, &pm, w, h, yh); let crec = ensancha(&ob, w, h, 1); let hay = ob.iter().any(|v| *v > 0.5); let mut limpio = m.clone();
    if hay { for i in 0..n { m[i] = m[i].max(al[i]); limpio[i] = m[i] * (1. - al[i]) * (1. - crec[i]); } }
    // 4. color del cielo en cada zona y hasta dónde puede llegar
    let con = |v: &[f32], s: f32| suave(&(0..n).map(|i| v[i] * limpio[i]).collect::<Vec<_>>(), w, h, s); let (d1, d2) = (suave(&limpio, w, h, s1), suave(&limpio, w, h, s2)); let (c1, c2) = ([con(&l, s1), con(&a, s1), con(&b, s1)], [con(&l, s2), con(&a, s2), con(&b, s2)]);
    let mut loc = vec![0f32; n * 4]; for i in 0..n { let f = paso(0.02, 0.12, d1[i]); for c in 0..3 { loc[i * 4 + c] = c1[c][i] / d1[i].max(1e-4) * f + c2[c][i] / d2[i].max(1e-4) * (1. - f); } }
    for y in 0..h { for x in 0..w { let mut v = 1f32; for yy in y.saturating_sub(1)..=(y + 1).min(h - 1) { for xx in x.saturating_sub(1)..=(x + 1).min(w - 1) { v = v.min(m[yy * w + xx]); } } loc[(y * w + x) * 4 + 3] = v; } }
    let mut luna = vec![0f32; n * 4];
    if hay { let (bl, don) = (suave(&al, w, h, 0.7), suave(&crec, w, h, 0.8));
        for i in 0..n { loc[i * 4 + 3] = loc[i * 4 + 3].max(bl[i]); luna[i * 4] = (1.6 * don[i]).min(1.); if ob[i] <= 0.5 { continue; } let (x, y, d) = (i % w, i / w, lab0[i] - loc[i * 4]);
            for yy in y.saturating_sub(4)..=(y + 4).min(h - 1) { for xx in x.saturating_sub(4)..=(x + 4).min(w - 1) { let j = (yy * w + xx) * 4 + 1; luna[j] = luna[j].max(d); } } } }
    let mut reach = suave(&ensancha(&m, w, h, ((0.035 * wf) as i32).max(1)), w, h, 0.01 * wf); recorta(&mut reach); for i in n.min((orilla + 1) * w)..n { reach[i] = 0.; loc[i * 4 + 3] = 0.; }
    Some(Cielo { loc, reach, horizonte: (yh as f32 + 0.5) / h as f32, luna })
}
