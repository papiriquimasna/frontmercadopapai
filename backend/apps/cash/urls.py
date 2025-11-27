from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CashMovementViewSet, CashSessionViewSet

router = DefaultRouter()
router.register(r'movements', CashMovementViewSet, basename='cash-movement')
router.register(r'sessions', CashSessionViewSet, basename='cash-session')

urlpatterns = [
    path('', include(router.urls)),
]
