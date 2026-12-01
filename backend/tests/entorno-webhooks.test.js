const test = require('node:test');
const assert = require('node:assert/strict');

function install(mpEnv) {
  const paths = {
    db: require.resolve('../db'),
    mp: require.resolve('../utils/mercadopago'),
    verificacion: require.resolve('../utils/verificacion'),
    sync: require.resolve('../utils/membresia-sync'),
    cobros: require.resolve('../utils/membresia-cobros'),
    creacion: require.resolve('../utils/creacion-recuperacion'),
    cancelacion: require.resolve('../utils/membresia-cancelacion'),
    entorno: require.resolve('../utils/entorno'),
    processor: require.resolve('../utils/webhook-processor'),
  };
  for (const p of Object.values(paths)) delete require.cache[p];

  process.env.MP_ENV = mpEnv;
  const estado = { consultas: [], actualizaciones: [] };

  const db = {
    query: async (sqlArg, params = []) => {
      const sql = String(sqlArg).replace(/\s+/g, ' ');
      estado.consultas.push({ sql, params });
      return [[], []];
    },
  };
  const sinOperaciones = {
    verificarSuscripcion: async () => ({ mpStatus: 'authorized' }),
    verificarPago: async () => ({ estatus: 'approved' }),
    sincronizarSuscripcion: async () => ({}),
    esSuscripcionVigente: async () => true,
    adoptarSiEnCreacion: async () => ({ adoptada: false }),
    confirmarCancelacionWebhook: async () => ({ aplicada: false }),
    obtenerSuscripcion: async () => ({}),
  };

  require.cache[paths.db] = { id: paths.db, filename: paths.db, loaded: true, exports: db };
  require.cache[paths.mp] = { id: paths.mp, filename: paths.mp, loaded: true, exports: { obtenerSuscripcion: sinOperaciones.obtenerSuscripcion } };
  require.cache[paths.verificacion] = { id: paths.verificacion, filename: paths.verificacion, loaded: true, exports: { verificarSuscripcion: sinOperaciones.verificarSuscripcion, verificarPago: sinOperaciones.verificarPago } };
  require.cache[paths.sync] = { id: paths.sync, filename: paths.sync, loaded: true, exports: { sincronizarSuscripcion: sinOperaciones.sincronizarSuscripcion } };
  require.cache[paths.cobros] = { id: paths.cobros, filename: paths.cobros, loaded: true, exports: { esSuscripcionVigente: sinOperaciones.esSuscripcionVigente } };
  require.cache[paths.creacion] = { id: paths.creacion, filename: paths.creacion, loaded: true, exports: { adoptarSiEnCreacion: sinOperaciones.adoptarSiEnCreacion } };
  require.cache[paths.cancelacion] = { id: paths.cancelacion, filename: paths.cancelacion, loaded: true, exports: { confirmarCancelacionWebhook: sinOperaciones.confirmarCancelacionWebhook } };

  const conexion = {
    query: async (sqlArg, params = []) => {
      const sql = String(sqlArg).replace(/\s+/g, ' ');
      estado.actualizaciones.push({ sql, params });
      return [{ affectedRows: 1 }, []];
    },
    beginTransaction: async () => {},
    commit: async () => {},
    rollback: async () => {},
  };

  return { modulo: require('../utils/webhook-processor'), estado, conexion };
}

test('producción descarta webhooks de TEST sin tocar la suscripción', async () => {
  const { modulo, estado, conexion } = install('production');
  const resultado = await modulo.procesarEventoCapturado(conexion, {
    evento_id: 7,
    topic: 'payment',
    accion: 'payment.created',
    data_id: 'pago-test',
    live_mode: 0,
  });

  assert.equal(resultado.omitido, true);
  assert.equal(resultado.motivo, 'live_mode_no_correspondiente');
  assert.ok(estado.actualizaciones.some((u) => u.params.includes('live_mode_no_correspondiente')));
  assert.ok(!estado.consultas.some((c) => c.sql.includes('FROM membresia_suscripciones')));
});

test('TEST acepta webhooks live_mode=false y continúa al filtro de tópico', async () => {
  const { modulo, estado, conexion } = install('test');
  const resultado = await modulo.procesarEventoCapturado(conexion, {
    evento_id: 8,
    topic: 'topico_no_permitido',
    accion: 'otro.created',
    data_id: 'pago-test',
    live_mode: false,
  });

  assert.equal(resultado.omitido, true);
  assert.equal(resultado.motivo, 'topico_o_accion_no_permitidos');
  assert.ok(!estado.actualizaciones.some((u) => u.params.includes('live_mode_no_correspondiente')));
});

test('TEST acepta webhooks live_mode=true y continúa al filtro de tópico', async () => {
  const { modulo, estado, conexion } = install('test');
  const resultado = await modulo.procesarEventoCapturado(conexion, {
    evento_id: 9,
    topic: 'topico_no_permitido',
    accion: 'otro.created',
    data_id: 'pago-test',
    live_mode: true,
  });

  assert.equal(resultado.omitido, true);
  assert.equal(resultado.motivo, 'topico_o_accion_no_permitidos');
  assert.ok(!estado.actualizaciones.some((u) => u.params.includes('live_mode_no_correspondiente')));
});
