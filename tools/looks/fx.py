"""Réplica en Python de StyleFX.metal v0.35 (Dream e Impreso 70). Imágenes RGB float 0..1."""
import numpy as np, cv2
W3=np.array([.2126,.7152,.0722],np.float32)
def s2l(c): c=np.asarray(c,np.float32); return np.where(c<=.04045,c/12.92,((np.maximum(c,0)+.055)/1.055)**2.4).astype(np.float32)
def l2s(v): v=np.maximum(np.asarray(v,np.float32),0); return np.where(v<=.0031308,v*12.92,1.055*np.power(v,1/2.4)-.055).astype(np.float32)
def rgb2lab(s): return cv2.cvtColor(np.clip(s,0,1).astype(np.float32),cv2.COLOR_RGB2LAB)
def lab2rgb(l): return np.clip(cv2.cvtColor(l.astype(np.float32),cv2.COLOR_LAB2RGB),0,1)
def sst(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def g(im,s):
    if s<.35: return im
    if s>10:
        f=int(np.ceil(s/10)); h,w=im.shape[:2]
        sm=cv2.resize(im,((w+f-1)//f,(h+f-1)//f),interpolation=cv2.INTER_AREA)
        return cv2.resize(cv2.GaussianBlur(sm,(0,0),s/f,borderType=cv2.BORDER_REPLICATE),(w,h),interpolation=cv2.INTER_CUBIC)
    return cv2.GaussianBlur(im,(0,0),float(s),borderType=cv2.BORDER_REPLICATE)
def odd(x): return max(1,int(round(x)))|1
def box(im,kw,kh): return cv2.blur(im,(kw,kh),borderType=cv2.BORDER_REPLICATE)
def interp(x,xs,ys): return np.interp(x,xs,ys).astype(np.float32)
def hsv(s):
    h=cv2.cvtColor(np.clip(s,0,1).astype(np.float32),cv2.COLOR_RGB2HSV); return h[...,0],h[...,1],h[...,2]
def unhsv(h,s,v): return cv2.cvtColor(np.dstack([np.mod(h,360),np.clip(s,0,1),v]).astype(np.float32),cv2.COLOR_HSV2RGB)
_n={}
def noise(w,h,ref,seed=3):
    """ruido gaussiano σ 0,65 px a ancho `ref`, llevado a la salida"""
    r=np.random.default_rng(seed); rh=int(round(h*ref/w)); a=r.standard_normal((rh,ref)).astype(np.float32)
    a=cv2.GaussianBlur(a,(0,0),.65); a/=a.std()
    return cv2.resize(a,(w,h),interpolation=cv2.INTER_LINEAR if w>=ref else cv2.INTER_AREA)
def prep(img,anchorQ,anchorV,low):
    lin=s2l(img); y=lin@W3
    sm=cv2.resize(y,(256,int(256*y.shape[0]/y.shape[1])),interpolation=cv2.INTER_AREA)
    lin=lin*(anchorV/max(np.quantile(sm,anchorQ),1e-3)); y=np.maximum(lin@W3,1e-6)
    return lin*(y**low/y)[...,None]
DZI=[0,40,70,100,160,200,240,280,320,360]; DZO=[8,16,24,182,188,196,210,250,322,368]
DG_V=[0,8,22,40,65,100,145,195,240,255]; DG_S=[4,7,13,18,19,18.8,17,15,13,10]
def dream(img,mask=None,sil=0,sharp=0,silmode='old',grain=True):
    h,w=img.shape[:2]; lin=prep(img,.99,.62,1.75); m=None
    if sil>0 and silmode=='old':
        m=mask*sil; lin=lin*(1-m[...,None])+np.array([.004,.003,.008],np.float32)*m[...,None]
    y=lin@W3
    light=lin*(np.clip((y-.1)/.9,0,1)**.8)[...,None]
    gg=np.clip((y-.3)/.7,0,1)**1.5; src=(lin*gg[...,None])@W3*(1-(m if m is not None else 0))
    src=src.astype(np.float32)
    streak=g(box(light,odd(.14*w),1),.01*w)
    lv1=g(lin,.0068*w); lv2=g(lin,.017*w); lv3=.5*g(lin,.015*w)+.5*g(lin,.03*w)
    yl=np.clip(l2s(g(lin,.01*w)@W3),0,1)
    b=lv1+(lv2-lv1)*np.clip((yl-.12)/.18,0,1)[...,None]; b=b+(lv3-b)*np.clip((yl-.4)/.22,0,1)[...,None]
    lk=1
    if sharp>0:
        sp=g(mask,.012*w)[...,None]*sharp; b=b+(.5*lin+.5*lv1-b)*sp; lk=1-.85*sp
    b=b+1.3*lk*streak
    G={k:g(src,k*w) for k in (.1,.045,.028,.016,.008)}
    b=b+.6*lk*(1.6*G[.1][...,None]*np.array([1,.36,.1])+.55*np.dstack([G[.045],.75*G[.028],.45*G[.016]])+.15*G[.008][...,None]*np.array([1,.95,.9]))
    b=b.astype(np.float32); cc=np.clip((b@W3-1)/2,0,1); b[...,0]*=1-.08*cc
    s=np.clip(l2s(np.clip(b/(b+.55)*1.55,0,1)),0,1)
    vv=s.max(-1); hh,ss,_=hsv(g(s,.008*w)); d=np.mod(interp(hh,DZI,DZO)-hh+540,360)-180; hh=hh+.75*d
    neu=np.clip(1-ss/.09,0,1); ss=1-(1-np.clip(ss,0,1))**3.8
    r=unhsv(hh,ss,vv); hi=(np.clip((vv-.52)/.48,0,1)*.8)[...,None]
    r=r*(1-hi)+np.array([1,.8,.58],np.float32)*vv[...,None]*hi
    lab=rgb2lab(r); L=lab[...,0]; mw=np.clip(L/12,0,1)*np.clip((80-L)/25,0,1); lab[...,1:]*=(1+.55*mw)[...,None]
    lab[...,1]+=interp(L,[0,18,32,50,62,80,100],[-4,-6,10,14,8,5,2])*neu; lab[...,2]+=interp(L,[0,18,32,50,62,80,100],[-8,-16,-12,-8,8,18,10])*neu
    r=lab2rgb(lab); fl=np.array([.025,.03,.06],np.float32); r=fl+(1-fl)*r
    if sil>0 and silmode!='old': r=ghost(r,mask,sil,w,h)
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32); q=np.hypot(((xx+.5)/w-.5)*2,((yy+.5)/h-.5)*2)/1.414
    r=r*(1-.5*np.clip(q-.35,0,1)**1.6)[...,None]
    if grain: r=r+(noise(w,h,1100)*interp(np.clip(r@W3,0,1)*255,DG_V,DG_S)/255)[...,None]
    return np.clip(r,0,1).astype(np.float32)
IH=[0,30,60,90,120,160,200,240,270,300,325,360]; IO=[12,30,58,85,116,150,212,228,234,240,372,372]
CL=list(range(0,101,10)); CM=[4,6,10,24,34,52,68,76,72,55,20]
PL=[0,30,60,80,100]; PA=[1.5,2,3,3,1]; PB=[3,5,14,28,16]
SKY={1:([0,.35,.6,1],[(223,100,120),(217,105,122),(193,116,126),(160,124,130)]),
     2:([0,.15,.3,.42,.55,.68,.82,1],[(251,132,131),(246,139,109),(227,148,68),(191,152,68),(133,154,86),(101,150,101),(89,141,132),(79,134,157)])}
def gradlab(k,t):
    xs,cs=SKY[k]; cs=np.array(cs)/255.; rgb=np.stack([np.interp(t,xs,cs[:,i]) for i in range(3)],-1).astype(np.float32); return rgb2lab(rgb)
def skymask(img,W=256):
    H=int(round(W*img.shape[0]/img.shape[1])); s=cv2.resize(img,(W,H),interpolation=cv2.INTER_AREA)
    lab=rgb2lab(g(s,.004*W)); L,A,B=[lab[...,i].copy() for i in range(3)]
    big=g(L,.01*W); tex=g(np.abs(L-g(L,.003*W)),.012*W); bB=g(B,.01*W); warm=g(B+.5*A,.006*W)
    m=np.maximum(sst(40,55,big),sst(-4,-14,bB)*sst(25,40,big))*sst(2,.8,tex)*(1-sst(7,14,warm))
    r=max(1,int(.0125*W)); k=np.ones((2*r+1,)*2,np.uint8); m=cv2.erode(cv2.dilate(m,k),k)
    n,lb=cv2.connectedComponents((m>.5).astype(np.uint8),connectivity=4); top=set(lb[0][m[0]>.5])
    c=g(np.isin(lb,list(top)).astype(np.float32),.008*W); m=m*c
    if m[:max(1,H//3)].mean()<=.12: return None
    f=m.mean(1); t=f[:max(2,H//10)].mean(); yh=np.nonzero(f>.5*t)[0].max()
    if yh>=.75*H: return None
    yh=max(yh,int(.2*H)); return g(m,.006*W)*.8*sst(25,55,big),(yh+.5)/H
def impreso(img,sky=0,mask=None,sharp=0,grain=True):
    h,w=img.shape[:2]; lin=prep(img,.995,.92,1.7); pk=g(lin,.0012*w); yp=pk@W3
    r=odd(.02*w); k=np.ones((r,r),np.uint8); op=cv2.dilate(cv2.erode(yp,k),k)
    th=np.maximum(yp-op,0); pkv=np.maximum(th-.3,0)*(yp>.7)*sst(3,4.8,yp/(op+.03)); sm=pk*(pkv/np.maximum(yp,1e-4))[...,None]; sm=sm.astype(np.float32)
    kx=odd(.11*w); st=box(box(sm,kx,1),(kx//2)|1,1)+.5*box(box(sm,(2*kx)|1,1),kx,1); lt=g((5*st+1.2*sm).astype(np.float32),.002*w+.5); lt=g(lt,.004*h*1.4)
    sb=g(lin,.0028*w); x=.55*sb+.45*box(sb,odd(.012*w),1); dy=.004*h
    sh=lambda c,d: cv2.warpAffine(c,np.float32([[1,0,0],[0,1,d]]),(w,h),borderMode=cv2.BORDER_REPLICATE)
    Lt=np.dstack([sh(lt[...,0],.5*dy),sh(lt[...,1],-dy),lt[...,2]]); x=np.maximum(x+Lt,0)
    s=l2s(np.clip(x/(x+.7)*1.7,0,1)); lab=igrade(s)
    if sky:
        R=skymask(img)
        if R is not None:
            ws=cv2.resize(R[0],(w,h)); t=np.clip((R[1]-(np.arange(h)+.5)/h)/R[1],0,1); gl=gradlab(sky,t[:,None].repeat(2,1))[:,:1]
            mL=(lab[...,0]*ws).sum()/max(ws.sum(),1); Ls=lab[...,0]+(gl[...,0]-mL)*.35
            lab[...,0]+=(Ls-lab[...,0])*ws; lab[...,1:]+=(gl[...,1:]-lab[...,1:])*ws[...,None]
    r=lab2rgb(lab); bk=np.array([.095,.075,.07]); wh=np.array([.98,.94,.85]); r=(bk+(wh-bk)*r).astype(np.float32)
    if grain: r=r+(noise(w,h,1543)*interp(r.max(-1),[0,.1,.3,.55,.75,.95,1],[10,12,16,11,7,5,4.5])/255)[...,None]
    return np.clip(r,0,1).astype(np.float32)
def igrade(s):
    lab=rgb2lab(s); C=np.hypot(lab[...,1],lab[...,2]); H=np.mod(np.degrees(np.arctan2(lab[...,2],lab[...,1])),360)
    d=np.mod(interp(H,IH,IO)-H+540,360)-180; Hn=np.radians(H+.85*d); cm=interp(lab[...,0],CL,CM); Cn=cm*np.tanh(C*2.1/np.maximum(cm,1e-3)); neu=np.clip(1-C/12,0,1)
    return np.dstack([lab[...,0],Cn*np.cos(Hn)+interp(lab[...,0],PL,PA)*neu,Cn*np.sin(Hn)+interp(lab[...,0],PL,PB)*neu]).astype(np.float32)
def load(p,W=None):
    a=cv2.imread(p)[...,::-1]
    if W: a=cv2.resize(a,(W,int(round(a.shape[0]*W/a.shape[1]))),interpolation=cv2.INTER_AREA if W<a.shape[1] else cv2.INTER_CUBIC)
    return a.astype(np.float32)/255
def save(p,a): cv2.imwrite(p,(np.clip(a,0,1)*255+.5).astype(np.uint8)[...,::-1],[cv2.IMWRITE_JPEG_QUALITY,92])
