// Repositorio genérico: única capa que habla con PocketBase para las
// operaciones estándar de una colección. Las vistas no usan el SDK.

export function crearRepositorio(pb, nombre) {
  const coleccion = () => pb.collection(nombre)

  return {
    nombre,
    listar({ filter = '', sort = '-created', perPage = 200 } = {}) {
      return coleccion().getList(1, perPage, {
        filter,
        sort,
        requestKey: null,
      })
    },
    obtener(id) {
      return coleccion().getOne(id, { requestKey: null })
    },
    crear(datos) {
      return coleccion().create(datos)
    },
    actualizar(id, datos) {
      return coleccion().update(id, datos)
    },
    eliminar(id) {
      return coleccion().delete(id)
    },
    suscribir(callback) {
      return coleccion().subscribe('*', callback)
    },
  }
}
