# Pasa los objetivos trazados a tablas para el motor: lentes.bin (mismo formato que peliculas.bin)
import struct,sys
from analiza import *; import analiza as an
an.K=K=72; an.Q0=disco(K); NZ=25
PROG={}                                                # programa de exposición: ver camaras.py / motor.cpp
def reflejos(L,R,Rs=None):                              # dobles reflejos (paraxial): a qué altura y con qué tamaño cae cada uno, y cuánta luz lleva
    l=.548; S=[x for x in L.S]; n=[1.]; 
    for x in S: n.append(n[-1] if isinstance(x[0],str) else x[2](l))
    def sis(j,i):                                       # atraviesa hasta j, rebota, vuelve hasta i, rebota y sale
        M=np.eye(2); d=[x[1] for x in S]; c=[0 if isinstance(x[0],str) else x[0] for x in S]
        T=lambda t:np.array([[1,t],[0,1.]]); Rf=lambda c,a,b:np.array([[1,0],[-c*(b-a)/b,a/b]]); y_sto=None
        for k in range(j): M=T(d[k])@Rf(c[k],n[k],n[k+1])@M
        M=np.array([[1,0],[2*c[j],1.]])@M                # espejo (medido en el medio de la izquierda, luz de vuelta con eje invertido)
        for k in range(j-1,i,-1): M=Rf(-c[k],n[k+1],n[k])@T(d[k])@M
        M=np.array([[1,0],[-2*c[i],1.]])@T(d[i])@M
        for k in range(i+1,len(S)): M=Rf(c[k],n[k],n[k+1])@T(d[k-1])@M
        return T(L.zp)@M
    o=[]
    sup=[k for k in range(len(S)) if not isinstance(S[k][0],str)]
    for a in range(len(sup)):
        for b in range(a+1,len(sup)):
            i,j=sup[a],sup[b]; r=lambda k: R if min(n[k],n[k+1])<1.01 else ((n[k+1]-n[k])/(n[k+1]+n[k]))**2
            try: M=sis(j,i)
            except Exception: continue
            rp_=L.f/(2*L.N0); pos=M[0,1]/L.f; tam=abs(M[0,0])*rp_; o.append((pos,tam,r(i)*r(j),r(i)*r(j)*(rp_/max(tam,.15))**2,i,j))
    return sorted(o,key=lambda q:-q[3])
def exporta(sal,cams):
    S={}
    for id,(L,Ns,hojas,R,fab) in cams.items():
        rm=np.hypot(*L.tam)/2; TT=[]; EE=[]; ref=None
        for N in Ns:
            th,T=tabla(L,N,NZ,0.); mg=med(T[1,:,:,0],T[1,:,:,4]); mm=med(T[1,:,:,2],T[1,:,:,4])
            if N==Ns[min(2,len(Ns)-1)] or ref is None: ref=(mg.copy(),mm.copy())
            for c in range(3):                             # rayos que no llegan: se quedan donde caían en la última zona en que sí llegaban (peso 0)
                for k in range(K):
                    v=T[c,:,k,4]>0; 
                    if not v.any(): T[c,:,k]=0; continue
                    iv=np.where(v)[0]
                    for z in range(NZ):
                        if not v[z]: T[c,z,k,:4]=T[c,iv[np.argmin(abs(iv-z))],k,:4]+np.r_[mg[z]-mg[iv[np.argmin(abs(iv-z))]],0,mm[z]-mm[iv[np.argmin(abs(iv-z))]],0]
            TT.append(T)
            A=T[1,:,:,4].sum(-1); A=A/A[0]; dr=np.gradient(mg,th); E=A*np.cos(th)*np.sin(th)/np.maximum(mg*dr,1e-9); E[0]=1; E[1:]/=E[1]/1. if False else 1; EE.append(E)
        mg,mm=ref; mm=mm.copy(); mm[0]=0
        for i in range(len(Ns)):
            E=EE[i]; f2=L.f**2; E=E*f2; E[0]=E[1]+(E[1]-E[2])/3; EE[i]=np.maximum(E/E[0],1e-4)
            T=TT[i]; T[...,0]=(T[...,0]-mg[:,None])*1e3; T[...,1]*=1e3; T[...,2]-=mm[:,None]; w=T[...,4]; w/=np.maximum(w.sum(-1,keepdims=True),1e-9)
        pon=lambda k,v: S.__setitem__('L:'+id+'/'+k,np.asarray(v,np.float32).ravel()); g=reflejos(L,R)[:6]; velo=sum(q[2] for q in reflejos(L,R))
        ie=int(np.argmin(abs(mg-rm*.92))); q=TT[min(1,len(TT)-1)][1,ie]; sep=1.5*np.sqrt((q[:,4]*(q[:,0]**2+q[:,1]**2)).sum()-((q[:,4]*q[:,0]).sum())**2)/np.sqrt(K); pon('meta',[L.f,NZ,K,L.tam[0],L.tam[1],L.peli,hojas,fab[0],np.hypot(fab[0]+fab[1],sep)-fab[0],velo]); print('   muestreo en el borde %.1f µm'%sep); pon('N',Ns); pon('tan',np.tan(th)); pon('r',mg); pon('m',mm); pon('E',EE); pon('T',np.stack(TT)); pon('fan',[[q[0],q[1],q[2]*min(1,q[1]**2)**2] for q in g])
        print('%-10s f %.1f'%(id,L.f),'esquina (pasos)',[round(float(np.log2(np.interp(rm,mg,E))),1) for E in EE],'| reflejos (posición, radio mm, fuerza x1e6)',[(round(q[0],2),round(q[1],1),round(q[3]*1e6,1)) for q in g[:4]],'velo %.4f'%velo)
    with open(sal,'wb') as f:
        f.write(b'CRT1'+struct.pack('<i',len(S)))
        for k,v in S.items(): f.write(k.encode().ljust(40,b'\0')+struct.pack('<i',len(v))+v.astype('<f4').tobytes())
    print(len(S),'tablas',sum(len(v) for v in S.values())*4//1000,'kB')
def juego():
    o=camaras(); ab=lambda S,k:[(a,b,c,(sd*k if sd else sd),d) for a,b,c,sd,d in S]; f=1.357
    q=Lente('QuickSnap',[(a,b,c,sd,d) for (a,b,c,_,d),sd in zip(F3,(2.62,1.43,None,1.48,1.82))],10,32/23.47,peli=-110.*f)
    t2=Lente('T2',ab(c35(),1.05),3.5,35/37.7); pen=Lente('Pen EE',c35(),3.5,28/37.7,tam=(24.,18.)); G=lambda n0,mx:[n0]+[n for n in (4,5.6,8,11,16,22) if n>n0*1.12 and n<=mx]
    C=dict(quicksnap=(q,[10],0,.039,(10,26)),mju2=(o['mju'],G(2.89,11),3,.006,(3,3)),pen=(pen,G(3.5,22),4,.015,(4,4)),t2=(t2,G(3.5,16),6,.004,(3,2)),xa2=(o['xa2'],G(3.5,14),4,.010,(3,3)),l35af=(o['l35af'],G(2.8,17),4,.008,(3,3)),c35=(o['c35'],G(2.824,14),4,.015,(4,4)),gr1=(o['gr1'],G(2.86,22),7,.005,(2,2)),konica=(o['konica4'],[9.7],0,.039,(10,14)))
    for k,(L,Ns,*_) in C.items(): enfoca(L,Ns[0] if len(Ns)<3 else Ns[0],q1=.0)
    return C
if __name__=='__main__': exporta(sys.argv[1],juego())
