import numpy as np
from scipy.optimize import least_squares
R=np.load('grano_real.npy'); np.set_printoptions(precision=4,suppress=True)
# por celdas (cuadro, canal, tramo de densidad): percentil bajo de sigma = zona de verdad lisa
P=[]
for ch in range(3):
    for n in (13,17,18):
        q0=R[:,0]==n; d,s,m=R[:,3+ch],R[:,6+ch],R[:,9+ch]
        for a in np.arange(0,1.6,.1):
            q=q0&(d>=a)&(d<a+.1)
            if q.sum()>=15: k=s[q]<=np.percentile(s[q],35); P.append((ch,n,d[q][k].mean(),s[q][k].mean(),m[q][k].mean()))
P=np.array(P); ch=P[:,0].astype(int)
def f(v): 
    g=np.maximum(v[1+ch]+v[4+ch]*P[:,2]+v[7+ch]*P[:,2]**2,0); return np.sqrt(g*1e-4+v[0]/P[:,4]/5.302)
r=least_squares(lambda v:np.log(f(v)/P[:,3]),[1,1,1,1,3,3,5,0,0,0],bounds=([0]*4+[0]*3+[-5]*3,[4]*4+[60]*3+[20]*3)); v=r.x
print('ruido cámara a=',v[0],'| var grano (1e-4) k0',v[1:4],'k1',v[4:7],'k2',v[7:10],'| error rel',np.std(r.fun))
for c in range(3):
    print('RGB'[c],'sigma grano a densidad .2 .5 .8 1.1:',[round(float(np.sqrt(max(v[1+c]+v[4+c]*d+v[7+c]*d*d,0))*.01),4) for d in (.2,.5,.8,1.1)])
E=np.load('grano_esp.npy'); k=48; fr=np.hypot(*np.meshgrid(np.fft.fftfreq(k),np.fft.fftfreq(k))); f0=np.arange(.04,.68,.04)
S=np.array([[E[...,c][(fr>=a)&(fr<a+.04)].mean()/E[...,c].mean() for a in f0] for c in range(3)]); 
for c in range(3):
    g=least_squares(lambda p: np.log(p[0]*np.exp(-(2*np.pi*(f0+.02)*p[1])**2)+p[2]*(1+((f0+.02)*2*np.pi*p[3])**2)**-1.5+p[4])-np.log(S[c]),[1,.8,4,2.,.4],bounds=([0,.2,0,.3,0],[20,3,30,8,1])).x; print('RGB'[c],'forma del grano',g, 'espectro',S[c].round(2))
np.save('grano_v.npy',v)
