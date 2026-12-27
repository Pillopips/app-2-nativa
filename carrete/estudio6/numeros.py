# Nitidez y luz en el centro y cerca de la esquina de cada cámara, con lo que añade el montaje y la difracción
from exporta_lentes import *
def num(L,N,fab,q=.9):
    rm=np.hypot(*L.tam)/2; th,T=tabla(L,N,25,0.); r=np.tan(th)*L.f; fl=flexion(L,r,.83)[:,None]; s,t,mx=mancha(T,fl if L.peli else 0.); A=T[1,:,:,4].sum(-1); A/=A[0]; m=mx[1]; E=A*np.cos(th)*np.sin(th)/np.maximum(m*np.gradient(m,th),1e-9); E[0]=E[1]; E/=E[0]; ca=1e3*abs(mx[2]-mx[0]); i=lambda y:np.interp(q*rm,r,y); b=lambda y0,z,f:np.sqrt((y0[0]**2+y0[1]**2)/2+f*f+(.25*N)**2)
    return b((s[1][0],t[1][0]),0,fab[0]),b((i(s[1]),i(t[1])),0,fab[0]+fab[1]*q*q),np.log2(i(E)),i(ca)
if __name__=='__main__':
    for k,(L,Ns,h,R,fab) in juego().items():
        for N in ([Ns[0]] if len(Ns)==1 else [Ns[0],8]): c,e,v,ca=num(L,N,fab); print('%-10s f/%-5g centro %4.1f µm, borde %4.1f µm, luz borde %.1f pasos, color %2.0f µm | en copia de 3130: %.1f y %.1f puntos'%(k,N,c,e,v,ca,c*3.13/L.tam[0],e*3.13/L.tam[0]))
