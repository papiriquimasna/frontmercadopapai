# 🚀 Despliegue Rápido - 5 Minutos

## Paso 1: Preparar Proyecto ✅
Ya está listo con:
- ✅ `vercel.json` creado
- ✅ `.gitignore` creado
- ✅ `.env.example` creado

## Paso 2: Subir a GitHub (2 min)

```bash
# Inicializar Git
git init
git add .
git commit -m "Sistema POS listo para producción"

# Crear repo en GitHub y conectar
git remote add origin https://github.com/TU_USUARIO/pos-verduleria.git
git branch -M main
git push -u origin main
```

## Paso 3: Desplegar en Vercel (3 min)

1. **Ir a Vercel**: https://vercel.com
2. **Importar proyecto**: Click "Add New" → "Project"
3. **Seleccionar repo**: Busca tu repositorio de GitHub
4. **Configurar variables**:
   ```
   VITE_SUPABASE_URL = [tu URL de Supabase]
   VITE_SUPABASE_ANON_KEY = [tu anon key]
   ```
5. **Deploy**: Click "Deploy" y espera 2-3 minutos

## ¿Dónde encontrar las variables de Supabase?

1. Ve a tu proyecto en Supabase
2. Settings → API
3. Copia:
   - **Project URL** → `VITE_SUPABASE_URL`
   - **anon public** → `VITE_SUPABASE_ANON_KEY`

## ¡Listo! 🎉

Tu app estará en: `https://tu-proyecto.vercel.app`

## Actualizaciones Futuras

Cada vez que hagas cambios:

```bash
git add .
git commit -m "Descripción del cambio"
git push
```

Vercel desplegará automáticamente en 2-3 minutos.

---

## Alternativa: Netlify

Si prefieres Netlify:

1. Ve a https://netlify.com
2. Arrastra la carpeta `dist` después de hacer `npm run build`
3. Configura las variables de entorno
4. ¡Listo!

---

## Problemas Comunes

### "Build failed"
```bash
npm run build
```
Si hay errores, corrígelos antes de desplegar.

### "Variables not found"
Verifica que agregaste las variables en Vercel/Netlify.

### "404 on refresh"
Asegúrate de tener `vercel.json` en la raíz del proyecto.
