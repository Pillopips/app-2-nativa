import os,sys; os.environ['OPENCV_LOG_LEVEL']='OFF'
from une import arma
import variantes
os.environ['TAB']='/tmp/est31/aj.bin'; arma(variantes.V,'/tmp/est31/aj.bin')
from ban import *
NN='bosque horizonte rama olas estela fuji campo tokio canal laguna seattle palmeras iglesia coche muelle2 nubes verde p4 p19 p22'.split()
LL={n:(lambda l:(l,caras(l)))(L(n,600)) for n in NN}
def corre(ids):
    for f in ids: m=np.median(np.array([num(rev(l,f,n,480,cara=c)) for n,(l,c) in LL.items()]),0); print('%-16s'%f,' '.join('%5.1f'%v for v in m),flush=True)

if __name__=='__main__': corre(sys.argv[1].split(',') if len(sys.argv)>1 else list(variantes.V))
