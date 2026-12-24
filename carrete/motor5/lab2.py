import numpy as np,cv2,sys; from scipy.optimize import least_squares
P='/home/claude/ext/fotufilm-engine/docs/assets/readme/scan-%s-%s.jpg'; s2l=lambda x: np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
import importlib.util,os
exec(open('orig/nori.py').read().split("K=np.linspace")[0].replace('print(s,len(m)','0 and print(s,len(m)'))
b=open('peliculas2.bin','rb').read(); import struct; T={}; o=8
for _ in range(struct.unpack('<i',b[4:8])[0]): k=b[o:o+40].rstrip(b'\0').decode(); n=struct.unpack('<i',b[o+40:o+44])[0]; T[k]=np.frombuffer(b[o+44:o+44+4*n],'<f4'); o+=44+4*n
TT=T['TT4']; gs=np.linspace(-1.9,2.6,2401)
for s,f in (('kamo','fuji400'),('dotonbori','portra400'),('miyajima','fuji400')):
    D,N=S[s]; ok=(N.min(1)>.05)&(N.max(1)<.93); y=np.interp(N[ok],TT,gs); r=[]
    for c in range(3): A=np.c_[D[ok][:,c],np.ones(ok.sum())]; q=least_squares(lambda u:A@u-y[:,c],[1,-1],loss='soft_l1',f_scale=.1).x; r.append(q)
    r=np.array(r); print(s,f,'ganancia real',r[:,0].round(2),'desplaz.',r[:,1].round(2),'| la nuestra',T[f+'/g'].round(2),T[f+'/o'].round(2),'| razón a verde: real',(r[:,0]/r[1,0]).round(2),'nuestra',(T[f+'/g']/T[f+'/g'][1]).round(2),'n',ok.sum())
