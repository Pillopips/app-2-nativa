# Compara sujeto nítido, Silueta y los Impreso con cielo pintado con el código ORIGINAL del iPhone, dándole a los dos la misma máscara de persona.
#   (antes: ../../tools/procesador/build.py, cielo/compilar.sh y cargo build --release)      python3 sujeto.py foto.png …     (fotos de menos de 1024 px)
from comparar import *
def mascara(foto, a):      # la que usa el motor
    x = cv2.resize(a, (320, 320), interpolation=cv2.INTER_AREA).astype(np.float32); x.tofile('/tmp/s.in'); subprocess.run([A + '/../target/release/editor2-prueba', '/tmp/s.in', '--red', '/tmp/s.out', 'personas'], check=True, capture_output=True)
    return cv2.resize(np.fromfile('/tmp/s.out', np.float32).reshape(320, 320), a.shape[1::-1], interpolation=cv2.INTER_LINEAR)
if __name__ == '__main__':
    peor = []
    for foto in sys.argv[1:]:
        a = lee(foto); m = afina(a, mascara(foto, a)); print(os.path.basename(foto)); o = []
        for n, e, f in [('Dream 2 sujeto', dict(filterId='fx:dream2-sujeto', fxSharp=1), lambda: dream(a, noise=0, mask=m, sharp=1)), ('Dream 2 silueta', dict(filterId='fx:dream2', fxSil=1), lambda: dream(a, noise=0, mask=m, sil=1)), ('Impreso', dict(filterId='fx:impreso', fxSharp=1), lambda: impreso(a, 'no', noise=0, mask=m)),
                        ('Impreso rosa', dict(filterId='fx:impreso-rosa', fxSharp=1), lambda: impreso(a, 'rosa', noise=0, mask=m)), ('Impreso arcoíris', dict(filterId='fx:impreso-arcoiris', fxSharp=1, fxPal=1), lambda: impreso(a, 'arco', noise=0, mask=m, pal=1))]:
            x, y = f(), nuestro(foto, {**e, 'fxGrain': 0}); mide(n, x, y, peor); o += [np.vstack([x, y])]
        guarda('/tmp/sujeto-' + os.path.basename(foto).replace('.png', '.jpg'), o, 700)
    print('peor media:', *max(peor))
