import rawpy,glob,numpy as np,cv2
B='/home/claude/ext/g200/x/gold200-dataset-2026-10-14/'
def pfm(p,a):
    with open(p,'wb') as f: f.write(b'PF\n%d %d\n-1.0\n'%(a.shape[1],a.shape[0])); f.write(a[::-1].astype('<f4').tobytes())
def dev(f,half=True,wb=None):
    r=rawpy.imread(f); kw=dict(use_camera_wb=True) if wb is None else dict(user_wb=wb)
    a=r.postprocess(half_size=half,output_color=rawpy.ColorSpace.Rec2020,gamma=(1,1),no_auto_bright=True,output_bps=16,highlight_mode=rawpy.HighlightMode.Clip,**kw)
    return a.astype(np.float32)/65535
if __name__=='__main__':
    ims=[]
    for n in (13,17,18):
        a=dev(glob.glob(B+f'digital/frame{n}*')[0]); np.save(f'dig{n}.npy',a); y=a@np.array([.2627,.678,.0593],np.float32); print(n,a.shape,np.percentile(y,[1,10,50,90,99,99.9]).round(4), 'media log',float(np.exp(np.log(y+1e-4).mean())))
        s=cv2.resize(a,None,fx=.4,fy=.4,interpolation=cv2.INTER_AREA); pfm(f'dig{n}.pfm',s); v=np.clip(s*(.18/np.exp(np.log(y+1e-4).mean())),0,1)**(1/2.2); h=700; ims.append(cv2.resize(v,(int(v.shape[1]*h/v.shape[0]),h)))
    cv2.imwrite('v_dig.jpg',np.hstack(ims)[...,::-1]*255)
