import { useMemo, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import {
  Buscador,
  Campo,
  Card,
  ErrorBanner,
  Modal,
  PageHeader,
  Tabla,
} from '../../components/Ui.jsx'
import { EstadoLote, EstadoVencimiento } from '../../components/Estado.jsx'
import { useConexionPanel } from '../../components/ConexionContext.jsx'
import { useCollection } from '../../hooks/useCollection.js'
import { useAction } from '../../hooks/useAction.js'
import { repositorios } from '../../repositories/index.js'
import {
  CALIDADES,
  ESTADOS,
  dinero,
  fecha,
  fechaHora,
  hoyISO,
  kilos,
  textoEstado,
} from '../../models/domain.js'

const ANUNCIO_VACIO = { productor: '', producto: '', cantidad_estimada: '', fecha_prevista: hoyISO() }
const FORM_ACCION_VACIA = { tipo: '', peso_bruto: '', peso_recipiente: '', calidad: 'A', motivo: '' }
const TITULOS_ACCION = {
  recepcion: 'Registrar recepción',
  control: 'Iniciar control de calidad',
  aceptar: 'Aceptar lote',
  rechazar: 'Rechazar lote',
  cancelar: 'Cancelar anuncio',
}

export default function LotesPage() {
  const [filtros, setFiltros] = useState({ estado: '', producto: '', productor: '', texto: '' })
  const [params] = useSearchParams()
  const [creando, setCreando] = useState(() => params.get('nuevo') === '1')
  const [anuncio, setAnuncio] = useState(ANUNCIO_VACIO)
  const [archivos, setArchivos] = useState([])
  const [seleccionadoId, setSeleccionadoId] = useState(null)
  const [formAccion, setFormAccion] = useState(FORM_ACCION_VACIA)
  const accion = useAction()
  const conectado = useConexionPanel()

  const filtroLotes = useMemo(() => {
    const partes = []
    if (filtros.estado) partes.push(`estado="${filtros.estado}"`)
    if (filtros.producto) partes.push(`producto="${filtros.producto}"`)
    if (filtros.productor) partes.push(`productor="${filtros.productor}"`)
    const texto = filtros.texto.trim().replace(/"/g, '\\"')
    if (texto) partes.push(`(~codigo ~ "${texto}" || ~motivo_rechazo ~ "${texto}")`)
    return partes.join(' && ')
  }, [filtros])

  const lotes = useCollection(repositorios.lotes, { filter: filtroLotes, sort: 'codigo' })
  const productores = useCollection(repositorios.productores, { sort: 'codigo' })
  const productos = useCollection(repositorios.productos, { sort: 'nombre' })
  const eventos = useCollection(repositorios.eventos, {
    filter: seleccionadoId ? `lote="${seleccionadoId}"` : 'id="__ninguno__"',
    sort: 'fecha',
  })

  const lote = lotes.items.find((l) => l.id === seleccionadoId) || null
  const nombreProductor = (id) => productores.items.find((p) => p.id === id)?.codigo || '—'
  const nombreProducto = (id) => productos.items.find((p) => p.id === id)?.nombre || '—'

  async function crearAnuncio(e) {
    e.preventDefault()
    const r = await accion.ejecutar(() =>
      repositorios.lotes.crearAnuncio(
        {
          productor: anuncio.productor,
          producto: anuncio.producto,
          cantidad_estimada: Number(anuncio.cantidad_estimada),
          fecha_prevista: anuncio.fecha_prevista,
        },
        archivos,
      ),
    )
    if (r.ok) {
      setCreando(false)
      setAnuncio(ANUNCIO_VACIO)
      setArchivos([])
      await lotes.recargar()
    }
  }

  async function ejecutarAccion() {
    const id = seleccionadoId
    let promesa
    if (formAccion.tipo === 'recepcion') {
      promesa = repositorios.lotes.recepcion(id, {
        peso_bruto: Number(formAccion.peso_bruto),
        peso_recipiente: Number(formAccion.peso_recipiente),
        origen: 'panel',
      })
    } else if (formAccion.tipo === 'control') {
      promesa = repositorios.lotes.control(id, { origen: 'panel' })
    } else if (formAccion.tipo === 'aceptar') {
      promesa = repositorios.lotes.aceptar(id, { calidad: formAccion.calidad, origen: 'panel' })
    } else if (formAccion.tipo === 'rechazar') {
      promesa = repositorios.lotes.rechazar(id, { motivo: formAccion.motivo, origen: 'panel' })
    } else {
      promesa = repositorios.lotes.cancelar(id, { motivo: formAccion.motivo, origen: 'panel' })
    }

    const r = await accion.ejecutar(() => promesa)
    if (r.ok) {
      await Promise.all([lotes.recargar(), eventos.recargar()])
      setFormAccion(FORM_ACCION_VACIA)
    }
  }

  function abrirAccion(tipo) {
    setFormAccion({ ...FORM_ACCION_VACIA, tipo })
  }

  return (
    <>
      <PageHeader
        titulo="Lotes"
        descripcion="Anuncios, recepción, control y valoración. El servidor valida cada transición."
        acciones={<button type="button" className="boton" onClick={() => setCreando(true)} disabled={!conectado} title={conectado ? undefined : 'Necesitas conexión con el servidor'}>Registrar lote</button>}
      />
      <ErrorBanner mensaje={lotes.error || accion.error} onClose={accion.limpiar} />

      <Card>
        <div className="filtros">
          <Buscador
            valor={filtros.texto}
            onChange={(texto) => setFiltros({ ...filtros, texto })}
            placeholder="Buscar por código o motivo"
          />
          <select value={filtros.estado} onChange={(e) => setFiltros({ ...filtros, estado: e.target.value })} aria-label="Filtrar por estado">
            <option value="">Todos los estados</option>
            {ESTADOS.map((e) => <option key={e} value={e}>{textoEstado(e)}</option>)}
          </select>
          <select value={filtros.producto} onChange={(e) => setFiltros({ ...filtros, producto: e.target.value })} aria-label="Filtrar por producto">
            <option value="">Todos los productos</option>
            {productos.items.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
          </select>
          <select value={filtros.productor} onChange={(e) => setFiltros({ ...filtros, productor: e.target.value })} aria-label="Filtrar por productor">
            <option value="">Todos los productores</option>
            {productores.items.map((p) => <option key={p.id} value={p.id}>{p.codigo} · {p.nombre}</option>)}
          </select>
          <span className="sutil">{lotes.total} lotes</span>
        </div>

        {lotes.loading && lotes.items.length === 0 ? (
          <div className="estado">Cargando…</div>
        ) : (
          <Tabla
            columnas={[
              { clave: 'codigo', titulo: 'Código', render: (l) => <strong>{l.codigo}</strong> },
              { clave: 'productor', titulo: 'Productor', render: (l) => nombreProductor(l.productor) },
              { clave: 'producto', titulo: 'Producto', render: (l) => nombreProducto(l.producto) },
              { clave: 'estado', titulo: 'Estado', render: (l) => <EstadoLote estado={l.estado} /> },
              { clave: 'peso_neto', titulo: 'Peso neto', render: (l) => kilos(l.peso_neto) },
              { clave: 'valor_lote', titulo: 'Valor', render: (l) => dinero(l.valor_lote) },
              { clave: 'vencimiento', titulo: 'Vencimiento', render: (l) => <EstadoVencimiento lote={l} /> },
              {
                clave: 'ver',
                titulo: 'Detalle',
                render: (l) => <button type="button" className="enlace-interno" onClick={() => setSeleccionadoId(l.id)}>Ver detalle</button>,
              },
            ]}
            filas={lotes.items}
            vacio="No hay lotes que coincidan con los filtros."
          />
        )}
      </Card>

      {creando && (
        <Modal titulo="Registrar lote (nace anunciado)" onCerrar={() => setCreando(false)}>
          <form onSubmit={crearAnuncio} className="formulario">
            <Campo etiqueta="Productor">
              <select required value={anuncio.productor} onChange={(e) => setAnuncio({ ...anuncio, productor: e.target.value })}>
                <option value="">Seleccione…</option>
                {productores.items.map((p) => <option key={p.id} value={p.id}>{p.codigo} · {p.nombre}</option>)}
              </select>
            </Campo>
            <Campo etiqueta="Producto">
              <select required value={anuncio.producto} onChange={(e) => setAnuncio({ ...anuncio, producto: e.target.value })}>
                <option value="">Seleccione…</option>
                {productos.items.map((p) => <option key={p.id} value={p.id}>{p.nombre}</option>)}
              </select>
            </Campo>
            <Campo etiqueta="Cantidad estimada (kg)">
              <input required type="number" min="1" step="0.01" value={anuncio.cantidad_estimada} onChange={(e) => setAnuncio({ ...anuncio, cantidad_estimada: e.target.value })} />
            </Campo>
            <Campo etiqueta="Fecha prevista">
              <input required type="date" min={hoyISO()} value={anuncio.fecha_prevista} onChange={(e) => setAnuncio({ ...anuncio, fecha_prevista: e.target.value })} />
            </Campo>
            <Campo etiqueta="Fotografías (opcional, máximo 3)" ayuda="El código del lote lo genera el servidor tras confirmar el registro.">
              <input type="file" accept="image/jpeg,image/png,image/webp" multiple onChange={(e) => setArchivos(Array.from(e.target.files || []).slice(0, 3))} />
            </Campo>
            <ErrorBanner mensaje={accion.error} />
            <div className="acciones">
              <button type="button" className="boton boton--secundario" onClick={() => setCreando(false)}>Cancelar</button>
              <button type="submit" className="boton" disabled={accion.procesando || !conectado}>{accion.procesando ? 'Guardando…' : 'Registrar anuncio'}</button>
            </div>
          </form>
        </Modal>
      )}

      {lote && (
        <Modal titulo={`Lote ${lote.codigo}`} onCerrar={() => { setSeleccionadoId(null); setFormAccion(FORM_ACCION_VACIA) }} ancho="ancho">
          <div className="detalle-lote">
            <div className="detalle-lote__cabecera">
              <EstadoLote estado={lote.estado} />
              <EstadoVencimiento lote={lote} />
              <span className="sutil">Creado {fecha(lote.created)}</span>
            </div>
            <div className="detalle-grid">
              <div><small>Productor</small><strong>{nombreProductor(lote.productor)}</strong></div>
              <div><small>Producto</small><strong>{nombreProducto(lote.producto)}</strong></div>
              <div><small>Cantidad estimada</small><strong>{kilos(lote.cantidad_estimada)}</strong></div>
              <div><small>Fecha prevista</small><strong>{fecha(lote.fecha_prevista)}</strong></div>
              <div><small>Peso bruto</small><strong>{kilos(lote.peso_bruto)}</strong></div>
              <div><small>Recipiente</small><strong>{kilos(lote.peso_recipiente)}</strong></div>
              <div><small>Peso neto</small><strong>{kilos(lote.peso_neto)}</strong></div>
              <div><small>Calidad</small><strong>{lote.calidad || '—'}</strong></div>
              <div><small>Precio congelado</small><strong>{lote.precio_kg_congelado ? dinero(lote.precio_kg_congelado) : '—'}</strong></div>
              <div><small>Valor del lote</small><strong>{dinero(lote.valor_lote)}</strong></div>
              <div><small>Existencia</small><strong>{kilos(lote.existencia)}</strong></div>
              <div><small>Vencimiento</small><strong>{fecha(lote.vencimiento)}</strong></div>
            </div>
            {lote.motivo_rechazo && <p className="alerta alerta--suave">Motivo: {lote.motivo_rechazo}</p>}

            {lote.fotos?.length > 0 && (
              <div className="fotos">
                <h4>Fotografías</h4>
                <div className="fotos__lista">
                  {lote.fotos.map((archivo) => (
                    <a key={archivo} href={repositorios.lotes.urlFoto(lote, archivo)} target="_blank" rel="noreferrer">
                      <img src={repositorios.lotes.urlFoto(lote, archivo)} alt={`Foto de ${lote.codigo}`} />
                    </a>
                  ))}
                </div>
              </div>
            )}

            {!formAccion.tipo && (
              <div className="acciones">
                {lote.estado === 'anunciado' && (
                  <>
                    <button type="button" className="boton" onClick={() => abrirAccion('recepcion')} disabled={!conectado}>Registrar recepción</button>
                    <button type="button" className="boton boton--secundario" onClick={() => abrirAccion('cancelar')} disabled={!conectado}>Cancelar anuncio</button>
                  </>
                )}
                {lote.estado === 'recibido' && (
                  <button type="button" className="boton" onClick={() => abrirAccion('control')} disabled={!conectado}>Iniciar control</button>
                )}
                {lote.estado === 'en_control' && (
                  <>
                    <button type="button" className="boton" onClick={() => abrirAccion('aceptar')} disabled={!conectado}>Aceptar</button>
                    <button type="button" className="boton boton--peligro" onClick={() => abrirAccion('rechazar')} disabled={!conectado}>Rechazar</button>
                  </>
                )}
                {!conectado && <span className="sutil">Sin conexión: las transiciones están deshabilitadas.</span>}
              </div>
            )}

            {formAccion.tipo && (
              <div className="accion-form">
                <h4>{TITULOS_ACCION[formAccion.tipo] || textoEstado(formAccion.tipo)}</h4>
                {formAccion.tipo === 'recepcion' && (
                  <div className="formulario">
                    <Campo etiqueta="Peso bruto (kg)">
                      <input type="number" min="0.01" step="0.01" value={formAccion.peso_bruto} onChange={(e) => setFormAccion({ ...formAccion, peso_bruto: e.target.value })} />
                    </Campo>
                    <Campo etiqueta="Peso del recipiente (kg)">
                      <input type="number" min="0" step="0.01" value={formAccion.peso_recipiente} onChange={(e) => setFormAccion({ ...formAccion, peso_recipiente: e.target.value })} />
                    </Campo>
                  </div>
                )}
                {formAccion.tipo === 'aceptar' && (
                  <Campo etiqueta="Calidad">
                    <select value={formAccion.calidad} onChange={(e) => setFormAccion({ ...formAccion, calidad: e.target.value })}>
                      {CALIDADES.map((c) => <option key={c} value={c}>{c}</option>)}
                    </select>
                  </Campo>
                )}
                {(formAccion.tipo === 'rechazar' || formAccion.tipo === 'cancelar') && (
                  <Campo etiqueta="Motivo" ayuda={formAccion.tipo === 'rechazar' ? 'Obligatorio para el rechazo.' : 'Opcional para la cancelación.'}>
                    <textarea rows={3} required={formAccion.tipo === 'rechazar'} value={formAccion.motivo} onChange={(e) => setFormAccion({ ...formAccion, motivo: e.target.value })} />
                  </Campo>
                )}
                {formAccion.tipo === 'control' && <p>Se registrará el inicio del control de calidad.</p>}
                <ErrorBanner mensaje={accion.error} />
                <div className="acciones">
                  <button type="button" className="boton boton--secundario" onClick={() => { setFormAccion(FORM_ACCION_VACIA); accion.limpiar() }}>Volver</button>
                  <button type="button" className="boton" onClick={ejecutarAccion} disabled={accion.procesando || !conectado}>{accion.procesando ? 'Procesando…' : 'Confirmar'}</button>
                </div>
              </div>
            )}

            <h4>Historial de eventos</h4>
            <Tabla
              columnas={[
                { clave: 'fecha', titulo: 'Fecha', render: (ev) => fechaHora(ev.fecha) },
                { clave: 'estado', titulo: 'Estado', render: (ev) => <EstadoLote estado={ev.estado} /> },
                { clave: 'detalle', titulo: 'Detalle' },
                { clave: 'origen', titulo: 'Origen', render: (ev) => ev.origen || '—' },
              ]}
              filas={eventos.items}
              vacio="Todavía no hay eventos para este lote."
            />
          </div>
        </Modal>
      )}

    </>
  )
}
