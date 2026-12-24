from fotos3 import *; import glob,sys
def jpg(n,lado=1500):                                      # foto libre en JPG: se deshace la curva de cámara para recuperar luz
    a=cv2.imread(f'libres/{n}.png')[...,::-1].astype(f32)/255; k=lado/max(a.shape); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA if k<1 else cv2.INTER_CUBIC); a=np.clip(a,0,1); x=np.where(a<=.04045,a/12.92,((a+.055)/1.055)**2.4); y=x@np.array([.2126,.7152,.0722]); Y=y/(1.10-y); g=.18*(np.maximum(Y,1e-5)/.18)**.80/np.maximum(y,1e-5); return np.maximum((x*g[...,None])@colour.matrix_RGB_to_RGB('sRGB','ITU-R BT.2020',chromatic_adaptation_transform=None).T,0).astype(f32)
def una(F,l,comp=0.,e=None,limpio=False,**k):
    if F.p.luz<5000: l=cambia(l,5500,F.p.luz)
    e=mediov(l)+comp if e is None else e
    return copia(F,revela(F,l if limpio else limpia(l),e),**k)[0]
if __name__=='__main__':
    fs=list(INFO)
    for nm in sys.argv[1:]:
        l=lee(nm,1300) if '.' in nm else jpg(nm,1300); im=[dig(l,mediov(l))]+[una(Film(f),l,.2) for f in fs]; hoja(im[1:],4,f'v_m_{nm}.jpg',330)
