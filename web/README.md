# Panel web — AgroAcopio

React con JavaScript y Vite. Sin TypeScript.

## Ejecución

```sh
npm install
npm run dev
```

Para comprobar la compilación: `npm run build`.

En Windows con la política de PowerShell restrictiva, invocar npm desde
`cmd` (por ejemplo, `cmd /c npm install`) o habilitar la ejecución de
scripts locales en la sesión.

## Arquitectura

El objetivo es **MVVM + Repository**, por funcionalidades:

- `src/features/` — vistas por funcionalidad (dashboard, productores,
  productos, puntos de venta, lotes, inventario, despachos, pagos,
  historiales).
- `src/components/` — componentes visuales reutilizables.
- `src/hooks/` — ViewModels (hooks de React).
- `src/repositories/` — acceso a datos; ninguna vista consulta PocketBase
  directamente.
- `src/services/` — cliente PocketBase y suscripciones en tiempo real.
- `src/models/` — representación del dominio en el cliente.

En la ETAPA 1 solo está la infraestructura base: `src/app/App.jsx` y los
estilos globales. El SDK de PocketBase, el enrutado y las funcionalidades se
incorporan en la ETAPA 4.

## Backend

El panel apunta a `http://127.0.0.1:8090` cuando el backend esté en marcha
según `backend/README.md`.
