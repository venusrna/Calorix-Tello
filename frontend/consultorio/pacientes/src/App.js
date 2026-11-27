import { Routes, Route, Navigate } from 'react-router-dom';
import { Mensajes, Informacion } from '@calorix/shared';
import PatientLayout from './components/PatientLayout';
import Resumen from './pages/Resumen';

function App() {
  return (
    <PatientLayout>
      <Routes>
        <Route path="/" element={<Navigate to="/resumen" replace />} />
        <Route path="/resumen" element={<Resumen />} />
        <Route path="/mensajes" element={<Mensajes />} />
        <Route path="/informacion" element={<Informacion editable={false} />} />
        <Route path="*" element={<Navigate to="/resumen" replace />} />
      </Routes>
    </PatientLayout>
  );
}

export default App;
