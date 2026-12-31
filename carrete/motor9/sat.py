from comun import *
D='/tmp/est31/p1/'
import sys
FI=sys.argv[1].split(',')
NN='luna muelle ciudad volcan lagorojo palmeras paris venecia canal laguna acantilado templo lago puente rocas escocia pagoda oscuro'.split()
for f in FI:
    c,c95,Lp,g=[],[],[],[[],[],[]]
    for n in NN:
        p=D+'%s_%s.png'%(n,f)
        if not os.path.exists(p): continue
        a=cv2.imread(p); a=lab(cv2.resize(a,(180,int(180*a.shape[0]/a.shape[1])),interpolation=cv2.INTER_AREA)[...,::-1]); C=np.hypot(a[...,1],a[...,2]); c.append(C.mean()); c95.append(np.percentile(C,95)); Lp.append(np.percentile(a[...,0],(2,50,98)))
        for k,(u,v) in enumerate(((0,33),(33,66),(66,101))):
            m=(C<14)&(a[...,0]>=u)&(a[...,0]<v)
            if m.sum()>300: g[k].append((np.median(a[...,1][m]),np.median(a[...,2][m])))
    print('%-17s color %.1f  c95 %.1f  luz %s  grises %s'%(f,np.median(c),np.median(c95),np.median(Lp,0).round(0),[np.median(q,0).round(1).tolist() if q else None for q in g]))
