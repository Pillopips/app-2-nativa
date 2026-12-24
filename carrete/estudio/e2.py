# el Gold 200 de Editor 2 con el código del iPhone (tools/procesador)
import sys,json; sys.argv=['x']; sys.path.insert(0,'/home/claude/app-2-nativa/motor/pruebas'); sys.path.insert(0,'/home/claude/app-2-nativa/tools/procesador')
import comparar as K, numpy as np, cv2
sys.path.insert(0,'/home/claude/est')
def e2(a,fid,s=1): return K.original(a.astype(np.float32),dict(filterId=fid,strength=s))
if __name__=='__main__':
    from comp import base
    for n in (13,17,18):
        s=np.load(f'/home/claude/est/dig{n}.npy'); y=s@np.array([.2627,.678,.0593]); a=base(s,np.log2((.2 if n==13 else .15)/np.median(y))); h=1757/max(a.shape); a=np.clip(cv2.resize(a.astype(np.float32),None,fx=h,fy=h,interpolation=cv2.INTER_AREA),0,1); a=np.round(a*255)/255; W=lambda f,x: cv2.imwrite(f,(np.clip(x,0,1)[...,::-1]*255+.5).astype(np.uint8))
        W(f'/home/claude/est/n{n}.png',a)
        for i,f in enumerate(('look:film:Gold 200','Kodak KG2','Kodak KG1')): W(f'/home/claude/est/e2_{n}-{i}.png',e2(a,f))
        print(n,'ok')
