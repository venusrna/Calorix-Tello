import { Routes, Route } from "react-router-dom";

import "./App.css";
import { getUsuario } from "./config/api";

import Navbar from "./components/Navbar/Navbar";
import Sidebar from "./components/Sidebar/Sidebar";
import Footer from "./components/Footer/Footer";
import Button from "./components/Button/Button";

import Principal from "./pages/Principal/Principal";
import Pacientes from "./pages/Pacientes/Pacientes";
import Resumen from "./pages/Resumen/Resumen";
import Reportes from "./pages/Reportes/Reportes";
import Mensajes from "./pages/Mensajes/Mensajes";
import Nutritips from "./pages/Nutritips/Nutritips";
import Informacion from "./pages/Informacion/Informacion";
import Membresia from "./pages/Membresia/Membresia";

function App() {
  const usuario = getUsuario();

  if (usuario && usuario.rol === "paciente") {
    return (
      <div className="auth-pantalla">
        <div className="auth-tarjeta">
          <div className="auth-logo">CALORIX</div>
          <h1>Acceso no permitido</h1>
          <p className="auth-subtitulo">
            Esta aplicación corresponde al consultorio. Tu área es la de pacientes.
          </p>
          <a className="auth-boton" href="/paciente/">Ir a mi área</a>
        </div>
      </div>
    );
  }

  return (
    <div className="app">

      <Navbar />

      <div className="main-container">

        <Sidebar />

        <main className="content">
          <Routes>
            <Route path="/" element={<Principal />} />
            <Route path="/pacientes" element={<Pacientes />} />
            <Route path="/resumen" element={<Resumen />} />
            <Route path="/reportes" element={<Reportes />} />
            <Route path="/mensajes" element={<Mensajes />} />
            <Route path="/nutritips" element={<Nutritips />} />
            <Route path="/informacion" element={<Informacion />} />
            <Route path="/membresia" element={<Membresia />} />
          </Routes>
        </main>

      </div>

      <Button />

      <Footer />

    </div>
  );
}

export default App;