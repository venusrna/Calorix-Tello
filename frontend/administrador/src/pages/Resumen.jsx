import { useEffect, useState } from 'react';
import { apiJson } from '@calorix/shared';

function Resumen() {
  const [datos, setDatos] = useState(null);
  const [error, setError] = useState('');

  useEffect(() => {
    let activo = true;
    apiJson('/admin/resumen')
      .then((respuesta) => { if (activo) setDatos(respuesta); })
      .catch((fallo) => { if (activo) setError(fallo.message); });
    return () => { activo = false; };
  }, []);

  return (
    <section className="admin-panel">
      <h1>Resumen del consultorio</h1>
      <p className="admin-intro">Indicadores generales de la base de datos compartida.</p>

      {error && <p className="admin-aviso error">{error}</p>}

      {datos && (
        <div className="admin-tarjetas">
          <div className="admin-tarjeta">
            <span>Cuentas</span>
            <strong>{datos.usuarios.total}</strong>
          </div>
          <div className="admin-tarjeta">
            <span>Nutriólogas</span>
            <strong>{datos.usuarios.por_rol.nutriologa || 0}</strong>
          </div>
          <div className="admin-tarjeta">
            <span>Pacientes activos</span>
            <strong>{datos.pacientes_activos}</strong>
          </div>
          <div className="admin-tarjeta">
            <span>Citas vigentes</span>
            <strong>{datos.citas_vigentes}</strong>
          </div>
        </div>
      )}
    </section>
  );
}

export default Resumen;
