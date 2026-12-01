# Reglas de negocio (implementadas en el servidor)

PocketBase es la autoridad: las mismas reglas se aplican a peticiones
directas a la API, al panel web y a la aplicación móvil. La implementación
está en `backend/pb_hooks/` y el esquema en `backend/pb_migrations/`.

## Estados y transiciones

Los seis estados son `anunciado`, `recibido`, `en_control`, `aceptado`,
`rechazado` y `cancelado`. Solo se permiten:

| Desde | Hasta | Ruta | Quién la usa |
| --- | --- | --- | --- |
| — | `anunciado` | `POST /api/collections/lotes/records` | Panel / móvil |
| `anunciado` | `recibido` | `POST /api/agro/lotes/{id}/recepcion` | Panel |
| `recibido` | `en_control` | `POST /api/agro/lotes/{id}/control` | Panel |
| `en_control` | `aceptado` | `POST /api/agro/lotes/{id}/aceptar` | Panel |
| `en_control` | `rechazado` | `POST /api/agro/lotes/{id}/rechazar` | Panel |
| `anunciado` | `cancelado` | `POST /api/agro/lotes/{id}/cancelar` | Panel / móvil |

`anunciado`, `rechazado`, `cancelado` y `aceptado` son finales para efecto
de transiciones posteriores (los aceptados solo pueden despacharse). Cada
transición genera un evento en `eventos_lote` dentro de la misma transacción;
el evento incluye fecha, estado, detalle y origen (`panel`/`movil`, solo
informativo). Ninguna petición puede fijar el estado inicial ni saltar etapas.

## Recepción y pesaje

- `cantidad_estimada > 0`; `fecha_prevista >= hoy`.
- Hasta tres fotografías por anuncio (JPEG/PNG/WebP, 5 MB máximo cada una).
- Al recibir: `peso_bruto > 0`, `0 <= peso_recipiente <= peso_bruto`,
  `peso_neto > 0`; se fija `fecha_recepcion`.
- El hook de creación rechaza cualquier peso, calidad, precio o motivo
  enviado por el cliente: un lote siempre nace `anunciado`.

## Control y valoración

- Rechazo: motivo obligatorio; no genera crédito porque el lote no llega a
  `aceptado`.
- Aceptación: calidad A/B/C obligatoria; se copia
  `productos.precio_actual` a `lotes.precio_kg_congelado`.
- Factores: A = 1, B = 0.7, C = 0.4.
- `valor_lote = peso_neto × precio_congelado × factor_calidad`.
- Cambiar el precio del catálogo no altera el valor de lotes ya aceptados.

## Inventario y despachos

- `vencimiento = fecha_recepcion + productos.vida_util_dias`.
- `existencia_lote = peso_neto − SUM(despachos.cantidad)`, nunca negativa.
- FEFO: si otro lote del mismo producto tiene existencia y vencimiento
  anterior, se rechaza el despacho. Tampoco se despachan lotes vencidos.
- `POST /api/agro/despachos`: cantidad > 0, lote aceptado, punto de venta
  existente. Todo se valida dentro de `$app.runInTransaction`.
- Los despachos son inmutables; se registran en más de un punto de venta.

## Cuentas y pagos

- `total_acreditado = SUM(valor_lote de lotes aceptados)`.
- `total_pagado = SUM(pagos.monto)`; `saldo = acreditado − pagado`.
- `POST /api/agro/pagos`: monto > 0 y `<= saldo`; se recalcula dentro de la
  transacción para evitar sobrepagos simultáneos. Los pagos son inmutables.

## Códigos, datos y contacto

- `PROD-#####` y `LOTE-#####` los genera el servidor mediante
  `generarCodigo()`; son únicos, inmutables y una petición que intente
  fijarlos es sobrescrita o rechazada.
- Teléfono de productor: exactamente ocho dígitos y único.
- No se borran lotes, despachos, pagos ni eventos (hook + regla de API).
- No se elimina un productor, producto o punto de venta con registros
  asociados.

## Tiempo real

Las colecciones tienen reglas de listado y visualización públicas, por lo
que PocketBase emite eventos de suscripción. Los clientes se suscriben a
`lotes`, `eventos_lote`, `despachos`, `pagos`, `productores` y `productos`
y cancelan la suscripción al desmontar la vista.

## Limitación de seguridad

No hay autenticación, cuentas, contraseñas ni roles. El código de productor
es un identificador, no una credencial: cualquier persona con acceso a la
URL y al código puede consultar los datos asociados. El campo `origen` de
los eventos es informativo y no distingue de forma segura entre panel y
móvil. Esto se documenta también en el README raíz.
