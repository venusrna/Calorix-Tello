const crypto = require('crypto');
const db = require('../db');

function claveIdempotencia(...partes) {
  return crypto.createHash('sha256').update(partes.map((p) => (p === undefined || p === null ? '' : String(p))).join('|')).digest('hex');
}

async function registrarHistorial({
  suscripcionId,
  estatusAnterior,
  estatusNuevo,
  mpStatusAnterior,
  mpStatusNuevo,
  origen,
  motivo,
  referencia,
  mpNotificacionId,
}) {
  const clave = claveIdempotencia(suscripcionId, estatusNuevo, origen, referencia, motivo);
  const [resultado] = await db.query(
    `INSERT INTO membresia_estados_historial
     (suscripcion_id, estatus_anterior, estatus_nuevo, mp_status_anterior, mp_status_nuevo,
      origen, motivo, referencia, mp_notificacion_id, clave_idempotencia)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE historial_id = historial_id`,
    [suscripcionId, estatusAnterior, estatusNuevo, mpStatusAnterior, mpStatusNuevo, origen, motivo, referencia, mpNotificacionId, clave]
  );
  return Number(resultado.affectedRows) === 1;
}

async function crearNotificacion({
  usuarioId,
  suscripcionId,
  tipo,
  titulo,
  mensaje,
  datos,
  referencia,
}) {
  const clave = claveIdempotencia(usuarioId, tipo, referencia);
  const datosJson = datos === undefined || datos === null ? null : JSON.stringify(datos);
  const [resultado] = await db.query(
    `INSERT INTO membresia_notificaciones
     (usuario_id, suscripcion_id, tipo, titulo, mensaje, datos, clave_idempotencia)
     VALUES (?, ?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE notificacion_id = notificacion_id`,
    [usuarioId, suscripcionId, tipo, titulo, mensaje, datosJson, clave]
  );
  return Number(resultado.affectedRows) === 1;
}

module.exports = {
  claveIdempotencia,
  registrarHistorial,
  crearNotificacion,
};
