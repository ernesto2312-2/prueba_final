# Arquitectura de AgroAcopio

## Principio rector

El servidor es la autoridad. Las interfaces pueden validar formato para
mejorar la experiencia, pero **nunca** son la única barrera de una regla de
negocio: estados, pesos congelados, precios, FEFO, existencias y saldos se
validan en PocketBase mediante hooks y reglas de colección.

Las tres piezas no se comunican entre sí: ambas usan el SDK oficial de
PocketBase contra el mismo servidor.

```text
                ┌──────────────────────────┐
                │   PocketBase 0.41.1      │
                │  reglas + hooks + SQLite │
                └────────────┬─────────────┘
                             │ SDK oficial / SSE
              ┌──────────────┴──────────────┐
              │                             │
     ┌────────▼────────┐           ┌────────▼────────┐
     │ Panel web React │           │ App Flutter     │
     │ MVVM+Repository │           │ MVVM+Repository │
     └─────────────────┘           │ Drift (caché)   │
                                   └─────────────────┘
```

## Backend

- SQLite administrado por PocketBase, en `backend/pb_data/`.
- Colecciones, campos, relaciones e índices definidos en migraciones
  reproducibles (`backend/pb_migrations/`).
- Lógica del servidor en `backend/pb_hooks/`.
- Suscripciones en tiempo real soportadas por PocketBase (SSE).
- Operaciones críticas (despacho y pago) implementadas de forma atómica.
- Pruebas automatizadas y datos de prueba reproducibles en `backend/tests/`
  y `backend/scripts/`.

## Panel web (JavaScript, sin TypeScript)

Arquitectura **MVVM + Repository** organizada por funcionalidades:

| Capa | Ubicación | Responsabilidad |
| --- | --- | --- |
| View | `web/src/features/**`, `web/src/components/` | Páginas y componentes: presentan datos y capturan interacciones. |
| ViewModel | `web/src/hooks/` | Hooks de React: estado de interfaz, carga, errores, acciones. |
| Repository | `web/src/repositories/` | Único punto de acceso a PocketBase. |
| Data source | `web/src/services/` | Cliente PocketBase y suscripciones. |
| Models | `web/src/models/` | Estructuras y funciones de representación del dominio en el cliente. |

Las vistas no consultan PocketBase directamente ni contienen reglas críticas.
Las suscripciones se cancelan al desmontar la vista que las usa.

## Aplicación móvil (Flutter/Android)

Arquitectura **MVVM + Repository** con Riverpod y Drift:

| Capa | Responsabilidad |
| --- | --- |
| View | Pantallas y widgets Material 3. |
| ViewModel | Providers/notifiers de Riverpod. |
| Repository | Coordina fuente remota y local. |
| Remote data source | SDK oficial de PocketBase en Dart. |
| Local data source | Drift sobre SQLite. |
| Models | Modelos de dominio y conversión de datos. |

### Funcionamiento offline

Drift conserva el último dato conocido: productor, lotes, estados e
historial, cuenta y pagos, y precios vigentes. Sin conexión se muestran esos
datos con una advertencia visible de posible desactualización y se
deshabilitan las acciones que requieren servidor. **No** se implementa una
cola de escrituras pendientes: no entra en el alcance.

## Decisiones fijadas

- Sin autenticación, roles ni inicio de sesión (requisito del enunciado).
  El código de productor no es seguridad fuerte; ver README.
- JavaScript en el panel web, no TypeScript.
- Riverpod y Drift son obligatorios en móvil; no se sustituyen.
- Los códigos de productor y lote los genera el servidor y son inmutables.
- El peso neto, el valor de un lote, el vencimiento, las existencias y el
  saldo se calculan a partir de los registros, no se almacenan como cifras
  independientes.
- Toda transición de estado genera un evento inmutable en el servidor.
