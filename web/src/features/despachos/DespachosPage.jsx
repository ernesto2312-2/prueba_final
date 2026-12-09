import { useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { Campo, Card, ErrorBanner, Modal, PageHeader, Tabla } from '../../components/Ui.jsx'
import { EstadoVencimiento } from '../../components/Estado.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { useAction } from '../../hooks/useAction.js'
import { useConexionPanel } from '../../components/ConexionContext.jsx'
import { repositorios } from '../../repositories/index.js'
import { fecha, fechaHora, kilos } from '../../models/domain.js'

const VACIO = { lote: '', punto_venta: '', cantidad: '' }

export default function DespachosPage() {
  const [formulario, setFormulario] = useState(VACIO)
  const [params] = useSearchParams()
  const [abrir, setAbrir] = useState(() => params.get('nuevo') === '1')
  const despachos = useCollection(repositorios.despachos, { sort: '-fecha' })
  const lotes = useCollection(repositorios.lotes, { filter: 'estado="aceptado"', sort: 'codigo' })
  const puntos = useCollection(repositorios.puntosVenta, { sort: 'nombre' })
  const accion = useAction()
  const conectado = useConexionPanel()

  const disponibles = [...lotes.items]
    .filter((l) => Number(l.existencia) > 0 && !l.vencido)
    .sort((a, b) => String(a.vencimiento || '').localeCompare(String(b.vencimiento || '')))
  const nombreLote = (id) => lotes.items.find((l) => l.id === id)?.codigo || '—'
  const nombrePunto = (id) => puntos.items.find((p) => p.id === id)?.nombre || '—'

  async function registrar(e) {
    e.preventDefault()
    const r = await accion.ejecutar(() =>
      repositorios.despachos.registrar({
        lote: formulario.lote,
        punto_venta: formulario.punto_venta,
        cantidad: Number(formulario.cantidad),
      }),
    )
    if (r.ok) {
      setFormulario(VACIO)
      setAbrir(false)
      await Promise.all([despachos.recargar(), lotes.recargar()])
    }
  }

  return (
    <>
      <PageHeader
        titulo="Despachos"
        descripcion="El servidor aplica FEFO e impide despachar más de la existencia disponible."
        acciones={<button type="button" className="boton" onClick={() => setAbrir(true)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Registrar despacho</button>}
      />
      <ErrorBanner mensaje={despachos.error || lotes.error || accion.error} onClose={accion.limpiar} />

      <Card>
        <h3>Lotes con existencia (ordenados para FEFO)</h3>
        {lotes.loading && lotes.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'codigo', titulo: 'Lote', render: (l) => <strong>{l.codigo}</strong> },
              { clave: 'vencimiento', titulo: 'Vencimiento', render: (l) => fecha(l.vencimiento) },
              { clave: 'situacion', titulo: 'Situación', render: (l) => <EstadoVencimiento lote={l} /> },
              { clave: 'existencia', titulo: 'Disponible', render: (l) => kilos(l.existencia) },
            ]}
            filas={disponibles}
            vacio="No hay lotes disponibles para despachar."
          />
        )}
      </Card>

      <Card>
        <h3>Historial de despachos</h3>
        {despachos.loading && despachos.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'fecha', titulo: 'Fecha', render: (d) => fechaHora(d.fecha) },
              { clave: 'lote', titulo: 'Lote', render: (d) => nombreLote(d.lote) },
              { clave: 'punto_venta', titulo: 'Punto de venta', render: (d) => nombrePunto(d.punto_venta) },
              { clave: 'cantidad', titulo: 'Cantidad', render: (d) => kilos(d.cantidad) },
            ]}
            filas={despachos.items}
            vacio="Todavía no se han registrado despachos."
          />
        )}
      </Card>

      {abrir && (
        <Modal titulo="Nuevo despacho" onCerrar={() => setAbrir(false)}>
          <form onSubmit={registrar} className="formulario">
            <Campo etiqueta="Lote" ayuda="La lista excluye lotes vencidos; el servidor verifica FEFO y existencia.">
              <select required value={formulario.lote} onChange={(e) => setFormulario({ ...formulario, lote: e.target.value })}>
                <option value="">Seleccione…</option>
                {disponibles.map((l) => <option key={l.id} value={l.id}>{l.codigo} · {kilos(l.existencia)} · vence {fecha(l.vencimiento)}</option>)}
              </select>
            </Campo>
            <Campo etiqueta="Punto de venta">
              <select required value={formulario.punto_venta} onChange={(e) => setFormulario({ ...formulario, punto_venta: e.target.value })}>
                <option value="">Seleccione…</option>
                {puntos.items.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
              </select>
            </Campo>
            <Campo etiqueta="Cantidad (kg)">
              <input required type="number" min="0.01" step="0.01" value={formulario.cantidad} onChange={(e) => setFormulario({ ...formulario, cantidad: e.target.value })} />
            </Campo>
            <ErrorBanner mensaje={accion.error} />
            {!conectado && (
              <p className="sutil">Necesitas conexión con el servidor para registrar el despacho.</p>
            )}
            <div className="acciones">
              <button type="button" className="boton boton--secundario" onClick={() => setAbrir(false)}>Cancelar</button>
              <button type="submit" className="boton" disabled={accion.procesando || !conectado}>{accion.procesando ? 'Procesando…' : 'Registrar'}</button>
            </div>
          </form>
        </Modal>
      )}
    </>
  )
}
