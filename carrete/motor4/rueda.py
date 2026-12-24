import sys,time,json,os
from analogica import *
os.makedirs('sal',exist_ok=True)
for a in sys.argv[1:]:
    p=a.split(','); n,cam,fi=p[:3]; se=int(p[3]) if len(p)>3 else 3; cl=float(p[4]) if len(p)>4 else 0.; pv=float(p[5]) if len(p)>5 else 1.; t=time.time(); d,o,i=toma(n,cam,fi,se,claro=cl,polv=pv); k=f"{n.split('.')[0]}_{cam}_{fi}"; i['seg']=round(time.time()-t); i['pel']=fi; i['foto']=n
    guarda('sal/%s.jpg'%k,o,93); dd=cv2.resize(d.astype(f32),(o.shape[1],o.shape[0]),interpolation=cv2.INTER_AREA); guarda('sal/%s_dig.jpg'%n.split('.')[0],dd,90); json.dump(i,open('sal/%s.json'%k,'w'),default=float); print(k,i,flush=True); st(k,o)
