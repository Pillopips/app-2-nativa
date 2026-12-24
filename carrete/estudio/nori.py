import cv2,numpy as np
from scipy.optimize import least_squares
from scipy.interpolate import PchipInterpolator
P='/home/claude/ext/fotufilm-engine/docs/assets/readme/scan-%s-%s.jpg'
s2l=lambda x: np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
S={}
for s in ('kamo','dotonbori','miyajima'):
    a,b=[cv2.imread(P%(s,k))[...,::-1].astype(np.float32)/255 for k in ('raw','noritsu')]
    g=lambda x,c: cv2.createCLAHE(3,(8,8)).apply((np.clip(x,0,1)*255).astype(np.uint8))
    A=1-a[...,1]/a[...,1].max(); B=b[...,1]; sf=cv2.SIFT_create(6000,contrastThreshold=.01); ka,da=sf.detectAndCompute(g(A,0),None); kb,db=sf.detectAndCompute(g(B,0),None)
    m=[x for x,y in cv2.BFMatcher().knnMatch(da,db,k=2) if x.distance<.75*y.distance]; H,ok=cv2.findHomography(np.float32([ka[x.queryIdx].pt for x in m]),np.float32([kb[x.trainIdx].pt for x in m]),cv2.RANSAC,2)
    bw=cv2.warpPerspective(b,np.linalg.inv(H),(900,600),borderValue=(-1,-1,-1)); k=10; r=lambda x:x.reshape(60,k,90,k,3); D=-np.log10(np.maximum(s2l(a),1e-4))
    ok2=(r(bw).min((1,3)).min(-1)>=0)&(r(bw).std((1,3)).max(-1)<.05)&(r(D).std((1,3)).max(-1)<.12); S[s]=(r(D).mean((1,3))[ok2],r(bw).mean((1,3))[ok2]); print(s,len(m),int(ok.sum()),ok2.sum(),'dens',np.percentile(S[s][0],[1,50,99],axis=0).round(2).tolist())
K=np.linspace(-1.2,1.2,9)
def modelo(v,s,i):
    A=np.eye(3); A[[0,0,1,1,2,2],[1,2,0,2,0,1]]=v[:6]; A=A*np.r_[v[6],1,v[7]][:,None]; b=v[8+3*i:11+3*i]; y=np.cumsum(np.r_[v[17],np.exp(v[18:26])]); f=PchipInterpolator(K,y,extrapolate=True)
    return f(np.clip(S[s][0]@A.T+b,-1.2,1.2))
def res(v): return np.concatenate([((modelo(v,s,i)-S[s][1]).ravel()/np.sqrt(len(S[s][1]))) for i,s in enumerate(S)]+[.02*v[:6]])*30
v0=np.r_[[0]*6,1,1]; 
for s in S: v0=np.r_[v0,-np.median(S[s][0],0)]
v0=np.r_[v0,0,np.log(np.full(8,.12))]; q=least_squares(res,v0,loss='soft_l1',f_scale=1); v=q.x; np.set_printoptions(precision=3,suppress=True)
print('mezcla',v[:8]); y=np.cumsum(np.r_[v[17],np.exp(v[18:26])]); print('densidad',K,'\nsalida',y); 
for i,s in enumerate(S): print(s,'error medio (0-255)',np.abs(modelo(v,s,i)-S[s][1]).mean(0)*255)
np.savez('nori.npz',v=v,K=K,y=y)
