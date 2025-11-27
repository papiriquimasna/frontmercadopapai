"""
Script para crear usuarios en Supabase
Crea usuarios en Auth y los vincula con la tabla users
"""

import os
from supabase import create_client, Client
from dotenv import load_dotenv

# Cargar variables de entorno
load_dotenv()

# Configuración de Supabase
SUPABASE_URL = os.getenv('SUPABASE_URL')
SUPABASE_KEY = os.getenv('SUPABASE_SERVICE_ROLE_KEY') or os.getenv('SUPABASE_SERVICE_KEY')  # Acepta ambos nombres

if not SUPABASE_URL or not SUPABASE_KEY:
    print("❌ Error: Configura las variables de entorno")
    print("   SUPABASE_URL=tu-url")
    print("   SUPABASE_SERVICE_KEY=tu-service-key")
    exit(1)

# Crear cliente de Supabase
supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

# Usuarios a crear
USUARIOS = [
    {
        'email': 'admin@yappita.com',
        'password': 'admin123',
        'full_name': 'Administrador',
        'role': 'admin'
    },
    {
        'email': 'cajero@yappita.com',
        'password': 'cajero123',
        'full_name': 'Juan Pérez',
        'role': 'cajero'
    },
    {
        'email': 'cajero2@yappita.com',
        'password': 'cajero123',
        'full_name': 'María García',
        'role': 'cajero'
    }
]

def crear_usuarios():
    """Crea usuarios en Supabase Auth y los vincula con la tabla users"""
    
    print("🚀 Iniciando creación de usuarios...\n")
    
    for usuario in USUARIOS:
        try:
            print(f"📝 Creando usuario: {usuario['email']}")
            
            # 1. Crear usuario en Auth
            auth_response = supabase.auth.admin.create_user({
                'email': usuario['email'],
                'password': usuario['password'],
                'email_confirm': True  # Auto-confirmar email
            })
            
            if auth_response.user:
                user_id = auth_response.user.id
                print(f"   ✅ Usuario creado en Auth (UUID: {user_id})")
                
                # 2. Vincular con tabla users
                data = {
                    'auth_user_id': user_id,
                    'email': usuario['email'],
                    'full_name': usuario['full_name'],
                    'role': usuario['role'],
                    'is_active': True
                }
                
                db_response = supabase.table('users').insert(data).execute()
                
                if db_response.data:
                    print(f"   ✅ Usuario vinculado con tabla users")
                    print(f"   👤 Nombre: {usuario['full_name']}")
                    print(f"   🎭 Rol: {usuario['role']}")
                else:
                    print(f"   ⚠️  Error al vincular con tabla users")
                    
            else:
                print(f"   ❌ Error al crear usuario en Auth")
                
        except Exception as e:
            error_msg = str(e)
            if 'already registered' in error_msg.lower() or 'already exists' in error_msg.lower():
                print(f"   ⚠️  Usuario ya existe, intentando vincular...")
                
                # Intentar obtener el usuario existente
                try:
                    # Buscar en auth.users
                    users_response = supabase.auth.admin.list_users()
                    
                    for auth_user in users_response:
                        if auth_user.email == usuario['email']:
                            user_id = auth_user.id
                            
                            # Verificar si ya está en la tabla users
                            existing = supabase.table('users').select('*').eq('auth_user_id', user_id).execute()
                            
                            if not existing.data:
                                # Vincular
                                data = {
                                    'auth_user_id': user_id,
                                    'email': usuario['email'],
                                    'full_name': usuario['full_name'],
                                    'role': usuario['role'],
                                    'is_active': True
                                }
                                supabase.table('users').insert(data).execute()
                                print(f"   ✅ Usuario vinculado exitosamente")
                            else:
                                print(f"   ℹ️  Usuario ya está vinculado")
                            break
                            
                except Exception as e2:
                    print(f"   ❌ Error: {str(e2)}")
            else:
                print(f"   ❌ Error: {error_msg}")
        
        print()  # Línea en blanco
    
    # Mostrar resumen
    print("\n" + "="*60)
    print("📊 RESUMEN DE USUARIOS CREADOS")
    print("="*60 + "\n")
    
    try:
        usuarios_db = supabase.table('users').select('*').execute()
        
        if usuarios_db.data:
            print(f"Total de usuarios: {len(usuarios_db.data)}\n")
            
            for user in usuarios_db.data:
                print(f"👤 {user['full_name']}")
                print(f"   ✉️  Email: {user['email']}")
                print(f"   🎭 Rol: {user['role']}")
                print(f"   ✅ Activo: {'Sí' if user['is_active'] else 'No'}")
                print()
        else:
            print("⚠️  No se encontraron usuarios en la base de datos")
            
    except Exception as e:
        print(f"❌ Error al obtener usuarios: {str(e)}")
    
    print("="*60)
    print("\n🎉 ¡Proceso completado!")
    print("\n🔑 Puedes hacer login con:")
    print("   Email: cajero@yappita.com")
    print("   Password: cajero123")
    print()

if __name__ == '__main__':
    crear_usuarios()
