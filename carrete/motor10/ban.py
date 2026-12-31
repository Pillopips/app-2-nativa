# banco: revela con el motor de prueba y mide como las fotos reales (miniatura de 96 puntos, Lab)
import os,sys; os.environ.setdefault('LIB','/tmp/libg.so'); os.environ.setdefault('TAB','/tmp/est31/g.bin'); sys.path.insert(0,'/home/claude/app-2-nativa/carrete/motor8'); from banco8 import *
F1='/home/claude/ext/imz/f/'; SR='/home/claude/g/src/'
LIBRES={'bosque':'11494','horizonte':'11477','sol':'11476','rama':'11474','olas':'11471','estela':'11490','fuji':'11426','campo':'11504','tokio':'11061','canal':'11046','laguna':'11414','seattle':'11021','palmeras':'11404','iglesia':'11006','coche':'11000','muelle2':'11003','naranja':'11416','nubes':'11491','verde':'11492','luna':SR+'luna.jpg','muelle':SR+'muelle.jpg','paris':SR+'paris.jpg','oscuro':SR+'oscuro.jpg','rocas':SR+'rocas.jpg','p4':'12004','p19':'12019','p22':'12022'}
EV={'bosque':9,'luna':8,'muelle':8,'canal':5,'paris':9,'oscuro':7,'tokio':9,'p4':12,'p19':12,'p22':12,'rocas':9,'horizonte':9,'nubes':10,'estela':10}
def L(n,lado=1500):
    f=LIBRES[n]; l=luz(f,lado); return l
def rev(l,film,n,lado=900,liso=1,fmt=36000.,**k):
    M.pon_formato(ctypes.c_float(fmt)); a=revela(l,film,float(EV.get(n,12)),'reflex',35.,liso=liso,lado=lado,polvo=0. if liso else 1.,**k); M.pon_formato(ctypes.c_float(36000.)); return a
M.pon_formato.argtypes=[ctypes.c_float]
def num(a):
    h,w=a.shape[:2]; a=a[int(h*.04):int(h*.96),int(w*.04):int(w*.96)]; a=cv2.resize(a,(96,max(8,round(96*h/w))),interpolation=cv2.INTER_AREA); q=cv2.cvtColor((a[...,::-1]/255.).astype(f32),cv2.COLOR_BGR2Lab).reshape(-1,3); C=np.hypot(q[:,1],q[:,2]); p=np.percentile(q[:,0],(2,25,50,75,98)); return [*p,q[:,0].std(),C.mean(),np.percentile(C,95),q[:,1].mean(),q[:,2].mean()]
