from rest_framework import serializers
from .models import User


class UserSerializer(serializers.ModelSerializer):
    """
    Serializer para el modelo User
    """
    is_admin = serializers.ReadOnlyField()
    is_cajero = serializers.ReadOnlyField()
    
    class Meta:
        model = User
        fields = [
            'id',
            'auth_user_id',
            'email',
            'full_name',
            'role',
            'is_active',
            'is_admin',
            'is_cajero',
            'created_at',
            'updated_at'
        ]
        read_only_fields = ['id', 'auth_user_id', 'created_at', 'updated_at']


class LoginSerializer(serializers.Serializer):
    """
    Serializer para login
    """
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True)


class RegisterSerializer(serializers.Serializer):
    """
    Serializer para registro de usuario
    """
    email = serializers.EmailField()
    password = serializers.CharField(write_only=True, min_length=6)
    full_name = serializers.CharField(max_length=255)
    role = serializers.ChoiceField(choices=['admin', 'cajero'], default='cajero')
