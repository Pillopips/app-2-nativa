# Comprueba el motor de la app (C++) contra el motor en Python, sin azar: tienen que dar la misma foto. En la carpeta de trabajo (/home/claude/est).
import ctypes,sys,time,dataclasses
from analogica import *; import laboratorio as lb,camara; from escenas import escena
class Aj(ctypes.Structure): _fields_=[(k,ctypes.c_float) for k in ('ev','comp','claro','fx','fy')]+[(k,ctypes.c_int) for k in ('semilla','noche','liso','lado')]+[('polvo',ctypes.c_float),('sin_azar',ctypes.c_int)]
class Fi(ctypes.Structure): _fields_=[(k,ctypes.c_float) for k in ('N','t','er','foco')]+[(k,ctypes.c_double) for k in ('cristales','revelados')]
M=ctypes.CDLL('/tmp/libmotor.so'); _b=open('peliculas.bin','rb').read(); assert M.carrete_abre(_b,ctypes.c_long(len(_b))); FP=ctypes.POINTER(ctypes.c_float); U8=ctypes.POINTER(ctypes.c_uint8)
def app(l,q,cam,film,EV,foco,sin=0,liso=0,noche=0,semilla=3,lado=3130,polvo=1.,claro=0.,comp=0.):
    l=np.ascontiguousarray(l,f32); a=Aj(EV,comp,claro,foco[1],foco[0],semilla,noche,liso,lado,polvo,sin); s=U8(); w,h=ctypes.c_int(),ctypes.c_int(); fi=Fi(); q=None if q is None else np.ascontiguousarray(q,f32)
    ok=M.carrete_revela(l.ctypes.data_as(FP),l.shape[1],l.shape[0],None if q is None else q.ctypes.data_as(FP),cam.encode(),film.encode(),ctypes.byref(a),ctypes.byref(s),ctypes.byref(w),ctypes.byref(h),ctypes.byref(fi),None,None); assert ok
    o=np.ctypeslib.as_array(s,(h.value,w.value,3)).copy(); M.carrete_suelta(s); return o,fi
def ref(l,q,cam,film,EV,foco,noche=0,lado=3130):
    c=dataclasses.replace(CAM[cam],fotom=0.,pulso=0.,foco=0.); F=lb.pelicula(film)
    if F.p.luz<5000 and not noche: l=cambia(l,5500,F.p.luz)
    e=mediov(l); x,er,inf=dispara(luces(l)*f32(2.**e),c,EV,ISO[film],q,3,foco=foco); um=36000/max(l.shape); er=float(np.clip(er,-3.,3.6)); y=lb.capas(F,expone(F,x,er,um,suave=.45),um); D=F.curva(y); D=np.dstack([D[...,1]]*3) if F.mono else D@F.B.T.astype(f32)
    h,w=D.shape[:2]; Q=cv2.getRotationMatrix2D((w/2,h/2),0,1.018); D=cv2.warpAffine(G(D,3.2/um),Q,(w,h),flags=cv2.INTER_CUBIC,borderMode=BD); e=lado/max(h,w); D=cv2.resize(D,None,fx=e,fy=e,interpolation=cv2.INTER_AREA if e<1 else cv2.INTER_CUBIC); o=noritsu(F,D,0.); y=o@np.array([.2126,.7152,.0722],f32); c=G(o-y[...,None],.75); hp=y-G(y,1.0*lado/3130+.05); return np.clip((y+.95*np.clip(hp,-.1,.1))[...,None]+c,0,1),inf
if __name__=='__main__':
    from skimage.color import rgb2lab
    for n,cam,films in (('palmeras','desechable',('kodak800','gold200')),('coche','reflex',('kodachrome64','portra400','velvia50')),('guitarra','reflex',('trix400',)),('tokio','reflex',('cinestill800t',)),('rio','compacta',('ultramax400','superia400','fuji400','ektar100','hp5plus400','ektachromee100'))):
        EV,fo,a,b=ESC[n]; d,l=escena(n,2400); l=tresdos(l); q=np.clip(cv2.GaussianBlur(np.random.default_rng(1).random(l.shape[:2]).astype(f32),(0,0),60)*8-3.5,0,1)*(b-a)+a; no=n in ('tokio','guitarra')
        for f in films:
            t=time.time(); r,i=ref(l,q.astype(f32),cam,f,EV,fo,no); t1=time.time(); o,fi=app(l,q,cam,f,EV,fo,1,1,int(no)); t2=time.time(); D=np.linalg.norm(rgb2lab(r[::3,::3])-rgb2lab(o[::3,::3]/255.),axis=-1); print(n,cam,f,'dE medio %.2f  p95 %.2f  máx %.1f'%(D.mean(),np.percentile(D,95),D.max()),'| N %.1f/%s t %s/1/%d'%(fi.N,i['N'],i['t'],round(1/fi.t)),'| s %.1f py %.1f app'%(t1-t,t2-t1),flush=True); guarda('/tmp/r_%s.jpg'%f,r); cv2.imwrite('/tmp/a_%s.jpg'%f,o[...,::-1])
