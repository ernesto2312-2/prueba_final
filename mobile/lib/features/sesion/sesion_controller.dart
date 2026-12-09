import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/proveedores.dart';
import '../../models/domain.dart';

class SesionEstado {
  const SesionEstado({
    this.productor,
    this.desdeCache = false,
    this.actualizadoEn,
    this.mensaje,
  });

  final Productor? productor;
  final bool desdeCache;
  final DateTime? actualizadoEn;
  final String? mensaje;

  bool get haySesion => productor != null;
}

class SesionController extends AsyncNotifier<SesionEstado> {
  @override
  Future<SesionEstado> build() async {
    try {
      final carga = await ref.read(repositorioProvider).recuperarSesion();
      if (carga == null) return const SesionEstado();
      return SesionEstado(
        productor: carga.datos.productor,
        desdeCache: carga.desdeCache,
        actualizadoEn: carga.datos.actualizadoEn,
        mensaje: carga.mensaje,
      );
    } catch (error) {
      return SesionEstado(mensaje: mensajeError(error));
    }
  }

  Future<bool> ingresar(String codigo) async {
    final limpio = codigo.trim().toUpperCase();
    if (limpio.isEmpty) {
      state = AsyncError(
        const FormatException('Escribe tu código de productor'),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading<SesionEstado>();
    try {
      final productor = await ref.read(repositorioProvider).identificar(limpio);
      state = AsyncData(SesionEstado(productor: productor));
      return true;
    } catch (error, pila) {
      state = AsyncError(error, pila);
      return false;
    }
  }

  Future<void> salir() async {
    await ref.read(repositorioProvider).cerrarSesion();
    state = const AsyncData(SesionEstado());
  }

  void limpiarError() {
    if (state.hasError) {
      state = const AsyncData(SesionEstado());
    }
  }
}

final sesionProvider = AsyncNotifierProvider<SesionController, SesionEstado>(
  SesionController.new,
);
