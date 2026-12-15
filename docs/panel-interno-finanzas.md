# Gastos e ingresos recurrentes del panel interno

«Nuevo gasto» y «Nuevo ingreso» permiten guardar una recurrencia semanal,
quincenal, mensual o anual, con fecha inicial y entre 2 y 60 ocurrencias.
Las dos se programan como una serie: si la fecha inicial ya llegó, la cuota
se registra al guardar; si es futura, queda programada. Las cuotas futuras no
cuentan en los totales hasta su fecha. La primera fecha cuenta como una
ocurrencia y es la que recibe el PDF adjunto. Los meses cortos usan el último
día disponible y el día original se conserva para las fechas siguientes.

Hasta el 30/11/2026 los ingresos recurrentes insertaban todas las cuotas de
golpe. La migración `finanzas-recurrencias-ingresos.sql` convierte esos lotes
(mismas fichas insertadas en el mismo minuto) en series mensuales, conserva las
cuotas vencidas y quita las futuras, que el cron registra a su fecha.

## Pestaña «Recurrentes»

Lista las series con cuotas registradas/total, próxima fecha y estado
(activa, detenida, terminada).

- **Editar**: nombre, tipo, importe, notas y repeticiones (nunca menos que las
  cuotas ya registradas). La fecha inicial y la frecuencia solo se cambian
  mientras no haya cuotas registradas. La casilla «Aplicar también a las
  cuotas ya registradas» corrige nombre, tipo, importe y notas de esas cuotas.
- **Detener**: no se registran más cuotas y las registradas se conservan. El
  aviso ofrece «Deshacer», que la reanuda (y registra las vencidas mientras
  estuvo detenida).
- **Deshacer** (↩️): borra la serie y todas las cuotas que registró, y sus PDF.
  Pide confirmación. Al crear una recurrencia, el aviso ofrece también
  «Deshacer» durante 10 segundos.

Editar una cuota suelta desde Gastos/Ingresos solo cambia esa cuota (lleva la
etiqueta «↻ Recurrente»).

## Servidor

Supabase Cron (`finanzas-gastos-recurrentes`) comprueba las fechas cada
15 minutos según la hora de Madrid y registra en `gastos` o `ingresos`, según
la clase de la serie, solo los vencimientos alcanzados, con `recurrencia_id`
apuntando a la serie. Si se interrumpe, recupera las cuotas vencidas. Guardar
con el mismo identificador conserva una sola serie.

Las series viven en `finanazas_nize.gastos_recurrencias` (columna `clase`:
`gasto` | `ingreso`). RPC, todas `security definer`, `search_path` vacío,
`is_finanzas_admin()` y solo ejecutables por `authenticated`:
`finanzas_programar_recurrencia`, `finanzas_list_recurrencias`,
`finanzas_update_recurrencia`, `finanzas_detener_recurrencia`,
`finanzas_reanudar_recurrencia` y `finanzas_eliminar_recurrencia`.
`finanzas_programar_gasto` se mantiene para páginas abiertas con la versión
anterior. El navegador no accede a las tablas ni a la función del cron.

## Publicar

1. Aplicar `ops/sql/finanzas-gastos-recurrentes.sql` (ya aplicada el 24/11) y
   después `ops/sql/finanzas-recurrencias-ingresos.sql` en el SQL Editor.
2. Comprobar con SELECT que las series existen y que no quedan ingresos
   futuros de lotes convertidos.
3. Publicar `panel-interno.html`. El HTML nuevo necesita la migración: sin
   ella, crear una recurrencia falla y la pestaña muestra un error.
