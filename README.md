# AgroAcopio

Plataforma para un centro de acopio agropecuario. Consta de tres piezas que
comparten un único servidor:

- `backend/`: PocketBase 0.41.1 + SQLite. Autoridad de las reglas de negocio.
- `web/`: panel React (JavaScript) para el personal del centro.
- `mobile/`: aplicación Flutter/Android para los productores.

Fuente de requisitos: `PLAN_DESARROLLO.md` (no se dispone del enunciado
original del profesor).

## Estado actual

Las siete etapas del plan están cubiertas en el código y la documentación:

- **Backend** (etapas 2-3): reglas de negocio, FEFO, pagos atómicos, datos de
  prueba y 10 pruebas de reglas.
- **Panel web** (etapa 4): todas las funcionalidades con suscripciones en
  tiempo real.
- **App móvil** (etapa 5): sesión por código, anuncios con fotografías,
  lotes, cuenta, precios, caché offline con Drift y tiempo real.
- **Integración** (etapa 6): `backend/tests/e2e.test.js` recorre el flujo
  completo contra la API y `backend/tests/realtime.test.js` comprueba las
  suscripciones SSE.
- **Entrega** (etapa 7): este README, `docs/guia_demostracion.md` y la
  generación del APK (ver más abajo).

Lo que **no** se ha podido comprobar de forma automática: la ejecución de la
app en un emulador/teléfono y la compilación del APK (requiere la plataforma
Android SDK 35, ver «Generar el APK»). Esos pasos están en la lista de
verificación manual de `docs/guia_demostracion.md`.

## Estructura

```text
.
├── backend/           # PocketBase: hooks, migraciones, datos, pruebas y scripts
├── web/               # Panel React + Vite + JavaScript
├── mobile/            # Aplicación Flutter/Android (proyecto creado por el usuario)
├── docs/              # Arquitectura, modelo de datos y reglas de negocio
├── PLAN_DESARROLLO.md
└── README.md
```

La responsabilidad de cada carpeta y las capas de cada cliente se explican
en `docs/arquitectura.md`.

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

No se actualizan dependencias de forma arbitraria durante el desarrollo.

## Puesta en marcha (base)

1. **Backend.** Colocar `pocketbase.exe` 0.41.1 en `backend/` y ejecutar
   `backend/scripts/serve.cmd` (o `serve.sh` en Unix). El servidor escucha en
   `0.0.0.0:8090`, accesible desde la red local. Ver `backend/README.md`.
   Superusuario admin@ejemplo.cu        contrasenia 1234567890
2. **Panel web.** `cd web`, `npm install`, `npm run dev`. Ver `web/README.md`.
3. **Aplicación móvil.** `cd mobile`, `flutter pub get`, `flutter run`. Por
   defecto apunta al servidor local desde el emulador de Android
   (`http://10.0.2.2:8090`).

   Para un teléfono físico sin depender de la red Wi-Fi, usar el hotspot de
   Windows: activarlo en *Configuración → Red e Internet → Hotspot móvil*,
   conectar el teléfono a esa red y ejecutar desde `mobile/`:

   ```bat
   scripts\run_hotspot.cmd
   ```

   Ese script detecta la IP de la PC y compila la app contra ella. Con el
   hotspot de Windows la IP suele ser fija (`192.168.137.1`), así que también
   se puede compilar una sola vez:

   ```sh
   flutter build apk --release --dart-define=PB_URL=http://192.168.137.1:8090
   ```

   Ver `mobile/README.md`.

El orden de arranque es backend → panel web → aplicación móvil.

## Limitación de seguridad

El enunciado prohíbe autenticación, cuentas, contraseñas, roles e inicio de
sesión. El código de productor es un identificador, **no una credencial**:
quien conozca la URL del servidor y el código de otro productor podría
consultar sus datos. Tampoco es posible distinguir de forma fiable si una
petición procede del panel o de la aplicación móvil. No se afirma por tanto
que exista aislamiento seguro entre productores. Incorporar autenticación y
roles exigiría cambiar el alcance acordado.

## Pruebas

Con PocketBase en marcha (`backend/scripts/serve.cmd`):

```sh
node --test backend/tests/*.test.js      # 19 pruebas: reglas, E2E y tiempo real
cd web && npm run lint && npm run build  # panel
cd mobile && flutter analyze && flutter test   # app (13 pruebas)
```

| Conjunto | Pruebas | Qué demuestra |
| --- | --- | --- |
| `backend/tests/backend.test.js` | 10 | Reglas del servidor, FEFO, vencidos, concurrencia de despachos y pagos |
| `backend/tests/e2e.test.js` | 8 | Registro de productor → anuncio con 3 fotos → cancelación → recepción/control/aceptación → FEFO → pagos parciales → rechazo |
| `backend/tests/realtime.test.js` | 1 | Un cambio llega por SSE a otro cliente (mismo mecanismo que usan web y móvil) |
| `mobile/test` | 13 | Modelos, caché Drift, sesión, aviso y bloqueo offline |

Evidencia en `backend/tests/evidencia.md`.

## Generar el APK

Requisitos: Flutter 3.47.2 y la plataforma `platforms;android-35` del Android
SDK (Android Studio → SDK Manager, o `sdkmanager "platforms;android-35"`).

```sh
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # solo si falta app_database.g.dart
flutter build apk --release --dart-define=PB_URL=http://IP_DEL_SERVIDOR:8090
```

El APK queda en `mobile/build/app/outputs/flutter-apk/app-release.apk`. Sin
un `keystore` propio, Flutter firma el release con la clave de depuración:
sirve para la defensa, no para publicar. El identificador de la aplicación es
`com.agroacopio.productor`.

## Defensa

Guion y lista de verificación: `docs/guia_demostracion.md`.
