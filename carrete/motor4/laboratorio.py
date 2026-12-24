# Negativo y laboratorio: la película recibe la luz de camara.py, se revela, se manipula y se escanea como en un Noritsu (3130 px de lado largo).
import numpy as np,cv2
from motor3 import *
import motor3,escaner3 as e3
from escaner3 import dia,l2s,guarda,RARO,BASE
from scipy.interpolate import PchipInterpolator
ISO=dict(gold200=200,portra400=400,ultramax400=400,ektar100=100,superia400=400,fuji400=400,cinestill800t=800,trix400=400,hp5plus400=400,kodachrome64=64,velvia50=50,ektachromee100=100,kodak800=800)
INFO['kodak800']=('Kodak 800 de desechable',1.5,1.12,.016,.004,1.1)
def pelicula(n):
    if n!='kodak800': return Film(n)
    F=Film('ultramax400'); F.id=n; F.nombre,F.gr,F.gt,F.hr,F.hg,F.nit=INFO[n]; return F      # no hay hoja publicada: base UltraMax, grano de 800
import emulsion as em
def capas(F,x,um):                                         # la luz de cada capa después de que las vecinas la frenen al revelarse (inhibidores que se corren unas 30 micras)
    D=F.curva(x); K=F.K.astype(f32); V=.35*D+.65*G(D,28/um); return x+D*K.sum(1)-V@K.T+.10*(D-V)
def emulsiones(F):
    if not hasattr(F,'em'): F.em=[em.Capa(F.gx,F.C[1] if F.mono else F.C[c]) for c in range(1 if F.mono else 3)]
    return F.em
def negativo(F,l,ev,um,semilla=1,cuenta=None,liso=False):
    """luz en la película -> negativo revelado, cristal a cristal"""
    rng=np.random.default_rng(semilla+77); h,w=l.shape[:2]; x=expone(F,l,ev,um,suave=.45); b=cv2.resize(G(rng.normal(size=(24,36,1)).astype(f32),3.),(w,h),interpolation=cv2.INTER_CUBIC); x=capas(F,x,um)+f32(.006)*(b/max(float(np.abs(b).max()),1e-6))[...,None]   # el revelador no agita todo igual
    if liso: D=F.curva(x); return np.dstack([D[...,1]]*3) if F.mono else D@F.B.T.astype(f32)
    if F.mono: d=em.cultiva(x[...,1],emulsiones(F)[0],um,0,F.gr,semilla,mono=True,cuenta=cuenta); return np.dstack([d,d,d])
    return np.dstack([em.cultiva(x[...,c],e,um,c,F.gr,semilla,cuenta=cuenta) for c,e in enumerate(emulsiones(F))])@F.B.T.astype(f32)
def polvo(D,um,rng,cuanto=1.,rev=False):                   # motas y pelusas sobre el negativo: tapan luz, así que salen claras; arañazos en el sentido del carrete
    h,w=D.shape[:2]; M=np.zeros((h,w),f32); lar=1 if w>=h else 0
    for _ in range(rng.poisson(5*cuanto)):
        y,x=int(rng.integers(h)),int(rng.integers(w)); r=float(rng.gamma(2.,7.))/um; cv2.ellipse(M,(x,y),(max(1,int(r)),max(1,int(r*rng.uniform(.4,1)))),float(rng.uniform(0,180)),0,360,float(rng.uniform(.25,1)),-1,cv2.LINE_AA)
    for _ in range(rng.poisson(.35*cuanto)):
        n=9; a=rng.uniform(0,6.3); p=np.array([rng.uniform(0,w),rng.uniform(0,h)]); P=[p.copy()]; st=float(rng.uniform(25,70))/um
        for i in range(n): a+=rng.normal(0,.35); p=p+st*np.array([np.cos(a),np.sin(a)]); P.append(p.copy())
        cv2.polylines(M,[np.int32(np.array(P)*8)],False,float(rng.uniform(.3,.7)),max(1,int(9/um)),cv2.LINE_AA,3)
    if rng.random()<.25*cuanto:
        z=rng.uniform(.05,.95); q=np.zeros_like(M)
        if lar: cv2.line(q,(0,int(z*h)),(w,int(z*h+rng.normal(0,4))),1.,1,cv2.LINE_AA)
        else: cv2.line(q,(int(z*w),0),(int(z*w+rng.normal(0,4)),h),1.,1,cv2.LINE_AA)
        q*=cv2.resize(np.clip(rng.normal(.1,.35,(12,12)),0,1).astype(f32),(w,h)); M=np.maximum(M,q*.35)
    M=G(M,6/um)[...,None]; return D+M*f32(.45)*(1 if not rev else -1)
# --- escáner
def guia(y,r,e=.02): 
    B=lambda z:cv2.blur(z,(2*r+1,2*r+1)); m=B(y); v=B(y*y)-m*m; a=v/(v+e); return B(a)*y+B(m*(1-a))
PE=.90; MEZ=np.array([[.965,.040,-.005],[.030,.945,.025],[.030,.010,.960]],f32)   # contraste y mezcla de canales del Noritsu real (a media dosis)
NX=np.array([-1.5,-1.2,-.9,-.6,-.3,0.,.3,.6,.9,1.2,1.8,2.6]); NYr=np.array([.006,.018,.057,.190,.413,.684,.848,.945,.980,.992,.997,1.])
gs=np.linspace(-1.9,2.6,2401); TT4=np.clip(PchipInterpolator(np.r_[-1.9,NX],np.r_[0.,NYr])(gs),0,1).astype(f32)
def cal4(F):
    if not hasattr(F,'c4'):
        g,_=e3.cal(F,PE=PE); d=F.dens(np.zeros((1,3),f32)+(F.sp+F.x0).astype(f32))[0]; F.c4=(g,(-g*d-.275).astype(f32),d)
    return F.c4
def noritsu(F,D,claro=0.,lab=.26,auto=True):
    if F.rev: o,e=dia(F,D,claro,lab); return o
    g,o,d0=cal4(F); S=D*g+o
    if not F.mono: S=S@MEZ.T
    y=cv2.resize(S.mean(-1),(256,256),interpolation=cv2.INTER_AREA); p=np.percentile(y,[1.5,8,50,92,98.5])
    if auto:                                               # el minilab aclara sombras grandes y sujeta cielos grandes (Hyper-Tone / DSA)
        rg=float(p[4]-p[0]); a=float(np.clip((rg-1.25)*.50,0,.50)); h,w=S.shape[:2]; b=cv2.resize(S.mean(-1),(max(8,w//8),max(8,h//8)),interpolation=cv2.INTER_AREA); b=guia(guia(b,max(2,b.shape[1]//14),.06),max(2,b.shape[1]//30),.03); b=cv2.resize(b,(w,h),interpolation=cv2.INTER_LINEAR); S=S-(a*(b-float(np.median(b))))[...,None]; y=cv2.resize(S.mean(-1),(256,256),interpolation=cv2.INTER_AREA); p=np.percentile(y,[1.5,8,50,92,98.5])
    k=float(np.clip(1.62/max(p[4]-p[0],.3),.88,1.22)) if auto else 1.                                    # el laboratorio estira un poco las fotos sosas
    m=.18*p[1]+.52*p[2]+.30*p[3]; e=-m*k-.15; hi=p[4]*k+e; e+=float(np.clip(.64-hi,0,.26))-float(np.clip(hi-.82,0,.7))*.62; q3=float(np.percentile(y,72))*k+e; e-=.45*float(np.clip(q3-.24,0,.5)); e-=float(np.clip(p[2]*k+e+.02,0,.5)); e+=.6*float(np.clip(-.40-(p[2]*k+e),0,.6)); S=S*k+f32(np.clip(e,-1.7,1.7)+claro)
    if not F.mono:
        t=e3.tinte(S,lab); z=cv2.resize(S,(64,64),interpolation=cv2.INTER_AREA).reshape(-1,3); z=z[(z.mean(1)>-1.2)&(z.mean(1)<.8)]; z=z if len(z)>50 else np.zeros((1,3)); zd=np.c_[z[:,0]-z[:,1],z[:,2]-z[:,1]]; zw=np.exp(-(zd**2).sum(1)/.42**2)+1e-6; u=(zd*zw[:,None]).sum(0)/zw.sum()*min(1.,float(zw.mean())*2); u=np.sign(u)*np.maximum(np.abs(u)-.10,0); t=t-np.clip(.42*u,-.35,.35); b=BASE.get(F.id,(0,0)); S[...,0]+=f32(t[0]+b[0]); S[...,2]+=f32(t[1]+b[1])
        b0=o; wb=np.exp(-(np.maximum(D.mean(-1),0)/.16)**2)[...,None].astype(f32); S=S-wb*((b0-b0.mean())*.85*k).astype(f32)
        z=cv2.resize(S,(192,192),interpolation=cv2.INTER_AREA).reshape(-1,3); q=np.percentile(z.mean(1),3); n=z[z.mean(1)<=q].mean(0); mm=n.mean(); w=np.clip((-.12-S.mean(-1))/max(-.12-mm,.25),0,1.2); S=S-(w[...,None]*((n-mm)*.3)).astype(f32)
        r=RARO.get(F.id if F.id!='kodak800' else 'ultramax400',((.02,-.02,.03),(.015,.0,-.02))); st=float(np.clip((np.median(D[::8,::8,1])-d0[1])/.23,-3,4)); a,bb=np.clip(-st-1.1,0,2.4)/2.,np.clip(st-1.2,0,3)/2.; v=np.clip((.15-S.mean(-1))/.7,0,1)[...,None]; S=S+(a*v*np.array(r[0],f32)+bb*(1-v*.6)*np.array(r[1],f32)).astype(f32)
    u=np.clip((S+1.9)*(2400/4.5),0,2399.99); i=u.astype(np.int32); f=(u-i).astype(f32); return TT4[i]*(1-f)+TT4[np.minimum(i+1,2400)]*f
def escanea(F,D,um,rng,lado=3130,claro=0.,polv=1.,nitido=.95,**k):
    h,w=D.shape[:2]; D=polvo(D,um,rng,polv,F.rev) if polv>0 else D
    a=float(rng.normal(0,.16)); z=1.018+abs(np.radians(a))*1.3; M=cv2.getRotationMatrix2D((w/2,h/2),a,z); M[:,2]+=rng.normal(0,.0025*w,2); D=cv2.warpAffine(G(D,3.2/um),M,(w,h),flags=cv2.INTER_CUBIC,borderMode=BD)   # el portanegativos recorta un poco y nunca va recto del todo
    e=lado/max(h,w); D=cv2.resize(D,None,fx=e,fy=e,interpolation=cv2.INTER_AREA if e<1 else cv2.INTER_CUBIC); o=noritsu(F,D,claro,**k)
    y=o@np.array([.2126,.7152,.0722],f32); c=G(o-y[...,None],.75); hp=y-G(y,1.0*lado/3130+.05); y2=y+nitido*np.clip(hp,-.10,.10); return np.clip(y2[...,None]+c,0,1)
BD=cv2.BORDER_REFLECT_101
