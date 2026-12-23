# «Luna»: la misma cuenta que Luna.swift (iPhone) y luna.rs (Android y PC), en Python, para probarla y para comparar las tres.
# Encuentra la luna (un disco claro con relieve sobre cielo liso) y calcula dónde hay que dejarla ANTES del filtro para que ese filtro no la queme.
#   python3 luna.py foto.png …        dice si la ve y, con los 216 filtros, cuántos la aclaran de más o le borran el relieve, antes y después
#   python3 luna.py --escenas CARPETA FOTOS LUNA.jpg      fabrica las escenas de prueba: el mapa real de la luna (NASA) puesto en cielos de verdad
import sys, os; RA = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0, RA + '/tools/procesador'); from looks import *
import json
R = RA + '/nativa/Resources/'; F = [f for f in json.load(open(R + 'filters.json')) if not f.get('custom')]; ID = [f['id'] for f in F]; V = np.fromfile(R + 'vslut.bin', np.uint8).reshape(-1, 25 ** 3, 3)
W = np.array([.2126, .7152, .0722]); L = lambda a: a @ W
def cuantil(v, q): v = np.sort(v); p = q * (len(v) - 1); i = int(p); return v[i] + (v[min(i + 1, len(v) - 1)] - v[i]) * (p - i)

def reduce(img):
    H, Wd = img.shape[:2]; k = min(1, 768 / max(H, Wd)); s = cv2.resize(img, (max(1, round(Wd * k)), max(1, round(H * k))), interpolation=cv2.INTER_AREA) if k < 1 else img; return np.round(np.clip(s, 0, 1) * 255).astype(np.uint8)
def busca(s8, verb=False):
    s = s8.astype(float) / 255; y = L(s); h, w = y.shape; M = max(h, w); vistas = []; yy, xx = np.mgrid[:h, :w]
    for i in range(20):
        T = .92 - .04 * i; n, lb, st, _ = cv2.connectedComponentsWithStats((y > T).astype(np.uint8), connectivity=4)
        for j in range(1, n):
            x0, y0, bw, bh, A = (int(v) for v in st[j]); r = max(bw, bh) / 2
            if A < 50 or A > .30 * h * w or 2 * r > .70 * min(h, w) or r < .0075 * M or min(bw, bh) < .78 * 2 * r or not .86 < A / (np.pi / 4 * bw * bh) < 1.12: continue
            cx, cy = x0 + bw / 2 - .5, y0 + bh / 2 - .5; d = np.hypot(xx - cx, yy - cy); fuera = (d > 1.25 * r + 1) & (d < 1.9 * r + 2); an = np.sort(y[fuera]); inn = (lb == j) & (d < r - 1); v = np.sort(y[inn])
            if len(v) < 9 or len(an) < .62 * np.pi * ((1.9 * r + 2) ** 2 - (1.25 * r + 1) ** 2): continue
            ring = cuantil(an, .8); p2, p10, p50, p90 = (cuantil(v, q) for q in (.02, .1, .5, .9))
            ok = p50 >= .55 and p90 >= .72 and cuantil(an, .9) - cuantil(an, .1) <= .11 and p10 - ring >= .10 and p50 - ring >= .22 and np.mean(v > .97) <= .55 and .012 <= p90 - p10 <= .45          # con más relieve es un letrero o un reloj
            if verb: print(f'   T={T:.2f} centro {cx/w:.3f},{cy/h:.3f} r={r/M:.4f} cielo {ring:.2f} dentro {p2:.2f} {p10:.2f} {p50:.2f} {p90:.2f}', 'sí' if ok else 'no')
            if not ok: continue
            m = s[inn][np.abs(y[inn] - p50) <= .02 + 1e-9].mean(0)
            q = dict(x=(cx + .5) / w, y=(cy + .5) / h, r=r / M, ring=ring, p2=p2, p10=p10, p50=p50, p90=p90, col=m / max(L(m), 1e-4), cielo=s[fuera].mean(0))
            o = next((k for k, o in enumerate(vistas) if np.hypot((o['x'] - q['x']) * w, (o['y'] - q['y']) * h) < max(o['r'], q['r']) * M), None)
            if o is None: vistas.append(q)
            elif q['r'] < 1.6 * vistas[o]['r']: vistas[o] = q          # se queda con el disco entero: el umbral más bajo con el que sigue siendo redondo
    return max(vistas, key=lambda o: o['r'], default=None)             # luna solo hay una

def tabla(T, c):                      # la tabla del filtro sobre una lista de colores
    T = T.reshape(25, 25, 25, 3) / 255.; q = np.clip(c, 0, 1) * 24; a = np.minimum(q.astype(int), 23); f = q - a; o = 0
    for n in range(8):
        d = [(n >> j) & 1 for j in range(3)]; w = np.prod([f[..., j] if d[j] else 1 - f[..., j] for j in range(3)], 0); o = o + w[..., None] * T[a[..., 2] + d[2], a[..., 1] + d[1], a[..., 0] + d[0]]
    return o
def curva(o, t, k):                   # dónde quedan lo oscuro, lo medio y lo claro de la luna (nunca tan oscuro como el cielo)
    low = np.maximum(t * (o['p2'] / o['p50']) ** k, o['ring'] + .25 * (o["p2"] - o["ring"])); return [np.maximum(t * (o[q] / o['p50']) ** k, low) for q in ('p10', 'p50', 'p90')]
def ajuste(o, T):                     # brillo medio (t) y contraste (k) que necesita la luna con esta tabla
    y1, y5, y9, y2, ring = o['p10'], o['p50'], o['p90'], o['p2'], o['ring']; t = y5 - .005 * np.arange(73); k = .7 + .05 * np.arange(23); t, k = np.meshgrid(t, k, indexing='ij')
    n5, cielo = (float(L(tabla(T, c[None]))[0]) for c in (o['col'] * y5, o['cielo']))
    piso = max(min(y5, n5) - .08, cielo + .72 * min(n5 - cielo, y5 - ring)); techo = max(y5 + .02, piso)         # ni más clara que en la foto ni tan apagada que se confunda con el cielo
    r = np.stack([L(tabla(T, z[..., None] * o['col'])) for z in curva(o, t, k)]); dr = r[2] - r[0]; rel = y9 - y1
    J = 3 * np.maximum(r[1] - techo, 0) + 4 * np.maximum(piso - r[1], 0) + 4 * np.maximum(.95 * rel - dr, 0) + 2 * np.maximum(dr - 1.15 * rel, 0) + 10 * np.maximum(ring + .25 * (y2 - ring) - t * (y2 / y5) ** k, 0) + .10 * (y5 - t) + .02 * np.abs(k - 1)
    i = np.unravel_index(J.argmin(), J.shape); return float(t[i]), float(k[i])
def extra(o, T):                      # los ocho números que recibe el sombreador
    if o is None or T is None: return [0.] * 8
    t, k = ajuste(o, T); return [o['x'], o['y'], o['r'], t, k, o['p50'], o['p2'], o['ring']]

if __name__ == '__main__':
    if sys.argv[1] == '--escenas':
        _, _, OUT, FO, MA = sys.argv; os.makedirs(OUT, exist_ok=True); mapa = cv2.imread(MA)[..., ::-1].astype(np.float32) / 255
        def disco(n, br, tinte, giro):   # cara visible con luz de luna llena (plana), con el mapa real
            v, u = np.mgrid[:n, :n]; X = (u + .5) / n * 2 - 1; Y = 1 - (v + .5) / n * 2; q = X * X + Y * Y; Z = np.sqrt(np.maximum(1 - q, 0)); c, s = np.cos(giro), np.sin(giro); X, Y = c * X - s * Y, s * X + c * Y
            lon = np.arctan2(X, Z); lat = np.arcsin(np.clip(Y, -1, 1)); a = cv2.remap(mapa, ((lon / (2 * np.pi) + .5) * mapa.shape[1]).astype(np.float32), ((.5 - lat / np.pi) * mapa.shape[0]).astype(np.float32), cv2.INTER_LINEAR)
            g = s2l(a.mean(-1)); g = g / np.median(g[q < .9]) * s2l(br); return g[..., None] * np.array(tinte, np.float32), np.clip((1 - np.sqrt(q)) * n / 2, 0, 1)[..., None]
        def pon(foto, x, y, r, br, tinte=(1, .98, .93), halo=.0, giro=.4):
            a = s2l(foto); H, Wd = a.shape[:2]; R_ = r * max(H, Wd); n = int(2 * R_ + 2); d, m = disco(n * 2, br, tinte, giro); d = cv2.resize(d, (n, n), interpolation=cv2.INTER_AREA); m = cv2.resize(m, (n, n), interpolation=cv2.INTER_AREA)[..., None]
            yy, xx = np.mgrid[:H, :Wd]; dd = np.hypot(xx - x * Wd, yy - y * H) / R_; a = a + halo * np.exp(-np.maximum(dd - 1, 0) * 1.6)[..., None] * np.array(tinte) * s2l(br); x0, y0 = int(x * Wd - n / 2), int(y * H - n / 2); z = a[y0:y0 + n, x0:x0 + n]; a[y0:y0 + n, x0:x0 + n] = z * (1 - m) + np.maximum(d, 0) * m + .3 * z * m
            a = np.clip(a, 0, 1); a = np.where(a <= .0031308, a * 12.92, 1.055 * np.maximum(a, 1e-9) ** (1 / 2.4) - .055); a = cv2.GaussianBlur(a.astype(np.float32), (0, 0), .8); return np.clip(a + np.random.default_rng(3).normal(0, .006, a.shape), 0, 1)
        f = lambda n: lee(f'{FO}/{n}.png'); negro = np.full((1067, 1600, 3), (.03, .035, .05), np.float32); azul = np.dstack([np.linspace(.18, .42, 1067)[:, None].repeat(1600, 1), np.linspace(.32, .55, 1067)[:, None].repeat(1600, 1), np.linspace(.55, .72, 1067)[:, None].repeat(1600, 1)]).astype(np.float32)
        E = {'lago': (f('lago'), .72, .12, .022, .80), 'lago-naranja': (f('lago'), .30, .13, .030, .74, (1.1, .90, .62)), 'venecia': (f('venecia'), .25, .10, .018, .82), 'rio': (f('rio'), .82, .08, .016, .80), 'halo': (f('lago'), .70, .14, .025, .86, (1, .98, .93), .05), 'tele': (negro, .5, .48, .19, .78), 'tele-clara': (negro, .45, .5, .12, .90), 'dia': (azul, .6, .3, .035, .80), 'pequena': (negro, .3, .3, .009, .80)}
        for n, e in E.items(): cv2.imwrite(f'{OUT}/luna-{n}.png', np.round(pon(*e) * 255).astype(np.uint8)[..., ::-1])
        sys.exit()
    for p in sys.argv[1:]:
        a = lee(p); o = busca(reduce(a), '-v' in os.environ.get('LUNA', '')); n = os.path.basename(p)
        if o is None: print(f'{n:28s} sin luna'); continue
        rel = o['p90'] - o['p10']; z = np.array([o['p10'], o['p50'], o['p90']]); mal = np.zeros((2, 2), int)
        for T in V:
            t, k = ajuste(o, T)
            for i, q in enumerate((z, np.array(curva(o, t, k)))): r = L(tabla(T, q[:, None] * o['col'])); mal[i] += [r[1] > o['p50'] + .035, r[2] - r[0] < .5 * rel]
        print(f"{n:28s} luna en {o['x']:.3f},{o['y']:.3f} r={o['r']:.4f} brillo {o['p50']:.2f} relieve {rel:.3f} cielo {o['ring']:.2f} · la aclaran {mal[0][0]}→{mal[1][0]} · le borran la mitad {mal[0][1]}→{mal[1][1]}")
