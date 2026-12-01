const test = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('crypto');

const rutaDb = require.resolve('../db');
const rutaProcessor = require.resolve('../utils/webhook-processor');
const rutaRouter = require.resolve('../routes/webhooks');
const secreto = 'secreto-local-de-prueba';

function firma(dataId, requestId, ts) {
  const partes = [];
  if (dataId) partes.push(`id:${dataId}`);
  if (requestId) partes.push(`request-id:${requestId}`);
  partes.push(`ts:${ts}`);
  const v1 = crypto.createHmac('sha256', secreto).update(`${partes.join(';')};`).digest('hex');
  return `ts=${ts},v1=${v1}`;
}

function respuesta() {
  const res = {
    status(codigo) {
      res.codigo = codigo;
      return res;
    },
    json(cuerpo) {
      res.cuerpo = cuerpo;
      return res;
    },
  };
  return res;
}

function install(duplicado = false) {
  delete require.cache[rutaDb];
  delete require.cache[rutaProcessor];
  delete require.cache[rutaRouter];
  process.env.MP_WEBHOOK_SECRET = secreto;

  const estado = { inserciones: [], procesados: 0 };
  const db = {
    query: async (sql, params = []) => {
      estado.inserciones.push({ sql: String(sql).replace(/\s+/g, ' '), params });
      if (duplicado) {
        const error = new Error('duplicado');
        error.code = 'ER_DUP_ENTRY';
        throw error;
      }
      return [{ insertId: 11 }];
    },
  };
  const processor = {
    procesarEvento: async () => {
      estado.procesados += 1;
      return { procesado: true };
    },
  };

  require.cache[rutaDb] = { id: rutaDb, filename: rutaDb, loaded: true, exports: db };
  require.cache[rutaProcessor] = { id: rutaProcessor, filename: rutaProcessor, loaded: true, exports: processor };

  const router = require(rutaRouter);
  const capa = router.stack.find((item) => item.route && item.route.path === '/');
  const handler = capa.route.stack.find((item) => item.method === 'post').handle;
  return { handler, estado };
}

function solicitud(overrides = {}) {
  const ts = String(Math.floor(Date.now() / 1000));
  const requestId = 'req-local-1';
  const dataId = '123456';
  return Object.assign({
    query: {},
    body: {
      id: 987654,
      type: 'payment',
      action: 'payment.created',
      data: { id: dataId },
      live_mode: false,
    },
    headers: {
      'x-signature': firma(dataId, requestId, ts),
      'x-request-id': requestId,
    },
  }, overrides);
}

test('firma válida registra el evento TEST y lo envía a procesar', async () => {
  const { handler, estado } = install();
  const res = respuesta();

  await handler(solicitud(), res);
  await new Promise((resolve) => setImmediate(resolve));

  assert.equal(res.codigo, 200);
  assert.equal(res.cuerpo.recibido, true);
  assert.equal(res.cuerpo.duplicado, false);
  assert.equal(estado.inserciones.length, 1);
  assert.equal(estado.inserciones[0].params[6], 0);
  assert.match(estado.inserciones[0].sql, /firma_valida/);
  assert.equal(typeof estado.inserciones[0].params[7], 'string');
  assert.equal(estado.procesados, 1);
});

test('firma inválida responde 401 sin registrar ni procesar', async () => {
  const { handler, estado } = install();
  const req = solicitud();
  req.headers['x-signature'] = `ts=${Math.floor(Date.now() / 1000)},v1=${'0'.repeat(64)}`;
  const res = respuesta();

  await handler(req, res);

  assert.equal(res.codigo, 401);
  assert.equal(estado.inserciones.length, 0);
  assert.equal(estado.procesados, 0);
});

test('notificación repetida responde duplicado sin reprocesar', async () => {
  const { handler, estado } = install(true);
  const res = respuesta();

  await handler(solicitud(), res);
  await new Promise((resolve) => setImmediate(resolve));

  assert.equal(res.codigo, 200);
  assert.equal(res.cuerpo.duplicado, true);
  assert.equal(estado.procesados, 0);
});

test('evento incompleto se registra para que el worker lo descarte por tópico', async () => {
  const ts = String(Math.floor(Date.now() / 1000));
  const requestId = 'req-local-incompleto';
  const { handler, estado } = install();
  const req = {
    query: {},
    body: { live_mode: false },
    headers: {
      'x-signature': firma('', requestId, ts),
      'x-request-id': requestId,
    },
  };
  const res = respuesta();

  await handler(req, res);
  await new Promise((resolve) => setImmediate(resolve));

  assert.equal(res.codigo, 200);
  assert.equal(estado.inserciones.length, 1);
  assert.equal(estado.inserciones[0].params[1], '');
  assert.equal(estado.inserciones[0].params[4], '');
  assert.equal(estado.procesados, 1);
});
