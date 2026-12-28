# Control de calidad sobre los pases (52 escenas): python3 control2.py pase1 pase2 ...  Avisa de lo que se sale de lo normal comparando con la luz de partida.
import cv2,numpy as np,sys,colorsys; from lista import ESC; S='/home/claude/est/pases/'
FILM='trix400 hp5plus400 kodachrome64 velvia50 ektachromee100 gold200 portra400 ultramax400 ektar100 superia400 kodak800 cinestill800t'.split(); BN={'trix400','hp5plus400'}
def num(f):
    a=cv2.imread(f)
    if a is None: return None
    a=cv2.resize(a,None,fx=.3,fy=.3,interpolation=cv2.INTER_AREA)[...,::-1].astype(np.float32); y=a@np.array([.2126,.7152,.0722],np.float32); hsv=cv2.cvtColor(a/255,cv2.COLOR_RGB2HSV); return dict(y=y,n=np.percentile(y,1.5),m=np.percentile(y,50),b=(a.min(-1)>238).mean()*100,o=(y<22).mean()*100,h=hsv[...,0],s=hsv[...,1])
def avisos(q,r,f):
    o=[]
    if q['n']>34 and r['n']<60: o.append('VELO')
    if q['m']>150 and q['m']>r['m']+38: o.append('PÁLIDA')
    if q['b']>r['b']+1.5: o.append('QUEMADA')
    if q['o']>r['o']+18 or q['m']<r['m']-22: o.append('OSCURA')          # la presa nublada (dic. 2026): el control no miraba esto y se coló
    if f not in BN and f!='cinestill800t':
        z=(r['h']>195)&(r['h']<222)&(r['s']>.2)&(r['y']>50)
        if z.mean()>.05 and q['s'][z].mean()>.12 and np.median(q['h'][z])>np.median(r['h'][z])+11: o.append('CIELO MORADO')
        z=(r['y']>120)&(r['s']>.12)
        if z.mean()>.04 and q['s'][z].mean()<.45*r['s'][z].mean(): o.append('SIN COLOR')
    return o
if __name__=='__main__':
    R={i:num(S+'d_%s.png'%i) for i,*_ in ESC}; 
    for p in sys.argv[1:]:
        T=0; print('==',p)
        for f in FILM:
            c={}; n=0
            for i,nm,*_ in ESC:
                q=num(S+p+'/%s_%s.png'%(i,f))
                if q is None: continue
                n+=1
                for a in avisos(q,R[i],f): c.setdefault(a,[]).append(nm)
            t=sum(map(len,c.values())); T+=t; print('%-15s %2d escenas, %2d avisos '%(f,n,t),{k:(len(v),v[:3]) for k,v in c.items()})
        print('TOTAL',T)
