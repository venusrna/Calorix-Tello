import { useEffect, useState } from "react";
import {
  API_URL,
  apiFetch,
  clearSession,
  getToken,
  LOGOUT_EVENT,
  setSession,
  UNAUTHORIZED_EVENT,
} from "../../config/api";
import "./AuthGate.css";

const RUTAS_POR_ROL = {
  paciente: "/paciente",
  nutriologa: "/consultorio",
  admin: "/admin",
};

function dirigirPorRol(usuario) {
  const destino = RUTAS_POR_ROL[usuario && usuario.rol];
  if (!destino) return;

  const actual = window.location.pathname.replace(/\/+$/, "") || "/";
  const objetivo = destino.replace(/\/+$/, "") || "/";
  if (actual === objetivo || actual.startsWith(objetivo + "/")) return;

  window.location.replace(objetivo + "/");
}

function AuthGate({ children, permitirSetup = true }) {
  const [estado, setEstado] = useState("cargando");
  const [correo, setCorreo] = useState("");
  const [password, setPassword] = useState("");
  const [nombreCompleto, setNombreCompleto] = useState("");
  const [confirmacion, setConfirmacion] = useState("");
  const [error, setError] = useState("");
  const [enviando, setEnviando] = useState(false);

  useEffect(() => {
    let activo = true;

    async function inicializar() {
      try {
        const respuesta = await fetch(`${API_URL}/auth/status`);
        const estadoAuth = await respuesta.json().catch(() => ({}));
        if (!activo) return;

        if (estadoAuth.needsSetup && permitirSetup) {
          setEstado("setup");
          return;
        }

        if (getToken()) {
          const verificar = await apiFetch("/auth/me");
          if (verificar.ok) {
            const datos = await verificar.json();
            if (!activo) return;
            setSession(getToken(), datos.usuario);
            dirigirPorRol(datos.usuario);
            setEstado("listo");
            return;
          }
          clearSession();
        }

        setEstado("login");
      } catch (errorDeRed) {
        if (activo) {
          setError("No se pudo conectar con la API. Revisa que el servidor esté encendido.");
          setEstado("login");
        }
      }
    }

    function mostrarLogin() {
      clearSession();
      setError("Tu sesión expiró. Inicia sesión nuevamente.");
      setEstado("login");
    }

    function cerrarSesion() {
      clearSession();
      setCorreo("");
      setPassword("");
      setError("");
      setEstado("login");
    }

    inicializar();
    window.addEventListener(UNAUTHORIZED_EVENT, mostrarLogin);
    window.addEventListener(LOGOUT_EVENT, cerrarSesion);

    return () => {
      activo = false;
      window.removeEventListener(UNAUTHORIZED_EVENT, mostrarLogin);
      window.removeEventListener(LOGOUT_EVENT, cerrarSesion);
    };
  }, []);

  async function handleSubmit(evento) {
    evento.preventDefault();
    setError("");

    if (estado === "setup" && password !== confirmacion) {
      setError("Las contraseñas no coinciden.");
      return;
    }

    setEnviando(true);
    try {
      const esSetup = estado === "setup";
      const cuerpo = esSetup
        ? {
            nombre_completo: nombreCompleto.trim(),
            correo: correo.trim().toLowerCase(),
            password,
          }
        : { correo: correo.trim().toLowerCase(), password };

      const respuesta = await fetch(`${API_URL}/auth/${esSetup ? "setup" : "login"}`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(cuerpo),
      });
      const datos = await respuesta.json().catch(() => ({}));

      if (!respuesta.ok) {
        throw new Error(datos.error || "No se pudo completar la solicitud.");
      }

      setSession(datos.token, datos.usuario);
      dirigirPorRol(datos.usuario);
      setPassword("");
      setConfirmacion("");
      setEstado("listo");
    } catch (errorDeEnvio) {
      setError(errorDeEnvio.message || "Error inesperado.");
    } finally {
      setEnviando(false);
    }
  }

  if (estado === "cargando") {
    return (
      <div className="auth-pantalla">
        <div className="auth-tarjeta">
          <div className="auth-logo">CALORIX</div>
          <p>Verificando sesión...</p>
        </div>
      </div>
    );
  }

  if (estado === "listo") {
    return children;
  }

  const esSetup = estado === "setup";

  return (
    <div className="auth-pantalla">
      <form className="auth-tarjeta" onSubmit={handleSubmit}>
        <div className="auth-logo">CALORIX</div>
        <h1>{esSetup ? "Configuración inicial" : "Iniciar sesión"}</h1>
        <p className="auth-subtitulo">
          {esSetup
            ? "Crea la cuenta de la nutrióloga administradora del consultorio."
            : "Accede al consultorio de nutrición integral."}
        </p>

        {esSetup && (
          <label>
            Nombre completo
            <input
              type="text"
              value={nombreCompleto}
              onChange={(evento) => setNombreCompleto(evento.target.value)}
              autoComplete="name"
              required
            />
          </label>
        )}

        <label>
          Correo electrónico
          <input
            type="email"
            value={correo}
            onChange={(evento) => setCorreo(evento.target.value)}
            autoComplete="email"
            required
          />
        </label>

        <label>
          Contraseña
          <input
            type="password"
            value={password}
            onChange={(evento) => setPassword(evento.target.value)}
            autoComplete={esSetup ? "new-password" : "current-password"}
            minLength={esSetup ? 6 : undefined}
            required
          />
        </label>

        {esSetup && (
          <>
            <label>
              Confirmar contraseña
              <input
                type="password"
                value={confirmacion}
                onChange={(evento) => setConfirmacion(evento.target.value)}
                autoComplete="new-password"
                minLength={6}
                required
              />
            </label>
          </>
        )}

        {error && <p className="auth-error" role="alert">{error}</p>}

        <button className="auth-boton" type="submit" disabled={enviando}>
          {enviando
            ? "Procesando..."
            : esSetup
              ? "Crear cuenta inicial"
              : "Entrar"}
        </button>
      </form>
    </div>
  );
}

export default AuthGate;
