import { useState } from 'react'
import { Link, useParams } from 'react-router-dom'

const API_BASE_URL =
  'https://backendproject-195566729257.asia-east1.run.app/api/v1'

function QrOnly() {
  const { id } = useParams()
  const [imgError, setImgError] = useState(false)
  const [imgLoaded, setImgLoaded] = useState(false)

  if (!id) {
    return (
      <div className="qr-only">
        <p className="qr-error">ID mesin tidak ditemukan.</p>
        <Link to="/" className="qr-back">← Kembali</Link>
      </div>
    )
  }

  const qrUrl = `${API_BASE_URL}/machines/${id}/qr`

  return (
    <div className="qr-only">
      {!imgLoaded && !imgError && (
        <p className="qr-label">Memuat QR...</p>
      )}

      {imgError ? (
        <>
          <p className="qr-error">Gagal memuat QR untuk mesin {id}.</p>
          <Link to="/" className="qr-back">← Kembali</Link>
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
              <p className="qr-label">Mesin {id}</p>
              <Link to="/" className="qr-back">← Pilih mesin lain</Link>
            </>
          )}
        </>
      )}
    </div>
  )
}

export default QrOnly