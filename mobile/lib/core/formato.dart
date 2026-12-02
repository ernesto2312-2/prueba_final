import 'package:intl/intl.dart';

/// Utilidades de presentación compartidas por las pantallas.
///
/// Los importes se muestran en córdobas (NIO), igual que en el panel web.
final NumberFormat _moneda = NumberFormat.currency(
  locale: 'es_NI',
  symbol: r'C$',
  decimalDigits: 2,
);

final NumberFormat _numero = NumberFormat('#,##0.##', 'es_NI');

final DateFormat _fecha = DateFormat('dd/MM/yyyy');
final DateFormat _fechaIso = DateFormat('yyyy-MM-dd');
final DateFormat _fechaHora = DateFormat('dd/MM/yyyy HH:mm');

String dinero(num? valor) => _moneda.format(valor ?? 0);

String kilos(num? valor) => '${_numero.format(valor ?? 0)} kg';

String numero(num? valor) => _numero.format(valor ?? 0);

String fechaTexto(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return '—';
  final soloFecha = texto.length >= 10 ? texto.substring(0, 10) : texto;
  final fecha = DateTime.tryParse(soloFecha);
  if (fecha == null) return soloFecha;
  return _fecha.format(fecha);
}

String fechaHoraTexto(DateTime? valor) {
  if (valor == null) return '—';
  return _fechaHora.format(valor.toLocal());
}

String fechaDiaTexto(DateTime? valor) {
  if (valor == null) return '—';
  return _fecha.format(valor.toLocal());
}

DateTime? leerFechaHora(Object? valor) {
  if (valor is DateTime) return valor;
  final texto = valor?.toString().trim() ?? '';
  if (texto.isEmpty) return null;
  return DateTime.tryParse(texto.replaceFirst(' ', 'T'));
}

/// Normaliza una fecha del servidor (`YYYY-MM-DD ...`) a `YYYY-MM-DD`.
String? leerFechaSolo(Object? valor) {
  final texto = valor?.toString().trim() ?? '';
  if (texto.length < 10) return null;
  final candidata = texto.substring(0, 10);
  return DateTime.tryParse(candidata) == null ? null : candidata;
}

/// Días que faltan para el vencimiento; negativo si ya venció.
int? diasParaVencer(String? vencimiento) {
  final texto = vencimiento?.trim() ?? '';
  if (texto.length < 10) return null;
  final fin = DateTime.tryParse(texto.substring(0, 10));
  if (fin == null) return null;
  final ahora = DateTime.now();
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  return fin.difference(hoy).inDays;
}

String estadoLegible(String? estado) {
  return (estado ?? '').replaceAll('_', ' ').trim();
}

String fechaHoyIso() => _fechaIso.format(DateTime.now());
