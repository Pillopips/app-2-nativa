# une las tablas nuevas a las de la app, con la corrección de color a espectro, y permite suavizar la diapositiva
import sys,os; sys.path.insert(0,'/home/claude/est'); os.chdir('/home/claude/est')
import types; a=types.ModuleType('ajuste'); a.muestra=None; sys.modules['ajuste']=a
from parche4 import *
APP='/home/claude/app-2-nativa/carrete/app/Resources/peliculas.bin'
if __name__=='__main__':
    S=lee('/tmp/est31/t4.bin'); A=lee(APP); O=lee('/home/claude/app-2-nativa/carrete/motor9/ektachromep1600.bin')
    n='ektachromep1600'; p=Peli(n); T=tabla(p); w=capas_tabla(np.full((1,3),.184),T)[0]/.184; p.n=n; S[n+'/T']=rejilla(corrige(p,T/w)).ravel()
    for k in O: print(k,'dif',np.abs(S[k]-O[k]).max().round(5) if len(S.get(k,[]))==len(O[k]) else 'tamaño', O[k][:10].round(3).tolist() if 'meta' in k or 'cero' in k or 'mx' in k else '')
