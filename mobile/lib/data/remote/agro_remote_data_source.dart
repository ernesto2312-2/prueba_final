import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/errores.dart';
import '../../models/domain.dart';

/// Cancela una suscripción de tiempo real.
typedef CancelarSuscripcion = Future<void> Function();

/// Fuente remota: único punto de acceso a PocketBase en la aplicación.
class AgroRemoteDataSource {
  AgroRemoteDataSource(this._pb);

  final PocketBase _pb;

  /// Tiempo máximo para las consultas de lectura.
  ///
  /// Si el servidor no responde (por ejemplo, sin conexión), el repositorio
  /// cae a la caché de Drift sin esperar el tiempo de expiración del sistema.
  static const _tiempoLimiteLectura = Duration(seconds: 6);

  Future<Productor> buscarProductor(String codigo) async {
    try {
      final registro = await _pb
          .collection('productores')
          .getFirstListItem('codigo="${_escapar(codigo)}"')
          .timeout(_tiempoLimiteLectura);
      return Productor.fromJson(registro.toJson());
    } on ClientException catch (error) {
      if (error.statusCode == 404) throw const ProductorNoEncontrado();
      rethrow;
    }
  }

  Future<Productor> obtenerProductor(String id) async {
    final registro = await _pb
        .collection('productores')
        .getOne(id)
        .timeout(_tiempoLimiteLectura);
    return Productor.fromJson(registro.toJson());
  }

  Future<List<Producto>> listarProductos() async {
    final registros = await _pb
        .collection('productos')
        .getFullList(sort: 'nombre')
        .timeout(_tiempoLimiteLectura);
    return registros
        .map((registro) => Producto.fromJson(registro.toJson()))
        .toList(growable: false);
  }

  Future<List<Lote>> listarLotes(String productorId) async {
    final registros = await _pb
        .collection('lotes')
        .getFullList(
          filter: 'productor="${_escapar(productorId)}"',
          sort: '-created',
        )
        .timeout(_tiempoLimiteLectura);
    return registros
        .map((registro) => Lote.fromJson(registro.toJson()))
        .toList(growable: false);
  }

  Future<List<Pago>> listarPagos(String productorId) async {
    final registros = await _pb
        .collection('pagos')
        .getFullList(
          filter: 'productor="${_escapar(productorId)}"',
          sort: '-fecha',
        )
        .timeout(_tiempoLimiteLectura);
    return registros
        .map((registro) => Pago.fromJson(registro.toJson()))
        .toList(growable: false);
  }

  Future<List<EventoLote>> listarEventos(String loteId) async {
    final registros = await _pb
        .collection('eventos_lote')
        .getFullList(filter: 'lote="${_escapar(loteId)}"', sort: 'fecha')
        .timeout(_tiempoLimiteLectura);
    return registros
        .map((registro) => EventoLote.fromJson(registro.toJson()))
        .toList(growable: false);
  }

  Future<Map<String, List<EventoLote>>> listarEventosDeLotes(
    Iterable<String> loteIds,
  ) async {
    final entradas = await Future.wait(
      loteIds.map((id) async => MapEntry(id, await listarEventos(id))),
    );
    return {for (final entrada in entradas) entrada.key: entrada.value};
  }

  Future<Lote> crearAnuncio({
    required String productorId,
    required String productoId,
    required double cantidadEstimada,
    required String fechaPrevista,
    List<ArchivoFoto> fotos = const [],
  }) async {
    final archivos = <http.MultipartFile>[];
    for (final foto in fotos.take(3)) {
      archivos.add(
        await http.MultipartFile.fromPath(
          'fotos',
          foto.ruta,
          filename: foto.nombre,
          contentType: _tipoImagen(foto.nombre),
        ),
      );
    }

    final registro = await _pb
        .collection('lotes')
        .create(
          body: {
            'productor': productorId,
            'producto': productoId,
            'cantidad_estimada': cantidadEstimada,
            'fecha_prevista': fechaPrevista,
          },
          files: archivos,
        );
    return Lote.fromJson(registro.toJson());
  }

  Future<void> cancelarLote(String loteId, {String motivo = ''}) async {
    await _pb.send(
      '/api/agro/lotes/${Uri.encodeComponent(loteId)}/cancelar',
      method: 'POST',
      body: {'motivo': motivo, 'origen': 'movil'},
    );
  }

  /// Escucha los cambios de los lotes del productor por SSE.
  ///
  /// Devuelve la función para cancelar la suscripción. El filtro del servidor
  /// limita los eventos y se vuelve a comprobar en el cliente por robustez.
  Future<CancelarSuscripcion> suscribirLotes(
    String productorId,
    void Function() alCambiar,
  ) {
    return _pb.collection('lotes').subscribe('*', (evento) {
      final registro = evento.record;
      if (registro != null &&
          registro.get<String>('productor') == productorId) {
        alCambiar();
      }
    }, filter: 'productor="${_escapar(productorId)}"');
  }

  String urlFoto(String loteId, String archivo, {String? thumb}) {
    final parametros = <String, dynamic>{};
    if (thumb != null && thumb.isNotEmpty) parametros['thumb'] = thumb;
    return _pb
        .buildURL(
          '/api/files/lotes/${Uri.encodeComponent(loteId)}/${Uri.encodeComponent(archivo)}',
          parametros,
        )
        .toString();
  }

  String _escapar(String valor) {
    return valor.replaceAll('\\', r'\\').replaceAll('"', r'\"');
  }

  MediaType _tipoImagen(String nombre) {
    final minuscula = nombre.toLowerCase();
    if (minuscula.endsWith('.png')) return MediaType('image', 'png');
    if (minuscula.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }
}

/// Fotografía lista para adjuntarse a un anuncio.
class ArchivoFoto {
  const ArchivoFoto({required this.ruta, required this.nombre});

  final String ruta;
  final String nombre;
}
