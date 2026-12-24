from compara import *
for n,cam,f in (('palmeras','desechable','kodak800'),('coche','reflex','portra400'),('guitarra','reflex','trix400')):
    EV,fo,a,b=ESC[n]; d,l=escena(n,3600); l=tresdos(l); no=int(n=='guitarra'); 
    t=time.time(); p,i=analogica(l,cam,f,EV,3,None,fo,polv=0.,noche=no); t1=time.time(); o,fi=app(l,None,cam,f,EV,fo,0,0,no,polvo=0.); t2=time.time(); o=o/255.
    def g(x): 
        y=(x@np.array([.2126,.7152,.0722])).astype(f32); r=[]
        for s in (.7,1.5,3,6): z=G(y,s)-G(y,s*2); q=np.abs(z); r.append(float(np.median(q)*255))
        return np.round(r,2)
    print(n,f,'grano py',g(p),'app',g(o),'cristales',i['cristales'],'%.1f'%(fi.cristales/1e9),'| s %.0f py %.0f app'%(t1-t,t2-t1),'media',p.mean().round(3),o.mean().round(3),flush=True)
    cv2.imwrite('/tmp/c_%s.png'%n,np.hstack([(z[900:1500,1200:1900,::-1]*255).astype(np.uint8) for z in (p,o)]))
