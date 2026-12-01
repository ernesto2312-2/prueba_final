import { useState } from 'react'
import { mensajeError } from '../models/domain.js'

// ViewModel de una acción: expone estado de ejecución y error legible.
// Las reglas críticas no se replican aquí; el servidor las valida.
export function useAction() {
  const [procesando, setProcesando] = useState(false)
  const [error, setError] = useState('')
  const [ultimo, setUltimo] = useState(null)

  async function ejecutar(accion) {
    setProcesando(true)
    setError('')
    try {
      const resultado = await accion()
      setUltimo(resultado)
      return { ok: true, datos: resultado }
    } catch (e) {
      const mensaje = mensajeError(e)
      setError(mensaje)
      return { ok: false, error: mensaje }
    } finally {
      setProcesando(false)
    }
  }

  return { procesando, error, ultimo, ejecutar, limpiar: () => setError('') }
}
