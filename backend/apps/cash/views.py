from rest_framework import viewsets, status, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from django.db import connection
from datetime import datetime
from .models import CashMovement, CashSession
from .serializers import (
    CashMovementSerializer,
    CashSessionSerializer,
    AbrirCajaSerializer,
    CerrarCajaSerializer,
    RegistrarMovimientoSerializer
)


class CashMovementViewSet(viewsets.ReadOnlyModelViewSet):
    """
    ViewSet para movimientos de caja (solo lectura)
    """
    serializer_class = CashMovementSerializer
    permission_classes = [IsAuthenticated]
    filter_backends = [filters.OrderingFilter]
    ordering = ['-created_at']
    
    def get_queryset(self):
        user = self.request.user
        queryset = CashMovement.objects.select_related('user', 'reference_sale')
        
        # Cajeros solo ven sus propios movimientos
        if not user.is_admin:
            queryset = queryset.filter(user=user)
        
        # Filtrar por fecha
        date = self.request.query_params.get('date', datetime.now().date())
        if date:
            queryset = queryset.filter(created_at__date=date)
        
        # Filtrar por tipo
        movement_type = self.request.query_params.get('type', None)
        if movement_type:
            queryset = queryset.filter(type=movement_type)
        
        return queryset


class CashSessionViewSet(viewsets.ReadOnlyModelViewSet):
    """
    ViewSet para sesiones de caja
    """
    serializer_class = CashSessionSerializer
    permission_classes = [IsAuthenticated]
    ordering = ['-opened_at']
    
    def get_queryset(self):
        user = self.request.user
        queryset = CashSession.objects.select_related('user')
        
        # Cajeros solo ven sus propias sesiones
        if not user.is_admin:
            queryset = queryset.filter(user=user)
        
        # Filtrar por estado
        status_filter = self.request.query_params.get('status', None)
        if status_filter:
            queryset = queryset.filter(status=status_filter)
        
        return queryset
    
    @action(detail=False, methods=['post'])
    def abrir_caja(self, request):
        """
        Abrir caja usando la función SQL fn_abrir_caja
        """
        serializer = AbrirCajaSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        user_id = str(request.user.id)
        opening_amount = serializer.validated_data['opening_amount']
        note = serializer.validated_data.get('note', '')
        
        try:
            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT * FROM fn_abrir_caja(%s::UUID, %s::NUMERIC, %s::TEXT)
                """, [user_id, opening_amount, note])
                
                result = cursor.fetchone()
                
                if result:
                    session_id, status_result, message = result
                    
                    if status_result == 'success':
                        session = CashSession.objects.get(id=session_id)
                        return Response({
                            'status': 'success',
                            'message': message,
                            'session': CashSessionSerializer(session).data
                        }, status=status.HTTP_201_CREATED)
                    else:
                        return Response({
                            'status': 'error',
                            'message': message
                        }, status=status.HTTP_400_BAD_REQUEST)
        
        except Exception as e:
            return Response({
                'status': 'error',
                'message': f'Error al abrir caja: {str(e)}'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    @action(detail=False, methods=['post'])
    def cerrar_caja(self, request):
        """
        Cerrar caja usando la función SQL fn_cerrar_caja
        """
        serializer = CerrarCajaSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        user_id = str(request.user.id)
        closing_amount = serializer.validated_data['closing_amount']
        note = serializer.validated_data.get('note', '')
        
        try:
            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT * FROM fn_cerrar_caja(%s::UUID, %s::NUMERIC, %s::TEXT)
                """, [user_id, closing_amount, note])
                
                result = cursor.fetchone()
                
                if result:
                    session_id, expected, difference, status_result, message = result
                    
                    if status_result == 'success':
                        session = CashSession.objects.get(id=session_id)
                        return Response({
                            'status': 'success',
                            'message': message,
                            'session': CashSessionSerializer(session).data,
                            'expected_amount': float(expected),
                            'difference': float(difference)
                        })
                    else:
                        return Response({
                            'status': 'error',
                            'message': message
                        }, status=status.HTTP_400_BAD_REQUEST)
        
        except Exception as e:
            return Response({
                'status': 'error',
                'message': f'Error al cerrar caja: {str(e)}'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    @action(detail=False, methods=['get'])
    def validar_apertura(self, request):
        """
        Validar si el usuario tiene caja abierta usando fn_validar_apertura_caja
        """
        user_id = str(request.user.id)
        
        try:
            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT * FROM fn_validar_apertura_caja(%s::UUID)
                """, [user_id])
                
                result = cursor.fetchone()
                
                if result:
                    has_open, session_id, opening_amount, opened_at, message = result
                    
                    return Response({
                        'has_open_session': has_open,
                        'session_id': session_id,
                        'opening_amount': float(opening_amount) if opening_amount else 0,
                        'opened_at': opened_at,
                        'message': message
                    })
        
        except Exception as e:
            return Response({
                'status': 'error',
                'message': f'Error al validar apertura: {str(e)}'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    @action(detail=False, methods=['get'])
    def dashboard(self, request):
        """
        Obtener dashboard de caja usando fn_obtener_dashboard_caja
        """
        user_id = str(request.user.id)
        date = request.query_params.get('date', datetime.now().date())
        
        try:
            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT * FROM fn_obtener_dashboard_caja(%s::UUID, %s::DATE)
                """, [user_id, date])
                
                result = cursor.fetchone()
                
                if result:
                    (total_vendido, total_efectivo, total_yape, total_plin, 
                     total_tarjeta, numero_ventas, apertura_caja, total_ingresos,
                     total_salidas, saldo_actual, tiene_caja_abierta) = result
                    
                    return Response({
                        'date': date,
                        'total_vendido': float(total_vendido),
                        'por_metodo_pago': {
                            'efectivo': float(total_efectivo),
                            'yape': float(total_yape),
                            'plin': float(total_plin),
                            'tarjeta': float(total_tarjeta),
                        },
                        'numero_ventas': numero_ventas,
                        'movimientos_caja': {
                            'apertura': float(apertura_caja),
                            'ingresos': float(total_ingresos),
                            'salidas': float(total_salidas),
                            'saldo_actual': float(saldo_actual),
                        },
                        'tiene_caja_abierta': tiene_caja_abierta
                    })
        
        except Exception as e:
            return Response({
                'status': 'error',
                'message': f'Error al obtener dashboard: {str(e)}'
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
    
    @action(detail=False, methods=['post'])
    def registrar_movimiento(self, request):
        """
        Registrar un movimiento de caja (ingreso o salida)
        """
        serializer = RegistrarMovimientoSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        try:
            movement = CashMovement.objects.create(
                user=request.user,
                type=serializer.validated_data['type'],
                amount=serializer.validated_data['amount'],
                note=serializer.validated_data.get('note', '')
            )
            
            return Response({
                'status': 'success',
                'message': 'Movimiento registrado exitosamente',
                'movement': CashMovementSerializer(movement).data
            }, status=status.HTTP_201_CREATED)
        
        except Exception as e:
            return Response({
                'status': 'error',
                'message': f'Error al registrar movimiento: {str(e)}'
            }, status=status.HTTP_400_BAD_REQUEST)
