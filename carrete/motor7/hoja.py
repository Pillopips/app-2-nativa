# Hojas para mirar: python3 hoja.py carrete pase1[,pase2] salida [ids]  -> digital + pases, por escena
import sys,cv2,numpy as np; S='/home/claude/est/pases/'
from lista import ESC
def hoja(fi,ps,ids,W=1900,H=300):
    fila=[];x=0;R=[]
    for i,n,c,m,g in ESC:
        if ids and i not in ids and c not in ids: continue
        t=[]
        for q in ['d']+ps:
            a=cv2.imread(S+('d_%s.png'%i if q=='d' else '%s/%s_%s.png'%(q,i,fi))); 
            if a is None: continue
            a=cv2.resize(a,(round(a.shape[1]*H/a.shape[0]),H),interpolation=cv2.INTER_AREA); t.append(a)
        b=np.hstack(t); cv2.putText(b,i,(4,H-6),0,.5,(0,0,0),3); cv2.putText(b,i,(4,H-6),0,.5,(255,255,255),1); b=np.pad(b,((0,4),(0,10),(0,0)))
        if x+b.shape[1]>W and fila: R.append(np.hstack(fila)); fila=[];x=0
        fila.append(b); x+=b.shape[1]
    if fila: R.append(np.hstack(fila))
    w=max(r.shape[1] for r in R); return np.vstack([np.pad(r,((0,0),(0,w-r.shape[1]),(0,0))) for r in R])
if __name__=='__main__':
    fi,ps,sal=sys.argv[1:4]; ids=sys.argv[4].split(',') if len(sys.argv)>4 else None; h=hoja(fi,ps.split(','),ids); print(h.shape); cv2.imwrite(sal,h,[1,90])
