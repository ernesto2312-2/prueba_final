/// <reference path="../pb_data/types.d.ts" />

// Esquema inicial de AgroAcopio.
// Todas las reglas críticas se refuerzan en pb_hooks; las reglas de API
// aquí definidas bloquean la escritura directa de los registros que solo
// puede generar el servidor (eventos, despachos y pagos).

const camposSistema = [
  { name: "created", type: "autodate", onCreate: true, onUpdate: false, system: true },
  { name: "updated", type: "autodate", onCreate: true, onUpdate: true, system: true },
]

migrate((app) => {
  const settings = app.settings()
  settings.meta.appName = "AgroAcopio"
  app.save(settings)

  const productores = new Collection({
    type: "base",
    name: "productores",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { name: "codigo", type: "text", required: true, max: 32 },
      { name: "nombre", type: "text", required: true, max: 120 },
      { name: "telefono", type: "text", required: true, max: 8 },
      { name: "direccion", type: "text", required: false, max: 240 },
      ...camposSistema,
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productores_codigo ON productores (codigo)",
      "CREATE UNIQUE INDEX idx_productores_telefono ON productores (telefono)",
    ],
  })
  app.save(productores)

  const productos = new Collection({
    type: "base",
    name: "productos",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { name: "nombre", type: "text", required: true, max: 120 },
      { name: "precio_actual", type: "number", required: true, min: 0 },
      { name: "vida_util_dias", type: "number", required: true, min: 1 },
      ...camposSistema,
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_productos_nombre ON productos (nombre)",
    ],
  })
  app.save(productos)

  const puntos = new Collection({
    type: "base",
    name: "puntos_venta",
    listRule: "",
    viewRule: "",
    createRule: "",
    updateRule: "",
    deleteRule: "",
    fields: [
      { name: "nombre", type: "text", required: true, max: 120 },
      { name: "direccion", type: "text", required: false, max: 240 },
      ...camposSistema,
    ],
    indexes: [
      "CREATE INDEX idx_puntos_venta_nombre ON puntos_venta (nombre)",
    ],
  })
  app.save(puntos)

  const estados = ["anunciado", "recibido", "en_control", "aceptado", "rechazado", "cancelado"]

  const lotes = new Collection({
    type: "base",
    name: "lotes",
    listRule: "",
    viewRule: "",
    // La creación directa permite anunciar con fotografías mediante el SDK.
    // La actualización directa está prohibida: las transiciones usan rutas.
    createRule: "",
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "codigo", type: "text", required: true, max: 32 },
      {
        name: "productor",
        type: "relation",
        required: true,
        maxSelect: 1,
        collectionId: productores.id,
        cascadeDelete: false,
      },
      {
        name: "producto",
        type: "relation",
        required: true,
        maxSelect: 1,
        collectionId: productos.id,
        cascadeDelete: false,
      },
      {
        name: "estado",
        type: "select",
        required: true,
        maxSelect: 1,
        values: estados,
      },
      { name: "cantidad_estimada", type: "number", required: true, min: 0 },
      { name: "fecha_prevista", type: "date", required: true },
      { name: "peso_bruto", type: "number", required: false, min: 0 },
      { name: "peso_recipiente", type: "number", required: false, min: 0 },
      { name: "fecha_recepcion", type: "date", required: false },
      {
        name: "calidad",
        type: "select",
        required: false,
        maxSelect: 1,
        values: ["A", "B", "C"],
      },
      { name: "precio_kg_congelado", type: "number", required: false, min: 0 },
      { name: "motivo_rechazo", type: "text", required: false, max: 500 },
      {
        name: "fotos",
        type: "file",
        required: false,
        maxSelect: 3,
        maxSize: 5 * 1024 * 1024,
        mimeTypes: ["image/jpeg", "image/png", "image/webp"],
      },
      ...camposSistema,
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_lotes_codigo ON lotes (codigo)",
      "CREATE INDEX idx_lotes_estado ON lotes (estado)",
      "CREATE INDEX idx_lotes_producto ON lotes (producto)",
      "CREATE INDEX idx_lotes_productor ON lotes (productor)",
      "CREATE INDEX idx_lotes_vencimiento_base ON lotes (fecha_recepcion)",
    ],
  })
  app.save(lotes)

  const eventos = new Collection({
    type: "base",
    name: "eventos_lote",
    listRule: "",
    viewRule: "",
    // Solo el servidor puede crear, modificar o borrar eventos.
    createRule: null,
    updateRule: null,
    deleteRule: null,
    fields: [
      {
        name: "lote",
        type: "relation",
        required: true,
        maxSelect: 1,
        collectionId: lotes.id,
        cascadeDelete: false,
      },
      { name: "estado", type: "select", required: true, maxSelect: 1, values: estados },
      { name: "fecha", type: "date", required: true },
      { name: "detalle", type: "text", required: false, max: 500 },
      { name: "origen", type: "text", required: false, max: 20 },
      ...camposSistema,
    ],
    indexes: [
      "CREATE INDEX idx_eventos_lote ON eventos_lote (lote)",
      "CREATE INDEX idx_eventos_fecha ON eventos_lote (fecha)",
    ],
  })
  app.save(eventos)

  const despachos = new Collection({
    type: "base",
    name: "despachos",
    listRule: "",
    viewRule: "",
    createRule: null,
    updateRule: null,
    deleteRule: null,
    fields: [
      {
        name: "lote",
        type: "relation",
        required: true,
        maxSelect: 1,
        collectionId: lotes.id,
        cascadeDelete: false,
      },
      {
        name: "punto_venta",
        type: "relation",
        required: true,
        maxSelect: 1,
        collectionId: puntos.id,
        cascadeDelete: false,
      },
      { name: "cantidad", type: "number", required: true, min: 0 },
      { name: "fecha", type: "date", required: true },
      ...camposSistema,
    ],
    indexes: [
      "CREATE INDEX idx_despachos_lote ON despachos (lote)",
      "CREATE INDEX idx_despachos_punto ON despachos (punto_venta)",
    ],
  })
  app.save(despachos)

  const pagos = new Collection({
    type: "base",
    name: "pagos",
    listRule: "",
    viewRule: "",
    createRule: null,
    updateRule: null,
    deleteRule: null,
    fields: [
      {
        name: "productor",
        type: "relation",
        required: true,
        maxSelect: 1,
        collectionId: productores.id,
        cascadeDelete: false,
      },
      { name: "monto", type: "number", required: true, min: 0 },
      { name: "fecha", type: "date", required: true },
      { name: "referencia", type: "text", required: false, max: 120 },
      ...camposSistema,
    ],
    indexes: [
      "CREATE INDEX idx_pagos_productor ON pagos (productor)",
    ],
  })
  app.save(pagos)
}, (app) => {
  const nombres = ["pagos", "despachos", "eventos_lote", "lotes", "puntos_venta", "productos", "productores"]
  for (let i = 0; i < nombres.length; i++) {
    try {
      app.delete(app.findCollectionByNameOrId(nombres[i]))
    } catch (e) {
      // La colección ya no existe; nada que revertir.
    }
  }
})
