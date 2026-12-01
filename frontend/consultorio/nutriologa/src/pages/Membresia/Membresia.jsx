import { useCallback, useEffect, useRef, useState } from 'react';
import NotificacionesMembresia from './NotificacionesMembresia';
import {
  PLANES_METADATA,
  debeSincronizarTrasRetorno,
  enriquecerPlan,
  etiquetaAcceso,
  etiquetaCobro,
  etiquetaOperacion,
  formatearFecha,
  formatearMonto,
  mensajeErrorCambioPlan,
  mensajeErrorCancelacion,
  mensajeErrorCheckout,
  mensajeErrorSincronizacion,
  mensajeRechazo,
  obtenerPresentacion,
  pedirApi,
  precioPorCodigo,
  puedeCambiarPlan,
  puedeCancelar,
  puedeContratar,
  redirigirA,
} from './membresia-utils';
import './Membresia.css';

const CLAVE_RETORNO = 'calorix_membresia_retorno_checkout';
const RETORNO_MAX_EDAD_MS = 30 * 60 * 1000;

function registrarRetorno() {
  try {
    sessionStorage.setItem(CLAVE_RETORNO, JSON.stringify({ iniciado_en: Date.now() }));
  } catch (error) {
    return false;
  }
  return true;
}

function leerRetorno() {
  try {
    const valor = sessionStorage.getItem(CLAVE_RETORNO);
    if (!valor) return null;
    const datos = JSON.parse(valor);
    const iniciado = Number(datos && datos.iniciado_en);
    if (!Number.isFinite(iniciado) || Date.now() - iniciado > RETORNO_MAX_EDAD_MS) {
      sessionStorage.removeItem(CLAVE_RETORNO);
      return null;
    }
    return datos;
  } catch (error) {
    return null;
  }
}

function limpiarRetorno() {
  try {
    sessionStorage.removeItem(CLAVE_RETORNO);
  } catch (error) {
    return false;
  }
  return true;
}

function generarToken() {
  return typeof window.crypto?.randomUUID === 'function'
    ? window.crypto.randomUUID()
    : `${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

export default function Membresia({ onChoosePlan }) {
  const [estado, setEstado] = useState(null);
  const [cargando, setCargando] = useState(true);
  const [errorEstado, setErrorEstado] = useState(null);
  const [planSeleccionado, setPlanSeleccionado] = useState(null);
  const [procesandoPlan, setProcesandoPlan] = useState(null);
  const [errorCheckout, setErrorCheckout] = useState(null);
  const [sincronizando, setSincronizando] = useState(false);
  const [errorSincronizacion, setErrorSincronizacion] = useState(null);
  const [cancelando, setCancelando] = useState(false);
  const [confirmandoCancelacion, setConfirmandoCancelacion] = useState(false);
  const [errorCancelacion, setErrorCancelacion] = useState(null);
  const [avisoCancelacion, setAvisoCancelacion] = useState(null);
  const [cambiandoPlan, setCambiandoPlan] = useState(null);
  const [confirmandoCambio, setConfirmandoCambio] = useState(null);
  const [errorCambioPlan, setErrorCambioPlan] = useState(null);
  const [avisoCambioPlan, setAvisoCambioPlan] = useState(null);

  const cargaRef = useRef(null);
  const contratandoRef = useRef(false);
  const cancelandoRef = useRef(false);
  const cambiandoRef = useRef(false);

  const cargarEstado = useCallback(async () => {
    if (cargaRef.current) return cargaRef.current;
    setCargando(true);
    setErrorEstado(null);

    const promesa = (async () => {
      try {
        const datos = await pedirApi('/membresia/estado');
        setEstado(datos);
        limpiarRetorno();
        return datos;
      } catch (error) {
        setErrorEstado(error.message || 'No se pudo consultar el estado de la membresía.');
        return null;
      } finally {
        setCargando(false);
      }
    })();

    cargaRef.current = promesa;
    try {
      return await promesa;
    } finally {
      cargaRef.current = null;
    }
  }, []);

  const sincronizar = useCallback(async () => {
    setSincronizando(true);
    setErrorSincronizacion(null);
    try {
      await pedirApi('/membresia/sincronizar', { method: 'POST' });
      return true;
    } catch (error) {
      setErrorSincronizacion({
        mensaje: mensajeErrorSincronizacion(error),
        status: error.status || null,
      });
      return false;
    } finally {
      setSincronizando(false);
    }
  }, []);

  useEffect(() => {
    let activo = true;
    const retorno = leerRetorno();

    (async () => {
      const datos = await cargarEstado();
      if (!activo || !datos) return;
      if (!retorno) return;
      if (!debeSincronizarTrasRetorno(datos.suscripcion)) {
        limpiarRetorno();
        return;
      }

      await sincronizar();
      if (!activo) return;

      const actualizado = await cargarEstado();
      if (!activo || !actualizado) return;
      limpiarRetorno();
    })();

    return () => {
      activo = false;
    };
  }, [cargarEstado, sincronizar]);

  async function reintentarSincronizacion() {
    if (sincronizando || cargando) return;
    await sincronizar();
    await cargarEstado();
  }

  async function contratar(plan) {
    if (contratandoRef.current) return;
    contratandoRef.current = true;
    setPlanSeleccionado(plan.codigo);
    setErrorCheckout(null);
    setProcesandoPlan(plan.codigo);

    try {
      const respuesta = await pedirApi('/membresia/suscribir', {
        method: 'POST',
        body: JSON.stringify({ plan_codigo: plan.codigo }),
      });
      if (!respuesta || !respuesta.init_point) {
        throw new Error('Mercado Pago no devolvió un enlace de pago válido.');
      }
      registrarRetorno();
      redirigirA(respuesta.init_point);
      if (typeof onChoosePlan === 'function') onChoosePlan(plan);
    } catch (error) {
      setErrorCheckout(mensajeErrorCheckout(error));
    } finally {
      contratandoRef.current = false;
      setProcesandoPlan(null);
    }
  }

  function continuarCheckoutPendiente() {
    if (!suscripcion || suscripcion.estatus_cobro !== 'pendiente_pago' || !suscripcion.init_point) return;
    setErrorCheckout(null);
    registrarRetorno();
    redirigirA(suscripcion.init_point);
  }

  async function cancelar() {
    if (cancelandoRef.current) return;
    cancelandoRef.current = true;
    setConfirmandoCancelacion(false);
    setCancelando(true);
    setErrorCancelacion(null);
    setAvisoCancelacion(null);

    const token = generarToken();

    try {
      const resultado = await pedirApi('/membresia/cancelar', {
        method: 'POST',
        body: JSON.stringify({ token_idempotencia: token }),
      });
      await cargarEstado();
      if (!resultado || !resultado.aplicada) {
        setAvisoCancelacion(resultado?.mensaje || 'La cancelación está pendiente de confirmación. Se actualizará automáticamente.');
      }
    } catch (error) {
      setErrorCancelacion(mensajeErrorCancelacion(error));
    } finally {
      cancelandoRef.current = false;
      setCancelando(false);
    }
  }

  async function cambiarPlan(plan) {
    if (cambiandoRef.current) return;
    cambiandoRef.current = true;
    setConfirmandoCambio(null);
    setCambiandoPlan(plan.codigo);
    setErrorCambioPlan(null);
    setAvisoCambioPlan(null);

    try {
      const resultado = await pedirApi('/membresia/cambiar-plan', {
        method: 'POST',
        body: JSON.stringify({ plan_codigo: plan.codigo, token_idempotencia: generarToken() }),
      });
      await cargarEstado();
      setAvisoCambioPlan(resultado?.mensaje || `El cambio a ${plan.nombre} quedó programado para el próximo cobro confirmado.`);
    } catch (error) {
      setErrorCambioPlan(mensajeErrorCambioPlan(error));
    } finally {
      cambiandoRef.current = false;
      setCambiandoPlan(null);
    }
  }

  const suscripcion = estado?.suscripcion || null;
  const planes = Array.isArray(estado?.planes) ? estado.planes.map(enriquecerPlan) : [];
  const contratable = puedeContratar(suscripcion);
  const suscripcionContratada = contratable ? null : suscripcion;
  const presentacion = obtenerPresentacion(suscripcion);
  const metadata = suscripcionContratada ? PLANES_METADATA[suscripcionContratada.plan_codigo] || {} : {};
  const precioContratado = suscripcionContratada
    ? (precioPorCodigo(suscripcionContratada.plan_codigo, planes)
      || formatearMonto(suscripcionContratada.monto_acordado, suscripcionContratada.moneda_acordada)
      || formatearMonto(suscripcionContratada.monto_acordado, 'MXN'))
    : null;
  const metadataProgramada = suscripcionContratada ? PLANES_METADATA[suscripcionContratada.plan_programado_codigo] || {} : {};
  const precioProgramado = suscripcionContratada
    ? (precioPorCodigo(suscripcionContratada.plan_programado_codigo, planes)
      || formatearMonto(suscripcionContratada.cambio_monto, suscripcionContratada.cambio_moneda))
    : null;
  const cambioPendiente = Boolean(
    suscripcionContratada && suscripcionContratada.plan_programado_id &&
    ['pendiente', 'en_proceso', 'diferida'].includes(suscripcionContratada.cambio_estatus)
  );
  const nombreSeleccionado = planes.find((plan) => plan.codigo === planSeleccionado)?.nombre || '';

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

        <section aria-label="Estado de la membresía">
          {cargando && !estado && (
            <div className="cx-status cx-status-pendiente" role="status">
              <h2 className="cx-status-title">Consultando tu membresía…</h2>
              <p className="cx-status-text">Estamos obteniendo el estado actual de tu suscripción.</p>
            </div>
          )}

          {errorEstado && (
            <div className="cx-alert cx-alert-error" role="group" aria-label="Error al consultar la membresía">
              <p role="alert">{errorEstado}</p>
              <button type="button" className="cx-link-btn" onClick={cargarEstado}>Reintentar</button>
            </div>
          )}

          {estado && !errorEstado && (
            <div className={`cx-status cx-status-${presentacion.clave}`} role="status">
              <div className="cx-status-cabeza">
                <h2 className="cx-status-title">{presentacion.titulo}</h2>
                {sincronizando && <span className="cx-status-badge">Confirmando el pago…</span>}
              </div>
              <p className="cx-status-text">{presentacion.mensaje}</p>
              {presentacion.detalle.length > 0 && (
                <dl className="cx-status-detalle">
                  {presentacion.detalle.map((item) => (
                    <div className="cx-status-detalle-item" key={item.etiqueta}>
                      <dt>{item.etiqueta}</dt>
                      <dd>{item.valor}</dd>
                    </div>
                  ))}
                </dl>
              )}
              {suscripcion && ['pendiente_pago', 'rechazado_en_tolerancia', 'rechazado_sin_acceso', 'vencido'].includes(suscripcion.estatus_cobro) && (
                <button
                  type="button"
                  className="cx-link-btn cx-status-accion"
                  onClick={reintentarSincronizacion}
                  disabled={sincronizando || cargando}
                >
                  {sincronizando ? 'Consultando…' : 'Actualizar estado de pago'}
                </button>
              )}
            </div>
          )}

          {errorSincronizacion && (
            <div className="cx-alert cx-alert-error" role="group" aria-label="Error al actualizar la suscripción">
              <p role="alert">{errorSincronizacion.mensaje}</p>
              <button
                type="button"
                className="cx-link-btn"
                onClick={reintentarSincronizacion}
                disabled={sincronizando || cargando}
              >
                {sincronizando ? 'Actualizando…' : 'Reintentar actualización'}
              </button>
            </div>
          )}

          {errorCheckout && (
            <p className="cx-alert cx-alert-error" role="alert">{errorCheckout}</p>
          )}

          {avisoCancelacion && (
            <p className="cx-alert cx-alert-aviso" role="status">{avisoCancelacion}</p>
          )}

          {errorCancelacion && (
            <p className="cx-alert cx-alert-error" role="alert">{errorCancelacion}</p>
          )}

          {avisoCambioPlan && (
            <p className="cx-alert cx-alert-aviso" role="status">{avisoCambioPlan}</p>
          )}

          {errorCambioPlan && (
            <p className="cx-alert cx-alert-error" role="alert">{errorCambioPlan}</p>
          )}
        </section>

        {suscripcionContratada && (
          <section className="cx-panel cx-resumen" aria-label="Detalle de la membresía actual">
            <div className="cx-panel-header">
              <div>
                <h2 className="cx-section-title">Tu membresía actual</h2>
                <p className="cx-panel-sub">Plan contratado y características incluidas</p>
              </div>
              <span className="cx-plan-tag">{suscripcion.plan_nombre || suscripcion.plan_codigo || 'Plan'}</span>
            </div>
            <div className="cx-resumen-grid" aria-label="Plan contratado">
              <div className="cx-dato">
                <span className="cx-dato-label">Plan</span>
                <span className="cx-dato-valor">{suscripcion.plan_nombre || suscripcion.plan_codigo || '—'}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Precio contratado</span>
                <span className="cx-dato-valor">{precioContratado ? `${precioContratado} / mes` : '—'}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Estado de cobro</span>
                <span className="cx-dato-valor">{etiquetaCobro(suscripcion.estatus_cobro)}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Estado de acceso</span>
                <span className="cx-dato-valor">{etiquetaAcceso(suscripcion.nivel_acceso)}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Pacientes activos incluidos</span>
                <span className="cx-dato-valor">{metadata.pacientes ?? '—'}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Espacio incluido</span>
                <span className="cx-dato-valor">{metadata.espacio || '—'}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Próximo cobro</span>
                <span className="cx-dato-valor">{formatearFecha(suscripcion.fecha_proximo_cobro) || '—'}</span>
              </div>
              <div className="cx-dato">
                <span className="cx-dato-label">Acceso hasta</span>
                <span className="cx-dato-valor">{formatearFecha(suscripcion.acceso_hasta) || '—'}</span>
              </div>
              {suscripcion.fecha_limite_tolerancia && (
                <div className="cx-dato">
                  <span className="cx-dato-label">Límite de tolerancia</span>
                  <span className="cx-dato-valor">{formatearFecha(suscripcion.fecha_limite_tolerancia)}</span>
                </div>
              )}
              {suscripcion.fecha_suspension && (
                <div className="cx-dato">
                  <span className="cx-dato-label">Suspendido desde</span>
                  <span className="cx-dato-valor">{formatearFecha(suscripcion.fecha_suspension)}</span>
                </div>
              )}
              {suscripcion.fecha_reactivacion && (
                <div className="cx-dato">
                  <span className="cx-dato-label">Reactivado el</span>
                  <span className="cx-dato-valor">{formatearFecha(suscripcion.fecha_reactivacion)}</span>
                </div>
              )}
              {suscripcion.ultimo_rechazo_motivo && (
                <>
                  <div className="cx-dato cx-dato-amplio">
                    <span className="cx-dato-label">Situación del rechazo</span>
                    <span className="cx-dato-valor">{mensajeRechazo(suscripcion.ultimo_rechazo_motivo)}</span>
                  </div>
                  <div className="cx-dato cx-dato-amplio">
                    <span className="cx-dato-label">Último motivo de rechazo</span>
                    <span className="cx-dato-valor">{suscripcion.ultimo_rechazo_motivo}</span>
                  </div>
                </>
              )}
              {suscripcion.operacion_estatus && (
                <div className="cx-dato cx-dato-amplio">
                  <span className="cx-dato-label">Estado de la cancelación</span>
                  <span className="cx-dato-valor">{etiquetaOperacion(suscripcion.operacion_estatus)}</span>
                </div>
              )}
            </div>

            {cambioPendiente && (
              <div className="cx-proximo-plan" aria-label="Próximo plan programado">
                <div className="cx-proximo-plan-header">
                  <h3 className="cx-section-title">Próximo plan</h3>
                  <span className="cx-plan-tag">
                    {planes.find((plan) => plan.codigo === suscripcion.plan_programado_codigo)?.nombre
                      || suscripcion.plan_programado_nombre
                      || suscripcion.plan_programado_codigo
                      || 'Plan programado'}
                  </span>
                </div>
                <div className="cx-resumen-grid">
                  <div className="cx-dato">
                    <span className="cx-dato-label">Precio del próximo plan</span>
                    <span className="cx-dato-valor">{precioProgramado ? `${precioProgramado} / mes` : '—'}</span>
                  </div>
                  <div className="cx-dato">
                    <span className="cx-dato-label">Pacientes activos incluidos</span>
                    <span className="cx-dato-valor">{metadataProgramada.pacientes ?? '—'}</span>
                  </div>
                  <div className="cx-dato">
                    <span className="cx-dato-label">Espacio incluido</span>
                    <span className="cx-dato-valor">{metadataProgramada.espacio || '—'}</span>
                  </div>
                  <div className="cx-dato">
                    <span className="cx-dato-label">Estado del cambio</span>
                    <span className="cx-dato-valor">{etiquetaOperacion(suscripcion.cambio_estatus)}</span>
                  </div>
                  <div className="cx-dato">
                    <span className="cx-dato-label">Fecha estimada</span>
                    <span className="cx-dato-valor">{formatearFecha(suscripcion.cambio_fecha_estimada) || '—'}</span>
                  </div>
                </div>
                <p className="cx-panel-sub">
                  El plan y el precio contratados no cambian hasta que se confirme el próximo cobro. No se realizó ningún cargo adicional.
                </p>
              </div>
            )}

            <div className="cx-acciones">
              {puedeCancelar(suscripcionContratada) && (
                <button
                  type="button"
                  className="cx-cta cx-danger"
                  onClick={() => setConfirmandoCancelacion(true)}
                  disabled={cancelando || cargando}
                >
                  {cancelando ? 'Cancelando…' : 'Cancelar suscripción'}
                </button>
              )}
            </div>
          </section>
        )}

        <NotificacionesMembresia />

        <section className="cx-cards" aria-label="Planes de suscripción">
          {planes.length === 0 && !cargando && !errorEstado && (
            <p className="cx-empty">No hay planes disponibles en este momento.</p>
          )}
          {planes.map((plan) => {
            const seleccionado = planSeleccionado === plan.codigo;
            const planActual = suscripcionContratada && suscripcionContratada.plan_codigo === plan.codigo;
            const planProgramado = suscripcionContratada && suscripcionContratada.plan_programado_codigo === plan.codigo;
            const esCambio = Boolean(suscripcionContratada) && !planActual && !planProgramado;
            const esPagoPendiente = Boolean(
              planActual && suscripcion && suscripcion.estatus_cobro === 'pendiente_pago' && suscripcion.init_point
            );
            const deshabilitado = esPagoPendiente
              ? Boolean(procesandoPlan) || Boolean(cambiandoPlan) || cargando || sincronizando
              : esCambio
                ? !puedeCambiarPlan(suscripcion) || Boolean(procesandoPlan) || Boolean(cambiandoPlan) || cargando || sincronizando
                : !contratable || Boolean(procesandoPlan) || Boolean(cambiandoPlan) || cargando || sincronizando;
            const cardClass = [
              'cx-card',
              plan.destacado ? 'cx-featured' : '',
              seleccionado ? 'cx-selected' : '',
            ].filter(Boolean).join(' ');
            const buttonClass = [
              'cx-cta',
              plan.botonSecundario ? 'cx-secondary' : '',
            ].filter(Boolean).join(' ');

            return (
              <article className={cardClass} key={plan.codigo}>
                {plan.destacado && <div className="cx-ribbon">MÁS ELEGIDO</div>}
                <h2 className="cx-name">{plan.nombre}</h2>
                <div className="cx-promise">{plan.lema}</div>
                <div className="cx-price">
                  <span className="cx-amount">{formatearMonto(plan.monto, plan.moneda) || `${plan.monto} ${plan.moneda || 'MXN'}`}</span>
                  <span className="cx-month">{plan.moneda || 'MXN'} / mes</span>
                </div>
                <div className="cx-capacity">
                  <span className="cx-capnum">{plan.pacientes ?? '—'}</span>
                  <span className="cx-caplabel">pacientes<br />activos</span>
                </div>
                <div className="cx-space">
                  Espacio incluido: <b>{plan.espacio || '—'}</b>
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
                  aria-current={seleccionado ? 'true' : undefined}
                  onClick={() => (esPagoPendiente ? continuarCheckoutPendiente() : esCambio ? setConfirmandoCambio(plan) : contratar(plan))}
                  disabled={deshabilitado}
                >
                  {procesandoPlan === plan.codigo
                    ? 'Abriendo Mercado Pago…'
                    : cambiandoPlan === plan.codigo
                      ? 'Programando cambio…'
                      : esPagoPendiente
                        ? `Contratar ${plan.nombre}`
                        : planActual
                          ? 'Plan contratado'
                          : planProgramado
                            ? 'Plan programado'
                            : esCambio
                              ? `Cambiar a ${plan.nombre}`
                              : !contratable
                                ? 'No disponible'
                                : `Contratar ${plan.nombre}`}
                </button>
                <div className="cx-fine">{plan.pie}</div>
              </article>
            );
          })}
        </section>

        {confirmandoCambio && (
          <div className="cx-modal" role="dialog" aria-modal="true" aria-labelledby="cx-titulo-cambio">
            <div className="cx-modal-card">
              <h2 className="cx-section-title" id="cx-titulo-cambio">Cambiar a {confirmandoCambio.nombre}</h2>
              <p className="cx-modal-text">
                El cambio se programará para el próximo cobro confirmado: {formatearMonto(confirmandoCambio.monto, confirmandoCambio.moneda)} / mes. No se realizará ningún cargo adicional ni prorrateo ahora. Si el cobro no se confirma durante el plazo de gracia, el cambio se revertirá automáticamente.
              </p>
              <div className="cx-modal-acciones">
                <button
                  type="button"
                  className="cx-cta cx-secondary"
                  onClick={() => setConfirmandoCambio(null)}
                  disabled={Boolean(cambiandoPlan)}
                >
                  Volver
                </button>
                <button
                  type="button"
                  className="cx-cta"
                  onClick={() => cambiarPlan(confirmandoCambio)}
                  disabled={Boolean(cambiandoPlan)}
                >
                  {cambiandoPlan ? 'Programando…' : 'Confirmar cambio'}
                </button>
              </div>
            </div>
          </div>
        )}

        {confirmandoCancelacion && (
          <div className="cx-modal" role="dialog" aria-modal="true" aria-labelledby="cx-titulo-cancelacion">
            <div className="cx-modal-card">
              <h2 className="cx-section-title" id="cx-titulo-cancelacion">Cancelar suscripción</h2>
              <p className="cx-modal-text">
                Se detendrán los cobros futuros de Mercado Pago. Conservarás el acceso completo hasta el final del periodo que ya pagaste; después quedará limitado a solo lectura. Esta acción no se puede deshacer: para volver a contratar deberás elegir un plan nuevamente.
              </p>
              <div className="cx-modal-acciones">
                <button
                  type="button"
                  className="cx-cta cx-secondary"
                  onClick={() => setConfirmandoCancelacion(false)}
                  disabled={cancelando}
                >
                  Volver
                </button>
                <button
                  type="button"
                  className="cx-cta cx-danger"
                  onClick={cancelar}
                  disabled={cancelando}
                >
                  {cancelando ? 'Cancelando…' : 'Confirmar cancelación'}
                </button>
              </div>
            </div>
          </div>
        )}

        {planSeleccionado && (
          <p className="cx-selection-note" role="status">
            {errorCheckout
              ? 'No se completó la contratación. Revisa el aviso anterior.'
              : procesandoPlan === planSeleccionado
                ? `Abriendo Mercado Pago para ${nombreSeleccionado}…`
                : `Plan seleccionado: ${nombreSeleccionado}. El pago se confirma cuando Mercado Pago notifica el resultado.`}
          </p>
        )}

        <div className="cx-footnote">
          <b>Transparencia:</b> precios y capacidades de almacenamiento propuestos, sujetos a validación. El espacio para archivos, reportes ampliados y límites requiere configuración técnica. El plan nutricional y las decisiones clínicas siguen bajo el criterio del profesional. Las condiciones aplicables de renovación, impuestos y cancelación se muestran en el checkout de Mercado Pago antes de confirmar el pago.
        </div>
      </main>
    </div>
  );
}
