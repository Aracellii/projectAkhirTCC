import { useEffect, useState } from 'react';
import './AddProductCategory.css';

export default function AddProductCategory({ onCategoryAdded, editingCategory, onCancelEdit }) {
  const [formData, setFormData] = useState({ category_name: '', credit_per_kg: '' });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const API_BASE_URL = 'http://localhost:5000/api/v1';
  const isEditMode = Boolean(editingCategory?.category_id);

  useEffect(() => {
    if (!editingCategory) {
      setFormData({ category_name: '', credit_per_kg: '' });
      return;
    }

    setFormData({
      category_name: editingCategory.category_name || '',
      credit_per_kg: editingCategory.credit_per_kg ?? '',
    });
  }, [editingCategory]);

  const getAuthHeader = () => {
    const token = localStorage.getItem('token');
    return { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' };
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData(prev => ({ ...prev, [name]: value }));
    setError('');
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!formData.category_name) {
      setError('Nama kategori harus diisi');
      return;
    }
    try {
      setLoading(true);
      const endpoint = isEditMode
        ? `${API_BASE_URL}/categories/${editingCategory.category_id}`
        : `${API_BASE_URL}/categories`;
      const method = isEditMode ? 'PUT' : 'POST';

      const response = await fetch(endpoint, {
        method,
        headers: getAuthHeader(),
        body: JSON.stringify({
          category_name: formData.category_name,
          credit_per_kg: formData.credit_per_kg ? parseInt(formData.credit_per_kg) : 0
        })
      });
      if (!response.ok) {
        const data = await response.json();
        throw new Error(data.message || 'Gagal menyimpan kategori');
      }
      setFormData({ category_name: '', credit_per_kg: '' });
      if (isEditMode) {
        onCancelEdit();
      }
      onCategoryAdded();
    } catch (err) {
      setError(err.message || 'Terjadi kesalahan');
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      {isEditMode && (
        <div className="form-mode-banner">
          <span>Edit kategori {editingCategory.category_name}</span>
          <button type="button" className="form-cancel-btn" onClick={onCancelEdit}>
            Batal Edit
          </button>
        </div>
      )}

      <div className="form-field">
        <label htmlFor="cat-name">Nama Kategori</label>
        <input
          type="text"
          id="cat-name"
          name="category_name"
          value={formData.category_name}
          onChange={handleChange}
          required
        />
      </div>

      <div className="form-field">
        <label htmlFor="cat-credit">Kredit per kg</label>
        <input
          type="number"
          id="cat-credit"
          name="credit_per_kg"
          value={formData.credit_per_kg}
          onChange={handleChange}
          min="0"
        />
  
      </div>

      {error && (
        <div className="field-error">
          <span>⚠️</span>
          {error}
        </div>
      )}

      <button type="submit" className="form-submit-btn" disabled={loading}>
        {loading ? (
          <>
            <span className="btn-mini-spinner" />
            Menyimpan...
          </>
        ) : (
          isEditMode ? 'Simpan Perubahan Kategori' : '+ Tambah Kategori'
        )}
      </button>
    </form>
  );
}