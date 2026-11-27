const express = require('express');
const router = express.Router();
const db = require('../db');
const {
  toPositiveNumber,
  normalizeText,
  parsePagination,
  esDuplicado,
} = require('../utils/validation');

// GET /api/pacientes - Listado con búsqueda, estatus y paginación segura
router.get('/', async (req, res) => {
  try {
    const { buscar, estatus } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = `
      SELECT paciente_id, usuario_id, codigo_expediente, nombre_completo, 
             fecha_nacimiento, sexo_biologico, estatura_cm, telefono, correo, 
             estatus_paciente, fecha_registro, actualizado_en,
             TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) AS edad
      FROM clinica_pacientes
      WHERE 1=1
    `;
    const params = [];

    if (buscar) {
      query += ' AND (nombre_completo LIKE ? OR codigo_expediente LIKE ? OR correo LIKE ?)';
      params.push(`%${buscar}%`, `%${buscar}%`, `%${buscar}%`);
    }

    if (estatus) {
      query += ' AND estatus_paciente = ?';
      params.push(estatus);
    }

    query += ' ORDER BY fecha_registro DESC LIMIT ? OFFSET ?';
    params.push(limite, offset);

    const [pacientes] = await db.query(query, params);
    res.json(pacientes);
  } catch (error) {
    console.error('Error al obtener pacientes:', error);
    res.status(500).json({ error: 'Error al consultar los pacientes' });
  }
});

// GET /api/pacientes/:id - Paciente con antecedentes y condición especial
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const [pacientes] = await db.query(
      `SELECT paciente_id, usuario_id, codigo_expediente, nombre_completo, 
              fecha_nacimiento, sexo_biologico, estatura_cm, telefono, correo, 
              estatus_paciente, fecha_registro, actualizado_en,
              TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) AS edad
       FROM clinica_pacientes 
       WHERE paciente_id = ?`,
      [id]
    );

    if (pacientes.length === 0) {
      return res.status(404).json({ error: 'Paciente no encontrado' });
    }

    const paciente = pacientes[0];

    const [enfermedades] = await db.query(
      `SELECT pe.*, d.nombre_enfermedad, d.codigo_cie10 
       FROM paciente_enfermedades pe 
       LEFT JOIN dim_enfermedades d ON pe.enfermedad_id = d.enfermedad_id 
       WHERE pe.paciente_id = ?`,
      [id]
    );

    const [medicamentos] = await db.query(
      `SELECT pm.*, d.nombre_medicamento 
       FROM paciente_medicamentos pm 
       LEFT JOIN dim_medicamentos d ON pm.medicamento_id = d.medicamento_id 
       WHERE pm.paciente_id = ?`,
      [id]
    );

    const [habitos] = await db.query(
      `SELECT ph.*, d.nombre_habito, d.categoria 
       FROM paciente_habitos ph 
       LEFT JOIN dim_habitos d ON ph.habito_id = d.habito_id 
       WHERE ph.paciente_id = ?`,
      [id]
    );

    const [condiciones] = await db.query(
      `SELECT pc.*, d.nombre_condicion, d.kcal_extra, d.proteina_extra_g 
       FROM paciente_condiciones_especiales pc 
       LEFT JOIN dim_condicion_especial d ON pc.condicion_especial_id = d.condicion_especial_id 
       WHERE pc.paciente_id = ? AND pc.vigente = 1`,
      [id]
    );

    res.json({
      ...paciente,
      enfermedades,
      medicamentos,
      habitos,
      condicion_especial: condiciones[0] || null
    });
  } catch (error) {
    console.error('Error al obtener paciente:', error);
    res.status(500).json({ error: 'Error al consultar el detalle del paciente' });
  }
});

// POST /api/pacientes - Registrar un nuevo paciente
router.post('/', async (req, res) => {
  try {
    const {
      codigo_expediente,
      nombre_completo,
      fecha_nacimiento,
      sexo_biologico,
      estatura_cm,
      telefono,
      correo,
      estatus_paciente = 'activo'
    } = req.body;

    const estatura = toPositiveNumber(estatura_cm);

    if (!normalizeText(nombre_completo) || !normalizeText(fecha_nacimiento) ||
        !normalizeText(sexo_biologico) || !estatura) {
      return res.status(400).json({
        error: 'nombre_completo, fecha_nacimiento, sexo_biologico y estatura_cm > 0 son obligatorios'
      });
    }

    const finalUsuarioId = req.user.usuario_id;
    const finalExpediente = normalizeText(codigo_expediente) || `EXP-${Date.now().toString().slice(-6)}`;

    const [resultado] = await db.query(
      `INSERT INTO clinica_pacientes 
       (usuario_id, codigo_expediente, nombre_completo, fecha_nacimiento, sexo_biologico, estatura_cm, telefono, correo, estatus_paciente)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        finalUsuarioId,
        finalExpediente,
        normalizeText(nombre_completo),
        normalizeText(fecha_nacimiento),
        normalizeText(sexo_biologico),
        estatura,
        normalizeText(telefono),
        normalizeText(correo),
        normalizeText(estatus_paciente) || 'activo'
      ]
    );

    res.status(201).json({
      mensaje: 'Paciente registrado exitosamente',
      paciente_id: resultado.insertId,
      codigo_expediente: finalExpediente
    });
  } catch (error) {
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'El código de expediente ya está registrado' });
    }
    console.error('Error al crear paciente:', error);
    res.status(500).json({ error: 'Error al registrar paciente' });
  }
});

// PUT /api/pacientes/:id - Actualizar datos del paciente (strings vacíos => null)
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const {
      codigo_expediente,
      nombre_completo,
      fecha_nacimiento,
      sexo_biologico,
      estatura_cm,
      telefono,
      correo,
      estatus_paciente
    } = req.body;

    const estatura = toPositiveNumber(estatura_cm);
    if (estatura_cm !== undefined && estatura_cm !== null && estatura_cm !== '' && !estatura) {
      return res.status(400).json({ error: 'estatura_cm debe ser un número mayor que 0' });
    }

    const [verificar] = await db.query('SELECT paciente_id FROM clinica_pacientes WHERE paciente_id = ?', [id]);
    if (verificar.length === 0) {
      return res.status(404).json({ error: 'Paciente no encontrado' });
    }

    await db.query(
      `UPDATE clinica_pacientes 
       SET codigo_expediente = COALESCE(?, codigo_expediente),
           nombre_completo = COALESCE(?, nombre_completo),
           fecha_nacimiento = COALESCE(?, fecha_nacimiento),
           sexo_biologico = COALESCE(?, sexo_biologico),
           estatura_cm = COALESCE(?, estatura_cm),
           telefono = COALESCE(?, telefono),
           correo = COALESCE(?, correo),
           estatus_paciente = COALESCE(?, estatus_paciente)
       WHERE paciente_id = ?`,
      [
        normalizeText(codigo_expediente),
        normalizeText(nombre_completo),
        normalizeText(fecha_nacimiento),
        normalizeText(sexo_biologico),
        estatura,
        normalizeText(telefono),
        normalizeText(correo),
        normalizeText(estatus_paciente),
        id
      ]
    );

    res.json({ mensaje: 'Paciente actualizado correctamente', paciente_id: id });
  } catch (error) {
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'El código de expediente ya está registrado' });
    }
    console.error('Error al actualizar paciente:', error);
    res.status(500).json({ error: 'Error al actualizar el paciente' });
  }
});

// DELETE /api/pacientes/:id - Eliminar o desactivar un paciente
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { hardDelete } = req.query;

    const [verificar] = await db.query('SELECT paciente_id FROM clinica_pacientes WHERE paciente_id = ?', [id]);
    if (verificar.length === 0) {
      return res.status(404).json({ error: 'Paciente no encontrado' });
    }

    if (hardDelete === 'true') {
      await db.query('DELETE FROM clinica_pacientes WHERE paciente_id = ?', [id]);
      return res.json({ mensaje: 'Paciente eliminado definitivamente de la base de datos' });
    }

    await db.query("UPDATE clinica_pacientes SET estatus_paciente = 'inactivo' WHERE paciente_id = ?", [id]);
    return res.json({ mensaje: 'Paciente marcado como inactivo correctamente' });
  } catch (error) {
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'Conflicto al eliminar el paciente' });
    }
    console.error('Error al eliminar paciente:', error);
    res.status(500).json({ error: 'Error al eliminar el paciente' });
  }
});

module.exports = router;
