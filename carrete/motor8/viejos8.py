# De la copia a los tintes, para los carretes de antes de la 0.6: un ajuste por película con 29 fotos. Sale V:<pelicula> (16 x 3). Prueba sin mirar la foto que se comprueba
from banco8 import *
FV='gold200 portra400 ultramax400 superia400 ektar100 cinestill800t trix400 hp5plus400 kodak800 fuji400'.split(); IDS=sorted(os.path.basename(f).split('.')[0] for f in glob.glob(FR+'*')); LZ={}
f16=lambda x: np.c_[np.ones(len(x)),x,x**2,x[:,:1]*x[:,1:2],x[:,1:2]*x[:,2:],x[:,:1]*x[:,2:],x**3,np.sqrt(x)]
S={}
for film in FV:
    X=[];Y=[];G=[];A=[]
    for n,i in enumerate(IDS):
        if i not in LZ: LZ[i]=(luz(i,420),ev(i))
        l,e=LZ[i]; a,t=revela_t(l,film,e,liso=1,polvo=0.,lado=420,comp=(0.,0.,-1.,0.,1.)[n%5]); g=lambda x: cv2.resize(x.astype(f32),(75,50) if x.shape[1]>x.shape[0] else (50,75),interpolation=cv2.INTER_AREA).reshape(-1,3); X.append(g(a)/255); Y.append(g(t)*2.5/255-.05); G.append(np.full(len(X[-1]),n)); A.append((a,t))
    X,Y,G=np.vstack(X),np.vstack(Y),np.concatenate(G); R=np.sqrt(len(X))*2e-3*np.eye(16); fit=lambda q: np.linalg.solve(f16(X[q]).T@f16(X[q])+R.T@R*.01,f16(X[q]).T@Y[q]); o=[];pp=[]
    for n,(a,t) in enumerate(A):
        W=fit(G!=n); d=np.clip(f16(a.reshape(-1,3).astype(float)/255)@W,0,2.6).reshape(a.shape); t2=np.uint8(np.clip((d+.05)/2.5,0,1)*255+.5); o.append(dE(negativo(t2,film),negativo(t,film)).mean()); q='kodak_portra' if film not in('trix400','hp5plus400') else 'ilford_normal'; pp.append(dE(papel(t2,a,film,q),papel(t,a,film,q)).mean())
    S['V:'+film]=fit(G>=0).ravel(); print('%-14s negativo media %.1f peor %.1f | en papel media %.1f peor %.1f'%(film,np.mean(o),max(o),np.mean(pp),max(pp)),flush=True)
deja(S,'/tmp/viejos.bin')
