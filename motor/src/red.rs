//! Ejecuta en la gráfica las redes que buscan al sujeto (redes/*.bin, preparadas con redes/prepara.py). Se cargan, se usan una vez por foto y se sueltan.
use crate::gpu::{Gpu, R};
use wgpu::{util::DeviceExt, *};

pub const LADO: usize = 320;
static PERSONAS: &[u8] = include_bytes!("../redes/personas.bin");
static OBJETOS: &[u8] = include_bytes!("../redes/objetos.bin");
#[derive(Clone, Copy, PartialEq)]
pub enum Red { Personas, Objetos }

/// Una búsqueda a medias: se puede hacer a trocitos, para no parar la app mientras tanto.
pub struct Carrera { j: serde_json::Value, huecos: Vec<Buffer>, esc: Buffer, pes: Buffer, lay: BindGroupLayout, ps: [(&'static str, ComputePipeline); 4], i: usize }
fn u(v: &serde_json::Value) -> u32 { v.as_u64().unwrap_or(0) as u32 }

impl Carrera {
    /// `rgb` = la foto encajada en 320 × 320, de 0 a 1.
    pub fn nueva(g: &Gpu, red: Red, rgb: &[f32]) -> R<Carrera> {
        let d = if red == Red::Personas { PERSONAS } else { OBJETOS }; if !d.starts_with(b"E2RED1\0\0") { return Err("falta la red del sujeto".into()); }
        let n = u32::from_le_bytes(d[8..12].try_into().unwrap()) as usize; let j: serde_json::Value = serde_json::from_slice(&d[16..16 + n]).map_err(|e| e.to_string())?;
        let ne = u(&j["escalas"]) as usize * 16; let (esc, pes) = d[16 + n..].split_at(ne);
        let dev = &g.dev; let sto = |c: &[u8]| dev.create_buffer_init(&util::BufferInitDescriptor { label: None, contents: c, usage: BufferUsages::STORAGE });
        let huecos: Vec<Buffer> = j["huecos"].as_array().unwrap().iter().map(|t| dev.create_buffer(&BufferDescriptor { label: None, size: u(t) as u64 * 8, usage: BufferUsages::STORAGE | BufferUsages::COPY_DST | BufferUsages::COPY_SRC, mapped_at_creation: false })).collect();
        let (esc, pes) = { let v: Vec<f32> = esc.chunks_exact(4).map(|c| f32::from_le_bytes([c[0], c[1], c[2], c[3]])).collect(); (sto(bytemuck::cast_slice(&v)), sto(pes)) };
        let (me, sd) = ([0.485f32, 0.456, 0.406], [0.229f32, 0.224, 0.225]); let mx = rgb.iter().fold(1e-6f32, |a, b| a.max(*b));
        let ent: Vec<half::f16> = rgb.chunks_exact(3).flat_map(|c| [0, 1, 2, 3].map(|k| half::f16::from_f32(if k < 3 { (c[k] / mx - me[k]) / sd[k] } else { 0. }))).collect();
        g.q.write_buffer(&huecos[u(&j["entrada"][0]) as usize], 0, bytemuck::cast_slice(&ent));
        let m = dev.create_shader_module(ShaderModuleDescriptor { label: Some("red"), source: ShaderSource::Wgsl(include_str!("../shaders/red.wgsl").into()) });
        let ty = |i: u32, ty| BindGroupLayoutEntry { binding: i, visibility: ShaderStages::COMPUTE, ty: BindingType::Buffer { ty, has_dynamic_offset: false, min_binding_size: None }, count: None }; let ro = BufferBindingType::Storage { read_only: true };
        let lay = dev.create_bind_group_layout(&BindGroupLayoutDescriptor { label: None, entries: &[ty(0, BufferBindingType::Uniform), ty(1, ro), ty(2, ro), ty(3, ro), ty(4, ro), ty(5, BufferBindingType::Storage { read_only: false })] });
        let pl = dev.create_pipeline_layout(&PipelineLayoutDescriptor { label: None, bind_group_layouts: &[Some(&lay)], immediate_size: 0 });
        let pipe = |e: &str| dev.create_compute_pipeline(&ComputePipelineDescriptor { label: Some(e), layout: Some(&pl), module: &m, entry_point: Some(e), compilation_options: PipelineCompilationOptions { zero_initialize_workgroup_memory: false, ..Default::default() }, cache: None });
        let ps = [("conv", pipe(if j["bits"] == 16 { "conv16" } else { "conv" })), ("max", pipe("maximo")), ("sube", pipe("sube")), ("suma", pipe("suma"))];
        Ok(Carrera { j, huecos, esc, pes, lay, ps, i: 0 })
    }
    /// Hace los `n` pasos siguientes. Devuelve si quedan.
    pub fn sigue(&mut self, g: &Gpu, n: usize) -> R<bool> {
        let pasos = self.j["pasos"].as_array().unwrap(); let fin = (self.i + n).min(pasos.len()); let dev = &g.dev;
        for i in self.i..fin {
            let p = &pasos[i]; let (a, s) = (&p[1][0], &p[2]); let b = if p[1][1].is_array() { &p[1][1] } else { a }; let hay = p[1][1].is_array() && p[0] == "conv";
            let q = [u(&s[3]), u(&s[2]), u(&s[1]), u(&p[3]), u(&a[3]), u(&a[2]), u(&a[1]), if hay { u(&b[1]) } else { 0 }, u(&p[5]), u(&p[6]), u(&p[4]), 0];
            let ub = dev.create_buffer_init(&util::BufferInitDescriptor { label: None, contents: bytemuck::cast_slice(&q), usage: BufferUsages::UNIFORM }); let h = |t: &serde_json::Value| self.huecos[u(&t[0]) as usize].as_entire_binding();
            let bg = dev.create_bind_group(&BindGroupDescriptor { label: None, layout: &self.lay, entries: &[(0, ub.as_entire_binding()), (1, h(a)), (2, h(b)), (3, self.esc.as_entire_binding()), (4, self.pes.as_entire_binding()), (5, h(s))].map(|(binding, resource)| BindGroupEntry { binding, resource }) });
            let mut e = g.enc(); { let mut c = e.begin_compute_pass(&Default::default()); c.set_pipeline(&self.ps.iter().find(|x| p[0] == x.0).ok_or("paso raro")?.1); c.set_bind_group(0, &bg, &[]); c.dispatch_workgroups(q[0].div_ceil(8), q[1].div_ceil(8), q[2]); }
            g.envia(e); if i % 24 == 23 { let _ = dev.poll(PollType::wait_indefinitely()); }      // por tandas: un móvil no se queda colgado
        }
        self.i = fin; Ok(fin < pasos.len())
    }
    /// La máscara (0…1), de 320 × 320.
    pub fn acaba(self, g: &Gpu) -> R<Vec<f32>> {
        // los seis mapas (de 320 a 10 px) se suman en el procesador
        let (j, dev) = (&self.j, &g.dev); let mut o = vec![j["sesgo"].as_f64().unwrap_or(0.) as f32; LADO * LADO];
        for (l, k) in j["lados"].as_array().unwrap().iter().zip(j["pesos_lados"].as_array().unwrap()) {
            let (w, h, k) = (u(&l[3]) as usize, u(&l[2]) as usize, k.as_f64().unwrap_or(0.) as f32); let t = (w * h * 8) as u64;
            let b = dev.create_buffer(&BufferDescriptor { label: None, size: t, usage: BufferUsages::MAP_READ | BufferUsages::COPY_DST, mapped_at_creation: false }); let mut e = g.enc(); e.copy_buffer_to_buffer(&self.huecos[u(&l[0]) as usize], 0, &b, 0, t); g.envia(e);
            let v: Vec<f32> = g.mapa(&b, |m| m.chunks_exact(8).map(|c| half::f16::from_le_bytes([c[0], c[1]]).to_f32()).collect())?; let pos = |i: usize, n: usize| { let q = ((i as f32 + 0.5) * n as f32 / LADO as f32 - 0.5).clamp(0., (n - 1) as f32); (q as usize, (q as usize + 1).min(n - 1), q.fract()) };
            for y in 0..LADO { let (y0, y1, fy) = pos(y, h); for x in 0..LADO { let (x0, x1, fx) = pos(x, w); let f = |r: usize| v[r * w + x0] * (1. - fx) + v[r * w + x1] * fx; o[y * LADO + x] += k * (f(y0) * (1. - fy) + f(y1) * fy); } }
        }
        Ok(o.into_iter().map(|v| 1. / (1. + (-v).exp())).collect())
    }
}
/// De una vez.
pub fn mascara(g: &Gpu, red: Red, rgb: &[f32]) -> R<Vec<f32>> { let mut c = Carrera::nueva(g, red, rgb)?; c.sigue(g, usize::MAX / 2)?; c.acaba(g) }
