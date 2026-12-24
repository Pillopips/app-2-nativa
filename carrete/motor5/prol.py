from iph3 import *; import tifffile,colour
def proraw(lado=2400):
    t=tifffile.TiffFile('/home/claude/ext/ip14/ip15pro.dng'); q=t.pages[0]; z=q.pages[0]
    a=z.asarray().astype(f32)/65535; k=lado/max(a.shape[:2]); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); r=lambda n:np.array(q.tags[n].value,float).reshape(-1,2)
    cm=lambda n:(r(n)[:,0]/r(n)[:,1]).reshape(3,3); C=cm('ColorMatrix2'); n=r('AsShotNeutral'); n=n[:,0]/n[:,1]; W=np.linalg.solve(C,n); W/=W[1]; A=colour.adaptation.matrix_chromatic_adaptation_VonKries(W,colour.xy_to_XYZ([.3127,.329]),'Bradford'); XR=np.linalg.inv(colour.RGB_COLOURSPACES['ITU-R BT.2020'].matrix_RGB_to_XYZ); M_=XR@A@np.linalg.inv(C); M_/=(M_@n)[1]
    be=r('BaselineExposure')[0]; be=be[0]/be[1]; be=be-4 if be>2 else be; o=np.maximum(a@M_.T.astype(f32),0); print('blanco de la escena',W.round(3),'exp. base %.2f'%be,'máx',a.max(),'percentiles',np.percentile(o,[1,50,99]).round(4)); o=np.rot90(o,-1)
    h,w=o.shape[:2]; nw,nh=(w,int(w/1.5)) if w>=h else (int(h/1.5),h); y,x=(h-nh)//2,(w-nw)//2; return np.ascontiguousarray(o[y:y+nh,x:x+nw],f32)
if __name__=='__main__':
    l=proraw(); E=ev('ip15pro.dng'); print(l.shape,'EV %.1f'%E); t=[digital(l,900)]
    for cam,n in (('compacta','gold200'),('reflex','portra400'),('compacta','superia400'),('compacta','cinestill800t'),('reflex','ektachromee100'),('compacta','trix400')): a,i=revela(l,cam,n,E,liso=1,polvo=0.); i.pop('q'); print(n,i); t.append(a)
    t=[cv2.resize(x,(480,720),interpolation=cv2.INTER_AREA) for x in t]; cv2.imwrite('/tmp/pr.jpg',np.hstack(t)[...,::-1],[1,88])
