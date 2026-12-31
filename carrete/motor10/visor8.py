# El visor contra la copia: la tabla y el mapa tienen que dar casi lo mismo que revelar
import os,sys; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['LIB'],os.environ['TAB']='/tmp/lib08.so','/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'; sys.path.insert(0,'/home/claude/app-2-nativa/carrete/motor8'); from banco8 import *
from scipy.ndimage import map_coordinates
LM=np.log2(1+400*8.); N=33
def visor(l,film,ev,cam,foc):
    h,w=l.shape[:2]; t=np.zeros((N,N,N,4),np.uint16); m=np.zeros((h,w),f32); a=base.Aj(ev,0,0,.5,.5,1,0,1,w,0,foc,0,1,0); r=np.ascontiguousarray(l.astype(f32))
    ok=M.carrete_tabla(p(r),w,h,None,0,0,cam.encode(),film.encode(),ctypes.byref(a),N,t.ctypes.data_as(ctypes.POINTER(ctypes.c_uint16)),p(m)); assert ok==1,film
    v=np.clip(np.log2(1+400*r*np.exp2(m)[...,None])/LM,0,1)*(N-1); co=[v[...,2],v[...,1],v[...,0]]; return np.stack([map_coordinates(t[...,k].astype(f32)/65535,co,order=1,mode='nearest') for k in range(3)],-1)
if __name__=='__main__':
    F=[]
    for f in sys.argv[1].split(','):
        e=[];r=[]
        for s,ev,cam in (('11504',14.,'compacta'),('11476',10.,'reflex'),('11046',5.,'reflex'),('12004',11.,'compacta'),('11492',12.,'desechable')):
            l=luz(s,300); v=visor(l,f,ev,cam,35.); lado=max(l.shape[:2]); c=base.revela(l,f,ev,cam,35.,liso=1,lado=lado,polvo=0.,sin=1) if 'sin' in base.revela.__code__.co_varnames else base.revela(l,f,ev,cam,35.,liso=1,lado=lado,polvo=0.)
            c=cv2.resize(c,(v.shape[1],v.shape[0])); A,B=[cv2.GaussianBlur(cv2.cvtColor(x.astype(f32),cv2.COLOR_RGB2Lab),(0,0),3) for x in (v,c/255.)]; d=np.abs(A-B); e.append((d[...,0].mean(),np.hypot(d[...,1],d[...,2]).mean())); r+=[cv2.resize((x*255).astype(np.uint8),(round(200*l.shape[1]/l.shape[0]),200))[...,::-1] for x in (v,c/255.)]
        print('%-20s dL %4.1f  dcolor %4.1f   por escena %s'%(f,*np.mean(e,0),np.round([x[0] for x in e],1)),flush=True); F.append(np.hstack(r))
    cv2.imwrite('/tmp/z5.jpg',np.vstack(F),[1,86])
