from analogica import *; from ajuste2 import arma
F=pelicula('gold200'); f=f32
def cov(D,t=40):
    hp=D-G(D,6.); lo=G(D,2.5)-G(D,8.); h,w=D.shape[:2]; o=[]
    for i in range(0,h-t,t):
        for j in range(0,w-t,t): z=hp[i:i+t,j:j+t].reshape(-1,3); o.append((D[i:i+t,j:j+t].mean((0,1)),np.cov(z.T),lo[i:i+t,j:j+t].std()))
    e=np.array([x[2] for x in o]); m=np.array([x[0] for x in o]); C=np.array([x[1] for x in o]); g=m[:,1]; R=[]
    for a,b in ((.25,.5),(.5,.8),(.8,1.15)):
        k=(g>=a)&(g<b); 
        if k.sum()<30: continue
        q=np.percentile(e[k],8); s=k&(e<=q); c=np.median(C[s],0); d=np.sqrt(np.diag(c)); R.append((a,s.sum(),m[s].mean(0).round(2),(d*1000).round(1),(c/np.outer(d,d))[[0,0,1],[1,2,2]].round(2)))
    return R
for n in (13,17,18):
    print(n,'real'); [print('   ',*r) for r in cov(np.load(f'D{n}.npy').astype(f))]
rng=np.random.default_rng(1); 
for d in (.35,.65,.95):
    x=np.stack([np.full((400,400),np.interp(d*k,F.C[c],F.gx)) for c,k in enumerate((.85,1.,.9))],-1).astype(f); D=np.dstack([em.cultiva(x[...,c],e,11.,c,F.gr,3) for c,e in enumerate(emulsiones(F))])@F.B.T.astype(f); print('mia',D.mean((0,1)).round(2)); [print('   ',*r) for r in cov(D)]
print(F.B.round(3))
