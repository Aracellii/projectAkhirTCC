import { useState, useEffect } from 'react';
import { API_BASE_URL } from './apiConfig';
import './AdminDashboard.css';

export default function UserManagement({ onLogout }) {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(false);
  const [editingUser, setEditingUser] = useState(null);
  const [passwordUser, setPasswordUser] = useState(null);
  const [showAddForm, setShowAddForm] = useState(true);

  // Forms state
  const [formData, setFormData] = useState({ username: '', email: '', password: '', roles: 'user' });
  const [editFormData, setEditFormData] = useState({ username: '', email: '', roles: '' });
  const [passwordFormData, setPasswordFormData] = useState({ newPassword: '' });

  const getAuthHeader = () => {
    const token = localStorage.getItem('token');
    return {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    };
  };

  const fetchUsers = async () => {
    try {
      setLoading(true);
      const response = await fetch(`${API_BASE_URL}/users`, { headers: getAuthHeader() });
      if (!response.ok) throw new Error('Failed to fetch users');
      const data = await response.json();
      setUsers(data.data || []);
    } catch (error) {
      console.error('Error fetching users:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchUsers();
  }, []);

  const handleAddSubmit = async (e) => {
    e.preventDefault();
    try {
      const response = await fetch(`${API_BASE_URL}/users`, {
        method: 'POST',
        headers: getAuthHeader(),
        body: JSON.stringify(formData)
      });
      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.message || 'Gagal menambahkan user');
      }
      setFormData({ username: '', email: '', password: '', roles: 'user' });
      fetchUsers();
    } catch (err) {
      alert(err.message);
    }
  };

  const handleEditSubmit = async (e) => {
    e.preventDefault();
    try {
      const response = await fetch(`${API_BASE_URL}/users/${editingUser.user_id}`, {
        method: 'PUT',
        headers: getAuthHeader(),
        body: JSON.stringify(editFormData)
      });
      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.message || 'Gagal mengubah user');
      }
      setEditingUser(null);
      fetchUsers();
    } catch (err) {
      alert(err.message);
    }
  };

  const handlePasswordSubmit = async (e) => {
    e.preventDefault();
    try {
      const response = await fetch(`${API_BASE_URL}/users/${passwordUser.user_id}/password`, {
        method: 'PUT',
        headers: getAuthHeader(),
        body: JSON.stringify(passwordFormData)
      });
      if (!response.ok) {
        const error = await response.json();
        throw new Error(error.message || 'Gagal mengganti password');
      }
      setPasswordUser(null);
      setPasswordFormData({ newPassword: '' });
      alert('Password berhasil diganti');
    } catch (err) {
      alert(err.message);
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm('Yakin ingin menghapus pengguna ini?')) return;
    try {
      const response = await fetch(`${API_BASE_URL}/users/${id}`, {
        method: 'DELETE',
        headers: getAuthHeader()
      });
      if (!response.ok) throw new Error('Gagal menghapus user');
      fetchUsers();
    } catch (err) {
      alert(err.message);
    }
  };

  return (
    <div className="content-grid">
      <div className="card">
        <div className="card-header">
          <span className="card-title">
            {showAddForm && 'Tambah Pengguna Baru'}
            {editingUser && `Edit Pengguna #${editingUser.user_id}`}
            {passwordUser && `Ganti Password - ${passwordUser.username}`}
          </span>
        </div>
        <div className="card-body">
          {showAddForm && (
            <form onSubmit={handleAddSubmit} className="dashboard-form">
              <div className="form-group">
                <label>Username</label>
                <input type="text" value={formData.username} onChange={e => setFormData({ ...formData, username: e.target.value })} required />
              </div>
              <div className="form-group">
                <label>Email</label>
                <input type="email" value={formData.email} onChange={e => setFormData({ ...formData, email: e.target.value })} required />
              </div>
              <div className="form-group">
                <label>Password</label>
                <input type="password" value={formData.password} onChange={e => setFormData({ ...formData, password: e.target.value })} required />
              </div>
              <div className="form-group">
                <label>Role</label>
                <select value={formData.roles} onChange={e => setFormData({ ...formData, roles: e.target.value })}>
                  <option value="user">User</option>
                  <option value="admin">Admin</option>
                </select>
              </div>
              <div className="form-actions">
                <button type="submit" className="btn-primary">Simpan</button>
              </div>
            </form>
          )}

          {editingUser && (
            <form onSubmit={handleEditSubmit} className="dashboard-form">
              <div className="form-group">
                <label>Username</label>
                <input type="text" value={editFormData.username} onChange={e => setEditFormData({ ...editFormData, username: e.target.value })} required />
              </div>
              <div className="form-group">
                <label>Email</label>
                <input type="email" value={editFormData.email} onChange={e => setEditFormData({ ...editFormData, email: e.target.value })} required />
              </div>
              <div className="form-group">
                <label>Role</label>
                <select value={editFormData.roles} onChange={e => setEditFormData({ ...editFormData, roles: e.target.value })}>
                  <option value="user">User</option>
                  <option value="admin">Admin</option>
                </select>
              </div>
              <div className="form-actions">
                <button type="button" className="btn-secondary" onClick={() => {
                  setEditingUser(null);
                  setShowAddForm(true);
                }}>
                  Batal
                </button>
                <button type="submit" className="btn-primary">Update</button>
              </div>
            </form>
          )}

          {passwordUser && (
            <form onSubmit={handlePasswordSubmit} className="dashboard-form">
              <div className="form-group">
                <label>Password Baru</label>
                <input type="password" value={passwordFormData.newPassword} onChange={e => setPasswordFormData({ newPassword: e.target.value })} required />
              </div>
              <div className="form-actions">
                <button type="button" className="btn-secondary" onClick={() => {
                  setPasswordUser(null);
                  setShowAddForm(true);
                }}>
                  Batal
                </button>
                <button type="submit" className="btn-primary">Ganti Password</button>
              </div>
            </form>
          )}
        </div>
      </div>

      <div className="card">
        <div className="card-header">
          <span className="card-title">Daftar Pengguna</span>
          <span className="card-count">{users.length} akun</span>
        </div>
        <div className="card-body">
          {loading ? (
            <div className="loading-state">
              <div className="loading-spinner" />
              <span className="loading-text">Memuat data...</span>
            </div>
          ) : users.length === 0 ? (
            <div className="empty-state">
              <p className="empty-title">Belum ada pengguna</p>
            </div>
          ) : (
            <div className="items-list">
              {users.map(user => (
                <div key={user.user_id} className="item-card">
                  <div className="item-card-header">
                    <span className="item-name">{user.username}</span>
                    <span className={`item-badge ${user.roles === 'admin' ? 'badge-admin' : 'badge-user'}`}>
                      {user.roles}
                    </span>
                  </div>
                  <div className="item-detail">
                    <span className="item-detail-icon"></span>
                    {user.email}
                  </div>
                  <div className="item-detail">
                    <span className="item-detail-icon"></span>
                    Saldo: {user.credit || 0}
                  </div>
                  <div className="item-footer">
                    <button
                      className="btn-edit"
                      onClick={() => {
                        setEditingUser(user);
                        setEditFormData({ username: user.username, email: user.email, roles: user.roles });
                        setShowAddForm(false);
                        setPasswordUser(null);
                      }}
                    >
                      Edit
                    </button>
                    <button
                      className="btn-edit"
                      style={{ background: '#f59e0b', color: '#fff', borderColor: '#f59e0b' }}
                      onClick={() => {
                        setPasswordUser(user);
                        setShowAddForm(false);
                        setEditingUser(null);
                      }}
                    >
                      Password
                    </button>
                    <button className="btn-delete" onClick={() => handleDelete(user.user_id)}>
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
  );}