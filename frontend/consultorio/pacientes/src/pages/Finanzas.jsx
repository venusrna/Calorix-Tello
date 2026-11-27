import { useEffect, useState } from 'react';
import { apiJson, formatDateLocal } from '@calorix/shared';

function Finanzas() {
  const [movimientos, setMovimientos] = useState([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let activo = true;
    apiJson('/mi/finanzas')
      .then((datos) => { if (activo) { setMovimientos(datos); setCargando(false); } })
      .catch((fallo) => { if (activo) { setError(fallo.message); setCargando(false); } });
    return () => { activo = false; };
  }, []);

  if (cargando) return <section className="paciente-panel">Cargando tus movimientos...</section>;

  return (
    <section className="paciente-panel">
      <h1>Mis movimientos</h1>
      <p className="paciente-intro">Información financiera asociada únicamente a tu expediente.</p>

      {error && <p className="paciente-aviso error">{error}</p>}

      {movimientos.length === 0 && !error && <p>No tienes movimientos registrados.</p>}

      {movimientos.length > 0 && (
        <div className="paciente-tabla">
          <table>
            <thead>
              <tr><th>Fecha</th><th>Concepto</th><th>Tipo</th><th>Monto</th><th>Estatus</th></tr>
            </thead>
            <tbody>
              {movimientos.map((movimiento) => (
                <tr key={movimiento.movimiento_id}>
                  <td>{formatDateLocal(movimiento.fecha_movimiento)}</td>
                  <td>{movimiento.concepto}</td>
                  <td>{movimiento.tipo_movimiento}</td>
                  <td>{movimiento.monto}</td>
                  <td>{movimiento.estatus_pago}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}

export default Finanzas;
