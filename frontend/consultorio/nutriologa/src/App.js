import { Routes, Route } from "react-router-dom";

import { Navbar, Sidebar, Footer, Button } from "@calorix/shared";

import Principal from "./pages/Principal/Principal";
import Pacientes from "./pages/Pacientes/Pacientes";
import Resumen from "./pages/Resumen/Resumen";
import Reportes from "./pages/Reportes/Reportes";
import Mensajes from "./pages/Mensajes/Mensajes";
import Nutritips from "./pages/Nutritips/Nutritips";
import Informacion from "./pages/Informacion/Informacion";
import Membresia from "./pages/Membresia/Membresia";

function App() {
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
