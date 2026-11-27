import {
  apiFetch,
  clearSession,
  getToken,
  leerRespuesta,
  setSession,
  toNullableNumber,
} from "./config/api";
import { formatDateLocal } from "./config/format";

class HeadersMock {
  constructor(init = {}) {
    this.valores = { ...init };
  }
  set(clave, valor) {
    this.valores[clave] = valor;
  }
  has(clave) {
    return Object.prototype.hasOwnProperty.call(this.valores, clave);
  }
  get(clave) {
    return this.valores[clave] || null;
  }
}

beforeEach(() => {
  global.Headers = HeadersMock;
  clearSession();
  global.fetch = jest.fn(() => Promise.resolve({ status: 200, ok: true }));
});

afterEach(() => {
  clearSession();
  jest.clearAllMocks();
});

test("apiFetch agrega el token Bearer y usa la base /api", async () => {
  setSession("token-de-prueba", { usuario_id: 1 });

  await apiFetch("/pacientes");

  const [url, options] = global.fetch.mock.calls[0];
  expect(url).toBe("/api/pacientes");
  expect(options.headers.get("Authorization")).toBe("Bearer token-de-prueba");
  expect(getToken()).toBe("token-de-prueba");
});

test("apiFetch cierra la sesión cuando la API responde 401", async () => {
  setSession("token-vencido", { usuario_id: 1 });
  global.fetch.mockResolvedValueOnce({ status: 401, ok: false });

  await apiFetch("/pacientes");

  expect(getToken()).toBeNull();
});

test("leerRespuesta usa el mensaje limpio del servidor", async () => {
  const respuesta = {
    ok: false,
    status: 400,
    statusText: "Bad Request",
    text: () => Promise.resolve(JSON.stringify({ error: "Monto inválido" })),
  };

  await expect(leerRespuesta(respuesta)).rejects.toThrow("Monto inválido");
});

test("leerRespuesta rechaza respuestas que no son JSON", async () => {
  const respuesta = {
    ok: true,
    status: 200,
    text: () => Promise.resolve("<html>error</html>"),
  };

  await expect(leerRespuesta(respuesta)).rejects.toThrow("respuesta inesperada");
});

test("toNullableNumber conserva el cero y descarta valores inválidos", () => {
  expect(toNullableNumber(0)).toBe(0);
  expect(toNullableNumber("0")).toBe(0);
  expect(toNullableNumber("")).toBeNull();
  expect(toNullableNumber("abc")).toBeNull();
});

test("formatDateLocal no aplica desplazamiento UTC a fechas YYYY-MM-DD", () => {
  expect(formatDateLocal("2026-11-25")).toBe("25/11/2026");
  expect(formatDateLocal("2026-11-25", false)).toBe("25/11");
});
