# Aplicación móvil — AgroAcopio

Flutter/Android para productores. Proyecto original creado en
`C:\Users\ernes\AndroidStudioProjects\agro_acopio` y copiado a este
repositorio como `mobile/`. **La copia del repositorio es la fuente canónica**;
el proyecto original se conserva sin modificaciones.

## Identificador de aplicación

`applicationId` / `namespace`: `com.agroacopio.productor`
(configurado en `android/app/build.gradle.kts`).

## Ejecución

```sh
flutter pub get
flutter test
flutter run
```

Si el equipo no puede autorizar contra `pub.dev`, `flutter pub get --offline`
resuelve las dependencias desde la caché local. El template de Flutter ignora
`gradle-wrapper.jar` y `gradlew`; en una máquina limpia se regeneran con
`flutter create . --platforms=android` antes de compilar el APK.

## Arquitectura prevista (ETAPA 5)

- `lib/app/` — configuración de la aplicación.
- `lib/core/` — cliente PocketBase, base de datos Drift y utilidades.
- `lib/features/` — funcionalidades, cada una con view, viewmodel,
  repository y data sources.

Estado actual: infraestructura base con Material 3, sin funcionalidades de
negocio. Riverpod, Drift y el SDK de PocketBase se incorporan en la ETAPA 5;
no se sustituyen por otras soluciones.

La aplicación no dispondrá de autenticación: el productor se identifica con
su código. La consulta offline usará Drift como caché de último dato
conocido, con advertencia de posible desactualización y sin cola de
escrituras pendientes.
