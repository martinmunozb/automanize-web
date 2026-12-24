# CRM releases

## Tutorial nuevo «Primeros pasos» y menú en móvil — 24 diciembre 2026

`crm-tutorial-20261224`, fuente app `9e9023347dcd56c2872f90c35dc4af36b553298f` (rama `deploy/crm-tutorial-20261224` =
`5eb1447` de `crm-seendy-pausa-20261221` + los tres commits del tutorial, que también están en
main hasta `a096959`), encima de `crm-seendy-pausa-20261221`. Sustituye el tutorial antiguo por
un recorrido de ocho paradas y una lista de seis tareas que se marcan solas con los datos, con
guía «Hazlo conmigo». Funciona en móvil y en pantallas de menos de 1380 px. Incluye la
corrección de automanize-app#170: en móvil, la barra lateral ya no empuja el CRM fuera de la
pantalla. Sin cambios de datos, rutas, permisos ni backend. Pendiente de activar en el VPS.

## Seendy: pause the assistant per conversation; reliable 24 h window — 2026-12-21

Release `crm-seendy-pausa-20261221`, source `5eb144785576a57bbce436c38d1dd86a68261283`
(`crm-seendy-espacio-20261221` source `12c642b` + automanize-app#181, branch
`chore/seendy-pausa-source-20261221`). Chat header button to pause the assistant for 1 h,
24 h, a custom duration or indefinitely, and to resume it. Requires the Supabase migration
`seendy_pausa_bot_20261221` (applied the same day: `bot_paused_until`, `pause_bot` command,
`lead_paused` honours the end time, pg_cron `seendy-reanudar-pausas`). The 24 h window no
longer shows as closed right after a customer message (10 min clock margin).

Activated 2026-12-21 ~11:18 Europe/Madrid by copying the 47 changed `app/` files (assets
first). All 47 verified (assets publicly, HTML on the origin). Live browser check with
mocked session/API: workspace switch and the assistant button. Backup:
`/var/backups/automanize/crm-seendy-pausa-before-20261221T101830Z.tar.gz`.

## Seendy: switching workspace (Comercial / Pruebas) sticks — 2026-12-21

Release `crm-seendy-espacio-20261221`, source `12c642bad3fa7560cf63186acff680df9d854acd`
(`crm-mensajes-editables-20261220` source `7a922d0` + automanize-app#180, branch
`chore/seendy-espacio-source-20261221`). The CRM always opens the Seendy iframe without an
organization, so choosing another workspace was lost whenever the panel remounted. Seendy now
remembers the last workspace per user (organization id only, `localStorage`) and reopens it if
`/seendy/organizaciones` still lists it; otherwise the default workspace is prepared. Menu
options are buttons that keep the current view. No backend, data, route or permission changes.

Activated 2026-12-21 ~11:00 Europe/Madrid by copying the 62 changed `app/` files (assets first,
HTML and manifests last). 59 public files match byte for byte; the three HTML files match on the
origin and differ publicly only by Cloudflare's challenge injection. Browser check against the
live site with mocked session/API (no real data): switch to Pruebas, remount, back to Comercial,
foreign stored id falls back to the default. Backup:
`/var/backups/automanize/crm-seendy-espacio-before-20261221T095855Z.tar.gz`.

## Orden natural, Rent to Rent de piso entero y errores comprensibles — 18 diciembre 2026

`crm-ayc-orden-errores-20261218`, fuente app `9464c11` (rama `chore/crm-ayc-orden-errores-20261218`
= `b60452c` de `crm-carga-perfil-gestor-20261218` + automanize-app#178), encima de
`crm-carga-perfil-gestor-20261218`. Inmuebles ordena por ID con orden natural («PISO 06» y
«PISO-06» igual); Rent to Rent y Gestión en explotación valen para pisos enteros; los errores
técnicos (BD, red, sesión) se muestran con texto comprensible en todo el CRM
(`src/lib/mensajeError.mjs`). Requiere la migración `sql_renombrar_inmueble_cascada.sql`
(app), ya aplicada en producción el mismo día.

## Vídeo del recordatorio de pago en Ayuda — 17 diciembre 2026

`crm-ayuda-video-20261217`, fuente app `abeea9f` (rama `deploy/crm-ayuda-video-20261217` =
`e022f42` + el cambio, que también está en main como `1dd89d0`), encima de
`crm-interruptores-20261217b`. Ayuda tiene una sección «Vídeos» con el tutorial del
recordatorio de pago automático (1:18, 7,4 MB, se carga solo al pulsar play). Sale en «Todo»,
en la categoría Cobros y en la búsqueda. Sin cambios de datos, rutas ni backend.

## Ayuda en cada interruptor e invitaciones de Idealista — 17 diciembre 2026

`crm-interruptores-20261217b`, fuente app `e022f42`, encima de `crm-interruptores-20261217`.
Cada interruptor de Automatizaciones (general, Cobros, Incidencias, Interesados) tiene un
desplegable «¿Qué se activa y qué se desactiva?». Nueva tarjeta «Invitaciones de Idealista»
con el interruptor que ya existía (`/webhook/gmail-gastos/respuesta-idealista`); solo aparece
donde el backend lo permite (GoRoom y AYC). Requiere el worker de Idealista
`automanize-idealista:interruptores-20261217b`, que ya respeta `automatizaciones_apagadas`.

## Interruptores de automatizaciones y recordatorios de mañana — 17 diciembre 2026

`crm-interruptores-20261217`, fuente app `417f940` (rama `feat/interruptores-automatizaciones-20261217`,
sobre `fa76217`), encima de `crm-firma-ignisign-20261216b`. En Automatizaciones, la
administración enciende o apaga cada automatización contratada (Cobros, Incidencias,
Interesados) y el interruptor general, siempre con confirmación. Al activar Cobros (o el
general) se enseña antes a quién le saldrá el recordatorio de pago en la próxima pasada de las
9:00, con casillas para marcarlos como pagados. La misma lista queda fija debajo. En Cobros,
el círculo de «Resumen del inmueble» pasa a ser del mes en curso. Requiere
`tenants.automatizaciones_apagadas` y el backend con `GET /webhook/crm-api/recordatorios/previstos`
(imagen `automanize-backend:interruptores-20261217`).

## Firma del inquilino con IgniSign — 16 diciembre 2026

`crm-firma-ignisign-20261216b`, fuente app `fa76217` (= `5538150`, la misma fuente que
`crm-inventario-fotos-20261216c`, + el cambio), sobre `crm-inventario-fotos-20261216c`.
En Contratos, «Firmar inquilino» abre la firma de IgniSign en el dispositivo del gestor y
«Enviar para firmar» manda un enlace por WhatsApp o correo (o lo deja para copiar). Solo se
activa cuando el backend responde `ignisign: true` en `GET /webhook/crm-api/firma/config`;
sin claves sigue el flujo anterior (Gmail y firma dibujada). Añade `firmar.html` (página
pública de firma por enlace). Requiere la tabla `firma_sesiones` y el backend con
`src/crmApi/firma.js` (imagen `automanize-backend:firma-ignisign-20261216`).

## Notificaciones vistas al cerrar el panel — 16 diciembre 2026
`crm-notificaciones-al-cerrar-20261216`, fuente app `a9ba9e6` (= `dc1c12f` de
`crm-solicitudes-standby-20261216b` + el cambio). Las notificaciones no leídas ya
no se marcan al abrir la campana: se marcan al cerrar el panel, salvo las que se
hayan vuelto a marcar como «no vista» en esa apertura. 124 archivos verificados en
el VPS. Backup modo 600: `/var/backups/automanize/notificaciones-al-cerrar-20261216/entries-before.tar.gz`.
Sin instalador nuevo.

## Standby que avisa y vista del formulario final — 16 diciembre 2026

`crm-solicitudes-standby-20261216b`, fuente app `dc1c12f`, sobre `crm-interesados-solicitudes-20261216`.
Cambian las entradas del CRM y `formulario.html` (guarda `pendiente` con el motivo cuando el
backend dice que el WhatsApp al gestor no ha salido). Requiere antes la migración
`sql_formulario_aviso_pendiente.sql` (app) y el backend con `POST /solicitudes/:id/standby` (#124).
Backup: `/var/backups/automanize/crm-solicitudes-standby-20261216/antes.tgz`.

## Solicitudes de interesados y formularios que se suman — 16 diciembre 2026

`crm-interesados-solicitudes-20261216`, fuente app `3a22a0e`, sobre `crm-mcp-todas-20261216`.
Cambian las entradas del CRM y `formulario.html` (preguntas condicionales, formularios
que se suman y tipo «contratos»). Requiere antes la migración
`sql_formulario_condicional.sql` (app) y el backend con `get_formulario_anadidos`
(#124). `assets/version.json` no lleva hash: hay que sobrescribirlo siempre.
Backup: `/var/backups/automanize/crm-interesados-solicitudes-20261216/antes.tgz`.

## Shared rooms: one occupant leaves without a new contract, and Undo — 2026-11-18

Release `crm-baja-ocupante-20261118`, source `2ea37fcb223b91de39117c8af559d7f6dcf1b60c`
(`crm-drive-inquilinos-20261117` source `ef24a64` + automanize-app#123). "Dar de baja a un
ocupante" keeps the same contract: the leaver gets `inquilinos_clientes.activo=false` and
`fecha_baja` (column added in production the same day); if the holder leaves another
occupant becomes holder and pending payments move to them. The Cobros room timeline shows
occupants per month. Finalizar, Dar de baja a un ocupante and Eliminar cobro offer Undo for 20 s.

## Drive: tenant folders for renters with their own Drive — 2026-11-17

Release `crm-drive-inquilinos-20261117`, source `ef24a64a870a6720dda078f47fb5d87ddba6eb32`
(`crm-finalizar-compartido-20261117` source `71853b3` + automanize-app#122). Tenants with
their own Drive now get the renter folder (`createTenantFolders` in `driveNative.js`);
before, the action was unknown and renters were saved without a folder. Existing
GoRoom, Daniel Holgado and Darío Ginés folders were backfilled the same day.
No UI text, route or data model changes.

## Shared contracts: "Finalizar" no longer archives everyone silently — 2026-11-17

Release `crm-finalizar-compartido-20261117`, app source `71853b3` (branch
`chore/crm-finalizar-compartido-20261117` = `crm-drive-status-20261117` source
`96e2843` + automanize-app#121). On a contract with secondary occupants,
"Finalizar" lists every person, offers "Dar de baja a un ocupante" first and asks
a second confirmation before archiving all of them. In Interesados, "Reiniciar y
quitar inquilino" is not offered when the holder shares the contract. Only the
Inquilinos and Clientes chunks change in behaviour; no data, route or permission
changes. Web build security hooks passed; all 117 manifest files verified.

## Candidate property link — 2026-11-17

Release `crm-enlace-inmueble-20261117`, app source `0980399` on top of
`crm-contratos-huecos-20261116` source `27f50c5`. Prepared with the public
property form and selection filters (web#106), and the CRM copy-link menu
(app#117). The menu uses the documented property/room relationship and the
existing floating-menu positioning for mobile; its browser regression covers
general/property/room links, URL encoding, search, clipboard errors and Escape.

Build security, Caddy HTTP policy, previous CRM forms and the complete manifest
passed locally. A read-only real GoRoom form check and a simulated selection
check cover the property label, fallback and all filters. Database definitions,
permissions and tenant isolation were verified in production with test writes
rolled back. RPC calls use the existing monitored Supabase family.

Activated 2026-11-17 at approximately 00:52 Europe/Madrid, runtime commit
`05685883a688bbfebaa9245cadd3cb45f7289cf4`. All 117 origin files match the
manifest. Public verification confirms 113 exact hashes and four HTML files
after removing only Cloudflare's existing challenge injection; both public
portal sources also match. CRM no-cache/noindex, internal-file 404 responses,
GPTBot 403 and legitimate OAuth/payment/privacy routes are preserved. The
previous version is backed up in
`/var/backups/automanize/crm-enlace-inmueble-before-20261116T235148Z.tar.gz`.
Historical assets and unrelated VPS files remain in place. No backend or
installer is published here. Property-interest persistence and API details:
`formulario.md`.

## Contract templates: more gap markers detected — 2026-11-16

Release `crm-contratos-huecos-20261116`, source `27f50c51f5122cc3c32dc72d38823eae048ba07e`
(`crm-gestor-pausa-20261116` + automanize-app#116). Importing a contract template
now turns underscore, dotted and Word en/em-dash gaps into variables, not only
`---`. Tenant data is not assigned inside the landlord section. Only the
Contratos chunk changes; no UI text, route or data changes.

## Manager contact: 24 h automation pause — 2026-11-16

Release `crm-gestor-pausa-20261116`, source `5c62a46d12340c74867efd9668a1df27dab127fb`
(`crm-personas-compacto-20261116` source `cdb1530` + automanize-app#115). Configuración →
Contacto con el gestor: the WhatsApp channel chooses between sending the phone
number or pausing automatic replies for 24 h (`tenants.contacto_gestor_modo`).
Requires backend `sql/027_contacto_gestor_pausa.sql` (applied 2026-11-16) and
backend#87 (deployed). No other UI text changes versus the previous release.

## Formulario de interesados por tipo de alojamiento — 15/12/2026

Release `crm-formulario-tipo-20261215`, fuente automanize-app `dc480b4`
(rama `deploy/crm-formulario-tipo-20261215`): la versión activa `2778b88`
(`crm-sidebar-movil-20261215`) más un único cambio, el mismo que está en `main`
como `3514dc0`. En Preguntas del formulario → Formulario de piso aparece el nivel
"Por tipo de alojamiento". Orden: habitación → su piso → tipo → propietario →
todos los pisos → general.

Requiere `inmuebles/sql_formulario_variante_tipo.sql`, aplicado en producción el
15/12/2026. Ese día también se creó el formulario de GoRoom para "Estudio con
cocina y baño" (`sql_goroom_formulario_preguntas.sql`). Las pruebas previas de
`build:web` pasan.

## Barra lateral Polaris en móvil — 15/12/2026

Release `crm-sidebar-movil-20261215`, fuente automanize-app `2778b88`
(rama `deploy/crm-sidebar-movil-20261215`): es la versión activa
`b7a1ef6` (`crm-idealista-ayc-20261215`, rama `feat/idealista-ayc-gmail`) más
un único cambio de CSS. En móvil, la barra lateral negra de Polaris
(`position: relative`) pesaba más que el cajón móvil (`position: fixed`).
Cerrada, seguía ocupando su ancho y el CRM quedaba en ~100px a la derecha.
Ahora queda fuera del flujo en todos los apartados, como ya pasaba en
Disponibilidad. El mismo arreglo sobre `main` del CRM está en
Automanize/automanize-app#170.

Comprobado con `dev:polaris-crm` (datos sintéticos) a 320/390/768/1280px:
contenido a ancho completo; el cajón se abre superpuesto y se cierra al tocar
fuera o al navegar; escritorio sin cambios. `build:web` y sus pruebas previas
pasan, y `check-crm-release.mjs` verifica 126 archivos.

Publicación en el VPS: primero 79 recursos nuevos y después `assets/version.json`,
`renderer-web.html`, `index.html` y `release.json`. Copia previa de esos cuatro
en `/var/backups/automanize/crm-sidebar-movil-20261215-124440.tar.gz`. Los
2749 archivos de `app/` coinciden con esta rama. Los recursos del manifiesto
coinciden en público; los HTML difieren solo por el script de Cloudflare.

La release anterior `crm-idealista-ayc-20261215` no estaba commiteada en la
web. Esta rama parte de `main` (`crm-realtime-20261215`) y conserva los
recursos anteriores.

## Visual people directory published — 2026-11-16

Prepared on `release/crm-personas-visual-20261116`, based on the complete
`crm-calendario-20261116` web release. Activated on 2026-11-16. All 117 release files verified on the public domain.
Its source is the `release/personas-source-20261116` app branch, which applies
the directory cards to source `382d6b7` while retaining the calendar, payment
method and question-editor improvements. The source passes 38 functional checks
and real-component Chromium checks at 390/768/1440px in light and dark themes.

The app source repository and this web repository have different remotes.
`/var/www/automanize` is the **WebAutomanize** checkout: pulling the app's
`feat/visual-inquilinos-propietarios` branch from its `origin` fails because that
branch belongs to another repository. Do not change the web checkout's remote.

The app's `inmuebles/scripts/publish-people-web.ps1` performs the complete
security checks and normal npm builds on the configured Windows machine,
then imports the build using `scripts/import-crm-build.mjs`, checks the complete
manifest and web security policy, and pushes the two branches to their own
repositories. It does not bypass npm security hooks or alter production access.
The generated web manifest includes every current build resource and retains
old hashed assets. The validated web branch has
been pushed, pulled on the VPS and checked there.

## Full-screen form questions editor — 2026-11-16

Release `crm-editor-preguntas-20261116`, source `b85cb967cf0067325719d357947f87578b90a44b`
(previous release + automanize-app `e717d62`). Interesados → Preguntas del
formulario becomes a near full-screen window: question order on the left,
editor on the right, filters summarised in a sentence with a candidate preview,
and a "Cómo funciona" panel with examples. Selected filter answers are now
visible (styles.css forced the card background on bordered buttons). No data,
route or permission changes.

## Form disqualification rules — 2026-11-16

Release `crm-reglas-descarte-20261116`, source `bb419e1a98cf8bec39dc8632f55545d8318f01f8`
(`0c2d723` + automanize-app#112). Adds the "Descartar candidato si…" editor to
Interesados → Preguntas del formulario and the red disqualification notice in the
lead record. Requires the `sql_formulario_reglas_descarte.sql` migration
(applied 2026-11-16). The public `formulario.html` applies the rules (web#103).
No other CRM behaviour changes; Seendy only changes asset hashes.

## Visual allocation and expense categories — 2026-11-12

Published release `crm-gastos-repartos-20261112`, source
`0c2d723f4a0a7441d262d9b4403d40e3f166d2ae`, presents compact property supply
cards, allocation overview/search, breakdowns on demand and review by tenant
before explicit save/notification. Category editing separates property/general
scope, inheritance, selected cards and pending changes. It writes only changed
rules and displays save errors. Closing categories returns to the same property.
Dialogs support focus/Escape, mobile and dark mode. Existing eligibility,
budget, daily allocation, Gmail monthly allocation and notification idempotency
remain unchanged. No database migration, permission change or new route.

Validation covers 40 functional tests plus real-component Chromium with
scope/inheritance/empty-list/reset, save failures, category creation, mobile,
dark mode, invalid shares, editing/deletion and notification failures/double
click. Web and desktop builds include their security hooks.

All 116 files verified at origin and over the public domain (112 exact hashes
and four HTML documents after accounting for Cloudflare's existing injection).
Internal resources remain 404, GPTBot is blocked from the CRM and privacy stays
public; no-cache remains active. Previous-release backup:
`/var/backups/automanize/crm-before-repartos-20261112T174140Z.tar.gz`.


## Visual expense filters — 2026-11-11

Published release `crm-gastos-filtros-20261111`, source
`d1ecb7af2cea420843aa4d6ca794ad5a0d82e5fc`, improves only the expense filters.
Property, zone and owner have visual triggers and searchable card pickers;
property cards include code, zone, period count and total. Status/type use
buttons, and selected filters can be removed individually. Native dialogs keep
focus, support Escape and adapt to mobile. The ledger, Gmail documents, payment
actions and Cobros retain their behavior. No new queries, routes or permissions.
The browser fixture exercises combined filters, history references, search,
individual clearing, focus restoration and mobile/dark layouts, as well as the
existing editing and allocation flows with simulated data.

All 116 origin files verified; the public domain verifies 112 exact hashes and
four HTML documents with the existing Cloudflare challenge injection accounted
for. Internal files remain blocked, CRM crawler restrictions and no-cache remain
active, and the privacy page is public. Previous-release backup:
`/var/backups/automanize/crm-before-filtros-20261111T224526Z.tar.gz`.

## Complete visual expense register — 2026-11-11

Published release `crm-gastos-registro-20261111`, source
`504e62207472671bc8ac04694e85b1e1ba99470a`, presents all scoped expense rows
as cards without nested property/room disclosures. Imported Gmail invoices have
a source filter and direct document link. Historical references remain visible;
the all-month view counts each stored row once, while month views retain invoice
allocation. Search includes supplier and invoice number. Details open in one
accessible native dialog; property settings and analysis are separate dialogs.

Cobros and Resumen propio runtime are unchanged by this release. No new routes,
queries, database migrations or permissions are included. Existing scoped inputs
and Drive permissions remain authoritative. The browser fixture covers viewing
without writes, Gmail, historic references, search, month/history views, mobile,
dark mode, monthly editing/deletion and allocation with notification failures.

All 116 origin files were verified after activation. The public domain verifies
112 exact resource hashes and four HTML documents after accounting for the
existing Cloudflare challenge injection. Internal files remain 404, GPTBot is
blocked from the CRM, privacy is public and the manifest retains no-cache.
Previous-release backup:
`/var/backups/automanize/crm-before-registro-20261111T222157Z.tar.gz`.


## Visual expense cards — 2026-11-11

Activated and publicly verified on 2026-11-11: all 118 origin files match;
114 public resources match exact hashes and the four HTML documents match after
the existing Cloudflare challenge injection is accounted for. The CRM/internal
file protections remain active. Recovery archive:
`/var/backups/automanize/crm-before-gastos-20261111T214734Z.tar.gz`.

Release `crm-gastos-visual-20261111` uses source
`62911e7` and applies the visual redesign to Gastos. The expense page now has
property and room cards, with movements, graphs, categories and allocation
settings disclosed on demand. Its month selector stays visible. Monthly totals
reuse the filtered rows and allocated amounts already used by the existing list.

Cobros retains its original property cards, circular summary, chart and full
table. Its functional fixes remain: room-specific metric cards/dialogs and Back
restoring the expanded property. Accounting remains inside Resumen propio.

Validation covers expense editing and deletion, monthly recurrence, allocation
with/without notifications, double-click protection, notification failures,
mobile layouts, room details and filters. Cobros room context and navigation
pass their real-component browser regression. Web and desktop compile with the
security hooks enabled. No API, database or permission changes are included.

## Financial overview and room context — 2026-11-11

Release `crm-resumen-visual-20261111` uses app source
`90c0f10555e04d21d9281ef832fa16ea0aeccca4`. It retains the deployed MCP consent
and connection controls (`b7f1b57`) and Gmail monthly allocation (`8de2b89`).
Accounting is a disclosure inside the financial overview. Property results,
payment history, guarantees and notes open on demand. Room payment cards and
their dialogs use the selected room, and Back restores the expanded property.

Activated on the public web on 2026-11-11. All 118 origin files match the
manifest. Public verification confirms 114 exact resource hashes and the four
HTML documents after accounting for Cloudflare's existing challenge injection.
Internal files remain 404, GPTBot remains blocked from the CRM, privacy remains
public, and the MCP health endpoint remains healthy. The previous release is
backed up at `/var/backups/automanize/crm-before-resumen-20261111T212927Z.tar.gz`.

The source passes 37 functional checks, its browser fixture covers room totals,
Back/focus, disclosures, Excel, permissions and mobile/dark layouts, and the web
artifact passes security and the release manifest check. The deployment uploads
assets before atomically switching documents, retains previous hashed assets and
backs up the preceding release. No database changes, new routes or permission
changes are part of this publication.

The live CRM is served from `app/`. Its HTML, all generated assets, and
`app/release.json` form one versioned release. A website update must preserve
these files unless it intentionally publishes another complete CRM release.

Before publishing:

1. Preserve and test the intended renderer source. Build its web distribution.
2. Copy the distribution's assets and HTML into `app/`, keeping previous hashed
   assets for sessions that still have an older page open. Use LF line endings.
3. Generate `app/release.json` with the entry script and SHA-256 of the HTML and
   every asset belonging to that build. Never change the entry alone.
4. Run `node scripts/check-crm-release.mjs` and commit the release files together.
5. Push the commit before deploying it. Upload assets before replacing the HTML,
   then verify the public entry and asset hashes.

GitHub checks the manifest when a change touches the CRM. Resetting the live
checkout to `origin/main` preserves the CRM only when the deployed release has
already been committed and pushed. A manual copy on the server is not a durable
release. Do not use a reset to discard unpublished changes.

The manifest also includes `seendy.html`, its static base CSS and all generated
Seendy assets. `documents` lists the secondary HTML entry points checked for
complete dependencies. Seendy's current design CSS and local font are hashed
build assets, so the new interface does not reuse the previous CSS cache key.

The Nginx container does not apply Netlify's `_headers` file. Caddy must send
`Cache-Control: no-cache, max-age=0, must-revalidate` for CRM documents and the
release manifest. The matcher is in `ops/caddy/crm-cache.caddy`. The installer
`scripts/install-crm-cache-policy.py` validates and backs up the active VPS config
before adding it to the Automanize host block and gracefully reloading Caddy.
The iframe also has a versioned URL to bypass previously cached HTML.

On 2026-10-17, release `crm-restored-20261017` restores the tested renderer from
2026-10-16: compact forms, property workspace, contract attachments, visits,
responsive diagram connections, and room-expense proration rules. The previous
published entry had been replaced by a reset to an older version in `origin/main`.

## Drive supervision and visual folder map — 2026-11-17

Current release is `crm-drive-status-20261117`, app source
`96e28430178df47ac9cdeae1e4ca2e60d1065137`, web code
`fdec2d400b8bd3c4d43ceb97149ad403113591b4`. It separates accounts that have never
configured Drive, shows healthy record counts/proportions and labels unlinked
folders explicitly. The backend/monitor/broker now use the web's canonical OAuth
client through a private server-only function; the prior fallback to shared
OAuth generated false reconnection alerts for all three connected accounts.
All three own roots are accessible without reconnecting or altering tokens.
Corrected audit: 455 healthy records, 121 pending configuration, 10 location/access
issues, 70 records across 35 unconfigured accounts. No open reconnection alerts.
All 117 public resources, entry, precise-state strings and privacy headers passed
verification. Backup: `/tmp/nize-drive-status-20261117T200913Z`.

Initial visual map release `crm-drive-map-20261117`, app source
`6572d97f557dc03c20eb95758f3d53b8db7b5c40`, web code
`f1d3bc7b95d8ef6405ce159672a8c72c27d75f60`. Superadmin → Drive defaults to a
hierarchical account/folder map, with affected branches, per-folder check status,
account search, issue filter, expand/collapse and mobile layout. The table remains
available. Backend-only audit credentials; the tree RPC checks Superadmin.

All 117 manifest resources and the public entry were verified over HTTPS,
including the tree RPC/map strings in the public bundle, existing stuck-progress
fix, no-cache HTML and noindex. Cloudflare's known JS Detection insertion is the
only normalized HTML difference. Assets were published before HTML and prior
hashed resources retained. Unrelated dirty `nize-privacy.html` was preserved.
Rollback documents: `/tmp/nize-drive-map-20261117T193031Z`; prior web code
`d5046dfa9ae9ade3fe3b9565415f18f6ed91e244` (Drive monitoring table release).

Independent Drive monitor: 45 active companies and 656 monitored records,
persistent alerts and grouped mail to automanize@gmail.com. Test email and first
real digest confirmed delivered by the provider. Read-only audit does not repair
or move folders. See backend `docs/drive-supervision.md` for effective grants,
migrations, interval/caps, coverage and deployment backups. No Caddy, OAuth,
portal or unrelated app permission changes were needed.

## Payment method in the payment detail — 2026-11-16

Release `crm-forma-pago-20261116`, source automanize-app branch
`chore/crm-forma-pago-20261116` (previous release `b85cb96` + "Forma de pago"
field). Cobros → expanded payment → Contexto shows "Forma de pago": Efectivo when
`pagos.es_efectivo`, otherwise "No efectivo" once collected. Separate from the AI
verdict. No data, route or permission changes.

## API del CRM: carga central y cobros por el backend — 15/12/2026

Release `crm-api-pagos-20261215`, fuente automanize-app `cbd93c8`
(rama `deploy/crm-api-pagos-20261215`): la versión activa `dc480b4`
(`crm-formulario-tipo-20261215`) más un único cambio, el mismo que está en `main`
como `91b6592`. El CRM deja de consultar Supabase directamente para la carga
central y para la tabla `pagos`: usa `https://backend.automanize.com/webhook/crm-api`
con el JWT del usuario (RLS intacta). Sin cambios de interfaz.

**Requiere el backend con `/webhook/crm-api` desplegado antes** (automanize-backend
`d8a4a4b`, `docs/crm-api.md`); sin él el CRM no carga datos. Comprobación:
`curl -s -o /dev/null -w '%{http_code}' https://backend.automanize.com/webhook/crm-api/yo`
→ `401`. Las pruebas previas de `build:web` pasan.

## API del CRM: inquilinos, ocupantes y alertas por el backend — 15/12/2026

Release `crm-api-inquilinos-20261215`, fuente automanize-app `95aebb8`
(rama `deploy/crm-api-inquilinos-20261215`): la versión activa `cbd93c8`
(`crm-api-pagos-20261215`) más un único cambio, el mismo que está en `main`
como `54ce8c9`. Las tablas `inquilinos`, `inquilinos_clientes` e
`inquilino_alertas` dejan de consultarse directamente en todo el CRM y pasan por
los recursos de `/webhook/crm-api`. Sin cambios de interfaz.

**Requiere el backend `5044ab6` desplegado antes** (`src/crmApi` actualizado).
Comprobación: `GET https://backend.automanize.com/webhook/crm-api/inquilinos`
sin sesión → `401`. Las pruebas previas de `build:web` pasan.

## API del CRM: inmuebles, habitaciones y propietarios por el backend — 15/12/2026

Release `crm-api-inmuebles-20261215`, fuente automanize-app `7231608`
(rama `deploy/crm-api-inmuebles-20261215`): la versión activa `95aebb8`
(`crm-api-inquilinos-20261215`) más un único cambio, el mismo que está en `main`
como `7148467`. `pisos`, `habitaciones`, `propietarios` y
`relaciones_inmueble_propietario` dejan de consultarse directamente en todo el
CRM. Además, las altas hechas con `insertWithTenant` (Importar: cobros,
inquilinos, ocupantes y unidades) y el Deshacer de Cobros e Inquilinos pasan
por la API. Sin cambios de interfaz.

**Requiere el backend `1cea088` desplegado antes** (`src/crmApi` actualizado).
Comprobación: `GET https://backend.automanize.com/webhook/crm-api/pisos` sin
sesión → `401`. Las pruebas previas de `build:web` pasan.

## API del CRM: resto del CRM y Seendy por el backend — 15/12/2026

Release `crm-api-resto-20261215`, fuente automanize-app `e7d933f`
(rama `deploy/crm-api-resto-20261215`): la versión activa `7231608`
(`crm-api-inmuebles-20261215`) más cuatro cambios, los mismos que están en `main`
como `75bf777`, `ed6c7a7`, `d653496` y `704ccad`. Gastos, contratos, facturación, calendario, incidencias,
clientes, captación, perfiles, notificaciones, superadministración (incluidas
las altas de agencias) y Seendy dejan de consultar Supabase directamente: el CRM
ya no hace ninguna consulta directa a tablas ni funciones. Siguen directos el
inicio de sesión, Storage, Realtime y las funciones Edge. Arregla también la
carpeta de Drive del inquilino (`callDriveApi` sin importar) y la lista de
pisos enviados. Sin cambios de interfaz.

**Requiere el backend `1bbc827` desplegado antes** (`src/crmApi` actualizado).
Comprobación: `GET https://backend.automanize.com/webhook/crm-api/publico/v1/tenants`
sin sesión → `404` (con el backend anterior da `401`). Las pruebas previas de `build:web` pasan.

**Páginas públicas (misma release).** `formulario`, `pago`, `gastos-revision`,
`seleccionar`, `usar-demo`, `reservas`, `alta-agencia`, `panel-interno` y la
analítica de `nize.html` (`landing.js`) dejan de llamar a PostgREST de Supabase:
pasan por `https://backend.automanize.com/webhook/crm-api/publico/v1/`, que solo
deja usar las tablas y funciones de su lista (backend `src/crmApi/publico.js`).
Como en el servidor hay páginas con cambios que no están en git, no se sustituyen:
se trae `assets/js/nize-datos-publicos-v1.js` y
`scripts/instalar-datos-publicos.mjs`, y el instalador retoca cada página en su
sitio (copia previa `<página>.antes-datos-publicos`; `--revertir` las restaura).
Requiere el backend con `/publico` desplegado antes:
`curl -s -o /dev/null -w '%{http_code}' https://backend.automanize.com/webhook/crm-api/publico/v1/tenants`
→ `404` (ruta montada; la tabla no está en la lista).

## crm-drive-20261215

Rama `release/crm-drive-20261215`, app `deploy/crm-api-resto-20261215` (`3b5e934`):
la release activa (`crm-api-resto-20261215`) más `0d3a6c9` de `main`. Los fallos de
Google Drive que el CRM comunica al monitor conservan su código real (404, 403,
429…) en vez de quedar todos como «La operación no pudo completarse», y el aviso
de operación lenta ya no puede llegar después del éxito y dejarla «sin confirmar».
Sin cambios de interfaz. No depende de ningún cambio del backend.

## crm-drive-20261215-b

Rama `release/crm-drive-20261215-b`, app `deploy/crm-api-resto-20261215` (`c8beb31`):
`crm-drive-20261215` más `37c8fe5` y `f44f981` de `main`. Desaparece el modo antiguo
de Drive (Apps Script y Drive de Automanize): toda empresa usa su propio Google Drive
conectado. Si una empresa tiene carpetas en el Drive de Automanize, al conectar el
suyo el CRM no las sustituye y avisa de que Automanize copiará sus documentos
(Superadmin → Drive → «Copiar documentos»). Electron deja de exponer `/api/drive`.
**Requiere el backend de `fix/drive-fiable-20261215` desplegado antes**
(`scripts/restaurar-produccion.sh`), que añade `/webhook/crm-api/superadmin/drive-migracion`.
Comprobación en el VPS: `sudo docker inspect automanize-backend --format '{{.Config.Image}}'`
→ `automanize-backend:crm-drive-20261215`.

## crm-avisos-20261216

Rama `release/crm-avisos-20261216`, app `deploy/crm-api-resto-20261215` (`c5c0f46`):
`crm-drive-20261215-b` más `a93be86` de `main`. Los contratos de servicio ya no se
vuelven a pedir en cada cambio de pestaña (solo al salir de Renovaciones) y los
avisos de vencimiento ya enviados no se reinsertan en cada carga. Era el ruido que
disparaba el aviso «Consulta de muchos recursos distintos» del monitor de seguridad.
No depende del backend.

## crm-realtime-20261216

Rama `release/crm-realtime-20261216`, app `deploy/crm-api-resto-20261215` (`20ed761`):
`crm-avisos-20261216` más `105062c` de `main`. Lo que llega del MCP, el móvil, el
formulario público o el backend aparece sin recargar: contratos de servicio,
justificantes de un cobro, alertas de inquilinos y pisos enviados a un interesado
escuchan Realtime (publicación ampliada con la migración
`realtime_tablas_externas_20261216`, ya aplicada). Gmail gastos y avisos de Idealista
se refrescan cada minuto con el panel visible. No depende del backend.

## crm-carga-perfil-gestor-20261218

La release conserva el código de la versión `crm-igdrasil-test-demo-20261217` e
incorpora la corrección `b60452c` para cargar los permisos de un gestor a través
de la API del CRM. El selector usa el vínculo del perfil o el identificador de
usuario para perfiles antiguos. No requiere otro despliegue del backend.
