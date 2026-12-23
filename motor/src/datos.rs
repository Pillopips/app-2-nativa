//! Tablas de la app: ajustes, filtros medidos de VSCO y looks. Son los mismos archivos que usa el iPhone (nativa/Resources).
use serde::Deserialize;
use std::{collections::{HashMap, HashSet}, sync::OnceLock};

pub const N: usize = 25 * 25 * 25 * 3;
macro_rules! rec { ($f:literal) => { include_bytes!(concat!("../../nativa/Resources/", $f)) } }
static VS: &[u8] = rec!("vslut.bin");
static CUSTOM: &[u8] = rec!("vslut_custom.bin");
static SUB: &[u8] = rec!("vsub.bin");

#[derive(Deserialize)] pub struct Ajuste { pub id: String, pub min: f32, pub max: f32, pub def: f32 }
#[derive(Deserialize)] pub struct Filtro { pub id: String, pub name: String, #[serde(default)] pub custom: Option<bool> }
#[derive(Deserialize, Clone)] pub struct Look { pub name: String, pub d: HashMap<String, f32> }
#[derive(Deserialize)] struct Sub { id: String, #[serde(default)] cal: bool }

pub struct Datos {
    pub ajustes: Vec<Ajuste>, pub idx: HashMap<String, usize>, pub filtros: Vec<Filtro>, pub looks: HashMap<String, Vec<Look>>,
    base: HashMap<String, usize>, sub: HashMap<String, (usize, bool)>, hdr: HashMap<String, Vec<Vec<f32>>>,
}

pub fn datos() -> &'static Datos {
    static D: OnceLock<Datos> = OnceLock::new();
    D.get_or_init(|| {
        let ajustes: Vec<Ajuste> = serde_json::from_slice(rec!("params.json")).expect("params");
        let filtros: Vec<Filtro> = serde_json::from_slice(rec!("filters.json")).expect("filters");
        let sub: Vec<Sub> = serde_json::from_slice(rec!("vsub.json")).expect("vsub");
        let mut looks: HashMap<String, Vec<Look>> = serde_json::from_slice(rec!("looks.json")).expect("looks");
        let ui: serde_json::Value = serde_json::from_slice(rec!("ui.json")).expect("ui");
        looks.insert("dream".into(), serde_json::from_value(ui["dzLooks"].clone()).unwrap_or_default());
        Datos {
            idx: ajustes.iter().enumerate().map(|(i, a)| (a.id.clone(), i)).collect(),
            base: filtros.iter().filter(|f| f.custom != Some(true)).enumerate().map(|(i, f)| (f.id.clone(), i)).collect(),
            sub: sub.into_iter().enumerate().map(|(i, s)| (s.id, (i, s.cal))).collect(),
            hdr: serde_json::from_slice::<HashMap<String, serde_json::Value>>(rec!("hdrbase.json")).unwrap_or_default().into_iter()
                .filter_map(|(k, v)| serde_json::from_value(v).ok().map(|v| (k, v))).collect(),
            ajustes, filtros, looks,
        }
    })
}

impl Datos {
    /// Tabla de color del filtro con Carácter y Calidez (−6…+6), interpolada entre las medidas en VSCO.
    pub fn tabla(&self, id: &str, car: f32, cal: f32) -> Option<Vec<u8>> {
        let f = self.filtros.iter().find(|f| f.id == id)?;
        if f.custom == Some(true) { return Some(CUSTOM[..N].to_vec()); }
        let k = *self.base.get(id)?; let b = &VS[k * N..(k + 1) * N];
        let Some(&(slot, con_cal)) = self.sub.get(id) else { return Some(b.to_vec()) };
        let r1 = |v: f32| ((v * 10.0).round() / 10.0).clamp(-6.0, 6.0);
        let (c, w) = (r1(car), if con_cal { r1(cal) } else { 0.0 });
        if c == 0.0 && w == 0.0 { return Some(b.to_vec()); }
        let mut wt = [0f32; 6]; let a = c.abs();           // [car−6, car−3, car+3, car+6, cal−6, cal+6]
        let (l, h) = if a <= 3.0 { (a / 3.0, 0.0) } else { ((6.0 - a) / 3.0, (a - 3.0) / 3.0) };
        if c < 0.0 { wt[1] = l; wt[0] = h } else if c > 0.0 { wt[2] = l; wt[3] = h }
        if w < 0.0 { wt[4] = -w / 6.0 } else if w > 0.0 { wt[5] = w / 6.0 }
        let t = &SUB[slot * 6 * N..(slot + 1) * 6 * N];
        Some((0..N).map(|i| { let b0 = b[i] as f32; let mut v = b0; for j in 0..6 { if wt[j] != 0.0 { v += wt[j] * (t[j * N + i] as f32 - b0); } } v.round().clamp(0.0, 255.0) as u8 }).collect())
    }
    pub fn subajustes(&self, id: &str) -> (bool, bool) { self.sub.get(id).map_or((false, false), |s| (true, s.1)) }
    pub fn look(&self, id: Option<&str>) -> Option<&Look> {
        let mut p = id?.strip_prefix("look:")?.splitn(2, ':'); let (k, n) = (p.next()?, p.next()?);
        self.looks.get(k)?.iter().find(|l| l.name == n)
    }
    /// Curva de la base del HDR para este filtro (la de «sin filtro» si no está medido).
    pub fn hdr_base(&self, id: Option<&str>) -> Vec<f32> {
        let n = id.and_then(|i| self.filtros.iter().find(|f| f.id == i)).map(|f| f.name.trim());
        let r = n.and_then(|n| self.hdr.get(n).or_else(|| self.hdr.get(n.split(' ').next().unwrap_or(n)))).or_else(|| self.hdr.get("sin filtro"));
        r.map(|r| r.concat()).filter(|r| r.len() == 63).unwrap_or_else(|| (0..63).map(|i| [0., 21., 33., 45., 57., 69., 81., 93., 105., 117., 129., 141., 153., 165., 177., 189., 201., 213., 225., 237., 255.][i % 21]).collect())
    }
}

pub fn colores_de_matiz() -> &'static HashSet<&'static str> {
    static S: OnceLock<HashSet<&'static str>> = OnceLock::new();
    S.get_or_init(|| ["leakHue", "leakAngle", "leakType", "leakSeed", "dustSeed", "shHue", "hiHue", "midHue", "dzMode", "dzAngle", "dzFocusPos", "dzTintHue", "dzGlowMode",
        "dzGlowHue", "dzHalHue", "dzGrainMode", "frStyle", "frThick", "frHue", "frSat", "frLum", "frRound", "frShadow", "frRough", "frSeed"].into())
}

pub fn json(n: &str) -> &'static str {
    let b: &[u8] = match n { "params" => rec!("params.json"), "filters" => rec!("filters.json"), "looks" => rec!("looks.json"), "ui" => rec!("ui.json"), "icons" => rec!("icons.json"), _ => b"{}" };
    std::str::from_utf8(b).unwrap_or("{}")
}
