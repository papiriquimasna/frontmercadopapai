
import React, { useState, useEffect, useRef } from 'react';
import { 
  Search, 
  PlusCircle, 
  Barcode, 
  AlignJustify,
  Home,
  ShoppingCart,
  Delete,
  User,
  Banknote,
  CreditCard,
  Smartphone,
  ArrowLeft,
  CheckCircle,
  X,
  Printer,
  Send,
  Check,
  Settings,
  Upload,
  Image as ImageIcon,
  Edit,
  Trash2,
  Plus,
  Minus,
  LogOut
} from 'lucide-react';
import QuantityModal from './QuantityModal';
import OpeningModal from './OpeningModal';
import { productsAPI, categoriesAPI, salesAPI, cajaAPI, authAPI } from '../lib/api';

interface DashboardLayoutProps {
  isBlurred?: boolean;
  onLogout?: () => void;
}

// --- Mock Data Defaults ---

const CATEGORIES = [
  { id: 'all', name: 'Todo', icon: <Home size={16} />, color: 'bg-[#F0EFEC] text-[#4A4A48]' },
  { id: 'frutas', name: 'Frutas', color: 'bg-[#F5F4F2] text-[#5A5A58]' }, 
  { id: 'verduras', name: 'Verduras', color: 'bg-[#F0EFEC] text-[#4A4A48]' }, 
  { id: 'tuberculos', name: 'Tubérculos', color: 'bg-[#F5F4F2] text-[#5A5A58]' },
  { id: 'frutales', name: 'Frutales', color: 'bg-[#F5F4F2] text-[#5A5A58]' },
  { id: 'hortalizas', name: 'Hortalizas', color: 'bg-[#F0EFEC] text-[#4A4A48]' },
  { id: 'bulbos', name: 'Bulbos', color: 'bg-[#F5F4F2] text-[#5A5A58]' },
  { id: 'legumbres', name: 'Legumbres', color: 'bg-[#F5F4F2] text-[#5A5A58]' },
  { id: 'citricos', name: 'Cítricos', color: 'bg-[#F5F4F2] text-[#5A5A58]' },
  { id: 'tropicales', name: 'Tropicales', color: 'bg-[#F5F4F2] text-[#5A5A58]' },
  { id: 'hierbas', name: 'Hierbas', color: 'bg-[#F0EFEC] text-[#4A4A48]' },
];

const DEFAULT_PRODUCTS = [
  { id: 1, name: 'Manzana Roja', price: 5.20, unit: 'kg', category: 'frutas', image: 'https://images.unsplash.com/photo-1560806887-1e4cd0b27c42?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 2, name: 'Plátano Seda', price: 2.50, unit: 'kg', category: 'tropicales', image: 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 3, name: 'Papa Amarilla', price: 3.80, unit: 'kg', category: 'tuberculos', image: 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 4, name: 'Zanahoria', price: 1.90, unit: 'kg', category: 'verduras', image: 'https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 5, name: 'Cebolla Roja', price: 2.20, unit: 'kg', category: 'bulbos', image: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 6, name: 'Tomate', price: 3.50, unit: 'kg', category: 'verduras', image: 'https://images.unsplash.com/photo-1546097491-8c1ad5c82fdd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 7, name: 'Naranja Jugo', price: 3.00, unit: 'kg', category: 'citricos', image: 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 8, name: 'Piña Golden', price: 4.50, unit: 'un', category: 'tropicales', image: 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 9, name: 'Perejil', price: 1.00, unit: 'un', category: 'hierbas', image: 'https://images.unsplash.com/photo-1622973536968-3ead9e780960?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 10, name: 'Lechuga', price: 2.00, unit: 'un', category: 'hortalizas', image: 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 11, name: 'Camote Morado', price: 2.80, unit: 'kg', category: 'tuberculos', image: 'https://images.unsplash.com/photo-1596097635121-14b63b8a66cf?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 12, name: 'Fresa', price: 8.00, unit: 'kg', category: 'frutales', image: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 13, name: 'Mandarina', price: 3.50, unit: 'kg', category: 'citricos', image: 'https://images.unsplash.com/photo-1611105637889-281587d2c9b9?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 14, name: 'Brócoli', price: 4.20, unit: 'un', category: 'verduras', image: 'https://images.unsplash.com/photo-1459411621453-7b03977f4bfc?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 15, name: 'Ajo', price: 15.00, unit: 'kg', category: 'bulbos', image: 'https://images.unsplash.com/photo-1588855933979-25d2997538eb?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 16, name: 'Pimiento', price: 4.80, unit: 'kg', category: 'verduras', image: 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 17, name: 'Limón', price: 4.50, unit: 'kg', category: 'citricos', image: 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 18, name: 'Palta Fuerte', price: 9.50, unit: 'kg', category: 'tropicales', image: 'https://images.unsplash.com/photo-1596151782685-2214e70d280a?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 19, name: 'Espinaca', price: 2.50, unit: 'atado', category: 'hortalizas', image: 'https://images.unsplash.com/photo-1576045057995-568f588f82fb?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 20, name: 'Apio', price: 3.00, unit: 'atado', category: 'hortalizas', image: 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 21, name: 'Uva Verde', price: 6.50, unit: 'kg', category: 'frutales', image: 'https://images.unsplash.com/photo-1537640538966-79f369143a8f?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 22, name: 'Mango', price: 4.80, unit: 'kg', category: 'tropicales', image: 'https://images.unsplash.com/photo-1605027990121-c73661a6f80a?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 23, name: 'Cebolla Blanca', price: 2.00, unit: 'kg', category: 'bulbos', image: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 24, name: 'Pepino', price: 2.80, unit: 'kg', category: 'verduras', image: 'https://images.unsplash.com/photo-1604977043462-20b5c4b1b3e0?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 25, name: 'Kiwi', price: 7.50, unit: 'kg', category: 'frutales', image: 'https://images.unsplash.com/photo-1584270354949-c26b0d5b4a0c?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
];

interface Product {
  id: number;
  name: string;
  price: number;
  unit: string;
  category: string;
  image: string;
}

interface CartItem {
  product: Product;
  qty: number;
}

type ViewState = 'pos' | 'payment' | 'receipt' | 'backend';

const DashboardLayout: React.FC<DashboardLayoutProps> = ({ isBlurred = false, onLogout }) => {
  // Load products from Supabase
  const [products, setProducts] = useState<Product[]>([]);
  const [categories, setCategories] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [currentUser, setCurrentUser] = useState<any>(null);

  const [cart, setCart] = useState<CartItem[]>([]);
  const [activeCategory, setActiveCategory] = useState('all');
  const [view, setView] = useState<ViewState>('pos');
  const [paymentMethod, setPaymentMethod] = useState('efectivo');
  const [tenderAmount, setTenderAmount] = useState('');
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null);
  const [showQuantityModal, setShowQuantityModal] = useState(false);
  const [hasCashSession, setHasCashSession] = useState(false);
  const [showOpeningModal, setShowOpeningModal] = useState(false);
  const [showPedidos, setShowPedidos] = useState(false);
  const [showUserProfile, setShowUserProfile] = useState(false);
  const [showSideMenu, setShowSideMenu] = useState(false);
  const [orderNumber, setOrderNumber] = useState(1001);
  const [ventasRecientes, setVentasRecientes] = useState<any[]>([]);
  const [totalVendidoHoy, setTotalVendidoHoy] = useState(0);
  const [numeroVentasHoy, setNumeroVentasHoy] = useState(0);
  
  // Modales de pago
  const [showYapeModal, setShowYapeModal] = useState(false);
  const [showPlinModal, setShowPlinModal] = useState(false);
  const [showTarjetaModal, setShowTarjetaModal] = useState(false);
  const [codigoOperacion, setCodigoOperacion] = useState('');
  const [numeroTarjeta, setNumeroTarjeta] = useState('');
  
  // Helper para verificar si es admin
  const isAdmin = currentUser?.role === 'admin';
  const isCajero = currentUser?.role === 'cajero';
  
  // Cargar ventas recientes y estadísticas del día
  const loadVentasRecientes = async () => {
    try {
      const ventas = await salesAPI.getMisVentas();
      setVentasRecientes(ventas.slice(0, 10)); // Últimas 10 ventas
      
      // Calcular ventas del día actual
      const hoy = new Date().toDateString();
      const ventasHoy = ventas.filter((v: any) => {
        const fechaVenta = new Date(v.created_at).toDateString();
        return fechaVenta === hoy;
      });
      
      const totalHoy = ventasHoy.reduce((sum: number, v: any) => sum + Number(v.total), 0);
      setTotalVendidoHoy(totalHoy);
      setNumeroVentasHoy(ventasHoy.length);
    } catch (error) {
      console.error('Error al cargar ventas:', error);
    }
  };

  // Load data from Supabase on mount
  useEffect(() => {
    loadInitialData();
  }, []);

  const loadInitialData = async () => {
    try {
      setLoading(true);
      
      // Get current user
      const user = authAPI.getCurrentUser();
      setCurrentUser(user);
      
      if (!user) {
        alert('Sesión expirada. Por favor inicia sesión nuevamente.');
        if (onLogout) onLogout();
        return;
      }
      
      // Load products
      const productsData = await productsAPI.getAll();
      setProducts(productsData.map((p: any) => ({
        id: p.id,
        name: p.name,
        price: Number(p.price),
        unit: p.unit,
        category: p.category?.name?.toLowerCase() || '',
        image: p.image_url || ''
      })));
      
      // Load categories
      const categoriesData = await categoriesAPI.getAll();
      setCategories(categoriesData);
      
      // Check cash session
      const { has_open_session } = await cajaAPI.validarApertura();
      setHasCashSession(has_open_session);
      
      // No mostrar modal de apertura automáticamente
      // if (!has_open_session) {
      //   setShowOpeningModal(true);
      // }
      
      // Cargar estadísticas del día
      await loadVentasRecientes();
    } catch (error: any) {
      console.error('Error loading data:', error);
      alert('Error al cargar datos: ' + (error.message || 'Error desconocido'));
    } finally {
      setLoading(false);
    }
  };

  const [searchQuery, setSearchQuery] = useState('');

  const filteredProducts = (activeCategory === 'all' 
    ? products 
    : products.filter(p => p.category === activeCategory)
  ).filter(p => 
    searchQuery === '' || 
    p.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
    p.category.toLowerCase().includes(searchQuery.toLowerCase())
  );

  const handleProductClick = (product: Product) => {
    setSelectedProduct(product);
    setShowQuantityModal(true);
  };

  const addToCart = (product: Product, quantity: number) => {
    setCart(prev => {
      const existing = prev.find(item => item.product.id === product.id);

      if (existing) {
        return prev.map(item => 
          item.product.id === product.id 
          ? { ...item, qty: item.qty + quantity } 
          : item
        );
      }
      return [...prev, { product, qty: quantity }];
    });
  };

  const handleQuantityConfirm = (quantity: number) => {
    if (selectedProduct) {
      addToCart(selectedProduct, quantity);
      setSelectedProduct(null);
    }
  };

  const removeFromCart = (productId: number) => {
    setCart(prev => prev.filter(item => item.product.id !== productId));
  };

  const updateCartQuantity = (productId: number, newQuantity: number) => {
    if (newQuantity <= 0) {
      removeFromCart(productId);
      return;
    }
    setCart(prev => prev.map(item => 
      item.product.id === productId 
        ? { ...item, qty: newQuantity }
        : item
    ));
  };

  const cartTotal = cart.reduce((sum, item) => sum + (item.product.price * item.qty), 0);

  const handleTenderInput = (val: string) => {
      if (val === 'backspace') {
          setTenderAmount(prev => prev.slice(0, -1));
      } else {
          setTenderAmount(prev => prev + val);
      }
  };
  
  const handleQuickCash = (amount: number) => {
      const current = parseFloat(tenderAmount) || 0;
      setTenderAmount((current + amount).toString());
  };

  const handleValidateSale = async () => {
    try {
      setLoading(true);
      
      // Prepare items for sale
      const items = cart.map(item => ({
        product_id: item.product.id,
        quantity: item.qty,
        unit_price: item.product.price,
        subtotal: item.product.price * item.qty
      }));
      
      const totalVenta = cartTotal;
      
      // Register sale in Supabase
      await salesAPI.registrarVenta({
        payment_method: paymentMethod,
        tender_amount: tenderAmount ? parseFloat(tenderAmount) : undefined,
        items
      });
      
      // Actualizar estadísticas del día
      setTotalVendidoHoy(prev => prev + totalVenta);
      setNumeroVentasHoy(prev => prev + 1);
      
      setView('receipt');
      
      // Auto close receipt after 3 seconds
      setTimeout(() => {
        handleNewOrder();
      }, 3000);
    } catch (error: any) {
      console.error('Error registering sale:', error);
      alert(error.message || 'Error al registrar la venta');
    } finally {
      setLoading(false);
    }
  };

  const handleNewOrder = () => {
      setCart([]);
      setTenderAmount('');
      setView('pos');
      setOrderNumber(prev => prev + 1);
  };

  // Backend Image Upload Handler
  const handleImageUpload = (productId: number, event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    if (file) {
      const reader = new FileReader();
      reader.onloadend = () => {
        const base64String = reader.result as string;
        setProducts(prev => prev.map(p => 
          p.id === productId ? { ...p, image: base64String } : p
        ));
      };
      reader.readAsDataURL(file);
    }
  };

  // Calculate Change / Remaining
  const tenderedValue = parseFloat(tenderAmount) || 0;
  const difference = cartTotal - tenderedValue;
  const isChange = difference < 0;
  const changeAmount = Math.abs(difference);

  return (
    <div className={`flex flex-col h-screen bg-gradient-beige text-[#2C2C2A] transition-all duration-500 ${isBlurred ? 'blur-[2px]' : ''}`}>
      
      {/* Header */}
      <header className="h-16 glass-effect border-b border-[#E5E4E1] flex shrink-0 shadow-medium z-20 relative animate-slide-in-right">
        
        {/* Header Left (Matches Cart Width 450px) */}
        <div className="w-[450px] border-r border-[#E5E4E1] flex items-center justify-between px-4 shrink-0">
          <div className="flex items-center space-x-3">
            <button 
              onClick={() => setView('pos')}
              className={`px-4 py-2 font-semibold text-sm rounded-lg transition-all hover-lift ${view === 'pos' ? 'bg-[#5A5A58] text-white shadow-medium' : 'bg-[#F0EFEC] hover:bg-[#E8E7E4] text-[#4A4A48]'}`}
            >
              Registrar
            </button>
            <button 
              onClick={async () => {
                if (!showPedidos) {
                  setLoading(true);
                  await loadVentasRecientes();
                  setLoading(false);
                }
                setShowPedidos(!showPedidos);
              }}
              className={`px-4 py-2 font-semibold text-sm rounded-lg transition-all hover-lift ${showPedidos ? 'bg-[#5A5A58] text-white shadow-medium' : 'text-[#4A4A48] hover:bg-[#F0EFEC]'}`}
            >
              {isAdmin ? 'Ventas' : 'Pedidos'}
            </button>
            <button 
              onClick={() => {
                // Agregar producto rápido al carrito
                if (filteredProducts.length > 0) {
                  const randomProduct = filteredProducts[Math.floor(Math.random() * filteredProducts.length)];
                  const randomQty = [0.5, 1, 1.5, 2, 2.5, 3][Math.floor(Math.random() * 6)];
                  addToCart(randomProduct, randomQty);
                  // Mostrar notificación
                  const notification = document.createElement('div');
                  notification.className = 'fixed top-20 right-6 bg-green-500 text-white px-6 py-3 rounded-lg shadow-lg z-50 animate-fade-in';
                  notification.textContent = `✓ ${randomProduct.name} agregado (${randomQty} ${randomProduct.unit})`;
                  document.body.appendChild(notification);
                  setTimeout(() => notification.remove(), 2000);
                }
              }}
              className="p-2 text-[#8A8A88] hover:bg-[#F0EFEC] rounded-lg transition-all hover-scale"
              title="Agregar producto aleatorio al carrito"
            >
              <PlusCircle size={18} />
            </button>
          </div>
          <button 
            onClick={() => setOrderNumber(prev => prev + 1)}
            className="px-3 py-1.5 bg-[#F0EFEC] text-[#4A4A48] text-sm font-bold rounded-lg border border-[#E5E4E1] shadow-soft hover:bg-[#E8E7E4] transition-all hover-scale"
            title="Click para nueva orden"
          >
            #{orderNumber}
          </button>
        </div>

        {/* Header Right (Main Workspace) */}
        <div className="flex-1 flex items-center px-6 gap-6">
            {/* Conditional header content based on view */}
            {view === 'pos' && (
                <>
                  {/* DIGITAL SCALE DISPLAY */}
                  <div className="flex h-14 border-4 border-[#E5E4E1] rounded-lg overflow-hidden shadow-medium animate-fade-in">
                      {/* Digital Number Display */}
                      <div className="bg-[#F0EFEC] w-56 flex items-center justify-end px-4 shadow-inner relative overflow-hidden">
                          <div className="absolute inset-0 opacity-10 pointer-events-none" style={{backgroundImage: 'linear-gradient(#4A4A48 1px, transparent 1px), linear-gradient(90deg, #4A4A48 1px, transparent 1px)', backgroundSize: '4px 4px'}}></div>
                          <span className="font-digital text-[#4A4A48] text-6xl leading-none tracking-widest translate-y-1">
                              1.500
                          </span>
                      </div>
                      {/* Unit Box */}
                      <div className="bg-[#5A5A58] w-16 flex items-center justify-center border-l border-[#E5E4E1] shadow-soft">
                          <span className="text-white font-semibold text-xl">kg</span>
                      </div>
                  </div>

                  <div className="flex-1 max-w-lg ml-auto animate-slide-in-left">
                    <div className="relative group">
                      <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-[#8A8A88] group-focus-within:text-[#5A5A58] transition-colors duration-300" size={18} />
                      <input 
                        type="text" 
                        placeholder="Buscar productos por nombre..." 
                        className="input-elegant w-full pl-12 pr-4 py-2.5 text-base"
                        value={searchQuery}
                        onChange={(e) => setSearchQuery(e.target.value)}
                      />
                      {filteredProducts.length > 0 && (
                        <div className="absolute right-4 top-1/2 -translate-y-1/2 text-xs text-[#8A8A88] font-medium">
                          {filteredProducts.length} productos
                        </div>
                      )}
                    </div>
                  </div>
                </>
            )}
            
            {view === 'payment' && (
                <div className="flex-1 flex justify-center animate-fade-in">
                   <h1 className="text-xl font-bold text-[#4A4A48]">PAGOS</h1>
                </div>
            )}

            {view === 'receipt' && (
                <div className="flex-1 flex justify-center animate-fade-in">
                   <h1 className="text-xl font-bold text-[#4A4A48]">RECIBO</h1>
                </div>
            )}

            {view === 'backend' && (
                <div className="flex-1 flex justify-center animate-fade-in">
                   <h1 className="text-xl font-bold text-[#4A4A48]">GESTIÓN DE INVENTARIO (Temporal)</h1>
                </div>
            )}

          <div className="flex items-center space-x-4 text-[#8A8A88] ml-auto">
            <div className="flex items-center gap-2 pr-4 border-r border-[#E5E4E1] animate-fade-in">
               <div className={`w-2.5 h-2.5 rounded-full ${loading ? 'bg-yellow-500 animate-pulse' : hasCashSession ? 'bg-green-500 animate-pulse-soft' : 'bg-red-500'}`}></div>
               <span className="text-sm font-semibold text-[#4A4A48]">
                 {loading ? 'Sincronizando...' : hasCashSession ? 'Caja Abierta' : 'Caja Cerrada'}
               </span>
               {!loading && (
                 <span className="text-xs text-[#8A8A88]">
                   • {products.length} productos
                 </span>
               )}
            </div>
            
            <button 
              onClick={async () => {
                if (!showUserProfile) {
                  setLoading(true);
                  await loadVentasRecientes();
                  setLoading(false);
                }
                setShowUserProfile(!showUserProfile);
              }}
              className="w-9 h-9 bg-[#5A5A58] text-white rounded-lg flex items-center justify-center font-bold text-sm cursor-pointer hover:opacity-90 shadow-soft hover-lift transition-all"
              title="Perfil de usuario"
            >
              {currentUser?.full_name?.charAt(0).toUpperCase() || currentUser?.email?.charAt(0).toUpperCase() || 'U'}
            </button>
            
            {/* Botón de Cerrar Sesión */}
            {onLogout && (
              <button 
                onClick={onLogout}
                className="logout-button group relative px-4 py-2.5 rounded-lg transition-all hover-lift overflow-hidden"
                title="Cerrar Sesión"
              >
                <div className="logout-button-bg"></div>
                <div className="relative flex items-center gap-2 z-10">
                  <LogOut size={18} className="transition-transform group-hover:translate-x-0.5" />
                  <span className="font-semibold text-sm">Salir</span>
                </div>
              </button>
            )}
            
            <button 
              onClick={() => setShowSideMenu(!showSideMenu)}
              className={`p-2.5 rounded-lg transition-all hover-lift ${showSideMenu ? 'bg-[#5A5A58] text-white shadow-medium' : 'hover:bg-[#F0EFEC] hover:text-[#4A4A48]'}`}
              title="Menú lateral"
            >
              <AlignJustify size={20} />
            </button>
          </div>
        </div>

      </header>

      {/* CONTENT AREA */}
      <div className="flex flex-1 overflow-hidden relative">
        
        {/* VIEW: POS (Standard) */}
        {view === 'pos' && (
            <>
                {/* LEFT PANEL: Cart / Numpad */}
                <div className="w-[450px] glass-effect border-r border-[#E5E4E1] flex flex-col relative shadow-strong z-10 shrink-0 animate-slide-in-right">
                
                {/* Cart Header */}
                <div className="px-6 py-5 border-b-2 border-[#E5E4E1] bg-gradient-to-r from-[#F0EFEC] to-[#E8E7E4] shadow-soft">
                  <div className="flex items-center justify-between">
                    <div>
                      <h3 className="text-lg font-bold text-[#2C2C2A] flex items-center gap-2">
                        <ShoppingCart size={22} />
                        Carrito de Compras
                      </h3>
                      {cart.length > 0 && (
                        <p className="text-sm text-[#4A4A48] mt-1">
                          {cart.length} {cart.length === 1 ? 'producto' : 'productos'} • {cart.reduce((sum, item) => sum + item.qty, 0).toFixed(2)} unidades
                        </p>
                      )}
                    </div>
                    {cart.length > 0 && (
                      <button
                        onClick={() => setCart([])}
                        className="px-3 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-50 rounded-lg transition-colors flex items-center gap-1"
                        title="Vaciar carrito"
                      >
                        <Trash2 size={14} />
                        Vaciar
                      </button>
                    )}
                  </div>
                </div>

                {/* Cart Items List */}
                <div className="flex-1 overflow-y-auto px-2">
                    {cart.length === 0 ? (
                    <div className="h-full flex flex-col items-center justify-center text-[#8A8A88] space-y-6 px-8 animate-fade-in">
                        <div className="w-24 h-24 rounded-full bg-[#F0EFEC] flex items-center justify-center animate-float">
                          <ShoppingCart size={48} strokeWidth={1.5} className="text-[#5A5A58]" />
                        </div>
                        <div className="text-center space-y-2">
                          <p className="font-semibold text-[#4A4A48] text-xl">La cesta está vacía</p>
                          <p className="text-sm text-[#8A8A88] max-w-[240px]">Seleccione productos de la derecha para comenzar una venta</p>
                        </div>
                    </div>
                    ) : (
                    <div className="flex flex-col">
                        <div className="bg-[#F0EFEC] px-6 py-4 text-xs font-bold text-[#4A4A48] border-b-2 border-[#E5E4E1] flex sticky top-0 z-10 shadow-soft">
                            <span className="w-32">Producto</span>
                            <span className="w-20 text-center">Precio U.</span>
                            <span className="w-28 text-center">Cantidad</span>
                            <span className="flex-1 text-right">Total</span>
                            <span className="w-8"></span>
                        </div>
                        {cart.map((item, idx) => (
                        <div key={idx} className={`px-6 py-5 border-b border-[#E5E4E1] hover:bg-[#F5F4F2] group flex items-center gap-3 transition-all hover-lift animate-fade-in my-1 rounded-lg mx-1 ${idx === cart.length - 1 ? 'bg-[#F5F4F2]/50' : ''}`}>
                            <div className="w-32">
                            <p className="text-sm font-bold text-[#2C2C2A] leading-tight">{item.product.name}</p>
                            <p className="text-xs text-[#8A8A88] mt-0.5">{item.product.unit}</p>
                            </div>
                            <div className="w-20 text-center text-sm font-semibold text-[#4A4A48]">
                                S/. {item.product.price.toFixed(2)}
                            </div>
                            <div className="w-24 flex items-center gap-1">
                              <button
                                onClick={() => updateCartQuantity(item.product.id, item.qty - 0.5)}
                                className="w-7 h-7 flex items-center justify-center rounded-md bg-[#F0EFEC] hover:bg-[#E8E7E4] text-[#4A4A48] transition-all hover-scale"
                              >
                                <Minus size={14} />
                              </button>
                              <span className="flex-1 text-center font-bold text-[#4A4A48] text-sm">
                                {item.qty.toFixed(3)}
                              </span>
                              <button
                                onClick={() => updateCartQuantity(item.product.id, item.qty + 0.5)}
                                className="w-7 h-7 flex items-center justify-center rounded-md bg-[#F0EFEC] hover:bg-[#E8E7E4] text-[#4A4A48] transition-all hover-scale"
                              >
                                <Plus size={14} />
                              </button>
                            </div>
                            <div className="flex-1 text-right font-bold text-[#2C2C2A] text-base">
                            S/. {(item.product.price * item.qty).toFixed(2)}
                            </div>
                            <button
                              onClick={() => removeFromCart(item.product.id)}
                              className="p-1.5 hover:bg-red-100 rounded-md transition-colors text-red-500 hover:text-red-700"
                              title="Eliminar"
                            >
                              <Trash2 size={16} />
                            </button>
                        </div>
                        ))}
                    </div>
                    )}
                </div>

                {/* Totals Section */}
                <div className="border-t-2 border-[#E5E4E1] px-6 py-6 bg-gradient-to-br from-[#F0EFEC] to-[#E8E7E4] shadow-medium">
                    <div className="flex justify-between items-center animate-fade-in">
                    <span className="text-[#2C2C2A] text-xl font-bold">Total</span>
                    <span className="text-[#4A4A48] text-4xl font-bold animate-pulse-soft">S/. {cartTotal.toFixed(2)}</span>
                    </div>
                    {cart.length > 0 && (
                      <p className="text-sm text-[#8A8A88] mt-2 text-right">
                        {cart.reduce((sum, item) => sum + item.qty, 0).toFixed(3)} unidades totales
                      </p>
                    )}
                </div>

                {/* Keypad / Action Area */}
                <div className="border-t-2 border-[#E5E4E1] bg-[#F7F6F4] p-5">
                    {/* 4x4 Grid */}
                    <div className="grid grid-cols-4 gap-3 mb-4">
                        {/* Row 1 */}
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 1);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 1 unidad al último producto"
                        >1</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 2);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 2 unidades al último producto"
                        >2</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 3);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 3 unidades al último producto"
                        >3</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              const newQty = prompt('Ingrese cantidad:', lastItem.qty.toString());
                              if (newQty) {
                                updateCartQuantity(lastItem.product.id, parseFloat(newQty));
                              }
                            }
                          }}
                          className="card-elegant h-14 bg-[#E8E7E4] hover-lift text-base font-bold text-[#4A4A48] shadow-soft"
                          title="Cambiar cantidad del último producto"
                        >Ctd.</button>
                        
                        {/* Row 2 */}
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 4);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 4 unidades"
                        >4</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 5);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 5 unidades"
                        >5</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 6);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 6 unidades"
                        >6</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              const discount = prompt('Ingrese descuento (%):', '10');
                              if (discount) {
                                const discountPercent = parseFloat(discount) / 100;
                                const newPrice = lastItem.product.price * (1 - discountPercent);
                                alert(`Precio con descuento: S/. ${newPrice.toFixed(2)}`);
                              }
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-base font-semibold text-[#4A4A48]"
                          title="Aplicar descuento porcentual"
                        >%</button>
                        
                        {/* Row 3 */}
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 7);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 7 unidades"
                        >7</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 8);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 8 unidades"
                        >8</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 9);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 9 unidades"
                        >9</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              const newPrice = prompt('Ingrese nuevo precio:', lastItem.product.price.toString());
                              if (newPrice) {
                                alert(`Precio modificado a: S/. ${parseFloat(newPrice).toFixed(2)}`);
                              }
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-base font-semibold text-[#4A4A48]"
                          title="Modificar precio del producto"
                        >Precio</button>
                        
                        {/* Row 4 */}
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty * -1);
                            }
                          }}
                          className="card-elegant h-14 bg-[#F0EFEC] hover-lift text-base font-bold text-[#4A4A48] shadow-soft"
                          title="Cambiar signo (devolución)"
                        >+/-</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 10);
                            }
                          }}
                          className="card-elegant h-14 hover-lift text-2xl font-semibold text-[#4A4A48]"
                          title="Agregar 10 unidades"
                        >0</button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              updateCartQuantity(lastItem.product.id, lastItem.qty + 0.5);
                            }
                          }}
                          className="card-elegant h-14 bg-[#E8E7E4] hover-lift text-2xl font-bold text-[#4A4A48] shadow-soft"
                          title="Agregar 0.5 unidades"
                        > , </button>
                        <button 
                          onClick={() => {
                            if (cart.length > 0) {
                              const lastItem = cart[cart.length - 1];
                              removeFromCart(lastItem.product.id);
                            }
                          }}
                          className="card-elegant h-14 bg-[#D6D5D2] hover-lift flex items-center justify-center shadow-soft"
                          title="Eliminar último producto"
                        >
                        <Delete className="w-6 h-6 text-[#4A4A48]" />
                        </button>
                    </div>
                    
                    {/* Payment Button */}
                    <button 
                        onClick={() => setView('payment')}
                        disabled={cart.length === 0}
                        className="btn-elegant w-full h-16 text-white text-xl font-bold flex items-center justify-center disabled:bg-[#D3D1CB] disabled:cursor-not-allowed disabled:hover:transform-none shadow-medium"
                    >
                        <Banknote className="mr-2" size={22} />
                        Pago
                    </button>
                </div>
                </div>

                {/* RIGHT PANEL: Product Catalog */}
                <div className="flex-1 flex flex-col bg-[#F7F6F4] overflow-hidden animate-slide-in-left">
                    
                    {/* Category Breadcrumbs */}
                    <div className="px-10 py-6 glass-effect border-b-2 border-[#E5E4E1] shadow-soft overflow-x-auto">
                        <div className="flex space-x-3 min-w-max">
                            {CATEGORIES.map(cat => (
                                <button 
                                    key={cat.id}
                                    onClick={() => setActiveCategory(cat.id)}
                                    className={`px-5 py-2.5 rounded-lg shadow-soft text-sm font-bold transition-all hover-lift flex items-center gap-2 whitespace-nowrap ${activeCategory === cat.id ? 'ring-2 ring-[#5A5A58] shadow-medium scale-105' : ''} ${cat.color}`}
                                >
                                    {cat.icon && <span className="animate-float">{cat.icon}</span>}
                                    <span>{cat.name}</span>
                                </button>
                            ))}
                        </div>
                    </div>

                    {/* Product Grid */}
                    <div className="flex-1 overflow-y-auto p-10">
                        <div className="max-w-[1800px] mx-auto">
                            <div className="grid grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6 2xl:grid-cols-7 gap-6">
                                {filteredProducts.map((product, idx) => (
                                    <div 
                                        key={product.id}
                                        onClick={() => handleProductClick(product)}
                                        className="card-elegant cursor-pointer group relative flex flex-col h-[280px] animate-fade-in overflow-hidden"
                                        style={{ animationDelay: `${idx * 0.02}s` }}
                                    >
                                        {/* Image Container */}
                                        <div className="relative w-full h-[200px] bg-[#F0EFEC] overflow-hidden flex-shrink-0">
                                            <img 
                                                src={product.image} 
                                                alt={product.name}
                                                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
                                            onError={(e) => {
                                                const target = e.target as HTMLImageElement;
                                                // Intentar con una imagen alternativa genérica según la categoría
                                                const categoryImages: Record<string, string> = {
                                                    'frutas': 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'verduras': 'https://images.unsplash.com/photo-1542838132-92c53300491e?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'tuberculos': 'https://images.unsplash.com/photo-1518977822534-7049a61ee0c2?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'citricos': 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'tropicales': 'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'bulbos': 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'hortalizas': 'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'hierbas': 'https://images.unsplash.com/photo-1622973536968-3ead9e780960?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'frutales': 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                    'legumbres': 'https://images.unsplash.com/photo-1593113598332-cd288d649433?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                                                };
                                                const fallbackImage = categoryImages[product.category] || 'https://images.unsplash.com/photo-1542838132-92c53300491e?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80';
                                                if (target.src !== fallbackImage) {
                                                    target.src = fallbackImage;
                                                }
                                            }}
                                            />
                                            {/* Gradient Overlay */}
                                            <div className="absolute inset-0 bg-gradient-to-t from-black/10 via-transparent to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300"></div>
                                            
                                            {/* Price Tag */}
                                            <div className="absolute top-3 right-3 bg-[#5A5A58] text-white text-xs font-bold px-3 py-1.5 rounded-lg z-20 shadow-medium">
                                                S/. {product.price.toFixed(2)}
                                            </div>
                                            
                                            {/* Category Badge */}
                                            <div className="absolute top-3 left-3 bg-white/90 backdrop-blur-sm text-[#5A5A58] text-[10px] font-semibold px-2 py-1 rounded-md z-20 shadow-soft">
                                                {product.category}
                                            </div>
                                        </div>
                                        
                                        {/* Product Info */}
                                        <div className="flex-1 flex flex-col justify-between p-4 bg-white">
                                            <div>
                                                <h3 className="text-sm font-bold text-[#2C2C2A] leading-tight mb-1 line-clamp-2 min-h-[2.5rem]">
                                                    {product.name}
                                                </h3>
                                                <p className="text-xs text-[#8A8A88] mb-2">{product.unit}</p>
                                            </div>
                                            
                                            {/* Action Indicator */}
                                            <div className="flex items-center justify-between pt-2 border-t border-[#E5E4E1]">
                                                <span className="text-xs text-[#8A8A88] font-medium">Click para agregar</span>
                                                <div className="w-6 h-6 rounded-full bg-[#5A5A58] flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity duration-300">
                                                    <Plus size={14} className="text-white" />
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                ))}
                            </div>
                        </div>
                    </div>
                </div>
            </>
        )}

        {/* VIEW: PAYMENT SCREEN */}
        {view === 'payment' && (
            <div className="w-full h-full flex animate-fade-in">
                {/* Payment Methods Sidebar (Left) */}
                <div className="w-[320px] glass-effect border-r border-beige-soft flex flex-col p-4 space-y-3 animate-slide-in-right">
                    <h3 className="text-[#6B5B4F] text-sm font-bold uppercase mb-2">Métodos de Pago</h3>
                    
                    <button 
                        onClick={() => setPaymentMethod('efectivo')}
                        className={`card-elegant flex items-center p-4 transition-all hover-lift ${paymentMethod === 'efectivo' ? 'border-[#8B7355] bg-[#E8DFD0] text-[#6B5B4F] shadow-medium' : 'border-beige-soft hover:bg-[#F5F0E8] text-[#5A5247]'}`}
                    >
                        <Banknote className="mr-3" />
                        <span className="font-bold">Efectivo</span>
                    </button>

                    <button 
                        onClick={() => {
                          setPaymentMethod('yape');
                          setShowYapeModal(true);
                        }}
                        className={`card-elegant flex items-center p-4 transition-all hover-lift ${paymentMethod === 'yape' ? 'border-purple-500 bg-purple-50 text-purple-700 shadow-medium' : 'border-beige-soft hover:bg-[#F5F0E8] text-[#5A5247]'}`}
                    >
                        <div className="w-6 h-6 rounded-md bg-purple-600 flex items-center justify-center mr-3 text-white shadow-soft">
                            <Smartphone size={14} />
                        </div>
                        <span className="font-bold">Yape</span>
                    </button>

                    <button 
                        onClick={() => {
                          setPaymentMethod('plin');
                          setShowPlinModal(true);
                        }}
                        className={`card-elegant flex items-center p-4 transition-all hover-lift ${paymentMethod === 'plin' ? 'border-blue-500 bg-blue-50 text-blue-700 shadow-medium' : 'border-beige-soft hover:bg-[#F5F0E8] text-[#5A5247]'}`}
                    >
                         <div className="w-6 h-6 rounded-md bg-blue-600 flex items-center justify-center mr-3 text-white shadow-soft">
                            <Smartphone size={14} />
                        </div>
                        <span className="font-bold">Plin</span>
                    </button>

                    <button 
                        onClick={() => {
                          setPaymentMethod('tarjeta');
                          setShowTarjetaModal(true);
                        }}
                        className={`card-elegant flex items-center p-4 transition-all hover-lift ${paymentMethod === 'tarjeta' ? 'border-green-500 bg-green-50 text-green-700 shadow-medium' : 'border-beige-soft hover:bg-[#F5F0E8] text-[#5A5247]'}`}
                    >
                        <CreditCard className="mr-3" />
                        <span className="font-bold">Tarjeta</span>
                    </button>
                </div>

                {/* Payment Detail & Numpad (Right) */}
                <div className="flex-1 flex flex-col bg-gradient-beige animate-slide-in-left">
                    {/* Amount Display */}
                    <div className="flex-1 flex flex-col items-center pt-16 px-20">
                        {/* Big Total centered top */}
                        <div className="text-[64px] font-bold text-[#6B5B4F] tracking-tight leading-none mb-12 animate-pulse-soft">
                            S/ <span className="text-[#3A3429]">{cartTotal.toLocaleString('es-PE', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                        </div>
                        
                        {/* Payment Lines Container */}
                        <div className="w-full max-w-3xl space-y-4">
                            
                            {/* Render Effective Line if entered */}
                            {tenderedValue > 0 && (
                                <div className="flex items-center justify-between bg-[#E8DFD0] border border-[#8B7355] rounded-md px-6 py-4 animate-fade-in shadow-medium">
                                    <span className="text-xl font-medium text-[#5A5247]">Efectivo</span>
                                    <div className="flex items-center gap-4">
                                        <span className="text-2xl font-bold text-[#6B5B4F]">
                                            S/ {tenderedValue.toLocaleString('es-PE', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                                        </span>
                                        <button 
                                            onClick={() => setTenderAmount('')}
                                            className="text-[#8B7355] hover:text-[#6B5B4F] transition-colors hover-scale"
                                        >
                                            <X size={24} />
                                        </button>
                                    </div>
                                </div>
                            )}

                            {/* Change / Remaining Line */}
                            {tenderedValue > 0 && (
                                <div className="flex items-center justify-between px-6 py-2 animate-fade-in">
                                    <span className={`text-xl font-medium ${isChange ? 'text-[#8B7355]' : 'text-[#8A8275]'}`}>
                                        {isChange ? 'Vuelto' : 'Restante'}
                                    </span>
                                    <span className={`text-2xl font-bold ${isChange ? 'text-[#8B7355]' : 'text-[#5A5247]'}`}>
                                        S/ {isChange ? '-' : ''}{Math.abs(difference).toLocaleString('es-PE', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                                    </span>
                                </div>
                            )}
                            
                            {/* Placeholder/Hint if no input yet */}
                            {tenderedValue === 0 && (
                                <div className="text-center text-[#8A8275] mt-10 animate-fade-in">
                                    Ingrese el monto en efectivo
                                </div>
                            )}

                        </div>
                    </div>

                    {/* Controls Area */}
                    <div className="h-[450px] w-full max-w-4xl mx-auto flex flex-col p-4">
                        
                        {/* Customer / Invoice Row */}
                        <div className="flex gap-3 mb-3 h-12">
                            <button className="flex-1 card-elegant flex items-center justify-center gap-2 text-[#5A5247] font-medium hover-lift">
                                <User size={18} />
                                <span>Cliente</span>
                            </button>
                            <button className="flex-1 card-elegant flex items-center justify-center gap-2 text-[#5A5247] font-medium hover-lift">
                                <span>📄 Nota de Venta</span>
                            </button>
                        </div>

                        {/* Numpad */}
                        <div className="flex-1 grid grid-cols-4 gap-3 mb-3">
                            <button onClick={() => handleTenderInput('1')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">1</button>
                            <button onClick={() => handleTenderInput('2')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">2</button>
                            <button onClick={() => handleTenderInput('3')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">3</button>
                            <button onClick={() => handleQuickCash(10)} className="card-elegant bg-[#D4C4A8] text-xl font-bold text-[#6B5B4F] hover-lift">+10</button>
                            
                            <button onClick={() => handleTenderInput('4')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">4</button>
                            <button onClick={() => handleTenderInput('5')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">5</button>
                            <button onClick={() => handleTenderInput('6')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">6</button>
                            <button onClick={() => handleQuickCash(20)} className="card-elegant bg-[#D4C4A8] text-xl font-bold text-[#6B5B4F] hover-lift">+20</button>
                            
                            <button onClick={() => handleTenderInput('7')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">7</button>
                            <button onClick={() => handleTenderInput('8')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">8</button>
                            <button onClick={() => handleTenderInput('9')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">9</button>
                            <button onClick={() => handleQuickCash(50)} className="card-elegant bg-[#D4C4A8] text-xl font-bold text-[#6B5B4F] hover-lift">+50</button>
                            
                            <button className="card-elegant bg-[#E8DFD0] text-xl font-bold text-[#6B5B4F] hover-lift">+/-</button>
                            <button onClick={() => handleTenderInput('0')} className="card-elegant text-2xl font-medium text-[#5A5247] hover-lift">0</button>
                            <button onClick={() => handleTenderInput('.')} className="card-elegant bg-[#D4C4A8] text-2xl font-bold text-[#6B5B4F] hover-lift"> , </button>
                            <button onClick={() => handleTenderInput('backspace')} className="card-elegant bg-[#C9B99B] text-[#6B5B4F] hover-lift flex items-center justify-center">
                                <Delete />
                            </button>
                        </div>

                        {/* Bottom Actions */}
                        <div className="flex gap-4 h-14">
                            <button 
                                onClick={() => setView('pos')}
                                className="flex-1 card-elegant text-[#5A5247] font-bold hover-lift flex items-center justify-center gap-2"
                            >
                                <ArrowLeft size={20} />
                                Regresar
                            </button>
                            <button 
                                onClick={handleValidateSale}
                                className="flex-[2] btn-elegant text-white font-bold flex items-center justify-center gap-2"
                            >
                                <CheckCircle size={20} />
                                Validar
                            </button>
                        </div>

                    </div>
                </div>
            </div>
        )}

        {/* VIEW: RECEIPT SCREEN */}
        {view === 'receipt' && (
            <div className="w-full h-full flex animate-scale-in bg-gradient-beige">
                
                {/* Left Panel: Success & Actions */}
                <div className="w-1/2 flex flex-col items-center justify-center p-8 border-r border-beige-soft glass-effect z-10 shadow-strong animate-slide-in-right">
                    
                    <div className="w-full max-w-md space-y-8">
                        {/* Success Card */}
                        <div className="card-elegant p-6 text-center animate-fade-in">
                            <div className="w-16 h-16 bg-[#8B7355] rounded-full flex items-center justify-center mx-auto mb-4 shadow-medium animate-pulse-soft">
                                <Check size={32} className="text-white" strokeWidth={4} />
                            </div>
                            <h2 className="text-2xl font-bold text-[#6B5B4F] mb-1">Pago exitoso</h2>
                            <p className="text-3xl font-bold text-[#3A3429] mt-2 animate-pulse-soft">
                                S/ {cartTotal.toLocaleString('es-PE', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                            </p>
                        </div>

                        {/* Actions */}
                        <div className="space-y-3">
                            <button className="w-full py-3 card-elegant text-[#5A5247] font-bold hover-lift flex items-center justify-center gap-2">
                                <Printer size={20} />
                                Imprimir recibo completo
                            </button>
                            
                            <div className="flex gap-0">
                                <input 
                                    type="email" 
                                    placeholder="e.g. cliente@email.com" 
                                    className="input-elegant flex-1 rounded-l"
                                />
                                <button className="btn-elegant text-white px-6 rounded-r flex items-center">
                                    <Send size={20} />
                                </button>
                            </div>
                        </div>
                    </div>

                     {/* Bottom Action */}
                     <div className="mt-auto w-full">
                        <button 
                            onClick={handleNewOrder}
                            className="w-full py-4 btn-elegant text-white text-xl font-bold hover-lift"
                        >
                            Nueva orden
                        </button>
                     </div>

                </div>

                {/* Right Panel: Receipt Preview */}
                <div className="w-1/2 bg-gradient-beige flex items-center justify-center p-8 overflow-y-auto animate-slide-in-left">
                    <div className="card-elegant w-[380px] py-8 px-6 text-sm font-mono text-[#5A5247] relative animate-scale-in">
                        {/* Paper Torn Edge Effect (Top/Bottom) - CSS visual trick or simple shadow */}
                        
                        {/* Logo Area */}
                        <div className="flex flex-col items-center mb-6">
                            <div className="flex items-center gap-1 mb-1">
                                <ShoppingCart className="text-[#8B7355] fill-[#8B7355]" size={28} />
                                <span className="text-3xl font-black tracking-tight flex">
                                    <span className="text-[#8B7355]">y</span>
                                    <span className="text-[#8B7355]">app</span>
                                    <span className="text-[#6B5B4F]">i</span>
                                    <span className="text-[#8B7355]">ta</span>
                                </span>
                            </div>
                            <div className="text-center text-xs text-[#8A8275] space-y-0.5">
                                <p>Tel: +51 987 654 321</p>
                                <p>admin@yappita.com</p>
                                <p>http://yappita.com</p>
                            </div>
                        </div>

                        {/* Meta Info */}
                        <div className="text-center mb-4 border-b border-dashed border-beige-soft pb-4">
                            <p className="mb-1 text-[#5A5247]">Atendido por: <span className="font-bold">Cajero 01</span></p>
                            <h3 className="text-2xl font-bold text-[#3A3429]">101</h3>
                        </div>

                        {/* Line Items */}
                        <div className="space-y-3 mb-6 border-b border-dashed border-beige-soft pb-6">
                            {cart.map((item, idx) => (
                                <div key={idx} className="animate-fade-in" style={{ animationDelay: `${idx * 0.1}s` }}>
                                    <div className="flex justify-between font-bold text-[#3A3429]">
                                        <span>{item.product.name}</span>
                                        <span>S/ {(item.product.price * item.qty).toFixed(2)}</span>
                                    </div>
                                    <div className="text-xs text-[#8A8275]">
                                        {item.qty.toFixed(3)} x S/ {item.product.price.toFixed(2)} / {item.product.unit}
                                    </div>
                                </div>
                            ))}
                        </div>

                        {/* Totals */}
                        <div className="space-y-1 mb-6 border-b border-dashed border-beige-soft pb-6">
                            <div className="flex justify-between text-[#5A5247]">
                                <span>Subtotal</span>
                                <span>S/ {cartTotal.toFixed(2)}</span>
                            </div>
                            <div className="flex justify-between text-[#8A8275] text-xs">
                                <span>0% IGV</span>
                                <span>S/ 0.00</span>
                            </div>
                            <div className="flex justify-between text-xl font-bold text-[#3A3429] mt-2 pt-2 border-t border-beige-soft">
                                <span>TOTAL</span>
                                <span>S/ {cartTotal.toFixed(2)}</span>
                            </div>
                        </div>

                        {/* Payment Info */}
                        <div className="space-y-1 text-xs mb-8 text-[#5A5247]">
                            <div className="flex justify-between">
                                <span>Efectivo</span>
                                <span>S/ {tenderedValue.toFixed(2)}</span>
                            </div>
                            <div className="flex justify-between">
                                <span>Vuelto</span>
                                <span>S/ -{changeAmount.toFixed(2)}</span>
                            </div>
                        </div>

                        {/* Footer */}
                        <div className="text-center text-[10px] text-[#8A8275]">
                            <p>Con la tecnología de Yappita POS</p>
                            <p className="mt-1">{new Date().toLocaleDateString()} {new Date().toLocaleTimeString()}</p>
                            <p>Orden 00001-005-0001</p>
                        </div>

                    </div>
                </div>

            </div>
        )}

        {/* VIEW: BACKEND (Inventory Management) */}
        {view === 'backend' && (
            <div className="w-full h-full bg-gradient-beige p-8 overflow-y-auto animate-fade-in">
                <div className="max-w-6xl mx-auto">
                    <div className="flex items-center justify-between mb-8 animate-slide-in-right">
                        <div>
                            <h2 className="text-2xl font-bold text-[#3A3429]">Gestión de Inventario (Temporal)</h2>
                            <p className="text-[#8A8275]">Cargue imágenes personalizadas. Los cambios se guardan en este navegador.</p>
                        </div>
                        <button 
                            onClick={() => setView('pos')}
                            className="card-elegant px-4 py-2 text-[#5A5247] hover-lift"
                        >
                            Volver al POS
                        </button>
                    </div>

                    <div className="card-elegant overflow-hidden animate-scale-in">
                        <table className="w-full text-left">
                            <thead className="bg-[#E8DFD0] border-b border-beige-soft">
                                <tr>
                                    <th className="p-4 font-semibold text-[#6B5B4F] w-20">ID</th>
                                    <th className="p-4 font-semibold text-[#6B5B4F] w-24">Imagen</th>
                                    <th className="p-4 font-semibold text-[#6B5B4F]">Producto</th>
                                    <th className="p-4 font-semibold text-[#6B5B4F]">Categoría</th>
                                    <th className="p-4 font-semibold text-[#6B5B4F] text-right">Acción</th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-beige-soft">
                                {products.map((product, idx) => (
                                    <tr key={product.id} className="hover:bg-[#F5F0E8] transition-all hover-lift animate-fade-in" style={{ animationDelay: `${idx * 0.05}s` }}>
                                        <td className="p-4 text-[#8A8275]">#{product.id}</td>
                                        <td className="p-4">
                                            <div className="w-12 h-12 rounded-md bg-[#E8DFD0] border border-beige-soft overflow-hidden relative shadow-soft">
                                                 <img 
                                                    src={product.image} 
                                                    alt={product.name} 
                                                    className="w-full h-full object-cover transition-transform hover:scale-110 duration-300" 
                                                    onError={(e) => {
                                                        (e.target as HTMLImageElement).src = 'https://via.placeholder.com/100?text=Error';
                                                    }}
                                                />
                                            </div>
                                        </td>
                                        <td className="p-4 font-medium text-[#3A3429]">{product.name}</td>
                                        <td className="p-4 text-sm text-[#8A8275] capitalize">{product.category}</td>
                                        <td className="p-4 text-right">
                                            <label className="inline-flex items-center gap-2 px-3 py-1.5 card-elegant text-[#6B5B4F] cursor-pointer hover-lift text-sm font-medium">
                                                <Upload size={16} />
                                                Cambiar Foto
                                                <input 
                                                    type="file" 
                                                    accept="image/*" 
                                                    className="hidden" 
                                                    onChange={(e) => handleImageUpload(product.id, e)}
                                                />
                                            </label>
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        )}

      </div>

      {/* Quantity Modal */}
      {showQuantityModal && selectedProduct && (
        <QuantityModal
          product={selectedProduct}
          onConfirm={handleQuantityConfirm}
          onClose={() => {
            setShowQuantityModal(false);
            setSelectedProduct(null);
          }}
        />
      )}

      {/* Opening Modal */}
      {showOpeningModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <OpeningModal
            onOpenRegister={() => {
              setShowOpeningModal(false);
              setHasCashSession(true);
              loadInitialData();
            }}
            onDiscard={() => {
              setShowOpeningModal(false);
              if (onLogout) onLogout();
            }}
          />
        </div>
      )}

      {/* Loading Overlay */}
      {loading && (
        <div className="fixed inset-0 bg-black bg-opacity-30 flex items-center justify-center z-40">
          <div className="card-elegant p-8 flex flex-col items-center gap-4">
            <div className="w-12 h-12 border-4 border-[#5A5A58] border-t-transparent rounded-full animate-spin"></div>
            <p className="text-[#5A5A58] font-semibold">Procesando...</p>
          </div>
        </div>
      )}

      {/* Panel de Ventas */}
      {showPedidos && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 animate-fade-in">
          <div className="card-elegant w-[900px] max-h-[85vh] overflow-y-auto animate-scale-in">
            <div className="sticky top-0 bg-[#F0EFEC] border-b-2 border-[#E5E4E1] p-6 flex items-center justify-between z-10">
              <h2 className="text-2xl font-bold text-[#2C2C2A]">
                📊 {isAdmin ? 'Todas las Ventas' : 'Mis Ventas'}
              </h2>
              <div className="flex items-center gap-2">
                <button 
                  onClick={async () => {
                    setLoading(true);
                    await loadVentasRecientes();
                    setLoading(false);
                  }}
                  className="p-2 hover:bg-[#E8E7E4] rounded-lg transition-all"
                  title="Actualizar ventas"
                >
                  <Upload size={20} />
                </button>
                <button 
                  onClick={() => setShowPedidos(false)}
                  className="p-2 hover:bg-[#E8E7E4] rounded-lg transition-all"
                >
                  <X size={24} />
                </button>
              </div>
            </div>
            <div className="p-6 space-y-3">
              {/* Lista de ventas desde el backend */}
              {ventasRecientes.length === 0 ? (
                <div className="text-center py-16">
                  <ShoppingCart size={72} className="text-[#8A8A88] mx-auto mb-4 opacity-50" />
                  <h3 className="text-xl font-semibold text-[#2C2C2A] mb-2">No hay ventas registradas</h3>
                  <p className="text-[#8A8A88] mb-6">Las ventas aparecerán aquí cuando se realicen</p>
                  <button 
                    onClick={() => {
                      setShowPedidos(false);
                      setView('pos');
                    }}
                    className="btn-elegant text-white px-6 py-3 font-semibold"
                  >
                    Ir al POS
                  </button>
                </div>
              ) : (
                <>
                  {/* Resumen */}
                  <div className="grid grid-cols-3 gap-4 mb-4">
                    <div className="card-elegant p-4 text-center">
                      <p className="text-sm text-[#8A8A88] mb-1">Total Ventas</p>
                      <p className="text-2xl font-bold text-[#2C2C2A]">{ventasRecientes.length}</p>
                    </div>
                    <div className="card-elegant p-4 text-center">
                      <p className="text-sm text-[#8A8A88] mb-1">Monto Total</p>
                      <p className="text-2xl font-bold text-green-600">
                        S/. {ventasRecientes.reduce((sum, v) => sum + Number(v.total), 0).toFixed(2)}
                      </p>
                    </div>
                    <div className="card-elegant p-4 text-center">
                      <p className="text-sm text-[#8A8A88] mb-1">Promedio</p>
                      <p className="text-2xl font-bold text-[#5A5A58]">
                        S/. {(ventasRecientes.reduce((sum, v) => sum + Number(v.total), 0) / ventasRecientes.length).toFixed(2)}
                      </p>
                    </div>
                  </div>

                  {/* Lista de ventas */}
                  <div className="space-y-3">
                    {ventasRecientes.map((venta) => {
                      const itemCount = venta.details?.length || 0;
                      const paymentMethodLabels: Record<string, string> = {
                        'efectivo': '💵 Efectivo',
                        'yape': '📱 Yape',
                        'plin': '📱 Plin',
                        'tarjeta': '💳 Tarjeta'
                      };
                      
                      return (
                        <div key={venta.id} className="card-elegant p-5 hover-lift cursor-pointer transition-all" onClick={() => {
                          const detalles = venta.details?.map((d: any) => `• ${d.quantity} x S/. ${d.unit_price} = S/. ${d.subtotal}`).join('\n') || 'Sin detalles';
                          alert(`📊 Venta #${venta.id}\n\n📅 Fecha: ${new Date(venta.created_at).toLocaleString('es-PE')}\n📦 Productos: ${itemCount}\n💰 Total: S/. ${Number(venta.total).toFixed(2)}\n💳 Método: ${paymentMethodLabels[venta.payment_method] || venta.payment_method}\n\n📝 Detalles:\n${detalles}`);
                        }}>
                          <div className="flex items-start justify-between gap-4">
                            {/* Info principal */}
                            <div className="flex-1 min-w-0">
                              <div className="flex items-center gap-3 mb-2">
                                <span className="text-lg font-bold text-[#2C2C2A]">Venta #{venta.id}</span>
                                <span className="px-2 py-1 bg-green-100 text-green-700 text-xs rounded-full font-semibold">
                                  Completado
                                </span>
                              </div>
                              <div className="flex items-center gap-4 text-sm text-[#8A8A88]">
                                <span>📅 {new Date(venta.created_at).toLocaleDateString('es-PE')}</span>
                                <span>🕐 {new Date(venta.created_at).toLocaleTimeString('es-PE', { hour: '2-digit', minute: '2-digit' })}</span>
                                <span>📦 {itemCount} items</span>
                              </div>
                            </div>
                            
                            {/* Monto y método */}
                            <div className="text-right flex-shrink-0">
                              <div className="text-2xl font-bold text-[#2C2C2A] mb-1">
                                S/. {Number(venta.total).toFixed(2)}
                              </div>
                              <div className="text-sm text-[#5A5A58] font-medium">
                                {paymentMethodLabels[venta.payment_method] || venta.payment_method}
                              </div>
                            </div>
                            
                            {/* Botón imprimir */}
                            <button 
                              onClick={(e) => {
                                e.stopPropagation();
                                if (confirm(`¿Imprimir recibo de la Venta #${venta.id}?`)) {
                                  alert('🖨️ Función de impresión en desarrollo...');
                                }
                              }}
                              className="p-2 hover:bg-[#E8E7E4] rounded-lg transition-colors flex-shrink-0"
                              title="Imprimir recibo"
                            >
                              <Printer size={20} className="text-[#5A5A58]" />
                            </button>
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </>
              )}
            </div>
          </div>
        </div>
      )}

      {/* User Profile Panel */}
      {showUserProfile && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 animate-fade-in">
          <div className="card-elegant w-[500px] animate-scale-in">
            <div className="bg-[#F0EFEC] border-b-2 border-[#E5E4E1] p-6 flex items-center justify-between">
              <h2 className="text-2xl font-bold text-[#2C2C2A]">👤 Perfil de Usuario</h2>
              <button 
                onClick={() => setShowUserProfile(false)}
                className="p-2 hover:bg-[#E8E7E4] rounded-lg transition-all"
              >
                <X size={24} />
              </button>
            </div>
            <div className="p-6 space-y-6">
              <div className="flex items-center gap-4">
                <div className="w-20 h-20 bg-[#5A5A58] text-white rounded-full flex items-center justify-center font-bold text-3xl shadow-medium">
                  {currentUser?.full_name?.charAt(0).toUpperCase() || currentUser?.email?.charAt(0).toUpperCase() || 'U'}
                </div>
                <div>
                  <h3 className="text-xl font-bold text-[#2C2C2A]">{currentUser?.full_name || 'Usuario'}</h3>
                  <p className="text-[#8A8A88]">{currentUser?.email || 'usuario@yappita.com'}</p>
                  <div className="flex items-center gap-2 mt-1">
                    <p className="text-sm text-[#4A4A48]">Rol:</p>
                    <span className={`text-xs font-semibold px-2 py-1 rounded-full ${
                      currentUser?.role === 'admin' ? 'bg-green-600 text-white' : 'bg-blue-600 text-white'
                    }`}>
                      {currentUser?.role === 'admin' ? 'Administrador' : 'Cajero'}
                    </span>
                  </div>
                </div>
              </div>
              
              <div className="grid grid-cols-2 gap-3">
                <div className="card-elegant p-4 hover-lift cursor-pointer" onClick={async () => {
                  const hoy = new Date().toISOString().split('T')[0];
                  const ventasHoy = ventasRecientes.filter(v => v.created_at.startsWith(hoy));
                  alert(`Ventas realizadas hoy: ${ventasHoy.length}\n\nTotal: S/. ${ventasHoy.reduce((sum, v) => sum + Number(v.total), 0).toFixed(2)}`);
                }}>
                  <p className="text-sm text-[#8A8A88]">Ventas hoy</p>
                  <p className="text-2xl font-bold text-[#2C2C2A]">
                    {ventasRecientes.filter(v => v.created_at.startsWith(new Date().toISOString().split('T')[0])).length}
                  </p>
                </div>
                <div className="card-elegant p-4 hover-lift cursor-pointer" onClick={() => {
                  const hoy = new Date().toISOString().split('T')[0];
                  const ventasHoy = ventasRecientes.filter(v => v.created_at.startsWith(hoy));
                  const total = ventasHoy.reduce((sum, v) => sum + Number(v.total), 0);
                  alert(`Total vendido hoy: S/. ${total.toFixed(2)}\n\nVentas: ${ventasHoy.length}`);
                }}>
                  <p className="text-sm text-[#8A8A88]">Total vendido</p>
                  <p className="text-2xl font-bold text-[#5A5A58]">
                    S/. {ventasRecientes.filter(v => v.created_at.startsWith(new Date().toISOString().split('T')[0])).reduce((sum, v) => sum + Number(v.total), 0).toFixed(2)}
                  </p>
                </div>
                <div className="card-elegant p-4 hover-lift cursor-pointer" onClick={() => alert('Productos en carrito: ' + cart.length + '\n\nTotal: S/. ' + cartTotal.toFixed(2))}>
                  <p className="text-sm text-[#8A8A88]">En carrito</p>
                  <p className="text-2xl font-bold text-[#2C2C2A]">{cart.length}</p>
                </div>
                <div className="card-elegant p-4 hover-lift cursor-pointer" onClick={() => alert('Estado de caja: ' + (hasCashSession ? 'Abierta' : 'Cerrada') + '\n\nUsuario: ' + currentUser?.full_name)}>
                  <p className="text-sm text-[#8A8A88]">Estado caja</p>
                  <p className={`text-lg font-bold ${hasCashSession ? 'text-green-600' : 'text-red-600'}`}>
                    {hasCashSession ? 'Abierta' : 'Cerrada'}
                  </p>
                </div>
              </div>

              <div className="flex gap-3">
                <button 
                  onClick={() => {
                    const newUsername = prompt('Ingrese nuevo nombre de usuario:', currentUser?.username || '');
                    if (newUsername) {
                      alert(`Nombre actualizado a: ${newUsername}`);
                    }
                  }}
                  className="flex-1 card-elegant py-3 font-semibold hover-lift"
                >
                  Editar Perfil
                </button>

              </div>
            </div>
          </div>
        </div>
      )}

      {/* Side Menu Panel */}
      {showSideMenu && (
        <div className="fixed inset-0 bg-black bg-opacity-50 z-50 animate-fade-in" onClick={() => setShowSideMenu(false)}>
          <div 
            className="absolute right-0 top-0 h-full w-[350px] glass-effect shadow-strong animate-slide-in-left"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="p-6 border-b-2 border-[#E5E4E1] bg-[#F0EFEC]">
              <div className="flex items-center justify-between">
                <h2 className="text-xl font-bold text-[#2C2C2A]">☰ Menú</h2>
                <button 
                  onClick={() => setShowSideMenu(false)}
                  className="p-2 hover:bg-[#E8E7E4] rounded-lg transition-all"
                >
                  <X size={24} />
                </button>
              </div>
            </div>
            
            <div className="p-4 space-y-2 overflow-y-auto" style={{maxHeight: 'calc(100vh - 120px)'}}>
              {/* Información rápida */}
              <div className="p-4 mb-4 bg-gradient-to-br from-[#5A5A58] to-[#4A4A48] text-white rounded-xl shadow-medium">
                <div className="flex items-center gap-3 mb-3">
                  <div className="w-12 h-12 bg-white/20 rounded-full flex items-center justify-center font-bold text-xl">
                    {currentUser?.full_name?.charAt(0).toUpperCase() || currentUser?.email?.charAt(0).toUpperCase() || 'U'}
                  </div>
                  <div className="flex-1">
                    <p className="font-bold truncate text-white">{currentUser?.full_name || 'Usuario'}</p>
                    <p className="text-xs text-white/80 capitalize">{currentUser?.role === 'admin' ? 'Administrador' : 'Cajero'}</p>
                  </div>
                </div>
                <div className="grid grid-cols-2 gap-2 text-center text-white">
                  <div className="bg-white/10 rounded-lg p-2">
                    <p className="text-xs text-white/80">Ventas Hoy</p>
                    <p className="font-bold text-white">{numeroVentasHoy}</p>
                  </div>
                  <div className="bg-white/10 rounded-lg p-2">
                    <p className="text-xs text-white/80">Total Hoy</p>
                    <p className="font-bold text-white">S/. {totalVendidoHoy.toFixed(2)}</p>
                  </div>
                </div>
                {cart.length > 0 && (
                  <div className="mt-2 bg-white/10 rounded-lg p-2 text-center text-white">
                    <p className="text-xs text-white/80">Carrito Actual</p>
                    <p className="font-bold text-white">S/. {cartTotal.toFixed(2)} ({cart.length} items)</p>
                  </div>
                )}
              </div>

              <button 
                onClick={() => {
                  setView('pos');
                  setShowSideMenu(false);
                }}
                className={`w-full card-elegant p-4 text-left hover-lift flex items-center gap-3 ${view === 'pos' ? 'bg-[#E8DFD0] border-2 border-[#5A5A58]' : ''}`}
              >
                <Home size={20} />
                <span className="font-semibold">Inicio / POS</span>
              </button>
              
              <button 
                onClick={async () => {
                  setShowSideMenu(false);
                  setLoading(true);
                  await loadVentasRecientes();
                  setLoading(false);
                  setShowPedidos(true);
                }}
                className="w-full card-elegant p-4 text-left hover-lift flex items-center gap-3"
              >
                <ShoppingCart size={20} />
                <div className="flex-1 flex items-center justify-between">
                  <span className="font-semibold">{isAdmin ? 'Ver Todas las Ventas' : 'Mis Ventas'}</span>
                  <span className="text-xs bg-[#5A5A58] text-white px-2 py-1 rounded-full">{ventasRecientes.length}</span>
                </div>
              </button>
              
              {/* Solo Admin puede ver Gestión de Inventario */}
              {isAdmin && (
                <>
                  <button 
                    onClick={() => {
                      setView('backend');
                      setShowSideMenu(false);
                    }}
                    className={`w-full card-elegant p-4 text-left hover-lift flex items-center gap-3 ${view === 'backend' ? 'bg-[#E8DFD0] border-2 border-[#5A5A58]' : ''}`}
                  >
                    <Settings size={20} />
                    <div className="flex-1 flex items-center justify-between">
                      <span className="font-semibold">Gestión de Inventario</span>
                      <span className="text-xs bg-green-600 text-white px-2 py-1 rounded-full">Admin</span>
                    </div>
                  </button>
                  
                  <button 
                    onClick={async () => {
                      setShowSideMenu(false);
                      try {
                        const ventas = await salesAPI.getMisVentas();
                        alert(`Total de ventas: ${ventas.length}\n\nÚltimas 5 ventas:\n${ventas.slice(0, 5).map((v: any) => `#${v.id} - S/. ${v.total} - ${new Date(v.created_at).toLocaleDateString()}`).join('\n')}`);
                      } catch (error: any) {
                        alert('Error al cargar ventas: ' + error.message);
                      }
                    }}
                    className="w-full card-elegant p-4 text-left hover-lift flex items-center gap-3"
                  >
                    <Upload size={20} />
                    <div className="flex-1 flex items-center justify-between">
                      <span className="font-semibold">Ver Todas las Ventas</span>
                      <span className="text-xs bg-green-600 text-white px-2 py-1 rounded-full">Admin</span>
                    </div>
                  </button>
                </>
              )}

              <div className="border-t-2 border-[#E5E4E1] my-3"></div>
              
              <button 
                onClick={() => {
                  setShowUserProfile(true);
                  setShowSideMenu(false);
                }}
                className="w-full card-elegant p-4 text-left hover-lift flex items-center gap-3"
              >
                <User size={20} />
                <span className="font-semibold">Mi Perfil</span>
              </button>

              {/* Acciones rápidas */}
              <div className="border-t-2 border-[#E5E4E1] my-3"></div>
              
              <button 
                onClick={() => {
                  loadInitialData();
                  setShowSideMenu(false);
                  alert('Datos actualizados correctamente');
                }}
                className="w-full card-elegant p-4 text-left hover-lift flex items-center gap-3"
              >
                <Upload size={20} />
                <span className="font-semibold">Actualizar Datos</span>
              </button>

              <button 
                onClick={() => {
                  if (!hasCashSession) {
                    setShowOpeningModal(true);
                    setShowSideMenu(false);
                  } else {
                    alert('La caja ya está abierta');
                  }
                }}
                className={`w-full card-elegant p-4 text-left hover-lift flex items-center gap-3 ${!hasCashSession ? '' : 'opacity-50 cursor-not-allowed'}`}
                disabled={hasCashSession}
              >
                <Banknote size={20} />
                <span className="font-semibold">Abrir Caja</span>
              </button>

              <div className="pt-4 border-t-2 border-[#E5E4E1] mt-4">
                <button 
                  onClick={() => {
                    if (confirm('¿Está seguro que desea cerrar sesión?')) {
                      if (onLogout) onLogout();
                      setShowSideMenu(false);
                    }
                  }}
                  className="w-full bg-red-500 hover:bg-red-600 text-white p-4 rounded-lg transition-all hover-lift flex items-center gap-3 font-semibold"
                >
                  <LogOut size={20} />
                  <span>Cerrar Sesión</span>
                </button>
              </div>
            </div>
          </div>
        </div>
      )}


      {/* Modal de Yape */}
      {showYapeModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 animate-fade-in">
          <div className="card-elegant w-[500px] animate-scale-in">
            <div className="bg-purple-600 text-white p-6 rounded-t-lg">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 bg-white/20 rounded-full flex items-center justify-center">
                    <Smartphone size={24} />
                  </div>
                  <div>
                    <h2 className="text-2xl font-bold">Pago con Yape</h2>
                    <p className="text-purple-100 text-sm">Ingresa el código de operación</p>
                  </div>
                </div>
                <button 
                  onClick={() => {
                    setShowYapeModal(false);
                    setCodigoOperacion('');
                  }}
                  className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                >
                  <X size={24} />
                </button>
              </div>
            </div>
            
            <div className="p-6 space-y-6">
              {/* Monto a pagar */}
              <div className="text-center py-6 bg-purple-50 rounded-lg">
                <p className="text-sm text-purple-600 mb-2">Monto a pagar</p>
                <p className="text-4xl font-bold text-purple-700">
                  S/. {cartTotal.toFixed(2)}
                </p>
              </div>

              {/* QR Code simulado */}
              <div className="flex justify-center">
                <div className="w-48 h-48 bg-white border-4 border-purple-600 rounded-lg flex items-center justify-center">
                  <div className="text-center">
                    <div className="text-6xl mb-2">📱</div>
                    <p className="text-sm text-gray-600">Escanea con Yape</p>
                  </div>
                </div>
              </div>

              {/* Número de Yape */}
              <div className="text-center">
                <p className="text-sm text-gray-600 mb-2">O yapea al número:</p>
                <p className="text-2xl font-bold text-purple-600">987 654 321</p>
              </div>

              {/* Input código de operación */}
              <div>
                <label className="block text-sm font-semibold text-gray-700 mb-2">
                  Código de Operación *
                </label>
                <input
                  type="text"
                  value={codigoOperacion}
                  onChange={(e) => setCodigoOperacion(e.target.value)}
                  placeholder="Ej: 123456789"
                  className="input-elegant w-full text-lg"
                  autoFocus
                />
                <p className="text-xs text-gray-500 mt-1">
                  Ingresa el código que aparece en tu app de Yape
                </p>
              </div>

              {/* Botones */}
              <div className="flex gap-3">
                <button
                  onClick={() => {
                    setShowYapeModal(false);
                    setCodigoOperacion('');
                    setPaymentMethod('efectivo');
                  }}
                  className="flex-1 card-elegant py-3 font-semibold text-gray-700"
                >
                  Cancelar
                </button>
                <button
                  onClick={() => {
                    if (!codigoOperacion) {
                      alert('Por favor ingresa el código de operación');
                      return;
                    }
                    setShowYapeModal(false);
                    setTenderAmount(cartTotal.toString());
                    alert(`✅ Pago con Yape confirmado\nCódigo: ${codigoOperacion}`);
                  }}
                  disabled={!codigoOperacion}
                  className="flex-1 bg-purple-600 hover:bg-purple-700 text-white py-3 rounded-lg font-semibold transition-colors disabled:bg-gray-300 disabled:cursor-not-allowed"
                >
                  Confirmar Pago
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Modal de Plin */}
      {showPlinModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 animate-fade-in">
          <div className="card-elegant w-[500px] animate-scale-in">
            <div className="bg-blue-600 text-white p-6 rounded-t-lg">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 bg-white/20 rounded-full flex items-center justify-center">
                    <Smartphone size={24} />
                  </div>
                  <div>
                    <h2 className="text-2xl font-bold">Pago con Plin</h2>
                    <p className="text-blue-100 text-sm">Ingresa el código de operación</p>
                  </div>
                </div>
                <button 
                  onClick={() => {
                    setShowPlinModal(false);
                    setCodigoOperacion('');
                  }}
                  className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                >
                  <X size={24} />
                </button>
              </div>
            </div>
            
            <div className="p-6 space-y-6">
              {/* Monto a pagar */}
              <div className="text-center py-6 bg-blue-50 rounded-lg">
                <p className="text-sm text-blue-600 mb-2">Monto a pagar</p>
                <p className="text-4xl font-bold text-blue-700">
                  S/. {cartTotal.toFixed(2)}
                </p>
              </div>

              {/* QR Code simulado */}
              <div className="flex justify-center">
                <div className="w-48 h-48 bg-white border-4 border-blue-600 rounded-lg flex items-center justify-center">
                  <div className="text-center">
                    <div className="text-6xl mb-2">📱</div>
                    <p className="text-sm text-gray-600">Escanea con Plin</p>
                  </div>
                </div>
              </div>

              {/* Número de Plin */}
              <div className="text-center">
                <p className="text-sm text-gray-600 mb-2">O envía al número:</p>
                <p className="text-2xl font-bold text-blue-600">987 654 321</p>
              </div>

              {/* Input código de operación */}
              <div>
                <label className="block text-sm font-semibold text-gray-700 mb-2">
                  Código de Operación *
                </label>
                <input
                  type="text"
                  value={codigoOperacion}
                  onChange={(e) => setCodigoOperacion(e.target.value)}
                  placeholder="Ej: 987654321"
                  className="input-elegant w-full text-lg"
                  autoFocus
                />
                <p className="text-xs text-gray-500 mt-1">
                  Ingresa el código que aparece en tu app de Plin
                </p>
              </div>

              {/* Botones */}
              <div className="flex gap-3">
                <button
                  onClick={() => {
                    setShowPlinModal(false);
                    setCodigoOperacion('');
                    setPaymentMethod('efectivo');
                  }}
                  className="flex-1 card-elegant py-3 font-semibold text-gray-700"
                >
                  Cancelar
                </button>
                <button
                  onClick={() => {
                    if (!codigoOperacion) {
                      alert('Por favor ingresa el código de operación');
                      return;
                    }
                    setShowPlinModal(false);
                    setTenderAmount(cartTotal.toString());
                    alert(`✅ Pago con Plin confirmado\nCódigo: ${codigoOperacion}`);
                  }}
                  disabled={!codigoOperacion}
                  className="flex-1 bg-blue-600 hover:bg-blue-700 text-white py-3 rounded-lg font-semibold transition-colors disabled:bg-gray-300 disabled:cursor-not-allowed"
                >
                  Confirmar Pago
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Modal de Tarjeta */}
      {showTarjetaModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 animate-fade-in">
          <div className="card-elegant w-[500px] animate-scale-in">
            <div className="bg-gradient-to-r from-green-600 to-emerald-600 text-white p-6 rounded-t-lg">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 bg-white/20 rounded-full flex items-center justify-center">
                    <CreditCard size={24} />
                  </div>
                  <div>
                    <h2 className="text-2xl font-bold">Pago con Tarjeta</h2>
                    <p className="text-green-100 text-sm">Débito o Crédito</p>
                  </div>
                </div>
                <button 
                  onClick={() => {
                    setShowTarjetaModal(false);
                    setNumeroTarjeta('');
                    setCodigoOperacion('');
                  }}
                  className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                >
                  <X size={24} />
                </button>
              </div>
            </div>
            
            <div className="p-6 space-y-6">
              {/* Monto a pagar */}
              <div className="text-center py-6 bg-green-50 rounded-lg">
                <p className="text-sm text-green-600 mb-2">Monto a cobrar</p>
                <p className="text-4xl font-bold text-green-700">
                  S/. {cartTotal.toFixed(2)}
                </p>
              </div>

              {/* Icono de tarjeta */}
              <div className="flex justify-center">
                <div className="w-64 h-40 bg-gradient-to-br from-gray-700 to-gray-900 rounded-xl shadow-xl p-6 text-white relative overflow-hidden">
                  <div className="absolute top-0 right-0 w-32 h-32 bg-white/10 rounded-full -mr-16 -mt-16"></div>
                  <div className="relative z-10">
                    <div className="flex justify-between items-start mb-8">
                      <div className="text-2xl">💳</div>
                      <div className="text-xs">VISA/MC</div>
                    </div>
                    <div className="text-lg font-mono mb-2">
                      {numeroTarjeta || '•••• •••• •••• ••••'}
                    </div>
                    <div className="flex justify-between text-xs">
                      <span>TITULAR</span>
                      <span>MM/AA</span>
                    </div>
                  </div>
                </div>
              </div>

              {/* Inputs */}
              <div className="space-y-4">
                <div>
                  <label className="block text-sm font-semibold text-gray-700 mb-2">
                    Últimos 4 dígitos de la tarjeta *
                  </label>
                  <input
                    type="text"
                    value={numeroTarjeta}
                    onChange={(e) => {
                      const value = e.target.value.replace(/\D/g, '').slice(0, 4);
                      setNumeroTarjeta(value);
                    }}
                    placeholder="1234"
                    maxLength={4}
                    className="input-elegant w-full text-lg text-center font-mono"
                    autoFocus
                  />
                </div>

                <div>
                  <label className="block text-sm font-semibold text-gray-700 mb-2">
                    Código de Autorización *
                  </label>
                  <input
                    type="text"
                    value={codigoOperacion}
                    onChange={(e) => setCodigoOperacion(e.target.value)}
                    placeholder="Ej: 123456"
                    className="input-elegant w-full text-lg"
                  />
                  <p className="text-xs text-gray-500 mt-1">
                    Código que aparece en el voucher del POS
                  </p>
                </div>
              </div>

              {/* Botones */}
              <div className="flex gap-3">
                <button
                  onClick={() => {
                    setShowTarjetaModal(false);
                    setNumeroTarjeta('');
                    setCodigoOperacion('');
                    setPaymentMethod('efectivo');
                  }}
                  className="flex-1 card-elegant py-3 font-semibold text-gray-700"
                >
                  Cancelar
                </button>
                <button
                  onClick={() => {
                    if (!numeroTarjeta || numeroTarjeta.length !== 4) {
                      alert('Por favor ingresa los 4 dígitos de la tarjeta');
                      return;
                    }
                    if (!codigoOperacion) {
                      alert('Por favor ingresa el código de autorización');
                      return;
                    }
                    setShowTarjetaModal(false);
                    setTenderAmount(cartTotal.toString());
                    alert(`✅ Pago con Tarjeta confirmado\nTarjeta: ****${numeroTarjeta}\nCódigo: ${codigoOperacion}`);
                  }}
                  disabled={!numeroTarjeta || numeroTarjeta.length !== 4 || !codigoOperacion}
                  className="flex-1 bg-green-600 hover:bg-green-700 text-white py-3 rounded-lg font-semibold transition-colors disabled:bg-gray-300 disabled:cursor-not-allowed"
                >
                  Confirmar Pago
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default DashboardLayout;
