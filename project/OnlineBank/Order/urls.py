from django.urls import path
from . import views
urlpatterns = [
    path('list/', views.order_list, name='order_list'),
    path('create/', views.create_order, name='create_order'),
    path('pay/', views.pay_order, name='pay_order'),
    path('cancel/', views.cancel_order, name='cancel_order'),   
]