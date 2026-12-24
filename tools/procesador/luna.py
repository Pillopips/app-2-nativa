# «Luna»: la misma cuenta que Luna.swift (iPhone) y luna.rs (Android y PC), en Python, para probarla y para comparar las tres.
# Encuentra la luna (un disco claro con relieve sobre cielo liso) o la mide donde se toca (también pequeña, creciente, quemada o de día), y
# calcula dónde hay que dejarla ANTES del filtro para que salga como dice el control «Luna»: 0, sin tocar; 12, apagada y con las manchas marcadas.
#   python3 luna.py foto.png …        dice si la ve y, con los 216 filtros, cómo queda de brillo y de relieve con el control a 0, donde empieza y a 12
#   python3 luna.py --escenas CARPETA FOTOS LUNA.jpg      fabrica las escenas de prueba: el mapa real de la luna (NASA) puesto en cielos de verdad
import sys, os; RA = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0, RA + '/tools/procesador'); from looks import *
import json
R = RA + '/nativa/Resources/'; F = [f for f in json.load(open(R + 'filters.json')) if not f.get('custom')]; ID = [f['id'] for f in F]; V = np.fromfile(R + 'vslut.bin', np.uint8).reshape(-1, 25 ** 3, 3)
W = np.array([.2126, .7152, .0722]); L = lambda a: a @ W
def cuantil(v, q): v = np.sort(v); p = q * (len(v) - 1); i = int(p); return v[i] + (v[min(i + 1, len(v) - 1)] - v[i]) * (p - i)

def reduce(img, lado=768):
    H, Wd = img.shape[:2]; k = min(1, lado / max(H, Wd)); s = cv2.resize(img, (max(1, round(Wd * k)), max(1, round(H * k))), interpolation=cv2.INTER_AREA) if k < 1 else img; return np.round(np.clip(s, 0, 1) * 255).astype(np.uint8)
def busca(s8, verb=False):
    s = s8.astype(float) / 255; y = L(s); h, w = y.shape; M = max(h, w); vistas = []; yy, xx = np.mgrid[:h, :w]
    for i in range(20):
        T = .92 - .04 * i; n, lb, st, _ = cv2.connectedComponentsWithStats((y > T).astype(np.uint8), connectivity=4)
        for j in range(1, n):
            x0, y0, bw, bh, A = (int(v) for v in st[j]); r = max(bw, bh) / 2
            if A < 50 or A > .30 * h * w or 2 * r > .70 * min(h, w) or r < .0075 * M or min(bw, bh) < .78 * 2 * r or not .86 < A / (np.pi / 4 * bw * bh) < 1.12: continue
            cx, cy = x0 + bw / 2 - .5, y0 + bh / 2 - .5
            red = redonda(lb == j, cx, cy, r)
            if red < 27: continue
            d = np.hypot(xx - cx, yy - cy); fuera = (d > 1.25 * r + 1) & (d < 1.9 * r + 2); an = np.sort(y[fuera]); inn = (lb == j) & (d < r - 1); v = np.sort(y[inn])
            if len(v) < 9 or len(an) < .62 * np.pi * ((1.9 * r + 2) ** 2 - (1.25 * r + 1) ** 2): continue
            ring = cuantil(an, .8); p2, p10, p50, p90 = (cuantil(v, q) for q in (.02, .1, .5, .9))
            ok = p50 >= .55 and p90 >= .72 and cuantil(an, .9) - cuantil(an, .1) <= .11 and p10 - ring >= .10 and p50 - ring >= .22 and np.mean(v > .97) <= .55 and .012 <= p90 - p10 <= (.45 if red >= 33 else .35)          # con más relieve es un letrero o un reloj; si no es bien redonda, una cara
            if verb: print(f'   T={T:.2f} centro {cx/w:.3f},{cy/h:.3f} r={r/M:.4f} cielo {ring:.2f} dentro {p2:.2f} {p10:.2f} {p50:.2f} {p90:.2f}', 'sí' if ok else 'no')
            if not ok: continue
            m = s[inn][np.abs(y[inn] - p50) <= .02 + 1e-9].mean(0)
            q = dict(x=(cx + .5) / w, y=(cy + .5) / h, r=r / M, ring=ring, p2=p2, p10=p10, p50=p50, p90=p90, col=m / max(L(m), 1e-4), cielo=s[fuera].mean(0), halo=0.)
            o = next((k for k, o in enumerate(vistas) if np.hypot((o['x'] - q['x']) * w, (o['y'] - q['y']) * h) < max(o['r'], q['r']) * M), None)
            if o is None: vistas.append(q)
            elif q['r'] < 1.6 * vistas[o]['r']: vistas[o] = q          # se queda con el disco entero: el umbral más bajo con el que sigue siendo redondo
    return resplandor(s, y, max(vistas, key=lambda o: o['r'], default=None))             # luna solo hay una
def redonda(m, cx, cy, r):            # en cuántas de 36 direcciones llena casi hasta el borde y no pasa de él
    h, w = m.shape; n = 0
    for k in range(36):
        c, s = np.cos(k * np.pi / 18), np.sin(k * np.pi / 18); dentro = lambda q: (lambda a, b: 0 <= a < w and 0 <= b < h and bool(m[b, a]))(int(np.floor(cx + q * c + .5)), int(np.floor(cy + q * s + .5))); n += dentro(.85 * r) and not dentro(1.15 * r + 1)
    return n
def resplandor(s, y, o):              # una luna quemada lleva luz alrededor: hasta dónde llega (en radios, de más) y cómo es el cielo de detrás
    if o is None: return None
    h, w = y.shape; r = o['r'] * max(h, w); X, Y = o['x'] * w - .5, o['y'] * h - .5; R_ = 5.2 * r + 4; a0, b0 = max(0, int(X - R_)), max(0, int(Y - R_)); z = y[b0:int(Y + R_) + 2, a0:int(X + R_) + 2]; yy, xx = np.mgrid[b0:b0 + z.shape[0], a0:a0 + z.shape[1]]; d = np.hypot(xx - X, yy - Y)
    def medio(j): i = 1.25 * r + 1 + .4 * r * j; v = z[(d > i) & (d < i + .4 * r + 1)]; return cuantil(v, .5) if len(v) > 8 else None
    j, m = 0, medio(0)
    while j < 8:
        n = medio(j + 1)
        if m is None or n is None or m - n < .015: break
        m = n; j += 1
    if j == 0: return o
    f = (d > 1.25 * r + 1 + .4 * r * j) & (d < 1.9 * r + 2 + .4 * r * j)
    if f.sum() > 8: o = dict(o, halo=.4 * j, ring=min(cuantil(z[f], .8), o['ring']), cielo=s[b0:b0 + z.shape[0], a0:a0 + z.shape[1]][f].mean(0))
    return o
def circulo(x, y):                    # el círculo del borde de fuera: los dos puntos más separados (los cuernos) y el más alejado de su línea; luego se afina
    i = np.hypot(x - x.mean(), y - y.mean()).argmax()
    for _ in range(4): j = i; i = np.hypot(x - x[i], y - y[i]).argmax()
    ax, ay, bx, by = x[i], y[i], x[j], y[j]; k = np.abs((bx - ax) * (y - ay) - (by - ay) * (x - ax)).argmax(); cx, cy = x[k], y[k]; D = 2 * (ax * (by - cy) + bx * (cy - ay) + cx * (ay - by))
    if abs(D) < 1e-6: return None
    A, B, C_ = ax * ax + ay * ay, bx * bx + by * by, cx * cx + cy * cy; u = (A * (by - cy) + B * (cy - ay) + C_ * (ay - by)) / D; v = (A * (cx - bx) + B * (ax - cx) + C_ * (bx - ax)) / D; r = np.hypot(ax - u, ay - v)
    for _ in range(4):
        p = np.abs(np.hypot(x - u, y - v) - r) <= max(.07 * r, 1.)
        if p.sum() < 6: break
        X, Y = x[p] - u, y[p] - v; z = X * X + Y * Y; mx, my, mz = X.mean(), Y.mean(), z.mean(); X, Y, z = X - mx, Y - my, z - mz; sxx, syy, sxy, sxz, syz = (X * X).sum(), (Y * Y).sum(), (X * Y).sum(), (X * z).sum(), (Y * z).sum(); d = sxx * syy - sxy * sxy
        if d <= 1e-6 * sxx * syy: break
        a, b = (sxz * syy - syz * sxy) / (2 * d), (syz * sxx - sxz * sxy) / (2 * d); r = np.sqrt(max(a * a + b * b + mz - 2 * (a * mx + b * my), 0)); u, v = u + a, v + b
    return u, v, r + .5
def toca(s8, tx, ty, verb=False):     # la luna que hay donde se toca (tx, ty en fracción de la foto), en la foto reducida a 2048 px
    s = s8.astype(float) / 255; y = L(s); h, w = y.shape; M = max(h, w); px, py = tx * w, ty * h; mejor = None
    for S in (.07, .18, .45):         # tres ventanas: lunas pequeñas, medianas y grandes; se queda con la más grande que salga
        a0, a1, b0, b1 = max(0, int(px - S * M)), min(w - 1, int(px + S * M)), max(0, int(py - S * M)), min(h - 1, int(py + S * M)); z = y[b0:b1 + 1, a0:a1 + 1]; H, W_ = z.shape; cielo = cuantil(z.ravel(), .5)
        yy, xx = np.mgrid[b0:b1 + 1, a0:a1 + 1]; cerca = np.where(np.hypot(xx + .5 - px, yy + .5 - py) < .04 * M, z, -1); i = np.unravel_index(cerca.argmax(), z.shape); pico = z[i]          # lo más claro junto al dedo
        if pico - cielo < .06: continue
        for f in (.25, .35, .45, .55, .65, .75):
            m = cv2.connectedComponents((z > cielo + f * (pico - cielo)).astype(np.uint8), connectivity=4)[1]; m = m == m[i]; A = int(m.sum()); vy, vx = np.nonzero(m)
            if A < 12 or (vx.min() == 0 and a0 > 0) or (vy.min() == 0 and b0 > 0) or (vx.max() == W_ - 1 and a1 < w - 1) or (vy.max() == H - 1 and b1 < h - 1): continue      # se sale de la ventana
            q = np.pad(m, 1); ey, ex = (v.astype(float) for v in np.nonzero(m & ~(q[:-2, 1:-1] & q[2:, 1:-1] & q[1:-1, :-2] & q[1:-1, 2:]))); c = circulo(ex, ey)
            if c is None or not 2 <= c[2] <= .35 * M: continue
            cx, cy, r = c; tol = max(.07 * r, 1.); d = np.hypot(ex - cx, ey - cy); an = np.floor((np.arctan2(ey - cy, ex - cx) / (2 * np.pi) + .5) * 36).astype(int) % 36; arco = len(set(an[np.abs(d - r + .5) <= tol])); fuera = np.mean(d > r + tol)
            if verb: print(f'   ventana {S} f={f} r={r:.1f} arco {arco}/36 fuera {fuera:.2f} lleno {A / (np.pi * r * r):.2f}')
            if arco < 14 or A < .05 * np.pi * r * r or fuera > .04: continue           # una luna, en cualquier fase, tiene al menos medio borde redondo
            X, Y = cx + a0, cy + b0; Yg, Xg = np.mgrid[:h, :w]; D = np.hypot(Xg - X, Yg - Y); g = (D > 1.25 * r + 1) & (D < 1.9 * r + 2); inn = m & (D[b0:b1 + 1, a0:a1 + 1] < max(r - 1, .75 * r)); v = z[inn]
            if len(v) < 5 or g.sum() < 8: continue
            ring = cuantil(y[g], .8); p2, p10, p50, p90 = (max(cuantil(v, q), ring + .02) for q in (.02, .1, .5, .9))
            if p50 - ring < .05: continue
            c = s[b0:b1 + 1, a0:a1 + 1][inn & (np.abs(z - p50) <= .02 + 1e-9)]; c = c.mean(0) if len(c) else np.ones(3); o = dict(x=(X + .5) / w, y=(Y + .5) / h, r=r / M, ring=ring, p2=p2, p10=p10, p50=p50, p90=p90, col=c / max(L(c), 1e-4), cielo=s[g].mean(0), halo=0.)
            if mejor is None or o['r'] > 1.02 * mejor['r']: mejor = o
            break
    return resplandor(s, y, mejor)

def tabla(T, c):                      # la tabla del filtro sobre una lista de colores
    T = T.reshape(25, 25, 25, 3) / 255.; q = np.clip(c, 0, 1) * 24; a = np.minimum(q.astype(int), 23); f = q - a; o = 0
    for n in range(8):
        d = [(n >> j) & 1 for j in range(3)]; w = np.prod([f[..., j] if d[j] else 1 - f[..., j] for j in range(3)], 0); o = o + w[..., None] * T[a[..., 2] + d[2], a[..., 1] + d[1], a[..., 0] + d[0]]
    return o
SUELO, EMPIEZA = .18, 8               # lo más oscuro de la luna nunca llega al cielo (LUNA_FLOOR en Develop.metal) · por dónde empieza el control
def sale(T, I): return lambda c: L(np.clip(c, 0, 1)) if T is None else L(np.clip(c, 0, 1) * (1 - I) + I * tabla(T, c))          # brillo que da el filtro, con su intensidad
def curva(o, t, k):                   # dónde quedan lo oscuro, lo medio y lo claro de la luna (nunca tan oscuro como el cielo)
    low = np.maximum(t * (o['p2'] / o['p50']) ** k, o['ring'] + SUELO * (o["p2"] - o["ring"])); return [np.maximum(t * (o[q] / o['p50']) ** k, low) for q in ('p10', 'p50', 'p90')]
def ajuste(o, T, I=1.):               # brillo medio (t) y contraste (k) que necesita la luna para que con este filtro quede como dice el control a 12
    F = sale(T, I); y5, y2, ring = o['p50'], o['p2'], o['ring']; n5, cielo = (float(F(c[None])[0]) for c in (o['col'] * y5, o['cielo'])); hueco = max(n5 - cielo, 0)
    meta = min(n5, max(.38, cielo + .32 * hueco)); rel = min(2.2 * (o['p90'] - o['p10']), 1.6 * max(meta - cielo, 0), .75 * meta); fondo = ring + SUELO * (y2 - ring)
    t = y5 - .01 * np.arange(76); k = .7 + .1 * np.arange(36); t, k = np.meshgrid(t[t > ring + .1 * (y5 - ring)], k, indexing='ij'); r = np.stack([F(np.minimum(z, 1)[..., None] * o['col']) for z in curva(o, t, k)])
    J = 3 * np.abs(r[1] - meta) + 2 * np.abs(r[2] - r[0] - rel) + 2 * np.maximum(fondo - t * (y2 / y5) ** k, 0) + .004 * np.abs(k - 1); i = np.unravel_index(J.argmin(), J.shape); return float(t[i]), float(k[i]), n5, float(r[1][i])
def extra(o, T, s=EMPIEZA, I=1.):     # los números que recibe el sombreador con el control en s (0 a 12)
    if o is None or s <= 0: return [0.] * 12
    s = min(s / 12, 1); F = sale(T, I); t, k, de, a = ajuste(o, T, I); y5 = o['p50']; u0, u1 = 0., 1.; meta = de + (a - de) * s
    for _ in range(16):               # el brillo de la luna baja a paso constante con el control, dé lo que dé la tabla
        u = (u0 + u1) / 2; u0, u1 = (u, u1) if float(F(o['col'][None] * (y5 + (t - y5) * u))[0]) > meta else (u0, u)
    u = (u0 + u1) / 2; c = o['cielo'] / max(L(o['cielo']), 1e-3); return [o['x'], o['y'], o['r'], y5 + (t - y5) * u, 1 + (k - 1) * s, y5, o['p2'], o['ring'], o['halo'], min(1.5 * s, 1), min(c[0], 3), min(c[2], 3)]

if __name__ == '__main__':
    if sys.argv[1] == '--escenas':
        _, _, OUT, FO, MA = sys.argv; os.makedirs(OUT, exist_ok=True); mapa = cv2.resize(cv2.imread(MA), (4096, 2048), interpolation=cv2.INTER_AREA)[..., ::-1].astype(np.float32) / 255
        def disco(n, br, tinte, giro, fase):   # cara visible con el mapa real; fase = ángulo del sol (0, llena; 90, cuarto; 125, creciente)
            v, u = np.mgrid[:n, :n]; X = (u + .5) / n * 2 - 1; Y = 1 - (v + .5) / n * 2; q = X * X + Y * Y; Z = np.sqrt(np.maximum(1 - q, 0)); e = X * np.sin(np.radians(fase)) + Z * np.cos(np.radians(fase)); luz = 1 if fase == 0 else np.clip(e * 3.2, 0, 1) ** .8 * (.55 + .45 * np.clip(e, 0, 1)); c, s = np.cos(giro), np.sin(giro); X, Y = c * X - s * Y, s * X + c * Y
            lon = np.arctan2(X, Z); lat = np.arcsin(np.clip(Y, -1, 1)); a = cv2.remap(mapa, ((lon / (2 * np.pi) + .5) * mapa.shape[1]).astype(np.float32), ((.5 - lat / np.pi) * mapa.shape[0]).astype(np.float32), cv2.INTER_LINEAR)
            g = s2l(a.mean(-1)); g = g / np.median(g[q < .9]) * s2l(br); return (g * luz)[..., None] * np.array(tinte, np.float32), np.clip((1 - np.sqrt(q)) * n / 2, 0, 1)[..., None]
        def pon(foto, x, y, r, br, tinte=(1, .98, .93), halo=.0, giro=.4, fase=0, noche=.3, des=.8):
            a = s2l(foto).copy(); H, Wd = a.shape[:2]; R_ = r * max(H, Wd); n = int(2 * R_ + 2); d, m = disco(n * max(2, int(np.ceil(200 / n))), br, tinte, giro, fase); d = cv2.resize(d, (n, n), interpolation=cv2.INTER_AREA); m = cv2.resize(m, (n, n), interpolation=cv2.INTER_AREA)[..., None]
            yy, xx = np.mgrid[:H, :Wd]; dd = np.hypot(xx - x * Wd, yy - y * H) / R_; a = a + halo * np.exp(-np.maximum(dd - 1, 0) * 1.6)[..., None] * np.array(tinte) * s2l(min(br, 1)); x0, y0 = int(x * Wd - n / 2), int(y * H - n / 2); z = a[y0:y0 + n, x0:x0 + n].copy(); a[y0:y0 + n, x0:x0 + n] = z * (1 - m) + (np.maximum(d, 0) + z * (1 if fase else noche)) * m
            a = np.clip(cv2.GaussianBlur(a.astype(np.float32), (0, 0), des), 0, 1); a = np.where(a <= .0031308, a * 12.92, 1.055 * np.maximum(a, 1e-9) ** (1 / 2.4) - .055); return np.clip(a + np.random.default_rng(3).normal(0, .006, a.shape), 0, 1)
        f = lambda n: lee(f'{FO}/{n}.png'); g = lambda a, b: np.linspace(a, b, 1067)[:, None].repeat(1600, 1); negro = np.full((1067, 1600, 3), (.03, .035, .05), np.float32); azul = np.dstack([g(.18, .42), g(.32, .55), g(.55, .72)]).astype(np.float32); claro = np.dstack([g(.42, .62), g(.58, .72), g(.80, .86)]).astype(np.float32); D = dict
        E = {'lago': (f('lago'), D(x=.72, y=.12, r=.022, br=.80)), 'naranja': (f('lago'), D(x=.30, y=.13, r=.030, br=.74, tinte=(1.1, .90, .62))), 'venecia': (f('venecia'), D(x=.25, y=.10, r=.018, br=.82)), 'halo': (f('lago'), D(x=.70, y=.14, r=.025, br=.86, halo=.05)), 'tele': (negro, D(x=.5, y=.48, r=.19, br=.78)), 'teleclara': (negro, D(x=.45, y=.5, r=.12, br=.90)), 'dia': (azul, D(x=.6, y=.3, r=.035, br=.80)),
             '1x': (f('rio'), D(x=.70, y=.07, r=.0036, br=.92, halo=.02, des=.9)), '1xquemada': (f('lago'), D(x=.6, y=.2, r=.006, br=1.6, halo=.25, des=1.2)), 'quemada': (f('lago'), D(x=.6, y=.2, r=.02, br=1.5, halo=.16, des=1.5)), 'creciente': (f('lago'), D(x=.4, y=.15, r=.03, br=.95, fase=125, giro=.2)), 'cuarto': (negro, D(x=.4, y=.4, r=.10, br=.9, fase=85)), 'gibosa': (azul, D(x=.5, y=.4, r=.05, br=.82, fase=45)), 'diapalida': (claro, D(x=.5, y=.35, r=.03, br=.80, noche=.8)), 'diacreciente': (claro, D(x=.5, y=.35, r=.03, br=.86, fase=110))}
        for n, (b, k) in E.items(): cv2.imwrite(f'{OUT}/{n}.png', np.round(pon(b, **k) * 255).astype(np.uint8)[..., ::-1])
        json.dump({n: [k['x'], k['y'], k['r']] for n, (b, k) in E.items()}, open(f'{OUT}/donde.json', 'w')); sys.exit()
    for p in sys.argv[1:]:                # si no la ve sola y es una escena, se «toca» donde está
        a = lee(p); o = busca(reduce(a), '-v' in os.environ.get('LUNA', '')); n = os.path.basename(p)[:-4]; c = 'sola'; dj = os.path.dirname(p) + '/donde.json'
        if o is None and os.path.exists(dj) and n in (w := json.load(open(dj))): o = toca(reduce(a, 2048), *w[n][:2]); c = 'tocada'
        if o is None: print(f'{n:14s} sin luna'); continue
        z = np.array([o['p10'], o['p50'], o['p90']]); Q = {}
        for s in (0, EMPIEZA, 12):
            r = []
            for T in V:
                if s: _, _, _, t, k, *_ = extra(o, T, s); q = np.array(curva(o, t, k))
                else: q = z
                v = L(tabla(T, np.minimum(q, 1)[:, None] * o['col'])); r.append((v[1], v[2] - v[0]))
            Q[s] = np.array(r)
        print(f"{n:14s} {c:6s} {o['x']:.3f},{o['y']:.3f} r={o['r']:.4f} brillo {o['p50']:.2f} relieve {z[2] - z[0]:.2f} cielo {o['ring']:.2f} halo {o['halo']:.1f} · con los filtros, control a " + ' · '.join(f"{s}: brillo {np.median(q[:, 0]):.2f} (más clara que la foto en {(q[:, 0] > z[1] + .02).sum()}), relieve {np.median(q[:, 1]):.2f}" for s, q in Q.items()))
