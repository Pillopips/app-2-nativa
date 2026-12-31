// Motor de Carrete para la app: cámara, película cristal a cristal, revelado y escáner. Es el motor 4 (Python) pasado a C++.
#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct {
  float ev;            // luz de la escena (EV a ISO 100)
  float comp;          // compensación de exposición al disparar, en pasos
  float claro;         // más o menos claro en la copia
  float foco_x, foco_y;// punto de enfoque, 0-1
  int semilla;         // cada foto, sus cristales, su pulso y su polvo
  int noche;           // 1: la foto ya viene equilibrada para luz de bombilla
  int liso;            // 1: prueba rápida, sin cristales
  int lado;            // lado largo de la copia
  float polvo;
  float focal;         // mm del objetivo puesto (0: el de serie de la cámara)
  float foco_q;        // enfoque en 1/metros, si se sabe (0: lo que haya en el punto de enfoque)
  int sin_azar;        // solo para comprobaciones
  int sin_reflejos;    // 1: la misma foto (mismos cristales, mismo pulso) sin los círculos de luz del objetivo
  int con_tintes;      // 1: devuelve también los tintes del negativo (CarreteFicha.tintes), para la caja de luz y el papel
} CarreteAjustes;
typedef struct { float N, t, error_ev, foco_m; double cristales, revelados; float reflejos; uint8_t *tintes; } CarreteFicha;   // reflejos: cuánto se ven los círculos de luz (más de 0,05 se notan). tintes: 3 bytes por punto de la copia, o NULL; carrete_suelta
typedef int (*CarreteAviso)(void *quien, float hecho, int fase);   // fase 0 cámara, 1 película, 2 copia. Devuelve 0 para parar
int carrete_abre(const void *datos, long n);                       // peliculas.bin. Optativas por película: /tinte (diapositivas: color de luces y sombras), /firma (negativos de color) y /copia (blanco y negro: negro, blanco y gama de la copia)
// rgb: luz lineal Rec.2020, 3 floats por punto, 0.18 = gris medio aproximado. cerca: 1/metros por punto, o NULL. salida: RGB de 8 bits (la reserva el motor; carrete_suelta)
// cara: peso 0-1 de lo que importa al hacer la copia (caras), cw x ch puntos sobre toda la foto, o NULL
int carrete_revela(const float *rgb, int w, int h, const float *cerca, const float *cara, int cw, int ch, const char *camara, const char *pelicula, const CarreteAjustes *a,
                   uint8_t **salida, int *sw, int *sh, CarreteFicha *ficha, CarreteAviso aviso, void *quien);
void carrete_suelta(void *p);
void carrete_limpia(float *rgb, int w, int h);                     // quita el ruido del sensor (RAW)
void carrete_deshaz(float *rgb, const float *hdr, int w, int h);   // de una foto ya hecha (HEIC, JPG) a la luz que había
void carrete_pez(const float *rgb, int w, int h, float focal, float *sal, int W, int H);   // el gran angular entero, en redondo
void carrete_marco(uint8_t *rgb, int w, int h);                    // el negro de alrededor, ya en la copia
void carrete_desmovil(float *rgb, int w, int h);                   // deshace la cocina del móvil (HEIC, JPG)
void carrete_digital(const float *rgb, int w, int h, uint8_t *sal, int sw, int sh);        // la foto tal cual, para mirar o para calcular distancias
// mapa relativo -> 1/metros, ceñido a los bordes. persona: recorte 0-1 de las personas (pw x ph) o NULL. foco_x < 0: que elija ella. Devuelve a qué 1/metros hay que enfocar
// flash: separa por distancias la luz del flash de la del sitio. Devuelve lo que hay que sumar a comp
float carrete_flash(float *rgb, int w, int h, const float *cerca, float sitio);
float carrete_cercania(const float *rgb, int w, int h, const float *mapa, int mw, int mh, const float *persona, int pw, int ph, float foco_x, float foco_y, float metros, float *sal);
int carrete_iso(const char *pelicula);
// ---- del negativo a la caja de luz, al papel y a la hoja de contactos (papel.hpp). Todo en 8 bits, 3 por punto
void carrete_marco_tintes(uint8_t *tintes, int w, int h);              // el negro de alrededor del ojo de pez, en el negativo
int carrete_negativo(const uint8_t *tintes, int w, int h, const char *pelicula, uint8_t *sal);
// papel: kodak_portra, fuji_crystal, kodak_premier, kodak_2393; en blanco y negro ilford_suave, ilford_normal, ilford_duro. copia: la foto sin papel (vale pequeña), para dar la misma luz
int carrete_papel(const uint8_t *tintes, int w, int h, const uint8_t *copia, int cw, int ch, const char *pelicula, const char *papel, uint8_t *sal);
int carrete_hoja_luz(const uint8_t *tintes, int w, int h, const uint8_t *copia, int cw, int ch, const char *pelicula, float *k);      // k: 3 números
int carrete_hoja_foto(const uint8_t *tintes, int w, int h, const char *pelicula, const float *k, uint8_t *sal);
int carrete_bordes(const char *pelicula, const float *k, uint8_t *sal);                    // 6 colores: borde y letra del negativo; borde, letra, papel y negro de la hoja
int carrete_de_copia(const uint8_t *copia, int w, int h, const char *pelicula, uint8_t *tintes);      // carretes de antes de la 0.6
// ---- el carrete en el visor (visor.hpp)
typedef struct { float x[32], y[32]; float color; } CarreteCocina;  // lo que hace el iPhone con su imagen: de sus pasos de luz a los de la escena, y cuánto color sobra
void carrete_cocina_serie(CarreteCocina *c);                         // la medida en cinco iPhone
// un trozo del fotograma de la cámara (BGRA, tumbado como el sensor) derecho y en pequeño: luz lineal Rec.2020 tal como la enseña el iPhone. zona: x, y, ancho y alto, de 0 a 1. angulo: 0, 90 o 180
void carrete_muestra(const uint8_t *bgra, int fila, int bw, int bh, const float *zona, int angulo, int p3, float *sal, int w, int h);
void carrete_blanco(float x, float y, float *m);                     // del blanco de la escena (x, y) al de la luz de día: matriz de 3x3
float carrete_medio(const float *rgb, int w, int h);                 // el paso de luz que hay en medio de la imagen
void carrete_descocina(float *rgb, int n, const CarreteCocina *c, const float *blanco, float medio);      // de la imagen del iPhone a la luz de la escena
// tabla1: n x n x n de la imagen (0-1, tal cual) a la luz; tabla2: de la luz al carrete. mapa: pasos de luz por zonas. Las tablas, 4 x 16 bits
void carrete_tabla_luz(const CarreteCocina *c, const float *blanco, float medio, int p3, int n, uint16_t *tabla1);
int carrete_tabla(const float *rgb, int w, int h, const float *cara, int cw, int ch, const char *camara, const char *pelicula, const CarreteAjustes *a, int n, uint16_t *tabla2, float *mapa);
// compara lo que enseñaba el visor (visor: como sale de carrete_muestra) con la luz del RAW de esa misma foto. 0 si no se parecen lo bastante para fiarse
int carrete_mide(const float *visor, int w, int h, const float *luz, int lw, int lh, const float *blanco, CarreteCocina *c);
void carrete_cocina_junta(CarreteCocina *a, const CarreteCocina *b, float peso);
#ifdef __cplusplus
}
#endif
