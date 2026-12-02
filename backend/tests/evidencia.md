# Evidencia de pruebas del backend

Ejecutado desde la raíz del repositorio con PocketBase 0.41.1 en
`http://127.0.0.1:8090` y datos de prueba cargados por las migraciones.

```text
▶ reglas del backend contra la API directa
  ✔ códigos generados y teléfono validado por el servidor (41.1344ms)
  ✔ el lote nace anunciado y no acepta datos cerrados del cliente (60.7142ms)
  ✔ no se pueden saltar estados (5.5265ms)
  ✔ transiciones, pesaje y eventos coherentes (52.9452ms)
  ✔ el precio congelado no cambia con el catálogo (33.0988ms)
  ✔ FEFO y lotes vencidos se rechazan en el servidor (93.8139ms)
  ✔ despachos parciales y concurrencia sin sobreconsumo (27.8622ms)
  ✔ pagos parciales, saldo cero, sobrepago y concurrencia (92.6477ms)
  ✔ historial y registros íntegros tras operaciones (44.7145ms)
✔ reglas del backend contra la API directa (480.7974ms)
ℹ tests 10
ℹ pass 10
ℹ fail 0
```

## Concurrencia

Despachos: existencia 58 kg, dos peticiones simultáneas de 30 kg cada una.
Resultado: una `200` y una `400` ("La cantidad supera la existencia
disponible del lote"); existencia final 28 kg.

Pagos: saldo 780, dos peticiones simultáneas de 400 cada una. Resultado: una
`200` y una `400` ("El monto supera el saldo pendiente del productor"); saldo
final 380 antes del pago final que lo deja en cero.

## Escenarios de datos de prueba verificados

- 4 productos (3, 5, 10 y 30 días), 6 productores (uno sin lotes) y 3 puntos
  de venta.
- 12 lotes: 1 anunciado, 1 recibido, 1 en control, 7 aceptados, 1 rechazado y
  1 cancelado; calidades A, B y C presentes.
- LOTE-00010 y LOTE-00011: mismo producto (Café) con vencimientos distintos;
  el despacho del segundo es rechazado por FEFO mientras el primero tenga
  existencia.
- LOTE-00012: aceptado ya vencido; su despacho es rechazado.
- Despachos parciales a dos puntos de venta distintos.
- Elena (PROD-00005) con saldo cero; Ana (PROD-00001) y Beto (PROD-00002) con
  saldo pendiente.
- 40 eventos coherentes con el estado actual de los 12 lotes.

## Integración y tiempo real (etapa 6)

Ejecutado con `node --test backend/tests/*.test.js` sobre una base recién
creada por las migraciones (Node 22, PocketBase 0.40.5 en Linux; el resto de
la evidencia de este archivo es de PocketBase 0.41.1 en Windows).

```text
✔ recorrido completo productor, panel, inventario y pagos (8 subpruebas)
✔ los cambios de un lote llegan por suscripción sin recargar
ℹ tests 19
ℹ pass 19
ℹ fail 0
```
