//! La tarjeta gráfica: texturas y las pasadas de cálculo. Los sombreadores de `shaders/` salen de los del iPhone (ver `traductor/`).
use std::{borrow::Cow, collections::HashMap, sync::{Arc, Mutex, OnceLock}};
use wgpu::*;

pub type R<T> = Result<T, String>;
const F16: TextureFormat = TextureFormat::Rgba16Float;

/// Primer fallo de la gráfica (un sombreador que no compila, sin memoria…): se devuelve al leer el resultado, para no enseñar una foto en negro.
static FALLO: Mutex<Option<String>> = Mutex::new(None);

macro_rules! sombras { ($($n:literal),* $(,)?) => { &[$(($n, include_str!(concat!("../shaders/", $n, ".wgsl")))),*] } }
static WGSL: &[(&str, &str)] = sombras!["develop", "developM", "developB", "developP", "developD", "capas", "grainNoise", "grainBlur", "grainFinal", "dreamPeak", "dreamBake", "fxPhoto", "maskFit", "maskCoef",
    "maskFine", "fxPrep", "fxMask", "ghostMask", "ghostCut", "ghostFill", "dreamLight", "dreamTone", "dreamColor", "d2Light", "d2Bright", "d2Split", "d2Color",
    "ghostPut", "impPeakY", "impSky", "hairLike", "hairEdge", "hairPut", "impBright", "impSpeck", "impMoon", "impFar", "impInk", "impLights", "fxMean", "impCut",
    "impOwn", "impMove", "impJoin", "impPaper", "fxBoxRow", "fxBoxCol", "fxFinal"];

#[derive(Clone)]
pub struct Tex { pub t: Texture, pub v: TextureView, pub w: u32, pub h: u32 }

struct Kernel { pipe: ComputePipeline, tablas: Option<Buffer>, tex: Vec<(u32, bool)>, bufs: Vec<u32>, smp: Vec<Sampler>, lay: Vec<BindGroupLayout>, tiled: bool, line: bool }

/// Por dónde vuelven los píxeles al procesador. Se guarda de una vez para otra: pedir memoria nueva en cada vista cuesta mucho en un móvil.
struct Lector { n: u64, a: Buffer, b: Buffer, propia: Option<propia::Memoria> }

/// En algunas gráficas de móvil la memoria que da wgpu para leer va sin caché, y copiar de ahí es lentísimo. Si hay otra con caché, se pide a mano.
#[cfg(not(target_vendor = "apple"))]
mod propia {
    use ash::vk; use wgpu::{hal::api::Vulkan, *};
    pub struct Memoria { ptr: *const u8, mem: vk::DeviceMemory }
    unsafe impl Send for Memoria {}
    const VE: vk::MemoryPropertyFlags = vk::MemoryPropertyFlags::HOST_VISIBLE; const CACHE: vk::MemoryPropertyFlags = vk::MemoryPropertyFlags::HOST_CACHED; const JUNTA: vk::MemoryPropertyFlags = vk::MemoryPropertyFlags::HOST_COHERENT;
    /// (tipos de memoria con caché, si wgpu ya usa una de ellas)
    pub fn tipos(a: &Adapter) -> (Vec<u32>, bool) {
        let Some(h) = (unsafe { a.as_hal::<Vulkan>() }) else { return (vec![], true) }; let p = unsafe { h.shared_instance().raw_instance().get_physical_device_memory_properties(h.raw_physical_device()) };
        let t = &p.memory_types[..p.memory_type_count as usize]; let v = (0..t.len() as u32).filter(|i| t[*i as usize].property_flags.contains(VE | CACHE)).collect(); (v, t.iter().any(|t| t.property_flags.contains(VE | CACHE | JUNTA)))
    }
    pub fn crea(dev: &Device, tipos: &[u32], size: u64) -> Option<(Buffer, Memoria)> { unsafe {
        let h = dev.as_hal::<Vulkan>()?; let d = h.raw_device(); let vb = d.create_buffer(&vk::BufferCreateInfo::default().size(size).usage(vk::BufferUsageFlags::TRANSFER_DST).sharing_mode(vk::SharingMode::EXCLUSIVE), None).ok()?;
        let r = d.get_buffer_memory_requirements(vb); let mal = |m: Option<vk::DeviceMemory>| { d.destroy_buffer(vb, None); if let Some(m) = m { d.free_memory(m, None); } None::<(Buffer, Memoria)> };
        let Some(t) = tipos.iter().copied().find(|t| r.memory_type_bits & (1 << t) != 0) else { return mal(None) }; let Ok(mem) = d.allocate_memory(&vk::MemoryAllocateInfo::default().allocation_size(r.size).memory_type_index(t), None) else { return mal(None) };
        if d.bind_buffer_memory(vb, mem, 0).is_err() { return mal(Some(mem)); } let Ok(ptr) = d.map_memory(mem, 0, vk::WHOLE_SIZE, vk::MemoryMapFlags::empty()) else { return mal(Some(mem)) };
        let hb = wgpu::hal::vulkan::Buffer::from_raw_managed(vb, mem, 0, r.size); drop(h);      // desde aquí la suelta wgpu
        Some((dev.create_buffer_from_hal::<Vulkan>(hb, &BufferDescriptor { label: Some("lectura"), size, usage: BufferUsages::COPY_DST, mapped_at_creation: false }), Memoria { ptr: ptr as *const u8, mem }))
    } }
    impl Memoria {
        /// Lo que ha escrito la gráfica, ya terminado el trabajo.
        pub fn lee(&self, dev: &Device, n: usize) -> Result<&[u8], String> { unsafe {
            let h = dev.as_hal::<Vulkan>().ok_or("sin Vulkan")?; h.raw_device().invalidate_mapped_memory_ranges(&[vk::MappedMemoryRange::default().memory(self.mem).offset(0).size(vk::WHOLE_SIZE)]).map_err(|e| e.to_string())?; Ok(std::slice::from_raw_parts(self.ptr, n))
        } }
    }
    /// Que lo copiado se vea desde el procesador (va en su propia lista de órdenes: wgpu no deja mezclarlas).
    pub fn barrera(dev: &Device) -> Option<CommandBuffer> { unsafe {
        let h = dev.as_hal::<Vulkan>()?; let d = h.raw_device().clone(); drop(h); let mut e = dev.create_command_encoder(&Default::default());
        e.as_hal_mut::<Vulkan, _, _>(|c| if let Some(c) = c { d.cmd_pipeline_barrier(c.raw_handle(), vk::PipelineStageFlags::TRANSFER, vk::PipelineStageFlags::HOST, vk::DependencyFlags::empty(), &[vk::MemoryBarrier::default().src_access_mask(vk::AccessFlags::TRANSFER_WRITE).dst_access_mask(vk::AccessFlags::HOST_READ)], &[], &[]) });
        Some(e.finish())
    } }
}
#[cfg(target_vendor = "apple")]
mod propia {
    use wgpu::*;
    pub struct Memoria;
    pub fn tipos(_: &Adapter) -> (Vec<u32>, bool) { (vec![], true) }
    pub fn crea(_: &Device, _: &[u32], _: u64) -> Option<(Buffer, Memoria)> { None }
    impl Memoria { pub fn lee(&self, _: &Device, _: usize) -> Result<&[u8], String> { Err("no".into()) } }
    pub fn barrera(_: &Device) -> Option<CommandBuffer> { None }
}

pub struct Gpu {
    pub dev: Device, pub q: Queue, pub info: AdapterInfo, pub max_tex: u32,
    kernels: Mutex<HashMap<String, Arc<Kernel>>>, meta: serde_json::Value,
    util: Mutex<HashMap<&'static str, Arc<ComputePipeline>>>, util_mod: ShaderModule, util_lay: [BindGroupLayout; 2], lin: Sampler,
    vacia: Tex, vacia3d: Tex, vacia_arr: Tex, tira: [Tex; 3], paso: Mutex<Vec<(u32, Tex)>>, lector: Mutex<Option<Lector>>, con_cache: Vec<u32>, pub lectura: &'static str,
}

/// Trozo de la salida que se calcula: esquina, tamaño de la salida entera y si la foto de entrada está en P3.
#[derive(Clone, Copy, Default)]
pub struct Trozo { pub x: u32, pub y: u32, pub w: u32, pub h: u32, pub p3: bool }

pub fn gpu() -> R<&'static Gpu> {
    static G: OnceLock<R<Gpu>> = OnceLock::new();
    G.get_or_init(Gpu::nueva).as_ref().map_err(|e| e.clone())
}

fn muestreo(dev: &Device, s: &str) -> Sampler {
    let lin = |k: &str, d: FilterMode| if s.contains(&format!("{k}filter::linear")) { FilterMode::Linear } else if s.contains(&format!("{k}filter::nearest")) { FilterMode::Nearest } else { d };
    let base = if s.contains(", filter::linear") { FilterMode::Linear } else { FilterMode::Nearest };
    let adr = if s.contains("address::repeat") { AddressMode::Repeat } else { AddressMode::ClampToEdge };
    dev.create_sampler(&SamplerDescriptor {
        address_mode_u: adr, address_mode_v: adr, address_mode_w: adr,
        mag_filter: lin("mag_", base), min_filter: lin("min_", base),
        mipmap_filter: if s.contains("mip_filter::linear") { MipmapFilterMode::Linear } else { MipmapFilterMode::Nearest }, ..Default::default()
    })
}

impl Gpu {
    fn nueva() -> R<Gpu> {
        // Vulkan primero (Android y casi cualquier PC); DirectX 12 si no lo hay
        let mut last = String::new();
        for b in [Backends::VULKAN, Backends::DX12, Backends::METAL] {
            if let Ok(v) = std::env::var("EDITOR2_GPU") { if !format!("{b:?}").to_lowercase().contains(&v.to_lowercase()) { continue; } }
            let inst = Instance::new(InstanceDescriptor { backends: b, ..InstanceDescriptor::new_without_display_handle() });
            match pollster::block_on(inst.request_adapter(&RequestAdapterOptions { power_preference: PowerPreference::HighPerformance, ..Default::default() })) {
                Ok(a) => match Self::con(a) { Ok(g) => return Ok(g), Err(e) => last = e },
                Err(e) => last = e.to_string(),
            }
        }
        Err(format!("No hay una tarjeta gráfica que sirva: {last}"))
    }

    fn con(a: Adapter) -> R<Gpu> {
        let l = a.limits();
        let lim = Limits {
            max_texture_dimension_2d: l.max_texture_dimension_2d, max_buffer_size: l.max_buffer_size,
            max_storage_buffer_binding_size: l.max_storage_buffer_binding_size, ..Limits::default()
        };
        // EDITOR2_LECTURA = «propia» o «normal», para probar los dos caminos
        let (mut con_cache, normal) = propia::tipos(&a); let pide = std::env::var("EDITOR2_LECTURA").unwrap_or_default(); let lectura = if (normal && pide != "propia") || pide == "normal" { con_cache.clear(); if normal { "con caché" } else { "sin caché" } } else if con_cache.is_empty() { "sin caché" } else { "con caché, a mano" };
        let (dev, q) = pollster::block_on(a.request_device(&DeviceDescriptor { required_limits: lim, memory_hints: MemoryHints::MemoryUsage, ..Default::default() })).map_err(|e| e.to_string())?;
        dev.on_uncaptured_error(Arc::new(|e| { let m = e.to_string(); eprintln!("GPU: {m}"); FALLO.lock().unwrap_or_else(|p| p.into_inner()).get_or_insert(m); }));
        let mk = |w, h, n, dim, usage| {
            let t = dev.create_texture(&TextureDescriptor { label: None, size: Extent3d { width: w, height: h, depth_or_array_layers: n }, mip_level_count: 1, sample_count: 1, dimension: dim, format: F16, usage, view_formats: &[], texture_binding_view_dimension: None });
            let v = t.create_view(&TextureViewDescriptor { dimension: Some(if dim == TextureDimension::D3 { TextureViewDimension::D3 } else if n > 1 { TextureViewDimension::D2Array } else { TextureViewDimension::D2 }), ..Default::default() });
            Tex { t, v, w, h }
        };
        let rd = TextureUsages::TEXTURE_BINDING;
        let util_mod = dev.create_shader_module(ShaderModuleDescriptor { label: Some("util"), source: ShaderSource::Wgsl(include_str!("../shaders/util.wgsl").into()) });
        let ent = |b, ty| BindGroupLayoutEntry { binding: b, visibility: ShaderStages::COMPUTE, ty, count: None };
        let tx = BindingType::Texture { sample_type: TextureSampleType::Float { filterable: true }, view_dimension: TextureViewDimension::D2, multisampled: false };
        let st = BindingType::StorageTexture { access: StorageTextureAccess::WriteOnly, format: F16, view_dimension: TextureViewDimension::D2 };
        let bf = |ro| BindingType::Buffer { ty: BufferBindingType::Storage { read_only: ro }, has_dynamic_offset: false, min_binding_size: None };
        let lay = |e: &[BindGroupLayoutEntry]| dev.create_bind_group_layout(&BindGroupLayoutDescriptor { label: None, entries: e });
        let util_lay = [lay(&[ent(0, tx), ent(1, st), ent(2, bf(true)), ent(3, BindingType::Sampler(SamplerBindingType::Filtering))]), lay(&[ent(0, tx), ent(2, bf(true)), ent(4, bf(false))])];
        Ok(Gpu {
            info: a.get_info(), max_tex: l.max_texture_dimension_2d, kernels: Default::default(), util: Default::default(),
            meta: serde_json::from_str(include_str!("../shaders/kernels.json")).map_err(|e| e.to_string())?,
            lin: muestreo(&dev, "coord, filter::linear"), util_mod, util_lay,
            vacia: mk(1, 1, 1, TextureDimension::D2, rd), vacia3d: mk(1, 1, 1, TextureDimension::D3, rd), vacia_arr: mk(1, 1, 6, TextureDimension::D2, rd),
            tira: std::array::from_fn(|_| mk(1, 1, 1, TextureDimension::D2, TextureUsages::STORAGE_BINDING)), paso: Default::default(), lector: Mutex::new(None), con_cache, lectura, dev, q,
        })
    }

    pub fn nombre(&self) -> String { format!("{} · {:?}", self.info.name, self.info.backend) }

    // ---------- texturas ----------
    pub fn tex(&self, w: u32, h: u32) -> Tex { self.tex_n(w, h, 1, 1, F16) }
    /// Texturas de paso (lo que hay entre las dos mitades de un desenfoque…): se reutilizan, porque pedir memoria nueva en cada pasada cuesta en un móvil.
    /// `n` distingue las que se usan a la vez. Cada lista de órdenes escribe la suya antes de leerla, así que da igual quién la usó antes.
    fn de_paso(&self, w: u32, h: u32, n: u32) -> Tex {
        if w as u64 * h as u64 > 3_500_000 { return self.tex(w, h); } let mut l = self.paso.lock().unwrap_or_else(|p| p.into_inner());
        if let Some(i) = l.iter().position(|(k, t)| *k == n && t.w == w.max(1) && t.h == h.max(1)) { let x = l.remove(i); l.push(x.clone()); return x.1; }
        let t = self.tex(w, h); if l.len() > 13 { l.remove(0); } l.push((n, t.clone())); t
    }
    /// Suelta las texturas de paso (después de exportar, o al cerrar la foto).
    pub fn suelta(&self) { self.paso.lock().unwrap_or_else(|p| p.into_inner()).clear(); }
    pub fn tex_mips(&self, w: u32, h: u32) -> Tex { self.tex_n(w, h, 1, 32 - w.max(h).leading_zeros(), F16) }
    pub fn tex_n(&self, w: u32, h: u32, capas: u32, mips: u32, f: TextureFormat) -> Tex {
        let (w, h) = (w.max(1), h.max(1));
        let mut usage = TextureUsages::TEXTURE_BINDING | TextureUsages::COPY_DST | TextureUsages::COPY_SRC;
        if f == F16 { usage |= TextureUsages::STORAGE_BINDING; }
        let t = self.dev.create_texture(&TextureDescriptor { label: None, size: Extent3d { width: w, height: h, depth_or_array_layers: capas }, mip_level_count: mips, sample_count: 1, dimension: TextureDimension::D2, format: f, usage, view_formats: &[], texture_binding_view_dimension: None });
        let v = t.create_view(&TextureViewDescriptor { dimension: Some(if capas > 1 { TextureViewDimension::D2Array } else { TextureViewDimension::D2 }), ..Default::default() });
        Tex { t, v, w, h }
    }
    /// Foto de 8 bits tal cual (4 bytes por píxel).
    pub fn sube8(&self, px: &[u8], w: u32, h: u32) -> Tex {
        let t = self.tex_n(w, h, 1, 1, TextureFormat::Rgba8Unorm);
        self.escribe(&t, px, 4, w, h);
        t
    }
    /// La foto entera, con los bits por color que traiga.
    pub fn sube_foto(&self, f: &crate::foto::Foto) -> Tex {
        use crate::foto::Hondo; let t = self.tex_n(f.w, f.h, 1, 1, match f.hondo { Hondo::Ocho => TextureFormat::Rgba8Unorm, Hondo::Diez => TextureFormat::Rgb10a2Unorm, Hondo::Medio => F16 });
        self.escribe(&t, &f.px, f.hondo.bytes() as u32, f.w, f.h); t
    }
    pub fn escribe(&self, t: &Tex, px: &[u8], bpp: u32, w: u32, h: u32) {
        // por franjas: así no hace falta otra copia entera de la foto en memoria
        let filas = (32 << 20) / (w * bpp).max(1); let filas = filas.clamp(1, h);
        let mut y = 0;
        while y < h {
            let n = filas.min(h - y); let o = (y * w * bpp) as usize;
            self.q.write_texture(TexelCopyTextureInfo { texture: &t.t, mip_level: 0, origin: Origin3d { x: 0, y, z: 0 }, aspect: TextureAspect::All },
                &px[o..o + (n * w * bpp) as usize], TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(w * bpp), rows_per_image: None }, Extent3d { width: w, height: n, depth_or_array_layers: 1 });
            self.q.submit([]); y += n;
        }
    }
    /// Unas cuantas filas de una textura de 8 bits.
    pub fn escribe_filas(&self, t: &Tex, px: &[u8], y: u32, n: u32) { self.q.write_texture(TexelCopyTextureInfo { texture: &t.t, mip_level: 0, origin: Origin3d { x: 0, y, z: 0 }, aspect: TextureAspect::All }, px, TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(t.w * 4), rows_per_image: None }, Extent3d { width: t.w, height: n, depth_or_array_layers: 1 }); }
    /// Imagen de 8 bits con todos sus niveles de detalle, hechos en el procesador (la mitad cada vez).
    pub fn sube_niveles(&self, mut a: Vec<u8>, w: u32, h: u32, max: u32) -> Tex {
        let n = (32 - w.max(h).leading_zeros()).min(max); let t = self.tex_n(w, h, 1, n, TextureFormat::Rgba8Unorm); let (mut w, mut h) = (w, h); self.escribe(&t, &a, 4, w, h);
        for l in 1..n {
            let (o, p, m, k) = (w as usize, h as usize, (w / 2).max(1) as usize, (h / 2).max(1) as usize); let mut b = vec![0u8; m * k * 4]; let eje = |i: usize, de: usize, a: usize| { let c = (i as f32 + 0.5) * de as f32 / a as f32 - 0.5; let f = c.floor(); ((f.max(0.) as usize).min(de - 1), (f as usize + 1).min(de - 1), c - f) };
            let xs: Vec<_> = (0..m).map(|x| eje(x, o, m)).collect();
            for (y, fila) in b.chunks_exact_mut(m * 4).enumerate() { let (y0, y1, fy) = eje(y, p, k); for (d, (x0, x1, fx)) in fila.chunks_exact_mut(4).zip(&xs) { for c in 0..4 { let v = |x: usize, y: usize| a[(y * o + x) * 4 + c] as f32; let s = v(*x0, y0) * (1. - fx) + v(*x1, y0) * fx; let i = v(*x0, y1) * (1. - fx) + v(*x1, y1) * fx; d[c] = (s * (1. - fy) + i * fy + 0.5) as u8; } } }
            self.q.write_texture(TexelCopyTextureInfo { mip_level: l, ..t.t.as_image_copy() }, &b, TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(m as u32 * 4), rows_per_image: None }, Extent3d { width: m as u32, height: k as u32, depth_or_array_layers: 1 }); a = b; w = m as u32; h = k as u32;
        }
        t
    }
    pub fn sube_f(&self, a: &[f32], w: u32, h: u32) -> Tex {
        let t = self.tex(w, h); let b: Vec<half::f16> = a.iter().map(|v| half::f16::from_f32(v.clamp(-1000.0, 1000.0))).collect();
        self.escribe(&t, bytemuck::cast_slice(&b), 8, w, h); t
    }
    /// Tabla de color de 25×25×25.
    pub fn tabla(&self, rgb: &[u8]) -> Tex {
        let n = 25u32; let mut a = Vec::with_capacity(rgb.len() / 3 * 4);
        for c in rgb.chunks_exact(3) { a.extend_from_slice(&[c[0], c[1], c[2], 255]); }
        let t = self.dev.create_texture(&TextureDescriptor { label: None, size: Extent3d { width: n, height: n, depth_or_array_layers: n }, mip_level_count: 1, sample_count: 1, dimension: TextureDimension::D3, format: TextureFormat::Rgba8Unorm, usage: TextureUsages::TEXTURE_BINDING | TextureUsages::COPY_DST, view_formats: &[], texture_binding_view_dimension: None });
        self.q.write_texture(t.as_image_copy(), &a, TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(n * 4), rows_per_image: Some(n) }, Extent3d { width: n, height: n, depth_or_array_layers: n });
        let v = t.create_view(&Default::default()); Tex { t, v, w: n, h: n }
    }

    // ---------- pasadas ----------
    fn kernel(&self, n: &str) -> R<Arc<Kernel>> {
        if let Some(k) = self.kernels.lock().unwrap().get(n) { return Ok(k.clone()); }
        let src = WGSL.iter().find(|x| x.0 == n).ok_or(format!("falta {n}"))?.1; let m = &self.meta[n];
        let nums = |v: &serde_json::Value| -> Vec<u32> { let mut a: Vec<u32> = v.as_object().map(|o| o.keys().filter_map(|k| k.parse().ok()).collect()).unwrap_or_default(); a.sort(); a };
        let mut e0 = vec![]; let mut tex = vec![];
        for i in nums(&m["tex"]) {
            let d = &m["tex"][i.to_string()]; let wr = d[1] == "write"; tex.push((i, wr));
            let dim = match d[0].as_str().unwrap_or("") { "texture3d" => TextureViewDimension::D3, "texture2d_array" => TextureViewDimension::D2Array, _ => TextureViewDimension::D2 };
            e0.push(BindGroupLayoutEntry { binding: i, visibility: ShaderStages::COMPUTE, count: None, ty: if wr { BindingType::StorageTexture { access: StorageTextureAccess::WriteOnly, format: F16, view_dimension: dim } }
                else { BindingType::Texture { sample_type: TextureSampleType::Float { filterable: true }, view_dimension: dim, multisampled: false } } });
        }
        let bufs = nums(&m["buf"]);
        // las tablas fijas del sombreador (hueco 15): se suben una vez
        let mut tablas: Vec<f32> = m["tablas"].as_array().map(|a| a.iter().map(|v| v.as_f64().unwrap_or(0.) as f32).collect()).unwrap_or_default(); tablas.resize(tablas.len().next_multiple_of(4), 0.);
        let tablas = (!tablas.is_empty()).then(|| wgpu::util::DeviceExt::create_buffer_init(&self.dev, &util::BufferInitDescriptor { label: Some("tablas"), contents: bytemuck::cast_slice(&tablas), usage: BufferUsages::STORAGE }));
        let e1: Vec<_> = bufs.iter().chain(tablas.iter().map(|_| &15)).map(|b| BindGroupLayoutEntry { binding: *b, visibility: ShaderStages::COMPUTE, count: None, ty: BindingType::Buffer { ty: BufferBindingType::Storage { read_only: true }, has_dynamic_offset: false, min_binding_size: None } }).collect();
        let smp: Vec<Sampler> = m["smp"].as_array().map(|a| a.iter().map(|s| muestreo(&self.dev, s.as_str().unwrap_or(""))).collect()).unwrap_or_default();
        let e2: Vec<_> = (0..smp.len() as u32).map(|b| BindGroupLayoutEntry { binding: b, visibility: ShaderStages::COMPUTE, count: None, ty: BindingType::Sampler(SamplerBindingType::Filtering) }).collect();
        let tiled = m["tiled"] == true;
        let e3 = [BindGroupLayoutEntry { binding: 0, visibility: ShaderStages::COMPUTE, count: None, ty: BindingType::Buffer { ty: BufferBindingType::Uniform, has_dynamic_offset: false, min_binding_size: None } }];
        let mk = |e: &[BindGroupLayoutEntry]| self.dev.create_bind_group_layout(&BindGroupLayoutDescriptor { label: Some(n), entries: e });
        let mut lay = vec![mk(&e0), mk(&e1), mk(&e2)]; if tiled { lay.push(mk(&e3)); }
        let refs: Vec<Option<&BindGroupLayout>> = lay.iter().map(Some).collect();
        let pl = self.dev.create_pipeline_layout(&PipelineLayoutDescriptor { label: Some(n), bind_group_layouts: &refs, ..Default::default() });
        // sin comprobaciones extra de límites: son los mismos sombreadores que ya corren en el iPhone
        let module = unsafe { self.dev.create_shader_module_trusted(ShaderModuleDescriptor { label: Some(n), source: ShaderSource::Wgsl(Cow::Borrowed(src)) }, ShaderRuntimeChecks::unchecked()) };
        let pipe = self.dev.create_compute_pipeline(&ComputePipelineDescriptor { label: Some(n), layout: Some(&pl), module: &module, entry_point: Some("main"), compilation_options: PipelineCompilationOptions { zero_initialize_workgroup_memory: false, ..Default::default() }, cache: None });
        let k = Arc::new(Kernel { pipe, tablas, tex, bufs, smp, lay, tiled, line: m["line"] == true });
        self.kernels.lock().unwrap().insert(n.into(), k.clone()); Ok(k)
    }

    /// Qué texturas escribe un kernel y qué números de FXU mira (los calcula el traductor).
    pub fn sabe(&self, n: &str) -> (Vec<usize>, Vec<usize>) {
        let m = &self.meta[n]; let mut o: Vec<usize> = m["tex"].as_object().map(|o| o.iter().filter(|(_, d)| d[1] == "write").filter_map(|(k, _)| k.parse().ok()).collect()).unwrap_or_default(); o.sort();
        (o, m["usa"].as_array().map(|a| a.iter().filter_map(|v| v.as_u64().map(|v| v as usize)).collect()).unwrap_or_default())
    }
    /// Un sombreador del iPhone. `ts` = texturas en el orden de sus huecos; `bs` = datos en el orden de los suyos.
    pub fn run(&self, e: &mut CommandEncoder, n: &str, ts: &[Option<&Tex>], bs: &[&[u8]], w: u32, h: u32, tz: Trozo) -> R<()> {
        use wgpu::util::DeviceExt;
        let k = self.kernel(n)?; let mut tira = self.tira.iter();
        let t: Vec<BindGroupEntry> = k.tex.iter().map(|(i, wr)| BindGroupEntry { binding: *i, resource: BindingResource::TextureView(match ts.get(*i as usize).copied().flatten() {
            Some(t) => &t.v, None if *wr => &tira.next().unwrap().v,
            None => match self.meta[n]["tex"][i.to_string()][0].as_str() { Some("texture3d") => &self.vacia3d.v, Some("texture2d_array") => &self.vacia_arr.v, _ => &self.vacia.v } }) }).collect();
        let bufs: Vec<Buffer> = bs.iter().map(|b| self.dev.create_buffer_init(&util::BufferInitDescriptor { label: None, contents: b, usage: BufferUsages::STORAGE })).collect();
        let b: Vec<BindGroupEntry> = k.bufs.iter().map(|i| BindGroupEntry { binding: *i, resource: bufs[*i as usize].as_entire_binding() }).chain(k.tablas.iter().map(|t| BindGroupEntry { binding: 15, resource: t.as_entire_binding() })).collect();
        let s: Vec<BindGroupEntry> = k.smp.iter().enumerate().map(|(i, s)| BindGroupEntry { binding: i as u32, resource: BindingResource::Sampler(s) }).collect();
        let bg = |l, e: &[BindGroupEntry]| self.dev.create_bind_group(&BindGroupDescriptor { label: None, layout: l, entries: e });
        let mut g = vec![bg(&k.lay[0], &t), bg(&k.lay[1], &b), bg(&k.lay[2], &s)];
        if k.tiled {
            let u = [tz.x, tz.y, 0, 0, if tz.w > 0 { tz.w } else { w }, if tz.h > 0 { tz.h } else { h }, tz.p3 as u32, 0];
            let ub = self.dev.create_buffer_init(&util::BufferInitDescriptor { label: None, contents: bytemuck::cast_slice(&u), usage: BufferUsages::UNIFORM });
            g.push(bg(&k.lay[3], &[BindGroupEntry { binding: 0, resource: ub.as_entire_binding() }]));
        }
        let mut p = e.begin_compute_pass(&Default::default());
        p.set_pipeline(&k.pipe);
        for (i, x) in g.iter().enumerate() { p.set_bind_group(i as u32, x, &[]); }
        p.dispatch_workgroups(w.div_ceil(8), if k.line { 1 } else { h.div_ceil(8) }, 1);
        Ok(())
    }

    fn util_pipe(&self, n: &'static str) -> Arc<ComputePipeline> {
        self.util.lock().unwrap().entry(n).or_insert_with(|| {
            let pl = self.dev.create_pipeline_layout(&PipelineLayoutDescriptor { label: Some(n), bind_group_layouts: &[Some(&self.util_lay[(n == "empaqueta") as usize])], ..Default::default() });
            Arc::new(self.dev.create_compute_pipeline(&ComputePipelineDescriptor { label: Some(n), layout: Some(&pl), module: &self.util_mod, entry_point: Some(n), compilation_options: Default::default(), cache: None }))
        }).clone()
    }
    fn util(&self, e: &mut CommandEncoder, n: &'static str, src: &TextureView, dst: &TextureView, w: u32, h: u32, a: [f32; 4], i: [i32; 4]) {
        use wgpu::util::DeviceExt;
        let mut u = [0u32; 12]; for k in 0..4 { u[k] = a[k].to_bits(); u[8 + k] = i[k] as u32; }
        let ub = self.dev.create_buffer_init(&util::BufferInitDescriptor { label: None, contents: bytemuck::cast_slice(&u), usage: BufferUsages::STORAGE });
        let g = self.dev.create_bind_group(&BindGroupDescriptor { label: None, layout: &self.util_lay[0], entries: &[
            BindGroupEntry { binding: 0, resource: BindingResource::TextureView(src) }, BindGroupEntry { binding: 1, resource: BindingResource::TextureView(dst) },
            BindGroupEntry { binding: 2, resource: ub.as_entire_binding() }, BindGroupEntry { binding: 3, resource: BindingResource::Sampler(&self.lin) }] });
        let pipe = self.util_pipe(n); let mut p = e.begin_compute_pass(&Default::default());
        p.set_pipeline(&pipe); p.set_bind_group(0, &g, &[]); p.dispatch_workgroups(w.div_ceil(8), h.div_ceil(8), 1);
    }

    /// Cambia de tamaño con Lanczos. `luz`: la media se hace en luz lineal (abrir la foto); si no, sobre los valores tal cual.
    pub fn escala(&self, e: &mut CommandEncoder, src: &Tex, dst: &Tex, luz: bool, p3: bool) {
        let m = self.de_paso(dst.w, src.h, 0);
        self.util(e, "escala", &src.v, &m.v, dst.w, src.h, [src.w as f32 / dst.w as f32, 0., 0., 0.], [1, 0, luz as i32, p3 as i32]);
        self.util(e, "escala", &m.v, &dst.v, dst.w, dst.h, [src.h as f32 / dst.h as f32, 0., 0., 0.], [0, 1, if luz { 2 } else { 0 }, 0]);
    }
    pub fn gauss(&self, e: &mut CommandEncoder, src: &Tex, dst: &Tex, sigma: f32) {
        if sigma < 0.35 { if src.w == dst.w && src.h == dst.h { self.copia(e, src, dst) } else { self.escala(e, src, dst, false, false) } return; }
        let m = self.de_paso(src.w, src.h, 0);
        self.util(e, "gauss", &src.v, &m.v, src.w, src.h, [sigma, 0., 0., 0.], [1, 0, 0, 0]);
        self.util(e, "gauss", &m.v, &dst.v, dst.w, dst.h, [sigma, 0., 0., 0.], [0, 1, 0, 0]);
    }
    pub fn copia(&self, e: &mut CommandEncoder, src: &Tex, dst: &Tex) {
        e.copy_texture_to_texture(src.t.as_image_copy(), dst.t.as_image_copy(), Extent3d { width: src.w, height: src.h, depth_or_array_layers: 1 });
    }
    /// Máximo (`max`) o mínimo en una ventana de `k` píxeles (impar).
    pub fn extremo(&self, e: &mut CommandEncoder, src: &Tex, dst: &Tex, k: i32, max: bool) {
        let r = k / 2; let pasa = |e: &mut CommandEncoder, s: &Tex, d: &Tex, x: i32, l: i32, paso: i32| self.util(e, "extremo", &s.v, &d.v, d.w, d.h, [0.; 4], [x, max as i32, l, paso]);
        // con ventanas grandes, en dos veces: primero una pequeña y luego varias de esas repartidas. Da exactamente lo mismo (repetir un píxel no cambia un máximo)
        let coste = |a: i32| 2 * a + 1 + (2 * (r - a) + 2 * a) / (2 * a + 1) + 1; let a = (1..r.max(2)).min_by_key(|a| coste(*a)).unwrap_or(1); let m = self.de_paso(src.w, src.h, 0);
        if 2 * r + 1 < 24 { pasa(e, src, &m, 1, r, 1); pasa(e, &m, dst, 0, r, 1); return; }
        let n = self.de_paso(src.w, src.h, 1); pasa(e, src, &m, 1, a, 1); pasa(e, &m, &n, 1, r - a, 2 * a + 1); pasa(e, &n, &m, 0, a, 1); pasa(e, &m, dst, 0, r - a, 2 * a + 1);
    }
    pub fn mips(&self, e: &mut CommandEncoder, t: &Tex) {
        let n = t.t.mip_level_count(); let v = |l| t.t.create_view(&TextureViewDescriptor { base_mip_level: l, mip_level_count: Some(1), ..Default::default() });
        for l in 1..n { self.util(e, "mitad", &v(l - 1), &v(l), (t.w >> l).max(1), (t.h >> l).max(1), [0.; 4], [0; 4]); }
    }
    pub fn enc(&self) -> CommandEncoder { self.dev.create_command_encoder(&Default::default()) }
    pub fn envia(&self, e: CommandEncoder) { self.q.submit([e.finish()]); }
    pub fn espera(&self) { let _ = self.dev.poll(PollType::wait_indefinitely()); }

    fn lector(&self, n: u64) -> Lector {
        // si el guardado se queda corto o es enorme para esto, se cambia; si lo está usando otro hilo, se hace uno
        if let Some(l) = self.lector.lock().unwrap_or_else(|p| p.into_inner()).take() { if l.n >= n && l.n <= n.max(1 << 20) * 6 { return l; } }
        let a = self.dev.create_buffer(&BufferDescriptor { label: None, size: n, usage: BufferUsages::STORAGE | BufferUsages::COPY_SRC, mapped_at_creation: false });
        if !self.con_cache.is_empty() { if let Some((b, m)) = propia::crea(&self.dev, &self.con_cache, n) { return Lector { n, a, b, propia: Some(m) }; } }
        Lector { n, a, b: self.dev.create_buffer(&BufferDescriptor { label: None, size: n, usage: BufferUsages::MAP_READ | BufferUsages::COPY_DST, mapped_at_creation: false }), propia: None }
    }
    /// Pasa una textura a 8 bits y llama a `f` con los píxeles (RGBA, sin huecos entre filas).
    pub fn lee8<T>(&self, mut e: CommandEncoder, src: &Tex, w: u32, h: u32, p3: bool, f: impl FnOnce(&[u8]) -> T) -> R<T> {
        use wgpu::util::DeviceExt;
        let size = (w * h * 4) as u64; let l = self.lector(size);
        let u: [i32; 12] = [0, 0, 0, 0, 0, 0, 0, 0, w as i32, h as i32, p3 as i32, w as i32];
        let ub = self.dev.create_buffer_init(&util::BufferInitDescriptor { label: None, contents: bytemuck::cast_slice(&u), usage: BufferUsages::STORAGE });
        let g = self.dev.create_bind_group(&BindGroupDescriptor { label: None, layout: &self.util_lay[1], entries: &[
            BindGroupEntry { binding: 0, resource: BindingResource::TextureView(&src.v) }, BindGroupEntry { binding: 2, resource: ub.as_entire_binding() }, BindGroupEntry { binding: 4, resource: l.a.as_entire_binding() }] });
        { let pipe = self.util_pipe("empaqueta"); let mut p = e.begin_compute_pass(&Default::default()); p.set_pipeline(&pipe); p.set_bind_group(0, &g, &[]); p.dispatch_workgroups(w.div_ceil(8), h.div_ceil(8), 1); }
        e.copy_buffer_to_buffer(&l.a, 0, &l.b, 0, size);
        let r = if let Some(m) = &l.propia { self.q.submit(std::iter::once(e.finish()).chain(propia::barrera(&self.dev))); self.termina()?; f(m.lee(&self.dev, size as usize)?) } else { self.envia(e); self.mapa_n(&l.b, size, f)? };
        *self.lector.lock().unwrap_or_else(|p| p.into_inner()) = Some(l); Ok(r)
    }
    /// Espera a que la gráfica acabe y mira si ha fallado algo.
    fn termina(&self) -> R<()> {
        self.dev.poll(PollType::wait_indefinitely()).map_err(|e| e.to_string())?;
        match FALLO.lock().unwrap_or_else(|p| p.into_inner()).take() { Some(m) => Err(m.lines().take(6).collect::<Vec<_>>().join(" ")), None => Ok(()) }
    }
    pub fn mapa<T>(&self, b: &Buffer, f: impl FnOnce(&[u8]) -> T) -> R<T> { self.mapa_n(b, b.size(), f) }
    fn mapa_n<T>(&self, b: &Buffer, n: u64, f: impl FnOnce(&[u8]) -> T) -> R<T> {
        let (tx, rx) = std::sync::mpsc::channel(); b.slice(..n).map_async(MapMode::Read, move |r| { let _ = tx.send(r); });
        self.termina()?;
        rx.recv().map_err(|e| e.to_string())?.map_err(|e| e.to_string())?;
        let r = { let m = b.slice(..n).get_mapped_range().map_err(|e| e.to_string())?; f(&m) }; b.unmap(); Ok(r)
    }
    /// Lee una textura pequeña en coma flotante (4 valores por píxel). Los valores rotos salen a 0 (o a 1 si son +infinito).
    pub fn lee_f(&self, mut e: CommandEncoder, t: &Tex) -> R<Vec<f32>> {
        let fila = (t.w * 8).div_ceil(256) * 256;
        let b = self.dev.create_buffer(&BufferDescriptor { label: None, size: (fila * t.h) as u64, usage: BufferUsages::MAP_READ | BufferUsages::COPY_DST, mapped_at_creation: false });
        e.copy_texture_to_buffer(t.t.as_image_copy(), TexelCopyBufferInfo { buffer: &b, layout: TexelCopyBufferLayout { offset: 0, bytes_per_row: Some(fila), rows_per_image: None } }, Extent3d { width: t.w, height: t.h, depth_or_array_layers: 1 });
        self.envia(e);
        self.mapa(&b, |m| { let mut o = Vec::with_capacity((t.w * t.h * 4) as usize);
            for y in 0..t.h { let r = &m[(y * fila) as usize..][..(t.w * 8) as usize]; for c in r.chunks_exact(2) { let v = half::f16::from_le_bytes([c[0], c[1]]).to_f32(); o.push(if v.is_finite() { v } else if v == f32::INFINITY { 1.0 } else { 0.0 }); } } o })
    }
}
