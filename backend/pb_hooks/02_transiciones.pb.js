/// <reference path="../pb_data/types.d.ts" />

// Transiciones de estado. Cada operación es atómica: el cambio del lote y
// su evento de historial se persisten en la misma transacción.

routerAdd("POST", "/api/agro/lotes/{id}/recepcion", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const id = e.request.pathValue("id")
  const data = new DynamicModel({ peso_bruto: -0, peso_recipiente: -0, origen: "" })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const lote = u.obtenerLote(txApp, id)
    u.verificarEstado(lote, "anunciado")

    const bruto = u.numeroPositivo(data.peso_bruto, "El peso bruto")
    const recipiente = parseFloat(data.peso_recipiente || 0)
    if (recipiente < 0 || recipiente > bruto) {
      u.fail("El peso del recipiente no puede ser negativo ni superar el peso bruto")
    }
    if (bruto - recipiente <= 0) {
      u.fail("El peso neto debe ser mayor que cero")
    }

    lote.set("peso_bruto", bruto)
    lote.set("peso_recipiente", recipiente)
    lote.set("fecha_recepcion", u.ahora())
    lote.set("estado", "recibido")
    txApp.save(lote)
    u.crearEvento(
      txApp,
      id,
      "recibido",
      "Peso bruto " + bruto + " kg; recipiente " + recipiente + " kg",
      u.origenDeBody(data),
    )
    resultado = lote
  })

  $apis.enrichRecord(e, resultado)
  return e.json(200, resultado)
})

routerAdd("POST", "/api/agro/lotes/{id}/control", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const id = e.request.pathValue("id")
  const data = new DynamicModel({ origen: "" })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const lote = u.obtenerLote(txApp, id)
    u.verificarEstado(lote, "recibido")
    lote.set("estado", "en_control")
    txApp.save(lote)
    u.crearEvento(txApp, id, "en_control", "Inicio de control de calidad", u.origenDeBody(data))
    resultado = lote
  })

  $apis.enrichRecord(e, resultado)
  return e.json(200, resultado)
})

routerAdd("POST", "/api/agro/lotes/{id}/aceptar", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const id = e.request.pathValue("id")
  const data = new DynamicModel({ calidad: "", origen: "" })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const lote = u.obtenerLote(txApp, id)
    u.verificarEstado(lote, "en_control")

    const calidad = String(data.calidad || "")
    if (calidad != "A" && calidad != "B" && calidad != "C") {
      u.fail("La calidad debe ser A, B o C")
    }
    const producto = u.findOrNull(txApp, "productos", lote.getString("producto"))
    if (!producto) {
      u.fail("No existe el producto del lote")
    }
    const precio = parseFloat(producto.get("precio_actual") || 0)
    if (!(precio > 0)) {
      u.fail("El producto no tiene un precio vigente válido")
    }

    // Precio y calidad quedan congelados en el lote.
    lote.set("calidad", calidad)
    lote.set("precio_kg_congelado", precio)
    lote.set("estado", "aceptado")
    txApp.save(lote)
    u.crearEvento(
      txApp,
      id,
      "aceptado",
      "Calidad " + calidad + "; precio congelado " + precio + " por kg",
      u.origenDeBody(data),
    )
    resultado = lote
  })

  $apis.enrichRecord(e, resultado)
  return e.json(200, resultado)
})

routerAdd("POST", "/api/agro/lotes/{id}/rechazar", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const id = e.request.pathValue("id")
  const data = new DynamicModel({ motivo: "", origen: "" })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const lote = u.obtenerLote(txApp, id)
    u.verificarEstado(lote, "en_control")
    const motivo = String(data.motivo || "").trim()
    if (!motivo) {
      u.fail("El rechazo requiere un motivo")
    }
    lote.set("motivo_rechazo", motivo.slice(0, 500))
    lote.set("estado", "rechazado")
    txApp.save(lote)
    u.crearEvento(txApp, id, "rechazado", "Motivo: " + motivo, u.origenDeBody(data))
    resultado = lote
  })

  $apis.enrichRecord(e, resultado)
  return e.json(200, resultado)
})

routerAdd("POST", "/api/agro/lotes/{id}/cancelar", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const id = e.request.pathValue("id")
  const data = new DynamicModel({ motivo: "", origen: "" })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const lote = u.obtenerLote(txApp, id)
    u.verificarEstado(lote, "anunciado")
    lote.set("estado", "cancelado")
    txApp.save(lote)
    u.crearEvento(
      txApp,
      id,
      "cancelado",
      data.motivo ? "Motivo: " + String(data.motivo).slice(0, 500) : "Anuncio cancelado",
      u.origenDeBody(data),
    )
    resultado = lote
  })

  $apis.enrichRecord(e, resultado)
  return e.json(200, resultado)
})
