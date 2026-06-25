import React, { useState, useEffect } from 'react';
import { AuthProvider, useAuth } from './context/AuthContext';
import { LoginPage } from './pages/LoginPage';
import { SimulatorPage } from './pages/SimulatorPage';
import { AdminDashboard } from './pages/AdminDashboard';
import logoImg from './assets/logo.png';

const Router: React.FC = () => {
  const { user, loading } = useAuth();
  const [hash, setHash] = useState(window.location.hash);

  // Monitor window hash changes
  useEffect(() => {
    const handleHashChange = () => setHash(window.location.hash);
    window.addEventListener('hashchange', handleHashChange);
    return () => window.removeEventListener('hashchange', handleHashChange);
  }, []);

  // 1. Loading Screen
  if (loading) {
    return (
      <div className="loading-screen" style={{ backgroundColor: '#f0f2f5', height: '100vh' }}>
        <div className="loading-content">
          <span style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', animation: 'pulse 1.5s infinite' }}>
            <img src={logoImg} alt="Sebratel" style={{ height: '48px', width: 'auto', objectFit: 'contain' }} />
          </span>
          <div className="progress-bar-container">
            <div className="progress-bar" style={{ width: '100%', animation: 'loading-stripes 2s infinite linear' }}></div>
          </div>
          <span className="loading-text">Conectando ao servidor seguro...</span>
        </div>
        <style>{`
          @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
          }
          @keyframes loading-stripes {
            0% { background-position: 0 0; }
            100% { background-position: 40px 0; }
          }
          .progress-bar {
            background-image: linear-gradient(
              45deg,
              rgba(255,255,255,0.15) 25%,
              transparent 25%,
              transparent 50%,
              rgba(255,255,255,0.15) 50%,
              rgba(255,255,255,0.15) 75%,
              transparent 75%,
              transparent
            );
            background-size: 40px 40px;
          }
        `}</style>
      </div>
    );
  }

  // 2. Guest Flow
  if (!user) {
    // If not logged in, force hash to empty (Login page)
    if (window.location.hash !== '') {
      window.location.hash = '';
    }
    return <LoginPage />;
  }

  // 3. Authenticated Admin Flow
  if (user.role === 'admin') {
    if (hash === '#/simulator') {
      return <SimulatorPage />;
    } else {
      // Default admins to dashboard
      if (hash !== '#/admin') {
        window.location.hash = '#/admin';
      }
      return <AdminDashboard />;
    }
  }

  // 4. Authenticated Collaborator Flow
  // Collaborators are locked into the simulator page
  if (hash !== '#/simulator') {
    window.location.hash = '#/simulator';
  }
  return <SimulatorPage />;
};

function App() {
  return (
    <AuthProvider>
      <Router />
    </AuthProvider>
  );
}

export default App;
