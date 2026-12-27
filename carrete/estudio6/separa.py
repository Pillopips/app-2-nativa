# Cuánto se parece cada película a las demás, con diez fotos reales y copia lisa (sin grano): diferencia media de color y tono
import os; os.environ['TAB']='/home/claude/est/peliculas3.bin'
from prol import *; from paisajes import jpg; import colour,pickle,sys
APP=['gold200','portra400','ultramax400','ektar100','superia400','fuji400','cinestill800t','trix400','hp5plus400','kodachrome64','velvia50','ektachromee100','kodak800']
NUE='kodacolor100 c200 fuji200 superia200 reala100 pro160ns pro400h aerocolor2460 vision250d vision500t verita200d cinestill400d phoenix200 lomocolor100 lomochromepurple lomochrometurquoise lomochromemetropolis provia100f astia100f agfachrome100 kodachrome25 kodachrome200 acros100 fp4plus125 tmax100 doublex5222 delta3200'.split()
if __name__=='__main__':
    red=lambda l,n=900: np.ascontiguousarray(cv2.resize(l,None,fx=n/max(l.shape[:2]),fy=n/max(l.shape[:2]),interpolation=cv2.INTER_AREA),f32)
    ims=[('presa',luz_heic('ip17.heic',2000)[0],14.),('río',luz_heic('ip15.heic',2000)[0],13.),('barca',luz_heic('ip12.heic',2000)[0],14.),('té',luz_heic('te.heic',2000)[0],8.),('mesa',proraw(2000),12.)]+[(n,jpg(n),e) for n,e in (('gorra',12.),('jersey',10.),('venecia',13.),('tokio',6.),('salon',8.))]
    R={}; t0=time.time()
    for nm,l,e in ims:
        l=red(l)
        for f in APP+NUE:
            a,i=revela(l,'reflex',f,e,liso=1,polvo=0.,lado=900,con=False); R[f,nm]=a
        print(nm,l.shape,'%.0f s'%(time.time()-t0),flush=True)
    pickle.dump((R,[x[0] for x in ims],APP,NUE),open('/tmp/separa.pkl','wb'))
