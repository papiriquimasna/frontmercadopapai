from rest_framework import viewsets, status, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.db import connection
from django.db.models import Sum, Count, Q
from datetime import datetime, timedelta
import json
from .models import SalesHeader, SalesDetail
from .serializers import (
    SalesHeaderSerializer,
    SalesListSerializer,
    RegistrarVentaSerializer
)


class SalesViewSet(viewsets.ReadOnlyModelViewSet):
    """
    ViewSet para gestión de ventas
    """
    permission_classes = [IsAuthenticated]
    filter_backends = [filters.SearchFilter, filters.OrderingFilter]
    search_fields = ['correlativo', 'user__email']
    ordering_fields = ['created_at', 'total']
    ordering = ['-created_at']
    
    def get_serializer_class(self):
        if self.action == 'list':
            return SalesListSerializer
        return SalesHeaderSerializer
    
    def get_queryset(self):
        user = self.request.user
        queryset = SalesHeader.objects.select_related('user').prefetch_related('details')
        
        # Cajeros solo ven sus propias ventas
        if not user.is_admin:
            queryset = queryset.filter(user=user)
        
        # Filtrar por fecha
        date_from = self.request.query_params.get('date_from', None)
        date_to = self.request.query_params.get('date_to', None)
        
        if date_from:
            queryset = queryset.filter(created_at__gte=date_from)
        if date_to:
            queryset = queryset.filter(created_at__lte=date_to)
        
        # Filtrar por método de pago
        payment_method = self.request.query_params.get('payment_method', None)
        if payment_method:
            queryset = queryset.filter(payment_method=payment_method)
        
        # Filtrar por estado
        status_filter = self.request.query_params.get('status', None)
        if status_filter:
            queryset = queryset.filter(status=status_filter)
        
        return queryset
    
    @action(detail=False, methods=['post'])
    def registrar_venta(self, request):
        """
        Registrar una venta completa usando la función SQL fn_registrar_venta
        """
        serializer = RegistrarVentaSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        user_id = str(request.user.id)
        payment_method = serializer.validated_data['payment_method']
        tender_amount = serializer.validated_data.get('tender_amount')
        items = serializer.validated_data['items']
        
        try:
            with connection.cursor() as cursor:
                # Llamar a la función SQL
                cursor.execute("""
                    SELECT * FROM fn_registrar_venta(
                        %s::UUID,
                        %s::TEXT,
                        %s::NUMERIC,
                        %s::JSONB
                    )
                """, [
                    user_id,
                    payment_method,
                    tender_amount,
                    json.dumps(items)
                ])
                
                result = cursor.fetchone()
                
                if result:
                    sale_id, total, change, correlativo, status_result, message = result
                    
                    if status_result == 'success':
                        # Obtener la venta completa
                        sale = SalesHeader.objects.get(id=sale_id)
                        
                        return Response({
                            'status': 'success',
                            'message': message,
                            'sale': SalesHeaderSerializer(sale).data
                        }, status=status.HTTP_201_CREATED)
                    else:
                        return Response({
                            'status': 'error',
                            'message': message
                        }, status=status.HTTP_400_BAD_REQUEST)
        
        except Exception as e:
            return Response({
                'status': 'error',
                'message': f'Error al registrar venta: {str(e)}'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    @action(detail=False, methods=['get'])
    def estadisticas(self, request):
        """
        Obtener estadísticas de ventas
        """
        user = request.user
        queryset = self.get_queryset()
        
        # Filtrar por fecha (hoy por defecto)
        date_from = request.query_params.get('date_from', datetime.now().date())
        date_to = request.query_params.get('date_to', datetime.now().date())
        
        queryset = queryset.filter(
            created_at__date__gte=date_from,
            created_at__date__lte=date_to,
            status='completed'
        )
        
        # Calcular estadísticas
        stats = queryset.aggregate(
            total_vendido=Sum('total'),
            numero_ventas=Count('id'),
            total_efectivo=Sum('total', filter=Q(payment_method='efectivo')),
            total_yape=Sum('total', filter=Q(payment_method='yape')),
            total_plin=Sum('total', filter=Q(payment_method='plin')),
            total_tarjeta=Sum('total', filter=Q(payment_method='tarjeta')),
        )
        
        return Response({
            'date_from': date_from,
            'date_to': date_to,
            'total_vendido': stats['total_vendido'] or 0,
            'numero_ventas': stats['numero_ventas'] or 0,
            'por_metodo_pago': {
                'efectivo': stats['total_efectivo'] or 0,
                'yape': stats['total_yape'] or 0,
                'plin': stats['total_plin'] or 0,
                'tarjeta': stats['total_tarjeta'] or 0,
            }
        })
    
    @action(detail=False, methods=['get'])
    def productos_mas_vendidos(self, request):
        """
        Obtener los productos más vendidos
        """
        limit = int(request.query_params.get('limit', 10))
        
        # Filtrar por fecha
        date_from = request.query_params.get('date_from')
        date_to = request.query_params.get('date_to')
        
        queryset = SalesDetail.objects.select_related('product')
        
        if date_from:
            queryset = queryset.filter(sale__created_at__gte=date_from)
        if date_to:
            queryset = queryset.filter(sale__created_at__lte=date_to)
        
        # Agrupar y ordenar
        productos = queryset.values(
            'product_id',
            'product_name'
        ).annotate(
            cantidad_vendida=Sum('quantity'),
            total_vendido=Sum('subtotal'),
            numero_ventas=Count('sale_id', distinct=True)
        ).order_by('-cantidad_vendida')[:limit]
        
        return Response(list(productos))
