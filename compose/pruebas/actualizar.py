# Hace de GitHub para actualizar.ps1: sirve el instalador de «la siguiente versión», y también descargas estropeadas.
#   python actualizar.py instalador.exe versión puerto
import hashlib, http.server, json, sys, time
b = open(sys.argv[1], "rb").read(); v = sys.argv[2]; h = hashlib.sha256(b).hexdigest()
class S(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        if s.path.endswith(".json"):
            d = json.dumps({"version": v, "bytes": len(b), "sha256": h[::-1] if "mala" in s.path else h}).encode(); s.send_response(200); s.send_header("Content-Length", str(len(d))); s.end_headers(); s.wfile.write(d)
        elif s.path.endswith(".exe"):
            # a unos 25 MB por segundo, para que se vea la barra; la cortada se queda por la mitad
            s.send_response(200); s.send_header("Content-Length", str(len(b))); s.end_headers(); fin = len(b) // 2 if "corta" in s.path else len(b)
            for i in range(0, fin, 1 << 20): s.wfile.write(b[i:min(fin, i + (1 << 20))]); time.sleep(0.04)
        else: s.send_error(404)
        s.close_connection = True
    def log_message(s, f, *a): print(s.path, s.headers.get("User-Agent"), sorted(s.headers.keys()), flush=True)
http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[3])), S).serve_forever()
