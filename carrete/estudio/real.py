import numpy as np,cv2
F=np.load('flat.npy')
def dens(n):
    t=np.load(f'neg{n}_raw.npy')/F; h,w=t.shape[:2]
    L=t[int(.2*h):int(.75*h),int(.008*w):int(.022*w)].reshape(-1,3); T=t[int(.006*h):int(.012*h),int(.2*w):int(.8*w)].reshape(-1,3)
    bl,bt=np.median(L,0),np.median(T,0); print(n,'base izq',bl.round(4),'arriba',bt.round(4))
    return -np.log10(np.maximum(t/bl,1e-4)),t/bl
CROP={13:(.045,.975,.03,.955),17:(.035,.965,.03,.95),18:(.035,.965,.03,.95)}   # x0,x1,y0,y1
def shifts(d):
    import itertools
    g=cv2.GaussianBlur(d[...,1],(0,0),1.5).astype(np.float32); o=[]
    for c in (0,2):
        a=cv2.GaussianBlur(d[...,c],(0,0),1.5).astype(np.float32); s=slice(400,1900),slice(400,3100); lap=lambda x: cv2.Laplacian(x,cv2.CV_32F,ksize=5)
        o.append(cv2.phaseCorrelate(lap(g[s]),lap(a[s]))[0])
    return o
if __name__=='__main__':
    for n in (13,17,18):
        d,t=dens(n); s=shifts(d); print('desplazamiento R,B frente a G',np.round(s,2))
        for c,(dx,dy) in zip((0,2),s):
            if abs(dx)<20 and abs(dy)<20: d[...,c]=cv2.warpAffine(d[...,c],np.float32([[1,0,-dx],[0,1,-dy]]),(d.shape[1],d.shape[0]),flags=cv2.INTER_CUBIC,borderMode=cv2.BORDER_REPLICATE)
        h,w=d.shape[:2]; x0,x1,y0,y1=CROP[n]; d=d[int(y0*h):int(y1*h),int(x0*w):int(x1*w)][:,::-1]
        if n!=13: d=cv2.rotate(d,cv2.ROTATE_90_CLOCKWISE if n in(17,18) else 0)
        np.save(f'D{n}.npy',d.astype(np.float32)); print(n,d.shape,np.percentile(d[::4,::4],[.5,5,50,95,99.5],axis=(0,1)).round(3).tolist())
