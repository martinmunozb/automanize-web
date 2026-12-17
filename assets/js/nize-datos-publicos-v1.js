// Las páginas de la web ya no llaman a la base de datos (PostgREST de Supabase)
// directamente: pasan por el backend de Nize, que solo deja usar las tablas y
// funciones de su lista (automanize-backend src/crmApi/publico.js).
// nizeFetchDatos(url, init) acepta las mismas URL que antes
// (https://<proyecto>.supabase.co/rest/v1/...) y sirve como `global.fetch` de
// supabase-js: auth y storage siguen yendo a Supabase tal cual.
// El fichero se sirve como inmutable: para cambiarlo, crea una versión nueva (-v2).
(function () {
  var PROXY = 'https://backend.automanize.com/webhook/crm-api/publico/v1/';
  var REST = '/rest/v1/';

  function nizeFetchDatos(input, init) {
    init = init || {};
    var url = typeof input === 'string' ? input : (input && input.url) || String(input);
    var u = new URL(url, window.location.href);
    if (!/\.supabase\.co$/.test(u.hostname) || u.pathname.indexOf(REST) !== 0) return fetch(input, init);

    var destino = new URL(PROXY + u.pathname.slice(REST.length));
    u.searchParams.forEach(function (v, k) { destino.searchParams.append(k, v); });
    var h = new Headers(init.headers || (typeof input === 'object' && input.headers) || undefined);
    var perfil = h.get('content-profile') || h.get('accept-profile');
    if (perfil && perfil !== 'public') destino.searchParams.set('__perfil', perfil);
    if (h.get('prefer')) destino.searchParams.set('__prefer', h.get('prefer'));
    if ((h.get('accept') || '').indexOf('vnd.pgrst.object') !== -1) destino.searchParams.set('__objeto', '1');
    if (h.get('range')) destino.searchParams.set('__rango', h.get('range'));

    // Solo Content-Type y Authorization: el backend no admite más cabeceras de otro dominio.
    var cabeceras = {};
    if (h.get('authorization')) cabeceras.Authorization = h.get('authorization');
    if (init.body !== undefined && init.body !== null) cabeceras['Content-Type'] = 'application/json';
    return fetch(destino.toString(), {
      method: init.method || 'GET',
      headers: cabeceras,
      body: init.body,
      keepalive: init.keepalive,
      signal: init.signal,
    });
  }

  window.nizeFetchDatos = nizeFetchDatos;
})();
