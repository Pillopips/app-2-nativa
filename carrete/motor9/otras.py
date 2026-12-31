# escenas normales (día, gente, noche, interior) con la P1600, para el control y para la página
import os; os.environ['TAB']='/tmp/est31/pel2.bin'; os.environ['LIB']='/tmp/lib06g.so'
import sys; from comun import *; import app2
sys.path.insert(0,'/home/claude/est'); import control2 as k2
ok=[]
for e in b7.E:
    k,n,ev,mt=e[:4]
    try: l=b7.luz(k,1500)
    except Exception as x: print('no',n,type(x).__name__); continue
    d=digital(l,900); cv2.imwrite('/tmp/est31/o/d_%s.png'%n.replace(' ','_'),d[...,::-1]); R=k2.num('/tmp/est31/o/d_%s.png'%n.replace(' ','_'))
    for f in ('ektachromep1600','velvia50','ektachromee100'):
        a,i=revela(l,'reflex' if mt<8 else 'compacta',f,float(ev),liso=1,polvo=0.,lado=900,con=False,metros=float(mt)); p='/tmp/est31/o/%s_%s.png'%(n.replace(' ','_'),f); cv2.imwrite(p,a[...,::-1]); w=k2.avisos(k2.num(p),R,f)
        if w: print(n,f,w,flush=True)
    ok.append(n)
print(len(ok),ok)
