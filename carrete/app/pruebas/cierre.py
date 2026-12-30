# Resume un informe de cierre: qué hilo, y de qué biblioteca es cada paso
import json,sys
t=open(sys.argv[1]).read(); d=json.loads(t[t.index('\n'):]); I=d['usedImages']; h=next(x for x in d['threads'] if x.get('triggered')); print('CIERRE',d['exception'].get('type'),'cola',h.get('queue'))
for f in h['frames'][:14]: print('   ',I[f['imageIndex']].get('name'),f.get('symbol','?')[:110])
