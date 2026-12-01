const crypto = require('crypto');
const db = require('../db');
const mp = require('./mercadopago');
const eventos = require('./membresia-eventos');
const { conBloqueoUsuario } = require('./membresia-cobros');

const MAX_INTENTOS = 5;
const BACKOFF_SEGUNDOS = [60, 300, 900, 3600, 21600];

function errorConEstado(mensaje, status) {
  const error = new Error(mensaje);
  error.status = status;
  return error;
}

function texto(valor) {
  return valor === undefined || valor === null ? null : String(valor);
}

function verificarRespuesta(datos, suscripcion) {
  if (!datos || !datos.id || String(datos.id) !== String(suscripcion.mp_preapproval_id)) {
    throw errorConEstado('La respuesta de Mercado Pago no corresponde a la suscripción local', 502);
  }
  if (texto(datos.external_reference) !== texto(suscripcion.mp_external_reference)) {
    throw errorConEstado('La referencia externa de Mercado Pago no coincide con la local', 502);
  }
  const collector = process.env.MP_COLLECTOR_ID ? String(process.env.MP_COLLECTOR_ID).trim() : null;
  if (collector && texto(datos.collector_id) !== collector) {
    throw errorConEstado('La suscripción pertenece a otro vendedor', 502);
  }
  return datos;
}

async function obtenerSuscripcionLocal(usuarioId) {
  const [filas] = await db.query(
    `SELECT s.* FROM membresia_suscripcion_actual a
     JOIN membresia_suscripciones s ON s.suscripcion_id = a.suscripcion_id
     WHERE a.usuario_id = ? LIMIT 1`,
    [usuarioId]
  );
  return filas[0] || null;
}

async function obtenerSuscripcionPorId(suscripcionId) {
  const [filas] = await db.query(
    'SELECT * FROM membresia_suscripciones WHERE suscripcion_id = ? LIMIT 1',
    [suscripcionId]
  );
  return filas[0] || null;
}

function puedeSolicitar(suscripcion) {
  if (!suscripcion || !suscripcion.mp_preapproval_id) return false;
  if (['anomalia_duplicados', 'requiere_revision'].includes(suscripcion.fase_creacion)) return false;
  return ['al_corriente', 'pendiente_pago', 'rechazado_en_tolerancia'].includes(suscripcion.estatus_cobro);
}

function fechaFin(suscripcion) {
  return suscripcion.acceso_hasta || suscripcion.fecha_proximo_cobro || null;
}

async function crearOperacion(suscripcion, token, estado = 'en_proceso') {
  const fin = fechaFin(suscripcion);
  const [resultado] = await db.query(
    `INSERT INTO membresia_operaciones
     (suscripcion_id, tipo, estatus, token_idempotencia, mp_status_previo,
      fecha_fin_acceso, fecha_estimada_aplicacion)
     VALUES (?, 'cancelacion_final', ?, ?, ?, ?, ?)`,
    [suscripcion.suscripcion_id, estado, token, suscripcion.mp_status || null, fin, fin]
  );
  await db.query(
    'UPDATE membresia_suscripciones SET operacion_actual_id = ? WHERE suscripcion_id = ?',
    [resultado.insertId, suscripcion.suscripcion_id]
  );
  return resultado.insertId;
}

async function aplicarCancelacion(suscripcion, operacionId, origen = 'api') {
  const [operacion] = await db.query(
    `UPDATE membresia_operaciones
     SET estatus = 'aplicada', fecha_aplicacion = NOW(), mp_status_confirmado = 'canceled'
     WHERE operacion_id = ? AND estatus <> 'aplicada'`,
    [operacionId]
  );
  if (!operacion.affectedRows) return { aplicada: false, motivo: 'ya_aplicada' };

  const [planes] = await db.query(
    `SELECT monto, moneda FROM membresia_planes WHERE plan_membresia_id = ? LIMIT 1`,
    [suscripcion.plan_actual_id]
  );
  const planActual = planes[0] || null;

  await db.query(
    `UPDATE membresia_suscripciones
     SET estatus_cobro = 'cancelada', estatus_acceso = 'activo_con_cancelacion',
         mp_status = 'canceled', plan_programado_id = NULL,
         monto_acordado = COALESCE(?, monto_acordado),
         moneda_acordada = COALESCE(?, moneda_acordada),
         sincronizado_en = NOW()
     WHERE suscripcion_id = ?`,
    [planActual ? planActual.monto : null, planActual ? planActual.moneda : null, suscripcion.suscripcion_id]
  );

  await db.query(
    `UPDATE membresia_operaciones
     SET estatus = 'revertida', fecha_reversion = NOW(),
         ultimo_error = 'sustituida_por_cancelacion'
     WHERE suscripcion_id = ? AND tipo = 'cambio_plan'
       AND estatus IN ('pendiente','en_proceso','diferida')`,
    [suscripcion.suscripcion_id]
  );

  await eventos.registrarHistorial({
    suscripcionId: suscripcion.suscripcion_id,
    estatusAnterior: suscripcion.estatus_cobro,
    estatusNuevo: 'cancelada',
    mpStatusAnterior: suscripcion.mp_status,
    mpStatusNuevo: 'canceled',
    origen,
    motivo: 'cancelacion_confirmada',
    referencia: `preapproval:${suscripcion.mp_preapproval_id}`,
  });
  await eventos.crearNotificacion({
    usuarioId: suscripcion.usuario_id,
    suscripcionId: suscripcion.suscripcion_id,
    tipo: 'cancelacion_confirmada',
    titulo: 'Suscripción cancelada',
    mensaje: 'Tu suscripción fue cancelada. Conservarás el acceso hasta el final del periodo ya pagado.',
    datos: { fecha_fin: fechaFin(suscripcion) },
    referencia: `cancelacion:${suscripcion.mp_preapproval_id}`,
  });
  return { aplicada: true, operacion_id: operacionId, fecha_fin: fechaFin(suscripcion) };
}

async function verificarYCancelar(suscripcion, operacionId, origen = 'api') {
  const datos = await mp.obtenerSuscripcion(suscripcion.mp_preapproval_id);
  verificarRespuesta(datos, suscripcion);
  if (datos.status !== 'canceled') {
    throw errorConEstado('Mercado Pago todavía no confirma la cancelación', 409);
  }
  return aplicarCancelacion(suscripcion, operacionId, origen);
}

async function solicitarCancelacion(usuarioId, token) {
  if (!token || typeof token !== 'string') {
    throw errorConEstado('token_idempotencia es obligatorio', 400);
  }

  return conBloqueoUsuario(usuarioId, async () => {
    const [existentes] = await db.query(
      `SELECT * FROM membresia_operaciones
       WHERE token_idempotencia = ? AND tipo = 'cancelacion_final' LIMIT 1`,
      [token]
    );
    if (existentes.length) {
      return { ...existentes[0], ya_existente: true, aplicada: existentes[0].estatus === 'aplicada' };
    }

    const suscripcion = await obtenerSuscripcionLocal(usuarioId);
    if (!suscripcion) throw errorConEstado('No hay una suscripción activa para cancelar', 404);

    const [enCurso] = await db.query(
      `SELECT operacion_id, estatus FROM membresia_operaciones
       WHERE suscripcion_id = ? AND tipo = 'cancelacion_final'
         AND estatus IN ('pendiente','en_proceso','diferida') LIMIT 1`,
      [suscripcion.suscripcion_id]
    );
    if (enCurso.length) {
      throw errorConEstado('Ya hay una cancelación en curso para esta suscripción', 409);
    }
    if (suscripcion.estatus_cobro === 'cancelada' || suscripcion.mp_status === 'canceled') {
      throw errorConEstado('La suscripción ya está cancelada', 409);
    }
    if (!puedeSolicitar(suscripcion)) {
      throw errorConEstado('La suscripción no permite cancelación en su estado actual', 409);
    }
    if (!fechaFin(suscripcion)) {
      throw errorConEstado('No se pudo determinar el fin del periodo pagado; sincroniza la suscripción antes de cancelar', 409);
    }

    let operacionId;
    try {
      operacionId = await crearOperacion(suscripcion, token);
    } catch (error) {
      if (error && error.code === 'ER_DUP_ENTRY') {
        const [duplicada] = await db.query(
          `SELECT * FROM membresia_operaciones WHERE token_idempotencia = ? LIMIT 1`,
          [token]
        );
        return { ...duplicada[0], ya_existente: true, aplicada: duplicada[0].estatus === 'aplicada' };
      }
      throw error;
    }

    try {
      await mp.cancelarSuscripcion(suscripcion.mp_preapproval_id);
      const resultado = await verificarYCancelar(suscripcion, operacionId);
      return { ...resultado, operacion_id: operacionId };
    } catch (error) {
      await db.query(
        `UPDATE membresia_operaciones
         SET estatus = 'diferida', intentos = 1, ultimo_error = ?
         WHERE operacion_id = ?`,
        [String(error.message || error).slice(0, 2000), operacionId]
      );
      return {
        operacion_id: operacionId,
        estatus: 'diferida',
        aplicada: false,
        mensaje: 'La cancelación fue solicitada pero su confirmación está pendiente. Se reintentará automáticamente.',
      };
    }
  });
}

async function confirmarCancelacionWebhook(suscripcionId, datosMP) {
  const [aplicadas] = await db.query(
    `SELECT operacion_id FROM membresia_operaciones
     WHERE suscripcion_id = ? AND tipo = 'cancelacion_final' AND estatus = 'aplicada' LIMIT 1`,
    [suscripcionId]
  );
  if (aplicadas.length) return { aplicada: false, motivo: 'ya_aplicada' };

  const suscripcion = await obtenerSuscripcionPorId(suscripcionId);
  if (!suscripcion) return { aplicada: false, motivo: 'suscripcion_no_encontrada' };
  verificarRespuesta(datosMP, suscripcion);
  if (datosMP.status !== 'canceled') return { aplicada: false, motivo: 'no_cancelada' };

  return conBloqueoUsuario(suscripcion.usuario_id, async () => {
    const token = crypto.randomUUID();
    const operacionId = await crearOperacion(suscripcion, token, 'en_proceso');
    return aplicarCancelacion(suscripcion, operacionId, 'webhook');
  });
}

async function reintentarCancelacionesPendientes() {
  const [operaciones] = await db.query(
    `SELECT o.*, s.mp_preapproval_id, s.mp_external_reference, s.usuario_id
     FROM membresia_operaciones o
     JOIN membresia_suscripciones s ON s.suscripcion_id = o.suscripcion_id
     WHERE o.tipo = 'cancelacion_final'
       AND o.estatus IN ('pendiente','en_proceso','diferida')
       AND o.intentos < ?
     ORDER BY o.creado_en ASC LIMIT 20`,
    [MAX_INTENTOS]
  );

  for (const operacion of operaciones) {
    try {
      const espera = BACKOFF_SEGUNDOS[Math.min(Number(operacion.intentos || 0), BACKOFF_SEGUNDOS.length - 1)] * 1000;
      const actualizado = operacion.actualizado_en ? new Date(operacion.actualizado_en).getTime() : 0;
      if (Date.now() - actualizado < espera) continue;

      await conBloqueoUsuario(operacion.usuario_id, async () => {
        const [actuales] = await db.query(
          'SELECT * FROM membresia_operaciones WHERE operacion_id = ? LIMIT 1',
          [operacion.operacion_id]
        );
        if (!actuales.length || actuales[0].estatus === 'aplicada') return;
        const suscripcion = await obtenerSuscripcionPorId(actuales[0].suscripcion_id);
        if (!suscripcion) return;

        try {
          await mp.cancelarSuscripcion(suscripcion.mp_preapproval_id);
          const datos = await mp.obtenerSuscripcion(suscripcion.mp_preapproval_id);
          verificarRespuesta(datos, suscripcion);
          if (datos.status === 'canceled') {
            await aplicarCancelacion(suscripcion, operacion.operacion_id, 'job');
            return;
          }
          throw errorConEstado('Mercado Pago todavía no confirma la cancelación', 409);
        } catch (error) {
          const intentos = Number(actuales[0].intentos || 0) + 1;
          await db.query(
            `UPDATE membresia_operaciones
             SET estatus = ?, intentos = ?, ultimo_error = ?
             WHERE operacion_id = ? AND estatus <> 'aplicada'`,
            [intentos >= MAX_INTENTOS ? 'fallida' : 'diferida', intentos, String(error.message || error).slice(0, 2000), operacion.operacion_id]
          );
        }
      });
    } catch (error) {
      console.error('Error al reintentar cancelación:', error.message);
    }
  }
}

async function finalizarCancelaciones() {
  const [filas] = await db.query(
    `SELECT s.suscripcion_id, s.usuario_id, s.estatus_cobro, s.mp_status,
            COALESCE(o.fecha_fin_acceso, s.acceso_hasta) AS fecha_fin
     FROM membresia_suscripciones s
     LEFT JOIN membresia_operaciones o
       ON o.operacion_id = s.operacion_actual_id AND o.tipo = 'cancelacion_final'
     WHERE s.estatus_cobro = 'cancelada'
       AND s.estatus_acceso = 'activo_con_cancelacion'
       AND COALESCE(o.fecha_fin_acceso, s.acceso_hasta) <= NOW()
     LIMIT 50`
  );

  for (const fila of filas) {
    try {
      await conBloqueoUsuario(fila.usuario_id, async () => {
        const suscripcion = await obtenerSuscripcionPorId(fila.suscripcion_id);
        if (!suscripcion || suscripcion.estatus_cobro !== 'cancelada' || suscripcion.estatus_acceso !== 'activo_con_cancelacion') return;
        const fin = fila.fecha_fin || fechaFin(suscripcion);
        if (!fin || new Date(fin).getTime() > Date.now()) return;

        await db.query(
          `UPDATE membresia_suscripciones
           SET estatus_acceso = 'suspendido_por_cobro', fecha_suspension = NOW(), sincronizado_en = NOW()
           WHERE suscripcion_id = ? AND estatus_acceso = 'activo_con_cancelacion'`,
          [suscripcion.suscripcion_id]
        );
        await db.query(
          'DELETE FROM membresia_suscripcion_actual WHERE usuario_id = ? AND suscripcion_id = ?',
          [suscripcion.usuario_id, suscripcion.suscripcion_id]
        );
        await db.query(
          `UPDATE membresia_operaciones SET estatus = 'aplicada', fecha_fin_acceso = ?
           WHERE suscripcion_id = ? AND tipo = 'cancelacion_final' AND estatus = 'aplicada'`,
          [fin, suscripcion.suscripcion_id]
        );
        await eventos.registrarHistorial({
          suscripcionId: suscripcion.suscripcion_id,
          estatusAnterior: 'activo_con_cancelacion',
          estatusNuevo: 'suspendido_por_cobro',
          mpStatusAnterior: suscripcion.mp_status,
          mpStatusNuevo: 'canceled',
          origen: 'job',
          motivo: 'acceso_finalizado_por_cancelacion',
          referencia: `cancelacion:${suscripcion.mp_preapproval_id}`,
        });
        await eventos.crearNotificacion({
          usuarioId: suscripcion.usuario_id,
          suscripcionId: suscripcion.suscripcion_id,
          tipo: 'acceso_finalizado_por_cancelacion',
          titulo: 'Acceso finalizado',
          mensaje: 'Tu periodo pagado terminó y el acceso a funciones clímicas quedó limitado a solo lectura.',
          datos: { fecha_fin: fin },
          referencia: `cancelacion_fin:${suscripcion.mp_preapproval_id}`,
        });
      });
    } catch (error) {
      console.error('Error al finalizar cancelación:', error.message);
    }
  }
}

module.exports = {
  solicitarCancelacion,
  confirmarCancelacionWebhook,
  reintentarCancelacionesPendientes,
  finalizarCancelaciones,
};
