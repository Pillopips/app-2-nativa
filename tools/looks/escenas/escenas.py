# Escenas de prueba propias (HDR → «foto de móvil» en sRGB), con el tipo de luz de los ejemplos de Dream y varias lunas para Impreso.
# Los paisajes salen de los HDRI libres (CC0) del paquete de npm @pmndrs/assets: en esta carpeta, `npm pack @pmndrs/assets@1.7.0`,
# descomprimirlo en npm/p, `pip install OpenEXR` y `mkdir -p esc`.   uso: python3 escenas.py [nombres]
import numpy as np,cv2,os,sys
from hdri import load,crop
R=np.random.default_rng(11); W,H=900,1200; W3=np.array([.2126,.7152,.0722],np.float32)
def eq(n): return load(f'npm/p/package/hdri/{n}.exr.js')
def expo(a,k=.18): y=a@W3; return a*(k/np.exp(np.log(y+1e-3).mean()))
def g(a,s): return cv2.GaussianBlur(a,(0,0),float(s)) if s<25 else cv2.resize(cv2.GaussianBlur(cv2.resize(a,(W//6,H//6),interpolation=cv2.INTER_AREA),(0,0),s/6),(W,H),interpolation=cv2.INTER_CUBIC)
def poly(pts,soft=.8):
    m=np.zeros((H*2,W*2),np.float32); cv2.fillPoly(m,[np.int32(np.array(p)*2) for p in (pts if isinstance(pts[0][0],(list,tuple)) else [pts])],1.,cv2.LINE_AA); m=cv2.resize(m,(W,H),interpolation=cv2.INTER_AREA); return cv2.GaussianBlur(m,(0,0),soft)
def curve(pts,n=14):   # polígono suavizado (Catmull-Rom cerrado)
    p=np.array(pts,np.float32); o=[]
    for i in range(len(p)):
        a,b,c,d=p[i-1],p[i],p[(i+1)%len(p)],p[(i+2)%len(p)]
        for t in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return [tuple(map(float,q)) for q in o]
def ell(cx,cy,rx,ry,ang=0): t=np.linspace(0,2*np.pi,90,endpoint=False); c,s=np.cos(np.radians(ang)),np.sin(np.radians(ang)); x,y=rx*np.cos(t),ry*np.sin(t); return list(zip((cx+c*x-s*y).tolist(),(cy+s*x+c*y).tolist()))
def put(im,m,c): return im*(1-m[...,None])+np.asarray(c,np.float32)*m[...,None]
def light(im,m,c): return im+m[...,None]*np.asarray(c,np.float32)
def persona(x,y,h,lado=0):   # silueta de persona de pie: centro x, pies en y, altura h
    s=h/8; f=[(0,-8),(.42,-7.75),(.5,-7.3),(.42,-6.85),(.25,-6.65),(.28,-6.45),(.95,-6.2),(1.15,-5.6),(1.22,-4.4),(1.1,-3.4),(.85,-3.5),(.86,-4.6),(.78,-3.7),(.72,-2.2),(.62,-.1),(.95,.05),(.15,.05),(.12,-1.9),(-.08,-1.9),(-.15,.05),(-.95,.05),(-.6,-.1),(-.68,-2.2),(-.8,-3.7),(-.86,-4.6),(-.85,-3.5),(-1.1,-3.4),(-1.22,-4.4),(-1.15,-5.6),(-.95,-6.2),(-.28,-6.45),(-.25,-6.65),(-.42,-6.85),(-.5,-7.3),(-.42,-7.75)]
    return curve([(x+(a+lado*b*.03)*s,y+b*s) for a,b in f],6)
def foto(lin,ev=0,noise=.012,sat=1.0,wb=(1,1,1)):   # lo que haría un móvil
    x=np.maximum(lin*2**ev*np.array(wb,np.float32),0); x=x+.04*g(np.minimum(x,30),9)+.02*g(np.minimum(x,30),40)
    x=x+R.normal(0,1,x.shape).astype(np.float32)*noise*np.sqrt(x*.5+.004); y=np.maximum(x@W3,1e-5)[...,None]
    t=y*(1+y/9)/(1+y); x=x*(t/y); x=np.clip(x*1.45,0,1); v=np.where(x<=.0031308,x*12.92,1.055*np.power(np.maximum(x,1e-8),1/2.4)-.055); s=v*v*(3-2*v); v=.65*v+.35*s; l=(v@W3)[...,None]; return np.clip(l+(v-l)*sat,0,1).astype(np.float32)
S={}
def add(n):
    def d(f): S[n]=f; return f
    return d
yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
@add('coche')
def _():
    b=expo(crop(eq('dawn'),215,5,52),.055); b=b*np.array([.62,.8,1.35],np.float32)
    ground=np.clip((yy-760)/80+.15*np.sin(xx/70)+.1*np.sin(xx/23),0,1); b=b*(1-ground[...,None]*.93)
    # coche de tres cuartos
    body=curve([(300,850),(312,800),(360,772),(470,756),(520,712),(590,692),(690,694),(745,730),(770,770),(812,790),(818,850),(800,880),(330,884)],8); m=poly(body); b=put(b,m,(.020,.022,.032))
    cr=curve([(500,752),(545,716),(600,702),(680,704),(725,740),(700,752)],8); b=put(b,poly(cr),(.05,.075,.12))
    for cx,cy,r in ((360,884,34),(738,880,36)): b=put(b,poly(ell(cx,cy,r,r)),(.006,.006,.008))
    top=poly([(470,756),(745,732),(770,770),(520,762)],3); b=light(b,top,(.05,.04,.09))
    for cx,cy,rx,ry in ((330,814,21,13),(452,806,24,15)): b=light(b,poly(ell(cx,cy,rx,ry,-6)),(22,20,17))
    for cx,cy in ((322,848),(456,846)): b=light(b,poly(ell(cx,cy,16,6)),(9,3.4,.7))
    # niebla iluminada y suelo
    d=np.exp(-(((xx-380)/300)**2+((yy-800)/210)**2)); b=b+d[...,None]*np.array([.26,.17,.13],np.float32)
    d=np.exp(-(((xx-330)/240)**2+((yy-940)/70)**2)); b=b+d[...,None]*np.array([.8,.36,.12],np.float32)*(.5+.5*g(R.random((H,W)).astype(np.float32),3)[...,None]*1.)
    # flores y hierba delante, desenfocadas
    for i in range(16):
        x,y,r=R.uniform(0,W),R.uniform(900,1180),R.uniform(9,26); b=light(b,g(poly(ell(x,y,r,r*1.2)),7),np.array([.55,.13,.07])*R.uniform(.3,1.1))
    for i in range(6): x,y,r=R.uniform(0,W),R.uniform(330,650),R.uniform(20,40); b=light(b,g(poly(ell(x,y,r,r*1.2)),12),np.array([.55,.16,.10])*R.uniform(.4,1))
    return foto(b,.2)
@add('persona')
def _():
    b=expo(crop(eq('venice'),60,1,50),.20); b=b*np.array([.9,.95,1.15],np.float32)
    s=np.exp(-((yy-590)/70)**2)*np.exp(-((xx-250)/330)**2); b=b+s[...,None]*np.array([3.2,1.35,.32],np.float32)
    r=np.exp(-((yy-760)/110)**2)*np.exp(-((xx-260)/150)**2)*(.6+.4*np.sin(yy/5)); b=b+r[...,None]*np.array([.9,.34,.08],np.float32)
    b=put(b,np.clip((yy-930-20*np.sin(xx/200))/6,0,1),(.012,.012,.014)); b=put(b,poly(persona(520,1030,560)),(.010,.010,.014)); return foto(b,.1)
@add('cabana')
def _():
    b=expo(crop(eq('dawn'),200,6,55),.05); b=b*np.array([.45,.7,1.5],np.float32)
    hill=np.clip((yy-800-60*np.sin(xx/330+1))/8,0,1); b=put(b,hill,(.012,.014,.02))
    b=put(b,poly([(250,850),(250,690),(400,590),(560,690),(560,850)]),(.02,.018,.02)); b=put(b,poly([(235,696),(400,574),(578,696),(560,704),(400,596),(250,704)]),(.008,.008,.012))
    for x0,x1 in ((300,372),(430,520)): b=light(b,poly([(x0,725),(x1,725),(x1,815),(x0,815)]),(10,5.0,1.35)); b=put(b,poly([((x0+x1)/2-3,725),((x0+x1)/2+3,725),((x0+x1)/2+3,815),((x0+x1)/2-3,815)]),(.05,.03,.02))
    d=np.exp(-(((xx-410)/230)**2+((yy-900)/46)**2)); b=b+d[...,None]*np.array([.55,.22,.05],np.float32)
    b=light(b,g(poly([(0,935),(250,915),(255,935),(0,965)]),4),(1.9,.75,.16)); return foto(b,.35)
@add('feria')
def _():
    b=expo(crop(eq('dawn'),150,14,58),.07); b=b*np.array([.6,.7,1.35],np.float32); b=put(b,np.clip((yy-1010-10*np.sin(xx/60))/6,0,1),(.010,.010,.014))
    cx,cy=560,470
    b=put(b,poly([(cx-26,cy),(cx+26,cy),(cx+40,1040),(cx-40,1040)]),(.05,.02,.02)); b=light(b,poly([(cx-12,cy+40),(cx+12,cy+40),(cx+18,1000),(cx-18,1000)]),(2.2,.75,.12))
    disc=poly(ell(cx,cy,330,78,-7)); b=put(b,disc,(.22,.05,.02)); b=light(b,poly(ell(cx,cy-46,110,40,-7)),(1.7,.5,.12))
    for k in range(56):
        t=2*np.pi*k/56
        for rx,ry,c,q in ((322,74,(7,7.5,4.6),5),(236,52,(8,3.6,.6),5),(140,30,(5,7,4),4)):
            x,y=rx*np.cos(t),ry*np.sin(t); a=np.radians(-7); b=light(b,poly(ell(cx+np.cos(a)*x-np.sin(a)*y,cy+np.sin(a)*x+np.cos(a)*y,q,q)),c)
    for k in range(9):
        x0=cx-300+k*74; x1=x0-60+R.uniform(-8,8); y1=720+R.uniform(-40,60); cv2.line(b,(int(x0),int(cy+30)),(int(x1),int(y1)),(.03,.02,.03),2,cv2.LINE_AA); b=put(b,poly(ell(x1,y1+22,13,26,20)),(.012,.010,.014)); b=put(b,poly(ell(x1-3,y1-8,8,9)),(.012,.010,.014))
    for i in range(14): b=light(b,poly(ell(R.uniform(0,W),R.uniform(985,1030),R.uniform(4,9),R.uniform(3,7))),np.array([(7,3,.7),(6,6,5),(6,.7,.3)][R.integers(3)])*R.uniform(.5,1.2))
    b=put(b,poly(persona(190,1190,470)),(.03,.012,.012)); return foto(b,.25)
@add('jersey')
def _():
    b=expo(crop(eq('dawn'),170,16,50),.10); b=b*np.array([.6,.75,1.35],np.float32); d=np.exp(-(((xx-800)/160)**2+((yy-520)/90)**2)); b=b+d[...,None]*np.array([1.6,.75,.2],np.float32)
    for i in range(18): b=light(b,poly(ell(R.uniform(620,900),R.uniform(430,620),8,8)),(6,4.6,1.7))
    p=persona(430,1700,1480); b=put(b,poly(p),(.16,.028,.022)); lf=np.clip((xx-430)/160,0,1); b=b+(poly(p)*lf)[...,None]*np.array([.16,.035,.02],np.float32)
    b=put(b,poly(ell(430,335,72,92)),(.115,.062,.043)); b=b+(poly(ell(430,335,72,92))*np.clip((xx-430)/72,0,1))[...,None]*np.array([.17,.085,.045],np.float32); b=put(b,poly(curve([(350,330),(362,262),(430,232),(500,262),(510,330),(482,296),(430,286),(380,296)],8)),(.014,.010,.009)); return foto(b,.3)
@add('plaza')
def _():
    b=expo(crop(eq('sunset'),30,8,62),.12); b=b*np.array([.95,.9,1.15],np.float32)
    for x,y in ((210,560),(420,590),(640,600),(790,540)): b=put(b,poly([(x-4,y),(x+4,y),(x+5,820),(x-5,820)]),(.02,.02,.025)); b=light(b,poly(ell(x,y-8,13,15)),(12,6.2,1.9))
    return foto(b,.25)
@add('interior')
def _(): return foto(expo(crop(eq('esplanade'),35,6,60),.12),.2)
@add('bosque')
def _(): return foto(expo(crop(eq('forest'),40,6,60),.17),.1)
@add('campo')
def _(): return foto(expo(crop(eq('sunrise'),70,3,60),.17),.0)
@add('ciudad')
def _(): return foto(expo(crop(eq('city'),110,14,66),.17),.1)
@add('playa')
def _(): return foto(expo(crop(eq('venice'),75,2,62),.17),.1)

def luna(b,cx,cy,r,br,fase=1.0,ang=-20,halo=.03):   # luna con mares; fase 1 = llena, .3 = creciente
    d=np.hypot(xx-cx,yy-cy); m=np.clip((r-d)+.5,0,1); a=np.radians(ang); u=((xx-cx)*np.cos(a)+(yy-cy)*np.sin(a))/r; v=(-(xx-cx)*np.sin(a)+(yy-cy)*np.cos(a))/r
    lit=np.clip((u-(1-2*fase)*np.sqrt(np.clip(1-v*v,0,1)))*r*.35+.5,0,1) if fase<1 else np.ones_like(m)
    t=g(np.random.default_rng(5).standard_normal((H,W)).astype(np.float32),r*.16); t=(t-t.mean())/t.std(); tex=np.clip(.92-.16*np.clip(t,0,2.2),.45,1)
    return b+(m*lit*tex*br)[...,None]*np.array([1,.95,.85],np.float32)+(np.exp(-(d/(r*4))**2)*halo*br)[...,None]*np.array([.9,.95,1.1],np.float32)
@add('luna')
def _():
    b=expo(crop(eq('dawn'),215,10,55),.05); b=b*np.array([.7,.85,1.3],np.float32); b=luna(b,610,300,34,3.0); b=put(b,np.clip((yy-930-40*np.sin(xx/170))/6,0,1),(.010,.011,.014)); b=put(b,poly([(120,960),(120,780),(260,700),(400,780),(400,960)]),(.012,.012,.014)); b=light(b,poly([(230,820),(290,820),(290,890),(230,890)]),(6,3,.8)); return foto(b,.4)
@add('luna2')
def _():   # creciente y estrellas sobre un cielo con nubes
    b=expo(crop(eq('dawn'),150,22,55),.035); b=b*np.array([.6,.8,1.4],np.float32); b=luna(b,300,360,46,2.6,.28,200)
    for i in range(70): x,y=R.uniform(0,W),R.uniform(0,760); b=light(b,poly(ell(x,y,1.6,1.6),.6),np.array([1,1,1.1])*R.uniform(.4,2.2))
    b=put(b,np.clip((yy-880-25*np.sin(xx/90)-12*np.sin(xx/31))/5,0,1),(.008,.009,.012)); return foto(b,.5)
@add('lunadia')
def _():   # luna de día con nubes
    b=expo(crop(eq('sky'),190,24,55),.20); b=luna(b,640,420,30,.55,.75,30,0); return foto(b,0)
@add('luna3')
def _():   # teleobjetivo: luna grande
    b=expo(crop(eq('dawn'),215,16,40),.05); b=b*np.array([.75,.85,1.2],np.float32); b=luna(b,430,470,130,1.4); b=put(b,np.clip((yy-960-60*np.sin(xx/210))/6,0,1),(.010,.011,.014)); return foto(b,.4)
@add('sol')
def _(): return foto(expo(crop(eq('sunrise'),0,8,55),.10),.1)
if __name__=='__main__':
    os.makedirs('esc',exist_ok=True); sel=sys.argv[1:] or list(S)
    for n in sel: cv2.imwrite(f'esc/{n}.png',(S[n]()[...,::-1]*255+.5).astype(np.uint8)); print(n)
    import glob; ims=[]
    for p in sorted(glob.glob('esc/*.png')): a=cv2.imread(p); a=cv2.resize(a,(int(a.shape[1]*420/a.shape[0]),420),interpolation=cv2.INTER_AREA); c=np.zeros((420,330,3),np.uint8); q=a[:,:330]; c[:q.shape[0],:q.shape[1]]=q; cv2.putText(c,os.path.basename(p)[:-4],(6,18),0,.55,(255,255,255),1); ims.append(c)
    while len(ims)%7: ims.append(np.zeros_like(ims[0]))
    cv2.imwrite('escenas.jpg',np.vstack([np.hstack(ims[i:i+7]) for i in range(0,len(ims),7)]))
