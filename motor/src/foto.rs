//! Abrir y guardar archivos: orientación, perfil de color (sRGB o P3) y datos EXIF.
use crate::{crudo::{self, Crudo}, gpu::R};
use image::{metadata::Orientation, DynamicImage, ImageDecoder, ImageReader};
use moxcms::{ColorProfile, Layout, TransformOptions};
use std::io::Cursor;

pub struct Foto { pub px: Vec<u8>, pub w: u32, pub h: u32, pub p3: bool, pub hondo: Hondo }

/// Cómo va guardado cada píxel: 8 bits por color (lo normal), 10 bits, o 16 en coma flotante (los RAW).
#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Hondo { Ocho, Diez, Medio }
impl Hondo {
    pub fn bytes(self) -> usize { if self == Hondo::Medio { 8 } else { 4 } }
    /// `trama` = un desorden de menos de un escalón (solo en 10 bits).
    #[inline(always)] pub fn mete(self, c: [f32; 3], trama: f32) -> [u8; 8] {
        let mut o = [0u8; 8]; match self { Hondo::Medio => { for i in 0..3 { o[i * 2..i * 2 + 2].copy_from_slice(&half::f16::from_f32(c[i]).to_le_bytes()); } o[7] = 0x3c; }
            Hondo::Diez => { let q = |v: f32| (v * 1023. + 0.5 + trama).clamp(0., 1023.) as u32; o[..4].copy_from_slice(&(q(c[0]) | q(c[1]) << 10 | q(c[2]) << 20 | 3 << 30).to_le_bytes()); } Hondo::Ocho => { for i in 0..3 { o[i] = (c[i] * 255. + 0.5).clamp(0., 255.) as u8; } o[3] = 255; } } o
    }
    #[inline(always)] pub fn saca(self, b: &[u8]) -> [f32; 3] { match self { Hondo::Medio => std::array::from_fn(|i| half::f16::from_le_bytes([b[i * 2], b[i * 2 + 1]]).to_f32()), Hondo::Diez => { let v = u32::from_le_bytes([b[0], b[1], b[2], b[3]]); std::array::from_fn(|i| (v >> (10 * i) & 1023) as f32 / 1023.) } Hondo::Ocho => std::array::from_fn(|i| b[i] as f32 / 255.) } }
}
impl Foto { /// La misma, en 8 bits por color.
    pub fn en8(self) -> Foto { if self.hondo == Hondo::Ocho { return self; } let k = self.hondo.bytes(); Foto { px: self.px.chunks_exact(k).flat_map(|c| { let v = Hondo::Ocho.mete(self.hondo.saca(c), 0.); [v[0], v[1], v[2], 255] }).collect(), hondo: Hondo::Ocho, ..self } } }

/// Marca de los píxeles que manda Android ya descodificados (HEIC…): «E2PX», ancho, alto, P3 y los bytes RGBA.
const CRUDO: &[u8] = b"E2PX";

pub fn abre(b: &[u8]) -> R<Foto> {
    if crudo::es_raw(b) { return match Crudo::abre(b.to_vec().into()) { Ok(c) => Ok(c.entera()), Err(e) => de_camara(b).ok_or(e) }; }
    if b.starts_with(CRUDO) && b.len() > 16 {
        let n = |i: usize| u32::from_le_bytes(b[i..i + 4].try_into().unwrap()); let (w, h) = (n(4), n(8));
        if b.len() < 16 + w as usize * h as usize * 4 { return Err("foto incompleta".into()); }
        return Ok(Foto { px: b[16..16 + w as usize * h as usize * 4].to_vec(), w, h, p3: n(12) == 1, hondo: Hondo::Ocho });
    }
    if es_heif(b) { return abre_heif(b); }
    let err = |e: image::ImageError| format!("No se puede abrir la foto: {e}");
    let mut r = ImageReader::new(Cursor::new(b)).with_guessed_format().map_err(|e| e.to_string())?; r.no_limits(); let mut d = r.into_decoder().map_err(err)?;
    let icc = d.icc_profile().ok().flatten(); let o = d.orientation().unwrap_or(Orientation::NoTransforms);
    let mut im = DynamicImage::from_decoder(d).map_err(err)?; im.apply_orientation(o); let px = im.into_rgba8(); let (w, h) = px.dimensions(); Ok(con_perfil(px.into_raw(), w, h, icc))
}

/// Para los RAW que no se saben leer: el JPG grande que guarda dentro la cámara, girado como diga el RAW si él no lo dice.
pub fn de_camara(b: &[u8]) -> Option<Foto> {
    let j = crudo::jpg_de_camara(b)?; let f = abre(j).ok()?; let dice = ImageReader::with_format(Cursor::new(j), image::ImageFormat::Jpeg).into_decoder().ok()?.exif_metadata().ok().flatten().and_then(|e| Orientation::from_exif_chunk(&e)).is_some();
    if dice { return Some(f); } let mut im = DynamicImage::ImageRgba8(image::RgbaImage::from_raw(f.w, f.h, f.px)?); im.apply_orientation(Orientation::from_exif(crudo::giro(b))?); let px = im.into_rgba8(); let (w, h) = px.dimensions(); Some(Foto { px: px.into_raw(), w, h, p3: f.p3, hondo: Hondo::Ocho })
}

/// HEIC, HEIF y AVIF: por la marca del archivo, no por el nombre (el iPhone a veces manda un HEIC que se llama .jpg).
pub fn es_heif(b: &[u8]) -> bool { b.len() > 16 && &b[4..8] == b"ftyp" && [&b"heic"[..], b"heix", b"heim", b"heis", b"hevc", b"hevx", b"mif1", b"msf1", b"avif", b"avis"].contains(&&b[8..12]) }
/// El primer lector da lo mismo que el de referencia (libheif); el segundo sabe abrir lo que ese no (10 bits, 4:2:2, AVIF). La foto ya sale derecha.
fn abre_heif(b: &[u8]) -> R<Foto> {
    use zune_heic::{zune_core::bytestream::ZCursor, HeifDecoder}; let sin_susto = |f: &mut dyn FnMut() -> Option<Foto>| std::panic::catch_unwind(std::panic::AssertUnwindSafe(f)).ok().flatten();
    let icc = heif_datos(b).1;
    if let Some(f) = sin_susto(&mut || { let mut d = HeifDecoder::new(ZCursor::new(b)); let p = d.decode().ok()?; let (w, h) = (d.width()?, d.height()?); if w * h == 0 || p.len() % (w * h) != 0 { return None; }
        let px = match p.len() / (w * h) { 4 => p, 3 => p.chunks_exact(3).flat_map(|c| [c[0], c[1], c[2], 255]).collect(), 2 => p.chunks_exact(2).flat_map(|c| [c[0], c[0], c[0], c[1]]).collect(), 1 => p.iter().flat_map(|c| [*c, *c, *c, 255]).collect(), _ => return None };
        Some(con_perfil(px, w as u32, h as u32, icc.clone())) }) { return Ok(f); }
    let mut mal = String::from("el archivo está dañado o es de un tipo raro");
    sin_susto(&mut || match heifer::decode_rgba8(b, &Default::default()) { Ok(i) => Some(con_perfil(i.data, i.width, i.height, icc.clone())), Err(e) => { mal = e.to_string(); None } }).ok_or_else(|| format!("No se puede abrir la foto: {mal}"))
}
/// EXIF y perfil de color de un HEIC, sin abrir la imagen.
fn heif_datos(b: &[u8]) -> (Option<Vec<u8>>, Option<Vec<u8>>) {
    use zune_heic::{zune_core::bytestream::ZCursor, HeifDecoder};
    std::panic::catch_unwind(|| { let mut d = HeifDecoder::new(ZCursor::new(b)); let _ = d.decode_headers(); (d.exif_data().cloned(), d.icc_data().cloned()) }).unwrap_or((None, None))
}
/// El EXIF tal como viene (desde «II» o «MM»).
fn exif_crudo(b: &[u8]) -> Option<Vec<u8>> {
    if crudo::es_raw(b) { return crudo::exif(b); }
    if es_heif(b) { let e = heif_datos(b).0?; let i = e.windows(4).take(16).position(|v| v == b"II*\0" || v == b"MM\0*")?; return Some(e[i..].to_vec()); }
    ImageReader::new(Cursor::new(b)).with_guessed_format().ok()?.into_decoder().ok()?.exif_metadata().ok()?
}

fn con_perfil(mut px: Vec<u8>, w: u32, h: u32, icc: Option<Vec<u8>>) -> Foto {
    let mut p3 = false;
    if let Some(p) = icc.and_then(|i| ColorProfile::new_from_slice(&i).ok()) {
        let cerca = |q: &ColorProfile| { let a = [(p.red_colorant, q.red_colorant), (p.green_colorant, q.green_colorant), (p.blue_colorant, q.blue_colorant)]; a.iter().all(|(a, b)| (a.x - b.x).abs() < 0.004 && (a.y - b.y).abs() < 0.004 && (a.z - b.z).abs() < 0.004) };
        let (s, d) = (ColorProfile::new_srgb(), ColorProfile::new_display_p3());
        if cerca(&d) { p3 = true; } else if !cerca(&s) {              // otro perfil (AdobeRGB, ProPhoto…): se pasa a P3
            if let Ok(t) = p.create_transform_8bit(Layout::Rgba, &d, Layout::Rgba, TransformOptions::default()) { let n = w as usize * 4; for f in px.chunks_exact_mut(n) { let a = f.to_vec(); let _ = t.transform(&a, f); } p3 = true; }
        }
    }
    Foto { px, w, h, p3, hondo: Hondo::Ocho }
}

/// Si la foto no cabe en la tarjeta gráfica, se reduce a la mitad las veces que haga falta.
pub fn cabe(mut f: Foto, max: u32) -> (Foto, bool) {
    let mut r = false;
    while f.w.max(f.h) > max {
        let (w, h) = (f.w / 2, f.h / 2);
        if f.hondo != Hondo::Ocho { let k = f.hondo.bytes(); let s = f.w as usize * k; let mut o = Vec::with_capacity((w * h) as usize * k); for y in 0..h as usize { for x in 0..w as usize { let i = y * 2 * s + x * 2 * k; let v = [i, i + k, i + s, i + s + k].map(|i| f.hondo.saca(&f.px[i..])); o.extend_from_slice(&f.hondo.mete(std::array::from_fn(|c| (v[0][c] + v[1][c] + v[2][c] + v[3][c]) / 4.), 0.)[..k]); } } f = Foto { px: o, w, h, ..f }; r = true; continue; }
        let mut o = vec![0u8; (w * h * 4) as usize]; let s = f.w as usize * 4;
        for y in 0..h as usize { for x in 0..w as usize { for c in 0..4 { let i = y * 2 * s + x * 8 + c; o[(y * w as usize + x) * 4 + c] = ((f.px[i] as u32 + f.px[i + 4] as u32 + f.px[i + s] as u32 + f.px[i + s + 4] as u32 + 2) / 4) as u8; } } }
        f = Foto { px: o, w, h, p3: f.p3, hondo: Hondo::Ocho }; r = true;
    }
    (f, r)
}

/// Miniatura en JPG, sin tocar la gráfica: para la galería, al importar.
pub fn mini(b: &[u8], lado: u32) -> R<Vec<u8>> {
    let f = if crudo::es_raw(b) { match Crudo::abre(b.to_vec().into()) { Ok(c) => c.pequena(lado).en8(), Err(e) => de_camara(b).ok_or(e)? } } else { abre(b)? }; let k = (lado as f32 / f.w.max(f.h) as f32).min(1.); let (w, h) = (((f.w as f32 * k).round() as u32).max(1), ((f.h as f32 * k).round() as u32).max(1)); let p3 = f.p3;
    let im = image::RgbaImage::from_raw(f.w, f.h, f.px).ok_or("foto incompleta")?; let mut px = if (w, h) == im.dimensions() { im } else { image::imageops::thumbnail(&im, w, h) }.into_raw();
    if p3 { if let Ok(t) = ColorProfile::new_display_p3().create_transform_8bit(Layout::Rgba, &ColorProfile::new_srgb(), Layout::Rgba, TransformOptions::default()) { let a = px.clone(); let _ = t.transform(&a, &mut px); } }
    let mut o = vec![]; jpeg_encoder::Encoder::new(&mut o, 84).encode(&px, w as u16, h as u16, jpeg_encoder::ColorType::Rgba).map_err(|e| e.to_string())?; Ok(o)
}
/// Lo que la foto dice de sí misma: cámara, fecha, exposición y objetivo.
pub fn ficha(b: &[u8]) -> crate::texto::Ficha { std::panic::catch_unwind(|| if b.starts_with(CRUDO) { None } else { crudo::ficha(&exif_crudo(b)?) }).ok().flatten().unwrap_or_default() }
/// Cuándo se hizo la foto según ella misma, como 20261224183000. 0 si no lo dice.
pub fn fecha(b: &[u8]) -> u64 { (|| {
    let e = exif_crudo(b)?; let le = e.starts_with(b"II");
    let r16 = |i: usize| e.get(i..i + 2).map(|v| if le { u16::from_le_bytes([v[0], v[1]]) } else { u16::from_be_bytes([v[0], v[1]]) }); let r32 = |i: usize| e.get(i..i + 4).map(|v| { let v = [v[0], v[1], v[2], v[3]]; (if le { u32::from_le_bytes(v) } else { u32::from_be_bytes(v) }) as usize });
    let busca = |o: usize, t: u16| -> Option<usize> { for k in 0..r16(o)? as usize { let i = o + 2 + k * 12; if r16(i)? == t { return r32(i + 8); } } None };
    let o = r32(4)?; let s = busca(o, 0x8769).and_then(|x| busca(x, 0x9003)).or_else(|| busca(o, 0x0132))?; let t: String = e.get(s..s + 19)?.iter().filter(|c| c.is_ascii_digit()).map(|c| *c as char).collect();
    if t.len() == 14 && !t.starts_with("0000") { t.parse().ok() } else { None }
})().unwrap_or(0) }

/// El bloque EXIF de la foto original, con la orientación puesta a «normal» (la foto ya sale derecha).
fn exif(b: &[u8]) -> Option<Vec<u8>> {
    if b.starts_with(CRUDO) { return None; }
    let mut e = exif_crudo(b)?; let le = e.starts_with(b"II");
    let r16 = |e: &[u8], i: usize| e.get(i..i + 2).map(|v| if le { u16::from_le_bytes([v[0], v[1]]) } else { u16::from_be_bytes([v[0], v[1]]) });
    let r32 = |e: &[u8], i: usize| e.get(i..i + 4).map(|v| { let v = [v[0], v[1], v[2], v[3]]; if le { u32::from_le_bytes(v) } else { u32::from_be_bytes(v) } });
    let o = r32(&e, 4)? as usize; for k in 0..r16(&e, o)? as usize { let i = o + 2 + k * 12; if r16(&e, i)? == 0x112 { let v = if le { [1, 0] } else { [0, 1] }; e.get_mut(i + 8..i + 10)?.copy_from_slice(&v); } }
    (e.len() < 65000).then_some(e)
}

pub fn guarda(px: &[u8], w: u32, h: u32, p3: bool, png: bool, q: u8, orig: &[u8]) -> R<Vec<u8>> {
    let icc = if p3 { ColorProfile::new_display_p3().encode().ok() } else { None }; let mut o = Vec::new();
    if png {
        use image::{codecs::png::{CompressionType, FilterType, PngEncoder}, ExtendedColorType, ImageEncoder};
        let mut e = PngEncoder::new_with_quality(&mut o, CompressionType::Fast, FilterType::Adaptive); if let Some(i) = icc { let _ = e.set_icc_profile(i); }
        e.write_image(px, w, h, ExtendedColorType::Rgb8).map_err(|e| e.to_string())?; return Ok(o);
    }
    if w > 65535 || h > 65535 { return Err("La foto es demasiado grande para un JPG".into()); }
    let mut e = jpeg_encoder::Encoder::new(&mut o, q); e.set_sampling_factor(if q >= 90 { jpeg_encoder::SamplingFactor::F_1_1 } else { jpeg_encoder::SamplingFactor::F_2_2 });
    if let Some(x) = exif(orig) { let mut s = b"Exif\0\0".to_vec(); s.extend(x); let _ = e.add_app_segment(1, s); } if let Some(i) = icc { let _ = e.add_icc_profile(&i); }
    e.encode(px, w as u16, h as u16, jpeg_encoder::ColorType::Rgb).map_err(|e| e.to_string())?; Ok(o)
}

/// Una foto para poner encima de otra (capa o toma): derecha, en sRGB, a lo sumo de `lado` píxeles, en JPG (LayerImages.store).
pub fn para_capa(b: &[u8], lado: u32, calidad: u8) -> R<Vec<u8>> {
    let f = abre(b)?.en8(); let k = (lado as f32 / f.w.max(f.h) as f32).min(1.); let (w, h) = (((f.w as f32 * k).round() as u32).max(1), ((f.h as f32 * k).round() as u32).max(1)); let p3 = f.p3;
    let im = image::RgbaImage::from_raw(f.w, f.h, f.px).ok_or("foto incompleta")?; let mut px = if (w, h) == im.dimensions() { im } else { image::imageops::resize(&im, w, h, image::imageops::FilterType::Triangle) }.into_raw();
    if p3 { if let Ok(t) = ColorProfile::new_display_p3().create_transform_8bit(Layout::Rgba, &ColorProfile::new_srgb(), Layout::Rgba, TransformOptions::default()) { let n = w as usize * 4; for f in px.chunks_exact_mut(n) { let a = f.to_vec(); let _ = t.transform(&a, f); } } }
    let mut o = vec![]; let mut e = jpeg_encoder::Encoder::new(&mut o, calidad); e.set_sampling_factor(jpeg_encoder::SamplingFactor::F_1_1); e.encode(&px, w as u16, h as u16, jpeg_encoder::ColorType::Rgba).map_err(|e| e.to_string())?; Ok(o)
}
