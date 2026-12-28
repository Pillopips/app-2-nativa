exec(open('cabecera.py').read().split('F=[]')[0])
import glob,time
t=time.time(); fs=sorted(glob.glob('/home/claude/ext/imz/f/*'))+sorted(glob.glob('/home/claude/ext/ipm/*.heic')); done={i for i,*_ in ESC}
def abre(f,lado=700):
    if f.endswith('.heic'): 
        try: x,g=heic(('../imz/f/' if '/imz/' in f else '../ipm/')+os.path.basename(f),lado)
        except Exception: return None
        l=np.ascontiguousarray(lin(x)@P2R.T,f32)
        if g is not None: g=np.ascontiguousarray(1+3.5*lin(np.clip(cv2.resize(g,(x.shape[1],x.shape[0])),0,1)),f32)
        M.carrete_deshaz(p(l),p(g) if g is not None else None,l.shape[1],l.shape[0]); return l
    x=cv2.imread(f)
    if x is None: return None
    x=x[...,::-1]; k=lado/max(x.shape[:2]); x=cv2.resize(x,None,fx=k,fy=k,interpolation=cv2.INTER_AREA).astype(f32)/255; l=np.ascontiguousarray(lin(x)@SR.T,f32); M.carrete_deshaz(p(l),None,l.shape[1],l.shape[0]); return l
if __name__=='__main__':
    for f in fs:
        l=abre(f)
        if l is None: print('NO',f,flush=True); continue
        print(f.split('ext/')[1],flush=True); revela(l,'compacta','portra400',13.,24.,liso=1,polvo=0.,lado=400,con=False,metros=300.)
