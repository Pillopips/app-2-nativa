# «Carrete»: luz del RAW -> negativo (halo, capas, granos contados) -> escáner. Todo en densidad; nada se pega encima.
import numpy as np,cv2
from modelo import curva
from escaner import carga,calibra,tono
f32=np.float32
Q,SP,_,_=carga('/home/claude/est/mio.npz'); CAL=calibra(Q,SP)
def G(a,s): return a if s<=.05 else cv2.GaussianBlur(a,(0,0),s,borderType=cv2.BORDER_REFLECT_101)
def Gg(a,s):            # desenfoques anchos, en pequeño
    k=max(1,int(s/3)); 
    if k==1: return G(a,s)
    h,w=a.shape[:2]; b=cv2.resize(a,(max(2,w//k),max(2,h//k)),interpolation=cv2.INTER_AREA); return cv2.resize(G(b,s/k),(w,h),interpolation=cv2.INTER_LINEAR)
# grano medido en la película: varianza = k1·densidad (+ k0 de base), forma en micras, por capa (R,G,B del escáner)
GK=dict(k0=(1.5e-4,1.7e-4,1.4e-4),k1=(6.0e-4,2.6e-4,1.35e-3),fino=9.,medio=21.,grande=46.,peso=(.50,.38,.12))
def _campo(rng,h,w,um,lam=None):
    pass
def granos(D,um,rng,cant=1.,tam=1.):
    # cada píxel de película tiene un número contado de granos revelados (Poisson); el tinte de cada grano se reparte en su mancha
    out=np.empty_like(D); h,w=D.shape[:2]
    for c in range(3):
        v0=GK['k0'][c]+GK['k1'][c]*np.maximum(D[...,c],0); n=np.zeros((h,w),f32)
        for sg,p in zip((GK['fino'],GK['medio'],GK['grande']),GK['peso']):
            s=sg*tam/um/2; s2=1/(4*np.pi*max(s,.28)**2) if s>.45 else 1.   # suma de cuadrados de la mancha
            lam=np.maximum(D[...,c]+.12,.02)                                    # granos por píxel ∝ densidad
            delta=(v0*p*(10.9/um)**2*cant**2/s2/lam)                              # tinte por grano para que la varianza sea la medida (Selwyn)
            mu=lam/np.maximum(delta,1e-6); cnt=rng.poisson(np.minimum(mu,1e6)).astype(f32); e=(cnt-mu)*delta
            n+=G(e.astype(f32),s) if s>.45 else e
        out[...,c]=D[...,c]+n
    return out
def revela(l,ev=0.,velo=.01,Q=Q,SP=SP,grano=1.,tam=1.,halo=1.,nitidez=1.,semilla=1,um=None):
    h,w=l.shape[:2]; um=um or 36000/max(h,w); l=l.astype(f32)*f32(2.**ev)
    # velo del objetivo + difusión en la emulsión + halo rojo que rebota en la base
    E=l@Q['M'].T.astype(f32); E=np.maximum(E,0)
    if halo>0:
        for c,a in ((0,.014),(1,.0035)): E[...,c]+=halo*a*(.6*Gg(E[...,c],45/um)+.4*Gg(E[...,c],140/um))
    E+=velo*2.**ev*.35
    E=np.dstack([G(E[...,c],nitidez*s/um) for c,s in enumerate((9.5,7.,6.5))])
    x=np.log10(np.maximum(E,1e-6)).astype(f32)+SP.astype(f32); D=curva(x).astype(f32); K=Q['K'].astype(f32)
    D=curva(x+D*K.sum(1)-D@K.T).astype(f32)@Q['B'].T.astype(f32)
    return granos(D,um,np.random.default_rng(semilla),grano,tam) if grano>0 else D
# el escáner sigue el gris: en medios y luces el gris queda gris a cualquier exposición; en sombras se deja la calidez medida en la película
_xs=np.linspace(-3,3.2,621); _S=negativo_gris=None
def _sigue():
    from modelo import negativo
    l=np.repeat(10**_xs[:,None],3,1); S=negativo(l,dict(Q,sp=SP,fl=0))*CAL[0]+CAL[1]; w=1/(1+np.exp(-(_xs+.55)/.16)); T=[]
    for c in range(3):
        a=np.maximum.accumulate(S[:,c]+1e-6*np.arange(len(_xs))); T.append((a,w*(S[:,1]-S[:,c])))
    return T
SIGUE=_sigue()
def entrada(D,cal=CAL):
    S=D*cal[0].astype(f32)+cal[1].astype(f32)
    for c in (0,2): S[...,c]+=np.interp(S[...,c],*SIGUE[c]).astype(f32)
    return S
def auto(S,claro=0.):       # lo que hace el operador del laboratorio: colocar los medios y no quemar de más
    y=cv2.resize(S[...,1],(256,256),interpolation=cv2.INTER_AREA); p=np.percentile(y,[8,50,92,97]); return float(min(-(.15*p[0]+.55*p[1]+.3*p[2])-.16,.78-p[3]))+claro
def copia(D,claro=0.,luz=(0,0,0),ev=None,cal=CAL,suave=0.,nit=.0):
    S=entrada(D,cal); ev=auto(S,claro) if ev is None else ev; S=S+f32(ev)+np.asarray(luz,f32)
    if suave>0:              # escáner que comprime las luces antes de la curva
        t=.15; S=np.where(S>t,t+(S-t)/(1+suave*(S-t)),S)
    if nit>0: S=S+nit*(S-G(S,1.2))
    return tono(S),ev
def guarda(f,a,q=93): cv2.imwrite(f,(np.clip(a,0,1)[...,::-1]*255+.5).astype(np.uint8),[cv2.IMWRITE_JPEG_QUALITY,q])
if __name__=='__main__':
    xs=np.linspace(-2,1.5,8); print('x',xs,'\nD-dmin R G B',curva(np.repeat(xs[:,None],3,1)).round(2).tolist(),'\ngris 18% en caja: x donde R=.70 ->',np.interp(.70,curva(np.repeat(np.linspace(-2,2,400)[:,None],3,1))[:,0],np.linspace(-2,2,400)))
    # comprobar el grano: película real contra la mía, mismo tamaño de píxel (10,9 micras) y con el ruido de escaneo quitado
    k=48; import itertools; fr=np.hypot(*np.meshgrid(np.fft.fftfreq(k),np.fft.fftfreq(k))); f0=np.arange(.04,.5,.04)
    vr=np.load('grano_v.npy'); E=np.load('grano_esp.npy'); rng=np.random.default_rng(0)
    for d in (.2,.5,.8,1.1):
        g=granos(np.full((960,960,3),d,f32),10.9,rng)-d; s=g.std((0,1)); r=[float(np.sqrt(max(vr[1+c]+vr[4+c]*d+vr[7+c]*d*d,0))*.01) for c in range(3)]; print('densidad',d,'mío',s.round(4),'real',np.round(r,4))
    P=np.abs(np.fft.fft2(g.reshape(20,48,20,48,3).transpose(0,2,1,3,4),axes=(2,3)))**2; P=P.mean((0,1))
    for c in range(3): e=[P[...,c][(fr>=a)&(fr<a+.04)].mean() for a in f0]; t=[E[...,c][(fr>=a)&(fr<a+.04)].mean() for a in f0]; t=np.array(t)-min(t)*.9; e=np.array(e); print('RGB'[c],'forma mía ',(e/e[2:].mean()).round(2),'\n  real',(t/t[2:].mean()).round(2))
