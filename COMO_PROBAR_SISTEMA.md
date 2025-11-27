# 🧪 Cómo Probar el Sistema Completo

## 🚀 Inicio Rápido

### 1. Configurar Backend (Supabase)

```bash
# 1. Ir a la carpeta backend
cd backend

# 2. Ejecutar todos los scripts SQL en Supabase
# Copiar y pegar en el SQL Editor de Supabase en este orden:
# - 000_limpiar_todo.sql (opcional, solo si quieres empezar de cero)
# - 001_create_tables.sql
# - 002_add_constraints.sql
# - 003_functions.sql
# - 004_triggers.sql
# - 005_rls_policies.sql
# - 006_seed.sql (datos de prueba)
```

### 2. Configurar Frontend

```bash
# 1. Crear archivo .env en la raíz del proyecto
VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
VITE_SUPABASE_ANON_KEY=tu-anon-key

# 2. Instalar dependencias
npm install

# 3. Iniciar servidor de desarrollo
npm run dev
```

---

## 👥 Usuarios de Prueba

### Crear Usuarios:

#### Opción A: Desde el Frontend
1. Ir a la página de registro
2. Crear usuario con email y contraseña
3. El rol será "cajero" por defecto

#### Opción B: Desde Supabase SQL
```sql
-- Crear usuario Admin
INSERT INTO auth.users (email, encrypted_password, email_confirmed_at)
VALUES ('admin@yappita.com', crypt('admin123', gen_salt('bf')), NOW());

-- Vincular con tabla users
INSERT INTO users (auth_user_id, email, full_name, role, is_active)
VALUES (
  (SELECT id FROM auth.users WHERE email = 'admin@yappita.com'),
  'admin@yappita.com',
  'Administrador',
  'admin',
  true
);

-- Crear usuario Cajero
INSERT INTO auth.users (email, encrypted_password, email_confirmed_at)
VALUES ('cajero@yappita.com', crypt('cajero123', gen_salt('bf')), NOW());

INSERT INTO users (auth_user_id, email, full_name, role, is_active)
VALUES (
  (SELECT id FROM auth.users WHERE email = 'cajero@yappita.com'),
  'cajero@yappita.com',
  'Juan Pérez',
  'cajero',
  true
);
```

---

## 🧪 Casos de Prueba

### 1. **Prueba de Login**

#### Como Cajero:
```
Email: cajero@yappita.com
Password: cajero123
```

**Verificar:**
- ✅ Login exitoso
- ✅ Redirige a dashboard
- ✅ Muestra modal de apertura de caja
- ✅ Avatar muestra inicial del nombre
- ✅ Rol muestra "Cajero"

#### Como Admin:
```
Email: admin@yappita.com
Password: admin123
```

**Verificar:**
- ✅ Login exitoso
- ✅ Redirige a dashboard
- ✅ Muestra modal de apertura de caja
- ✅ Avatar muestra inicial del nombre
- ✅ Rol muestra "Administrador"
- ✅ Opciones adicionales en menú (badge "Admin")

---

### 2. **Prueba de Apertura de Caja**

**Pasos:**
1. Login con cualquier usuario
2. Aparece modal de apertura
3. Ingresar monto inicial (ej: 100.00)
4. Agregar nota opcional
5. Click en "Abrir Caja"

**Verificar:**
- ✅ Modal se cierra
- ✅ Estado cambia a "Caja Abierta" (indicador verde)
- ✅ Se puede comenzar a vender
- ✅ Registro en tabla `cash_sessions`
- ✅ Registro en tabla `cash_movements`

**SQL para verificar:**
```sql
SELECT * FROM cash_sessions WHERE user_id = [tu_user_id] ORDER BY opened_at DESC LIMIT 1;
SELECT * FROM cash_movements WHERE user_id = [tu_user_id] ORDER BY created_at DESC LIMIT 5;
```

---

### 3. **Prueba de Venta Completa**

**Pasos:**
1. Buscar producto "Manzana"
2. Click en el producto
3. Ingresar cantidad: 2.5
4. Click en "Agregar"
5. Buscar producto "Plátano"
6. Click en el producto
7. Ingresar cantidad: 1.0
8. Click en "Agregar"
9. Verificar carrito muestra 2 productos
10. Click en "Pago"
11. Seleccionar método: "Efectivo"
12. Ingresar monto: 50.00
13. Click en "Validar"

**Verificar:**
- ✅ Productos se agregan al carrito
- ✅ Total se calcula correctamente
- ✅ Vista de pago muestra total
- ✅ Calcula vuelto correctamente
- ✅ Venta se registra en base de datos
- ✅ Muestra recibo
- ✅ Carrito se limpia
- ✅ Número de orden se incrementa

**SQL para verificar:**
```sql
-- Ver última venta
SELECT * FROM sales_header ORDER BY created_at DESC LIMIT 1;

-- Ver detalles de la venta
SELECT sd.*, p.name 
FROM sales_detail sd
JOIN products p ON sd.product_id = p.id
WHERE sd.sale_id = [id_de_la_venta];

-- Ver movimiento de caja
SELECT * FROM cash_movements 
WHERE type = 'ingreso' 
ORDER BY created_at DESC LIMIT 1;
```

---

### 4. **Prueba de Teclado Numérico**

**Pasos:**
1. Agregar producto "Tomate" al carrito
2. Click en botón "3" del teclado
3. Verificar cantidad aumenta a 4.0 (1 + 3)
4. Click en botón "," (coma)
5. Verificar cantidad aumenta a 4.5
6. Click en botón "Ctd."
7. Ingresar 10 en el prompt
8. Verificar cantidad cambia a 10.0
9. Click en botón "%" 
10. Ingresar 10 (descuento)
11. Verificar muestra precio con descuento
12. Click en botón Delete
13. Verificar producto se elimina

**Verificar:**
- ✅ Botones numéricos agregan cantidad
- ✅ Botón "," agrega 0.5
- ✅ Botón "Ctd." permite cantidad personalizada
- ✅ Botón "%" calcula descuento
- ✅ Botón Delete elimina producto

---

### 5. **Prueba de Botón "+" (Producto Aleatorio)**

**Pasos:**
1. Click en botón "+" en el header
2. Observar notificación verde
3. Verificar producto se agrega al carrito
4. Click en "+" varias veces

**Verificar:**
- ✅ Agrega producto aleatorio
- ✅ Cantidad aleatoria (0.5 - 3)
- ✅ Notificación muestra nombre y cantidad
- ✅ Notificación desaparece después de 2 segundos

---

### 6. **Prueba de Panel de Ventas**

#### Como Cajero:
**Pasos:**
1. Click en "Pedidos" en header
2. Esperar carga
3. Observar lista de ventas

**Verificar:**
- ✅ Título: "Mis Ventas Recientes"
- ✅ Solo muestra ventas del cajero actual
- ✅ Muestra fecha, productos, total
- ✅ Click en venta muestra detalles
- ✅ Botón imprimir funciona

#### Como Admin:
**Pasos:**
1. Click en "Ventas" en header
2. Esperar carga
3. Observar lista de ventas

**Verificar:**
- ✅ Título: "Todas las Ventas"
- ✅ Muestra ventas de TODOS los cajeros
- ✅ Puede ver detalles de cualquier venta

---

### 7. **Prueba de Perfil de Usuario**

**Pasos:**
1. Click en avatar (letra en círculo)
2. Observar perfil

**Verificar:**
- ✅ Muestra nombre completo
- ✅ Muestra email
- ✅ Muestra rol con badge de color
- ✅ Estadísticas en tiempo real:
  - Ventas hoy (número correcto)
  - Total vendido hoy (monto correcto)
  - Productos en carrito (actualizado)
  - Estado de caja (correcto)
- ✅ Click en estadísticas muestra detalles
- ✅ Botón "Editar Perfil" funciona
- ✅ Botón "Configuración" abre panel

---

### 8. **Prueba de Menú Lateral**

**Pasos:**
1. Click en botón ☰ (hamburguesa)
2. Observar menú

**Verificar:**
- ✅ Muestra info del usuario
- ✅ Muestra productos en carrito (tiempo real)
- ✅ Muestra total del carrito (tiempo real)
- ✅ Opciones de navegación funcionan
- ✅ Badge "Admin" solo para admin
- ✅ Botón "Actualizar Datos" funciona
- ✅ Botón "Abrir Caja" deshabilitado si ya está abierta
- ✅ Botón "Cerrar Sesión" pide confirmación

---

### 9. **Prueba de Configuración**

**Pasos:**
1. Click en botón ⚙️ en header
2. Observar panel de configuración

**Verificar:**
- ✅ Checkboxes funcionan
- ✅ Input de monto inicial editable
- ✅ Botones rápidos (S/. 50, 100, 200) funcionan
- ✅ Botón "Restaurar" funciona
- ✅ Botón "Guardar" muestra confirmación

#### Como Admin (adicional):
**Verificar:**
- ✅ Sección "Gestión de Productos" visible
- ✅ Badge "Admin" en título
- ✅ Botón "Administrar Inventario" funciona
- ✅ Botón "Ver Reportes" funciona

---

### 10. **Prueba de Escáner de Código de Barras**

**Pasos:**
1. Click en botón 📷 en header
2. Ingresar ID de producto (ej: 1)
3. Click en "Buscar Producto"

**Verificar:**
- ✅ Modal se abre
- ✅ Input funciona
- ✅ Busca producto por ID
- ✅ Si encuentra, agrega al carrito
- ✅ Si no encuentra, muestra alerta
- ✅ Modal se cierra después de agregar

---

### 11. **Prueba de Cierre de Caja**

**Pasos:**
1. Realizar varias ventas
2. Click en menú lateral
3. Click en "Cerrar Caja" (si está implementado)
4. O usar función SQL:

```sql
SELECT fn_cerrar_caja(
  [session_id],
  [monto_final],
  'Cierre de turno'
);
```

**Verificar:**
- ✅ Calcula monto esperado
- ✅ Calcula diferencia
- ✅ Actualiza sesión
- ✅ Registra movimiento de cierre
- ✅ Estado cambia a "Caja Cerrada"

---

### 12. **Prueba de Permisos (RLS)**

#### Como Cajero:
**Intentar:**
1. Ver ventas de otro cajero (SQL)
2. Modificar productos (SQL)
3. Acceder a gestión de inventario (UI)

**Verificar:**
- ✅ No puede ver ventas de otros
- ✅ No puede modificar productos
- ✅ No ve opciones de admin en UI

#### Como Admin:
**Intentar:**
1. Ver todas las ventas (SQL)
2. Modificar productos (SQL)
3. Acceder a gestión de inventario (UI)

**Verificar:**
- ✅ Puede ver todas las ventas
- ✅ Puede modificar productos
- ✅ Ve opciones de admin en UI

---

## 🐛 Problemas Comunes

### 1. "Sesión expirada"
**Solución:** Hacer logout y login nuevamente

### 2. "Caja cerrada"
**Solución:** Abrir caja desde el modal

### 3. "Error al cargar productos"
**Solución:** 
- Verificar conexión a Supabase
- Verificar que se ejecutaron los scripts SQL
- Verificar variables de entorno

### 4. "No se puede registrar venta"
**Solución:**
- Verificar que la caja esté abierta
- Verificar que haya productos en el carrito
- Verificar logs en consola

---

## 📊 Verificación en Base de Datos

### Consultas Útiles:

```sql
-- Ver todos los usuarios
SELECT * FROM users;

-- Ver sesiones de caja abiertas
SELECT * FROM cash_sessions WHERE status = 'open';

-- Ver últimas 10 ventas
SELECT sh.*, u.full_name as cajero
FROM sales_header sh
JOIN users u ON sh.user_id = u.id
ORDER BY sh.created_at DESC
LIMIT 10;

-- Ver productos más vendidos
SELECT p.name, SUM(sd.quantity) as total_vendido
FROM sales_detail sd
JOIN products p ON sd.product_id = p.id
GROUP BY p.name
ORDER BY total_vendido DESC
LIMIT 10;

-- Ver total vendido por cajero
SELECT u.full_name, COUNT(sh.id) as ventas, SUM(sh.total) as total
FROM sales_header sh
JOIN users u ON sh.user_id = u.id
GROUP BY u.full_name
ORDER BY total DESC;
```

---

## ✅ Checklist Final

- [ ] Backend configurado en Supabase
- [ ] Scripts SQL ejecutados
- [ ] Variables de entorno configuradas
- [ ] Frontend corriendo en localhost
- [ ] Usuario cajero creado y probado
- [ ] Usuario admin creado y probado
- [ ] Apertura de caja funciona
- [ ] Registro de ventas funciona
- [ ] Teclado numérico funciona
- [ ] Botón "+" funciona
- [ ] Panel de ventas funciona
- [ ] Perfil de usuario funciona
- [ ] Menú lateral funciona
- [ ] Configuración funciona
- [ ] Escáner funciona
- [ ] Permisos RLS funcionan
- [ ] Estadísticas en tiempo real funcionan

---

**¡Sistema listo para producción!** 🎉
