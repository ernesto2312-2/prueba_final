// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductoresCacheTable extends ProductoresCache
    with TableInfo<$ProductoresCacheTable, ProductorFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductoresCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefonoMeta = const VerificationMeta(
    'telefono',
  );
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
    'telefono',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _direccionMeta = const VerificationMeta(
    'direccion',
  );
  @override
  late final GeneratedColumn<String> direccion = GeneratedColumn<String>(
    'direccion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalAcreditadoMeta = const VerificationMeta(
    'totalAcreditado',
  );
  @override
  late final GeneratedColumn<double> totalAcreditado = GeneratedColumn<double>(
    'total_acreditado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPagadoMeta = const VerificationMeta(
    'totalPagado',
  );
  @override
  late final GeneratedColumn<double> totalPagado = GeneratedColumn<double>(
    'total_pagado',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _saldoPendienteMeta = const VerificationMeta(
    'saldoPendiente',
  );
  @override
  late final GeneratedColumn<double> saldoPendiente = GeneratedColumn<double>(
    'saldo_pendiente',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    codigo,
    nombre,
    telefono,
    direccion,
    totalAcreditado,
    totalPagado,
    saldoPendiente,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productores_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductorFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('codigo')) {
      context.handle(
        _codigoMeta,
        codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta),
      );
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(
        _telefonoMeta,
        telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta),
      );
    } else if (isInserting) {
      context.missing(_telefonoMeta);
    }
    if (data.containsKey('direccion')) {
      context.handle(
        _direccionMeta,
        direccion.isAcceptableOrUnknown(data['direccion']!, _direccionMeta),
      );
    }
    if (data.containsKey('total_acreditado')) {
      context.handle(
        _totalAcreditadoMeta,
        totalAcreditado.isAcceptableOrUnknown(
          data['total_acreditado']!,
          _totalAcreditadoMeta,
        ),
      );
    }
    if (data.containsKey('total_pagado')) {
      context.handle(
        _totalPagadoMeta,
        totalPagado.isAcceptableOrUnknown(
          data['total_pagado']!,
          _totalPagadoMeta,
        ),
      );
    }
    if (data.containsKey('saldo_pendiente')) {
      context.handle(
        _saldoPendienteMeta,
        saldoPendiente.isAcceptableOrUnknown(
          data['saldo_pendiente']!,
          _saldoPendienteMeta,
        ),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductorFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductorFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      telefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefono'],
      )!,
      direccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion'],
      ),
      totalAcreditado: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_acreditado'],
      )!,
      totalPagado: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_pagado'],
      )!,
      saldoPendiente: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saldo_pendiente'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      ),
    );
  }

  @override
  $ProductoresCacheTable createAlias(String alias) {
    return $ProductoresCacheTable(attachedDatabase, alias);
  }
}

class ProductorFila extends DataClass implements Insertable<ProductorFila> {
  final String id;
  final String codigo;
  final String nombre;
  final String telefono;
  final String? direccion;
  final double totalAcreditado;
  final double totalPagado;
  final double saldoPendiente;
  final DateTime? actualizadoEn;
  const ProductorFila({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.telefono,
    this.direccion,
    required this.totalAcreditado,
    required this.totalPagado,
    required this.saldoPendiente,
    this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['codigo'] = Variable<String>(codigo);
    map['nombre'] = Variable<String>(nombre);
    map['telefono'] = Variable<String>(telefono);
    if (!nullToAbsent || direccion != null) {
      map['direccion'] = Variable<String>(direccion);
    }
    map['total_acreditado'] = Variable<double>(totalAcreditado);
    map['total_pagado'] = Variable<double>(totalPagado);
    map['saldo_pendiente'] = Variable<double>(saldoPendiente);
    if (!nullToAbsent || actualizadoEn != null) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    }
    return map;
  }

  ProductoresCacheCompanion toCompanion(bool nullToAbsent) {
    return ProductoresCacheCompanion(
      id: Value(id),
      codigo: Value(codigo),
      nombre: Value(nombre),
      telefono: Value(telefono),
      direccion: direccion == null && nullToAbsent
          ? const Value.absent()
          : Value(direccion),
      totalAcreditado: Value(totalAcreditado),
      totalPagado: Value(totalPagado),
      saldoPendiente: Value(saldoPendiente),
      actualizadoEn: actualizadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(actualizadoEn),
    );
  }

  factory ProductorFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductorFila(
      id: serializer.fromJson<String>(json['id']),
      codigo: serializer.fromJson<String>(json['codigo']),
      nombre: serializer.fromJson<String>(json['nombre']),
      telefono: serializer.fromJson<String>(json['telefono']),
      direccion: serializer.fromJson<String?>(json['direccion']),
      totalAcreditado: serializer.fromJson<double>(json['totalAcreditado']),
      totalPagado: serializer.fromJson<double>(json['totalPagado']),
      saldoPendiente: serializer.fromJson<double>(json['saldoPendiente']),
      actualizadoEn: serializer.fromJson<DateTime?>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'codigo': serializer.toJson<String>(codigo),
      'nombre': serializer.toJson<String>(nombre),
      'telefono': serializer.toJson<String>(telefono),
      'direccion': serializer.toJson<String?>(direccion),
      'totalAcreditado': serializer.toJson<double>(totalAcreditado),
      'totalPagado': serializer.toJson<double>(totalPagado),
      'saldoPendiente': serializer.toJson<double>(saldoPendiente),
      'actualizadoEn': serializer.toJson<DateTime?>(actualizadoEn),
    };
  }

  ProductorFila copyWith({
    String? id,
    String? codigo,
    String? nombre,
    String? telefono,
    Value<String?> direccion = const Value.absent(),
    double? totalAcreditado,
    double? totalPagado,
    double? saldoPendiente,
    Value<DateTime?> actualizadoEn = const Value.absent(),
  }) => ProductorFila(
    id: id ?? this.id,
    codigo: codigo ?? this.codigo,
    nombre: nombre ?? this.nombre,
    telefono: telefono ?? this.telefono,
    direccion: direccion.present ? direccion.value : this.direccion,
    totalAcreditado: totalAcreditado ?? this.totalAcreditado,
    totalPagado: totalPagado ?? this.totalPagado,
    saldoPendiente: saldoPendiente ?? this.saldoPendiente,
    actualizadoEn: actualizadoEn.present
        ? actualizadoEn.value
        : this.actualizadoEn,
  );
  ProductorFila copyWithCompanion(ProductoresCacheCompanion data) {
    return ProductorFila(
      id: data.id.present ? data.id.value : this.id,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      direccion: data.direccion.present ? data.direccion.value : this.direccion,
      totalAcreditado: data.totalAcreditado.present
          ? data.totalAcreditado.value
          : this.totalAcreditado,
      totalPagado: data.totalPagado.present
          ? data.totalPagado.value
          : this.totalPagado,
      saldoPendiente: data.saldoPendiente.present
          ? data.saldoPendiente.value
          : this.saldoPendiente,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductorFila(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('totalAcreditado: $totalAcreditado, ')
          ..write('totalPagado: $totalPagado, ')
          ..write('saldoPendiente: $saldoPendiente, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    codigo,
    nombre,
    telefono,
    direccion,
    totalAcreditado,
    totalPagado,
    saldoPendiente,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductorFila &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.nombre == this.nombre &&
          other.telefono == this.telefono &&
          other.direccion == this.direccion &&
          other.totalAcreditado == this.totalAcreditado &&
          other.totalPagado == this.totalPagado &&
          other.saldoPendiente == this.saldoPendiente &&
          other.actualizadoEn == this.actualizadoEn);
}

class ProductoresCacheCompanion extends UpdateCompanion<ProductorFila> {
  final Value<String> id;
  final Value<String> codigo;
  final Value<String> nombre;
  final Value<String> telefono;
  final Value<String?> direccion;
  final Value<double> totalAcreditado;
  final Value<double> totalPagado;
  final Value<double> saldoPendiente;
  final Value<DateTime?> actualizadoEn;
  final Value<int> rowid;
  const ProductoresCacheCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.nombre = const Value.absent(),
    this.telefono = const Value.absent(),
    this.direccion = const Value.absent(),
    this.totalAcreditado = const Value.absent(),
    this.totalPagado = const Value.absent(),
    this.saldoPendiente = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductoresCacheCompanion.insert({
    required String id,
    required String codigo,
    required String nombre,
    required String telefono,
    this.direccion = const Value.absent(),
    this.totalAcreditado = const Value.absent(),
    this.totalPagado = const Value.absent(),
    this.saldoPendiente = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       codigo = Value(codigo),
       nombre = Value(nombre),
       telefono = Value(telefono);
  static Insertable<ProductorFila> custom({
    Expression<String>? id,
    Expression<String>? codigo,
    Expression<String>? nombre,
    Expression<String>? telefono,
    Expression<String>? direccion,
    Expression<double>? totalAcreditado,
    Expression<double>? totalPagado,
    Expression<double>? saldoPendiente,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (codigo != null) 'codigo': codigo,
      if (nombre != null) 'nombre': nombre,
      if (telefono != null) 'telefono': telefono,
      if (direccion != null) 'direccion': direccion,
      if (totalAcreditado != null) 'total_acreditado': totalAcreditado,
      if (totalPagado != null) 'total_pagado': totalPagado,
      if (saldoPendiente != null) 'saldo_pendiente': saldoPendiente,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductoresCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? codigo,
    Value<String>? nombre,
    Value<String>? telefono,
    Value<String?>? direccion,
    Value<double>? totalAcreditado,
    Value<double>? totalPagado,
    Value<double>? saldoPendiente,
    Value<DateTime?>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return ProductoresCacheCompanion(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      totalAcreditado: totalAcreditado ?? this.totalAcreditado,
      totalPagado: totalPagado ?? this.totalPagado,
      saldoPendiente: saldoPendiente ?? this.saldoPendiente,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (direccion.present) {
      map['direccion'] = Variable<String>(direccion.value);
    }
    if (totalAcreditado.present) {
      map['total_acreditado'] = Variable<double>(totalAcreditado.value);
    }
    if (totalPagado.present) {
      map['total_pagado'] = Variable<double>(totalPagado.value);
    }
    if (saldoPendiente.present) {
      map['saldo_pendiente'] = Variable<double>(saldoPendiente.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductoresCacheCompanion(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('totalAcreditado: $totalAcreditado, ')
          ..write('totalPagado: $totalPagado, ')
          ..write('saldoPendiente: $saldoPendiente, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductosCacheTable extends ProductosCache
    with TableInfo<$ProductosCacheTable, ProductoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductosCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precioActualMeta = const VerificationMeta(
    'precioActual',
  );
  @override
  late final GeneratedColumn<double> precioActual = GeneratedColumn<double>(
    'precio_actual',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _vidaUtilDiasMeta = const VerificationMeta(
    'vidaUtilDias',
  );
  @override
  late final GeneratedColumn<int> vidaUtilDias = GeneratedColumn<int>(
    'vida_util_dias',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _existenciaTotalMeta = const VerificationMeta(
    'existenciaTotal',
  );
  @override
  late final GeneratedColumn<double> existenciaTotal = GeneratedColumn<double>(
    'existencia_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    precioActual,
    vidaUtilDias,
    existenciaTotal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('precio_actual')) {
      context.handle(
        _precioActualMeta,
        precioActual.isAcceptableOrUnknown(
          data['precio_actual']!,
          _precioActualMeta,
        ),
      );
    }
    if (data.containsKey('vida_util_dias')) {
      context.handle(
        _vidaUtilDiasMeta,
        vidaUtilDias.isAcceptableOrUnknown(
          data['vida_util_dias']!,
          _vidaUtilDiasMeta,
        ),
      );
    }
    if (data.containsKey('existencia_total')) {
      context.handle(
        _existenciaTotalMeta,
        existenciaTotal.isAcceptableOrUnknown(
          data['existencia_total']!,
          _existenciaTotalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductoFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      precioActual: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}precio_actual'],
      )!,
      vidaUtilDias: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vida_util_dias'],
      )!,
      existenciaTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}existencia_total'],
      )!,
    );
  }

  @override
  $ProductosCacheTable createAlias(String alias) {
    return $ProductosCacheTable(attachedDatabase, alias);
  }
}

class ProductoFila extends DataClass implements Insertable<ProductoFila> {
  final String id;
  final String nombre;
  final double precioActual;
  final int vidaUtilDias;
  final double existenciaTotal;
  const ProductoFila({
    required this.id,
    required this.nombre,
    required this.precioActual,
    required this.vidaUtilDias,
    required this.existenciaTotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['precio_actual'] = Variable<double>(precioActual);
    map['vida_util_dias'] = Variable<int>(vidaUtilDias);
    map['existencia_total'] = Variable<double>(existenciaTotal);
    return map;
  }

  ProductosCacheCompanion toCompanion(bool nullToAbsent) {
    return ProductosCacheCompanion(
      id: Value(id),
      nombre: Value(nombre),
      precioActual: Value(precioActual),
      vidaUtilDias: Value(vidaUtilDias),
      existenciaTotal: Value(existenciaTotal),
    );
  }

  factory ProductoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductoFila(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      precioActual: serializer.fromJson<double>(json['precioActual']),
      vidaUtilDias: serializer.fromJson<int>(json['vidaUtilDias']),
      existenciaTotal: serializer.fromJson<double>(json['existenciaTotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'precioActual': serializer.toJson<double>(precioActual),
      'vidaUtilDias': serializer.toJson<int>(vidaUtilDias),
      'existenciaTotal': serializer.toJson<double>(existenciaTotal),
    };
  }

  ProductoFila copyWith({
    String? id,
    String? nombre,
    double? precioActual,
    int? vidaUtilDias,
    double? existenciaTotal,
  }) => ProductoFila(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    precioActual: precioActual ?? this.precioActual,
    vidaUtilDias: vidaUtilDias ?? this.vidaUtilDias,
    existenciaTotal: existenciaTotal ?? this.existenciaTotal,
  );
  ProductoFila copyWithCompanion(ProductosCacheCompanion data) {
    return ProductoFila(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      precioActual: data.precioActual.present
          ? data.precioActual.value
          : this.precioActual,
      vidaUtilDias: data.vidaUtilDias.present
          ? data.vidaUtilDias.value
          : this.vidaUtilDias,
      existenciaTotal: data.existenciaTotal.present
          ? data.existenciaTotal.value
          : this.existenciaTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductoFila(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('precioActual: $precioActual, ')
          ..write('vidaUtilDias: $vidaUtilDias, ')
          ..write('existenciaTotal: $existenciaTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, precioActual, vidaUtilDias, existenciaTotal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductoFila &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.precioActual == this.precioActual &&
          other.vidaUtilDias == this.vidaUtilDias &&
          other.existenciaTotal == this.existenciaTotal);
}

class ProductosCacheCompanion extends UpdateCompanion<ProductoFila> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<double> precioActual;
  final Value<int> vidaUtilDias;
  final Value<double> existenciaTotal;
  final Value<int> rowid;
  const ProductosCacheCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.precioActual = const Value.absent(),
    this.vidaUtilDias = const Value.absent(),
    this.existenciaTotal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductosCacheCompanion.insert({
    required String id,
    required String nombre,
    this.precioActual = const Value.absent(),
    this.vidaUtilDias = const Value.absent(),
    this.existenciaTotal = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre);
  static Insertable<ProductoFila> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<double>? precioActual,
    Expression<int>? vidaUtilDias,
    Expression<double>? existenciaTotal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (precioActual != null) 'precio_actual': precioActual,
      if (vidaUtilDias != null) 'vida_util_dias': vidaUtilDias,
      if (existenciaTotal != null) 'existencia_total': existenciaTotal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductosCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<double>? precioActual,
    Value<int>? vidaUtilDias,
    Value<double>? existenciaTotal,
    Value<int>? rowid,
  }) {
    return ProductosCacheCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      precioActual: precioActual ?? this.precioActual,
      vidaUtilDias: vidaUtilDias ?? this.vidaUtilDias,
      existenciaTotal: existenciaTotal ?? this.existenciaTotal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (precioActual.present) {
      map['precio_actual'] = Variable<double>(precioActual.value);
    }
    if (vidaUtilDias.present) {
      map['vida_util_dias'] = Variable<int>(vidaUtilDias.value);
    }
    if (existenciaTotal.present) {
      map['existencia_total'] = Variable<double>(existenciaTotal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductosCacheCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('precioActual: $precioActual, ')
          ..write('vidaUtilDias: $vidaUtilDias, ')
          ..write('existenciaTotal: $existenciaTotal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LotesCacheTable extends LotesCache
    with TableInfo<$LotesCacheTable, LoteFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotesCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
    'codigo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productorIdMeta = const VerificationMeta(
    'productorId',
  );
  @override
  late final GeneratedColumn<String> productorId = GeneratedColumn<String>(
    'productor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  @override
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cantidadEstimadaMeta = const VerificationMeta(
    'cantidadEstimada',
  );
  @override
  late final GeneratedColumn<double> cantidadEstimada = GeneratedColumn<double>(
    'cantidad_estimada',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fechaPrevistaMeta = const VerificationMeta(
    'fechaPrevista',
  );
  @override
  late final GeneratedColumn<String> fechaPrevista = GeneratedColumn<String>(
    'fecha_prevista',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesoBrutoMeta = const VerificationMeta(
    'pesoBruto',
  );
  @override
  late final GeneratedColumn<double> pesoBruto = GeneratedColumn<double>(
    'peso_bruto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pesoRecipienteMeta = const VerificationMeta(
    'pesoRecipiente',
  );
  @override
  late final GeneratedColumn<double> pesoRecipiente = GeneratedColumn<double>(
    'peso_recipiente',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fechaRecepcionMeta = const VerificationMeta(
    'fechaRecepcion',
  );
  @override
  late final GeneratedColumn<String> fechaRecepcion = GeneratedColumn<String>(
    'fecha_recepcion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calidadMeta = const VerificationMeta(
    'calidad',
  );
  @override
  late final GeneratedColumn<String> calidad = GeneratedColumn<String>(
    'calidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _precioKgCongeladoMeta = const VerificationMeta(
    'precioKgCongelado',
  );
  @override
  late final GeneratedColumn<double> precioKgCongelado =
      GeneratedColumn<double>(
        'precio_kg_congelado',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _motivoRechazoMeta = const VerificationMeta(
    'motivoRechazo',
  );
  @override
  late final GeneratedColumn<String> motivoRechazo = GeneratedColumn<String>(
    'motivo_rechazo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fotosMeta = const VerificationMeta('fotos');
  @override
  late final GeneratedColumn<String> fotos = GeneratedColumn<String>(
    'fotos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _pesoNetoMeta = const VerificationMeta(
    'pesoNeto',
  );
  @override
  late final GeneratedColumn<double> pesoNeto = GeneratedColumn<double>(
    'peso_neto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _factorCalidadMeta = const VerificationMeta(
    'factorCalidad',
  );
  @override
  late final GeneratedColumn<double> factorCalidad = GeneratedColumn<double>(
    'factor_calidad',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _valorLoteMeta = const VerificationMeta(
    'valorLote',
  );
  @override
  late final GeneratedColumn<double> valorLote = GeneratedColumn<double>(
    'valor_lote',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _vencimientoMeta = const VerificationMeta(
    'vencimiento',
  );
  @override
  late final GeneratedColumn<String> vencimiento = GeneratedColumn<String>(
    'vencimiento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _existenciaMeta = const VerificationMeta(
    'existencia',
  );
  @override
  late final GeneratedColumn<double> existencia = GeneratedColumn<double>(
    'existencia',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _vencidoMeta = const VerificationMeta(
    'vencido',
  );
  @override
  late final GeneratedColumn<bool> vencido = GeneratedColumn<bool>(
    'vencido',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vencido" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    codigo,
    productorId,
    productoId,
    estado,
    cantidadEstimada,
    fechaPrevista,
    pesoBruto,
    pesoRecipiente,
    fechaRecepcion,
    calidad,
    precioKgCongelado,
    motivoRechazo,
    fotos,
    pesoNeto,
    factorCalidad,
    valorLote,
    vencimiento,
    existencia,
    vencido,
    creadoEn,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lotes_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoteFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('codigo')) {
      context.handle(
        _codigoMeta,
        codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta),
      );
    } else if (isInserting) {
      context.missing(_codigoMeta);
    }
    if (data.containsKey('productor_id')) {
      context.handle(
        _productorIdMeta,
        productorId.isAcceptableOrUnknown(
          data['productor_id']!,
          _productorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productorIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    } else if (isInserting) {
      context.missing(_estadoMeta);
    }
    if (data.containsKey('cantidad_estimada')) {
      context.handle(
        _cantidadEstimadaMeta,
        cantidadEstimada.isAcceptableOrUnknown(
          data['cantidad_estimada']!,
          _cantidadEstimadaMeta,
        ),
      );
    }
    if (data.containsKey('fecha_prevista')) {
      context.handle(
        _fechaPrevistaMeta,
        fechaPrevista.isAcceptableOrUnknown(
          data['fecha_prevista']!,
          _fechaPrevistaMeta,
        ),
      );
    }
    if (data.containsKey('peso_bruto')) {
      context.handle(
        _pesoBrutoMeta,
        pesoBruto.isAcceptableOrUnknown(data['peso_bruto']!, _pesoBrutoMeta),
      );
    }
    if (data.containsKey('peso_recipiente')) {
      context.handle(
        _pesoRecipienteMeta,
        pesoRecipiente.isAcceptableOrUnknown(
          data['peso_recipiente']!,
          _pesoRecipienteMeta,
        ),
      );
    }
    if (data.containsKey('fecha_recepcion')) {
      context.handle(
        _fechaRecepcionMeta,
        fechaRecepcion.isAcceptableOrUnknown(
          data['fecha_recepcion']!,
          _fechaRecepcionMeta,
        ),
      );
    }
    if (data.containsKey('calidad')) {
      context.handle(
        _calidadMeta,
        calidad.isAcceptableOrUnknown(data['calidad']!, _calidadMeta),
      );
    }
    if (data.containsKey('precio_kg_congelado')) {
      context.handle(
        _precioKgCongeladoMeta,
        precioKgCongelado.isAcceptableOrUnknown(
          data['precio_kg_congelado']!,
          _precioKgCongeladoMeta,
        ),
      );
    }
    if (data.containsKey('motivo_rechazo')) {
      context.handle(
        _motivoRechazoMeta,
        motivoRechazo.isAcceptableOrUnknown(
          data['motivo_rechazo']!,
          _motivoRechazoMeta,
        ),
      );
    }
    if (data.containsKey('fotos')) {
      context.handle(
        _fotosMeta,
        fotos.isAcceptableOrUnknown(data['fotos']!, _fotosMeta),
      );
    }
    if (data.containsKey('peso_neto')) {
      context.handle(
        _pesoNetoMeta,
        pesoNeto.isAcceptableOrUnknown(data['peso_neto']!, _pesoNetoMeta),
      );
    }
    if (data.containsKey('factor_calidad')) {
      context.handle(
        _factorCalidadMeta,
        factorCalidad.isAcceptableOrUnknown(
          data['factor_calidad']!,
          _factorCalidadMeta,
        ),
      );
    }
    if (data.containsKey('valor_lote')) {
      context.handle(
        _valorLoteMeta,
        valorLote.isAcceptableOrUnknown(data['valor_lote']!, _valorLoteMeta),
      );
    }
    if (data.containsKey('vencimiento')) {
      context.handle(
        _vencimientoMeta,
        vencimiento.isAcceptableOrUnknown(
          data['vencimiento']!,
          _vencimientoMeta,
        ),
      );
    }
    if (data.containsKey('existencia')) {
      context.handle(
        _existenciaMeta,
        existencia.isAcceptableOrUnknown(data['existencia']!, _existenciaMeta),
      );
    }
    if (data.containsKey('vencido')) {
      context.handle(
        _vencidoMeta,
        vencido.isAcceptableOrUnknown(data['vencido']!, _vencidoMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoteFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoteFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      codigo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo'],
      )!,
      productorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}productor_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      cantidadEstimada: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cantidad_estimada'],
      )!,
      fechaPrevista: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_prevista'],
      ),
      pesoBruto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso_bruto'],
      )!,
      pesoRecipiente: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso_recipiente'],
      )!,
      fechaRecepcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_recepcion'],
      ),
      calidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calidad'],
      )!,
      precioKgCongelado: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}precio_kg_congelado'],
      )!,
      motivoRechazo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_rechazo'],
      )!,
      fotos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fotos'],
      )!,
      pesoNeto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso_neto'],
      )!,
      factorCalidad: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}factor_calidad'],
      )!,
      valorLote: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valor_lote'],
      )!,
      vencimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vencimiento'],
      ),
      existencia: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}existencia'],
      )!,
      vencido: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vencido'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      ),
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      ),
    );
  }

  @override
  $LotesCacheTable createAlias(String alias) {
    return $LotesCacheTable(attachedDatabase, alias);
  }
}

class LoteFila extends DataClass implements Insertable<LoteFila> {
  final String id;
  final String codigo;
  final String productorId;
  final String productoId;
  final String estado;
  final double cantidadEstimada;
  final String? fechaPrevista;
  final double pesoBruto;
  final double pesoRecipiente;
  final String? fechaRecepcion;
  final String calidad;
  final double precioKgCongelado;
  final String motivoRechazo;
  final String fotos;
  final double pesoNeto;
  final double factorCalidad;
  final double valorLote;
  final String? vencimiento;
  final double existencia;
  final bool vencido;
  final DateTime? creadoEn;
  final DateTime? actualizadoEn;
  const LoteFila({
    required this.id,
    required this.codigo,
    required this.productorId,
    required this.productoId,
    required this.estado,
    required this.cantidadEstimada,
    this.fechaPrevista,
    required this.pesoBruto,
    required this.pesoRecipiente,
    this.fechaRecepcion,
    required this.calidad,
    required this.precioKgCongelado,
    required this.motivoRechazo,
    required this.fotos,
    required this.pesoNeto,
    required this.factorCalidad,
    required this.valorLote,
    this.vencimiento,
    required this.existencia,
    required this.vencido,
    this.creadoEn,
    this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['codigo'] = Variable<String>(codigo);
    map['productor_id'] = Variable<String>(productorId);
    map['producto_id'] = Variable<String>(productoId);
    map['estado'] = Variable<String>(estado);
    map['cantidad_estimada'] = Variable<double>(cantidadEstimada);
    if (!nullToAbsent || fechaPrevista != null) {
      map['fecha_prevista'] = Variable<String>(fechaPrevista);
    }
    map['peso_bruto'] = Variable<double>(pesoBruto);
    map['peso_recipiente'] = Variable<double>(pesoRecipiente);
    if (!nullToAbsent || fechaRecepcion != null) {
      map['fecha_recepcion'] = Variable<String>(fechaRecepcion);
    }
    map['calidad'] = Variable<String>(calidad);
    map['precio_kg_congelado'] = Variable<double>(precioKgCongelado);
    map['motivo_rechazo'] = Variable<String>(motivoRechazo);
    map['fotos'] = Variable<String>(fotos);
    map['peso_neto'] = Variable<double>(pesoNeto);
    map['factor_calidad'] = Variable<double>(factorCalidad);
    map['valor_lote'] = Variable<double>(valorLote);
    if (!nullToAbsent || vencimiento != null) {
      map['vencimiento'] = Variable<String>(vencimiento);
    }
    map['existencia'] = Variable<double>(existencia);
    map['vencido'] = Variable<bool>(vencido);
    if (!nullToAbsent || creadoEn != null) {
      map['creado_en'] = Variable<DateTime>(creadoEn);
    }
    if (!nullToAbsent || actualizadoEn != null) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    }
    return map;
  }

  LotesCacheCompanion toCompanion(bool nullToAbsent) {
    return LotesCacheCompanion(
      id: Value(id),
      codigo: Value(codigo),
      productorId: Value(productorId),
      productoId: Value(productoId),
      estado: Value(estado),
      cantidadEstimada: Value(cantidadEstimada),
      fechaPrevista: fechaPrevista == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaPrevista),
      pesoBruto: Value(pesoBruto),
      pesoRecipiente: Value(pesoRecipiente),
      fechaRecepcion: fechaRecepcion == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaRecepcion),
      calidad: Value(calidad),
      precioKgCongelado: Value(precioKgCongelado),
      motivoRechazo: Value(motivoRechazo),
      fotos: Value(fotos),
      pesoNeto: Value(pesoNeto),
      factorCalidad: Value(factorCalidad),
      valorLote: Value(valorLote),
      vencimiento: vencimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(vencimiento),
      existencia: Value(existencia),
      vencido: Value(vencido),
      creadoEn: creadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(creadoEn),
      actualizadoEn: actualizadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(actualizadoEn),
    );
  }

  factory LoteFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoteFila(
      id: serializer.fromJson<String>(json['id']),
      codigo: serializer.fromJson<String>(json['codigo']),
      productorId: serializer.fromJson<String>(json['productorId']),
      productoId: serializer.fromJson<String>(json['productoId']),
      estado: serializer.fromJson<String>(json['estado']),
      cantidadEstimada: serializer.fromJson<double>(json['cantidadEstimada']),
      fechaPrevista: serializer.fromJson<String?>(json['fechaPrevista']),
      pesoBruto: serializer.fromJson<double>(json['pesoBruto']),
      pesoRecipiente: serializer.fromJson<double>(json['pesoRecipiente']),
      fechaRecepcion: serializer.fromJson<String?>(json['fechaRecepcion']),
      calidad: serializer.fromJson<String>(json['calidad']),
      precioKgCongelado: serializer.fromJson<double>(json['precioKgCongelado']),
      motivoRechazo: serializer.fromJson<String>(json['motivoRechazo']),
      fotos: serializer.fromJson<String>(json['fotos']),
      pesoNeto: serializer.fromJson<double>(json['pesoNeto']),
      factorCalidad: serializer.fromJson<double>(json['factorCalidad']),
      valorLote: serializer.fromJson<double>(json['valorLote']),
      vencimiento: serializer.fromJson<String?>(json['vencimiento']),
      existencia: serializer.fromJson<double>(json['existencia']),
      vencido: serializer.fromJson<bool>(json['vencido']),
      creadoEn: serializer.fromJson<DateTime?>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime?>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'codigo': serializer.toJson<String>(codigo),
      'productorId': serializer.toJson<String>(productorId),
      'productoId': serializer.toJson<String>(productoId),
      'estado': serializer.toJson<String>(estado),
      'cantidadEstimada': serializer.toJson<double>(cantidadEstimada),
      'fechaPrevista': serializer.toJson<String?>(fechaPrevista),
      'pesoBruto': serializer.toJson<double>(pesoBruto),
      'pesoRecipiente': serializer.toJson<double>(pesoRecipiente),
      'fechaRecepcion': serializer.toJson<String?>(fechaRecepcion),
      'calidad': serializer.toJson<String>(calidad),
      'precioKgCongelado': serializer.toJson<double>(precioKgCongelado),
      'motivoRechazo': serializer.toJson<String>(motivoRechazo),
      'fotos': serializer.toJson<String>(fotos),
      'pesoNeto': serializer.toJson<double>(pesoNeto),
      'factorCalidad': serializer.toJson<double>(factorCalidad),
      'valorLote': serializer.toJson<double>(valorLote),
      'vencimiento': serializer.toJson<String?>(vencimiento),
      'existencia': serializer.toJson<double>(existencia),
      'vencido': serializer.toJson<bool>(vencido),
      'creadoEn': serializer.toJson<DateTime?>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime?>(actualizadoEn),
    };
  }

  LoteFila copyWith({
    String? id,
    String? codigo,
    String? productorId,
    String? productoId,
    String? estado,
    double? cantidadEstimada,
    Value<String?> fechaPrevista = const Value.absent(),
    double? pesoBruto,
    double? pesoRecipiente,
    Value<String?> fechaRecepcion = const Value.absent(),
    String? calidad,
    double? precioKgCongelado,
    String? motivoRechazo,
    String? fotos,
    double? pesoNeto,
    double? factorCalidad,
    double? valorLote,
    Value<String?> vencimiento = const Value.absent(),
    double? existencia,
    bool? vencido,
    Value<DateTime?> creadoEn = const Value.absent(),
    Value<DateTime?> actualizadoEn = const Value.absent(),
  }) => LoteFila(
    id: id ?? this.id,
    codigo: codigo ?? this.codigo,
    productorId: productorId ?? this.productorId,
    productoId: productoId ?? this.productoId,
    estado: estado ?? this.estado,
    cantidadEstimada: cantidadEstimada ?? this.cantidadEstimada,
    fechaPrevista: fechaPrevista.present
        ? fechaPrevista.value
        : this.fechaPrevista,
    pesoBruto: pesoBruto ?? this.pesoBruto,
    pesoRecipiente: pesoRecipiente ?? this.pesoRecipiente,
    fechaRecepcion: fechaRecepcion.present
        ? fechaRecepcion.value
        : this.fechaRecepcion,
    calidad: calidad ?? this.calidad,
    precioKgCongelado: precioKgCongelado ?? this.precioKgCongelado,
    motivoRechazo: motivoRechazo ?? this.motivoRechazo,
    fotos: fotos ?? this.fotos,
    pesoNeto: pesoNeto ?? this.pesoNeto,
    factorCalidad: factorCalidad ?? this.factorCalidad,
    valorLote: valorLote ?? this.valorLote,
    vencimiento: vencimiento.present ? vencimiento.value : this.vencimiento,
    existencia: existencia ?? this.existencia,
    vencido: vencido ?? this.vencido,
    creadoEn: creadoEn.present ? creadoEn.value : this.creadoEn,
    actualizadoEn: actualizadoEn.present
        ? actualizadoEn.value
        : this.actualizadoEn,
  );
  LoteFila copyWithCompanion(LotesCacheCompanion data) {
    return LoteFila(
      id: data.id.present ? data.id.value : this.id,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      productorId: data.productorId.present
          ? data.productorId.value
          : this.productorId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      estado: data.estado.present ? data.estado.value : this.estado,
      cantidadEstimada: data.cantidadEstimada.present
          ? data.cantidadEstimada.value
          : this.cantidadEstimada,
      fechaPrevista: data.fechaPrevista.present
          ? data.fechaPrevista.value
          : this.fechaPrevista,
      pesoBruto: data.pesoBruto.present ? data.pesoBruto.value : this.pesoBruto,
      pesoRecipiente: data.pesoRecipiente.present
          ? data.pesoRecipiente.value
          : this.pesoRecipiente,
      fechaRecepcion: data.fechaRecepcion.present
          ? data.fechaRecepcion.value
          : this.fechaRecepcion,
      calidad: data.calidad.present ? data.calidad.value : this.calidad,
      precioKgCongelado: data.precioKgCongelado.present
          ? data.precioKgCongelado.value
          : this.precioKgCongelado,
      motivoRechazo: data.motivoRechazo.present
          ? data.motivoRechazo.value
          : this.motivoRechazo,
      fotos: data.fotos.present ? data.fotos.value : this.fotos,
      pesoNeto: data.pesoNeto.present ? data.pesoNeto.value : this.pesoNeto,
      factorCalidad: data.factorCalidad.present
          ? data.factorCalidad.value
          : this.factorCalidad,
      valorLote: data.valorLote.present ? data.valorLote.value : this.valorLote,
      vencimiento: data.vencimiento.present
          ? data.vencimiento.value
          : this.vencimiento,
      existencia: data.existencia.present
          ? data.existencia.value
          : this.existencia,
      vencido: data.vencido.present ? data.vencido.value : this.vencido,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoteFila(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('productorId: $productorId, ')
          ..write('productoId: $productoId, ')
          ..write('estado: $estado, ')
          ..write('cantidadEstimada: $cantidadEstimada, ')
          ..write('fechaPrevista: $fechaPrevista, ')
          ..write('pesoBruto: $pesoBruto, ')
          ..write('pesoRecipiente: $pesoRecipiente, ')
          ..write('fechaRecepcion: $fechaRecepcion, ')
          ..write('calidad: $calidad, ')
          ..write('precioKgCongelado: $precioKgCongelado, ')
          ..write('motivoRechazo: $motivoRechazo, ')
          ..write('fotos: $fotos, ')
          ..write('pesoNeto: $pesoNeto, ')
          ..write('factorCalidad: $factorCalidad, ')
          ..write('valorLote: $valorLote, ')
          ..write('vencimiento: $vencimiento, ')
          ..write('existencia: $existencia, ')
          ..write('vencido: $vencido, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    codigo,
    productorId,
    productoId,
    estado,
    cantidadEstimada,
    fechaPrevista,
    pesoBruto,
    pesoRecipiente,
    fechaRecepcion,
    calidad,
    precioKgCongelado,
    motivoRechazo,
    fotos,
    pesoNeto,
    factorCalidad,
    valorLote,
    vencimiento,
    existencia,
    vencido,
    creadoEn,
    actualizadoEn,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoteFila &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.productorId == this.productorId &&
          other.productoId == this.productoId &&
          other.estado == this.estado &&
          other.cantidadEstimada == this.cantidadEstimada &&
          other.fechaPrevista == this.fechaPrevista &&
          other.pesoBruto == this.pesoBruto &&
          other.pesoRecipiente == this.pesoRecipiente &&
          other.fechaRecepcion == this.fechaRecepcion &&
          other.calidad == this.calidad &&
          other.precioKgCongelado == this.precioKgCongelado &&
          other.motivoRechazo == this.motivoRechazo &&
          other.fotos == this.fotos &&
          other.pesoNeto == this.pesoNeto &&
          other.factorCalidad == this.factorCalidad &&
          other.valorLote == this.valorLote &&
          other.vencimiento == this.vencimiento &&
          other.existencia == this.existencia &&
          other.vencido == this.vencido &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn);
}

class LotesCacheCompanion extends UpdateCompanion<LoteFila> {
  final Value<String> id;
  final Value<String> codigo;
  final Value<String> productorId;
  final Value<String> productoId;
  final Value<String> estado;
  final Value<double> cantidadEstimada;
  final Value<String?> fechaPrevista;
  final Value<double> pesoBruto;
  final Value<double> pesoRecipiente;
  final Value<String?> fechaRecepcion;
  final Value<String> calidad;
  final Value<double> precioKgCongelado;
  final Value<String> motivoRechazo;
  final Value<String> fotos;
  final Value<double> pesoNeto;
  final Value<double> factorCalidad;
  final Value<double> valorLote;
  final Value<String?> vencimiento;
  final Value<double> existencia;
  final Value<bool> vencido;
  final Value<DateTime?> creadoEn;
  final Value<DateTime?> actualizadoEn;
  final Value<int> rowid;
  const LotesCacheCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.productorId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.estado = const Value.absent(),
    this.cantidadEstimada = const Value.absent(),
    this.fechaPrevista = const Value.absent(),
    this.pesoBruto = const Value.absent(),
    this.pesoRecipiente = const Value.absent(),
    this.fechaRecepcion = const Value.absent(),
    this.calidad = const Value.absent(),
    this.precioKgCongelado = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
    this.fotos = const Value.absent(),
    this.pesoNeto = const Value.absent(),
    this.factorCalidad = const Value.absent(),
    this.valorLote = const Value.absent(),
    this.vencimiento = const Value.absent(),
    this.existencia = const Value.absent(),
    this.vencido = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotesCacheCompanion.insert({
    required String id,
    required String codigo,
    required String productorId,
    required String productoId,
    required String estado,
    this.cantidadEstimada = const Value.absent(),
    this.fechaPrevista = const Value.absent(),
    this.pesoBruto = const Value.absent(),
    this.pesoRecipiente = const Value.absent(),
    this.fechaRecepcion = const Value.absent(),
    this.calidad = const Value.absent(),
    this.precioKgCongelado = const Value.absent(),
    this.motivoRechazo = const Value.absent(),
    this.fotos = const Value.absent(),
    this.pesoNeto = const Value.absent(),
    this.factorCalidad = const Value.absent(),
    this.valorLote = const Value.absent(),
    this.vencimiento = const Value.absent(),
    this.existencia = const Value.absent(),
    this.vencido = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       codigo = Value(codigo),
       productorId = Value(productorId),
       productoId = Value(productoId),
       estado = Value(estado);
  static Insertable<LoteFila> custom({
    Expression<String>? id,
    Expression<String>? codigo,
    Expression<String>? productorId,
    Expression<String>? productoId,
    Expression<String>? estado,
    Expression<double>? cantidadEstimada,
    Expression<String>? fechaPrevista,
    Expression<double>? pesoBruto,
    Expression<double>? pesoRecipiente,
    Expression<String>? fechaRecepcion,
    Expression<String>? calidad,
    Expression<double>? precioKgCongelado,
    Expression<String>? motivoRechazo,
    Expression<String>? fotos,
    Expression<double>? pesoNeto,
    Expression<double>? factorCalidad,
    Expression<double>? valorLote,
    Expression<String>? vencimiento,
    Expression<double>? existencia,
    Expression<bool>? vencido,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (codigo != null) 'codigo': codigo,
      if (productorId != null) 'productor_id': productorId,
      if (productoId != null) 'producto_id': productoId,
      if (estado != null) 'estado': estado,
      if (cantidadEstimada != null) 'cantidad_estimada': cantidadEstimada,
      if (fechaPrevista != null) 'fecha_prevista': fechaPrevista,
      if (pesoBruto != null) 'peso_bruto': pesoBruto,
      if (pesoRecipiente != null) 'peso_recipiente': pesoRecipiente,
      if (fechaRecepcion != null) 'fecha_recepcion': fechaRecepcion,
      if (calidad != null) 'calidad': calidad,
      if (precioKgCongelado != null) 'precio_kg_congelado': precioKgCongelado,
      if (motivoRechazo != null) 'motivo_rechazo': motivoRechazo,
      if (fotos != null) 'fotos': fotos,
      if (pesoNeto != null) 'peso_neto': pesoNeto,
      if (factorCalidad != null) 'factor_calidad': factorCalidad,
      if (valorLote != null) 'valor_lote': valorLote,
      if (vencimiento != null) 'vencimiento': vencimiento,
      if (existencia != null) 'existencia': existencia,
      if (vencido != null) 'vencido': vencido,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotesCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? codigo,
    Value<String>? productorId,
    Value<String>? productoId,
    Value<String>? estado,
    Value<double>? cantidadEstimada,
    Value<String?>? fechaPrevista,
    Value<double>? pesoBruto,
    Value<double>? pesoRecipiente,
    Value<String?>? fechaRecepcion,
    Value<String>? calidad,
    Value<double>? precioKgCongelado,
    Value<String>? motivoRechazo,
    Value<String>? fotos,
    Value<double>? pesoNeto,
    Value<double>? factorCalidad,
    Value<double>? valorLote,
    Value<String?>? vencimiento,
    Value<double>? existencia,
    Value<bool>? vencido,
    Value<DateTime?>? creadoEn,
    Value<DateTime?>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return LotesCacheCompanion(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      productorId: productorId ?? this.productorId,
      productoId: productoId ?? this.productoId,
      estado: estado ?? this.estado,
      cantidadEstimada: cantidadEstimada ?? this.cantidadEstimada,
      fechaPrevista: fechaPrevista ?? this.fechaPrevista,
      pesoBruto: pesoBruto ?? this.pesoBruto,
      pesoRecipiente: pesoRecipiente ?? this.pesoRecipiente,
      fechaRecepcion: fechaRecepcion ?? this.fechaRecepcion,
      calidad: calidad ?? this.calidad,
      precioKgCongelado: precioKgCongelado ?? this.precioKgCongelado,
      motivoRechazo: motivoRechazo ?? this.motivoRechazo,
      fotos: fotos ?? this.fotos,
      pesoNeto: pesoNeto ?? this.pesoNeto,
      factorCalidad: factorCalidad ?? this.factorCalidad,
      valorLote: valorLote ?? this.valorLote,
      vencimiento: vencimiento ?? this.vencimiento,
      existencia: existencia ?? this.existencia,
      vencido: vencido ?? this.vencido,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (productorId.present) {
      map['productor_id'] = Variable<String>(productorId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (cantidadEstimada.present) {
      map['cantidad_estimada'] = Variable<double>(cantidadEstimada.value);
    }
    if (fechaPrevista.present) {
      map['fecha_prevista'] = Variable<String>(fechaPrevista.value);
    }
    if (pesoBruto.present) {
      map['peso_bruto'] = Variable<double>(pesoBruto.value);
    }
    if (pesoRecipiente.present) {
      map['peso_recipiente'] = Variable<double>(pesoRecipiente.value);
    }
    if (fechaRecepcion.present) {
      map['fecha_recepcion'] = Variable<String>(fechaRecepcion.value);
    }
    if (calidad.present) {
      map['calidad'] = Variable<String>(calidad.value);
    }
    if (precioKgCongelado.present) {
      map['precio_kg_congelado'] = Variable<double>(precioKgCongelado.value);
    }
    if (motivoRechazo.present) {
      map['motivo_rechazo'] = Variable<String>(motivoRechazo.value);
    }
    if (fotos.present) {
      map['fotos'] = Variable<String>(fotos.value);
    }
    if (pesoNeto.present) {
      map['peso_neto'] = Variable<double>(pesoNeto.value);
    }
    if (factorCalidad.present) {
      map['factor_calidad'] = Variable<double>(factorCalidad.value);
    }
    if (valorLote.present) {
      map['valor_lote'] = Variable<double>(valorLote.value);
    }
    if (vencimiento.present) {
      map['vencimiento'] = Variable<String>(vencimiento.value);
    }
    if (existencia.present) {
      map['existencia'] = Variable<double>(existencia.value);
    }
    if (vencido.present) {
      map['vencido'] = Variable<bool>(vencido.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotesCacheCompanion(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('productorId: $productorId, ')
          ..write('productoId: $productoId, ')
          ..write('estado: $estado, ')
          ..write('cantidadEstimada: $cantidadEstimada, ')
          ..write('fechaPrevista: $fechaPrevista, ')
          ..write('pesoBruto: $pesoBruto, ')
          ..write('pesoRecipiente: $pesoRecipiente, ')
          ..write('fechaRecepcion: $fechaRecepcion, ')
          ..write('calidad: $calidad, ')
          ..write('precioKgCongelado: $precioKgCongelado, ')
          ..write('motivoRechazo: $motivoRechazo, ')
          ..write('fotos: $fotos, ')
          ..write('pesoNeto: $pesoNeto, ')
          ..write('factorCalidad: $factorCalidad, ')
          ..write('valorLote: $valorLote, ')
          ..write('vencimiento: $vencimiento, ')
          ..write('existencia: $existencia, ')
          ..write('vencido: $vencido, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventosCacheTable extends EventosCache
    with TableInfo<$EventosCacheTable, EventoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<String> loteId = GeneratedColumn<String>(
    'lote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detalleMeta = const VerificationMeta(
    'detalle',
  );
  @override
  late final GeneratedColumn<String> detalle = GeneratedColumn<String>(
    'detalle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _origenMeta = const VerificationMeta('origen');
  @override
  late final GeneratedColumn<String> origen = GeneratedColumn<String>(
    'origen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loteId,
    estado,
    fecha,
    detalle,
    origen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lote_id')) {
      context.handle(
        _loteIdMeta,
        loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loteIdMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    } else if (isInserting) {
      context.missing(_estadoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('detalle')) {
      context.handle(
        _detalleMeta,
        detalle.isAcceptableOrUnknown(data['detalle']!, _detalleMeta),
      );
    }
    if (data.containsKey('origen')) {
      context.handle(
        _origenMeta,
        origen.isAcceptableOrUnknown(data['origen']!, _origenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventoFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      loteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lote_id'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      ),
      detalle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detalle'],
      )!,
      origen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origen'],
      )!,
    );
  }

  @override
  $EventosCacheTable createAlias(String alias) {
    return $EventosCacheTable(attachedDatabase, alias);
  }
}

class EventoFila extends DataClass implements Insertable<EventoFila> {
  final String id;
  final String loteId;
  final String estado;
  final DateTime? fecha;
  final String detalle;
  final String origen;
  const EventoFila({
    required this.id,
    required this.loteId,
    required this.estado,
    this.fecha,
    required this.detalle,
    required this.origen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lote_id'] = Variable<String>(loteId);
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || fecha != null) {
      map['fecha'] = Variable<DateTime>(fecha);
    }
    map['detalle'] = Variable<String>(detalle);
    map['origen'] = Variable<String>(origen);
    return map;
  }

  EventosCacheCompanion toCompanion(bool nullToAbsent) {
    return EventosCacheCompanion(
      id: Value(id),
      loteId: Value(loteId),
      estado: Value(estado),
      fecha: fecha == null && nullToAbsent
          ? const Value.absent()
          : Value(fecha),
      detalle: Value(detalle),
      origen: Value(origen),
    );
  }

  factory EventoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventoFila(
      id: serializer.fromJson<String>(json['id']),
      loteId: serializer.fromJson<String>(json['loteId']),
      estado: serializer.fromJson<String>(json['estado']),
      fecha: serializer.fromJson<DateTime?>(json['fecha']),
      detalle: serializer.fromJson<String>(json['detalle']),
      origen: serializer.fromJson<String>(json['origen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'loteId': serializer.toJson<String>(loteId),
      'estado': serializer.toJson<String>(estado),
      'fecha': serializer.toJson<DateTime?>(fecha),
      'detalle': serializer.toJson<String>(detalle),
      'origen': serializer.toJson<String>(origen),
    };
  }

  EventoFila copyWith({
    String? id,
    String? loteId,
    String? estado,
    Value<DateTime?> fecha = const Value.absent(),
    String? detalle,
    String? origen,
  }) => EventoFila(
    id: id ?? this.id,
    loteId: loteId ?? this.loteId,
    estado: estado ?? this.estado,
    fecha: fecha.present ? fecha.value : this.fecha,
    detalle: detalle ?? this.detalle,
    origen: origen ?? this.origen,
  );
  EventoFila copyWithCompanion(EventosCacheCompanion data) {
    return EventoFila(
      id: data.id.present ? data.id.value : this.id,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
      estado: data.estado.present ? data.estado.value : this.estado,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      detalle: data.detalle.present ? data.detalle.value : this.detalle,
      origen: data.origen.present ? data.origen.value : this.origen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventoFila(')
          ..write('id: $id, ')
          ..write('loteId: $loteId, ')
          ..write('estado: $estado, ')
          ..write('fecha: $fecha, ')
          ..write('detalle: $detalle, ')
          ..write('origen: $origen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, loteId, estado, fecha, detalle, origen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventoFila &&
          other.id == this.id &&
          other.loteId == this.loteId &&
          other.estado == this.estado &&
          other.fecha == this.fecha &&
          other.detalle == this.detalle &&
          other.origen == this.origen);
}

class EventosCacheCompanion extends UpdateCompanion<EventoFila> {
  final Value<String> id;
  final Value<String> loteId;
  final Value<String> estado;
  final Value<DateTime?> fecha;
  final Value<String> detalle;
  final Value<String> origen;
  final Value<int> rowid;
  const EventosCacheCompanion({
    this.id = const Value.absent(),
    this.loteId = const Value.absent(),
    this.estado = const Value.absent(),
    this.fecha = const Value.absent(),
    this.detalle = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventosCacheCompanion.insert({
    required String id,
    required String loteId,
    required String estado,
    this.fecha = const Value.absent(),
    this.detalle = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       loteId = Value(loteId),
       estado = Value(estado);
  static Insertable<EventoFila> custom({
    Expression<String>? id,
    Expression<String>? loteId,
    Expression<String>? estado,
    Expression<DateTime>? fecha,
    Expression<String>? detalle,
    Expression<String>? origen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loteId != null) 'lote_id': loteId,
      if (estado != null) 'estado': estado,
      if (fecha != null) 'fecha': fecha,
      if (detalle != null) 'detalle': detalle,
      if (origen != null) 'origen': origen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventosCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? loteId,
    Value<String>? estado,
    Value<DateTime?>? fecha,
    Value<String>? detalle,
    Value<String>? origen,
    Value<int>? rowid,
  }) {
    return EventosCacheCompanion(
      id: id ?? this.id,
      loteId: loteId ?? this.loteId,
      estado: estado ?? this.estado,
      fecha: fecha ?? this.fecha,
      detalle: detalle ?? this.detalle,
      origen: origen ?? this.origen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<String>(loteId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (detalle.present) {
      map['detalle'] = Variable<String>(detalle.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(origen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosCacheCompanion(')
          ..write('id: $id, ')
          ..write('loteId: $loteId, ')
          ..write('estado: $estado, ')
          ..write('fecha: $fecha, ')
          ..write('detalle: $detalle, ')
          ..write('origen: $origen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagosCacheTable extends PagosCache
    with TableInfo<$PagosCacheTable, PagoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagosCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productorIdMeta = const VerificationMeta(
    'productorId',
  );
  @override
  late final GeneratedColumn<String> productorId = GeneratedColumn<String>(
    'productor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
    'monto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenciaMeta = const VerificationMeta(
    'referencia',
  );
  @override
  late final GeneratedColumn<String> referencia = GeneratedColumn<String>(
    'referencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productorId,
    monto,
    fecha,
    referencia,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagos_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<PagoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('productor_id')) {
      context.handle(
        _productorIdMeta,
        productorId.isAcceptableOrUnknown(
          data['productor_id']!,
          _productorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productorIdMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('referencia')) {
      context.handle(
        _referenciaMeta,
        referencia.isAcceptableOrUnknown(data['referencia']!, _referenciaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagoFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}productor_id'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      ),
      referencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referencia'],
      )!,
    );
  }

  @override
  $PagosCacheTable createAlias(String alias) {
    return $PagosCacheTable(attachedDatabase, alias);
  }
}

class PagoFila extends DataClass implements Insertable<PagoFila> {
  final String id;
  final String productorId;
  final double monto;
  final DateTime? fecha;
  final String referencia;
  const PagoFila({
    required this.id,
    required this.productorId,
    required this.monto,
    this.fecha,
    required this.referencia,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['productor_id'] = Variable<String>(productorId);
    map['monto'] = Variable<double>(monto);
    if (!nullToAbsent || fecha != null) {
      map['fecha'] = Variable<DateTime>(fecha);
    }
    map['referencia'] = Variable<String>(referencia);
    return map;
  }

  PagosCacheCompanion toCompanion(bool nullToAbsent) {
    return PagosCacheCompanion(
      id: Value(id),
      productorId: Value(productorId),
      monto: Value(monto),
      fecha: fecha == null && nullToAbsent
          ? const Value.absent()
          : Value(fecha),
      referencia: Value(referencia),
    );
  }

  factory PagoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagoFila(
      id: serializer.fromJson<String>(json['id']),
      productorId: serializer.fromJson<String>(json['productorId']),
      monto: serializer.fromJson<double>(json['monto']),
      fecha: serializer.fromJson<DateTime?>(json['fecha']),
      referencia: serializer.fromJson<String>(json['referencia']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productorId': serializer.toJson<String>(productorId),
      'monto': serializer.toJson<double>(monto),
      'fecha': serializer.toJson<DateTime?>(fecha),
      'referencia': serializer.toJson<String>(referencia),
    };
  }

  PagoFila copyWith({
    String? id,
    String? productorId,
    double? monto,
    Value<DateTime?> fecha = const Value.absent(),
    String? referencia,
  }) => PagoFila(
    id: id ?? this.id,
    productorId: productorId ?? this.productorId,
    monto: monto ?? this.monto,
    fecha: fecha.present ? fecha.value : this.fecha,
    referencia: referencia ?? this.referencia,
  );
  PagoFila copyWithCompanion(PagosCacheCompanion data) {
    return PagoFila(
      id: data.id.present ? data.id.value : this.id,
      productorId: data.productorId.present
          ? data.productorId.value
          : this.productorId,
      monto: data.monto.present ? data.monto.value : this.monto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      referencia: data.referencia.present
          ? data.referencia.value
          : this.referencia,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagoFila(')
          ..write('id: $id, ')
          ..write('productorId: $productorId, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('referencia: $referencia')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productorId, monto, fecha, referencia);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagoFila &&
          other.id == this.id &&
          other.productorId == this.productorId &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.referencia == this.referencia);
}

class PagosCacheCompanion extends UpdateCompanion<PagoFila> {
  final Value<String> id;
  final Value<String> productorId;
  final Value<double> monto;
  final Value<DateTime?> fecha;
  final Value<String> referencia;
  final Value<int> rowid;
  const PagosCacheCompanion({
    this.id = const Value.absent(),
    this.productorId = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.referencia = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagosCacheCompanion.insert({
    required String id,
    required String productorId,
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.referencia = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productorId = Value(productorId);
  static Insertable<PagoFila> custom({
    Expression<String>? id,
    Expression<String>? productorId,
    Expression<double>? monto,
    Expression<DateTime>? fecha,
    Expression<String>? referencia,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productorId != null) 'productor_id': productorId,
      if (monto != null) 'monto': monto,
      if (fecha != null) 'fecha': fecha,
      if (referencia != null) 'referencia': referencia,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagosCacheCompanion copyWith({
    Value<String>? id,
    Value<String>? productorId,
    Value<double>? monto,
    Value<DateTime?>? fecha,
    Value<String>? referencia,
    Value<int>? rowid,
  }) {
    return PagosCacheCompanion(
      id: id ?? this.id,
      productorId: productorId ?? this.productorId,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      referencia: referencia ?? this.referencia,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productorId.present) {
      map['productor_id'] = Variable<String>(productorId.value);
    }
    if (monto.present) {
      map['monto'] = Variable<double>(monto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (referencia.present) {
      map['referencia'] = Variable<String>(referencia.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagosCacheCompanion(')
          ..write('id: $id, ')
          ..write('productorId: $productorId, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('referencia: $referencia, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetadatosCacheTable extends MetadatosCache
    with TableInfo<$MetadatosCacheTable, MetadatoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetadatosCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metadatos_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetadatoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  MetadatoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetadatoFila(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $MetadatosCacheTable createAlias(String alias) {
    return $MetadatosCacheTable(attachedDatabase, alias);
  }
}

class MetadatoFila extends DataClass implements Insertable<MetadatoFila> {
  final String clave;
  final String valor;
  const MetadatoFila({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  MetadatosCacheCompanion toCompanion(bool nullToAbsent) {
    return MetadatosCacheCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory MetadatoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetadatoFila(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  MetadatoFila copyWith({String? clave, String? valor}) =>
      MetadatoFila(clave: clave ?? this.clave, valor: valor ?? this.valor);
  MetadatoFila copyWithCompanion(MetadatosCacheCompanion data) {
    return MetadatoFila(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetadatoFila(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetadatoFila &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class MetadatosCacheCompanion extends UpdateCompanion<MetadatoFila> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const MetadatosCacheCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetadatosCacheCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<MetadatoFila> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetadatosCacheCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return MetadatosCacheCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetadatosCacheCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductoresCacheTable productoresCache = $ProductoresCacheTable(
    this,
  );
  late final $ProductosCacheTable productosCache = $ProductosCacheTable(this);
  late final $LotesCacheTable lotesCache = $LotesCacheTable(this);
  late final $EventosCacheTable eventosCache = $EventosCacheTable(this);
  late final $PagosCacheTable pagosCache = $PagosCacheTable(this);
  late final $MetadatosCacheTable metadatosCache = $MetadatosCacheTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    productoresCache,
    productosCache,
    lotesCache,
    eventosCache,
    pagosCache,
    metadatosCache,
  ];
}

typedef $$ProductoresCacheTableCreateCompanionBuilder =
    ProductoresCacheCompanion Function({
      required String id,
      required String codigo,
      required String nombre,
      required String telefono,
      Value<String?> direccion,
      Value<double> totalAcreditado,
      Value<double> totalPagado,
      Value<double> saldoPendiente,
      Value<DateTime?> actualizadoEn,
      Value<int> rowid,
    });
typedef $$ProductoresCacheTableUpdateCompanionBuilder =
    ProductoresCacheCompanion Function({
      Value<String> id,
      Value<String> codigo,
      Value<String> nombre,
      Value<String> telefono,
      Value<String?> direccion,
      Value<double> totalAcreditado,
      Value<double> totalPagado,
      Value<double> saldoPendiente,
      Value<DateTime?> actualizadoEn,
      Value<int> rowid,
    });

class $$ProductoresCacheTableFilterComposer
    extends Composer<_$AppDatabase, $ProductoresCacheTable> {
  $$ProductoresCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAcreditado => $composableBuilder(
    column: $table.totalAcreditado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalPagado => $composableBuilder(
    column: $table.totalPagado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saldoPendiente => $composableBuilder(
    column: $table.saldoPendiente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductoresCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductoresCacheTable> {
  $$ProductoresCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAcreditado => $composableBuilder(
    column: $table.totalAcreditado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalPagado => $composableBuilder(
    column: $table.totalPagado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saldoPendiente => $composableBuilder(
    column: $table.saldoPendiente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductoresCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductoresCacheTable> {
  $$ProductoresCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get direccion =>
      $composableBuilder(column: $table.direccion, builder: (column) => column);

  GeneratedColumn<double> get totalAcreditado => $composableBuilder(
    column: $table.totalAcreditado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalPagado => $composableBuilder(
    column: $table.totalPagado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get saldoPendiente => $composableBuilder(
    column: $table.saldoPendiente,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$ProductoresCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductoresCacheTable,
          ProductorFila,
          $$ProductoresCacheTableFilterComposer,
          $$ProductoresCacheTableOrderingComposer,
          $$ProductoresCacheTableAnnotationComposer,
          $$ProductoresCacheTableCreateCompanionBuilder,
          $$ProductoresCacheTableUpdateCompanionBuilder,
          (
            ProductorFila,
            BaseReferences<
              _$AppDatabase,
              $ProductoresCacheTable,
              ProductorFila
            >,
          ),
          ProductorFila,
          PrefetchHooks Function()
        > {
  $$ProductoresCacheTableTableManager(
    _$AppDatabase db,
    $ProductoresCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductoresCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductoresCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductoresCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> codigo = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> telefono = const Value.absent(),
                Value<String?> direccion = const Value.absent(),
                Value<double> totalAcreditado = const Value.absent(),
                Value<double> totalPagado = const Value.absent(),
                Value<double> saldoPendiente = const Value.absent(),
                Value<DateTime?> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoresCacheCompanion(
                id: id,
                codigo: codigo,
                nombre: nombre,
                telefono: telefono,
                direccion: direccion,
                totalAcreditado: totalAcreditado,
                totalPagado: totalPagado,
                saldoPendiente: saldoPendiente,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String codigo,
                required String nombre,
                required String telefono,
                Value<String?> direccion = const Value.absent(),
                Value<double> totalAcreditado = const Value.absent(),
                Value<double> totalPagado = const Value.absent(),
                Value<double> saldoPendiente = const Value.absent(),
                Value<DateTime?> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductoresCacheCompanion.insert(
                id: id,
                codigo: codigo,
                nombre: nombre,
                telefono: telefono,
                direccion: direccion,
                totalAcreditado: totalAcreditado,
                totalPagado: totalPagado,
                saldoPendiente: saldoPendiente,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductoresCacheTable, ProductorFila>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductoresCacheTable,
                    ProductorFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductoresCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductoresCacheTable,
      ProductorFila,
      $$ProductoresCacheTableFilterComposer,
      $$ProductoresCacheTableOrderingComposer,
      $$ProductoresCacheTableAnnotationComposer,
      $$ProductoresCacheTableCreateCompanionBuilder,
      $$ProductoresCacheTableUpdateCompanionBuilder,
      (
        ProductorFila,
        BaseReferences<_$AppDatabase, $ProductoresCacheTable, ProductorFila>,
      ),
      ProductorFila,
      PrefetchHooks Function()
    >;
typedef $$ProductosCacheTableCreateCompanionBuilder =
    ProductosCacheCompanion Function({
      required String id,
      required String nombre,
      Value<double> precioActual,
      Value<int> vidaUtilDias,
      Value<double> existenciaTotal,
      Value<int> rowid,
    });
typedef $$ProductosCacheTableUpdateCompanionBuilder =
    ProductosCacheCompanion Function({
      Value<String> id,
      Value<String> nombre,
      Value<double> precioActual,
      Value<int> vidaUtilDias,
      Value<double> existenciaTotal,
      Value<int> rowid,
    });

class $$ProductosCacheTableFilterComposer
    extends Composer<_$AppDatabase, $ProductosCacheTable> {
  $$ProductosCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precioActual => $composableBuilder(
    column: $table.precioActual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vidaUtilDias => $composableBuilder(
    column: $table.vidaUtilDias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get existenciaTotal => $composableBuilder(
    column: $table.existenciaTotal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductosCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductosCacheTable> {
  $$ProductosCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precioActual => $composableBuilder(
    column: $table.precioActual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vidaUtilDias => $composableBuilder(
    column: $table.vidaUtilDias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get existenciaTotal => $composableBuilder(
    column: $table.existenciaTotal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductosCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductosCacheTable> {
  $$ProductosCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<double> get precioActual => $composableBuilder(
    column: $table.precioActual,
    builder: (column) => column,
  );

  GeneratedColumn<int> get vidaUtilDias => $composableBuilder(
    column: $table.vidaUtilDias,
    builder: (column) => column,
  );

  GeneratedColumn<double> get existenciaTotal => $composableBuilder(
    column: $table.existenciaTotal,
    builder: (column) => column,
  );
}

class $$ProductosCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductosCacheTable,
          ProductoFila,
          $$ProductosCacheTableFilterComposer,
          $$ProductosCacheTableOrderingComposer,
          $$ProductosCacheTableAnnotationComposer,
          $$ProductosCacheTableCreateCompanionBuilder,
          $$ProductosCacheTableUpdateCompanionBuilder,
          (
            ProductoFila,
            BaseReferences<_$AppDatabase, $ProductosCacheTable, ProductoFila>,
          ),
          ProductoFila,
          PrefetchHooks Function()
        > {
  $$ProductosCacheTableTableManager(
    _$AppDatabase db,
    $ProductosCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductosCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductosCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductosCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<double> precioActual = const Value.absent(),
                Value<int> vidaUtilDias = const Value.absent(),
                Value<double> existenciaTotal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCacheCompanion(
                id: id,
                nombre: nombre,
                precioActual: precioActual,
                vidaUtilDias: vidaUtilDias,
                existenciaTotal: existenciaTotal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                Value<double> precioActual = const Value.absent(),
                Value<int> vidaUtilDias = const Value.absent(),
                Value<double> existenciaTotal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCacheCompanion.insert(
                id: id,
                nombre: nombre,
                precioActual: precioActual,
                vidaUtilDias: vidaUtilDias,
                existenciaTotal: existenciaTotal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductosCacheTable, ProductoFila>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProductosCacheTable,
                    ProductoFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductosCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductosCacheTable,
      ProductoFila,
      $$ProductosCacheTableFilterComposer,
      $$ProductosCacheTableOrderingComposer,
      $$ProductosCacheTableAnnotationComposer,
      $$ProductosCacheTableCreateCompanionBuilder,
      $$ProductosCacheTableUpdateCompanionBuilder,
      (
        ProductoFila,
        BaseReferences<_$AppDatabase, $ProductosCacheTable, ProductoFila>,
      ),
      ProductoFila,
      PrefetchHooks Function()
    >;
typedef $$LotesCacheTableCreateCompanionBuilder = LotesCacheCompanion Function({
  required String id,
  required String codigo,
  required String productorId,
  required String productoId,
  required String estado,
  Value<double> cantidadEstimada,
  Value<String?> fechaPrevista,
  Value<double> pesoBruto,
  Value<double> pesoRecipiente,
  Value<String?> fechaRecepcion,
  Value<String> calidad,
  Value<double> precioKgCongelado,
  Value<String> motivoRechazo,
  Value<String> fotos,
  Value<double> pesoNeto,
  Value<double> factorCalidad,
  Value<double> valorLote,
  Value<String?> vencimiento,
  Value<double> existencia,
  Value<bool> vencido,
  Value<DateTime?> creadoEn,
  Value<DateTime?> actualizadoEn,
  Value<int> rowid,
});
typedef $$LotesCacheTableUpdateCompanionBuilder = LotesCacheCompanion Function({
  Value<String> id,
  Value<String> codigo,
  Value<String> productorId,
  Value<String> productoId,
  Value<String> estado,
  Value<double> cantidadEstimada,
  Value<String?> fechaPrevista,
  Value<double> pesoBruto,
  Value<double> pesoRecipiente,
  Value<String?> fechaRecepcion,
  Value<String> calidad,
  Value<double> precioKgCongelado,
  Value<String> motivoRechazo,
  Value<String> fotos,
  Value<double> pesoNeto,
  Value<double> factorCalidad,
  Value<double> valorLote,
  Value<String?> vencimiento,
  Value<double> existencia,
  Value<bool> vencido,
  Value<DateTime?> creadoEn,
  Value<DateTime?> actualizadoEn,
  Value<int> rowid,
});

class $$LotesCacheTableFilterComposer
    extends Composer<_$AppDatabase, $LotesCacheTable> {
  $$LotesCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productorId => $composableBuilder(
    column: $table.productorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cantidadEstimada => $composableBuilder(
    column: $table.cantidadEstimada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaPrevista => $composableBuilder(
    column: $table.fechaPrevista,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pesoBruto => $composableBuilder(
    column: $table.pesoBruto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pesoRecipiente => $composableBuilder(
    column: $table.pesoRecipiente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaRecepcion => $composableBuilder(
    column: $table.fechaRecepcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calidad => $composableBuilder(
    column: $table.calidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precioKgCongelado => $composableBuilder(
    column: $table.precioKgCongelado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoRechazo => $composableBuilder(
    column: $table.motivoRechazo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotos => $composableBuilder(
    column: $table.fotos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pesoNeto => $composableBuilder(
    column: $table.pesoNeto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get factorCalidad => $composableBuilder(
    column: $table.factorCalidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valorLote => $composableBuilder(
    column: $table.valorLote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vencimiento => $composableBuilder(
    column: $table.vencimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get existencia => $composableBuilder(
    column: $table.existencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vencido => $composableBuilder(
    column: $table.vencido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LotesCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $LotesCacheTable> {
  $$LotesCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigo => $composableBuilder(
    column: $table.codigo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productorId => $composableBuilder(
    column: $table.productorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cantidadEstimada => $composableBuilder(
    column: $table.cantidadEstimada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaPrevista => $composableBuilder(
    column: $table.fechaPrevista,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pesoBruto => $composableBuilder(
    column: $table.pesoBruto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pesoRecipiente => $composableBuilder(
    column: $table.pesoRecipiente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaRecepcion => $composableBuilder(
    column: $table.fechaRecepcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calidad => $composableBuilder(
    column: $table.calidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precioKgCongelado => $composableBuilder(
    column: $table.precioKgCongelado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoRechazo => $composableBuilder(
    column: $table.motivoRechazo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotos => $composableBuilder(
    column: $table.fotos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pesoNeto => $composableBuilder(
    column: $table.pesoNeto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get factorCalidad => $composableBuilder(
    column: $table.factorCalidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valorLote => $composableBuilder(
    column: $table.valorLote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vencimiento => $composableBuilder(
    column: $table.vencimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get existencia => $composableBuilder(
    column: $table.existencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vencido => $composableBuilder(
    column: $table.vencido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LotesCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $LotesCacheTable> {
  $$LotesCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get productorId => $composableBuilder(
    column: $table.productorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productoId => $composableBuilder(
    column: $table.productoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<double> get cantidadEstimada => $composableBuilder(
    column: $table.cantidadEstimada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaPrevista => $composableBuilder(
    column: $table.fechaPrevista,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pesoBruto =>
      $composableBuilder(column: $table.pesoBruto, builder: (column) => column);

  GeneratedColumn<double> get pesoRecipiente => $composableBuilder(
    column: $table.pesoRecipiente,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaRecepcion => $composableBuilder(
    column: $table.fechaRecepcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get calidad =>
      $composableBuilder(column: $table.calidad, builder: (column) => column);

  GeneratedColumn<double> get precioKgCongelado => $composableBuilder(
    column: $table.precioKgCongelado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivoRechazo => $composableBuilder(
    column: $table.motivoRechazo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fotos =>
      $composableBuilder(column: $table.fotos, builder: (column) => column);

  GeneratedColumn<double> get pesoNeto =>
      $composableBuilder(column: $table.pesoNeto, builder: (column) => column);

  GeneratedColumn<double> get factorCalidad => $composableBuilder(
    column: $table.factorCalidad,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valorLote =>
      $composableBuilder(column: $table.valorLote, builder: (column) => column);

  GeneratedColumn<String> get vencimiento => $composableBuilder(
    column: $table.vencimiento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get existencia => $composableBuilder(
    column: $table.existencia,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vencido =>
      $composableBuilder(column: $table.vencido, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$LotesCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LotesCacheTable,
          LoteFila,
          $$LotesCacheTableFilterComposer,
          $$LotesCacheTableOrderingComposer,
          $$LotesCacheTableAnnotationComposer,
          $$LotesCacheTableCreateCompanionBuilder,
          $$LotesCacheTableUpdateCompanionBuilder,
          (LoteFila, BaseReferences<_$AppDatabase, $LotesCacheTable, LoteFila>),
          LoteFila,
          PrefetchHooks Function()
        > {
  $$LotesCacheTableTableManager(_$AppDatabase db, $LotesCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotesCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotesCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotesCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> codigo = const Value.absent(),
                Value<String> productorId = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<double> cantidadEstimada = const Value.absent(),
                Value<String?> fechaPrevista = const Value.absent(),
                Value<double> pesoBruto = const Value.absent(),
                Value<double> pesoRecipiente = const Value.absent(),
                Value<String?> fechaRecepcion = const Value.absent(),
                Value<String> calidad = const Value.absent(),
                Value<double> precioKgCongelado = const Value.absent(),
                Value<String> motivoRechazo = const Value.absent(),
                Value<String> fotos = const Value.absent(),
                Value<double> pesoNeto = const Value.absent(),
                Value<double> factorCalidad = const Value.absent(),
                Value<double> valorLote = const Value.absent(),
                Value<String?> vencimiento = const Value.absent(),
                Value<double> existencia = const Value.absent(),
                Value<bool> vencido = const Value.absent(),
                Value<DateTime?> creadoEn = const Value.absent(),
                Value<DateTime?> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotesCacheCompanion(
                id: id,
                codigo: codigo,
                productorId: productorId,
                productoId: productoId,
                estado: estado,
                cantidadEstimada: cantidadEstimada,
                fechaPrevista: fechaPrevista,
                pesoBruto: pesoBruto,
                pesoRecipiente: pesoRecipiente,
                fechaRecepcion: fechaRecepcion,
                calidad: calidad,
                precioKgCongelado: precioKgCongelado,
                motivoRechazo: motivoRechazo,
                fotos: fotos,
                pesoNeto: pesoNeto,
                factorCalidad: factorCalidad,
                valorLote: valorLote,
                vencimiento: vencimiento,
                existencia: existencia,
                vencido: vencido,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String codigo,
                required String productorId,
                required String productoId,
                required String estado,
                Value<double> cantidadEstimada = const Value.absent(),
                Value<String?> fechaPrevista = const Value.absent(),
                Value<double> pesoBruto = const Value.absent(),
                Value<double> pesoRecipiente = const Value.absent(),
                Value<String?> fechaRecepcion = const Value.absent(),
                Value<String> calidad = const Value.absent(),
                Value<double> precioKgCongelado = const Value.absent(),
                Value<String> motivoRechazo = const Value.absent(),
                Value<String> fotos = const Value.absent(),
                Value<double> pesoNeto = const Value.absent(),
                Value<double> factorCalidad = const Value.absent(),
                Value<double> valorLote = const Value.absent(),
                Value<String?> vencimiento = const Value.absent(),
                Value<double> existencia = const Value.absent(),
                Value<bool> vencido = const Value.absent(),
                Value<DateTime?> creadoEn = const Value.absent(),
                Value<DateTime?> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotesCacheCompanion.insert(
                id: id,
                codigo: codigo,
                productorId: productorId,
                productoId: productoId,
                estado: estado,
                cantidadEstimada: cantidadEstimada,
                fechaPrevista: fechaPrevista,
                pesoBruto: pesoBruto,
                pesoRecipiente: pesoRecipiente,
                fechaRecepcion: fechaRecepcion,
                calidad: calidad,
                precioKgCongelado: precioKgCongelado,
                motivoRechazo: motivoRechazo,
                fotos: fotos,
                pesoNeto: pesoNeto,
                factorCalidad: factorCalidad,
                valorLote: valorLote,
                vencimiento: vencimiento,
                existencia: existencia,
                vencido: vencido,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LotesCacheTable, LoteFila>(table),
                  BaseReferences<_$AppDatabase, $LotesCacheTable, LoteFila>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LotesCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LotesCacheTable,
      LoteFila,
      $$LotesCacheTableFilterComposer,
      $$LotesCacheTableOrderingComposer,
      $$LotesCacheTableAnnotationComposer,
      $$LotesCacheTableCreateCompanionBuilder,
      $$LotesCacheTableUpdateCompanionBuilder,
      (LoteFila, BaseReferences<_$AppDatabase, $LotesCacheTable, LoteFila>),
      LoteFila,
      PrefetchHooks Function()
    >;
typedef $$EventosCacheTableCreateCompanionBuilder =
    EventosCacheCompanion Function({
      required String id,
      required String loteId,
      required String estado,
      Value<DateTime?> fecha,
      Value<String> detalle,
      Value<String> origen,
      Value<int> rowid,
    });
typedef $$EventosCacheTableUpdateCompanionBuilder =
    EventosCacheCompanion Function({
      Value<String> id,
      Value<String> loteId,
      Value<String> estado,
      Value<DateTime?> fecha,
      Value<String> detalle,
      Value<String> origen,
      Value<int> rowid,
    });

class $$EventosCacheTableFilterComposer
    extends Composer<_$AppDatabase, $EventosCacheTable> {
  $$EventosCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detalle => $composableBuilder(
    column: $table.detalle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventosCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $EventosCacheTable> {
  $$EventosCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detalle => $composableBuilder(
    column: $table.detalle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventosCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventosCacheTable> {
  $$EventosCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get loteId =>
      $composableBuilder(column: $table.loteId, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get detalle =>
      $composableBuilder(column: $table.detalle, builder: (column) => column);

  GeneratedColumn<String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);
}

class $$EventosCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventosCacheTable,
          EventoFila,
          $$EventosCacheTableFilterComposer,
          $$EventosCacheTableOrderingComposer,
          $$EventosCacheTableAnnotationComposer,
          $$EventosCacheTableCreateCompanionBuilder,
          $$EventosCacheTableUpdateCompanionBuilder,
          (
            EventoFila,
            BaseReferences<_$AppDatabase, $EventosCacheTable, EventoFila>,
          ),
          EventoFila,
          PrefetchHooks Function()
        > {
  $$EventosCacheTableTableManager(_$AppDatabase db, $EventosCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> loteId = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<DateTime?> fecha = const Value.absent(),
                Value<String> detalle = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosCacheCompanion(
                id: id,
                loteId: loteId,
                estado: estado,
                fecha: fecha,
                detalle: detalle,
                origen: origen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String loteId,
                required String estado,
                Value<DateTime?> fecha = const Value.absent(),
                Value<String> detalle = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosCacheCompanion.insert(
                id: id,
                loteId: loteId,
                estado: estado,
                fecha: fecha,
                detalle: detalle,
                origen: origen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventosCacheTable, EventoFila>(table),
                  BaseReferences<_$AppDatabase, $EventosCacheTable, EventoFila>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventosCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventosCacheTable,
      EventoFila,
      $$EventosCacheTableFilterComposer,
      $$EventosCacheTableOrderingComposer,
      $$EventosCacheTableAnnotationComposer,
      $$EventosCacheTableCreateCompanionBuilder,
      $$EventosCacheTableUpdateCompanionBuilder,
      (
        EventoFila,
        BaseReferences<_$AppDatabase, $EventosCacheTable, EventoFila>,
      ),
      EventoFila,
      PrefetchHooks Function()
    >;
typedef $$PagosCacheTableCreateCompanionBuilder = PagosCacheCompanion Function({
  required String id,
  required String productorId,
  Value<double> monto,
  Value<DateTime?> fecha,
  Value<String> referencia,
  Value<int> rowid,
});
typedef $$PagosCacheTableUpdateCompanionBuilder = PagosCacheCompanion Function({
  Value<String> id,
  Value<String> productorId,
  Value<double> monto,
  Value<DateTime?> fecha,
  Value<String> referencia,
  Value<int> rowid,
});

class $$PagosCacheTableFilterComposer
    extends Composer<_$AppDatabase, $PagosCacheTable> {
  $$PagosCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productorId => $composableBuilder(
    column: $table.productorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PagosCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $PagosCacheTable> {
  $$PagosCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productorId => $composableBuilder(
    column: $table.productorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PagosCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagosCacheTable> {
  $$PagosCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productorId => $composableBuilder(
    column: $table.productorId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get referencia => $composableBuilder(
    column: $table.referencia,
    builder: (column) => column,
  );
}

class $$PagosCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagosCacheTable,
          PagoFila,
          $$PagosCacheTableFilterComposer,
          $$PagosCacheTableOrderingComposer,
          $$PagosCacheTableAnnotationComposer,
          $$PagosCacheTableCreateCompanionBuilder,
          $$PagosCacheTableUpdateCompanionBuilder,
          (PagoFila, BaseReferences<_$AppDatabase, $PagosCacheTable, PagoFila>),
          PagoFila,
          PrefetchHooks Function()
        > {
  $$PagosCacheTableTableManager(_$AppDatabase db, $PagosCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagosCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagosCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagosCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productorId = const Value.absent(),
                Value<double> monto = const Value.absent(),
                Value<DateTime?> fecha = const Value.absent(),
                Value<String> referencia = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosCacheCompanion(
                id: id,
                productorId: productorId,
                monto: monto,
                fecha: fecha,
                referencia: referencia,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productorId,
                Value<double> monto = const Value.absent(),
                Value<DateTime?> fecha = const Value.absent(),
                Value<String> referencia = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosCacheCompanion.insert(
                id: id,
                productorId: productorId,
                monto: monto,
                fecha: fecha,
                referencia: referencia,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagosCacheTable, PagoFila>(table),
                  BaseReferences<_$AppDatabase, $PagosCacheTable, PagoFila>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PagosCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagosCacheTable,
      PagoFila,
      $$PagosCacheTableFilterComposer,
      $$PagosCacheTableOrderingComposer,
      $$PagosCacheTableAnnotationComposer,
      $$PagosCacheTableCreateCompanionBuilder,
      $$PagosCacheTableUpdateCompanionBuilder,
      (PagoFila, BaseReferences<_$AppDatabase, $PagosCacheTable, PagoFila>),
      PagoFila,
      PrefetchHooks Function()
    >;
typedef $$MetadatosCacheTableCreateCompanionBuilder =
    MetadatosCacheCompanion Function({
      required String clave,
      required String valor,
      Value<int> rowid,
    });
typedef $$MetadatosCacheTableUpdateCompanionBuilder =
    MetadatosCacheCompanion Function({
      Value<String> clave,
      Value<String> valor,
      Value<int> rowid,
    });

class $$MetadatosCacheTableFilterComposer
    extends Composer<_$AppDatabase, $MetadatosCacheTable> {
  $$MetadatosCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetadatosCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $MetadatosCacheTable> {
  $$MetadatosCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetadatosCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetadatosCacheTable> {
  $$MetadatosCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$MetadatosCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetadatosCacheTable,
          MetadatoFila,
          $$MetadatosCacheTableFilterComposer,
          $$MetadatosCacheTableOrderingComposer,
          $$MetadatosCacheTableAnnotationComposer,
          $$MetadatosCacheTableCreateCompanionBuilder,
          $$MetadatosCacheTableUpdateCompanionBuilder,
          (
            MetadatoFila,
            BaseReferences<_$AppDatabase, $MetadatosCacheTable, MetadatoFila>,
          ),
          MetadatoFila,
          PrefetchHooks Function()
        > {
  $$MetadatosCacheTableTableManager(
    _$AppDatabase db,
    $MetadatosCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetadatosCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetadatosCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetadatosCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clave = const Value.absent(),
                Value<String> valor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetadatosCacheCompanion(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => MetadatosCacheCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetadatosCacheTable, MetadatoFila>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MetadatosCacheTable,
                    MetadatoFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetadatosCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetadatosCacheTable,
      MetadatoFila,
      $$MetadatosCacheTableFilterComposer,
      $$MetadatosCacheTableOrderingComposer,
      $$MetadatosCacheTableAnnotationComposer,
      $$MetadatosCacheTableCreateCompanionBuilder,
      $$MetadatosCacheTableUpdateCompanionBuilder,
      (
        MetadatoFila,
        BaseReferences<_$AppDatabase, $MetadatosCacheTable, MetadatoFila>,
      ),
      MetadatoFila,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductoresCacheTableTableManager get productoresCache =>
      $$ProductoresCacheTableTableManager(_db, _db.productoresCache);
  $$ProductosCacheTableTableManager get productosCache =>
      $$ProductosCacheTableTableManager(_db, _db.productosCache);
  $$LotesCacheTableTableManager get lotesCache =>
      $$LotesCacheTableTableManager(_db, _db.lotesCache);
  $$EventosCacheTableTableManager get eventosCache =>
      $$EventosCacheTableTableManager(_db, _db.eventosCache);
  $$PagosCacheTableTableManager get pagosCache =>
      $$PagosCacheTableTableManager(_db, _db.pagosCache);
  $$MetadatosCacheTableTableManager get metadatosCache =>
      $$MetadatosCacheTableTableManager(_db, _db.metadatosCache);
}
