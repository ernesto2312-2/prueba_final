import '../core/formato.dart';

/// Modelos de dominio de la aplicación del productor.
///
/// Se construyen a partir de las respuestas de PocketBase y también desde las
/// filas de la caché local. Ninguna regla de negocio se decide aquí: los
/// estados, pesos, precios y saldos llegan calculados por el servidor.

enum EstadoLote {
  anunciado('anunciado', 'Anunciado'),
  recibido('recibido', 'Recibido'),
  enControl('en_control', 'En control'),
  aceptado('aceptado', 'Aceptado'),
  rechazado('rechazado', 'Rechazado'),
  cancelado('cancelado', 'Cancelado');

  const EstadoLote(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static EstadoLote desde(String? valor) {
    return values.firstWhere(
      (estado) => estado.valor == valor,
      orElse: () => EstadoLote.anunciado,
    );
  }

  bool get esFinal =>
      this == EstadoLote.aceptado ||
      this == EstadoLote.rechazado ||
      this == EstadoLote.cancelado;

  bool get enProceso => !esFinal;
}

class Productor {
  const Productor({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.telefono,
    this.direccion = '',
    this.totalAcreditado = 0,
    this.totalPagado = 0,
    this.saldoPendiente = 0,
    this.actualizadoEn,
  });

  final String id;
  final String codigo;
  final String nombre;
  final String telefono;
  final String direccion;
  final double totalAcreditado;
  final double totalPagado;
  final double saldoPendiente;
  final DateTime? actualizadoEn;

  factory Productor.fromJson(Map<String, dynamic> json) {
    return Productor(
      id: _texto(json['id']),
      codigo: _texto(json['codigo']),
      nombre: _texto(json['nombre']),
      telefono: _texto(json['telefono']),
      direccion: _texto(json['direccion']),
      totalAcreditado: _numero(json['total_acreditado']),
      totalPagado: _numero(json['total_pagado']),
      saldoPendiente: _numero(json['saldo_pendiente']),
      actualizadoEn: leerFechaHora(json['updated']),
    );
  }
}

class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.precioActual,
    required this.vidaUtilDias,
    this.existenciaTotal = 0,
  });

  final String id;
  final String nombre;
  final double precioActual;
  final int vidaUtilDias;
  final double existenciaTotal;

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: _texto(json['id']),
      nombre: _texto(json['nombre']),
      precioActual: _numero(json['precio_actual']),
      vidaUtilDias: _entero(json['vida_util_dias']),
      existenciaTotal: _numero(json['existencia_total']),
    );
  }
}

class Lote {
  const Lote({
    required this.id,
    required this.codigo,
    required this.productorId,
    required this.productoId,
    required this.estado,
    required this.cantidadEstimada,
    this.fechaPrevista,
    this.pesoBruto = 0,
    this.pesoRecipiente = 0,
    this.fechaRecepcion,
    this.calidad = '',
    this.precioKgCongelado = 0,
    this.motivoRechazo = '',
    this.fotos = const [],
    this.pesoNeto = 0,
    this.factorCalidad = 0,
    this.valorLote = 0,
    this.vencimiento,
    this.existencia = 0,
    this.vencido = false,
    this.creadoEn,
    this.actualizadoEn,
  });

  final String id;
  final String codigo;
  final String productorId;
  final String productoId;
  final EstadoLote estado;
  final double cantidadEstimada;
  final String? fechaPrevista;
  final double pesoBruto;
  final double pesoRecipiente;
  final String? fechaRecepcion;
  final String calidad;
  final double precioKgCongelado;
  final String motivoRechazo;
  final List<String> fotos;
  final double pesoNeto;
  final double factorCalidad;
  final double valorLote;
  final String? vencimiento;
  final double existencia;
  final bool vencido;
  final DateTime? creadoEn;
  final DateTime? actualizadoEn;

  bool get puedeCancelar => estado == EstadoLote.anunciado;

  bool get estaPorVencer {
    final dias = diasParaVencer(vencimiento);
    return !vencido && dias != null && dias >= 0 && dias <= 7;
  }

  factory Lote.fromJson(Map<String, dynamic> json) {
    return Lote(
      id: _texto(json['id']),
      codigo: _texto(json['codigo']),
      productorId: _texto(json['productor']),
      productoId: _texto(json['producto']),
      estado: EstadoLote.desde(_texto(json['estado'])),
      cantidadEstimada: _numero(json['cantidad_estimada']),
      fechaPrevista: leerFechaSolo(json['fecha_prevista']),
      pesoBruto: _numero(json['peso_bruto']),
      pesoRecipiente: _numero(json['peso_recipiente']),
      fechaRecepcion: leerFechaSolo(json['fecha_recepcion']),
      calidad: _texto(json['calidad']),
      precioKgCongelado: _numero(json['precio_kg_congelado']),
      motivoRechazo: _texto(json['motivo_rechazo']),
      fotos: _listaTexto(json['fotos']),
      pesoNeto: _numero(json['peso_neto']),
      factorCalidad: _numero(json['factor_calidad']),
      valorLote: _numero(json['valor_lote']),
      vencimiento: leerFechaSolo(json['vencimiento']),
      existencia: _numero(json['existencia']),
      vencido: _booleano(json['vencido']),
      creadoEn: leerFechaHora(json['created']),
      actualizadoEn: leerFechaHora(json['updated']),
    );
  }
}

class EventoLote {
  const EventoLote({
    required this.id,
    required this.loteId,
    required this.estado,
    required this.fecha,
    this.detalle = '',
    this.origen = '',
  });

  final String id;
  final String loteId;
  final EstadoLote estado;
  final DateTime? fecha;
  final String detalle;
  final String origen;

  factory EventoLote.fromJson(Map<String, dynamic> json) {
    return EventoLote(
      id: _texto(json['id']),
      loteId: _texto(json['lote']),
      estado: EstadoLote.desde(_texto(json['estado'])),
      fecha: leerFechaHora(json['fecha']),
      detalle: _texto(json['detalle']),
      origen: _texto(json['origen']),
    );
  }
}

class Pago {
  const Pago({
    required this.id,
    required this.productorId,
    required this.monto,
    required this.fecha,
    this.referencia = '',
  });

  final String id;
  final String productorId;
  final double monto;
  final DateTime? fecha;
  final String referencia;

  factory Pago.fromJson(Map<String, dynamic> json) {
    return Pago(
      id: _texto(json['id']),
      productorId: _texto(json['productor']),
      monto: _numero(json['monto']),
      fecha: leerFechaHora(json['fecha']),
      referencia: _texto(json['referencia']),
    );
  }
}

/// Conjunto de datos que consume la interfaz, venga del servidor o de Drift.
class DatosProductor {
  const DatosProductor({
    required this.productor,
    required this.productos,
    required this.lotes,
    required this.pagos,
    required this.eventos,
    this.actualizadoEn,
  });

  final Productor productor;
  final List<Producto> productos;
  final List<Lote> lotes;
  final List<Pago> pagos;
  final Map<String, List<EventoLote>> eventos;
  final DateTime? actualizadoEn;

  Lote? lotePorId(String id) {
    for (final lote in lotes) {
      if (lote.id == id) return lote;
    }
    return null;
  }

  Producto? productoPorId(String id) {
    for (final producto in productos) {
      if (producto.id == id) return producto;
    }
    return null;
  }

  List<EventoLote> eventosDe(String loteId) => eventos[loteId] ?? const [];

  int get lotesEnProceso =>
      lotes.where((lote) => lote.estado.enProceso).length;

  int get lotesAceptados =>
      lotes.where((lote) => lote.estado == EstadoLote.aceptado).length;

  int get lotesRechazados =>
      lotes.where((lote) => lote.estado == EstadoLote.rechazado).length;

  double get existenciaTotal => lotes.fold(0, (total, lote) {
        return total + (lote.estado == EstadoLote.aceptado ? lote.existencia : 0);
      });
}

/// Resultado de una carga: indica si se pudo hablar con el servidor.
class CargaDatos {
  const CargaDatos({
    required this.datos,
    required this.desdeCache,
    this.mensaje,
  });

  final DatosProductor datos;
  final bool desdeCache;
  final String? mensaje;
}

String _texto(Object? valor) => valor?.toString().trim() ?? '';

double _numero(Object? valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse(valor?.toString().replaceAll(',', '.') ?? '') ?? 0;
}

int _entero(Object? valor) {
  if (valor is num) return valor.toInt();
  return int.tryParse(valor?.toString() ?? '') ?? 0;
}

bool _booleano(Object? valor) {
  if (valor is bool) return valor;
  if (valor is num) return valor != 0;
  final texto = valor?.toString().toLowerCase();
  return texto == 'true' || texto == '1';
}

List<String> _listaTexto(Object? valor) {
  if (valor is List) {
    return valor
        .where((elemento) => elemento != null)
        .map((elemento) => elemento.toString())
        .toList(growable: false);
  }
  if (valor is String && valor.trim().isNotEmpty) return [valor];
  return const [];
}
