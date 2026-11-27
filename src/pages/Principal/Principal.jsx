import { useState, useEffect } from "react";
import {
  apiJson,
  toNullableNumber,
} from "../../config/api";
import { formatDateLocal } from "../../config/format";
import "./Principal.css";

const MEDICIONES_VACIAS = {
  peso: "",
  imc: "",
  grasa: "",
  musculo: "",
  agua: "",
  metabolismo: "",
  visceral: "",
  glucosa: "",
  presion_sistolica: "",
  presion_diastolica: ""
};

const SMAE_VACIO = {
  verduras: 0,
  frutas: 0,
  cereales: 0,
  leguminosas: 0,
  aoa: 0,
  leche: 0,
  aceites: 0
};

const TIEMPOS_COMIDA = [
  { nombre: "Desayuno", orden: 1, horario: "08:30:00", peso: 0.3 },
  { nombre: "Colación matutina", orden: 2, horario: "11:30:00", peso: 0.1 },
  { nombre: "Comida", orden: 3, horario: "14:30:00", peso: 0.4 },
  { nombre: "Cena", orden: 4, horario: "20:30:00", peso: 0.2 }
];

function construirEquivalentes(smae, grupos) {
  const claves = [
    ["verduras", ["verdura", "hortaliza"]],
    ["frutas", ["fruta"]],
    ["cereales", ["cereal", "grano"]],
    ["leguminosas", ["leguminosa", "frijol"]],
    ["aoa", ["aoa", "origen animal", "animal"]],
    ["leche", ["leche", "lácteo", "lacteo"]],
    ["aceites", ["aceite", "grasa"]]
  ];

  return claves.reduce((resultado, [campo, terminos]) => {
    const grupo = grupos.find((g) => {
      const nombre = String(g.nombre_grupo || "").toLowerCase();
      const codigo = String(g.codigo_grupo || "").toLowerCase();
      return terminos.some((texto) =>
        nombre.includes(texto) || codigo === texto || codigo.includes(texto)
      );
    });
    if (!grupo) return resultado;
    resultado.push({
      smae_grupo_id: grupo.smae_grupo_id,
      equivalentes_diarios: toNullableNumber(smae[campo]) ?? 0
    });
    return resultado;
  }, []);
}

function construirTiemposComida(equivalentes) {
  return TIEMPOS_COMIDA.map((tiempo) => ({
    nombre_tiempo: tiempo.nombre,
    orden_comida: tiempo.orden,
    horario_sugerido: tiempo.horario,
    distribucion: equivalentes
      .map((eq) => ({
        smae_grupo_id: eq.smae_grupo_id,
        equivalentes_tiempo: Math.round(eq.equivalentes_diarios * tiempo.peso * 100) / 100
      }))
      .filter((dist) => dist.equivalentes_tiempo > 0)
  }));
}

function Principal() {
  const [step, setStep] = useState(0);
  const [consultationActive, setConsultationActive] = useState(false);
  const [selectedPatient, setSelectedPatient] = useState(null);

  // Lista de citas y pacientes desde la BD
  const [citasDelDia, setCitasDelDia] = useState([]);
  const [listaPacientes, setListaPacientes] = useState([]);
  const [loadingCitas, setLoadingCitas] = useState(true);
  const [guardandoConsulta, setGuardandoConsulta] = useState(false);

  // Modales
  const [showTypeSelector, setShowTypeSelector] = useState(false);
  const [showNewPatientModal, setShowNewPatientModal] = useState(false);
  const [showSearchPatientModal, setShowSearchPatientModal] = useState(false);
  const [searchTerm, setSearchTerm] = useState("");

  // Formulario nuevo paciente
  const [newPatientForm, setNewPatientForm] = useState({
    nombre_completo: "",
    fecha_nacimiento: "",
    sexo_biologico: "F",
    estatura_cm: "165",
    telefono: "",
    correo: "",
    motivo: ""
  });

  // Datos del paciente seleccionado
  const [patientData, setPatientData] = useState({
    paciente_id: null,
    name: "",
    age: "",
    sex: "",
    height: "",
    objective: "",
    pathologies: [],
    medications: [],
    restrictions: [],
    antecedents: [],
    previousWeight: null,
    previousFat: null,
    previousMuscle: null,
    previousDate: "",
    previousKcal: null,
    previousObjective: "",
    previousObservations: ""
  });

  // Mediciones corporales (manuales o de equipo)
  const [currentMeasurements, setCurrentMeasurements] = useState({ ...MEDICIONES_VACIAS });

  // Plan nutricional y SMAE
  const [plan, setPlan] = useState("mantenimiento");
  const [kcal, setKcal] = useState("");
  const [macros, setMacros] = useState({ cho: "", pr: "", lps: "" });
  const [smae, setSmae] = useState({ ...SMAE_VACIO });
  const [diagnostico, setDiagnostico] = useState("");
  const [notes, setNotes] = useState("");
  const [gruposSmae, setGruposSmae] = useState([]);

  // Cargar citas y pacientes desde el backend
  const cargarCitasYPacientes = async () => {
    setLoadingCitas(true);
    try {
      const [dataCitas, dataPacientes] = await Promise.all([
        apiJson("/citas"),
        apiJson("/pacientes")
      ]);
      setCitasDelDia(Array.isArray(dataCitas) ? dataCitas : []);
      setListaPacientes(Array.isArray(dataPacientes) ? dataPacientes : []);
    } catch (err) {
      console.error("Error al cargar datos en Principal:", err.message);
      setCitasDelDia([]);
      setListaPacientes([]);
    } finally {
      setLoadingCitas(false);
    }
  };

  useEffect(() => {
    cargarCitasYPacientes();
    apiJson("/smae/grupos")
      .then((grupos) => setGruposSmae(Array.isArray(grupos) ? grupos : []))
      .catch((err) => console.error("Error al cargar grupos SMAE:", err.message));
  }, []);

  // Calcular IMC automático cuando cambia el peso o estatura
  const handleMeasurementChange = (field, value) => {
    setCurrentMeasurements(prev => {
      const updated = { ...prev, [field]: value };
      if ((field === "peso" || field === "estatura") && patientData.height) {
        const pesoNum = parseFloat(field === "peso" ? value : updated.peso);
        const estNum = parseFloat(patientData.height) / 100;
        if (pesoNum && estNum) {
          updated.imc = (pesoNum / (estNum * estNum)).toFixed(1);
        }
      }
      return updated;
    });
  };

  // Abrir modal de selección de tipo de paciente
  const handleAgregarCita = () => {
    setShowTypeSelector(true);
  };

  const handleSelectPatientType = (type) => {
    setShowTypeSelector(false);
    if (type === "nuevo") {
      setShowNewPatientModal(true);
    } else if (type === "seguimiento") {
      setShowSearchPatientModal(true);
    }
  };

  // Guardar nuevo paciente y abrir flujo de consulta
  const handleSaveNewPatient = async (e) => {
    e.preventDefault();
    const estatura = toNullableNumber(newPatientForm.estatura_cm);
    if (!newPatientForm.nombre_completo.trim() || !newPatientForm.fecha_nacimiento ||
        !estatura || estatura <= 0) {
      alert("Completa nombre, fecha de nacimiento y una estatura mayor que 0.");
      return;
    }

    try {
      const data = await apiJson("/pacientes", {
        method: "POST",
        body: JSON.stringify({
          nombre_completo: newPatientForm.nombre_completo,
          fecha_nacimiento: newPatientForm.fecha_nacimiento,
          sexo_biologico: newPatientForm.sexo_biologico,
          estatura_cm: estatura,
          telefono: newPatientForm.telefono,
          correo: newPatientForm.correo
        })
      });

      setShowNewPatientModal(false);
      await cargarCitasYPacientes();

      // Cargar paciente recién creado en el flujo
      iniciarAtencion({
        paciente_id: data.paciente_id,
        nombre_completo: newPatientForm.nombre_completo,
        sexo_biologico: newPatientForm.sexo_biologico,
        estatura_cm: newPatientForm.estatura_cm,
        edad: "Nuevo"
      });
    } catch (err) {
      alert(`Error al registrar paciente: ${err.message}`);
    }
  };

  // Seleccionar paciente de seguimiento desde la búsqueda
  const abrirExpediente = async (paciente) => {
    const [dataDetalle, dataHist] = await Promise.all([
      apiJson(`/pacientes/${paciente.paciente_id}`),
      apiJson(`/citas/historial/${paciente.paciente_id}`)
    ]);
    const historial = Array.isArray(dataHist) ? dataHist : [];
    return {
      detalle: dataDetalle,
      ultimaCita: historial.length > 0 ? historial[historial.length - 1] : null
    };
  };

  const handleSelectFollowUpPatient = async (paciente) => {
    setShowSearchPatientModal(false);
    try {
      const { detalle, ultimaCita } = await abrirExpediente(paciente);
      iniciarAtencion(detalle, ultimaCita);
    } catch (err) {
      console.error("Error al obtener expediente para seguimiento:", err.message);
      alert(`No se pudo cargar el expediente: ${err.message}`);
    }
  };

  const handleNuevaCita = async (paciente, cita) => {
    try {
      const { detalle, ultimaCita } = await abrirExpediente(paciente);
      iniciarAtencion(detalle, ultimaCita || cita);
    } catch (err) {
      console.error("Error al cargar detalle para nueva cita:", err.message);
      alert(`No se pudo cargar el expediente: ${err.message}`);
    }
  };

  // Inicializar el flujo clínico limpiando cualquier estado del paciente anterior
  const iniciarAtencion = (paciente, ultimaCita = null) => {
    const numero = (valor) => {
      const convertido = toNullableNumber(valor);
      return convertido === null ? "" : String(convertido);
    };

    setSelectedPatient(paciente);
    setPatientData({
      paciente_id: paciente.paciente_id,
      name: paciente.nombre_completo,
      age: paciente.edad || "—",
      sex: paciente.sexo_biologico === "M" ? "Masculino" : "Femenino",
      height: paciente.estatura_cm || "—",
      objective: ultimaCita?.enfoque_sugerido_sistema || "",
      pathologies: paciente.enfermedades?.map(e => e.nombre_enfermedad || e.nombre_libre) || [],
      medications: paciente.medicamentos?.map(m => m.nombre_medicamento || m.nombre_libre) || [],
      restrictions: [],
      antecedents: [],
      previousWeight: toNullableNumber(ultimaCita?.peso_actual_kg),
      previousFat: toNullableNumber(ultimaCita?.porcentaje_grasa),
      previousMuscle: toNullableNumber(ultimaCita?.masa_muscular_esqueletica_kg),
      previousDate: ultimaCita?.fecha_cita ? formatDateLocal(ultimaCita.fecha_cita) : "",
      previousKcal: null,
      previousObjective: ultimaCita?.enfoque_sugerido_sistema || "",
      previousObservations: ultimaCita?.recomendaciones_nutriologa || ""
    });

    setCurrentMeasurements({
      ...MEDICIONES_VACIAS,
      peso: numero(ultimaCita?.peso_actual_kg),
      imc: numero(ultimaCita?.imc),
      grasa: numero(ultimaCita?.porcentaje_grasa),
      musculo: numero(ultimaCita?.masa_muscular_esqueletica_kg),
      agua: numero(ultimaCita?.agua_corporal_total_l),
      metabolismo: numero(ultimaCita?.tasa_metabolica_basal_kcal),
      visceral: numero(ultimaCita?.grasa_visceral_nivel),
      glucosa: numero(ultimaCita?.glucosa_mg_dl),
      presion_sistolica: numero(ultimaCita?.presion_sistolica_mmhg),
      presion_diastolica: numero(ultimaCita?.presion_diastolica_mmhg)
    });

    setPlan("mantenimiento");
    setKcal("");
    setMacros({ cho: "", pr: "", lps: "" });
    setSmae({ ...SMAE_VACIO });
    setDiagnostico("");
    setNotes("");
    setConsultationActive(true);
    setStep(1);
  };

  // Guardar consulta completa (Cita + Plan Nutricional + SMAE + Tiempos de comida reales)
  const handleGuardarConsultaCompleta = async () => {
    const peso = toNullableNumber(currentMeasurements.peso);
    const kcalMeta = toNullableNumber(kcal);

    if (!selectedPatient?.paciente_id) {
      alert("Error: No hay paciente activo seleccionado");
      return;
    }
    if (!peso || peso <= 0) {
      alert("Ingresa un peso actual válido antes de guardar la consulta.");
      return;
    }
    if (!kcalMeta || kcalMeta <= 0) {
      alert("Ingresa una meta calórica diaria válida.");
      return;
    }
    if (gruposSmae.length === 0) {
      alert("No se pudieron cargar los grupos SMAE. Recarga la página antes de guardar.");
      return;
    }

    setGuardandoConsulta(true);
    try {
      const dataCita = await apiJson("/citas", {
        method: "POST",
        body: JSON.stringify({
          paciente_id: selectedPatient.paciente_id,
          peso_actual_kg: peso,
          imc: toNullableNumber(currentMeasurements.imc),
          porcentaje_grasa: toNullableNumber(currentMeasurements.grasa),
          masa_muscular_esqueletica_kg: toNullableNumber(currentMeasurements.musculo),
          agua_corporal_total_l: toNullableNumber(currentMeasurements.agua),
          grasa_visceral_nivel: toNullableNumber(currentMeasurements.visceral),
          tasa_metabolica_basal_kcal: toNullableNumber(currentMeasurements.metabolismo),
          gasto_energetico_total_kcal: kcalMeta,
          enfoque_sugerido_sistema: plan,
          diagnostico_nutricional: diagnostico,
          recomendaciones_nutriologa: notes,
          presion_sistolica_mmhg: toNullableNumber(currentMeasurements.presion_sistolica),
          presion_diastolica_mmhg: toNullableNumber(currentMeasurements.presion_diastolica),
          glucosa_mg_dl: toNullableNumber(currentMeasurements.glucosa)
        })
      });

      const citaId = dataCita.cita?.cita_id;
      if (!citaId) throw new Error("El servidor no devolvió la cita registrada.");

      const equivalentesArray = construirEquivalentes(smae, gruposSmae);

      await apiJson("/planes", {
        method: "POST",
        body: JSON.stringify({
          paciente_id: selectedPatient.paciente_id,
          cita_id: citaId,
          tipo_plan: plan,
          kcal_meta_diaria: kcalMeta,
          proteina_meta_g: toNullableNumber(macros.pr),
          lipidos_meta_g: toNullableNumber(macros.lps),
          hc_meta_g: toNullableNumber(macros.cho),
          equivalentes: equivalentesArray,
          tiempos_comida: construirTiemposComida(equivalentesArray),
          plan_vigente: 1
        })
      });

      alert(`¡Consulta y Plan Nutricional guardados exitosamente!\nPaciente: ${patientData.name}\nCita #${dataCita.cita?.numero_cita}`);

      setConsultationActive(false);
      setStep(0);
      await cargarCitasYPacientes();
    } catch (err) {
      console.error("Error al guardar la consulta:", err.message);
      alert(`Error al guardar la consulta: ${err.message}`);
    } finally {
      setGuardandoConsulta(false);
    }
  };

  const handleFinalizar = () => {
    setStep(0);
    setConsultationActive(false);
  };

  return (
    <div className="principal">

      {/* DASHBOARD DE CITAS (STEP 0) */}
      {!consultationActive && (
        <section className="card citas-card">
          <div className="citas-header">
            <h2>Panel de Consultas</h2>
            <button className="btn primary" onClick={handleAgregarCita}>
              + Iniciar Consulta / Evaluación
            </button>
          </div>

          <table className="table">
            <thead>
              <tr>
                <th>Fecha</th>
                <th>Paciente</th>
                <th>Peso (kg)</th>
                <th>Enfoque</th>
                <th>Estado</th>
                <th>Acción</th>
              </tr>
            </thead>
            <tbody>
              {loadingCitas ? (
                <tr className="empty-row">
                  <td colSpan="6">Cargando consultas desde la base de datos...</td>
                </tr>
              ) : citasDelDia.length === 0 ? (
                <tr className="empty-row">
                  <td colSpan="6">Sin consultas registradas. Presiona "+ Iniciar Consulta" para comenzar.</td>
                </tr>
              ) : (
                citasDelDia.map(c => (
                  <tr key={c.cita_id}>
                    <td>{formatDateLocal(c.fecha_cita)}</td>
                    <td><strong>{c.paciente}</strong></td>
                    <td>{c.peso_actual_kg} kg</td>
                    <td>{c.enfoque_sugerido_sistema}</td>
                    <td>
                      <span style={{
                        padding: "4px 8px",
                        borderRadius: "10px",
                        fontSize: "0.8rem",
                        backgroundColor: c.es_cita_vigente ? "#e8f5e9" : "#f5f5f5",
                        color: c.es_cita_vigente ? "#2e7d32" : "#777",
                        fontWeight: 600
                      }}>
                        {c.es_cita_vigente ? "VIGENTE" : "ANTERIOR"}
                      </span>
                    </td>
                    <td>
                      <button 
                        className="btn secondary" 
                        style={{ padding: "6px 12px", fontSize: "0.85rem" }}
                        onClick={() => handleNuevaCita(
                          { paciente_id: c.paciente_id, nombre_completo: c.paciente },
                          c
                        )}
                      >
                        Nueva Cita
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </section>
      )}

      {/* FLUJO DE CONSULTA CLÍNICA ASISTIDA (STEPS 1 AL 4) */}
      {consultationActive && (
        <div className="flow-container">
          <div className="step-header">
            <h2>
              {step === 1 && "Paso 1: Resumen Clínico del Paciente"}
              {step === 2 && "Paso 2: Registro de Mediciones Corporales (Manual o InBody)"}
              {step === 3 && "Paso 3: Prescripción de Plan Nutricional y Raciones SMAE"}
              {step === 4 && "Paso 4: Menús Sugeridos y Guardado Final"}
            </h2>
            <div className="steps">
              <span className={step >= 1 ? "active" : ""}>1</span>
              <span className={step >= 2 ? "active" : ""}>2</span>
              <span className={step >= 3 ? "active" : ""}>3</span>
              <span className={step >= 4 ? "active" : ""}>4</span>
            </div>
          </div>

          {/* STEP 1 - RESUMEN CLÍNICO */}
          {step === 1 && (
            <section className="card step-card">
              <div className="patient-card">
                <div className="avatar-placeholder" />
                <div>
                  <h3>{patientData.name || "Paciente"}</h3>
                  <p>{patientData.age ? `${patientData.age} años · ${patientData.sex}` : "Expediente activo"}</p>
                </div>
              </div>

              <div className="clinical-grid">
                <div className="info-block">
                  <h4>Datos generales</h4>
                  <p><strong>Estatura:</strong> {patientData.height || "—"} cm</p>
                  <p><strong>Objetivo actual:</strong> {patientData.objective || "Mantenimiento"}</p>
                </div>
                <div className="info-block">
                  <h4>Historial clínico</h4>
                  <p><strong>Patologías:</strong> {patientData.pathologies?.length > 0 ? patientData.pathologies.join(", ") : "Ninguna reportada"}</p>
                  <p><strong>Medicamentos:</strong> {patientData.medications?.length > 0 ? patientData.medications.join(", ") : "Ninguno"}</p>
                </div>
              </div>

              <div className="clinical-grid">
                <div className="info-block">
                  <h4>Última consulta registrada</h4>
                  <p><strong>Fecha:</strong> {patientData.previousDate || "Primera consulta"}</p>
                  <p><strong>Peso anterior:</strong> {patientData.previousWeight ? `${patientData.previousWeight} kg` : "—"}</p>
                  <p><strong>% Grasa anterior:</strong> {patientData.previousFat ? `${patientData.previousFat} %` : "—"}</p>
                </div>
                <div className="info-block">
                  <h4>Observaciones previas</h4>
                  <p>{patientData.previousObservations || "Sin observaciones previas."}</p>
                </div>
              </div>

              <div style={{ display: "flex", gap: "10px", marginTop: "1rem" }}>
                <button className="btn outline" onClick={handleFinalizar}>Cancelar</button>
                <button className="btn primary" onClick={() => setStep(2)}>
                  Continuar a Medición Corporal →
                </button>
              </div>
            </section>
          )}

          {/* STEP 2 - MEDICIÓN CORPORAL (MANUAL / INBODY) */}
          {step === 2 && (
            <section className="card step-card">
              <div className="patient-card">
                <div className="avatar-placeholder" />
                <div>
                  <h3>{patientData.name}</h3>
                  <p>Introduce las mediciones del paciente (ingreso manual habilitado)</p>
                </div>
              </div>

              <div style={{
                background: "#e8f5e9",
                padding: "12px 16px",
                borderRadius: "10px",
                color: "#2e7d32",
                fontWeight: 600,
                marginBottom: "16px"
              }}>
                ✓ Modo Manual Activo: Puedes teclear directamente los valores obtenidos de la báscula o InBody.
              </div>

              <div className="grid" style={{ gridTemplateColumns: "repeat(auto-fit, minmax(180px, 1fr))", gap: "14px" }}>
                <div className="metric" style={{ padding: "12px" }}>
                  <span>Peso Actual (kg) *</span>
                  <input
                    type="number"
                    step="0.1"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem", fontWeight: "bold" }}
                    value={currentMeasurements.peso}
                    onChange={(e) => handleMeasurementChange("peso", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>IMC (Auto)</span>
                  <input
                    type="number"
                    step="0.1"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem", fontWeight: "bold", background: "#f5f5f5" }}
                    value={currentMeasurements.imc}
                    onChange={(e) => handleMeasurementChange("imc", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>% Grasa Corporal</span>
                  <input
                    type="number"
                    step="0.1"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem" }}
                    value={currentMeasurements.grasa}
                    onChange={(e) => handleMeasurementChange("grasa", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>Masa Muscular (kg)</span>
                  <input
                    type="number"
                    step="0.1"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem" }}
                    value={currentMeasurements.musculo}
                    onChange={(e) => handleMeasurementChange("musculo", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>Grasa Visceral (Nivel)</span>
                  <input
                    type="number"
                    step="1"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem" }}
                    value={currentMeasurements.visceral}
                    onChange={(e) => handleMeasurementChange("visceral", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>Agua Corporal (L)</span>
                  <input
                    type="number"
                    step="0.1"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem" }}
                    value={currentMeasurements.agua}
                    onChange={(e) => handleMeasurementChange("agua", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>TMB / Metabolismo (kcal)</span>
                  <input
                    type="number"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem" }}
                    value={currentMeasurements.metabolismo}
                    onChange={(e) => handleMeasurementChange("metabolismo", e.target.value)}
                  />
                </div>

                <div className="metric" style={{ padding: "12px" }}>
                  <span>Glucosa (mg/dL)</span>
                  <input
                    type="number"
                    placeholder="Ej. 90"
                    style={{ width: "100%", padding: "8px", borderRadius: "8px", border: "1px solid #ccc", textAlign: "center", fontSize: "1.1rem" }}
                    value={currentMeasurements.glucosa}
                    onChange={(e) => handleMeasurementChange("glucosa", e.target.value)}
                  />
                </div>
              </div>

              <div style={{ display: "flex", gap: "10px", marginTop: "1.5rem" }}>
                <button className="btn outline" onClick={() => setStep(1)}>← Regresar</button>
                <button className="btn primary" onClick={() => setStep(3)}>
                  Continuar a Plan Nutricional →
                </button>
              </div>
            </section>
          )}

          {/* STEP 3 - PLAN NUTRICIONAL */}
          {step === 3 && (
            <section className="card step-card">
              <h3>Diseño del Plan Nutricional</h3>

              <div className="plan-box" style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "16px" }}>
                <div>
                  <label style={{ display: "block", fontWeight: 600, color: "#2e7d32", marginBottom: "6px" }}>
                    Meta Calórica Diaria (Kcal) *
                  </label>
                  <input 
                    type="number" 
                    style={{ width: "100%", padding: "10px", borderRadius: "8px", border: "1px solid #ccc", fontSize: "1.1rem" }}
                    value={kcal}
                    onChange={(e) => setKcal(e.target.value)}
                    required
                  />
                </div>

                <div>
                  <label style={{ display: "block", fontWeight: 600, color: "#2e7d32", marginBottom: "6px" }}>
                    Enfoque del Plan *
                  </label>
                  <select 
                    style={{ width: "100%", padding: "10px", borderRadius: "8px", border: "1px solid #ccc", fontSize: "1rem" }}
                    value={plan} 
                    onChange={(e) => setPlan(e.target.value)}
                  >
                    <option value="deficit_calorico">Déficit calórico (Pérdida de grasa)</option>
                    <option value="mantenimiento">Mantenimiento normocalórico</option>
                    <option value="superavit_hipertrofia">Superávit (Ganancia muscular)</option>
                    <option value="recomposicion">Recomposición corporal</option>
                  </select>
                </div>
              </div>

              <div style={{ marginBottom: "16px" }}>
                <h4 style={{ color: "#2e7d32", marginBottom: "8px" }}>Macronutrientes Objetivo (Gramos)</h4>
                <div className="macros" style={{ display: "grid", gridTemplateColumns: "repeat(3, 1fr)", gap: "12px" }}>
                  <div>
                    <label style={{ fontSize: "0.85rem", color: "#666" }}>Carbohidratos (CHO g)</label>
                    <input type="number" value={macros.cho} onChange={(e) => setMacros({...macros, cho: e.target.value})} />
                  </div>
                  <div>
                    <label style={{ fontSize: "0.85rem", color: "#666" }}>Proteínas (PR g)</label>
                    <input type="number" value={macros.pr} onChange={(e) => setMacros({...macros, pr: e.target.value})} />
                  </div>
                  <div>
                    <label style={{ fontSize: "0.85rem", color: "#666" }}>Lípidos / Grasas (LPS g)</label>
                    <input type="number" value={macros.lps} onChange={(e) => setMacros({...macros, lps: e.target.value})} />
                  </div>
                </div>
              </div>

              <h4 style={{ color: "#2e7d32", marginBottom: "8px" }}>Equivalentes Diarios SMAE</h4>
              <div className="smae" style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(130px, 1fr))", gap: "10px" }}>
                <div className="smae-card">
                  <span>Verduras</span>
                  <input type="number" min="0" value={smae.verduras} onChange={(e) => setSmae({...smae, verduras: e.target.value})} />
                </div>
                <div className="smae-card">
                  <span>Frutas</span>
                  <input type="number" min="0" value={smae.frutas} onChange={(e) => setSmae({...smae, frutas: e.target.value})} />
                </div>
                <div className="smae-card">
                  <span>Cereales</span>
                  <input type="number" min="0" value={smae.cereales} onChange={(e) => setSmae({...smae, cereales: e.target.value})} />
                </div>
                <div className="smae-card">
                  <span>Leguminosas</span>
                  <input type="number" min="0" value={smae.leguminosas} onChange={(e) => setSmae({...smae, leguminosas: e.target.value})} />
                </div>
                <div className="smae-card">
                  <span>AOA</span>
                  <input type="number" min="0" value={smae.aoa} onChange={(e) => setSmae({...smae, aoa: e.target.value})} />
                </div>
                <div className="smae-card">
                  <span>Lácteos</span>
                  <input type="number" min="0" value={smae.leche} onChange={(e) => setSmae({...smae, leche: e.target.value})} />
                </div>
                <div className="smae-card">
                  <span>Grasas</span>
                  <input type="number" min="0" value={smae.aceites} onChange={(e) => setSmae({...smae, aceites: e.target.value})} />
                </div>
              </div>

              <div style={{ marginTop: "16px" }}>
                <label style={{ display: "block", fontWeight: 600, color: "#2e7d32", marginBottom: "6px" }}>Diagnóstico Nutricional</label>
                <textarea 
                  rows="2"
                  value={diagnostico}
                  onChange={(e) => setDiagnostico(e.target.value)}
                />
              </div>

              <div style={{ marginTop: "12px" }}>
                <label style={{ display: "block", fontWeight: 600, color: "#2e7d32", marginBottom: "6px" }}>Recomendaciones para el Paciente</label>
                <textarea 
                  rows="3"
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                />
              </div>

              <div style={{ display: "flex", gap: "10px", marginTop: "1.5rem" }}>
                <button className="btn outline" onClick={() => setStep(2)}>← Regresar</button>
                <button className="btn primary" onClick={() => setStep(4)}>
                  Continuar a Menús y Guardado →
                </button>
              </div>
            </section>
          )}

          {/* STEP 4 - MENÚS Y GUARDADO FINAL */}
          {step === 4 && (
            <section className="card step-card">
              <h3>Tiempos de Comida y Menús Asignados</h3>
              <p style={{ color: "#666", marginBottom: "16px" }}>
                Al guardar, se registrará la consulta en <code>clinica_citas_evaluaciones</code> y el plan en <code>plan_nutricional</code> con sus equivalentes y tiempos de comida.
              </p>

              <div className="auto-distribution">
                <h4>Distribución por Tiempo de Comida</h4>
                <div className="meal-plan">
                  {construirTiemposComida(construirEquivalentes(smae, gruposSmae)).map((tiempo) => {
                    const grupoSmae = (id) => gruposSmae.find(g => g.smae_grupo_id === id)?.nombre_grupo || `Grupo ${id}`;
                    return (
                      <div className="meal" key={tiempo.orden_comida}>
                        <strong>{tiempo.nombre_tiempo} ({tiempo.horario_sugerido.slice(0, 5)}):</strong>{" "}
                        {tiempo.distribucion.length > 0
                          ? tiempo.distribucion.map(d => `${d.equivalentes_tiempo} ${grupoSmae(d.smae_grupo_id)}`).join(" · ")
                          : "Sin equivalentes asignados"}
                      </div>
                    );
                  })}
                </div>
              </div>

              <div className="final-buttons" style={{ marginTop: "24px" }}>
                <button 
                  className="btn primary" 
                  onClick={handleGuardarConsultaCompleta}
                  disabled={guardandoConsulta}
                  style={{ padding: "12px 24px", fontSize: "1.05rem" }}
                >
                  {guardandoConsulta ? "Guardando en Base de Datos..." : "✓ Confirmar y Guardar Consulta"}
                </button>
                <button className="btn outline" onClick={() => setStep(3)}>
                  ← Modificar Plan
                </button>
                <button className="btn secondary" onClick={handleFinalizar}>
                  Cancelar
                </button>
              </div>
            </section>
          )}

        </div>
      )}

      {/* ================= MODALES DE PACIENTE ================= */}

      {/* 1. SELECCIONAR TIPO DE PACIENTE */}
      {showTypeSelector && (
        <div className="modal-overlay" onClick={() => setShowTypeSelector(false)}>
          <div className="modal-content small-modal" onClick={(e) => e.stopPropagation()}>
            <h3>Iniciar Consulta</h3>
            <p>Selecciona la modalidad del paciente:</p>
            <div className="modal-actions-col">
              <button className="btn primary" onClick={() => handleSelectPatientType("nuevo")}>
                + Paciente Nuevo (Crear expediente)
              </button>
              <button className="btn secondary" onClick={() => handleSelectPatientType("seguimiento")}>
                Paciente Registrado (Consulta de seguimiento)
              </button>
              <button className="btn outline" onClick={() => setShowTypeSelector(false)}>
                Cancelar
              </button>
            </div>
          </div>
        </div>
      )}

      {/* 2. REGISTRAR PACIENTE NUEVO RÁPIDO */}
      {showNewPatientModal && (
        <div className="modal-overlay" onClick={() => setShowNewPatientModal(false)}>
          <div className="modal-content large-modal" onClick={(e) => e.stopPropagation()}>
            <h3>Ficha de Paciente Nuevo</h3>
            <form onSubmit={handleSaveNewPatient} className="clinical-form">
              <div className="form-grid">
                <input 
                  type="text" 
                  placeholder="Nombre completo *" 
                  value={newPatientForm.nombre_completo}
                  onChange={(e) => setNewPatientForm({...newPatientForm, nombre_completo: e.target.value})}
                  required 
                />
                <input 
                  type="date" 
                  title="Fecha de nacimiento *" 
                  value={newPatientForm.fecha_nacimiento}
                  onChange={(e) => setNewPatientForm({...newPatientForm, fecha_nacimiento: e.target.value})}
                  required 
                />
                <select 
                  value={newPatientForm.sexo_biologico}
                  onChange={(e) => setNewPatientForm({...newPatientForm, sexo_biologico: e.target.value})}
                  required
                >
                  <option value="F">Femenino (F)</option>
                  <option value="M">Masculino (M)</option>
                </select>
                <input 
                  type="number" 
                  step="0.5" 
                  placeholder="Estatura (cm) *" 
                  value={newPatientForm.estatura_cm}
                  onChange={(e) => setNewPatientForm({...newPatientForm, estatura_cm: e.target.value})}
                  required 
                />
                <input 
                  type="tel" 
                  placeholder="Teléfono" 
                  value={newPatientForm.telefono}
                  onChange={(e) => setNewPatientForm({...newPatientForm, telefono: e.target.value})}
                />
                <input 
                  type="email" 
                  placeholder="Correo electrónico" 
                  value={newPatientForm.correo}
                  onChange={(e) => setNewPatientForm({...newPatientForm, correo: e.target.value})}
                />
              </div>

              <div className="modal-actions-row" style={{ marginTop: "20px" }}>
                <button type="button" className="btn outline" onClick={() => setShowNewPatientModal(false)}>Cancelar</button>
                <button type="submit" className="btn primary">Crear Paciente e Iniciar</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* 3. BUSCAR PACIENTE REGISTRADO */}
      {showSearchPatientModal && (
        <div className="modal-overlay" onClick={() => setShowSearchPatientModal(false)}>
          <div className="modal-content small-modal" onClick={(e) => e.stopPropagation()}>
            <h3>Seleccionar Paciente para Consulta</h3>
            <p>Elige un paciente existente de la base de datos:</p>
            
            <input 
              type="text" 
              className="search-input-modal" 
              placeholder="Escribe el nombre o expediente..." 
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              style={{ width: "100%", padding: "10px", borderRadius: "8px", border: "1px solid #ccc", marginBottom: "12px" }}
            />

            <div style={{ maxHeight: "220px", overflowY: "auto", border: "1px solid #eee", borderRadius: "8px" }}>
              {listaPacientes.length === 0 ? (
                <div style={{ padding: "20px", textAlign: "center", color: "#777" }}>
                  No hay pacientes cargados. Revisa que el backend esté encendido.
                </div>
              ) : (
                listaPacientes
                  .filter(p => p.nombre_completo.toLowerCase().includes(searchTerm.toLowerCase()) || (p.codigo_expediente && p.codigo_expediente.toLowerCase().includes(searchTerm.toLowerCase())))
                  .map(p => (
                    <div 
                      key={p.paciente_id}
                      onClick={() => handleSelectFollowUpPatient(p)}
                      style={{
                        padding: "10px",
                        borderBottom: "1px solid #f0f0f0",
                        cursor: "pointer",
                        display: "flex",
                        justifyContent: "space-between",
                        alignItems: "center"
                      }}
                      onMouseEnter={(e) => e.currentTarget.style.background = "#e8f5e9"}
                      onMouseLeave={(e) => e.currentTarget.style.background = "transparent"}
                    >
                      <div>
                        <strong>{p.nombre_completo}</strong>
                        <div style={{ fontSize: "0.8rem", color: "#666" }}>{p.codigo_expediente} | {p.edad || "—"} años</div>
                      </div>
                      <button className="btn primary" style={{ padding: "4px 8px", fontSize: "0.8rem" }}>Seleccionar</button>
                    </div>
                  ))
              )}
            </div>

            <div className="modal-actions-row mt-3">
              <button className="btn outline" onClick={() => setShowSearchPatientModal(false)}>Cerrar</button>
            </div>
          </div>
        </div>
      )}

    </div>
  );
}

export default Principal;
