import sys; from escaner3 import *; from ajuste2 import arma,informe
F=Film('gold200'); im=[]
for n in (13,17,18):
    z=np.load(f'g2_0.02_sin{n}.npz'); q,_,_=arma(z['v'],tuple(z['ns'])); H=Film('gold200'); H.A,H.K,H.B,H.sp=q['A'],q['K'],q['B'],q['sp']; e,f=float(z['e']),float(z['f'])
    D=np.load(f'D{n}.npy').astype(f32); l=np.load(f'dig{n}.npy'); F.cal=cal(F); H.cal=F.cal; H.d0=F.d0; H.x0=0.
    a,ev=copia(F,D); H.x0=0.; N=revela(H,(l+f32(f*.01))*f32(.18),ev=e/np.log10(2)); b,ev2=copia(H,N); print(n,ev,ev2)
    guarda(f't_real{n}.png',a); guarda(f't_mio{n}.png',b); old=cv2.imread(f'r_mio{n}.png')[...,::-1]/255.; R=lambda x:cv2.resize(x.astype(f32),(int(x.shape[1]*620/x.shape[0]),620),interpolation=cv2.INTER_AREA); im.append(np.hstack([R(a),R(b),R(old)]))
w=min(i.shape[1] for i in im[1:]); guarda('v_a.jpg',im[0]); guarda('v_b.jpg',np.hstack([im[1][:, :w],im[2][:, :w]]))
