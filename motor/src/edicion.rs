//! La edición de una foto. El JSON es el mismo que guarda la app de iPhone, así que una edición vale en los tres sitios.
use crate::datos::{colores_de_matiz, datos};
use serde_json::{json, Value};

#[derive(Clone, Debug, PartialEq)]
pub struct Geo { pub angle: f32, pub quarter: i32, pub flip: bool, pub aspect: String, pub w: f32, pub h: f32, pub ox: f32, pub oy: f32 }
impl Default for Geo { fn default() -> Self { Geo { angle: 0., quarter: 0, flip: false, aspect: "orig".into(), w: 0., h: 0., ox: 0., oy: 0. } } }

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Clase { Filtro, Foto, Fuga, Polvo }
/// Una capa encima del resultado (`encima`) o una toma de la doble exposición (una foto con modo 15 o más, que va antes del filtro). Es `Layer` en el iPhone.
#[derive(Clone, Debug, PartialEq)]
pub struct Capa { pub id: String, pub clase: Clase, pub ve: bool, pub op: f32, pub modo: i32, pub arriba: bool, pub encima: bool, pub look: Option<String>, pub img: Option<String>, pub s: f32, pub giro: f32, pub x: f32, pub y: f32, pub fx: bool, pub fy: bool, pub bn: bool,
    pub tipo: i32, pub tono: f32, pub angulo: f32, pub cantidad: f32, pub semilla: i32, pub ev: f32, pub bev: f32 }
impl Capa {
    fn de(j: &Value) -> Option<Capa> {
        let f = |k: &str, d: f32| j[k].as_f64().map_or(d, |x| x as f32); let t = |k: &str| j[k].as_str().map(|s| s.to_string()); let b = |k: &str, d: bool| j[k].as_bool().unwrap_or(d); if !j.is_object() { return None; }
        let clase = match j["kind"].as_str()? { "look" => Clase::Filtro, "photo" => Clase::Foto, "leak" => Clase::Fuga, "dust" => Clase::Polvo, _ => return None };
        Some(Capa { id: t("id").unwrap_or_default(), clase, ve: b("vis", true), op: f("op", 1.), modo: f("blend", 0.) as i32, arriba: b("top", false), encima: b("over", false), look: t("look"), img: t("img"), s: f("s", 0.), giro: f("rot", 0.), x: f("x", 0.), y: f("y", 0.), fx: b("fx", false), fy: b("fy", false), bn: b("mono", false),
            tipo: f("type", 6.) as i32, tono: f("hue", 0.), angulo: f("angle", 0.), cantidad: f("amt", 0.8), semilla: f("seed", 1.) as i32, ev: f("ev", 0.), bev: f("bev", 0.) })
    }
    pub fn toma(&self) -> bool { self.clase == Clase::Foto && self.modo >= 15 }
    /// ¿Hay algo que pintar encima del resultado?
    pub fn pinta(&self) -> bool { self.encima && self.ve && self.op > 0.001 && (self.clase != Clase::Filtro || self.look.is_some()) }
}

#[derive(Clone, Debug, PartialEq)]
pub struct Edicion {
    pub v: Vec<f32>, pub filtro: Option<String>, pub fuerza: f32, pub car: f32, pub cal: f32,
    pub fx_sil: f32, pub fx_blur: f32, pub fx_sharp: f32, pub fx_pal: i32, pub fx_grain: f32, pub f_grain: f32, pub curvas: [Vec<[f32; 2]>; 4], pub geo: Geo,
    /// El control «Luna» (0 a 12; sin tocar, nada: ver `valor_luna`) y dónde ha tocado el usuario para señalarla (fracción de la foto).
    pub luna: Option<f32>, pub luna_en: Option<[f32; 2]>,
    /// Su «Tamaño» (-6 a 6; 0, la zona que mide la app) y su «Resplandor» (0 a 12; 0, baja con la luna).
    pub luna_tam: f32, pub luna_luz: f32,
    /// Capas y tomas, de abajo arriba; y la versión de lo pintado con el pincel (solo mientras la foto está abierta: la máscara va en su archivo).
    pub capas: Vec<Capa>, pub mascara: i32,
}
/// Límite de teñido de los looks: activo, y, z.
pub type Tope = (f32, f32, f32);

impl Default for Edicion {
    fn default() -> Self {
        let id = || vec![[0., 0.], [1., 1.]];
        Edicion { v: datos().ajustes.iter().map(|a| a.def).collect(), filtro: None, fuerza: 1., car: 0., cal: 0., fx_sil: 0., fx_blur: 1., fx_sharp: 0., fx_pal: 0, fx_grain: 1., f_grain: 1., curvas: [id(), id(), id(), id()], geo: Geo::default(), luna: None, luna_en: None, luna_tam: 0., luna_luz: 0., capas: vec![], mascara: 0 }
    }
}

impl Edicion {
    pub fn de_json(s: &str) -> Edicion {
        let j: Value = serde_json::from_str(s).unwrap_or(json!({})); let mut e = Edicion::default(); let d = datos();
        if let Some(o) = j["values"].as_object() { for (k, v) in o { if let (Some(&i), Some(x)) = (d.idx.get(k), v.as_f64()) { e.v[i] = x as f32; } } }
        let f = |v: &Value, d: f32| v.as_f64().map_or(d, |x| x as f32);
        e.filtro = j["filterId"].as_str().map(|s| s.to_string());
        e.fuerza = f(&j["strength"], 1.).clamp(0., 1.); e.car = f(&j["fChar"], 0.); e.cal = f(&j["fWarm"], 0.);
        e.fx_sil = f(&j["fxSil"], 0.).clamp(0., 1.); e.fx_blur = f(&j["fxBlur"], 1.).clamp(0., 2.); e.fx_sharp = f(&j["fxSharp"], 0.).clamp(0., 1.);
        e.fx_pal = (f(&j["fxPal"], 0.) as i32).clamp(0, 15); e.fx_grain = f(&j["fxGrain"], 1.).clamp(0., 2.); e.f_grain = f(&j["fGrain"], 1.);
        for (i, k) in ["m", "r", "g", "b"].iter().enumerate() { if let Ok(p) = serde_json::from_value::<Vec<[f32; 2]>>(j["curves"][k].clone()) { if p.len() >= 2 { e.curvas[i] = p; } } }
        e.luna = j["moon"].as_f64().map(|v| (v as f32).clamp(0., 12.)); e.luna_en = serde_json::from_value(j["moonAt"].clone()).ok(); e.luna_tam = f(&j["moonSize"], 0.).clamp(-6., 6.); e.luna_luz = f(&j["moonGlow"], 0.).clamp(0., 12.);
        e.capas = j["layers"].as_array().map(|a| a.iter().filter_map(Capa::de).collect()).unwrap_or_default(); e.mascara = f(&j["maskVer"], 0.) as i32;
        let g = &j["geo"];
        if g.is_object() { e.geo = Geo { angle: f(&g["angle"], 0.), quarter: f(&g["quarter"], 0.) as i32, flip: g["flip"] == true, aspect: g["aspect"].as_str().unwrap_or("orig").into(), w: f(&g["w"], 0.), h: f(&g["h"], 0.), ox: f(&g["ox"], 0.), oy: f(&g["oy"], 0.) }; }
        e
    }
    pub fn p(&self, k: &str) -> f32 { self.v[datos().idx[k]] }
    pub fn pon(&mut self, k: &str, x: f32) { self.v[datos().idx[k]] = x; }
    /// Lo que vale ahora el control «Luna». Sin tocarlo, solo actúa con los filtros de VSCO (son los que la queman): sin filtro, en Dream, en
    /// Impreso y en los looks de película está a 0.
    pub fn valor_luna(&self) -> f32 { self.luna.unwrap_or_else(|| if self.filtro.as_deref().is_some_and(|f| datos().filtros.iter().any(|x| x.id == f)) { crate::luna::EMPIEZA * (self.fuerza.max(0.) * 4.).min(1.) } else { 0. }) }
    pub fn hsl(&self) -> bool { let i = datos().idx["hslH0"]; self.v[i..i + 24].iter().any(|v| v.abs() > 0.001) }

    /// Lo que se revela: tus ajustes + los del look elegido por su intensidad, dentro de su rango (LookLibrary.render).
    pub fn efectiva(&self) -> (Edicion, Tope) {
        let d = datos(); let mut o = self.clone(); let lk = d.look(self.filtro.as_deref()); let tono = colores_de_matiz();
        for (i, a) in d.ajustes.iter().enumerate() {
            let mut x = self.v[i];
            if let Some(val) = lk.and_then(|l| l.d.get(&a.id)) { if !tono.contains(a.id.as_str()) {
                let grano = a.id.starts_with("grain"); let g = if a.id == "grain" { self.f_grain } else if grano && self.f_grain <= 0. { 0. } else { 1. };
                x += (val - a.def) * self.fuerza * g * if a.id == "dzBlur" { self.fx_blur } else { 1. };
            } }
            o.v[i] = x.clamp(a.min, a.max);
        }
        let mut tope = (0., 1., 1.);
        if let Some(l) = lk {
            for (k, val) in &l.d { if tono.contains(k.as_str()) { if let Some(&i) = d.idx.get(k) { if (self.v[i] - d.ajustes[i].def).abs() < 1e-6 { o.v[i] = *val; } } } }
            tope = (1., 1.5 + 1.2 * self.p("saturation").max(0.) + 0.8 * self.p("vibrance").max(0.) + (self.fuerza - 1.).max(0.),
                self.fuerza.max(1.) + 3. * (self.p("temp").abs() + self.p("tint").abs()) + 3. * (self.p("shSat") + self.p("hiSat") + self.p("midSat")));
        }
        if o.p("dzBloom") > 0. { let t = ((o.p("dzBlur") - 0.12) / 0.6).clamp(0., 1.); let b = o.p("dzBloom") * t * t * (3. - 2. * t); o.pon("dzBloom", b); }
        (o, tope)
    }

    /// 3 canales × 256 (la maestra ya compuesta), o nada si las curvas están rectas.
    pub fn tabla_curvas(&self) -> Option<Vec<f32>> {
        if self.curvas.iter().all(|p| p.len() == 2 && p[0][1].abs() < 1e-4 && (p[1][1] - 1.).abs() < 1e-4) { return None; }
        let f: Vec<_> = self.curvas.iter().map(|p| curva(p)).collect();
        Some((0..768).map(|i| f[1 + i / 256](f[0]((i % 256) as f32 / 255.).clamp(0., 1.)).clamp(0., 1.)).collect())
    }
}

/// Curva suave que no se pasa de los puntos (Fritsch-Carlson), como en el iPhone y en la web.
fn curva(p: &[[f32; 2]]) -> Box<dyn Fn(f32) -> f32> {
    let mut p = p.to_vec(); p.sort_by(|a, b| a[0].total_cmp(&b[0])); let n = p.len();
    let d: Vec<f32> = (0..n - 1).map(|i| (p[i + 1][1] - p[i][1]) / (p[i + 1][0] - p[i][0]).max(1e-6)).collect();
    let mut m = vec![0f32; n]; m[0] = d[0]; m[n - 1] = d[n - 2];
    for i in 1..n - 1 { m[i] = if d[i - 1] * d[i] <= 0. { 0. } else { (d[i - 1] + d[i]) / 2. }; }
    for i in 0..n - 1 {
        if d[i].abs() < 1e-9 { m[i] = 0.; m[i + 1] = 0.; continue; }
        let (a, b) = (m[i] / d[i], m[i + 1] / d[i]); let q = a * a + b * b;
        if q > 9. { let t = 3. / q.sqrt(); m[i] = t * a * d[i]; m[i + 1] = t * b * d[i]; }
    }
    Box::new(move |x| {
        if x <= p[0][0] { return p[0][1]; } if x >= p[n - 1][0] { return p[n - 1][1]; }
        let mut i = 0; while x > p[i + 1][0] { i += 1; }
        let h = p[i + 1][0] - p[i][0]; let t = (x - p[i][0]) / h; let (t2, t3) = (t * t, t * t * t);
        (2. * t3 - 3. * t2 + 1.) * p[i][1] + (t3 - 2. * t2 + t) * h * m[i] + (-2. * t3 + 3. * t2) * p[i + 1][1] + (t3 - t2) * h * m[i + 1]
    })
}

impl Geo {
    /// Posición en la foto = M · (d + desplazamiento).
    pub fn matriz(&self) -> [f32; 4] {
        let (s, c) = ((self.angle + 90. * self.quarter as f32) * std::f32::consts::PI / 180.).sin_cos(); let f = if self.flip { -1. } else { 1. };
        [c * f, s, -s * f, c]
    }
    pub fn marco(&self, w: f32, h: f32) -> (f32, f32) { if self.quarter.rem_euclid(2) != 0 { (h, w) } else { (w, h) } }
    /// Recorte (ancho, alto, centro x, centro y); si no hay uno manual, el mayor que cabe con la proporción elegida.
    pub fn recorte(&self, w: f32, h: f32, todo: bool) -> (f32, f32, f32, f32) {
        let fr = self.marco(w, h);
        if todo { return (fr.0, fr.1, 0., 0.); }
        if self.w > 0. && self.h > 0. { return (self.w, self.h, self.ox, self.oy); }
        let ar = match self.aspect.as_str() {
            "free" | "orig" => fr.0 / fr.1,
            a => { let p: Vec<f32> = a.split(':').filter_map(|x| x.parse().ok()).collect(); if p.len() == 2 && p[1] > 0. { p[0] / p[1] } else { fr.0 / fr.1 } }
        };
        if self.angle == 0. && self.aspect == "orig" { return (fr.0, fr.1, 0., 0.); }
        let m = self.matriz();
        let t = (w / 2. / (m[0].abs() * ar + m[1].abs()).max(1e-4)).min(h / 2. / (m[2].abs() * ar + m[3].abs()).max(1e-4)).max(1.);
        (2. * ar * t, 2. * t, 0., 0.)
    }
}

/// Lo que ocupa el marco a los lados, arriba y abajo (frMargins).
fn margenes(e: &Edicion, w: f64, h: f64) -> (f64, f64, f64, f64) {
    let t = w.min(h) * (0.012 + 0.2 * e.p("frThick") as f64);
    let (x, a, b) = match e.p("frStyle").round() as i32 { 2 => (0.85, 0.85, 2.89), 3 => (1.7, 1.7, 1.7), 4 => (1.1, 1.1, 3.6), 5 => (1.3, 1.3, 1.3), 6 => (1.25, 1.25, 1.25), 7 => (1., 1., 1.9),
        9 => if h > w { (1.9, 0.35, 0.35) } else { (0.35, 1.9, 1.9) }, _ => (1., 1., 1.) }; (x, a, b, t)
}
/// Tamaño del lienzo con marco (FrameCanvas.size).
pub fn lienzo(e: &Edicion, w: u32, h: u32, marco: bool) -> (u32, u32) {
    if !(marco && con_marco(e)) || e.p("frFit") <= 0.5 { return (w, h); }
    let (fw, fh) = (w as f64, h as f64); let (x, a, b, t) = margenes(e, fw, fh); let (cw, ch) = (((fw + 2. * x * t + 0.5).floor() as u32).max(1), ((fh + (a + b) * t + 0.5).floor() as u32).max(1));
    if e.p("frFit") > 1.5 { let s = cw.max(ch); (s, s) } else { (cw, ch) }
}
/// Qué parte de la foto (w × h, en píxeles) se ve en un trozo del lienzo: esquina y tamaño (frGeometry al revés).
pub fn en_lienzo(e: &Edicion, w: u32, h: u32, lz: (u32, u32), marco: bool, tz: [u32; 4]) -> [u32; 4] {
    if !(marco && con_marco(e)) { return tz; } let (fw, fh) = (w as f64, h as f64); let (x, a, b, t) = margenes(e, fw, fh); let (x, a, b) = (x * t, a * t, b * t); let ig = e.p("frFit") > 0.5; let (cw, ch) = if ig { (lz.0 as f64, lz.1 as f64) } else { (fw, fh) };
    let sc = if ig { 1. } else { ((fw - 2. * x) / fw).min((fh - a - b) / fh).max(0.05) }; let cy = (b - a) * 0.5; let px = |v: f64| (v - cw / 2.) / sc + fw / 2.; let py = |v: f64| fh / 2. + (v - ch / 2. + cy) / sc;
    let lim = |a: f64, b: f64, m: u32| { let i = ((a - 3.).floor().max(0.) as u32).min(m - 1); (i, ((b + 3.).ceil().max(0.) as u32).clamp(i + 1, m) - i) };
    let (x0, w1) = lim(px(tz[0] as f64), px((tz[0] + tz[2]) as f64), w); let (y0, h1) = lim(py(tz[1] as f64), py((tz[1] + tz[3]) as f64), h); [x0, y0, w1, h1]
}
pub fn con_marco(e: &Edicion) -> bool { e.p("frStyle") > 0.5 && e.p("frThick") > 0.001 }
