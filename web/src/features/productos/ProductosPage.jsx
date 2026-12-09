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
import { FACTORES, dinero, kilos } from '../../models/domain.js'

const VACIO = { nombre: '', precio_actual: '', vida_util_dias: '' }

export default function ProductosPage() {
  const [creando, setCreando] = useState(false)
  const [borrando, setBorrando] = useState(null)
  const [formulario, setFormulario] = useState(VACIO)
  const productos = useCollection(repositorios.productos, { sort: 'nombre' })
  const accion = useAction()
  const conectado = useConexionPanel()

  async function guardar(e) {
    e.preventDefault()
    const r = await accion.ejecutar(() =>
      repositorios.productos.crear({
        nombre: formulario.nombre.trim(),
        precio_actual: Number(formulario.precio_actual),
        vida_util_dias: Number(formulario.vida_util_dias),
      }),
    )
    if (r.ok) {
      setCreando(false)
      setFormulario(VACIO)
      await productos.recargar()
    }
  }

  async function confirmarBorrado() {
    const r = await accion.ejecutar(() => repositorios.productos.eliminar(borrando.id))
    if (r.ok) {
      setBorrando(null)
      await productos.recargar()
    }
  }

  return (
    <>
      <PageHeader
        titulo="Productos"
        descripcion="Precio vigente, vida útil y factores de calidad aplicados por el servidor."
        acciones={<button type="button" className="boton" onClick={() => setCreando(true)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Nuevo producto</button>}
      />
      <ErrorBanner mensaje={productos.error || accion.error} onClose={accion.limpiar} />

      <div className="tarjeta-factores">
        {Object.entries(FACTORES).map(([calidad, factor]) => (
          <span key={calidad}><strong>{calidad}</strong> = {Math.round(factor * 100)}%</span>
        ))}
      </div>

      <Card>
        {productos.loading && productos.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'nombre', titulo: 'Producto', render: (p) => <strong>{p.nombre}</strong> },
              { clave: 'precio_actual', titulo: 'Precio vigente', render: (p) => `${dinero(p.precio_actual)} / kg` },
              { clave: 'vida_util_dias', titulo: 'Vida útil', render: (p) => `${p.vida_util_dias} días` },
              { clave: 'existencia_total', titulo: 'Existencia', render: (p) => kilos(p.existencia_total) },
              {
                clave: 'acciones',
                titulo: 'Acciones',
                render: (p) => (
                  <button type="button" className="enlace-interno enlace-interno--rojo" onClick={() => setBorrando(p)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Eliminar</button>
                ),
              },
            ]}
            filas={productos.items}
            vacio="No hay productos registrados."
          />
        )}
      </Card>

      {creando && (
        <Modal titulo="Nuevo producto" onCerrar={() => setCreando(false)}>
          <form onSubmit={guardar} className="formulario">
            <Campo etiqueta="Nombre">
              <input required value={formulario.nombre} onChange={(e) => setFormulario({ ...formulario, nombre: e.target.value })} />
            </Campo>
            <Campo etiqueta="Precio por kilo">
              <input required type="number" min="0" step="0.01" value={formulario.precio_actual} onChange={(e) => setFormulario({ ...formulario, precio_actual: e.target.value })} />
            </Campo>
            <Campo etiqueta="Vida útil (días)">
              <input required type="number" min="1" step="1" value={formulario.vida_util_dias} onChange={(e) => setFormulario({ ...formulario, vida_util_dias: e.target.value })} />
            </Campo>
            <ErrorBanner mensaje={accion.error} />
            <div className="acciones">
              <button type="button" className="boton boton--secundario" onClick={() => setCreando(false)}>Cancelar</button>
              <button type="submit" className="boton" disabled={accion.procesando || !conectado}>{accion.procesando ? 'Guardando…' : 'Guardar'}</button>
            </div>
          </form>
        </Modal>
      )}

      {borrando && (
        <Modal titulo="Eliminar producto" onCerrar={() => setBorrando(null)}>
          <Confirmar
            mensaje={`¿Eliminar ${borrando.nombre}? El servidor lo impedirá si existen lotes asociados.`}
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
