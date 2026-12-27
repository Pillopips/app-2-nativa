from app6 import *
# carta: puntos de luz y rejilla sobre gris, para ver la mancha y la deformación de cada lente
w,h=3130,2087; l=np.full((h,w,3),.05,f32); 
for i in range(0,13): x=int(40+i*(w-80)/12); l[:,x-1:x+2]=.6
for i in range(0,9): y=int(40+i*(h-80)/8); l[y-1:y+2]=.6
for i in range(12):
    for j in range(8): x=int(40+(i+.5)*(w-80)/12); y=int(40+(j+.5)*(h-80)/8); l[y-1:y+2,x-1:x+2]=8.
for c in ('quicksnap','mju2','pen','t2','xa2','l35af','c35','gr1','konica','desechable','compacta'):
    L=l if c!='pen' else l[:,:int(h*4/3)]; L=np.ascontiguousarray(L); t0=time.time(); a,i=revela(L,c,'ektachromee100',11. if c!='pen' else 11.,liso=1,polvo=0.,lado=max(L.shape[:2]),con=False); Image=None
    cv2.imwrite('/tmp/carta_%s.png'%c,a[...,::-1]); print(c,'f/%.1f 1/%.0f %.1f s'%(i['N'],i['t'],time.time()-t0),a.shape)
T=[]
for c in ('quicksnap','mju2','pen','t2','xa2','l35af','c35','gr1','konica','desechable','compacta'):
    a=cv2.imread('/tmp/carta_%s.png'%c); H,W=a.shape[:2]; q=lambda cx,cy,s=150:cv2.resize(a[max(0,cy-s//2):cy+s//2,max(0,cx-s//2):cx+s//2],(300,300),interpolation=cv2.INTER_NEAREST); cel=(w-80)/12,(h-80)/8
    pt=lambda i,j:(int(40+(i+.5)*cel[0]),int(40+(j+.5)*cel[1])); n=int((W-40)/cel[0]); r=np.hstack([q(*pt(6 if c!='pen' else 5,4)),q(*pt(8 if c!='pen' else 7,5)),q(*pt(10 if c!='pen' else 8,6)),q(*pt(min(11,n-1),7)),q(*pt(min(11,n-1),4)),q(*pt(6 if c!='pen' else 5,7))]); cv2.putText(r,c,(8,28),0,.9,(255,255,255),2); T.append(r)
cv2.imwrite('/tmp/carta.png',np.vstack(T))
