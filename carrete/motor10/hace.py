# Tablas de prueba de carretes de grano gordo. NADA de esto está en la app.
import json,os,sys,subprocess,numpy as np
from scipy.interpolate import PchipInterpolator as PC
S='/home/claude/ext/fotufilm-engine/Sources/FotufilmCore/Stocks/'; A='/home/claude/ext/analog-medium-creator/data/media/'; WL=np.arange(380,781,5.)
def curva(c):
    v=np.array(c,float); v=v[np.argsort(v[:,0])]; return v[np.r_[True,np.diff(v[:,0])>1e-3]]
ficha=lambda n: json.load(open(A+n+'.json'))['charts']
def sens(ch,ks=('red','green','blue')):
    o=[]
    for k in ks:
        v=curva(ch['spectral_sensitivity']['curves'][k]); y=PC(v[:,0],v[:,1],extrapolate=False)(WL)
        y=np.where(WL<v[0,0],v[0,1]+.02*(WL-v[0,0]),y); y=np.where(WL>v[-1,0],v[-1,1]-.03*(WL-v[-1,0]),y); s=10**y; s[y<v[:,1].max()-3.2]=0; o.append(s)
    return np.array(o)
n=lambda a:a/a.max(1,keepdims=True)
def puntos(j,curvas):           # curvas de la hoja: densidad guardada al revés, mitad de la escala en 0
    x=np.linspace(-6,5,1101); j['curves']=[]; G=curva(curvas[1]); g0=float(np.interp(-1.,-G[:,1],G[:,0]))
    for c in curvas:
        v=curva(c); y=PC(v[:,0],v[:,1])(np.clip(x+g0,v[0,0],v[-1,0])); y=np.minimum.accumulate(y); y=y.max()-y+.02; j['curves'].append(dict(dMin=float(y.min()),gamma=0,toe=0,toeWidth=.1,shoulder=1,shoulderWidth=.1,sampled=dict(logExposure=x.tolist(),density=y.tolist())))
# Agfachrome 1000 RS: no hay hoja con curvas. Tintes y sensibilidades de su hermana de 200 (RSX II 200, hoja F-PF-E4)
j=json.load(open(S+'agfachrome200.json')); print('agfa200',j['name'],[len(c.get('sampled',{}).get('logExposure',[])) for c in j['curves']]); j['id']='agfachrome1000'; j['name']='Agfachrome 1000 RS'; d=ficha('agfa_rsx_ii_200')['characteristic']['curves']; puntos(j,[d['red'],d['green'],d['blue']]); json.dump(j,open(S+'agfachrome1000.json','w'))
# ScotchChrome 1000 / 640T: sin hoja legible. Armazón de la P1600; el color sale de fotos reales
j=json.load(open(S+'ektachromep1600.json')); j['id']='scotch1000'; j['name']='ScotchChrome 1000'; json.dump(j,open(S+'scotch1000.json','w'))
# Kodak Recording 2475: hoja de Kodak (125px.com/docs/film/kodak/2475.pdf). Curvas de DK-50 a 5 y 8 min leídas del dibujo; se usa la de 6 min, la que recomienda
j=json.load(open(S+'delta3200.json')); X=[30,250,400,500,600,778,900,1000,1180]; y5=[1343,1335,1278,1228,1165,1055,983,925,812]; y8=[1343,1325,1235,1140,1040,900,810,745,648]
den=lambda y:.2+(1343-np.array(y,float))/382.5; D=.62*den(y5)+.38*den(y8); lx=(np.array(X)-400)/378.; lx=np.r_[lx,lx[-1]+.7,lx[-1]+1.6]; D=np.r_[D,D[-1]+.34,D[-1]+.5]; f=PC(lx,D); x=np.linspace(-6,5,1101); g0=float(np.interp(.75,D,lx)); y=f(np.clip(x+g0,lx[0],lx[-1]))
j['curves']=[dict(dMin=float(y.min()),gamma=0,toe=0,toeWidth=.1,shoulder=1,shoulderWidth=.1,sampled=dict(logExposure=x.tolist(),density=y.tolist())) for _ in range(3)]
b=lambda a,c,s: 1/(1+np.exp(-(WL-a)/s))/(1+np.exp((WL-c)/s)); s=1.9*b(370,500,14)+1.*b(500,590,14)+1.28*b(590,705,11); s/=s.max(); L=np.array(j['spectral']['layerSensitivity']); j['spectral']['layerSensitivity']=[s.tolist()]*3
E=np.ones(81); ft=lambda a,c,t: (s*E).sum()/((s*E*np.where((WL>=a)&(WL<=c),t,0)).sum()); print('filtros 2475 rojo, azul, verde: %.1f %.1f %.1f (hoja, luz de día: 3, 6, 10)'%(ft(600,710,.88),ft(405,490,.40),ft(500,565,.42)))
j['id']='recording2475'; j['name']='Kodak Recording 2475'; json.dump(j,open(S+'recording2475.json','w'))
