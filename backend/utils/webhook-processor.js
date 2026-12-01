const db = require('../db');
const mercadopago = require('./mercadopago');
const verificacion = require('./verificacion');
const { sincronizarSuscripcion } = require('./membresia-sync');
const cobros = require('./membresia-cobros');
const creacion = require('./creacion-recuperacion');
const cancelacion = require('./membresia-cancelacion');
const entorno = require('./entorno');

const TOPICOS_PERMITIDOS = new Set([
  'payment',
  'subscription_preapproval',
  'subscription_authorized_payment',
]);

function enteroPositivo(valor, defecto) {
  const numero = Number(valor);
  return Number.isInteger(numero) && numero > 0 ? numero : defecto;
}

const MAX_INTENTOS = enteroPositivo(process.env.WEBHOOK_MAX_INTENTOS, 5);
const BACKOFF_SEGUNDOS = [60, 300, 900, 3600, 21600];
const STALE_MINUTOS = enteroPositivo(process.env.WEBHOOK_STALE_MINUTOS, 5);
const BATCH_SIZE = enteroPositivo(process.env.WEBHOOK_BATCH_SIZE, 20);
const RECOVERY_BATCH_SIZE = enteroPositivo(process.env.WEBHOOK_RECOVERY_BATCH_SIZE, 100);

function nombreBloqueo(eventoId) {
  return entorno.nombreBloqueo(`webhook_${eventoId}`);
}

function normalizarLiveMode(valor) {
  if (valor === 1 || valor === true || valor === '1') return 1;
  if (valor === 0 || valor === false || valor === '0') return 0;
  return null;
}

async function establecerReadCommitted(conexion) {
  await conexion.query('SET TRANSACTION ISOLATION LEVEL READ COMMITTED');
}

async function adquirirBloqueo(conexion, nombre, timeout) {
  const [filas] = await conexion.query('SELECT GET_LOCK(?, ?) AS adquirido', [nombre, timeout]);
  return Boolean(filas[0] && Number(filas[0].adquirido) === 1);
}

async function liberarBloqueo(conexion, nombre) {
  for (let intento = 0; intento < 2; intento += 1) {
    try {
      const [filas] = await conexion.query('SELECT RELEASE_LOCK(?) AS liberado', [nombre]);
      const valor = filas[0] ? filas[0].liberado : null;
      if (Number(valor) === 1) return true;
    } catch (error) {
      console.error('Error al liberar bloqueo de webhook:', error.message);
    }
  }
  return false;
}

async function liberarReclamo(conexion, reclamo) {
  if (!reclamo || !reclamo.lockAdquirido) return true;
  const liberado = await liberarBloqueo(conexion, reclamo.nombre);
  if (!liberado) {
    console.error('No se pudo liberar el bloqueo del webhook; se descarta la conexión:', reclamo.nombre);
    conexion.__calorixDestruida = true;
    conexion.destroy();
    return false;
  }
  return true;
}

function concatenarError(anterior, motivo) {
  const previo = anterior ? String(anterior) : '';
  const texto = String(motivo || 'error_no_detallado');
  if (!previo) return texto.slice(0, 2000);
  return (previo.slice(0, 1900) + ' | ' + texto).slice(0, 2000);
}

function accionPermitida(topic, accion) {
  if (!accion) return true;
  return String(accion).startsWith(`${topic}.`);
}

async function resolverSuscripcionId(evento) {
  const topic = evento.topic;
  const dataId = evento.data_id;
  if (!dataId) return null;

  if (topic === 'subscription_preapproval') {
    const [locales] = await db.query(
      'SELECT suscripcion_id FROM membresia_suscripciones WHERE mp_preapproval_id = ? LIMIT 1',
      [dataId]
    );
    if (locales.length) return locales[0].suscripcion_id;

    const datos = await mercadopago.obtenerSuscripcion(dataId);
    const referencia = datos && datos.external_reference ? String(datos.external_reference) : null;
    if (!referencia) return null;
    const [porReferencia] = await db.query(
      'SELECT suscripcion_id FROM membresia_suscripciones WHERE mp_external_reference = ? LIMIT 1',
      [referencia]
    );
    return porReferencia.length ? porReferencia[0].suscripcion_id : null;
  }

  if (topic === 'subscription_authorized_payment') {
    const factura = await mercadopago.obtenerFactura(dataId);
    const preapprovalId = factura && factura.preapproval_id ? String(factura.preapproval_id) : null;
    if (!preapprovalId) return null;
    const [locales] = await db.query(
      'SELECT suscripcion_id FROM membresia_suscripciones WHERE mp_preapproval_id = ? LIMIT 1',
      [preapprovalId]
    );
    return locales.length ? locales[0].suscripcion_id : null;
  }

  if (topic === 'payment') {
    const [porPago] = await db.query(
      'SELECT suscripcion_id FROM membresia_facturas WHERE mp_payment_id = ? LIMIT 1',
      [dataId]
    );
    if (porPago.length) return porPago[0].suscripcion_id;

    const pago = await mercadopago.obtenerPago(dataId);
    const referencia = pago && pago.external_reference ? String(pago.external_reference) : null;
    if (!referencia) return null;
    const [porReferencia] = await db.query(
      'SELECT suscripcion_id FROM membresia_suscripciones WHERE mp_external_reference = ? LIMIT 1',
      [referencia]
    );
    return porReferencia.length ? porReferencia[0].suscripcion_id : null;
  }

  return null;
}

async function reclamarEvento(conexion, eventoId, timeout = 5) {
  const nombre = nombreBloqueo(eventoId);
  const lockAdquirido = await adquirirBloqueo(conexion, nombre, timeout);
  if (!lockAdquirido) {
    return { ok: false, motivo: 'bloqueo_no_adquirido', lockAdquirido: false, nombre };
  }

  let enTransaccion = false;
  try {
    await establecerReadCommitted(conexion);
    await conexion.beginTransaction();
    enTransaccion = true;

    const [filas] = await conexion.query(
      `SELECT evento_id, topic, accion, data_id, live_mode, estatus_procesamiento, intentos, error
       FROM membresia_webhook_eventos
       WHERE evento_id = ?
       FOR UPDATE`,
      [eventoId]
    );

    if (!filas.length) {
      await conexion.rollback();
      enTransaccion = false;
      return { ok: false, motivo: 'evento_no_encontrado', lockAdquirido: true, nombre };
    }

    const evento = filas[0];
    if (['procesado', 'en_proceso', 'fallido'].includes(evento.estatus_procesamiento)) {
      await conexion.rollback();
      enTransaccion = false;
      return { ok: false, motivo: 'ya_no_reclamable', lockAdquirido: true, nombre };
    }

    await conexion.query(
      `UPDATE membresia_webhook_eventos
       SET estatus_procesamiento = 'en_proceso', iniciado_en = NOW(),
           procesado = 0, procesado_en = NULL
       WHERE evento_id = ?`,
      [eventoId]
    );
    await conexion.commit();
    enTransaccion = false;

    return { ok: true, evento, lockAdquirido: true, nombre };
  } catch (error) {
    if (enTransaccion) {
      try {
        await conexion.rollback();
      } catch (rollbackError) {
        console.error('Error al hacer rollback del reclamo:', rollbackError.message);
      }
    }
    return { ok: false, motivo: 'error_reclamo', error: error.message, lockAdquirido: true, nombre };
  }
}

async function marcarExito(conexion, eventoId, suscripcionId, motivo = null) {
  await establecerReadCommitted(conexion);
  await conexion.beginTransaction();
  await conexion.query(
    `UPDATE membresia_webhook_eventos
     SET estatus_procesamiento = 'procesado', procesado = 1, procesado_en = NOW(),
         error = ?, siguiente_intento = NULL, iniciado_en = NULL,
         suscripcion_id = COALESCE(?, suscripcion_id)
     WHERE evento_id = ? AND estatus_procesamiento = 'en_proceso'`,
    [motivo, suscripcionId, eventoId]
  );
  await conexion.commit();
}

async function marcarFallo(conexion, eventoId, intentosActuales, errorAnterior, error) {
  const intentos = Number(intentosActuales || 0) + 1;
  const agotado = intentos >= MAX_INTENTOS;
  const indiceBackoff = Math.min(intentos - 1, BACKOFF_SEGUNDOS.length - 1);
  const espera = BACKOFF_SEGUNDOS[indiceBackoff];
  const mensaje = concatenarError(errorAnterior, error && error.message ? error.message : error);
  const expresionSiguiente = agotado ? 'NULL' : `DATE_ADD(NOW(), INTERVAL ${espera} SECOND)`;

  await establecerReadCommitted(conexion);
  await conexion.beginTransaction();
  await conexion.query(
    `UPDATE membresia_webhook_eventos
     SET estatus_procesamiento = ?, intentos = ?,
         siguiente_intento = ${expresionSiguiente},
         iniciado_en = NULL, procesado = 0, procesado_en = NULL, error = ?
     WHERE evento_id = ? AND estatus_procesamiento = 'en_proceso'`,
    [agotado ? 'fallido' : 'pendiente', intentos, mensaje, eventoId]
  );
  await conexion.commit();
}

async function procesarEventoCapturado(conexion, evento) {
  try {
    const liveModeEvento = normalizarLiveMode(evento.live_mode);
    const liveModeAceptado = entorno.activo() === 'test'
      ? liveModeEvento === 0 || liveModeEvento === 1
      : liveModeEvento === entorno.liveModeEsperado();
    if (!liveModeAceptado) {
      await marcarExito(conexion, evento.evento_id, null, 'live_mode_no_correspondiente');
      return { omitido: true, motivo: 'live_mode_no_correspondiente' };
    }

    if (!TOPICOS_PERMITIDOS.has(evento.topic) || !accionPermitida(evento.topic, evento.accion)) {
      await marcarExito(conexion, evento.evento_id, null, 'topico_o_accion_no_permitidos');
      return { omitido: true, motivo: 'topico_o_accion_no_permitidos' };
    }

    const suscripcionId = await resolverSuscripcionId(evento);
    if (!suscripcionId) {
      throw new Error('No se pudo resolver la suscripción asociada al evento');
    }

    const vigente = await cobros.esSuscripcionVigente(suscripcionId);
    if (!vigente) {
      await marcarExito(conexion, evento.evento_id, suscripcionId, 'evento_suscripcion_antigua');
      return { omitido: true, motivo: 'evento_suscripcion_antigua', suscripcion_id: suscripcionId };
    }

    if (evento.topic === 'subscription_preapproval') {
      const adoptado = await creacion.adoptarSiEnCreacion(suscripcionId, evento.data_id);
      if (adoptado.adoptada) {
        await marcarExito(conexion, evento.evento_id, suscripcionId, 'creacion_adoptada');
        return { procesado: true, suscripcion_id: suscripcionId, resultado: adoptado };
      }

      const [local] = await conexion.query(
        'SELECT mp_preapproval_id FROM membresia_suscripciones WHERE suscripcion_id = ? LIMIT 1',
        [suscripcionId]
      );
      if (local.length && local[0].mp_preapproval_id) {
        const estado = await verificacion.verificarSuscripcion(local[0].mp_preapproval_id);
        if (estado.mpStatus === 'canceled') {
          const resultado = await cancelacion.confirmarCancelacionWebhook(suscripcionId, estado);
          await marcarExito(conexion, evento.evento_id, suscripcionId, 'cancelacion_webhook');
          return { procesado: true, suscripcion_id: suscripcionId, resultado };
        }
      }
    }

    let resultado;
    if (evento.topic === 'payment') {
      const pago = await verificacion.verificarPago(evento.data_id);
      if (pago.estatus === 'rejected') {
        resultado = await cobros.registrarRechazo(suscripcionId, evento.data_id);
      } else {
        resultado = await sincronizarSuscripcion(suscripcionId, 'webhook');
      }
    } else {
      resultado = await sincronizarSuscripcion(suscripcionId, 'webhook');
    }

    await marcarExito(conexion, evento.evento_id, suscripcionId);
    return { procesado: true, suscripcion_id: suscripcionId, resultado };
  } catch (error) {
    try {
      await marcarFallo(conexion, evento.evento_id, evento.intentos, evento.error, error);
    } catch (marcadoError) {
      console.error('Error al marcar fallo del evento:', marcadoError.message);
    }
    return { procesado: false, error: error.message };
  }
}

async function procesarEvento(eventoId, timeout = 5) {
  const conexion = await db.getConnection();
  let reclamo = null;

  try {
    reclamo = await reclamarEvento(conexion, eventoId, timeout);
    if (!reclamo.ok) {
      return { omitido: true, motivo: reclamo.motivo };
    }
    return await procesarEventoCapturado(conexion, reclamo.evento);
  } finally {
    const ok = await liberarReclamo(conexion, reclamo);
    if (ok) conexion.release();
  }
}

async function recuperarAbandonados(conexion) {
  let cursor = null;

  while (true) {
    let sql = `SELECT evento_id, iniciado_en
               FROM membresia_webhook_eventos
               WHERE estatus_procesamiento = 'en_proceso'
                 AND iniciado_en < DATE_SUB(NOW(), INTERVAL ? MINUTE)`;
    const params = [STALE_MINUTOS];
    if (cursor) {
      sql += ' AND (iniciado_en, evento_id) > (?, ?)';
      params.push(cursor.iniciado_en, cursor.evento_id);
    }
    sql += ' ORDER BY iniciado_en ASC, evento_id ASC LIMIT ?';
    params.push(RECOVERY_BATCH_SIZE);

    const [filas] = await conexion.query(sql, params);
    if (!filas.length) break;

    for (const fila of filas) {
      cursor = { iniciado_en: fila.iniciado_en, evento_id: fila.evento_id };
      const nombre = nombreBloqueo(fila.evento_id);
      const adquirido = await adquirirBloqueo(conexion, nombre, 0);
      if (!adquirido) continue;

      let enTransaccion = false;
      try {
        await establecerReadCommitted(conexion);
        await conexion.beginTransaction();
        enTransaccion = true;

        const [actuales] = await conexion.query(
          `SELECT evento_id, estatus_procesamiento, intentos, error,
                  (iniciado_en < DATE_SUB(NOW(), INTERVAL ? MINUTE)) AS es_stale
           FROM membresia_webhook_eventos
           WHERE evento_id = ?
           FOR UPDATE`,
          [STALE_MINUTOS, fila.evento_id]
        );

        if (!actuales.length || actuales[0].estatus_procesamiento !== 'en_proceso' || !actuales[0].es_stale) {
          await conexion.rollback();
          enTransaccion = false;
          continue;
        }

        const actual = actuales[0];
        const intentos = Number(actual.intentos || 0) + 1;
        const agotado = intentos >= MAX_INTENTOS;
        const indiceBackoff = Math.min(intentos - 1, BACKOFF_SEGUNDOS.length - 1);
        const espera = BACKOFF_SEGUNDOS[indiceBackoff];
        const mensaje = concatenarError(actual.error, 'recuperado_tras_caida');
        const expresionSiguiente = agotado ? 'NULL' : `DATE_ADD(NOW(), INTERVAL ${espera} SECOND)`;

        await conexion.query(
          `UPDATE membresia_webhook_eventos
           SET estatus_procesamiento = ?, intentos = ?,
               siguiente_intento = ${expresionSiguiente},
               iniciado_en = NULL, procesado = 0, procesado_en = NULL, error = ?
           WHERE evento_id = ?`,
          [agotado ? 'fallido' : 'pendiente', intentos, mensaje, fila.evento_id]
        );
        await conexion.commit();
        enTransaccion = false;
      } catch (error) {
        if (enTransaccion) {
          try {
            await conexion.rollback();
          } catch (rollbackError) {
            console.error('Error al hacer rollback de la recuperación:', rollbackError.message);
          }
        }
        console.error('Error al recuperar evento abandonado:', error.message);
      } finally {
        const liberado = await liberarBloqueo(conexion, nombre);
        if (!liberado) {
          console.error('No se pudo liberar el bloqueo de recuperación; se descarta la conexión:', nombre);
          conexion.__calorixDestruida = true;
          conexion.destroy();
          return;
        }
      }
    }
  }
}

async function seleccionarCandidatos(conexion) {
  await establecerReadCommitted(conexion);
  await conexion.beginTransaction();
  const [filas] = await conexion.query(
    `SELECT evento_id
     FROM membresia_webhook_eventos
     WHERE estatus_procesamiento = 'pendiente'
       AND (siguiente_intento IS NULL OR siguiente_intento <= NOW())
     ORDER BY creado_en ASC, evento_id ASC
     LIMIT ?
     FOR UPDATE SKIP LOCKED`,
    [BATCH_SIZE]
  );
  await conexion.commit();
  return filas.map((fila) => fila.evento_id);
}

module.exports = {
  procesarEvento,
  reclamarEvento,
  procesarEventoCapturado,
  recuperarAbandonados,
  seleccionarCandidatos,
  liberarReclamo,
};
