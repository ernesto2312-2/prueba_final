import PocketBase from 'pocketbase'

// Único cliente PocketBase de la aplicación. Las vistas nunca lo importan
// directamente: lo hacen a través de los repositorios.
export const pb = new PocketBase(import.meta.env.VITE_PB_URL || 'http://127.0.0.1:8090')

export async function llamadaApi(method, ruta, cuerpo) {
  return pb.send(ruta, {
    method,
    body: cuerpo === undefined ? undefined : cuerpo,
  })
}
