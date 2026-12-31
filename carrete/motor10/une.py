# une.py: tablas de la app + carretes de grano gordo de prueba -> /tmp/est31/g.bin
import sys; sys.path.insert(0,'/home/claude/g'); from tab import *
APP='/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'; VIEJA=lee('/home/claude/app-2-nativa/carrete/motor9/ektachromep1600.bin')
def corrige_T(n):
    p=Peli(n); T=tabla(p); w=capas_tabla(np.full((1,3),.184),T)[0]/.184; p.n=n; return rejilla(corrige(p,T/w)).ravel()
def suaviza(S,n,g,velo,y0=0.):      # copia más blanda de la diapositiva: contraste g alrededor del gris medio y negro algo menos hondo, sin tocar el color ni el grano de la película
    L=np.array(S[n+'/L'],np.float64).reshape(-1,3); Y=np.maximum(L@[.2126,.7152,.0722],1e-7); m=.10; Y2=m*(Y/m)**g*Y/(Y+y0); t=np.clip((Y-.30)/.60,0,1); t=t*t*(3-2*t); Y2=Y2*(1-t)+np.maximum(Y2,Y)*t; Y2=velo+Y2*(1-velo); S[n+'/L']=(L*(Y2/Y)[:,None]).astype(np.float32).ravel()
M1=np.array([[.4122214708,.5363325363,.0514459929],[.2119034982,.6806995451,.1073969566],[.0883024619,.2817188376,.6299787005]]); M2=np.array([[.2104542553,.7936177850,-.0040720468],[1.9779984951,-2.4285922050,.4505937099],[.0259040371,.7827717662,-.8086757660]])
def color(S,n,croma,giros=(),tope=.20):      # el color de la película, en OKLab: menos croma sin cambiar el tono, y giros suaves de tono (centro, ancho, grados, croma)
    L=np.maximum(np.array(S[n+'/L'],np.float64).reshape(-1,3),0); Y=np.maximum(L@[.2126,.7152,.0722],1e-7)[:,None]; r=L/Y*.35; lab=np.cbrt(r@M1.T)@M2.T; C=np.hypot(lab[:,1],lab[:,2]); h=np.degrees(np.arctan2(lab[:,2],lab[:,1]))%360; d=np.zeros_like(h); k=np.ones_like(h)
    for c,a,g,kc in giros: w=np.exp(-.5*(((h-c+180)%360-180)/a)**2); d+=w*g; k*=1+w*(kc-1)
    C2=C*croma*k; C2=np.where(C2>tope,tope+(C2-tope)*.55,C2); h2=np.radians(h+d); q=np.stack([lab[:,0],C2*np.cos(h2),C2*np.sin(h2)],-1); o=np.maximum(((q@np.linalg.inv(M2).T)**3)@np.linalg.inv(M1).T,0); Y=Y*(1-.22*np.clip((C-C2)/.13,0,1))[:,None]; S[n+'/L']=(o/np.maximum(o@[.2126,.7152,.0722],1e-7)[:,None]*Y).astype(np.float32).ravel()
cache={}
def arma(par,sal='/tmp/est31/g.bin'):      # par: id -> (base, ajustes)
    A=lee(APP); S=lee('/tmp/est31/t5.bin')
    for k,v in VIEJA.items(): A[k.replace('ektachromep1600','antes1600')]=v
    for n,(b,q) in par.items():
        assert len(n)<=28
        for k in [k for k in S if k.startswith(b+'/')]: A[n+k[len(b):]]=S[k].copy()
        if b!='recording2475':
            if b not in cache: cache[b]=corrige_T(b)
            A[n+'/T']=cache[b]
        if 'cero' in q: A[n+'/cero']=np.array([q['cero']]*3 if np.isscalar(q['cero']) else q['cero'],np.float32)
        if 'sat' in q: A[n+'/meta'][9]=q['sat']
        if 'grano' in q: A[n+'/meta'][3]=q['grano']
        if 'croma' in q: color(A,n,q['croma'],q.get('giros',()))
        if 'g' in q: suaviza(A,n,q['g'],q.get('velo',0),q.get('negro',0))
        if 'blando' in q:      # copia más blanda de un negativo, con el gris medio en su sitio
            G=np.array(A[n+'/g'],np.float32); O=np.array(A[n+'/o'],np.float32); D0=(-.45-O)/G; A[n+'/g']=G*q['blando']; A[n+'/o']=(-.45-D0*G*q['blando']).astype(np.float32)
        if 'copia' in q: A[n+'/copia']=np.array(q['copia'],np.float32)
        if 'tinte' in q: A[n+'/tinte']=np.array(q['tinte'],np.float32)
    deja(A,sal); return A
