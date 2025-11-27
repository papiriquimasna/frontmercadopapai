from django.db import models
import uuid


class User(models.Model):
    """
    Modelo de usuario que mapea la tabla users de Supabase
    """
    ROLE_CHOICES = [
        ('admin', 'Administrador'),
        ('cajero', 'Cajero'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    auth_user_id = models.UUIDField(unique=True)
    email = models.EmailField(unique=True)
    full_name = models.CharField(max_length=255, null=True, blank=True)
    role = models.CharField(max_length=10, choices=ROLE_CHOICES)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'users'
        managed = False  # Django no gestiona esta tabla, ya existe en Supabase
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.email} ({self.role})"

    @property
    def is_admin(self):
        return self.role == 'admin'

    @property
    def is_cajero(self):
        return self.role == 'cajero'
