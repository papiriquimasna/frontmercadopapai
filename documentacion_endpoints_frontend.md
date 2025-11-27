# 📡 Documentación de Edge Functions - POS Verdulería

## Información General

Todas las Edge Functions requieren autenticación mediante JWT en el header `Authorization`.

**Base URL**: `https://[tu-proyecto].supabase.co/functions/v1/`

**Headers requeridos**:
```
Authorization: Bearer [tu_jwt_token]
Content-Type: application/json
```

---

## 1. Registrar Venta

### Endpoint
```
POST /registrar-venta
```

### Descripción
Registra una venta completa con sus detalles. Valida que el usuario tenga caja abierta antes de procesar.

### Headers
```json
{
  "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "Content-Type": "application/json"
}
```

### Body (JSON)
```json
{
  "payment_method": "efectivo",
  "tender_amount": 10.00,
  "items": [
    {
      "product_id": 1,
      "quantity": 1.500,
      "unit_price": 5.20,
      "subtotal": 7.80
    },
    {
      "product_id": 2,
      "quantity": 1.000,
      "unit_price": 2.50,
      "subtotal": 2.50
    }
  ]
}
```

### Parámetros

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `payment_method` | string | Sí | Método de pago: 'efectivo', 'yape', 'plin', 'tarjeta' |
| `tender_amount` | number | No | Monto entregado (solo para efectivo) |
| `items` | array | Sí | Lista de productos vendidos |
| `items[].product_id` | number | Sí | ID del producto |
| `items[].quantity` | number | Sí | Cantidad en kg o unidades |
| `items[].unit_price` | number | Sí | Precio unitario |
| `items[].subtotal` | number | Sí | Subtotal del item |

### Response Exitoso (200)
```json
{
  "status": "success",
  "message": "Venta registrada exitosamente",
  "data": {
    "sale_id": 123,
    "total": 10.30,
    "change_amount": 0.00,
    "correlativo": "20251121-0001",
    "status": "success",
    "message": "Venta registrada"
  }
}
```

### Errores Posibles

#### 401 - No autorizado
```json
{
  "error": "No autorizado. Token inválido o expirado."
}
```

#### 400 - Datos incompletos
```json
{
  "error": "Datos incompletos. Se requiere payment_method e items."
}
```

#### 400 - Sin caja abierta
```json
{
  "error": "No hay caja abierta. Debe abrir caja antes de registrar ventas."
}
```

#### 500 - Error del servidor
```json
{
  "error": "Error al registrar venta: [mensaje de error]"
}
```

### Ejemplo de uso (JavaScript)
```javascript
const registrarVenta = async (paymentMethod, items, tenderAmount = null) => {
  const token = localStorage.getItem('access_token');
  
  const response = await fetch(
    'https://tu-proyecto.supabase.co/functions/v1/registrar-venta',
    {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        payment_method: paymentMethod,
        tender_amount: tenderAmount,
        items: items,
      }),
    }
  );
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.error || 'Error al registrar venta');
  }
  
  return data;
};
```

---

## 2. Obtener Dashboard de Caja

### Endpoint
```
GET /obtener-dashboard-caja
```

### Descripción
Obtiene el resumen de caja del usuario autenticado para el día actual.

### Headers
```json
{
  "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "Content-Type": "application/json"
}
```

### Body
No requiere body (GET request)

### Response Exitoso (200)
```json
{
  "status": "success",
  "data": {
    "usuario": {
      "id": 1,
      "nombre": "Cajero",
      "email": "cajero@yappita.com",
      "rol": "cajero"
    },
    "resumen": {
      "total_vendido": 150.50,
      "numero_ventas": 12
    },
    "total_por_metodo": {
      "efectivo": 80.00,
      "yape": 50.50,
      "plin": 20.00
    },
    "movimientos": [
      {
        "id": 1,
        "type": "apertura",
        "amount": 100.00,
        "note": "Apertura de caja",
        "created_at": "2025-11-21T08:00:00Z"
      },
      {
        "id": 2,
        "type": "ingreso",
        "amount": 50.50,
        "note": "Venta 20251121-0001",
        "created_at": "2025-11-21T09:15:00Z"
      }
    ]
  }
}
```

### Errores Posibles

#### 401 - No autorizado
```json
{
  "error": "No autorizado. Token inválido o expirado."
}
```

#### 404 - Usuario no encontrado
```json
{
  "error": "Usuario no encontrado en la base de datos."
}
```

#### 500 - Error del servidor
```json
{
  "error": "Error al obtener dashboard: [mensaje de error]"
}
```

### Ejemplo de uso (JavaScript)
```javascript
const obtenerDashboard = async () => {
  const token = localStorage.getItem('access_token');
  
  const response = await fetch(
    'https://tu-proyecto.supabase.co/functions/v1/obtener-dashboard-caja',
    {
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
    }
  );
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.error || 'Error al obtener dashboard');
  }
  
  return data;
};
```

---

## 3. Registrar Movimiento de Caja

### Endpoint
```
POST /registrar-movimiento-caja
```

### Descripción
Registra un movimiento de caja (apertura, ingreso, salida, cierre).

### Headers
```json
{
  "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "Content-Type": "application/json"
}
```

### Body (JSON)
```json
{
  "type": "apertura",
  "amount": 100.00,
  "note": "Apertura de caja del día"
}
```

### Parámetros

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `type` | string | Sí | Tipo: 'apertura', 'ingreso', 'salida', 'cierre' |
| `amount` | number | Sí | Monto del movimiento (>= 0) |
| `note` | string | No | Nota o descripción del movimiento |

### Response Exitoso (200)
```json
{
  "status": "success",
  "message": "Movimiento de apertura registrado exitosamente",
  "data": {
    "movimiento": {
      "id": 1,
      "user_id": 1,
      "type": "apertura",
      "amount": 100.00,
      "note": "Apertura de caja del día",
      "created_at": "2025-11-21T08:00:00Z"
    },
    "balance_actual": 100.00
  }
}
```

### Errores Posibles

#### 401 - No autorizado
```json
{
  "error": "No autorizado. Token inválido o expirado."
}
```

#### 400 - Datos incompletos
```json
{
  "error": "Datos incompletos. Se requiere type y amount."
}
```

#### 400 - Tipo inválido
```json
{
  "error": "Tipo de movimiento inválido. Debe ser uno de: apertura, ingreso, salida, cierre"
}
```

#### 400 - Monto inválido
```json
{
  "error": "El monto debe ser mayor o igual a 0."
}
```

#### 400 - Caja ya abierta
```json
{
  "error": "Ya existe una caja abierta. Debe cerrarla antes de abrir otra."
}
```

#### 500 - Error del servidor
```json
{
  "error": "Error al registrar movimiento: [mensaje de error]"
}
```

### Ejemplo de uso (JavaScript)
```javascript
const registrarMovimiento = async (type, amount, note = '') => {
  const token = localStorage.getItem('access_token');
  
  const response = await fetch(
    'https://tu-proyecto.supabase.co/functions/v1/registrar-movimiento-caja',
    {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        type: type,
        amount: amount,
        note: note,
      }),
    }
  );
  
  const data = await response.json();
  
  if (!response.ok) {
    throw new Error(data.error || 'Error al registrar movimiento');
  }
  
  return data;
};
```

---

## Códigos de Estado HTTP

| Código | Significado |
|--------|-------------|
| 200 | Operación exitosa |
| 400 | Solicitud incorrecta (datos inválidos) |
| 401 | No autorizado (token inválido o expirado) |
| 404 | Recurso no encontrado |
| 500 | Error interno del servidor |

---

## Notas Importantes

1. **Autenticación**: Todas las funciones requieren un JWT válido obtenido del login de Supabase Auth.

2. **CORS**: Las funciones están configuradas para aceptar requests desde cualquier origen (`*`). En producción, deberías restringir esto.

3. **RLS**: Las funciones respetan las políticas de Row Level Security configuradas en Supabase.

4. **Validaciones**: Todas las funciones validan:
   - Token JWT válido
   - Usuario existe en la tabla `users`
   - Datos requeridos presentes
   - Tipos de datos correctos

5. **Manejo de Errores**: Siempre verifica el código de estado HTTP y el campo `error` en la respuesta.

---

## Testing

### Con curl

```bash
# Registrar venta
curl -X POST https://tu-proyecto.supabase.co/functions/v1/registrar-venta \
  -H "Authorization: Bearer TU_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "efectivo",
    "tender_amount": 10.00,
    "items": [
      {
        "product_id": 1,
        "quantity": 1.500,
        "unit_price": 5.20,
        "subtotal": 7.80
      }
    ]
  }'

# Obtener dashboard
curl -X GET https://tu-proyecto.supabase.co/functions/v1/obtener-dashboard-caja \
  -H "Authorization: Bearer TU_TOKEN"

# Registrar movimiento
curl -X POST https://tu-proyecto.supabase.co/functions/v1/registrar-movimiento-caja \
  -H "Authorization: Bearer TU_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "apertura",
    "amount": 100.00,
    "note": "Apertura de caja"
  }'
```

---

## Despliegue

Para desplegar las Edge Functions en Supabase:

```bash
# Instalar Supabase CLI
npm install -g supabase

# Login
supabase login

# Link al proyecto
supabase link --project-ref tu-proyecto-ref

# Desplegar todas las funciones
supabase functions deploy registrar-venta
supabase functions deploy obtener-dashboard-caja
supabase functions deploy registrar-movimiento-caja
```

---

## Soporte

Para problemas o dudas:
1. Revisa los logs en Supabase Dashboard → Edge Functions
2. Verifica que el token JWT sea válido
3. Confirma que las tablas y funciones SQL existan en la base de datos
