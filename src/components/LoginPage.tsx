import React, { useState, useMemo } from 'react';
import { Mail, Lock, Eye, EyeOff, User, Heart, Footprints } from 'lucide-react';
import { authAPI } from '../lib/api';

interface LoginPageProps {
  onLogin: () => void;
}

const LoginPage: React.FC<LoginPageProps> = ({ onLogin }) => {
  const [showPassword, setShowPassword] = useState(false);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  // Generar burbujas una sola vez y mantenerlas fijas
  const bubbles = useMemo(() => {
    return Array.from({ length: 30 }).map((_, i) => {
      const size = 40 + Math.random() * 100;
      const startPos = Math.random() * 100;
      const drift = (Math.random() - 0.5) * 150;
      const delay = Math.random() * 8;
      const duration = 8 + Math.random() * 12;
      const rotation = Math.random() * 360;
      
      return {
        id: i,
        size,
        startPos,
        drift,
        delay,
        duration,
        rotation,
      };
    });
  }, []); // Array vacío = solo se genera una vez

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      await authAPI.login(email, password);
      onLogin();
    } catch (err: any) {
      setError(err.message || 'Error al iniciar sesión');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="login-container">
      {/* Burbujas animadas en caída - Efecto lluvia mejorado */}
      <div className="bubbles-container">
        {bubbles.map((bubble) => (
          <div
            key={bubble.id}
            className="bubble"
            style={{
              left: `${bubble.startPos}%`,
              width: `${bubble.size}px`,
              height: `${bubble.size}px`,
              animationDelay: `${bubble.delay}s`,
              animationDuration: `${bubble.duration}s`,
              '--drift': `${bubble.drift}px`,
              '--rotation': `${bubble.rotation}deg`,
            } as React.CSSProperties}
          >
            <div className="bubble-shine" />
          </div>
        ))}
      </div>

      {/* Formulario de Login/Registro */}
      <div className="login-card">
        {/* Logo */}
        <div className="logo-container">
          <div className="logo-circle">
            <div className="logo-hands">
              <Footprints className="logo-footprints" size={24} />
              <Heart className="logo-heart" size={20} fill="currentColor" />
              <Footprints className="logo-footprints" size={24} />
            </div>
          </div>
        </div>

        {/* Título */}
        <h1 className="login-title">
          Bienvenido
        </h1>
        <p className="login-subtitle">
          Inicia sesión en tu cuenta
        </p>

        {/* Mensajes de Error */}
        {error && (
          <div className="bg-red-50 border-2 border-red-200 text-red-700 px-4 py-3 rounded-lg mb-4 animate-fade-in">
            <p className="text-sm font-semibold">{error}</p>
          </div>
        )}

        {/* Formulario */}
        <form onSubmit={handleSubmit} className="login-form">
          <div className="input-group">
            <div className="input-icon">
              <Mail size={20} />
            </div>
            <input
              type="email"
              placeholder="Correo electrónico"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="login-input"
              required
            />
          </div>

          <div className="input-group">
            <div className="input-icon">
              <Lock size={20} />
            </div>
            <input
              type={showPassword ? 'text' : 'password'}
              placeholder="Contraseña"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="login-input"
              required
            />
            <button
              type="button"
              onClick={() => setShowPassword(!showPassword)}
              className="password-toggle"
            >
              {showPassword ? <EyeOff size={20} /> : <Eye size={20} />}
            </button>
          </div>

          <button type="submit" className="login-button" disabled={loading}>
            {loading ? (
              <div className="flex items-center justify-center gap-2">
                <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                <span>Entrando...</span>
              </div>
            ) : (
              <span>Entrar</span>
            )}
          </button>
        </form>

        {/* Footer */}
        <div className="login-footer">
          <p>© 2025 Sistema POS - Todos los derechos reservados</p>
        </div>
      </div>
    </div>
  );
};

export default LoginPage;

