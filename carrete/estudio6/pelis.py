# Datos físicos de cada película: qué ve cada capa, qué tinte deja y qué lee el escáner. Sale todo de las hojas publicadas (perfiles de Fotufilm, CC BY-SA 4.0).
import json,numpy as np,colour,warnings
warnings.filterwarnings('ignore')
S='/home/claude/ext/fotufilm-engine/Sources/FotufilmCore/Stocks/'
WL=np.arange(380,781,5.); sh=colour.SpectralShape(380,780,5)
CMF=colour.MSDS_CMFS['CIE 1931 2 Degree Standard Observer'].copy().align(sh).values
def ilum(k): 
    sd=colour.sd_CIE_illuminant_D_series(colour.temperature.CCT_to_xy_CIE_D(k*1.4388/1.438)) if k>=4000 else colour.sd_blackbody(k,sh)
    v=sd.align(sh).values; return v/v.mean()
def reflect(n=900,seed=3):
    r=[]
    for nm in ('BabelColor Average','ISO 17321-1'):
        for s in colour.SDS_COLOURCHECKERS[nm].values(): r.append(np.clip(s.copy().align(sh,extrapolator_kwargs=dict(method='Constant')).values,0,1))
    cc=len(r); g=np.random.default_rng(seed); t=np.linspace(-1,1,81)
    while len(r)<cc+n:                                  # familias lisas (Jakob-Hanika): mates, saturados, hojas, pieles
        a,b,c=g.normal(0,3.2),g.normal(0,3.2),g.normal(-.6,1.6); x=a*(t-g.uniform(-.7,.7))**2+b*t+c; q=.5+x/(2*np.sqrt(1+x*x)); q=.015+q*g.uniform(.25,.92); r.append(q)
    return np.array(r),cc
REF,NCC=reflect(); 
_=colour.RGB_COLOURSPACES['ITU-R BT.2020']; X2R=_.matrix_XYZ_to_RGB
def camara(R,E):           # lo que entrega un RAW bien balanceado: Rec.2020 lineal, blanco = 1
    k=(E@CMF)[1]; XYZ=(R*E)@CMF/k; W=E@CMF/k; A=colour.adaptation.matrix_chromatic_adaptation_VonKries(W,np.array([.95046,1,1.08906]),transform='Bradford'); return XYZ@A.T@X2R.T
def rp(l):                 # términos que no cambian con la exposición
    l=np.maximum(l,0); r,g,b=l[...,0],l[...,1],l[...,2]; return np.stack([r,g,b,np.sqrt(r*g),np.sqrt(g*b),np.sqrt(r*b)],-1)
def formula(c):                                          # perfiles sin curva publicada: la fórmula de Fotufilm (talón y hombro suaves)
    x=np.linspace(-5,4,901); sp=lambda u,w: w*np.logaddexp(0,u/w); f=lambda k: k['gamma']*np.clip(sp(x-k['toe'],k['toeWidth'])-sp(x-k['shoulder'],k['shoulderWidth']),0,k['shoulder']-k['toe']); return x,c['dMin']+f(c)+(f(c['secondary']) if 'secondary' in c else 0)
class Peli:
    def __init__(s,n,luz=None):
        j=s.j=json.load(open(S+n+'.json')); s.n=n; s.luz=luz or j.get('referenceIlluminantKelvin',5500); s.mono=j['isMonochrome']; s.rev=j['isReversal']; E=ilum(s.luz)
        L=np.array(j['spectral']['layerSensitivity']); s.L=L; e=(REF*E)@L.T/(E@L.T); l=camara(REF,E); F=rp(l); w=np.r_[np.full(NCC,8.),np.ones(len(REF)-NCC)]
        s.A=np.zeros((3,6)); s.errA=[]
        for c in range(3):                             # suma 1: el gris sigue gris
            y=e[:,c]; Z=F-F[:,1:2]; Z=np.delete(Z,1,1); t=y-F[:,1]; k=np.sqrt(w)/np.maximum(y,.02)**.7
            H=np.r_[Z*k[:,None],np.eye(5)*.35]; q=np.linalg.lstsq(H,np.r_[t*k,np.zeros(5)],rcond=None)[0]; s.A[c]=np.insert(q,1,1-q.sum()); p=np.maximum(F@s.A[c],1e-4); s.errA.append(np.sqrt(np.mean(np.log10(p[:NCC]/np.maximum(y[:NCC],1e-4))**2)))
        s.e,s.l=e,l; s.cur=[(np.array(c['sampled']['logExposure']),np.array(c['sampled']['density'])) if 'sampled' in c else formula(c) for c in j['curves']]; s.K=np.array(j['couplerInhibition'],float)
        d=j['spectral'].get('imageDyeDensity'); s.dye=np.array(d) if d is not None else None
if __name__=='__main__':
    np.set_printoptions(precision=3,suppress=True,linewidth=170)
    M=[('R',640,12),('G',540,14),('B',445,12)]
    for n in ('gold200','portra400','cinestill800t','ektar100','superia400','kodachrome64','trix400'):
        p=Peli(n); print(n,p.luz,'\nA\n',p.A,'err log en carta',np.round(p.errA,3))
        if p.dye is not None and p.dye.ndim==2: 
            pk=p.dye.max(1); print('dye pico',pk,WL[p.dye.argmax(1)]); G=lambda c,s:np.exp(-.5*((WL-c)/s)**2)/np.exp(-.5*((WL-c)/s)**2).sum()
            SM=np.array([[d@G(c,s) for d in p.dye] for c,s in ((650,18),(548,12),(442,14))]); LED=np.array([[d@G(c,8) for d in p.dye] for c in (625,522,455)]); print('B físico\n',LED@np.linalg.inv(SM))
        g=np.array([np.interp(x,p.cur[1][0],p.cur[1][1])-p.cur[1][1].min() for x in (-2,-1.5,-1,-.5,0,.5,1,1.5,2)]); print('curva G',g)
