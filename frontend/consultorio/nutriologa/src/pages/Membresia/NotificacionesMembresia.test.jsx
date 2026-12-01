import '@testing-library/jest-dom';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { apiFetch, leerRespuesta } from '@calorix/shared';
import NotificacionesMembresia from './NotificacionesMembresia';

jest.mock('@calorix/shared', () => ({
  apiFetch: jest.fn(),
  leerRespuesta: jest.fn(),
}));

const NOTIFICACION = {
  notificacion_id: 7,
  tipo: 'pago_confirmado',
  titulo: 'Pago confirmado',
  mensaje: 'Calorix confirmó tu pago.',
  datos: null,
  leida_en: null,
  creado_en: '2026-11-28 16:00:00',
};

beforeEach(() => {
  apiFetch.mockReset();
  leerRespuesta.mockReset();
  leerRespuesta.mockImplementation(async (respuestaHttp) => {
    if (respuestaHttp.error) throw new Error(respuestaHttp.error);
    return respuestaHttp.datos;
  });
});

test('consulta las notificaciones y permite marcarlas como leídas', async () => {
  apiFetch.mockImplementation(async (path, options) => {
    if (path === '/membresia/notificaciones') {
      return { status: 200, datos: { notificaciones: [NOTIFICACION] } };
    }
    if (path === '/membresia/notificaciones/7/leida') {
      return { status: 200, datos: { mensaje: 'Notificación marcada como leída', notificacion_id: 7 } };
    }
    return { status: 200, datos: {} };
  });

  render(<NotificacionesMembresia />);

  expect(await screen.findByText('Calorix confirmó tu pago.')).toBeInTheDocument();
  expect(screen.getByText('1 sin leer')).toBeInTheDocument();

  fireEvent.click(screen.getByRole('button', { name: 'Marcar como leída' }));

  await waitFor(() => {
    expect(apiFetch).toHaveBeenCalledWith('/membresia/notificaciones/7/leida', { method: 'PUT' });
  });
  await waitFor(() => expect(screen.getByText('No tienes notificaciones sin leer')).toBeInTheDocument());
  expect(screen.queryByRole('button', { name: 'Marcar como leída' })).toBeNull();
});

test('un error al consultar se muestra y el botón Actualizar permite reintentar', async () => {
  let llamadas = 0;
  apiFetch.mockImplementation(async () => {
    llamadas += 1;
    if (llamadas === 1) return { status: 500, error: 'No se pudieron consultar las notificaciones' };
    return { status: 200, datos: { notificaciones: [] } };
  });

  render(<NotificacionesMembresia />);

  expect(await screen.findByText('No se pudieron consultar las notificaciones')).toBeInTheDocument();
  fireEvent.click(screen.getByRole('button', { name: 'Actualizar' }));

  await waitFor(() => expect(screen.queryByText('No se pudieron consultar las notificaciones')).toBeNull());
  expect(await screen.findByText('Todavía no hay notificaciones de tu membresía.')).toBeInTheDocument();
});
