// Cristal a cristal. Cada celda de la emulsión tiene sus cristales; cada uno, su sitio, su tamaño y su suerte con los fotones. Se decide uno por uno si se revela.
// gcc -O3 -march=native -ffast-math -fopenmp -shared -fPIC cristales.c -o cristales.so -lm
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#define NA 1024
#define NT 4096
static inline uint64_t mezcla(uint64_t z){z+=0x9e3779b97f4a7c15ULL;z=(z^(z>>30))*0xbf58476d1ce4e5b9ULL;z=(z^(z>>27))*0x94d049bb133111ebULL;return z^(z>>31);}
static inline uint64_t sig(uint64_t*s){uint64_t x=*s;x^=x<<13;x^=x>>7;x^=x<<17;return *s=x;}
static inline float u01(uint64_t r){return (float)(r>>40)*5.9604645e-8f;}
static int cuantos(float m,uint64_t*s){                // Poisson: cuántos cristales le tocaron a esta celda
  if(m<=0)return 0; if(m<24){float L=expf(-m),p=1;int k=0;do{k++;p*=u01(sig(s))+1e-9f;}while(p>L);return k-1;}
  float a=u01(sig(s))+1e-9f,b=u01(sig(s)); float g=sqrtf(-2*logf(a))*cosf(6.2831853f*b); int k=(int)(m+sqrtf(m)*g+.5f); return k<0?0:k; }
// luz: cuantos medios que absorbe un cristal de tamaño 1 (w0 x h0). N: cristales por celda. grumo: campo de densidad de cristales (gw x gh, misma extensión). tam[]: tamaños; umb[]: fotones que pide cada cristal
// sal: tinte por celda (W x H). Devuelve cuántos cristales se han mirado y cuántos se han revelado
void emulsion(const float*luz,int w0,int h0,int W,int H,float N,const float*grumo,int gw,int gh,const float*tam,const float*umb,float velo,uint64_t semilla,float*sal,double*cuenta){
  double tot=0,rev=0; memset(sal,0,sizeof(float)*(size_t)W*H); int B=64,nb=(H+B-1)/B;
  for(int par=0;par<2;par++){
  #pragma omp parallel for schedule(dynamic,1) reduction(+:tot,rev)
  for(int b=par;b<nb;b+=2){ int y1=(b+1)*B<H?(b+1)*B:H; for(int y=b*B;y<y1;y++){
    float fy=(y+.5f)*h0/H-.5f; if(fy<0)fy=0; int iy=(int)fy; if(iy>h0-2)iy=h0-2; float ty=fy-iy; if(ty>1)ty=1; const float*A=luz+(size_t)iy*w0,*C=A+w0;
    float gy=(y+.5f)*gh/H-.5f; if(gy<0)gy=0; int jy=(int)gy; if(jy>gh-2)jy=gh-2; float sy=gy-jy; if(sy>1)sy=1; const float*P=grumo+(size_t)jy*gw,*Q=P+gw;
    float*o0=sal+(size_t)y*W; int yb=y+1<H?y+1:y; float*o1=sal+(size_t)yb*W;
    for(int x=0;x<W;x++){
      float fx=(x+.5f)*w0/W-.5f; if(fx<0)fx=0; int ix=(int)fx; if(ix>w0-2)ix=w0-2; float tx=fx-ix; if(tx>1)tx=1;
      float l=(A[ix]*(1-tx)+A[ix+1]*tx)*(1-ty)+(C[ix]*(1-tx)+C[ix+1]*tx)*ty;
      float gx=(x+.5f)*gw/W-.5f; if(gx<0)gx=0; int jx=(int)gx; if(jx>gw-2)jx=gw-2; float sx=gx-jx; if(sx>1)sx=1;
      float g=(P[jx]*(1-sx)+P[jx+1]*sx)*(1-sy)+(Q[jx]*(1-sx)+Q[jx+1]*sx)*sy;
      uint64_t s=mezcla(semilla^mezcla(((uint64_t)y<<32)|(uint32_t)x))|1; int n=cuantos(N*g,&s); tot+=n; int xb=x+1<W?x+1:x; float a00=0,a10=0,a01=0,a11=0; int k=0;
      for(int i=0;i<n;i++){ uint64_t r=sig(&s); float a=tam[r>>54]; float t=umb[(r>>42)&(NT-1)]; 
        int si=(l*a>=t)|((((r>>30)&4095)*2.44140625e-4f)<velo);               // ¿ha juntado fotones bastantes? (o se revela solo: velo)
        float px=((r>>15)&32767)*3.0517578e-5f,py=(r&32767)*3.0517578e-5f; float q=si?a:0.f; k+=si; float p1=q*px,p0=q-p1; a01+=p0*py;a11+=p1*py;a00+=p0*(1-py);a10+=p1*(1-py); }
      rev+=k; o0[x]+=a00;o0[xb]+=a10;o1[x]+=a01;o1[xb]+=a11; } } } }
  cuenta[0]+=tot;cuenta[1]+=rev; }
// los mismos cristales, dibujados al microscopio: ventana (x0,y0) en celdas, n x n celdas, a 'z' puntos por celda. modo 0: tinte de los revelados; 1: todos los cristales antes de revelar
void microscopio(const float*luz,int w0,int h0,int W,int H,float N,const float*grumo,int gw,int gh,const float*tam,const float*umb,float velo,uint64_t semilla,int x0,int y0,int nx,int ny,int z,float radio,int modo,float*sal){
  int SW=nx*z,SH=ny*z; for(int y=y0-3;y<y0+ny+3;y++)for(int x=x0-3;x<x0+nx+3;x++){ if(x<0||y<0||x>=W||y>=H)continue;
    float fy=(y+.5f)*h0/H-.5f; if(fy<0)fy=0; int iy=(int)fy; if(iy>h0-2)iy=h0-2; float ty=fminf(fy-iy,1); const float*A=luz+(size_t)iy*w0,*C=A+w0; float fx=(x+.5f)*w0/W-.5f; if(fx<0)fx=0; int ix=(int)fx; if(ix>w0-2)ix=w0-2; float tx=fminf(fx-ix,1); float l=(A[ix]*(1-tx)+A[ix+1]*tx)*(1-ty)+(C[ix]*(1-tx)+C[ix+1]*tx)*ty;
    float gy=(y+.5f)*gh/H-.5f; if(gy<0)gy=0; int jy=(int)gy; if(jy>gh-2)jy=gh-2; float sy=fminf(gy-jy,1); const float*P=grumo+(size_t)jy*gw,*Q=P+gw; float gx=(x+.5f)*gw/W-.5f; if(gx<0)gx=0; int jx=(int)gx; if(jx>gw-2)jx=gw-2; float sx=fminf(gx-jx,1); float g=(P[jx]*(1-sx)+P[jx+1]*sx)*(1-sy)+(Q[jx]*(1-sx)+Q[jx+1]*sx)*sy;
    uint64_t s=mezcla(semilla^mezcla(((uint64_t)y<<32)|(uint32_t)x))|1; int n=cuantos(N*g,&s);
    for(int i=0;i<n;i++){ uint64_t r=sig(&s); float a=tam[r>>54],t=umb[(r>>42)&(NT-1)]; int si=(l*a>=t)|((((r>>30)&4095)*2.44140625e-4f)<velo); if(!modo&&!si)continue; float px=((r>>15)&32767)*3.0517578e-5f,py=(r&32767)*3.0517578e-5f;
      float cx=(x-x0+px+.5f)*z,cy=(y-y0+py+.5f)*z; uint64_t h=mezcla(r); float R=radio*z*sqrtf(a); float f1=u01(h)*6.283f,f2=u01(mezcla(h))*6.283f; float q=a/(3.14159f*R*R)*z*z; int m=(int)(R*1.6f)+2;
      for(int v=(int)cy-m;v<=(int)cy+m;v++)for(int u=(int)cx-m;u<=(int)cx+m;u++){ if(u<0||v<0||u>=SW||v>=SH)continue; float dx=u+.5f-cx,dy=v+.5f-cy,d=sqrtf(dx*dx+dy*dy); float th=atan2f(dy,dx); float rr;
        if(modo){ float c=cosf(fmodf(th+f1+6.2832f,1.0472f)-.5236f); rr=R*.90f/c; } else rr=R*(1+.22f*sinf(2*th+f1)+.16f*sinf(3*th+f2)); float k=(rr-d)/(modo?1.f:R*.45f)+.5f; if(k<=0)continue; if(k>1)k=1; float*o=sal+(size_t)v*SW+u; if(modo){ if(si) *o=fmaxf(*o,1.f*k); else *o=fmaxf(*o,.35f*k);} else *o+=q*k; } } } }
