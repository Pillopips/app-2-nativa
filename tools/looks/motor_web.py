# Pasa una foto por el editor web (los mismos cálculos que el revelado de la app) sin abrir ventana: para comparar recetas de looks.json.
# uso: python3 motor_web.py foto.png carpeta   (con Playwright y Chromium)
import sys, json, base64, os
from playwright.sync_api import sync_playwright
AQUI=os.path.dirname(os.path.abspath(__file__)); HTML='file://'+os.path.normpath(AQUI+'/../../web/editor-fotos-hdr.html')
def corre(trabajos, ancho=900):
    """trabajos: [(ruta_foto, {nombre: receta o None}, carpeta_salida)]"""
    with sync_playwright() as p:
        b=p.chromium.launch(args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--allow-file-access-from-files'])
        pg=b.new_page(viewport={'width':1200,'height':900}); errs=[]
        pg.on('pageerror',lambda e:errs.append(str(e)[:200]))
        pg.goto(HTML,wait_until='load',timeout=180000); pg.wait_for_timeout(1500)
        for foto,recs,out in trabajos:
            os.makedirs(out,exist_ok=True); d=base64.b64encode(open(foto,'rb').read()).decode()
            pg.evaluate("""async d=>{const r=await fetch('data:image/png;base64,'+d);const bl=await r.blob();const f=new File([bl],'prueba.png',{type:'image/png'});await loadFileCore(f);}""",d)
            pg.wait_for_timeout(400)
            for n,rec in recs.items():
                r=pg.evaluate("""async ([n,rec])=>{ active = rec? {name:n,data:rec}: null; strength=1; lookLayers(); renderFull();
                    const u=cv.toDataURL('image/png'); return [cv.width,cv.height,u.split(',')[1]]; }""",[n,rec])
                open(f'{out}/{n}.png','wb').write(base64.b64decode(r[2]))
            print(foto.split('/')[-1],r[0],r[1],errs[:2])
        b.close()
if __name__=='__main__':
    L=json.load(open(AQUI+'/../../nativa/Resources/looks.json')); rec={o['name']:o['d'] for k in L for o in L[k]}
    corre([(sys.argv[1],{'Foto':None,**{n:rec[n] for n in rec if n.endswith(' 2') or n in ('Flash','Flash sucio','Flash noche')}},sys.argv[2])])
