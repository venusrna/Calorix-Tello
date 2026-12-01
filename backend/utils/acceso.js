const db = require('../db');

function sinMembresia(res) {
  return res.status(403).json({ error: 'sin_membresia_activa', codigo: 'sin_membresia_activa' });
}

function suspendido(res) {
  return res.status(403).json({ error: 'acceso_suspendido_por_cobro', codigo: 'acceso_suspendido_por_cobro' });
}

async function requireAccesoClinico(req, res, next) {
  if (!req.user) {
    return res.status(401).json({ error: 'Autenticación requerida' });
  }
  if (req.user.rol !== 'nutriologa') return next();

  try {
    const [filas] = await db.query(
      `SELECT s.estatus_cobro, s.estatus_acceso, s.acceso_hasta,
              o.fecha_fin_acceso AS fecha_fin_cancelacion
       FROM membresia_suscripcion_actual a
       JOIN membresia_suscripciones s ON s.suscripcion_id = a.suscripcion_id
       LEFT JOIN membresia_operaciones o
         ON o.operacion_id = s.operacion_actual_id AND o.tipo = 'cancelacion_final'
       WHERE a.usuario_id = ?
       LIMIT 1`,
      [req.user.usuario_id]
    );

    if (!filas.length) return sinMembresia(res);
    const suscripcion = filas[0];

    if (suscripcion.estatus_acceso === 'suspendido_por_cobro') {
      if (req.method === 'GET' || req.method === 'HEAD' || req.method === 'OPTIONS') return next();
      return suspendido(res);
    }

    const finCancelacion = suscripcion.fecha_fin_cancelacion || suscripcion.acceso_hasta;
    if (
      suscripcion.estatus_acceso === 'activo_con_cancelacion' &&
      finCancelacion &&
      new Date(finCancelacion).getTime() <= Date.now()
    ) {
      if (req.method === 'GET' || req.method === 'HEAD' || req.method === 'OPTIONS') return next();
      return suspendido(res);
    }

    const accesoPermitido =
      suscripcion.estatus_acceso === 'activo' ||
      suscripcion.estatus_acceso === 'activo_con_cancelacion' ||
      suscripcion.estatus_cobro === 'rechazado_en_tolerancia';

    if (!accesoPermitido) return sinMembresia(res);
    return next();
  } catch (error) {
    console.error('Error al validar acceso clínico:', error.message);
    return res.status(500).json({ error: 'No se pudo validar el acceso a la membresía' });
  }
}

module.exports = {
  requireAccesoClinico,
};
