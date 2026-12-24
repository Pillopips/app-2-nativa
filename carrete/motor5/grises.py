from app2 import *; import colour,re
ids=sorted(set(re.findall(r'id: "([a-z0-9]+)"',open('/home/claude/app-2-nativa/carrete/app/Sources/Datos.swift').read()))-{'compacta','reflex','desechable'})
h,w=1200,1800; l=np.zeros((h,w,3),f32); E=np.linspace(-4,2.5,14)
for i,e in enumerate(E): x=i%7; y=i//7; l[y*600:(y+1)*600,x*w//7:(x+1)*w//7]=.18*2**e
l=cv2.GaussianBlur(l,(0,0),3)
for n in ids:
    a,i=revela(l,'reflex',n,13,liso=1,polvo=0.,lado=900,con=False); H,W=a.shape[:2]; s=[]
    for k in range(14):
        x=(k%7+.5)*W/7; y=(k//7+.5)*H/2; s.append(a[int(y)-40:int(y)+40,int(x)-20:int(x)+20].reshape(-1,3).mean(0))
    L=colour.XYZ_to_Lab(colour.sRGB_to_XYZ(np.array(s)/255),[.3127,.329]); print('%-15s'%n,'L',' '.join('%3d'%v for v in L[:,0]),'| a',' '.join('%3d'%v for v in L[:,1]),'| b',' '.join('%3d'%v for v in L[:,2]))
