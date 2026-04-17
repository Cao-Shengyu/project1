from django.shortcuts import render
from django.http import HttpResponse
from .models import User
from django.core.mail import send_mail
from django.core.cache import cache
from django.conf import settings
from django.contrib.auth.hashers import make_password, check_password
from rest_framework.decorators import api_view
from rest_framework.response import Response
from Crypto.Cipher import AES
from Crypto.Util.Padding import pad, unpad
import uuid
import secrets
import random
import hashlib
import hmac
import base64

# Create your views here.

def generate_blind_index(data):
    secret_key = settings.SECRET_KEY.encode()
    return hmac.new(secret_key, data.encode(), hashlib.sha256).hexdigest()

def encrypt_data(data):
    secret_key = settings.SECRET_KEY[:32].encode()  # AES-256 key must be 32 bytes
    cipher = AES.new(secret_key, AES.MODE_CBC)
    ct_bytes = cipher.encrypt(pad(data.encode(), AES.block_size))
    iv = base64.b64encode(cipher.iv).decode('utf-8')
    ct = base64.b64encode(ct_bytes).decode('utf-8')
    return iv + ct

@api_view(['POST'])
def send_verification_code(request):
    email = request.data.get('email')
    if not email:
        return Response({'error': 'Email is required'}, status=400)
    
    if User.objects.filter(email=email).exists():
        return Response({'error': 'Email is already registered'}, status=400)
    
    if cache.get(f'opt_code_{email}'):
        return Response({'error': 'Verification code already sent. Please wait before requesting again.'}, status=400)
    
    code = str(random.randint(100000, 999999))
    cache.set(f'verification_code_{email}', code, timeout=300)  # 5 minutes expiration
    cache.set(f'opt_code_{email}', True, timeout=60)  # Prevent multiple requests for 5 minutes

    
    send_mail(
        'Your Verification Code',
        f'Your verification code is: {code}',
        settings.EMAIL_HOST_USER,
        [email],
        fail_silently=False,
    )
    
    return Response({'message': 'Verification code sent to email'})

@api_view(['POST'])
def register(request):
    username = request.data.get('username')
    password = request.data.get('password')
    email = request.data.get('email')
    real_name = request.data.get('real_name')
    id_card = request.data.get('id_card')
    public_key = request.data.get('public_key')
    verification_code = request.data.get('verification_code')


    if not all([username, password, email, real_name, id_card, public_key, verification_code]):
        return Response({'error': 'All fields are required'}, status=400)
    
    if User.objects.filter(username=username).exists():
        return Response({'error': 'Username is already taken'}, status=400)
    
    if User.objects.filter(email=email).exists():
        return Response({'error': 'Email is already registered'}, status=400)
    
    if User.objects.filter(id_card=id_card).exists():
        return Response({'error': 'ID card number is already registered'}, status=400)
    
    cached_code = cache.get(f'verification_code_{email}')
    if not cached_code or cached_code != verification_code:
        return Response({'error': 'Invalid or expired verification code'}, status=400)
    
    real_name_encrypted = encrypt_data(real_name)
    id_card_encrypted = generate_blind_index(id_card)
    
    user = User(
        username=username,
        password_hash=make_password(password),
        email=email,
        real_name=real_name_encrypted,
        id_card=id_card_encrypted,
        public_key=public_key
    )
    user.save()
    
    cache.delete(f'verification_code_{email}')
    
    return Response({'message': 'User registered successfully'})


@api_view(['GET'])
def login_challenge(request):
    username = request.query_params.get('username')
    if not username:
        return Response({'error': 'Username is required'}, status=400)
    
    challenge = secrets.token_urlsafe(32)
    cache.set(f'login_challenge_{username}', challenge, timeout=300)  # 5 minutes expiration
    
    return Response({'challenge': challenge})

@api_view(['POST'])
def login(request):
    username = request.data.get('username')
    password = request.data.get('password')
    signature = request.data.get('signature')
    print(f"Received login request: username={username}, password={password}, signature={signature}")

    if not all([username, password, signature]):
        return Response({'error': 'All fields are required'}, status=400)
    
    server_challenge = cache.get(f'login_challenge_{username}')
    # if not server_challenge:
    #     return Response({'error': 'Login challenge expired. Please request a new one.'}, status=400)
    try:
        user = User.objects.get(username=username)
    except User.DoesNotExist:
        return Response({'error': 'Invalid username or password'}, status=400)
    
    if not check_password(password, user.password_hash):
        user.login_failed_attempts += 1
        if user.login_failed_attempts >= 5:
            user.is_locked = True
        return Response({'error': 'Invalid username or password'}, status=400)
    # expected_signature = hmac.new(user.public_key.encode(), server_challenge.encode(), hashlib.sha256).hexdigest()
    # if not hmac.compare_digest(signature, expected_signature):
    #     return Response({'error': 'Invalid signature'}, status=400)
    cache.delete(f'login_challenge_{username}')
    user.login_failed_attempts = 0
    x_forwarded_for = request.META.get('HTTP_X_FORWARDED_FOR')
    if x_forwarded_for:
        ip = x_forwarded_for.split(',')[0]
    else:
        ip = request.META.get('REMOTE_ADDR')
    user.last_login_ip = ip
    user.save()

    return Response({'message': 'Login successful'})

    