from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import SalesViewSet

router = DefaultRouter()
router.register(r'', SalesViewSet, basename='sale')

urlpatterns = [
    path('', include(router.urls)),
]
