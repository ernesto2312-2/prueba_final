import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/tema.dart';

/// Selector de tema claro, oscuro o el del sistema.
class BotonTema extends ConsumerWidget {
  const BotonTema({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actual = ref.watch(temaProvider).value ?? ModoTema.sistema;
    final icono = switch (actual) {
      ModoTema.sistema => Icons.brightness_auto_outlined,
      ModoTema.claro => Icons.light_mode_outlined,
      ModoTema.oscuro => Icons.dark_mode_outlined,
    };

    return PopupMenuButton<ModoTema>(
      tooltip: 'Tema de la aplicación',
      initialValue: actual,
      icon: Icon(icono),
      onSelected: (modo) => ref.read(temaProvider.notifier).cambiar(modo),
      itemBuilder: (context) => [
        for (final modo in ModoTema.values)
          CheckedPopupMenuItem<ModoTema>(
            value: modo,
            checked: modo == actual,
            child: Text(modo.etiqueta),
          ),
      ],
    );
  }
}
