"""Dream (0.39), estudiado sobre los 14 ejemplos del usuario: luz cálida + ambiente frío, cada uno con la escala de color medida en ellos,
sumados como luz. En la app: d2Light, d2Bright, d2Split y d2Color (StyleFX.metal) y StyleFX.sense."""
import numpy as np,cv2
from fx import s2l,l2s,g,interp,sst,W3
A=lambda *r: np.array(r,np.float32)
def Ls(y): y=np.maximum(y,0); return np.where(y>.008856,116*np.cbrt(y)-16,903.3*y).astype(np.float32)
def noise(w,h,ref=1000,s=.42,seed=3):
    r=np.random.default_rng(seed); rh=int(round(h*ref/w)); a=cv2.GaussianBlur(r.standard_normal((rh,ref)).astype(np.float32),(0,0),s); a/=a.std()
    return cv2.resize(a,(w,h),interpolation=cv2.INTER_LINEAR if w>=ref else cv2.INTER_AREA)
GV=[0,16,28,45,67,95,125,157,190,235]; GS=[4,6,10,14.5,17,17.5,17.5,15.5,13.5,10]
RL=[0,8,12.5,17.5,22.5,27.5,32.5,37.5,42.5,47.5,52.5,57.5,62.5,67.5,72.5,78,84,92]
WARM=A((26,24,21),(29,23,20),(44,28,26),(69,31,32),(91,35,36),(112,40,37),(134,45,39),(155,52,40),(178,59,43),(198,69,47),(213,85,48),(224,104,50),(229,128,56),(226,154,66),(218,182,84),(204,204,108),(176,216,150),(146,214,188))
COOL=A((26,24,21),(26,24,27),(34,31,45),(41,40,69),(47,50,92),(53,61,114),(59,74,134),(65,87,151),(71,101,166),(79,115,179),(88,130,189),(100,145,197),(116,159,204),(135,172,211),(157,184,217),(180,196,222),(200,208,228),(216,220,234))
P0=dict(warm=WARM,cool=COOL,blk=A(27,25,22),h1=A(1.,.20,.05),h2=A(1.,.09,.12),h3=A(1.,.09,.24),gr=1.08)
def par(blk,pts):
    """rampa a partir de unos pocos colores (claridad: RGB), interpolada en Lab"""
    k=sorted(pts); lab=np.array([cv2.cvtColor(np.float32([[np.array(pts[i])/255]]),cv2.COLOR_RGB2LAB)[0,0] for i in k]); b=cv2.cvtColor(np.float32([[np.array(blk)/255]]),cv2.COLOR_RGB2LAB)[0,0]
    X=[0]+k; Y=np.vstack([b,lab]); o=[(cv2.cvtColor(np.float32([[[max(l,b[0]) if l<k[0] else l,np.interp(l,X,Y[:,1]),np.interp(l,X,Y[:,2])]]]),cv2.COLOR_LAB2RGB)[0,0]*255) for l in RL]; o[0]=np.array(blk); return np.array(o,np.float32)
H=lambda a,b,c: dict(h1=A(*a),h2=A(*b),h3=A(*c))
PAL={
 'Original':P0,
 # familias de los ejemplos: 'Petróleo' = persona ante el mar, ventana, casa · 'Violeta' = cortina, coche, gasolinera · 'Brasa' = lobo, playa
 # 'Esmeralda' = cielo verde azulado de los faros · 'Térmico' = faros, tiovivo, columpios
 'Petróleo':dict(blk=A(25,29,25),warm=par((25,29,25),{12:(42,30,28),18:(65,36,37),26:(103,42,43),34:(141,49,45),42:(180,56,47),50:(204,80,56),58:(212,114,74),66:(222,146,78),74:(216,178,86),82:(196,205,122),91:(150,212,190)}),
    cool=par((25,29,25),{10:(26,29,33),18:(30,45,58),26:(34,64,88),34:(38,84,116),42:(50,104,140),50:(62,126,164),58:(82,148,178),66:(110,168,190),74:(144,190,204),84:(184,210,216)}),gr=1.05,**H((1.,.22,.05),(1.,.12,.10),(1.,.14,.22))),
 'Violeta':dict(blk=A(30,25,23),warm=par((30,25,23),{12:(48,27,26),18:(72,32,31),26:(110,36,36),34:(147,42,42),42:(181,54,48),50:(211,72,54),58:(230,98,70),66:(236,132,106),74:(243,166,130),82:(246,200,160),91:(244,226,214)}),
    cool=par((30,25,23),{10:(29,26,40),18:(38,40,80),26:(50,55,112),34:(70,72,141),42:(86,92,168),50:(104,112,188),58:(134,134,200),66:(168,152,210),74:(203,170,220),84:(230,198,228)}),gr=.92,**H((1.,.18,.08),(1.,.08,.20),(1.,.08,.34))),
 'Brasa':dict(blk=A(24,17,14),warm=par((24,17,14),{12:(46,25,21),18:(75,30,28),26:(109,38,31),34:(142,49,33),42:(170,66,36),50:(192,90,40),58:(206,118,52),66:(216,146,72),74:(226,172,96),82:(234,198,130),91:(240,222,178)}),
    cool=par((24,17,14),{10:(27,25,28),18:(38,40,50),26:(50,58,72),34:(62,78,94),42:(80,98,112),50:(104,118,126),58:(132,138,138),66:(162,156,146),74:(190,174,154),84:(214,196,170)}),gr=1.12,**H((1.,.26,.04),(1.,.16,.05),(1.,.14,.08))),
 'Esmeralda':dict(blk=A(20,22,16),warm=par((20,22,16),{12:(40,24,22),18:(76,28,31),26:(116,31,34),34:(153,36,31),42:(186,52,25),50:(206,80,24),58:(206,118,28),66:(196,154,34),74:(170,190,72),82:(140,206,140),91:(124,206,196)}),
    cool=par((20,22,16),{10:(23,28,26),18:(28,46,44),26:(34,66,64),34:(46,86,82),42:(62,106,100),50:(82,126,117),58:(104,147,136),66:(126,169,156),74:(150,190,176),84:(184,210,198)}),gr=1.1,**H((1.,.20,.04),(1.,.10,.08),(1.,.10,.14))),
 'Térmico':dict(blk=A(29,29,26),warm=par((29,29,26),{12:(46,29,30),18:(74,31,40),26:(112,34,44),34:(149,38,40),42:(184,51,33),50:(208,76,26),58:(216,108,32),64:(216,138,42),70:(204,172,58),76:(172,196,92),82:(136,206,150),91:(118,206,204)}),
    cool=par((29,29,26),{10:(30,28,36),18:(43,40,66),26:(56,56,96),34:(68,76,122),42:(82,96,146),50:(96,117,168),58:(114,140,184),66:(134,164,196),74:(160,188,208),84:(192,208,218)}),gr=1.12,**H((1.,.16,.05),(1.,.07,.12),(1.,.07,.24))),
}
def tab(L,T): t=s2l(T/255)-s2l(T[0]/255); return np.dstack([interp(L,RL,t[:,i]) for i in range(3)])
def dream12(img,P=P0,blur=1.,grain=1.,glow=1.,mask=None,sharp=0.,dbg=None):
    """Igual que irá en la app: 3 texturas de energía, 5 desenfoques y una pasada de color."""
    h,w=img.shape[:2]; lin=s2l(img)
    # --- análisis de la foto pequeña (CPU)
    sm=cv2.resize(lin,(192,int(192*h/w)),interpolation=cv2.INTER_AREA); k=1./max(np.quantile(sm@W3,.985),2e-2); sm=sm*k; sy=sm@W3
    m=(sy>np.quantile(sy,.15))&(sy<np.quantile(sy,.85)); c=np.log(np.median(sm[m],0)+1e-4); c-=c@A(.3,.5,.2); wb=np.exp(-.42*np.clip(c,-.9,.9)); wb/=wb@W3
    sm=sm*wb; md=np.median((sm[...,0]-sm[...,2])/np.maximum(sm.max(-1),1e-4)); t0=.10+.26*np.clip(md-.05,0,.5)
    # el ambiente no se hunde si hay luces muy fuertes: su cuarto más claro llega como poco a una claridad de 42
    smx=np.maximum(sm.max(-1),1e-4); sv=.6*(sm@W3)+.4*smx; so=np.maximum(sst(t0,t0+.50,(sm[...,0]-sm[...,2])/smx),.85*sst(.22,.75,(sm[...,0]-sm[...,1])/smx)); cv=sv[so<.5]
    lift=1. if cv.size<.08*sv.size else float(np.clip((.40/max(np.quantile(cv,.75),1e-3))**.62,1.,2.7))
    # --- energías
    lin=(lin*k*wb).astype(np.float32); r_,g_,b_=lin[...,0],lin[...,1],lin[...,2]; mx=np.maximum(lin.max(-1),1e-4); v=.6*(lin@W3)+.4*mx
    gr=sst(-.10,.25,(g_-r_)/mx)*sst(.10,.50,(g_-b_)/mx)
    om=np.maximum(sst(t0,t0+.50,(r_-b_)/mx),.85*sst(.22,.75,(r_-g_)/mx))*(1-.40*gr); v=v*(1-.55*gr); wh=np.clip(b_/np.maximum(r_,1e-4)-.25,0,.75)/.75
    sur=g(np.minimum(v,1.5),.05*w); pk=sst(1.5,3.7,v/(sur+.05))*sst(.45,.95,v); om=np.maximum(om,.85*pk)
    kc=1-om*(1-.70*np.clip(b_/np.maximum(r_,1e-4),0,1)*(1-pk)); e=v*(1+3.2*sst(.70,1.15,v)*(.25+.75*pk)); Ew=e*om; Ec=np.minimum(v*lift,1.3)*kc
    vi=np.clip((r_-g_)/mx,-.5,.5)*(1-om)
    X=np.dstack([np.sqrt(Ew),np.sqrt(Ec),Ew*wh,Ew]).astype(np.float32); Y=np.dstack([np.sqrt(Ew),np.sqrt(Ec),vi*Ec,(1-om)*Ec]).astype(np.float32); Z=np.dstack([Ew,np.minimum(Ec,1.)]).astype(np.float32)
    a=g(X,.0126*w*blur); b=g(Y,.0265*w*blur); n1,n2,n3=g(Z,.030*w),g(Z,.070*w),g(Z,.17*w)
    # --- color
    q0=a[...,0]+(b[...,0]-a[...,0])*sst(.25,1.3,b[...,0]); q1=a[...,1]+(b[...,1]-a[...,1])*sst(.30,.90,b[...,1]); lk=1.
    if sharp>0 and mask is not None:            # el sujeto, casi nítido y sin resplandor encima
        sp=g(mask,.004*w)*sharp; x0=g(X[...,:2],.0016*w); q0=q0+(x0[...,0]-q0)*sp; q1=q1+(x0[...,1]-q1)*sp; lk=1-.7*sp
    w0,c0=q0*q0,q1*q1; T=w0+glow*lk*(.15*n1[...,0]+.035*n2[...,0])
    Lw=P.get('off',60.)+P.get('sl',14.7)*np.log2(np.maximum(T,1e-4)); Lw=6*np.log1p(np.exp(np.clip(Lw/6,-30,30))); whb=a[...,2]/np.maximum(a[...,3],1e-3); Lw=np.minimum(Lw+P.get('wh',12.)*whb*sst(44,72,Lw),91)
    c0=c0*(1-.42*sst(.03,.40,T)-.45*sst(.40,1.6,T)); Lc=Ls(.40*np.power(np.maximum(c0,0),1.20))
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32); q=np.hypot((xx/w-.5)*2,(yy/h-.5)*2)/1.414; Lc=np.minimum(Lc,80)*(1-.34*np.clip(q-.20,0,1)**1.4)
    cool=tab(Lc,P['cool']); t=np.clip(b[...,2]/np.maximum(b[...,3],1e-3)*2.2,-.45,.6)[...,None]; ly=(cool@W3)[...,None]
    cool=np.maximum(cool+t*A(.55,-.20,.02)*ly*1.1,0); cool*=ly/np.maximum((cool@W3)[...,None],1e-5)
    air=.25+.75*sst(.02,.25,n1[...,1]); red=(glow*lk)[...,None]*((.05*n1[...,0])[...,None]*P['h1']+(.085*n2[...,0])[...,None]*P['h2']+(.22*n3[...,0]*air)[...,None]*P['h3']) if np.ndim(lk) else glow*((.05*n1[...,0])[...,None]*P['h1']+(.085*n2[...,0])[...,None]*P['h2']+(.22*n3[...,0]*air)[...,None]*P['h3'])
    out=(cool+tab(Lw,P['warm'])+red).astype(np.float32); p=out.max(-1,keepdims=True); kn=.50; out=np.where(p>kn,out*((kn+(1-kn)*np.tanh((p-kn)/(1-kn)/1.7))/np.maximum(p,1e-4)),out)
    s=l2s(out+s2l(P['blk']/255))
    if dbg is not None: dbg.update(lift=lift,Lw=Lw,Lc=Lc,wb=wb,om=om,t0=t0)
    ca=.0020; M=lambda k: np.float32([[1+k,0,-k*w/2],[0,1+k,-k*h/2]])
    s=np.dstack([cv2.warpAffine(s[...,0],M(ca),(w,h),borderMode=cv2.BORDER_REPLICATE),s[...,1],cv2.warpAffine(s[...,2],M(-ca),(w,h),borderMode=cv2.BORDER_REPLICATE)])
    if grain>0: s=s+(noise(w,h)*interp(np.clip(s@W3,0,1)*255,GV,GS)*grain*P['gr']/255)[...,None]
    return np.clip(s,0,1).astype(np.float32)
PAL['Térmico'].update(off=65.,sl=16.5,wh=14.)
