# «Carrete» 3: RAW -> película (cualquiera) -> escáner. Todo sale de datos publicados + lo medido en Gold 200 real.
import numpy as np,cv2,json
from pelis import Peli,rp,WL
f32=np.float32; W=np.array([.2627,.678,.0593],f32)
def G(a,s): return a if s<=.05 else cv2.GaussianBlur(a,(0,0),float(s),borderType=cv2.BORDER_REFLECT_101)
def Gg(a,s):
    k=max(1,int(s/3)); 
    if k==1: return G(a,s)
    h,w=a.shape[:2]; b=cv2.resize(a,(max(2,w//k),max(2,h//k)),interpolation=cv2.INTER_AREA); return cv2.resize(G(b,s/k),(w,h),interpolation=cv2.INTER_LINEAR)
Z=np.load('g2.npz'); 
from ajuste2 import arma as _ar
GQ,GE,_=_ar(Z['v'],tuple(Z['ns']))
# grano (var = k0 + k1·densidad, medido en Gold 200 a 10,9 µm) y cuánto grano tiene cada película respecto a Gold (granularidad publicada)
GK=dict(k0=(1.5e-4,1.7e-4,1.4e-4),k1=(6.0e-4,2.6e-4,1.35e-3),s=(9.,21.,46.),p=(.62,.31,.07))
INFO={ # nombre, grano (sigma respecto a Gold), tamaño, halo rojo y verde (fracción de luz), nitidez, saturación de copia
 'gold200':('Kodak Gold 200',1.,1.,.014,.0035,1.),'portra400':('Kodak Portra 400',.88,1.,.012,.003,1.),'ultramax400':('Kodak UltraMax 400',1.12,1.05,.014,.0035,1.),
 'ektar100':('Kodak Ektar 100',.62,.85,.010,.0025,.85),'superia400':('Fujifilm Superia 400',1.12,1.05,.012,.003,1.),'fuji400':('Fujifilm 400',1.1,1.05,.012,.003,1.),
 'cinestill800t':('CineStill 800T',1.15,1.1,.17,.024,1.05),'trix400':('Kodak Tri-X 400',1.5,1.25,.012,.012,1.),'hp5plus400':('Ilford HP5 Plus',1.45,1.25,.012,.012,1.),
 'kodachrome64':('Kodak Kodachrome 64',.62,.85,.008,.001,.85),'velvia50':('Fujifilm Velvia 50',.5,.8,.006,.001,.8),'ektachromee100':('Kodak Ektachrome E100',.5,.8,.006,.001,.8)}
HR={'cinestill800t':(110,260,620)}       # sin capa antihalo: la luz rebota en la base y vuelve más lejos
class Film:
    def __init__(s,n):
        s.id=n; p=s.p=Peli(n); s.nombre,s.gr,s.gt,s.hr,s.hg,s.nit=INFO[n]; s.mono,s.rev=p.mono,p.rev
        gx=s.gx=np.linspace(-5,4,1801); s.dmin=np.array([c[1].min() for c in p.cur]); s.C=np.stack([np.interp(gx,*c)-m for c,m in zip(p.cur,s.dmin)])
        s.A=p.A.copy(); g=np.ones(3)
        # influencia entre capas: la publicada, escalada con lo que salió al medir Gold (publicado .2-.25 -> medido .05-.21)
        K=p.K.copy(); np.fill_diagonal(K,0); s.K=K*(.5 if s.rev else .7 if n=='ektar100' else .25); s.B=np.eye(3); s.sp=np.zeros(3)
        if n=='gold200': s.K,s.B,s.sp,s.A=GQ['K'],GQ['B'],GQ['sp'],GQ['A']
        elif not s.rev and not s.mono: s.B=GQ['B'].copy()   # el mismo escáner lee los tintes: lo medido en Gold vale para sus hermanas
        s.cero()
    def curva(s,x):
        u=np.clip((x+5)*200,0,1799.99); i=u.astype(np.int32); f=(u-i).astype(f32); C=s.C.astype(f32); return np.stack([C[c][i[...,c]]*(1-f[...,c])+C[c][i[...,c]+1]*f[...,c] for c in range(3)],-1)
    def dens(s,x,um=None):
        D=s.curva(x); K=s.K.astype(f32); k=K.sum(1)
        if um is None: V=D
        else: V=.35*D+.65*G(D,28/um)                      # el inhibidor se corre unas 30 micras: bordes con relieve
        x2=x+D*k-V@K.T
        if um is not None: x2=x2+.10*(D-V)
        return s.curva(x2)@s.B.T.astype(f32)
    def cero(s):                                          # dónde cae el gris bien expuesto
        xs=np.linspace(-3,2,1001); y=s.C[1]; gx=s.gx
        if s.rev: s.x0=float(gx[np.argmin(np.abs(y-(y.max()-.95)))])
        elif s.mono: s.x0=float(gx[np.argmin(np.abs(y-.62)+(gx>1.5)*9)])
        else: s.x0=float(gx[np.argmin(np.abs(s.C[0]-.48)+(gx>1.5)*9)])
def limpia(l,f=1.):                                       # quitar el ruido digital: si no, se confunde con el grano
    if f<=0: return l
    y=np.maximum(l@W,1e-5)[...,None]; c=np.log(np.maximum(l,1e-5)/y); L=np.log(y[...,0]); h=L-cv2.blur(L,(3,3)); s=float(np.median(np.abs(h))*1.48*1.06)
    sL=max(s*2.2*f,.004); Lf=cv2.bilateralFilter(L.astype(f32),7,sL,2.2); sm=np.clip((s-.012)/.03,0,1); L2=L*(1-sm)+Lf*sm
    g=cv2.resize(c,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA); g=cv2.bilateralFilter(g.astype(f32),9,.10+3*s,4); c2=cv2.resize(g,(l.shape[1],l.shape[0]),interpolation=cv2.INTER_LINEAR); d=np.clip(np.abs(c-c2).max(-1,keepdims=True)/(.12+4*s)-1,0,1); c=c2*(1-d)+c*d
    o=np.exp(L2)[...,None]*np.exp(c); return (o*(np.exp(L2)/np.maximum(o@W,1e-6))[...,None]).astype(f32)
def granos(D,um,rng,cant,tam,mono=False):
    h,w=D.shape[:2]; out=np.empty_like(D)
    for c in range(1 if mono else 3):
        k0,k1=(2.0e-4,6.5e-4) if mono else (GK['k0'][c],GK['k1'][c]); d=np.maximum(D[...,c],0); v0=k0+k1*d; n=np.zeros((h,w),f32); lam=np.maximum(d+.12,.02)
        for sg,p in zip(GK['s'],GK['p']):
            s=sg*tam/um/2; s2=1/(4*np.pi*max(s,.28)**2) if s>.45 else 1.; delta=v0*p*(10.9/um)**2*cant**2/s2/lam; mu=lam/np.maximum(delta,1e-6); e=((rng.poisson(np.minimum(mu,1e6))-mu)*delta).astype(f32); n+=G(e,s) if s>.45 else e
        out[...,c]=D[...,c]+n
    if mono: out[...,1]=out[...,2]=out[...,0]
    return out
def expone(F,l,ev=0.,um=None,halo=1.,suave=1.):           # l: Rec.2020 lineal, 0.18 = gris bien expuesto
    um=um or 36000/max(l.shape); E=np.maximum(rp((l/.18*2.**ev).astype(f32))@F.A.T.astype(f32),0); y=.045*E.mean(-1,keepdims=True); E=.5*(E+np.sqrt(E*E+y*y))          # ninguna capa es del todo ciega a un color
    if suave>0: E=E*(1-.15*suave)+.15*suave*Gg(E,60/um)    # la luz se extiende dentro de la emulsión (medido: 14-16 % a 60 µm, parte es del objetivo)
    if halo>0:
        q=l.max(-1); t=max(float(q.max())*.86,1e-4); m=np.clip((q-t)/(t*.14),0,1)**2; fr=float(m.mean()); LAMP=(1+14*m*np.clip(1-fr/.12,0,1)).astype(f32)   # una lámpara quemada en el RAW era mucho más fuerte: solo cuenta para el halo
        for c,a in ((0,F.hr),(1,F.hg)):
            if a>0: r=HR.get(F.id,(70,190,420)); s=E[...,c]*LAMP; E[...,c]+=halo*a*(.42*Gg(s,r[0]/um)+.36*Gg(s,r[1]/um)+.22*Gg(s,r[2]/um))
    E=np.dstack([G(E[...,c],F.nit*s/um) for c,s in enumerate((11.,8.5,8.))])
    return np.log10(np.maximum(E,2e-4)).astype(f32)+(F.sp+F.x0).astype(f32)
def revela(F,l,ev=0.,um=None,grano=1.,semilla=1,**k):
    um=um or 36000/max(l.shape); D=F.dens(expone(F,l,ev,um,**k),um)
    return granos(D,um,np.random.default_rng(semilla),F.gr*grano,F.gt,F.mono) if grano>0 else D
if __name__=='__main__':
    np.set_printoptions(precision=2,suppress=True,linewidth=170)
    for n in INFO:
        F=Film(n); x=np.log10(2.)*np.arange(-5,6.); D=F.dens(np.repeat(x[:,None],3,1).astype(f32)+(F.sp+F.x0).astype(f32)); print(n,'x0 %.2f'%F.x0,'\n',D.T)
