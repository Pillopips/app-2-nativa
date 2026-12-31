import os,sys,json; os.environ['LIB']=os.environ.get('LIB','/tmp/lib06f.so'); os.environ['TAB']=os.environ.get('TAB','/tmp/est31/pel_s16.bin'); sys.path.insert(0,'/home/claude/est'); os.chdir('/home/claude/est')
import types; a_=types.ModuleType('ajuste'); a_.muestra=None; sys.modules['ajuste']=a_
import app2; from app2 import *
class A8(ctypes.Structure): _fields_=Aj._fields_+[('con_tintes',ctypes.c_int)]
class F8(ctypes.Structure): _fields_=Fi._fields_+[('tintes',U8)]
app2.Aj=lambda *a:A8(*a,con_tintes=0); app2.Fi=F8; revela=app2.revela
if not os.path.exists('/tmp/fs.txt'): open('/tmp/fs.txt','w').write('')
import b7; b7.app2.Aj=app2.Aj
FT=json.load(open('/tmp/est31/fotos.json')); EVS=dict(luna=8,muelle=8,ciudad=12,volcan=13,lagorojo=8,palmeras=11,paris=9,venecia=9,canal=8,laguna=8,acantilado=12,templo=10,lago=10,puente=11,rocas=8,escocia=12,pagoda=6,oscuro=6)
def luz(n,lado=2048,r=1.5):
    b7.FS.append(FT[n]); return b7.luz(len(b7.FS)-1,lado,r)
M.pon_formato.argtypes=[ctypes.c_float]
def lab(a): return cv2.cvtColor((a[...,::-1]/255.).astype(f32),cv2.COLOR_BGR2Lab)
