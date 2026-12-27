from app6 import *
from PIL import Image
def marco(l,cam):                                       # la Pen hace 18x24: 4:3
    h,w=l.shape[:2]; 
    if cam=='pen': 
        if w>h: W=min(w,int(h*4/3)); l=l[:int(W*3/4),(w-W)//2:(w-W)//2+W]
        else: H=min(h,int(w*4/3)); l=l[(h-H)//2:(h-H)//2+H,:int(H*3/4)]
    else:
        if w>h: H=min(h,int(w/1.5)); l=l[(h-H)//2:(h-H)//2+H,:int(H*1.5)]
        else: W=min(w,int(h/1.5)); l=l[:int(W*1.5),(w-W)//2:(w-W)//2+W]
    return np.ascontiguousarray(l)
def saca(nm,l,ev,cam,film,**k):
    t0=time.time(); a,i=revela(marco(l,cam),cam,film,ev,**k); f='/tmp/f6/%s_%s_%s.jpg'%(nm,cam,film); Image.fromarray(a).save(f,quality=93); print(nm,cam,film,'f/%.1f 1/%.0f err %.1f foco %.1f m caras %d  %.0f s'%(i['N'],i['t'],i['er'],i['foco'],i['caras'],time.time()-t0),a.shape,flush=True); return a,i
os.makedirs('/tmp/f6',exist_ok=True)
FOT=dict(rio=lambda:(luz_heic('ip15.heic',3200)[0],14.5),barca=lambda:(luz_heic('ip12.heic',3200)[0],14.5),te=lambda:(luz_heic('te.heic',3200)[0],8.),gorra=lambda:(jpg('gorra'),14.),jersey=lambda:(jpg('jersey'),11.),venecia=lambda:(jpg('venecia'),13.),tokio=lambda:(jpg('tokio'),6.),salon=lambda:(jpg('salon'),8.),guitarra=lambda:(jpg('guitarra'),11.),coche=lambda:(jpg('coche'),13.),taxi=lambda:(jpg('taxi'),8.))
MET=dict(rio=300.,barca=60.,te=.6,gorra=2.5,jersey=2.2,venecia=25.,tokio=6.,salon=3.,guitarra=2.,coche=6.,taxi=5.)
if __name__=='__main__':
    for f in sys.argv[1].split(','):
        l,e=FOT[f](); print(f,l.shape)
        for c in sys.argv[2].split(','):
            for pel in sys.argv[3].split(','): saca(f,l,e,c,pel,metros=MET[f])
