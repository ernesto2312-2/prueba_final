# Backend — PocketBase

Servidor central de AgroAcopio. Versión fijada: **PocketBase 0.41.1**.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `pb_hooks/` | Hooks y rutas: reglas, códigos, eventos, cálculos, transiciones, despachos y pagos. |
| `pb_hooks/lib/agro.js` | Funciones compartidas; se cargan con `require` dentro de cada handler. |
| `pb_migrations/` | Migraciones reproducibles de colecciones, índices y datos de prueba. |
| `pb_data/` | SQLite de PocketBase. Se versiona `data.db` con los datos de prueba; `auxiliary.db` (solo logs) se regenera al arrancar. |
| `tests/` | Pruebas automatizadas de reglas, FEFO, pagos y concurrencia. |
| `scripts/` | Puesta en marcha y pruebas. |

## Ejecución local

1. Descargar PocketBase 0.41.1 desde <https://pocketbase.io/docs/> y copiar
   el ejecutable como `backend/pocketbase.exe` (o `backend/pocketbase` en
   Unix). El binario está ignorado por Git: no se versiona.
2. Ejecutar desde la raíz del repositorio:

   - Windows: `backend\scripts\serve.cmd`
   - Unix: `sh backend/scripts/serve.sh`

El servidor escucha en `0.0.0.0:8090` (`http://127.0.0.1:8090` desde la misma
PC), de modo que el teléfono puede conectarse por la red local o por el
hotspot de Windows. El panel de administración está en
`http://127.0.0.1:8090/_/`. Esa cuenta es solo administrativa del
servidor y **no** es un sistema de autenticación de la aplicación
AgroAcopio, que no tiene usuarios ni inicio de sesión.

Las migraciones se aplican automáticamente al arrancar. Para aplicarlas sin
levantar el servidor:

```sh
pocketbase migrate up --dir=backend/pb_data --migrationsDir=backend/pb_migrations
```

## API de negocio

Operaciones estándar de PocketBase:

| Método | Ruta | Uso |
| --- | --- | --- |
| GET | `/api/collections/{coleccion}/records` | Listado (público) |
| GET | `/api/collections/{coleccion}/records/{id}` | Detalle |
| POST | `/api/collections/productores/records` | Registrar productor |
| POST | `/api/collections/productos/records` | Registrar producto |
| POST | `/api/collections/puntos_venta/records` | Registrar punto de venta |
| POST | `/api/collections/lotes/records` | Anunciar lote (nace `anunciado`) |
| PATCH | `/api/collections/{coleccion}/records/{id}` | Editar datos permitidos |

Rutas personalizadas (todas atómicas, crean eventos cuando corresponde):

| Método | Ruta | Cuerpo |
| --- | --- | --- |
| POST | `/api/agro/lotes/{id}/recepcion` | `{ peso_bruto, peso_recipiente, origen? }` |
| POST | `/api/agro/lotes/{id}/control` | `{ origen? }` |
| POST | `/api/agro/lotes/{id}/aceptar` | `{ calidad: "A"\|"B"\|"C", origen? }` |
| POST | `/api/agro/lotes/{id}/rechazar` | `{ motivo, origen? }` |
| POST | `/api/agro/lotes/{id}/cancelar` | `{ motivo?, origen? }` |
| POST | `/api/agro/despachos` | `{ lote, punto_venta, cantidad }` |
| POST | `/api/agro/pagos` | `{ productor, monto, referencia? }` |

Las respuestas de lotes incluyen los campos calculados `peso_neto`,
`factor_calidad`, `valor_lote`, `vencimiento`, `existencia` y `vencido`.
Las respuestas de productores incluyen `total_acreditado`, `total_pagado` y
`saldo_pendiente`; las de productos incluyen `existencia_total` y
`factores_calidad`.

## Pruebas

Con el servidor en marcha:

```sh
node --test backend/tests
```

Los scripts crean sus propios registros de prueba y no dependen del orden
de ejecución. La verificación de concurrencia y el resultado de la última
ejecución están documentados en `backend/tests/README.md` y
`backend/tests/evidencia.md`.
