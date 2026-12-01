function activo() {
  return process.env.MP_ENV === 'test' ? 'test' : 'production';
}

function archivoEnv() {
  return activo() === 'test' ? '.env.test' : '.env';
}

function liveModeEsperado() {
  return activo() === 'test' ? 0 : 1;
}

function nombreBloqueo(base) {
  return `calorix_${activo()}_${base}`;
}

module.exports = {
  activo,
  archivoEnv,
  liveModeEsperado,
  nombreBloqueo,
};
