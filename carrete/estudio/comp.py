import numpy as np,cv2,json,subprocess
from escaner import *
s2l=lambda x: np.where(x<=.04045,x/12.92,((np.maximum(x,0)+.055)/1.055)**2.4); l2s=lambda x: np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
R2S=np.array([[1.6605,-.5876,-.0728],[-.1246,1.1329,-.0083],[-.0182,-.1006,1.1187]])
def base(l,ev):          # una foto digital normal: sRGB con curva de cámara
    x=np.maximum(l@R2S.T,0)*2**ev; y=x*(1+x/6.25)/(1+x)*1.12; y=np.clip(y,0,1); c=l2s(y); return np.clip(c+.10*np.sin(2*np.pi*(c-.02))*-.5*(1),0,1)
if __name__=='__main__':
    q,sp,ev,fl=carga('mio.npz'); cal=calibra(q,sp); print('ganancias escaner',cal)
    for n in (13,17,18):
        z=np.load(f'par{n}.npz'); D,l,g=z['d'],z['l'],z['g']; full=np.load(f'dig{n}.npy'); s=cv2.resize(full,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA)
        q2,sp2,ev2,fl2=carga(f'mio_sin{n}.npz')
        from ajuste import informe; v=np.load(f'mio_sin{n}.npz'); e,f,_,_=informe(v['v'],tuple(v['ns']),n)
        t=lambda D: D*cal[0]+cal[1]; ex=-np.median(t(D)[g][:,1]); ex=ex-.25 if n!=13 else ex; print(n,'ev copia',ex,'ev cam',e,'velo',f)
        real=escanea(D,cal,ex); mio=escanea(negativo(s,dict(q2,sp=sp2+e,fl=f*.01)),cal,ex); y=s@np.array([.2627,.678,.0593]); dg=base(s,np.log2(.2/np.median(y)) if n==13 else np.log2(.16/np.median(y)))
        for k,a in (('real',real),('mio',mio),('dig',dg)): cv2.imwrite(f'c_{k}{n}.png',(np.clip(a,0,1)[...,::-1]*255+.5).astype(np.uint8))
