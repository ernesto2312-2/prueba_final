import 'package:flutter/material.dart';

import '../core/formato.dart';

/// Aviso visible cuando la interfaz está mostrando datos guardados en Drift.
class AvisoSinConexion extends StatelessWidget {
  const AvisoSinConexion({
    super.key,
    required this.actualizadoEn,
    this.mensaje,
    this.onReintentar,
  });

  final DateTime? actualizadoEn;
  final String? mensaje;
  final VoidCallback? onReintentar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Material(
      color: colores.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_off, color: colores.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mostrando datos guardados',
                    style: TextStyle(
                      color: colores.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Sin conexión con el servidor. Última actualización: '
                    '${fechaHoraTexto(actualizadoEn)}.',
                    style: TextStyle(
                      color: colores.onTertiaryContainer,
                      fontSize: 12,
                    ),
                  ),
                  if (mensaje != null && mensaje!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      mensaje!.trim(),
                      style: TextStyle(
                        color: colores.onTertiaryContainer,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 2),
                  Text(
                    'Las acciones que envían datos al servidor están '
                    'deshabilitadas.',
                    style: TextStyle(
                      color: colores.onTertiaryContainer,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (onReintentar != null)
              IconButton(
                tooltip: 'Reintentar',
                color: colores.onTertiaryContainer,
                onPressed: onReintentar,
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
      ),
    );
  }
}
