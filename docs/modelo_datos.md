# Modelo de datos (mapa inicial)

Este documento fija el mapa de entidades derivado de `PLAN_DESARROLLO.md`.
La definición detallada de campos, tipos, relaciones, índices y restricciones
se formaliza en la **ETAPA 2**, antes de implementar las interfaces.

## Entidades

| Entidad | Papel |
| --- | --- |
| Productor | Productor agropecuario. Código generado por el servidor, único e inmutable. Teléfono único de 8 dígitos. |
| Producto | Producto acopiado. Precio vigente por kilo y vida útil en días. Factores de calidad A/B/C. |
| Punto de venta | Destino de los despachos. |
| Lote | Entregado por un productor para un producto. Código generado por el servidor, estado, pesos, calidad y precio congelados. |
| Evento de lote | Historial inmutable de cambios de estado del lote. |
| Fotografía | Imagen adjunta al anuncio de un lote (máximo tres). |
| Despacho | Salida de un lote hacia un punto de venta. Inmutable. |
| Pago | Abono a un productor. Inmutable. |

## Relaciones principales

```text
Productor 1 ──── N Lote N ──── 1 Producto
Lote       1 ──── N Evento
Lote       1 ──── N Fotografía
Lote       1 ──── N Despacho N ──── 1 Punto de venta
Productor  1 ──── N Pago
Lote       N ──── 1 Productor   (a través del lote, para cuentas y pagos)
```

## Valores derivados (no almacenados como dato independiente)

- `peso_neto = peso_bruto - peso_recipiente`
- `vencimiento = fecha_recepcion + vida_util_dias` del producto.
- `existencia_lote = peso_neto - suma(despatches del lote)`
- `existencia_producto = suma(existencias de sus lotes aceptados)`
- `valor_lote = peso_neto × precio_por_kg_congelado × factor_calidad`
- `saldo_productor = suma(valor de lotes aceptados) - suma(pagos)`

## Estados del lote

`anunciado` → `recibido` → `en_control` → `aceptado` o `rechazado`;
`anunciado` → `cancelado`. Los tres últimos son finales respecto al flujo.
Detalle de transiciones y reglas en `docs/reglas_negocio.md`.
