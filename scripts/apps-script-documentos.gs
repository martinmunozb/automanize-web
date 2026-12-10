/**
 * Automanize — Contrato en PDF desde la plantilla de Google Docs
 *
 * Lo usa panel-interno.html (Altas de agencia → Ficha completa → «Descargar contrato (PDF)»).
 * Copia la plantilla, cambia los marcadores {{...}} por los datos del cliente,
 * la exporta a PDF, borra la copia y devuelve el PDF. Solo responde a cuentas
 * superadmin con sesión iniciada en el panel (se comprueba con Supabase).
 *
 * INSTALACIÓN (una vez):
 * 1. script.google.com → Nuevo proyecto → pegar este código → Guardar.
 * 2. Configuración del proyecto → Propiedades de la secuencia de comandos → añadir
 *    PLANTILLA_CONTRATO_ID = el id del Google Docs con los marcadores
 *    (lo que va entre /d/ y /edit en su URL).
 * 3. Implementar → Nueva implementación → Aplicación web
 *    - Ejecutar como: Yo
 *    - Quién tiene acceso: Cualquier usuario
 *    Autorizar los permisos que pida y copiar la URL que termina en /exec.
 * 4. Pegar esa URL en ALTA_DOCS_SCRIPT_URL de panel-interno.html.
 */

var SUPABASE_URL = 'https://edjugpekcntzvqaskbmc.supabase.co';
var SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVkanVncGVrY250enZxYXNrYm1jIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIxMTc0NjksImV4cCI6MjA4NzY5MzQ2OX0.JOyutVcE_OB5Bszuz12_aTBK4RRzD-a79QQ3uLS7IyA';

function doPost(e) {
  try {
    var body = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    if (!esSuperadmin(body.token)) return responder({ ok: false, error: 'Sin permiso. Vuelve a iniciar sesión en el panel.' });
    if (body.tipo !== 'contrato') return responder({ ok: false, error: 'Documento no soportado.' });

    var plantillaId = PropertiesService.getScriptProperties().getProperty('PLANTILLA_CONTRATO_ID');
    if (!plantillaId) return responder({ ok: false, error: 'Falta PLANTILLA_CONTRATO_ID en el Apps Script.' });

    var pdf = generarPdf(plantillaId, body.valores || {}, String(body.nombre || 'Contrato'));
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

function generarPdf(plantillaId, valores, nombre) {
  var copia = DriveApp.getFileById(plantillaId).makeCopy(nombre);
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
