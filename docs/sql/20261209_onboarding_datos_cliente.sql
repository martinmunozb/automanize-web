-- Ficha de alta completa (alta-agencia.html): datos del contrato, del mandato SEPA
-- y para crear el tenant. Todo el detalle va en respuestas.datos; las columnas
-- antiguas se siguen rellenando para que el panel y el email no cambien.
-- onboarding.submit (versión anterior) se mantiene hasta publicar la web nueva.

alter table onboarding.respuestas
  add column if not exists datos jsonb not null default '{}'::jsonb;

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
  if v_token.usado then raise exception 'Este formulario ya ha sido enviado'; end if;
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

  update onboarding.tokens set usado = true, usado_en = now() where id = v_token.id;
  return v_id;
end;
$function$;

revoke all on function onboarding.submit_v2(uuid, jsonb, text, jsonb) from public;
grant execute on function onboarding.submit_v2(uuid, jsonb, text, jsonb) to anon, authenticated;
