import { useEffect, useState } from 'react';
import { apiJson } from '@calorix/shared';

const camposEditables = [
  { clave: 'nombre_completo', etiqueta: 'Nombre completo', tipo: 'text' },
  { clave: 'telefono', etiqueta: 'Teléfono', tipo: 'text' },
  { clave: 'correo', etiqueta: 'Correo electrónico', tipo: 'email' },
  { clave: 'estatura_cm', etiqueta: 'Estatura (cm)', tipo: 'number' },
];

function Perfil() {
  const [perfil, setPerfil] = useState(null);
  const [formulario, setFormulario] = useState({});
  const [cargando, setCargando] = useState(true);
  const [guardando, setGuardando] = useState(false);
  const [error, setError] = useState('');
  const [mensaje, setMensaje] = useState('');

  useEffect(() => {
    let activo = true;
    apiJson('/mi/perfil')
      .then((datos) => {
        if (!activo) return;
        setPerfil(datos);
        setFormulario({
          nombre_completo: datos.nombre_completo || '',
          telefono: datos.telefono || '',
          correo: datos.correo || '',
          estatura_cm: datos.estatura_cm || '',
        });
        setCargando(false);
      })
      .catch((fallo) => {
        if (!activo) return;
        setError(fallo.message);
        setCargando(false);
      });
    return () => { activo = false; };
  }, []);

  async function guardar(evento) {
    evento.preventDefault();
    setError('');
    setMensaje('');
    setGuardando(true);
    try {
      await apiJson('/mi/perfil', {
        method: 'PUT',
        body: JSON.stringify(formulario),
      });
      setMensaje('Tus datos se actualizaron correctamente.');
    } catch (fallo) {
      setError(fallo.message);
    } finally {
      setGuardando(false);
    }
  }

  if (cargando) return <section className="paciente-panel">Cargando tu perfil...</section>;
  if (!perfil) return <section className="paciente-panel error">{error}</section>;

  return (
    <section className="paciente-panel">
      <h1>Mi perfil</h1>
      <p className="paciente-intro">Consulta y actualiza tus datos de contacto y antenómetricos.</p>

      <dl className="paciente-datos">
        <div><dt>Expediente</dt><dd>{perfil.codigo_expediente}</dd></div>
        <div><dt>Fecha de nacimiento</dt><dd>{perfil.fecha_nacimiento || '—'}</dd></div>
        <div><dt>Sexo biológico</dt><dd>{perfil.sexo_biologico || '—'}</dd></div>
        <div><dt>Estatus</dt><dd>{perfil.estatus_paciente}</dd></div>
      </dl>

      <form onSubmit={guardar} className="paciente-formulario">
        {camposEditables.map((campo) => (
          <label key={campo.clave}>
            {campo.etiqueta}
            <input
              type={campo.tipo}
              value={formulario[campo.clave] ?? ''}
              onChange={(evento) => setFormulario((anterior) => ({
                ...anterior,
                [campo.clave]: evento.target.value,
              }))}
            />
          </label>
        ))}

        {mensaje && <p className="paciente-aviso ok">{mensaje}</p>}
        {error && <p className="paciente-aviso error">{error}</p>}

        <button type="submit" disabled={guardando}>
          {guardando ? 'Guardando...' : 'Guardar cambios'}
        </button>
      </form>
    </section>
  );
}

export default Perfil;
