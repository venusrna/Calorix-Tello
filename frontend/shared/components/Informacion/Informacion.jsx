import { useEffect, useRef, useState } from "react";
import { apiJson } from "../../config/api";
import "./Informacion.css";

const CAMPOS = [
  "consultorio",
  "horarios",
  "calle",
  "ciudad",
  "estado",
  "ubicacion",
  "nombre",
  "correo",
  "cedula",
  "universidad",
  "experiencia",
  "informacion",
];

const VACIO = {
  consultorio: "",
  horarios: "",
  calle: "",
  ciudad: "",
  estado: "",
  ubicacion: "",
  nombre: "",
  correo: "",
  cedula: "",
  universidad: "",
  experiencia: "",
  informacion: "",
};

function Informacion({ editable = false }) {
  const urlFotoRef = useRef(null);
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState(VACIO);
  const [fotoPreview, setFotoPreview] = useState("");
  const [curriculum, setCurriculum] = useState(null);
  const [cargando, setCargando] = useState(true);
  const [guardando, setGuardando] = useState(false);
  const [error, setError] = useState("");
  const [mensaje, setMensaje] = useState("");

  useEffect(() => {
    let activo = true;

    apiJson("/informacion")
      .then((datos) => {
        if (!activo) return;
        const cargados = {};
        for (const campo of CAMPOS) cargados[campo] = datos?.[campo] ?? "";
        setFormData(cargados);
        setCargando(false);
      })
      .catch((fallo) => {
        if (!activo) return;
        setError(fallo.message);
        setCargando(false);
      });

    return () => { activo = false; };
  }, []);

  useEffect(() => () => {
    if (urlFotoRef.current) URL.revokeObjectURL(urlFotoRef.current);
  }, []);

  const handleEditar = () => {
    setError("");
    setMensaje("");
    setIsEditing(true);
  };

  async function handleGuardar() {
    if (!editable) return;

    setGuardando(true);
    setError("");
    setMensaje("");

    try {
      const datos = await apiJson("/informacion", {
        method: "PUT",
        body: JSON.stringify(formData),
      });
      setMensaje(datos.mensaje || "Cambios guardados correctamente.");
      setIsEditing(false);
    } catch (fallo) {
      setError(fallo.message);
    } finally {
      setGuardando(false);
    }
  }

  const handleChange = (e) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value,
    });
  };

  const handleFotoChange = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (urlFotoRef.current) URL.revokeObjectURL(urlFotoRef.current);
    urlFotoRef.current = URL.createObjectURL(file);
    setFotoPreview(urlFotoRef.current);
  };

  const handleCurriculumChange = (e) => {
    const file = e.target.files[0];
    if (file) setCurriculum(file);
  };

  if (cargando) {
    return (
      <div className="informacion">
        <section className="card">
          <p>Cargando información...</p>
        </section>
      </div>
    );
  }

  return (
    <div className="informacion">

      <section className="card profile-header">
        <div>
          <h2>Información Profesional</h2>
          <p>Configuración del consultorio y perfil profesional.</p>
        </div>

        <div className="header-actions">
          {editable && !isEditing && (
            <button className="action-btn" onClick={handleEditar}>
              Editar
            </button>
          )}

          <button
            className="action-btn secondary-btn"
            onClick={() => console.log("Generar PDF del perfil")}
          >
            Compartir Perfil
          </button>
        </div>
      </section>

      {mensaje && <p className="info-aviso ok">{mensaje}</p>}
      {error && <p className="info-aviso error">{error}</p>}

      <section className="dashboard-grid">

        {/* NUTRIÓLOGA (IZQUIERDA) */}
        <div className="card">
          <h2>Nutrióloga</h2>

          {isEditing ? (
            <div className="form-grid">

              <div className="upload-section">
                <label>Foto de Perfil</label>

                <input
                  type="file"
                  accept="image/*"
                  onChange={handleFotoChange}
                />

                {fotoPreview && (
                  <img
                    src={fotoPreview}
                    alt="Vista previa"
                    className="profile-image"
                  />
                )}
              </div>

              <input
                type="text"
                name="nombre"
                placeholder="Nombre"
                value={formData.nombre}
                onChange={handleChange}
              />

              <input
                type="email"
                name="correo"
                placeholder="Correo electrónico"
                value={formData.correo}
                onChange={handleChange}
              />

              <input
                type="text"
                name="cedula"
                placeholder="Cédula profesional"
                value={formData.cedula}
                onChange={handleChange}
              />

              <input
                type="text"
                name="universidad"
                placeholder="Universidad"
                value={formData.universidad}
                onChange={handleChange}
              />

              <input
                type="text"
                name="experiencia"
                placeholder="Experiencia"
                value={formData.experiencia}
                onChange={handleChange}
              />

              <div className="upload-section">
                <label>Currículum PDF</label>

                <input
                  type="file"
                  accept=".pdf"
                  onChange={handleCurriculumChange}
                />

                <span>
                  {curriculum
                    ? curriculum.name
                    : "Sin archivo seleccionado"}
                </span>
              </div>

              <textarea
                name="informacion"
                placeholder="Información profesional general"
                value={formData.informacion}
                onChange={handleChange}
              />

              <button
                className="action-btn save-btn"
                onClick={handleGuardar}
                disabled={guardando}
              >
                {guardando ? "Guardando..." : "Guardar Cambios"}
              </button>

            </div>
          ) : (
            <div className="info-grid">

              <div className="photo-container">
                {fotoPreview ? (
                  <img
                    src={fotoPreview}
                    alt="Perfil"
                    className="profile-image"
                  />
                ) : (
                  <div className="empty-photo">
                    Sin imagen disponible
                  </div>
                )}
              </div>

              <div className="info-item">
                <span>Nombre</span>
                <p>{formData.nombre || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Correo electrónico</span>
                <p>{formData.correo || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Cédula profesional</span>
                <p>{formData.cedula || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Universidad</span>
                <p>{formData.universidad || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Experiencia</span>
                <p>{formData.experiencia || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Currículum</span>
                <p>
                  {curriculum
                    ? curriculum.name
                    : "Sin registros disponibles"}
                </p>
              </div>

              <div className="info-item full-width">
                <span>Información profesional general</span>
                <p>
                  {formData.informacion ||
                    "Los datos aparecerán aquí"}
                </p>
              </div>

            </div>
          )}
        </div>

        {/* CONSULTORIO (DERECHA) */}
        <div className="card">
          <h2>Consultorio</h2>

          {isEditing ? (
            <div className="form-grid">

              <input
                type="text"
                name="consultorio"
                placeholder="Nombre del consultorio"
                value={formData.consultorio}
                onChange={handleChange}
              />

              <input
                type="text"
                name="horarios"
                placeholder="Horarios"
                value={formData.horarios}
                onChange={handleChange}
              />

              <input
                type="text"
                name="calle"
                placeholder="Calle y número"
                value={formData.calle}
                onChange={handleChange}
              />

              <input
                type="text"
                name="ciudad"
                placeholder="Ciudad"
                value={formData.ciudad}
                onChange={handleChange}
              />

              <input
                type="text"
                name="estado"
                placeholder="Estado"
                value={formData.estado}
                onChange={handleChange}
              />

              <input
                type="text"
                name="ubicacion"
                placeholder="Ubicación Google Maps"
                value={formData.ubicacion}
                onChange={handleChange}
              />

            </div>
          ) : (
            <div className="info-grid">

              <div className="info-item">
                <span>Nombre del consultorio</span>
                <p>{formData.consultorio || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Horarios</span>
                <p>{formData.horarios || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Calle y número</span>
                <p>{formData.calle || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Ciudad</span>
                <p>{formData.ciudad || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Estado</span>
                <p>{formData.estado || "Los datos aparecerán aquí"}</p>
              </div>

              <div className="info-item">
                <span>Ubicación</span>
                <p>{formData.ubicacion || "Los datos aparecerán aquí"}</p>
              </div>

            </div>
          )}
        </div>

      </section>

    </div>
  );
}

export default Informacion;
