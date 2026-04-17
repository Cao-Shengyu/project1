from django.urls import path
from . import views
urlpatterns = [
    path('send_verification_code/', views.send_verification_code, name='send_verification_code'),
    path('register/', views.register, name='register'),
    path('login_challenge/', views.login_challenge, name='login_challenge'),
    path('login/', views.login, name='login'),
]