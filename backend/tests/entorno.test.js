const test = require('node:test');
const assert = require('node:assert/strict');

const modulo = require.resolve('../utils/entorno');

function cargar(mpEnv) {
  delete require.cache[modulo];
  if (mpEnv === undefined) delete process.env.MP_ENV;
  else process.env.MP_ENV = mpEnv;
  return require('../utils/entorno');
}

test('sin MP_ENV el entorno es producción y carga backend/.env', () => {
  const entorno = cargar(undefined);
  assert.equal(entorno.activo(), 'production');
  assert.equal(entorno.archivoEnv(), '.env');
  assert.equal(entorno.liveModeEsperado(), 1);
  assert.equal(entorno.nombreBloqueo('webhook_worker'), 'calorix_production_webhook_worker');
});

test('MP_ENV=test carga backend/.env.test y espera webhooks live_mode=false', () => {
  const entorno = cargar('test');
  assert.equal(entorno.activo(), 'test');
  assert.equal(entorno.archivoEnv(), '.env.test');
  assert.equal(entorno.liveModeEsperado(), 0);
  assert.equal(entorno.nombreBloqueo('webhook_worker'), 'calorix_test_webhook_worker');
});

test('un MP_ENV desconocido no cambia el entorno productivo', () => {
  const entorno = cargar('otro');
  assert.equal(entorno.activo(), 'production');
  assert.equal(entorno.archivoEnv(), '.env');
});
