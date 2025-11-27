# 🚀 Edge Functions - POS Verdulería

## 📦 Funciones Implementadas

Este proyecto incluye 3 Edge Functions para el sistema POS:

1. **registrar_venta** - Registra ventas completas
2. **obtener_dashboard_caja** - Dashboard de caja en tiempo real
3. **registrar_movimiento_caja** - Gestión de movimientos de caja

---

## 🛠️ Instalación y Despliegue

### Requisitos Previos:
- Supabase CLI instalado
- Proyecto de Supabase configurado
- Deno instalado (para testing local)

### 1. Instalar Supabase CLI

```bash
# macOS/Linux
brew install supabase/tap/supabase

# Windows (con Scoop)
scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
scoop install supabase

# O con npm
npm install -g supabase
```

### 2. Login en Supabase

```bash
supabase login
```

### 3. Link al Proyecto

```bash
supabase link --project-ref tu-project-ref
```

### 4. Desplegar Funciones

```bash
# Desplegar todas las funciones
supabase functions deploy

# O desplegar una función específica
supabase functions deploy registrar_venta
supabase functions deploy obtener_dashboard_caja
supabase functions deploy registrar_movimiento_caja
```

---

## 🧪 Testing Local

### 1. Iniciar Supabase Local

```bash
supabase start
```

### 2. Servir Función Localmente

```bash
# Servir una función específica
supabase functions serve registrar_venta --env-file ./supabase/.env.local

# O todas las funciones
supabase functions serve --env-file ./supabase/.env.local
```

### 3. Probar con cURL

```bash
# Obtener token de prueba
export TOKEN="tu-jwt-token-aqui"

# Probar registrar_venta
curl -i --location --request POST 'http://localhost:54321/functions/v1/registrar_venta' \
  --header "Authorization: Bearer $TOKEN" \
  --header 'Content-Type: application/json' \
  --data '{
    "payment_method": "efectivo",
    "tender_amount": 50.00,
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

---

## 📝 Variables de Entorno

Las Edge Functions usan estas variables automáticamente:

- `SUPABASE_URL` - URL del proyecto
- `SUPABASE_ANON_KEY` - Anon key del proyecto
- `SUPABASE_SERVICE_ROLE_KEY` - Service role key (solo para operaciones admin)

Estas se configuran automáticamente al desplegar.

---

## 🔐 Seguridad

### Autenticación:
Todas las funciones requieren JWT válido en el header:
```
Authorization: Bearer <JWT_TOKEN>
```

### Validaciones:
- ✅ Usuario autenticado
- ✅ Rol apropiado (cajero o admin)
- ✅ Usuario activo
- ✅ Caja abierta (para ventas)
- ✅ Stock disponible (para ventas)

### RLS:
Las políticas de Row Level Security se aplican automáticamente.

---

## 📊 Monitoreo

### Ver Logs en Producción:

```bash
# Logs de todas las funciones
supabase functions logs

# Logs de una función específica
supabase functions logs registrar_venta

# Logs en tiempo real
supabase functions logs --tail
```

### Dashboard de Supabase:
1. Ir a tu proyecto en Supabase
2. Edge Functions → Logs
3. Seleccionar función
4. Ver requests, errores y performance

---

## 🐛 Debugging

### Errores Comunes:

#### 1. "No authorization header"
**Solución:** Incluir header `Authorization: Bearer <token>`

#### 2. "Usuario no autenticado"
**Solución:** Verificar que el JWT sea válido y no haya expirado

#### 3. "Debe abrir caja antes de registrar ventas"
**Solución:** Llamar a `registrar_movimiento_caja` con type='apertura' primero

#### 4. "Stock insuficiente"
**Solución:** Verificar stock disponible antes de la venta

### Ver Logs Detallados:

```bash
# En local
supabase functions serve registrar_venta --debug

# En producción
supabase functions logs registrar_venta --tail
```

---

## 📈 Performance

### Tiempos Esperados:
- `registrar_venta`: ~200-500ms
- `obtener_dashboard_caja`: ~100-300ms
- `registrar_movimiento_caja`: ~150-400ms

### Optimizaciones:
- Uso de funciones SQL para lógica compleja
- Índices en columnas de joins
- Queries optimizadas
- Caché de datos frecuentes

---

## 🔄 Actualización

### Actualizar una Función:

1. Modificar el código en `supabase/functions/[nombre]/index.ts`
2. Desplegar:
```bash
supabase functions deploy [nombre]
```

### Rollback:

```bash
# Ver versiones anteriores
supabase functions list

# Hacer rollback (si es necesario)
# Nota: Supabase no tiene rollback automático, 
# debes redesplegar la versión anterior
```

---

## 📚 Documentación Adicional

- **Documentación completa:** Ver `documentacion_endpoints_frontend.md`
- **Supabase Edge Functions:** https://supabase.com/docs/guides/functions
- **Deno Deploy:** https://deno.com/deploy/docs

---

## ✅ Checklist de Despliegue

Antes de desplegar a producción:

- [ ] Todas las funciones probadas localmente
- [ ] Tests con diferentes roles (cajero, admin)
- [ ] Validaciones de errores funcionando
- [ ] Logs revisados
- [ ] Documentación actualizada
- [ ] Variables de entorno configuradas
- [ ] RLS verificado
- [ ] Performance aceptable

---

## 🤝 Contribución

Para agregar nuevas funciones:

1. Crear carpeta en `supabase/functions/[nombre]/`
2. Crear `index.ts` con la lógica
3. Seguir el patrón de las funciones existentes
4. Agregar documentación
5. Probar localmente
6. Desplegar

---

## 📞 Soporte

Para problemas o dudas:
- Revisar logs en Supabase Dashboard
- Consultar documentación oficial
- Verificar configuración de proyecto

---

**Proyecto:** POS Verdulería - Sala A Backend  
**Versión:** 1.0.0  
**Fecha:** 21/11/2025
