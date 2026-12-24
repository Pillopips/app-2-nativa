from app2 import *; from ip14 import heic,lin,P2R
import exifread
def luz_heic(f,lado=2400):
    a,g=heic(f,lado); l=lin(a)@P2R.T
    if g is not None: g=cv2.resize(g,(a.shape[1],a.shape[0]),interpolation=cv2.INTER_CUBIC); l=l*(1+3.5*np.clip(lin(np.clip(g,0,1)),0,1))[...,None]
    l=np.ascontiguousarray(l,f32); M.carrete_desmovil(p(l),l.shape[1],l.shape[0]); h,w=l.shape[:2]; r=1.5
    if w>=h: nw,nh=(w,int(w/r)) if w/h<r else (int(h*r),h)
    else: nw,nh=(int(h/r),h) if h/w<r else (w,int(w*r))
    y,x=(h-nh)//2,(w-nw)//2; return np.ascontiguousarray(l[y:y+nh,x:x+nw]),a[y:y+nh,x:x+nw]
def ev(f):
    t=exifread.process_file(open('/home/claude/ext/ip14/'+f,'rb'),details=False); g=lambda k:next((float(v.values[0]) for a,v in t.items() if a.endswith(k)),None); N,s,i=g('FNumber'),g('ExposureTime'),g('ISOSpeedRatings'); return 11. if not(N and s and i) else float(np.log2(N*N/s)-np.log2(i/100))
if __name__=='__main__':
    o=[]; h=620
    for f in ('IMG_5489.HEIC','te.heic','h48.heic','ip16.heic','ip15.heic','ip12.heic','se.heic','ip17.heic','ip13.heic'):
        try: l,a=luz_heic(f,2000)
        except Exception as e: print(f,str(e)[:90]); continue
        E=ev(f); fila=[a[...,::-1]*255]
        for cam,film in (('compacta','gold200'),('reflex','portra400'),('compacta','ultramax400')): n,i=revela(l,cam,film,E,liso=1,polvo=0.); i.pop('q'); fila.append(n[...,::-1])
        print(f,l.shape,'EV %.1f'%E,i); o.append(np.hstack([cv2.resize(x.astype(np.uint8),(int(x.shape[1]*h/x.shape[0]),h),interpolation=cv2.INTER_AREA) for x in fila]))
    for k,x in enumerate(o): cv2.imwrite('/tmp/h%d.jpg'%k,x,[1,86])
    w=max(x.shape[1] for x in o); T=[np.pad(x,((0,6),(0,w-x.shape[1]),(0,0))) for x in o]; cv2.imwrite('/tmp/hA.jpg',np.vstack(T[:4]),[1,85]); cv2.imwrite('/tmp/hB.jpg',np.vstack(T[4:]),[1,85])
