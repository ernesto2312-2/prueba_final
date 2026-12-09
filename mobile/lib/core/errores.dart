import 'dart:async';
import 'dart:io';

import 'package:pocketbase/pocketbase.dart';

/// El código de productor no existe en el servidor.
class ProductorNoEncontrado implements Exception {
  const ProductorNoEncontrado();
}

/// Convierte los errores del SDK y de la red en mensajes aptos para el usuario.
String mensajeError(Object error) {
  if (error is ProductorNoEncontrado) {
    return 'No existe un productor con ese código. Verifica e inténtalo de nuevo.';
  }
  if (error is ClientException) {
    if (error.statusCode == 0) {
      return 'No se pudo conectar con el servidor. Revisa la conexión e inténtalo de nuevo.';
    }
    final mensaje = error.response['message']?.toString().trim() ?? '';
    final detalles = _detalles(error.response['data']);
    if (detalles.isNotEmpty) return detalles;
    if (mensaje.isNotEmpty &&
        mensaje != 'Failed to load the requested resource.') {
      return _limpiar(mensaje);
    }
    if (error.statusCode == 404) {
      return 'No se encontró el recurso solicitado.';
    }
    return 'El servidor rechazó la operación (código ${error.statusCode}).';
  }
  if (error is SocketException) {
    return 'No se pudo conectar con el servidor. Revisa la conexión e inténtalo de nuevo.';
  }
  if (error is TimeoutException) {
    return 'El servidor tardó demasiado en responder. Inténtalo de nuevo.';
  }
  if (error is FormatException) {
    return 'El servidor devolvió datos con un formato inesperado.';
  }
  final texto = _limpiar(error.toString());
  if (texto.startsWith('Exception: ')) return texto.substring(11);
  return texto;
}

String _detalles(Object? data) {
  if (data is! Map) return '';
  for (final valor in data.values) {
    if (valor is Map) {
      final mensaje = valor['message']?.toString().trim() ?? '';
      if (mensaje.isNotEmpty) return _limpiar(mensaje);
    }
    if (valor is String && valor.trim().isNotEmpty) return _limpiar(valor);
  }
  return '';
}

String _limpiar(String texto) {
  var limpio = texto.trim();
  if (limpio.endsWith('.')) {
    limpio = limpio.substring(0, limpio.length - 1);
  }
  return limpio;
}
