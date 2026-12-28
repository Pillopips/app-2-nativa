# Compara el motor de Android y PC con el código ORIGINAL del iPhone (los .metal ejecutados en el procesador, tools/procesador).
#   python3 ../../tools/procesador/build.py ; cargo build --release ; python3 comparar.py foto1.png [foto2.png …]          (--filtros: los 217; --luna: fotos con luna)
# Las fotos, de menos de 1024 px: así la vista previa, el desenfoque y la foto tienen el mismo tamaño y no entra en juego cómo se reduce.
import os, sys, json, subprocess, math
from PIL import Image
A = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.normpath(A + '/../..'); sys.path.insert(0, RAIZ + '/tools/procesador')
from looks import *
import luna
DV, DB = Lib('Develop'), Lib('DreamBake'); R = RAIZ + '/nativa/Resources/'
PAR = json.load(open(R + 'params.json')); IX = {q['id']: i for i, q in enumerate(PAR)}; FIL = json.load(open(R + 'filters.json')); LOOK = json.load(open(R + 'looks.json')); SUB = json.load(open(R + 'vsub.json')); HB = json.load(open(R + 'hdrbase.json'))
VS = np.fromfile(R + 'vslut.bin', np.uint8); VC = np.fromfile(R + 'vslut_custom.bin', np.uint8); VB = np.fromfile(R + 'vsub.bin', np.uint8); N = 25 ** 3 * 3
HUE = set("leakHue leakAngle leakType leakSeed dustSeed shHue hiHue midHue dzMode dzAngle dzFocusPos dzTintHue dzGlowMode dzGlowHue dzHalHue dzGrainMode frStyle frThick frHue frSat frLum frRound frShadow frRough frSeed".split())

def lut(fid, car=0, cal=0):
    f = next(x for x in FIL if x['id'] == fid)
    if f.get('custom'): t = VC[:N].astype(float)
    else:
        k = [x['id'] for x in FIL if not x.get('custom')].index(fid); t = VS[k * N:(k + 1) * N].astype(float); s = next((i for i, x in enumerate(SUB) if x['id'] == fid), None)
        if s is not None and (car or cal):
            T = VB[s * 6 * N:(s + 1) * 6 * N].reshape(6, N).astype(float); b = t.copy()
            ca = [np.interp(car, [-6, -3, 0, 3, 6], w) for w in ([1, 0, 0, 0, 0], [0, 1, 0, 0, 0], [0, 0, 0, 1, 0], [0, 0, 0, 0, 1])]
            for w, x in zip(ca, T[:4]): t += w * (x - b)
            if SUB[s].get('cal'): t += max(0, -cal) / 6 * (T[4] - b) + max(0, cal) / 6 * (T[5] - b)
            t = np.clip(np.floor(t + .5), 0, 255)
    return np.c_[t.reshape(-1, 3) / 255, np.ones(25 ** 3)].astype(np.float32)

def curva(p):
    p = sorted(p); n = len(p); d = [(p[i + 1][1] - p[i][1]) / max(1e-6, p[i + 1][0] - p[i][0]) for i in range(n - 1)]; m = [d[0]] + [0 if d[i - 1] * d[i] <= 0 else (d[i - 1] + d[i]) / 2 for i in range(1, n - 1)] + [d[-1]]
    for i in range(n - 1):
        if abs(d[i]) < 1e-9: m[i] = m[i + 1] = 0; continue
        a, b = m[i] / d[i], m[i + 1] / d[i]; q = a * a + b * b
        if q > 9: t = 3 / math.sqrt(q); m[i], m[i + 1] = t * a * d[i], t * b * d[i]
    def f(x):
        if x <= p[0][0]: return p[0][1]
        if x >= p[-1][0]: return p[-1][1]
        i = 0
        while x > p[i + 1][0]: i += 1
        h = p[i + 1][0] - p[i][0]; t = (x - p[i][0]) / h; return (2 * t ** 3 - 3 * t * t + 1) * p[i][1] + (t ** 3 - 2 * t * t + t) * h * m[i] + (-2 * t ** 3 + 3 * t * t) * p[i + 1][1] + (t ** 3 - t * t) * h * m[i + 1]
    return f

def efectiva(e):
    v = {q['id']: q['def'] for q in PAR}; v.update(e.get('values', {})); s = e.get('strength', 1); cap = (0, 1, 1); o = dict(v); fid = e.get('filterId') or ''
    if fid.startswith('look:'):
        _, k, n = fid.split(':', 2); d = next(l for l in LOOK[k] if l['name'] == n)['d']
        for q in PAR:
            i = q['id']
            if i in d and i not in HUE: o[i] += (d[i] - q['def']) * s
            if i in d and i in HUE and abs(v[i] - q['def']) < 1e-6: o[i] = d[i]
        cap = (1, 1.5 + 1.2 * max(0, v['saturation']) + .8 * max(0, v['vibrance']), 1 + 3 * (abs(v['temp']) + abs(v['tint'])) + 3 * (v['shSat'] + v['hiSat'] + v['midSat']))
    for q in PAR: o[q['id']] = min(q['max'], max(q['min'], o[q['id']]))
    if o['dzBloom'] > 0: t = min(1, max(0, (o['dzBlur'] - .12) / .6)); o['dzBloom'] *= t * t * (3 - 2 * t)
    return o, cap

def grano(o, L, seed=1, mmin=.45, size=None, rough=None):
    c = lambda k: o[k]; dz = size is not None; sg = 2.3e-4 * L * (size if dz else c('grainSize')) * (1.45 - .9 * (rough if dz else c('grainRough'))) * (.85 + .5 * (0 if dz else c('grainSoft'))); m = min(12, max(mmin, sg / (2.3e-4 * 4032))); wc = 0 if dz else c('grainClump') * .9; ou = 0 if dz else c('grainOutlier')
    T = 1024; W = lambda: Tex(w=T, h=T); w0 = W(); DV('grainNoise', [w0], T, T, [(C.c_uint * 1)(seed)]); s1, s2, w2, qy = .853 * m, 2.308 * m, -.343, .915; rf = lambda s: min(110, max(1, math.ceil(3.6 * s)))
    def gk(s): r = rf(s); a = np.exp(-np.arange(-r, r + 1) ** 2 / (2 * s * s)); return a / a.sum()
    def gd(a, b): r = min(len(a), len(b)) // 2; return float(a[len(a) // 2 - r:len(a) // 2 + r + 1] @ b[len(b) // 2 - r:len(b) // 2 + r + 1])
    import struct
    def bl(s, dx, dy, sig, k=1.): d = W(); b = C.create_string_buffer(struct.pack('4i4f', T, dx, dy, rf(sig), sig, k, 0, 0)); DV('grainBlur', [s, d], T, T, [b]); return d
    y1, y2 = s1 * qy, s2 * qy; N_ = gd(gk(s1), gk(s1)) * gd(gk(y1), gk(y1)) + 2 * w2 * gd(gk(s1), gk(s2)) * gd(gk(y1), gk(y2)) + w2 * w2 * gd(gk(s2), gk(s2)) * gd(gk(y2), gk(y2)); h1, h2 = bl(w0, 1, 0, s1), bl(w0, 1, 0, s2); cl = h1
    if wc > .001: w1 = W(); DV('grainNoise', [w1], T, T, [(C.c_uint * 1)(seed + 1)]); sc = 3.8 * m; cl = bl(bl(w1, 1, 0, sc), 0, 1, sc, 1 / gd(gk(sc), gk(sc)))
    pl = .015 * (1 - min(1, ou * 2)); o_ = W(); b = C.create_string_buffer(struct.pack('4i12f', T, rf(y1), rf(y2), 0, y1, y2, w2, 1 / math.sqrt(N_), wc if wc > .001 else 0, 1 / math.sqrt(1 + wc * wc), ou, 1 / math.sqrt(1 + ou * ou * .375), pl, 1 / math.sqrt(1 - 6 * pl + 15 * pl * pl), 0, 0))
    DV('grainFinal', [h1, h2, cl, o_], T, T, [b]); return Tex(o_.a, mips=True)          # a tamaño real: nivel 0, ganancia 1 (salvo granos muy finos)

def estad(a):
    H, W = a.shape[:2]; k = 96 / max(H, W); s = np.dstack([np.asarray(Image.fromarray(c).resize((max(1, round(W * k)), max(1, round(H * k))), Image.LANCZOS)) for c in s2l(a).astype(np.float32).transpose(2, 0, 1)]); s = np.where(s <= .0031308, s * 12.92, 1.055 * np.maximum(s, 1e-9) ** (1 / 2.4) - .055); s = np.round(s * 255) / 255; l = s @ np.array([.2126, .7152, .0722]); q = np.sort(np.round(l.ravel() * 255)) / 255; n = len(q)
    r, g, b = s[..., 0], s[..., 1], s[..., 2]; y = .299 * r + .587 * g + .114 * b; e = 1 - sst(.75, 1.25, np.hypot(((b - y) * .564 + .095) / .066, ((r - y) * .713 - .095) / .062)); mx, mn = s.max(-1), s.min(-1); sat = (mx - mn) / np.maximum(mx, 1e-3); hr = (g - b) / np.maximum(r - b, 1e-3)
    p = e * sst(.14, .26, sat) * (1 - sst(.52, .70, sat)) * sst(.10, .20, hr) * (1 - sst(.52, .66, hr)) * sst(.07, .20, y) * (1 - sst(.93, 1, y)) * sst(-.01, .03, r - g) * sst(-.01, .04, g - b)
    return [l.mean(), q[max(0, math.ceil(.02 * n) - 1)], q[max(0, math.ceil(.98 * n) - 1)], np.sqrt(((s - l[..., None]) ** 2).sum(-1)).mean()], float(sst(.002, .012, p.mean()))

def pila(capas, fotos={}, filtros={}):          # LayerRun.make: 68 números y hasta 4 texturas
    u = np.zeros(68, np.float32); t = []; base = False
    for i, L in enumerate(capas):
        if not L.get('vis', True) or L.get('op', 1) <= .001 or len(t) > 3: continue
        n = len(t); A, B, Cc, D = 4 + n * 4, 20 + n * 4, 36 + n * 4, 52 + n * 4; k = L['kind']; x = None
        if k == 'photo': x = Tex(rgba(fotos[L['img']]).a, mips=True); u[B:B + 4] = [2 ** L.get('s', 0), np.radians(L.get('rot', 0)), L.get('x', 0), L.get('y', 0)]; u[Cc:Cc + 4] = [-1 if L.get('fx') else 1, -1 if L.get('fy') else 1, x.w, x.h]; u[D] = bool(L.get('mono')); u[D + 1] = L.get('ev', 0)
        if k == 'photo' and L.get('blend', 0) >= 15 and not base: u[D + 2] = L.get('bev', 0); base = True
        if k == 'leak': u[B:B + 4] = [L.get('type', 6), L.get('hue', 0), L.get('seed', 1), L.get('angle', 0)]; u[Cc] = L.get('amt', .8)
        if k == 'look': x = filtros[i]
        u[A:A + 4] = [dict(photo=0, leak=1, dust=2, look=3)[k], L.get('op', 1), L.get('blend', 0), 1 if L.get('over') or L.get('top') else 0]; t.append(x)
    u[0] = len(t); return flt(*u), t + [None] * (4 - len(t))
toma = lambda L: L['kind'] == 'photo' and L.get('blend', 0) >= 15

def original(a, e, fotos={}, mascara=None, persona=None):
    enc = [L for L in e.get('layers', []) if L.get('over')]
    if enc:                     # capas: van encima del resultado ya terminado (addCaps y stack en ImageEngine.swift)
        tomas = [L for L in e['layers'] if toma(L)]; r = original(a, {**e, 'layers': tomas}, fotos, mascara, persona); o, _ = efectiva(e); fl = {}; v = e.get('values', {})
        for i, L in enumerate(enc):
            if L['kind'] == 'look':
                x = dict(filterId=L['look'], values={**v, 'frStyle': 0}, layers=tomas, **{k: e[k] for k in ('geo', 'curves', 'moon', 'moonAt', 'moonSize', 'moonGlow') if k in e}); f = original(a, x, fotos, mascara, persona) if not L['look'].startswith('fx:') else dream(original(a, {**x, 'filterId': None}, fotos, mascara, persona), noise=1); fl[i] = rgba(f)
        u, t = pila(enc, fotos, fl); H, W = r.shape[:2]; marco = o['frStyle'] > .5 and o['frThick'] > .001; hh, ww = (original(a, dict(geo=e['geo'])) if 'geo' in e else a).shape[:2]
        d = Tex(w=W, h=H); DV('capas', [rgba(r), None, d, None, *t, None], W, H, [flt(*[o[q['id']] for q in PAR]), flt(ww, hh, W, H, marco, 0, 0, 0, 0, 0, 0, max(0, math.log2(3072 / max(ww, hh))), 0, 0, 0, 0), u]); return np.clip(d.a[..., :3], 0, 1)
    fid = e.get('filterId') or ''; H, W = a.shape[:2]
    o, cap = efectiva(e); g = e.get('geo', {}); ang, qr, fl = g.get('angle', 0), g.get('quarter', 0), -1 if g.get('flip') else 1; ph = math.radians(ang + 90 * qr); c, s = math.cos(ph), math.sin(ph); m = [c * fl, s, -s * fl, c]
    fr = (H, W) if qr % 2 else (W, H); w, h = fr
    if ang or g.get('aspect', 'orig') != 'orig': ar = (lambda p: float(p[0]) / float(p[1]))(g['aspect'].split(':')) if ':' in g.get('aspect', '') else fr[0] / fr[1]; t = max(1, min(W / 2 / max(1e-4, abs(m[0]) * ar + abs(m[1])), H / 2 / max(1e-4, abs(m[2]) * ar + abs(m[3])))); w, h = 2 * ar * t, 2 * t
    ow, oh = max(1, round(w)), max(1, round(h)); L = max(w, h); st, piel = estad(a); src = rgba(a); bl = Tex(src.a, mips=True); marco = o['frStyle'] > .5 and o['frThick'] > .001; cw, ch = ow, oh
    if marco and o['frFit'] > .5:
        T = min(ow, oh) * (.012 + .2 * o['frThick']); x, p, b = {2: (.85, .85, 2.89), 3: (1.7,) * 3, 4: (1.1, 1.1, 3.6), 5: (1.3,) * 3, 6: (1.25,) * 3, 7: (1, 1, 1.9), 9: (1.9, .35, .35) if oh > ow else (.35, 1.9, 1.9)}.get(round(o['frStyle']), (1, 1, 1)); cw, ch = math.floor(ow + 2 * x * T + .5), math.floor(oh + (p + b) * T + .5)
        if o['frFit'] > 1.5: cw = ch = max(cw, ch)
    es = fid and not fid.startswith(('look:', 'fx:')); lt = None; I = e.get('strength', 1); ve = e.get('moon', luna.EMPIEZA * min(1, 4 * I) if es else 0); T_ = None
    if es: t = lut(fid, e.get('fChar', 0), e.get('fWarm', 0)); lt = Tex(t.reshape(625, 25, 4)); T_ = t[:, :3] * 255
    u, tx = pila([L for L in e.get('layers', []) if toma(L)], fotos)
    if any(toma(L) and L.get('vis', True) for L in e.get('layers', [])): ve = 0; e = {**e, 'moonGlow': 0}
    mn = luna.extra((luna.toca(luna.reduce(a, 2048), *e['moonAt']) if 'moonAt' in e else luna.busca(luna.reduce(a))) if ve > 0 or e.get('moonGlow', 0) > 0 else None, T_, ve, I, e.get('moonSize', 0), e.get('moonGlow', 0))
    gt = grano(o, L) if o['grain'] > 0 else None; cv = e.get('curves'); tb = [i % 256 / 255 for i in range(768)]
    if cv: f = [curva(cv.get(k, [[0, 0], [1, 1]])) for k in 'mrgb']; cl = lambda v: min(1, max(0, v)); tb = [cl(f[1 + i // 256](cl(f[0](i % 256 / 255)))) for i in range(768)]
    hsl = any(abs(o[q]) > .001 for q in o if q.startswith('hsl')); X = [e.get('strength', 1) if es else 0, *cap, *st, hsl, 0, 1, 1, bool(cv), 0, 0, 1, 1, L, ow, oh, *m, 0, 0, piel, 0, 1, 0, cw if marco else 0, ch if marco else 0, 1, 1, 1, marco, marco, 1, .6, .15, 0, mascara is not None, 0, persona is not None, 0, 0, 0, 0] + mn
    d = Tex(w=cw, h=ch); T = [src, bl, lt, d, None, None, gt] + [None] * 4 + tx + [mascara, persona]; DV('develop', T, cw, ch, [flt(*[o[q['id']] for q in PAR]), flt(*X), flt(*tb), u, flt(*[0] * 63)]); return np.clip(d.a[..., :3], 0, 1)

G = lambda **v: dict(values=v)
CASOS = {'sin ajustes': {}, 'luz': G(exposure=.4, contrast=.3, highlights=-.4, shadows=.4, whites=.2, blacks=-.2), 'contraste bajo': G(contrast=-.5), 'color': G(temp=.3, tint=-.2, saturation=.4, vibrance=-.3), 'tono de piel': G(skin=.8), 'detalle': G(sharpen=.6, clarity=.5),
    'look': G(fade=.5, rolloff=.6, vignette=-.5), 'tono dividido': G(shSat=.4, shHue=200, hiSat=.4, hiHue=40, midSat=.2), 'HSL': G(hslH0=.5, hslS3=-.6, hslL5=.5, hslH5=-.4), 'flash y resplandor': G(flash=.5, glow=.5), 'dreamy y halación': G(dream=.6, halation=.6),
    'fuga de luz': G(leak=.7), 'fuga aleatoria': G(leak=.7, leakType=6, leakSeed=33), 'aberración': G(aberration=.8), 'grano': G(grain=.5), 'grano con color': G(grain=.6, grainColor=.4, grainClump=.3, grainOutlier=.1, grainSize=1.6),
    'curvas': dict(curves=dict(m=[[0, .05], [.3, .22], [.7, .8], [1, .97]], r=[[0, 0], [.5, .56], [1, 1]])), 'girar y recortar': dict(geo=dict(angle=7, aspect='1:1', flip=True)), 'giro 90': dict(geo=dict(quarter=1)),
    'marco liso': G(frStyle=1, frFit=1), 'polaroid': G(frStyle=2, frFit=1, frShadow=.4), 'tinta': G(frStyle=6, frSeed=12), 'película 35': G(frStyle=8, frSeed=5, frFit=2)}

# una foto con luna (con --luna, y con --filtros los 217): el control en varios sitios, sin filtro, con un look de película, con otra intensidad y señalada
LUNA = {f'luna {k}': e for k, e in {'sin filtro': dict(moon=8), 'sin filtro, a 12': dict(moon=12), 'a 0': dict(filterId='Agfa AU1', moon=0), 'a 3,5': dict(filterId='Agfa AU1', moon=3.5), 'a 12': dict(filterId='Agfa AU1', moon=12), 'intensidad 0,4': dict(filterId='P5 (VSCO)', strength=.4), 'intensidad 0,1': dict(filterId='P5 (VSCO)', strength=.1),
    'carácter': dict(filterId='Agfa AU1', fChar=3, fWarm=2), 'look': dict(filterId='look:film:Portra 400', moon=10, values=dict(grain=-1)), 'girada': dict(filterId='Agfa AU1', geo=dict(angle=7, aspect='1:1', flip=True)), 'marco': dict(filterId='Agfa AU1', values=dict(frStyle=2, frFit=1)), 'dreamy': dict(filterId='Agfa AU1', values=dict(dream=.6, glow=.4)), 'tamaño -4': dict(filterId='Agfa AU1', moonSize=-4), 'tamaño 5': dict(filterId='Agfa AU1', moonSize=5), 'resplandor 5': dict(filterId='P5 (VSCO)', moonGlow=5), 'resplandor 12': dict(filterId='Agfa AU1', moon=11, moonGlow=12), 'solo resplandor': dict(moonGlow=9)}.items()}

def nuestro(foto, e):
    f = f'/tmp/e2-{os.getpid()}.png'; r = subprocess.run([A + '/../target/release/editor2-prueba', foto, f, json.dumps(e)], capture_output=True, text=True)
    if r.returncode: print(r.stderr[-800:]); sys.exit(1)
    return cv2.imread(f)[..., ::-1].astype(np.float32) / 255
def varias(foto, l):            # muchas ediciones de la misma foto de una vez
    f = f'/tmp/e2-{os.getpid()}.png'; r = subprocess.run([A + '/../target/release/editor2-prueba', foto, f, json.dumps(l)], capture_output=True, text=True); assert not r.returncode, r.stderr[-800:]
    return [cv2.imread(f.replace('.png', f'-{i}.png'))[..., ::-1].astype(np.float32) / 255 for i in range(len(l))]
def mide(n, a, b, peor):
    if a.shape != b.shape: print(f'  {n:26s} TAMAÑOS DISTINTOS', a.shape, b.shape); peor.append((99, n)); return
    d = np.abs(np.round(a * 255) - np.round(b * 255)); peor.append((d.mean(), n)); print(f'  {n:26s} media {d.mean():.3f}   99,9 % por debajo de {np.quantile(d, .999):.0f}   máximo {d.max():.0f}')
if __name__ == '__main__':
    peor = []; todos = '--filtros' in sys.argv
    for foto in [x for x in sys.argv[1:] if not x.startswith('--')]:
        a = lee(foto); print(os.path.basename(foto))
        if '--luna' in sys.argv:
            dj = os.path.dirname(os.path.abspath(foto)) + '/donde.json'; w = json.load(open(dj)).get(os.path.basename(foto)[:-4]) if os.path.exists(dj) else None
            for n, e in LUNA.items(): mide(n, original(a, e), nuestro(foto, e), peor)
            if w: e = dict(filterId='Agfa AU1', moon=10, moonAt=w[:2]); mide('luna señalada', original(a, e), nuestro(foto, e), peor)
            if todos: l = [dict(filterId=i['id']) for i in FIL]; [mide(e['filterId'], original(a, e), b, peor) for e, b in zip(l, varias(foto, l))]
            continue
        for n, e in CASOS.items(): mide(n, original(a, e), nuestro(foto, e), peor)
        ids = [f['id'] for f in FIL]; ids = ids if todos else ids[::24]
        for i in ids: mide(i, original(a, dict(filterId=i)), nuestro(foto, dict(filterId=i)), peor)
        s = next(x['id'] for x in SUB if x.get('cal')); e = dict(filterId=s, fChar=4, fWarm=-3, strength=.7); mide(s + ' car/cal', original(a, e), nuestro(foto, e), peor)
        for k in LOOK:
            for l in [l for l in LOOK[k] if 'dust' not in l['d'] and not any(q.startswith('dz') for q in l['d'])][::7]: e = dict(filterId=f'look:{k}:{l["name"]}'); mide(l['name'], original(a, e), nuestro(foto, e), peor)
        e = dict(filterId='fx:dream2', fxGrain=0); mide('Dream 2 (sin ruido)', dream(a, noise=0), nuestro(foto, e), peor); e = dict(filterId='fx:impreso', fxGrain=0); mide('Impreso 70 (sin ruido)', impreso(a, 'no', noise=0), nuestro(foto, e), peor)
    print('peor media:', *max(peor))
