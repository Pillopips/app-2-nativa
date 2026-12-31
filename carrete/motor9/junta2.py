import sys,os; sys.path.insert(0,'/home/claude/est'); os.chdir('/home/claude/est')
import types; a=types.ModuleType('ajuste'); a.muestra=None; sys.modules['ajuste']=a
from parche4 import *
S=lee('/tmp/est31/t4.bin'); A=lee('/tmp/est31/pel_s16.bin')
for n in ('ektachromee100','ektachromep1600'):
    p=Peli(n); T=tabla(p); w=capas_tabla(np.full((1,3),.184),T)[0]/.184; p.n=n; S[n+'/T']=rejilla(corrige(p,T/w)).ravel()
for k in sorted(S):
    if k.startswith('ektachromee100/'): d=np.abs(S[k]-A[k]) if k in A and len(A[k])==len(S[k]) else None; print(k,'dif max',None if d is None else d.max().round(4))
for k in ('meta','cero','mx','e0/v','e1/v','e2/v'): print(k,S['ektachromep1600/'+k].round(3).tolist())
n0='ektachromep1600'; [A.pop(k) for k in list(A) if k.startswith(n0+'/')]
for k,v in S.items():
    if k.startswith(n0+'/'): A[k]=v
print([k for k in A if k.startswith('V:')])
deja(A,'/tmp/est31/pel2.bin'); print(len(A),os.path.getsize('/tmp/est31/pel2.bin'))
