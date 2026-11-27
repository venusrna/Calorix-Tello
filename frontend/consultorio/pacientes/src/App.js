import { Routes, Route, Navigate } from 'react-router-dom';
import { Mensajes, Nutritips, Informacion } from '@calorix/shared';
import PatientLayout from './components/PatientLayout';
import Perfil from './pages/Perfil';
import Citas from './pages/Citas';
import Plan from './pages/Plan';
import Resumen from './pages/Resumen';

function App() {
  return (
    <PatientLayout>
      <Routes>
        <Route path="/" element={<Perfil />} />
        <Route path="/resumen" element={<Resumen />} />
        <Route path="/citas" element={<Citas />} />
        <Route path="/plan" element={<Plan />} />
        <Route path="/mensajes" element={<Mensajes />} />
        <Route path="/nutritips" element={<Nutritips />} />
        <Route path="/informacion" element={<Informacion editable={false} />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </PatientLayout>
  );
}

export default App;
