const express = require('express');
const router = express.Router();
const db = require('../db');
const { hashPassword, requireAuth, requireRole } = require('../utils/auth');
const { resolverIntentoAdmin } = require('../utils/creacion-recuperacion');
const {
  normalizeText,
  toPositiveNumber,
  parsePagination,
  esDuplicado,
} = require('../utils/validation');

router.use(requireAuth, requireRole('admin'));

router.get('/status', (req, res) => {
  res.json({
    modulo: 'administracion',
    estado: 'disponible',
    rol: req.user.rol,
  });
});

router.get('/resumen', async (req, res) => {
  try {
    const [porRol] = await db.query(
      'SELECT rol, COUNT(*) AS total FROM clinica_usuarios GROUP BY rol'
    );
    const [pacientesActivos] = await db.query(
      "SELECT COUNT(*) AS total FROM clinica_pacientes WHERE estatus_paciente = 'activo'"
    );
    const [citasVigentes] = await db.query(
      'SELECT COUNT(*) AS total FROM clinica_citas_evaluaciones WHERE es_cita_vigente = 1'
    );

    const usuariosPorRol = {};
    for (const fila of porRol) usuariosPorRol[fila.rol] = Number(fila.total) || 0;

    res.json({
      usuarios: {
        total: Object.values(usuariosPorRol).reduce((suma, total) => suma + total, 0),
        por_rol: usuariosPorRol,
      },
      pacientes_activos: Number(pacientesActivos[0]?.total) || 0,
      citas_vigentes: Number(citasVigentes[0]?.total) || 0,
    });
  } catch (error) {
    console.error('Error al obtener el resumen de administración:', error);
    res.status(500).json({ error: 'No se pudo consultar el resumen' });
  }
});

router.get('/usuarios', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query);
    const [usuarios] = await db.query(
      `SELECT usuario_id, nombre_completo, correo, rol, activo, creado_en
       FROM clinica_usuarios
       ORDER BY creado_en DESC, usuario_id DESC
       LIMIT ? OFFSET ?`,
      [limite, offset]
    );
    res.json(usuarios);
  } catch (error) {
    console.error('Error al listar usuarios:', error);
    res.status(500).json({ error: 'No se pudo consultar las cuentas' });
  }
});

router.post('/nutriologas', async (req, res) => {
  try {
    const nombre = normalizeText(req.body.nombre_completo);
    const correo = normalizeText(req.body.correo)?.toLowerCase();
    const password = typeof req.body.password === 'string' ? req.body.password : '';

    if (!nombre || !correo || !correo.includes('@')) {
      return res.status(400).json({ error: 'nombre_completo y correo válido son obligatorios' });
    }
    if (password.length < 8) {
      return res.status(400).json({ error: 'La contraseña debe tener al menos 8 caracteres' });
    }

    const [existentes] = await db.query(
      'SELECT usuario_id FROM clinica_usuarios WHERE correo = ? LIMIT 1',
      [correo]
    );
    if (existentes.length > 0) {
      return res.status(409).json({ error: 'Ya existe una cuenta con ese correo' });
    }

    const [resultado] = await db.query(
      `INSERT INTO clinica_usuarios (nombre_completo, correo, password_hash, rol, activo, creado_en)
       VALUES (?, ?, ?, 'nutriologa', 1, NOW())`,
      [nombre, correo, hashPassword(password)]
    );

    return res.status(201).json({
      mensaje: 'Cuenta de nutrióloga creada correctamente',
      usuario_id: resultado.insertId,
    });
  } catch (error) {
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'Ya existe una cuenta con ese correo' });
    }
    console.error('Error al crear nutrióloga:', error);
    return res.status(500).json({ error: 'No se pudo crear la cuenta' });
  }
});

router.put('/usuarios/:id', async (req, res) => {
  try {
    const id = toPositiveNumber(req.params.id);
    if (!id) return res.status(400).json({ error: 'id de usuario inválido' });

    const { nombre_completo, correo, activo, rol } = req.body;
    const rolesValidos = ['admin', 'nutriologa', 'paciente'];

    if (rol !== undefined && !rolesValidos.includes(rol)) {
      return res.status(400).json({ error: 'rol no válido' });
    }
    if (correo !== undefined && (!normalizeText(correo) || !String(correo).includes('@'))) {
      return res.status(400).json({ error: 'correo no válido' });
    }
    if (activo !== undefined && ![0, 1, '0', '1', true, false].includes(activo)) {
      return res.status(400).json({ error: 'activo debe ser booleano o 0/1' });
    }
    if (Number(id) === Number(req.user.usuario_id) && rol !== undefined && rol !== req.user.rol) {
      return res.status(400).json({ error: 'No puedes cambiar tu propio rol' });
    }

    const [existentes] = await db.query(
      'SELECT usuario_id FROM clinica_usuarios WHERE usuario_id = ?',
      [id]
    );
    if (existentes.length === 0) {
      return res.status(404).json({ error: 'Cuenta no encontrada' });
    }

    const activoValor = activo === undefined
      ? null
      : (activo === true || activo === 1 || activo === '1' ? 1 : 0);

    await db.query(
      `UPDATE clinica_usuarios
       SET nombre_completo = COALESCE(?, nombre_completo),
           correo = COALESCE(?, correo),
           rol = COALESCE(?, rol),
           activo = COALESCE(?, activo)
       WHERE usuario_id = ?`,
      [
        nombre_completo === undefined ? null : normalizeText(nombre_completo),
        correo === undefined ? null : normalizeText(correo).toLowerCase(),
        rol === undefined ? null : rol,
        activoValor,
        id,
      ]
    );

    return res.json({ mensaje: 'Cuenta actualizada correctamente', usuario_id: id });
  } catch (error) {
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'Ya existe una cuenta con ese correo' });
    }
    console.error('Error al actualizar cuenta:', error);
    return res.status(500).json({ error: 'No se pudo actualizar la cuenta' });
  }
});

router.post('/usuarios/:id/password', async (req, res) => {
  try {
    const id = toPositiveNumber(req.params.id);
    const password = typeof req.body.password === 'string' ? req.body.password : '';

    if (!id || password.length < 8) {
      return res.status(400).json({ error: 'id válido y contraseña de al menos 8 caracteres' });
    }

    const [existentes] = await db.query(
      'SELECT usuario_id FROM clinica_usuarios WHERE usuario_id = ?',
      [id]
    );
    if (existentes.length === 0) {
      return res.status(404).json({ error: 'Cuenta no encontrada' });
    }

    await db.query(
      'UPDATE clinica_usuarios SET password_hash = ? WHERE usuario_id = ?',
      [hashPassword(password), id]
    );

    return res.json({ mensaje: 'Contraseña actualizada correctamente' });
  } catch (error) {
    console.error('Error al actualizar contraseña:', error);
    return res.status(500).json({ error: 'No se pudo actualizar la contraseña' });
  }
});

router.post('/pacientes', async (req, res) => {
  let conn;
  try {
    const nombre = normalizeText(req.body.nombre_completo);
    const correo = normalizeText(req.body.correo)?.toLowerCase();
    const password = typeof req.body.password === 'string' ? req.body.password : '';
    const fechaNacimiento = normalizeText(req.body.fecha_nacimiento);
    const sexoBiologico = normalizeText(req.body.sexo_biologico);
    const estatura = toPositiveNumber(req.body.estatura_cm);
    const telefono = normalizeText(req.body.telefono);

    if (!nombre || !correo || !correo.includes('@')) {
      return res.status(400).json({ error: 'nombre_completo y correo válido son obligatorios' });
    }
    if (password.length < 8) {
      return res.status(400).json({ error: 'La contraseña debe tener al menos 8 caracteres' });
    }
    if (!fechaNacimiento || !sexoBiologico || !estatura) {
      return res.status(400).json({
        error: 'fecha_nacimiento, sexo_biologico y estatura_cm > 0 son obligatorios',
      });
    }

    const codigoExpediente = normalizeText(req.body.codigo_expediente)
      || `EXP-${Date.now().toString().slice(-6)}`;

    conn = await db.getConnection();
    await conn.beginTransaction();

    const [existentes] = await conn.query(
      'SELECT usuario_id FROM clinica_usuarios WHERE correo = ? LIMIT 1',
      [correo]
    );
    if (existentes.length > 0) {
      await conn.rollback();
      return res.status(409).json({ error: 'Ya existe una cuenta con ese correo' });
    }

    const [usuario] = await conn.query(
      `INSERT INTO clinica_usuarios (nombre_completo, correo, password_hash, rol, activo, creado_en)
       VALUES (?, ?, ?, 'paciente', 1, NOW())`,
      [nombre, correo, hashPassword(password)]
    );

    const [paciente] = await conn.query(
      `INSERT INTO clinica_pacientes
        (usuario_id, codigo_expediente, nombre_completo, fecha_nacimiento,
         sexo_biologico, estatura_cm, telefono, correo, estatus_paciente)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'activo')`,
      [
        usuario.insertId,
        codigoExpediente,
        nombre,
        fechaNacimiento,
        sexoBiologico,
        estatura,
        telefono,
        correo,
      ]
    );

    await conn.commit();

    return res.status(201).json({
      mensaje: 'Paciente y su cuenta creados correctamente',
      usuario_id: usuario.insertId,
      paciente_id: paciente.insertId,
      codigo_expediente: codigoExpediente,
    });
  } catch (error) {
    if (conn) {
      try { await conn.rollback(); } catch (rollbackError) { console.error('Error en rollback:', rollbackError); }
    }
    if (esDuplicado(error)) {
      return res.status(409).json({ error: 'Ya existe un registro con esos datos' });
    }
    console.error('Error al crear paciente:', error);
    return res.status(500).json({ error: 'No se pudo crear el paciente' });
  } finally {
    if (conn) conn.release();
  }
});

router.post('/membresia/creacion/:intento_id/resolver', async (req, res) => {
  const intentoId = toPositiveNumber(req.params.intento_id);
  if (!intentoId) {
    return res.status(400).json({ error: 'ID de intento inválido' });
  }

  const decision = normalizeText(req.body && req.body.decision);
  if (!['adoptar', 'liberar', 'mantener_incierto'].includes(decision)) {
    return res.status(400).json({ error: 'Decisión no válida' });
  }

  try {
    const resultado = await resolverIntentoAdmin(intentoId, decision, {
      mp_preapproval_id: normalizeText(req.body && req.body.mp_preapproval_id),
      evidencia: req.body && req.body.evidencia ? req.body.evidencia : null,
      motivo: normalizeText(req.body && req.body.motivo),
      adminId: req.user.usuario_id,
    });
    return res.json({ mensaje: 'Resolución registrada', ...resultado });
  } catch (error) {
    const status = error && error.status ? error.status : 502;
    return res.status(status).json({ error: error.message || 'No se pudo resolver el intento' });
  }
});

module.exports = router;
