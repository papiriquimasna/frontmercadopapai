# 🚀 GUÍA COMPLETA - Configurar Supabase desde Cero

## 📋 PASO 1: LIMPIAR TODO (Si ya tienes datos)

Ve a: https://supabase.com/dashboard/project/gmopsszcdhovffxixbjh/sql

Ejecuta el archivo: `backend/sql/000_limpiar_todo.sql`

Esto eliminará:
- ✅ Todas las tablas
- ✅ Todas las funciones
- ✅ Todos los triggers
- ✅ Todas las políticas RLS
- ✅ Todos los datos

---

## 📋 PASO 2: CREAR TODO DESDE CERO

Ejecuta los scripts EN ESTE ORDEN:

### 1️⃣ Crear Tablas
```
Archivo: backend/sql/001_create_tables.sql
```
Crea las 7 tablas base del sistema.

### 2️⃣ Agregar Constraints e Índices
```
Archivo: backend/sql/002_add_constraints.sql
```
Agrega validaciones y optimizaciones.

### 3️⃣ Crear Funciones SQL
```
Archivo: backend/sql/003_functions.sql
```
Crea 5 funciones para lógica de negocio.

### 4️⃣ Crear Triggers
```
Archivo: backend/sql/004_triggers.sql
```
Crea 5 triggers para automatización.

### 5️⃣ Aplicar RLS (Seguridad)
```
Archivo: backend/sql/005_rls_policies.sql
```
Aplica políticas de seguridad por usuario.

### 6️⃣ Insertar Datos de Prueba
```
Archivo: backend/sql/006_seed.sql
```
Inserta 10 categorías y 25 productos.

---

## 📋 PASO 3: CREAR USUARIOS

Ejecuta el script Python:

```bash
cd backend
python crear_usuarios.py
```

Esto creará:
- ✅ admin@verduleria.com (Admin123!)
- ✅ cajero1@verduleria.com (Cajero123!)
- ✅ cajero2@verduleria.com (Cajero123!)

---

## ✅ VERIFICACIÓN FINAL

Ejecuta esto en Supabase SQL Editor:

```sql
-- Verificar tablas
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;
-- Debe mostrar: 7 tablas

-- Verificar productos
SELECT COUNT(*) FROM products;
-- Debe devolver: 25

-- Verificar categorías
SELECT COUNT(*) FROM categories;
-- Debe devolver: 10

-- Verificar usuarios
SELECT COUNT(*) FROM users;
-- Debe devolver: 3

-- Verificar funciones
SELECT routine_name FROM information_schema.routines 
WHERE routine_schema = 'public' 
AND routine_name LIKE 'fn_%';
-- Debe mostrar: 5 funciones

-- Verificar RLS
SELECT tablename, policyname FROM pg_policies 
WHERE schemaname = 'public';
-- Debe mostrar: 15+ políticas
```

---

## 🎉 ¡LISTO!

Si todas las verificaciones pasan, tu backend está completamente configurado.

Ahora puedes:
1. ✅ Iniciar el servidor Django: `python manage.py runserver`
2. ✅ Conectar el frontend
3. ✅ Probar el sistema completo

---

## ⏱️ Tiempo estimado: 10-15 minutos

Cada script toma ~1-2 minutos en ejecutarse.
