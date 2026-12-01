ALTER TABLE membresia_estados_historial
  DROP INDEX uk_membresia_estados_historial_clave,
  DROP COLUMN clave_idempotencia;

ALTER TABLE membresia_notificaciones
  DROP INDEX uk_membresia_notificaciones_clave,
  DROP COLUMN clave_idempotencia;

ALTER TABLE membresia_suscripciones
  DROP COLUMN ultimo_pago_aprobado_en,
  DROP COLUMN ultimo_pago_aprobado_id,
  DROP COLUMN fecha_reactivacion,
  DROP COLUMN fecha_suspension;
