import '@testing-library/jest-dom';
import {
  debeSincronizarTrasRetorno,
  enriquecerPlan,
  formatearFecha,
  formatearMonto,
  mensajeErrorCheckout,
  mensajeErrorSincronizacion,
  obtenerPresentacion,
  precioPorCodigo,
  puedeCambiarPlan,
  puedeCancelar,
  puedeContratar,
} from './membresia-utils';

jest.mock('@calorix/shared', () => ({
  apiFetch: jest.fn(),
  leerRespuesta: jest.fn(),
}));

describe('utilidades de membresía', () => {
  test('el pago aprobado se presenta al corriente con fechas del backend', () => {
    const resultado = obtenerPresentacion({
      estatus_cobro: 'al_corriente',
      estatus_acceso: 'activo',
      fase_creacion: 'confirmado',
      nivel_acceso: 'completo',
      fecha_proximo_cobro: '2026-12-28T17:27:42.000-04:00',
      fecha_reactivacion: '2026-11-28 16:00:00',
      actualizado_en: '2026-11-28 16:05:00',
    });

    expect(resultado.clave).toBe('al_corriente');
    expect(resultado.detalle.some((item) => item.etiqueta === 'Próximo cobro')).toBe(true);
    expect(resultado.detalle.some((item) => item.etiqueta === 'Reactivación')).toBe(true);
  });

  test('la tolerancia se presenta con su fecha límite', () => {
    const resultado = obtenerPresentacion({
      estatus_cobro: 'rechazado_en_tolerancia',
      estatus_acceso: 'activo',
      fase_creacion: 'confirmado',
      nivel_acceso: 'completo',
      fecha_limite_tolerancia: '2026-12-03 15:00:00',
    });

    expect(resultado.clave).toBe('tolerancia');
    expect(resultado.detalle.some((item) => item.etiqueta === 'Fecha límite de tolerancia')).toBe(true);
  });

  test('la suspensión prevalece sobre un cobro al corriente inconsistente', () => {
    const resultado = obtenerPresentacion({
      estatus_cobro: 'al_corriente',
      estatus_acceso: 'suspendido_por_cobro',
      fase_creacion: 'confirmado',
      nivel_acceso: 'solo_lectura',
    });

    expect(resultado.clave).toBe('suspendido');
  });

  test('creacion_fallida es definitiva y permite una nueva contratación', () => {
    const suscripcion = {
      estatus_cobro: 'creacion_fallida',
      estatus_acceso: 'pendiente',
      fase_creacion: 'no_enviada',
      nivel_acceso: 'sin_acceso',
    };

    expect(obtenerPresentacion(suscripcion).clave).toBe('fallida');
    expect(obtenerPresentacion(suscripcion).mensaje).toMatch(/puedes contratar/i);
    expect(puedeContratar(suscripcion)).toBe(true);
  });

  test('anomalia_duplicados y requiere_revision se detectan por fase_creacion y bloquean contratación', () => {
    for (const fase of ['anomalia_duplicados', 'requiere_revision']) {
      const suscripcion = {
        estatus_cobro: 'reconciliar_creacion',
        estatus_acceso: 'pendiente',
        fase_creacion: fase,
        nivel_acceso: 'sin_acceso',
      };

      expect(obtenerPresentacion(suscripcion).clave).toBe('revision_creacion');
      expect(puedeContratar(suscripcion)).toBe(false);
      expect(debeSincronizarTrasRetorno(suscripcion)).toBe(false);
    }
  });

  test('la fase preparada mantiene la suscripción en reconciliación sin permitir contratar', () => {
    const suscripcion = {
      estatus_cobro: 'reconciliar_creacion',
      estatus_acceso: 'pendiente',
      fase_creacion: 'preparado',
      nivel_acceso: 'sin_acceso',
    };

    expect(obtenerPresentacion(suscripcion).clave).toBe('reconciliacion');
    expect(puedeContratar(suscripcion)).toBe(false);
  });

  test('el retorno no confirma el pago y el estado pendiente se presenta como pendiente', () => {
    const suscripcion = {
      estatus_cobro: 'pendiente_pago',
      estatus_acceso: 'pendiente',
      fase_creacion: 'confirmado',
      nivel_acceso: 'sin_acceso',
    };

    expect(obtenerPresentacion(suscripcion).clave).toBe('pendiente');
    expect(debeSincronizarTrasRetorno(suscripcion)).toBe(true);
    expect(debeSincronizarTrasRetorno({ estatus_cobro: 'al_corriente', fase_creacion: 'confirmado' })).toBe(false);
  });

  test('solo se permite contratar sin suscripción o tras rechazo/creación fallida', () => {
    expect(puedeContratar(null)).toBe(true);
    expect(puedeContratar({ estatus_cobro: 'rechazado_sin_acceso', fase_creacion: 'confirmado' })).toBe(true);
    expect(puedeContratar({ estatus_cobro: 'creacion_fallida', fase_creacion: 'no_enviada' })).toBe(true);
    expect(puedeContratar({ estatus_cobro: 'al_corriente', fase_creacion: 'confirmado' })).toBe(false);
    expect(puedeContratar({ estatus_cobro: 'pendiente_pago', fase_creacion: 'confirmado' })).toBe(false);
    expect(puedeContratar({ estatus_cobro: 'vencido', fase_creacion: 'confirmado' })).toBe(false);
  });

  test('los planes se complementan con la información identificada por plan_codigo', () => {
    const plan = enriquecerPlan({ codigo: 'crecimiento', nombre: 'Crecimiento', monto: 699, moneda: 'MXN' });

    expect(plan.pacientes).toBe(100);
    expect(plan.espacio).toBe('10 GB');
    expect(plan.destacado).toBe(true);
  });

  test('las fechas DATETIME sin zona se muestran sin desplazamiento', () => {
    const esperado = new Intl.DateTimeFormat('es-MX', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      timeZone: 'UTC',
    }).format(new Date(Date.UTC(2026, 11, 3, 15, 0)));

    expect(formatearFecha('2026-12-03 15:00:00')).toBe(esperado);
  });

  test('precioPorCodigo toma el importe del plan desde los planes del backend', () => {
    const planes = [
      { codigo: 'estandar', monto: 499, moneda: 'MXN' },
      { codigo: 'crecimiento', monto: 699, moneda: 'MXN' },
    ];

    expect(precioPorCodigo('estandar', planes)).toBe('$499');
    expect(precioPorCodigo('crecimiento', planes)).toBe('$699');
    expect(precioPorCodigo('integral', planes)).toBeNull();
  });

  test('el formato de moneda MXN conserva el signo peso', () => {
    expect(formatearMonto(499, 'MXN')).toBe('$499');
    expect(formatearMonto(699, 'MXN')).toBe('$699');
  });

  test('un conflicto de contratación no se presenta como éxito', () => {
    expect(mensajeErrorCheckout({ status: 409, message: 'conflicto' })).toMatch(/en curso/);
    expect(mensajeErrorCheckout({ status: 429, message: 'local_rate_limited' })).toMatch(/limitó los intentos/);
    expect(mensajeErrorCheckout({ status: 502, message: 'sin respuesta' })).toMatch(/reconciliación/);
  });

  test('los errores de sincronización se distinguen por código', () => {
    expect(mensajeErrorSincronizacion({ status: 404, message: 'sin suscripción' })).toMatch(/No hay una suscripción/);
    expect(mensajeErrorSincronizacion({ status: 409, message: 'sin id' })).toMatch(/identificador de Mercado Pago/);
    expect(mensajeErrorSincronizacion({ status: 502, message: 'MP caído' })).toMatch(/sin contratar de nuevo/);
    expect(mensajeErrorSincronizacion(new Error('network'))).toMatch(/conectar/);
  });

  test('cancelada y vencida mantienen bloqueadas contratación y cancelación', () => {
    const cancelada = {
      mp_preapproval_id: 'pre-1',
      estatus_cobro: 'cancelada',
      estatus_acceso: 'activo_con_cancelacion',
      fase_creacion: 'confirmado',
      operacion_estatus: 'aplicada',
      acceso_hasta: '2026-12-28 21:27:42',
    };
    const vencida = {
      mp_preapproval_id: 'pre-2',
      estatus_cobro: 'vencido',
      estatus_acceso: 'suspendido_por_cobro',
      fase_creacion: 'confirmado',
    };

    expect(obtenerPresentacion(cancelada).clave).toBe('cancelada');
    expect(obtenerPresentacion(vencida).clave).toBe('suspendido');
    expect(puedeContratar(cancelada)).toBe(false);
    expect(puedeCancelar(cancelada)).toBe(false);
    expect(puedeCambiarPlan(vencida)).toBe(false);
  });
});
