import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:agro_acopio/app/app.dart';
import 'package:agro_acopio/core/proveedores.dart';
import 'package:agro_acopio/core/tema.dart';
import 'package:agro_acopio/models/domain.dart';

import 'soporte/fakes.dart';

Widget _app(RepositorioFalso repositorio, {LocalFalso? local}) {
  return ProviderScope(
    overrides: [
      repositorioProvider.overrideWithValue(repositorio),
      fuenteLocalProvider.overrideWithValue(local ?? LocalFalso()),
    ],
    child: const AgroAcopioApp(),
  );
}

void main() {
  testWidgets('sin sesión muestra la pantalla del código de productor', (
    tester,
  ) async {
    await tester.pumpWidget(_app(RepositorioFalso()));
    await tester.pumpAndSettle();

    expect(find.text('Código de productor'), findsOneWidget);
    expect(find.text('AgroAcopio'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
  });

  testWidgets('el código identifica al productor y abre el panel', (
    tester,
  ) async {
    final repositorio = RepositorioFalso(
      alIdentificar: (codigo) async => productorEjemplo(codigo: codigo),
      alCargar: (productor) async =>
          CargaDatos(datos: datosEjemplo(), desdeCache: false),
    );

    await tester.pumpWidget(_app(repositorio));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'PROD-00001');
    await tester.tap(find.widgetWithText(FilledButton, 'Ingresar'));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Ana'), findsOneWidget);
    expect(find.text('Saldo pendiente de pago'), findsOneWidget);
    expect(find.text('Últimos lotes'), findsOneWidget);
  });

  testWidgets('los datos en caché muestran el aviso de sin conexión', (
    tester,
  ) async {
    final repositorio = RepositorioFalso(
      alRecuperar: () async => CargaDatos(
        datos: datosEjemplo(),
        desdeCache: true,
        mensaje: 'No se pudo conectar con el servidor.',
      ),
      alCargar: (productor) async => CargaDatos(
        datos: datosEjemplo(),
        desdeCache: true,
        mensaje: 'No se pudo conectar con el servidor.',
      ),
    );

    await tester.pumpWidget(_app(repositorio));
    await tester.pumpAndSettle();

    expect(find.text('Mostrando datos guardados'), findsOneWidget);
    expect(find.text('Hola, Ana'), findsOneWidget);
  });

  testWidgets('sin conexión no se puede abrir el formulario de anuncio', (
    tester,
  ) async {
    final repositorio = RepositorioFalso(
      alRecuperar: () async =>
          CargaDatos(datos: datosEjemplo(), desdeCache: true),
      alCargar: (productor) async =>
          CargaDatos(datos: datosEjemplo(), desdeCache: true),
    );

    await tester.pumpWidget(_app(repositorio));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lotes').last);
    await tester.pumpAndSettle();

    final botonAnunciar = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton),
    );
    expect(botonAnunciar.onPressed, isNull);
    // Deshabilitado no debe conservar el verde del estado activo.
    expect(botonAnunciar.backgroundColor, isNotNull);
    expect(botonAnunciar.elevation, 0);
    expect(find.text('Producto'), findsNothing);
  });

  testWidgets('el selector de tema cambia a oscuro y guarda la preferencia', (
    tester,
  ) async {
    final local = LocalFalso();
    final repositorio = RepositorioFalso(
      alIdentificar: (codigo) async => productorEjemplo(codigo: codigo),
      alCargar: (productor) async =>
          CargaDatos(datos: datosEjemplo(), desdeCache: false),
    );

    await tester.pumpWidget(_app(repositorio, local: local));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'PROD-00001');
    await tester.tap(find.widgetWithText(FilledButton, 'Ingresar'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tema de la aplicación'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ModoTema>, 'Oscuro'),
    );
    await tester.pumpAndSettle();

    expect(local.tema, 'oscuro');
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  test('el estado del lote se interpreta desde el servidor', () {
    expect(EstadoLote.desde('en_control'), EstadoLote.enControl);
    expect(EstadoLote.desde('aceptado').esFinal, isTrue);
    expect(EstadoLote.desde('anunciado').esFinal, isFalse);
    expect(loteEjemplo(estado: EstadoLote.anunciado).puedeCancelar, isTrue);
    expect(loteEjemplo(estado: EstadoLote.recibido).puedeCancelar, isFalse);
  });
}
