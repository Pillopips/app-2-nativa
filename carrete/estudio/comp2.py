# lo mismo que comp.py pero con el motor completo, a tamaño entero, y con la escena que el modelo no ha visto
import numpy as np,cv2
from motor import *; from ajuste import informe
from comp import base
import sys
for n in (13,17,18):
    v=np.load(f'mio_sin{n}.npz'); ns=tuple(int(x) for x in v['ns']); e,f,_,_=informe(v['v'],ns,n); q,sp,_,_=carga(f'mio_sin{n}.npz'); D=np.load(f'D{n}.npy'); l=np.load(f'dig{n}.npy')
    z=np.load(f'par{n}.npz'); g=z['g']; ev=auto(entrada(D)); um=36000*.94/max(D.shape)
    N=revela(l,e/np.log10(2),velo=0,Q=q,SP=sp+0,um=36000/max(l.shape),halo=1.); 
    # el velo ajustado va como luz constante, igual que en el ajuste
    from modelo import negativo
    E0=l@q['M'].T; 
    def rev(l):
        E=np.maximum(l@q['M'].T,0).astype(f32); um2=36000/max(l.shape)
        for c,a in ((0,.014),(1,.0035)): E[...,c]+=a*(.6*Gg(E[...,c],45/um2)+.4*Gg(E[...,c],140/um2))
        E=np.dstack([G(E[...,c]+f32(abs(f)*.01),s/um2) for c,s in enumerate((9.5,7.,6.5))]); x=np.log10(np.maximum(E,1e-6)).astype(f32)+(sp+e).astype(f32); d=curva(x).astype(f32); K=q['K'].astype(f32); return granos(curva(x+d*K.sum(1)-d@K.T).astype(f32)@q['B'].T.astype(f32),um2,np.random.default_rng(1))
    M=rev(l); S=entrada(M); ev2=ev
    a,_=copia(D,ev=ev,suave=.5); b,_=copia(M,ev=ev2,suave=.5); print(n,'copia',round(ev,3)); guarda(f'r_real{n}.png',a); guarda(f'r_mio{n}.png',b)
