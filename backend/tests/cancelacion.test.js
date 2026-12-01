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
    estatus_acceso: 'activo',
    fase_creacion: 'confirmado',
    plan_actual_id: 1,
    plan_programado_id: 2,
    monto_acordado: 699,
    moneda_acordada: 'MXN',
    acceso_hasta: '2026-12-28 17:00:00',
    fecha_proximo_cobro: '2026-12-28 17:00:00',
  }, overrides);
}

function makeState(overrides = {}) {
  return Object.assign({
    suscripcion: baseSuscripcion(),
    operaciones: [],
    siguienteId: 1,
    mpStatus: 'canceled',
    cancelarLlamadas: 0,
    obtenerLlamadas: 0,
    historial: [],
    notificaciones: [],
    updates: [],
    finalizarFilas: [],
    pendientes: [],
  }, overrides);
}

function install(state) {
  const paths = {
    db: require.resolve('../db'),
    mp: require.resolve('../utils/mercadopago'),
    eventos: require.resolve('../utils/membresia-eventos'),
    cobros: require.resolve('../utils/membresia-cobros'),
    cancelacion: require.resolve('../utils/membresia-cancelacion'),
  };
  for (const p of Object.values(paths)) delete require.cache[p];

  const query = async (sqlArg, params = []) => {
    const sql = String(sqlArg).replace(/\s+/g, ' ');
    state.updates.push({ sql, params });

    if (sql.includes('FROM membresia_suscripcion_actual a')) return [state.suscripcion ? [state.suscripcion] : []];
    if (sql.includes('WHERE suscripcion_id = ? LIMIT 1') && sql.includes('FROM membresia_suscripciones')) {
      return [state.suscripcion ? [state.suscripcion] : []];
    }
    if (sql.startsWith('SELECT * FROM membresia_operaciones WHERE token_idempotencia')) {
      const op = state.operaciones.find((o) => o.token_idempotencia === params[0]);
      return [op ? [op] : []];
    }
    if (sql.includes('SELECT operacion_id, estatus FROM membresia_operaciones') && sql.includes('AND estatus IN (\'pendiente\',\'en_proceso\',\'diferida\')')) {
      const op = state.operaciones.find((o) => o.suscripcion_id === params[0] && o.tipo === 'cancelacion_final' && ['pendiente', 'en_proceso', 'diferida'].includes(o.estatus));
      return [op ? [{ operacion_id: op.operacion_id, estatus: op.estatus }] : []];
    }
    if (sql.startsWith('INSERT INTO membresia_operaciones')) {
      const op = {
        operacion_id: state.siguienteId++,
        suscripcion_id: params[0],
        estatus: params[1],
        token_idempotencia: params[2],
        mp_status_previo: params[3],
        fecha_fin_acceso: params[4],
        fecha_estimada_aplicacion: params[5],
        intentos: 0,
        actualizado_en: new Date().toISOString().slice(0, 19).replace('T', ' '),
      };
      state.operaciones.push(op);
      return [{ insertId: op.operacion_id, affectedRows: 1 }];
    }
    if (sql.includes('FROM membresia_planes WHERE plan_membresia_id = ?')) {
      return [[{ monto: 499, moneda: 'MXN' }]];
    }
    if (sql.includes("SET estatus = 'revertida', fecha_reversion")) {
      const op = state.operaciones.find((item) => item.tipo === 'cambio_plan' && ['pendiente', 'en_proceso', 'diferida'].includes(item.estatus));
      if (op) { op.estatus = 'revertida'; return [{ affectedRows: 1 }]; }
      return [{ affectedRows: 0 }];
    }
    if (sql.includes("SET estatus = 'aplicada', fecha_aplicacion")) {
      const op = state.operaciones.find((o) => o.operacion_id === params[0]);
      if (op && op.estatus !== 'aplicada') { op.estatus = 'aplicada'; return [{ affectedRows: 1 }]; }
      return [{ affectedRows: 0 }];
    }
    if (sql.includes("SET estatus_cobro = 'cancelada'")) {
      Object.assign(state.suscripcion, {
        estatus_cobro: 'cancelada',
        estatus_acceso: 'activo_con_cancelacion',
        mp_status: 'canceled',
        plan_programado_id: null,
        monto_acordado: params[0] === null ? state.suscripcion.monto_acordado : params[0],
        moneda_acordada: params[1] === null ? state.suscripcion.moneda_acordada : params[1],
      });
      return [{ affectedRows: 1 }];
    }
    if (sql.includes("SET estatus = 'diferida'")) {
      const op = state.operaciones.find((o) => o.operacion_id === params[1]);
      if (op) { op.estatus = 'diferida'; op.intentos = 1; op.ultimo_error = params[0]; }
      return [{ affectedRows: 1 }];
    }
    if (sql.includes("AND estatus = 'aplicada' LIMIT 1")) {
      const op = state.operaciones.find((o) => o.estatus === 'aplicada');
      return [op ? [{ operacion_id: op.operacion_id }] : []];
    }
    if (sql.includes('COALESCE(o.fecha_fin_acceso, s.acceso_hasta) <= NOW()')) return [state.finalizarFilas];
    if (sql.includes("o.estatus IN ('pendiente','en_proceso','diferida')")) return [state.pendientes];
    if (sql.startsWith('SELECT * FROM membresia_operaciones WHERE operacion_id = ?')) {
      const op = state.operaciones.find((o) => o.operacion_id === params[0]);
      return [op ? [op] : []];
    }
    if (sql.startsWith('UPDATE membresia_operaciones')) return [{ affectedRows: 1 }];
    if (sql.startsWith('UPDATE membresia_suscripciones SET operacion_actual_id')) {
      state.suscripcion.operacion_actual_id = params[0];
      return [{ affectedRows: 1 }];
    }
    if (sql.startsWith('UPDATE membresia_suscripciones SET estatus_acceso')) {
      Object.assign(state.suscripcion, { estatus_acceso: 'suspendido_por_cobro' });
      return [{ affectedRows: 1 }];
    }
    if (sql.startsWith('DELETE FROM membresia_suscripcion_actual')) return [{ affectedRows: 1 }];
    return [[], []];
  };

  const mp = {
    cancelarSuscripcion: async () => { state.cancelarLlamadas += 1; return { id: 'pre-99', status: 'canceled' }; },
    obtenerSuscripcion: async () => {
      state.obtenerLlamadas += 1;
      return {
        id: 'pre-99',
        status: state.mpStatus,
        external_reference: state.suscripcion.mp_external_reference,
        collector_id: '3887137756',
      };
    },
  };
  const eventos = {
    registrarHistorial: async (datos) => { state.historial.push(datos); return true; },
    crearNotificacion: async (datos) => { state.notificaciones.push(datos); return true; },
  };

  require.cache[paths.db] = { id: paths.db, filename: paths.db, loaded: true, exports: { query, getConnection: async () => ({ query, release() {} }) } };
  require.cache[paths.mp] = { id: paths.mp, filename: paths.mp, loaded: true, exports: mp };
  require.cache[paths.eventos] = { id: paths.eventos, filename: paths.eventos, loaded: true, exports: eventos };
  require.cache[paths.cobros] = { id: paths.cobros, filename: paths.cobros, loaded: true, exports: { conBloqueoUsuario: async (id, fn) => fn() } };

  return require('../utils/membresia-cancelacion');
}

test('cancelación confirma con GET y aplica estados, historial y notificación', async () => {
  const state = makeState();
  const mod = install(state);
  const resultado = await mod.solicitarCancelacion(5, 'token-1');

  assert.equal(resultado.aplicada, true);
  assert.equal(state.cancelarLlamadas, 1);
  assert.equal(state.obtenerLlamadas, 1);
  assert.equal(state.suscripcion.estatus_cobro, 'cancelada');
  assert.equal(state.suscripcion.estatus_acceso, 'activo_con_cancelacion');
  assert.equal(state.operaciones[0].estatus, 'aplicada');
  assert.equal(state.notificaciones[0].tipo, 'cancelacion_confirmada');
  assert.equal(state.historial[0].motivo, 'cancelacion_confirmada');
});

test('el mismo token de idempotencia no cancela dos veces', async () => {
  const state = makeState();
  const mod = install(state);
  await mod.solicitarCancelacion(5, 'token-1');
  const segundo = await mod.solicitarCancelacion(5, 'token-1');

  assert.equal(segundo.ya_existente, true);
  assert.equal(state.cancelarLlamadas, 1);
  assert.equal(state.operaciones.length, 1);
});

test('PUT exitoso sin GET cancelado queda diferido y no cambia el acceso', async () => {
  const state = makeState({ mpStatus: 'authorized' });
  const mod = install(state);
  const resultado = await mod.solicitarCancelacion(5, 'token-1');

  assert.equal(resultado.aplicada, false);
  assert.equal(resultado.estatus, 'diferida');
  assert.equal(state.suscripcion.estatus_cobro, 'al_corriente');
  assert.equal(state.operaciones[0].estatus, 'diferida');
  assert.equal(state.notificaciones.length, 0);
});

test('un webhook de cancelación aplica el cambio de forma idempotente', async () => {
  const state = makeState();
  const mod = install(state);
  const datos = { id: 'pre-99', status: 'canceled', external_reference: 'calorix-nut-5-sub-99-test', collector_id: '3887137756' };

  const primero = await mod.confirmarCancelacionWebhook(99, datos);
  const segundo = await mod.confirmarCancelacionWebhook(99, datos);

  assert.equal(primero.aplicada, true);
  assert.equal(segundo.motivo, 'ya_aplicada');
  assert.equal(state.notificaciones.length, 1);
});

test('el worker finaliza el acceso y libera el slot tras la fecha pagada', async () => {
  const state = makeState({
    suscripcion: baseSuscripcion({ estatus_cobro: 'cancelada', estatus_acceso: 'activo_con_cancelacion', mp_status: 'canceled' }),
    finalizarFilas: [{
      suscripcion_id: 99,
      usuario_id: 5,
      estatus_cobro: 'cancelada',
      mp_status: 'canceled',
      fecha_fin: '2020-01-01 00:00:00',
    }],
  });
  const mod = install(state);
  await mod.finalizarCancelaciones();

  assert.equal(state.suscripcion.estatus_acceso, 'suspendido_por_cobro');
  assert.ok(state.updates.some((u) => u.sql.startsWith('DELETE FROM membresia_suscripcion_actual')));
  assert.equal(state.notificaciones[0].tipo, 'acceso_finalizado_por_cancelacion');
});

test('la cancelación cierra el cambio de plan y restaura el precio local del plan contratado', async () => {
  const cambio = {
    operacion_id: 5,
    suscripcion_id: 99,
    tipo: 'cambio_plan',
    estatus: 'diferida',
    plan_nuevo_id: 2,
    monto_nuevo: 699,
    fecha_estimada_aplicacion: '2026-12-28 17:00:00',
  };
  const state = makeState({
    suscripcion: baseSuscripcion({ plan_programado_id: 2, monto_acordado: 699 }),
    operaciones: [cambio],
    siguienteId: 6,
  });
  const mod = install(state);
  await mod.solicitarCancelacion(5, 'token-1');

  assert.equal(state.suscripcion.estatus_cobro, 'cancelada');
  assert.equal(state.suscripcion.plan_programado_id, null);
  assert.equal(state.suscripcion.monto_acordado, 499);
  assert.equal(state.suscripcion.acceso_hasta, '2026-12-28 17:00:00');
  assert.equal(cambio.estatus, 'revertida');
  assert.equal(cambio.plan_nuevo_id, 2);
  assert.equal(cambio.monto_nuevo, 699);
});

test('el worker reenvía el PUT de cancelación si la solicitud original no llegó a MP', async () => {
  const operacion = {
    operacion_id: 1,
    suscripcion_id: 99,
    usuario_id: 5,
    causa: 'cancelacion_final',
    estatus: 'diferida',
    intentos: 1,
    actualizado_en: '2020-01-01 00:00:00',
    mp_preapproval_id: 'pre-99',
    mp_external_reference: 'calorix-nut-5-sub-99-test',
  };
  const state = makeState({
    operaciones: [operacion],
    pendientes: [operacion],
  });
  const mod = install(state);
  await mod.reintentarCancelacionesPendientes();

  assert.equal(state.cancelarLlamadas, 1);
  assert.equal(state.obtenerLlamadas, 1);
  assert.equal(state.suscripcion.estatus_cobro, 'cancelada');
  assert.equal(operacion.estatus, 'aplicada');
});
