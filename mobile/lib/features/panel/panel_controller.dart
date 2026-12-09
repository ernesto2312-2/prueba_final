import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/proveedores.dart';
import '../../data/remote/agro_remote_data_source.dart';
import '../../models/domain.dart';
import '../sesion/sesion_controller.dart';

/// Estado del panel principal: los datos del productor con sesión activa.
class PanelController extends AsyncNotifier<CargaDatos?> {
  Timer? _espera;
  Future<void> Function()? _cancelarSuscripcion;

  @override
  Future<CargaDatos?> build() async {
    ref.onDispose(() => unawaited(_detenerEscucha()));
    await _detenerEscucha();

    final sesion = await ref.watch(sesionProvider.future);
    final productor = sesion.productor;
    if (productor == null) return null;

    // Los cambios del panel (recepción, control, aceptación, despachos) llegan
    // por SSE y refrescan la vista sin que el productor tenga que recargar.
    unawaited(_escucharCambios(productor.id));
    return ref.read(repositorioProvider).cargar(productor);
  }

  Future<void> _detenerEscucha() async {
    _espera?.cancel();
    _espera = null;
    final cancelar = _cancelarSuscripcion;
    _cancelarSuscripcion = null;
    if (cancelar == null) return;
    try {
      await cancelar();
    } catch (_) {
      // La suscripción ya estaba cerrada; no hay nada más que hacer.
    }
  }

  Future<void> _escucharCambios(String productorId) async {
    await _detenerEscucha();
    if (!ref.mounted) return;

    try {
      final cancelar = await ref
          .read(repositorioProvider)
          .suscribirLotes(productorId, _programarRecarga);
      if (!ref.mounted) {
        await cancelar();
        return;
      }
      _cancelarSuscripcion = cancelar;
    } catch (_) {
      // Sin tiempo real la app sigue funcionando con las recargas manuales.
    }
  }

  void _programarRecarga() {
    _espera?.cancel();
    _espera = Timer(const Duration(milliseconds: 400), _refrescarSinSpinner);
  }

  Future<void> _refrescarSinSpinner() async {
    if (!ref.mounted) return;
    final sesion = await ref.read(sesionProvider.future);
    if (!ref.mounted) return;
    final productor = sesion.productor;
    if (productor == null) return;
    try {
      final carga = await ref.read(repositorioProvider).cargar(productor);
      if (!ref.mounted) return;
      state = AsyncData(carga);
    } catch (_) {
      // Conserva los datos visibles; la próxima recarga mostrará el estado.
    }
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

    await ref
        .read(repositorioProvider)
        .anunciar(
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

final panelProvider = AsyncNotifierProvider<PanelController, CargaDatos?>(
  PanelController.new,
);

/// Acciones de escritura bloqueadas cuando no hay datos frescos del servidor.
final sinConexionProvider = Provider<bool>((ref) {
  final hayRed = ref.watch(conectividadProvider).value;
  final carga = ref.watch(panelProvider).value;
  return hayRed == false || (carga?.desdeCache ?? false);
});
