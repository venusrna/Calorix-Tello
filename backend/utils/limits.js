const rateLimit = require('express-rate-limit');

const QUINCE_MINUTOS = 15 * 60 * 1000;

const mensaje = { error: 'Demasiadas solicitudes. Intenta de nuevo más tarde.' };

const generalLimiter = rateLimit({
  windowMs: QUINCE_MINUTOS,
  limit: 300,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: mensaje,
});

const authLimiter = rateLimit({
  windowMs: QUINCE_MINUTOS,
  limit: 10,
  skipSuccessfulRequests: true,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'Demasiados intentos de acceso. Intenta de nuevo más tarde.' },
});

const setupLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: 5,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'Demasiados intentos de configuración. Intenta de nuevo más tarde.' },
});

module.exports = { generalLimiter, authLimiter, setupLimiter };
