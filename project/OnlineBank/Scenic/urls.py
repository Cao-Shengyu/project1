from django.urls import path, include
from . import views

urlpatterns = [
    path('', views.scenic_list, name='scenic_list'),
    path('<int:scenic_id>/', views.scenic_detail, name='scenic_detail'),
    path('renew_rating/', views.renew_rating, name='renew_rating'),
    path('select_from_location/', views.select_from_location, name='select_from_location'),
    path('select_from_category/', views.select_from_category, name='select_from_category'),
]