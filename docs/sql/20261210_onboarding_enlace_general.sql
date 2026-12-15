-- Enlace general de alta: un token reutilizable que no caduca al enviarse.
-- Cada envío crea su propia fila en onboarding.respuestas (pendiente de aprobar);
-- si no se aprueba, no pasa nada. Los tokens de un solo uso siguen igual.

alter table onboarding.tokens
  add column if not exists reutilizable boolean not null default false;

create or replace function onboarding.validar_token(p_token uuid)
 returns table(valido boolean, usado boolean, nombre_agencia text)
 language plpgsql
 security definer
 set search_path to 'onboarding', 'public'
as $function$
declare
  r record;
begin
  select * into r from onboarding.tokens where token = p_token;
  if not found then
    return query select false, false, null::text;
  else
    return query select true, r.usado and not r.reutilizable, case when r.reutilizable then null else r.nombre_agencia end;
  end if;
end;
$function$;

create or replace function onboarding.submit_v2(
  p_token uuid,
  p_datos jsonb,
  p_logo_path text,
  p_archivos jsonb
) returns uuid
language plpgsql
security definer
set search_path to 'onboarding', 'public'
as $function$
declare
  v_token record;
  v_id uuid;
  v_nombre text := nullif(btrim(p_datos #>> '{empresa,nombre_comercial}'), '');
  v_persona text := nullif(btrim(concat_ws(' ', p_datos #>> '{administrador,nombre}', p_datos #>> '{administrador,apellidos}')), '');
begin
  select * into v_token from onboarding.tokens where token = p_token for update;
  if v_token.id is null then raise exception 'Token no válido'; end if;
  if v_token.usado and not v_token.reutilizable then raise exception 'Este formulario ya ha sido enviado'; end if;
  if v_nombre is null or v_persona is null then raise exception 'Faltan datos obligatorios'; end if;

  insert into onboarding.respuestas (
    token_id, nombre_agencia, razon_social, nif, email_contacto, telefono_admin, telefono_whatsapp,
    iban, persona_rellena, fecha, notas, logo_path, archivos, datos
  ) values (
    v_token.id,
    v_nombre,
    p_datos #>> '{empresa,razon_social}',
    p_datos #>> '{empresa,nif}',
    p_datos #>> '{contacto,email}',
    p_datos #>> '{administrador,telefono}',
    p_datos #>> '{configuracion,telefono_whatsapp}',
    p_datos #>> '{configuracion,iban_inquilinos}',
    v_persona,
    current_date,
    p_datos ->> 'notas',
    p_logo_path,
    coalesce(p_archivos, '[]'::jsonb),
    coalesce(p_datos, '{}'::jsonb)
  ) returning id into v_id;

  if not v_token.reutilizable then
    update onboarding.tokens set usado = true, usado_en = now() where id = v_token.id;
  end if;
  return v_id;
end;
$function$;

insert into onboarding.tokens (nombre_agencia, creado_por_email, reutilizable)
select 'Enlace general', 'martinmunozinfo@gmail.com', true
where not exists (select 1 from onboarding.tokens where reutilizable);
