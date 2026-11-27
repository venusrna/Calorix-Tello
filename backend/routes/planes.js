const express = require('express');
const router = express.Router();
const db = require('../db');
const {
  toNullableNumber,
  toPositiveInteger,
  toPositiveNumber,
  normalizeText,
  parsePagination,
} = require('../utils/validation');

// GET /api/planes - Obtener planes (soporta filtros ?paciente_id= y ?vigente=true)
router.get('/', async (req, res) => {
  try {
    const { paciente_id, vigente } = req.query;
    const { limite, offset } = parsePagination(req.query);
    let query = `
      SELECT pn.*, p.nombre_completo AS paciente, c.fecha_cita
      FROM plan_nutricional pn
      JOIN clinica_pacientes p ON pn.paciente_id = p.paciente_id
      JOIN clinica_citas_evaluaciones c ON pn.cita_id = c.cita_id
      WHERE 1=1
    `;
    const params = [];

    if (paciente_id) {
      query += ' AND pn.paciente_id = ?';
      params.push(paciente_id);
    }

    if (vigente !== undefined) {
      query += ' AND pn.plan_vigente = ?';
      params.push(vigente === 'true' ? 1 : 0);
    }

    query += ' ORDER BY pn.fecha_inicio DESC, pn.plan_id DESC LIMIT ? OFFSET ?';
    params.push(limite, offset);

    const [planes] = await db.query(query, params);
    res.json(planes);
  } catch (error) {
    console.error('Error al obtener planes:', error);
    res.status(500).json({ error: 'Error al consultar planes' });
  }
});

// GET /api/planes/resumen/:paciente_id - Resumen del plan vigente usando la vista oficial
router.get('/resumen/:paciente_id', async (req, res) => {
  try {
    const { paciente_id } = req.params;
    const [resumen] = await db.query(
      `SELECT * FROM v_resumen_paciente_vigente WHERE paciente_id = ?`,
      [paciente_id]
    );

    if (resumen.length === 0) {
      return res.status(404).json({ error: 'No se encontró un plan vigente para este paciente' });
    }

    const base = resumen[0];
    const equivalencias = resumen.map(r => ({
      smae_grupo_id: r.smae_grupo_id,
      codigo_grupo: r.codigo_grupo,
      nombre_grupo: r.nombre_grupo,
      subgrupo: r.subgrupo,
      orden_visual: r.orden_visual,
      equivalentes_diarios: r.equivalentes_diarios,
      kcal_calculadas: r.kcal_calculadas,
      proteina_calculada_g: r.proteina_calculada_g,
      lipidos_calculados_g: r.lipidos_calculados_g,
      hc_calculados_g: r.hc_calculados_g,
      unidades_chc: r.unidades_chc
    }));

    res.json({
      paciente_id: base.paciente_id,
      paciente: base.paciente,
      estatus_paciente: base.estatus_paciente,
      cita_id: base.cita_id,
      numero_cita: base.numero_cita,
      fecha_cita: base.fecha_cita,
      peso_actual_kg: base.peso_actual_kg,
      peso_meta_kg: base.peso_meta_kg,
      porcentaje_grasa: base.porcentaje_grasa,
      masa_grasa_kg: base.masa_grasa_kg,
      masa_muscular_esqueletica_kg: base.masa_muscular_esqueletica_kg,
      tasa_metabolica_basal_kcal: base.tasa_metabolica_basal_kcal,
      gasto_energetico_total_kcal: base.gasto_energetico_total_kcal,
      diagnostico_nutricional: base.diagnostico_nutricional,
      recomendaciones_nutriologa: base.recomendaciones_nutriologa,
      plan_id: base.plan_id,
      tipo_plan: base.tipo_plan,
      kcal_meta_diaria: base.kcal_meta_diaria,
      equivalencias_smae: equivalencias
    });
  } catch (error) {
    console.error('Error al obtener resumen de plan:', error);
    res.status(500).json({ error: 'Error al consultar resumen del plan' });
  }
});

// GET /api/planes/:id - Detalle completo evitando N+1 con IN (?)
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const [planes] = await db.query(
      `SELECT pn.*, p.nombre_completo AS paciente, c.fecha_cita 
       FROM plan_nutricional pn
       JOIN clinica_pacientes p ON pn.paciente_id = p.paciente_id
       JOIN clinica_citas_evaluaciones c ON pn.cita_id = c.cita_id
       WHERE pn.plan_id = ?`,
      [id]
    );

    if (planes.length === 0) {
      return res.status(404).json({ error: 'Plan nutricional no encontrado' });
    }

    const plan = planes[0];

    const [equivalentes] = await db.query(
      `SELECT ped.*, sg.codigo_grupo, sg.nombre_grupo, sg.subgrupo 
       FROM plan_equivalentes_diarios ped
       JOIN smae_grupos sg ON ped.smae_grupo_id = sg.smae_grupo_id
       WHERE ped.plan_id = ?
       ORDER BY sg.orden_visual ASC`,
      [id]
    );

    const [tiempos] = await db.query(
      `SELECT * FROM plan_tiempos_comida WHERE plan_id = ? ORDER BY orden_comida ASC`,
      [id]
    );

    const idsTiempos = tiempos.map(t => t.tiempo_comida_id);
    if (idsTiempos.length > 0) {
      const [distribuciones] = await db.query(
        `SELECT pdt.*, sg.nombre_grupo, sg.codigo_grupo, sg.subgrupo 
         FROM plan_distribucion_tiempos pdt
         JOIN smae_grupos sg ON pdt.smae_grupo_id = sg.smae_grupo_id
         WHERE pdt.tiempo_comida_id IN (?)
         ORDER BY sg.orden_visual ASC`,
        [idsTiempos]
      );
      const porTiempo = new Map();
      for (const distribucion of distribuciones) {
        const destino = porTiempo.get(distribucion.tiempo_comida_id) || [];
        destino.push(distribucion);
        porTiempo.set(distribucion.tiempo_comida_id, destino);
      }
      for (const tiempo of tiempos) {
        tiempo.distribucion = porTiempo.get(tiempo.tiempo_comida_id) || [];
      }
    } else {
      for (const tiempo of tiempos) tiempo.distribucion = [];
    }

    const [menus] = await db.query(
      `SELECT * FROM menu_opciones WHERE plan_id = ?`,
      [id]
    );

    const idsMenus = menus.map(menu => menu.menu_opcion_id);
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
      for (const menu of menus) {
        menu.alimentos = porMenu.get(menu.menu_opcion_id) || [];
      }
    } else {
      for (const menu of menus) menu.alimentos = [];
    }

    res.json({
      ...plan,
      equivalentes_diarios: equivalentes,
      tiempos_comida: tiempos,
      menus
    });
  } catch (error) {
    console.error('Error al obtener detalle del plan:', error);
    res.status(500).json({ error: 'Error al consultar detalle del plan' });
  }
});

// POST /api/planes - Crear un plan nutricional con todas sus escrituras en una transacción
router.post('/', async (req, res) => {
  let conn;
  try {
    const {
      paciente_id,
      cita_id,
      numero_version = 1,
      tipo_plan = 'mantenimiento',
      tipo_plan_id,
      fecha_inicio = new Date().toISOString().split('T')[0],
      fecha_fin,
      kcal_meta_diaria,
      proteina_meta_g,
      lipidos_meta_g,
      hc_meta_g,
      estado_aprobacion = 'aprobado_nutriologa',
      plan_vigente = 1,
      equivalentes = [],
      tiempos_comida = []
    } = req.body;

    const pacienteId = toPositiveInteger(paciente_id);
    const citaId = toPositiveInteger(cita_id);
    const kcal = toPositiveNumber(kcal_meta_diaria);

    if (!pacienteId || !citaId || !kcal) {
      return res.status(400).json({
        error: 'paciente_id, cita_id y kcal_meta_diaria deben ser números válidos mayores que 0'
      });
    }

    const equivalentesValidos = [];
    for (const eq of Array.isArray(equivalentes) ? equivalentes : []) {
      const grupoId = toPositiveInteger(eq?.smae_grupo_id);
      const valor = toNullableNumber(eq?.equivalentes_diarios);
      if (!grupoId || valor === null || valor < 0) {
        return res.status(400).json({ error: 'equivalentes contiene valores inválidos' });
      }
      equivalentesValidos.push({ grupoId, valor });
    }

    const tiemposBase = Array.isArray(tiempos_comida) && tiempos_comida.length > 0
      ? tiempos_comida
      : [
          { nombre_tiempo: 'Desayuno', orden_comida: 1, horario_sugerido: '08:30:00' },
          { nombre_tiempo: 'Colación matutina', orden_comida: 2, horario_sugerido: '11:30:00' },
          { nombre_tiempo: 'Comida', orden_comida: 3, horario_sugerido: '14:30:00' },
          { nombre_tiempo: 'Cena', orden_comida: 4, horario_sugerido: '20:30:00' }
        ];

    const tiemposValidos = [];
    for (const tiempo of tiemposBase) {
      const nombre = normalizeText(tiempo?.nombre_tiempo);
      if (!nombre) {
        return res.status(400).json({ error: 'Cada tiempo de comida requiere nombre_tiempo' });
      }
      const distribucion = [];
      for (const dist of Array.isArray(tiempo?.distribucion) ? tiempo.distribucion : []) {
        const grupoId = toPositiveInteger(dist?.smae_grupo_id);
        const valor = toNullableNumber(dist?.equivalentes_tiempo);
        if (!grupoId || valor === null || valor < 0) {
          return res.status(400).json({ error: 'La distribución de tiempos contiene valores inválidos' });
        }
        distribucion.push({ grupoId, valor });
      }
      tiemposValidos.push({
        nombre,
        orden: toPositiveInteger(tiempo?.orden_comida) || 1,
        horario: normalizeText(tiempo?.horario_sugerido),
        distribucion
      });
    }

    conn = await db.getConnection();
    await conn.beginTransaction();

    if (plan_vigente) {
      await conn.query(
        'UPDATE plan_nutricional SET plan_vigente = 0 WHERE paciente_id = ?',
        [pacienteId]
      );
    }

    const [resultado] = await conn.query(
      `INSERT INTO plan_nutricional (
        paciente_id, cita_id, numero_version, tipo_plan, tipo_plan_id,
        fecha_inicio, fecha_fin, kcal_meta_diaria, proteina_meta_g,
        lipidos_meta_g, hc_meta_g, estado_aprobacion, plan_vigente
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        pacienteId,
        citaId,
        toPositiveInteger(numero_version) || 1,
        tipo_plan,
        toPositiveInteger(tipo_plan_id),
        fecha_inicio,
        normalizeText(fecha_fin),
        kcal,
        toNullableNumber(proteina_meta_g),
        toNullableNumber(lipidos_meta_g),
        toNullableNumber(hc_meta_g),
        estado_aprobacion,
        plan_vigente ? 1 : 0
      ]
    );

    const planId = resultado.insertId;

    for (const eq of equivalentesValidos) {
      await conn.query(
        `INSERT INTO plan_equivalentes_diarios (plan_id, smae_grupo_id, equivalentes_diarios)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE equivalentes_diarios = VALUES(equivalentes_diarios)`,
        [planId, eq.grupoId, eq.valor]
      );
    }

    for (const tiempo of tiemposValidos) {
      const [resTiempo] = await conn.query(
        `INSERT INTO plan_tiempos_comida (plan_id, nombre_tiempo, orden_comida, horario_sugerido)
         VALUES (?, ?, ?, ?)`,
        [planId, tiempo.nombre, tiempo.orden, tiempo.horario]
      );

      for (const dist of tiempo.distribucion) {
        await conn.query(
          `INSERT INTO plan_distribucion_tiempos (tiempo_comida_id, smae_grupo_id, equivalentes_tiempo)
           VALUES (?, ?, ?)
           ON DUPLICATE KEY UPDATE equivalentes_tiempo = VALUES(equivalentes_tiempo)`,
          [resTiempo.insertId, dist.grupoId, dist.valor]
        );
      }
    }

    await conn.commit();

    res.status(201).json({
      mensaje: 'Plan nutricional, equivalentes y tiempos de comida creados exitosamente',
      plan_id: planId
    });
  } catch (error) {
    if (conn) {
      try { await conn.rollback(); } catch (rollbackError) { console.error('Error en rollback:', rollbackError); }
    }
    console.error('Error al registrar plan:', error);
    res.status(500).json({ error: 'Error al registrar el plan nutricional' });
  } finally {
    if (conn) conn.release();
  }
});

// PUT /api/planes/aprobar/:id - Aprobar y activar un plan de forma atómica
router.put('/aprobar/:id', async (req, res) => {
  let conn;
  try {
    const planId = toPositiveInteger(req.params.id);
    if (!planId) {
      return res.status(400).json({ error: 'id de plan inválido' });
    }

    conn = await db.getConnection();
    await conn.beginTransaction();

    const [planes] = await conn.query(
      'SELECT paciente_id FROM plan_nutricional WHERE plan_id = ?',
      [planId]
    );
    if (planes.length === 0) {
      await conn.rollback();
      return res.status(404).json({ error: 'Plan no encontrado' });
    }

    await conn.query(
      'UPDATE plan_nutricional SET plan_vigente = 0 WHERE paciente_id = ?',
      [planes[0].paciente_id]
    );
    await conn.query(
      `UPDATE plan_nutricional 
       SET estado_aprobacion = 'aprobado_nutriologa', plan_vigente = 1 
       WHERE plan_id = ?`,
      [planId]
    );

    await conn.commit();
    res.json({ mensaje: 'Plan aprobado y marcado como vigente con éxito' });
  } catch (error) {
    if (conn) {
      try { await conn.rollback(); } catch (rollbackError) { console.error('Error en rollback:', rollbackError); }
    }
    console.error('Error al aprobar plan:', error);
    res.status(500).json({ error: 'Error al aprobar el plan' });
  } finally {
    if (conn) conn.release();
  }
});

module.exports = router;
