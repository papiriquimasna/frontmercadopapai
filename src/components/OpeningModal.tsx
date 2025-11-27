import React, { useState, useRef, useEffect } from 'react';
import { X, Banknote } from 'lucide-react';
import { cajaAPI } from '../lib/api';

interface OpeningModalProps {
  onOpenRegister: () => void;
  onDiscard: () => void;
}

const OpeningModal: React.FC<OpeningModalProps> = ({ onOpenRegister, onDiscard }) => {
  const [amount, setAmount] = useState('100.00');
  const [note, setNote] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const inputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (inputRef.current) {
      inputRef.current.select();
    }
  }, []);

  const handleSubmit = async () => {
    try {
      setLoading(true);
      setError('');
      
      const numAmount = parseFloat(amount.replace(',', '.'));
      
      if (isNaN(numAmount) || numAmount < 0) {
        setError('Monto inválido');
        return;
      }
      
      await cajaAPI.abrirCaja(numAmount, note);
      onOpenRegister();
    } catch (err: any) {
      setError(err.message || 'Error al abrir caja');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="w-[600px] card-elegant overflow-hidden animate-scale-in shadow-strong">
      {/* Header */}
      <div className="px-6 py-5 border-b border-beige-soft bg-[#E8DFD0]">
        <h2 className="text-lg font-bold text-[#3A3429]">Control de apertura</h2>
      </div>

      {/* Body */}
      <div className="p-6 space-y-6 bg-[#FAF8F3]">
        
        {/* Error Message */}
        {error && (
          <div className="bg-red-50 border-2 border-red-200 text-red-700 px-4 py-3 rounded-lg animate-fade-in">
            <p className="text-sm font-semibold">{error}</p>
          </div>
        )}
        
        {/* Amount Field */}
        <div className="space-y-2 animate-fade-in">
          <label className="block text-sm font-medium text-[#6B5B4F]">
            Caja de apertura
          </label>
          <div className="flex gap-2">
            <div className="relative flex-1">
              <input
                ref={inputRef}
                type="text"
                value={amount}
                onChange={(e) => setAmount(e.target.value)}
                className="input-elegant w-full pl-3 pr-10 py-2 font-bold selection:bg-[#8B7355] selection:text-white"
              />
              {/* Clear 'X' button inside input */}
              <button 
                onClick={() => {
                    setAmount('');
                    inputRef.current?.focus();
                }}
                className="absolute right-2 top-1/2 -translate-y-1/2 text-[#8A8275] hover:text-[#6B5B4F] transition-colors hover-scale"
              >
                <X size={16} strokeWidth={3} />
              </button>
            </div>
            
            {/* Cash Icon Button */}
            <button className="card-elegant px-3 py-2 text-[#6B5B4F] hover-lift">
              <Banknote size={20} />
            </button>
          </div>
        </div>

        {/* Note Field */}
        <div className="space-y-2 animate-fade-in" style={{ animationDelay: '0.1s' }}>
          <label className="block text-sm font-medium text-[#6B5B4F]">
            Nota de apertura
          </label>
          <textarea
            value={note}
            onChange={(e) => setNote(e.target.value)}
            placeholder="Añadir una nota de apertura..."
            className="input-elegant w-full h-32 p-3 resize-none text-sm placeholder-[#8A8275]"
          />
        </div>
      </div>

      {/* Footer Actions */}
      <div className="px-6 py-4 glass-effect flex items-center gap-3 border-t border-beige-soft">
        <button
          onClick={handleSubmit}
          disabled={loading}
          className="btn-elegant px-6 py-2.5 text-white font-semibold text-sm disabled:opacity-50"
        >
          {loading ? 'Abriendo...' : 'Abrir caja registradora'}
        </button>
        <button
          onClick={onDiscard}
          disabled={loading}
          className="card-elegant px-6 py-2.5 text-[#5A5247] font-semibold hover-lift text-sm disabled:opacity-50"
        >
          Descartar
        </button>
      </div>
    </div>
  );
};

export default OpeningModal;