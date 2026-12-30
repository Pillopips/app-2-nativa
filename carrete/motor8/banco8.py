# Banco de la 0.6: el motor de la app tal cual (LIB) con sus tablas (TAB)
import os,sys; os.environ.setdefault('LIB','/tmp/lib06.so'); os.environ.setdefault('TAB','/tmp/pel06.bin'); sys.path.insert(0,'/home/claude/banco')
import base; from base import *
class Aj8(ctypes.Structure): _fields_=Aj._fields_+[('con_tintes',ctypes.c_int)]
class Fi8(ctypes.Structure): _fields_=Fi._fields_+[('tintes',U8)]
base.Aj=lambda *a: Aj8(*a,con_tintes=TINT[0]); TINT=[0]; ULT=[None]
class _F:
    def __call__(s): ULT[0]=Fi8(); return ULT[0]
base.Fi=_F()
def revela_t(l,film,*a,**k):          # la copia y sus tintes en 8 bits
    TINT[0]=1; o=base.revela(l,film,*a,**k); TINT[0]=0; q=ULT[0].tintes; t=np.ctypeslib.as_array(q,o.shape).copy() if q else None
    if q: M.carrete_suelta(q)
    return o,t
u8p=lambda a:a.ctypes.data_as(U8); des=lambda t: -.05+2.5*t.astype(f32)/255
def negativo(t,film): t=np.ascontiguousarray(t); o=np.zeros_like(t); assert M.carrete_negativo(u8p(t),t.shape[1],t.shape[0],film.encode(),u8p(o)); return o
def papel(t,cop,film,cual): t,cop=np.ascontiguousarray(t),np.ascontiguousarray(cop); o=np.zeros_like(t); assert M.carrete_papel(u8p(t),t.shape[1],t.shape[0],u8p(cop),cop.shape[1],cop.shape[0],film.encode(),cual.encode(),u8p(o)),(film,cual); return o
def hoja_luz(t,cop,film): t,cop=np.ascontiguousarray(t),np.ascontiguousarray(cop); k=np.zeros(3,f32); assert M.carrete_hoja_luz(u8p(t),t.shape[1],t.shape[0],u8p(cop),cop.shape[1],cop.shape[0],film.encode(),p(k)); return k
def hoja_foto(t,film,k): t=np.ascontiguousarray(t); k=np.asarray(k,f32); o=np.zeros_like(t); assert M.carrete_hoja_foto(u8p(t),t.shape[1],t.shape[0],film.encode(),p(k),u8p(o)); return o
def bordes(film,k): k=np.asarray(k,f32); o=np.zeros((6,3),np.uint8); assert M.carrete_bordes(film.encode(),p(k),u8p(o)); return o
def de_copia(c,film): c=np.ascontiguousarray(c); o=np.zeros_like(c); assert M.carrete_de_copia(u8p(c),c.shape[1],c.shape[0],film.encode(),u8p(o)),film; return o
FI11='gold200 portra400 ultramax400 superia400 ektar100 cinestill800t trix400 kodachrome64 velvia50 lomochromepurple lomochrometurquoise'.split(); COL=[f for f in FI11 if f not in('trix400','kodachrome64','velvia50')]
PC=('kodak_portra','fuji_crystal','kodak_premier','kodak_2393'); PB=('ilford_suave','ilford_normal','ilford_duro')
FR='/home/claude/ext/imz/f/'
