CREATE TABLE IF NOT EXISTS membresia_creacion_intentos (
  intento_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  suscripcion_id INT UNSIGNED NOT NULL,
  usuario_id INT UNSIGNED NOT NULL,
  external_reference VARCHAR(150) NOT NULL,
  token_solicitud CHAR(36) NOT NULL,
  estatus ENUM('preparado','enviado_incierto','confirmado','no_enviada','anomalia_duplicados','requiere_revision') NOT NULL DEFAULT 'preparado',
  http_status VARCHAR(10) NULL,
  mp_error_code VARCHAR(80) NULL,
  mp_error_message TEXT NULL,
  mp_request_id VARCHAR(64) NULL,
  mp_preapproval_id VARCHAR(64) NULL,
  evidencia TEXT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  enviado_en DATETIME NULL,
  confirmado_en DATETIME NULL,
  ultima_verificacion_en DATETIME NULL,
  siguiente_verificacion_en DATETIME NULL,
  intentos_verificacion TINYINT UNSIGNED NOT NULL DEFAULT 0,
  resolucion ENUM('adoptar','liberar','mantener_incierto') NULL,
  resuelto_por INT UNSIGNED NULL,
  resuelto_en DATETIME NULL,
  resolucion_motivo VARCHAR(500) NULL,
  PRIMARY KEY (intento_id),
  UNIQUE KEY uk_membresia_creacion_intentos_token (token_solicitud),
  KEY idx_membresia_creacion_intentos_suscripcion (suscripcion_id),
  KEY idx_membresia_creacion_intentos_usuario (usuario_id),
  KEY idx_membresia_creacion_intentos_estatus (estatus, siguiente_verificacion_en),
  CONSTRAINT fk_membresia_creacion_intentos_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_membresia_creacion_intentos_usuario FOREIGN KEY (usuario_id)
    REFERENCES clinica_usuarios (usuario_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE membresia_suscripciones
  ADD COLUMN fase_creacion ENUM('sin_intento','preparado','enviado_incierto','confirmado','no_enviada','anomalia_duplicados','requiere_revision') NOT NULL DEFAULT 'sin_intento' AFTER estatus_cobro,
  ADD COLUMN intento_actual_id INT UNSIGNED NULL AFTER fase_creacion;

UPDATE membresia_suscripciones
SET fase_creacion = CASE
  WHEN mp_preapproval_id IS NOT NULL THEN 'confirmado'
  WHEN estatus_cobro IN ('en_proceso_creacion','reconciliar_creacion','pendiente_pago') THEN 'enviado_incierto'
  ELSE 'sin_intento'
END;

ALTER TABLE membresia_suscripciones
  ADD CONSTRAINT fk_membresia_suscripciones_intento_actual FOREIGN KEY (intento_actual_id)
    REFERENCES membresia_creacion_intentos (intento_id) ON DELETE SET NULL ON UPDATE CASCADE;
