# Guía de demostración y lista de verificación

## Preparación (antes de la defensa)

1. Backend: `backend\scripts\serve.cmd` → `http://127.0.0.1:8090/_/`
   (la base `backend/pb_data/` ya trae los datos de prueba). Escucha en
   `0.0.0.0:8090` para que el teléfono pueda conectarse.
2. Panel: `cd web && npm run dev` → abrir la URL que muestra Vite.
3. App en el teléfono: activar el **hotspot de Windows** en la PC, conectar el
   teléfono a esa red y ejecutar `mobile\scripts\run_hotspot.cmd`. Con el
   hotspot la PC queda en `192.168.137.1`, una IP fija que no cambia al mover
   el equipo entre redes.
4. Tener abiertos dos navegadores (o dos ventanas) para mostrar el tiempo real.

## Guion sugerido (≈10 min)

| # | Qué mostrar | Qué demuestra |
| --- | --- | --- |
| 1 | Dashboard: lotes por estado, kilos por producto, próximos a vencer, deuda | Indicadores derivados del servidor |
| 2 | Registrar un productor; mostrar el código generado; probar teléfono repetido o de 7 dígitos | Código y validación en el servidor |
| 3 | En la app: identificarse con ese código | Sesión local sin autenticación fuerte |
| 4 | En la app: anunciar una entrega con 3 fotos | Código de lote generado por el servidor |
| 5 | En el panel (sin recargar): aparece el lote anunciado | Tiempo real (suscripciones) |
| 6 | Recibir y pesar (probar recipiente > bruto) → control → aceptar con calidad B | Transiciones y valores congelados |
| 7 | En la app: el lote cambia de estado solo; ver línea de tiempo, peso neto, valor | Tiempo real en móvil |
| 8 | Cambiar el precio del producto y mostrar que el lote aceptado no cambia | Precio congelado |
| 9 | Inventario ordenado por vencimiento; despachar el lote que vence después | Error de FEFO claro |
| 10 | Despachar más que la existencia / un lote vencido (LOTE-00012) | Reglas de inventario |
| 11 | Pagos parciales y un pago mayor al saldo | Saldo y sobrepago |
| 12 | Rechazar un lote (motivo obligatorio) y cancelar otro anuncio desde la app | Rechazo sin pago; cancelación solo en `anunciado` |
| 13 | App en modo avión: aviso de datos desactualizados, botones deshabilitados; reconectar | Consulta offline con Drift |
| 14 | Cambiar a modo oscuro en el panel y en la app; recargar y reabrir | Tema persistente en ambos clientes |
| 15 | Mencionar la limitación de seguridad (README) | Honestidad sobre el alcance |

Datos útiles de la base de prueba: PROD-00001 (Ana) y PROD-00002 (Beto) con
saldo pendiente; PROD-00005 (Elena) con saldo cero; un productor sin lotes;
LOTE-00010 y LOTE-00011 (mismo producto, distinto vencimiento); LOTE-00012
vencido.

## Verificación manual pendiente (no automatizable aquí)

- [ ] `flutter analyze --no-pub` y `flutter test --no-pub` sin errores en el
      equipo de entrega.
- [ ] `flutter build apk --debug` genera el APK (no se usa la variante release).
- [ ] La app corre en el teléfono por el hotspot de Windows y llega al servidor.
- [ ] Panel web: revisar a mano el diseño adaptable en móvil/tablet.
- [ ] Cambio de productor en la app no muestra datos del anterior.
- [ ] Tema claro/oscuro en el panel y en la app, recordado tras recargar o
      reabrir.
- [ ] Sin conexión: aviso visible y acciones de escritura deshabilitadas en
      ambos clientes.

## Comprobaciones del repositorio antes de entregar

- [ ] Existen `backend/`, `web/`, `mobile/` en la raíz.
- [ ] `backend/pb_data/` incluido con los datos de prueba (si se ejecutaron
      pruebas, restaurar: borrar `data.db` y `auxiliary.db` y reiniciar
      PocketBase para regenerarlos).
- [ ] No hay `.zip`, `.rar`, `node_modules/`, `build/`, `.dart_tool/`, `.idea/`
      ni `pocketbase.exe` en el repositorio (`git status` y `git ls-files`).
- [ ] `PLAN_DESARROLLO.md` copiado a la raíz (la estructura del plan lo exige).
- [ ] `git log --oneline` con commits pequeños y descriptivos.
