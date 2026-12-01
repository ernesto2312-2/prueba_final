# Modelo de datos

Esquema definitivo implementado en
`backend/pb_migrations/1764580000_initial_schema.js`. PocketBase administra
SQLite en `backend/pb_data/`. Se usan colecciones `base` (sin autenticación,
según el enunciado).

## Decisiones generales

- Los códigos (`productores.codigo`, `lotes.codigo`) los asigna el servidor
  con formato `PROD-00001` / `LOTE-00001` y son únicos e inmutables.
- Las reglas de API son `""` (lectura y escritura pública) solo donde el
  servidor valida la operación. `eventos_lote`, `despachos` y `pagos` tienen
  `createRule`, `updateRule` y `deleteRule` en `null`: solo el servidor puede
  crearlos. Los `lotes` no se pueden actualizar ni borrar por API; sus
  transiciones pasan por rutas propias.
- Las relaciones usan `cascadeDelete: false` para impedir borrados en
  cascada no controlados. Los hooks bloquean además el borrado con registros
  asociados.
- No se almacenan `peso_neto`, `valor_lote`, `vencimiento`, existencias ni
  saldos: se calculan en el servidor y se exponen como campos temporales
  mediante `onRecordEnrich` (también en tiempo real).
- Todas las colecciones incluyen los campos de sistema `created` y
  `updated` (tipo `autodate`) para trazabilidad; se exponen en la API y no
  forman parte de las reglas de negocio.

## Colecciones

### `productores`

| Campo | Tipo | Restricción | Justificación |
| --- | --- | --- | --- |
| `codigo` | text | required, max 32, índice único | Identificador del productor en la app móvil. |
| `nombre` | text | required, max 120 | Información básica. |
| `telefono` | text | required, max 8, índice único | El hook exige exactamente 8 dígitos. |
| `direccion` | text | opcional, max 240 | Datos de contacto. |

Campos calculados en la respuesta: `total_acreditado`, `total_pagado`,
`saldo_pendiente`.

### `productos`

| Campo | Tipo | Restricción | Justificación |
| --- | --- | --- | --- |
| `nombre` | text | required, max 120, índice único | Catálogo. |
| `precio_actual` | number | required, min 0 | Precio vigente; se copia al lote al aceptar. |
| `vida_util_dias` | number | required, min 1 | Base del vencimiento FEFO. |

Los factores A=1, B=0.7, C=0.4 son constantes globales; no se duplican por
producto. Campo calculado: `existencia_total`, `factores_calidad`.

### `puntos_venta`

| Campo | Tipo | Restricción |
| --- | --- | --- |
| `nombre` | text | required, max 120, indexado |
| `direccion` | text | opcional, max 240 |

### `lotes`

| Campo | Tipo | Restricción | Justificación |
| --- | --- | --- | --- |
| `codigo` | text | required, max 32, índice único | Generado por el servidor. |
| `productor` | relation → `productores` | required, 1, sin cascada | Dueño del lote. |
| `producto` | relation → `productos` | required, 1, sin cascada | Precio y vida útil. |
| `estado` | select | required, 6 valores | `anunciado`, `recibido`, `en_control`, `aceptado`, `rechazado`, `cancelado`. |
| `cantidad_estimada` | number | required, min 0 (hook exige > 0) | Anuncio del productor. |
| `fecha_prevista` | date | required (hook exige ≥ hoy) | Anuncio. |
| `peso_bruto` | number | opcional | Se fija al recibir. |
| `peso_recipiente` | number | opcional | Se fija al recibir. |
| `fecha_recepcion` | date | opcional | Base del vencimiento. |
| `calidad` | select A/B/C | opcional | Se congela al aceptar. |
| `precio_kg_congelado` | number | opcional | Se congela al aceptar. |
| `motivo_rechazo` | text | opcional, max 500 | Obligatorio en la lógica de rechazo. |
| `fotos` | file | max 3, 5 MB, imágenes | Fotografías del anuncio. |

Índices: `codigo` (único), `estado`, `producto`, `productor`,
`fecha_recepcion` (base para orden FEFO).

Campos calculados: `peso_neto`, `factor_calidad`, `valor_lote`,
`vencimiento`, `existencia`, `vencido`.

### `eventos_lote`

| Campo | Tipo | Restricción |
| --- | --- | --- |
| `lote` | relation → `lotes` | required, 1, sin cascada |
| `estado` | select (6 valores) | required |
| `fecha` | date | required |
| `detalle` | text | opcional, max 500 |
| `origen` | text | opcional, max 20 (`panel`/`movil`, no usado como seguridad) |

Índices: `lote`, `fecha`. Historial inmutable: API bloqueada y hooks que
rechazan update/delete.

### `despachos`

| Campo | Tipo | Restricción |
| --- | --- | --- |
| `lote` | relation → `lotes` | required, 1, sin cascada |
| `punto_venta` | relation → `puntos_venta` | required, 1, sin cascada |
| `cantidad` | number | required, min 0 (ruta exige > 0) |
| `fecha` | date | required |

Índices: `lote`, `punto_venta`. Inmutable y de creación exclusiva por la
ruta `/api/agro/despachos`.

### `pagos`

| Campo | Tipo | Restricción |
| --- | --- | --- |
| `productor` | relation → `productores` | required, 1, sin cascada |
| `monto` | number | required, min 0 (ruta exige > 0) |
| `fecha` | date | required |
| `referencia` | text | opcional, max 120 |

Índice: `productor`. Inmutable y de creación exclusiva por la ruta
`/api/agro/pagos`.

## Cálculos derivados (fórmulas del servidor)

- `peso_neto = peso_bruto - peso_recipiente`
- `vencimiento = fecha_recepcion + vida_util_dias` del producto
- `existencia_lote = peso_neto - SUM(despachos.cantidad)`
- `valor_lote = peso_neto × precio_kg_congelado × factor_calidad`
- `saldo = SUM(valor_lote de aceptados) - SUM(pagos.monto)`

## Suscripciones en tiempo real

PocketBase publica cambios de las colecciones `lotes`, `eventos_lote`,
`despachos`, `pagos`, `productos` y `productores` porque sus reglas de
listado y visualización son públicas. Los clientes usan el SDK oficial para
suscribirse y cancelan la suscripción al desmontar la vista.
