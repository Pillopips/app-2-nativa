from trazador import *; from recetas import *
CAPAS=((.612,.640,.662),(.522,.548,.578),(.425,.452,.478)); K=93; Q0=disco(K)       # luz de cada capa de la película; K rayos, un tercio por color
def haz(L,th,N,l,q1=0.):                               # rayos ya en la película plana de referencia (z = foco paraxial): x, y, pendientes, peso
    rs=L.radio(N); q=Q0.copy(); la=np.array(l)[np.arange(K)%3] if not np.isscalar(l) else np.full(K,l)
    P,U,J,ok=L.pupila(th,q,rs,la,q1); p,u,ok2=L.traza(P,U,la); m=u[...,:2]/u[...,2:]; z=L.zfin+L.zp-p[...,2]; xy=p[...,:2]+m*z[...,None]; return np.concatenate([xy,m],-1),J*(ok&ok2)*rs*rs
def tabla(L,N,nz=25,q1=0.,campo=None):
    """T[capa,zona,rayo]=(x,y,mx,my,peso) con x radial; zonas por ángulo"""
    rm=np.hypot(*L.tam)/2; th=np.arctan(np.linspace(0,1,nz)*rm*1.06/L.f); T=np.zeros((3,nz,K,5)); 
    for c in range(3):
        for i,t in enumerate(th): a,w=haz(L,t,N,CAPAS[c],q1); T[c,i,:,:4]=a; T[c,i,:,4]=w
    return th,T
def med(a,w): return (a*w).sum(-1)/np.maximum(w.sum(-1),1e-9)
def mancha(T,dz):                                      # radio cuadrático medio, radial y tangencial, en micras, moviendo la película dz
    x=T[...,0]+T[...,2]*dz; y=T[...,1]+T[...,3]*dz; w=T[...,4]; mx=med(x,w); return 1e3*np.sqrt(med((x-mx[...,None])**2,w)),1e3*np.sqrt(med(y**2,w)),mx
def flexion(L,r,lado):                                 # película curvada: cuánto se acerca al objetivo a distancia r del centro (lado: 1 a lo largo, 0 a lo ancho)
    return (r*lado)**2/(2*L.peli) if L.peli else 0*r
def enfoca(L,N,peso=None,q1=0.):                       # dónde pone la película el fabricante: la mejor media, con el centro mandando
    L.zp=L.bfd; th,T=tabla(L,N,13,q1); r=np.tan(th)*L.f/(np.hypot(*L.tam)/2); w=np.where(r<=1,np.exp(-(r/.55)**2),0); b=None
    for dz in np.linspace(-.6,.4,201):
        fl=flexion(L,np.tan(th)*L.f,.83); s,t,_=mancha(T[1],(dz+fl)[:,None] if L.peli else dz); v=(w*np.sqrt(s*s+t*t)).sum()/w.sum()
        if b is None or v<b[0]: b=(v,dz)
    L.zp=L.bfd+b[1]; L.dz=b[1]; return b
def resumen(L,Ns,q1=0.):
    rm=np.hypot(*L.tam)/2
    for N in Ns:
        th,T=tabla(L,N,25,q1); r=np.tan(th)*L.f; k=[np.argmin(abs(r/rm-v)) for v in (0,.3,.5,.7,.85,1)]; fl=flexion(L,r,.83)[:,None]; s,t,mx=mancha(T,fl if L.peli else 0.); A=T[1,:,:,4].sum(-1); A=A/A[0]; mg=mx[1]; dr=np.gradient(mg,th); E=A*np.cos(th)*np.sin(th)/np.maximum(mg*dr,1e-9); E[0]=E[1]; E/=E[0]
        dist=100*(mg/np.maximum(np.tan(th)*L.f,1e-9)-1)*(th>0); ca=1e3*(mx-mx[1])
        print('  f/%-4g mancha radial µm %s | tangencial %s | luz (pasos) %s | deform. %% %s | color R %s B %s'%(N,np.round(s[1][k],0).astype(int),np.round(t[1][k],0).astype(int),np.round(np.log2(np.maximum(E[k],1e-3)),1),np.round(dist[k],1),np.round(ca[0][k],0).astype(int),np.round(ca[2][k],0).astype(int)))
def camaras():
    e=35/33.87; o={}
    o['fuji2']=Lente('Fuji desechable ej. 2',[(a,b,c,sd,d) for (a,b,c,_,d),sd in zip(F2,(2.62,1.43,None,1.48,1.82))],10,32/23.47,peli=-110.); o['fuji3']=Lente('Fuji desechable ej. 3',[(a,b,c,sd,d) for (a,b,c,_,d),sd in zip(F3,(2.62,1.43,None,1.48,1.82))],10,32/23.47,peli=-110.)
    o['konica4']=Lente('Konica desechable ej. 4',K4,9.7,1.,peli=-110.); o['mju']=Lente('mju II',lee('mju2'),2.89,1.); o['xa2']=Lente('XA2',lee('xa2'),3.5)
    o['l35af']=Lente('L35AF',lee('l35af'),2.8); o['c35']=Lente('C35',c35(),2.824); o['t2']=Lente('Tessar de C35 a 35 mm f/3,5',c35(),3.5,35/37.7)
    o['gr1']=Lente('GR1',lee('gr1'),2.86); return o
if __name__=='__main__':
    import sys
    for k,L in camaras().items():
        if len(sys.argv)>1 and k not in sys.argv[1].split(','): continue
        q1=.42e-3 if k in('fuji2','fuji3','konica4') else 0.; e=enfoca(L,L.N0,q1=q1); print('%s: focal %.1f, película a %.2f del foco'%(L.nombre,L.f,L.dz)); resumen(L,(L.N0,) if q1 else (L.N0,5.6,8,11),0.)
