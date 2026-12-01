const path = require('path');
const mysql = require('mysql2');
const entorno = require('./utils/entorno');
require('dotenv').config({ path: path.join(__dirname, entorno.archivoEnv()) });

const dbUrl = process.env.MYSQL_URL || process.env.DATABASE_URL;
let urlConfig = null;
let urlRequiereSsl = false;

if (dbUrl) {
  try {
    const parsed = new URL(dbUrl);
    urlConfig = {
      host: parsed.hostname,
      port: parsed.port ? Number(parsed.port) : 3306,
      user: decodeURIComponent(parsed.username),
      password: decodeURIComponent(parsed.password),
      database: parsed.pathname.replace(/^\//, ''),
    };
    urlRequiereSsl = parsed.searchParams.get('ssl') === 'true';
  } catch (error) {
    console.error('MYSQL_URL/DATABASE_URL no es válida:', error.message);
  }
}

const config = urlConfig || {
  host: process.env.DB_HOST || process.env.MYSQLHOST || 'localhost',
  port: Number(process.env.DB_PORT || process.env.MYSQLPORT || 3306),
  user: process.env.DB_USER || process.env.MYSQLUSER,
  password: process.env.DB_PASSWORD ?? process.env.MYSQLPASSWORD,
  database: process.env.DB_NAME || process.env.MYSQLDATABASE,
};

if (urlRequiereSsl || process.env.DB_SSL === 'true') {
  config.ssl = { rejectUnauthorized: false };
}

const pool = mysql.createPool({
  ...config,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

module.exports = pool.promise();
