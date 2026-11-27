const express = require('express');
const router = express.Router();
const db = require('../db');
const {
  toNullableNumber,
  toPositiveNumber,
  toPositiveInteger,
  parsePagination,
} = require('../utils/validation');

// GET /api/citas - Listar citas (opcionalmente filtrado por paciente_id o es_cita_vigente)
router.get('/', async (req, res) => {
  try {
    const { paciente_id, vigente } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = `
      SELECT c.*, p.nombre_completo AS paciente, p.codigo_expediente
      FROM clinica_citas_evaluaciones c
      JOIN clinica_pacientes p ON c.paciente_id = p.paciente_id
      WHERE 1=1
    `;
    const params = [];

    if (paciente_id) {
      query += ' AND c.paciente_id = ?';
      params.push(paciente_id);
    }

    if (vigente !== undefined) {
      query += ' AND c.es_cita_vigente = ?';
      params.push(vigente === 'true' ? 1 : 0);
    }

    query += ' ORDER BY c.fecha_cita DESC LIMIT ? OFFSET ?';
    params.push(limite, offset);

    const [citas] = await db.query(query, params);
    res.json(citas);
  } catch (error) {
    console.error('Error al obtener citas:', error);
    res.status(500).json({ error: 'Error al consultar citas' });
  }
});

// GET /api/citas/historial/:paciente_id - Historial para gráficas de evolución
router.get('/historial/:paciente_id', async (req, res) => {
  try {
    const { paciente_id } = req.params;
    const { limite, offset } = parsePagination(req.query, 100, 500);
    const [historial] = await db.query(
      `SELECT * FROM v_historial_citas_paciente 
       WHERE paciente_id = ? 
       ORDER BY fecha_cita ASC LIMIT ? OFFSET ?`,
      [paciente_id, limite, offset]
    );
    res.json(historial);
  } catch (error) {
    console.error('Error al obtener historial de citas:', error);
    res.status(500).json({ error: 'Error al consultar historial del paciente' });
  }
});

// GET /api/citas/:id - Obtener una cita específica con sus mediciones
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const [citas] = await db.query(
      `SELECT c.*, p.nombre_completo AS paciente, p.estatura_cm, p.sexo_biologico
       FROM clinica_citas_evaluaciones c
       JOIN clinica_pacientes p ON c.paciente_id = p.paciente_id
       WHERE c.cita_id = ?`,
      [id]
    );

    if (citas.length === 0) {
      return res.status(404).json({ error: 'Cita no encontrada' });
    }

    res.json(citas[0]);
  } catch (error) {
    console.error('Error al obtener detalle de cita:', error);
    res.status(500).json({ error: 'Error al consultar la cita' });
  }
});

// POST /api/citas - Registrar una nueva evaluación / consulta (InBody/ACCUNIQ)
router.post('/', async (req, res) => {
  let conn;
  try {
    const {
      paciente_id,
      fecha_cita = new Date(),
      equipo_medicion = 'InBody / ACCUNIQ BC310',
      peso_actual_kg,
      peso_meta_kg,
      control_peso_kg,
      control_grasa_kg,
      control_musculo_kg,
      imc,
      masa_grasa_kg,
      porcentaje_grasa,
      masa_muscular_esqueletica_kg,
      masa_libre_grasa_kg,
      agua_corporal_total_l,
      agua_intracelular_l,
      agua_extracelular_l,
      relacion_ecw_tbw,
      grasa_visceral_nivel,
      tasa_metabolica_basal_kcal,
      gasto_energetico_total_kcal,
      enfoque_sugerido_sistema = 'mantenimiento',
      motivo_enfoque_sistema,
      diagnostico_nutricional,
      recomendaciones_nutriologa,
      glucosa_mg_dl,
      presion_sistolica_mmhg,
      presion_diastolica_mmhg
    } = req.body;

    const pacienteId = toPositiveInteger(paciente_id);
    const peso = toPositiveNumber(peso_actual_kg);

    if (!pacienteId || !peso) {
      return res.status(400).json({
        error: 'paciente_id y peso_actual_kg deben ser números válidos mayores que 0'
      });
    }

    conn = await db.getConnection();
    await conn.beginTransaction();

    const [pacientes] = await conn.query(
      'SELECT paciente_id FROM clinica_pacientes WHERE paciente_id = ?',
      [pacienteId]
    );
    if (pacientes.length === 0) {
      await conn.rollback();
      return res.status(404).json({ error: 'Paciente no encontrado' });
    }

    await conn.query(
      'UPDATE clinica_citas_evaluaciones SET es_cita_vigente = 0 WHERE paciente_id = ?',
      [pacienteId]
    );

    // Los deltas y cita_anterior_id se calculan automáticamente mediante el trigger trg_citas_before_insert
    const [resultado] = await conn.query(
      `INSERT INTO clinica_citas_evaluaciones (
        paciente_id, fecha_cita, equipo_medicion, peso_actual_kg, peso_meta_kg,
        control_peso_kg, control_grasa_kg, control_musculo_kg, imc, masa_grasa_kg,
        porcentaje_grasa, masa_muscular_esqueletica_kg, masa_libre_grasa_kg,
        agua_corporal_total_l, agua_intracelular_l, agua_extracelular_l, relacion_ecw_tbw,
        grasa_visceral_nivel, tasa_metabolica_basal_kcal, gasto_energetico_total_kcal,
        enfoque_sugerido_sistema, motivo_enfoque_sistema, diagnostico_nutricional,
        recomendaciones_nutriologa, es_cita_vigente, glucosa_mg_dl,
        presion_sistolica_mmhg, presion_diastolica_mmhg
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?, ?)`,
      [
        pacienteId,
        fecha_cita,
        equipo_medicion,
        peso,
        toNullableNumber(peso_meta_kg),
        toNullableNumber(control_peso_kg),
        toNullableNumber(control_grasa_kg),
        toNullableNumber(control_musculo_kg),
        toNullableNumber(imc),
        toNullableNumber(masa_grasa_kg),
        toNullableNumber(porcentaje_grasa),
        toNullableNumber(masa_muscular_esqueletica_kg),
        toNullableNumber(masa_libre_grasa_kg),
        toNullableNumber(agua_corporal_total_l),
        toNullableNumber(agua_intracelular_l),
        toNullableNumber(agua_extracelular_l),
        toNullableNumber(relacion_ecw_tbw),
        toNullableNumber(grasa_visceral_nivel),
        toNullableNumber(tasa_metabolica_basal_kcal),
        toNullableNumber(gasto_energetico_total_kcal),
        enfoque_sugerido_sistema,
        motivo_enfoque_sistema || null,
        diagnostico_nutricional || null,
        recomendaciones_nutriologa || null,
        toNullableNumber(glucosa_mg_dl),
        toNullableNumber(presion_sistolica_mmhg),
        toNullableNumber(presion_diastolica_mmhg)
      ]
    );

    const [citaCreada] = await conn.query(
      'SELECT * FROM clinica_citas_evaluaciones WHERE cita_id = ?',
      [resultado.insertId]
    );

    await conn.commit();

    res.status(201).json({
      mensaje: 'Evaluación y cita registrada exitosamente',
      cita: citaCreada[0]
    });
  } catch (error) {
    if (conn) {
      try { await conn.rollback(); } catch (rollbackError) { console.error('Error en rollback:', rollbackError); }
    }
    console.error('Error al registrar cita:', error);
    res.status(500).json({ error: 'Error al registrar la cita' });
  } finally {
    if (conn) conn.release();
  }
});

module.exports = router;
