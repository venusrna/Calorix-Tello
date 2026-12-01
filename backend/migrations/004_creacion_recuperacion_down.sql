ALTER TABLE membresia_suscripciones
  DROP FOREIGN KEY fk_membresia_suscripciones_intento_actual,
  DROP COLUMN intento_actual_id,
  DROP COLUMN fase_creacion;

DROP TABLE IF EXISTS membresia_creacion_intentos;
