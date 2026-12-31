from ban import *
NN='bosque horizonte rama olas estela fuji campo tokio canal laguna seattle palmeras iglesia coche muelle2 nubes verde p4 p19 p22'.split()
fs=sys.argv[1].split(','); R={f:[] for f in fs}
for n in NN:
    l=L(n,900)
    for f in fs: R[f].append(num(digital(l,600) if f=='digital' else rev(l,f,n,600)))
print('%-16s'%'','p2  p25  p50  p75  p98 |  sd    C   C95 |  a   b')
for f in fs: m=np.median(np.array(R[f]),0); print('%-16s'%f,' '.join('%5.1f'%v for v in m))
