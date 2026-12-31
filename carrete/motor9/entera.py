# entera y con sus cristales, a 3130 px: python3 entera.py fotos carretes [formato] [satd]
import os; os.environ['TAB']='/tmp/est31/pel2.bin'
import sys,time; from comun import *
os.makedirs('/tmp/est31/e',exist_ok=True); fmt=float(sys.argv[3]) if len(sys.argv)>3 else 36000.
M.pon_formato(fmt)
for n in sys.argv[1].split(','):
    l=luz(n,3600)
    for f in sys.argv[2].split(','):
        t=time.time(); a,i=revela(l,'reflex',f,float(EVS[n]),focal=35.,liso=0,polvo=1.,lado=3130,con=False,metros=300.); q='' if fmt>30000 else '_medio'; cv2.imwrite('/tmp/est31/e/%s_%s%s.jpg'%(n,f,q),a[...,::-1],[1,95]); print(n,f,a.shape,round(time.time()-t),'s',flush=True)
