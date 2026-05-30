import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { API_BASE_URL } from './apiConfig';
import './MachineWeb.css';

function MachineWeb() {
  const [machines, setMachines] = useState([]);
  const [selectedId, setSelectedId] = useState('');
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState('');
  const navigate = useNavigate();

  useEffect(() => {
    let isMounted = true;

    const loadMachines = async () => {
      setIsLoading(true);
      setError('');

      try {
        const response = await fetch(`${API_BASE_URL}/machines`);
        if (!response.ok) {
          throw new Error('Gagal memuat data mesin');
        }

        const data = await response.json();
        const list = Array.isArray(data) ? data : [];

        if (isMounted) {
          setMachines(list);
        }
      } catch (err) {
        if (isMounted) {
          setError(err?.message || 'Gagal memuat data mesin');
        }
      } finally {
        if (isMounted) {
          setIsLoading(false);
        }
      }
    };

    loadMachines();

    return () => {
      isMounted = false;
    };
  }, []);

  const handleSelect = (event) => {
    const nextId = event.target.value;
    setSelectedId(nextId);

    if (nextId) {
      navigate(`/machines/${nextId}/qr`);
    }
  };

  const statusLabel = isLoading ? 'Memuat' : error ? 'Terputus' : 'Tersambung';
  const statusClass = isLoading ? '' : error ? 'disconnected' : 'connected';

  return (
    <div className="machine-page">
      <header className="machine-header">
        <div className="machine-brand">
          <div className="machine-logo" aria-hidden="true"></div>
          <span className="machine-name">Waste</span>
        </div>
        <p className="machine-eyebrow">Machine Web</p>
        <h1 className="machine-title">Pilih mesin dan tampilkan QR</h1>
        <p className="machine-subtitle">
          Gunakan menu ini untuk menampilkan QR mesin untuk proses setoran.
        </p>
      </header>

      <main className="machine-card">
        <div className="machine-controls">
          <div className="machine-field">
            <label htmlFor="machine-select">Pilih mesin</label>
            <select
              id="machine-select"
              value={selectedId}
              onChange={handleSelect}
              disabled={isLoading || machines.length === 0}
            >
              <option value="">
                {isLoading
                  ? 'Memuat daftar mesin...'
                  : machines.length === 0
                    ? 'Belum ada mesin'
                    : '— Pilih mesin —'}
              </option>
              {machines.map((machine) => (
                <option key={machine.machine_id} value={String(machine.machine_id)}>
                  {machine.name || `Mesin ${machine.machine_id}`}
                </option>
              ))}
            </select>
          </div>

          <div className={`machine-hint ${statusClass}`}>
            <span>Status API</span>
            <strong>{statusLabel}</strong>
          </div>
        </div>

        {error ? <p className="machine-error">{error}</p> : null}

        {isLoading ? (
          <div className="machine-skeleton" aria-hidden="true">
            <div></div>
            <div></div>
            <div></div>
          </div>
        ) : null}

        {!isLoading && !error && machines.length > 0 && !selectedId ? (
          <p className="machine-note">{machines.length} mesin tersedia</p>
        ) : null}
      </main>
    </div>
  );
}

export default MachineWeb;
