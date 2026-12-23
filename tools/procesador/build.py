# Convierte los .metal de la app en una biblioteca que se ejecuta en el procesador (cada kernel, una función). Sirve de compilador (avisa de los
# errores de tipos y de escritura) y para ver el resultado de verdad.   uso: python3 build.py [StyleFX Develop DreamBake]
import re,subprocess,sys,json,os
AQUI=os.path.dirname(os.path.abspath(__file__)); SRC=os.path.normpath(AQUI+'/../../nativa/Sources'); OUT=AQUI+'/salida'
def build(name,src=SRC,out=OUT):
    s=open(f'{src}/{name}.metal').read(); w=[f'#include "{src}/{name}.metal"','using namespace metal;']; meta={}
    for m in re.finditer(r'kernel\s+void\s+(\w+)\s*\((.*?)\)\s*\{',s,re.S):
        body=re.sub(r'//[^\n]*','',m[2]); args=[]; one=False; info={'tex':{},'buf':{}}
        for p in re.split(r',(?![^<]*>)',body):
            p=p.strip()
            if not p: continue
            t=re.match(r'texture(2d_array|2d|3d)<float(?:,\s*access::(\w+))?>\s*(\w+)\s*\[\[texture\((\d+)\)\]\]',p); b=re.match(r'constant\s+(\w+)\s*([&*])\s*(\w+)\s*\[\[buffer\((\d+)\)\]\]',p); g=re.match(r'(uint2|uint)\s+(\w+)\s*\[\[thread_position_in_grid\]\]',p)
            if t: args.append(f'texture{t[1]}<float,access::{t[2] or "sample"}>(t[{t[4]}])'); info['tex'][int(t[4])]=(t[3],t[2] or 'sample')
            elif b: args.append(f'*(const {b[1]}*)b[{b[4]}]' if b[2]=='&' else f'(const {b[1]}*)b[{b[4]}]'); info['buf'][int(b[4])]=(b[3],b[1])
            elif g: one=g[1]=='uint'; args.append('uint(x)' if one else 'uint2(x,y)')
            else: raise SystemExit(f'parámetro raro en {m[1]}: {p}')
        w.append(f'extern "C" void k_{m[1]}(Img** t,void** b,int W,int H){{\n#pragma omp parallel for schedule(dynamic,4)\nfor(int y=0;y<{"1" if one else "H"};y++) for(int x=0;x<W;x++) {m[1]}({", ".join(args)}); }}' if not one else
                 f'extern "C" void k_{m[1]}(Img** t,void** b,int W,int H){{\n#pragma omp parallel for schedule(dynamic,4)\nfor(int x=0;x<W;x++) {m[1]}({", ".join(args)}); }}')
        meta[m[1]]=info
    open(f'{out}/{name}.cpp','w').write('\n'.join(w)+'\n'); json.dump(meta,open(f'{out}/{name}.json','w'))
    r=subprocess.run(['g++','-std=gnu++17','-O2','-march=native','-fopenmp','-shared','-fPIC','-w','-I',f'{out}/inc','-I',src,f'{out}/{name}.cpp','-o',f'{out}/{name}.so','-lm'],capture_output=True,text=True)
    print(name,len(meta),'kernels','OK' if r.returncode==0 else 'ERROR'); 
    if r.returncode: print(r.stderr[:6000]); return False
    return True
if __name__=='__main__':
    subprocess.run([sys.executable,AQUI+'/gen_vec.py'],check=True)
    for n in (sys.argv[1:] or ['StyleFX','Develop','DreamBake']): build(n)
