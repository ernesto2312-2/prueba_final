import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/tema.dart';
import '../features/sesion/sesion_controller.dart';
import '../features/sesion/sesion_screen.dart';
import '../features/shell/shell_screen.dart';

/// Raíz de la aplicación del productor.
class AgroAcopioApp extends ConsumerWidget {
  const AgroAcopioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(temaProvider).value ?? ModoTema.sistema;
    return MaterialApp(
      title: 'AgroAcopio',
      debugShowCheckedModeBanner: false,
      theme: _construirTema(Brightness.light),
      darkTheme: _construirTema(Brightness.dark),
      themeMode: modo.modo,
      home: const _RaizSesion(),
    );
  }
}

/// Tema Material 3 con la identidad verde del centro de acopio.
///
/// La misma semilla genera una paleta legible sobre fondo claro y oscuro.
ThemeData _construirTema(Brightness brillo) {
  final colores = ColorScheme.fromSeed(
    seedColor: const Color(0xFF2E7D32),
    brightness: brillo,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: colores,
    scaffoldBackgroundColor: colores.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colores.surface,
      foregroundColor: colores.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colores.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colores.surface,
      indicatorColor: colores.primaryContainer,
      elevation: 2,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colores.inverseSurface,
      contentTextStyle: TextStyle(color: colores.onInverseSurface),
    ),
  );
}

class _RaizSesion extends ConsumerWidget {
  const _RaizSesion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);

    if (sesion.isLoading && !sesion.hasValue) {
      return const _PantallaInicio();
    }

    final productor = sesion.value?.productor;
    if (productor == null) {
      return const SesionScreen();
    }
    return const ShellScreen();
  }
}

class _PantallaInicio extends StatelessWidget {
  const _PantallaInicio();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.agriculture, size: 56, color: tema.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'AgroAcopio',
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: tema.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
