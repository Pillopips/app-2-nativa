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

  /* iOS: ¿la app sabe escribir ganancias negativas en el HEIC (Cuerpo HDR)? Las versiones antiguas contestan «Orden desconocida». */
  if (ios) {
    var negOK = null;
    window.__nativeNegOK = async function () {
      if (negOK === null) { try { var r = await ios.postMessage({ cmd: 'caps' }); negOK = !!(r && r.gmin); } catch (e) { negOK = false; } }
      return negOK;
    };
  }

  /* Exportar en HDR */
  window.__nativeHdr = async function (sdr, gm, gmax, assembled, name, gmin) {
    try {
      say('Guardando HDR…', { ms: 0 });
      if (ios) {
        var r = await ios.postMessage({ cmd: 'saveHdr', name: name, sdr: b64(sdr), gm: b64(gm), gmax: gmax, gmin: gmin || 0 });
        say((r && r.msg) || 'HDR guardado en Fotos');
        /* Prueba hdr43: además del HEIC que escribe Core Image, se guarda el JPEG HDR (Ultra HDR) tal cual lo arma el editor, para ver cuál de los dos enseña HDR en Fotos. */
        try {
          await ios.postMessage({ cmd: 'savePhoto', name: name.replace(/\.jpg$/i, '') + '-UltraHDR.jpg', type: 'image/jpeg', data: b64(new Uint8Array(await assembled.arrayBuffer())) });
          say('Guardados 2 archivos HDR en Fotos: «-HDR» (HEIC) y «-UltraHDR» (JPEG)');
        } catch (e2) { console.warn('JPEG HDR', e2); }
      } else {
        var rr = and.save(b64(new Uint8Array(await assembled.arrayBuffer())), name, 'image/jpeg');
        if (rr !== 'ok') throw new Error(rr);
        say('HDR guardado en la galería');
      }
    } catch (e) {
      say('No se pudo guardar el HDR: ' + (e && e.message || e));
    }
  };

  /* iOS: los botones del menú «Buscar actualización» y «Descargar de nuevo la app» usan la descarga de la propia app */
  if (ios) {
    window.checkUpdate = async function (manual) {
      if (!manual) return;                                   // la búsqueda automática ya la hace la app al abrirse
      try {
        say('Buscando…', { ms: 0 }); try { setUpd('Buscando…'); } catch (e) {}
        var r = await ios.postMessage({ cmd: 'update' });
        if (r && r.status === 'new') { try { setUpd('Hay una versión nueva. Actualizando…'); } catch (e) {} setTimeout(function () { location.reload(); }, 400); }
        else if (r && r.status === 'same') { try { setUpd('Tienes la última versión (' + APP_VERSION + ').'); } catch (e) {} say('Tienes la última versión'); }
        else { try { setUpd('No se pudo comprobar: GitHub no respondió o no hay conexión.'); } catch (e) {} say('No se pudo comprobar'); }
      } catch (e) { var m = String(e && e.message || e); try { setUpd(/desconocida/i.test(m) ? 'Esta versión de la app es antigua para este botón: reinstálala una vez. El editor sí se actualiza solo al abrirla.' : 'No se pudo comprobar: ' + m); } catch (e2) {} say('No se pudo comprobar'); }
    };
    window.applyUpdate = async function () {
      try {
        try { setUpd('Descargando la versión nueva…'); } catch (e) {}
        var r = await ios.postMessage({ cmd: 'update', redo: true });
        if (r && r.status === 'failed') { try { setUpd('No se pudo descargar: sin conexión o GitHub no respondió.'); } catch (e) {} return; }
        location.reload();
      } catch (e) { var m = String(e && e.message || e); try { setUpd(/desconocida/i.test(m) ? 'Esta versión de la app es antigua para este botón: reinstálala una vez. El editor sí se actualiza solo al abrirla.' : 'No se pudo actualizar: ' + m); } catch (e2) {} say('No se pudo actualizar'); }
    };
  }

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
  /* Red de seguridad: un <a download> con blob: haría que la ventana de la app navegara a la foto, sin botón de volver.
     Se redirige a la descarga del editor (en la app guarda por el puente o enseña un visor con «Cerrar»). */
  try {
    var _aClick = HTMLAnchorElement.prototype.click;
    HTMLAnchorElement.prototype.click = function () {
      var a = this;
      if (a.hasAttribute('download') && /^blob:/.test(a.href) && typeof window.downloadBlob === 'function') {
        var nm = a.getAttribute('download') || 'archivo';
        fetch(a.href).then(function (r) { return r.blob(); }).then(function (b) { window.downloadBlob(b, nm); })
          .catch(function (e) { say('No se pudo guardar: ' + (e && e.message || e)); });
        return;
      }
      return _aClick.apply(this, arguments);
    };
  } catch (e) {}

  /* El botón de la barra HDR guarda en Fotos / galería (en el navegador sigue siendo «Descargar») */
  var dl = document.getElementById('hdrDl');
  if (dl) { dl.textContent = ios ? 'Guardar en Fotos' : 'Guardar en galería'; dl.title = 'Guarda la foto en HDR'; }

  if (ios) { try { ios.postMessage({ cmd: 'ready' }); } catch (e) {} }   /* avisa de que esta versión arrancó bien */
})();
