const express = require('express');
const router = express.Router();
const db = require('../db');
const { parsePagination } = require('../utils/validation');

// GET /api/catalogos/enfermedades - Patologías y diagnósticos (CIE-10)
router.get('/enfermedades', async (req, res) => {
  try {
    const { categoria, buscar } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = 'SELECT * FROM dim_enfermedades WHERE 1=1';
    const params = [];

    if (categoria) {
      query += ' AND categoria = ?';
      params.push(categoria);
    }
    if (buscar) {
      query += ' AND (nombre_enfermedad LIKE ? OR codigo_cie10 LIKE ?)';
      params.push(`%${buscar}%`, `%${buscar}%`);
    }

    query += ' ORDER BY categoria, nombre_enfermedad LIMIT ? OFFSET ?';
    params.push(limite, offset);
    const [enfermedades] = await db.query(query, params);
    res.json(enfermedades);
  } catch (error) {
    console.error('Error al obtener catálogo de enfermedades:', error);
    res.status(500).json({ error: 'Error al consultar catálogo de enfermedades' });
  }
});

// GET /api/catalogos/medicamentos - Listado de medicamentos
router.get('/medicamentos', async (req, res) => {
  try {
    const { buscar, categoria } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = 'SELECT * FROM dim_medicamentos WHERE 1=1';
    const params = [];

    if (categoria) {
      query += ' AND categoria = ?';
      params.push(categoria);
    }
    if (buscar) {
      query += ' AND (nombre_medicamento LIKE ? OR principio_activo LIKE ?)';
      params.push(`%${buscar}%`, `%${buscar}%`);
    }

    query += ' ORDER BY nombre_medicamento LIMIT ? OFFSET ?';
    params.push(limite, offset);
    const [medicamentos] = await db.query(query, params);
    res.json(medicamentos);
  } catch (error) {
    console.error('Error al obtener catálogo de medicamentos:', error);
    res.status(500).json({ error: 'Error al consultar catálogo de medicamentos' });
  }
});

// GET /api/catalogos/suplementos - Suplementos nutricionales y deportivos
router.get('/suplementos', async (req, res) => {
  try {
    const { tipo, buscar } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = 'SELECT * FROM dim_suplementos WHERE 1=1';
    const params = [];

    if (tipo) {
      query += ' AND tipo = ?';
      params.push(tipo);
    }
    if (buscar) {
      query += ' AND nombre_suplemento LIKE ?';
      params.push(`%${buscar}%`);
    }

    query += ' ORDER BY tipo, nombre_suplemento LIMIT ? OFFSET ?';
    params.push(limite, offset);
    const [suplementos] = await db.query(query, params);
    res.json(suplementos);
  } catch (error) {
    console.error('Error al obtener catálogo de suplementos:', error);
    res.status(500).json({ error: 'Error al consultar catálogo de suplementos' });
  }
});

// GET /api/catalogos/habitos - Hábitos y estilo de vida
router.get('/habitos', async (req, res) => {
  try {
    const { categoria } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = 'SELECT * FROM dim_habitos WHERE 1=1';
    const params = [];

    if (categoria) {
      query += ' AND categoria = ?';
      params.push(categoria);
    }

    query += ' ORDER BY categoria, nombre_habito LIMIT ? OFFSET ?';
    params.push(limite, offset);
    const [habitos] = await db.query(query, params);
    res.json(habitos);
  } catch (error) {
    console.error('Error al obtener catálogo de hábitos:', error);
    res.status(500).json({ error: 'Error al consultar catálogo de hábitos' });
  }
});

// GET /api/catalogos/condiciones-especiales - Condiciones especiales activas
router.get('/condiciones-especiales', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query, 100, 200);
    const [condiciones] = await db.query(
      'SELECT * FROM dim_condicion_especial WHERE activo = 1 ORDER BY condicion_especial_id LIMIT ? OFFSET ?',
      [limite, offset]
    );
    res.json(condiciones);
  } catch (error) {
    console.error('Error al obtener condiciones especiales:', error);
    res.status(500).json({ error: 'Error al consultar condiciones especiales' });
  }
});

// GET /api/catalogos/tipos-plan - Tipos de planes nutricionales
router.get('/tipos-plan', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query, 100, 200);
    const [tipos] = await db.query(
      'SELECT * FROM dim_tipo_plan_nutricional ORDER BY tipo_plan_id LIMIT ? OFFSET ?',
      [limite, offset]
    );
    res.json(tipos);
  } catch (error) {
    console.error('Error al obtener tipos de plan:', error);
    res.status(500).json({ error: 'Error al consultar tipos de plan' });
  }
});

// GET /api/catalogos/todos - Catálogos completos en una sola respuesta
router.get('/todos', async (req, res) => {
  try {
    const [enfermedades] = await db.query('SELECT * FROM dim_enfermedades ORDER BY nombre_enfermedad');
    const [medicamentos] = await db.query('SELECT * FROM dim_medicamentos ORDER BY nombre_medicamento');
    const [suplementos] = await db.query('SELECT * FROM dim_suplementos ORDER BY nombre_suplemento');
    const [habitos] = await db.query('SELECT * FROM dim_habitos ORDER BY categoria, nombre_habito');
    const [condiciones] = await db.query('SELECT * FROM dim_condicion_especial WHERE activo = 1');
    const [tiposPlan] = await db.query('SELECT * FROM dim_tipo_plan_nutricional');

    res.json({
      enfermedades,
      medicamentos,
      suplementos,
      habitos,
      condiciones_especiales: condiciones,
      tipos_plan: tiposPlan
    });
  } catch (error) {
    console.error('Error al obtener todos los catálogos:', error);
    res.status(500).json({ error: 'Error al cargar los catálogos generales' });
  }
});

module.exports = router;
