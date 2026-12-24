import numpy as np,json
J=json.load(open('/home/claude/ext/fotufilm-engine/Sources/FotufilmCore/Stocks/gold200.json'))
c0=J['curves'][0]
if __name__=='__main__':
    for c in J['curves']:
        s=c['sampled']; print({k:(v if not isinstance(v,(list,dict)) else type(v)) for k,v in c.items()}, {k:(len(v),v[0],v[-1]) if isinstance(v,list) else v for k,v in s.items()})
        d=np.array(s['density']); print(np.round(d[::40],3))
def celdas(n,k=12):
    z=np.load(f'par{n}.npz'); d,l,g=z['d'],z['l'],z['g']; h,w=g.shape; H,W=h//k,w//k
    r=lambda a: a[:H*k,:W*k].reshape(H,k,W,k,-1)
    ok=r(g.astype(np.float32)).mean((1,3))[...,0]>.92; dm=r(d).mean((1,3)); ds=r(d).std((1,3)); lm=r(l).mean((1,3)); ls=np.log(np.maximum(r(l),1e-4)).std((1,3))
    ok&=(ls.max(-1)<.35)&(ds.max(-1)<.16)&(r(l).max((1,3)).max(-1)<.97)
    return dm[ok],lm[ok],np.argwhere(ok)
