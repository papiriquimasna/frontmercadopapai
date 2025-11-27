import React, { useState } from 'react';
import { UserPlus, Mail, Lock, User, ArrowLeft } from 'lucide-react';
import { authAPI } from '../lib/api';

interface RegisterPageProps {
  onRegisterSuccess: () => void;
  onBackToLogin: () => void;
}

const RegisterPage: React.FC<RegisterPageProps> = ({ onRegisterSuccess, onBackToLogin }) => {
  const [formData, setFormData] = useState({
    fullName: '',
    email: '',
    password: '',
    confirmPassword: ''
  });
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  const [success, setSuccess] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');

    // Validaciones
    if (formData.password !== formData.confirmPassword) {
      setError('Las contraseñas no coinciden');
      return;
    }

    if (formData.password.length < 6) {
      setError('La contraseña debe tener al menos 6 caracteres');
      return;
    }

    setLoading(true);

    try {
      await authAPI.register(formData.email, formData.password, formData.fullName);
      
      setSuccess(true);
      setTimeout(() => {
        onRegisterSuccess();
      }, 2000);
    } catch (err: any) {
      setError(err.message || 'Error al registrar usuario');
    } finally {
      setLoading(false);
    }
  };

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData(prev => ({
      ...prev,
      [e.target.name]: e.target.value
    }));
  };

  if (success) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gradient-beige">
        <div className="card-elegant w-full max-w-md p-8 text-center animate-fade-in">
          <div className="w-20 h-20 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
            <UserPlus className="text-green-600" size={40} />
          </div>
          <h2 className="text-2xl font-bold text-[#2C2C2A] mb-2">¡Registro Exitoso!</h2>
          <p className="text-[#8A8A88] mb-4">
            Tu cuenta ha sido creada. Por favor, verifica tu email.
          </p>
          <button
            onClick={onBackToLogin}
            className="btn-elegant w-full"
          >
            Ir al Login
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-beige p-4">
      <div className="card-elegant w-full max-w-md p-8 animate-slide-in-right">
        {/* Header */}
        <div className="text-center mb-8">
          <div className="w-16 h-16 bg-[#5A5A58] rounded-full flex items-center justify-center mx-auto mb-4 shadow-medium">
            <UserPlus className="text-white" size={32} />
          </div>
          <h1 className="text-3xl font-bold text-[#2C2C2A] mb-2">Crear Cuenta</h1>
          <p className="text-[#8A8A88]">Regístrate para acceder al sistema POS</p>
        </div>

        {/* Error Message */}
        {error && (
          <div className="bg-red-50 border-2 border-red-200 text-red-700 px-4 py-3 rounded-lg mb-6 animate-fade-in">
            <p className="text-sm font-semibold">{error}</p>
          </div>
        )}

        {/* Form */}
        <form onSubmit={handleSubmit} className="space-y-5">
          {/* Nombre Completo */}
          <div>
            <label className="block text-sm font-semibold text-[#2C2C2A] mb-2">
              Nombre Completo
            </label>
            <div className="relative">
              <User className="absolute left-4 top-1/2 -translate-y-1/2 text-[#8A8A88]" size={20} />
              <input
                type="text"
                name="fullName"
                value={formData.fullName}
                onChange={handleChange}
                className="input-elegant w-full pl-12"
                placeholder="Juan Pérez"
                required
              />
            </div>
          </div>

          {/* Email */}
          <div>
            <label className="block text-sm font-semibold text-[#2C2C2A] mb-2">
              Correo Electrónico
            </label>
            <div className="relative">
              <Mail className="absolute left-4 top-1/2 -translate-y-1/2 text-[#8A8A88]" size={20} />
              <input
                type="email"
                name="email"
                value={formData.email}
                onChange={handleChange}
                className="input-elegant w-full pl-12"
                placeholder="usuario@ejemplo.com"
                required
              />
            </div>
          </div>

          {/* Contraseña */}
          <div>
            <label className="block text-sm font-semibold text-[#2C2C2A] mb-2">
              Contraseña
            </label>
            <div className="relative">
              <Lock className="absolute left-4 top-1/2 -translate-y-1/2 text-[#8A8A88]" size={20} />
              <input
                type="password"
                name="password"
                value={formData.password}
                onChange={handleChange}
                className="input-elegant w-full pl-12"
                placeholder="••••••••"
                required
                minLength={6}
              />
            </div>
            <p className="text-xs text-[#8A8A88] mt-1">Mínimo 6 caracteres</p>
          </div>

          {/* Confirmar Contraseña */}
          <div>
            <label className="block text-sm font-semibold text-[#2C2C2A] mb-2">
              Confirmar Contraseña
            </label>
            <div className="relative">
              <Lock className="absolute left-4 top-1/2 -translate-y-1/2 text-[#8A8A88]" size={20} />
              <input
                type="password"
                name="confirmPassword"
                value={formData.confirmPassword}
                onChange={handleChange}
                className="input-elegant w-full pl-12"
                placeholder="••••••••"
                required
              />
            </div>
          </div>

          {/* Submit Button */}
          <button
            type="submit"
            disabled={loading}
            className="btn-elegant w-full flex items-center justify-center gap-2"
          >
            {loading ? (
              <>
                <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                Registrando...
              </>
            ) : (
              <>
                <UserPlus size={20} />
                Crear Cuenta
              </>
            )}
          </button>
        </form>

        {/* Back to Login */}
        <div className="mt-6 text-center">
          <button
            onClick={onBackToLogin}
            className="text-[#5A5A58] hover:text-[#2C2C2A] font-semibold text-sm flex items-center justify-center gap-2 mx-auto transition-colors"
          >
            <ArrowLeft size={16} />
            Volver al Login
          </button>
        </div>

        {/* Info */}
        <div className="mt-6 p-4 bg-[#F0EFEC] rounded-lg">
          <p className="text-xs text-[#8A8A88] text-center">
            Al registrarte, recibirás un email de confirmación. 
            Por favor verifica tu correo para activar tu cuenta.
          </p>
        </div>
      </div>
    </div>
  );
};

export default RegisterPage;
