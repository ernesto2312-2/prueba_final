import { useCallback, useEffect, useState } from 'react'
import { repositorios } from '../../repositories/index.js'
import { ESTADOS, diasParaVencer, mensajeError, num } from '../../models/domain.js'

const VACIO = {
  porEstado: ESTADOS.map((estado) => ({ estado, total: 0 })),
  kilosPorProducto: [],
  proximos: [],
  deudaTotal: 0,
  totalLotes: 0,
}

export function useDashboard() {
  const [datos, setDatos] = useState(VACIO)
  const [loading, setLoading] = useState(true)
  const [cargado, setCargado] = useState(false)
  const [error, setError] = useState('')

  const cargar = useCallback(async () => {
    setLoading(true)
    try {
      const [lotes, productos, productores] = await Promise.all([
        repositorios.lotes.listar({ sort: 'codigo', perPage: 500 }),
        repositorios.productos.listar({ sort: 'nombre', perPage: 500 }),
        repositorios.productores.listar({ sort: 'codigo', perPage: 500 }),
      ])
      const items = lotes.items || []
      const nombres = Object.fromEntries((productos.items || []).map((p) => [p.id, p.nombre]))

      const porEstado = ESTADOS.map((estado) => ({
        estado,
        total: items.filter((l) => l.estado === estado).length,
      }))

      const kilosPorProducto = (productos.items || []).map((p) => ({
        id: p.id,
        nombre: p.nombre,
        kilos: items
          .filter((l) => l.producto === p.id && l.estado === 'aceptado')
          .reduce((suma, l) => suma + num(l.existencia), 0),
      }))

      const proximos = items
        .filter((l) => l.estado === 'aceptado' && num(l.existencia) > 0)
        .map((l) => ({ ...l, dias: diasParaVencer(l.vencimiento), nombreProducto: nombres[l.producto] || '—' }))
        .filter((l) => l.vencido || (l.dias !== null && l.dias <= 7))
        .sort((a, b) => (a.dias ?? 999) - (b.dias ?? 999))

      setDatos({
        porEstado,
        kilosPorProducto,
        proximos,
        deudaTotal: (productores.items || []).reduce((suma, p) => suma + num(p.saldo_pendiente), 0),
        totalLotes: items.length,
      })
      setError('')
    } catch (e) {
      setError(mensajeError(e))
    } finally {
      setLoading(false)
      setCargado(true)
    }
  }, [])

  useEffect(() => {
    cargar()
  }, [cargar])

  useEffect(() => {
    let activo = true
    let cancelaciones = []
    const repos = [repositorios.lotes, repositorios.productos, repositorios.productores, repositorios.pagos]
    Promise.all(repos.map((r) => r.suscribir(() => activo && cargar())))
      .then((fns) => {
        if (activo) cancelaciones = fns
        else fns.forEach((fn) => typeof fn === 'function' && fn())
      })
      .catch((e) => activo && setError(mensajeError(e)))
    return () => {
      activo = false
      cancelaciones.forEach((fn) => typeof fn === 'function' && fn())
    }
  }, [cargar])

  return { datos, loading, cargado, error, recargar: cargar }
}
