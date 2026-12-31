import cv2,numpy as np,sys,os
def g383(a):
    h,w=a.shape[:2]; k=383/max(h,w); a=cv2.resize(a,(round(w*k),round(h*k)),interpolation=cv2.INTER_AREA); a=cv2.imdecode(cv2.imencode('.jpg',a,[1,85])[1],1)
    G=cv2.cvtColor((a/255.).astype(np.float32),cv2.COLOR_BGR2Lab)[...,0]; hp=G-.25*(np.roll(G,1,0)+np.roll(G,-1,0)+np.roll(G,1,1)+np.roll(G,-1,1)); v=[]; N=8; h,w=G.shape
    for j in range(N,h-2*N,N):
        for i in range(N,w-2*N,N):
            b=G[j:j+N,i:i+N].mean()
            if 30<b<80: v.append(np.sqrt((hp[j:j+N,i:i+N]**2).mean()))
    return np.percentile(v,10) if len(v)>10 else np.nan
if __name__=='__main__':
    for f in sys.argv[2].split(','): r=[g383(cv2.imread('e/%s_%s.png'%(n,f))) for n in sys.argv[1].split(',') if os.path.exists('e/%s_%s.png'%(n,f))]; print(f,np.round(r,2),'mediana',np.round(np.nanmedian(r),2))
