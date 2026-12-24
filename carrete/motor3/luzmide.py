# Medir en los negativos reales: halo (cuánta luz del vecino brillante llega a lo oscuro, por capa y distancia) y nitidez
import numpy as np,cv2
from scipy.optimize import nnls,least_squares
from ajuste2 import *
f32=np.float32; np.set_printoptions(precision=4,suppress=True,linewidth=170)
a=(13,17,18); u=ajusta(a,.02,.1,.03); np.savez('g2.npz',v=u,ns=a); q,ev,fl=arma(u,a); print('ev',ev,'velo',fl,'sp',q['sp'],'\nA',q['A'],'\nK',q['K'],'\nB',q['B'])
G=lambda x,s: cv2.GaussianBlur(x,(0,0),s,borderType=cv2.BORDER_REFLECT_101)
Bi=np.linalg.inv(q['B']); xs=np.linspace(-4,3.5,1501)
def aluz(D):                                   # densidad real -> luz que recibió cada capa (deshaciendo tintes e influencia entre capas)
    d=D@Bi.T; x=np.stack([np.interp(d[...,c],curva(np.repeat(xs[:,None],3,1))[:,c]+1e-7*np.arange(len(xs)),xs) for c in range(3)],-1); x0=x.copy()
    for _ in range(4): D0=curva(x0); x0=x-(D0*q['K'].sum(1)-D0@q['K'].T)
    return 10**x0
R=[]
for n in a:
    z=np.load(f'par{n}.npz'); d,l,g=z['d'].astype(float),z['l'],z['g']; k=4; h,w=g.shape; mapa=np.load(f'mapa{n}.npz'); um=36000*.94/(2*max(np.load(f'D{n}.npy').shape))*2   # micras por píxel de par
    L=np.load(f'dig{n}.npy'); E=np.maximum(rp(L)@q['A'].T,0).astype(f32); umd=36000/max(L.shape)
    cap=[E]+[G(E,s/umd) for s in (60,160,420)]+[G(E,1500/umd)]; fr=[cv2.remap(cv2.resize(c,(L.shape[1]//2,L.shape[0]//2),interpolation=cv2.INTER_AREA),mapa['mx'],mapa['my'],cv2.INTER_LINEAR) for c in cap]
    H=aluz(d)/10**(q['sp']+ev[n]); ok=g&(l.min(-1)>0)&(l.max(-1)<.97); osc=ok&(fr[0][...,1]<.35*fr[3][...,1])       # lo oscuro junto a lo claro
    print(n,'puntos',osc.sum())
    for c in range(3):
        y=H[...,c][osc]; X=np.stack([f[...,c][osc] for f in fr]+[np.ones(osc.sum())*.01],1); wt=1/np.maximum(X[:,0]+.004,1e-3); co,_=nnls(X*wt[:,None],np.clip(y,0,5)*wt); print('  capa','RGB'[c],'directo %.3f | 60µ %.4f 160µ %.4f 420µ %.4f 1500µ %.4f | velo %.3f'%tuple(co))
