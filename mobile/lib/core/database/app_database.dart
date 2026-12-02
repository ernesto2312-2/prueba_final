import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Caché local del productor sobre SQLite (Drift).
///
/// Guarda el último dato conocido para poder consultar sin conexión. No hay
/// cola de escrituras: las altas y cancelaciones siempre viajan al servidor.

@DataClassName('ProductorFila')
class ProductoresCache extends Table {
  TextColumn get id => text()();
  TextColumn get codigo => text()();
  TextColumn get nombre => text()();
  TextColumn get telefono => text()();
  TextColumn get direccion => text().nullable()();
  RealColumn get totalAcreditado => real().withDefault(const Constant(0))();
  RealColumn get totalPagado => real().withDefault(const Constant(0))();
  RealColumn get saldoPendiente => real().withDefault(const Constant(0))();
  DateTimeColumn get actualizadoEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ProductoFila')
class ProductosCache extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  RealColumn get precioActual => real().withDefault(const Constant(0))();
  IntColumn get vidaUtilDias => integer().withDefault(const Constant(1))();
  RealColumn get existenciaTotal => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoteFila')
class LotesCache extends Table {
  TextColumn get id => text()();
  TextColumn get codigo => text()();
  TextColumn get productorId => text()();
  TextColumn get productoId => text()();
  TextColumn get estado => text()();
  RealColumn get cantidadEstimada => real().withDefault(const Constant(0))();
  TextColumn get fechaPrevista => text().nullable()();
  RealColumn get pesoBruto => real().withDefault(const Constant(0))();
  RealColumn get pesoRecipiente => real().withDefault(const Constant(0))();
  TextColumn get fechaRecepcion => text().nullable()();
  TextColumn get calidad => text().withDefault(const Constant(''))();
  RealColumn get precioKgCongelado =>
      real().withDefault(const Constant(0))();
  TextColumn get motivoRechazo => text().withDefault(const Constant(''))();
  TextColumn get fotos => text().withDefault(const Constant('[]'))();
  RealColumn get pesoNeto => real().withDefault(const Constant(0))();
  RealColumn get factorCalidad => real().withDefault(const Constant(0))();
  RealColumn get valorLote => real().withDefault(const Constant(0))();
  TextColumn get vencimiento => text().nullable()();
  RealColumn get existencia => real().withDefault(const Constant(0))();
  BoolColumn get vencido => boolean().withDefault(const Constant(false))();
  DateTimeColumn get creadoEn => dateTime().nullable()();
  DateTimeColumn get actualizadoEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EventoFila')
class EventosCache extends Table {
  TextColumn get id => text()();
  TextColumn get loteId => text()();
  TextColumn get estado => text()();
  DateTimeColumn get fecha => dateTime().nullable()();
  TextColumn get detalle => text().withDefault(const Constant(''))();
  TextColumn get origen => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PagoFila')
class PagosCache extends Table {
  TextColumn get id => text()();
  TextColumn get productorId => text()();
  RealColumn get monto => real().withDefault(const Constant(0))();
  DateTimeColumn get fecha => dateTime().nullable()();
  TextColumn get referencia => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MetadatoFila')
class MetadatosCache extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column> get primaryKey => {clave};
}

@DriftDatabase(
  tables: [
    ProductoresCache,
    ProductosCache,
    LotesCache,
    EventosCache,
    PagosCache,
    MetadatosCache,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'agro_acopio'));

  @override
  int get schemaVersion => 1;
}
