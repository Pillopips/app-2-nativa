# parejas de color: el mismo punto de la escena en la película (densidad) y en el digital (luz lineal)
import numpy as np,cv2
W=np.array([.2627,.678,.0593],np.float32)
def pares(n,verb=True):
    D=np.load(f'D{n}.npy'); L=np.load(f'dig{n}.npy'); s=.5
    d=cv2.resize(D,None,fx=s,fy=s,interpolation=cv2.INTER_AREA); l=cv2.resize(L,None,fx=s,fy=s,interpolation=cv2.INTER_AREA)
    def g8(x): lo,hi=np.percentile(x,(1,99)); return cv2.createCLAHE(3,(8,8)).apply((np.clip((x-lo)/(hi-lo),0,1)*255).astype(np.uint8))
    a=g8(cv2.GaussianBlur(d[...,1],(0,0),1)); b=g8(np.log10((l@W)+.003))
    sf=cv2.SIFT_create(12000,contrastThreshold=.02); ka,da=sf.detectAndCompute(a,None); kb,db=sf.detectAndCompute(b,None)
    m=cv2.BFMatcher().knnMatch(da,db,k=2); g=[x for x,y in m if x.distance<.8*y.distance]
    pa=np.float32([ka[x.queryIdx].pt for x in g]); pb=np.float32([kb[x.trainIdx].pt for x in g])
    H,ok=cv2.findHomography(pa,pb,cv2.RANSAC,25); ok=ok.ravel()>0
    if verb: print(n,'puntos',len(ka),len(kb),'parejas',len(g),'buenas',ok.sum())
    # digital llevado a la película y ajuste fino
    h,w=a.shape; b2=cv2.warpPerspective(b,np.linalg.inv(H),(w,h)); dis=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); dis.setFinestScale(1); dis.setPatchSize(12)
    f=dis.calc(a,b2,None); r=dis.calc(b2,a,None); yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
    rb=cv2.remap(r,xx+f[...,0],yy+f[...,1],cv2.INTER_LINEAR); err=np.hypot(*(np.moveaxis(f+rb,-1,0)))
    P=np.dstack([xx+f[...,0],yy+f[...,1],np.ones_like(xx)])@H.T.astype(np.float32); mx,my=P[...,0]/P[...,2],P[...,1]/P[...,2]
    lw=cv2.remap(l.astype(np.float32),mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR,borderValue=(-1,-1,-1))
    bw=cv2.remap(b,mx.astype(np.float32),my.astype(np.float32),cv2.INTER_LINEAR)
    # parecido local (correlación en ventana)
    A=a.astype(np.float32);B=bw.astype(np.float32);k=(0,0);G=lambda x:cv2.GaussianBlur(x,k,8)
    ma,mb=G(A),G(B); cc=(G(A*B)-ma*mb)/np.sqrt((G(A*A)-ma*ma+20)*(G(B*B)-mb*mb+20))
    good=(err<1.5)&(cc>.6)&(lw.min(-1)>=0)
    np.savez(f'mapa{n}.npz',mx=mx.astype(np.float32),my=my.astype(np.float32)); return d,lw,good,err,cc
if __name__=='__main__':
    for n in (13,17,18):
        d,lw,good,err,cc=pares(n); np.savez(f'par{n}.npz',d=d,l=lw,g=good); print('  parte útil %.2f'%good.mean())
        t=10**(1.5*np.clip((d-np.percentile(d,50,axis=(0,1)))/np.float32([.6,.75,.85])*.6,-3,2)); v=np.clip(t*.18,0,1)**(1/2.2)
        y=lw@W; l2=np.clip(lw*.18/np.exp(np.log(np.maximum(y,1e-4)).mean()),0,1)**(1/2.2); q=l2.copy(); q[~good]*=.25; h=640
        cv2.imwrite(f'v_par{n}.jpg',cv2.resize(np.hstack([v,l2,q])[...,::-1]*255,None,fx=h/v.shape[0],fy=h/v.shape[0],interpolation=cv2.INTER_AREA))
