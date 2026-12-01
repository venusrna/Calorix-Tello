const db = require('../db');

async function obtenerPlanPorCodigo(codigo) {
  const [filas] = await db.query(
    `SELECT plan_membresia_id, codigo, nombre, monto, moneda, frecuencia, frecuencia_tipo
     FROM membresia_planes
     WHERE codigo = ? AND activo = 1
     LIMIT 1`,
    [codigo]
  );
  return filas[0] || null;
}

async function obtenerPlanesActivos() {
  const [filas] = await db.query(
    `SELECT plan_membresia_id, codigo, nombre, monto, moneda, frecuencia, frecuencia_tipo
     FROM membresia_planes
     WHERE activo = 1
     ORDER BY monto ASC`
  );
  return filas;
}

async function obtenerLimites(planMembresiaId) {
  if (!planMembresiaId) return [];
  const [filas] = await db.query(
    `SELECT clave, valor
     FROM membresia_plan_limites
     WHERE plan_membresia_id = ? AND activo = 1
     ORDER BY clave ASC`,
    [planMembresiaId]
  );
  return filas;
}

module.exports = {
  obtenerPlanPorCodigo,
  obtenerPlanesActivos,
  obtenerLimites,
};
