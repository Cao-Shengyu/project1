from django.shortcuts import render
from .models import Ticket
from rest_framework.decorators import api_view
from rest_framework.response import Response

# Create your views here.
@api_view(['POST'])
def ticket_list(request):
    scenic_name = request.data.get('scenic_name')
    date = request.data.get('date')
    print(f"Received ticket list request: scenic_name={scenic_name}, date={date}")
    tickets = Ticket.objects.filter(scenic_name=scenic_name, date=date)
    ticket_data = []
    for ticket in tickets:
        ticket_data.append({
            'ticket_id': ticket.ticket_id,
            'scenic_name': ticket.scenic_name,
            'date': ticket.date,
            'price': ticket.price,
            'stock': ticket.stock,
        })
    return Response(ticket_data)


    
