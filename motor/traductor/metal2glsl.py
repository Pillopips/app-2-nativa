# Traduce los sombreadores del iPhone (nativa/Sources/*.metal) a GLSL, un archivo por kernel. De ahí salen los .wgsl que usan Android y PC.
# Así hay un solo original: si cambia un look o un filtro en el .metal, se vuelve a pasar (ver generar.sh) y listo.
#
# Metal y GLSL se parecen mucho; lo que GLSL no tiene son punteros a tablas ni texturas como parámetros. Aquí cada función que los
# usa se copia una vez por cada tabla o textura con la que se llama, con el nombre ya puesto dentro.
import json, os, re, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.normpath(AQUI + '/../../nativa/Sources')
# Los que escriben a tamaño completo se hacen por trozos (memoria en móviles). TILE.xy = esquina del trozo; FULL.xy = tamaño de la salida
# entera; FULL.z = 1 si la foto está guardada en P3 (se pasa a sRGB extendido al leerla). Las texturas de la lista vienen ya troceadas.
TILED = {'develop': [], 'developM': [], 'developB': [], 'developP': [], 'developD': [], 'capas': ['T_inT', 'T_hdrInT'], 'fxFinal': ['T_origT']}

# Versiones ligeras del revelado. El completo lleva dentro cosas que casi nunca se usan a la vez (HDR, pincel, capas, marcos, efectos…) y, aunque
# estén apagadas, en un móvil el programa entero pesa: no le caben los datos y va leyendo y escribiendo en memoria por cada píxel.
# Aquí se quitan del todo, dando por hecho lo que vale cada condición. El motor elige la más ligera que sirve (sesion.rs, `revela`).
SIN_HDR = {'X.hdr < 0.5f': 1, 'X.hdr > 0.5f': 0, 'X.r1 > 0.5f': 0, 'LY[0].x > 0.5f': 0, 'X.r3 > 0.5f': 0, 'X.r2 > 0.5f': 0}
BASICO = {**SIN_HDR, 'fg.on': 0, '!fg.on': 1, 'X.r0 > 0.5f': 0, 'P[P_aberration] > 0.0f': 0, 'P[P_glow] > 0.0f || P[P_halation] > 0.0f': 0, 'P[P_dream] > 0.0f': 0,
        'riskX > 0.0f': 0, 'P[P_flash] > 0.0f': 0, 'P[P_leak] > 0.0f': 0, 'P[P_dust] > 0.0f': 0, 'P[P_dzGrain] > 0.0f': 0}
SIN_EFECTOS = [(r'base = applyDreamAberr\(.*?\);', ''), (r'X\.frOn > 0\.5f', 'false')]
LIGEROS = {
    'developM': ('develop', SIN_HDR, []),                                                                 # todo menos HDR, pincel y capas
    'developB': ('develop', BASICO, SIN_EFECTOS),                                                         # además, sin marco ni efectos
    'developP': ('develop', {**BASICO, 'X.r1 > 0.5f': 1, 'X.r1 > 1.5f': 0}, SIN_EFECTOS),                 # como developB, con el pincel
    # todo menos HDR: con pincel y con las tomas de la doble exposición (que van antes del filtro; las «Capas» son otro kernel)
    'developD': ('develop', {k: v for k, v in SIN_HDR.items() if k not in ('X.r1 > 0.5f', 'LY[0].x > 0.5f', 'X.r3 > 0.5f')}, [(r'if \(LY\[0\]\.x > 0\.5f\) c = applyLayers\(c, fuv, 1,.*?\);', '')]),
}

# Cambios que solo hacen falta aquí. La capa de filtro llega como un trozo de la foto (en el iPhone, entera): B dice qué parte del encuadre es.
SOLO_AQUI = {'applyLayers': [('lyTex(i, t0, t1, t2, t3, sLin, fuvDown, 0.0f)', 'lyTex(i, t0, t1, t2, t3, sLin, (fuvDown - Bp.xy) * Bp.zw, 0.0f)')],
    # los números al azar de las fugas vienen hechos: en cada gráfica salían distintos (ver azar.rs)
    'leakLightV': [('dl_sh1(leakSeed, 91.0f), dl_sh1(leakSeed, 92.0f)', 'azar(leakSeed, 0.0f), azar(leakSeed, 1.0f)'), ('dl_sh1(s, 1.0f)', 'azar(leakSeed, 2.0f)')] + [(f'dl_sh1(s, {n}.0f + k)', f'azar(leakSeed, {n + 1}.0f + 1.2f * k)') for n in range(2, 14)]}
AZAR = '''float azar(float semilla, float n) { int j = 0; while (j < 3 && AZAR[j * 40] != semilla) j++; return AZAR[j * 40 + 1 + int(n + 0.5)]; }'''


def usados(F, k):
    """Qué números de la estructura FXU mira un kernel (él y las funciones a las que llama): si no cambian ellos ni las texturas, su resultado tampoco."""
    ix, n = {}, 0
    for f in re.findall(r'float\s+([^;]+);', F.structs['FXU']):
        for v in f.split(','): ix[v.strip()] = n; n += 1
    vistas, cola, sale = set(), [k['body']], set()
    while cola:
        b = cola.pop(); sale |= {ix[v] for v in re.findall(r'\bU\.(\w+)', b)}
        for w in set(re.findall(r'\b(\w+)\s*\(', b)) & set(F.fn): 
            if w not in vistas: vistas.add(w); cola.append(F.fn[w]['body'])
    return sorted(sale)


def fija(b, sabe):
    """Quita los «if (condición)» y «condición ? a : b» cuyo resultado ya se sabe."""
    i = 0
    while True:
        m = re.compile(r'\bif\s*\(').search(b, i)
        if not m: break
        e = close(b, m.end() - 1); c = ' '.join(b[m.end():e].split())
        if c not in sabe: i = m.end(); continue
        def orden(k):                                          # dónde acaba la orden que empieza en k
            k = re.compile(r'\s*').match(b, k).end()
            if b[k] == '{': return k, close(b, k, '{', '}') + 1
            q = re.compile(r'if\s*\(').match(b, k)
            if q:
                _, f = orden(close(b, q.end() - 1) + 1); z = re.compile(r'\s*else\b').match(b, f)
                return k, orden(z.end())[1] if z else f
            d = 0
            for j in range(k, len(b)):
                d += (b[j] in '([{') - (b[j] in ')]}')
                if b[j] == ';' and d == 0: return k, j + 1
        a0, a1 = orden(e + 1); si, no, fin = b[a0:a1], '', a1; z = re.compile(r'\s*else\b').match(b, a1)
        if z: n0, fin = orden(z.end()); no = b[n0:fin]
        b = b[:m.start()] + (si if sabe[c] else no) + b[fin:]; i = m.start()
    for c, v in sabe.items():
        while c + ' ?' in b:
            i = b.index(c + ' ?'); j = i + len(c) + 2; d = 0; dos = None
            for k in range(j, len(b)):
                if d == 0 and b[k] == ':' and dos is None: dos = k
                if d == 0 and (b[k] in ',;)'): break
                d += (b[k] in '([{') - (b[k] in ')]}')
            b = b[:i] + '(' + (b[j:dos] if v else b[dos + 1:k]).strip() + ')' + b[k:]
    return b


TYPES = {'float2': 'vec2', 'float3': 'vec3', 'float4': 'vec4', 'int2': 'ivec2', 'int3': 'ivec3', 'int4': 'ivec4',
         'uint2': 'uvec2', 'uint3': 'uvec3', 'uint4': 'uvec4', 'fabs': 'abs', 'atan2': 'atan', 'rsqrt': 'inversesqrt'}
RESERVED = {'in', 'out', 'sample', 'input', 'output', 'filter', 'common', 'active', 'smooth', 'flat', 'patch', 'shared', 'buffer', 'texture',
            'half', 'partition', 'packed', 'resource', 'precise', 'near', 'far', 'fixed', 'this', 'union', 'shader', 'noise'}

HEAD = '''#version 460
#extension GL_EXT_samplerless_texture_functions : require
bvec2 c_gt(vec2 a, vec2 b) { return greaterThan(a, b); }
bvec3 c_gt(vec3 a, vec3 b) { return greaterThan(a, b); }
bvec2 c_gt(vec2 a, float b) { return greaterThan(a, vec2(b)); }
bvec3 c_gt(vec3 a, float b) { return greaterThan(a, vec3(b)); }
bvec2 c_ge(vec2 a, vec2 b) { return greaterThanEqual(a, b); }
bvec3 c_ge(vec3 a, vec3 b) { return greaterThanEqual(a, b); }
bvec2 c_le(vec2 a, vec2 b) { return lessThanEqual(a, b); }
bvec3 c_le(vec3 a, vec3 b) { return lessThanEqual(a, b); }
bvec2 c_lt(vec2 a, float b) { return lessThan(a, vec2(b)); }
bvec3 c_lt(vec3 a, float b) { return lessThan(a, vec3(b)); }
bvec2 c_lt(vec2 a, vec2 b) { return lessThan(a, b); }
bvec3 c_lt(vec3 a, vec3 b) { return lessThan(a, b); }
vec2 select(vec2 a, vec2 b, bvec2 c) { return mix(a, b, c); }
vec3 select(vec3 a, vec3 b, bvec3 c) { return mix(a, b, c); }
float select(float a, float b, bool c) { return c ? b : a; }
float fmod(float a, float b) { return a - b * trunc(a / b); }
'''


P3 = '''vec4 srcFix(vec4 c) {
    if (FULL.z == 0u) return c;
    vec3 a = abs(c.rgb), l = sign(c.rgb) * mix(pow((a + 0.055) / 1.055, vec3(2.4)), a / 12.92, lessThanEqual(a, vec3(0.04045)));
    vec3 s = vec3(dot(l, vec3(1.2249401, -0.2249404, 0.0)), dot(l, vec3(-0.0420569, 1.0420571, 0.0)), dot(l, vec3(-0.0196376, -0.0786361, 1.0982735)));
    a = abs(s);
    return vec4(sign(s) * mix(1.055 * pow(a, vec3(1.0 / 2.4)) - 0.055, a * 12.92, lessThanEqual(a, vec3(0.0031308))), c.a);
}'''


def strip(s):
    s = re.sub(r'/\*.*?\*/', '', s, flags=re.S)
    return re.sub(r'//[^\n]*', '', s)


def load(name, seen):
    out = []
    for ln in open(f'{SRC}/{name}', encoding='utf-8').read().split('\n'):
        m = re.match(r'\s*#include\s*"([^"]+)"', ln)
        if m:
            if m[1] not in seen:
                seen.add(m[1]); out.append(load(m[1], seen))
        elif re.match(r'\s*#(include|pragma)', ln) or 'using namespace' in ln: pass
        else: out.append(ln)
    return '\n'.join(out)


def close(s, i, o='(', c=')'):
    """posición del cierre que corresponde a s[i]"""
    d = 0
    for j in range(i, len(s)):
        if s[j] == o: d += 1
        elif s[j] == c:
            d -= 1
            if d == 0: return j
    raise ValueError('sin cerrar: ' + s[i:i + 80])


def split(s, sep=','):
    out, d, cur = [], 0, ''
    for ch in s:
        if ch in '([{': d += 1
        elif ch in ')]}': d -= 1
        if ch == sep and d == 0: out.append(cur.strip()); cur = ''
        else: cur += ch
    if cur.strip(): out.append(cur.strip())
    return out


def params(s):
    s = re.sub(r'<([^>]*)>', lambda m: '<' + m[1].replace(',', ';') + '>', s)
    r = []
    for p in split(s):
        p = ' '.join(p.split())
        a = re.search(r'\[\[(.*?)\]\]', p); attr = a[1] if a else ''
        p = re.sub(r'\s*\[\[.*?\]\]', '', p)
        m = re.match(r'(texture\w+)\s*<\s*float\s*(?:;\s*access::(\w+)\s*)?>\s*(\w+)$', p)
        if m: r.append(dict(k='tex', t=m[1], acc=m[2] or 'sample', n=m[3], a=attr)); continue
        m = re.match(r'sampler\s+(\w+)$', p)
        if m: r.append(dict(k='smp', n=m[1], a=attr)); continue
        m = re.match(r'constant\s+(\w+)\s*\*\s*(\w+)$', p)
        if m: r.append(dict(k='ptr', t=m[1], n=m[2], a=attr)); continue
        m = re.match(r'constant\s+(\w+)\s*&\s*(\w+)$', p)
        if m: r.append(dict(k='ref', t=m[1], n=m[2], a=attr)); continue
        m = re.match(r'thread\s+(\w+)\s*&\s*(\w+)$', p)
        if m: r.append(dict(k='io', t=m[1], n=m[2], a=attr)); continue
        m = re.match(r'(?:const\s+)?(\w+)\s+(\w+)$', p)
        if not m: raise SystemExit('parámetro que no entiendo: ' + p)
        r.append(dict(k='val', t=m[1], n=m[2], a=attr))
    return r


class File:
    def __init__(s, name):
        t = strip(load(name + '.metal', set()))
        s.defs = '\n'.join(l for l in t.split('\n') if l.startswith('#define'))
        t = '\n'.join(l for l in t.split('\n') if not l.startswith('#define'))
        macros = dict(re.findall(r'#define (\w+) (.+)', s.defs))
        for k in ('HDR_KNOTS_R', 'HDR_KNOTS_G', 'HDR_KNOTS_B'):
            if k in macros: t = re.sub(r'\b' + k + r'\b', macros[k], t)
        s.defs = '\n'.join(l for l in s.defs.split('\n') if 'HDR_KNOTS' not in l)
        s.samplers = {}
        for m in re.finditer(r'constexpr\s+sampler\s+(\w+)\s*\((.*?)\)\s*;', t): s.samplers[m[1]] = m[2]
        t = re.sub(r'constexpr\s+sampler\s+\w+\s*\(.*?\)\s*;', '', t)
        s.structs, s.consts, s.fn, s.kern, s.order = {}, [], {}, {}, []
        i = 0
        while i < len(t):
            m = re.compile(r'\s*').match(t, i); i = m.end()
            if i >= len(t): break
            m = re.compile(r'struct\s+(\w+)\s*\{').match(t, i)
            if m:
                e = close(t, m.end() - 1, '{', '}'); s.structs[m[1]] = t[m.end():e]; i = t.index(';', e) + 1; continue
            m = re.compile(r'constant\s+(\w+)\s+(\w+)((?:\s*\[\d+\])*)\s*=\s*').match(t, i)
            if m:
                j = m.end()
                e = close(t, j, '{', '}') + 1 if t[j] == '{' else t.index(';', j)
                s.consts.append((m[1], m[2], m[3].replace(' ', ''), t[j:e])); i = t.index(';', e) + 1; continue
            m = re.compile(r'(inline|kernel)\s+(\w+)\s+(\w+)\s*\(').match(t, i)
            if m:
                e = close(t, m.end() - 1); b = t.index('{', e); f = close(t, b, '{', '}')
                d = dict(name=m[3], ret=m[2], par=params(t[m.end():e]), body=t[b:f + 1])
                (s.kern if m[1] == 'kernel' else s.fn)[m[3]] = d
                i = f + 1; continue
            raise SystemExit(f'{name}: no entiendo: ' + t[i:i + 120])
        s.cnames = {c[1] for c in s.consts}


def glsl_types(b): return re.sub(r'\b(' + '|'.join(TYPES) + r')\b', lambda m: TYPES[m[1]], b)


class Kernel:
    def __init__(s, file, k):
        s.f, s.k, s.inst, s.out, s.smp = file, k, {}, [], []
        s.tex = {}     # nombre -> (tipo, acceso)
        env, s.bind, main = {}, [], []
        for p in k['par']:
            if p['k'] == 'tex': s.tex['T_' + p['n']] = (p['t'], p['acc']); env[p['n']] = 'T_' + p['n']; s.bind.append(('tex', int(re.search(r'\d+', p['a'])[0]), 'T_' + p['n'], p))
            elif p['k'] in ('ptr', 'ref'): s.bind.append(('buf', int(re.search(r'\d+', p['a'])[0]), 'B_' + p['n'], p)); env[p['n']] = 'B_' + p['n']
            elif 'thread_position' in p['a']: s.gid = p
        s.tiled = k['name'] in TILED
        body = s.fix(k['body'], env)
        g = s.gid
        if g['t'] == 'uint': pre = f'uint {g["n"]} = gl_GlobalInvocationID.x;'
        else: pre = f'uvec2 {g["n"]} = gl_GlobalInvocationID.xy' + (' + TILE.xy;' if s.tiled else ';')
        s.main = 'void main() {\n' + pre + '\n' + body[1:]
        s.line = g['t'] == 'uint'

    # ---- llamadas a funciones con tablas o texturas: una copia por combinación
    def fix(s, b, env):
        for n in s.f.samplers: env.setdefault(n, n)
        b = re.sub(r'\b(\d+\.\d*(?:[eE][-+]?\d+)?|\d+[eE][-+]?\d+)f\b', r'\1', b)      # 1.0f -> 1.0
        b = b.replace('precise::', '').replace('metal::', '')
        b = re.sub(r'as_type<uint>\s*\(', 'floatBitsToUint(', b); b = re.sub(r'as_type<float>\s*\(', 'uintBitsToFloat(', b)
        # palabras que GLSL se reserva
        b = re.sub(r'(?<![\w.])(' + '|'.join(RESERVED) + r')\b(?!\s*\()', r'\1_', b)
        out, i = '', 0
        while i < len(b):
            m = re.compile(r'[A-Za-z_]\w*').match(b, i)
            if not m: out += b[i]; i += 1; continue
            w = m[0]; j = m.end()
            if i > 0 and re.match(r'[\w]', b[i - 1]): out += w; i = j; continue
            if out.rstrip().endswith('.') and not re.search(r'\d\.$', out.rstrip()): out += w; i = j; continue         # miembro: r.xyz
            nx = re.compile(r'\s*').match(b, j).end()
            if w in s.f.fn and nx < len(b) and b[nx] == '(':
                e = close(b, nx); out += s.call(s.f.fn[w], split(b[nx + 1:e]), env); i = e + 1; continue
            if w == 'select' and b[nx] == '(':
                e = close(b, nx); a = split(b[nx + 1:e]); out += f'select({s.fix(a[0], env)}, {s.fix(a[1], env)}, {s.cmp(a[2], env)})'; i = e + 1; continue
            if w in ('any', 'all') and b[nx] == '(':
                e = close(b, nx); out += f'{w}({s.cmp(b[nx + 1:e], env)})'; i = e + 1; continue
            v = env.get(w)
            if v is None: out += w; i = j; continue
            if isinstance(v, tuple):                  # tabla con desplazamiento: (nombre, índice previo, modo)
                nm, idx, mode = v
                if b[nx] == '[':
                    e = close(b, nx, '[', ']'); q = s.fix(b[nx + 1:e], env)
                    out += f'{nm}[{idx}][{q}]' if mode == 'row' else f'{nm}[{idx} + ({q})]'; i = e + 1; continue
                raise SystemExit('tabla sin índice: ' + b[i:i + 60])
            if v in s.tex and nx < len(b) and b[nx] == '.':
                m2 = re.compile(r'\.\s*(\w+)\s*\(').match(b, nx); e = close(b, m2.end() - 1); a = split(b[m2.end():e])
                out += s.texop(v, m2[1], a, env); i = e + 1; continue
            out += v; i = j
        return out

    def cmp(s, e, env):
        for op, f in (('>=', 'c_ge'), ('<=', 'c_le'), ('>', 'c_gt'), ('<', 'c_lt')):
            p = s.top(e, op)
            if p: return f'{f}({s.fix(p[0], env)}, {s.fix(p[1], env)})'
        return s.fix(e, env)

    @staticmethod
    def top(e, op):
        d = 0
        for i, ch in enumerate(e):
            if ch in '([': d += 1
            elif ch in ')]': d -= 1
            elif d == 0 and e.startswith(op, i): return e[:i], e[i + len(op):]

    def sampler(s, n, env):
        n = env.get(n, n)
        if n not in s.smp: s.smp.append(n)
        return n

    def texop(s, t, op, a, env):
        ty, acc = s.tex[t]
        sz = f'imageSize({t})' if acc == 'write' else f'textureSize({t}, 0)'
        if op in ('get_width', 'get_height'):
            c = 'x' if op == 'get_width' else 'y'
            return f'FULL.{c}' if s.tiled and acc == 'write' else f'uint({sz}.{c})'
        if op == 'read': return f'texelFetch({t}, ivec2({s.fix(a[0], env)})' + (' - ivec2(TILE.xy)' if s.tiled and t in TILED[s.k['name']] else '') + ', 0)'
        if op == 'write':
            v, p = s.fix(a[0], env), s.fix(a[1], env)
            if ty == 'texture2d_array': return f'imageStore({t}, ivec3(ivec2({p}), int({s.fix(a[2], env)})), {v})'
            return f'imageStore({t}, ivec2({p})' + (' - ivec2(TILE.xy)' if s.tiled else '') + f', {v})'
        if op == 'sample':
            sm = s.sampler(a[0], env); uv = s.fix(a[1], env); lod = '0.0'
            for x in a[2:]:
                m = re.match(r'level\s*\((.*)\)$', x, re.S)
                if m: lod = s.fix(m[1], env)
            if ty == 'texture2d_array': return f'textureLod(sampler2DArray({t}, {sm}), vec3({uv}, float({s.fix(a[2], env)})), {lod})'
            r = f'textureLod(sampler{"3D" if ty == "texture3d" else "2D"}({t}, {sm}), {uv}, {lod})'
            return f'srcFix({r})' if s.k['name'].startswith('develop') and t == 'T_src' else r
        raise SystemExit('textura: ' + op)

    def call(s, fn, args, env):
        assert len(args) == len(fn['par']), (fn['name'], args)
        for i, (p, a) in enumerate(zip(fn['par'], args)):       # tabla elegida con «cond ? A : B»: una llamada para cada una
            q = s.top(a, '?') if p['k'] == 'ptr' else None
            if q:
                x = s.top(q[1], ':'); c = [args[:i] + [v.strip()] + args[i + 1:] for v in x]
                return f'(({s.fix(q[0], env)}) ? {s.call(fn, c[0], env)} : {s.call(fn, c[1], env)})'
        key, sub, rest, extra = [fn['name']], {}, [], []
        for p, a in zip(fn['par'], args):
            if p['k'] in ('tex', 'smp', 'ref'): v = env.get(a, a); sub[p['n']] = v; key.append(v)
            elif p['k'] == 'ptr':
                m = re.match(r'(\w+)$', a); off = s.top(a, '+'); row = re.match(r'(\w+)\s*\[(.*)\]$', a, re.S)
                if not (m or row or off): raise SystemExit(f'tabla rara en {fn["name"]}: {a}')
                nm = (m or row)[1] if (m or row) else off[0].strip(); base = env.get(nm, nm)
                if m: sub[p['n']] = base; key.append(base if isinstance(base, str) else '/'.join(base)); 
                else:
                    assert isinstance(base, str); ix = '_ix_' + p['n']; mode = 'row' if row else 'off'
                    sub[p['n']] = (base, ix, mode); key.append(base + '/' + mode); extra.append(ix); rest.append('int(' + s.fix(row[2] if row else off[1], env) + ')')
                if m and isinstance(base, tuple): extra.append(base[1]); rest.append(base[1])
            else: rest.append(s.fix(a, env))
        k = '|'.join(key)
        if k not in s.inst:
            nm = fn['name'] if fn['name'] not in s.inst.values() else f'{fn["name"]}_{sum(1 for v in s.inst.values() if re.fullmatch(fn["name"] + r"(_\d+)?", v))}'
            s.inst[k] = nm
            ps = [(('inout ' if p['k'] == 'io' else '') + p['t'] + ' ' + (p['n'] + '_' if p['n'] in RESERVED else p['n'])) for p in fn['par'] if p['k'] in ('val', 'io')]
            order = [p for p in fn['par']]; pl, ie, iv = [], 0, 0          # los índices van en el sitio de su tabla
            for p in order:
                if p['k'] in ('val', 'io'): pl.append(ps[iv]); iv += 1
                elif p['k'] == 'ptr' and isinstance(sub[p['n']], tuple): pl.append('int ' + sub[p['n']][1])
            body = s.fix(fn['body'], dict(sub))
            s.out.append(f'{fn["ret"]} {nm}({", ".join(pl)}) {body}')
        return f'{s.inst[k]}({", ".join(rest)})'

    def glsl(s):
        o = [HEAD, s.f.defs]
        used = '\n'.join(s.out) + s.main
        for n, b in s.f.structs.items():
            if re.search(r'\b' + n + r'\b', used) or any(p.get('t') == n for *_, p in s.bind): o.append(f'struct {n} {{{b}}};')
        x = s.k['name']
        o.append('layout(local_size_x = ' + ('8, local_size_y = 1' if s.line else '8, local_size_y = 8') + ') in;')
        meta = dict(tex={}, buf={}, smp=[], tiled=s.tiled, line=s.line)
        for kind, ix, nm, p in s.bind:
            if kind == 'tex':
                if p['acc'] == 'write': o.append(f'layout(set = 0, binding = {ix}, rgba16f) uniform writeonly image2D{"Array" if "array" in p["t"] else ""} {nm};')
                else: o.append(f'layout(set = 0, binding = {ix}) uniform texture{dict(texture2d="2D", texture3d="3D", texture2d_array="2DArray")[p["t"]]} {nm};')
                meta['tex'][ix] = [p['t'], 'write' if p['acc'] == 'write' else 'read']
            else:
                arr = '[]' if p['k'] == 'ptr' else ''
                o.append(f'layout(std430, set = 1, binding = {ix}) readonly buffer BB{ix} {{ {p["t"]} {nm}{arr}; }};'); meta['buf'][ix] = p['n']
        for i, n in enumerate(s.smp):
            o.append(f'layout(set = 2, binding = {i}) uniform sampler {n};'); meta['smp'].append(s.f.samplers[n])
        if s.tiled: o.append('layout(std140, set = 3, binding = 0) uniform Trozo { uvec4 TILE; uvec4 FULL; };')
        if x.startswith('develop'): o.append(P3)
        if 'azar(' in used:
            n = max(meta['buf']) + 1; o.append(f'layout(std430, set = 1, binding = {n}) readonly buffer Azar {{ float AZAR[]; }};'); o.append(AZAR); meta['buf'][n] = 'AZAR'
        tab = []
        for t, n, dim, v in s.f.consts:
            if not re.search(r'\b' + n + r'\b', used): continue
            # Las tablas van en un búfer aparte. Como constantes, al traducir se copiaban enteras por cada lectura y por cada píxel (108 colores en Dream 2).
            if dim: tab.append((t, n, dim, [float(x) for x in re.findall(r'(?<![\w.])-?\d+\.?\d*(?:[eE][-+]?\d+)?', re.sub(r'\bfloat\d\b', '', v))]))
            else:
                v = re.sub(r'\b(\d+\.\d*(?:[eE][-+]?\d+)?|\d+[eE][-+]?\d+)f\b', r'\1', v)
                o.append(f'const {t} {n}{dim} = {v};')
        if tab:
            tab.sort(key=lambda x: x[0] == 'float'); a = []            # primero las de colores (alineadas a 16 bytes) y luego las sueltas
            for t, n, dim, v in tab:
                k = {'float': 1, 'float3': 3, 'float4': 4}[t]; q = 1
                for d in re.findall(r'\d+', dim): q *= int(d)
                assert len(v) == q * k, (n, dim, len(v), q * k)
                a += v if k == 1 else [y for i in range(0, len(v), k) for y in v[i:i + k] + [0.0] * (4 - k)]
            meta['tablas'] = a; o.append('layout(std430, set = 1, binding = 15) readonly buffer Tablas { ' + ' '.join(f'{t} {n}{dim};' for t, n, dim, _ in tab) + ' };')
        o += s.out + [s.main]
        return glsl_types('\n'.join(o)), meta


if __name__ == '__main__':
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); metas = {}
    for f in ('Develop', 'DreamBake', 'StyleFX'):
        F = File(f)
        for n, l in SOLO_AQUI.items():
            for a, b in l:
                if n in F.fn: assert a in F.fn[n]['body'], a; F.fn[n]['body'] = F.fn[n]['body'].replace(a, b)
        for n, k in F.kern.items():
            g, metas[n] = Kernel(F, k).glsl()
            if f == 'StyleFX': metas[n]['usa'] = usados(F, k)
            open(f'{out}/{n}.comp', 'w').write(g)
        for n, (de, sabe, cambia) in LIGEROS.items():
            if de not in F.kern: continue
            b = F.kern[de]['body']
            for x, y in cambia: b, q = re.subn(x, y, b, flags=re.S); assert q, x
            for c in sabe: assert c in ' '.join(b.split()) or c in ('fg.on', '!fg.on'), 'ya no está: ' + c
            g, metas[n] = Kernel(F, {**F.kern[de], 'name': n, 'body': fija(b, sabe)}).glsl(); open(f'{out}/{n}.comp', 'w').write(g)
    json.dump(metas, open(f'{out}/kernels.json', 'w'), indent=0, sort_keys=True); print(len(metas), 'kernels')
