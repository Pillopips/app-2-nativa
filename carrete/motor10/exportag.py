# Saca del motor en Python (motor3 + motor4) los números de cada película y los deja en un solo archivo para la app.
# Se ejecuta en la carpeta de trabajo (/home/claude/est), con motor3 y motor4 copiados dentro:  python3 exporta.py peliculas.bin
import sys,struct,types,numpy as np
_a=types.ModuleType('ajuste'); _a.muestra=None; sys.modules['ajuste']=_a
from laboratorio import *
import laboratorio as lb,emulsion as em,escaner3 as e3,motor3 as m3
import fotos3 as fo,colour
# --- candidatas del estudio (27-12-2026). grano: RMS de la hoja si la hay (diapositiva .055 x RMS; blanco y negro .09 x RMS); en negativo de color, por ISO y tipo
NUEVAS=dict(kodacolor100=('Kodak Kodacolor 100',.82,.95,.013,.0035,.95,100),c200=('Fujifilm C200',1.,1.,.012,.003,1.,200),fuji200=('Fujifilm 200',1.,1.,.012,.003,1.,200),superia200=('Fujifilm Superia 200',.98,1.,.012,.003,1.,200),reala100=('Fujifilm Reala 100',.75,.9,.011,.003,.95,100),pro160ns=('Fujifilm Pro 160NS',.72,.9,.011,.003,.95,160),pro400h=('Fujifilm Pro 400H',.9,1.,.012,.003,1.,400),aerocolor2460=('Kodak Aerocolor (SantaColor 100)',.8,.95,.05,.012,.95,100),vision250d=('Kodak Vision3 250D',.72,.9,.003,.001,.95,250),vision500t=('Kodak Vision3 500T',.95,1.,.003,.001,1.,500),verita200d=('Kodak Verita 200D',.75,.9,.012,.003,.95,200),cinestill400d=('CineStill 400D',.95,1.,.15,.022,1.05,400),phoenix200=('Harman Phoenix 200',1.5,1.15,.09,.025,1.05,200),lomocolor100=('Lomography Color 100',.85,.95,.012,.003,1.,100),lomochromepurple=('LomoChrome Purple',1.15,1.05,.012,.003,1.,400),lomochrometurquoise=('LomoChrome Turquoise',1.2,1.05,.012,.003,1.,400),lomochromemetropolis=('LomoChrome Metropolis',1.15,1.05,.012,.003,1.,400),
  provia100f=('Fujifilm Provia 100F',.45,.8,.006,.001,.8,100),astia100f=('Fujifilm Astia 100F',.4,.8,.006,.001,.8,100),agfachrome100=('Agfachrome RSX 100',.55,.85,.006,.001,.85,100),kodachrome25=('Kodak Kodachrome 25',.5,.8,.007,.001,.8,25),kodachrome200=('Kodak Kodachrome 200',.9,1.,.009,.001,.95,200),
  acros100=('Fujifilm Acros 100 II',.65,.9,.009,.009,.85,100),fp4plus125=('Ilford FP4 Plus',.92,1.,.009,.009,.9,125),tmax100=('Kodak T-Max 100',.72,.9,.009,.009,.85,100),doublex5222=('Kodak Double-X (CineStill BwXX)',1.27,1.15,.012,.012,1.,250),delta3200=('Ilford Delta 3200',1.85,1.4,.012,.012,1.05,1600))
NUEVAS={'ektachromep1600':('Kodak Ektachrome P1600',.055*34,1.35,.009,.001,.95,1600),'agfachrome1000':('Agfachrome 1000 RS',.055*26,1.30,.009,.001,1.05,1000),'scotch1000':('ScotchChrome 1000',.055*43,1.40,.010,.002,1.,1000),'recording2475':('Kodak Recording 2475',.09*36,1.6,.012,.012,1.1,1250)}
for k,v in NUEVAS.items(): m3.INFO[k]=v[:6]; lb.ISO[k]=v[6]
m3.HR['cinestill400d']=m3.HR['cinestill800t']
S={}
def pon(k,v): S[k]=np.asarray(v,np.float32).ravel()
pon('TAM',em.TAM); pon('UMB',em.UMB); pon('TT4',lb.TT4); pon('MEZ',lb.MEZ)
pon('a_srgb',colour.matrix_RGB_to_RGB('ITU-R BT.2020','sRGB',chromatic_adaptation_transform=None))
# --- física ajustada con negativos reales (ajuste3.py). Las que no tienen negativos medidos usan sus frenos publicados a 0,65, la media de las que sí
import espectro as es; from scipy.ndimage import map_coordinates
from pelis import WL
MED={k:np.load('fis_%s.npz'%k) for k in ('gold200','portra400','ultramax400','cinestill800t')}; MED['kodak800']=MED['fuji400']=MED['ultramax400']
LED3=np.stack([np.exp(-.5*((WL-c)/8.)**2)/np.exp(-.5*((WL-c)/8.)**2).sum() for c in (625,522,455)]); GLED=np.array([1.11,1.41,1.29])   # luces del escáner y su ganancia, medida en tres negativos de Gold 200 (DhaliwalX)
NT=128
def rejilla(T):                                          # la tabla de 192 pasa a 128, suavizada lo justo
    from scipy.ndimage import gaussian_filter
    u=np.linspace(0,191,NT); g=np.stack(np.meshgrid(u,u,indexing='ij')); return np.stack([map_coordinates(gaussian_filter(T[...,c],.6,mode='nearest'),g,order=1) for c in range(3)],-1)
pon('xyz',es.R2XYZ); Fs={}
for n in ('gold200',*NUEVAS):
    F=lb.pelicula('ultramax400' if n=='fuji400' else n); F.id=n; g=np.ones(3); sp=np.zeros(3)
    if n in MED: F.K=MED[n]['K']; g=MED[n]['g']; sp=MED[n]['sp']
    elif not F.rev and not F.mono: K=F.p.K.copy(); np.fill_diagonal(K,0); F.K=K*(.7 if n=='ektar100' else .65)
    F.sp=sp
    if not F.rev and not F.mono: F.B=(LED3@F.p.dye.T)*g*GLED[:,None]
    T=es.tabla(F.p); w=es.capas_tabla(np.full((1,3),.184),T)[0]/.184; F.T=rejilla(T/w); Fs[n]=F
import escaner3 as e3; e3.ORO=e3.pend(Fs['gold200'])
def endereza(F,resto):                                   # curvas publicadas que no casan entre capas (Superia): los grises se tuercen más que en una copia real; se deja solo un resto
    from scipy.ndimage import gaussian_filter1d as g1
    E=np.linspace(-2.2,2.6,481); obj=None; gx=F.gx
    for v in range(8):
        if hasattr(F,'c4'): del F.c4
        g,o,_=lb.cal4(F); x=(E[:,None]+(F.sp+F.x0)).astype(np.float32); D=F.curva(x); K=F.K.astype(np.float32); x2=x+D*K.sum(1)-D@K.T; Dl=F.curva(x2); S=(Dl@F.B.T.astype(np.float32))*g+o; dv=S-S.mean(1,keepdims=True)
        if obj is None: obj=dv*resto
        for c in range(3):
            q=np.argsort(x2[:,c]); d=np.interp(gx,x2[q,c],(dv-obj)[q,c],left=(dv-obj)[q[0],c],right=(dv-obj)[q[-1],c]); C=F.C[c]-.8*g1(d,12)/(g[c]*F.B[c,c]); F.C[c]=np.maximum.accumulate(np.maximum(C,0))
    if hasattr(F,'c4'): del F.c4
    print('  enderezada: desvío de grises',np.abs(dv).max().round(3))
def tuerce(F):
    g,o,_=lb.cal4(F); E=np.linspace(-1.2,1.,45); D=F.dens(np.repeat(E[:,None],3,1).astype(np.float32)+(F.sp+F.x0).astype(np.float32)); s=(D@np.linalg.inv(np.eye(3)))*g+o; return np.abs(s-s.mean(1,keepdims=True)).max()
for n in list(Fs):
    F=Fs[n]
    if F.rev or F.mono or not n in NUEVAS: continue
    t=tuerce(F)
    endereza(F,.3)
    print('%-18s desvío de grises %.3f -> %.3f'%(n,t,tuerce(F)))
for n,F in Fs.items():
    q=lambda k,v:pon(n+'/'+k,v)
    q('meta',[F.mono,F.rev,F.p.luz,F.gr,F.gt,F.hr,F.hg,F.nit,lb.ISO[n],e3.SATD.get(n,.88)]); q('C',F.C); q('T',F.T); q('K',F.K); q('B',F.B); q('cero',F.sp+F.x0); q('HR',m3.HR.get(n,(70,190,420)))
    if F.p.luz<5000: k=(fo.BR@fo.xyzw(5500))/(fo.BR@fo.xyzw(F.p.luz)); q('luz',fo.X2R@np.linalg.inv(fo.BR)@np.diag(k)@fo.BR@fo.R2X)
    if hasattr(F,'em'): del F.em
    for c,e in enumerate(lb.emulsiones(F)): q('e%d/v'%c,e.v); q('e%d/D'%c,e.D); q('e%d/area'%c,e.area); q('e%d/map'%c,e.map); q('e%d/med'%c,e.med)
    if F.rev:
        e3.eje(F); q('L',F.L); q('mx',F.mx)
        for c in range(3): q('eje%dx'%c,F.eje[c][0]); q('eje%dy'%c,F.eje[c][1])
    else:
        if hasattr(F,'c4'): del F.c4
        g_,o,d=lb.cal4(F); q('g',g_); q('o',o); q('d0',d); print(n,'K',np.round(F.K,2).tolist(),'copia: ganancia',np.round(g_,2),'pend',np.round(e3.pend(F),2))
with open(sys.argv[1],'wb') as f:
    f.write(b'CRT1'+struct.pack('<i',len(S)))
    for k,v in S.items(): f.write(k.encode().ljust(40,b'\0')+struct.pack('<i',len(v))+v.astype('<f4').tobytes())
print(len(S),'tablas',sum(len(v) for v in S.values())*4//1000,'kB')
