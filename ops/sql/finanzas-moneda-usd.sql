-- Gastos e ingresos en dólares en el panel interno. `importe` sigue en euros
-- (totales y balance no cambian); en USD se guardan además el importe original
-- y el cambio aplicado: el del BCE de la fecha del movimiento (el último día
-- hábil publicado en o antes de esa fecha). Requiere finanzas-recurrencias-ingresos.sql.
begin;

-- Dólares por 1 euro, según el BCE (vía api.frankfurter.dev, sin datos personales).
create table finanazas_nize.tipos_cambio (
  fecha date primary key,
  usd_por_eur numeric(12,6) not null check (usd_por_eur > 0)
);
-- Peticiones HTTP de pg_net pendientes de leer.
create table finanazas_nize.tipos_cambio_peticiones (
  id bigint primary key,
  created_at timestamptz not null default now()
);
alter table finanazas_nize.tipos_cambio enable row level security;
alter table finanazas_nize.tipos_cambio_peticiones enable row level security;
revoke all on finanazas_nize.tipos_cambio, finanazas_nize.tipos_cambio_peticiones
  from public, anon, authenticated, service_role;

alter table finanazas_nize.gastos
  add column moneda text not null default 'EUR' check (moneda in ('EUR', 'USD')),
  add column importe_original numeric(12,2),
  add column tipo_cambio numeric(12,6);
alter table finanazas_nize.ingresos
  add column moneda text not null default 'EUR' check (moneda in ('EUR', 'USD')),
  add column importe_original numeric(12,2),
  add column tipo_cambio numeric(12,6);
-- En las series, `importe` está en la moneda de la serie y cada cuota se
-- convierte con el cambio de su fecha.
alter table finanazas_nize.gastos_recurrencias
  add column moneda text not null default 'EUR' check (moneda in ('EUR', 'USD'));

-- Importe en euros de p_importe (en p_moneda) a fecha p_fecha.
create function finanazas_nize.importe_eur(
  p_moneda text, p_importe numeric, p_fecha date,
  out importe numeric, out importe_original numeric, out tipo_cambio numeric
)
language plpgsql
stable
set search_path = ''
as $$
begin
  if coalesce(p_moneda, 'EUR') = 'EUR' then
    importe := p_importe;
    return;
  end if;
  if p_moneda <> 'USD' then
    raise exception 'Moneda no válida.' using errcode = '22023';
  end if;
  select t.usd_por_eur into tipo_cambio from finanazas_nize.tipos_cambio t
  where t.fecha <= p_fecha order by t.fecha desc limit 1;
  if tipo_cambio is null then
    raise exception 'No hay cambio dólar/euro para el %.', p_fecha using errcode = 'P0002';
  end if;
  importe_original := p_importe;
  importe := round(p_importe / tipo_cambio, 2);
end;
$$;
revoke all on function finanazas_nize.importe_eur(text, numeric, date) from public, anon, authenticated, service_role;

-- Cron: guarda las respuestas recibidas y pide el cambio del día.
create function finanazas_nize.actualizar_tipo_cambio()
returns void
language plpgsql
set search_path = ''
as $$
declare
  r record;
begin
  for r in
    select p.id, h.status_code, h.content
    from finanazas_nize.tipos_cambio_peticiones p join net._http_response h on h.id = p.id
  loop
    begin
      if r.status_code = 200 then
        insert into finanazas_nize.tipos_cambio (fecha, usd_por_eur)
        values ((r.content::jsonb ->> 'date')::date, (r.content::jsonb -> 'rates' ->> 'USD')::numeric)
        on conflict (fecha) do update set usd_por_eur = excluded.usd_por_eur;
      end if;
    exception when others then
      null; -- Respuesta inesperada: se vuelve a pedir en la próxima ejecución.
    end;
    delete from finanazas_nize.tipos_cambio_peticiones where id = r.id;
  end loop;
  delete from finanazas_nize.tipos_cambio_peticiones where created_at < now() - interval '1 day';
  insert into finanazas_nize.tipos_cambio_peticiones (id)
  select net.http_get('https://api.frankfurter.dev/v1/latest?from=EUR&to=USD');
end;
$$;
revoke all on function finanazas_nize.actualizar_tipo_cambio() from public, anon, authenticated, service_role;

select cron.schedule('finanzas-tipo-cambio', '7 * * * *', 'select finanazas_nize.actualizar_tipo_cambio()');

-- Las cuotas de series en USD se convierten con el cambio de su fecha.
create or replace function finanazas_nize.generar_gastos_vencidos(p_hasta date, p_id uuid default null)
returns void
language plpgsql
set search_path = ''
as $$
declare
  serie finanazas_nize.gastos_recurrencias%rowtype;
  c record;
  v_factura_url text;
  v_factura_nombre text;
begin
  for serie in
    select r.* from finanazas_nize.gastos_recurrencias r
    where r.proxima_fecha <= p_hasta and (p_id is null or r.id = p_id)
    order by r.proxima_fecha, r.id
    for update skip locked
  loop
    while serie.proxima_fecha is not null and serie.proxima_fecha <= p_hasta loop
      v_factura_url := case when serie.siguiente_indice = 0 then serie.factura_url end;
      v_factura_nombre := case when serie.siguiente_indice = 0 then serie.factura_nombre end;
      select * into c from finanazas_nize.importe_eur(serie.moneda, serie.importe, serie.proxima_fecha);

      if serie.clase = 'ingreso' then
        insert into finanazas_nize.ingresos (
          nombre, tipo, importe, moneda, importe_original, tipo_cambio, fecha, notas, factura_url, factura_nombre,
          creado_por, creado_por_email, creado_por_nombre, recurrencia_id
        ) values (
          serie.nombre, serie.tipo, c.importe, serie.moneda, c.importe_original, c.tipo_cambio, serie.proxima_fecha,
          serie.notas, v_factura_url, v_factura_nombre,
          serie.creado_por, serie.creado_por_email, serie.creado_por_nombre, serie.id
        );
      else
        insert into finanazas_nize.gastos (
          nombre, tipo, importe, moneda, importe_original, tipo_cambio, fecha, notas, factura_url, factura_nombre,
          creado_por, creado_por_email, creado_por_nombre, recurrencia_id
        ) values (
          serie.nombre, serie.tipo, c.importe, serie.moneda, c.importe_original, c.tipo_cambio, serie.proxima_fecha,
          serie.notas, v_factura_url, v_factura_nombre,
          serie.creado_por, serie.creado_por_email, serie.creado_por_nombre, serie.id
        );
      end if;

      serie.siguiente_indice := serie.siguiente_indice + 1;
      serie.proxima_fecha := case
        when serie.siguiente_indice >= serie.repeticiones then null
        else finanazas_nize.fecha_ocurrencia(serie.fecha_inicio, serie.frecuencia, serie.siguiente_indice)
      end;
    end loop;

    update finanazas_nize.gastos_recurrencias
    set siguiente_indice = serie.siguiente_indice, proxima_fecha = serie.proxima_fecha
    where id = serie.id;
  end loop;
end;
$$;

-- Guardar un gasto o ingreso suelto: p_importe va en p_moneda.
drop function public.finanzas_upsert_gasto(uuid, text, text, numeric, date, text, text, text);
drop function public.finanzas_upsert_ingreso(uuid, text, text, numeric, date, text, text, text);

create function public.finanzas_upsert_gasto(
  p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_fecha date,
  p_notas text, p_factura_url text, p_factura_nombre text, p_moneda text default 'EUR'
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c record;
  v_admin_nombre text;
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  select * into c from finanazas_nize.importe_eur(p_moneda, p_importe, p_fecha);
  select a.nombre into v_admin_nombre from finanazas_nize.admins a where a.user_id = auth.uid();

  if p_id is null then
    insert into finanazas_nize.gastos (
      nombre, tipo, importe, moneda, importe_original, tipo_cambio, fecha, notas, factura_url, factura_nombre,
      creado_por, creado_por_email, creado_por_nombre
    ) values (
      p_nombre, coalesce(btrim(p_tipo), ''), c.importe, coalesce(p_moneda, 'EUR'), c.importe_original, c.tipo_cambio,
      p_fecha, p_notas, p_factura_url, p_factura_nombre, auth.uid(), auth.email(), v_admin_nombre
    );
  else
    update finanazas_nize.gastos g set
      nombre = p_nombre, tipo = coalesce(btrim(p_tipo), ''), importe = c.importe, moneda = coalesce(p_moneda, 'EUR'),
      importe_original = c.importe_original, tipo_cambio = c.tipo_cambio, fecha = p_fecha,
      notas = p_notas, factura_url = p_factura_url, factura_nombre = p_factura_nombre
    where g.id = p_id;
  end if;
end;
$$;

create function public.finanzas_upsert_ingreso(
  p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_fecha date,
  p_notas text, p_factura_url text, p_factura_nombre text, p_moneda text default 'EUR'
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c record;
  v_admin_nombre text;
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  select * into c from finanazas_nize.importe_eur(p_moneda, p_importe, p_fecha);
  select a.nombre into v_admin_nombre from finanazas_nize.admins a where a.user_id = auth.uid();

  if p_id is null then
    insert into finanazas_nize.ingresos (
      nombre, tipo, importe, moneda, importe_original, tipo_cambio, fecha, notas, factura_url, factura_nombre,
      creado_por, creado_por_email, creado_por_nombre
    ) values (
      p_nombre, coalesce(btrim(p_tipo), ''), c.importe, coalesce(p_moneda, 'EUR'), c.importe_original, c.tipo_cambio,
      p_fecha, p_notas, p_factura_url, p_factura_nombre, auth.uid(), auth.email(), v_admin_nombre
    );
  else
    update finanazas_nize.ingresos i set
      nombre = p_nombre, tipo = coalesce(btrim(p_tipo), ''), importe = c.importe, moneda = coalesce(p_moneda, 'EUR'),
      importe_original = c.importe_original, tipo_cambio = c.tipo_cambio, fecha = p_fecha,
      notas = p_notas, factura_url = p_factura_url, factura_nombre = p_factura_nombre
    where i.id = p_id;
  end if;
end;
$$;

-- Series: moneda al crear y al editar (null = mantener la actual).
drop function public.finanzas_programar_recurrencia(text, uuid, text, text, numeric, date, text, text, text, text, integer);
create function public.finanzas_programar_recurrencia(
  p_clase text, p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_fecha date,
  p_notas text, p_factura_url text, p_factura_nombre text,
  p_frecuencia text, p_repeticiones integer, p_moneda text default 'EUR'
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_usuario uuid := auth.uid();
  v_nombre text;
begin
  if v_usuario is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  if p_clase not in ('gasto', 'ingreso') then
    raise exception 'Tipo de recurrencia no válido.' using errcode = '22023';
  end if;
  -- El tipo es opcional: se guarda vacío.
  if nullif(btrim(p_nombre), '') is null then
    raise exception 'Completa el nombre.' using errcode = '22023';
  end if;
  -- Falla antes de guardar si no hay cambio para la fecha.
  perform finanazas_nize.importe_eur(p_moneda, p_importe, p_fecha);

  select a.nombre into v_nombre from finanazas_nize.admins a where a.user_id = v_usuario;

  -- Reintentar con el mismo id no duplica la serie.
  insert into finanazas_nize.gastos_recurrencias (
    id, clase, nombre, tipo, importe, moneda, fecha_inicio, frecuencia, repeticiones, notas,
    factura_url, factura_nombre, creado_por, creado_por_email, creado_por_nombre, proxima_fecha
  ) values (
    p_id, p_clase, btrim(p_nombre), coalesce(btrim(p_tipo), ''), p_importe, coalesce(p_moneda, 'EUR'), p_fecha,
    p_frecuencia, p_repeticiones, p_notas,
    p_factura_url, p_factura_nombre, v_usuario, auth.email(), v_nombre, p_fecha
  ) on conflict (id) do nothing;

  if not exists (
    select 1 from finanazas_nize.gastos_recurrencias
    where id = p_id and creado_por = v_usuario and clase = p_clase
  ) then
    raise exception 'No autorizado' using errcode = '42501';
  end if;

  perform finanazas_nize.generar_gastos_vencidos((now() at time zone 'Europe/Madrid')::date, p_id);
end;
$$;

drop function public.finanzas_update_recurrencia(uuid, text, text, numeric, text, integer, date, text, boolean);
create function public.finanzas_update_recurrencia(
  p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_notas text,
  p_repeticiones integer, p_fecha date, p_frecuencia text, p_aplicar_registradas boolean,
  p_moneda text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  serie finanazas_nize.gastos_recurrencias%rowtype;
  v_inicio date;
  v_frecuencia text;
  v_moneda text;
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  if nullif(btrim(p_nombre), '') is null or p_importe is null or p_importe < 0 then
    raise exception 'Completa nombre e importe.' using errcode = '22023';
  end if;
  if p_repeticiones < 2 or p_repeticiones > 60 then
    raise exception 'Las repeticiones deben estar entre 2 y 60.' using errcode = '22023';
  end if;

  select * into serie from finanazas_nize.gastos_recurrencias where id = p_id for update;
  if not found then
    raise exception 'La recurrencia ya no existe.' using errcode = 'P0002';
  end if;
  if p_repeticiones < serie.siguiente_indice then
    raise exception 'Ya hay % cuotas registradas: las repeticiones no pueden ser menos.', serie.siguiente_indice
      using errcode = '22023';
  end if;

  v_moneda := coalesce(p_moneda, serie.moneda);
  v_inicio := serie.fecha_inicio;
  v_frecuencia := serie.frecuencia;
  if serie.siguiente_indice = 0 then
    v_inicio := coalesce(p_fecha, serie.fecha_inicio);
    v_frecuencia := coalesce(p_frecuencia, serie.frecuencia);
  elsif (p_fecha is not null and p_fecha <> serie.fecha_inicio)
     or (p_frecuencia is not null and p_frecuencia <> serie.frecuencia) then
    raise exception 'La fecha inicial y la frecuencia no se pueden cambiar con cuotas ya registradas.'
      using errcode = '22023';
  end if;
  perform finanazas_nize.importe_eur(v_moneda, p_importe, v_inicio);

  update finanazas_nize.gastos_recurrencias set
    nombre = btrim(p_nombre), tipo = coalesce(btrim(p_tipo), ''), importe = p_importe, moneda = v_moneda,
    notas = nullif(btrim(p_notas), ''),
    repeticiones = p_repeticiones, fecha_inicio = v_inicio, frecuencia = v_frecuencia,
    proxima_fecha = case
      when detenida_at is not null or siguiente_indice >= p_repeticiones then null
      else finanazas_nize.fecha_ocurrencia(v_inicio, v_frecuencia, siguiente_indice)
    end
  where id = p_id;

  -- Las cuotas registradas se recalculan con el cambio de su propia fecha.
  if p_aplicar_registradas then
    update finanazas_nize.gastos g set nombre = btrim(p_nombre), tipo = coalesce(btrim(p_tipo), ''),
      moneda = v_moneda, notas = nullif(btrim(p_notas), ''),
      importe = (finanazas_nize.importe_eur(v_moneda, p_importe, g.fecha)).importe,
      importe_original = (finanazas_nize.importe_eur(v_moneda, p_importe, g.fecha)).importe_original,
      tipo_cambio = (finanazas_nize.importe_eur(v_moneda, p_importe, g.fecha)).tipo_cambio
    where recurrencia_id = p_id;
    update finanazas_nize.ingresos i set nombre = btrim(p_nombre), tipo = coalesce(btrim(p_tipo), ''),
      moneda = v_moneda, notas = nullif(btrim(p_notas), ''),
      importe = (finanazas_nize.importe_eur(v_moneda, p_importe, i.fecha)).importe,
      importe_original = (finanazas_nize.importe_eur(v_moneda, p_importe, i.fecha)).importe_original,
      tipo_cambio = (finanazas_nize.importe_eur(v_moneda, p_importe, i.fecha)).tipo_cambio
    where recurrencia_id = p_id;
  end if;

  perform finanazas_nize.generar_gastos_vencidos((now() at time zone 'Europe/Madrid')::date, p_id);
end;
$$;

drop function public.finanzas_list_recurrencias();
create function public.finanzas_list_recurrencias()
returns table (
  id uuid, clase text, nombre text, tipo text, importe numeric, moneda text, fecha_inicio date,
  frecuencia text, repeticiones integer, registradas integer, proxima_fecha date,
  notas text, creado_por_nombre text, creado_por_email text, created_at timestamptz, detenida_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  return query
    select r.id, r.clase, r.nombre, r.tipo, r.importe, r.moneda, r.fecha_inicio, r.frecuencia, r.repeticiones,
           r.siguiente_indice, r.proxima_fecha, r.notas, r.creado_por_nombre, r.creado_por_email,
           r.created_at, r.detenida_at
    from finanazas_nize.gastos_recurrencias r
    order by (r.proxima_fecha is null), r.proxima_fecha, r.created_at desc;
end;
$$;

drop function public.finanzas_list_gastos();
create function public.finanzas_list_gastos()
returns table(id uuid, nombre text, tipo text, importe numeric, fecha date, factura_url text, factura_nombre text,
              notas text, creado_por uuid, creado_por_email text, creado_por_nombre text, created_at timestamptz,
              recurrencia_id uuid, moneda text, importe_original numeric, tipo_cambio numeric)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_finanzas_admin() then raise exception 'No autorizado'; end if;
  return query
    select g.id, g.nombre, g.tipo, g.importe, g.fecha, g.factura_url, g.factura_nombre,
           g.notas, g.creado_por, g.creado_por_email, g.creado_por_nombre, g.created_at, g.recurrencia_id,
           g.moneda, g.importe_original, g.tipo_cambio
    from finanazas_nize.gastos g
    order by g.fecha desc, g.created_at desc;
end;
$$;

drop function public.finanzas_list_ingresos();
create function public.finanzas_list_ingresos()
returns table(id uuid, nombre text, tipo text, importe numeric, fecha date, factura_url text, factura_nombre text,
              notas text, creado_por uuid, creado_por_email text, creado_por_nombre text, created_at timestamptz,
              recurrencia_id uuid, moneda text, importe_original numeric, tipo_cambio numeric)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_finanzas_admin() then raise exception 'No autorizado'; end if;
  return query
    select i.id, i.nombre, i.tipo, i.importe, i.fecha, i.factura_url, i.factura_nombre,
           i.notas, i.creado_por, i.creado_por_email, i.creado_por_nombre, i.created_at, i.recurrencia_id,
           i.moneda, i.importe_original, i.tipo_cambio
    from finanazas_nize.ingresos i
    order by i.fecha desc, i.created_at desc;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'public.finanzas_upsert_gasto(uuid, text, text, numeric, date, text, text, text, text)',
    'public.finanzas_upsert_ingreso(uuid, text, text, numeric, date, text, text, text, text)',
    'public.finanzas_programar_recurrencia(text, uuid, text, text, numeric, date, text, text, text, text, integer, text)',
    'public.finanzas_update_recurrencia(uuid, text, text, numeric, text, integer, date, text, boolean, text)',
    'public.finanzas_list_recurrencias()',
    'public.finanzas_list_gastos()',
    'public.finanzas_list_ingresos()'
  ] loop
    execute format('revoke all on function %s from public, anon, authenticated, service_role', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end;
$$;

-- Primera lectura del cambio; el histórico se carga aparte (ver docs/panel-interno-finanzas.md).
select finanazas_nize.actualizar_tipo_cambio();

commit;
