from prol import *; import glob
o=[]
def jpg(n):
    a=cv2.imread('/tmp/libres/%s.png'%n)[...,::-1].astype(f32)/255; k=2000/max(a.shape[:2]); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); l=np.maximum(lin(a)@P2R.T,0); q=np.maximum((np.minimum(l,1)-.8)/.2,0); return np.ascontiguousarray(l+q**3*1.2*(l>.8),f32)
for n,l,E in [('ip12',luz_heic('ip12.heic',2000)[0],14.)]+[(x,jpg(x),11.) for x in ('skate','rio','venecia','lago','palmeras','tokio')]+[('proraw',proraw(2000),12.1)]+[(x,captura(glob.glob('capturas/*%s*'%x)[0]),5.) for x in ('70a2b0e9','c1804c1d','560efe03')]:
    print(n,end=' ',flush=True); a,i=revela(l,'compacta','portra400',E,liso=1,polvo=0.,lado=1500); print(l.max().round(3)); H=560; f=lambda x:cv2.resize(x,(int(x.shape[1]*H/x.shape[0]),H),interpolation=cv2.INTER_AREA); 
    if n[0] not in '75c' : o.append(f(a))
r=[];x=[]
for a in o:
    x.append(a)
    if sum(b.shape[1] for b in x)>1500: r.append(np.hstack(x)); x=[]
if x: r.append(np.hstack(x))
W=max(a.shape[1] for a in r); cv2.imwrite('/tmp/ci.jpg',np.vstack([np.pad(a,((0,4),(0,W-a.shape[1]),(0,0))) for a in r])[...,::-1],[1,88])
