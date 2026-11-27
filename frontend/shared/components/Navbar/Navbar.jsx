import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { getUsuario, LOGOUT_EVENT } from "../../config/api";
import "./Navbar.css";

function Navbar({ rutaTips = "/nutritips" }) {
  const navigate = useNavigate();
  const [activeDropdown, setActiveDropdown] = useState(null);

  // Perfil
  const [isEditingProfile, setIsEditingProfile] = useState(false);
  const [profileData, setProfileData] = useState({
    edad: "",
    sexo: "",
    telefono: "",
    contactoEmergencia: "",
    correo: "",
    direccion: ""
  });
  const [tempProfileData, setTempProfileData] = useState({ ...profileData });

  // Estado de edición de tarjeta
  const [isEditingCard, setIsEditingCard] = useState(false);

  // Datos de la tarjeta
  const [cardData, setCardData] = useState({
    numero: "",
    titular: "",
    vencimiento: "",
    banco: "",
  });

  const [tempCardData, setTempCardData] = useState({ ...cardData });

  const usuario = getUsuario();

  function toggleDropdown(nombre) {
    setActiveDropdown((actual) => (actual === nombre ? null : nombre));
  }

  function cerrarSesion() {
    setActiveDropdown(null);
    window.dispatchEvent(new CustomEvent(LOGOUT_EVENT));
  }

  function irA(ruta) {
    setActiveDropdown(null);
    navigate(ruta);
  }

  // --- FUNCIONES PERFIL ---
  const handleEditarPerfil = () => {
    setTempProfileData({ ...profileData });
    setIsEditingProfile(true);
  };

  const handleGuardarPerfil = () => {
    setProfileData({ ...tempProfileData });
    setIsEditingProfile(false);
  };

  const handleCancelarPerfil = () => {
    setIsEditingProfile(false);
  };

  const handleProfileChange = (campo, valor) => {
    setTempProfileData((prev) => ({ ...prev, [campo]: valor }));
  };

  // --- FUNCIONES TARJETA ---
  const handleEditarCard = () => {
    setTempCardData({ ...cardData });
    setIsEditingCard(true);
  };

  const handleGuardarCard = () => {
    setCardData({ ...tempCardData });
    setIsEditingCard(false);
  };

  const handleCancelarCard = () => {
    setIsEditingCard(false);
  };

  const handleCardChange = (field, value) => {
    setTempCardData((prev) => ({ ...prev, [field]: value }));
  };

  return (
    <header className="navbar">
      <div className="logo">
        CALORIX
      </div>

      <div className="navbar-actions">
        <div className="profile-dropdown-wrapper">
          <button
            className="nav-btn"
            onClick={() => toggleDropdown("profile")}
          >
            Mi Perfil
          </button>

          {/* NUTRIÓLOGA PERFIL */}
          

          
          {/* {showProfile && (
            <div className="profile-dropdown">
              <div className="profile-header">
                <div className="profile-avatar" />
                <div className="profile-info">
                  <h4>Pamela Maldonado Torres</h4>
                  <span>Nutrióloga</span>
                </div>
              </div>
            </div>
          )}  */}
           
            
          

          {/* PERFIL DEL PACIENTE*/}
          {activeDropdown === "profile" && (
            <div className="profile-dropdown patient-dropdown">
              <div className="profile-header">
                <div className="profile-avatar patient-avatar" />
                <div className="profile-info">
                  <h4>{usuario?.nombre_completo || "Nutrióloga"}</h4>
                  <span>{usuario?.rol === "nutriologa" ? "Nutrióloga" : "Paciente"}</span>
                </div>
              </div>

              <div className="patient-fields">
                <div className="field-row">
                  <label>Edad</label>
                  {isEditingProfile ? (
                    <input type="number" value={tempProfileData.edad}
                      onChange={(e) => handleProfileChange("edad", e.target.value)} />
                  ) : <span>{profileData.edad || "Sin registrar"}</span>}
                </div>

                <div className="field-row">
                  <label>Sexo</label>
                  {isEditingProfile ? (
                    <select value={tempProfileData.sexo}
                      onChange={(e) => handleProfileChange("sexo", e.target.value)}>
                      <option value="">Seleccionar</option>
                      <option value="F">Femenino</option>
                      <option value="M">Masculino</option>
                    </select>
                  ) : <span>{profileData.sexo || "Sin registrar"}</span>}
                </div>

                <div className="field-row">
                  <label>Teléfono personal</label>
                  {isEditingProfile ? (
                    <input type="tel" value={tempProfileData.telefono}
                      onChange={(e) => handleProfileChange("telefono", e.target.value)} />
                  ) : <span>{profileData.telefono || "Sin registrar"}</span>}
                </div>

                <div className="field-row">
                  <label>Contacto de emergencia</label>
                  {isEditingProfile ? (
                    <input type="tel" value={tempProfileData.contactoEmergencia}
                      onChange={(e) => handleProfileChange("contactoEmergencia", e.target.value)} />
                  ) : <span>{profileData.contactoEmergencia || "Sin registrar"}</span>}
                </div>

                <div className="field-row readonly">
                  <label>Correo electrónico</label>
                  {isEditingProfile ? (
                    <input type="email" value={tempProfileData.correo}
                      onChange={(e) => handleProfileChange("correo", e.target.value)} />
                  ) : <span>{profileData.correo || usuario?.correo || "Sin registrar"}</span>}
                </div>

                <div className="field-row">
                  <label>Dirección</label>
                  {isEditingProfile ? (
                    <input type="text" value={tempProfileData.direccion}
                      onChange={(e) => handleProfileChange("direccion", e.target.value)} />
                  ) : <span>{profileData.direccion || "Sin registrar"}</span>}
                </div>
              </div>

              <div className="patient-buttons">
                {isEditingProfile ? (
                  <>
                    <button className="btn outline" onClick={handleCancelarPerfil}>Cancelar</button>
                    <button className="btn primary" onClick={handleGuardarPerfil}>Guardar Datos</button>
                  </>
                ) : (
                  <button className="btn primary" onClick={handleEditarPerfil}>Editar Perfil</button>
                )}
              </div>
            </div>
          )}

          {/* PERFIL DEL PACIENTE*/}

          
        </div>

        
        {/* tarjeta */}
                {/* TARJETA */}
        <div className="card-dropdown-wrapper">
          <button
            className="nav-btn"
            onClick={() => toggleDropdown("card")}
          >
            Tarjeta
          </button>

          {activeDropdown === "card" && (
            <div className="card-dropdown">
              {/* TARJETA VISUAL ESTILO BANCA */}
              <div className="bank-card">
                <div className="bank-card-header">
                  <span className="bank-logo">CALORIX</span>
                  <span className="bank-chip"></span>
                </div>
                <div className="bank-card-number">
                  {isEditingCard ? (
                    <input
                      type="text"
                      maxLength="19"
                      value={tempCardData.numero}
                      onChange={(e) => handleCardChange("numero", e.target.value)}
                      placeholder="0000 0000 0000 0000"
                    />
                  ) : (
                    <span>{cardData.numero || "**** **** **** ****"}</span>
                  )}
                </div>
                <div className="bank-card-footer">
                  <div className="bank-card-holder">
                    <label>TITULAR</label>
                    {isEditingCard ? (
                      <input
                        type="text"
                        value={tempCardData.titular}
                        onChange={(e) => handleCardChange("titular", e.target.value)}
                        placeholder="NOMBRE COMPLETO"
                      />
                    ) : (
                      <span>{cardData.titular || "NOMBRE COMPLETO"}</span>
                    )}
                  </div>
                  <div className="bank-card-expiry">
                    <label>VENCE</label>
                    {isEditingCard ? (
                      <input
                        type="text"
                        maxLength="5"
                        value={tempCardData.vencimiento}
                        onChange={(e) => handleCardChange("vencimiento", e.target.value)}
                        placeholder="MM/AA"
                      />
                    ) : (
                      <span>{cardData.vencimiento || "MM/AA"}</span>
                    )}
                  </div>
                </div>
              </div>

              {/* DETALLES EXTRA */}
              <div className="card-extra-details">
                <div className="card-row">
                  <label>Banco</label>
                  {isEditingCard ? (
                    <input
                      type="text"
                      value={tempCardData.banco}
                      onChange={(e) => handleCardChange("banco", e.target.value)}
                      placeholder="Nombre del banco"
                    />
                  ) : (
                    <span>{cardData.banco || "—"}</span>
                  )}
                </div>
              </div>

              {/* BOTONES */}
              <div className="card-buttons">
                {isEditingCard ? (
                  <>
                    <button className="btn outline" onClick={handleCancelarCard}>
                      Cancelar
                    </button>
                    <button className="btn primary" onClick={handleGuardarCard}>
                      Guardar
                    </button>
                  </>
                ) : (
                  <button className="btn primary" onClick={handleEditarCard}>
                    Editar Tarjeta
                  </button>
                )}
              </div>
            </div>
          )}
        </div>

        
        

        {/* ================= INICIO NOTIFICACIONES PACIENTE ================= */}
        <div className="notifications-dropdown-wrapper">
          <button
            className="nav-btn"
            onClick={() => toggleDropdown("notifications")}
          >
            Notificaciones
          </button>

          {activeDropdown === "notifications" && (
            <div className="notifications-dropdown">
              <h3 className="notifications-title">Notificaciones</h3>

              <div className="notification-item nutritip-item">
                <div className="notification-content">
                  <p>Usa dos verduras coloridas en tu proxima comida</p>
                  <button 
                    className="btn-saber-mas"
                    onClick={() => irA(rutaTips)}
                  >
                    Saber mas
                  </button>
                </div>
              </div>

              <div className="notification-item nutritip-item">
                <div className="notification-content">
                  <p>Prueba incluir fruta en tu desayuno esta semana</p>
                  <button 
                    className="btn-saber-mas"
                    onClick={() => irA(rutaTips)}
                  >
                    Saber mas
                  </button>
                </div>
              </div>

              <div className="notification-item nutritip-item">
                <div className="notification-content">
                  <p>La hidratacion mejora tu concentracion durante el dia</p>
                  <button 
                    className="btn-saber-mas"
                    onClick={() => irA(rutaTips)}
                  >
                    Saber mas
                  </button>
                </div>
              </div>

              <div className="notification-item reminder-item">
                <div className="notification-dot blue" />
                <p>No olvides tomar agua hoy</p>
              </div>

              <div className="notification-item reminder-item">
                <div className="notification-dot blue" />
                <p>Es importante mantener horarios constantes de comida</p>
              </div>

              <div className="notification-item reminder-item">
                <div className="notification-dot blue" />
                <p>Recuerda seguir tu plan nutricional</p>
              </div>

              <div className="notification-item appointment-item">
                <div className="notification-dot pink" />
                <p>Tu cita es en 3 dias</p>
              </div>

              <div className="notification-item appointment-item">
                <div className="notification-dot pink" />
                <p>Recuerda asistir a tu revision nutricional manana</p>
              </div>

              <div className="notification-item motivation-item">
                <div className="notification-dot yellow" />
                <p>Buen trabajo, sigue asi</p>
              </div>

              <div className="notification-item motivation-item">
                <div className="notification-dot yellow" />
                <p>Hoy es un buen dia para retomar tu dieta</p>
              </div>

              <div className="notification-item support-item">
                <div className="notification-dot soft" />
                <p>Pequenos cambios tambien generan progreso</p>
              </div>
            </div>
          )}
        </div>
        {/* ================= FIN NOTIFICACIONES PACIENTE ================= */}

        {/* ================= INICIO NOTIFICACIONES NUTRIOLOGA ================= */}
        {/* <div className="notifications-dropdown-wrapper">
          <button
            className="nav-btn"
            onClick={() => {
              setShowNotifications(!showNotifications);
              setShowProfile(false);
              setShowCard(false);
            }}
          >
            Notificaciones
          </button>

          {showNotifications && (
            <div className="notifications-dropdown">
              <h3 className="notifications-title">Panel Clinico</h3>

              <div className="notification-item alert-critical">
                <div className="notification-dot red" />
                <p>Cambio brusco de peso detectado en paciente Y</p>
              </div>

              <div className="notification-item alert-critical">
                <div className="notification-dot red" />
                <p>Posible incumplimiento del plan en paciente Z</p>
              </div>

              <div className="notification-item alert-critical">
                <div className="notification-dot red" />
                <p>Reduccion significativa de masa muscular en paciente X</p>
              </div>

              <div className="notification-item metrics-item">
                <div className="notification-dot teal" />
                <p>Promedio de adherencia de los pacientes: 76%</p>
              </div>

              <div className="notification-item metrics-item">
                <div className="notification-dot teal" />
                <p>El 62% de los pacientes cumplen su plan correctamente</p>
              </div>

              <div className="notification-item metrics-item">
                <div className="notification-dot teal" />
                <p>Adherencia general en mejora esta semana</p>
              </div>

              <div className="notification-item trend-item">
                <div className="notification-dot green-dark" />
                <p>Semana con mayor cumplimiento hasta ahora</p>
              </div>

              <div className="notification-item trend-item">
                <div className="notification-dot green-dark" />
                <p>Mejora general en consumo de proteina</p>
              </div>

              <div className="notification-item trend-item">
                <div className="notification-dot green-dark" />
                <p>Disminucion de registros incompletos</p>
              </div>

              <div className="notification-item status-item">
                <div className="notification-dot orange" />
                <p>5 pacientes con baja adherencia esta semana</p>
              </div>

              <div className="notification-item status-item">
                <div className="notification-dot orange" />
                <p>3 pacientes sin seguimiento reciente</p>
              </div>

              <div className="notification-item status-item">
                <div className="notification-dot orange" />
                <p>2 pacientes en progreso optimo</p>
              </div>

              <div className="notification-item insight-item">
                <div className="notification-dot purple" />
                <p>Los pacientes con mas constancia consumen mejor su proteina</p>
              </div>

              <div className="notification-item insight-item">
                <div className="notification-dot purple" />
                <p>Las citas recientes aumentan la adherencia en un 12%</p>
              </div>

              <div className="notification-item insight-item">
                <div className="notification-dot purple" />
                <p>La organizacion de horarios mejora el cumplimiento del plan</p>
              </div>
            </div>
          )}
        </div> */}
        {/* ================= FIN NOTIFICACIONES NUTRIOLOGA ================= */}




                {/* ================= INICIO QR ================= */}
        <div className="qr-dropdown-wrapper">
          <button
            className="nav-btn"
            onClick={() => toggleDropdown("qr")}
          >
            QR
          </button>

          {activeDropdown === "qr" && (
            <div className="qr-dropdown">
              <h3 className="qr-title">Escanea para acceder</h3>
              <p className="qr-subtitle">Calorix Nutricion Inteligente</p>

              <div className="qr-container">
                {/* QR visual estilizado */}
                <div className="qr-code">
                  <div className="qr-pattern">
                    {/* Esquinas */}
                    <div className="qr-corner qr-tl" />
                    <div className="qr-corner qr-tr" />
                    <div className="qr-corner qr-bl" />
                    {/* Patron central */}
                    <div className="qr-center">
                      <div className="qr-inner" />
                    </div>
                    {/* Puntos decorativos */}
                    <div className="qr-dots">
                      <span />
                      <span />
                      <span />
                      <span />
                      <span />
                      <span />
                      <span />
                      <span />
                      <span />
                    </div>
                  </div>
                </div>

                {/* Logo en el centro del QR */}
                <div className="qr-logo">C</div>
              </div>

              <p className="qr-hint">
                Escanea con la camara de tu telefono para visitar Calorix
              </p>

              <div className="qr-actions">
                <button className="btn primary" onClick={() => window.open("https://calorix.app", "_blank")}>
                  Visitar sitio
                </button>
                <button className="btn outline" onClick={() => setActiveDropdown(null)}>
                  Cerrar
                </button>
              </div>
            </div>
          )}
        </div>
        {/* ================= FIN QR ================= */}
        <button className="nav-btn" onClick={cerrarSesion}>
          Cerrar sesión
        </button>







      </div>
    </header>
  );
}

export default Navbar;