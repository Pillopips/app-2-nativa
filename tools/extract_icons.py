#!/usr/bin/env python3
"""Extrae los iconos SVG (<symbol>) del editor web a Resources/icons.json: trazados absolutos (M, L, C, Z) en una caja de 24×24.
Uso: python3 extract_icons.py editor.html salida.json"""
import json, math, re, sys

def num_tokens(s):
    return re.findall(r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?', s)

def arc_to_cubic(x1, y1, rx, ry, phi, fa, fs, x2, y2):
    if rx == 0 or ry == 0: return [('L', x2, y2)]
    phi = math.radians(phi); c, s = math.cos(phi), math.sin(phi)
    dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
    x1p, y1p = c * dx + s * dy, -s * dx + c * dy
    rx, ry = abs(rx), abs(ry)
    lam = x1p**2 / rx**2 + y1p**2 / ry**2
    if lam > 1: rx *= math.sqrt(lam); ry *= math.sqrt(lam)
    num = rx*rx*ry*ry - rx*rx*y1p*y1p - ry*ry*x1p*x1p
    den = rx*rx*y1p*y1p + ry*ry*x1p*x1p
    co = math.sqrt(max(0, num / den)) if den else 0
    if fa == fs: co = -co
    cxp, cyp = co * rx * y1p / ry, -co * ry * x1p / rx
    cx, cy = c * cxp - s * cyp + (x1 + x2) / 2, s * cxp + c * cyp + (y1 + y2) / 2
    def ang(ux, uy, vx, vy):
        a = math.atan2(ux * vy - uy * vx, ux * vx + uy * vy); return a
    t1 = ang(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
    dt = ang((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry)
    if not fs and dt > 0: dt -= 2 * math.pi
    elif fs and dt < 0: dt += 2 * math.pi
    n = max(1, int(math.ceil(abs(dt) / (math.pi / 2) - 1e-9)))
    out = []; d = dt / n
    k = 4 / 3 * math.tan(d / 4)
    for i in range(n):
        a1, a2 = t1 + i * d, t1 + (i + 1) * d
        e1x, e1y = math.cos(a1), math.sin(a1); e2x, e2y = math.cos(a2), math.sin(a2)
        p = [(e1x - k * e1y, e1y + k * e1x), (e2x + k * e2y, e2y - k * e2x), (e2x, e2y)]
        pts = []
        for (ux, uy) in p:
            X, Y = ux * rx, uy * ry
            pts += [c * X - s * Y + cx, s * X + c * Y + cy]
        out.append(('C', *pts))
    return out

def parse_path(d):
    t = num_tokens(d); i = 0; cmd = None; x = y = sx = sy = 0; lc = None; lq = None; ops = []
    def nxt():
        nonlocal i; v = float(t[i]); i += 1; return v
    while i < len(t):
        if re.match(r'[A-Za-z]', t[i]): cmd = t[i]; i += 1
        elif cmd is None: break
        C = cmd.upper(); rel = cmd.islower()
        if C == 'Z':
            ops.append(('Z',)); x, y = sx, sy; lc = lq = None
            continue
        if C == 'M':
            nx, ny = nxt(), nxt()
            if rel: nx += x; ny += y
            x, y = sx, sy = nx, ny; ops.append(('M', x, y)); cmd = 'l' if rel else 'L'; lc = lq = None
        elif C == 'L':
            nx, ny = nxt(), nxt()
            if rel: nx += x; ny += y
            x, y = nx, ny; ops.append(('L', x, y)); lc = lq = None
        elif C == 'H':
            nx = nxt(); x = nx + x if rel else nx; ops.append(('L', x, y)); lc = lq = None
        elif C == 'V':
            ny = nxt(); y = ny + y if rel else ny; ops.append(('L', x, y)); lc = lq = None
        elif C in 'CS':
            if C == 'C':
                x1, y1 = nxt(), nxt()
                if rel: x1 += x; y1 += y
            else:
                x1, y1 = (2 * x - lc[0], 2 * y - lc[1]) if lc else (x, y)
            x2, y2, nx, ny = nxt(), nxt(), nxt(), nxt()
            if rel: x2 += x; y2 += y; nx += x; ny += y
            ops.append(('C', x1, y1, x2, y2, nx, ny)); lc = (x2, y2); lq = None; x, y = nx, ny
        elif C in 'QT':
            if C == 'Q':
                qx, qy = nxt(), nxt()
                if rel: qx += x; qy += y
            else:
                qx, qy = (2 * x - lq[0], 2 * y - lq[1]) if lq else (x, y)
            nx, ny = nxt(), nxt()
            if rel: nx += x; ny += y
            ops.append(('C', x + 2/3 * (qx - x), y + 2/3 * (qy - y), nx + 2/3 * (qx - nx), ny + 2/3 * (qy - ny), nx, ny))
            lq = (qx, qy); lc = None; x, y = nx, ny
        elif C == 'A':
            rx, ry, ph, fa, fs, nx, ny = nxt(), nxt(), nxt(), nxt(), nxt(), nxt(), nxt()
            if rel: nx += x; ny += y
            ops += arc_to_cubic(x, y, rx, ry, ph, int(fa), int(fs), nx, ny); x, y = nx, ny; lc = lq = None
    return ops

def circle(cx, cy, r): return parse_path(f'M{cx+r} {cy}A{r} {r} 0 1 1 {cx-r} {cy}A{r} {r} 0 1 1 {cx+r} {cy}Z')

def rect(x, y, w, h, rx):
    if rx <= 0: return parse_path(f'M{x} {y}h{w}v{h}h{-w}z')
    rx = min(rx, w / 2, h / 2)
    return parse_path(f'M{x+rx} {y}h{w-2*rx}a{rx} {rx} 0 0 1 {rx} {rx}v{h-2*rx}a{rx} {rx} 0 0 1 {-rx} {rx}h{-(w-2*rx)}'
                      f'a{rx} {rx} 0 0 1 {-rx} {-rx}v{-(h-2*rx)}a{rx} {rx} 0 0 1 {rx} {-rx}z')

def attrs(s): return dict(re.findall(r'([\w-]+)="([^"]*)"', s))

def flat(ops):
    o = []
    for op in ops:
        o.append({'M': 0, 'L': 1, 'C': 2, 'Z': 3}[op[0]]); o += [round(v, 3) for v in op[1:]]
    return o

html = open(sys.argv[1], encoding='utf-8').read()
icons = {}
for name, body in re.findall(r'<symbol id="([^"]+)"[^>]*>(.*?)</symbol>', html, re.S):
    parts = []; stack = [{}]
    for m in re.finditer(r'<(/?)(\w+)([^>]*?)(/?)>', body):
        close, tag, a, selfc = m.groups(); a = attrs(a)
        if tag == 'g':
            if close: stack.pop()
            else: stack.append({**stack[-1], **a})
            continue
        st = {**stack[-1], **a}
        if tag == 'path': ops = parse_path(st['d'])
        elif tag == 'circle': ops = circle(float(st['cx']), float(st['cy']), float(st['r']))
        elif tag == 'rect': ops = rect(float(st.get('x', 0)), float(st.get('y', 0)), float(st['width']), float(st['height']), float(st.get('rx', 0)))
        else: continue
        fill = st.get('fill', 'none') not in ('none', '')
        stroke = st.get('stroke', 'currentColor') != 'none'
        dash = [float(v) for v in re.findall(r'[\d.]+', st.get('stroke-dasharray', ''))]
        parts.append({'o': flat(ops), 'f': fill, 's': stroke, 'a': float(st.get('opacity', 1)), 'd': dash})
    icons[name] = parts
json.dump(icons, open(sys.argv[2], 'w'), separators=(',', ':'))
print(len(icons), 'iconos')
