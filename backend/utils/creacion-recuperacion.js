const crypto = require('crypto');
const db = require('../db');
const mp = require('./mercadopago');
const eventos = require('./membresia-eventos');
const { conBloqueoUsuario } = require('./membresia-cobros');
const entorno = require('./entorno');

function enteroPositivo(valor, defecto) {
  const numero = Number(valor);
  return Number.isInteger(numero) && numero > 0 ? numero : defecto;
}

const MAX_PAGINAS = enteroPositivo(process.env.MP_CREACION_SEARCH_MAX_PAGES, 10);
const MAX_VERIFICACIONES = enteroPositivo(process.env.MP_CREACION_MAX_VERIFICACIONES, 5);
const BACKOFF = [60, 300, 900, 3600, 21600];
const CAMPOS_ERROR_MP = ['message', 'error', 'error_code', 'code', 'status'];

function redactarTextoMP(valor) {
  return String(valor)
    .replace(/\b(?:APP_USR|TEST)-[A-Za-z0-9-]+\b/gi, '<token>')
    .replace(/Bearer\s+\S+/gi, 'Bearer <redactado>')
    .replace(/\b(access_token|client_secret|secret|token|password|authorization|api_key)\s*[:=]\s*(?!Bearer\b)[^\s,;'"<>]+/gi, '$1=<redactado>')
    .replace(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi, '<correo>')
    .replace(/(?:https?:\/\/|www\.)[^\s'"<>]+/gi, '<url>')
    .replace(/(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?::\d+)?(?:\/[^\s'"<>]*)?/gi, '<host>')
    .replace(/(?:localhost|127\.0\.0\.1)(?::\d+)?(?:\/[^\s'"<>]*)?/gi, '<host>')
    .replace(/\b(?=[A-Za-z0-9_-]{20,}\b)(?=[A-Za-z0-9_-]*\d)[A-Za-z0-9_-]+\b/g, '<id>')
    .slice(0, 2000);
}

function redactarCodigoMP(valor) {
  return redactarTextoMP(valor).slice(0, 80);
}

function resumenErrorMP(error) {
  const datos = error && error.datos && typeof error.datos === 'object' ? error.datos : null;
  const resumen = {};

  if (datos) {
    for (const clave of CAMPOS_ERROR_MP) {
      const valor = datos[clave];
      if (valor === undefined || valor === null) continue;
      resumen[clave] = ['error_code', 'code', 'status'].includes(clave)
        ? redactarCodigoMP(valor)
        : redactarTextoMP(valor);
    }
    if (Array.isArray(datos.cause)) {
      resumen.cause = datos.cause
        .map((causa) => causa && causa.code)
        .filter(Boolean)
        .map(redactarCodigoMP)
        .slice(0, 5);
    }
  }

  const mensajeBase = error && error.message ? redactarTextoMP(error.message) : '';
  const detalle = Object.keys(resumen).length ? `${mensajeBase} | ${JSON.stringify(resumen)}` : mensajeBase;
  const codigo = datos && (datos.error_code || datos.code) ? redactarCodigoMP(datos.error_code || datos.code) : null;

  return { codigo, mensaje: detalle.slice(0, 2000) };
}

async function crearIntentoEnTransaccion(conexion, suscripcionId, usuarioId, externalReference, body) {
  const tokenSolicitud = crypto.randomUUID();
  const [resultado] = await conexion.query(
    `INSERT INTO membresia_creacion_intentos
     (suscripcion_id, usuario_id, external_reference, token_solicitud, estatus, evidencia)
     VALUES (?, ?, ?, ?, 'preparado', ?)`,
    [suscripcionId, usuarioId, externalReference, tokenSolicitud, JSON.stringify({ body })]
  );
  const intentoId = resultado.insertId;
  await conexion.query(
    `UPDATE membresia_suscripciones
     SET fase_creacion = 'preparado', intento_actual_id = ?
     WHERE suscripcion_id = ?`,
    [intentoId, suscripcionId]
  );
  return intentoId;
}

async function reintentarCreacion(intentoId) {
  const [filas] = await db.query(
    `SELECT intento_id, suscripcion_id, usuario_id, external_reference, estatus, evidencia
     FROM membresia_creacion_intentos
     WHERE intento_id = ? LIMIT 1`,
    [intentoId]
  );
  const intento = filas[0];
  if (!intento) throw new Error('Intento de creación no encontrado');
  if (intento.estatus !== 'preparado') {
    return { reenviada: false, motivo: 'no_estado_preparado' };
  }

  let body;
  try {
    body = JSON.parse(intento.evidencia || '{}').body;
  } catch (error) {
    throw new Error('No se pudo recuperar el cuerpo de la solicitud');
  }
  if (!body || !body.external_reference || body.external_reference !== intento.external_reference) {
    throw new Error('El cuerpo recuperado no coincide con la referencia local');
  }

  await marcarEnviado(intentoId);
  try {
    const respuesta = await mp.crearSuscripcion(body);
    if (!respuesta || !respuesta.id || !respuesta.init_point) {
      throw new Error('Respuesta inválida de Mercado Pago');
    }
    const confirmado = await confirmarIntento(intentoId, respuesta);
    return { reenviada: true, ...confirmado };
  } catch (error) {
    await registrarError(intentoId, error).catch(() => {});
    await db.query(
      `UPDATE membresia_creacion_intentos
       SET siguiente_verificacion_en = DATE_ADD(NOW(), INTERVAL 60 SECOND)
       WHERE intento_id = ? AND estatus = 'enviado_incierto'`,
      [intentoId]
    ).catch(() => {});
    throw error;
  }
}

async function marcarEnviado(intentoId) {
  const [filas] = await db.query(
    `SELECT i.suscripcion_id, s.usuario_id
     FROM membresia_creacion_intentos i
     JOIN membresia_suscripciones s ON s.suscripcion_id = i.suscripcion_id
     WHERE i.intento_id = ? LIMIT 1`,
    [intentoId]
  );
  if (!filas.length) throw new Error('Intento de creación no encontrado');
  await db.query(
    `UPDATE membresia_creacion_intentos
     SET estatus = 'enviado_incierto', enviado_en = NOW()
     WHERE intento_id = ?`,
    [intentoId]
  );
  await db.query(
    `UPDATE membresia_suscripciones
     SET fase_creacion = 'enviado_incierto', estatus_cobro = 'reconciliar_creacion'
     WHERE suscripcion_id = ?`,
    [filas[0].suscripcion_id]
  );
}

async function registrarError(intentoId, error) {
  const status = error && error.status ? String(error.status) : null;
  const resumen = resumenErrorMP(error);
  await db.query(
    `UPDATE membresia_creacion_intentos
     SET http_status = ?, mp_error_code = ?, mp_error_message = ?, ultima_verificacion_en = NOW()
     WHERE intento_id = ? AND estatus = 'enviado_incierto'`,
    [status, resumen.codigo, resumen.mensaje, intentoId]
  );
}

async function buscarPorReferencia(correo, reference) {
  const coincidencias = [];
  let offset = 0;
  const limit = 50;
  let paginas = 0;

  while (paginas < MAX_PAGINAS) {
    const datos = await mp.buscarSuscripciones({ payer_email: correo, limit, offset });
    const resultados = datos && Array.isArray(datos.results) ? datos.results : [];
    for (const fila of resultados) {
      if (fila && String(fila.external_reference) === String(reference)) {
        coincidencias.push(fila);
      }
    }
    if (coincidencias.length > 1) return { estado: 'muchas', coincidencias };
    const total = datos && datos.paging && Number(datos.paging.total) ? Number(datos.paging.total) : resultados.length;
    offset += limit;
    paginas += 1;
    if (offset >= total) break;
  }

  if (coincidencias.length === 1) return { estado: 'una', coincidencias };
  if (paginas >= MAX_PAGINAS) return { estado: 'inconclusiva', coincidencias };
  return { estado: 'no_encontrada', coincidencias };
}

async function adoptarSuscripcion(intentoId, preapprovalId, evidencia) {
  const [filas] = await db.query(
    `SELECT i.intento_id, i.suscripcion_id, i.usuario_id, i.external_reference, i.estatus,
            s.mp_preapproval_id, s.monto_acordado, s.moneda_acordada,
            s.frecuencia_acordada, s.frecuencia_tipo_acordado
     FROM membresia_creacion_intentos i
     JOIN membresia_suscripciones s ON s.suscripcion_id = i.suscripcion_id
     WHERE i.intento_id = ? LIMIT 1`,
    [intentoId]
  );
  const intento = filas[0];
  if (!intento) throw new Error('Intento de creación no encontrado');
  if (intento.mp_preapproval_id && String(intento.mp_preapproval_id) === String(preapprovalId)) {
    return { adoptada: false, motivo: 'ya_adoptada' };
  }

  const datos = await mp.obtenerSuscripcion(preapprovalId);
  if (!datos || !datos.id) throw new Error('Mercado Pago no confirmó la suscripción');
  if (String(datos.external_reference) !== String(intento.external_reference)) {
    throw new Error('La suscripción confirmada no coincide con la referencia local');
  }
  const collector = process.env.MP_COLLECTOR_ID ? String(process.env.MP_COLLECTOR_ID).trim() : null;
  if (collector && String(datos.collector_id) !== collector) {
    throw new Error('La suscripción confirmada pertenece a otro vendedor');
  }
  const rec = datos.auto_recurring || {};
  if (Number(rec.transaction_amount) !== Number(intento.monto_acordado) ||
      rec.currency_id !== intento.moneda_acordada ||
      Number(rec.frequency) !== Number(intento.frecuencia_acordada) ||
      rec.frequency_type !== intento.frecuencia_tipo_acordado) {
    throw new Error('Los datos recurrentes de la suscripción no coinciden con lo contratado');
  }

  const diasExpiracion = enteroPositivo(process.env.MP_CHECKOUT_EXPIRE_DAYS, 7);
  await db.query(
    `UPDATE membresia_suscripciones
     SET mp_preapproval_id = ?, init_point = ?, mp_status = ?, mp_version = ?,
         mp_collector_id = ?, mp_application_id = ?, mp_payer_id = ?,
         estatus_cobro = 'pendiente_pago', fase_creacion = 'confirmado',
         fecha_expiracion_contratacion = DATE_ADD(NOW(), INTERVAL ${diasExpiracion} DAY),
         sincronizado_en = NOW()
     WHERE suscripcion_id = ?`,
    [
      String(datos.id),
      datos.init_point || null,
      datos.status || 'pending',
      datos.version === undefined || datos.version === null ? null : datos.version,
      datos.collector_id === undefined || datos.collector_id === null ? null : String(datos.collector_id),
      datos.application_id === undefined || datos.application_id === null ? null : String(datos.application_id),
      datos.payer_id === undefined || datos.payer_id === null ? null : String(datos.payer_id),
      intento.suscripcion_id,
    ]
  );
  await db.query(
    `UPDATE membresia_creacion_intentos
     SET estatus = 'confirmado', mp_preapproval_id = ?, confirmado_en = NOW(),
         evidencia = ?, ultima_verificacion_en = NOW()
     WHERE intento_id = ?`,
    [String(datos.id), JSON.stringify({ evidencia, id: datos.id }), intentoId]
  );
  await eventos.registrarHistorial({
    suscripcionId: intento.suscripcion_id,
    estatusAnterior: 'enviado_incierto',
    estatusNuevo: 'confirmado',
    mpStatusAnterior: null,
    mpStatusNuevo: datos.status || 'pending',
    origen: evidencia === 'webhook' ? 'webhook' : 'job',
    motivo: 'creacion_adoptada',
    referencia: `intento:${intentoId}|preapproval:${datos.id}`,
  });
  return { adoptada: true, preapproval_id: datos.id };
}

async function confirmarIntento(intentoId, respuesta) {
  if (!respuesta || !respuesta.id || !respuesta.init_point) {
    throw new Error('Respuesta inválida de Mercado Pago');
  }
  return adoptarSuscripcion(intentoId, respuesta.id, 'respuesta');
}

async function recuperarCreacionesInciertas() {
  const [filas] = await db.query(
    `SELECT intento_id, usuario_id, external_reference, estatus, intentos_verificacion
     FROM membresia_creacion_intentos
     WHERE estatus IN ('preparado','enviado_incierto')
       AND (siguiente_verificacion_en IS NULL OR siguiente_verificacion_en <= NOW())
     ORDER BY creado_en ASC
     LIMIT 50`
  );

  for (const fila of filas) {
    try {
      await conBloqueoUsuario(fila.usuario_id, async () => {
        const [actuales] = await db.query(
          `SELECT intento_id, suscripcion_id, usuario_id, external_reference, estatus, intentos_verificacion
           FROM membresia_creacion_intentos
           WHERE intento_id = ? LIMIT 1`,
          [fila.intento_id]
        );
        const intento = actuales[0];
        if (!intento || !['preparado', 'enviado_incierto'].includes(intento.estatus)) return;

        if (intento.estatus === 'preparado') {
          await reintentarCreacion(intento.intento_id);
          return;
        }

        const [usuarios] = await db.query(
          'SELECT correo FROM clinica_usuarios WHERE usuario_id = ? LIMIT 1',
          [intento.usuario_id]
        );
        const correo = usuarios[0] && usuarios[0].correo;
        if (!correo) throw new Error('No se encontró el correo del pagador');

        const busqueda = await buscarPorReferencia(correo, intento.external_reference);
        if (busqueda.estado === 'una') {
          await adoptarSuscripcion(intento.intento_id, busqueda.coincidencias[0].id, 'busqueda');
          return;
        }
        if (busqueda.estado === 'muchas') {
          await db.query(
            `UPDATE membresia_creacion_intentos
             SET estatus = 'anomalia_duplicados', evidencia = ?, ultima_verificacion_en = NOW()
             WHERE intento_id = ?`,
            [JSON.stringify(busqueda.coincidencias.map((c) => c.id)), intento.intento_id]
          );
          await db.query(
            `UPDATE membresia_suscripciones
             SET fase_creacion = 'anomalia_duplicados', estatus_cobro = 'reconciliar_creacion'
             WHERE suscripcion_id = ?`,
            [intento.suscripcion_id]
          );
          return;
        }

        const intentos = Number(intento.intentos_verificacion || 0) + 1;
        const agotado = intentos >= MAX_VERIFICACIONES;
        const espera = BACKOFF[Math.min(intentos - 1, BACKOFF.length - 1)];
        await db.query(
          `UPDATE membresia_creacion_intentos
           SET intentos_verificacion = ?, ultima_verificacion_en = NOW(),
               siguiente_verificacion_en = DATE_ADD(NOW(), INTERVAL ${espera} SECOND),
               estatus = ?
           WHERE intento_id = ?`,
          [intentos, agotado ? 'requiere_revision' : 'enviado_incierto', intento.intento_id]
        );
        if (agotado) {
          await db.query(
            `UPDATE membresia_suscripciones
             SET fase_creacion = 'requiere_revision', estatus_cobro = 'reconciliar_creacion'
             WHERE suscripcion_id = ?`,
            [intento.suscripcion_id]
          );
        }
      });
    } catch (error) {
      console.error('Error al recuperar creación incierta:', error.message);
    }
  }
}

async function adoptarSiEnCreacion(suscripcionId, preapprovalId) {
  const [filas] = await db.query(
    `SELECT intento_actual_id, mp_preapproval_id, fase_creacion
     FROM membresia_suscripciones
     WHERE suscripcion_id = ?
     LIMIT 1`,
    [suscripcionId]
  );
  const suscripcion = filas[0];
  if (!suscripcion || suscripcion.mp_preapproval_id) {
    return { adoptada: false, motivo: 'sin_creacion_incierta' };
  }
  if (!['preparado', 'enviado_incierto'].includes(suscripcion.fase_creacion) || !suscripcion.intento_actual_id) {
    return { adoptada: false, motivo: 'fase_no_adoptable' };
  }
  return adoptarSuscripcion(suscripcion.intento_actual_id, preapprovalId, 'webhook');
}

function errorAdministrativo(mensaje, status) {
  const error = new Error(mensaje);
  error.status = status;
  return error;
}

async function validarLiberacionPorVerificacion(intento, evidencia) {
  if (entorno.activo() !== 'test') {
    throw errorAdministrativo('La liberación por verificación solo es válida en TEST', 403);
  }
  const directa = Boolean(evidencia && evidencia.verificacion_directa === true);
  if (intento.estatus !== 'requiere_revision' && !(directa && intento.estatus === 'enviado_incierto')) {
    throw errorAdministrativo('El intento debe estar en requiere_revision', 409);
  }
  if (intento.mp_preapproval_id) {
    throw errorAdministrativo('El intento ya tiene mp_preapproval_id', 409);
  }
  if (!evidencia || evidencia.tipo !== 'verificacion_api_sin_suscripcion') {
    throw errorAdministrativo('Evidencia no válida para liberar', 400);
  }

  if (!directa && Number(intento.intentos_verificacion) < MAX_VERIFICACIONES) {
    throw errorAdministrativo('No se agotaron las verificaciones del worker', 409);
  }
  let motivoRechazo = null;
  if (directa) {
    if (evidencia.cuenta_vendedora_confirmada !== true) {
      throw errorAdministrativo('La verificación directa exige confirmar la cuenta vendedora TEST', 400);
    }
    const httpStatus = Number(intento.http_status);
    if (![400, 429].includes(httpStatus)) {
      throw errorAdministrativo('La verificación directa exige un rechazo HTTP 400 o 429', 400);
    }
    const mensaje = String(intento.mp_error_message || '');
    if (/both payer and collector must be real or test users/i.test(mensaje)) {
      motivoRechazo = 'payer_collector_mix';
    } else if (/payer and collector cannot be the same user/i.test(mensaje)) {
      motivoRechazo = 'payer_collector_same';
    } else if (/local_rate_limited|rate.?limit/i.test(mensaje)) {
      motivoRechazo = 'rate_limited';
    } else {
      throw errorAdministrativo('El error local no corresponde a un rechazo verificable sin creación', 400);
    }
  }

  const resultados = Number(evidencia.resultados_api);
  const paginas = Number(evidencia.paginas_revisadas);
  if (!Number.isInteger(resultados) || resultados !== 0) {
    throw errorAdministrativo('La búsqueda por external_reference debe devolver cero resultados', 400);
  }
  if (!Number.isInteger(paginas) || paginas < 1) {
    throw errorAdministrativo('Debe registrarse al menos una página revisada', 400);
  }
  if (evidencia.panel_sin_suscripciones !== true || evidencia.panel_sin_actividad !== true) {
    throw errorAdministrativo('Falta la comprobación del panel TEST', 400);
  }
  if (!evidencia.confirmado_en || Number.isNaN(Date.parse(evidencia.confirmado_en))) {
    throw errorAdministrativo('confirmado_en debe ser una fecha válida', 400);
  }

  const [suscripciones] = await db.query(
    'SELECT mp_preapproval_id, init_point FROM membresia_suscripciones WHERE suscripcion_id = ? LIMIT 1',
    [intento.suscripcion_id]
  );
  const suscripcion = suscripciones[0];
  if (!suscripcion) {
    throw errorAdministrativo('Suscripción local no encontrada', 404);
  }
  if (suscripcion.mp_preapproval_id || suscripcion.init_point) {
    throw errorAdministrativo('La suscripción local ya tiene preapproval o init_point', 409);
  }

  return {
    tipo: evidencia.tipo,
    resultados_api: resultados,
    paginas_revisadas: paginas,
    panel_sin_suscripciones: true,
    panel_sin_actividad: true,
    confirmado_en: new Date(evidencia.confirmado_en).toISOString(),
    verificado_en: 'test',
    verificacion_directa: directa,
    cuenta_vendedora_confirmada: directa ? true : null,
    motivo_rechazo: motivoRechazo,
    intentos_verificacion: Number(intento.intentos_verificacion),
    http_status: intento.http_status ? String(intento.http_status) : null,
  };
}

async function resolverIntentoAdmin(intentoId, decision, opciones = {}) {
  const [filas] = await db.query(
    `SELECT intento_id, suscripcion_id, usuario_id, estatus, resolucion,
            intentos_verificacion, mp_preapproval_id, http_status, mp_error_message
     FROM membresia_creacion_intentos WHERE intento_id = ? LIMIT 1`,
    [intentoId]
  );
  const intento = filas[0];
  if (!intento) throw new Error('Intento de creación no encontrado');
  if (intento.resolucion) {
    const error = new Error('La resolución ya fue confirmada');
    error.status = 409;
    throw error;
  }

  return conBloqueoUsuario(intento.usuario_id, async () => {
    if (decision === 'adoptar') {
      if (!opciones.mp_preapproval_id) throw new Error('Se requiere mp_preapproval_id');
      const adoptado = await adoptarSuscripcion(intentoId, opciones.mp_preapproval_id, 'admin');
      await db.query(
        `UPDATE membresia_creacion_intentos
         SET resolucion = 'adoptar', resuelto_por = ?, resuelto_en = NOW(), resolucion_motivo = ?
         WHERE intento_id = ?`,
        [opciones.adminId, String(opciones.motivo || '').slice(0, 500), intentoId]
      );
      return { decision, ...adoptado };
    }

    if (decision === 'liberar') {
      const tipo = opciones.evidencia && opciones.evidencia.tipo;
      if (!['wal_no_envio', 'mp_support', 'cancelada_confirmada', 'verificacion_api_sin_suscripcion'].includes(tipo)) {
        throw new Error('La evidencia no permite liberar el slot');
      }

      let evidenciaVerificada = opciones.evidencia;
      if (tipo === 'verificacion_api_sin_suscripcion') {
        evidenciaVerificada = await validarLiberacionPorVerificacion(intento, opciones.evidencia);
      } else if (tipo === 'cancelada_confirmada') {
        const preapprovalId = opciones.mp_preapproval_id ||
          (opciones.evidencia && opciones.evidencia.mp_preapproval_id);
        if (!preapprovalId) {
          throw new Error('Se requiere mp_preapproval_id para verificar la cancelación');
        }
        const datos = await mp.obtenerSuscripcion(preapprovalId);
        if (!datos || !datos.id || datos.status !== 'canceled') {
          throw new Error('Mercado Pago no confirma que la suscripción esté cancelada');
        }
        if (String(datos.external_reference) !== String(intento.external_reference)) {
          throw new Error('La suscripción cancelada no coincide con la referencia local');
        }
        const collector = process.env.MP_COLLECTOR_ID ? String(process.env.MP_COLLECTOR_ID).trim() : null;
        if (collector && String(datos.collector_id) !== collector) {
          throw new Error('La suscripción cancelada pertenece a otro vendedor');
        }
        evidenciaVerificada = Object.assign({}, opciones.evidencia, {
          mp_preapproval_id: String(datos.id),
          verificado_por_api: true,
          mp_status: datos.status,
        });
      }

      await db.query(
        `UPDATE membresia_creacion_intentos
         SET estatus = 'no_enviada', resolucion = 'liberar',
             resuelto_por = ?, resuelto_en = NOW(), resolucion_motivo = ?, evidencia = ?
         WHERE intento_id = ?`,
        [opciones.adminId, String(opciones.motivo || '').slice(0, 500), JSON.stringify(evidenciaVerificada), intentoId]
      );
      await db.query(
        `UPDATE membresia_suscripciones
         SET fase_creacion = 'no_enviada', estatus_cobro = 'creacion_fallida', sincronizado_en = NOW()
         WHERE suscripcion_id = ?`,
        [intento.suscripcion_id]
      );
      await db.query(
        'DELETE FROM membresia_suscripcion_actual WHERE usuario_id = ? AND suscripcion_id = ?',
        [intento.usuario_id, intento.suscripcion_id]
      );
      await eventos.registrarHistorial({
        suscripcionId: intento.suscripcion_id,
        estatusAnterior: 'enviado_incierto',
        estatusNuevo: 'creacion_fallida',
        mpStatusAnterior: null,
        mpStatusNuevo: null,
        origen: 'admin',
        motivo: `${String(opciones.motivo || 'liberacion_manual')} (${tipo})`.slice(0, 150),
        referencia: `intento:${intentoId}`,
      });
      return { decision, liberado: true };
    }

    await db.query(
      `UPDATE membresia_creacion_intentos
       SET resolucion = 'mantener_incierto', resuelto_por = ?, resuelto_en = NOW(), resolucion_motivo = ?
       WHERE intento_id = ?`,
      [opciones.adminId, String(opciones.motivo || '').slice(0, 500), intentoId]
    );
    return { decision, liberado: false };
  });
}

module.exports = {
  crearIntentoEnTransaccion,
  reintentarCreacion,
  marcarEnviado,
  registrarError,
  buscarPorReferencia,
  adoptarSuscripcion,
  confirmarIntento,
  adoptarSiEnCreacion,
  recuperarCreacionesInciertas,
  resolverIntentoAdmin,
  resumenErrorMP,
};
