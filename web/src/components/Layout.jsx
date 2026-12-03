import { NavLink, Outlet } from 'react-router-dom'
import {
  ClipboardList,
  History,
  LayoutDashboard,
  Layers3,
  Package,
  Sprout,
  Store,
  Truck,
  Users,
  Wallet,
} from 'lucide-react'
import { useConexion } from '../hooks/useConexion.js'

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
          <span className={`conexion${conectado ? '' : ' conexion--offline'}`} title={conectado ? 'El servidor responde' : 'No se puede contactar con PocketBase'}>
            <i /> {conectado ? 'Conectado' : 'Sin conexión'}
          </span>
        </header>
        <main className="principal">
          <Outlet />
        </main>
      </div>
    </div>
  )
}
