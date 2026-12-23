# PROTOTIPO, no está en la app. «Luna»: encuentra discos claros sobre fondo oscuro y los coloca, antes del filtro, donde ese filtro no los quema.
import sys,os; RA=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0,RA+'/tools/procesador'); from looks import *
import numpy as np, json, cv2
DV=Lib('Develop'); R=RA+'/nativa/Resources/'; PAR=json.load(open(R+'params.json')); F=[f for f in json.load(open(R+'filters.json')) if not f.get('custom')]; V=np.fromfile(R+'vslut.bin',np.uint8).reshape(-1,625,25,3)/255.; HB=json.load(open(R+'hdrbase.json'))
ID=[f['id'] for f in F]; W=np.array([.2126,.7152,.0722],np.float32); L=lambda a: a@W
ss=lambda a,b,x: (lambda t:t*t*(3-2*t))(np.clip((x-a)/max(b-a,1e-6),0,1))
def saca(img,k):
    H,Wd=img.shape[:2]; v=[float(q['def']) for q in PAR]; lt=None
    if k: lt=Tex(np.dstack([V[ID.index(k)],np.ones((625,25))]).astype(np.float32))
    X=[1 if k else 0,0,1,1,.5,.02,.98,.1,0,0,1,1,0,0,0,1,1,max(Wd,H),Wd,H,1,0,0,1,0,0,0,0,1,0,0,0,1,1,1,0,0,1,.6,.15]+[0]*8; o=Tex(w=Wd,h=H); s=rgba(img); hb=sum(HB['sin filtro'],[])
    DV('develop',[s,Tex(s.a,mips=True),lt,o]+[None]*13,Wd,H,[flt(*v),flt(*X),flt(*[i%256/255 for i in range(768)]),flt(*[0]*68),flt(*hb)]); return o.a[...,:3].copy()
def lut(i,c):                  # la tabla del filtro sobre una lista de colores (trilineal)
    T=V[i].reshape(25,25,25,3); q=np.clip(c,0,1)*24; a=np.minimum(q.astype(int),23); f=q-a; o=0
    for n in range(8):
        d=[(n>>j)&1 for j in range(3)]; w=np.prod([f[:,j] if d[j] else 1-f[:,j] for j in range(3)],0); o=o+w[:,None]*T[a[:,2]+d[2],a[:,1]+d[1],a[:,0]+d[0]]
    return o
def busca(img,verb=False):
    H,Wd=img.shape[:2]; k=min(1,768/max(H,Wd)); s=cv2.resize(img,(round(Wd*k),round(H*k)),interpolation=cv2.INTER_AREA); y=L(s); h,w=y.shape; yy,xx=np.mgrid[:h,:w]; out=[]
    for T in np.arange(.92,.13,-.04):
        n,lb,st,ce=cv2.connectedComponentsWithStats((y>T).astype(np.uint8),connectivity=4)
        for j in range(1,n):
            x0,y0,bw,bh,A=st[j]
            if A<50 or A>.30*h*w or max(bw,bh)>.70*min(h,w): continue
            fill=A/(np.pi/4*bw*bh); asp=min(bw,bh)/max(bw,bh)
            if not(.86<fill<1.12 and asp>.78) or max(bw,bh)/2<.0075*max(h,w): continue
            cx,cy=x0+bw/2-.5,y0+bh/2-.5; r=max(bw,bh)/2; d=np.hypot(xx-cx,yy-cy); an=(d>1.25*r+1)&(d<1.9*r+2); inn=(lb==j)&(d<r-1)
            if inn.sum()<9 or an.sum()<9: continue
            v=y[inn]; ring=np.quantile(y[an],.8); p2,p10,p50,p90=np.quantile(v,[.02,.1,.5,.9])
            why=None
            rl,rh=np.quantile(y[an],[.1,.9])
            if p50<.55 or p90<.72: why='no es claro'
            elif rh-rl>.11 or an.sum()<.62*np.pi*((1.9*r+2)**2-(1.25*r+1)**2): why='alrededor no hay cielo liso'
            elif p10-ring<.10 or p50-ring<.22: why='sin fondo oscuro'
            elif np.mean(v>.97)>.55: why='quemado'
            elif p90-p10<.012: why='liso'
            q=dict(cx=(cx+.5)/w,cy=(cy+.5)/h,r=r/max(h,w),ring=ring,p2=p2,p10=p10,p50=p50,p90=p90,T=T,col=s[inn][np.argsort(np.abs(v-p50))[:max(9,len(v)//10)]].mean(0),why=why)
            m=[i for i,o in enumerate(out) if np.hypot((o['cx']-q['cx'])*w,(o['cy']-q['cy'])*h)<max(o['r'],q['r'])*max(h,w)]
            if m:
                if q['r']<1.6*out[m[0]]['r'] or out[m[0]]['why']: out[m[0]]=q      # se queda con el disco entero (el umbral más bajo que sigue siendo redondo)
            else: out.append(q)
    if verb: print([{a:(round(float(b),3) if not isinstance(b,(str,type(None),np.ndarray)) else b) for a,b in o.items() if a!='col'} for o in out])
    return sorted([o for o in out if not o['why']],key=lambda o:-o['r'])[:1]       # luna solo hay una
def ajuste(o,i,lim=.02,rel=.95):  # cuánto bajar (t) y cuánto contraste (k) necesita ESTE filtro con ESTA luna
    c=o['col']/max(L(o['col']),1e-4); y5,y1,y9=o['p50'],o['p10'],o['p90']; best=None; n5=L(lut(i,c[None]*y5))[0]
    for t in np.arange(y5,y5-.36,-.01):
        for k in np.arange(.7,1.81,.1):
            z=np.array([t*(q/y5)**k for q in (y1,y5,y9)]); r=L(lut(i,c[None]*z[:,None])); sube=max(r[1]-y5-lim,0); falta=max(rel*(y9-y1)-(r[2]-r[0]),0)
            pasa=max((r[2]-r[0])-1.15*(y9-y1),0); baja=max(min(y5,n5)-r[1]-.08,0); J=3*sube+4*baja+4*falta+2*pasa+.10*(y5-t)+.02*abs(k-1)
            if best is None or J<best[0]: best=(J,t,k)
    return best[1:]
def aplica(img,os_,i,amt=1.):
    H,Wd=img.shape[:2]; M=max(H,Wd); a=img.copy(); y=L(img); yy,xx=np.mgrid[:H,:Wd]
    for o in os_:
        t,k=ajuste(o,i); d=np.hypot(xx+.5-o['cx']*Wd,yy+.5-o['cy']*H)/(o['r']*M)
        g=o['p2']-o['ring']; w=(1-ss(1.08,1.35,d))*ss(o['ring']+.06*g,o['ring']+.40*g,y)*amt
        yl=np.maximum(y,o['p2']); f=t*(yl/o['p50'])**k/yl; a=a*(1+(f-1)*w)[...,None]
    return a.astype(np.float32)
