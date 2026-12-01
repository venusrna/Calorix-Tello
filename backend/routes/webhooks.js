const express = require('express');
const crypto = require('crypto');
const db = require('../db');
const { esDuplicado } = require('../utils/validation');
const { procesarEvento } = require('../utils/webhook-processor');

const router = express.Router();
const TS_TOLERANCIA_SEGUNDOS = 300;

function obtenerDataId(req) {
  const directo = req.query && req.query['data.id'];
  if (typeof directo === 'string' && directo) return directo;
  if (req.query && req.query.data && typeof req.query.data === 'object') {
    const anidado = req.query.data.id;
    if (anidado !== undefined && anidado !== null && anidado !== '') return String(anidado);
  }
  const cuerpo = req.body && req.body.data;
  if (cuerpo && cuerpo.id !== undefined && cuerpo.id !== null && cuerpo.id !== '') {
    return String(cuerpo.id);
  }
  return '';
}

function tsEnSegundos(valor) {
  if (!valor || !/^\d+$/.test(String(valor))) return null;
  const numero = Number(valor);
  if (!Number.isFinite(numero)) return null;
  return String(valor).length > 10 ? Math.floor(numero / 1000) : Math.floor(numero);
}

function validarFirma(req) {
  const secreto = process.env.MP_WEBHOOK_SECRET;
  const cabecera = req.headers['x-signature'];
  if (!secreto || typeof cabecera !== 'string') return false;

  const partes = {};
  for (const fragmento of cabecera.split(',')) {
    const indice = fragmento.indexOf('=');
    if (indice < 0) continue;
    const clave = fragmento.slice(0, indice).trim();
    const valor = fragmento.slice(indice + 1).trim();
    if (clave) partes[clave] = valor;
  }

  const ts = partes.ts;
  const v1 = partes.v1 ? partes.v1.toLowerCase() : null;
  const tsSegundos = tsEnSegundos(ts);
  if (!tsSegundos || !v1) return false;
  if (Math.abs(Math.floor(Date.now() / 1000) - tsSegundos) > TS_TOLERANCIA_SEGUNDOS) {
    return false;
  }

  const dataId = obtenerDataId(req).toLowerCase();
  const requestId = req.headers['x-request-id'];
  const manifiesto = [];
  if (dataId) manifiesto.push(`id:${dataId}`);
  if (requestId) manifiesto.push(`request-id:${requestId}`);
  manifiesto.push(`ts:${ts}`);

  const calculada = crypto
    .createHmac('sha256', secreto)
    .update(`${manifiesto.join(';')};`)
    .digest('hex');

  const esperada = Buffer.from(v1);
  const recibida = Buffer.from(calculada);
  if (esperada.length !== recibida.length) return false;
  return crypto.timingSafeEqual(esperada, recibida);
}

router.post('/', async (req, res) => {
  if (!validarFirma(req)) {
    return res.status(401).json({ error: 'Firma de notificación inválida' });
  }

  const cuerpo = req.body && typeof req.body === 'object' ? req.body : {};
  const topic = typeof cuerpo.type === 'string' ? cuerpo.type : '';
  const accion = typeof cuerpo.action === 'string' ? cuerpo.action : null;
  const dataId = obtenerDataId(req).toLowerCase();
  const requestId = req.headers['x-request-id'] ? String(req.headers['x-request-id']) : null;
  const notificacionId = cuerpo.id !== undefined && cuerpo.id !== null ? String(cuerpo.id) : null;
  const liveMode = cuerpo.live_mode === true ? 1 : 0;
  const baseFingerprint = notificacionId
    ? `${topic}|${notificacionId}|${dataId}`
    : `${topic}|${accion || ''}|${dataId}|${requestId || ''}`;
  const fingerprint = crypto.createHash('sha256').update(baseFingerprint).digest('hex');

  let eventoId = null;
  let duplicado = false;

  try {
    const [resultado] = await db.query(
      `INSERT INTO membresia_webhook_eventos
       (fingerprint, topic, accion, mp_notificacion_id, data_id, mp_request_id, live_mode, firma_valida, payload)
       VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)`,
      [fingerprint, topic, accion, notificacionId, dataId, requestId, liveMode, JSON.stringify(cuerpo)]
    );
    eventoId = resultado.insertId;
  } catch (error) {
    if (esDuplicado(error)) {
      duplicado = true;
    } else {
      console.error('Error al registrar notificación de Mercado Pago:', error.message);
      return res.status(500).json({ error: 'No se pudo registrar la notificación' });
    }
  }

  if (duplicado) {
    return res.status(200).json({ recibido: true, duplicado: true });
  }

  res.status(200).json({ recibido: true, duplicado: false });

  setImmediate(() => {
    procesarEvento(eventoId)
      .then((resultado) => {
        if (resultado && resultado.error) {
          console.error('Error al procesar notificación de Mercado Pago:', resultado.error);
        }
      })
      .catch((error) => {
        console.error('Error al procesar notificación de Mercado Pago:', error.message);
      });
  });
});

module.exports = router;
