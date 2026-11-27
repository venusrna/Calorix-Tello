import { Routes, Route, Navigate } from 'react-router-dom';
import AdminLayout from './components/AdminLayout';
import Resumen from './pages/Resumen';
import Nutriologas from './pages/Nutriologas';
import Cuentas from './pages/Cuentas';
import Pacientes from './pages/Pacientes';

function App() {
  return (
    <AdminLayout>
      <Routes>
        <Route path="/" element={<Resumen />} />
        <Route path="/nutriologas" element={<Nutriologas />} />
        <Route path="/cuentas" element={<Cuentas />} />
        <Route path="/pacientes" element={<Pacientes />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </AdminLayout>
  );
}

export default App;
