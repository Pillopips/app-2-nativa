# Distancia aproximada de cada punto (Depth Anything V2 Small, licencia Apache 2.0). En el iPhone se usaría la profundidad de la propia cámara.
import numpy as np,cv2,onnxruntime as ort
f32=np.float32; _s=None
def profundidad(rgb,lado=770):            # rgb 0-1 -> cercanía 0 (lejos) .. 1 (cerca), ceñida a los bordes
    global _s
    if _s is None: _s=ort.InferenceSession('/home/claude/ext/modelos/da2/depth_anything_v2_vits_dynamic.onnx',providers=['CPUExecutionProvider'])
    h,w=rgb.shape[:2]; e=lado/max(h,w); H,W=max(14,int(round(h*e/14))*14),max(14,int(round(w*e/14))*14)
    x=cv2.resize(rgb.astype(f32),(W,H),interpolation=cv2.INTER_AREA); x=(x-[.485,.456,.406])/[.229,.224,.225]; d=_s.run(None,{_s.get_inputs()[0].name:x.transpose(2,0,1)[None].astype(f32)})[0].squeeze()
    d=cv2.resize(d,(w,h),interpolation=cv2.INTER_LINEAR); a,b=np.percentile(d,[.5,99.7]); d=np.clip((d-a)/(b-a),0,1).astype(f32)
    g=cv2.cvtColor(rgb.astype(f32),cv2.COLOR_RGB2GRAY); r=max(2,w//260); ep=1e-3; B=lambda z:cv2.blur(z,(r*2+1,r*2+1)); mI,mp=B(g),B(d); a=(B(g*d)-mI*mp)/(B(g*g)-mI*mI+ep); return np.clip(B(a)*g+B(mp-a*mI),0,1)
if __name__=='__main__':
    import time
    from fotos3 import *; o=[]
    for f in ('m50.cr3','gh4.rw2','gr3.dng','g12.cr2','ip15.dng','s24.dng'): 
        l=lee(f,1200,'foto'); q=dig(l,mediov(l)); t=time.time(); p=profundidad(q); print(f,'%.1fs'%(time.time()-t),q.shape); o+=[q,np.repeat(p[...,None],3,2)]
    hoja(o,4,'v_prof.jpg',420)
