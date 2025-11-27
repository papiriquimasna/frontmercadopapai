import React, { useState, useEffect } from 'react';
import DashboardLayout from './components/DashboardLayout';
import LoginPage from './components/LoginPage';
import { authAPI } from './lib/api';

const App: React.FC = () => {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // Verificar si hay sesión activa
    const token = localStorage.getItem('access_token');
    const user = authAPI.getCurrentUser();
    
    if (token && user) {
      setIsAuthenticated(true);
    }
    
    setLoading(false);
  }, []);

  const handleLogin = () => {
    setIsAuthenticated(true);
  };

  const handleLogout = async () => {
    await authAPI.logout();
    setIsAuthenticated(false);
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gradient-beige">
        <div className="text-center">
          <div className="w-16 h-16 border-4 border-[#5A5A58] border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
          <p className="text-[#8A8A88] font-semibold">Cargando...</p>
        </div>
      </div>
    );
  }

  if (!isAuthenticated) {
    return <LoginPage onLogin={handleLogin} />;
  }

  return (
    <div className="relative w-full h-screen overflow-hidden bg-gradient-beige">
      <DashboardLayout isBlurred={false} onLogout={handleLogout} />
    </div>
  );
};

export default App;