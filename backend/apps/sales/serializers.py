from rest_framework import serializers
from .models import SalesHeader, SalesDetail
from apps.products.serializers import ProductListSerializer


class SalesDetailSerializer(serializers.ModelSerializer):
    """
    Serializer para detalle de ventas
    """
    class Meta:
        model = SalesDetail
        fields = [
            'id',
            'product',
            'product_name',
            'quantity',
            'unit_price',
            'subtotal',
            'created_at'
        ]
        read_only_fields = ['id', 'created_at']


class SalesHeaderSerializer(serializers.ModelSerializer):
    """
    Serializer para cabecera de ventas
    """
    details = SalesDetailSerializer(many=True, read_only=True)
    user_email = serializers.CharField(source='user.email', read_only=True)
    user_name = serializers.CharField(source='user.full_name', read_only=True)
    
    class Meta:
        model = SalesHeader
        fields = [
            'id',
            'correlativo',
            'user',
            'user_email',
            'user_name',
            'total',
            'payment_method',
            'tender_amount',
            'change_amount',
            'status',
            'details',
            'created_at'
        ]
        read_only_fields = ['id', 'correlativo', 'created_at']


class SalesListSerializer(serializers.ModelSerializer):
    """
    Serializer simplificado para listado de ventas
    """
    user_email = serializers.CharField(source='user.email', read_only=True)
    items_count = serializers.SerializerMethodField()
    
    class Meta:
        model = SalesHeader
        fields = [
            'id',
            'correlativo',
            'user_email',
            'total',
            'payment_method',
            'status',
            'items_count',
            'created_at'
        ]
    
    def get_items_count(self, obj):
        return obj.details.count()


class RegistrarVentaSerializer(serializers.Serializer):
    """
    Serializer para registrar una venta completa usando la función SQL
    """
    payment_method = serializers.ChoiceField(
        choices=['efectivo', 'yape', 'plin', 'tarjeta']
    )
    tender_amount = serializers.DecimalField(
        max_digits=10,
        decimal_places=2,
        required=False,
        allow_null=True
    )
    items = serializers.ListField(
        child=serializers.DictField(),
        min_length=1
    )
    
    def validate_items(self, value):
        """
        Validar que cada item tenga los campos requeridos
        """
        required_fields = ['product_id', 'quantity', 'unit_price', 'subtotal']
        
        for item in value:
            for field in required_fields:
                if field not in item:
                    raise serializers.ValidationError(
                        f"El campo '{field}' es requerido en cada item"
                    )
        
        return value
