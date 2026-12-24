# Prueba a ciegas: el MISMO motivo, con película de verdad y con la digital pasada por toda la simulación. Cada fotograma, con un ajuste que NO lo ha visto. Los dos negativos pasan por el mismo escáner.
import sys; from analogica import *; from ajuste2 import arma
F=pelicula('gold200'); cal4(F)
for n,s in ((13,11),(17,12),(18,14)):
    z=np.load(f'g2_0.02_sin{n}.npz'); q,_,_=arma(z['v'],tuple(z['ns'])); H=pelicula('gold200'); H.A,H.K,H.B,H.sp=q['A'],q['K'],q['B'],q['sp']; H.x0=0.; H.c4=F.c4; e,f=float(z['e']),float(z['f'])
    D=np.load(f'D{n}.npy').astype(f32); l=tresdos((np.load(f'dig{n}.npy').astype(f32)+f32(f*.01))*f32(.18)); k=3600/max(l.shape); l=cv2.resize(l,None,fx=k,fy=k,interpolation=cv2.INTER_CUBIC)
    c=camara.CAM['reflex']; x,_,i=dispara(np.maximum(l,0),c,13,200,None,s); N=negativo(H,x,e/np.log10(2),10.,s); um=36000/max(D.shape)
    a=escanea(F,D,um*.93,np.random.default_rng(4),polv=0.); b=escanea(H,N,10.,np.random.default_rng(s)); print(n,i); st('real',a); st('mia',b); guarda(f'sal/ciega{n}_real.jpg',a,93); guarda(f'sal/ciega{n}_mia.jpg',b,93)
