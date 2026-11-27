import { useCallback, useEffect, useState } from 'react';
import { apiJson, formatDateLocal } from '@calorix/shared';

function Nutriologas() {
  const [usuarios, setUsuarios] = useState([]);
  const [formulario, setFormulario] = useState({ nombre_completo: '', correo: '', password: '' });
  const [error, setError] = useState('');
  const [mensaje, setMensaje] = useState('');
  const [enviando, setEnviando] = useState(false);

  const cargar = useCallback(() => {
    apiJson('/admin/usuarios')
      .then((datos) => setUsuarios(datos.filter((u) => u.rol === 'nutriologa')))
      .catch((fallo) => setError(fallo.message));
  }, []);

  useEffect(() => { cargar(); }, [cargar]);

  async function crear(evento) {
    evento.preventDefault();
    setError('');
    setMensaje('');
    setEnviando(true);
    try {
      const respuesta = await apiJson('/admin/nutriologas', {
        method: 'POST',
        body: JSON.stringify(formulario),
      });
      setMensaje(respuesta.mensaje);
      setFormulario({ nombre_completo: '', correo: '', password: '' });
      cargar();
    } catch (fallo) {
      setError(fallo.message);
    } finally {
      setEnviando(false);
    }
  }

  async function alternar(usuario) {
    try {
      setError('');
      await apiJson('/admin/usuarios/' + usuario.usuario_id, {
        method: 'PUT',
        body: JSON.stringify({ activo: usuario.activo ? 0 : 1 }),
      });
      cargar();
    } catch (fallo) {
      setError(fallo.message);
    }
  }

  return (
    <section className="admin-panel">
      <h1>Nutriólogas</h1>
      <p className="admin-intro">Alta y activación de cuentas con rol nutrióloga.</p>

      {error && <p className="admin-aviso error">{error}</p>}
      {mensaje && <p className="admin-aviso ok">{mensaje}</p>}

      <form onSubmit={crear} className="admin-formulario">
        <label>Nombre completo
          <input value={formulario.nombre_completo} onChange={(e) => setFormulario({ ...formulario, nombre_completo: e.target.value })} required />
        </label>
        <label>Correo
          <input type="email" value={formulario.correo} onChange={(e) => setFormulario({ ...formulario, correo: e.target.value })} required />
        </label>
        <label>Contraseña (mínimo 8 caracteres)
          <input type="password" minLength={8} value={formulario.password} onChange={(e) => setFormulario({ ...formulario, password: e.target.value })} required />
        </label>
        <button type="submit" disabled={enviando}>{enviando ? 'Creando...' : 'Crear nutrióloga'}</button>
      </form>

      <div className="admin-tabla">
        <table>
          <thead><tr><th>Nombre</th><th>Correo</th><th>Alta</th><th>Activo</th><th></th></tr></thead>
          <tbody>
            {usuarios.map((usuario) => (
              <tr key={usuario.usuario_id}>
                <td>{usuario.nombre_completo}</td>
                <td>{usuario.correo}</td>
                <td>{formatDateLocal(usuario.creado_en)}</td>
                <td>{usuario.activo ? 'Sí' : 'No'}</td>
                <td><button type="button" onClick={() => alternar(usuario)}>{usuario.activo ? 'Desactivar' : 'Activar'}</button></td>
              </tr>
            ))}
          </tbody>
        </table>
        {usuarios.length === 0 && <p>No hay cuentas de nutrióloga registradas.</p>}
      </div>
    </section>
  );
}

export default Nutriologas;
