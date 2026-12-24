from app2 import *; from skimage.color import rgb2lab
P='/home/claude/ext/fotufilm-engine/docs/assets/readme/scan-%s-%s.jpg'; s2l=lambda x: np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4); o=[]
for s,f in (('kamo','fuji400'),('dotonbori','portra400'),('miyajima','fuji400')):
    a,b=[cv2.imread(P%(s,k))[...,::-1].astype(f32)/255 for k in ('raw','noritsu')]; base=np.percentile(s2l(a).reshape(-1,3),99.8,axis=0); D=np.ascontiguousarray(np.maximum(-np.log10(np.maximum(s2l(a),1e-4)/base),0),f32); d=D.copy(); M.carrete_copia(p(D),D.shape[1],D.shape[0],f.encode(),ctypes.c_float(0)); n=np.clip(D,0,1)
    q=lambda x: rgb2lab(cv2.resize(np.clip(x[20:-20,20:-20],0,1),(300,200),interpolation=cv2.INTER_AREA)); A,B=q(b),q(n); C=lambda x:np.hypot(x[...,1],x[...,2]); print(s,f,'L real',np.percentile(A[...,0],[2,10,25,50,75,90,98]).round(0),'nuestra',np.percentile(B[...,0],[2,10,25,50,75,90,98]).round(0),'viveza %.0f/%.0f'%(C(A).mean(),C(B).mean()),'tinte',A[...,1:].mean((0,1)).round(1),B[...,1:].mean((0,1)).round(1)); o.append(np.hstack([cv2.resize(x,(700,467)) for x in (b,n)]))
cv2.imwrite('/tmp/lab.jpg',np.vstack(o)[...,::-1]*255,[1,88])
