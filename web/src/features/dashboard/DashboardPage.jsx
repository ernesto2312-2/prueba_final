import { Link } from 'react-router-dom'
import { Card, ErrorBanner, Loading, PageHeader, Tabla } from '../../components/Ui.jsx'
import { EstadoLote, EstadoVencimiento } from '../../components/Estado.jsx'
import { diasParaVencer, dinero, fecha, kilos, num, textoEstado } from '../../models/domain.js'
import { useDashboard } from './useDashboard.js'

export default function DashboardPage() {
  const { datos, loading, cargado, error, recargar } = useDashboard()
  const maxEstado = Math.max(1, ...datos.porEstado.map((e) => e.total))

  return (
    <>
      <PageHeader
        titulo="Resumen del centro"
        descripcion="Indicadores calculados a partir de los datos reales del servidor."
        acciones={
          <button type="button" className="boton boton--secundario" onClick={recargar} disabled={loading}>
            {loading ? 'Actualizando…' : 'Actualizar'}
          </button>
        }
      />
      <ErrorBanner mensaje={error} />

      {!cargado ? (
        <Card>
          <Loading />
        </Card>
      ) : (
        <>
          <div className="tarjetas">
            <Card className="tarjeta">
              <small>Lotes registrados</small>
              <strong>{datos.totalLotes}</strong>
              <span>en las seis etapas del proceso</span>
            </Card>
            <Card className="tarjeta tarjeta--ambar">
              <small>Deuda con productores</small>
              <strong>{dinero(datos.deudaTotal)}</strong>
              <span>acreditado menos pagos</span>
            </Card>
            <Card className="tarjeta tarjeta--verde">
              <small>Productos registrados</small>
              <strong>{datos.kilosPorProducto.length}</strong>
              <span>con precio y vida útil</span>
            </Card>
            <Card className="tarjeta tarjeta--rojo">
              <small>Lotes por vencer / vencidos</small>
              <strong>{datos.proximos.length}</strong>
              <span>con existencia disponible</span>
            </Card>
          </div>

          <div className="rejilla">
            <Card>
              <h3>Lotes por estado</h3>
              <div className="graficos">
                {datos.porEstado.map(({ estado, total }) => (
                  <div className="grafico" key={estado}>
                    <span>{textoEstado(estado)}</span>
                    <div
                      className="grafico__pista"
                      role="img"
                      aria-label={`${textoEstado(estado)}: ${total} lotes`}
                    >
                      <div
                        className="grafico__relleno"
                        style={{ width: total ? `${Math.max(4, (total / maxEstado) * 100)}%` : '0%' }}
                      />
                    </div>
                    <strong>{total}</strong>
                  </div>
                ))}
              </div>
            </Card>

            <Card>
              <h3>Kilos disponibles por producto</h3>
              {datos.kilosPorProducto.length === 0 ? (
                <p className="sutil">Aún no hay productos registrados.</p>
              ) : (
                <ul className="lista-sencilla">
                  {datos.kilosPorProducto.map((p) => (
                    <li key={p.id}>
                      <span>{p.nombre}</span>
                      <strong>{kilos(p.kilos)}</strong>
                    </li>
                  ))}
                </ul>
              )}
            </Card>
          </div>

          <Card>
            <div className="card__titulo">
              <h3>Lotes próximos a vencer o vencidos</h3>
              <Link to="/inventario" className="enlace-interno">Ver inventario →</Link>
            </div>
            <Tabla
              columnas={[
                { clave: 'codigo', titulo: 'Código' },
                { clave: 'producto', titulo: 'Producto', render: (l) => l.nombreProducto },
                { clave: 'estado', titulo: 'Estado', render: (l) => <EstadoLote estado={l.estado} /> },
                { clave: 'vencimiento', titulo: 'Vencimiento', render: (l) => fecha(l.vencimiento) },
                {
                  clave: 'dias',
                  titulo: 'Días',
                  render: (l) => (l.vencido ? <EstadoVencimiento lote={l} /> : num(l.dias)),
                },
                { clave: 'existencia', titulo: 'Existencia', render: (l) => kilos(l.existencia) },
              ]}
              filas={datos.proximos}
              vacio="No hay lotes próximos a vencer."
            />
          </Card>

          <p className="sutil">
            {datos.proximos.some((l) => l.vencido || (l.dias !== null && diasParaVencer(l.vencimiento) < 0))
              ? 'Hay lotes vencidos: no pueden despacharse.'
              : 'Los vencimientos se calculan con la vida útil de cada producto.'}
          </p>
        </>
      )}
    </>
  )
}
