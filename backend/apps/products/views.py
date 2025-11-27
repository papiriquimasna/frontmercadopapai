from rest_framework import viewsets, filters, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.db.models import Q
from .models import Category, Product, StockAlert
from .serializers import (
    CategorySerializer,
    ProductSerializer,
    ProductListSerializer,
    StockAlertSerializer
)


class CategoryViewSet(viewsets.ModelViewSet):
    """
    ViewSet para gestión de categorías
    """
    queryset = Category.objects.filter(is_active=True)
    serializer_class = CategorySerializer
    permission_classes = [IsAuthenticated]
    filter_backends = [filters.SearchFilter, filters.OrderingFilter]
    search_fields = ['name', 'description']
    ordering_fields = ['name', 'created_at']
    ordering = ['name']
    
    def get_permissions(self):
        # Solo admin puede crear, actualizar o eliminar
        if self.action in ['create', 'update', 'partial_update', 'destroy']:
            from rest_framework.permissions import IsAdminUser
            return [IsAdminUser()]
        return super().get_permissions()


class ProductViewSet(viewsets.ModelViewSet):
    """
    ViewSet para gestión de productos
    """
    queryset = Product.objects.select_related('category').filter(is_active=True)
    permission_classes = [IsAuthenticated]
    filter_backends = [filters.SearchFilter, filters.OrderingFilter]
    search_fields = ['name', 'category__name']
    ordering_fields = ['name', 'price', 'stock', 'created_at']
    ordering = ['name']
    
    def get_serializer_class(self):
        if self.action == 'list':
            return ProductListSerializer
        return ProductSerializer
    
    def get_permissions(self):
        # Solo admin puede crear, actualizar o eliminar
        if self.action in ['create', 'update', 'partial_update', 'destroy']:
            from rest_framework.permissions import IsAdminUser
            return [IsAdminUser()]
        return super().get_permissions()
    
    def get_queryset(self):
        queryset = super().get_queryset()
        
        # Filtrar por categoría
        category_id = self.request.query_params.get('category', None)
        if category_id:
            queryset = queryset.filter(category_id=category_id)
        
        # Filtrar por stock bajo
        low_stock = self.request.query_params.get('low_stock', None)
        if low_stock == 'true':
            queryset = queryset.filter(stock__lte=models.F('min_stock'))
        
        # Filtrar por búsqueda
        search = self.request.query_params.get('search', None)
        if search:
            queryset = queryset.filter(
                Q(name__icontains=search) |
                Q(category__name__icontains=search)
            )
        
        return queryset
    
    @action(detail=False, methods=['get'])
    def low_stock(self, request):
        """
        Endpoint para obtener productos con stock bajo
        """
        products = self.get_queryset().filter(stock__lte=models.F('min_stock'))
        serializer = self.get_serializer(products, many=True)
        return Response(serializer.data)
    
    @action(detail=True, methods=['post'])
    def update_stock(self, request, pk=None):
        """
        Endpoint para actualizar stock de un producto
        """
        product = self.get_object()
        new_stock = request.data.get('stock')
        
        if new_stock is None:
            return Response(
                {'error': 'El campo stock es requerido'},
                status=status.HTTP_400_BAD_REQUEST
            )
        
        try:
            product.stock = float(new_stock)
            product.save()
            
            return Response({
                'message': 'Stock actualizado exitosamente',
                'product': ProductSerializer(product).data
            })
        except ValueError:
            return Response(
                {'error': 'Valor de stock inválido'},
                status=status.HTTP_400_BAD_REQUEST
            )


class StockAlertViewSet(viewsets.ReadOnlyModelViewSet):
    """
    ViewSet para alertas de stock (solo lectura)
    """
    queryset = StockAlert.objects.filter(is_resolved=False)
    serializer_class = StockAlertSerializer
    permission_classes = [IsAuthenticated]
    ordering = ['-alert_date']
    
    @action(detail=True, methods=['post'])
    def resolve(self, request, pk=None):
        """
        Marcar una alerta como resuelta
        """
        alert = self.get_object()
        alert.is_resolved = True
        alert.save()
        
        return Response({
            'message': 'Alerta marcada como resuelta',
            'alert': self.get_serializer(alert).data
        })
