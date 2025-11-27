# 🚀 Scripts SQL para Ejecutar en Supabase

Ejecuta estos scripts EN ORDEN en el SQL Editor de Supabase:

## ✅ Ya Ejecutado:
- [x] 001_create_tables.sql - Tablas creadas

## 📝 EJECUTAR AHORA (en orden):

### 1. Constraints e Índices
Archivo: `backend/sql/002_add_constraints.sql`

### 2. Funciones SQL
Archivo: `backend/sql/003_functions.sql`

### 3. Triggers
Archivo: `backend/sql/004_triggers.sql`

### 4. RLS Policies
Archivo: `backend/sql/005_rls_policies.sql`

### 5. Seed de Datos
Archivo: `backend/sql/006_seed.sql`

---

## 🎯 Cómo Ejecutar:

1. Ve a: https://supabase.com/dashboard/project/gmopsszcdhovffxixbjh/sql
2. Click en "New query"
3. Copia TODO el contenido del archivo
4. Pégalo en el editor
5. Click en "Run" (o Ctrl+Enter)
6. Verifica que diga "Success"

---

## ⚠️ IMPORTANTE:

Ejecuta los scripts en el orden indicado. Algunos dependen de otros.

Si hay algún error, léelo cuidadosamente y corrígelo antes de continuar.

---

## ✅ Verificación:

Después de ejecutar todos los scripts, ejecuta esto para verificar:

```sql
-- Verificar productos
SELECT COUNT(*) FROM products;
-- Debe devolver: 25

-- Verificar categorías
SELECT COUNT(*) FROM categories;
-- Debe devolver: 10

-- Verificar funciones
SELECT routine_name 
FROM information_schema.routines 
WHERE routine_schema = 'public';
-- Debe mostrar: fn_registrar_venta, fn_validar_apertura_caja, etc.

-- Verificar RLS
SELECT tablename, policyname 
FROM pg_policies 
WHERE schemaname = 'public';
-- Debe mostrar las políticas creadas
```
