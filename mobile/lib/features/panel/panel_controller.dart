import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/proveedores.dart';
import '../../data/remote/agro_remote_data_source.dart';
import '../../models/domain.dart';
import '../sesion/sesion_controller.dart';

/// Estado del panel principal: los datos del productor con sesión activa.
class PanelController extends AsyncNotifier<CargaDatos?> {
  @override
  Future<CargaDatos?> build() async {
    final sesion = await ref.watch(sesionProvider.future);
    final productor = sesion.productor;
    if (productor == null) return null;
    return ref.read(repositorioProvider).cargar(productor);
  }

  /// Vuelve a consultar el servidor. Si no hay red, conserva la caché.
  Future<void> recargar() async {
    final sesion = await ref.read(sesionProvider.future);
    final productor = sesion.productor;
    if (productor == null) return;

    state = const AsyncLoading<CargaDatos?>();
    state = await AsyncValue.guard(
      () => ref.read(repositorioProvider).cargar(productor),
    );
  }

  Future<void> anunciar({
    required Producto producto,
    required double cantidadEstimada,
    required String fechaPrevista,
    List<ArchivoFoto> fotos = const [],
  }) async {
    final sesion = await ref.read(sesionProvider.future);
    final productor = sesion.productor;
    if (productor == null) {
      throw StateError('No hay una sesión activa');
    }

    await ref.read(repositorioProvider).anunciar(
          productor: productor,
          producto: producto,
          cantidadEstimada: cantidadEstimada,
          fechaPrevista: fechaPrevista,
          fotos: fotos,
        );
    await recargar();
  }

  Future<void> cancelarLote(String loteId, {String motivo = ''}) async {
    await ref.read(repositorioProvider).cancelarLote(loteId, motivo: motivo);
    await recargar();
  }

  String urlFoto(Lote lote, String archivo, {String? thumb}) {
    return ref.read(repositorioProvider).urlFoto(lote, archivo, thumb: thumb);
  }
}

final panelProvider =
    AsyncNotifierProvider<PanelController, CargaDatos?>(PanelController.new);

/// Acciones de escritura bloqueadas cuando no hay datos frescos del servidor.
final sinConexionProvider = Provider<bool>((ref) {
  final hayRed = ref.watch(conectividadProvider).value;
  final carga = ref.watch(panelProvider).value;
  return hayRed == false || (carga?.desdeCache ?? false);
});
