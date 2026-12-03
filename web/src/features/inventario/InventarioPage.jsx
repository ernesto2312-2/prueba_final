import { useMemo, useState } from 'react'
import { Buscador, Card, ErrorBanner, PageHeader, Tabla } from '../../components/Ui.jsx'
import { EstadoVencimiento } from '../../components/Estado.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { repositorios } from '../../repositories/index.js'
import { dinero, fecha, kilos } from '../../models/domain.js'

export default function InventarioPage() {
  const [texto, setTexto] = useState('')
  const filtro = useMemo(() => {
    const limpio = texto.trim().replace(/"/g, '\\"')
    const base = 'estado="aceptado"'
    return limpio ? `${base} && (~codigo ~ "${limpio}")` : base
  }, [texto])

  const lotes = useCollection(repositorios.lotes, { filter: filtro, sort: 'fecha_recepcion' })
  const productos = useCollection(repositorios.productos, { sort: 'nombre' })
  const filas = [...lotes.items]
    .filter((l) => Number(l.existencia) > 0)
    .sort((a, b) => String(a.vencimiento || '').localeCompare(String(b.vencimiento || '')))

  return (
    <>
      <PageHeader
        titulo="Inventario"
        descripcion="Existencias calculadas y ordenadas por vencimiento (FEFO)."
      />
      <ErrorBanner mensaje={lotes.error || productos.error} />

      <Card>
        <h3>Existencias por producto</h3>
        <Tabla
          columnas={[
            { clave: 'nombre', titulo: 'Producto', render: (p) => <strong>{p.nombre}</strong> },
            { clave: 'vida_util_dias', titulo: 'Vida útil', render: (p) => `${p.vida_util_dias} días` },
            { clave: 'precio_actual', titulo: 'Precio', render: (p) => `${dinero(p.precio_actual)} / kg` },
            { clave: 'existencia_total', titulo: 'Disponible', render: (p) => kilos(p.existencia_total) },
          ]}
          filas={productos.items}
          vacio="No hay productos registrados."
        />
      </Card>

      <Card>
        <div className="barra-herramientas">
          <Buscador valor={texto} onChange={setTexto} placeholder="Buscar lote por código" />
          <span className="sutil">El primero de la lista es el que debe despacharse primero.</span>
        </div>
        {lotes.loading && lotes.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'codigo', titulo: 'Lote', render: (l) => <strong>{l.codigo}</strong> },
              { clave: 'producto', titulo: 'Producto', render: (l) => productos.items.find((p) => p.id === l.producto)?.nombre || '—' },
              { clave: 'vencimiento', titulo: 'Vencimiento', render: (l) => fecha(l.vencimiento) },
              { clave: 'estadoVencimiento', titulo: 'Situación', render: (l) => <EstadoVencimiento lote={l} /> },
              { clave: 'existencia', titulo: 'Existencia', render: (l) => kilos(l.existencia) },
              { clave: 'valor_lote', titulo: 'Valor', render: (l) => dinero(l.valor_lote) },
            ]}
            filas={filas}
            vacio="No hay lotes con existencia disponible."
          />
        )}
      </Card>
    </>
  )
}
