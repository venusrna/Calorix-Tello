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

## Despliegue

`railway.json` usa Nixpacks: `npm install && npm run install:apps && npm run build:produccion`, inicia con `npm start` y usa `/api` como healthcheck. No se despliega automáticamente; el despliegue requiere autorización explícita.

## Verificación

Tras un cambio, ejecutar:

```bash
npm run install:apps
npm run build:produccion
npm run verify:estructura
```

Comprobar en el servidor: `/api`, `/admin/`, `/consultorio/`, `/paciente/`, y rutas internas como `/paciente/plan` (fallback SPA). Las pruebas de autorización y aislamiento se realizan con una base de datos simulada en memoria; nunca contra la base de datos real.

La app raíz (`src/` y `build/`) se mantiene intacta como respaldo y compatibilidad; no se elimina ninguna funcionalidad existente.
