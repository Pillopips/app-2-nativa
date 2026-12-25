from prol import *
L=proraw(4000); h,w=L.shape[:2]; o=[]; E=9.
def uno(cam,f,z):
    r=.686*35/f; a,b=int(h*r),int(w*r); y,x=int((h-a)*.60),int((w-b)*.62); c=cv2.resize(L[y:y+a,x:x+b],(1200,1800),interpolation=cv2.INTER_AREA if r>.45 else cv2.INTER_CUBIC); n,i=revela(c,cam,'portra400',E,focal=float(f),zoom=z,liso=1,polvo=0.,lado=1800); i.pop('q'); print(cam,f,'zoom' if z else '',{k:round(v,3) for k,v in i.items()},flush=True); return cv2.resize(n,(360,540),interpolation=cv2.INTER_AREA)
cv2.imwrite('/tmp/z2.jpg',np.vstack([np.hstack([uno('compacta',f,0) for f in (35,43,58,77,91,105)]),np.hstack([uno('reflex',f,1) for f in (35,43,58,85,110,135)]),np.hstack([uno('reflex',f,0) for f in (35,50,85,135)]+[np.zeros((540,720,3),np.uint8)])])[...,::-1],[1,88])
