# AgroAcopio

Plataforma para un centro de acopio agropecuario. Consta de tres piezas que
comparten un único servidor:

- `backend/`: PocketBase 0.41.1 + SQLite. Autoridad de las reglas de negocio.
- `web/`: panel React (JavaScript) para el personal del centro.
- `mobile/`: aplicación Flutter/Android para los productores.

Fuente de requisitos: `PLAN_DESARROLLO.md` (no se dispone del enunciado
original del profesor).

## Estado actual

**ETAPA 4 — Panel web.** El panel React cubre dashboard, productores,
productos, puntos de venta, lotes con fotografías y transiciones,
inventario FEFO, despachos, pagos e historiales. Compila con Vite y usa
suscripciones en tiempo real con cancelación al desmontar. Las etapas 5 a 7
(aplicación Flutter, pruebas E2E y cierre documental) están pendientes. Por
instrucción del usuario se avanza entre etapas sin esperar autorización
intermedia.

## Estructura

```text
.
├── backend/           # PocketBase: hooks, migraciones, datos, pruebas y scripts
├── web/               # Panel React + Vite + JavaScript
├── mobile/            # Aplicación Flutter/Android (proyecto creado por el usuario)
├── docs/              # Arquitectura, modelo de datos y reglas de negocio
├── PLAN_DESARROLLO.md
└── README.md
```

La responsabilidad de cada carpeta y las capas de cada cliente se explican
en `docs/arquitectura.md`.

## Versiones utilizadas

| Componente | Versión |
| --- | --- |
| PocketBase | 0.41.1 |
| Git | 2.55.0.windows.3 |
| Node.js | 24.20.0 |
| npm | 11.19.0 |
| Flutter | 3.47.2 (stable) |
| Dart | 3.13.2 (stable) |
| React / React DOM | 19.3.1 |
| Vite / plugin-react | 8.4.0 / 6.3.0 |
| PocketBase JS SDK | 0.29.0 |
| React Router | 7.18.7 |
| Lucide React | 1.85.0 |
| oxlint | 1.96.0 |

No se actualizan dependencias de forma arbitraria durante el desarrollo.

## Puesta en marcha (base)

1. **Backend.** Colocar `pocketbase.exe` 0.41.1 en `backend/` y ejecutar
   `backend/scripts/serve.cmd` (o `serve.sh` en Unix). El servidor queda en
   `http://127.0.0.1:8090`. Ver `backend/README.md`.
2. **Panel web.** `cd web`, `npm install`, `npm run dev`. Ver `web/README.md`.
3. **Aplicación móvil.** Proyecto Flutter en `mobile/` (copia canónica del
   proyecto creado en `C:\Users\ernes\AndroidStudioProjects\agro_acopio`).
   Ver `mobile/README.md`.

El orden de arranque es backend → panel web → aplicación móvil.

## Limitación de seguridad

El enunciado prohíbe autenticación, cuentas, contraseñas, roles e inicio de
sesión. El código de productor es un identificador, **no una credencial**:
quien conozca la URL del servidor y el código de otro productor podría
consultar sus datos. Tampoco es posible distinguir de forma fiable si una
petición procede del panel o de la aplicación móvil. No se afirma por tanto
que exista aislamiento seguro entre productores. Incorporar autenticación y
roles exigiría cambiar el alcance acordado.

## Pruebas y avance

Cada etapa termina con pruebas y revisión de cambios. El backend se prueba
con `node --test backend/tests/backend.test.js` (10/10, incluida
concurrencia). El panel se comprueba con `cmd /c npm run lint` y
`cmd /c npm run build` desde `web/`. El avance entre etapas se realiza sin
pausas de autorización, según lo indicado por el usuario.
