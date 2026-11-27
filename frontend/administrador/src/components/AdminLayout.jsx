import { NavLink } from 'react-router-dom';
import { getUsuario, LOGOUT_EVENT } from '@calorix/shared';

const enlaces = [
  { ruta: '/', texto: 'Resumen' },
  { ruta: '/nutriologas', texto: 'Nutriólogas' },
  { ruta: '/cuentas', texto: 'Cuentas' },
  { ruta: '/pacientes', texto: 'Alta de pacientes' },
];

function AdminLayout({ children }) {
  const usuario = getUsuario();

  function cerrarSesion() {
    window.dispatchEvent(new CustomEvent(LOGOUT_EVENT));
  }

  return (
    <div className="admin-app">
      <header className="admin-header">
        <div className="admin-marca">CALORIX <span>Administración</span></div>
        <nav className="admin-nav">
          {enlaces.map((enlace) => (
            <NavLink
              key={enlace.ruta}
              to={enlace.ruta}
              end={enlace.ruta === '/'}
              className={({ isActive }) => (isActive ? 'admin-link activo' : 'admin-link')}
            >
              {enlace.texto}
            </NavLink>
          ))}
        </nav>
        <div className="admin-sesion">
          <span>{usuario?.nombre_completo || 'Administrador'}</span>
          <button type="button" onClick={cerrarSesion}>Cerrar sesión</button>
        </div>
      </header>

      <main className="admin-contenido">{children}</main>

      <footer className="admin-footer">
        Calorix · Panel de administración · Acceso restringido a administradores
      </footer>
    </div>
  );
}

export default AdminLayout;
