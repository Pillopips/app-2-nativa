# granularidad RMS del grano simulado, con la misma vara que las hojas: densidad 1, círculo de 48 micras
import os; os.environ.setdefault('TAB','/tmp/est31/pel2.bin')
import sys; from comun import *
def deslin(s): s=s/255.; return np.where(s<=.04045,s/12.92,((s+.055)/1.055)**2.4)
def mide(f,comps=(-1.,-.6,-.2)):
    l=np.full((2048,3072,3),.18,f32); r=[]
    for cc in comps:
        a,i=revela(l,'reflex',f,12.,focal=50.,liso=0,polvo=0.,lado=3130,con=False,metros=300.,comp=cc)
        q=deslin(a[500:1500,800:2300].astype(np.float64)); vel=f=='velvia50'; gm,ga=(.91,.98) if vel else (.80,.93)
        Z=q@np.array([.2126,.7152,.0722]); Zi=np.where(Z>.6,.6-.4*np.log(np.maximum(1-(Z-.6)/.4,1e-3)),Z); Y=(Zi/ga)**(1/gm)/1.18; D=-np.log10(np.maximum(Y,1e-4))
        px=36000/3130; R=24/px; yy,xx=np.mgrid[-4:5,-4:5]; k=np.clip(R+.5-np.hypot(yy,xx),0,1); k/=k.sum()
        T=cv2.filter2D(10**-D,-1,k); d=-np.log10(np.maximum(T,1e-5)); d=d-cv2.GaussianBlur(d,(0,0),40); r.append((D.mean(),d[50:-50,50:-50].std()*1000))
    return r
for f in sys.argv[1].split(','): print(f,[(round(a,2),round(b,1)) for a,b in mide(f)],flush=True)
