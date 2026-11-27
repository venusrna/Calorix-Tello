import { useState, useEffect } from "react";
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from "recharts";
import { apiJson, toNullableNumber } from "../../config/api";
import { formatDateLocal } from "../../config/format";
import "./Pacientes.css";

function Pacientes() {
  // Lista de pacientes y estados de carga
  const [pacientes, setPacientes] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [guardando, setGuardando] = useState(false);

  // Filtros de búsqueda
  const [busqueda, setBusqueda] = useState("");
  const [filtroEstatus, setFiltroEstatus] = useState("");

  // Modales
  const [showNuevaConsulta, setShowNuevaConsulta] = useState(false);
  const [showExpediente, setShowExpediente] = useState(false);
  const [loadingExpediente, setLoadingExpediente] = useState(false);

  // Expediente y citas del paciente seleccionado
  const [pacienteSeleccionado, setPacienteSeleccionado] = useState(null);
  const [expedienteData, setExpedienteData] = useState(null);
  const [historialCitas, setHistorialCitas] = useState([]);
  const [consultaSeleccionada, setConsultaSeleccionada] = useState(null);

  // Formulario de nuevo paciente
  const [formData, setFormData] = useState({
    nombre_completo: "",
    telefono: "",
    correo: "",
    fecha_nacimiento: "",
    sexo_biologico: "F",
    estatura_cm: "",
    estatus_paciente: "activo"
  });

  // Cargar lista de pacientes desde el backend
  const cargarPacientes = async (filtroTexto = "", estatus = "") => {
    setLoading(true);
    setError(null);
    try {
      let url = "/pacientes";
      const params = new URLSearchParams();
      if (filtroTexto) params.append("buscar", filtroTexto);
      if (estatus) params.append("estatus", estatus);
      if (params.toString()) url += `?${params.toString()}`;

      const data = await apiJson(url);
      setPacientes(Array.isArray(data) ? data : []);
    } catch (err) {
      console.error("Error al cargar pacientes:", err);
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    cargarPacientes();
  }, []);

  // Manejador del buscador
  const handleBuscar = (e) => {
    e.preventDefault();
    cargarPacientes(busqueda, filtroEstatus);
  };

  // Manejador de cambios en inputs del formulario
  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({ ...prev, [name]: value }));
  };

  // Abrir y cerrar modal de nuevo paciente
  const handleNuevaConsulta = () => {
    setFormData({
      nombre_completo: "",
      telefono: "",
      correo: "",
      fecha_nacimiento: "",
      sexo_biologico: "F",
      estatura_cm: "",
      estatus_paciente: "activo"
    });
    setShowNuevaConsulta(true);
  };

  const handleCerrarConsulta = () => {
    setShowNuevaConsulta(false);
  };

  // POST: Registrar nuevo paciente en la API
  const handleGuardarPaciente = async (e) => {
    e.preventDefault();
    setGuardando(true);

    const estatura = toNullableNumber(formData.estatura_cm);
    if (!formData.nombre_completo.trim() || !formData.fecha_nacimiento || !estatura || estatura <= 0) {
      alert("Completa nombre, fecha de nacimiento y una estatura mayor que 0.");
      setGuardando(false);
      return;
    }

    try {
      const data = await apiJson("/pacientes", {
        method: "POST",
        body: JSON.stringify({
          ...formData,
          estatura_cm: estatura
        })
      });

      // Recargar lista y cerrar modal
      await cargarPacientes();
      setShowNuevaConsulta(false);
      alert(`Paciente registrado exitosamente (Expediente: ${data.codigo_expediente})`);
    } catch (err) {
      alert(`Error: ${err.message}`);
    } finally {
      setGuardando(false);
    }
  };

  // Abrir y cargar expediente del paciente
  const handleVerExpediente = async (paciente) => {
    setPacienteSeleccionado(paciente);
    setShowExpediente(true);
    setLoadingExpediente(true);

    try {
      const [dataExp, dataCitas] = await Promise.all([
        apiJson(`/pacientes/${paciente.paciente_id}`),
        apiJson(`/citas/historial/${paciente.paciente_id}`)
      ]);

      const citas = Array.isArray(dataCitas) ? dataCitas : [];
      setExpedienteData(dataExp);
      setHistorialCitas(citas);

      setConsultaSeleccionada(citas.length > 0 ? citas[citas.length - 1] : null);
    } catch (err) {
      console.error("Error al obtener detalle del expediente:", err);
    } finally {
      setLoadingExpediente(false);
    }
  };

  const handleCerrarExpediente = () => {
    setShowExpediente(false);
    setExpedienteData(null);
    setPacienteSeleccionado(null);
    setConsultaSeleccionada(null);
  };

  // Datos reales de evolución de peso: sin series de ejemplo
  const datosGrafica = historialCitas.map(c => ({
    fecha: formatDateLocal(c.fecha_cita, false),
    peso: toNullableNumber(c.peso_actual_kg)
  })).filter(p => p.peso !== null);

  return (
    <div className="pacientes">

      {/* SECCIÓN LISTA DE PACIENTES */}
      <section className="card pacientes-table-card">

        <div className="section-header filters-header">
          <h2>Lista de Pacientes</h2>
          <button className="support-btn" onClick={handleNuevaConsulta}>
            + Registrar Paciente
          </button>
        </div>

        {/* BARRA DE FILTROS Y BÚSQUEDA */}
        <form onSubmit={handleBuscar} className="filters-grid">
          <input
            type="text"
            placeholder="Buscar por Nombre, Teléfono o Expediente"
            value={busqueda}
            onChange={(e) => setBusqueda(e.target.value)}
          />

          <select 
            value={filtroEstatus} 
            onChange={(e) => {
              setFiltroEstatus(e.target.value);
              cargarPacientes(busqueda, e.target.value);
            }}
          >
            <option value="">Todos los estatus</option>
            <option value="activo">Activos</option>
            <option value="inactivo">Inactivos</option>
            <option value="alta">Alta</option>
            <option value="pausa">En pausa</option>
          </select>

          <div className="filter-actions">
            <button type="submit">Buscar</button>
            <button 
              type="button" 
              onClick={() => {
                setBusqueda("");
                setFiltroEstatus("");
                cargarPacientes("", "");
              }}
            >
              Limpiar
            </button>
          </div>
        </form>

        {/* TABLA DE PACIENTES */}
        <table>
          <thead>
            <tr>
              <th>Expediente</th>
              <th>Nombre Completo</th>
              <th>Edad</th>
              <th>Teléfono</th>
              <th>Estado</th>
              <th>Acción</th>
            </tr>
          </thead>

          <tbody>
            {loading ? (
              <tr>
                <td colSpan="6" className="empty-state">
                  Cargando pacientes desde el servidor...
                </td>
              </tr>
            ) : error ? (
              <tr>
                <td colSpan="6" className="empty-state" style={{ color: "#d32f2f" }}>
                  Error al cargar datos: {error}
                </td>
              </tr>
            ) : pacientes.length === 0 ? (
              <tr>
                <td colSpan="6" className="empty-state">
                  No hay pacientes registrados. Presiona "+ Registrar Paciente" para agregar uno.
                </td>
              </tr>
            ) : (
              pacientes.map((p) => (
                <tr key={p.paciente_id}>
                  <td><strong>{p.codigo_expediente || `EXP-${p.paciente_id}`}</strong></td>
                  <td>{p.nombre_completo}</td>
                  <td>{p.edad ? `${p.edad} años` : "—"}</td>
                  <td>{p.telefono || "—"}</td>
                  <td>
                    <span style={{
                      padding: "4px 10px",
                      borderRadius: "12px",
                      fontSize: "0.85rem",
                      fontWeight: 600,
                      backgroundColor: p.estatus_paciente === "activo" ? "#e8f5e9" : "#fff3e0",
                      color: p.estatus_paciente === "activo" ? "#2e7d32" : "#e65100"
                    }}>
                      {p.estatus_paciente?.toUpperCase() || "—"}
                    </span>
                  </td>
                  <td>
                    <button
                      className="table-btn"
                      onClick={() => handleVerExpediente(p)}
                    >
                      Ver Expediente
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>

      </section>

      {/* SECCIÓN PREVIA DEL EXPEDIENTE */}
      <div className="card expediente-placeholder">
        <h2>Expediente del Paciente</h2>
        <div className="empty-content">
          {pacienteSeleccionado ? (
            <div>
              <strong>Paciente seleccionado:</strong> {pacienteSeleccionado.nombre_completo} ({pacienteSeleccionado.codigo_expediente}) | Estatura: {pacienteSeleccionado.estatura_cm} cm | Sexo: {pacienteSeleccionado.sexo_biologico}
            </div>
          ) : (
            "Selecciona un paciente desde la lista y presiona 'Ver Expediente' para visualizar sus datos generales, antecedentes e historial clínico."
          )}
        </div>
      </div>

      {/* DASHBOARD CON MÉTRICAS Y GRÁFICA */}
      <section className="dashboard-grid">

        <div className="card historial-card">
          <h2>Historial de Consultas Recientes</h2>
          <table>
            <thead>
              <tr>
                <th>Fecha</th>
                <th>Peso (kg)</th>
                <th>% Grasa</th>
                <th>Músculo (kg)</th>
                <th>Enfoque</th>
              </tr>
            </thead>
            <tbody>
              {historialCitas.length === 0 ? (
                <tr>
                  <td colSpan="5" className="empty-state">
                    {pacienteSeleccionado ? "Este paciente no tiene consultas registradas aún." : "Selecciona un paciente para ver su historial."}
                  </td>
                </tr>
              ) : (
                historialCitas.map(c => (
                  <tr key={c.cita_id}>
                    <td>{formatDateLocal(c.fecha_cita)}</td>
                    <td>{c.peso_actual_kg} kg</td>
                    <td>{c.porcentaje_grasa ? `${c.porcentaje_grasa}%` : "—"}</td>
                    <td>{c.masa_muscular_esqueletica_kg ? `${c.masa_muscular_esqueletica_kg} kg` : "—"}</td>
                    <td>{c.enfoque_sugerido_sistema}</td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

        <div className="card metricas-card">
          <h2>Evolución Antropométrica</h2>
          <div className="chart-container">
            <h4 className="chart-title">
              {pacienteSeleccionado ? `Progreso de Peso - ${pacienteSeleccionado.nombre_completo}` : "Evolución de Peso (Ejemplo General)"}
            </h4>
            {datosGrafica.length === 0 ? (
              <p style={{ textAlign: "center", color: "#777", padding: "3rem 0" }}>
                Sin evaluaciones registradas para este paciente.
              </p>
            ) : (
              <ResponsiveContainer width="100%" height={220}>
                <LineChart data={datosGrafica} margin={{ top: 5, right: 20, left: 10, bottom: 5 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#e5e7eb" />
                  <XAxis dataKey="fecha" tick={{ fontSize: 11, fill: '#6b7280' }} />
                  <YAxis domain={['dataMin - 2', 'dataMax + 2']} tick={{ fontSize: 11, fill: '#6b7280' }} />
                  <Tooltip formatter={(value) => [`${value} kg`, 'Peso']} />
                  <Line
                    type="monotone"
                    dataKey="peso"
                    stroke="#2d6a4f"
                    strokeWidth={2.5}
                    dot={{ fill: '#2d6a4f', strokeWidth: 2, r: 4 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            )}
          </div>
        </div>

      </section>

      {/* MODAL REGISTRAR NUEVO PACIENTE */}
      {showNuevaConsulta && (
        <div className="modal-overlay" onClick={handleCerrarConsulta}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            
            <div className="modal-header">
              <h2>Registrar Nuevo Paciente</h2>
              <button className="modal-close" onClick={handleCerrarConsulta}>×</button>
            </div>

            <form onSubmit={handleGuardarPaciente} className="consulta-form">
              <div className="form-grid">
                
                <div className="form-group">
                  <label>Nombre completo *</label>
                  <input 
                    type="text" 
                    name="nombre_completo"
                    placeholder="Ej. María Elena Rodríguez" 
                    value={formData.nombre_completo}
                    onChange={handleInputChange}
                    required 
                  />
                </div>

                <div className="form-group">
                  <label>Fecha de nacimiento *</label>
                  <input 
                    type="date" 
                    name="fecha_nacimiento"
                    value={formData.fecha_nacimiento}
                    onChange={handleInputChange}
                    required 
                  />
                </div>

                <div className="form-group">
                  <label>Sexo biológico *</label>
                  <select 
                    name="sexo_biologico" 
                    value={formData.sexo_biologico}
                    onChange={handleInputChange}
                    required
                  >
                    <option value="F">Femenino (F)</option>
                    <option value="M">Masculino (M)</option>
                  </select>
                </div>

                <div className="form-group">
                  <label>Estatura (cm) *</label>
                  <input 
                    type="number" 
                    name="estatura_cm"
                    step="0.5" 
                    placeholder="Ej. 165" 
                    value={formData.estatura_cm}
                    onChange={handleInputChange}
                    required 
                  />
                </div>

                <div className="form-group">
                  <label>Número de teléfono</label>
                  <input 
                    type="tel" 
                    name="telefono"
                    placeholder="Ej. 55 1234 5678" 
                    value={formData.telefono}
                    onChange={handleInputChange}
                  />
                </div>

                <div className="form-group">
                  <label>Correo electrónico</label>
                  <input 
                    type="email" 
                    name="correo"
                    placeholder="paciente@correo.com" 
                    value={formData.correo}
                    onChange={handleInputChange}
                  />
                </div>

              </div>

              <div className="modal-actions">
                <button type="button" className="btn outline" onClick={handleCerrarConsulta}>
                  Cancelar
                </button>
                <button type="submit" className="btn primary" disabled={guardando}>
                  {guardando ? "Guardando..." : "Guardar Paciente"}
                </button>
              </div>
            </form>

          </div>
        </div>
      )}

      {/* MODAL EXPEDIENTE CLÍNICO COMPLETO */}
      {showExpediente && (
        <div className="modal-overlay" onClick={handleCerrarExpediente}>
          <div className="modal-content expediente-modal" onClick={(e) => e.stopPropagation()}>
            
            <div className="modal-header">
              <h2>Expediente Clínico — {expedienteData ? expedienteData.nombre_completo : "Cargando..."}</h2>
              <button className="modal-close" onClick={handleCerrarExpediente}>×</button>
            </div>

            {loadingExpediente ? (
              <div style={{ padding: "40px", textAlign: "center" }}>Cargando expediente del paciente...</div>
            ) : expedienteData ? (
              <div className="expediente-body">

                {/* INFORMACIÓN GENERAL */}
                <div className="expediente-section">
                  <h3>Información General</h3>
                  <div className="info-grid">
                    <div className="info-item"><label>Expediente</label><span>{expedienteData.codigo_expediente}</span></div>
                    <div className="info-item"><label>Edad</label><span>{expedienteData.edad} años</span></div>
                    <div className="info-item"><label>Sexo biológico</label><span>{expedienteData.sexo_biologico === 'M' ? 'Masculino' : 'Femenino'}</span></div>
                    <div className="info-item"><label>Estatura</label><span>{expedienteData.estatura_cm} cm</span></div>
                    <div className="info-item"><label>Teléfono</label><span>{expedienteData.telefono || 'No registrado'}</span></div>
                    <div className="info-item"><label>Correo</label><span>{expedienteData.correo || 'No registrado'}</span></div>
                    <div className="info-item"><label>Estatus</label><span>{expedienteData.estatus_paciente}</span></div>
                  </div>
                </div>

                {/* ANTECEDENTES Y PATOLOGÍAS */}
                <div className="expediente-section">
                  <h3>Diagnósticos y Antecedentes Patológicos</h3>
                  {expedienteData.enfermedades && expedienteData.enfermedades.length > 0 ? (
                    <ul>
                      {expedienteData.enfermedades.map((enf, idx) => (
                        <li key={idx}><strong>{enf.nombre_enfermedad || enf.nombre_libre}</strong> ({enf.tipo} - {enf.severidad})</li>
                      ))}
                    </ul>
                  ) : (
                    <p style={{ color: "#777" }}>Sin patologías registradas en el expediente.</p>
                  )}
                </div>

                {/* CONSULTAS PREVIAS */}
                <div className="expediente-section">
                  <h3>Historial de Evaluaciones InBody / ACCUNIQ ({historialCitas.length})</h3>
                  {historialCitas.length > 0 ? (
                    <div className="consultas-fechas">
                      {historialCitas.map(c => (
                        <button 
                          key={c.cita_id}
                          className={`fecha-btn ${consultaSeleccionada?.cita_id === c.cita_id ? 'active' : ''}`}
                          onClick={() => setConsultaSeleccionada(c)}
                        >
                          Cita #{c.numero_cita} - {formatDateLocal(c.fecha_cita)}
                        </button>
                      ))}
                    </div>
                  ) : (
                    <p style={{ color: "#777" }}>No hay consultas previas registradas.</p>
                  )}
                </div>

                {/* DETALLE DE LA CONSULTA SELECCIONADA */}
                {consultaSeleccionada && (
                  <div className="expediente-section consulta-detalle">
                    <h3>Detalle de Evaluación: Cita #{consultaSeleccionada.numero_cita} ({formatDateLocal(consultaSeleccionada.fecha_cita)})</h3>
                    <div className="detalle-grid">
                      <div className="detalle-card">
                        <h4>Composición Corporal</h4>
                        <div className="info-item"><label>Peso actual</label><span>{consultaSeleccionada.peso_actual_kg} kg</span></div>
                        <div className="info-item"><label>% Grasa corporal</label><span>{consultaSeleccionada.porcentaje_grasa || '—'}%</span></div>
                        <div className="info-item"><label>Masa muscular</label><span>{consultaSeleccionada.masa_muscular_esqueletica_kg || '—'} kg</span></div>
                        <div className="info-item"><label>Grasa visceral</label><span>Nivel {consultaSeleccionada.grasa_visceral_nivel || '—'}</span></div>
                      </div>

                      <div className="detalle-card">
                        <h4>Progreso vs. Cita Anterior</h4>
                        <div className="info-item"><label>Cambio de peso</label><span>{consultaSeleccionada.delta_peso_vs_cita_anterior_kg ?? '0.00'} kg</span></div>
                        <div className="info-item"><label>Cambio de grasa</label><span>{consultaSeleccionada.delta_grasa_vs_cita_anterior_kg ?? '0.00'} kg</span></div>
                        <div className="info-item"><label>Cambio de músculo</label><span>{consultaSeleccionada.delta_musculo_vs_cita_anterior_kg ?? '0.00'} kg</span></div>
                      </div>

                      <div className="detalle-card">
                        <h4>Diagnóstico y Enfoque</h4>
                        <div className="info-item"><label>Enfoque sugerido</label><span>{consultaSeleccionada.enfoque_sugerido_sistema}</span></div>
                        <div className="info-item"><label>Recomendaciones</label><span>{consultaSeleccionada.recomendaciones_nutriologa || 'Sin notas'}</span></div>
                      </div>
                    </div>
                  </div>
                )}

              </div>
            ) : null}

            <div className="modal-actions">
              <button type="button" className="btn outline" onClick={handleCerrarExpediente}>
                Cerrar Expediente
              </button>
            </div>

          </div>
        </div>
      )}

    </div>
  );
}

export default Pacientes;
