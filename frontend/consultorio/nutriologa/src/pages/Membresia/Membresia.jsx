import { useState } from "react";
import "./Membresia.css";

const planes = [
  {
    id: "estandar",
    nombre: "Estándar",
    lema: "La base completa para una consulta organizada.",
    precio: "$499",
    pacientes: 50,
    espacio: "5 GB",
    botonSecundario: true,
    incluye: "Incluye para acompañar tu consulta",
    caracteristicas: [
      "Agenda y flujo para atender citas.",
      "Expediente del paciente: perfil, antecedentes, hábitos, medicamentos y suplementos.",
      "Resumen clínico y registro de mediciones corporales.",
      "Creación e historial de planes: calorías, macros y equivalentes SMAE.",
      "Módulos de Resumen, Reportes, Mensajes, NutriTips y notificaciones.",
      "Perfil profesional, QR y acceso para tus pacientes según las funciones habilitadas.",
    ],
    pie: "1 cuenta profesional · historial del consultorio",
  },
  {
    id: "crecimiento",
    nombre: "Crecimiento",
    lema: "Más capacidad y una visión más amplia del seguimiento.",
    precio: "$699",
    pacientes: 100,
    espacio: "10 GB",
    destacado: true,
    incluye: "Todo lo de Estándar, además de",
    caracteristicas: [
      "El doble de capacidad para pacientes activos.",
      "Más espacio para notas, documentos e imágenes clínicas que habilite la aplicación.",
      "Reportes comparativos para revisar evolución y seguimiento por periodos.",
      "Lectura más cómoda de indicadores clínicos y financieros disponibles.",
      "Organización del historial de planes por paciente y objetivos.",
      "Acceso a los mismos módulos centrales de Calorix, con capacidad ampliada.",
    ],
    pie: "1 cuenta profesional · capacidad ampliada",
  },
  {
    id: "integral",
    nombre: "Integral",
    lema: "Para una consulta consolidada con mayor volumen.",
    precio: "$899",
    pacientes: 150,
    espacio: "20 GB",
    botonSecundario: true,
    incluye: "Todo lo de Crecimiento, además de",
    caracteristicas: [
      "La mayor capacidad de pacientes incluida en estos planes.",
      "Más espacio para los archivos clínicos que permita guardar Calorix.",
      "Paneles de reportes ampliados para analizar tendencias del consultorio.",
      "Seguimiento comparativo de planes y evolución de indicadores.",
      "Mejor margen para publicar y administrar contenido NutriTips.",
      "Conservación de los módulos de agenda, pacientes, Resumen y comunicación.",
    ],
    pie: "1 cuenta profesional · capacidad máxima propuesta",
  },
];

export default function Membresia({ onChoosePlan }) {
  const [planSeleccionado, setPlanSeleccionado] = useState(null);

  function elegirPlan(plan) {
    setPlanSeleccionado(plan.id);
    onChoosePlan?.(plan);
  }

  return (
    <div className="cx-content-wrapper">
      <main className="cx-content">
        <div className="cx-welcome">
          <div>
            <div className="cx-eyebrow">Planes para profesionales</div>
            <h1 className="cx-title">Un espacio para cada etapa de tu consulta</h1>
            <div className="cx-sub">
              Organiza pacientes, citas, mediciones y planes nutricionales en Calorix. Elige la capacidad que necesitas y continúa al pago seguro.
            </div>
          </div>
          <div className="cx-tag">Cobro mensual · MXN</div>
        </div>

        <section className="cx-cards" aria-label="Planes de suscripción">
          {planes.map((plan) => {
            const seleccionado = planSeleccionado === plan.id;
            const cardClass = [
              "cx-card",
              plan.destacado ? "cx-featured" : "",
              seleccionado ? "cx-selected" : "",
            ].filter(Boolean).join(" ");

            const buttonClass = [
              "cx-cta",
              plan.botonSecundario ? "cx-secondary" : "",
            ].filter(Boolean).join(" ");

            return (
              <article className={cardClass} key={plan.id}>
                {plan.destacado && <div className="cx-ribbon">MÁS ELEGIDO</div>}
                <h2 className="cx-name">{plan.nombre}</h2>
                <div className="cx-promise">{plan.lema}</div>
                <div className="cx-price">
                  <span className="cx-amount">{plan.precio}</span>
                  <span className="cx-month">MXN / mes</span>
                </div>
                <div className="cx-capacity">
                  <span className="cx-capnum">{plan.pacientes}</span>
                  <span className="cx-caplabel">pacientes<br />activos</span>
                </div>
                <div className="cx-space">
                  Espacio incluido propuesto: <b>{plan.espacio}</b>
                </div>
                <hr className="cx-divider" />
                <div className="cx-includes">{plan.incluye}</div>
                <ul className="cx-features">
                  {plan.caracteristicas.map((caracteristica) => (
                    <li key={caracteristica}>{caracteristica}</li>
                  ))}
                </ul>
                <button
                  type="button"
                  className={buttonClass}
                  aria-pressed={seleccionado}
                  onClick={() => elegirPlan(plan)}
                >
                  {seleccionado ? `Seleccionado: ${plan.nombre}` : `Elegir ${plan.nombre}`}
                </button>
                <div className="cx-fine">{plan.pie}</div>
              </article>
            );
          })}
        </section>

        {planSeleccionado && (
          <p className="cx-selection-note" role="status">
            Plan elegido. La conexión a la terminal de pago se integra cuando esté definido el proveedor.
          </p>
        )}

        <div className="cx-footnote">
          <b>Transparencia:</b> precios y capacidades de almacenamiento propuestos, sujetos a validación. El espacio para archivos, reportes ampliados y límites requiere configuración técnica. El plan nutricional y las decisiones clínicas siguen bajo el criterio del profesional. Antes de pagar se mostrarán renovación, impuestos, cancelación y condiciones aplicables.
        </div>
      </main>
    </div>
  );
}