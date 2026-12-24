// Lo que en Python hacía OpenCV: filtros, tamaños y deformaciones, en planos de float y con todos los núcleos.
#pragma once
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <memory>
#include <vector>
#ifdef __APPLE__
#include <dispatch/dispatch.h>
#else
#include <atomic>
#include <thread>
#endif
namespace crt {
template <class F> void paralelo(int n, F f) {
#ifdef __APPLE__
  auto g = [&](size_t i) { f((int)i); };
  using G = decltype(g);
  dispatch_apply_f(n, dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), &g, [](void *c, size_t i) { (*(G *)c)(i); });
#else
  int k = std::max(1u, std::thread::hardware_concurrency()); std::atomic<int> q{0}; std::vector<std::thread> t;
  for (int j = 0; j < k; j++) t.emplace_back([&] { for (int i; (i = q++) < n;) f(i); });
  for (auto &x : t) x.join();
#endif
}
template <class F> void filas(int h, F f) { int B = 32; paralelo((h + B - 1) / B, [&](int b) { for (int y = b * B, e = std::min(h, y + B); y < e; y++) f(y); }); }
struct P { // un plano
  int w = 0, h = 0; std::shared_ptr<float> d;
  P() {}
  P(int w, int h) : w(w), h(h), d((float *)malloc(sizeof(float) * (size_t)std::max(1, w * h)), free) {}
  float *operator[](int y) { return d.get() + (size_t)y * w; }
  const float *operator[](int y) const { return d.get() + (size_t)y * w; }
  size_t n() const { return (size_t)w * h; }
  P copia() const { P o(w, h); memcpy(o.d.get(), d.get(), n() * 4); return o; }
  void llena(float v) { std::fill(d.get(), d.get() + n(), v); }
  void suelta() { d.reset(); w = h = 0; }
};
using I3 = std::array<P, 3>;
inline I3 copia(const I3 &a) { return {a[0].copia(), a[1].copia(), a[2].copia()}; }
inline int rf(int i, int n) { if (n == 1) return 0; while (i < 0 || i >= n) i = i < 0 ? -i : 2 * n - 2 - i; return i; } // reflejo sin repetir el borde
inline float cl(float v, float a, float b) { return v < a ? a : v > b ? b : v; }

inline std::vector<float> nucleo(double s) { int k = (int)std::lrint(s * 8 + 1) | 1, r = k / 2; std::vector<float> v(k); double t = 0; std::vector<double> q(k); for (int i = 0; i < k; i++) t += q[i] = std::exp(-.5 * (i - r) * (i - r) / (s * s)); for (int i = 0; i < k; i++) v[i] = (float)(q[i] / t); return v; }
inline P sep(const P &a, const std::vector<float> &kx, const std::vector<float> &ky) {
  int w = a.w, h = a.h, rx = (int)kx.size() / 2, ry = (int)ky.size() / 2; P t(w, h), o(w, h);
  filas(h, [&](int y) { // horizontal
    if (kx.size() == 1) { memcpy(t[y], a[y], w * 4); return; }
    std::vector<float> l(w + 2 * rx); const float *s = a[y]; memcpy(l.data() + rx, s, w * 4); for (int i = 0; i < rx; i++) l[i] = s[rf(i - rx, w)], l[rx + w + i] = s[rf(w + i, w)];
    float *d = t[y]; const float *c = l.data() + rx; float k0 = kx[rx]; for (int x = 0; x < w; x++) d[x] = c[x] * k0;
    for (int i = 1; i <= rx; i++) { float k = kx[rx + i]; const float *p = c - i, *q = c + i; for (int x = 0; x < w; x++) d[x] += k * (p[x] + q[x]); } });
  filas(h, [&](int y) {
    float *d = o[y]; const float *c = t[y]; float k0 = ky[ry]; for (int x = 0; x < w; x++) d[x] = c[x] * k0;
    for (int i = 1; i <= ry; i++) { float k = ky[ry + i]; const float *p = t[rf(y - i, h)], *q = t[rf(y + i, h)]; for (int x = 0; x < w; x++) d[x] += k * (p[x] + q[x]); } });
  return o; }
inline P G(const P &a, double s) { if (s <= .05) return a.copia(); auto k = nucleo(s); return sep(a, k, k); }
inline P area(const P &a, int W, int H) { // INTER_AREA al reducir; si alguna medida crece, lineal
  double ex = (double)a.w / W, ey = (double)a.h / H; if (W == a.w && H == a.h) return a.copia();
  P o(W, H);
  if (ex < 1 || ey < 1) { filas(H, [&](int y) { float fy = (float)((y + .5) * ey - .5); int iy = (int)std::floor(fy); float ty = fy - iy; const float *A = a[(int)cl(iy, 0, a.h - 1)], *B = a[(int)cl(iy + 1, 0, a.h - 1)]; float *d = o[y]; for (int x = 0; x < W; x++) { float fx = (float)((x + .5) * ex - .5); int ix = (int)std::floor(fx); float tx = fx - ix; int i = (int)cl(ix, 0, a.w - 1), j = (int)cl(ix + 1, 0, a.w - 1); d[x] = (A[i] * (1 - tx) + A[j] * tx) * (1 - ty) + (B[i] * (1 - tx) + B[j] * tx) * ty; } }); return o; }
  struct T { int s; float k; }; auto tab = [](int n, int N, double e) { std::vector<std::vector<T>> v(N); for (int i = 0; i < N; i++) { double p = i * e, q = std::min((i + 1) * e, (double)n); double t = 0; for (int s = (int)p; s < n && s < q - 1e-9; s++) { double k = std::min(q, s + 1.) - std::max(p, (double)s); if (k > 1e-6) v[i].push_back({s, (float)k}), t += k; } for (auto &z : v[i]) z.k /= (float)t; } return v; };
  auto tx = tab(a.w, W, ex), ty = tab(a.h, H, ey);
  paralelo(H, [&](int y) { std::vector<float> l(a.w, 0.f); for (auto &t : ty[y]) { const float *s = a[t.s]; for (int x = 0; x < a.w; x++) l[x] += s[x] * t.k; } float *d = o[y]; for (int x = 0; x < W; x++) { float v = 0; for (auto &t : tx[x]) v += l[t.s] * t.k; d[x] = v; } });
  return o; }
inline P lineal(const P &a, int W, int H) { double ex = (double)a.w / W, ey = (double)a.h / H; P o(W, H); std::vector<int> I(W), J(W); std::vector<float> Tx(W); for (int x = 0; x < W; x++) { float fx = (float)((x + .5) * ex - .5); int ix = (int)std::floor(fx); Tx[x] = fx - ix; I[x] = (int)cl(ix, 0, a.w - 1); J[x] = (int)cl(ix + 1, 0, a.w - 1); }
  filas(H, [&](int y) { float fy = (float)((y + .5) * ey - .5); int iy = (int)std::floor(fy); float ty = fy - iy; const float *A = a[(int)cl(iy, 0, a.h - 1)], *B = a[(int)cl(iy + 1, 0, a.h - 1)]; float *d = o[y]; for (int x = 0; x < W; x++) { float t = Tx[x]; int i = I[x], j = J[x]; d[x] = (A[i] * (1 - t) + A[j] * t) * (1 - ty) + (B[i] * (1 - t) + B[j] * t) * ty; } }); return o; }
inline void cub(float t, float *k) { const float A = -.75f; float x = t + 1; k[0] = ((A * x - 5 * A) * x + 8 * A) * x - 4 * A; k[1] = ((A + 2) * t - (A + 3)) * t * t + 1; x = 1 - t; k[2] = ((A + 2) * x - (A + 3)) * x * x + 1; k[3] = 1 - k[0] - k[1] - k[2]; }
inline P cubica(const P &a, int W, int H) { double ex = (double)a.w / W, ey = (double)a.h / H; P o(W, H); filas(H, [&](int y) { float fy = (float)((y + .5) * ey - .5); int iy = (int)std::floor(fy); float ky[4]; cub(fy - iy, ky); float *d = o[y]; for (int x = 0; x < W; x++) { float fx = (float)((x + .5) * ex - .5); int ix = (int)std::floor(fx); float kx[4]; cub(fx - ix, kx); float v = 0; for (int j = 0; j < 4; j++) { const float *s = a[(int)cl(iy - 1 + j, 0, a.h - 1)]; float r = 0; for (int i = 0; i < 4; i++) r += s[(int)cl(ix - 1 + i, 0, a.w - 1)] * kx[i]; v += r * ky[j]; } d[x] = v; } }); return o; }
inline P Gg(const P &a, double s) { int k = std::max(1, (int)(s / 3)); if (k == 1) return G(a, s); P b = area(a, std::max(2, a.w / k), std::max(2, a.h / k)); return lineal(G(b, s / k), a.w, a.h); }
inline float bil(const P &a, float x, float y) { int ix = (int)std::floor(x), iy = (int)std::floor(y); float tx = x - ix, ty = y - iy; if (ix >= 0 && iy >= 0 && ix < a.w - 1 && iy < a.h - 1) { const float *p = a[iy] + ix, *q = p + a.w; return (p[0] * (1 - tx) + p[1] * tx) * (1 - ty) + (q[0] * (1 - tx) + q[1] * tx) * ty; } int i = rf(ix, a.w), j = rf(ix + 1, a.w), k = rf(iy, a.h), l = rf(iy + 1, a.h); return (a[k][i] * (1 - tx) + a[k][j] * tx) * (1 - ty) + (a[l][i] * (1 - tx) + a[l][j] * tx) * ty; }
inline float bic(const P &a, float x, float y) { int ix = (int)std::floor(x), iy = (int)std::floor(y); float kx[4], ky[4]; cub(x - ix, kx); cub(y - iy, ky); float v = 0; if (ix >= 1 && iy >= 1 && ix < a.w - 2 && iy < a.h - 2) { const float *p = a[iy - 1] + ix - 1; for (int j = 0; j < 4; j++, p += a.w) v += ky[j] * (p[0] * kx[0] + p[1] * kx[1] + p[2] * kx[2] + p[3] * kx[3]); return v; } for (int j = 0; j < 4; j++) { const float *s = a[rf(iy - 1 + j, a.h)]; float r = 0; for (int i = 0; i < 4; i++) r += s[rf(ix - 1 + i, a.w)] * kx[i]; v += r * ky[j]; } return v; }
struct Nuc { int n; std::vector<float> k; }; // núcleo cuadrado de lado n
inline P filtra(const P &a, const Nuc &K, bool cero = false) { int r = K.n / 2, w = a.w, h = a.h; P o(w, h); P b(w + 2 * r, h); filas(h, [&](int y) { const float *s = a[y]; float *d = b[y]; memcpy(d + r, s, w * 4); for (int i = 0; i < r; i++) d[i] = cero ? 0 : s[rf(i - r, w)], d[r + w + i] = cero ? 0 : s[rf(w + i, w)]; });
  filas(h, [&](int y) { float *d = o[y]; std::fill(d, d + w, 0.f); for (int j = 0; j < K.n; j++) { int yy = y + j - r; if (cero && (yy < 0 || yy >= h)) continue; const float *s = b[rf(yy, h)]; const float *k = &K.k[(size_t)j * K.n]; for (int i = 0; i < K.n; i++) { float c = k[i]; if (c == 0) continue; const float *p = s + i; for (int x = 0; x < w; x++) d[x] += c * p[x]; } } }); return o; }
inline P caja(const P &a, int r) { // media de (2r+1)², con reflejo
  int w = a.w, h = a.h; P t(w, h), o(w, h); float f = 1.f / (2 * r + 1);
  filas(h, [&](int y) { const float *s = a[y]; float *d = t[y]; double v = 0; for (int i = -r; i <= r; i++) v += s[rf(i, w)]; for (int x = 0; x < w; x++) { d[x] = (float)v * f; v += s[rf(x + r + 1, w)] - s[rf(x - r, w)]; } });
  int B = 64; paralelo((w + B - 1) / B, [&](int b) { int x0 = b * B, x1 = std::min(w, x0 + B); std::vector<double> v(x1 - x0, 0.); for (int i = -r; i <= r; i++) { const float *s = t[rf(i, h)]; for (int x = x0; x < x1; x++) v[x - x0] += s[x]; } for (int y = 0; y < h; y++) { float *d = o[y]; const float *p = t[rf(y + r + 1, h)], *q = t[rf(y - r, h)]; for (int x = x0; x < x1; x++) { d[x] = (float)v[x - x0] * f; v[x - x0] += p[x] - q[x]; } } });
  return o; }
template <class F> void por(P &a, F f) { filas(a.h, [&](int y) { float *d = a[y]; for (int x = 0; x < a.w; x++) d[x] = f(d[x]); }); }
template <class F> P con(const P &a, const P &b, F f) { P o(a.w, a.h); filas(a.h, [&](int y) { const float *p = a[y], *q = b[y]; float *d = o[y]; for (int x = 0; x < a.w; x++) d[x] = f(p[x], q[x]); }); return o; }
inline P guia(const P &y, int r, float e) { P m = caja(y, r), v = caja(con(y, y, [](float a, float b) { return a * b; }), r); v = con(v, m, [](float a, float b) { return a - b * b; }); P a = v; por(a, [e](float x) { return x / (x + e); }); P b = caja(con(m, a, [](float m, float a) { return m * (1 - a); }), r); a = caja(a, r); P o(y.w, y.h); filas(y.h, [&](int i) { for (int x = 0; x < y.w; x++) o[i][x] = a[i][x] * y[i][x] + b[i][x]; }); return o; }
inline std::vector<float> orden(const P &a) { std::vector<float> v(a.d.get(), a.d.get() + a.n()); std::sort(v.begin(), v.end()); return v; }
inline float pct(const std::vector<float> &v, double p) { double i = p / 100 * (v.size() - 1); size_t k = (size_t)i; double f = i - k; return (float)(v[k] * (1 - f) + v[std::min(k + 1, v.size() - 1)] * f); }
inline float interp(float x, const float *X, const float *Y, int n) { if (x <= X[0]) return Y[0]; if (x >= X[n - 1]) return Y[n - 1]; int a = 0, b = n - 1; while (b - a > 1) { int m = (a + b) / 2; if (X[m] <= x) a = m; else b = m; } return Y[a] + (Y[b] - Y[a]) * (x - X[a]) / std::max(X[b] - X[a], 1e-12f); }
struct Azar { uint64_t s; Azar(uint64_t k) : s(mz(k) | 1) {} static uint64_t mz(uint64_t z) { z += 0x9e3779b97f4a7c15ULL; z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL; z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL; return z ^ (z >> 31); }
  uint64_t r() { s += 0x9e3779b97f4a7c15ULL; return mz(s); } double u() { return (r() >> 11) * (1.0 / 9007199254740992.0); } double u(double a, double b) { return a + (b - a) * u(); } double n(double m = 0, double d = 1) { return m + d * std::sqrt(-2 * std::log(u() + 1e-300)) * std::cos(6.283185307179586 * u()); }
  int po(double m) { double L = std::exp(-m), p = 1; int k = 0; do { k++; p *= u(); } while (p > L); return k - 1; } double gam2(double t) { return -t * (std::log(u() + 1e-300) + std::log(u() + 1e-300)); } };
inline P ruido(int w, int h, uint64_t k) { P o(w, h); filas(h, [&](int y) { Azar z(k * 1000003ull + y * 7919ull + 1); for (int x = 0; x < w; x++) o[y][x] = (float)z.n(); }); return o; }
inline float media(const P &a) { std::vector<double> t(a.h); filas(a.h, [&](int y) { double s = 0; for (int x = 0; x < a.w; x++) s += a[y][x]; t[y] = s; }); double s = 0; for (double v : t) s += v; return (float)(s / a.n()); }
inline float maximo(const P &a) { std::vector<float> t(a.h); filas(a.h, [&](int y) { float s = -1e30f; for (int x = 0; x < a.w; x++) s = std::max(s, a[y][x]); t[y] = s; }); return *std::max_element(t.begin(), t.end()); }
} // namespace crt
