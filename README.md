# 🛒 Sistema POS Verdulería - Full Stack

Sistema completo de Punto de Venta (POS) para verdulerías y fruterías en Perú, con frontend en React y backend en Django REST Framework + Supabase.

## 📁 Estructura del Proyecto

```
pos-verduleria/
├── frontend/                    # React + TypeScript + Vite
│   ├── src/
│   │   ├── components/         # Componentes React
│   │   ├── lib/                # Utilidades y API
│   │   └── App.tsx
│   ├── package.json
│   └── README.md
│
├── backend/                     # Django REST Framework
│   ├── sql/                    # Scripts SQL para Supabase
│   │   ├── 001_create_tables.sql
│   │   ├── 002_add_constraints.sql
│   │   ├── 003_functions.sql
│   │   ├── 004_triggers.sql
│   │   ├── 005_rls_policies.sql
│   │   ├── 006_seed.sql
│   │   └── 007_consultas_avanzadas.sql
│   │
│   ├── pos_api/                # Configuración Django
│   ├── apps/                   # Aplicaciones Django
│   │   ├── users/              # Autenticación
│   │   ├── products/           # Productos
│   │   ├── sales/              # Ventas
│   │   └── cash/               # Caja
│   │
│   ├── requirements.txt
│   ├── manage.py
│   ├── setup_env.py           # Script de configuración
│   ├── verificar_conexion.py  # Script de verificación
│   ├── test_api.py            # Script de pruebas
│   │
│   └── 📚 Documentación/
│       ├── INICIO_RAPIDO.md
│       ├── GUIA_CONEXION_SUPABASE.md
│       ├── INSTALACION.md
│       ├── CHECKLIST.md
│       ├── ENTREGABLE_SALA_A.md
│       └── RESUMEN_EJECUTIVO.md
│
├── INTEGRACION_FRONTEND.md     # Guía de integración
└── README.md                   # Este archivo
```

## 🚀 Inicio Rápido

### Opción 1: Backend Solo (Recomendado para empezar)

```bash
# 1. Configurar backend
cd backend
python setup_env.py

# 2. Instalar dependencias
pip install -r requirements.txt

# 3. Verificar conexión
python verificar_conexion.py

# 4. Iniciar servidor
python manage.py runserver

# 5. Probar API
python test_api.py
```

**Documentación detallada**: `backend/INICIO_RAPIDO.md`

### Opción 2: Full Stack (Frontend + Backend)

```bash
# Terminal 1: Backend
cd backend
python manage.py runserver

# Terminal 2: Frontend
cd frontend
npm install
npm run dev
```

**Guía de integración**: `INTEGRACION_FRONTEND.md`

## 📋 Requisitos Previos

- **Python 3.10+** para el backend
- **Node.js 18+** para el frontend
- **Cuenta en Supabase** (gratuita)
- **Git** (opcional)

## 🎯 Características

### ✅ Implementadas

- 🔐 **Autenticación**: Login con Supabase Auth + JWT
- 👥 **Roles**: Admin y Cajero con permisos diferenciados
- 📦 **Productos**: CRUD completo con categorías
- 🛒 **Ventas**: Registro completo con detalles
- 💰 **Caja**: Apertura, cierre y movimientos
- 📊 **Dashboard**: Estadísticas en tiempo real
- 🔔 **Alertas**: Stock bajo automático
- 🔒 **Seguridad**: Row Level Security (RLS)
- 📈 **Reportes**: 12 consultas avanzadas
- 🧪 **Testing**: Scripts de prueba automatizados

### 🔜 Próximamente (Módulo 4)

- ⚡ Edge Functions en Supabase
- 🌐 Serverless endpoints
- 📱 PWA para móviles
- 🖨️ Impresión de tickets
- 📧 Notificaciones por email

## 🗄️ Base de Datos

### Tablas (7)

1. **users** - Usuarios y roles
2. **categories** - Categorías de productos
3. **products** - Catálogo de productos
4. **sales_header** - Cabecera de ventas
5. **sales_detail** - Detalle de ventas
6. **cash_movements** - Movimientos de caja
7. **cash_sessions** - Sesiones de caja

### Funciones SQL (5)

1. `fn_registrar_venta()` - Registrar venta completa
2. `fn_validar_apertura_caja()` - Validar apertura
3. `fn_obtener_dashboard_caja()` - Dashboard
4. `fn_abrir_caja()` - Abrir caja
5. `fn_cerrar_caja()` - Cerrar caja

### Triggers (5)

1. Generar correlativo de venta
2. Validar stock antes de venta
3. Actualizar stock automáticamente
4. Alertas de stock bajo
5. Auditoría de cambios

## 🔌 API Endpoints

### Autenticación
```
POST   /api/auth/login/          # Login
POST   /api/auth/register/       # Registro
POST   /api/auth/logout/         # Logout
GET    /api/auth/me/             # Usuario actual
```

### Productos
```
GET    /api/products/            # Listar
POST   /api/products/            # Crear (admin)
GET    /api/products/{id}/       # Detalle
PUT    /api/products/{id}/       # Actualizar (admin)
GET    /api/products/low_stock/  # Stock bajo
```

### Ventas
```
GET    /api/sales/                        # Listar
POST   /api/sales/registrar_venta/        # Registrar
GET    /api/sales/estadisticas/           # Estadísticas
GET    /api/sales/productos_mas_vendidos/ # Top productos
```

### Caja
```
POST   /api/cash/sessions/abrir_caja/         # Abrir
POST   /api/cash/sessions/cerrar_caja/        # Cerrar
GET    /api/cash/sessions/validar_apertura/   # Validar
GET    /api/cash/sessions/dashboard/          # Dashboard
```

## 📚 Documentación

### Para Empezar
- 📖 **[INICIO_RAPIDO.md](backend/INICIO_RAPIDO.md)** - Guía de 5 pasos
- ✅ **[CHECKLIST.md](backend/CHECKLIST.md)** - Lista de verificación
- 🔗 **[GUIA_CONEXION_SUPABASE.md](backend/GUIA_CONEXION_SUPABASE.md)** - Conexión detallada

### Documentación Técnica
- 📋 **[INSTALACION.md](backend/INSTALACION.md)** - Instalación completa
- 🔌 **[INTEGRACION_FRONTEND.md](INTEGRACION_FRONTEND.md)** - Integrar frontend
- 📊 **[RESUMEN_EJECUTIVO.md](backend/RESUMEN_EJECUTIVO.md)** - Visión general
- 📝 **[ENTREGABLE_SALA_A.md](backend/ENTREGABLE_SALA_A.md)** - Entregable del curso

## 🧪 Testing

### Verificar Configuración
```bash
cd backend
python verificar_conexion.py
```

### Probar API
```bash
cd backend
python test_api.py
```

### Prueba Manual
```bash
# Login
curl -X POST http://127.0.0.1:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@verduleria.com","password":"Admin123!"}'

# Listar productos (reemplaza TOKEN)
curl http://127.0.0.1:8000/api/products/ \
  -H "Authorization: Bearer TOKEN"
```

## 👥 Usuarios de Prueba

```
Admin:
Email: admin@verduleria.com
Password: Admin123!

Cajero:
Email: cajero1@verduleria.com
Password: Cajero123!
```

## 🛠️ Stack Tecnológico

### Frontend
- React 19
- TypeScript
- Vite
- Tailwind CSS
- Lucide Icons

### Backend
- Django 4.2
- Django REST Framework
- PostgreSQL (Supabase)
- Supabase Auth
- Python 3.10+

### Base de Datos
- PostgreSQL 15
- Supabase (BaaS)
- Row Level Security (RLS)
- Funciones SQL
- Triggers

## 📊 Métricas del Proyecto

| Métrica | Valor |
|---------|-------|
| Tablas | 7 |
| Funciones SQL | 5 |
| Triggers | 5 |
| Políticas RLS | 15+ |
| Endpoints API | 20+ |
| Productos de prueba | 25 |
| Categorías | 10 |
| Consultas avanzadas | 12 |
| Líneas de código SQL | ~1,500 |
| Líneas de código Python | ~2,000 |

## 🔒 Seguridad

- ✅ Autenticación JWT con Supabase
- ✅ Row Level Security (RLS)
- ✅ Roles y permisos (admin/cajero)
- ✅ Validaciones en múltiples capas
- ✅ Conexión SSL a base de datos
- ✅ Variables de entorno para secretos
- ✅ CORS configurado

## 🚀 Despliegue

### Backend
- Heroku
- Railway
- Render
- DigitalOcean

### Frontend
- Vercel
- Netlify
- Cloudflare Pages

### Base de Datos
- Supabase (ya incluido)

## 🤝 Contribuir

Este proyecto es parte de un curso de desarrollo. Si encuentras bugs o tienes sugerencias:

1. Revisa la documentación
2. Ejecuta `python verificar_conexion.py`
3. Consulta los archivos de troubleshooting

## 📝 Licencia

Este proyecto es de código abierto y está disponible bajo la licencia MIT.

## 👨‍💻 Autor

Desarrollado como parte del curso de Backend con Django REST Framework + Supabase.

**Sala A - Backend Supabase**

## 🙏 Agradecimientos

- Supabase por la plataforma BaaS
- Django por el framework web
- La comunidad de Python y JavaScript

---

## 📞 Soporte

¿Necesitas ayuda?

1. 📖 Lee la documentación en `backend/`
2. ✅ Ejecuta el checklist: `backend/CHECKLIST.md`
3. 🔍 Verifica la conexión: `python backend/verificar_conexion.py`
4. 🧪 Prueba la API: `python backend/test_api.py`

---

**Estado del Proyecto**: ✅ Completado y Funcional

**Última actualización**: Noviembre 2025

**Versión**: 1.0.0
