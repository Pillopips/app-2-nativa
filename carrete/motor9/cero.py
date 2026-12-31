import sys; sys.path.insert(0,'/home/claude/est'); import os; os.chdir('/home/claude/est')
import types; a=types.ModuleType('ajuste'); a.muestra=None; sys.modules['ajuste']=a
from parche4 import lee,deja
A=lee('/tmp/est31/pel2.bin'); n='ektachromep1600'; A[n+'/meta'][9]=float(sys.argv[1]); A[n+'/cero'][:]=float(sys.argv[2]); deja(A,'/tmp/est31/pel2.bin')
