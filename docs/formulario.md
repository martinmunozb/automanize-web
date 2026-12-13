# formulario.html — Formulario dinámico de leads

## Para qué sirve

Formulario wizard paso a paso que recibe un lead (persona interesada en alquilar). Reemplaza la larga conversación de preguntas por WhatsApp — el lead responde todo de una vez en el móvil. Tiene dos modos de entrada:

| Modo | URL | Cuándo se usa |
|---|---|---|
| **Token** (lead ya identificado) | `https://automanize.com/formulario.html?token=<uuid>` | n8n ya creó la fila en `clientes` (lead que escribió por WhatsApp) y envía este enlace de un solo uso. |
| **Público** (link reutilizable por tenant) | `https://automanize.com/f/<slug>` | Enlace fijo por inmobiliaria para compartir donde sea (Idealista, redes, etc.). No hay cliente todavía — el formulario pide nombre y teléfono si el tenant tiene WhatsApp, o nombre y email obligatorio si solo usa email, y crea el lead al enviar. |

---

## Cómo generar el enlace público de un tenant nuevo

1. El tenant necesita una columna `slug` en `tenants` (texto corto, único, sin espacios — ej. `invictarent`). Si es un tenant nuevo, hay que rellenarla:
   ```sql
   UPDATE tenants SET slug = 'nombretenant' WHERE id = '<tenant_id>';
   ```
2. Su enlace público es directamente: `https://automanize.com/f/<slug>`.
3. El tenant debe tener `activo = true` (si no, `get_tenant_by_slug` no lo encuentra → error "Enlace no válido").
4. **El match del slug es tolerante** (desde el 17 de agosto de 2026): `get_tenant_by_slug` compara ignorando mayúsculas y cualquier carácter que no sea letra o número, así que para el slug `vortex-rooms` funcionan igual `/f/vortex-rooms`, `/f/vortexrooms` y `/f/VortexRooms`. Antes el match era exacto y un enlace compartido sin el guion daba "Enlace no válido" (le pasó a VORTEX ROOMS). El match exacto siempre tiene prioridad; si dos tenants normalizan al mismo slug solo se devuelve uno, así que **los slugs deben seguir siendo únicos ya normalizados** (`vortex-rooms` y `vortexrooms` no pueden coexistir como tenants distintos).
5. **Necesita preguntas activas en `tenant_preguntas`** — crear un tenant nuevo NO las copia automáticamente, hay que poblarlas a mano (si no, error genérico "No hemos podido cargar el formulario"):
   ```sql
   insert into tenant_preguntas (tenant_id, pregunta_id, activa, orden)
   select '<tenant_id>', id, activa_por_defecto, orden_defecto
   from preguntas_catalogo;
   ```
   Esto copia el set de preguntas por defecto (`activa_por_defecto`/`orden_defecto` de `preguntas_catalogo`); luego el propio tenant las ajusta desde Nize (ver abajo).

## Enlace de un inmueble y selección (17 noviembre 2026)

`/f/<slug>?i=<id_inmueble>` consulta `get_inmueble_publico(p_tenant_id,p_id)` y muestra «Solicitas: nombre · zona/localidad · precio €/mes». Solo devuelve datos mínimos de inmuebles disponibles del mismo tenant. Cuando existe, omite las preguntas de tipo zona/calle; un ID inexistente, ajeno o no disponible conserva el formulario normal. El enlace general sigue disponible.

Tras crear/actualizar el candidato, `set_inmueble_interes(p_form_token,p_inmueble_id)` guarda `clientes.inmueble_interes_id` antes del webhook. Se autentica con el token del candidato y valida disponibilidad y tenant. Un fallo se registra en consola y conserva el envío del formulario; no se promete persistencia atómica con el resto de respuestas.

El dato conserva el último interés específico guardado: un reenvío desde el enlace general o un ID inválido, igual que un reinicio del candidato, no lo borra. Otro enlace específico válido lo sustituye; no se interpreta como origen obligatorio del último formulario.

`/seleccionar/?token=<uuid>` obtiene el origen con `rpc_seleccion_inmueble_interes(p_token)`. Si sigue en el inventario que autoriza ese token, aparece en «Viene por esta vivienda» como única opción marcada inicialmente. Sin origen válido se mantiene el marcado previo de las recomendaciones. El gestor puede cambiarlo; el origen no determina la selección final ni la decisión sobre el candidato.

La selección tiene buscador (sin distinguir acentos) y filtros combinables de zona, localidad, tipo, precio máximo y mascotas. Busca en todo el inventario autorizado, abre las otras viviendas mientras hay filtros y mantiene la selección aunque alguna tarjeta quede oculta. El límite de precio excluye importes vacíos/no válidos; mascotas exige `true`.

Migración y contrato SQL: `automanize-app/inmuebles/sql_formulario_enlace_inmueble.sql`, aplicada y revisada en producción. RLS de tablas y `security_invoker` de la vista se conservan; las RPC son `SECURITY DEFINER` con `search_path=public` y acceso público deliberado por inmueble o token. Las lecturas/escrituras siguen en la familia RPC de Supabase vigilada por el monitor. No se añade una ruta HTTP de backend: sigue `/webhook/formulario`, cuya cobertura independiente no se certifica aquí.

Se verificaron el formulario real de GoRoom sin enviarlo, el menú CRM y los filtros con datos simulados, además de aislamiento anónimo/autenticado/otro tenant con reversión de escrituras. Release y activación: `CRM_DEPLOYMENT.md`. La plantilla WhatsApp nueva y la prueba de aviso real se verifican aparte. RGPD: nuevo dato vinculado al candidato; revisar 01 RAT y 06 Política de Privacidad y texto informativo.

---

## Formulario propio del enlace de un piso (desde el 3 de diciembre de 2026)

Con `?i=<id_inmueble>` de un inmueble disponible, `init` llama a `get_formulario_variante(p_tenant_id, p_inmueble_id)` antes de leer las preguntas. Devuelve la variante más concreta que exista (habitación → su piso → propietario → todos los pisos) o `null`, y las preguntas se leen de `tenant_preguntas` con `variante_id=eq.<id>`, o `variante_id=is.null` (formulario general). El enlace general, el de token y un `?i=` inválido o no disponible usan siempre el general. Se editan en Nize (Interesados → Preguntas del formulario → Formulario de piso); detalle en `automanize-app/inmuebles/docs/CLIENTES.md`.

## Preguntas personalizables por el tenant (desde el 29 de octubre de 2026)

Cada tenant edita su formulario desde Nize → **Interesados → Preguntas del formulario** (`FormularioPreguntasModal.jsx` en `automanize-app`). Puede:

- Cambiar el texto, el orden y la visibilidad (`activa`) de las preguntas del catálogo. Su tipo **no** se cambia porque cada una rellena una columna tipada de `clientes`. Solo `tipo_habitacion`, `tiempo_estancia` y `tipo_contrato` (columnas de texto) admiten opciones propias (`opciones_custom`).
- Crear **preguntas propias**: filas de `tenant_preguntas` con `pregunta_id = null` y su propio `tipo_input` (`text`, `number`, `single_select`, `multi_select`, `boolean`, `dynamic_zone_multi_select`, `dynamic_street_multi_select`). Como no tienen columna en `clientes`, la respuesta se guarda en `clientes.respuestas_formulario` (`{ "<tenant_preguntas.id>": { "pregunta", "respuesta" } }`) — con el texto de la pregunta tal como estaba al responder, para que la ficha siga siendo legible si luego se cambia o borra. La ficha del interesado las muestra en "Otras respuestas del formulario" y el matching de IA del backend las recibe en el prompt.
- Las del catálogo solo se desactivan (RLS no deja borrarlas); las propias sí se borran.

Nombre, teléfono y email del modo público no son configurables: van siempre primero.

El envío reemplaza `respuestas_formulario` entero con lo respondido en ese envío (es "lo último que contestó"). Al reiniciar un interesado (trigger 009) se conserva, igual que el resto de datos de cualificación.

La reescritura de `/f/<slug>` → `formulario.html?t=<slug>` vive en el **Caddyfile del servidor** (`/root/caddy-main/Caddyfile`, bloque `automanize.com`), no en `_redirects` (ese archivo es de Netlify y no lo lee nada en producción — el hosting real es Caddy + nginx sobre un VPS, no Netlify, pese a lo que sugiera `netlify.toml`). Dado que Caddy reescribe la petición solo de cara al servidor, el navegador nunca ve el `?t=<slug>` resultante — por eso el JS lee el slug directamente de `location.pathname` (`/f/<slug>`), no del query string.

---

## Flujo completo

```
1. n8n detecta nuevo lead en WhatsApp (o el propio lead entra por /f/<slug>)
2. Se crea el registro en clientes con form_token (uuid, gen_random_uuid())
   - modo token: n8n ya lo crea al detectar el lead, con form_token_expira (24h)
   - modo público: lo crea crear_lead_publico() al enviar el wizard
3. Lead abre el enlace en el móvil y responde el wizard
4. Al enviar: submit_formulario()/crear_lead_publico() guarda respuestas,
   invalida el token de reenvío y devuelve { id, form_token } (no un booleano)
5. POST a backend.automanize.com/webhook/formulario con { token, tenant_id, telefono, cliente_id }
   (`telefono` es `null` para un tenant que solo usa email).
6. El backend Node.js (no n8n) hace matching de propiedades con IA. Si el
   tenant tiene WhatsApp, avisa al gestor por ese canal; si solo usa email,
   no envía ese aviso y el gestor revisa el lead desde Nize.
7. El resultado (éxito o error) se guarda en clientes.webhook_formulario_status
   vía la RPC registrar_estado_webhook_formulario, para poder verlo/reintentarlo
   desde Nize (repo automanize-app, docs/CLIENTES.md → "Reenvío de notificación
   WhatsApp al gestor")
```

**Nota histórica (corregida el 4 de agosto de 2026):** hasta esa fecha el paso 5 no incluía `token` en el body — el backend lo exige para autenticar la llamada, así que la petición fallaba siempre con 401 y el error se tragaba en silencio (`.catch(() => {})`). El lead se guardaba bien en `clientes`, pero el WhatsApp nunca llegaba al gestor. Nadie lo detectó porque no había ningún registro del fallo — por eso ahora el paso 7 existe: cualquier fallo futuro queda guardado y visible.

---

## Diseño y UX

- **Estética**: Nize (fondo `#0D0D0D`, acento amarillo `#F0C000`, fuente Inter)
- **Mobile-first**: header y nav sticky arriba/abajo, botones mínimo 52px
- **Wizard**: una pregunta por pantalla, barra de progreso fina en amarillo
- **Sin scroll**: cada paso cabe en pantalla sin desplazar

---

## Lógica de carga (init)

1. Lee `?token` de la URL → error `notfound` si no hay token
2. `GET clientes WHERE form_token = eq.{token}` → obtiene `tenant_id`, `telefono`, `form_token_expira`, `formulario_enviado`
3. Valida caducidad y si ya se envió → pantallas de error específicas
4. `RPC get_tenant_public_info(tenant_id)` → nombre del tenant para la cabecera
5. `GET tenant_preguntas WHERE tenant_id AND activa = true ORDER BY orden` → preguntas del tenant
6. `GET preguntas_catalogo WHERE id IN (pregunta_ids)` → detalles de cada pregunta
7. Para `dynamic_zone_multi_select`: `RPC get_zonas_disponibles(tenant_id)` → zonas distintas de `inmuebles_disponibles`
   Para `dynamic_street_multi_select`: `RPC get_calles_disponibles(tenant_id)` → calles distintas de `inmuebles_disponibles.direccion_completa`, solo el nombre de la calle (sin número, piso ni CP; limpia los prefijos `R2R `, `169) ` y `C/`)
   Las filas con `pregunta_id = null` (preguntas propias) no van al catálogo: su `id` de fila hace de `pregunta_id` en el payload.
8. Renderiza el wizard

---

## Tipos de input

| tipo_input | Componente |
|---|---|
| `text` | Input texto libre |
| `number` | Input numérico (sin flechas) |
| `email` | Input email obligatorio y validado antes de continuar |
| `single_select` | Botones radio-style |
| `multi_select` | Botones checkbox-style, valor guardado como CSV |
| `boolean` | Dos tarjetas grandes (fácil de tocar en móvil) |
| `dynamic_zone_multi_select` | Como multi_select pero opciones vienen de `inmuebles_disponibles.zona` |
| `dynamic_street_multi_select` | Como multi_select pero opciones son las calles de `inmuebles_disponibles` (`get_calles_disponibles`) |

---

## Lógica condicional

- Si `clave === 'aval_ingreso'` y `answers['tieneAval'] === 'false'` → el paso se oculta y se salta.
- El payload de submit solo incluye los pasos visibles.

## Reglas de descarte (desde el 16 de noviembre de 2026)

Cada fila de `tenant_preguntas` puede llevar `reglas_descarte` (las edita el tenant desde Nize → Preguntas del formulario):

```js
[{ op: 'es',    valor: ['No tengo contrato'], y: [], mensaje: '' },
 { op: 'es',    valor: ['Temporal'],
   y: [{ pregunta: '<tenant_preguntas.id de ingresos>', op: 'menor', valor: 1200 }],
   mensaje: 'Texto que ve el candidato' }]
```

- `op`: `es` (alguna de las opciones de `valor`; en preguntas de varias opciones basta con que marque una) o `menor`/`mayor` (números).
- Al pulsar Continuar/Enviar, `reglaQueDescarta()` revisa todas las reglas de los pasos visibles: se cumple cuando la pregunta de la regla y todas las de `y` están respondidas y cumplen. Una regla con algún valor vacío o que usa una pregunta oculta no se aplica.
- Si se cumple → pantalla `rejected`: mensaje de la regla (o uno genérico), botón "Cambiar mi respuesta" (vuelve al paso) y, tras aceptar la privacidad, "Enviar mis respuestas". Ese envío pasa `p_descartado_motivo` (texto `pregunta → respuesta · …`) a `crear_lead_publico`/`submit_formulario`, que dejan al lead en `seguimiento = 'Archivado'` con `descartado_motivo`/`descartado_en`. **No** se llama al webhook del backend (ni matching ni aviso al gestor). Si después vuelve a enviar y pasa, el motivo se limpia.
- Si el candidato cierra la pantalla sin enviar, no se guarda nada.
- Es un filtro de experiencia, evaluado en el navegador: el servidor no recalcula las reglas.

---

## Payload de submit

```js
// Keyed por pregunta_id (uuid), valores siempre como string
{
  "554dee00-2be1-42cc-802c-88e1d9597d52": "Chamberí,Salamanca",
  "44be1e97-53b9-4ef6-854a-325c71dc8c49": "800",
  "955abadc-f35a-4137-b54c-a3c3bd713d34": "true",
  ...
}
```

La función `submit_formulario` castea automáticamente:
- integer/smallint/bigint/numeric → `Number(v)`
- boolean → `v === 'true'`
- "" → NULL
- texto → tal cual

---

## Constantes configuradas

```js
// El nombre de la variable quedó de cuando esto pasaba por n8n; desde el
// cutover del 22 de julio de 2026, n8n está inerte para este flujo y el
// destino real es el backend Node.js.
const N8N_WEBHOOK_URL = 'https://backend.automanize.com/webhook/formulario';
```

---

## Aviso al gestor tras el envío

Tras guardar el lead, `submit()` llama a `N8N_WEBHOOK_URL` con `{ token, tenant_id, telefono, cliente_id }` — el `token` es el `form_token` que acaba de devolver `submit_formulario`/`crear_lead_publico`, obligatorio para que el backend acepte la llamada. Para tenants sin WhatsApp, `telefono` es `null` y `cliente_id` identifica el lead creado con email.

Esa llamada es **best-effort respecto a la pantalla de éxito** (nunca bloquea al lead viendo "¡Solicitud enviada!"), pero su resultado **sí se registra siempre**:

```js
fetch(N8N_WEBHOOK_URL, { method: 'POST', headers: {...}, body: JSON.stringify({ token: formToken, tenant_id: S.tenantId, telefono: S.telefono, cliente_id: clienteId }) })
  .then(r => registrar_estado_webhook_formulario({ p_form_token: formToken, p_status: r.ok ? 'enviado' : 'error', p_error: ... }))
  .catch(err => registrar_estado_webhook_formulario({ p_form_token: formToken, p_status: 'error', p_error: String(err) }));
```

**Bug corregido el 17 de agosto de 2026 — el estado se registraba siempre como `error`:** `registrar_estado_webhook_formulario` es `RETURNS void`, así que PostgREST responde `204 No Content` sin cuerpo. El helper `sbRpc` hacía `return r.json()`, que reventaba con `SyntaxError: Unexpected end of JSON input` **después** de que la BD ya hubiera guardado `'enviado'`. Ese error caía en el `.catch`, que volvía a llamar a la RPC con `'error'` y pisaba el estado correcto. Resultado: todo envío quedaba marcado como fallido aunque el aviso hubiera llegado, y en los fallos reales el mensaje `HTTP <status>` se perdía sustituido por el `SyntaxError`. Se distingue un falso positivo de un fallo real mirando `webhook_formulario_enviado_en`: solo se rellena en la rama `'enviado'`, así que si tiene fecha, el aviso sí salió. Ahora `sbRpc` lee el cuerpo con `.text()` y solo parsea si no está vacío.

- `registrar_estado_webhook_formulario` (RPC, `SECURITY DEFINER`, otorgada a `anon`) escribe en `clientes.webhook_formulario_status` (`'pendiente'|'enviado'|'error'`), `webhook_formulario_error` y `webhook_formulario_enviado_en`.
- El backend procesa el matching y registra el resultado antes de responder `ok:true`; el canal del envío de opciones depende de la configuración WhatsApp del tenant.
- Para tenants con WhatsApp, Nize (repo `automanize-app`) muestra este estado con un banner y permite reenviar el aviso con el mismo `form_token` sin tocar la base de datos — ver `docs/CLIENTES.md` → "Reenvío de notificación WhatsApp al gestor". Para tenants solo email no hay aviso que reenviar: el gestor revisa el lead desde Nize.

---

## Pantallas de error

| errorKey | Cuándo |
|---|---|
| `notfound` | Token no existe en la BD, o (modo público) ningún tenant activo coincide con el slug ni siquiera normalizado |
| `expired` | `form_token_expira` ya pasó |
| `used` | `formulario_enviado = true` |
| `generic` | Error de red u otro inesperado |
