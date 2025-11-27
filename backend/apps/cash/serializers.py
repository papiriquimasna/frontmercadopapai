from rest_framework import serializers
from .models import CashMovement, CashSession


class CashMovementSerializer(serializers.ModelSerializer):
    """
    Serializer para movimientos de caja
    """
    user_email = serializers.CharField(source='user.email', read_only=True)
    
    class Meta:
        model = CashMovement
        fields = [
            'id',
            'user',
            'user_email',
            'type',
            'amount',
            'note',
            'reference_sale',
            'created_at'
        ]
        read_only_fields = ['id', 'created_at']


class CashSessionSerializer(serializers.ModelSerializer):
    """
    Serializer para sesiones de caja
    """
    user_email = serializers.CharField(source='user.email', read_only=True)
    duration = serializers.SerializerMethodField()
    
    class Meta:
        model = CashSession
        fields = [
            'id',
            'user',
            'user_email',
            'opening_amount',
            'closing_amount',
            'expected_amount',
            'difference',
            'status',
            'opened_at',
            'closed_at',
            'duration',
            'notes'
        ]
        read_only_fields = ['id', 'opened_at', 'closed_at']
    
    def get_duration(self, obj):
        if obj.closed_at and obj.opened_at:
            duration = obj.closed_at - obj.opened_at
            hours = duration.total_seconds() / 3600
            return round(hours, 2)
        return None


class AbrirCajaSerializer(serializers.Serializer):
    """
    Serializer para abrir caja
    """
    opening_amount = serializers.DecimalField(max_digits=10, decimal_places=2, min_value=0)
    note = serializers.CharField(required=False, allow_blank=True)


class CerrarCajaSerializer(serializers.Serializer):
    """
    Serializer para cerrar caja
    """
    closing_amount = serializers.DecimalField(max_digits=10, decimal_places=2, min_value=0)
    note = serializers.CharField(required=False, allow_blank=True)


class RegistrarMovimientoSerializer(serializers.Serializer):
    """
    Serializer para registrar movimiento de caja
    """
    type = serializers.ChoiceField(choices=['ingreso', 'salida'])
    amount = serializers.DecimalField(max_digits=10, decimal_places=2, min_value=0)
    note = serializers.CharField(required=False, allow_blank=True)
