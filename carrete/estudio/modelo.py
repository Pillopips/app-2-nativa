# Modelo propio del negativo: luz lineal (Rec.2020, luz de día) -> exposición de cada capa -> curva publicada -> influencia entre capas -> tintes -> densidad que ve el escáner
import numpy as np
from datos import J
X=np.array(J['curves'][0]['sampled']['logExposure']); C=[np.array(c['sampled']['density'])-c['dMin'] for c in J['curves']]
gx=np.linspace(-4,4,801); GC=np.stack([np.interp(gx,np.array(J['curves'][i]['sampled']['logExposure']),C[i]) for i in range(3)])
def curva(x):
    u=np.clip((x+4)*100,0,799.999); i=u.astype(int); f=u-i
    return np.stack([GC[c][i[...,c]]*(1-f[...,c])+GC[c][i[...,c]+1]*f[...,c] for c in range(3)],-1)
OFF=[(0,1),(0,2),(1,0),(1,2),(2,0),(2,1)]
def mat(v,norm=True):
    M=np.eye(3)
    for (i,j),x in zip(OFF,v): M[i,j]=x
    if norm:
        for i in range(3): M[i,i]=1-sum(M[i,j] for j in range(3) if j!=i)
    return M
def negativo(l,p):   # p: M(3x3 filas suman 1) K(3x3) B(3x3) sp(3) fl
    E=np.maximum(l@p['M'].T+p['fl'],1e-6); x=np.log10(E)+p['sp']; D=curva(x)
    if p.get('K') is not None:
        for _ in range(p.get('it',1)):
            D0=D; x2=x+D0*p['K'].sum(1)-D0@p['K'].T; D=curva(x2)
    return D@p['B'].T
