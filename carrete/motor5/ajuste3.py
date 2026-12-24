# Ajusta la física de cada película con sus negativos reales. Se mueven: frenos entre capas (6), sensibilidad relativa (2), cantidad de tinte por capa (3). Por foto: luz y velo.
# Validación: se ajusta sin un grupo de fotos y se mide en él.
from real2 import *; import motor3 as m3,sys
def buenos(m,n,K,lim=.11):
    B={}
    for q in datos(n):
        x,r=solo_ev(m,q,K,np.zeros(3),(1,1,1)); e=rms(r); k=q['fr']
        if k not in B or e<B[k][0]: B[k]=(e,q,x)
    return [(q,x) for e,q,x in B.values() if e<lim],[k for k,(e,_,_) in B.items() if e>=lim]
def abre(v): sp=np.array([v[6],-v[6]-v[7],v[7]]); return km(v[:6]),sp,v[8:11]
def ajusta(m,Q,k0,rk=.12,rs=.10,rg=.08):
    nf=len(Q); S=[np.random.default_rng(1).permutation(len(q['D']))[:320] for q,_ in Q]; v0=np.r_[k0,0,0,1,1,1,np.array([x for _,x in Q]).ravel()]
    def res(v):
        K,sp,g=abre(v); r=[]
        for i,(q,_) in enumerate(Q):
            s=S[i]; qq=dict(q,R=q['R'][s]); d=(pred(m,qq,K,sp,g,v[11+2*i],v[12+2*i])-q['D'][s]); r.append(d.ravel()/np.sqrt(d.size)*60)
        w=np.sqrt(nf)*.35; r.append(np.r_[(v[:6]-k0)/rk,v[6:8]/rs,(v[8:11]-1)/rg]*w); return np.concatenate(r)
    lo=np.r_[[0.]*6,-.4,-.4,[.7]*3,np.tile([-4,-6],nf)]; hi=np.r_[[.9]*6,.4,.4,[1.4]*3,np.tile([4,6],nf)]
    return least_squares(res,np.clip(v0,lo+1e-6,hi-1e-6),bounds=(lo,hi),loss='soft_l1',f_scale=1.,max_nfev=80).x
OFFv=lambda K: np.array([K[i,j] for i,j in OFF])
if __name__=='__main__':
    np.set_printoptions(precision=3,suppress=True,linewidth=170); 
    for n in sys.argv[1:]:
        m=M(n); F=m3.Film(n); k0=OFFv(m.K0)*(.5 if n!='cinestill800t' else 1.); Q,mal=buenos(m,n,F.K); print('=====',n,len(Q),'fotos; fuera:',mal)
        ant=[rms(solo_ev(m,q,F.K,np.zeros(3),(1,1,1))[1]) for q,_ in Q]
        # sin ver: por carta (HR-1 / SG) si se puede
        gr=sorted({len(q['D']) for q,_ in Q}); cv=[]
        for g in gr:
            tr=[z for z in Q if len(z[0]['D'])!=g]; te=[z for z in Q if len(z[0]['D'])==g]
            if not tr: continue
            K,sp,gg=abre(ajusta(m,tr,k0)); cv+=[(q['fr'],rms(solo_ev(m,q,K,sp,gg)[1])) for q,_ in te]
        v=ajusta(m,Q,k0); K,sp,g=abre(v); fin={q['fr']:rms(solo_ev(m,q,K,sp,g)[1]) for q,_ in Q}; cv=dict(cv)
        for (q,_),a in zip(Q,ant): print('  %-46s antes %.3f  sin verla %.3f  final %.3f'%(q['fr'],a,cv.get(q['fr'],np.nan),fin[q['fr']]))
        print('  MEDIA antes %.4f  sin verla %.4f  final %.4f'%(np.mean(ant),np.nanmean(list(cv.values())),np.mean(list(fin.values()))),'\n  K',K.tolist(),'\n  publicado',m.K0.round(2).tolist(),'ahora',F.K.round(2).tolist(),'\n  sensib',sp,'tinte',g,flush=True); np.savez('fis_%s.npz'%n,K=K,sp=sp,g=g)
