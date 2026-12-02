import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../models/domain.dart';
import '../../widgets/aviso_sin_conexion.dart';
import '../../widgets/estado_vacio.dart';
import '../../widgets/tarjeta_resumen.dart';
import '../panel/panel_controller.dart';

/// Cuenta del productor: saldos, datos de contacto y pagos recibidos.
class CuentaScreen extends ConsumerWidget {
  const CuentaScreen({super.key});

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
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: tema.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo pendiente',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: tema.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dinero(productor.saldoPendiente),
                    style: tema.textTheme.headlineMedium?.copyWith(
                      color: tema.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    productor.saldoPendiente > 0
                        ? 'El acopio aún no ha pagado este monto.'
                        : 'No tienes saldos pendientes.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TarjetaResumen(
                    titulo: 'Total acreditado',
                    valor: dinero(productor.totalAcreditado),
                    icono: Icons.trending_up,
                    color: tema.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TarjetaResumen(
                    titulo: 'Total pagado',
                    valor: dinero(productor.totalPagado),
                    icono: Icons.payments_outlined,
                    color: tema.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              'Datos de contacto',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tema.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tema.colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  _DatoContacto(
                    icono: Icons.badge_outlined,
                    etiqueta: 'Código',
                    valor: productor.codigo,
                  ),
                  _DatoContacto(
                    icono: Icons.person_outline,
                    etiqueta: 'Nombre',
                    valor: productor.nombre,
                  ),
                  _DatoContacto(
                    icono: Icons.phone_outlined,
                    etiqueta: 'Teléfono',
                    valor: productor.telefono,
                  ),
                  if (productor.direccion.trim().isNotEmpty)
                    _DatoContacto(
                      icono: Icons.location_on_outlined,
                      etiqueta: 'Dirección',
                      valor: productor.direccion,
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Pagos recibidos',
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${datos.pagos.length}',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (datos.pagos.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: EstadoVacio(
                icono: Icons.receipt_long_outlined,
                titulo: 'Sin pagos registrados',
                mensaje: 'Cuando el acopio registre un pago aparecerá aquí.',
              ),
            )
          else
            ...datos.pagos.map((pago) => _PagoTile(pago: pago)),
        ],
      ),
    );
  }
}

class _DatoContacto extends StatelessWidget {
  const _DatoContacto({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  valor,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PagoTile extends StatelessWidget {
  const _PagoTile({required this.pago});

  final Pago pago;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tema.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tema.colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tema.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.payments_outlined,
                size: 20,
                color: tema.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pago.referencia.trim().isEmpty
                        ? 'Pago de acopio'
                        : pago.referencia,
                    style: tema.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    fechaHoraTexto(pago.fecha),
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              dinero(pago.monto),
              style: tema.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: tema.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
