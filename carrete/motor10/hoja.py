import os,sys; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['TAB']='/tmp/est31/aj.bin'
from ban import *
fs=sys.argv[2].split(','); F=[]
for n in sys.argv[3].split(','):
    l=L(n,900); r=[]
    for f in fs:
        a=digital(l,480) if f=='digital' else rev(l,f,n,480); a=cv2.resize(a,(round(a.shape[1]*300/a.shape[0]),300),interpolation=cv2.INTER_AREA)[...,::-1].copy(); cv2.putText(a,f,(6,20),0,.5,(255,255,255),1); r.append(a)
    F.append(np.hstack(r))
W=max(x.shape[1] for x in F); cv2.imwrite(sys.argv[1],np.vstack([np.pad(x,((0,3),(0,W-x.shape[1]),(0,0))) for x in F]),[1,88])
