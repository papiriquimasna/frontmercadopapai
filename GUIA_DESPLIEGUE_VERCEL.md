# 🚀 Guía de Despliegue en Vercel

## Requisitos Previos
- ✅ Cuenta de GitHub
- ✅ Cuenta de Vercel (gratis en vercel.com)
- ✅ Tu proyecto debe estar en un repositorio de GitHub

---

## Paso 1: Preparar el Proyecto

### 1.1 Crear archivo de configuración de Vercel

Crea el archivo `vercel.json` en la raíz del proyecto:

```json
{
  "buildCommand": "npm run build",
  "outputDirectory": "dist",
  "devCommand": "npm run dev",
  "installCommand": "npm install",
  "framework": "vite",
  "rewrites": [
    {
      "source": "/(.*)",
      "destination": "/index.html"
    }
  ]
}
```

### 1.2 Verificar package.json

Asegúrate de que tu `package.json` tenga estos scripts:

```json
{
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview"
  }
}
```

---

## Paso 2: Subir a GitHub

### 2.1 Inicializar Git (si no lo has hecho)

```bash
git init
git add .
git commit -m "Preparar para despliegue"
```

### 2.2 Crear repositorio en GitHub

1. Ve a https://github.com/new
2. Crea un nuevo repositorio (ejemplo: `pos-verduleria`)
3. NO inicialices con README

### 2.3 Conectar y subir

```bash
git remote add origin https://github.com/TU_USUARIO/pos-verduleria.git
git branch -M main
git push -u origin main
```

---

## Paso 3: Desplegar en Vercel

### 3.1 Importar Proyecto

1. Ve a https://vercel.com
2. Click en "Add New" → "Project"
3. Importa tu repositorio de GitHub
4. Vercel detectará automáticamente que es un proyecto Vite

### 3.2 Configurar Variables de Entorno

En la configuración del proyecto en Vercel, agrega estas variables:

```
VITE_SUPABASE_URL=tu_url_de_supabase
VITE_SUPABASE_ANON_KEY=tu_anon_key_de_supabase
```

**¿Dónde encontrar estos valores?**
- Ve a tu proyecto en Supabase
- Settings → API
- Copia "Project URL" y "anon public"

### 3.3 Desplegar

1. Click en "Deploy"
2. Espera 2-3 minutos
3. ¡Listo! Tu app estará en `https://tu-proyecto.vercel.app`

---

## Paso 4: Configurar Dominio (Opcional)

### 4.1 Dominio Personalizado

Si tienes un dominio propio:

1. Ve a tu proyecto en Vercel
2. Settings → Domains
3. Agrega tu dominio
4. Sigue las instrucciones para configurar DNS

---

## Paso 5: Actualizaciones Automáticas

Cada vez que hagas `git push` a GitHub, Vercel desplegará automáticamente:

```bash
# Hacer cambios en tu código
git add .
git commit -m "Actualización de funcionalidad"
git push
```

Vercel detectará el push y desplegará automáticamente en 2-3 minutos.

---

## 🔧 Solución de Problemas

### Error: "Build failed"

**Solución 1**: Verifica que no haya errores de TypeScript
```bash
npm run build
```

**Solución 2**: Limpia caché
```bash
rm -rf node_modules
rm package-lock.json
npm install
```

### Error: "Environment variables not found"

Verifica que hayas agregado las variables de entorno en Vercel:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

### Error: "404 on refresh"

Asegúrate de tener el archivo `vercel.json` con las rewrites configuradas.

---

## 📱 Acceso desde Móvil

Una vez desplegado, puedes acceder desde cualquier dispositivo:

1. Abre el navegador en tu móvil
2. Ve a `https://tu-proyecto.vercel.app`
3. Agrega a pantalla de inicio para usarlo como app

---

## 🔒 Seguridad en Producción

### Configurar RLS en Supabase

Ya tienes RLS configurado, pero verifica:

```sql
-- Verificar políticas
SELECT schemaname, tablename, policyname 
FROM pg_policies 
WHERE schemaname = 'public';
```

### Configurar CORS

En Supabase, ve a:
- Settings → API → CORS
- Agrega tu dominio de Vercel: `https://tu-proyecto.vercel.app`

---

## ✅ Checklist Final

- [ ] Código subido a GitHub
- [ ] Variables de entorno configuradas en Vercel
- [ ] Proyecto desplegado exitosamente
- [ ] Probado en navegador de escritorio
- [ ] Probado en navegador móvil
- [ ] RLS verificado en Supabase
- [ ] CORS configurado

---

## 🎉 ¡Listo!

Tu sistema POS está ahora en producción y accesible desde cualquier lugar.

**URL de tu app**: `https://tu-proyecto.vercel.app`

---

## 📞 Soporte

Si tienes problemas:
1. Revisa los logs en Vercel Dashboard
2. Verifica la consola del navegador (F12)
3. Revisa los logs de Supabase
