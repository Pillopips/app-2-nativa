# Trazador de rayos: de la receta de un objetivo (patente) a dónde cae cada rayo en la película.
# Milímetros; la luz va hacia +z; el radio es positivo si el centro queda a la derecha.
import numpy as np
def vidrio(nd,vd):                                        # índice a cada color (micras) con nd, vd y la dispersión parcial normal: n = A + B/l + C/l^3.5
    F,d,C,g=.4861,.5876,.6563,.4358; dF=(nd-1)/vd; P=.6438-.001682*vd; M=np.array([[1,1/d,1/d**3.5],[0,1/F-1/C,1/F**3.5-1/C**3.5],[0,1/g-1/F,1/g**3.5-1/F**3.5]]); a=np.linalg.solve(M,[nd,dF,P*dF]); return lambda l:a[0]+a[1]/l+a[2]/l**3.5
AIRE=lambda l:1.
class Lente:
    """S: lista de (R, d hasta la siguiente, (nd,vd) o None detrás, semidiámetro, dict asfera). 'STO' en R es el diafragma."""
    def __init__(s,nombre,S,N,escala=1.,tam=(36.,24.),peli=0.,sil=None):
        s.nombre=nombre; s.N0=N; s.tam=tam; s.peli=peli; s.S=[]
        for R,d,g,sd,a in S:
            a=dict(a or {}); e=escala; a={'K':a.get('K',0.),**{k:v/e**(int(k[1:])-1) for k,v in a.items() if k!='K'}}
            s.S.append((R if R=='STO' else (0. if R in (None,0) else 1/(R*e)),(d or 0)*e,vidrio(*g) if g else AIRE,(sd or 1e9)*e,a,g))
        s.i0=[i for i,x in enumerate(s.S) if isinstance(x[0],str)][0]; s.parax()
    def parax(s,l=.5461):
        y,u,n=1.,0.,1.
        for c,d,g,sd,a,_ in s.S:
            if isinstance(c,str): m=n; y+=u*d; continue
            m=g(l); u=(n*u-y*c*(m-n))/m; n=m; yl=y; y+=u*d
        s.f=-1/u; s.bfd=-(y-u*s.S[-1][1])/u if True else 0                      # foco detrás de la última superficie
        # diafragma visto desde delante: diámetro de la pupila de entrada = f/N
        y,n,u=1.,1.,0.; 
        for c,d,g,sd,a,_ in s.S[:s.i0]: m=g(l); u=(n*u-y*c*(m-n))/m; n=m; y+=u*d
        s.ys=y; s.rs0=abs(y)*s.f/(2*s.N0); return s
    def radio(s,N): return abs(s.ys)*s.f/(2*N)
    @staticmethod
    def flecha(c,a,r2):
        z=c*r2/(1+np.sqrt(np.maximum(1-(1+a['K'])*c*c*r2,1e-9)))
        for k,v in a.items():
            if k!='K': z=z+v*r2**(int(k[1:])/2)
        return z
    @staticmethod
    def pend(c,a,r2):                                      # dz/d(r2)
        q=np.sqrt(np.maximum(1-(1+a['K'])*c*c*r2,1e-9)); z=c/(2*q)
        for k,v in a.items():
            if k!='K': p=int(k[1:])/2; z=z+v*p*r2**(p-1)
        return z
    def traza(s,P,U,l,hasta=None,cuenta=True):
        """P (…,3) en el vértice de la 1.ª superficie, U unitario -> punto y dirección al salir de la última (o en el diafragma), y si pasa"""
        P=P.copy(); U=U.copy(); n=1.; ok=np.ones(P.shape[:-1],bool); z0=0.
        for i,(c,d,g,sd,a,_) in enumerate(s.S):
            if isinstance(c,str):
                t=(z0-P[...,2])/U[...,2]; P=P+U*t[...,None]
                if hasta=='STO': return P,U,ok
                z0+=d; continue
            t=(z0-P[...,2])/U[...,2]; P=P+U*t[...,None]
            for _ in range(9):
                r2=(P[...,:2]**2).sum(-1); f=P[...,2]-z0-s.flecha(c,a,r2); q=2*s.pend(c,a,r2); G=np.stack([-q*P[...,0],-q*P[...,1],np.ones_like(q)],-1); P=P-U*(f/(G*U).sum(-1))[...,None]
            r2=(P[...,:2]**2).sum(-1); q=2*s.pend(c,a,r2); G=np.stack([-q*P[...,0],-q*P[...,1],np.ones_like(q)],-1); G/=np.linalg.norm(G,axis=-1,keepdims=True)
            if cuenta: ok&=(r2<=sd*sd)
            ok&=(1-(1+a['K'])*c*c*r2>1e-6); m=g(l) if np.isscalar(l) else g(l); mu=n/m; co=(G*U).sum(-1); k=1-mu*mu*(1-co*co); ok&=k>0; k=np.sqrt(np.maximum(k,1e-9)); mu=np.asarray(mu); U=mu[...,None]*U+(k-mu*co)[...,None]*G if mu.ndim else mu*U+(k-mu*co)[...,None]*G; n=m; z0+=d
        s.zfin=z0-s.S[-1][1]; return P,U,ok
    def pupila(s,th,q,rs,l,q1=0.):
        """para un campo th (rad) y puntos del diafragma q*rs, por dónde entran los rayos. q1: 1/distancia (1/mm) del objeto"""
        ct,st=np.cos(th),np.sin(th); L=np.zeros(q.shape); z=-3.
        def lanza(L):                                      # plano z=0; objeto a distancia 1/q1 o en el infinito
            P=np.concatenate([L,np.zeros(L.shape[:-1]+(1,))],-1)
            if q1<=0: U=np.broadcast_to(np.array([st,0,ct]),P.shape).copy()
            else: O=np.array([-np.tan(th)/q1,0,-1/q1]); U=P-O; U/=np.linalg.norm(U,axis=-1,keepdims=True)
            return P,U
        ob=q*rs; L=ob/s.ys; J=None
        for it in range(14):
            e=1e-3; A=s.traza(*lanza(L),l,'STO',False)[0][...,:2]; B=s.traza(*lanza(L+np.array([e,0])),l,'STO',False)[0][...,:2]; C=s.traza(*lanza(L+np.array([0,e])),l,'STO',False)[0][...,:2]; a,c=((B-A)/e)[...,0],((B-A)/e)[...,1]; b,d=((C-A)/e)[...,0],((C-A)/e)[...,1]; det=a*d-b*c; det=np.where(np.abs(det)<1e-3,1e-3,det); r=ob-A; pa=np.stack([(d*r[...,0]-b*r[...,1])/det,(-c*r[...,0]+a*r[...,1])/det],-1); m=np.linalg.norm(pa,axis=-1,keepdims=True); L=L+pa*np.minimum(1,2./np.maximum(m,1e-9))
        res=np.linalg.norm(ob-A,axis=-1); P,U=lanza(L); return P,U,1/np.abs(det),res<.02
def disco(K,f=0.): i=np.arange(K)+.5; r=np.sqrt(i/K); a=i*2.399963229728653+f; return np.stack([r*np.cos(a),r*np.sin(a)],-1)
def lee(quien):                                         # receta de recetas.json (números de patentes)
    import json,os; J=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'recetas.json')))
    return [(a,b,tuple(c) if c else None,d,e) for a,b,c,d,e in J[quien]['superficies']]
