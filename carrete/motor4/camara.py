# La cámara analógica: lo que le pasa a la luz ANTES de tocar la película. Todo en luz lineal, medido en micras sobre un fotograma de 36x24 mm.
import numpy as np,cv2
from dataclasses import dataclass,field
f32=np.float32; W=np.array([.2627,.678,.0593],f32); BD=cv2.BORDER_REFLECT_101
def G(a,s): return a if s<=.05 else cv2.GaussianBlur(a,(0,0),float(s),borderType=BD)
def Gg(a,s):
    k=max(1,int(s/3))
    if k==1: return G(a,s)
    h,w=a.shape[:2]; b=cv2.resize(a,(max(2,w//k),max(2,h//k)),interpolation=cv2.INTER_AREA); return cv2.resize(G(b,s/k),(w,h),interpolation=cv2.INTER_LINEAR)
@dataclass
class Camara:
    id:str; nombre:str; f:float; Nmin:float; Nmax:float; tmax:float; tmin:float      # focal mm, diafragmas, tiempos
    vin:float; esq:float; astig:float; ca:float; barril:float; velo:float; glow:float; fant:float; fotom:float; pulso:float; foco:float; hojas:int; tubo:float=0.; fijo:tuple=None; qf:float=None
# vin: caída en esquina (pasos, a plena apertura); esq: borrosidad de esquina µm; astig: arrastre en esquina µm; ca: separación roja/azul en esquina µm; velo: luz parásita; fant: reflejos entre lentes
CAM={
 'reflex':Camara('reflex','Réflex con 50 mm',50,1.8,16,1/30,1/1000,1.2,11,8,4,-.006,.006,.012,.0010,.13,.013,.035,6),
 'compacta':Camara('compacta','Compacta de los 90 (35 mm)',35,2.8,16,1/15,1/500,1.0,17,18,11,-.014,.011,.022,.0022,.24,.015,.06,2),
 'desechable':Camara('desechable','Desechable (plástico, 30 mm)',30,10,10,1/100,1/100,.7,42,56,30,-.030,.026,.065,.006,0.,.020,.0,0,fijo=(10.,1/100),qf=.42)}
def programa(c,EV,iso,rng):                               # diafragma y tiempo que habría puesto la cámara; devuelve también cuánto se equivoca
    if c.fijo: N,t=c.fijo; return N,t,EV-(np.log2(N*N/t)-np.log2(iso/100))
    E=EV+np.log2(iso/100); er=float(rng.normal(0,c.fotom)); best=None
    for N in [n for n in (1.8,2,2.8,4,5.6,8,11,16) if c.Nmin<=n<=c.Nmax]:
        t=N*N/2.**E; ob=1/(c.f*2.2); pen=(1.0*max(0,np.log2(t/ob))**2+1.3*abs(np.log2(N/(4 if c.id=='reflex' else 5.6)))+20*max(0,np.log2(c.tmin/max(t,1e-6)))) 
        if best is None or pen<best[0]: best=(pen,N,t)
    _,N,t=best; t2=float(np.clip(t,c.tmin,c.tmax)); return N,t2,er+np.log2(t2/t)
def luces(l,tope=.97):                                    # lo que el sensor recortó era más fuerte cuanto más adentro: una cúpula suave, no un parche
    q=l.max(-1); m=(q>=tope).astype(np.uint8)
    if m.mean()<1e-6 or l.max()>1.6: return l           # si ya trae luces por encima del blanco (mapa HDR del móvil) no hace falta
    n,lab,st,_=cv2.connectedComponentsWithStats(m,connectivity=8); A=q.size; a=st[:,4]/A; B=np.where(a>.02,.5,14*np.exp(-a/.003)); B[0]=0; d=cv2.distanceTransform(m,cv2.DIST_L2,5); w=l.shape[1]
    c=1-np.exp(-np.maximum(d-.8,0)/(w*.0016)); return (l*G((1+B[lab]*c).astype(f32),.8)[...,None]).astype(f32)
def disco(r,hojas=0,borde=.18):
    n=int(np.ceil(r))+1; y,x=np.mgrid[-n:n+1,-n:n+1].astype(float); d=np.hypot(x,y)
    if hojas>=5: th=np.arctan2(y,x)+.3; R=r*np.cos(np.pi/hojas)/np.cos((th%(2*np.pi/hojas))-np.pi/hojas); R=.55*R+.45*r
    else: R=r
    k=np.clip(R-d+.5,0,1)*(1-borde+2*borde*(d/max(r,1e-3))**2); return (k/k.sum()).astype(f32)
def desenfoca(l,q,qf,c,N,um,hojas):                        # círculo de confusión de un objetivo fino: (f²/N)·|1/d - 1/d_foco|
    K=(c.f*1e-3)**2/N*1e6/um/2; co=(q-qf)*K; z0=min(.10*qf*K,14/um); co=np.sign(co)*np.maximum(np.abs(co)-z0,0); co=np.where(co>0,co*.7,co).astype(f32); mx=float(np.abs(co).max())   # la profundidad estimada tiembla unos cm: lo enfocado se queda enfocado
    if mx<.6: return l,mx
    lim=min(mx,l.shape[1]*.03); co=np.clip(co,-lim,lim); neg=np.array([x for x in (-1.,-2.,-3.5,-6,-10,-16,-26,-42,-68,-110) if -x<lim*1.5]); cen=np.r_[neg[::-1],0,-neg]; out=np.zeros_like(l); al=np.zeros(l.shape[:2],f32)
    # capas de lejos a cerca; lo cercano desenfocado se come el borde de lo de detrás, como en una lente
    for i,ce in enumerate(cen):
        a=cen[i-1] if i else -1e9; b=cen[i+1] if i+1<len(cen) else 1e9
        w=np.clip(np.where(co<=ce,(co-a)/(ce-a) if i else 1.,(b-co)/(b-ce) if i+1<len(cen) else 1.),0,1).astype(f32)
        if w.max()<=0: continue
        r=abs(ce); 
        if r<.7: B,Aw=l*w[...,None],w
        else:
            s=max(1,int(r/9)); h,ww=w.shape; z=(ww//s,h//s); k=disco(r/s,hojas); f=lambda x: cv2.resize(cv2.filter2D(cv2.resize(x,z,interpolation=cv2.INTER_AREA) if s>1 else x,-1,k,borderType=BD),(ww,h),interpolation=cv2.INTER_LINEAR); B,Aw=f(l*w[...,None]),f(w)
        if ce>0.: cov=np.clip(Aw,0,1)[...,None]; out=out*(1-cov)+B; al=al*(1-cov[...,0])+Aw
        else: out+=B; al+=Aw
    return out/np.maximum(al,1e-3)[...,None],mx
def temblor(l,lon,rng):                                    # el pulso durante la exposición: un caminito, no una línea recta
    if lon<.8: return l
    n=24; v=rng.normal(size=(n,2)); th=rng.uniform(0,2*np.pi); d=np.array([np.cos(th),.8*np.sin(th)]); p=np.cumsum(.35*v+1.0*d,0); p-=p.mean(0); p*=lon/max(np.ptp(p,0).max(),1e-6); r=int(np.ceil(np.abs(p).max()))+2; k=np.zeros((2*r+1,2*r+1),f32); m=200; P=np.stack([np.interp(np.linspace(0,n-1,m),np.arange(n),p[:,i]) for i in (0,1)],1)
    for x,y in P: i,j=int(np.floor(x)),int(np.floor(y)); a,b=x-i,y-j; k[r+j,r+i]+=(1-a)*(1-b); k[r+j,r+i+1]+=a*(1-b); k[r+j+1,r+i]+=(1-a)*b; k[r+j+1,r+i+1]+=a*b
    return cv2.filter2D(l,-1,G(k/k.sum(),.5),borderType=BD)
def dispara(l,cam,EV=12.,iso=200,q=None,semilla=1,qf=None,foco=None):
    """l: luz de la escena (Rec.2020 lineal). q: cercanía 1/metros por punto. Devuelve la luz que llega a la película y la ficha del disparo"""
    c=CAM[cam] if isinstance(cam,str) else cam; rng=np.random.default_rng(semilla); h,w=l.shape[:2]; um=36000/max(h,w); N,t,er=programa(c,EV,iso,rng); 
    # 1. enfoque
    info={}
    if q is not None:
        if c.qf is not None: Q=c.qf
        else: y,x=(foco or (.5,.5)); y,x=int(y*h),int(x*w); r=max(8,w//40); Q=float(np.median(q[max(0,y-r):y+r,max(0,x-r):x+r])) if qf is None else qf; Q*=1+float(rng.normal(0,c.foco)); 
        l,mx=desenfoca(l,q,Q,c,N,um,c.hojas); info.update(foco_m=round(1/max(Q,1e-3),2),desenfoque_um=round(mx*um*2))
    # 2. la mano
    lon=float(c.f*1e3*abs(rng.normal(c.pulso,c.pulso*.35))*t); l=temblor(l,lon/um,rng)
    # 3. fallos del objetivo: centro correcto, esquinas blandas
    yy,xx=np.mgrid[0:h,0:w].astype(f32); cx,cy=(w-1)/2,(h-1)/2; R=float(np.hypot(cx,cy)); r2=((xx-cx)**2+(yy-cy)**2)/R**2; ab=np.clip(1.25-.22*np.log2(max(N,1.)/c.Nmin),.45,1.25) if not c.fijo else 1.
    s=c.esq*ab/um; wz=np.clip(r2**1.35,0,1)[...,None]; b1=G(l,max(s*.55,.3)); b2=G(l,s*1.25); l=l*(1-np.clip(wz*2,0,1))+b1*(np.clip(wz*2,0,1)-np.clip(wz*2-1,0,1))+b2*np.clip(wz*2-1,0,1); del b1,b2
    sa=c.astig*ab/um
    if sa>.8:
        n1=int(R)+4; n2=int(min(2*np.pi*R*.75,9000)); th=(np.arange(n2,dtype=f32)*(2*np.pi/n2))[:,None]; ra=np.arange(n1,dtype=f32)[None]*f32(R/(n1-3)); P=cv2.remap(l,cx+ra*np.cos(th).astype(f32),cy+ra*np.sin(th).astype(f32),cv2.INTER_LINEAR,borderMode=BD); P=cv2.GaussianBlur(np.vstack([P[-3:],P,P[:4]]),(0,0),sigmaX=sa,sigmaY=.6,borderType=cv2.BORDER_REPLICATE)
        P=cv2.remap(P,np.sqrt(r2)*f32(n1-3),((np.arctan2(yy-cy,xx-cx)%(2*np.pi))*(n2/(2*np.pi))+3).astype(f32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE); wa=np.clip((r2-.18)/.8,0,1)[...,None]*.8; l=l*(1-wa)+P*wa; del P
    if c.glow>0: g=c.glow*np.clip(1.3-.25*np.log2(N/c.Nmin),.4,1.3); l=l*(1-g)+g*(.7*Gg(l,55/um)+.3*Gg(l,230/um))
    # 4. deformación y bordes de color, en una sola pasada
    out=np.empty_like(l)
    for i,sg in enumerate((1.,0.,-1.15)):
        e=1-c.barril*(r2-.35)+sg*c.ca/1000/21.6*r2; m=1/(1+abs(c.barril)*.65); fx=((xx-cx)*e*m+cx).astype(f32); fy=((yy-cy)*e*m+cy).astype(f32); out[...,i]=cv2.remap(l[...,i],fx,fy,cv2.INTER_CUBIC,borderMode=BD)
    l=np.maximum(out,0); del out
    # 5. reflejos y luz parásita
    k=max(1,w//600); sm=cv2.resize(l,(w//k,h//k),interpolation=cv2.INTER_AREA); 
    if c.fant>0:                                           # solo lámparas y sol: puntos pequeños y muy fuertes
        m=np.clip((sm.max(-1,keepdims=True)-7)/7,0,1); br=sm*m*float(np.clip(1.6-m.mean()/.004,0,1)); fl=np.zeros_like(sm); H,Wd=sm.shape[:2]
        for sc,sg,am,co in ((-.55,.012,1.,(.9,.5,1.)),(-1.05,.03,.55,(.45,1.,.75)),(.38,.02,.5,(1.,.75,.4)),(-1.7,.06,.35,(.7,.6,1.))):
            M=np.float32([[sc,0,(1-sc)*Wd/2],[0,sc,(1-sc)*H/2]]); q2=cv2.warpAffine(br,M,(Wd,H),flags=cv2.INTER_AREA,borderValue=0); fl+=am*cv2.filter2D(q2,-1,disco(max(1.5,sg*Wd),c.hojas))*np.array(co,f32)
        l=l+cv2.resize(fl,(w,h),interpolation=cv2.INTER_LINEAR)*c.fant*14
    v=c.velo; l=l*(1-v)+v*(.45*sm.mean((0,1)).astype(f32)+.55*cv2.resize(G(sm,sm.shape[1]*.09),(w,h),interpolation=cv2.INTER_LINEAR))
    # 6. viñeteo: coseno a la cuarta + el tubo tapando las esquinas (se quita al cerrar el diafragma)
    th=np.arctan(np.sqrt(r2)*21.6/c.f); nat=np.cos(th)**(4 if c.id!='reflex' else 2.6); mec=c.vin*np.clip(1-.42*np.log2(N/c.Nmin),.12,1) if not c.fijo else c.vin; l=l*(nat**.6*2.**(-.6*mec*np.clip(r2-.12,0,1)**1.5/.83))[...,None].astype(f32)
    info.update(camara=c.nombre,N=N,t='1/%d'%round(1/t),error_ev=round(er,2),pulso_um=round(lon)); return l.astype(f32),er,info
