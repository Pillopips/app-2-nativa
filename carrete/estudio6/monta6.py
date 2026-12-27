import cv2,numpy as np,sys
# monta6.py foto película cams salida : foto entera + recorte de centro y esquina a tamaño real
nm,pel,cams,sal=sys.argv[1:5]; H=760; T=[]
for c in cams.split(','):
    a=cv2.imread('/tmp/f6/%s_%s_%s.jpg'%(nm,c,pel)); h,w=a.shape[:2]; s=cv2.resize(a,(int(w*H/h),H),interpolation=cv2.INTER_AREA); k=(H-6)//2; e=a[h-20-k:h-20,20:20+k]; cx,cy=(w//2,h//2) if len(sys.argv)<7 else (int(float(sys.argv[5])*w),int(float(sys.argv[6])*h)); m=a[cy-k//2:cy-k//2+k,cx-k//2:cx-k//2+k]; col=np.vstack([m,np.full((6,k,3),255,np.uint8),e]); b=np.hstack([s,np.full((H,6,3),255,np.uint8),col]); b=np.vstack([np.full((34,b.shape[1],3),255,np.uint8),b]); cv2.putText(b,c,(6,25),0,.9,(0,0,0),2); T.append(np.hstack([b,np.full((H+34,14,3),255,np.uint8)]))
W=max(t.shape[1] for t in T); T=[np.hstack([t,np.full((t.shape[0],W-t.shape[1],3),255,np.uint8)]) for t in T]; n=int(sys.argv[7]) if len(sys.argv)>7 else 4
while len(T)%n: T.append(np.full_like(T[0],255))
cv2.imwrite(sal,np.vstack([np.hstack(T[i:i+n]) for i in range(0,len(T),n)]),[1,90])
