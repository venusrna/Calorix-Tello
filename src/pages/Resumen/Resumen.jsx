import { useState, useEffect } from "react";
import "./Resumen.css";
import { apiFetch, apiJson, leerRespuesta, toNullableNumber } from "../../config/api";
import { formatDateLocal } from "../../config/format";
import BodyModelViewer from "../../components/BodyModelViewer/BodyModelViewer.jsx";

function Resumen() {
  const [pacientes, setPacientes] = useState([]);
  const [pacienteIdSeleccionado, setPacienteIdSeleccionado] = useState("");
  const [resumen, setResumen] = useState(null);
  const [detallePlan, setDetallePlan] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  // 1. Cargar lista de pacientes al iniciar para el selector
  useEffect(() => {
    const obtenerPacientes = async () => {
      try {
        const data = await apiJson("/pacientes");
        const lista = Array.isArray(data) ? data : [];
        setPacientes(lista);
        if (lista.length > 0) {
          setPacienteIdSeleccionado(lista[0].paciente_id);
        } else {
          setLoading(false);
        }
      } catch (err) {
        console.error("Error al cargar lista de pacientes:", err.message);
        setError(err.message);
        setLoading(false);
      }
    };

    obtenerPacientes();
  }, []);

  // 2. Cargar el resumen del plan vigente cada vez que cambie el paciente seleccionado
  useEffect(() => {
    if (!pacienteIdSeleccionado) return;

    const cargarResumenPlan = async () => {
      setLoading(true);
      setError(null);
      setResumen(null);
      setDetallePlan(null);
      try {
        const res = await apiFetch(`/planes/resumen/${pacienteIdSeleccionado}`);
        if (res.status === 404) {
          setError("Este paciente no cuenta con un plan nutricional vigente registrado aún.");
          return;
        }
        const data = await leerRespuesta(res);
        setResumen(data);
        if (data.plan_id) {
          apiJson(`/planes/${data.plan_id}`)
            .then(setDetallePlan)
            .catch((err) => console.error("Error al cargar menús del plan:", err.message));
        }
      } catch (err) {
        console.error("Error al cargar resumen:", err.message);
        setError(err.message);
      } finally {
        setLoading(false);
      }
    };

    cargarResumenPlan();
  }, [pacienteIdSeleccionado]);

  const handleExportPDF = () => {
    window.print();
  };

  return (
    <div className="resumen">

      {/* SELECTOR DE PACIENTE */}
      <div style={{
        display: "flex",
        justifyContent: "space-between",
        alignItems: "center",
        flexWrap: "wrap",
        gap: "1rem",
        marginBottom: "1.5rem",
        background: "white",
        padding: "1rem 1.5rem",
        borderRadius: "14px",
        boxShadow: "0 2px 10px rgba(0,0,0,0.05)"
      }}>
        <div style={{ display: "flex", alignItems: "center", gap: "10px" }}>
          <label style={{ fontWeight: 600, color: "#2d6a4f" }}>Seleccionar Paciente:</label>
          <select 
            value={pacienteIdSeleccionado} 
            onChange={(e) => setPacienteIdSeleccionado(e.target.value)}
            style={{
              padding: "8px 14px",
              borderRadius: "10px",
              border: "1px solid #ccc",
              outline: "none",
              fontSize: "0.95rem"
            }}
          >
            {pacientes.length === 0 ? (
              <option value="">No hay pacientes registrados</option>
            ) : (
              pacientes.map(p => (
                <option key={p.paciente_id} value={p.paciente_id}>
                  {p.nombre_completo} ({p.codigo_expediente})
                </option>
              ))
            )}
          </select>
        </div>

        {resumen && (
          <span style={{ fontSize: "0.9rem", color: "#666" }}>
            Cita #{resumen.numero_cita} del {formatDateLocal(resumen.fecha_cita)} | Plan: <strong>{resumen.tipo_plan}</strong>
          </span>
        )}
      </div>

      {loading ? (
        <div className="card" style={{ textAlign: "center", padding: "3rem" }}>
          <p style={{ color: "#2d6a4f", fontSize: "1.2rem", fontWeight: 600 }}>Cargando resumen nutricional desde la base de datos...</p>
        </div>
      ) : error ? (
        <div className="card" style={{ textAlign: "center", padding: "2.5rem" }}>
          <p style={{ color: "#d32f2f", fontSize: "1.1rem" }}>{error}</p>
          <p style={{ color: "#777", fontSize: "0.9rem" }}>Puedes registrar una consulta y plan desde la sección Principal o Pacientes.</p>
        </div>
      ) : resumen ? (
        <>
          {/* TARJETAS DE MÉTRICAS RÁPIDAS */}
          <section className="stats-grid">

            <div className="card stat-card">
              <h3>Peso Actual</h3>
              <span className="number">{resumen.peso_actual_kg} kg</span>
              <p>Meta: {resumen.peso_meta_kg ? `${resumen.peso_meta_kg} kg` : "Por definir"}</p>
            </div>

            <div className="card stat-card">
              <h3>Gasto Energético / TMB</h3>
              <span className="number">{resumen.tasa_metabolica_basal_kcal || "--"}</span>
              <p>GET: {resumen.gasto_energetico_total_kcal ? `${resumen.gasto_energetico_total_kcal} kcal` : "Calculado en cita"}</p>
            </div>

            <div className="card stat-card">
              <h3>% Grasa Corporal</h3>
              <span className="number">{resumen.porcentaje_grasa ? `${resumen.porcentaje_grasa}%` : "--"}</span>
              <p>Masa Grasa: {resumen.masa_grasa_kg ? `${resumen.masa_grasa_kg} kg` : "--"}</p>
            </div>

            <div className="card stat-card">
              <h3>Masa Muscular</h3>
              <span className="number">{resumen.masa_muscular_esqueletica_kg ? `${resumen.masa_muscular_esqueletica_kg} kg` : "--"}</span>
              <p>Músculo esquelético</p>
            </div>

            <div className="card stat-card">
              <h3>Meta Calórica Diaria</h3>
              <span className="number">{(toNullableNumber(resumen.kcal_meta_diaria) ?? 0).toFixed(0)} kcal</span>
              <p>Plan vigente activo</p>
            </div>

          </section>

          <section className="dashboard-grid">

            {/* MODELO 3D */}
            <div className="card modelo-card">
              <div className="section-header">
                <h2>Visualización de Composición Corporal</h2>
              </div>

              <div className="model-placeholder">
                <BodyModelViewer />

                <div className="model-info">
                  <div className="info-chip">
                    Grasa: {resumen.masa_grasa_kg ? `${resumen.masa_grasa_kg} kg (${resumen.porcentaje_grasa}%)` : "—"}
                  </div>
                  <div className="info-chip">
                    Músculo: {resumen.masa_muscular_esqueletica_kg ? `${resumen.masa_muscular_esqueletica_kg} kg` : "—"}
                  </div>
                  <div className="info-chip">
                    Enfoque: {resumen.tipo_plan}
                  </div>
                </div>
              </div>
            </div>

            {/* TABLA DE EQUIVALENTES SMAE VIGENTES */}
            <div className="card equivalentes-card">
              <h2>Equivalentes Diarios del Plan Vigente (SMAE)</h2>

              <div className="table-container">
                <table>
                  <thead>
                    <tr>
                      <th>Grupo de Alimento</th>
                      <th>Subgrupo</th>
                      <th>Raciones/Día</th>
                      <th>Kcal Calculadas</th>
                      <th>Proteínas (g)</th>
                      <th>Lípidos (g)</th>
                      <th>Hidratos C. (g)</th>
                    </tr>
                  </thead>

                  <tbody>
                    {resumen.equivalencias_smae && resumen.equivalencias_smae.length > 0 ? (
                      resumen.equivalencias_smae.map((eq, idx) => (
                        <tr key={idx}>
                          <td><strong>{eq.nombre_grupo}</strong> ({eq.codigo_grupo})</td>
                          <td>{eq.subgrupo || "General"}</td>
                          <td><strong style={{ color: "#2d6a4f", fontSize: "1.05rem" }}>{eq.equivalentes_diarios}</strong></td>
                          <td>{eq.kcal_calculadas} kcal</td>
                          <td>{eq.proteina_calculada_g} g</td>
                          <td>{eq.lipidos_calculados_g} g</td>
                          <td>{eq.hc_calculados_g} g</td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan="7" style={{ textAlign: "center", color: "#777" }}>
                          No hay equivalencias registradas para este plan.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>

            {/* RECOMENDACIONES DE LA NUTRIÓLOGA */}
            <div className="card recomendaciones-card">
              <h2>Diagnóstico y Recomendaciones de la Nutrióloga</h2>
              <textarea
                value={
                  resumen.recomendaciones_nutriologa 
                    ? `Diagnóstico:\n${resumen.diagnostico_nutricional || "No especificado"}\n\nRecomendaciones:\n${resumen.recomendaciones_nutriologa}`
                    : (resumen.diagnostico_nutricional || "Sin notas registradas.")
                }
                readOnly
              />
            </div>

            {/* MENÚS SUGERIDOS */}
            <div className="card menus-card">
              <div className="section-header">
                <h2>Menús Sugeridos y Tiempos de Comida</h2>
                <div className="export-actions">
                  <button onClick={handleExportPDF}>
                    Imprimir / Exportar PDF
                  </button>
                </div>
              </div>

              {Array.isArray(detallePlan?.menus) && detallePlan.menus.length > 0 ? (
                <div className="menus-grid">
                  {detallePlan.menus.map((menu) => (
                    <div className="menu-box" key={menu.menu_opcion_id}>
                      <h3>{menu.nombre_opcion || "Opción de menú"}</h3>
                      <ul>
                        {(menu.alimentos || []).length > 0
                          ? menu.alimentos.map((alimento) => (
                              <li key={alimento.menu_tiempo_alimento_id}>
                                {alimento.nombre_alimento} ({alimento.unidad_medida || "ración"})
                              </li>
                            ))
                          : <li>Sin alimentos registrados en esta opción.</li>}
                      </ul>
                    </div>
                  ))}
                </div>
              ) : (
                <p style={{ color: "#777", textAlign: "center", padding: "1.5rem 0" }}>
                  No hay menús registrados para el plan vigente de este paciente.
                </p>
              )}
            </div>

          </section>
        </>
      ) : null}

    </div>
  );
}

export default Resumen;
