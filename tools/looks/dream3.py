from fx import *
# Paletas de Dream: solo cambian los fríos, las sombras y el color de los halos; los tonos de piel (matiz 0-45) van igual en todas
HI2=[0,40,70,100,160,200,240,285,315,360]
PAL={
 'Original':dict(HO=DZO,TA=[-4,-6,10,14,8,5,2],TB=[-8,-16,-12,-8,8,18,10],hi=(1,.80,.58),fl=(.025,.030,.060),halo=(1,.36,.10)),
 'Petróleo':dict(HO=[8,16,24,150,158,168,176,190,346,368],TA=[-5,-10,-8,-10,-6,0,0],TB=[-2,-5,-4,-1,6,14,8],hi=(1,.84,.60),fl=(.022,.040,.045),halo=(1,.30,.08)),
 'Violeta':dict(HO=[8,16,24,262,262,256,254,272,322,368],TA=[2,8,18,22,18,10,4],TB=[-12,-22,-22,-18,-8,4,4],hi=(1,.78,.72),fl=(.040,.024,.066),halo=(1,.28,.34)),
 'Brasa':dict(HO=[8,16,24,30,20,8,-6,-14,-6,8],TA=[4,8,16,20,18,12,4],TB=[0,2,8,14,24,30,18],hi=(1,.76,.42),fl=(.048,.024,.022),halo=(1,.30,.04)),
 'Esmeralda':dict(HO=[8,16,30,120,134,146,152,166,350,368],TA=[-8,-14,-16,-18,-12,-4,-2],TB=[0,2,4,6,12,18,10],hi=(1,.88,.56),fl=(.024,.044,.032),halo=(1,.42,.08)),
}
def dream3(img,mask=None,sil=0.,sharp=0.,pal='Original',blur=1.,grain=True,ref=False):
    term=pal=='Térmico'; P=PAL['Petróleo' if term else pal]; blur=blur*(1.45 if ref==3 else 1.2 if ref==2 else 1); h,w=img.shape[:2]; lin=prep(img,.99,.62,1.75); D=None
    if sil>0 and mask is not None:
        mm=cv2.morphologyEx(mask,cv2.MORPH_CLOSE,np.ones((odd(.012*w),)*2,np.uint8)); mm=sst(.2,.6,mm)
        big=cv2.dilate(mm,np.ones((odd(.012*w),)*2,np.uint8)); q=1-big
        fill=np.zeros_like(lin); wt=np.zeros((h,w,1),np.float32)
        for sg in (.03,.08,.2):
            d=g(q,sg*w)[...,None]; f=g(lin*q[...,None],sg*w)/np.maximum(d,1e-3); k=(1-wt)*sst(.02,.2,d); fill+=f*k; wt+=k
        fill/=np.maximum(wt,1e-3); a=(big*sst(0,.6,sil))[...,None]; lin=(lin*(1-a)+fill*a).astype(np.float32)
        # cuerpo de densidad pareja y borde que se deshace (más hacia los pies)
        ys=np.nonzero(mm.max(1)>.5)[0]; y0,y1=(ys.min(),ys.max()) if len(ys) else (0,h); v=np.clip((np.arange(h)-y0)/max(y1-y0,1),0,1)[:,None].astype(np.float32)
        d1=g(mm,.007*w); d2=box(g(mm,.018*w),odd(.03*w),1); k=.35+.45*v*v; D=d1*(1-k)+d2*k; D=np.clip(D*1.08,0,1)
    y=lin@W3; light=lin*(np.clip((y-.1)/.9,0,1)**.8)[...,None]; src=((lin*(np.clip((y-.3)/.7,0,1)**1.5)[...,None])@W3).astype(np.float32)
    streak=g(box(light,odd(.14*w),1),.01*w); lv1=g(lin,.0068*w*blur); lv2=g(lin,.017*w*blur); lv3=.5*g(lin,.015*w*blur)+.5*g(lin,.03*w*blur)
    yl=np.clip(l2s(g(lin,.01*w)@W3),0,1); b=lv1+(lv2-lv1)*np.clip((yl-.12)/.18,0,1)[...,None]; b=b+(lv3-b)*np.clip((yl-.4)/.22,0,1)[...,None]; lk=1
    if sharp>0: sp=g(mask,.012*w)[...,None]*sharp; b=b+(.5*lin+.5*lv1-b)*sp; lk=1-.85*sp
    b=b+1.3*lk*streak; G={k:g(src,k*w) for k in (.1,.045,.028,.016,.008)}; hc=np.array(P['halo'])
    b=b+.6*lk*(1.6*G[.1][...,None]*hc+.55*np.dstack([G[.045],.75*G[.028],.45*G[.016]])+.15*G[.008][...,None]*np.array([1,.95,.9]))
    
    if ref and ref>1:                                   # aro rojo-magenta ancho y centro que no se lava
        b=b+lk*(.55*g(src,.03*w)[...,None]*np.array([1,.10,.12])+.35*g(src,.07*w)[...,None]*np.array([.9,.10,.30]))
    b=b.astype(np.float32); s=np.clip(l2s(np.clip(b/(b+.55)*1.55,0,1)),0,1)
    if ref and ref>1: k_=np.clip(s.max(-1),1e-3,1); s=s*((k_**1.18)/k_)[...,None]
    vv=s.max(-1); hh,ss,_=hsv(g(s,.008*w)); h0=hh; o_=pal=='Original'; d=np.mod(interp(hh,DZI if o_ else HI2,P['HO'])-hh+540,360)-180; hh=hh+.75*d if o_ else hh+.92*d
    neu=np.clip(1-ss/.09,0,1); ss=1-(1-np.clip(ss,0,1))**3.8
    if pal in('Petróleo','Esmeralda','Térmico'): ss=ss*(1-.9*sst(268,294,h0)*(1-sst(306,334,h0)))
    
    if term:
        warm=np.maximum(1-sst(60,85,h0),sst(300,325,h0)); vg=np.clip(.6*vv+.4*g(vv,.012*w),0,1); ht=interp(vg,[0,.42,.60,.74,.84,.93,1],[2,8,22,46,78,165,178])
        hh=np.where(warm>.5,ht,hh); ss=ss*(1-warm*sst(.72,1,vg)*.55)
    if ref and ref>1 and not term:
        warm=np.maximum(1-sst(60,85,h0),sst(300,325,h0)); vg=np.clip(.5*vv+.5*g(vv,.012*w),0,1); ht=interp(vg,[0,.45,.65,.80,.92,1],[352,366,378,396,410,418])
        hh=hh+(np.mod(ht-hh+540,360)-180)*warm*.8; ss=ss*(1-warm*sst(.82,1,vg)*.35)
    r=unhsv(hh,ss,vv); hi=(np.clip((vv-.52)/.48,0,1)*(.15 if term else .30 if ref and ref>1 else .8))[...,None]
    r=r*(1-hi)+np.array(P['hi'],np.float32)*vv[...,None]*hi; lab=rgb2lab(r); L=lab[...,0]; lab[...,1:]*=(1+.55*np.clip(L/12,0,1)*np.clip((80-L)/25,0,1))[...,None]
    X=[0,18,32,50,62,80,100]; lab[...,1]+=interp(L,X,P['TA'])*neu; lab[...,2]+=interp(L,X,P['TB'])*neu
    
    if ref==1: lab[...,1:]*=.88
    r=lab2rgb(lab); yy,xx=np.mgrid[0:h,0:w].astype(np.float32); q=np.hypot(((xx+.5)/w-.5)*2,((yy+.5)/h-.5)*2)/1.414; vg_=(1-.5*np.clip(q-.35,0,1)**1.6)[...,None]
    fl=np.array(P['fl'],np.float32)
    if ref: fl=fl*.45+np.array([.082,.074,.052],np.float32); r=r*vg_
    r=fl+(1-fl)*r
    if D is not None:
        wrap=g(r,.05*w); sh=np.minimum(fl*1.25+.012+.06*wrap,r); o=(D*min(1,sil)**.65*.97)[...,None]; r=l2s(s2l(r)*(1-o)+s2l(sh)*o)
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32); q=np.hypot(((xx+.5)/w-.5)*2,((yy+.5)/h-.5)*2)/1.414; r=r if ref else r*(1-.5*np.clip(q-.35,0,1)**1.6)[...,None]
    if grain: r=r+(noise(w,h,1100)*interp(np.clip(r@W3,0,1)*255,DG_V,[8,10,14,20,22,21,19,17,14,10] if ref else DG_S)/255)[...,None]
    return np.clip(r,0,1).astype(np.float32)
