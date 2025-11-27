# 🔄 Cambios Necesarios en DashboardLayout

## Resumen de Cambios:

1. ✅ Cargar productos desde Supabase (no localStorage)
2. ✅ Cargar categorías desde Supabase
3. ✅ Registrar ventas en Supabase
4. ✅ Validar apertura de caja
5. ✅ Agregar método de pago Yape
6. ✅ Actualizar stock automáticamente

## Cambios Principales:

### 1. Importar API
```typescript
import { productsAPI, categoriesAPI, salesAPI, cajaAPI, authAPI } from '../lib/api';
```

### 2. Cargar Productos desde Supabase
```typescript
const [products, setProducts] = useState<Product[]>([]);
const [loading, setLoading] = useState(true);

useEffect(() => {
  loadProducts();
  loadCategories();
  checkCashSession();
}, []);

const loadProducts = async () => {
  try {
    const data = await productsAPI.getAll();
    setProducts(data.map(p => ({
      id: p.id,
      name: p.name,
      price: Number(p.price),
      unit: p.unit,
      category: p.category?.name || '',
      image: p.image_url || ''
    })));
  } catch (error) {
    console.error('Error cargando productos:', error);
  } finally {
    setLoading(false);
  }
};
```

### 3. Registrar Venta en Supabase
```typescript
const handleValidateSale = async () => {
  try {
    const items = cart.map(item => ({
      product_id: item.product.id,
      quantity: item.qty,
      unit_price: item.product.price,
      subtotal: item.product.price * item.qty
    }));

    await salesAPI.registrarVenta({
      payment_method: paymentMethod,
      tender_amount: parseFloat(tenderAmount) || undefined,
      items
    });

    setView('receipt');
    setTimeout(() => handleNewOrder(), 3000);
  } catch (error: any) {
    alert(error.message || 'Error al registrar venta');
  }
};
```

### 4. Agregar Yape como método de pago
```typescript
const paymentMethods = [
  { id: 'efectivo', name: 'Efectivo', icon: <Banknote size={24} /> },
  { id: 'yape', name: 'Yape', icon: <Smartphone size={24} /> },
  { id: 'plin', name: 'Plin', icon: <Smartphone size={24} /> },
  { id: 'tarjeta', name: 'Tarjeta', icon: <CreditCard size={24} /> },
];
```

## Archivos Afectados:
- `src/components/DashboardLayout.tsx` - Conectar con Supabase
- `src/lib/api.ts` - Ya está listo ✅
- `src/lib/supabase.ts` - Ya está listo ✅

## Próximos Pasos:
1. Ejecutar script de imágenes en Supabase
2. Actualizar DashboardLayout con los cambios
3. Probar el flujo completo

