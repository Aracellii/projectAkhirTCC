import { useState, useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import AddDonationLocation from './AddDonationLocation';
import AddProductCategory from './AddProductCategory';
import UserManagement from './UserManagement';
import { API_BASE_URL } from './apiConfig';
import './AdminDashboard.css';

export default function AdminDashboard() {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const [activeTab, setActiveTab] = useState(searchParams.get('tab') || 'donation-location');
  const [locations, setLocations] = useState([]);
  const [categories, setCategories] = useState([]);
  const [categoryStats, setCategoryStats] = useState([]);
  const [scanLogs, setScanLogs] = useState([]);
  const [editingLocation, setEditingLocation] = useState(null);
  const [editingCategory, setEditingCategory] = useState(null);
  const [loading, setLoading] = useState(false);
  const username = localStorage.getItem('username') || 'Admin';

  const getAuthHeader = () => {
    const token = localStorage.getItem('token');
    return {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    };
  };

  const fetchDonationLocations = async () => {
    try {
      setLoading(true);
      const response = await fetch(`${API_BASE_URL}/machines`);
      if (!response.ok) throw new Error('Failed to fetch locations');
      const data = await response.json();
      setLocations(data);
    } catch (error) {
      console.error('Error fetching locations:', error);
    } finally {
      setLoading(false);
    }
  };

  const fetchCategories = async () => {
    try {
      setLoading(true);
      const response = await fetch(`${API_BASE_URL}/categories`, { headers: getAuthHeader() });
      if (!response.ok) throw new Error('Failed to fetch categories');
      const data = await response.json();
      setCategories(data);
    } catch (error) {
      console.error('Error fetching categories:', error);
    } finally {
      setLoading(false);
    }
  };

  const fetchScanLogs = async () => {
    try {
      setLoading(true);
      const response = await fetch(`${API_BASE_URL}/logs`, { headers: getAuthHeader() });
      if (!response.ok) throw new Error('Failed to fetch logs');
      const data = await response.json();
      setScanLogs(data);
    } catch (error) {
      console.error('Error fetching logs:', error);
    } finally {
      setLoading(false);
    }
  };

  const fetchCategoryStats = async () => {
    try {
      setLoading(true);
      const response = await fetch(`${API_BASE_URL}/categories/stats`, { headers: getAuthHeader() });
      if (!response.ok) throw new Error('Failed to fetch category stats');
      const data = await response.json();
      setCategoryStats(data);
    } catch (error) {
      console.error('Error fetching category stats:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    // Update URL when tab changes so it persists on reload/back
    setSearchParams({ tab: activeTab }, { replace: true });

    if (activeTab === 'donation-location' || activeTab === 'machine-web') {
      setEditingCategory(null);
      fetchDonationLocations();
    } else if (activeTab === 'product-category') {
      setEditingLocation(null);
      fetchCategories();
    } else if (activeTab === 'category-stats') {
      fetchCategoryStats();
    } else if (activeTab === 'scan-logs') {
      fetchScanLogs();
    }
  }, [activeTab, setSearchParams]);

  const handleDeleteLocation = async (id) => {
    if (!window.confirm('Yakin ingin menghapus lokasi donasi ini?')) return;
    try {
      const response = await fetch(`${API_BASE_URL}/machines/${id}`, {
        method: 'DELETE',
        headers: getAuthHeader()
      });
      if (!response.ok) throw new Error('Failed to delete');
      if (editingLocation?.machine_id === id) {
        setEditingLocation(null);
      }
      fetchDonationLocations();
    } catch (error) {
      console.error('Error deleting location:', error);
    }
  };

  const handleEditLocation = (location) => {
    setEditingLocation(location);
  };

  const handleEditCategory = (category) => {
    setEditingCategory(category);
  };

  const handleDeleteCategory = async (id) => {
    if (!window.confirm('Yakin ingin menghapus kategori ini?')) return;

    try {
      const response = await fetch(`${API_BASE_URL}/categories/${id}`, {
        method: 'DELETE',
        headers: getAuthHeader(),
      });

      if (!response.ok) {
        const data = await response.json();
        throw new Error(data.message || 'Gagal menghapus kategori');
      }

      if (editingCategory?.category_id === id) {
        setEditingCategory(null);
      }

      fetchCategories();
    } catch (error) {
      console.error('Error deleting category:', error);
      window.alert(error.message || 'Gagal menghapus kategori');
    }
  };

  const handleLogout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem('roles');
    localStorage.removeItem('username');
    navigate('/login');
  };

  const tabs = [
    { id: 'donation-location', label: 'Lokasi Donasi' },
    { id: 'product-category', label: 'Kategori Produk' },
    { id: 'category-stats', label: 'Statistik Kategori' },
    { id: 'user-management', label: 'User Management' },
    { id: 'machine-web', label: 'Machine Web' },
    { id: 'scan-logs', label: 'Log Aktivitas' },
  ];

  const pageInfo = {
    'donation-location': { title: 'Lokasi Donasi', subtitle: 'Kelola titik pengumpulan sampah dan drop point' },
    'product-category': { title: 'Kategori Produk', subtitle: 'Atur kategori produk daur ulang dan nilai kredit' },
    'category-stats': { title: 'Statistik Kategori', subtitle: 'Total berat sumbangan per kategori sampah' },
    'user-management': { title: 'User Management', subtitle: 'Kelola akun admin dan pengguna aplikasi' },
    'machine-web': { title: 'Machine Web', subtitle: 'Pilih mesin dan tampilkan QR untuk setoran' },
    'scan-logs': { title: 'Log Aktivitas', subtitle: '' },
  };

  return (
    <div className="admin-layout">
      {/* Sidebar */}
      <aside className="admin-sidebar">
        <div className="sidebar-header">
          <div className="sidebar-logo">
            <div className="sidebar-logo-icon"></div>
            <span className="sidebar-logo-text">Waste</span>
          </div>
        </div>

        <nav className="sidebar-nav">
          <span className="sidebar-section-label">Menu</span>
          {tabs.map(tab => (
            <button
              key={tab.id}
              className={`nav-item ${activeTab === tab.id ? 'active' : ''}`}
              onClick={() => setActiveTab(tab.id)}
            >
              {tab.label}
            </button>
          ))}
        </nav>

        <div className="sidebar-footer">
          <div className="sidebar-user">
            <div className="sidebar-user-avatar">👤</div>
            <div className="sidebar-user-info">
              <span className="sidebar-user-name">{username}</span>
              <div className="sidebar-user-role-row">
                <span className="sidebar-user-role">Administrator</span>
                <button type="button" className="sidebar-logout-btn" onClick={handleLogout}>
                  Logout
                </button>
              </div>
            </div>
          </div>
        </div>
      </aside>

      {/* Main */}
      <div className="admin-main">
        {/* Topbar */}
        <header className="admin-topbar">
          <div className="topbar-breadcrumb">
            <span className="breadcrumb-home">Dashboard</span>
            <span className="breadcrumb-sep">›</span>
            <span className="breadcrumb-current">{pageInfo[activeTab].title}</span>
          </div>
          <div className="topbar-actions">
            
          </div>
        </header>

        {/* Content */}
        <main className="admin-content">
          <div className="page-header">
            <h1 className="page-title">{pageInfo[activeTab].title}</h1>
            <p className="page-subtitle">{pageInfo[activeTab].subtitle}</p>
          </div>

          {/* Donation Locations */}
          {activeTab === 'donation-location' && (
            <div className="content-grid">
              <div className="card">
                <div className="card-header">
                  <span className="card-title">
                    {editingLocation ? `Edit Lokasi #${editingLocation.machine_id}` : 'Tambah Lokasi Baru'}
                  </span>
                </div>
                <div className="card-body">
                  <AddDonationLocation
                    onLocationAdded={fetchDonationLocations}
                    editingLocation={editingLocation}
                    onCancelEdit={() => setEditingLocation(null)}
                  />
                </div>
              </div>

              <div className="card">
                <div className="card-header">
                  <span className="card-title">Daftar Lokasi</span>
                  <span className="card-count">{locations.length} lokasi</span>
                </div>
                <div className="card-body">
                  {loading ? (
                    <div className="loading-state">
                      <div className="loading-spinner" />
                      <span className="loading-text">Memuat data...</span>
                    </div>
                  ) : locations.length === 0 ? (
                    <div className="empty-state">
                      <div className="empty-icon"></div>
                      <p className="empty-title">Belum ada lokasi</p>
                      <p className="empty-desc">Tambahkan lokasi donasi pertama Anda</p>
                    </div>
                  ) : (
                    <div className="items-list">
                      {locations.map(loc => (
                        <div key={loc.machine_id} className="item-card">
                          <div className="item-card-header">
                            <span className="item-name">{loc.name}</span>
                            <span className={`item-badge ${loc.is_active ? 'badge-active' : 'badge-inactive'}`}>
                              {loc.is_active ? '● Aktif' : '● Nonaktif'}
                            </span>
                          </div>
                          <div className="item-detail">
                            <span className="item-detail-icon"></span>
                            {loc.address}
                          </div>
                          <div className="item-detail">
                            <span className="item-detail-icon"></span>
                            {loc.city}
                          </div>
                          {loc.latitude && loc.longitude && (
                            <div className="item-coord">
                              {loc.latitude}, {loc.longitude}
                            </div>
                          )}
                          <div className="item-footer">
                            <button className="btn-edit" onClick={() => handleEditLocation(loc)}>
                               Edit
                            </button>
                             <button className="btn-delete" onClick={() => handleDeleteLocation(loc.machine_id)}>
                               Hapus
                            </button>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}

          {/* Product Categories */}
          {activeTab === 'product-category' && (
            <div className="content-grid">
              <div className="card">
                <div className="card-header">
                  <span className="card-title">
                    {editingCategory ? `Edit Kategori #${editingCategory.category_id}` : 'Tambah Kategori Baru'}
                  </span>
                </div>
                <div className="card-body">
                  <AddProductCategory
                    onCategoryAdded={fetchCategories}
                    editingCategory={editingCategory}
                    onCancelEdit={() => setEditingCategory(null)}
                  />
                </div>
              </div>

              <div className="card">
                <div className="card-header">
                  <span className="card-title">Daftar Kategori</span>
                  <span className="card-count">{categories.length} kategori</span>
                </div>
                <div className="card-body">
                  {loading ? (
                    <div className="loading-state">
                      <div className="loading-spinner" />
                      <span className="loading-text">Memuat data...</span>
                    </div>
                  ) : categories.length === 0 ? (
                    <div className="empty-state">
                      <div className="empty-icon">🗂️</div>
                      <p className="empty-title">Belum ada kategori</p>
                      <p className="empty-desc">Tambahkan kategori produk daur ulang</p>
                    </div>
                  ) : (
                    <div className="items-list">
                      {categories.map(cat => (
                        <div key={cat.category_id} className="item-card">
                          <div className="item-card-header">
                            <span className="item-name">{cat.category_name}</span>
                          </div>
                          <div className="category-credits">
                            <div className="credit-pill">
                              <span className="credit-icon"></span>
                              {cat.credit_per_kg} kredit / kg
                            </div>
                          </div>
                           <div className="item-footer">
                            <button className="btn-edit" onClick={() => handleEditCategory(cat)}>
                              Edit
                            </button>
                            <button className="btn-delete" onClick={() => handleDeleteCategory(cat.category_id)}>
                              Hapus
                            </button>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}

          {activeTab === 'user-management' && (
            <UserManagement />
          )}

          {activeTab === 'machine-web' && (
            <div className="content-grid">
              <div className="card">
                <div className="card-header">
                  <span className="card-title">Tampilkan QR Mesin</span>
                </div>
                <div className="card-body">
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', maxWidth: '400px' }}>
                    <label htmlFor="machine-select" style={{ fontWeight: '600', color: 'var(--text-h)' }}>
                      Pilih mesin
                    </label>
                    <select
                      id="machine-select"
                      onChange={(e) => {
                        if (e.target.value) {
                          navigate(`/machines/${e.target.value}/qr?from=admin`);
                        }
                      }}
                      disabled={loading || locations.filter(loc => loc.is_active).length === 0}
                      style={{
                        appearance: 'none',
                        borderRadius: '14px',
                        border: '1px solid var(--border)',
                        padding: '12px 16px',
                        fontSize: '16px',
                        fontFamily: 'var(--font-body)',
                        background: 'var(--surface)',
                        color: 'var(--text-h)',
                        cursor: 'pointer',
                        transition: 'border-color 0.2s, box-shadow 0.2s'
                      }}
                    >
                      <option value="">
                        {loading
                          ? 'Memuat daftar mesin...'
                          : locations.filter(loc => loc.is_active).length === 0
                            ? 'Belum ada mesin aktif'
                            : '— Pilih mesin —'}
                      </option>
                      {locations.filter(loc => loc.is_active).map((loc) => (
                        <option key={loc.machine_id} value={loc.machine_id}>
                          {loc.name || `Mesin ${loc.machine_id}`}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>
              </div>
            </div>
          )}

          {activeTab === 'category-stats' && (
            <div className="content-grid" style={{ gridTemplateColumns: '1fr' }}>
              <div className="card">
                <div className="card-header">
                  <span className="card-title">Total Donasi (Kg) per Kategori</span>
                  <span className="card-count">{categoryStats.length} kategori</span>
                </div>
                <div className="card-body">
                  {loading ? (
                    <div className="loading-state">
                      <div className="loading-spinner" />
                      <span className="loading-text">Memuat statistik...</span>
                    </div>
                  ) : categoryStats.length === 0 ? (
                    <div className="empty-state">
                      <p className="empty-title">Belum ada data</p>
                    </div>
                  ) : (
                    <div style={{ overflowX: 'auto' }}>
                      <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left', fontSize: '14px' }}>
                        <thead>
                          <tr style={{ borderBottom: '2px solid var(--border)', color: 'var(--text-muted)' }}>
                            <th style={{ padding: '12px' }}>Nama Kategori</th>
                            <th style={{ padding: '12px' }}>Kredit per Kg</th>
                            <th style={{ padding: '12px', textAlign: 'right' }}>Total Berat (Kg)</th>
                          </tr>
                        </thead>
                        <tbody>
                          {categoryStats.map(stat => (
                            <tr key={stat.category_id} style={{ borderBottom: '1px solid var(--border)' }}>
                              <td style={{ padding: '12px', fontWeight: '500' }}>{stat.category_name}</td>
                              <td style={{ padding: '12px' }}>{stat.credit_per_kg}</td>
                              <td style={{ padding: '12px', textAlign: 'right', fontWeight: 'bold', color: 'var(--primary)' }}>
                                {stat.total_kg} Kg
                              </td>
                            </tr>
                          ))}
                        </tbody>
                        <tfoot>
                          <tr>
                            <td colSpan="2" style={{ padding: '12px', fontWeight: 'bold', textAlign: 'right' }}>Total Keseluruhan:</td>
                            <td style={{ padding: '12px', textAlign: 'right', fontWeight: 'bold' }}>
                              {categoryStats.reduce((sum, item) => sum + item.total_kg, 0)} Kg
                            </td>
                          </tr>
                        </tfoot>
                      </table>
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}

          {activeTab === 'scan-logs' && (
            <div className="content-grid" style={{ gridTemplateColumns: '1fr' }}>
              <div className="card">
                <div className="card-header">
                  <span className="card-title">Semua Log</span>
                  <span className="card-count">{scanLogs.length} logs</span>
                </div>
                <div className="card-body">
                  {loading ? (
                    <div className="loading-state">
                      <div className="loading-spinner" />
                      <span className="loading-text">Memuat data log...</span>
                    </div>
                  ) : scanLogs.length === 0 ? (
                    <div className="empty-state">
                      <p className="empty-title">Belum ada log</p>
                    </div>
                  ) : (
                    <div style={{ overflowX: 'auto' }}>
                      <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left', fontSize: '14px' }}>
                        <thead>
                          <tr style={{ borderBottom: '2px solid var(--border)', color: 'var(--text-muted)' }}>
                            <th style={{ padding: '12px' }}>ID Log</th>
                            <th style={{ padding: '12px' }}>Waktu Scan</th>
                            <th style={{ padding: '12px' }}>User ID</th>
                            <th style={{ padding: '12px' }}>Machine ID</th>
                            <th style={{ padding: '12px' }}>Donation ID</th>
                          </tr>
                        </thead>
                        <tbody>
                          {scanLogs.map(log => (
                            <tr key={log.scan_log_id} style={{ borderBottom: '1px solid var(--border)' }}>
                              <td style={{ padding: '12px', fontWeight: '500' }}>{log.scan_log_id}</td>
                              <td style={{ padding: '12px' }}>{new Date(log.scanned_at).toLocaleString('id-ID')}</td>
                              <td style={{ padding: '12px' }}>{log.user_id || '-'}</td>
                              <td style={{ padding: '12px' }}>{log.machine_id || '-'}</td>
                              <td style={{ padding: '12px' }}>{log.donation_id || '-'}</td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}
        </main>
      </div>
    </div>
  );
}