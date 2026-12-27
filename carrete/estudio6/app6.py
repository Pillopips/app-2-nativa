# app2 con las cámaras trazadas y las películas del estudio
import os; os.environ.setdefault('LIB','/tmp/libmotor6.so'); os.environ.setdefault('TAB','/home/claude/est/peliculas3.bin')
from prol import *; from paisajes import jpg
_l=open('/home/claude/est/lentes.bin','rb').read(); assert M.carrete_abre(_l,ctypes.c_long(len(_l)))
CAM=dict(quicksnap='Fuji QuickSnap',mju2='Olympus mju II',pen='Olympus Pen EE',t2='Yashica T2',xa2='Olympus XA2',l35af='Nikon L35AF',c35='Konica C35',gr1='Ricoh GR1',konica='Desechable Konica',desechable='desechable (app)',compacta='compacta (app)',reflex='réflex (app)')
EOF_=0
