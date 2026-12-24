import rawpy,tifffile,os
from escaner3 import *
R='/home/claude/est/rawtest/'; BR=np.array([[.8951,.2664,-.1614],[-.7502,1.7135,.0367],[.0389,-.0685,1.0296]]); R2X=colour.RGB_COLOURSPACES['ITU-R BT.2020'].matrix_RGB_to_XYZ; X2R=np.linalg.inv(R2X); D65=np.array([.95046,1,1.08906])
def xyzw(k):
    from pelis import ilum,CMF
    e=ilum(k); w=e@CMF; return w/w[1]
def cambia(l,de,a): # la misma escena, vista por una película equilibrada para otra luz
    k=(BR@xyzw(de))/(BR@xyzw(a)); M=X2R@np.linalg.inv(BR)@np.diag(k)@BR@R2X; return np.maximum(l@M.T.astype(f32),0)
def lee(f,lado=3000,wb='sol'):
    p=R+f
    if 'ip15' in f or f.startswith('s24'):
        t=tifffile.TiffFile(p); pg=max((q for q in ([t.pages[0]]+list(t.pages[0].pages or [])) if len(q.shape)==3),key=lambda q:q.shape[0]*q.shape[1]); a=pg.asarray().astype(f32); a/=65535 if a.max()>4096 else a.max(); tg=t.pages[0].tags
        c=np.array(tg['ColorMatrix2'].value,float); c=(c[0::2]/c[1::2]).reshape(3,3); n=np.array(tg['AsShotNeutral'].value,float); n=n[0::2]/n[1::2] if len(n)==6 else n; M=np.linalg.inv(c); w=M@n; w/=w[1]
        dst=D65 if wb=='foto' else D65; src=w if wb=='foto' else xyzw(5500); a=np.maximum(a@M.T.astype(f32),0); ad=np.linalg.inv(BR)@np.diag((BR@dst)/(BR@src))@BR; l=np.maximum(a@(X2R@ad).T.astype(f32),0); T=colour.temperature.xy_to_CCT(w[:2]/w.sum(),'McCamy 1992'); print(f,a.shape,'luz de la foto %d K'%T,'neutro',n.round(2))
    else:
        r=rawpy.imread(p); dw=list(r.daylight_whitebalance); cw=list(r.camera_whitebalance); dw[3]=dw[3] or dw[1]; cw[3]=cw[3] or cw[1]; print(f,'wb foto R/B %.2f sol %.2f'%(cw[0]/cw[2],dw[0]/dw[2]))
        l=r.postprocess(half_size=max(r.sizes.width,r.sizes.height)>=lado*1.9,user_wb=dw if wb=='sol' else cw,output_color=rawpy.ColorSpace.Rec2020,gamma=(1,1),no_auto_bright=True,output_bps=16,highlight_mode=rawpy.HighlightMode.Blend).astype(f32)/65535
    k=lado/max(l.shape); return cv2.resize(l,None,fx=k,fy=k,interpolation=cv2.INTER_AREA) if k<1 else l
def mediov(l):                                             # fotómetro de cámara: medio de la escena, con más peso en el centro
    y=cv2.resize(l,(120,80),interpolation=cv2.INTER_AREA)@W; yy,xx=np.mgrid[-1:1:80j,-1:1:120j]; w=.35+np.exp(-(xx**2+yy**2)*1.6); return float(np.log2(.18*.85/np.exp((np.log(np.maximum(y,3e-4))*w).sum()/w.sum())))
def dig(l,e): 
    x=np.maximum(l@colour.matrix_RGB_to_RGB('ITU-R BT.2020','sRGB',chromatic_adaptation_transform=None).T.astype(f32),0)*2**e; y=x*(1+x/6.25)/(1+x)*1.15; return np.clip(l2s(np.clip(y,0,1)),0,1)
def hoja(fs,cols,f,h=420):
    ims=[]
    for a in fs: ims.append(cv2.resize(a.astype(f32),(int(a.shape[1]*h/a.shape[0]),h),interpolation=cv2.INTER_AREA))
    filas=[]; 
    for i in range(0,len(ims),cols): filas.append(np.hstack(ims[i:i+cols]))
    w=max(x.shape[1] for x in filas); guarda(f,np.vstack([np.pad(x,((0,6),(0,w-x.shape[1]),(0,0))) for x in filas]),88)
if __name__=='__main__':
    o=[]
    for f in sorted(os.listdir(R)):
        try: l=lee(f,1500,'foto'); print('   ',l.shape,'ev',round(mediov(l),2)); o.append(dig(l,mediov(l)))
        except Exception as e: print(f,'ERROR',str(e)[:150])
    hoja(o,5,'v_o.jpg',330)
