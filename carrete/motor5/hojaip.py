import csv,cv2,numpy as np,math,sys
sys.path.insert(0,'/home/claude/est'); from ip14 import heic
o=[]
for i,r in enumerate(csv.DictReader(open('/tmp/ipm.csv'))):
    f=r['SourceFile']
    try: a,_=heic('../ipm/'+f.split('/')[-1],700)
    except Exception as e: print(f,str(e)[:60]); continue
    a=(np.clip(a,0,1)*255).astype(np.uint8)[...,::-1]; k=230/max(a.shape[:2]); a=cv2.resize(a,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); c=np.full((270,235,3),30,np.uint8); c[:a.shape[0],:a.shape[1]]=a
    try: ev=math.log2(float(r['FNumber'])**2/float(r['ExposureTime']))-math.log2(float(r['ISO'])/100)
    except Exception: ev=0
    t1='%d %s %s'%(i,r['Model'].replace('iPhone ',''),r['FocalLengthIn35mmFormat']); t2='AF%s c%s p%s ev%.0f'%(r.get('AFMeasuredDepth') or '-',r.get('AFConfidence') or '-',r.get('FocusPosition') or '-',ev)
    cv2.putText(c,t1,(3,246),0,.42,(255,255,255),1); cv2.putText(c,t2,(3,263),0,.42,(80,220,255),1); o.append(c); print(i,f.split('/')[-1][:44],'|',t2,'| FDR',r.get('FocusDistanceRange'))
while len(o)%9: o.append(np.zeros_like(o[0]))
cv2.imwrite('/tmp/hip.jpg',np.vstack([np.hstack(o[k:k+9]) for k in range(0,len(o),9)]),[1,87])
