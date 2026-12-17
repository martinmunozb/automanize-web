#!/usr/bin/env node
// instalar-datos-publicos.mjs — Hace que las páginas públicas dejen de llamar a
// la base de datos (PostgREST de Supabase) directamente y pasen por el backend
// (https://backend.automanize.com/webhook/crm-api/publico, lista cerrada de
// tablas y funciones: automanize-backend src/crmApi/publico.js).
//
// Retoca los archivos EN SU SITIO, sin sustituirlos: en el servidor puede haber
// cambios que no están en git. Idempotente. Antes de tocar un archivo guarda
// `<archivo>.antes-datos-publicos`. Si al terminar queda alguna llamada directa,
// restaura todo y termina con error.
//
// Uso (en /var/www/automanize, con assets/js/nize-datos-publicos-v1.js ya traído):
//   node scripts/instalar-datos-publicos.mjs            aplica
//   node scripts/instalar-datos-publicos.mjs --revertir  restaura las copias
import { existsSync, readFileSync, writeFileSync, copyFileSync, unlinkSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const raiz = process.argv.find((a) => a.startsWith('--raiz='))?.slice(7) || join(dirname(fileURLToPath(import.meta.url)), '..');
const SCRIPT = 'assets/js/nize-datos-publicos-v1.js';
const ETIQUETA = '<script src="/assets/js/nize-datos-publicos-v1.js"></script>';
const BACKEND = 'https://backend.automanize.com';
const PAGINAS = [
  'formulario.html', 'gastos-revision.html', 'pago.html', 'seleccionar/index.html', 'usar-demo.html',
  'alta-agencia.html', 'reservas.html', 'panel-interno.html', 'nize.html', 'landing.js',
];
const COPIA = '.antes-datos-publicos';

if (process.argv.includes('--revertir')) {
  for (const p of PAGINAS) {
    const f = join(raiz, p);
    if (existsSync(f + COPIA)) { copyFileSync(f + COPIA, f); unlinkSync(f + COPIA); console.log('restaurado', p); }
  }
  process.exit(0);
}

if (!existsSync(join(raiz, SCRIPT))) {
  console.error(`ERROR: falta ${SCRIPT} (git checkout origin/<rama> -- ${SCRIPT})`);
  process.exit(1);
}

const llamadaDirecta = /fetch\(\s*`\$\{SUPABASE_URL\}\/rest\/v1\//;
function transformar(nombre, texto) {
  let t = texto;
  // fetch(`${SUPABASE_URL}/rest/v1/...`) → nizeFetchDatos(...)
  t = t.replace(/(^|[^.\w])fetch\(\s*`\$\{SUPABASE_URL\}\/rest\/v1\//gm, (m, antes) => `${antes}${nombre === 'landing.js' ? 'window.' : ''}nizeFetchDatos(\`\${SUPABASE_URL}/rest/v1/`);
  // formulario: sbGet arma la URL antes de llamar a fetch.
  t = t.replace(/(^|[^.\w])fetch\(url\.toString\(\), \{ headers: BASE_HEADERS \}\)/g, '$1nizeFetchDatos(url.toString(), { headers: BASE_HEADERS })');
  // supabase-js: las consultas REST pasan por el backend; auth y storage, igual.
  t = t.replace(/createClient\(\s*SUPABASE_URL,\s*SUPABASE_ANON_KEY\s*\)/g, 'createClient(SUPABASE_URL, SUPABASE_ANON_KEY, { global: { fetch: window.nizeFetchDatos } })');
  t = t.replace(/createClient\(\s*SUPABASE_URL,\s*SUPABASE_ANON_KEY,\s*\{(?!\s*global: \{ fetch: window\.nizeFetchDatos)/g, 'createClient(SUPABASE_URL, SUPABASE_ANON_KEY, { global: { fetch: window.nizeFetchDatos },');
  if (nombre.endsWith('.html')) {
    if (nombre === 'nize.html') {
      if (!t.includes(ETIQUETA.replace('></script>', ' defer></script>'))) {
        t = t.replace(/(\n?)([ \t]*)(<script src="landing\.js[^"]*"[^>]*><\/script>)/, `$1$2${ETIQUETA.replace('></script>', ' defer></script>')}\n$2$3`);
        // landing.js cambia: nueva versión para que no se use la copia en caché.
        t = t.replace(/landing\.js\?v=(\d+)/, (m, v) => `landing.js?v=${Number(v) + 1}`);
      }
    } else if (!t.includes(ETIQUETA)) {
      t = t.replace(/(<meta charset[^>]*>\s*\n)/i, `$1  ${ETIQUETA}\n`);
    }
    // CSP propia de la página: el backend tiene que estar en connect-src.
    t = t.replace(/(Content-Security-Policy"[\s\S]{0,40}content="[^"]*connect-src )([^;"]*)/i, (m, a, lista) => (lista.includes(BACKEND) ? m : `${a}${lista} ${BACKEND}`));
  }
  return t;
}

function comprobar(nombre, t) {
  const fallos = [];
  if (llamadaDirecta.test(t)) fallos.push('sigue llamando a /rest/v1 directamente');
  if (/(^|[^.\w])fetch\(url\.toString\(\), \{ headers: BASE_HEADERS \}\)/m.test(t)) fallos.push('sbGet sigue directo');
  for (const m of t.matchAll(/createClient\(\s*SUPABASE_URL[^;]*/g)) {
    if (!m[0].includes('nizeFetchDatos')) fallos.push('createClient sin nizeFetchDatos');
  }
  const usa = t.includes('nizeFetchDatos');
  if (nombre === 'nize.html') { if (!t.includes('nize-datos-publicos-v1.js')) fallos.push('falta el script'); }
  else if (nombre.endsWith('.html') && usa && !t.includes(ETIQUETA)) fallos.push('falta la etiqueta del script');
  return fallos;
}

const cambiados = [];
let error = false;
for (const p of PAGINAS) {
  const f = join(raiz, p);
  if (!existsSync(f)) { console.log('no existe (se omite):', p); continue; }
  const antes = readFileSync(f, 'utf8');
  const despues = transformar(p, antes);
  const fallos = comprobar(p, despues);
  if (fallos.length) { console.error(`ERROR ${p}: ${fallos.join('; ')}`); error = true; continue; }
  if (despues !== antes) {
    if (!existsSync(f + COPIA)) copyFileSync(f, f + COPIA);
    writeFileSync(f, despues);
    cambiados.push(p);
  }
}
if (error) {
  for (const p of cambiados) copyFileSync(join(raiz, p) + COPIA, join(raiz, p));
  console.error('Nada aplicado: revisa los errores de arriba.');
  process.exit(1);
}
console.log(cambiados.length ? `OK: ${cambiados.join(', ')} pasan por el backend.` : 'OK: ya estaba aplicado.');
