const db = require('../db');
const verificacion = require('./verificacion');
const eventos = require('./membresia-eventos');

function aFechaMysql(valor) {
  if (!valor) return null;
  const fecha = new Date(valor);
  if (Number.isNaN(fecha.getTime())) return null;
  return fecha.toISOString().slice(0, 19).replace('T', ' ');
}

function errorConEstado(mensaje, status) {
  const error = new Error(mensaje);
  error.status = status;
  return error;
}

function mismoImporte(valorMp, valorAcordado) {
  if (valorMp === null || valorMp === undefined || valorAcordado === null || valorAcordado === undefined) {
    return false;
  }
  return Number(valorMp) === Number(valorAcordado);
}

function fechaNoAnterior(fecha, fechaBase) {
  if (!fecha || !fechaBase) return false;
  const valor = new Date(fecha).getTime();
  const base = new Date(fechaBase).getTime();
  if (!Number.isFinite(valor) || !Number.isFinite(base)) return false;
  return valor >= base;
}

function esFechaFutura(valor) {
  if (!valor) return false;
  const fecha = new Date(valor);
  if (Number.isNaN(fecha.getTime())) return false;
  return fecha.getTime() > Date.now();
}

function collectorEsperado() {
  const valor = process.env.MP_COLLECTOR_ID;
  return valor ? String(valor).trim() : null;
}

function pagoCorresponde(suscripcion, estado, factura, pago) {
  if (!factura.pagoId || pago.id !== factura.pagoId) return false;
  if (!factura.preapprovalId || factura.preapprovalId !== suscripcion.mp_preapproval_id) return false;

  const referencia = pago.externalReference || factura.externalReference || estado.externalReference;
  if (!referencia || referencia !== suscripcion.mp_external_reference) return false;

  if (!mismoImporte(pago.monto, suscripcion.monto_acordado)) return false;
  if (!mismoImporte(factura.monto, suscripcion.monto_acordado)) return false;
  if (!pago.moneda || pago.moneda !== suscripcion.moneda_acordada) return false;
  if (!factura.moneda || factura.moneda !== suscripcion.moneda_acordada) return false;

  const collector = collectorEsperado();
  if (collector && pago.collectorId !== collector) return false;

  if (!fechaNoAnterior(pago.fechaCreacion, suscripcion.creado_en)) return false;
  if (!fechaNoAnterior(factura.fechaCreacion || factura.fechaDebito, suscripcion.creado_en)) return false;

  return true;
}

async function sincronizarSuscripcion(suscripcionId, origen = 'api') {
  const [filas] = await db.query(
    `SELECT suscripcion_id, usuario_id, mp_preapproval_id, mp_external_reference,
            monto_acordado, moneda_acordada, frecuencia_acordada,
            frecuencia_tipo_acordado, creado_en,
            estatus_cobro, estatus_acceso, mp_status AS mp_status_anterior,
            fecha_primer_rechazo, fecha_limite_tolerancia,
            ultimo_rechazo_mp_payment_id, ultimo_rechazo_motivo,
            ultimo_pago_aprobado_id, ultimo_pago_aprobado_en, fecha_suspension
     FROM membresia_suscripciones
     WHERE suscripcion_id = ?
     LIMIT 1`,
    [suscripcionId]
  );

  const suscripcion = filas[0];
  if (!suscripcion) {
    throw errorConEstado('Suscripción no encontrada', 404);
  }
  if (!suscripcion.mp_preapproval_id) {
    throw errorConEstado('La suscripción aún no tiene identificador de Mercado Pago', 409);
  }

  const estado = await verificacion.verificarSuscripcion(suscripcion.mp_preapproval_id);
  const facturas = await verificacion.verificarFacturas(suscripcion.mp_preapproval_id);
  const cancelada = suscripcion.estatus_cobro === 'cancelada' || estado.mpStatus === 'canceled';

  let pagoAprobado = null;
  let motivo = null;

  for (const factura of facturas) {
    if (factura.estatusPago !== 'approved' || !factura.pagoId) continue;
    const pago = await verificacion.verificarPago(factura.pagoId);
    if (pago.estatus !== 'approved') continue;

    if (!pagoCorresponde(suscripcion, estado, factura, pago)) {
      motivo = 'pago_no_corresponde_a_la_contratacion';
      continue;
    }

    pagoAprobado = { factura, pago };
    break;
  }

  const fechaFinPeriodo = esFechaFutura(estado.fechaProximoCobro) ? aFechaMysql(estado.fechaProximoCobro) : null;
  if (!fechaFinPeriodo && !motivo && pagoAprobado) {
    motivo = 'fecha_proximo_cobro_no_verificable';
    console.error('No se puede activar la membresía: fecha_proximo_cobro no es válida o no es futura', suscripcionId);
  }

  await db.query(
    `UPDATE membresia_suscripciones
     SET mp_status = ?,
         mp_version = GREATEST(COALESCE(mp_version, 0), COALESCE(?, 0)),
         mp_collector_id = COALESCE(?, mp_collector_id),
         mp_application_id = COALESCE(?, mp_application_id),
         mp_payer_id = COALESCE(?, mp_payer_id),
         init_point = COALESCE(?, init_point),
         summarized_semaphore = ?,
         fecha_proximo_cobro = COALESCE(?, fecha_proximo_cobro),
         sincronizado_en = NOW()
     WHERE suscripcion_id = ?`,
    [
      estado.mpStatus,
      estado.version,
      estado.collectorId,
      estado.applicationId,
      estado.payerId,
      estado.initPoint,
      estado.semaphore,
      aFechaMysql(estado.fechaProximoCobro),
      suscripcionId,
    ]
  );

  for (const factura of facturas) {
    if (!factura.id) continue;
    const pagoRelacionado = pagoAprobado && factura.pagoId === pagoAprobado.pago.id ? pagoAprobado.pago : null;
    await db.query(
      `INSERT INTO membresia_facturas
       (suscripcion_id, mp_authorized_payment_id, mp_payment_id, mp_external_reference,
        tipo, estatus_factura, mp_summarized, estatus_pago, status_detail,
        monto, moneda, fecha_debito, intento_reintento,
        factura_last_modified, pago_last_updated, verificado_en)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
       ON DUPLICATE KEY UPDATE
         mp_payment_id = ?, estatus_factura = ?, mp_summarized = ?, estatus_pago = ?,
         status_detail = ?, monto = ?, moneda = ?, fecha_debito = ?, intento_reintento = ?,
         factura_last_modified = ?, pago_last_updated = ?, verificado_en = NOW()`,
      [
        suscripcionId,
        factura.id,
        factura.pagoId,
        factura.externalReference,
        factura.tipo,
        factura.estatusFactura,
        factura.summarized,
        factura.estatusPago,
        factura.statusDetail,
        factura.monto,
        factura.moneda,
        aFechaMysql(factura.fechaDebito),
        factura.intentoReintento,
        aFechaMysql(factura.fechaUltimaModificacion),
        pagoRelacionado ? aFechaMysql(pagoRelacionado.fechaUltimaActualizacion) : null,
        factura.pagoId,
        factura.estatusFactura,
        factura.summarized,
        factura.estatusPago,
        factura.statusDetail,
        factura.monto,
        factura.moneda,
        aFechaMysql(factura.fechaDebito),
        factura.intentoReintento,
        aFechaMysql(factura.fechaUltimaModificacion),
        pagoRelacionado ? aFechaMysql(pagoRelacionado.fechaUltimaActualizacion) : null,
      ]
    );
  }

  let yaRegistrado = false;
  if (pagoAprobado && fechaFinPeriodo && !cancelada) {
    const pago = pagoAprobado.pago;
    const aprobadoEn = pago.fechaAprobacion || pago.fechaCreacion;
    yaRegistrado = Boolean(
      suscripcion.ultimo_pago_aprobado_id &&
      String(suscripcion.ultimo_pago_aprobado_id) === String(pago.id)
    );
    const estabaSuspendido =
      suscripcion.estatus_acceso === 'suspendido_por_cobro' ||
      suscripcion.estatus_cobro === 'vencido';

    if (!yaRegistrado) {
      await db.query(
        `UPDATE membresia_suscripciones
         SET estatus_cobro = 'al_corriente',
             estatus_acceso = 'activo',
             acceso_hasta = COALESCE(acceso_hasta, ?),
             fecha_primer_rechazo = NULL,
             fecha_limite_tolerancia = NULL,
             rechazos_consecutivos = 0,
             ultimo_rechazo_mp_payment_id = NULL,
             ultimo_rechazo_motivo = NULL,
             ultimo_pago_aprobado_id = ?,
             ultimo_pago_aprobado_en = ?,
             fecha_reactivacion = CASE WHEN ? THEN NOW() ELSE fecha_reactivacion END,
             sincronizado_en = NOW()
         WHERE suscripcion_id = ?`,
        [
          fechaFinPeriodo,
          String(pago.id),
          aprobadoEn ? aFechaMysql(aprobadoEn) : null,
          estabaSuspendido,
          suscripcionId,
        ]
      );

      const limiteTs = suscripcion.fecha_limite_tolerancia
        ? new Date(suscripcion.fecha_limite_tolerancia).getTime()
        : null;
      const aprobadoTs = aprobadoEn ? new Date(aprobadoEn).getTime() : null;
      let motivoHistorial = 'primer_pago_aprobado';
      if (suscripcion.estatus_cobro === 'rechazado_en_tolerancia') {
        motivoHistorial = limiteTs && aprobadoTs && aprobadoTs <= limiteTs
          ? 'pago_aprobado_dentro_tolerancia'
          : 'pago_aprobado_tardio';
      } else if (suscripcion.ultimo_pago_aprobado_id) {
        motivoHistorial = 'renovacion_aprobada';
      }

      await eventos.registrarHistorial({
        suscripcionId,
        estatusAnterior: suscripcion.estatus_cobro,
        estatusNuevo: 'al_corriente',
        mpStatusAnterior: suscripcion.mp_status_anterior,
        mpStatusNuevo: estado.mpStatus,
        origen,
        motivo: motivoHistorial,
        referencia: `pago:${pago.id}`,
      });
      await eventos.crearNotificacion({
        usuarioId: suscripcion.usuario_id,
        suscripcionId,
        tipo: 'pago_confirmado',
        titulo: 'Pago confirmado',
        mensaje: 'Calorix confirmó tu pago y tu membresía está activa.',
        datos: { pago_id: pago.id, monto: pago.monto, moneda: pago.moneda },
        referencia: `pago:${pago.id}`,
      });
      if (estabaSuspendido) {
        await eventos.crearNotificacion({
          usuarioId: suscripcion.usuario_id,
          suscripcionId,
          tipo: 'acceso_reactivado',
          titulo: 'Acceso reactivado',
          mensaje: 'Tu acceso a Calorix fue reactivado.',
          datos: { pago_id: pago.id },
          referencia: `reactivacion:${pago.id}`,
        });
      }

      if (suscripcion.plan_programado_id) {
        const { aplicarCambioPlanConfirmado } = require('./membresia-cambio-plan');
        await aplicarCambioPlanConfirmado(suscripcionId);
      }
    }
  }

  return {
    suscripcion_id: suscripcionId,
    mp_status: estado.mpStatus,
    mp_version: estado.version,
    pago_aprobado: Boolean(pagoAprobado),
    cancelada,
    activado: Boolean(pagoAprobado && fechaFinPeriodo && !cancelada),
    ya_registrado: yaRegistrado,
    motivo: motivo,
    pago: pagoAprobado ? pagoAprobado.pago : null,
  };
}

module.exports = {
  sincronizarSuscripcion,
  pagoCorresponde,
};
