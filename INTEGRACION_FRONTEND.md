# 🔗 Guía de Integración Frontend → Backend

## Resumen

Tu frontend actual usa datos simulados (localStorage). Esta guía te ayudará a conectarlo con el backend real de Django + Supabase.

## 📋 Pasos de Integración

### 1. Instalar Dependencias en el Frontend

```bash
npm install @supabase/supabase-js axios
```

### 2. Crear Archivo de Configuración

Crea `src/lib/supabase.ts`:

```typescript
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || 'https://tu-proyecto.supabase.co'
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || 'tu-anon-key'

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
```

Crea `src/lib/api.ts`:

```typescript
import axios from 'axios'

const API_URL = import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000/api'

// Crear instancia de axios con configuración base
export const api = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Interceptor para agregar token automáticamente
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

// Interceptor para manejar errores de autenticación
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expirado, redirigir a login
      localStorage.removeItem('access_token')
      localStorage.removeItem('user')
      window.location.href = '/login'
    }
    return Promise.reject(error)
  }
)

// Funciones de API
export const authAPI = {
  login: async (email: string, password: string) => {
    const response = await api.post('/auth/login/', { email, password })
    return response.data
  },
  
  logout: async () => {
    const response = await api.post('/auth/logout/')
    return response.data
  },
  
  me: async () => {
    const response = await api.get('/auth/me/')
    return response.data
  },
}

export const productsAPI = {
  getAll: async (params?: any) => {
    const response = await api.get('/products/', { params })
    return response.data
  },
  
  getById: async (id: number) => {
    const response = await api.get(`/products/${id}/`)
    return response.data
  },
  
  getLowStock: async () => {
    const response = await api.get('/products/low_stock/')
    return response.data
  },
}

export const salesAPI = {
  registrarVenta: async (data: {
    payment_method: string
    tender_amount?: number
    items: Array<{
      product_id: number
      quantity: number
      unit_price: number
      subtotal: number
    }>
  }) => {
    const response = await api.post('/sales/registrar_venta/', data)
    return response.data
  },
  
  getAll: async (params?: any) => {
    const response = await api.get('/sales/', { params })
    return response.data
  },
  
  getEstadisticas: async (params?: any) => {
    const response = await api.get('/sales/estadisticas/', { params })
    return response.data
  },
}

export const cashAPI = {
  validarApertura: async () => {
    const response = await api.get('/cash/sessions/validar_apertura/')
    return response.data
  },
  
  abrirCaja: async (data: { opening_amount: number; note?: string }) => {
    const response = await api.post('/cash/sessions/abrir_caja/', data)
    return response.data
  },
  
  cerrarCaja: async (data: { closing_amount: number; note?: string }) => {
    const response = await api.post('/cash/sessions/cerrar_caja/', data)
    return response.data
  },
  
  getDashboard: async (date?: string) => {
    const response = await api.get('/cash/sessions/dashboard/', {
      params: { date },
    })
    return response.data
  },
}
```

### 3. Crear Archivo .env en el Frontend

Crea `.env` en la raíz del frontend:

```env
VITE_API_URL=http://127.0.0.1:8000/api
VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
VITE_SUPABASE_ANON_KEY=tu-anon-key
```

### 4. Modificar LoginPage.tsx

Reemplaza el contenido de `components/LoginPage.tsx`:

```typescript
import React, { useState } from 'react';
import { authAPI } from '../lib/api';

interface LoginPageProps {
  onLogin: (email: string, password: string) => void;
}

const LoginPage: React.FC<LoginPageProps> = ({ onLogin }) => {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const data = await authAPI.login(email, password);
      
      // Guardar token y usuario
      localStorage.setItem('access_token', data.access_token);
      localStorage.setItem('user', JSON.stringify(data.user));
      
      // Llamar callback
      onLogin(email, password);
    } catch (err: any) {
      setError(err.response?.data?.error || 'Error al iniciar sesión');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-beige">
      <div className="card-elegant w-full max-w-md p-8">
        <h1 className="text-3xl font-bold text-center mb-8">POS Verdulería</h1>
        
        {error && (
          <div className="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4">
            {error}
          </div>
        )}
        
        <form onSubmit={handleSubmit}>
          <div className="mb-4">
            <label className="block text-sm font-semibold mb-2">Email</label>
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="input-elegant w-full"
              placeholder="usuario@ejemplo.com"
              required
            />
          </div>
          
          <div className="mb-6">
            <label className="block text-sm font-semibold mb-2">Contraseña</label>
            <input
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="input-elegant w-full"
              placeholder="••••••••"
              required
            />
          </div>
          
          <button
            type="submit"
            disabled={loading}
            className="btn-elegant w-full"
          >
            {loading ? 'Iniciando sesión...' : 'Iniciar Sesión'}
          </button>
        </form>
        
        <div className="mt-6 text-center text-sm text-gray-600">
          <p>Usuarios de prueba:</p>
          <p className="mt-2">Admin: admin@verduleria.com / Admin123!</p>
          <p>Cajero: cajero1@verduleria.com / Cajero123!</p>
        </div>
      </div>
    </div>
  );
};

export default LoginPage;
```

### 5. Modificar DashboardLayout.tsx

Reemplaza la sección de productos con datos reales:

```typescript
// En lugar de DEFAULT_PRODUCTS, cargar desde API
const [products, setProducts] = useState<Product[]>([]);
const [loading, setLoading] = useState(true);

useEffect(() => {
  loadProducts();
}, []);

const loadProducts = async () => {
  try {
    const data = await productsAPI.getAll();
    setProducts(data.results || data);
  } catch (error) {
    console.error('Error al cargar productos:', error);
  } finally {
    setLoading(false);
  }
};
```

### 6. Modificar Función de Venta

Reemplaza la lógica de confirmar venta:

```typescript
const handleValidateSale = async () => {
  try {
    // Preparar items
    const items = cart.map(item => ({
      product_id: item.product.id,
      quantity: item.qty,
      unit_price: item.product.price,
      subtotal: item.product.price * item.qty
    }));
    
    // Registrar venta
    const result = await salesAPI.registrarVenta({
      payment_method: paymentMethod,
      tender_amount: parseFloat(tenderAmount) || undefined,
      items
    });
    
    console.log('Venta registrada:', result);
    
    // Mostrar recibo
    setView('receipt');
    
    // Limpiar carrito después de un tiempo
    setTimeout(() => {
      handleNewOrder();
    }, 5000);
    
  } catch (error: any) {
    console.error('Error al registrar venta:', error);
    alert(error.response?.data?.message || 'Error al registrar venta');
  }
};
```

### 7. Agregar Modal de Apertura de Caja

Crea `components/OpeningModal.tsx` (si no existe):

```typescript
import React, { useState } from 'react';
import { cashAPI } from '../lib/api';

interface OpeningModalProps {
  onClose: () => void;
  onSuccess: () => void;
}

const OpeningModal: React.FC<OpeningModalProps> = ({ onClose, onSuccess }) => {
  const [amount, setAmount] = useState('100.00');
  const [note, setNote] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);

    try {
      await cashAPI.abrirCaja({
        opening_amount: parseFloat(amount),
        note
      });
      
      onSuccess();
      onClose();
    } catch (error: any) {
      alert(error.response?.data?.message || 'Error al abrir caja');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="card-elegant w-full max-w-md p-8">
        <h2 className="text-2xl font-bold mb-6">Apertura de Caja</h2>
        
        <form onSubmit={handleSubmit}>
          <div className="mb-4">
            <label className="block text-sm font-semibold mb-2">
              Monto Inicial
            </label>
            <input
              type="number"
              step="0.01"
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
              className="input-elegant w-full"
              required
            />
          </div>
          
          <div className="mb-6">
            <label className="block text-sm font-semibold mb-2">
              Nota (opcional)
            </label>
            <textarea
              value={note}
              onChange={(e) => setNote(e.target.value)}
              className="input-elegant w-full"
              rows={3}
            />
          </div>
          
          <div className="flex gap-4">
            <button
              type="button"
              onClick={onClose}
              className="flex-1 px-4 py-2 border rounded-lg"
            >
              Cancelar
            </button>
            <button
              type="submit"
              disabled={loading}
              className="flex-1 btn-elegant"
            >
              {loading ? 'Abriendo...' : 'Abrir Caja'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
};

export default OpeningModal;
```

### 8. Validar Apertura al Iniciar

En `DashboardLayout.tsx`, agregar validación:

```typescript
useEffect(() => {
  checkCashSession();
}, []);

const checkCashSession = async () => {
  try {
    const data = await cashAPI.validarApertura();
    
    if (!data.has_open_session) {
      // Mostrar modal de apertura
      setShowOpeningModal(true);
    }
  } catch (error) {
    console.error('Error al validar apertura:', error);
  }
};
```

## 🧪 Probar la Integración

### 1. Iniciar Backend

```bash
cd backend
source venv/bin/activate  # Windows: venv\Scripts\activate
python manage.py runserver
```

### 2. Iniciar Frontend

```bash
npm run dev
```

### 3. Flujo de Prueba

1. **Login**: Usar `admin@verduleria.com` / `Admin123!`
2. **Apertura de Caja**: Ingresar monto inicial
3. **Cargar Productos**: Verificar que se cargan desde el backend
4. **Agregar al Carrito**: Seleccionar productos
5. **Procesar Venta**: Confirmar pago
6. **Verificar en Supabase**: Ver venta registrada

## 🔍 Debugging

### Ver Requests en Consola

```typescript
// En api.ts, agregar interceptor
api.interceptors.request.use((config) => {
  console.log('Request:', config.method?.toUpperCase(), config.url, config.data)
  return config
})

api.interceptors.response.use(
  (response) => {
    console.log('Response:', response.status, response.data)
    return response
  },
  (error) => {
    console.error('Error:', error.response?.status, error.response?.data)
    return Promise.reject(error)
  }
)
```

### Verificar Token

```typescript
// En consola del navegador
console.log(localStorage.getItem('access_token'))
```

### Verificar Usuario

```typescript
// En consola del navegador
console.log(JSON.parse(localStorage.getItem('user')))
```

## 📝 Checklist de Integración

- [ ] Backend corriendo en `http://127.0.0.1:8000`
- [ ] Frontend corriendo en `http://localhost:5173`
- [ ] Archivo `.env` configurado en frontend
- [ ] Usuarios creados en Supabase Auth
- [ ] Scripts SQL ejecutados en Supabase
- [ ] Login funciona y retorna token
- [ ] Productos se cargan desde API
- [ ] Venta se registra correctamente
- [ ] Dashboard muestra datos reales
- [ ] Apertura/cierre de caja funciona

## 🎯 Próximos Pasos

1. Reemplazar todos los `localStorage` por llamadas a API
2. Agregar manejo de errores en UI
3. Agregar loading states
4. Implementar refresh de datos
5. Agregar notificaciones toast
6. Implementar paginación en listados
7. Agregar filtros y búsqueda avanzada

## 🆘 Problemas Comunes

### CORS Error
**Solución**: Verificar `CORS_ALLOWED_ORIGINS` en backend `.env`

### 401 Unauthorized
**Solución**: Token expirado o inválido, hacer login nuevamente

### Network Error
**Solución**: Verificar que el backend esté corriendo

### Empty Response
**Solución**: Verificar que los datos existan en Supabase

---

¡Listo! Tu frontend ahora está conectado al backend real. 🎉
