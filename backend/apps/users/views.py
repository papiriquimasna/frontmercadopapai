from rest_framework import status, views, generics
from rest_framework.response import Response
from rest_framework.permissions import AllowAny, IsAuthenticated
from django.conf import settings
from supabase import create_client
from .models import User
from .serializers import UserSerializer, LoginSerializer, RegisterSerializer


class LoginView(views.APIView):
    """
    Vista para login de usuarios usando Supabase Auth
    """
    permission_classes = [AllowAny]
    
    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        email = serializer.validated_data['email']
        password = serializer.validated_data['password']
        
        try:
            supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_ANON_KEY)
            
            # Autenticar con Supabase
            response = supabase.auth.sign_in_with_password({
                "email": email,
                "password": password
            })
            
            if not response.user:
                return Response(
                    {'error': 'Credenciales inválidas'},
                    status=status.HTTP_401_UNAUTHORIZED
                )
            
            # Obtener datos del usuario desde Supabase
            try:
                supabase_client = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
                user_data = supabase_client.table('users').select('*').eq('auth_user_id', response.user.id).execute()
                
                if not user_data.data:
                    return Response(
                        {'error': 'Usuario no encontrado en el sistema'},
                        status=status.HTTP_404_NOT_FOUND
                    )
                
                user_info = user_data.data[0]
                
                if not user_info.get('is_active'):
                    return Response(
                        {'error': 'Usuario inactivo'},
                        status=status.HTTP_403_FORBIDDEN
                    )
                
                return Response({
                    'access_token': response.session.access_token,
                    'refresh_token': response.session.refresh_token,
                    'user': user_info
                })
                
            except Exception as user_error:
                return Response(
                    {'error': f'Error al obtener usuario: {str(user_error)}'},
                    status=status.HTTP_404_NOT_FOUND
                )
        
        except Exception as e:
            return Response(
                {'error': f'Error al iniciar sesión: {str(e)}'},
                status=status.HTTP_400_BAD_REQUEST
            )


class RegisterView(views.APIView):
    """
    Vista para registro de nuevos usuarios
    """
    permission_classes = [AllowAny]  # Cambiar a IsAdminUser en producción
    
    def post(self, request):
        serializer = RegisterSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        email = serializer.validated_data['email']
        password = serializer.validated_data['password']
        full_name = serializer.validated_data['full_name']
        role = serializer.validated_data['role']
        
        try:
            supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_SERVICE_KEY)
            
            # Crear usuario en Supabase Auth
            auth_response = supabase.auth.admin.create_user({
                "email": email,
                "password": password,
                "email_confirm": True
            })
            
            if not auth_response.user:
                return Response(
                    {'error': 'Error al crear usuario en Auth'},
                    status=status.HTTP_400_BAD_REQUEST
                )
            
            # Crear perfil en nuestra BD
            user = User.objects.create(
                auth_user_id=auth_response.user.id,
                email=email,
                full_name=full_name,
                role=role,
                is_active=True
            )
            
            return Response(
                {
                    'message': 'Usuario creado exitosamente',
                    'user': UserSerializer(user).data
                },
                status=status.HTTP_201_CREATED
            )
        
        except Exception as e:
            return Response(
                {'error': f'Error al registrar usuario: {str(e)}'},
                status=status.HTTP_400_BAD_REQUEST
            )


class LogoutView(views.APIView):
    """
    Vista para cerrar sesión
    """
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        try:
            supabase = create_client(settings.SUPABASE_URL, settings.SUPABASE_ANON_KEY)
            supabase.auth.sign_out()
            
            return Response({'message': 'Sesión cerrada exitosamente'})
        
        except Exception as e:
            return Response(
                {'error': f'Error al cerrar sesión: {str(e)}'},
                status=status.HTTP_400_BAD_REQUEST
            )


class MeView(generics.RetrieveAPIView):
    """
    Vista para obtener información del usuario autenticado
    """
    serializer_class = UserSerializer
    permission_classes = [IsAuthenticated]
    
    def get_object(self):
        return self.request.user


class UserListView(generics.ListAPIView):
    """
    Vista para listar usuarios (solo admin)
    """
    serializer_class = UserSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        user = self.request.user
        
        # Solo admin puede ver todos los usuarios
        if user.is_admin:
            return User.objects.all()
        
        # Cajeros solo se ven a sí mismos
        return User.objects.filter(id=user.id)
