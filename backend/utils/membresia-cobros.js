const db = require('../db');
const verificacion = require('./verificacion');
const eventos = require('./membresia-eventos');
const { pagoCorresponde, sincronizarSuscripcion } = require('./membresia-sync');
const rechazoPagos = require('./rechazo-pagos');

function enteroPositivo(valor, defecto) {
  const numero = Number(valor);
  return Number.isInteger(numero) && numero > 0 ? numero : defecto;
}

const TOLERANCIA_DIAS = enteroPositivo(process.env.MP_TOLERANCIA_DIAS, 5);
const AVISO_RENOVACION_DIAS = enteroPositivo(process.env.COBROS_AVISO_RENOVACION_DIAS, 3);
const AVISO_TOLERANCIA_HORAS = enteroPositivo(process.env.COBROS_AVISO_TOLERANCIA_HORAS, 24);
const LOTE = enteroPositivo(process.env.COBROS_WORKER_BATCH_SIZE, 50);

function nombreBloqueo(usuarioId) {
  return `calorix_sus_${usuarioId}`;
}

async function conBloqueoUsuario(usuarioId, fn) {
  const conexion = await db.getConnection();
  const nombre = nombreBloqueo(usuarioId);
  let adquirido = false;
  let destruida = false;
  try {
    const [filas] = await conexion.query('SELECT GET_LOCK(?, 5) AS adquirido', [nombre]);
    adquirido = Boolean(filas[0] && Number(filas[0].adquirido) === 1);
    if (!adquirido) throw new Error('No se pudo adquirir el bloqueo de usuario');
    return await fn();
  } finally {
    if (adquirido) {
      const [filas] = await conexion.query('SELECT RELEASE_LOCK(?) AS liberado', [nombre]).catch(() => [[{ liberado: 0 }]]);
      if (Number(filas[0] && filas[0].liberado) === 1) {
        conexion.release();
      } else {
        destruida = true;
        conexion.destroy();
      }
    } else if (!destruida) {
      conexion.release();
    }
  }
}

async function obtenerUsuarioId(suscripcionId) {
  const [filas] = await db.query(
    'SELECT usuario_id FROM membresia_suscripciones WHERE suscripcion_id = ? LIMIT 1',
    [suscripcionId]
  );
  return filas.length ? filas[0].usuario_id : null;
}

async function esSuscripcionVigente(suscripcionId) {
  const [filas] = await db.query(
    `SELECT s.usuario_id, a.suscripcion_id AS vigente
     FROM membresia_suscripciones s
     LEFT JOIN membresia_suscripcion_actual a ON a.usuario_id = s.usuario_id
     WHERE s.suscripcion_id = ?
     LIMIT 1`,
    [suscripcionId]
  );
  return Boolean(filas.length && filas[0].vigente && Number(filas[0].vigente) === Number(suscripcionId));
}

async function verificarPagoDeSuscripcion(suscripcion, pagoId) {
  const estado = await verificacion.verificarSuscripcion(suscripcion.mp_preapproval_id);
  const facturas = await verificacion.verificarFacturas(suscripcion.mp_preapproval_id);
  const factura = facturas.find((f) => String(f.pagoId) === String(pagoId));
  if (!factura) throw new Error('No se encontró la factura asociada al pago');
  const pago = await verificacion.verificarPago(pagoId);
  if (!pagoCorresponde(suscripcion, estado, factura, pago)) {
    throw new Error('El pago no corresponde a la suscripción contratada');
  }
  return { estado, factura, pago };
}

async function registrarRechazo(suscripcionId, pagoId) {
  const usuarioId = await obtenerUsuarioId(suscripcionId);
  if (!usuarioId) throw new Error('Suscripción no encontrada');

  return conBloqueoUsuario(usuarioId, async () => {
    const [filas] = await db.query(
      `SELECT suscripcion_id, usuario_id, mp_preapproval_id, mp_external_reference,
              monto_acordado, moneda_acordada, frecuencia_acordada, frecuencia_tipo_acordado,
              creado_en, estatus_cobro, estatus_acceso,
              fecha_primer_rechazo, fecha_limite_tolerancia, rechazos_consecutivos,
              ultimo_rechazo_mp_payment_id, ultimo_rechazo_motivo,
              ultimo_pago_aprobado_id, ultimo_pago_aprobado_en
       FROM membresia_suscripciones
       WHERE suscripcion_id = ?
       LIMIT 1`,
      [suscripcionId]
    );
    const suscripcion = filas[0];
    if (!suscripcion) throw new Error('Suscripción no encontrada');
    if (suscripcion.estatus_cobro === 'cancelada') {
      return { procesado: false, motivo: 'suscripcion_cancelada' };
    }

    if (suscripcion.ultimo_rechazo_mp_payment_id && String(suscripcion.ultimo_rechazo_mp_payment_id) === String(pagoId)) {
      return { procesado: false, motivo: 'rechazo_ya_registrado' };
    }

    const { estado, factura, pago } = await verificarPagoDeSuscripcion(suscripcion, pagoId);
    if (pago.estatus !== 'rejected') {
      return { procesado: false, motivo: 'pago_no_rechazado' };
    }

    if (suscripcion.ultimo_pago_aprobado_en && pago.fechaCreacion) {
      const pagoTs = new Date(pago.fechaCreacion).getTime();
      const aprobadoTs = new Date(suscripcion.ultimo_pago_aprobado_en).getTime();
      if (Number.isFinite(pagoTs) && Number.isFinite(aprobadoTs) && pagoTs <= aprobadoTs) {
        return { procesado: false, motivo: 'rechazo_antiguo_ignoreado' };
      }
    }

    const [conteo] = await db.query(
      'SELECT COUNT(*) AS total FROM membresia_facturas WHERE suscripcion_id = ? AND estatus_pago = ?',
      [suscripcionId, 'approved']
    );
    const primeraContratacion = Number(conteo[0].total) === 0 && !suscripcion.ultimo_pago_aprobado_id;
    const motivoPago = pago.statusDetail || 'rejected';
    const mensajePago = rechazoPagos.mensajeRechazo(motivoPago);

    if (primeraContratacion) {
      await db.query(
        `UPDATE membresia_suscripciones
         SET estatus_cobro = 'rechazado_sin_acceso', estatus_acceso = 'pendiente',
             fecha_primer_rechazo = NOW(), fecha_limite_tolerancia = NULL,
             rechazos_consecutivos = 1,
             ultimo_rechazo_mp_payment_id = ?, ultimo_rechazo_motivo = ?,
             mp_status = ?, sincronizado_en = NOW()
         WHERE suscripcion_id = ?`,
        [String(pago.id), motivoPago, estado.mpStatus, suscripcionId]
      );
      await db.query(
        'DELETE FROM membresia_suscripcion_actual WHERE usuario_id = ? AND suscripcion_id = ?',
        [usuarioId, suscripcionId]
      );
      await eventos.registrarHistorial({
        suscripcionId,
        estatusAnterior: suscripcion.estatus_cobro,
        estatusNuevo: 'rechazado_sin_acceso',
        mpStatusAnterior: suscripcion.mp_status_anterior,
        mpStatusNuevo: estado.mpStatus,
        origen: 'webhook',
        motivo: 'primera_contratacion_rechazada',
        referencia: `pago:${pago.id}`,
      });
      await eventos.crearNotificacion({
        usuarioId,
        suscripcionId,
        tipo: 'contratacion_rechazada',
        titulo: 'No se pudo completar la contratación',
        mensaje: 'El pago de tu membresía fue rechazado. Puedes intentar nuevamente.',
        datos: { pago_id: pago.id, motivo: motivoPago },
        referencia: `pago:${pago.id}`,
      });
      return { procesado: true, tipo: 'primera_contratacion', pago_id: pago.id };
    }

    const nuevoCiclo = suscripcion.estatus_cobro !== 'rechazado_en_tolerancia' || !suscripcion.fecha_primer_rechazo;
    const rechazos = nuevoCiclo ? 1 : Number(suscripcion.rechazos_consecutivos || 0) + 1;
    if (nuevoCiclo) {
      await db.query(
        `UPDATE membresia_suscripciones
         SET estatus_cobro = 'rechazado_en_tolerancia', estatus_acceso = 'activo',
             fecha_primer_rechazo = NOW(),
             fecha_limite_tolerancia = DATE_ADD(NOW(), INTERVAL ${TOLERANCIA_DIAS} DAY),
             rechazos_consecutivos = ?,
             ultimo_rechazo_mp_payment_id = ?, ultimo_rechazo_motivo = ?,
             mp_status = ?, sincronizado_en = NOW()
         WHERE suscripcion_id = ?`,
        [rechazos, String(pago.id), motivoPago, estado.mpStatus, suscripcionId]
      );
      await eventos.crearNotificacion({
        usuarioId,
        suscripcionId,
        tipo: 'tolerancia_iniciada',
        titulo: 'Tienes 5 días para regularizar tu pago',
        mensaje: mensajePago,
        datos: { pago_id: pago.id },
        referencia: `tolerancia:${pago.id}`,
      });
    } else {
      await db.query(
        `UPDATE membresia_suscripciones
         SET rechazos_consecutivos = ?,
             ultimo_rechazo_mp_payment_id = ?, ultimo_rechazo_motivo = ?,
             mp_status = ?, sincronizado_en = NOW()
         WHERE suscripcion_id = ?`,
        [rechazos, String(pago.id), motivoPago, estado.mpStatus, suscripcionId]
      );
    }

    await eventos.registrarHistorial({
      suscripcionId,
      estatusAnterior: suscripcion.estatus_cobro,
      estatusNuevo: 'rechazado_en_tolerancia',
      mpStatusAnterior: suscripcion.mp_status_anterior,
      mpStatusNuevo: estado.mpStatus,
      origen: 'webhook',
      motivo: nuevoCiclo ? 'renovacion_rechazada_inicia_tolerancia' : 'rechazo_durante_tolerancia',
      referencia: `pago:${pago.id}`,
    });
    await eventos.crearNotificacion({
      usuarioId,
      suscripcionId,
      tipo: 'pago_rechazado',
      titulo: 'Tu pago fue rechazado',
      mensaje: mensajePago,
      datos: { pago_id: pago.id, motivo: motivoPago },
      referencia: `pago:${pago.id}`,
    });
    return { procesado: true, tipo: 'renovacion', pago_id: pago.id };
  });
}

async function finalizarTolerancias() {
  const [filas] = await db.query(
    `SELECT suscripcion_id, usuario_id, fecha_primer_rechazo, fecha_limite_tolerancia
     FROM membresia_suscripciones
     WHERE estatus_cobro = ? AND fecha_limite_tolerancia <= NOW()
     LIMIT ?`,
    ['rechazado_en_tolerancia', LOTE]
  );

  for (const fila of filas) {
    try {
      await conBloqueoUsuario(fila.usuario_id, async () => {
        const [actuales] = await db.query(
          `SELECT suscripcion_id, usuario_id, mp_preapproval_id, mp_external_reference,
                  monto_acordado, moneda_acordada, frecuencia_acordada, frecuencia_tipo_acordado,
                  creado_en, estatus_cobro, estatus_acceso, mp_status AS mp_status_anterior,
                  fecha_limite_tolerancia, ultimo_pago_aprobado_en
           FROM membresia_suscripciones
           WHERE suscripcion_id = ?
           LIMIT 1`,
          [fila.suscripcion_id]
        );
        const suscripcion = actuales[0];
        if (!suscripcion || suscripcion.estatus_cobro !== 'rechazado_en_tolerancia') return;

        const estado = await verificacion.verificarSuscripcion(suscripcion.mp_preapproval_id);
        const facturas = await verificacion.verificarFacturas(suscripcion.mp_preapproval_id);
        let pagoConfirmado = false;
        for (const factura of facturas) {
          if (factura.estatusPago !== 'approved' || !factura.pagoId) continue;
          const pago = await verificacion.verificarPago(factura.pagoId);
          if (pago.estatus !== 'approved') continue;
          if (!pagoCorresponde(suscripcion, estado, factura, pago)) continue;
          pagoConfirmado = true;
          break;
        }

        if (pagoConfirmado) {
          await sincronizarSuscripcion(suscripcion.suscripcion_id, 'job');
          return;
        }

        await db.query(
          `UPDATE membresia_suscripciones
           SET estatus_cobro = 'vencido', estatus_acceso = 'suspendido_por_cobro',
               fecha_suspension = NOW(), sincronizado_en = NOW()
           WHERE suscripcion_id = ?`,
          [suscripcion.suscripcion_id]
        );
        await eventos.registrarHistorial({
          suscripcionId: suscripcion.suscripcion_id,
          estatusAnterior: suscripcion.estatus_cobro,
          estatusNuevo: 'vencido',
          mpStatusAnterior: suscripcion.mp_status_anterior,
          mpStatusNuevo: estado.mpStatus,
          origen: 'job',
          motivo: 'tolerancia_vencida_sin_pago',
          referencia: `fecha_limite:${suscripcion.fecha_limite_tolerancia}`,
        });
        await eventos.crearNotificacion({
          usuarioId: suscripcion.usuario_id,
          suscripcionId: suscripcion.suscripcion_id,
          tipo: 'acceso_suspendido',
          titulo: 'Acceso suspendido',
          mensaje: 'Tu periodo de tolerancia terminó sin un pago confirmado.',
          datos: { fecha_limite: suscripcion.fecha_limite_tolerancia },
          referencia: `suspension:${suscripcion.fecha_limite_tolerancia}`,
        });
      });
    } catch (error) {
      console.error('Error al finalizar tolerancia:', error.message);
    }
  }
}

async function enviarAvisos() {
  const [renovaciones] = await db.query(
    `SELECT s.suscripcion_id, s.usuario_id, s.fecha_proximo_cobro
     FROM membresia_suscripciones s
     WHERE s.estatus_cobro IN ('al_corriente','rechazado_en_tolerancia')
       AND s.fecha_proximo_cobro BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL ${AVISO_RENOVACION_DIAS} DAY)
     LIMIT ?`,
    [LOTE]
  );
  for (const fila of renovaciones) {
    await eventos.crearNotificacion({
      usuarioId: fila.usuario_id,
      suscripcionId: fila.suscripcion_id,
      tipo: 'renovacion_proxima',
      titulo: 'Tu membresía se renueva pronto',
      mensaje: 'Revisa que tu método de pago esté activo.',
      datos: { fecha_proximo_cobro: fila.fecha_proximo_cobro },
      referencia: `renovacion:${fila.fecha_proximo_cobro}`,
    });
  }

  const [tolerancias] = await db.query(
    `SELECT suscripcion_id, usuario_id, fecha_limite_tolerancia
     FROM membresia_suscripciones
     WHERE estatus_cobro = ?
       AND fecha_limite_tolerancia BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL ${AVISO_TOLERANCIA_HORAS} HOUR)
     LIMIT ?`,
    ['rechazado_en_tolerancia', LOTE]
  );
  for (const fila of tolerancias) {
    await eventos.crearNotificacion({
      usuarioId: fila.usuario_id,
      suscripcionId: fila.suscripcion_id,
      tipo: 'tolerancia_proxima_a_vencer',
      titulo: 'Tu plazo de pago está por terminar',
      mensaje: 'Completa el pago antes de que venza tu periodo de tolerancia.',
      datos: { fecha_limite: fila.fecha_limite_tolerancia },
      referencia: `aviso_tolerancia:${fila.fecha_limite_tolerancia}`,
    });
  }
}

module.exports = {
  esSuscripcionVigente,
  registrarRechazo,
  finalizarTolerancias,
  enviarAvisos,
  conBloqueoUsuario,
};
