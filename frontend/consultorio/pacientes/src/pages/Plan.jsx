import { useEffect, useState } from 'react';
import { apiJson, formatDateLocal } from '@calorix/shared';

function Plan() {
  const [plan, setPlan] = useState(null);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let activo = true;
    apiJson('/mi/plan')
      .then((datos) => { if (activo) { setPlan(datos); setCargando(false); } })
      .catch((fallo) => { if (activo) { setError(fallo.message); setCargando(false); } });
    return () => { activo = false; };
  }, []);

  if (cargando) return <section className="paciente-panel">Cargando tu plan...</section>;

  return (
    <section className="paciente-panel">
      <h1>Mi plan nutricional</h1>

      {error && <p className="paciente-aviso">{error}</p>}

      {plan && (
        <>
          <p className="paciente-intro">
            Plan vigente del {formatDateLocal(plan.fecha_cita)} · {plan.tipo_plan}
          </p>

          <dl className="paciente-datos">
            <div><dt>Kcal diarias</dt><dd>{plan.kcal_meta_diaria ?? '—'}</dd></div>
            <div><dt>Peso actual</dt><dd>{plan.peso_actual_kg ?? '—'} kg</dd></div>
            <div><dt>Peso meta</dt><dd>{plan.peso_meta_kg ?? '—'} kg</dd></div>
            <div><dt>Proteína</dt><dd>{plan.proteina_calculada_g ?? '—'} g</dd></div>
          </dl>

          <h2>Diagnóstico y recomendaciones</h2>
          <p>{plan.diagnostico_nutricional || 'Sin diagnóstico registrado.'}</p>
          <p>{plan.recomendaciones_nutriologa || 'Sin recomendaciones registradas.'}</p>

          {Array.isArray(plan.equivalencias_smae) && plan.equivalencias_smae.length > 0 && (
            <div className="paciente-tabla">
              <h2>Equivalencias diarias</h2>
              <table>
                <thead>
                  <tr><th>Grupo</th><th>Equivalentes</th><th>Kcal</th><th>Proteína</th></tr>
                </thead>
                <tbody>
                  {plan.equivalencias_smae.map((equivalencia, indice) => (
                    <tr key={equivalencia.smae_grupo_id || indice}>
                      <td>{equivalencia.nombre_grupo}</td>
                      <td>{equivalencia.equivalentes_diarios ?? '—'}</td>
                      <td>{equivalencia.kcal_calculadas ?? '—'}</td>
                      <td>{equivalencia.proteina_calculada_g ?? '—'}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </>
      )}
    </section>
  );
}

export default Plan;
