from iph import *
def jpg(n):
    a=cv2.imread('/tmp/libres/%s.png'%n)[...,::-1].astype(f32)/255; k=2000/max(a.shape[:2]); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); return np.ascontiguousarray(np.maximum(lin(a)@P2R.T,0),f32)
nit=lambda a: cv2.Laplacian(cv2.cvtColor(a,cv2.COLOR_RGB2GRAY).astype(f32),cv2.CV_32F).std()
o=[]
for n,l,E in [('ip12',luz_heic('ip12.heic',2000)[0],14.),('ip17',luz_heic('ip17.heic',2000)[0],14.)]+[(x,jpg(x),13.) for x in ('lago','acantilado','rio','venecia','puente','palmeras')]:
    f=[]
    for cam in ('compacta','reflex'):
        A=revela(l,cam,'gold200',E,liso=1,polvo=0.,lado=1500,con=False)[0]
        for m in (0.,20.,400.):
            B,i=revela(l,cam,'gold200',E,liso=1,polvo=0.,lado=1500,metros=m); print('%-11s %-8s metros %3d -> f/%.1f 1/%d foco %.1f m nitidez %.0f %%  caras %d'%(n,cam,m,i['N'],i['t'],i['foco'],100*nit(B)/nit(A),i['caras']),flush=True); f.append(B) if m<50 else 0
    H=330; o.append(np.hstack([cv2.resize(x,(int(x.shape[1]*H/x.shape[0]),H),interpolation=cv2.INTER_AREA) for x in f]))
W=max(x.shape[1] for x in o); cv2.imwrite('/tmp/pai.jpg',np.vstack([np.pad(x,((0,4),(0,W-x.shape[1]),(0,0))) for x in o])[...,::-1],[1,86])
