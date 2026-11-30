export default function App() {
  return (
    <div className="app">
      <header className="app__header">
        <span className="app__mark" aria-hidden="true">
          A
        </span>
        <div>
          <h1>AgroAcopio</h1>
          <p>Panel de administración del centro de acopio</p>
        </div>
      </header>

      <main className="app__main">
        <section className="panel">
          <h2>Infraestructura base lista</h2>
          <p>
            Este proyecto React con Vite está preparado para recibir las
            funcionalidades del panel en la ETAPA 4. Las operaciones y los
            datos se incorporarán desde PocketBase, sin datos simulados.
          </p>
        </section>
      </main>
    </div>
  )
}
