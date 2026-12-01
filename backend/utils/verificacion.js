const mercadopago = require('./mercadopago');

function valorNumerico(valor) {
  if (valor === undefined || valor === null || valor === '') return null;
  const numero = Number(valor);
  return Number.isFinite(numero) ? numero : null;
}

function valorComoTexto(valor) {
  if (valor === undefined || valor === null || valor === '') return null;
  return String(valor);
}

function normalizarSuscripcion(datos) {
  const recurrencia = datos && datos.auto_recurring ? datos.auto_recurring : {};
  const resumen = datos && datos.summarized ? datos.summarized : {};

  return {
    id: valorComoTexto(datos && datos.id),
    version: valorNumerico(datos && datos.version),
    mpStatus: valorComoTexto(datos && datos.status),
    monto: valorNumerico(recurrencia.transaction_amount),
    moneda: valorComoTexto(recurrencia.currency_id),
    frecuencia: valorNumerico(recurrencia.frequency),
    frecuenciaTipo: valorComoTexto(recurrencia.frequency_type),
    fechaProximoCobro: valorComoTexto(datos && datos.next_payment_date),
    fechaUltimaModificacion: valorComoTexto(datos && datos.last_modified),
    initPoint: valorComoTexto(datos && datos.init_point),
    externalReference: valorComoTexto(datos && datos.external_reference),
    semaphore: valorComoTexto(resumen.semaphore),
    chargedQuantity: valorNumerico(resumen.charged_quantity),
    pendingChargeQuantity: valorNumerico(resumen.pending_charge_quantity),
    payerId: valorComoTexto(datos && datos.payer_id),
    collectorId: valorComoTexto(datos && datos.collector_id),
    applicationId: valorComoTexto(datos && datos.application_id),
  };
}

function normalizarFactura(datos) {
  const pago = datos && datos.payment ? datos.payment : {};

  return {
    id: valorComoTexto(datos && datos.id),
    preapprovalId: valorComoTexto(datos && datos.preapproval_id),
    externalReference: valorComoTexto(datos && datos.external_reference),
    tipo: valorComoTexto(datos && datos.type),
    estatusFactura: valorComoTexto(datos && datos.status),
    summarized: valorComoTexto(datos && datos.summarized),
    fechaCreacion: valorComoTexto(datos && datos.date_created),
    fechaUltimaModificacion: valorComoTexto(datos && datos.last_modified),
    fechaDebito: valorComoTexto(datos && datos.debit_date),
    monto: valorNumerico(datos && datos.transaction_amount),
    moneda: valorComoTexto(datos && datos.currency_id),
    intentoReintento: valorNumerico(datos && datos.retry_attempt),
    pagoId: valorComoTexto(pago.id),
    estatusPago: valorComoTexto(pago.status),
    statusDetail: valorComoTexto(pago.status_detail),
  };
}

function normalizarPago(datos) {
  return {
    id: valorComoTexto(datos && datos.id),
    estatus: valorComoTexto(datos && datos.status),
    statusDetail: valorComoTexto(datos && datos.status_detail),
    fechaCreacion: valorComoTexto(datos && datos.date_created),
    fechaAprobacion: valorComoTexto(datos && datos.date_approved),
    fechaUltimaActualizacion: valorComoTexto(datos && datos.date_last_updated),
    tipoOperacion: valorComoTexto(datos && datos.operation_type),
    monto: valorNumerico(datos && datos.transaction_amount),
    moneda: valorComoTexto(datos && datos.currency_id),
    externalReference: valorComoTexto(datos && datos.external_reference),
    collectorId: valorComoTexto(datos && datos.collector_id),
  };
}

async function verificarSuscripcion(preapprovalId) {
  const datos = await mercadopago.obtenerSuscripcion(preapprovalId);
  return normalizarSuscripcion(datos);
}

async function verificarFacturas(preapprovalId, opciones = {}) {
  const datos = await mercadopago.buscarFacturas(preapprovalId, opciones);
  const resultados = datos && Array.isArray(datos.results) ? datos.results : [];
  return resultados.map(normalizarFactura);
}

async function verificarPago(paymentId) {
  const datos = await mercadopago.obtenerPago(paymentId);
  return normalizarPago(datos);
}

function esVersionAnterior(versionLocal, versionRemota) {
  if (versionLocal === null || versionLocal === undefined) return false;
  if (versionRemota === null || versionRemota === undefined) return false;
  return Number(versionRemota) < Number(versionLocal);
}

function esFechaAnterior(fechaLocal, fechaRemota) {
  if (!fechaLocal || !fechaRemota) return false;
  const local = new Date(fechaLocal).getTime();
  const remota = new Date(fechaRemota).getTime();
  if (!Number.isFinite(local) || !Number.isFinite(remota)) return false;
  return remota < local;
}

module.exports = {
  normalizarSuscripcion,
  normalizarFactura,
  normalizarPago,
  verificarSuscripcion,
  verificarFacturas,
  verificarPago,
  esVersionAnterior,
  esFechaAnterior,
};
