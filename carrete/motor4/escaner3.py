# Escáner de laboratorio: el mismo para todos los negativos. Coloca los medios, corrige solo parte del tinte (como el laboratorio) y no quema las luces.
import numpy as np,cv2
from motor3 import *
import colour
NX=np.array([-1.5,-1.2,-.9,-.6,-.3,0.]); NY=np.array([.004,.016,.054,.194,.416,.684])
from scipy.interpolate import PchipInterpolator
gs=np.linspace(-1.8,2.6,2201); _lo=PchipInterpolator(np.r_[-1.8,NX,.12],np.r_[.0,NY,.776])
def _t(s,h=.31): return np.where(s<=0,_lo(np.minimum(s,.1)),.684+h*(1-np.exp(-np.maximum(s,0)*.83/h)))
TT=np.clip(_t(gs),0,1).astype(f32)
def tono(s): return np.interp(s,gs,TT).astype(f32)
def pend(F,a=-2,b=2.5):                                    # contraste de cada capa en grises, por década de luz
    x=np.log10(2.)*np.array([a,b]); D=F.dens(np.repeat(x[:,None],3,1).astype(f32)+(F.sp+F.x0).astype(f32)); return (D[1]-D[0])/(x[1]-x[0])
ORO=None
def cal(F,PE=.77,mio=.78):
    global ORO
    if ORO is None: ORO=pend(Film('gold200'))
    p=pend(F); c=np.mean(p/ORO)                             # películas con más o menos contraste lo conservan (a medias, como un escáner real)
    g=PE/ORO*(1-mio)+PE*c**.6/p*mio
    if F.mono: g=np.full(3,PE*1.02/p[1])
    d=F.dens(np.zeros((1,3),f32)+(F.sp+F.x0).astype(f32))[0]; F.d0=float(d[1]); return g.astype(f32),(-g*d-.235).astype(f32)   # gris -> 0,47
# diapositiva: la luz atraviesa los tintes de verdad (espectro)
def lutdia(F,n=33):
    p=F.p; dye=p.dye; g=lambda c,s:np.exp(-.5*((WL-c)/s)**2)/np.exp(-.5*((WL-c)/s)**2).sum(); SM=np.array([[d@g(c,s) for d in dye] for c,s in ((640,14),(538,12),(445,12))]); a=np.linspace(0,4,n); D=np.stack(np.meshgrid(a,a,a,indexing='ij'),-1)@np.linalg.inv(SM).T
    from pelis import ilum,CMF
    E=ilum(5000); T=10**(-(D@dye)); XYZ=(T*E)@CMF/(E@CMF)[1]; A=colour.adaptation.matrix_chromatic_adaptation_VonKries(E@CMF/(E@CMF)[1],np.array([.95046,1,1.08906]),transform='Bradford'); return (XYZ@A.T@colour.RGB_COLOURSPACES['sRGB'].matrix_XYZ_to_RGB.T).astype(f32)
def tri(L,D):
    n=L.shape[0]; u=np.clip(D/4*(n-1),0,n-1.001); i=u.astype(int); f=(u-i).astype(f32); o=0
    for a in (0,1):
        for b in (0,1):
            for c in (0,1): o=o+L[i[...,0]+a,i[...,1]+b,i[...,2]+c]*((f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2]))[...,None]
    return o
l2s=lambda x: np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
def mide(S,claro=0.):                                      # exposición de la copia, como el operador
    y=cv2.resize(S[...,1],(256,256),interpolation=cv2.INTER_AREA); p=np.percentile(y,[8,50,92,97]); m=.20*p[0]+.5*p[1]+.30*p[2]; return float(np.clip(min(-m-.24+.24*np.clip(1-(p[2]-p[0])/.95,0,1),.84-p[3],.52-p[2]),-1.6,1.6))+claro
def tinte(S,lab):                                          # el laboratorio quita parte del tinte general
    s=cv2.resize(S,(96,96),interpolation=cv2.INTER_AREA).reshape(-1,3); d=np.c_[s[:,0]-s[:,1],s[:,2]-s[:,1]]; w=np.exp(-((s[:,1]+.25)/.5)**2)*np.exp(-(d**2).sum(1)/.24**2)+1e-6; m=(d*w[:,None]).sum(0)/w.sum(); return np.clip(-lab*m,-.45,.45)
def eje(F):                                               # la diapositiva se fabrica para que el gris salga gris: se corrige el eje de grises casi entero y se deja su carácter
    F.L=lutdia(F); F.mx=F.C.max(1); x=np.log10(2.)*np.linspace(-7,5,97); D=F.dens(np.repeat(x[:,None],3,1).astype(f32)+(F.sp+F.x0).astype(f32)); T=np.maximum(F.mx-D,0)
    U=T.astype(float).copy()
    for _ in range(40):
        q=np.maximum(tri(F.L,U.astype(f32)),1e-5); Y=q@np.array([.2126,.7152,.0722]); U=np.clip(U+.6*np.log10(q/Y[:,None]),0,3.99)
    F.eje=[]
    for c in range(3): o=np.argsort(T[:,c]); u=np.maximum.accumulate(T[o,c]+1e-6*np.arange(len(o))); F.eje.append((u,(U-T)[o,c]*.88))
def dia(F,D,e,lab):
    if not hasattr(F,'eje'): eje(F)
    T=np.maximum(F.mx-D,0).astype(f32); T=np.stack([T[...,c]+np.interp(T[...,c],*F.eje[c]).astype(f32) for c in range(3)],-1)
    lin=np.maximum(tri(F.L,np.maximum(T,0)),0); Y=np.maximum(lin@np.array([.2126,.7152,.0722],f32),1e-5); k=2.**e*1.18; Z=(Y*k)**.80*.93; Z=np.where(Z>.6,.6+.40*(1-np.exp(-(Z-.6)/.40)),Z); q=SATD.get(F.id,.88); o=(Y[...,None]+(lin-Y[...,None])*q)*(Z/Y)[...,None]; o=np.maximum(o,0)
    m=o.max(-1,keepdims=True); o=np.where(m>1,Z[...,None]+(o-Z[...,None])*np.clip((1-Z[...,None])/np.maximum(m-Z[...,None],1e-4),0,1),o); return np.clip(l2s(np.maximum(o,0)),0,1).astype(f32),e
RARO={'gold200':((.055,-.045,.035),(.035,-.012,-.035)),'ultramax400':((.05,-.04,.035),(.03,-.01,-.03)),'portra400':((.0,-.015,.035),(-.0,.008,-.02)),'ektar100':((-.01,-.02,.06),(.035,-.01,-.01)),'superia400':((.0,.025,-.005),(.0,.01,-.02)),'fuji400':((.0,.03,-.01),(.0,.01,-.02))}
SATD={'velvia50':.80,'ektachromee100':.86,'kodachrome64':.95}
BASE={'gold200':(.018,-.034),'ultramax400':(.014,-.026),'portra400':(.012,-.016),'cinestill800t':(0,.0),'superia400':(-.045,-.035)}   # el punto de color que elige el laboratorio
def copia(F,D,claro=0.,lab=.26,ev=None,luz=(0,0,0),sat=1.):
    if F.rev: return dia(F,D,ev if ev is not None else claro,lab)
    if not hasattr(F,'cal'): F.cal=cal(F)
    S=D*F.cal[0]+F.cal[1]; e=mide(S,claro) if ev is None else ev; S=S+f32(e)+np.asarray(luz,f32)
    if F.mono: return tono(S),e
    if lab>0: t=tinte(S,lab); b=BASE.get(F.id,(0,0)); S[...,0]+=f32(t[0]+b[0]); S[...,2]+=f32(t[1]+b[1])
    b0=F.cal[1]; wb=np.exp(-(np.maximum(D.mean(-1),0)/.16)**2)[...,None]; S=S-wb.astype(f32)*((b0-b0.mean())*.85).astype(f32)      # la base sin exponer es el negro: sale negra
    # negros: el laboratorio iguala casi todo el tinte de la zona más oscura
    z=cv2.resize(S,(192,192),interpolation=cv2.INTER_AREA).reshape(-1,3); q=np.percentile(z.mean(1),3); n=z[z.mean(1)<=q].mean(0); m=n.mean(); w=np.clip((-.12-S.mean(-1))/max(-.12-m,.25),0,1.2); S=S-(w[...,None]*((n-m)*0.3)).astype(f32)
    # con poca o mucha luz las tres capas dejan de ir a la par: el tinte medido por Dehancer en cada caso (violeta por abajo, rosa y amarillo por arriba)
    r=RARO.get(F.id,((.02,-.02,.03),(.015,.0,-.02))); st=float(np.clip((np.median(D[::8,::8,1])-F.d0)/.23,-3,4)); a,b=np.clip(-st-1.1,0,2.4)/2.,np.clip(st-1.2,0,3)/2.
    v=np.clip((.15-S.mean(-1))/.7,0,1)[...,None]; S=S+(a*v*np.array(r[0],f32)+b*(1-v*.6)*np.array(r[1],f32)).astype(f32)
    if sat!=1: m=S.mean(-1,keepdims=True); S=m+(S-m)*f32(sat)
    return tono(S),e
def guarda(f,a,q=93): cv2.imwrite(f,(np.clip(a,0,1)[...,::-1]*255+.5).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,q])
if __name__=='__main__':
    np.set_printoptions(precision=0,suppress=True,linewidth=190)
    x=np.log10(2.)*np.arange(-5,6.)
    for n in INFO:
        F=Film(n)
        pass
        D=F.dens(np.repeat(x[:,None],3,1).astype(f32)+(F.sp+F.x0).astype(f32)); o,_=copia(F,D[None],ev=0,lab=0); print(n,'\n',(o[0].T*255))
