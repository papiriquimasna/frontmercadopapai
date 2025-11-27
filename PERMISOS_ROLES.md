# 🔐 Sistema de Permisos por Roles

## 👥 Roles Disponibles

### 1. **CAJERO** (Usuario Estándar)
Rol predeterminado para usuarios que operan el punto de venta.

### 2. **ADMIN** (Administrador)
Rol con permisos completos para gestión del sistema.

---

## 📋 Comparación de Permisos

| Funcionalidad | Cajero | Admin |
|--------------|--------|-------|
| **Punto de Venta (POS)** | ✅ | ✅ |
| Ver productos | ✅ | ✅ |
| Agregar al carrito | ✅ | ✅ |
| Procesar ventas | ✅ | ✅ |
| **Ventas** | | |
| Ver mis ventas | ✅ | ✅ |
| Ver todas las ventas | ❌ | ✅ |
| Eliminar ventas | ❌ | ✅ |
| Modificar ventas | ❌ | ✅ |
| **Caja** | | |
| Abrir caja propia | ✅ | ✅ |
| Cerrar caja propia | ✅ | ✅ |
| Ver movimientos propios | ✅ | ✅ |
| Ver todos los movimientos | ❌ | ✅ |
| Modificar movimientos | ❌ | ✅ |
| **Productos** | | |
| Ver productos | ✅ | ✅ |
| Crear productos | ❌ | ✅ |
| Editar productos | ❌ | ✅ |
| Eliminar productos | ❌ | ✅ |
| Gestionar inventario | ❌ | ✅ |
| **Categorías** | | |
| Ver categorías | ✅ | ✅ |
| Crear categorías | ❌ | ✅ |
| Editar categorías | ❌ | ✅ |
| Eliminar categorías | ❌ | ✅ |
| **Reportes** | | |
| Ver reportes propios | ✅ | ✅ |
| Ver reportes generales | ❌ | ✅ |
| Exportar reportes | ❌ | ✅ |
| **Configuración** | | |
| Configuración personal | ✅ | ✅ |
| Configuración del sistema | ❌ | ✅ |

---

## 🎯 Funcionalidades por Rol

### 👤 CAJERO

#### ✅ Puede hacer:
1. **Ventas**
   - Registrar ventas en el POS
   - Ver historial de sus propias ventas
   - Imprimir recibos de sus ventas
   - Procesar pagos (Efectivo, Yape, Plin, Tarjeta)

2. **Caja**
   - Abrir su caja al inicio del turno
   - Cerrar su caja al final del turno
   - Ver sus movimientos de caja
   - Registrar ingresos/salidas de su caja

3. **Productos**
   - Ver catálogo completo de productos
   - Buscar productos
   - Filtrar por categorías
   - Escanear códigos de barras

4. **Configuración Personal**
   - Cambiar configuración de impresión
   - Activar/desactivar sonidos
   - Ajustar monto inicial de caja
   - Ver su perfil

#### ❌ NO puede hacer:
- Crear, editar o eliminar productos
- Ver ventas de otros cajeros
- Modificar o eliminar ventas
- Acceder a gestión de inventario
- Ver reportes generales
- Modificar configuración del sistema
- Gestionar usuarios

---

### 👨‍💼 ADMIN

#### ✅ Puede hacer TODO lo del Cajero, MÁS:

1. **Gestión de Productos**
   - Crear nuevos productos
   - Editar productos existentes
   - Eliminar productos
   - Actualizar precios
   - Gestionar stock
   - Subir imágenes de productos

2. **Gestión de Categorías**
   - Crear categorías
   - Editar categorías
   - Eliminar categorías
   - Organizar productos por categoría

3. **Ventas Globales**
   - Ver TODAS las ventas del sistema
   - Ver ventas por cajero
   - Modificar ventas (si es necesario)
   - Eliminar ventas erróneas
   - Exportar reportes de ventas

4. **Caja Global**
   - Ver todas las sesiones de caja
   - Ver movimientos de todos los cajeros
   - Cerrar cajas de otros usuarios (emergencia)
   - Ver arqueos de caja

5. **Reportes Avanzados**
   - Reportes de ventas por período
   - Reportes por cajero
   - Reportes por producto
   - Reportes por categoría
   - Estadísticas generales

6. **Configuración del Sistema**
   - Configurar impresoras
   - Configurar métodos de pago
   - Gestionar usuarios
   - Asignar roles
   - Configurar políticas de seguridad

---

## 🔒 Seguridad (Row Level Security)

### Políticas Implementadas:

#### Ventas (sales_header, sales_detail):
```sql
-- Cajeros solo ven sus propias ventas
-- Admin ve todas las ventas
-- Cajeros solo pueden insertar sus propias ventas
-- Solo Admin puede actualizar/eliminar ventas
```

#### Caja (cash_sessions, cash_movements):
```sql
-- Cajeros solo ven sus propias sesiones y movimientos
-- Admin ve todas las sesiones y movimientos
-- Cajeros solo pueden crear/actualizar sus propias sesiones
-- Solo Admin puede modificar sesiones de otros
```

#### Productos (products):
```sql
-- Todos pueden ver productos activos
-- Solo Admin puede crear/editar/eliminar productos
```

#### Categorías (categories):
```sql
-- Todos pueden ver categorías activas
-- Solo Admin puede modificar categorías
```

---

## 🎨 Diferencias Visuales en la Interfaz

### Menú Lateral:

**Cajero ve:**
- Inicio/POS
- Mis Ventas
- Escanear Código
- Configuración Personal
- Mi Perfil
- Actualizar Datos
- Abrir Caja
- Cerrar Sesión

**Admin ve (adicional):**
- 🟢 Gestión de Inventario (badge "Admin")
- 🟢 Ver Todas las Ventas (badge "Admin")
- 🟢 Reportes Avanzados

### Panel de Configuración:

**Cajero ve:**
- Configuración General (impresión, sonidos, modo oscuro)
- Configuración de Caja (monto inicial)

**Admin ve (adicional):**
- 🟢 Gestión de Productos (badge "Admin")
- 🟢 Administrar Inventario
- 🟢 Ver Reportes

### Panel de Ventas/Pedidos:

**Cajero:**
- Título: "Mis Ventas Recientes"
- Solo ve sus propias ventas

**Admin:**
- Título: "Todas las Ventas"
- Ve ventas de todos los cajeros
- Puede filtrar por cajero

---

## 🚀 Flujo de Trabajo

### Cajero:
```
1. Login → 2. Abrir Caja → 3. Registrar Ventas → 4. Cerrar Caja → 5. Logout
```

### Admin:
```
1. Login → 2. Gestionar Sistema → 3. Ver Reportes → 4. Supervisar Cajeros → 5. Logout
```

---

## 📊 Estadísticas en Perfil

### Cajero ve:
- Mis ventas hoy
- Mi total vendido hoy
- Productos en mi carrito
- Estado de mi caja

### Admin ve:
- Todas las ventas hoy
- Total vendido hoy (todos los cajeros)
- Productos en carrito
- Estado general del sistema

---

## 🔑 Cómo Identificar el Rol

### En la Interfaz:
1. **Avatar**: Muestra inicial del nombre
2. **Perfil**: Badge con rol (verde "Administrador" o azul "Cajero")
3. **Menú Lateral**: Opciones con badge "Admin" solo para administradores
4. **Título de Ventas**: "Mis Ventas" vs "Todas las Ventas"

### En el Código:
```typescript
const isAdmin = currentUser?.role === 'admin';
const isCajero = currentUser?.role === 'cajero';

// Renderizado condicional
{isAdmin && (
  <button>Gestión de Inventario</button>
)}
```

---

## 🛡️ Mejores Prácticas

### Para Cajeros:
1. Siempre abrir caja al inicio del turno
2. Registrar todas las ventas correctamente
3. Cerrar caja al final del turno
4. Verificar el arqueo de caja

### Para Admins:
1. Revisar reportes diariamente
2. Supervisar arqueos de caja
3. Mantener inventario actualizado
4. Gestionar usuarios activos
5. Revisar políticas de seguridad

---

## 📝 Notas Importantes

1. **Cambio de Rol**: Solo un Admin puede cambiar el rol de un usuario
2. **Sesiones**: Cada usuario tiene su propia sesión de caja
3. **Ventas**: Las ventas quedan registradas con el ID del usuario que las realizó
4. **Auditoría**: Todas las acciones quedan registradas en el sistema
5. **Seguridad**: Las políticas RLS se aplican a nivel de base de datos

---

## 🔄 Migración de Datos

Si necesitas cambiar el rol de un usuario:

```sql
-- Cambiar cajero a admin
UPDATE users 
SET role = 'admin' 
WHERE email = 'usuario@ejemplo.com';

-- Cambiar admin a cajero
UPDATE users 
SET role = 'cajero' 
WHERE email = 'usuario@ejemplo.com';
```

---

**¡El sistema está completamente integrado con el backend y diferencia correctamente entre Admin y Cajero!** 🎉
