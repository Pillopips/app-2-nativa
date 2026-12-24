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
  int sin_azar;        // solo para comprobar contra el motor en Python
} CarreteAjustes;
typedef struct { float N, t, error_ev, foco_m; double cristales, revelados; } CarreteFicha;
typedef int (*CarreteAviso)(void *quien, float hecho, int fase);   // fase 0 cámara, 1 película, 2 copia. Devuelve 0 para parar
int carrete_abre(const void *datos, long n);                       // peliculas.bin
// rgb: luz lineal Rec.2020, 3 floats por punto, 0.18 = gris medio aproximado. cerca: 1/metros por punto, o NULL. salida: RGB de 8 bits (la reserva el motor; carrete_suelta)
int carrete_revela(const float *rgb, int w, int h, const float *cerca, const char *camara, const char *pelicula, const CarreteAjustes *a,
                   uint8_t **salida, int *sw, int *sh, CarreteFicha *ficha, CarreteAviso aviso, void *quien);
void carrete_suelta(void *p);
void carrete_limpia(float *rgb, int w, int h);                     // quita el ruido del sensor (RAW)
void carrete_desmovil(float *rgb, int w, int h);                   // deshace la cocina del móvil (HEIC, JPG)
void carrete_digital(const float *rgb, int w, int h, uint8_t *sal, int sw, int sh);        // la foto tal cual, para mirar o para calcular distancias
void carrete_cercania(const float *rgb, int w, int h, const float *mapa, int mw, int mh, float foco_x, float foco_y, float metros, float *sal); // mapa relativo -> 1/metros, ceñido a los bordes
int carrete_iso(const char *pelicula);
#ifdef __cplusplus
}
#endif
