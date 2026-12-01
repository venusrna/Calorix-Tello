UPDATE membresia_webhook_eventos
SET procesado = CASE WHEN estatus_procesamiento = 'procesado' THEN 1 ELSE 0 END;

ALTER TABLE membresia_notificaciones
  DROP INDEX uk_membresia_notificaciones_evento_tipo,
  DROP INDEX idx_membresia_notificaciones_evento,
  DROP FOREIGN KEY fk_membresia_notificaciones_evento,
  DROP COLUMN evento_id;

ALTER TABLE membresia_webhook_eventos
  DROP FOREIGN KEY fk_membresia_webhook_eventos_suscripcion,
  DROP INDEX idx_membresia_webhook_recuperacion,
  DROP INDEX idx_membresia_webhook_worker,
  DROP COLUMN suscripcion_id,
  DROP COLUMN iniciado_en,
  DROP COLUMN siguiente_intento,
  DROP COLUMN intentos,
  DROP COLUMN estatus_procesamiento;
