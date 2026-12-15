# CRM releases

## Tiempo real sin recargar (15 de diciembre de 2026)

La release `crm-realtime-20261215b` parte de `crm-igdrasil-textos-20261215b` (app `ac24708`) e
incorpora automanize-app#168 (`a4330cd`), fusionado en `deploy/crm-realtime-20261215` (`83612dd`).
El canal global de Realtime pedía `gestores_zonas`, que no existe en producción, y Supabase
rechazaba el canal entero: la web solo veía cambios externos (MCP, móvil, otra pestaña) al
recargar. Ahora esa tabla solo se suscribe si existe. La ficha de contrato y las visitas del
calendario también se refrescan solas. Ya se habían publicado en `supabase_realtime`
`contratos`, `plantillas_contrato`, `contratos_configuracion`, `pagos_propietario`,
`calendario_tareas_gestores` y `tipos_inmueble`. Sin cambios de backend.

## Igdrasil sin textos de prueba (15 de diciembre de 2026)

Actualizada como `crm-igdrasil-textos-20261215b` (app `ac24708`): el error genérico de Bancos
tampoco dice «Sandbox». El backend se desplegó como `automanize-backend:igdrasil-textos-20261215`
(imagen viva + mensajes sin «de prueba»; mismo cambio en automanize-backend `e752472`).

La release `crm-igdrasil-textos-20261215` parte de `crm-igdrasil-ayc-test-20261215` e
incorpora `6869078` (automanize-app, `deploy/crm-igdrasil-ayc-test-20261215`). En Finanzas →
Bancos las opciones son «Particular» y «Sociedad», y títulos, botones y avisos dejan de decir
«de prueba» o «Sandbox». Solo textos. Se verificaron los 126 recursos en el dominio público.
Copia de recuperación en
`/var/backups/automanize/crm-before-igdrasil-textos-20261215T104104Z/app.tar.gz`.

## Igdrasil en producción también para automanize-test (15 de diciembre de 2026)

La release `crm-igdrasil-ayc-test-20261215` parte de `crm-idealista-goroom-20261215`
(app `36f5350`) e incorpora `906a022` (automanize-app, rama
`deploy/crm-igdrasil-ayc-test-20261215`; el cambio está en el PR #167). Finanzas → Bancos
(Igdrasil live) se muestra en AYC Propiedades y en automanize-test. El backend tiene
`IGDRASIL_SANDBOX_TENANT_IDS` con los dos tenants (`/opt/automanize-banking/.env.igdrasil`).

Activa en `https://automanize.com/app/`. Se verificaron los 126 recursos en el dominio
público. Copia de recuperación en
`/var/backups/automanize/crm-before-igdrasil-ayc-test-20261215T102257Z/app.tar.gz`.

## Igdrasil en producción para AYC Propiedades (14 de diciembre de 2026)

La release `crm-igdrasil-ayc-20261214` parte de `crm-resumen-pdf-produccion-20261214` e
incorpora `020e897` (automanize-app, rama `chore/crm-igdrasil-ayc-20261214` sobre `a361333`).
Finanzas → Bancos (Igdrasil) deja de mostrarse en automanize-test y se muestra en
AYC Propiedades. El backend usa ya la app live de Igdrasil, con
`IGDRASIL_SANDBOX_TENANT_IDS` = AYC y la vinculación automática apagada.

## PDF personalizable de Resumen propio (14 de diciembre de 2026)

La release `crm-resumen-pdf-produccion-20261214` incorpora el informe
personalizable por inmueble sobre `crm-bancos-avisos-20261214`. El build proviene
de `a361333` en `deploy/resumen-pdf-20261214`, que integra la exportación, la
leyenda de Interesados y la autorización y avisos de Bancos. La exportación
admite el logo de Facturación o una imagen elegida para cada informe.

Activa en `https://automanize.com/app/`. Se verificaron los 126 recursos de la
release en el VPS y en el dominio público. La copia de recuperación queda en
`/var/backups/automanize/crm-before-resumen-pdf-20261214T205522Z/app.tar.gz`.

## Bancos: avisos y autorización firmada (14 de diciembre de 2026)

La release `crm-bancos-avisos-20261214` parte de `crm-leyenda-interesados-20261214` e
incorpora `00c07f5261f79c380121272184a74629e91f0ab7` (automanize-app: `e6f5219` + PR #164).
En Finanzas → Bancos (Igdrasil, hoy solo automanize-test) muestra avisos de caducidad y de
sincronización parada, texto informativo y la firma obligatoria de la autorización de
conexión bancaria antes de crear el enlace. Requiere el backend
`automanize-backend:bancos-avisos-20261214` y las migraciones `20261214190000`,
`20261214191000` y `20261214200000`, ya aplicadas.

## Leyenda de fases de Interesados (14 de diciembre de 2026)

La release `crm-leyenda-interesados-20261214` añade una leyenda desplegable
con las doce fases. Parte de `crm-barra-negra-20261214` e incorpora
`e6f5219646200449e060029002824080d9ecb721` del repositorio de la app.
La ayuda usa texto local y no añade vías de acceso a datos.

La web está activa. Se verificaron los 124 recursos en origen y en el dominio
público. Cuatro documentos HTML se comprobaron tras descontar la inyección
de Cloudflare. También se verificaron las cabeceras, el bloqueo de archivos
internos y la página pública de privacidad. La copia de recuperación está en
`/var/backups/automanize/crm-before-leyenda-20261214T174244Z`.


## Barra lateral negra — 14 diciembre 2026

Release `crm-barra-negra-20261214`, fuente app `58ca523` (automanize-app `main`). Igual que
`crm-facturacion-pestanas-20261214`, pero la barra lateral del CRM pasa a negro (estilo
Shopify) en tema claro y oscuro. El menú de perfil y el buscador de la barra ya no
muestran texto blanco sobre fondo blanco. Solo interfaz. Sin cambios de base de datos ni backend.
Recursos anteriores conservados.

## Pestañas de Facturación bajo las métricas — 14 diciembre 2026

Release `crm-facturacion-pestanas-20261214`, fuente app `6c9b815` (automanize-app `main`). Igual
que `crm-gastos-facturacion-20261214`, pero en Facturación › Propietarios las pestañas
(Propietarios, Facturas, Metodologías, Configuración) van debajo de las tarjetas de
Ingresos, Coste y Margen. Solo interfaz. Sin cambios de base de datos ni backend.
Recursos anteriores conservados.

## Disponibilidad, Gastos y Facturación Polaris — 14 diciembre 2026

Release `crm-gastos-facturacion-20261214`, fuente app `e290cac` (automanize-app `main`).
Disponibilidad rediseñada con el estilo Polaris (apartado, alta y edición). Gastos: sin
Análisis; barra superior con Nuevo gasto, Importar facturas y menú «···» (Revisar
prorrateo del mes, Deducibles y prorrateables, Pago automático); filtros en pestañas de
estado y una sola barra; deducibles y prorrateables en una única ventana (regla general +
excepciones por inmueble). Facturación: ajustes de una vez (numeración, empresa emisora,
Gmail, VeriFactu, metodologías) en tarjetas con ventana emergente; se quitan los
duplicados «Datos de empresa» y «Tipos de gasto prorrateables»; guardar la configuración
ya no pisa otros campos de factura_config. Solo interfaz. Sin cambios de base de datos
ni backend. Recursos anteriores conservados.

## Panel izquierdo del calendario rehecho — 14 diciembre 2026

Release `crm-calendario-panel-20261214`, fuente app `18b0fd8` (automanize-app `main`). En el
Calendario, el panel izquierdo queda en tres bloques limpios sin cajas ni separadores:
mini calendario, «Mostrar» (casillas de color con contador) e «Incidencias» (solo las
pendientes, primero las sin fecha, con filtro por gestor y «Programar» en línea). Se
quitan las resueltas y los textos sobrantes. El panel no se desliza; solo la lista de
incidencias si es larga. Solo interfaz. Sin cambios de base de datos ni backend.
Recursos anteriores conservados.

## Calendario sin deslizar y Google arriba — 14 diciembre 2026

Release `crm-calendario-google-20261214`, fuente app `04b395e` (automanize-app `main`). En el
Calendario, la barra lateral ya no se desliza entera: mini calendario y filtros quedan
fijos y solo la lista de incidencias desplaza si es larga. La conexión con Google
Calendar pasa a la barra superior (botón «Conectar Google»; conectado, un botón con la G
que abre Sincronizar tareas / Desconectar). Solo interfaz. Sin cambios de base de datos
ni backend. Recursos anteriores conservados.

## Detalle de cobro ordenado — 13 diciembre 2026

Release `crm-cobros-detalle-20261213`, fuente app `dad0260` (automanize-app `main`). En
Cobros, el detalle desplegado de un cobro queda dentro del ancho visible de la tabla,
cada tarjeta (Contexto, Fechas e importes, Notas y enlaces) mide lo que su contenido,
los textos largos saltan de línea y el bloque de justificantes ocupa su ancho. Cabecera
de la tabla sin fondo gris y botón Marcar/Quitar con contorno. Solo interfaz. Sin
cambios de base de datos ni backend. Recursos anteriores conservados.

## Barra lateral con apartados juntos — 13 diciembre 2026

Release `crm-barra-junta-20261213`, fuente app `6df831e` (automanize-app `main`). Igual que
`crm-barra-20261213`, pero los grupos de la barra lateral (Inicio, Área de trabajo,
Cartera, Finanzas) van seguidos, sin el hueco de ~29 px entre ellos. Solo CSS. Sin
cambios de base de datos ni backend. Recursos anteriores conservados.

## Barra lateral pizarra, Incidencias y Renovaciones — 13 diciembre 2026

Release `crm-barra-20261213`, fuente app `8b8a546` (automanize-app `main`). Barra lateral
Polaris en gris pizarra con acento amarillo en el apartado activo y una curva animada
abajo (quieta con «reducir movimiento»). Incidencias con el listado de Interesados
(verde si está finalizada, rojo si sigue abierta). Tablas de Renovaciones con filas en
tarjeta y pestañas. Inicio: «¡Bienvenido a Nize!» más grande y animado (gsap SplitText)
y sin iconos sobre las tres imágenes. Sin cambios de base de datos ni backend.
Recursos anteriores conservados.

## Polaris más fluido, Gastos y Resumen propio — 13 diciembre 2026

Release `crm-fluidez-20261213`, fuente app `e64478d` (automanize-app `main`). Realtime
fila a fila: los cambios se aplican sobre la fila en memoria sin volver a descargar la
tabla (más de 40 cambios seguidos o filas sin id siguen recargando la tabla), y la
recarga por caída del canal queda limitada a una por minuto. Selector de periodo de
Gastos y Resumen propio con tarjetas neutras de Polaris; los botones de alta
(contrato, interesado, lead, inmueble, inquilino) pasan a la cabecera arriba a la
derecha. Sin cambios de base de datos ni backend. Recursos anteriores conservados.

## Tarjetas de métricas iguales en Polaris — 13 diciembre 2026

Release `crm-tarjetas-20261213`, fuente app `f8b30bd` (automanize-app `main`). Todas las
tarjetas de resumen del CRM Polaris miden 128 px con el mismo relleno, radio y tipografía;
Inquilinos y Propietarios pasan de franja unida a tarjetas. Solo CSS y una clase en
Reporte mensual. Sin cambios de base de datos ni backend. Recursos anteriores conservados.

## CRM Polaris, Seendy multinúmero y sin botón Actualizar — 13 diciembre 2026

Release `crm-polaris-20261213`, fuente app `3b326f1` (automanize-app `main`, PR #162:
`crm-logo-tamano-20261213` + rediseño Polaris + Seendy multinúmero). Incluye todo lo de
las releases de contratos Word y logo. Quita el botón «Actualizar»: los datos llegan por
realtime, con recarga de respaldo si se cae el canal, y la app consulta
`assets/version.json` para recargarse sola tras una publicación nueva (al ocultar la
pestaña o cambiar de apartado, nunca con un diálogo abierto). Base de datos: columna
`contratos_configuracion.company_logo_data_url` aplicada antes de publicar; sin cambios de
backend. Los recursos con hash anteriores se conservan.

## Tamaño del logo en el propio editor — 13 diciembre 2026

Release `crm-logo-tamano-20261213`, fuente app `6dbd7d6` (rama
`release-crm-logo-tamano-20261213` = `crm-logo-arrastrable-20261213` + automanize-app
#160). El logo de la empresa se redimensiona en el editor de la plantilla con la esquina
azul (alto proporcional) y cada logo guarda su ancho en `{{logo_empresa:x,y,ancho}}`; se
quita el control de tamaño de Datos de empresa. automanize-app #155–#160 ya están en
`main`. Sin cambios de base de datos ni backend. Copia de entradas previas en
`/var/backups/automanize/logo-tamano-20261213/`.

## Logo de la empresa arrastrable en el editor — 13 diciembre 2026

Release `crm-logo-arrastrable-20261213`, fuente app `da0cb67` (rama
`release-crm-logo-arrastrable-20261213` = `crm-editor-word-20261213` + automanize-app
#158). En los editores de plantillas (HTML y Word original) el logo de la empresa es
una imagen encima del texto que se arrastra a su sitio y se quita con la ×; la posición
se guarda como `{{logo_empresa:x,y}}` y la respetan el PDF y el Word. Sin cambios de base
de datos ni backend. Copia de entradas previas en
`/var/backups/automanize/logo-arrastrable-20261213/`.

## Editar el Word original de las plantillas — 13 diciembre 2026

Release `crm-editor-word-20261213`, fuente app `bbe3f5a` (rama
`release-crm-editor-word-20261213` = `crm-logo-empresa-20261213` + automanize-app
#157). Las plantillas con Word original se editan en el CRM: texto de párrafos y
tablas, Enter para párrafo nuevo, quitar párrafos e insertar logo/firmas. Solo se
cambia el texto del Word; estructura, estilos y numeración se conservan. Sin cambios
de base de datos ni backend. Copia de entradas previas en
`/var/backups/automanize/editor-word-20261213/`.

## Logo de la empresa en contratos — 13 diciembre 2026

Release `crm-logo-empresa-20261213`, fuente app `917f515` (rama
`release-crm-logo-empresa-20261213` = `crm-contratos-word-garante-20261212`
(`4e06a95`) + automanize-app #156). En Contratos → Plantillas → Datos de empresa
se sube el logo (mismo de Facturación, `tenants.factura_config.logoBase64`) y su
ancho (`logoContratoAncho`, 40–400 px, alto proporcional). Solo sale donde la
plantilla tenga `{{logo_empresa}}`, superpuesto: no mueve texto ni páginas, en PDF
y en Word original. Sin cambios de base de datos, backend ni permisos.

Cambian `index.html`, `renderer-web.html`, `release.json` y 40 recursos con hash;
los anteriores se conservan. Copia de las entradas anteriores en
`/var/backups/automanize/logo-empresa-20261213/`.

## Contratos Word → PDF — 12 diciembre 2026

Release `crm-contratos-word-garante-20261212`, fuente app `4e06a95`, sobre
`crm-gmail-auto-20261209` (`84ed8fb`). La versión intermedia
`crm-contratos-word-20261212` (`2dffee2`) estuvo activa unos minutos.

Las plantillas guardan el Word original. Al crear el contrato, el CRM rellena
una copia por rol y elige las alternativas del Word: garante del Anexo VI y
animal de compañía. Después la convierte a PDF con `/api/contracts/docx/pdf`.
Si la plantilla no trae marcadores de firma, se añade una hoja de firmas.
También se corrige el fallo al guardar los datos de empresa (TDZ). Requiere la
imagen backend `contrato-docx-pdf-20261212` y el contenedor
`automanize-docx-converter`. `DOCX_PDF_TENANT_IDS` incluye automanize-test y
GoRoom.

Cambian `index.html`, `renderer-web.html`, `seendy.html` y unos 40 recursos con
hash; los recursos anteriores se conservan. Los 118 archivos del manifiesto
coinciden en el origen. Copias de las entradas anteriores:
`/var/backups/automanize/contratos-word-20261212/` y
`/var/backups/automanize/contratos-word-garante-20261212/`.
Fuente: automanize-app #155.

## Gmail: gastos importados automáticamente — 9 diciembre 2026

`crm-gmail-auto-20261209`, fuente app `84ed8fb` (`c600bae`, release
`crm-igdrasil-cuenta-empresa-20261209`, + rama `feat/gmail-gastos-auto-vincular`).
En Gmail → Importadas, las facturas registradas solas llevan la marca
«Importado automáticamente», el inmueble y si se añadieron a un gasto que ya
existía, con botón Deshacer. Nuevo tipo de notificación `gmail_gasto_auto`.
Requiere la migración `sql/20261209190000_gmail_gastos_auto.sql` y la imagen
`automanize-backend:gmail-auto-20261209` (ambas activas antes de publicar).
Cambian `index.html`, `renderer-web.html` y 40 recursos; `seendy.html` y los
recursos anteriores se conservan. Copia de las entradas anteriores en
`/var/backups/automanize/gmail-auto-20261209/web-entries-before.tgz`.

## Enlaces de fotos de inmuebles — 6 diciembre 2026

`crm-fotos-enlace-20261206`, fuente app `b657692`, aplica el permiso de
lector por enlace en la subcarpeta Fotos de pisos, pisos de referencia y
habitaciones. El selector de adjuntos de gastos deja disponibles las carpetas
privadas y excluye Fotos. La entrega conserva los recursos con hash de la
versión anterior y utiliza las mismas rutas y controles de sesión.

El backend `automanize-backend:fotos-enlace-20261206` está activo y aplica el
permiso durante la creación automática. En Drive se repararon seis carpetas
de InvictaRent. En los seis casos se comprobó sin sesión la lectura de Fotos
y la solicitud de acceso para su carpeta principal y su documentación.

Activa en web el 06/12/2026. Se verificaron los 118 recursos en el origen y por
HTTPS, con la normalización habitual de la inyección de Cloudflare en HTML.
También se comprobaron las denegaciones HTTP y el permiso de una carpeta
temporal recién creada con el Drive de una empresa. Copia de la publicación
anterior en `/var/backups/automanize/crm-fotos-enlace-20261206T095439Z`.
El renderer de escritorio compiló. No se publicó instalador.

## Modo oscuro en Resumen propio, Gastos y Gmail — 3 diciembre 2026

`crm-modo-oscuro-20261203`, fuente app `7a7334809e310963dd01e6d277c108936dfc1b3d`
(`crm-formulario-variantes-20261203` + automanize-app#148). Las reglas oscuras de
Resumen propio, Gastos por inmueble y el detalle financiero usaban `.dark`, pero la
app marca el tema con `:root[data-theme='dark']`; Gmail no tenía variantes `dark:`.
Solo CSS/clases. Cambian `index.html`, `renderer-web.html` y recursos con hash;
`seendy.html` y los recursos anteriores se conservan.

## Formulario general y formularios de piso — 3 diciembre 2026

`crm-formulario-variantes-20261203`, fuente app `03207331797c34982cc97e63c3817b945b754985`
(`crm-interesados-enlace-20261203` + rama `feat/formulario-variantes`). En
Interesados → Preguntas del formulario se elige el formulario general o uno de
piso: todos los pisos, por propietario o piso/habitación. Accesos desde la ficha
del inmueble y la del propietario. Publicada junto a `formulario.html`, que carga
el formulario propio con `?i=`. Migración `sql_formulario_variantes.sql`
(automanize-app) aplicada antes de publicar. `seendy.html` solo cambia hashes.

## Enlace de inmueble en Interesados — 3 diciembre 2026

`crm-interesados-enlace-20261203`, fuente app `1a2e31f681ae255a174a9201e0c11b0454f097e0`
(`crm-gmail-idealista-20261203` + el arreglo). Sustituye a esa release antes de
publicarse: se publican las dos cosas juntas sobre `crm-igdrasil-revisiones-20261203`.
En «Copiar enlace» de Interesados, las unidades que el formulario público no
reconoce (fuera de `inmuebles_disponibles`: alquiladas, reservadas, pisos de
referencia) salen al final y desactivadas. Antes se copiaban, el formulario
descartaba la habitación en silencio y el gestor recibía el aviso genérico en vez
de «Nuevo candidato para una vivienda». `seendy.html` no cambia.

## Gmail: facturas e Idealista — 3 diciembre 2026

`crm-gmail-idealista-20261203`, fuente app `d12714203e6589a2db60c1544f9debd2b9b4187a` (`2163672`, release
`crm-igdrasil-revisiones-20261203` en vivo, + rama `feat/gmail-idealista-panel`).
El panel «Facturas de Gmail» pasa a «Gmail: facturas e Idealista» con dos
secciones. Facturas tiene recuentos por estado que filtran la bandeja. Idealista
muestra recuentos de 30 días y la lista de avisos con el resultado del WhatsApp.
Usa la RPC `panel_correo_resumen()` (automanize-backend
`sql/20261203_panel_correo_resumen.sql`, aplicada antes de publicar). Solo
cambian `index.html`, `renderer-web.html` y 43 recursos nuevos. Seendy y los
recursos anteriores se conservan.

## Gastos y Resumen propio — 2 diciembre 2026

Activa en `https://automanize.com/app/` como `crm-gastos-resumen-20261202`,
fuente `2cac8245150ab92155f7a161e9490df1383447fd`. Conserva la navegación
agrupada de la release anterior y la entrada de Seendy.

Gastos ofrece selección por mes o año, filtros por tipo, acciones por fila
y revisión del prorrateo en cada inmueble. Resumen propio muestra la
comparativa de ingresos y gastos y aclara el criterio de efectivo en el PDF.
La migración de pago automático se aplicó antes de publicar y el cron quedó
programado cada 15 minutos. Cada empresa decide si habilitar su regla.

Se verificaron los 437 archivos del manifiesto en el origen y los 47 recursos
nuevos, las dos entradas del CRM y Seendy por HTTPS. Respaldo de las entradas
para reversión: `/var/backups/automanize/gastos-resumen-20261202/web-before.tar.gz`.

## Vista agrupada: textos más grandes — 1 diciembre 2026

`crm-invicta-agrupada-textos-20261201`: mismo cambio que la release anterior
con la barra de bloques y las pestañas de la vista Agrupada más grandes
(fuente app rama `feat/invictarent-agrupada-pestanas`, #145). Nada más cambia.

## Vista agrupada con bloques arriba — 1 diciembre 2026

`crm-invicta-agrupada-pestanas-20261201`, fuente app `cacb5bf` (#145, sobre
#144). La vista **Agrupada** de InvictaRent deja de usar el menú lateral: los
bloques van en una barra superior con buscador, feedback y menú de cuenta, y
las pestañas del bloque en la cabecera (en móvil, en una fila propia). Clásica
y Por áreas no cambian. Seendy `68a8b20` y los recursos históricos se
conservan. Sin rutas, permisos ni migraciones nuevas.

## Vista agrupada de InvictaRent — 1 diciembre 2026

`crm-invicta-agrupada-20261201`, fuente app `f57313a` (#144). Añade
**Agrupada** como tercera opción en **Perfil → Configuración → Apariencia →
Vista del CRM** para InvictaRent. Se conservan las preferencias clásicas
y por áreas. Los seis bloques usan los paneles habilitados para la cuenta.

Preparada sobre `crm-invicta-apariencia-20261201`. Se conserva la entrada de
Seendy y su fuente `68a8b20`, junto con todos los recursos históricos. Usa
las mismas rutas, permisos y familias de acceso a datos del CRM. No hay
migraciones ni instalador nuevo.

## Apariencia de InvictaRent — 1 diciembre 2026

`crm-invicta-apariencia-20261201`, fuente app `7320de4`. Añade el selector
**Vista por áreas** en **Perfil → Configuración → Apariencia** a los usuarios
de InvictaRent. La vista clásica es la inicial. La elección se guarda por
usuario en el navegador. El alcance se comprobó con perfiles sintéticos de
InvictaRent y de otra empresa, en escritorio y móvil.

La release conserva el HTML y la fuente de Seendy `68a8b20`, además de los
recursos históricos. El cambio no introduce rutas HTTP, cambios de permisos
ni migraciones. Las consultas y vías que utiliza el CRM se mantienen.

Publicada y verificada en `https://automanize.com/app/` desde el runtime
`1e82838`. Coincidieron los 273 hashes en el origen y en el dominio público,
con cuatro documentos HTML comprobados tras retirar la inyección de Cloudflare.
El inicio de sesión público abrió sin errores. Se verificaron `no-cache`,
`noindex` y los 404 de archivos internos y mapas de código. Copia privada de
las entradas anteriores en `/var/backups/automanize/crm-invicta-apariencia-20261201`.

## Panel interno: ingresos recurrentes por vencimiento — 30 noviembre 2026

Solo cambia `panel-interno.html` (y docs/tests/SQL); la release del CRM
`crm-seendy-reconexion-modal-20261128` queda intacta. Los ingresos recurrentes
se programan como los gastos y la pestaña «Recurrentes» permite editar,
detener/reanudar y deshacer series. Requiere aplicar antes
`ops/sql/finanzas-recurrencias-ingresos.sql`. Ver `panel-interno-finanzas.md`.

## Ventana de reconexión de Seendy — 28 noviembre 2026

`crm-seendy-reconexion-modal-20261128`, fuente app `68a8b20`. El botón del
menú del espacio y el de la fila del número muestran un diálogo aunque la
pantalla de conexión ya esté abierta. La preparación y el botón de Meta
quedan dentro del diálogo. La release conserva las entradas del CRM,
los assets históricos y la API existente.

## Botón de renovación de Seendy — 28 noviembre 2026

`crm-seendy-reconexion-20261128`, fuente app `246747c`, abre el asistente desde
«Renovar permiso con Meta» y enfoca el paso de preparación. La ventana oficial
se abre después de confirmar los requisitos y pulsar el botón de autorización.
La publicación web consta de `seendy.html`, su JS con hash y el manifiesto.
Mantiene las entradas del CRM, los assets históricos y la API existente.

## Número repetido en Seendy — 27 noviembre 2026

Publicada y verificada `crm-seendy-numero-unico-20261127`, runtime `3fabfb6`,
fuente app `0f1be6b` (#135). Sobre la release anterior de la guía del cliente:
solo cambia Seendy HTML y un nuevo JS con hash. Se conservan documentos CRM,
recursos históricos y fuente base; 126 archivos verificados en origen y dominio
público. Auditoría CRM/iframe con APIs sintéticas y caso de número duplicado:
una fila desconectada con renovación visible, cero errores y mutaciones reales.

Se oculta únicamente la fila activa sin acceso a Meta si existe otra desconectada
del mismo teléfono normalizado. No se borran canales, secretos, mensajes ni
conversaciones ni se cambia el enrutado. Recuento real posterior de los dos
canales de InvictaRent: 19 conversaciones y 528 mensajes, sin cambios.
Sin nuevas rutas, permisos ni RLS; mismos controles y familias del monitor.
Pruebas helpers/Realtime/conexión y build web con seguridad correctos; protecciones
HTTP y denegación anónima/de conectores verificadas en el dominio público.
Backup modo 600: `/var/backups/automanize/seendy-numero-unico-20261127/entries-before.tar.gz`
(entradas y manifiesto; los assets anteriores se conservan). Evidencias locales:
`output/seendy-numero-unico-20261127/` fuera de los recursos públicos. Sin instalador.

## Guía de conexión para el cliente — 27 noviembre 2026

Release `crm-seendy-guia-cliente-20261127`, fuente Seendy
`f637a70350456e9ef573dd39d809a16ff4a85245` (app #133, integrado en main).
Preparada sobre la release pública `crm-seendy-conexion-guiada-20261126`:
solo cambia la entrada Seendy y su JS con hash. Se conservan los documentos
de entrada del CRM, sus hashes y los recursos anteriores. El manifiesto incluye
125 archivos y mantiene la fuente base del CRM por separado.

El cliente ve desde el inicio seis pasos para conectar su propio número de
WhatsApp Business usando su cuenta de Meta y su móvil. El permiso se describe
como administrador de su empresa en Nize. No cambia la autorización de servidor,
datos, RLS, proveedores ni rutas; siguen las familias Supabase ya documentadas.
No se autoriza Meta por el cliente ni se envían mensajes. Sin instalador nuevo.

Activa y verificada el 27/11/2026 a las 10:08 Europe/Madrid en
`https://automanize.com/app/`, runtime `7f0b790`. Los 125 archivos coinciden en
origen y dominio público (HTML tras retirar la inyección observada de Cloudflare).
Auditoría CRM → iframe con APIs sintéticas: seis pasos visibles antes de abrir
el asistente, borrador conservado, temas, ampliación y móvil; cero errores y cero
mutaciones reales. Internos/maps 404, GPTBot 403, rutas legítimas 200, HTML
no-cache/noindex y denegación anónima/de conectores conservados.

Pruebas de conexión servidor/UI/workspace y build web con controles previos
correctos. Política HTTP real de Caddy verificada en el VPS. Backup previo con
modo 600 en `/var/backups/automanize/seendy-guia-cliente-20261127/app-before.tar.gz`.
Evidencias locales en `output/seendy-cliente-20261127/` del workspace, fuera de
los archivos públicos. El checkout VPS conserva sus archivos ajenos e históricos.

## Guided WhatsApp authorization — 2026-11-26

Published and verified at 23:35 Europe/Madrid on 2026-11-26:
release `crm-seendy-conexion-guiada-20261126`. Only Seendy HTML and its
hashed JS/CSS change. The main CRM entry and `renderer-web.html` retain their
previous hashes from `crm-seendy-sin-acceso-20261126b` (base app source `8a9dea01`).
`release.json` retains the CRM base `sourceCommit` and adds `seendySourceCommit`
`fc40a9727e69ecb5e162ab54c1db139cb1c002b4`; 124 resources are versioned, including
the previous runtime assets. This is a composite release, not a full CRM rebuild.

Seendy offers prerequisites, Meta authorization and step-specific errors without
copying tokens. Its inbox drafts and final authorization/import result survive
navigation and Realtime updates. The server rollout preserves deployed connector
token rejection and background WhatsApp template copying. It updates the two
existing Edge Functions and applies `sql_seendy_reconexion_verificada.sql`, keeping
authorized disconnection and requiring verified signup for reactivation.

Local UI/WorkspaceApp/handler checks, app security, both builds, and real Caddy
HTTP policy tests passed. Source PRs: automanize-app#130 and #131. Workspace
documentation: martinmunozb/Automanize#81. No new routes, tables or providers; the
existing Supabase monitor route families apply. No WhatsApp test is sent and the
customer must authorize Meta personally. No desktop installer is published here.

Runtime `aeaadaf` was activated assets first, preserving all historical assets and
unrelated VPS files. All 124 origin and public resources match the manifest
(HTML verified after removing only the observed Cloudflare challenge injection).
The real CRM→iframe audit, with synthetic API responses, verifies the menu and
guide, disabled preparation until confirmation, draft retention, dark/light,
expanded view and mobile with zero errors and zero real mutations. Supabase rejects
anonymous and connector-token HTTP calls; CORS and 12 rolled-back SQL permission
checks passed against the active migration. Internal files/maps remain 404,
GPTBot 403, legitimate routes 200 and HTML no-cache/noindex.
Active functions: embedded-signup v18 and ensure-workspace v19. Database migration
`seendy_reconexion_verificada_20261126` applied, with effective grants/search_path
and RLS verified. Previous web backup (mode 600):
`/var/backups/automanize/seendy-conexion-guiada-20261126/app-before.tar.gz`.

## Seendy y Resumen propio — 2026-11-24

Release `crm-seendy-resumen-20261124`, fuente de aplicación `074277f`, sobre
`crm-bancos-propietario-20261124`. La bandeja de Seendy aprovecha la altura
disponible en portátiles. Resumen propio incorpora la descarga por inmueble
y meses, muestra la fórmula del margen y retira los bloques duplicados.

Activa en automanize.com desde el commit web `d0dc860`. Se verificaron los 119
recursos en el origen, 115 hashes por HTTPS, el panel interno y Seendy en el CRM
público con datos ficticios. La versión anterior se conserva en `9258b9b`.

La migración de gastos recurrentes `20261124180957` se aplicó antes de publicar
el panel interno. La primera ejecución programada finalizó correctamente a
las 19:15 de Madrid. Ver `panel-interno-finanzas.md`.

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

## Bancos con despliegue gradual — 2026-11-23

Release `crm-bancos-20261123`, app source `d56b1e3bda2e51d2c829910d3d61e2f547a491e0`
(`deploy/banking-real-test-20261120` = `crm-planes-20261120` + Bancos). Parte de
`release/precios-conexion-ia-20261120`, así que conserva planes y precios. Bancos
(Finanzas) solo aparece al admin de las empresas de la lista del CRM
(`puedeUsarBancos`, hoy la empresa propia); el backend aplica la misma lista con
`BANKING_TENANT_IDS`. Sin cambios de base de datos en esta publicación (028/029 ya
estaban). La rama web `deploy/banking-real-test-20261120` queda superada.

## Igdrasil Sandbox para InvictaRent — 2 diciembre 2026

Activa como `crm-igdrasil-invicta-20261202`, fuente `95a0d62` (app rama
`chore/crm-igdrasil-invicta-20261202` = `2cac824` + Igdrasil). En InvictaRent,
Finanzas → Bancos muestra Igdrasil Sandbox contra `backend.automanize.com`
(imagen `automanize-backend:igdrasil-invicta-20261202`, solo ese tenant).
Conserva la vista Agrupada. Copia previa en
`/var/backups/automanize/igdrasil-invicta-20261202/web-before.tar.gz`.

## Idealista en GoRoom (15 de diciembre de 2026)

La release `crm-idealista-respuestas-20261215` parte de la versión con tiempo
real. Añade el interruptor de respuesta automática en Gmail para Idealista
y la confirmación escrita de desconexión. Los avisos en espera muestran
si la respuesta está pausada o la plantilla de Meta sigue pendiente.
