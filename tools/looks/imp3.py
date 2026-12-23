"""Impreso 70 de la 0.39: como imp2.py, pero la luna, el sol y las estrellas se quedan a la vista y las nubes tienen más relieve."""
from fx import *
from collections import deque
ob_info=[]
def sky2(img,mask=None,W=256):
    """cielo / fondo liso unido al borde de arriba, de cualquier color. Devuelve peso (hi-res), horizonte (0..1)"""
    h,w=img.shape[:2]; H=int(round(W*h/w)); s=cv2.resize(img,(W,H),interpolation=cv2.INTER_AREA)
    lab=rgb2lab(s); sm=g(lab,.004*W); L=sm[...,0]
    gx=np.abs(np.diff(sm,axis=1,prepend=sm[:,:1])); gy=np.abs(np.diff(sm,axis=0,prepend=sm[:1]))
    E=np.maximum(np.hypot(gx[...,0],.6*np.hypot(gx[...,1],gx[...,2])),np.hypot(gy[...,0],.6*np.hypot(gy[...,1],gy[...,2])))
    fine=np.abs(lab[...,0]-g(lab[...,0],.006*W)); tex=g(fine,.012*W)
    pm=cv2.resize(mask,(W,H),interpolation=cv2.INTER_AREA) if mask is not None else np.zeros((H,W),np.float32)
    top=max(2,int(.05*H)); Lt=np.percentile(L[:top],75); med=np.median(L)
    if Lt<.35*med: return None
    floor=.5*Lt; vis=np.zeros((H,W),np.uint8); q=deque(); ref=np.zeros((H,W),np.float32)
    for y in range(top):
        for x in range(W):
            if tex[y,x]<2.2 and L[y,x]>.62*Lt and pm[y,x]<.5: vis[y,x]=1; ref[y,x]=L[y,x]; q.append((y,x))
    if len(q)<.12*top*W: return None
    while q:
        y,x=q.popleft(); r=ref[y,x]
        for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)):
            a,b=y+dy,x+dx
            if 0<=a<H and 0<=b<W and not vis[a,b] and E[a,b]<6 and tex[a,b]<3.2 and L[a,b]>max(floor,.72*r) and pm[a,b]<.5:
                vis[a,b]=1; ref[a,b]=max(.985*r,min(L[a,b],1.03*r+.4)); q.append((a,b))
    m=vis.astype(np.float32); cum=np.cumsum(np.maximum(m,pm>.5),0)/np.arange(1,H+1)[:,None]; m*=sst(.15,.35,g(cum.astype(np.float32),.01*W))
    # cielo partido por postes o ramas finas: zonas lisas del mismo color a un salto corto
    cand=((E<6)&(tex<4)&(pm<.5)&(L>floor)).astype(np.uint8); n,lb=cv2.connectedComponents(cand,connectivity=4); jr=max(2,int(.055*W)); kj=np.ones((2*jr+1,)*2,np.uint8)
    for _ in range(4):
        c2=g(m,.12*W); mdl=g(sm*m[...,None],.12*W)/np.maximum(c2,1e-3)[...,None]; dd=np.sqrt(((sm-mdl)**2*[1,.5,.5]).sum(-1)); near=cv2.dilate(m,kj)>.5
        add=((dd<10)&(cand>0)&near&(m<.5)); 
        # crece dentro de la zona parecida
        k3=np.ones((3,3),np.uint8); ok=((dd<15)&(cand>0)).astype(np.uint8); z=add.astype(np.uint8)
        for _ in range(int(.12*W)): z=cv2.dilate(z,k3)&ok
        if z.sum()<3: break
        m=np.maximum(m,z.astype(np.float32))
    # nubes y claros: zonas lisas por encima del horizonte, rodeadas de cielo o pegadas arriba
    f=m.mean(1); y0h=np.nonzero(f>.3*max(f[:max(2,H//8)].mean(),.05))[0]; y0h=y0h.max() if len(y0h) else 0
    n,lb,st,_=cv2.connectedComponentsWithStats((m<.5).astype(np.uint8),connectivity=4)
    for i in range(1,n):
        x0,yt,ww,hh,ar=st[i]
        if ar>8 and yt+hh<.8*y0h and pm[lb==i].mean()<.2 and tex[lb==i].mean()<2.2 and L[lb==i].mean()>.3*Lt: m[lb==i]=1
    # color del cielo en cada zona y recorte fino por parecido (postes, ramas y tejados salen nítidos)
    sg=.045*W; den=g(m,sg); den2=g(m,.18*W); loc=g(sm*m[...,None],sg)/np.maximum(den,1e-4)[...,None]; loc2=g(sm*m[...,None],.18*W)/np.maximum(den2,1e-4)[...,None]
    f=sst(.02,.12,den)[...,None]; loc=loc*f+loc2*(1-f)
    r=max(1,int(.035*W)); reach=g(cv2.dilate(m,np.ones((2*r+1,)*2,np.uint8)),.01*W); up=lambda a:cv2.resize(a.astype(np.float32),(w,h),interpolation=cv2.INTER_LINEAR)
    F=g(rgb2lab(img),.0008*w);     f=m.mean(1); t=f[:max(2,H//8)].mean()
    if t<.1 or (m.mean()<.1 and Lt<.6*med): return None
    yh=np.nonzero(f>.3*t)[0].max(); yh=max(yh,int(.18*H))
    # luna, sol y estrellas: lo claro, compacto y de borde nítido rodeado de cielo no se pinta
    L0=lab[...,0]; Lw=loc2[...,0]; dif=L0-Lw; sk=cv2.dilate(m,np.ones((2*jr+1,)*2,np.uint8))>.5; k3=np.ones((3,3),np.uint8); k5=np.ones((5,5),np.uint8); yy,xx=np.mgrid[0:H,0:W]
    G0=np.hypot(cv2.Sobel(L0,cv2.CV_32F,1,0),cv2.Sobel(L0,cv2.CV_32F,0,1))/8; ob=np.zeros((H,W),np.float32); bs=ob.copy()
    for th in (45,30,20,13,9):                       # de lo más claro a lo menos: así el resplandor de la luna no se cuenta como luna
        on=(dif>np.maximum(th,.15*Lw))&sk&(pm<.5)&(cv2.dilate(ob,k3)<.5); on[yh+1:]=0
        n,lb,st,ce=cv2.connectedComponentsWithStats(on.astype(np.uint8),connectivity=4)
        for i in range(1,n):
            ar=int(st[i,4])
            if ar>.10*H*W: continue
            c=lb==i; cx,cy=ce[i]; mu2=float(((xx[c]-cx)**2+(yy[c]-cy)**2).sum())+ar/6.; Q=ar*ar/(2*np.pi*mu2); cv=np.cov(np.stack([xx[c],yy[c]]).astype(np.float64)) if ar>2 else np.eye(2); ev=np.linalg.eigvalsh(cv+np.eye(2)/12.); asp=float(np.sqrt(ev[1]/ev[0])); c1=cv2.dilate(c.astype(np.uint8),k3)>0; ring=(cv2.dilate(c.astype(np.uint8),k5)>0)&~c1; edge=c1&~(cv2.erode(c.astype(np.uint8),k3)>0)
            top=float(np.percentile(L0[c],80)); out=float(np.median(L0[ring])) if ring.any() else top; d=top-out; sky=float(((m>.5)|(cv2.dilate(m,k5)>.5))[ring].mean()) if ring.any() else 0; sh=float(np.percentile(G0[edge],60))/max(d,1)
            big=ar>.006*H*W; tiny=ar<12
            ok=sky>.7 and out>.55*Lw[c].mean() and ((big and Q>.88 and d>11 and sh>.16) or (not big and not tiny and Q>.30 and asp<3.2 and d>15 and sh>.20) or (tiny and asp<2.6 and d>14))
            if ok: ob[c]=1; rr=float(np.sqrt(((xx[c]-cx)**2+(yy[c]-cy)**2).max()))*1.25+2.5; bs=np.maximum(bs,((np.hypot(xx-cx,yy-cy)<rr)&(L0>.55*Lw)).astype(np.float32))
            if ar>20: ob_info.append((th,ar,round(Q,2),round(d),round(sky,2),round(sh,2),round(asp,1),ok))
    m=np.maximum(m,bs); mo=m*(1-bs)*(1-cv2.dilate(ob,k3)); den=g(mo,sg); den2=g(mo,.18*W); l1=g(sm*mo[...,None],sg)/np.maximum(den,1e-4)[...,None]; l2=g(sm*mo[...,None],.18*W)/np.maximum(den2,1e-4)[...,None]; f=sst(.02,.12,den)[...,None]; loc=l1*f+l2*(1-f); Lc=up(loc); dif=L0-loc[...,0]
    mu=up(np.maximum(cv2.erode(m,np.ones((3,3),np.uint8)),g(bs,.7))); rt=F[...,0]/np.maximum(Lc[...,0],4)
    dist=np.sqrt((F[...,0]-Lc[...,0])**2+.5*((F[...,1]-Lc[...,1])**2+(F[...,2]-Lc[...,2])**2))
    a=np.maximum(mu*sst(.45,.68,rt),sst(24,13,dist)*sst(.6,.8,rt)*up(reach))
    # recorte fino: contraste con el cielo partido por el contraste de la propia luna (medido ancho, para que no caiga en el borde)
    D=up(cv2.dilate(dif*ob,np.ones((9,9),np.uint8))); oh=up(np.minimum(g(cv2.dilate(ob,k3),.8)*1.6,1))*sst(.34,.66,(rgb2lab(img)[...,0]-Lc[...,0])/np.maximum(D,8.))
    return np.clip(g(a,.0009*w),0,1),(yh+.5)/H,m.mean(),np.clip(oh,0,1),Lc[...,0]
SK={'rosa':([0,.35,.6,1],[(226,100,118),(221,105,122),(196,116,128),(150,124,140)]),
 'arco':([0,.15,.3,.42,.55,.68,.82,1],[(253,130,130),(250,138,108),(230,150,66),(192,154,66),(128,156,82),(94,152,98),(82,142,134),(74,134,162)]),
 'petroleo':([0,.16,.32,.48,.64,.8,1],[(250,206,150),(244,150,112),(218,98,92),(150,104,110),(84,128,130),(40,112,120),(24,82,100)]),
 'violeta':([0,.16,.32,.48,.64,.8,1],[(255,184,132),(250,132,132),(222,92,146),(166,84,166),(112,84,170),(70,78,156),(44,62,122)]),
 'brasa':([0,.18,.36,.54,.72,.86,1],[(255,216,116),(252,166,66),(236,104,54),(200,60,64),(142,44,72),(104,42,74),(72,38,66)]),
 'esmeralda':([0,.18,.36,.54,.72,.86,1],[(252,226,138),(206,210,104),(130,188,98),(66,160,108),(34,130,116),(28,104,116),(30,78,102)]),
 'termico':([0,.14,.28,.42,.56,.7,.85,1],[(128,226,214),(170,222,140),(222,218,84),(252,182,62),(242,116,50),(206,66,62),(142,54,98),(84,54,116)]),
 'pastel':([0,.2,.4,.6,.8,1],[(255,176,180),(255,202,160),(244,230,176),(184,220,186),(156,204,220),(172,170,216)])}
def print_grain(w,h,ref=1543,seed=5):
    """papel con relieve: ruido algo alargado en horizontal con realce de arriba abajo (medido: x1 .45, y1 .2, y2 -.25)"""
    r=np.random.default_rng(seed); rh=int(round(h*ref/w)); a=r.standard_normal((rh,ref)).astype(np.float32)
    f=cv2.GaussianBlur(a,(0,0),sigmaX=.85,sigmaY=.62); b=cv2.GaussianBlur(a,(0,0),sigmaX=1.5,sigmaY=1.25); n=f-.95*b
    lo=cv2.GaussianBlur(r.standard_normal((rh,ref)).astype(np.float32),(0,0),5); n=n/n.std()+.18*lo/lo.std(); n/=n.std()
    return cv2.resize(n,(w,h),interpolation=cv2.INTER_LINEAR if w>=ref else cv2.INTER_AREA)
IH2=[0,30,60,90,120,160,200,240,270,300,330,360]; IO2=[16,34,58,84,122,150,205,226,240,330,366,376]
def ink(s,near):
    lab=rgb2lab(s); C=np.hypot(lab[...,1],lab[...,2]); H=np.mod(np.degrees(np.arctan2(lab[...,2],lab[...,1])),360); L=lab[...,0]
    d=np.mod(interp(H,IH2,IO2)-H+540,360)-180; Hn=np.radians(H+.85*d); cm=interp(L,CL,[4,6,10,24,36,54,68,76,72,55,22]); Cn=cm*np.tanh(C*2.2/np.maximum(cm,1e-3))*(1-.5*sst(255,280,H)*(1-sst(290,318,H)))
    neu=np.clip(1-C/14,0,1); a=Cn*np.cos(Hn); b=Cn*np.sin(Hn)
    # casi gris: cerca del cielo se vuelve azul petróleo (montes, edificios lejanos); lejos, oliva y tierra
    mid=sst(12,30,L)*(1-sst(58,82,L)); cool=near*mid
    a+=neu*(interp(L,PL,[1.5,4,4,3,1])*(1-cool)-11*cool); b+=neu*(interp(L,PL,[3,10,16,24,16])*(1-cool)-12*cool)
    return np.dstack([L,a,b]).astype(np.float32)
def imp3(img,mask=None,sky='rosa',motion=.065,sharp=1.,blur=1.,grain=True,dbg=None):
    h,w=img.shape[:2]; lin=prep(img,.99,.80,1.65); pk=g(lin,.0012*w); yp=pk@W3
    R=sky2(img,mask) if sky else None
    if dbg is not None: dbg['R']=R
    # luces pequeñas
    r=odd(.03*w); k=np.ones((r,r),np.uint8); op=cv2.dilate(cv2.erode(yp,k),k); th=np.maximum(yp-op,0)
    pkv=(np.maximum(th-.18,0)*sst(.3,.6,yp)*sst(2.2,4.2,yp/(op+.04))).astype(np.float32)
    if R is not None: pkv=pkv*(1-R[0])*(1-sst(.02,.3,g(R[0],.012*w)))
    x=lin; s=l2s(np.clip(x/(x+.62)*1.62,0,1))
    near=np.clip(g(R[0],.12*w)*2.2,0,1) if R is not None else np.full((h,w),.35,np.float32)
    lab=ink(s,near); Gs=s2l(lab2rgb(lab))
    if R is not None:
        ws,yh,_,ob,Ls_=R; Lp=rgb2lab(img)[...,0]                     # (igual que irá en la app)
        kk=np.ones((odd(.012*w),)*2,np.uint8); tn=np.maximum(Lp-cv2.dilate(cv2.erode(Lp,kk),kk),0); tb=g(tn,.02*w); near=g(ws,.012*w)
        yy=((np.arange(h)[:,None]+.5)/h*np.ones((h,w))).astype(np.float32)
        st=sst(7,20,tn-2.5*tb)*sst(.975,.995,near)*sst(yh,yh-.03,yy); ast=np.maximum(ob,st).astype(np.float32)
        far=1-sst(.01,.12,g(ast,.012*w)); wo=ws*far; loc=g(Lp*wo,.09*w)/np.maximum(g(wo,.09*w),1e-3)
        det=np.clip(g(Lp,.004*w)-loc,-20,20)*.62; det=np.where(det>0,det*far,det)
        xs,cs=SK[sky]; t=np.clip((yh-(np.arange(h)+.5)/h)/yh,0,1); cs=np.array(cs)/255.; gr=rgb2lab(np.stack([np.interp(t,xs,cs[:,i]) for i in range(3)],-1).astype(np.float32)[:,None])
        sl=np.dstack([gr[...,0]+det,gr[...,1]*np.ones_like(det),gr[...,2]*np.ones_like(det)]).astype(np.float32)
        lab=lab*(1-ws[...,None])+sl*ws[...,None]
    G=s2l(lab2rgb(lab))
    # tinta de las luces: ámbar; rojos y verdes vivos se quedan en su color
    hh,ss,vv=hsv(g(img,.004*w)); keep=sst(.35,.65,ss)*np.maximum(1-sst(18,32,np.minimum(hh,360-hh)),sst(85,110,hh)*(1-sst(165,185,hh)))
    own=pk/np.maximum(pk.max(-1,keepdims=True),1e-3); amb=np.array([1,.60,.17],np.float32); inkc=amb*(1-keep[...,None])+own*keep[...,None]
    E=(inkc*pkv[...,None]).astype(np.float32)
    # movimiento de cámara: caja horizontal en luz lineal, sin arrastrar al sujeto
    mv=odd(motion*w*blur); sp=g(mask,.001*w)*sharp if mask is not None else np.zeros((h,w),np.float32); keepw=1-sp
    G0=g(G,.0016*w); num=box(G0*keepw[...,None],mv,1); den=box(keepw,mv,1)
    wide=g(G0*keepw[...,None],.05*w)/np.maximum(g(keepw,.05*w),1e-3)[...,None]; den=den[...,None]
    M=np.where(den>.02,num/np.maximum(den,.02),wide); f=sst(.0,.25,den); M=wide*(1-f)+M*f
    M=.86*M+.14*G0                                   # un poco de la foto quieta: se reconoce la escena
    gn=min(7.,.03/max(float(pkv.mean()),1e-4)); Em=box(E,mv,1)*gn+E*.6; Em=g(Em,.0009*w)*(1-.9*sp)[...,None]
    M=M+Em; sub=g(Gs,.0011*w); o=M*(1-sp[...,None])+sub*sp[...,None]
    # halación: orla naranja-roja alrededor de lo muy claro
    ex=np.maximum((M-.55).max(-1),0)+1.2*Em.max(-1); ex=np.minimum(ex,1.5)*(1-(R[0] if R is not None else 0))
    ex=ex.astype(np.float32); o=o+(g(ex,.006*w)[...,None]*np.array([.55,.13,.02])+g(ex,.022*w)[...,None]*np.array([.22,.05,.012]))*(1-.7*sp)[...,None]
    if R is not None:                                # la luna y las estrellas: papel sin tinta, quietas y nítidas, con un halo suave
        a22=g(ast,.022*w); top=g(Lp*ast,.022*w)/np.maximum(a22,1e-3); rel=1+(np.clip(1-(top-g(Lp,.0009*w))/42.,.55,1.04)-1)*sst(.85,1.,ast)
        moon=np.array([1.,.93,.77],np.float32)*(rel[...,None]**2.2)*.93; hal=np.minimum(a22*.42+g(ast,.006*w)*.25,.5)
        k=(1-sp); o=o+(np.array([1.,.93,.77])-np.minimum(o,1))*(hal*(1-ast)*k)[...,None]; o=o+(moon-o)*(ast*k)[...,None]
    o=np.maximum(o,0); m=o.max(-1,keepdims=True); kn=.72; mm=np.where(m>kn,kn+(1-kn)*np.tanh((m-kn)/(1-kn)/1.6),m); o=o*(mm/np.maximum(m,1e-5)); o=o+(np.clip(m-1.1,0,1.4)*.32)*(np.array([1,.9,.6])-o)
    # registro de planchas: rojo y azul un pelo separados en vertical
    d=.0011*h; sh=lambda c,q: cv2.warpAffine(c,np.float32([[1,0,0],[0,1,q]]),(w,h),borderMode=cv2.BORDER_REPLICATE)
    o=o.astype(np.float32); o=np.dstack([sh(o[...,0],d),o[...,1],sh(o[...,2],-d)])
    r=l2s(np.clip(o,0,1)); bk=np.array([.105,.09,.085]); wh=np.array([.99,.945,.84]); r=(bk+(wh-bk)*r).astype(np.float32)
    if grain:
        n=print_grain(w,h); r=r+(n*interp(r.max(-1),[0,.1,.2,.4,.55,.75,.95,1],[9,12,13.5,13,10,7.5,5,3])/255)[...,None]
        rg=np.random.default_rng(9)
        for _ in range(int(26*h/w)):
            y,x=int(rg.integers(h)),int(rg.integers(w)); cv2.circle(r,(x,y),0 if rg.random()<.8 else 1,(.93,.9,.84),-1)
    return np.clip(r,0,1).astype(np.float32)
