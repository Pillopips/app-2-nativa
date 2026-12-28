import sys,cv2,numpy as np; S='/home/claude/est/pases/'
def cruza(ps,films,ids,H=230):
    o=[]
    for i in ids:
        f=[]
        for p in ps:
            for k in films:
                a=cv2.imread(S+('d_%s.png'%i if k=='d' else '%s/%s_%s.png'%(p,i,k)))
                if a is None: continue
                a=cv2.resize(a,(round(a.shape[1]*H/a.shape[0]),H),interpolation=cv2.INTER_AREA); 
                if a.shape[1]>1.2*H: c=(a.shape[1]-int(1.2*H))//2; a=a[:,c:c+int(1.2*H)].copy()
                cv2.putText(a,'%s %s'%(k[:9],p if k!='d' else ''),(3,12),0,.38,(0,0,0),3); cv2.putText(a,'%s %s'%(k[:9],p if k!='d' else ''),(3,12),0,.38,(255,255,255),1); f.append(np.pad(a,((0,3),(0,3),(0,0))))
        o.append(np.hstack(f))
    w=max(x.shape[1] for x in o); return np.vstack([np.pad(x,((0,0),(0,w-x.shape[1]),(0,0))) for x in o])
if __name__=='__main__': a=cruza(sys.argv[1].split(','),sys.argv[2].split(','),sys.argv[3].split(','),int(sys.argv[5]) if len(sys.argv)>5 else 230); print(a.shape); cv2.imwrite(sys.argv[4],a,[1,91])
