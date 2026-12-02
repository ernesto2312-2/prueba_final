import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../models/domain.dart';
import '../../widgets/aviso_sin_conexion.dart';
import '../../widgets/estado_lote_chip.dart';
import '../../widgets/estado_vacio.dart';
import '../panel/panel_controller.dart';
import 'lote_detalle_screen.dart';

enum _FiltroLotes {
  todos('Todos'),
  enProceso('En proceso'),
  aceptados('Aceptados'),
  rechazados('Rechazados'),
  cancelados('Cancelados');

  const _FiltroLotes(this.etiqueta);

  final String etiqueta;

  bool incluye(Lote lote) => switch (this) {
        _FiltroLotes.todos => true,
        _FiltroLotes.enProceso => lote.estado.enProceso,
        _FiltroLotes.aceptados => lote.estado == EstadoLote.aceptado,
        _FiltroLotes.rechazados => lote.estado == EstadoLote.rechazado,
        _FiltroLotes.cancelados => lote.estado == EstadoLote.cancelado,
      };
}

/// Lista de lotes del productor con filtros por estado.
class LotesScreen extends ConsumerStatefulWidget {
  const LotesScreen({super.key});

  @override
  ConsumerState<LotesScreen> createState() => _LotesScreenState();
}

class _LotesScreenState extends ConsumerState<LotesScreen> {
  _FiltroLotes _filtro = _FiltroLotes.todos;

  @override
  Widget build(BuildContext context) {
    final panel = ref.watch(panelProvider);
    final carga = panel.value;
    if (carga == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final datos = carga.datos;
    final sinConexion = ref.watch(sinConexionProvider);
    final lotes = datos.lotes.where(_filtro.incluye).toList(growable: false);
    final tema = Theme.of(context);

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
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final filtro in _FiltroLotes.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: FilterChip(
                      label: Text(filtro.etiqueta),
                      selected: _filtro == filtro,
                      onSelected: (_) => setState(() => _filtro = filtro),
                    ),
                  ),
              ],
            ),
          ),
          if (lotes.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: EstadoVacio(
                icono: _filtro == _FiltroLotes.todos
                    ? Icons.inventory_2_outlined
                    : Icons.filter_alt_off_outlined,
                titulo: _filtro == _FiltroLotes.todos
                    ? 'Aún no tienes lotes'
                    : 'Sin lotes en este filtro',
                mensaje: _filtro == _FiltroLotes.todos
                    ? 'Anuncia tu primera entrega con el botón “Anunciar lote”.'
                    : 'Prueba con otro estado.',
              ),
            )
          else
            ...lotes.map(
              (lote) => _TarjetaLote(
                lote: lote,
                producto: datos.productoPorId(lote.productoId)?.nombre ?? '—',
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            child: Text(
              '${lotes.length} ${lotes.length == 1 ? 'lote' : 'lotes'}',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaLote extends StatelessWidget {
  const _TarjetaLote({required this.lote, required this.producto});

  final Lote lote;
  final String producto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final detalle = lote.estado == EstadoLote.aceptado
        ? '${kilos(lote.pesoNeto)} netos · ${dinero(lote.valorLote)}'
        : '${kilos(lote.cantidadEstimada)} estimados';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        producto,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    EstadoLoteChip(estado: lote.estado),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  lote.codigo,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.scale_outlined,
                      size: 16,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        detalle,
                        style: tema.textTheme.bodySmall,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
                if (lote.fechaPrevista != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Entrega prevista: ${fechaTexto(lote.fechaPrevista)}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (lote.vencido) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Producto vencido',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ] else if (lote.estaPorVencer) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Vence en ${diasParaVencer(lote.vencimiento)} días',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.tertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
