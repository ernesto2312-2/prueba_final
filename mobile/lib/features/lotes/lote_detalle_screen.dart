import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/formato.dart';
import '../../models/domain.dart';
import '../../widgets/aviso_sin_conexion.dart';
import '../../widgets/estado_lote_chip.dart';
import '../../widgets/estado_vacio.dart';
import '../panel/panel_controller.dart';

/// Detalle de un lote: datos calculados, historial y cancelación.
class LoteDetalleScreen extends ConsumerWidget {
  const LoteDetalleScreen({super.key, required this.loteId});

  final String loteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final panel = ref.watch(panelProvider);
    final carga = panel.value;
    if (carga == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lote')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final datos = carga.datos;
    final lote = datos.lotePorId(loteId);
    if (lote == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lote')),
        body: const EstadoVacio(
          icono: Icons.inventory_2_outlined,
          titulo: 'Lote no disponible',
          mensaje: 'Puede que ya no esté en tu cuenta. Actualiza la lista.',
        ),
      );
    }

    final producto = datos.productoPorId(lote.productoId)?.nombre ?? '—';
    final eventos = datos.eventosDe(lote.id);
    final sinConexion = ref.watch(sinConexionProvider);
    final tema = Theme.of(context);
    final puedeCancelar = lote.puedeCancelar;

    return Scaffold(
      appBar: AppBar(title: Text(lote.codigo)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(panelProvider.notifier).recargar(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 32),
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
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          producto,
                          style: tema.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lote.codigo,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  EstadoLoteChip(estado: lote.estado),
                ],
              ),
            ),
            if (lote.fotos.isNotEmpty) ...[
              SizedBox(
                height: 160,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: lote.fotos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, indice) {
                    final archivo = lote.fotos[indice];
                    return GestureDetector(
                      onTap: () => _verFoto(context, ref, lote, archivo),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          ref
                              .read(panelProvider.notifier)
                              .urlFoto(lote, archivo, thumb: '600x600'),
                          width: 160,
                          height: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 160,
                            height: 160,
                            color: tema.colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            _Seccion(
              titulo: 'Datos del lote',
              child: Column(
                children: [
                  _FilaDato(
                    etiqueta: 'Cantidad estimada',
                    valor: kilos(lote.cantidadEstimada),
                  ),
                  _FilaDato(
                    etiqueta: 'Fecha prevista',
                    valor: fechaTexto(lote.fechaPrevista),
                  ),
                  if (lote.fechaRecepcion != null)
                    _FilaDato(
                      etiqueta: 'Fecha de recepción',
                      valor: fechaTexto(lote.fechaRecepcion),
                    ),
                  if (lote.pesoBruto > 0)
                    _FilaDato(
                      etiqueta: 'Peso bruto',
                      valor: kilos(lote.pesoBruto),
                    ),
                  if (lote.pesoRecipiente > 0)
                    _FilaDato(
                      etiqueta: 'Peso del recipiente',
                      valor: kilos(lote.pesoRecipiente),
                    ),
                  if (lote.pesoNeto > 0)
                    _FilaDato(
                      etiqueta: 'Peso neto',
                      valor: kilos(lote.pesoNeto),
                      destacado: true,
                    ),
                  if (lote.calidad.isNotEmpty)
                    _FilaDato(
                      etiqueta: 'Calidad',
                      valor: estadoLegible(lote.calidad),
                    ),
                  if (lote.precioKgCongelado > 0)
                    _FilaDato(
                      etiqueta: 'Precio por kg',
                      valor: '${dinero(lote.precioKgCongelado)}/kg',
                    ),
                  if (lote.valorLote > 0)
                    _FilaDato(
                      etiqueta: 'Valor del lote',
                      valor: dinero(lote.valorLote),
                      destacado: true,
                    ),
                  if (lote.vencimiento != null)
                    _FilaDato(
                      etiqueta: 'Vencimiento',
                      valor: fechaTexto(lote.vencimiento),
                    ),
                  if (lote.estado == EstadoLote.aceptado)
                    _FilaDato(
                      etiqueta: 'Existencia',
                      valor: kilos(lote.existencia),
                    ),
                ],
              ),
            ),
            if (lote.vencido || lote.estaPorVencer)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: lote.vencido
                        ? tema.colorScheme.errorContainer
                        : tema.colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        color: lote.vencido
                            ? tema.colorScheme.onErrorContainer
                            : tema.colorScheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lote.vencido
                              ? 'Este producto ya está vencido.'
                              : 'Este producto vence en '
                                  '${diasParaVencer(lote.vencimiento)} días.',
                          style: TextStyle(
                            color: lote.vencido
                                ? tema.colorScheme.onErrorContainer
                                : tema.colorScheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (lote.motivoRechazo.trim().isNotEmpty) ...[
              _Seccion(
                titulo: 'Motivo del rechazo',
                child: Text(
                  lote.motivoRechazo,
                  style: tema.textTheme.bodyMedium,
                ),
              ),
            ],
            _Seccion(
              titulo: 'Historial',
              child: eventos.isEmpty
                  ? Text(
                      'Sin eventos registrados.',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < eventos.length; i++)
                          _EventoTimeline(
                            evento: eventos[i],
                            esUltimo: i == eventos.length - 1,
                          ),
                      ],
                    ),
            ),
            if (puedeCancelar)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: sinConexion
                          ? null
                          : () => _cancelar(context, ref, lote),
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Cancelar anuncio'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tema.colorScheme.error,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    if (sinConexion) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Necesitas conexión con el servidor para cancelar.',
                        textAlign: TextAlign.center,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelar(
    BuildContext context,
    WidgetRef ref,
    Lote lote,
  ) async {
    final motivo = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoCancelarLote(codigo: lote.codigo),
    );
    if (motivo == null || !context.mounted) return;

    try {
      await ref
          .read(panelProvider.notifier)
          .cancelarLote(lote.id, motivo: motivo.trim());
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El anuncio fue cancelado.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensajeError(error))),
      );
    }
  }

  Future<void> _verFoto(
    BuildContext context,
    WidgetRef ref,
    Lote lote,
    String archivo,
  ) async {
    final url = ref
        .read(panelProvider.notifier)
        .urlFoto(lote, archivo, thumb: '1200x1200');
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        child: InteractiveViewer(
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Padding(
              padding: EdgeInsets.all(32),
              child: Icon(Icons.broken_image_outlined, size: 48),
            ),
          ),
        ),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tema.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tema.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: tema.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _FilaDato extends StatelessWidget {
  const _FilaDato({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              etiqueta,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: tema.textTheme.bodyMedium?.copyWith(
                fontWeight: destacado ? FontWeight.w700 : FontWeight.w500,
                color: destacado ? tema.colorScheme.primary : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventoTimeline extends StatelessWidget {
  const _EventoTimeline({required this.evento, required this.esUltimo});

  final EventoLote evento;
  final bool esUltimo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  color: tema.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              if (!esUltimo)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: tema.colorScheme.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: esUltimo ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          evento.estado.etiqueta,
                          style: tema.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        fechaHoraTexto(evento.fecha),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (evento.detalle.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      evento.detalle,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogoCancelarLote extends StatefulWidget {
  const _DialogoCancelarLote({required this.codigo});

  final String codigo;

  @override
  State<_DialogoCancelarLote> createState() => _DialogoCancelarLoteState();
}

class _DialogoCancelarLoteState extends State<_DialogoCancelarLote> {
  final _motivo = TextEditingController();

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancelar anuncio'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'El lote ${widget.codigo} pasará a estado cancelado. '
            'Esta acción no se puede deshacer.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _motivo,
            decoration: const InputDecoration(
              labelText: 'Motivo (opcional)',
              border: OutlineInputBorder(),
            ),
            maxLength: 200,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _motivo.text),
          child: const Text('Cancelar lote'),
        ),
      ],
    );
  }
}
