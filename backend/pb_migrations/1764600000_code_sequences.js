/// <reference path="../pb_data/types.d.ts" />

// Secuencias atómicas para los códigos generados por el servidor.
//
// Antes el código se calculaba con MAX(codigo) + 1. Dos altas simultáneas
// leían el mismo máximo y una de ellas chocaba con el índice único. La tabla
// de secuencias resuelve la carrera con un UPSERT ... RETURNING ejecutado por
// SQLite, que serializa la escritura y entrega un número distinto a cada
// petición.

migrate((app) => {
  app.db()
    .newQuery(
      "CREATE TABLE IF NOT EXISTS secuencias_codigo (" +
      "prefijo TEXT PRIMARY KEY, " +
      "ultimo INTEGER NOT NULL" +
      ")",
    )
    .execute()

  function inicializar(prefijo, coleccion) {
    var resultado = new DynamicModel({ maximo: 0 })
    app.db()
      .newQuery(
        "SELECT COALESCE(MAX(CAST(SUBSTR(codigo, LENGTH({:prefijo}) + 2) AS INTEGER)), 0) AS maximo " +
        "FROM " + coleccion + " WHERE codigo LIKE {:patron}",
      )
      .bind({ prefijo: prefijo, patron: prefijo + "-%" })
      .one(resultado)

    app.db()
      .newQuery(
        "INSERT INTO secuencias_codigo (prefijo, ultimo) VALUES ({:prefijo}, {:ultimo}) " +
        "ON CONFLICT(prefijo) DO UPDATE SET ultimo = MAX(ultimo, excluded.ultimo)",
      )
      .bind({
        prefijo: prefijo,
        ultimo: parseInt(resultado.maximo || 0, 10),
      })
      .execute()
  }

  inicializar("PROD", "productores")
  inicializar("LOTE", "lotes")
}, (app) => {
  app.db().newQuery("DROP TABLE IF EXISTS secuencias_codigo").execute()
})
