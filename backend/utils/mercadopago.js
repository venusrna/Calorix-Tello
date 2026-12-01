const MP_API_BASE = (process.env.MP_API_BASE || 'https://api.mercadopago.com').replace(/\/$/, '');
const MP_TIMEOUT_MS = Number(process.env.MP_REQUEST_TIMEOUT_MS || 10000);
const entorno = require('./entorno');

function obtenerAccessToken() {
  const token = process.env.MP_ACCESS_TOKEN;
  if (!token) {
    throw new Error('MP_ACCESS_TOKEN no está configurado');
  }
  return token;
}

async function solicitar(path, { method = 'GET', body, query } = {}) {
  const url = new URL(`${MP_API_BASE}${path}`);

  if (query) {
    for (const [clave, valor] of Object.entries(query)) {
      if (valor !== undefined && valor !== null && valor !== '') {
        url.searchParams.set(clave, String(valor));
      }
    }
  }

  const control = new AbortController();
  const temporizador = setTimeout(() => control.abort(), MP_TIMEOUT_MS);

  try {
    const respuesta = await fetch(url, {
      method,
      headers: {
        Authorization: `Bearer ${obtenerAccessToken()}`,
        Accept: 'application/json',
        'Content-Type': 'application/json',
      },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: control.signal,
    });

    const texto = await respuesta.text();
    let datos = null;
    if (texto) {
      try {
        datos = JSON.parse(texto);
      } catch (error) {
        datos = { respuesta_no_json: texto.slice(0, 500) };
      }
    }

    if (!respuesta.ok) {
      const error = new Error(`Mercado Pago respondió ${respuesta.status}`);
      error.status = respuesta.status;
      error.datos = datos;
      throw error;
    }

    return datos;
  } finally {
    clearTimeout(temporizador);
  }
}

function errorDeValidacion(mensaje) {
  const error = new Error(mensaje);
  error.status = 400;
  return error;
}

function correoPagador(correoLocal) {
  if (entorno.activo() === 'test') {
    const correoPrueba = process.env.MP_TEST_PAYER_EMAIL ? String(process.env.MP_TEST_PAYER_EMAIL).trim() : null;
    if (correoPrueba) return correoPrueba;
  }
  return correoLocal;
}

function notificationUrlDesdeBackUrl(backUrl) {
  try {
    const url = new URL(backUrl);
    return `${url.origin}/api/webhooks`;
  } catch (error) {
    return null;
  }
}

function validarBodyPreapproval(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw errorDeValidacion('Cuerpo de suscripción inválido');
  }
  for (const clave of ['reason', 'external_reference', 'payer_email', 'back_url']) {
    if (typeof body[clave] !== 'string' || !body[clave].trim()) {
      throw errorDeValidacion(`${clave} es obligatorio`);
    }
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(body.payer_email.trim())) {
    throw errorDeValidacion('payer_email no tiene un formato válido');
  }
  if (entorno.activo() === 'test') {
    const vendedor = process.env.MP_TEST_SELLER_EMAIL ? String(process.env.MP_TEST_SELLER_EMAIL).trim() : null;
    if (vendedor && body.payer_email.trim().toLowerCase() === vendedor.toLowerCase()) {
      throw errorDeValidacion('payer_email debe ser una cuenta compradora TEST distinta del vendedor');
    }
  }
  let url;
  try {
    url = new URL(body.back_url);
  } catch (error) {
    throw errorDeValidacion('back_url no tiene un formato válido');
  }
  if (url.protocol !== 'https:' || !url.hostname) {
    throw errorDeValidacion('back_url debe ser HTTPS');
  }
  if (body.status !== 'pending') {
    throw errorDeValidacion('status debe ser pending en el flujo de pago pendiente');
  }
  const recurring = body.auto_recurring;
  if (!recurring || typeof recurring !== 'object' || Array.isArray(recurring)) {
    throw errorDeValidacion('auto_recurring es obligatorio');
  }
  if (!Number.isInteger(recurring.frequency) || recurring.frequency <= 0) {
    throw errorDeValidacion('frequency debe ser un entero positivo');
  }
  if (!['days', 'months'].includes(recurring.frequency_type)) {
    throw errorDeValidacion('frequency_type debe ser days o months');
  }
  const monto = Number(recurring.transaction_amount);
  if (!Number.isFinite(monto) || monto <= 0) {
    throw errorDeValidacion('transaction_amount debe ser un número positivo');
  }
  if (typeof recurring.currency_id !== 'string' || !/^[A-Z]{3}$/.test(recurring.currency_id)) {
    throw errorDeValidacion('currency_id debe ser un código ISO de 3 letras');
  }
  return true;
}

function crearSuscripcion(body) {
  if (entorno.activo() === 'test') validarBodyPreapproval(body);
  return solicitar('/preapproval', { method: 'POST', body });
}

function obtenerSuscripcion(id) {
  return solicitar(`/preapproval/${encodeURIComponent(id)}`);
}

function cancelarSuscripcion(id) {
  return solicitar(`/preapproval/${encodeURIComponent(id)}`, {
    method: 'PUT',
    body: { status: 'canceled' },
  });
}

function actualizarSuscripcion(id, body) {
  return solicitar(`/preapproval/${encodeURIComponent(id)}`, {
    method: 'PUT',
    body,
  });
}

function buscarSuscripciones(query) {
  return solicitar('/preapproval/search', { query });
}

function buscarFacturas(preapprovalId, opciones = {}) {
  return solicitar('/authorized_payments/search', {
    query: { preapproval_id: preapprovalId, ...opciones },
  });
}

function obtenerFactura(id) {
  return solicitar(`/authorized_payments/${encodeURIComponent(id)}`);
}

function obtenerPago(id) {
  return solicitar(`/v1/payments/${encodeURIComponent(id)}`);
}

module.exports = {
  solicitar,
  crearSuscripcion,
  obtenerSuscripcion,
  cancelarSuscripcion,
  actualizarSuscripcion,
  buscarSuscripciones,
  buscarFacturas,
  obtenerFactura,
  obtenerPago,
  validarBodyPreapproval,
  correoPagador,
  notificationUrlDesdeBackUrl,
};
