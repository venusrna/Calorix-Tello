const express = require('express');
const router = express.Router();
const db = require('../db');
const {
  toPositiveNumber,
  normalizeText,
  parsePagination,
} = require('../utils/validation');

async function resolverPaciente(req, res, next) {
  try {
    const [filas] = await db.query(
      'SELECT paciente_id FROM clinica_pacientes WHERE usuario_id = ? LIMIT 1',
      [req.user.usuario_id]
    );

    if (filas.length === 0) {
      return res.status(403).json({ error: 'Tu cuenta no tiene un expediente de paciente vinculado' });
    }

    req.pacienteId = filas[0].paciente_id;
    return next();
  } catch (error) {
    console.error('Error al resolver el paciente de la sesión:', error);
    return res.status(500).json({ error: 'No se pudo resolver tu expediente' });
  }
}

router.use(resolverPaciente);

router.get('/perfil', async (req, res) => {
  try {
    const [pacientes] = await db.query(
      `SELECT paciente_id, codigo_expediente, nombre_completo, fecha_nacimiento,
              sexo_biologico, estatura_cm, telefono, correo, estatus_paciente,
              fecha_registro, actualizado_en
       FROM clinica_pacientes
       WHERE paciente_id = ?`,
      [req.pacienteId]
    );

    if (pacientes.length === 0) {
      return res.status(404).json({ error: 'Expediente no encontrado' });
    }

    return res.json(pacientes[0]);
  } catch (error) {
    console.error('Error al obtener el perfil del paciente:', error);
    return res.status(500).json({ error: 'No se pudo consultar tu perfil' });
  }
});

router.put('/perfil', async (req, res) => {
  try {
    const { nombre_completo, telefono, correo, estatura_cm } = req.body;

    if (nombre_completo !== undefined && !normalizeText(nombre_completo)) {
      return res.status(400).json({ error: 'nombre_completo no puede estar vacío' });
    }

    let estatura = null;
    if (estatura_cm !== undefined && estatura_cm !== null && estatura_cm !== '') {
      estatura = toPositiveNumber(estatura_cm);
      if (!estatura) {
        return res.status(400).json({ error: 'estatura_cm debe ser un número mayor que 0' });
      }
    }

    await db.query(
      `UPDATE clinica_pacientes
       SET nombre_completo = COALESCE(?, nombre_completo),
           telefono = COALESCE(?, telefono),
           correo = COALESCE(?, correo),
           estatura_cm = COALESCE(?, estatura_cm),
           actualizado_en = NOW()
       WHERE paciente_id = ?`,
      [
        normalizeText(nombre_completo),
        normalizeText(telefono),
        normalizeText(correo),
        estatura,
        req.pacienteId,
      ]
    );

    return res.json({ mensaje: 'Tus datos se actualizaron correctamente' });
  } catch (error) {
    console.error('Error al actualizar el perfil del paciente:', error);
    return res.status(500).json({ error: 'No se pudo actualizar tu perfil' });
  }
});

router.get('/citas', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query);
    const [citas] = await db.query(
      `SELECT cita_id, fecha_cita, equipo_medicion, peso_actual_kg, peso_meta_kg,
              imc, porcentaje_grasa, masa_muscular_esqueletica_kg,
              enfoque_sugerido_sistema, diagnostico_nutricional,
              recomendaciones_nutriologa, es_cita_vigente
       FROM clinica_citas_evaluaciones
       WHERE paciente_id = ?
       ORDER BY fecha_cita DESC
       LIMIT ? OFFSET ?`,
      [req.pacienteId, limite, offset]
    );

    return res.json(citas);
  } catch (error) {
    console.error('Error al obtener las citas del paciente:', error);
    return res.status(500).json({ error: 'No se pudo consultar tus citas' });
  }
});

router.get('/citas/historial', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query, 100, 500);
    const [historial] = await db.query(
      `SELECT * FROM v_historial_citas_paciente
       WHERE paciente_id = ?
       ORDER BY fecha_cita ASC
       LIMIT ? OFFSET ?`,
      [req.pacienteId, limite, offset]
    );

    return res.json(historial);
  } catch (error) {
    console.error('Error al obtener el historial del paciente:', error);
    return res.status(500).json({ error: 'No se pudo consultar tu historial' });
  }
});

router.get('/plan/detalle', async (req, res) => {
  try {
    const [planes] = await db.query(
      `SELECT plan_id FROM plan_nutricional
       WHERE paciente_id = ? AND plan_vigente = 1
       ORDER BY plan_id DESC
       LIMIT 1`,
      [req.pacienteId]
    );

    if (planes.length === 0) {
      return res.json({ menus: [], tiempos_comida: [] });
    }

    const planId = planes[0].plan_id;
    const [menus] = await db.query(
      'SELECT * FROM menu_opciones WHERE plan_id = ?',
      [planId]
    );

    const idsMenus = menus.map((menu) => menu.menu_opcion_id);
    if (idsMenus.length > 0) {
      const [alimentos] = await db.query(
        `SELECT mta.*, sa.nombre_alimento, sa.unidad_medida, tc.nombre_tiempo
         FROM menu_tiempo_alimentos mta
         JOIN smae_alimentos sa ON mta.smae_alimento_id = sa.smae_alimento_id
         JOIN plan_tiempos_comida tc ON mta.tiempo_comida_id = tc.tiempo_comida_id
         WHERE mta.menu_opcion_id IN (?)
         ORDER BY tc.orden_comida ASC`,
        [idsMenus]
      );
      const porMenu = new Map();
      for (const alimento of alimentos) {
        const destino = porMenu.get(alimento.menu_opcion_id) || [];
        destino.push(alimento);
        porMenu.set(alimento.menu_opcion_id, destino);
      }
      for (const menu of menus) menu.alimentos = porMenu.get(menu.menu_opcion_id) || [];
    } else {
      for (const menu of menus) menu.alimentos = [];
    }

    return res.json({ plan_id: planId, menus, tiempos_comida: [] });
  } catch (error) {
    console.error('Error al obtener el detalle del plan del paciente:', error);
    return res.status(500).json({ error: 'No se pudo consultar el detalle de tu plan' });
  }
});

router.get('/plan', async (req, res) => {
  try {
    const [planes] = await db.query(
      `SELECT * FROM v_resumen_paciente_vigente
       WHERE paciente_id = ?
       LIMIT 1`,
      [req.pacienteId]
    );

    if (planes.length === 0) {
      return res.status(404).json({ error: 'No tienes un plan vigente asignado' });
    }

    return res.json(planes[0]);
  } catch (error) {
    console.error('Error al obtener el plan del paciente:', error);
    return res.status(500).json({ error: 'No se pudo consultar tu plan' });
  }
});

router.get('/finanzas', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query);
    const [movimientos] = await db.query(
      `SELECT fm.movimiento_id, fm.tipo_movimiento, fm.monto, fm.fecha_movimiento,
              fm.concepto, fm.metodo_pago, fm.estatus_pago, fc.nombre_categoria
       FROM finanzas_movimientos fm
       LEFT JOIN finanzas_categorias fc ON fm.categoria_fin_id = fc.categoria_fin_id
       WHERE fm.paciente_id = ?
       ORDER BY fm.fecha_movimiento DESC, fm.movimiento_id DESC
       LIMIT ? OFFSET ?`,
      [req.pacienteId, limite, offset]
    );

    return res.json(movimientos);
  } catch (error) {
    console.error('Error al obtener los movimientos del paciente:', error);
    return res.status(500).json({ error: 'No se pudo consultar tus movimientos' });
  }
});

module.exports = router;
