import { useCallback, useEffect, useState } from 'react';
import { apiJson } from '@calorix/shared';

function FilaCuenta({ usuario, alGuardar }) {
  const [formulario, setFormulario] = useState({
    nombre_completo: usuario.nombre_completo || '',
    correo: usuario.correo || '',
    rol: usuario.rol,
    activo: usuario.activo ? 1 : 0,
  });
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  async function guardar() {
    try {
      setError('');
      await apiJson('/admin/usuarios/' + usuario.usuario_id, {
        method: 'PUT',
        body: JSON.stringify(formulario),
      });
      alGuardar();
    } catch (fallo) {
      setError(fallo.message);
    }
  }

  async function cambiarPassword() {
    try {
      setError('');
      await apiJson('/admin/usuarios/' + usuario.usuario_id + '/password', {
        method: 'POST',
        body: JSON.stringify({ password }),
      });
      setPassword('');
    } catch (fallo) {
      setError(fallo.message);
    }
  }

  return (
    <tr>
      <td><input value={formulario.nombre_completo} onChange={(e) => setFormulario({ ...formulario, nombre_completo: e.target.value })} /></td>
      <td><input value={formulario.correo} onChange={(e) => setFormulario({ ...formulario, correo: e.target.value })} /></td>
      <td>
        <select value={formulario.rol} onChange={(e) => setFormulario({ ...formulario, rol: e.target.value })}>
          <option value="admin">admin</option>
          <option value="nutriologa">nutriologa</option>
          <option value="paciente">paciente</option>
        </select>
      </td>
      <td>
        <select value={formulario.activo} onChange={(e) => setFormulario({ ...formulario, activo: Number(e.target.value) })}>
          <option value={1}>Sí</option>
          <option value={0}>No</option>
        </select>
      </td>
      <td><button type="button" onClick={guardar}>Guardar</button></td>
      <td>
        <input type="password" placeholder="Nueva contraseña" minLength={8} value={password} onChange={(e) => setPassword(e.target.value)} />
        <button type="button" onClick={cambiarPassword} disabled={password.length < 8}>Cambiar</button>
      </td>
      {error && <td className="admin-aviso error">{error}</td>}
    </tr>
  );
}

function Cuentas() {
  const [usuarios, setUsuarios] = useState([]);
  const [error, setError] = useState('');

  const cargar = useCallback(() => {
    apiJson('/admin/usuarios')
      .then(setUsuarios)
      .catch((fallo) => setError(fallo.message));
  }, []);

  useEffect(() => { cargar(); }, [cargar]);

  return (
    <section className="admin-panel">
      <h1>Cuentas</h1>
      <p className="admin-intro">Gestión de roles, estatus y contraseñas. El propio rol no se puede cambiar a sí mismo.</p>

      {error && <p className="admin-aviso error">{error}</p>}

      <div className="admin-tabla">
        <table>
          <thead>
            <tr><th>Nombre</th><th>Correo</th><th>Rol</th><th>Activo</th><th>Datos</th><th>Contraseña</th></tr>
          </thead>
          <tbody>
            {usuarios.map((usuario) => (
              <FilaCuenta key={usuario.usuario_id} usuario={usuario} alGuardar={cargar} />
            ))}
          </tbody>
        </table>
      </div>
    </section>
  );
}

export default Cuentas;
