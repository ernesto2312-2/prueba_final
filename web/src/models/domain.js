export const ESTADOS = [
  'anunciado',
  'recibido',
  'en_control',
  'aceptado',
  'rechazado',
  'cancelado',
]

export const ESTADOS_FINALES = ['aceptado', 'rechazado', 'cancelado']

export const CALIDADES = ['A', 'B', 'C']

export const FACTORES = { A: 1, B: 0.7, C: 0.4 }

export const num = (valor) => Number(valor || 0)

export function dinero(valor) {
  return new Intl.NumberFormat('es-NI', {
    style: 'currency',
    currency: 'NIO',
    maximumFractionDigits: 2,
  }).format(num(valor))
}

export function kilos(valor) {
  return `${new Intl.NumberFormat('es-NI', { maximumFractionDigits: 2 }).format(num(valor))} kg`
}

export function fecha(valor) {
  if (!valor) return '—'
  const f = new Date(valor)
  if (Number.isNaN(f.getTime())) return String(valor).slice(0, 10)
  return new Intl.DateTimeFormat('es-NI', { dateStyle: 'medium' }).format(f)
}

export function fechaHora(valor) {
  if (!valor) return '—'
  const f = new Date(valor)
  if (Number.isNaN(f.getTime())) return String(valor).slice(0, 16)
  return new Intl.DateTimeFormat('es-NI', { dateStyle: 'medium', timeStyle: 'short' }).format(f)
}

export function diasParaVencer(vencimiento) {
  if (!vencimiento) return null
  const hoy = new Date()
  hoy.setHours(0, 0, 0, 0)
  const fin = new Date(String(vencimiento).slice(0, 10) + 'T00:00:00')
  if (Number.isNaN(fin.getTime())) return null
  return Math.round((fin - hoy) / 86400000)
}

export function estadoVencimiento(lote) {
  if (lote?.vencido) return 'vencido'
  const dias = diasParaVencer(lote?.vencimiento)
  if (dias === null) return 'sin_fecha'
  if (dias <= 7) return 'proximo'
  return 'vigente'
}

export function hoyISO() {
  return new Date().toISOString().slice(0, 10)
}

export function mensajeError(error) {
  const estado = error?.status ?? error?.response?.code ?? null
  const mensaje = error?.message || error?.response?.message || String(error)
  // El SDK usa el estado 0 para fallos de red; no conviene mostrar el texto
  // genérico en inglés ni confundirlo con un error de reglas del servidor.
  if (estado === 0 || /failed to fetch|networkerror|load failed/i.test(mensaje)) {
    return 'No se pudo contactar con el servidor'
  }
  return mensaje.replace(/\.$/, '')
}

export function textoEstado(estado) {
  const texto = String(estado || '').replaceAll('_', ' ')
  return texto ? texto.charAt(0).toUpperCase() + texto.slice(1) : texto
}
