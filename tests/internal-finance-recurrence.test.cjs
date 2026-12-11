const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { test } = require('node:test');
const vm = require('node:vm');

const html = readFileSync(join(__dirname, '../panel-interno.html'), 'utf8');
const form = html.slice(html.indexOf('  let finFormTipo'), html.indexOf('  // SECCIÓN: ALTAS DE AGENCIA'));
const sql = readFileSync(join(__dirname, '../ops/sql/finanzas-recurrencias-ingresos.sql'), 'utf8');

function element(extra = {}) {
  return {
    value: '', checked: false, hidden: false, disabled: false, textContent: '', innerHTML: '',
    style: {}, classList: { add() {}, remove() {} }, ...extra,
  };
}

function financeForm(type, recurring = true, rpcResults = {}) {
  const calls = [];
  const errors = [];
  const toasts = [];
  const fields = {
    formNombre: element({ value: 'Licencia' }),
    formTipo: element({ value: 'Software' }),
    formImporte: element({ value: '30' }),
    formMoneda: element({ value: 'EUR' }),
    formFecha: element({ value: '2028-01-31' }),
    formNotas: element(),
    formRecurrente: element({ checked: recurring }),
    formFrecuencia: element({ value: 'mensual' }),
    formRepeticiones: element({ value: '3' }),
    formSaveBtn: element(),
    serieNombre: element({ value: 'Mensualidad' }),
    serieTipo: element({ value: 'Otros' }),
    serieImporte: element({ value: '96' }),
    serieFecha: element({ value: '2026-11-29' }),
    serieFrecuencia: element({ value: 'mensual' }),
    serieRepeticiones: element({ value: '12' }),
    serieNotas: element(),
    serieAplicar: element({ checked: true }),
    serieSaveBtn: element(),
  };
  const context = vm.createContext({
    document: { getElementById: (id) => (fields[id] ||= element()) },
    crypto: { randomUUID: () => 'f7440b21-5cb1-49bb-9d07-ed69fba0461b' },
    db: {
      rpc: async (name, args) => { calls.push({ name, args }); return rpcResults[name] || {}; },
      storage: { from: () => ({ remove: async (paths) => { calls.push({ name: 'storage.remove', args: paths }); return {}; } }) },
    },
    showErr: (_id, message) => errors.push(message),
    hideEl: () => {},
    confirm: () => true,
    alert: (message) => errors.push(message),
    setTimeout: () => 0,
    clearTimeout: () => {},
  });
  vm.runInContext(form, context);
  vm.runInContext(`finFormTipo = '${type}'; finCloseForm = () => {}; finLoadData = async () => {};`, context);
  context.finShowToast = (text, undo) => toasts.push({ text, undo });
  vm.runInContext('finShowToast = globalThis.finShowToast;', context);
  return { context, fields, calls, errors, toasts, save: () => vm.runInContext('finSaveForm()', context) };
}

test('a recurring expense submits a single schedule and reuses its ID on retry', async () => {
  const { context, calls, errors, save } = financeForm('gasto');
  const rpc = context.db.rpc;
  context.db.rpc = async (...args) => {
    await rpc(...args);
    return { error: new Error('Conexión interrumpida') };
  };
  await save();
  assert.deepEqual(errors, ['Conexión interrumpida']);
  context.db.rpc = rpc;
  await save();
  assert.deepEqual(calls.map((call) => call.name), ['finanzas_programar_recurrencia', 'finanzas_programar_recurrencia']);
  assert.equal(calls[0].args.p_id, calls[1].args.p_id);
  assert.equal(calls[1].args.p_clase, 'gasto');
  assert.equal(calls[1].args.p_fecha, '2028-01-31');
  assert.equal(calls[1].args.p_repeticiones, 3);
});

test('a recurring income is scheduled by due date instead of inserting every future occurrence', async () => {
  const income = financeForm('ingreso');
  await income.save();
  assert.deepEqual(income.calls.map((call) => call.name), ['finanzas_programar_recurrencia']);
  assert.equal(income.calls[0].args.p_clase, 'ingreso');
  assert.equal(income.calls[0].args.p_repeticiones, 3);
  assert.ok(!income.calls.some((call) => call.name === 'finanzas_upsert_ingreso'));
});

test('creating a recurrence offers an undo that removes the whole series', async () => {
  const income = financeForm('ingreso');
  await income.save();
  assert.equal(income.toasts.length, 1);
  await income.toasts[0].undo();
  const undo = income.calls.at(-1);
  assert.equal(undo.name, 'finanzas_eliminar_recurrencia');
  assert.equal(undo.args.p_id, income.calls[0].args.p_id);
});

test('single expenses and incomes keep their direct upserts', async () => {
  const expense = financeForm('gasto', false);
  await expense.save();
  assert.deepEqual(expense.calls.map((call) => call.name), ['finanzas_upsert_gasto']);
  const income = financeForm('ingreso', false);
  await income.save();
  assert.deepEqual(income.calls.map((call) => call.name), ['finanzas_upsert_ingreso']);
});

test('editing a series with registered occurrences keeps date and frequency and can update past ones', async () => {
  const f = financeForm('ingreso');
  vm.runInContext(`recurrencias = [{ id: 'serie-1', clase: 'ingreso', nombre: 'Mensualidad', tipo: 'Otros',
    importe: 90, fecha_inicio: '2026-11-29', frecuencia: 'mensual', repeticiones: 12, registradas: 1,
    proxima_fecha: '2026-12-29', notas: null }];`, f.context);
  vm.runInContext("finOpenSerie('serie-1')", f.context);
  assert.equal(f.fields.serieFecha.disabled, true);
  f.fields.serieImporte.value = '96';
  f.fields.serieAplicar.checked = true;
  await vm.runInContext('finSaveSerie()', f.context);
  const call = f.calls.find((c) => c.name === 'finanzas_update_recurrencia');
  assert.equal(call.args.p_importe, 96);
  assert.equal(call.args.p_fecha, null);
  assert.equal(call.args.p_frecuencia, null);
  assert.equal(call.args.p_aplicar_registradas, true);
  assert.deepEqual(f.errors, []);
});

test('repetitions below the registered occurrences are rejected before calling the server', async () => {
  const f = financeForm('ingreso');
  vm.runInContext(`recurrencias = [{ id: 'serie-1', clase: 'ingreso', nombre: 'M', tipo: 'Otros', importe: 1,
    fecha_inicio: '2026-01-01', frecuencia: 'mensual', repeticiones: 12, registradas: 5, proxima_fecha: '2026-06-01' }];`, f.context);
  vm.runInContext("finOpenSerie('serie-1')", f.context);
  f.fields.serieRepeticiones.value = '3';
  await vm.runInContext('finSaveSerie()', f.context);
  assert.ok(!f.calls.some((c) => c.name === 'finanzas_update_recurrencia'));
  assert.match(f.errors[0], /entre 5 y 60/);
});

test('stopping a series can be undone by resuming it', async () => {
  const f = financeForm('gasto');
  await vm.runInContext("finDetenerSerie('serie-2')", f.context);
  assert.equal(f.calls[0].name, 'finanzas_detener_recurrencia');
  await f.toasts[0].undo();
  assert.equal(f.calls.at(-1).name, 'finanzas_reanudar_recurrencia');
  assert.equal(f.calls.at(-1).args.p_id, 'serie-2');
});

test('undoing a series removes its invoices from storage', async () => {
  const f = financeForm('gasto', true, { finanzas_eliminar_recurrencia: { data: ['gastos/x.pdf'] } });
  await vm.runInContext("finDeshacerSerie('serie-3', true)", f.context);
  assert.deepEqual(f.calls.map((c) => c.name), ['finanzas_eliminar_recurrencia', 'storage.remove']);
  assert.deepEqual(f.calls[1].args, ['gastos/x.pdf']);
});

test('the migration protects every new RPC and keeps the old one working', () => {
  for (const fn of ['finanzas_programar_recurrencia', 'finanzas_list_recurrencias', 'finanzas_update_recurrencia',
    'finanzas_detener_recurrencia', 'finanzas_reanudar_recurrencia', 'finanzas_eliminar_recurrencia']) {
    const body = sql.slice(sql.indexOf(`create function public.${fn}(`));
    const end = body.indexOf('$$;', body.indexOf('$$') + 2);
    const def = body.slice(0, end);
    assert.match(def, /security definer/, fn);
    assert.match(def, /set search_path = ''/, fn);
    assert.match(def, /is_finanzas_admin\(\)/, fn);
  }
  assert.match(sql, /create or replace function public\.finanzas_programar_gasto/);
  assert.match(sql, /revoke all on function %s from public, anon, authenticated, service_role/);
});

test('amounts accept comma or dot as decimal separator, with thousands and operations', () => {
  const { context } = financeForm('gasto', false);
  const evalAmount = (value) => vm.runInContext(`finEvalMathExpression(${JSON.stringify(value)})`, context);
  assert.equal(evalAmount('12,5'), 12.5);
  assert.equal(evalAmount('12.5'), 12.5);
  assert.equal(evalAmount('1.234,56'), 1234.56);
  assert.equal(evalAmount('1,234.56'), 1234.56);
  assert.equal(evalAmount('1.234.567'), 1234567);
  assert.equal(evalAmount('19,99 €'), 19.99);
  assert.equal(evalAmount('150,5+20*2'), 190.5);
  assert.ok(Number.isNaN(evalAmount('abc')));
});

test('only name, amount and date are required: an empty type is saved', async () => {
  const { fields, calls, errors, save } = financeForm('gasto', false);
  fields.formTipo.value = '';
  fields.formImporte.value = '23,40';
  await save();
  assert.deepEqual(errors, []);
  assert.equal(calls[0].args.p_tipo, '');
  assert.equal(calls[0].args.p_importe, 23.4);
});

test('a recurrence without repetitions runs until it is stopped', async () => {
  const { fields, calls, errors, save } = financeForm('ingreso');
  fields.formRepeticiones.value = '';
  await save();
  assert.deepEqual(errors, []);
  assert.equal(calls[0].name, 'finanzas_programar_recurrencia');
  assert.equal(calls[0].args.p_repeticiones, null);
  assert.match(sql, /alter column repeticiones drop not null/);
  assert.doesNotMatch(sql, /nullif\(btrim\(p_tipo\), ''\) is null/);
});

test('dollar amounts are sent in USD for single and recurring entries; euros stay the default', async () => {
  const single = financeForm('gasto', false);
  await single.save();
  assert.equal(single.calls[0].args.p_moneda, 'EUR');
  const usd = financeForm('gasto', false);
  usd.fields.formMoneda.value = 'USD';
  usd.fields.formImporte.value = '23,40';
  await usd.save();
  assert.equal(usd.calls[0].args.p_moneda, 'USD');
  assert.equal(usd.calls[0].args.p_importe, 23.4);
  const serie = financeForm('gasto');
  serie.fields.formMoneda.value = 'USD';
  await serie.save();
  assert.equal(serie.calls[0].name, 'finanzas_programar_recurrencia');
  assert.equal(serie.calls[0].args.p_moneda, 'USD');
});

test('the USD migration converts on the server and protects its RPCs', () => {
  const usdSql = readFileSync(join(__dirname, '../ops/sql/finanzas-moneda-usd.sql'), 'utf8');
  for (const fn of ['finanzas_upsert_gasto', 'finanzas_upsert_ingreso', 'finanzas_programar_recurrencia',
    'finanzas_update_recurrencia', 'finanzas_list_recurrencias', 'finanzas_list_gastos', 'finanzas_list_ingresos']) {
    const body = usdSql.slice(usdSql.indexOf(`create function public.${fn}(`));
    const def = body.slice(0, body.indexOf('$$;', body.indexOf('$$') + 2));
    assert.match(def, /security definer/, fn);
    assert.match(def, /set search_path = ''/, fn);
    assert.match(def, /is_finanzas_admin\(\)/, fn);
  }
  assert.match(usdSql, /importe := round\(p_importe \/ tipo_cambio, 2\)/);
  assert.match(usdSql, /where t\.fecha <= p_fecha order by t\.fecha desc limit 1/);
  assert.match(usdSql, /grant execute on function %s to authenticated/);
});

test('a dollar payment can carry the euro amount charged by the bank', async () => {
  const usd = financeForm('gasto', false);
  usd.fields.formMoneda.value = 'USD';
  usd.fields.formImporte.value = '25';
  usd.fields.formImporteEur = { value: '21,90' };
  await usd.save();
  assert.deepEqual(usd.errors, []);
  assert.equal(usd.calls[0].args.p_importe, 25);
  assert.equal(usd.calls[0].args.p_importe_eur, 21.9);
  const eur = financeForm('gasto', false);
  eur.fields.formImporteEur = { value: '99' };
  await eur.save();
  assert.equal(eur.calls[0].args.p_importe_eur, null);
  const manualSql = readFileSync(join(__dirname, '../ops/sql/finanzas-importe-eur-manual.sql'), 'utf8');
  assert.match(manualSql, /grant execute on function %s to authenticated/);
  assert.match(manualSql, /importe := round\(p_importe_eur, 2\)/);
});
