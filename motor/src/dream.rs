//! Desenfoques de las piezas de Dream, horneados a ≤ 1024 px (DreamBaker.swift): 0–2 desenfoque, 3 resplandor, 4 halación, 5 sangrado.
use crate::{edicion::Edicion, gpu::{Gpu, Tex, Trozo, R}};
use wgpu::*;

#[derive(Default)]
pub struct Horno { tex: Option<Tex>, pk: Option<Tex>, keys: [String; 6] }

impl Horno {
    pub fn hornea(&mut self, g: &Gpu, e: &Edicion, src: &Tex, fw: u32, fh: u32) -> R<Option<Tex>> {
        let p = |k| e.p(k) as f64; let (blur, glow, hal, bleed) = (p("dzBlur"), p("dzGlow"), p("dzHal"), p("dzBleed"));
        if blur <= 0. && glow <= 0. && hal <= 0. && bleed <= 0. { return Ok(None); }
        let long = fw.max(fh) as f64; let sc = (1024. / long).min(1.); let (w, h) = (((fw as f64 * sc).round() as u32).max(2), ((fh as f64 * sc).round() as u32).max(2));
        // (capa, clave, núcleo, radio, luces, solo luces, umbral)
        let mut jobs: Vec<(usize, String, i32, f64, f64, f64, f64)> = vec![];
        let md = if p("dzMode") < 0.5 { 1 } else { p("dzMode").round() as usize }; let kind = [0, 0, 4, 0, 3, 1, 2].get(md).copied().unwrap_or(0);
        if blur > 0. { let r = 0.10 * long * blur; for i in 0..3 { jobs.push((i, format!("b|{md}|{r:.2}|{:.3}|{:.3}|{i}", p("dzAngle"), p("dzBloom")), kind, r * (i + 1) as f64 / 3., p("dzBloom"), 0., 0.)); } }
        if glow > 0. { let s = p("dzGlowSize"); jobs.push((3, format!("g|{s:.3}"), 0, long * (0.015 + 0.08 * s), 0.35, 0., 0.)); }
        if hal > 0. { let (s, t) = (p("dzHalSize"), p("dzHalThr")); jobs.push((4, format!("h|{s:.3}|{t:.3}"), 0, long * (0.018 + 0.11 * s), 0.6, 1., t)); }
        if bleed > 0. { jobs.push((5, format!("c|{blur:.2}"), 0, long * (0.025 + 0.12 * blur), 0., 0., 0.)); }
        let mut enc = g.enc(); let k = src.w.max(src.h) as f64 / long; let a = p("dzAngle").to_radians();
        let par = |rad: f64, kind: i32, d: (f64, f64), bl: f64, pk: f64, thr: f64, sl: usize| [src.w as f32, src.h as f32, w as f32, h as f32, rad as f32, kind as f32, d.0 as f32, d.1 as f32, bl as f32, pk as f32, thr as f32, sl as f32];
        if self.tex.is_none() {
            let pk = g.tex_mips(w, h); let n0 = Tex { v: pk.t.create_view(&TextureViewDescriptor { mip_level_count: Some(1), ..Default::default() }), ..pk.clone() };
            g.run(&mut enc, "dreamPeak", &[Some(src), Some(&n0)], &[bytemuck::cast_slice(&par(0., 5, (1., 0.), 0., 0., 0., 0))], w, h, Trozo::default())?;
            g.mips(&mut enc, &pk); self.pk = Some(pk); self.tex = Some(g.tex_n(w, h, 6, 1, TextureFormat::Rgba16Float));
        }
        let (t, pk) = (self.tex.clone().unwrap(), self.pk.clone().unwrap());
        for (l, key, kind, rad, bl, peak, thr) in jobs { if self.keys[l] != key {
            g.run(&mut enc, "dreamBake", &[Some(src), Some(&pk), Some(&t)], &[bytemuck::cast_slice(&par(rad * k, kind, (a.cos(), a.sin()), bl, peak, thr, l))], w, h, Trozo::default())?; self.keys[l] = key; } }
        g.envia(enc); Ok(Some(t))
    }
}
