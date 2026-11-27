import React from 'react';
import { clearSession, getUsuario, LOGOUT_EVENT } from '../config/api';
import '../components/AuthGate/AuthGate.css';

export default function RoleGate({ roles, children }) {
  const usuario = getUsuario();

  if (roles && roles.length > 0 && (!usuario || !roles.includes(usuario.rol))) {
    return (
      <div className="auth-pantalla">
        <div className="auth-tarjeta">
          <div className="auth-logo">CALORIX</div>
          <h1>Acceso no permitido</h1>
          <p className="auth-subtitulo">Tu cuenta no tiene acceso a esta interfaz.</p>
          <button
            className="auth-boton"
            type="button"
            onClick={() => {
              clearSession();
              window.dispatchEvent(new CustomEvent(LOGOUT_EVENT));
            }}
          >
            Cerrar sesión
          </button>
        </div>
      </div>
    );
  }

  return children;
}
