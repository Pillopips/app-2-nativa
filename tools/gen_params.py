#!/usr/bin/env python3
"""Genera los índices de parámetros para Metal (ParamIndex.h) y Swift (ParamIndex.swift) a partir de params.json."""
import json,sys,os
root=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P=json.load(open(os.path.join(root,'nativa/Resources/params.json')))
h=['// GENERADO por tools/gen_params.py: no editar a mano','#pragma once','#define P_COUNT %d'%len(P)]
s=['// GENERADO por tools/gen_params.py: no editar a mano','enum P {','    static let count = %d'%len(P)]
for i,p in enumerate(P):
    h.append('#define P_%s %d'%(p['id'],i)); s.append('    static let %s = %d'%(p['id'],i))
s.append('}')
open(os.path.join(root,'nativa/Sources/ParamIndex.h'),'w').write('\n'.join(h)+'\n')
open(os.path.join(root,'nativa/Sources/ParamIndex.swift'),'w').write('\n'.join(s)+'\n')
print(len(P),'parámetros')

# Nudos de la curva por canal de la base HDR (medidos en 5 fotos de VSCO)
K=json.load(open(os.path.join(root,'tools/hdr_knots.json')))
kh=['// GENERADO por tools/gen_params.py: no editar a mano','#pragma once']
for n,row in zip('RGB',K): kh.append('#define HDR_KNOTS_%s %s'%(n,', '.join('%.2ff'%v for v in row)))
open(os.path.join(root,'nativa/Sources/HdrKnots.h'),'w').write('\n'.join(kh)+'\n')
