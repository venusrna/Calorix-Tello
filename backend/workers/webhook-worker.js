const db = require('../db');
const processor = require('../utils/webhook-processor');
const entorno = require('../utils/entorno');

function enteroPositivo(valor, defecto) {
  const numero = Number(valor);
  return Number.isInteger(numero) && numero > 0 ? numero : defecto;
}

const INTERVALO_MS = enteroPositivo(process.env.WEBHOOK_WORKER_INTERVAL_MS, 15000);
const NOMBRE_GLOBAL = entorno.nombreBloqueo('webhook_worker');

let enCiclo = false;
let temporizador = null;

async function adquirirBloqueo(conexion, nombre, timeout) {
  const [filas] = await conexion.query('SELECT GET_LOCK(?, ?) AS adquirido', [nombre, timeout]);
  return Boolean(filas[0] && Number(filas[0].adquirido) === 1);
}

async function liberarBloqueo(conexion, nombre) {
  for (let intento = 0; intento < 2; intento += 1) {
    try {
      const [filas] = await conexion.query('SELECT RELEASE_LOCK(?) AS liberado', [nombre]);
      const valor = filas[0] ? filas[0].liberado : null;
      if (Number(valor) === 1) return true;
    } catch (error) {
      console.error('Error al liberar bloqueo global del worker:', error.message);
    }
  }
  return false;
}

async function ejecutarCiclo() {
  if (enCiclo) return;
  enCiclo = true;

  const conexion = await db.getConnection();
  let globalAdquirido = false;
  let conexionDestruida = false;

  try {
    globalAdquirido = await adquirirBloqueo(conexion, NOMBRE_GLOBAL, 0);
    if (!globalAdquirido) return;

    await processor.recuperarAbandonados(conexion);
    if (conexion.__calorixDestruida) {
      conexionDestruida = true;
      return;
    }

    const ids = await processor.seleccionarCandidatos(conexion);
    for (const eventoId of ids) {
      const reclamo = await processor.reclamarEvento(conexion, eventoId, 0);
      if (!reclamo.ok) {
        if (reclamo.lockAdquirido) {
          const liberado = await processor.liberarReclamo(conexion, reclamo);
          if (!liberado) {
            conexionDestruida = true;
            break;
          }
        }
        continue;
      }

      try {
        await processor.procesarEventoCapturado(conexion, reclamo.evento);
      } finally {
        const liberado = await processor.liberarReclamo(conexion, reclamo);
        if (!liberado) {
          conexionDestruida = true;
          break;
        }
      }
    }
  } catch (error) {
    console.error('Error en ciclo del worker de webhooks:', error.message);
  } finally {
    if (conexion.__calorixDestruida) conexionDestruida = true;
    if (!conexionDestruida) {
      if (globalAdquirido) {
        const liberado = await liberarBloqueo(conexion, NOMBRE_GLOBAL);
        if (!liberado) {
          console.error('No se pudo liberar el bloqueo global del worker; se descarta la conexión');
          conexion.destroy();
          conexionDestruida = true;
        }
      }
      if (!conexionDestruida) conexion.release();
    }
    enCiclo = false;
  }
}

function startWebhookWorker() {
  if (process.env.WEBHOOK_WORKER_ENABLED !== 'true') return null;
  ejecutarCiclo();
  temporizador = setInterval(ejecutarCiclo, INTERVALO_MS);
  if (temporizador && temporizador.unref) temporizador.unref();
  return temporizador;
}

module.exports = {
  startWebhookWorker,
  ejecutarCiclo,
};
