# Saca del motor en Python (motor3 + motor4) los números de cada película y los deja en un solo archivo para la app.
# Se ejecuta en la carpeta de trabajo (/home/claude/est), con motor3 y motor4 copiados dentro:  python3 exporta.py peliculas.bin
import sys,struct,numpy as np
from laboratorio import *
import laboratorio as lb,emulsion as em,escaner3 as e3,motor3 as m3
import fotos3 as fo,colour
S={}
def pon(k,v): S[k]=np.asarray(v,np.float32).ravel()
pon('TAM',em.TAM); pon('UMB',em.UMB); pon('TT4',lb.TT4); pon('MEZ',lb.MEZ)
pon('a_srgb',colour.matrix_RGB_to_RGB('ITU-R BT.2020','sRGB',chromatic_adaptation_transform=None))
for n in m3.INFO:
    F=lb.pelicula(n); q=lambda k,v:pon(n+'/'+k,v)
    q('meta',[F.mono,F.rev,F.p.luz,F.gr,F.gt,F.hr,F.hg,F.nit,lb.ISO[n],e3.SATD.get(n,.88)]); q('C',F.C); q('A',F.A); q('K',F.K); q('B',F.B); q('cero',F.sp+F.x0); q('HR',m3.HR.get(n,(70,190,420)))
    if F.p.luz<5000:
        k=(fo.BR@fo.xyzw(5500))/(fo.BR@fo.xyzw(F.p.luz)); q('luz',fo.X2R@np.linalg.inv(fo.BR)@np.diag(k)@fo.BR@fo.R2X)
    for c,e in enumerate(lb.emulsiones(F)):
        q('e%d/v'%c,e.v); q('e%d/D'%c,e.D); q('e%d/area'%c,e.area); q('e%d/map'%c,e.map); q('e%d/med'%c,e.med)
    q('base',e3.BASE.get(n,(0,0))); q('raro',e3.RARO.get(n if n!='kodak800' else 'ultramax400',((.02,-.02,.03),(.015,.0,-.02))))
    if F.rev:
        e3.eje(F); q('L',F.L); q('mx',F.mx)
        for c in range(3): q('eje%dx'%c,F.eje[c][0]); q('eje%dy'%c,F.eje[c][1])
    else: g,o,d=lb.cal4(F); q('g',g); q('o',o); q('d0',d)
with open(sys.argv[1],'wb') as f:
    f.write(b'CRT1'+struct.pack('<i',len(S)))
    for k,v in S.items(): f.write(k.encode().ljust(40,b'\0')+struct.pack('<i',len(v))+v.astype('<f4').tobytes())
print(len(S),'tablas')
