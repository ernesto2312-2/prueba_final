import { NavLink, Outlet } from 'react-router-dom'
import {
  ClipboardList,
  History,
  LayoutDashboard,
  Layers3,
  Moon,
  Package,
  Sprout,
  Store,
  Sun,
  Truck,
  Users,
  Wallet,
  WifiOff,
} from 'lucide-react'
import { useConexion } from '../hooks/useConexion.js'
import { useTema } from '../hooks/useTema.js'
import { ConexionContext } from './ConexionContext.jsx'

const ENLACES = [
  { a: '/', texto: 'Resumen', Icono: LayoutDashboard, fin: true },
  { a: '/lotes', texto: 'Lotes', Icono: Layers3 },
  { a: '/productores', texto: 'Productores', Icono: Users },
  { a: '/productos', texto: 'Productos', Icono: Package },
  { a: '/puntos-venta', texto: 'Puntos de venta', Icono: Store },
  { a: '/inventario', texto: 'Inventario', Icono: ClipboardList },
  { a: '/despachos', texto: 'Despachos', Icono: Truck },
  { a: '/pagos', texto: 'Cuentas y pagos', Icono: Wallet },
  { a: '/historiales', texto: 'Historiales', Icono: History },
]

export default function Layout() {
  const conectado = useConexion()
  const { tema, alternar } = useTema()

  return (
    <div className="app">
      <aside className="barra">
        <div className="marca">
          <span className="marca__icono"><Sprout size={22} /></span>
          <div>
            <strong>AgroAcopio</strong>
            <small>Centro de acopio</small>
          </div>
        </div>
        <nav aria-label="Navegación principal">
          {ENLACES.map(({ a, texto, Icono, fin }) => (
            <NavLink
              key={a}
              to={a}
              end={fin}
              className={({ isActive }) => `enlace${isActive ? ' enlace--activo' : ''}`}
            >
              <Icono size={18} />
              <span>{texto}</span>
            </NavLink>
          ))}
        </nav>
        <p className="barra__aviso">Sin autenticación: el código de productor no es una credencial.</p>
      </aside>

      <div className="contenido">
        <header className="cabecera">
          <div>
            <h1>Panel de administración</h1>
            <p>Datos en vivo desde PocketBase</p>
          </div>
          <div className="cabecera__acciones">
            <button
              type="button"
              className="boton-tema"
              onClick={alternar}
              title={tema === 'oscuro' ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro'}
              aria-label={tema === 'oscuro' ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro'}
            >
              {tema === 'oscuro' ? <Sun size={16} /> : <Moon size={16} />}
              <span>{tema === 'oscuro' ? 'Modo claro' : 'Modo oscuro'}</span>
            </button>
            <span className={`conexion${conectado ? '' : ' conexion--offline'}`} title={conectado ? 'El servidor responde' : 'No se puede contactar con PocketBase'}>
              <i /> {conectado ? 'Conectado' : 'Sin conexión'}
            </span>
          </div>
        </header>
        <ConexionContext.Provider value={conectado}>
          <main className="principal">
            {!conectado && (
              <div className="alerta alerta--suave" role="status">
                <WifiOff size={18} />
                <span>
                  Sin conexión con el servidor: puedes consultar los datos ya cargados, pero las
                  acciones que guardan cambios están deshabilitadas.
                </span>
              </div>
            )}
            <Outlet />
          </main>
        </ConexionContext.Provider>
      </div>
    </div>
  )
}
