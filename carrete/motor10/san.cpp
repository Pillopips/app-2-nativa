// Pasa el motor por los vigilantes de memoria y de hilos: todas las películas, cámaras y caminos, con tamaños raros
#include "motor.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <vector>
#include <string>
#include <fstream>
#include <iterator>
#include <thread>
typedef std::vector<float> V; typedef std::vector<uint8_t> B;
static V escena(int w, int h, int k) { V r((size_t)w * h * 3); unsigned s = 7 + k; for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) for (int c = 0; c < 3; c++) { s = s * 1103515245 + 12345; float n = ((s >> 16) & 1023) / 1023.f, v = k == 0 ? .02f + 3.f * x / w * (c == 0 ? 1.f : .6f) : k == 1 ? (y < h / 3 ? 12.f : .03f) : k == 2 ? 0.f : k == 3 ? 60.f : n * (c + 1) * .3f; r[((size_t)y * w + x) * 3 + c] = v; } return r; }
static int malas = 0;
#define MIRA(c, ...) do { if (!(c)) { malas++; printf("MAL " __VA_ARGS__); printf("\n"); } } while (0)
static void todo(const std::string &pel, const char *cam, int w, int h, int esc, int liso, float comp) {
  V l = escena(w, h, esc), cerca((size_t)w * h, .3f), cara(96 * 64, 0.f); for (int i = 2000; i < 2300; i++) cara[i] = 1; for (int i = 0; i < w * h / 2; i++) cerca[i] = 1.2f;
  CarreteAjustes a; memset(&a, 0, sizeof a); a.ev = 9 + esc; a.comp = comp; a.foco_x = a.foco_y = .5f; a.semilla = 5; a.liso = liso; a.lado = std::max(w, h) * 7 / 8; a.polvo = 1; a.focal = 50; a.foco_q = 1.2f; a.con_tintes = 1;
  uint8_t *s = nullptr; int W = 0, H = 0; CarreteFicha f; memset(&f, 0, sizeof f);
  int ok = carrete_revela(l.data(), w, h, esc % 2 ? cerca.data() : nullptr, esc % 2 ? cara.data() : nullptr, esc % 2 ? 96 : 0, esc % 2 ? 64 : 0, cam, pel.c_str(), &a, &s, &W, &H, &f, nullptr, nullptr);
  MIRA(ok == 1 && s && W > 0, "revela %s %s %dx%d esc %d", pel.c_str(), cam, w, h, esc); if (!ok) return;
  if (f.tintes) { B o((size_t)W * H * 3); MIRA(carrete_negativo(f.tintes, W, H, pel.c_str(), o.data()) == 1, "negativo %s", pel.c_str()); bool bien = false; for (const char *p : {"kodak_portra", "fuji_crystal", "kodak_premier", "kodak_2393", "ilford_suave", "ilford_normal", "ilford_duro"}) bien |= carrete_papel(f.tintes, W, H, s, W, H, pel.c_str(), p, o.data()) == 1; MIRA(bien, "papel %s", pel.c_str()); float k[3] = {.4f, .4f, .4f}; MIRA(carrete_hoja_luz(f.tintes, W, H, s, W, H, pel.c_str(), k) == 1, "hoja luz %s", pel.c_str()); MIRA(carrete_hoja_foto(f.tintes, W, H, pel.c_str(), k, o.data()) == 1, "hoja foto %s", pel.c_str()); MIRA(carrete_de_copia(s, W, H, pel.c_str(), o.data()) == 1, "de copia %s", pel.c_str()); carrete_marco_tintes(f.tintes, W, H); }
  uint8_t bd[18]; float k[3] = {.45f, .45f, .45f}; carrete_bordes(pel.c_str(), k, bd); carrete_marco(s, W, H); carrete_suelta(s); if (f.tintes) carrete_suelta(f.tintes);
  int N = 17; std::vector<uint16_t> t((size_t)N * N * N * 4); V m((size_t)w * h); a.liso = 1; MIRA(carrete_tabla(l.data(), w, h, nullptr, 0, 0, cam, pel.c_str(), &a, N, t.data(), m.data()) == 1, "tabla %s", pel.c_str()); for (float v : m) if (!(v > -60 && v < 60)) { MIRA(false, "mapa %s", pel.c_str()); break; } }
int main(int c, char **v) {
  std::ifstream i(v[1], std::ios::binary); std::vector<char> b((std::istreambuf_iterator<char>(i)), {}); if (!carrete_abre(b.data(), (long)b.size())) { puts("no abre"); return 1; } int rap = c > 3 ? atoi(v[3]) : 0;
  std::vector<std::string> P; std::string s = v[2]; size_t p; while ((p = s.find(',')) != std::string::npos) P.push_back(s.substr(0, p)), s = s.substr(p + 1); P.push_back(s);
  const char *cams[] = {"reflex", "compacta", "desechable", "pez"}; int n = 0; for (auto &q : P) { int e = 0; for (auto z : {std::pair<int, int>{241, 160}, {97, 146}, {64, 43}}) { for (int k = 0; k < (rap ? 2 : 5); k++) todo(q, cams[(n++) % 4], z.first, z.second, (e++) % 5, 1, n % 2 ? 2.f : -2.f); } printf("%s\n", q.c_str()); fflush(stdout); }
  for (auto z : {std::pair<int, int>{301, 200}, {120, 181}, {33, 35}}) for (int k = 0; k < 5; k++) { int w = z.first, h = z.second; V l = escena(w, h, k), d((size_t)w * h, .4f), sal((size_t)w * h * 3), hd((size_t)w * h, 2.f), mapa(37 * 25), per(24 * 16, .9f); for (size_t j = 0; j < mapa.size(); j++) mapa[j] = j * .1f; V a = l; carrete_limpia(a.data(), w, h); a = l; carrete_deshaz(a.data(), hd.data(), w, h); carrete_deshaz(a.data(), nullptr, w, h); a = l; if (w > 40) carrete_desmovil(a.data(), w, h); a = l; carrete_flash(a.data(), w, h, d.data(), .3f); carrete_pez(l.data(), w, h, 13, sal.data(), w, h); carrete_cercania(l.data(), w, h, mapa.data(), 37, 25, k % 2 ? per.data() : nullptr, 24, 16, k > 2 ? .99f : -1, k > 2 ? .99f : -1, 3, d.data()); B g((size_t)w * h * 3); carrete_digital(l.data(), w, h, g.data(), w, h);
    CarreteCocina co; carrete_cocina_serie(&co); float wb[9]; carrete_blanco(.31f, .33f, wb); carrete_mide(l.data(), w, h, a.data(), w, h, wb, &co); float me = carrete_medio(l.data(), w, h); carrete_descocina(l.data(), w * h, &co, wb, me); std::vector<uint16_t> t(17 * 17 * 17 * 4); carrete_tabla_luz(&co, wb, me, 1, 17, t.data()); B bg((size_t)w * h * 4, 90); float z4[4] = {0, 0, 1, 1}; for (int an : {0, 90, 180}) carrete_muestra(bg.data(), w * 4, w, h, z4, an, 1, sal.data(), w, h); }
  if (c > 4) { for (int k = 0; k < 2; k++) todo(v[4], cams[k], 160, 107, k, 0, 0); printf("cristales %s\n", v[4]); }
  // como en el iPhone: el visor, una prueba y un revelado a la vez
  std::vector<std::thread> T; for (int j = 0; j < 3; j++) T.emplace_back([&, j] { for (int r = 0; r < 2; r++) todo(P[(j + r) % P.size()], cams[j], 160, 107, j, 1, 0); }); for (auto &t : T) t.join();
  printf("FIN, malas: %d\n", malas); return malas > 0; }
