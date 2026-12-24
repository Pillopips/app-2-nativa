# Convierte los .metal de la app en una biblioteca que se ejecuta en el procesador (cada kernel, una función). Sirve de compilador (avisa de los
# errores de tipos y de escritura) y para ver el resultado de verdad.   uso: python3 build.py [StyleFX Develop DreamBake]
import re,subprocess,sys,json,os
AQUI=os.path.dirname(os.path.abspath(__file__)); SRC=os.path.normpath(AQUI+'/../../nativa/Sources'); OUT=AQUI+'/salida'
# Los números al azar de la fuga «Aleatoria» cambian por completo con el último bit de cada cuenta. Aquí se hacen en el mismo orden y con el mismo
# redondeo que una gráfica de Apple (medido con tools/azar; ver allí el LEEME). El mismo cálculo está en motor/src/azar.rs.
AZAR='''inline float dl_sh1(float s, float k) { const float K = 0.1031f; float x, y; bool una = k == 1.0f;
    if (una || k > 90.0f) { float e = una ? s - 1.0f : s; x = __builtin_fmaf(e, 12.9898f * K, (una ? 12.9898f * K : 0.0f) + (k * 78.233f) * K); y = __builtin_fmaf(e, 3.1731f * K, (una ? 3.1731f * K : 0.0f) + (k * 5.7131f) * K); }
    else { x = __builtin_fmaf(k, 78.233f, s * 12.9898f) * K; y = __builtin_fmaf(k, 5.7131f, s * 3.1731f) * K; }
    float p0 = x - __builtin_floorf(x), p1 = y - __builtin_floorf(y), p2 = p0, q0 = p1 + 33.33f, q1 = p2 + 33.33f, q2 = p0 + 33.33f, d = __builtin_fmaf(p2, q2, __builtin_fmaf(p1, q1, p0 * q0)), m = ((p0 + d) + (p1 + d)) * (p2 + d); return m - __builtin_floorf(m); }'''
def con_azar(src,out):
    d=f'{out}/apple'; os.makedirs(d,exist_ok=True); ya=0
    for f in os.listdir(src):
        if f.endswith(('.h','.metal')):
            t=open(f'{src}/{f}').read()
            if f=='DreamLeakSkin.h': t,ya=re.subn(r'inline float dl_sh1\(float s, float k\) \{[^\n]*\}',lambda _:AZAR,t)
            open(f'{d}/{f}','w').write(t)
    assert ya==1,'ha cambiado dl_sh1'; return d
def build(name,src=SRC,out=OUT):
    src=con_azar(src,out)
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
