# Muestras con las que la app comprueba sus colores en cada aparato (motor/muestras): una foto pequeña y cómo la deja el código ORIGINAL del
# iPhone con varias ediciones. La foto es de la NASA (dominio público). Uso: python3 muestras.py
from comparar import *
from skimage import data
D = A + '/../muestras'; os.makedirs(D, exist_ok=True); a = data.astronaut()[0:192, 128:320]; cv2.imwrite(D + '/foto.png', a[..., ::-1]); a = a.astype(np.float32) / 255
c = [dict(), dict(filterId='P5 (VSCO)'), dict(filterId='Agfa AU1', fChar=3, fWarm=2, strength=.8), dict(filterId='Fuji FP1', values=dict(exposure=.3, contrast=.25, highlights=-.3, shadows=.3, saturation=.2)),
     dict(values=dict(temp=.3, hslH1=.3, hslS5=-.5, shSat=.3, shHue=210, hiSat=.3, clarity=.4, sharpen=.4, vignette=-.4)), dict(values=dict(glow=.5, halation=.5, leak=.5)), dict(filterId='look:film:Portra 400', fGrain=0), dict(filterId='fx:dream2', fxGrain=0), dict(filterId='fx:impreso', fxGrain=0)]
for i, e in enumerate(c):
    f = e.get('filterId') or ''; r = dream(a, noise=0) if f == 'fx:dream2' else impreso(a, 'no', noise=0) if f == 'fx:impreso' else original(a, {**e, 'values': {**e.get('values', {}), 'grain': -1 if f.startswith('look:') else 0}})
    cv2.imwrite(f'{D}/{i}.png', np.round(np.clip(r, 0, 1) * 255).astype(np.uint8)[..., ::-1])
json.dump(c, open(D + '/casos.json', 'w')); print(len(c), 'muestras')
