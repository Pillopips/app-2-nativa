import sys,os; from prueba3 import *
FO=[('m50.cr3',.2),('jersey',.1),('d80.nef',.2),('g12.cr2',.2),('gh4.rw2',.2),('30d.cr2',.5),('skate',.1),('coche',.1),('gorra',.1),('taxi',.0)]
k=int(sys.argv[1]); 
for i,(n,c) in enumerate(FO):
    if i%2!=k: continue
    l=lee(n,1500) if '.' in n else jpg(n,1500); b=n.split('.')[0]; e=mediov(l)
    lf=lee(n,1500,'foto') if '.' in n else l; q=dig(lf,mediov(lf)) if '.' in n else cv2.resize(cv2.imread(f'libres/{n}.png')[...,::-1].astype(f32)/255,(l.shape[1],l.shape[0]),interpolation=cv2.INTER_AREA); guarda(f'web/{b}-digital.jpg',q,84); L=limpia(l) if '.' in n else l
    for f in INFO: guarda(f'web/{b}-{f}.jpg',una(Film(f),L,e=e+c,limpio=True),84)
    print(b,flush=True)
