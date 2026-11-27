import { useEffect, useState } from 'react';
import { apiJson, formatDateLocal } from '@calorix/shared';

function Resumen() {
  const [perfil, setPerfil] = useState(null);
  const [plan, setPlan] = useState(null);
  const [citas, setCitas] = useState([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let activo = true;

    async function cargar() {
      const [respPerfil, respPlan, respCitas] = await Promise.allSettled([
        apiJson('/mi/perfil'),
        apiJson('/mi/plan'),
        apiJson('/mi/citas'),
      ]);

      if (!activo) return;

      if (respPerfil.status === 'fulfilled') setPerfil(respPerfil.value);
      else setError(respPerfil.reason.message);

      if (respPlan.status === 'fulfilled') setPlan(respPlan.value);
      if (respCitas.status === 'fulfilled') setCitas(respCitas.value);

      setCargando(false);
    }

    cargar();
    return () => { activo = false; };
  }, []);

  if (cargando) return <section className="paciente-panel">Cargando tu resumen...</section>;

  return (
    <section className="paciente-panel">
      <h1>Resumen</h1>
      <p className="paciente-intro">Información de tu propia cuenta, plan y evaluaciones.</p>

      {error && <p className="paciente-aviso error">{error}</p>}

      {perfil && (
        <dl className="paciente-datos">
          <div><dt>Paciente</dt><dd>{perfil.nombre_completo}</dd></div>
          <div><dt>Expediente</dt><dd>{perfil.codigo_expediente}</dd></div>
          <div><dt>Estatus</dt><dd>{perfil.estatus_paciente}</dd></div>
          <div><dt>Estatura</dt><dd>{perfil.estatura_cm || '—'} cm</dd></div>
        </dl>
      )}

      <h2>Plan vigente</h2>
      {plan ? (
        <>
          <dl className="paciente-datos">
            <div><dt>Fecha</dt><dd>{formatDateLocal(plan.fecha_cita)}</dd></div>
            <div><dt>Peso actual</dt><dd>{plan.peso_actual_kg ?? '—'} kg</dd></div>
            <div><dt>Peso meta</dt><dd>{plan.peso_meta_kg ?? '—'} kg</dd></div>
            <div><dt>Kcal diarias</dt><dd>{plan.kcal_meta_diaria ?? '—'}</dd></div>
            <div><dt>% grasa</dt><dd>{plan.porcentaje_grasa ?? '—'}</dd></div>
            <div><dt>Masa muscular</dt><dd>{plan.masa_muscular_esqueletica_kg ?? '—'} kg</dd></div>
          </dl>
          <p>{plan.diagnostico_nutricional || 'Sin diagnóstico registrado.'}</p>
          <p>{plan.recomendaciones_nutriologa || 'Sin recomendaciones registradas.'}</p>
          <p><a href="/paciente/plan">Ver detalle completo de mi plan</a></p>
        </>
      ) : (
        <p className="paciente-aviso">No tienes un plan vigente asignado.</p>
      )}

      <h2>Evaluaciones recientes</h2>
      {citas.length === 0 ? (
        <p>No tienes evaluaciones registradas.</p>
      ) : (
        <div className="paciente-tabla">
          <table>
            <thead><tr><th>Fecha</th><th>Peso</th><th>IMC</th><th>Recomendaciones</th></tr></thead>
            <tbody>
              {citas.slice(0, 5).map((cita) => (
                <tr key={cita.cita_id}>
                  <td>{formatDateLocal(cita.fecha_cita)}</td>
                  <td>{cita.peso_actual_kg ?? '—'}</td>
                  <td>{cita.imc ?? '—'}</td>
                  <td>{cita.recomendaciones_nutriologa || '—'}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      <p><a href="/paciente/citas">Ver todas mis evaluaciones</a></p>
    </section>
  );
}

export default Resumen;
