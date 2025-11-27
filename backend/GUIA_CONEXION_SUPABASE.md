# 🔗 Guía de Conexión con Supabase

## Opción 1: Script Interactivo (Recomendado)

### Paso 1: Ejecutar el script de configuración

```bash
cd backend
python setup_env.py
```

El script te pedirá las credenciales paso a paso y creará el archivo `.env` automáticamente.

---

## Opción 2: Configuración Manual

### Paso 1: Obtener Credenciales de Supabase

#### 1.1 Project URL y API Keys

1. Ve a [https://supabase.com](https://supabase.com)
2. Selecciona tu proyecto
3. Click en **Settings** (⚙️) en el menú lateral
4. Click en **API**

Verás algo como esto:

```
┌─────────────────────────────────────────────────────┐
│ Project API                                         │
├─────────────────────────────────────────────────────┤
│                                                     │
│ Project URL                                         │
│ https://abcdefghijklmnop.supabase.co               │
│                                                     │
│ API Keys                                            │
│                                                     │
│ anon public                                         │
│ eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOi... │
│ [Copy]                                              │
│                                                     │
│ service_role                                        │
│ eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOi... │
│ [Copy]                                              │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Copia estos 3 valores:**
- ✅ Project URL
- ✅ anon public (SUPABASE_ANON_KEY)
- ✅ service_role (SUPABASE_SERVICE_KEY)

#### 1.2 Credenciales de Base de Datos

1. En el mismo menú **Settings** (⚙️)
2. Click en **Database**
3. Busca la sección **Connection string**

Verás algo como:

```
┌─────────────────────────────────────────────────────┐
│ Connection Info                                     │
├─────────────────────────────────────────────────────┤
│                                                     │
│ Host                                                │
│ db.abcdefghijklmnop.supabase.co                    │
│                                                     │
│ Database name                                       │
│ postgres                                            │
│                                                     │
│ Port                                                │
│ 5432                                                │
│                                                     │
│ User                                                │
│ postgres                                            │
│                                                     │
│ Password                                            │
│ [La contraseña que pusiste al crear el proyecto]   │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**Copia estos valores:**
- ✅ Host (DB_HOST)
- ✅ Password (DB_PASSWORD)

### Paso 2: Crear archivo .env

En la carpeta `backend/`, crea un archivo llamado `.env` (sin extensión):

```bash
cd backend
# Windows
type nul > .env

# Linux/Mac
touch .env
```

### Paso 3: Pegar las credenciales

Abre el archivo `.env` con tu editor favorito y pega esto (reemplazando con tus valores):

```env
# ============================================
# SUPABASE CONFIGURATION
# ============================================
# Obtén estos valores de: Settings → API
SUPABASE_URL=https://TU-PROYECTO.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.TU_ANON_KEY_AQUI
SUPABASE_SERVICE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.TU_SERVICE_KEY_AQUI

# ============================================
# DJANGO CONFIGURATION
# ============================================
# Genera una nueva con: python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
SECRET_KEY=tu-secret-key-super-segura-aqui
DEBUG=True
ALLOWED_HOSTS=localhost,127.0.0.1

# ============================================
# DATABASE (Supabase PostgreSQL)
# ============================================
# Obtén estos valores de: Settings → Database
DB_NAME=postgres
DB_USER=postgres
DB_PASSWORD=TU_PASSWORD_DE_SUPABASE_AQUI
DB_HOST=db.TU-PROYECTO.supabase.co
DB_PORT=5432

# ============================================
# CORS
# ============================================
CORS_ALLOWED_ORIGINS=http://localhost:5173,http://localhost:3000
```

### Paso 4: Generar SECRET_KEY de Django

Ejecuta este comando para generar una SECRET_KEY segura:

```bash
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

Copia el resultado y pégalo en `SECRET_KEY=` en tu archivo `.env`.

---

## Paso 3: Verificar la Conexión

### 3.1 Instalar dependencias

```bash
cd backend
pip install -r requirements.txt
```

### 3.2 Probar conexión a la base de datos

```bash
python manage.py dbshell
```

Si se conecta correctamente, verás:

```
psql (14.x, server 15.x)
SSL connection (protocol: TLSv1.3, cipher: TLS_AES_256_GCM_SHA384, bits: 256, compression: off)
Type "help" for help.

postgres=>
```

Escribe `\q` para salir.

### 3.3 Verificar que Django puede leer las tablas

```bash
python manage.py shell
```

Luego ejecuta:

```python
from apps.products.models import Product, Category

# Contar productos
print(f"Productos: {Product.objects.count()}")

# Contar categorías
print(f"Categorías: {Category.objects.count()}")

# Listar primeros 5 productos
for p in Product.objects.all()[:5]:
    print(f"- {p.name}: S/. {p.price}")
```

Si ves los datos, ¡la conexión funciona! 🎉

---

## Paso 4: Ejecutar Scripts SQL en Supabase

Antes de usar el backend, debes crear las tablas en Supabase:

### 4.1 Ir al SQL Editor

1. En tu proyecto de Supabase
2. Click en **SQL Editor** en el menú lateral
3. Click en **New query**

### 4.2 Ejecutar scripts en orden

Copia y pega el contenido de cada archivo en este orden:

```
1. sql/001_create_tables.sql
2. sql/002_add_constraints.sql
3. sql/003_functions.sql
4. sql/004_triggers.sql
5. sql/005_rls_policies.sql
6. sql/006_seed.sql
```

Para cada archivo:
1. Copia todo el contenido
2. Pégalo en el SQL Editor
3. Click en **Run** (o Ctrl+Enter)
4. Verifica que no haya errores

### 4.3 Verificar que las tablas se crearon

En el SQL Editor, ejecuta:

```sql
-- Ver todas las tablas
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Contar productos
SELECT COUNT(*) FROM products;

-- Contar categorías
SELECT COUNT(*) FROM categories;
```

Deberías ver:
- 7 tablas creadas
- 25 productos
- 10 categorías

---

## Paso 5: Crear Usuarios en Supabase Auth

### 5.1 Ir a Authentication

1. En tu proyecto de Supabase
2. Click en **Authentication** en el menú lateral
3. Click en **Users**
4. Click en **Add user** → **Create new user**

### 5.2 Crear usuario Admin

```
Email: admin@verduleria.com
Password: Admin123!
☑ Auto Confirm User
```

Click en **Create user**

### 5.3 Crear usuarios Cajeros

Repite el proceso para:

```
Email: cajero1@verduleria.com
Password: Cajero123!
☑ Auto Confirm User
```

```
Email: cajero2@verduleria.com
Password: Cajero123!
☑ Auto Confirm User
```

### 5.4 Vincular usuarios con la tabla users

Después de crear cada usuario en Auth, necesitas vincularlo con la tabla `users`:

1. Copia el UUID del usuario (aparece en la lista de usuarios)
2. En el SQL Editor, ejecuta:

```sql
-- Reemplaza 'uuid-del-usuario-aqui' con el UUID real
INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
('uuid-del-admin', 'admin@verduleria.com', 'Administrador Principal', 'admin', true);

INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
('uuid-del-cajero1', 'cajero1@verduleria.com', 'Juan Pérez', 'cajero', true);

INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
('uuid-del-cajero2', 'cajero2@verduleria.com', 'María García', 'cajero', true);
```

---

## Paso 6: Iniciar el Servidor

```bash
cd backend
python manage.py runserver
```

Deberías ver:

```
Watching for file changes with StatReloader
Performing system checks...

System check identified no issues (0 silenced).
November 26, 2025 - 10:30:00
Django version 4.2.7, using settings 'pos_api.settings'
Starting development server at http://127.0.0.1:8000/
Quit the server with CTRL-BREAK.
```

---

## Paso 7: Probar la API

### 7.1 Ejecutar script de pruebas

```bash
python test_api.py
```

### 7.2 Probar manualmente con curl

```bash
# Login
curl -X POST http://127.0.0.1:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"admin@verduleria.com\",\"password\":\"Admin123!\"}"
```

Deberías recibir un token de acceso.

---

## 🔍 Troubleshooting

### Error: "No module named 'dotenv'"

```bash
pip install python-dotenv
```

### Error: "connection refused"

- Verifica que el DB_HOST sea correcto
- Verifica que el DB_PASSWORD sea correcto
- Verifica que tu IP esté permitida en Supabase (Settings → Database → Connection pooling)

### Error: "relation does not exist"

- Ejecuta los scripts SQL en Supabase
- Verifica que las tablas existan: `SELECT * FROM products LIMIT 1;`

### Error: "authentication failed"

- Verifica el DB_PASSWORD
- Verifica el DB_USER (debe ser 'postgres')

### Error: "Invalid token"

- Verifica que SUPABASE_ANON_KEY sea correcto
- Verifica que el usuario exista en Supabase Auth
- Verifica que el usuario esté vinculado en la tabla users

---

## ✅ Checklist Final

- [ ] Archivo `.env` creado con todas las credenciales
- [ ] Scripts SQL ejecutados en Supabase (001 a 006)
- [ ] Usuarios creados en Supabase Auth
- [ ] Usuarios vinculados en tabla `users`
- [ ] Dependencias instaladas (`pip install -r requirements.txt`)
- [ ] Conexión a BD verificada (`python manage.py dbshell`)
- [ ] Servidor Django corriendo (`python manage.py runserver`)
- [ ] API funcionando (`python test_api.py`)

---

## 🎉 ¡Listo!

Si todos los pasos están completos, tu backend está conectado a Supabase y funcionando.

Ahora puedes:
1. Conectar el frontend (ver `INTEGRACION_FRONTEND.md`)
2. Probar el sistema completo
3. Desarrollar nuevas funcionalidades

¿Necesitas ayuda con algún paso específico? 🚀
