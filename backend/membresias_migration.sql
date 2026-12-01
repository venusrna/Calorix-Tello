CREATE TABLE IF NOT EXISTS membresia_planes (
  plan_membresia_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  codigo VARCHAR(40) NOT NULL,
  nombre VARCHAR(80) NOT NULL,
  monto DECIMAL(10,2) NOT NULL,
  moneda CHAR(3) NOT NULL DEFAULT 'MXN',
  frecuencia TINYINT UNSIGNED NOT NULL DEFAULT 1,
  frecuencia_tipo VARCHAR(10) NOT NULL DEFAULT 'months',
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (plan_membresia_id),
  UNIQUE KEY uk_membresia_planes_codigo (codigo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_plan_limites (
  limite_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  plan_membresia_id INT UNSIGNED NOT NULL,
  clave VARCHAR(50) NOT NULL,
  valor INT UNSIGNED NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (limite_id),
  UNIQUE KEY uk_membresia_plan_limites_plan_clave (plan_membresia_id, clave),
  KEY idx_membresia_plan_limites_plan (plan_membresia_id),
  CONSTRAINT fk_membresia_plan_limites_plan FOREIGN KEY (plan_membresia_id)
    REFERENCES membresia_planes (plan_membresia_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_suscripciones (
  suscripcion_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id INT UNSIGNED NOT NULL,
  plan_actual_id INT UNSIGNED NOT NULL,
  plan_programado_id INT UNSIGNED NULL,
  operacion_actual_id INT UNSIGNED NULL,
  mp_preapproval_id VARCHAR(64) NULL,
  mp_external_reference VARCHAR(150) NOT NULL,
  payer_email VARCHAR(150) NOT NULL,
  monto_acordado DECIMAL(10,2) NOT NULL,
  moneda_acordada CHAR(3) NOT NULL,
  frecuencia_acordada TINYINT UNSIGNED NOT NULL,
  frecuencia_tipo_acordado VARCHAR(10) NOT NULL,
  init_point VARCHAR(512) NULL,
  mp_status VARCHAR(20) NOT NULL DEFAULT 'pending',
  estatus_cobro VARCHAR(24) NOT NULL DEFAULT 'pendiente_pago',
  estatus_acceso VARCHAR(24) NOT NULL DEFAULT 'pendiente',
  estatus_limites VARCHAR(20) NOT NULL DEFAULT 'dentro',
  mp_collector_id VARCHAR(64) NULL,
  mp_application_id VARCHAR(64) NULL,
  mp_payer_id VARCHAR(64) NULL,
  mp_version INT UNSIGNED NULL DEFAULT 0,
  summarized_semaphore VARCHAR(10) NULL,
  fecha_proximo_cobro DATETIME NULL,
  acceso_hasta DATETIME NULL,
  cambio_aplicacion DATETIME NULL,
  fecha_expiracion_contratacion DATETIME NULL,
  fecha_primer_rechazo DATETIME NULL,
  fecha_limite_tolerancia DATETIME NULL,
  rechazos_consecutivos TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ultimo_rechazo_mp_payment_id VARCHAR(64) NULL,
  ultimo_rechazo_motivo VARCHAR(80) NULL,
  sincronizado_en DATETIME NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (suscripcion_id),
  UNIQUE KEY uk_membresia_suscripciones_preapproval (mp_preapproval_id),
  UNIQUE KEY uk_membresia_suscripciones_external (mp_external_reference),
  KEY idx_membresia_suscripciones_usuario (usuario_id),
  KEY idx_membresia_suscripciones_plan_actual (plan_actual_id),
  KEY idx_membresia_suscripciones_plan_programado (plan_programado_id),
  KEY idx_membresia_suscripciones_operacion_actual (operacion_actual_id),
  KEY idx_membresia_suscripciones_estatus_cobro (estatus_cobro),
  KEY idx_membresia_suscripciones_estatus_acceso (estatus_acceso),
  KEY idx_membresia_suscripciones_expiracion (estatus_cobro, fecha_expiracion_contratacion),
  KEY idx_membresia_suscripciones_tolerancia (estatus_cobro, fecha_limite_tolerancia),
  CONSTRAINT fk_membresia_suscripciones_usuario FOREIGN KEY (usuario_id)
    REFERENCES clinica_usuarios (usuario_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_suscripciones_plan_actual FOREIGN KEY (plan_actual_id)
    REFERENCES membresia_planes (plan_membresia_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_suscripciones_plan_programado FOREIGN KEY (plan_programado_id)
    REFERENCES membresia_planes (plan_membresia_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_operaciones (
  operacion_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  suscripcion_id INT UNSIGNED NOT NULL,
  operacion_padre_id INT UNSIGNED NULL,
  tipo ENUM('cambio_plan','pausa','reactivacion','cancelacion_final') NOT NULL,
  estatus ENUM('pendiente','en_proceso','aplicada','diferida','fallida','revertida') NOT NULL DEFAULT 'pendiente',
  token_idempotencia CHAR(36) NOT NULL,
  confirmacion_token CHAR(36) NULL,
  confirmacion_expira DATETIME NULL,
  plan_nuevo_id INT UNSIGNED NULL,
  monto_nuevo DECIMAL(10,2) NULL,
  moneda_nueva CHAR(3) NULL,
  frecuencia_nueva TINYINT UNSIGNED NULL,
  frecuencia_tipo_nueva VARCHAR(10) NULL,
  via ENUM('reactivar','nueva_contratacion') NULL,
  fecha_solicitud DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_aplicacion DATETIME NULL,
  fecha_estimada_aplicacion DATETIME NULL,
  fecha_fin_acceso DATETIME NULL,
  fecha_reversion DATETIME NULL,
  mp_status_previo VARCHAR(20) NULL,
  mp_status_confirmado VARCHAR(20) NULL,
  mp_version_confirmado INT UNSIGNED NULL,
  intentos TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ultimo_error TEXT NULL,
  notificado TINYINT(1) NOT NULL DEFAULT 0,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (operacion_id),
  UNIQUE KEY uk_membresia_operaciones_token (token_idempotencia),
  KEY idx_membresia_operaciones_suscripcion_tipo (suscripcion_id, tipo),
  KEY idx_membresia_operaciones_aplicacion (estatus, fecha_aplicacion),
  KEY idx_membresia_operaciones_confirmacion (confirmacion_token),
  KEY idx_membresia_operaciones_padre (operacion_padre_id),
  KEY idx_membresia_operaciones_plan_nuevo (plan_nuevo_id),
  CONSTRAINT fk_membresia_operaciones_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_operaciones_padre FOREIGN KEY (operacion_padre_id)
    REFERENCES membresia_operaciones (operacion_id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_operaciones_plan_nuevo FOREIGN KEY (plan_nuevo_id)
    REFERENCES membresia_planes (plan_membresia_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_agregar_fk_suscripcion_operacion$$

CREATE PROCEDURE sp_agregar_fk_suscripcion_operacion()
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'membresia_suscripciones'
      AND CONSTRAINT_NAME = 'fk_membresia_suscripciones_operacion_actual'
      AND CONSTRAINT_TYPE = 'FOREIGN KEY'
  ) THEN
    ALTER TABLE membresia_suscripciones
      ADD CONSTRAINT fk_membresia_suscripciones_operacion_actual FOREIGN KEY (operacion_actual_id)
      REFERENCES membresia_operaciones (operacion_id) ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;
END$$

DELIMITER ;

CALL sp_agregar_fk_suscripcion_operacion();

DROP PROCEDURE IF EXISTS sp_agregar_fk_suscripcion_operacion;

CREATE TABLE IF NOT EXISTS membresia_suscripcion_actual (
  usuario_id INT UNSIGNED NOT NULL,
  suscripcion_id INT UNSIGNED NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (usuario_id),
  UNIQUE KEY uk_membresia_suscripcion_actual_suscripcion (suscripcion_id),
  CONSTRAINT fk_membresia_suscripcion_actual_usuario FOREIGN KEY (usuario_id)
    REFERENCES clinica_usuarios (usuario_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_suscripcion_actual_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_operacion_actual (
  suscripcion_id INT UNSIGNED NOT NULL,
  operacion_id INT UNSIGNED NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (suscripcion_id),
  UNIQUE KEY uk_membresia_operacion_actual_operacion (operacion_id),
  CONSTRAINT fk_membresia_operacion_actual_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_operacion_actual_operacion FOREIGN KEY (operacion_id)
    REFERENCES membresia_operaciones (operacion_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_facturas (
  factura_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  suscripcion_id INT UNSIGNED NOT NULL,
  mp_authorized_payment_id VARCHAR(64) NOT NULL,
  mp_payment_id VARCHAR(64) NULL,
  mp_external_reference VARCHAR(150) NULL,
  tipo VARCHAR(20) NULL,
  estatus_factura VARCHAR(20) NULL,
  mp_summarized VARCHAR(10) NULL,
  estatus_pago VARCHAR(20) NULL,
  status_detail VARCHAR(80) NULL,
  monto DECIMAL(10,2) NOT NULL,
  moneda CHAR(3) NOT NULL,
  fecha_debito DATETIME NULL,
  intento_reintento TINYINT UNSIGNED NULL DEFAULT 0,
  factura_last_modified DATETIME NULL,
  pago_last_updated DATETIME NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  verificado_en DATETIME NULL,
  PRIMARY KEY (factura_id),
  UNIQUE KEY uk_membresia_facturas_authorized (mp_authorized_payment_id),
  KEY idx_membresia_facturas_suscripcion (suscripcion_id),
  KEY idx_membresia_facturas_payment (mp_payment_id),
  KEY idx_membresia_facturas_estatus_pago (estatus_pago),
  CONSTRAINT fk_membresia_facturas_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_webhook_eventos (
  evento_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  fingerprint CHAR(64) NOT NULL,
  topic VARCHAR(60) NOT NULL,
  accion VARCHAR(80) NULL,
  mp_notificacion_id VARCHAR(64) NULL,
  data_id VARCHAR(64) NULL,
  mp_request_id VARCHAR(64) NULL,
  live_mode TINYINT(1) NULL,
  firma_valida TINYINT(1) NOT NULL DEFAULT 0,
  payload TEXT NULL,
  procesado TINYINT(1) NOT NULL DEFAULT 0,
  procesado_en DATETIME NULL,
  error TEXT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (evento_id),
  UNIQUE KEY uk_membresia_webhook_eventos_fingerprint (fingerprint),
  KEY idx_membresia_webhook_eventos_procesado (procesado, creado_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_notificaciones (
  notificacion_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id INT UNSIGNED NOT NULL,
  suscripcion_id INT UNSIGNED NULL,
  operacion_id INT UNSIGNED NULL,
  tipo VARCHAR(50) NOT NULL,
  titulo VARCHAR(120) NULL,
  mensaje VARCHAR(500) NULL,
  datos TEXT NULL,
  leida_en DATETIME NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (notificacion_id),
  UNIQUE KEY uk_membresia_notificaciones_operacion_tipo (operacion_id, tipo),
  KEY idx_membresia_notificaciones_usuario (usuario_id, leida_en),
  KEY idx_membresia_notificaciones_suscripcion (suscripcion_id),
  KEY idx_membresia_notificaciones_operacion (operacion_id),
  CONSTRAINT fk_membresia_notificaciones_usuario FOREIGN KEY (usuario_id)
    REFERENCES clinica_usuarios (usuario_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_notificaciones_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_notificaciones_operacion FOREIGN KEY (operacion_id)
    REFERENCES membresia_operaciones (operacion_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS membresia_estados_historial (
  historial_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  suscripcion_id INT UNSIGNED NOT NULL,
  operacion_id INT UNSIGNED NULL,
  estatus_anterior VARCHAR(24) NULL,
  estatus_nuevo VARCHAR(24) NOT NULL,
  mp_status_anterior VARCHAR(20) NULL,
  mp_status_nuevo VARCHAR(20) NULL,
  origen ENUM('webhook','api','job','admin') NOT NULL,
  motivo VARCHAR(150) NOT NULL,
  referencia VARCHAR(150) NULL,
  mp_notificacion_id VARCHAR(64) NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (historial_id),
  KEY idx_membresia_estados_historial_suscripcion (suscripcion_id),
  KEY idx_membresia_estados_historial_operacion (operacion_id),
  KEY idx_membresia_estados_historial_creado (creado_en),
  CONSTRAINT fk_membresia_estados_historial_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_estados_historial_operacion FOREIGN KEY (operacion_id)
    REFERENCES membresia_operaciones (operacion_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
