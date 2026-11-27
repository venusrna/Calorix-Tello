import "./Button.css";

function Button() {
  return (
    <div className="support-container">

      <button className="support-floating">
        <i className="fa-solid fa-headset"></i>
      </button>

      <div className="support-panel">

        <div className="support-card">
          <div className="support-icon">
            <i className="fa-solid fa-comments"></i>
          </div>

          <div>
            <h4>Chat en Vivo</h4>
            <p>Próximamente disponible</p>
          </div>
        </div>

        <div className="support-card">
          <div className="support-icon">
            <i className="fa-regular fa-envelope"></i>
          </div>

          <div>
            <h4>Correo</h4>
            <p>soportecalorix3312@gmail.com</p>
          </div>
        </div>

        <div className="support-card">
          <div className="support-icon">
            <i className="fa-regular fa-clock"></i>
          </div>

          <div>
            <h4>Horario de Atención</h4>
            <p>7:00 AM - 8:00 PM</p>
          </div>
        </div>

      </div>

    </div>
  );
}

export default Button;