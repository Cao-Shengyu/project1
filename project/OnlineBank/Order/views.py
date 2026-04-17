from django.shortcuts import render
from .models import Order
from Ticket.models import Ticket
from Scenic.models import Scenic
from rest_framework.decorators import api_view
from rest_framework.response import Response

# Create your views here.
@api_view(['POST'])
def order_list(request):
    user_id = request.data.get('user_id')
    orders = Order.objects.filter(user_id=user_id)
    order_data = []
    for order in orders:
        scenic_name = ''
        try:
            scenic_name = Ticket.objects.get(ticket_id=order.ticket_id).scenic_name
        except Ticket.DoesNotExist:
            scenic_name = ''

        order_data.append({
            'id': order.order_id,
            'order_id': order.order_id,
            'user_id': order.user_id,
            'ticket_type': order.ticket_type,
            'ticket_id': order.ticket_id,
            'quantity': order.quantity,
            'total_price': order.total_price,
            'order_date': order.order_date,
            'ticket_date': order.ticket_date,
            'status': order.status,
            'img_url': order.img_url,
            'scenic_name': scenic_name,
        })
    return Response(order_data)

@api_view(['POST'])
def create_order(request):
    user_id = request.data.get('user_id')
    ticket_id = request.data.get('ticket_id')
    ticket_type = request.data.get('ticket_type')
    ticket_type = '成人'
    quantity = request.data.get('quantity')
    quantity = int(quantity)
    ticket_date = request.data.get('ticket_date')
    # 实现将4-15转化成2026-04-15的格式
    ticket_date = '2026-0' + ticket_date
    img_url = request.data.get('img_url')
    img_url = img_url if img_url else ''
    print(ticket_date)

    total_price = quantity * Ticket.objects.get(ticket_id=ticket_id).price

    order = Order.objects.create(
        user_id=user_id,
        ticket_id=ticket_id,
        ticket_type=ticket_type,
        quantity=quantity,
        total_price=total_price,
        ticket_date=ticket_date,
        img_url=img_url
    )
    return Response({'message': 'Order created successfully', 'order_id': order.order_id})

@api_view(['POST'])
def pay_order(request):
    order_id = request.data.get('order_id')
    try:
        order = Order.objects.get(order_id=order_id)
    except Order.DoesNotExist:
        return Response({'message': 'Order not found'}, status=404)

    if order.status != 'Pending':
        return Response({'message': 'Order cannot be paid'}, status=400)

    try:
        ticket = Ticket.objects.get(ticket_id=order.ticket_id)
    except Ticket.DoesNotExist:
        return Response({'message': 'Ticket not found'}, status=404)

    if ticket.stock < order.quantity:
        return Response({'message': 'Not enough stock'}, status=400)

    ticket.stock -= order.quantity
    ticket.save()

    try:
        scenic = Scenic.objects.get(scenic_name=ticket.scenic_name)
        scenic.visitor_count += order.quantity
        scenic.save()
    except Scenic.DoesNotExist:
        pass

    order.status = 'Paid'
    order.save()
    return Response({'message': 'Order paid successfully', 'order_id': order.order_id})

@api_view(['POST'])
def cancel_order(request):
    order_id = request.data.get('order_id')
    try:
        order = Order.objects.get(order_id=order_id)
    except Order.DoesNotExist:
        return Response({'message': 'Order not found'}, status=404)

    if order.status != 'Pending':
        return Response({'message': 'Order cannot be cancelled'}, status=400)

    try:
        ticket = Ticket.objects.get(ticket_id=order.ticket_id)
        ticket.stock += order.quantity
        ticket.save()
    except Ticket.DoesNotExist:
        pass

    try:
        scenic = Scenic.objects.get(scenic_name=ticket.scenic_name)
        scenic.visitor_count -= order.quantity
        scenic.save()
    except Exception:
        pass

    order.status = 'Cancelled'
    order.save()
    return Response({'message': 'Order cancelled successfully', 'order_id': order.order_id})

