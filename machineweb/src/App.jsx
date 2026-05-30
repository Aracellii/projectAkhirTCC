import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import './App.css'

const API_BASE_URL =
  'https://backendproject-195566729257.asia-east1.run.app/api/v1'

function App() {
  const [machines, setMachines] = useState([])
  const [selectedId, setSelectedId] = useState('')
  const [isLoading, setIsLoading] = useState(true)
  const [error, setError] = useState('')
  const navigate = useNavigate()

  useEffect(() => {
    let isMounted = true

    const loadMachines = async () => {
      setIsLoading(true)
      setError('')

      try {
        const response = await fetch(`${API_BASE_URL}/machines`)
        if (!response.ok) {
          throw new Error('Gagal memuat data mesin')
        }

        const data = await response.json()
        const list = Array.isArray(data) ? data : []

        if (isMounted) {
          setMachines(list)
          // Tidak auto-select — user harus memilih sendiri
        }
      } catch (err) {
        if (isMounted) {
          setError(err?.message || 'Gagal memuat data mesin')
        }
      } finally {
        if (isMounted) {
          setIsLoading(false)
        }
      }
    }

    loadMachines()

    return () => {
      isMounted = false
    }
  }, [])

  const handleSelect = (event) => {
    const nextId = event.target.value
    setSelectedId(nextId)

    // Langsung pindah ke halaman QR saat mesin dipilih
    if (nextId) {
      navigate(`/machines/${nextId}/qr`)
    }
  }

  const statusLabel = isLoading ? 'Memuat' : error ? 'Terputus' : 'Tersambung'
  const statusClass = isLoading ? '' : error ? 'disconnected' : 'connected'

  return (
    <div className="page">
      <header className="site-header">
        <div className="nav-brand">
          <div className="nav-logo" aria-hidden="true"></div>
          <span className="nav-name">Waste</span>
        </div>
        <p className="eyebrow">Machine Web</p>
        <h1>Pilih mesin dan tampilkan QR</h1>
      </header>

      <main className="card">
        <div className="controls">
          <div className="field">
            <label htmlFor="machine-select">Pilih mesin</label>
            <select
              id="machine-select"
              value={selectedId}
              onChange={handleSelect}
              disabled={isLoading || machines.length === 0}
            >
              {/* Placeholder default */}
              <option value="">
                {isLoading
                  ? 'Memuat daftar mesin...'
                  : machines.length === 0
                    ? 'Belum ada mesin'
                    : '— Pilih mesin —'}
              </option>

              {machines.map((machine) => (
                <option
                  key={machine.machine_id}
                  value={String(machine.machine_id)}
                >
                  {machine.name || `Mesin ${machine.machine_id}`}
                </option>
              ))}
            </select>
          </div>

          <div className={`hint ${statusClass}`}>
            <span>Status API</span>
            <strong>{statusLabel}</strong>
          </div>
        </div>

        {error ? <p className="error">{error}</p> : null}

        {isLoading ? (
          <div className="skeleton" aria-hidden="true">
            <div></div>
            <div></div>
            <div></div>
          </div>
        ) : null}

        {!isLoading && !error && machines.length > 0 && !selectedId ? (
          <p className="note">
            {machines.length} mesin tersedia 
          </p>
        ) : null}
      </main>

     
    </div>
  )
}

export default App