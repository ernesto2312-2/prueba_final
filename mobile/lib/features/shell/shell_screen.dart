import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errores.dart';
import '../../core/proveedores.dart';
import '../../widgets/boton_tema.dart';
import '../cuenta/cuenta_screen.dart';
import '../inicio/inicio_screen.dart';
import '../lotes/anunciar_lote_screen.dart';
import '../lotes/lotes_screen.dart';
import '../panel/panel_controller.dart';
import '../precios/precios_screen.dart';
import '../sesion/sesion_controller.dart';
import '../sesion/sesion_screen.dart';

/// Contenedor con la navegación principal del productor.
class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({super.key});

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  int _indice = 0;

  static const _titulos = ['Inicio', 'Mis lotes', 'Mi cuenta', 'Precios'];

  Future<void> _cerrarSesion() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text(
          'Volverás a la pantalla del código de productor. '
          'Los datos guardados permanecen en este teléfono.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    await ref.read(sesionProvider.notifier).salir();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(conectividadProvider, (anterior, siguiente) {
      if (anterior?.value == false && siguiente.value == true) {
        ref.read(panelProvider.notifier).recargar();
      }
    });
    final panel = ref.watch(panelProvider);
    final sesion = ref.watch(sesionProvider).value;

    if (panel.isLoading && !panel.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (panel.hasError && !panel.hasValue) {
      return Scaffold(
        appBar: AppBar(title: const Text('AgroAcopio')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48),
                const SizedBox(height: 12),
                Text(mensajeError(panel.error!), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.read(panelProvider.notifier).recargar(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
                TextButton(
                  onPressed: _cerrarSesion,
                  child: const Text('Usar otro código'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final carga = panel.value;
    final productor = carga?.datos.productor ?? sesion?.productor;
    if (productor == null) {
      return const SesionScreen();
    }

    final sinConexion = ref.watch(sinConexionProvider);
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indice]),
        actions: [
          const BotonTema(),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: panel.isLoading
                ? null
                : () => ref.read(panelProvider.notifier).recargar(),
            icon: panel.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
          PopupMenuButton<String>(
            tooltip: 'Cuenta',
            onSelected: (valor) {
              if (valor == 'salir') _cerrarSesion();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productor.nombre,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      productor.codigo,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'salir',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar sesión'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _indice,
        children: [
          InicioScreen(onVerLotes: () => setState(() => _indice = 1)),
          const LotesScreen(),
          const CuentaScreen(),
          const PreciosScreen(),
        ],
      ),
      floatingActionButton: _indice == 1
          ? FloatingActionButton.extended(
              onPressed: sinConexion
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AnunciarLoteScreen(),
                        ),
                      );
                    },
              // Material 3 no atenúa solo el FAB: con onPressed nulo seguiría
              // verde y parecería activo. Usamos los colores de deshabilitado.
              backgroundColor: sinConexion
                  ? colores.onSurface.withValues(alpha: 0.12)
                  : null,
              foregroundColor: sinConexion
                  ? colores.onSurface.withValues(alpha: 0.38)
                  : null,
              elevation: sinConexion ? 0 : null,
              tooltip: sinConexion
                  ? 'Necesitas conexión con el servidor'
                  : 'Anunciar una entrega',
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Anunciar lote'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (indice) => setState(() => _indice = indice),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Lotes',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Cuenta',
          ),
          NavigationDestination(
            icon: Icon(Icons.sell_outlined),
            selectedIcon: Icon(Icons.sell),
            label: 'Precios',
          ),
        ],
      ),
    );
  }
}
