# Aplicación móvil — AgroAcopio

Flutter/Android para los productores del centro de acopio. La copia de este
repositorio es la fuente canónica del proyecto.

## Identificador

`applicationId` / `namespace`: `com.agroacopio.productor`
(`android/app/build.gradle.kts`).

## Requisitos

| Componente | Versión |
| --- | --- |
| Flutter | 3.47.2 (stable) |
| Dart | 3.13.2 |
| PocketBase Dart SDK | 0.26.0 |
| flutter_riverpod | 3.5.0 |
| drift / drift_flutter | 2.35.4 / 0.3.1 |
| intl | 0.20.3 |
| image_picker | 1.2.4 |
| connectivity_plus | 7.3.2 |

Las versiones están fijadas en `pubspec.yaml`; no se actualizan de forma
arbitraria.

## Ejecución

```sh
flutter pub get
flutter test
flutter run
```

La URL del servidor se configura en compilación. Por defecto apunta a
`http://10.0.2.2:8090`, que es el equipo anfitrión visto desde el emulador de
Android:

```sh
flutter run --dart-define=PB_URL=http://192.168.1.10:8090
```

Para un teléfono físico, la forma más estable es el hotspot de Windows: la PC
queda en la IP fija `192.168.137.1` y PocketBase escucha en `0.0.0.0:8090`.

```bat
# Conectar el teléfono a la red del hotspot de Windows y luego:
scripts\run_hotspot.cmd
```

`run_hotspot.cmd` usa la IP del hotspot (`192.168.137.1`) cuando está activo y,
si no, la IPv4 del adaptador Wi-Fi; comprueba que PocketBase responde y lanza
`flutter run` con el `--dart-define` correcto. Para compilar e instalar una APK
de depuración que apunte siempre al hotspot:

```sh
flutter build apk --debug --dart-define=PB_URL=http://192.168.137.1:8090
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

La APK de release no forma parte del flujo probado: exigiría un `keystore`
propio y no aporta nada a la entrega.

El manifiesto principal declara `INTERNET` y `usesCleartextTraffic="true"`
para permitir HTTP sin TLS contra el servidor local de desarrollo. En una
instalación real con HTTPS conviene retirar el tráfico en claro.

Si el equipo no puede autorizar contra `pub.dev`, se puede resolver desde la
caché local con `flutter pub get --offline` o usar un espejo:

```powershell
$env:PUB_HOSTED_URL="https://pub.flutter-io.cn"
flutter pub get
```

La base Drift se genera con:

```sh
dart run build_runner build
```

El archivo `lib/core/database/app_database.g.dart` se versiona para que el
proyecto compile sin ejecutar el generador.

## Arquitectura

**MVVM + Repository** con Riverpod y Drift:

```text
lib/
├── app/                     # MaterialApp, tema y raíz de sesión
├── core/
│   ├── config.dart          # PB_URL y datos de la app
│   ├── errores.dart         # Traducción de errores del SDK
│   ├── formato.dart         # Fechas, kilos y córdobas
│   ├── proveedores.dart     # Cliente PocketBase, DB y repositorio
│   └── database/            # Esquema Drift y código generado
├── models/domain.dart       # Productor, producto, lote, evento y pago
├── data/
│   ├── remote/              # SDK oficial de PocketBase
│   ├── local/               # Caché Drift
│   └── repositories/        # Coordinación remoto + local
├── features/
│   ├── sesion/              # Código de productor
│   ├── panel/               # Estado y acciones del panel
│   ├── shell/               # Navegación principal
│   ├── inicio/              # Resumen y últimos lotes
│   ├── lotes/               # Lista, detalle, anuncio y cancelación
│   ├── cuenta/              # Saldos y pagos
│   └── precios/             # Precios vigentes
└── widgets/                 # Avisos, chips y tarjetas compartidas
```

La vista no llama a PocketBase directamente: todo pasa por el repositorio,
que decide si responde con datos frescos o con la caché. El servidor sigue
siendo la autoridad de estados, pesos, precios, vencimientos y saldos.

## Pantallas

- **Sesión:** identificación con el código generado por el servidor
  (`PROD-00001`). No hay contraseña ni roles. La última sesión se recuerda en
  Drift y se intenta refrescar al abrir la app.
- **Inicio:** saludo, saldo pendiente, totales acreditado/pagado, lotes en
  proceso, aceptados, existencia y últimos tres lotes.
- **Mis lotes:** filtros por estado, código, producto, peso, fecha prevista,
  vencimiento y acceso al detalle. El botón **Anunciar lote** abre el
  formulario.
- **Anunciar lote:** producto, cantidad estimada, fecha prevista y hasta tres
  fotografías. El servidor genera el código y fuerza el estado `anunciado`;
  las validaciones locales solo evitan viajes innecesarios.
- **Detalle:** datos calculados, fotografías, historial de eventos y
  cancelación cuando el lote sigue en estado `anunciado`.
- **Mi cuenta:** saldo pendiente, acreditado, pagado, datos de contacto y
  pagos registrados.
- **Precios:** precio por kilogramo, vida útil y existencia total por
  producto.

## Tema claro y oscuro

La app usa Material 3 con una paleta generada a partir del verde del centro de
acopio. Por defecto sigue el tema del sistema, pero el menú de la barra
superior (y el de la pantalla de identificación) permite elegir **Según el
sistema**, **Claro** u **Oscuro**. La preferencia se guarda en la tabla
`metadatos_cache` de Drift con la clave `tema`, así que se conserva entre
reinicios sin añadir dependencias.

## Funcionamiento offline

Drift guarda el último dato conocido de:

- productor y sus saldos calculados;
- productos y precios vigentes;
- lotes y todos sus campos calculados;
- eventos de historial;
- pagos.

Al abrir la app o actualizar, el repositorio consulta primero el servidor y
renueva la caché. Las lecturas remotas tienen un tiempo de espera de 6 s. Si
la red o el servidor fallan, se muestra la caché con un aviso visible de
**“Mostrando datos guardados”**, la fecha de la última sincronización y el
error. En ese estado se deshabilitan las acciones que escriben en el servidor:
anunciar (incluido el botón flotante de la lista de lotes), cancelar y
reintentar escrituras. El aviso recuerda que las acciones de escritura están
bloqueadas.

No existe una cola de escrituras pendientes. Si el productor anuncia o
cancela sin conexión, la operación no se guarda para después: la interfaz
bloquea la acción y lo explica.

## Tiempo real

Con sesión activa, la app se suscribe con el SDK oficial a los cambios de
`lotes` filtrados por el productor. Cuando el panel recibe, controla, acepta,
rechaza o despacha un lote, la app refresca sus datos y la caché sin que el
productor tenga que recargar. Si la conexión SSE se interrumpe, las recargas
manuales y el aviso de conectividad siguen funcionando: el tiempo real mejora
la experiencia, pero no es necesario para operar.

## Endpoints utilizados

- `GET /api/collections/productores/records` con filtro por `codigo`.
- `GET /api/collections/productos/records`.
- `GET /api/collections/lotes/records` filtrado por productor.
- `POST /api/collections/lotes/records` para el anuncio (multipart con
  `fotos`).
- `POST /api/agro/lotes/{id}/cancelar`.
- `GET /api/collections/eventos_lote/records` filtrado por lote.
- `GET /api/collections/pagos/records` filtrado por productor.
- `GET /api/realtime` (SSE) con suscripción a `lotes` filtrada por productor.

Las fotografías se muestran con la URL de archivos del lote y miniaturas
`thumb`.

## Pruebas

```sh
flutter analyze
flutter test
```

Las pruebas cubren el parseo de los campos calculados, el mensaje de código
inexistente, la caída a caché del repositorio y los flujos de widgets: sesión,
apertura del panel, aviso offline, bloqueo del anuncio sin conexión y cambio
de tema con persistencia. Son 14 pruebas.

## Instalar en el teléfono

```sh
flutter build apk --debug --dart-define=PB_URL=http://192.168.137.1:8090
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Resultado: `build/app/outputs/flutter-apk/app-debug.apk`. Es la variante usada
para probar en el teléfono físico y en la defensa.

## Limitaciones conocidas

- El código de productor identifica, pero **no autentica**. Quien conozca la
  URL y un código ajeno puede consultar esos datos; es una limitación
  aceptada del enunciado.
- No hay aislamiento por roles ni distinción fiable entre panel y app.
- Sin cola de escrituras offline.
- La APK de desarrollo usa HTTP en claro contra el servidor local.
- `PLAN_DESARROLLO.md` se cita en la documentación, pero no está incluido en
  el repositorio.
