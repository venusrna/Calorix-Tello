const TEMPORALES = new Set([
  'cc_rejected_insufficient_amount',
  'cc_amount_rate_limit_exceeded',
  'cc_rejected_other_reason',
  'cc_rejected_time_out',
  'cc_rejected_expired_operation',
]);

const ACCION_REQUERIDA = new Set([
  'cc_rejected_call_for_authorize',
]);

function categoriaRechazo(statusDetail) {
  const motivo = String(statusDetail || '').toLowerCase();
  if (!motivo || motivo === 'rejected') return 'revision';
  for (const codigo of TEMPORALES) {
    if (motivo.includes(codigo)) return 'temporal';
  }
  for (const codigo of ACCION_REQUERIDA) {
    if (motivo.includes(codigo)) return 'accion_requerida';
  }
  if (motivo.includes('bad_filled') || motivo.includes('expired_card') || motivo.includes('invalid')) {
    return 'accion_requerida';
  }
  return 'metodo_pago';
}

function mensajeRechazo(statusDetail) {
  const categoria = categoriaRechazo(statusDetail);
  if (categoria === 'temporal') {
    return 'Tu pago fue rechazado por una causa temporal. Mercado Pago realizará nuevos intentos automáticos; conserva tu acceso mientras tanto.';
  }
  if (categoria === 'accion_requerida') {
    return 'Tu pago requiere una acción tuya (autorización bancaria o datos correctos). Revisa tu método de pago en Mercado Pago para evitar la suspensión al terminar el plazo de gracia.';
  }
  if (categoria === 'metodo_pago') {
    return 'Tu método de pago fue rechazado. Mercado Pago puede reintentar automáticamente; si el rechazo persiste, actualiza tu método de pago en Mercado Pago antes de que termine el plazo de gracia.';
  }
  return 'Tu pago fue rechazado. Estamos verificando el motivo; conservas el acceso durante el plazo de gracia.';
}

module.exports = {
  categoriaRechazo,
  mensajeRechazo,
};
