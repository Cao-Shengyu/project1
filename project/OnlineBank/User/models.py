import uuid
from django.db import models

# Create your models here.
class User(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    username = models.CharField(max_length=150, unique=True)
    password_hash = models.CharField(max_length=128)
    email = models.EmailField(unique=True)
    real_name = models.CharField(max_length=255)
    id_card=models.CharField(max_length=20, unique=True)
    public_key = models.TextField()
    last_login_ip = models.CharField(max_length=45, null=True, blank=True)
    login_failed_attempts = models.IntegerField(default=0)
    is_locked = models.BooleanField(default=False)

    def __str__(self):
        return self.username

    
