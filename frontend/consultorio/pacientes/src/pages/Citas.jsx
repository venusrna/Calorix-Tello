import { useEffect, useState } from 'react';
import { apiJson, formatDateLocal } from '@calorix/shared';

function Citas() {
  const [citas, setCitas] = useState([]);
  const [historial, setHistorial] = useState(null);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let activo = true;
    apiJson('/mi/citas')
      .then((datos) => { if (activo) { setCitas(datos); setCargando(false); } })
      .catch((fallo) => { if (activo) { setError(fallo.message); setCargando(false); } });
    return () => { activo = false; };
  }, []);

  async function verHistorial() {
    try {
      setError('');
      setHistorial(await apiJson('/mi/citas/historial'));
    } catch (fallo) {
      setError(fallo.message);
    }
  }

  if (cargando) return <section className="paciente-panel">Cargando tus evaluaciones...</section>;

  return (
    <section className="paciente-panel">
      <h1>Mis evaluaciones</h1>
      <p className="paciente-intro">Solo se muestran tus propias consultas y mediciones.</p>

      {error && <p className="paciente-aviso error">{error}</p>}

      {citas.length === 0 && !error && <p>Aún no tienes evaluaciones registradas.</p>}

      {citas.length > 0 && (
        <div className="paciente-tabla">
          <table>
            <thead>
              <tr>
                <th>Fecha</th>
                <th>Peso (kg)</th>
                <th>IMC</th>
                <th>% grasa</th>
                <th>Recomendaciones</th>
              </tr>
            </thead>
            <tbody>
              {citas.map((cita) => (
                <tr key={cita.cita_id}>
                  <td>{formatDateLocal(cita.fecha_cita)}</td>
                  <td>{cita.peso_actual_kg ?? '—'}</td>
                  <td>{cita.imc ?? '—'}</td>
                  <td>{cita.porcentaje_grasa ?? '—'}</td>
                  <td>{cita.recomendaciones_nutriologa || '—'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      <button type="button" onClick={verHistorial}>Ver historial de evolución</button>

      {historial && (
        <div className="paciente-tabla">
          <h2>Historial</h2>
          {historial.length === 0 ? (
            <p>No hay historial disponible.</p>
          ) : (
            <table>
              <thead>
                <tr><th>Fecha</th><th>Peso</th><th>IMC</th><th>Grasa visceral</th></tr>
              </thead>
              <tbody>
                {historial.map((punto, indice) => (
                  <tr key={punto.cita_id || indice}>
                    <td>{formatDateLocal(punto.fecha_cita)}</td>
                    <td>{punto.peso_actual_kg ?? '—'}</td>
                    <td>{punto.imc ?? '—'}</td>
                    <td>{punto.grasa_visceral_nivel ?? '—'}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      )}
    </section>
  );
}

export default Citas;
