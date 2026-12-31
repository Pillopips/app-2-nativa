import os,sys; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['TAB']='/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'
from ban import *
F=[]
for f in sys.argv[1].split(','):
    r=[]
    for cam,foc in (('desechable',30.),('compacta',24.),('reflex',48.)):
        for ev in (15.,12.,9.,6.):
            l=L('campo' if ev>10 else 'horizonte',700); a=revela(l,f,ev,cam,foc,liso=1,lado=420,polvo=0.,comp=0.,cara=None); q=cv2.cvtColor((a[...,::-1]/255.).astype(f32),cv2.COLOR_BGR2Lab)[...,0]; print('%-16s %-10s EV %2d  p2 %5.1f p50 %5.1f p98 %5.1f'%(f,cam,ev,*np.percentile(q,[2,50,98])),flush=True)
            a=cv2.resize(a,(300,200)) if a.shape[1]>a.shape[0] else cv2.resize(a,(133,200)); a=a[...,::-1].copy(); cv2.putText(a,'%s %s %d'%(f[:6],cam[:6],ev),(4,14),0,.4,(255,255,255),1); r.append(a)
    F.append(np.hstack(r))
W=max(x.shape[1] for x in F); cv2.imwrite('/tmp/z4.jpg',np.vstack([np.pad(x,((0,2),(0,W-x.shape[1]),(0,0))) for x in F]),[1,85])
