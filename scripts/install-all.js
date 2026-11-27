const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const raiz = path.resolve(__dirname, '..');
const pasos = [
  ['npm', ['install', '--ignore-scripts']],
  ['npm', ['--prefix', 'backend', 'install']],
  ['npm', ['run', 'build:shared']],
  ['npm', ['--prefix', 'frontend/administrador', 'install']],
  ['npm', ['--prefix', 'frontend/consultorio/nutriologa', 'install']],
  ['npm', ['--prefix', 'frontend/consultorio/pacientes', 'install']],
];

const aplicaciones = [
  'frontend/administrador',
  'frontend/consultorio/nutriologa',
  'frontend/consultorio/pacientes',
];

for (const aplicacion of aplicaciones) {
  const destino = path.join(raiz, aplicacion, 'node_modules/@calorix/shared');
  try {
    const estado = fs.lstatSync(destino);
    if (estado.isSymbolicLink()) fs.unlinkSync(destino);
    else fs.rmSync(destino, { recursive: true, force: true });
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }
}

let fallo = false;
for (const [comando, argumentos] of pasos) {
  console.log(`==> ${comando} ${argumentos.join(' ')}`);
  const resultado = spawnSync(comando, argumentos, { cwd: raiz, stdio: 'inherit', shell: true });
  if (resultado.status !== 0) {
    fallo = true;
    break;
  }
}

if (fallo) process.exit(1);
console.log('Instalación de todos los paquetes completada.');
