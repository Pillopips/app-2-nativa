# Paisajes y cosas cercanas, con la distancia sacada de los datos del iPhone como en la app 0.3
from iph import *; import csv,os
def distancia(r):
    n=lambda k: float(r[k]) if r.get(k) else None; a,c,q=n('AFMeasuredDepth'),n('AFConfidence'),n('FocusPosition')
    if a and a>5 and (c is None or c>0): return 60. if a>=400 else a/100
    if q: d=(q-50)/30; return 60. if d<.7 else 1/d
    return 60.
if __name__=='__main__':
    R={r['SourceFile'].split('/')[-1]:r for r in csv.DictReader(open('/tmp/ipm.csv'))}; o=[]; nit=lambda a: cv2.Laplacian(cv2.cvtColor(a,cv2.COLOR_RGB2GRAY).astype(f32),cv2.CV_32F).std()
    for c in ('Forest','se.heic','Northern','Pumice','Governance','Prosser','Interior-16595027_iPhone-14-Pro-Max-18.1','Butterfly','te.heic','Biochar','18.5.heic'):
        f=next((k for k in sorted(R) if c in k),None); m=distancia(R[f]); l=luz_heic('../ipm/'+f,2000)[0]; e=ev('../ipm/'+f); fila=[]
        for ca,fo in (('compacta',35.),('reflex',50.),('reflex',85.)):
            A=revela(l,ca,'gold200',e,focal=fo,liso=1,polvo=0.,lado=1400,con=False)[0]; B,i=revela(l,ca,'gold200',e,focal=fo,liso=1,polvo=0.,lado=1400,metros=m); fila.append(B); print('%-34s %-8s %3d mm  iPhone: %5.2f m -> f/%-4.1f 1/%-4d foco %5.1f m  nitidez %3.0f %%  caras %d'%(f[-34:],ca,fo,m,i['N'],i['t'],i['foco'],100*nit(B)/nit(A),i['caras']),flush=True)
        H=300; o.append(np.hstack([cv2.resize(x,(int(x.shape[1]*H/x.shape[0]),H),interpolation=cv2.INTER_AREA) for x in fila]))
    r=[np.hstack(o[k:k+2]) for k in range(0,len(o)-1,2)]+[o[-1]]; W=max(x.shape[1] for x in r); cv2.imwrite('/tmp/pai2.jpg',np.vstack([np.pad(x,((0,4),(0,W-x.shape[1]),(0,0))) for x in r])[...,::-1],[1,86])
