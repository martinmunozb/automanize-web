# alta-agencia.html / panel-interno.html — Ficha de alta de agencias ya contratadas

## Para qué sirve

Vía para que una agencia que **ya ha contratado Nize** mande la información de alta (la misma que describe `onboarding-cliente.html` / `docs/ONBOARDING_CLIENTE.md`) sin depender de WhatsApp. El acceso lo da un token de un solo uso que genera el equipo de Automanize desde el panel interno.

- **Formulario cliente**: `https://automanize.com/alta-agencia.html?token=<uuid>`
- **Panel interno**: `https://automanize.com/panel-interno.html` (pestaña "Altas de agencia" — login con las mismas cuentas de Supabase Auth que el resto del panel, incluida Finanzas)

---

## Alcance del formulario (decisión deliberada)

Desde el 9 dic 2026 la ficha pide **solo lo que tiene que aportar el cliente** para preparar el contrato de servicio, la orden de domiciliación SEPA y el tenant de Nize. Lo que rellena Automanize (nº de oferta, precios y tramos, referencia del mandato, identificador y datos del acreedor, tipo de pago recurrente, plan, Elite Gold, contraseña) no se pregunta.

| Sección | Campos | Se usa en |
|---|---|---|
| 1. Tu empresa | Autónomo o sociedad, razón social / nombre y apellidos, nombre comercial, NIF/CIF, domicilio fiscal (calle y número, piso y puerta, CP, localidad, provincia, país), representante legal con DNI/NIE y cargo (solo sociedad), email y teléfono de contacto, email de facturación (opcional), logo | Contrato («Datos cliente», VºBº) y facturas |
| 2. Tu acceso a Nize | Nombre, apellidos, email de acceso y teléfono del administrador | `superadmin-create-tenant` |
| 3. Domiciliación | Titular, IBAN (se valida el dígito de control), BIC (opcional), domicilio del titular (por defecto el de la empresa) | Orden de domiciliación SEPA (parte del deudor) |
| 4. Configuración | IBAN donde pagan los inquilinos + banco (`factura_config.companyIban/companyBanco`), WhatsApp de avisos, nº de inmuebles (pisos + habitaciones, para el tramo), otras personas con acceso | Tenant y tramo de la mensualidad |
| 5. Documentos | Excel, PDF o Word para la migración | Importación posterior |

Las secciones repetibles de la ficha completa (propietarios, inmuebles, inquilinos, gastos) **no se replican**: el cliente sube sus propios documentos.

En `panel-interno.html` → «Altas de agencia», cada ficha nueva tiene el enlace **«📋 Ficha completa»**, que agrupa los datos en tres bloques (contrato y facturas, mandato SEPA, nuevo tenant) y permite copiarlos de una vez. Las fichas anteriores al 9 dic no tienen `datos` y no muestran el enlace.

### Contrato y mandato SEPA desde la ficha

En la misma ventana, el bloque «Contrato y mandato SEPA» genera en el navegador:

- **Contrato (PDF):** lo genera el Apps Script `scripts/apps-script-documentos.gs` (URL en `ALTA_DOCS_SCRIPT_URL` de `panel-interno.html`), publicado como aplicación web en el proyecto «Automanize – Contratos PDF» de automanize@gmail.com (se ejecuta como esa cuenta, acceso «Cualquier usuario»). Si se cambia el código, hay que pegarlo allí y publicar una versión nueva en Implementar → Gestionar implementaciones: así la URL no cambia. Copia el Google Docs cuyo nombre empieza por «Plantilla – Oferta Comercial» de la carpeta **Contratos** (Mi unidad de automanize@gmail.com, la crea si no existe), cambia los marcadores, lo exporta a PDF, **guarda el PDF en esa misma carpeta** y manda la copia a la papelera. El PDF sale igual que exportándolo a mano desde Google Docs. El script solo responde si el token de sesión del panel es de una cuenta `is_superadmin()`. Marcadores: `CLIENTE_NOMBRE`, `CLIENTE_DIRECCION`, `CLIENTE_CP_LOCALIDAD`, `CLIENTE_DOC`, `CLIENTE_TEL`, `CLIENTE_EMAIL`, `OFERTA_NUM`, `FECHA` (también validez), `MONTAJE`, `MENSUAL_E`/`MENSUAL_C` (euros/céntimos), `TRAMO1`, `TRAMO2` y `VB_NOMBRE`. Solo se sustituye texto, así que estilos, fuentes e imágenes no cambian. El tercer tramo (+47 €) es texto fijo de la plantilla.
- **Aviso y recordatorio:** cada ficha enviada manda un email a automanize@gmail.com («Se ha rellenado la ficha de alta de X», backend `src/onboarding/notificar.js` por SMTP) y crea un recordatorio para hoy en panel-interno → Recordatorios (trigger `onboarding.recordatorio_ficha_recibida`, `docs/sql/20261210_onboarding_recordatorio.sql`), colgado del cliente de Seguimiento con el mismo email o de uno nuevo como prospecto.
- **Enlace general (`automanize.com/alta-agencia`, sin `?token=`):** usa el token más reciente con `reutilizable = true` («Enlace general», en panel → Altas de agencia → Generar token) sirve para cualquier cliente y no se marca como usado: cada envío crea su propia solicitud pendiente de aprobar. `validar_token` no rellena el nombre comercial con él. Para anularlo, crear otro y borrar o cambiar este en BD (no se puede borrar desde el panel si ya tiene solicitudes). SQL: `docs/sql/20261210_onboarding_enlace_general.sql` y `20261210_onboarding_enlace_sin_token.sql`. Antes de generar, la ficha muestra el texto exacto de cada marcador del cliente (contrato) y de cada campo del deudor (SEPA) ya formateado, y se puede editar: el documento sale con lo que haya en esos campos.
- **Mandato SEPA (PDF):** rellena los campos del formulario de `plantillas/mandato-sepa.pdf` (la parte del acreedor ya viene escrita). Queda editable.

Lo que pone Automanize se escribe en el bloque: nº de oferta, fecha, montaje, tramos 1–50 y 51–100, mensualidad (se propone según el nº de inmuebles y los tramos), plan (solo para el nombre del archivo) y referencia del mandato. El navegador recuerda los últimos valores y propone el siguiente número.

Para cambiar el texto del contrato basta con editar ese Google Docs sin tocar los `{{...}}`. Si falta algún marcador por rellenar, el script da error en vez de generar el PDF.

Para todo lo demás, el cliente **sube sus propios documentos** (Excel, PDF, Word — contratos, listados de inquilinos, etc.). El equipo de Automanize los procesa después con el prompt de IA ya documentado en `onboarding-cliente.html`, y da de alta el tenant real a mano (no hay integración automática con la tabla `tenants`).

---

## ⚠️ Schema dedicado — requiere configuración manual en Supabase

Todo esto vive en un **schema propio `onboarding`** (no en `public`, para mantenerlo aislado de las tablas core de Nize). Para que el HTML pueda llamarlo hace falta que el schema esté en la lista de **Exposed schemas**:

> Supabase Dashboard → proyecto `edjugpekcntzvqaskbmc` → **Settings → API → Exposed schemas** → añadir `onboarding` a la lista (junto a `public`, `graphql_public`).

Sin este paso, cualquier llamada desde `alta-agencia.html` o `panel-interno.html` a `onboarding.*` devuelve error de PostgREST ("schema must be one of the following...").

El bucket de Storage (`onboarding-archivos`) **no** se ve afectado por esto — Storage tiene su propia API, independiente de los schemas expuestos por PostgREST.

---

## Esquema (`onboarding.*`)

### `onboarding.tokens`
Un token por agencia a la que se le envía el enlace. `token` (uuid) es lo que va en la URL. `usado`/`usado_en` se marcan al enviar el formulario (single-use). `creado_por_email` se rellena solo, leído del JWT de quien lo genera — no es un input manipulable.

### `onboarding.respuestas`
Una fila por ficha enviada: `nombre_agencia`, `razon_social`, `nif`, `email_contacto`, `telefono_admin`, `telefono_whatsapp`, `iban`, `persona_rellena`, `fecha`, `notas`, `logo_path` (ruta del logo en el bucket, o `NULL`) y `archivos` — un jsonb array `[{nombre, path}]` con las rutas del resto de documentos dentro del bucket `onboarding-archivos`.

Desde el 9 dic 2026 también `datos` (jsonb, `{}` por defecto) con la ficha completa: `empresa`, `representante` (null si es autónomo), `contacto`, `administrador`, `sepa`, `configuracion` y `notas`. Las columnas antiguas se siguen rellenando a partir de `datos` (`iban` = IBAN de cobro a inquilinos, `persona_rellena` = administrador, `fecha` = día del envío). Migración: `docs/sql/20261209_onboarding_datos_cliente.sql`.

### RLS
- `anon` no tiene policies directas sobre ninguna tabla — todo pasa por las RPCs de abajo.
- `authenticated` puede gestionar `tokens` directamente (usado por el panel).
- `onboarding.respuestas` **no** es de lectura libre para cualquier `authenticated`: la única policy (`superadmin_all_respuestas`, `for all using (is_superadmin())`) exige que `auth.email()` de quien consulta esté en `public.is_superadmin()` (`inmuebles/sql_add_superadmin.sql`). Si el email de quien entra a `alta-agencia-admin.html` no está en esa lista, el `SELECT` no da error — simplemente devuelve 0 filas. Ver incidente abajo.

### RPCs (`SECURITY DEFINER`, schema `onboarding`)

| Función | Rol | Qué hace |
|---|---|---|
| `onboarding.validar_token(p_token uuid)` | `anon` | Devuelve `{valido, usado, nombre_agencia}` sin exponer la tabla completa. |
| `onboarding.submit(p_token, ...campos, p_archivos jsonb)` | `anon` | Valida el token, inserta en `respuestas`, marca el token como usado. Lanza excepción si el token no existe o ya se usó. |
| `onboarding.submit_v2(p_token, p_datos jsonb, p_logo_path, p_archivos)` | `anon` | La que usa el formulario desde el 9 dic 2026. Igual que `submit`, pero recibe la ficha completa en `p_datos` y exige nombre comercial y administrador. `submit` se mantiene por compatibilidad. |
| `onboarding.crear_token(p_nombre_agencia, p_email_contacto)` | `authenticated` | Inserta un token nuevo y devuelve el uuid. Usado por el panel para generar enlaces. |

### Storage

Bucket privado `onboarding-archivos`. `anon` solo puede subir (`INSERT`), nunca leer. `authenticated` puede generar signed URLs para verlos desde el panel (`createSignedUrl`, igual que `finanzas-facturas` en `panel-interno.html`).

---

## Flujo completo

```
1. Equipo genera un token desde panel-interno.html (pestaña "Generar token")
2. Copia el enlace https://automanize.com/alta-agencia.html?token=<uuid> y se lo manda a la agencia
3. La agencia abre el enlace, rellena los campos básicos y sube sus documentos
4. Al enviar: los archivos se suben primero a Storage, luego onboarding.submit() guarda la respuesta e invalida el token
5. El navegador dispara (best-effort) un POST a `automanize-backend` con un resumen — el equipo recibe un email
6. El equipo revisa la respuesta y los archivos desde panel-interno.html
```

---

## Notificación por email

El front-end dispara un `fetch` no bloqueante a:

```
https://backend.automanize.com/webhook/onboarding-completado
```

(este webhook vivía antes en n8n — n8n se apagó del todo el 18 ago 2026 y se migró a `automanize-backend`, ver `automanize-backend/src/onboarding/notificar.js`) con el payload:

```json
{
  "nombre_agencia": "...", "razon_social": "...", "nif": "...",
  "persona_rellena": "...", "email_contacto": "...", "telefono_admin": "...", "fecha": "...",
  "num_archivos": 2,
  "archivos": [{ "nombre": "contrato.pdf", "content": "<base64...>" }],
  "logo": { "nombre": "logo.png", "content": "<base64...>" }
}
```

(`content` es el archivo entero en base64, leído directamente en el navegador — no una ruta de Supabase.)

`automanize-backend` recibe el webhook, arma el email (mismo asunto/cuerpo que tenía el workflow de n8n) y lo manda con la Gmail API (`enviarEmailGmail`, ya usada en el resto del backend) a `martinmunozinfo@gmail.com`, con un enlace a `panel-interno.html` para ver el detalle. Si el webhook falla, el envío del formulario funciona igual (es best-effort) pero no llega ningún aviso.

**Los archivos llegan al aviso ya adjuntos desde el propio formulario, sin pasar por Supabase en este paso**: `alta-agencia.html` lee cada archivo seleccionado con `FileReader` y lo manda codificado en base64 dentro del mismo POST al webhook (`archivos: [{nombre, content}]`, y `logo: {nombre, content}` si hay logo). El backend solo tiene que montar el email con esos adjuntos — no necesita ninguna key de Supabase ni ir a buscar nada a Storage. (Los archivos se guardan también en el bucket `onboarding-archivos` por separado, en paralelo, para que el panel admin pueda seguir mostrándolos — ver más abajo — pero esa subida y el envío del email son dos caminos independientes.)

Si algún archivo no trae contenido (por lo que sea) simplemente no se adjunta — el cuerpo del email dice cuántos de cuántos se adjuntaron, con un link al panel para revisarlo desde ahí.

> El workflow de n8n que hacía esto antes (con Resend) está retirado — `docs/n8n-onboarding-completado.json` se eliminó del repo, ya no aplica.

---

## Incidente (28 jul 2026): el panel mostraba "Todavía no ha llegado ninguna ficha" con fichas ya guardadas

Síntoma: `alta-agencia.html` insertaba bien (`onboarding.submit` funcionaba, el email de aviso vía n8n llegaba siempre), pero `alta-agencia-admin.html` → "Solicitudes recibidas" mostraba siempre el estado vacío, sin ningún error de PostgREST visible.

Causa: la cuenta que entraba al panel (`martinmunozinfo@gmail.com`) no estaba en `public.is_superadmin()`, que es lo único que filtra el `SELECT` de `onboarding.respuestas` (ver sección RLS arriba). RLS deniega en silencio — no lanza error, solo no devuelve filas — así que el frontend no tenía forma de distinguir "0 solicitudes reales" de "sin permiso para verlas".

Fix: se añadió ese email a `is_superadmin()`. Detalle completo (y qué NO se tocó — esa cuenta sigue sin el tab de Superadmin de la app ni permiso para dar de alta tenants) en `Automatizacion_INMOBILIARIA/inmuebles/docs/SUPERADMIN.md` → "Incidente 28 jul 2026".

**Lección para depurar esto en el futuro**: si un insert por RPC `security definer` funciona pero el panel de lectura muestra vacío sin error, sospechar primero de RLS silenciosa antes que del RPC de escritura — comprobar directamente en Supabase si la fila existe (`select * from onboarding.respuestas`) antes de tocar `alta-agencia.html` o el workflow de n8n.

---

## Pantallas de error (formulario cliente)

| Estado | Cuándo |
|---|---|
| `Invalid` | No hay `?token=` en la URL, o `validar_token` dice que no existe |
| `Used` | El token ya se usó (`usado = true`) |
| `Form` | Token válido y pendiente — se muestra el formulario |
