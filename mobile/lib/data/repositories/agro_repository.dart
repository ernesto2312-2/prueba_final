import '../../core/errores.dart';
import '../../models/domain.dart';
import '../local/agro_local_data_source.dart';
import '../remote/agro_remote_data_source.dart';

/// Coordina la fuente remota y la caché local.
///
/// El servidor sigue siendo la autoridad: la caché solo sirve para consultar
/// el último dato conocido cuando no hay conexión.
class AgroRepository {
  AgroRepository({required this.remoto, required this.local});

  final AgroRemoteDataSource remoto;
  final AgroLocalDataSource local;

  /// Recupera la sesión guardada y, si hay red, actualiza sus datos.
  Future<CargaDatos?> recuperarSesion() async {
    final codigo = await local.leerProductorActivo();
    if (codigo == null) return null;

    try {
      final productor = await remoto.buscarProductor(codigo);
      return await cargar(productor);
    } catch (error) {
      if (error is ProductorNoEncontrado) rethrow;
      final cache = await local.leerPorCodigo(codigo);
      if (cache == null) rethrow;
      return CargaDatos(
        datos: cache,
        desdeCache: true,
        mensaje: mensajeError(error),
      );
    }
  }

  /// Identifica al productor por su código y lo recuerda para el próximo inicio.
  ///
  /// Si el servidor no responde pero el código coincide con la última sesión
  /// guardada, se permite continuar con la caché para que el productor pueda
  /// consultar sus datos sin conexión.
  Future<Productor> identificar(String codigo) async {
    final normalizado = codigo.trim().toUpperCase();
    try {
      final productor = await remoto.buscarProductor(normalizado);
      await local.guardarProductorActivo(productor.codigo);
      return productor;
    } catch (error) {
      if (error is ProductorNoEncontrado) rethrow;
      final cache = await local.leerPorCodigo(normalizado);
      if (cache == null) rethrow;
      await local.guardarProductorActivo(cache.productor.codigo);
      return cache.productor;
    }
  }

  /// Carga el panel completo. Si falla la red, devuelve la caché si existe.
  Future<CargaDatos> cargar(Productor productor) async {
    try {
      final actualizado = await remoto.obtenerProductor(productor.id);
      final productos = await remoto.listarProductos();
      final lotes = await remoto.listarLotes(productor.id);
      final pagos = await remoto.listarPagos(productor.id);
      final eventos = await remoto.listarEventosDeLotes(
        lotes.map((lote) => lote.id),
      );

      await local.guardarTodo(
        productor: actualizado,
        productos: productos,
        lotes: lotes,
        eventos: eventos,
        pagos: pagos,
      );

      return CargaDatos(
        datos: DatosProductor(
          productor: actualizado,
          productos: productos,
          lotes: lotes,
          pagos: pagos,
          eventos: eventos,
          actualizadoEn: DateTime.now(),
        ),
        desdeCache: false,
      );
    } catch (error) {
      final cache = await local.leerPorId(productor.id);
      if (cache == null) rethrow;
      return CargaDatos(
        datos: cache,
        desdeCache: true,
        mensaje: mensajeError(error),
      );
    }
  }

  Future<CargaDatos?> leerCache(String codigo) async {
    final datos = await local.leerPorCodigo(codigo);
    if (datos == null) return null;
    return CargaDatos(datos: datos, desdeCache: true);
  }

  Future<void> anunciar({
    required Productor productor,
    required Producto producto,
    required double cantidadEstimada,
    required String fechaPrevista,
    List<ArchivoFoto> fotos = const [],
  }) async {
    await remoto.crearAnuncio(
      productorId: productor.id,
      productoId: producto.id,
      cantidadEstimada: cantidadEstimada,
      fechaPrevista: fechaPrevista,
      fotos: fotos,
    );
  }

  Future<void> cancelarLote(String loteId, {String motivo = ''}) {
    return remoto.cancelarLote(loteId, motivo: motivo);
  }

  Future<void> cerrarSesion() => local.limpiarProductorActivo();

  /// Avisa cuando cambia un lote del productor, usando el SSE de PocketBase.
  Future<CancelarSuscripcion> suscribirLotes(
    String productorId,
    void Function() alCambiar,
  ) {
    return remoto.suscribirLotes(productorId, alCambiar);
  }

  String urlFoto(Lote lote, String archivo, {String? thumb}) {
    return remoto.urlFoto(lote.id, archivo, thumb: thumb);
  }
}
