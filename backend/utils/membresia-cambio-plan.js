const crypto = require('crypto');
const db = require('../db');
const mp = require('./mercadopago');
const planes = require('./membresia-planes');
const eventos = require('./membresia-eventos');
const { conBloqueoUsuario } = require('./membresia-cobros');

function errorConEstado(mensaje, status) {
  const error = new Error(mensaje);
  error.status = status;
  return error;
}

function texto(valor) {
  return valor === undefined || valor === null ? null : String(valor);
}

function verificarRespuesta(datos, suscripcion, plan) {
  if (!datos || !datos.id || String(datos.id) !== String(suscripcion.mp_preapproval_id)) {
    throw errorConEstado('La respuesta de Mercado Pago no corresponde a la suscripción local', 502);
  }
  if (texto(datos.external_reference) !== texto(suscripcion.mp_external_reference)) {
    throw errorConEstado('La referencia externa no coincide con la local', 502);
  }
  const collector = process.env.MP_COLLECTOR_ID ? String(process.env.MP_COLLECTOR_ID).trim() : null;
  if (collector && texto(datos.collector_id) !== collector) {
    throw errorConEstado('La suscripción pertenece a otro vendedor', 502);
  }
  if (datos.status === 'canceled') {
    throw errorConEstado('La suscripción está cancelada en Mercado Pago', 409);
  }
  const recurrencia = datos.auto_recurring || {};
  if (Number(recurrencia.transaction_amount) !== Number(plan.monto) || recurrencia.currency_id !== plan.moneda) {
    throw errorConEstado('Mercado Pago no confirmó el nuevo importe de la suscripción', 502);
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

async function planPorId(planId) {
  const [filas] = await db.query(
    `SELECT plan_membresia_id, codigo, nombre, monto, moneda, frecuencia, frecuencia_tipo
     FROM membresia_planes WHERE plan_membresia_id = ? LIMIT 1`,
    [planId]
  );
  return filas[0] || null;
}

async function solicitarCambioPlan(usuarioId, codigo, token) {
  if (!codigo || typeof codigo !== 'string') throw errorConEstado('plan_codigo es obligatorio', 400);
  if (!token || typeof token !== 'string') throw errorConEstado('token_idempotencia es obligatorio', 400);

  return conBloqueoUsuario(usuarioId, async () => {
    const [existentes] = await db.query(
      `SELECT * FROM membresia_operaciones
       WHERE token_idempotencia = ? AND tipo = 'cambio_plan' LIMIT 1`,
      [token]
    );
    if (existentes.length) return { ...existentes[0], ya_existente: true };

    const suscripcion = await obtenerSuscripcionLocal(usuarioId);
    if (!suscripcion) throw errorConEstado('No hay una suscripción activa para cambiar de plan', 404);
    if (!suscripcion.mp_preapproval_id) throw errorConEstado('La suscripción aún no tiene identificador de Mercado Pago', 409);
    if (!['al_corriente', 'rechazado_en_tolerancia'].includes(suscripcion.estatus_cobro)) {
      throw errorConEstado('La suscripción no permite cambios de plan en su estado actual', 409);
    }
    if (!suscripcion.fecha_proximo_cobro) {
      throw errorConEstado('No se pudo determinar la fecha del próximo cobro; sincroniza la suscripción antes de cambiar de plan', 409);
    }

    const [enCurso] = await db.query(
      `SELECT operacion_id FROM membresia_operaciones
       WHERE suscripcion_id = ? AND tipo = 'cambio_plan'
         AND estatus IN ('pendiente','en_proceso','diferida') LIMIT 1`,
      [suscripcion.suscripcion_id]
    );
    if (enCurso.length) throw errorConEstado('Ya hay un cambio de plan en curso', 409);

    const plan = await planes.obtenerPlanPorCodigo(codigo.toLowerCase());
    if (!plan) throw errorConEstado('El plan solicitado no está disponible', 400);
    if (Number(plan.plan_membresia_id) === Number(suscripcion.plan_actual_id)) {
      throw errorConEstado('La suscripción ya tiene ese plan contratado', 409);
    }
    if (suscripcion.plan_programado_id && Number(plan.plan_membresia_id) === Number(suscripcion.plan_programado_id)) {
      throw errorConEstado('Ese plan ya está programado para el próximo cobro', 409);
    }

    const planActual = await planPorId(suscripcion.plan_actual_id);
    if (!planActual) throw errorConEstado('No se pudo resolver el plan actual', 409);

    let operacionId;
    try {
      const [resultado] = await db.query(
        `INSERT INTO membresia_operaciones
         (suscripcion_id, tipo, estatus, token_idempotencia, plan_nuevo_id,
          monto_nuevo, moneda_nueva, frecuencia_nueva, frecuencia_tipo_nueva,
          mp_status_previo, fecha_estimada_aplicacion)
         VALUES (?, 'cambio_plan', 'en_proceso', ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          suscripcion.suscripcion_id, token, plan.plan_membresia_id,
          plan.monto, plan.moneda, plan.frecuencia, plan.frecuencia_tipo,
          suscripcion.mp_status || null, suscripcion.fecha_proximo_cobro,
        ]
      );
      operacionId = resultado.insertId;
    } catch (error) {
      if (error && error.code === 'ER_DUP_ENTRY') {
        const [duplicada] = await db.query(
          `SELECT * FROM membresia_operaciones WHERE token_idempotencia = ? LIMIT 1`,
          [token]
        );
        return { ...duplicada[0], ya_existente: true };
      }
      throw error;
    }

    await db.query(
      `UPDATE membresia_suscripciones
       SET plan_programado_id = ?, monto_acordado = ?, moneda_acordada = ?,
           operacion_actual_id = ?, sincronizado_en = NOW()
       WHERE suscripcion_id = ?`,
      [plan.plan_membresia_id, plan.monto, plan.moneda, operacionId, suscripcion.suscripcion_id]
    );

    try {
      await mp.actualizarSuscripcion(suscripcion.mp_preapproval_id, {
        auto_recurring: { transaction_amount: Number(plan.monto), currency_id: plan.moneda },
      });
      const datos = await mp.obtenerSuscripcion(suscripcion.mp_preapproval_id);
      verificarRespuesta(datos, suscripcion, plan);
      await db.query(
        `UPDATE membresia_operaciones
         SET estatus = 'diferida', mp_status_confirmado = ?
         WHERE operacion_id = ?`,
        [datos.status, operacionId]
      );
      await eventos.registrarHistorial({
        suscripcionId: suscripcion.suscripcion_id,
        estatusAnterior: suscripcion.estatus_cobro,
        estatusNuevo: suscripcion.estatus_cobro,
        mpStatusAnterior: suscripcion.mp_status,
        mpStatusNuevo: datos.status,
        origen: 'api',
        motivo: 'cambio_plan_programado',
        referencia: `plan:${plan.codigo}|intento:${operacionId}`,
      });
      await eventos.crearNotificacion({
        usuarioId: suscripcion.usuario_id,
        suscripcionId: suscripcion.suscripcion_id,
        tipo: 'cambio_plan_programado',
        titulo: 'Cambio de plan programado',
        mensaje: `Tu plan ${plan.nombre} comenzará cuando se confirme el próximo cobro. No se realizó ningún cargo adicional.`,
        datos: { plan_codigo: plan.codigo, monto: plan.monto, moneda: plan.moneda },
        referencia: `cambio_plan:${operacionId}`,
      });
      return {
        operacion_id: operacionId,
        estatus: 'diferida',
        aplicada: false,
        plan_codigo: plan.codigo,
        monto: plan.monto,
        fecha_estimada: suscripcion.fecha_proximo_cobro,
      };
    } catch (error) {
      await db.query(
        `UPDATE membresia_operaciones
         SET estatus = 'fallida', ultimo_error = ?
         WHERE operacion_id = ?`,
        [String(error.message || error).slice(0, 2000), operacionId]
      );
      await db.query(
        `UPDATE membresia_suscripciones
         SET plan_programado_id = NULL, monto_acordado = ?, moneda_acordada = ?,
             operacion_actual_id = NULL, sincronizado_en = NOW()
         WHERE suscripcion_id = ?`,
        [planActual.monto, planActual.moneda, suscripcion.suscripcion_id]
      );
      throw errorConEstado(error.message || 'No se pudo programar el cambio de plan', error.status || 502);
    }
  });
}

async function aplicarCambioPlanConfirmado(suscripcionId) {
  const suscripcion = await obtenerSuscripcionPorId(suscripcionId);
  if (!suscripcion || !suscripcion.plan_programado_id) return { aplicada: false, motivo: 'sin_plan_programado' };

  const plan = await planPorId(suscripcion.plan_programado_id);
  if (!plan) return { aplicada: false, motivo: 'plan_no_encontrado' };

  await db.query(
    `UPDATE membresia_suscripciones
     SET plan_actual_id = ?, plan_programado_id = NULL,
         monto_acordado = ?, moneda_acordada = ?,
         frecuencia_acordada = ?, frecuencia_tipo_acordado = ?,
         cambio_aplicacion = NOW(), operacion_actual_id = NULL, sincronizado_en = NOW()
     WHERE suscripcion_id = ?`,
    [
      plan.plan_membresia_id, plan.monto, plan.moneda,
      plan.frecuencia, plan.frecuencia_tipo, suscripcion.suscripcion_id,
    ]
  );
  const [operaciones] = await db.query(
    `UPDATE membresia_operaciones
     SET estatus = 'aplicada', fecha_aplicacion = NOW()
     WHERE suscripcion_id = ? AND tipo = 'cambio_plan'
       AND estatus IN ('en_proceso','diferida')`,
    [suscripcion.suscripcion_id]
  );
  if (!operaciones.affectedRows) return { aplicada: false, motivo: 'sin_operacion_pendiente' };

  await eventos.registrarHistorial({
    suscripcionId: suscripcion.suscripcion_id,
    estatusAnterior: suscripcion.estatus_cobro,
    estatusNuevo: suscripcion.estatus_cobro,
    mpStatusAnterior: suscripcion.mp_status,
    mpStatusNuevo: suscripcion.mp_status,
    origen: 'webhook',
    motivo: 'cambio_plan_aplicado',
    referencia: `plan:${plan.codigo}`,
  });
  await eventos.crearNotificacion({
    usuarioId: suscripcion.usuario_id,
    suscripcionId: suscripcion.suscripcion_id,
    tipo: 'cambio_plan_aplicado',
    titulo: 'Cambio de plan aplicado',
    mensaje: `Tu plan ${plan.nombre} ya está activo con el cobro confirmado.`,
    datos: { plan_codigo: plan.codigo, monto: plan.monto, moneda: plan.moneda },
    referencia: `cambio_plan_aplicado:${suscripcion.suscripcion_id}`,
  });
  return { aplicada: true, plan_codigo: plan.codigo };
}

async function revertirCambiosVencidos() {
  const [filas] = await db.query(
    `SELECT s.* FROM membresia_suscripciones s
     WHERE s.plan_programado_id IS NOT NULL AND s.estatus_cobro = 'vencido'
     LIMIT 20`
  );

  for (const fila of filas) {
    try {
      await conBloqueoUsuario(fila.usuario_id, async () => {
        const suscripcion = await obtenerSuscripcionPorId(fila.suscripcion_id);
        if (!suscripcion || !suscripcion.plan_programado_id || suscripcion.estatus_cobro !== 'vencido') return;
        const planActual = await planPorId(suscripcion.plan_actual_id);
        if (!planActual || !suscripcion.mp_preapproval_id) return;

        await mp.actualizarSuscripcion(suscripcion.mp_preapproval_id, {
          auto_recurring: { transaction_amount: Number(planActual.monto), currency_id: planActual.moneda },
        });
        const datos = await mp.obtenerSuscripcion(suscripcion.mp_preapproval_id);
        verificarRespuesta(datos, suscripcion, planActual);

        await db.query(
          `UPDATE membresia_suscripciones
           SET plan_programado_id = NULL, monto_acordado = ?, moneda_acordada = ?,
               operacion_actual_id = NULL, sincronizado_en = NOW()
           WHERE suscripcion_id = ?`,
          [planActual.monto, planActual.moneda, suscripcion.suscripcion_id]
        );
        await db.query(
          `UPDATE membresia_operaciones
           SET estatus = 'revertida', ultimo_error = 'cobro no confirmado dentro de la tolerancia'
           WHERE suscripcion_id = ? AND tipo = 'cambio_plan'
             AND estatus IN ('en_proceso','diferida')`,
          [suscripcion.suscripcion_id]
        );
        await eventos.crearNotificacion({
          usuarioId: suscripcion.usuario_id,
          suscripcionId: suscripcion.suscripcion_id,
          tipo: 'cambio_plan_revertido',
          titulo: 'Cambio de plan cancelado',
          mensaje: 'No se confirmó el pago dentro del plazo de gracia, por lo que tu plan contratado se mantuvo sin cambios.',
          datos: { plan_codigo: planActual.codigo },
          referencia: `cambio_plan_revertido:${suscripcion.suscripcion_id}`,
        });
      });
    } catch (error) {
      console.error('Error al revertir cambio de plan:', error.message);
    }
  }
}

module.exports = {
  solicitarCambioPlan,
  aplicarCambioPlanConfirmado,
  revertirCambiosVencidos,
};
