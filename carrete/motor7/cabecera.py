import os,sys; os.environ['LIB']='/tmp/libapp.so'; os.environ['TAB']='/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'; sys.path.insert(0,'/home/claude/est'); os.chdir('/home/claude/est')
from lote import *; import lote
# 1) deshaz en C = deshaz en Python
a=cv2.imread(fich('11414'))[...,::-1]; a=cv2.resize(a,(900,675),interpolation=cv2.INTER_AREA).astype(f32)/255; l=np.ascontiguousarray(lin(a)@SR.T,f32); py=deshaz(l); c=l.copy(); M.carrete_deshaz(p(c),None,900,675); print('deshaz: diferencia máxima relativa %.4f'%(np.abs(c-py)/(py+1e-3)).max())
# 2) redondo, de pie y tumbado, desde el 4:3 entero
def entero(i,lado=1600):
    f=fich(i) if i[0]=='1' else '/home/claude/ext/ip14/%s.heic'%i
    if f.endswith('heic'): x,g=heic('../imz/f/'+os.path.basename(f) if i[0]=='1' else i+'.heic',lado); l=np.ascontiguousarray(lin(x)@P2R.T,f32); g=1+3.5*lin(np.clip(cv2.resize(g,(x.shape[1],x.shape[0])),0,1)); g=np.ascontiguousarray(g,f32); M.carrete_deshaz(p(l),p(g),l.shape[1],l.shape[0]); return l
    x=cv2.imread(f)[...,::-1]; k=lado/max(x.shape[:2]); x=cv2.resize(x,None,fx=k,fy=k,interpolation=cv2.INTER_AREA).astype(f32)/255; l=np.ascontiguousarray(lin(x)@SR.T,f32); M.carrete_deshaz(p(l),None,l.shape[1],l.shape[0]); return l
