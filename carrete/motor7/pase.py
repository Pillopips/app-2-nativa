# Un pase completo: todas las escenas por todos los carretes de la app. Uso: LIB=motor.so python3 pase.py NOMBRE [carretes] [escenas]
from lote import *; import pickle
FILM='trix400 hp5plus400 kodachrome64 velvia50 ektachromee100 gold200 portra400 ultramax400 ektar100 superia400 fuji400 kodak800 cinestill800t'.split()
SAL='/home/claude/est/pases/'
def camara_de(n,g,film): return 'reflex' if g or n in('tulipanes','pan y café','mesa','vela') else 'compacta'
if __name__=='__main__':
    nom=sys.argv[1]; fl=sys.argv[2].split(',') if len(sys.argv)>2 and sys.argv[2] else FILM; es=sys.argv[3].split(',') if len(sys.argv)>3 else None; os.makedirs(SAL+nom,exist_ok=True); t0=time.time()
    for i,n,c,mt,g in ESC:
        if es and i not in es: continue
        l=luz(i,1500); l=np.ascontiguousarray(cv2.resize(l,None,fx=.6,fy=.6,interpolation=cv2.INTER_AREA),f32); e=EV(i,c); cam=camara_de(n,g,None)
        if not os.path.exists(SAL+'d_%s.png'%i): cv2.imwrite(SAL+'d_%s.png'%i,digital(l,900)[...,::-1])
        q=None
        for fi in fl:
            ev=max(e,6. if cam=='reflex' else 7.) if c in('noche','interior') else e      # el móvil suma varias fotos de noche: aquí, la luz justa para que la película la vea como la vería en mano
            a,inf=revela(l,cam,fi,ev,liso=1,polvo=0.,lado=900,con=bool(g),metros=float(mt)); cv2.imwrite(SAL+nom+'/%s_%s.png'%(i,fi),a[...,::-1])
        print(i,n,'%.0f s'%(time.time()-t0),flush=True)
