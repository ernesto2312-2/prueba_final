import { useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { Campo, Card, ErrorBanner, Modal, PageHeader, Tabla } from '../../components/Ui.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { useAction } from '../../hooks/useAction.js'
import { useConexionPanel } from '../../components/ConexionContext.jsx'
import { repositorios } from '../../repositories/index.js'
import { dinero, fechaHora } from '../../models/domain.js'

const VACIO = { productor: '', monto: '', referencia: '' }

export default function PagosPage() {
  const [formulario, setFormulario] = useState(VACIO)
  const [params] = useSearchParams()
  const [abrir, setAbrir] = useState(() => params.get('nuevo') === '1')
  const productores = useCollection(repositorios.productores, { sort: 'codigo' })
  const pagos = useCollection(repositorios.pagos, { sort: '-fecha' })
  const accion = useAction()
  const conectado = useConexionPanel()

  const nombreProductor = (id) => productores.items.find((p) => p.id === id)?.codigo || '—'
  const seleccionado = productores.items.find((p) => p.id === formulario.productor)

  async function registrar(e) {
    e.preventDefault()
    const r = await accion.ejecutar(() =>
      repositorios.pagos.registrar({
        productor: formulario.productor,
        monto: Number(formulario.monto),
        referencia: formulario.referencia,
      }),
    )
    if (r.ok) {
      setFormulario(VACIO)
      setAbrir(false)
      await Promise.all([pagos.recargar(), productores.recargar()])
    }
  }

  return (
    <>
      <PageHeader
        titulo="Cuentas y pagos"
        descripcion="Acreditaciones, pagos parciales y saldos calculados por el servidor."
        acciones={<button type="button" className="boton" onClick={() => setAbrir(true)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Registrar pago</button>}
      />
      <ErrorBanner mensaje={productores.error || pagos.error || accion.error} onClose={accion.limpiar} />

      <Card>
        {productores.loading && productores.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'codigo', titulo: 'Código', render: (p) => <strong>{p.codigo}</strong> },
              { clave: 'nombre', titulo: 'Productor' },
              { clave: 'total_acreditado', titulo: 'Acreditado', render: (p) => dinero(p.total_acreditado) },
              { clave: 'total_pagado', titulo: 'Pagado', render: (p) => dinero(p.total_pagado) },
              {
                clave: 'saldo_pendiente',
                titulo: 'Saldo',
                render: (p) => <strong className={Number(p.saldo_pendiente) > 0 ? 'texto-ambar' : ''}>{dinero(p.saldo_pendiente)}</strong>,
              },
            ]}
            filas={productores.items}
            vacio="No hay productores registrados."
          />
        )}
      </Card>

      <Card>
        <h3>Historial de pagos</h3>
        {pagos.loading && pagos.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'fecha', titulo: 'Fecha', render: (p) => fechaHora(p.fecha) },
              { clave: 'productor', titulo: 'Productor', render: (p) => nombreProductor(p.productor) },
              { clave: 'monto', titulo: 'Monto', render: (p) => dinero(p.monto) },
              { clave: 'referencia', titulo: 'Referencia', render: (p) => p.referencia || '—' },
            ]}
            filas={pagos.items}
            vacio="Todavía no se han registrado pagos."
          />
        )}
      </Card>

      {abrir && (
        <Modal titulo="Nuevo pago" onCerrar={() => setAbrir(false)}>
          <form onSubmit={registrar} className="formulario">
            <Campo etiqueta="Productor">
              <select required value={formulario.productor} onChange={(e) => setFormulario({ ...formulario, productor: e.target.value })}>
                <option value="">Seleccione…</option>
                {productores.items.map((p) => (
                  <option key={p.id} value={p.id}>{p.codigo} · saldo {dinero(p.saldo_pendiente)}</option>
                ))}
              </select>
            </Campo>
            {seleccionado && (
              <p className="sutil">Saldo pendiente actual: {dinero(seleccionado.saldo_pendiente)}</p>
            )}
            <Campo etiqueta="Monto">
              <input required type="number" min="0.01" step="0.01" value={formulario.monto} onChange={(e) => setFormulario({ ...formulario, monto: e.target.value })} />
            </Campo>
            <Campo etiqueta="Referencia (opcional)">
              <input value={formulario.referencia} onChange={(e) => setFormulario({ ...formulario, referencia: e.target.value })} />
            </Campo>
            <ErrorBanner mensaje={accion.error} />
            {!conectado && (
              <p className="sutil">Necesitas conexión con el servidor para registrar el pago.</p>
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
