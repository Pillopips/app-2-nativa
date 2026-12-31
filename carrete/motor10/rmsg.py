import os,sys; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['TAB']='/tmp/est31/aj.bin'
from ban import *; import time
deslin=lambda s: lin(s.astype(np.float64)/255)
for f in sys.argv[1].split(','):
    r=[]
    for cc in (-1.,-.5,-.1):
        t=time.time(); l=np.full((1200,1800,3),.18,f32); M.pon_formato(ctypes.c_float(36000*1800/3130)); a=revela(l,f,12.,'reflex',50.,liso=0,lado=1800,polvo=0.,comp=cc,cara=None); M.pon_formato(ctypes.c_float(36000.))
        q=deslin(a[250:950,400:1400]); Z=q@np.array([.2126,.7152,.0722]); Zi=np.where(Z>.6,.6-.4*np.log(np.maximum(1-(Z-.6)/.4,1e-3)),Z); D=-np.log10(np.maximum((Zi/.93)**(1/.8)/1.18,1e-4)); px=36000/3130; R=24/px; yy,xx=np.mgrid[-4:5,-4:5]; k=np.clip(R+.5-np.hypot(yy,xx),0,1); k/=k.sum(); d=-np.log10(np.maximum(cv2.filter2D(10**-D,-1,k),1e-5)); d=d-cv2.GaussianBlur(d,(0,0),40); r.append((round(D.mean(),2),round(d[50:-50,50:-50].std()*1000,1)))
    print(f,r,round(time.time()-t,1),'s',flush=True)
