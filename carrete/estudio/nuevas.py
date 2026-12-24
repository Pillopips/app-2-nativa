import numpy as np,cv2,rawpy,time,tifffile
from motor import *
W=np.array([.2627,.678,.0593],f32); R='/home/claude/est/rawtest/'
def lee(f,half=True):
    if 'ip15' in f:
        t=tifffile.TiffFile(f); a=t.pages[0].pages[0].asarray().astype(f32)/65535; a=cv2.resize(a,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA); c=np.array(t.pages[0].tags['ColorMatrix2'].value,float); c=(c[0::2]/c[1::2]).reshape(3,3)
        M=np.linalg.inv(c); w=M@np.ones(3); w/=w[1]; Br=np.array([[.8951,.2664,-.1614],[-.7502,1.7135,.0367],[.0389,-.0685,1.0296]]); d65=np.array([.9504,1,1.0889]); ad=np.linalg.inv(Br)@np.diag((Br@d65)/(Br@w))@Br
        X2=np.array([[1.7167,-.3557,-.2534],[-.6667,1.6165,.0158],[.0176,-.0428,.9421]]); T=X2@ad@M; T/=T.sum(1,keepdims=True); return np.maximum(a@T.T.astype(f32),0)
    r=rawpy.imread(f); return r.postprocess(half_size=half,use_camera_wb=True,output_color=rawpy.ColorSpace.Rec2020,gamma=(1,1),no_auto_bright=True,output_bps=16,highlight_mode=rawpy.HighlightMode.Blend).astype(f32)/65535
def medio(l): y=cv2.resize(l,(300,200),interpolation=cv2.INTER_AREA)@W; return -np.log2(float(np.exp(np.log(np.maximum(y,2e-4)).mean())))-.9
def saca(l,comp=0.,claro=0.,**k): D=revela(l,medio(l)+comp,**k); return copia(D,claro=claro,suave=.5)
if __name__=='__main__':
    from comp import base
    import sys
    g=np.repeat(10**np.linspace(-1.8,.9,28)[None,:,None],8,0).repeat(3,2).astype(f32); D=revela(g,0,velo=0,grano=0,halo=0,nitidez=0); S=copia(D,ev=0)[0][4]*255; d=S-S[:,1:2]; print('GRISES: desvío máx. R',np.abs(d[:,0]).max().round(1),'B',np.abs(d[:,2]).max().round(1)); print(np.c_[np.linspace(-1.8,.9,28)/.301,S].round(0)[::3].tolist())
    for n,c in (('m50.cr3',0),('d80.nef',.0),('a7iv.arw',0),('d700.nef',0),('leicat.dng',0),('ip15.dng',0),('nex5x.dng',0),('mire.cr2',0),('gr3.dng',0),('gr.dng',0),('gh4.rw2',0)):
        l=lee(R+n); t=time.time(); b,ev=saca(l,.5,c); t=time.time()-t; k=n.split('.')[0]; y=np.median(l@W); q=base(l,medio(l)-1.5+.0); guarda(f's_{k}.jpg',b); guarda(f'o_{k}.jpg',q); print(k,l.shape,'%.1f s'%t,'copia',round(ev,2))
