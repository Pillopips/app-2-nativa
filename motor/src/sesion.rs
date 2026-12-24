//! Una foto abierta: copia reducida para la vista previa, desenfoque para los efectos, y la exportación a tamaño completo por trozos.
use crate::{datos::datos, dream, edicion::{con_marco, lienzo, Edicion, Tope}, foto::{self, Foto}, gpu::{gpu, Gpu, Tex, Trozo, R}, grano::{self, Grano}, looks::{Hecho, Looks, Ruidos, Sitio, Tipo}, luna::{self, Luna}, polvo, red::{self, Carrera, Red}};
use std::{sync::Arc, time::{Duration, Instant}};

pub struct Sesion {
    g: &'static Gpu, pub w: u32, pub h: u32, pub p3: bool, datos_foto: std::sync::Arc<Vec<u8>>, proxy: Tex, media: Option<Tex>, blur: Tex, mini: Option<Tex>, stats: [f32; 4], piel: f32,
    luts: Vec<(String, Tex, Arc<Vec<u8>>)>, luna: Option<Option<Luna>>, senalada: Option<([f32; 2], Option<Luna>)>, ajustes_luna: Vec<(String, luna::Ajuste)>, persona: Option<Option<Tex>>, ocupa: f32, grano: grano::Horno, dz_grano: grano::Horno, dream: dream::Horno, dream_mini: dream::Horno, looks: Looks, looks_media: Looks, looks_mini: Looks, ruidos: Ruidos, salidas: Vec<(bool, Tex)>, carrera: Option<(Red, Vec<f32>, Carrera)>, polvo: Option<(i64, Tex)>, pub reducida: bool,
}
/// Qué se está haciendo: la vista previa, la vista a la mitad (mientras se mueve un control) o una miniatura.
#[derive(Clone, Copy, PartialEq)]
enum Modo { Vista, Rapida, Mini }
/// Dónde cae la salida dentro de la foto (Placement).
#[derive(Clone, Copy)]
struct Lugar { w: u32, h: u32, cw: u32, ch: u32, reflong: f32, m: [f32; 4], ox: f32, oy: f32 }
struct Extra<'a> { lut: Option<&'a Tex>, grano: Option<Grano>, dz: Option<Tex>, dzg: Option<Grano>, polvo: Option<Tex>, marco: bool, borde: bool, vivos: bool, luna: [f32; 12] }

fn paso(a: f64, b: f64, x: f64) -> f64 { let t = ((x - a) / (b - a)).clamp(0., 1.); t * t * (3. - 2. * t) }

/// Media, negro, blanco y color de la foto; y cuánta piel hay (ImageStats y SkinStats).
fn estadisticas(px: &[u8]) -> ([f32; 4], f32) {
    let n = px.len() / 4; let mut hist = [0usize; 256]; let (mut sum, mut chr, mut piel) = (0f32, 0f32, 0f64);
    for c in px.chunks_exact(4) {
        let (r, g, b) = (c[0] as f32 / 255., c[1] as f32 / 255., c[2] as f32 / 255.); let l = 0.2126 * r + 0.7152 * g + 0.0722 * b; sum += l; hist[((l * 255.).round() as usize).min(255)] += 1;
        chr += ((r - l).powi(2) + (g - l).powi(2) + (b - l).powi(2)).sqrt();
        let (r, g, b) = (r as f64, g as f64, b as f64); let y = 0.299 * r + 0.587 * g + 0.114 * b; let (qx, qy) = (((b - y) * 0.564 + 0.095) / 0.066, ((r - y) * 0.713 - 0.095) / 0.062); let e = 1. - paso(0.75, 1.25, (qx * qx + qy * qy).sqrt()); if e <= 0. { continue; }
        let (mx, mn) = (r.max(g).max(b), r.min(g).min(b)); let sat = (mx - mn) / mx.max(1e-3); let hr = (g - b) / (r - b).max(1e-3);
        piel += e * paso(0.14, 0.26, sat) * (1. - paso(0.52, 0.70, sat)) * paso(0.10, 0.20, hr) * (1. - paso(0.52, 0.66, hr)) * paso(0.07, 0.20, y) * (1. - paso(0.93, 1., y)) * paso(-0.01, 0.03, r - g) * paso(-0.01, 0.04, g - b);
    }
    let pct = |q: f32| { let mut a = 0; for (i, h) in hist.iter().enumerate() { a += h; if a as f32 >= q * n as f32 { return i as f32 / 255.; } } 1. };
    ([sum / n as f32, pct(0.02), pct(0.98), chr / n as f32], paso(0.002, 0.012, piel / n as f64) as f32)
}

impl Sesion {
    /// `lado` = lado largo de la vista previa (según la pantalla).
    pub fn abre(bytes: Vec<u8>, lado: u32) -> R<Sesion> { let f = foto::abre(&bytes)?; Self::de_foto(f, std::sync::Arc::new(bytes), lado) }

    fn de_foto(f: Foto, bytes: std::sync::Arc<Vec<u8>>, lado: u32) -> R<Sesion> {
        let g = gpu()?; let (f, reducida) = foto::cabe(f, g.max_tex); let long = f.w.max(f.h) as f32;
        let tam = |m: f32| { let k = (m / long).min(1.); (((f.w as f32 * k).round() as u32).max(1), ((f.h as f32 * k).round() as u32).max(1)) };
        let full = g.sube8(&f.px, f.w, f.h); let mut e = g.enc(); let (pw, ph) = tam(lado as f32); let proxy = g.tex(pw, ph); g.escala(&mut e, &full, &proxy, true, f.p3);
        g.envia(e); drop(full); let mut e = g.enc(); let (bw, bh) = tam(1024.); let base = g.tex(bw, bh); g.escala(&mut e, &proxy, &base, true, false); let blur = g.tex_mips(bw, bh); g.copia(&mut e, &base, &blur); g.mips(&mut e, &blur);
        let (sw, sh) = tam(96.); let s = g.tex(sw, sh); g.escala(&mut e, &proxy, &s, true, false); let (stats, piel) = g.lee8(e, &s, sw, sh, false, estadisticas)?;
        Ok(Sesion { g, w: f.w, h: f.h, p3: f.p3, datos_foto: bytes, proxy, media: None, blur, mini: None, stats, piel, luts: vec![], luna: None, senalada: None, ajustes_luna: vec![], persona: None, ocupa: 0., grano: grano::Horno::nuevo(1, 0.45), dz_grano: grano::Horno::nuevo(7, 0.12), dream: Default::default(), dream_mini: Default::default(), looks: Default::default(), looks_media: Default::default(), looks_mini: Default::default(), ruidos: Default::default(), salidas: vec![], carrera: None, polvo: None, reducida })
    }

    /// La tabla del filtro: en la gráfica y en números (los usa la cuenta de la luna).
    fn lut(&mut self, e: &Edicion) -> R<Option<(Tex, Arc<Vec<u8>>)>> {
        let Some(id) = e.filtro.as_deref() else { return Ok(None) }; let k = format!("{id}|{:.1}|{:.1}", e.car, e.cal); if let Some(t) = self.luts.iter().find(|x| x.0 == k) { return Ok(Some((t.1.clone(), t.2.clone()))); }
        let Some(tabla) = datos().tabla(id, e.car, e.cal) else { return Ok(None) }; let (t, n) = (self.g.tabla(&tabla), Arc::new(tabla));
        if self.luts.len() > 11 { self.luts.remove(0); } self.luts.push((k, t.clone(), n.clone())); Ok(Some((t, n)))
    }
    /// Mira la foto en pequeño, en 8 bits.
    fn mira_foto<T>(&self, lado: u32, f: impl FnOnce(&[u8], usize, usize) -> T) -> R<T> {
        let k = (lado.min(self.proxy.w.max(self.proxy.h)) as f32 / self.w.max(self.h) as f32).min(1.); let (w, h) = (((self.w as f32 * k).round() as u32).max(1), ((self.h as f32 * k).round() as u32).max(1));
        let t = self.g.tex(w, h); let mut e = self.g.enc(); self.g.escala(&mut e, &self.proxy, &t, true, false); self.g.lee8(e, &t, w, h, false, |p| f(p, w as usize, h as usize))
    }
    /// La luna que encuentra la app (si hay): se busca una vez por foto, cuando hace falta.
    pub fn la_luna(&mut self) -> R<Option<Luna>> { if self.luna.is_none() { self.luna = Some(self.mira_foto(luna::LADO, luna::busca)?); } Ok(self.luna.flatten()) }
    /// La luna de esta edición: la que ha señalado el usuario o, si no ha señalado ninguna, la que encuentra la app.
    pub fn luna_de(&mut self, e: &Edicion) -> R<Option<Luna>> {
        let Some(en) = e.luna_en else { return self.la_luna() }; if let Some((a, l)) = &self.senalada { if *a == en { return Ok(*l); } }
        let l = self.mira_foto(luna::LADO_TOCA, |p, w, h| luna::toca(p, w, h, en[0], en[1]))?; self.senalada = Some((en, l)); self.ajustes_luna.clear(); Ok(l)
    }
    /// La que hay donde se toca. Si es la misma que ya veía la app, no hace falta apuntar el sitio.
    pub fn toca_luna(&mut self, x: f32, y: f32) -> R<Option<(Luna, Option<[f32; 2]>)>> {
        let en = [x, y].map(|v| (v * 10_000.).round() / 10_000.); let largo = self.w.max(self.h) as f32;
        if let Some(l) = self.la_luna()? { if ((l.x - en[0]) * self.w as f32).hypot((l.y - en[1]) * self.h as f32) < 1.25 * l.r * largo { return Ok(Some((l, None))); } }
        Ok(self.luna_de(&Edicion { luna_en: Some(en), ..Default::default() })?.map(|l| (l, Some(en))))
    }
    /// Los números de la luna para el sombreador (ceros si no hay luna o si el control está a 0). `tabla` = la del filtro de VSCO, si lleva.
    fn numeros_luna(&mut self, e: &Edicion, tabla: Option<&[u8]>) -> R<[f32; 12]> {
        let valor = e.valor_luna(); if valor <= 0. { return Ok([0.; 12]); } let Some(l) = self.luna_de(e)? else { return Ok([0.; 12]) };
        let mezcla = e.fuerza.clamp(0., 1.); let tabla = tabla.filter(|_| mezcla > 0.); let k = format!("{:?}|{:?}", e.luna_en, tabla.map(|_| (&e.filtro, (mezcla * 120.).round(), (e.car * 10.).round(), (e.cal * 10.).round())));
        let a = match self.ajustes_luna.iter().find(|x| x.0 == k) { Some(x) => x.1, None => { let a = l.ajusta(tabla, mezcla); if self.ajustes_luna.len() > 300 { self.ajustes_luna.clear(); } self.ajustes_luna.push((k, a)); a } };
        Ok(l.numeros(a, valor, tabla, mezcla))
    }
    /// Máscara del sujeto (una vez por foto): las personas y, si no hay, un objeto o un animal que destaque sin dudas. En una calle o un paisaje, nada.
    pub fn sujeto(&mut self) -> R<Option<Tex>> { while self.persona.is_none() { self.busca_sujeto(usize::MAX / 2)?; } Ok(self.persona.clone().flatten()) }
    /// La va buscando por adelantado, un trocito cada vez. Devuelve si queda algo por hacer.
    pub fn adelanta(&mut self) -> R<bool> {
        if self.persona.is_some() || self.g.info.device_type == wgpu::DeviceType::Cpu { return Ok(false); }
        let t = Instant::now(); while self.persona.is_none() && t.elapsed() < Duration::from_millis(24) { self.busca_sujeto(1)?; self.g.espera(); } Ok(self.persona.is_none())
    }
    fn busca_sujeto(&mut self, pasos: usize) -> R<()> {
        let n = red::LADO as u32; let Some((red, _, c)) = &mut self.carrera else {
            let t = self.g.tex(n, n); let mut e = self.g.enc(); self.g.escala(&mut e, &self.proxy, &t, true, false); let px = self.g.lee_f(e, &t)?; let rgb: Vec<f32> = px.chunks_exact(4).flat_map(|c| [c[0], c[1], c[2]].map(|v| v.clamp(0., 1.))).collect();
            let c = Carrera::nueva(self.g, Red::Personas, &rgb)?; self.carrera = Some((Red::Personas, rgb, c)); return Ok(()) };
        let red = *red; if c.sigue(self.g, pasos)? { return Ok(()); }
        // cuánto ocupa y cuánto duda (lo que no es ni 0 ni 1)
        let mide = |m: &[f32]| { let k = m.len() as f32; (m.iter().filter(|v| **v > 0.5).count() as f32 / k, m.iter().map(|v| 4. * v * (1. - v)).sum::<f32>() / m.iter().sum::<f32>().max(1e-3)) };
        let (_, rgb, c) = self.carrera.take().unwrap(); let m = c.acaba(self.g)?; let (a, d) = mide(&m);
        let vale = if red == Red::Personas { a > 0.0008 && (d < 0.40 || (a < 0.008 && d < 0.55)) } else { a > 0.003 && d < 0.30 };
        if !vale && red == Red::Personas { let c = Carrera::nueva(self.g, Red::Objetos, &rgb)?; self.carrera = Some((Red::Objetos, rgb, c)); return Ok(()); }
        self.ocupa = if vale { a } else { 0. }; self.persona = Some(vale.then(|| self.g.sube_f(&m.iter().flat_map(|v| [*v, 0., 0., 1.]).collect::<Vec<_>>(), n, n))); Ok(())
    }
    /// Una textura para el resultado, que se aprovecha de una vista a la siguiente. `pre` = la de antes del look.
    fn salida(&mut self, pre: bool, w: u32, h: u32) -> Tex {
        if let Some(i) = self.salidas.iter().position(|s| s.0 == pre && s.1.w == w && s.1.h == h) { let s = self.salidas.remove(i); self.salidas.push(s.clone()); return s.1; }
        let t = self.g.tex(w, h); if self.salidas.len() > 5 { self.salidas.remove(0); } self.salidas.push((pre, t.clone())); t
    }
    pub fn sujeto_ocupa(&self) -> f32 { self.ocupa }
    fn largo_recorte(&self, e: &Edicion) -> f32 { let r = e.geo.recorte(self.w as f32, self.h as f32, false); r.0.max(r.1).max(1.) }
    fn lugar(&self, e: &Edicion, sc: f32, todo: bool, marco: bool) -> Lugar {
        let r = e.geo.recorte(self.w as f32, self.h as f32, todo); let (w, h) = (((r.0 * sc).round() as u32).max(1), ((r.1 * sc).round() as u32).max(1)); let (cw, ch) = lienzo(e, w, h, marco && !todo);
        Lugar { w, h, cw, ch, reflong: self.largo_recorte(e), m: e.geo.matriz(), ox: r.2 * sc, oy: r.3 * sc }
    }
    fn pon_grano(&mut self, e: &Edicion, esc: f64) -> R<Option<Grano>> {
        if e.p("grain") <= 0. { return Ok(None); } let l = self.largo_recorte(e);
        self.grano.hornea(self.g, e.p("grainSize"), e.p("grainRough"), e.p("grainSoft"), e.p("grainClump"), e.p("grainOutlier"), l, esc).map(Some)
    }
    fn extra(&mut self, e: &Edicion, esc: f64, mini: bool, marco: bool) -> R<Extra<'static>> {
        let blur = self.blur.clone(); let dz = if mini { &mut self.dream_mini } else { &mut self.dream }.hornea(self.g, e, &blur, self.w, self.h)?;
        let dzg = if e.p("dzGrain") > 0. { let m = e.p("dzGrainMode"); let gm = if m < 0.5 { 2 } else { m.round() as i32 }; let k = match gm { 3 => 1.1, 1 => 0.9, _ => 1. }; let l = self.largo_recorte(e); Some(self.dz_grano.hornea(self.g, e.p("dzGrainSize") * k * 3.06, 0.75, 0., 0., 0., l, esc)?) } else { None };
        let polvo = if e.p("dust") > 0. { let s = e.p("dustSeed") as i64; if self.polvo.as_ref().map(|p| p.0) != Some(s) {
            let mut a = polvo::mapa(s); let mut n = polvo::LADO as u32; let t = self.g.tex_n(n, n, 1, 8, wgpu::TextureFormat::Rgba8Unorm);
            for l in 0..8 { self.g.q.write_texture(wgpu::TexelCopyTextureInfo { mip_level: l, ..t.t.as_image_copy() }, &a, wgpu::TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(n * 4), rows_per_image: None }, wgpu::Extent3d { width: n, height: n, depth_or_array_layers: 1 });
                let (o, m) = (n as usize, n as usize / 2); let mut b = vec![0u8; m * m * 4]; for y in 0..m { for x in 0..m { for c in 0..4 { let i = |dx: usize, dy: usize| a[((y * 2 + dy) * o + x * 2 + dx) * 4 + c] as u32; b[(y * m + x) * 4 + c] = ((i(0, 0) + i(1, 0) + i(0, 1) + i(1, 1) + 2) / 4) as u8; } } } a = b; n /= 2; }
            self.polvo = Some((s, t)); } self.polvo.as_ref().map(|p| p.1.clone()) } else { None };
        Ok(Extra { lut: None, grano: None, dz, dzg, polvo, marco, borde: false, vivos: false, luna: [0.; 12] })
    }

    /// El revelado (ImageEngine.run) de un trozo de la salida.
    #[allow(clippy::too_many_arguments)]
    fn revela(&self, enc: &mut wgpu::CommandEncoder, src: &Tex, e: &Edicion, tope: Tope, l: Lugar, x: &Extra, dst: &Tex, tz: Trozo) -> R<()> {
        let (sl, full) = (src.w.max(src.h) as f32, self.w.max(self.h) as f32); let b = |v: bool| v as i32 as f32; let curvas = e.tabla_curvas(); let s = self.stats;
        let (gl, gg) = x.grano.as_ref().map_or((0., 1.), |g| (g.lod, g.gain)); let (dl, dg) = x.dzg.as_ref().map_or((0., 1.), |g| (g.lod, g.gain));
        let mut ex = [0f32; 60]; ex[48..].copy_from_slice(&x.luna); ex[..48].copy_from_slice(&[if x.lut.is_some() { e.fuerza } else { 0. }, tope.0, tope.1, tope.2, s[0], s[1], s[2], s[3], b(e.hsl()), 0., 1., 1., b(curvas.is_some()), (sl / self.blur.w.max(self.blur.h) as f32).log2(), gl, gg, full / sl, l.reflong,
            l.w as f32, l.h as f32, l.m[0], l.m[1], l.m[2], l.m[3], l.ox, l.oy, self.piel, dl, dg, (polvo::LADO as f32 / l.w.max(l.h) as f32).log2().max(0.), if x.marco { l.cw as f32 } else { 0. }, if x.marco { l.ch as f32 } else { 0. },
            1., 1., 1., b(x.marco), b(x.marco && x.borde), 1., 0.6, 0.15, b(x.dz.is_some()), 0., 0., 0., b(x.vivos), 0., 0., 0.]);
        let id: Vec<f32>; let cv = match &curvas { Some(c) => c, None => { id = (0..768).map(|i| (i % 256) as f32 / 255.).collect(); &id } }; let ly = [0f32; 68]; let hb = datos().hdr_base(e.filtro.as_deref());
        let mut t: [Option<&Tex>; 17] = [None; 17]; t[0] = Some(src); t[1] = Some(&self.blur); t[2] = x.lut; t[3] = Some(dst); t[6] = x.grano.as_ref().map(|g| &g.tex); t[7] = x.polvo.as_ref(); t[8] = x.dzg.as_ref().map(|g| &g.tex); t[9] = x.dz.as_ref();
        // el revelado más ligero que sirva para esta edición: ver LIGEROS en traductor/metal2glsl.py
        let basico = !x.marco && x.dz.is_none() && ["aberration", "dzAberr", "glow", "halation", "dream", "flash", "leak", "dust", "dzGrain"].iter().all(|k| e.p(k) <= 0.);
        self.g.run(enc, if basico { "developB" } else { "developM" }, &t, &[bytemuck::cast_slice(&e.v), bytemuck::cast_slice(&ex), bytemuck::cast_slice(cv), bytemuck::cast_slice(&ly), bytemuck::cast_slice(&hb)], dst.w.min(tz.w - tz.x), dst.h.min(tz.h - tz.y), tz)
    }

    fn look(&mut self, tipo: Tipo, src: &Tex, e: &Edicion, tope: Tope, esc: f32, modo: Modo, w: u32, h: u32, esc_sal: f64, marco: bool) -> R<(Hecho, Tex)> {
        let mini = modo == Modo::Mini;
        let mut sg = e.clone(); sg.pon("grain", 0.); let l = self.lugar(e, esc, false, marco); let mut x = self.extra(&sg, esc as f64, mini, marco && con_marco(e))?; x.borde = false; x.luna = self.numeros_luna(e, None)?;
        let pre = self.salida(true, l.cw, l.ch); let mut enc = self.g.enc(); self.revela(&mut enc, src, &sg, tope, l, &x, &pre, Trozo { x: 0, y: 0, w: l.cw, h: l.ch, p3: false })?; self.g.envia(enc);
        let ug = self.pon_grano(e, esc_sal)?.map(|g| (g, (1. / esc_sal) as f32, (self.largo_recorte(e) / 4032.).powf(-0.33).clamp(0.5, 2.5)));
        let suav = if e.p("dzBlur") > 0. { let r = e.geo.recorte(self.w as f32, self.h as f32, false); (0.045 * e.p("dzBlur") * self.w.max(self.h) as f32 / r.0.max(1.)).min(0.08) } else { 0. };
        let s = Sitio { out: [l.w as f32, l.h as f32], off: [l.ox, l.oy], src: [src.w as f32, src.h as f32], m: l.m, marco: marco && con_marco(e) };
        // en una gráfica simulada las miniaturas no esperan a buscar al sujeto
        let falta = !matches!(tipo, Tipo::Dream | Tipo::Dream2) || e.fx_sil > 0. || e.fx_sharp > 0.; let pm = if !falta { None } else if mini && self.g.info.device_type == wgpu::DeviceType::Cpu { self.persona.clone().flatten() } else { self.sujeto()? };
        let lk = match modo { Modo::Mini => &mut self.looks_mini, Modo::Rapida => &mut self.looks_media, _ => &mut self.looks }; Ok((lk.prepara(self.g, &mut self.ruidos, tipo, e, &pre, src, pm.as_ref(), suav, s, w, h, ug)?, pre))
    }

    fn pinta(&mut self, src: Tex, e0: &Edicion, todo: bool, marco: bool, modo: Modo) -> R<(wgpu::CommandEncoder, Tex)> {
        let mini = modo == Modo::Mini;
        let (e, tope) = e0.efectiva(); let esc = src.w as f32 / self.w as f32; let l = self.lugar(&e, esc, todo, marco); let dst = self.salida(false, l.cw, l.ch); let tz = Trozo { x: 0, y: 0, w: l.cw, h: l.ch, p3: false };
        if let Some(t) = Tipo::de(e.filtro.as_deref()) {
            if !todo { let (hecho, pre) = self.look(t, &src, &e, tope, esc, modo, l.cw, l.ch, esc as f64, marco)?; let mut enc = self.g.enc(); self.looks.acaba(self.g, &mut enc, &hecho, &pre, &dst, l.cw, l.ch, tz)?; return Ok((enc, dst)); }
        }
        let lut = self.lut(&e)?; let mut x = self.extra(&e, esc as f64, mini, marco && !todo && con_marco(&e))?; x.luna = self.numeros_luna(&e, lut.as_ref().map(|l| &l.1[..]))?; if let Some((t, _)) = &lut { x.lut = Some(t); } x.borde = true; x.grano = self.pon_grano(&e, esc as f64)?; x.vivos = self.p3;
        let mut enc = self.g.enc(); self.revela(&mut enc, &src, &e, tope, l, &x, &dst, tz)?; Ok((enc, dst))
    }

    /// Vista previa: llama a `f` con los píxeles RGBA de 8 bits, el ancho y el alto. `todo` = foto entera, sin recortar (pantalla de recorte).
    /// `rapida` = a la mitad de tamaño, para mientras se mueve un control en un aparato lento.
    pub fn vista<T>(&mut self, e: &Edicion, todo: bool, rapida: bool, f: impl FnOnce(&[u8], u32, u32) -> T) -> R<T> {
        let (src, modo) = if rapida { (self.la_media(), Modo::Rapida) } else { (self.proxy.clone(), Modo::Vista) };
        let (enc, t) = self.pinta(src, e, todo, true, modo)?; self.g.lee8(enc, &t, t.w, t.h, false, |p| f(p, t.w, t.h))
    }
    fn la_media(&mut self) -> Tex {
        if let Some(t) = &self.media { return t.clone(); } let t = self.g.tex(self.proxy.w.div_ceil(2), self.proxy.h.div_ceil(2)); let mut e = self.g.enc(); self.g.escala(&mut e, &self.proxy, &t, true, false); self.g.envia(e); self.media = Some(t.clone()); t
    }
    /// En qué se va el tiempo de una vista previa (en este aparato), con la media de varias.
    pub fn desglose(&mut self, e: &Edicion) -> R<String> {
        let mut v: Vec<[f64; 5]> = vec![]; let ms = |a: Instant, b: Instant| (b - a).as_secs_f64() * 1000.; let mut destino = vec![0u8; 64 << 20]; let mut mb = 0.;
        for _ in 0..7 {
            let t0 = Instant::now(); let (enc, t) = self.pinta(self.proxy.clone(), e, false, true, Modo::Vista)?; let t1 = Instant::now(); self.g.envia(enc); self.g.espera(); let t2 = Instant::now(); let mut t3 = t2;
            self.g.lee8(self.g.enc(), &t, t.w, t.h, false, |p| { t3 = Instant::now(); mb = p.len() as f64 / 1048576.; let n = p.len().min(destino.len()); destino[..n].copy_from_slice(&p[..n]); })?; let t4 = Instant::now();
            v.push([ms(t0, t1), ms(t1, t2), ms(t2, t3), ms(t3, t4), ms(t0, t4)]);
        }
        let m = |i: usize| { let mut a: Vec<f64> = v.iter().skip(1).map(|x| x[i]).collect(); a.sort_by(f64::total_cmp); a[a.len() / 2] }; let c = |x: f64| format!("{x:.1}").replace('.', ",");
        Ok(format!("En qué se va: preparar {} ms, revelar {} ms, pasar a 8 bits {} ms, traerla {} ms ({:.0} MB/s, memoria {}); en total {} ms", c(m(0)), c(m(1)), c(m(2)), c(m(3)), mb / (m(3) / 1000.).max(1e-6), self.g.lectura, c(m(4))))
    }
    /// Miniatura de un filtro o look sobre esta foto (200 px).
    pub fn miniatura<T>(&mut self, filtro: Option<&str>, f: impl FnOnce(&[u8], u32, u32) -> T) -> R<T> {
        if self.mini.is_none() { let k = (200. / self.w.max(self.h) as f32).min(1.); let t = self.g.tex(((self.w as f32 * k).round() as u32).max(1), ((self.h as f32 * k).round() as u32).max(1)); let mut e = self.g.enc(); self.g.escala(&mut e, &self.proxy, &t, true, false); self.g.envia(e); self.mini = Some(t); }
        let mut e = Edicion { filtro: filtro.map(|s| s.to_string()), ..Default::default() }; e.f_grain = 0.; e.fx_grain = 0.; let t = self.mini.clone().unwrap(); let (enc, t) = self.pinta(t, &e, false, false, Modo::Mini)?; self.g.lee8(enc, &t, t.w, t.h, false, |p| f(p, t.w, t.h))
    }

    /// La foto a tamaño completo, en RGB de 8 bits, calculada por trozos.
    pub fn completa(&mut self, e0: &Edicion) -> R<(Vec<u8>, u32, u32)> {
        let f = foto::cabe(foto::abre(&self.datos_foto)?, self.g.max_tex).0; let src = self.g.sube8(&f.px, f.w, f.h); drop(f);
        let (e, tope) = e0.efectiva(); let l = self.lugar(&e, 1., false, true); let (w, h) = (l.cw, l.ch); let tipo = Tipo::de(e.filtro.as_deref()); let marco = con_marco(&e);
        let hecho = match tipo { Some(t) => { let p = self.proxy.clone(); let esc = p.w as f32 / self.w as f32; Some(self.look(t, &p, &e, tope, esc, Modo::Vista, w, h, 1., true)?.0) } None => None };
        let mut er = e.clone(); if tipo.is_some() { er.pon("grain", 0.); } let lut = self.lut(&e)?; let mut x = self.extra(&er, 1., false, marco)?; x.luna = self.numeros_luna(&er, lut.as_ref().map(|l| &l.1[..]))?; if let Some((t, _)) = &lut { x.lut = Some(t); } x.vivos = self.p3 && tipo.is_none(); x.grano = self.pon_grano(&er, 1.)?;
        const P: u32 = 2048; let (tw, th) = (P.min(w), P.min(h)); let a = self.g.tex(tw, th); let b = hecho.as_ref().map(|_| self.g.tex(tw, th)); let mut out = vec![0u8; w as usize * h as usize * 3];
        for y in (0..h).step_by(P as usize) { for xx in (0..w).step_by(P as usize) {
            let (cw, ch) = (P.min(w - xx), P.min(h - y)); let tz = Trozo { x: xx, y, w, h, p3: self.p3 }; let mut enc = self.g.enc(); self.revela(&mut enc, &src, &er, tope, l, &x, &a, tz)?; let mut t = &a;
            if let (Some(k), Some(b)) = (&hecho, &b) { self.looks.acaba(self.g, &mut enc, k, &a, b, cw, ch, tz)?; t = b; }
            self.g.lee8(enc, t, cw, ch, self.p3, |p| for (j, r) in p.chunks_exact(cw as usize * 4).enumerate() { let o = ((y as usize + j) * w as usize + xx as usize) * 3; for (d, s) in out[o..o + cw as usize * 3].chunks_exact_mut(3).zip(r.chunks_exact(4)) { d.copy_from_slice(&s[..3]); } })?;
        } }
        if hecho.is_some() { self.looks.suelta(); } Ok((out, w, h))
    }
    /// JPG (calidad 1–100) o PNG a tamaño completo, con los datos de la foto original.
    pub fn exporta(&mut self, e: &Edicion, png: bool, calidad: u8) -> R<Vec<u8>> { let (px, w, h) = self.completa(e)?; foto::guarda(&px, w, h, self.p3, png, calidad, &self.datos_foto) }
}
