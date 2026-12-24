import json,cv2,os,glob,numpy as np,re
S='sal/'; O='web4/'; CAM={'reflex':'Réflex con 50 mm','compacta':'Compacta de los 90, 35 mm','desechable':'Cámara desechable, 30 mm'}
L=[('m50','m50_reflex_portra400','Pareja bailando','raw'),('g12','g12_desechable_kodak800','Casas de colores junto al mar','raw'),('d80','d80_compacta_gold200','Lago entre montañas','raw'),('px06','px06_compacta_gold200','Patos junto a un árbol','mov'),('70d','70d_reflex_portra400','Montaña con nieve','raw'),('guitarra','guitarra_reflex_trix400','Concierto','jpg'),('coche','coche_reflex_kodachrome64','Coche amarillo','jpg'),('tokio','tokio_reflex_cinestill800t','Calle de noche con lluvia','jpg'),('palmeras','palmeras_desechable_kodak800','Palmeras al atardecer','jpg'),('a7ii','a7ii_reflex_superia400','Hielo y hojas','raw'),('jersey','jersey_reflex_portra400','Retrato con jersey rojo','jpg'),('px07','px07_compacta_ultramax400','Lago con nubes','mov'),('skate','skate_compacta_ultramax400','Chico en monopatín','jpg'),('d700','d700_compacta_superia400','Fuentes a contraluz','raw')]
Q=[1,86]; F=[]; W=lambda n,a,q=86: cv2.imwrite(O+n+'.jpg',a,[1,q]); R=lambda a,l: cv2.resize(a,None,fx=l/max(a.shape),fy=l/max(a.shape),interpolation=cv2.INTER_AREA)
for f in glob.glob(O+'*.jpg'): os.remove(f)
for k,f,t,o in L:
    a=cv2.imread(S+f+'.jpg'); i=json.load(open(S+f+'.json')); W(k,a); W(k+'-digital',R(cv2.imread(S+k+'_dig.jpg'),1700),84); h,w=a.shape[:2]; m=min(h,w); c=a[(h-m)//2:(h+m)//2,(w-m)//2:(w+m)//2]; W('mini-'+k,R(c,170),80)
    n=float(i['cristales'].split()[0]); N=('%g'%i['N']).replace('.',','); T=i['t']; F.append(dict(k=k,t=t,o=o,pel=i['pelicula'],cam=f"{CAM[f.split('_')[1]]}. f/{N}, {T} s. {n:.0f} mil millones de cristales."))
for n in (13,17,18):
    r,m=(cv2.imread(S+f'ciega{n}_{x}.jpg') for x in ('real','mia')); h=min(r.shape[0],m.shape[0]); w=min(r.shape[1],m.shape[1]); c=lambda a:a[(a.shape[0]-h)//2:(a.shape[0]+h)//2,(a.shape[1]-w)//2:(a.shape[1]+w)//2]; r,m=c(r),c(m)
    P={13:((1200,860),(1280,960)),17:((820,1150),(820,1150)),18:((640,900),(640,900))}[n]
    for x,a,(u,v) in (('a',r,P[0]),('b',m,P[1])): W(f'par{n}{x}',R(a,1500),86); W(f'par{n}{x}-trozo',a[v:v+(600 if n==13 else 900),u:u+(900 if n==13 else 600)],90)
W('mic-foto',R(cv2.imread(S+'m50_reflex_portra400.jpg'),1100))
for x in ('negativo','2400','120','cristales','revelados'): W('mic-'+x,R(cv2.imread(S+f'mic_m50_{x}.jpg'),1100),84)
s=open(O+'index.html').read(); s=re.sub(r'const P=/\*FOTOS\*/.*?;\n',lambda _:'const P=/*FOTOS*/'+json.dumps(F,ensure_ascii=False)+';\n',s,flags=re.S); open(O+'index.html','w').write(s)
z=sum(os.path.getsize(f) for f in glob.glob(O+'*'))/1e6; print(len(glob.glob(O+'*')),'archivos %.1f MB'%z); print(*[x['pel']+' | '+x['cam'] for x in F],sep='\n')
