-- Gastos e ingresos en dólares: permite fijar a mano el importe en euros (lo
-- que cobró el banco). Con p_importe_eur se guarda ese valor y el cambio que
-- resulta; sin él, se convierte con el cambio del BCE. Requiere finanzas-moneda-usd.sql.
begin;

drop function public.finanzas_upsert_gasto(uuid, text, text, numeric, date, text, text, text, text);
drop function public.finanzas_upsert_ingreso(uuid, text, text, numeric, date, text, text, text, text);

-- Importe en euros de un movimiento: el fijado a mano (solo en USD) o el convertido.
create function finanazas_nize.importe_eur_movimiento(
  p_moneda text, p_importe numeric, p_fecha date, p_importe_eur numeric,
  out importe numeric, out importe_original numeric, out tipo_cambio numeric
)
language plpgsql
stable
set search_path = ''
as $$
begin
  if p_importe_eur is null or coalesce(p_moneda, 'EUR') = 'EUR' then
    select c.importe, c.importe_original, c.tipo_cambio into importe, importe_original, tipo_cambio
    from finanazas_nize.importe_eur(p_moneda, p_importe, p_fecha) c;
    return;
  end if;
  if p_moneda <> 'USD' then
    raise exception 'Moneda no válida.' using errcode = '22023';
  end if;
  if p_importe_eur < 0 then
    raise exception 'El importe en euros no puede ser negativo.' using errcode = '22023';
  end if;
  importe := round(p_importe_eur, 2);
  importe_original := p_importe;
  tipo_cambio := case when importe > 0 then round(p_importe / importe, 6) end;
end;
$$;
revoke all on function finanazas_nize.importe_eur_movimiento(text, numeric, date, numeric)
  from public, anon, authenticated, service_role;

create function public.finanzas_upsert_gasto(
  p_id uuid, p_nombre text, p_tipo text, p_importe numeric, p_fecha date,
  p_notas text, p_factura_url text, p_factura_nombre text, p_moneda text default 'EUR',
  p_importe_eur numeric default null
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
  select * into c from finanazas_nize.importe_eur_movimiento(p_moneda, p_importe, p_fecha, p_importe_eur);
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
  p_notas text, p_factura_url text, p_factura_nombre text, p_moneda text default 'EUR',
  p_importe_eur numeric default null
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
  select * into c from finanazas_nize.importe_eur_movimiento(p_moneda, p_importe, p_fecha, p_importe_eur);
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

do $$
declare
  f text;
begin
  foreach f in array array[
    'public.finanzas_upsert_gasto(uuid, text, text, numeric, date, text, text, text, text, numeric)',
    'public.finanzas_upsert_ingreso(uuid, text, text, numeric, date, text, text, text, text, numeric)'
  ] loop
    execute format('revoke all on function %s from public, anon, authenticated, service_role', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
end;
$$;

commit;
