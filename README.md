# AgroAcopio

Plataforma para un centro de acopio agropecuario. Tres piezas comparten un
único servidor:

- `backend/`: PocketBase 0.41.1 + SQLite. Autoridad de las reglas de negocio.
- `web/`: panel React (JavaScript) para el personal del centro.
- `mobile/`: aplicación Flutter/Android para los productores.

No hay autenticación: el código de productor identifica, pero no es una
credencial. Ver «Limitación de seguridad» al final. El plan técnico está en
`PLAN_DESARROLLO.md`; el enunciado original del profesor no se incluye.

## Estado actual

Las siete etapas de `PLAN_DESARROLLO.md` están cubiertas y el flujo completo
se probó con el teléfono físico conectado por el hotspot de Windows:

- **Backend**: reglas de negocio, FEFO, pagos atómicos, datos de prueba y 10
  pruebas de reglas.
- **Panel web**: todas las vistas, suscripciones en tiempo real, tema claro y
  oscuro y bloqueo de escrituras sin conexión.
- **App móvil**: sesión por código, anuncios con fotografías, lotes, cuenta,
  precios, caché offline con Drift, tiempo real, tema claro/oscuro y acciones
  de escritura deshabilitadas sin conexión.
- **Integración**: `backend/tests/e2e.test.js` recorre el flujo completo
  contra la API y `backend/tests/realtime.test.js` comprueba SSE.
- **Entrega**: este README y `docs/guia_demostracion.md`. La APK de depuración
  se genera localmente siguiendo «Instalar en el teléfono».

## Estructura

```text
.
├── backend/           # PocketBase: hooks, migraciones, datos, pruebas y scripts
├── web/               # Panel React + Vite + JavaScript
├── mobile/            # Aplicación Flutter/Android
├── docs/              # Arquitectura, modelo de datos y reglas de negocio
├── PLAN_DESARROLLO.md
└── README.md
```

La responsabilidad de cada carpeta y las capas de cada cliente se explican en
`docs/arquitectura.md`.

## Versiones utilizadas

| Componente | Versión |
| --- | --- |
| PocketBase | 0.41.1 |
| Git | 2.55.0.windows.3 |
| Node.js | 24.20.0 |
| npm | 11.19.0 |
| Flutter | 3.47.2 (stable) |
| Dart | 3.13.2 (stable) |
| React / React DOM | 19.3.1 |
| Vite / plugin-react | 8.4.0 / 6.3.0 |
| PocketBase JS SDK | 0.29.0 |
| PocketBase Dart SDK | 0.26.0 |
| Riverpod / flutter_riverpod | 3.5.0 |
| Drift / drift_flutter | 2.35.4 / 0.3.1 |
| React Router | 7.18.7 |
| Lucide React | 1.85.0 |
| oxlint | 1.96.0 |

No se actualizan dependencias de forma arbitraria durante el desarrollo. El
tema móvil se guarda en la tabla de metadatos que ya existía en Drift, sin
añadir dependencias.

## Puesta en marcha

El orden de arranque es backend → panel web → aplicación móvil.

1. **Backend.** Colocar `pocketbase.exe` 0.41.1 en `backend/` y ejecutar
   `backend/scripts/serve.cmd` (o `serve.sh` en Unix). Escucha en
   `0.0.0.0:8090`, accesible desde la red local. La base `pb_data` ya trae los
   datos de prueba. Ver `backend/README.md`.
   Panel de administración: `http://127.0.0.1:8090/_/` con
   `admin@ejemplo.cu` / `1234567890`.
2. **Panel web.** Desde `web/`, `npm install` y `npm run dev`. En PowerShell
   conviene invocar npm con `cmd /c` si la política de ejecución lo bloquea.
   Ver `web/README.md`.
3. **Aplicación móvil.** Desde `mobile/`, `flutter pub get` y `flutter run`.
   Por defecto apunta a `http://10.0.2.2:8090` (el equipo anfitrión visto desde
   un emulador).

### Teléfono físico con el hotspot de Windows

El hotspot deja la PC en una IP fija, `192.168.137.1`, y PocketBase ya escucha
en `0.0.0.0:8090`. Para el teléfono:

1. Activar el hotspot en *Configuración → Red e Internet → Hotspot móvil*.
2. Conectar el teléfono a esa red (SSID del equipo).
3. Desde `mobile/` ejecutar:

   ```bat
   scripts\run_hotspot.cmd
   ```

   El script detecta la IP del hotspot (o la IPv4 del Wi-Fi si no está activo),
   comprueba que PocketBase responde y lanza `flutter run` con el
   `--dart-define` correcto.

Para compilar e instalar sin dejar `flutter run` en primer plano:

```sh
flutter build apk --debug --dart-define=PB_URL=http://192.168.137.1:8090
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

La APK de depuración es la que se usa en las pruebas y en la defensa. No se
genera una APK de release: requeriría un `keystore` propio y no aporta nada al
alcance de la entrega.

Si `pub.dev` no responde, se puede usar la caché local (`flutter pub get
--offline`) o el espejo:

```powershell
$env:PUB_HOSTED_URL="https://pub.flutter-io.cn"
flutter pub get
```

## Modo claro y modo oscuro

Ambos clientes respetan el tema del sistema por defecto y permiten cambiarlo.

- **Panel web:** botón en la cabecera (sol/luna). La elección se guarda en
  `localStorage` (`agroacopio-tema`) y un script en `web/index.html` la aplica
  antes de pintar para evitar el destello claro. Los colores viven en variables
  CSS dentro de `web/src/styles/global.css`.
- **App móvil:** menú de tema en la barra superior del panel y en la pantalla
  de identificación. Ofrece *Según el sistema*, *Claro* y *Oscuro*; la
  preferencia se guarda en la caché Drift (`metadatos_cache`, clave `tema`) y
  se restaura al abrir la app.

## Funcionamiento sin conexión

El servidor es siempre la autoridad. La caché local solo evita quedarse sin
datos:

- La app guarda en Drift el último productor, productos, lotes, eventos y pagos
  recibidos. Si el servidor no responde, muestra esos datos con el aviso
  **«Mostrando datos guardados»**, la fecha de la última sincronización y el
  error. Las lecturas remotas usan un tiempo de espera de 6 s para caer rápido
  a la caché.
- El panel web conserva en pantalla los datos ya cargados y comprueba la salud
  de PocketBase al abrir y cada 30 s. Sin conexión muestra un aviso global y
  deshabilita los formularios, botones y enlaces que escriben datos.
- No hay cola de escrituras. Anunciar, cancelar, recibir, controlar, aceptar,
  rechazar, despachar y pagar se bloquean sin conexión; cuando el servidor
  vuelve, las acciones se habilitan de nuevo.

## Pruebas

Con PocketBase en marcha (`backend/scripts/serve.cmd`):

```sh
node --test backend/tests/*.test.js           # 19 pruebas: reglas, E2E y SSE
cd web && cmd /c "npm run lint" && cmd /c "npm run build"
cd mobile && flutter analyze --no-pub && flutter test
```

| Conjunto | Pruebas | Qué demuestra |
| --- | --- | --- |
| `backend/tests/backend.test.js` | 10 | Reglas del servidor, FEFO, vencidos, concurrencia de despachos y pagos |
| `backend/tests/e2e.test.js` | 8 | Productor → anuncio con 3 fotos → cancelación → recepción/control/aceptación → FEFO → pagos parciales → rechazo |
| `backend/tests/realtime.test.js` | 1 | Un cambio llega por SSE a otro cliente |
| `mobile/test` | 14 | Modelos, caché Drift, sesión, aviso y bloqueo offline, selector de tema |

Evidencia en `backend/tests/evidencia.md`.

## Instalar en el teléfono

Requisitos: Flutter 3.47.2, Android SDK con la plataforma usada por el
proyecto y `adb` con el teléfono autorizado.

```sh
cd mobile
flutter build apk --debug --dart-define=PB_URL=http://192.168.137.1:8090
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

El identificador de la aplicación es `com.agroacopio.productor`. El manifiesto
declara `INTERNET` y `usesCleartextTraffic="true"` para el HTTP del servidor
local de desarrollo.

## Limitación de seguridad

El enunciado prohíbe autenticación, cuentas, contraseñas, roles e inicio de
sesión. El código de productor es un identificador, **no una credencial**:
quien conozca la URL del servidor y el código de otro productor podría
consultar sus datos. Tampoco es posible distinguir de forma fiable si una
petición procede del panel o de la aplicación móvil. No se afirma por tanto
que exista aislamiento seguro entre productores. Incorporar autenticación y
roles exigiría cambiar el alcance acordado.

## Defensa

Guion y lista de verificación: `docs/guia_demostracion.md`.
