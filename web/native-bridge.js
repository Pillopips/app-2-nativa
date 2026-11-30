/* Puente entre el editor (web) y la app nativa (iOS: WKWebView; Android: WebView).
   Se carga al final de index.html (lo añade scripts/prepare_web.py al compilar). En el navegador normal no hace nada. */
(function () {
  var ios = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.native;
  var and = window.AndroidBridge;
  if (!ios && !and) return;
  window.__NATIVE = ios ? 'ios' : 'android';

  function b64(u8) {
    var s = '';
    for (var i = 0; i < u8.length; i += 0x8000) s += String.fromCharCode.apply(null, u8.subarray(i, i + 0x8000));
    return btoa(s);
  }
  async function blobB64(blob) { return b64(new Uint8Array(await blob.arrayBuffer())); }
  function say(msg, opts) { try { toast(msg, opts); } catch (e) {} }

  /* Guardar una foto normal (el botón Exportar de siempre) */
  async function save(blob, name, type) {
    var data = await blobB64(blob);
    if (ios) { return await ios.postMessage({ cmd: 'savePhoto', name: name, type: type, data: data }); }
    var r = and.save(data, name, type || 'image/jpeg');
    if (r !== 'ok') throw new Error(r);
    return { msg: 'Guardada en la galería' };
  }
  window.deliverFile = async function (blob, name, type) {
    try { say('Guardando…', { ms: 0 }); var r = await save(blob, name, type); say((r && r.msg) || 'Guardada'); }
    catch (e) { say('No se pudo guardar: ' + (e && e.message || e)); }
  };

  /* Exportar en HDR */
  window.__nativeHdr = async function (sdr, gm, gmax, assembled, name) {
    try {
      say('Guardando HDR…', { ms: 0 });
      if (ios) {
        var r = await ios.postMessage({ cmd: 'saveHdr', name: name, sdr: b64(sdr), gm: b64(gm), gmax: gmax });
        say((r && r.msg) || 'HDR guardado en Fotos');
      } else {
        var rr = and.save(b64(new Uint8Array(await assembled.arrayBuffer())), name, 'image/jpeg');
        if (rr !== 'ok') throw new Error(rr);
        say('HDR guardado en la galería');
      }
    } catch (e) {
      say('No se pudo guardar el HDR: ' + (e && e.message || e));
    }
  };

  /* iOS: mapa de realce HDR de un HEIC de iPhone (lo calcula Core Image con el mapa de Apple); null si no se puede */
  if (ios) {
    window.__nativeHdrMap = async function (file) {
      var r = await ios.postMessage({ cmd: 'hdrMap', data: await blobB64(file) });
      if (!r || !r.data) return null;
      var bin = atob(r.data), u = new Uint8Array(bin.length);
      for (var i = 0; i < bin.length; i++) u[i] = bin.charCodeAt(i);
      return { width: r.w, height: r.h, data: u, maxLog2: 2, frac: r.frac, meanEnc: Math.round((r.mean || 0) * 255) };
    };
  }

  /* iOS: elegir fotos (incluido el RAW original) directamente de la biblioteca de Fotos */
  async function pickFromPhotos() {
    try {
      var list = await ios.postMessage({ cmd: 'pickPhotos' });
      if (!list || !list.length) return;
      var files = [];
      for (var i = 0; i < list.length; i++) {
        var rs = await fetch(list[i].url); var bl = await rs.blob();
        files.push(new File([bl], list[i].name, { type: bl.type || 'application/octet-stream' }));
      }
      try { if (files.length > 1) await libImportMany(files); else await loadFile(files[0]); }
      finally { try { await ios.postMessage({ cmd: 'cleanTmp' }); } catch (e) {} }
    } catch (e) { say('No se pudo abrir: ' + (e && e.message || e)); }
  }
  if (ios) {
    window.__pickFromPhotos = pickFromPhotos;
    var fileIn = document.getElementById('file');
    ['btnOpen', 'btnOpen2'].forEach(function (id) { var b = document.getElementById(id); if (b) b.onclick = pickFromPhotos; });
    var la = document.getElementById('libAdd'); if (la) la.onclick = function () { try { libBfStop = true; } catch (e) {} pickFromPhotos(); };   // el «+» de la galería
    var box = document.querySelector('#drop .box');
    if (box && fileIn) {
      var b2 = document.createElement('button'); b2.className = 'btn'; b2.type = 'button'; b2.textContent = 'Desde Archivos';
      b2.onclick = function () { fileIn.click(); };
      box.insertBefore(b2, box.querySelector('small'));
    }
  }
  if (ios) { try { ios.postMessage({ cmd: 'ready' }); } catch (e) {} }   /* avisa de que esta versión arrancó bien */
})();
