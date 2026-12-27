# Las cámaras de la app con el motor viejo (/tmp/libmotor2.so) y el nuevo (/tmp/libmotor6.so): cuántos puntos cambian y cuánto
import os,sys,subprocess,numpy as np
if len(sys.argv)>1:
    os.environ['LIB']=sys.argv[1]; from app2 import *; from paisajes import jpg; l=np.ascontiguousarray(cv2.resize(jpg('gorra'),(840,900)),f32); o={}
    for c,f in (('desechable',0.),('compacta',0.),('compacta',70.),('reflex',0.),('reflex',135.)):
        for p_ in ('gold200','kodachrome64','trix400'): o['%s %g %s'%(c,f,p_)]=revela(l,c,p_,11.,f,lado=900,liso=1)[0]
    np.savez(sys.argv[2],**o)
else:
    for L in '26': subprocess.run([sys.executable,__file__,'/tmp/libmotor%s.so'%L,'/tmp/ig%s.npz'%L],capture_output=True)
    a,b=np.load('/tmp/ig2.npz'),np.load('/tmp/ig6.npz')
    for k in a: d=np.abs(a[k].astype(int)-b[k]); print('%-28s máx %d de 255, puntos distintos %.5f %%'%(k,d.max(),100*(d>0).mean()))
