import { BrowserRouter, Routes, Route, Link, Navigate } from 'react-router-dom';
import AdminDashboard from './AdminDashboard';
import './App.css';
import Login from './Login';
import Register from './Register';
import MachineWeb from './MachineWeb';
import MachineQrOnly from './MachineQrOnly';

function Home() {
  return (
    <div className="home-page">
      {/* Nav */}
      <nav className="nav">
        <div className="nav-brand">
          <div className="nav-logo"></div>
          <span className="nav-name">Waste</span>
        </div>
      </nav>

      {/* Hero */}
      <section className="hero-section">
        

        <h1 className="hero-title">
          Kelola Sampah<br />
          Lebih Cerdas
        </h1>

        <p className="hero-subtitle">
          Sistem manajemen sampah terpadu untuk komunitas yang lebih bersih, 
          hijau, dan berkelanjutan.
        </p>

        <div className="hero-actions">
          <Link to="/login" className="btn-hero-primary">
            Masuk ke Dashboard →
          </Link>
          <Link to="/machines" className="btn-hero-secondary">
            Buka Machine QR
          </Link>
        </div>

        {/* Stats */}
    
      </section>

      
    </div>
  );
}

function ProtectedRoute({ element }) {
  const token = localStorage.getItem('token');
  const roles = localStorage.getItem('roles');
  
  if (!token) {
    return <Navigate to="/login" replace />;
  }
  
  if (roles !== 'admin') {
    return <Navigate to="/login" replace />;
  }
  
  return element;
}

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<Home />} />
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route path="/admin" element={<ProtectedRoute element={<AdminDashboard />} />} />
        <Route path="/machines" element={<MachineWeb />} />
        <Route path="/machines/:id/qr" element={<MachineQrOnly />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;