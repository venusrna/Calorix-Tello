import "./Sidebar.css";
import { Link } from "react-router-dom";

function Sidebar() {
  return (
    <aside className="sidebar">
      <ul>

        <li>
          <Link to="/">Principal</Link>
        </li>

        <li>
          <Link to="/pacientes">Pacientes</Link>
        </li>

        <li>
          <Link to="/resumen">Resumen</Link>
        </li>

        <li>
          <Link to="/reportes">Reportes</Link>
        </li>

        <li>
          <Link to="/mensajes">Mensajes</Link>
        </li>

        <li>
          <Link to="/nutritips">Nutritips</Link>
        </li>

        <li>
          <Link to="/informacion">Información</Link>
        </li>

        <li>
          <Link to="/membresia">Mi suscripción</Link>
        </li>

      </ul>
    </aside>
  );
}

export default Sidebar;