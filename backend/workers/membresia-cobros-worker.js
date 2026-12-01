const db = require('../db');
const cobros = require('../utils/membresia-cobros');
const creacion = require('../utils/creacion-recuperacion');
const cancelacion = require('../utils/membresia-cancelacion');
const cambioPlan = require('../utils/membresia-cambio-plan');
const entorno = require('../utils/entorno');

function enteroPositivo(valor, defecto) {
  const numero = Number(valor);
  return Number.isInteger(numero) && numero > 0 ? numero : defecto;
}

const INTERVALO_MS = enteroPositivo(process.env.COBROS_WORKER_INTERVAL_MS, 60000);
const NOMBRE_GLOBAL = entorno.nombreBloqueo('cobros_worker');

let enCiclo = false;
let temporizador = null;

async function adquirirBloqueo(conexion) {
  const [filas] = await conexion.query('SELECT GET_LOCK(?, 0) AS adquirido', [NOMBRE_GLOBAL]);
  return Boolean(filas[0] && Number(filas[0].adquirido) === 1);
}

async function liberarBloqueo(conexion) {
  for (let intento = 0; intento < 2; intento += 1) {
    try {
      const [filas] = await conexion.query('SELECT RELEASE_LOCK(?) AS liberado', [NOMBRE_GLOBAL]);
      if (Number(filas[0] && filas[0].liberado) === 1) return true;
    } catch (error) {
      console.error('Error al liberar bloqueo global de cobros:', error.message);
    }
  }
  return false;
}

async function ejecutarCiclo() {
  if (enCiclo) return;
  enCiclo = true;
  const conexion = await db.getConnection();
  let adquirido = false;
  let destruida = false;

  try {
    adquirido = await adquirirBloqueo(conexion);
    if (!adquirido) return;

    await creacion.recuperarCreacionesInciertas();
    await cobros.finalizarTolerancias();
    await cobros.enviarAvisos();
    await cancelacion.reintentarCancelacionesPendientes();
    await cancelacion.finalizarCancelaciones();
    await cambioPlan.revertirCambiosVencidos();
  } catch (error) {
    console.error('Error en ciclo del worker de cobros:', error.message);
  } finally {
    if (adquirido) {
      const liberado = await liberarBloqueo(conexion);
      if (liberado) conexion.release();
      else {
        destruida = true;
        conexion.destroy();
      }
    } else if (!destruida) {
      conexion.release();
    }
    enCiclo = false;
  }
}

function startCobrosWorker() {
  if (process.env.COBROS_WORKER_ENABLED !== 'true') return null;
  ejecutarCiclo();
  temporizador = setInterval(ejecutarCiclo, INTERVALO_MS);
  if (temporizador && temporizador.unref) temporizador.unref();
  return temporizador;
}

module.exports = {
  startCobrosWorker,
  ejecutarCiclo,
};
