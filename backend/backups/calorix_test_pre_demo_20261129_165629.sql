-- MySQL dump 10.13  Distrib 8.0.40, for Win64 (x86_64)
--
-- Host: localhost    Database: calorix_test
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
-- Current Database: `calorix_test`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `calorix_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `calorix_test`;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinica_citas_evaluaciones`
--

LOCK TABLES `clinica_citas_evaluaciones` WRITE;
/*!40000 ALTER TABLE `clinica_citas_evaluaciones` DISABLE KEYS */;
/*!40000 ALTER TABLE `clinica_citas_evaluaciones` ENABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinica_pacientes`
--

LOCK TABLES `clinica_pacientes` WRITE;
/*!40000 ALTER TABLE `clinica_pacientes` DISABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clinica_usuarios`
--

LOCK TABLES `clinica_usuarios` WRITE;
/*!40000 ALTER TABLE `clinica_usuarios` DISABLE KEYS */;
INSERT INTO `clinica_usuarios` VALUES (1,'Nutrióloga Prueba','nutriologaprueba@gmail.com','scrypt$c5b9373a39763218bf520380c7d5940d$2b34c5d82bfe4182d62800cfabf186062095a16301029150878a4297b063dd07027d41443d09249fa5b9bb99b88837bc0e27b6ae7b01a8eb7f0f6a285e5342f6','nutriologa',1,NULL,'2026-11-29 06:33:44'),(2,'Admin Calorix','soportecalorix3312@gmail.com','scrypt$7457052398935839c7fd0ced70437738$dd608dc6feaef4407f40e6e110a65ee380fff3b27f1f1b74cb20aaa710fef09c5257847bfc01003e00f6ccb5ea2ba697812e8a034df20c9746334d2afaff9235','admin',1,NULL,'2026-11-29 14:20:52'),(3,'Nutri�loga TEST 2','nutriologa2.test@calorix.test','scrypt$3f2da38ed890f7a537c008d485d1e1fe$0445cfedddf00c1265459ad02ad8badb36d8ed1857469b7040c7f50d9af8701cc6b7bc4696a7418199899c2820a0e0ff40fdb25cc89a17de9306e396cd8fd721','nutriologa',1,NULL,'2026-11-29 14:21:12');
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_condicion_especial`
--

LOCK TABLES `dim_condicion_especial` WRITE;
/*!40000 ALTER TABLE `dim_condicion_especial` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_enfermedades`
--

LOCK TABLES `dim_enfermedades` WRITE;
/*!40000 ALTER TABLE `dim_enfermedades` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_habitos`
--

LOCK TABLES `dim_habitos` WRITE;
/*!40000 ALTER TABLE `dim_habitos` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_medicamentos`
--

LOCK TABLES `dim_medicamentos` WRITE;
/*!40000 ALTER TABLE `dim_medicamentos` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_suplementos`
--

LOCK TABLES `dim_suplementos` WRITE;
/*!40000 ALTER TABLE `dim_suplementos` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_tipo_plan_nutricional`
--

LOCK TABLES `dim_tipo_plan_nutricional` WRITE;
/*!40000 ALTER TABLE `dim_tipo_plan_nutricional` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `finanzas_categorias`
--

LOCK TABLES `finanzas_categorias` WRITE;
/*!40000 ALTER TABLE `finanzas_categorias` DISABLE KEYS */;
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
-- Table structure for table `membresia_creacion_intentos`
--

DROP TABLE IF EXISTS `membresia_creacion_intentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `membresia_creacion_intentos` (
  `intento_id` int unsigned NOT NULL AUTO_INCREMENT,
  `suscripcion_id` int unsigned NOT NULL,
  `usuario_id` int unsigned NOT NULL,
  `external_reference` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token_solicitud` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estatus` enum('preparado','enviado_incierto','confirmado','no_enviada','anomalia_duplicados','requiere_revision') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'preparado',
  `http_status` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_error_code` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_error_message` text COLLATE utf8mb4_unicode_ci,
  `mp_request_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mp_preapproval_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `evidencia` text COLLATE utf8mb4_unicode_ci,
  `creado_en` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `enviado_en` datetime DEFAULT NULL,
  `confirmado_en` datetime DEFAULT NULL,
  `ultima_verificacion_en` datetime DEFAULT NULL,
  `siguiente_verificacion_en` datetime DEFAULT NULL,
  `intentos_verificacion` tinyint unsigned NOT NULL DEFAULT '0',
  `resolucion` enum('adoptar','liberar','mantener_incierto') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `resuelto_por` int unsigned DEFAULT NULL,
  `resuelto_en` datetime DEFAULT NULL,
  `resolucion_motivo` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`intento_id`),
  UNIQUE KEY `uk_membresia_creacion_intentos_token` (`token_solicitud`),
  KEY `idx_membresia_creacion_intentos_suscripcion` (`suscripcion_id`),
  KEY `idx_membresia_creacion_intentos_usuario` (`usuario_id`),
  KEY `idx_membresia_creacion_intentos_estatus` (`estatus`,`siguiente_verificacion_en`),
  CONSTRAINT `fk_membresia_creacion_intentos_suscripcion` FOREIGN KEY (`suscripcion_id`) REFERENCES `membresia_suscripciones` (`suscripcion_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_creacion_intentos_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_creacion_intentos`
--

LOCK TABLES `membresia_creacion_intentos` WRITE;
/*!40000 ALTER TABLE `membresia_creacion_intentos` DISABLE KEYS */;
INSERT INTO `membresia_creacion_intentos` VALUES (1,1,1,'calorix-nut-1-sub-1-565332a4-908c-4594-9023-f5eee18efc6a','704ee51d-cbdb-4b96-b8ed-f34b4976bf49','no_enviada','400',NULL,'Mercado Pago respondió 400',NULL,NULL,'{\"tipo\":\"verificacion_api_sin_suscripcion\",\"resultados_api\":0,\"paginas_revisadas\":1,\"panel_sin_suscripciones\":true,\"panel_sin_actividad\":true,\"confirmado_en\":\"2026-11-29T14:05:18.000Z\",\"verificado_en\":\"test\",\"intentos_verificacion\":5,\"http_status\":\"400\"}','2026-11-29 06:35:35','2026-11-29 06:35:35',NULL,'2026-11-29 07:58:18','2026-11-29 13:58:18',5,'liberar',1,'2026-11-29 08:53:48','Sin suscripción en API TEST ni panel tras 5 verificaciones'),(2,2,1,'calorix-nut-1-sub-2-52ad3f88-326f-42db-be5b-d543a4078ef2','a51d31ab-b74f-49cf-a749-a751e666cd41','no_enviada','400',NULL,'Mercado Pago respondió 400 | {\"message\":\"Both payer and collector must be real or test users\",\"status\":\"400\"}',NULL,NULL,'{\"tipo\":\"verificacion_api_sin_suscripcion\",\"resultados_api\":0,\"paginas_revisadas\":1,\"panel_sin_suscripciones\":true,\"panel_sin_actividad\":true,\"confirmado_en\":\"2026-11-29T15:20:55.000Z\",\"verificado_en\":\"test\",\"verificacion_directa\":true,\"cuenta_vendedora_confirmada\":true,\"motivo_rechazo\":\"payer_collector_mix\",\"intentos_verificacion\":4,\"http_status\":\"400\"}','2026-11-29 09:15:55','2026-11-29 09:15:55',NULL,'2026-11-29 09:38:13','2026-11-29 10:38:13',4,'liberar',1,'2026-11-29 09:55:21','Rechazo MP por payer y collector mixtos; API TEST y panel sin suscripcion'),(3,3,1,'calorix-nut-1-sub-3-3bd128d7-6c6a-437c-9d2f-4a480b9e7990','2a763b12-a7d9-4ee2-98aa-25bd3aa4d079','no_enviada','429',NULL,'Mercado Pago respondió 429 | {\"message\":\"local_rate_limited\",\"status\":\"429\"}',NULL,NULL,'{\"tipo\":\"verificacion_api_sin_suscripcion\",\"resultados_api\":0,\"paginas_revisadas\":1,\"panel_sin_suscripciones\":true,\"panel_sin_actividad\":true,\"confirmado_en\":\"2026-11-29T16:07:40.000Z\",\"verificado_en\":\"test\",\"verificacion_directa\":true,\"cuenta_vendedora_confirmada\":true,\"motivo_rechazo\":\"rate_limited\",\"intentos_verificacion\":3,\"http_status\":\"429\"}','2026-11-29 10:00:50','2026-11-29 10:00:50',NULL,'2026-11-29 10:07:40','2026-11-29 10:22:40',3,'liberar',1,'2026-11-29 10:11:32','Rate limit de MP sin suscripcion creada; API TEST y panel sin resultados'),(4,4,1,'calorix-nut-1-sub-4-0bd3f9de-ffb2-42ec-815c-917f3e785fb6','7edf92c0-771d-416f-9fa2-fe2f2f9b6d56','no_enviada','400',NULL,'Mercado Pago respondió 400 | {\"message\":\"Payer and collector cannot be the same user\",\"status\":\"400\"}',NULL,NULL,'{\"tipo\":\"verificacion_api_sin_suscripcion\",\"resultados_api\":0,\"paginas_revisadas\":1,\"panel_sin_suscripciones\":true,\"panel_sin_actividad\":true,\"confirmado_en\":\"2026-11-29T16:55:07.000Z\",\"verificado_en\":\"test\",\"verificacion_directa\":true,\"cuenta_vendedora_confirmada\":true,\"motivo_rechazo\":\"payer_collector_same\",\"intentos_verificacion\":3,\"http_status\":\"400\"}','2026-11-29 10:55:07','2026-11-29 10:55:07',NULL,'2026-11-29 11:01:55','2026-11-29 11:16:55',3,'liberar',1,'2026-11-29 11:04:04','Payer TEST igual al vendedor; API TEST y panel sin suscripcion'),(5,5,1,'calorix-nut-1-sub-5-245c2d63-91a8-466a-b904-e314dfc053dc','a285597c-e155-4ff0-8f11-5aae72f4a3e2','no_enviada',NULL,NULL,NULL,NULL,'aa7afa0d717440ae8ec493de15f61608','{\"tipo\":\"wal_no_envio\",\"resultados_api\":0,\"pagos_remitos\":0,\"verificado_en\":\"test\"}','2026-11-29 12:30:03','2026-11-29 12:30:03','2026-11-29 12:30:04','2026-11-29 12:30:04',NULL,0,'liberar',1,'2026-11-29 13:32:17','Preaprobacion de aplicacion/vendedor anterior; sin cobros y credenciales TEST alineadas a Calorix_Suscripciones'),(6,6,1,'calorix-nut-1-sub-6-ea1a6f48-04a1-4bc5-8cd0-1fc0b67c1aee','93c5fc74-f189-4670-9f3b-e72042d5b672','confirmado',NULL,NULL,NULL,NULL,'565d405898354d368f142e2e10fb818c','{\"evidencia\":\"respuesta\",\"id\":\"565d405898354d368f142e2e10fb818c\"}','2026-11-29 13:32:59','2026-11-29 13:32:59','2026-11-29 13:33:00','2026-11-29 13:33:00',NULL,0,NULL,NULL,NULL,NULL),(7,7,3,'calorix-nut-3-sub-7-2486829b-5e35-4944-9ea5-b7e11dc82859','375b0616-4897-4a3f-a01a-30a93d3ee336','confirmado',NULL,NULL,NULL,NULL,'0520e4f7e76e4686af47c0acbf56ae47','{\"evidencia\":\"respuesta\",\"id\":\"0520e4f7e76e4686af47c0acbf56ae47\"}','2026-11-29 14:26:47','2026-11-29 14:26:47','2026-11-29 14:26:49','2026-11-29 14:26:49',NULL,0,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `membresia_creacion_intentos` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_estados_historial`
--

LOCK TABLES `membresia_estados_historial` WRITE;
/*!40000 ALTER TABLE `membresia_estados_historial` DISABLE KEYS */;
INSERT INTO `membresia_estados_historial` VALUES (1,1,NULL,'enviado_incierto','creacion_fallida',NULL,NULL,'admin','Sin suscripción en API TEST ni panel tras 5 verificaciones (verificacion_api_sin_suscripcion)','intento:1',NULL,'43cbf791e6b88ac699c9e108f740646a12c3648458c59160cfe228ea0ce8618d','2026-11-29 08:53:48'),(2,2,NULL,'enviado_incierto','creacion_fallida',NULL,NULL,'admin','Rechazo MP por payer y collector mixtos; API TEST y panel sin suscripcion (verificacion_api_sin_suscripcion)','intento:2',NULL,'d38e76a06b9ba234d6b2b966364d1ecb6c218db61f83d5f2b857acb36d7d60f7','2026-11-29 09:55:21'),(3,3,NULL,'enviado_incierto','creacion_fallida',NULL,NULL,'admin','Rate limit de MP sin suscripcion creada; API TEST y panel sin resultados (verificacion_api_sin_suscripcion)','intento:3',NULL,'a6703faebbcd8768160daad02b406e9a23f802071f540262d24258a8b5503b51','2026-11-29 10:11:32'),(4,4,NULL,'enviado_incierto','creacion_fallida',NULL,NULL,'admin','Payer TEST igual al vendedor; API TEST y panel sin suscripcion (verificacion_api_sin_suscripcion)','intento:4',NULL,'c2aa600bbeaea2a64bad9f57c7cfb38d66398806777387a3cef492c62b7519b2','2026-11-29 11:04:04'),(5,5,NULL,'enviado_incierto','confirmado',NULL,'pending','job','creacion_adoptada','intento:5|preapproval:aa7afa0d717440ae8ec493de15f61608',NULL,'e68ca661115b8ea07cc9fa027c224381848049bcd3671a50c5b3d4d049aa2329','2026-11-29 12:30:04'),(6,5,NULL,'enviado_incierto','creacion_fallida',NULL,NULL,'admin','Preaprobacion de aplicacion/vendedor anterior; sin cobros y credenciales TEST alineadas a Calorix_Suscripciones (wal_no_envio)','intento:5',NULL,'af521cc86db5ffb69a7d28796131512ae6363cc558c243b68d3ca516af13bb18','2026-11-29 13:32:17'),(7,6,NULL,'enviado_incierto','confirmado',NULL,'pending','job','creacion_adoptada','intento:6|preapproval:565d405898354d368f142e2e10fb818c',NULL,'2b720cd6093befedb752ba01377ad27dfa19ee216c9b91e0e819bd04a5d5be28','2026-11-29 13:33:00'),(8,6,NULL,'pendiente_pago','al_corriente','pending','authorized','api','primer_pago_aprobado','pago:192360293108',NULL,'d4c879d36ba66ac72c7114e58e0e3b9281ad9b0106bafc9d181feaac999d9de0','2026-11-29 14:05:54'),(9,7,NULL,'enviado_incierto','confirmado',NULL,'pending','job','creacion_adoptada','intento:7|preapproval:0520e4f7e76e4686af47c0acbf56ae47',NULL,'6773cfdee5b8c49f2df2bcdb0c995deab7ef2495d4af0adf6db255bc797800a4','2026-11-29 14:26:49'),(10,7,NULL,'pendiente_pago','al_corriente','pending','authorized','webhook','primer_pago_aprobado','pago:191254368657',NULL,'d84d49bb50b2f1ce1eaa9aaa610250fa342c86f0e99912b0f065b0772d7767bb','2026-11-29 16:31:40');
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
INSERT INTO `membresia_facturas` VALUES (1,6,'7034429143','192360293108','calorix-nut-1-sub-6-ea1a6f48-04a1-4bc5-8cd0-1fc0b67c1aee','recurring','processed',NULL,'approved','accredited',499.00,'MXN','2026-11-29 19:43:56',1,'2026-11-29 19:43:57','2026-11-29 19:44:01','2026-11-29 14:05:54','2026-11-29 14:06:16','2026-11-29 14:06:16'),(3,7,'7034430263','191254368657','calorix-nut-3-sub-7-2486829b-5e35-4944-9ea5-b7e11dc82859','recurring','processed',NULL,'approved','accredited',499.00,'MXN','2026-11-29 20:47:17',1,'2026-11-29 20:47:59','2026-11-29 20:47:22','2026-11-29 16:31:40',NULL,'2026-11-29 16:31:40');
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
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_notificaciones`
--

LOCK TABLES `membresia_notificaciones` WRITE;
/*!40000 ALTER TABLE `membresia_notificaciones` DISABLE KEYS */;
INSERT INTO `membresia_notificaciones` VALUES (1,1,6,NULL,NULL,'1b369322527fe1070d15fff5ce63cbbe5885ef4a907a67fcf829d40ff1bfb24b','pago_confirmado','Pago confirmado','Calorix confirmó tu pago y tu membresía está activa.','{\"pago_id\":\"192360293108\",\"monto\":499,\"moneda\":\"MXN\"}',NULL,'2026-11-29 14:05:54'),(2,3,7,NULL,NULL,'f3cf9f2698f5395b6c3142ace9c0d73d39a940d320332e5db506edb096d29baa','pago_confirmado','Pago confirmado','Calorix confirmó tu pago y tu membresía está activa.','{\"pago_id\":\"191254368657\",\"monto\":499,\"moneda\":\"MXN\"}',NULL,'2026-11-29 16:31:40');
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
INSERT INTO `membresia_plan_limites` VALUES (1,1,'pacientes_activos',50,1,'2026-11-29 04:03:20',NULL),(2,1,'almacenamiento_mb',5120,1,'2026-11-29 04:03:20',NULL),(3,2,'pacientes_activos',100,1,'2026-11-29 04:03:20',NULL),(4,2,'almacenamiento_mb',10240,1,'2026-11-29 04:03:20',NULL),(5,3,'pacientes_activos',150,1,'2026-11-29 04:03:20',NULL),(6,3,'almacenamiento_mb',20480,1,'2026-11-29 04:03:20',NULL);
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
INSERT INTO `membresia_planes` VALUES (1,'estandar','Estándar',499.00,'MXN',1,'months',1,'2026-11-29 04:03:20',NULL),(2,'crecimiento','Crecimiento',699.00,'MXN',1,'months',1,'2026-11-29 04:03:20',NULL),(3,'integral','Integral',899.00,'MXN',1,'months',1,'2026-11-29 04:03:20',NULL);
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
INSERT INTO `membresia_suscripcion_actual` VALUES (1,6,'2026-11-29 13:32:59'),(3,7,'2026-11-29 14:26:47');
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
  `fase_creacion` enum('sin_intento','preparado','enviado_incierto','confirmado','no_enviada','anomalia_duplicados','requiere_revision') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'sin_intento',
  `intento_actual_id` int unsigned DEFAULT NULL,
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
  KEY `fk_membresia_suscripciones_intento_actual` (`intento_actual_id`),
  CONSTRAINT `fk_membresia_suscripciones_intento_actual` FOREIGN KEY (`intento_actual_id`) REFERENCES `membresia_creacion_intentos` (`intento_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_operacion_actual` FOREIGN KEY (`operacion_actual_id`) REFERENCES `membresia_operaciones` (`operacion_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_plan_actual` FOREIGN KEY (`plan_actual_id`) REFERENCES `membresia_planes` (`plan_membresia_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_plan_programado` FOREIGN KEY (`plan_programado_id`) REFERENCES `membresia_planes` (`plan_membresia_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_membresia_suscripciones_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `clinica_usuarios` (`usuario_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_suscripciones`
--

LOCK TABLES `membresia_suscripciones` WRITE;
/*!40000 ALTER TABLE `membresia_suscripciones` DISABLE KEYS */;
INSERT INTO `membresia_suscripciones` VALUES (1,1,1,NULL,NULL,NULL,'calorix-nut-1-sub-1-565332a4-908c-4594-9023-f5eee18efc6a','nutriologaprueba@gmail.com',499.00,'MXN',1,'months',NULL,'pending','creacion_fallida','no_enviada',1,'pendiente','dentro',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-11-29 08:53:48','2026-11-29 06:35:35','2026-11-29 08:53:48'),(2,1,1,NULL,NULL,NULL,'calorix-nut-1-sub-2-52ad3f88-326f-42db-be5b-d543a4078ef2','nutriologaprueba@gmail.com',499.00,'MXN',1,'months',NULL,'pending','creacion_fallida','no_enviada',2,'pendiente','dentro',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-11-29 09:55:21','2026-11-29 09:15:55','2026-11-29 09:55:21'),(3,1,1,NULL,NULL,NULL,'calorix-nut-1-sub-3-3bd128d7-6c6a-437c-9d2f-4a480b9e7990','test_user_1685692182876669481@testuser.com',499.00,'MXN',1,'months',NULL,'pending','creacion_fallida','no_enviada',3,'pendiente','dentro',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-11-29 10:11:32','2026-11-29 10:00:50','2026-11-29 10:11:32'),(4,1,1,NULL,NULL,NULL,'calorix-nut-1-sub-4-0bd3f9de-ffb2-42ec-815c-917f3e785fb6','test_user_1685692182876669481@testuser.com',499.00,'MXN',1,'months',NULL,'pending','creacion_fallida','no_enviada',4,'pendiente','dentro',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-11-29 11:04:04','2026-11-29 10:55:06','2026-11-29 11:04:04'),(5,1,1,NULL,NULL,'aa7afa0d717440ae8ec493de15f61608','calorix-nut-1-sub-5-245c2d63-91a8-466a-b904-e314dfc053dc','test_user_6348260207797153205@testuser.com',499.00,'MXN',1,'months','https://www.mercadopago.com.mx/subscriptions/checkout?preapproval_id=aa7afa0d717440ae8ec493de15f61608&activation=true','pending','creacion_fallida','no_enviada',5,'pendiente','dentro','3889067104','5361604385495808','3887137756',NULL,NULL,NULL,NULL,NULL,'2026-12-06 12:30:04',NULL,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,'2026-11-29 13:32:17','2026-11-29 12:30:03','2026-11-29 13:32:17'),(6,1,1,NULL,NULL,'565d405898354d368f142e2e10fb818c','calorix-nut-1-sub-6-ea1a6f48-04a1-4bc5-8cd0-1fc0b67c1aee','test_user_7345130202380543437@testuser.com',499.00,'MXN',1,'months','https://www.mercadopago.com.mx/subscriptions/checkout?preapproval_id=565d405898354d368f142e2e10fb818c','authorized','al_corriente','confirmado',6,'activo','dentro','3887137756','8344912751397981','3887137770',0,'green','2026-12-29 19:43:56','2026-12-29 19:43:56',NULL,'2026-12-06 13:33:00',NULL,NULL,NULL,NULL,0,NULL,NULL,'192360293108','2026-11-29 19:43:57','2026-11-29 14:06:16','2026-11-29 13:32:59','2026-11-29 14:06:16'),(7,3,1,NULL,NULL,'0520e4f7e76e4686af47c0acbf56ae47','calorix-nut-3-sub-7-2486829b-5e35-4944-9ea5-b7e11dc82859','test_user_7345130202380543437@testuser.com',499.00,'MXN',1,'months','https://www.mercadopago.com.mx/subscriptions/checkout?preapproval_id=0520e4f7e76e4686af47c0acbf56ae47','authorized','al_corriente','confirmado',7,'activo','dentro','3887137756','8344912751397981','3887137770',0,'green','2026-12-29 20:47:17','2026-12-29 20:47:17',NULL,'2026-12-06 14:26:49',NULL,NULL,NULL,NULL,0,NULL,NULL,'191254368657','2026-11-29 20:47:18','2026-11-29 16:31:40','2026-11-29 14:26:47','2026-11-29 16:31:40');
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
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `membresia_webhook_eventos`
--

LOCK TABLES `membresia_webhook_eventos` WRITE;
/*!40000 ALTER TABLE `membresia_webhook_eventos` DISABLE KEYS */;
INSERT INTO `membresia_webhook_eventos` VALUES (1,'236540c5d31ed758ed59768b7b876941fa5dcec7fe5b5fa61c8a892254139507','payment','payment.updated','123456','191254368657','d1b046c8-3b55-4b77-a73a-5041b147f2c1',0,1,'{\"action\":\"payment.updated\",\"api_version\":\"v1\",\"data\":{\"id\":\"191254368657\"},\"date_created\":\"2021-11-01T02:02:02Z\",\"id\":\"123456\",\"live_mode\":false,\"type\":\"payment\",\"user_id\":\"3887137756\"}',1,'procesado',0,NULL,NULL,7,'2026-11-29 16:31:40',NULL,'2026-11-29 16:31:38');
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_alimentos`
--

LOCK TABLES `smae_alimentos` WRITE;
/*!40000 ALTER TABLE `smae_alimentos` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_azucares`
--

LOCK TABLES `smae_eq_azucares` WRITE;
/*!40000 ALTER TABLE `smae_eq_azucares` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_bebidas_alcoholicas`
--

LOCK TABLES `smae_eq_bebidas_alcoholicas` WRITE;
/*!40000 ALTER TABLE `smae_eq_bebidas_alcoholicas` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_cereales_con_grasa`
--

LOCK TABLES `smae_eq_cereales_con_grasa` WRITE;
/*!40000 ALTER TABLE `smae_eq_cereales_con_grasa` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_cereales_sin_grasa`
--

LOCK TABLES `smae_eq_cereales_sin_grasa` WRITE;
/*!40000 ALTER TABLE `smae_eq_cereales_sin_grasa` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_frutas`
--

LOCK TABLES `smae_eq_frutas` WRITE;
/*!40000 ALTER TABLE `smae_eq_frutas` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_grasas`
--

LOCK TABLES `smae_eq_grasas` WRITE;
/*!40000 ALTER TABLE `smae_eq_grasas` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_leche`
--

LOCK TABLES `smae_eq_leche` WRITE;
/*!40000 ALTER TABLE `smae_eq_leche` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_leguminosas`
--

LOCK TABLES `smae_eq_leguminosas` WRITE;
/*!40000 ALTER TABLE `smae_eq_leguminosas` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_libres_energia`
--

LOCK TABLES `smae_eq_libres_energia` WRITE;
/*!40000 ALTER TABLE `smae_eq_libres_energia` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_origen_animal`
--

LOCK TABLES `smae_eq_origen_animal` WRITE;
/*!40000 ALTER TABLE `smae_eq_origen_animal` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_eq_verduras`
--

LOCK TABLES `smae_eq_verduras` WRITE;
/*!40000 ALTER TABLE `smae_eq_verduras` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `smae_grupos`
--

LOCK TABLES `smae_grupos` WRITE;
/*!40000 ALTER TABLE `smae_grupos` DISABLE KEYS */;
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ui_botones_acciones`
--

LOCK TABLES `ui_botones_acciones` WRITE;
/*!40000 ALTER TABLE `ui_botones_acciones` DISABLE KEYS */;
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
-- Dumping routines for database 'calorix_test'
--

--
-- Current Database: `calorix_test`
--

USE `calorix_test`;

--
-- Final view structure for view `v_historial_citas_paciente`
--

/*!50001 DROP VIEW IF EXISTS `v_historial_citas_paciente`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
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
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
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
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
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
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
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

-- Dump completed on 2026-11-29 16:56:35
