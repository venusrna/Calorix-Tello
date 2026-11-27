import { useState } from 'react';
import { apiJson } from '@calorix/shared';

const inicial = {
  nombre_completo: '',
  correo: '',
  password: '',
  fecha_nacimiento: '',
  sexo_biologico: '',
  estatura_cm: '',
  telefono: '',
  codigo_expediente: '',
};

function Pacientes() {
  const [formulario, setFormulario] = useState(inicial);
  const [error, setError] = useState('');
  const [mensaje, setMensaje] = useState('');
  const [enviando, setEnviando] = useState(false);

  async function crear(evento) {
    evento.preventDefault();
    setError('');
    setMensaje('');
    setEnviando(true);
    try {
      const respuesta = await apiJson('/admin/pacientes', {
        method: 'POST',
        body: JSON.stringify(formulario),
      });
      setMensaje(respuesta.mensaje + ' Expediente: ' + respuesta.codigo_expediente);
      setFormulario(inicial);
    } catch (fallo) {
      setError(fallo.message);
    } finally {
      setEnviando(false);
    }
  }

  return (
    <section className="admin-panel">
      <h1>Alta de pacientes</h1>
      <p className="admin-intro">Crea la cuenta y el expediente vinculado para que el paciente pueda acceder a su área.</p>

      {error && <p className="admin-aviso error">{error}</p>}
      {mensaje && <p className="admin-aviso ok">{mensaje}</p>}

      <form onSubmit={crear} className="admin-formulario">
        {Object.keys(inicial).map((clave) => (
          <label key={clave}>
            {clave.replace(/_/g, ' ')}
            <input
              type={clave === 'password' ? 'password' : clave === 'estatura_cm' ? 'number' : clave === 'correo' ? 'email' : 'text'}
              minLength={clave === 'password' ? 8 : undefined}
              value={formulario[clave]}
              onChange={(e) => setFormulario({ ...formulario, [clave]: e.target.value })}
              required={clave !== 'telefono' && clave !== 'codigo_expediente'}
            />
          </label>
        ))}
        <button type="submit" disabled={enviando}>{enviando ? 'Creando...' : 'Crear paciente'}</button>
      </form>
    </section>
  );
}

export default Pacientes;
