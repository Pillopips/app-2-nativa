# Pasa las dos redes que buscan al sujeto (U²-Net, de Xuebin Qin y otros, licencia Apache 2.0; los .onnx son los que publica rembg en GitHub) a un
# archivo pequeño que el motor ejecuta en la gráfica (src/red.rs): los pesos en 8 bits con una escala por canal de salida (la grande sale igual; la
# pequeña no lo aguanta y va en 16 bits).
#   python3 prepara.py u2net_human_seg.onnx personas.bin 8 ; python3 prepara.py u2netp.onnx objetos.bin 16        (pip install onnx onnxruntime)
# Formato: «E2RED1\0\0», largo del JSON, JSON con los pasos, escalas y sesgos (f32) y pesos (i8 o f16). Todo va en grupos de 4 canales.
import sys, json, struct, numpy as np, onnx, onnxruntime as rt, os, tempfile
from onnx import numpy_helper as nh, helper
B16 = sys.argv[3] == '16'; o = rt.SessionOptions(); o.graph_optimization_level = rt.GraphOptimizationLevel.ORT_ENABLE_BASIC; t = tempfile.mktemp('.onnx'); o.optimized_model_filepath = t
rt.InferenceSession(sys.argv[1], o, providers=['CPUExecutionProvider']); g = onnx.shape_inference.infer_shapes(onnx.load(t)).graph; os.remove(t)
ini = {i.name: nh.to_array(i) for i in g.initializer}; quien = {n.output[0]: n for n in g.node}; usos = {}
for n in g.node:
    for i in n.input: usos.setdefault(i, []).append(n)
forma = {g.input[0].name: (3, 320, 320)}; ops = []; esc = []; pes = []; ne = np_ = 0; alias = {}
up4 = lambda c: (c + 3) // 4; nombre = lambda x: alias.get(x, x)
sal = g.output[0].name; fin = quien[quien[sal].input[0]]; assert fin.op_type == 'Conv'; lados = list(quien[fin.input[0]].input)      # la última capa (suma de 6 mapas) la hace el procesador
for n in g.node:
    if n is fin: break
    a = {x.name: helper.get_attribute_value(x) for x in n.attribute}; s = n.output[0]
    if n.op_type == 'Concat': alias[s] = [nombre(i) for i in n.input]; continue
    if n.op_type == 'Relu': ops[-1]['relu'] = 1; assert ops[-1]['s'] == n.input[0] and len(usos[n.input[0]]) == 1; ops[-1]['s'] = s; forma[s] = forma[n.input[0]]; continue
    e = nombre(n.input[0]); e = e if isinstance(e, list) else [e]; f = forma[e[0]]
    if n.op_type == 'Conv':
        w, b = ini[n.input[1]], ini[n.input[2]]; co, ci = w.shape[:2]; k = w.shape[2]; assert k == 3 and len(e) <= 2 and (len(e) == 1 or all(forma[x][0] % 4 == 0 for x in e)); G, I = up4(co), up4(ci); q = np.zeros((G * 4, I * 4, 9), np.float32); q[:co, :ci] = w.reshape(co, ci, 9)
        m = np.maximum(np.abs(q).max((1, 2)), 1e-9); z = (q / m[:, None, None]).astype(np.float16) if B16 else np.clip(np.round(q / m[:, None, None] * 127), -127, 127).astype(np.int8)
        z = z.reshape(G, 4, I, 4, 9).transpose(0, 4, 2, 3, 1); bb = np.zeros(G * 4, np.float32); bb[:co] = b                                     # [salida][toma][entrada][canal de entrada][canal de salida]
        ops.append(dict(op='conv', e=e, s=s, d=a['dilations'][0], relu=0, esc=ne, pes=np_)); esc.append(np.stack([m.reshape(G, 4), bb.reshape(G, 4)], 1).astype(np.float32)); pes.append(z); ne += G * 2; np_ += z.nbytes // 16; forma[s] = (co, *f[1:])
    elif n.op_type == 'MaxPool': ops.append(dict(op='max', e=e, s=s)); forma[s] = (f[0], (f[1] + 1) // 2, (f[2] + 1) // 2)
    elif n.op_type == 'Resize':
        v = {x.name: x for x in g.value_info}.get(s); d = [q.dim_value for q in v.type.tensor_type.shape.dim] if v else []
        if s in lados: ops.append(None); alias[s] = e[0]; ops.pop(); continue
        ops.append(dict(op='sube', e=e, s=s)); forma[s] = (f[0], d[2], d[3])
    elif n.op_type == 'Add': i2 = nombre(n.input[1]); ops.append(dict(op='suma', e=[e[0], i2], s=s)); forma[s] = f
    elif n.op_type == 'Sigmoid': continue
    else: raise SystemExit(n.op_type)
lados = [nombre(x) for x in lados]
# reparto de memoria: cada resultado reutiliza un hueco que ya nadie necesita
ult = {}
for i, p in enumerate(ops):
    for x in p['e']: ult[x] = i
for x in lados: ult[x] = 10 ** 9
tam = lambda x: up4(forma[x][0]) * forma[x][1] * forma[x][2]; hueco = {}; cap = []; libre = []
def coge(x):
    c = [h for h in libre if cap[h] == tam(x)]
    if c: libre.remove(c[0]); hueco[x] = c[0]
    else: hueco[x] = len(cap); cap.append(tam(x))
coge(g.input[0].name)
for i, p in enumerate(ops):
    coge(p['s'])
    for x in set(p['e']):
        if ult[x] == i: libre.append(hueco[x])
T = lambda x: [hueco[x], *(up4(forma[x][0]), *forma[x][1:])]
j = dict(bits=16 if B16 else 8, huecos=cap, entrada=T(g.input[0].name), pasos=[[p['op'], [T(x) for x in p['e']], T(p['s']), p.get('d', 1), p.get('relu', 0), p.get('esc', 0), p.get('pes', 0)] for p in ops], lados=[T(x) for x in lados], pesos_lados=ini[fin.input[1]].ravel().tolist(), sesgo=float(ini[fin.input[2]][0]), escalas=ne)
J = json.dumps(j, separators=(',', ':')).encode(); J += b' ' * (-len(J) % 16); open(sys.argv[2], 'wb').write(b'E2RED1\0\0' + struct.pack('<II', len(J), 0) + J + np.concatenate([x.reshape(-1, 4) for x in esc]).tobytes() + np.concatenate([x.ravel() for x in pes]).tobytes())
print(len(ops), 'pasos ·', round(os.path.getsize(sys.argv[2]) / 1e6, 1), 'MB ·', round(sum(cap) * 8 / 1e6), 'MB de gráfica')
