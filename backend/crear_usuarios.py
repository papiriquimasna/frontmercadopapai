#!/usr/bin/env python
"""
Script para crear usuarios en Supabase Auth y vincularlos con la tabla users
Ejecutar: python crear_usuarios.py
"""

import os
import sys
from pathlib import Path
from dotenv import load_dotenv
from supabase import create_client, Client

# Cargar variables de entorno
load_dotenv()

SUPABASE_URL = os.getenv('SUPABASE_URL')
SUPABASE_SERVICE_KEY = os.getenv('SUPABASE_SERVICE_KEY')

def crear_usuario(email: str, password: str, full_name: str, role: str):
    """Crear usuario en Supabase Auth y vincularlo con la tabla users"""
    
    print(f"\n{'='*60}")
    print(f"Creando usuario: {email}")
    print(f"{'='*60}")
    
    try:
        # Crear cliente con service_role key (tiene permisos de admin)
        supabase: Client = create_client(SUPABASE_URL, SUPABASE_SERVICE_KEY)
        
        # 1. Crear usuario en Supabase Auth
        print(f"1. Creando usuario en Supabase Auth...")
        auth_response = supabase.auth.admin.create_user({
            "email": email,
            "password": password,
            "email_confirm": True  # Auto-confirmar email
        })
        
        if not auth_response.user:
            print(f"❌ Error: No se pudo crear el usuario en Auth")
            return False
        
        user_id = auth_response.user.id
        print(f"✅ Usuario creado en Auth con UUID: {user_id}")
        
        # 2. Vincular con la tabla users
        print(f"2. Vinculando con tabla users...")
        
        # Verificar si ya existe
        existing = supabase.table('users').select('*').eq('auth_user_id', user_id).execute()
        
        if existing.data:
            print(f"⚠️  Usuario ya existe en la tabla users")
            return True
        
        # Insertar en tabla users
        user_data = {
            'auth_user_id': user_id,
            'email': email,
            'full_name': full_name,
            'role': role,
            'is_active': True
        }
        
        result = supabase.table('users').insert(user_data).execute()
        
        if result.data:
            print(f"✅ Usuario vinculado exitosamente")
            print(f"   Email: {email}")
            print(f"   Rol: {role}")
            print(f"   UUID: {user_id}")
            return True
        else:
            print(f"❌ Error al vincular usuario")
            return False
            
    except Exception as e:
        print(f"❌ Error: {str(e)}")
        return False

def main():
    print("\n" + "="*60)
    print("CREACIÓN DE USUARIOS PARA EL POS")
    print("="*60)
    
    if not SUPABASE_URL or not SUPABASE_SERVICE_KEY:
        print("\n❌ Error: Faltan variables de entorno")
        print("Verifica que .env tenga SUPABASE_URL y SUPABASE_SERVICE_KEY")
        return
    
    print(f"\nSupabase URL: {SUPABASE_URL}")
    print(f"Service Key: {SUPABASE_SERVICE_KEY[:20]}...")
    
    # Usuarios a crear
    usuarios = [
        {
            'email': 'admin@verduleria.com',
            'password': 'Admin123!',
            'full_name': 'Administrador Principal',
            'role': 'admin'
        },
        {
            'email': 'cajero1@verduleria.com',
            'password': 'Cajero123!',
            'full_name': 'Juan Pérez',
            'role': 'cajero'
        },
        {
            'email': 'cajero2@verduleria.com',
            'password': 'Cajero123!',
            'full_name': 'María García',
            'role': 'cajero'
        }
    ]
    
    resultados = []
    
    for usuario in usuarios:
        exito = crear_usuario(
            email=usuario['email'],
            password=usuario['password'],
            full_name=usuario['full_name'],
            role=usuario['role']
        )
        resultados.append((usuario['email'], exito))
    
    # Resumen
    print("\n" + "="*60)
    print("RESUMEN")
    print("="*60)
    
    exitosos = sum(1 for _, exito in resultados if exito)
    
    for email, exito in resultados:
        estado = "✅" if exito else "❌"
        print(f"{estado} {email}")
    
    print(f"\nTotal: {exitosos}/{len(resultados)} usuarios creados exitosamente")
    
    if exitosos == len(resultados):
        print("\n🎉 ¡Todos los usuarios fueron creados!")
        print("\nPuedes probar el login con:")
        print("  Email: admin@verduleria.com")
        print("  Password: Admin123!")
        print("\nEjecuta: python test_api.py")
    else:
        print("\n⚠️  Algunos usuarios no se pudieron crear")
        print("Verifica los errores arriba")

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n❌ Operación cancelada por el usuario")
    except Exception as e:
        print(f"\n❌ Error inesperado: {str(e)}")
        import traceback
        traceback.print_exc()
