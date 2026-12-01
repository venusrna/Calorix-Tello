import '@testing-library/jest-dom';
import { act, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { apiFetch, leerRespuesta } from '@calorix/shared';
import Membresia from './Membresia';
import { redirigirA } from './membresia-utils';

jest.mock('@calorix/shared', () => ({
  apiFetch: jest.fn(),
  leerRespuesta: jest.fn(),
}));

jest.mock('./membresia-utils', () => {
  const actual = jest.requireActual('./membresia-utils');
  return { ...actual, redirigirA: jest.fn() };
});

const CLAVE_RETORNO = 'calorix_membresia_retorno_checkout';
const INIT_POINT = 'https://sandbox.mercadopago.test/checkout';

function respuesta(datos, status = 200) {
  return { status, datos };
}

function fallo(mensaje, status) {
  return { status, error: mensaje };
}

function suscripcionPendiente() {
  return {
    suscripcion_id: 1,
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    estatus_cobro: 'pendiente_pago',
    estatus_acceso: 'pendiente',
    fase_creacion: 'confirmado',
    nivel_acceso: 'sin_acceso',
    creado_en: '2026-11-28 15:00:00',
    actualizado_en: '2026-11-28 15:05:00',
  };
}

function suscripcionCreacionFallida() {
  return {
    suscripcion_id: 1,
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    estatus_cobro: 'creacion_fallida',
    estatus_acceso: 'pendiente',
    fase_creacion: 'no_enviada',
    nivel_acceso: 'sin_acceso',
    creado_en: '2026-11-29 06:35:35',
    actualizado_en: '2026-11-29 08:53:48',
  };
}

function estadoBase(suscripcion = null) {
  return {
    suscripcion,
    limites: [{ clave: 'pacientes_activos', valor: 50 }],
    planes: [
      { plan_membresia_id: 1, codigo: 'estandar', nombre: 'Estándar', monto: 499, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' },
      { plan_membresia_id: 2, codigo: 'crecimiento', nombre: 'Crecimiento', monto: 699, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' },
      { plan_membresia_id: 3, codigo: 'integral', nombre: 'Integral', monto: 899, moneda: 'MXN', frecuencia: 1, frecuencia_tipo: 'months' },
    ],
  };
}

function configurarApi({ estado = estadoBase(), suscribir, sincronizar } = {}) {
  apiFetch.mockImplementation(async (path, options) => {
    if (path === '/membresia/estado') return respuesta(estado);
    if (path === '/membresia/notificaciones') return respuesta({ notificaciones: [] });
    if (path === '/membresia/suscribir') {
      if (suscribir) return suscribir(options);
      return respuesta({ init_point: INIT_POINT }, 201);
    }
    if (path === '/membresia/sincronizar') {
      if (sincronizar) return sincronizar(options);
      return respuesta({ activado: false });
    }
    return respuesta({});
  });
}

beforeEach(() => {
  apiFetch.mockReset();
  leerRespuesta.mockReset();
  redirigirA.mockReset();
  leerRespuesta.mockImplementation(async (respuestaHttp) => {
    if (respuestaHttp.error) throw new Error(respuestaHttp.error);
    return respuestaHttp.datos;
  });
  sessionStorage.clear();
});

test('la carga inicial muestra estado, tres planes y sus características', async () => {
  configurarApi();
  render(<Membresia />);

  expect(await screen.findByText('Aún no tienes una membresía')).toBeInTheDocument();
  expect(screen.getByText('$499')).toBeInTheDocument();
  expect(screen.getByText('$699')).toBeInTheDocument();
  expect(screen.getByText('$899')).toBeInTheDocument();
  expect(screen.getByText('50')).toBeInTheDocument();
  expect(screen.getByText('10 GB')).toBeInTheDocument();
  expect(screen.getAllByRole('button', { name: /Contratar/ })).toHaveLength(3);
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/sincronizar')).toBe(false);
});

test('un error HTTP al consultar el estado se muestra y permite reintentar', async () => {
  let llamadas = 0;
  apiFetch.mockImplementation(async (path) => {
    if (path === '/membresia/estado') {
      llamadas += 1;
      return llamadas === 1 ? fallo('No se pudo consultar el estado', 500) : respuesta(estadoBase());
    }
    if (path === '/membresia/notificaciones') return respuesta({ notificaciones: [] });
    return respuesta({});
  });

  render(<Membresia />);
  expect(await screen.findByText('No se pudo consultar el estado')).toBeInTheDocument();
  fireEvent.click(screen.getByRole('button', { name: 'Reintentar' }));
  expect(await screen.findByText('Aún no tienes una membresía')).toBeInTheDocument();
  expect(llamadas).toBe(2);
});

test('la contratación redirige con init_point sin presentar éxito anticipado', async () => {
  configurarApi();
  render(<Membresia />);
  await screen.findByText('Aún no tienes una membresía');

  fireEvent.click(screen.getByRole('button', { name: 'Contratar Estándar' }));

  await waitFor(() => expect(redirigirA).toHaveBeenCalledWith(INIT_POINT));
  expect(apiFetch).toHaveBeenCalledWith('/membresia/suscribir', expect.objectContaining({
    method: 'POST',
    body: JSON.stringify({ plan_codigo: 'estandar' }),
  }));
  expect(sessionStorage.getItem(CLAVE_RETORNO)).not.toBeNull();
  expect(screen.queryByText(/contratación exitosa/i)).toBeNull();
});

test('creación fallida permite contratar de nuevo sin mostrar plan contratado ni cambio de plan', async () => {
  configurarApi({ estado: estadoBase(suscripcionCreacionFallida()) });
  render(<Membresia />);

  expect(await screen.findByText(/No hay una suscripción activa/)).toBeInTheDocument();
  expect(screen.queryByText('Plan contratado')).toBeNull();
  expect(screen.queryByText('Tu membresía actual')).toBeNull();
  expect(screen.queryByText(/Cambiar a/)).toBeNull();
  expect(screen.getAllByRole('button', { name: /Contratar/ })).toHaveLength(3);

  fireEvent.click(screen.getByRole('button', { name: 'Contratar Estándar' }));

  await waitFor(() => expect(redirigirA).toHaveBeenCalledWith(INIT_POINT));
  expect(apiFetch).toHaveBeenCalledWith('/membresia/suscribir', expect.objectContaining({
    method: 'POST',
    body: JSON.stringify({ plan_codigo: 'estandar' }),
  }));
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/cambiar-plan')).toBe(false);
});

test('un intento pendiente mantiene bloqueadas las contrataciones', async () => {
  const pendiente = Object.assign(suscripcionPendiente(), {
    estatus_cobro: 'en_proceso_creacion',
    fase_creacion: 'enviado_incierto',
  });
  configurarApi({ estado: estadoBase(pendiente) });
  render(<Membresia />);

  expect(await screen.findByText('Membresía en reconciliación')).toBeInTheDocument();
  const botones = screen.getAllByRole('button', { name: /Plan contratado|Cambiar a/ });
  expect(botones.length).toBeGreaterThan(0);
  expect(botones.every((boton) => boton.disabled)).toBe(true);
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/suscribir')).toBe(false);
});

test('botón Contratar reutiliza init_point de una suscripción pendiente sin crear otra', async () => {
  const pendiente = Object.assign(suscripcionPendiente(), { init_point: INIT_POINT });
  configurarApi({ estado: estadoBase(pendiente) });

  render(<Membresia />);

  expect(await screen.findByText('Pago pendiente de confirmación')).toBeInTheDocument();
  const boton = screen.getByRole('button', { name: 'Contratar Estándar' });
  expect(boton.disabled).toBe(false);
  fireEvent.click(boton);

  expect(redirigirA).toHaveBeenCalledWith(INIT_POINT);
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/suscribir')).toBe(false);
  expect(sessionStorage.getItem(CLAVE_RETORNO)).not.toBeNull();
});

test('un doble clic no genera dos solicitudes de contratación', async () => {
  let resolverSuscripcion;
  configurarApi({
    suscribir: () => new Promise((resolve) => {
      resolverSuscripcion = () => resolve(respuesta({ init_point: INIT_POINT }, 201));
    }),
  });

  render(<Membresia />);
  await screen.findByText('Aún no tienes una membresía');

  const boton = screen.getByRole('button', { name: 'Contratar Estándar' });
  fireEvent.click(boton);
  fireEvent.click(boton);

  await act(async () => {
    resolverSuscripcion();
  });

  const llamadasSuscribir = apiFetch.mock.calls.filter(([path]) => path === '/membresia/suscribir');
  expect(llamadasSuscribir).toHaveLength(1);
  expect(redirigirA).toHaveBeenCalledTimes(1);
});

test('un 409 al contratar muestra el conflicto y no redirige', async () => {
  configurarApi({ suscribir: () => fallo('Ya existe una suscripción en curso', 409) });
  render(<Membresia />);
  await screen.findByText('Aún no tienes una membresía');

  fireEvent.click(screen.getByRole('button', { name: 'Contratar Estándar' }));

  expect(await screen.findByText(/Ya hay una operación de suscripción en curso/)).toBeInTheDocument();
  expect(redirigirA).not.toHaveBeenCalled();
  expect(sessionStorage.getItem(CLAVE_RETORNO)).toBeNull();
});

test('el retorno consulta estado, sincroniza una vez y no asume aprobación', async () => {
  sessionStorage.setItem(CLAVE_RETORNO, JSON.stringify({ iniciado_en: Date.now() }));
  configurarApi({
    estado: estadoBase(suscripcionPendiente()),
    sincronizar: () => respuesta({ activado: false }),
  });

  render(<Membresia />);

  expect(await screen.findByText('Pago pendiente de confirmación')).toBeInTheDocument();
  await waitFor(() => {
    expect(apiFetch.mock.calls.filter(([path]) => path === '/membresia/sincronizar')).toHaveLength(1);
  });
  await waitFor(() => expect(sessionStorage.getItem(CLAVE_RETORNO)).toBeNull());
  expect(apiFetch.mock.calls.filter(([path]) => path === '/membresia/estado')).toHaveLength(2);
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/suscribir')).toBe(false);
  expect(screen.queryByText('Membresía al corriente')).toBeNull();
});

test('un error de red al consultar el estado conserva el marcador de retorno', async () => {
  sessionStorage.setItem(CLAVE_RETORNO, JSON.stringify({ iniciado_en: Date.now() }));
  let llamadasEstado = 0;
  apiFetch.mockImplementation(async (path) => {
    if (path === '/membresia/estado') {
      llamadasEstado += 1;
      if (llamadasEstado === 1) throw new Error('sin red');
      return respuesta(estadoBase());
    }
    if (path === '/membresia/notificaciones') return respuesta({ notificaciones: [] });
    return respuesta({});
  });

  render(<Membresia />);
  expect(await screen.findByText('sin red')).toBeInTheDocument();
  expect(sessionStorage.getItem(CLAVE_RETORNO)).not.toBeNull();

  fireEvent.click(screen.getByRole('button', { name: 'Reintentar' }));
  expect(await screen.findByText('Aún no tienes una membresía')).toBeInTheDocument();
  expect(sessionStorage.getItem(CLAVE_RETORNO)).toBeNull();
});

test('un error de sincronización permite reintentar sin crear otra suscripción', async () => {
  sessionStorage.setItem(CLAVE_RETORNO, JSON.stringify({ iniciado_en: Date.now() }));
  let intentosSincronizacion = 0;
  configurarApi({
    estado: estadoBase(suscripcionPendiente()),
    sincronizar: () => {
      intentosSincronizacion += 1;
      return intentosSincronizacion === 1
        ? fallo('Mercado Pago no respondió', 502)
        : respuesta({ activado: false });
    },
  });

  render(<Membresia />);
  expect(await screen.findByText(/Puedes reintentar la actualización sin contratar de nuevo/)).toBeInTheDocument();

  fireEvent.click(screen.getByRole('button', { name: 'Reintentar actualización' }));

  await waitFor(() => expect(intentosSincronizacion).toBe(2));
  await waitFor(() => expect(screen.queryByText(/Puedes reintentar la actualización sin contratar de nuevo/)).toBeNull());
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/suscribir')).toBe(false);
});

test('programar un cambio de plan no crea otra suscripción', async () => {
  const estado = estadoBase({
    suscripcion_id: 99,
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    mp_preapproval_id: 'pre-99',
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    estatus_cobro: 'al_corriente',
    estatus_acceso: 'activo',
    fase_creacion: 'confirmado',
    nivel_acceso: 'completo',
    fecha_proximo_cobro: '2026-12-28 17:00:00',
  });
  configurarApi({ estado });
  apiFetch.mockImplementation(async (path) => {
    if (path === '/membresia/estado') return respuesta(estado);
    if (path === '/membresia/notificaciones') return respuesta({ notificaciones: [] });
    if (path === '/membresia/cambiar-plan') {
      return respuesta({ operacion_id: 1, estatus: 'diferida', mensaje: 'Cambio programado para el próximo cobro.' }, 202);
    }
    return respuesta({});
  });

  render(<Membresia />);
  expect(await screen.findByText('Membresía al corriente')).toBeInTheDocument();

  fireEvent.click(screen.getByRole('button', { name: 'Cambiar a Crecimiento' }));
  fireEvent.click(screen.getByRole('button', { name: 'Confirmar cambio' }));

  await waitFor(() => {
    expect(apiFetch).toHaveBeenCalledWith('/membresia/cambiar-plan', expect.objectContaining({ method: 'POST' }));
  });
  const llamada = apiFetch.mock.calls.find(([path]) => path === '/membresia/cambiar-plan');
  expect(JSON.parse(llamada[1].body).plan_codigo).toBe('crecimiento');
  expect(await screen.findByText('Cambio programado para el próximo cobro.')).toBeInTheDocument();
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/suscribir')).toBe(false);
});

test('la tolerancia muestra el motivo y permite consultar el estado sin contratar', async () => {
  const estado = estadoBase({
    suscripcion_id: 99,
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    mp_preapproval_id: 'pre-99',
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    estatus_cobro: 'rechazado_en_tolerancia',
    estatus_acceso: 'activo',
    fase_creacion: 'confirmado',
    nivel_acceso: 'completo',
    ultimo_rechazo_motivo: 'cc_rejected_insufficient_amount',
    fecha_limite_tolerancia: '2026-12-03 15:00:00',
  });
  configurarApi({ estado });

  render(<Membresia />);
  expect(await screen.findByText('Periodo de tolerancia activo')).toBeInTheDocument();
  expect(screen.getByText(/intentos automáticos/)).toBeInTheDocument();

  fireEvent.click(screen.getByRole('button', { name: 'Actualizar estado de pago' }));

  await waitFor(() => {
    expect(apiFetch).toHaveBeenCalledWith('/membresia/sincronizar', { method: 'POST' });
  });
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/suscribir')).toBe(false);
});

test('la cancelación se solicita con token y muestra el estado pendiente', async () => {
  const estado = estadoBase({
    suscripcion_id: 99,
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    mp_preapproval_id: 'pre-99',
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    estatus_cobro: 'al_corriente',
    estatus_acceso: 'activo',
    fase_creacion: 'confirmado',
    nivel_acceso: 'completo',
    acceso_hasta: '2026-12-28 17:00:00',
  });
  configurarApi({ estado });
  apiFetch.mockImplementation(async (path, options) => {
    if (path === '/membresia/estado') return respuesta(estado);
    if (path === '/membresia/notificaciones') return respuesta({ notificaciones: [] });
    if (path === '/membresia/cancelar') {
      return respuesta({ operacion_id: 1, estatus: 'diferida', aplicada: false, mensaje: 'Confirmación pendiente.' }, 202);
    }
    return respuesta({});
  });

  render(<Membresia />);
  expect(await screen.findByText('Membresía al corriente')).toBeInTheDocument();

  fireEvent.click(screen.getByRole('button', { name: 'Cancelar suscripción' }));
  fireEvent.click(screen.getByRole('button', { name: 'Confirmar cancelación' }));

  await waitFor(() => {
    expect(apiFetch).toHaveBeenCalledWith('/membresia/cancelar', expect.objectContaining({ method: 'POST' }));
  });
  const llamada = apiFetch.mock.calls.find(([path]) => path === '/membresia/cancelar');
  expect(JSON.parse(llamada[1].body).token_idempotencia).toBeTruthy();
  expect(await screen.findByText('Confirmación pendiente.')).toBeInTheDocument();
});

test('un error al cancelar se muestra sin presentar éxito', async () => {
  const estado = estadoBase({
    mp_preapproval_id: 'pre-99',
    estatus_cobro: 'al_corriente',
    estatus_acceso: 'activo',
    fase_creacion: 'confirmado',
    nivel_acceso: 'completo',
    acceso_hasta: '2026-12-28 17:00:00',
  });
  configurarApi({ estado });
  apiFetch.mockImplementation(async (path) => {
    if (path === '/membresia/estado') return respuesta(estado);
    if (path === '/membresia/notificaciones') return respuesta({ notificaciones: [] });
    if (path === '/membresia/cancelar') return fallo('La suscripción ya está cancelada', 409);
    return respuesta({});
  });

  render(<Membresia />);
  expect(await screen.findByText('Membresía al corriente')).toBeInTheDocument();
  fireEvent.click(screen.getByRole('button', { name: 'Cancelar suscripción' }));
  fireEvent.click(screen.getByRole('button', { name: 'Confirmar cancelación' }));

  expect(await screen.findByText('La suscripción ya está cancelada')).toBeInTheDocument();
  expect(screen.queryByText('Membresía cancelada')).toBeNull();
});

test('un marcador de retorno vencido se descarta sin sincronizar', async () => {
  sessionStorage.setItem(CLAVE_RETORNO, JSON.stringify({ iniciado_en: Date.now() - 31 * 60 * 1000 }));
  configurarApi({ estado: estadoBase(suscripcionPendiente()) });

  render(<Membresia />);
  expect(await screen.findByText('Pago pendiente de confirmación')).toBeInTheDocument();
  expect(apiFetch.mock.calls.some(([path]) => path === '/membresia/sincronizar')).toBe(false);
  expect(sessionStorage.getItem(CLAVE_RETORNO)).toBeNull();
});

test('un cambio programado no muestra el precio nuevo como precio contratado', async () => {
  const suscripcion = Object.assign(suscripcionPendiente(), {
    estatus_cobro: 'al_corriente',
    estatus_acceso: 'activo',
    fase_creacion: 'confirmado',
    nivel_acceso: 'completo',
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    plan_programado_id: 2,
    plan_programado_codigo: 'crecimiento',
    plan_programado_nombre: 'Crecimiento',
    monto_acordado: 699,
    moneda_acordada: 'MXN',
    cambio_monto: 699,
    cambio_moneda: 'MXN',
    cambio_estatus: 'diferida',
    cambio_fecha_estimada: '2026-12-28 17:00:00',
    fecha_proximo_cobro: '2026-12-28 17:00:00',
  });
  configurarApi({ estado: estadoBase(suscripcion) });

  render(<Membresia />);
  expect(await screen.findByText('Membresía al corriente')).toBeInTheDocument();
  expect(screen.getAllByText('Pendiente de confirmación').length).toBeGreaterThan(0);

  const contratado = screen.getByLabelText('Plan contratado');
  expect(within(contratado).getByText('Precio contratado').nextElementSibling).toHaveTextContent('$499 / mes');
  expect(within(contratado).getByText('Plan').nextElementSibling).toHaveTextContent('Estándar');
  expect(within(contratado).getByText('Pacientes activos incluidos').nextElementSibling).toHaveTextContent('50');
  expect(within(contratado).getByText('Espacio incluido').nextElementSibling).toHaveTextContent('5 GB');
  expect(within(contratado).getByText('Próximo cobro').nextElementSibling).toHaveTextContent('2026');

  const proximo = screen.getByLabelText('Próximo plan programado');
  expect(within(proximo).getByText('Precio del próximo plan').nextElementSibling).toHaveTextContent('$699 / mes');
  expect(within(proximo).getByText('Pacientes activos incluidos').nextElementSibling).toHaveTextContent('100');
  expect(within(proximo).getByText('Espacio incluido').nextElementSibling).toHaveTextContent('10 GB');
  expect(within(proximo).getByText('Estado del cambio').nextElementSibling).toHaveTextContent('Pendiente de confirmación');
});

test('después de cancelar no aparece el próximo plan programado', async () => {
  const suscripcion = Object.assign(suscripcionPendiente(), {
    estatus_cobro: 'cancelada',
    estatus_acceso: 'activo_con_cancelacion',
    nivel_acceso: 'completo',
    plan_codigo: 'estandar',
    plan_nombre: 'Estándar',
    plan_programado_id: null,
    plan_programado_codigo: null,
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    fecha_proximo_cobro: '2026-12-28 17:00:00',
    acceso_hasta: '2026-12-28 17:00:00',
  });
  configurarApi({ estado: estadoBase(suscripcion) });

  render(<Membresia />);
  expect(await screen.findByText('Membresía cancelada')).toBeInTheDocument();
  expect(screen.queryByLabelText('Próximo plan programado')).toBeNull();

  const contratado = screen.getByLabelText('Plan contratado');
  expect(within(contratado).getByText('Precio contratado').nextElementSibling).toHaveTextContent('$499 / mes');
  expect(within(contratado).getByText('Próximo cobro').nextElementSibling).toHaveTextContent('2026');
});
