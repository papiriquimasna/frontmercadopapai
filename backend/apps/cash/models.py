from django.db import models
from apps.users.models import User
from apps.sales.models import SalesHeader


class CashMovement(models.Model):
    """
    Modelo de movimientos de caja que mapea la tabla cash_movements de Supabase
    """
    TYPE_CHOICES = [
        ('apertura', 'Apertura'),
        ('ingreso', 'Ingreso'),
        ('salida', 'Salida'),
        ('cierre', 'Cierre'),
    ]
    
    id = models.BigAutoField(primary_key=True)
    user = models.ForeignKey(
        User,
        on_delete=models.RESTRICT,
        db_column='user_id',
        related_name='cash_movements'
    )
    type = models.CharField(max_length=20, choices=TYPE_CHOICES)
    amount = models.DecimalField(max_digits=10, decimal_places=2)
    note = models.TextField(null=True, blank=True)
    reference_sale = models.ForeignKey(
        SalesHeader,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        db_column='reference_sale_id',
        related_name='cash_movements'
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'cash_movements'
        managed = False
        ordering = ['-created_at']
        verbose_name = 'Movimiento de Caja'
        verbose_name_plural = 'Movimientos de Caja'

    def __str__(self):
        return f"{self.type} - S/. {self.amount}"


class CashSession(models.Model):
    """
    Modelo de sesiones de caja que mapea la tabla cash_sessions de Supabase
    """
    STATUS_CHOICES = [
        ('open', 'Abierta'),
        ('closed', 'Cerrada'),
    ]
    
    id = models.BigAutoField(primary_key=True)
    user = models.ForeignKey(
        User,
        on_delete=models.RESTRICT,
        db_column='user_id',
        related_name='cash_sessions'
    )
    opening_amount = models.DecimalField(max_digits=10, decimal_places=2)
    closing_amount = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    expected_amount = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    difference = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='open')
    opened_at = models.DateTimeField(auto_now_add=True)
    closed_at = models.DateTimeField(null=True, blank=True)
    notes = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'cash_sessions'
        managed = False
        ordering = ['-opened_at']
        verbose_name = 'Sesión de Caja'
        verbose_name_plural = 'Sesiones de Caja'

    def __str__(self):
        return f"Sesión {self.id} - {self.status}"
