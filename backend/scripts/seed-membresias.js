const db = require('../db');

const planes = [
  {
    codigo: 'estandar',
    nombre: 'Estándar',
    monto: 499,
    limites: {
      pacientes_activos: 50,
      almacenamiento_mb: 5120,
    },
  },
  {
    codigo: 'crecimiento',
    nombre: 'Crecimiento',
    monto: 699,
    limites: {
      pacientes_activos: 100,
      almacenamiento_mb: 10240,
    },
  },
  {
    codigo: 'integral',
    nombre: 'Integral',
    monto: 899,
    limites: {
      pacientes_activos: 150,
      almacenamiento_mb: 20480,
    },
  },
];

const codigos = planes.map((plan) => plan.codigo);
const claves = ['pacientes_activos', 'almacenamiento_mb'];

async function main() {
  for (const plan of planes) {
    const [planesExistentes] = await db.query(
      'SELECT plan_membresia_id FROM membresia_planes WHERE codigo = ? LIMIT 1',
      [plan.codigo]
    );

    let planMembresiaId;
    if (planesExistentes.length) {
      planMembresiaId = planesExistentes[0].plan_membresia_id;
    } else {
      const [resultado] = await db.query(
        `INSERT INTO membresia_planes
         (codigo, nombre, monto, moneda, frecuencia, frecuencia_tipo, activo)
         VALUES (?, ?, ?, 'MXN', 1, 'months', 1)`,
        [plan.codigo, plan.nombre, plan.monto]
      );
      planMembresiaId = resultado.insertId;
    }

    for (const [clave, valor] of Object.entries(plan.limites)) {
      const [limitesExistentes] = await db.query(
        `SELECT limite_id
         FROM membresia_plan_limites
         WHERE plan_membresia_id = ? AND clave = ?
         LIMIT 1`,
        [planMembresiaId, clave]
      );

      if (limitesExistentes.length === 0) {
        await db.query(
          `INSERT INTO membresia_plan_limites
           (plan_membresia_id, clave, valor, activo)
           VALUES (?, ?, ?, 1)`,
          [planMembresiaId, clave, valor]
        );
      }
    }
  }

  const [conteoPlanes] = await db.query(
    'SELECT COUNT(*) AS total FROM membresia_planes WHERE codigo IN (?, ?, ?)',
    codigos
  );
  const [conteoLimites] = await db.query(
    `SELECT COUNT(*) AS total
     FROM membresia_plan_limites l
     JOIN membresia_planes p ON p.plan_membresia_id = l.plan_membresia_id
     WHERE p.codigo IN (?, ?, ?) AND l.clave IN (?, ?)`,
    [...codigos, ...claves]
  );

  const totalPlanes = conteoPlanes[0] && Number(conteoPlanes[0].total);
  const totalLimites = conteoLimites[0] && Number(conteoLimites[0].total);

  if (totalPlanes !== 3 || totalLimites !== 6) {
    throw new Error(`Verificación de semilla fallida: planes=${totalPlanes}, limites=${totalLimites}`);
  }

  console.log('Planes y límites verificados: 3 planes y 6 límites; los existentes no se modificaron.');
}

main()
  .catch((error) => {
    console.error('No se pudo inicializar los planes de membresía:', error.message);
    process.exitCode = 1;
  })
  .finally(async () => {
    await db.end().catch(() => {});
  });
