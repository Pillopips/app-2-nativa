import rawpy,numpy as np,cv2,pillow_heif,colour,exifread,tifffile
from PIL import Image,ImageOps
pillow_heif.register_heif_opener(); f32=np.float32; P='/home/claude/ext/ip14/'
P2R=colour.matrix_RGB_to_RGB('Display P3','ITU-R BT.2020',chromatic_adaptation_transform=None).astype(f32); lin=lambda s: np.where(s<=.04045,s/12.92,((s+.055)/1.055)**2.4).astype(f32)
def heic(f,lado=1600):
    h=pillow_heif.open_heif(P+f); im=ImageOps.exif_transpose(Image.open(P+f)).convert('RGB'); a=np.asarray(im).astype(f32)/255; k=lado/max(a.shape); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); g=None
    for u,ids in h[0].info['aux'].items():
        if 'hdrgainmap' in u: g=np.asarray(h[0].get_aux_image(ids[0]).to_pillow()).astype(f32)/255; g=g[...,0] if g.ndim==3 else g
    return a,g
if __name__=='__main__':
    t=tifffile.TiffFile(P+'IMG_5488.DNG'); pg=t.pages[0]; tg=pg.tags; [print(k,tg[k].value if k in tg else None) for k in ('ColorMatrix1','ColorMatrix2','ForwardMatrix1','ForwardMatrix2','AsShotNeutral','CalibrationIlluminant1','CalibrationIlluminant2','BaselineExposure','WhiteLevel','BlackLevel','NoiseProfile','AnalogBalance')]
    r=rawpy.imread(P+'IMG_5488.DNG'); R=r.raw_image_visible.astype(f32); q=(R-528)/(4095-528); print('saturado',(R>=3575).mean(),'tope',q.max()); c=r.raw_colors_visible
    for wb,n in (('cam','cam'),('sol','sol')):
        o=r.postprocess(half_size=True,use_camera_wb=wb=='cam',user_wb=None if wb=='cam' else list(r.daylight_whitebalance[:3])+[r.daylight_whitebalance[1]],output_color=rawpy.ColorSpace.sRGB,gamma=(2.2,4.5),no_auto_bright=False,output_bps=8); k=900/max(o.shape); cv2.imwrite('/tmp/ip_%s.jpg'%n,cv2.resize(o,None,fx=k,fy=k,interpolation=cv2.INTER_AREA)[...,::-1])
    a,g=heic('IMG_5489.HEIC',900); b,g2=heic('te.heic',900); print('mapa',g.shape,g.min(),g.max(),np.percentile(g,[50,90,99]),g2.shape,np.percentile(g2,[50,90,99])); h=900
    v=[cv2.imread('/tmp/ip_cam.jpg'),cv2.imread('/tmp/ip_sol.jpg'),(a[...,::-1]*255).astype(np.uint8),cv2.cvtColor((cv2.resize(g,(a.shape[1],a.shape[0]))*255).astype(np.uint8),cv2.COLOR_GRAY2BGR),(b[...,::-1]*255).astype(np.uint8)]; cv2.imwrite('/tmp/ip.jpg',np.hstack([cv2.resize(x,(int(x.shape[1]*h/x.shape[0]),h)) for x in v]),[1,85])
