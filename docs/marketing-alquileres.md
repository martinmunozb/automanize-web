# Web pública: gestión de alquileres

## Rediseño del 28/10/2026

Estado: desplegado y activo en `https://automanize.com/` el 28/10/2026,
tras autorización del usuario. PR #51 integrado en main, commit `de4a87c`.
Actualización fast-forward de `/var/www/automanize`, con copia previa de las
páginas sustituidas en `/tmp/automanize-marketing-before-20261028.tar.gz`.
No se reiniciaron contenedores ni se modificó Caddy.

- `index.html`: portada centrada en propietarios, gestores para terceros y
  rent to rent. Capturas reales del CRM; detalle de funciones, casos de uso y
  preguntas en desplegables HTML nativos, cerrados inicialmente.
- `casos-exito.html`: GoRoom enlaza a `https://goroom.rent/`; se conservan
  Invicta Rent, Vortex Rooms y Manuel Conesa. No se añaden métricas ni se
  atribuyen testimonios anónimos a estas empresas.
- `crm.html`: textos de alquileres, acceso directo a precios y contenido de
  cada plan desplegable. Se conservan importes, límites, botones, identificadores,
  lógica mensual/anual y proceso de alta existentes.
- CRM, Asistente, equipo, contacto y los dos pasos de llamada comparten una
  navegación superior con enlace visible a `crm.html#precios`. El menú móvil
  de esas páginas utiliza `details` y funciona sin JavaScript. Su CSS oculta el
  dock anterior solo en esas páginas. El equipo muestra las biografías a petición.
- Estilos nuevos: `assets/css/rental-2026.css` (portada y clientes) y
  `assets/css/rental-subpages.css` (páginas comerciales existentes), con versión
  de caché propia. La portada y clientes conservan el menú de `home-2026.js`.

La demo, el CRM autenticado en `app/`, los portales por token y los formularios
de alta no se modifican. No se implementa una demo de 24 horas. Los accesos
existentes al trial en los planes conservan su funcionamiento.

## Contenido y testimonios

Fuente: capturas aportadas por el usuario el 28/10/2026. Se incluyen extractos
de puesta en marcha (25/09), contratos (28/09), cobros (sin fecha verificable)
e incidencias (06/10). No se inventa el año. Se omiten nombres y cualquier
identificador del chat. Las capturas originales no se copian al directorio
público. El chat que solo cambia la hora de una llamada se excluye.

Los extractos se distinguen de promesas del producto. El mensaje de incidencias
se limita al fragmento sin nombres. No se presenta su plazo como compromiso de
servicio. Los resultados de cobros son una experiencia individual.

Las funciones que requieren Asistente, integración o plan se describen con su
condición. El justificante de pago no se presenta como ingreso confirmado. La
tabla de precios de `crm.html#precios` sigue siendo la fuente de las mensualidades.

## Seguridad y cobertura

Solo cambia presentación y contenido público estático. No hay tablas, vistas,
RPC, exportaciones, permisos, secretos ni nuevas vías de acceso a datos de
clientes. Los enlaces reutilizan rutas existentes; el enlace a GoRoom es una
salida a su web, sin parámetros de cliente. No se amplía la cobertura del monitor:
las familias Supabase existentes permanecen iguales y el monitor no cubre la
lectura de páginas de marketing estáticas. No se cambia la configuración Caddy.

No se añaden proveedores, formularios ni herramientas de seguimiento. Se
conservan los scripts de consentimiento y medición existentes. Los nuevos
estilos no se cargan en `app/`, demo, OAuth, firma ni portales por token. La
release CRM y sus hashes deben seguir pasando `check-crm-release.mjs`.

## Verificación

- Pruebas de seguridad HTTP con Caddy y `node scripts/check-crm-release.mjs`.
- Pruebas existentes de clientes, CTA, pantallas del CRM, precios/privacidad y
  flujos relacionados. Los fallos previos ajenos al cambio se registran en el PR.
- Suite completa: 28/29 pasan. Un fallo ya presente en HEAD: metadatos
  sociales ausentes en `app/seendy.html`, `eliminar-datos.html`,
  `firmar-contrato.html` y `oauth-drive.html`.
  No se modifican esos archivos ni se presenta la suite como totalmente verde.
  Se recupera el enlace del hero a `crm.html#como-funciona`, que esperaba una
  prueba existente y faltaba en HEAD.
- Validación de recursos y anclajes locales en las páginas modificadas.
- Verificación pública después del despliegue: portada, clientes, CRM y los
  dos CSS nuevos devuelven 200 y contienen el contenido nuevo. CRM, trial,
  formulario, pago y OAuth devuelven 200. Los archivos internos de documentación
  y Git devuelven 404; GPTBot recibe 403 en `/app/`.
- El validador en el VPS comprueba los 101 archivos de la release CRM. Los hashes
  de `app/index.html` y `app/release.json` en disco se conservaron. El manifiesto
  público conserva su hash; el HTML público coincide con Git al descontar la
  inyección de challenge de Cloudflare. No se considera esa inyección una
  modificación de la release.
- Pendiente revisión visual real en móvil y escritorio: en esta sesión el
  navegador de Computer Use no está disponible. Las reglas responsive están
  preparadas, pero eso no equivale a una inspección visual del resultado.


## Vista previa de portada con vídeo — 06/11/2026

Preparada localmente en la rama feat/home-video-20261106, sin publicar.
El usuario seleccionó la opción 3: visita inmobiliaria de Anastasia Shuraeva,
https://www.pexels.com/video/real-estate-agent-touring-the-couples-while-talking-7647253/
Licencia: https://www.pexels.com/license/ (consultada el 06/11/2026).
Los archivos property-tour-* se sirven localmente, sin depender de Pexels.
Vídeo de escritorio 3840x2160, versión móvil 1280x720, sin audio,
reproducción en bucle y botón de pausa; imagen de respaldo y respeto a
preferencias de movimiento reducido y ahorro de datos. Solo index.html carga
home-video.css y home-video.js. No cambia CRM, autenticación ni datos de clientes.
Verificado: CTA/clientes y política Caddy (4 pruebas), manifiesto CRM (112 archivos).

Refinamiento local: navegación dividida en marca, enlaces centrales y acceso/contacto.
La cápsula de enlaces y su animación CSS se inspiran en Pill Nav de React Bits
(https://reactbits.dev/components/pill-nav); implementación propia sin dependencias nuevas.
Los destinos originales se conservan. Menú móvil agrupado, foco visible,
animaciones desactivadas con movimiento reducido. Revisión visual a 1440, 820 y 390 px;
se comprobó apertura del menú móvil y ausencia de desbordamiento horizontal.


Rediseño del resto de la portada (local): home-sections.css unifica tipografía,
espaciado, tarjetas, producto, funciones, testimonios, planes, FAQ, contacto y pie.
Fondo verde oscuro para producto/contacto; superficies claras y acentos naranja.
Se comparó con la copia previa: texto íntegro, 45 enlaces, 23 imágenes y
31 desplegables conservados. En móvil se muestran también las descripciones
que la hoja anterior ocultaba. Sin datos nuevos ni cambios de autenticación.
Verificación: 4 pruebas locales y 112 archivos de la release CRM correctos.

## Refinamiento editorial y responsive — 07/11/2026 (solo local)

Se hizo git pull --ff-only en feat/home-video-20261106: bfa72c8 → 81f2732,
sin conflictos y conservando los cambios locales. La nueva release CRM recibida
se mantiene intacta (crm-contabilidad-resumen-20261107, 112 archivos verificados).

home-sections.css sustituye las tarjetas redondeadas y superficies verdes por
filas abiertas con separadores, producto con presentación lateral, testimonios
con tipografía serif, planes sin panel decorativo y cierre a ancho completo en
carbón. No modifica las otras páginas. Se verificó igualdad de todos los textos,
45 enlaces, 23 imágenes y 31 desplegables respecto a la copia previa.

Por petición posterior del usuario se elimina el botón de pausa del vídeo y su
lógica asociada. Se conserva el bucle automático, el póster si falla autoplay,
la preferencia de movimiento reducido, ahorro de datos y suspensión automática
al salir de pantalla o al ocultar la pestaña. Se comprobó reproducción real en
el navegador sin control de pausa.

Verificación responsive en navegador: 320, 360, 390, 580, 768, 820, 1024, 1280,
1440 y 1920 px sin desbordamiento horizontal. Navegación sin solapamientos en
801, 820, 1024 y 1151 px. Menú de 320 px apilado y menú horizontal 667 × 375
con altura limitada y desplazamiento cuando hace falta. Se probaron apertura y
cierre del menú y desplegables de público, funciones y preguntas con teclado.
Revisión visual en escritorio, tablet y móvil; no equivale a pruebas en dispositivos
físicos o en todos los navegadores. Todas las descripciones siguen visibles en móvil.
Cuatro pruebas existentes (CTA, clientes y política HTTP Caddy) correctas;
node --check assets/js/home-video.js y git diff --check correctos.

## Corrección de reproducción móvil — 07/11/2026

Tras el informe de vídeo detenido en Safari/iPhone, se prepara una inicialización
con autoplay, muted y playsinline explícitos, propiedades configuradas antes de
cargar el recurso y preload de metadatos. Se reintenta al estar listo el vídeo,
al volver a la página y de forma síncrona en una interacción real si el navegador
bloqueó el arranque. No se añade botón de pausa ni se fuerzan reintentos por tiempo.
Los dispositivos de puntero grueso utilizan el MP4 ligero, también en horizontal;
un fallo del decodificador de escritorio prueba una vez ese recurso ligero.
Se mantienen movimiento reducido, ahorro de datos y suspensión fuera de pantalla.

Comprobaciones: 8 pruebas de comportamiento con medios simulados (incluido rechazo
de autoplay seguido de interacción), 3 regresiones de portada y manifiesto CRM
(112 archivos) correctos. El MP4 móvil es H.264 High nivel 3.1 sin audio y con
metadatos antes de mdat (fast start). No se dispone de un iPhone/Safari real en esta
sesión: el funcionamiento en el dispositivo del usuario no se da por verificado.

Safari puede impedir autoplay por políticas de batería/navegador; una web no puede
garantizar reproducción automática en todas las configuraciones del dispositivo.
Fuentes: https://webkit.org/blog/6784/new-video-policies-for-ios/ y
https://bugs.webkit.org/show_bug.cgi?id=216887.

Publicación autorizada por el usuario. Comprobación previa del recurso móvil
en producción: HTTP 206 y Content-Range correctos para bytes 0-1. Doce pruebas
locales (incluida política Caddy) y los 112 archivos de Nize verificados. El
script usa una nueva versión de caché para que los móviles reciban la corrección.

## Fondo automático sin reproductor ampliable — 07/11/2026

El usuario sigue viendo el control nativo de Safari y una pérdida de nitidez al
activarlo. Se sustituye la recuperación dependiente de toque por un respaldo
animado automático cuando play rechaza con NotAllowedError/NotSupportedError.
La escena de respaldo es WebP animado del mismo metraje, no otro vídeo que vuelva
a depender de autoplay. El elemento video se oculta y descarga su fuente cuando
se activa ese respaldo; no acepta eventos de puntero ni ofrece controles o PiP.
El vídeo solo se hace visible tras el evento playing, evitando mostrar el control
nativo durante el intento de arranque. No se oculta un control para exigir un toque.

El móvil vertical usa un nuevo MP4 1080x1920 H.264 sin audio, recortado del original
3840x2160, y un póster con el mismo encuadre. Respaldo vertical 720x1280 a 16 fps
(2,87 MB), horizontal 1280x720 a 16 fps (4,26 MB); solo se cargan si falla autoplay.
La animación se sustituye por el póster al ocultar la pestaña, salir de pantalla,
activar movimiento reducido o ahorro de datos. Girar el móvil adapta el encuadre.

Validación: 10 pruebas de reproducción y respaldo, 3 de portada, 1 de política
Caddy; manifiesto Nize intacto (112 archivos). Prueba real local con rechazo de
play simulado: imagen animada cargada, vídeo oculto y dos capturas con fotogramas
diferentes sin ninguna interacción. Prueba normal: MP4 1080x1920 reproduciéndose,
inline y sin controles. La simulación no equivale a probar Safari en un iPhone
físico; queda pendiente confirmar el resultado en el dispositivo del usuario.
Referencia de compatibilidad: https://developers.google.com/speed/webp/faq.

## Vídeo móvil fluido y nítido — 07/11/2026

El usuario reporta el vídeo del hero «muy lagueado» en móvil (en PC va bien). Causa:
cuando el móvil bloquea autoplay (p. ej. modo ahorro de batería del iPhone) el respaldo
era un WebP animado de 720p a 16 fps, decodificado por CPU: entrecortado y borroso.
Ahora el primer respaldo es el propio MP4 dentro del `<img>` del fondo: Safari lo
decodifica por hardware, en bucle y sin reglas de autoplay. Los navegadores que no lo
admiten lanzan error de imagen y pasan al WebP; si también falla, póster estático.

Recodificación desde el 4K original (H.264 High, sin audio, faststart, un fotograma
clave por segundo para arrancar antes y repetir el bucle sin saltos, escalado lanczos):
vertical 1080x1920 CRF 19 (recorte x=1522 del original, 4,7 MB, nivel 4.1) y horizontal
móvil de 1280x720 a 1920x1080 CRF 20 (4,3 MB, nivel 4.0), tope 6 Mbps. Fuentes con `?v=`
para saltar la caché de los móviles.

Validación: 11 pruebas de reproducción/respaldo correctas (las 2 que fallan en `main`,
vista previa social y Caddy, fallan igual sin este cambio). Chrome headless emulando
390x844: MP4 vertical 1080x1920 reproduciéndose inline; con autoplay bloqueado, el
MP4-en-img da error en Chrome y se muestra el WebP animado. El paso MP4-en-img de
Safari no se ha podido probar en un iPhone físico en esta sesión.

## Vídeo móvil: descarga completa antes de reproducir — 07/11/2026

Tras publicar la versión anterior el usuario sigue viendo el vídeo mal en móvil.
Medición con Chrome emulando móvil contra producción: a 4 Mbps (4G normal) el vídeo
de 4,7 MB se reproducía medio segundo y se paraba a cargar, una y otra vez (decenas
de eventos `waiting`); a 1,6 Mbps, igual. Servidor correcto (206, Content-Range,
1,7 MB/s): el problema era que la tasa del vídeo superaba la de la conexión móvil.

Cambio: en móvil el clip (8 s) se descarga entero con fetch y se reproduce desde un
blob; mientras tanto se ve el póster. El bucle se repite desde memoria sin recargar.
Si la descarga falla, se reproduce el fichero en streaming. El escritorio sigue con
el 4K en streaming. Nuevos ficheros: HEVC (hvc1) para quien lo soporte (iPhone):
vertical 1,6 MB y horizontal 1,9 MB; H.264 para el resto: 3,0 y 3,1 MB, 1080p,
SSIM ≈0,99 frente al 4K. Un error de decodificación HEVC pasa a H.264.

Validación: 16 pruebas del vídeo correctas (las 2 de `main` que fallan siguen igual).
Misma emulación sobre la versión nueva: 4 Mbps, póster ~7 s y luego 0 paradas y 0
fotogramas perdidos de 425; 1,6 Mbps, 0 paradas. Sin iPhone físico en la sesión.

## Adaptación móvil de la web pública — 15/12/2026

Revisión de todas las páginas públicas a 320, 360, 375, 390, 430, 768 y
844 px (vertical y horizontal) con Chromium. Ninguna página tiene ya
desplazamiento horizontal. Se conservan textos, enlaces, formularios, pagos y
flujos; no cambian rutas ni datos.

- `assets/css/automanize-dock.css` (`?v=20261215`): el dock móvil usa
  `box-sizing: border-box` y se ajusta al ancho de la pantalla (antes se salía
  por los lados). Los globos de los extremos no se salen, se respeta la zona
  segura inferior y el cuerpo reserva hueco para que el dock no tape el final
  del pie.
- `our-services.html`: el bloque «Cómo funciona» ya no ensancha la página
  (`min-w-0`) y en móvil los pasos de cada fase se apilan en vertical; el
  carrusel de WhatsApp queda centrado.
- `facturacion.html`: la tarjeta «Importar desde Excel» y el resumen trimestral
  caben en 320 px.
- `diseno-web.html` y `radar.html`: el botón secundario «Hablar con el equipo»
  era blanco sobre fondo claro (invisible); usa `am-cta-secondary`.
- `usar-demo.html`, `alta-crm.html` y `alta-agencia.html`: campos dentro de la
  tarjeta y a 16 px en móvil (Safari de iPhone ya no amplía la página al
  tocarlos).
- `agendar-llamada.html`: el iframe de Calendly ya no fuerza 320 px de ancho.
- `pago-nize.html`: la tarjeta de pago ya no se sale de la pantalla en móvil.
- `nize-privacy.html`: las URL largas se parten.
- `index.html` + `assets/css/home-video.css` (`?v=20261215-1`): en móvil
  horizontal, el botón «Ver Nize» queda dentro del primer pantallazo.
- `assets/js/cookie-consent.js` (`?v=10`): el panel «Personalizar cookies» salía
  siempre abierto, porque su `display:flex` anulaba `hidden`. Ahora solo se abre
  al pulsar el botón. La casilla de publicidad/medición ya no viene marcada de
  antemano. En móvil, los botones ocupan el ancho disponible con una altura
  táctil de 44 px.

Pendiente detectado, sin cambios: el evento de Calendly
`automanize/30min` que inserta `agendar-llamada.html` está eliminado en
Calendly (`event_type_deleted`), por lo que el paso 2 de `que-es-nize.html`
muestra «Esta dirección de Calendly no es válida».

### Despliegue en producción — 15/12/2026

PR #130 integrado en `main` (`71e8b2a`) y publicado en `/var/www/automanize`.
No se hizo `git pull`: el checkout del VPS está en
`release/crm-modo-oscuro-20261203`, con releases del CRM preparadas sin
commit. Se copiaron solo los 32 archivos del PR:

- 29 eran idénticos en producción a la base del PR (`b7c53c3`) y se
  sustituyeron.
- `crm.html`, `solicitar-demo.html` y `alta-agencia.html` tenían en
  producción contenido que no está en `main`. Se aplicaron solo los cambios
  del PR encima de la versión de producción (fusión a tres vías), conservando
  ese contenido.

Copia previa: `/var/backups/automanize/responsive-movil-20261215-123038.tar.gz`
(32 archivos). No se reiniciaron contenedores ni se modificó Caddy.

Incidencia del despliegue, corregida en el momento: el paquete se generó con
el `tar` de macOS e incluyó 37 archivos AppleDouble (`._*`) que quedaron en
la carpeta pública. Se borraron (antes no había ninguno), y todas esas rutas
devuelven 404. Para próximos paquetes desde macOS: `COPYFILE_DISABLE=1 tar …`.

Verificación pública: las páginas afectadas responden 200 (las `.html`
redirigen 301 a la URL sin extensión). `automanize-dock.css?v=20261215`,
`home-video.css?v=20261215-1` y `cookie-consent.js?v=10` coinciden byte a
byte con lo desplegado. Sin desplazamiento horizontal a 320 y 375 px. Se
conservan el vídeo de `solicitar-demo` y el bloque «Conexión con ChatGPT y
Claude» de los planes.

**Desfase entre producción y `main`.** La rama del VPS tiene 38 commits que no
están en `main`, entre ellos panel interno, formulario por piso, SQL de
finanzas y Seendy. Los tres archivos fusionados dependen de PR todavía
abiertos:

- `crm.html` → #109, con logos y CSS. Tras #130 tiene conflicto en `crm.html`
  por dos líneas contiguas: `cookie-consent.js?v=10` y
  `rental-subpages.css?v=20261120-1`. Hay que conservar ambas.
- `alta-agencia.html` → #122.
- `solicitar-demo.html` → #126, con el vídeo.

Hasta integrarlos, un `git pull` en el VPS a una versión de `main` sin esos
cambios retiraría ese contenido de producción.
