import { Link } from 'react-router-dom'
import { Card, ErrorBanner, Loading, PageHeader, Tabla } from '../../components/Ui.jsx'
import { EstadoLote, EstadoVencimiento } from '../../components/Estado.jsx'
import { useConexionPanel } from '../../components/ConexionContext.jsx'
import { diasParaVencer, dinero, fecha, kilos, num } from '../../models/domain.js'
import { useDashboard } from './useDashboard.js'

export default function DashboardPage() {
  const { datos, loading, cargado, error, recargar } = useDashboard()
  const conectado = useConexionPanel()

  const accion = (to, texto, secundario = false) => {
    const clase = `boton${secundario ? ' boton--secundario' : ''}`
    if (!conectado) {
      return (
        <span
          key={to}
          className={`${clase} boton--deshabilitado`}
          aria-disabled="true"
          title="Necesitas conexión con el servidor"
        >
          {texto}
        </span>
      )
    }
    return <Link key={to} to={to} className={clase}>{texto}</Link>
  }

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

      <div className="accesos">
        {accion('/lotes?nuevo=1', 'Registrar lote')}
        {accion('/despachos?nuevo=1', 'Registrar despacho')}
        {accion('/pagos?nuevo=1', 'Registrar pago')}
        {accion('/productores?nuevo=1', 'Nuevo productor', true)}
      </div>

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
          </div>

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
