# Diseña las emulsiones de cada capa: qué cristales tiene que haber para que, revelados uno a uno, den la curva publicada de la película
import numpy as np,ctypes,cv2,os
from scipy.optimize import nnls
from scipy.stats import gamma,norm
f32=np.float32; K=4                                       # un cristal necesita unos 4 fotones para poder revelarse
SA=.42; q=(np.arange(1024)+.5)/1024; TAM=np.exp(SA*norm.ppf(q)-SA*SA/2).astype(f32); UMB=gamma.ppf((np.arange(4096)+.5)/4096,K).astype(f32)
ORD=np.random.default_rng(5).permutation(1024); 
C=ctypes.CDLL('/home/claude/est/cristales.so'); _p=np.ctypeslib.ndpointer(f32,flags='C'); 
C.emulsion.argtypes=[_p]+[ctypes.c_int]*4+[ctypes.c_float,_p,ctypes.c_int,ctypes.c_int,_p,_p,ctypes.c_float,ctypes.c_uint64,_p,np.ctypeslib.ndpointer(np.float64)]
C.microscopio.argtypes=[_p]+[ctypes.c_int]*4+[ctypes.c_float,_p,ctypes.c_int,ctypes.c_int,_p,_p,ctypes.c_float,ctypes.c_uint64]+[ctypes.c_int]*5+[ctypes.c_float,ctypes.c_int,_p]
_l=np.linspace(-3,4,1401); _P=np.array([(TAM*gamma.cdf(10**v*TAM,K)).mean() for v in _l])      # tinte medio (por tamaño) según luz media absorbida
resp=lambda x,v: np.interp(x-v+np.log10(3.67),_l,_P,left=0,right=_P[-1])
class Capa:
    """curva: densidad pedida según log de luz (gx). da .v (sensibilidad), .D (densidad que puede dar cada emulsión), .area (tamaño del cristal), y x->x' para clavar la curva"""
    def __init__(s,gx,curva,n=5):
        ok=(gx>-4)&(gx<3.6); x=gx[ok][::6]; y=curva[ok][::6]; V=np.arange(-3.2,3.3,.2); A=np.stack([resp(x,v) for v in V],1); w=np.ones(len(x)); r=1e-3*np.eye(len(V)); c,_=nnls(np.r_[A,r],np.r_[y,np.zeros(len(V))])
        while (c>0).sum()>n:                              # quedarse con n emulsiones: juntar la más floja con su vecina
            i=np.where(c>0)[0]; j=i[np.argmin(c[i])]; V2=np.delete(V,j); A=np.stack([resp(x,v) for v in V2],1); V=V2; c,_=nnls(np.r_[A,1e-3*np.eye(len(V))],np.r_[y,np.zeros(len(V))])
        k=c>1e-4; s.v=V[k]; s.D=c[k]; s.area=10**(-.30*(s.v-s.v.mean())); s.xs=np.linspace(-5,4,1801); m=sum(d*resp(s.xs,v) for d,v in zip(s.D,s.v)); s.err=float(np.abs(np.interp(x,s.xs,m)-y).max()); m=np.maximum.accumulate(m+1e-7*np.arange(1801)); s.map=np.interp(np.interp(s.xs,gx,curva),m,s.xs); s.med=np.interp(s.xs,gx,curva)+.012*(s.D.sum()-np.interp(s.xs,gx,curva))
    def xp(s,x): return np.interp(x,s.xs,s.map).astype(f32)
Q0=.36; GRUMO=(.015,.020)      # tinte por cristal (µm²·densidad): da unos 8 millones de cristales por mm² y capa, lo normal en película. GRUMO: cuánto se apelotonan a 5 y a 13 µm
FRENO=np.array([.82,.60,.70])   # el revelador agotado y los frenos (DIR) alisan lo que sobra de tinte: calibrado con el grano de los negativos reales de Gold 200. En blanco y negro .37 da RMS 17 a densidad 1, lo que publica Kodak para Tri-X
def G(a,s): return a if s<.05 else cv2.GaussianBlur(a,(0,0),float(s),borderType=cv2.BORDER_REFLECT_101)
def grumo(w,h,um,semilla,k=1.):                            # la gelatina nunca reparte los cristales del todo igual
    r=np.random.default_rng(semilla); g=0
    for s,a in zip((5.,13.),GRUMO):
        n=G(r.standard_normal((h,w)).astype(f32),s/um); g=g+n*f32(a*k/float(n.std()))
    return np.exp(g-g.var()/2).astype(f32)
def cultiva(x,capa,um,c,cant=1.,semilla=1,celda=5.,mono=False,velo=.012,cuenta=None,nube=3.4):
    """x: log de luz por punto (h x w, a 'um' micras). Devuelve densidad de tinte (misma medida), hecha con cristales. cant: grano respecto a Gold"""
    h,w=x.shape; m=max(1,int(round(um/celda))); W,H=w*m,h*m; p=um/m; q0=Q0*(1.7 if mono else 1.)*max(cant,.7)**.8; fr=FRENO[c]*cant/max(cant,.7)**.4 if not mono else .37*cant; xp=capa.xp(x); D=np.zeros((h,w),f32); cuenta=cuenta if cuenta is not None else np.zeros(2); gr=grumo(w,h,um,semilla*31+c,min(cant,1.6)); o=np.empty((H,W),f32)
    for e,(v,d,a) in enumerate(zip(capa.v,capa.D,capa.area)):
        N=d/(q0*a)*p*p; luz=(10**(xp-f32(v))*f32(3.67)).astype(f32); C.emulsion(luz,w,h,W,H,N,gr,w,h,TAM,UMB,velo,(semilla*1000003+c*101+e)&0xffffffff,o,cuenta)
        y=o.reshape(h,m,w,m).mean((1,3)) if m>1 else o.copy(); D+=G(y,nube*np.sqrt(a)/um)*f32(q0*a/p/p)
    M=np.interp(x,capa.xs,capa.med).astype(f32); return np.maximum(M+(D-M)*f32(fr),0)
def velo_de(capa,velo=.012): return float(velo*capa.D.sum())
def lupa(x,capa,um,c,x0,y0,nx,ny,z,cant=1.,semilla=1,celda=5.,mono=False,velo=.012,modo=0):
    """los MISMOS cristales de cultiva(), dibujados uno a uno en una ventana de nx x ny celdas a z puntos por celda"""
    h,w=x.shape; m=max(1,int(round(um/celda))); W,H=w*m,h*m; p=um/m; q0=Q0*(1.7 if mono else 1.)*max(cant,.7)**.8; xp=capa.xp(x); gr=grumo(w,h,um,semilla*31+c,min(cant,1.6)); T=np.zeros((ny*z,nx*z),f32)
    for e,(v,d,a) in enumerate(zip(capa.v,capa.D,capa.area)):
        N=d/(q0*a)*p*p; luz=(10**(xp-f32(v))*f32(3.67)).astype(f32); o=np.zeros((ny*z,nx*z),f32); r=(.42 if modo else 1.15)*np.sqrt(a)/p
        C.microscopio(luz,w,h,W,H,N,gr,w,h,TAM,UMB,velo,(semilla*1000003+c*101+e)&0xffffffff,int(x0),int(y0),nx,ny,z,r,modo,o)
        T=np.maximum(T,o) if modo else T+o*f32(q0*a/p/p)
    return T
if __name__=='__main__':
    from motor3 import Film
    for n in ('gold200','portra400','trix400','ektar100','cinestill800t'):
        F=Film(n); print(n); 
        for c in range(1 if F.mono else 3): e=Capa(F.gx,F.C[c]); print('  ','RGB'[c],'sensib.',e.v.round(1),'dens.',e.D.round(2),'área rel.',e.area.round(2),'error máx de curva %.3f'%e.err)
