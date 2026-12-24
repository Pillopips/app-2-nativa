# Del retrato a los cristales: la misma foto, cada vez más cerca. Son los MISMOS cristales con los que se hizo la foto, dibujados uno a uno.
import sys; from analogica import *; from escenas import escena
n,cam,fi,se,cx,cy=sys.argv[1],sys.argv[2],sys.argv[3],int(sys.argv[4]),float(sys.argv[5]),float(sys.argv[6]); cl=float(sys.argv[7]) if len(sys.argv)>7 else 0.
EV,fo,a,b=ESC[n]; d,l=escena(n,3600); l=tresdos(l); EV=ev100(R+n) or EV if '.' in n else EV; q=cercania(l,mediov(l),a,b); F=pelicula(fi); x,er,inf=dispara(luces(l)*f32(2.**mediov(l)),cam,EV,ISO[fi],q,se,foco=fo); um=36000/max(l.shape)
rng=np.random.default_rng(se+77); h,w=l.shape[:2]; X=expone(F,x,float(np.clip(er,-3,3.6)),um,suave=.45); bb=cv2.resize(G(rng.normal(size=(24,36,1)).astype(f32),3.),(w,h),interpolation=cv2.INTER_CUBIC); X=capas(F,X,um)+f32(.006)*(bb/max(float(np.abs(bb).max()),1e-6))[...,None]
E=emulsiones(F); D=negativo(F,x,float(np.clip(er,-3,3.6)),um,se); m=max(1,round(um/5)); p=um/m
MASC=np.array([.04,.33,.66],f32)
def neg(T): return np.clip(10**(-(np.maximum(T,0)@F.B.T.astype(f32)*np.array([.95,.85,.75],f32)+MASC)),0,1)**(1/2.2)
S=f'sal/mic_{n.split(".")[0]}_'; 
# negativo entero y copia
guarda(S+'negativo.jpg',cv2.resize(neg(np.dstack([D[...,c] for c in range(3)])@np.linalg.inv(F.B.T).astype(f32)),(1500,int(1500*h/w)),interpolation=cv2.INTER_AREA),90)
for mm in (2.4,.5,.12,.045):
    nx=int(round(mm*1000/p)); ny=int(round(nx*2/3)); z=max(1,int(round(1500/nx))); X0=int(cx*w*m-nx/2); Y0=int(cy*h*m-ny/2); T=[]
    for c in range(3): T.append(em.lupa(X[...,c],E[c],um,c,X0,Y0,nx,ny,z,F.gr,se))
    T=np.dstack(T); print(mm,'mm',T.shape,T.mean((0,1)),'z',z); guarda(S+f'{int(mm*1000)}.jpg',neg(T),92)
    if mm<.05:
        c=1; a=em.lupa(X[...,c],E[c],um,c,X0,Y0,nx,ny,z,F.gr,se,modo=1); a=a/max(float(np.percentile(a,99.9)),1e-6); print('todos',a.mean(),a.max()); y=np.clip(a,0,1)
        g=np.array([.80,.76,.68],f32); im=g*(1-.62*y[...,None])*(1-.05*G(np.random.default_rng(1).random(y.shape).astype(f32),3)[...,None]); guarda(S+'cristales.jpg',im,92)
        t=T[...,1]/max(float(np.percentile(T[...,1],99.5)),1e-6); im2=im*(1-np.clip(t,0,1)[...,None]*np.array([.05,.80,.25],f32)); guarda(S+'revelados.jpg',np.clip(im2,0,1),92)
