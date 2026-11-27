export const API_URL = (process.env.REACT_APP_API_URL || "/api").replace(/\/$/, "");

const TOKEN_KEY = "calorix_token";
const USER_KEY = "calorix_usuario";
export const UNAUTHORIZED_EVENT = "calorix:unauthorized";
export const LOGOUT_EVENT = "calorix:logout";

function safeStorage() {
  try {
    return window.localStorage;
  } catch (error) {
    return null;
  }
}

export function getToken() {
  const storage = safeStorage();
  return storage ? storage.getItem(TOKEN_KEY) : null;
}

export function getUsuario() {
  const storage = safeStorage();
  if (!storage) return null;
  try {
    const raw = storage.getItem(USER_KEY);
    return raw ? JSON.parse(raw) : null;
  } catch (error) {
    return null;
  }
}

export function setSession(token, usuario) {
  const storage = safeStorage();
  if (!storage) return;
  if (token) storage.setItem(TOKEN_KEY, token);
  else storage.removeItem(TOKEN_KEY);
  if (usuario) storage.setItem(USER_KEY, JSON.stringify(usuario));
  else storage.removeItem(USER_KEY);
}

export function clearSession() {
  setSession(null, null);
}

export async function apiFetch(path, options = {}) {
  const headers = new Headers(options.headers || {});
  const token = getToken();
  if (token) headers.set("Authorization", `Bearer ${token}`);
  if (options.body && !headers.has("Content-Type")) {
    headers.set("Content-Type", "application/json");
  }

  const url = `${API_URL}${path.startsWith("/") ? path : `/${path}`}`;
  const response = await fetch(url, { ...options, headers });

  if (response.status === 401 && !url.includes("/auth/")) {
    clearSession();
    window.dispatchEvent(new CustomEvent(UNAUTHORIZED_EVENT));
  }

  return response;
}

export function toNullableNumber(value) {
  if (value === undefined || value === null || value === "") return null;
  const numero = Number(value);
  return Number.isFinite(numero) ? numero : null;
}

export async function leerRespuesta(response) {
  let datos = null;
  try {
    const texto = await response.text();
    if (texto) datos = JSON.parse(texto);
  } catch (error) {
    datos = null;
  }

  if (!response.ok) {
    const mensaje =
      (datos && (datos.error || datos.mensaje)) ||
      `Error ${response.status}${response.statusText ? `: ${response.statusText}` : ""}`;
    throw new Error(mensaje);
  }

  if (datos === null) {
    throw new Error("El servidor devolvió una respuesta inesperada.");
  }

  return datos;
}

export async function apiJson(path, options = {}) {
  return leerRespuesta(await apiFetch(path, options));
}

export default API_URL;
