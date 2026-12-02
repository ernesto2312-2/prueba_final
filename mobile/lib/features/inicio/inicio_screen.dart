import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../models/domain.dart';
import '../../widgets/aviso_sin_conexion.dart';
import '../../widgets/estado_lote_chip.dart';
import '../../widgets/tarjeta_resumen.dart';
import '../lotes/lote_detalle_screen.dart';
import '../panel/panel_controller.dart';

/// Resumen del productor: saldos, actividad y últimos lotes.
class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key, required this.onVerLotes});

  final VoidCallback onVerLotes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panel = ref.watch(panelProvider);
    final carga = panel.value;
    if (carga == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final datos = carga.datos;
    final productor = datos.productor;
    final sinConexion = ref.watch(sinConexionProvider);
    final tema = Theme.of(context);
    final recientes = datos.lotes.take(3).toList(growable: false);

    return RefreshIndicator(
      onRefresh: () => ref.read(panelProvider.notifier).recargar(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          if (sinConexion)
            AvisoSinConexion(
              actualizadoEn: datos.actualizadoEn,
              mensaje: carga.mensaje,
              onReintentar: () => ref.read(panelProvider.notifier).recargar(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: tema.colorScheme.primaryContainer,
                  child: Text(
                    _iniciales(productor.nombre),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: tema.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${_primerNombre(productor.nombre)}',
                        style: tema.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${productor.codigo} · ${productor.telefono}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tema.colorScheme.primary,
                    tema.colorScheme.primary.withValues(alpha: 0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo pendiente de pago',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dinero(productor.saldoPendiente),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: tema.colorScheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _DatoBlanco(
                        etiqueta: 'Acreditado',
                        valor: dinero(productor.totalAcreditado),
                      ),
                      const SizedBox(width: 24),
                      _DatoBlanco(
                        etiqueta: 'Pagado',
                        valor: dinero(productor.totalPagado),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TarjetaResumen(
                    titulo: 'Lotes en proceso',
                    valor: '${datos.lotesEnProceso}',
                    icono: Icons.pending_actions,
                    color: tema.colorScheme.tertiary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TarjetaResumen(
                    titulo: 'Lotes aceptados',
                    valor: '${datos.lotesAceptados}',
                    icono: Icons.verified_outlined,
                    color: tema.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TarjetaResumen(
                    titulo: 'Existencia',
                    valor: kilos(datos.existenciaTotal),
                    icono: Icons.scale_outlined,
                    color: tema.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Últimos lotes',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onVerLotes,
                  child: const Text('Ver todos'),
                ),
              ],
            ),
          ),
          if (recientes.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Text(
                'Todavía no has anunciado lotes.',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            ...recientes.map(
              (lote) => _LoteReciente(
                lote: lote,
                producto: datos.productoPorId(lote.productoId)?.nombre ?? '—',
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              datos.actualizadoEn == null
                  ? ''
                  : 'Actualizado: ${fechaHoraTexto(datos.actualizadoEn)}',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _primerNombre(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    return partes.isEmpty ? nombre : partes.first;
  }

  String _iniciales(String nombre) {
    final partes = nombre
        .trim()
        .split(RegExp(r'\s+'))
        .where((parte) => parte.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return (partes.first.substring(0, 1) + partes.last.substring(0, 1))
        .toUpperCase();
  }
}

class _DatoBlanco extends StatelessWidget {
  const _DatoBlanco({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onPrimary.withValues(alpha: 0.8),
          ),
        ),
        Text(
          valor,
          style: tema.textTheme.titleSmall?.copyWith(
            color: tema.colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _LoteReciente extends StatelessWidget {
  const _LoteReciente({required this.lote, required this.producto});

  final Lote lote;
  final String producto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: tema.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LoteDetalleScreen(loteId: lote.id),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tema.colorScheme.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tema.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.eco_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$producto · ${lote.codigo}',
                        style: tema.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${kilos(lote.cantidadEstimada)} estimados · '
                        '${fechaTexto(lote.fechaPrevista)}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                EstadoLoteChip(estado: lote.estado, compacto: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
