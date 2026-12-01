import { useCallback, useEffect, useState } from 'react'
import { mensajeError } from '../models/domain.js'

// ViewModel genérico de listado: carga datos, mantiene el estado de la
// interfaz y se resuscribe a los cambios en tiempo real. La baja de la
// suscripción se hace siempre al desmontar el componente.
export function useCollection(repositorio, opciones = {}) {
  const { filter = '', sort = '-created', perPage = 200 } = opciones
  const [items, setItems] = useState([])
  const [total, setTotal] = useState(0)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  const recargar = useCallback(async () => {
    setLoading(true)
    try {
      const respuesta = await repositorio.listar({ filter, sort, perPage })
      setItems(respuesta.items || [])
      setTotal(respuesta.totalItems || 0)
      setError('')
    } catch (e) {
      setError(mensajeError(e))
    } finally {
      setLoading(false)
    }
  }, [repositorio, filter, sort, perPage])

  useEffect(() => {
    recargar()
  }, [recargar])

  useEffect(() => {
    let activo = true
    let cancelar = null

    repositorio
      .suscribir(() => {
        if (activo) recargar()
      })
      .then((fn) => {
        if (activo) cancelar = fn
        else if (typeof fn === 'function') fn()
      })
      .catch((e) => {
        if (activo) setError(mensajeError(e))
      })

    return () => {
      activo = false
      if (typeof cancelar === 'function') cancelar()
    }
  }, [repositorio, recargar])

  return { items, total, loading, error, recargar }
}
