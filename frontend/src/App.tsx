import { useEffect, useState } from 'react'
import './App.css'

type Health = { status: string; version: string; engine: string }

function App() {
  const [health, setHealth] = useState<Health | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    const check = () =>
      fetch('/api/health')
        .then((r) => (r.ok ? r.json() : Promise.reject(new Error(`HTTP ${r.status}`))))
        .then((h: Health) => {
          setHealth(h)
          setError(null)
        })
        .catch((e: Error) => {
          setHealth(null)
          setError(e.message)
        })
    check()
    const id = setInterval(check, 5000)
    return () => clearInterval(id)
  }, [])

  return (
    <main className="app">
      <h1>Matching Engine Monitor</h1>
      <section className="status">
        <span className={health ? 'dot up' : 'dot down'} />
        {health
          ? `Backend ${health.status} — server v${health.version}, engine v${health.engine}`
          : `Backend unreachable${error ? ` (${error})` : ''}`}
      </section>
    </main>
  )
}

export default App
