# Banco de pruebas del motor de la app (0.2) con lo mismo que tiene en el iPhone: distancias, recorte de personas y caras.
import ctypes,sys,time,numpy as np,cv2,onnxruntime as ort,os
f32=np.float32; FP=ctypes.POINTER(ctypes.c_float); U8=ctypes.POINTER(ctypes.c_uint8); L_=os.environ.get('LIB','/tmp/libmotor2.so'); T_=os.environ.get('TAB','/home/claude/est/peliculas2.bin')
class Aj(ctypes.Structure): _fields_=[(k,ctypes.c_float) for k in ('ev','comp','claro','fx','fy')]+[(k,ctypes.c_int) for k in ('semilla','noche','liso','lado')]+[(k,ctypes.c_float) for k in ('polvo','focal','foco_q')]+[('sin_azar',ctypes.c_int),('sin_reflejos',ctypes.c_int)]
class Fi(ctypes.Structure): _fields_=[(k,ctypes.c_float) for k in ('N','t','er','foco')]+[(k,ctypes.c_double) for k in ('cristales','revelados')]+[('reflejos',ctypes.c_float)]
M=ctypes.CDLL(L_); _b=open(T_,'rb').read(); assert M.carrete_abre(_b,ctypes.c_long(len(_b))); p=lambda a:a.ctypes.data_as(FP); M.carrete_cercania.restype=ctypes.c_float
MD='/home/claude/ext/modelos/'; _s={}
def ses(f):
    if f not in _s: _s[f]=ort.InferenceSession(MD+f,providers=['CPUExecutionProvider'])
    return _s[f]
def digital(l,lado): 
    h,w=l.shape[:2]; k=lado/max(h,w); W,H=round(w*k),round(h*k); g=np.zeros((H,W,3),np.uint8); M.carrete_digital(p(l),w,h,g.ctypes.data_as(U8),W,H); return g
def distancias(l):
    g=digital(l,770); H,W=g.shape[0]//14*14,g.shape[1]//14*14; g=cv2.resize(g,(518,392),interpolation=cv2.INTER_AREA); x=((g/255.-[.485,.456,.406])/[.229,.224,.225]).astype(f32).transpose(2,0,1)[None]; s=ses('da2/depth_anything_v2_vits_dynamic.onnx'); return np.ascontiguousarray(s.run(None,{s.get_inputs()[0].name:x})[0].squeeze(),f32)   # como en el iPhone: 518x392 aunque la foto sea vertical
def persona(l):
    g=digital(l,1000); x=cv2.resize(g,(320,320),interpolation=cv2.INTER_AREA).astype(f32); x=((x/max(x.max(),1)-[.485,.456,.406])/[.229,.224,.225]).astype(f32).transpose(2,0,1)[None]; s=ses('seg.onnx'); m=s.run(None,{s.get_inputs()[0].name:x})[0].squeeze(); return np.ascontiguousarray(np.clip(m,0,1),f32) if m.max()>.5 else None
def caras(l,lado=96):
    g=digital(l,900); d=cv2.FaceDetectorYN.create(MD+'yunet.onnx','',(g.shape[1],g.shape[0]),.6); _,f=d.detect(g[...,::-1].copy()); 
    if f is None: return None,[]
    h,w=g.shape[:2]; k=lado/max(h,w); W,H=round(w*k),round(h*k); yy,xx=np.mgrid[0:H,0:W]; m=np.zeros((H,W),f32)
    for q in f: x,y,a,b=q[:4]*k; m=np.maximum(m,(((xx+.5-x-a/2)/(a*.42))**2+((yy+.5-y-b/2)/(b*.42))**2<1).astype(f32)*(b/f[:,3].max()/k)**2)
    return np.ascontiguousarray(m,f32),[tuple(float(v) for v in (q[0]/w,q[1]/h,q[2]/w,q[3]/h)) for q in f]
def revela(l,cam,film,ev=11.,focal=0.,semilla=3,liso=0,lado=3130,polvo=1.,noche=0,metros=0.,fe=24.,con=True,toque=None,comp=0.,claro=0.):
    l=np.ascontiguousarray(l,f32); h,w=l.shape[:2]; q=None; fq=0.; ca=None; cr=[]
    if con:
        d=distancias(l); pe=persona(l); ca,cr=caras(l); q=np.zeros((h,w),f32); foc=focal or dict(compacta=35,reflex=50,desechable=30,quicksnap=32,mju2=34,pen=28,t2=35,xa2=35,l35af=35,c35=38,gr1=28,konica=29)[cam]
        if cr: x,y,a,b=max(cr,key=lambda c:c[3]); metros=.22*foc/(b*h/max(h,w)*36)             # una cara mide unos 22 cm de alto: eso da la distancia
        tx,ty=toque or (-1,-1); fq=M.carrete_cercania(p(l),w,h,p(d),d.shape[1],d.shape[0],p(pe) if pe is not None else None,320,320,ctypes.c_float(tx),ctypes.c_float(ty),ctypes.c_float(metros),p(q))
    a=Aj(ev,comp,claro,.5,.5,semilla,noche,liso,lado,polvo,focal,fq,0); s=U8(); W,H=ctypes.c_int(),ctypes.c_int(); fi=Fi(); ok=M.carrete_revela(p(l),w,h,p(q) if q is not None else None,p(ca) if ca is not None else None,ca.shape[1] if ca is not None else 0,ca.shape[0] if ca is not None else 0,cam.encode(),film.encode(),ctypes.byref(a),ctypes.byref(s),ctypes.byref(W),ctypes.byref(H),ctypes.byref(fi),None,None); assert ok
    o=np.ctypeslib.as_array(s,(H.value,W.value,3)).copy(); M.carrete_suelta(s); return o,dict(N=fi.N,t=1/fi.t,er=fi.er,foco=1/fq if fq else 0,metros=metros,caras=len(cr),q=q)
def captura(f,lado=2400):          # de la captura de pantalla de «la foto del móvil» a la luz de la que salió (solo para probar aquí)
    a=cv2.imread(f)[321:2056,11:1168,::-1].astype(f32)/255; a=np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4); t=np.minimum(a/1.15,.98); B=1-t; v=(-B+np.sqrt(B*B+4*t/6.25))*6.25/2; import colour
    v=v@colour.matrix_RGB_to_RGB('sRGB','ITU-R BT.2020',chromatic_adaptation_transform=None).T; return np.maximum(cv2.resize(v.astype(f32),(lado*2//3,lado),interpolation=cv2.INTER_CUBIC),0).astype(f32)
