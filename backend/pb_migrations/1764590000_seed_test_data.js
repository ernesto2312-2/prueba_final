/// <reference path="../pb_data/types.d.ts" />

// Datos de prueba reproducibles. Se calculan fechas relativas al día en que
// se aplica la migración, de modo que el escenario siga siendo válido en
// cualquier fecha. El mecanismo es idempotente: si ya existen los códigos,
// no vuelve a insertar nada.

migrate((app) => {
  function findOrNull(collection, field, value) {
    try {
      return app.findFirstRecordByData(collection, field, value)
    } catch (e) {
      return null
    }
  }

  function dia(offset) {
    var fecha = new Date()
    fecha.setUTCDate(fecha.getUTCDate() + offset)
    return fecha.toISOString().slice(0, 10) + " 00:00:00.000Z"
  }

  function instante(offset) {
    return new Date(Date.now() + offset * 24 * 60 * 60 * 1000).toISOString()
  }

  function crear(collectionName, data) {
    var coleccion = app.findCollectionByNameOrId(collectionName)
    var registro = new Record(coleccion)
    for (var clave in data) {
      if (Object.prototype.hasOwnProperty.call(data, clave)) {
        registro.set(clave, data[clave])
      }
    }
    app.save(registro)
    return registro
  }

  function evento(loteId, estado, offset, detalle) {
    return crear("eventos_lote", {
      lote: loteId,
      estado: estado,
      fecha: instante(offset),
      detalle: detalle,
      origen: "panel",
    })
  }

  // Si los hooks estuvieran cargados al aplicar la migración, el alta ya
  // habría generado el evento "anunciado": no lo duplicamos.
  function eventoSiFalta(loteId, estado, offset, detalle) {
    var conteo = new DynamicModel({ total: 0 })
    app.db()
      .newQuery("SELECT COUNT(*) AS total FROM eventos_lote WHERE lote = {:lote} AND estado = {:estado}")
      .bind({ lote: loteId, estado: estado })
      .one(conteo)
    if (conteo.total == 0) {
      evento(loteId, estado, offset, detalle)
    } else {
      // Si el hook ya creó el evento al guardar el lote, reajustamos su
      // fecha para que el historial sembrado conserve el orden cronológico.
      var referencia = new DynamicModel({ id: "" })
      app.db()
        .newQuery("SELECT id FROM eventos_lote WHERE lote = {:lote} AND estado = {:estado} LIMIT 1")
        .bind({ lote: loteId, estado: estado })
        .one(referencia)
      var existente = app.findRecordById("eventos_lote", referencia.id)
      existente.set("fecha", instante(offset))
      app.save(existente)
    }
  }

  if (findOrNull("productores", "codigo", "PROD-00001")) {
    return
  }

  var productos = []
  var nombresProductos = [
    { nombre: "Maiz", precio: 10, vida: 3 },
    { nombre: "Tomate", precio: 15, vida: 5 },
    { nombre: "Frijol", precio: 20, vida: 10 },
    { nombre: "Cafe", precio: 40, vida: 30 },
  ]
  for (var i = 0; i < nombresProductos.length; i++) {
    var p = nombresProductos[i]
    productos.push(crear("productos", {
      nombre: p.nombre,
      precio_actual: p.precio,
      vida_util_dias: p.vida,
    }))
  }

  var productores = []
  var nombres = [
    ["Ana", "11111111"],
    ["Beto", "22222222"],
    ["Carla", "33333333"],
    ["Diego", "44444444"],
    ["Elena", "55555555"],
    ["Sin Lotes", "66666666"],
  ]
  for (var j = 0; j < nombres.length; j++) {
    productores.push(crear("productores", {
      codigo: "PROD-" + ("0000" + (j + 1)).slice(-5),
      nombre: nombres[j][0],
      telefono: nombres[j][1],
      direccion: "Finca " + (j + 1),
    }))
  }

  var puntos = []
  var nombresPuntos = ["Central", "Norte", "Sur"]
  for (var k = 0; k < nombresPuntos.length; k++) {
    puntos.push(crear("puntos_venta", {
      nombre: nombresPuntos[k],
      direccion: "Sucursal " + nombresPuntos[k],
    }))
  }

  // base: datos comunes de un lote ya recibido.
  function baseLote(numero, productor, producto, estado, bruto, recipiente, recepcion, calidad, motivo) {
    var registro = {
      codigo: "LOTE-" + ("0000" + numero).slice(-5),
      productor: productor,
      producto: producto,
      estado: estado,
      cantidad_estimada: bruto,
      fecha_prevista: dia(0),
      peso_bruto: bruto,
      peso_recipiente: recipiente,
      fecha_recepcion: recepcion || "",
      calidad: calidad || "",
      precio_kg_congelado: 0,
      motivo_rechazo: motivo || "",
    }
    if (calidad) {
      registro.precio_kg_congelado = parseFloat(productos[productoIndex(producto)].get("precio_actual"))
    }
    return registro
  }

  function productoIndex(id) {
    for (var n = 0; n < productos.length; n++) {
      if (productos[n].id == id) return n
    }
    return 0
  }

  var lotes = []

  // 1. Anunciado desde la app.
  lotes.push(crear("lotes", {
    codigo: "LOTE-00001",
    productor: productores[0].id,
    producto: productos[0].id,
    estado: "anunciado",
    cantidad_estimada: 100,
    fecha_prevista: dia(1),
  }))

  // 2. Recibido (sin control todavía).
  lotes.push(crear("lotes", baseLote(2, productores[0].id, productos[1].id, "recibido", 202, 2, dia(-4))))

  // 3. En control.
  lotes.push(crear("lotes", baseLote(3, productores[1].id, productos[2].id, "en_control", 152, 2, dia(-3))))

  // 4. Aceptado A, con saldo pendiente.
  lotes.push(crear("lotes", baseLote(4, productores[1].id, productos[3].id, "aceptado", 102, 2, dia(-2), "A")))

  // 5. Aceptado B.
  lotes.push(crear("lotes", baseLote(5, productores[2].id, productos[0].id, "aceptado", 122, 2, dia(-2), "B")))

  // 6. Aceptado C.
  lotes.push(crear("lotes", baseLote(6, productores[2].id, productos[2].id, "aceptado", 202, 2, dia(-2), "C")))

  // 7. Rechazado (no genera crédito).
  lotes.push(crear("lotes", baseLote(7, productores[3].id, productos[1].id, "rechazado", 92, 2, dia(-2), "", "Calidad inferior")))

  // 8. Cancelado.
  lotes.push(crear("lotes", {
    codigo: "LOTE-00008",
    productor: productores[3].id,
    producto: productos[0].id,
    estado: "cancelado",
    cantidad_estimada: 80,
    fecha_prevista: dia(1),
  }))

  // 9. Aceptado A totalmente pagado: productor con saldo cero.
  lotes.push(crear("lotes", baseLote(9, productores[4].id, productos[0].id, "aceptado", 102, 2, dia(-2), "A")))

  // 10 y 11. Mismo producto (Café, 30 días) con vencimientos distintos:
  // el 10 vence en 2 días y tiene despacho parcial; el 11 vence en 6 días
  // y no puede despacharse mientras el 10 tenga existencia (FEFO).
  lotes.push(crear("lotes", baseLote(10, productores[0].id, productos[3].id, "aceptado", 102, 2, dia(-28), "A")))
  lotes.push(crear("lotes", baseLote(11, productores[0].id, productos[3].id, "aceptado", 102, 2, dia(-24), "A")))

  // 12. Aceptado ya vencido (Café con recepción de hace 35 días).
  lotes.push(crear("lotes", baseLote(12, productores[1].id, productos[3].id, "aceptado", 82, 2, dia(-35), "B")))

  // Fecha de creación anterior al primer evento sembrado, para que el
  // detalle del lote y su historial sean coherentes. El campo autodate
  // "created" no se puede reescribir con Record.set, así que se ajusta
  // directamente en la tabla.
  app.db()
    .newQuery("UPDATE lotes SET created = {:fecha}")
    .bind({ fecha: instante(-6).replace("T", " ") })
    .execute()

  var historial = [
    [0, ["anunciado"]],
    [1, ["anunciado", "recibido"]],
    [2, ["anunciado", "recibido", "en_control"]],
    [3, ["anunciado", "recibido", "en_control", "aceptado"]],
    [4, ["anunciado", "recibido", "en_control", "aceptado"]],
    [5, ["anunciado", "recibido", "en_control", "aceptado"]],
    [6, ["anunciado", "recibido", "en_control", "rechazado"]],
    [7, ["anunciado", "cancelado"]],
    [8, ["anunciado", "recibido", "en_control", "aceptado"]],
    [9, ["anunciado", "recibido", "en_control", "aceptado"]],
    [10, ["anunciado", "recibido", "en_control", "aceptado"]],
    [11, ["anunciado", "recibido", "en_control", "aceptado"]],
  ]
  for (var l = 0; l < historial.length; l++) {
    var pasos = historial[l][1]
    for (var m = 0; m < pasos.length; m++) {
      var offset = -5 + m
      eventoSiFalta(lotes[l].id, pasos[m], offset, "Estado " + pasos[m] + " del lote " + lotes[l].getString("codigo"))
    }
  }

  // Despachos parciales a dos puntos de venta distintos.
  crear("despachos", {
    lote: lotes[9].id,
    punto_venta: puntos[0].id,
    cantidad: 30,
    fecha: instante(-1),
  })
  crear("despachos", {
    lote: lotes[3].id,
    punto_venta: puntos[1].id,
    cantidad: 20,
    fecha: instante(-1),
  })

  // Pagos: Elena queda en cero; Beto tiene saldo pendiente.
  crear("pagos", {
    productor: productores[4].id,
    monto: 1000,
    fecha: instante(-1),
    referencia: "PAGO-ELENA-1000",
  })
  crear("pagos", {
    productor: productores[1].id,
    monto: 500,
    fecha: instante(-1),
    referencia: "PAGO-BETO-500",
  })
}, (app) => {
  // La reversión la hace la migración de esquema al eliminar las colecciones.
})
