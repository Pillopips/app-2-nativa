# Las escenas de la revisión: luz ya preparada, con su EV de verdad (EXIF). Uso: from lote import ESCENAS, luz
import os,sys,glob; os.environ.setdefault('TAB','/home/claude/est/peliculas3.bin')
from iph3 import *; from paisajes import jpg; import subprocess
D='/home/claude/ext/imz/f/'; CA='/home/claude/est/lote2/'; os.makedirs(CA,exist_ok=True)
def recorta(l,r=1.5):
    h,w=l.shape[:2]
    if w>=h: nw,nh=(w,int(w/r)) if w/h<r else (int(h*r),h)
    else: nw,nh=(int(h/r),h) if h/w<r else (w,int(w*r))
    y,x=(h-nh)//2,(w-nw)//2; return np.ascontiguousarray(l[y:y+nh,x:x+nw],f32)
def exif(f):
    t=exifread.process_file(open(f,'rb'),details=False); g=lambda k:next((v.values[0] for a,v in t.items() if a.endswith(k)),None); fl=lambda v:None if v is None else float(v)
    N,s,i=fl(g('FNumber')),fl(g('ExposureTime')),fl(g('ISOSpeedRatings')); return (None if not(N and s and i) else float(np.log2(N*N/s)-np.log2(i/100))),g('FocalLengthIn35mmFilm'),g('Orientation') or 1
LU=np.array([.2627,.678,.0593],f32)
def deshaz(l,gan=None,cs=.8,sh=.62):                    # de la foto de móvil a la luz que había. Comprobado con el RAW y el HEIC de la misma escena (14 Pro): mismas sombras, medios, claros y color
    y=np.maximum(l@LU,1e-6); c=(np.maximum(l,0)+1e-6)/y[...,None]; c=c**cs; c/=np.maximum(c@LU,1e-5)[...,None]; t=np.minimum(y/1.15,.985); B=1-t; v=(-B+np.sqrt(B*B+4*t/6.25))*6.25/2; m=.16; v=np.where(v<m,m*(np.maximum(v,1e-6)/m)**sh,v)
    d=np.clip((l.max(-1)-.78)/.22,0,1); v=v*(1+(3.5*gan if gan is not None else 0)+1.6*d*d)   # lo casi blanco era bastante más fuerte: un RAW llega a 3,6 pasos sobre los medios
    return np.ascontiguousarray(c*v[...,None],f32)
def luz_jpg(f,lado=1500):
    a=cv2.imread(f,cv2.IMREAD_COLOR)[...,::-1]; k=lado/max(a.shape[:2]); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA).astype(f32)/255; return recorta(deshaz(lin(a)@SR.T))
def luz_h(f,lado=1500):
    a,g=heic(f,lado); g=None if g is None else lin(np.clip(cv2.resize(g,(a.shape[1],a.shape[0]),interpolation=cv2.INTER_CUBIC),0,1)); return recorta(deshaz(lin(a)@P2R.T,g))
import colour; SR=colour.matrix_RGB_to_RGB('sRGB','ITU-R BT.2020',chromatic_adaptation_transform=None).astype(f32)
# id, nombre, clase, metros (0: que lo saquen las caras), gente
ESC=[('11000','coche rojo','dia',4,0),('11003','muelle','dia',300,0),('11006','iglesia','dia',300,0),('11404','palmeras','ocaso',300,0),('11400','nieve','dia',300,0),('11414','lago bosque','dia',300,0),('11412','arroyo','dia',10,0),('11496','lago barcas','dia',300,0),('11495','faro','dia',300,0),('11504','nubes campo','dia',300,0),('11527','flores monte','dia',20,0),('11536','flores paseo','dia',5,0),('11520','tulipanes','dia',2,0),('11423','escalones','dia',6,0),('11036','templo','dia',8,0),('11208','hamaca playa','dia',5,0),
('11039','sol bosque','contraluz',300,0),('11466','sol agua','contraluz',300,0),('11468','sol nubes','contraluz',300,0),('11021','ocaso ciudad','ocaso',300,0),('11416','ocaso mar','ocaso',300,0),('11471','ocaso costa','ocaso',300,0),('11472','ocaso parking','ocaso',300,0),('11475','árbol ocaso','ocaso',300,0),('11490','estela ocaso','ocaso',300,0),('11494','ocaso bosque','ocaso',300,0),
('11011','calle noche','noche',20,0),('11033','túnel luces','noche',8,0),('11046','canal noche','noche',60,0),('11061','ciudad anochecer','noche',300,0),('11071','castillo noche','noche',100,0),('11068','esfera azul','noche',3,0),('11545','cueva','noche',10,0),
('11205','salón blanco','interior',4,0),('11207','cama','interior',3,0),('11210','salón sol','interior',4,0),('11217','lounge','interior',5,0),('11219','cocina','interior',3,0),('11223','comedor mar','interior',5,0),('11226','vestíbulo','interior',8,0),('11237','persona ventana','interior',3,1),('11025','mesa','interior',1.,0),('11055','pan y café','interior',.7,0),('11047','vela','interior',1.,0),
('12004','p4','gente',0,1),('12007','p7','gente',0,1),('12010','p10','gente',0,1),('12012','p12','gente',0,1),('12014','p14','gente',0,1),('12019','p19','gente',0,1),('12022','p22','gente',0,1),('12026','p26','gente',0,1)]
def fich(i): return glob.glob(D+i+'.*')[0]
def luz(i,lado=1500):
    c=CA+'%s_%d.npy'%(i,lado)
    if os.path.exists(c): return np.load(c)
    f=fich(i)
    if f.endswith('heic'): l=luz_h('../imz/f/'+os.path.basename(f),lado)
    else: l=luz_jpg(f,lado)
    l=np.ascontiguousarray(l,f32); np.save(c,l); return l
# el móvil ya quitó casi todo el naranja de las bombillas; un RAW con luz de día fija lo trae entero: se devuelve
BOMB={'11207':3300,'11217':3300,'11226':3300,'11033':3400,'11046':3300,'11047':3000,'12010':3400,'11025':3900,'11011':4200}
_l0=luz
def luz(i,lado=1500):
    l=_l0(i,lado)
    if i in BOMB:
        import fotos3 as fo; k=(fo.BR@fo.xyzw(BOMB[i]))/(fo.BR@fo.xyzw(5500)); m=fo.X2R@np.linalg.inv(fo.BR)@np.diag(k)@fo.BR@fo.R2X; l=np.ascontiguousarray(np.maximum(l@m.T.astype(f32),1e-6),f32)
    return l
def EV(i,clase='dia'):
    e=exif(fich(i))[0]; return e if e is not None else dict(gente=11.,interior=7.,noche=4.,ocaso=12.).get(clase,14.)
if __name__=='__main__':
    T=[]
    for i,n,c,m,g in ESC:
        try: l=luz(i); e=EV(i,c); print(i,n,c,l.shape,'EV %.1f'%e,'mm',exif(fich(i))[1],'p99.9 %.1f'%np.percentile(l.max(-1),99.9)); d=digital(l,420)
        except Exception as x: print(i,n,'MAL',str(x)[:150]); continue
        h,w=d.shape[:2]; k=280/h; d=cv2.resize(d,(int(w*k),280)); q=np.zeros((300,420,3),np.uint8); d=d[:,:420]; q[:280,:d.shape[1]]=d; cv2.putText(q,'%s %s EV%.0f'%(i,n.encode('ascii','ignore').decode(),e),(3,297),0,.45,(255,255,255),1); T.append(q)
    while len(T)%5: T.append(T[-1]*0)
    F=[np.hstack(T[j:j+5]) for j in range(0,len(T),5)]
    for j in range(0,len(F),6): cv2.imwrite('/tmp/lote%d.jpg'%(j//6),np.vstack(F[j:j+6])[...,::-1],[1,88])
