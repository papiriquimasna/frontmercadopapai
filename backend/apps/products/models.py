from django.db import models


class Category(models.Model):
    """
    Modelo de categoría que mapea la tabla categories de Supabase
    """
    id = models.BigAutoField(primary_key=True)
    name = models.CharField(max_length=255, unique=True)
    description = models.TextField(null=True, blank=True)
    icon = models.CharField(max_length=50, null=True, blank=True)
    color = models.CharField(max_length=100, null=True, blank=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'categories'
        managed = False
        ordering = ['name']
        verbose_name = 'Categoría'
        verbose_name_plural = 'Categorías'

    def __str__(self):
        return self.name


class Product(models.Model):
    """
    Modelo de producto que mapea la tabla products de Supabase
    """
    id = models.BigAutoField(primary_key=True)
    name = models.CharField(max_length=255)
    price = models.DecimalField(max_digits=10, decimal_places=2)
    unit = models.CharField(max_length=20, default='kg')
    category = models.ForeignKey(
        Category,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        db_column='category_id',
        related_name='products'
    )
    image_url = models.TextField(null=True, blank=True)
    stock = models.DecimalField(max_digits=10, decimal_places=3, default=0)
    min_stock = models.DecimalField(max_digits=10, decimal_places=3, default=0)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'products'
        managed = False
        ordering = ['name']
        verbose_name = 'Producto'
        verbose_name_plural = 'Productos'

    def __str__(self):
        return f"{self.name} - S/. {self.price}/{self.unit}"

    @property
    def is_low_stock(self):
        """Verifica si el stock está bajo"""
        return self.stock <= self.min_stock

    @property
    def stock_status(self):
        """Retorna el estado del stock"""
        if self.stock <= 0:
            return 'sin_stock'
        elif self.is_low_stock:
            return 'stock_bajo'
        return 'stock_ok'


class StockAlert(models.Model):
    """
    Modelo de alertas de stock que mapea la tabla stock_alerts de Supabase
    """
    id = models.BigAutoField(primary_key=True)
    product = models.ForeignKey(
        Product,
        on_delete=models.CASCADE,
        db_column='product_id',
        related_name='stock_alerts'
    )
    product_name = models.CharField(max_length=255)
    current_stock = models.DecimalField(max_digits=10, decimal_places=3)
    min_stock = models.DecimalField(max_digits=10, decimal_places=3)
    alert_date = models.DateTimeField(auto_now_add=True)
    is_resolved = models.BooleanField(default=False)

    class Meta:
        db_table = 'stock_alerts'
        managed = False
        ordering = ['-alert_date']
        verbose_name = 'Alerta de Stock'
        verbose_name_plural = 'Alertas de Stock'

    def __str__(self):
        return f"Alerta: {self.product_name} - Stock: {self.current_stock}"
