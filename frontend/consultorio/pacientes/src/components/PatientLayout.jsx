import { NavLink } from 'react-router-dom';
import { getUsuario, LOGOUT_EVENT } from '@calorix/shared';

const enlaces = [
  { ruta: '/', texto: 'Mi perfil' },
  { ruta: '/resumen', texto: 'Resumen' },
  { ruta: '/citas', texto: 'Mis evaluaciones' },
  { ruta: '/plan', texto: 'Mi plan' },
  { ruta: '/mensajes', texto: 'Mensajes' },
  { ruta: '/nutritips', texto: 'Nutritips' },
  { ruta: '/informacion', texto: 'Información' },
];

function PatientLayout({ children }) {
  const usuario = getUsuario();

  function cerrarSesion() {
    window.dispatchEvent(new CustomEvent(LOGOUT_EVENT));
  }

  return (
    <div className="paciente-app">
      <header className="paciente-header">
        <div className="paciente-marca">CALORIX <span>Paciente</span></div>
        <nav className="paciente-nav">
          {enlaces.map((enlace) => (
            <NavLink
              key={enlace.ruta}
              to={enlace.ruta}
              end={enlace.ruta === '/'}
              className={({ isActive }) => (isActive ? 'paciente-link activo' : 'paciente-link')}
            >
              {enlace.texto}
            </NavLink>
          ))}
        </nav>
        <div className="paciente-sesion">
          <span>{usuario?.nombre_completo || 'Paciente'}</span>
          <button type="button" onClick={cerrarSesion}>Cerrar sesión</button>
        </div>
      </header>

      <main className="paciente-contenido">{children}</main>

      <footer className="paciente-footer">
        Calorix · Consultorio de Nutrición Integral · Área del paciente
      </footer>
    </div>
  );
}

export default PatientLayout;
