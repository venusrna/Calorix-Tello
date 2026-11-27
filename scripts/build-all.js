const path = require('path');
const { spawnSync } = require('child_process');

const raiz = path.resolve(__dirname, '..');
const pasos = [
  ['npm', ['run', 'build:shared']],
  ['npm', ['--prefix', 'frontend/administrador', 'run', 'build']],
  ['npm', ['--prefix', 'frontend/consultorio/nutriologa', 'run', 'build']],
  ['npm', ['--prefix', 'frontend/consultorio/pacientes', 'run', 'build']],
];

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
console.log('Compilación de las tres aplicaciones completada.');
