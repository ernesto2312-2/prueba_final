import 'dart:convert';

import 'package:drift/drift.dart';

import '../../models/domain.dart';
import '../../core/database/app_database.dart';

/// Fuente local: conserva el último dato conocido en Drift.
class AgroLocalDataSource {
  AgroLocalDataSource(this._db);

  final AppDatabase _db;

  static const _claveProductorActivo = 'productor_activo';
  static const _claveUltimaSincronizacion = 'ultima_sincronizacion';
  static const _claveTema = 'tema';

  Future<void> guardarProductorActivo(String codigo) async {
    await _db
        .into(_db.metadatosCache)
        .insertOnConflictUpdate(
          MetadatosCacheCompanion.insert(
            clave: _claveProductorActivo,
            valor: codigo,
          ),
        );
  }

  Future<String?> leerProductorActivo() async {
    final fila =
        await (_db.select(_db.metadatosCache)
              ..where((tabla) => tabla.clave.equals(_claveProductorActivo)))
            .getSingleOrNull();
    final valor = fila?.valor.trim();
    return valor == null || valor.isEmpty ? null : valor;
  }

  Future<void> limpiarProductorActivo() async {
    await (_db.delete(
      _db.metadatosCache,
    )..where((tabla) => tabla.clave.equals(_claveProductorActivo))).go();
  }

  Future<String?> leerTema() async {
    final fila = await (_db.select(
      _db.metadatosCache,
    )..where((tabla) => tabla.clave.equals(_claveTema))).getSingleOrNull();
    return fila?.valor;
  }

  Future<void> guardarTema(String valor) async {
    await _db
        .into(_db.metadatosCache)
        .insertOnConflictUpdate(
          MetadatosCacheCompanion.insert(clave: _claveTema, valor: valor),
        );
  }

  Future<void> guardarTodo({
    required Productor productor,
    required List<Producto> productos,
    required List<Lote> lotes,
    required Map<String, List<EventoLote>> eventos,
    required List<Pago> pagos,
  }) async {
    await _db.transaction(() async {
      // La app mantiene una sola sesión de productor; al sincronizar se
      // reemplaza la caché anterior para no mezclar datos de códigos distintos.
      await _db.delete(_db.productoresCache).go();
      await _db
          .into(_db.productoresCache)
          .insertOnConflictUpdate(_companionProductor(productor));

      await _db.delete(_db.productosCache).go();
      if (productos.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.productosCache,
            productos.map(_companionProducto).toList(growable: false),
          );
        });
      }

      await _db.delete(_db.eventosCache).go();
      await _db.delete(_db.lotesCache).go();
      if (lotes.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.lotesCache,
            lotes.map(_companionLote).toList(growable: false),
          );
        });
      }

      final eventosPlanos = eventos.values.expand((lista) => lista).toList();
      if (eventosPlanos.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.eventosCache,
            eventosPlanos.map(_companionEvento).toList(growable: false),
          );
        });
      }

      await _db.delete(_db.pagosCache).go();
      if (pagos.isNotEmpty) {
        await _db.batch((batch) {
          batch.insertAll(
            _db.pagosCache,
            pagos.map(_companionPago).toList(growable: false),
          );
        });
      }

      await _db
          .into(_db.metadatosCache)
          .insertOnConflictUpdate(
            MetadatosCacheCompanion.insert(
              clave: _claveUltimaSincronizacion,
              valor: DateTime.now().toUtc().toIso8601String(),
            ),
          );
    });
  }

  Future<DatosProductor?> leerPorCodigo(String codigo) async {
    final productor = await (_db.select(
      _db.productoresCache,
    )..where((tabla) => tabla.codigo.equals(codigo))).getSingleOrNull();
    if (productor == null) return null;
    return _leerConProductor(productor);
  }

  Future<DatosProductor?> leerPorId(String id) async {
    final productor = await (_db.select(
      _db.productoresCache,
    )..where((tabla) => tabla.id.equals(id))).getSingleOrNull();
    if (productor == null) return null;
    return _leerConProductor(productor);
  }

  Future<DatosProductor?> _leerConProductor(ProductorFila productor) async {
    final productos = await (_db.select(
      _db.productosCache,
    )..orderBy([(tabla) => OrderingTerm.asc(tabla.nombre)])).get();
    final lotes =
        await (_db.select(_db.lotesCache)
              ..where((tabla) => tabla.productorId.equals(productor.id))
              ..orderBy([(tabla) => OrderingTerm.desc(tabla.creadoEn)]))
            .get();
    final pagos =
        await (_db.select(_db.pagosCache)
              ..where((tabla) => tabla.productorId.equals(productor.id))
              ..orderBy([(tabla) => OrderingTerm.desc(tabla.fecha)]))
            .get();
    final eventos = await (_db.select(
      _db.eventosCache,
    )..orderBy([(tabla) => OrderingTerm.asc(tabla.fecha)])).get();

    final eventosPorLote = <String, List<EventoLote>>{};
    for (final fila in eventos) {
      eventosPorLote.putIfAbsent(fila.loteId, () => []).add(_evento(fila));
    }

    final meta =
        await (_db.select(
              _db.metadatosCache,
            )..where((tabla) => tabla.clave.equals(_claveUltimaSincronizacion)))
            .getSingleOrNull();

    return DatosProductor(
      productor: _productor(productor),
      productos: productos.map(_producto).toList(growable: false),
      lotes: lotes.map(_lote).toList(growable: false),
      pagos: pagos.map(_pago).toList(growable: false),
      eventos: eventosPorLote,
      actualizadoEn: DateTime.tryParse(meta?.valor ?? ''),
    );
  }

  ProductoresCacheCompanion _companionProductor(Productor productor) {
    return ProductoresCacheCompanion.insert(
      id: productor.id,
      codigo: productor.codigo,
      nombre: productor.nombre,
      telefono: productor.telefono,
      direccion: Value(
        productor.direccion.isEmpty ? null : productor.direccion,
      ),
      totalAcreditado: Value(productor.totalAcreditado),
      totalPagado: Value(productor.totalPagado),
      saldoPendiente: Value(productor.saldoPendiente),
      actualizadoEn: Value(productor.actualizadoEn ?? DateTime.now()),
    );
  }

  ProductosCacheCompanion _companionProducto(Producto producto) {
    return ProductosCacheCompanion.insert(
      id: producto.id,
      nombre: producto.nombre,
      precioActual: Value(producto.precioActual),
      vidaUtilDias: Value(producto.vidaUtilDias),
      existenciaTotal: Value(producto.existenciaTotal),
    );
  }

  LotesCacheCompanion _companionLote(Lote lote) {
    return LotesCacheCompanion.insert(
      id: lote.id,
      codigo: lote.codigo,
      productorId: lote.productorId,
      productoId: lote.productoId,
      estado: lote.estado.valor,
      cantidadEstimada: Value(lote.cantidadEstimada),
      fechaPrevista: Value(lote.fechaPrevista),
      pesoBruto: Value(lote.pesoBruto),
      pesoRecipiente: Value(lote.pesoRecipiente),
      fechaRecepcion: Value(lote.fechaRecepcion),
      calidad: Value(lote.calidad),
      precioKgCongelado: Value(lote.precioKgCongelado),
      motivoRechazo: Value(lote.motivoRechazo),
      fotos: Value(jsonEncode(lote.fotos)),
      pesoNeto: Value(lote.pesoNeto),
      factorCalidad: Value(lote.factorCalidad),
      valorLote: Value(lote.valorLote),
      vencimiento: Value(lote.vencimiento),
      existencia: Value(lote.existencia),
      vencido: Value(lote.vencido),
      creadoEn: Value(lote.creadoEn),
      actualizadoEn: Value(lote.actualizadoEn),
    );
  }

  EventosCacheCompanion _companionEvento(EventoLote evento) {
    return EventosCacheCompanion.insert(
      id: evento.id,
      loteId: evento.loteId,
      estado: evento.estado.valor,
      fecha: Value(evento.fecha),
      detalle: Value(evento.detalle),
      origen: Value(evento.origen),
    );
  }

  PagosCacheCompanion _companionPago(Pago pago) {
    return PagosCacheCompanion.insert(
      id: pago.id,
      productorId: pago.productorId,
      monto: Value(pago.monto),
      fecha: Value(pago.fecha),
      referencia: Value(pago.referencia),
    );
  }

  Productor _productor(ProductorFila fila) {
    return Productor(
      id: fila.id,
      codigo: fila.codigo,
      nombre: fila.nombre,
      telefono: fila.telefono,
      direccion: fila.direccion ?? '',
      totalAcreditado: fila.totalAcreditado,
      totalPagado: fila.totalPagado,
      saldoPendiente: fila.saldoPendiente,
      actualizadoEn: fila.actualizadoEn,
    );
  }

  Producto _producto(ProductoFila fila) {
    return Producto(
      id: fila.id,
      nombre: fila.nombre,
      precioActual: fila.precioActual,
      vidaUtilDias: fila.vidaUtilDias,
      existenciaTotal: fila.existenciaTotal,
    );
  }

  Lote _lote(LoteFila fila) {
    return Lote(
      id: fila.id,
      codigo: fila.codigo,
      productorId: fila.productorId,
      productoId: fila.productoId,
      estado: EstadoLote.desde(fila.estado),
      cantidadEstimada: fila.cantidadEstimada,
      fechaPrevista: fila.fechaPrevista,
      pesoBruto: fila.pesoBruto,
      pesoRecipiente: fila.pesoRecipiente,
      fechaRecepcion: fila.fechaRecepcion,
      calidad: fila.calidad,
      precioKgCongelado: fila.precioKgCongelado,
      motivoRechazo: fila.motivoRechazo,
      fotos: _leerFotos(fila.fotos),
      pesoNeto: fila.pesoNeto,
      factorCalidad: fila.factorCalidad,
      valorLote: fila.valorLote,
      vencimiento: fila.vencimiento,
      existencia: fila.existencia,
      vencido: fila.vencido,
      creadoEn: fila.creadoEn,
      actualizadoEn: fila.actualizadoEn,
    );
  }

  EventoLote _evento(EventoFila fila) {
    return EventoLote(
      id: fila.id,
      loteId: fila.loteId,
      estado: EstadoLote.desde(fila.estado),
      fecha: fila.fecha,
      detalle: fila.detalle,
      origen: fila.origen,
    );
  }

  Pago _pago(PagoFila fila) {
    return Pago(
      id: fila.id,
      productorId: fila.productorId,
      monto: fila.monto,
      fecha: fila.fecha,
      referencia: fila.referencia,
    );
  }

  List<String> _leerFotos(String texto) {
    try {
      final datos = jsonDecode(texto);
      if (datos is List) {
        return datos.map((elemento) => elemento.toString()).toList();
      }
    } on FormatException {
      // El texto no es JSON válido; se ignora la caché de fotografías.
    }
    return const [];
  }
}
