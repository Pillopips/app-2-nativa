from comun import *
D='/tmp/est31/p1/'; FI='digital ektar100 kodachrome64 velvia50 ektachromee100 ektachromep1600 superia1600 kodak800'.split()
acc={}
for n in 'luna muelle lago venecia lagorojo paris laguna oscuro templo'.split():
    d=lab(cv2.imread(D+n+'_digital.png')[...,::-1]); h,w=d.shape[:2]; top=np.zeros((h,w),bool); top[:int(h*.45)]=1; C=np.hypot(d[...,1],d[...,2]); H=np.degrees(np.arctan2(d[...,2],d[...,1]))%360
    zonas=dict(rosa=((H>340)|(H<28))&(C>14),naranja=(H>=28)&(H<75)&(C>14),morado=(H>290)&(H<=340)&(C>10))
    for f in FI:
        p=D+'%s_%s.png'%(n,f)
        if not os.path.exists(p): continue
        a=cv2.imread(p); a=lab(cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA)[...,::-1])
        for z,m in zonas.items():
            m=m&top
            if m.sum()<1500: continue
            q=a[m]; c=np.hypot(q[:,1],q[:,2]); hh=np.degrees(np.arctan2(q[:,2].mean(),q[:,1].mean())); h0=np.degrees(np.arctan2(d[m][:,2].mean(),d[m][:,1].mean())); acc.setdefault((f,z),[]).append((q[:,0].mean()-d[m][:,0].mean(),np.hypot(q[:,1].mean(),q[:,2].mean())/np.hypot(d[m][:,1].mean(),d[m][:,2].mean()),(hh-h0+180)%360-180,(q[:,0]>94).mean()*100,q[:,0].mean()))
print('%-16s'%'carrete',' | '.join('%-34s'%z for z in('rosa: luz color giro quemado%','naranja','morado')))
for f in FI: print('%-16s'%f,' | '.join(('%+5.0f  x%.2f  %+4.0f  %4.1f  (L %.0f)'%tuple(np.mean(acc[(f,z)],0)) if (f,z) in acc else '-').ljust(34) for z in('rosa','naranja','morado')))
