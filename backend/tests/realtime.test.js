const assert = require("node:assert/strict")
const { test } = require("node:test")

// Comprueba las suscripciones en tiempo real de PocketBase (SSE), el mismo
// mecanismo que usan el panel web y la app móvil: un cambio hecho por un
// cliente debe llegar a otro sin recargar. Requiere PocketBase en PB_URL.

const BASE = process.env.PB_URL || "http://127.0.0.1:8090"

async function json(method, path, body) {
  const r = await fetch(BASE + path, {
    method,
    headers: { "Content-Type": "application/json" },
    body: body === undefined ? undefined : JSON.stringify(body),
  })
  return { status: r.status, datos: await r.json().catch(() => ({})) }
}

// Abre el flujo SSE y devuelve los eventos recibidos.
async function abrirSuscripcion(temas) {
  const controlador = new AbortController()
  const respuesta = await fetch(BASE + "/api/realtime", {
    signal: controlador.signal,
  })
  const lector = respuesta.body.getReader()
  const decodificador = new TextDecoder()
  const eventos = []
  let pendiente = ""
  let alConectar
  const conectado = new Promise((resolve) => (alConectar = resolve))

  ;(async () => {
    try {
      for (;;) {
        const { done, value } = await lector.read()
        if (done) break
        pendiente += decodificador.decode(value, { stream: true })
        const bloques = pendiente.split("\n\n")
        pendiente = bloques.pop()
        for (const bloque of bloques) {
          const nombre = (bloque.match(/^event:(.*)$/m) || [])[1]?.trim()
          const datos = (bloque.match(/^data:(.*)$/m) || [])[1]
          if (!nombre || !datos) continue
          const contenido = JSON.parse(datos)
          if (nombre === "PB_CONNECT") alConectar(contenido.clientId)
          else eventos.push({ nombre, contenido })
        }
      }
    } catch (e) {
      // El flujo se cierra al terminar la prueba.
    }
  })()

  const clientId = await conectado
  const alta = await json("POST", "/api/realtime", {
    clientId,
    subscriptions: temas,
  })
  assert.equal(alta.status, 204)
  return { eventos, cerrar: () => controlador.abort() }
}

async function esperar(condicion, ms = 4000) {
  const limite = Date.now() + ms
  while (Date.now() < limite) {
    if (condicion()) return true
    await new Promise((r) => setTimeout(r, 50))
  }
  return false
}

test("los cambios de un lote llegan por suscripción sin recargar", async () => {
  const sufijo = String(Date.now()).slice(-7)
  const productor = await json("POST", "/api/collections/productores/records", {
    nombre: "Productor RT " + sufijo,
    telefono: "7" + sufijo,
    direccion: "Tiempo real",
  })
  assert.equal(productor.status, 200, JSON.stringify(productor.datos))
  const productos = await json("GET", "/api/collections/productos/records?perPage=1")
  const producto = productos.datos.items[0]

  const suscripcion = await abrirSuscripcion(["lotes", "eventos_lote"])
  try {
    const lote = await json("POST", "/api/collections/lotes/records", {
      productor: productor.datos.id,
      producto: producto.id,
      cantidad_estimada: 40,
      fecha_prevista: new Date(Date.now() + 86400000).toISOString(),
    })
    assert.equal(lote.status, 200, JSON.stringify(lote.datos))

    assert.ok(
      await esperar(() =>
        suscripcion.eventos.some(
          (e) =>
            e.nombre === "lotes" &&
            e.contenido.action === "create" &&
            e.contenido.record.id === lote.datos.id,
        ),
      ),
      "no llegó el evento de creación del lote",
    )

    const cancelacion = await json(
      "POST",
      `/api/agro/lotes/${lote.datos.id}/cancelar`,
      { origen: "movil" },
    )
    assert.equal(cancelacion.status, 200, JSON.stringify(cancelacion.datos))

    assert.ok(
      await esperar(() =>
        suscripcion.eventos.some(
          (e) =>
            e.nombre === "lotes" &&
            e.contenido.action === "update" &&
            e.contenido.record.id === lote.datos.id &&
            e.contenido.record.estado === "cancelado",
        ),
      ),
      "no llegó el cambio de estado a cancelado",
    )
    assert.ok(
      await esperar(() =>
        suscripcion.eventos.some(
          (e) =>
            e.nombre === "eventos_lote" &&
            e.contenido.record.lote === lote.datos.id &&
            e.contenido.record.estado === "cancelado",
        ),
      ),
      "no llegó el evento de historial",
    )
  } finally {
    suscripcion.cerrar()
  }
})
