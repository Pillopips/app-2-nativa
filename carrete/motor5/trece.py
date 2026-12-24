from iph3 import *; import rawpy
def luz_dng(f,lado=2000):
    r=rawpy.imread('/home/claude/ext/ip14/'+f); print(f,r.color_desc,r.raw_type,r.sizes[:4])
    o=r.postprocess(half_size=r.raw_type==rawpy.RawType.Flat,use_camera_wb=True,output_color=rawpy.ColorSpace.Rec2020,gamma=(1,1),no_auto_bright=True,output_bps=16,highlight_mode=rawpy.HighlightMode.Clip).astype(f32)/65535
    k=lado/max(o.shape[:2]); o=cv2.resize(o,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); h,w=o.shape[:2]; nw,nh=(w,int(w/1.5)) if w>=h else (int(h/1.5),h)
    if nw>w or nh>h: nw,nh=(int(h*1.5),h) if w>=h else (w,int(w*1.5))
    y,x=(h-nh)//2,(w-nw)//2; return np.ascontiguousarray(o[y:y+nh,x:x+nw])
if __name__=='__main__':
    P13=['gold200','portra400','ultramax400','ektar100','portra160','portra800','kodak800','fuji400','superia400','cinestill800t','trix400','hp5','provia100f','velvia50','ektachrome100']
    import re; ids=sorted(set(re.findall(r'id: "([a-z0-9]+)"',open('/home/claude/app-2-nativa/carrete/app/Sources/Datos.swift').read()))); print(ids)
    ims=[]
    for f in ('ip15pro.dng',):
        try: ims.append((f,luz_dng(f),ev(f)))
        except Exception as e: print('DNG',e)
    for f in ('ip12.heic','ip15.heic'): ims.append((f,luz_heic(f,2000)[0],ev(f)))
    filas=[]
    for f,l,E in ims:
        H=330; t=[cv2.resize(digital(l,900)[...,::-1],(int(900*H/600) if l.shape[1]>l.shape[0] else 220,H),interpolation=cv2.INTER_AREA)]; print(f,l.shape,'EV %.1f'%E)
        for n in ids:
            try: a,i=revela(l,'compacta',n,E,liso=1,polvo=0.)
            except AssertionError: continue
            a=cv2.resize(a[...,::-1],(t[0].shape[1],H),interpolation=cv2.INTER_AREA); cv2.putText(a,n,(6,16),0,.45,(0,0,0),3); cv2.putText(a,n,(6,16),0,.45,(255,255,255),1); t.append(a)
        m=5 if t[0].shape[1]>300 else 14
        while len(t)%m: t.append(np.zeros_like(t[0]))
        filas.append(np.vstack([np.hstack(t[k:k+m]) for k in range(0,len(t),m)]))
    for k,x in enumerate(filas): cv2.imwrite('/tmp/t%d.jpg'%k,x,[1,88])
