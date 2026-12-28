//! Una foto abierta: copia reducida para la vista previa, desenfoque para los efectos, y la exportación a tamaño completo por trozos.
use crate::{azar, datos::datos, dream, edicion::{con_marco, en_lienzo, lienzo, Capa, Clase, Edicion, Tope}, crudo::{self, Crudo}, foto::{self, Foto}, gpu::{gpu, Gpu, Tex, Trozo, R}, grano::{self, Grano}, looks::{sello, Hecho, Looks, Ruidos, Sitio, Tipo}, luna::{self, Luna}, pincel::{self, Pincel}, polvo, red::{self, Carrera, Red}, texto};
use std::{path::PathBuf, sync::{Arc, Mutex}, time::{Duration, Instant}};

pub struct Sesion {
    g: &'static Gpu, pub w: u32, pub h: u32, pub p3: bool, datos_foto: std::sync::Arc<Vec<u8>>, proxy: Tex, medias: Vec<(u32, Tex)>, blur: Tex, mini: Option<Tex>, stats: [f32; 4], piel: f32,
    luts: Vec<(String, Tex, Arc<Vec<u8>>)>, luna: Option<Option<Luna>>, senalada: Option<([f32; 2], Option<Luna>)>, ajustes_luna: Vec<(String, luna::Ajuste)>, persona: Option<Option<Tex>>, ocupa: f32, grano: grano::Horno, dz_grano: grano::Horno, dream: dream::Horno, dream_mini: dream::Horno, looks: Looks, looks_media: Looks, looks_mini: Looks, looks_capa: Looks, hornos: Vec<Hornos>, capas: Vec<(String, u64, Tex)>, debajo: Vec<(u64, Tex)>, fotos: Vec<(String, Tex)>, pincel: Option<Pincel>, ruidos: Ruidos, salidas: Vec<Tex>, carrera: Option<(Red, Vec<f32>, Carrera)>, polvos: Vec<(i64, Tex)>, ficha: Option<texto::Ficha>, nombre: (String, String), letras: Option<(i64, Letras)>, pub reducida: bool, pub clase: u8,
}
/// Lo que una capa de filtro prepara por su cuenta, para no pisar lo de la foto.
struct Hornos { grano: grano::Horno, dz: grano::Horno, dream: dream::Horno }
/// Para quién se preparan las texturas de apoyo.
#[derive(Clone, Copy, PartialEq)]
enum De { Foto, Mini, Capa(usize) }
/// Las capas (o las tomas) listas para el sombreador: 68 números y hasta 4 texturas (LayerRun).
#[derive(Clone)]
struct Pila { u: [f32; 68], t: [Option<Tex>; 4] }
/// Una capa de filtro lista para revelarla por trozos.
struct CapaLista { i: usize, e: Edicion, tope: Tope, l: Lugar, x: Extra, hecho: Option<Hecho> }

/// Dónde están las fotos de las capas. La pone la interfaz al arrancar.
static FOTOS: Mutex<Option<PathBuf>> = Mutex::new(None);
pub fn carpeta_fotos(p: &str) { *FOTOS.lock().unwrap_or_else(|p| p.into_inner()) = Some(p.into()); }

/// Qué se está haciendo: la vista previa, la vista a la mitad (mientras se mueve un control) o una miniatura.
#[derive(Clone, Copy, PartialEq)]
enum Modo { Vista, Rapida, Mini }
/// Dónde cae la salida dentro de la foto (Placement).
#[derive(Clone, Copy)]
struct Lugar { w: u32, h: u32, cw: u32, ch: u32, reflong: f32, m: [f32; 4], ox: f32, oy: f32 }
/// El texto de los marcos Escáner y Tira 35 mm: la textura, el ancho de cada fila y su color.
type Letras = (Tex, [f32; 3], [f32; 3]);
#[derive(Clone)]
struct Extra { letras: Option<Letras>, lut: Option<Tex>, grano: Option<Grano>, dz: Option<Tex>, dzg: Option<Grano>, polvo: Option<Tex>, marco: bool, borde: bool, vivos: bool, luna: [f32; luna::NUMEROS], tomas: Option<Pila>, mascara: Option<Tex>, persona: Option<Tex> }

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
    pub fn abre(bytes: Vec<u8>, lado: u32) -> R<Sesion> {
        let bytes = Arc::new(bytes); if !crudo::es_raw(&bytes) { let f = foto::abre(&bytes)?; let m = (f.w, f.h); return Self::de_foto(f, m, 0, bytes, lado); }
        // para verlo basta con revelarlo en pequeño, que es mucho más rápido; entero, al exportar
        match Crudo::abre(bytes.clone()) { Ok(c) => { let (m, f) = (c.medidas(), c.pequena(lado)); drop(c); Self::de_foto(f, m, 1, bytes, lado) } Err(e) => { let f = foto::de_camara(&bytes).ok_or(e)?; let m = (f.w, f.h); Self::de_foto(f, m, 2, bytes, lado) } }
    }

    /// `m` = tamaño de la foto entera (`f` puede venir en pequeño). `clase` = 0, normal; 1, RAW; 2, un RAW que no se sabe leer (es el JPG de la cámara).
    fn de_foto(f: Foto, m: (u32, u32), clase: u8, bytes: Arc<Vec<u8>>, lado: u32) -> R<Sesion> {
        let g = gpu()?; let (f, mut reducida) = foto::cabe(f, g.max_tex); let mut m = m; while m.0.max(m.1) > g.max_tex { m = (m.0 / 2, m.1 / 2); reducida = true; } let long = m.0.max(m.1) as f32;
        let tam = |k: f32| { let k = (k / long).min(1.); (((m.0 as f32 * k).round() as u32).max(1), ((m.1 as f32 * k).round() as u32).max(1)) };
        let full = g.sube_foto(&f); let mut e = g.enc(); let (pw, ph) = tam(lado as f32); let proxy = g.tex(pw, ph); g.escala(&mut e, &full, &proxy, true, f.p3);
        g.envia(e); drop(full); let mut e = g.enc(); let (bw, bh) = tam(1024.); let base = g.tex(bw, bh); g.escala(&mut e, &proxy, &base, true, false); let blur = g.tex_mips(bw, bh); g.copia(&mut e, &base, &blur); g.mips(&mut e, &blur);
        let (sw, sh) = tam(96.); let s = g.tex(sw, sh); g.escala(&mut e, &proxy, &s, true, false); let (stats, piel) = g.lee8(e, &s, sw, sh, false, estadisticas)?;
        Ok(Sesion { g, w: m.0, h: m.1, clase, p3: f.p3, datos_foto: bytes, proxy, medias: vec![], blur, mini: None, stats, piel, luts: vec![], luna: None, senalada: None, ajustes_luna: vec![], persona: None, ocupa: 0., grano: grano::Horno::nuevo(1, 0.45), dz_grano: grano::Horno::nuevo(7, 0.12), dream: Default::default(), dream_mini: Default::default(), looks: Default::default(), looks_media: Default::default(), looks_mini: Default::default(), looks_capa: Default::default(), hornos: vec![], capas: vec![], debajo: vec![], fotos: vec![], pincel: None, ruidos: Default::default(), salidas: vec![], carrera: None, polvos: vec![], ficha: None, nombre: Default::default(), letras: None, reducida })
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
    pub fn la_luna(&mut self) -> R<Option<Luna>> { if self.luna.is_none() { self.luna = Some(self.mira_foto(luna::LADO, luna::busca)?); } Ok(self.luna.clone().flatten()) }
    /// La luna de esta edición: la que ha señalado el usuario o, si no ha señalado ninguna, la que encuentra la app.
    pub fn luna_de(&mut self, e: &Edicion) -> R<Option<Luna>> {
        let Some(en) = e.luna_en else { return self.la_luna() }; if let Some((a, l)) = &self.senalada { if *a == en { return Ok(l.clone()); } }
        let l = self.mira_foto(luna::LADO_TOCA, |p, w, h| luna::toca(p, w, h, en[0], en[1]))?; self.senalada = Some((en, l.clone())); self.ajustes_luna.clear(); Ok(l)
    }
    /// La que hay donde se toca. Si es la misma que ya veía la app, no hace falta apuntar el sitio.
    pub fn toca_luna(&mut self, x: f32, y: f32) -> R<Option<(Luna, Option<[f32; 2]>)>> {
        let en = [x, y].map(|v| (v * 10_000.).round() / 10_000.); let largo = self.w.max(self.h) as f32;
        if let Some(l) = self.la_luna()? { if ((l.x - en[0]) * self.w as f32).hypot((l.y - en[1]) * self.h as f32) < 1.25 * l.r * largo { return Ok(Some((l, None))); } }
        Ok(self.luna_de(&Edicion { luna_en: Some(en), ..Default::default() })?.map(|l| (l, Some(en))))
    }
    /// Los números de la luna para el sombreador (ceros si no hay luna o si sus controles están a 0). `tabla` = la del filtro de VSCO, si lleva.
    fn numeros_luna(&mut self, e: &Edicion, tabla: Option<&[u8]>) -> R<[f32; luna::NUMEROS]> {
        let valor = e.valor_luna(); if (valor <= 0. && e.luna_luz <= 0.) || e.capas.iter().any(|c| c.toma() && c.ve) { return Ok([0.; luna::NUMEROS]); } let Some(l) = self.luna_de(e)? else { return Ok([0.; luna::NUMEROS]) };
        let mezcla = e.fuerza.clamp(0., 1.); let tabla = tabla.filter(|_| mezcla > 0.); let k = format!("{:?}|{:?}", e.luna_en, tabla.map(|_| (&e.filtro, (mezcla * 120.).round(), (e.car * 10.).round(), (e.cal * 10.).round())));
        let a = match self.ajustes_luna.iter().find(|x| x.0 == k) { Some(x) => x.1, None => { let a = l.ajusta(tabla, mezcla); if self.ajustes_luna.len() > 300 { self.ajustes_luna.clear(); } self.ajustes_luna.push((k, a)); a } };
        Ok(l.numeros(a, valor, tabla, mezcla, e.luna_tam, e.luna_luz))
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
    /// Una textura para el resultado, que se aprovecha de una vista a la siguiente.
    fn salida(&mut self, w: u32, h: u32) -> Tex {
        if let Some(i) = self.salidas.iter().position(|s| s.w == w && s.h == h) { let s = self.salidas.remove(i); self.salidas.push(s.clone()); return s; }
        let t = self.g.tex(w, h); if self.salidas.len() > 3 { self.salidas.remove(0); } self.salidas.push(t.clone()); t
    }
    pub fn sujeto_ocupa(&self) -> f32 { self.ocupa }
    fn largo_recorte(&self, e: &Edicion) -> f32 { let r = e.geo.recorte(self.w as f32, self.h as f32, false); r.0.max(r.1).max(1.) }
    fn lugar(&self, e: &Edicion, sc: f32, todo: bool, marco: bool) -> Lugar {
        let r = e.geo.recorte(self.w as f32, self.h as f32, todo); let (w, h) = (((r.0 * sc).round() as u32).max(1), ((r.1 * sc).round() as u32).max(1)); let (cw, ch) = lienzo(e, w, h, marco && !todo);
        Lugar { w, h, cw, ch, reflong: self.largo_recorte(e), m: e.geo.matriz(), ox: r.2 * sc, oy: r.3 * sc }
    }
    fn pon_grano(&mut self, e: &Edicion, esc: f64, de: De) -> R<Option<Grano>> {
        if e.p("grain") <= 0. { return Ok(None); } let l = self.largo_recorte(e);
        match de { De::Capa(i) => &mut self.hornos[i].grano, _ => &mut self.grano }.hornea(self.g, e.p("grainSize"), e.p("grainRough"), e.p("grainSoft"), e.p("grainClump"), e.p("grainOutlier"), l, esc).map(Some)
    }
    /// La textura de polvo de una semilla.
    fn el_polvo(&mut self, semilla: i64) -> Tex {
        if let Some(i) = self.polvos.iter().position(|p| p.0 == semilla) { let p = self.polvos.remove(i); self.polvos.push(p.clone()); return p.1; }
        let n = polvo::LADO as u32; let t = self.g.sube_niveles(polvo::mapa(semilla), n, n, 8); if self.polvos.len() > 1 { self.polvos.remove(0); } self.polvos.push((semilla, t.clone())); t
    }
    /// La foto de una capa. Si el archivo ya no está, nada: la capa no se pinta.
    fn la_foto(&mut self, n: &str) -> Option<Tex> {
        if let Some(i) = self.fotos.iter().position(|f| f.0 == n) { let f = self.fotos.remove(i); self.fotos.push(f.clone()); return Some(f.1); }
        if !n.starts_with("capa-") || n.contains(['/', '\\']) || n.contains("..") { return None; } let d = FOTOS.lock().unwrap_or_else(|p| p.into_inner()).clone()?; let f = foto::cabe(foto::abre(&std::fs::read(d.join(n)).ok()?).ok()?.en8(), self.g.max_tex).0;
        let t = self.g.sube_niveles(f.px, f.w, f.h, 13); if self.fotos.len() > 5 { self.fotos.remove(0); } self.fotos.push((n.into(), t.clone())); Some(t)
    }
    /// Los números de las capas para el sombreador (LayerRun.make). `filtros` = lo que se ve en cada capa de filtro y qué parte del encuadre es.
    fn pila<'a>(&mut self, capas: impl Iterator<Item = &'a Capa>, filtros: &[(usize, Tex, [f32; 4])]) -> Option<Pila> {
        let mut p = Pila { u: [0.; 68], t: Default::default() }; let mut n = 0; let mut base = false; let b = |v: bool, a: f32, c: f32| if v { a } else { c };
        for (i, c) in capas.enumerate() {
            if n >= 4 { break; } if !c.ve || c.op <= 0.001 { continue; } let (ka, kb, kc, kd) = (4 + n * 4, 20 + n * 4, 36 + n * 4, 52 + n * 4); let u = &mut p.u;
            let t = match c.clase {
                Clase::Filtro => { let Some((_, t, z)) = filtros.iter().find(|f| f.0 == i) else { continue }; u[ka] = 3.; u[kb..kb + 4].copy_from_slice(z); Some(t.clone()) }
                Clase::Foto => { let Some(t) = c.img.as_deref().and_then(|i| self.la_foto(i)) else { continue }; u[ka] = 0.; u[kb..kb + 4].copy_from_slice(&[2f32.powf(c.s), c.giro * std::f32::consts::PI / 180., c.x, c.y]); u[kc..kc + 4].copy_from_slice(&[b(c.fx, -1., 1.), b(c.fy, -1., 1.), t.w as f32, t.h as f32]);
                    u[kd] = b(c.bn, 1., 0.); u[kd + 1] = c.ev; if c.toma() && !base { u[kd + 2] = c.bev; base = true; } Some(t) }
                Clase::Fuga => { u[ka] = 1.; u[kb..kb + 4].copy_from_slice(&[c.tipo as f32, c.tono, c.semilla as f32, c.angulo]); u[kc] = c.cantidad; None }
                Clase::Polvo => { u[ka] = 2.; u[kb] = c.cantidad; Some(self.el_polvo(c.semilla as i64)) }
            };
            u[ka + 1] = c.op; u[ka + 2] = c.modo as f32; u[ka + 3] = b(c.arriba || c.encima, 1., 0.); p.t[n] = t; n += 1;
        }
        p.u[0] = n as f32; (n > 0).then_some(p)
    }
    /// Cómo se llama el archivo y de qué día es («2026.12.24»): sale en los marcos con texto.
    pub fn nombra(&mut self, nombre: &str, dia: &str, orig: Option<&[u8]>) { self.nombre = (nombre.into(), dia.into()); self.ficha = None; self.letras = None; if let Some(b) = orig { let f = foto::ficha(b); self.pon_ficha(f); } }
    fn pon_ficha(&mut self, mut f: texto::Ficha) { f.nombre = self.nombre.0.rsplit_once('.').map_or(self.nombre.0.as_str(), |n| n.0).to_string(); if f.nombre.is_empty() { f.nombre = "FOTO".into(); } f.dia = self.nombre.1.clone(); self.ficha = Some(f); }
    fn las_letras(&mut self, e: &Edicion) -> Option<Letras> {
        if !con_marco(e) || !matches!(e.p("frStyle").round() as i32, 7 | 9) { return None; } let k = (e.p("frSeed") + 0.5).floor() as i64; if let Some((s, l)) = &self.letras { if *s == k { return Some(l.clone()); } }
        if self.ficha.is_none() { let f = foto::ficha(&self.datos_foto); self.pon_ficha(f); }
        let (px, w, c) = texto::dibuja(self.ficha.as_ref().unwrap(), k); let l = (self.g.sube_niveles(px, texto::ANCHO as u32, texto::ALTO as u32, 13), w, c); self.letras = Some((k, l.clone())); Some(l)
    }
    fn extra(&mut self, e: &Edicion, esc: f64, de: De, marco: bool) -> R<Extra> {
        while let De::Capa(i) = de { if self.hornos.len() > i { break; } self.hornos.push(Hornos { grano: grano::Horno::nuevo(1, 0.45), dz: grano::Horno::nuevo(7, 0.12), dream: Default::default() }); }
        let blur = self.blur.clone(); let l = self.largo_recorte(e); let (hd, hg) = match de { De::Foto => (&mut self.dream, &mut self.dz_grano), De::Mini => (&mut self.dream_mini, &mut self.dz_grano), De::Capa(i) => { let h = &mut self.hornos[i]; (&mut h.dream, &mut h.dz) } };
        let dz = hd.hornea(self.g, e, &blur, self.w, self.h)?;
        let dzg = if e.p("dzGrain") > 0. { let m = e.p("dzGrainMode"); let gm = if m < 0.5 { 2 } else { m.round() as i32 }; let k = match gm { 3 => 1.1, 1 => 0.9, _ => 1. }; Some(hg.hornea(self.g, e.p("dzGrainSize") * k * 3.06, 0.75, 0., 0., 0., l, esc)?) } else { None };
        let polvo = if e.p("dust") > 0. { Some(self.el_polvo(e.p("dustSeed") as i64)) } else { None };
        let letras = if marco { self.las_letras(e) } else { None }; Ok(Extra { letras, lut: None, grano: None, dz, dzg, polvo, marco, borde: false, vivos: false, luna: [0.; luna::NUMEROS], tomas: None, mascara: None, persona: None })
    }
    /// Lo que va antes del filtro además de los ajustes: las tomas de la doble exposición y el pincel.
    fn con_tomas(&mut self, e: &Edicion, x: &mut Extra) -> R<()> {
        if e.capas.iter().any(|c| c.toma()) { x.tomas = self.pila(e.capas.iter().filter(|c| c.toma()), &[]); if e.capas.iter().any(|c| c.toma() && c.ve && c.modo == 22) { x.persona = self.sujeto()?; } }
        let g = self.g; x.mascara = self.pincel.as_mut().filter(|p| p.hay()).map(|p| p.textura(g)); Ok(())
    }

    /// El revelado (ImageEngine.run) de un trozo de la salida.
    #[allow(clippy::too_many_arguments)]
    fn revela(&self, enc: &mut wgpu::CommandEncoder, src: &Tex, e: &Edicion, tope: Tope, l: Lugar, x: &Extra, dst: &Tex, tz: Trozo) -> R<()> {
        let (sl, full) = (src.w.max(src.h) as f32, self.w.max(self.h) as f32); let b = |v: bool| v as i32 as f32; let curvas = e.tabla_curvas(); let s = self.stats;
        let (gl, gg) = x.grano.as_ref().map_or((0., 1.), |g| (g.lod, g.gain)); let (dl, dg) = x.dzg.as_ref().map_or((0., 1.), |g| (g.lod, g.gain));
        let (tw, tc) = x.letras.as_ref().map_or(([1.; 3], [1., 0.6, 0.15]), |l| (l.1, l.2)); let (nada, hay) = ([0f32; 68], |t: &Option<Tex>| b(t.is_some())); let mut ex = [0f32; 48 + luna::NUMEROS]; ex[48..].copy_from_slice(&x.luna); ex[..48].copy_from_slice(&[if x.lut.is_some() { e.fuerza } else { 0. }, tope.0, tope.1, tope.2, s[0], s[1], s[2], s[3], b(e.hsl()), 0., 1., 1., b(curvas.is_some()), (sl / self.blur.w.max(self.blur.h) as f32).log2(), gl, gg, full / sl, l.reflong,
            l.w as f32, l.h as f32, l.m[0], l.m[1], l.m[2], l.m[3], l.ox, l.oy, self.piel, dl, dg, (polvo::LADO as f32 / l.w.max(l.h) as f32).log2().max(0.), if x.marco { l.cw as f32 } else { 0. }, if x.marco { l.ch as f32 } else { 0. },
            tw[0], tw[1], tw[2], b(x.marco), b(x.marco && x.borde), tc[0], tc[1], tc[2], b(x.dz.is_some()), hay(&x.mascara), 0., hay(&x.persona), b(x.vivos), 0., 0., 0.]);
        let id: Vec<f32>; let cv = match &curvas { Some(c) => c, None => { id = (0..768).map(|i| (i % 256) as f32 / 255.).collect(); &id } }; let ly = x.tomas.as_ref().map_or(&nada, |t| &t.u); let hb = datos().hdr_base(e.filtro.as_deref());
        let azar = azar::tabla(&[e.p("leakSeed")]); let mut t: [Option<&Tex>; 17] = [None; 17]; t[0] = Some(src); t[1] = Some(&self.blur); t[2] = x.lut.as_ref(); t[3] = Some(dst); t[6] = x.grano.as_ref().map(|g| &g.tex); t[7] = x.polvo.as_ref(); t[8] = x.dzg.as_ref().map(|g| &g.tex); t[9] = x.dz.as_ref(); t[10] = x.letras.as_ref().map(|l| &l.0); t[15] = x.mascara.as_ref(); t[16] = x.persona.as_ref(); if let Some(p) = &x.tomas { for (i, c) in p.t.iter().enumerate() { t[11 + i] = c.as_ref(); } }
        // el revelado más ligero que sirva para esta edición: ver LIGEROS en traductor/metal2glsl.py
        let basico = !x.marco && x.dz.is_none() && ["aberration", "dzAberr", "glow", "halation", "dream", "flash", "leak", "dust", "dzGrain"].iter().all(|k| e.p(k) <= 0.);
        let cual = if x.tomas.is_some() || (x.mascara.is_some() && !basico) { "developD" } else if x.mascara.is_some() { "developP" } else if basico { "developB" } else { "developM" };
        self.g.run(enc, cual, &t, &[bytemuck::cast_slice(&e.v), bytemuck::cast_slice(&ex), bytemuck::cast_slice(cv), bytemuck::cast_slice(ly), bytemuck::cast_slice(&hb), bytemuck::cast_slice(&azar)], dst.w.min(tz.w - tz.x), dst.h.min(tz.h - tz.y), tz)
    }

    /// Calcula un look (Dream, Impreso) para una salida de `w` × `h`. Devuelve también la foto revelada sin él.
    #[allow(clippy::too_many_arguments)]
    fn look(&mut self, tipo: Tipo, src: &Tex, e: &Edicion, tope: Tope, esc: f32, modo: Modo, de: De, w: u32, h: u32, esc_sal: f64, marco: bool) -> R<(Hecho, Tex)> {
        let mini = modo == Modo::Mini; let marco = marco && con_marco(e);
        let mut sg = e.clone(); sg.pon("grain", 0.); let l = self.lugar(e, esc, false, marco); let luna = self.numeros_luna(e, None)?;
        // si lo de debajo no ha cambiado (se está moviendo un control del propio look), no se vuelve a revelar
        let tomas: Vec<&Capa> = e.capas.iter().filter(|c| c.toma()).collect(); let sp = sello((sg.v.iter().map(|v| v.to_bits()).collect::<Vec<_>>(), format!("{:?}|{:?}|{luna:?}|{tomas:?}|{tope:?}", sg.curvas, sg.geo), marco, (l.cw, l.ch), (src.w, src.h), if mini { 0 } else { self.pincel.as_ref().map_or(0, |p| p.sello()) }));
        fn cual(s: &mut Sesion, modo: Modo, de: De) -> &mut Looks { match (modo, de) { (_, De::Capa(_)) => &mut s.looks_capa, (Modo::Mini, _) => &mut s.looks_mini, (Modo::Rapida, _) => &mut s.looks_media, _ => &mut s.looks } }
        let ya = cual(self, modo, de).pre.take(); let pre = match ya { Some((s, t)) if s == sp && (t.w, t.h) == (l.cw, l.ch) => t, ya => {
            let mut x = self.extra(&sg, esc as f64, if mini { De::Mini } else { de }, marco)?; x.borde = false; x.luna = luna; if !mini { self.con_tomas(e, &mut x)?; }
            let pre = ya.map(|a| a.1).filter(|t| (t.w, t.h) == (l.cw, l.ch)).unwrap_or_else(|| self.g.tex(l.cw, l.ch)); let mut enc = self.g.enc(); self.revela(&mut enc, src, &sg, tope, l, &x, &pre, Trozo { x: 0, y: 0, w: l.cw, h: l.ch, p3: false })?; self.g.envia(enc); pre } };
        let ug = self.pon_grano(e, esc_sal, de)?.map(|g| (g, (1. / esc_sal) as f32, (self.largo_recorte(e) / 4032.).powf(-0.33).clamp(0.5, 2.5)));
        let suav = if e.p("dzBlur") > 0. { let r = e.geo.recorte(self.w as f32, self.h as f32, false); (0.045 * e.p("dzBlur") * self.w.max(self.h) as f32 / r.0.max(1.)).min(0.08) } else { 0. };
        let s = Sitio { out: [l.w as f32, l.h as f32], off: [l.ox, l.oy], src: [src.w as f32, src.h as f32], m: l.m, marco };
        // en una gráfica simulada las miniaturas no esperan a buscar al sujeto
        let falta = !matches!(tipo, Tipo::Dream | Tipo::Dream2) || e.fx_sil > 0. || e.fx_sharp > 0.; let pm = if !falta { None } else if mini && self.g.info.device_type == wgpu::DeviceType::Cpu { self.persona.clone().flatten() } else { self.sujeto()? };
        let g = self.g; let mut ru = std::mem::take(&mut self.ruidos); let lk = cual(self, modo, de); let r = lk.prepara(g, &mut ru, tipo, e, &pre, sp, src, pm.as_ref(), suav, s, w, h, ug); if r.is_ok() { lk.pre = Some((sp, pre.clone())); } else { lk.suelta(); } self.ruidos = ru; Ok((r?, pre))
    }

    /// La foto (o una capa de filtro) revelada a `dst`, sin las capas de encima.
    #[allow(clippy::too_many_arguments)]
    fn pinta_a(&mut self, src: &Tex, e: &Edicion, tope: Tope, todo: bool, marco: bool, modo: Modo, de: De, dst: &Tex) -> R<wgpu::CommandEncoder> {
        let mini = modo == Modo::Mini; let marco = marco && !todo && con_marco(e); let esc = src.w as f32 / self.w as f32; let l = self.lugar(e, esc, todo, marco); let tz = Trozo { x: 0, y: 0, w: l.cw, h: l.ch, p3: false };
        if let (Some(t), false) = (Tipo::de(e.filtro.as_deref()), todo) { let (hecho, pre) = self.look(t, src, e, tope, esc, modo, de, l.cw, l.ch, esc as f64, marco)?; let mut enc = self.g.enc(); self.looks.acaba(self.g, &mut enc, &hecho, &pre, dst, l.cw, l.ch, tz)?; return Ok(enc); }
        let lut = self.lut(e)?; let mut x = self.extra(e, esc as f64, if mini { De::Mini } else { de }, marco)?; x.luna = self.numeros_luna(e, lut.as_ref().map(|l| &l.1[..]))?; x.lut = lut.map(|l| l.0); x.borde = true; x.grano = self.pon_grano(e, esc as f64, de)?; x.vivos = self.p3; if !todo && !mini { self.con_tomas(e, &mut x)?; } else if !mini { let g = self.g; x.mascara = self.pincel.as_mut().filter(|p| p.hay()).map(|p| p.textura(g)); }
        let mut enc = self.g.enc(); self.revela(&mut enc, src, e, tope, l, &x, dst, tz)?; Ok(enc)
    }
    /// Lo que se ve en una capa de filtro: la misma foto, con tus ajustes, tu recorte y otro preajuste. Sin marco ni capas (capEdit).
    fn de_capa(c: &Capa, e: &Edicion) -> Edicion {
        let mut x = e.clone(); let f = c.look.as_deref(); x.filtro = c.look.clone(); x.fuerza = 1.; x.car = 0.; x.cal = 0.; x.fx_sil = 0.; x.fx_blur = 1.; x.fx_pal = 0; x.fx_grain = 1.; x.fx_sharp = if f.is_some_and(|f| f.starts_with("fx:") && (f.ends_with("-sujeto") || f.starts_with("fx:impreso"))) { 1. } else { 0. };
        if datos().look(f).is_some_and(|l| l.d.keys().any(|k| k.starts_with("grain"))) { x.f_grain = if x.p("grain") > 0. { 0. } else { 1. }; } x.capas.retain(|c| c.toma()); x.pon("frStyle", 0.); x
    }
    /// Pone las capas encima de un resultado ya terminado (`inp`), en `dst`.
    #[allow(clippy::too_many_arguments)]
    fn apila(&mut self, enc: &mut wgpu::CommandEncoder, p: &Pila, e: &Edicion, l: Lugar, marco: bool, inp: &Tex, dst: &Tex, tz: Trozo) -> R<()> {
        let letras = if marco { self.las_letras(e) } else { None }; let tw = letras.as_ref().map_or([0.; 3], |l| l.1);
        let x = [l.w as f32, l.h as f32, l.cw as f32, l.ch as f32, marco as i32 as f32, 0., 0., 0., tw[0], tw[1], tw[2], (polvo::LADO as f32 / l.w.max(l.h) as f32).log2().max(0.), 0., 0., 0., 0.];
        let fugas: Vec<f32> = (0..4).filter(|n| p.u[4 + n * 4] == 1.).map(|n| p.u[22 + n * 4]).collect(); let azar = azar::tabla(&fugas); let t = [Some(inp), None, Some(dst), None, p.t[0].as_ref(), p.t[1].as_ref(), p.t[2].as_ref(), p.t[3].as_ref(), letras.as_ref().map(|l| &l.0)]; self.g.run(enc, "capas", &t, &[bytemuck::cast_slice(&e.v), bytemuck::cast_slice(&x), bytemuck::cast_slice(&p.u), bytemuck::cast_slice(&azar)], dst.w.min(tz.w - tz.x), dst.h.min(tz.h - tz.y), tz)
    }

    fn pinta(&mut self, src: Tex, e0: &Edicion, todo: bool, marco: bool, modo: Modo) -> R<(wgpu::CommandEncoder, Tex)> {
        let (e, tope) = e0.efectiva(); let esc = src.w as f32 / self.w as f32; let l = self.lugar(&e, esc, todo, marco); let dst = self.salida(l.cw, l.ch);
        let encima: Vec<Capa> = if todo { vec![] } else { e0.capas.iter().filter(|c| c.pinta()).take(4).cloned().collect() };
        if modo != Modo::Mini && !encima.iter().any(|c| c.clase == Clase::Filtro) && !self.capas.is_empty() { self.capas.clear(); self.hornos.clear(); self.looks_capa.suelta(); } if encima.is_empty() { self.debajo.clear(); let enc = self.pinta_a(&src, &e, tope, todo, marco, modo, De::Foto, &dst)?; return Ok((enc, dst)); }
        // con capas, lo de debajo se guarda: mover la opacidad, la mezcla o el sitio de una capa no vuelve a revelar la foto
        let mut base = e0.clone(); base.capas.retain(|c| c.toma()); base.mascara = 0; let pincel = self.pincel.as_ref().map_or(0, |p| p.sello()); let clave = |e: &Edicion, t: &Tex| sello((format!("{e:?}"), pincel, marco, (t.w, t.h), (src.w, src.h))); let k = clave(&base, &dst);
        let bajo = match self.debajo.iter().position(|d| d.0 == k) { Some(i) => self.debajo[i].1.clone(), None => {
            let t = match self.debajo.iter().position(|d| (d.1.w, d.1.h) == (l.cw, l.ch)) { Some(i) => self.debajo.remove(i).1, None => self.g.tex(l.cw, l.ch) }; if self.debajo.len() > 1 { self.debajo.remove(0); }
            let enc = self.pinta_a(&src, &e, tope, todo, marco, modo, De::Foto, &t)?; self.g.envia(enc); self.debajo.push((k, t.clone())); t } };
        let mut filtros = vec![]; let mut hechas = vec![];
        for (i, c) in encima.iter().enumerate() { if c.clase != Clase::Filtro { continue; }
            let ec = Self::de_capa(c, e0); let mut sc = ec.clone(); sc.mascara = 0; let lc = self.lugar(&ec, esc, false, false); let nombre = format!("{}|{}x{}", c.id, lc.w, lc.h); let vieja = self.capas.iter().position(|x| x.0 == nombre).map(|i| self.capas.remove(i));
            let t = match &vieja { Some(v) => v.2.clone(), None => self.g.tex(lc.w, lc.h) }; let k = clave(&sc, &t);
            if vieja.is_none_or(|v| v.1 != k) { let (ef, tp) = ec.efectiva(); let enc = self.pinta_a(&src, &ef, tp, false, false, modo, De::Capa(i), &t)?; self.g.envia(enc); } hechas.push((nombre, k, t.clone())); filtros.push((i, t, [0., 0., 1., 1.]));
        }
        // se guardan las de este tamaño y las del otro (la vista rápida y la entera se turnan)
        self.capas.retain(|x| encima.iter().any(|c| x.0.starts_with(&format!("{}|", c.id)))); self.capas.extend(hechas); while self.capas.len() > 8 { self.capas.remove(0); }
        let Some(p) = self.pila(encima.iter(), &filtros) else { return Ok((self.g.enc(), bajo)) }; let mut enc = self.g.enc(); self.apila(&mut enc, &p, &e, l, marco && con_marco(&e), &bajo, &dst, Trozo { x: 0, y: 0, w: l.cw, h: l.ch, p3: false })?; Ok((enc, dst))
    }

    /// Vista previa: llama a `f` con los píxeles RGBA de 8 bits, el ancho y el alto. `todo` = foto entera, sin recortar (pantalla de recorte).
    /// `rapida` = 1, a la mitad de tamaño; 2, a la tercera parte: para mientras se mueve un control en un aparato lento.
    pub fn vista<T>(&mut self, e: &Edicion, todo: bool, rapida: u8, f: impl FnOnce(&[u8], u32, u32) -> T) -> R<T> {
        if let Some(p) = &mut self.pincel { p.ve_a(e.mascara); } let (src, modo) = if rapida > 0 { (self.la_media(rapida as u32 + 1), Modo::Rapida) } else { (self.proxy.clone(), Modo::Vista) };
        let g = self.g; let r = self.pinta(src, e, todo, true, modo).and_then(|(enc, t)| g.lee8(enc, &t, t.w, t.h, false, |p| f(p, t.w, t.h))); if r.is_err() { self.suelta(); } r
    }
    /// Suelta lo guardado de una vista a otra: se rehace solo cuando hace falta.
    fn suelta(&mut self) { for l in [&mut self.looks, &mut self.looks_media, &mut self.looks_mini, &mut self.looks_capa] { l.suelta(); } self.capas.clear(); self.debajo.clear(); self.salidas.clear(); self.hornos.clear(); self.g.suelta(); }
    fn la_media(&mut self, k: u32) -> Tex {
        if let Some(t) = self.medias.iter().find(|m| m.0 == k) { return t.1.clone(); } let t = self.g.tex(self.proxy.w.div_ceil(k), self.proxy.h.div_ceil(k)); let mut e = self.g.enc(); self.g.escala(&mut e, &self.proxy, &t, true, false); self.g.envia(e); self.medias.push((k, t.clone())); t
    }

    // ---------- pincel ----------
    /// Un punto de la vista (0…1, y hacia abajo) en píxeles de la máscara, y cuántos de estos hay por cada uno de la foto.
    fn en_mascara(&self, e: &Edicion, x: f32, y: f32, mw: usize, mh: usize) -> (f64, f64) {
        let r = e.geo.recorte(self.w as f32, self.h as f32, false); let m = e.geo.matriz().map(|v| v as f64); let (dx, dy) = ((x as f64 - 0.5) * r.0 as f64 + r.2 as f64, (y as f64 - 0.5) * r.1 as f64 + r.3 as f64); let (w, h) = (self.w as f64, self.h as f64);
        ((w / 2. + m[0] * dx + m[1] * dy) / w * mw as f64, (h / 2. + m[2] * dx + m[3] * dy) / h * mh as f64)
    }
    pub fn pincel_empieza(&mut self, e: &Edicion, x: f32, y: f32, tam: f32, oscurece: bool) {
        let mut p = self.pincel.take().unwrap_or_else(|| Pincel::nuevo(self.w, self.h)); p.ve_a(e.mascara); let q = self.en_mascara(e, x, y, p.w, p.h); let r = pincel::diametro(tam) * self.largo_recorte(e) as f64 / 2. * p.w as f64 / self.w as f64; p.empieza(q.0, q.1, r, oscurece); self.pincel = Some(p);
    }
    pub fn pincel_mueve(&mut self, e: &Edicion, xy: &[f32]) { if let Some(mut p) = self.pincel.take() { for c in xy.chunks_exact(2) { let q = self.en_mascara(e, c[0], c[1], p.w, p.h); p.mueve(q.0, q.1); } self.pincel = Some(p); } }
    /// Termina el trazo. `v` = el número de versión que apunta la edición; si es negativo, se descarta.
    pub fn pincel_acaba(&mut self, v: i32) { if let Some(p) = &mut self.pincel { if v < 0 { p.cancela() } else { p.acaba(v) } } }
    pub fn pincel_borra(&mut self, v: i32) { if let Some(p) = &mut self.pincel { p.borra(v); } }
    /// Lo pintado, para guardarlo con la foto (vacío si no hay nada), y al revés.
    pub fn mascara(&mut self, v: i32) -> Vec<u8> { self.pincel.as_mut().map_or(vec![], |p| { p.ve_a(v); p.guarda() }) }
    pub fn pon_mascara(&mut self, b: &[u8]) -> bool { self.pincel = Pincel::lee(b, self.w, self.h); self.pincel.is_some() }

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
    pub fn completa(&mut self, e0: &Edicion) -> R<(Vec<u8>, u32, u32)> { if let Some(p) = &mut self.pincel { p.ve_a(e0.mascara); } self.looks_media.suelta(); self.looks_mini.suelta(); self.capas.clear(); self.debajo.clear(); self.salidas.clear(); let r = self.por_trozos(e0); self.suelta(); r }
    /// Prepara una edición para revelarla por trozos a tamaño completo: el look, si lleva, se calcula al tamaño de la vista.
    fn prepara(&mut self, e: &Edicion, tope: Tope, de: De, marco: bool) -> R<(Edicion, Lugar, Extra, Option<Hecho>)> {
        let marco = marco && con_marco(e); let l = self.lugar(e, 1., false, marco); let tipo = Tipo::de(e.filtro.as_deref());
        let hecho = match tipo { Some(t) => { let p = self.proxy.clone(); let esc = p.w as f32 / self.w as f32; Some(self.look(t, &p, e, tope, esc, Modo::Vista, de, l.cw, l.ch, 1., marco)?.0) } None => None };
        let mut er = e.clone(); if tipo.is_some() { er.pon("grain", 0.); } let lut = self.lut(e)?; let mut x = self.extra(&er, 1., de, marco)?; x.luna = self.numeros_luna(&er, lut.as_ref().map(|l| &l.1[..]))?; x.lut = lut.map(|l| l.0); x.vivos = self.p3 && tipo.is_none(); x.grano = self.pon_grano(&er, 1., de)?; self.con_tomas(e, &mut x)?; Ok((er, l, x, hecho))
    }
    fn por_trozos(&mut self, e0: &Edicion) -> R<(Vec<u8>, u32, u32)> {
        let f = if self.clase == 1 { Crudo::abre(self.datos_foto.clone())?.entera() } else { foto::abre(&self.datos_foto)? }; let f = foto::cabe(f, self.g.max_tex).0; let src = self.g.sube_foto(&f); drop(f); let g = self.g;
        let encima: Vec<Capa> = e0.capas.iter().filter(|c| c.pinta()).take(4).cloned().collect(); let mut filtros = vec![];
        for (i, c) in encima.iter().enumerate() { if c.clase == Clase::Filtro { let (e, tope) = Self::de_capa(c, e0).efectiva(); let (e, l, x, h) = self.prepara(&e, tope, De::Capa(i), false)?; let hecho = match h { Some(h) => Some(h.aparte(g)), None => None }; filtros.push(CapaLista { i, e, tope, l, x, hecho }); } } self.looks_capa.suelta();
        let (e, tope) = e0.efectiva(); let (er, l, x, hecho) = self.prepara(&e, tope, De::Foto, true)?; let (w, h) = (l.cw, l.ch);
        const P: u32 = 2048; let (tw, th) = (P.min(w), P.min(h)); let a = g.tex(tw, th); let b = (hecho.is_some() || !encima.is_empty()).then(|| g.tex(tw, th)); let mut out = vec![0u8; w as usize * h as usize * 3]; let mut sitio: Vec<[Option<Tex>; 2]> = filtros.iter().map(|_| [None, None]).collect();
        for y in (0..h).step_by(P as usize) { for xx in (0..w).step_by(P as usize) {
            let (cw, ch) = (P.min(w - xx), P.min(h - y)); let tz = Trozo { x: xx, y, w, h, p3: self.p3 }; let mut enc = g.enc(); self.revela(&mut enc, &src, &er, tope, l, &x, &a, tz)?; let (mut t, mut otra) = (&a, b.as_ref());
            if let (Some(k), Some(b)) = (&hecho, otra) { self.looks.acaba(g, &mut enc, k, &a, b, cw, ch, tz)?; t = b; otra = Some(&a); }
            if let Some(b) = otra.filter(|_| !encima.is_empty()) {
                // de cada capa de filtro, solo la parte que cae en este trozo
                let mut fl = vec![]; for (c, s) in filtros.iter().zip(&mut sitio) {
                    let [rx, ry, rw, rh] = en_lienzo(&e, l.w, l.h, (l.cw, l.ch), true, [xx, y, cw, ch]); for t in s.iter_mut() { if t.as_ref().is_none_or(|t| t.w < rw || t.h < rh) { *t = Some(g.tex(rw, rh)); } } let (p, q) = (s[0].clone().unwrap(), s[1].clone().unwrap()); let tc = Trozo { x: rx, y: ry, w: c.l.w, h: c.l.h, p3: self.p3 };
                    self.revela(&mut enc, &src, &c.e, c.tope, c.l, &c.x, &p, tc)?; let r = match &c.hecho { Some(k) => { self.looks.acaba(g, &mut enc, k, &p, &q, rw, rh, tc)?; q } None => p }; let (fw, fh) = (c.l.w as f32, c.l.h as f32); let z = [rx as f32 / fw, ry as f32 / fh, fw / r.w as f32, fh / r.h as f32]; fl.push((c.i, r, z));
                }
                if let Some(p) = self.pila(encima.iter(), &fl) { self.apila(&mut enc, &p, &e, l, con_marco(&e), t, b, tz)?; t = b; }
            }
            g.lee8(enc, t, cw, ch, self.p3, |p| for (j, r) in p.chunks_exact(cw as usize * 4).enumerate() { let o = ((y as usize + j) * w as usize + xx as usize) * 3; for (d, s) in out[o..o + cw as usize * 3].chunks_exact_mut(3).zip(r.chunks_exact(4)) { d.copy_from_slice(&s[..3]); } })?;
        } }
        Ok((out, w, h))
    }
    /// JPG (calidad 1–100) o PNG a tamaño completo, con los datos de la foto original.
    pub fn exporta(&mut self, e: &Edicion, png: bool, calidad: u8) -> R<Vec<u8>> { let (px, w, h) = self.completa(e)?; foto::guarda(&px, w, h, self.p3, png, calidad, &self.datos_foto) }
}
