const path = require('path');

require('dotenv').config({ path: path.join(__dirname, '.env.admin') });

const db = require('../db');
const { hashPassword, verifyPassword } = require('../utils/auth');

const correo = (process.env.ADMIN_EMAIL || '').trim().toLowerCase();
const password = process.env.ADMIN_PASSWORD || '';
const nombreCompleto = (process.env.ADMIN_NOMBRE || 'Administrador Calorix').trim();

function fallar(mensaje) {
  console.error(mensaje);
  process.exitCode = 1;
}

async function main() {
  if (!correo || !correo.includes('@')) {
    return fallar('ADMIN_EMAIL no válido. Configura ADMIN_EMAIL en el entorno o en backend/.env.admin');
  }
  if (password.length < 8) {
    return fallar('ADMIN_PASSWORD debe tener al menos 8 caracteres');
  }

  const [existentes] = await db.query(
    'SELECT usuario_id, correo, rol FROM clinica_usuarios WHERE correo = ? LIMIT 1',
    [correo]
  );

  if (existentes.length > 0) {
    console.log('La cuenta ya existe; no se modifica ningún dato.');
    console.log(`Correo: ${existentes[0].correo} | rol: ${existentes[0].rol}`);
    return;
  }

  const passwordHash = hashPassword(password);
  const [resultado] = await db.query(
    `INSERT INTO clinica_usuarios
       (nombre_completo, correo, password_hash, rol, activo, creado_en)
     VALUES (?, ?, ?, 'admin', 1, NOW())`,
    [nombreCompleto, correo, passwordHash]
  );

  const guardado = await db.query(
    'SELECT password_hash FROM clinica_usuarios WHERE usuario_id = ?',
    [resultado.insertId]
  );

  if (!guardado[0].length || guardado[0][0].password_hash !== passwordHash || !verifyPassword(password, passwordHash)) {
    throw new Error('La verificación del hash guardado falló');
  }

  console.log('Cuenta administradora creada correctamente.');
  console.log(`ID: ${resultado.insertId} | Correo: ${correo} | rol: admin`);
  console.log(`Hash: ${passwordHash.split('$')[0]} (nunca se guarda la contraseña en texto plano)`);
}

main()
  .catch((error) => {
    console.error('No se pudo crear la cuenta administradora:', error.message);
    process.exitCode = 1;
  })
  .finally(async () => {
    await db.end().catch(() => {});
  });
