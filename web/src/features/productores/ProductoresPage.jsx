import { useMemo, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import {
  Buscador,
  Campo,
  Card,
  Confirmar,
  ErrorBanner,
  Modal,
  PageHeader,
  Tabla,
} from '../../components/Ui.jsx'
import { EstadoLote } from '../../components/Estado.jsx'
import { useConexionPanel } from '../../components/ConexionContext.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { useAction } from '../../hooks/useAction.js'
import { repositorios } from '../../repositories/index.js'
import { dinero, fecha, kilos } from '../../models/domain.js'

const FORMULARIO_VACIO = { nombre: '', telefono: '', direccion: '' }

export default function ProductoresPage() {
  const [busqueda, setBusqueda] = useState('')
  const [params] = useSearchParams()
  const [creando, setCreando] = useState(() => params.get('nuevo') === '1')
  const [seleccionado, setSeleccionado] = useState(null)
  const [borrando, setBorrando] = useState(null)
  const [formulario, setFormulario] = useState(FORMULARIO_VACIO)
  const accion = useAction()
  const conectado = useConexionPanel()

  const filtro = useMemo(() => {
    const limpio = busqueda.trim().replace(/"/g, '\\"')
    return limpio ? `(~codigo ~ "${limpio}" || ~nombre ~ "${limpio}")` : ''
  }, [busqueda])

  const productores = useCollection(repositorios.productores, { filter: filtro, sort: 'codigo' })
  const lotes = useCollection(repositorios.lotes, {
    filter: seleccionado ? `productor="${seleccionado.id}"` : 'id="__ninguno__"',
    sort: 'codigo',
  })

  async function guardar(e) {
    e.preventDefault()
    const r = await accion.ejecutar(() => repositorios.productores.crear(formulario))
    if (r.ok) {
      setCreando(false)
      setFormulario(FORMULARIO_VACIO)
      await productores.recargar()
    }
  }

  async function confirmarBorrado() {
    const r = await accion.ejecutar(() => repositorios.productores.eliminar(borrando.id))
    if (r.ok) {
      setBorrando(null)
      setSeleccionado(null)
      await productores.recargar()
    }
  }

  return (
    <>
      <PageHeader
        titulo="Productores"
        descripcion="Códigos generados por el servidor, cuenta y teléfonos validados."
        acciones={
          <button type="button" className="boton" onClick={() => setCreando(true)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>
            Nuevo productor
          </button>
        }
      />
      <ErrorBanner mensaje={productores.error || accion.error} onClose={accion.limpiar} />

      <Card>
        <div className="barra-herramientas">
          <Buscador valor={busqueda} onChange={setBusqueda} placeholder="Buscar por código o nombre" />
          <span className="sutil">{productores.total} productores</span>
        </div>
        {productores.loading && productores.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'codigo', titulo: 'Código', render: (p) => <strong>{p.codigo}</strong> },
              { clave: 'nombre', titulo: 'Nombre' },
              { clave: 'telefono', titulo: 'Teléfono' },
              { clave: 'direccion', titulo: 'Dirección', render: (p) => p.direccion || '—' },
              {
                clave: 'saldo_pendiente',
                titulo: 'Saldo',
                render: (p) => <strong className={Number(p.saldo_pendiente) > 0 ? 'texto-ambar' : ''}>{dinero(p.saldo_pendiente)}</strong>,
              },
              {
                clave: 'acciones',
                titulo: 'Acciones',
                render: (p) => (
                  <div className="acciones">
                    <button type="button" className="enlace-interno" onClick={() => setSeleccionado(p)}>Ver detalle</button>
                    <button type="button" className="enlace-interno enlace-interno--rojo" onClick={() => setBorrando(p)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Eliminar</button>
                  </div>
                ),
              },
            ]}
            filas={productores.items}
            vacio="No hay productores registrados."
          />
        )}
      </Card>

      {creando && (
        <Modal titulo="Nuevo productor" onCerrar={() => setCreando(false)}>
          <form onSubmit={guardar} className="formulario">
            <Campo etiqueta="Nombre">
              <input required value={formulario.nombre} onChange={(e) => setFormulario({ ...formulario, nombre: e.target.value })} />
            </Campo>
            <Campo etiqueta="Teléfono (8 dígitos)" ayuda="El servidor valida el formato y la unicidad.">
              <input required pattern="[0-9]{8}" maxLength={8} value={formulario.telefono} onChange={(e) => setFormulario({ ...formulario, telefono: e.target.value })} />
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
        <Modal titulo={`Productor ${seleccionado.codigo}`} onCerrar={() => setSeleccionado(null)} ancho="ancho">
          <div className="detalle">
            <p><strong>{seleccionado.nombre}</strong> · {seleccionado.telefono}</p>
            <p className="sutil">{seleccionado.direccion || 'Sin dirección registrada'}</p>
            <div className="tarjetas tarjetas--pequenas">
              <div className="mini"><small>Acreditado</small><strong>{dinero(seleccionado.total_acreditado)}</strong></div>
              <div className="mini"><small>Pagado</small><strong>{dinero(seleccionado.total_pagado)}</strong></div>
              <div className="mini"><small>Saldo pendiente</small><strong>{dinero(seleccionado.saldo_pendiente)}</strong></div>
            </div>
            <h4>Lotes del productor</h4>
            <Tabla
              columnas={[
                { clave: 'codigo', titulo: 'Código' },
                { clave: 'estado', titulo: 'Estado', render: (l) => <EstadoLote estado={l.estado} /> },
                { clave: 'peso_neto', titulo: 'Peso neto', render: (l) => kilos(l.peso_neto) },
                { clave: 'valor_lote', titulo: 'Valor', render: (l) => dinero(l.valor_lote) },
                { clave: 'fecha', titulo: 'Fecha', render: (l) => fecha(l.created) },
              ]}
              filas={lotes.items}
              vacio="Este productor no tiene lotes registrados."
            />
          </div>
        </Modal>
      )}

      {borrando && (
        <Modal titulo="Eliminar productor" onCerrar={() => setBorrando(null)}>
          <Confirmar
            mensaje={`¿Eliminar a ${borrando.nombre}? El servidor rechazará la operación si tiene lotes o pagos asociados.`}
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
