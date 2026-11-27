import { Routes, Route } from "react-router-dom";

import {
  Navbar,
  Sidebar,
  Footer,
  Button,
  Mensajes,
  Nutritips,
  Informacion,
} from "@calorix/shared";

import Principal from "./pages/Principal/Principal";
import Pacientes from "./pages/Pacientes/Pacientes";
import Finanzas from "./pages/Finanzas/Finanzas";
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
            <Route path="/finanzas" element={<Finanzas />} />
            <Route path="/mensajes" element={<Mensajes />} />
            <Route path="/nutritips" element={<Nutritips />} />
            <Route path="/informacion" element={<Informacion editable />} />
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
