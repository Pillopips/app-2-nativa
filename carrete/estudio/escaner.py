import numpy as np
from scipy.interpolate import PchipInterpolator
from modelo import *
N=np.load('/home/claude/est/nori.npz'); fN=PchipInterpolator(N['K'],N['y'],extrapolate=True); gx2=np.linspace(-1.2,1.2,2401); LT=np.clip(fN(gx2),0,1)
def tono(s): return np.interp(s,gx2,LT)
def carga(f):
    from ajuste import arma
    z=np.load(f); ns=tuple(int(n) for n in z['ns']); q,sp,ev,fl=arma(z['v'],ns); return q,sp,ev,fl
def calibra(q,sp,fl=.01,pend=.75,x=(-1.6,.1)):      # el gris del carrete sale gris: ganancia y desplazamiento por color
    e=10**np.array(x)*.18/.18; l=np.repeat(e[:,None],3,1); d=negativo(l,dict(q,sp=sp,fl=fl)); g=pend*(x[1]-x[0])/(d[1]-d[0]); return g,-g*d.mean(0)
def escanea(D,cal,ev=0,luz=(0,0,0)): return tono(D*cal[0]+cal[1]+ev+np.asarray(luz))
