import { createContext, useContext } from 'react'

// Estado de conexión compartido por el panel. El Layout hace una sola
// comprobación y las páginas lo consultan para bloquear acciones de escritura.
export const ConexionContext = createContext(true)

export function useConexionPanel() {
  return useContext(ConexionContext)
}
