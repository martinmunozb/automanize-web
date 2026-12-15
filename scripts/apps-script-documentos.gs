/**
 * Automanize — Contrato en PDF desde la plantilla de Google Docs
 *
 * Lo usa panel-interno.html (Altas de agencia → Ficha completa → «Descargar contrato (PDF)»).
 * Copia la plantilla, cambia los marcadores {{...}} por los datos del cliente,
 * la exporta a PDF, guarda el PDF en la carpeta «Contratos», borra la copia y
 * devuelve el PDF. Solo responde a cuentas superadmin con sesión iniciada en el
 * panel (se comprueba con Supabase).
 *
 * INSTALACIÓN (una vez, con la cuenta automanize@gmail.com):
 * 1. En Drive, carpeta «Contratos» en Mi unidad (el script la crea si no existe).
 *    Dentro, la plantilla como Google Docs con un nombre que empiece por
 *    «Plantilla – Oferta Comercial» (subir el .docx → Abrir con → Documentos de Google).
 * 2. script.google.com → Nuevo proyecto → pegar este código → Guardar.
 * 3. Implementar → Nueva implementación → Aplicación web
 *    - Ejecutar como: Yo (automanize@gmail.com)
 *    - Quién tiene acceso: Cualquier usuario
 *    Autorizar los permisos que pida y copiar la URL que termina en /exec.
 * 4. Pegar esa URL en ALTA_DOCS_SCRIPT_URL de panel-interno.html.
 */

var SUPABASE_URL = 'https://edjugpekcntzvqaskbmc.supabase.co';
var SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVkanVncGVrY250enZxYXNrYm1jIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIxMTc0NjksImV4cCI6MjA4NzY5MzQ2OX0.JOyutVcE_OB5Bszuz12_aTBK4RRzD-a79QQ3uLS7IyA';
var CARPETA = 'Contratos';
var PREFIJO_PLANTILLA = 'Plantilla – Oferta Comercial';

function doPost(e) {
  try {
    var body = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    if (!esSuperadmin(body.token)) return responder({ ok: false, error: 'Sin permiso. Vuelve a iniciar sesión en el panel.' });
    if (body.tipo !== 'contrato') return responder({ ok: false, error: 'Documento no soportado.' });

    var carpeta = carpetaContratos();
    var plantilla = buscarPlantilla(carpeta);
    if (!plantilla) return responder({ ok: false, error: 'No hay ningún Google Docs «' + PREFIJO_PLANTILLA + '…» en la carpeta ' + CARPETA + ' de Drive.' });

    var nombre = String(body.nombre || 'Contrato').slice(0, 200);
    var pdf = generarPdf(plantilla, carpeta, body.valores || {}, nombre);
    carpeta.createFile(pdf.setName(nombre + '.pdf'));
    return responder({ ok: true, pdf: Utilities.base64Encode(pdf.getBytes()) });
  } catch (err) {
    return responder({ ok: false, error: String(err && err.message || err) });
  }
}

function esSuperadmin(token) {
  if (!token) return false;
  var r = UrlFetchApp.fetch(SUPABASE_URL + '/rest/v1/rpc/is_superadmin', {
    method: 'post',
    contentType: 'application/json',
    headers: { apikey: SUPABASE_ANON_KEY, Authorization: 'Bearer ' + token },
    payload: '{}',
    muteHttpExceptions: true,
  });
  return r.getResponseCode() === 200 && r.getContentText().trim() === 'true';
}

function carpetaContratos() {
  var raiz = DriveApp.getRootFolder();
  var it = raiz.getFoldersByName(CARPETA);
  return it.hasNext() ? it.next() : raiz.createFolder(CARPETA);
}

function buscarPlantilla(carpeta) {
  var it = carpeta.getFilesByType(MimeType.GOOGLE_DOCS);
  while (it.hasNext()) {
    var f = it.next();
    if (f.getName().indexOf(PREFIJO_PLANTILLA) === 0) return f;
  }
  return null;
}

function generarPdf(plantilla, carpeta, valores, nombre) {
  var copia = plantilla.makeCopy('Generando – ' + nombre, carpeta);
  try {
    var doc = DocumentApp.openById(copia.getId());
    var secciones = [doc.getBody(), doc.getHeader(), doc.getFooter()].filter(function (s) { return s; });
    Object.keys(valores).forEach(function (clave) {
      if (!/^[A-Z_0-9]+$/.test(clave)) throw new Error('Marcador no válido: ' + clave);
      var valor = String(valores[clave] == null ? '' : valores[clave]).slice(0, 300);
      secciones.forEach(function (s) { s.replaceText('\\{\\{' + clave + '\\}\\}', valor); });
    });
    secciones.forEach(function (s) {
      var resto = s.findText('\\{\\{[A-Z_0-9]+\\}\\}');
      if (resto) throw new Error('Marcador sin rellenar: ' + resto.getElement().asText().getText());
    });
    doc.saveAndClose();
    return copia.getAs('application/pdf');
  } finally {
    copia.setTrashed(true);
  }
}

function responder(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}
