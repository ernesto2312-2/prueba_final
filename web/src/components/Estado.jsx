import { Badge } from './Ui.jsx'
import { estadoVencimiento, textoEstado } from '../models/domain.js'

const TONOS = {
  anunciado: 'azul',
  recibido: 'azul',
  en_control: 'ambar',
  aceptado: 'verde',
  rechazado: 'rojo',
  cancelado: 'gris',
}

export function EstadoLote({ estado }) {
  return <Badge tono={TONOS[estado] || 'neutro'}>{textoEstado(estado)}</Badge>
}

export function EstadoVencimiento({ lote }) {
  const estado = estadoVencimiento(lote)
  const textos = {
    vencido: 'Vencido',
    proximo: 'Próximo a vencer',
    vigente: 'Vigente',
    sin_fecha: 'Sin fecha',
  }
  const tonos = { vencido: 'rojo', proximo: 'ambar', vigente: 'verde', sin_fecha: 'gris' }
  return <Badge tono={tonos[estado]}>{textos[estado]}</Badge>
}
