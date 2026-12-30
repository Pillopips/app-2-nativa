# tablas.py PELICULAS_0.5.bin tablas-0.6.bin salida.bin -> las tablas de la app: Velvia corregida, los dos LomoChrome y los datos de tintes y papeles
# Tintes y base: Fotufilm. Papeles de color y KG3: spektrafilm. Ilford: Analog Medium Creator. CC BY-SA 4.0
import sys; sys.path.insert(0,'/home/claude/banco'); a_=sys.argv; sys.argv=[a_[0]]
from fisica import *
from contactos import PapelBN
S=lee(a_[1]); S.update(lee(a_[2]))
S['E:caja']=((D50[:,None]*CMF)/(D50@CMF)[1]@X2S.T).ravel()
for n,de in dict(gold200='',portra400='',ultramax400='',superia400='',ektar100='',cinestill800t='',lomochromepurple='',lomochrometurquoise='',fuji400='',kodak800='ultramax400').items():
    F=peli(de or n); S['E:%s/tinte'%n]=np.asarray(F['dye']).ravel(); S['E:%s/base'%n]=F['base']; assert len(S['E:%s/tinte'%n])==243
for n in ('kodak_portra_endura','fujifilm_crystal_archive_typeii','kodak_endura_premier','kodak_2393'):
    P=Papel(n); W=((10**-P.base*D50)@CMF)[1]; k='E:%s/'%n; S[k+'x']=P.x; S[k+'C']=P.C.ravel(); S[k+'tinte']=P.dye.T.ravel(); S[k+'base']=P.base; S[k+'luz']=((D50[:,None]*CMF)/W@X2S.T).ravel(); S[k+'ve']=(LAMP[:,None]*P.S).ravel(); assert np.isfinite(np.concatenate([S[k+q].ravel() for q in ('x','C','tinte','base','luz','ve')])).all(),n; print(n,len(P.x),P.x.min(),P.x.max(),np.diff(P.x).min(),P.C.max(0))
for g in ('','__filter_3','__filter_4'): P=PapelBN('ilford_multigrade_iv_rc'+g); S['E:ilford_multigrade_iv_rc%s/x'%g]=P.x; S['E:ilford_multigrade_iv_rc%s/y'%g]=P.y; print(g,len(P.x),P.x.min(),P.x.max())
if len(a_)>4: S.update(lee(a_[4]))
assert all(len(k)<=40 for k in S),[k for k in S if len(k)>40]
deja(S,a_[3]); print(len(S),'entradas',os.path.getsize(a_[3]))
