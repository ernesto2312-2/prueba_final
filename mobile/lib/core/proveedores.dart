import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import '../data/local/agro_local_data_source.dart';
import '../data/remote/agro_remote_data_source.dart';
import '../data/repositories/agro_repository.dart';
import 'config.dart';
import 'database/app_database.dart';

final pocketBaseProvider = Provider<PocketBase>((ref) {
  final cliente = PocketBase(AppConfig.pocketBaseUrl, lang: 'es');
  ref.onDispose(cliente.close);
  return cliente;
});

final baseDatosProvider = Provider<AppDatabase>((ref) {
  final base = AppDatabase();
  ref.onDispose(base.close);
  return base;
});

final fuenteRemotaProvider = Provider<AgroRemoteDataSource>((ref) {
  return AgroRemoteDataSource(ref.watch(pocketBaseProvider));
});

final fuenteLocalProvider = Provider<AgroLocalDataSource>((ref) {
  return AgroLocalDataSource(ref.watch(baseDatosProvider));
});

final repositorioProvider = Provider<AgroRepository>((ref) {
  return AgroRepository(
    remoto: ref.watch(fuenteRemotaProvider),
    local: ref.watch(fuenteLocalProvider),
  );
});

/// Indica si el dispositivo reporta alguna red disponible.
///
/// Solo es una pista para la interfaz: la fuente de verdad sigue siendo el
/// resultado real de cada petición al servidor. Ante cualquier fallo del
/// complemento se asume que hay red y se deja que la petición decida.
final conectividadProvider = StreamProvider<bool>((ref) async* {
  final conectividad = Connectivity();
  try {
    final inicial = await conectividad.checkConnectivity();
    yield !inicial.contains(ConnectivityResult.none);
  } catch (_) {
    yield true;
    return;
  }

  await for (final resultados in conectividad.onConnectivityChanged.handleError(
    (Object _) {},
  )) {
    yield !resultados.contains(ConnectivityResult.none);
  }
});
