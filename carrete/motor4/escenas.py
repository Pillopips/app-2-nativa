# Fotos de partida. RAW: luz tal cual. Foto de móvil ya cocinada: se le deshace la cocina (HDR local y nitidez) antes de fotografiarla con la cámara simulada.
import numpy as np,cv2,os,io
from fotos3 import *
S2R=colour.matrix_RGB_to_RGB('sRGB','ITU-R BT.2020',chromatic_adaptation_transform=None); P2R=colour.matrix_RGB_to_RGB('Display P3','ITU-R BT.2020',chromatic_adaptation_transform=None)
lin=lambda s: np.where(s<=.04045,s/12.92,((s+.055)/1.055)**2.4).astype(f32)
def guia(y,r,e=.02): 
    B=lambda z:cv2.blur(z,(2*r+1,2*r+1)); m=B(y); v=B(y*y)-m*m; a=v/(v+e); return B(a)*y+B(m*(1-a))
def desmovil(l,base=1.14,det=.50,curva=True):
    """el móvil aplana luces y sombras por zonas y sube el detalle: se vuelve a separar lo grande y se baja lo pequeño"""
    y=np.maximum(l@W,1e-5); g=np.log2(y).astype(f32); h,w=g.shape; k=max(1,w//900); s=cv2.resize(g,(w//k,h//k),interpolation=cv2.INTER_AREA); b=cv2.resize(guia(guia(s,s.shape[1]//40,.25),s.shape[1]//90,.1),(w,h),interpolation=cv2.INTER_LINEAR); d=g-b; m=float(np.median(b)); fino=g-guia(g,max(2,w//700),.02)
    n=m+(b-m)*base+d-(1-det)*fino; return cv2.GaussianBlur((l*(2.**(n-g))[...,None]).astype(f32),(0,0),max(.3,1.1*w/3600))
def pixel(i,lado):
    p='/home/claude/ext/Ultra_HDR_Samples/Originals/Ultra_HDR_Samples_Originals_%02d.jpg'%i; b=open(p,'rb').read(); a=cv2.imdecode(np.frombuffer(b,np.uint8),1)[...,::-1].astype(f32)/255
    j=b.rfind(b'\xff\xd8\xff'); gm=cv2.imdecode(np.frombuffer(b[j:],np.uint8),0); import re; mx=re.search(rb'GainMapMax="([\d.]+)"',b[j:j+4000]) or re.search(rb'GainMapMax="([\d.]+)"',b); mx=float(mx.group(1)) if mx else 2.; k=lado/max(a.shape); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA) if k<1 else a
    if (gm.shape[0]>gm.shape[1])!=(a.shape[0]>a.shape[1]): gm=np.rot90(gm,-1)
    g=cv2.resize(gm.astype(f32)/255,(a.shape[1],a.shape[0]),interpolation=cv2.INTER_CUBIC); l=np.maximum(lin(a)@P2R.T.astype(f32),0)*2.**(np.clip(g,0,1)*mx)[...,None]; return a,l.astype(f32)
def libre(n,lado):
    a=cv2.imread('/home/claude/est/libres/%s.png'%n,cv2.IMREAD_UNCHANGED)[...,:3][...,::-1]; a=a.astype(f32)/(65535 if a.dtype==np.uint16 else 255); k=lado/max(a.shape); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC); x=lin(a); x=np.where(x>.8,x+(np.maximum(x-.8,0)/.2)**3*1.2,x); return a,np.maximum(x@S2R.T.astype(f32),0).astype(f32)
def escena(n,lado=3600,wb='sol'):
    """-> (como la dejó la cámara digital, luz lineal)"""
    if n.startswith('px'): a,l=pixel(int(n[2:]),lado); return a,desmovil(l)
    if '.' in n: l=limpia(lee(n,lado,wb)); return dig(l,mediov(l)),l
    a,l=libre(n,lado); return a,l
if __name__=='__main__':
    o=[]
    for i in range(1,11): a,l=pixel(i,900); d=desmovil(l); o+=[a,dig(d,mediov(d))]; print(i,a.shape,round(float(l.max()),1))
    hoja(o,6,'v_px.jpg',300)
