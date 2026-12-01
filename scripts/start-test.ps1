$ErrorActionPreference = 'Stop'

$raiz = Split-Path -Parent $PSScriptRoot
$rutaTest = Join-Path $raiz 'backend\.env.test'
$rutaProduccion = Join-Path $raiz 'backend\.env'

function Obtener-Valor($archivo, $clave) {
  foreach ($linea in (Get-Content -LiteralPath $archivo)) {
    if ($linea -match "^\s*$clave\s*=\s*(.*)$") {
      return $Matches[1].Trim()
    }
  }
  return $null
}

if (-not (Test-Path -LiteralPath $rutaTest)) {
  throw 'No existe backend\.env.test'
}

if ((Obtener-Valor $rutaTest 'MP_ENV') -ne 'test') {
  throw 'backend\.env.test debe tener MP_ENV=test'
}

if ((Obtener-Valor $rutaTest 'DB_NAME') -ne 'calorix_test') {
  throw 'backend\.env.test debe apuntar a DB_NAME=calorix_test'
}

if (Obtener-Valor $rutaTest 'MYSQL_URL') {
  throw 'backend\.env.test no debe definir MYSQL_URL; usar DB_*'
}

$requeridos = @('MP_ACCESS_TOKEN', 'MP_COLLECTOR_ID', 'MP_WEBHOOK_SECRET', 'JWT_SECRET')
$secretos = @('MP_ACCESS_TOKEN', 'JWT_SECRET')
foreach ($clave in $requeridos) {
  $valorTest = Obtener-Valor $rutaTest $clave
  if (-not $valorTest -or $valorTest.StartsWith('<')) {
    throw "Sustituir el marcador de $clave en backend\.env.test antes de iniciar TEST"
  }
  if ($secretos -contains $clave) {
    $valorProduccion = Obtener-Valor $rutaProduccion $clave
    if ($valorProduccion -and $valorTest -eq $valorProduccion) {
      throw "$clave de TEST coincide con PRODUCCION; no se iniciara el backend"
    }
  }
}

$variables = @(
  'MYSQL_URL', 'DATABASE_URL', 'DB_HOST', 'DB_PORT', 'DB_USER', 'DB_PASSWORD', 'DB_NAME', 'DB_SSL',
  'JWT_SECRET', 'CORS_ORIGIN', 'PORT', 'INFORMACION_FILE',
  'MP_ACCESS_TOKEN', 'MP_API_BASE', 'MP_WEBHOOK_SECRET', 'MP_REQUEST_TIMEOUT_MS',
  'MP_CHECKOUT_EXPIRE_DAYS', 'MP_CHANGE_BUFFER_HOURS', 'MP_BACK_URL', 'MP_COLLECTOR_ID',
  'WEBHOOK_WORKER_ENABLED', 'WEBHOOK_WORKER_INTERVAL_MS', 'WEBHOOK_MAX_INTENTOS',
  'WEBHOOK_STALE_MINUTOS', 'WEBHOOK_BATCH_SIZE', 'WEBHOOK_RECOVERY_BATCH_SIZE',
  'COBROS_WORKER_ENABLED', 'COBROS_WORKER_INTERVAL_MS', 'COBROS_WORKER_BATCH_SIZE',
  'MP_TOLERANCIA_DIAS', 'COBROS_AVISO_RENOVACION_DIAS', 'COBROS_AVISO_TOLERANCIA_HORAS',
  'MP_CREACION_SEARCH_MAX_PAGES', 'MP_CREACION_MAX_VERIFICACIONES'
)
foreach ($variable in $variables) {
  Remove-Item -Path "Env:$variable" -ErrorAction SilentlyContinue
}

$env:MP_ENV = 'test'
Push-Location -LiteralPath $raiz
try {
  npm run server
}
finally {
  Pop-Location
}
