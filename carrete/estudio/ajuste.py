import sys,numpy as np
from scipy.optimize import least_squares
from modelo import *; from datos import celdas
S={}
for n in (13,17,18):
    a=celdas(n); z=np.load(f'/home/claude/est/lisas{n}.npz'); S[n]=(np.r_[a[0],np.repeat(z['d'],4,0)],np.r_[a[1],np.repeat(z['l'],4,0)],None)
z=np.load('/home/claude/est/mano13.npz'); S[13]=(np.r_[S[13][0],np.repeat(z['d'],25,0)],np.r_[S[13][1],np.repeat(z['l'],25,0)],None)
rng=np.random.default_rng(0)
def muestra(n,m=900):
    d,l,_=S[n]; lab=np.c_[np.log10(l+1e-3)*[[1,1,1]]]; lab=np.round(np.c_[lab.mean(1),lab[:,0]-lab[:,1],lab[:,2]-lab[:,1]]*[[4,12,12]]).astype(int)
    _,inv,cnt=np.unique(lab,axis=0,return_inverse=True,return_counts=True); w=1/np.sqrt(cnt[inv.ravel()]); w=w/w.mean()
    if n==13: w=w.copy(); w[-200:-150]*=AZ   # los dos trozos de azul fuerte, emparejados a mano
    return d,l,w     # los colores raros pesan más
def arma(v,ns,full=False):
    k=0; q={}; q['M']=mat(v[0:6]); q['K']=mat(v[6:12],False)-np.eye(3); B=mat(v[12:18],False); B*=v[18:21][:,None]; q['B']=B; sp=v[21:24]; ev=dict(zip(ns,v[24:24+len(ns)])); fl=dict(zip(ns,v[24+len(ns):24+2*len(ns)]))
    return q,sp,ev,fl
def params(q,sp,e,f): return dict(q,sp=sp+e,fl=abs(f)*.01)
AZ=40.; FS=.35; BM=.3; KM=.7
def ajusta(ns,reg=8.):
    dat={n:muestra(n) for n in ns}
    v0=np.r_[[.07,.0,.12,.07,.0,.03],[.1]*6,[.05]*6,[1,1,1],[0,0,0],[.6]*len(ns),[.5]*len(ns)]; lo=np.r_[[-.06]*6,[0]*6,[-.14]*6,[.5]*3,[-.6]*3,[-1.5]*len(ns),[0]*len(ns)]; hi=np.r_[[.45]*6,[KM]*6,[BM]*6,[1.7]*3,[.6]*3,[3]*len(ns),[3]*len(ns)]
    def res(v):
        q,sp,ev,fl=arma(v,ns); r=[]
        for n in ns:
            d,l,w=dat[n]; r.append(((negativo(l,params(q,sp,ev[n],fl[n]))-d)*np.sqrt(w)[:,None]/np.sqrt(len(d))).ravel()*30)
        r.append(reg*.15*np.r_[v[6:12]-.15,v[12:18]-.05,sp-sp.mean(),5*sp.mean()]); return np.concatenate(r)
    s=least_squares(res,v0,bounds=(lo,hi),loss='soft_l1',f_scale=FS); return s.x,ns
def informe(v,ns,n,libre=False):
    q,sp,ev,fl=arma(v,ns); d,l,w=muestra(n)
    if n not in ns:                                       # escena no vista: solo se le busca la exposición y el velo
        r=least_squares(lambda u:((negativo(l,params(q,sp,u[0],u[1]))-d)*np.sqrt(w)[:,None]).ravel(),[.5,.5],loss='soft_l1',f_scale=.1).x; e,f=r
    else: e,f=ev[n],fl[n]
    x=negativo(l,params(q,sp,e,f)); r=x-d; return e,f,np.sqrt(np.average(r**2,0,weights=w)),np.average(r,0,weights=w)
if __name__=='__main__':
    np.set_printoptions(precision=3,suppress=True)
    v,ns=ajusta((13,17,18)); q,sp,ev,fl=arma(v,ns); print('M\n',q['M'],'\nK\n',q['K'],'\nB\n',q['B'],'\nsp',sp,'ev',ev,'velo',fl)
    for n in ns: print('todas',n,*informe(v,ns,n))
    np.savez('mio.npz',v=v,ns=ns)
    for out in (13,17,18):
        a=tuple(n for n in (13,17,18) if n!=out); u,_=ajusta(a); print('sin ver',out,*informe(u,a,out)); np.savez(f'mio_sin{out}.npz',v=u,ns=a)
