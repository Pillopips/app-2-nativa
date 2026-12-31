import os,sys,time; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['TAB']='/tmp/est31/aj.bin'
from ban import *
os.makedirs('/home/claude/g/e',exist_ok=True)
for n in sys.argv[1].split(','):
    l=L(n,3400); ca=caras(l)
    for q in sys.argv[2].split(','):
        f,m=(q.split(':')+['36000'])[:2]; s='/home/claude/g/e/%s_%s%s'%(n,f,'' if m=='36000' else '_medio')
        if os.path.exists(s+'.png') and len(sys.argv)<4: continue
        t=time.time(); a=digital(l,3130) if f=='digital' else rev(l,f,n,3130,liso=0,fmt=float(m),cara=ca); cv2.imwrite(s+'.png',a[...,::-1]); print(n,q,a.shape,round(time.time()-t,1),'s',flush=True)
