# La tabla de color a espectro salió de cartas y pigmentos: no ha visto cielos, sombra ni hojas de verdad. Aquí se corrige con luces y objetos reales, y donde no hay datos se queda igual.
import numpy as np,colour,warnings; warnings.filterwarnings('ignore')
from espectro import *
wl=WL; al=lambda s: np.clip(s.copy().align(sh,extrapolator_kwargs=dict(method='Constant')).values,0,1.2)
def D(k): v=colour.sd_CIE_illuminant_D_series(colour.temperature.CCT_to_xy_CIE_D(k)).align(sh).values; return v/v.mean()
def BB(k): v=colour.sd_blackbody(k,sh).values; return v/v.mean()
SOL=D(5500); g=lambda c,s: np.exp(-.5*((wl-c)/s)**2)
def reflejos():
    R=[];P=[]
    def pon(r,p): R.append(np.clip(r,.005,1.1)); P.append(p)
    for nm in ('BabelColor Average','ISO 17321-1'):
        for s in colour.SDS_COLOURCHECKERS[nm].values(): pon(al(s),1.)
    for s in colour.quality.cfi2017.load_TCS_CIE2017(colour.SpectralShape(380,780,5)).values.T: pon(s,.6)
    try:
        for s in colour.characterisation.read_training_data_rawtoaces_v1().align(sh).values.T: pon(s,.5)
    except Exception as e: print('sin ACES',e)
    rng=np.random.default_rng(5)
    for _ in range(140):                                   # hojas y hierba: pico verde, clorofila a 675 nm y el borde rojo hacia 700-715
        v=rng.uniform(.05,.22); a=rng.uniform(.02,.07); seco=rng.uniform(0,1)**2.2; r=a+v*g(rng.uniform(548,556),rng.uniform(26,36))+rng.uniform(.30,.5)/(1+np.exp(-(wl-rng.uniform(702,718))/rng.uniform(7,11))); s=.05+.45/(1+np.exp(-(wl-rng.uniform(560,600))/28)); pon(r*(1-seco)+s*seco*.6,.45)
    for _ in range(60): c=rng.uniform(.05,.9); pon(c*(1+rng.uniform(-.12,.12)*(wl-560)/200),.9)          # paredes, asfalto, nubes, ropa gris
    for _ in range(25): z=rng.uniform(.5,6); pon(.03+.5*np.exp(-z*np.interp(wl,[380,420,450,480,500,530,560,580,600,620,650,680,700,740,780],[.03,.02,.012,.015,.025,.045,.065,.09,.22,.27,.34,.45,.62,2.4,2.4])),.5)   # agua sobre fondo claro
    return np.array(R),np.array(P)
def corpus():
    R,P=reflejos(); S=[];W=[]
    for E,w in ((SOL,1.),(D(4800),.6),(D(6500),.9),(D(7500),.7),(D(10000),.55),(BB(4000),.35),(BB(3200),.45),(BB(2700),.45)): S+=list(R*E); W+=list(P*w)
    for n in np.arange(0,8.01,.25):                       # cielo despejado: el sol dispersado por el aire; con bruma y nubes, mezclado con blanco
        for b in (0,.15,.4,.7): s=SOL*(wl/550)**-n; S.append((1-b)*s/s.mean()+b*SOL); W.append(3.*np.exp(-max(n-4,0)/3))
    for k in (8000,10000,13000,18000,25000): S.append(D(k)); W.append(4.)
    for k in np.arange(2000,5000,250): S.append(BB(k)); W.append(1.5)
    return np.array(S),np.array(W)
S_,W_=corpus(); print('corpus',S_.shape)
uvp=lambda xy: np.stack([4*xy[...,0]/(-2*xy[...,0]+12*xy[...,1]+3),9*xy[...,1]/(-2*xy[...,0]+12*xy[...,1]+3)],-1)
def luzm(F):
    import fotos3 as fo; k=(fo.BR@fo.xyzw(5500))/(fo.BR@fo.xyzw(F.luz)); return fo.X2R@np.linalg.inv(fo.BR)@np.diag(k)@fo.BR@fo.R2X
def corrige(p,Tw,h=.011,lam=1.2):                          # Tw: tabla 192 ya normalizada (blanco = 1)
    E=ilum(p.luz); l=np.maximum(camara(S_/SOL,SOL),1e-6)
    if p.luz<5000: l=np.maximum(l@luzm(p).T,1e-6)
    v=(S_@p.L.T)/(E@p.L.T); XYZ=l@R2XYZ.T; b=XYZ.sum(-1); xy=XYZ[:,:2]/b[:,None]; o=np.maximum(capas_tabla(l,Tw),1e-6); d=np.log2(np.maximum(v,1e-6)/o)
    neu=np.linalg.norm(uvp(xy)-uvp(XYZ[-1:]*0+np.array([[.3127,.3290,0]]))[0,:2] if False else uvp(xy)-uvp(np.array([.3127,.3290])),axis=1); q=W_*np.exp(-(neu/.006)**2); d=d-(d*q[:,None]).sum(0)/q.sum() if p.luz>=5000 else d-np.average(d,axis=0,weights=W_).mean(); d=np.clip(d,-1.2,1.2)
    i=np.arange(N)/(N-1); a,c=np.meshgrid(i,i,indexing='ij'); x=1-np.sqrt(a); y=c*np.maximum(1-x,1e-9); G=uvp(np.stack([x,y],-1)).reshape(-1,2); U=uvp(xy); num=np.zeros((len(G),3)); den=np.zeros(len(G))
    for j in range(0,len(G),4096): K=np.exp(-.5*((G[j:j+4096,None]-U[None])**2).sum(-1)/h**2)*W_; num[j:j+4096]=K@d; den[j:j+4096]=K.sum(1)
    dl=(num/(den+lam)[:,None]).reshape(N,N,3); T2=Tw*2**dl; o2=np.maximum(capas_tabla(l,T2),1e-6); d2=np.log2(np.maximum(v,1e-6)/o2); d2-=np.median(d2); f=lambda z,w:np.sqrt((z**2*w[:,None]).sum(0)/w.sum()); print(p.n,'error por capa (pasos) antes',f(d,W_).round(3),'después',f(d2,W_).round(3)); w=capas_tabla(np.full((1,3),.184),T2)[0]/.184
    return T2/w if p.luz>=5000 else T2
if __name__=='__main__':
    for n in ('gold200','velvia50'): 
        p=Peli(n); T=tabla(p); w=capas_tabla(np.full((1,3),.184),T)[0]/.184; corrige(p,T/w)
