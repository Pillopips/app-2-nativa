//! Abrir y guardar archivos: orientación, perfil de color (sRGB o P3) y datos EXIF.
use crate::gpu::R;
use image::{metadata::Orientation, DynamicImage, ImageDecoder, ImageReader};
use moxcms::{ColorProfile, Layout, TransformOptions};
use std::io::Cursor;

pub struct Foto { pub px: Vec<u8>, pub w: u32, pub h: u32, pub p3: bool }

/// Marca de los píxeles que manda Android ya descodificados (HEIC…): «E2PX», ancho, alto, P3 y los bytes RGBA.
const CRUDO: &[u8] = b"E2PX";

pub fn abre(b: &[u8]) -> R<Foto> {
    if b.starts_with(CRUDO) && b.len() > 16 {
        let n = |i: usize| u32::from_le_bytes(b[i..i + 4].try_into().unwrap()); let (w, h) = (n(4), n(8));
        if b.len() < 16 + w as usize * h as usize * 4 { return Err("foto incompleta".into()); }
        return Ok(Foto { px: b[16..16 + w as usize * h as usize * 4].to_vec(), w, h, p3: n(12) == 1 });
    }
    let err = |e: image::ImageError| format!("No se puede abrir la foto: {e}");
    let mut r = ImageReader::new(Cursor::new(b)).with_guessed_format().map_err(|e| e.to_string())?; r.no_limits(); let mut d = r.into_decoder().map_err(err)?;
    let icc = d.icc_profile().ok().flatten(); let o = d.orientation().unwrap_or(Orientation::NoTransforms);
    let mut im = DynamicImage::from_decoder(d).map_err(err)?; im.apply_orientation(o); let mut px = im.into_rgba8(); let (w, h) = px.dimensions();
    let mut p3 = false;
    if let Some(p) = icc.and_then(|i| ColorProfile::new_from_slice(&i).ok()) {
        let cerca = |q: &ColorProfile| { let a = [(p.red_colorant, q.red_colorant), (p.green_colorant, q.green_colorant), (p.blue_colorant, q.blue_colorant)]; a.iter().all(|(a, b)| (a.x - b.x).abs() < 0.004 && (a.y - b.y).abs() < 0.004 && (a.z - b.z).abs() < 0.004) };
        let (s, d) = (ColorProfile::new_srgb(), ColorProfile::new_display_p3());
        if cerca(&d) { p3 = true; } else if !cerca(&s) {              // otro perfil (AdobeRGB, ProPhoto…): se pasa a P3
            if let Ok(t) = p.create_transform_8bit(Layout::Rgba, &d, Layout::Rgba, TransformOptions::default()) { let n = w as usize * 4; for f in px.chunks_exact_mut(n) { let a = f.to_vec(); let _ = t.transform(&a, f); } p3 = true; }
        }
    }
    Ok(Foto { px: px.into_raw(), w, h, p3 })
}

/// Si la foto no cabe en la tarjeta gráfica, se reduce a la mitad las veces que haga falta.
pub fn cabe(mut f: Foto, max: u32) -> (Foto, bool) {
    let mut r = false;
    while f.w.max(f.h) > max {
        let (w, h) = (f.w / 2, f.h / 2); let mut o = vec![0u8; (w * h * 4) as usize]; let s = f.w as usize * 4;
        for y in 0..h as usize { for x in 0..w as usize { for c in 0..4 { let i = y * 2 * s + x * 8 + c; o[(y * w as usize + x) * 4 + c] = ((f.px[i] as u32 + f.px[i + 4] as u32 + f.px[i + s] as u32 + f.px[i + s + 4] as u32 + 2) / 4) as u8; } } }
        f = Foto { px: o, w, h, p3: f.p3 }; r = true;
    }
    (f, r)
}

/// Miniatura en JPG, sin tocar la gráfica: para la galería, al importar.
pub fn mini(b: &[u8], lado: u32) -> R<Vec<u8>> {
    let f = abre(b)?; let k = (lado as f32 / f.w.max(f.h) as f32).min(1.); let (w, h) = (((f.w as f32 * k).round() as u32).max(1), ((f.h as f32 * k).round() as u32).max(1)); let p3 = f.p3;
    let im = image::RgbaImage::from_raw(f.w, f.h, f.px).ok_or("foto incompleta")?; let mut px = if (w, h) == im.dimensions() { im } else { image::imageops::thumbnail(&im, w, h) }.into_raw();
    if p3 { if let Ok(t) = ColorProfile::new_display_p3().create_transform_8bit(Layout::Rgba, &ColorProfile::new_srgb(), Layout::Rgba, TransformOptions::default()) { let a = px.clone(); let _ = t.transform(&a, &mut px); } }
    let mut o = vec![]; jpeg_encoder::Encoder::new(&mut o, 84).encode(&px, w as u16, h as u16, jpeg_encoder::ColorType::Rgba).map_err(|e| e.to_string())?; Ok(o)
}
/// Cuándo se hizo la foto según ella misma, como 20261224183000. 0 si no lo dice.
pub fn fecha(b: &[u8]) -> u64 { (|| {
    let e = ImageReader::new(Cursor::new(b)).with_guessed_format().ok()?.into_decoder().ok()?.exif_metadata().ok()??; let le = e.starts_with(b"II");
    let r16 = |i: usize| e.get(i..i + 2).map(|v| if le { u16::from_le_bytes([v[0], v[1]]) } else { u16::from_be_bytes([v[0], v[1]]) }); let r32 = |i: usize| e.get(i..i + 4).map(|v| { let v = [v[0], v[1], v[2], v[3]]; (if le { u32::from_le_bytes(v) } else { u32::from_be_bytes(v) }) as usize });
    let busca = |o: usize, t: u16| -> Option<usize> { for k in 0..r16(o)? as usize { let i = o + 2 + k * 12; if r16(i)? == t { return r32(i + 8); } } None };
    let o = r32(4)?; let s = busca(o, 0x8769).and_then(|x| busca(x, 0x9003)).or_else(|| busca(o, 0x0132))?; let t: String = e.get(s..s + 19)?.iter().filter(|c| c.is_ascii_digit()).map(|c| *c as char).collect();
    if t.len() == 14 && !t.starts_with("0000") { t.parse().ok() } else { None }
})().unwrap_or(0) }

/// El bloque EXIF de la foto original, con la orientación puesta a «normal» (la foto ya sale derecha).
fn exif(b: &[u8]) -> Option<Vec<u8>> {
    if b.starts_with(CRUDO) { return None; }
    let mut e = ImageReader::new(Cursor::new(b)).with_guessed_format().ok()?.into_decoder().ok()?.exif_metadata().ok()??; let le = e.starts_with(b"II");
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
