import 'package:flutter_test/flutter_test.dart';

import 'package:agro_acopio/core/errores.dart';
import 'package:agro_acopio/models/domain.dart';

void main() {
  test('Lote.fromJson conserva los campos calculados por PocketBase', () {
    final lote = Lote.fromJson({
      'id': 'lote-9',
      'codigo': 'LOT-00009',
      'productor': 'productor-1',
      'producto': 'producto-1',
      'estado': 'aceptado',
      'cantidad_estimada': 120.5,
      'fecha_prevista': '2026-12-10 00:00:00.000Z',
      'peso_bruto': 130,
      'peso_recipiente': 5,
      'fecha_recepcion': '2026-12-10 08:15:00.000Z',
      'calidad': 'primera',
      'precio_kg_congelado': 18.5,
      'fotos': ['foto1.jpg', 'foto2.jpg'],
      'peso_neto': 125,
      'factor_calidad': 1.1,
      'valor_lote': 2543.75,
      'vencimiento': '2027-01-09',
      'existencia': 100,
      'vencido': true,
      'created': '2026-12-01 08:00:00.000Z',
      'updated': '2026-12-10 08:15:00.000Z',
    });

    expect(lote.estado, EstadoLote.aceptado);
    expect(lote.cantidadEstimada, 120.5);
    expect(lote.fechaPrevista, '2026-12-10');
    expect(lote.fechaRecepcion, '2026-12-10');
    expect(lote.pesoNeto, 125);
    expect(lote.factorCalidad, 1.1);
    expect(lote.valorLote, 2543.75);
    expect(lote.vencimiento, '2027-01-09');
    expect(lote.vencido, isTrue);
    expect(lote.fotos, ['foto1.jpg', 'foto2.jpg']);
    expect(lote.creadoEn, isNotNull);
  });

  test('Productor.fromJson toma los saldos calculados', () {
    final productor = Productor.fromJson({
      'id': 'productor-1',
      'codigo': 'PROD-00001',
      'nombre': 'Ana Rodríguez',
      'telefono': '8888-0001',
      'direccion': 'El Roble',
      'total_acreditado': '1200.50',
      'total_pagado': 500,
      'saldo_pendiente': 700.5,
    });

    expect(productor.totalAcreditado, 1200.5);
    expect(productor.totalPagado, 500);
    expect(productor.saldoPendiente, 700.5);
  });

  test('un código inexistente produce un mensaje entendible', () {
    expect(
      mensajeError(const ProductorNoEncontrado()),
      contains('No existe un productor con ese código'),
    );
  });
}
