# Pruebas del backend

## Ejecución

1. Arrancar PocketBase desde la raíz del repositorio:

   ```sh
   backend\scripts\serve.cmd
   ```

2. En otra terminal:

   ```sh
   node --test backend/tests/backend.test.js
   ```

También funciona con `PB_URL=http://host:puerto node --test backend/tests`.

## Qué cubren

- Salud del servidor y acceso directo a la API (sin interfaces).
- Generación de códigos en el servidor y validación de teléfono único de
  ocho dígitos.
- Rechazo de datos cerrados enviados por el cliente al anunciar un lote.
- Transiciones permitidas, rechazo de saltos de estado y motivo obligatorio.
- Eventos automáticos e inmutables, incluido `anunciado` al crear el lote.
- Congelación de calidad y precio frente a cambios del catálogo.
- FEFO, lotes vencidos y límite de existencia.
- Despacho parcial y dos despachos simultáneos que superan la existencia:
  solo uno se acepta.
- Pagos parciales, saldo cero, sobrepago y dos pagos simultáneos que superan
  el saldo: solo uno se acepta.
- Conservación de despachos y pagos (no se pueden borrar).

Los tests crean sus propios productores, productos y lotes, por lo que no
dependen del orden de ejecución. Para dejar `pb_data/` en su estado inicial,
basta con borrar `data.db` y `auxiliary.db` y volver a arrancar: las dos
migraciones (esquema y datos de prueba) se aplican de nuevo.

## Evidencia de concurrencia

Última ejecución verificada (`node --test backend/tests/backend.test.js`,
10/10 pruebas superadas) en `evidencia.md`. Las dos peticiones simultáneas
se lanzan con `Promise.all`; la aserción exige exactamente un `200` y un
`400`, y la existencia/saldo final demuestra que no hubo doble consumo.
