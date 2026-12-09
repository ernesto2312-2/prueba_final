/// Configuración de la aplicación.
class AppConfig {
  const AppConfig._();

  /// URL de PocketBase.
  ///
  /// Por defecto apunta al emulador de Android (`10.0.2.2` es el equipo host).
  /// Para la demo con el hotspot de Windows se usa la IP fija del hotspot:
  ///
  /// ```sh
  /// flutter run --dart-define=PB_URL=http://192.168.137.1:8090
  /// ```
  ///
  /// `mobile/scripts/run_hotspot.cmd` detecta la IP de la PC y hace esto solo.
  static const String pocketBaseUrl = String.fromEnvironment(
    'PB_URL',
    defaultValue: 'http://10.0.2.2:8090',
  );

  static const String nombreApp = 'AgroAcopio';
}
