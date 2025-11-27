from django.db import models
from apps.users.models import User
from apps.products.models import Product


class SalesHeader(models.Model):
    """
    Modelo de cabecera de ventas que mapea la tabla sales_header de Supabase
    """
    STATUS_CHOICES = [
        ('pending', 'Pendiente'),
        ('completed', 'Completada'),
        ('cancelled', 'Cancelada'),
    ]
    
    PAYMENT_METHOD_CHOICES = [
        ('efectivo', 'Efectivo'),
        ('yape', 'Yape'),
        ('plin', 'Plin'),
        ('tarjeta', 'Tarjeta'),
    ]
    
    id = models.BigAutoField(primary_key=True)
    correlativo = models.CharField(max_length=50, unique=True, null=True, blank=True)
    user = models.ForeignKey(
        User,
        on_delete=models.RESTRICT,
        db_column='user_id',
        related_name='sales'
    )
    total = models.DecimalField(max_digits=10, decimal_places=2)
    payment_method = models.CharField(max_length=20, choices=PAYMENT_METHOD_CHOICES)
    tender_amount = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    change_amount = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='completed')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'sales_header'
        managed = False
        ordering = ['-created_at']
        verbose_name = 'Venta'
        verbose_name_plural = 'Ventas'

    def __str__(self):
        return f"{self.correlativo} - S/. {self.total}"


class SalesDetail(models.Model):
    """
    Modelo de detalle de ventas que mapea la tabla sales_detail de Supabase
    """
    id = models.BigAutoField(primary_key=True)
    sale = models.ForeignKey(
        SalesHeader,
        on_delete=models.CASCADE,
        db_column='sale_id',
        related_name='details'
    )
    product = models.ForeignKey(
        Product,
        on_delete=models.RESTRICT,
        db_column='product_id',
        related_name='sale_details'
    )
    product_name = models.CharField(max_length=255)
    quantity = models.DecimalField(max_digits=10, decimal_places=3)
    unit_price = models.DecimalField(max_digits=10, decimal_places=2)
    subtotal = models.DecimalField(max_digits=10, decimal_places=2)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'sales_detail'
        managed = False
        ordering = ['id']
        verbose_name = 'Detalle de Venta'
        verbose_name_plural = 'Detalles de Venta'

    def __str__(self):
        return f"{self.product_name} x {self.quantity}"
