from django.shortcuts import render
from .models import Scenic
from rest_framework.decorators import api_view
from rest_framework.response import Response

# Create your views here.
@api_view(['GET'])
def scenic_list(request):
    scenics = Scenic.objects.all()
    scenic_data = []
    for scenic in scenics:
        scenic_data.append({
            'id': scenic.id,
            'name': scenic.name,
            'description': scenic.description,
            'location': scenic.location,
            'image_url': scenic.image_url,
            'category': scenic.category,
            'visitor_count': scenic.visitor_count,
            'rating': scenic.rating,
        })
    return Response(scenic_data)

@api_view(['GET'])
def scenic_detail(request, scenic_id):
    try:
        scenic = Scenic.objects.get(id=scenic_id)
        scenic_data = {
            'id': scenic.id,
            'name': scenic.name,
            'description': scenic.description,
            'location': scenic.location,
            'image_url': scenic.image_url,
            'category': scenic.category,
            'rating': scenic.rating,
            'visitor_count': scenic.visitor_count,
        }
        return Response(scenic_data)
    except Scenic.DoesNotExist:
        return Response({'error': 'Scenic not found'}, status=404)
    
@api_view(['POST'])
def renew_rating(request):
    scenic_id = request.data.get('scenic_id')
    rate = request.data.get('rate')
    rate = float(rate)
    if rate < 0 or rate > 5:
        return Response({'error': 'Invalid rating value'}, status=400)
    try:
        scenic = Scenic.objects.get(id=scenic_id)
        scenic.rating = (scenic.rating * scenic.visitor_count + rate) / (scenic.visitor_count + 1)
        scenic.visitor_count += 1
        scenic.save()
        return Response({'message': 'Rating updated successfully'})
    except Scenic.DoesNotExist:
        return Response({'error': 'Scenic not found'}, status=404)
    
@api_view(['POST'])
def select_from_category(request):
    category = request.data.get('category')
    scenics = Scenic.objects.filter(category=category)
    scenic_data = []
    for scenic in scenics:
        scenic_data.append({
            'id': scenic.id,
            'name': scenic.name,
            'description': scenic.description,
            'location': scenic.location,
            'image_url': scenic.image_url,
            'category': scenic.category,
            'visitor_count': scenic.visitor_count,
            'rating': scenic.rating,
        })
    return Response(scenic_data)

@api_view(['POST'])
def select_from_location(request):
    location = request.data.get('location')
    scenics = Scenic.objects.filter(location=location)
    scenic_data = []
    for scenic in scenics:
        scenic_data.append({
            'id': scenic.id,
            'name': scenic.name,
            'description': scenic.description,
            'location': scenic.location,
            'image_url': scenic.image_url,
            'category': scenic.category,
            'visitor_count': scenic.visitor_count,
            'rating': scenic.rating,
        })
    return Response(scenic_data)

@api_view(['POST'])
def select_from_rating(request):
    rate = request.data.get('rate')
    scenics = Scenic.objects.filter(rating__gte=rate)
    scenic_data = []
    for scenic in scenics:
        scenic_data.append({
            'id': scenic.id,
            'name': scenic.name,
            'description': scenic.description,
            'location': scenic.location,
            'image_url': scenic.image_url,
            'category': scenic.category,
            'visitor_count': scenic.visitor_count,
            'rating': scenic.rating,
        })
    return Response(scenic_data)