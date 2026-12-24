//! Los números al azar de las fugas de luz (`dl_sh1` de DreamLeakSkin.h). La cuenta es tan sensible que con el último bit cambia el dibujo entero de la
//! fuga «Aleatoria», y cada gráfica redondea a su manera: la misma semilla salía distinta en el iPhone, en cada móvil y en cada PC. Por eso se hacen
//! aquí, con el mismo orden y los mismos redondeos que una gráfica de Apple (medidos en un Mac de GitHub: tools/azar), y el sombreador solo los lee.

fn mezcla(x: f32, y: f32) -> f32 {
    let p = [x - x.floor(), y - y.floor(), x - x.floor()]; let q = [p[1] + 33.33, p[2] + 33.33, p[0] + 33.33]; let d = p[2].mul_add(q[2], p[1].mul_add(q[1], p[0] * q[0])); let m = ((p[0] + d) + (p[1] + d)) * (p[2] + d); m - m.floor()
}
const K: f32 = 0.1031; const A: [f32; 2] = [12.9898, 3.1731]; const B: [f32; 2] = [78.233, 5.7131];
/// Con la clave fija en el código, la gráfica junta las constantes; `uno` = se pide para la semilla + 1.
fn fija(semilla: f32, k: f32, uno: bool) -> f32 { let f = |i: usize| semilla.mul_add(A[i] * K, if uno { A[i] * K } else { 0. } + (k * B[i]) * K); mezcla(f(0), f(1)) }
fn suelta(s: f32, k: f32) -> f32 { let f = |i: usize| k.mul_add(B[i], s * A[i]) * K; mezcla(f(0), f(1)) }

/// Hasta 4 semillas; por cada una, 40 huecos: la semilla, los dos del ruido, cuántos focos y 12 números por foco.
pub fn tabla(semillas: &[f32]) -> [f32; 160] {
    let mut t = [-1f32; 160]; for (j, &e) in semillas.iter().take(4).enumerate() { let t = &mut t[j * 40..]; t[0] = e; t[1] = fija(e, 91., false); t[2] = fija(e, 92., false); t[3] = fija(e, 1., true); for i in 0..3 { for n in 2..14 { t[2 + n + 12 * i] = suelta(e + 1., (n + 10 * i) as f32); } } } t
}
