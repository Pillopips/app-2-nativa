# Capas (kernel `capas` de Develop.metal) sobre un resultado ya terminado.
from looks import *
DV=Lib('Develop'); PAR=json.load(open(AQUI+'/../../nativa/Resources/params.json')); IX={q['id']:i for i,q in enumerate(PAR)}
def P_(**k):
    v=[float(q['def']) for q in PAR]
    for a,b in k.items(): v[IX[a]]=float(b)
    return flt(*v)
def ly(layers):
    u=np.zeros(68,np.float32); u[0]=len(layers); K={'photo':0,'leak':1,'dust':2,'look':3}
    for n,L in enumerate(layers):
        A,B,Cc,D=4+n*4,20+n*4,36+n*4,52+n*4; u[A:A+4]=[K[L['k']],L.get('op',1),L.get('m',0),1]
        if L['k']=='photo': t=L['t']; u[B:B+4]=[2**L.get('s',0),np.radians(L.get('rot',0)),L.get('x',0),L.get('y',0)]; u[Cc:Cc+4]=[-1 if L.get('fx') else 1,1,t.w,t.h]; u[D]=1 if L.get('mono') else 0
        elif L['k']=='leak': u[B:B+4]=[L.get('type',6),L.get('hue',20),L.get('seed',5),L.get('ang',45)]; u[Cc]=L.get('amt',.8)
        elif L['k']=='dust': u[B]=L.get('amt',.6)
    return flt(*u)
def capas(b,layers,h=None,P=None,frame=None,p3=0):
    H,W=b.shape[:2]; ow,oh=frame or (W,H); s=flt(ow,oh,W,H,1 if frame else 0,0,1 if h is not None else 0,p3,0,0,0,1,0,0,0,0); o=Tex(w=W,h=H); ho=Tex(w=W,h=H)
    DV('capas',[rgba(b),rgba(h) if h is not None else None,o,ho]+[L.get('t') for L in layers]+[None]*(4-len(layers))+[None],W,H,[P or P_(),s,ly(layers)]); return (o.a[...,:3],ho.a[...,:3]) if h is not None else o.a[...,:3]
if __name__=='__main__':       # python3 capas.py foto.jpg otra.jpg salida.jpg
    a=lee(sys.argv[1]); d=dream(a); T=lambda x: Tex(np.dstack([x,np.ones(x.shape[:2],np.float32)]),mips=True); f=lee(sys.argv[2])
    print('Normal al 50 %: error',float(np.abs(capas(a,[dict(k='look',t=T(d),op=.5)])-(a+d)/2).max()))
    guarda(sys.argv[3],[a]+[capas(a,[dict(k='look',t=T(d),op=.7,m=m)]) for m in (0,2,1,3,4,13)]+[capas(a,[dict(k='photo',t=T(f),op=.8,m=2,s=-.4,rot=12)]),capas(a,[dict(k='leak',op=.8,m=2)])])
