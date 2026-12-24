from ip14 import *; W=np.array([.2627,.678,.0593],f32)
c=np.concatenate([np.load('/home/claude/ext/EE513-Project-2/repro_data/calibration_parts/lens_shading_%s.npz'%k)['gain'] for k in ('top','bottom')],0).astype(f32)
r=rawpy.imread(P+'IMG_5488.DNG'); R=r.raw_image_visible; R[:]=np.clip((R.astype(f32)-528)*np.minimum(c,4)/4+528,0,65535).astype(R.dtype)      # sombreado del objetivo quitado (dividido entre 4 para que quepa)
o=r.postprocess(half_size=True,use_camera_wb=True,output_color=rawpy.ColorSpace.Rec2020,gamma=(1,1),no_auto_bright=True,output_bps=16,highlight_mode=rawpy.HighlightMode.Clip).astype(f32)/65535*4
a,g=heic('IMG_5489.HEIC',2016); S=1200; f=lambda x: cv2.resize(x,(900,S),interpolation=cv2.INTER_AREA); o,a,g=f(o),f(a),f(g); hl=lin(a)@P2R.T
u8=lambda x: cv2.createCLAHE(3,(8,8)).apply((np.clip(x/np.percentile(x,99.5),0,1)**.45*255).astype(np.uint8)); sf=cv2.SIFT_create(9000); ka,da=sf.detectAndCompute(u8(o@W),None); kb,db=sf.detectAndCompute(u8(hl@W),None); m=[x for x,y in cv2.BFMatcher().knnMatch(da,db,k=2) if x.distance<.75*y.distance]; H,ok=cv2.findHomography(np.float32([ka[x.queryIdx].pt for x in m]),np.float32([kb[x.trainIdx].pt for x in m]),cv2.RANSAC,3)
wp=lambda x: cv2.warpPerspective(x.astype(f32),np.linalg.inv(H),(900,S),borderValue=-1); hw,gw=wp(hl),wp(g); v=hw.min(-1)>=0; v[:40]=v[-40:]=False; v[:,:40]=v[:,-40:]=False; G=lambda x: cv2.GaussianBlur(x.astype(f32),(0,0),5)
y=np.log2(np.maximum(G(o@W),1e-5)); best=None
for hr in (0,1,2,3,4,6):
    x=np.log2(np.maximum(G(hw@W)*(1+hr*lin(np.clip(G(gw),0,1))),1e-5)); b=np.arange(-9,2,.5); i=np.digitize(x[v],b); med=np.array([np.median(y[v][i==k]) if (i==k).sum()>400 else np.nan for k in range(len(b)+1)]); e=np.nanmean([np.abs(y[v][i==k]-med[k]).mean() for k in range(len(b)+1) if not np.isnan(med[k])]); print('mapa x%d error %.3f'%(hr,e),'pend. media %.2f'%np.polyfit(x[v],y[v],1)[0]); 
    if hr==3: print(np.c_[np.r_[b[0]-.25,b+.25],med][~np.isnan(med)].round(2).tolist())
# color: ¿es más vivo el HEIC que la luz de verdad?
q=v&(y>-5); cr=lambda l: np.c_[np.log2(np.maximum(G(l[...,0]),1e-5)/np.maximum(G(l[...,1]),1e-5))[q],np.log2(np.maximum(G(l[...,2]),1e-5)/np.maximum(G(l[...,1]),1e-5))[q]]; A,B=cr(o),cr(hw); print('viveza: RAW = k·HEIC',[np.polyfit(B[:,i],A[:,i],1).round(2).tolist() for i in (0,1)])
sl=lambda x,y:(lambda c:(c[0,1]/c[0,0],c[1,1]/c[0,1],np.sign(c[0,1])*np.sqrt(c[1,1]/c[0,0]),c[0,1]/np.sqrt(c[0,0]*c[1,1])))(np.cov(x,y))
x=np.log2(np.maximum(G(hw@W),1e-5)); k=v&(y>-6.5)&(x>-7)&(y<-.3); print('contraste: directa, inversa, media, correlación',np.round(sl(x[k],y[k]),3))
for i in (0,1): print('color',i,np.round(sl(B[:,i],A[:,i]),3))
m=np.hypot(B[:,0],B[:,1])>.35; print('solo colores vivos',[np.round(sl(B[m,i],A[m,i]),3).tolist() for i in (0,1)], m.mean())
