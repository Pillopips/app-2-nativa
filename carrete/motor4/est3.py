from skimage.color import rgb2lab
import numpy as np,cv2
f32=np.float32
def st(n,a):
    a=cv2.resize(a.astype(f32),(900,int(a.shape[0]*900/a.shape[1])),interpolation=cv2.INTER_AREA); L=rgb2lab(np.clip(a,0,1)); y=L[...,0]; c=np.hypot(L[...,1],L[...,2]); hp=y-cv2.GaussianBlur(y.astype(f32),(0,0),1.5); sh=y<30
    print('%-18s L 1/5/25/50/75/95/99'%n,np.percentile(y,[1,5,25,50,75,95,99]).round(0),'croma %.1f/%.1f'%(np.median(c),np.percentile(c,90)),'fino %.2f'%hp.std())
