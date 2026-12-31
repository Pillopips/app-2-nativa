import os,sys; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['LIB'],os.environ['TAB']='/tmp/lib08.so','/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'; sys.path.insert(0,'/home/claude/app-2-nativa/carrete/motor8'); from banco8 import *
F=[]
for s,ev in (('11494',9.),('11046',5.)):
    l=luz(s,1500)
    for f in ('recording2475','trix400'):
        o,t=revela_t(l,f,ev,'reflex',35.,liso=0,lado=1400,polvo=1.); k=hoja_luz(t,o,f); r=[o,negativo(t,f)]+[papel(t,o,f,q) for q in PB]+[hoja_foto(t,f,k)]; print(f,s,'tintes p2/50/98',np.percentile(des(t[...,1]),[2,50,98]).round(2),'k',k.round(2),'bordes',bordes(f,k).tolist()); F.append(np.hstack([cv2.resize(x,(480,320),interpolation=cv2.INTER_AREA)[...,::-1] for x in r]))
for f in ('ektachromep1600','scotch1000'): print(f,bordes(f,np.zeros(3)).tolist())
cv2.imwrite('/tmp/z6.jpg',np.vstack(F),[1,88])
