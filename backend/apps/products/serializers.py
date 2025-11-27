from rest_framework import serializers
from .models import Category, Product, StockAlert


class CategorySerializer(serializers.ModelSerializer):
    """
    Serializer para categorías
    """
    product_count = serializers.SerializerMethodField()
    
    class Meta:
        model = Category
        fields = [
            'id',
            'name',
            'description',
            'icon',
            'color',
            'is_active',
            'product_count',
            'created_at'
        ]
    
    def get_product_count(self, obj):
        return obj.products.filter(is_active=True).count()


class ProductSerializer(serializers.ModelSerializer):
    """
    Serializer para productos
    """
    category_name = serializers.CharField(source='category.name', read_only=True)
    is_low_stock = serializers.ReadOnlyField()
    stock_status = serializers.ReadOnlyField()
    
    class Meta:
        model = Product
        fields = [
            'id',
            'name',
            'price',
            'unit',
            'category',
            'category_name',
            'image_url',
            'stock',
            'min_stock',
            'is_low_stock',
            'stock_status',
            'is_active',
            'created_at',
            'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']


class ProductListSerializer(serializers.ModelSerializer):
    """
    Serializer simplificado para listado de productos
    """
    category_name = serializers.CharField(source='category.name', read_only=True)
    
    class Meta:
        model = Product
        fields = [
            'id',
            'name',
            'price',
            'unit',
            'category_name',
            'image_url',
            'stock',
            'is_active'
        ]


class StockAlertSerializer(serializers.ModelSerializer):
    """
    Serializer para alertas de stock
    """
    class Meta:
        model = StockAlert
        fields = [
            'id',
            'product',
            'product_name',
            'current_stock',
            'min_stock',
            'alert_date',
            'is_resolved'
        ]
