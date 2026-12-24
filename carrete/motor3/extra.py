from prueba3 import *
J=lambda f,a,q=88: cv2.imwrite('web/'+f,a,[cv2.IMWRITE_JPEG_QUALITY,q]); rs=lambda a,h: cv2.resize(a,(int(a.shape[1]*h/a.shape[0]),h),interpolation=cv2.INTER_AREA)
for n in (13,17,18):
    for k,f in (('real',f't_real{n}.png'),('nuevo',f't_mio{n}.png'),('antes',f'r_mio{n}.png')): J(f'par{n}-{k}.jpg',rs(cv2.imread(f),900 if n==13 else 1200))
for n,(x,y),(u,v) in ((13,(1700,1350),(1800,1500)),(17,(900,1700),(1000,1650))):
    a=cv2.imread(f't_real{n}.png'); b=cv2.imread(f't_mio{n}.png'); k=a.shape[1]/b.shape[1]; b=cv2.resize(b,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); J(f'gr{n}-real.jpg',a[y:y+420,x:x+620],92); J(f'gr{n}-nuevo.jpg',b[v:v+420,u:u+620],92)
E=[]
for f,l,c,nm in (('gold200',lee('m50.cr3',1200),.2,'m50'),('gold200',lee('g12.cr2',1200),.2,'g12')):
    e=mediov(l)+c; l=limpia(l); F=Film(f)
    for d in (-2,0,3): guarda(f'web/ev-{nm}{d}.jpg',una(F,l,e=e+d,limpio=True),86)
l=lee('m50.cr3',6000); e=mediov(l)+.2; l=cv2.resize(l,(4000,int(l.shape[0]*4000/l.shape[1])),interpolation=cv2.INTER_AREA); L=limpia(l); 
for f in INFO: a=una(Film(f),L,e=e,limpio=True); guarda(f'web/det-{f}.jpg',a[760:1240,1080:1780],90); E.append(a[760:1240,1080:1780])
hoja(E,4,'v_det.jpg',330)
l=lee('30d.cr2',3500); a=una(Film('cinestill800t'),l,.9); b=una(Film('gold200'),l,.9); h,w=a.shape[:2]; print(a.shape); s=slice(int(.08*h),int(.33*h)),slice(int(.22*w),int(.78*w)); guarda('web/halo-800t.jpg',a[s],90); guarda('web/halo-gold.jpg',b[s],90); hoja([a[s],b[s]],2,'v_h.jpg',600)
