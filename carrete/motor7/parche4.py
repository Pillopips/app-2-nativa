# peliculas3.bin -> peliculas4.bin: misma película, con la tabla de color corregida con cielos, hojas y luces de verdad
import struct,sys; from natural import *; from scipy.ndimage import gaussian_filter
def lee(f):
    b=open(f,'rb').read(); n=struct.unpack('<i',b[4:8])[0]; o=8; S={}
    for _ in range(n): k=b[o:o+40].rstrip(b'\0').decode(); m=struct.unpack('<i',b[o+40:o+44])[0]; S[k]=np.frombuffer(b,'<f4',m,o+44).copy(); o+=44+4*m
    return S
def deja(S,f):
    with open(f,'wb') as h:
        h.write(b'CRT1'+struct.pack('<i',len(S)))
        for k,v in S.items(): h.write(k.encode().ljust(40,b'\0')+struct.pack('<i',len(v))+np.asarray(v).astype('<f4').tobytes())
NT=128
def rejilla(T): u=np.linspace(0,191,NT); g=np.stack(np.meshgrid(u,u,indexing='ij')); return np.stack([map_coordinates(gaussian_filter(T[...,c],.6,mode='nearest'),g,order=1) for c in range(3)],-1)
if __name__=='__main__':
    S=lee('peliculas3.bin'); hechas=0
    for k in [k for k in S if k.endswith('/T')]:
        n=k[:-2]; 
        if S[n+'/meta'][0]: continue                      # blanco y negro: ni tocar
        try: p=Peli('ultramax400' if n in('kodak800','fuji400') else n)
        except Exception as e: print(n,'sin perfil',e); continue
        T=tabla(p); w=capas_tabla(np.full((1,3),.184),T)[0]/.184; v=rejilla(T/w).ravel().astype(np.float32); dif=np.abs(v-S[k]).max()
        if dif>1e-3: print(n,'OJO: la tabla de partida no coincide',dif)
        p.n=n; S[k]=rejilla(corrige(p,T/w)).ravel(); hechas+=1
    deja(S,'peliculas4.bin'); print(hechas,'corregidas')
