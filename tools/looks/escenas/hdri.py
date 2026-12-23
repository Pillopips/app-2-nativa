import re,base64,io,glob,os,numpy as np,cv2,OpenEXR,tempfile
def load(p):
    if p.endswith('.js'):
        s=open(p).read(); b=re.search(r'base64,([A-Za-z0-9+/=]+)',s); d=base64.b64decode(b.group(1))
        f=tempfile.NamedTemporaryFile(suffix='.exr',delete=False); f.write(d); f.close(); p=f.name
    with OpenEXR.File(p) as e:
        ch=e.channels(); k=list(ch.keys())
        a=ch[k[0]].pixels if len(k)==1 or ch[k[0]].pixels.ndim==3 else np.dstack([ch[c].pixels for c in 'RGB'])
    return np.maximum(np.nan_to_num(a[...,:3].astype(np.float32)),0)
def crop(eq,yaw,pitch,fov,w=900,h=1200):
    H,W=eq.shape[:2]; f=.5*h/np.tan(np.radians(fov)/2); x,y=np.meshgrid(np.arange(w)-w/2+.5,np.arange(h)-h/2+.5)
    d=np.dstack([x/f,-y/f,np.ones_like(x)]); d/=np.linalg.norm(d,axis=2,keepdims=True); p=np.radians(pitch); yw=np.radians(yaw)
    Y=d[...,1]*np.cos(p)+d[...,2]*np.sin(p); Z=-d[...,1]*np.sin(p)+d[...,2]*np.cos(p); X=d[...,0]
    lon=np.arctan2(X,Z)+yw; lat=np.arcsin(np.clip(Y,-1,1)); u=((lon/(2*np.pi)+.5)%1)*W-.5; v=(.5-lat/np.pi)*H-.5
    e=np.concatenate([eq,eq[:,:4]],1)
    return cv2.GaussianBlur(np.maximum(cv2.remap(np.minimum(e,60).astype(np.float32),(u%W).astype(np.float32),v.astype(np.float32),cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE),0),(0,0),1.2)
if __name__=='__main__':
    ims=[]
    for p in sorted(glob.glob('npm/p/package/hdri/*.js')):
        a=load(p); n=os.path.basename(p)[:-7]; y=a@np.array([.2126,.7152,.0722]); e=.18/np.exp(np.log(y+1e-3).mean()); t=np.clip(a*e,0,None); t=t/(t+.6)*1.3
        o=(np.clip(t,0,1)**(1/2.2)*255).astype(np.uint8)[...,::-1].copy(); o=cv2.resize(o,(560,280)); cv2.putText(o,f'{n} {a.shape[1]}x{a.shape[0]} max {a.max():.0f}',(6,18),0,.5,(255,255,255),1); ims.append(o)
    while len(ims)%3: ims.append(np.zeros_like(ims[0]))
    cv2.imwrite('hdris.jpg',np.vstack([np.hstack(ims[i:i+3]) for i in range(0,len(ims),3)]))
