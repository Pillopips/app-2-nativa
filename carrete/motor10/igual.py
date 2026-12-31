# Las películas de la 0.7 tienen que salir idénticas, punto por punto, con el motor nuevo
import os,sys,hashlib; os.environ['OPENCV_LOG_LEVEL']='OFF'; os.environ['LIB'],os.environ['TAB']=sys.argv[1:3]; sys.path.insert(0,'/home/claude/app-2-nativa/carrete/motor8'); from banco8 import *
F1='/home/claude/ext/imz/f/'
for f in 'gold200 portra400 ultramax400 superia400 ektar100 cinestill800t kodak800 trix400 kodachrome64 velvia50 lomochromepurple lomochrometurquoise fuji400 hp5plus400 ektachromee100'.split():
    h=hashlib.md5()
    for s,ev,cam in (('11504',14.,'compacta'),('11046',5.,'reflex'),('12004',10.,'desechable')):
        l=luz(s,420); o,t=revela_t(l,f,ev,cam,35.,liso=1,lado=420,polvo=1.); h.update(o.tobytes()); h.update(b'' if t is None else t.tobytes())
        if s=='12004' and f in('gold200','trix400','velvia50'): h.update(revela(l,f,ev,cam,35.,liso=0,lado=700,polvo=1.).tobytes())
    print(f,h.hexdigest(),flush=True)
