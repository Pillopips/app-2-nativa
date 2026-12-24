# Gold 200 otra vez, partiendo de lo que ve cada capa (pelis.py): solo se deja mover un poco cada número, y se prueba con la escena no vista
import sys,numpy as np
from scipy.optimize import least_squares
from pelis import Peli,rp
from ajuste import muestra
from modelo import curva
P=Peli('gold200'); OFF=[(0,1),(0,2),(1,0),(1,2),(2,0),(2,1)]
def fila(A0,d):                                    # cada fila sigue sumando 1
    A=A0.copy(); A[:,[0,2,3,4,5]]+=d.reshape(3,5); A[:,1]=1-A[:,[0,2,3,4,5]].sum(1); return A
def arma(v,ns):
    q=dict(A=fila(P.A,v[:15])); K=np.zeros((3,3)); B=np.eye(3)
    for (i,j),k,b in zip(OFF,v[15:21],v[21:27]): K[i,j]=k; B[i,j]=b
    q['K']=K; q['B']=B*np.exp(v[27:30])[:,None]; q['sp']=v[30:33]; n=len(ns); return q,dict(zip(ns,v[33:33+n])),dict(zip(ns,v[33+n:33+2*n]))
def neg(l,q,ev,fl):
    E=np.maximum(rp(l)@q['A'].T+abs(fl)*.01,2e-5); x=np.log10(E)+q['sp']+ev; D=curva(x); K=q['K']; D=curva(x+D*K.sum(1)-D@K.T); return D@q['B'].T
def ajusta(ns,ra=.12,rk=.3,rb=.12):
    dat={n:muestra(n) for n in ns}; m=len(ns); v0=np.r_[np.zeros(15),[.2]*6,[.0]*6,[0,0,0],[0,0,0],[.5]*m,[.8]*m]
    lo=np.r_[[-2]*15,[-.2]*6,[-.4]*6,[-.6]*3,[-.6]*3,[-1.5]*m,[0]*m]; hi=np.r_[[2]*15,[1]*6,[.5]*6,[.6]*3,[.6]*3,[3]*m,[3]*m]
    def res(v):
        q,ev,fl=arma(v,ns); r=[]
        for n in ns: d,l,w=dat[n]; r.append(((neg(l,q,ev[n],fl[n])-d)*np.sqrt(w)[:,None]/np.sqrt(len(d))).ravel()*30)
        r.append(np.r_[v[:15]/ra,(v[15:21]-.2)/rk,v[21:27]/rb,(v[27:30])/.3,(v[30:33]-v[30:33].mean())/.2,20*v[30:33].mean()]*.25); return np.concatenate(r)
    return least_squares(res,v0,bounds=(lo,hi),loss='soft_l1',f_scale=.35,max_nfev=60).x
def informe(v,ns,n):
    q,ev,fl=arma(v,ns); d,l,w=muestra(n)
    if n not in ns: e,f=least_squares(lambda u:((neg(l,q,u[0],u[1])-d)*np.sqrt(w)[:,None]).ravel(),[.5,.5],loss='soft_l1',f_scale=.1).x
    else: e,f=ev[n],fl[n]
    r=neg(l,q,e,f)-d; return e,f,np.sqrt(np.average(r**2,0,weights=w)),np.average(r,0,weights=w)
if __name__=='__main__':
    np.set_printoptions(precision=3,suppress=True,linewidth=170)
    for ra,rk,rb in ((.02,.1,.03),(.12,.3,.12),(.4,.4,.2)):
        T=[]
        for o in (13,17,18):
            a=tuple(n for n in (13,17,18) if n!=o); u=ajusta(a,ra,rk,rb); e,f,s,m=informe(u,a,o); T.append(s); np.savez(f'g2_{ra}_sin{o}.npz',v=u,ns=a,e=e,f=f)
        print((ra,rk,rb),'sin ver',np.array(T).round(3).tolist(),'media',np.mean(T).round(4),flush=True)
    print('antes: media',np.mean([[.049,.061,.097],[.03,.027,.074],[.053,.061,.106]]).round(4))
