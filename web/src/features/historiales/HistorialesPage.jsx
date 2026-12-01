import { useState } from 'react'
import { Card, ErrorBanner, PageHeader, Tabla } from '../../components/Ui.jsx'
import { EstadoLote } from '../../components/Estado.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { repositorios } from '../../repositories/index.js'
import { dinero, fechaHora, kilos } from '../../models/domain.js'

const PESTANAS = [
  { id: 'eventos', titulo: 'Eventos de lotes' },
  { id: 'despachos', titulo: 'Despachos' },
  { id: 'pagos', titulo: 'Pagos' },
]

export default function HistorialesPage() {
  const [pestana, setPestana] = useState('eventos')
  const eventos = useCollection(repositorios.eventos, { sort: '-fecha' })
  const despachos = useCollection(repositorios.despachos, { sort: '-fecha' })
  const pagos = useCollection(repositorios.pagos, { sort: '-fecha' })
  const lotes = useCollection(repositorios.lotes, { sort: 'codigo' })
  const productores = useCollection(repositorios.productores, { sort: 'codigo' })

  const codigoLote = (id) => lotes.items.find((l) => l.id === id)?.codigo || id.slice(0, 8)
  const codigoProductor = (id) => productores.items.find((p) => p.id === id)?.codigo || id.slice(0, 8)

  return (
    <>
      <PageHeader
        titulo="Historiales"
        descripcion="Registros inmutables generados por el servidor."
      />
      <ErrorBanner mensaje={eventos.error || despachos.error || pagos.error} />

      <div className="pestanas">
        {PESTANAS.map((p) => (
          <button
            key={p.id}
            type="button"
            className={`pestana${pestana === p.id ? ' pestana--activa' : ''}`}
            onClick={() => setPestana(p.id)}
          >
            {p.titulo}
          </button>
        ))}
      </div>

      <Card>
        {pestana === 'eventos' && (
          <Tabla
            columnas={[
              { clave: 'fecha', titulo: 'Fecha', render: (e) => fechaHora(e.fecha) },
              { clave: 'lote', titulo: 'Lote', render: (e) => codigoLote(e.lote) },
              { clave: 'estado', titulo: 'Estado', render: (e) => <EstadoLote estado={e.estado} /> },
              { clave: 'detalle', titulo: 'Detalle' },
              { clave: 'origen', titulo: 'Origen', render: (e) => e.origen || '—' },
            ]}
            filas={eventos.items}
            vacio="No hay eventos registrados."
          />
        )}
        {pestana === 'despachos' && (
          <Tabla
            columnas={[
              { clave: 'fecha', titulo: 'Fecha', render: (d) => fechaHora(d.fecha) },
              { clave: 'lote', titulo: 'Lote', render: (d) => codigoLote(d.lote) },
              { clave: 'cantidad', titulo: 'Cantidad', render: (d) => kilos(d.cantidad) },
              { clave: 'punto_venta', titulo: 'Punto de venta', render: (d) => d.punto_venta.slice(0, 8) },
            ]}
            filas={despachos.items}
            vacio="No hay despachos registrados."
          />
        )}
        {pestana === 'pagos' && (
          <Tabla
            columnas={[
              { clave: 'fecha', titulo: 'Fecha', render: (p) => fechaHora(p.fecha) },
              { clave: 'productor', titulo: 'Productor', render: (p) => codigoProductor(p.productor) },
              { clave: 'monto', titulo: 'Monto', render: (p) => dinero(p.monto) },
              { clave: 'referencia', titulo: 'Referencia', render: (p) => p.referencia || '—' },
            ]}
            filas={pagos.items}
            vacio="No hay pagos registrados."
          />
        )}
      </Card>
    </>
  )
}
