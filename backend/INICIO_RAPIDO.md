# 🚀 Inicio Rápido - 5 Pasos

## 📋 Antes de Empezar

Necesitas tener:
- ✅ Python 3.10+ instalado
- ✅ Una cuenta en [Supabase](https://supabase.com)
- ✅ Un proyecto creado en Supabase

---

## Paso 1️⃣: Configurar Variables de Entorno

### Opción A: Script Interactivo (Recomendado)

```bash
cd backend
python setup_env.py
```

El script te pedirá las credenciales paso a paso.

### Opción B: Manual

1. Copia el archivo de ejemplo:
   ```bash
   cp .env.example .env
   ```

2. Edita `.env` con tus credenciales de Supabase

**¿Dónde encontrar las credenciales?**
- Ve a tu proyecto en Supabase
- **Settings → API**: Copia URL, anon key, service_role key
- **Settings → Database**: Copia Host y Password

---

## Paso 2️⃣: Ejecutar Scripts SQL en Supabase

1. Ve a tu proyecto en Supabase
2. Click en **SQL Editor**
3. Ejecuta cada archivo en orden:

```
✅ sql/001_create_tables.sql       (Crea las 7 tablas)
✅ sql/002_add_constraints.sql     (Agrega índices y constraints)
✅ sql/003_functions.sql           (Crea 5 funciones)
✅ sql/004_triggers.sql            (Crea 5 triggers)
✅ sql/005_rls_policies.sql        (Aplica seguridad RLS)
✅ sql/006_seed.sql                (Inserta 25 productos)
```

**Cómo ejecutar:**
- Copia el contenido del archivo
- Pégalo en SQL Editor
- Click en **Run** (o Ctrl+Enter)

---

## Paso 3️⃣: Crear Usuarios en Supabase Auth

1. En Supabase: **Authentication → Users**
2. Click en **Add user → Create new user**

**Crear estos usuarios:**

```
Admin:
Email: admin@verduleria.com
Password: Admin123!
☑ Auto Confirm User

Cajero 1:
Email: cajero1@verduleria.com
Password: Cajero123!
☑ Auto Confirm User
```

3. **Vincular usuarios con la tabla users:**

Después de crear cada usuario, copia su UUID y ejecuta en SQL Editor:

```sql
-- Reemplaza 'uuid-aqui' con el UUID real del usuario
INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
('uuid-del-admin', 'admin@verduleria.com', 'Admin Principal', 'admin', true);

INSERT INTO public.users (auth_user_id, email, full_name, role, is_active) VALUES
('uuid-del-cajero', 'cajero1@verduleria.com', 'Juan Pérez', 'cajero', true);
```

---

## Paso 4️⃣: Instalar Dependencias

```bash
cd backend

# Crear entorno virtual
python -m venv venv

# Activar entorno virtual
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt
```

---

## Paso 5️⃣: Verificar y Ejecutar

### Verificar que todo está bien configurado:

```bash
python verificar_conexion.py
```

Deberías ver: **"🎉 ¡TODO ESTÁ CONFIGURADO CORRECTAMENTE!"**

### Iniciar el servidor:

```bash
python manage.py runserver
```

Deberías ver:
```
Starting development server at http://127.0.0.1:8000/
```

### Probar la API:

En otra terminal:

```bash
python test_api.py
```

Deberías ver todas las pruebas en verde ✓

---

## 🎉 ¡Listo!

Tu backend está funcionando. Ahora puedes:

1. **Probar endpoints manualmente:**
   ```bash
   # Login
   curl -X POST http://127.0.0.1:8000/api/auth/login/ \
     -H "Content-Type: application/json" \
     -d '{"email":"admin@verduleria.com","password":"Admin123!"}'
   ```

2. **Conectar el frontend:**
   - Ver guía en `INTEGRACION_FRONTEND.md`

3. **Explorar la API:**
   - Abre http://127.0.0.1:8000/api/ en tu navegador

---

## 🆘 ¿Problemas?

### Si `verificar_conexion.py` muestra errores:

1. **Error en .env**: Ejecuta `python setup_env.py`
2. **Tablas faltantes**: Ejecuta los scripts SQL en Supabase
3. **Sin datos**: Ejecuta `sql/006_seed.sql`
4. **Error de conexión**: Verifica credenciales en `.env`

### Consulta las guías detalladas:

- `GUIA_CONEXION_SUPABASE.md` - Guía paso a paso con capturas
- `INSTALACION.md` - Guía completa de instalación
- `RESUMEN_EJECUTIVO.md` - Visión general del proyecto

---

## 📞 Endpoints Principales

Una vez que el servidor esté corriendo:

```
POST   /api/auth/login/                    # Login
GET    /api/products/                      # Listar productos
POST   /api/sales/registrar_venta/         # Registrar venta
GET    /api/cash/sessions/dashboard/       # Dashboard de caja
POST   /api/cash/sessions/abrir_caja/      # Abrir caja
```

---

## 🎯 Flujo de Trabajo Típico

```
1. Login → Obtener token
2. Abrir caja → Registrar apertura
3. Cargar productos → Mostrar en UI
4. Registrar venta → Guardar en BD
5. Ver dashboard → Estadísticas del día
6. Cerrar caja → Cuadre de caja
```

---

## 📚 Documentación Adicional

- `README.md` - Descripción general
- `ENTREGABLE_SALA_A.md` - Entregable oficial del curso
- `sql/007_consultas_avanzadas.sql` - Consultas útiles para reportes

---

**¿Todo funcionando?** 🎉

Ahora puedes integrar el frontend siguiendo `INTEGRACION_FRONTEND.md`
