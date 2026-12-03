// Utilidades compartidas por los hooks y las rutas de AgroAcopio.
// Se cargan dentro de cada handler con require(__hooks + "/lib/agro.js")
// porque PocketBase serializa cada handler en un contexto aislado.
// Las funciones no mantienen estado mutable.

function fail(mensaje) {
  throw new BadRequestError(mensaje)
}

function findOrNull(app, collection, id) {
  try {
    return app.findRecordById(collection, id)
  } catch (e) {
    return null
  }
}

function findByDataOrNull(app, collection, field, value) {
  try {
    return app.findFirstRecordByData(collection, field, value)
  } catch (e) {
    return null
  }
}

function pad(numero, longitud) {
  var texto = String(numero)
  while (texto.length < longitud) {
    texto = "0" + texto
  }
  return texto
}

function hoy() {
  return new Date().toISOString().slice(0, 10)
}

function fechaOnly(valor) {
  return valor ? String(valor).slice(0, 10) : ""
}

function ahora() {
  return new Date().toISOString()
}

function addDays(valor, dias) {
  var base = fechaOnly(valor)
  if (!base) {
    return ""
  }
  var partes = base.split("-")
  var fecha = new Date(Date.UTC(parseInt(partes[0], 10), parseInt(partes[1], 10) - 1, parseInt(partes[2], 10)))
  fecha.setUTCDate(fecha.getUTCDate() + parseInt(dias, 10))
  return fecha.toISOString().slice(0, 10)
}

function factorCalidad(calidad) {
  if (calidad == "A") return 1
  if (calidad == "B") return 0.7
  if (calidad == "C") return 0.4
  return 0
}

function pesoNeto(record) {
  var bruto = parseFloat(record.get("peso_bruto") || 0)
  var recipiente = parseFloat(record.get("peso_recipiente") || 0)
  return bruto - recipiente
}

function existenciaLote(app, loteId, neto) {
  var resultado = new DynamicModel({ total: -0 })
  app.db()
    .newQuery("SELECT COALESCE(SUM(cantidad), 0) AS total FROM despachos WHERE lote = {:lote}")
    .bind({ lote: loteId })
    .one(resultado)
  return Math.max(0, parseFloat(neto || 0) - parseFloat(resultado.total || 0))
}

function vencimientoLote(app, record) {
  var fechaRecepcion = record.get("fecha_recepcion")
  if (!fechaRecepcion) {
    return ""
  }
  var producto = findOrNull(app, "productos", record.getString("producto"))
  if (!producto) {
    return ""
  }
  return addDays(fechaRecepcion, producto.get("vida_util_dias"))
}

function esVencido(app, record) {
  var vencimiento = vencimientoLote(app, record)
  return !!vencimiento && fechaOnly(vencimiento) < hoy()
}

function valorLote(record) {
  if (record.getString("estado") != "aceptado") {
    return 0
  }
  var neto = pesoNeto(record)
  var precio = parseFloat(record.get("precio_kg_congelado") || 0)
  return neto * precio * factorCalidad(record.getString("calidad"))
}

function acreditado(app, productorId) {
  var resultado = new DynamicModel({ total: -0 })
  app.db()
    .newQuery(
      "SELECT COALESCE(SUM((l.peso_bruto - l.peso_recipiente) * l.precio_kg_congelado * " +
      "CASE l.calidad WHEN 'A' THEN 1 WHEN 'B' THEN 0.7 WHEN 'C' THEN 0.4 ELSE 0 END), 0) AS total " +
      "FROM lotes l WHERE l.productor = {:productor} AND l.estado = 'aceptado'"
    )
    .bind({ productor: productorId })
    .one(resultado)
  return parseFloat(resultado.total || 0)
}

function pagado(app, productorId) {
  var resultado = new DynamicModel({ total: -0 })
  app.db()
    .newQuery("SELECT COALESCE(SUM(monto), 0) AS total FROM pagos WHERE productor = {:productor}")
    .bind({ productor: productorId })
    .one(resultado)
  return parseFloat(resultado.total || 0)
}

function saldoProductor(app, productorId) {
  return acreditado(app, productorId) - pagado(app, productorId)
}

function generarCodigo(app, prefix) {
  // UPSERT atómico: SQLite serializa la escritura y cada petición obtiene un
  // número distinto, incluso si varias altas llegan a la vez.
  var resultado = new DynamicModel({ ultimo: 0 })
  app.db()
    .newQuery(
      "INSERT INTO secuencias_codigo (prefijo, ultimo) VALUES ({:prefix}, 1) " +
      "ON CONFLICT(prefijo) DO UPDATE SET ultimo = ultimo + 1 " +
      "RETURNING ultimo"
    )
    .bind({ prefix: prefix })
    .one(resultado)
  return prefix + "-" + pad(parseInt(resultado.ultimo || 0, 10), 5)
}

function validarTelefono(app, record) {
  var telefono = record.getString("telefono") || ""
  if (!/^\d{8}$/.test(telefono)) {
    fail("El teléfono del productor debe tener exactamente 8 dígitos")
  }
  var otro = findByDataOrNull(app, "productores", "telefono", telefono)
  if (otro && otro.id != record.id) {
    fail("Ese teléfono ya pertenece a otro productor")
  }
}

function numeroPositivo(valor, campo) {
  var numero = parseFloat(valor)
  if (!numero || !(numero > 0)) {
    fail(campo + " debe ser mayor que cero")
  }
  return numero
}

function fechaNoPasada(valor, campo) {
  var fecha = fechaOnly(valor)
  if (!fecha) {
    fail(campo + " es obligatoria")
  }
  if (fecha < hoy()) {
    fail(campo + " no puede ser anterior a la fecha actual")
  }
  return fecha
}

function existeEvento(app, loteId, estado) {
  var resultado = new DynamicModel({ total: 0 })
  app.db()
    .newQuery("SELECT COUNT(*) AS total FROM eventos_lote WHERE lote = {:lote} AND estado = {:estado}")
    .bind({ lote: loteId, estado: estado })
    .one(resultado)
  return parseInt(resultado.total || 0, 10) > 0
}

function crearEvento(app, loteId, estado, detalle, origen) {
  var coleccion = app.findCollectionByNameOrId("eventos_lote")
  var evento = new Record(coleccion)
  evento.set("lote", loteId)
  evento.set("estado", estado)
  evento.set("fecha", ahora())
  evento.set("detalle", (detalle || "").slice(0, 500))
  evento.set("origen", origen || "")
  app.save(evento)
  return evento
}

function obtenerLote(app, id) {
  var lote = findOrNull(app, "lotes", id)
  if (!lote) {
    fail("No existe el lote indicado")
  }
  return lote
}

function verificarEstado(lote, esperado) {
  if (lote.getString("estado") != esperado) {
    fail("El lote no está en el estado " + esperado + " (estado actual: " + lote.getString("estado") + ")")
  }
}

function origenDe(e) {
  var origen = ""
  try {
    origen = String(e.requestInfo().body.origen || "")
  } catch (err) {
    origen = ""
  }
  return origen == "movil" ? "movil" : "panel"
}

function origenDeBody(data) {
  return data && data.origen == "movil" ? "movil" : "panel"
}

module.exports = {
  fail: fail,
  findOrNull: findOrNull,
  findByDataOrNull: findByDataOrNull,
  pad: pad,
  hoy: hoy,
  fechaOnly: fechaOnly,
  ahora: ahora,
  addDays: addDays,
  factorCalidad: factorCalidad,
  pesoNeto: pesoNeto,
  existenciaLote: existenciaLote,
  vencimientoLote: vencimientoLote,
  esVencido: esVencido,
  valorLote: valorLote,
  acreditado: acreditado,
  pagado: pagado,
  saldoProductor: saldoProductor,
  generarCodigo: generarCodigo,
  validarTelefono: validarTelefono,
  numeroPositivo: numeroPositivo,
  fechaNoPasada: fechaNoPasada,
  existeEvento: existeEvento,
  crearEvento: crearEvento,
  obtenerLote: obtenerLote,
  verificarEstado: verificarEstado,
  origenDe: origenDe,
  origenDeBody: origenDeBody,
}
