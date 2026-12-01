import { apiFetch, leerRespuesta } from '@calorix/shared';

export const PLANES_METADATA = {
  estandar: {
    lema: 'La base completa para una consulta organizada.',
    pacientes: 50,
    espacio: '5 GB',
    botonSecundario: true,
    incluye: 'Incluye para acompañar tu consulta',
    caracteristicas: [
      'Agenda y flujo para atender citas.',
      'Expediente del paciente: perfil, antecedentes, hábitos, medicamentos y suplementos.',
      'Registro de pacientes, citas y mediciones corporales.',
      'Creación e historial de planes: calorías, macros y equivalentes SMAE.',
      'Módulos de Finanzas, Mensajes, NutriTips y notificaciones.',
      'Perfil profesional, QR y acceso para tus pacientes según las funciones habilitadas.',
    ],
    pie: '1 cuenta profesional · historial del consultorio',
  },
  crecimiento: {
    lema: 'Más capacidad y una visión más amplia del seguimiento.',
    pacientes: 100,
    espacio: '10 GB',
    destacado: true,
    incluye: 'Todo lo de Estándar, además de',
    caracteristicas: [
      'El doble de capacidad para pacientes activos.',
      'Más espacio para notas, documentos e imágenes clínicas que habilite la aplicación.',
      'Reportes comparativos para revisar evolución y seguimiento por periodos.',
      'Lectura más cómoda de indicadores clínicos y financieros disponibles.',
      'Organización del historial de planes por paciente y objetivos.',
      'Acceso a los mismos módulos centrales de Calorix, con capacidad ampliada.',
    ],
    pie: '1 cuenta profesional · capacidad ampliada',
  },
  integral: {
    lema: 'Para una consulta consolidada con mayor volumen.',
    pacientes: 150,
    espacio: '20 GB',
    botonSecundario: true,
    incluye: 'Todo lo de Crecimiento, además de',
    caracteristicas: [
      'La mayor capacidad de pacientes incluida en estos planes.',
      'Más espacio para los archivos clínicos que permita guardar Calorix.',
      'Paneles de reportes ampliados para analizar tendencias del consultorio.',
      'Seguimiento comparativo de planes y evolución de indicadores.',
      'Mejor margen para publicar y administrar contenido NutriTips.',
      'Conservación de los módulos de agenda, pacientes y comunicación.',
    ],
    pie: '1 cuenta profesional · capacidad máxima propuesta',
  },
};

export const ETIQUETAS_NOTIFICACION = {
  pago_confirmado: 'Pago confirmado',
  acceso_reactivado: 'Acceso reactivado',
  contratacion_rechazada: 'Contratación rechazada',
  tolerancia_iniciada: 'Periodo de tolerancia iniciado',
  pago_rechazado: 'Pago rechazado',
  acceso_suspendido: 'Acceso suspendido',
  renovacion_proxima: 'Renovación próxima',
  tolerancia_proxima_a_vencer: 'Tolerancia por vencer',
  cancelacion_confirmada: 'Suscripción cancelada',
  acceso_finalizado_por_cancelacion: 'Acceso finalizado por cancelación',
  pago_rechazado_tolerancia: 'Pago rechazado en tolerancia',
  cambio_plan_programado: 'Cambio de plan programado',
  cambio_plan_aplicado: 'Cambio de plan aplicado',
  cambio_plan_revertido: 'Cambio de plan cancelado',
};

const FASES_REQUIEREN_RESOLUCION = ['anomalia_duplicados', 'requiere_revision'];
const FASES_SIN_CONFIRMAR = ['preparado', 'enviado_incierto'];
const COBROS_EN_PROCESO = ['en_proceso_creacion', 'reconciliar_creacion'];

export function redirigirA(url) {
  window.location.assign(url);
}

export async function pedirApi(path, options = {}) {
  const respuesta = await apiFetch(path, options);
  try {
    return await leerRespuesta(respuesta);
  } catch (error) {
    error.status = respuesta.status;
    throw error;
  }
}

export function enriquecerPlan(plan) {
  const metadata = PLANES_METADATA[plan.codigo] || {};
  return {
    ...plan,
    lema: metadata.lema || '',
    pacientes: metadata.pacientes ?? null,
    espacio: metadata.espacio || null,
    destacado: Boolean(metadata.destacado),
    botonSecundario: Boolean(metadata.botonSecundario),
    incluye: metadata.incluye || 'Incluye',
    caracteristicas: metadata.caracteristicas || [],
    pie: metadata.pie || '',
  };
}

export function formatearFecha(valor) {
  if (!valor) return null;
  const texto = String(valor).trim();
  const formato = {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  };
  const sinZona = /^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?(?:\.\d+)?$/.exec(texto);
  if (sinZona) {
    const fecha = new Date(Date.UTC(
      Number(sinZona[1]),
      Number(sinZona[2]) - 1,
      Number(sinZona[3]),
      Number(sinZona[4]),
      Number(sinZona[5])
    ));
    if (Number.isNaN(fecha.getTime())) return null;
    return new Intl.DateTimeFormat('es-MX', { ...formato, timeZone: 'UTC' }).format(fecha);
  }
  const fecha = new Date(texto);
  if (Number.isNaN(fecha.getTime())) return null;
  return new Intl.DateTimeFormat('es-MX', formato).format(fecha);
}

export function formatearMonto(monto, moneda) {
  const numero = Number(monto);
  if (!Number.isFinite(numero)) return null;
  const texto = new Intl.NumberFormat('es-MX', { maximumFractionDigits: 2 }).format(numero);
  if (!moneda || String(moneda).toUpperCase() === 'MXN') return `$${texto}`;
  return `${texto} ${moneda}`;
}

export function precioPorCodigo(codigo, planes) {
  const plan = Array.isArray(planes) ? planes.find((item) => item.codigo === codigo) : null;
  return plan ? formatearMonto(plan.monto, plan.moneda) : null;
}

export function etiquetaCobro(estatus) {
  const etiquetas = {
    pendiente_pago: 'Pendiente de pago',
    en_proceso_creacion: 'En proceso de creación',
    reconciliar_creacion: 'En reconciliación',
    creacion_fallida: 'Creación no completada',
    al_corriente: 'Al corriente',
    rechazado_sin_acceso: 'Rechazado sin acceso',
    rechazado_en_tolerancia: 'En tolerancia',
    vencido: 'Vencido',
  };
  return etiquetas[estatus] || 'En revisión';
}

export function etiquetaFase(fase) {
  const etiquetas = {
    preparado: 'Preparado',
    enviado_incierto: 'Enviado sin confirmar',
    no_enviada: 'No enviada',
    anomalia_duplicados: 'Posible duplicado',
    requiere_revision: 'Requiere revisión',
  };
  return etiquetas[fase] || '';
}

export function etiquetaAcceso(nivel) {
  const etiquetas = {
    completo: 'Acceso completo',
    solo_lectura: 'Solo lectura',
    sin_acceso: 'Sin acceso',
  };
  return etiquetas[nivel] || 'Acceso no disponible';
}

function detalleFecha(etiqueta, valor) {
  const texto = formatearFecha(valor);
  return texto ? { etiqueta, valor: texto } : null;
}

function detalleTexto(etiqueta, valor) {
  return valor ? { etiqueta, valor: String(valor) } : null;
}

export function obtenerPresentacion(suscripcion) {
  if (!suscripcion) {
    return {
      clave: 'sin_suscripcion',
      titulo: 'Aún no tienes una membresía',
      mensaje: 'Elige uno de los planes disponibles para comenzar a usar Calorix.',
      detalle: [],
    };
  }

  const cobro = suscripcion.estatus_cobro;
  const acceso = suscripcion.estatus_acceso;
  const fase = suscripcion.fase_creacion;
  const datos = [
    detalleTexto('Nivel de acceso', etiquetaAcceso(suscripcion.nivel_acceso)),
    detalleTexto('Fase de creación', etiquetaFase(fase)),
    detalleTexto('Estado del cambio', etiquetaOperacion(suscripcion.cambio_estatus)),
    detalleFecha('Última modificación', suscripcion.actualizado_en),
  ].filter(Boolean);

  if (acceso === 'suspendido_por_cobro' || cobro === 'vencido') {
    return {
      clave: 'suspendido',
      titulo: 'Acceso suspendido por cobro',
      mensaje: 'Tu acceso a las funciones clínicas está limitado a solo lectura. Regulariza la situación de tu membresía para recuperar el acceso completo.',
      detalle: [
        ...datos,
        detalleFecha('Fecha de suspensión', suscripcion.fecha_suspension),
      ].filter(Boolean),
    };
  }

  if (FASES_REQUIEREN_RESOLUCION.includes(fase)) {
    return {
      clave: 'revision_creacion',
      titulo: 'La creación de tu suscripción requiere revisión',
      mensaje: 'Detectamos una situación que necesita revisión antes de continuar. No inicies otra contratación mientras se resuelve; conserva el comprobante de tu pago si ya realizaste uno.',
      detalle: datos,
    };
  }

  if (cobro === 'creacion_fallida') {
    return {
      clave: 'fallida',
      titulo: 'La creación de la suscripción no se completó',
      mensaje: 'La creación fue cancelada o no se envió a Mercado Pago. No hay una suscripción activa; puedes contratar un plan nuevamente.',
      detalle: datos,
    };
  }

  if (cobro === 'cancelada') {
    const fin = suscripcion.acceso_hasta || suscripcion.fecha_fin_acceso;
    return {
      clave: 'cancelada',
      titulo: 'Membresía cancelada',
      mensaje: 'No se realizarán más cobros. Conservas el acceso completo hasta el final del periodo que ya pagaste; después quedará limitado a solo lectura.',
      detalle: [
        ...datos,
        detalleTexto('Estado de la cancelación', etiquetaOperacion(suscripcion.operacion_estatus)),
        detalleFecha('Acceso hasta', fin),
      ].filter(Boolean),
    };
  }

  if (cobro === 'rechazado_sin_acceso') {
    return {
      clave: 'rechazada',
      titulo: 'Contratación rechazada',
      mensaje: 'El pago de la contratación fue rechazado. Puedes seleccionar un plan para iniciar una nueva contratación.',
      detalle: [
        ...datos,
        detalleTexto('Motivo del rechazo', suscripcion.ultimo_rechazo_motivo),
      ].filter(Boolean),
    };
  }

  if (COBROS_EN_PROCESO.includes(cobro) || FASES_SIN_CONFIRMAR.includes(fase)) {
    return {
      clave: 'reconciliacion',
      titulo: 'Membresía en reconciliación',
      mensaje: 'La creación de la suscripción está pendiente de confirmación. Puede tardar unos minutos; no inicies otra contratación y consulta el estado nuevamente en breve.',
      detalle: datos,
    };
  }

  if (cobro === 'rechazado_en_tolerancia') {
    return {
      clave: 'tolerancia',
      titulo: 'Periodo de tolerancia activo',
      mensaje: 'Tu acceso sigue activo mientras se regulariza el pago. Revisa la fecha límite para conservar el acceso sin interrupciones.',
      detalle: [
        ...datos,
        detalleFecha('Fecha límite de tolerancia', suscripcion.fecha_limite_tolerancia),
        detalleFecha('Primer rechazo', suscripcion.fecha_primer_rechazo),
      ].filter(Boolean),
    };
  }

  if (cobro === 'pendiente_pago') {
    return {
      clave: 'pendiente',
      titulo: 'Pago pendiente de confirmación',
      mensaje: 'Mercado Pago está procesando el pago. El acceso se activará cuando el pago sea confirmado; regresar al consultorio no confirma el pago por sí solo.',
      detalle: [
        ...datos,
        detalleFecha('Fecha de expiración de la contratación', suscripcion.fecha_expiracion_contratacion),
      ].filter(Boolean),
    };
  }

  if (cobro === 'al_corriente') {
    return {
      clave: 'al_corriente',
      titulo: 'Membresía al corriente',
      mensaje: 'Tu membresía está activa y al corriente con tus pagos.',
      detalle: [
        ...datos,
        detalleFecha('Próximo cobro', suscripcion.fecha_proximo_cobro),
        detalleFecha('Acceso hasta', suscripcion.acceso_hasta),
        detalleFecha('Reactivación', suscripcion.fecha_reactivacion),
      ].filter(Boolean),
    };
  }

  return {
    clave: 'revision',
    titulo: 'Estado de la membresía en revisión',
    mensaje: 'No se pudo interpretar el estado actual. Consulta nuevamente en unos minutos.',
    detalle: datos,
  };
}

export function etiquetaOperacion(estatus) {
  const etiquetas = {
    pendiente: 'Pendiente',
    en_proceso: 'En proceso',
    diferida: 'Pendiente de confirmación',
    aplicada: 'Confirmada',
    fallida: 'No se pudo completar',
    revertida: 'Revertida',
  };
  return etiquetas[estatus] || '';
}

export function puedeContratar(suscripcion) {
  if (!suscripcion) return true;
  if (FASES_REQUIEREN_RESOLUCION.includes(suscripcion.fase_creacion)) return false;
  if (FASES_SIN_CONFIRMAR.includes(suscripcion.fase_creacion)) return false;
  if (COBROS_EN_PROCESO.includes(suscripcion.estatus_cobro)) return false;
  return ['rechazado_sin_acceso', 'creacion_fallida'].includes(suscripcion.estatus_cobro);
}

export function puedeCancelar(suscripcion) {
  if (!suscripcion || !suscripcion.mp_preapproval_id) return false;
  if (['anomalia_duplicados', 'requiere_revision'].includes(suscripcion.fase_creacion)) return false;
  if (['pendiente', 'en_proceso', 'diferida'].includes(suscripcion.operacion_estatus)) return false;
  return ['al_corriente', 'pendiente_pago', 'rechazado_en_tolerancia'].includes(suscripcion.estatus_cobro);
}

const RECHAZOS_TEMPORALES = new Set([
  'cc_rejected_insufficient_amount',
  'cc_amount_rate_limit_exceeded',
  'cc_rejected_other_reason',
  'cc_rejected_time_out',
  'cc_rejected_expired_operation',
]);

const RECHAZOS_ACCION = new Set([
  'cc_rejected_call_for_authorize',
]);

export function mensajeRechazo(statusDetail) {
  const motivo = String(statusDetail || '').toLowerCase();
  if (!motivo || motivo === 'rejected') return 'Tu pago fue rechazado. Conservas el acceso durante el plazo de gracia.';
  if ([...RECHAZOS_TEMPORALES].some((codigo) => motivo.includes(codigo))) {
    return 'Causa temporal: Mercado Pago realizará nuevos intentos automáticos. Conservas el acceso durante la tolerancia.';
  }
  if ([...RECHAZOS_ACCION].some((codigo) => motivo.includes(codigo)) || motivo.includes('bad_filled') || motivo.includes('expired_card') || motivo.includes('invalid')) {
    return 'Tu pago requiere una acción tuya. Revisa tu método de pago en Mercado Pago antes de que termine la tolerancia.';
  }
  return 'Tu método de pago fue rechazado. Si el rechazo persiste, actualiza tu método de pago en Mercado Pago.';
}

export function mensajeErrorCancelacion(error) {
  const mensaje = error && error.message ? error.message : '';
  if (error && error.status === 409) return mensaje || 'Ya hay una cancelación en curso o la suscripción no permite cancelarla.';
  return mensaje || 'No se pudo solicitar la cancelación. Intenta nuevamente en unos minutos.';
}

export function puedeCambiarPlan(suscripcion) {
  if (!suscripcion || !suscripcion.mp_preapproval_id) return false;
  if (['anomalia_duplicados', 'requiere_revision'].includes(suscripcion.fase_creacion)) return false;
  if (['pendiente', 'en_proceso', 'diferida'].includes(suscripcion.cambio_estatus)) return false;
  if (['pendiente', 'en_proceso', 'diferida'].includes(suscripcion.operacion_estatus)) return false;
  return ['al_corriente', 'rechazado_en_tolerancia'].includes(suscripcion.estatus_cobro);
}

export function mensajeErrorCambioPlan(error) {
  const mensaje = error && error.message ? error.message : '';
  if (error && error.status === 409) return mensaje || 'Ya hay un cambio de plan en curso o la suscripción no permite cambios.';
  return mensaje || 'No se pudo programar el cambio de plan. Intenta nuevamente en unos minutos.';
}

export function debeSincronizarTrasRetorno(suscripcion) {
  if (!suscripcion) return false;
  if (FASES_REQUIEREN_RESOLUCION.includes(suscripcion.fase_creacion)) return false;
  return (
    suscripcion.estatus_cobro === 'pendiente_pago' ||
    COBROS_EN_PROCESO.includes(suscripcion.estatus_cobro) ||
    FASES_SIN_CONFIRMAR.includes(suscripcion.fase_creacion)
  );
}

export function mensajeErrorCheckout(error) {
  const mensaje = error && error.message ? error.message : '';
  if (error && error.status === 409) {
    return 'Ya hay una operación de suscripción en curso. Consulta el estado actual antes de intentar de nuevo.';
  }
  if (error && error.status === 429) {
    return 'Mercado Pago limitó los intentos. Espera unos minutos antes de contratar de nuevo; no se creó ninguna suscripción.';
  }
  if (error && [500, 502].includes(error.status)) {
    return `${mensaje || 'No se pudo iniciar la suscripción.'} Si ya intentaste pagar, el estado quedó pendiente de reconciliación.`;
  }
  return mensaje || 'No se pudo iniciar la contratación. Intenta nuevamente en unos minutos.';
}

export function mensajeErrorSincronizacion(error) {
  const mensaje = error && error.message ? error.message : '';
  if (!error || !error.status) {
    return `No se pudo conectar para actualizar el estado de la suscripción. ${mensaje || 'Revisa tu conexión e intenta de nuevo.'}`;
  }
  if (error.status === 404) {
    return 'No hay una suscripción activa para sincronizar. Consulta el estado actual antes de reintentar.';
  }
  if (error.status === 409) {
    return 'La suscripción todavía no tiene identificador de Mercado Pago. El estado se actualizará automáticamente cuando se confirme la creación.';
  }
  if ([500, 502].includes(error.status)) {
    return `${mensaje || 'Mercado Pago no pudo confirmar la suscripción.'} Puedes reintentar la actualización sin contratar de nuevo.`;
  }
  return `${mensaje || 'No se pudo actualizar el estado.'} Puedes reintentar sin contratar de nuevo.`;
}
