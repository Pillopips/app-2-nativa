import rawpy,glob,numpy as np,cv2,os
B='/home/claude/ext/g200/x/gold200-dataset-2026-10-14/'
def led(f,c):
    r=rawpy.imread(f); a=r.raw_image_visible.astype(np.float32)-512
    if c=='red': return a[0::2,0::2]
    if c=='blue': return a[1::2,1::2]
    return .5*(a[0::2,1::2]+a[1::2,0::2])
def flat():
    o=[]
    for c in ('red','green','blue'):
        a=led(glob.glob(B+f'clear-base/*{c}*')[0],c); s=cv2.resize(a,(351,234),interpolation=cv2.INTER_AREA); s=cv2.medianBlur(s,5); s=cv2.GaussianBlur(s,(0,0),6); o.append(cv2.resize(s,(a.shape[1],a.shape[0]),interpolation=cv2.INTER_CUBIC))
    return np.dstack(o)
if __name__=='__main__':
    F=flat(); print(F.shape,F.min((0,1)),F.max((0,1))); np.save('flat.npy',F.astype(np.float32))
    for n in (13,17,18):
        a=np.dstack([led(glob.glob(B+f'film-scans/frame{n}/*{c}*')[0],c) for c in ('red','green','blue')]); np.save(f'neg{n}_raw.npy',a)
        t=a/F; t/=np.percentile(t[::5,::5],99.7,axis=(0,1)); print(n,np.percentile(t[::5,::5],[.1,1,50,99,99.9],axis=(0,1)).round(4).tolist())
        v=np.clip(cv2.resize(t,None,fx=.4,fy=.4,interpolation=cv2.INTER_AREA),0,1)**(1/2.2); cv2.imwrite(f'v_neg{n}.jpg',v[...,::-1]*255)
    c=rawpy.imread(glob.glob(B+'clear-base/*green*')[0]).raw_image_visible[::8,::8].astype(float)
    r=np.hstack([cv2.resize(cv2.imread(f'v_neg{n}.jpg'),(900,600)) for n in (13,17,18)]); cv2.imwrite('v1.jpg',r)
    v=F/F.max((0,1)); cv2.imwrite('v_flat.jpg',cv2.resize(v,(900,600))*255)
    raw=np.dstack([led(glob.glob(B+f'clear-base/*{c}*')[0],c) for c in ('red','green','blue')]); cv2.imwrite('v_clear.jpg',np.clip(cv2.resize(raw/np.percentile(raw[::9,::9],99.5,axis=(0,1)),(900,600)),0,1)*255)
