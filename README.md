# Calorix — Consultorio de Nutrición Integral

Aplicación dividida en **tres frontends independientes**, un **único backend** y una **única base de datos MySQL compartida**.

## Arquitectura

| Ruta pública | Proyecto | Rol autorizado | Contenido |
| --- | --- | --- | --- |
| `/consultorio` | `frontend/consultorio/nutriologa` | `nutriologa` | Principal, Pacientes, Finanzas, Mensajes, Nutritips, Información (editable) y Mi suscripción |
| `/paciente` | `frontend/consultorio/pacientes` | `paciente` | Resumen, Perfil, Mis evaluaciones, Mi plan, Mensajes, Nutritips e Información (solo lectura) |
| `/admin` | `frontend/administrador` | `admin` | Resumen, nutriólogas, cuentas y alta de pacientes |
| `/` | `src` (legacy) | cualquiera con sesión | Aplicación original, conservada por compatibilidad |

Cada frontend es un proyecto CRA autónomo con su propio `package.json`, `build/` y `homepage`. Comparten código común desde `frontend/shared` (componentes, `AuthGate`, `RoleGate`, config de API y estilos), compilado a `frontend/shared/dist` mediante `npm run build:shared`.

El backend Express (`backend/server.js`) sirve las tres aplicaciones con fallback SPA y expone `/api`. Todas las apps usan la misma API y la misma BD; no hay bases de datos por aplicación.

## Autenticación y autorización

- `POST /api/auth/setup`: configuración inicial solo para la cuenta nutrióloga (su estado depende de `needsSetup` por rol).
- `POST /api/auth/login`, `GET /api/auth/me`: devuelven token JWT con `usuario_id`, `correo` y `rol`.
- `RoleGate` en cada frontend bloquea la interfaz si el rol no corresponde.
- `requireRole` en el backend bloquea los módulos por rol:
  - `/api/admin*`: solo `admin`.
  - `/api/mi*`: solo `paciente`.
  - `/api/informacion`: lectura para `nutriologa`, `paciente` y `admin`; escritura solo `nutriologa`.
  - `/api/pacientes`, `/api/citas`, `/api/planes`, `/api/finanzas`, `/api/catalogos`, `/api/smae`: `nutriologa` o `admin`.
- Aislamiento de pacientes: `/api/mi` resuelve el `paciente_id` desde `req.user.usuario_id` (token), nunca desde parámetros del cliente. El paciente solo puede actualizar `nombre_completo`, `telefono`, `correo` y `estatura_cm`.
- Las contraseñas se almacenan con `scrypt` + salt; nunca en texto plano.

## API principal

- Públicas: `GET /api/auth/status`, `POST /api/auth/setup`, `POST /api/auth/login`.
- Admin: `GET /api/admin/status`, `/resumen`, `/usuarios`; `POST /nutriologas`, `/pacientes`, `/usuarios/:id/password`; `PUT /usuarios/:id`.
- Paciente: `GET /api/mi/perfil`, `/citas`, `/citas/historial`, `/plan`; `PUT /api/mi/perfil`.
- Compartido: `GET /api/informacion` (los tres roles) y `PUT /api/informacion` (solo `nutriologa`). Se persiste en `backend/data/informacion.json` (o en la ruta de `INFORMACION_FILE`); no modifica MySQL.
- Clínicas: módulos `pacientes`, `citas`, `planes`, `finanzas`, `catalogos`, `smae`. El módulo de nutrióloga antes llamado `Reportes` ahora es `Finanzas` y usa `/api/finanzas`.

## Scripts

| Comando | Uso |
| --- | --- |
| `npm install` | Dependencias raíz e instala las del backend (`postinstall`) |
| `npm run install:apps` | Instala backend y las tres apps, y compila `shared` |
| `npm run build:shared` | Regenera `frontend/shared/dist` |
| `npm run build:apps` | Compila `shared` y las tres apps |
| `npm run build:produccion` | Compila las tres apps y la app legacy raíz |
| `npm run verify:estructura` | Comprueba los builds y archivos críticos |
| `npm start` | Arranca el backend, que sirve la API y las tres apps |
| `npm test` | Tests de la app legacy raíz |

Para desarrollo de una app: `npm --prefix frontend/consultorio/nutriologa start` (o la ruta correspondiente).

## Configuración

Copia `backend/.env.example` a `backend/.env` y define `DB_*` o `MYSQL_URL`, `JWT_SECRET` (obligatorio en producción) y opcionalmente `CORS_ORIGIN`, `PORT` y `DB_SSL`. Para crear un administrador, usa `backend/scripts/create-admin.js` con `backend/scripts/.env.admin` basado en `.env.admin.example`.

## Separación TEST / PRODUCCIÓN

`MP_ENV` decide qué archivo carga dotenv: `production` → `backend/.env`, `test` → `backend/.env.test`. `backend/.env` se mantiene exclusivamente para producción; `backend/.env.test.example` es la plantilla TEST y no contiene secretos. Cada entorno debe ejecutarse en un proceso distinto, con `MP_ENV` definido antes del arranque y una sesión sin variables `MP_*` heredadas: dotenv no sobrescribe variables ya presentes.

El prefijo del Access Token no identifica el entorno en México: el token TEST también puede empezar con `APP_USR-`. La fuente de verdad es el selector **Test/Production** del panel de MP. Para verificarlo, comparar el `id` de `GET /users/me` con el **User ID** de la cuenta vendedora TEST y confirmar que los webhooks de pruebas llegan con `live_mode=false`.

La misma aplicación de MP permite URLs de webhook distintas para Test y Production. El secreto de firma se genera para la aplicación; si se necesita un secreto independiente, crear una segunda aplicación. Los eventos con `live_mode` distinto de `MP_ENV` se marcan como `live_mode_no_correspondiente` y no se procesan (`backend/utils/webhook-processor.js`). Los nombres de los `GET_LOCK` de workers y eventos incluyen el entorno para evitar contención entre procesos.

Para aislar completamente suscripciones, eventos, operaciones y workers se recomienda un schema o servicio MySQL distinto por entorno (`MYSQL_URL` propio). Si se comparte schema, la separación por usuario no basta: la tabla de webhooks es global.

En TEST, `POST /api/membresia/suscribir` valida el cuerpo de `/preapproval` antes de llamar a Mercado Pago; si un campo es inválido, hace rollback sin crear un intento ni dejar un slot ocupado. El `payer_email` TEST se toma de `MP_TEST_PAYER_EMAIL` en `backend/.env.test` (debe ser usuario comprador de prueba, distinto de `MP_TEST_SELLER_EMAIL`); en producción se mantiene el correo de `clinica_usuarios`, porque MP rechaza mezclar usuarios reales y de prueba, o usar el mismo usuario como pagador y cobrador. Los errores de Mercado Pago se conservan como resumen sanitizado en `membresia_creacion_intentos` (`mp_error_code`, `mp_error_message`), sin correos, URLs, identificadores ni credenciales.

La nutrióloga de prueba se crea con los endpoints existentes (`/api/auth/setup` y `POST /api/admin/nutriologas`) en el entorno TEST, sin tocar la membresía productiva.

### Inicio local del backend TEST

Producción escucha en `PORT=3001` (`backend/.env`). TEST usa `PORT=3002` (`backend/.env.test`). `backend/.env.test` debe contener todas las variables que usa el backend: `MP_ENV`, `PORT`, `DB_*`, `JWT_SECRET`, `MP_*` y los flags de workers. No definir `MYSQL_URL` en TEST: se usan `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD` y `DB_NAME=calorix_test`.

El backend TEST sirve el frontend de la nutrióloga desde `frontend/consultorio/nutriologa/build-test`; producción sigue sirviendo `frontend/consultorio/nutriologa/build`. Para regenerar solo la salida TEST:
```powershell
$env:BUILD_PATH='C:\Users\Arely\Documents\calorix_react\frontend\consultorio\nutriologa\build-test'
npm --prefix frontend/consultorio/nutriologa run build
Remove-Item Env:BUILD_PATH
```

El endpoint de webhook es `POST /api/webhooks` (`backend/server.js:42`). Su URL pública se construye como `https://<host-publico-test>/api/webhooks`; debe registrarse en el panel de MP Developers bajo la pestaña **Test** de la aplicación `Calorix_Suscripciones_TEST`. La URL de **Production** debe seguir apuntando al backend productivo. Los eventos utilizados por Calorix son `payment`, `subscription_preapproval` y `subscription_authorized_payment`; `subscription_preapproval_plan`, si el panel lo envía, se registra pero se descarta sin afectar los flujos implementados.

Para iniciar TEST en una sesión limpia, sin cargar `backend/.env`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-test.ps1
```

El script limpia variables heredadas, exige `MP_ENV=test` y `DB_NAME=calorix_test`, rechaza marcadores `MP_ACCESS_TOKEN`, `MP_COLLECTOR_ID`, `MP_WEBHOOK_SECRET` y `JWT_SECRET` sin sustituir, y compara `MP_ACCESS_TOKEN`, `MP_COLLECTOR_ID` y `JWT_SECRET` con `backend/.env` para impedir que se copie una credencial productiva. `MP_WEBHOOK_SECRET` solo se valida como presente/no marcador: la firma pertenece a la aplicación, no al entorno. No inicia túneles.

También puede hacerse manualmente en una sesión nueva:

```powershell
Remove-Item Env:MP_ACCESS_TOKEN,Env:MP_COLLECTOR_ID,Env:MP_WEBHOOK_SECRET,Env:MYSQL_URL,Env:PORT -ErrorAction SilentlyContinue
$env:MP_ENV = 'test'
npm run server
```

### Registro y login de la nutrióloga TEST

Con `calorix_test` vacía, `GET /api/auth/status` devuelve `needsSetup=true`. Entonces:

1. `POST /api/auth/setup` con `{ nombre_completo, correo, password }` crea la primera nutrióloga y devuelve `{ token, usuario }` (`backend/routes/auth.js:25-78`).
2. `POST /api/auth/login` con `{ correo, password }` devuelve el token (`backend/routes/auth.js:81-114`).
3. `GET /api/auth/me` valida el token (`backend/routes/auth.js:117-119`).

### Prueba manual del primer checkout TEST

1. No reintentar ni liberar una contratación en `enviado_incierto`: dejar que el worker agote sus verificaciones. Si pasa a `requiere_revision`, ejecutar `SELECT intento_id, external_reference, estatus, intentos_verificacion FROM calorix_test.membresia_creacion_intentos;` y buscar ese `external_reference` en el panel TEST. Solo con evidencia real: si la búsqueda paginada en la API TEST y el panel no muestran suscripción, resolver con `liberar` y evidencia `verificacion_api_sin_suscripcion`; no registrar `mp_support` salvo confirmación real de soporte. Si existe suscripción, resolver con `adoptar` y su `preapproval_id`. Toda resolución debe ejecutarse con `MP_ENV=test` y variables heredadas limpias, nunca desde producción.
2. Abrir `https://<host-test>/consultorio/membresia` e iniciar sesión con la nutrióloga TEST.
3. Elegir un plan. El backend valida monto, moneda, frecuencia, correo, `status=pending` y `back_url` antes de llamar a MP; si falla, responde 400 sin crear intento ni dejar slot.
4. Completar el checkout con una cuenta/tarjeta de prueba cuyo correo coincida con el `payer_email` enviado.
5. Volver en la misma pestaña. El retorno **no** activa la membresía: solo dispara `POST /api/membresia/sincronizar`; el alta depende del pago aprobado confirmado por webhook.
6. Comprobar en `calorix_test`: `membresia_webhook_eventos` con `live_mode=0`, sin duplicados; suscripción en `al_corriente`/`activo`, con `mp_preapproval_id`, `init_point`, `fecha_proximo_cobro` y `ultimo_pago_aprobado_id`; notificación `pago_confirmado`.
7. Verificar en la interfaz: “Membresía al corriente”, “Acceso completo”, “Próximo cobro” y “Acceso hasta”. Solo después de eso probar renovación, rechazo, tolerancia, suspensión, cambio de plan y cancelación.

## Despliegue

`railway.json` usa Nixpacks: `npm install && npm run install:apps && npm run build:produccion`, inicia con `npm start` y usa `/api` como healthcheck. No se despliega automáticamente; el despliegue requiere autorización explícita.

## Preparación para Railway

Arquitectura prevista: un servicio web (API + tres SPAs servidas por Express) y un servicio MySQL. El backend usa `MYSQL_URL`/`DATABASE_URL` y SSL (`?ssl=true` o `DB_SSL=true`). Railway inyecta `PORT`; no fijarlo en las variables. Para evitar workers duplicados se recomienda una sola réplica; de todos modos los workers usan `GET_LOCK` sobre MySQL.

Plantilla de variables: `backend/.env.railway.example`. Cargar en el panel de Railway los valores reales de `MYSQL_URL`, `JWT_SECRET`, `MP_ACCESS_TOKEN`, `MP_WEBHOOK_SECRET`, `MP_COLLECTOR_ID`, `MP_BACK_URL` y los flags de workers. No versionar secretos ni usar credenciales de producción para pruebas TEST.

### Inicialización de una base vacía

Ejecutar en este orden, solo con autorización explícita y sobre la base Railway:

1. `backend/schema/00_base_schema.sql` — esquema clínico base sin datos: 38 tablas, 42 claves foráneas, 4 vistas y 5 triggers. No incluye tablas `membresia_*`.
2. `backend/membresias_migration.sql` — 10 tablas de membresía.
3. `backend/migrations/002_webhook_retries_up.sql` — reintentos de webhooks.
4. `backend/migrations/003_etapa_c_up.sql` — idempotencia, suspensiones y pagos aprobados.
5. `backend/migrations/004_creacion_recuperacion_up.sql` — `membresia_creacion_intentos` y `fase_creacion`.
6. `node backend/scripts/seed-membresias.js` — planes Estándar, Crecimiento e Integral.

Al terminar deben existir 49 tablas. Las migraciones `003` y `004` no son idempotentes: aplicarlas una sola vez. No usar los volcados de `backend/backups/` como esquema de inicialización porque contienen datos de usuarios.

El esquema base fue verificado estáticamente contra el inventario `information_schema` de la BD local: nombres y cantidad de tablas, vistas, triggers y claves foráneas coinciden; no contiene `INSERT` de datos, `DEFINER`, valores `AUTO_INCREMENT` ni referencias a membresías. No se ejecutó contra la BD local ni contra una base remota.

Rutas públicas necesarias: `POST /api/webhooks` (notificaciones de MP), `GET /consultorio/membresia` (retorno del checkout) y `GET /api` (healthcheck). Registrar en MP Developers `https://<dominio-railway>/api/webhooks` con el mismo `MP_WEBHOOK_SECRET` y configurar `MP_BACK_URL=https://<dominio-railway>/consultorio/membresia`.

## Verificación

Tras un cambio, ejecutar:

```bash
npm run install:apps
npm run build:produccion
npm run verify:estructura
```

Comprobar en el servidor: `/api`, `/admin/`, `/consultorio/`, `/paciente/`, y rutas internas como `/paciente/plan` (fallback SPA). Las pruebas de autorización y aislamiento se realizan con una base de datos simulada en memoria; nunca contra la base de datos real.

La app raíz (`src/` y `build/`) se mantiene intacta como respaldo y compatibilidad; no se elimina ninguna funcionalidad existente.
