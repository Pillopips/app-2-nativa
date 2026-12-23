# Dream e Impreso 70 con los sombreadores de la app y las mismas pasadas que StyleFX.swift (si allí se cambia una, cambiarla aquí).
# El cielo lo busca el SkyFinder.swift de verdad, compilado para Linux (cielo/compilar.sh).
from mtl import *
FX=Lib('StyleFX')
F="workW workH anchor lowKey strength sil hasMask m0 m1 m2 m3 offX offY outW outH srcW srcH pal yh skyOn ghostY0 ghostY1 hdrGain grainRef grainAmt vig ca kind dstW dstH blurAmt sharp ugAmt ugColor ugSh ugMid ugHi ugLod ugGain ugScale ugAmpL wbR wbG wbB warm0 lift hair sweep".split()
class U(C.Structure): _fields_=[(k,C.c_float) for k in F]
def uni(**k):
    d=dict(workW=1,workH=1,anchor=1,lowKey=1,strength=1,m0=1,m3=1,outW=1,outH=1,srcW=1,srcH=1,yh=.5,ghostY1=1,grainRef=1543,grainAmt=1,dstW=1,dstH=1,blurAmt=1,ugSh=1,ugMid=1,ugHi=1,ugGain=1,ugScale=1,ugAmpL=1,wbR=1,wbG=1,wbB=1,lift=1); d.update(k); u=U()
    for a,b in d.items(): setattr(u,a,float(b))
    return u
def s2l(x): x=np.maximum(x,0); return np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
def anchor(px,q,v): y=np.sort((s2l(np.clip(px[...,:3],0,1))@np.array([.2126,.7152,.0722])).ravel()); return v/max(y[min(len(y)-1,int(q*(len(y)-1)))],1e-3)
def box2(t,kw):
    d=Tex(w=t.w,h=t.h,c=t.c); FX('fxBoxRow',[t,d],t.h,1,[int_((kw|1)//2)]); e=Tex(w=t.w,h=t.h,c=t.c); FX('fxBoxCol',[d,e],t.w,1,[int_((kw|1)//2)]); return e
def afina(img,m0):             # la máscara del sujeto con el borde ajustado a la foto, como hace la app
    H,W=img.shape[:2]; k=min(1,1440/max(W,H)); ww,wh=round(W*k),round(H*k); ph=scale(rgba(img),ww,wh); m=Tex(cv2.resize(m0,(ww,wh)).astype(np.float32)); F=Tex(w=ww,h=wh); FX('maskFit',[m,ph,F],ww,wh)
    r=odd(.016*ww); c=Tex(w=ww,h=wh); FX('maskCoef',[box2(F,r),c],ww,wh); o=Tex(w=ww,h=wh,c=1); FX('maskFine',[box2(c,r),ph,m,blur(m,.008*ww,True),o],ww,wh); return o.a[...,0]
_n={}
def grain(pr):
    if pr in _n: return _n[pr]
    r=np.random.default_rng(5); n=2048; a=r.standard_normal((n,n)).astype(np.float32); G=lambda a,x,y: cv2.GaussianBlur(a,(0,0),sigmaX=x,sigmaY=y,borderType=cv2.BORDER_REFLECT_101)
    if pr=='print': a=G(a,.85,.62)-.95*G(a,1.5,1.25)
    elif pr=='dream2': a=G(a,.5,.5)
    else: a=G(a,.65,.65)
    a=(a-a.mean())/a.std(); _n[pr]=Tex(a,mips=True); return _n[pr]
def rgba(a): return Tex(np.dstack([a,np.ones(a.shape[:2],np.float32)]).astype(np.float32))
def sky(px,w,h,sub=None):
    px.astype(np.float32).tofile('/tmp/in.f32'); q=[] if sub is None else ['/tmp/sub.f32']
    if q: sub.astype(np.float32).tofile(q[0])
    r=subprocess.run([D+'/cielo',str(w),str(h),'/tmp/in.f32','/tmp/out.f32']+q,capture_output=True,text=True)
    if 'horizonte' not in r.stdout: return None
    o=np.fromfile('/tmp/out.f32',np.float32); n=w*h; return o[:4*n].reshape(h,w,4),o[4*n:5*n].reshape(h,w),float(r.stdout.split('horizonte')[1].split()[0]),o[5*n:].reshape(h,w,4),float(r.stdout.split('parecido')[1].split()[0])
def impreso(img,which='arco',strength=1.,mask=None,sharp=1.,noise=1.,blurAmt=1.,pal=0):
    H,W=img.shape[:2]; k=min(1,1440/max(W,H)); ww,wh=round(W*k),round(H*k); ak=min(1,256/W); aw,ah=max(8,round(W*ak)),max(8,round(H*ak)); fw=float(ww)
    pre=rgba(img); work=scale(pre,ww,wh); ana=scale(pre,aw,ah); s={'no':0,'rosa':1,'arco':2}[which]
    u=uni(workW=ww,workH=wh,dstW=W,dstH=H,outW=W,outH=H,srcW=W,srcH=H,strength=strength,hasMask=mask is not None,sharp=sharp if mask is not None else 0,grainAmt=noise,blurAmt=blurAmt,anchor=anchor(ana.a,.99,.80),lowKey=1.65,kind=1,hdrGain=.8,pal=pal+1 if s==2 else 0)
    T=lambda c=4,w=ww,h=wh: Tex(w=w,h=h,c=c); m=Tex(cv2.resize(mask,(ww,wh)).astype(np.float32)) if mask is not None else None
    loc=reach=moon=None
    if s:
        r=sky(ana.a,aw,ah,cv2.resize(mask,(aw,ah),interpolation=cv2.INTER_AREA) if mask is not None else None)
        if r: loc,reach,moon=Tex(r[0]),Tex(r[1]),Tex(r[3]); u.skyOn=1; u.yh=r[2]; u.hair=1-r[4] if m is not None and sharp>0 else 0
    go=None
    if u.hair>.01:             # la pared que se ve entre los pelos
        lk,wl,ed,o,go=T(),T(1),T(),T(1),T(1); FX('hairLike',[scale(pre,ww,wh),loc,m,blur(m,.035*fw),lk,wl,blur(m,.07*fw)],ww,wh,[u]); FX('hairEdge',[lk,blur(lk,.004*fw,True),ed],ww,wh); z=min(1,max(.3,float(np.sqrt((cv2.resize(mask,(aw,ah))>.5).mean()))/.35))
        q=[amax(amin(wl,odd(f*fw*z)),odd(f*fw*z)) for f in (.02,.06)]; FX('hairPut',[m,wl,q[0],q[1],blur(m,.010*fw,True),blur(ed,.014*fw,True),o,go,lk],ww,wh); m=o
    lin0=T(); FX('fxPrep',[work,lin0],ww,wh,[u]); sky0=T(); FX('impSky',[work,loc,reach,sky0,go],ww,wh,[u]); sky1=sky0; far=s022=s006=None
    if u.skyOn>.5:
        l,lo,hi=T(1),T(1),T(1); sm,fa=T(),T(); FX('impBright',[sky0,l],ww,wh); r=odd(.012*fw); lo=amin(l,r); hi=amax(lo,r); lo=T(1); FX('impSpeck',[l,hi,lo],ww,wh)
        FX('impMoon',[sky0,lo,blur(lo,.02*fw),blur(sky0,.012*fw),loc,moon,sm],ww,wh,[u]); sky1=sm; FX('impFar',[sky1,blur(sky1,.012*fw),fa],ww,wh); far=fa; s022=blur(sky1,.022*fw); s006=blur(sky1,.006*fw)
    skyS=blur(sky1,.0009*fw,True); s004=blur(sky1,.004*fw); s012=blur(skyS,.012*fw); s09=blur(far or sky1,.09*fw); s12=blur(sky1,.12*fw)
    S,G,E,cut,M=T(),T(),T(),T(),T(); FX('impInk',[lin0,skyS,s004,s09,s12,S,G,far],ww,wh,[u])
    pk=blur(lin0,.0012*fw,True); yp=T(1); FX('impPeakY',[pk,yp],ww,wh); r=odd(.03*fw); op=amax(amin(yp,r),r); FX('impLights',[pk,yp,op,blur(work,.004*fw),skyS,s012,E],ww,wh)
    avg=T(w=1,h=1); FX('fxMean',[scale(E,32,32),avg],1,1); mot={0:.04,1:.02,2:.065}[s]; mv=odd(mot*fw*blurAmt); u.sweep=.5*mot*blurAmt; Gs=blur(G,.0016*fw,True); FX('impCut',[Gs,m,cut],ww,wh,[u])
    def box(t,kw): d=T(t.c); FX('fxBoxRow',[t,d],wh,1,[int_((kw|1)//2)]); return d
    moved=box(cut,max(3,mv)); wide=blur(cut,.05*fw); litM=box(E,max(3,mv)); FX('impMove',[Gs,moved,wide,E,litM,avg,skyS,m,M],ww,wh,[u]); own=None
    if m is not None: c2=T(); FX('impOwn',[S,m,c2],ww,wh); own=blur(c2,.008*fw)
    h1,h2=blur(M,.006*fw),blur(M,.022*fw); J=T(); FX('impJoin',[M,S,h1,h2,m,J,own,skyS,s022,s006],ww,wh,[u]); P=T(); FX('impPaper',[J,P],ww,wh)
    dst=Tex(w=W,h=H); FX('fxFinal',[P,pre,grain('print'),dst,None,work,m,None],W,H,[u,flt(0.)]); return dst.a[...,:3]
W3=np.array([.2126,.7152,.0722])
def sst(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def sense(px):
    sm=s2l(np.clip(px[...,:3],0,1)).reshape(-1,3); q=lambda v,f: np.sort(v)[int(f*(len(v)-1))]; y=sm@W3; k=1/max(q(y,.985),2e-2); sm=sm*k; y=y*k
    m=(y>q(y,.15))&(y<q(y,.85)); m=m if m.sum()>8 else np.ones(len(y),bool); z=np.array([.3,.5,.2]); c=np.log(np.array([q(sm[m,i],.5) for i in range(3)])+1e-4); c-=c@z
    # si lo menos teñido de la foto es casi gris, lo dominante es el color de las cosas (una pared, un letrero), no de la luz: se corrige menos
    g=np.log(sm+1e-3); g-=(g@z)[:,None]; e=np.abs(g).max(-1); u=(y>.12)&(y<1.5); n=u&(e<=q(e[u],.12)) if u.sum()>8 else m; c2=np.log(np.array([q(sm[n,i],.5) for i in range(3)])+1e-4); c2-=c2@z
    if c[0]>0 and np.abs(c2).max()<np.abs(c).max(): c=c2
    wb=np.exp(-.42*np.clip(c,-.9,.9)); wb/=wb@W3; sm=sm*wb
    mx=np.maximum(sm.max(-1),1e-4); md=q((sm[:,0]-sm[:,2])/mx,.5); t0=.10+.26*np.clip(md-.05,0,.5); v=.6*(sm@W3)+.4*mx; so=np.maximum(sst(t0,t0+.5,(sm[:,0]-sm[:,2])/mx),.85*sst(.22,.75,(sm[:,0]-sm[:,1])/mx)); cv=v[so<.5]
    return k,wb,t0,1. if len(cv)<.08*len(v) else float(np.clip((.40/max(q(cv,.75),1e-3))**.62,1,2.7))
def dream(img,pal=0,strength=1.,mask=None,sharp=0.,sil=0.,noise=1.,blurAmt=1.,out=None):
    H,W=img.shape[:2]; k=min(1,1440/max(W,H)); ww,wh=round(W*k),round(H*k); ak=min(1,256/max(W,H)); aw,ah=max(8,round(W*ak)),max(8,round(H*ak)); fw=float(ww); T=lambda c=4,w=ww,h=wh: Tex(w=w,h=h,c=c)
    pre=rgba(img); work=scale(pre,ww,wh); ana=scale(pre,aw,ah); K,wb,t0,lift=sense(ana.a); m=Tex(cv2.resize(mask,(ww,wh)).astype(np.float32)) if mask is not None else None; bk=blurAmt
    u=uni(workW=ww,workH=wh,dstW=W,dstH=H,outW=W,outH=H,srcW=W,srcH=H,strength=strength,hasMask=m is not None,sharp=sharp if m is not None else 0,sil=sil if m is not None else 0,grainAmt=noise,blurAmt=bk,anchor=K,kind=2,hdrGain=1.1,pal=pal,grainRef=2000,ca=-.002,wbR=wb[0],wbG=wb[1],wbB=wb[2],warm0=t0,lift=lift)
    lin=T(); FX('d2Light',[work,lin],ww,wh,[u]); g1=g2=None
    if u.sil>0:
        sub=cv2.resize(mask,(aw,ah)); on=np.nonzero((sub>.5).any(1))[0]; u.ghostY0,u.ghostY1=(on[0]/ah,(on[-1]+1)/ah) if len(on) else (0,1)
        r=odd(.006*fw); q=amin(amax(m,r),r); gm=T(1); FX('ghostMask',[q,gm],ww,wh); big=amax(gm,r); cut=T(); FX('ghostCut',[lin,big,cut],ww,wh); fl=T(); FX('ghostFill',[lin,big,blur(cut,.03*fw),blur(cut,.08*fw),blur(cut,.2*fw),fl],ww,wh,[u]); lin=fl
        gs=min(1,max(.25,(u.ghostY1-u.ghostY0)/.55)); g1=blur(gm,.010*gs*fw,True); t=blur(gm,.030*gs*fw,True); g2=T(1); FX('fxBoxRow',[t,g2],wh,1,[int_(odd(.03*fw)//2)])
    br=T(); FX('d2Bright',[lin,br],ww,wh,[u]); X,Y,Z=T(),T(),T(); FX('d2Split',[lin,blur(br,.05*fw),X,Y,Z],ww,wh,[u])
    R=T(); FX('d2Color',[blur(X,.0085*fw*bk),blur(Y,.0190*fw*bk),blur(Z,.030*fw),blur(Z,.070*fw),blur(Z,.17*fw),blur(X,.0016*fw,True),m,R],ww,wh,[u])
    if u.sil>0: S=T(); FX('ghostPut',[R,blur(R,.05*fw),g1,g2,S,blur(gm,.13*gs*fw),blur(R,.17*fw)],ww,wh,[u]); R=S
    dst=Tex(w=W,h=H); FX('fxFinal',[R,pre,grain('dream2'),dst,None,work,m,None],W,H,[u,flt(0.)]); return dst.a[...,:3]
def lee(p): return cv2.imread(p)[...,::-1].astype(np.float32)/255
def guarda(p,ims,h=480):
    r=[cv2.resize(np.clip(i,0,1),(int(i.shape[1]*h/i.shape[0]),h),interpolation=cv2.INTER_AREA) for i in ims]; cv2.imwrite(p,(np.hstack(r)[...,::-1]*255+.5).astype(np.uint8))
if __name__=='__main__':       # python3 looks.py foto.jpg salida.jpg
    a=lee(sys.argv[1]); guarda(sys.argv[2],[a,dream(a),dream(a,blurAmt=0),dream(a,noise=0),impreso(a,'no'),impreso(a,'arco'),impreso(a,'rosa')])
