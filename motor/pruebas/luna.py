# Compara la cuenta de la luna de Android y PC (luna.rs) con la de referencia (tools/procesador/luna.py, que da lo mismo que Luna.swift), con la
# misma foto en pequeño: dónde está, cómo es y los números que recibe el sombreador con varios valores, filtros e intensidades.
#   cargo build --release ; python3 luna.py escenas/*.png fotos/*.png      (las escenas salen de tools/procesador/luna.py --escenas)
import os, sys, json, subprocess
A = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.normpath(A + '/../..'); sys.path[0] = RAIZ + '/tools/procesador'
from luna import *
K = [(8, i, 1.) for i in range(0, len(ID), 9)] + [(s, i, m) for s in (3, 12) for i in (0, 40, 150) for m in (1., .4)] + [(8, None, 1.)] + [(f'{s}/{t}/{g}', i, 1.) for t, g in ((-6, 0), (-2.5, 3), (3, 0), (6, 12), (0, 6), (0, 9.5)) for s, i in ((8, 0), (12, 150), (0, 40))]; malas = 0; peor = [0., 0.]
for p in sys.argv[1:]:
    a = lee(p); n = os.path.basename(p)[:-4]; dj = os.path.dirname(os.path.abspath(p)) + '/donde.json'; w = json.load(open(dj)).get(n) if os.path.exists(dj) else None
    for modo, lado, t in [('sola', 768, (-1, -1))] + ([('tocada', 2048, w[:2])] if w else [('en el centro', 2048, (.5, .5))]):
        s8 = reduce(a, lado); h, wd = s8.shape[:2]; f = f'/tmp/luna-{os.getpid()}.rgba'; np.dstack([s8, np.full((h, wd), 255, np.uint8)]).tofile(f); o = busca(s8) if t[0] < 0 else toca(s8, *t)
        r = subprocess.run([A + '/../target/release/editor2-prueba', '--luna', str(wd), str(h), f, str(t[0]), str(t[1])] + [str(x) for s, i, m in K for x in (s, '-' if i is None else ID[i], m)], capture_output=True, text=True).stdout.split('\n')[2:]
        r = [x for x in r if x]; hay = r and not r[0].startswith('sin luna')
        if bool(hay) != (o is not None): print(f'{n:14s} {modo:13s} DISTINTO: aquí', r[:1], 'y allí', o and (round(o['x'], 3), round(o['y'], 3), round(o['r'], 4))); malas += 1; continue
        if not hay: print(f'{n:14s} {modo:13s} sin luna en los dos'); continue
        q = r[0].split(); d1 = max(abs(float(x) - o[k]) for x, k in zip(q, ('x', 'y', 'r', 'ring', 'p2', 'p10', 'p50', 'p90', 'halo'))); d2 = max(max(abs(float(x) - y) for x, y in zip(l.split(), extra(o, None if i is None else V[i], *((float(str(s).split('/')[0]), m) if '/' not in str(s) else (lambda q: (q[0], m, q[1], q[2]))([float(v) for v in s.split('/')]))))) for l, (s, i, m) in zip(r[1:], K)); assert len(r) == len(K) + 1
        peor = [max(peor[0], d1), max(peor[1], d2)]; malas += d1 > .004 or d2 > .02; print(f'{n:14s} {modo:13s} x {float(q[0]):.3f} y {float(q[1]):.3f} r {float(q[2]):.4f} halo {float(q[8]):.1f}   diferencia: medida {d1:.5f}, números {d2:.5f}   {q[9]} ms')
print('peor medida %.5f, peor número %.5f, distintas %d' % (*peor, malas))
