import { useState } from 'react'
import {
  Campo,
  Card,
  Confirmar,
  ErrorBanner,
  Modal,
  PageHeader,
  Tabla,
} from '../../components/Ui.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { useAction } from '../../hooks/useAction.js'
import { useConexionPanel } from '../../components/ConexionContext.jsx'
import { repositorios } from '../../repositories/index.js'
import { fecha, kilos } from '../../models/domain.js'

const VACIO = { nombre: '', direccion: '' }

export default function PuntosVentaPage() {
  const [creando, setCreando] = useState(false)
  const [borrando, setBorrando] = useState(null)
  const [seleccionado, setSeleccionado] = useState(null)
  const [formulario, setFormulario] = useState(VACIO)
  const puntos = useCollection(repositorios.puntosVenta, { sort: 'nombre' })
  const lotes = useCollection(repositorios.lotes, { sort: 'codigo' })
  const despachos = useCollection(repositorios.despachos, {
    filter: seleccionado ? `punto_venta="${seleccionado.id}"` : 'id="__ninguno__"',
    sort: '-fecha',
  })
  const accion = useAction()
  const conectado = useConexionPanel()

  const codigoLote = (id) => lotes.items.find((l) => l.id === id)?.codigo || '—'

  async function guardar(e) {
    e.preventDefault()
    const r = await accion.ejecutar(() => repositorios.puntosVenta.crear(formulario))
    if (r.ok) {
      setCreando(false)
      setFormulario(VACIO)
      await puntos.recargar()
    }
  }

  async function confirmarBorrado() {
    const r = await accion.ejecutar(() => repositorios.puntosVenta.eliminar(borrando.id))
    if (r.ok) {
      setBorrando(null)
      await puntos.recargar()
    }
  }

  return (
    <>
      <PageHeader
        titulo="Puntos de venta"
        descripcion="Destinos de los despachos y su historial asociado."
        acciones={<button type="button" className="boton" onClick={() => setCreando(true)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Nuevo punto</button>}
      />
      <ErrorBanner mensaje={puntos.error || lotes.error || accion.error} onClose={accion.limpiar} />

      <Card>
        {puntos.loading && puntos.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'nombre', titulo: 'Nombre', render: (p) => <strong>{p.nombre}</strong> },
              { clave: 'direccion', titulo: 'Dirección', render: (p) => p.direccion || '—' },
              {
                clave: 'acciones',
                titulo: 'Acciones',
                render: (p) => (
                  <div className="acciones">
                    <button type="button" className="enlace-interno" onClick={() => setSeleccionado(p)}>Historial</button>
                    <button type="button" className="enlace-interno enlace-interno--rojo" onClick={() => setBorrando(p)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Eliminar</button>
                  </div>
                ),
              },
            ]}
            filas={puntos.items}
            vacio="No hay puntos de venta registrados."
          />
        )}
      </Card>

      {creando && (
        <Modal titulo="Nuevo punto de venta" onCerrar={() => setCreando(false)}>
          <form onSubmit={guardar} className="formulario">
            <Campo etiqueta="Nombre">
              <input required value={formulario.nombre} onChange={(e) => setFormulario({ ...formulario, nombre: e.target.value })} />
            </Campo>
            <Campo etiqueta="Dirección">
              <input value={formulario.direccion} onChange={(e) => setFormulario({ ...formulario, direccion: e.target.value })} />
            </Campo>
            <ErrorBanner mensaje={accion.error} />
            <div className="acciones">
              <button type="button" className="boton boton--secundario" onClick={() => setCreando(false)}>Cancelar</button>
              <button type="submit" className="boton" disabled={accion.procesando || !conectado}>{accion.procesando ? 'Guardando…' : 'Guardar'}</button>
            </div>
          </form>
        </Modal>
      )}

      {seleccionado && (
        <Modal titulo={`Despachos a ${seleccionado.nombre}`} onCerrar={() => setSeleccionado(null)} ancho="ancho">
          <Tabla
            columnas={[
              { clave: 'fecha', titulo: 'Fecha', render: (d) => fecha(d.fecha) },
              { clave: 'cantidad', titulo: 'Cantidad', render: (d) => kilos(d.cantidad) },
              { clave: 'lote', titulo: 'Lote', render: (d) => codigoLote(d.lote) },
            ]}
            filas={despachos.items}
            vacio="Este punto de venta no tiene despachos registrados."
          />
        </Modal>
      )}

      {borrando && (
        <Modal titulo="Eliminar punto de venta" onCerrar={() => setBorrando(null)}>
          <Confirmar
            mensaje={`¿Eliminar ${borrando.nombre}? El servidor lo impedirá si tiene despachos asociados.`}
            onConfirmar={confirmarBorrado}
            onCancelar={() => setBorrando(null)}
            procesando={accion.procesando}
            bloqueado={!conectado}
          />
          <ErrorBanner mensaje={accion.error} />
        </Modal>
      )}
    </>
  )
}
