const fs = require('fs');
const path = require('path');

const raiz = path.resolve(__dirname, '..');
const rutas = [
  'frontend/shared/dist/index.js',
  'frontend/administrador/build/index.html',
  'frontend/consultorio/nutriologa/build/index.html',
  'frontend/consultorio/pacientes/build/index.html',
  'backend/server.js',
  'backend/db.js',
  'backend/scripts/create-admin.js',
];

let fallo = false;
for (const ruta of rutas) {
  const existe = fs.existsSync(path.join(raiz, ruta));
  console.log(`${existe ? 'OK  ' : 'FALTA'} ${ruta}`);
  if (!existe) fallo = true;
}

if (fallo) process.exit(1);
console.log('Verificación de estructura completada.');
