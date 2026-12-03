# PLAN_DESARROLLO.md

# AgroAcopio --- Plan de desarrollo para OpenCode

**Proyecto:** AgroAcopio\
**Asignaturas:** Programación para Dispositivos Móviles y Programación
Web\
**Carrera:** Ingeniería Informática, 3.er año\
**Fecha de entrega indicada en el enunciado:** 2 de diciembre de 2026\
**Objetivo:** construir una solución funcional formada por un backend
PocketBase, un panel web React y una aplicación Android Flutter.

------------------------------------------------------------------------

## 1. Propósito de este documento

Este documento establece el plan técnico y funcional que OpenCode debe
seguir para construir AgroAcopio. El enunciado de la prueba final es la
fuente principal de requisitos. Este plan organiza esos requisitos, fija
las decisiones técnicas acordadas y define etapas, restricciones y
criterios de aceptación.

OpenCode actuará como constructor del proyecto. Debe implementar el
sistema por etapas, ejecutar las pruebas correspondientes y presentar un
informe verificable al terminar cada etapa. No debe intentar desarrollar
todo el sistema de una sola vez.

### 1.1. Reglas de trabajo obligatorias para OpenCode

1.  Antes de modificar archivos, inspeccionar el repositorio y
    documentar su estado.
2.  No eliminar ni sobrescribir archivos existentes sin comprender su
    propósito.
3.  Trabajar únicamente en la etapa autorizada. No avanzar
    automáticamente a la siguiente.
4.  Al terminar una etapa, ejecutar las pruebas, revisar los cambios y
    entregar un resumen.
5.  No afirmar que algo funciona si no se ha ejecutado una prueba que lo
    demuestre.
6.  No dejar funcionalidades simuladas, botones sin acción, datos falsos
    en producción ni bloques TODO que sustituyan requisitos.
7.  Mantener el código modular y separar responsabilidades.
8.  No duplicar reglas de negocio críticas en las interfaces. El
    servidor es la autoridad final.
9.  Mantener actualizado el README y la documentación técnica cuando
    corresponda.
10. Si un requisito resulta ambiguo o técnicamente incompatible con la
    versión elegida, detenerse, explicar el problema y proponer una
    solución antes de cambiar el alcance.
11. Registrar el avance mediante commits Git pequeños y descriptivos. No
    crear commits que incluyan secretos, dependencias o archivos de
    compilación.
12. No cambiar tecnologías o decisiones arquitectónicas sin
    autorización.

------------------------------------------------------------------------

## 2. Descripción general del sistema

AgroAcopio es una plataforma para gestionar un centro de acopio
agropecuario. Los productores anuncian sus entregas desde una aplicación
Android. El personal del centro administra productores, productos,
lotes, pesajes, controles de calidad, inventario, despachos, pagos e
historiales desde un panel web.

Las tres piezas comparten la información a través de un servidor
central:

1.  **Backend:** PocketBase.
2.  **Panel web:** React.
3.  **Aplicación móvil:** Flutter para Android.

Las aplicaciones no se comunican directamente entre sí. Ambas utilizan
el SDK oficial de PocketBase correspondiente a su plataforma.

### 2.1. Restricción de autenticación

El enunciado establece expresamente que no habrá autenticación, cuentas,
contraseñas, roles ni inicio de sesión.

-   El panel web se considera utilizado por personal del centro.
-   El productor se identifica en la aplicación móvil mediante su código
    de productor.
-   La aplicación móvil debe conservar ese código localmente para no
    solicitarlo en cada apertura.

Esta decisión implica una limitación de seguridad importante: el código
de productor no constituye autenticación fuerte. Cualquier persona que
conozca la dirección del servidor y el código de otro productor podría
consultar sus datos. Además, sin autenticación, el servidor no puede
distinguir de forma fiable las operaciones realizadas desde el panel y
desde la aplicación móvil. Esta limitación debe documentarse en el
README; no se debe afirmar que el sistema ofrece aislamiento seguro
entre productores.

------------------------------------------------------------------------

## 3. Decisiones tecnológicas y arquitectónicas

Las versiones exactas deben seleccionarse al iniciar el proyecto,
utilizando versiones estables y compatibles. OpenCode debe registrar las
versiones efectivamente utilizadas y no actualizar dependencias
arbitrariamente durante el desarrollo.

### 3.1. Backend

-   PocketBase como servidor central.
-   SQLite administrado por PocketBase.
-   SDK oficial de PocketBase en las aplicaciones cliente.
-   Hooks, validaciones y lógica del servidor para proteger las reglas
    del negocio.
-   Suscripciones en tiempo real para reflejar cambios en las
    interfaces.
-   Operaciones críticas protegidas mediante transacciones o mecanismos
    atómicos equivalentes compatibles con la versión elegida.

El servidor debe ser la autoridad para validar cambios de estado,
despachos, pagos, códigos y valores congelados. Las interfaces nunca
deben ser la única barrera que impida una operación inválida.

### 3.2. Aplicación web

-   React con JavaScript.
-   Vite como herramienta de desarrollo y construcción.
-   React Router para navegación.
-   SDK oficial de PocketBase para JavaScript.
-   Lucide para iconografía, si resulta necesario.
-   Diseño moderno, profesional, adaptable y coherente con la identidad
    visual de AgroAcopio.

No utilizar TypeScript en el panel web: la decisión acordada es
JavaScript.

#### Arquitectura web

Aplicar principios de **MVVM + Repository**, organizados por
funcionalidades:

-   **View:** páginas y componentes React. Presentan datos y capturan
    interacciones.
-   **ViewModel:** hooks y lógica de presentación. Gestionan el estado
    de la interfaz, coordinan acciones y exponen datos a las vistas.
-   **Repository:** abstrae el acceso a datos y evita que las vistas
    consulten PocketBase directamente.
-   **Data Source:** cliente PocketBase y suscripciones en tiempo real.
-   **Models:** estructuras y funciones de representación/validación de
    datos del dominio en el cliente.

La arquitectura debe ser real, no una simple distribución de carpetas.
Los componentes visuales no deben contener consultas directas a
PocketBase ni reglas críticas del negocio.

### 3.3. Aplicación móvil

-   Flutter y Dart.
-   SDK oficial de PocketBase para Dart.
-   Riverpod para gestión del estado y coordinación de la lógica de
    presentación.
-   Drift como capa de persistencia local basada en SQLite.
-   Repository Pattern para abstraer las fuentes de datos.
-   Material 3, con una interfaz moderna y adaptable a teléfonos
    Android.

#### Arquitectura móvil

Aplicar **MVVM + Repository**, con separación por funcionalidades:

-   **View:** pantallas y widgets Flutter.
-   **ViewModel:** lógica de presentación y estado, implementados
    mediante providers/notifiers de Riverpod.
-   **Repository:** coordina la obtención y persistencia de datos.
-   **Remote Data Source:** comunicación con PocketBase mediante el SDK
    oficial.
-   **Local Data Source:** acceso a SQLite mediante Drift.
-   **Models:** modelos de dominio y conversión de datos.

Riverpod y Drift son decisiones obligatorias para la aplicación móvil.
No sustituirlos por Provider, sqflite, Hive ni otra solución sin
autorización.

#### Funcionamiento offline

Drift almacenará los últimos datos conocidos necesarios para consultar:

-   Código e información básica del productor.
-   Lotes del productor.
-   Estados e historial de los lotes.
-   Información de su cuenta y pagos.
-   Precios vigentes de los productos.

La aplicación debe mostrar claramente cuándo está sin conexión y
advertir que los datos mostrados pueden estar desactualizados. Las
operaciones que requieren el servidor deben deshabilitarse sin conexión.
No se deben simular como completadas ni guardar operaciones pendientes
para sincronizarlas después, salvo autorización expresa: el enunciado
solo exige consulta offline y deshabilitar acciones que requieren
servidor.

### 3.4. Identidad visual

Utilizar una identidad visual moderna, profesional y relacionada con el
sector agropecuario.

Dirección visual propuesta:

-   Verde agrícola como color principal.
-   Tonos naturales y fondos claros.
-   Amarillo o ámbar para advertencias y elementos destacados.
-   Tipografía legible.
-   Iconografía consistente.
-   Estados visuales claros para lotes, inventario, vencimientos,
    conexión y pagos.

El panel web debe priorizar tablas, filtros, indicadores y formularios.
La aplicación móvil debe priorizar tarjetas, lectura rápida y facilidad
de uso.

No sacrificar claridad ni accesibilidad por decoración. Mantener
consistencia visual entre ambas aplicaciones.

------------------------------------------------------------------------

## 4. Estructura general del repositorio

El repositorio final debe tener tres carpetas principales:

``` text
AgroAcopio/
├── backend/
│   ├── pb_hooks/
│   ├── pb_migrations/
│   ├── pb_data/
│   ├── tests/
│   ├── scripts/
│   └── README.md
├── web/
│   ├── src/
│   │   ├── app/
│   │   ├── components/
│   │   ├── features/
│   │   ├── hooks/
│   │   ├── repositories/
│   │   ├── services/
│   │   ├── models/
│   │   └── styles/
│   ├── public/
│   ├── .gitignore
│   └── package.json
├── mobile/
│   ├── lib/
│   │   ├── app/
│   │   ├── core/
│   │   ├── features/
│   │   └── main.dart
│   ├── test/
│   ├── android/
│   ├── .gitignore
│   └── pubspec.yaml
├── docs/
│   ├── arquitectura.md
│   ├── modelo_datos.md
│   └── reglas_negocio.md
├── PLAN_DESARROLLO.md
├── README.md
└── .gitignore
```

La estructura interna puede ajustarse cuando exista una razón técnica,
pero deben conservarse las tres carpetas principales y la separación de
responsabilidades.

### 4.1. Organización por funcionalidades

Como mínimo, organizar las funcionalidades relacionadas con:

-   Dashboard.
-   Productores.
-   Productos.
-   Puntos de venta.
-   Lotes.
-   Inventario.
-   Despachos.
-   Pagos y cuentas.
-   Historiales.

No crear capas o abstracciones innecesarias. La modularidad debe
facilitar mantenimiento, pruebas y comprensión.

------------------------------------------------------------------------

## 5. Modelo funcional y reglas del negocio

Esta sección resume requisitos obligatorios del enunciado. Las reglas
deben implementarse y validarse principalmente en el backend.

### 5.1. Entidades principales

El diseño definitivo de colecciones y relaciones debe documentarse antes
de implementar las interfaces. Como mínimo, el sistema debe representar:

-   Productores.
-   Productos.
-   Puntos de venta.
-   Lotes.
-   Eventos o historial de estados.
-   Despachos.
-   Pagos.
-   Fotografías asociadas a anuncios de lotes.

OpenCode debe definir los campos, tipos, relaciones, índices y
restricciones de cada colección en `docs/modelo_datos.md`, justificando
las decisiones.

### 5.2. Estados de los lotes

Los seis estados son:

-   `anunciado`
-   `recibido`
-   `en_control`
-   `aceptado`
-   `rechazado`
-   `cancelado`

Aunque el enunciado habla de etapas y salidas, deben implementarse los
seis valores.

Transiciones permitidas, y ninguna otra:

  Estado inicial   Estado final   Quién lo realiza
  ---------------- -------------- ------------------------------
  `anunciado`      `recibido`     Panel web
  `recibido`       `en_control`   Panel web
  `en_control`     `aceptado`     Panel web
  `en_control`     `rechazado`    Panel web
  `anunciado`      `cancelado`    Aplicación móvil o panel web

Los estados `aceptado`, `rechazado` y `cancelado` son finales respecto
al flujo de estados. Un lote aceptado sigue participando en el
inventario hasta agotar sus existencias o llegar a su vencimiento.

Cada cambio debe generar un evento de historial con fecha y datos
pertinentes. Los eventos deben ser creados por la lógica del servidor y
no deben poder modificarse ni borrarse mediante la API.

### 5.3. Anuncio y recepción

-   Todo lote nace en `anunciado`.
-   La cantidad estimada debe ser mayor que cero.
-   La fecha prevista no puede ser anterior a la fecha actual.
-   El productor puede adjuntar hasta tres fotografías.
-   El servidor genera el código del lote.
-   El personal también puede registrar una entrega sin anuncio previo;
    el flujo debe respetar que todo lote nace en `anunciado`.
-   Al pasar a `recibido`, se fijan el peso bruto y el peso del
    recipiente.
-   El peso del recipiente no puede superar el peso bruto.
-   El peso neto debe ser mayor que cero.

El peso neto se calcula:

`peso_neto = peso_bruto - peso_recipiente`

No almacenar el peso neto como dato independiente si puede derivarse de
los pesos originales.

### 5.4. Control de calidad y valoración

-   Un lote en `recibido` puede pasar a `en_control`.
-   Desde `en_control`, el personal puede aceptarlo o rechazarlo.
-   Un rechazo requiere motivo y no genera pago.
-   Al aceptar, se asigna calidad A, B o C y se congela el precio por
    kilo vigente.
-   Los factores de calidad son:
    -   A: 100 %.
    -   B: 70 %.
    -   C: 40 %.

Cálculo del valor:

`valor_lote = peso_neto × precio_por_kg × factor_calidad`

El valor debe calcularse, no almacenarse como una cifra independiente
susceptible de quedar desactualizada. El precio copiado al lote y la
calidad asignada no pueden modificarse después de la aceptación.

### 5.5. Vencimiento e inventario

-   El vencimiento se calcula sumando la vida útil del producto, en
    días, a la fecha de recepción.
-   La existencia de un lote se calcula restando los despachos a su peso
    neto.
-   La existencia de un producto es la suma de las existencias de sus
    lotes aceptados.
-   No guardar existencias agregadas como dato independiente si pueden
    derivarse de los registros.
-   El inventario debe mostrar producto, lote, existencia, fecha de
    recepción y vencimiento.
-   Ordenar los lotes por vencimiento, del más próximo al más lejano.
-   Identificar lotes próximos a vencer.

**Regla FIFO por vencimiento (FEFO):** no permitir despachar un lote si
existe otro lote del mismo producto con existencia y vencimiento
anterior. No permitir despachar lotes vencidos. La validación debe
ocurrir en el servidor y considerar operaciones simultáneas.

El enunciado exige primero el lote que vence antes; por tanto, no
sustituir esta regla por simplemente despachar el lote que llegó
primero.

### 5.6. Despachos

-   Cada despacho identifica el punto de venta, el lote y la cantidad.
-   La cantidad debe ser mayor que cero.
-   No se puede despachar más de la existencia disponible.
-   No se puede despachar un lote vencido.
-   Debe cumplirse la regla FEFO.
-   Debe conservarse el historial de despachos.
-   Los despachos no se editan ni se borran.
-   Si dos despachos simultáneos intentan consumir más existencia de la
    disponible, solo debe aceptarse la operación que cabe.

### 5.7. Cuentas y pagos

-   El saldo de un productor se calcula como el valor de sus lotes
    aceptados menos sus pagos.
-   Un pago debe ser mayor que cero.
-   Un pago nunca puede superar el saldo pendiente.
-   Si dos pagos simultáneos juntos superarían el saldo, solo debe
    aceptarse el que corresponda.
-   Los pagos no se editan ni se borran.
-   Mostrar total acreditado, total pagado y saldo pendiente.
-   Conservar el historial de pagos.

### 5.8. Códigos y datos inmutables

-   El código del productor lo genera el servidor y es único.
-   El código del lote lo genera el servidor y es único.
-   Ninguna petición puede establecer o cambiar esos códigos.
-   Los pesos se fijan al pasar a `recibido`.
-   Calidad y precio por kilo se fijan al pasar a `aceptado`.
-   Los lotes, despachos, pagos y eventos no se borran.
-   No se puede borrar un productor, producto o punto de venta que tenga
    registros asociados.

### 5.9. Datos de contacto

El teléfono del productor debe ser único y tener exactamente ocho
dígitos.

------------------------------------------------------------------------

## 6. Funcionalidades del panel web

El panel web es para el personal del centro y debe ofrecer:

### 6.1. Dashboard

Mostrar una visión general con:

-   Cantidad de lotes por estado.
-   Kilos disponibles por producto.
-   Lotes próximos a vencer.
-   Deuda total con productores.

Los indicadores deben derivarse de los datos reales del servidor.

### 6.2. Productores

-   Registrar productores.
-   Generar y mostrar su código.
-   Consultar información.
-   Buscar por código o nombre.
-   Consultar historial de lotes y cuenta.
-   Validar teléfono único de ocho dígitos.
-   Impedir eliminaciones cuando existan registros asociados.

### 6.3. Productos

-   Crear y consultar productos.
-   Mantener precio vigente por kilo.
-   Mantener vida útil en días.
-   Mostrar los factores de calidad correspondientes.
-   Impedir eliminaciones cuando existan registros asociados.

### 6.4. Puntos de venta

-   Registrar y consultar puntos de venta.
-   Consultar historial de despachos.
-   Impedir eliminaciones cuando existan registros asociados.

### 6.5. Lotes

-   Registrar lotes que llegan sin anuncio previo.
-   Consultar lotes anunciados desde la aplicación móvil.
-   Listar y filtrar por estado, producto y productor.
-   Buscar por código o nombre.
-   Registrar recepción y pesaje.
-   Iniciar control de calidad.
-   Aceptar con calidad A, B o C.
-   Rechazar con motivo obligatorio.
-   Consultar fotografías e historial.
-   Mostrar datos calculados.

### 6.6. Inventario y despachos

-   Consultar existencias por producto y lote.
-   Ordenar por vencimiento.
-   Identificar lotes próximos a vencer.
-   Registrar despachos a puntos de venta.
-   Seleccionar lotes respetando FEFO.
-   Mostrar errores claros si la operación incumple reglas.

### 6.7. Pagos y cuentas

-   Consultar total acreditado, total pagado y saldo.
-   Registrar pagos parciales.
-   Mostrar historial de pagos.
-   Impedir pagos superiores al saldo pendiente.

### 6.8. Tiempo real

Cuando otra persona cambie información desde otro navegador o desde la
aplicación móvil, el panel debe reflejar el cambio sin recargar la
página. Utilizar las suscripciones de PocketBase y gestionar
correctamente su alta y cancelación.

------------------------------------------------------------------------

## 7. Funcionalidades de la aplicación móvil

La aplicación Android es para productores.

### 7.1. Identificación

-   Solicitar el código de productor.
-   Validar el código contra el servidor cuando exista conexión.
-   Guardarlo localmente.
-   Recuperarlo al abrir la aplicación.
-   Permitir cambiar de productor de forma explícita, limpiando o
    separando correctamente los datos locales para evitar mostrar
    información del productor anterior.

La identificación por código no debe presentarse como un mecanismo de
seguridad fuerte.

### 7.2. Anunciar entregas

Permitir indicar:

-   Producto.
-   Cantidad estimada en kilos.
-   Fecha prevista de llegada.
-   Hasta tres fotografías opcionales.

El servidor debe generar y devolver el código del lote. La interfaz debe
mostrar una confirmación solo cuando el servidor haya confirmado el
registro.

### 7.3. Consultar lotes

-   Mostrar únicamente los lotes asociados al código de productor
    introducido.
-   Filtrar por estado.
-   Consultar detalle.
-   Mostrar línea de tiempo de eventos.
-   Mostrar peso neto, calidad, precio por kilo y valor una vez
    disponibles.
-   Mostrar motivo cuando el lote haya sido rechazado.
-   Mostrar claramente los estados `anunciado`, `recibido`,
    `en_control`, `aceptado`, `rechazado` y `cancelado`.

### 7.4. Cancelar anuncios

-   Permitir cancelar únicamente lotes en `anunciado`.
-   Solicitar confirmación.
-   Validar la operación en el servidor.
-   Informar si el lote ya no puede cancelarse.

### 7.5. Cuenta y precios

-   Mostrar total acreditado.
-   Mostrar total pagado.
-   Mostrar saldo pendiente.
-   Mostrar historial de pagos recibidos.
-   Mostrar precios vigentes por producto.
-   Mostrar factores de calidad A, B y C.

### 7.6. Tiempo real

El productor debe ver los cambios de estado de sus lotes sin refrescar
manualmente. Utilizar suscripciones de PocketBase cuando exista
conexión. Cancelar suscripciones cuando ya no sean necesarias.

### 7.7. Consulta offline

-   Almacenar en Drift los últimos datos conocidos.
-   Permitir abrir la aplicación sin conexión.
-   Mostrar código, lotes y cuenta con el último dato conocido.
-   Mostrar una advertencia visible de posible desactualización.
-   Deshabilitar anuncios, cancelaciones y cualquier otra acción que
    requiera al servidor cuando no haya conexión.
-   Actualizar la caché al recuperar conexión.
-   Evitar duplicados y estados locales engañosos.
-   Gestionar errores de sincronización y fallos de lectura sin borrar
    los últimos datos válidos.

No implementar una cola de escrituras offline ni sincronización de
operaciones pendientes: no forma parte del alcance establecido.

------------------------------------------------------------------------

## 8. Etapas de desarrollo

OpenCode debe ejecutar las etapas en orden. Cada etapa debe terminar con
pruebas, revisión y un informe antes de comenzar la siguiente.

### ETAPA 1 --- Inspección y preparación del repositorio

**Objetivo:** preparar una base limpia y reproducible.

Tareas:

1.  Inspeccionar el repositorio y el entorno disponible.
2.  Comprobar herramientas instaladas: Git, runtime necesario para
    PocketBase, Node.js/npm y Flutter/Dart.
3.  Registrar versiones.
4.  Crear o validar la estructura `backend/`, `web/` y `mobile/`.
5.  Inicializar Git si todavía no existe.
6.  Crear `.gitignore` apropiados en cada pieza y en la raíz.
7.  Crear documentación inicial de arquitectura y decisiones.
8.  Inicializar los proyectos web y móvil sin implementar todavía toda
    la funcionalidad.
9.  Preparar la ejecución local de PocketBase.

**Criterios de aceptación:**

-   Las tres piezas tienen su estructura inicial.
-   Las herramientas y versiones están documentadas.
-   Los proyectos base arrancan.
-   Los archivos ignorados no aparecen como cambios innecesarios.
-   El repositorio tiene un primer commit coherente.

**No avanzar** si alguno de los proyectos base no puede ejecutarse.

### ETAPA 2 --- Backend y modelo de datos

**Objetivo:** construir el núcleo del sistema y centralizar las reglas
del negocio.

Tareas:

1.  Diseñar y documentar colecciones, campos, relaciones e índices.
2.  Crear migraciones reproducibles de PocketBase.
3.  Implementar productores, productos, puntos de venta, lotes, eventos,
    despachos y pagos.
4.  Implementar almacenamiento de fotografías.
5.  Generar códigos únicos exclusivamente en el servidor.
6.  Implementar validaciones de datos.
7.  Implementar transiciones de estados permitidas.
8.  Registrar automáticamente eventos de historial.
9.  Congelar pesos, calidad y precio en las transiciones
    correspondientes.
10. Implementar cálculos de peso neto, valor, vencimiento, existencias y
    saldo.
11. Implementar reglas FEFO.
12. Implementar operaciones atómicas de despacho y pago.
13. Impedir modificaciones y eliminaciones prohibidas.
14. Configurar suscripciones en tiempo real.
15. Documentar la limitación de seguridad derivada de no tener
    autenticación.

**Criterios de aceptación:**

-   Las reglas se validan en el servidor, incluso mediante peticiones
    directas a la API.
-   No se pueden saltar estados.
-   Los eventos se generan y conservan correctamente.
-   Los valores congelados no se alteran.
-   No se puede despachar más de lo disponible ni incumplir FEFO.
-   No se puede pagar más del saldo.
-   Las operaciones simultáneas no producen sobreconsumo ni sobrepago.
-   Las relaciones y restricciones funcionan.

### ETAPA 3 --- Datos de prueba y pruebas del backend

**Objetivo:** demostrar las reglas del servidor con datos reproducibles.

El proyecto debe iniciar con, al menos:

-   4 productos con vidas útiles distintas, por ejemplo 3, 5, 10 y 30
    días.
-   6 productores, uno de ellos sin lotes.
-   3 puntos de venta.
-   12 lotes que cubran los seis estados y las tres calidades.
-   2 lotes aceptados del mismo producto con vencimientos diferentes.
-   1 lote aceptado ya vencido.
-   1 lote con despachos parciales.
-   Despachos a más de un punto de venta.
-   Un productor con saldo cero.
-   Otro productor con saldo pendiente.
-   Eventos coherentes con el estado actual de cada lote.

Las fechas deben calcularse respecto a la fecha actual para que los
datos sigan siendo útiles al ejecutar el proyecto en otra fecha.

Tareas:

1.  Crear un mecanismo reproducible para cargar los datos de prueba.
2.  Evitar duplicar datos si el mecanismo se ejecuta más de una vez.
3.  Crear pruebas de validaciones y transiciones.
4.  Probar FIFO/FEFO con varios lotes.
5.  Probar lotes vencidos.
6.  Probar despachos parciales y límites de existencia.
7.  Probar pagos parciales, saldo cero y sobrepagos.
8.  Probar concurrencia en despachos y pagos.
9.  Verificar la coherencia de los historiales.

**Criterios de aceptación:**

-   Todos los escenarios exigidos están representados.
-   Las pruebas se pueden repetir.
-   Las fechas se calculan dinámicamente.
-   Los casos inválidos son rechazados por el servidor.
-   Existe evidencia de las pruebas de concurrencia.

### ETAPA 4 --- Panel web React

**Objetivo:** desarrollar todas las funcionalidades de administración.

Tareas:

1.  Configurar React, Vite y JavaScript.
2.  Instalar y configurar el SDK oficial de PocketBase.
3.  Implementar arquitectura MVVM + Repository.
4.  Crear navegación y estructura visual general.
5.  Implementar dashboard.
6.  Implementar gestión de productores.
7.  Implementar catálogo de productos.
8.  Implementar puntos de venta.
9.  Implementar listado, filtros, búsqueda y detalle de lotes.
10. Implementar recepción, pesaje y control de calidad.
11. Implementar aceptación y rechazo.
12. Implementar inventario y vencimientos.
13. Implementar despachos.
14. Implementar cuentas y pagos.
15. Implementar historiales.
16. Integrar suscripciones en tiempo real.
17. Gestionar estados de carga, errores, confirmaciones y formularios
    vacíos.
18. Verificar diseño adaptable.

**Criterios de aceptación:**

-   Todas las funcionalidades del panel están operativas.
-   Los datos proceden de PocketBase.
-   No hay reglas críticas implementadas únicamente en el cliente.
-   Los cambios remotos aparecen sin recargar la página.
-   Las operaciones inválidas muestran errores comprensibles.
-   El diseño es coherente y adaptable.

### ETAPA 5 --- Aplicación Flutter Android

**Objetivo:** desarrollar la experiencia del productor, incluyendo
consulta offline.

Tareas:

1.  Configurar Flutter y el identificador de aplicación Android.
2.  Instalar PocketBase SDK, Riverpod y Drift.
3.  Implementar arquitectura MVVM + Repository.
4.  Diseñar e implementar el esquema local Drift.
5.  Implementar identificación por código de productor.
6.  Implementar almacenamiento local del código.
7.  Implementar sincronización y actualización de caché.
8.  Implementar anuncio de entregas y fotografías.
9.  Implementar consulta y filtrado de lotes.
10. Implementar detalle y línea de tiempo.
11. Implementar cancelación de anuncios.
12. Implementar cuenta e historial de pagos.
13. Implementar consulta de precios y factores de calidad.
14. Implementar suscripciones en tiempo real.
15. Implementar estados offline y mensajes de desactualización.
16. Deshabilitar las operaciones que requieren servidor sin conexión.
17. Verificar cambio de productor y separación de datos locales.
18. Ejecutar pruebas y generar una compilación Android de prueba.

**Criterios de aceptación:**

-   La aplicación compila y se ejecuta en Android.
-   El productor puede realizar las operaciones permitidas.
-   Los datos se consultan y persisten localmente con Drift.
-   La consulta offline funciona y advierte de datos potencialmente
    desactualizados.
-   Las operaciones que requieren conexión quedan deshabilitadas sin
    Internet.
-   Los cambios de estado se reflejan en tiempo real cuando existe
    conexión.
-   Riverpod gestiona el estado; Drift gestiona la persistencia local.

### ETAPA 6 --- Integración y pruebas de extremo a extremo

**Objetivo:** verificar que las tres piezas funcionan como un único
sistema.

Escenarios mínimos:

1.  El personal registra un productor y obtiene su código.
2.  El productor introduce el código en la app.
3.  El productor anuncia una entrega con fotografías.
4.  El personal ve el lote anunciado en el panel sin recargar.
5.  El personal recibe y pesa el lote.
6.  El lote pasa a control de calidad.
7.  El personal lo acepta con una calidad y precio.
8.  El productor observa los cambios y la valoración.
9.  El personal realiza despachos respetando FEFO.
10. El productor consulta su cuenta.
11. El personal registra pagos parciales.
12. El productor observa el saldo actualizado.
13. Se prueba un rechazo y una cancelación.
14. Se prueba la consulta offline y la recuperación de conexión.
15. Se verifican los historiales y la coherencia tras recargar o abrir
    desde otro dispositivo.

**Criterios de aceptación:**

-   Las tres piezas trabajan contra el mismo servidor.
-   Los datos se mantienen coherentes.
-   Las suscripciones funcionan.
-   Las reglas críticas se mantienen ante operaciones inválidas.
-   No hay errores bloqueantes en los escenarios principales.
-   Los datos de prueba permiten demostrar las funcionalidades.

### ETAPA 7 --- Documentación, preparación de entrega y auditoría final

**Objetivo:** dejar el repositorio listo para evaluación y defensa.

Tareas:

1.  Completar el README raíz.
2.  Documentar cómo levantar PocketBase, React y Flutter desde cero, en
    ese orden.
3.  Registrar las versiones utilizadas.
4.  Documentar el identificador de aplicación Android.
5.  Explicar cómo generar el APK release.
6.  Documentar estructura y responsabilidades de cada carpeta.
7.  Explicar la limitación de seguridad por ausencia de autenticación y
    qué aportaría incorporar autenticación y roles.
8.  Verificar `.gitignore` de cada pieza.
9.  Verificar que no se incluyan dependencias ni artefactos de
    compilación.
10. Incluir `backend/pb_data/` con los datos de prueba, tal como exige
    el enunciado.
11. Revisar el historial de commits.
12. Ejecutar pruebas finales y compilaciones.
13. Preparar una lista de demostración para la defensa individual.

**Criterios de aceptación:**

-   El proyecto se puede levantar siguiendo el README en una máquina
    limpia.
-   El backend arranca con los datos de prueba incluidos.
-   El panel web compila.
-   La aplicación Android compila y permite generar APK release.
-   El repositorio tiene las tres carpetas exigidas.
-   No contiene `.zip`, `.rar`, `node_modules/`, `build/`, `.dart_tool/`
    ni `.idea/`.
-   La documentación reconoce las limitaciones reales del sistema.

------------------------------------------------------------------------

## 9. Pruebas transversales obligatorias

Además de las pruebas particulares de cada etapa, verificar los
siguientes invariantes:

### Integridad de lotes

-   No se puede crear un lote en un estado distinto de `anunciado`.
-   No se puede saltar una transición.
-   No se puede cancelar un lote que ya no esté anunciado.
-   Un lote final no puede volver a una etapa anterior.
-   Un rechazo exige motivo.
-   Un rechazo no genera crédito al productor.

### Integridad económica

-   El peso neto siempre es positivo.
-   El valor respeta el factor de calidad.
-   El precio aplicado a un lote aceptado no cambia al actualizar el
    catálogo.
-   El saldo coincide con acreditaciones menos pagos.
-   Un pago no puede superar el saldo pendiente.

### Integridad del inventario

-   La existencia nunca puede ser negativa.
-   La suma despachada nunca supera el peso neto.
-   No se despachan lotes vencidos.
-   Se respeta FEFO.
-   Los despachos simultáneos no pueden consumir dos veces la misma
    existencia.

### Integridad histórica

-   Cada transición genera un evento.
-   Los eventos no pueden editarse ni borrarse desde la API.
-   Los despachos y pagos se conservan.
-   Los historiales concuerdan con los datos actuales.

### Integridad de clientes

-   React y Flutter no sustituyen las validaciones del servidor.
-   Las suscripciones se cancelan al dejar de utilizarse.
-   Los errores del servidor se presentan de manera comprensible.
-   La caché móvil no debe confundirse con datos actualizados del
    servidor.

------------------------------------------------------------------------

## 10. Requisitos de calidad

OpenCode debe cumplir estos criterios durante todo el desarrollo:

-   Código legible y modular.
-   Nombres descriptivos y consistentes.
-   Funciones con responsabilidades acotadas.
-   Validaciones tanto de formato como de reglas del negocio.
-   Manejo explícito de errores.
-   No duplicar lógica crítica.
-   No incluir secretos ni credenciales en el repositorio.
-   No utilizar datos simulados para aparentar que una integración
    funciona.
-   No dejar pantallas o acciones incompletas al declarar una etapa
    terminada.
-   Incluir pruebas donde el riesgo de error sea alto, especialmente en
    estados, inventario, pagos y sincronización.
-   Mantener la documentación alineada con el código real.

------------------------------------------------------------------------

## 11. Reglas para el trabajo incremental con OpenCode

El flujo de trabajo será el siguiente:

1.  El usuario autoriza una etapa.
2.  OpenCode inspecciona el estado actual del proyecto y los entregables
    anteriores.
3.  OpenCode presenta un breve plan de tareas para esa etapa.
4.  Implementa únicamente el alcance autorizado.
5.  Ejecuta pruebas y compilaciones pertinentes.
6.  Revisa errores, regresiones y cambios en Git.
7.  Entrega un informe que incluya:
    -   Archivos creados y modificados.
    -   Funcionalidades implementadas.
    -   Decisiones técnicas tomadas.
    -   Pruebas ejecutadas y sus resultados.
    -   Problemas pendientes.
    -   Confirmación de los criterios de aceptación cumplidos o
        incumplidos.
8.  Se espera la revisión y autorización del usuario antes de pasar a la
    siguiente etapa.

Si una prueba falla, no declarar la etapa completada. Corregir el
problema dentro del alcance autorizado o explicar por qué requiere una
decisión.

------------------------------------------------------------------------

## 12. Instrucción inicial para OpenCode

Antes de comenzar, lee completamente:

-   El enunciado original de la prueba final.
-   Este archivo `PLAN_DESARROLLO.md`.
-   Los documentos existentes del repositorio, si los hay.

Después:

1.  Resume los requisitos y las decisiones técnicas.
2.  Inspecciona el entorno y el repositorio.
3.  Identifica posibles incompatibilidades de versiones o requisitos.
4.  Propón las tareas concretas de la **ETAPA 1**.
5.  No implementes etapas posteriores.
6.  Espera autorización antes de modificar el proyecto si todavía no se
    ha autorizado el comienzo.

**Prioridad máxima:** cumplir el enunciado del profesor, mantener las
reglas de negocio en el servidor y entregar tres piezas realmente
integradas. La apariencia visual nunca debe prevalecer sobre la
integridad de los datos y el funcionamiento correcto.
