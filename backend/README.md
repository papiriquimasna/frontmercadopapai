# Backend POS Verdulería - Django REST Framework + Supabase

## Descripción
Backend completo para el sistema POS de verdulería usando Django REST Framework con Supabase PostgreSQL como base de datos.

## Stack Tecnológico
- **Framework**: Django REST Framework
- **Base de Datos**: Supabase PostgreSQL
- **Autenticación**: Supabase Auth + JWT
- **Python**: 3.10+

## Estructura del Proyecto
```
backend/
├── sql/                    # Scripts SQL para Supabase
│   ├── 001_create_tables.sql
│   ├── 002_add_constraints.sql
│   ├── 003_functions.sql
│   ├── 004_triggers.sql
│   ├── 005_rls_policies.sql
│   └── 006_seed.sql
├── pos_api/               # Proyecto Django
│   ├── settings.py
│   ├── urls.py
│   └── wsgi.py
├── apps/
│   ├── products/          # App de productos
│   ├── sales/             # App de ventas
│   ├── cash/              # App de caja
│   └── users/             # App de usuarios
├── requirements.txt
└── manage.py
```

## Instalación

### 1. Configurar Supabase
Ejecuta los scripts SQL en orden en el SQL Editor de Supabase:
```bash
001_create_tables.sql
002_add_constraints.sql
003_functions.sql
004_triggers.sql
005_rls_policies.sql
006_seed.sql
```

### 2. Instalar dependencias Python
```bash
cd backend
python -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### 3. Configurar variables de entorno
Crea un archivo `.env`:
```
SUPABASE_URL=tu_url_de_supabase
SUPABASE_KEY=tu_anon_key
SUPABASE_SERVICE_KEY=tu_service_role_key
SECRET_KEY=tu_django_secret_key
DEBUG=True
```

### 4. Ejecutar migraciones y servidor
```bash
python manage.py migrate
python manage.py runserver
```

## Endpoints Principales

### Autenticación
- `POST /api/auth/login/` - Login
- `POST /api/auth/register/` - Registro
- `POST /api/auth/logout/` - Logout

### Productos
- `GET /api/products/` - Listar productos
- `POST /api/products/` - Crear producto
- `GET /api/products/{id}/` - Detalle producto
- `PUT /api/products/{id}/` - Actualizar producto
- `DELETE /api/products/{id}/` - Eliminar producto

### Ventas
- `POST /api/sales/registrar_venta/` - Registrar venta completa
- `GET /api/sales/` - Listar ventas del usuario
- `GET /api/sales/{id}/` - Detalle de venta

### Caja
- `POST /api/cash/validar_apertura/` - Validar apertura de caja
- `POST /api/cash/movimiento/` - Registrar movimiento
- `GET /api/cash/dashboard/` - Dashboard de caja

## Roles y Permisos
- **admin**: Acceso completo
- **cajero**: Solo sus propias ventas y movimientos
