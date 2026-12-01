const assert = require("node:assert/strict")
const { test } = require("node:test")

const BASE = process.env.PB_URL || "http://127.0.0.1:8090"

async function api(method, path, body) {
  const respuesta = await fetch(BASE + path, {
    method,
    headers: { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  })
  const texto = await respuesta.text()
  let datos
  try {
    datos = JSON.parse(texto)
  } catch (e) {
    datos = texto
  }
  return { status: respuesta.status, datos }
}

async function listar(coleccion, filtro) {
  const r = await api("GET", `/api/collections/${coleccion}/records?perPage=500${filtro || ""}`)
  assert.equal(r.status, 200, JSON.stringify(r.datos))
  return r.datos.items
}

async function porCodigo(coleccion, codigo) {
  const items = await listar(coleccion, `&filter=${encodeURIComponent(`codigo="${codigo}"`)}`)
  assert.equal(items.length, 1, `No se encontró ${codigo}`)
  return items[0]
}

async function crear(coleccion, cuerpo) {
  const r = await api("POST", `/api/collections/${coleccion}/records`, cuerpo)
  assert.equal(r.status, 200, JSON.stringify(r.datos))
  return r.datos
}

test("reglas del backend contra la API directa", async (t) => {
  const sufijo = String(Date.now()).slice(-7)
  const telefono = "7" + sufijo.slice(-7)

  const salud = await api("GET", "/api/health")
  assert.equal(salud.status, 200)
  assert.equal(salud.datos.message, "API is healthy.")

  let productor, producto, punto, lote

  await t.test("códigos generados y teléfono validado por el servidor", async () => {
    productor = await crear("productores", {
      nombre: "Productor Prueba",
      telefono,
      direccion: "Finca de prueba",
      codigo: "INTENTO-FALSIFICAR",
    })
    assert.match(productor.codigo, /^PROD-\d{5}$/)

    const duplicado = await api("POST", "/api/collections/productores/records", {
      nombre: "Duplicado",
      telefono,
    })
    assert.equal(duplicado.status, 400)

    const corto = await api("POST", "/api/collections/productores/records", {
      nombre: "Corto",
      telefono: "123",
    })
    assert.equal(corto.status, 400)
  })

  await t.test("el lote nace anunciado y no acepta datos cerrados del cliente", async () => {
    producto = await crear("productos", {
      nombre: "Producto Prueba " + sufijo,
      precio_actual: 10,
      vida_util_dias: 30,
    })
    punto = (await listar("puntos_venta"))[0]

    const cerrado = await api("POST", "/api/collections/lotes/records", {
      productor: productor.id,
      producto: producto.id,
      cantidad_estimada: 100,
      fecha_prevista: new Date(Date.now() + 86400000).toISOString(),
      estado: "aceptado",
      codigo: "LOTE-FALSO",
      peso_bruto: 999,
      calidad: "A",
    })
    assert.equal(cerrado.status, 400)

    lote = await crear("lotes", {
      productor: productor.id,
      producto: producto.id,
      cantidad_estimada: 100,
      fecha_prevista: new Date(Date.now() + 86400000).toISOString(),
    })
    assert.equal(lote.estado, "anunciado")
    assert.match(lote.codigo, /^LOTE-\d{5}$/)
    assert.equal(lote.peso_bruto, 0)

    const antigua = await api("POST", "/api/collections/lotes/records", {
      productor: productor.id,
      producto: producto.id,
      cantidad_estimada: 100,
      fecha_prevista: "2020-01-01",
    })
    assert.equal(antigua.status, 400)
  })

  await t.test("no se pueden saltar estados", async () => {
    const salto = await api("POST", `/api/agro/lotes/${lote.id}/aceptar`, { calidad: "A" })
    assert.equal(salto.status, 400)
  })

  await t.test("transiciones, pesaje y eventos coherentes", async () => {
    const recepcion = await api("POST", `/api/agro/lotes/${lote.id}/recepcion`, {
      peso_bruto: 100,
      peso_recipiente: 2,
    })
    assert.equal(recepcion.status, 200, JSON.stringify(recepcion.datos))
    assert.equal(recepcion.datos.estado, "recibido")
    assert.equal(recepcion.datos.peso_neto, 98)

    const control = await api("POST", `/api/agro/lotes/${lote.id}/control`, {})
    assert.equal(control.status, 200)
    assert.equal(control.datos.estado, "en_control")

    const sinMotivo = await api("POST", `/api/agro/lotes/${lote.id}/rechazar`, { motivo: "" })
    assert.equal(sinMotivo.status, 400)

    const aceptar = await api("POST", `/api/agro/lotes/${lote.id}/aceptar`, { calidad: "A", origen: "panel" })
    assert.equal(aceptar.status, 200, JSON.stringify(aceptar.datos))
    assert.equal(aceptar.datos.estado, "aceptado")
    assert.equal(aceptar.datos.precio_kg_congelado, 10)
    assert.equal(aceptar.datos.valor_lote, 980)

    const eventos = await listar("eventos_lote", `&filter=${encodeURIComponent(`lote="${lote.id}"`)}`)
    assert.deepEqual(
      eventos.map((e) => e.estado).sort(),
      ["aceptado", "anunciado", "en_control", "recibido"],
    )

    const editar = await api("PATCH", `/api/collections/eventos_lote/records/${eventos[0].id}`, { detalle: "HACK" })
    assert.ok(editar.status === 400 || editar.status === 403)
  })

  await t.test("el precio congelado no cambia con el catálogo", async () => {
    const actualizar = await api("PATCH", `/api/collections/productos/records/${producto.id}`, { precio_actual: 99 })
    assert.equal(actualizar.status, 200)
    const r = await api("GET", `/api/collections/lotes/records/${lote.id}`)
    assert.equal(r.datos.precio_kg_congelado, 10)
    assert.equal(r.datos.valor_lote, 980)
  })

  await t.test("FEFO y lotes vencidos se rechazan en el servidor", async () => {
    const anterior = await porCodigo("lotes", "LOTE-00010")
    const posterior = await porCodigo("lotes", "LOTE-00011")
    const vencido = await porCodigo("lotes", "LOTE-00012")

    const fefo = await api("POST", "/api/agro/despachos", {
      lote: posterior.id,
      punto_venta: punto.id,
      cantidad: 1,
    })
    assert.equal(fefo.status, 400)
    assert.match(fefo.datos.message, /FEFO/)

    const vencimiento = await api("POST", "/api/agro/despachos", {
      lote: vencido.id,
      punto_venta: punto.id,
      cantidad: 1,
    })
    assert.equal(vencimiento.status, 400)
    assert.match(vencimiento.datos.message, /vencido/)

    const exceso = await api("POST", "/api/agro/despachos", {
      lote: anterior.id,
      punto_venta: punto.id,
      cantidad: anterior.existencia + 1,
    })
    assert.equal(exceso.status, 400)
  })

  await t.test("despachos parciales y concurrencia sin sobreconsumo", async () => {
    const parcial = await api("POST", "/api/agro/despachos", {
      lote: lote.id,
      punto_venta: punto.id,
      cantidad: 40,
    })
    assert.equal(parcial.status, 200, JSON.stringify(parcial.datos))

    const resultados = await Promise.all([
      api("POST", "/api/agro/despachos", { lote: lote.id, punto_venta: punto.id, cantidad: 30 }),
      api("POST", "/api/agro/despachos", { lote: lote.id, punto_venta: punto.id, cantidad: 30 }),
    ])
    const estados = resultados.map((r) => r.status).sort()
    assert.deepEqual(estados, [200, 400], JSON.stringify(resultados))

    const actualizado = await api("GET", `/api/collections/lotes/records/${lote.id}`)
    assert.equal(actualizado.datos.existencia, 28)
  })

  await t.test("pagos parciales, saldo cero, sobrepago y concurrencia", async () => {
    const PRODUCTOR = await porCodigo("productores", productor.codigo)
    assert.equal(PRODUCTOR.saldo_pendiente, 980)
    assert.equal(PRODUCTOR.total_acreditado, 980)

    const parcial = await api("POST", "/api/agro/pagos", { productor: productor.id, monto: 200 })
    assert.equal(parcial.status, 200, JSON.stringify(parcial.datos))

    const resultados = await Promise.all([
      api("POST", "/api/agro/pagos", { productor: productor.id, monto: 400 }),
      api("POST", "/api/agro/pagos", { productor: productor.id, monto: 400 }),
    ])
    assert.deepEqual(resultados.map((r) => r.status).sort(), [200, 400], JSON.stringify(resultados))

    const final = await api("POST", "/api/agro/pagos", { productor: productor.id, monto: 380 })
    assert.equal(final.status, 200, JSON.stringify(final.datos))

    const saldo = await api("GET", `/api/collections/productores/records/${productor.id}`)
    assert.equal(saldo.datos.saldo_pendiente, 0)

    const exceso = await api("POST", "/api/agro/pagos", { productor: productor.id, monto: 1 })
    assert.equal(exceso.status, 400)
  })

  await t.test("historial y registros íntegros tras operaciones", async () => {
    const despachos = await listar("despachos", `&filter=${encodeURIComponent(`lote="${lote.id}"`)}`)
    assert.equal(despachos.length, 2)

    const pagos = await listar("pagos", `&filter=${encodeURIComponent(`productor="${productor.id}"`)}`)
    assert.equal(pagos.length, 3)

    const borrar = await api("DELETE", `/api/collections/pagos/records/${pagos[0].id}`)
    assert.ok(borrar.status === 400 || borrar.status === 403)
  })
})
