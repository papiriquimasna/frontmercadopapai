# Guía de Instalación - Backend POS Verdulería

## Paso 1: Configurar Supabase

### 1.1 Crear Proyecto en Supabase
1. Ve a [https://supabase.com](https://supabase.com)
2. Crea una cuenta o inicia sesión
3. Crea un nuevo proyecto
4. Guarda las credenciales:
   - URL del proyecto
   - Anon key
   - Service role key
   - Contraseña de la base de datos

### 1.2 Ejecutar Scripts SQL
En el SQL Editor de Supabase, ejecuta los scripts en este orden:

```sql
-- 1. Crear tablas
\i sql/001_create_tables.sql

-- 2. Agregar constraints e índices
\i sql/002_add_constraints.sql

-- 3. Crear funciones
\i sql/003_functions.sql

-- 4. Crear triggers
\i sql/004_triggers.sql

-- 5. Aplicar RLS
\i sql/005_rls_policies.sql

-- 6. Insertar datos de prueba
\i sql/006_seed.sql
```

O copia y pega el contenido de cada archivo manualmente en el SQL Editor.

### 1.3 Crear Usuarios en Supabase Auth

Ve a Authentication > Users y crea:

**Usuario Admin:**
- Email: admin@verduleria.com
- Password: Admin123!
- Confirmar email automáticamente

**Usuarios Cajeros:**
- Email: cajero1@verduleria.com
- Password: Cajero123!

- Email: cajero2@verduleria.com
- Password: Cajero123!

### 1.4 Vincular Usuarios con Perfiles

Después de crear los usuarios en Auth, obtén sus UUIDs y ejecuta:

```sql
-- Reemplaza los UUIDs con los reales de Supabase Auth
INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
('uuid-del-admin', 'admin@verduleria.com', 'Administrador Principal', 'admin', true),
('uuid-del-cajero1', 'cajero1@verduleria.com', 'Juan Pérez', 'cajero', true),
('uuid-del-cajero2', 'cajero2@verduleria.com', 'María García', 'cajero', true);
```

## Paso 2: Configurar Backend Django

### 2.1 Requisitos Previos
- Python 3.10 o superior
- pip
- virtualenv (recomendado)

### 2.2 Crear Entorno Virtual

**Windows:**
```cmd
cd backend
python -m venv venv
venv\Scripts\activate
```

**Linux/Mac:**
```bash
cd backend
python3 -m venv venv
source venv/bin/activate
```

### 2.3 Instalar Dependencias

```bash
pip install -r requirements.txt
```

### 2.4 Configurar Variables de Entorno

Crea un archivo `.env` en la carpeta `backend/`:

```env
# Supabase
SUPABASE_URL=https://tu-proyecto.supabase.co
SUPABASE_ANON_KEY=tu_anon_key_aqui
SUPABASE_SERVICE_KEY=tu_service_role_key_aqui

# Django
SECRET_KEY=tu-django-secret-key-super-segura-cambiar-en-produccion
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1

# Database (Supabase PostgreSQL)
DB_NAME=postgres
DB_USER=postgres
DB_PASSWORD=tu_password_de_supabase
DB_HOST=db.tu-proyecto.supabase.co
DB_PORT=5432

# CORS
CORS_ALLOWED_ORIGINS=http://localhost:5173,http://localhost:3000
```

**Cómo obtener las credenciales de Supabase:**

1. **SUPABASE_URL**: Settings > API > Project URL
2. **SUPABASE_ANON_KEY**: Settings > API > Project API keys > anon public
3. **SUPABASE_SERVICE_KEY**: Settings > API > Project API keys > service_role (¡Mantener secreto!)
4. **DB_PASSWORD**: La contraseña que pusiste al crear el proyecto
5. **DB_HOST**: Settings > Database > Connection string > Host

### 2.5 Generar SECRET_KEY de Django

```python
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

Copia el resultado y pégalo en `.env` como `SECRET_KEY`.

### 2.6 Verificar Conexión a Base de Datos

```bash
python manage.py dbshell
```

Si se conecta correctamente, verás el prompt de PostgreSQL. Escribe `\q` para salir.

### 2.7 Ejecutar Migraciones (Opcional)

Como usamos `managed = False` en los modelos, Django no gestiona las tablas, pero puedes ejecutar:

```bash
python manage.py migrate
```

Esto creará las tablas de Django (auth, sessions, etc.) pero no afectará nuestras tablas de Supabase.

### 2.8 Iniciar Servidor de Desarrollo

```bash
python manage.py runserver
```

El servidor estará disponible en: `http://127.0.0.1:8000`

## Paso 3: Probar el Backend

### 3.1 Probar Login

```bash
curl -X POST http://127.0.0.1:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@verduleria.com",
    "password": "Admin123!"
  }'
```

Deberías recibir:
```json
{
  "access_token": "eyJ...",
  "refresh_token": "...",
  "user": {
    "id": "...",
    "email": "admin@verduleria.com",
    "role": "admin",
    ...
  }
}
```

### 3.2 Probar Endpoints Protegidos

Guarda el `access_token` y úsalo en las siguientes peticiones:

```bash
# Listar productos
curl http://127.0.0.1:8000/api/products/ \
  -H "Authorization: Bearer TU_ACCESS_TOKEN"

# Obtener dashboard de caja
curl http://127.0.0.1:8000/api/cash/sessions/dashboard/ \
  -H "Authorization: Bearer TU_ACCESS_TOKEN"
```

### 3.3 Probar Registro de Venta

```bash
curl -X POST http://127.0.0.1:8000/api/sales/registrar_venta/ \
  -H "Authorization: Bearer TU_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "efectivo",
    "tender_amount": 20.00,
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

## Paso 4: Conectar con Frontend

### 4.1 Configurar Frontend

En tu proyecto frontend, crea un archivo `.env`:

```env
VITE_API_URL=http://127.0.0.1:8000/api
VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
VITE_SUPABASE_ANON_KEY=tu_anon_key_aqui
```

### 4.2 Instalar Cliente de Supabase (si no está)

```bash
npm install @supabase/supabase-js
```

### 4.3 Ejemplo de Integración

```typescript
// src/lib/supabase.ts
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY

export const supabase = createClient(supabaseUrl, supabaseAnonKey)

// src/lib/api.ts
const API_URL = import.meta.env.VITE_API_URL

export async function login(email: string, password: string) {
  const response = await fetch(`${API_URL}/auth/login/`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password })
  })
  return response.json()
}

export async function getProducts(token: string) {
  const response = await fetch(`${API_URL}/products/`, {
    headers: { 'Authorization': `Bearer ${token}` }
  })
  return response.json()
}
```

## Troubleshooting

### Error: "relation does not exist"
- Verifica que ejecutaste todos los scripts SQL en Supabase
- Revisa que los nombres de las tablas coincidan

### Error: "authentication failed"
- Verifica las credenciales en `.env`
- Asegúrate de que el usuario existe en Supabase Auth Y en la tabla users

### Error: "CORS policy"
- Agrega el origen del frontend a `CORS_ALLOWED_ORIGINS` en `.env`
- Reinicia el servidor Django

### Error: "connection refused"
- Verifica que el servidor Django esté corriendo
- Revisa el puerto (por defecto 8000)

## Endpoints Disponibles

### Autenticación
- `POST /api/auth/login/` - Login
- `POST /api/auth/register/` - Registro
- `POST /api/auth/logout/` - Logout
- `GET /api/auth/me/` - Usuario actual

### Productos
- `GET /api/products/` - Listar productos
- `GET /api/products/{id}/` - Detalle producto
- `POST /api/products/` - Crear producto (admin)
- `PUT /api/products/{id}/` - Actualizar producto (admin)
- `GET /api/products/low_stock/` - Productos con stock bajo

### Ventas
- `GET /api/sales/` - Listar ventas
- `GET /api/sales/{id}/` - Detalle venta
- `POST /api/sales/registrar_venta/` - Registrar venta
- `GET /api/sales/estadisticas/` - Estadísticas
- `GET /api/sales/productos_mas_vendidos/` - Top productos

### Caja
- `POST /api/cash/sessions/abrir_caja/` - Abrir caja
- `POST /api/cash/sessions/cerrar_caja/` - Cerrar caja
- `GET /api/cash/sessions/validar_apertura/` - Validar apertura
- `GET /api/cash/sessions/dashboard/` - Dashboard de caja
- `POST /api/cash/sessions/registrar_movimiento/` - Registrar movimiento

## Próximos Pasos

1. Implementar Edge Functions en Supabase (Módulo 4)
2. Agregar tests unitarios
3. Configurar CI/CD
4. Desplegar en producción
5. Implementar caché con Redis
6. Agregar logs y monitoreo
