import 'package:agro_acopio/data/local/agro_local_data_source.dart';
import 'package:agro_acopio/data/remote/agro_remote_data_source.dart';
import 'package:agro_acopio/data/repositories/agro_repository.dart';
import 'package:agro_acopio/models/domain.dart';

Productor productorEjemplo({String codigo = 'PROD-00001'}) => Productor(
  id: 'productor-1',
  codigo: codigo,
  nombre: 'Ana Rodríguez',
  telefono: '8888-0001',
  direccion: 'Comunidad El Roble',
  totalAcreditado: 1200,
  totalPagado: 500,
  saldoPendiente: 700,
  actualizadoEn: DateTime(2026, 12, 1, 8, 30),
);

Producto productoEjemplo() => const Producto(
  id: 'producto-1',
  nombre: 'Maíz',
  precioActual: 18,
  vidaUtilDias: 30,
  existenciaTotal: 250,
);

Lote loteEjemplo({EstadoLote estado = EstadoLote.anunciado}) => Lote(
  id: 'lote-1',
  codigo: 'LOT-00001',
  productorId: 'productor-1',
  productoId: 'producto-1',
  estado: estado,
  cantidadEstimada: 100,
  fechaPrevista: '2026-12-10',
  creadoEn: DateTime(2026, 12, 1, 8),
);

DatosProductor datosEjemplo({EstadoLote estado = EstadoLote.anunciado}) {
  final lote = loteEjemplo(estado: estado);
  return DatosProductor(
    productor: productorEjemplo(),
    productos: [productoEjemplo()],
    lotes: [lote],
    pagos: const [],
    eventos: {
      lote.id: [
        EventoLote(
          id: 'evento-1',
          loteId: lote.id,
          estado: EstadoLote.anunciado,
          fecha: DateTime(2026, 12, 1, 8),
          detalle: 'Anuncio creado desde la aplicación.',
          origen: 'movil',
        ),
      ],
    },
    actualizadoEn: DateTime(2026, 12, 1, 8, 30),
  );
}

/// Repositorio sin base de datos para pruebas de widgets.
class RepositorioFalso implements AgroRepository {
  RepositorioFalso({
    this.alRecuperar,
    this.alIdentificar,
    this.alCargar,
    this.alAnunciar,
    this.alCancelar,
  });

  Future<CargaDatos?> Function()? alRecuperar;
  Future<Productor> Function(String codigo)? alIdentificar;
  Future<CargaDatos> Function(Productor productor)? alCargar;
  Future<void> Function()? alAnunciar;
  Future<void> Function(String loteId, String motivo)? alCancelar;

  @override
  AgroLocalDataSource get local => throw UnimplementedError();

  @override
  AgroRemoteDataSource get remoto => throw UnimplementedError();

  @override
  Future<CargaDatos?> recuperarSesion() async {
    final callback = alRecuperar;
    return callback == null ? null : callback();
  }

  @override
  Future<Productor> identificar(String codigo) async {
    final callback = alIdentificar;
    if (callback == null) return productorEjemplo(codigo: codigo);
    return callback(codigo);
  }

  @override
  Future<CargaDatos> cargar(Productor productor) async {
    final callback = alCargar;
    if (callback == null) {
      return CargaDatos(datos: datosEjemplo(), desdeCache: false);
    }
    return callback(productor);
  }

  @override
  Future<CargaDatos?> leerCache(String codigo) async => null;

  @override
  Future<void> anunciar({
    required Productor productor,
    required Producto producto,
    required double cantidadEstimada,
    required String fechaPrevista,
    List<ArchivoFoto> fotos = const [],
  }) async {
    await alAnunciar?.call();
  }

  @override
  Future<void> cancelarLote(String loteId, {String motivo = ''}) async {
    await alCancelar?.call(loteId, motivo);
  }

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<CancelarSuscripcion> suscribirLotes(
    String productorId,
    void Function() alCambiar,
  ) async {
    return () async {};
  }

  @override
  String urlFoto(Lote lote, String archivo, {String? thumb}) =>
      'http://servidor/api/files/lotes/${lote.id}/$archivo';
}

/// Fuente remota controlable para pruebas del repositorio.
class RemotoFalso implements AgroRemoteDataSource {
  RemotoFalso({this.errorAlCargar = false, this.errorAlBuscar = false});

  bool errorAlCargar;
  bool errorAlBuscar;
  int anunciosCreados = 0;
  int cancelaciones = 0;

  @override
  Future<Productor> buscarProductor(String codigo) async {
    if (errorAlBuscar) throw Exception('sin red');
    return productorEjemplo(codigo: codigo);
  }

  @override
  Future<Productor> obtenerProductor(String id) async {
    if (errorAlCargar) throw Exception('sin red');
    return productorEjemplo();
  }

  @override
  Future<List<Producto>> listarProductos() async => [productoEjemplo()];

  @override
  Future<List<Lote>> listarLotes(String productorId) async => [loteEjemplo()];

  @override
  Future<List<Pago>> listarPagos(String productorId) async => const [];

  @override
  Future<List<EventoLote>> listarEventos(String loteId) async => const [];

  @override
  Future<Map<String, List<EventoLote>>> listarEventosDeLotes(
    Iterable<String> loteIds,
  ) async => {for (final id in loteIds) id: <EventoLote>[]};

  @override
  Future<Lote> crearAnuncio({
    required String productorId,
    required String productoId,
    required double cantidadEstimada,
    required String fechaPrevista,
    List<ArchivoFoto> fotos = const [],
  }) async {
    anunciosCreados++;
    return loteEjemplo();
  }

  @override
  Future<void> cancelarLote(String loteId, {String motivo = ''}) async {
    cancelaciones++;
  }

  @override
  Future<CancelarSuscripcion> suscribirLotes(
    String productorId,
    void Function() alCambiar,
  ) async {
    return () async {};
  }

  @override
  String urlFoto(String loteId, String archivo, {String? thumb}) =>
      'http://servidor/api/files/lotes/$loteId/$archivo';
}

/// Fuente local controlable para pruebas del repositorio.
class LocalFalso implements AgroLocalDataSource {
  LocalFalso({this.codigoActivo, this.cache});

  String? codigoActivo;
  DatosProductor? cache;
  bool guardado = false;
  String? tema;

  @override
  Future<String?> leerTema() async => tema;

  @override
  Future<void> guardarTema(String valor) async {
    tema = valor;
  }

  @override
  Future<void> guardarProductorActivo(String codigo) async {
    codigoActivo = codigo;
  }

  @override
  Future<String?> leerProductorActivo() async => codigoActivo;

  @override
  Future<void> limpiarProductorActivo() async {
    codigoActivo = null;
  }

  @override
  Future<void> guardarTodo({
    required Productor productor,
    required List<Producto> productos,
    required List<Lote> lotes,
    required Map<String, List<EventoLote>> eventos,
    required List<Pago> pagos,
  }) async {
    guardado = true;
    cache = DatosProductor(
      productor: productor,
      productos: productos,
      lotes: lotes,
      pagos: pagos,
      eventos: eventos,
      actualizadoEn: DateTime(2026, 12, 1, 9),
    );
  }

  @override
  Future<DatosProductor?> leerPorCodigo(String codigo) async => cache;

  @override
  Future<DatosProductor?> leerPorId(String id) async => cache;
}
