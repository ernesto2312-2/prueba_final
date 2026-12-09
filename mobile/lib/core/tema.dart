import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'proveedores.dart';

/// Preferencia de color de la aplicación.
///
/// Se guarda como metadato en la caché local para conservarla entre reinicios.
enum ModoTema {
  sistema('sistema', ThemeMode.system),
  claro('claro', ThemeMode.light),
  oscuro('oscuro', ThemeMode.dark);

  const ModoTema(this.valor, this.modo);

  final String valor;
  final ThemeMode modo;

  String get etiqueta => switch (this) {
    ModoTema.sistema => 'Según el sistema',
    ModoTema.claro => 'Claro',
    ModoTema.oscuro => 'Oscuro',
  };

  static ModoTema desde(String? valor) {
    for (final modo in values) {
      if (modo.valor == valor) return modo;
    }
    return ModoTema.sistema;
  }
}

/// Carga y guarda la preferencia de tema sin bloquear el arranque.
///
/// Si la caché local no está disponible (por ejemplo en una prueba de widget)
/// se usa el modo del sistema y la aplicación sigue funcionando.
class TemaController extends AsyncNotifier<ModoTema> {
  @override
  Future<ModoTema> build() async {
    try {
      final guardado = await ref.read(fuenteLocalProvider).leerTema();
      return ModoTema.desde(guardado);
    } catch (_) {
      return ModoTema.sistema;
    }
  }

  Future<void> cambiar(ModoTema modo) async {
    state = AsyncData(modo);
    try {
      await ref.read(fuenteLocalProvider).guardarTema(modo.valor);
    } catch (_) {
      // La preferencia se aplica igualmente durante esta sesión.
    }
  }
}

final temaProvider = AsyncNotifierProvider<TemaController, ModoTema>(
  TemaController.new,
);
