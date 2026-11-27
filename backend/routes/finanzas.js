const express = require('express');
const router = express.Router();
const db = require('../db');
const {
  toNullableNumber,
  toPositiveInteger,
  parsePagination,
  esDuplicado,
} = require('../utils/validation');

// GET /api/finanzas - Listar movimientos (inicio y fin pueden usarse por separado)
router.get('/', async (req, res) => {
  try {
    const { tipo, paciente_id, estatus, inicio, fin } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = `
      SELECT fm.*, 
             p.nombre_completo AS paciente, 
             p.codigo_expediente,
             fc.nombre_categoria
      FROM finanzas_movimientos fm
      LEFT JOIN clinica_pacientes p ON fm.paciente_id = p.paciente_id
      LEFT JOIN finanzas_categorias fc ON fm.categoria_fin_id = fc.categoria_fin_id
      WHERE 1=1
    `;
    const params = [];

    if (tipo) {
      query += ' AND fm.tipo_movimiento = ?';
      params.push(tipo);
    }
    if (paciente_id) {
      query += ' AND fm.paciente_id = ?';
      params.push(paciente_id);
    }
    if (estatus) {
      query += ' AND fm.estatus_pago = ?';
      params.push(estatus);
    }
    if (inicio) {
      query += ' AND fm.fecha_movimiento >= ?';
      params.push(inicio);
    }
    if (fin) {
      query += ' AND fm.fecha_movimiento <= ?';
      params.push(fin);
    }

    query += ' ORDER BY fm.fecha_movimiento DESC, fm.movimiento_id DESC LIMIT ? OFFSET ?';
    params.push(limite, offset);

    const [movimientos] = await db.query(query, params);
    res.json(movimientos);
  } catch (error) {
    console.error('Error al obtener movimientos financieros:', error);
    res.status(500).json({ error: 'Error al consultar finanzas' });
  }
});

// GET /api/finanzas/resumen-mensual - Reporte consolidado mensual
router.get('/resumen-mensual', async (req, res) => {
  try {
    const [reporte] = await db.query(
      `SELECT * FROM v_reportes_financieros_mensual ORDER BY periodo_ym DESC LIMIT 12`
    );
    res.json(reporte);
  } catch (error) {
    console.error('Error al obtener reporte financiero:', error);
    res.status(500).json({ error: 'Error al consultar resumen mensual' });
  }
});

// GET /api/finanzas/categorias - Catálogo de categorías
router.get('/categorias', async (req, res) => {
  try {
    const { tipo } = req.query;
    const { limite, offset } = parsePagination(req.query, 100, 200);
    let query = 'SELECT * FROM finanzas_categorias';
    const params = [];
    if (tipo) {
      query += ' WHERE tipo_movimiento = ?';
      params.push(tipo);
    }
    query += ' ORDER BY tipo_movimiento, nombre_categoria LIMIT ? OFFSET ?';
    params.push(limite, offset);
    const [categorias] = await db.query(query, params);
    res.json(categorias);
  } catch (error) {
    console.error('Error al obtener categorías financieras:', error);
    res.status(500).json({ error: 'Error al consultar categorías' });
  }
});

// GET /api/finanzas/metricas-clinicas - Métricas agregadas y pacientes en riesgo
router.get('/metricas-clinicas', async (req, res) => {
  try {
    const [metricas] = await db.query('SELECT * FROM v_metricas_clinicas_pacientes_activos');

    const [pacientesRiesgo] = await db.query(`
      SELECT p.nombre_completo AS paciente, 
             c.grasa_visceral_nivel AS grasa_visceral, 
             c.masa_muscular_esqueletica_kg AS musculo, 
             c.imc,
             c.porcentaje_grasa
      FROM clinica_pacientes p
      JOIN clinica_citas_evaluaciones c ON p.paciente_id = c.paciente_id
      WHERE p.estatus_paciente = 'activo' 
        AND c.es_cita_vigente = 1
        AND (c.grasa_visceral_nivel >= 10 OR c.imc >= 30 OR c.imc <= 18.5)
      ORDER BY c.grasa_visceral_nivel DESC
      LIMIT 10
    `);

    res.json({
      resumen_global: metricas[0] || null,
      pacientes_riesgo: pacientesRiesgo
    });
  } catch (error) {
    console.error('Error al obtener métricas clínicas:', error);
    res.status(500).json({ error: 'Error al consultar métricas clínicas' });
  }
});

// POST /api/finanzas - Registrar un movimiento de ingreso o gasto
router.post('/', async (req, res) => {
  try {
    const {
      tipo_movimiento,
      monto,
      fecha_movimiento = new Date().toISOString().split('T')[0],
      concepto,
      categoria_fin_id,
      paciente_id,
      cita_id,
      metodo_pago = 'efectivo',
      estatus_pago = 'pagado'
    } = req.body;

    const montoValido = toNullableNumber(monto);
    const conceptoValido = typeof concepto === 'string' ? concepto.trim() : '';
    const tipoValido = tipo_movimiento === 'ingreso' || tipo_movimiento === 'gasto';

    if (!tipoValido || !montoValido || montoValido <= 0 || !conceptoValido) {
      return res.status(400).json({
        error: 'tipo_movimiento (ingreso/gasto), monto > 0 y concepto son obligatorios'
      });
    }

    const categoriaId = toPositiveInteger(categoria_fin_id);
    const pacienteId = toPositiveInteger(paciente_id);
    const citaId = toPositiveInteger(cita_id);

    const [resultado] = await db.query(
      `INSERT INTO finanzas_movimientos (
        tipo_movimiento, monto, fecha_movimiento, concepto,
        categoria_fin_id, paciente_id, cita_id, metodo_pago, estatus_pago
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        tipo_movimiento,
        montoValido,
        fecha_movimiento,
        conceptoValido,
        categoriaId,
        pacienteId,
        citaId,
        metodo_pago,
        estatus_pago
      ]
    );

    res.status(201).json({
      mensaje: 'Movimiento financiero registrado exitosamente',
      movimiento_id: resultado.insertId
    });
  } catch (error) {
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'El movimiento financiero ya está registrado' });
    }
    console.error('Error al registrar movimiento financiero:', error);
    res.status(500).json({ error: 'Error al registrar movimiento' });
  }
});

module.exports = router;
