import "./Mensajes.css";

function Mensajes() {

  const handleBuscarPaciente = (e) => {
    console.log("Buscar:", e.target.value);
  };

  const handleAdjuntarArchivo = () => {
    console.log("Adjuntar archivo");
  };

  const handleEnviarMensaje = () => {
    console.log("Enviar mensaje");
  };

  return (
    <section className="stats-grid">

      <div className="card conversaciones-panel">

        <div className="panel-header">

          <div>

            <h2>Conversaciones</h2>

            <p className="panel-description">
              Conversaciones activas, mensajes no leídos y archivos
              compartidos aparecerán aquí.
            </p>

          </div>

          <div className="notification-dot"></div>

        </div>

        <div className="search-container">

          <input
            type="text"
            placeholder="Buscar paciente..."
            onChange={handleBuscarPaciente}
          />

        </div>

        <div className="conversaciones-list">

          <div className="conversation-item">

            <div className="conversation-avatar">
              P
            </div>

            <div className="conversation-info">

              <h3>Paciente</h3>

              <p>
                Sin registros disponibles
              </p>

            </div>

          </div>

          <div className="conversation-item">

            <div className="conversation-avatar">
              P
            </div>

            <div className="conversation-info">

              <h3>Paciente</h3>

              <p>
                Los datos aparecerán aquí
              </p>

            </div>

          </div>

          <div className="conversation-item">

            <div className="conversation-avatar">
              P
            </div>

            <div className="conversation-info">

              <h3>Paciente</h3>

              <p>
                Pendiente de conexión con base de datos
              </p>

            </div>

          </div>

        </div>

      </div>

      <div className="card chat-panel">

        <div className="chat-header">

          <div>

            <h2>Chat</h2>

            <p>Conversación activa</p>

          </div>

        </div>

        <div className="chat-history">

          <div className="message nutricionista-message">

            <span className="message-role">
              NUTRIÓLOGA
            </span>

            <p>
              No hay información para mostrar
            </p>

          </div>

          <div className="message paciente-message">

            <span className="message-role">
              PACIENTE
            </span>

            <p>
              Los datos aparecerán aquí
            </p>

          </div>

          <div className="message nutricionista-message">

            <span className="message-role">
              NUTRIÓLOGA
            </span>

            <p>
              Pendiente de conexión con base de datos
            </p>

          </div>

        </div>

        <div className="chat-actions">

          <button
            className="attach-btn"
            onClick={handleAdjuntarArchivo}
          >
            Adjuntar Archivo
          </button>

        </div>

        <div className="message-box">

          <textarea
            placeholder="Escribir mensaje..."
          />

          <button
            className="send-btn"
            onClick={handleEnviarMensaje}
          >
            Enviar
          </button>

        </div>

      </div>

    </section>
  );
}

export default Mensajes;