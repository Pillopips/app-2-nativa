# mete.py: los tres carretes de grano gordo elegidos -> peliculas.bin de la app (los demás no cambian ni un bit)
import sys; sys.path.insert(0,'/home/claude/g'); from tab import *; import shutil
APP='/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'; A=lee(APP); G=lee('/tmp/est31/aj.bin'); antes={k:v.tobytes() for k,v in A.items()}
for a,b in (('suave','ektachromep1600'),('scotch','scotch1000'),('r2475','recording2475')):
    for k in [k for k in A if k.startswith(b+'/')]: del A[k]
    for k in G:
        if k.startswith(a+'/'): A[b+k[len(a):]]=G[k]
nuevos={'ektachromep1600','scotch1000','recording2475'}; deja(A,APP); B=lee(APP)
assert all(B[k].tobytes()==v for k,v in antes.items() if k.split('/')[0] not in nuevos); print(len(antes),'->',len(B),[ (k,B[k+'/meta'].round(3).tolist()) for k in sorted(nuevos)]); print({k:B[k].shape for k in B if k.startswith('recording2475')})
