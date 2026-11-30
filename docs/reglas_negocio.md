# Reglas de negocio (resumen inicial)

Resumen de los requisitos del plan. La implementación y validación definitiva
viven en el servidor; este documento es la referencia para las pruebas.

## Estados y transiciones

Los seis estados son `anunciado`, `recibido`, `en_control`, `aceptado`,
`rechazado` y `cancelado`. Solo se permiten:

| Desde | Hasta | Realizado por |
| --- | --- | --- |
| `anunciado` | `recibido` | Panel web |
| `recibido` | `en_control` | Panel web |
| `en_control` | `aceptado` | Panel web |
| `en_control` | `rechazado` | Panel web |
| `anunciado` | `cancelado` | App móvil o panel web |

Todo lote nace en `anunciado`, incluso si lo registra el personal. Los
estados finales no retroceden. Cada transición genera un evento de historial
creado por el servidor, no editable ni borrable desde la API.

## Recepción y pesaje

- Cantidad estimada > 0; fecha prevista no anterior a la actual.
- Hasta tres fotografías por anuncio.
- Al pasar a `recibido` se fijan peso bruto y peso recipiente;
  `peso_recipiente <= peso_bruto` y `peso_neto > 0`.

## Control y valoración

- El rechazo exige motivo y no genera crédito.
- La aceptación fija calidad A/B/C y congela el precio por kilo vigente.
- Factores: A = 100 %, B = 70 %, C = 40 %.
- `valor_lote = peso_neto × precio_congelado × factor_calidad`.
- Calidad y precio congelado no se modifican tras la aceptación.

## Inventario y despachos

- `vencimiento = fecha_recepcion + vida_util_dias`; existencias derivadas de
  peso neto menos despachos.
- Orden por vencimiento, el más próximo primero; se identifican lotes
  próximos a vencer.
- FEFO: no despachar un lote si otro del mismo producto con existencia tiene
  vencimiento anterior; no despachar lotes vencidos.
- Cantidad > 0 y <= existencia. Despachos inmutables y concurrentes seguros.

## Cuentas y pagos

- `saldo = valor de lotes aceptados - pagos`.
- Pago > 0 y <= saldo pendiente; pagos inmutables y concurrentes seguros.

## Códigos, datos y contacto

- Códigos de productor y lote generados por el servidor, únicos e
  inmutables; ninguna petición puede fijarlos ni cambiarlos.
- No se borran lotes, despachos, pagos ni eventos.
- No se elimina un productor, producto o punto de venta con registros
  asociados.
- Teléfono de productor: exactamente ocho dígitos y único.
