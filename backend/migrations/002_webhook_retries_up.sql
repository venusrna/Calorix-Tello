ALTER TABLE membresia_webhook_eventos
  ADD COLUMN estatus_procesamiento ENUM('pendiente','en_proceso','procesado','fallido') NOT NULL DEFAULT 'pendiente' AFTER procesado,
  ADD COLUMN intentos TINYINT UNSIGNED NOT NULL DEFAULT 0 AFTER estatus_procesamiento,
  ADD COLUMN siguiente_intento DATETIME NULL AFTER intentos,
  ADD COLUMN iniciado_en DATETIME NULL AFTER siguiente_intento,
  ADD COLUMN suscripcion_id INT UNSIGNED NULL AFTER iniciado_en,
  ADD CONSTRAINT fk_membresia_webhook_eventos_suscripcion FOREIGN KEY (suscripcion_id)
    REFERENCES membresia_suscripciones (suscripcion_id) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD KEY idx_membresia_webhook_worker (estatus_procesamiento, siguiente_intento, creado_en),
  ADD KEY idx_membresia_webhook_recuperacion (estatus_procesamiento, iniciado_en, evento_id);

ALTER TABLE membresia_notificaciones
  ADD COLUMN evento_id INT UNSIGNED NULL AFTER operacion_id,
  ADD CONSTRAINT fk_membresia_notificaciones_evento FOREIGN KEY (evento_id)
    REFERENCES membresia_webhook_eventos (evento_id) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD KEY idx_membresia_notificaciones_evento (evento_id),
  ADD UNIQUE KEY uk_membresia_notificaciones_evento_tipo (evento_id, tipo);

UPDATE membresia_webhook_eventos
SET estatus_procesamiento = 'procesado'
WHERE procesado = 1;

UPDATE membresia_webhook_eventos
SET estatus_procesamiento = 'pendiente',
    intentos = 1,
    siguiente_intento = NOW()
WHERE procesado = 0 AND error IS NOT NULL;

UPDATE membresia_webhook_eventos
SET estatus_procesamiento = 'pendiente',
    intentos = 0,
    siguiente_intento = NOW()
WHERE procesado = 0 AND error IS NULL;
