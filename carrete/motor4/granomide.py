import cv2,numpy as np,sys
f=np.float32
def g(a,t=48):
    a=a.astype(f)/255; B=lambda s: cv2.GaussianBlur(a,(0,0),s) if s else a; y=lambda q:q@np.array([.114,.587,.299],f); b=[B(0)-B(1),B(1)-B(2),B(2)-B(4),B(4)-B(8)]; h,w=a.shape[:2]; o=[]
    Y=y(a)
    for i in range(0,h-t,t):
        for j in range(0,w-t,t):
            m=Y[i:i+t,j:j+t].mean()
            if .25<m<.75: o.append([m]+[y(q[i:i+t,j:j+t]).std()*100 for q in b]+[(q[i:i+t,j:j+t,2]-q[i:i+t,j:j+t,1]).std()*100 for q in b[:3]])
    o=np.array(o); e=o[:,4]; k=o[e<=np.percentile(e,6)]; return np.median(k,0).round(2),len(k)
if __name__=='__main__':
    for n in (13,17,18):
        for k in ('real','mia'): print(n,k,*g(cv2.imread(f'sal/ciega{n}_{k}.jpg')))
    # nitidez: energía de borde
    for n in (13,17,18):
        for k in ('real','mia'):
            a=cv2.cvtColor(cv2.imread(f'sal/ciega{n}_{k}.jpg'),cv2.COLOR_BGR2GRAY).astype(f); F=np.abs(np.fft.fft2((a-a.mean())*np.outer(np.hanning(a.shape[0]),np.hanning(a.shape[1]))))**2; fy=np.fft.fftfreq(a.shape[0])[:,None]; fx=np.fft.fftfreq(a.shape[1])[None]; r=np.hypot(fx,fy); print(n,k,'espectro dB',[round(10*np.log10(F[(r>=u)&(r<v)].mean()/F[(r>=.004)&(r<.01)].mean()),1) for u,v in ((.02,.04),(.05,.08),(.1,.14),(.18,.24),(.3,.4),(.4,.5))])
