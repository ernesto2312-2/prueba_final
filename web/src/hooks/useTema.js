import { useEffect, useState } from 'react'

const CLAVE = 'agroacopio-tema'

function temaPreferido() {
  if (typeof window === 'undefined') return 'claro'
  try {
    const guardado = window.localStorage.getItem(CLAVE)
    if (guardado === 'claro' || guardado === 'oscuro') return guardado
  } catch {
    // Sin localStorage se usa la preferencia del sistema.
  }
  return window.matchMedia('(prefers-color-scheme: dark)').matches
    ? 'oscuro'
    : 'claro'
}

// Aplica el tema al documento y lo recuerda entre visitas.
export function useTema() {
  const [tema, setTema] = useState(temaPreferido)

  useEffect(() => {
    document.documentElement.dataset.theme = tema
    try {
      window.localStorage.setItem(CLAVE, tema)
    } catch {
      // El tema se aplica igualmente en esta visita.
    }
    const meta = document.querySelector('meta[name="theme-color"]')
    if (meta) meta.setAttribute('content', tema === 'oscuro' ? '#0f1712' : '#2e7d32')
  }, [tema])

  const alternar = () => setTema((actual) => (actual === 'oscuro' ? 'claro' : 'oscuro'))

  return { tema, setTema, alternar }
}
