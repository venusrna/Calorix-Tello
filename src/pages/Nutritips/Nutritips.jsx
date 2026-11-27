// NutriTips.jsx

import "./Nutritips.css";

function NutriTips() {

  const handleBuscar = () => {
    console.log("Buscar contenido");
  };

  const handleCompartir = () => {
    console.log("Compartir receta");
  };

  return (
    <div className="nutritips">

      <section className="dashboard-grid">

        <div className="card tips-card">

          <div className="section-header">

            <h2>Tips de Alimentación</h2>

            <input
              type="text"
              placeholder="Buscar información..."
              className="search-input"
              onChange={handleBuscar}
            />

          </div>

          <div className="tips-grid">

            <div className="tip-item">

              <h3>Beneficios de la Fibra</h3>

              <p>
                No hay información para mostrar
              </p>

            </div>

            <div className="tip-item">

              <h3>Cómo Leer Etiquetas</h3>

              <p>
                Los datos aparecerán aquí
              </p>

            </div>

            <div className="tip-item">

              <h3>Importancia del Agua</h3>

              <p>
                Pendiente de conexión con base de datos
              </p>

            </div>

            <div className="tip-item">

              <h3>Proteína Vegetal vs Animal</h3>

              <p>
                Sin registros disponibles
              </p>

            </div>

          </div>

        </div>

        <div className="card recetas-card">

          <div className="section-header">
            <h2>Recetas Saludables</h2>
          </div>

          <div className="recipes-grid">

            <div className="recipe-item">

              <div className="recipe-image">
                Imagen pendiente
              </div>

              <div className="recipe-content">

                <h3>
                  Nombre de receta
                </h3>

                <p>
                  Sin información para mostrar
                </p>

                <div className="recipe-details">

                  <span>
                    Kcal: --
                  </span>

                  <span>
                    Macros: --
                  </span>

                </div>

                <div className="recipe-section">

                  <strong>Ingredientes:</strong>

                  <p>
                    Los datos aparecerán aquí
                  </p>

                </div>

                <div className="recipe-section">

                  <strong>Preparación:</strong>

                  <p>
                    Pendiente de conexión con base de datos
                  </p>

                </div>

                <div className="recipe-actions">

                  <button
                    onClick={handleCompartir}
                  >
                    Compartir
                  </button>

                </div>

              </div>

            </div>

          </div>

        </div>

      </section>

    </div>
  );
}

export default NutriTips;