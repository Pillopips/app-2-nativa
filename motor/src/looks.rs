//! Dream, Dream 2 e Impreso 70: las mismas pasadas que StyleFX.swift, a ≤ 1440 px; el grano y el detalle se ponen al final a tamaño completo.
use crate::{cielo::{self, Cielo}, edicion::Edicion, gpu::{Gpu, Tex, Trozo, R}, grano::Grano};
use std::{collections::{hash_map::DefaultHasher, HashMap}, hash::{Hash, Hasher}, sync::Arc};
use wgpu::{CommandEncoder, Texture, TextureFormat};

#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Tipo { Dream, Dream2, Impreso(i32) }
impl Tipo {
    pub fn de(id: Option<&str>) -> Option<Tipo> {
        Some(match id? { "fx:dream" | "fx:dream-sujeto" => Tipo::Dream, "fx:dream2" | "fx:dream2-sujeto" => Tipo::Dream2, "fx:impreso" => Tipo::Impreso(0), "fx:impreso-rosa" => Tipo::Impreso(1), "fx:impreso-arcoiris" => Tipo::Impreso(2), _ => return None })
    }
    fn dream(self) -> bool { !matches!(self, Tipo::Impreso(_)) }
}

#[repr(C)]
#[derive(Clone, Copy, Default, bytemuck::Pod, bytemuck::Zeroable)]
pub struct Fxu {
    work: [f32; 2], anchor: f32, low_key: f32, strength: f32, sil: f32, has_mask: f32, m: [f32; 4], off: [f32; 2], out: [f32; 2], src: [f32; 2], pal: f32, yh: f32, sky_on: f32,
    ghost: [f32; 2], hdr_gain: f32, grain_ref: f32, grain_amt: f32, vig: f32, ca: f32, kind: f32, dst: [f32; 2], blur_amt: f32, sharp: f32, ug: [f32; 5], ug_lod: f32, ug_gain: f32,
    ug_scale: f32, ug_ampl: f32, wb: [f32; 3], warm0: f32, lift: f32, hair: f32, sweep: f32,
}
/// Dónde cae el encuadre en la foto (FXPlace).
#[derive(Clone, Copy)]
pub struct Sitio { pub out: [f32; 2], pub off: [f32; 2], pub src: [f32; 2], pub m: [f32; 4], pub marco: bool }

/// El grano en mosaico de cada look: tarda en hacerse, así que es uno para la vista, la vista rápida y las miniaturas.
pub type Ruidos = HashMap<i32, Tex>;
/// El look ya calculado, listo para la pasada final a cualquier tamaño.
pub struct Hecho { u: Fxu, res: Tex, work: Tex, mask: Option<Tex>, nz: Tex, ug: Option<Tex> }

impl Hecho {
    /// Con sus propias copias de lo que necesita, para poder calcular otro look sin perder este.
    pub fn aparte(self, g: &Gpu) -> Hecho { let mut e = g.enc(); let mut c = |t: &Tex| { let d = g.tex(t.w, t.h); g.copia(&mut e, t, &d); d }; let h = Hecho { u: self.u, res: c(&self.res), work: c(&self.work), mask: self.mask.as_ref().map(&mut c), nz: self.nz, ug: self.ug }; g.envia(e); h }
}

/// Cada textura guardada lleva un sello: un número que resume con qué se hizo (el kernel, los números que mira y los sellos de lo que leyó). Si al
/// ir a repetir una pasada el sello saldría igual, la textura ya tiene ese resultado y no se hace nada. Así, mover un control solo rehace lo que
/// depende de él: con la Intensidad o el Ruido, nada más que la pasada final. Cada resultado tiene que tener su propia textura (su nombre).
#[derive(Default)]
pub struct Looks { pool: HashMap<String, Tex>, sellos: HashMap<Texture, u64>, leido: HashMap<&'static str, (u64, Arc<Vec<f32>>)>, medido: Option<(u64, [f32; 6])>, clave: String, cielo: Option<(u64, Option<Hallado>)>, pub pre: Option<(u64, Tex)>, #[doc(hidden)] pub hechas: usize }
/// El cielo que se ha encontrado, cuánto se parece al sujeto y sus tres mapas en la gráfica.
#[derive(Clone)]
struct Hallado { horizonte: f32, igual: f32, mapas: [Tex; 3] }
/// Un número que resume unos datos.
pub fn sello(v: impl Hash) -> u64 { let mut h = DefaultHasher::new(); v.hash(&mut h); h.finish() }

fn s2l(c: f32) -> f32 { if c <= 0.04045 { c / 12.92 } else { ((c.max(0.) + 0.055) / 1.055).powf(2.4) } }
fn impar(x: f32) -> i32 { (x.round() as i32).max(1) | 1 }
fn luma(c: [f32; 3]) -> f32 { 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2] }
fn pct(v: &[f32], q: f32) -> f32 { if v.is_empty() { return 0.; } let mut s = v.to_vec(); s.sort_by(f32::total_cmp); s[(q * (s.len() - 1) as f32) as usize] }
fn lin(px: &[f32]) -> Vec<[f32; 3]> { px.chunks_exact(4).map(|c| [s2l(c[0].clamp(0., 1.)), s2l(c[1].clamp(0., 1.)), s2l(c[2].clamp(0., 1.))]).collect() }
fn ancla(px: &[f32], q: f32, v: f32) -> f32 { v / pct(&lin(px).iter().map(|c| luma(*c)).collect::<Vec<_>>(), q).max(1e-3) }

/// Exposición, balance, desde dónde algo es cálido y cuánto levantar el ambiente (StyleFX.sense).
fn mira(px: &[f32]) -> (f32, [f32; 3], f32, f32) {
    let st = |a: f32, b: f32, x: f32| { let t = ((x - a) / (b - a)).clamp(0., 1.); t * t * (3. - 2. * t) };
    let mut c = lin(px); let n = c.len(); if n == 0 { return (1., [1.; 3], 0.1, 1.); }
    let mut y: Vec<f32> = c.iter().map(|c| luma(*c)).collect(); let k = 1. / pct(&y, 0.985).max(0.02);
    for i in 0..n { for j in 0..3 { c[i][j] *= k; } y[i] *= k; }
    let (lo, hi) = (pct(&y, 0.15), pct(&y, 0.85)); let mut mid: Vec<usize> = (0..n).filter(|&i| y[i] > lo && y[i] < hi).collect(); if mid.len() < 9 { mid = (0..n).collect(); }
    let flat = |v: [f32; 3]| { let m = 0.3 * v[0] + 0.5 * v[1] + 0.2 * v[2]; [v[0] - m, v[1] - m, v[2] - m] };
    let cast = |ids: &[usize]| flat(std::array::from_fn(|j| (pct(&ids.iter().map(|&i| c[i][j]).collect::<Vec<_>>(), 0.5) + 1e-4).ln()));
    let most = |v: [f32; 3]| v[0].abs().max(v[1].abs()).max(v[2].abs()); let mut g = cast(&mid);
    if g[0] > 0. {
        let lit: Vec<usize> = (0..n).filter(|&i| y[i] > 0.12 && y[i] < 1.5).collect();
        if lit.len() > 8 {
            let tint: Vec<f32> = lit.iter().map(|&i| most(flat(std::array::from_fn(|j| (c[i][j] + 1e-3).ln())))).collect(); let lim = pct(&tint, 0.12);
            let g2 = cast(&lit.iter().zip(&tint).filter(|t| *t.1 <= lim).map(|t| *t.0).collect::<Vec<_>>()); if most(g2) < most(g) { g = g2; }
        }
    }
    let mut wb: [f32; 3] = std::array::from_fn(|j| (-0.42 * g[j].clamp(-0.9, 0.9)).exp()); let l = luma(wb); for w in &mut wb { *w /= l; }
    let r: Vec<(f32, f32, f32)> = c.iter().map(|c| { let q: [f32; 3] = std::array::from_fn(|j| c[j] * wb[j]); let mx = q[0].max(q[1]).max(q[2]).max(1e-4); ((q[0] - q[2]) / mx, (q[0] - q[1]) / mx, 0.6 * luma(q) + 0.4 * mx) }).collect();
    let t0 = 0.10 + 0.26 * (pct(&r.iter().map(|r| r.0).collect::<Vec<_>>(), 0.5) - 0.05).clamp(0., 0.5);
    let amb: Vec<f32> = r.iter().filter(|r| st(t0, t0 + 0.5, r.0).max(0.85 * st(0.22, 0.75, r.1)) < 0.5).map(|r| r.2).collect();
    let lift = if (amb.len() as f32) < 0.08 * n as f32 { 1. } else { (0.40 / pct(&amb, 0.75).max(1e-3)).powf(0.62).clamp(1., 2.7) };
    (k, wb, t0, lift)
}

/// Grano en mosaico de 2048 px con sus niveles (grainTile): 0 Dream, 1 Impreso (papel), 2 Dream 2.
fn mosaico(tipo: i32) -> Vec<f32> {
    let n = 2048usize; let mut s: u64 = if tipo == 1 { 0xD1B54A32D192ED03 } else { 0x9E3779B97F4A7C15 };
    let mut blanco = |m: usize| { let mut a = vec![0f32; m * m]; let mut r = || { s ^= s << 13; s ^= s >> 7; s ^= s << 17; (s >> 40) as f32 / (1u32 << 24) as f32 + 1e-7 };
        for c in a.chunks_exact_mut(2) { let (u, v) = (r(), r()); let q = (-2. * u.ln()).sqrt(); let (sn, cs) = (2. * std::f32::consts::PI * v).sin_cos(); c[0] = q * cs; c[1] = q * sn; } a };
    let suave = |a: &[f32], m: usize, sx: f32, sy: f32| {
        let ker = |sg: f32| { let r = ((sg * 3.).ceil() as i32).max(2); let k: Vec<f32> = (-r..=r).map(|v| (-(v * v) as f32 / (2. * sg * sg)).exp()).collect(); let t: f32 = k.iter().sum(); k.iter().map(|v| v / t).collect::<Vec<_>>() };
        let (kx, ky) = (ker(sx), ker(sy)); let (rx, ry) = (kx.len() / 2, ky.len() / 2); let (mut b, mut c) = (vec![0f32; m * m], vec![0f32; m * m]);
        for y in 0..m { for x in 0..m { b[y * m + x] = kx.iter().enumerate().map(|(j, k)| k * a[y * m + ((x + j + m - rx) & (m - 1))]).sum(); } }
        for y in 0..m { let o = &mut c[y * m..(y + 1) * m]; for (j, k) in ky.iter().enumerate() { let f = &b[((y + j + m - ry) & (m - 1)) * m..][..m]; for x in 0..m { o[x] += k * f[x]; } } }
        c };
    let uno = |a: Vec<f32>| { let l = a.len() as f64; let m = a.iter().map(|v| *v as f64).sum::<f64>() / l; let sd = (a.iter().map(|v| (*v as f64).powi(2)).sum::<f64>() / l - m * m).sqrt().max(1e-6); a.iter().map(|v| ((*v as f64 - m) / sd) as f32).collect::<Vec<_>>() };
    let mut a = blanco(n);
    if tipo == 1 {
        let (f, g) = (suave(&a, n, 0.85, 0.62), suave(&a, n, 1.5, 1.25)); a = uno(f.iter().zip(&g).map(|(f, g)| f - 0.95 * g).collect());
        let m = 512; let lo = uno(suave(&blanco(m), m, 1.25, 1.25));
        for y in 0..n { for x in 0..n {
            let (x0, y0) = (x / 4, y / 4); let (tx, ty) = ((x % 4) as f32 / 4., (y % 4) as f32 / 4.); let (x1, y1) = ((x0 + 1) & (m - 1), (y0 + 1) & (m - 1));
            let p = lo[y0 * m + x0] * (1. - tx) + lo[y0 * m + x1] * tx; let q = lo[y1 * m + x0] * (1. - tx) + lo[y1 * m + x1] * tx; a[y * n + x] += 0.18 * (p * (1. - ty) + q * ty);
        } }
    } else { let sg = if tipo == 2 { 0.5 } else { 0.65 }; a = suave(&a, n, sg, sg); }
    uno(a)
}

struct Paso<'a> { g: &'a Gpu, e: CommandEncoder, l: &'a mut Looks, fuera: HashMap<Texture, u64>, u: Fxu }
impl Paso<'_> {
    fn tex(&mut self, tag: &str, w: u32, h: u32) -> Tex { let (w, h) = (w.max(1), h.max(1)); self.l.pool.entry(format!("{tag}|{w}x{h}")).or_insert_with(|| self.g.tex(w, h)).clone() }
    fn sello_de(&self, t: &Tex) -> u64 { self.fuera.get(&t.t).or_else(|| self.l.sellos.get(&t.t)).copied().unwrap_or(0) }
    /// ¿Hay que hacer esta pasada? Si la salida ya lleva el sello que le tocaría, no.
    fn toca(&mut self, que: impl Hash, lee: &[Option<&Tex>], escribe: &[&Tex]) -> bool {
        let l: Vec<Option<u64>> = lee.iter().map(|t| t.map(|t| self.sello_de(t))).collect(); let n = |i: usize| i as u64; let base = sello((que, l, escribe.iter().map(|t| (t.w, t.h)).collect::<Vec<_>>())); let s: Vec<u64> = (0..escribe.len()).map(|i| sello((base, n(i))).max(1)).collect();
        if escribe.iter().zip(&s).all(|(t, s)| self.l.sellos.get(&t.t) == Some(s)) { return false; } for (t, s) in escribe.iter().zip(s) { self.l.sellos.insert(t.t.clone(), s); } self.l.hechas += 1; true
    }
    fn k(&mut self, n: &str, ts: &[Option<&Tex>], w: u32, h: u32) -> R<()> {
        let u = self.u; let (sal, usa) = self.g.sabe(n); let f: &[f32] = bytemuck::cast_slice(std::slice::from_ref(&u)); let num: Vec<u32> = usa.iter().map(|i| f[*i].to_bits()).collect();
        let lee: Vec<Option<&Tex>> = ts.iter().enumerate().map(|(i, t)| if sal.contains(&i) { None } else { *t }).collect(); let esc: Vec<&Tex> = sal.iter().filter_map(|i| ts.get(*i).copied().flatten()).collect();
        if self.toca((n, num, w, h), &lee, &esc) { self.g.run(&mut self.e, n, ts, &[bytemuck::bytes_of(&u)], w, h, Trozo::default())?; } Ok(())
    }
    fn escala(&mut self, s: &Tex, d: &Tex) { if self.toca("escala", &[Some(s)], &[d]) { self.g.escala(&mut self.e, s, d, false, false); } }
    fn gauss(&mut self, s: &Tex, d: &Tex, sigma: f32) { if self.toca(("gauss", sigma.to_bits()), &[Some(s)], &[d]) { self.g.gauss(&mut self.e, s, d, sigma); } }
    fn extremo(&mut self, s: &Tex, d: &Tex, k: i32, max: bool) { if self.toca(("extremo", k, max), &[Some(s)], &[d]) { self.g.extremo(&mut self.e, s, d, k, max); } }
    /// Desenfoque; si es grande, sobre una copia reducida (se lee con coordenadas de 0 a 1, da igual el tamaño).
    fn blur(&mut self, s: &Tex, sigma: f32, tag: &str, igual: bool) -> Tex {
        if igual || sigma <= 10. { let d = self.tex(tag, s.w, s.h); self.gauss(s, &d, sigma); return d; }
        let f = (sigma / 10.).ceil() as u32; let (w, h) = (s.w.div_ceil(f), s.h.div_ceil(f)); let m = self.tex(&format!("{tag}-s"), w, h); let d = self.tex(tag, w, h);
        self.escala(s, &m); self.gauss(&m, &d, sigma / f as f32); d
    }
    fn caja(&mut self, s: &Tex, kw: i32, kh: i32, tag: &str) -> R<Tex> {
        let d = self.tex(tag, s.w, s.h); let filas = kw > 1; let r = ((if filas { kw } else { kh }) | 1) / 2;
        if self.toca(("caja", filas, r), &[Some(s)], &[&d]) { self.g.run(&mut self.e, if filas { "fxBoxRow" } else { "fxBoxCol" }, &[Some(s), Some(&d)], &[bytemuck::bytes_of(&r)], if filas { s.h } else { s.w }, 1, Trozo::default())?; } Ok(d)
    }
    /// Los píxeles de una textura pequeña, en el procesador. Esperar a la gráfica es lo que más se nota: si es la misma de antes, no se vuelve a leer.
    fn lee(&mut self, t: &Tex, tag: &'static str) -> R<(u64, Arc<Vec<f32>>)> {
        let s = self.sello_de(t); if let Some(x) = self.l.leido.get(tag) { if x.0 == s { return Ok(x.clone()); } }
        let e = std::mem::replace(&mut self.e, self.g.enc()); let v = (s, Arc::new(self.g.lee_f(e, t)?)); self.l.leido.insert(tag, v.clone()); Ok(v)
    }
    /// Lo que se calcula en el procesador a partir de la foto en pequeño.
    fn mide(&mut self, de: u64, f: impl FnOnce() -> [f32; 6]) -> [f32; 6] { match self.l.medido { Some((s, v)) if s == de => v, _ => { let v = f(); self.l.medido = Some((de, v)); v } } }
    /// Silueta: quita a la persona de la escena y prepara su sombra.
    fn silueta(&mut self, lin0: &Tex, mask: &Tex, sub: &[f32], aw: usize, ah: usize) -> R<(Tex, Option<[Tex; 2]>, Option<Tex>)> {
        if self.u.sil <= 0. { return Ok((lin0.clone(), None, None)); }
        let (w, h) = (lin0.w, lin0.h); let fw = w as f32; let on: Vec<usize> = (0..ah).filter(|y| sub[y * aw..(y + 1) * aw].iter().any(|v| *v > 0.5)).collect();
        let (y0, y1) = (on.first().copied().unwrap_or(0), on.last().copied().unwrap_or(ah - 1)); self.u.ghost = [y0 as f32 / ah as f32, (y1 + 1) as f32 / ah as f32];
        let mut n = |t: &str| self.tex(t, w, h); let (a, a2, b, b2, m, cut, fil) = (n("ghA"), n("ghA2"), n("ghB"), n("ghB2"), n("ghM"), n("ghCut"), n("lin2")); let r = impar(0.006 * fw);
        self.escala(mask, &a); self.extremo(&a, &b, r, true); self.extremo(&b, &a2, r, false);
        self.k("ghostMask", &[Some(&a2), Some(&m)], w, h)?; self.extremo(&m, &b2, r, true); self.k("ghostCut", &[Some(lin0), Some(&b2), Some(&cut)], w, h)?;
        let (f1, f2, f3) = (self.blur(&cut, 0.03 * fw, "ghF1", false), self.blur(&cut, 0.08 * fw, "ghF2", false), self.blur(&cut, 0.2 * fw, "ghF3", false));
        self.k("ghostFill", &[Some(lin0), Some(&b2), Some(&f1), Some(&f2), Some(&f3), Some(&fil)], w, h)?;
        let gs = ((self.u.ghost[1] - self.u.ghost[0]) / 0.55).clamp(0.25, 1.); let d1 = self.blur(&m, 0.010 * gs * fw, "ghD1", true);
        let t = self.blur(&m, 0.030 * gs * fw, "ghT", true); let d2 = self.caja(&t, impar(0.03 * fw), 1, "ghD2")?; let d3 = (self.u.kind > 1.5).then(|| self.blur(&m, 0.13 * gs * fw, "ghD3", false));
        Ok((fil, Some([d1, d2]), d3))
    }
}

impl Looks {
    pub fn suelta(&mut self) { self.pool.clear(); self.sellos.clear(); self.clave.clear(); self.pre = None; }

    fn ruido(hechos: &mut HashMap<i32, Tex>, g: &Gpu, tipo: i32) -> Tex {
        hechos.entry(tipo).or_insert_with(|| {
            let mut a = mosaico(tipo); let mut n = 2048u32; let t = g.tex_n(n, n, 1, 12, TextureFormat::R16Float);
            for l in 0..12 {
                let b: Vec<half::f16> = a.iter().map(|v| half::f16::from_f32(*v)).collect();
                g.q.write_texture(wgpu::TexelCopyTextureInfo { mip_level: l, ..t.t.as_image_copy() }, bytemuck::cast_slice(&b), wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(n * 2), rows_per_image: None }, wgpu::Extent3d { width: n, height: n, depth_or_array_layers: 1 });
                if n > 1 { let (o, m) = (n as usize, n as usize / 2); a = (0..m * m).map(|i| { let (x, y) = (i % m * 2, i / m * 2); (a[y * o + x] + a[y * o + x + 1] + a[(y + 1) * o + x] + a[(y + 1) * o + x + 1]) / 4. }).collect(); n /= 2; }
            }
            t
        }).clone()
    }

    /// Calcula el look sobre `pre` (la foto ya revelada, al tamaño de la vista). `w`, `h` = tamaño de la salida final; `foto` = la original.
    #[allow(clippy::too_many_arguments)]
    pub fn prepara(&mut self, g: &Gpu, ruidos: &mut Ruidos, tipo: Tipo, ed: &Edicion, pre: &Tex, sello_pre: u64, foto: &Tex, persona: Option<&Tex>, suavizada: f32, s: Sitio, w: u32, h: u32, ug: Option<(Grano, f32, f32)>) -> R<Hecho> {
        let nz = Self::ruido(ruidos, g, match tipo { Tipo::Dream => 0, Tipo::Dream2 => 2, _ => 1 }); let imp = !tipo.dream();
        let long = pre.w.max(pre.h) as f32; let (pw, ph) = (pre.w as f32, pre.h as f32); let k = (1440. / w.max(h) as f32 * (w.max(h) as f32 / long)).min(1.);
        let (ww, wh) = (((pw * k).round() as u32).max(8), ((ph * k).round() as u32).max(8)); let ak = (256. / if imp { pw } else { long }).min(1.);
        let (aw, ah) = (((pw * ak).round() as u32).max(8), ((ph * ak).round() as u32).max(8)); let clave = if ww.max(wh) <= 256 { format!("{ww}x{wh}") } else { format!("{ww}x{wh}|{tipo:?}") }; if self.clave != clave { self.pool.clear(); self.sellos.clear(); self.clave = clave; }
        let persona = if s.marco { None } else { persona };
        let mut u = Fxu { work: [ww as f32, wh as f32], anchor: 1., low_key: 1., strength: ed.fuerza, has_mask: persona.is_some() as i32 as f32, m: s.m, off: s.off, out: s.out, src: s.src, pal: ed.fx_pal as f32, yh: 0.5, ghost: [0., 1.],
            grain_ref: 1543., grain_amt: ed.fx_grain.clamp(0., 2.), dst: [w as f32, h as f32], blur_amt: ed.fx_blur.clamp(0., if tipo == Tipo::Dream2 { 2. } else { 1. }), sharp: if persona.is_some() { ed.fx_sharp } else { 0. },
            ug: [0., 0., 1., 1., 1.], ug_gain: 1., ug_scale: 1., ug_ampl: 1., wb: [1.; 3], warm0: 0.1, lift: 1., ..Default::default() };
        if let Some((gr, esc, amp)) = &ug { u.ug = [ed.p("grain"), ed.p("grainColor"), ed.p("grainShadow"), ed.p("grainMid"), ed.p("grainHigh")]; u.ug_lod = gr.lod; u.ug_gain = gr.gain; u.ug_scale = *esc; u.ug_ampl = *amp; }
        let mut fuera = HashMap::from([(foto.t.clone(), 1u64), (pre.t.clone(), sello_pre)]); if let Some(m) = persona { fuera.insert(m.t.clone(), 2); }
        let mut p = Paso { g, e: g.enc(), l: self, fuera, u }; let (work, ana, fotow) = (p.tex("work", ww, wh), p.tex("ana", aw, ah), p.tex("photo", ww, wh));
        p.escala(pre, &work); p.escala(pre, &ana);
        if s.marco { p.escala(pre, &fotow); } else { p.k("fxPhoto", &[Some(foto), Some(&fotow)], ww, wh)?; }
        let mut mask = None; let anam = p.tex("anaM", aw, ah); let fw = ww as f32;
        if let Some(m) = persona {
            let (m0, fit, coef, fine) = (p.tex("mk0", ww, wh), p.tex("mkFit", ww, wh), p.tex("mkCoef", ww, wh), p.tex("mkFine", ww, wh)); p.k("fxMask", &[Some(m), Some(&m0)], ww, wh)?; p.k("maskFit", &[Some(&m0), Some(&fotow), Some(&fit)], ww, wh)?;
            let r = impar(0.016 * fw); let a = p.caja(&fit, r, 1, "mkA")?; let b = p.caja(&a, 1, r, "mkB")?; p.k("maskCoef", &[Some(&b), Some(&coef)], ww, wh)?; let a = p.caja(&coef, r, 1, "mkC")?; let b = p.caja(&a, 1, r, "mkD")?;
            let near = p.blur(&m0, 0.008 * fw, "mkNear", true); p.k("maskFine", &[Some(&b), Some(&fotow), Some(&m0), Some(&near), Some(&fine)], ww, wh)?;
            mask = Some(if suavizada > 0.0005 { p.blur(&fine, suavizada * fw, "mkSoft", true) } else { fine }); p.escala(&m0, &anam);
        }
        let anap = p.tex("anaP", aw, ah); p.escala(&fotow, &anap); let (spx, px) = p.lee(&ana, "ana")?; let (ssub, sub): (u64, Vec<f32>) = if mask.is_some() { let (s, v) = p.lee(&anam, "anaM")?; (s, v.chunks_exact(4).map(|c| c[0]).collect()) } else { (0, vec![]) };
        let bk = p.u.blur_amt; let (lin0, t) = (p.tex("lin", ww, wh), p.tex("T", ww, wh)); let mut res = t.clone(); let nada = p.tex("nada", 1, 1); let mk = mask.clone(); let (aw, ah) = (aw as usize, ah as usize);
        p.u.sil = if mask.is_some() && tipo.dream() { ed.fx_sil } else { 0. };
        match tipo {
            Tipo::Dream2 => {
                let [k, w1, w2, w3, w0, li] = p.mide(sello((spx, 2)), || { let (k, w, t, l) = mira(&px); [k, w[0], w[1], w[2], t, l] }); let wb = [w1, w2, w3]; p.u.anchor = k; p.u.wb = wb; p.u.warm0 = w0; p.u.lift = li; p.u.kind = 2.; p.u.grain_ref = 2000.; p.u.ca = -0.002; p.u.hdr_gain = if s.marco { 0. } else { 1.1 };
                p.k("d2Light", &[Some(&work), Some(&lin0)], ww, wh)?; let (lin, gh, d3) = p.silueta(&lin0, mk.as_ref().unwrap_or(&nada), &sub, aw, ah)?;
                let (br, x, y, z) = (p.tex("d2V", ww, wh), p.tex("d2X", ww, wh), p.tex("d2Y", ww, wh), p.tex("d2Z", ww, wh)); p.k("d2Bright", &[Some(&lin), Some(&br)], ww, wh)?;
                let ar = p.blur(&br, 0.05 * fw, "d2S", false); p.k("d2Split", &[Some(&lin), Some(&ar), Some(&x), Some(&y), Some(&z)], ww, wh)?;
                let (a, b) = (p.blur(&x, 0.0085 * fw * bk, "d2A", false), p.blur(&y, 0.0190 * fw * bk, "d2B", false)); let (n1, n2, n3) = (p.blur(&z, 0.030 * fw, "d2N1", false), p.blur(&z, 0.070 * fw, "d2N2", false), p.blur(&z, 0.17 * fw, "d2N3", false));
                let near = (p.u.sharp > 0.).then(|| p.blur(&x, 0.0016 * fw, "d2K", true)); p.k("d2Color", &[Some(&a), Some(&b), Some(&n1), Some(&n2), Some(&n3), near.as_ref(), mk.as_ref(), Some(&t)], ww, wh)?;
                if let Some([d1, d2]) = gh { let sx = p.tex("S", ww, wh); let wr = p.blur(&t, 0.05 * fw, "wrap", false); let hue = p.blur(&t, 0.17 * fw, "hue", false); p.k("ghostPut", &[Some(&t), Some(&wr), Some(&d1), Some(&d2), Some(&sx), d3.as_ref(), Some(&hue)], ww, wh)?; res = sx; }
            }
            Tipo::Dream => {
                p.u.anchor = p.mide(sello((spx, 0)), || [ancla(&px, 0.99, 0.62); 6])[0]; p.u.low_key = 1.75; p.u.kind = 0.; p.u.grain_ref = 1100.; p.u.vig = 0.5; p.u.ca = 0.003; p.u.hdr_gain = if s.marco { 0. } else { 1.1 };
                p.k("fxPrep", &[Some(&work), Some(&lin0)], ww, wh)?; let (lin, gh, _) = p.silueta(&lin0, mk.as_ref().unwrap_or(&nada), &sub, aw, ah)?; let li = p.tex("light", ww, wh); p.k("dreamLight", &[Some(&lin), Some(&li)], ww, wh)?;
                let sb = p.caja(&li, impar(0.14 * fw), 1, "sbox")?; let streak = p.blur(&sb, 0.010 * fw, "streak", false); let gl: Vec<Tex> = [0.10, 0.045, 0.028, 0.016, 0.008].iter().map(|v| p.blur(&li, v * fw, &format!("g{v}"), false)).collect();
                let bl: Vec<Tex> = [0.0068, 0.017, 0.015, 0.03].iter().map(|v| p.blur(&lin, v * fw * bk, &format!("l{v}"), false)).collect(); let l01 = p.blur(&lin, 0.01 * fw, "l01", false); let sx = p.tex("S", ww, wh);
                p.k("dreamTone", &[Some(&bl[0]), Some(&bl[1]), Some(&bl[2]), Some(&bl[3]), Some(&l01), Some(&streak), Some(&gl[0]), Some(&gl[1]), Some(&gl[2]), Some(&gl[3]), Some(&gl[4]), Some(&sx), Some(&lin), mk.as_ref()], ww, wh)?;
                let sb = p.blur(&sx, 0.008 * fw, "Sb", false); p.k("dreamColor", &[Some(&sx), Some(&sb), Some(&t)], ww, wh)?;
                if let Some([d1, d2]) = gh { let wr = p.blur(&t, 0.05 * fw, "wrap", false); p.k("ghostPut", &[Some(&t), Some(&wr), Some(&d1), Some(&d2), Some(&sx)], ww, wh)?; res = sx; }
            }
            Tipo::Impreso(sky) => {
                p.u.anchor = p.mide(sello((spx, 1)), || [ancla(&px, 0.99, 0.80); 6])[0]; p.u.low_key = 1.65; p.u.kind = 1.; p.u.grain_ref = 1543.; p.u.hdr_gain = if s.marco { 0. } else { 0.8 }; p.u.pal = if sky == 2 { ed.fx_pal as f32 + 1. } else { 0. };
                // el cielo (se guarda: al mover un deslizador del look la foto de debajo es la misma)
                let mut donde: Option<[Tex; 3]> = None;
                if sky > 0 {
                    let (spp, pp) = p.lee(&anap, "anaP")?; let ck = sello((spp, ssub, aw, ah));
                    if p.l.cielo.as_ref().is_none_or(|c| c.0 != ck) {
                        let c = cielo::busca(&pp, aw, ah, &sub, false).map(|c: Cielo| { let igual = cielo::parecido(&pp, aw, ah, &c, &sub); let (w1, h1) = (aw as u32, ah as u32); let r4: Vec<f32> = c.reach.iter().flat_map(|v| [*v, 0., 0., 1.]).collect();
                            Hallado { horizonte: c.horizonte, igual, mapas: [g.sube_f(&c.loc, w1, h1), g.sube_f(&r4, w1, h1), g.sube_f(&c.luna, w1, h1)] } }); p.l.cielo = Some((ck, c)); }
                    if let Some(c) = p.l.cielo.as_ref().and_then(|c| c.1.clone()) {
                        for (i, t) in c.mapas.iter().enumerate() { p.fuera.insert(t.t.clone(), sello((ck, i))); }
                        p.u.sky_on = 1.; p.u.yh = c.horizonte; if mk.is_some() && ed.fx_sharp > 0. { p.u.hair = 1. - c.igual; } donde = Some(c.mapas);
                    }
                }
                let (loc, alc, lun) = match &donde { Some([a, b, c]) => (Some(a), Some(b), Some(c)), None => (None, None, None) };
                // la pared que se ve entre los pelos se quita de la máscara del sujeto
                let mut va = None; let mut mk = mk;
                if let (true, Some(m0)) = (p.u.hair > 0.01, mk.clone()) {
                    let (lejos, l2, junto) = (p.blur(&m0, 0.035 * fw, "hrF", false), p.blur(&m0, 0.07 * fw, "hrF2", false), p.blur(&m0, 0.010 * fw, "hrN", true)); let mut n = |t: &str| p.tex(t, ww, wh); let (like, wall, ed1, ta, tb, t1, t2, out, x) = (n("hrL"), n("hrW"), n("hrE"), n("hrA"), n("hrD"), n("hrB"), n("hrC"), n("hrO"), n("hrX"));
                    p.k("hairLike", &[Some(&fotow), loc, Some(&m0), Some(&lejos), Some(&like), Some(&wall), Some(&l2)], ww, wh)?; let ls = p.blur(&like, 0.004 * fw, "hrS", true); p.k("hairEdge", &[Some(&like), Some(&ls), Some(&ed1)], ww, wh)?; let bordes = p.blur(&ed1, 0.014 * fw, "hrG", true);
                    let z = ((sub.iter().filter(|v| **v > 0.5).count() as f32 / sub.len().max(1) as f32).sqrt() / 0.35).clamp(0.3, 1.); for (parte, t0, o) in [(0.02, &ta, &t1), (0.06, &tb, &t2)] { let r = impar(parte * fw * z); p.extremo(&wall, t0, r, false); p.extremo(t0, o, r, true); }
                    p.k("hairPut", &[Some(&m0), Some(&wall), Some(&t1), Some(&t2), Some(&junto), Some(&bordes), Some(&out), Some(&x), Some(&like)], ww, wh)?; mask = Some(out.clone()); mk = Some(out); va = Some(x);
                }
                p.k("fxPrep", &[Some(&work), Some(&lin0)], ww, wh)?; let mut n = |t: &str| p.tex(t, ww, wh); let (sky0, gg, sx, ee, cut, yp, er, op, mm) = (n("sky0"), n("G"), n("S"), n("E"), n("cut"), n("yp"), n("er"), n("open"), n("M"));
                p.k("impSky", &[Some(&fotow), loc, alc, Some(&sky0), va.as_ref()], ww, wh)?;
                // la luna, el sol y las estrellas se apartan del cielo que se va a pintar
                let mut sky1 = sky0.clone(); let (mut lej, mut s022, mut s006) = (None, None, None);
                if donde.is_some() {
                    let mut n = |t: &str| p.tex(t, ww, wh); let (l, lo, hi, sp, sm, fa) = (n("skL"), n("skE"), n("skO"), n("skP"), n("skM"), n("skF")); p.k("impBright", &[Some(&sky0), Some(&l)], ww, wh)?; let r = impar(0.012 * fw); p.extremo(&l, &lo, r, false); p.extremo(&lo, &hi, r, true);
                    p.k("impSpeck", &[Some(&l), Some(&hi), Some(&sp)], ww, wh)?; let (fuzz, near) = (p.blur(&sp, 0.02 * fw, "skN", false), p.blur(&sky0, 0.012 * fw, "skB", false)); p.k("impMoon", &[Some(&sky0), Some(&sp), Some(&fuzz), Some(&near), loc, lun, Some(&sm)], ww, wh)?; sky1 = sm;
                    let a = p.blur(&sky1, 0.012 * fw, "skA", false); p.k("impFar", &[Some(&sky1), Some(&a), Some(&fa)], ww, wh)?; lej = Some(fa); s022 = Some(p.blur(&sky1, 0.022 * fw, "s022", false)); s006 = Some(p.blur(&sky1, 0.006 * fw, "s006", false));
                }
                let skys = p.blur(&sky1, suavizada.max(0.0009) * fw, "sky", true); let s004 = p.blur(&sky1, suavizada.max(0.004) * fw, "s004", false);
                let (s012, s09, s12) = (p.blur(&skys, 0.012 * fw, "s012", false), p.blur(lej.as_ref().unwrap_or(&sky1), 0.09 * fw, "s09", false), p.blur(&sky1, 0.12 * fw, "s12", false)); p.k("impInk", &[Some(&lin0), Some(&skys), Some(&s004), Some(&s09), Some(&s12), Some(&sx), Some(&gg), lej.as_ref()], ww, wh)?;
                let pk = p.blur(&lin0, 0.0012 * fw, "pk", true); p.k("impPeakY", &[Some(&pk), Some(&yp)], ww, wh)?; let r = impar(0.03 * fw); p.extremo(&yp, &er, r, false); p.extremo(&er, &op, r, true);
                let wb = p.blur(&work, 0.004 * fw, "workB", false); p.k("impLights", &[Some(&pk), Some(&yp), Some(&op), Some(&wb), Some(&skys), Some(&s012), Some(&ee)], ww, wh)?;
                let (m32, avg) = (p.tex("mean32", 32, 32), p.tex("mean1", 1, 1)); p.escala(&ee, &m32); p.k("fxMean", &[Some(&m32), Some(&avg)], 1, 1)?;
                let mo = match sky { 1 => 0.02, 2 => 0.065, _ => 0.04 }; let mv = impar(mo * fw * bk).max(3); p.u.sweep = 0.5 * mo * bk; let gs = p.blur(&gg, 0.0016 * fw, "Gs", true); p.k("impCut", &[Some(&gs), mk.as_ref(), Some(&cut)], ww, wh)?;
                let moved = p.caja(&cut, mv, 1, "moved")?; let wide = p.blur(&cut, 0.05 * fw, "wide", false); let litm = p.caja(&ee, mv, 1, "litM")?; p.k("impMove", &[Some(&gs), Some(&moved), Some(&wide), Some(&ee), Some(&litm), Some(&avg), Some(&skys), mk.as_ref(), Some(&mm)], ww, wh)?;
                let own = if mk.is_some() { let o = p.tex("own0", ww, wh); p.k("impOwn", &[Some(&sx), mk.as_ref(), Some(&o)], ww, wh)?; Some(p.blur(&o, 0.008 * fw, "own", false)) } else { None }; let (h1, h2) = (p.blur(&mm, 0.006 * fw, "h1", false), p.blur(&mm, 0.022 * fw, "h2", false));
                p.k("impJoin", &[Some(&mm), Some(&sx), Some(&h1), Some(&h2), mk.as_ref(), Some(&gg), own.as_ref(), Some(&skys), s022.as_ref(), s006.as_ref()], ww, wh)?; p.k("impPaper", &[Some(&gg), Some(&t)], ww, wh)?;
            }
        }
        let u = p.u; g.envia(p.e); Ok(Hecho { u, res, work, mask, nz, ug: ug.map(|x| x.0.tex) })
    }

    /// Última pasada, al tamaño de salida (o un trozo): `orig` es la foto revelada sin el look, en ese mismo trozo.
    pub fn acaba(&self, g: &Gpu, e: &mut CommandEncoder, h: &Hecho, orig: &Tex, dst: &Tex, w: u32, hh: u32, tz: Trozo) -> R<()> {
        g.run(e, "fxFinal", &[Some(&h.res), Some(orig), Some(&h.nz), Some(dst), None, Some(&h.work), h.mask.as_ref(), h.ug.as_ref()], &[bytemuck::bytes_of(&h.u), bytemuck::bytes_of(&0f32)], w, hh, tz)
    }
}
