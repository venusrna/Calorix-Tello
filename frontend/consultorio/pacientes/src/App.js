import { Routes, Route, Navigate } from 'react-router-dom';
import {
  Navbar,
  Sidebar,
  Footer,
  Button,
  Mensajes,
  Informacion,
} from '@calorix/shared';
import Resumen from './pages/Resumen/Resumen';

const enlaces = [
  { ruta: '/resumen', texto: 'Resumen' },
  { ruta: '/mensajes', texto: 'Mensajes' },
  { ruta: '/informacion', texto: 'Información' },
];

function App() {
  return (
    <div className="app">

      <Navbar rutaTips="/resumen" />

      <div className="main-container">

        <Sidebar enlaces={enlaces} />

        <main className="content">
          <Routes>
            <Route path="/" element={<Navigate to="/resumen" replace />} />
            <Route path="/resumen" element={<Resumen />} />
            <Route path="/mensajes" element={<Mensajes />} />
            <Route path="/informacion" element={<Informacion editable={false} />} />
            <Route path="*" element={<Navigate to="/resumen" replace />} />
          </Routes>
        </main>

      </div>

      <Button />

      <Footer />

    </div>
  );
}

export default App;
