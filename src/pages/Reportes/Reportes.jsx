import { useState, useEffect } from "react";
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from "recharts";
import { apiJson, toNullableNumber } from "../../config/api";
import { formatDateLocal } from "../../config/format";
import "./Reportes.css";

function fechaHoyLocal() {
  const hoy = new Date();
  const mes = String(hoy.getMonth() + 1).padStart(2, "0");
  const dia = String(hoy.getDate()).padStart(2, "0");
  return `${hoy.getFullYear()}-${mes}-${dia}`;
}

function Reportes() {
  // Estados para datos financieros
  const [movimientos, setMovimientos] = useState([]);
  const [resumenMensual, setResumenMensual] = useState([]);
  const [metricasClinicas, setMetricasClinicas] = useState(null);
  const [pacientesRiesgo, setPacientesRiesgo] = useState([]);
  const [pacientesLista, setPacientesLista] = useState([]);

  // Estados de carga
  const [loading, setLoading] = useState(true);
  const [guardando, setGuardando] = useState(false);
  const [showModalPago, setShowModalPago] = useState(false);

  // Formulario para registrar pago/movimiento
  const [formPago, setFormPago] = useState({
    tipo_movimiento: "ingreso",
    monto: "",
    concepto: "Consulta nutricional",
    metodo_pago: "efectivo",
    estatus_pago: "pagado",
    paciente_id: "",
    fecha_movimiento: fechaHoyLocal()
  });

  // Cargar datos financieros y métricas desde el backend
  const cargarDatosFinanzas = async () => {
    setLoading(true);
    try {
      const [dataMovs, dataMensual, dataMetricas, dataPacientes] = await Promise.all([
        apiJson("/finanzas"),
        apiJson("/finanzas/resumen-mensual"),
        apiJson("/finanzas/metricas-clinicas"),
        apiJson("/pacientes")
      ]);

      setMovimientos(Array.isArray(dataMovs) ? dataMovs : []);
      setResumenMensual(Array.isArray(dataMensual) ? dataMensual : []);
      setMetricasClinicas(dataMetricas?.resumen_global || null);
      setPacientesRiesgo(Array.isArray(dataMetricas?.pacientes_riesgo) ? dataMetricas.pacientes_riesgo : []);
      setPacientesLista(Array.isArray(dataPacientes) ? dataPacientes : []);
    } catch (err) {
      console.error("Error al cargar finanzas:", err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    cargarDatosFinanzas();
  }, []);

  // Manejar inputs del formulario de pago
  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormPago(prev => ({ ...prev, [name]: value }));
  };

  // POST /api/finanzas - Registrar nuevo movimiento
  const handleGuardarPago = async (e) => {
    e.preventDefault();
    setGuardando(true);

    const monto = toNullableNumber(formPago.monto);
    if (!monto || monto <= 0 || !formPago.concepto.trim()) {
      alert("Ingresa un monto mayor que 0 y un concepto válido.");
      setGuardando(false);
      return;
    }

    try {
      await apiJson("/finanzas", {
        method: "POST",
        body: JSON.stringify({
          ...formPago,
          monto,
          paciente_id: toNullableNumber(formPago.paciente_id)
        })
      });

      await cargarDatosFinanzas();
      setShowModalPago(false);
      setFormPago({
        tipo_movimiento: "ingreso",
        monto: "",
        concepto: "Consulta nutricional",
        metodo_pago: "efectivo",
        estatus_pago: "pagado",
        paciente_id: "",
        fecha_movimiento: new Date().toISOString().split("T")[0]
      });
      alert("Movimiento financiero registrado exitosamente.");
    } catch (err) {
      alert(`Error: ${err.message}`);
    } finally {
      setGuardando(false);
    }
  };

  // Calcular total del mes actual a partir del resumen mensual
  const mesActual = resumenMensual.length > 0 ? resumenMensual[0] : null;
  const totalMesIngresos = mesActual ? parseFloat(mesActual.total_ingresos || 0) : 0;
  const totalMesBalance = mesActual ? parseFloat(mesActual.balance_neto || 0) : 0;

  // Datos para la gráfica de barras de ingresos
  const datosGraficaIngresos = [...resumenMensual].reverse().map(m => ({
    mes: m.periodo_ym,
    ingresos: toNullableNumber(m.total_ingresos) ?? 0,
    gastos: toNullableNumber(m.total_gastos) ?? 0
  }));

  return (
    <div className="reportes">

      {/* SECCIÓN ADMINISTRACIÓN FINANCIERA */}
      <section className="card reportes-financieros">

        <div className="section-header reportes-header">
          <h2>Administración Financiera</h2>
          <button className="support-btn" onClick={() => setShowModalPago(true)}>
            + Registrar Pago / Movimiento
          </button>
        </div>

        {/* TABLA DE MOVIMIENTOS FINANCIEROS */}
        <table>
          <thead>
            <tr>
              <th>Fecha</th>
              <th>Concepto</th>
              <th>Paciente</th>
              <th>Tipo</th>
              <th>Monto</th>
              <th>Método de Pago</th>
              <th>Estado</th>
            </tr>
          </thead>

          <tbody>
            {loading ? (
              <tr>
                <td colSpan="7" className="empty-state">
                  Cargando movimientos financieros desde el servidor...
                </td>
              </tr>
            ) : movimientos.length === 0 ? (
              <tr>
                <td colSpan="7" className="empty-state">
                  Sin registros financieros disponibles. Haz clic en "Registrar Pago" para añadir uno.
                </td>
              </tr>
            ) : (
              movimientos.map((m) => (
                <tr key={m.movimiento_id}>
                  <td>{formatDateLocal(m.fecha_movimiento)}</td>
                  <td><strong>{m.concepto}</strong></td>
                  <td>{m.paciente || "—"}</td>
                  <td>
                    <span style={{
                      fontWeight: 600,
                      color: m.tipo_movimiento === "ingreso" ? "#2e7d32" : "#c62828"
                    }}>
                      {m.tipo_movimiento === "ingreso" ? "Ingreso (+)" : "Gasto (-)"}
                    </span>
                  </td>
                  <td><strong>${parseFloat(m.monto).toLocaleString("es-MX", { minimumFractionDigits: 2 })}</strong></td>
                  <td>{m.metodo_pago?.toUpperCase() || "—"}</td>
                  <td>
                    <span style={{
                      padding: "4px 8px",
                      borderRadius: "10px",
                      fontSize: "0.8rem",
                      backgroundColor: m.estatus_pago === "pagado" ? "#e8f5e9" : "#fff3e0",
                      color: m.estatus_pago === "pagado" ? "#2e7d32" : "#ef6c00",
                      fontWeight: 600
                    }}>
                      {m.estatus_pago?.toUpperCase() || "—"}
                    </span>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>

        {/* GRID DE GRÁFICAS Y TOTALES */}
        <div className="finance-grid">

          <div className="graph-card">
            <h3>Ingresos y Gastos por Mes</h3>
            <div style={{ width: "100%", height: 230 }}>
              {datosGraficaIngresos.length === 0 ? (
                <p style={{ textAlign: "center", color: "#777", padding: "4rem 0" }}>
                  Sin movimientos financieros registrados.
                </p>
              ) : (
                <ResponsiveContainer width="100%" height="100%">
                  <BarChart data={datosGraficaIngresos} margin={{ top: 10, right: 20, left: 0, bottom: 5 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#e5e7eb" />
                    <XAxis dataKey="mes" tick={{ fontSize: 11 }} />
                    <YAxis tick={{ fontSize: 11 }} />
                    <Tooltip formatter={(value) => [`$${value.toLocaleString()}`, '']} />
                    <Bar dataKey="ingresos" fill="#2d6a4f" name="Ingresos" radius={[4, 4, 0, 0]} />
                    <Bar dataKey="gastos" fill="#ef5350" name="Gastos" radius={[4, 4, 0, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              )}
            </div>
          </div>

          <div className="total-card">
            <h3>Balance del Mes Vigente</h3>
            <div style={{ padding: "20px 10px", textAlign: "center" }}>
              <p style={{ color: "#777", marginBottom: "8px" }}>Ingresos totales</p>
              <h1 style={{ color: "#2e7d32", margin: "0 0 16px 0", fontSize: "2.2rem" }}>
                ${totalMesIngresos.toLocaleString("es-MX", { minimumFractionDigits: 2 })}
              </h1>
              <p style={{ color: "#777", marginBottom: "8px" }}>Balance Neto</p>
              <h2 style={{ color: totalMesBalance >= 0 ? "#1b5e20" : "#c62828", margin: 0 }}>
                ${totalMesBalance.toLocaleString("es-MX", { minimumFractionDigits: 2 })}
              </h2>
            </div>
          </div>

        </div>

      </section>

      {/* SECCIÓN MÉTRICAS CLÍNICAS Y PACIENTES EN RIESGO */}
      <section className="card metricas-clinicas">

        <div className="section-header reportes-header">
          <h2>Métricas Clínicas de Pacientes Activos</h2>
          <button className="support-btn" onClick={() => window.print()}>
            Imprimir / Exportar
          </button>
        </div>

        {metricasClinicas && (
          <div style={{
            display: "grid",
            gridTemplateColumns: "repeat(auto-fit, minmax(180px, 1fr))",
            gap: "16px",
            marginBottom: "16px"
          }}>
            <div style={{ background: "#f1f8e9", padding: "16px", borderRadius: "12px", textAlign: "center" }}>
              <span style={{ fontSize: "0.85rem", color: "#558b2f" }}>Pacientes Activos</span>
              <h2 style={{ color: "#33691e", margin: "6px 0 0 0" }}>{metricasClinicas.pacientes_activos_total || 0}</h2>
            </div>
            <div style={{ background: "#e8f5e9", padding: "16px", borderRadius: "12px", textAlign: "center" }}>
              <span style={{ fontSize: "0.85rem", color: "#2e7d32" }}>Peso Promedio</span>
              <h2 style={{ color: "#1b5e20", margin: "6px 0 0 0" }}>{metricasClinicas.peso_promedio_kg || "—"} kg</h2>
            </div>
            <div style={{ background: "#fff8e1", padding: "16px", borderRadius: "12px", textAlign: "center" }}>
              <span style={{ fontSize: "0.85rem", color: "#f57f17" }}>% Grasa Promedio</span>
              <h2 style={{ color: "#e65100", margin: "6px 0 0 0" }}>{metricasClinicas.grasa_pct_promedio || "—"}%</h2>
            </div>
            <div style={{ background: "#ede7f6", padding: "16px", borderRadius: "12px", textAlign: "center" }}>
              <span style={{ fontSize: "0.85rem", color: "#512da8" }}>Músculo Promedio</span>
              <h2 style={{ color: "#311b92", margin: "6px 0 0 0" }}>{metricasClinicas.musculo_promedio_kg || "—"} kg</h2>
            </div>
            <div style={{ background: "#e0f2f1", padding: "16px", borderRadius: "12px", textAlign: "center" }}>
              <span style={{ fontSize: "0.85rem", color: "#00695c" }}>Meta Calórica Prom.</span>
              <h2 style={{ color: "#004d40", margin: "6px 0 0 0" }}>{metricasClinicas.kcal_meta_promedio || "—"} kcal</h2>
            </div>
          </div>
        )}

        {/* TABLA PACIENTES CON RIESGO */}
        <div className="risk-table">
          <h3>Pacientes que Requieren Atención Prioritaria</h3>
          <table>
            <thead>
              <tr>
                <th>Paciente</th>
                <th>Grasa Visceral</th>
                <th>Músculo Esquelético</th>
                <th>IMC</th>
                <th>% Grasa</th>
              </tr>
            </thead>
            <tbody>
              {pacientesRiesgo.length === 0 ? (
                <tr>
                  <td colSpan="5" className="empty-state">
                    No hay pacientes en valores de riesgo en este momento.
                  </td>
                </tr>
              ) : (
                pacientesRiesgo.map((p, idx) => (
                  <tr key={idx}>
                    <td><strong>{p.paciente}</strong></td>
                    <td>
                      <span style={{ color: p.grasa_visceral >= 10 ? "#c62828" : "#2e7d32", fontWeight: 600 }}>
                        Nivel {p.grasa_visceral}
                      </span>
                    </td>
                    <td>{p.musculo} kg</td>
                    <td>
                      <span style={{ color: p.imc >= 30 ? "#c62828" : "#333", fontWeight: 600 }}>
                        {p.imc}
                      </span>
                    </td>
                    <td>{p.porcentaje_grasa ? `${p.porcentaje_grasa}%` : "—"}</td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>

      </section>

      {/* MODAL REGISTRAR PAGO / MOVIMIENTO */}
      {showModalPago && (
        <div className="modal-overlay" onClick={() => setShowModalPago(false)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <div className="modal-header">
              <h2>Registrar Pago o Movimiento Financiero</h2>
              <button className="modal-close" onClick={() => setShowModalPago(false)}>×</button>
            </div>

            <form onSubmit={handleGuardarPago} className="consulta-form">
              <div className="form-grid">
                
                <div className="form-group">
                  <label>Tipo de Movimiento</label>
                  <select 
                    name="tipo_movimiento" 
                    value={formPago.tipo_movimiento} 
                    onChange={handleInputChange}
                  >
                    <option value="ingreso">Ingreso (+)</option>
                    <option value="gasto">Gasto (-)</option>
                  </select>
                </div>

                <div className="form-group">
                  <label>Monto ($ MXN) *</label>
                  <input 
                    type="number" 
                    name="monto" 
                    step="0.01" 
                    placeholder="Ej. 650.00" 
                    value={formPago.monto} 
                    onChange={handleInputChange} 
                    required 
                  />
                </div>

                <div className="form-group">
                  <label>Concepto ("¿En qué fue?") *</label>
                  <input 
                    type="text" 
                    name="concepto" 
                    placeholder="Ej. Consulta y evaluación nutricional" 
                    value={formPago.concepto} 
                    onChange={handleInputChange} 
                    required 
                  />
                </div>

                <div className="form-group">
                  <label>Paciente Asociado (Opcional)</label>
                  <select 
                    name="paciente_id" 
                    value={formPago.paciente_id} 
                    onChange={handleInputChange}
                  >
                    <option value="">Ninguno / Gasto general</option>
                    {pacientesLista.map(p => (
                      <option key={p.paciente_id} value={p.paciente_id}>
                        {p.nombre_completo} ({p.codigo_expediente})
                      </option>
                    ))}
                  </select>
                </div>

                <div className="form-group">
                  <label>Método de Pago</label>
                  <select 
                    name="metodo_pago" 
                    value={formPago.metodo_pago} 
                    onChange={handleInputChange}
                  >
                    <option value="efectivo">Efectivo</option>
                    <option value="tarjeta">Tarjeta (Débito/Crédito)</option>
                    <option value="transferencia">Transferencia bancaria</option>
                    <option value="otro">Otro</option>
                  </select>
                </div>

                <div className="form-group">
                  <label>Fecha de Movimiento</label>
                  <input 
                    type="date" 
                    name="fecha_movimiento" 
                    value={formPago.fecha_movimiento} 
                    onChange={handleInputChange} 
                  />
                </div>

              </div>

              <div className="modal-actions">
                <button type="button" className="btn outline" onClick={() => setShowModalPago(false)}>
                  Cancelar
                </button>
                <button type="submit" className="btn primary" disabled={guardando}>
                  {guardando ? "Guardando..." : "Guardar Movimiento"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

    </div>
  );
}

export default Reportes;
