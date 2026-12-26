# La réflex, pellizcando o con los números: que no haya saltos entre focales vecinas
from prol import *
L=proraw(4000); h,w=L.shape[:2]; ant=None; o=[]
for E in (12.,6.):
    ant=None
    for f in (35,42,49,50,51,59,61,84,85,86,99,101,120,134,135):
        r=.686*35/85; a,b=int(h*r),int(w*r); y,x=int((h-a)*.60),int((w-b)*.62); c=cv2.resize(L[y:y+a,x:x+b],(800,1200),interpolation=cv2.INTER_AREA)   # mismo encuadre a propósito: solo cambia el objetivo
        n,i=revela(c,'reflex','portra400',E,focal=float(f),metros=.9,liso=1,polvo=0.,lado=1200); d=0 if ant is None else np.abs(n.astype(float)-ant).mean(); ant=n.astype(float); print('EV %2d  %3d mm  f/%.2f 1/%-4d foco %.2f  cambio con la anterior %.2f'%(E,f,i['N'],i['t'],i['foco'],d),flush=True)
