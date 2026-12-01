const fs = require('fs');
const path = require('path');
const entorno = require('./utils/entorno');
require('dotenv').config({ path: path.join(__dirname, entorno.archivoEnv()) });

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const db = require('./db');
const { generalLimiter } = require('./utils/limits');
const { startWebhookWorker } = require('./workers/webhook-worker');
const { startCobrosWorker } = require('./workers/membresia-cobros-worker');

// Importar rutas de cada módulo
const authRoutes = require('./routes/auth');
const pacientesRoutes = require('./routes/pacientes');
const citasRoutes = require('./routes/citas');
const planesRoutes = require('./routes/planes');
const finanzasRoutes = require('./routes/finanzas');
const catalogosRoutes = require('./routes/catalogos');
const smaeRoutes = require('./routes/smae');
const adminRoutes = require('./routes/admin');
const miRoutes = require('./routes/mi');
const informacionRoutes = require('./routes/informacion');
const membresiaRoutes = require('./routes/membresia');
const webhookRoutes = require('./routes/webhooks');
const { requireAuth, requireRole } = require('./utils/auth');
const { requireAccesoClinico } = require('./utils/acceso');

const app = express();

// Middlewares globales
app.set('trust proxy', 1);

const corsOrigin = process.env.CORS_ORIGIN;
app.use(
  cors({
    origin: corsOrigin ? corsOrigin.split(',').map((o) => o.trim()) : false,
  })
);
app.use(helmet());
app.use(express.json({ limit: '1mb' }));
app.use('/api/webhooks', webhookRoutes);
app.use(generalLimiter);

// Ruta base de estado de la API
app.get('/api', (req, res) => {
  res.json({
    mensaje: 'API Calorix - Consultorio de Nutrición Integral',
    estado: 'en línea',
    version: '1.0.0',
    modulos: [
      '/api/auth',
      '/api/admin',
      '/api/mi',
      '/api/informacion',
      '/api/pacientes',
      '/api/citas',
      '/api/planes',
      '/api/finanzas',
      '/api/catalogos',
      '/api/smae',
      '/api/webhooks'
    ]
  });
});

// Rutas públicas de autenticación
app.use('/api/auth', authRoutes);

// Panel de administración (solo rol admin)
app.use('/api/admin', adminRoutes);

// Área del paciente: el identificador se deriva siempre del token, nunca del cliente
app.use('/api/mi', requireAuth, requireRole('paciente'), miRoutes);

// Información del consultorio: lectura para los tres roles, escritura solo nutrióloga
app.use('/api/informacion', requireAuth, requireRole('nutriologa', 'paciente', 'admin'), requireAccesoClinico, informacionRoutes);
app.use('/api/membresia', requireAuth, requireRole('nutriologa'), membresiaRoutes);

// Registro de rutas clínicas (solo personal nutriólogo o administración)
app.use('/api/pacientes', requireAuth, requireRole('nutriologa', 'admin'), requireAccesoClinico, pacientesRoutes);
app.use('/api/citas', requireAuth, requireRole('nutriologa', 'admin'), requireAccesoClinico, citasRoutes);
app.use('/api/planes', requireAuth, requireRole('nutriologa', 'admin'), requireAccesoClinico, planesRoutes);
app.use('/api/finanzas', requireAuth, requireRole('nutriologa', 'admin'), requireAccesoClinico, finanzasRoutes);
app.use('/api/catalogos', requireAuth, requireRole('nutriologa', 'admin'), requireAccesoClinico, catalogosRoutes);
app.use('/api/smae', requireAuth, requireRole('nutriologa', 'admin'), requireAccesoClinico, smaeRoutes);

// Manejo centralizado de errores 404 exclusivo para rutas de la API
app.use('/api', (req, res) => {
  res.status(404).json({ error: 'Ruta no encontrada en la API de Calorix' });
});

const nutriologaBuild = entorno.activo() === 'test'
  ? path.join(__dirname, '../frontend/consultorio/nutriologa/build-test')
  : path.join(__dirname, '../frontend/consultorio/nutriologa/build');

const aplicaciones = [
  { ruta: '/admin', build: path.join(__dirname, '../frontend/administrador/build') },
  { ruta: '/consultorio', build: nutriologaBuild },
  { ruta: '/paciente', build: path.join(__dirname, '../frontend/consultorio/pacientes/build') },
];

for (const { ruta, build } of aplicaciones) {
  const indexHtmlPath = path.join(build, 'index.html');
  if (!fs.existsSync(indexHtmlPath)) continue;

  app.use(ruta, express.static(build, { index: false }));
  app.get(ruta, (req, res) => res.sendFile(indexHtmlPath));
  app.get(`${ruta}/{*splat}`, (req, res) => res.sendFile(indexHtmlPath));
}

// Compatibilidad: la aplicación original sigue disponible en la raíz
const buildPath = path.join(__dirname, '../build');
const indexHtmlPath = path.join(buildPath, 'index.html');
if (fs.existsSync(indexHtmlPath)) {
  app.use(express.static(buildPath));

  app.get('/{*splat}', (req, res) => {
    res.sendFile(indexHtmlPath);
  });
}

// Manejo centralizado de errores 500
app.use((err, req, res, next) => {
  console.error('Error interno del servidor:', err);
  res.status(500).json({ error: 'Ocurrió un error inesperado en el servidor' });
});

const PORT = process.env.PORT || 3001;

app.listen(PORT, async () => {
  console.log(`====================================================`);
  console.log(` Servidor Calorix backend corriendo en el puerto ${PORT}`);
  console.log(`====================================================`);
  
  // Verificación inicial de conexión a la base de datos MySQL
  try {
    await db.query('SELECT 1');
    console.log(` Conexión exitosa con la base de datos MySQL (${process.env.DB_NAME || process.env.MYSQLDATABASE || 'conectada'})`);
  } catch (error) {
    console.error(` Error al conectar con la base de datos MySQL:`, error.message);
  }
  startWebhookWorker();
  startCobrosWorker();
});
