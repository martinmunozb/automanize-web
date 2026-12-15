# Seguridad y documentación

Consultar `docs/general.md`, la ficha de la funcionalidad,
`docs/CLIENT_SECURITY.md` y `docs/CRM_DEPLOYMENT.md` antes de modificar la web.
En el workspace completo también se aplican `../AGENTS.md` y
`../docs/SEGURIDAD_CLIENTES.md`.

Toda funcionalidad nueva conserva las protecciones y los flujos legítimos de
web/demo/CRM. Revisar acceso público o autenticado, datos expuestos, autorización
por tenant y cobertura del monitor. Una ruta HTTP nueva no queda vigilada por el
monitor de Supabase solo por estar en esta web; documentar su cobertura real.
No incluir secretos, documentación interna ni sourcemaps en los archivos servidos.

Producción usa Caddy: los cambios en `_headers`/Netlify no activan controles en
el VPS. No bloquear formularios por token, OAuth, pagos ni recursos legítimos al
ampliar las restricciones. Ejecutar `node --test tests/security-policy.test.cjs`
con `CADDY_BIN` configurado y `node scripts/check-crm-release.mjs`.
Probar también los flujos afectados y actualizar su documentación. Conservar
íntegro el manifiesto y los hashes de la release CRM al cambiar otros archivos.

## Acceso a datos: siempre por endpoint (norma del 15/12/2026)

Ningún cliente consulta tablas ni funciones de Supabase directamente (`supabase.from`,
`.rpc`, `fetch` a `/rest/v1`). Esto vale para el CRM web y de escritorio, la app móvil,
las páginas públicas y los scripts. Todo pasa por endpoints del backend:
`/webhook/crm-api/*` (sesión del usuario, con RLS), `/webhook/crm-api/seendy/*`,
`/webhook/crm-api/publico/v1/*` (lista cerrada) u otra ruta `/webhook/*`.
- Una tabla, función o pantalla nueva necesita antes su endpoint. Puede ser propio
  o una entrada en `src/crmApi/tablas.js`, `rpc.js` o `publico.js` del backend.
  El backend se despliega siempre antes que el cliente.
- No se opera con SQL a mano en el editor de Supabase: ni altas, ni cambios de
  datos, ni configuración de empresas. Si hace falta, se crea un endpoint de
  administración (superadministrador). El SQL solo se usa en migraciones de esquema
  versionadas y revisadas (tablas, RLS, permisos), nunca para tocar datos de clientes.
- Excepciones: inicio de sesión (`supabase.auth`), Storage, Realtime y funciones Edge.
- La prueba `npm run test:security` del CRM falla si aparece una consulta directa.
  Rutas y diseño: `automanize-backend/docs/crm-api.md`.
