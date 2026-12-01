-- MySQL dump 10.13  Distrib 8.0.40, for Win64 (x86_64)
--
-- Host: localhost    Database: consultorio_nutricion_integral
-- ------------------------------------------------------
-- Server version	8.0.40

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `clinica_citas_evaluaciones`
--

DROP TABLE IF EXISTS `clinica_citas_evaluaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinica_citas_evaluaciones` (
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
  KEY `idx_citas_anterior` (`cita_anterior_id`),
  CONSTRAINT `fk_citas_anterior` FOREIGN KEY (`cita_anterior_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_citas_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinica_citas_evaluaciones`
--

LOCK TABLES `clinica_citas_evaluaciones` WRITE;
/*!40000 ALTER TABLE `clinica_citas_evaluaciones` DISABLE KEYS */;
INSERT INTO `clinica_citas_evaluaciones` VALUES (1,1,NULL,1,'2026-11-23 17:34:39','InBody / ACCUNIQ BC310',72.00,NULL,NULL,NULL,NULL,24.50,NULL,22.00,30.50,NULL,37.00,NULL,NULL,NULL,4.00,1550,1800,NULL,NULL,NULL,0.00,0.00,0.00,'mantenimiento',NULL,'Paciente en estado nutricional adecuado. Se prescribe plan balanceado.','• Consumir al menos 2 litros de agua simple al día.\n• Realizar 30 minutos de actividad física aeróbica.\n• Evitar bebidas azucaradas y ultraprocesados.',0,'2026-11-23 17:34:38',NULL,120,80),(2,1,1,2,'2026-11-23 17:34:42','InBody / ACCUNIQ BC310',72.00,NULL,NULL,NULL,NULL,24.50,NULL,22.00,30.50,NULL,37.00,NULL,NULL,NULL,4.00,1550,1800,0.00,NULL,0.00,0.00,0.00,0.00,'mantenimiento',NULL,'Paciente en estado nutricional adecuado. Se prescribe plan balanceado.','• Consumir al menos 2 litros de agua simple al día.\n• Realizar 30 minutos de actividad física aeróbica.\n• Evitar bebidas azucaradas y ultraprocesados.',0,'2026-11-23 17:34:42',NULL,120,80),(3,1,2,3,'2026-11-24 08:12:35','InBody / ACCUNIQ BC310',72.00,NULL,NULL,NULL,NULL,24.00,NULL,22.00,30.50,NULL,38.00,NULL,NULL,NULL,4.00,1500,1800,0.00,NULL,0.00,0.00,0.00,0.00,'mantenimiento',NULL,'Paciente en estado nutricional adecuado. Se prescribe plan balanceado.','• Consumir al menos 2 litros de agua simple al día.\n• Realizar 30 minutos de actividad física aeróbica.\n• Evitar bebidas azucaradas y ultraprocesados.',0,'2026-11-24 08:12:34',NULL,120,80),(4,2,NULL,1,'2026-11-25 09:39:52','InBody / ACCUNIQ BC310',72.00,NULL,NULL,NULL,NULL,24.50,NULL,22.00,30.50,NULL,37.00,NULL,NULL,NULL,4.00,1550,1800,NULL,NULL,NULL,0.00,0.00,0.00,'mantenimiento',NULL,'Paciente en estado nutricional adecuado. Se prescribe plan balanceado.','• Consumir al menos 2 litros de agua simple al día.\n• Realizar 30 minutos de actividad física aeróbica.\n• Evitar bebidas azucaradas y ultraprocesados.',1,'2026-11-25 09:39:51',NULL,120,80),(5,1,3,4,'2026-11-26 10:28:36','InBody / ACCUNIQ BC310',72.00,NULL,NULL,NULL,NULL,0.00,NULL,22.00,30.50,NULL,NULL,NULL,NULL,NULL,4.00,NULL,1411,0.00,NULL,0.00,0.00,0.00,0.00,'mantenimiento',NULL,NULL,NULL,1,'2026-11-26 10:28:35',NULL,NULL,NULL);
/*!40000 ALTER TABLE `clinica_citas_evaluaciones` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_citas_before_insert` BEFORE INSERT ON `clinica_citas_evaluaciones` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `clinica_pacientes`
--

DROP TABLE IF EXISTS `clinica_pacientes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinica_pacientes` (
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
  KEY `idx_clinica_pacientes_estatus` (`estatus_paciente`),
  CONSTRAINT `fk_clinica_pacientes_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinica_pacientes`
--

LOCK TABLES `clinica_pacientes` WRITE;
/*!40000 ALTER TABLE `clinica_pacientes` DISABLE KEYS */;
INSERT INTO `clinica_pacientes` VALUES (1,1,'EXP-535437','Ana Perez','2002-11-15','F',160.00,'4871458151','anaperez@gmail.com','activo','2026-11-23 17:12:15','2026-11-23 17:12:15'),(2,1,'EXP-743447','Juan Rodriguez','2000-12-02','M',170.00,'4871289774','juanrodriguez@gmail.com','activo','2026-11-23 17:15:43','2026-11-23 17:15:43');
/*!40000 ALTER TABLE `clinica_pacientes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `clinica_usuarios`
--

DROP TABLE IF EXISTS `clinica_usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clinica_usuarios` (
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
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinica_usuarios`
--

LOCK TABLES `clinica_usuarios` WRITE;
/*!40000 ALTER TABLE `clinica_usuarios` DISABLE KEYS */;
INSERT INTO `clinica_usuarios` VALUES (1,'Pamela Rodriguez','pamela@gmail.com','scrypt$7369fbfabc02919b3a1a3cabddef53eb$7bc8d28cd22a6fbe9455333de66e38762c6c45f1888e447afa80e114505cd70ecf65dc79899ddcdbfb4c5cbb586c4b08ebb1cc83e550dc17b0a1eba35ae62bca','nutriologa',1,NULL,'2026-11-23 17:12:15'),(2,'Admin Calorix','soportecalorix3312@gmail.com','scrypt$f49de783036391d8130d2497dfd61d35$dae431ae985ac943092744f6674c5a19e4dc142fed58db356de1b0bf2a2f0f2de2db14d394e072e1fd6a84f5efc7ebdbb7ad592a3bfd08f803984649e9278ffd','admin',1,NULL,'2026-11-27 12:27:02'),(3,'Elizabeth Fernandez','elizabeth@gmail.com','scrypt$7775a13328c3dfb1934ce3d66436b6f0$47ecea0716f69c977b05e530f5995022f8536e0348a3a766b254103b4bc8ad4e9d9aacf8216971797ba8872fd50ec491318b178b2b31a5aa2fa0d565dbcf19ae','nutriologa',1,NULL,'2026-11-27 13:02:23'),(4,'Paciente','paciente@gmail.com','scrypt$06d338b6a247fa37cb02ebdae8dba77b$02f099cd45fb52b649f6248a67974b089e686a161ac0c437c5c450255d6c29613615391c6e3beb1d3e780a57cc881f59938f8d37a024a1285baf7479fdc364c1','paciente',1,NULL,'2026-11-27 16:22:42'),(5,'Nutri�loga TEST Calorix','test_user_7345130202380543437@testuser.com','scrypt$1f2e2718cca0947158b5026136a46f2d$985e2b10c3bbba4e133e4c5ea60f8747d848ba28b4ffe6040d6f25a98af6be0ca12699b917c04d211c3107665b82851a6a6d7e88a0905a5f645ecacdd74c6252','nutriologa',1,NULL,'2026-11-28 14:26:35');
/*!40000 ALTER TABLE `clinica_usuarios` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_condicion_especial`
--

DROP TABLE IF EXISTS `dim_condicion_especial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_condicion_especial` (
  `condicion_especial_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_condicion` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `trimestre` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `kcal_extra` int NOT NULL DEFAULT '0',
  `proteina_extra_g` decimal(6,2) NOT NULL DEFAULT '0.00',
  `fuente_referencia` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`condicion_especial_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_condicion_especial`
--

LOCK TABLES `dim_condicion_especial` WRITE;
/*!40000 ALTER TABLE `dim_condicion_especial` DISABLE KEYS */;
INSERT INTO `dim_condicion_especial` VALUES (1,'Sin condición especial / habitual',NULL,0,0.00,'Referencia general',1),(2,'Embarazo 1er trimestre','1°',0,1.00,'SMAE / Guías clínicas de nutrición',1),(3,'Embarazo 2do trimestre','2°',340,25.00,'SMAE / Guías clínicas de nutrición',1),(4,'Embarazo 3er trimestre','3°',452,25.00,'SMAE / Guías clínicas de nutrición',1),(5,'Lactancia materna (0-6 meses)',NULL,500,25.00,'SMAE / Guías clínicas de nutrición',1),(6,'Lactancia materna (>6 meses)',NULL,400,25.00,'SMAE / Guías clínicas de nutrición',1);
/*!40000 ALTER TABLE `dim_condicion_especial` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_enfermedades`
--

DROP TABLE IF EXISTS `dim_enfermedades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_enfermedades` (
  `enfermedad_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_enfermedad` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `codigo_cie10` varchar(15) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`enfermedad_id`),
  KEY `idx_enfermedad_codigo` (`codigo_cie10`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_enfermedades`
--

LOCK TABLES `dim_enfermedades` WRITE;
/*!40000 ALTER TABLE `dim_enfermedades` DISABLE KEYS */;
INSERT INTO `dim_enfermedades` VALUES (1,'Diabetes Mellitus Tipo 2','E11','Metabólica',NULL),(2,'Hipertensión Arterial','I10','Cardiovascular',NULL),(3,'Dislipidemia','E78.5','Metabólica',NULL),(4,'Obesidad','E66','Metabólica',NULL),(5,'Síndrome de Ovario Poliquístico','E28.2','Endócrina',NULL),(6,'Hipotiroidismo','E03.9','Endócrina',NULL);
/*!40000 ALTER TABLE `dim_enfermedades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_estandares_nutricionales`
--

DROP TABLE IF EXISTS `dim_estandares_nutricionales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_estandares_nutricionales` (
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
  KEY `idx_estandar_tipo_plan` (`tipo_plan_id`),
  CONSTRAINT `fk_estandar_tipo_plan` FOREIGN KEY (`tipo_plan_id`) REFERENCES `dim_tipo_plan_nutricional` (`tipo_plan_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_estandares_nutricionales`
--

LOCK TABLES `dim_estandares_nutricionales` WRITE;
/*!40000 ALTER TABLE `dim_estandares_nutricionales` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_estandares_nutricionales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_habitos`
--

DROP TABLE IF EXISTS `dim_habitos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_habitos` (
  `habito_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_habito` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `categoria` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`habito_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_habitos`
--

LOCK TABLES `dim_habitos` WRITE;
/*!40000 ALTER TABLE `dim_habitos` DISABLE KEYS */;
INSERT INTO `dim_habitos` VALUES (1,'Sedentarismo','Actividad física',NULL),(2,'Consumo de alcohol frecuente','Tóxicos',NULL),(3,'Tabaquismo','Tóxicos',NULL),(4,'Trasnoche frecuente','Sueño',NULL),(5,'Estrés crónico','Salud mental',NULL),(6,'Consumo alto de ultraprocesados','Alimentación',NULL),(7,'Actividad física: Muy activo','Actividad física',NULL),(8,'Actividad física: Activo','Actividad física',NULL),(9,'Actividad física: Regular','Actividad física',NULL),(10,'Actividad física: Ligero','Actividad física',NULL),(11,'Actividad física: Sedentario','Actividad física',NULL),(12,'Consumo de agua menor a 1.5 L/día','Alimentación',NULL),(13,'Ayuno prolongado','Alimentación',NULL),(14,'Consumo alto de azúcares','Alimentación',NULL);
/*!40000 ALTER TABLE `dim_habitos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_medicamentos`
--

DROP TABLE IF EXISTS `dim_medicamentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_medicamentos` (
  `medicamento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_medicamento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `principio_activo` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`medicamento_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_medicamentos`
--

LOCK TABLES `dim_medicamentos` WRITE;
/*!40000 ALTER TABLE `dim_medicamentos` DISABLE KEYS */;
INSERT INTO `dim_medicamentos` VALUES (1,'Metformina','Metformina','Antidiabético',NULL),(2,'Losartán','Losartán potásico','Antihipertensivo',NULL),(3,'Atorvastatina','Atorvastatina cálcica','Hipolipemiante',NULL),(4,'Levotiroxina','Levotiroxina sódica','Hormonal',NULL),(5,'Omeprazol','Omeprazol','Gastrointestinal',NULL),(6,'Fentermina','Clorhidrato de fentermina','Anorexígeno / Control de peso',NULL),(7,'Anticonceptivo oral','Etinilestradiol / Levonorgestrel','Hormonal / Anticonceptivo',NULL),(8,'Orlistat','Orlistat','Control de peso',NULL),(9,'Sibutramina','Sibutramina','Control de peso',NULL),(10,'Alopurinol','Alopurinol','Metabólico',NULL),(11,'Enalapril','Maleato de enalapril','Antihipertensivo',NULL),(12,'Glibenclamida','Glibenclamida','Antidiabético',NULL);
/*!40000 ALTER TABLE `dim_medicamentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_suplementos`
--

DROP TABLE IF EXISTS `dim_suplementos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_suplementos` (
  `suplemento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_suplemento` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`suplemento_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_suplementos`
--

LOCK TABLES `dim_suplementos` WRITE;
/*!40000 ALTER TABLE `dim_suplementos` DISABLE KEYS */;
INSERT INTO `dim_suplementos` VALUES (1,'Proteína de Suero (Whey)','Proteína',NULL),(2,'Creatina Monohidratada','Deportivo',NULL),(3,'Vitamina D3','Vitamina',NULL),(4,'Omega 3','Ácido graso',NULL),(5,'Multivitamínico','Vitamina',NULL),(6,'Inositol (Mio-inositol)','Metabólico / SOP',NULL),(7,'Complejo B (B1, B2, B6, B12)','Vitamina',NULL),(8,'Vitamina B12','Vitamina',NULL),(9,'Magnesio','Mineral',NULL),(10,'Zinc','Mineral',NULL),(11,'Colágeno Hidrolizado','Estructural',NULL),(12,'L-Carnitina','Deportivo / Quema grasa',NULL),(13,'Proteína Vegetal','Proteína',NULL),(14,'BCAA','Deportivo',NULL),(15,'Hierro','Mineral',NULL);
/*!40000 ALTER TABLE `dim_suplementos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_tipo_plan_nutricional`
--

DROP TABLE IF EXISTS `dim_tipo_plan_nutricional`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_tipo_plan_nutricional` (
  `tipo_plan_id` int unsigned NOT NULL AUTO_INCREMENT,
  `nombre_tipo_plan` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`tipo_plan_id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_tipo_plan_nutricional`
--

LOCK TABLES `dim_tipo_plan_nutricional` WRITE;
/*!40000 ALTER TABLE `dim_tipo_plan_nutricional` DISABLE KEYS */;
INSERT INTO `dim_tipo_plan_nutricional` VALUES (1,'Pérdida de peso','Plan con déficit calórico para bajar grasa'),(2,'Ganancia muscular','Plan con superávit para hipertrofia'),(3,'Mantenimiento','Plan normocalórico para mantener el peso'),(4,'Diabetes','Plan clínico para control glucémico'),(5,'Hipertensión','Plan clínico bajo en sodio'),(6,'Dislipidemia','Plan clínico para control de colesterol/triglicéridos'),(7,'Deportivo - Resistencia','Plan alto en carbohidratos para deportes de fondo'),(8,'Deportivo - Fuerza','Plan alto en proteína para levantamiento/potencia'),(9,'Embarazo - 1er Trimestre','Plan con requerimientos del primer trimestre'),(10,'Embarazo - 2do Trimestre','Plan con requerimientos del segundo trimestre'),(11,'Embarazo - 3er Trimestre','Plan con requerimientos del tercer trimestre'),(12,'Lactancia','Plan para mujer lactante'),(13,'Post-parto','Plan para recuperación post-parto');
/*!40000 ALTER TABLE `dim_tipo_plan_nutricional` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `finanzas_categorias`
--

DROP TABLE IF EXISTS `finanzas_categorias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `finanzas_categorias` (
  `categoria_fin_id` int unsigned NOT NULL AUTO_INCREMENT,
  `tipo_movimiento` enum('ingreso','gasto') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre_categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`categoria_fin_id`),
  UNIQUE KEY `uk_fin_cat_tipo_nombre` (`tipo_movimiento`,`nombre_categoria`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `finanzas_categorias`
--

LOCK TABLES `finanzas_categorias` WRITE;
/*!40000 ALTER TABLE `finanzas_categorias` DISABLE KEYS */;
INSERT INTO `finanzas_categorias` VALUES (1,'ingreso','Consulta nutricional'),(2,'ingreso','Evaluación InBody / ACCUNIQ'),(4,'ingreso','Paquete'),(3,'ingreso','Plan / Seguimiento'),(7,'gasto','Equipo / Mantenimiento'),(8,'gasto','Otros gastos'),(5,'gasto','Renta de consultorio'),(6,'gasto','Servicios e insumos');
/*!40000 ALTER TABLE `finanzas_categorias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `finanzas_movimientos`
--

DROP TABLE IF EXISTS `finanzas_movimientos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `finanzas_movimientos` (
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
  KEY `idx_fin_mov_cita` (`cita_id`),
  CONSTRAINT `fk_fin_mov_categoria` FOREIGN KEY (`categoria_fin_id`) REFERENCES `finanzas_categorias` (`categoria_fin_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_fin_mov_cita` FOREIGN KEY (`cita_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_fin_mov_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `finanzas_movimientos`
--

LOCK TABLES `finanzas_movimientos` WRITE;
/*!40000 ALTER TABLE `finanzas_movimientos` DISABLE KEYS */;
/*!40000 ALTER TABLE `finanzas_movimientos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_estados_historial`
--

DROP TABLE IF EXISTS `membresia_estados_historial`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_estados_historial` (
  `historial_id` int unsigned NOT NULL AUTO_INCREMENT,
  `suscripcion_id` int unsigned NOT NULL,
  `operacion_id` int unsigned DEFAULT NULL,
  `estatus_anterior` varchar(24) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estatus_nuevo` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mp_status_anterior` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_status_nuevo` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `origen` enum('webhook','api','job','admin') COLLATE utf8mb4_unicode_ci NOT NULL,
  `motivo` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `referencia` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_notificacion_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `clave_idempotencia` char(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`historial_id`),
  UNIQUE KEY `uk_membresia_estados_historial_clave` (`clave_idempotencia`),
  KEY `idx_membresia_estados_historial_suscripcion` (`suscripcion_id`),
  KEY `idx_membresia_estados_historial_operacion` (`operacion_id`),
  KEY `idx_membresia_estados_historial_creado` (`creado_en`),
  CONSTRAINT `fk_membresia_estados_historial_operacion` FOREIGN KEY (`operacion_id`) REFERENCES `membresia_operaciones` (`operacion_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_estados_historial_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_estados_historial`
--

LOCK TABLES `membresia_estados_historial` WRITE;
/*!40000 ALTER TABLE `membresia_estados_historial` DISABLE KEYS */;
/*!40000 ALTER TABLE `membresia_estados_historial` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_facturas`
--

DROP TABLE IF EXISTS `membresia_facturas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_facturas` (
  `factura_id` int unsigned NOT NULL AUTO_INCREMENT,
  `suscripcion_id` int unsigned NOT NULL,
  `mp_authorized_payment_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mp_payment_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_external_reference` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tipo` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estatus_factura` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_summarized` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estatus_pago` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status_detail` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `monto` decimal(10,2) NOT NULL,
  `moneda` char(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_debito` datetime DEFAULT NULL,
  `intento_reintento` tinyint unsigned DEFAULT '0',
  `factura_last_modified` datetime DEFAULT NULL,
  `pago_last_updated` datetime DEFAULT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `verificado_en` datetime DEFAULT NULL,
  PRIMARY KEY (`factura_id`),
  UNIQUE KEY `uk_membresia_facturas_authorized` (`mp_authorized_payment_id`),
  KEY `idx_membresia_facturas_suscripcion` (`suscripcion_id`),
  KEY `idx_membresia_facturas_payment` (`mp_payment_id`),
  KEY `idx_membresia_facturas_estatus_pago` (`estatus_pago`),
  CONSTRAINT `fk_membresia_facturas_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_facturas`
--

LOCK TABLES `membresia_facturas` WRITE;
/*!40000 ALTER TABLE `membresia_facturas` DISABLE KEYS */;
INSERT INTO `membresia_facturas` VALUES (1,1,'7034402087','191105342035','calorix-nut-5-sub-1-5df5266d-bbb5-4f58-82bf-757b8bff4372','recurring','processed',NULL,'approved','accredited',499.00,'MXN','2026-11-28 21:27:43',1,'2026-11-28 21:27:44','2026-11-28 21:27:48','2026-11-28 15:33:01','2026-11-28 16:09:44','2026-11-28 16:09:44');
/*!40000 ALTER TABLE `membresia_facturas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_notificaciones`
--

DROP TABLE IF EXISTS `membresia_notificaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_notificaciones` (
  `notificacion_id` int unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned NOT NULL,
  `suscripcion_id` int unsigned DEFAULT NULL,
  `operacion_id` int unsigned DEFAULT NULL,
  `evento_id` int unsigned DEFAULT NULL,
  `clave_idempotencia` char(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `titulo` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mensaje` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `datos` text COLLATE utf8mb4_unicode_ci,
  `leida_en` datetime DEFAULT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notificacion_id`),
  UNIQUE KEY `uk_membresia_notificaciones_clave` (`clave_idempotencia`),
  UNIQUE KEY `uk_membresia_notificaciones_operacion_tipo` (`operacion_id`,`tipo`),
  UNIQUE KEY `uk_membresia_notificaciones_evento_tipo` (`evento_id`,`tipo`),
  KEY `idx_membresia_notificaciones_usuario` (`usuario_id`,`leida_en`),
  KEY `idx_membresia_notificaciones_suscripcion` (`suscripcion_id`),
  KEY `idx_membresia_notificaciones_operacion` (`operacion_id`),
  KEY `idx_membresia_notificaciones_evento` (`evento_id`),
  CONSTRAINT `fk_membresia_notificaciones_evento` FOREIGN KEY (`evento_id`) REFERENCES `membresia_webhook_eventos` (`evento_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_notificaciones_operacion` FOREIGN KEY (`operacion_id`) REFERENCES `membresia_operaciones` (`operacion_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_notificaciones_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_notificaciones_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_notificaciones`
--

LOCK TABLES `membresia_notificaciones` WRITE;
/*!40000 ALTER TABLE `membresia_notificaciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `membresia_notificaciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_operacion_actual`
--

DROP TABLE IF EXISTS `membresia_operacion_actual`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_operacion_actual` (
  `suscripcion_id` int unsigned NOT NULL,
  `operacion_id` int unsigned NOT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`suscripcion_id`),
  UNIQUE KEY `uk_membresia_operacion_actual_operacion` (`operacion_id`),
  CONSTRAINT `fk_membresia_operacion_actual_operacion` FOREIGN KEY (`operacion_id`) REFERENCES `membresia_operaciones` (`operacion_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_operacion_actual_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_operacion_actual`
--

LOCK TABLES `membresia_operacion_actual` WRITE;
/*!40000 ALTER TABLE `membresia_operacion_actual` DISABLE KEYS */;
/*!40000 ALTER TABLE `membresia_operacion_actual` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_operaciones`
--

DROP TABLE IF EXISTS `membresia_operaciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_operaciones` (
  `operacion_id` int unsigned NOT NULL AUTO_INCREMENT,
  `suscripcion_id` int unsigned NOT NULL,
  `operacion_padre_id` int unsigned DEFAULT NULL,
  `tipo` enum('cambio_plan','pausa','reactivacion','cancelacion_final') COLLATE utf8mb4_unicode_ci NOT NULL,
  `estatus` enum('pendiente','en_proceso','aplicada','diferida','fallida','revertida') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `token_idempotencia` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `confirmacion_token` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `confirmacion_expira` datetime DEFAULT NULL,
  `plan_nuevo_id` int unsigned DEFAULT NULL,
  `monto_nuevo` decimal(10,2) DEFAULT NULL,
  `moneda_nueva` char(3) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `frecuencia_nueva` tinyint unsigned DEFAULT NULL,
  `frecuencia_tipo_nueva` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `via` enum('reactivar','nueva_contratacion') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_solicitud` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_aplicacion` datetime DEFAULT NULL,
  `fecha_estimada_aplicacion` datetime DEFAULT NULL,
  `fecha_fin_acceso` datetime DEFAULT NULL,
  `fecha_reversion` datetime DEFAULT NULL,
  `mp_status_previo` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_status_confirmado` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_version_confirmado` int unsigned DEFAULT NULL,
  `intentos` tinyint unsigned NOT NULL DEFAULT '0',
  `ultimo_error` text COLLATE utf8mb4_unicode_ci,
  `notificado` tinyint(1) NOT NULL DEFAULT '0',
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`operacion_id`),
  UNIQUE KEY `uk_membresia_operaciones_token` (`token_idempotencia`),
  KEY `idx_membresia_operaciones_suscripcion_tipo` (`suscripcion_id`,`tipo`),
  KEY `idx_membresia_operaciones_aplicacion` (`estatus`,`fecha_aplicacion`),
  KEY `idx_membresia_operaciones_confirmacion` (`confirmacion_token`),
  KEY `idx_membresia_operaciones_padre` (`operacion_padre_id`),
  KEY `idx_membresia_operaciones_plan_nuevo` (`plan_nuevo_id`),
  CONSTRAINT `fk_membresia_operaciones_padre` FOREIGN KEY (`operacion_padre_id`) REFERENCES `membresia_operaciones` (`operacion_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_operaciones_plan_nuevo` FOREIGN KEY (`plan_nuevo_id`) REFERENCES `membresia_planes` (`plan_membresia_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_operaciones_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_operaciones`
--

LOCK TABLES `membresia_operaciones` WRITE;
/*!40000 ALTER TABLE `membresia_operaciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `membresia_operaciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_plan_limites`
--

DROP TABLE IF EXISTS `membresia_plan_limites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_plan_limites` (
  `limite_id` int unsigned NOT NULL AUTO_INCREMENT,
  `plan_membresia_id` int unsigned NOT NULL,
  `clave` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `valor` int unsigned NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`limite_id`),
  UNIQUE KEY `uk_membresia_plan_limites_plan_clave` (`plan_membresia_id`,`clave`),
  KEY `idx_membresia_plan_limites_plan` (`plan_membresia_id`),
  CONSTRAINT `fk_membresia_plan_limites_plan` FOREIGN KEY (`plan_membresia_id`) REFERENCES `membresia_planes` (`plan_membresia_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_plan_limites`
--

LOCK TABLES `membresia_plan_limites` WRITE;
/*!40000 ALTER TABLE `membresia_plan_limites` DISABLE KEYS */;
INSERT INTO `membresia_plan_limites` VALUES (1,1,'pacientes_activos',50,1,'2026-11-28 12:56:16',NULL),(2,1,'almacenamiento_mb',5120,1,'2026-11-28 12:56:16',NULL),(3,2,'pacientes_activos',100,1,'2026-11-28 12:56:16',NULL),(4,2,'almacenamiento_mb',10240,1,'2026-11-28 12:56:16',NULL),(5,3,'pacientes_activos',150,1,'2026-11-28 12:56:16',NULL),(6,3,'almacenamiento_mb',20480,1,'2026-11-28 12:56:16',NULL);
/*!40000 ALTER TABLE `membresia_plan_limites` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_planes`
--

DROP TABLE IF EXISTS `membresia_planes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_planes` (
  `plan_membresia_id` int unsigned NOT NULL AUTO_INCREMENT,
  `codigo` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `moneda` char(3) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MXN',
  `frecuencia` tinyint unsigned NOT NULL DEFAULT '1',
  `frecuencia_tipo` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'months',
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`plan_membresia_id`),
  UNIQUE KEY `uk_membresia_planes_codigo` (`codigo`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_planes`
--

LOCK TABLES `membresia_planes` WRITE;
/*!40000 ALTER TABLE `membresia_planes` DISABLE KEYS */;
INSERT INTO `membresia_planes` VALUES (1,'estandar','Estándar',499.00,'MXN',1,'months',1,'2026-11-28 12:56:16',NULL),(2,'crecimiento','Crecimiento',699.00,'MXN',1,'months',1,'2026-11-28 12:56:16',NULL),(3,'integral','Integral',899.00,'MXN',1,'months',1,'2026-11-28 12:56:16',NULL);
/*!40000 ALTER TABLE `membresia_planes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_suscripcion_actual`
--

DROP TABLE IF EXISTS `membresia_suscripcion_actual`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_suscripcion_actual` (
  `usuario_id` int unsigned NOT NULL,
  `suscripcion_id` int unsigned NOT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`usuario_id`),
  UNIQUE KEY `uk_membresia_suscripcion_actual_suscripcion` (`suscripcion_id`),
  CONSTRAINT `fk_membresia_suscripcion_actual_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripcion_actual_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_suscripcion_actual`
--

LOCK TABLES `membresia_suscripcion_actual` WRITE;
/*!40000 ALTER TABLE `membresia_suscripcion_actual` DISABLE KEYS */;
INSERT INTO `membresia_suscripcion_actual` VALUES (5,1,'2026-11-28 14:33:08');
/*!40000 ALTER TABLE `membresia_suscripcion_actual` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_suscripciones`
--

DROP TABLE IF EXISTS `membresia_suscripciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_suscripciones` (
  `suscripcion_id` int unsigned NOT NULL AUTO_INCREMENT,
  `usuario_id` int unsigned NOT NULL,
  `plan_actual_id` int unsigned NOT NULL,
  `plan_programado_id` int unsigned DEFAULT NULL,
  `operacion_actual_id` int unsigned DEFAULT NULL,
  `mp_preapproval_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_external_reference` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payer_email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `monto_acordado` decimal(10,2) NOT NULL,
  `moneda_acordada` char(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `frecuencia_acordada` tinyint unsigned NOT NULL,
  `frecuencia_tipo_acordado` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `init_point` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `estatus_cobro` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente_pago',
  `estatus_acceso` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `estatus_limites` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'dentro',
  `mp_collector_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_application_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_payer_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_version` int unsigned DEFAULT '0',
  `summarized_semaphore` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_proximo_cobro` datetime DEFAULT NULL,
  `acceso_hasta` datetime DEFAULT NULL,
  `cambio_aplicacion` datetime DEFAULT NULL,
  `fecha_expiracion_contratacion` datetime DEFAULT NULL,
  `fecha_primer_rechazo` datetime DEFAULT NULL,
  `fecha_limite_tolerancia` datetime DEFAULT NULL,
  `fecha_suspension` datetime DEFAULT NULL,
  `fecha_reactivacion` datetime DEFAULT NULL,
  `rechazos_consecutivos` tinyint unsigned NOT NULL DEFAULT '0',
  `ultimo_rechazo_mp_payment_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ultimo_rechazo_motivo` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ultimo_pago_aprobado_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ultimo_pago_aprobado_en` datetime DEFAULT NULL,
  `sincronizado_en` datetime DEFAULT NULL,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `actualizado_en` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`suscripcion_id`),
  UNIQUE KEY `uk_membresia_suscripciones_external` (`mp_external_reference`),
  UNIQUE KEY `uk_membresia_suscripciones_preapproval` (`mp_preapproval_id`),
  KEY `idx_membresia_suscripciones_usuario` (`usuario_id`),
  KEY `idx_membresia_suscripciones_plan_actual` (`plan_actual_id`),
  KEY `idx_membresia_suscripciones_plan_programado` (`plan_programado_id`),
  KEY `idx_membresia_suscripciones_operacion_actual` (`operacion_actual_id`),
  KEY `idx_membresia_suscripciones_estatus_cobro` (`estatus_cobro`),
  KEY `idx_membresia_suscripciones_estatus_acceso` (`estatus_acceso`),
  KEY `idx_membresia_suscripciones_expiracion` (`estatus_cobro`,`fecha_expiracion_contratacion`),
  KEY `idx_membresia_suscripciones_tolerancia` (`estatus_cobro`,`fecha_limite_tolerancia`),
  CONSTRAINT `fk_membresia_suscripciones_operacion_actual` FOREIGN KEY (`operacion_actual_id`) REFERENCES `membresia_operaciones` (`operacion_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_plan_actual` FOREIGN KEY (`plan_actual_id`) REFERENCES `membresia_planes` (`plan_membresia_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_plan_programado` FOREIGN KEY (`plan_programado_id`) REFERENCES `membresia_planes` (`plan_membresia_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_suscripciones`
--

LOCK TABLES `membresia_suscripciones` WRITE;
/*!40000 ALTER TABLE `membresia_suscripciones` DISABLE KEYS */;
INSERT INTO `membresia_suscripciones` VALUES (1,5,1,NULL,NULL,'af5c8b82b5b84b3cad0241c1713caa29','calorix-nut-5-sub-1-5df5266d-bbb5-4f58-82bf-757b8bff4372','test_user_7345130202380543437@testuser.com',499.00,'MXN',1,'months','https://www.mercadopago.com.mx/subscriptions/checkout?preapproval_id=af5c8b82b5b84b3cad0241c1713caa29','authorized','al_corriente','activo','dentro','3887137756','8344912751397981','3887137770',0,'green','2026-12-28 21:27:42','2026-12-28 21:27:42',NULL,'2026-12-05 15:03:47',NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-11-28 16:09:44','2026-11-28 14:33:08','2026-11-28 16:09:44');
/*!40000 ALTER TABLE `membresia_suscripciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `membresia_webhook_eventos`
--

DROP TABLE IF EXISTS `membresia_webhook_eventos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_webhook_eventos` (
  `evento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `fingerprint` char(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `topic` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `accion` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_notificacion_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_request_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `live_mode` tinyint(1) DEFAULT NULL,
  `firma_valida` tinyint(1) NOT NULL DEFAULT '0',
  `payload` text COLLATE utf8mb4_unicode_ci,
  `procesado` tinyint(1) NOT NULL DEFAULT '0',
  `estatus_procesamiento` enum('pendiente','en_proceso','procesado','fallido') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pendiente',
  `intentos` tinyint unsigned NOT NULL DEFAULT '0',
  `siguiente_intento` datetime DEFAULT NULL,
  `iniciado_en` datetime DEFAULT NULL,
  `suscripcion_id` int unsigned DEFAULT NULL,
  `procesado_en` datetime DEFAULT NULL,
  `error` text COLLATE utf8mb4_unicode_ci,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`evento_id`),
  UNIQUE KEY `uk_membresia_webhook_eventos_fingerprint` (`fingerprint`),
  KEY `idx_membresia_webhook_eventos_procesado` (`procesado`,`creado_en`),
  KEY `fk_membresia_webhook_eventos_suscripcion` (`suscripcion_id`),
  KEY `idx_membresia_webhook_worker` (`estatus_procesamiento`,`siguiente_intento`,`creado_en`),
  KEY `idx_membresia_webhook_recuperacion` (`estatus_procesamiento`,`iniciado_en`,`evento_id`),
  CONSTRAINT `fk_membresia_webhook_eventos_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_webhook_eventos`
--

LOCK TABLES `membresia_webhook_eventos` WRITE;
/*!40000 ALTER TABLE `membresia_webhook_eventos` DISABLE KEYS */;
INSERT INTO `membresia_webhook_eventos` VALUES (1,'09c5664f4748b7162ee3de510e0ae1c2d57ba450f6e0c31e1a6b1bc0a3aa92a8','payment','payment.created','987654321','simulated_payment_001','REQ-SIM-001',0,1,'{\"date_created\":\"2026-11-28T20:50:16Z\",\"live_mode\":false,\"data\":{\"id\":\"simulated_payment_001\"},\"api_version\":\"v1\",\"id\":987654321,\"type\":\"payment\",\"user_id\":3887137756,\"action\":\"payment.created\"}',0,'pendiente',4,'2026-11-28 17:32:09',NULL,NULL,NULL,'Mercado Pago respondió 404 | Mercado Pago respondió 404 | Mercado Pago respondió 404 | Mercado Pago respondió 404','2026-11-28 14:50:16'),(3,'8a8a863cfeae74cff8c3a0831a701f6559c38b133452a6e11d2ad2d1fff8fcf0','payment','payment.created','700001','test_invalid_001','REQ-TEST_INVALID_001',1,1,'{\"date_created\":\"2026-11-28T21:39:42Z\",\"live_mode\":true,\"data\":{\"id\":\"TEST_INVALID_001\"},\"api_version\":\"v1\",\"id\":700001,\"type\":\"payment\",\"user_id\":3887137756,\"action\":\"payment.created\"}',0,'pendiente',4,'2026-11-28 17:31:24',NULL,NULL,NULL,'Mercado Pago respondió 404 | Mercado Pago respondió 404 | Mercado Pago respondió 404 | Mercado Pago respondió 404','2026-11-28 15:39:42'),(4,'1fb5cb47542791ba25b6b88a4f27e6ed5a953d7614fe9e113f171817d976a3e0','mp-connect','mp-connect.created','700001','test_upper_001','REQ-TEST_UPPER_001',1,1,'{\"date_created\":\"2026-11-28T21:39:42Z\",\"live_mode\":true,\"data\":{\"id\":\"TEST_UPPER_001\"},\"api_version\":\"v1\",\"id\":700001,\"type\":\"mp-connect\",\"user_id\":3887137756,\"action\":\"mp-connect.created\"}',1,'procesado',0,NULL,NULL,NULL,'2026-11-28 15:39:42',NULL,'2026-11-28 15:39:42'),(6,'28757e1d42502cfb6c7831ebbb21288cba8b1f06f45ff40d53e7ad2fe9b9c66d','payment','payment.created','700010','191105342035','REQ-REAL-001',1,1,'{\"date_created\":\"2026-11-28T21:41:06Z\",\"live_mode\":true,\"data\":{\"id\":\"191105342035\"},\"api_version\":\"v1\",\"id\":700010,\"type\":\"payment\",\"user_id\":3887137756,\"action\":\"payment.created\"}',1,'procesado',0,NULL,NULL,NULL,'2026-11-28 15:41:07',NULL,'2026-11-28 15:41:06'),(7,'19c319e426b584d4af9b6ef4bb48630bfca720209745aa6b68149278b0ba1d0e','mp-connect','mp-connect.created','800002','test_stageb_ignored','REQ-TEST_STAGEB_IGNORED-800002',1,1,'{\"date_created\":\"2026-11-28T22:09:02Z\",\"live_mode\":true,\"data\":{\"id\":\"TEST_STAGEB_IGNORED\"},\"api_version\":\"v1\",\"id\":800002,\"type\":\"mp-connect\",\"user_id\":3887137756,\"action\":\"mp-connect.created\"}',1,'procesado',0,NULL,NULL,NULL,'2026-11-28 16:09:02',NULL,'2026-11-28 16:09:02'),(9,'9c2a5cbf38665e996fc45f70e7345915ba8d2e210ebeb5a381764cca59c1f389','payment','payment.created','800003','test_stageb_error','REQ-TEST_STAGEB_ERROR-800003',1,1,'{\"date_created\":\"2026-11-28T22:09:02Z\",\"live_mode\":true,\"data\":{\"id\":\"TEST_STAGEB_ERROR\"},\"api_version\":\"v1\",\"id\":800003,\"type\":\"payment\",\"user_id\":3887137756,\"action\":\"payment.created\"}',0,'pendiente',4,'2026-11-28 17:31:24',NULL,NULL,NULL,'Mercado Pago respondió 404 | Mercado Pago respondió 404 | Mercado Pago respondió 404 | Mercado Pago respondió 404','2026-11-28 16:09:02'),(10,'0f1f6ab1973c1ae730c003d34fdacf16e8dbc6abde7dc3b2fc7813bf50f086f9','payment','payment.created','800004','191105342035','REQ-STAGEB-REAL',1,1,'{\"date_created\":\"2026-11-28T22:09:43Z\",\"live_mode\":true,\"data\":{\"id\":\"191105342035\"},\"api_version\":\"v1\",\"id\":800004,\"type\":\"payment\",\"user_id\":3887137756,\"action\":\"payment.created\"}',1,'procesado',0,NULL,NULL,1,'2026-11-28 16:09:44',NULL,'2026-11-28 16:09:43'),(11,'test-stageb-stale-fingerprint','mp-connect','mp-connect.created',NULL,'TEST_STAGEB_STALE',NULL,NULL,1,'{}',1,'procesado',1,NULL,NULL,NULL,'2026-11-28 16:11:23',NULL,'2026-11-28 16:10:18'),(12,'test-stageb-stale-fingerprint-2','mp-connect','mp-connect.created',NULL,'TEST_STAGEB_STALE2',NULL,NULL,1,'{}',1,'procesado',1,NULL,NULL,NULL,'2026-11-28 16:11:53',NULL,'2026-11-28 16:10:44'),(13,'test-stageb-auto-fingerprint','mp-connect','mp-connect.created',NULL,'TEST_STAGEB_AUTO',NULL,NULL,1,'{}',1,'procesado',1,NULL,NULL,NULL,'2026-11-28 16:13:38',NULL,'2026-11-28 16:12:36');
/*!40000 ALTER TABLE `membresia_webhook_eventos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `menu_opciones`
--

DROP TABLE IF EXISTS `menu_opciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `menu_opciones` (
  `menu_opcion_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `plan_id` bigint unsigned NOT NULL,
  `nombre_opcion` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Opción 1',
  `descripcion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`menu_opcion_id`),
  KEY `idx_menu_opciones_plan` (`plan_id`),
  CONSTRAINT `fk_menu_opciones_plan` FOREIGN KEY (`plan_id`) REFERENCES `plan_nutricional` (`plan_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `menu_opciones`
--

LOCK TABLES `menu_opciones` WRITE;
/*!40000 ALTER TABLE `menu_opciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `menu_opciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `menu_tiempo_alimentos`
--

DROP TABLE IF EXISTS `menu_tiempo_alimentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `menu_tiempo_alimentos` (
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
  KEY `fk_menu_ta_tiempo` (`tiempo_comida_id`),
  CONSTRAINT `fk_menu_ta_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_menu_ta_opcion` FOREIGN KEY (`menu_opcion_id`) REFERENCES `menu_opciones` (`menu_opcion_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_menu_ta_tiempo` FOREIGN KEY (`tiempo_comida_id`) REFERENCES `plan_tiempos_comida` (`tiempo_comida_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `menu_tiempo_alimentos`
--

LOCK TABLES `menu_tiempo_alimentos` WRITE;
/*!40000 ALTER TABLE `menu_tiempo_alimentos` DISABLE KEYS */;
/*!40000 ALTER TABLE `menu_tiempo_alimentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paciente_condiciones_especiales`
--

DROP TABLE IF EXISTS `paciente_condiciones_especiales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paciente_condiciones_especiales` (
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
  KEY `idx_pce_condicion` (`condicion_especial_id`),
  CONSTRAINT `fk_pce_cita` FOREIGN KEY (`cita_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pce_condicion` FOREIGN KEY (`condicion_especial_id`) REFERENCES `dim_condicion_especial` (`condicion_especial_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_pce_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paciente_condiciones_especiales`
--

LOCK TABLES `paciente_condiciones_especiales` WRITE;
/*!40000 ALTER TABLE `paciente_condiciones_especiales` DISABLE KEYS */;
/*!40000 ALTER TABLE `paciente_condiciones_especiales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paciente_enfermedades`
--

DROP TABLE IF EXISTS `paciente_enfermedades`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paciente_enfermedades` (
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
  KEY `idx_pe_enfermedad` (`enfermedad_id`),
  CONSTRAINT `fk_pe_enfermedad` FOREIGN KEY (`enfermedad_id`) REFERENCES `dim_enfermedades` (`enfermedad_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pe_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paciente_enfermedades`
--

LOCK TABLES `paciente_enfermedades` WRITE;
/*!40000 ALTER TABLE `paciente_enfermedades` DISABLE KEYS */;
/*!40000 ALTER TABLE `paciente_enfermedades` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paciente_habitos`
--

DROP TABLE IF EXISTS `paciente_habitos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paciente_habitos` (
  `paciente_id` bigint unsigned NOT NULL,
  `habito_id` int unsigned NOT NULL,
  `detalle_especifico` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `frecuencia` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`paciente_id`,`habito_id`),
  KEY `idx_ph_habito` (`habito_id`),
  CONSTRAINT `fk_ph_habito` FOREIGN KEY (`habito_id`) REFERENCES `dim_habitos` (`habito_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ph_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paciente_habitos`
--

LOCK TABLES `paciente_habitos` WRITE;
/*!40000 ALTER TABLE `paciente_habitos` DISABLE KEYS */;
/*!40000 ALTER TABLE `paciente_habitos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paciente_medicamentos`
--

DROP TABLE IF EXISTS `paciente_medicamentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paciente_medicamentos` (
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
  KEY `idx_pm_medicamento` (`medicamento_id`),
  CONSTRAINT `fk_pm_medicamento` FOREIGN KEY (`medicamento_id`) REFERENCES `dim_medicamentos` (`medicamento_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pm_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paciente_medicamentos`
--

LOCK TABLES `paciente_medicamentos` WRITE;
/*!40000 ALTER TABLE `paciente_medicamentos` DISABLE KEYS */;
/*!40000 ALTER TABLE `paciente_medicamentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `paciente_suplementos`
--

DROP TABLE IF EXISTS `paciente_suplementos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paciente_suplementos` (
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
  KEY `idx_ps_suplemento` (`suplemento_id`),
  CONSTRAINT `fk_ps_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ps_suplemento` FOREIGN KEY (`suplemento_id`) REFERENCES `dim_suplementos` (`suplemento_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `paciente_suplementos`
--

LOCK TABLES `paciente_suplementos` WRITE;
/*!40000 ALTER TABLE `paciente_suplementos` DISABLE KEYS */;
/*!40000 ALTER TABLE `paciente_suplementos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `plan_distribucion_tiempos`
--

DROP TABLE IF EXISTS `plan_distribucion_tiempos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_distribucion_tiempos` (
  `distribucion_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tiempo_comida_id` bigint unsigned NOT NULL,
  `smae_grupo_id` int unsigned NOT NULL,
  `equivalentes_tiempo` decimal(6,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`distribucion_id`),
  UNIQUE KEY `uk_plan_dist_tiempo_grupo` (`tiempo_comida_id`,`smae_grupo_id`),
  KEY `idx_plan_dist_grupo` (`smae_grupo_id`),
  CONSTRAINT `fk_plan_dist_grupo` FOREIGN KEY (`smae_grupo_id`) REFERENCES `smae_grupos` (`smae_grupo_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_plan_dist_tiempo` FOREIGN KEY (`tiempo_comida_id`) REFERENCES `plan_tiempos_comida` (`tiempo_comida_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_distribucion_tiempos`
--

LOCK TABLES `plan_distribucion_tiempos` WRITE;
/*!40000 ALTER TABLE `plan_distribucion_tiempos` DISABLE KEYS */;
/*!40000 ALTER TABLE `plan_distribucion_tiempos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `plan_equivalentes_diarios`
--

DROP TABLE IF EXISTS `plan_equivalentes_diarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_equivalentes_diarios` (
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
  KEY `idx_plan_eq_diario_grupo` (`smae_grupo_id`),
  CONSTRAINT `fk_plan_eq_diario_grupo` FOREIGN KEY (`smae_grupo_id`) REFERENCES `smae_grupos` (`smae_grupo_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_plan_eq_diario_plan` FOREIGN KEY (`plan_id`) REFERENCES `plan_nutricional` (`plan_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_equivalentes_diarios`
--

LOCK TABLES `plan_equivalentes_diarios` WRITE;
/*!40000 ALTER TABLE `plan_equivalentes_diarios` DISABLE KEYS */;
/*!40000 ALTER TABLE `plan_equivalentes_diarios` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_plan_eq_diario_before_insert` BEFORE INSERT ON `plan_equivalentes_diarios` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_plan_eq_diario_before_update` BEFORE UPDATE ON `plan_equivalentes_diarios` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `plan_nutricional`
--

DROP TABLE IF EXISTS `plan_nutricional`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_nutricional` (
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
  KEY `fk_plan_tipo` (`tipo_plan_id`),
  CONSTRAINT `fk_plan_cita` FOREIGN KEY (`cita_id`) REFERENCES `clinica_citas_evaluaciones` (`cita_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_plan_paciente` FOREIGN KEY (`paciente_id`) REFERENCES `clinica_pacientes` (`paciente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_plan_tipo` FOREIGN KEY (`tipo_plan_id`) REFERENCES `dim_tipo_plan_nutricional` (`tipo_plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_nutricional`
--

LOCK TABLES `plan_nutricional` WRITE;
/*!40000 ALTER TABLE `plan_nutricional` DISABLE KEYS */;
/*!40000 ALTER TABLE `plan_nutricional` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_plan_after_insert` BEFORE INSERT ON `plan_nutricional` FOR EACH ROW BEGIN
  IF NEW.plan_vigente = 1 THEN
    UPDATE plan_nutricional
    SET plan_vigente = 0
    WHERE paciente_id = NEW.paciente_id;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `plan_tiempos_comida`
--

DROP TABLE IF EXISTS `plan_tiempos_comida`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `plan_tiempos_comida` (
  `tiempo_comida_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `plan_id` bigint unsigned NOT NULL,
  `nombre_tiempo` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `orden_comida` int unsigned NOT NULL DEFAULT '1',
  `horario_sugerido` time DEFAULT NULL,
  PRIMARY KEY (`tiempo_comida_id`),
  KEY `idx_plan_tiempos_plan_orden` (`plan_id`,`orden_comida`),
  CONSTRAINT `fk_plan_tiempos_plan` FOREIGN KEY (`plan_id`) REFERENCES `plan_nutricional` (`plan_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `plan_tiempos_comida`
--

LOCK TABLES `plan_tiempos_comida` WRITE;
/*!40000 ALTER TABLE `plan_tiempos_comida` DISABLE KEYS */;
/*!40000 ALTER TABLE `plan_tiempos_comida` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rbac_permisos`
--

DROP TABLE IF EXISTS `rbac_permisos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rbac_permisos` (
  `permiso_id` int unsigned NOT NULL AUTO_INCREMENT,
  `clave_permiso` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`permiso_id`),
  UNIQUE KEY `uq_clave_permiso` (`clave_permiso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rbac_permisos`
--

LOCK TABLES `rbac_permisos` WRITE;
/*!40000 ALTER TABLE `rbac_permisos` DISABLE KEYS */;
/*!40000 ALTER TABLE `rbac_permisos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_alimentos`
--

DROP TABLE IF EXISTS `smae_alimentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_alimentos` (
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
  KEY `idx_smae_alimentos_nombre` (`nombre_alimento`),
  CONSTRAINT `fk_smae_alimentos_grupo` FOREIGN KEY (`smae_grupo_id`) REFERENCES `smae_grupos` (`smae_grupo_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=773 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_alimentos`
--

LOCK TABLES `smae_alimentos` WRITE;
/*!40000 ALTER TABLE `smae_alimentos` DISABLE KEYS */;
INSERT INTO `smae_alimentos` VALUES (1,1,'VERD','Acelga cocida',0.500,'1/2','taza',NULL,72.00,19.00,1.40,0.20,3.00,NULL,NULL,NULL,1),(2,1,'VERD','Brócoli cocido',0.500,'1/2','taza',NULL,92.00,26.00,2.70,0.40,4.60,NULL,NULL,NULL,1),(3,1,'VERD','Calabacita alargada cruda',1.000,'1','pieza',NULL,91.00,21.00,1.60,0.10,3.40,NULL,NULL,NULL,1),(4,1,'VERD','Chayote cocido picado',0.500,'1/2','taza',NULL,80.00,19.00,0.40,0.10,4.10,NULL,NULL,NULL,1),(5,1,'VERD','Espinaca cocida',0.500,'1/2','taza',NULL,122.00,21.00,3.40,0.20,3.20,NULL,NULL,NULL,1),(6,1,'VERD','Jitomate bola',1.000,'1','pieza',NULL,108.00,19.00,1.00,0.20,4.20,NULL,NULL,NULL,1),(7,1,'VERD','Nopal cocido',1.000,'1','taza',NULL,149.00,22.00,2.00,0.10,4.90,NULL,NULL,NULL,1),(8,1,'VERD','Pepino con cáscara rebanado',1.000,'1','taza',NULL,104.00,16.00,0.70,0.10,3.80,NULL,NULL,NULL,1),(9,1,'VERD','Zanahoria picada cruda',0.500,'1/2','taza',NULL,64.00,26.00,0.60,0.20,4.30,NULL,NULL,NULL,1),(16,2,'FRUT','Manzana',1.000,'1','pieza',NULL,106.00,55.00,0.30,0.20,14.70,NULL,NULL,NULL,1),(17,2,'FRUT','Plátano',0.500,'1/2','pieza',NULL,54.00,48.00,0.60,0.20,12.40,NULL,NULL,NULL,1),(18,2,'FRUT','Papaya picada',1.000,'1','taza',NULL,140.00,55.00,0.80,0.10,13.70,NULL,NULL,NULL,1),(19,2,'FRUT','Fresa rebanada',1.000,'1','taza',NULL,166.00,53.00,1.10,0.50,12.70,NULL,NULL,NULL,1),(20,2,'FRUT','Pera',0.500,'1/2','pieza',NULL,95.00,47.00,0.30,0.10,12.50,NULL,NULL,NULL,1),(21,2,'FRUT','Sandía picada',1.000,'1','taza',NULL,160.00,48.00,1.00,0.20,12.10,NULL,NULL,NULL,1),(23,3,'CER_SG','Arroz cocido',0.250,'1/4','taza',NULL,47.00,60.00,1.10,0.10,13.30,NULL,NULL,NULL,1),(24,3,'CER_SG','Avena en hojuelas',0.500,'1/2','taza',NULL,20.00,73.00,3.20,1.30,13.40,NULL,NULL,NULL,1),(25,3,'CER_SG','Bolillo',0.333,'1/3','pieza',NULL,20.00,73.00,2.20,0.30,15.20,NULL,NULL,NULL,1),(26,3,'CER_SG','Pan de caja integral',1.000,'1','reb',NULL,25.00,67.00,2.40,1.00,12.60,NULL,NULL,NULL,1),(27,3,'CER_SG','Camote cocido',0.333,'1/3','taza',NULL,69.00,73.00,1.10,0.40,16.80,NULL,NULL,NULL,1),(28,3,'CER_SG','Elote amarillo desgranado cocido',0.500,'1/2','taza',NULL,83.00,66.00,2.30,0.40,16.20,NULL,NULL,NULL,1),(31,1,'VERD','Apio crudo picado',0.750,'3/4','taza',NULL,76.00,12.00,0.50,0.10,2.30,NULL,NULL,NULL,1),(32,1,'VERD','Berro crudo',1.000,'1','taza',NULL,34.00,4.00,0.80,0.00,0.40,NULL,NULL,NULL,1),(33,1,'VERD','Betabel cocido picado',0.500,'1/2','taza',NULL,85.00,37.00,1.40,0.20,8.50,NULL,NULL,NULL,1),(35,1,'VERD','Brócoli crudo',1.000,'1','taza',NULL,88.00,30.00,2.10,0.30,5.80,NULL,NULL,NULL,1),(37,1,'VERD','Calabacita redonda cruda',1.000,'1','pieza',NULL,120.00,20.00,1.40,0.20,4.00,NULL,NULL,NULL,1),(38,1,'VERD','Cebolla blanca cocida picada',0.333,'1/3','taza',NULL,70.00,31.00,0.90,0.10,7.10,NULL,NULL,NULL,1),(39,1,'VERD','Champiñón crudo rebanado',1.000,'1','taza',NULL,70.00,15.00,2.20,0.20,2.30,NULL,NULL,NULL,1),(41,1,'VERD','Col morada cruda picada',1.000,'1','taza',NULL,89.00,28.00,1.30,0.10,6.60,NULL,NULL,NULL,1),(42,1,'VERD','Coliflor cocida',1.000,'1','taza',NULL,124.00,29.00,2.30,0.60,5.10,NULL,NULL,NULL,1),(43,1,'VERD','Ejote cocido',0.500,'1/2','taza',NULL,63.00,22.00,1.20,0.20,5.00,NULL,NULL,NULL,1),(45,1,'VERD','Flor de calabaza cocida',1.000,'1','taza',NULL,134.00,20.00,1.40,0.10,4.30,NULL,NULL,NULL,1),(47,1,'VERD','Jitomate saladet',1.500,'1 1/2','pieza',NULL,120.00,22.00,1.10,0.20,4.70,NULL,NULL,NULL,1),(48,1,'VERD','Lechuga orejona',3.000,'3','taza',NULL,165.00,25.00,2.00,0.20,4.60,NULL,NULL,NULL,1),(51,1,'VERD','Pimiento morrón crudo picado',1.000,'1','taza',NULL,149.00,39.00,1.50,0.40,9.00,NULL,NULL,NULL,1),(52,1,'VERD','Rábano crudo',5.000,'5','pieza',NULL,23.00,4.00,0.20,0.00,0.80,NULL,NULL,NULL,1),(53,1,'VERD','Verdolaga cocida',1.000,'1','taza',NULL,115.00,21.00,2.30,0.20,4.20,NULL,NULL,NULL,1),(61,2,'FRUT','Chabacano fresco',4.000,'4','pieza',NULL,140.00,67.00,2.00,0.50,15.60,NULL,NULL,NULL,1),(62,2,'FRUT','Ciruela roja',3.000,'3','pieza',NULL,198.00,91.00,1.40,0.60,22.60,NULL,NULL,NULL,1),(63,2,'FRUT','Durazno rojo',2.000,'2','pieza',NULL,175.00,68.00,1.60,0.40,16.70,NULL,NULL,NULL,1),(65,2,'FRUT','Guayaba',3.000,'3','pieza',NULL,165.00,112.00,4.20,1.60,23.60,NULL,NULL,NULL,1),(66,2,'FRUT','Kiwi',1.500,'1 1/2','pieza',NULL,114.00,69.00,1.30,0.60,16.70,NULL,NULL,NULL,1),(67,2,'FRUT','Mango manila',0.500,'1/2','pieza',NULL,100.00,65.00,0.50,0.30,17.00,NULL,NULL,NULL,1),(69,2,'FRUT','Melón picado',1.000,'1','taza',NULL,160.00,54.00,1.30,0.30,13.10,NULL,NULL,NULL,1),(70,2,'FRUT','Naranja',2.000,'2','pieza',NULL,262.00,123.00,2.50,0.30,30.80,NULL,NULL,NULL,1),(73,2,'FRUT','Piña picada',0.750,'3/4','taza',NULL,116.00,58.00,0.60,0.10,15.20,NULL,NULL,NULL,1),(76,2,'FRUT','Toronja',1.000,'1','pieza',NULL,165.00,69.00,1.30,0.20,17.60,NULL,NULL,NULL,1),(77,2,'FRUT','Uva verde o roja',1.000,'1','taza',NULL,92.00,63.00,0.70,0.10,16.70,NULL,NULL,NULL,1),(92,3,'CER_SG','Amaranto tostado',0.250,'1/4','taza',NULL,25.00,93.00,3.40,1.80,16.50,NULL,NULL,NULL,1),(98,3,'CER_SG','Galleta maría',5.000,'5','pieza',NULL,30.00,129.00,2.30,3.10,22.80,NULL,NULL,NULL,1),(99,3,'CER_SG','Galleta salada',4.000,'4','pieza',NULL,14.00,60.00,1.40,1.20,10.60,NULL,NULL,NULL,1),(100,3,'CER_SG','Papa cocida en cubos',0.500,'1/2','taza',NULL,78.00,68.00,1.50,0.10,15.70,NULL,NULL,NULL,1),(101,3,'CER_SG','Pan de caja blanco',1.000,'1','reb',NULL,25.00,67.00,2.20,0.80,12.60,NULL,NULL,NULL,1),(103,3,'CER_SG','Pasta cocida',0.500,'1/2','taza',NULL,70.00,99.00,3.40,0.50,19.80,NULL,NULL,NULL,1),(104,3,'CER_SG','Tortilla de harina',0.500,'1/2','pieza',NULL,23.00,70.00,1.80,2.00,11.20,NULL,NULL,NULL,1),(105,3,'CER_SG','Tortilla de maíz',1.000,'1','pieza',NULL,30.00,64.00,1.40,0.60,13.40,NULL,NULL,NULL,1),(106,3,'CER_SG','Tostada horneada',1.000,'1','pieza',NULL,15.00,56.00,1.10,0.60,11.50,NULL,NULL,NULL,1),(107,4,'CER_CG','Biscuit',0.500,'1/2','pieza',NULL,23.00,81.00,1.60,3.60,10.40,NULL,NULL,NULL,1),(108,4,'CER_CG','Cuerno / croissant',0.333,'1/3','pieza',NULL,19.00,77.00,1.60,4.00,8.70,NULL,NULL,NULL,1),(109,4,'CER_CG','Dona glaseada',0.333,'1/3','pieza',NULL,20.00,81.00,1.00,4.50,9.10,NULL,NULL,NULL,1),(110,4,'CER_CG','Hot cake',0.500,'1/2','pieza',NULL,38.00,86.00,2.40,2.00,14.30,NULL,NULL,NULL,1),(111,4,'CER_CG','Palomitas con mantequilla',1.500,'1 1/2','taza',NULL,17.00,88.00,1.50,4.80,9.70,NULL,NULL,NULL,1),(112,4,'CER_CG','Pan dulce / concha',0.250,'1/4','pieza',NULL,18.00,62.00,1.40,2.10,9.40,NULL,NULL,NULL,1),(114,5,'LEG','Alubia cocida',0.500,'1/2','taza',NULL,90.00,114.00,7.60,0.40,20.40,NULL,NULL,NULL,1),(115,5,'LEG','Frijol cocido',0.500,'1/2','taza',NULL,86.00,102.00,6.90,0.40,18.00,NULL,NULL,NULL,1),(116,5,'LEG','Frijol refrito',0.333,'1/3','taza',NULL,77.00,90.00,4.80,1.00,15.60,NULL,NULL,NULL,1),(117,5,'LEG','Garbanzo cocido',0.500,'1/2','taza',NULL,82.00,134.00,7.30,2.10,22.50,NULL,NULL,NULL,1),(118,5,'LEG','Haba cocida',0.500,'1/2','taza',NULL,85.00,94.00,6.50,0.30,16.70,NULL,NULL,NULL,1),(119,5,'LEG','Lenteja cocida',0.500,'1/2','taza',NULL,99.00,115.00,8.90,0.40,19.90,NULL,NULL,NULL,1),(120,5,'LEG','Soya cocida',0.333,'1/3','taza',NULL,57.00,99.00,9.50,5.10,5.70,NULL,NULL,NULL,1),(121,6,'AOA_MBG','Atún en agua drenado',0.333,'1/3','lata',NULL,30.00,35.00,7.60,0.30,0.00,NULL,NULL,NULL,1),(122,6,'AOA_MBG','Clara de huevo',2.000,'2','pieza',NULL,60.00,31.00,6.50,0.10,0.40,NULL,NULL,NULL,1),(123,6,'AOA_MBG','Pechuga de pavo sin piel',30.000,'30','gramos',NULL,30.00,39.00,8.20,0.40,0.00,NULL,NULL,NULL,1),(124,6,'AOA_MBG','Pescado blanco cocido',30.000,'30','gramos',NULL,30.00,29.00,6.40,0.20,0.00,NULL,NULL,NULL,1),(125,6,'AOA_MBG','Queso cottage',3.000,'3','cda',NULL,40.00,39.00,4.90,1.70,1.10,NULL,NULL,NULL,1),(128,7,'AOA_BG','Bistec de res magro cocido',30.000,'30','gramos',NULL,30.00,55.00,8.80,1.90,0.00,NULL,NULL,NULL,1),(129,7,'AOA_BG','Pollo sin piel cocido',30.000,'30','gramos',NULL,30.00,49.00,8.70,1.30,0.00,NULL,NULL,NULL,1),(130,7,'AOA_BG','Queso panela',40.000,'40','gramos',NULL,40.00,86.00,6.80,6.20,0.90,NULL,NULL,NULL,1),(131,7,'AOA_BG','Queso fresco',40.000,'40','gramos',NULL,40.00,80.00,6.00,5.60,1.20,NULL,NULL,NULL,1),(135,8,'AOA_MG','Huevo entero',1.000,'1','pieza',NULL,50.00,72.00,6.30,4.80,0.40,NULL,NULL,NULL,1),(136,8,'AOA_MG','Queso manchego',30.000,'30','gramos',NULL,30.00,112.00,7.50,8.80,0.60,NULL,NULL,NULL,1),(137,8,'AOA_MG','Salmón cocido',30.000,'30','gramos',NULL,30.00,62.00,6.80,3.60,0.00,NULL,NULL,NULL,1),(138,9,'AOA_AG','Chorizo',25.000,'25','gramos',NULL,25.00,114.00,5.20,9.80,0.50,NULL,NULL,NULL,1),(139,9,'AOA_AG','Chuleta de cerdo',30.000,'30','gramos',NULL,30.00,89.00,7.10,6.50,0.00,NULL,NULL,NULL,1),(140,9,'AOA_AG','Queso chihuahua',30.000,'30','gramos',NULL,30.00,110.00,7.20,8.60,0.80,NULL,NULL,NULL,1),(141,10,'LEC_DES','Leche descremada líquida',1.000,'1','taza',NULL,240.00,86.00,8.40,0.40,11.90,NULL,NULL,NULL,1),(142,10,'LEC_DES','Yogurt natural descremado',0.750,'3/4','taza',NULL,180.00,101.00,10.30,0.30,13.80,NULL,NULL,NULL,1),(144,11,'LEC_SEM','Leche semidescremada líquida',1.000,'1','taza',NULL,240.00,110.00,8.10,3.90,11.70,NULL,NULL,NULL,1),(145,12,'LEC_ENT','Leche entera líquida',1.000,'1','taza',NULL,240.00,146.00,7.90,7.90,11.30,NULL,NULL,NULL,1),(146,13,'LEC_AZU','Yogurt para beber con fruta',1.000,'1','envase',NULL,240.00,194.00,6.20,3.80,33.60,NULL,NULL,NULL,1),(147,14,'GRA_SP','Aceite de oliva',1.000,'1','cdita',NULL,5.00,44.00,0.00,5.00,0.00,NULL,NULL,NULL,1),(148,14,'GRA_SP','Aceite vegetal en aerosol',5.000,'5','segundos',NULL,1.25,11.00,0.00,1.25,0.00,NULL,NULL,NULL,1),(149,14,'GRA_SP','Aguacate hass',0.333,'1/3','pieza',NULL,33.00,53.00,0.70,4.90,2.80,NULL,NULL,NULL,1),(150,14,'GRA_SP','Mayonesa',1.000,'1','cdita',NULL,5.00,36.00,0.10,4.00,0.10,NULL,NULL,NULL,1),(154,15,'GRA_CP','Almendras',10.000,'10','pieza',NULL,12.00,69.00,2.50,6.00,2.60,NULL,NULL,NULL,1),(155,15,'GRA_CP','Cacahuate',14.000,'14','pieza',NULL,14.00,79.00,3.60,6.90,2.30,NULL,NULL,NULL,1),(156,15,'GRA_CP','Nuez de castilla',3.000,'3','pieza',NULL,9.00,59.00,1.40,5.90,1.20,NULL,NULL,NULL,1),(157,15,'GRA_CP','Pepita de calabaza',1.000,'1','cda',NULL,8.00,44.00,2.40,3.70,1.40,NULL,NULL,NULL,1),(161,16,'AZU_SG','Azúcar estándar o mascabado',2.000,'2','cdita',NULL,10.00,40.00,0.00,0.00,10.00,NULL,NULL,NULL,1),(162,16,'AZU_SG','Mermelada',1.500,'1 1/2','cdita',NULL,30.00,83.00,0.20,0.00,21.00,NULL,NULL,NULL,1),(163,16,'AZU_SG','Miel de abeja',2.000,'2','cdita',NULL,14.00,43.00,0.00,0.00,11.50,NULL,NULL,NULL,1),(164,17,'AZU_CG','Chocolate con leche en barra',15.000,'15','gramos',NULL,15.00,80.00,1.10,4.50,8.90,NULL,NULL,NULL,1),(165,17,'AZU_CG','Helado de crema',0.500,'1/2','taza',NULL,66.00,137.00,2.30,7.30,15.60,NULL,NULL,NULL,1),(167,18,'LIB_ENE','Agua natural',1.000,'1','taza',NULL,240.00,0.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(168,18,'LIB_ENE','Café negro sin azúcar',1.000,'1','taza',NULL,240.00,2.00,0.30,0.00,0.00,NULL,NULL,NULL,1),(169,18,'LIB_ENE','Gelatina sin azúcar',0.500,'1/2','taza',NULL,120.00,8.00,1.50,0.00,0.00,NULL,NULL,NULL,1),(170,18,'LIB_ENE','Té sin azúcar',1.000,'1','taza',NULL,240.00,0.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(174,19,'BEB_ALC','Cerveza clara',1.000,'1','lata',NULL,355.00,153.00,1.60,0.00,12.60,NULL,NULL,NULL,1),(175,19,'BEB_ALC','Ron / tequila / vodka',1.500,'1 1/2','onzas',NULL,42.00,97.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(176,19,'BEB_ALC','Vino de mesa',120.000,'120','mililitros',NULL,120.00,100.00,0.10,0.00,3.20,NULL,NULL,NULL,1),(177,1,'VERD','Alcachofa cocida',0.500,'1/2','pieza',NULL,60.00,28.00,1.40,0.10,6.70,NULL,NULL,NULL,1),(178,1,'VERD','Berenjena cocida en cubos',0.500,'1/2','taza',NULL,50.00,14.00,0.40,0.10,3.30,NULL,NULL,NULL,1),(179,1,'VERD','Calabacita criolla cocida',0.500,'1/2','taza',NULL,90.00,18.00,1.00,0.10,3.90,NULL,NULL,NULL,1),(180,1,'VERD','Cebolla cambray',3.000,'3','pieza',NULL,45.00,14.00,0.40,0.10,3.30,NULL,NULL,NULL,1),(181,1,'VERD','Cebolla morada cruda rebanada',0.500,'1/2','taza',NULL,58.00,23.00,0.60,0.10,5.40,NULL,NULL,NULL,1),(182,1,'VERD','Champiñón cocido rebanado',0.500,'1/2','taza',NULL,78.00,22.00,1.70,0.40,4.00,NULL,NULL,NULL,1),(183,1,'VERD','Chayote crudo picado',0.500,'1/2','taza',NULL,66.00,13.00,0.50,0.10,3.00,NULL,NULL,NULL,1),(184,1,'VERD','Chile jalapeño fresco',2.000,'2','pieza',NULL,28.00,8.00,0.30,0.10,1.80,NULL,NULL,NULL,1),(185,1,'VERD','Chile poblano',0.500,'1/2','pieza',NULL,60.00,12.00,1.20,0.10,2.70,NULL,NULL,NULL,1),(186,1,'VERD','Col de bruselas cocida',3.000,'3','pieza',NULL,63.00,23.00,1.60,0.30,4.50,NULL,NULL,NULL,1),(187,1,'VERD','Col blanca cruda picada',1.000,'1','taza',NULL,70.00,18.00,0.90,0.10,4.10,NULL,NULL,NULL,1),(188,1,'VERD','Coliflor cruda picada',1.000,'1','taza',NULL,100.00,25.00,1.90,0.30,5.00,NULL,NULL,NULL,1),(189,1,'VERD','Ejote crudo picado',0.500,'1/2','taza',NULL,55.00,17.00,1.00,0.10,3.90,NULL,NULL,NULL,1),(190,1,'VERD','Elotito cambray cocido',3.000,'3','pieza',NULL,66.00,25.00,1.20,0.30,5.60,NULL,NULL,NULL,1),(191,1,'VERD','Espinaca cruda',2.000,'2','taza',NULL,60.00,14.00,1.70,0.20,2.20,NULL,NULL,NULL,1),(192,1,'VERD','Flor de calabaza cruda',2.000,'2','taza',NULL,66.00,10.00,0.70,0.10,2.10,NULL,NULL,NULL,1),(193,1,'VERD','Germen de alfalfa',3.000,'3','taza',NULL,99.00,23.00,4.00,0.70,2.10,NULL,NULL,NULL,1),(194,1,'VERD','Germen de soya cocido',0.500,'1/2','taza',NULL,62.00,33.00,4.30,0.50,3.80,NULL,NULL,NULL,1),(195,1,'VERD','Hongo seta cocido',0.500,'1/2','taza',NULL,75.00,25.00,1.80,0.30,4.50,NULL,NULL,NULL,1),(196,1,'VERD','Jícama picada',0.500,'1/2','taza',NULL,60.00,23.00,0.40,0.10,5.30,NULL,NULL,NULL,1),(197,1,'VERD','Lechuga romana',3.000,'3','taza',NULL,141.00,24.00,1.70,0.40,4.60,NULL,NULL,NULL,1),(198,1,'VERD','Nopal crudo picado',1.000,'1','taza',NULL,86.00,14.00,1.10,0.10,2.80,NULL,NULL,NULL,1),(199,1,'VERD','Pepino sin cáscara rebanado',1.000,'1','taza',NULL,119.00,14.00,0.70,0.10,2.60,NULL,NULL,NULL,1),(200,1,'VERD','Pimiento morrón cocido',0.500,'1/2','taza',NULL,68.00,19.00,0.70,0.20,4.60,NULL,NULL,NULL,1),(201,1,'VERD','Zanahoria rallada cruda',0.500,'1/2','taza',NULL,55.00,23.00,0.50,0.10,5.30,NULL,NULL,NULL,1),(208,2,'FRUT','Arándano fresco',0.750,'3/4','taza',NULL,111.00,63.00,0.80,0.40,16.10,NULL,NULL,NULL,1),(209,2,'FRUT','Ciruela pasa',3.000,'3','pieza',NULL,25.00,60.00,0.60,0.10,16.00,NULL,NULL,NULL,1),(210,2,'FRUT','Dátil seco',2.000,'2','pieza',NULL,17.00,48.00,0.40,0.10,12.70,NULL,NULL,NULL,1),(211,2,'FRUT','Frambuesa',1.000,'1','taza',NULL,123.00,64.00,1.50,0.80,14.70,NULL,NULL,NULL,1),(212,2,'FRUT','Granada roja',0.500,'1/2','pieza',NULL,77.00,64.00,1.30,0.90,14.40,NULL,NULL,NULL,1),(213,2,'FRUT','Guanábana pulpa',0.500,'1/2','taza',NULL,112.00,74.00,1.10,0.30,18.80,NULL,NULL,NULL,1),(214,2,'FRUT','Higo fresco',2.000,'2','pieza',NULL,100.00,74.00,0.80,0.30,19.20,NULL,NULL,NULL,1),(215,2,'FRUT','Lima',3.000,'3','pieza',NULL,201.00,60.00,1.40,0.40,21.20,NULL,NULL,NULL,1),(216,2,'FRUT','Mandarina',2.000,'2','pieza',NULL,176.00,93.00,1.40,0.50,23.40,NULL,NULL,NULL,1),(217,2,'FRUT','Mango ataulfo picado',0.500,'1/2','taza',NULL,82.00,49.00,0.70,0.30,12.30,NULL,NULL,NULL,1),(218,2,'FRUT','Manzana amarilla',1.000,'1','pieza',NULL,106.00,55.00,0.30,0.20,14.70,NULL,NULL,NULL,1),(219,2,'FRUT','Mamey pulpa',0.333,'1/3','taza',NULL,75.00,80.00,1.10,0.40,19.60,NULL,NULL,NULL,1),(220,2,'FRUT','Pasa sin semilla',10.000,'10','pieza',NULL,10.00,30.00,0.30,0.00,7.90,NULL,NULL,NULL,1),(221,2,'FRUT','Pera de agua',0.500,'1/2','pieza',NULL,95.00,47.00,0.30,0.10,12.50,NULL,NULL,NULL,1),(222,2,'FRUT','Plátano dominico',3.000,'3','pieza',NULL,90.00,80.00,1.00,0.30,20.50,NULL,NULL,NULL,1),(223,2,'FRUT','Tejocote',5.000,'5','pieza',NULL,110.00,56.00,0.70,0.20,14.20,NULL,NULL,NULL,1),(224,2,'FRUT','Toronja rosada',1.000,'1','pieza',NULL,165.00,69.00,1.30,0.20,17.60,NULL,NULL,NULL,1),(225,2,'FRUT','Tuna roja',2.000,'2','pieza',NULL,206.00,84.00,1.50,1.10,19.70,NULL,NULL,NULL,1),(226,2,'FRUT','Uva pasa',1.000,'1','cda',NULL,9.00,27.00,0.30,0.00,7.10,NULL,NULL,NULL,1),(227,2,'FRUT','Zarzamora',1.000,'1','taza',NULL,144.00,62.00,2.00,0.70,13.80,NULL,NULL,NULL,1),(239,3,'CER_SG','Arroz integral cocido',0.333,'1/3','taza',NULL,65.00,72.00,1.70,0.60,14.90,NULL,NULL,NULL,1),(240,3,'CER_SG','Avena cocida',0.750,'3/4','taza',NULL,175.00,124.00,4.40,2.50,21.00,NULL,NULL,NULL,1),(241,3,'CER_SG','Cereal de hojuelas de maíz sin azúcar',0.500,'1/2','taza',NULL,14.00,50.00,1.00,0.10,11.80,NULL,NULL,NULL,1),(242,3,'CER_SG','Cereal inflado de arroz',0.750,'3/4','taza',NULL,21.00,84.00,1.30,0.20,19.00,NULL,NULL,NULL,1),(243,3,'CER_SG','Cuscús cocido',0.333,'1/3','taza',NULL,52.00,58.00,2.00,0.10,12.10,NULL,NULL,NULL,1),(244,3,'CER_SG','Galleta habanera',3.000,'3','pieza',NULL,24.00,99.00,2.10,2.60,16.80,NULL,NULL,NULL,1),(245,3,'CER_SG','Galleta integral',4.000,'4','pieza',NULL,28.00,120.00,2.60,4.20,18.40,NULL,NULL,NULL,1),(246,3,'CER_SG','Granola sin azúcar añadida',0.250,'1/4','taza',NULL,25.00,105.00,2.80,4.00,15.00,NULL,NULL,NULL,1),(247,3,'CER_SG','Harina de avena',0.250,'1/4','taza',NULL,22.00,88.00,3.20,1.60,14.50,NULL,NULL,NULL,1),(248,3,'CER_SG','Harina de maíz nixtamalizada',0.250,'1/4','taza',NULL,29.00,105.00,2.20,1.10,21.80,NULL,NULL,NULL,1),(249,3,'CER_SG','Maicena / fécula de maíz',2.000,'2','cda',NULL,16.00,61.00,0.00,0.00,14.60,NULL,NULL,NULL,1),(250,3,'CER_SG','Palomitas naturales sin grasa',2.500,'2 1/2','taza',NULL,20.00,77.00,2.40,0.90,15.60,NULL,NULL,NULL,1),(251,3,'CER_SG','Pan árabe / pita',0.500,'1/2','pieza',NULL,22.00,60.00,2.00,0.30,12.20,NULL,NULL,NULL,1),(252,3,'CER_SG','Pan molido',2.000,'2','cda',NULL,15.00,59.00,2.00,0.80,10.80,NULL,NULL,NULL,1),(253,3,'CER_SG','Papa al horno con cáscara',0.500,'1/2','pieza',NULL,85.00,79.00,2.10,0.10,18.00,NULL,NULL,NULL,1),(254,3,'CER_SG','Quinoa cocida',0.333,'1/3','taza',NULL,62.00,74.00,2.70,1.20,13.20,NULL,NULL,NULL,1),(255,3,'CER_SG','Sopa de pasta cocida',0.500,'1/2','taza',NULL,70.00,99.00,3.40,0.50,19.80,NULL,NULL,NULL,1),(256,3,'CER_SG','Tortilla de nopal',1.000,'1','pieza',NULL,30.00,55.00,1.30,0.50,11.40,NULL,NULL,NULL,1),(270,4,'CER_CG','Churro con azúcar',1.000,'1','pieza',NULL,25.00,105.00,1.40,5.50,12.60,NULL,NULL,NULL,1),(271,4,'CER_CG','Cuernito de mantequilla',0.333,'1/3','pieza',NULL,19.00,77.00,1.60,4.00,8.70,NULL,NULL,NULL,1),(272,4,'CER_CG','Galleta con chispas de chocolate',2.000,'2','pieza',NULL,20.00,98.00,1.10,4.90,13.40,NULL,NULL,NULL,1),(273,4,'CER_CG','Hot cake integral',0.500,'1/2','pieza',NULL,38.00,82.00,2.70,1.80,13.80,NULL,NULL,NULL,1),(274,4,'CER_CG','Muffin de salvado',0.333,'1/3','pieza',NULL,30.00,89.00,2.00,4.20,11.20,NULL,NULL,NULL,1),(275,4,'CER_CG','Pan de muerto',0.200,'1/5','pieza',NULL,22.00,82.00,1.70,3.10,11.80,NULL,NULL,NULL,1),(276,4,'CER_CG','Pan elote',0.333,'1/3','rebanada',NULL,30.00,95.00,1.80,4.20,12.50,NULL,NULL,NULL,1),(277,4,'CER_CG','Papa frita a la francesa',0.500,'1/2','porción',NULL,38.00,118.00,1.30,5.60,15.60,NULL,NULL,NULL,1),(278,4,'CER_CG','Pay de manzana',0.250,'1/4','rebanada',NULL,31.00,73.00,0.60,3.40,10.50,NULL,NULL,NULL,1),(279,4,'CER_CG','Waffle',0.500,'1/2','pieza',NULL,37.00,108.00,2.90,5.20,12.20,NULL,NULL,NULL,1),(285,5,'LEG','Edamame cocido sin vaina',0.500,'1/2','taza',NULL,78.00,95.00,8.50,4.00,7.80,NULL,NULL,NULL,1),(286,5,'LEG','Frijol bayo cocido',0.500,'1/2','taza',NULL,86.00,102.00,6.90,0.40,18.00,NULL,NULL,NULL,1),(287,5,'LEG','Frijol negro cocido',0.500,'1/2','taza',NULL,86.00,114.00,7.60,0.50,20.40,NULL,NULL,NULL,1),(288,5,'LEG','Frijol peruano cocido',0.500,'1/2','taza',NULL,86.00,104.00,7.00,0.40,18.40,NULL,NULL,NULL,1),(289,5,'LEG','Frijol de soya texturizada',0.333,'1/3','taza',NULL,28.00,94.00,14.50,0.30,8.40,NULL,NULL,NULL,1),(290,5,'LEG','Haba seca cocida',0.500,'1/2','taza',NULL,85.00,94.00,6.50,0.30,16.70,NULL,NULL,NULL,1),(291,5,'LEG','Hummus / puré de garbanzo',0.333,'1/3','taza',NULL,82.00,136.00,6.50,7.90,11.70,NULL,NULL,NULL,1),(292,5,'LEG','Lenteja roja cocida',0.500,'1/2','taza',NULL,99.00,115.00,8.90,0.40,19.90,NULL,NULL,NULL,1),(300,6,'AOA_MBG','Camarón cocido pelado',35.000,'35','gramos',NULL,35.00,35.00,7.30,0.40,0.00,NULL,NULL,NULL,1),(301,6,'AOA_MBG','Carne de res deshebrada magra',30.000,'30','gramos',NULL,30.00,48.00,8.50,1.30,0.00,NULL,NULL,NULL,1),(302,6,'AOA_MBG','Jamón de pavo bajo en grasa',2.000,'2','rebanadas',NULL,42.00,41.00,6.80,1.10,0.80,NULL,NULL,NULL,1),(303,6,'AOA_MBG','Pechuga de pollo asada sin piel',30.000,'30','gramos',NULL,30.00,45.00,9.00,0.80,0.00,NULL,NULL,NULL,1),(304,6,'AOA_MBG','Queso panela light / reducido en grasa',45.000,'45','gramos',NULL,45.00,58.00,8.10,2.40,0.70,NULL,NULL,NULL,1),(307,7,'AOA_BG','Carne molida de res magra cocida',30.000,'30','gramos',NULL,30.00,58.00,7.80,2.70,0.00,NULL,NULL,NULL,1),(308,7,'AOA_BG','Filete de tilapia / huachinango',35.000,'35','gramos',NULL,35.00,45.00,8.80,0.80,0.00,NULL,NULL,NULL,1),(309,7,'AOA_BG','Lomo de cerdo magro cocido',30.000,'30','gramos',NULL,30.00,54.00,8.30,2.10,0.00,NULL,NULL,NULL,1),(310,7,'AOA_BG','Requesón',2.000,'2','cda',NULL,30.00,42.00,4.50,2.40,0.70,NULL,NULL,NULL,1),(314,8,'AOA_MG','Arrachera de res',30.000,'30','gramos',NULL,30.00,74.00,7.40,4.70,0.00,NULL,NULL,NULL,1),(315,8,'AOA_MG','Muslo de pollo con piel cocido',35.000,'35','gramos',NULL,35.00,78.00,8.40,4.70,0.00,NULL,NULL,NULL,1),(316,8,'AOA_MG','Queso gouda',30.000,'30','gramos',NULL,30.00,107.00,7.50,8.20,0.70,NULL,NULL,NULL,1),(317,8,'AOA_MG','Queso oaxaca',30.000,'30','gramos',NULL,30.00,88.00,7.10,6.50,0.50,NULL,NULL,NULL,1),(321,9,'AOA_AG','Costilla de cerdo',30.000,'30','gramos',NULL,30.00,95.00,7.20,7.20,0.00,NULL,NULL,NULL,1),(322,9,'AOA_AG','Longaniza',25.000,'25','gramos',NULL,25.00,112.00,5.40,9.60,0.60,NULL,NULL,NULL,1),(323,9,'AOA_AG','Salchicha de pavo o res',1.500,'1 1/2','pieza',NULL,45.00,108.00,5.80,8.90,1.10,NULL,NULL,NULL,1),(324,10,'LEC_DES','Leche descremada en polvo',3.000,'3','cda',NULL,24.00,87.00,8.70,0.20,12.50,NULL,NULL,NULL,1),(325,10,'LEC_DES','Yogurt griego natural sin grasa',0.750,'3/4','taza',NULL,170.00,100.00,17.30,0.70,6.10,NULL,NULL,NULL,1),(327,11,'LEC_SEM','Bebida de soya sin azúcar adicionada',1.000,'1','taza',NULL,240.00,80.00,7.00,4.00,4.00,NULL,NULL,NULL,1),(328,11,'LEC_SEM','Yogurt natural semidescremado',0.750,'3/4','taza',NULL,180.00,113.00,9.50,2.80,12.60,NULL,NULL,NULL,1),(342,1,'VERD','Ejote cocido picado',0.500,'1/2','taza',NULL,55.00,17.00,1.00,0.10,3.90,NULL,NULL,NULL,1),(483,12,'LEC_ENT','Yogurt natural entero',0.750,'3/4','taza',NULL,180.00,138.00,8.20,7.40,10.60,NULL,NULL,NULL,1),(484,12,'LEC_ENT','Jocoque natural',0.500,'1/2','taza',NULL,110.00,125.00,8.00,8.50,4.20,NULL,NULL,NULL,1),(486,13,'LEC_AZU','Leche saborizada con chocolate',1.000,'1','taza',NULL,250.00,208.00,7.90,8.50,26.00,NULL,NULL,NULL,1),(487,13,'LEC_AZU','Yogurt con fresa endulzado',0.750,'3/4','taza',NULL,180.00,175.00,7.50,2.50,31.00,NULL,NULL,NULL,1),(489,14,'GRA_SP','Aceite de aguacate',1.000,'1','cdita',NULL,5.00,44.00,0.00,5.00,0.00,NULL,NULL,NULL,1),(490,14,'GRA_SP','Aceite de canola / maíz / soya',1.000,'1','cdita',NULL,5.00,44.00,0.00,5.00,0.00,NULL,NULL,NULL,1),(491,14,'GRA_SP','Aceituna verde o negra',5.000,'5','pieza',NULL,25.00,36.00,0.20,3.80,1.00,NULL,NULL,NULL,1),(492,14,'GRA_SP','Aderezo tipo césar / ranch',1.000,'1','cda',NULL,15.00,72.00,0.30,7.60,0.50,NULL,NULL,NULL,1),(493,14,'GRA_SP','Mantequilla',1.500,'1 1/2','cdita',NULL,7.50,54.00,0.10,6.10,0.00,NULL,NULL,NULL,1),(496,15,'GRA_CP','Avellana',10.000,'10','pieza',NULL,12.00,75.00,1.80,7.30,2.00,NULL,NULL,NULL,1),(497,15,'GRA_CP','Crema de cacahuate sin azúcar',2.000,'2','cdita',NULL,10.00,59.00,2.50,5.00,2.00,NULL,NULL,NULL,1),(498,15,'GRA_CP','Nuez de la india',7.000,'7','pieza',NULL,11.00,61.00,2.00,4.80,3.30,NULL,NULL,NULL,1),(499,15,'GRA_CP','Nuez pecana',5.000,'5','mitad',NULL,10.00,69.00,0.90,7.20,1.40,NULL,NULL,NULL,1),(500,15,'GRA_CP','Semilla de girasol',1.000,'1','cda',NULL,9.00,53.00,1.90,4.60,1.80,NULL,NULL,NULL,1),(503,16,'AZU_SG','Ate de membrillo o guayaba',15.000,'15','gramos',NULL,15.00,45.00,0.00,0.00,11.20,NULL,NULL,NULL,1),(504,16,'AZU_SG','Cajeta',1.000,'1','cda',NULL,18.00,57.00,1.20,1.40,9.80,NULL,NULL,NULL,1),(505,16,'AZU_SG','Gelatina regular',0.500,'1/2','taza',NULL,125.00,78.00,1.50,0.00,18.00,NULL,NULL,NULL,1),(506,16,'AZU_SG','Jarabe de maple',1.000,'1','cda',NULL,20.00,52.00,0.00,0.00,13.40,NULL,NULL,NULL,1),(510,17,'AZU_CG','Chocolate semiamargo',15.000,'15','gramos',NULL,15.00,82.00,1.20,5.40,8.80,NULL,NULL,NULL,1),(511,17,'AZU_CG','Flan napolitano',40.000,'40','gramos',NULL,40.00,68.00,2.00,2.40,9.60,NULL,NULL,NULL,1),(512,17,'AZU_CG','Galleta cubierta de chocolate',1.000,'1','pieza',NULL,16.00,78.00,0.90,3.80,10.20,NULL,NULL,NULL,1),(513,17,'AZU_CG','Nieve / helado de leche',0.500,'1/2','taza',NULL,66.00,137.00,2.30,7.30,15.60,NULL,NULL,NULL,1),(517,18,'LIB_ENE','Agua mineral sin gas ni azúcar',1.000,'1','taza',NULL,240.00,0.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(518,18,'LIB_ENE','Canela molida',1.000,'1','cdita',NULL,2.60,6.00,0.10,0.00,2.10,NULL,NULL,NULL,1),(519,18,'LIB_ENE','Cilantro fresco picado',2.000,'2','cda',NULL,4.00,1.00,0.10,0.00,0.10,NULL,NULL,NULL,1),(520,18,'LIB_ENE','Consomé de pollo desgrasado',1.000,'1','taza',NULL,240.00,12.00,1.50,0.30,0.50,NULL,NULL,NULL,1),(521,18,'LIB_ENE','Epazote fresco',2.000,'2','ramas',NULL,10.00,3.00,0.30,0.10,0.40,NULL,NULL,NULL,1),(522,18,'LIB_ENE','Jugo de limón',1.000,'1','cda',NULL,15.00,4.00,0.10,0.00,1.10,NULL,NULL,NULL,1),(523,18,'LIB_ENE','Mostaza amarilla',1.000,'1','cdita',NULL,5.00,3.00,0.20,0.20,0.30,NULL,NULL,NULL,1),(524,18,'LIB_ENE','Vinagre de manzana o blanco',1.000,'1','cda',NULL,15.00,3.00,0.00,0.00,0.10,NULL,NULL,NULL,1),(532,19,'BEB_ALC','Cerveza light',1.000,'1','lata',NULL,355.00,103.00,0.90,0.00,5.80,NULL,NULL,NULL,1),(533,19,'BEB_ALC','Cerveza oscura',1.000,'1','lata',NULL,355.00,165.00,1.50,0.00,13.00,NULL,NULL,NULL,1),(534,19,'BEB_ALC','Jerez / vino fortificado',60.000,'60','mililitros',NULL,60.00,95.00,0.10,0.00,5.00,NULL,NULL,NULL,1),(535,19,'BEB_ALC','Licor dulce',45.000,'45','mililitros',NULL,45.00,145.00,0.00,0.00,14.00,NULL,NULL,NULL,1),(536,19,'BEB_ALC','Vino tinto o blanco de mesa',150.000,'150','mililitros',NULL,150.00,125.00,0.10,0.00,4.00,NULL,NULL,NULL,1),(539,1,'VERD','Ajo picado',3.000,'3','dientes',NULL,9.00,13.00,0.60,0.00,3.00,NULL,NULL,NULL,1),(540,1,'VERD','Apio cocido picado',0.750,'3/4','taza',NULL,112.00,20.00,0.90,0.20,4.40,NULL,NULL,NULL,1),(541,1,'VERD','Betabel crudo rallado',0.500,'1/2','taza',NULL,68.00,29.00,1.10,0.10,6.50,NULL,NULL,NULL,1),(542,1,'VERD','Chile serrano fresco',3.000,'3','pieza',NULL,27.00,9.00,0.40,0.10,1.80,NULL,NULL,NULL,1),(543,1,'VERD','Chícharo fresco crudo',0.250,'1/4','taza',NULL,36.00,29.00,2.00,0.10,5.20,NULL,NULL,NULL,1),(544,1,'VERD','Col de bruselas cruda',4.000,'4','pieza',NULL,76.00,33.00,2.60,0.20,6.80,NULL,NULL,NULL,1),(545,1,'VERD','Col morada cocida',0.750,'3/4','taza',NULL,110.00,32.00,1.60,0.20,7.20,NULL,NULL,NULL,1),(546,1,'VERD','Espárrago cocido',6.000,'6','piezas',NULL,90.00,20.00,2.20,0.20,3.70,NULL,NULL,NULL,1),(547,1,'VERD','Flor de calabaza picada cocida',1.000,'1','taza',NULL,134.00,20.00,1.40,0.10,4.30,NULL,NULL,NULL,1),(548,1,'VERD','Hongo blanco / cremini crudo',1.000,'1','taza',NULL,86.00,19.00,2.10,0.10,3.70,NULL,NULL,NULL,1),(549,1,'VERD','Lechuga italiana / mantequilla',3.000,'3','taza',NULL,165.00,21.00,2.20,0.40,3.70,NULL,NULL,NULL,1),(550,1,'VERD','Nopal en tiras cocido',1.000,'1','taza',NULL,149.00,22.00,2.00,0.10,4.90,NULL,NULL,NULL,1),(551,1,'VERD','Poro rebanado cocido',0.500,'1/2','taza',NULL,52.00,16.00,0.40,0.10,3.90,NULL,NULL,NULL,1),(552,1,'VERD','Quelite cocido',0.500,'1/2','taza',NULL,75.00,23.00,2.40,0.20,4.10,NULL,NULL,NULL,1),(553,1,'VERD','Tomate verde / miltomate',4.000,'4','pieza',NULL,140.00,45.00,1.30,1.40,8.20,NULL,NULL,NULL,1),(554,1,'VERD','Verdolaga cruda',2.000,'2','taza',NULL,86.00,17.00,1.70,0.10,2.90,NULL,NULL,NULL,1),(555,1,'VERD','Zanahoria cocida en rodajas',0.500,'1/2','taza',NULL,78.00,27.00,0.60,0.10,6.40,NULL,NULL,NULL,1),(601,2,'FRUT','Carambola',1.000,'1','pieza',NULL,91.00,28.00,0.90,0.30,6.10,NULL,NULL,NULL,1),(602,2,'FRUT','Cereza fresca',20.000,'20','pieza',NULL,136.00,86.00,1.40,0.30,21.80,NULL,NULL,NULL,1),(603,2,'FRUT','Chicozapote',0.500,'1/2','pieza',NULL,85.00,70.00,0.40,0.90,17.00,NULL,NULL,NULL,1),(604,2,'FRUT','Ciruela amarilla',3.000,'3','pieza',NULL,198.00,91.00,1.40,0.60,22.60,NULL,NULL,NULL,1),(605,2,'FRUT','Fruta de la pasión / maracuyá',2.000,'2','pieza',NULL,36.00,35.00,0.80,0.30,8.40,NULL,NULL,NULL,1),(606,2,'FRUT','Guanábana en cubos',0.500,'1/2','taza',NULL,112.00,74.00,1.10,0.30,18.80,NULL,NULL,NULL,1),(607,2,'FRUT','Jugo de naranja natural',0.500,'1/2','taza',NULL,124.00,56.00,0.90,0.20,12.90,NULL,NULL,NULL,1),(608,2,'FRUT','Jugo de piña natural',0.500,'1/2','taza',NULL,125.00,66.00,0.40,0.10,16.10,NULL,NULL,NULL,1),(609,2,'FRUT','Lichi',7.000,'7','pieza',NULL,63.00,42.00,0.50,0.30,10.40,NULL,NULL,NULL,1),(610,2,'FRUT','Mandarina gajos',1.000,'1','taza',NULL,195.00,103.00,1.60,0.60,26.00,NULL,NULL,NULL,1),(611,2,'FRUT','Membrillo',0.500,'1/2','pieza',NULL,46.00,26.00,0.20,0.00,7.00,NULL,NULL,NULL,1),(612,2,'FRUT','Nectarín',1.500,'1 1/2','pieza',NULL,204.00,90.00,2.20,0.70,21.50,NULL,NULL,NULL,1),(613,2,'FRUT','Tuna blanca',2.000,'2','pieza',NULL,206.00,84.00,1.50,1.10,19.70,NULL,NULL,NULL,1),(614,2,'FRUT','Zapote negro',0.500,'1/2','pieza',NULL,75.00,60.00,0.60,0.20,14.50,NULL,NULL,NULL,1),(631,3,'CER_SG','Arroz blanco cocido',0.250,'1/4','taza',NULL,47.00,60.00,1.10,0.10,13.30,NULL,NULL,NULL,1),(632,3,'CER_SG','Avena cruda en hojuelas',0.333,'1/3','taza',NULL,27.00,105.00,4.50,1.90,17.90,NULL,NULL,NULL,1),(633,3,'CER_SG','Bagel',0.333,'1/3','pieza',NULL,35.00,96.00,3.70,0.60,18.70,NULL,NULL,NULL,1),(634,3,'CER_SG','Cereal de salvado / bran',0.333,'1/3','taza',NULL,20.00,52.00,2.00,0.50,15.80,NULL,NULL,NULL,1),(635,3,'CER_SG','Elote blanco cocido',0.500,'1/2','taza',NULL,83.00,66.00,2.30,0.40,16.20,NULL,NULL,NULL,1),(636,3,'CER_SG','Galleta de arroz inflado',2.000,'2','pieza',NULL,18.00,70.00,1.40,0.50,14.80,NULL,NULL,NULL,1),(637,3,'CER_SG','Harina de trigo',2.500,'2 1/2','cda',NULL,20.00,73.00,2.10,0.20,15.30,NULL,NULL,NULL,1),(638,3,'CER_SG','Pan bimbo cero cero',1.000,'1','reb',NULL,25.00,62.00,3.00,0.80,11.50,NULL,NULL,NULL,1),(639,3,'CER_SG','Papa hervida sin piel',0.500,'1/2','taza',NULL,78.00,67.00,1.50,0.10,15.70,NULL,NULL,NULL,1),(640,3,'CER_SG','Pasta de trigo cocida',0.500,'1/2','taza',NULL,70.00,99.00,3.40,0.50,19.80,NULL,NULL,NULL,1),(641,3,'CER_SG','Tortilla de maíz azul',1.000,'1','pieza',NULL,30.00,65.00,1.50,0.70,13.60,NULL,NULL,NULL,1),(642,3,'CER_SG','Tostada de maíz deshidratada',1.000,'1','pieza',NULL,15.00,56.00,1.10,0.60,11.50,NULL,NULL,NULL,1),(661,4,'CER_CG','Bisquet casero',0.500,'1/2','pieza',NULL,23.00,81.00,1.60,3.60,10.40,NULL,NULL,NULL,1),(662,4,'CER_CG','Buñuelo',0.500,'1/2','pieza',NULL,20.00,92.00,1.20,5.10,10.30,NULL,NULL,NULL,1),(663,4,'CER_CG','Crepa dulce sencilla',0.500,'1/2','pieza',NULL,35.00,85.00,2.30,3.20,11.60,NULL,NULL,NULL,1),(664,4,'CER_CG','Galleta de avena con pasas',1.000,'1','pieza',NULL,25.00,112.00,1.60,4.50,17.20,NULL,NULL,NULL,1),(665,4,'CER_CG','Panqué de vainilla',0.333,'1/3','rebanada',NULL,28.00,105.00,1.50,5.10,13.40,NULL,NULL,NULL,1),(666,4,'CER_CG','Pastel de zanahoria',0.250,'1/4','rebanada',NULL,30.00,110.00,1.40,6.00,12.80,NULL,NULL,NULL,1),(675,5,'LEG','Alubia blanca cocida',0.500,'1/2','taza',NULL,90.00,114.00,7.60,0.40,20.40,NULL,NULL,NULL,1),(676,5,'LEG','Frijol pinto cocido',0.500,'1/2','taza',NULL,86.00,122.00,7.70,0.60,22.40,NULL,NULL,NULL,1),(677,5,'LEG','Garbanzo en conserva drenado',0.500,'1/2','taza',NULL,82.00,120.00,6.50,2.00,19.60,NULL,NULL,NULL,1),(678,5,'LEG','Lenteja verde cocida',0.500,'1/2','taza',NULL,99.00,115.00,8.90,0.40,19.90,NULL,NULL,NULL,1),(679,5,'LEG','Tofu firme',0.500,'1/2','taza',NULL,126.00,94.00,10.20,5.20,2.40,NULL,NULL,NULL,1),(689,6,'AOA_MBG','Cazón / tiburón cocido',35.000,'35','gramos',NULL,35.00,45.00,7.30,1.60,0.00,NULL,NULL,NULL,1),(690,6,'AOA_MBG','Pulpo cocido',35.000,'35','gramos',NULL,35.00,57.00,10.40,0.70,1.50,NULL,NULL,NULL,1),(691,6,'AOA_MBG','Surimi',45.000,'45','gramos',NULL,45.00,44.00,6.80,0.40,3.10,NULL,NULL,NULL,1),(695,7,'AOA_BG','Filete de mojarra cocida',35.000,'35','gramos',NULL,35.00,45.00,8.80,0.80,0.00,NULL,NULL,NULL,1),(696,7,'AOA_BG','Pechuga de pavo horneada',30.000,'30','gramos',NULL,30.00,44.00,8.70,0.70,0.00,NULL,NULL,NULL,1),(697,7,'AOA_BG','Queso ricotta',35.000,'35','gramos',NULL,35.00,61.00,4.00,4.50,1.10,NULL,NULL,NULL,1),(701,8,'AOA_MG','Pierna de pollo sin piel cocida',35.000,'35','gramos',NULL,35.00,60.00,8.80,2.40,0.00,NULL,NULL,NULL,1),(702,8,'AOA_MG','Queso mozzarella',30.000,'30','gramos',NULL,30.00,85.00,6.70,6.10,0.70,NULL,NULL,NULL,1),(707,9,'AOA_AG','Chicharrón de cerdo',15.000,'15','gramos',NULL,15.00,82.00,9.20,4.70,0.00,NULL,NULL,NULL,1),(708,9,'AOA_AG','Queso cheddar',30.000,'30','gramos',NULL,30.00,121.00,7.50,9.90,0.40,NULL,NULL,NULL,1),(713,10,'LEC_DES','Leche deslactosada light / descremada',1.000,'1','taza',NULL,240.00,84.00,8.20,0.30,12.00,NULL,NULL,NULL,1),(715,11,'LEC_SEM','Leche deslactosada semidescremada',1.000,'1','taza',NULL,240.00,110.00,8.10,3.90,11.70,NULL,NULL,NULL,1),(717,12,'LEC_ENT','Leche evaporada entera',0.500,'1/2','taza',NULL,126.00,170.00,8.60,9.50,12.70,NULL,NULL,NULL,1),(719,13,'LEC_AZU','Leche condensada azucarada',0.250,'1/4','taza',NULL,76.00,244.00,6.00,6.60,41.30,NULL,NULL,NULL,1),(721,14,'GRA_SP','Aceite de coco',1.000,'1','cdita',NULL,5.00,43.00,0.00,5.00,0.00,NULL,NULL,NULL,1),(722,14,'GRA_SP','Crema ácida',1.000,'1','cda',NULL,12.00,23.00,0.30,2.40,0.30,NULL,NULL,NULL,1),(723,14,'GRA_SP','Guacamole',2.000,'2','cda',NULL,30.00,48.00,0.60,4.40,2.50,NULL,NULL,NULL,1),(727,15,'GRA_CP','Ajonjolí / semilla de sésamo',1.000,'1','cda',NULL,9.00,52.00,1.60,4.50,2.10,NULL,NULL,NULL,1),(728,15,'GRA_CP','Chía seca',1.000,'1','cda',NULL,10.00,49.00,1.70,3.10,4.20,NULL,NULL,NULL,1),(729,15,'GRA_CP','Linaza molida',1.500,'1 1/2','cda',NULL,10.00,53.00,1.80,4.20,2.90,NULL,NULL,NULL,1),(730,15,'GRA_CP','Pistache pelado',16.000,'16','pieza',NULL,11.00,62.00,2.20,5.00,3.00,NULL,NULL,NULL,1),(741,16,'AZU_SG','Azúcar glass / pulverizada',2.000,'2','cdita',NULL,8.00,31.00,0.00,0.00,8.00,NULL,NULL,NULL,1),(742,16,'AZU_SG','Caramelo macizo',2.000,'2','pieza',NULL,12.00,47.00,0.00,0.00,11.80,NULL,NULL,NULL,1),(743,16,'AZU_SG','Piloncillo rallado',12.000,'12','gramos',NULL,12.00,46.00,0.00,0.00,11.50,NULL,NULL,NULL,1),(747,17,'AZU_CG','Crema de avellana con cacao',1.000,'1','cda',NULL,15.00,81.00,1.00,4.60,8.60,NULL,NULL,NULL,1),(748,17,'AZU_CG','Mousse de chocolate',0.250,'1/4','taza',NULL,35.00,78.00,1.20,5.20,6.80,NULL,NULL,NULL,1),(753,18,'LIB_ENE','Agua saborizada sin azúcar ni calorías',1.000,'1','taza',NULL,240.00,0.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(754,18,'LIB_ENE','Chile en polvo / paprika',1.000,'1','cdita',NULL,2.50,7.00,0.30,0.40,1.20,NULL,NULL,NULL,1),(755,18,'LIB_ENE','Clavo de olor / comino molido',1.000,'1','cdita',NULL,2.10,6.00,0.10,0.40,1.30,NULL,NULL,NULL,1),(756,18,'LIB_ENE','Orégano seco',1.000,'1','cda',NULL,3.00,8.00,0.30,0.10,1.90,NULL,NULL,NULL,1),(757,18,'LIB_ENE','Refresco light / sin calorías',1.000,'1','lata',NULL,355.00,0.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(767,19,'BEB_ALC','Brandy / cognac',42.000,'42','mililitros',NULL,42.00,98.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(768,19,'BEB_ALC','Mezcal',42.000,'42','mililitros',NULL,42.00,97.00,0.00,0.00,0.00,NULL,NULL,NULL,1),(769,19,'BEB_ALC','Whisky',42.000,'42','mililitros',NULL,42.00,105.00,0.00,0.00,0.00,NULL,NULL,NULL,1);
/*!40000 ALTER TABLE `smae_alimentos` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_VALUE_ON_ZERO' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_smae_alimento_after_insert` AFTER INSERT ON `smae_alimentos` FOR EACH ROW BEGIN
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
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `smae_eq_azucares`
--

DROP TABLE IF EXISTS `smae_eq_azucares`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_azucares` (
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
  UNIQUE KEY `uk_eq_azucares_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_azucares_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_azucares`
--

LOCK TABLES `smae_eq_azucares` WRITE;
/*!40000 ALTER TABLE `smae_eq_azucares` DISABLE KEYS */;
INSERT INTO `smae_eq_azucares` VALUES (1,161,'Sin grasa','Azúcar estándar o mascabado',2.000,'2','cdita',10.00,40.00,0.00,0.00,10.00),(2,162,'Sin grasa','Mermelada',1.500,'1 1/2','cdita',30.00,83.00,0.20,0.00,21.00),(3,163,'Sin grasa','Miel de abeja',2.000,'2','cdita',14.00,43.00,0.00,0.00,11.50),(4,164,'Con grasa','Chocolate con leche en barra',15.000,'15','gramos',15.00,80.00,1.10,4.50,8.90),(5,165,'Con grasa','Helado de crema',0.500,'1/2','taza',66.00,137.00,2.30,7.30,15.60),(6,503,'Sin grasa','Ate de membrillo o guayaba',15.000,'15','gramos',15.00,45.00,0.00,0.00,11.20),(7,504,'Sin grasa','Cajeta',1.000,'1','cda',18.00,57.00,1.20,1.40,9.80),(8,505,'Sin grasa','Gelatina regular',0.500,'1/2','taza',125.00,78.00,1.50,0.00,18.00),(9,506,'Sin grasa','Jarabe de maple',1.000,'1','cda',20.00,52.00,0.00,0.00,13.40),(10,510,'Con grasa','Chocolate semiamargo',15.000,'15','gramos',15.00,82.00,1.20,5.40,8.80),(11,511,'Con grasa','Flan napolitano',40.000,'40','gramos',40.00,68.00,2.00,2.40,9.60),(12,512,'Con grasa','Galleta cubierta de chocolate',1.000,'1','pieza',16.00,78.00,0.90,3.80,10.20),(13,513,'Con grasa','Nieve / helado de leche',0.500,'1/2','taza',66.00,137.00,2.30,7.30,15.60),(14,741,'Sin grasa','Azúcar glass / pulverizada',2.000,'2','cdita',8.00,31.00,0.00,0.00,8.00),(15,742,'Sin grasa','Caramelo macizo',2.000,'2','pieza',12.00,47.00,0.00,0.00,11.80),(16,743,'Sin grasa','Piloncillo rallado',12.000,'12','gramos',12.00,46.00,0.00,0.00,11.50),(20,747,'Con grasa','Crema de avellana con cacao',1.000,'1','cda',15.00,81.00,1.00,4.60,8.60),(21,748,'Con grasa','Mousse de chocolate',0.250,'1/4','taza',35.00,78.00,1.20,5.20,6.80);
/*!40000 ALTER TABLE `smae_eq_azucares` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_bebidas_alcoholicas`
--

DROP TABLE IF EXISTS `smae_eq_bebidas_alcoholicas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_bebidas_alcoholicas` (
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
  UNIQUE KEY `uk_eq_alcohol_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_alcohol_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_bebidas_alcoholicas`
--

LOCK TABLES `smae_eq_bebidas_alcoholicas` WRITE;
/*!40000 ALTER TABLE `smae_eq_bebidas_alcoholicas` DISABLE KEYS */;
INSERT INTO `smae_eq_bebidas_alcoholicas` VALUES (1,174,'Cerveza clara',1.000,'1','lata',355.00,153.00,1.60,0.00,12.60),(2,175,'Ron / tequila / vodka',1.500,'1 1/2','onzas',42.00,97.00,0.00,0.00,0.00),(3,176,'Vino de mesa',120.000,'120','mililitros',120.00,100.00,0.10,0.00,3.20),(4,532,'Cerveza light',1.000,'1','lata',355.00,103.00,0.90,0.00,5.80),(5,533,'Cerveza oscura',1.000,'1','lata',355.00,165.00,1.50,0.00,13.00),(6,534,'Jerez / vino fortificado',60.000,'60','mililitros',60.00,95.00,0.10,0.00,5.00),(7,535,'Licor dulce',45.000,'45','mililitros',45.00,145.00,0.00,0.00,14.00),(8,536,'Vino tinto o blanco de mesa',150.000,'150','mililitros',150.00,125.00,0.10,0.00,4.00),(9,767,'Brandy / cognac',42.000,'42','mililitros',42.00,98.00,0.00,0.00,0.00),(10,768,'Mezcal',42.000,'42','mililitros',42.00,97.00,0.00,0.00,0.00),(11,769,'Whisky',42.000,'42','mililitros',42.00,105.00,0.00,0.00,0.00);
/*!40000 ALTER TABLE `smae_eq_bebidas_alcoholicas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_cereales_con_grasa`
--

DROP TABLE IF EXISTS `smae_eq_cereales_con_grasa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_cereales_con_grasa` (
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
  UNIQUE KEY `uk_eq_cer_cg_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_cer_cg_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_cereales_con_grasa`
--

LOCK TABLES `smae_eq_cereales_con_grasa` WRITE;
/*!40000 ALTER TABLE `smae_eq_cereales_con_grasa` DISABLE KEYS */;
INSERT INTO `smae_eq_cereales_con_grasa` VALUES (1,107,'Biscuit',0.500,'1/2','pieza',23.00,81.00,1.60,3.60,10.40),(2,108,'Cuerno / croissant',0.333,'1/3','pieza',19.00,77.00,1.60,4.00,8.70),(3,109,'Dona glaseada',0.333,'1/3','pieza',20.00,81.00,1.00,4.50,9.10),(4,110,'Hot cake',0.500,'1/2','pieza',38.00,86.00,2.40,2.00,14.30),(5,111,'Palomitas con mantequilla',1.500,'1 1/2','taza',17.00,88.00,1.50,4.80,9.70),(6,112,'Pan dulce / concha',0.250,'1/4','pieza',18.00,62.00,1.40,2.10,9.40),(7,270,'Churro con azúcar',1.000,'1','pieza',25.00,105.00,1.40,5.50,12.60),(8,271,'Cuernito de mantequilla',0.333,'1/3','pieza',19.00,77.00,1.60,4.00,8.70),(9,272,'Galleta con chispas de chocolate',2.000,'2','pieza',20.00,98.00,1.10,4.90,13.40),(10,273,'Hot cake integral',0.500,'1/2','pieza',38.00,82.00,2.70,1.80,13.80),(11,274,'Muffin de salvado',0.333,'1/3','pieza',30.00,89.00,2.00,4.20,11.20),(12,275,'Pan de muerto',0.200,'1/5','pieza',22.00,82.00,1.70,3.10,11.80),(13,276,'Pan elote',0.333,'1/3','rebanada',30.00,95.00,1.80,4.20,12.50),(14,277,'Papa frita a la francesa',0.500,'1/2','porción',38.00,118.00,1.30,5.60,15.60),(15,278,'Pay de manzana',0.250,'1/4','rebanada',31.00,73.00,0.60,3.40,10.50),(16,279,'Waffle',0.500,'1/2','pieza',37.00,108.00,2.90,5.20,12.20),(27,661,'Bisquet casero',0.500,'1/2','pieza',23.00,81.00,1.60,3.60,10.40),(28,662,'Buñuelo',0.500,'1/2','pieza',20.00,92.00,1.20,5.10,10.30),(29,663,'Crepa dulce sencilla',0.500,'1/2','pieza',35.00,85.00,2.30,3.20,11.60),(30,664,'Galleta de avena con pasas',1.000,'1','pieza',25.00,112.00,1.60,4.50,17.20),(31,665,'Panqué de vainilla',0.333,'1/3','rebanada',28.00,105.00,1.50,5.10,13.40),(32,666,'Pastel de zanahoria',0.250,'1/4','rebanada',30.00,110.00,1.40,6.00,12.80);
/*!40000 ALTER TABLE `smae_eq_cereales_con_grasa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_cereales_sin_grasa`
--

DROP TABLE IF EXISTS `smae_eq_cereales_sin_grasa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_cereales_sin_grasa` (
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
  UNIQUE KEY `uk_eq_cer_sg_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_cer_sg_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_cereales_sin_grasa`
--

LOCK TABLES `smae_eq_cereales_sin_grasa` WRITE;
/*!40000 ALTER TABLE `smae_eq_cereales_sin_grasa` DISABLE KEYS */;
INSERT INTO `smae_eq_cereales_sin_grasa` VALUES (1,23,'Arroz cocido',0.250,'1/4','taza',47.00,60.00,1.10,0.10,13.30),(2,24,'Avena en hojuelas',0.500,'1/2','taza',20.00,73.00,3.20,1.30,13.40),(3,25,'Bolillo',0.333,'1/3','pieza',20.00,73.00,2.20,0.30,15.20),(4,26,'Pan de caja integral',1.000,'1','reb',25.00,67.00,2.40,1.00,12.60),(5,27,'Camote cocido',0.333,'1/3','taza',69.00,73.00,1.10,0.40,16.80),(6,28,'Elote amarillo desgranado cocido',0.500,'1/2','taza',83.00,66.00,2.30,0.40,16.20),(7,92,'Amaranto tostado',0.250,'1/4','taza',25.00,93.00,3.40,1.80,16.50),(13,98,'Galleta maría',5.000,'5','pieza',30.00,129.00,2.30,3.10,22.80),(14,99,'Galleta salada',4.000,'4','pieza',14.00,60.00,1.40,1.20,10.60),(15,100,'Papa cocida en cubos',0.500,'1/2','taza',78.00,68.00,1.50,0.10,15.70),(16,101,'Pan de caja blanco',1.000,'1','reb',25.00,67.00,2.20,0.80,12.60),(18,103,'Pasta cocida',0.500,'1/2','taza',70.00,99.00,3.40,0.50,19.80),(19,104,'Tortilla de harina',0.500,'1/2','pieza',23.00,70.00,1.80,2.00,11.20),(20,105,'Tortilla de maíz',1.000,'1','pieza',30.00,64.00,1.40,0.60,13.40),(21,106,'Tostada horneada',1.000,'1','pieza',15.00,56.00,1.10,0.60,11.50),(22,239,'Arroz integral cocido',0.333,'1/3','taza',65.00,72.00,1.70,0.60,14.90),(23,240,'Avena cocida',0.750,'3/4','taza',175.00,124.00,4.40,2.50,21.00),(24,241,'Cereal de hojuelas de maíz sin azúcar',0.500,'1/2','taza',14.00,50.00,1.00,0.10,11.80),(25,242,'Cereal inflado de arroz',0.750,'3/4','taza',21.00,84.00,1.30,0.20,19.00),(26,243,'Cuscús cocido',0.333,'1/3','taza',52.00,58.00,2.00,0.10,12.10),(27,244,'Galleta habanera',3.000,'3','pieza',24.00,99.00,2.10,2.60,16.80),(28,245,'Galleta integral',4.000,'4','pieza',28.00,120.00,2.60,4.20,18.40),(29,246,'Granola sin azúcar añadida',0.250,'1/4','taza',25.00,105.00,2.80,4.00,15.00),(30,247,'Harina de avena',0.250,'1/4','taza',22.00,88.00,3.20,1.60,14.50),(31,248,'Harina de maíz nixtamalizada',0.250,'1/4','taza',29.00,105.00,2.20,1.10,21.80),(32,249,'Maicena / fécula de maíz',2.000,'2','cda',16.00,61.00,0.00,0.00,14.60),(33,250,'Palomitas naturales sin grasa',2.500,'2 1/2','taza',20.00,77.00,2.40,0.90,15.60),(34,251,'Pan árabe / pita',0.500,'1/2','pieza',22.00,60.00,2.00,0.30,12.20),(35,252,'Pan molido',2.000,'2','cda',15.00,59.00,2.00,0.80,10.80),(36,253,'Papa al horno con cáscara',0.500,'1/2','pieza',85.00,79.00,2.10,0.10,18.00),(37,254,'Quinoa cocida',0.333,'1/3','taza',62.00,74.00,2.70,1.20,13.20),(38,255,'Sopa de pasta cocida',0.500,'1/2','taza',70.00,99.00,3.40,0.50,19.80),(39,256,'Tortilla de nopal',1.000,'1','pieza',30.00,55.00,1.30,0.50,11.40),(58,631,'Arroz blanco cocido',0.250,'1/4','taza',47.00,60.00,1.10,0.10,13.30),(59,632,'Avena cruda en hojuelas',0.333,'1/3','taza',27.00,105.00,4.50,1.90,17.90),(60,633,'Bagel',0.333,'1/3','pieza',35.00,96.00,3.70,0.60,18.70),(61,634,'Cereal de salvado / bran',0.333,'1/3','taza',20.00,52.00,2.00,0.50,15.80),(62,635,'Elote blanco cocido',0.500,'1/2','taza',83.00,66.00,2.30,0.40,16.20),(63,636,'Galleta de arroz inflado',2.000,'2','pieza',18.00,70.00,1.40,0.50,14.80),(64,637,'Harina de trigo',2.500,'2 1/2','cda',20.00,73.00,2.10,0.20,15.30),(65,638,'Pan bimbo cero cero',1.000,'1','reb',25.00,62.00,3.00,0.80,11.50),(66,639,'Papa hervida sin piel',0.500,'1/2','taza',78.00,67.00,1.50,0.10,15.70),(67,640,'Pasta de trigo cocida',0.500,'1/2','taza',70.00,99.00,3.40,0.50,19.80),(68,641,'Tortilla de maíz azul',1.000,'1','pieza',30.00,65.00,1.50,0.70,13.60),(69,642,'Tostada de maíz deshidratada',1.000,'1','pieza',15.00,56.00,1.10,0.60,11.50);
/*!40000 ALTER TABLE `smae_eq_cereales_sin_grasa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_frutas`
--

DROP TABLE IF EXISTS `smae_eq_frutas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_frutas` (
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
  UNIQUE KEY `uk_eq_frutas_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_frutas_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=92 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_frutas`
--

LOCK TABLES `smae_eq_frutas` WRITE;
/*!40000 ALTER TABLE `smae_eq_frutas` DISABLE KEYS */;
INSERT INTO `smae_eq_frutas` VALUES (1,16,'Manzana',1.000,'1','pieza',106.00,55.00,0.30,0.20,14.70),(2,17,'Plátano',0.500,'1/2','pieza',54.00,48.00,0.60,0.20,12.40),(3,18,'Papaya picada',1.000,'1','taza',140.00,55.00,0.80,0.10,13.70),(4,19,'Fresa rebanada',1.000,'1','taza',166.00,53.00,1.10,0.50,12.70),(5,20,'Pera',0.500,'1/2','pieza',95.00,47.00,0.30,0.10,12.50),(6,21,'Sandía picada',1.000,'1','taza',160.00,48.00,1.00,0.20,12.10),(7,61,'Chabacano fresco',4.000,'4','pieza',140.00,67.00,2.00,0.50,15.60),(8,62,'Ciruela roja',3.000,'3','pieza',198.00,91.00,1.40,0.60,22.60),(9,63,'Durazno rojo',2.000,'2','pieza',175.00,68.00,1.60,0.40,16.70),(11,65,'Guayaba',3.000,'3','pieza',165.00,112.00,4.20,1.60,23.60),(12,66,'Kiwi',1.500,'1 1/2','pieza',114.00,69.00,1.30,0.60,16.70),(13,67,'Mango manila',0.500,'1/2','pieza',100.00,65.00,0.50,0.30,17.00),(15,69,'Melón picado',1.000,'1','taza',160.00,54.00,1.30,0.30,13.10),(16,70,'Naranja',2.000,'2','pieza',262.00,123.00,2.50,0.30,30.80),(19,73,'Piña picada',0.750,'3/4','taza',116.00,58.00,0.60,0.10,15.20),(22,76,'Toronja',1.000,'1','pieza',165.00,69.00,1.30,0.20,17.60),(23,77,'Uva verde o roja',1.000,'1','taza',92.00,63.00,0.70,0.10,16.70),(24,208,'Arándano fresco',0.750,'3/4','taza',111.00,63.00,0.80,0.40,16.10),(25,209,'Ciruela pasa',3.000,'3','pieza',25.00,60.00,0.60,0.10,16.00),(26,210,'Dátil seco',2.000,'2','pieza',17.00,48.00,0.40,0.10,12.70),(27,211,'Frambuesa',1.000,'1','taza',123.00,64.00,1.50,0.80,14.70),(28,212,'Granada roja',0.500,'1/2','pieza',77.00,64.00,1.30,0.90,14.40),(29,213,'Guanábana pulpa',0.500,'1/2','taza',112.00,74.00,1.10,0.30,18.80),(30,214,'Higo fresco',2.000,'2','pieza',100.00,74.00,0.80,0.30,19.20),(31,215,'Lima',3.000,'3','pieza',201.00,60.00,1.40,0.40,21.20),(32,216,'Mandarina',2.000,'2','pieza',176.00,93.00,1.40,0.50,23.40),(33,217,'Mango ataulfo picado',0.500,'1/2','taza',82.00,49.00,0.70,0.30,12.30),(34,218,'Manzana amarilla',1.000,'1','pieza',106.00,55.00,0.30,0.20,14.70),(35,219,'Mamey pulpa',0.333,'1/3','taza',75.00,80.00,1.10,0.40,19.60),(36,220,'Pasa sin semilla',10.000,'10','pieza',10.00,30.00,0.30,0.00,7.90),(37,221,'Pera de agua',0.500,'1/2','pieza',95.00,47.00,0.30,0.10,12.50),(38,222,'Plátano dominico',3.000,'3','pieza',90.00,80.00,1.00,0.30,20.50),(39,223,'Tejocote',5.000,'5','pieza',110.00,56.00,0.70,0.20,14.20),(40,224,'Toronja rosada',1.000,'1','pieza',165.00,69.00,1.30,0.20,17.60),(41,225,'Tuna roja',2.000,'2','pieza',206.00,84.00,1.50,1.10,19.70),(42,226,'Uva pasa',1.000,'1','cda',9.00,27.00,0.30,0.00,7.10),(43,227,'Zarzamora',1.000,'1','taza',144.00,62.00,2.00,0.70,13.80),(64,601,'Carambola',1.000,'1','pieza',91.00,28.00,0.90,0.30,6.10),(65,602,'Cereza fresca',20.000,'20','pieza',136.00,86.00,1.40,0.30,21.80),(66,603,'Chicozapote',0.500,'1/2','pieza',85.00,70.00,0.40,0.90,17.00),(67,604,'Ciruela amarilla',3.000,'3','pieza',198.00,91.00,1.40,0.60,22.60),(68,605,'Fruta de la pasión / maracuyá',2.000,'2','pieza',36.00,35.00,0.80,0.30,8.40),(69,606,'Guanábana en cubos',0.500,'1/2','taza',112.00,74.00,1.10,0.30,18.80),(70,607,'Jugo de naranja natural',0.500,'1/2','taza',124.00,56.00,0.90,0.20,12.90),(71,608,'Jugo de piña natural',0.500,'1/2','taza',125.00,66.00,0.40,0.10,16.10),(72,609,'Lichi',7.000,'7','pieza',63.00,42.00,0.50,0.30,10.40),(73,610,'Mandarina gajos',1.000,'1','taza',195.00,103.00,1.60,0.60,26.00),(74,611,'Membrillo',0.500,'1/2','pieza',46.00,26.00,0.20,0.00,7.00),(75,612,'Nectarín',1.500,'1 1/2','pieza',204.00,90.00,2.20,0.70,21.50),(76,613,'Tuna blanca',2.000,'2','pieza',206.00,84.00,1.50,1.10,19.70),(77,614,'Zapote negro',0.500,'1/2','pieza',75.00,60.00,0.60,0.20,14.50);
/*!40000 ALTER TABLE `smae_eq_frutas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_grasas`
--

DROP TABLE IF EXISTS `smae_eq_grasas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_grasas` (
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
  UNIQUE KEY `uk_eq_grasas_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_grasas_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_grasas`
--

LOCK TABLES `smae_eq_grasas` WRITE;
/*!40000 ALTER TABLE `smae_eq_grasas` DISABLE KEYS */;
INSERT INTO `smae_eq_grasas` VALUES (1,147,'Sin proteína','Aceite de oliva',1.000,'1','cdita',5.00,44.00,0.00,5.00,0.00),(2,148,'Sin proteína','Aceite vegetal en aerosol',5.000,'5','segundos',1.25,11.00,0.00,1.25,0.00),(3,149,'Sin proteína','Aguacate hass',0.333,'1/3','pieza',33.00,53.00,0.70,4.90,2.80),(4,150,'Sin proteína','Mayonesa',1.000,'1','cdita',5.00,36.00,0.10,4.00,0.10),(5,154,'Con proteína','Almendras',10.000,'10','pieza',12.00,69.00,2.50,6.00,2.60),(6,155,'Con proteína','Cacahuate',14.000,'14','pieza',14.00,79.00,3.60,6.90,2.30),(7,156,'Con proteína','Nuez de castilla',3.000,'3','pieza',9.00,59.00,1.40,5.90,1.20),(8,157,'Con proteína','Pepita de calabaza',1.000,'1','cda',8.00,44.00,2.40,3.70,1.40),(9,489,'Sin proteína','Aceite de aguacate',1.000,'1','cdita',5.00,44.00,0.00,5.00,0.00),(10,490,'Sin proteína','Aceite de canola / maíz / soya',1.000,'1','cdita',5.00,44.00,0.00,5.00,0.00),(11,491,'Sin proteína','Aceituna verde o negra',5.000,'5','pieza',25.00,36.00,0.20,3.80,1.00),(12,492,'Sin proteína','Aderezo tipo césar / ranch',1.000,'1','cda',15.00,72.00,0.30,7.60,0.50),(13,493,'Sin proteína','Mantequilla',1.500,'1 1/2','cdita',7.50,54.00,0.10,6.10,0.00),(14,496,'Con proteína','Avellana',10.000,'10','pieza',12.00,75.00,1.80,7.30,2.00),(15,497,'Con proteína','Crema de cacahuate sin azúcar',2.000,'2','cdita',10.00,59.00,2.50,5.00,2.00),(16,498,'Con proteína','Nuez de la india',7.000,'7','pieza',11.00,61.00,2.00,4.80,3.30),(17,499,'Con proteína','Nuez pecana',5.000,'5','mitad',10.00,69.00,0.90,7.20,1.40),(18,500,'Con proteína','Semilla de girasol',1.000,'1','cda',9.00,53.00,1.90,4.60,1.80),(19,721,'Sin proteína','Aceite de coco',1.000,'1','cdita',5.00,43.00,0.00,5.00,0.00),(20,722,'Sin proteína','Crema ácida',1.000,'1','cda',12.00,23.00,0.30,2.40,0.30),(21,723,'Sin proteína','Guacamole',2.000,'2','cda',30.00,48.00,0.60,4.40,2.50),(25,727,'Con proteína','Ajonjolí / semilla de sésamo',1.000,'1','cda',9.00,52.00,1.60,4.50,2.10),(26,728,'Con proteína','Chía seca',1.000,'1','cda',10.00,49.00,1.70,3.10,4.20),(27,729,'Con proteína','Linaza molida',1.500,'1 1/2','cda',10.00,53.00,1.80,4.20,2.90),(28,730,'Con proteína','Pistache pelado',16.000,'16','pieza',11.00,62.00,2.20,5.00,3.00);
/*!40000 ALTER TABLE `smae_eq_grasas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_leche`
--

DROP TABLE IF EXISTS `smae_eq_leche`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_leche` (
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
  UNIQUE KEY `uk_eq_leche_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_leche_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_leche`
--

LOCK TABLES `smae_eq_leche` WRITE;
/*!40000 ALTER TABLE `smae_eq_leche` DISABLE KEYS */;
INSERT INTO `smae_eq_leche` VALUES (1,141,'Descremada','Leche descremada líquida',1.000,'1','taza',240.00,86.00,8.40,0.40,11.90),(2,142,'Descremada','Yogurt natural descremado',0.750,'3/4','taza',180.00,101.00,10.30,0.30,13.80),(3,144,'Semidescremada','Leche semidescremada líquida',1.000,'1','taza',240.00,110.00,8.10,3.90,11.70),(4,145,'Entera','Leche entera líquida',1.000,'1','taza',240.00,146.00,7.90,7.90,11.30),(5,146,'Con azúcar','Yogurt para beber con fruta',1.000,'1','envase',240.00,194.00,6.20,3.80,33.60),(6,324,'Descremada','Leche descremada en polvo',3.000,'3','cda',24.00,87.00,8.70,0.20,12.50),(7,325,'Descremada','Yogurt griego natural sin grasa',0.750,'3/4','taza',170.00,100.00,17.30,0.70,6.10),(8,327,'Semidescremada','Bebida de soya sin azúcar adicionada',1.000,'1','taza',240.00,80.00,7.00,4.00,4.00),(9,328,'Semidescremada','Yogurt natural semidescremado',0.750,'3/4','taza',180.00,113.00,9.50,2.80,12.60),(14,483,'Entera','Yogurt natural entero',0.750,'3/4','taza',180.00,138.00,8.20,7.40,10.60),(15,484,'Entera','Jocoque natural',0.500,'1/2','taza',110.00,125.00,8.00,8.50,4.20),(16,486,'Con azúcar','Leche saborizada con chocolate',1.000,'1','taza',250.00,208.00,7.90,8.50,26.00),(17,487,'Con azúcar','Yogurt con fresa endulzado',0.750,'3/4','taza',180.00,175.00,7.50,2.50,31.00),(18,713,'Descremada','Leche deslactosada light / descremada',1.000,'1','taza',240.00,84.00,8.20,0.30,12.00),(20,715,'Semidescremada','Leche deslactosada semidescremada',1.000,'1','taza',240.00,110.00,8.10,3.90,11.70),(22,717,'Entera','Leche evaporada entera',0.500,'1/2','taza',126.00,170.00,8.60,9.50,12.70),(24,719,'Con azúcar','Leche condensada azucarada',0.250,'1/4','taza',76.00,244.00,6.00,6.60,41.30);
/*!40000 ALTER TABLE `smae_eq_leche` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_leguminosas`
--

DROP TABLE IF EXISTS `smae_eq_leguminosas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_leguminosas` (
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
  UNIQUE KEY `uk_eq_leg_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_leg_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_leguminosas`
--

LOCK TABLES `smae_eq_leguminosas` WRITE;
/*!40000 ALTER TABLE `smae_eq_leguminosas` DISABLE KEYS */;
INSERT INTO `smae_eq_leguminosas` VALUES (1,114,'Alubia cocida',0.500,'1/2','taza',90.00,114.00,7.60,0.40,20.40),(2,115,'Frijol cocido',0.500,'1/2','taza',86.00,102.00,6.90,0.40,18.00),(3,116,'Frijol refrito',0.333,'1/3','taza',77.00,90.00,4.80,1.00,15.60),(4,117,'Garbanzo cocido',0.500,'1/2','taza',82.00,134.00,7.30,2.10,22.50),(5,118,'Haba cocida',0.500,'1/2','taza',85.00,94.00,6.50,0.30,16.70),(6,119,'Lenteja cocida',0.500,'1/2','taza',99.00,115.00,8.90,0.40,19.90),(7,120,'Soya cocida',0.333,'1/3','taza',57.00,99.00,9.50,5.10,5.70),(8,285,'Edamame cocido sin vaina',0.500,'1/2','taza',78.00,95.00,8.50,4.00,7.80),(9,286,'Frijol bayo cocido',0.500,'1/2','taza',86.00,102.00,6.90,0.40,18.00),(10,287,'Frijol negro cocido',0.500,'1/2','taza',86.00,114.00,7.60,0.50,20.40),(11,288,'Frijol peruano cocido',0.500,'1/2','taza',86.00,104.00,7.00,0.40,18.40),(12,289,'Frijol de soya texturizada',0.333,'1/3','taza',28.00,94.00,14.50,0.30,8.40),(13,290,'Haba seca cocida',0.500,'1/2','taza',85.00,94.00,6.50,0.30,16.70),(14,291,'Hummus / puré de garbanzo',0.333,'1/3','taza',82.00,136.00,6.50,7.90,11.70),(15,292,'Lenteja roja cocida',0.500,'1/2','taza',99.00,115.00,8.90,0.40,19.90),(24,675,'Alubia blanca cocida',0.500,'1/2','taza',90.00,114.00,7.60,0.40,20.40),(25,676,'Frijol pinto cocido',0.500,'1/2','taza',86.00,122.00,7.70,0.60,22.40),(26,677,'Garbanzo en conserva drenado',0.500,'1/2','taza',82.00,120.00,6.50,2.00,19.60),(27,678,'Lenteja verde cocida',0.500,'1/2','taza',99.00,115.00,8.90,0.40,19.90),(28,679,'Tofu firme',0.500,'1/2','taza',126.00,94.00,10.20,5.20,2.40);
/*!40000 ALTER TABLE `smae_eq_leguminosas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_libres_energia`
--

DROP TABLE IF EXISTS `smae_eq_libres_energia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_libres_energia` (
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
  UNIQUE KEY `uk_eq_libres_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_libres_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_libres_energia`
--

LOCK TABLES `smae_eq_libres_energia` WRITE;
/*!40000 ALTER TABLE `smae_eq_libres_energia` DISABLE KEYS */;
INSERT INTO `smae_eq_libres_energia` VALUES (1,167,'Agua natural',1.000,'1','taza',240.00,0.00,0.00,0.00,0.00),(2,168,'Café negro sin azúcar',1.000,'1','taza',240.00,2.00,0.30,0.00,0.00),(3,169,'Gelatina sin azúcar',0.500,'1/2','taza',120.00,8.00,1.50,0.00,0.00),(4,170,'Té sin azúcar',1.000,'1','taza',240.00,0.00,0.00,0.00,0.00),(5,517,'Agua mineral sin gas ni azúcar',1.000,'1','taza',240.00,0.00,0.00,0.00,0.00),(6,518,'Canela molida',1.000,'1','cdita',2.60,6.00,0.10,0.00,2.10),(7,519,'Cilantro fresco picado',2.000,'2','cda',4.00,1.00,0.10,0.00,0.10),(8,520,'Consomé de pollo desgrasado',1.000,'1','taza',240.00,12.00,1.50,0.30,0.50),(9,521,'Epazote fresco',2.000,'2','ramas',10.00,3.00,0.30,0.10,0.40),(10,522,'Jugo de limón',1.000,'1','cda',15.00,4.00,0.10,0.00,1.10),(11,523,'Mostaza amarilla',1.000,'1','cdita',5.00,3.00,0.20,0.20,0.30),(12,524,'Vinagre de manzana o blanco',1.000,'1','cda',15.00,3.00,0.00,0.00,0.10),(13,753,'Agua saborizada sin azúcar ni calorías',1.000,'1','taza',240.00,0.00,0.00,0.00,0.00),(14,754,'Chile en polvo / paprika',1.000,'1','cdita',2.50,7.00,0.30,0.40,1.20),(15,755,'Clavo de olor / comino molido',1.000,'1','cdita',2.10,6.00,0.10,0.40,1.30),(16,756,'Orégano seco',1.000,'1','cda',3.00,8.00,0.30,0.10,1.90),(17,757,'Refresco light / sin calorías',1.000,'1','lata',355.00,0.00,0.00,0.00,0.00);
/*!40000 ALTER TABLE `smae_eq_libres_energia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_origen_animal`
--

DROP TABLE IF EXISTS `smae_eq_origen_animal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_origen_animal` (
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
  UNIQUE KEY `uk_eq_aoa_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_aoa_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=68 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_origen_animal`
--

LOCK TABLES `smae_eq_origen_animal` WRITE;
/*!40000 ALTER TABLE `smae_eq_origen_animal` DISABLE KEYS */;
INSERT INTO `smae_eq_origen_animal` VALUES (1,121,'Muy bajo aporte de grasa','Atún en agua drenado',0.333,'1/3','lata',30.00,35.00,7.60,0.30,0.00),(2,122,'Muy bajo aporte de grasa','Clara de huevo',2.000,'2','pieza',60.00,31.00,6.50,0.10,0.40),(3,123,'Muy bajo aporte de grasa','Pechuga de pavo sin piel',30.000,'30','gramos',30.00,39.00,8.20,0.40,0.00),(4,124,'Muy bajo aporte de grasa','Pescado blanco cocido',30.000,'30','gramos',30.00,29.00,6.40,0.20,0.00),(5,125,'Muy bajo aporte de grasa','Queso cottage',3.000,'3','cda',40.00,39.00,4.90,1.70,1.10),(6,128,'Bajo aporte de grasa','Bistec de res magro cocido',30.000,'30','gramos',30.00,55.00,8.80,1.90,0.00),(7,129,'Bajo aporte de grasa','Pollo sin piel cocido',30.000,'30','gramos',30.00,49.00,8.70,1.30,0.00),(8,130,'Bajo aporte de grasa','Queso panela',40.000,'40','gramos',40.00,86.00,6.80,6.20,0.90),(9,131,'Bajo aporte de grasa','Queso fresco',40.000,'40','gramos',40.00,80.00,6.00,5.60,1.20),(10,135,'Moderado aporte de grasa','Huevo entero',1.000,'1','pieza',50.00,72.00,6.30,4.80,0.40),(11,136,'Moderado aporte de grasa','Queso manchego',30.000,'30','gramos',30.00,112.00,7.50,8.80,0.60),(12,137,'Moderado aporte de grasa','Salmón cocido',30.000,'30','gramos',30.00,62.00,6.80,3.60,0.00),(13,138,'Alto aporte de grasa','Chorizo',25.000,'25','gramos',25.00,114.00,5.20,9.80,0.50),(14,139,'Alto aporte de grasa','Chuleta de cerdo',30.000,'30','gramos',30.00,89.00,7.10,6.50,0.00),(15,140,'Alto aporte de grasa','Queso chihuahua',30.000,'30','gramos',30.00,110.00,7.20,8.60,0.80),(16,300,'Muy bajo aporte de grasa','Camarón cocido pelado',35.000,'35','gramos',35.00,35.00,7.30,0.40,0.00),(17,301,'Muy bajo aporte de grasa','Carne de res deshebrada magra',30.000,'30','gramos',30.00,48.00,8.50,1.30,0.00),(18,302,'Muy bajo aporte de grasa','Jamón de pavo bajo en grasa',2.000,'2','rebanadas',42.00,41.00,6.80,1.10,0.80),(19,303,'Muy bajo aporte de grasa','Pechuga de pollo asada sin piel',30.000,'30','gramos',30.00,45.00,9.00,0.80,0.00),(20,304,'Muy bajo aporte de grasa','Queso panela light / reducido en grasa',45.000,'45','gramos',45.00,58.00,8.10,2.40,0.70),(21,307,'Bajo aporte de grasa','Carne molida de res magra cocida',30.000,'30','gramos',30.00,58.00,7.80,2.70,0.00),(22,308,'Bajo aporte de grasa','Filete de tilapia / huachinango',35.000,'35','gramos',35.00,45.00,8.80,0.80,0.00),(23,309,'Bajo aporte de grasa','Lomo de cerdo magro cocido',30.000,'30','gramos',30.00,54.00,8.30,2.10,0.00),(24,310,'Bajo aporte de grasa','Requesón',2.000,'2','cda',30.00,42.00,4.50,2.40,0.70),(25,314,'Moderado aporte de grasa','Arrachera de res',30.000,'30','gramos',30.00,74.00,7.40,4.70,0.00),(26,315,'Moderado aporte de grasa','Muslo de pollo con piel cocido',35.000,'35','gramos',35.00,78.00,8.40,4.70,0.00),(27,316,'Moderado aporte de grasa','Queso gouda',30.000,'30','gramos',30.00,107.00,7.50,8.20,0.70),(28,317,'Moderado aporte de grasa','Queso oaxaca',30.000,'30','gramos',30.00,88.00,7.10,6.50,0.50),(29,321,'Alto aporte de grasa','Costilla de cerdo',30.000,'30','gramos',30.00,95.00,7.20,7.20,0.00),(30,322,'Alto aporte de grasa','Longaniza',25.000,'25','gramos',25.00,112.00,5.40,9.60,0.60),(31,323,'Alto aporte de grasa','Salchicha de pavo o res',1.500,'1 1/2','pieza',45.00,108.00,5.80,8.90,1.10),(48,689,'Muy bajo aporte de grasa','Cazón / tiburón cocido',35.000,'35','gramos',35.00,45.00,7.30,1.60,0.00),(49,690,'Muy bajo aporte de grasa','Pulpo cocido',35.000,'35','gramos',35.00,57.00,10.40,0.70,1.50),(50,691,'Muy bajo aporte de grasa','Surimi',45.000,'45','gramos',45.00,44.00,6.80,0.40,3.10),(54,695,'Bajo aporte de grasa','Filete de mojarra cocida',35.000,'35','gramos',35.00,45.00,8.80,0.80,0.00),(55,696,'Bajo aporte de grasa','Pechuga de pavo horneada',30.000,'30','gramos',30.00,44.00,8.70,0.70,0.00),(56,697,'Bajo aporte de grasa','Queso ricotta',35.000,'35','gramos',35.00,61.00,4.00,4.50,1.10),(60,701,'Moderado aporte de grasa','Pierna de pollo sin piel cocida',35.000,'35','gramos',35.00,60.00,8.80,2.40,0.00),(61,702,'Moderado aporte de grasa','Queso mozzarella',30.000,'30','gramos',30.00,85.00,6.70,6.10,0.70),(64,707,'Alto aporte de grasa','Chicharrón de cerdo',15.000,'15','gramos',15.00,82.00,9.20,4.70,0.00),(65,708,'Alto aporte de grasa','Queso cheddar',30.000,'30','gramos',30.00,121.00,7.50,9.90,0.40);
/*!40000 ALTER TABLE `smae_eq_origen_animal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_eq_verduras`
--

DROP TABLE IF EXISTS `smae_eq_verduras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_eq_verduras` (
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
  UNIQUE KEY `uk_eq_verduras_alimento` (`smae_alimento_id`),
  CONSTRAINT `fk_eq_verduras_alimento` FOREIGN KEY (`smae_alimento_id`) REFERENCES `smae_alimentos` (`smae_alimento_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=119 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_verduras`
--

LOCK TABLES `smae_eq_verduras` WRITE;
/*!40000 ALTER TABLE `smae_eq_verduras` DISABLE KEYS */;
INSERT INTO `smae_eq_verduras` VALUES (1,1,'Acelga cocida',0.500,'1/2','taza',72.00,19.00,1.40,0.20,3.00),(2,2,'Brócoli cocido',0.500,'1/2','taza',92.00,26.00,2.70,0.40,4.60),(3,3,'Calabacita alargada cruda',1.000,'1','pieza',91.00,21.00,1.60,0.10,3.40),(4,4,'Chayote cocido picado',0.500,'1/2','taza',80.00,19.00,0.40,0.10,4.10),(5,5,'Espinaca cocida',0.500,'1/2','taza',122.00,21.00,3.40,0.20,3.20),(6,6,'Jitomate bola',1.000,'1','pieza',108.00,19.00,1.00,0.20,4.20),(7,7,'Nopal cocido',1.000,'1','taza',149.00,22.00,2.00,0.10,4.90),(8,8,'Pepino con cáscara rebanado',1.000,'1','taza',104.00,16.00,0.70,0.10,3.80),(9,9,'Zanahoria picada cruda',0.500,'1/2','taza',64.00,26.00,0.60,0.20,4.30),(11,31,'Apio crudo picado',0.750,'3/4','taza',76.00,12.00,0.50,0.10,2.30),(12,32,'Berro crudo',1.000,'1','taza',34.00,4.00,0.80,0.00,0.40),(13,33,'Betabel cocido picado',0.500,'1/2','taza',85.00,37.00,1.40,0.20,8.50),(15,35,'Brócoli crudo',1.000,'1','taza',88.00,30.00,2.10,0.30,5.80),(17,37,'Calabacita redonda cruda',1.000,'1','pieza',120.00,20.00,1.40,0.20,4.00),(18,38,'Cebolla blanca cocida picada',0.333,'1/3','taza',70.00,31.00,0.90,0.10,7.10),(19,39,'Champiñón crudo rebanado',1.000,'1','taza',70.00,15.00,2.20,0.20,2.30),(21,41,'Col morada cruda picada',1.000,'1','taza',89.00,28.00,1.30,0.10,6.60),(22,42,'Coliflor cocida',1.000,'1','taza',124.00,29.00,2.30,0.60,5.10),(23,43,'Ejote cocido',0.500,'1/2','taza',63.00,22.00,1.20,0.20,5.00),(25,45,'Flor de calabaza cocida',1.000,'1','taza',134.00,20.00,1.40,0.10,4.30),(27,47,'Jitomate saladet',1.500,'1 1/2','pieza',120.00,22.00,1.10,0.20,4.70),(28,48,'Lechuga orejona',3.000,'3','taza',165.00,25.00,2.00,0.20,4.60),(31,51,'Pimiento morrón crudo picado',1.000,'1','taza',149.00,39.00,1.50,0.40,9.00),(32,52,'Rábano crudo',5.000,'5','pieza',23.00,4.00,0.20,0.00,0.80),(33,53,'Verdolaga cocida',1.000,'1','taza',115.00,21.00,2.30,0.20,4.20),(35,177,'Alcachofa cocida',0.500,'1/2','pieza',60.00,28.00,1.40,0.10,6.70),(36,178,'Berenjena cocida en cubos',0.500,'1/2','taza',50.00,14.00,0.40,0.10,3.30),(37,179,'Calabacita criolla cocida',0.500,'1/2','taza',90.00,18.00,1.00,0.10,3.90),(38,180,'Cebolla cambray',3.000,'3','pieza',45.00,14.00,0.40,0.10,3.30),(39,181,'Cebolla morada cruda rebanada',0.500,'1/2','taza',58.00,23.00,0.60,0.10,5.40),(40,182,'Champiñón cocido rebanado',0.500,'1/2','taza',78.00,22.00,1.70,0.40,4.00),(41,183,'Chayote crudo picado',0.500,'1/2','taza',66.00,13.00,0.50,0.10,3.00),(42,184,'Chile jalapeño fresco',2.000,'2','pieza',28.00,8.00,0.30,0.10,1.80),(43,185,'Chile poblano',0.500,'1/2','pieza',60.00,12.00,1.20,0.10,2.70),(44,186,'Col de bruselas cocida',3.000,'3','pieza',63.00,23.00,1.60,0.30,4.50),(45,187,'Col blanca cruda picada',1.000,'1','taza',70.00,18.00,0.90,0.10,4.10),(46,188,'Coliflor cruda picada',1.000,'1','taza',100.00,25.00,1.90,0.30,5.00),(47,189,'Ejote crudo picado',0.500,'1/2','taza',55.00,17.00,1.00,0.10,3.90),(48,190,'Elotito cambray cocido',3.000,'3','pieza',66.00,25.00,1.20,0.30,5.60),(49,191,'Espinaca cruda',2.000,'2','taza',60.00,14.00,1.70,0.20,2.20),(50,192,'Flor de calabaza cruda',2.000,'2','taza',66.00,10.00,0.70,0.10,2.10),(51,193,'Germen de alfalfa',3.000,'3','taza',99.00,23.00,4.00,0.70,2.10),(52,194,'Germen de soya cocido',0.500,'1/2','taza',62.00,33.00,4.30,0.50,3.80),(53,195,'Hongo seta cocido',0.500,'1/2','taza',75.00,25.00,1.80,0.30,4.50),(54,196,'Jícama picada',0.500,'1/2','taza',60.00,23.00,0.40,0.10,5.30),(55,197,'Lechuga romana',3.000,'3','taza',141.00,24.00,1.70,0.40,4.60),(56,198,'Nopal crudo picado',1.000,'1','taza',86.00,14.00,1.10,0.10,2.80),(57,199,'Pepino sin cáscara rebanado',1.000,'1','taza',119.00,14.00,0.70,0.10,2.60),(58,200,'Pimiento morrón cocido',0.500,'1/2','taza',68.00,19.00,0.70,0.20,4.60),(59,201,'Zanahoria rallada cruda',0.500,'1/2','taza',55.00,23.00,0.50,0.10,5.30),(72,342,'Ejote cocido picado',0.500,'1/2','taza',55.00,17.00,1.00,0.10,3.90),(85,539,'Ajo picado',3.000,'3','dientes',9.00,13.00,0.60,0.00,3.00),(86,540,'Apio cocido picado',0.750,'3/4','taza',112.00,20.00,0.90,0.20,4.40),(87,541,'Betabel crudo rallado',0.500,'1/2','taza',68.00,29.00,1.10,0.10,6.50),(88,542,'Chile serrano fresco',3.000,'3','pieza',27.00,9.00,0.40,0.10,1.80),(89,543,'Chícharo fresco crudo',0.250,'1/4','taza',36.00,29.00,2.00,0.10,5.20),(90,544,'Col de bruselas cruda',4.000,'4','pieza',76.00,33.00,2.60,0.20,6.80),(91,545,'Col morada cocida',0.750,'3/4','taza',110.00,32.00,1.60,0.20,7.20),(92,546,'Espárrago cocido',6.000,'6','piezas',90.00,20.00,2.20,0.20,3.70),(93,547,'Flor de calabaza picada cocida',1.000,'1','taza',134.00,20.00,1.40,0.10,4.30),(94,548,'Hongo blanco / cremini crudo',1.000,'1','taza',86.00,19.00,2.10,0.10,3.70),(95,549,'Lechuga italiana / mantequilla',3.000,'3','taza',165.00,21.00,2.20,0.40,3.70),(96,550,'Nopal en tiras cocido',1.000,'1','taza',149.00,22.00,2.00,0.10,4.90),(97,551,'Poro rebanado cocido',0.500,'1/2','taza',52.00,16.00,0.40,0.10,3.90),(98,552,'Quelite cocido',0.500,'1/2','taza',75.00,23.00,2.40,0.20,4.10),(99,553,'Tomate verde / miltomate',4.000,'4','pieza',140.00,45.00,1.30,1.40,8.20),(100,554,'Verdolaga cruda',2.000,'2','taza',86.00,17.00,1.70,0.10,2.90),(101,555,'Zanahoria cocida en rodajas',0.500,'1/2','taza',78.00,27.00,0.60,0.10,6.40);
/*!40000 ALTER TABLE `smae_eq_verduras` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `smae_grupos`
--

DROP TABLE IF EXISTS `smae_grupos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `smae_grupos` (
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
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_grupos`
--

LOCK TABLES `smae_grupos` WRITE;
/*!40000 ALTER TABLE `smae_grupos` DISABLE KEYS */;
INSERT INTO `smae_grupos` VALUES (1,'VERD','Verduras','General',25.00,2.00,0.00,4.00,0.30,0,1),(2,'FRUT','Frutas','General',60.00,0.00,0.00,15.00,1.00,0,2),(3,'CER_SG','Cereales y tubérculos','Sin grasa',70.00,2.00,0.00,15.00,1.00,0,3),(4,'CER_CG','Cereales y tubérculos','Con grasa',115.00,2.00,5.00,15.00,1.00,0,4),(5,'LEG','Leguminosas','General',120.00,8.00,1.00,20.00,1.30,0,5),(6,'AOA_MBG','Alimentos de origen animal','Muy bajo aporte de grasa',40.00,7.00,1.00,0.00,0.00,0,6),(7,'AOA_BG','Alimentos de origen animal','Bajo aporte de grasa',55.00,7.00,3.00,0.00,0.00,0,7),(8,'AOA_MG','Alimentos de origen animal','Moderado aporte de grasa',75.00,7.00,5.00,0.00,0.00,0,8),(9,'AOA_AG','Alimentos de origen animal','Alto aporte de grasa',100.00,7.00,8.00,0.00,0.00,0,9),(10,'LEC_DES','Leche','Descremada',95.00,9.00,2.00,12.00,0.80,0,10),(11,'LEC_SEM','Leche','Semidescremada',110.00,9.00,4.00,12.00,0.80,0,11),(12,'LEC_ENT','Leche','Entera',150.00,9.00,8.00,12.00,0.80,0,12),(13,'LEC_AZU','Leche','Con azúcar',200.00,8.00,5.00,30.00,2.00,0,13),(14,'GRA_SP','Aceites y grasas','Sin proteína',45.00,0.00,5.00,0.00,0.00,0,14),(15,'GRA_CP','Aceites y grasas','Con proteína',70.00,3.00,5.00,3.00,0.20,0,15),(16,'AZU_SG','Azúcares','Sin grasa',40.00,0.00,0.00,10.00,0.70,0,16),(17,'AZU_CG','Azúcares','Con grasa',85.00,0.00,5.00,10.00,0.70,0,17),(18,'LIB_ENE','Alimentos libres en energía','General',0.00,0.00,0.00,0.00,0.00,1,18),(19,'BEB_ALC','Bebidas alcohólicas','General',140.00,0.00,0.00,20.00,1.30,0,19);
/*!40000 ALTER TABLE `smae_grupos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ui_botones_acciones`
--

DROP TABLE IF EXISTS `ui_botones_acciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ui_botones_acciones` (
  `boton_id` int unsigned NOT NULL AUTO_INCREMENT,
  `clave_boton` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `modulo` enum('resumen_paciente','evaluacion_asistida','menus_equivalentes','registrar_pagos_reportes','metricas_clinicas','historial_citas') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `etiqueta_visible` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ruta_destino` varchar(180) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipo_accion` enum('navegar','abrir_modal','guardar_registro','filtrar_grafica') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'navegar',
  `descripcion` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`boton_id`),
  UNIQUE KEY `uk_ui_botones_clave` (`clave_boton`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ui_botones_acciones`
--

LOCK TABLES `ui_botones_acciones` WRITE;
/*!40000 ALTER TABLE `ui_botones_acciones` DISABLE KEYS */;
INSERT INTO `ui_botones_acciones` VALUES (1,'btn_resumen_paciente','resumen_paciente','Resumen del paciente','/paciente/resumen','navegar','Muestra equivalencias diarias SMAE, recomendaciones de la nutrióloga y menús por tiempo de comida.'),(2,'btn_historial_citas','historial_citas','Historial de citas','/paciente/historial-citas','navegar','Consulta todas las citas/evaluaciones pasadas sin borrar ninguna.'),(3,'btn_nueva_cita_evaluacion','evaluacion_asistida','Nueva cita / Evaluación','/nutriologa/evaluacion-asistida','navegar','Registra medición InBody/ACCUNIQ, sugiere plan (ej. déficit calórico) y permite asesorar.'),(4,'btn_aprobar_plan','evaluacion_asistida','Aprobar y publicar plan','/api/planes/aprobar','guardar_registro','Guarda el plan vinculado a la cita y actualiza la vista del paciente.'),(5,'btn_menus_tiempo_comida','menus_equivalentes','Menús por tiempo de comida','/paciente/menus','navegar','Despliega equivalentes, menús y porciones sugeridas por tiempo de comida.'),(6,'btn_reportes_finanzas','registrar_pagos_reportes','Reportes','/consultorio/reportes','navegar','Muestra ingresos, gastos, balance y gráficas del consultorio.'),(7,'btn_agregar_pago','registrar_pagos_reportes','Agregar pago','#modal-registrar-pago','abrir_modal','Abre modal con monto, gasto/ingreso, fecha, concepto (\"en qué fue\") y Guardar.'),(8,'btn_guardar_pago','registrar_pagos_reportes','Guardar','/api/finanzas/movimientos','guardar_registro','Guarda el pago/gasto/ingreso y actualiza gráficas.'),(9,'btn_metricas_clinicas','metricas_clinicas','Métricas clínicas','/consultorio/metricas-clinicas','navegar','Calcula métricas globales con base en todos los pacientes activos.');
/*!40000 ALTER TABLE `ui_botones_acciones` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `v_historial_citas_paciente`
--

DROP TABLE IF EXISTS `v_historial_citas_paciente`;
/*!50001 DROP VIEW IF EXISTS `v_historial_citas_paciente`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_historial_citas_paciente` AS SELECT 
 1 AS `cita_id`,
 1 AS `paciente_id`,
 1 AS `paciente`,
 1 AS `estatus_paciente`,
 1 AS `numero_cita`,
 1 AS `fecha_cita`,
 1 AS `es_cita_vigente`,
 1 AS `peso_actual_kg`,
 1 AS `masa_grasa_kg`,
 1 AS `porcentaje_grasa`,
 1 AS `masa_muscular_esqueletica_kg`,
 1 AS `grasa_visceral_nivel`,
 1 AS `delta_peso_vs_cita_anterior_kg`,
 1 AS `delta_grasa_vs_cita_anterior_kg`,
 1 AS `delta_musculo_vs_cita_anterior_kg`,
 1 AS `delta_peso_vs_primera_cita_kg`,
 1 AS `delta_grasa_vs_primera_cita_kg`,
 1 AS `delta_musculo_vs_primera_cita_kg`,
 1 AS `enfoque_sugerido_sistema`,
 1 AS `recomendaciones_nutriologa`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_metricas_clinicas_pacientes_activos`
--

DROP TABLE IF EXISTS `v_metricas_clinicas_pacientes_activos`;
/*!50001 DROP VIEW IF EXISTS `v_metricas_clinicas_pacientes_activos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_metricas_clinicas_pacientes_activos` AS SELECT 
 1 AS `pacientes_activos_total`,
 1 AS `peso_promedio_kg`,
 1 AS `grasa_pct_promedio`,
 1 AS `masa_grasa_promedio_kg`,
 1 AS `musculo_promedio_kg`,
 1 AS `grasa_visceral_promedio`,
 1 AS `cambio_peso_acumulado_promedio_kg`,
 1 AS `cambio_grasa_acumulado_promedio_kg`,
 1 AS `cambio_musculo_acumulado_promedio_kg`,
 1 AS `kcal_meta_promedio`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_reportes_financieros_mensual`
--

DROP TABLE IF EXISTS `v_reportes_financieros_mensual`;
/*!50001 DROP VIEW IF EXISTS `v_reportes_financieros_mensual`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_reportes_financieros_mensual` AS SELECT 
 1 AS `anio`,
 1 AS `mes`,
 1 AS `periodo_ym`,
 1 AS `total_ingresos`,
 1 AS `total_gastos`,
 1 AS `balance_neto`,
 1 AS `total_registros`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_resumen_paciente_vigente`
--

DROP TABLE IF EXISTS `v_resumen_paciente_vigente`;
/*!50001 DROP VIEW IF EXISTS `v_resumen_paciente_vigente`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_resumen_paciente_vigente` AS SELECT 
 1 AS `paciente_id`,
 1 AS `paciente`,
 1 AS `estatus_paciente`,
 1 AS `cita_id`,
 1 AS `numero_cita`,
 1 AS `fecha_cita`,
 1 AS `peso_actual_kg`,
 1 AS `peso_meta_kg`,
 1 AS `porcentaje_grasa`,
 1 AS `masa_grasa_kg`,
 1 AS `masa_muscular_esqueletica_kg`,
 1 AS `tasa_metabolica_basal_kcal`,
 1 AS `gasto_energetico_total_kcal`,
 1 AS `diagnostico_nutricional`,
 1 AS `recomendaciones_nutriologa`,
 1 AS `plan_id`,
 1 AS `tipo_plan`,
 1 AS `kcal_meta_diaria`,
 1 AS `smae_grupo_id`,
 1 AS `codigo_grupo`,
 1 AS `nombre_grupo`,
 1 AS `subgrupo`,
 1 AS `orden_visual`,
 1 AS `equivalentes_diarios`,
 1 AS `kcal_calculadas`,
 1 AS `proteina_calculada_g`,
 1 AS `lipidos_calculados_g`,
 1 AS `hc_calculados_g`,
 1 AS `unidades_chc`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'consultorio_nutricion_integral'
--

--
-- Final view structure for view `v_historial_citas_paciente`
--

/*!50001 DROP VIEW IF EXISTS `v_historial_citas_paciente`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_historial_citas_paciente` AS select `c`.`cita_id` AS `cita_id`,`c`.`paciente_id` AS `paciente_id`,`p`.`nombre_completo` AS `paciente`,`p`.`estatus_paciente` AS `estatus_paciente`,`c`.`numero_cita` AS `numero_cita`,`c`.`fecha_cita` AS `fecha_cita`,`c`.`es_cita_vigente` AS `es_cita_vigente`,`c`.`peso_actual_kg` AS `peso_actual_kg`,`c`.`masa_grasa_kg` AS `masa_grasa_kg`,`c`.`porcentaje_grasa` AS `porcentaje_grasa`,`c`.`masa_muscular_esqueletica_kg` AS `masa_muscular_esqueletica_kg`,`c`.`grasa_visceral_nivel` AS `grasa_visceral_nivel`,`c`.`delta_peso_vs_cita_anterior_kg` AS `delta_peso_vs_cita_anterior_kg`,`c`.`delta_grasa_vs_cita_anterior_kg` AS `delta_grasa_vs_cita_anterior_kg`,`c`.`delta_musculo_vs_cita_anterior_kg` AS `delta_musculo_vs_cita_anterior_kg`,`c`.`delta_peso_vs_primera_cita_kg` AS `delta_peso_vs_primera_cita_kg`,`c`.`delta_grasa_vs_primera_cita_kg` AS `delta_grasa_vs_primera_cita_kg`,`c`.`delta_musculo_vs_primera_cita_kg` AS `delta_musculo_vs_primera_cita_kg`,`c`.`enfoque_sugerido_sistema` AS `enfoque_sugerido_sistema`,`c`.`recomendaciones_nutriologa` AS `recomendaciones_nutriologa` from (`clinica_citas_evaluaciones` `c` join `clinica_pacientes` `p` on((`p`.`paciente_id` = `c`.`paciente_id`))) order by `c`.`paciente_id`,`c`.`fecha_cita`,`c`.`cita_id` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_metricas_clinicas_pacientes_activos`
--

/*!50001 DROP VIEW IF EXISTS `v_metricas_clinicas_pacientes_activos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_metricas_clinicas_pacientes_activos` AS select count(distinct `p`.`paciente_id`) AS `pacientes_activos_total`,round(avg(`c`.`peso_actual_kg`),2) AS `peso_promedio_kg`,round(avg(`c`.`porcentaje_grasa`),2) AS `grasa_pct_promedio`,round(avg(`c`.`masa_grasa_kg`),2) AS `masa_grasa_promedio_kg`,round(avg(`c`.`masa_muscular_esqueletica_kg`),2) AS `musculo_promedio_kg`,round(avg(`c`.`grasa_visceral_nivel`),2) AS `grasa_visceral_promedio`,round(avg(`c`.`delta_peso_vs_primera_cita_kg`),2) AS `cambio_peso_acumulado_promedio_kg`,round(avg(`c`.`delta_grasa_vs_primera_cita_kg`),2) AS `cambio_grasa_acumulado_promedio_kg`,round(avg(`c`.`delta_musculo_vs_primera_cita_kg`),2) AS `cambio_musculo_acumulado_promedio_kg`,round(avg(`pn`.`kcal_meta_diaria`),0) AS `kcal_meta_promedio` from ((`clinica_pacientes` `p` left join `clinica_citas_evaluaciones` `c` on(((`c`.`paciente_id` = `p`.`paciente_id`) and (`c`.`es_cita_vigente` = 1)))) left join `plan_nutricional` `pn` on(((`pn`.`paciente_id` = `p`.`paciente_id`) and (`pn`.`plan_vigente` = 1)))) where (`p`.`estatus_paciente` = 'activo') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_reportes_financieros_mensual`
--

/*!50001 DROP VIEW IF EXISTS `v_reportes_financieros_mensual`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_reportes_financieros_mensual` AS select year(`finanzas_movimientos`.`fecha_movimiento`) AS `anio`,month(`finanzas_movimientos`.`fecha_movimiento`) AS `mes`,date_format(`finanzas_movimientos`.`fecha_movimiento`,'%Y-%m') AS `periodo_ym`,sum((case when ((`finanzas_movimientos`.`tipo_movimiento` = 'ingreso') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then `finanzas_movimientos`.`monto` else 0.00 end)) AS `total_ingresos`,sum((case when ((`finanzas_movimientos`.`tipo_movimiento` = 'gasto') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then `finanzas_movimientos`.`monto` else 0.00 end)) AS `total_gastos`,sum((case when ((`finanzas_movimientos`.`tipo_movimiento` = 'ingreso') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then `finanzas_movimientos`.`monto` when ((`finanzas_movimientos`.`tipo_movimiento` = 'gasto') and (`finanzas_movimientos`.`estatus_pago` <> 'cancelado')) then -(`finanzas_movimientos`.`monto`) else 0.00 end)) AS `balance_neto`,count(0) AS `total_registros` from `finanzas_movimientos` group by `anio`,`mes`,`periodo_ym` order by `periodo_ym` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_resumen_paciente_vigente`
--

/*!50001 DROP VIEW IF EXISTS `v_resumen_paciente_vigente`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_resumen_paciente_vigente` AS select `p`.`paciente_id` AS `paciente_id`,`p`.`nombre_completo` AS `paciente`,`p`.`estatus_paciente` AS `estatus_paciente`,`c`.`cita_id` AS `cita_id`,`c`.`numero_cita` AS `numero_cita`,`c`.`fecha_cita` AS `fecha_cita`,`c`.`peso_actual_kg` AS `peso_actual_kg`,`c`.`peso_meta_kg` AS `peso_meta_kg`,`c`.`porcentaje_grasa` AS `porcentaje_grasa`,`c`.`masa_grasa_kg` AS `masa_grasa_kg`,`c`.`masa_muscular_esqueletica_kg` AS `masa_muscular_esqueletica_kg`,`c`.`tasa_metabolica_basal_kcal` AS `tasa_metabolica_basal_kcal`,`c`.`gasto_energetico_total_kcal` AS `gasto_energetico_total_kcal`,`c`.`diagnostico_nutricional` AS `diagnostico_nutricional`,`c`.`recomendaciones_nutriologa` AS `recomendaciones_nutriologa`,`pn`.`plan_id` AS `plan_id`,`pn`.`tipo_plan` AS `tipo_plan`,`pn`.`kcal_meta_diaria` AS `kcal_meta_diaria`,`sg`.`smae_grupo_id` AS `smae_grupo_id`,`sg`.`codigo_grupo` AS `codigo_grupo`,`sg`.`nombre_grupo` AS `nombre_grupo`,`sg`.`subgrupo` AS `subgrupo`,`sg`.`orden_visual` AS `orden_visual`,`ped`.`equivalentes_diarios` AS `equivalentes_diarios`,`ped`.`kcal_calculadas` AS `kcal_calculadas`,`ped`.`proteina_calculada_g` AS `proteina_calculada_g`,`ped`.`lipidos_calculados_g` AS `lipidos_calculados_g`,`ped`.`hc_calculados_g` AS `hc_calculados_g`,round((`ped`.`hc_calculados_g` / 15.0),2) AS `unidades_chc` from ((((`clinica_pacientes` `p` left join `clinica_citas_evaluaciones` `c` on(((`c`.`paciente_id` = `p`.`paciente_id`) and (`c`.`es_cita_vigente` = 1)))) left join `plan_nutricional` `pn` on(((`pn`.`paciente_id` = `p`.`paciente_id`) and (`pn`.`plan_vigente` = 1)))) left join `plan_equivalentes_diarios` `ped` on((`ped`.`plan_id` = `pn`.`plan_id`))) left join `smae_grupos` `sg` on((`sg`.`smae_grupo_id` = `ped`.`smae_grupo_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-28 16:40:00
