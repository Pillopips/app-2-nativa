import pickle,numpy as np,cv2,colour
R,IM,APP,NUE=pickle.load(open('/tmp/separa.pkl','rb')); ALL=APP+NUE
def lab(a): 
    a=cv2.resize(a,None,fx=.2,fy=.2,interpolation=cv2.INTER_AREA).astype(np.float32)/255; return cv2.cvtColor(a,cv2.COLOR_RGB2LAB).reshape(-1,3).astype(np.float64)
V={f:np.concatenate([lab(R[f,i]) for i in IM]) for f in ALL}
def de(a,b): return colour.delta_E(V[a][::3],V[b][::3],method='CIE 2000').mean()
M=np.array([[0 if a==b else de(a,b) for b in ALL] for a in ALL]); np.save('/tmp/cerca.npy',M)
print('dentro de la app, la más cercana:'); 
for i,a in enumerate(APP):
    o=[j for j in np.argsort(M[i,:13]) if j!=i][:2]; print('  %-16s'%a,[(APP[j],round(M[i,j],1)) for j in o])
print('candidatas:')
for a in NUE:
    i=ALL.index(a); o=[j for j in np.argsort(M[i]) if j!=i]; oa=[j for j in o if j<13][:2]; on=[j for j in o if j>=13][:2]; l=V[a]; 
    print('  %-20s'%a,'app:',[(ALL[j],round(M[i,j],1)) for j in oa],'nuevas:',[(ALL[j],round(M[i,j],1)) for j in on],'croma %.1f tono a %.1f b %.1f contraste %.1f'%(np.hypot(l[:,1],l[:,2]).mean(),l[:,1].mean(),l[:,2].mean(),l[:,0].std()))
g=lambda n:(np.hypot(V[n][:,1],V[n][:,2]).mean().round(1),V[n][:,1].mean().round(1),V[n][:,2].mean().round(1),V[n][:,0].std().round(1)); print({a:g(a) for a in APP})
