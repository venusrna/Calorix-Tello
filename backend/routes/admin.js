const express = require('express');
const router = express.Router();
const { requireAuth, requireRole } = require('../utils/auth');

router.get('/status', requireAuth, requireRole('admin'), (req, res) => {
  res.json({
    modulo: 'administracion',
    estado: 'disponible',
    rol: req.user.rol,
  });
});

module.exports = router;
