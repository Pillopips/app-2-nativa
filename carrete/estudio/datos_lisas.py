# zonas lisas (cielo, fondos desenfocados): el emparejado fino no las veía; aquí se comparan trozos grandes
import numpy as np,cv2
from corr import pares
for n in (13,17,18):
    d,lw,good,err,cc=pares(n,False); k=36; h,w=good.shape; H,W=h//k,w//k; r=lambda a:a[:H*k,:W*k].reshape(H,k,W,k,-1)
    dm,lm=r(d).mean((1,3)),r(lw).mean((1,3)); ds=cv2.GaussianBlur(d,(0,0),4); ls=np.log10(np.maximum(cv2.GaussianBlur(lw,(0,0),4),1e-4)); a=r(ds).std((1,3)).max(-1); b=r(ls).std((1,3)).max(-1)
    ok=(a<.045)&(b<.075)&(r(lw).min((1,3)).min(-1)>=0)&(r(lw).max((1,3)).max(-1)<.97)
    # vecinos parecidos en las dos: el error de sitio no importa
    np.savez(f'lisas{n}.npz',d=dm[ok],l=lm[ok],p=np.argwhere(ok)); m=lm[ok]; az=(m[:,2]>m[:,0]*1.25).sum(); print(n,'trozos lisos',ok.sum(),'azules',az)
