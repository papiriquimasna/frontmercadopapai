# ✅ Checklist de Configuración

Usa este checklist para asegurarte de que todo está configurado correctamente.

---

## 📋 Fase 1: Preparación

- [ ] Python 3.10+ instalado
- [ ] Cuenta en Supabase creada
- [ ] Proyecto en Supabase creado
- [ ] Repositorio clonado/descargado

---

## 🔑 Fase 2: Credenciales de Supabase

### En Supabase → Settings → API

- [ ] Copiado: **Project URL**
  ```
  https://xxxxxxxxxxxxx.supabase.co
  ```

- [ ] Copiado: **anon public key**
  ```
  eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
  ```

- [ ] Copiado: **service_role key**
  ```
  eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
  ```

### En Supabase → Settings → Database

- [ ] Copiado: **Host**
  ```
  db.xxxxxxxxxxxxx.supabase.co
  ```

- [ ] Copiado: **Password**
  ```
  (La contraseña de tu proyecto)
  ```

---

## 📝 Fase 3: Configuración del Backend

- [ ] Navegado a carpeta `backend/`
- [ ] Ejecutado: `python setup_env.py` (o creado `.env` manualmente)
- [ ] Archivo `.env` creado con todas las credenciales
- [ ] SECRET_KEY generada para Django
- [ ] Entorno virtual creado: `python -m venv venv`
- [ ] Entorno virtual activado
- [ ] Dependencias instaladas: `pip install -r requirements.txt`

---

## 🗄️ Fase 4: Base de Datos en Supabase

### Scripts SQL Ejecutados (en orden)

- [ ] `001_create_tables.sql` - Tablas creadas
- [ ] `002_add_constraints.sql` - Constraints aplicados
- [ ] `003_functions.sql` - Funciones creadas
- [ ] `004_triggers.sql` - Triggers creados
- [ ] `005_rls_policies.sql` - RLS aplicado
- [ ] `006_seed.sql` - Datos insertados

### Verificación en SQL Editor

- [ ] Ejecutado: `SELECT COUNT(*) FROM products;` → Resultado: 25
- [ ] Ejecutado: `SELECT COUNT(*) FROM categories;` → Resultado: 10
- [ ] Ejecutado: `SELECT * FROM products LIMIT 5;` → Muestra productos

---

## 👥 Fase 5: Usuarios en Supabase Auth

### Usuarios Creados en Authentication → Users

- [ ] **Admin** creado
  - Email: `admin@verduleria.com`
  - Password: `Admin123!`
  - Auto Confirm: ✓

- [ ] **Cajero 1** creado
  - Email: `cajero1@verduleria.com`
  - Password: `Cajero123!`
  - Auto Confirm: ✓

### Usuarios Vinculados en Tabla users

- [ ] UUID del admin copiado
- [ ] Admin insertado en tabla `users` con role='admin'
- [ ] UUID del cajero copiado
- [ ] Cajero insertado en tabla `users` con role='cajero'

### Verificación

- [ ] Ejecutado: `SELECT * FROM users;` → Muestra usuarios creados

---

## 🧪 Fase 6: Verificación

- [ ] Ejecutado: `python verificar_conexion.py`
- [ ] Resultado: **8/8 verificaciones exitosas** ✓

### Verificaciones Individuales

- [ ] ✓ Archivo .env
- [ ] ✓ Variables de entorno
- [ ] ✓ Conexión PostgreSQL
- [ ] ✓ Tablas en BD
- [ ] ✓ Datos en tablas
- [ ] ✓ Funciones SQL
- [ ] ✓ Conexión Supabase API
- [ ] ✓ Servidor Django (opcional en esta fase)

---

## 🚀 Fase 7: Ejecución

- [ ] Servidor iniciado: `python manage.py runserver`
- [ ] Servidor corriendo en: `http://127.0.0.1:8000/`
- [ ] Sin errores en la consola

---

## 🧪 Fase 8: Pruebas

### Prueba Automática

- [ ] Ejecutado: `python test_api.py`
- [ ] Login exitoso ✓
- [ ] Productos obtenidos ✓
- [ ] Categorías obtenidas ✓
- [ ] Caja validada ✓
- [ ] Venta registrada ✓
- [ ] Dashboard obtenido ✓

### Prueba Manual (curl)

- [ ] Login funciona:
  ```bash
  curl -X POST http://127.0.0.1:8000/api/auth/login/ \
    -H "Content-Type: application/json" \
    -d '{"email":"admin@verduleria.com","password":"Admin123!"}'
  ```
  Resultado: Token recibido ✓

- [ ] Productos se obtienen:
  ```bash
  curl http://127.0.0.1:8000/api/products/ \
    -H "Authorization: Bearer TU_TOKEN_AQUI"
  ```
  Resultado: Lista de productos ✓

---

## 🎨 Fase 9: Integración con Frontend (Opcional)

- [ ] Frontend tiene archivo `.env` configurado
- [ ] Instalado: `npm install @supabase/supabase-js axios`
- [ ] Creado: `src/lib/supabase.ts`
- [ ] Creado: `src/lib/api.ts`
- [ ] Login del frontend conectado a API
- [ ] Productos del frontend cargados desde API
- [ ] Venta del frontend registrada en API

---

## 📊 Resumen de Estado

```
Total de tareas: 50+
Completadas: ___/50+

Estado: [ ] En progreso  [ ] Completado
```

---

## 🆘 Si Algo Falla

### Problema: Variables de entorno

**Solución:**
```bash
python setup_env.py
```

### Problema: Tablas no existen

**Solución:**
- Ejecutar scripts SQL en Supabase (001 a 006)

### Problema: Error de autenticación

**Solución:**
- Verificar usuarios en Supabase Auth
- Verificar usuarios en tabla `users`
- Verificar que auth_user_id coincida

### Problema: Conexión rechazada

**Solución:**
- Verificar DB_HOST en `.env`
- Verificar DB_PASSWORD en `.env`
- Verificar que el proyecto Supabase esté activo

### Problema: Token inválido

**Solución:**
- Verificar SUPABASE_ANON_KEY en `.env`
- Hacer login nuevamente

---

## 📚 Documentación de Referencia

Si necesitas más detalles:

- **Inicio rápido**: `INICIO_RAPIDO.md`
- **Guía de conexión**: `GUIA_CONEXION_SUPABASE.md`
- **Instalación completa**: `INSTALACION.md`
- **Integración frontend**: `INTEGRACION_FRONTEND.md`
- **Resumen ejecutivo**: `RESUMEN_EJECUTIVO.md`

---

## 🎉 ¡Felicidades!

Si todas las casillas están marcadas, tu backend está **100% funcional** y listo para usar.

**Próximos pasos:**
1. Desarrollar nuevas funcionalidades
2. Conectar el frontend
3. Implementar Edge Functions (Módulo 4)
4. Desplegar en producción

---

**Fecha de inicio**: ___________
**Fecha de completado**: ___________
**Tiempo total**: ___________
