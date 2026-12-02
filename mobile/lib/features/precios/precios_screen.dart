import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../widgets/aviso_sin_conexion.dart';
import '../../widgets/estado_vacio.dart';
import '../panel/panel_controller.dart';

/// Precios vigentes y existencias por producto.
class PreciosScreen extends ConsumerWidget {
  const PreciosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panel = ref.watch(panelProvider);
    final carga = panel.value;
    if (carga == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final datos = carga.datos;
    final sinConexion = ref.watch(sinConexionProvider);
    final tema = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => ref.read(panelProvider.notifier).recargar(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (sinConexion)
            AvisoSinConexion(
              actualizadoEn: datos.actualizadoEn,
              mensaje: carga.mensaje,
              onReintentar: () =>
                  ref.read(panelProvider.notifier).recargar(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Precios del acopio',
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Precio por kilogramo y vida útil configurados por el centro de '
              'acopio. Los precios pueden cambiar sin previo aviso.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (datos.productos.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: EstadoVacio(
                icono: Icons.sell_outlined,
                titulo: 'Sin productos disponibles',
                mensaje: 'Actualiza para consultar los precios vigentes.',
              ),
            )
          else
            ...datos.productos.map(
              (producto) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: tema.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: tema.colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: tema.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.eco_outlined,
                          color: tema.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              producto.nombre,
                              style: tema.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Vida útil: ${producto.vidaUtilDias} días · '
                              'Existencia: ${kilos(producto.existenciaTotal)}',
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            dinero(producto.precioActual),
                            style: tema.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: tema.colorScheme.primary,
                            ),
                          ),
                          Text(
                            'por kg',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
