const test = require('node:test');
const assert = require('node:assert/strict');

function makeState(overrides = {}) {
  return Object.assign({
    queries: [],
    updates: [],
    suscripcion: null,
    intento: null,
    correo: 'test_user_7345130202380543437@testuser.com',
    approvedCount: 0,
    facturas: [],
    pagos: {},
    mpSuscripcion: null,
    searchResults: [],
    crearSuscripcion: null,
    accessRow: null,
    lockAdquirido: true,
    nextPaymentDate: '2026-12-28T17:27:42.000-04:00',
  }, overrides);
}

function makeDb(state) {
  const query = async (sqlArg, params = []) => {
    const sql = String(sqlArg).replace(/\s+/g, ' ');
    state.queries.push({ sql, params });

    if (sql.includes('SELECT GET_LOCK')) return [[{ adquirido: state.lockAdquirido ? 1 : 0 }]];
    if (sql.includes('SELECT RELEASE_LOCK')) return [[{ liberado: 1 }]];
    if (sql.includes('WHERE estatus_cobro = ? AND fecha_limite_tolerancia <= NOW()')) {
      return [[{
        suscripcion_id: 99,
        usuario_id: 5,
        fecha_primer_rechazo: '2026-11-28 15:00:00',
        fecha_limite_tolerancia: '2026-12-03 15:00:00',
      }]];
    }
    if (sql.startsWith('SET TRANSACTION')) return [[], []];
    if (sql.includes('s.estatus_cobro, s.estatus_acceso')) {
      return [state.accessRow ? [state.accessRow] : []];
    }
    if (sql.includes('COUNT(*) AS total FROM membresia_facturas')) {
      return [[{ total: state.approvedCount }]];
    }
    if (sql.includes('FROM membresia_suscripciones') && sql.includes('WHERE suscripcion_id = ?')) {
      return [state.suscripcion ? [state.suscripcion] : []];
    }
    if (sql.includes('FROM membresia_creacion_intentos') && sql.includes('WHERE intento_id = ?')) {
      return [state.intento ? [state.intento] : []];
    }
    if (sql.includes('FROM membresia_creacion_intentos i') && sql.includes('JOIN membresia_suscripciones')) {
      const fila = Object.assign(
        { suscripcion_id: 99, usuario_id: 5 },
        state.intento || {},
        state.suscripcion || {}
      );
      return [[fila]];
    }
    if (sql.includes('FROM membresia_creacion_intentos') && sql.includes("estatus IN ('preparado','enviado_incierto')")) {
      return [state.intento ? [state.intento] : []];
    }
    if (sql.includes('SELECT correo FROM clinica_usuarios')) return [[{ correo: state.correo }]];
    if (sql.startsWith('INSERT INTO membresia_creacion_intentos')) {
      state.updates.push({ tipo: 'intento_insert', sql, params });
      return [{ insertId: 77, affectedRows: 1 }];
    }
    if (sql.startsWith('INSERT INTO membresia_estados_historial')) {
      state.updates.push({ tipo: 'historial', sql, params });
      return [{ affectedRows: 1 }];
    }
    if (sql.startsWith('INSERT INTO membresia_notificaciones')) {
      state.updates.push({ tipo: 'notificacion', sql, params });
      return [{ affectedRows: 1 }];
    }
    if (sql.startsWith('UPDATE ') || sql.startsWith('DELETE ')) {
      state.updates.push({ tipo: 'update', sql, params });
      return [{ affectedRows: 1 }];
    }
    return [[], []];
  };

  const connection = {
    query,
    release() {},
    destroy() {},
  };

  return {
    query,
    getConnection: async () => connection,
  };
}

function install(state, mpEnv = 'test') {
  const paths = {
    db: require.resolve('../db'),
    verificacion: require.resolve('../utils/verificacion'),
    mercadopago: require.resolve('../utils/mercadopago'),
    eventos: require.resolve('../utils/membresia-eventos'),
    sync: require.resolve('../utils/membresia-sync'),
    cobros: require.resolve('../utils/membresia-cobros'),
    creacion: require.resolve('../utils/creacion-recuperacion'),
    acceso: require.resolve('../utils/acceso'),
    entorno: require.resolve('../utils/entorno'),
  };

  for (const p of Object.values(paths)) delete require.cache[p];

  const fakeDb = makeDb(state);
  const fakeVerificacion = {
    verificarSuscripcion: async () => state.mpSuscripcion || {
      mpStatus: 'authorized',
      version: 1,
      collectorId: '3887137756',
      externalReference: state.suscripcion && state.suscripcion.mp_external_reference,
      fechaProximoCobro: state.nextPaymentDate,
      semaphore: 'green',
    },
    verificarFacturas: async () => state.facturas,
    verificarPago: async (id) => state.pagos[id],
  };
  const fakeMp = {
    buscarSuscripciones: async () => ({ results: state.searchResults, paging: { total: state.searchResults.length } }),
    obtenerSuscripcion: async () => state.mpSuscripcion,
    obtenerPago: async () => state.pagos[Object.keys(state.pagos)[0]],
    obtenerFactura: async () => state.facturas[0],
    crearSuscripcion: async (body) => {
      if (state.crearSuscripcion) return state.crearSuscripcion(body);
      throw new Error('no debe llamarse en pruebas');
    },
  };

  require.cache[paths.db] = { id: paths.db, filename: paths.db, loaded: true, exports: fakeDb };
  require.cache[paths.verificacion] = { id: paths.verificacion, filename: paths.verificacion, loaded: true, exports: fakeVerificacion };
  require.cache[paths.mercadopago] = { id: paths.mercadopago, filename: paths.mercadopago, loaded: true, exports: fakeMp };
  require.cache[paths.entorno] = {
    id: paths.entorno,
    filename: paths.entorno,
    loaded: true,
    exports: {
      activo: () => mpEnv,
      archivoEnv: () => (mpEnv === 'test' ? '.env.test' : '.env'),
      liveModeEsperado: () => (mpEnv === 'test' ? 0 : 1),
      nombreBloqueo: (base) => `calorix_${mpEnv}_${base}`,
    },
  };

  return {
    db: require(paths.db),
    eventos: require(paths.eventos),
    sync: require(paths.sync),
    cobros: require(paths.cobros),
    creacion: require(paths.creacion),
    acceso: require(paths.acceso),
  };
}

function baseSubscription(overrides = {}) {
  return Object.assign({
    suscripcion_id: 99,
    usuario_id: 5,
    mp_preapproval_id: 'pre-99',
    mp_external_reference: 'calorix-nut-5-sub-99-test',
    monto_acordado: 499,
    moneda_acordada: 'MXN',
    frecuencia_acordada: 1,
    frecuencia_tipo_acordado: 'months',
    creado_en: '2026-01-01 00:00:00',
    estatus_cobro: 'al_corriente',
    estatus_acceso: 'activo',
    mp_status_anterior: 'authorized',
    fecha_primer_rechazo: null,
    fecha_limite_tolerancia: null,
    rechazos_consecutivos: 0,
    ultimo_rechazo_mp_payment_id: null,
    ultimo_rechazo_motivo: null,
    ultimo_pago_aprobado_id: 'pago-1',
    ultimo_pago_aprobado_en: '2026-11-01 00:00:00',
    fecha_suspension: null,
  }, overrides);
}

function rejectedPayment(id = 'pago-rechazado') {
  return {
    id,
    estatus: 'rejected',
    statusDetail: 'cc_rejected_insufficient_amount',
    fechaCreacion: '2026-11-28 15:00:00',
    fechaAprobacion: null,
    monto: 499,
    moneda: 'MXN',
    externalReference: 'calorix-nut-5-sub-99-test',
    collectorId: '3887137756',
  };
}

function approvedPayment(id = 'pago-aprobado', fechaAprobacion = '2026-11-28 16:00:00') {
  return {
    id,
    estatus: 'approved',
    statusDetail: 'accredited',
    fechaCreacion: '2026-11-28 15:00:00',
    fechaAprobacion,
    monto: 499,
    moneda: 'MXN',
    externalReference: 'calorix-nut-5-sub-99-test',
    collectorId: '3887137756',
  };
}

function rejectedFactura(pagoId = 'pago-rechazado') {
  return {
    id: 'fact-rechazada',
    pagoId,
    preapprovalId: 'pre-99',
    externalReference: 'calorix-nut-5-sub-99-test',
    transaction_amount: 499,
    monto: 499,
    currency_id: 'MXN',
    moneda: 'MXN',
    status: 'processed',
    estatusPago: 'rejected',
    payment: { status: 'rejected' },
    date_created: '2026-11-28 15:00:00',
    fechaCreacion: '2026-11-28 15:00:00',
    debit_date: '2026-11-28 15:00:00',
    fechaDebito: '2026-11-28 15:00:00',
  };
}

function approvedFactura(pagoId = 'pago-aprobado') {
  return Object.assign(rejectedFactura(pagoId), {
    id: 'fact-aprobada',
    estatusPago: 'approved',
    payment: { status: 'approved' },
  });
}

test('claveIdempotencia es determinista y distingue referencias', () => {
  const state = makeState();
  const { eventos } = install(state);
  const a = eventos.claveIdempotencia('sus', 'pago_confirmado', 'pago:1');
  const b = eventos.claveIdempotencia('sus', 'pago_confirmado', 'pago:1');
  const c = eventos.claveIdempotencia('sus', 'pago_confirmado', 'pago:2');
  assert.equal(a, b);
  assert.notEqual(a, c);
});

test('requireAccesoClinico bloquea sin suscripción y permite solo lectura suspendida', async () => {
  const state = makeState({ accessRow: null });
  let mod = install(state).acceso;
  let status = null;
  await mod.requireAccesoClinico({ user: { rol: 'nutriologa', usuario_id: 5 }, method: 'GET' }, { status: (s) => { status = s; return { json: () => {} }; } }, () => { status = 200; });
  assert.equal(status, 403);

  const suspended = makeState({ accessRow: { estatus_cobro: 'vencido', estatus_acceso: 'suspendido_por_cobro' } });
  mod = install(suspended).acceso;
  let passed = false;
  await mod.requireAccesoClinico({ user: { rol: 'nutriologa', usuario_id: 5 }, method: 'GET' }, { status: () => ({ json() {} }) }, () => { passed = true; });
  assert.equal(passed, true);

  let blockedStatus = null;
  await mod.requireAccesoClinico({ user: { rol: 'nutriologa', usuario_id: 5 }, method: 'POST' }, { status: (s) => { blockedStatus = s; return { json: () => {} }; } }, () => {});
  assert.equal(blockedStatus, 403);
});

test('registrarRechazo de renovación inicia tolerancia de 5 días', async () => {
  const state = makeState({
    suscripcion: baseSubscription(),
    approvedCount: 1,
    facturas: [rejectedFactura()],
    pagos: { 'pago-rechazado': rejectedPayment() },
  });
  const { cobros } = install(state);
  const resultado = await cobros.registrarRechazo(99, 'pago-rechazado');
  assert.equal(resultado.procesado, true);
  assert.equal(resultado.tipo, 'renovacion');
  const update = state.updates.find((u) => u.tipo === 'update' && u.sql.includes("estatus_cobro = 'rechazado_en_tolerancia'"));
  assert.ok(update, 'debe actualizar a rechazado_en_tolerancia');
  assert.ok(state.updates.some((u) => u.tipo === 'notificacion' && u.params[2] === 'tolerancia_iniciada'));
});

test('registrarRechazo de primera contratación no da tolerancia y libera slot', async () => {
  const state = makeState({
    suscripcion: baseSubscription({ ultimo_pago_aprobado_id: null, estatus_cobro: 'pendiente_pago', estatus_acceso: 'pendiente' }),
    approvedCount: 0,
    facturas: [rejectedFactura()],
    pagos: { 'pago-rechazado': rejectedPayment() },
  });
  const { cobros } = install(state);
  const resultado = await cobros.registrarRechazo(99, 'pago-rechazado');
  assert.equal(resultado.tipo, 'primera_contratacion');
  assert.ok(state.updates.some((u) => u.tipo === 'update' && u.sql.includes("estatus_cobro = 'rechazado_sin_acceso'")));
  assert.ok(state.updates.some((u) => u.tipo === 'update' && u.sql.startsWith('DELETE FROM membresia_suscripcion_actual')));
  assert.equal(state.updates.some((u) => u.sql.includes('fecha_limite_tolerancia = DATE_ADD')), false);
});

test('sincronización con pago aprobado limpia tolerancia y registra pago', async () => {
  const state = makeState({
    suscripcion: baseSubscription({
      estatus_cobro: 'rechazado_en_tolerancia',
      estatus_acceso: 'activo',
      fecha_primer_rechazo: '2026-11-28 15:00:00',
      fecha_limite_tolerancia: '2026-12-03 15:00:00',
    }),
    approvedCount: 1,
    facturas: [approvedFactura()],
    pagos: { 'pago-aprobado': approvedPayment() },
  });
  const { sync } = install(state);
  const resultado = await sync.sincronizarSuscripcion(99, 'webhook');
  assert.equal(resultado.activado, true);
  assert.equal(resultado.ya_registrado, false);
  assert.ok(state.updates.some((u) => u.tipo === 'update' && u.sql.includes("estatus_cobro = 'al_corriente'") && u.sql.includes('fecha_primer_rechazo = NULL')));
  assert.ok(state.updates.some((u) => u.tipo === 'notificacion' && u.params[2] === 'pago_confirmado'));
});

test('resolverIntentoAdmin rechaza evidencia insuficiente y resolución duplicada', async () => {
  const state = makeState({ intento: { intento_id: 7, suscripcion_id: 99, usuario_id: 5, estatus: 'enviado_incierto', resolucion: null } });
  const { creacion } = install(state);
  await assert.rejects(
    () => creacion.resolverIntentoAdmin(7, 'liberar', { evidencia: { tipo: 'search_empty' }, adminId: 1, motivo: 'x' }),
    /evidencia no permite liberar/
  );
  state.intento = Object.assign({}, state.intento, { resolucion: 'adoptar' });
  await assert.rejects(
    () => creacion.resolverIntentoAdmin(7, 'liberar', { evidencia: { tipo: 'mp_support' }, adminId: 1, motivo: 'x' }),
    (error) => error.status === 409
  );
});

test('recuperación de creación no concluye que no existió por búsqueda vacía', async () => {
  const state = makeState({
    intento: {
      intento_id: 8,
      suscripcion_id: 99,
      usuario_id: 5,
      external_reference: 'calorix-nut-5-sub-99-test',
      estatus: 'enviado_incierto',
      intentos_verificacion: 0,
    },
    searchResults: [],
  });
  const { creacion } = install(state);
  await creacion.recuperarCreacionesInciertas();
  assert.equal(state.updates.some((u) => u.sql.includes("estatus = 'no_enviada'")), false);
  assert.equal(state.updates.some((u) => u.sql.includes('siguiente_verificacion_en = DATE_ADD')), true);
});

test('finalizarTolerancias suspende cuando no hay pago aprobado dentro del plazo', async () => {
  const state = makeState({
    suscripcion: baseSubscription({
      estatus_cobro: 'rechazado_en_tolerancia',
      estatus_acceso: 'activo',
      fecha_primer_rechazo: '2026-11-28 15:00:00',
      fecha_limite_tolerancia: '2026-12-03 15:00:00',
    }),
    approvedCount: 1,
    facturas: [rejectedFactura()],
    pagos: { 'pago-rechazado': rejectedPayment() },
  });
  const { cobros } = install(state);
  await cobros.finalizarTolerancias();
  assert.ok(state.updates.some((u) => u.tipo === 'update' && u.sql.includes("estatus_acceso = 'suspendido_por_cobro'")));
  assert.ok(state.updates.some((u) => u.tipo === 'notificacion' && u.params[2] === 'acceso_suspendido'));
});

test('finalizarTolerancias no suspende si el pago se aprobó antes del límite', async () => {
  const state = makeState({
    suscripcion: baseSubscription({
      estatus_cobro: 'rechazado_en_tolerancia',
      estatus_acceso: 'activo',
      fecha_primer_rechazo: '2026-11-28 15:00:00',
      fecha_limite_tolerancia: '2026-12-03 15:00:00',
      ultimo_pago_aprobado_id: 'pago-1',
    }),
    approvedCount: 1,
    facturas: [approvedFactura()],
    pagos: { 'pago-aprobado': approvedPayment() },
  });
  const { cobros } = install(state);
  await cobros.finalizarTolerancias();
  assert.equal(state.updates.some((u) => u.sql.includes("estatus_acceso = 'suspendido_por_cobro'")), false);
  assert.ok(state.updates.some((u) => u.sql.includes("estatus_cobro = 'al_corriente'")));
});

test('conBloqueoUsuario falla cerrado si no adquiere el lock', async () => {
  const state = makeState({ lockAdquirido: false });
  const { cobros } = install(state);
  await assert.rejects(() => cobros.conBloqueoUsuario(5, async () => 'ok'), /No se pudo adquirir/);
});

test('pago aprobado después del límite no genera suspensión', async () => {
  const state = makeState({
    suscripcion: baseSubscription({
      estatus_cobro: 'rechazado_en_tolerancia',
      estatus_acceso: 'activo',
      fecha_primer_rechazo: '2026-11-28 15:00:00',
      fecha_limite_tolerancia: '2026-11-28 16:00:00',
      ultimo_pago_aprobado_id: 'pago-1',
    }),
    approvedCount: 1,
    facturas: [approvedFactura('pago-tardio')],
    pagos: { 'pago-tardio': approvedPayment('pago-tardio', '2026-11-28 17:00:00') },
  });
  const { cobros } = install(state);
  await cobros.finalizarTolerancias();
  assert.equal(state.updates.some((u) => u.sql.includes("estatus_acceso = 'suspendido_por_cobro'")), false);
  assert.ok(state.updates.some((u) => u.sql.includes("estatus_cobro = 'al_corriente'")));
  assert.ok(state.updates.some((u) => u.tipo === 'historial' && u.params[6] === 'pago_aprobado_tardio'));
});

test('intento de creación se persiste dentro de la transacción del slot', async () => {
  const state = makeState();
  const { db, creacion } = install(state);
  const conexion = await db.getConnection();
  const body = { external_reference: 'calorix-nut-5-sub-99-test', status: 'pending' };
  const intentoId = await creacion.crearIntentoEnTransaccion(conexion, 99, 5, body.external_reference, body);
  assert.equal(intentoId, 77);
  assert.ok(state.updates.some((u) => u.tipo === 'intento_insert'));
  assert.ok(state.updates.some((u) => u.sql.includes("fase_creacion = 'preparado'")));
});

test('recuperación reenvía con POST cuando el intento quedó preparado', async () => {
  const body = {
    external_reference: 'calorix-nut-5-sub-99-test',
    payer_email: 'test_user_7345130202380543437@testuser.com',
    reason: 'Membresía Calorix - Estándar',
    auto_recurring: { frequency: 1, frequency_type: 'months', transaction_amount: 499, currency_id: 'MXN' },
    back_url: 'https://example.test/consultorio/membresia',
    status: 'pending',
  };
  const mpResponse = {
    id: 'pre-recuperada',
    init_point: 'https://example.test/checkout',
    status: 'pending',
    version: 0,
    collector_id: '3887137756',
    application_id: '123',
    payer_id: '456',
    external_reference: body.external_reference,
    auto_recurring: body.auto_recurring,
  };
  let llamadas = 0;
  const state = makeState({
    suscripcion: baseSubscription({
      mp_preapproval_id: null,
      fase_creacion: 'preparado',
      intento_actual_id: 8,
    }),
    intento: {
      intento_id: 8,
      suscripcion_id: 99,
      usuario_id: 5,
      external_reference: body.external_reference,
      estatus: 'preparado',
      evidencia: JSON.stringify({ body }),
      intentos_verificacion: 0,
    },
    mpSuscripcion: mpResponse,
    crearSuscripcion: async (recibido) => {
      llamadas += 1;
      assert.deepEqual(recibido, body);
      return mpResponse;
    },
  });
  const { creacion } = install(state);
  await creacion.recuperarCreacionesInciertas();
  assert.equal(llamadas, 1);
  assert.ok(state.updates.some((u) => u.sql.includes("estatus = 'confirmado'")));
  assert.equal(state.updates.some((u) => u.sql.startsWith('DELETE FROM membresia_suscripcion_actual')), false);
});

test('cada ciclo de tolerancia genera su propia notificación', async () => {
  const state = makeState({
    suscripcion: baseSubscription(),
    approvedCount: 1,
    facturas: [rejectedFactura('pago-r1'), rejectedFactura('pago-r2')],
    pagos: {
      'pago-r1': rejectedPayment('pago-r1'),
      'pago-r2': rejectedPayment('pago-r2'),
    },
  });
  const { cobros } = install(state);
  await cobros.registrarRechazo(99, 'pago-r1');
  await cobros.registrarRechazo(99, 'pago-r2');
  const claves = state.updates
    .filter((u) => u.tipo === 'notificacion' && u.params[2] === 'tolerancia_iniciada')
    .map((u) => u.params[6]);
  assert.equal(claves.length, 2);
  assert.notEqual(claves[0], claves[1]);
});

test('liberar con cancelada_confirmada exige GET /preapproval/{id}', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    external_reference: 'calorix-nut-5-sub-99-test',
    estatus: 'enviado_incierto',
    resolucion: null,
  };
  const cancelada = {
    id: 'pre-cancelada',
    status: 'canceled',
    external_reference: intento.external_reference,
    collector_id: '3887137756',
  };
  const pendiente = Object.assign({}, cancelada, { status: 'pending' });

  const statePendiente = makeState({ intento: Object.assign({}, intento), mpSuscripcion: pendiente });
  const moduloPendiente = install(statePendiente).creacion;
  await assert.rejects(
    () => moduloPendiente.resolverIntentoAdmin(10, 'liberar', {
      evidencia: { tipo: 'cancelada_confirmada' },
      mp_preapproval_id: 'pre-cancelada',
      adminId: 1,
      motivo: 'prueba',
    }),
    /no confirma que la suscripción esté cancelada/
  );

  const stateCancelada = makeState({ intento: Object.assign({}, intento), mpSuscripcion: cancelada });
  const moduloCancelada = install(stateCancelada).creacion;
  const resultado = await moduloCancelada.resolverIntentoAdmin(10, 'liberar', {
    evidencia: { tipo: 'cancelada_confirmada' },
    mp_preapproval_id: 'pre-cancelada',
    adminId: 1,
    motivo: 'confirmada por API',
  });
  assert.equal(resultado.liberado, true);
  const update = stateCancelada.updates.find((u) => u.sql.includes("resolucion = 'liberar'"));
  const evidenciaGuardada = JSON.parse(update.params[2]);
  assert.equal(evidenciaGuardada.verificado_por_api, true);
  assert.equal(evidenciaGuardada.mp_status, 'canceled');
});

test('liberar por verificación API en TEST exige evidencia verificable y deja auditoría', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'requiere_revision',
    resolucion: null,
    intentos_verificacion: 5,
    mp_preapproval_id: null,
    http_status: 400,
    external_reference: 'calorix-nut-5-sub-99-test',
  };
  const suscripcion = { suscripcion_id: 99, mp_preapproval_id: null, init_point: null };
  const state = makeState({ intento: Object.assign({}, intento), suscripcion });
  const resultado = await install(state, 'test').creacion.resolverIntentoAdmin(10, 'liberar', {
    evidencia: {
      tipo: 'verificacion_api_sin_suscripcion',
      resultados_api: 0,
      paginas_revisadas: 1,
      panel_sin_suscripciones: true,
      panel_sin_actividad: true,
      confirmado_en: '2026-11-29T08:05:18-06:00',
    },
    adminId: 1,
    motivo: ' sin suscripción en API ni panel TEST',
  });

  assert.equal(resultado.liberado, true);
  const update = state.updates.find((u) => u.sql.includes("resolucion = 'liberar'"));
  const evidenciaGuardada = JSON.parse(update.params[2]);
  assert.equal(evidenciaGuardada.tipo, 'verificacion_api_sin_suscripcion');
  assert.equal(evidenciaGuardada.resultados_api, 0);
  assert.equal(evidenciaGuardada.paginas_revisadas, 1);
  assert.equal(evidenciaGuardada.verificado_en, 'test');
  assert.equal(evidenciaGuardada.http_status, '400');
  assert.ok(state.updates.some((u) => u.sql.startsWith('DELETE FROM membresia_suscripcion_actual')));
});

test('liberar por verificación API se rechaza fuera de TEST', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'requiere_revision',
    resolucion: null,
    intentos_verificacion: 5,
    mp_preapproval_id: null,
    http_status: 400,
  };
  const state = makeState({ intento, suscripcion: { suscripcion_id: 99, mp_preapproval_id: null, init_point: null } });
  await assert.rejects(
    () => install(state, 'production').creacion.resolverIntentoAdmin(10, 'liberar', {
      evidencia: {
        tipo: 'verificacion_api_sin_suscripcion',
        resultados_api: 0,
        paginas_revisadas: 1,
        panel_sin_suscripciones: true,
        panel_sin_actividad: true,
        confirmado_en: '2026-11-29T08:05:18-06:00',
      },
      adminId: 1,
      motivo: 'prueba',
    }),
    /solo es válida en TEST/
  );
});

test('liberar por verificación directa permite 400 de usuarios mixtos sin esperar 5 ciclos', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'requiere_revision',
    resolucion: null,
    intentos_verificacion: 2,
    mp_preapproval_id: null,
    http_status: 400,
    mp_error_message: 'Mercado Pago respondió 400 | {"message":"Both payer and collector must be real or test users"}',
    external_reference: 'calorix-nut-5-sub-99-test',
  };
  const state = makeState({ intento, suscripcion: { suscripcion_id: 99, mp_preapproval_id: null, init_point: null } });
  const resultado = await install(state, 'test').creacion.resolverIntentoAdmin(10, 'liberar', {
    evidencia: {
      tipo: 'verificacion_api_sin_suscripcion',
      verificacion_directa: true,
      cuenta_vendedora_confirmada: true,
      resultados_api: 0,
      paginas_revisadas: 1,
      panel_sin_suscripciones: true,
      panel_sin_actividad: true,
      confirmado_en: '2026-11-29T09:20:55-06:00',
    },
    adminId: 1,
    motivo: 'rechazo por payer y collector mixtos',
  });

  assert.equal(resultado.liberado, true);
  const update = state.updates.find((u) => u.sql.includes("resolucion = 'liberar'"));
  const evidenciaGuardada = JSON.parse(update.params[2]);
  assert.equal(evidenciaGuardada.verificacion_directa, true);
  assert.equal(evidenciaGuardada.motivo_rechazo, 'payer_collector_mix');
  assert.equal(evidenciaGuardada.resultados_api, 0);
  assert.ok(state.queries.some((consulta) => consulta.sql.includes('mp_error_message')));
});

test('verificación directa se rechaza sin confirmar la cuenta vendedora TEST', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'requiere_revision',
    resolucion: null,
    intentos_verificacion: 2,
    mp_preapproval_id: null,
    http_status: 400,
    mp_error_message: 'Mercado Pago respondió 400 | {"message":"Both payer and collector must be real or test users"}',
  };
  const state = makeState({ intento, suscripcion: { suscripcion_id: 99, mp_preapproval_id: null, init_point: null } });
  await assert.rejects(
    () => install(state, 'test').creacion.resolverIntentoAdmin(10, 'liberar', {
      evidencia: {
        tipo: 'verificacion_api_sin_suscripcion',
        verificacion_directa: true,
        cuenta_vendedora_confirmada: false,
        resultados_api: 0,
        paginas_revisadas: 1,
        panel_sin_suscripciones: true,
        panel_sin_actividad: true,
        confirmado_en: '2026-11-29T09:20:55-06:00',
      },
      adminId: 1,
      motivo: 'prueba',
    }),
    /confirmar la cuenta vendedora TEST/
  );
});

test('verificación directa también libera enviado_incierto cuando MP rechazó por usuarios mixtos', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'enviado_incierto',
    resolucion: null,
    intentos_verificacion: 4,
    mp_preapproval_id: null,
    http_status: 400,
    mp_error_message: 'Mercado Pago respondió 400 | {"message":"Both payer and collector must be real or test users"}',
    external_reference: 'calorix-nut-5-sub-99-test',
  };
  const state = makeState({ intento, suscripcion: { suscripcion_id: 99, mp_preapproval_id: null, init_point: null } });
  const resultado = await install(state, 'test').creacion.resolverIntentoAdmin(10, 'liberar', {
    evidencia: {
      tipo: 'verificacion_api_sin_suscripcion',
      verificacion_directa: true,
      cuenta_vendedora_confirmada: true,
      resultados_api: 0,
      paginas_revisadas: 1,
      panel_sin_suscripciones: true,
      panel_sin_actividad: true,
      confirmado_en: '2026-11-29T09:20:55-06:00',
    },
    adminId: 1,
    motivo: 'rechazo por payer y collector mixtos',
  });

  assert.equal(resultado.liberado, true);
  const update = state.updates.find((u) => u.sql.includes("resolucion = 'liberar'"));
  const evidenciaGuardada = JSON.parse(update.params[2]);
  assert.equal(evidenciaGuardada.verificacion_directa, true);
  assert.equal(evidenciaGuardada.motivo_rechazo, 'payer_collector_mix');
});

test('verificación directa libera rechazo 429 por rate limit sin suscripción creada', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'enviado_incierto',
    resolucion: null,
    intentos_verificacion: 2,
    mp_preapproval_id: null,
    http_status: 429,
    mp_error_message: 'Mercado Pago respondió 429 | {"message":"local_rate_limited"}',
    external_reference: 'calorix-nut-5-sub-99-rate',
  };
  const state = makeState({ intento, suscripcion: { suscripcion_id: 99, mp_preapproval_id: null, init_point: null } });
  const resultado = await install(state, 'test').creacion.resolverIntentoAdmin(10, 'liberar', {
    evidencia: {
      tipo: 'verificacion_api_sin_suscripcion',
      verificacion_directa: true,
      cuenta_vendedora_confirmada: true,
      resultados_api: 0,
      paginas_revisadas: 1,
      panel_sin_suscripciones: true,
      panel_sin_actividad: true,
      confirmado_en: '2026-11-29T10:07:40-06:00',
    },
    adminId: 1,
    motivo: 'rate limit de MP sin creación',
  });

  assert.equal(resultado.liberado, true);
  const update = state.updates.find((u) => u.sql.includes("resolucion = 'liberar'"));
  const evidenciaGuardada = JSON.parse(update.params[2]);
  assert.equal(evidenciaGuardada.motivo_rechazo, 'rate_limited');
  assert.equal(evidenciaGuardada.http_status, '429');
});

test('verificación directa libera rechazo por pagador igual al vendedor', async () => {
  const intento = {
    intento_id: 10,
    suscripcion_id: 99,
    usuario_id: 5,
    estatus: 'enviado_incierto',
    resolucion: null,
    intentos_verificacion: 2,
    mp_preapproval_id: null,
    http_status: 400,
    mp_error_message: 'Mercado Pago respondió 400 | {"message":"Payer and collector cannot be the same user"}',
    external_reference: 'calorix-nut-5-sub-99-same-user',
  };
  const state = makeState({ intento, suscripcion: { suscripcion_id: 99, mp_preapproval_id: null, init_point: null } });
  const resultado = await install(state, 'test').creacion.resolverIntentoAdmin(10, 'liberar', {
    evidencia: {
      tipo: 'verificacion_api_sin_suscripcion',
      verificacion_directa: true,
      cuenta_vendedora_confirmada: true,
      resultados_api: 0,
      paginas_revisadas: 1,
      panel_sin_suscripciones: true,
      panel_sin_actividad: true,
      confirmado_en: '2026-11-29T10:55:07-06:00',
    },
    adminId: 1,
    motivo: 'pagador igual al vendedor',
  });

  assert.equal(resultado.liberado, true);
  const update = state.updates.find((u) => u.sql.includes("resolucion = 'liberar'"));
  const evidenciaGuardada = JSON.parse(update.params[2]);
  assert.equal(evidenciaGuardada.motivo_rechazo, 'payer_collector_same');
});
