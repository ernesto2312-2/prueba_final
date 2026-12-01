import { Navigate, Route, Routes } from 'react-router-dom'
import Layout from '../components/Layout.jsx'
import DashboardPage from '../features/dashboard/DashboardPage.jsx'
import LotesPage from '../features/lotes/LotesPage.jsx'
import ProductoresPage from '../features/productores/ProductoresPage.jsx'
import ProductosPage from '../features/productos/ProductosPage.jsx'
import PuntosVentaPage from '../features/puntosVenta/PuntosVentaPage.jsx'
import InventarioPage from '../features/inventario/InventarioPage.jsx'
import DespachosPage from '../features/despachos/DespachosPage.jsx'
import PagosPage from '../features/pagos/PagosPage.jsx'
import HistorialesPage from '../features/historiales/HistorialesPage.jsx'

export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<DashboardPage />} />
        <Route path="lotes" element={<LotesPage />} />
        <Route path="productores" element={<ProductoresPage />} />
        <Route path="productos" element={<ProductosPage />} />
        <Route path="puntos-venta" element={<PuntosVentaPage />} />
        <Route path="inventario" element={<InventarioPage />} />
        <Route path="despachos" element={<DespachosPage />} />
        <Route path="pagos" element={<PagosPage />} />
        <Route path="historiales" element={<HistorialesPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  )
}
