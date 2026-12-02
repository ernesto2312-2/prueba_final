import 'package:flutter/material.dart';

import '../models/domain.dart';

/// Etiqueta de color según el estado del lote.
class EstadoLoteChip extends StatelessWidget {
  const EstadoLoteChip({super.key, required this.estado, this.compacto = false});

  final EstadoLote estado;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final (fondo, texto) = switch (estado) {
      EstadoLote.anunciado => (
          colores.primaryContainer,
          colores.onPrimaryContainer,
        ),
      EstadoLote.recibido => (
          colores.secondaryContainer,
          colores.onSecondaryContainer,
        ),
      EstadoLote.enControl => (
          colores.tertiaryContainer,
          colores.onTertiaryContainer,
        ),
      EstadoLote.aceptado => (
          const Color(0xFFD7F0DD),
          const Color(0xFF1B5E20),
        ),
      EstadoLote.rechazado => (
          colores.errorContainer,
          colores.onErrorContainer,
        ),
      EstadoLote.cancelado => (
          colores.surfaceContainerHighest,
          colores.onSurfaceVariant,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compacto ? 8 : 10,
        vertical: compacto ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado.etiqueta,
        style: TextStyle(
          color: texto,
          fontSize: compacto ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
