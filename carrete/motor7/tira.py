# Un carrete entero en una hoja: python3 tira.py carrete pase salida [H]
import sys,cv2,numpy as np; from lista import ESC; S='/home/claude/est/pases/'
def tira(fi,ps,H=215,W=1960,ids=None):
    F=[];f=[];x=0
    for i,n,c,m,g in sorted(ESC,key=lambda e:['dia','contraluz','ocaso','noche','interior','gente'].index(e[2])):
        if ids and i not in ids: continue
        a=cv2.imread(S+('d_%s.png'%i if ps=='d' else '%s/%s_%s.png'%(ps,i,fi)))
        if a is None: continue
        a=cv2.resize(a,(round(a.shape[1]*H/a.shape[0]),H),interpolation=cv2.INTER_AREA); cv2.putText(a,i[1:],(3,H-5),0,.4,(0,0,0),3); cv2.putText(a,i[1:],(3,H-5),0,.4,(255,255,255),1); a=np.pad(a,((0,3),(0,3),(0,0)))
        if x+a.shape[1]>W: F.append(np.pad(np.hstack(f),((0,0),(0,W-x),(0,0)))); f=[];x=0
        f.append(a); x+=a.shape[1]
    F.append(np.pad(np.hstack(f),((0,0),(0,W-x),(0,0)))); return np.vstack(F)
if __name__=='__main__': h=tira(sys.argv[1],sys.argv[2],int(sys.argv[4]) if len(sys.argv)>4 else 215); cv2.imwrite(sys.argv[3],h,[1,90]); print(h.shape)
