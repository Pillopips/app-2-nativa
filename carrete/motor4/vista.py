import sys,time
from analogica import *
P=[x.split(',') for x in sys.argv[2:]]; o=[]
for p in P:
    n,cam,fi=p[:3]; se=int(p[3]) if len(p)>3 else 3; t=time.time(); d,a,i=toma(n,cam,fi,se,1500,1500,liso=True); print({k:v for k,v in i.items() if k not in('cristales','camara','pelicula')},'%.0fs'%(time.time()-t)); st(n+' '+cam+' '+fi,a); o.append(a)
hoja(o,3,sys.argv[1],520)
