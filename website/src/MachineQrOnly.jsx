import { useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { API_BASE_URL } from './apiConfig';
import './MachineWeb.css';

function MachineQrOnly() {
  const { id } = useParams();
  const [searchParams] = useSearchParams();
  const from = searchParams.get('from');
  const [imgError, setImgError] = useState(false);
  const [imgLoaded, setImgLoaded] = useState(false);

  const backLink = from === 'admin' ? '/admin?tab=machine-web' : '/machines';

  if (!id) {
    return (
      <div className="machine-qr-only">
        <p className="machine-qr-error">ID mesin tidak ditemukan.</p>
        <Link to={backLink} className="machine-qr-back">
          ← Kembali
        </Link>
      </div>
    );
  }

  const qrUrl = `${API_BASE_URL}/machines/${id}/qr`;

  return (
    <div className="machine-qr-only">
      {!imgLoaded && !imgError && (
        <p className="machine-qr-label">Memuat QR...</p>
      )}

      {imgError ? (
        <>
          <p className="machine-qr-error">Gagal memuat QR untuk mesin {id}.</p>
          <Link to={backLink} className="machine-qr-back">
            ← Kembali
          </Link>
        </>
      ) : (
        <>
          <img
            src={qrUrl}
            alt={`QR mesin ${id}`}
            onLoad={() => setImgLoaded(true)}
            onError={() => setImgError(true)}
            style={{ display: imgLoaded ? 'block' : 'none' }}
          />
          {imgLoaded && (
            <>
              <p className="machine-qr-label">Mesin {id}</p>
              <Link to={backLink} className="machine-qr-back">
                ← Pilih mesin lain
              </Link>
            </>
          )}
        </>
      )}
    </div>
  );
}

export default MachineQrOnly;
