-- Recurrencias de gastos e ingresos del panel interno: registro por vencimiento,
-- edición, detener/reanudar y deshacer la serie con sus cuotas registradas.
begin;

alter table finanazas_nize.gastos_recurrencias
  add column clase text not null default 'gasto' check (clase in ('gasto', 'ingreso')),
  add column created_at timestamptz not null default now(),
  add column detenida_at timestamptz;

-- Sin repeticiones (null) la serie no termina: sigue hasta que se detenga
-- (indice >= null no es cierto, así que nunca se da por terminada).
alter table finanazas_nize.gastos_recurrencias alter column repeticiones drop not null;

alter table finanazas_nize.gastos
  add column recurrencia_id uuid references finanazas_nize.gastos_recurrencias(id) on delete set null;
alter table finanazas_nize.ingresos
  add column recurrencia_id uuid references finanazas_nize.gastos_recurrencias(id) on delete set null;
create index gastos_recurrencia_id_idx on finanazas_nize.gastos (recurrencia_id) where recurrencia_id is not null;
create index ingresos_recurrencia_id_idx on finanazas_nize.ingresos (recurrencia_id) where recurrencia_id is not null;

-- Fecha de la ocurrencia i (0 = la inicial). Se calcula desde la fecha inicial
-- para recuperar el día 31 tras un mes corto.
create function finanazas_nize.fecha_ocurrencia(p_inicio date, p_frecuencia text, p_indice integer)
returns date
language sql
immutable
set search_path = ''
as $$
  select case
    when p_frecuencia = 'semanal' then p_inicio + 7 * p_indice
    when p_frecuencia = 'quincenal' then p_inicio + 14 * p_indice
    when p_frecuencia = 'anual' then (p_inicio + make_interval(years => p_indice))::date
    else (p_inicio + make_interval(months => p_indice))::date
  end
$$;
revoke all on function finanazas_nize.fecha_ocurrencia(date, text, integer) from public, anon, authenticated, service_role;

create or replace function finanazas_nize.generar_gastos_vencidos(p_hasta date, p_id uuid default null)
returns void
language plpgsql
set search_path = ''
as $$
declare
  serie finanazas_nize.gastos_recurrencias%rowtype;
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

      if serie.clase = 'ingreso' then
        insert into finanazas_nize.ingresos (
          nombre, tipo, importe, fecha, notas, factura_url, factura_nombre,
          creado_por, creado_por_email, creado_por_nombre, recurrencia_id
        ) values (
          serie.nombre, serie.tipo, serie.importe, serie.proxima_fecha, serie.notas,
          v_factura_url, v_factura_nombre,
          serie.creado_por, serie.creado_por_email, serie.creado_por_nombre, serie.id
        );
      else
        insert into finanazas_nize.gastos (
          nombre, tipo, importe, fecha, notas, factura_url, factura_nombre,
          creado_por, creado_por_email, creado_por_nombre, recurrencia_id
        ) values (
          serie.nombre, serie.tipo, serie.importe, serie.proxima_fecha, serie.notas,
          v_factura_url, v_factura_nombre,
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

create function public.finanzas_programar_recurrencia(
  p_clase text, p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_fecha date,
  p_notas text, p_factura_url text, p_factura_nombre text,
  p_frecuencia text, p_repeticiones integer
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

  select a.nombre into v_nombre from finanazas_nize.admins a where a.user_id = v_usuario;

  -- Reintentar con el mismo id no duplica la serie.
  insert into finanazas_nize.gastos_recurrencias (
    id, clase, nombre, tipo, importe, fecha_inicio, frecuencia, repeticiones, notas,
    factura_url, factura_nombre, creado_por, creado_por_email, creado_por_nombre, proxima_fecha
  ) values (
    p_id, p_clase, btrim(p_nombre), coalesce(btrim(p_tipo), ''), p_importe, p_fecha, p_frecuencia, p_repeticiones, p_notas,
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

-- Compatibilidad con páginas abiertas antes de esta versión.
create or replace function public.finanzas_programar_gasto(
  p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_fecha date,
  p_notas text, p_factura_url text, p_factura_nombre text,
  p_frecuencia text, p_repeticiones integer
)
returns void
language sql
security invoker
set search_path = ''
as $$
  select public.finanzas_programar_recurrencia(
    'gasto', p_id, p_nombre, p_tipo, p_importe, p_fecha, p_notas,
    p_factura_url, p_factura_nombre, p_frecuencia, p_repeticiones
  )
$$;

create function public.finanzas_list_recurrencias()
returns table (
  id uuid, clase text, nombre text, tipo text, importe numeric, fecha_inicio date,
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
    select r.id, r.clase, r.nombre, r.tipo, r.importe, r.fecha_inicio, r.frecuencia, r.repeticiones,
           r.siguiente_indice, r.proxima_fecha, r.notas, r.creado_por_nombre, r.creado_por_email,
           r.created_at, r.detenida_at
    from finanazas_nize.gastos_recurrencias r
    order by (r.proxima_fecha is null), r.proxima_fecha, r.created_at desc;
end;
$$;

-- Edita la serie. Las cuotas futuras usan los nuevos datos; con p_aplicar_registradas
-- también se corrigen nombre, tipo, importe y notas de las ya registradas.
-- Fecha inicial y frecuencia solo se cambian mientras no haya cuotas registradas.
create function public.finanzas_update_recurrencia(
  p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_notas text,
  p_repeticiones integer, p_fecha date, p_frecuencia text, p_aplicar_registradas boolean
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

  update finanazas_nize.gastos_recurrencias set
    nombre = btrim(p_nombre), tipo = coalesce(btrim(p_tipo), ''), importe = p_importe, notas = nullif(btrim(p_notas), ''),
    repeticiones = p_repeticiones, fecha_inicio = v_inicio, frecuencia = v_frecuencia,
    proxima_fecha = case
      when detenida_at is not null or siguiente_indice >= p_repeticiones then null
      else finanazas_nize.fecha_ocurrencia(v_inicio, v_frecuencia, siguiente_indice)
    end
  where id = p_id;

  if p_aplicar_registradas then
    update finanazas_nize.gastos set nombre = btrim(p_nombre), tipo = coalesce(btrim(p_tipo), ''), importe = p_importe,
      notas = nullif(btrim(p_notas), '') where recurrencia_id = p_id;
    update finanazas_nize.ingresos set nombre = btrim(p_nombre), tipo = coalesce(btrim(p_tipo), ''), importe = p_importe,
      notas = nullif(btrim(p_notas), '') where recurrencia_id = p_id;
  end if;

  perform finanazas_nize.generar_gastos_vencidos((now() at time zone 'Europe/Madrid')::date, p_id);
end;
$$;

-- Detiene la serie: no se registran más cuotas y se conservan las ya registradas.
create function public.finanzas_detener_recurrencia(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  update finanazas_nize.gastos_recurrencias
  set proxima_fecha = null, detenida_at = coalesce(detenida_at, now())
  where id = p_id;
end;
$$;

-- Deshace «Detener»: vuelve a programar las cuotas pendientes y registra las vencidas.
create function public.finanzas_reanudar_recurrencia(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  update finanazas_nize.gastos_recurrencias
  set detenida_at = null,
      proxima_fecha = case when siguiente_indice >= repeticiones then null
        else finanazas_nize.fecha_ocurrencia(fecha_inicio, frecuencia, siguiente_indice) end
  where id = p_id;
  perform finanazas_nize.generar_gastos_vencidos((now() at time zone 'Europe/Madrid')::date, p_id);
end;
$$;

-- Deshace la recurrencia entera: borra la serie y las cuotas que registró.
-- Devuelve las rutas de factura para que el panel las quite del almacenamiento.
create function public.finanzas_eliminar_recurrencia(p_id uuid)
returns setof text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_rutas text[] := '{}';
begin
  if auth.uid() is null or not public.is_finanzas_admin() then
    raise exception 'No autorizado' using errcode = '42501';
  end if;
  select coalesce(array_agg(u), '{}') into v_rutas from (
    select factura_url u from finanazas_nize.gastos where recurrencia_id = p_id and factura_url is not null
    union select factura_url from finanazas_nize.ingresos where recurrencia_id = p_id and factura_url is not null
    union select factura_url from finanazas_nize.gastos_recurrencias where id = p_id and factura_url is not null
  ) x;
  delete from finanazas_nize.gastos where recurrencia_id = p_id;
  delete from finanazas_nize.ingresos where recurrencia_id = p_id;
  delete from finanazas_nize.gastos_recurrencias where id = p_id;
  return query select unnest(v_rutas);
end;
$$;

-- Los listados devuelven también la serie a la que pertenece cada registro.
drop function public.finanzas_list_gastos();
create function public.finanzas_list_gastos()
returns table(id uuid, nombre text, tipo text, importe numeric, fecha date, factura_url text, factura_nombre text,
              notas text, creado_por uuid, creado_por_email text, creado_por_nombre text, created_at timestamptz,
              recurrencia_id uuid)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_finanzas_admin() then raise exception 'No autorizado'; end if;
  return query
    select g.id, g.nombre, g.tipo, g.importe, g.fecha, g.factura_url, g.factura_nombre,
           g.notas, g.creado_por, g.creado_por_email, g.creado_por_nombre, g.created_at, g.recurrencia_id
    from finanazas_nize.gastos g
    order by g.fecha desc, g.created_at desc;
end;
$$;

drop function public.finanzas_list_ingresos();
create function public.finanzas_list_ingresos()
returns table(id uuid, nombre text, tipo text, importe numeric, fecha date, factura_url text, factura_nombre text,
              notas text, creado_por uuid, creado_por_email text, creado_por_nombre text, created_at timestamptz,
              recurrencia_id uuid)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_finanzas_admin() then raise exception 'No autorizado'; end if;
  return query
    select i.id, i.nombre, i.tipo, i.importe, i.fecha, i.factura_url, i.factura_nombre,
           i.notas, i.creado_por, i.creado_por_email, i.creado_por_nombre, i.created_at, i.recurrencia_id
    from finanazas_nize.ingresos i
    order by i.fecha desc, i.created_at desc;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'public.finanzas_programar_recurrencia(text, uuid, text, text, numeric, date, text, text, text, text, integer)',
    'public.finanzas_programar_gasto(uuid, text, text, numeric, date, text, text, text, text, integer)',
    'public.finanzas_list_recurrencias()',
    'public.finanzas_update_recurrencia(uuid, text, text, numeric, text, integer, date, text, boolean)',
    'public.finanzas_detener_recurrencia(uuid)',
    'public.finanzas_reanudar_recurrencia(uuid)',
    'public.finanzas_eliminar_recurrencia(uuid)',
    'public.finanzas_list_gastos()',
    'public.finanzas_list_ingresos()'
  ] loop
    execute format('revoke all on function %s from public, anon, authenticated, service_role', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end;
$$;

-- Datos existentes ---------------------------------------------------------

-- Gastos ya registrados por series existentes: se enlazan con su serie
-- (misma ficha y fecha inicial; si hay dos series iguales, una cuota para cada una).
with series as (
  select r.id, r.nombre, r.importe, r.fecha_inicio,
         row_number() over (partition by r.nombre, r.importe, r.fecha_inicio order by r.id) n
  from finanazas_nize.gastos_recurrencias r where r.siguiente_indice > 0
), cuotas as (
  select g.id, g.nombre, g.importe, g.fecha,
         row_number() over (partition by g.nombre, g.importe, g.fecha order by g.created_at) n
  from finanazas_nize.gastos g
  where g.recurrencia_id is null
)
update finanazas_nize.gastos g set recurrencia_id = s.id
from series s join cuotas c on c.nombre = s.nombre and c.importe = s.importe and c.fecha = s.fecha_inicio and c.n = s.n
where g.id = c.id;

-- Ingresos recurrentes creados de golpe con el formulario anterior (todas las cuotas
-- insertadas en el mismo minuto): se convierten en una serie, se conservan las
-- cuotas ya vencidas y se quitan las futuras, que el cron registrará a su fecha.
create temporary table _lotes on commit drop as
select gen_random_uuid() serie_id, i.nombre, i.tipo, i.importe, i.creado_por,
       min(i.creado_por_email) creado_por_email, min(i.creado_por_nombre) creado_por_nombre,
       date_trunc('minute', i.created_at) lote, min(i.fecha) fecha_inicio, count(*)::int repeticiones,
       min(i.created_at) created_at
from finanazas_nize.ingresos i
where i.recurrencia_id is null
group by i.nombre, i.tipo, i.importe, i.creado_por, date_trunc('minute', i.created_at)
having count(*) >= 2
   and count(distinct i.fecha) = count(*)
   and max(i.fecha) > (now() at time zone 'Europe/Madrid')::date;

insert into finanazas_nize.gastos_recurrencias (
  id, clase, nombre, tipo, importe, fecha_inicio, frecuencia, repeticiones,
  creado_por, creado_por_email, creado_por_nombre, siguiente_indice, proxima_fecha, created_at
)
select l.serie_id, 'ingreso', l.nombre, l.tipo, l.importe, l.fecha_inicio, 'mensual', l.repeticiones,
       l.creado_por, l.creado_por_email, l.creado_por_nombre, 0, null, l.created_at
from _lotes l;

update finanazas_nize.ingresos i set recurrencia_id = l.serie_id
from _lotes l
where i.recurrencia_id is null and i.nombre = l.nombre and i.tipo = l.tipo and i.importe = l.importe
  and i.creado_por is not distinct from l.creado_por and date_trunc('minute', i.created_at) = l.lote;

-- Solo se convierten las series mensuales (la única frecuencia que se usó);
-- se comprueba que cada cuota caiga en su fecha mensual.
do $$
begin
  if exists (
    select 1 from (
      select i.fecha, r.fecha_inicio,
             row_number() over (partition by r.id order by i.fecha) - 1 idx
      from finanazas_nize.ingresos i join _lotes l on l.serie_id = i.recurrencia_id
      join finanazas_nize.gastos_recurrencias r on r.id = l.serie_id
    ) x where x.fecha <> finanazas_nize.fecha_ocurrencia(x.fecha_inicio, 'mensual', x.idx::int)
  ) then
    raise exception 'Un lote de ingresos no es mensual: revisar antes de convertirlo.';
  end if;
end;
$$;

delete from finanazas_nize.ingresos i
using _lotes l
where i.recurrencia_id = l.serie_id and i.fecha > (now() at time zone 'Europe/Madrid')::date;

update finanazas_nize.gastos_recurrencias r set
  siguiente_indice = c.n,
  proxima_fecha = case when c.n >= r.repeticiones then null
    else finanazas_nize.fecha_ocurrencia(r.fecha_inicio, r.frecuencia, c.n) end
from (
  select l.serie_id, count(i.id)::int n
  from _lotes l left join finanazas_nize.ingresos i on i.recurrencia_id = l.serie_id
  group by l.serie_id
) c
where r.id = c.serie_id;

commit;
