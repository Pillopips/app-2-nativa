# Todo seguido: foto de partida -> cámara -> película -> laboratorio
import sys,time,exifread
from fotos3 import *; from camara import *; import camara; from laboratorio import *; from prof import profundidad; from est3 import st
def ev100(p):
    t=exifread.process_file(open(p,'rb'),details=False); g=lambda k:next((float(v.values[0]) for a,v in t.items() if a.endswith(k)),None); N,s,i=g('FNumber'),g('ExposureTime'),g('ISOSpeedRatings'); return None if not(N and s and i) else round(float(np.log2(N*N/s)-np.log2(i/100)),1)
def tresdos(l,cx=.5,cy=.5):
    h,w=l.shape[:2]; r=1.5
    if w>=h: nw,nh=(w,int(w/r)) if w/h<r else (int(h*r),h)
    else: nw,nh=(int(h/r),h) if h/w<r else (w,int(w*r))
    y=int((h-nh)*cy); x=int((w-nw)*cx); return l[y:y+nh,x:x+nw]
def cercania(l,e,lejos=0.02,cerca=1.2):                    # de 0-1 a 1/metros
    s=1100/max(l.shape); q=dig(cv2.resize(l,None,fx=s,fy=s,interpolation=cv2.INTER_AREA),e); p=profundidad(q); return (lejos+(cerca-lejos)*cv2.resize(p,(l.shape[1],l.shape[0]),interpolation=cv2.INTER_LINEAR)).astype(f32)
def analogica(l,cam,film,EV=12.,semilla=1,q=None,foco=None,claro=0.,comp=0.,lado=3130,polv=1.,e=None,liso=False,noche=False):
    F=pelicula(film); 
    if F.p.luz<5000 and not noche: l=cambia(l,5500,F.p.luz)
    e=mediov(l) if e is None else e; x,er,inf=dispara(luces(l)*f32(2.**e),cam,EV,ISO[film],q,semilla,foco=foco); um=36000/max(l.shape); er=float(np.clip(er,-3.,3.6)); cu=np.zeros(2); D=negativo(F,x,er+comp,um,semilla,cu,liso); inf['cristales']='%.1f mil millones'%(cu[0]/1e9); inf['pelicula']=F.nombre
    return escanea(F,D,um,np.random.default_rng(semilla+5),lado,claro,polv),inf
ESC={ # foto: EV de la escena, punto de enfoque (y,x), cercanía lejos/cerca (1/m)
 'm50.cr3':(7,(.32,.60),.10,1.25),'d80.nef':(14.5,(.5,.4),.01,.3),'g12.cr2':(13,(.45,.5),.005,.12),'gh4.rw2':(7.5,(.55,.45),.35,1.9),'gr3.dng':(12.5,(.6,.3),.005,.6),'30d.cr2':(12,(.5,.5),.02,.8),'70d.cr2':(12,(.5,.5),.02,.8),'d700.nef':(12,(.5,.5),.02,.8),'x100v.raf':(12,(.5,.5),.02,.8),'a7ii.arw':(12,(.5,.5),.02,.8),'s24.dng':(13,(.5,.4),.05,.8),
 'px06':(12.5,(.75,.25),.02,.7),'px03':(12.5,(.5,.6),.02,.6),'px08':(12.5,(.62,.5),.02,.6),'px04':(14.5,(.6,.5),.01,.4),'px07':(14.5,(.7,.3),.01,.3),
 'jersey':(12,(.4,.5),.03,.7),'skate':(12.5,(.5,.5),.03,.6),'coche':(11,(.55,.5),.03,.5),'gorra':(12,(.4,.5),.04,.8),'taxi':(5,(.5,.5),.02,.4),'neon':(5,(.5,.5),.02,.5),'tokio':(5,(.5,.5),.02,.4),'lago':(14,(.5,.5),.01,.3),'guitarra':(6.5,(.5,.5),.08,.9),'palmeras':(14,(.4,.5),.01,.3),'puente':(13,(.5,.5),.01,.3),'salon':(7,(.5,.5),.05,.7),'azul':(12,(.5,.5),.03,.6),'rio':(13,(.5,.5),.01,.3),'acantilado':(14,(.5,.5),.01,.3)}
def toma(n,cam,film,semilla=3,lado=3600,sal=3130,recorte=(.5,.5),**k):
    from escenas import escena
    EV,fo,a,b=ESC[n]; recorte={'coche':(.5,.2)}.get(n,recorte); d,l=escena(n,lado); l=tresdos(l,*recorte); EV=ev100(R+n) or EV if '.' in n else EV; q=cercania(l,mediov(l),a,b); o,i=analogica(l,cam,film,EV,semilla,q,fo,lado=sal,noche=n in ('taxi','neon','tokio','salon','guitarra','luces'),**k); return tresdos(d,*recorte),o,i
