from prol import *; import glob
def f(n): return captura([x for x in glob.glob('capturas/*') if n in x][0])
T=[]
for nom,l,cam,film,E in (('proraw',proraw(),'reflex','portra400',12.1),('s2',f('70a2b0e9'),'compacta','portra400',5.),('s3',f('560efe03'),'compacta','portra400',5.),('s1',f('c1804c1d'),'reflex','cinestill800t',6.)):
    t=time.time(); a,i=revela(l,cam,film,E); i.pop('q'); print(nom,film,a.shape,'%.1f s'%(time.time()-t),i); cv2.imwrite('/tmp/g_%s.jpg'%nom,a[...,::-1],[1,93]); H,W=a.shape[:2]; y,x=int(H*.42),int(W*.42); T.append(np.hstack([cv2.resize(a,(560,840),interpolation=cv2.INTER_AREA),a[y:y+840,x:x+640]]))
cv2.imwrite('/tmp/gr.jpg',np.vstack([np.hstack(T[:2]),np.hstack(T[2:])])[...,::-1],[1,88])
