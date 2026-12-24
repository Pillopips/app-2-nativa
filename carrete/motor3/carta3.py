# Portra 400 y UltraMax reales con carta de color (Analog.Cafe): ¿caen los colores donde dice el motor?
from escaner3 import *; from skimage.color import rgb2lab,deltaE_ciede2000 as dE
im=cv2.imread('ref/portra400_0.png')[...,::-1].astype(f32)/255; iu=cv2.imread('ref/ultramax_0.png')[...,::-1].astype(f32)/255
N=['white 9.5 (.05 D)','cyan','orange','bluish green','neutral 8 (.23 D)','magenta','purplish blue','blue flower','neutral 6.5 (.44 D)','yellow','moderate red','foliage','neutral 5 (.70 D)','red','purple','blue sky','neutral 3.5 (1.05 D)','green','yellow green','light skin','black 2 (1.5 D)','blue','orange yellow','dark skin']
xy=lambda i:(364+ (i%4)*38.6-(i//4)*.6, 825+(i//4)*39.6)
def saca(a): return np.array([np.median(a[int(y)-9:int(y)+9,int(x)-9:int(x)+9].reshape(-1,3),0) for x,y in map(xy,range(24))])
from pelis import REF,ilum
import warnings; warnings.filterwarnings('ignore'); sd=colour.SDS_COLOURCHECKERS['BabelColor Average']; from pelis import sh
Rf=np.array([sd[n].copy().align(sh).values for n in N]); E=ilum(5500); from pelis import camara; l=camara(Rf,E)
dg=np.clip(l2s(np.maximum(l@colour.matrix_RGB_to_RGB('ITU-R BT.2020','sRGB',chromatic_adaptation_transform=None).T,0)),0,1)
def iguala(x,t):    # se le iguala brillo, contraste y tinte (cada color, una recta): lo que cambia de un escaneo a otro
    a,b=rgb2lab(x[:,None])[:,0],rgb2lab(t[:,None])[:,0]; A=np.c_[a[:,0],a[:,0]**2,np.ones(24)]; y=a.copy(); y[:,0]=A@np.linalg.lstsq(A,b[:,0],rcond=None)[0]; g=[i for i in range(0,24,4)]; y[:,1:]+=np.median(b[g,1:]-a[g,1:],0); return y,b
for nm,t in (('portra400',saca(im)),('ultramax400',saca(iu))):
    res={}
    for f in ('portra400','ultramax400','gold200','ektar100'):
        F=Film(f); x=np.log10(np.maximum(rp((l/.18).astype(f32))@F.A.T,2e-4)).astype(f32)+(F.sp+F.x0).astype(f32); o,_=copia(F,F.dens(x[None]),ev=0,lab=0); res[f]=o[0]
    res['digital']=dg
    for k,o in res.items():
        y,b=iguala(o.astype(float),t.astype(float)); e=dE(b,y); c=[i for i in range(24) if i%4]; print(nm,'real frente a',k,'%.2f'%e[c].mean(),'croma mía/real %.2f'%(np.hypot(*y[c,1:].T).mean()/np.hypot(*b[c,1:].T).mean()), {N[i][:10]:round(float(e[i]),1) for i in np.argsort(-e)[:5]})
    p=np.zeros((6*80,4*80*3+20,3),f32)
    for i in range(24):
        r,cx=i//4,i%4
        for j,s in enumerate((t,res[nm],dg)): p[r*80:r*80+74,j*330+cx*80:j*330+cx*80+74]=s[i]
    guarda(f'v_carta_{nm}.png',p)
