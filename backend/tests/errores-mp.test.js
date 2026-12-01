const test = require('node:test');
const assert = require('node:assert/strict');
const { resumenErrorMP } = require('../utils/creacion-recuperacion');
const { validarBodyPreapproval, correoPagador } = require('../utils/mercadopago');
const membresiaRoutes = require('../routes/membresia');

function bodyValido() {
  return {
    reason: 'Membresía Calorix - Estándar',
    external_reference: 'calorix-nut-1-sub-1-ejemplo',
    payer_email: 'persona@example.com',
    auto_recurring: {
      frequency: 1,
      frequency_type: 'months',
      transaction_amount: 499,
      currency_id: 'MXN',
    },
    back_url: 'https://ejemplo.example.com/consultorio/membresia',
    status: 'pending',
  };
}

test('resumenErrorMP redacta correos, URLs e identificadores y conserva códigos', () => {
  const error = new Error('Mercado Pago respondió 400 para persona@example.com');
  error.status = 400;
  error.datos = {
    message: 'Invalid payer_email persona@example.com en https://privado.example.com/x con calorix-nut-1-sub-1-565332a4-908c-4594-9023-f5eee18efc6a',
    error_code: 4001,
    cause: [{ code: 'invalid_email' }, { code: 'bad_param' }],
  };

  const resumen = resumenErrorMP(error);

  assert.ok(resumen.mensaje.length <= 2000);
  assert.doesNotMatch(resumen.mensaje, /persona@example\.com/);
  assert.doesNotMatch(resumen.mensaje, /https:\/\//);
  assert.match(resumen.mensaje, /<correo>/);
  assert.doesNotMatch(resumen.mensaje, /calorix-nut-/);
  assert.match(resumen.mensaje, /<id>/);
  assert.equal(resumen.codigo, '4001');
  assert.match(resumen.mensaje, /invalid_email/);
});

test('resumenErrorMP limita mensajes extensos', () => {
  const error = new Error('mensaje extenso '.repeat(300));
  error.datos = { message: 'detalle extenso '.repeat(300) };

  const resumen = resumenErrorMP(error);

  assert.equal(resumen.mensaje.length, 2000);
});

test('resumenErrorMP redacta URLs y hosts sin esquema', () => {
  const error = new Error('fallo');
  error.datos = { message: 'revisa privado.example.com/ruta, www.privado.example.com y localhost:3002/api' };

  const resumen = resumenErrorMP(error);

  assert.doesNotMatch(resumen.mensaje, /privado\.example\.com/);
  assert.doesNotMatch(resumen.mensaje, /localhost:3002/);
  assert.match(resumen.mensaje, /<url>/);
  assert.match(resumen.mensaje, /<host>/);
});

test('armarBodyMp incluye notification_url en TEST derivada de MP_BACK_URL', () => {
  const entornoOriginal = process.env.MP_ENV;
  process.env.MP_ENV = 'test';
  const plan = { nombre: 'Estándar', monto: 499, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' };
  const backUrl = 'https://host-test.example.com/consultorio/membresia';

  const body = membresiaRoutes.armarBodyMp(plan, 'persona@example.com', backUrl, 'ref-test');
  assert.equal(body.notification_url, 'https://host-test.example.com/api/webhooks');

  process.env.MP_ENV = 'production';
  const bodyProduccion = membresiaRoutes.armarBodyMp(plan, 'persona@example.com', backUrl, 'ref-test');
  assert.equal(bodyProduccion.notification_url, undefined);

  if (entornoOriginal === undefined) delete process.env.MP_ENV;
  else process.env.MP_ENV = entornoOriginal;
});

test('resumenErrorMP redacta tokens y secretos en texto libre', () => {
  const error = new Error('fallo');
  error.datos = {
    message: 'token APP_USR-1-2-3-4-5 client_secret=abc123 Authorization: Bearer xyz',
  };

  const resumen = resumenErrorMP(error);

  assert.doesNotMatch(resumen.mensaje, /APP_USR-/);
  assert.doesNotMatch(resumen.mensaje, /abc123/);
  assert.match(resumen.mensaje, /<token>/);
  assert.match(resumen.mensaje, /client_secret=<redactado>/);
  assert.match(resumen.mensaje, /Bearer <redactado>/);
});

test('resumenErrorMP sanitiza error_code, code, status y cause[].code', () => {
  const error = new Error('fallo');
  error.datos = {
    error_code: 'persona@example.com',
    code: 'privado.example.com/x',
    status: 'APP_USR-1-2-3-4-5',
    cause: [{ code: 'localhost:3002/ruta' }, { code: 'invalid_email' }],
  };

  const resumen = resumenErrorMP(error);

  assert.equal(resumen.codigo, '<correo>');
  assert.doesNotMatch(resumen.mensaje, /persona@example\.com/);
  assert.doesNotMatch(resumen.mensaje, /privado\.example\.com/);
  assert.doesNotMatch(resumen.mensaje, /APP_USR-/);
  assert.doesNotMatch(resumen.mensaje, /localhost:3002/);
  assert.match(resumen.mensaje, /<host>/);
  assert.match(resumen.mensaje, /<token>/);
  assert.match(resumen.mensaje, /invalid_email/);
});

test('estatusErrorMp conserva errores 4xx de MP en TEST y mantiene 502 en producción', () => {
  const entornoOriginal = process.env.MP_ENV;
  process.env.MP_ENV = 'test';
  assert.equal(membresiaRoutes.estatusErrorMp({ status: 429 }), 429);
  assert.equal(membresiaRoutes.estatusErrorMp({ status: 400 }), 400);

  process.env.MP_ENV = 'production';
  assert.equal(membresiaRoutes.estatusErrorMp({ status: 429 }), 502);

  if (entornoOriginal === undefined) delete process.env.MP_ENV;
  else process.env.MP_ENV = entornoOriginal;
});

test('correoPagador usa el correo de prueba solo en TEST', () => {
  const entornoOriginal = process.env.MP_ENV;
  const pagadorOriginal = process.env.MP_TEST_PAYER_EMAIL;
  process.env.MP_ENV = 'test';
  process.env.MP_TEST_PAYER_EMAIL = ' comprador@testuser.com ';

  assert.equal(correoPagador('nutriologa@gmail.com'), 'comprador@testuser.com');

  process.env.MP_ENV = 'production';
  assert.equal(correoPagador('nutriologa@gmail.com'), 'nutriologa@gmail.com');

  if (entornoOriginal === undefined) delete process.env.MP_ENV;
  else process.env.MP_ENV = entornoOriginal;
  if (pagadorOriginal === undefined) delete process.env.MP_TEST_PAYER_EMAIL;
  else process.env.MP_TEST_PAYER_EMAIL = pagadorOriginal;
});

test('validarBodyPreapproval acepta el cuerpo del flujo pendiente', () => {
  assert.equal(validarBodyPreapproval(bodyValido()), true);
});

test('validarBodyPreapproval rechaza en TEST un pagador igual al vendedor', () => {
  const entornoOriginal = process.env.MP_ENV;
  const vendedorOriginal = process.env.MP_TEST_SELLER_EMAIL;
  process.env.MP_ENV = 'test';
  process.env.MP_TEST_SELLER_EMAIL = 'vendedor@testuser.com';

  const body = bodyValido();
  body.payer_email = 'vendedor@testuser.com';
  assert.throws(() => validarBodyPreapproval(body), /cuenta compradora TEST distinta del vendedor/);

  body.payer_email = 'comprador@testuser.com';
  assert.equal(validarBodyPreapproval(body), true);

  if (entornoOriginal === undefined) delete process.env.MP_ENV;
  else process.env.MP_ENV = entornoOriginal;
  if (vendedorOriginal === undefined) delete process.env.MP_TEST_SELLER_EMAIL;
  else process.env.MP_TEST_SELLER_EMAIL = vendedorOriginal;
});

test('validarBodyPreapproval rechaza campos obligatorios y formatos inválidos', () => {
  const casos = [
    ['sin correo', (body) => { delete body.payer_email; }],
    ['correo inválido', (body) => { body.payer_email = 'no-correo'; }],
    ['back_url http', (body) => { body.back_url = 'http://ejemplo.example.com/retorno'; }],
    ['monto cero', (body) => { body.auto_recurring.transaction_amount = 0; }],
    ['moneda inválida', (body) => { body.auto_recurring.currency_id = 'mxn'; }],
    ['frecuencia inválida', (body) => { body.auto_recurring.frequency_type = 'years'; }],
    ['status inválido', (body) => { body.status = 'authorized'; }],
  ];

  for (const [nombre, mutar] of casos) {
    const body = bodyValido();
    mutar(body);
    assert.throws(
      () => validarBodyPreapproval(body),
      (error) => error.status === 400,
      nombre
    );
  }
});
