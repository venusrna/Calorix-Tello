const express = require('express');
const crypto = require('crypto');
const db = require('../db');
const mercadopago = require('../utils/mercadopago');
const planes = require('../utils/membresia-planes');
const { sincronizarSuscripcion } = require('../utils/membresia-sync');
const creacion = require('../utils/creacion-recuperacion');
const cancelacion = require('../utils/membresia-cancelacion');
const cambioPlan = require('../utils/membresia-cambio-plan');
const { normalizeText, toPositiveInteger, esDuplicado } = require('../utils/validation');
const entorno = require('../utils/entorno');

const router = express.Router();

const ESTADO_RESERVA = 'en_proceso_creacion';
const ESTADO_RECONCILIAR = 'reconciliar_creacion';

function fallo(res, status, mensaje) {
  return res.status(status).json({ error: mensaje });
}

function estatusErrorMp(error) {
  const status = Number(error && error.status);
  if (entorno.activo() === 'test' && Number.isInteger(status) && status >= 400 && status < 500) return status;
  return 502;
}

function nivelAcceso(suscripcion) {
  if (
    suscripcion.estatus_acceso === 'activo' ||
    suscripcion.estatus_acceso === 'activo_con_cancelacion' ||
    suscripcion.estatus_cobro === 'rechazado_en_tolerancia'
  ) {
    return 'completo';
  }
  if (suscripcion.estatus_acceso === 'suspendido_por_cobro') return 'solo_lectura';
  return 'sin_acceso';
}

function armarBodyMp(plan, correo, backUrl, externalReference) {
  const body = {
    reason: `Membresía Calorix - ${plan.nombre}`,
    external_reference: externalReference,
    payer_email: correo,
    auto_recurring: {
      frequency: plan.frecuencia,
      frequency_type: plan.frecuencia_tipo,
      transaction_amount: Number(plan.monto),
      currency_id: plan.moneda,
    },
    back_url: backUrl,
    status: 'pending',
  };
  if (entorno.activo() === 'test') {
    const notificationUrl = mercadopago.notificationUrlDesdeBackUrl(backUrl);
    if (notificationUrl) body.notification_url = notificationUrl;
  }
  return body;
}

function nombreBloqueo(usuarioId) {
  return `calorix_sus_${usuarioId}`;
}

async function adquirirBloqueo(conexion, nombre) {
  const [filas] = await conexion.query('SELECT GET_LOCK(?, 5) AS adquirido', [nombre]);
  return Boolean(filas[0] && Number(filas[0].adquirido) === 1);
}

async function liberarBloqueo(conexion, nombre) {
  for (let intento = 0; intento < 2; intento += 1) {
    try {
      const [filas] = await conexion.query('SELECT RELEASE_LOCK(?) AS liberado', [nombre]);
      const valor = filas[0] ? filas[0].liberado : null;
      if (Number(valor) === 1) {
        return true;
      }
    } catch (error) {
      console.error('Error al liberar bloqueo de suscripción:', error.message);
    }
  }
  return false;
}

function esIncertidumbreMp(error) {
  if (!error || !error.status) return true;
  if (error.status === 408 || error.status === 429) return true;
  return error.status >= 500;
}

async function marcarReconciliacion(suscripcionId, estado) {
  await db.query(
    'UPDATE membresia_suscripciones SET estatus_cobro = ?, sincronizado_en = NOW() WHERE suscripcion_id = ?',
    [estado, suscripcionId]
  );
}

router.get('/estado', async (req, res) => {
  try {
    const [filas] = await db.query(
      `SELECT s.suscripcion_id,
              s.plan_actual_id,
              s.plan_programado_id,
               s.mp_status,
               s.mp_preapproval_id,
               s.estatus_cobro,
              s.estatus_acceso,
              s.estatus_limites,
              s.monto_acordado,
              s.moneda_acordada,
              s.frecuencia_acordada,
              s.frecuencia_tipo_acordado,
              s.init_point,
              s.fecha_proximo_cobro,
              s.acceso_hasta,
              s.cambio_aplicacion,
              s.fecha_expiracion_contratacion,
              s.fecha_primer_rechazo,
              s.fecha_limite_tolerancia,
              s.fecha_suspension,
              s.fecha_reactivacion,
              s.ultimo_rechazo_motivo,
              s.fase_creacion,
              s.creado_en,
              s.actualizado_en,
              p.codigo AS plan_codigo,
              p.nombre AS plan_nombre,
               pp.codigo AS plan_programado_codigo,
               pp.nombre AS plan_programado_nombre,
               o.operacion_id, o.tipo AS operacion_tipo, o.estatus AS operacion_estatus,
               o.fecha_fin_acceso, o.fecha_estimada_aplicacion,
               c.operacion_id AS cambio_operacion_id, c.estatus AS cambio_estatus,
               c.fecha_estimada_aplicacion AS cambio_fecha_estimada,
               c.monto_nuevo AS cambio_monto, c.moneda_nueva AS cambio_moneda
       FROM membresia_suscripciones s
       JOIN membresia_planes p ON p.plan_membresia_id = s.plan_actual_id
       LEFT JOIN membresia_planes pp ON pp.plan_membresia_id = s.plan_programado_id
       LEFT JOIN membresia_operaciones o
         ON o.operacion_id = s.operacion_actual_id AND o.tipo = 'cancelacion_final'
       LEFT JOIN membresia_operaciones c
         ON c.suscripcion_id = s.suscripcion_id AND c.tipo = 'cambio_plan'
           AND c.estatus IN ('en_proceso','diferida')
       WHERE s.usuario_id = ?
       ORDER BY s.creado_en DESC
       LIMIT 1`,
      [req.user.usuario_id]
    );

    const suscripcion = filas[0] || null;
    if (suscripcion) suscripcion.nivel_acceso = nivelAcceso(suscripcion);
    const planesActivos = await planes.obtenerPlanesActivos();
    const limites = suscripcion ? await planes.obtenerLimites(suscripcion.plan_actual_id) : [];

    return res.json({ suscripcion, limites, planes: planesActivos });
  } catch (error) {
    console.error('Error al consultar estado de membresía:', error.message);
    return fallo(res, 500, 'No se pudo consultar el estado de la membresía');
  }
});

router.post('/suscribir', async (req, res) => {
  const codigo = normalizeText(req.body && req.body.plan_codigo);
  if (!codigo) {
    return fallo(res, 400, 'plan_codigo es obligatorio');
  }

  const plan = await planes.obtenerPlanPorCodigo(codigo.toLowerCase());
  if (!plan) {
    return fallo(res, 400, 'El plan solicitado no está disponible');
  }

  const [usuarios] = await db.query(
    'SELECT correo FROM clinica_usuarios WHERE usuario_id = ? AND activo = 1 LIMIT 1',
    [req.user.usuario_id]
  );
  const correo = mercadopago.correoPagador(normalizeText(usuarios[0] && usuarios[0].correo));
  if (!correo) {
    return fallo(res, 400, 'El usuario autenticado no tiene correo vigente registrado');
  }

  const backUrl = normalizeText(process.env.MP_BACK_URL);
  if (!backUrl) {
    return fallo(res, 500, 'MP_BACK_URL no está configurado');
  }

  const conexion = await db.getConnection();
  const bloqueo = nombreBloqueo(req.user.usuario_id);
  let adquirido = false;
  let suscripcionId;
  let externalReference;
  let bodyMp = null;
  let intentoId = null;

  try {
    adquirido = await adquirirBloqueo(conexion, bloqueo);
    if (!adquirido) {
      return fallo(res, 409, 'Ya hay una operación de suscripción en curso');
    }

    if (entorno.activo() === 'test') {
      const [recientes] = await conexion.query(
        `SELECT intento_id FROM membresia_creacion_intentos
         WHERE usuario_id = ? AND http_status = '429'
           AND creado_en > DATE_SUB(NOW(), INTERVAL 2 MINUTE)
         LIMIT 1`,
        [req.user.usuario_id]
      );
      if (recientes.length) {
        return fallo(res, 429, 'Mercado Pago limitó los intentos; espera unos minutos antes de contratar de nuevo');
      }
    }

    await conexion.beginTransaction();

    const [slots] = await conexion.query(
      'SELECT suscripcion_id FROM membresia_suscripcion_actual WHERE usuario_id = ? LIMIT 1',
      [req.user.usuario_id]
    );

    if (slots.length > 0) {
      const [actuales] = await conexion.query(
        `SELECT suscripcion_id, mp_preapproval_id, mp_external_reference, estatus_cobro
         FROM membresia_suscripciones
         WHERE suscripcion_id = ?
         LIMIT 1`,
        [slots[0].suscripcion_id]
      );

      const estadoActual = actuales[0] && actuales[0].estatus_cobro;
      if (
        !actuales.length ||
        actuales[0].mp_preapproval_id ||
        estadoActual === ESTADO_RESERVA ||
        estadoActual === ESTADO_RECONCILIAR
      ) {
        await conexion.rollback();
        return fallo(res, 409, 'Ya existe una suscripción en proceso, activa o pendiente de reconciliación');
      }

      suscripcionId = actuales[0].suscripcion_id;
      const uuid = crypto.randomUUID();
      externalReference = actuales[0].mp_external_reference;
      if (!externalReference || !externalReference.includes(`sub-${suscripcionId}`)) {
        externalReference = `calorix-nut-${req.user.usuario_id}-sub-${suscripcionId}-${uuid}`;
      }
      bodyMp = armarBodyMp(plan, correo, backUrl, externalReference);

      await conexion.query(
        `UPDATE membresia_suscripciones
         SET plan_actual_id = ?, monto_acordado = ?, moneda_acordada = ?,
             frecuencia_acordada = ?, frecuencia_tipo_acordado = ?,
             mp_external_reference = ?, estatus_cobro = ?
         WHERE suscripcion_id = ?`,
        [
          plan.plan_membresia_id,
          plan.monto,
          plan.moneda,
          plan.frecuencia,
          plan.frecuencia_tipo,
          externalReference,
          ESTADO_RESERVA,
          suscripcionId,
        ]
      );
    } else {
      const uuid = crypto.randomUUID();
      externalReference = `calorix-nut-${req.user.usuario_id}-tmp-${uuid}`;
      const [resultado] = await conexion.query(
        `INSERT INTO membresia_suscripciones
         (usuario_id, plan_actual_id, mp_external_reference, payer_email,
          monto_acordado, moneda_acordada, frecuencia_acordada, frecuencia_tipo_acordado,
          estatus_cobro)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          req.user.usuario_id,
          plan.plan_membresia_id,
          externalReference,
          correo,
          plan.monto,
          plan.moneda,
          plan.frecuencia,
          plan.frecuencia_tipo,
          ESTADO_RESERVA,
        ]
      );
      suscripcionId = resultado.insertId;
      externalReference = `calorix-nut-${req.user.usuario_id}-sub-${suscripcionId}-${uuid}`;
      bodyMp = armarBodyMp(plan, correo, backUrl, externalReference);

      await conexion.query(
        'UPDATE membresia_suscripciones SET mp_external_reference = ? WHERE suscripcion_id = ?',
        [externalReference, suscripcionId]
      );

      await conexion.query(
        'INSERT INTO membresia_suscripcion_actual (usuario_id, suscripcion_id) VALUES (?, ?)',
        [req.user.usuario_id, suscripcionId]
      );
    }

    if (entorno.activo() === 'test') {
      try {
        mercadopago.validarBodyPreapproval(bodyMp);
      } catch (error) {
        await conexion.rollback();
        return fallo(res, error.status || 400, error.message);
      }
    }

    intentoId = await creacion.crearIntentoEnTransaccion(
      conexion,
      suscripcionId,
      req.user.usuario_id,
      externalReference,
      bodyMp
    );
    await conexion.commit();

    await creacion.marcarEnviado(intentoId);
  } catch (error) {
    await conexion.rollback();
    if (esDuplicado(error)) {
      return fallo(res, 409, 'Ya hay una operación de suscripción en curso');
    }
    throw error;
  } finally {
    if (adquirido) {
      const liberado = await liberarBloqueo(conexion, bloqueo);
      if (!liberado) {
        console.error('No se pudo liberar el bloqueo de suscripción; se descarta la conexión:', bloqueo);
        conexion.destroy();
      } else {
        conexion.release();
      }
    } else {
      conexion.release();
    }
  }

  let respuestaMp;
  try {
    respuestaMp = await mercadopago.crearSuscripcion(bodyMp);
  } catch (error) {
    console.error('Error al crear suscripción en Mercado Pago:', error.message);
    if (intentoId) await creacion.registrarError(intentoId, error).catch(() => {});
    return fallo(res, estatusErrorMp(error), error.message || 'No se pudo crear la suscripción');
  }

  if (!respuestaMp || !respuestaMp.id || !respuestaMp.init_point) {
    if (intentoId) {
      await creacion.registrarError(intentoId, new Error('Respuesta inválida de Mercado Pago')).catch(() => {});
    }
    return fallo(res, 502, 'Mercado Pago no devolvió los datos de la suscripción; quedó pendiente de reconciliación');
  }

  try {
    await creacion.confirmarIntento(intentoId, respuestaMp);
  } catch (error) {
    console.error('No se pudo confirmar la creación:', error.message);
    return fallo(res, 500, 'La suscripción quedó pendiente de reconciliación');
  }

  return res.status(201).json({
    suscripcion_id: suscripcionId,
    preapproval_id: respuestaMp.id,
    init_point: respuestaMp.init_point,
    estatus_acceso: 'pendiente',
    estatus_cobro: 'pendiente_pago',
  });
});

router.post('/cambiar-plan', async (req, res) => {
  const codigo = req.body && req.body.plan_codigo;
  const token = req.body && req.body.token_idempotencia;
  try {
    const resultado = await cambioPlan.solicitarCambioPlan(req.user.usuario_id, codigo, token);
    return res.status(202).json({
      mensaje: 'Cambio de plan programado. Se aplicará cuando se confirme el próximo cobro; no se realizó ningún cargo adicional.',
      ...resultado,
    });
  } catch (error) {
    return fallo(res, error.status || 502, error.message || 'No se pudo programar el cambio de plan');
  }
});

router.post('/cancelar', async (req, res) => {
  const token = req.body && req.body.token_idempotencia;
  if (!token || typeof token !== 'string') {
    return fallo(res, 400, 'token_idempotencia es obligatorio');
  }
  try {
    const resultado = await cancelacion.solicitarCancelacion(req.user.usuario_id, token);
    return res.status(resultado.aplicada ? 200 : 202).json({
      mensaje: resultado.aplicada
        ? 'Suscripción cancelada. El acceso se conserva hasta el final del periodo pagado.'
        : 'Cancelación solicitada. Su confirmación está en proceso.',
      ...resultado,
    });
  } catch (error) {
    return fallo(res, error.status || 502, error.message || 'No se pudo solicitar la cancelación');
  }
});

router.post('/sincronizar', async (req, res) => {
  try {
    const [slots] = await db.query(
      'SELECT suscripcion_id FROM membresia_suscripcion_actual WHERE usuario_id = ? LIMIT 1',
      [req.user.usuario_id]
    );

    if (!slots.length) {
      return fallo(res, 404, 'No hay una suscripción para sincronizar');
    }

    const resultado = await sincronizarSuscripcion(slots[0].suscripcion_id);
    return res.json(resultado);
  } catch (error) {
    console.error('Error al sincronizar suscripción:', error.message);
    return res.status(error.status || 502).json({ error: error.message || 'No se pudo sincronizar la suscripción' });
  }
});

router.get('/notificaciones', async (req, res) => {
  try {
    const [filas] = await db.query(
      `SELECT notificacion_id, tipo, titulo, mensaje, datos, leida_en, creado_en
       FROM membresia_notificaciones
       WHERE usuario_id = ?
       ORDER BY creado_en DESC, notificacion_id DESC
       LIMIT 100`,
      [req.user.usuario_id]
    );
    return res.json({ notificaciones: filas });
  } catch (error) {
    console.error('Error al consultar notificaciones:', error.message);
    return fallo(res, 500, 'No se pudieron consultar las notificaciones');
  }
});

router.put('/notificaciones/:id/leida', async (req, res) => {
  try {
    const id = toPositiveInteger(req.params.id);
    if (!id) return fallo(res, 400, 'ID de notificación inválido');
    const [resultado] = await db.query(
      `UPDATE membresia_notificaciones
       SET leida_en = COALESCE(leida_en, NOW())
       WHERE notificacion_id = ? AND usuario_id = ?`,
      [id, req.user.usuario_id]
    );
    if (!resultado.affectedRows) return fallo(res, 404, 'Notificación no encontrada');
    return res.json({ mensaje: 'Notificación marcada como leída', notificacion_id: id });
  } catch (error) {
    console.error('Error al marcar notificación:', error.message);
    return fallo(res, 500, 'No se pudo marcar la notificación');
  }
});

router.estatusErrorMp = estatusErrorMp;
router.armarBodyMp = armarBodyMp;

module.exports = router;
