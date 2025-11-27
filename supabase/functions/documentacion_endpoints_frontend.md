# 📡 Documentación de Edge Functions - POS Verdulería

## 🔐 Autenticación

Todas las Edge Functions requieren autenticación mediante JWT.

**Header requerido:**
```
Authorization: Bearer <JWT_TOKEN>
```

El token se obtiene al hacer login con Supabase Auth.

---

## 1️⃣ Registrar Venta

### Endpoint
```
POST /functions/v1/registrar_venta
```

### Headers
```json
{
  "Authorization": "Bearer <JWT_TOKEN>",
  "Content-Type": "application/json"
}
```

### Body (JSON)
```json
{
  "payment_method": "efectivo",
  "tender_amount": 50.00,
  "items": [
    {
      "product_id": 1,
      "quantity": 1.500,
      "unit_price": 5.20,
      "subtotal": 7.80
    },
    {
      "product_id": 2,
      "quantity": 2.000,
      "unit_price": 2.50,
      "subtotal": 5.00
    }
  ]
}
```

### Parámetros

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `payment_method` | string | ✅ | Método de pago: 'efectivo', 'yape', 'plin', 'tarjeta' |
| `tender_amount` | number | ❌ | Monto entregado (solo para efectivo) |
| `items` | array | ✅ | Array de productos vendidos |
| `items[].product_id` | number | ✅ | ID del producto |
| `items[].quantity` | number | ✅ | Cantidad en kg o unidades |
| `items[].unit_price` | number | ✅ | Precio unitario |
| `items[].subtotal` | number | ✅ | Subtotal (quantity * unit_price) |

### Response Exitoso (200)
```json
{
  "status": "success",
  "sale_id": 123,
  "total": 12.80,
  "change_amount": 37.20,
  "correlativo": "20241121-0001",
  "message": "Venta registrada exitosamente"
}
```

### Errores Posibles

#### 401 - No autenticado
```json
{
  "error": "No authorization header"
}
```

#### 400 - Caja no abierta
```json
{
  "error": "Debe abrir caja antes de registrar ventas",
  "details": "No hay sesión de caja abierta"
}
```

#### 400 - Datos incompletos
```json
{
  "error": "Datos incompletos: payment_method e items son requeridos"
}
```

#### 500 - Error al registrar
```json
{
  "error": "Error al registrar la venta",
  "details": "Stock insuficiente para producto ID 5"
}
```

### Ejemplo con cURL
```bash
curl -X POST \
  'https://tu-proyecto.supabase.co/functions/v1/registrar_venta' \
  -H 'Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...' \
  -H 'Content-Type: application/json' \
  -d '{
    "payment_method": "efectivo",
    "tender_amount": 50.00,
    "items": [
      {
        "product_id": 1,
        "quantity": 1.500,
        "unit_price": 5.20,
        "subtotal": 7.80
      }
    ]
  }'
```

### Ejemplo con JavaScript/TypeScript
```typescript
const response = await fetch(
  'https://tu-proyecto.supabase.co/functions/v1/registrar_venta',
  {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${session.access_token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      payment_method: 'efectivo',
      tender_amount: 50.00,
      items: [
        {
          product_id: 1,
          quantity: 1.500,
          unit_price: 5.20,
          subtotal: 7.80
        }
      ]
    })
  }
)

const data = await response.json()
console.log(data)
```

---

## 2️⃣ Obtener Dashboard de Caja

### Endpoint
```
GET /functions/v1/obtener_dashboard_caja
```

### Headers
```json
{
  "Authorization": "Bearer <JWT_TOKEN>"
}
```

### Body
No requiere body (GET request)

### Response Exitoso (200)

#### Para Cajero:
```json
{
  "status": "success",
  "user": {
    "id": "uuid-del-usuario",
    "name": "Juan Pérez",
    "role": "cajero"
  },
  "dashboard": {
    "total_vendido": 1250.50,
    "numero_ventas": 15,
    "total_efectivo": 800.00,
    "total_yape": 250.50,
    "total_plin": 100.00,
    "total_tarjeta": 100.00,
    "movimientos": [
      {
        "type": "apertura",
        "amount": 100.00,
        "note": "Apertura de caja",
        "created_at": "2024-11-21T08:00:00Z"
      },
      {
        "type": "ingreso",
        "amount": 12.80,
        "note": "Venta #123",
        "created_at": "2024-11-21T09:15:00Z"
      }
    ]
  },
  "all_users": null,
  "message": "Dashboard obtenido exitosamente"
}
```

#### Para Admin (incluye datos de todos los cajeros):
```json
{
  "status": "success",
  "user": {
    "id": "uuid-del-admin",
    "name": "Admin",
    "role": "admin"
  },
  "dashboard": {
    "total_vendido": 1250.50,
    "numero_ventas": 15,
    ...
  },
  "all_users": [
    {
      "cajero_id": "uuid-cajero-1",
      "cajero_name": "Juan Pérez",
      "total_vendido": 500.00,
      "numero_ventas": 8
    },
    {
      "cajero_id": "uuid-cajero-2",
      "cajero_name": "María García",
      "total_vendido": 750.50,
      "numero_ventas": 7
    }
  ],
  "message": "Dashboard obtenido exitosamente"
}
```

### Errores Posibles

#### 401 - No autenticado
```json
{
  "error": "Usuario no autenticado"
}
```

#### 403 - Sin permisos
```json
{
  "error": "No tiene permisos para ver el dashboard"
}
```

### Ejemplo con cURL
```bash
curl -X GET \
  'https://tu-proyecto.supabase.co/functions/v1/obtener_dashboard_caja' \
  -H 'Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
```

### Ejemplo con JavaScript/TypeScript
```typescript
const response = await fetch(
  'https://tu-proyecto.supabase.co/functions/v1/obtener_dashboard_caja',
  {
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${session.access_token}`,
    }
  }
)

const data = await response.json()
console.log(data.dashboard)
```

---

## 3️⃣ Registrar Movimiento de Caja

### Endpoint
```
POST /functions/v1/registrar_movimiento_caja
```

### Headers
```json
{
  "Authorization": "Bearer <JWT_TOKEN>",
  "Content-Type": "application/json"
}
```

### Body (JSON)
```json
{
  "type": "apertura",
  "amount": 100.00,
  "note": "Apertura de caja del turno mañana"
}
```

### Parámetros

| Campo | Tipo | Requerido | Descripción |
|-------|------|-----------|-------------|
| `type` | string | ✅ | Tipo: 'apertura', 'ingreso', 'salida', 'cierre' |
| `amount` | number | ✅ | Monto del movimiento (debe ser positivo) |
| `note` | string | ❌ | Nota o descripción del movimiento |

### Response Exitoso (200)
```json
{
  "status": "success",
  "movement": {
    "id": 456,
    "user_id": "uuid-del-usuario",
    "type": "apertura",
    "amount": 100.00,
    "note": "Apertura de caja del turno mañana",
    "created_at": "2024-11-21T08:00:00Z"
  },
  "balance": {
    "total_vendido": 0.00,
    "numero_ventas": 0,
    "total_efectivo": 0.00,
    "total_yape": 0.00,
    "total_plin": 0.00,
    "total_tarjeta": 0.00
  },
  "message": "Movimiento de apertura registrado exitosamente"
}
```

### Errores Posibles

#### 400 - Tipo inválido
```json
{
  "error": "Tipo de movimiento inválido",
  "valid_types": ["apertura", "ingreso", "salida", "cierre"]
}
```

#### 400 - Caja ya abierta
```json
{
  "error": "Ya existe una sesión de caja abierta",
  "session": {
    "id": 123,
    "opened_at": "2024-11-21T08:00:00Z"
  }
}
```

#### 400 - No hay caja para cerrar
```json
{
  "error": "No hay sesión de caja abierta para cerrar"
}
```

#### 400 - Monto inválido
```json
{
  "error": "El monto debe ser un número positivo"
}
```

### Ejemplo con cURL

#### Apertura de caja:
```bash
curl -X POST \
  'https://tu-proyecto.supabase.co/functions/v1/registrar_movimiento_caja' \
  -H 'Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...' \
  -H 'Content-Type: application/json' \
  -d '{
    "type": "apertura",
    "amount": 100.00,
    "note": "Apertura de caja"
  }'
```

#### Cierre de caja:
```bash
curl -X POST \
  'https://tu-proyecto.supabase.co/functions/v1/registrar_movimiento_caja' \
  -H 'Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...' \
  -H 'Content-Type: application/json' \
  -d '{
    "type": "cierre",
    "amount": 1350.50,
    "note": "Cierre de caja del turno"
  }'
```

### Ejemplo con JavaScript/TypeScript
```typescript
// Apertura de caja
const response = await fetch(
  'https://tu-proyecto.supabase.co/functions/v1/registrar_movimiento_caja',
  {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${session.access_token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      type: 'apertura',
      amount: 100.00,
      note: 'Apertura de caja'
    })
  }
)

const data = await response.json()
console.log(data)
```

---

## 🔒 Seguridad y Permisos

### Roles y Permisos:

| Función | Cajero | Admin |
|---------|--------|-------|
| `registrar_venta` | ✅ | ✅ |
| `obtener_dashboard_caja` | ✅ (solo sus datos) | ✅ (todos los datos) |
| `registrar_movimiento_caja` | ✅ | ✅ |

### Validaciones Automáticas:

1. **JWT válido**: Todas las funciones validan el token
2. **Usuario activo**: Solo usuarios activos pueden usar las funciones
3. **Rol apropiado**: Solo cajeros y admin tienen acceso
4. **Caja abierta**: Las ventas requieren caja abierta
5. **Stock disponible**: Las ventas validan stock antes de registrar

---

## 🧪 Testing

### Herramientas Recomendadas:
- **Postman**: Para pruebas manuales
- **Thunder Client** (VS Code): Extensión ligera
- **curl**: Para scripts automatizados

### Flujo de Prueba Completo:

1. **Login** (obtener JWT)
2. **Abrir caja** (`registrar_movimiento_caja` con type='apertura')
3. **Registrar venta** (`registrar_venta`)
4. **Ver dashboard** (`obtener_dashboard_caja`)
5. **Cerrar caja** (`registrar_movimiento_caja` con type='cierre')

---

## 📝 Notas Importantes

1. **Timezone**: Todas las fechas están en UTC
2. **Decimales**: Los montos usan 2 decimales, las cantidades 3
3. **Correlativo**: Se genera automáticamente en formato YYYYMMDD-NNNN
4. **Stock**: Se actualiza automáticamente al registrar ventas
5. **RLS**: Las políticas de seguridad se aplican automáticamente

---

## 🆘 Soporte

Para problemas o dudas:
1. Revisar logs en Supabase Dashboard
2. Verificar que el JWT sea válido
3. Confirmar que el usuario tenga el rol correcto
4. Validar que la caja esté abierta (para ventas)

---

**Versión:** 1.0.0  
**Fecha:** 21/11/2025  
**Proyecto:** POS Verdulería - Sala A Backend
