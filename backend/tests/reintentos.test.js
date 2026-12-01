const test = require('node:test');
const assert = require('node:assert/strict');
const { categoriaRechazo, mensajeRechazo } = require('../utils/rechazo-pagos');

test('los rechazos temporales se identifican para esperar reintentos automáticos', () => {
  assert.equal(categoriaRechazo('cc_rejected_insufficient_amount'), 'temporal');
  assert.equal(categoriaRechazo('cc_amount_rate_limit_exceeded'), 'temporal');
  assert.match(mensajeRechazo('cc_rejected_insufficient_amount'), /intentos automáticos/);
});

test('los rechazos que requieren acción del usuario no se presentan como automáticos', () => {
  assert.equal(categoriaRechazo('cc_rejected_call_for_authorize'), 'accion_requerida');
  assert.equal(categoriaRechazo('cc_rejected_expired_card'), 'accion_requerida');
  assert.doesNotMatch(mensajeRechazo('cc_rejected_call_for_authorize'), /intentos automáticos/);
  assert.match(mensajeRechazo('cc_rejected_call_for_authorize'), /Mercado Pago/);
});

test('los rechazos permanentes piden actualizar el método de pago', () => {
  assert.equal(categoriaRechazo('cc_rejected_stolen_card'), 'metodo_pago');
  assert.match(mensajeRechazo('cc_rejected_stolen_card'), /actualiza tu método de pago/);
});

test('un detalle desconocido queda en revisión sin afirmar un reintento', () => {
  assert.equal(categoriaRechazo(''), 'revision');
  assert.equal(categoriaRechazo('motivo_no_clasificado'), 'metodo_pago');
  assert.doesNotMatch(mensajeRechazo('motivo_no_clasificado'), /intentos automáticos/);
});
