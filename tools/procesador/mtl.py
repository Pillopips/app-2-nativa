# Ejecuta los sombreadores de la app en el procesador, con las mismas pasadas que StyleFX.swift
import ctypes as C,numpy as np,cv2,json,os,subprocess,sys
AQUI=os.path.dirname(os.path.abspath(__file__)); D=AQUI+'/salida'
class Img(C.Structure): pass
Img._fields_=[('d',C.POINTER(C.c_float)),('w',C.c_int),('h',C.c_int),('c',C.c_int),('n',C.c_int),('mips',C.POINTER(Img))]
class Tex:
    def __init__(s,a=None,w=0,h=0,c=4,mips=False):
        s.a=np.ascontiguousarray(a if a is not None else np.zeros((h,w,c),np.float32),np.float32); 
        if s.a.ndim==2: s.a=s.a[...,None]
        s.lv=[s.a]
        if mips:
            while min(s.lv[-1].shape[:2])>1:
                p=s.lv[-1]; H,W=p.shape[0]//2*2,p.shape[1]//2*2; p=p[:H,:W]; s.lv.append(np.ascontiguousarray((p[0::2,0::2]+p[1::2,0::2]+p[0::2,1::2]+p[1::2,1::2])/4))
        n=len(s.lv); s.arr=(Img*n)()
        for i,l in enumerate(s.lv): s.arr[i]=Img(l.ctypes.data_as(C.POINTER(C.c_float)),l.shape[1],l.shape[0],l.shape[2],n,None)
        for i in range(n): s.arr[i].mips=C.cast(s.arr,C.POINTER(Img))
    w=property(lambda s:s.a.shape[1]); h=property(lambda s:s.a.shape[0]); c=property(lambda s:s.a.shape[2])
DUMMY=Tex(w=1,h=1)
class Lib:
    def __init__(s,name):
        s.l=C.CDLL(f'{D}/{name}.so'); s.m=json.load(open(f'{D}/{name}.json'))
    def __call__(s,k,tex,w,h,bufs=()):
        inf=s.m[k]; n=max([int(i) for i in inf['tex']]+[-1])+1; arr=(C.POINTER(Img)*max(n,1))()
        assert len(tex)<=n,(k,len(tex),n)
        for i in range(n):
            t=tex[i] if i<len(tex) else None
            if t is None: t=DUMMY
            arr[i]=C.cast(t.arr,C.POINTER(Img))
        nb=max([int(i) for i in inf['buf']]+[-1])+1; b=(C.c_void_p*max(nb,1))()
        assert len(bufs)>=nb,(k,'faltan datos',nb,len(bufs))
        for i in range(nb): b[i]=C.cast(bufs[i] if not isinstance(bufs[i],C.Structure) else C.pointer(bufs[i]),C.c_void_p)
        getattr(s.l,'k_'+k)(arr,b,w,h)
def flt(*v): return (C.c_float*len(v))(*v)
def int_(v): return (C.c_int*1)(v)
# --- lo que hace Metal Performance Shaders
def gauss(t,sig):
    if sig<.35: return Tex(t.a.copy())
    a=cv2.GaussianBlur(t.a,(0,0),float(sig),borderType=cv2.BORDER_REPLICATE); return Tex(a.reshape(t.a.shape))
def scale(t,w,h):
    a=cv2.resize(t.a,(w,h),interpolation=cv2.INTER_AREA if w<t.w else cv2.INTER_LINEAR); return Tex(a.reshape(h,w,-1))
def blur(t,sigma,same=False):
    if same or sigma<=10: return gauss(t,sigma)
    f=int(np.ceil(sigma/10)); return gauss(scale(t,(t.w+f-1)//f,(t.h+f-1)//f),sigma/f)
def odd(x): return max(1,int(round(x)))|1
def amin(t,k): return Tex(cv2.erode(t.a,np.ones((k,k),np.uint8)).reshape(t.a.shape))
def amax(t,k): return Tex(cv2.dilate(t.a,np.ones((k,k),np.uint8)).reshape(t.a.shape))
