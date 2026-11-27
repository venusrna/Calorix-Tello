const fs = require('fs');
const path = require('path');
const express = require('express');
const { requireAuth, requireRole } = require('../utils/auth');

const router = express.Router();
const archivo = process.env.INFORMACION_FILE || path.join(__dirname, '../data/informacion.json');

const CAMPOS = [
  'consultorio',
  'horarios',
  'calle',
  'ciudad',
  'estado',
  'ubicacion',
  'nombre',
  'correo',
  'cedula',
  'universidad',
  'experiencia',
  'informacion',
];

function datosVacios() {
  const datos = {};
  for (const campo of CAMPOS) datos[campo] = '';
  return datos;
}

function leerInformacion() {
  try {
    if (!fs.existsSync(archivo)) return datosVacios();
    const contenido = JSON.parse(fs.readFileSync(archivo, 'utf8'));
    const datos = datosVacios();
    for (const campo of CAMPOS) {
      datos[campo] = typeof contenido[campo] === 'string' ? contenido[campo] : '';
    }
    return datos;
  } catch (error) {
    console.error('Error al leer la información del consultorio:', error.message);
    return datosVacios();
  }
}

router.get('/', requireAuth, requireRole('nutriologa', 'paciente', 'admin'), (req, res) => {
  res.json(leerInformacion());
});

router.put('/', requireAuth, requireRole('nutriologa'), (req, res) => {
  try {
    const datos = datosVacios();
    for (const campo of CAMPOS) {
      const valor = req.body && req.body[campo];
      datos[campo] = typeof valor === 'string' ? valor.trim().slice(0, 2000) : '';
    }

    fs.mkdirSync(path.dirname(archivo), { recursive: true });
    fs.writeFileSync(archivo, JSON.stringify(datos, null, 2), 'utf8');

    res.json({ mensaje: 'Información guardada correctamente', informacion: datos });
  } catch (error) {
    console.error('Error al guardar la información del consultorio:', error.message);
    res.status(500).json({ error: 'No se pudo guardar la información' });
  }
});

module.exports = router;
