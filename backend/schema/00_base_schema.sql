CREATE TABLE IF NOT EXISTS `clinica_citas_evaluaciones` (
  `cita_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` bigint unsigned NOT NULL,
  `cita_anterior_id` bigint unsigned DEFAULT NULL,
  `numero_cita` int unsigned NOT NULL DEFAULT '1',
  `fecha_cita` datetime NOT NULL,
  `equipo_medicion` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'InBody / ACCUNIQ BC310',
  `peso_actual_kg` decimal(6,2) NOT NULL,
  `peso_meta_kg` decimal(6,2) DEFAULT NULL,
  `control_peso_kg` decimal(6,2) DEFAULT NULL,
  `control_grasa_kg` decimal(6,2) DEFAULT NULL,
  `control_musculo_kg` decimal(6,2) DEFAULT NULL,
  `imc` decimal(5,2) DEFAULT NULL,
  `masa_grasa_kg` decimal(6,2) DEFAULT NULL,
  `porcentaje_grasa` decimal(5,2) DEFAULT NULL,
  `masa_muscular_esqueletica_kg` decimal(6,2) DEFAULT NULL,
  `masa_libre_grasa_kg` decimal(6,2) DEFAULT NULL,
  `agua_corporal_total_l` decimal(6,2) DEFAULT NULL,
  `agua_intracelular_l` decimal(6,2) DEFAULT NULL,
  `agua_extracelular_l` decimal(6,2) DEFAULT NULL,
  `relacion_ecw_tbw` decimal(5,3) DEFAULT NULL,
  `grasa_visceral_nivel` decimal(5,2) DEFAULT NULL,
  `tasa_metabolica_basal_kcal` int unsigned DEFAULT NULL,
  `gasto_energetico_total_kcal` int unsigned DEFAULT NULL,
  `delta_peso_vs_cita_anterior_kg` decimal(6,2) DEFAULT NULL,
  `delta_grasa_vs_cita_anterior_kg` decimal(6,2) DEFAULT NULL,
  `delta_musculo_vs_cita_anterior_kg` decimal(6,2) DEFAULT NULL,
  `delta_peso_vs_primera_cita_kg` decimal(6,2) DEFAULT NULL,
  `delta_grasa_vs_primera_cita_kg` decimal(6,2) DEFAULT NULL,
  `delta_musculo_vs_primera_cita_kg` decimal(6,2) DEFAULT NULL,
  `enfoque_sugerido_sistema` enum('deficit_calorico','mantenimiento','superavit_hipertrofia','recomposicion') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'mantenimiento',
  `motivo_enfoque_sistema` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `diagnostico_nutricional` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `recomendaciones_nutriologa` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `es_cita_vigente` tinyint(1) NOT NULL DEFAULT '1',
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `glucosa_mg_dl` decimal(5,2) DEFAULT NULL,
  `presion_sistolica_mmhg` int unsigned DEFAULT NULL,
  `presion_diastolica_mmhg` int unsigned DEFAULT NULL,
  PRIMARY KEY (`cita_id`),
  KEY `idx_citas_paciente_fecha` (`paciente_id`,`fecha_cita`),
  KEY `idx_citas_paciente_vigente` (`paciente_id`,`es_cita_vigente`),
  KEY `idx_citas_anterior` (`cita_anterior_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `clinica_pacientes` (
  `paciente_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned NOT NULL,
  `codigo_expediente` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nombre_completo` varchar(160) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_nacimiento` date NOT NULL,
  `sexo_biologico` enum('M','F') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `estatura_cm` decimal(5,2) NOT NULL,
  `telefono` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estatus_paciente` enum('activo','inactivo','alta','pausa') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'activo',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`paciente_id`),
  UNIQUE KEY `uk_clinica_pacientes_exp` (`codigo_expediente`),
  KEY `idx_clinica_pacientes_usuario` (`usuario_id`),
  KEY `idx_clinica_pacientes_estatus` (`estatus_paciente`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `clinica_usuarios` (
  `usuario_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_completo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('nutriologa','asistente','admin','paciente') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'nutriologa',
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `ultimo_acceso` datetime DEFAULT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`usuario_id`),
  UNIQUE KEY `uk_clinica_usuarios_correo` (`correo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_condicion_especial` (
  `condicion_especial_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_condicion` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `trimestre` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `kcal_extra` int NOT NULL DEFAULT '0',
  `proteina_extra_g` decimal(6,2) NOT NULL DEFAULT '0.00',
  `fuente_referencia` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`condicion_especial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_enfermedades` (
  `enfermedad_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_enfermedad` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `codigo_cie10` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`enfermedad_id`),
  KEY `idx_enfermedad_codigo` (`codigo_cie10`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_estandares_nutricionales` (
  `estandar_id` int unsigned NOT NULL AUTO_INCREMENT,
  `tipo_plan_id` int unsigned NOT NULL,
  `rango_edad_min` int DEFAULT NULL,
  `rango_edad_max` int DEFAULT NULL,
  `genero` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nivel_actividad` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `kcal_referencia` int NOT NULL,
  `pct_cho_min` decimal(5,2) DEFAULT NULL,
  `pct_cho_max` decimal(5,2) DEFAULT NULL,
  `pct_prot_min` decimal(5,2) DEFAULT NULL,
  `pct_prot_max` decimal(5,2) DEFAULT NULL,
  `pct_lip_min` decimal(5,2) DEFAULT NULL,
  `pct_lip_max` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`estandar_id`),
  KEY `idx_estandar_tipo_plan` (`tipo_plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_habitos` (
  `habito_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_habito` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `categoria` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`habito_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_medicamentos` (
  `medicamento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_medicamento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `principio_activo` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`medicamento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_suplementos` (
  `suplemento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_suplemento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`suplemento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `dim_tipo_plan_nutricional` (
  `tipo_plan_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_tipo_plan` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`tipo_plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `finanzas_categorias` (
  `categoria_fin_id` int unsigned NOT NULL AUTO_INCREMENT,
  `tipo_movimiento` enum('ingreso','gasto') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`categoria_fin_id`),
  UNIQUE KEY `uk_fin_cat_tipo_nombre` (`tipo_movimiento`,`nombre_categoria`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `finanzas_movimientos` (
  `movimiento_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tipo_movimiento` enum('ingreso','gasto') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `monto` decimal(12,2) NOT NULL,
  `fecha_movimiento` date NOT NULL,
  `concepto` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'En qué fue el ingreso o gasto',
  `categoria_fin_id` int unsigned DEFAULT NULL,
  `paciente_id` bigint unsigned DEFAULT NULL,
  `cita_id` bigint unsigned DEFAULT NULL,
  `metodo_pago` enum('efectivo','tarjeta','transferencia','otro') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'efectivo',
  `estatus_pago` enum('pagado','pendiente','cancelado') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pagado',
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`movimiento_id`),
  KEY `idx_fin_mov_fecha_tipo` (`fecha_movimiento`,`tipo_movimiento`),
  KEY `idx_fin_mov_categoria` (`categoria_fin_id`),
  KEY `idx_fin_mov_paciente` (`paciente_id`),
  KEY `idx_fin_mov_cita` (`cita_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `menu_opciones` (
  `menu_opcion_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `plan_id` bigint unsigned NOT NULL,
  `nombre_opcion` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Opción 1',
  `descripcion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`menu_opcion_id`),
  KEY `idx_menu_opciones_plan` (`plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `menu_tiempo_alimentos` (
  `menu_alimento_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `menu_opcion_id` bigint unsigned NOT NULL,
  `tiempo_comida_id` bigint unsigned NOT NULL,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `equivalentes_usados` decimal(6,2) NOT NULL DEFAULT '1.00',
  `porcion_sugerida_num` decimal(8,3) NOT NULL DEFAULT '1.000',
  `peso_neto_sugerido_g` decimal(8,2) NOT NULL DEFAULT '0.00',
  `notas_preparacion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`menu_alimento_id`),
  KEY `idx_menu_ta_opcion_tiempo` (`menu_opcion_id`,`tiempo_comida_id`),
  KEY `idx_menu_ta_alimento` (`smae_alimento_id`),
  KEY `fk_menu_ta_tiempo` (`tiempo_comida_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `paciente_condiciones_especiales` (
  `registro_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` bigint unsigned NOT NULL,
  `cita_id` bigint unsigned DEFAULT NULL,
  `condicion_especial_id` int unsigned NOT NULL,
  `semanas_gestacion` decimal(4,1) DEFAULT NULL,
  `fecha_ultima_menstruacion` date DEFAULT NULL,
  `fecha_probable_parto` date DEFAULT NULL,
  `peso_pregestacional_kg` decimal(6,2) DEFAULT NULL,
  `vigente` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_registro` date NOT NULL,
  `observaciones` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`registro_id`),
  KEY `idx_pce_paciente` (`paciente_id`),
  KEY `idx_pce_cita` (`cita_id`),
  KEY `idx_pce_condicion` (`condicion_especial_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `paciente_enfermedades` (
  `paciente_enfermedad_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` bigint unsigned NOT NULL,
  `enfermedad_id` int unsigned DEFAULT NULL,
  `nombre_libre` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo` enum('diagnostico_actual','antecedente_familiar','alergia','intolerancia') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'diagnostico_actual',
  `severidad` enum('leve','moderada','severa','no_especificada') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'no_especificada',
  `fecha_diagnostico` date DEFAULT NULL,
  `activa` tinyint(1) NOT NULL DEFAULT '1',
  `notas` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`paciente_enfermedad_id`),
  KEY `idx_pe_paciente` (`paciente_id`),
  KEY `idx_pe_enfermedad` (`enfermedad_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `paciente_habitos` (
  `paciente_id` bigint unsigned NOT NULL,
  `habito_id` int unsigned NOT NULL,
  `detalle_especifico` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `frecuencia` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`paciente_id`,`habito_id`),
  KEY `idx_ph_habito` (`habito_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `paciente_medicamentos` (
  `paciente_medicamento_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` bigint unsigned NOT NULL,
  `medicamento_id` int unsigned DEFAULT NULL,
  `nombre_libre` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dosis` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `frecuencia` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `notas` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`paciente_medicamento_id`),
  KEY `idx_pm_paciente` (`paciente_id`),
  KEY `idx_pm_medicamento` (`medicamento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `paciente_suplementos` (
  `paciente_suplemento_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` bigint unsigned NOT NULL,
  `suplemento_id` int unsigned DEFAULT NULL,
  `nombre_libre` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dosis` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `frecuencia` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `notas` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`paciente_suplemento_id`),
  KEY `idx_ps_paciente` (`paciente_id`),
  KEY `idx_ps_suplemento` (`suplemento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `plan_distribucion_tiempos` (
  `distribucion_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tiempo_comida_id` bigint unsigned NOT NULL,
  `smae_grupo_id` int unsigned NOT NULL,
  `equivalentes_tiempo` decimal(6,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`distribucion_id`),
  UNIQUE KEY `uk_plan_dist_tiempo_grupo` (`tiempo_comida_id`,`smae_grupo_id`),
  KEY `idx_plan_dist_grupo` (`smae_grupo_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `plan_equivalentes_diarios` (
  `plan_eq_diario_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `plan_id` bigint unsigned NOT NULL,
  `smae_grupo_id` int unsigned NOT NULL,
  `equivalentes_diarios` decimal(6,2) NOT NULL DEFAULT '0.00',
  `kcal_calculadas` decimal(8,2) NOT NULL DEFAULT '0.00',
  `proteina_calculada_g` decimal(7,2) NOT NULL DEFAULT '0.00',
  `lipidos_calculados_g` decimal(7,2) NOT NULL DEFAULT '0.00',
  `hc_calculados_g` decimal(7,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`plan_eq_diario_id`),
  UNIQUE KEY `uk_plan_eq_diario_plan_grupo` (`plan_id`,`smae_grupo_id`),
  KEY `idx_plan_eq_diario_grupo` (`smae_grupo_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `plan_nutricional` (
  `plan_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `paciente_id` bigint unsigned NOT NULL,
  `cita_id` bigint unsigned NOT NULL,
  `numero_version` int unsigned NOT NULL DEFAULT '1',
  `tipo_plan` enum('deficit_calorico','mantenimiento','superavit_hipertrofia','recomposicion') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_plan_id` int unsigned DEFAULT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date DEFAULT NULL,
  `kcal_meta_diaria` decimal(8,2) NOT NULL,
  `proteina_meta_g` decimal(7,2) DEFAULT NULL,
  `lipidos_meta_g` decimal(7,2) DEFAULT NULL,
  `hc_meta_g` decimal(7,2) DEFAULT NULL,
  `estado_aprobacion` enum('borrador_sistema','aprobado_nutriologa') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aprobado_nutriologa',
  `plan_vigente` tinyint(1) NOT NULL DEFAULT '1',
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`plan_id`),
  KEY `idx_plan_paciente_vigente` (`paciente_id`,`plan_vigente`),
  KEY `idx_plan_cita` (`cita_id`),
  KEY `fk_plan_tipo` (`tipo_plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `plan_tiempos_comida` (
  `tiempo_comida_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `plan_id` bigint unsigned NOT NULL,
  `nombre_tiempo` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `orden_comida` int unsigned NOT NULL DEFAULT '1',
  `horario_sugerido` time DEFAULT NULL,
  PRIMARY KEY (`tiempo_comida_id`),
  KEY `idx_plan_tiempos_plan_orden` (`plan_id`,`orden_comida`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `rbac_permisos` (
  `permiso_id` int unsigned NOT NULL AUTO_INCREMENT,
  `clave_permiso` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`permiso_id`),
  UNIQUE KEY `uq_clave_permiso` (`clave_permiso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_alimentos` (
  `smae_alimento_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_grupo_id` int unsigned NOT NULL,
  `codigo_grupo` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL DEFAULT '1.000',
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '1',
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_bruto_g` decimal(8,2) DEFAULT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL DEFAULT '0.00',
  `energia_kcal` decimal(8,2) NOT NULL DEFAULT '0.00',
  `proteina_g` decimal(7,2) NOT NULL DEFAULT '0.00',
  `lipidos_g` decimal(7,2) NOT NULL DEFAULT '0.00',
  `hc_g` decimal(7,2) NOT NULL DEFAULT '0.00',
  `fibra_g` decimal(7,2) DEFAULT NULL,
  `indice_glucemico` decimal(6,2) DEFAULT NULL,
  `carga_glucemica` decimal(6,2) DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`smae_alimento_id`),
  KEY `idx_smae_alimentos_grupo` (`smae_grupo_id`),
  KEY `idx_smae_alimentos_codigo` (`codigo_grupo`),
  KEY `idx_smae_alimentos_nombre` (`nombre_alimento`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_azucares` (
  `eq_azucar_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `subgrupo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_azucar_id`),
  UNIQUE KEY `uk_eq_azucares_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_bebidas_alcoholicas` (
  `eq_alcohol_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_alcohol_id`),
  UNIQUE KEY `uk_eq_alcohol_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_cereales_con_grasa` (
  `eq_cer_cg_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_cer_cg_id`),
  UNIQUE KEY `uk_eq_cer_cg_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_cereales_sin_grasa` (
  `eq_cer_sg_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_cer_sg_id`),
  UNIQUE KEY `uk_eq_cer_sg_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_frutas` (
  `eq_fruta_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_fruta_id`),
  UNIQUE KEY `uk_eq_frutas_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_grasas` (
  `eq_grasa_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `subgrupo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_grasa_id`),
  UNIQUE KEY `uk_eq_grasas_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_leche` (
  `eq_leche_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `subgrupo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_leche_id`),
  UNIQUE KEY `uk_eq_leche_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_leguminosas` (
  `eq_leguminosa_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_leguminosa_id`),
  UNIQUE KEY `uk_eq_leg_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_libres_energia` (
  `eq_libre_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_libre_id`),
  UNIQUE KEY `uk_eq_libres_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_origen_animal` (
  `eq_aoa_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `subgrupo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_aoa_id`),
  UNIQUE KEY `uk_eq_aoa_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_eq_verduras` (
  `eq_verdura_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `smae_alimento_id` bigint unsigned NOT NULL,
  `nombre_alimento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `porcion_base_num` decimal(8,3) NOT NULL,
  `porcion_base_texto` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `unidad_medida` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `peso_neto_g` decimal(8,2) NOT NULL,
  `energia_kcal` decimal(8,2) NOT NULL,
  `proteina_g` decimal(7,2) NOT NULL,
  `lipidos_g` decimal(7,2) NOT NULL,
  `hc_g` decimal(7,2) NOT NULL,
  PRIMARY KEY (`eq_verdura_id`),
  UNIQUE KEY `uk_eq_verduras_alimento` (`smae_alimento_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `smae_grupos` (
  `smae_grupo_id` int unsigned NOT NULL AUTO_INCREMENT,
  `codigo_grupo` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_grupo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `subgrupo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'General',
  `kcal_por_equivalente` decimal(7,2) NOT NULL DEFAULT '0.00',
  `proteina_g_por_eq` decimal(6,2) NOT NULL DEFAULT '0.00',
  `lipidos_g_por_eq` decimal(6,2) NOT NULL DEFAULT '0.00',
  `hc_g_por_eq` decimal(6,2) NOT NULL DEFAULT '0.00',
  `unidades_chc_por_eq` decimal(5,2) NOT NULL DEFAULT '0.00',
  `es_libre_energia` tinyint(1) NOT NULL DEFAULT '0',
  `orden_visual` int unsigned NOT NULL DEFAULT '1',
  PRIMARY KEY (`smae_grupo_id`),
  UNIQUE KEY `uk_smae_grupos_codigo` (`codigo_grupo`),
  UNIQUE KEY `uk_smae_grupos_nombre_sub` (`nombre_grupo`,`subgrupo`),
  KEY `idx_smae_grupos_orden` (`orden_visual`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE IF NOT EXISTS `ui_botones_acciones` (
  `boton_id` int unsigned NOT NULL AUTO_INCREMENT,
  `clave_boton` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `modulo` enum('resumen_paciente','evaluacion_asistida','menus_equivalentes','registrar_pagos_reportes','metricas_clinicas','historial_citas') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `etiqueta_visible` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ruta_destino` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_accion` enum('navegar','abrir_modal','guardar_registro','filtrar_grafica') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'navegar',
  `descripcion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`boton_id`),
  UNIQUE KEY `uk_ui_botones_clave` (`clave_boton`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
ALTER TABLE `clinica_citas_evaluaciones` ADD CONSTRAINT `fk_citas_anterior` FOREIGN KEY (`cita_anterior_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `clinica_citas_evaluaciones` ADD CONSTRAINT `fk_citas_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `clinica_pacientes` ADD CONSTRAINT `fk_clinica_pacientes_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `dim_estandares_nutricionales` ADD CONSTRAINT `fk_estandar_tipo_plan` FOREIGN KEY (`tipo_plan_id`) REFERENCES `dim_tipo_plan_nutricional` (`tipo_plan_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `finanzas_movimientos` ADD CONSTRAINT `fk_fin_mov_categoria` FOREIGN KEY (`categoria_fin_id`) REFERENCES `finanzas_categorias` (`categoria_fin_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `finanzas_movimientos` ADD CONSTRAINT `fk_fin_mov_cita` FOREIGN KEY (`cita_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `finanzas_movimientos` ADD CONSTRAINT `fk_fin_mov_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `menu_opciones` ADD CONSTRAINT `fk_menu_opciones_plan` FOREIGN KEY (`plan_id`) REFERENCES `plan_nutricional` (`plan_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `menu_tiempo_alimentos` ADD CONSTRAINT `fk_menu_ta_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `menu_tiempo_alimentos` ADD CONSTRAINT `fk_menu_ta_opcion` FOREIGN KEY (`menu_opcion_id`) REFERENCES `menu_opciones` (`menu_opcion_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `menu_tiempo_alimentos` ADD CONSTRAINT `fk_menu_ta_tiempo` FOREIGN KEY (`tiempo_comida_id`) REFERENCES `plan_tiempos_comida` (`tiempo_comida_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `paciente_condiciones_especiales` ADD CONSTRAINT `fk_pce_cita` FOREIGN KEY (`cita_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `paciente_condiciones_especiales` ADD CONSTRAINT `fk_pce_condicion` FOREIGN KEY (`condicion_especial_id`) REFERENCES `dim_condicion_especial` (`condicion_especial_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `paciente_condiciones_especiales` ADD CONSTRAINT `fk_pce_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `paciente_enfermedades` ADD CONSTRAINT `fk_pe_enfermedad` FOREIGN KEY (`enfermedad_id`) REFERENCES `dim_enfermedades` (`enfermedad_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `paciente_enfermedades` ADD CONSTRAINT `fk_pe_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `paciente_habitos` ADD CONSTRAINT `fk_ph_habito` FOREIGN KEY (`habito_id`) REFERENCES `dim_habitos` (`habito_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `paciente_habitos` ADD CONSTRAINT `fk_ph_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `paciente_medicamentos` ADD CONSTRAINT `fk_pm_medicamento` FOREIGN KEY (`medicamento_id`) REFERENCES `dim_medicamentos` (`medicamento_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `paciente_medicamentos` ADD CONSTRAINT `fk_pm_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `paciente_suplementos` ADD CONSTRAINT `fk_ps_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `paciente_suplementos` ADD CONSTRAINT `fk_ps_suplemento` FOREIGN KEY (`suplemento_id`) REFERENCES `dim_suplementos` (`suplemento_id`) ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE `plan_distribucion_tiempos` ADD CONSTRAINT `fk_plan_dist_grupo` FOREIGN KEY (`smae_grupo_id`) REFERENCES `smae_grupos` (`smae_grupo_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `plan_distribucion_tiempos` ADD CONSTRAINT `fk_plan_dist_tiempo` FOREIGN KEY (`tiempo_comida_id`) REFERENCES `plan_tiempos_comida` (`tiempo_comida_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `plan_equivalentes_diarios` ADD CONSTRAINT `fk_plan_eq_diario_grupo` FOREIGN KEY (`smae_grupo_id`) REFERENCES `smae_grupos` (`smae_grupo_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `plan_equivalentes_diarios` ADD CONSTRAINT `fk_plan_eq_diario_plan` FOREIGN KEY (`plan_id`) REFERENCES `plan_nutricional` (`plan_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `plan_nutricional` ADD CONSTRAINT `fk_plan_cita` FOREIGN KEY (`cita_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `plan_nutricional` ADD CONSTRAINT `fk_plan_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `plan_nutricional` ADD CONSTRAINT `fk_plan_tipo` FOREIGN KEY (`tipo_plan_id`) REFERENCES `dim_tipo_plan_nutricional` (`tipo_plan_id`);
ALTER TABLE `plan_tiempos_comida` ADD CONSTRAINT `fk_plan_tiempos_plan` FOREIGN KEY (`plan_id`) REFERENCES `plan_nutricional` (`plan_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_alimentos` ADD CONSTRAINT `fk_smae_alimentos_grupo` FOREIGN KEY (`smae_grupo_id`) REFERENCES `smae_grupos` (`smae_grupo_id`) ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE `smae_eq_azucares` ADD CONSTRAINT `fk_eq_azucares_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_bebidas_alcoholicas` ADD CONSTRAINT `fk_eq_alcohol_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_cereales_con_grasa` ADD CONSTRAINT `fk_eq_cer_cg_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_cereales_sin_grasa` ADD CONSTRAINT `fk_eq_cer_sg_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_frutas` ADD CONSTRAINT `fk_eq_frutas_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_grasas` ADD CONSTRAINT `fk_eq_grasas_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_leche` ADD CONSTRAINT `fk_eq_leche_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_leguminosas` ADD CONSTRAINT `fk_eq_leg_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_libres_energia` ADD CONSTRAINT `fk_eq_libres_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_origen_animal` ADD CONSTRAINT `fk_eq_aoa_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE `smae_eq_verduras` ADD CONSTRAINT `fk_eq_verduras_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE;
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_historial_citas_paciente` AS select `c`.`cita_id` AS `cita_id`,`c`.`paciente_id` AS `paciente_id`,`p`.`nombre_completo` AS `paciente`,`p`.`estatus_paciente` AS `estatus_paciente`,`c`.`numero_cita` AS `numero_cita`,`c`.`fecha_cita` AS `fecha_cita`,`c`.`es_cita_vigente` AS `es_cita_vigente`,`c`.`peso_actual_kg` AS `peso_actual_kg`,`c`.`masa_grasa_kg` AS `masa_grasa_kg`,`c`.`porcentaje_grasa` AS `porcentaje_grasa`,`c`.`masa_muscular_esqueletica_kg` AS `masa_muscular_esqueletica_kg`,`c`.`grasa_visceral_nivel` AS `grasa_visceral_nivel`,`c`.`delta_peso_vs_cita_anterior_kg` AS `delta_peso_vs_cita_anterior_kg`,`c`.`delta_grasa_vs_cita_anterior_kg` AS `delta_grasa_vs_cita_anterior_kg`,`c`.`delta_musculo_vs_cita_anterior_kg` AS `delta_musculo_vs_cita_anterior_kg`,`c`.`delta_peso_vs_primera_cita_kg` AS `delta_peso_vs_primera_cita_kg`,`c`.`delta_grasa_vs_primera_cita_kg` AS `delta_grasa_vs_primera_cita_kg`,`c`.`delta_musculo_vs_primera_cita_kg` AS `delta_musculo_vs_primera_cita_kg`,`c`.`enfoque_sugerido_sistema` AS `enfoque_sugerido_sistema`,`c`.`recomendaciones_nutriologa` AS `recomendaciones_nutriologa` from (`clinica_citas_evaluaciones` `c` join `clinica_pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) order by `c`.`paciente_id`,`c`.`fecha_cita`,`c`.`cita_id`;
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_metricas_clinicas_pacientes_activos` AS select count(distinct `p`.`paciente_id`) AS `pacientes_activos_total`,round(avg(`c`.`peso_actual_kg`),2) AS `peso_promedio_kg`,round(avg(`c`.`porcentaje_grasa`),2) AS `grasa_pct_promedio`,round(avg(`c`.`masa_grasa_kg`),2) AS `masa_grasa_promedio_kg`,round(avg(`c`.`masa_muscular_esqueletica_kg`),2) AS `musculo_promedio_kg`,round(avg(`c`.`grasa_visceral_nivel`),2) AS `grasa_visceral_promedio`,round(avg(`c`.`delta_peso_vs_primera_cita_kg`),2) AS `cambio_peso_acumulado_promedio_kg`,round(avg(`c`.`delta_grasa_vs_primera_cita_kg`),2) AS `cambio_grasa_acumulado_promedio_kg`,round(avg(`c`.`delta_musculo_vs_primera_cita_kg`),2) AS `cambio_musculo_acumulado_promedio_kg`,round(avg(`pn`.`kcal_meta_diaria`),0) AS `kcal_meta_promedio` from ((`clinica_pacientes` `p` left join `clinica_citas_evaluaciones` `c` on(((`c`.`paciente_id` = `p`.`paciente_id`) and (`c`.`es_cita_vigente` = 1)))) left join `plan_nutricional` `pn` on(((`pn`.`paciente_id` = `p`.`paciente_id`) and (`pn`.`plan_vigente` = 1)))) where (`p`.`estatus_paciente` = 'activo');
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_reportes_financieros_mensual` AS select year(`finanzas_movimientos`.`fecha_movimiento`) AS `anio`,month(`finanzas_movimientos`.`fecha_movimiento`) AS `mes`,date_format(`finanzas_movimientos`.`fecha_movimiento`,'%Y-%m') AS `periodo_ym`,sum((case when ((`finanzas_movimientos`.`tipo_movimiento` = 'ingreso') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then `finanzas_movimientos`.`monto` else 0.00 end)) AS `total_ingresos`,sum((case when ((`finanzas_movimientos`.`tipo_movimiento` = 'gasto') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then `finanzas_movimientos`.`monto` else 0.00 end)) AS `total_gastos`,sum((case when ((`finanzas_movimientos`.`tipo_movimiento` = 'ingreso') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then `finanzas_movimientos`.`monto` when ((`finanzas_movimientos`.`tipo_movimiento` = 'gasto') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then -(`finanzas_movimientos`.`monto`) else 0.00 end)) AS `balance_neto`,count(0) AS `total_registros` from `finanzas_movimientos` group by `anio`,`mes`,`periodo_ym` order by `periodo_ym` desc;
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_resumen_paciente_vigente` AS select `p`.`paciente_id` AS `paciente_id`,`p`.`nombre_completo` AS `paciente`,`p`.`estatus_paciente` AS `estatus_paciente`,`c`.`cita_id` AS `cita_id`,`c`.`numero_cita` AS `numero_cita`,`c`.`fecha_cita` AS `fecha_cita`,`c`.`peso_actual_kg` AS `peso_actual_kg`,`c`.`peso_meta_kg` AS `peso_meta_kg`,`c`.`porcentaje_grasa` AS `porcentaje_grasa`,`c`.`masa_grasa_kg` AS `masa_grasa_kg`,`c`.`masa_muscular_esqueletica_kg` AS `masa_muscular_esqueletica_kg`,`c`.`tasa_metabolica_basal_kcal` AS `tasa_metabolica_basal_kcal`,`c`.`gasto_energetico_total_kcal` AS `gasto_energetico_total_kcal`,`c`.`diagnostico_nutricional` AS `diagnostico_nutricional`,`c`.`recomendaciones_nutriologa` AS `recomendaciones_nutriologa`,`pn`.`plan_id` AS `plan_id`,`pn`.`tipo_plan` AS `tipo_plan`,`pn`.`kcal_meta_diaria` AS `kcal_meta_diaria`,`sg`.`smae_grupo_id` AS `smae_grupo_id`,`sg`.`codigo_grupo` AS `codigo_grupo`,`sg`.`nombre_grupo` AS `nombre_grupo`,`sg`.`subgrupo` AS `subgrupo`,`sg`.`orden_visual` AS `orden_visual`,`ped`.`equivalentes_diarios` AS `equivalentes_diarios`,`ped`.`kcal_calculadas` AS `kcal_calculadas`,`ped`.`proteina_calculada_g` AS `proteina_calculada_g`,`ped`.`lipidos_calculados_g` AS `lipidos_calculados_g`,`ped`.`hc_calculados_g` AS `hc_calculados_g`,round((`ped`.`hc_calculados_g` / 15.0),2) AS `unidades_chc` from ((((`clinica_pacientes` `p` left join `clinica_citas_evaluaciones` `c` on(((`c`.`paciente_id` = `p`.`paciente_id`) and (`c`.`es_cita_vigente` = 1)))) left join `plan_nutricional` `pn` on(((`pn`.`paciente_id` = `p`.`paciente_id`) and (`pn`.`plan_vigente` = 1)))) left join `plan_equivalentes_diarios` `ped` on((`ped`.`plan_id` = `pn`.`plan_id`))) left join `smae_grupos` `sg` on((`sg`.`smae_grupo_id` = `ped`.`smae_grupo_id`)));
DROP TRIGGER IF EXISTS `trg_citas_before_insert`;
DELIMITER //
SET SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION'//
CREATE TRIGGER `trg_citas_before_insert` BEFORE INSERT ON `clinica_citas_evaluaciones` FOR EACH ROW BEGIN
  DECLARE v_prev_id BIGINT UNSIGNED DEFAULT NULL;
  DECLARE v_prev_peso DECIMAL(6,2) DEFAULT NULL;
  DECLARE v_prev_grasa DECIMAL(6,2) DEFAULT NULL;
  DECLARE v_prev_musculo DECIMAL(6,2) DEFAULT NULL;
  DECLARE v_max_cita INT UNSIGNED DEFAULT 0;

  DECLARE v_init_peso DECIMAL(6,2) DEFAULT NULL;
  DECLARE v_init_grasa DECIMAL(6,2) DEFAULT NULL;
  DECLARE v_init_musculo DECIMAL(6,2) DEFAULT NULL;

  
  SELECT cita_id, peso_actual_kg, masa_grasa_kg, masa_muscular_esqueletica_kg, numero_cita
  INTO v_prev_id, v_prev_peso, v_prev_grasa, v_prev_musculo, v_max_cita
  FROM clinica_citas_evaluaciones
  WHERE paciente_id = NEW.paciente_id
  ORDER BY fecha_cita DESC, cita_id DESC LIMIT 1;

  SELECT peso_actual_kg, masa_grasa_kg, masa_muscular_esqueletica_kg
  INTO v_init_peso, v_init_grasa, v_init_musculo
  FROM clinica_citas_evaluaciones
  WHERE paciente_id = NEW.paciente_id
  ORDER BY fecha_cita ASC, cita_id ASC LIMIT 1;

  
  SET NEW.cita_anterior_id = v_prev_id;
  SET NEW.numero_cita = v_max_cita + 1;

  
  IF v_prev_peso IS NOT NULL THEN
    SET NEW.delta_peso_vs_cita_anterior_kg = ROUND(NEW.peso_actual_kg - v_prev_peso, 2);
  END IF;
  IF v_prev_grasa IS NOT NULL AND NEW.masa_grasa_kg IS NOT NULL THEN
    SET NEW.delta_grasa_vs_cita_anterior_kg = ROUND(NEW.masa_grasa_kg - v_prev_grasa, 2);
  END IF;
  IF v_prev_musculo IS NOT NULL AND NEW.masa_muscular_esqueletica_kg IS NOT NULL THEN
    SET NEW.delta_musculo_vs_cita_anterior_kg = ROUND(NEW.masa_muscular_esqueletica_kg - v_prev_musculo, 2);
  END IF;

  
  IF v_init_peso IS NOT NULL THEN
    SET NEW.delta_peso_vs_primera_cita_kg = ROUND(NEW.peso_actual_kg - v_init_peso, 2);
  ELSE
    SET NEW.delta_peso_vs_primera_cita_kg = 0.00;
  END IF;
  IF v_init_grasa IS NOT NULL AND NEW.masa_grasa_kg IS NOT NULL THEN
    SET NEW.delta_grasa_vs_primera_cita_kg = ROUND(NEW.masa_grasa_kg - v_init_grasa, 2);
  ELSE
    SET NEW.delta_grasa_vs_primera_cita_kg = 0.00;
  END IF;
  IF v_init_musculo IS NOT NULL AND NEW.masa_muscular_esqueletica_kg IS NOT NULL THEN
    SET NEW.delta_musculo_vs_primera_cita_kg = ROUND(NEW.masa_muscular_esqueletica_kg - v_init_musculo, 2);
  ELSE
    SET NEW.delta_musculo_vs_primera_cita_kg = 0.00;
  END IF;
END//
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_plan_after_insert`;
DELIMITER //
SET SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION'//
CREATE TRIGGER `trg_plan_after_insert` BEFORE INSERT ON `plan_nutricional` FOR EACH ROW BEGIN
  IF NEW.plan_vigente = 1 THEN
    UPDATE plan_nutricional
    SET plan_vigente = 0
    WHERE paciente_id = NEW.paciente_id;
  END IF;
END//
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_plan_eq_diario_before_insert`;
DELIMITER //
SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO'//
CREATE TRIGGER `trg_plan_eq_diario_before_insert` BEFORE INSERT ON `plan_equivalentes_diarios` FOR EACH ROW BEGIN
  DECLARE v_kcal DECIMAL(7,2) DEFAULT 0.00;
  DECLARE v_prot DECIMAL(6,2) DEFAULT 0.00;
  DECLARE v_lip DECIMAL(6,2) DEFAULT 0.00;
  DECLARE v_hc DECIMAL(6,2) DEFAULT 0.00;

  SELECT `kcal_por_equivalente`, `proteina_g_por_eq`, `lipidos_g_por_eq`, `hc_g_por_eq`
  INTO v_kcal, v_prot, v_lip, v_hc
  FROM `smae_grupos`
  WHERE `smae_grupo_id` = NEW.`smae_grupo_id`;

  SET NEW.`kcal_calculadas` = ROUND(NEW.`equivalentes_diarios` * v_kcal, 2);
  SET NEW.`proteina_calculada_g` = ROUND(NEW.`equivalentes_diarios` * v_prot, 2);
  SET NEW.`lipidos_calculados_g` = ROUND(NEW.`equivalentes_diarios` * v_lip, 2);
  SET NEW.`hc_calculados_g` = ROUND(NEW.`equivalentes_diarios` * v_hc, 2);
END//
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_plan_eq_diario_before_update`;
DELIMITER //
SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO'//
CREATE TRIGGER `trg_plan_eq_diario_before_update` BEFORE UPDATE ON `plan_equivalentes_diarios` FOR EACH ROW BEGIN
  DECLARE v_kcal DECIMAL(7,2) DEFAULT 0.00;
  DECLARE v_prot DECIMAL(6,2) DEFAULT 0.00;
  DECLARE v_lip DECIMAL(6,2) DEFAULT 0.00;
  DECLARE v_hc DECIMAL(6,2) DEFAULT 0.00;

  SELECT `kcal_por_equivalente`, `proteina_g_por_eq`, `lipidos_g_por_eq`, `hc_g_por_eq`
  INTO v_kcal, v_prot, v_lip, v_hc
  FROM `smae_grupos`
  WHERE `smae_grupo_id` = NEW.`smae_grupo_id`;

  SET NEW.`kcal_calculadas` = ROUND(NEW.`equivalentes_diarios` * v_kcal, 2);
  SET NEW.`proteina_calculada_g` = ROUND(NEW.`equivalentes_diarios` * v_prot, 2);
  SET NEW.`lipidos_calculados_g` = ROUND(NEW.`equivalentes_diarios` * v_lip, 2);
  SET NEW.`hc_calculados_g` = ROUND(NEW.`equivalentes_diarios` * v_hc, 2);
END//
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_smae_alimento_after_insert`;
DELIMITER //
SET SQL_MODE='NO_AUTO_VALUE_ON_ZERO'//
CREATE TRIGGER `trg_smae_alimento_after_insert` AFTER INSERT ON `smae_alimentos` FOR EACH ROW BEGIN
  DECLARE v_subgrupo VARCHAR(100) DEFAULT 'General';
  SELECT `subgrupo` INTO v_subgrupo FROM `smae_grupos` WHERE `smae_grupo_id` = NEW.`smae_grupo_id` LIMIT 1;

  IF NEW.`codigo_grupo` = 'VERD' THEN
    INSERT INTO `smae_eq_verduras` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` = 'FRUT' THEN
    INSERT INTO `smae_eq_frutas` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` = 'CER_SG' THEN
    INSERT INTO `smae_eq_cereales_sin_grasa` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` = 'CER_CG' THEN
    INSERT INTO `smae_eq_cereales_con_grasa` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` = 'LEG' THEN
    INSERT INTO `smae_eq_leguminosas` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` IN ('AOA_MBG', 'AOA_BG', 'AOA_MG', 'AOA_AG') THEN
    INSERT INTO `smae_eq_origen_animal` (`smae_alimento_id`, `subgrupo`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, v_subgrupo, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `subgrupo` = VALUES(`subgrupo`), `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` IN ('LEC_DES', 'LEC_SEM', 'LEC_ENT', 'LEC_AZU') THEN
    INSERT INTO `smae_eq_leche` (`smae_alimento_id`, `subgrupo`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, v_subgrupo, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `subgrupo` = VALUES(`subgrupo`), `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` IN ('GRA_SP', 'GRA_CP') THEN
    INSERT INTO `smae_eq_grasas` (`smae_alimento_id`, `subgrupo`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, v_subgrupo, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `subgrupo` = VALUES(`subgrupo`), `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` IN ('AZU_SG', 'AZU_CG') THEN
    INSERT INTO `smae_eq_azucares` (`smae_alimento_id`, `subgrupo`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, v_subgrupo, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `subgrupo` = VALUES(`subgrupo`), `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` = 'LIB_ENE' THEN
    INSERT INTO `smae_eq_libres_energia` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  ELSEIF NEW.`codigo_grupo` = 'BEB_ALC' THEN
    INSERT INTO `smae_eq_bebidas_alcoholicas` (`smae_alimento_id`, `nombre_alimento`, `porcion_base_num`, `porcion_base_texto`, `unidad_medida`, `peso_neto_g`, `energia_kcal`, `proteina_g`, `lipidos_g`, `hc_g`)
    VALUES (NEW.`smae_alimento_id`, NEW.`nombre_alimento`, NEW.`porcion_base_num`, NEW.`porcion_base_texto`, NEW.`unidad_medida`, NEW.`peso_neto_g`, NEW.`energia_kcal`, NEW.`proteina_g`, NEW.`lipidos_g`, NEW.`hc_g`)
    ON DUPLICATE KEY UPDATE `nombre_alimento` = VALUES(`nombre_alimento`), `porcion_base_num` = VALUES(`porcion_base_num`), `porcion_base_texto` = VALUES(`porcion_base_texto`), `unidad_medida` = VALUES(`unidad_medida`), `peso_neto_g` = VALUES(`peso_neto_g`), `energia_kcal` = VALUES(`energia_kcal`), `proteina_g` = VALUES(`proteina_g`), `lipidos_g` = VALUES(`lipidos_g`), `hc_g` = VALUES(`hc_g`);
  END IF;
END//
DELIMITER ;
SET SQL_MODE=DEFAULT;
