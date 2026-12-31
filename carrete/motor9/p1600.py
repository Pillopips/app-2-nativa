# Ektachrome P1600 (EPH) desde su hoja E-147, digitalizada en Analog Medium Creator, sobre el armazón de la E100
import json,numpy as np
from scipy.interpolate import PchipInterpolator as PC
S='/home/claude/ext/fotufilm-engine/Sources/FotufilmCore/Stocks/'; A='/tmp/ref/analog-medium-creator/data/media/'
j=json.load(open(S+'ektachromee100.json')); ch=lambda n:json.load(open(A+n+'.json'))['charts']; d=ch('kodak_ektachrome_p1600'); d1=ch('kodak_ektachrome_e100'); WL=np.arange(380,781,5.)
def curva(c):
    v=np.array(c,float); v=v[np.argsort(v[:,0])]; return v[np.r_[True,np.diff(v[:,0])>1e-3]]
def sens(ch):
    o=[]
    for k in ('red','green','blue'):
        v=curva(ch['spectral_sensitivity']['curves'][k]); f=PC(v[:,0],v[:,1],extrapolate=False); y=f(WL)
        a,b=(v[1,1]-v[0,1])/(v[1,0]-v[0,0]),(v[-1,1]-v[-2,1])/(v[-1,0]-v[-2,0])
        y=np.where(WL<v[0,0],v[0,1]+max(a,.02)*(WL-v[0,0]),y); y=np.where(WL>v[-1,0],v[-1,1]+min(b,-.03)*(WL-v[-1,0]),y); s=10**y; s[y<v[:,1].max()-3.2]=0; o.append(s/s.sum()*.01)
    return np.array(o)
def dye(ch):
    o=[]
    for k in ('cyan','magenta','yellow'):
        v=curva(ch['spectral_density']['curves'][k]); f=PC(v[:,0],v[:,1],extrapolate=False); y=f(WL); y=np.where(WL<v[0,0],v[0,1],y); y=np.where(WL>v[-1,0],np.maximum(v[-1,1]*np.exp(-(WL-v[-1,0])/25),0),y); o.append(np.maximum(y,0))
    return np.array(o)
n=lambda a:a/a.max(1,keepdims=True)
F1=np.array(j['spectral']['layerSensitivity']); L1,L=sens(d1),sens(d); D1,D=dye(d1),dye(d); FD=np.array(j['spectral']['imageDyeDensity'])
print('sens picos  E100 Fotufilm',WL[F1.argmax(1)],'E100 ficha',WL[L1.argmax(1)],'P1600',WL[L.argmax(1)]); print('tintes picos E100 Fotufilm',WL[FD.argmax(1)],FD.max(1).round(2),'E100 ficha',WL[D1.argmax(1)],D1.max(1).round(2),'P1600',WL[D.argmax(1)],D.max(1).round(2))
print('dif tintes E100 ficha/Fotufilm',np.abs(n(D1)-n(FD)).mean(1).round(3),' P1600/E100',np.abs(n(D)-n(D1)).mean(1).round(3)); print('dif sens E100 ficha/Fotufilm',np.abs(n(L1)-n(F1)).mean(1).round(3),' P1600/E100',np.abs(n(L)-n(L1)).mean(1).round(3))
j['id']='ektachromep1600'; j['name']='Ektachrome P1600'; j['spectral']['layerSensitivity']=(n(L)*F1.max(1,keepdims=True)).tolist(); lo,hi=[max(curva(q['spectral_density']['curves'][k])[0,0] for q in (d,d1)) for k in ('cyan','magenta','yellow')],[min(curva(q['spectral_density']['curves'][k])[-1,0] for q in (d,d1)) for k in ('cyan','magenta','yellow')]
print('cubre',lo,hi); R=np.stack([np.where((WL>=lo[c])&(WL<=hi[c]),np.clip(n(D)[c]/np.maximum(n(D1)[c],.02),.6,1.6),1) for c in range(3)]); print('P1600/E100 tintes, máx dif',np.abs(R-1).max(1).round(2)); j['spectral']['imageDyeDensity']=(n(FD)*R*D.max(1,keepdims=True)).tolist()
import collections; print('E100 curvas',[ (len(c.get('sampled',{}).get('logExposure',[])),c['dMin']) for c in j['curves']], 'K',np.round(j['couplerInhibition'],2).tolist())
j['curves']=[]; x=np.linspace(-6,5,1101); G=curva(d['characteristic']['curves']['green']); g0=float(np.interp(-1.,-G[:,1],G[:,0]))
for k in ('red','green','blue'):
    v=curva(d['characteristic']['curves'][k]); f=PC(v[:,0],v[:,1]); h=x+g0; y=f(np.clip(h,v[0,0],v[-1,0])); y=np.minimum.accumulate(y); y=y.max()-y+.02; j['curves'].append(dict(dMin=float(y.min()),gamma=0,toe=0,toeWidth=.1,shoulder=1,shoulderWidth=.1,sampled=dict(logExposure=x.tolist(),density=y.tolist())))
    i=lambda a,b:(np.interp(b,x,y)-np.interp(a,x,y))/(b-a); print(k,'Dmin %.2f Dmax %.2f'%(y.min(),y.max()),'pendiente',round(i(-.4,.4),2),'D=1 en',round(float(np.interp(y.max()-.85,y,x)),3))
json.dump(j,open(S+'ektachromep1600.json','w'))
