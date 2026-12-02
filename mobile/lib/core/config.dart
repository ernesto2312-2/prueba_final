/// Configuración de la aplicación.
class AppConfig {
  const AppConfig._();

  /// URL de PocketBase.
  ///
  /// Por defecto apunta al emulador de Android (`10.0.2.2` es el equipo host).
  /// Para un teléfono físico se compila con:
  ///
  /// ```sh
  /// flutter run --dart-define=PB_URL=http://192.168.1.10:8090
  /// ```
  static const String pocketBaseUrl = String.fromEnvironment(
    'PB_URL',
    defaultValue: 'http://10.0.2.2:8090',
  );

  static const String nombreApp = 'AgroAcopio';
}
