# De los tres números de la cámara a lo que recibe cada capa de la película, pasando por el espectro más probable de cada color (tabla Athanor 2027, CC BY-SA 4.0)
import numpy as np
from pelis import *; from scipy.ndimage import map_coordinates
TA=np.load('/home/claude/ext/athanor/tables/athanor2027_reflectance_xy_tc.npy').astype(np.float64); N=TA.shape[0]
R2XYZ=np.linalg.inv(X2R)
def tc(x,y): return np.clip(np.stack([(1-x)**2,y/np.maximum(1-x,1e-10)],-1),0,1)
def tabla(p,g=1.):                       # por cromaticidad: exposición de cada capa para un color con X+Y+Z=1, dividida por la que daría un blanco
    E=ilum(p.luz); return (np.nan_to_num(TA)*E)@p.L.T/(E@p.L.T)
def capas_tabla(l,T):                    # l: Rec.2020 lineal
    XYZ=np.maximum(l,0)@R2XYZ.T; b=XYZ.sum(-1); xy=XYZ[...,:2]/np.maximum(b,1e-9)[...,None]; u=tc(xy[...,0],xy[...,1])*(N-1); return np.stack([map_coordinates(T[...,c],[u[...,0].ravel(),u[...,1].ravel()],order=1,mode='nearest').reshape(b.shape) for c in range(3)],-1)*b[...,None]
if __name__=='__main__':
    from real2 import HR,SG; import colour
    D65=colour.SDS_ILLUMINANTS['D65'].copy().align(sh).values; X=(TA[60:180:30,60:120:20]*D65)@CMF; xy=X[...,:2]/X.sum(-1,keepdims=True); i,j=np.meshgrid(range(60,180,30),range(60,120,20),indexing='ij'); print('coordenadas de la tabla:',np.abs(tc(xy[...,0],xy[...,1])*(N-1)-np.stack([i,j],-1)).max().round(3))
    piel=np.array([s.copy().align(sh,extrapolator_kwargs=dict(method='Constant')).values for k,s in colour.SDS_COLOURCHECKERS['ISO 17321-1'].items() if 'skin' in k])
    print(len(piel))
    for n in ('gold200','portra400','ultramax400','cinestill800t','superia400','fuji400','ektar100','velvia50','kodachrome64','ektachromee100','trix400','hp5plus400'):
        p=Peli(n); E=ilum(p.luz); T=tabla(p); w=capas_tabla(np.full((1,3),.184),T)[0]/.184; o=[n,'blanco',w.round(3)]
        for nm,R in (('HR-1',HR),('SG',SG)):
            t=(R*E)@p.L.T/(E@p.L.T); l=camara(R,E); a=np.maximum(rp(l)@p.A.T,1e-4); y=.015*a.sum(1,keepdims=True); a2=.5*(a+np.sqrt(a*a+y*y)); b=capas_tabla(l,T)/w; f=lambda q:np.log2(np.maximum(q,1e-4)/t); o+=[nm,'matriz %.3f'%f(a2).std(),'tabla %.3f'%f(b).std(),'| rms capa',np.sqrt((f(a2)**2).mean(0)).round(2),np.sqrt((f(b)**2).mean(0)).round(2)]
        print(*o)
