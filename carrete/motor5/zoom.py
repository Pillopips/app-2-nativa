from prol import *
L=proraw(4000); h,w=L.shape[:2]; o=[]; E=12.1
for cam,fs in (('compacta',(35,50,70,105)),('reflex',(35,50,85,135))):
    for f in fs:
        r=.686*35/f; a,b=int(h*r),int(w*r); y,x=int((h-a)*.60),int((w-b)*.62); c=cv2.resize(L[y:y+a,x:x+b],(1200,1800),interpolation=cv2.INTER_AREA if r>.45 else cv2.INTER_CUBIC); n,i=revela(c,cam,'gold200',E-3,focal=float(f),liso=1,polvo=0.,lado=1800); i.pop('q'); print(cam,f,{k:round(v,3) for k,v in i.items()}); o.append(cv2.resize(n,(400,600),interpolation=cv2.INTER_AREA))
cv2.imwrite('/tmp/z.jpg',np.vstack([np.hstack(o[:4]),np.hstack(o[4:])])[...,::-1],[1,88])
