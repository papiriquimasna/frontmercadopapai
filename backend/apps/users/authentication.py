from rest_framework import authentication, exceptions
from django.conf import settings
from supabase import create_client, Client
from .models import User
import jwt


class SupabaseAuthentication(authentication.BaseAuthentication):
    """
    Autenticación personalizada usando Supabase JWT
    """
    
    def __init__(self):
        self.supabase: Client = create_client(
            settings.SUPABASE_URL,
            settings.SUPABASE_ANON_KEY
        )
    
    def authenticate(self, request):
        auth_header = request.META.get('HTTP_AUTHORIZATION', '')
        
        if not auth_header or not auth_header.startswith('Bearer '):
            return None
        
        token = auth_header.split(' ')[1]
        
        try:
            # Verificar el token con Supabase
            response = self.supabase.auth.get_user(token)
            
            if not response or not response.user:
                raise exceptions.AuthenticationFailed('Token inválido')
            
            supabase_user = response.user
            
            # Buscar o crear el usuario en nuestra base de datos
            try:
                user = User.objects.get(auth_user_id=supabase_user.id)
                
                if not user.is_active:
                    raise exceptions.AuthenticationFailed('Usuario inactivo')
                
                return (user, token)
                
            except User.DoesNotExist:
                raise exceptions.AuthenticationFailed('Usuario no encontrado en el sistema')
        
        except jwt.ExpiredSignatureError:
            raise exceptions.AuthenticationFailed('Token expirado')
        except jwt.InvalidTokenError:
            raise exceptions.AuthenticationFailed('Token inválido')
        except Exception as e:
            raise exceptions.AuthenticationFailed(f'Error de autenticación: {str(e)}')
    
    def authenticate_header(self, request):
        return 'Bearer'
