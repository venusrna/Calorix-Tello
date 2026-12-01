const test = require('node:test');
const assert = require('node:assert/strict');

function baseSuscripcion(overrides = {}) {
  return Object.assign({
    suscripcion_id: 99,
    usuario_id: 5,
    mp_preapproval_id: 'pre-99',
    mp_external_reference: 'calorix-nut-5-sub-99-test',
    mp_status: 'authorized',
    estatus_cobro: 'al_corriente',
    fase_creacion: 'confirmado',
    plan_actual_id: 1,
    plan_programado_id: null,
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    fecha_proximo_cobro: '2026-12-28 17:00:00',
  }, overrides);
}

function makeState(overrides = {}) {
  return Object.assign({
    suscripcion: baseSuscripcion(),
    operaciones: [],
    siguienteId: 1,
    actualizarLlamadas: [],
    mpMonto: 699,
    planes: {
      estandar: { plan_membresia_id: 1, codigo: 'estandar', nombre: 'Estándar', monto: 499, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' },
      crecimiento: { plan_membresia_id: 2, codigo: 'crecimiento', nombre: 'Crecimiento', monto: 699, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' },
      integral: { plan_membresia_id: 3, codigo: 'integral', nombre: 'Integral', monto: 899, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' },
    },
    notificaciones: [],
    historial: [],
    vencidos: [],
  }, overrides);
}

function install(state) {
  const paths = {
    db: require.resolve('../db'),
    mp: require.resolve('../utils/mercadopago'),
    planes: require.resolve('../utils/membresia-planes'),
    eventos: require.resolve('../utils/membresia-eventos'),
    cobros: require.resolve('../utils/membresia-cobros'),
    modulo: require.resolve('../utils/membresia-cambio-plan'),
  };
  for (const p of Object.values(paths)) delete require.cache[p];

  const query = async (sqlArg, params = []) => {
    const sql = String(sqlArg).replace(/\s+/g, ' ');
    if (sql.includes('FROM membresia_suscripcion_actual a')) return [state.suscripcion ? [state.suscripcion] : []];
    if (sql.startsWith('SELECT * FROM membresia_operaciones WHERE token_idempotencia')) {
      const op = state.operaciones.find((o) => o.token_idempotencia === params[0]);
      return [op ? [op] : []];
    }
    if (sql.includes("AND estatus IN ('pendiente','en_proceso','diferida') LIMIT 1")) {
      const op = state.operaciones.find((o) => o.estatus === 'diferida' || o.estatus === 'en_proceso');
      return [op ? [{ operacion_id: op.operacion_id }] : []];
    }
    if (sql.includes('FROM membresia_planes WHERE plan_membresia_id = ?')) {
      const plan = Object.values(state.planes).find((p) => p.plan_membresia_id === Number(params[0]));
      return [plan ? [plan] : []];
    }
    if (sql.startsWith('INSERT INTO membresia_operaciones')) {
      const op = {
        operacion_id: state.siguienteId++,
        suscripcion_id: params[0],
        token_idempotencia: params[1],
        plan_nuevo_id: params[2],
        monto_nuevo: params[3],
        estatus: 'en_proceso',
        intentos: 0,
        actualizado_en: new Date().toISOString().slice(0, 19).replace('T', ' '),
      };
      state.operaciones.push(op);
      return [{ insertId: op.operacion_id, affectedRows: 1 }];
    }
    if (sql.includes('SET plan_programado_id = ?')) {
      Object.assign(state.suscripcion, { plan_programado_id: params[0], monto_acordado: params[1], moneda_acordada: params[2] });
      return [{ affectedRows: 1 }];
    }
    if (sql.includes("SET estatus = 'diferida', mp_status_confirmado")) {
      const op = state.operaciones.find((o) => o.operacion_id === params[1]);
      if (op) op.estatus = 'diferida';
      return [{ affectedRows: 1 }];
    }
    if (sql.startsWith('SELECT * FROM membresia_suscripciones WHERE suscripcion_id = ?')) return [state.suscripcion ? [state.suscripcion] : []];
    if (sql.includes('SET plan_actual_id = ?')) {
      Object.assign(state.suscripcion, { plan_actual_id: params[0], plan_programado_id: null, monto_acordado: params[1], moneda_acordada: params[2] });
      return [{ affectedRows: 1 }];
    }
    if (sql.includes('SET plan_programado_id = NULL')) {
      Object.assign(state.suscripcion, { plan_programado_id: null, monto_acordado: params[0], moneda_acordada: params[1] });
      return [{ affectedRows: 1 }];
    }
    if (sql.includes("SET estatus = 'aplicada', fecha_aplicacion")) {
      const op = state.operaciones.find((o) => o.estatus === 'diferida' || o.estatus === 'en_proceso');
      if (op) { op.estatus = 'aplicada'; return [{ affectedRows: 1 }]; }
      return [{ affectedRows: 0 }];
    }
    if (sql.includes("s.estatus_cobro = 'vencido'")) return [state.vencidos];
    if (sql.includes('SET estatus = \'revertida\'')) return [{ affectedRows: 1 }];
    if (sql.startsWith('UPDATE membresia_suscripciones')) return [{ affectedRows: 1 }];
    if (sql.startsWith('UPDATE membresia_operaciones')) return [{ affectedRows: 1 }];
    return [[], []];
  };

  const mp = {
    actualizarSuscripcion: async (id, body) => {
      state.actualizarLlamadas.push({ id, body });
      state.mpMonto = body.auto_recurring.transaction_amount;
      return { id, status: 'authorized' };
    },
    obtenerSuscripcion: async () => ({
      id: 'pre-99',
      status: 'authorized',
      external_reference: 'calorix-nut-5-sub-99-test',
      collector_id: '3887137756',
      auto_recurring: { transaction_amount: state.mpMonto, currency_id: 'MXN' },
    }),
  };
  const planes = {
    obtenerPlanPorCodigo: async (codigo) => state.planes[codigo] || null,
  };
  const eventos = {
    registrarHistorial: async (d) => { state.historial.push(d); return true; },
    crearNotificacion: async (d) => { state.notificaciones.push(d); return true; },
  };

  require.cache[paths.db] = { id: paths.db, filename: paths.db, loaded: true, exports: { query } };
  require.cache[paths.mp] = { id: paths.mp, filename: paths.mp, loaded: true, exports: mp };
  require.cache[paths.planes] = { id: paths.planes, filename: paths.planes, loaded: true, exports: planes };
  require.cache[paths.eventos] = { id: paths.eventos, filename: paths.eventos, loaded: true, exports: eventos };
  require.cache[paths.cobros] = { id: paths.cobros, filename: paths.cobros, loaded: true, exports: { conBloqueoUsuario: async (id, fn) => fn() } };

  return require('../utils/membresia-cambio-plan');
}

test('programa el cambio actualizando el importe en Mercado Pago sin cobrar diferencia', async () => {
  const state = makeState();
  const mod = install(state);
  const resultado = await mod.solicitarCambioPlan(5, 'crecimiento', 'token-cambio');

  assert.equal(resultado.estatus, 'diferida');
  assert.equal(state.actualizarLlamadas[0].body.auto_recurring.transaction_amount, 699);
  assert.equal(state.suscripcion.plan_programado_id, 2);
  assert.equal(state.suscripcion.monto_acordado, 699);
  assert.equal(state.suscripcion.plan_actual_id, 1);
  assert.equal(state.notificaciones[0].tipo, 'cambio_plan_programado');
});

test('el mismo token no programa dos cambios', async () => {
  const state = makeState();
  const mod = install(state);
  await mod.solicitarCambioPlan(5, 'crecimiento', 'token-cambio');
  const segundo = await mod.solicitarCambioPlan(5, 'crecimiento', 'token-cambio');

  assert.equal(segundo.ya_existente, true);
  assert.equal(state.actualizarLlamadas.length, 1);
  assert.equal(state.operaciones.length, 1);
});

test('rechaza un plan inexistente o el plan ya contratado', async () => {
  const state = makeState();
  const mod = install(state);
  await assert.rejects(() => mod.solicitarCambioPlan(5, 'inexistente', 'token-1'), /no está disponible/);
  await assert.rejects(() => mod.solicitarCambioPlan(5, 'estandar', 'token-2'), /ya tiene ese plan/);
});

test('aplica el cambio cuando se confirma el cobro', async () => {
  const state = makeState({
    suscripcion: baseSuscripcion({ plan_programado_id: 2, monto_acordado: 699 }),
    operaciones: [{ operacion_id: 1, suscripcion_id: 99, estatus: 'diferida', plan_nuevo_id: 2 }],
  });
  const mod = install(state);
  const resultado = await mod.aplicarCambioPlanConfirmado(99);

  assert.equal(resultado.aplicada, true);
  assert.equal(state.suscripcion.plan_actual_id, 2);
  assert.equal(state.suscripcion.plan_programado_id, null);
  assert.equal(state.notificaciones[0].tipo, 'cambio_plan_aplicado');
});

test('revierte el cambio vencido sin acceso ni cobro confirmado', async () => {
  const state = makeState({
    suscripcion: baseSuscripcion({ estatus_cobro: 'vencido', plan_programado_id: 2, monto_acordado: 699 }),
    operaciones: [{ operacion_id: 1, suscripcion_id: 99, estatus: 'diferida', plan_nuevo_id: 2 }],
    vencidos: [baseSuscripcion({ estatus_cobro: 'vencido', plan_programado_id: 2, monto_acordado: 699 })],
    mpMonto: 499,
  });
  const mod = install(state);
  await mod.revertirCambiosVencidos();

  assert.equal(state.suscripcion.plan_programado_id, null);
  assert.equal(state.suscripcion.monto_acordado, 499);
  assert.equal(state.actualizarLlamadas[0].body.auto_recurring.transaction_amount, 499);
  assert.equal(state.notificaciones[0].tipo, 'cambio_plan_revertido');
});
