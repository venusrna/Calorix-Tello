const express = require('express');
const router = express.Router();
const db = require('../db');
const { parsePagination } = require('../utils/validation');

// GET /api/smae/grupos - Grupos oficiales del SMAE con sus promedios de macronutrientes
router.get('/grupos', async (req, res) => {
  try {
    const { limite, offset } = parsePagination(req.query, 50, 100);
    const [grupos] = await db.query(
      'SELECT * FROM smae_grupos ORDER BY orden_visual ASC LIMIT ? OFFSET ?',
      [limite, offset]
    );
    res.json(grupos);
  } catch (error) {
    console.error('Error al obtener grupos SMAE:', error);
    res.status(500).json({ error: 'Error al consultar grupos SMAE' });
  }
});

// GET /api/smae/alimentos - Buscador de alimentos SMAE por nombre, grupo o código
router.get('/alimentos', async (req, res) => {
  try {
    const { buscar, grupo_id, codigo_grupo } = req.query;
    const { limite, offset } = parsePagination(req.query, 50, 200);
    let query = `
      SELECT sa.*, sg.nombre_grupo, sg.subgrupo 
      FROM smae_alimentos sa
      JOIN smae_grupos sg ON sa.smae_grupo_id = sg.smae_grupo_id
      WHERE sa.activo = 1
    `;
    const params = [];

    if (buscar) {
      query += ' AND sa.nombre_alimento LIKE ?';
      params.push(`%${buscar}%`);
    }

    if (grupo_id) {
      query += ' AND sa.smae_grupo_id = ?';
      params.push(grupo_id);
    }

    if (codigo_grupo) {
      query += ' AND sa.codigo_grupo = ?';
      params.push(codigo_grupo);
    }

    query += ' ORDER BY sa.nombre_alimento ASC LIMIT ? OFFSET ?';
    params.push(limite, offset);

    const [alimentos] = await db.query(query, params);
    res.json(alimentos);
  } catch (error) {
    console.error('Error al buscar alimentos SMAE:', error);
    res.status(500).json({ error: 'Error al buscar alimentos en SMAE' });
  }
});

// GET /api/smae/alimentos/:id - Detalle y aporte nutricional de un alimento por ID
router.get('/alimentos/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const [alimentos] = await db.query(
      `SELECT sa.*, sg.nombre_grupo, sg.subgrupo 
       FROM smae_alimentos sa
       JOIN smae_grupos sg ON sa.smae_grupo_id = sg.smae_grupo_id
       WHERE sa.smae_alimento_id = ?`,
      [id]
    );

    if (alimentos.length === 0) {
      return res.status(404).json({ error: 'Alimento no encontrado' });
    }

    res.json(alimentos[0]);
  } catch (error) {
    console.error('Error al obtener alimento SMAE:', error);
    res.status(500).json({ error: 'Error al consultar alimento' });
  }
});

module.exports = router;
