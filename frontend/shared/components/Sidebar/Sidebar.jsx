import "./Sidebar.css";
import { Link } from "react-router-dom";

const ENLACES_POR_DEFECTO = [
  { ruta: '/', texto: 'Principal' },
  { ruta: '/pacientes', texto: 'Pacientes' },
  { ruta: '/finanzas', texto: 'Finanzas' },
  { ruta: '/mensajes', texto: 'Mensajes' },
  { ruta: '/nutritips', texto: 'Nutritips' },
  { ruta: '/informacion', texto: 'Información' },
  { ruta: '/membresia', texto: 'Mi suscripción' },
];

function Sidebar({ enlaces = ENLACES_POR_DEFECTO }) {
  return (
    <aside className="sidebar">
      <ul>
        {enlaces.map((enlace) => (
          <li key={enlace.ruta}>
            <Link to={enlace.ruta}>{enlace.texto}</Link>
          </li>
        ))}
      </ul>
    </aside>
  );
}

export default Sidebar;