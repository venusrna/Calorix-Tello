(function () {
  var usuario = null;
  try {
    usuario = JSON.parse(window.localStorage.getItem('calorix_usuario') || 'null');
  } catch (error) {
    usuario = null;
  }

  var rol = usuario && usuario.rol;
  var destino = rol === 'paciente'
    ? '/paciente/'
    : rol === 'admin'
      ? '/admin/'
      : rol === 'nutriologa'
        ? '/consultorio/'
        : '/paciente/';

  var actual = window.location.pathname.replace(/\/+$/, '') || '/';
  var objetivo = destino.replace(/\/+$/, '') || '/';

  if (actual === objetivo || actual.indexOf(objetivo + '/') === 0) return;
  window.location.replace(objetivo + '/');
})();
