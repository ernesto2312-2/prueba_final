# Panel web — AgroAcopio

Panel administrativo del centro de acopio. React 19 con JavaScript y Vite,
sin TypeScript. Aplica **MVVM + Repository** y usa el SDK oficial de
PocketBase, React Router y Lucide.

## Ejecución

```sh
npm install
npm run dev
```

El panel queda en `http://127.0.0.1:5173` y consulta por defecto
`http://127.0.0.1:8090`. Para otro servidor, copiar `.env.example` a
`.env.local` y ajustar `VITE_PB_URL`.

Con la política restrictiva de PowerShell en Windows, invocar npm desde
`cmd` (por ejemplo, `cmd /c npm install`) o habilitar la ejecución de
scripts locales en la sesión.

Comprobaciones:

```sh
cmd /c npm run lint
cmd /c npm run build
cmd /c npm run preview
```

## Funcionalidades

| Ruta | Vista |
| --- | --- |
| `/` | Indicadores del centro, lotes por estado, existencias y próximos vencimientos. |
| `/productores` | Alta, búsqueda, detalle, lotes y saldo; borrado protegido por el servidor. |
| `/productos` | Catálogo, precio vigente, vida útil y existencia calculada. |
| `/puntos-venta` | Alta, historial de despachos y borrado protegido. |
| `/lotes` | Anuncio con hasta 3 fotos, filtros, detalle, historial y transiciones. |
| `/inventario` | Orden FEFO, situación de vencimiento y valor disponible. |
| `/despachos` | Registro de despachos; el servidor aplica FEFO y controla existencias. |
| `/pagos` | Cuentas por productor, pagos parciales y saldo pendiente. |
| `/historiales` | Eventos inmutables y auditoría de despachos y pagos. |

Las operaciones de recepción, control, aceptación, rechazo, cancelación,
despacho y pago se envían a rutas `/api/agro/...`; el servidor valida todas
las reglas. La interfaz solo anticipa errores de formato y muestra los
mensajes devueltos.

## Arquitectura

- `src/features/` — vistas por funcionalidad.
- `src/components/` — componentes visuales reutilizables (`Layout`, `Ui`,
  `Estado`).
- `src/hooks/` — ViewModels: `useCollection` carga, filtra y se suscribe a
  cambios en tiempo real; `useAction` controla operaciones y errores.
- `src/repositories/` — único punto de acceso a PocketBase, con una fachada
  por colección y las rutas de negocio.
- `src/services/` — cliente PocketBase compartido y llamadas a rutas
  personalizadas.
- `src/models/` — constantes, formato de moneda/fechas y cálculos de
  presentación.

Ninguna vista consulta PocketBase directamente ni decide reglas críticas.
Las suscripciones en tiempo real se cancelan al desmontar la vista.

## Versiones

Fijadas en `package.json` y `package-lock.json`:

| Paquete | Versión |
| --- | --- |
| React / React DOM | 19.3.1 |
| Vite / plugin-react | 8.4.0 / 6.3.0 |
| PocketBase JS SDK | 0.29.0 |
| React Router | 7.18.7 |
| Lucide React | 1.85.0 |
| oxlint | 1.96.0 |

No se actualizan dependencias de forma arbitraria durante el desarrollo.

## Seguridad

El alcance no incluye autenticación, cuentas, roles ni inicio de sesión. El
código de productor es un identificador, **no una credencial**. Ver la
limitación documentada en el `README.md` de la raíz.
