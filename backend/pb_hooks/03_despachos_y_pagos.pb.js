/// <reference path="../pb_data/types.d.ts" />

// Despachos y pagos: operaciones críticas ejecutadas en una sola transacción.
// La validación FEFO y de saldo se repite dentro de la transacción, de modo
// que dos peticiones simultáneas no pueden sobreconsumir ni sobrepagar.

routerAdd("POST", "/api/agro/despachos", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const data = new DynamicModel({ lote: "", punto_venta: "", cantidad: -0 })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const lote = u.obtenerLote(txApp, data.lote)
    if (lote.getString("estado") != "aceptado") {
      u.fail("Solo se pueden despachar lotes aceptados")
    }
    const punto = u.findOrNull(txApp, "puntos_venta", data.punto_venta)
    if (!punto) {
      u.fail("No existe el punto de venta indicado")
    }

    const cantidad = u.numeroPositivo(data.cantidad, "La cantidad a despachar")
    const neto = u.pesoNeto(lote)
    if (u.existenciaLote(txApp, lote.id, neto) < cantidad) {
      u.fail("La cantidad supera la existencia disponible del lote")
    }
    if (u.esVencido(txApp, lote)) {
      u.fail("No se puede despachar un lote vencido")
    }

    // FEFO: otro lote del mismo producto, con existencia y vencimiento
    // anterior, bloquea el despacho del lote solicitado.
    const vencimiento = u.vencimientoLote(txApp, lote)
    const otros = arrayOf(new DynamicModel({
      id: "",
      neto: -0,
      vencimiento: "",
    }))
    txApp.db()
      .newQuery(
        "SELECT l.id, (l.peso_bruto - l.peso_recipiente) AS neto, " +
        "date(l.fecha_recepcion, '+' || p.vida_util_dias || ' days') AS vencimiento " +
        "FROM lotes l INNER JOIN productos p ON p.id = l.producto " +
        "WHERE l.producto = {:producto} AND l.estado = 'aceptado' AND l.id != {:id}"
      )
      .bind({ producto: lote.getString("producto"), id: lote.id })
      .all(otros)

    for (let i = 0; i < otros.length; i++) {
      const otro = otros[i]
      if (u.existenciaLote(txApp, otro.id, otro.neto) > 0 &&
          u.fechaOnly(otro.vencimiento) < u.fechaOnly(vencimiento)) {
        u.fail("FEFO: debe despachar primero el lote con vencimiento " + u.fechaOnly(otro.vencimiento))
      }
    }

    const coleccion = txApp.findCollectionByNameOrId("despachos")
    const despacho = new Record(coleccion)
    despacho.set("lote", lote.id)
    despacho.set("punto_venta", punto.id)
    despacho.set("cantidad", cantidad)
    despacho.set("fecha", u.ahora())
    txApp.save(despacho)
    resultado = despacho
  })

  return e.json(200, resultado)
})

routerAdd("POST", "/api/agro/pagos", (e) => {
  const u = require(__hooks + "/lib/agro.js")
  const data = new DynamicModel({ productor: "", monto: -0, referencia: "" })
  e.bindBody(data)

  let resultado = null
  $app.runInTransaction((txApp) => {
    const productor = u.findOrNull(txApp, "productores", data.productor)
    if (!productor) {
      u.fail("No existe el productor indicado")
    }
    const monto = u.numeroPositivo(data.monto, "El monto del pago")
    const saldo = u.saldoProductor(txApp, productor.id)
    if (monto > saldo) {
      u.fail("El monto supera el saldo pendiente del productor")
    }

    const coleccion = txApp.findCollectionByNameOrId("pagos")
    const pago = new Record(coleccion)
    pago.set("productor", productor.id)
    pago.set("monto", monto)
    pago.set("fecha", u.ahora())
    pago.set("referencia", String(data.referencia || "").slice(0, 120))
    txApp.save(pago)
    resultado = pago
  })

  return e.json(200, resultado)
})
