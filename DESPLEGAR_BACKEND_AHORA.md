# 🚀 Desplegar Backend AHORA - 5 Minutos

## Paso 1: Instalar Supabase CLI (1 min)

### Windows:
```bash
# Con npm (más fácil)
npm install -g supabase

# O con Scoop
scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
scoop install supabase
```

### Verificar instalación:
```bash
supabase --version
```

---

## Paso 2: Login en Supabase (30 seg)

```bash
supabase login
```

Esto abrirá tu navegador para autenticarte. Acepta y vuelve a la terminal.

---

## Paso 3: Link al Proyecto (30 seg)

```bash
# Obtener tu project-ref desde Supabase Dashboard
# Settings → General → Reference ID

supabase link --project-ref tu-project-ref
```

**¿Dónde encontrar el project-ref?**
1. Ve a https://supabase.com/dashboard
2. Selecciona tu proyecto
3. Settings → General
4. Copia el "Reference ID"

---

## Paso 4: Desplegar Edge Functions (2 min)

```bash
# Ir a la raíz del proyecto
cd C:\PROYECTOS_EMPRESA\MODULO-2

# Desplegar todas las funciones
supabase functions deploy registrar-venta
supabase functions deploy obtener-dashboard-caja
supabase functions deploy registrar-movimiento-caja
```

Cada función tomará ~30 segundos en desplegar.

---

## Paso 5: Verificar Despliegue (1 min)

### En Supabase Dashboard:
1. Ve a tu proyecto en Supabase
2. Edge Functions (menú lateral)
3. Deberías ver las 3 funciones:
   - ✅ registrar-venta
   - ✅ obtener-dashboard-caja
   - ✅ registrar-movimiento-caja

### Probar con curl:
```bash
# Obtener tu token
# 1. Haz login en tu app
# 2. Abre DevTools (F12)
# 3. Console → localStorage.getItem('access_token')

# Probar función
curl -X GET https://tu-proyecto.supabase.co/functions/v1/obtener-dashboard-caja \
  -H "Authorization: Bearer TU_TOKEN_AQUI"
```

---

## ✅ ¡Listo!

Tu backend está desplegado. Ahora puedes:

1. **Actualizar el frontend** para usar las Edge Functions (opcional)
2. **Desplegar el frontend** en Vercel
3. **Probar todo junto**

---

## 🔧 Solución de Problemas

### Error: "supabase: command not found"
**Solución:** Reinicia la terminal después de instalar

### Error: "Project not found"
**Solución:** Verifica que el project-ref sea correcto

### Error: "Authentication failed"
**Solución:** Ejecuta `supabase login` de nuevo

### Error: "Function already exists"
**Solución:** Está bien, significa que ya estaba desplegada. Continúa.

---

## 📝 Comandos Útiles

```bash
# Ver funciones desplegadas
supabase functions list

# Ver logs de una función
supabase functions logs registrar-venta

# Ver logs en tiempo real
supabase functions logs --tail

# Redesplegar una función
supabase functions deploy registrar-venta
```

---

## 🎯 URLs de tus Edge Functions

Después de desplegar, tus funciones estarán en:

```
https://[tu-project-ref].supabase.co/functions/v1/registrar-venta
https://[tu-project-ref].supabase.co/functions/v1/obtener-dashboard-caja
https://[tu-project-ref].supabase.co/functions/v1/registrar-movimiento-caja
```

Reemplaza `[tu-project-ref]` con tu Reference ID de Supabase.

---

## 🔄 Actualizar Frontend (Opcional)

Si quieres que el frontend use las Edge Functions en lugar de las funciones SQL directas:

1. Abre `src/lib/api.ts`
2. Reemplaza las llamadas a `supabase.rpc()` por `fetch()` a las Edge Functions
3. Usa la documentación en `documentacion_endpoints_frontend.md`

**Nota:** No es necesario para que funcione, las funciones SQL ya funcionan bien.

---

## ⏱️ Tiempo Total: ~5 minutos

1. Instalar CLI: 1 min
2. Login: 30 seg
3. Link proyecto: 30 seg
4. Desplegar funciones: 2 min
5. Verificar: 1 min

**¡Listo para producción! 🚀**
