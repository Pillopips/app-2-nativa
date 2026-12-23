//! Grano medido en exportaciones de VSCO (Grain.swift): se genera una textura de 1024 px y se lee al revelar.
use crate::gpu::{Gpu, Tex, Trozo, R};

const T: u32 = 1024;
#[derive(Clone)]
pub struct Grano { pub tex: Tex, pub lod: f32, pub gain: f32 }
pub struct Horno { seed: u32, m_min: f64, key: String, out: Option<Tex>, sd: Vec<f32>, w0: Option<Tex> }

fn gk(s: f64, r: i32) -> Vec<f64> { let a: Vec<f64> = (-r..=r).map(|k| (-(k * k) as f64 / (2. * s * s)).exp()).collect(); let t: f64 = a.iter().sum(); a.iter().map(|v| v / t).collect() }
fn gdot(a: &[f64], b: &[f64]) -> f64 { let (ra, rb) = ((a.len() / 2) as i32, (b.len() / 2) as i32); let r = ra.min(rb); (-r..=r).map(|k| a[(k + ra) as usize] * b[(k + rb) as usize]).sum() }

impl Horno {
    pub fn nuevo(seed: u32, m_min: f64) -> Self { Horno { seed, m_min, key: String::new(), out: None, sd: vec![1.; 12], w0: None } }

    fn tabla_sd(s1x: f64, s2x: f64, s1y: f64, s2y: f64, w2: f64, sc: f64, wc: f64) -> Vec<f32> {
        let rc = |a: f64, b: f64, d: f64| { let v = a * a + b * b; (-d * d / (2. * v)).exp() / (2. * std::f64::consts::PI * v).sqrt() };
        let blk = |a: f64, b: f64, n: i32| n as f64 * rc(a, b, 0.) + (1..n).map(|d| 2. * (n - d) as f64 * rc(a, b, d as f64)).sum::<f64>();
        let (sx, sy) = ([s1x, s2x], [s1y, s2y]); let cs = [(0, 0, 1.), (1, 1, w2 * w2), (0, 1, w2), (1, 0, w2)];
        let den: f64 = cs.iter().map(|&(p, q, c)| c * rc(sx[p], sx[q], 0.) * rc(sy[p], sy[q], 0.)).sum(); let dc = rc(sc, sc, 0.).powi(2);
        (0..12).map(|k| { let n = 1i32 << k; let n4 = (n as f64).powi(4);
            let mut v = cs.iter().map(|&(p, q, c)| c * blk(sx[p], sx[q], n) * blk(sy[p], sy[q], n)).sum::<f64>() / n4 / den;
            if wc > 0.001 { v = (v + wc * wc * blk(sc, sc, n).powi(2) / n4 / dc) / (1. + wc * wc); } v.sqrt() as f32 }).collect()
    }

    /// `long` = lado largo de la foto que sale; `escala` = tamaño de la vista / tamaño de la foto.
    #[allow(clippy::too_many_arguments)]
    pub fn hornea(&mut self, g: &Gpu, size: f32, rough: f32, soft: f32, clump: f32, outl: f32, long: f32, escala: f64) -> R<Grano> {
        let sg = 2.3e-4 * long as f64 * size as f64 * (1.45 - 0.9 * rough as f64) * (0.85 + 0.5 * soft as f64);
        let m = (sg / (2.3e-4 * 4032.)).max(self.m_min).min(12.); let (wc, ou) = (clump as f64 * 0.9, outl as f64);
        let key = format!("{m:.3}|{wc:.3}|{ou:.3}");
        if self.out.is_none() || key != self.key {
            let (s1, s2, w2, qy, platy) = (0.853 * m, 2.308 * m, -0.343, 0.915, 0.015); let (s1y, s2y, sc) = (s1 * qy, s2 * qy, 3.8 * m);
            let rf = |s: f64| ((3.6 * s).ceil() as i32).clamp(1, 110); let mut e = g.enc(); let z = Trozo::default();
            let ruido = |e: &mut _, s: u32| -> R<Tex> { let t = g.tex(T, T); g.run(e, "grainNoise", &[Some(&t)], &[bytemuck::bytes_of(&s)], T, T, z)?; Ok(t) };
            let blur = |e: &mut _, a: &Tex, d: (i32, i32), s: f64, r: i32, k: f64| -> R<Tex> {
                let t = g.tex(T, T); let p = [T, d.0 as u32, d.1 as u32, r as u32, (s as f32).to_bits(), (k as f32).to_bits(), 0, 0];
                g.run(e, "grainBlur", &[Some(a), Some(&t)], &[bytemuck::cast_slice(&p)], T, T, z)?; Ok(t) };
            if self.w0.is_none() { self.w0 = Some(ruido(&mut e, self.seed)?); }
            let w0 = self.w0.clone().unwrap();
            let (a1, a2, b1, b2) = (gk(s1, rf(s1)), gk(s2, rf(s2)), gk(s1y, rf(s1y)), gk(s2y, rf(s2y)));
            let n = gdot(&a1, &a1) * gdot(&b1, &b1) + 2. * w2 * gdot(&a1, &a2) * gdot(&b1, &b2) + w2 * w2 * gdot(&a2, &a2) * gdot(&b2, &b2);
            let (h1, h2) = (blur(&mut e, &w0, (1, 0), s1, rf(s1), 1.)?, blur(&mut e, &w0, (1, 0), s2, rf(s2), 1.)?);
            let cl = if wc > 0.001 { let ac = gk(sc, rf(sc)); let w1 = ruido(&mut e, self.seed.wrapping_add(1))?; let t = blur(&mut e, &w1, (1, 0), sc, rf(sc), 1.)?; Some(blur(&mut e, &t, (0, 1), sc, rf(sc), 1. / gdot(&ac, &ac))?) } else { None };
            let pl = platy * (1. - (ou * 2.).min(1.)); let out = g.tex_mips(T, T); let mut p = [0u32; 16];
            p[0] = T; p[1] = rf(s1y) as u32; p[2] = rf(s2y) as u32;
            for (i, v) in [s1y, s2y, w2, 1. / n.sqrt(), if wc > 0.001 { wc } else { 0. }, 1. / (1. + wc * wc).sqrt(), ou, 1. / (1. + ou * ou * 0.375).sqrt(), pl, 1. / (1. - 6. * pl + 15. * pl * pl).sqrt()].iter().enumerate() { p[4 + i] = (*v as f32).to_bits(); }
            let nivel0 = Tex { v: out.t.create_view(&wgpu::TextureViewDescriptor { mip_level_count: Some(1), ..Default::default() }), ..out.clone() };
            g.run(&mut e, "grainFinal", &[Some(&h1), Some(&h2), Some(cl.as_ref().unwrap_or(&h1)), Some(&nivel0)], &[bytemuck::cast_slice(&p)], T, T, z)?;
            g.mips(&mut e, &out); g.envia(e);
            self.sd = Self::tabla_sd(s1, s2, s1y, s2y, w2, sc, wc); self.out = Some(out); self.key = key;
        }
        let lf = (1. / escala).max(1.).log2().min(10.); let k = lf.floor() as usize; let fr = (lf - k as f64) as f32;
        let sd = self.sd[k] * (1. - fr) + self.sd[(k + 1).min(11)] * fr;
        Ok(Grano { tex: self.out.clone().unwrap(), lod: k as f32, gain: (sd / self.sd[k] * (0.4 / sd).max(1.)).min(4.) })
    }
}
