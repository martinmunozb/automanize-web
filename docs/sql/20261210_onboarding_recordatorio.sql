-- Cada ficha de alta recibida crea un recordatorio en panel-interno → Recordatorios
-- («Revisar ficha de alta de X», para hoy) y sale en la campana. Los recordatorios
-- cuelgan de un cliente de Seguimiento: se reutiliza el que tenga el mismo email
-- o se crea como prospecto.

create or replace function onboarding.recordatorio_ficha_recibida()
returns trigger
language plpgsql
security definer
set search_path to 'onboarding', 'public'
as $function$
declare
  v_cliente uuid;
begin
  if nullif(btrim(new.email_contacto), '') is not null then
    select id into v_cliente from crm_agencias.clientes
    where lower(email) = lower(btrim(new.email_contacto))
    order by created_at desc limit 1;
  end if;

  if v_cliente is null then
    insert into crm_agencias.clientes (nombre_agencia, contacto_nombre, email, telefono, tipo, notas_generales, creado_por_nombre)
    values (new.nombre_agencia, new.persona_rellena, nullif(btrim(new.email_contacto), ''), new.telefono_admin, 'prospecto',
            'Ha rellenado la ficha de alta.', 'Ficha de alta')
    returning id into v_cliente;
  end if;

  insert into crm_agencias.recordatorios (cliente_id, titulo, fecha, notas, creado_por_nombre)
  values (v_cliente, 'Revisar ficha de alta de ' || new.nombre_agencia, current_date,
          'Altas de agencia → Solicitudes recibidas → Ficha completa', 'Ficha de alta');
  return new;
end;
$function$;

drop trigger if exists recordatorio_ficha_recibida on onboarding.respuestas;
create trigger recordatorio_ficha_recibida
  after insert on onboarding.respuestas
  for each row execute function onboarding.recordatorio_ficha_recibida();
