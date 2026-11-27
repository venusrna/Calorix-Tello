const express = require('express');
const router = express.Router();
const db = require('../db');
const { hashPassword, verifyPassword, signToken, requireAuth } = require('../utils/auth');
const { authLimiter, setupLimiter } = require('../utils/limits');

// GET /api/auth/status - Indica si falta configurar la cuenta inicial
router.get('/status', async (req, res) => {
  try {
    const [usuarios] = await db.query(
      "SELECT usuario_id, password_hash FROM clinica_usuarios WHERE rol = 'nutriologa'"
    );
    const needsSetup =
      usuarios.length === 0 ||
      usuarios.every((u) => !u.password_hash || u.password_hash === 'default_hash');

    res.json({ needsSetup });
  } catch (error) {
    console.error('Error al verificar estado de autenticación:', error);
    res.status(500).json({ error: 'Error al verificar estado de autenticación' });
  }
});

// POST /api/auth/setup - Configura la contraseña inicial si la tabla está vacía o con default_hash
router.post('/setup', setupLimiter, async (req, res) => {
  try {
    const { nombre_completo, correo, password } = req.body;
    if (!nombre_completo || !correo || !password || password.length < 6) {
      return res.status(400).json({
        error: 'nombre_completo, correo y una contraseña de al menos 6 caracteres son obligatorios',
      });
    }

    const [usuarios] = await db.query(
      "SELECT usuario_id, password_hash FROM clinica_usuarios WHERE rol = 'nutriologa'"
    );
    const yaConfigurado = usuarios.some(
      (u) => u.password_hash && u.password_hash !== 'default_hash'
    );

    if (yaConfigurado) {
      return res.status(403).json({ error: 'La cuenta inicial ya fue configurada' });
    }

    const passwordHash = hashPassword(password);
    let usuarioId;

    if (usuarios.length === 0) {
      const [resultado] = await db.query(
        `INSERT INTO clinica_usuarios (nombre_completo, correo, password_hash, rol)
         VALUES (?, ?, ?, 'nutriologa')`,
        [nombre_completo.trim(), correo.trim().toLowerCase(), passwordHash]
      );
      usuarioId = resultado.insertId;
    } else {
      usuarioId = usuarios[0].usuario_id;
      await db.query(
        `UPDATE clinica_usuarios
         SET nombre_completo = ?, correo = ?, password_hash = ?
         WHERE usuario_id = ?`,
        [nombre_completo.trim(), correo.trim().toLowerCase(), passwordHash, usuarioId]
      );
    }

    const userPayload = {
      usuario_id: usuarioId,
      nombre_completo: nombre_completo.trim(),
      correo: correo.trim().toLowerCase(),
      rol: 'nutriologa',
    };

    const token = signToken(userPayload);
    res.status(201).json({ token, usuario: userPayload });
  } catch (error) {
    console.error('Error en setup inicial:', error);
    res.status(500).json({ error: 'Error al configurar la cuenta inicial' });
  }
});

// POST /api/auth/login - Iniciar sesión
router.post('/login', authLimiter, async (req, res) => {
  try {
    const { correo, password } = req.body;
    if (!correo || !password) {
      return res.status(400).json({ error: 'Correo y contraseña obligatorios' });
    }

    const [usuarios] = await db.query(
      `SELECT usuario_id, nombre_completo, correo, password_hash, rol
       FROM clinica_usuarios
       WHERE correo = ?
       LIMIT 1`,
      [correo.trim().toLowerCase()]
    );

    if (usuarios.length === 0 || !verifyPassword(password, usuarios[0].password_hash)) {
      return res.status(401).json({ error: 'Credenciales inválidas' });
    }

    const u = usuarios[0];
    const userPayload = {
      usuario_id: u.usuario_id,
      nombre_completo: u.nombre_completo,
      correo: u.correo,
      rol: u.rol,
    };

    const token = signToken(userPayload);
    res.json({ token, usuario: userPayload });
  } catch (error) {
    console.error('Error en login:', error);
    res.status(500).json({ error: 'Error al iniciar sesión' });
  }
});

// GET /api/auth/me - Obtener usuario autenticado actual
router.get('/me', requireAuth, (req, res) => {
  res.json({ usuario: req.user });
});

module.exports = router;
