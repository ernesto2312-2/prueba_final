import { pb, llamadaApi } from '../services/pocketbase.js'
import { crearRepositorio } from './baseRepository.js'

const productoresBase = crearRepositorio(pb, 'productores')
const productosBase = crearRepositorio(pb, 'productos')
const puntosBase = crearRepositorio(pb, 'puntos_venta')
const lotesBase = crearRepositorio(pb, 'lotes')
const eventosBase = crearRepositorio(pb, 'eventos_lote')
const despachosBase = crearRepositorio(pb, 'despachos')
const pagosBase = crearRepositorio(pb, 'pagos')

export const repositorios = {
  productores: productoresBase,
  productos: productosBase,
  puntosVenta: puntosBase,
  lotes: {
    ...lotesBase,
    recepcion: (id, datos) => llamadaApi('POST', `/api/agro/lotes/${id}/recepcion`, datos),
    control: (id, datos) => llamadaApi('POST', `/api/agro/lotes/${id}/control`, datos),
    aceptar: (id, datos) => llamadaApi('POST', `/api/agro/lotes/${id}/aceptar`, datos),
    rechazar: (id, datos) => llamadaApi('POST', `/api/agro/lotes/${id}/rechazar`, datos),
    cancelar: (id, datos) => llamadaApi('POST', `/api/agro/lotes/${id}/cancelar`, datos),
    crearAnuncio: (datos, archivos) => {
      const cuerpo = new FormData()
      Object.entries(datos).forEach(([clave, valor]) => cuerpo.append(clave, valor))
      ;(archivos || []).slice(0, 3).forEach((archivo) => cuerpo.append('fotos', archivo))
      return pb.collection('lotes').create(cuerpo)
    },
    urlFoto: (lote, archivo) => pb.files.getURL(lote, archivo, { thumb: '160x160' }),
    eventos: (id) =>
      eventosBase.listar({
        filter: `lote="${id}"`,
        sort: 'fecha',
      }),
  },
  eventos: eventosBase,
  despachos: {
    ...despachosBase,
    registrar: (datos) => llamadaApi('POST', '/api/agro/despachos', datos),
  },
  pagos: {
    ...pagosBase,
    registrar: (datos) => llamadaApi('POST', '/api/agro/pagos', datos),
  },
}

export function filtroTexto(campo, texto) {
  const limpio = String(texto || '').trim().replace(/"/g, '\\"')
  return limpio ? `~${campo} ~ "${limpio}"` : ''
}
