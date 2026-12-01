# Evidencia de pruebas del backend

Ejecutado desde la raíz del repositorio con PocketBase 0.41.1 en
`http://127.0.0.1:8090` y datos de prueba cargados por las migraciones.

```text
▶ reglas del backend contra la API directa
  ✔ códigos generados y teléfono validado por el servidor (69.0893ms)
  ✔ el lote nace anunciado y no acepta datos cerrados del cliente (272.2397ms)
  ✔ no se pueden saltar estados (14.9437ms)
  ✔ transiciones, pesaje y eventos coherentes (125.4066ms)
  ✔ el precio congelado no cambia con el catálogo (21.7403ms)
  ✔ FEFO y lotes vencidos se rechazan en el servidor (92.2099ms)
  ✔ despachos parciales y concurrencia sin sobreconsumo (45.1545ms)
  ✔ pagos parciales, saldo cero, sobrepago y concurrencia (89.9561ms)
  ✔ historial y registros íntegros tras operaciones (27.1566ms)
✔ reglas del backend contra la API directa (846.139ms)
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
