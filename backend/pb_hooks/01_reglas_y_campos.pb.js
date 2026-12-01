/// <reference path="../pb_data/types.d.ts" />

// Códigos generados por el servidor, validaciones de entrada,
// campos calculados en la respuesta y protección de eliminaciones.

onRecordCreateRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  e.record.set("codigo", u.generarCodigo(e.app, "productores", "codigo", "PROD"))
  u.validarTelefono(e.app, e.record)
  e.next()
}, "productores")

onRecordUpdateRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  const original = e.record.original()
  if (e.record.getString("codigo") != original.getString("codigo")) {
    u.fail("El código del productor es inmutable")
  }
  u.validarTelefono(e.app, e.record)
  e.next()
}, "productores")

onRecordCreateRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  if (
    parseFloat(e.record.get("peso_bruto") || 0) > 0 ||
    parseFloat(e.record.get("peso_recipiente") || 0) > 0 ||
    parseFloat(e.record.get("precio_kg_congelado") || 0) > 0 ||
    e.record.getString("calidad") ||
    e.record.getString("fecha_recepcion") ||
    e.record.getString("motivo_rechazo")
  ) {
    u.fail("Un lote nace anunciado: pesos, calidad, precio y motivo se fijan después")
  }
  e.record.set("codigo", u.generarCodigo(e.app, "lotes", "codigo", "LOTE"))
  e.record.set("estado", "anunciado")
  u.numeroPositivo(e.record.get("cantidad_estimada"), "La cantidad estimada")
  u.fechaNoPasada(e.record.get("fecha_prevista"), "La fecha prevista")
  e.next()
}, "lotes")

// El alta de un lote también deja constancia en el historial. Se usa el hook
// de modelo (después de guardar) para que el evento apunte a un id válido;
// las transiciones posteriores usan sus propias rutas.
onRecordAfterCreateSuccess((e) => {
  const u = require(__hooks + "/lib/agro.js")
  if (!u.existeEvento(e.app, e.record.id, "anunciado")) {
    u.crearEvento(e.app, e.record.id, "anunciado", "Lote anunciado", "panel")
  }
  e.next()
}, "lotes")

// Campos derivados: se exponen en la respuesta pero no se almacenan.
onRecordEnrich((e) => {
  const u = require(__hooks + "/lib/agro.js")
  const r = e.record
  r.withCustomData(true)
  const neto = u.pesoNeto(r)
  const calidad = r.getString("calidad")
  const vencimiento = u.vencimientoLote(e.app, r)

  r.set("peso_neto", neto > 0 ? neto : 0)
  r.set("factor_calidad", u.factorCalidad(calidad))
  r.set("valor_lote", u.valorLote(r))
  r.set("vencimiento", vencimiento)
  r.set("existencia", u.existenciaLote(e.app, r.id, neto))
  r.set("vencido", vencimiento ? u.fechaOnly(vencimiento) < u.hoy() : false)

  e.next()
}, "lotes")

onRecordEnrich((e) => {
  const u = require(__hooks + "/lib/agro.js")
  const r = e.record
  r.withCustomData(true)
  const acreditado = u.acreditado(e.app, r.id)
  const pagado = u.pagado(e.app, r.id)
  r.set("total_acreditado", acreditado)
  r.set("total_pagado", pagado)
  r.set("saldo_pendiente", acreditado - pagado)
  e.next()
}, "productores")

onRecordEnrich((e) => {
  const u = require(__hooks + "/lib/agro.js")
  const r = e.record
  r.withCustomData(true)
  const resultado = new DynamicModel({ total: -0 })
  e.app.db()
    .newQuery(
      "SELECT COALESCE(SUM((l.peso_bruto - l.peso_recipiente) - " +
      "(SELECT COALESCE(SUM(d.cantidad), 0) FROM despachos d WHERE d.lote = l.id)), 0) AS total " +
      "FROM lotes l WHERE l.producto = {:producto} AND l.estado = 'aceptado'"
    )
    .bind({ producto: r.id })
    .one(resultado)
  r.set("existencia_total", parseFloat(resultado.total || 0))
  r.set("factores_calidad", { A: 1, B: 0.7, C: 0.4 })
  e.next()
}, "productos")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  if (e.app.countRecords("lotes", $dbx.hashExp({ productor: e.record.id })) > 0 ||
      e.app.countRecords("pagos", $dbx.hashExp({ productor: e.record.id })) > 0) {
    u.fail("No se puede borrar un productor con lotes o pagos asociados")
  }
  e.next()
}, "productores")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  if (e.app.countRecords("lotes", $dbx.hashExp({ producto: e.record.id })) > 0) {
    u.fail("No se puede borrar un producto con lotes asociados")
  }
  e.next()
}, "productos")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  if (e.app.countRecords("despachos", $dbx.hashExp({ punto_venta: e.record.id })) > 0) {
    u.fail("No se puede borrar un punto de venta con despachos asociados")
  }
  e.next()
}, "puntos_venta")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los lotes no se borran; se cancelan o rechazan según corresponda")
}, "lotes")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los eventos del historial son inmutables")
}, "eventos_lote")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los despachos no se borran")
}, "despachos")

onRecordDeleteRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los pagos no se borran")
}, "pagos")

onRecordUpdateRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los eventos del historial son inmutables")
}, "eventos_lote")

onRecordUpdateRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los despachos no se editan")
}, "despachos")

onRecordUpdateRequest((e) => {
  const u = require(__hooks + "/lib/agro.js")
  u.fail("Los pagos no se editan")
}, "pagos")
