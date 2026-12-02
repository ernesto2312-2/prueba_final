import 'package:flutter_test/flutter_test.dart';

import 'package:agro_acopio/data/repositories/agro_repository.dart';

import 'soporte/fakes.dart';

void main() {
  test('cargar guarda en la caché y devuelve datos frescos', () async {
    final remoto = RemotoFalso();
    final local = LocalFalso();
    final repositorio = AgroRepository(remoto: remoto, local: local);

    final carga = await repositorio.cargar(productorEjemplo());

    expect(carga.desdeCache, isFalse);
    expect(carga.datos.lotes, hasLength(1));
    expect(local.guardado, isTrue);
    expect(local.cache?.productor.codigo, 'PROD-00001');
  });

  test('cargar cae a la caché cuando el servidor no responde', () async {
    final remoto = RemotoFalso(errorAlCargar: true);
    final local = LocalFalso(cache: datosEjemplo());
    final repositorio = AgroRepository(remoto: remoto, local: local);

    final carga = await repositorio.cargar(productorEjemplo());

    expect(carga.desdeCache, isTrue);
    expect(carga.datos.lotes, hasLength(1));
    expect(carga.mensaje, isNotEmpty);
  });

  test('recuperarSesion reutiliza el código guardado', () async {
    final remoto = RemotoFalso(errorAlCargar: true);
    final local = LocalFalso(codigoActivo: 'PROD-00001', cache: datosEjemplo());
    final repositorio = AgroRepository(remoto: remoto, local: local);

    final carga = await repositorio.recuperarSesion();

    expect(carga, isNotNull);
    expect(carga!.datos.productor.codigo, 'PROD-00001');
    expect(carga.desdeCache, isTrue);
  });

  test('identificar normaliza el código y lo recuerda', () async {
    final remoto = RemotoFalso();
    final local = LocalFalso();
    final repositorio = AgroRepository(remoto: remoto, local: local);

    final productor = await repositorio.identificar('  prod-00001 ');

    expect(productor.codigo, 'PROD-00001');
    expect(local.codigoActivo, 'PROD-00001');
  });

  test('identificar acepta la caché cuando no hay red', () async {
    final remoto = RemotoFalso(errorAlBuscar: true);
    final local = LocalFalso(cache: datosEjemplo());
    final repositorio = AgroRepository(remoto: remoto, local: local);

    final productor = await repositorio.identificar('prod-00001');

    expect(productor.codigo, 'PROD-00001');
    expect(local.codigoActivo, 'PROD-00001');
  });
}
