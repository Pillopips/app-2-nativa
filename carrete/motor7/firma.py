# El carácter de cada negativo en la copia. Tinte en medios (R,B), en sombras (R,B), contraste, color. Y las capas, menos igualadas: el escáner de verdad usa la misma ganancia para todas.
from parche4 import *
FIRMA=dict(gold200=(.022,-.040,.012,-.020,.98,1.02),portra400=(.012,-.008,.0,.004,.90,.88),ultramax400=(.012,-.018,.008,-.010,1.,1.03),ektar100=(-.004,.010,-.010,.016,1.03,1.12),superia400=(-.030,-.016,-.036,.004,1.,1.),kodak800=(.0,-.016,-.022,-.012,1.03,.94))
if __name__=='__main__':
    S=lee(sys.argv[1]); G0=S['gold200/g'].copy()
    for n in list({k.split('/')[0] for k in S if k.endswith('/g')}):
        if S[n+'/meta'][0]: continue
        g=S[n+'/g']; d=S[n+'/d0']; 
        if n in ('gold200','portra400','ultramax400','ektar100','superia400','kodak800','fuji400'):
            m=G0*(g/G0).mean(); q=.85*g+.15*m; S[n+'/o']=S[n+'/o']+(g-q)*d; S[n+'/g']=q; print(n,g.round(3),'->',q.round(3))
    for n,v in FIRMA.items(): S[n+'/firma']=np.array(v,np.float32)
    deja(S,sys.argv[2])
