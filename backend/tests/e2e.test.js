const assert = require("node:assert/strict")
const { test } = require("node:test")

// Prueba de extremo a extremo contra un PocketBase en ejecución. Reproduce el
// recorrido completo: la app móvil anuncia y consulta, el panel recibe y
// clasifica, el inventario despacha por FEFO y la cuenta del productor queda
// cuadrada con los pagos. Requiere `./pocketbase serve` en PB_URL.

const BASE = process.env.PB_URL || "http://127.0.0.1:8090"

// PNG de 1x1 px válido para comprobar la subida real de fotografías.
const PNG = Buffer.from(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==",
  "base64",
)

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

async function subir(fotos) {
  const formulario = new FormData()
  formulario.set("productor", estado.productor.id)
  formulario.set("producto", estado.producto.id)
  formulario.set("cantidad_estimada", "100")
  formulario.set(
    "fecha_prevista",
    new Date(Date.now() + 2 * 86400000).toISOString(),
  )
  fotos.forEach((nombre, indice) => {
    formulario.append(
      "fotos",
      new Blob([PNG], { type: "image/png" }),
      nombre,
    )
  })

  const respuesta = await fetch(BASE + "/api/collections/lotes/records", {
    method: "POST",
    body: formulario,
  })
  const datos = await respuesta.json()
  return { status: respuesta.status, datos }
}

async function listar(coleccion, filtro) {
  const r = await api(
    "GET",
    `/api/collections/${coleccion}/records?perPage=500${filtro || ""}`,
  )
  assert.equal(r.status, 200, JSON.stringify(r.datos))
  return r.datos.items
}

async function anunciarSimple() {
  return api("POST", "/api/collections/lotes/records", {
    productor: estado.productor.id,
    producto: estado.producto.id,
    cantidad_estimada: 100,
    fecha_prevista: new Date(Date.now() + 2 * 86400000).toISOString(),
  })
}

const estado = {}

test("recorrido completo productor, panel, inventario y pagos", async (t) => {
  const sufijo = String(Date.now()).slice(-7)
  const telefono = "8" + sufijo.slice(-7)

  const salud = await api("GET", "/api/health")
  assert.equal(salud.status, 200)
  assert.equal(salud.datos.message, "API is healthy.")

  await t.test("el panel registra productor y producto únicos", async () => {
    const productor = await api("POST", "/api/collections/productores/records", {
      nombre: "Productor E2E " + sufijo,
      telefono,
      direccion: "Comunidad del recorrido completo",
    })
    assert.equal(productor.status, 200, JSON.stringify(productor.datos))
    assert.match(productor.datos.codigo, /^PROD-\d{5}$/)
    estado.productor = productor.datos

    const producto = await api("POST", "/api/collections/productos/records", {
      nombre: "Producto E2E " + sufijo,
      precio_actual: 15.5,
      vida_util_dias: 20,
    })
    assert.equal(producto.status, 200, JSON.stringify(producto.datos))
    estado.producto = producto.datos

    const puntos = await listar("puntos_venta")
    assert.ok(puntos.length >= 1)
    estado.punto = puntos[0]
  })

  await t.test("la app identifica al productor y anuncia con tres fotos", async () => {
    const busqueda = await listar(
      "productores",
      "&filter=" + encodeURIComponent(`codigo="${estado.productor.codigo}"`),
    )
    assert.equal(busqueda.length, 1)
    assert.equal(busqueda[0].nombre, estado.productor.nombre)
    assert.equal(busqueda[0].saldo_pendiente, 0)

    const anuncio = await subir(["foto-1.png", "foto-2.png", "foto-3.png"])
    assert.equal(anuncio.status, 200, JSON.stringify(anuncio.datos))
    assert.equal(anuncio.datos.estado, "anunciado")
    assert.match(anuncio.datos.codigo, /^LOTE-\d{5}$/)
    assert.equal(anuncio.datos.peso_bruto, 0)
    assert.equal(anuncio.datos.fotos.length, 3)
    estado.lote = anuncio.datos

    const foto = await fetch(
      `${BASE}/api/files/lotes/${estado.lote.id}/${estado.lote.fotos[0]}`,
    )
    assert.equal(foto.status, 200)
    assert.equal(foto.headers.get("content-type"), "image/png")

    const eventos = await listar(
      "eventos_lote",
      "&filter=" + encodeURIComponent(`lote="${estado.lote.id}"`),
    )
    assert.deepEqual(eventos.map((e) => e.estado), ["anunciado"])

    const cuatro = await subir([
      "a.png",
      "b.png",
      "c.png",
      "d.png",
    ])
    assert.equal(cuatro.status, 400)
  })

  await t.test("la app cancela un anuncio y el servidor lo impide después", async () => {
    const otro = await anunciarSimple()
    assert.equal(otro.status, 200, JSON.stringify(otro.datos))
    estado.cancelado = otro.datos

    const cancelacion = await api(
      "POST",
      `/api/agro/lotes/${estado.cancelado.id}/cancelar`,
      { motivo: "Cambio de fecha de cosecha" },
    )
    assert.equal(cancelacion.status, 200, JSON.stringify(cancelacion.datos))
    assert.equal(cancelacion.datos.estado, "cancelado")

    const eventos = await listar(
      "eventos_lote",
      "&filter=" + encodeURIComponent(`lote="${estado.cancelado.id}"`),
    )
    assert.deepEqual(
      eventos.map((e) => e.estado).sort(),
      ["anunciado", "cancelado"],
    )

    const repetida = await api(
      "POST",
      `/api/agro/lotes/${estado.cancelado.id}/cancelar`,
      {},
    )
    assert.equal(repetida.status, 400)

    const despacho = await api("POST", "/api/agro/despachos", {
      lote: estado.cancelado.id,
      punto_venta: estado.punto.id,
      cantidad: 1,
    })
    assert.equal(despacho.status, 400)
  })

  await t.test("el panel recibe, controla y acepta con precio congelado", async () => {
    const recepcion = await api(
      "POST",
      `/api/agro/lotes/${estado.lote.id}/recepcion`,
      { peso_bruto: 100, peso_recipiente: 2, origen: "panel" },
    )
    assert.equal(recepcion.status, 200, JSON.stringify(recepcion.datos))
    assert.equal(recepcion.datos.estado, "recibido")
    assert.equal(recepcion.datos.peso_neto, 98)

    const cancelarTarde = await api(
      "POST",
      `/api/agro/lotes/${estado.lote.id}/cancelar`,
      {},
    )
    assert.equal(cancelarTarde.status, 400)

    const control = await api(
      "POST",
      `/api/agro/lotes/${estado.lote.id}/control`,
      { origen: "panel" },
    )
    assert.equal(control.status, 200)
    assert.equal(control.datos.estado, "en_control")

    const aceptar = await api(
      "POST",
      `/api/agro/lotes/${estado.lote.id}/aceptar`,
      { calidad: "A", origen: "panel" },
    )
    assert.equal(aceptar.status, 200, JSON.stringify(aceptar.datos))
    assert.equal(aceptar.datos.estado, "aceptado")
    assert.equal(aceptar.datos.precio_kg_congelado, 15.5)
    assert.equal(aceptar.datos.valor_lote, 1519)

    const historial = await listar(
      "eventos_lote",
      "&filter=" + encodeURIComponent(`lote="${estado.lote.id}"`),
    )
    assert.deepEqual(
      historial.map((e) => e.estado).sort(),
      ["aceptado", "anunciado", "en_control", "recibido"],
    )

    const productor = await api(
      "GET",
      `/api/collections/productores/records/${estado.productor.id}`,
    )
    assert.equal(productor.datos.total_acreditado, 1519)
    assert.equal(productor.datos.saldo_pendiente, 1519)

    const cambiarPrecio = await api(
      "PATCH",
      `/api/collections/productos/records/${estado.producto.id}`,
      { precio_actual: 99 },
    )
    assert.equal(cambiarPrecio.status, 200)

    const lote = await api(
      "GET",
      `/api/collections/lotes/records/${estado.lote.id}`,
    )
    assert.equal(lote.datos.precio_kg_congelado, 15.5)
    assert.equal(lote.datos.valor_lote, 1519)
  })

  await t.test("el inventario despacha por FEFO y controla existencias", async () => {
    const parcial = await api("POST", "/api/agro/despachos", {
      lote: estado.lote.id,
      punto_venta: estado.punto.id,
      cantidad: 30,
    })
    assert.equal(parcial.status, 200, JSON.stringify(parcial.datos))

    const lote = await api(
      "GET",
      `/api/collections/lotes/records/${estado.lote.id}`,
    )
    assert.equal(lote.datos.existencia, 68)

    const exceso = await api("POST", "/api/agro/despachos", {
      lote: estado.lote.id,
      punto_venta: estado.punto.id,
      cantidad: 69,
    })
    assert.equal(exceso.status, 400)

    const resto = await api("POST", "/api/agro/despachos", {
      lote: estado.lote.id,
      punto_venta: estado.punto.id,
      cantidad: 68,
    })
    assert.equal(resto.status, 200)

    const precios = await listar(
      "productos",
      "&filter=" + encodeURIComponent(`id="${estado.producto.id}"`),
    )
    assert.equal(precios[0].precio_actual, 99)
    assert.equal(precios[0].existencia_total, 0)
  })

  await t.test("la cuenta del productor cuadra con pagos parciales", async () => {
    const parcial = await api("POST", "/api/agro/pagos", {
      productor: estado.productor.id,
      monto: 500,
      referencia: "E2E-" + sufijo,
    })
    assert.equal(parcial.status, 200, JSON.stringify(parcial.datos))

    const exceso = await api("POST", "/api/agro/pagos", {
      productor: estado.productor.id,
      monto: 1020,
    })
    assert.equal(exceso.status, 400)

    const resto = await api("POST", "/api/agro/pagos", {
      productor: estado.productor.id,
      monto: 1019,
    })
    assert.equal(resto.status, 200, JSON.stringify(resto.datos))

    const productor = await api(
      "GET",
      `/api/collections/productores/records/${estado.productor.id}`,
    )
    assert.equal(productor.datos.total_acreditado, 1519)
    assert.equal(productor.datos.total_pagado, 1519)
    assert.equal(productor.datos.saldo_pendiente, 0)

    const pagos = await listar(
      "pagos",
      "&filter=" + encodeURIComponent(`productor="${estado.productor.id}"`),
    )
    assert.equal(pagos.length, 2)
  })

  await t.test("el rechazo exige motivo y no genera saldo", async () => {
    const anuncio = await anunciarSimple()
    assert.equal(anuncio.status, 200, JSON.stringify(anuncio.datos))
    const rechazado = anuncio.datos

    await api("POST", `/api/agro/lotes/${rechazado.id}/recepcion`, {
      peso_bruto: 50,
      peso_recipiente: 0,
    })
    await api("POST", `/api/agro/lotes/${rechazado.id}/control`, {})

    const sinMotivo = await api(
      "POST",
      `/api/agro/lotes/${rechazado.id}/rechazar`,
      { motivo: "   " },
    )
    assert.equal(sinMotivo.status, 400)

    const motivo = "Producto con daño mecánico"
    const rechazo = await api(
      "POST",
      `/api/agro/lotes/${rechazado.id}/rechazar`,
      { motivo, origen: "panel" },
    )
    assert.equal(rechazo.status, 200, JSON.stringify(rechazo.datos))
    assert.equal(rechazo.datos.estado, "rechazado")
    assert.equal(rechazo.datos.motivo_rechazo, motivo)

    const productor = await api(
      "GET",
      `/api/collections/productores/records/${estado.productor.id}`,
    )
    assert.equal(productor.datos.total_acreditado, 1519)
  })
})
