ALTER TABLE membresia_suscripciones
  ADD COLUMN fecha_suspension DATETIME NULL AFTER fecha_limite_tolerancia,
  ADD COLUMN fecha_reactivacion DATETIME NULL AFTER fecha_suspension,
  ADD COLUMN ultimo_pago_aprobado_id VARCHAR(64) NULL AFTER ultimo_rechazo_motivo,
  ADD COLUMN ultimo_pago_aprobado_en DATETIME NULL AFTER ultimo_pago_aprobado_id;

ALTER TABLE membresia_notificaciones
  ADD COLUMN clave_idempotencia CHAR(64) NULL AFTER evento_id;

UPDATE membresia_notificaciones
SET clave_idempotencia = SHA2(CONCAT('notif|', notificacion_id), 256)
WHERE clave_idempotencia IS NULL;

ALTER TABLE membresia_notificaciones
  MODIFY COLUMN clave_idempotencia CHAR(64) NOT NULL,
  ADD UNIQUE KEY uk_membresia_notificaciones_clave (clave_idempotencia);

ALTER TABLE membresia_estados_historial
  ADD COLUMN clave_idempotencia CHAR(64) NULL AFTER mp_notificacion_id;

UPDATE membresia_estados_historial
SET clave_idempotencia = SHA2(CONCAT('hist|', historial_id), 256)
WHERE clave_idempotencia IS NULL;

ALTER TABLE membresia_estados_historial
  MODIFY COLUMN clave_idempotencia CHAR(64) NOT NULL,
  ADD UNIQUE KEY uk_membresia_estados_historial_clave (clave_idempotencia);
