# Negativos REALES (Athanor 2027, Paulo Cunha Martins - Alchemy Color, CC BY-SA 4.0): cartas de color con espectro medido, fotografiadas en película y leídas con una A7 IV.
# Sirve para saber cuánto falla la película simulada y ajustar su física (frenos entre capas, tintes, sensibilidad).
import numpy as np,re,json,colour,sys
from scipy.optimize import least_squares
from pelis import Peli,ilum,WL
R0='/home/claude/ext/athanor/data/'
def cg(p):
    t=open(p,errors='ignore').read(); h=t.split('BEGIN_DATA_FORMAT')[1].split('END_DATA_FORMAT')[0].split(); b=re.split(r'\nBEGIN_DATA\s*\n',t)[1].split('\nEND_DATA')[0].strip().split('\n'); s=[(i,float(re.sub(r'\D','',x))) for i,x in enumerate(h) if re.match(r'(SPECTRAL_NM|nm)\d+',x)]; r=[x.split() for x in b]
    return h,r,np.array([w for _,w in s]),np.array([[float(x[i]) for i,_ in s] for x in r])
def luz(f):
    _,_,w,v=cg(R0+'illuminants/'+f); v=v[0]; o=np.interp(WL,w,v); m=WL>w[-1]; o[m]=v[-1]*(np.exp(-(WL[m]-w[-1])/25) if 'LED' in f else 1+(WL[m]-w[-1])*.004); return o/o.max()
LED=luz('Yujiled_D50_LED.cgats.txt'); BOMB=luz('GE_tungsten_2580K.cgats.txt'); SOL=ilum(5500)
_c=json.load(open(R0+'camera/Sony_ILCE-7M4_380_780_5.json'))['spectral_data']['data']['main']; SSF=np.array([_c[str(int(w))] for w in WL],float)
def carta(f):
    h,r,w,v=cg(R0+'charts/'+f); v=np.array([np.interp(WL,w,x) for x in v]); v=v/100 if v.max()>2 else v; return r,v
_r,HR=carta('HR-1_i1Pro3_M0.cgats.txt'); _r2,SG=carta('ColorChecker_SG_i1Pro3_M0.cgats.txt')
CAR={1131:(HR,[x[1] for x in _r]),140:(SG,[x[1] for x in _r2])}
T={'gold200':[('gold_hr1',LED,None),('gold_led_sg',LED,None),('gold_day_sg',SOL,None),('gold323',SOL,None)],'portra400':[('portra_hr1',LED,None),('portra_hr1_00',LED,None),('hal_portra',LED,None),('portra_a_sg',BOMB,None)],'ultramax400':[('ultramax_hr1',LED,None),('ultramax_hr1_00',LED,None),('um_sg',LED,None)],'cinestill800t':[('cs800t_hr1',BOMB,None),('cs800t_hr1_00',BOMB,None),('hal_cs800t',BOMB,None),('cs800t_led_hr1',LED,None),('cs800t_led_hr1_00',LED,None)],'ektachromee100':[('e100_sg_manual',SOL,None)]}
def datos(n):
    o=[]
    for f,L,_ in T[n]:
        z=np.load(R0+'film_patches/%s.npz'%f); nm=list(z['names']); R,ids=CAR[len(nm)]; k=[nm.index(i) for i in ids]
        for i,fr in enumerate(z['frames']): o.append(dict(f=f,fr=str(fr),R=R,L=L,D=z['D'][i][k].astype(float)))
    return o
class M:
    """la película: exposición de cada capa con el espectro de verdad -> curva publicada -> frenos entre capas -> tintes -> lo que lee la A7 IV"""
    def __init__(s,n):
        s.p=p=Peli(n); s.n=n; s.gx=np.linspace(-5,4,1801); s.dm=np.array([c[1].min() for c in p.cur]); s.C=np.stack([np.interp(s.gx,*c)-m for c,m in zip(p.cur,s.dm)]); s.E0=ilum(p.luz); s.base=10**-np.array(p.j['spectral'].get('minimumDensity',np.zeros(81))); s.K0=p.K.copy(); np.fill_diagonal(s.K0,0)
    def curva(s,x,g=1.):
        u=np.clip((x+5)*200,0,1799.99); i=u.astype(int); f=u-i; return np.stack([s.C[c][i[:,c]]*(1-f[:,c])+s.C[c][i[:,c]+1]*f[:,c] for c in range(3)],1)
    def capa(s,q): L=s.p.L; return (q['R']*q['L'])@L.T/(s.E0@L.T)*(s.E0.sum()/q['L'].sum())
    def D(s,x,K): d=s.curva(x); return s.curva(x+d*K.sum(1)-d@K.T)
    def lee(s,D,g=(1,1,1)): t=10**-((D*np.asarray(g))@s.p.dye); return -np.log10(((t*s.base*LED)@SSF)/((s.base*LED)@SSF))
OFF=[(0,1),(0,2),(1,0),(1,2),(2,0),(2,1)]
def Km(v): K=np.zeros((3,3)); 
def km(v):
    K=np.zeros((3,3)); 
    for (i,j),a in zip(OFF,v): K[i,j]=a
    return K
def pred(m,q,K,sp,g,ev,fl): E=m.capa(q); return m.lee(m.D(np.log10(np.maximum(E+abs(fl)*.01,1e-5))+sp+ev,K),g)
def solo_ev(m,q,K,sp,g,conf=True):                         # escena no vista: solo su luz y su velo
    f=lambda u:(pred(m,q,K,sp,g,u[0],u[1])-q['D']).ravel(); b=None
    for e0 in (-1.5,-.8,0.,.8):
        r=least_squares(f,[e0,.3],loss='soft_l1',f_scale=.05); 
        if b is None or r.cost<b.cost: b=r
    return b.x,f(b.x).reshape(-1,3)
rms=lambda r: float(np.sqrt((r**2).mean()))
