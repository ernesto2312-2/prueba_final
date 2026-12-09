import { useEffect } from 'react'
import { AlertCircle, LoaderCircle, Search, X } from 'lucide-react'

export function PageHeader({ titulo, descripcion, acciones }) {
  return (
    <header className="page-header">
      <div>
        <h2>{titulo}</h2>
        {descripcion && <p>{descripcion}</p>}
      </div>
      {acciones && <div className="page-header__actions">{acciones}</div>}
    </header>
  )
}

export function Card({ children, className = '' }) {
  return <section className={`card ${className}`.trim()}>{children}</section>
}

export function Loading() {
  return (
    <div className="estado">
      <LoaderCircle className="girar" size={20} />
      <span>Cargando datos del servidor…</span>
    </div>
  )
}

export function Empty({ texto = 'No hay registros para mostrar.' }) {
  return <div className="estado estado--vacio">{texto}</div>
}

export function ErrorBanner({ mensaje, onClose }) {
  if (!mensaje) return null
  return (
    <div className="alerta" role="alert">
      <AlertCircle size={18} />
      <span>{mensaje}</span>
      {onClose && (
        <button type="button" className="icono" onClick={onClose} aria-label="Cerrar error">
          <X size={16} />
        </button>
      )}
    </div>
  )
}

export function Badge({ children, tono = 'neutro' }) {
  return <span className={`badge badge--${tono}`}>{children}</span>
}

export function Tabla({ columnas, filas, vacio }) {
  if (!filas.length) return <Empty texto={vacio} />
  return (
    <div className="tabla-contenedor">
      <table className="tabla">
        <thead>
          <tr>
            {columnas.map((c) => (
              <th key={c.clave}>{c.titulo}</th>
            ))}
          </tr>
        </thead>
        <tbody>
          {filas.map((fila, i) => (
            <tr key={fila.id || i}>
              {columnas.map((c) => (
                <td key={c.clave}>{c.render ? c.render(fila) : fila[c.clave]}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

export function Buscador({ valor, onChange, placeholder = 'Buscar…' }) {
  return (
    <label className="buscador">
      <Search size={16} />
      <input
        value={valor}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        aria-label={placeholder}
      />
    </label>
  )
}

export function Campo({ etiqueta, children, ayuda }) {
  return (
    <label className="campo">
      <span>{etiqueta}</span>
      {children}
      {ayuda && <small>{ayuda}</small>}
    </label>
  )
}

export function Modal({ titulo, onCerrar, children, ancho = 'normal' }) {
  useEffect(() => {
    const cerrar = (e) => e.key === 'Escape' && onCerrar()
    window.addEventListener('keydown', cerrar)
    return () => window.removeEventListener('keydown', cerrar)
  }, [onCerrar])

  return (
    <div className="modal-fondo" onMouseDown={onCerrar}>
      <div
        className={`modal modal--${ancho}`}
        role="dialog"
        aria-modal="true"
        aria-label={titulo}
        onMouseDown={(e) => e.stopPropagation()}
      >
        <header className="modal__cabecera">
          <h3>{titulo}</h3>
          <button type="button" className="icono" onClick={onCerrar} aria-label="Cerrar">
            <X size={18} />
          </button>
        </header>
        <div className="modal__cuerpo">{children}</div>
      </div>
    </div>
  )
}

export function Confirmar({ mensaje, onConfirmar, onCancelar, procesando, bloqueado = false }) {
  return (
    <div className="confirmar">
      <p>{mensaje}</p>
      <div className="acciones">
        <button type="button" className="boton boton--secundario" onClick={onCancelar} disabled={procesando}>
          Volver
        </button>
        <button type="button" className="boton boton--peligro" onClick={onConfirmar} disabled={procesando || bloqueado}>
          {procesando ? 'Procesando…' : 'Confirmar'}
        </button>
      </div>
      {bloqueado && <p className="sutil">Necesitas conexión con el servidor para confirmar.</p>}
    </div>
  )
}
