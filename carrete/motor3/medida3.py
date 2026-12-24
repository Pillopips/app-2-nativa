import numpy as np,cv2
from skimage.color import rgb2lab,deltaE_ciede2000
P={'nuevo':'t_mio{}.png','antes':'r_mio{}.png','digital':'n{}.png'}
T={k:[[],[]] for k in P}; grupos={}
for n in (13,17,18):
    real=cv2.imread(f't_real{n}.png')[...,::-1].astype(np.float32)/255; z=np.load(f'par{n}.npz'); m=np.load(f'mapa{n}.npz'); g=z['g']; h,w=g.shape; r=cv2.resize(real,(w,h),interpolation=cv2.INTER_AREA); li=np.load(f'lisas{n}.npz')['p']; L=z['l']; dh=np.load(f'dig{n}.npy').shape
    def trozos(a):
        k=12; H,W=h//k,w//k; q=lambda x,k,H,W:x[:H*k,:W*k].reshape(H,k,W,k,-1).mean((1,3)); G=q(g.astype(np.float32),k,H,W)[...,0]>.92; A=q(a,k,H,W)[G]; k2=36; B=q(a,k2,h//k2,w//k2)[li[:,0],li[:,1]]; return A,B
    Ra,Rb=trozos(r); la,lb=trozos(L); lr=np.r_[la,lb]; c=np.log2(np.maximum(lr,1e-4)); q=np.round(np.c_[(c[:,0]-c[:,1])*3,(c[:,2]-c[:,1])*3,c.mean(1)]).astype(int); _,inv,cnt=np.unique(q,axis=0,return_inverse=True,return_counts=True); W_=1/np.sqrt(cnt[inv.ravel()]); W_/=W_.sum()
    LR=rgb2lab(np.r_[Ra,Rb].reshape(-1,1,3))[:,0]
    r0=cv2.imread(f'r_real{n}.png')[...,::-1].astype(np.float32)/255; Lo=rgb2lab(np.r_[trozos(cv2.resize(r0,(w,h),interpolation=cv2.INTER_AREA))].reshape(-1,1,3))[:,0]; LRn=LR
    for k,f in P.items():
        LR=Lo if k=='antes' else LRn
        a=cv2.imread(f.format(n))[...,::-1].astype(np.float32)/255; a=cv2.resize(a,(dh[1]//2,dh[0]//2),interpolation=cv2.INTER_AREA); a=cv2.remap(a,m['mx'],m['my'],cv2.INTER_LINEAR); x=rgb2lab(np.r_[trozos(a)].reshape(-1,1,3))[:,0]
        d0=deltaE_ciede2000(LR,x)
        # igualar brillo, contraste y tinte general (lo que corrige cualquiera con dos deslizadores)
        A=np.c_[x[:,0],np.ones(len(x))]; s=np.sqrt(W_)[:,None]; y=x.copy(); y[:,0]=A@np.linalg.lstsq(A*s,LR[:,:1]*s,rcond=None)[0][:,0]; y[:,1:]+=np.average(LR[:,1:]-x[:,1:],axis=0,weights=W_); d1=deltaE_ciede2000(LR,y)
        T[k][0].append(np.average(d0,weights=W_)); T[k][1].append(np.average(d1,weights=W_))
        lch=LR; h_=np.degrees(np.arctan2(LR[:,2],LR[:,1]))%360; C=np.hypot(LR[:,1],LR[:,2])
        for nm,(a0,a1,c0) in {'rojos y rosas':(330,40,15),'naranjas y amarillos':(40,95,25),'verdes oliva':(95,160,10),'azules y cielo':(200,290,8),'morados':(290,330,15),'grises':(0,360,-8)}.items():
            o=(C<8) if nm=='grises' else (C>c0)&(((h_>=a0)&(h_<a1)) if a0<a1 else ((h_>=a0)|(h_<a1)))
            if o.sum()>5: grupos.setdefault(nm,{}).setdefault(k,[]).append((d0[o].sum(),o.sum()))
print('%-36s %s | media || igualando brillo y tinte'%('diferencia de color con la película real','barn  girasol gladiolo'))
for k,(a,b) in T.items(): print('%-36s'%k,' '.join('%5.1f'%x for x in a),'| %.1f ||'%np.mean(a),' '.join('%5.1f'%x for x in b),'| %.1f'%np.mean(b))
for nm,d in grupos.items(): print(nm,{k[:18]:round(sum(x for x,_ in v)/sum(c for _,c in v),1) for k,v in d.items()})
