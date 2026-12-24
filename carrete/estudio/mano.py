import numpy as np
from modelo import *; from escaner import carga
D=np.load('D13.npy'); L=np.load('dig13.npy'); H,W=D.shape[:2]; k=L.shape[1]/W; Hm=2179
A=[((470,560),(510,690)),((380,400),(420,510)),((450,120),(470,220))]; B=[((130,366),(140,466)),((60,486),(60,586)),((200,300),(215,400)),((450,616),(460,716)),((380,560),(390,660))]
P=[]
for (x,y),(u,v) in A: s=.13*W/640; P.append(((.84*W+x*s,.72*H+y*s),(.85*W+u*s,.74*Hm+v*s)))
for (x,y),(u,v) in B: sx,sy=.22*W/640,.75*H/800; P.append(((x*sx,y*sy),(u*sx,v*sy)))
q=lambda a,x,y,r=16: a[int(y)-r:int(y)+r,int(x)-r:int(x)+r].reshape(-1,3).mean(0)
d=np.array([q(D,*a) for a,_ in P]); l=np.array([q(L,b[0]*k,b[1]*k) for _,b in P]); np.savez('mano13.npz',d=d,l=l)
if __name__=='__main__':
    np.set_printoptions(precision=3,suppress=True); Q,sp,ev,fl=carga('mio.npz'); r=negativo(l,dict(Q,sp=sp+ev[13],fl=abs(fl[13])*.01))
    for n,a,b,c in zip(('azul1','azul2','calabaza','rojo1','rojo2','rojo3','rueda1','rueda2'),l,d,r-d): print(n,'luz',a,'real',b,'error',c)
