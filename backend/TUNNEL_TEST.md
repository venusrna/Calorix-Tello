# Túnel y webhook TEST de Mercado Pago

## Estado real

- Backend TEST local: `http://localhost:3002` (`MP_ENV=test`, `DB_NAME=calorix_test`).
- Túnel HTTPS TEST activo: `https://present-foto-reel-innovation.trycloudflare.com` (cloudflared apuntando a `localhost:3002`).
- `MP_BACK_URL` en `backend/.env.test`: `https://present-foto-reel-innovation.trycloudflare.com/consultorio/membresia`
- **URL del webhook que debe estar registrada en la pestaña TEST de la aplicación de MP:**
  `https://present-foto-reel-innovation.trycloudflare.com/api/webhooks`
- Producción escucha en `3001` y usa `backend/.env`. Su túnel anterior
  (`https://marijuana-processors-efficiently-suggesting.trycloudflare.com`) dejó de registrar conexiones el
  `2026-11-29T06:52:14Z` (`Unauthorized: Tunnel not found`) y ya no resuelve DNS. **No usarlo para TEST ni para reprocesar.**

## Verificación del endpoint

```text
GET http://localhost:3002/api                                   -> 200
GET https://present-foto-reel-innovation.trycloudflare.com/api  -> 200
POST /api/webhooks sin firma                                    -> 401 (ruta protegida)
```

La firma y el procesamiento se validan con las pruebas unitarias:

```powershell
& node --test (Get-ChildItem backend\tests -Filter *.test.js | ForEach-Object { $_.FullName })
```

## Configuración pendiente en el panel de Mercado Pago

Requiere intervención humana (no se puede hacer con el Access Token del backend):

1. Entrar a **Tus integraciones** → aplicación `Calorix_Suscripciones_TEST`.
2. En el selector **Test/Production**, elegir **Test**.
3. Ir a **Webhooks** → **Configurar notificaciones**.
4. URL: `https://present-foto-reel-innovation.trycloudflare.com/api/webhooks`
5. Eventos: `payment`, `subscription_preapproval`, `subscription_authorized_payment`.
6. Guardar **solo en la pestaña Test**. La configuración de **Production** no se toca.
7. En **Webhooks → Panel de notificaciones**, verificar que los envíos recientes devuelvan HTTP 200.

## Arranque del backend TEST

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-test.ps1
```

El script exige `MP_ENV=test`, `DB_NAME=calorix_test` y rechaza credenciales TEST iguales a producción. Las credenciales TEST actuales pertenecen a la aplicación original `Calorix_Suscripciones` y, por instrucción del usuario, el mismo token y collector figuran en `backend/.env` (que no se modifica); por eso ese guard rechaza el arranque. Para iniciar TEST sin desactivar la protección ni tocar `.env`:

```powershell
Remove-Item Env:MP_ACCESS_TOKEN,Env:MP_COLLECTOR_ID,Env:MP_WEBHOOK_SECRET,Env:MYSQL_URL,Env:PORT -ErrorAction SilentlyContinue
$env:MP_ENV = 'test'
node backend/server.js
```


## Seguridad

- No versionar `backend/.env` ni `backend/.env.test`; ambos están cubiertos por `.gitignore`.
- No pegar tokens, collector IDs ni secretos en el repositorio ni en el chat.
- El Access Token y el Collector ID de TEST deben pertenecer a la cuenta vendedora TEST (verificable con `GET /users/me`).
- Este túnel es *quick tunnel*: el hostname cambia si el proceso se reinicia. Tras un reinicio hay que actualizar `MP_BACK_URL` y la URL del webhook del panel TEST.
