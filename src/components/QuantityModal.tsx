import React, { useState, useRef, useEffect } from 'react';
import { X, Plus, Minus, Check } from 'lucide-react';

interface QuantityModalProps {
  product: {
    id: number;
    name: string;
    price: number;
    unit: string;
    image: string;
  };
  onConfirm: (quantity: number) => void;
  onClose: () => void;
}

const QuantityModal: React.FC<QuantityModalProps> = ({ product, onConfirm, onClose }) => {
  const [quantity, setQuantity] = useState(1.0);
  const inputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (inputRef.current) {
      inputRef.current.focus();
      inputRef.current.select();
    }
  }, []);

  const handleQuantityChange = (value: string) => {
    const numValue = parseFloat(value) || 0;
    if (numValue >= 0) {
      setQuantity(numValue);
    }
  };

  const handleIncrement = (amount: number = 0.5) => {
    setQuantity(prev => Math.max(0, prev + amount));
  };

  const handleDecrement = (amount: number = 0.5) => {
    setQuantity(prev => Math.max(0, prev - amount));
  };

  const handleConfirm = () => {
    if (quantity > 0) {
      onConfirm(quantity);
      onClose();
    }
  };

  const quickAmounts = [0.5, 1, 1.5, 2, 2.5, 3];

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center backdrop-blur-beige animate-fade-in">
      <div className="absolute inset-0 bg-[#4A4A48]/30" onClick={onClose}></div>
      <div className="card-elegant w-[500px] max-w-[90vw] shadow-strong animate-scale-in relative z-10">
        {/* Header */}
        <div className="px-6 py-4 border-b border-[#E5E4E1] bg-[#F0EFEC] flex items-center justify-between">
          <h3 className="text-lg font-bold text-[#2C2C2A]">Seleccionar Cantidad</h3>
          <button 
            onClick={onClose}
            className="p-1.5 hover:bg-[#E8E7E4] rounded-lg transition-colors"
          >
            <X size={20} className="text-[#4A4A48]" />
          </button>
        </div>

        {/* Body */}
        <div className="p-6 bg-[#F7F6F4]">
          {/* Product Info */}
          <div className="flex gap-4 mb-6">
            <div className="w-24 h-24 rounded-lg overflow-hidden shadow-medium bg-[#F0EFEC] flex-shrink-0">
              <img 
                src={product.image} 
                alt={product.name}
                className="w-full h-full object-cover"
                onError={(e) => {
                  (e.target as HTMLImageElement).src = 'https://via.placeholder.com/200x200?text=Producto';
                }}
              />
            </div>
            <div className="flex-1">
              <h4 className="text-xl font-bold text-[#2C2C2A] mb-1">{product.name}</h4>
              <p className="text-sm text-[#8A8A88] mb-2">Unidad: {product.unit}</p>
              <p className="text-2xl font-bold text-[#5A5A58]">S/. {product.price.toFixed(2)} / {product.unit}</p>
            </div>
          </div>

          {/* Quantity Input */}
          <div className="mb-6">
            <label className="block text-sm font-semibold text-[#4A4A48] mb-3">
              Cantidad ({product.unit})
            </label>
            <div className="flex items-center gap-3">
              <button
                onClick={() => handleDecrement(0.5)}
                className="card-elegant w-12 h-12 flex items-center justify-center hover-lift bg-[#F0EFEC]"
              >
                <Minus size={20} className="text-[#4A4A48]" />
              </button>
              <div className="flex-1 relative">
                <input
                  ref={inputRef}
                  type="number"
                  value={quantity}
                  onChange={(e) => handleQuantityChange(e.target.value)}
                  step="0.1"
                  min="0"
                  className="input-elegant w-full text-center text-3xl font-bold text-[#2C2C2A] py-4"
                />
              </div>
              <button
                onClick={() => handleIncrement(0.5)}
                className="card-elegant w-12 h-12 flex items-center justify-center hover-lift bg-[#F0EFEC]"
              >
                <Plus size={20} className="text-[#4A4A48]" />
              </button>
            </div>
          </div>

          {/* Quick Amount Buttons */}
          <div className="mb-6">
            <label className="block text-sm font-semibold text-[#4A4A48] mb-3">
              Cantidades Rápidas
            </label>
            <div className="grid grid-cols-6 gap-2">
              {quickAmounts.map(amount => (
                <button
                  key={amount}
                  onClick={() => setQuantity(amount)}
                  className={`card-elegant py-2 text-sm font-semibold transition-all hover-lift ${
                    quantity === amount 
                      ? 'bg-[#5A5A58] text-white shadow-medium' 
                      : 'text-[#4A4A48]'
                  }`}
                >
                  {amount}
                </button>
              ))}
            </div>
          </div>

          {/* Total Preview */}
          <div className="bg-[#F0EFEC] rounded-lg p-4 mb-6">
            <div className="flex justify-between items-center">
              <span className="text-sm font-semibold text-[#4A4A48]">Subtotal:</span>
              <span className="text-2xl font-bold text-[#2C2C2A]">
                S/. {(product.price * quantity).toFixed(2)}
              </span>
            </div>
            <div className="text-xs text-[#8A8A88] mt-1">
              {quantity.toFixed(3)} {product.unit} × S/. {product.price.toFixed(2)}
            </div>
          </div>

          {/* Actions */}
          <div className="flex gap-3">
            <button
              onClick={onClose}
              className="flex-1 card-elegant py-3 text-[#4A4A48] font-semibold hover-lift"
            >
              Cancelar
            </button>
            <button
              onClick={handleConfirm}
              disabled={quantity <= 0}
              className="flex-[2] btn-elegant py-3 text-white font-bold hover-lift disabled:bg-[#D3D1CB] disabled:cursor-not-allowed flex items-center justify-center gap-2"
            >
              <Check size={20} />
              Agregar al Carrito
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default QuantityModal;

