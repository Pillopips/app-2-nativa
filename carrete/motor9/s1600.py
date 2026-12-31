import json,numpy as np
from scipy.interpolate import PchipInterpolator as PC
S='/home/claude/ext/fotufilm-engine/Sources/FotufilmCore/Stocks/'; A='/tmp/ref/analog-medium-creator/data/media/'
j=json.load(open(S+'superia400.json')); d=json.load(open(A+'fujifilm_superia_1600.json'))['charts']; d4=json.load(open(A+'fujifilm_superia_xtra_400.json'))['charts']; WL=np.arange(380,781,5.)
def curva(c):
    v=np.array(c,float); v=v[np.argsort(v[:,0])]; v=v[np.r_[True,np.diff(v[:,0])>1e-3]]; return v
def sens(ch):
    o=[]
    for k in ('red','green','blue'):
        v=curva(ch['spectral_sensitivity']['curves'][k]); f=PC(v[:,0],v[:,1],extrapolate=False); y=f(WL)
        a,b=(v[1,1]-v[0,1])/(v[1,0]-v[0,0]),(v[-1,1]-v[-2,1])/(v[-1,0]-v[-2,0])                 # por fuera de lo publicado cae como venía
        y=np.where(WL<v[0,0],v[0,1]+max(a,.02)*(WL-v[0,0]),y); y=np.where(WL>v[-1,0],v[-1,1]+min(b,-.03)*(WL-v[-1,0]),y); s=10**y; s[y<v[:,1].max()-3.2]=0; o.append(s/s.sum()*.01)
    return np.array(o)
L4,L16=sens(d4),sens(d); F4=np.array(j['spectral']['layerSensitivity']); n=lambda a:a/a.max(1,keepdims=True)
print('400: ficha contra Fotufilm, picos',WL[L4.argmax(1)],WL[F4.argmax(1)],'dif media',np.abs(n(L4)-n(F4)).mean(1).round(3)); print('1600: picos',WL[L16.argmax(1)],'contra la 400',np.abs(n(L4)-n(L16)).mean(1).round(3))
# lo que dice la ficha de la 1600, como diferencia con la 400 de la misma mano, sobre el perfil de siempre
R=np.clip(n(L16)/np.maximum(n(L4),1e-3),.2,5); mez=np.where(n(L4)>.03,n(F4)*R,n(L16)); mez=np.maximum(mez,0)*F4.max(1,keepdims=True)
j['id']='superia1600'; j['name']='Superia 1600'; j['spectral']['layerSensitivity']=mez.tolist(); j['couplerInhibition']=(np.array(j['couplerInhibition'])*.78/.86).tolist()
OFF=dict(red=1.725,green=1.57,blue=1.68); m=np.mean(list(OFF.values()))+np.log10(4)
j['curves']=[]
for k in ('red','green','blue'):
    v=curva(d['characteristic']['curves'][k]); f=PC(v[:,0],v[:,1]); x=np.linspace(-12,12,1201); h=x-m; y=np.where(h<v[0,0],v[0,1],np.where(h>v[-1,0],0,f(np.clip(h,v[0,0],v[-1,0])))); p=(v[-1,1]-f(v[-1,0]-.3))/.3; q=h-v[-1,0]; y=np.where(q>0,v[-1,1]+p*.8*(1-np.exp(-np.maximum(q,0)/.8)),y); j['curves'].append(dict(dMin=float(v[0,1]),gamma=0,toe=0,toeWidth=.1,shoulder=1,shoulderWidth=.1,sampled=dict(logExposure=x.tolist(),density=y.tolist())))
    i=lambda a,b:(np.interp(b,x,y)-np.interp(a,x,y))/(b-a); print(k,'pendiente media',round(i(-.4,1.),3))
json.dump(j,open(S+'superia1600.json','w'))
