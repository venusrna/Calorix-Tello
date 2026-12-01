import { useCallback, useEffect, useRef, useState } from 'react';
import { ETIQUETAS_NOTIFICACION, formatearFecha, pedirApi } from './membresia-utils';
import './Membresia.css';

export default function NotificacionesMembresia() {
  const [notificaciones, setNotificaciones] = useState([]);
  const [cargando, setCargando] = useState(true);
  const [error, setError] = useState(null);
  const [marcando, setMarcando] = useState(null);
  const marcandoRef = useRef(false);

  const cargar = useCallback(async () => {
    setCargando(true);
    setError(null);
    try {
      const datos = await pedirApi('/membresia/notificaciones');
      return Array.isArray(datos.notificaciones) ? datos.notificaciones : [];
    } catch (errorCarga) {
      setError(errorCarga.message || 'No se pudieron consultar las notificaciones.');
      return [];
    } finally {
      setCargando(false);
    }
  }, []);

  useEffect(() => {
    let activo = true;
    (async () => {
      const lista = await cargar();
      if (activo) setNotificaciones(lista);
    })();
    return () => {
      activo = false;
    };
  }, [cargar]);

  async function actualizar() {
    setNotificaciones(await cargar());
  }

  async function marcarLeida(notificacion) {
    if (notificacion.leida_en || marcandoRef.current) return;
    marcandoRef.current = true;
    setMarcando(notificacion.notificacion_id);
    setError(null);
    try {
      await pedirApi(`/membresia/notificaciones/${notificacion.notificacion_id}/leida`, { method: 'PUT' });
      const leidaEn = new Date().toISOString();
      setNotificaciones((actuales) => actuales.map((item) => (
        item.notificacion_id === notificacion.notificacion_id
          ? { ...item, leida_en: leidaEn }
          : item
      )));
    } catch (errorMarcado) {
      setError(errorMarcado.message || 'No se pudo marcar la notificación como leída.');
    } finally {
      marcandoRef.current = false;
      setMarcando(null);
    }
  }

  const sinLeer = notificaciones.filter((item) => !item.leida_en).length;

  return (
    <section className="cx-panel cx-notificaciones" aria-label="Notificaciones de membresía">
      <div className="cx-panel-header">
        <div>
          <h2 className="cx-section-title">Notificaciones de tu membresía</h2>
          <p className="cx-panel-sub" aria-live="polite">
            {sinLeer ? `${sinLeer} sin leer` : 'No tienes notificaciones sin leer'}
          </p>
        </div>
        <button type="button" className="cx-link-btn" onClick={actualizar} disabled={cargando}>
          {cargando ? 'Actualizando…' : 'Actualizar'}
        </button>
      </div>

      {error && (
        <p className="cx-alert cx-alert-error" role="alert">{error}</p>
      )}

      {cargando && notificaciones.length === 0 && (
        <p className="cx-muted" role="status">Cargando notificaciones…</p>
      )}

      {!cargando && notificaciones.length === 0 && !error && (
        <p className="cx-empty">Todavía no hay notificaciones de tu membresía.</p>
      )}

      {notificaciones.length > 0 && (
        <ul className="cx-notificaciones-lista">
          {notificaciones.map((notificacion) => (
            <li
              className={`cx-notificacion${notificacion.leida_en ? '' : ' cx-no-leida'}`}
              key={notificacion.notificacion_id}
            >
              <div className="cx-notificacion-cabeza">
                <span className="cx-notificacion-tipo">
                  {ETIQUETAS_NOTIFICACION[notificacion.tipo] || notificacion.tipo}
                </span>
                <span className="cx-notificacion-fecha">
                  {formatearFecha(notificacion.creado_en) || ''}
                </span>
              </div>
              <strong className="cx-notificacion-titulo">{notificacion.titulo}</strong>
              <p className="cx-notificacion-mensaje">{notificacion.mensaje}</p>
              {!notificacion.leida_en && (
                <button
                  type="button"
                  className="cx-link-btn"
                  onClick={() => marcarLeida(notificacion)}
                  disabled={marcando !== null}
                >
                  {marcando === notificacion.notificacion_id ? 'Marcando…' : 'Marcar como leída'}
                </button>
              )}
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
