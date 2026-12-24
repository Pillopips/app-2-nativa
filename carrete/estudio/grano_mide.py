# grano real: variación en zonas lisas de la película, quitando el ruido de la cámara que la escaneó
import rawpy,glob,numpy as np,cv2
from film import B
from real import dens
F=np.load('flat.npy'); np.set_printoptions(precision=4,suppress=True)
def quads(f):
    a=rawpy.imread(f).raw_image_visible.astype(np.float32)-512; return a[0::2,0::2],a[0::2,1::2],a[1::2,0::2],a[1::2,1::2]
R=[]; ac=0; xc=[]; k=48; yy,xx=np.mgrid[0:k,0:k]/k-.5; A=np.c_[np.ones(k*k),xx.ravel(),yy.ravel(),(xx*yy).ravel(),(xx**2).ravel(),(yy**2).ravel()]; PI=A@np.linalg.pinv(A)
for n in (13,17,18):
    q=quads(glob.glob(B+f'film-scans/frame{n}/*green*')[0]); raw=np.load(f'neg{n}_raw.npy'); _,T=dens(n); D=-np.log10(np.maximum(T,1e-4)); h,w=D.shape[:2]
    for y in range(int(.05*h),int(.93*h)-k,k):
        for x in range(int(.05*w),int(.95*w)-k,k):
            P=D[y:y+k,x:x+k].reshape(-1,3); r=(P-PI@P).reshape(k,k,3).astype(np.float32); s=r.std((0,1)); lo=cv2.GaussianBlur(r,(0,0),6).std((0,1))
            if (lo/s).max()<.30:
                g1,g2=q[1][y:y+k,x:x+k],q[2][y:y+k,x:x+k]; R.append((n,y,x,*P.mean(0),*s,*raw[y:y+k,x:x+k].mean((0,1)),float((g1-g2).std()/np.sqrt(2)),float(.5*(g1+g2).mean())))
                ac=ac+np.abs(np.fft.fft2(r/s,axes=(0,1)))**2; xc.append(np.corrcoef(r.reshape(-1,3).T)[[0,0,1],[1,2,2]])
R=np.array(R); np.save('grano_real.npy',R); np.save('grano_esp.npy',ac); print('zonas lisas',len(R)); c=np.polyfit(R[:,-1],R[:,-2]**2,1); print('ruido cámara+medio píxel: var=%.3f·señal+%.1f'%tuple(c)); print('correlación RG RB GB',np.mean(xc,0))
for ch,nm in enumerate('RGB'):
    d,s,sig=R[:,3+ch],R[:,6+ch],R[:,9+ch]; sh=np.sqrt(np.maximum(c[0]*sig*(.5 if ch==1 else 1),0))/sig/2.303
    for a,b in ((0,.2),(.2,.4),(.4,.6),(.6,.8),(.8,1.1),(1.1,1.5)):
        q=(d>=a)&(d<b)
        if q.sum()>8: print(nm,(a,b),q.sum(),'sigma %.4f'%np.percentile(s[q],30),'cota ruido %.4f'%np.median(sh[q]))
fr=np.hypot(*np.meshgrid(np.fft.fftfreq(k),np.fft.fftfreq(k)))
for ch in range(3): print('espectro','RGB'[ch],[round(float(ac[...,ch][(fr>=a)&(fr<a+.05)].mean()/ac[...,ch].mean()),2) for a in np.arange(.05,.5,.05)])
# recortes 1:1 para ver el grano de verdad
