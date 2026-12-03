import { useEffect, useState } from 'react'
import { pb } from '../services/pocketbase.js'

// Comprueba el servidor al abrir el panel y cada 30 s. También reacciona a los
// eventos del navegador para que el indicador no mienta cuando se cae la red.
export function useConexion() {
  const [conectado, setConectado] = useState(() => (typeof navigator === 'undefined' ? true : navigator.onLine))

  useEffect(() => {
    let activo = true
    let temporizador = null

    async function revisar() {
      try {
        await pb.health.check({ requestKey: null })
        if (activo) setConectado(true)
      } catch {
        if (activo) setConectado(false)
      }
      if (activo) temporizador = window.setTimeout(revisar, 30000)
    }

    function alCambiarRed() {
      if (!navigator.onLine) {
        setConectado(false)
        return
      }
      window.clearTimeout(temporizador)
      revisar()
    }

    revisar()
    window.addEventListener('online', alCambiarRed)
    window.addEventListener('offline', alCambiarRed)
    return () => {
      activo = false
      window.clearTimeout(temporizador)
      window.removeEventListener('online', alCambiarRed)
      window.removeEventListener('offline', alCambiarRed)
    }
  }, [])

  return conectado
}
