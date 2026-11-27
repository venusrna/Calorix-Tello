const fs = require('fs');
const path = require('path');

function resolver(modulo) {
  const candidatos = [
    path.join(__dirname, 'node_modules', modulo),
    path.resolve(__dirname, '../../../node_modules', modulo),
    path.resolve(__dirname, '../../node_modules', modulo),
    path.resolve(__dirname, '../../consultorio/nutriologa/node_modules', modulo),
    path.resolve(__dirname, '../../administrador/node_modules', modulo),
  ];
  for (const candidato of candidatos) {
    if (fs.existsSync(candidato)) return candidato;
  }
  throw new Error(`No se encontró ${modulo}; instala las dependencias del proyecto primero.`);
}

const babel = require(resolver('@babel/core'));
const presetReact = require(resolver('@babel/preset-react'));

const raiz = path.resolve(__dirname, '..');
const destino = path.join(raiz, 'dist');
const omitir = new Set(['dist', 'node_modules', 'scripts', 'public']);

function recorrer(directorio) {
  for (const entrada of fs.readdirSync(directorio, { withFileTypes: true })) {
    if (omitir.has(entrada.name)) continue;
    const origen = path.join(directorio, entrada.name);
    if (entrada.isDirectory()) {
      recorrer(origen);
      continue;
    }
    if (!/\.(js|jsx|css)$/.test(entrada.name)) continue;

    const relativo = path.relative(raiz, origen).replace(/\.jsx$/, '.js');
    const salida = path.join(destino, relativo);
    fs.mkdirSync(path.dirname(salida), { recursive: true });

    if (entrada.name.endsWith('.css')) {
      fs.copyFileSync(origen, salida);
    } else {
      const resultado = babel.transformFileSync(origen, {
        babelrc: false,
        configFile: false,
        presets: [[presetReact, { runtime: 'automatic' }]],
      });
      fs.writeFileSync(salida, resultado.code);
    }
    console.log('generado: ' + relativo);
  }
}

fs.rmSync(destino, { recursive: true, force: true });
fs.mkdirSync(destino, { recursive: true });
recorrer(raiz);
