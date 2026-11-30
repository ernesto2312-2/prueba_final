# Backend — PocketBase

Servidor central de AgroAcopio. Versión fijada: **PocketBase 0.41.1**.

## Estructura

| Ruta | Contenido |
| --- | --- |
| `pb_hooks/` | Hooks de JavaScript: reglas de negocio, códigos, eventos, cálculos. |
| `pb_migrations/` | Migraciones reproducibles de colecciones e índices. |
| `pb_data/` | SQLite y datos de prueba. Se versiona (requisito del enunciado). |
| `tests/` | Pruebas de validaciones, transiciones, FEFO, pagos y concurrencia. |
| `scripts/` | Puesta en marcha y carga reproducible de datos de prueba. |

## Ejecución local

1. Descargar PocketBase 0.41.1 desde <https://pocketbase.io/docs/> y copiar
   el ejecutable como `backend/pocketbase.exe` (o `backend/pocketbase` en
   Unix). El binario está ignorado por Git: no se versiona.
2. Ejecutar desde la raíz del repositorio:

   - Windows: `backend\scripts\serve.cmd`
   - Unix: `sh backend/scripts/serve.sh`

El servidor escucha en `http://127.0.0.1:8090`. El panel de administración
está en `http://127.0.0.1:8090/_/`. En la primera ejecución se crea allí la
cuenta de administrador local del propio PocketBase; esa cuenta es solo para
administrar el servidor y **no** es un sistema de autenticación de la
aplicación AgroAcopio, que no tiene usuarios ni inicio de sesión.

## Estado de la implementación

En la ETAPA 1 solo se prepara la ejecución local. Las colecciones, hooks,
migraciones y datos de prueba se incorporan en las etapas 2 y 3.
